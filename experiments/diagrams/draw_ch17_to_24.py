"""Explanatory diagrams for chapters 17 to 24 of the book, one each.

Every diagram is a schematic: it is drawn from the numbers of its chapter's "An example you can do by hand", and
the script asserts those numbers (each worked out twice, by two different routes) so that text and picture cannot
disagree. Where the chapter gives no number for a part of the picture (the start error of chapter 18), the script says
so and the figure says "illustrative".

    python experiments/diagrams/draw_ch17_to_24.py

Images go to book/figures/NN-diagram-<what>.png.
"""
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch
import numpy as np
import seaborn as sns

FIGURES = Path(__file__).resolve().parents[2] / "book" / "figures"
palette = sns.color_palette("deep")
BLUE, ORANGE, GREEN, RED, PURPLE, BROWN, PINK, GREY = palette[0], palette[1], palette[2], palette[3], palette[4], palette[5], palette[6], palette[7]
plt.rcParams.update({"font.size": 10, "axes.spines.top": False, "axes.spines.right": False})


def save(figure, name):
    figure.savefig(FIGURES / name, dpi=150)
    plt.close(figure)
    print("saved", name)


def same(first, second, tolerance=1e-9):
    """Assert that two routes to one number agree."""
    assert abs(first - second) < tolerance, (first, second)
    return first


def arrow(axis, start, end, color, lw=2.0, style="-|>", ls="-", rad=0.0, mutation=14, zorder=3):
    patch = FancyArrowPatch(start, end, arrowstyle=style, color=color, lw=lw, ls=ls, mutation_scale=mutation,
                            connectionstyle=f"arc3,rad={rad}", shrinkA=0, shrinkB=0, zorder=zorder)
    axis.add_patch(patch)


# ---------------------------------------------------------------------------------------------------------------
# Chapter 17. The shortest trip. Model weight_1 + weight_2, features (1, 1), label 4, start (1, 0), learning rate 0.5.
# One step lands on (2.5, 1.5). Other fits (4, 0) and (0, 4). Plates: turns 60 and 0 degrees against 30 and 30.
# ---------------------------------------------------------------------------------------------------------------
def draw_shortest_trip():
    features = np.array([1.0, 1.0])
    label, learning_rate = 4.0, 0.5
    start = np.array([1.0, 0.0])
    error = label - features @ start                                   # route 1: the error by the dot product
    same(error, 3.0)
    same(error, label - (1.0 * 1.0 + 1.0 * 0.0))                       # route 2: by hand
    move = learning_rate * error * features                            # one gradient step
    assert np.allclose(move, [1.5, 1.5])
    landing = start + move
    assert np.allclose(landing, [2.5, 1.5]) and same(landing.sum(), 4.0)
    same(np.linalg.norm(move), math.sqrt(4.5))
    same(math.sqrt(1.5 ** 2 + 1.5 ** 2), 2.1213203435596424)
    other_fits = {"(4, 0)": np.array([4.0, 0.0]), "(0, 4)": np.array([0.0, 4.0])}
    expected_travel = {"(4, 0)": 3.0, "(0, 4)": math.sqrt(17)}
    for name, fit in other_fits.items():
        other_move = fit - start
        same(features @ fit, 4.0)                                      # it is a fit
        same(np.linalg.norm(other_move), expected_travel[name])
        # the proof step: the inner product of move with other_move equals the squared length of move
        same(move @ other_move, np.linalg.norm(move) ** 2)
        same(move @ other_move, 4.5)
        # Pythagoras: other_move = move + a slide along the line of fits, at right angles to move
        slide = fit - landing
        assert abs(move @ slide) < 1e-12
        same(np.linalg.norm(move) ** 2 + np.linalg.norm(slide) ** 2, np.linalg.norm(other_move) ** 2)
    assert same(1.5 * (-1) + 1.5 * 4, 4.5) and same(1.5 * 3 + 1.5 * 0, 4.5)
    same(4.5 + 12.5, 17.0)
    same(9 + 0, 3 ** 2)

    kept_uneven_first, kept_uneven_second = math.cos(math.radians(60)), math.cos(math.radians(0))
    same(kept_uneven_first, 0.5)
    kept_uneven = kept_uneven_first * kept_uneven_second
    same(kept_uneven, 0.5)
    average = (60 + 0) / 2
    assert average == 30
    kept_even_first = math.cos(math.radians(average))
    kept_even = kept_even_first ** 2
    same(kept_even, 0.75)
    same(kept_even_first, math.sqrt(3) / 2)                            # route 2: cos 30 degrees is root three over two
    same((math.sqrt(3) / 2) ** 2, 0.75)
    assert kept_uneven <= kept_even

    figure, axes = plt.subplots(1, 2, figsize=(12.6, 6.0), constrained_layout=True, gridspec_kw={"width_ratios": [1.45, 1]})
    axis = axes[0]
    xs = np.linspace(-2, 6, 10)
    axis.plot(xs, 4 - xs, color=PURPLE, lw=2.2)
    axis.text(0.75, 3.45, "the line of fits", color=PURPLE, fontsize=9.5, rotation=-45, rotation_mode="anchor",
              ha="left", va="bottom")
    # the two other trips and their split
    for (name, fit), colour in zip(other_fits.items(), (ORANGE, GREEN)):
        arrow(axis, start, fit, colour, lw=1.6, ls=(0, (4, 3)), style="->", mutation=11, zorder=2)
        arrow(axis, landing, fit, colour, lw=2.0, ls=":", style="->", mutation=11, zorder=2)
        axis.plot(*fit, "o", color=colour, ms=10, zorder=4)
    axis.text(3.0, -0.25, "other fit (4, 0), travel 3.00", color=ORANGE, fontsize=9.5, ha="center", va="top")
    axis.text(-0.25, 4.0, "other fit (0, 4)\ntravel 4.12", color=GREEN, fontsize=9.5, ha="right", va="center")
    arrow(axis, start, landing, BLUE, lw=3.2)
    axis.plot(*landing, "o", color=BLUE, ms=11, zorder=5)
    axis.plot(*start, "o", color=GREY, ms=11, zorder=5)
    axis.text(0.8, -0.2, "start (1, 0)", color="black", fontsize=9.5, ha="right", va="top")
    axis.annotate("gradient descent lands\non (2.5, 1.5): the move\n(1.5, 1.5), travel √4.5 = 2.12", landing + np.array([0.12, 0.12]), (3.1, 2.7),
                  color=BLUE, fontsize=9.5, ha="left", va="center", arrowprops=dict(arrowstyle="->", color=BLUE))
    # the right angle at the landing point
    unit_back = (start - landing) / np.linalg.norm(start - landing)
    unit_slide = np.array([1.0, -1.0]) / math.sqrt(2)
    size = 0.28
    axis.plot(*zip(landing + size * unit_back, landing + size * (unit_back + unit_slide), landing + size * unit_slide),
              color="black", lw=1.2, zorder=6)
    # features direction, drawn off to the side
    arrow(axis, (-1.6, -0.2), (-0.9, 0.5), BROWN, lw=2.4)
    axis.text(-1.9, 0.75, "the features (1, 1):\nevery move of training\npoints this way", color=BROWN, fontsize=9.5, ha="left", va="bottom")
    axis.text(-1.9, -1.95, "Cut each other trip at the landing point: one leg is the move itself\n"
              "(1.5, 1.5), the other slides along the line, at a right angle to it.\n"
              "inner(move, other_move): (1.5)(−1) + (1.5)(4) = 4.5 and (1.5)(3) + (1.5)(0) = 4.5,\n"
              "both equal ‖move‖² = 4.5.   4.5 + 12.5 = 17 = 4.12²   and   4.5 + 4.5 = 9 = 3²",
              fontsize=8.8, ha="left", va="bottom", bbox=dict(boxstyle="round", fc="white", ec=GREY))
    axis.set_aspect("equal")
    axis.set_xlim(-2, 5.5)
    axis.set_ylim(-2.0, 5)
    axis.set_xlabel("weight 1")
    axis.set_ylabel("weight 2")
    axis.set_title("Why the move is shortest: every other trip is the move plus a slide at a right angle", fontsize=10.5)

    axis = axes[1]
    positions = np.array([0, 1])
    width = 0.34
    first_bars = [kept_uneven_first, kept_even_first]
    second_bars = [kept_uneven, kept_even]
    axis.bar(positions - width / 2, first_bars, width, color=BLUE, label="after plate 1")
    axis.bar(positions + width / 2, second_bars, width, color=ORANGE, label="after plate 2: what two plates keep")
    for position, value in zip(positions - width / 2, first_bars):
        axis.text(position, value + 0.02, f"{value:.3f}", ha="center", fontsize=9.5)
    for position, value in zip(positions + width / 2, second_bars):
        axis.text(position, value + 0.02, f"{value:.3f}", ha="center", fontsize=9.5, fontweight="bold")
    axis.set_xticks(positions)
    axis.set_xticklabels(["uneven turns: 60° then 0°\ncos 60° × cos 0° = 0.5 × 1", "even turns: 30° then 30°\ncos 30° × cos 30° = 0.866² = 0.75"], fontsize=9.5)
    axis.set_ylim(0, 1.12)
    axis.set_ylabel("share of the light kept")
    axis.legend(loc="upper left", fontsize=9, frameon=False)
    axis.set_title("Two plates: the even pair keeps more", fontsize=10.5)
    figure.suptitle("Chapter 17 schematic: one data point, two weights, the model weight 1 + weight 2, label 4", fontsize=11.5)
    save(figure, "17-diagram-shortest-trip.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 18. Strong directions first. learning_rate 0.1, strengths 5 and 0.05, rates 0.5 and 0.005.
# The start error is split in two parts; the chapter gives no start, so both parts are 1 (illustrative).
# ---------------------------------------------------------------------------------------------------------------
def draw_strong_first():
    learning_rate = 0.1
    strong_strength, weak_strength = 5.0, 0.05
    strong_rate, weak_rate = learning_rate * strong_strength, learning_rate * weak_strength
    same(strong_rate, 0.5)
    same(weak_rate, 0.005)
    same(1 / strong_rate, 2.0)
    same(1 / weak_rate, 200.0)
    strong_factor, weak_factor = 1 - strong_rate, 1 - weak_rate
    same(strong_factor, 0.5)
    same(weak_factor, 0.995)

    def share(rate, steps):                                              # route 1: repeated multiplication
        value = 1.0
        for _ in range(steps):
            value *= 1 - rate
        return value

    # route 2: the closed form, by exp and log
    for steps, rate in ((10, strong_rate), (10, weak_rate), (200, weak_rate), (200, strong_rate)):
        same(share(rate, steps), math.exp(steps * math.log(1 - rate)), 1e-12)
    strong_10, weak_10, weak_200 = share(strong_rate, 10), share(weak_rate, 10), share(weak_rate, 200)
    assert abs(strong_10 - 0.000977) < 1e-6 and round(strong_10, 3) == 0.001          # "about 0.001"
    assert round(weak_10, 3) == 0.951                                                   # "about 0.951"
    assert round(weak_200, 2) == 0.37                                                   # "about 0.37"
    assert 0.36 < weak_200 < 0.37 and abs(weak_200 - math.exp(-1)) < 0.005             # one clock: about 1 / e left
    strong_200 = share(strong_rate, 200)
    assert strong_200 < 1e-50

    figure, axes = plt.subplots(1, 2, figsize=(12.2, 5.4), constrained_layout=True, gridspec_kw={"width_ratios": [1.2, 1]})
    axis = axes[0]
    steps = np.arange(0, 11)
    path = np.array([[share(strong_rate, int(k)), share(weak_rate, int(k))] for k in steps])
    axis.plot(path[:, 0], path[:, 1], "-", color=GREY, lw=1.3, zorder=1)
    axis.plot(path[:, 0], path[:, 1], "o", color=BLUE, ms=7, zorder=3)
    labels = {0: "step 0: (1, 1)", 1: "step 1: (0.5, 0.995)", 2: "step 2", 3: "step 3"}
    offsets = {0: (0.0, 0.035), 1: (0.0, 0.035), 2: (0.0, 0.035), 3: (0.0, 0.035)}
    for k, text in labels.items():
        axis.text(path[k, 0] + (0.0 if k > 0 else 0.0), path[k, 1] + offsets[k][1], text, fontsize=9, color=BLUE, ha="center" if k > 0 else "right",
                  va="bottom", rotation=0)
    axis.annotate("step 10: (0.001, 0.951)\nthe strong part is gone,\nthe weak part has barely moved", path[10], (0.30, 0.78),
                  fontsize=9.5, color=BLUE, arrowprops=dict(arrowstyle="->", color=BLUE))
    axis.plot([0.0], [weak_200], "o", color=PURPLE, ms=9, zorder=3)
    axis.annotate("step 200: (about 0, 0.37)\none weak clock has run:\nabout two thirds is gone", (0.0, weak_200), (0.30, 0.34), fontsize=9.5,
                  color=PURPLE, arrowprops=dict(arrowstyle="->", color=PURPLE))
    axis.plot([0.0], [0.0], "*", color=GREEN, ms=16, zorder=3)
    axis.text(0.03, 0.02, "error gone, in the end", color=GREEN, fontsize=9.5, va="bottom")
    arrow(axis, (0.0, 0.93), (0.0, 0.40), PURPLE, lw=1.4, ls=(0, (3, 3)), style="->", mutation=10, zorder=2)
    axis.set_xlim(-0.04, 1.08)
    axis.set_ylim(-0.04, 1.12)
    axis.set_xlabel("share of the error left along the strong direction\n(strength 5, rate 0.5, clock 2 steps)")
    axis.set_ylabel("share of the error left along the weak direction\n(strength 0.05, rate 0.005, clock 200 steps)")
    axis.set_title("The error, split in two parts (both 1 at the start, illustrative), moves along its own clocks", fontsize=10)

    axis = axes[1]
    positions = np.array([0, 1])
    width = 0.34
    strong_values = [strong_10, strong_200]
    weak_values = [weak_10, weak_200]
    axis.bar(positions - width / 2, strong_values, width, color=ORANGE, label="strong direction (strength 5)")
    axis.bar(positions + width / 2, weak_values, width, color=PURPLE, label="weak direction (strength 0.05)")
    axis.text(0 - width / 2, 0.02, "0.001\n(0.5^10)", ha="center", va="bottom", fontsize=9, color=ORANGE)
    axis.text(1 - width / 2, 0.02, "about 0", ha="center", va="bottom", fontsize=9, color=ORANGE)
    axis.text(0 + width / 2, weak_10 + 0.02, "0.951\n(0.995^10)", ha="center", va="bottom", fontsize=9, color=PURPLE)
    axis.text(1 + width / 2, weak_200 + 0.02, "0.37\n(0.995^200)", ha="center", va="bottom", fontsize=9, color=PURPLE)
    axis.set_xticks(positions)
    axis.set_xticklabels(["after 10 steps", "after 200 steps"])
    axis.set_ylim(0, 1.2)
    axis.set_ylabel("share of the error left")
    axis.legend(loc="upper right", fontsize=9, frameon=False)
    axis.set_title("Share left, with learning rate 0.1", fontsize=10.5)
    figure.suptitle("Chapter 18 schematic: each direction of the error shrinks by its own factor, 1 − learning_rate × strength, per step", fontsize=11.5)
    save(figure, "18-diagram-two-clocks.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 19. The largest step. Strength 10, start error 8; learning rates 0.15, 0.20, 0.25; edge 2 / 10 = 0.2.
# ---------------------------------------------------------------------------------------------------------------
def draw_edge_hops():
    strength, start_error = 10.0, 8.0
    same(2 / strength, 0.2)
    cases = {0.15: [8, -4, 2, -1], 0.20: [8, -8, 8, -8], 0.25: [8, -12, 18, -27]}
    factors = {0.15: -0.5, 0.20: -1.0, 0.25: -1.5}
    rates = {0.15: 1.5, 0.20: 2.0, 0.25: 2.5}
    for learning_rate, expected in cases.items():
        factor = 1 - learning_rate * strength                              # route 1: the factor
        same(factor, factors[learning_rate])
        same(learning_rate * strength, rates[learning_rate])
        errors = [start_error]
        for _ in range(3):
            errors.append(errors[-1] * factor)
        assert np.allclose(errors, expected)
        # route 2: the closed form, start × factor^k
        assert np.allclose([start_error * factor ** k for k in range(4)], expected)
    same(8 * 1.5 ** 3, 27.0)
    same(8 * (1 + 3 * 0.5), 20.0)
    assert 20 <= 27

    figure, axes = plt.subplots(1, 3, figsize=(13.4, 4.9), constrained_layout=True)
    titles = {0.15: "learning_rate 0.15: below the edge\nlearning_rate × strength = 1.5, factor −0.5",
              0.20: "learning_rate 0.20: on the edge 2 / 10\nlearning_rate × strength = 2, factor −1",
              0.25: "learning_rate 0.25: past the edge\nlearning_rate × strength = 2.5, factor −1.5"}
    colours = {0.15: GREEN, 0.20: ORANGE, 0.25: RED}
    verdicts = {0.15: "errors 8, −4, 2, −1:\nthe error shrinks, sign flipping",
                0.20: "errors 8, −8, 8, −8:\nthe error swings for ever",
                0.25: "errors 8, −12, 18, −27: after 3 steps 8 × 1.5³ = 27;\nthe theorem promises at least 8 × (1 + 3 × 0.5) = 20"}
    for axis, (learning_rate, errors) in zip(axes, cases.items()):
        limit = 16.0 if learning_rate < 0.25 else 36.0
        grid = np.linspace(-limit, limit, 400)
        axis.plot(grid, grid ** 2, color=GREY, lw=1.6)
        axis.fill_between(grid, grid ** 2, limit ** 2 * 1.2, color=GREY, alpha=0.08)
        points = [(e, e ** 2) for e in errors]
        for index in range(3):
            arrow(axis, points[index], points[index + 1], colours[learning_rate], lw=1.8, rad=0.25, mutation=13, zorder=4)
        groups = {}
        for index, e in enumerate(errors):
            groups.setdefault(e, []).append(index)
        for e, indexes in groups.items():
            axis.plot(e, e ** 2, "o", color=colours[learning_rate], ms=9, zorder=5)
            name = ("step " if len(indexes) == 1 else "steps ") + " and ".join(str(i) for i in indexes)
            side = 1 if e > 0 else -1
            label = f"{name}: {e:g}".replace("-", "−")
            if abs(e) <= 1:
                axis.text(e, e ** 2 - 0.03 * limit ** 2, label, ha="center", va="top", fontsize=9, color=colours[learning_rate])
            else:
                axis.text(e + side * 0.04 * limit, e ** 2, label, ha="left" if side > 0 else "right", va="center", fontsize=9,
                          color=colours[learning_rate])
        axis.set_xlim(-limit, limit)
        axis.set_ylim(-0.12 * limit ** 2, limit ** 2 * 1.02)
        axis.set_xlabel(verdicts[learning_rate], fontsize=9.5, color=colours[learning_rate])
        axis.set_yticks([])
        axis.set_title(titles[learning_rate], fontsize=10)
    axes[0].set_ylabel("height of the bowl (loss along the direction)\nbowl height = error², each panel on its own scale", fontsize=9)
    figure.suptitle("Chapter 19 schematic: strength 10, the error starts at 8; each step jumps over the bottom, and lands lower only if learning_rate < 2 / 10",
                    fontsize=11.2)
    save(figure, "19-diagram-edge-hops.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 20. Weight decay as a tug of war. One weight, feature 2, kernel strength 4, label 10, start 0, decay 1.
# The data pulls with feature × error left = 2 × (10 − 2 × weight); the penalty pulls back with decay × (weight − start).
# Early stopping: learning_rate 0.1, 10 steps; strength 5 and 0.05.
# ---------------------------------------------------------------------------------------------------------------
def draw_decay_tug():
    feature, label, start_weight, decay = 2.0, 10.0, 0.0, 1.0
    strength = feature * feature
    same(strength, 4.0)
    error_start = label - feature * start_weight
    same(error_start, 10.0)
    adjoint_times_error = feature * error_start
    same(adjoint_times_error, 20.0)
    weight_resting = adjoint_times_error / (strength + decay)             # route 1: the chapter's formula
    same(weight_resting, 4.0)
    # route 2: where the two pulls balance, found by a fine search
    grid = np.linspace(0, 5, 500001)
    data_pull = feature * (label - feature * grid)
    penalty_pull = decay * (grid - start_weight)
    balance = grid[np.argmin(np.abs(data_pull - penalty_pull))]
    same(balance, 4.0, 1e-4)
    error_left = label - feature * weight_resting
    same(error_left, 2.0)
    same(error_left / error_start, decay / (strength + decay))
    same(error_left / error_start, 0.2)
    same(feature * error_left, 4.0)                                       # pull of the data at the resting point
    same(decay * (weight_resting - start_weight), 4.0)                    # pull of the penalty
    learning_rate = 0.1
    same(weight_resting + learning_rate * 4 - learning_rate * decay * 4, 4.0)   # one step with decay does not move it
    weight_no_decay = label / feature
    same(weight_no_decay, 5.0)

    steps = 10
    cases = {}
    for name, kernel_strength in (("strong", 5.0), ("weak", 0.05)):
        rate = learning_rate * kernel_strength
        stopped = (1 - rate) ** steps                                     # route 1
        stopped_logs = math.exp(steps * math.log(1 - rate))               # route 2
        same(stopped, stopped_logs, 1e-12)
        decay_matched = 1 / (learning_rate * steps)
        same(decay_matched, 1.0)
        ridge = decay_matched / (kernel_strength + decay_matched)
        same(ridge, 1 / (1 + steps * rate), 1e-12)                        # the matching penalty gives the bound
        assert stopped <= ridge
        cases[name] = (stopped, ridge)
    same(cases["strong"][0], 0.5 ** 10)
    assert round(cases["strong"][0], 3) == 0.001
    same(cases["strong"][1], 1 / 6)
    assert round(cases["weak"][0], 3) == 0.951
    assert round(cases["weak"][1], 3) == 0.952
    same(cases["weak"][1], 1 / 1.05)

    figure = plt.figure(figsize=(12.6, 6.4), constrained_layout=True)
    grid_spec = figure.add_gridspec(2, 2, width_ratios=[1.2, 1], height_ratios=[1.25, 1])
    axis = figure.add_subplot(grid_spec[:, 0])
    weights = np.linspace(0, 5.6, 300)
    axis.plot(weights, np.clip(feature * (label - feature * weights), 0, None), color=BLUE, lw=2.6, label="pull of the data: feature × error left = 2 × (10 − 2 × weight)")
    axis.plot(weights, decay * weights, color=ORANGE, lw=2.6, label="pull of the penalty: decay_strength × (weight − start) = 1 × weight")
    axis.plot([weight_resting], [4.0], "o", color="black", ms=11, zorder=5)
    axis.annotate("resting point: weight 4\nboth pulls are 4, they balance\nerror left 2, which is 0.2 of 10", (4.0, 4.0), (2.3, 13.5), fontsize=9.5,
                  arrowprops=dict(arrowstyle="->", color="black"))
    axis.plot([0], [20], "o", color=BLUE, ms=9)
    axis.text(0.3, 20.4, "start, weight 0: the data pulls with 2 × 10 = 20,\nthe penalty with 0", fontsize=9.3, color=BLUE, va="center")
    axis.plot([5.0], [0.0], "o", color=GREEN, ms=9, zorder=4)
    axis.annotate("with no decay the\nweight 5 fits the label\nexactly (error 0)", (5.0, 0.0), (5.55, 7.5), fontsize=9.3, color=GREEN, ha="right",
                  arrowprops=dict(arrowstyle="->", color=GREEN))
    axis.set_xlim(0, 5.6)
    axis.set_ylim(0, 27.5)
    axis.set_xlabel("weight (the label is 10, the feature is 2, the kernel strength is 2 × 2 = 4)")
    axis.set_ylabel("size of the pull")
    axis.legend(loc="upper left", fontsize=9, frameon=False)
    axis.set_title("Weight decay is a tug of war: the weight rests where the two pulls are equal", fontsize=10.5)

    axis = figure.add_subplot(grid_spec[0, 1])
    axis.axhline(0, color="black", lw=1)
    axis.plot([start_weight, weight_resting], [0, 0], color=GREY, lw=1.5)
    axis.plot([0, 4], [0, 0], "|", color="black", ms=10)
    axis.plot([4], [0], "o", color="black", ms=12, zorder=5)
    arrow(axis, (4.0, 0.0), (4.0 + 4 * 0.25, 0.0), BLUE, lw=4.0, mutation=20)
    arrow(axis, (4.0, 0.0), (4.0 - 4 * 0.25, 0.0), ORANGE, lw=4.0, mutation=20)
    axis.text(5.3, 0.18, "data pulls on\nthe weight: 2 × 2 = 4", color=BLUE, ha="center", va="bottom", fontsize=9.3)
    axis.text(2.9, 0.18, "penalty pulls back:\n1 × 4 = 4", color=ORANGE, ha="center", va="bottom", fontsize=9.3)
    axis.text(0.0, -0.17, "start 0", ha="center", va="top", fontsize=9.3)
    axis.text(4.0, -0.17, "weight 4", ha="center", va="top", fontsize=9.3)
    axis.text(2.0, 0.55, "equal and opposite: with learning_rate 0.1 one step is\n4 + 0.1 × 4 − 0.1 × 1 × 4 = 4, the weight does not move", ha="center", fontsize=9.3,
              bbox=dict(boxstyle="round", fc="white", ec=GREY))
    axis.set_xlim(-0.4, 6.6)
    axis.set_ylim(-0.5, 1.25)
    axis.axis("off")
    axis.set_title("At the resting point (arrows drawn a quarter of their size)", fontsize=10.5)

    axis = figure.add_subplot(grid_spec[1, 1])
    positions = np.array([0, 1])
    width = 0.34
    ridge_values = [cases["strong"][1], cases["weak"][1]]
    stopped_values = [cases["strong"][0], cases["weak"][0]]
    axis.bar(positions - width / 2, ridge_values, width, color=ORANGE, label="weight decay, decay_strength 1")
    axis.bar(positions + width / 2, stopped_values, width, color=PURPLE, label="early stopping, 10 steps, learning_rate 0.1")
    axis.text(0 - width / 2, ridge_values[0] + 0.02, "1/6 = 0.167", ha="center", fontsize=9, color=ORANGE)
    axis.text(1 - width / 2, ridge_values[1] + 0.02, "0.952", ha="center", fontsize=9, color=ORANGE)
    axis.text(0 + width / 2, stopped_values[0] + 0.02, "0.001", ha="center", fontsize=9, color=PURPLE)
    axis.text(1 + width / 2, stopped_values[1] + 0.02, "0.951", ha="center", fontsize=9, color=PURPLE)
    axis.set_xticks(positions)
    axis.set_xticklabels(["strong pattern\nstrength 5", "weak pattern\nstrength 0.05"], fontsize=9.5)
    axis.set_ylim(0, 1.45)
    axis.set_ylabel("share of the error left")
    axis.legend(loc="upper left", fontsize=8.6, frameon=False)
    axis.set_title("Both habits learn the strong pattern and leave the weak one", fontsize=10.5)
    figure.suptitle("Chapter 20 schematic: weight decay and early stopping, with the numbers of the example", fontsize=11.5)
    save(figure, "20-diagram-decay-tug.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 21. Dropout as random masks on two shares. Label 4, shares 3 and 1, keep probability 1/2, masks 0 or 2.
# ---------------------------------------------------------------------------------------------------------------
def draw_dropout_masks():
    label = 4.0
    shares = np.array([3.0, 1.0])
    same(shares.sum(), 4.0)
    keep_probability = 0.5
    mask_value = 1 / keep_probability
    same(mask_value, 2.0)
    mask_variance = (1 - keep_probability) / keep_probability              # route 1: the chapter's formula
    same(mask_variance, 1.0)
    same(0.5 * (0 - 1) ** 2 + 0.5 * (2 - 1) ** 2, 1.0)                     # route 2: the variance of a mask that is 0 or 2
    outcomes = [(0, 0), (0, 2), (2, 0), (2, 2)]
    answers = [float(np.dot(masks, shares)) for masks in outcomes]
    assert answers == [0.0, 2.0, 6.0, 8.0]
    squared = [(label - answer) ** 2 for answer in answers]
    assert squared == [16.0, 4.0, 4.0, 16.0]
    mean_squared = sum(squared) / 4
    same(mean_squared, 10.0)
    plain_loss = (label - shares.sum()) ** 2
    penalty = mask_variance * (shares ** 2).sum()
    same(plain_loss, 0.0)
    same(penalty, 10.0)
    same(plain_loss + penalty, mean_squared)
    nine_tenths_variance = (1 - 0.9) / 0.9
    same(nine_tenths_variance, 1 / 9)
    same(nine_tenths_variance * 10, 10 / 9)

    figure, axis = plt.subplots(figsize=(11.5, 7.0), constrained_layout=True)
    groups = [("no dropout\nmasks 1, 1", (1, 1))] + [(f"masks {a}, {b}", (a, b)) for a, b in outcomes]
    colours = (BLUE, ORANGE)
    for position, (name, masks) in enumerate(groups):
        bottom = 0.0
        for feature_index in range(2):
            piece = masks[feature_index] * shares[feature_index]
            if piece > 0:
                axis.bar(position, piece, 0.5, bottom=bottom, color=colours[feature_index], ec="white")
                axis.text(position, bottom + piece / 2, f"{masks[feature_index]} × {shares[feature_index]:g} = {piece:g}", ha="center", va="center",
                          color="white", fontsize=9.5, fontweight="bold")
                bottom += piece
            row = -0.9 - 0.9 * feature_index
            kept = masks[feature_index] > 0
            axis.plot(position, row, "o", ms=13, mfc=colours[feature_index] if kept else "white", mec=colours[feature_index], mew=1.6, clip_on=False)
            axis.text(position + 0.2, row, f"mask {masks[feature_index]}", va="center", fontsize=9, color=colours[feature_index], clip_on=False)
        answer = float(np.dot(masks, shares))
        error = (label - answer) ** 2
        axis.text(position, max(answer, 4.0) + 0.45, f"answer {answer:g}\nsquared error {error:g}", ha="center", va="bottom", fontsize=9.8)
        axis.text(position, -2.9, name, ha="center", va="top", fontsize=9.8)
    axis.text(-0.55, -0.9, "feature 1 (share 3)", ha="right", va="center", fontsize=9, color=BLUE, clip_on=False)
    axis.text(-0.55, -1.8, "feature 2 (share 1)", ha="right", va="center", fontsize=9, color=ORANGE, clip_on=False)
    axis.axhline(label, color=RED, ls="--", lw=1.5)
    axis.text(5.15, label + 0.1, "label 4", color=RED, fontsize=9.5, ha="right", va="bottom")
    axis.set_xlim(-0.6, 5.2)
    axis.set_ylim(0, 11.6)
    axis.set_xticks([])
    axis.set_yticks(range(0, 11, 2))
    axis.set_ylabel("the answer: the sum of the two shares, each multiplied by its mask")
    axis.spines["bottom"].set_visible(False)
    axis.text(2.3, 10.9, "Each feature is kept with probability 1/2, so its mask is 0 or 2 with equal chance: mean 1, variance 1 (the four outcomes are equally likely)",
              ha="center", fontsize=9.6)
    figure.get_layout_engine().set(rect=(0, 0.1, 1, 0.9))
    figure.text(0.5, 0.01, "mean squared error = (16 + 4 + 4 + 16) / 4 = 10  =  plain error 0 + mask variance 1 × (3² + 1²) = 10\n"
              "(with keep probability 9/10 the variance is 1/9 and the penalty is 10/9)",
                ha="center", va="bottom", fontsize=10, bbox=dict(boxstyle="round", fc="white", ec=GREY))
    axis.set_title("Chapter 21 schematic: dropout is a random mask on each share; the average of the damage is the penalty", fontsize=11.5)
    save(figure, "21-diagram-dropout-masks.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 22. Three small examples: two batches, many small steps, a budget.
# ---------------------------------------------------------------------------------------------------------------
def draw_batches_steps_budget():
    learning_rate = 0.1
    weight_0 = 0.0
    first_feature, first_label, second_feature, second_label = 1.0, 1.0, 1.0, 3.0
    first_residual = first_label - first_feature * weight_0
    weight_1 = weight_0 + learning_rate * first_feature * first_residual
    same(weight_1, 0.1)
    second_residual = second_label - second_feature * weight_1
    same(second_residual, 2.9)
    weight_2 = weight_1 + learning_rate * second_feature * second_residual
    same(weight_2, 0.39)
    big = weight_0 + learning_rate * (first_feature * first_residual + second_feature * (second_label - second_feature * weight_0))
    same(big, 0.4)
    gap = big - weight_2
    same(gap, 0.01)
    same(gap, learning_rate ** 2 * 1 * 1 * 1)                              # route 2: learning rate squared times the cross term

    one_step_cost = 1.0 ** 2
    ten_steps_cost = 10 * 0.1 ** 2
    ten_steps_if_proportional = 10 * 0.1
    same(one_step_cost, 1.0)
    same(ten_steps_cost, 0.1, 1e-12)
    same(ten_steps_if_proportional, 1.0)
    same(1.0 ** 2 / 10, 0.1)                                               # route 2: distance squared over step count

    param_cost, data_cost, budget = 8.0, 2.0, 100.0
    options = [(10, 10), (20, 5), (40, 2.5)]
    terms = []
    for params, data in options:
        same(params * data, budget)
        terms.append((param_cost / params, data_cost / data))
    assert np.allclose(terms, [(0.8, 0.2), (0.4, 0.4), (0.2, 0.8)])
    totals = [a + b for a, b in terms]
    assert np.allclose(totals, [1.0, 0.8, 1.0])
    same(2 * math.sqrt(param_cost * data_cost / budget), 0.8)              # route 2: the optimum, 2 × sqrt(8 × 2 / 100)

    figure, axes = plt.subplots(1, 3, figsize=(14.2, 5.0), constrained_layout=True, gridspec_kw={"width_ratios": [1.35, 1, 1]})
    axis = axes[0]
    axis.set_title("Batches: two small steps against one big step\n(learning_rate 0.1, weight starts at 0)", fontsize=10)
    arrow(axis, (0.0, 2.0), (0.1, 2.0), BLUE, lw=3)
    arrow(axis, (0.1, 2.0), (0.39, 2.0), ORANGE, lw=3)
    arrow(axis, (0.0, 0.8), (0.4, 0.8), PURPLE, lw=3)
    axis.text(0.05, 1.88, "batch one: residual 1,\nmove 0.1 × 1 = 0.1", ha="center", va="top", fontsize=9, color=BLUE)
    axis.text(0.245, 2.12, "batch two: residual 3 − 0.1 = 2.9,\nmove 0.1 × 2.9 = 0.29", ha="center", va="bottom", fontsize=9, color=ORANGE)
    axis.text(0.2, 0.92, "one big step on both: 0.1 × (1 + 3) = 0.4", ha="center", va="bottom", fontsize=9, color=PURPLE)
    axis.plot([0.39, 0.39], [0.6, 2.0], color=ORANGE, ls=":", lw=1.3)
    axis.plot([0.40, 0.40], [0.6, 2.0], color=PURPLE, ls=":", lw=1.3)
    axis.annotate("", (0.40, 1.4), (0.39, 1.4), arrowprops=dict(arrowstyle="<->", color="black"))
    axis.text(0.405, 1.42, "gap 0.01 = 0.1² × 1 × 1 × 1:\nlearning rate squared times\nthe cross term, the second\nbatch's view of the first step", fontsize=8.8, ha="left", va="bottom")
    axis.text(0.39, 0.5, "0.39", ha="right", va="top", fontsize=9, color=ORANGE)
    axis.text(0.40, 0.5, "0.4", ha="left", va="top", fontsize=9, color=PURPLE)
    axis.set_xlim(-0.08, 0.7)
    axis.set_ylim(0.2, 3.0)
    axis.set_yticks([])
    axis.set_xlabel("weight")
    axis.spines["left"].set_visible(False)

    axis = axes[1]
    labels = ["one step\nof size 1", "ten steps of 0.1,\ncost = size²", "ten steps of 0.1,\ncost = size"]
    values = [one_step_cost, ten_steps_cost, ten_steps_if_proportional]
    axis.bar(range(3), values, 0.55, color=[GREY, GREEN, RED])
    texts = ["1", "10 × 0.01 = 0.1", "10 × 0.1 = 1"]
    for position, (value, text) in enumerate(zip(values, texts)):
        axis.text(position, value + 0.03, text, ha="center", fontsize=9.5)
    axis.set_xticks(range(3))
    axis.set_xticklabels(labels, fontsize=8.8)
    axis.set_ylim(0, 1.3)
    axis.set_ylabel("total cost of covering distance 1")
    axis.set_title("Steps: a cost that grows as the\nsquare of the step rewards small steps", fontsize=10)

    axis = axes[2]
    positions = np.arange(3)
    axis.bar(positions, [t[0] for t in terms], 0.55, color=BLUE, label="param_cost / param_count  (8 / params)")
    axis.bar(positions, [t[1] for t in terms], 0.55, bottom=[t[0] for t in terms], color=ORANGE, label="data_cost / data_count  (2 / data)")
    for position, ((a, b), total) in enumerate(zip(terms, totals)):
        axis.text(position, a / 2, f"{a:g}", ha="center", va="center", color="white", fontsize=9.5)
        axis.text(position, a + b / 2, f"{b:g}", ha="center", va="center", color="white", fontsize=9.5)
        axis.text(position, total + 0.03, f"sum {total:g}", ha="center", fontsize=9.5, fontweight="bold")
    axis.set_xticks(positions)
    axis.set_xticklabels(["10 params,\n10 data", "20 params,\n5 data: balanced", "40 params,\n2.5 data"], fontsize=8.8)
    axis.set_ylim(0, 1.5)
    axis.set_ylabel("loss above the floor (the two terms)")
    axis.legend(loc="upper center", fontsize=8.2, frameon=False)
    axis.set_title("Budget: param_count × data_count = 100;\nthe sum is smallest when the terms are equal", fontsize=10)
    figure.suptitle("Chapter 22 schematic: the three examples of the chapter, with its numbers", fontsize=11.5)
    save(figure, "22-diagram-batches-steps-budget.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 23. Adam divides the gradient by its own size. Gap 3, learning_rate 0.5; strengths 100 and 0.01.
# Decay: learning_rate 0.1, decay 0.5, weights 4 and 0.1.
# ---------------------------------------------------------------------------------------------------------------
def draw_adam_scaling():
    gap, learning_rate = 3.0, 0.5
    strengths = {"strong direction (strength 100)": 100.0, "weak direction (strength 0.01)": 0.01}
    plain_steps = {}
    for name, strength in strengths.items():
        step = learning_rate * strength * gap                              # route 1: learning_rate × strength × gap
        same(step, learning_rate * (strength * gap))                       # the gradient is strength × gap
        plain_steps[name] = step
    assert np.allclose(list(plain_steps.values()), [150.0, 0.015])
    sign_step = learning_rate * 1.0
    same(sign_step, 0.5)
    same(learning_rate * (300.0 / math.sqrt(300.0 ** 2)), 0.5)             # route 2: the gradient divided by its own size
    same(learning_rate * (0.03 / math.sqrt(0.03 ** 2)), 0.5, 1e-12)

    sign_gaps = [gap - learning_rate * k for k in range(7)]
    assert sign_gaps == [3, 2.5, 2, 1.5, 1, 0.5, 0]
    same(gap / learning_rate, 6.0)
    weak_gaps = [gap * (1 - learning_rate * 0.01) ** k for k in range(7)]
    same(weak_gaps[6], 3 * 0.995 ** 6)
    assert round(weak_gaps[6], 1) == 2.9
    assert 2.91 < weak_gaps[6] < 2.92
    strong_factor = 1 - learning_rate * 100
    same(strong_factor, -49.0)
    strong_gaps = [gap * strong_factor ** k for k in range(3)]
    assert np.allclose(strong_gaps, [3, -147, 7203])

    decay, decay_rate = 0.5, 0.1
    inside_adam = {w: w - decay_rate * 1.0 for w in (4.0, 0.1)}           # sign of (decay × weight) is 1: both lose 0.1
    same(inside_adam[4.0], 3.9)
    same(inside_adam[0.1], 0.0, 1e-12)
    adamw = {w: w * (1 - decay_rate * decay) for w in (4.0, 0.1)}
    same(1 - decay_rate * decay, 0.95)
    same(adamw[4.0], 3.8)
    same(adamw[0.1], 0.095)
    same(0.95 ** 10, math.exp(10 * math.log(0.95)), 1e-12)
    assert round(0.95 ** 10, 2) == 0.60

    figure, axes = plt.subplots(1, 3, figsize=(14.6, 5.2), constrained_layout=True, gridspec_kw={"width_ratios": [1.0, 1.1, 1.0]})
    axis = axes[0]
    names = ["strong\ndirection", "weak\ndirection"]
    plain_values = list(plain_steps.values())
    positions = np.arange(2)
    width = 0.34
    axis.bar(positions - width / 2, plain_values, width, color=BLUE, label="plain descent: learning_rate × strength × gap")
    axis.bar(positions + width / 2, [sign_step, sign_step], width, color=ORANGE, label="sign rule: gradient ÷ its own size, × learning_rate")
    axis.set_yscale("log")
    axis.set_ylim(0.004, 3e4)
    for position, value in zip(positions - width / 2, plain_values):
        axis.text(position, value * 1.3, f"{value:g}", ha="center", fontsize=9.5, color=BLUE)
    for position in positions + width / 2:
        axis.text(position, sign_step * 1.3, "0.5", ha="center", fontsize=9.5, color=ORANGE)
    axis.set_xticks(positions)
    axis.set_xticklabels(["strong direction\n(strength 100)", "weak direction\n(strength 0.01)"], fontsize=9.5)
    axis.set_ylabel("length of one step (log scale)")
    axis.legend(loc="upper right", fontsize=8.3, frameon=False)
    axis.set_title("Gap 3, learning_rate 0.5: the sign rule\ntakes the same step in both directions", fontsize=10)

    axis = axes[1]
    ks = np.arange(0, 7)
    axis.plot(ks, sign_gaps, "o-", color=ORANGE, lw=2.2, ms=7, label="sign rule, any strength: 3, 2.5, 2, 1.5, 1, 0.5, 0")
    axis.plot(ks, weak_gaps, "s-", color=BLUE, lw=2.2, ms=6, label="plain descent, strength 0.01: factor 0.995")
    axis.text(5.9, weak_gaps[6] - 0.15, "2.91 after 6 steps\n(about 2.9)", color=BLUE, ha="right", va="top", fontsize=9.3)
    axis.text(2.4, 0.15, "plain descent, strength 100: factor 1 − 0.5 × 100 = −49,\n"
              "gaps 3, −147, 7203, ... far off this page", fontsize=9.3, ha="center", va="bottom", color=RED,
              bbox=dict(boxstyle="round", fc="white", ec=RED))
    axis.set_xlabel("step")
    axis.set_ylabel("gap")
    axis.set_ylim(-0.1, 4.3)
    axis.set_xticks(ks)
    axis.legend(loc="upper right", fontsize=8.6, frameon=False)
    axis.set_title("The gap closes by learning_rate per step,\nwhatever the strength: 6 steps", fontsize=10)

    axis = axes[2]
    positions = np.arange(2)
    start_values = [4.0, 0.1]
    axis.bar(positions - 0.27, start_values, 0.26, color=GREY, label="weight before")
    axis.bar(positions, [inside_adam[4.0], max(inside_adam[0.1], 0.0)], 0.26, color=RED, label="decay inside Adam: both lose 0.1")
    axis.bar(positions + 0.27, [adamw[4.0], adamw[0.1]], 0.26, color=GREEN, label="AdamW: × 0.95 each")
    axis.text(0 - 0.27, 4.05, "4", ha="center", fontsize=9)
    axis.text(0, 3.95, "3.9", ha="center", fontsize=9, color=RED, va="bottom")
    axis.text(0 + 0.27, 3.85, "3.8", ha="center", fontsize=9, color=GREEN, va="bottom")
    axis.text(1 - 0.27, 0.15, "0.1", ha="center", fontsize=9)
    axis.text(1, 0.15, "gone\n(0)", ha="center", fontsize=9, color=RED)
    axis.text(1 + 0.27, 0.2, "0.095", ha="center", fontsize=9, color=GREEN, va="bottom")
    axis.set_xticks(positions)
    axis.set_xticklabels(["a large weight (4)", "a small weight (0.1)"], fontsize=9.5)
    axis.set_ylim(0, 6.2)
    axis.set_ylabel("weight after one step (decay 0.5, learning_rate 0.1)")
    axis.legend(loc="upper right", fontsize=8.5, frameon=False)
    axis.set_title("Decay with no loss gradient: inside the rescaling\nit is divided away; AdamW keeps it in proportion", fontsize=10)
    figure.suptitle("Chapter 23 schematic: Adam with no memory divides each coordinate's gradient by its own size, so only its sign is left", fontsize=11.5)
    save(figure, "23-diagram-adam-scaling.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 24. Symmetry. Rescaling: model 2 × weight against 0.2 × weight, label 4, start 0.
# Right angles: weights (3, 4), step 0.1 × (4, -3).
# ---------------------------------------------------------------------------------------------------------------
def draw_symmetry():
    label, start_weight = 4.0, 0.0
    scale = 10.0
    slope_a, slope_b = 2.0, 2.0 / scale
    same(slope_b, 0.2)
    fit_a, fit_b = label / slope_a, label / slope_b                        # route 1: label over slope
    same(fit_a, 2.0)
    same(fit_b, 20.0)
    same(abs(fit_b - start_weight) / abs(fit_a - start_weight), scale)     # ten times farther
    kernel_a, kernel_b = slope_a * slope_a, slope_b * slope_b
    same(kernel_a, 4.0)
    same(kernel_b, 0.04)
    same(kernel_a / kernel_b, scale ** 2)                                  # a hundred times weaker
    same(kernel_a * fit_a ** 2, 16.0)                                      # route 2: strength times travel squared
    same(kernel_b * fit_b ** 2, 16.0)
    same(label ** 2, 16.0)
    same((slope_a * start_weight - label) ** 2, 16.0)                      # error squared at the start, both models
    same((slope_b * start_weight - label) ** 2, 16.0)

    weights = np.array([3.0, 4.0])
    same(np.linalg.norm(weights), 5.0)
    perpendicular = np.array([4.0, -3.0])
    same(weights @ perpendicular, 0.0)
    learning_rate = 0.1
    # The chapter: step along (4, -3): the weights become (2.6, 4.3).
    after = np.array([3.0 - 0.1 * 4.0, 4.0 - 0.1 * (-3.0)])
    assert np.allclose(after, [2.6, 4.3])
    assert np.allclose(weights - learning_rate * perpendicular, after)     # route 2: weights - learning_rate × gradient
    same(np.linalg.norm(after) ** 2, 25.25)
    same(2.6 ** 2 + 4.3 ** 2, 6.76 + 18.49)
    same(6.76 + 18.49, 25.25)
    step_squared = learning_rate ** 2 * np.linalg.norm(perpendicular) ** 2
    same(step_squared, 0.25)
    same(25 + learning_rate ** 2 * 25, 25.25)
    same(25 + step_squared, np.linalg.norm(after) ** 2)

    figure, axes = plt.subplots(1, 3, figsize=(15.0, 5.3), constrained_layout=True, gridspec_kw={"width_ratios": [1.5, 1, 1]})
    axis = axes[0]
    grid = np.linspace(0, 32, 800)
    axis.plot(grid, (slope_a * grid - label) ** 2, color=BLUE, lw=2.4, label="model 2 × weight: a narrow valley")
    axis.plot(grid, (slope_b * grid - label) ** 2, color=ORANGE, lw=2.4, label="rescaled by 10: 0.2 × weight, a flat valley")
    axis.plot([0], [16], "o", color="black", ms=9, zorder=5)
    axis.text(0.5, 18, "start, weight 0:\nerror squared 4² = 16 in both", fontsize=9.3, va="bottom")
    axis.plot([fit_a], [0], "o", color=BLUE, ms=10, zorder=5)
    axis.plot([fit_b], [0], "o", color=ORANGE, ms=10, zorder=5)
    arrow(axis, (0.0, 3.0), (fit_a, 3.0), BLUE, lw=1.8, style="<|-|>", mutation=10)
    arrow(axis, (0.0, 7.5), (fit_b, 7.5), ORANGE, lw=1.8, style="<|-|>", mutation=10)
    axis.text(fit_a + 0.5, 3.0, "fit at weight 2:\ntravel 2", color=BLUE, fontsize=9.3, va="center")
    axis.text(fit_b / 2, 8.3, "fit at weight 20: travel 20, ten times farther", color=ORANGE, fontsize=9.3, ha="center", va="bottom")
    axis.text(13.5, 39, "Same line, same error, different weights.\n"
              "kernel 2 × 2 = 4 and 0.2 × 0.2 = 0.04: a hundred times weaker.\n"
              "strength × travel²:  4 × 2² = 16  and  0.04 × 20² = 16,\nequal to the error squared, 4² = 16",
              fontsize=9.0, ha="left", va="top", bbox=dict(boxstyle="round", fc="white", ec=GREY))
    axis.set_xlim(0, 32)
    axis.set_ylim(-1.5, 40)
    axis.set_xlabel("weight")
    axis.set_ylabel("error squared: (output − label)²")
    axis.legend(loc="center right", fontsize=8.8, frameon=False, bbox_to_anchor=(1.0, 0.5))
    axis.set_title("Rescaling: the same outputs, a valley ten times wider, a fit ten times farther", fontsize=10)

    axis = axes[1]
    angles = np.linspace(0, 2 * math.pi, 400)
    axis.plot(5 * np.cos(angles), 5 * np.sin(angles), color=GREY, lw=1.4)
    axis.text(0.0, -6.4, "grey circle: every pair of weights of length 5", color=GREY, fontsize=9, ha="center")
    arrow(axis, (0, 0), tuple(weights), BLUE, lw=2.4)
    axis.text(1.0, 1.2, "weights (3, 4)\nlength 5", color=BLUE, fontsize=9.3, ha="left", va="center", rotation=0)
    arrow(axis, tuple(weights), tuple(weights + 4 * (after - weights)), ORANGE, lw=2.4, mutation=11)
    axis.text(3.4, 3.1, "the step −0.1 × (4, −3) = (−0.4, 0.3)\n(drawn four times as long)", color=ORANGE, fontsize=8.6, ha="left", va="top")
    unit_in = -weights / np.linalg.norm(weights)
    unit_step = (after - weights) / np.linalg.norm(after - weights)
    size = 0.4
    corner = weights
    axis.plot(*zip(corner + size * unit_in, corner + size * (unit_in + unit_step), corner + size * unit_step), color="black", lw=1.1)
    axis.annotate("the loss does not change when the weights\nare all scaled, so its gradient (4, −3) is\nat right angles to the weights: 12 − 12 = 0",
                  (3.5, 2.0), (-1.2, 5.9), fontsize=8.6, va="bottom", ha="left", bbox=dict(boxstyle="round", fc="white", ec=GREY))
    axis.set_aspect("equal")
    axis.set_xlim(-5.4, 6.2)
    axis.set_ylim(-7.0, 7.8)
    axis.set_title("A step at right angles to the weights\n(the step drawn four times as long)", fontsize=10)
    axis.set_xlabel("weight 1")
    axis.set_ylabel("weight 2")

    axis = axes[2]
    angles = np.linspace(0, 2 * math.pi, 4000)
    axis.plot(5 * np.cos(angles), 5 * np.sin(angles), color=GREY, lw=1.6)
    radius_after = math.sqrt(25.25)
    same(radius_after, 5.02494, 1e-4)
    axis.plot(radius_after * np.cos(angles), radius_after * np.sin(angles), color=RED, lw=1.4, ls="--")
    axis.plot(*zip((0, 0), tuple(weights)), color=BLUE, lw=1.6)
    axis.plot(*zip((0, 0), tuple(after)), color=RED, lw=1.4, ls="--")
    arrow(axis, tuple(weights), tuple(after), ORANGE, lw=2.4, mutation=13)
    axis.plot(*weights, "o", color=BLUE, ms=8)
    axis.plot(*after, "o", color=RED, ms=8)
    axis.text(3.03, 4.0, "before", color=BLUE, fontsize=9.3, ha="left", va="center")
    axis.text(2.57, 4.3, "after", color=RED, fontsize=9.3, ha="right", va="center")
    axis.set_aspect("equal")
    axis.set_xlim(2.4, 3.4)
    axis.set_ylim(3.7, 4.5)
    axis.set_title("Zoomed in: the weights got longer\n(grey circle: length 5; dashed red: length 5.025)", fontsize=10)
    axis.set_xlabel("before (3, 4): squared length 25\nthe step: 0.5 long, squared 0.25\nafter (2.6, 4.3): 6.76 + 18.49 = 25.25 = 25 + 0.25", fontsize=9)
    figure.suptitle("Chapter 24 schematic: a symmetry keeps the outputs and moves the weights; a rescaling is one, and a step at right angles lengthens the weights", fontsize=11.2)
    save(figure, "24-diagram-symmetry.png")


if __name__ == "__main__":
    FIGURES.mkdir(parents=True, exist_ok=True)
    draw_shortest_trip()
    draw_strong_first()
    draw_edge_hops()
    draw_decay_tug()
    draw_dropout_masks()
    draw_batches_steps_budget()
    draw_adam_scaling()
    draw_symmetry()
