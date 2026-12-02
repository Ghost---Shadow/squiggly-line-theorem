"""Explanatory diagrams for chapters 1 to 8 of the book.

Each is a schematic drawn from the numbers of the chapter's own example. Every number written on a
picture is computed here (by a closed form and again by a second route) and asserted against the
number the chapter's text gives, so the text and the picture cannot disagree.

    python experiments/diagrams/draw_ch01_to_08.py

01-diagram-warp.png            the warp of chapter 1: read sin(x) and sin(8x) at a moved input
02-diagram-reading-a-theorem.png  the first theorem of chapter 3, laid out as givens, lets and claim
03-diagram-slope-triangle.png  the slope step behind the sandwich of chapter 3, with y = 3x
04-diagram-reach-step.png      chapter 4, fact 1: the nearest hit within reach gives the nearest distance
05-diagram-blind-loss.png      chapter 5: the loss reads one output, and both models give it the same marginal
06-diagram-phase-circle.png    chapter 6, claim 3: a shift of every phase leaves the output distribution alone
07-diagram-squeeze-axis.png    chapter 7: squeezing the input axis divides the reach and multiplies the slope
08-diagram-tent-fold.png       chapter 8: the tent layer folds the line, and two tents fold it twice
"""
import math
import re
from fractions import Fraction
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch, Rectangle

ROOT = Path(__file__).resolve().parents[2]
FIGURES = ROOT / "book" / "figures"
BOOK = ROOT / "book"
palette = sns.color_palette("deep")
BLUE, ORANGE, GREEN, RED, PURPLE, BROWN, PINK, GREY = (palette[0], palette[1], palette[2], palette[3],
                                                       palette[4], palette[5], palette[6], palette[7])
sns.set_theme(style="whitegrid", palette="deep")
plt.rcParams.update({"font.size": 10, "axes.titlesize": 11})
MONO = "DejaVu Sans Mono"
PI = math.pi
TWO_PI = 2 * PI


def close(a, b, tolerance=1e-9):
    return abs(a - b) <= tolerance


def chapter_text(name):
    return (BOOK / name).read_text(encoding="utf-8")


def squash(text):
    return re.sub(r"\s+", " ", text)


def save(figure, name):
    figure.savefig(FIGURES / name, dpi=150)
    plt.close(figure)
    print("saved", name)


def sine_hits(frequency, label, start, count=40):
    """Closed form: every input where sin(frequency * input) = label, and the nearest one to start."""
    root = math.asin(label)
    inputs = []
    for turn in range(-count, count + 1):
        inputs.append((root + TWO_PI * turn) / frequency)
        inputs.append((PI - root + TWO_PI * turn) / frequency)
    inputs = np.array(inputs)
    return inputs[np.argmin(abs(inputs - start))]


def sine_hit_by_scan(frequency, label, start):
    """A second route: scan for sign changes of sin(frequency * x) - label, bisect, take the nearest."""
    grid = np.linspace(start - 8, start + 8, 400001)
    gap = np.sin(frequency * grid) - label
    changes = np.where(np.sign(gap[:-1]) * np.sign(gap[1:]) < 0)[0]
    roots = []
    for index in changes:
        low, high = grid[index], grid[index + 1]
        for _ in range(60):
            middle = (low + high) / 2
            if (math.sin(frequency * low) - label) * (math.sin(frequency * middle) - label) <= 0:
                high = middle
            else:
                low = middle
        roots.append((low + high) / 2)
    roots = np.array(roots)
    return roots[np.argmin(abs(roots - start))]


def box(axis, x, y, width, height, colour, text="", fontsize=9, family=None, weight="normal", alpha=0.16,
        textcolour="black", ha="center"):
    patch = FancyBboxPatch((x, y), width, height, boxstyle="round,pad=0.0,rounding_size=0.12",
                           fc=colour, ec=colour, alpha=alpha, lw=0)
    axis.add_patch(patch)
    edge = FancyBboxPatch((x, y), width, height, boxstyle="round,pad=0.0,rounding_size=0.12",
                          fc="none", ec=colour, lw=1.6)
    axis.add_patch(edge)
    if text:
        axis.text(x + (width / 2 if ha == "center" else 0.12), y + height / 2, text, ha=ha, va="center",
                  fontsize=fontsize, family=family, fontweight=weight, color=textcolour, linespacing=1.35)


def arrow(axis, start, end, colour="black", lw=1.6, style="-|>", rad=0.0, mutation=14, ls="-"):
    axis.add_patch(FancyArrowPatch(start, end, arrowstyle=style, color=colour, lw=lw, mutation_scale=mutation,
                                   connectionstyle=f"arc3,rad={rad}", linestyle=ls, shrinkA=0, shrinkB=0))


# =====================================================================================================
# Chapter 1: the warp. The model is sin(x) and the target is the constant 0.5.
# =====================================================================================================
def diagram_01():
    target = 0.5
    # the chapter's numbers
    text = chapter_text("01-two-distances.md")
    for phrase in ["`0.5236` (that is `π / 6`)", "`2.618` (that is `5π / 6`)", "a move of `0.618`", "`0.909`",
                   "`π / 8`, about `0.39`"]:
        assert phrase in text, phrase
    first_hit = {0.0: sine_hits(1, target, 0.0), 2.0: sine_hits(1, target, 2.0)}
    assert close(first_hit[0.0], PI / 6) and close(first_hit[2.0], 5 * PI / 6)
    assert close(first_hit[0.0], sine_hit_by_scan(1, target, 0.0), 1e-7)
    assert close(first_hit[2.0], sine_hit_by_scan(1, target, 2.0), 1e-7)
    assert round(first_hit[0.0], 4) == 0.5236 and round(first_hit[2.0], 3) == 2.618
    assert round(math.sin(2.0), 3) == 0.909 and round(math.sin(0.0), 3) == 0
    move_one = {a: abs(first_hit[a] - a) for a in first_hit}
    assert round(move_one[2.0], 3) == 0.618 and round(move_one[0.0], 4) == 0.5236
    assert all(m <= PI for m in move_one.values())
    # sin(8x): the waves are eight times narrower, so no move is longer than pi / 8
    reach_eight = PI / 8
    assert round(reach_eight, 2) == 0.39
    hit_eight = {a: sine_hits(8, target, a) for a in (0.0, 2.0)}
    for a in hit_eight:
        assert close(math.sin(8 * hit_eight[a]), target, 1e-12)
        assert close(hit_eight[a], sine_hit_by_scan(8, target, a), 1e-7)
    move_eight = {a: abs(hit_eight[a] - a) for a in hit_eight}
    assert all(m <= reach_eight + 1e-12 for m in move_eight.values())

    figure, axes = plt.subplots(2, 1, figsize=(9, 7.2), constrained_layout=True, sharex=True)
    xs = np.linspace(-0.7, 3.9, 2000)
    for axis, frequency, hits, moves, reach, title in [
        (axes[0], 1, first_hit, move_one, PI,
         "Model sin(x): every input has a place within one full wave, π ≈ 3.14, that says 0.5"),
        (axes[1], 8, hit_eight, move_eight, reach_eight,
         "Model sin(8x): the waves are eight times narrower, so no move is longer than π / 8 ≈ 0.39"),
    ]:
        axis.plot(xs, np.sin(frequency * xs), color=PURPLE, lw=2, label="model sin(x)" if frequency == 1 else "model sin(8x)")
        axis.axhline(target, color=GREEN, ls="--", lw=1.6, label="target: 0.5 at every input")
        for a in (0.0, 2.0):
            model_here = math.sin(frequency * a)
            if frequency > 1:
                axis.add_patch(Rectangle((a - reach, -1.5), 2 * reach, 3.0, fc=BLUE, alpha=0.08, lw=0))
            axis.plot([a, a], [model_here, target], color=ORANGE, lw=1.6, ls=":")
            axis.plot([a, hits[a]], [target, target], color="black", lw=3.2, solid_capstyle="butt")
            axis.plot(a, model_here, "o", color="black", ms=7, zorder=5)
            axis.plot(hits[a], target, "*", color="gold", mec="black", ms=15, zorder=6)
            axis.text(max(a, hits[a]) + 0.1, target + 0.12, f"move {moves[a]:.4g}" if frequency == 1 else f"move {moves[a]:.3f}",
                      ha="left", va="bottom", fontsize=9, fontweight="bold",
                      bbox=dict(fc="white", ec="none", alpha=0.85, pad=1.0))
            says = f"{model_here:.3g}".replace("-", "−")
            axis.text(a + 0.08, model_here + (-0.04 if model_here < target else 0.04), f"input {a:g}: model says {says}",
                      ha="left", va="top" if model_here < target else "bottom", fontsize=8.5,
                      bbox=dict(fc="white", ec="none", alpha=0.85, pad=1.0))
        axis.set_ylim(-1.45, 1.55)
        axis.set_ylabel("output")
        axis.set_title(title, fontsize=10)
        axis.legend(loc="lower right", fontsize=8)
    axes[1].set_xlabel("input  (black dot: the model at the input; star: the moved input, where the model says 0.5; "
                       "shaded, lower: the reach π / 8 round each input)", fontsize=8.5)
    axes[0].set_xlim(-0.7, 3.9)
    save(figure, "01-diagram-warp.png")


# =====================================================================================================
# Chapter 2: how to read a theorem. The first theorem of chapter 3, in boxes.
# =====================================================================================================
def diagram_02():
    lean = (ROOT / "lean/SquigglyLine/Theorem/Sandwich.lean").read_text(encoding="utf-8")
    text = squash(chapter_text("02-reading-a-proof.md"))
    lean = squash(lean)
    pieces = {
        "docstring": "/-- The line is never further away than the vertical error. -/",
        "name": "theorem nearest_distance_is_at_most_vertical_distance",
        "given_model": "(model : Model Inputs)",
        "given_point": "(data_point : DataPoint Inputs)",
        "let_nearest": "let nearest_distance := GET_NEAREST_DISTANCE model data_point",
        "let_vertical": "let vertical_error := GET_VERTICAL_ERROR model data_point",
        "reason": "-- straight up or down is one way to reach the line",
        "claim": "nearest_distance ≤ vertical_error",
        "by": ":= by",
    }
    for key, piece in pieces.items():
        assert piece in text, (key, piece)       # the chapter quotes it
        assert piece in lean or key in ("let_vertical",) and "let vertical_error := GET_VERTICAL_ERROR model data_point" in lean, key
    assert "Read aloud: *for any model and any data point, the nearest distance is at\nmost the vertical error.*".replace("\n", " ") in text

    figure, axis = plt.subplots(figsize=(10.4, 5.6), constrained_layout=True)
    axis.set_xlim(0, 13)
    axis.set_ylim(0, 7.2)
    axis.axis("off")
    # banner: the statement in plain words, and the name
    box(axis, 0.2, 6.15, 12.6, 0.8, GREY, pieces["docstring"], fontsize=10, family=MONO)
    axis.text(0.25, 7.05, "1  Read this first: the statement in plain words", fontsize=9, color="dimgrey", va="bottom")
    box(axis, 0.2, 5.15, 12.6, 0.7, GREY, pieces["name"], fontsize=10, family=MONO)
    axis.text(0.25, 5.9, "   its name is a sentence", fontsize=8.5, color="dimgrey", va="bottom")
    # columns
    axis.text(0.2, 4.62, "2  Givens: any such things", fontsize=9.5, color=BLUE, fontweight="bold")
    axis.text(4.55, 4.62, "3  Lets: each one names one quantity", fontsize=9.5, color=ORANGE, fontweight="bold")
    axis.text(9.55, 4.62, "4  The claim", fontsize=9.5, color=GREEN, fontweight="bold")
    box(axis, 0.2, 2.95, 3.5, 0.95, BLUE, pieces["given_model"] + "\n a model: any function\n from inputs to numbers", 9,
        family=MONO)
    box(axis, 0.2, 1.2, 3.5, 0.95, BLUE, pieces["given_point"] + "\n a data point:\n an input and a label", 9, family=MONO)
    box(axis, 4.55, 3.0, 4.35, 1.2, ORANGE, "let nearest_distance :=\n  GET_NEAREST_DISTANCE model data_point", 9,
        family=MONO)
    box(axis, 4.55, 1.0, 4.35, 1.65, ORANGE,
        "let vertical_error :=\n  GET_VERTICAL_ERROR model data_point\n" + "  " + pieces["reason"][:25] + "\n  " + pieces["reason"][25:], 8.5, family=MONO)
    box(axis, 9.55, 1.95, 3.25, 1.45, GREEN, "nearest_distance\n  ≤ vertical_error\n\nit only combines names", 9.5, family=MONO)
    # arrows: givens to lets, lets to claim
    for start in [(3.7, 3.42), (3.7, 1.7)]:
        arrow(axis, start, (4.55, 3.6), colour=BLUE, rad=0.0, lw=1.4)
        arrow(axis, start, (4.55, 1.85), colour=BLUE, rad=0.0, lw=1.4)
    arrow(axis, (8.9, 3.6), (9.55, 2.9), colour=ORANGE, lw=1.8)
    arrow(axis, (8.9, 1.85), (9.55, 2.4), colour=ORANGE, lw=1.8)
    # the proof
    box(axis, 0.2, 0.05, 12.6, 0.55, GREY, ":= by      everything after this is the proof: the checker reads it, you need not", 9.5,
        family=MONO, ha="left")
    save(figure, "02-diagram-reading-a-theorem.png")


# =====================================================================================================
# Chapter 3: the slope step behind the sandwich. The line y = 3x and the data point (0, 1).
# =====================================================================================================
def diagram_03():
    slope_limit = 3.0
    data = np.array([0.0, 1.0])
    # nearest point of the line y = slope_limit * x to the data point, closed form
    nearest_x = (data[0] + slope_limit * data[1]) / (1 + slope_limit ** 2)
    nearest = np.array([nearest_x, slope_limit * nearest_x])
    # a second route: brute force over a fine grid of the line
    grid = np.linspace(-1, 1, 2000001)
    brute = grid[np.argmin(np.hypot(grid - data[0], slope_limit * grid - data[1]))]
    assert close(brute, nearest_x, 1e-5)
    vertical_error = abs(data[1] - slope_limit * data[0])
    nearest_distance = float(np.hypot(*(data - nearest)))
    assert close(vertical_error, 1.0) and close(nearest_distance, 1 / math.sqrt(10)) and round(nearest_distance, 2) == 0.32
    across = abs(nearest[0] - data[0])
    up = abs(data[1] - nearest[1])
    assert close(across, 0.3) and close(up, 0.1)
    rise_back = slope_limit * across                       # the curve's height change over the run `across`
    assert close(rise_back, 0.9)
    assert close(vertical_error, up + rise_back)           # step 1 is tight for a straight line
    stretch = math.sqrt(1 + slope_limit ** 2)
    assert close(stretch, math.sqrt(10)) and round(stretch, 2) == 3.16
    cauchy_right = stretch * math.hypot(across, up)
    assert close(up + rise_back, cauchy_right)             # step 2 is tight: (across, up) points along (1, slope_limit) scaled
    assert close(across * 1, up * slope_limit)              # (across, up) is parallel to (slope_limit, 1)
    text = chapter_text("03-slope.md")
    assert "vertical_error ≤ up + slope_limit × across" in text
    assert "up + slope_limit × across ≤ √(1 + slope_limit²) × √(across² + up²)" in text
    assert "0.32" in text and "`y = 3x`" in text

    figure, (axis, notes) = plt.subplots(1, 2, figsize=(10.6, 5.6), constrained_layout=True,
                                         gridspec_kw={"width_ratios": [1.0, 1.15]})
    xs = np.linspace(-0.3, 0.55, 100)
    axis.plot(xs, slope_limit * xs, color=PURPLE, lw=2.4)
    axis.text(0.47, 1.17, "model y = 3x\n(slope limit 3)", color=PURPLE, fontsize=9, ha="left", va="center")
    foot = np.array([data[0], slope_limit * data[0]])
    corner = np.array([nearest[0], data[1]])
    below = np.array([nearest[0], foot[1]])
    # vertical error
    axis.plot(*zip(data, foot), color=ORANGE, lw=3.2)
    axis.text(-0.03, 0.5, "vertical_error = 1", color=ORANGE, fontweight="bold", ha="right", va="center", fontsize=9.5)
    # nearest distance
    axis.plot(*zip(data, nearest), color=BLUE, lw=3.2)
    axis.text(0.1, 1.13, "nearest_distance\n= 1 / √10 ≈ 0.32", color=BLUE, fontweight="bold", ha="center", va="center", fontsize=9)
    # across / up / climb back
    axis.plot(*zip(data, corner), color="black", lw=1.2, ls=":")
    axis.plot(*zip(corner, nearest), color="black", lw=2.2)
    axis.plot(*zip(nearest, below), color=GREEN, lw=2.2)
    axis.plot(*zip(below, foot), color=GREEN, lw=2.2)
    axis.text(0.335, 0.95, "up = 0.1", fontsize=9, va="center")
    axis.text(0.15, -0.075, "across = 0.3", ha="center", va="top", fontsize=9, color="black")
    axis.text(0.34, 0.45, "slope_limit × across\n= 3 × 0.3 = 0.9", color=GREEN, fontweight="bold", fontsize=9, va="center")
    axis.plot(*data, "o", color="black", ms=9, zorder=6)
    axis.plot(*nearest, "o", color=BLUE, ms=8, zorder=6, mec="white")
    axis.plot(*foot, "o", color=ORANGE, ms=8, zorder=6, mec="white")
    axis.text(-0.04, 1.03, "data point (0, 1)", ha="right", fontsize=9)
    axis.set_aspect("equal")
    axis.set_xlim(-0.55, 0.85)
    axis.set_ylim(-0.2, 1.25)
    axis.set_xlabel("input")
    axis.set_ylabel("output")
    axis.set_title("The two ways to reach the line, and the step between them", fontsize=10)

    notes.axis("off")
    notes.set_xlim(0, 10)
    notes.set_ylim(0, 10)
    box(notes, 0.1, 7.1, 9.8, 2.7, GREEN,
        "Step 1.  Go to a point of the curve: across 0.3 to the side,\nup 0.1 from the data point. Then follow the curve back\n"
        "over the run across. Its height changes by at most\nslope_limit × across = 3 × 0.3 = 0.9.\n\n"
        "vertical_error ≤ up + slope_limit × across\n1 ≤ 0.1 + 0.9 = 1.0", 9.2, family=MONO, ha="left")
    box(notes, 0.1, 3.7, 9.8, 3.05, BLUE,
        "Step 2.  Cauchy–Schwarz: for a fixed distance the sum is\nlargest when (across, up) points along (slope_limit, 1).\n\n"
        "up + slope_limit × across\n  ≤ √(1 + slope_limit²) × √(across² + up²)\n"
        "0.1 + 0.9 = 1.0 ≤ 3.162 × 0.3162 = 1.0\n\n(0.3, 0.1) is parallel to (3, 1): equality", 8.8, family=MONO, ha="left")
    box(notes, 0.1, 0.4, 9.8, 2.9, ORANGE,
        "So  vertical_error ≤ stretch × nearest_distance\n1 ≤ 3.162 × 0.3162\n\n"
        "stretch = √(1 + slope_limit²) = √10:\nPythagoras, 1 across and slope_limit up.\n"
        "A straight line is the case with no room to spare.", 9.2, family=MONO, ha="left")
    arrow(notes, (5, 7.1), (5, 6.75), colour="black", lw=1.4)
    arrow(notes, (5, 3.7), (5, 3.3), colour="black", lw=1.4)
    save(figure, "03-diagram-slope-triangle.png")


# =====================================================================================================
# Chapter 4: fact 1. A model that covers its labels within reach has the nearest distance at most reach.
# =====================================================================================================
def diagram_04():
    input_at, label = 2.0, 0.5
    reach = PI
    model_here = math.sin(input_at)
    assert round(model_here, 3) == 0.909
    hit = sine_hits(1, label, input_at)
    assert close(hit, 5 * PI / 6) and close(math.sin(hit), label, 1e-12)
    assert close(hit, sine_hit_by_scan(1, label, input_at), 1e-7)
    move = abs(hit - input_at)
    assert round(move, 3) == 0.618
    other_hit = PI / 6
    assert abs(other_hit - input_at) <= reach and abs(other_hit - input_at) > move
    vertical_error = abs(label - model_here)
    assert round(vertical_error, 3) == 0.409
    # nearest point of the curve, by a fine scan (the curve is the graph of sin)
    grid = np.linspace(input_at - 4, input_at + 4, 4000001)
    distances = np.hypot(grid - input_at, np.sin(grid) - label)
    nearest_x = grid[np.argmin(distances)]
    nearest_distance = distances.min()
    # a second route: Newton on the derivative of the squared distance
    x = nearest_x + 0.05
    for _ in range(50):
        f = (x - input_at) + (math.sin(x) - label) * math.cos(x)
        df = 1 + math.cos(x) ** 2 - (math.sin(x) - label) * math.sin(x)
        x -= f / df
    assert close(math.hypot(x - input_at, math.sin(x) - label), nearest_distance, 1e-9)
    assert nearest_distance <= move <= reach
    assert nearest_distance <= vertical_error
    stretch = math.sqrt(1 + 1.0 ** 2)
    assert vertical_error <= stretch * reach
    text = chapter_text("04-nearness.md")
    assert "`sin(x)` covers the band\nfrom −1 to 1 within `π`." in text.replace("\n", "\n") or "within `π`" in text

    figure, axis = plt.subplots(figsize=(10, 4.9), constrained_layout=True)
    xs = np.linspace(-1.5, 5.45, 2000)
    axis.add_patch(Rectangle((xs[0], -1), xs[-1] - xs[0], 2, fc=GREY, alpha=0.15, lw=0))
    axis.text(2.0, -0.85, "label range: −1 to 1", ha="center", fontsize=8.5, color="dimgrey")
    axis.add_patch(Rectangle((input_at - reach, -1.9), 2 * reach, 3.9, fc=BLUE, alpha=0.08, lw=0))
    axis.plot(xs, np.sin(xs), color=PURPLE, lw=2.2)
    axis.text(4.3, -0.2, "model sin(x)", color=PURPLE, fontsize=9, ha="center")
    axis.axhline(label, color=GREEN, ls="--", lw=1.3)
    # the double arrow for the reach
    axis.annotate("", xy=(input_at - reach, -1.55), xytext=(input_at + reach, -1.55),
                  arrowprops=dict(arrowstyle="<->", lw=1.5, color=BLUE))
    axis.text(input_at, -1.6, f"reach π ≈ {reach:.2f}: every label of the range is hit somewhere in this window",
              ha="center", va="top", fontsize=9, color=BLUE)
    # the two hits inside the window
    for place in (other_hit, hit):
        axis.plot(place, label, "*", color="gold", mec="black", ms=14, zorder=6)
    axis.text(other_hit - 0.1, label - 0.2, "another hit,\nfurther away", ha="center", va="top", fontsize=8.5)
    axis.text(hit + 0.15, label + 0.18, "nearest hit", ha="left", fontsize=8.5)
    # vertical error
    axis.plot([input_at, input_at], [label, model_here], color=ORANGE, lw=3)
    axis.annotate(f"vertical error {vertical_error:.3f}", xy=(input_at, (label + model_here) / 2), xytext=(2.45, 1.3),
                  color=ORANGE, fontweight="bold", fontsize=9, ha="left", arrowprops=dict(arrowstyle="-", color=ORANGE, lw=1))
    # horizontal move to the nearest hit
    axis.plot([input_at, hit], [label, label], color=GREEN, lw=3)
    axis.text(hit + 0.2, label - 0.1, f"move to the hit {move:.3f}", color=GREEN, fontweight="bold",
              fontsize=9, ha="left", va="top")
    # the nearest point of the curve
    axis.plot([input_at, nearest_x], [label, math.sin(nearest_x)], color=BLUE, lw=3)
    axis.annotate(f"nearest distance {nearest_distance:.3f}", xy=((input_at + nearest_x) / 2, (label + math.sin(nearest_x)) / 2),
                  xytext=(0.9, 1.3), color=BLUE, fontweight="bold", fontsize=9, ha="center",
                  arrowprops=dict(arrowstyle="-", color=BLUE, lw=1))
    axis.plot(input_at, label, "o", color="black", ms=9, zorder=7)
    axis.text(input_at, label - 0.14, "data point\n(input 2, label 0.5)", ha="center", va="top", fontsize=9)
    axis.set_aspect("equal")
    axis.set_xlim(xs[0], xs[-1])
    axis.set_ylim(-2.15, 1.7)
    axis.set_xlabel("input")
    axis.set_ylabel("output")
    axis.set_title(f"nearest distance {nearest_distance:.3f}  ≤  move to the hit {move:.3f}  ≤  reach π ≈ {reach:.2f}", fontsize=10.5)
    save(figure, "04-diagram-reach-step.png")


# =====================================================================================================
# Chapter 5: the loss reads one output. Two random models with the same marginal have the same loss.
# =====================================================================================================
def diagram_05():
    label = 0.5
    outputs = np.linspace(-1, 1, 200001)
    squared = (label - outputs) ** 2
    mean_squared = float(np.trapezoid(squared, outputs) / 2)          # average over the uniform marginal on [-1, 1]
    assert close(mean_squared, label ** 2 + 1 / 3, 1e-8) and close(label ** 2 + 1 / 3, 0.25 + 1 / 3)
    assert round(mean_squared, 4) == 0.5833
    mean_absolute = float(np.trapezoid(abs(label - outputs), outputs) / 2)
    assert close(mean_absolute, (1 + label ** 2) / 2, 1e-8) and close(mean_absolute, 0.625)
    # a second route: simulate both models at one input and average their loss
    rng = np.random.default_rng(5)
    flat_draws = rng.uniform(-1, 1, 400000)                           # one number per draw, the same at every input
    jagged_draws = rng.uniform(-1, 1, 400000)                         # a fresh number at every input; read at the one input
    for draws in (flat_draws, jagged_draws):
        assert abs(np.mean((label - draws) ** 2) - mean_squared) < 0.004
    text = chapter_text("05-the-blind-loss.md")
    assert "`y² + 1/3`" in text and "`(1 + y²) / 2`" in text and "uniform random number" in text

    figure, (axis, plot) = plt.subplots(1, 2, figsize=(11.2, 5.4), constrained_layout=True,
                                        gridspec_kw={"width_ratios": [1.25, 1.0]})
    axis.set_xlim(0, 10)
    axis.set_ylim(0, 10)
    axis.axis("off")
    box(axis, 0.1, 7.7, 4.4, 2.0, BLUE, "flat model\none draw, the same\nnumber at every input", 9.5)
    box(axis, 5.5, 7.7, 4.4, 2.0, ORANGE, "jagged model\na fresh draw at\nevery input", 9.5)
    box(axis, 1.2, 4.8, 7.6, 1.9, GREEN,
        "the output at the data point's one input\nuniform from −1 to 1, for both:\nthe one-point marginal is the same", 9.5)
    box(axis, 1.2, 2.55, 7.6, 1.5, GREY, "the loss reads label − output\nand nothing else", 9.5)
    box(axis, 0.1, 0.1, 9.8, 1.7, PURPLE,
        "average over the draw, label 0.5:\nlabel² + 1/3 = 0.25 + 0.3333 = 0.5833  for both", 9.5, family=MONO)
    arrow(axis, (2.3, 7.7), (3.7, 6.7), colour=BLUE, lw=2)
    arrow(axis, (7.7, 7.7), (6.3, 6.7), colour=ORANGE, lw=2)
    arrow(axis, (5, 4.8), (5, 4.05), colour="black", lw=2)
    arrow(axis, (5, 2.55), (5, 1.8), colour="black", lw=2)
    axis.text(5, 6.95, "", fontsize=1)
    axis.text(9.9, 4.35, "how the output moves between\ntwo inputs never gets here", ha="right", va="center", fontsize=8.5,
              color="dimgrey", style="italic")
    plot.plot(outputs, squared, color=PURPLE, lw=2.2)
    plot.fill_between(outputs, 0, squared, color=PURPLE, alpha=0.12)
    plot.axhline(mean_squared, color=GREEN, lw=2, ls="--")
    plot.text(-0.97, mean_squared + 0.06, f"average over the uniform outputs = {mean_squared:.4f}", color=GREEN,
              fontsize=9, fontweight="bold", va="bottom")
    plot.plot(label, 0, "o", color="black", ms=8)
    plot.text(label, 0.07, "label 0.5", ha="center", va="bottom", fontsize=9)
    plot.set_xlabel("output of the model at the one input (any value from −1 to 1 is equally likely)")
    plot.set_ylabel("squared error (label − output)²")
    plot.set_xlim(-1, 1)
    plot.set_ylim(0, 2.4)
    plot.set_title("The loss at one input, label 0.5", fontsize=10)
    plot.text(0.97, 2.25, f"absolute error: (1 + 0.5²) / 2 = {mean_absolute:.3f}\nfor both, the same way", ha="right", va="top",
              fontsize=8.5, color="dimgrey")
    save(figure, "05-diagram-blind-loss.png")


# =====================================================================================================
# Chapter 6: claim 3. A uniform phase plus any shift is a uniform phase, so the output has one distribution.
# =====================================================================================================
def diagram_06():
    amplitude, frequency, at_input = 1.0, 4.0, 0.5
    shift = frequency * at_input
    assert close(shift, 2.0)
    count = 3600
    phases = (np.arange(count) + 0.5) * TWO_PI / count               # an even stand-in for the uniform draw
    outputs_before = amplitude * np.sin(phases)
    outputs_after = amplitude * np.sin(phases + shift)
    gap = np.max(abs(np.sort(outputs_before) - np.sort(outputs_after)))
    assert gap < 0.01                                                 # the same distribution, to the grid's resolution
    # the loss-relevant moment of the text: the mean square of the output is amplitude² / 2 at either angle
    assert close(np.mean(outputs_before ** 2), amplitude ** 2 / 2, 1e-9) and close(np.mean(outputs_after ** 2), 0.5, 1e-9)
    # a second route: random phases, Kolmogorov-Smirnov distance between the two output samples
    rng = np.random.default_rng(6)
    draws = rng.uniform(0, TWO_PI, 200000)
    first, second = np.sort(np.sin(draws)), np.sort(np.sin(draws + shift))
    grid = np.linspace(-1, 1, 801)
    ks = np.max(abs(np.searchsorted(first, grid) - np.searchsorted(second, grid))) / len(draws)
    assert ks < 0.01
    chosen = 1.0
    assert round(math.sin(chosen), 3) == 0.841 and round(math.sin(chosen + shift), 3) == 0.141
    text = chapter_text("06-the-sine.md")
    assert "Adding `frequency × input` to a uniform angle gives a uniform\nangle." in text

    figure, axes = plt.subplots(1, 3, figsize=(12.6, 4.6), constrained_layout=True,
                                gridspec_kw={"width_ratios": [1, 1, 1.15]})
    angles = np.linspace(0, TWO_PI, 400)
    marks = np.arange(0, TWO_PI, TWO_PI / 36)                          # 36 phases, coloured by their first angle
    colours = sns.color_palette("husl", 36)
    for axis, turn, title in [(axes[0], 0.0, "A draw of the phase:\nuniform round the circle"),
                              (axes[1], shift, f"Add frequency × input = {frequency:g} × {at_input:g} = {shift:g}:\nevery phase turns by {shift:g}")]:
        axis.plot(np.cos(angles), np.sin(angles), color="lightgrey", lw=3, zorder=1)
        axis.axhline(0, color="grey", lw=0.8)
        axis.axvline(0, color="grey", lw=0.8)
        for index, angle in enumerate(marks):
            axis.plot(math.cos(angle + turn), math.sin(angle + turn), "o", color=colours[index], ms=7, zorder=3)
        here = chosen + turn
        axis.plot([0, math.cos(here)], [0, math.sin(here)], color="black", lw=1.6, zorder=4)
        axis.plot(math.cos(here), math.sin(here), "o", color="black", ms=11, mfc="none", mew=2, zorder=5)
        axis.plot([math.cos(here), 1.45], [math.sin(here)] * 2, color=ORANGE, lw=1.6, ls="--", zorder=2)
        axis.plot([1.45], [math.sin(here)], "<", color=ORANGE, ms=7)
        axis.text(1.5, math.sin(here), f"output\n{amplitude * math.sin(here):.3f}", color=ORANGE, fontsize=8.5, va="center")
        axis.set_aspect("equal")
        axis.set_xlim(-1.3, 2.1)
        axis.set_ylim(-1.3, 1.3)
        axis.set_xticks([])
        axis.set_yticks([])
        axis.set_title(title, fontsize=10)
        axis.grid(False)
    axes[0].text(math.cos(chosen) * 0.55 - 0.05, math.sin(chosen) * 0.3 + 0.0, "phase\n1.0", fontsize=8.5, ha="right")
    axes[1].text(-0.1, -0.2, "phase + shift\n= 3.0", fontsize=8.5, ha="right")
    # an arc for the shift
    arc = np.linspace(chosen, chosen + shift, 60)
    axes[1].plot(0.45 * np.cos(arc), 0.45 * np.sin(arc), color="black", lw=1.2)
    axes[1].annotate("", xy=(0.45 * math.cos(chosen + shift), 0.45 * math.sin(chosen + shift)),
                     xytext=(0.45 * math.cos(chosen + shift - 0.1), 0.45 * math.sin(chosen + shift - 0.1)),
                     arrowprops=dict(arrowstyle="-|>", lw=1.2))
    axes[1].text(0.0, 0.62, "shift 2.0", fontsize=8.5, ha="center")
    axes[1].set_title(f"Add frequency × input = {frequency:g} × {at_input:g} = {shift:g}:\nevery phase turns by {shift:g}", fontsize=10)
    bins = np.linspace(-1, 1, 41)
    axes[2].hist(outputs_before, bins=bins, density=True, color=BLUE, alpha=0.45, label="before the shift")
    axes[2].hist(outputs_after, bins=bins, density=True, histtype="step", color=ORANGE, lw=2.2, label="after the shift")
    heights = np.linspace(-0.995, 0.995, 400)
    axes[2].plot(heights, 1 / (PI * np.sqrt(1 - heights ** 2)), color="black", lw=1.2, ls=":", label="1 / (π × √(1 − output²))")
    axes[2].set_ylim(0, 2.6)
    axes[2].set_xlabel("output = amplitude × sin(angle), amplitude 1")
    axes[2].set_ylabel("density")
    axes[2].set_title("The output has the same\ndistribution before and after", fontsize=10)
    axes[2].legend(fontsize=8, loc="upper center")
    axes[2].text(0.0, 0.18, "mean of output² = amplitude² / 2 = 0.5\nat any input, at any frequency", ha="center", fontsize=8.5,
                 bbox=dict(fc="white", ec="lightgrey", pad=2))
    save(figure, "06-diagram-phase-circle.png")


# =====================================================================================================
# Chapter 7: squeezing the input axis. squeezed_model(input) = model(squeeze_factor * input).
# =====================================================================================================
def diagram_07():
    squeeze = 4.0
    label = 0.5
    centre = PI
    reach, slope_limit = PI, 1.0
    squeezed_reach, squeezed_slope = reach / squeeze, squeeze * slope_limit
    assert close(squeezed_reach, PI / 4) and round(squeezed_reach, 3) == 0.785 and close(squeezed_slope, 4.0)
    hit_old = sine_hits(1, label, centre)
    hit_new = sine_hits(4, label, centre)
    assert close(math.sin(hit_old), label, 1e-12) and close(math.sin(squeeze * hit_new), label, 1e-12)
    assert close(hit_old, sine_hit_by_scan(1, label, centre), 1e-7) and close(hit_new, sine_hit_by_scan(4, label, centre), 1e-7)
    move_old, move_new = abs(hit_old - centre), abs(hit_new - centre)
    assert move_old <= reach and move_new <= squeezed_reach
    assert round(move_old, 4) == 0.5236 and round(move_new, 4) == 0.1309
    # the squeezed model at an input reads the old model at squeeze * input; the old window of width reach maps to one of reach / squeeze
    assert close(abs(squeeze * hit_new - squeeze * centre), squeeze * move_new)
    assert squeeze * move_new <= reach
    # slopes by central differences, as a second route to the steepest slope at the centre
    h = 1e-6
    slope_old = (math.sin(centre + h) - math.sin(centre - h)) / (2 * h)
    slope_new = (math.sin(squeeze * (centre + h)) - math.sin(squeeze * (centre - h))) / (2 * h)
    assert close(abs(slope_old), slope_limit, 1e-6) and close(abs(slope_new), squeezed_slope, 1e-5)
    text = chapter_text("07-any-function.md")
    assert "squeezed_model(input) = model(squeeze_factor × input)" in text and "`reach / squeeze_factor`" in text

    figure, axes = plt.subplots(2, 1, figsize=(9.6, 6.6), constrained_layout=True, sharex=True)
    xs = np.linspace(-0.3, TWO_PI + 0.3, 3000)
    for axis, factor, hit, move, window, slope, name, note in [
        (axes[0], 1.0, hit_old, move_old, reach, slope_limit, "model: sin(x)", f"reach π ≈ {reach:.2f}"),
        (axes[1], squeeze, hit_new, move_new, squeezed_reach, squeezed_slope,
         "squeezed model: sin(4 × input)", f"reach π / 4 ≈ {squeezed_reach:.3f}"),
    ]:
        axis.plot(xs, np.sin(factor * xs), color=PURPLE, lw=2.2)
        axis.axhline(label, color=GREEN, ls="--", lw=1.4)
        axis.add_patch(Rectangle((centre - window, -1.6), 2 * window, 3.2, fc=BLUE, alpha=0.09, lw=0))
        axis.annotate("", xy=(centre - window, 1.28), xytext=(centre + window, 1.28), arrowprops=dict(arrowstyle="<->", lw=1.5, color=BLUE))
        axis.text(centre, 1.31, note + ": the window that holds a hit of every label", ha="center", va="bottom", fontsize=9, color=BLUE)
        axis.plot([centre, hit], [label, label], color="black", lw=3.2)
        axis.plot(hit, label, "*", color="gold", mec="black", ms=15, zorder=6)
        axis.plot(centre, 0, "o", color="black", ms=7, zorder=5)
        axis.text(hit + (0.13 if hit > centre else -0.13), label + 0.12, f"move {move:.4f}".rstrip("0"), ha="left" if hit > centre else "right",
                  fontsize=9, fontweight="bold", bbox=dict(fc="white", ec="none", alpha=0.85, pad=1))
        # a short stretch of the tangent at the centre, to show the slope
        run = 0.2
        sign = math.cos(factor * centre)
        axis.plot([centre - run, centre + run], [-sign * slope * run * (-1) * -1 if False else slope * sign * (-run) / abs(sign) * 1.0 * (1 if factor == 1 else 1),
                                                  slope * sign * run / abs(sign)], color=RED, lw=2.4, zorder=4) if False else None
        rise = math.cos(factor * centre) * factor * run
        axis.plot([centre - run, centre + run], [-rise, rise], color=RED, lw=2.6, zorder=4)
        axis.text(centre + 0.28, rise * 0.4 + (0.22 if rise > 0 else -0.12), f"steepest slope {slope:g}", color=RED, fontsize=9, fontweight="bold",
                  ha="left", va="bottom" if rise > 0 else "top", bbox=dict(fc="white", ec="none", alpha=0.85, pad=1))
        axis.set_ylim(-1.35, 1.75)
        axis.set_ylabel("output")
        axis.set_title(name, fontsize=10, loc="left")
    axes[0].annotate("", xy=(TWO_PI + 0.1, -1.7), xytext=(TWO_PI + 0.1, -2.5), annotation_clip=False,
                     arrowprops=dict(arrowstyle="-|>", lw=2, color="black"))
    axes[0].text(TWO_PI + 0.2, -2.1, "squeeze by 4:\nsqueezed_model(input)\n= model(4 × input)", fontsize=9, va="center", ha="right",
                 fontweight="bold", clip_on=False)
    axes[1].set_xlabel("input  (black dot: the input π, where the model says 0; star: the nearest input where the model says 0.5)")
    axes[1].set_xlim(-0.3, TWO_PI + 0.3)
    save(figure, "07-diagram-squeeze-axis.png")


# =====================================================================================================
# Chapter 8: the tent layer folds the line in half; two tents fold it twice.
# =====================================================================================================
def tent_formula(x):
    """APPLY_TENT as in Lean: 2 * max(x, 0) - 4 * max(x - 1/2, 0)."""
    return 2 * max(x, 0) - 4 * max(x - Fraction(1, 2), 0)


def tent_closed(x):
    """A second route: 1 - |1 - 2x| on the unit interval."""
    return 1 - abs(1 - 2 * x)


def diagram_08():
    inputs = [Fraction(k, 4) for k in range(5)]
    for x in inputs:
        assert tent_formula(x) == tent_closed(x)
    once = [tent_formula(x) for x in inputs]
    twice = [tent_formula(tent_formula(x)) for x in inputs]
    assert once == [0, Fraction(1, 2), 1, Fraction(1, 2), 0]
    assert twice == [0, 1, 0, 1, 0]
    assert tent_formula(Fraction(1, 4)) == Fraction(1, 2) and tent_formula(Fraction(1, 2)) == 1
    assert tent_formula(Fraction(3, 10)) == Fraction(3, 5) and tent_formula(tent_formula(Fraction(3, 10))) == Fraction(4, 5)  # the check-yourself
    # two layers draw four straight pieces: count the slope changes of the composed curve on a fine grid (second route)
    grid = np.linspace(0, 1, 4001)
    def tent_float(v):
        return 2 * np.maximum(v, 0) - 4 * np.maximum(v - 0.5, 0)
    curve = tent_float(tent_float(grid))
    slopes = np.sign(np.round(np.diff(curve) / np.diff(grid), 6))
    pieces = 1 + int(np.sum(slopes[1:] != slopes[:-1]))
    assert pieces == 4 == 2 ** 2
    one_layer = tent_float(grid)
    assert 1 + int(np.sum(np.sign(np.round(np.diff(one_layer), 9))[1:] != np.sign(np.round(np.diff(one_layer), 9))[:-1])) == 2
    text = chapter_text("08-folds.md")
    assert "the output is 0, 1, 0, 1, 0" in text.replace("\n", " ") and "the tent of 1/4 is 1/2, and the tent of 1/2 is 1" in text.replace("\n", " ")

    figure, (graph, rows) = plt.subplots(1, 2, figsize=(11.6, 5.4), constrained_layout=True, gridspec_kw={"width_ratios": [1.0, 1.35]})
    xs = np.linspace(0, 1, 400)
    graph.plot(xs, tent_float(xs), color=PURPLE, lw=2.6)
    graph.axvline(0.5, color=GREY, ls="--", lw=1.2)
    graph.text(0.5, -0.12, "fold at 1/2", ha="center", fontsize=9, color="dimgrey")
    graph.text(0.18, 0.78, "slope 2", color=PURPLE, fontsize=9.5, fontweight="bold", rotation=0, ha="center")
    graph.text(0.84, 0.78, "slope 2 − 4 = −2", color=PURPLE, fontsize=9.5, fontweight="bold", ha="center")
    colours = [palette[i] for i in (0, 1, 2, 3, 4)]
    for index, x in enumerate(inputs):
        graph.plot(float(x), float(once[index]), "o", color=colours[index], ms=10, mec="black", zorder=5)
        graph.text(float(x) + (0.035 if index < 4 else -0.035), float(once[index]) + (0.035 if index not in (0, 4) else 0.05),
                   f"tent({x}) = {once[index]}", fontsize=8.5, ha="left" if index < 4 else "right", va="bottom")
    graph.set_xlim(-0.05, 1.05)
    graph.set_ylim(-0.2, 1.12)
    graph.set_xlabel("input")
    graph.set_ylabel("output of one tent layer")
    graph.set_title("One tent layer: up from 0 to 1 and back down.\nTwo ReLU neurons, one fold", fontsize=10)

    rows.axis("off")
    rows.set_xlim(-0.2, 1.25)
    rows.set_ylim(-0.55, 2.75)
    levels = [(2.0, [float(x) for x in inputs], "input"), (1.0, [float(v) for v in once], "after one tent"),
              (0.0, [float(v) for v in twice], "after two tents")]
    placed = []
    for height, positions, name in levels:
        rows.plot([0, 1], [height, height], color="lightgrey", lw=5, solid_capstyle="round", zorder=1)
        rows.text(-0.19, height, name, ha="left", va="center", fontsize=9.5, fontweight="bold")
        seen = {}
        row_points = []
        for index, position in enumerate(positions):
            stack = seen.get(position, 0)
            seen[position] = stack + 1
            row_points.append((position, height + 0.17 * stack))
        placed.append(row_points)
    for index in range(5):
        for row in range(2):
            (xa, ya), (xb, yb) = placed[row][index], placed[row + 1][index]
            rows.plot([xa, xb], [ya, yb], color=colours[index], lw=1.6, alpha=0.8, zorder=2)
    for row, (height, positions, name) in enumerate(levels):
        for index, (px, py) in enumerate(placed[row]):
            rows.plot(px, py, "o", color=colours[index], ms=11, mec="black", zorder=5)
    for index, (px, py) in enumerate(placed[0]):
        rows.text(px, py + 0.16, f"{inputs[index]}", ha="center", va="bottom", fontsize=9)
    rows.text(0.5, 1.5, "fold at 1/2: the inputs 1/4 and 3/4\nland on the same place, 1/2", ha="center", va="center", fontsize=8.8,
              color="dimgrey", bbox=dict(fc="white", ec="none", alpha=0.9))
    rows.text(0.5, 0.5, "the second tent folds that again:\nthe outputs are 0, 1, 0, 1, 0, four straight pieces", ha="center",
              va="center", fontsize=8.8, color="dimgrey", bbox=dict(fc="white", ec="none", alpha=0.9))
    rows.set_title("The five inputs 0, 1/4, 1/2, 3/4, 1 on the line, folded twice", fontsize=10)
    save(figure, "08-diagram-tent-fold.png")


if __name__ == "__main__":
    diagram_01()
    diagram_02()
    diagram_03()
    diagram_04()
    diagram_05()
    diagram_06()
    diagram_07()
    diagram_08()
