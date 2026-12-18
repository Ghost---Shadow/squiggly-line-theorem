"""
packed.py

Utils (functions only, no experiment) for rubber discs packed in a frame and pressed from the walls.
The model is book/connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md, section 2 and 3. The experiments are in ../../book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs.ipynb.

Frame: the left wall (x = 0) and the bottom wall (y = 0) are fixed. The right wall and the top wall are rows of
pistons, one per disc that touches the wall. Discs have radius 1/2. A contact is a linear spring of stiffness 1
along the line between the two centres (a disc and a fixed wall: along the wall's normal). A piston is not a spring:
it applies a force to its disc along the inward normal of its wall, and that force is the push of that contact.

Contacts are listed in this order: disc-disc contacts, then fixed-wall contacts (left, bottom), then piston
contacts (right, top). The first `number_of_springs` contacts are springs; the last `number_of_pistons` contacts
are the pistons, contact `number_of_springs + p` being piston `p`.

Sign convention: `push[c]` is positive when the contact presses. The direction of a contact seen from a disc is the
unit vector from the centre of that disc to the other disc (or to the wall, or to the piston), measured from the
row direction (the x axis). The pushes of the spring contacts come from equilibrium, the pushes of the piston
contacts are the settings.
"""

import math
from dataclasses import dataclass

import numpy as np
import scipy.sparse as sparse
import scipy.sparse.linalg as sparse_linalg
from scipy.spatial import cKDTree

HALF_ROW_SPACING = math.sqrt(3.0) / 2.0
TOUCH_TOLERANCE = 1e-6


@dataclass
class Packing:
    kind: str
    rows: int
    columns: int
    width: float
    height: float
    centres: np.ndarray             # (discs, 2)
    row_of_disc: np.ndarray         # (discs,) row index, 0 at the bottom
    column_of_disc: np.ndarray      # (discs,) position in the row, counted from the left
    contact_first: np.ndarray       # (contacts,) the first disc of the contact
    contact_second: np.ndarray      # (contacts,) the second disc, or -1 (wall or piston)
    direction_first: np.ndarray     # (contacts, 2) unit vector as seen from the first disc
    direction_second: np.ndarray    # (contacts, 2) unit vector as seen from the second disc (0 if none)
    number_of_springs: int
    piston_disc: np.ndarray         # (pistons,)
    piston_wall: np.ndarray         # (pistons,) "right" or "top"
    piston_length: np.ndarray       # (pistons,) length of wall that one piston stands for

    @property
    def number_of_discs(self):
        return len(self.centres)

    @property
    def number_of_contacts(self):
        return len(self.contact_first)

    @property
    def number_of_pistons(self):
        return len(self.piston_disc)


def build_packing(kind, rows, columns):
    """
    `kind` is "square" (rows * columns discs in straight rows and columns) or "honeycomb" (even rows have `columns`
    discs, odd rows are offset by half a disc and have `columns - 1`; the row spacing is sqrt(3)/2). The frame is
    `columns` wide; its height is that of the discs (the top row touches the top wall).
    """
    centres, row_of_disc, column_of_disc = [], [], []
    for row in range(rows):
        if kind == "square":
            xs = np.arange(columns) + 0.5
            y = row + 0.5
        elif kind == "honeycomb":
            xs = np.arange(columns if row % 2 == 0 else columns - 1) + (0.5 if row % 2 == 0 else 1.0)
            y = 0.5 + row * HALF_ROW_SPACING
        else:
            raise ValueError(kind)
        for column, x in enumerate(xs):
            centres.append((x, y))
            row_of_disc.append(row)
            column_of_disc.append(column)
    centres = np.array(centres)
    row_of_disc = np.array(row_of_disc)
    column_of_disc = np.array(column_of_disc)
    width = float(columns)
    height = float(centres[:, 1].max() + 0.5)

    first, second, direction_first, direction_second = [], [], [], []
    pairs = cKDTree(centres).query_pairs(1.0 + TOUCH_TOLERANCE, output_type="ndarray")
    pairs = pairs[np.lexsort((pairs[:, 1], pairs[:, 0]))]
    for disc, other in pairs:
        vector = centres[other] - centres[disc]
        vector = vector / np.linalg.norm(vector)
        first.append(disc)
        second.append(other)
        direction_first.append(vector)
        direction_second.append(-vector)
    # fixed walls, then pistons
    for wall, normal, touching in (
            ("left", (-1.0, 0.0), centres[:, 0] - 0.5 < TOUCH_TOLERANCE),
            ("bottom", (0.0, -1.0), centres[:, 1] - 0.5 < TOUCH_TOLERANCE)):
        for disc in np.flatnonzero(touching):
            first.append(disc)
            second.append(-1)
            direction_first.append(normal)
            direction_second.append((0.0, 0.0))
    number_of_springs = len(first)
    piston_disc, piston_wall, piston_length = [], [], []
    for wall, normal, touching, length in (
            ("right", (1.0, 0.0), centres[:, 0] + 0.5 > width - TOUCH_TOLERANCE,
             2.0 * HALF_ROW_SPACING if kind == "honeycomb" else 1.0),
            ("top", (0.0, 1.0), centres[:, 1] + 0.5 > height - TOUCH_TOLERANCE, 1.0)):
        for disc in np.flatnonzero(touching):
            first.append(disc)
            second.append(-1)
            direction_first.append(normal)
            direction_second.append((0.0, 0.0))
            piston_disc.append(disc)
            piston_wall.append(wall)
            piston_length.append(length)
    return Packing(kind, rows, columns, width, height, centres, row_of_disc, column_of_disc,
                   np.array(first), np.array(second), np.array(direction_first), np.array(direction_second),
                   number_of_springs, np.array(piston_disc), np.array(piston_wall), np.array(piston_length))


def assemble_springs(packing):
    """
    The stiffness matrix K = B^T B (sparse, (2 * discs, 2 * discs)) and the compression matrix B (sparse,
    (springs, 2 * discs)): `B @ displacement` is the push of every spring contact, linearised about the packed
    positions (normal springs only, stiffness 1).
    """
    rows, columns, values = [], [], []
    for spring in range(packing.number_of_springs):
        disc = packing.contact_first[spring]
        other = packing.contact_second[spring]
        for axis in range(2):
            rows.append(spring)
            columns.append(2 * disc + axis)
            values.append(packing.direction_first[spring, axis])
            if other >= 0:
                rows.append(spring)
                columns.append(2 * other + axis)
                values.append(-packing.direction_first[spring, axis])
    compression = sparse.csr_matrix((values, (rows, columns)), shape=(packing.number_of_springs, 2 * packing.number_of_discs))
    return (compression.T @ compression).tocsc(), compression


def get_smallest_eigenvalues(stiffness, count=4):
    """The `count` smallest eigenvalues of the (positive semi-definite) stiffness matrix, by shift and invert."""
    values = sparse_linalg.eigsh(stiffness, k=count, sigma=-1e-3, which="LM", return_eigenvectors=False)
    return np.sort(values)


def contact_pushes(packing, stiffness, compression):
    """
    `push_per_piston`, dense (contacts, pistons): the push of every contact when piston p pushes with force 1 and
    the other pistons do not push. A piston presses its disc along the inward wall normal, that is a force
    `-direction_first` on the disc. The push of a piston contact is the piston's own force (the identity).
    """
    forces = np.zeros((2 * packing.number_of_discs, packing.number_of_pistons))
    for piston in range(packing.number_of_pistons):
        contact = packing.number_of_springs + piston
        disc = packing.contact_first[contact]
        forces[2 * disc:2 * disc + 2, piston] = -packing.direction_first[contact]
    displacement = sparse_linalg.splu(stiffness).solve(forces)
    spring_pushes = compression @ displacement
    push = np.vstack([spring_pushes, np.eye(packing.number_of_pistons)])
    residual = float(np.abs(stiffness @ displacement - forces).max())
    return push, residual


def get_squeeze_matrices(packing):
    """`to_rows`, `to_diagonal`: sparse (discs, contacts), the cos and sin of twice the direction of each contact."""
    rows, columns, cosines, sines = [], [], [], []
    for contact in range(packing.number_of_contacts):
        for disc, direction in ((packing.contact_first[contact], packing.direction_first[contact]),
                                (packing.contact_second[contact], packing.direction_second[contact])):
            if disc < 0:
                continue
            angle = math.atan2(direction[1], direction[0])
            rows.append(disc)
            columns.append(contact)
            cosines.append(math.cos(2.0 * angle))
            sines.append(math.sin(2.0 * angle))
    shape = (packing.number_of_discs, packing.number_of_contacts)
    return (sparse.csr_matrix((cosines, (rows, columns)), shape=shape),
            sparse.csr_matrix((sines, (rows, columns)), shape=shape))


def get_axis_and_delay(squeeze_rows, squeeze_diagonal):
    """axis = half the angle of (rows, diagonal); delay = its length (gain 1)."""
    return 0.5 * np.arctan2(squeeze_diagonal, squeeze_rows), np.sqrt(squeeze_rows ** 2 + squeeze_diagonal ** 2)


def get_even_piston_push(packing):
    """Every piston pushed with the same force per length of wall: the force of a piston is the wall length it stands for."""
    return packing.piston_length.copy()


def get_vertical_load_through_cut(packing, push, row_below):
    """
    The vertical part of the load carried through the contacts between row `row_below` and the row above it:
    returns (x of the middle of each such contact, push * |vertical part of the direction|).
    """
    contacts = np.flatnonzero((packing.contact_second >= 0)
                              & (packing.row_of_disc[np.maximum(packing.contact_first, 0)] == row_below)
                              & (packing.row_of_disc[np.maximum(packing.contact_second, 0)] == row_below + 1))
    middle = 0.5 * (packing.centres[packing.contact_first[contacts], 0] + packing.centres[packing.contact_second[contacts], 0])
    load = push[contacts] * np.abs(packing.direction_first[contacts, 1])
    return middle, load


def get_spread(positions, weights):
    """Standard deviation of the positions, weighted by the load (signed weights, summing to the total load)."""
    total = weights.sum()
    mean = (weights * positions).sum() / total
    return float(np.sqrt((weights * (positions - mean) ** 2).sum() / total))


# ----------------------------------------------------------------------------------------------
# Part 2: a plate of packed discs, trained through the pushes on the wall pistons (the only settings)
# ----------------------------------------------------------------------------------------------
import functools
import time

import torch

import discs
import optics

PLATE_SIZE = 96
DELAY_EPSILON = 1e-12
# kind -> packing, and the fixed turn of the packing against the first polarizer (added to every axis).
# Optional keys: plates (default 1), turns (a list of turns, one per plate, overrides `turn`), random_turns (each plate
# turned by its own angle, uniform in [0, pi/2), seeded), film (a fixed random polarizer film in place of the vertical
# analyzer, direction uniform in [0, pi) at every pixel, seeded).
PACKED_KINDS = {
    "square_aligned": dict(packing="square", turn=0.0),
    "square_diagonal": dict(packing="square", turn=math.pi / 4.0),
    "honeycomb": dict(packing="honeycomb", turn=0.0),
    "honeycomb_diagonal": dict(packing="honeycomb", turn=math.pi / 4.0),
    "square_film": dict(packing="square", turn=0.0, film=True),
    "honeycomb_film": dict(packing="honeycomb", turn=0.0, film=True),
    "square_stack2": dict(packing="square", turn=math.pi / 4.0, plates=2),
    "square_stack3": dict(packing="square", turn=math.pi / 4.0, plates=3),
    "square_stack3_random_turns": dict(packing="square", turn=0.0, plates=3, random_turns=True),
    "honeycomb_stack3": dict(packing="honeycomb", turn=math.pi / 4.0, plates=3),
}
for _packing in ("square", "honeycomb"):
    for _degrees in (11.25, 22.5, 33.75):
        PACKED_KINDS[f"{_packing}_turn_{_degrees}"] = dict(packing=_packing, turn=math.radians(_degrees))


@functools.lru_cache(maxsize=None)
def get_packed_model(packing_kind, size=PLATE_SIZE):
    """
    The packing, the equilibrium solved once, and the map from the 96 by 96 pixels of the plate to discs.
    Square: disc (row, column) is pixel (size - 1 - row, column), so that row 0 (the bottom wall) is the bottom of the
    picture. Honeycomb: the pixel centre (j + 1/2, i + 1/2) of the picture is scaled to the frame (x by width / size,
    y from the top by height / size) and the pixel takes the disc whose centre is nearest.
    """
    rows = size if packing_kind == "square" else int((size - 1) / HALF_ROW_SPACING) + 1
    packing = build_packing(packing_kind, rows, size)
    stiffness, compression = assemble_springs(packing)
    push_per_piston, residual = contact_pushes(packing, stiffness, compression)
    to_rows, to_diagonal = get_squeeze_matrices(packing)
    image_row, image_column = np.meshgrid(np.arange(size), np.arange(size), indexing="ij")
    if packing_kind == "square":
        pixel_disc = (size - 1 - image_row) * packing.columns + image_column
        pixel_distance = np.zeros(pixel_disc.shape)
    else:
        x = (image_column + 0.5) * packing.width / size
        y = packing.height * (1.0 - (image_row + 0.5) / size)
        pixel_distance, pixel_disc = cKDTree(packing.centres).query(np.stack([x.ravel(), y.ravel()], axis=1))
        pixel_disc = pixel_disc.reshape(size, size)
        pixel_distance = pixel_distance.reshape(size, size)
    return dict(packing=packing, push_per_piston=push_per_piston, residual=residual, to_rows=to_rows,
                to_diagonal=to_diagonal, pixel_disc=pixel_disc, pixel_distance=pixel_distance)


def to_torch_sparse(matrix):
    matrix = matrix.tocoo()
    return torch.sparse_coo_tensor(np.stack([matrix.row, matrix.col]), matrix.data, matrix.shape,
                                   dtype=torch.float64).coalesce()


def get_initial_raw_wall_push(count, seed):
    """Random pushes in [0, 1] (seeded), as raw settings: wall_push = softplus(raw) starts at those pushes."""
    generator = torch.Generator().manual_seed(20_000 + seed)
    push = torch.rand(count, generator=generator, dtype=torch.float64).clamp(min=1e-6)
    return torch.log(torch.expm1(push))


def get_random_turns(plates, seed):
    """One turn per plate, uniform in [0, pi/2), seeded by the run's seed."""
    generator = torch.Generator().manual_seed(30_000 + seed)
    return (torch.rand(plates, generator=generator, dtype=torch.float64) * (math.pi / 2.0)).tolist()


def get_random_film(size, seed):
    """The direction of the film at every pixel, uniform in [0, pi), seeded by the run's seed (a buffer, not a parameter)."""
    generator = torch.Generator().manual_seed(40_000 + seed)
    return torch.rand(size, size, generator=generator, dtype=torch.float32) * math.pi


class PackedDiscDevice(optics.Device):
    """
    The printed plate "linear3" with its polarizer plate swapped for packed discs pressed from the walls.
    The only trained numbers are the wall pushes `raw_wall_pushes[p]`, one per piston of plate p. The polarizer angles of
    the base class are frozen (and not used). The squeeze is computed in double precision, then cast to single in `apply_wave_plate`.

    Order of the light (as in `optics.Device.run_field`, where pol_stack3 is plate, aperture, gap, plate, aperture, gap, ...):
    for every plate: wave plate, aperture; between plates the gap (the design gap, the one `pol_stack3` uses); after the
    last plate the vertical analyzer (or the random film), then the last gap and the screen, as in the one-plate device.
    """

    def __init__(self, kind, seed=0, design_gap=None, device="cpu"):
        super().__init__("linear3", seed, design_gap=design_gap, device="cpu")
        self.kind = kind
        self.config_packed = PACKED_KINDS[kind]
        self.plate_count = self.config_packed.get("plates", 1)
        model = get_packed_model(self.config_packed["packing"], self.aperture_pixels)
        self.packing = model["packing"]
        for table in self.plates:
            table.requires_grad_(False)
        if self.config_packed.get("random_turns", False):
            self.turns = get_random_turns(self.plate_count, seed)
        elif "turns" in self.config_packed:
            self.turns = list(self.config_packed["turns"])
        else:
            self.turns = [self.config_packed["turn"]] * self.plate_count
        self.register_buffer("push_per_piston", torch.tensor(model["push_per_piston"], dtype=torch.float64), persistent=False)
        self.register_buffer("to_rows", to_torch_sparse(model["to_rows"]), persistent=False)
        self.register_buffer("to_diagonal", to_torch_sparse(model["to_diagonal"]), persistent=False)
        self.register_buffer("pixel_disc", torch.tensor(model["pixel_disc"].ravel(), dtype=torch.long), persistent=False)
        self.raw_wall_pushes = torch.nn.ParameterList([
            torch.nn.Parameter(get_initial_raw_wall_push(self.packing.number_of_pistons, seed + 1000 * plate))
            for plate in range(self.plate_count)])
        self.use_film = bool(self.config_packed.get("film", False))
        if self.use_film:
            self.register_buffer("film_angle", get_random_film(self.aperture_pixels, seed), persistent=False)
        self.to(device)

    @property
    def raw_wall_push(self):
        """The first plate's settings (the name of the one-plate device)."""
        return self.raw_wall_pushes[0]

    def get_wall_push(self, plate=0):
        return torch.nn.functional.softplus(self.raw_wall_pushes[plate])

    def get_push(self, plate=0):
        """The push of every contact of plate `plate`, linear in its wall pushes."""
        return self.push_per_piston @ self.get_wall_push(plate)

    def get_disc_plate(self, plate=0):
        """(axis, delay) of every disc: axis = half the angle of (rows, diagonal) plus the turn, delay = its length."""
        push = self.get_push(plate).unsqueeze(1)
        squeeze_rows = torch.sparse.mm(self.to_rows, push).squeeze(1)
        squeeze_diagonal = torch.sparse.mm(self.to_diagonal, push).squeeze(1)
        axis = 0.5 * torch.atan2(squeeze_diagonal, squeeze_rows) + self.turns[plate]
        delay = torch.sqrt(squeeze_rows ** 2 + squeeze_diagonal ** 2 + DELAY_EPSILON)
        return axis, delay

    def get_pixel_plate(self, plate=0):
        """(axis, delay) of every pixel of the 96 by 96 plate, each (96, 96)."""
        axis, delay = self.get_disc_plate(plate)
        size = self.aperture_pixels
        return axis[self.pixel_disc].reshape(size, size), delay[self.pixel_disc].reshape(size, size)

    def run_field(self, field):
        for plate in range(self.plate_count):
            axis, delay = self.get_pixel_plate(plate)
            field = discs.apply_wave_plate(field, self.embed(axis), self.embed(delay))
            field = optics.apply_aperture(field, self.aperture_mask)
            if plate < self.plate_count - 1:
                field = optics.propagate(field, self.gap, self.pixel, self.transfer)
        if self.use_film:
            field = optics.apply_polarizer_plate(field, self.embed(self.film_angle))
        else:
            field = optics.apply_linear_analyzer(field, "v")
        field = optics.propagate(field, self.gap, self.pixel, self.transfer)
        return (field.abs() ** 2).sum(dim=1)


def count_trained_settings(model):
    return int(sum(parameter.numel() for parameter in model.parameters() if parameter.requires_grad))


def train_packed_device(kind, seed, train_images, train_labels, epochs, batch_size=100, learning_rate=0.1,
                        temperature=100.0, light_weight=1.0, device="cpu", design_gap=None, log=None):
    """The recipe of `discs.train_disc_device` (Adam, cosine decay to zero, `optics.get_loss`, same digit order)."""
    model = PackedDiscDevice(kind, seed, design_gap=design_gap, device=device)
    parameters = [parameter for parameter in model.parameters() if parameter.requires_grad]
    optimizer = torch.optim.Adam(parameters, lr=learning_rate)
    steps_per_epoch = train_images.shape[0] // batch_size
    total_steps = epochs * steps_per_epoch
    scheduler = torch.optim.lr_scheduler.LambdaLR(
        optimizer, lambda step: 0.5 * (1.0 + math.cos(math.pi * step / total_steps)))
    generator = torch.Generator(device="cpu").manual_seed(1000 + seed)
    history = []
    model.train()
    for epoch in range(epochs):
        order = torch.randperm(train_images.shape[0], generator=generator).to(train_images.device)
        loss_sum = torch.zeros((), device=train_images.device)
        delivered_sum = torch.zeros((), device=train_images.device)
        started = time.time()
        for step in range(steps_per_epoch):
            chosen = order[step * batch_size:(step + 1) * batch_size]
            window_sums, _, light_in = model(train_images[chosen])
            loss, _, delivered = optics.get_loss(window_sums, light_in, train_labels[chosen], temperature, light_weight)
            optimizer.zero_grad(set_to_none=True)
            loss.backward()
            optimizer.step()
            scheduler.step()
            loss_sum += loss.detach()
            delivered_sum += delivered
        record = dict(epoch=epoch, loss=float(loss_sum) / steps_per_epoch, delivered=float(delivered_sum) / steps_per_epoch,
                      seconds=time.time() - started)
        history.append(record)
        if log is not None:
            log(f"  {kind} seed {seed} epoch {epoch}: loss {record['loss']:.4f} delivered(train) {record['delivered']:.4f} "
                f"{record['seconds']:.1f}s")
    return model, history
