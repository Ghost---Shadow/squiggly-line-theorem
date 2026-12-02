"""Diagrams for chapter 53 (gated layers: SwiGLU, products and squiggles).

Both are schematics drawn from the numbers of the chapter's examples. Nothing is hand-placed: every curve and
every number written on a picture is computed here, and the numbers the chapter quotes are asserted.

    python experiments/connections/draw_gated_layers_diagrams.py

Diagram 1 (gated-layers-by-hand.png): one gated unit with a 1 at position 0 in the gate and a 1 at position 1
in the value (a) multiplies two numbers, (b) gives the parity of two bits, and (c) the product a * b on the box
of size 2: the change in one factor and in both factors.
Diagram 2 (gated-layers-squiggles.png): the squiggles along a line. A bilinear layer is a quadratic (at most 2),
a ReLU layer with 3 units is the saw (3, and at most 4 by the Lean), one swish unit swish(t) * (t - 2) makes 3.
"""
import itertools
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, Rectangle
import numpy as np
import seaborn as sns

FIGURES = Path(__file__).resolve().parents[2] / "book" / "figures"
palette = sns.color_palette("deep")
BLUE, ORANGE, GREEN, RED, PURPLE, BROWN, GREY = (palette[0], palette[1], palette[2], palette[3],
                                                 palette[4], palette[5], palette[7])


def sigmoid(value):
    return 1.0 / (1.0 + np.exp(-value))


def swish(value):
    return value * sigmoid(value)


def readout(weights, inputs):
    """One linear readout: each input times its weight, added up (GET_READOUT)."""
    return sum(weight * entry for weight, entry in zip(weights, inputs))


def gated_unit(gate_weights, value_weights, inputs):
    """The plain gated unit: the product of two readouts (GET_GATED_UNIT)."""
    return readout(gate_weights, inputs) * readout(value_weights, inputs)


def bit_sign(bit):
    return -1 if bit else 1                                      # GET_BIT_SIGN: off is +1, on is -1


def parity(bits):
    return sum(bits) % 2                                         # 0 if an even number are on


GATE_WEIGHTS = (1, 0)     # a 1 at position 0
VALUE_WEIGHTS = (0, 1)    # a 1 at position 1

# ---- The numbers of the by-hand example, each computed here and asserted against the chapter's text.
EXAMPLE_INPUT = (3, -2)
gate_readout = readout(GATE_WEIGHTS, EXAMPLE_INPUT)
value_readout = readout(VALUE_WEIGHTS, EXAMPLE_INPUT)
example_output = gated_unit(GATE_WEIGHTS, VALUE_WEIGHTS, EXAMPLE_INPUT)
assert (gate_readout, value_readout, example_output) == (3, -2, -6)
assert example_output == EXAMPLE_INPUT[0] * EXAMPLE_INPUT[1]

cases = []
for bits in itertools.product([0, 1], repeat=2):
    signs = tuple(bit_sign(bit) for bit in bits)
    output = gated_unit(GATE_WEIGHTS, VALUE_WEIGHTS, signs)
    parity_from_unit = (1 - output) / 2
    assert parity_from_unit == parity(bits)                      # the Lean statement, four cases
    cases.append((bits, signs, output, parity_from_unit))
assert [case[2] for case in cases] == [1, -1, -1, 1]             # the chapter's table
assert [case[3] for case in cases] == [0, 1, 1, 0]

BOX = 2.0                 # the box size R of the example
MOVE = 0.5                # how far a factor is moved
ONE_FACTOR_FROM, ONE_FACTOR_TO = (1.0, BOX), (1.0 + MOVE, BOX)   # one factor moves, the other is at R
CORNER_FROM, CORNER_TO = (BOX, BOX), (BOX - MOVE, BOX - MOVE)    # both factors move, the corner pair
one_factor_change = abs(ONE_FACTOR_TO[0] * ONE_FACTOR_TO[1] - ONE_FACTOR_FROM[0] * ONE_FACTOR_FROM[1])
corner_change = abs(CORNER_FROM[0] * CORNER_FROM[1] - CORNER_TO[0] * CORNER_TO[1])
assert one_factor_change == BOX * MOVE == 1.0                    # exactly R times the move
assert corner_change == 1.75                                     # 4 - 2.25
assert corner_change <= BOX * (MOVE + MOVE) == 2.0               # R times the sum of the two moves
assert corner_change / MOVE == 2 * BOX - MOVE == 3.5             # ratio 2R - move, below 2R = 4
assert corner_change / MOVE <= 2 * BOX

# ---- Diagram 1: the example by hand.
figure = plt.figure(figsize=(13, 4.9), constrained_layout=True)
grid = figure.add_gridspec(1, 3, width_ratios=[1.35, 1.0, 1.0])

# panel (a): the wiring of one gated unit, with the example numbers
axis = figure.add_subplot(grid[0, 0])
axis.set_xlim(0, 10.6)
axis.set_ylim(0, 8)
axis.axis("off")
axis.set_title("(a) One gated unit with a 1 in the gate and a 1 in the value", fontsize=10)


def box(centre, text, colour, width=2.5, height=1.2, fontsize=9):
    x, y = centre
    axis.add_patch(FancyBboxPatch((x - width / 2, y - height / 2), width, height, boxstyle="round,pad=0.1",
                                  fc="white", ec=colour, lw=1.8))
    axis.text(x, y, text, ha="center", va="center", fontsize=fontsize)


def arrow(start, end, colour=GREY, label=None, label_at=0.5, offset=(0, 0.3)):
    axis.annotate("", xy=end, xytext=start,
                  arrowprops=dict(arrowstyle="-|>", color=colour, lw=1.4, shrinkA=0, shrinkB=0, mutation_scale=11))
    if label:
        x = start[0] + label_at * (end[0] - start[0]) + offset[0]
        y = start[1] + label_at * (end[1] - start[1]) + offset[1]
        axis.text(x, y, label, ha="center", va="center", fontsize=8, color=colour,
                  bbox=dict(boxstyle="round,pad=0.12", fc="white", ec="none"))


box((1.1, 6.0), f"input 0\n= {EXAMPLE_INPUT[0]}", BLUE, width=1.7, height=1.3)
box((1.1, 2.0), f"input 1\n= {EXAMPLE_INPUT[1]}", BLUE, width=1.7, height=1.3)
box((5.0, 6.6), f"gate readout\nweights {GATE_WEIGHTS}\n= {gate_readout}", PURPLE, width=2.6, height=1.7)
box((5.0, 1.4), f"value readout\nweights {VALUE_WEIGHTS}\n= {value_readout}", PURPLE, width=2.6, height=1.7)
arrow((2.0, 6.15), (3.65, 6.5), label="weight 1", label_at=0.45, offset=(0, 0.45))
arrow((2.0, 5.5), (3.65, 2.0), colour=GREY, label="weight 0", label_at=0.28, offset=(-0.15, 0.0))
arrow((2.0, 2.5), (3.65, 6.0), colour=GREY)
arrow((2.0, 1.85), (3.65, 1.5), label="weight 1", label_at=0.45, offset=(0, -0.5))
axis.add_patch(Circle((7.6, 4.0), 0.6, fc="white", ec=GREEN, lw=1.8))
axis.text(7.6, 4.0, "×", ha="center", va="center", fontsize=15)
arrow((6.3, 6.3), (7.35, 4.55))
arrow((6.3, 1.7), (7.35, 3.45))
box((9.1, 4.0), f"output\n{gate_readout} × ({value_readout})\n= {example_output}", GREEN, width=1.7, height=1.7, fontsize=8.5)
arrow((8.2, 4.0), (8.6, 4.0))
axis.text(5.0, 4.0, "the crossed arrows carry\nweight 0, so they add nothing", ha="center", va="center", fontsize=7.5, color=GREY)

# panel (b): the four cases of two bits
axis = figure.add_subplot(grid[0, 1])
axis.set_xlim(0, 2)
axis.set_ylim(0, 2)
axis.set_aspect("equal")
axis.set_xticks([])
axis.set_yticks([])
axis.set_title("(b) The four cases: the parity of two bits", fontsize=10)
for bits, signs, output, parity_from_unit in cases:
    column, row = bits[0], 1 - bits[1]
    colour = ORANGE if parity_from_unit == 1 else BLUE
    axis.add_patch(Rectangle((column, row), 1, 1, fc=colour, alpha=0.22, ec=colour, lw=1.6))
    axis.text(column + 0.5, row + 0.5,
              f"bits {bits[0]}, {bits[1]}\nsigns {signs[0]:+d}, {signs[1]:+d}\noutput {output:+d}\n"
              f"(1 - ({output:+d})) / 2 = {parity_from_unit:g}\nparity {parity(bits)}",
              ha="center", va="center", fontsize=8)
for spine in axis.spines.values():
    spine.set_visible(False)
axis.text(1, -0.12, "first bit: off (left), on (right)", ha="center", va="top", fontsize=8, color=GREY)
axis.text(-0.04, 1, "second bit: on (below), off (above)", ha="right", va="center", fontsize=8, color=GREY, rotation=90)

# panel (c): the product on the box of size 2
axis = figure.add_subplot(grid[0, 2])
values = np.linspace(-BOX - 0.4, BOX + 0.4, 241)
first_grid, second_grid = np.meshgrid(values, values)
colour_map = sns.blend_palette([ORANGE, "white", BLUE], as_cmap=True)
mesh = axis.pcolormesh(first_grid, second_grid, first_grid * second_grid, cmap=colour_map, shading="auto",
                       vmin=-(BOX + 0.4) ** 2, vmax=(BOX + 0.4) ** 2)
axis.contour(first_grid, second_grid, first_grid * second_grid, levels=[-4, -2, -1, 1, 2, 4], colors=[GREY],
             linewidths=0.6)
axis.add_patch(Rectangle((-BOX, -BOX), 2 * BOX, 2 * BOX, fc="none", ec="black", lw=1.4))
axis.annotate("", xy=ONE_FACTOR_TO, xytext=ONE_FACTOR_FROM,
              arrowprops=dict(arrowstyle="-|>", color=PURPLE, lw=2.2, shrinkA=0, shrinkB=0, mutation_scale=12))
axis.annotate("", xy=CORNER_TO, xytext=CORNER_FROM,
              arrowprops=dict(arrowstyle="-|>", color=RED, lw=2.2, shrinkA=0, shrinkB=0, mutation_scale=12))
axis.plot([ONE_FACTOR_FROM[0], ONE_FACTOR_TO[0]], [ONE_FACTOR_FROM[1]] * 2, "o", color=PURPLE, ms=4)
axis.plot([CORNER_FROM[0], CORNER_TO[0]], [CORNER_FROM[1], CORNER_TO[1]], "o", color=RED, ms=4)
axis.text(-1.9, 1.05, f"purple: one factor moves {MOVE:g}, the other\nis box_size = {BOX:g}: product 2 to 3,\nchange {one_factor_change:g} = box_size × {MOVE:g}",
          fontsize=7.5, color=PURPLE, va="center", ha="left", bbox=dict(boxstyle="round,pad=0.2", fc="white", ec=PURPLE, alpha=0.9))
axis.text(-1.9, -1.0, f"red: both move {MOVE:g}: product 4 to\n2.25, change {corner_change:g}; per larger\nmove {corner_change / MOVE:g}, below 2 × box_size = {2 * BOX:g}",
          fontsize=7.5, color=RED, va="center", ha="left", bbox=dict(boxstyle="round,pad=0.2", fc="white", ec=RED, alpha=0.9))
axis.set_xlim(-BOX - 0.4, BOX + 0.4)
axis.set_ylim(-BOX - 0.4, BOX + 0.4)
axis.set_aspect("equal")
axis.set_xlabel("first factor")
axis.set_ylabel("second factor")
axis.set_title(f"(c) A product on the box, box_size = {BOX:g}", fontsize=10)
figure.savefig(FIGURES / "gated-layers-by-hand.png", dpi=150)
plt.close(figure)

# ---- Diagram 2: squiggles along a line. A squiggle is one crossing of a level.


def count_crossings(function, level, low, high, points=200001):
    """Number of sign changes of function(t) - level on a fine grid of [low, high]."""
    grid_t = np.linspace(low, high, points)
    signs = np.sign(function(grid_t) - level)
    return int(np.sum(signs[:-1] * signs[1:] < 0)), grid_t


def crossing_points(function, level, grid_t):
    values_here = function(grid_t) - level
    index = np.where(np.sign(values_here[:-1]) * np.sign(values_here[1:]) < 0)[0]
    return [float(grid_t[i] - values_here[i] * (grid_t[i + 1] - grid_t[i]) / (values_here[i + 1] - values_here[i]))
            for i in index]


def relu(values_in):
    return np.maximum(values_in, 0.0)


def quadratic_layer(t):
    """One gated unit along a line: gate readout t, value readout 2 - t. A bilinear layer is a quadratic."""
    return t * (2.0 - t)


SAW_GAINS = (1.0, -2.0, 2.0)          # kinks at t = 0, 1, 2


def saw_layer(t):
    return sum(gain * relu(t - kink) for kink, gain in zip(range(3), SAW_GAINS))


def swish_unit(t):
    """One swish unit along a line: gate readout t, value readout t - 2."""
    return swish(t) * (t - 2.0)


PANELS = [
    dict(function=quadratic_layer, level=0.75, checkpoints=[0.0, 1.0, 2.0], span=(-0.55, 2.55), squiggles=2,
         ylim=(-1.7, 1.4), colour=PURPLE,
         title="(a) A bilinear layer: a quadratic\nat most 2 squiggles, for any number of units",
         curve_label="gate position, value 2 - position"),
    dict(function=saw_layer, level=0.5, checkpoints=[0.0, 1.0, 2.0, 3.0], span=(-0.7, 3.5), squiggles=3,
         ylim=(-0.35, 1.9), colour=PURPLE,
         title="(b) A ReLU layer with unit_count = 3: the saw\n3 squiggles, at most unit_count + 1 = 4 by the Lean",
         curve_label="gains 1, -2, 2, kinks at position 0, 1, 2"),
    dict(function=swish_unit, level=0.5, checkpoints=[-6.0, -1.0, 1.0, 3.0], span=(-7.0, 3.35), squiggles=3,
         ylim=(-1.3, 3.7), colour=PURPLE,
         title="(c) One swish unit: 3 squiggles with 1 unit\n8 parameters at input_count = 2; a ReLU layer needs 9",
         curve_label="swish(position) × (position - 2)"),
]
figure, axes = plt.subplots(1, 3, figsize=(13.5, 4.6), constrained_layout=True)
for axis, panel in zip(axes, PANELS):
    function, level = panel["function"], panel["level"]
    count, grid_t = count_crossings(function, level, *panel["span"])
    assert count == panel["squiggles"], (panel["title"], count)
    crossings = crossing_points(function, level, grid_t)
    for index, checkpoint in enumerate(panel["checkpoints"]):         # below at even, above at odd (MAKES_SQUIGGLES)
        value_here = float(function(np.array([checkpoint]))[0])
        assert (value_here < level) == (index % 2 == 0), (panel["title"], checkpoint)
    axis.plot(grid_t[::50], function(grid_t[::50]), color=panel["colour"], lw=2.2, label=panel["curve_label"])
    axis.axhline(level, color=GREY, lw=1.4, ls="--", label=f"level {level:g}")
    for index, checkpoint in enumerate(panel["checkpoints"]):
        value_here = float(function(np.array([checkpoint]))[0])
        axis.plot([checkpoint], [value_here], "o", ms=7, color=BLUE if index % 2 == 0 else ORANGE, zorder=5,
                  label=("checkpoint below the level" if index == 0 else
                         "checkpoint above the level" if index == 1 else None))
        axis.annotate(f"c{index}", (checkpoint, value_here), textcoords="offset points", xytext=(0, 9),
                      ha="center", fontsize=8)
    for crossing in crossings:
        axis.plot([crossing], [level], "x", ms=9, mew=2, color="black", zorder=6,
                  label="crossing = one squiggle" if crossing == crossings[0] else None)
    axis.set_ylim(*panel["ylim"])
    axis.set_xlim(*panel["span"])
    axis.set_xlabel("position along the line")
    axis.set_title(panel["title"], fontsize=10)
    axis.legend(fontsize=7.5, loc="best")
axes[0].set_ylabel("output of the layer")

# the numbers of the chapter
assert [quadratic_layer(point) for point in (0.0, 1.0, 2.0)] == [0.0, 1.0, 0.0]
assert [float(saw_layer(np.array([float(point)]))[0]) for point in range(4)] == [0.0, 1.0, 0.0, 1.0]
assert abs(float(swish_unit(np.array([-1.0]))[0]) - 0.8068) < 5e-5            # c1
assert abs(float(swish_unit(np.array([1.0]))[0]) - (-0.7311)) < 5e-5          # c2
assert abs(float(swish_unit(np.array([3.0]))[0]) - 2.8577) < 5e-5             # c3
assert 1 * (2 * 2 + 3) + 1 == 8                                              # one gated unit at d = 2
assert (3 - 1) * (2 + 2) + 1 == 9                                            # ReLU: (k - 1)(d + 2) + 1 at k = 3
figure.savefig(FIGURES / "gated-layers-squiggles.png", dpi=150)
plt.close(figure)

print("saved both; one-factor change", one_factor_change, "corner change", corner_change,
      "ratio", corner_change / MOVE, "; parity cases", [case[3] for case in cases],
      "; squiggles", [panel["squiggles"] for panel in PANELS])
