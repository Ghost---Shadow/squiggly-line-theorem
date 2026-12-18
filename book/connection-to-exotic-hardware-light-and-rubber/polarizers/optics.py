"""
optics.py

A small simulation of a diffractive classifier made of polarizer plates.
The model is the one in book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md.

Lengths are in wavelengths (wavelength = 1). The light is a vector field of shape
(batch, 2, H, W), complex64: channel 0 is the horizontal vibration, channel 1 the vertical one.
The lossless phase plates use scalar light, shape (batch, 1, H, W).

Every tensor here has an explicit dtype. (book/utils/common.py sets torch's default dtype to
float64 when imported; nothing in this file depends on the default.)
"""

import math
import time

import numpy as np
import torch
import torch.nn.functional as functional

COMPLEX = torch.complex64
REAL = torch.float32

# ----------------------------------------------------------------------------------------------
# Geometry (all lengths in wavelengths)
# ----------------------------------------------------------------------------------------------
PIXEL = 2.0                 # one pixel of the grid, of the plates and of the digit
DIGIT_PIXELS = 56           # a 28 x 28 digit, each pixel repeated 2 x 2
APERTURE_PIXELS = 96        # side of the square plate aperture; light outside it is blocked
GRID_PIXELS = 256           # side of the simulation grid (aperture plus padding)
WINDOW_PIXELS = 12          # side of a screen window
CLASS_COUNT = 10

# Ten windows in a 3-4-3 layout, as (row centre, column centre) in pixels inside the 96 x 96
# aperture. Window j is the answer for the digit j, in reading order.
WINDOW_CENTRES = (
    [(16, 48 + shift) for shift in (-28, 0, 28)]
    + [(48, 48 + shift) for shift in (-36, -12, 12, 36)]
    + [(80, 48 + shift) for shift in (-28, 0, 28)]
)


def get_design_gap(pixel=PIXEL, digit_pixels=DIGIT_PIXELS, aperture_pixels=APERTURE_PIXELS):
    """
    The gap the plate geometry asks for, and the sideways move it is built from.

    s is the largest distance, in wavelengths, from the centre of any digit pixel to the centre of
    any window. The steepest bend a plate of pixel `pixel` can make has sin(phi) = 1 / (2 pixel)
    (the angle may change by at most a quarter turn per pixel). The gap that lets that bend cover
    the distance s is d = s / tan(phi), about 2 pixel s for small bends.
    """
    half_digit = (digit_pixels - 1) / 2
    corner_offsets = np.array([[-half_digit, -half_digit], [-half_digit, half_digit],
                               [half_digit, -half_digit], [half_digit, half_digit]])
    centre = (aperture_pixels - 1) / 2
    longest_pixels = 0.0
    for row, column in WINDOW_CENTRES:
        window = np.array([row - centre, column - centre])
        for corner in corner_offsets:
            longest_pixels = max(longest_pixels, float(np.linalg.norm(window - corner)))
    sideways = longest_pixels * pixel
    sine_bend = 1.0 / (2.0 * pixel)
    tangent_bend = sine_bend / math.sqrt(1.0 - sine_bend ** 2)
    return sideways / tangent_bend, sideways


# ----------------------------------------------------------------------------------------------
# The building blocks
# ----------------------------------------------------------------------------------------------
def apply_polarizer_plate(field, theta):
    """E <- u (u . E) with u = (cos theta, sin theta) at every pixel. `theta` broadcasts over (batch, H, W)."""
    axis_x = torch.cos(theta).to(REAL)
    axis_y = torch.sin(theta).to(REAL)
    shadow = axis_x * field[:, 0] + axis_y * field[:, 1]
    return torch.stack([axis_x * shadow, axis_y * shadow], dim=1)


def apply_phase_plate(field, phase):
    """A lossless plate: multiply the light by exp(i phase) at every pixel."""
    return field * torch.polar(torch.ones_like(phase, dtype=REAL), phase.to(REAL))


def apply_aperture(field, mask):
    """Light outside the plate aperture is blocked."""
    return field * mask


def get_transfer_function(grid_pixels, gap, pixel=PIXEL, device=None):
    """
    exp(2 pi i gap sqrt(1 - fx^2 - fy^2)) for fx^2 + fy^2 <= 1 and 0 otherwise (evanescent parts dropped).
    `grid_pixels` is the side of a square grid, or a (rows, columns) pair.
    Built in float64 so that the large phase 2 pi gap is exact before it is rounded to complex64.
    """
    rows, columns = (grid_pixels, grid_pixels) if isinstance(grid_pixels, int) else grid_pixels
    freq_y, freq_x = torch.meshgrid(torch.fft.fftfreq(rows, d=pixel, dtype=torch.float64),
                                    torch.fft.fftfreq(columns, d=pixel, dtype=torch.float64), indexing="ij")
    radius_squared = freq_x ** 2 + freq_y ** 2
    travelling = radius_squared <= 1.0
    phase = 2.0 * math.pi * gap * torch.sqrt((1.0 - radius_squared).clamp_min(0.0))
    kernel = torch.where(travelling, torch.polar(torch.ones_like(phase), phase),
                         torch.zeros((), dtype=torch.complex128))
    return kernel.to(COMPLEX).to(device)


def propagate(field, gap, pixel=PIXEL, transfer=None):
    """
    Angular-spectrum rule, each component separately. With gap == 0 the field is returned untouched
    (no FFT, so there is no round-off). A precomputed `transfer` may be passed for speed.
    """
    if gap == 0:
        return field
    if transfer is None:
        transfer = get_transfer_function(tuple(field.shape[-2:]), gap, pixel, field.device)
    return torch.fft.ifft2(torch.fft.fft2(field) * transfer)


def apply_linear_analyzer(field, direction):
    """Keep only the horizontal ("h") or only the vertical ("v") vibration."""
    keep = {"h": 0, "v": 1}[direction]
    mask = torch.zeros(1, 2, 1, 1, dtype=REAL, device=field.device)
    mask[:, keep] = 1.0
    return field * mask


def get_circular_vector(handedness):
    """(1, i)/sqrt 2 for "same" (the handedness of the input light) and (1, -i)/sqrt 2 for "opposite"."""
    sign = {"same": 1.0, "opposite": -1.0}[handedness]
    return torch.tensor([1.0, sign * 1j], dtype=COMPLEX) / math.sqrt(2.0)


def apply_circular_analyzer(field, handedness):
    """Keep the part of the light along e (the circular vector): E <- e (conj(e) . E)."""
    vector = get_circular_vector(handedness).to(field.device).view(1, 2, 1, 1)
    coefficient = (vector.conj() * field).sum(dim=1, keepdim=True)
    return coefficient * vector


def get_window_masks(aperture_pixels=APERTURE_PIXELS, window_pixels=WINDOW_PIXELS):
    """(aperture_pixels**2, 10) of 0/1: which aperture pixel belongs to which window."""
    masks = torch.zeros(CLASS_COUNT, aperture_pixels, aperture_pixels, dtype=REAL)
    half = window_pixels // 2
    for index, (row, column) in enumerate(WINDOW_CENTRES):
        masks[index, row - half:row + half, column - half:column + half] = 1.0
    return masks.reshape(CLASS_COUNT, -1).T.contiguous()


# ----------------------------------------------------------------------------------------------
# Data
# ----------------------------------------------------------------------------------------------
def load_mnist(root=None, device="cpu"):
    """Digits as float32 in 0..1 (the size of the light), shape (n, 28, 28), and int64 labels."""
    from pathlib import Path
    from torchvision import datasets
    root = str(Path(__file__).resolve().parent / "data") if root is None else root
    out = {}
    for name, train in (("train", True), ("test", False)):
        data = datasets.MNIST(root=root, train=train, download=False)
        out[name] = (data.data.to(REAL).div(255.0).to(device), data.targets.to(torch.int64).to(device))
    return out


def split_validation(train_images, train_labels, validation_count=5000, split_seed=12345):
    """A fixed split of the training set: (fit images, fit labels, validation images, validation labels)."""
    generator = torch.Generator().manual_seed(split_seed)
    order = torch.randperm(train_images.shape[0], generator=generator).to(train_images.device)
    validation, fit = order[:validation_count], order[validation_count:]
    return train_images[fit], train_labels[fit], train_images[validation], train_labels[validation]


# ----------------------------------------------------------------------------------------------
# Plates that can be made: rounding, angle error, shifts (round 2; none of this runs unless it is switched on)
# ----------------------------------------------------------------------------------------------
def get_levels(count=None, degrees=None):
    """Allowed axis angles in radians, inside [0, pi): `count` evenly spaced levels from 0, or the listed degrees."""
    if degrees is None:
        degrees = [180.0 * index / count for index in range(count)]
    return torch.tensor([math.radians(value) for value in degrees], dtype=REAL)


def get_level_index(angles, levels):
    """Index of the nearest allowed angle, the distance measured round the half-turn (a plate axis at t and t + pi is the same plate)."""
    wrapped = torch.remainder(angles, math.pi).unsqueeze(-1)
    distance = (wrapped - levels.to(angles.device)).abs()
    distance = torch.minimum(distance, math.pi - distance)
    return distance.argmin(dim=-1)


def round_to_levels(angles, levels):
    """
    Forward: the nearest allowed angle. Backward: the gradient of the unrounded angle (straight-through).
    """
    rounded = levels.to(angles.device)[get_level_index(angles, levels)]
    return angles + (rounded - angles).detach()


def shift_grid(table, shift_rows, shift_columns):
    """Move a (.., H, W) table by whole pixels, filling with zeros at the edge (no wrap-around)."""
    out = torch.zeros_like(table)
    height, width = table.shape[-2:]
    if abs(shift_rows) >= height or abs(shift_columns) >= width:
        return out
    source_rows = slice(max(0, -shift_rows), height - max(0, shift_rows))
    target_rows = slice(max(0, shift_rows), height - max(0, -shift_rows))
    source_columns = slice(max(0, -shift_columns), width - max(0, shift_columns))
    target_columns = slice(max(0, shift_columns), width - max(0, -shift_columns))
    out[..., target_rows, target_columns] = table[..., source_rows, source_columns]
    return out


# ----------------------------------------------------------------------------------------------
# The device
# ----------------------------------------------------------------------------------------------
# kind -> (light, number of plates, analyzer, gap multiplier, plate type, trained)
KINDS = {
    "linear3": dict(light="linear", plates=1, analyzer="vertical", gap_scale=1.0, plate="polarizer", trained=True),
    "circular1": dict(light="circular", plates=1, analyzer="opposite", gap_scale=1.0, plate="polarizer", trained=True),
    "pol_stack3": dict(light="linear", plates=3, analyzer=None, gap_scale=1.0, plate="polarizer", trained=True),
    "pol_stack3_short_gap": dict(light="linear", plates=3, analyzer=None, gap_scale=1 / 20, plate="polarizer", trained=True),
    "phase1": dict(light="scalar", plates=1, analyzer=None, gap_scale=1.0, plate="phase", trained=True),
    "phase3": dict(light="scalar", plates=3, analyzer=None, gap_scale=1.0, plate="phase", trained=True),
    "pol_stack3_untrained": dict(light="linear", plates=3, analyzer=None, gap_scale=1.0, plate="polarizer", trained=False),
}


class Device(torch.nn.Module):
    """
    digit (as the size of the light) -> [input polarizer] -> plate, gap, plate, gap, ... -> [analyzer] -> screen.

    The first plate sits in the plane of the digit. Each plate is a table of APERTURE_PIXELS^2 angles
    (or phases); light outside the aperture is blocked. The screen reads brightness
    |E_x|^2 + |E_y|^2 and sums it inside ten windows.

    For one plate the order is plate, analyzer, gap, screen. For three plates it is
    plate, gap, plate, gap, plate, gap, screen.
    """

    def __init__(self, kind, seed=0, grid_pixels=GRID_PIXELS, design_gap=None, pixel=PIXEL,
                 aperture_pixels=APERTURE_PIXELS, device="cpu"):
        super().__init__()
        self.kind = kind
        self.config = KINDS[kind]
        self.grid_pixels = grid_pixels
        self.pixel = pixel
        self.aperture_pixels = aperture_pixels
        if design_gap is None:
            design_gap = get_design_gap(pixel)[0]
        self.gap = design_gap * self.config["gap_scale"]
        generator = torch.Generator().manual_seed(seed)
        scale = math.pi if self.config["plate"] == "polarizer" else 2.0 * math.pi
        self.plates = torch.nn.ParameterList([
            torch.nn.Parameter(torch.rand(aperture_pixels, aperture_pixels, generator=generator, dtype=REAL) * scale)
            for _ in range(self.config["plates"])])
        # buffers that depend on the grid (not saved, so that a trained device can be moved to a bigger grid)
        mask = torch.zeros(grid_pixels, grid_pixels, dtype=REAL)
        start = (grid_pixels - aperture_pixels) // 2
        mask[start:start + aperture_pixels, start:start + aperture_pixels] = 1.0
        self.register_buffer("aperture_mask", mask, persistent=False)
        self.register_buffer("window_masks", get_window_masks(aperture_pixels), persistent=False)
        self.register_buffer("transfer", get_transfer_function(grid_pixels, self.gap, pixel), persistent=False)
        self.start = start
        self.levels = None      # round every plate to these angles (set_levels)
        self.noise = None       # added to every rounded angle (set_noise)
        self.shifts = None      # one (rows, columns) pixel shift per plate (set by the caller)
        self.slope_at_unrounded = False   # round 3: in training, light from the rounded angle, slope at the unrounded one
        self.random_phase = False         # round 4: in training, an independent random phase at every pixel of the input
        self.to(device)

    def set_levels(self, levels):
        """`levels`: a tensor of allowed angles in radians, or None for free angles."""
        self.levels = None if levels is None else levels.to(self.aperture_mask.device)

    def set_noise(self, standard_deviation_degrees, generator=None):
        """Gaussian error on every angle (degrees); None or 0 switches it off."""
        if not standard_deviation_degrees:
            self.noise = None
            return
        scale = math.radians(standard_deviation_degrees)
        self.noise = [torch.randn(table.shape, generator=generator, dtype=REAL).to(table.device) * scale
                      for table in self.plates]

    # -- light in -------------------------------------------------------------------------------
    def make_input(self, digits):
        """(batch, 28, 28) sizes in 0..1 -> the field in the digit plane, (batch, 1 or 2, G, G) complex64."""
        big = digits.repeat_interleave(2, dim=1).repeat_interleave(2, dim=2)
        low = (self.grid_pixels - DIGIT_PIXELS) // 2
        size = torch.zeros(digits.shape[0], self.grid_pixels, self.grid_pixels, dtype=REAL, device=digits.device)
        size[:, low:low + DIGIT_PIXELS, low:low + DIGIT_PIXELS] = big
        size = size.to(COMPLEX)
        light = self.config["light"]
        if light == "scalar":
            return size.unsqueeze(1)
        if light == "linear":                           # horizontal light
            return torch.stack([size, torch.zeros_like(size)], dim=1)
        vector = get_circular_vector("same").to(digits.device)   # circular light (1, i)/sqrt 2
        return torch.stack([size * vector[0], size * vector[1]], dim=1)

    def embed(self, table):
        """An aperture-sized table of angles -> the grid (zero outside; the aperture mask blocks that region)."""
        pad = self.start
        return functional.pad(table, (pad, self.grid_pixels - self.aperture_pixels - pad,
                                      pad, self.grid_pixels - self.aperture_pixels - pad))

    # -- the screen -----------------------------------------------------------------------------
    def get_screen(self, digits):
        """Brightness on the screen plane, (batch, G, G), and the light that left the digit, (batch,)."""
        field = self.make_input(digits)
        light_in = (field.abs() ** 2).sum(dim=(1, 2, 3))
        if self.random_phase and self.training:
            # Lamp light (round 4). Every pixel of the digit gets an independent random phase exp(i phi), phi uniform in
            # [0, 2 pi), fresh for every digit at every call. The screen field is sum_x exp(i phi_x) a_x f_x(y), and the expected
            # brightness is sum_x a_x^2 |f_x(y)|^2 because the cross terms average to zero: exactly the brightness of a lamp,
            # where every pixel glows on its own and brightness adds. (A single draw is speckled; only the mean is the lamp.)
            phase = torch.rand(field.shape[0], 1, self.grid_pixels, self.grid_pixels, device=field.device, dtype=REAL) * (2.0 * math.pi)
            field = field * torch.polar(torch.ones_like(phase), phase)
        return self.run_field(field), light_in

    def run_field(self, field):
        """The light from the digit plane to the screen plane; brightness (batch, G, G)."""
        plate_count = len(self.plates)
        for index, table in enumerate(self.plates):
            exact_slope = self.levels is not None and self.slope_at_unrounded and self.training
            if exact_slope:
                free_table = table
                table = self.levels[get_level_index(table.detach(), self.levels)]     # the rounded angle, no gradient
            elif self.levels is not None:
                table = round_to_levels(table, self.levels)
            if self.noise is not None:
                table = table + self.noise[index]
            angles = self.embed(table)
            mask = self.aperture_mask
            if self.shifts is not None:
                angles = shift_grid(angles, *self.shifts[index])
                mask = shift_grid(mask, *self.shifts[index])
            if exact_slope:
                # field_out = plate(field, theta) + (plate(field, round(theta)) - plate(field, theta)).detach()
                free_angles = self.embed(free_table)
                if self.shifts is not None:
                    free_angles = shift_grid(free_angles, *self.shifts[index])
                out_free = apply_polarizer_plate(field, free_angles)
                out_rounded = apply_polarizer_plate(field, angles)
                field = out_free + (out_rounded - out_free).detach()
            elif self.config["plate"] == "polarizer":
                field = apply_polarizer_plate(field, angles)
            else:
                field = apply_phase_plate(field, angles)
            field = apply_aperture(field, mask)
            if index == plate_count - 1 and self.config["analyzer"] is not None:
                analyzer = self.config["analyzer"]
                if analyzer == "vertical":
                    field = apply_linear_analyzer(field, "v")
                else:
                    field = apply_circular_analyzer(field, analyzer)
            field = propagate(field, self.gap, self.pixel, self.transfer)
        return (field.abs() ** 2).sum(dim=1)

    @torch.no_grad()
    def get_lamp_table(self, chunk=100):
        """
        Exact lamp-light table (round 4). One glowing pixel of unit strength at each of the 56 x 56 grid pixels under the digit,
        light horizontally polarized, one forward pass each. Returns (W, T): W[j, x] = light in window j from pixel x, and
        T[x] = all the light that reaches the screen plane from pixel x. Both are sums of brightness, so never negative.
        With a lamp the score of window j is sum_x W[j, x] strength(x)^2.
        """
        assert self.config["light"] == "linear" and self.config["plate"] == "polarizer"
        self.eval()
        low = (self.grid_pixels - DIGIT_PIXELS) // 2
        device = self.aperture_mask.device
        columns = []
        totals = []
        for start in range(0, DIGIT_PIXELS ** 2, chunk):
            index = torch.arange(start, min(start + chunk, DIGIT_PIXELS ** 2), device=device)
            size = torch.zeros(index.shape[0], self.grid_pixels, self.grid_pixels, dtype=COMPLEX, device=device)
            size[torch.arange(index.shape[0], device=device), low + index // DIGIT_PIXELS, low + index % DIGIT_PIXELS] = 1.0
            screen = self.run_field(torch.stack([size, torch.zeros_like(size)], dim=1))
            crop = screen[:, self.start:self.start + self.aperture_pixels, self.start:self.start + self.aperture_pixels]
            columns.append(crop.reshape(crop.shape[0], -1) @ self.window_masks)
            totals.append(screen.sum(dim=(1, 2)))
        return torch.cat(columns).T.contiguous(), torch.cat(totals)

    def forward(self, digits):
        """(window sums (batch, 10), light into the screen plane (batch,), light that left the digit (batch,))"""
        screen, light_in = self.get_screen(digits)
        low, size = self.start, self.aperture_pixels
        crop = screen[:, low:low + size, low:low + size].reshape(screen.shape[0], -1)
        return crop @ self.window_masks, screen.sum(dim=(1, 2)), light_in


class PixelsLinear(torch.nn.Module):
    """The reference: a plain linear classifier on the 784 pixels."""

    def __init__(self, seed=0, device="cpu"):
        super().__init__()
        torch.manual_seed(seed)
        self.layer = torch.nn.Linear(784, CLASS_COUNT, dtype=REAL)
        self.to(device)

    def forward(self, digits):
        return self.layer(digits.reshape(digits.shape[0], -1))


# ----------------------------------------------------------------------------------------------
# Training and evaluation
# ----------------------------------------------------------------------------------------------
def get_loss(window_sums, light_in, labels, temperature, light_weight):
    """
    Cross-entropy of temperature * (window sums / their total), minus a small reward for the share of the
    light that left the digit and landed in a window. The division by the total makes the first term blind
    to the brightness of the lamp.
    """
    total = window_sums.sum(dim=1, keepdim=True)
    shares = window_sums / (total + 1e-12)
    cross_entropy = functional.cross_entropy(temperature * shares, labels)
    delivered = (total.squeeze(1) / (light_in + 1e-12)).mean()
    return cross_entropy - light_weight * delivered, cross_entropy.detach(), delivered.detach()


def train_device(kind, seed, train_images, train_labels, epochs, batch_size=100, learning_rate=0.05,
                 temperature=30.0, light_weight=1.0, device="cpu", design_gap=None, log=None,
                 levels=None, shift_range=0, slope_at_unrounded=False, random_phase=False):
    """
    Train one device with Adam and a cosine decay of the learning rate to zero.
    `kind` is a key of KINDS, or "pixels_linear". Returns the model and a list of per-epoch dicts.
    `levels` (a tensor of angles) puts the rounding in the forward pass; `shift_range` = r moves every plate by a fresh
    random whole number of pixels in [-r, r], in rows and in columns, at every step. `slope_at_unrounded` (needs `levels`)
    computes the plate's output from the rounded angle and takes its slope at the unrounded angle. `random_phase` gives the input an independent random phase at every pixel at every step (lamp light). All are off by default.
    """
    if kind == "pixels_linear":
        model = PixelsLinear(seed, device)
    else:
        model = Device(kind, seed, design_gap=design_gap, device=device)
    if random_phase:
        model.random_phase = True
    if levels is not None:
        model.set_levels(levels)
        model.slope_at_unrounded = slope_at_unrounded
    if train_images.shape[0] < batch_size:
        raise ValueError(f"batch_size {batch_size} is larger than the {train_images.shape[0]} training digits")
    shift_generator = torch.Generator().manual_seed(2000 + seed)
    parameters = [p for p in model.parameters() if p.requires_grad]
    optimizer = torch.optim.Adam(parameters, lr=learning_rate)
    steps_per_epoch = train_images.shape[0] // batch_size
    total_steps = epochs * steps_per_epoch
    scheduler = torch.optim.lr_scheduler.LambdaLR(
        optimizer, lambda step: 0.5 * (1.0 + math.cos(math.pi * step / total_steps)))
    generator = torch.Generator(device="cpu").manual_seed(1000 + seed)
    history = []
    # The model is new, but set the mode explicitly: `random_phase` and the
    # straight-through slope both key off `self.training`, and evaluate() leaves
    # a model in eval mode if the same object is trained again.
    model.train()
    for epoch in range(epochs):
        order = torch.randperm(train_images.shape[0], generator=generator).to(train_images.device)
        # Accumulate on the device and convert once per epoch. `float(tensor)` on
        # a CUDA tensor synchronises the stream; doing it twice per step stalls
        # the next batch's kernels. The history keeps Python floats either way.
        loss_sum = torch.zeros((), device=train_images.device)
        delivered_sum = torch.zeros((), device=train_images.device)
        # `float(loss_sum)` at the end of the epoch is the synchronisation that
        # makes the recorded `seconds` the time to do the work, not just queue it.
        started = time.time()
        for step in range(steps_per_epoch):
            chosen = order[step * batch_size:(step + 1) * batch_size]
            images, labels = train_images[chosen], train_labels[chosen]
            if shift_range > 0:
                draws = torch.randint(-shift_range, shift_range + 1, (len(model.plates), 2), generator=shift_generator)
                model.shifts = [(int(row), int(column)) for row, column in draws]
            if kind == "pixels_linear":
                loss = functional.cross_entropy(model(images), labels)
                delivered = torch.zeros((), device=train_images.device)
            else:
                window_sums, _, light_in = model(images)
                loss, _, delivered = get_loss(window_sums, light_in, labels, temperature, light_weight)
            optimizer.zero_grad(set_to_none=True)
            loss.backward()
            optimizer.step()
            scheduler.step()
            loss_sum += loss.detach()
            delivered_sum += delivered
        record = dict(epoch=epoch, loss=float(loss_sum) / steps_per_epoch,
                      delivered=float(delivered_sum) / steps_per_epoch,
                      seconds=time.time() - started)
        history.append(record)
        if log is not None:
            log(f"  {kind} seed {seed} epoch {epoch}: loss {record['loss']:.4f} "
                f"delivered(train) {record['delivered']:.4f} {record['seconds']:.1f}s")
    if shift_range > 0:
        model.shifts = None
    return model, history


@torch.no_grad()
def evaluate(model, images, labels, batch_size=250, scale=1.0, return_predictions=False):
    """
    Test accuracy; `delivered` = light in the ten windows / light that left the digit; `correct_share` = light in
    the correct window / all light on the screen plane. Both are averaged over the digits.
    `scale` multiplies the digits (the brightness of the lamp).
    """
    model.eval()
    # Keep the counters on the device and convert once, for the same reason as
    # in train_device: an int()/float() of a CUDA scalar synchronises per batch.
    correct = torch.zeros((), dtype=torch.int64, device=images.device)
    delivered_sum = torch.zeros((), device=images.device)
    share_sum = torch.zeros((), device=images.device)
    predictions = []
    for start in range(0, images.shape[0], batch_size):
        digits = images[start:start + batch_size] * scale
        target = labels[start:start + batch_size]
        if isinstance(model, PixelsLinear):
            scores = model(digits)
            predictions.append(scores.argmax(dim=1))
            correct += (predictions[-1] == target).sum()
            continue
        window_sums, screen_light, light_in = model(digits)
        predictions.append(window_sums.argmax(dim=1))
        correct += (predictions[-1] == target).sum()
        # An all-black digit has no light to divide by; the epsilons are the
        # same ones get_loss uses, so train and test cannot disagree on it.
        delivered_sum += (window_sums.sum(dim=1) / (light_in + 1e-12)).sum()
        share_sum += (window_sums.gather(1, target.unsqueeze(1)).squeeze(1)
                      / (screen_light + 1e-12)).sum()
    count = images.shape[0]
    result = dict(accuracy=float(correct) / count)
    if not isinstance(model, PixelsLinear):
        result.update(delivered=float(delivered_sum) / count, correct_share=float(share_sum) / count)
    if return_predictions:
        result["predictions"] = torch.cat(predictions).cpu()
    return result


@torch.no_grad()
def evaluate_lamp(model, images, labels, table=None):
    """
    Exact lamp-light evaluation: score_j = sum_x W[j, x] strength(x)^2, with the strength of every grid pixel under the
    digit taken from the digit as in make_input. Returns accuracy, delivered (light in the ten windows / light leaving the
    digit, averaged over the digits), correct_share (light in the correct window / all light on the screen plane).
    """
    window_table, total_table = table if table is not None else model.get_lamp_table()
    strength = images.repeat_interleave(2, dim=1).repeat_interleave(2, dim=2).reshape(images.shape[0], -1).to(window_table.device)
    squared = (strength ** 2).double()
    scores = squared @ window_table.double().T
    screen_light = squared @ total_table.double()
    light_in = squared.sum(dim=1)
    predictions = scores.argmax(dim=1)
    target = labels.to(scores.device)
    return dict(accuracy=float((predictions == target).double().mean()),
                delivered=float((scores.sum(dim=1) / (light_in + 1e-12)).mean()),
                correct_share=float((scores.gather(1, target.unsqueeze(1)).squeeze(1)
                                     / (screen_light + 1e-12)).mean()))


def get_angle_map(model, plate_index=0):
    """The trained table of one plate as a numpy array (radians)."""
    return model.plates[plate_index].detach().cpu().numpy().copy()
