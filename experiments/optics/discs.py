"""
discs.py

A plate of squeezed rubber discs between crossed polarizers, built on optics.py.

One disc per pixel of the plate. Each disc is a wave plate: the light along its axis (the direction of the
squeeze) passes as it is, the light across it comes out `delay` later. The delay grows with the pressure; here
it is `MAXIMUM_DELAY * sigmoid(pressure_setting)`, so a setting can never squeeze a disc past one full wave.
The fringes wrap at one wave (`squeezing_one_more_wave_changes_nothing` in
book/connection-to-exotic-hardware-light-and-rubber/polarizers/RubberDisc.lean), so nothing is lost by that bound.

The light path is the one of the printed plate "linear3" in optics.py: horizontal light from the digit, the
plate, the aperture, a vertical polarizer, the gap, the screen. Only the plate is different.

Kinds (how many settings each disc has):
    disc_half_wave   every disc squeezed to half a wave, the direction trained   (1 setting: an angle)
    disc_diagonal    every disc squeezed on the diagonal, the force trained       (1 setting: a pressure)
    disc_free        direction and force both trained                             (2 settings)

The plain English of what one disc does is book/connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md. The discs here do not touch;
discs that touch (force chains) are not modelled yet.
"""

import math
import time

import torch

import optics

REAL = optics.REAL
MAXIMUM_DELAY = 2.0 * math.pi
DIAGONAL = math.pi / 4.0

# kind -> whether the direction of the squeeze is trained, and how the delay is set
DISC_KINDS = {
    "disc_half_wave": dict(axis_trained=True, delay="half_wave"),
    "disc_diagonal": dict(axis_trained=False, delay="pressure"),
    "disc_free": dict(axis_trained=True, delay="pressure"),
}


def apply_wave_plate(field, axis_angle, delay):
    """
    A wave plate at every pixel: `PASS_THROUGH_WAVE_PLATE` of RubberDisc.lean.
    `field` is (batch, 2, H, W) complex; `axis_angle` and `delay` broadcast over (batch, H, W).
    """
    cosine = torch.cos(axis_angle).to(REAL)
    sine = torch.sin(axis_angle).to(REAL)
    along_axis = field[:, 0] * cosine + field[:, 1] * sine
    across_axis = -field[:, 0] * sine + field[:, 1] * cosine
    delayed_across = across_axis * torch.polar(torch.ones_like(delay, dtype=REAL), delay.to(REAL))
    return torch.stack([along_axis * cosine - delayed_across * sine,
                        along_axis * sine + delayed_across * cosine], dim=1)


class DiscDevice(optics.Device):
    """
    The printed plate "linear3" with its polarizer plate swapped for a plate of discs.

    `self.plates[0]` holds the direction of every squeeze. For the same seed it starts at the same angles as the
    printed plate's polarizer angles, so the two devices can be compared pixel for pixel. `self.pressure_settings`
    holds one number per disc that sets its delay.
    """

    def __init__(self, kind, seed=0, design_gap=None, device="cpu"):
        super().__init__("linear3", seed, design_gap=design_gap, device="cpu")
        self.kind = kind
        self.disc_config = DISC_KINDS[kind]
        generator = torch.Generator().manual_seed(10_000 + seed)
        # Start every delay at a random point between 5% and 95% of one wave.
        share = torch.rand(self.aperture_pixels, self.aperture_pixels, generator=generator, dtype=REAL) * 0.9 + 0.05
        self.pressure_settings = torch.nn.Parameter(torch.log(share / (1.0 - share)))
        if not self.disc_config["axis_trained"]:
            with torch.no_grad():
                self.plates[0].fill_(DIAGONAL)
            self.plates[0].requires_grad_(False)
        if self.disc_config["delay"] == "half_wave":
            self.pressure_settings.requires_grad_(False)
        self.to(device)

    def get_delay(self):
        """The delay of every disc, (aperture, aperture), in radians."""
        if self.disc_config["delay"] == "half_wave":
            return torch.full_like(self.pressure_settings, math.pi)
        return MAXIMUM_DELAY * torch.sigmoid(self.pressure_settings)

    def run_field(self, field):
        """The light from the digit plane to the screen plane; brightness (batch, G, G)."""
        axis_angle = self.embed(self.plates[0])
        delay = self.embed(self.get_delay())
        field = apply_wave_plate(field, axis_angle, delay)
        field = optics.apply_aperture(field, self.aperture_mask)
        field = optics.apply_linear_analyzer(field, "v")
        field = optics.propagate(field, self.gap, self.pixel, self.transfer)
        return (field.abs() ** 2).sum(dim=1)


def train_disc_device(kind, seed, train_images, train_labels, epochs, batch_size=100, learning_rate=0.05,
                      temperature=30.0, light_weight=1.0, device="cpu", design_gap=None, log=None,
                      step_limit=None):
    """
    Train one disc device the way optics.train_device trains a printed plate: Adam, a cosine decay of the learning
    rate to zero, the same loss (optics.get_loss) and the same order of digits for the same seed.
    `step_limit` stops early (for the smoke test only). Returns the model and a list of per-epoch dicts.
    """
    model = DiscDevice(kind, seed, design_gap=design_gap, device=device)
    parameters = [parameter for parameter in model.parameters() if parameter.requires_grad]
    optimizer = torch.optim.Adam(parameters, lr=learning_rate)
    steps_per_epoch = train_images.shape[0] // batch_size
    total_steps = epochs * steps_per_epoch
    scheduler = torch.optim.lr_scheduler.LambdaLR(
        optimizer, lambda step: 0.5 * (1.0 + math.cos(math.pi * step / total_steps)))
    generator = torch.Generator(device="cpu").manual_seed(1000 + seed)
    history = []
    model.train()
    steps_taken = 0
    for epoch in range(epochs):
        order = torch.randperm(train_images.shape[0], generator=generator).to(train_images.device)
        loss_sum = torch.zeros((), device=train_images.device)
        delivered_sum = torch.zeros((), device=train_images.device)
        started = time.time()
        steps_this_epoch = 0
        for step in range(steps_per_epoch):
            if step_limit is not None and steps_taken >= step_limit:
                break
            chosen = order[step * batch_size:(step + 1) * batch_size]
            window_sums, _, light_in = model(train_images[chosen])
            loss, _, delivered = optics.get_loss(window_sums, light_in, train_labels[chosen], temperature,
                                                 light_weight)
            optimizer.zero_grad(set_to_none=True)
            loss.backward()
            optimizer.step()
            scheduler.step()
            loss_sum += loss.detach()
            delivered_sum += delivered
            steps_taken += 1
            steps_this_epoch += 1
        record = dict(epoch=epoch, loss=float(loss_sum) / max(steps_this_epoch, 1),
                      delivered=float(delivered_sum) / max(steps_this_epoch, 1), seconds=time.time() - started,
                      steps=steps_this_epoch)
        history.append(record)
        if log is not None:
            log(f"  {kind} seed {seed} epoch {epoch}: loss {record['loss']:.4f} "
                f"delivered(train) {record['delivered']:.4f} {record['seconds']:.1f}s")
    return model, history
