"""
packed.py

Utils (functions only, no experiment) for rubber discs packed in a frame and pressed from the walls.
The model is book/notes/networks/packed-discs.md, section 2 and 3. The experiments are in packed_discs.ipynb.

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
