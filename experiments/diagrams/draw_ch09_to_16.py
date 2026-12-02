"""Explanatory diagrams for chapters 9 to 16 of the book, one each.

Every diagram is a schematic: it is drawn from the numbers of its chapter's text, and the script asserts those
numbers (each worked out twice, by two different routes) so that text and picture cannot disagree.

    python experiments/diagrams/draw_ch09_to_16.py

Images go to book/figures/NN-diagram-<what>.png.
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Arc, Circle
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


# ---------------------------------------------------------------------------------------------------------------
# Chapter 9. Travel: one data point, m features that each equal 1, the prediction is off by 1.
# The cheapest fix adds 1 / m to every weight; its length is sqrt(m * (1 / m) ** 2) = 1 / sqrt(m).
# ---------------------------------------------------------------------------------------------------------------
def draw_travel():
    error_at_start = 1.0
    cases = {}
    for m in (4, 100):
        start = np.zeros(m)
        fit = start + error_at_start / m                       # every weight moves by 1 / m
        assert abs(fit.sum() - 1.0) < 1e-12                    # the prediction is the sum of the weights: the error is gone
        travel_measured = np.linalg.norm(fit - start)          # route 1: the length of the move
        travel_formula = 1 / np.sqrt(m)                        # route 2: the chapter's formula
        assert abs(travel_measured - travel_formula) < 1e-12
        cases[m] = (fit, travel_measured)
    assert abs(cases[4][1] - 0.5) < 1e-12 and abs(cases[100][1] - 0.1) < 1e-12   # the chapter: 0.5 and 0.1
    assert abs(np.sqrt(4 * (1 / 4) ** 2) - 0.5) < 1e-12 and abs(np.sqrt(100 * (1 / 100) ** 2) - 0.1) < 1e-12

    figure, axes = plt.subplots(2, 2, figsize=(10.5, 6.6), constrained_layout=True, gridspec_kw={"height_ratios": [3, 1.3]})
    for column, m in enumerate((4, 100)):
        fit, travel = cases[m]
        top = axes[0, column]
        index = np.arange(1, m + 1)
        top.bar(index, np.zeros(m) + 0.0, color=GREY, width=0.8)
        top.bar(index, fit, color=BLUE, width=0.8, label="weights at the fit")
        top.axhline(0, color="black", lw=1)
        top.set_ylim(0, 0.34)
        top.set_xlim(0.3, m + 0.7)
        top.set_xlabel(f"weight number (m = {m} weights, each feature equals 1)")
        if column == 0:
            top.set_ylabel("weight")
            top.set_xticks(index)
        top.set_title(f"m = {m}: every weight moves from 0 to 1/{m} = {1 / m:g}", fontsize=10.5)
        top.text(0.5, 0.80, f"prediction = sum of the {m} weights\nstart 0, fit {m} × {1 / m:g} = {fit.sum():g}\nthe error of 1 is gone",
                 transform=top.transAxes, ha="center", fontsize=10, bbox=dict(boxstyle="round", fc="white", ec=GREY))
        bottom = axes[1, column]
        bottom.barh([0], [travel], color=ORANGE, height=0.5)
        bottom.set_xlim(0, 0.95)
        bottom.set_ylim(-0.6, 0.6)
        bottom.set_yticks([])
        bottom.text(travel + 0.01, 0, f"travel = √({m} × ({1 / m:g})²) = 1/√{m} = {travel:g}", va="center", fontsize=10)
        bottom.set_xlabel("length of the move in weight space")
    figure.suptitle("Same error at the start (1), different travel: more weights, shorter trip", fontsize=11.5)
    save(figure, "09-diagram-travel-by-hand.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 10. The one factor per step. learning_rate 0.1; strength 5 gives 0.5; strength 0.05 gives 0.995.
# ---------------------------------------------------------------------------------------------------------------
def draw_kernel_factor():
    learning_rate = 0.1
    factor_strong = 1 - learning_rate * 5
    factor_weak = 1 - learning_rate * 0.05
    assert abs(factor_strong - 0.5) < 1e-12 and abs(factor_weak - 0.995) < 1e-12
    # one step by the kernel statement: error_after = error_before - learning_rate * strength * error_before
    error_before = 1.0
    assert abs((error_before - learning_rate * 5 * error_before) - 0.5) < 1e-12
    assert abs((error_before - learning_rate * 0.05 * error_before) - 0.995) < 1e-12
    halving_steps = np.log(0.5) / np.log(factor_weak)           # about 140 (the chapter says about 140)
    steps = np.arange(0, 400)
    assert abs(halving_steps - 138.3) < 0.1
    first_below_half = int(np.argmax(factor_weak ** steps < 0.5))
    assert first_below_half == 139 and 130 <= first_below_half <= 145
    limit_strength = 2 / learning_rate                           # learning_rate × strength = 2 is the largest usable
    assert abs(1 - learning_rate * limit_strength + 1) < 1e-12   # the factor there is -1

    figure, axes = plt.subplots(1, 2, figsize=(11, 4.6), constrained_layout=True)
    strength = np.linspace(0, 30, 500)
    axis = axes[0]
    axis.plot(strength, 1 - learning_rate * strength, color=BLUE, lw=2)
    axis.axhspan(-1, 1, color=GREEN, alpha=0.12)
    axis.axhline(0, color="black", lw=0.8)
    axis.axhline(-1, color=RED, ls="--", lw=1.2)
    axis.axvline(limit_strength, color=RED, ls="--", lw=1.2)
    axis.plot([5], [factor_strong], "o", color=ORANGE, ms=10)
    axis.plot([0.05], [factor_weak], "o", color=PURPLE, ms=10)
    axis.annotate("strength 5: factor 0.5\nthe error halves each step", (5, factor_strong), (7.5, 0.72), fontsize=9.5,
                  arrowprops=dict(arrowstyle="->", color=ORANGE), color=ORANGE)
    axis.annotate("strength 0.05: factor 0.995", (0.05, factor_weak), (3.2, 1.28), fontsize=9.5,
                  arrowprops=dict(arrowstyle="->", color=PURPLE), color=PURPLE)
    axis.text(limit_strength + 0.5, -0.6, "learning_rate × strength = 2:\nfactor −1, the largest\nusable learning rate", color=RED, fontsize=9.5)
    axis.text(19.5, -1.78, "to the right of it\nthe error grows", color=RED, fontsize=9.5, ha="right", va="center")
    axis.text(10.4, 0.12, "inside the green band\nthe error shrinks", color=GREEN, fontsize=9.5, va="bottom")
    axis.set_ylim(-1.9, 1.55)
    axis.set_xlabel("strength of the direction")
    axis.set_ylabel("factor: 1 − learning_rate × strength")
    axis.set_title("One step multiplies the error along a direction\nby this factor (learning_rate 0.1)", fontsize=10.5)

    axis = axes[1]
    axis.plot(steps[:200], factor_strong ** steps[:200], color=ORANGE, lw=2, label="strength 5 (factor 0.5)")
    axis.plot(steps[:200], factor_weak ** steps[:200], color=PURPLE, lw=2, label="strength 0.05 (factor 0.995)")
    axis.axhline(0.5, color="black", ls=":", lw=1)
    axis.plot([1], [0.5], "o", color=ORANGE, ms=8)
    axis.plot([first_below_half], [factor_weak ** first_below_half], "o", color=PURPLE, ms=8)
    axis.annotate("half gone after 1 step", (1, 0.5), (14, 0.34), fontsize=9.5, color=ORANGE, arrowprops=dict(arrowstyle="->", color=ORANGE))
    axis.annotate(f"half gone after about {int(round(halving_steps, -1))} steps", (first_below_half, 0.5), (85, 0.2), fontsize=9.5, color=PURPLE,
                  arrowprops=dict(arrowstyle="->", color=PURPLE))
    axis.set_xlabel("gradient steps")
    axis.set_ylabel("error left, as a share of the error at the start")
    axis.set_ylim(0, 1.05)
    axis.legend(loc="upper right", fontsize=9)
    axis.set_title("Strong directions are learned first, weak ones wait", fontsize=10.5)
    save(figure, "10-diagram-one-factor-per-step.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 11. The lift. Fourier lift: input -> (cos(frequency × input), sin(frequency × input)).
# Weights (0.6, 0.8): a flat plane upstairs is a wave downstairs; the kernel is cos(frequency × gap).
# ---------------------------------------------------------------------------------------------------------------
def draw_lift():
    frequency = 2.0
    cosine_weight, sine_weight = 0.6, 0.8
    weight_size = np.hypot(cosine_weight, sine_weight)
    assert abs(weight_size - 1.0) < 1e-12
    first_input, second_input = 0.3, 0.8
    gap = second_input - first_input

    def lift(value):
        return np.array([np.cos(frequency * value), np.sin(frequency * value)])

    weights = np.array([cosine_weight, sine_weight])

    def model(value):
        return float(weights @ lift(value))          # lift, then dot with the weights

    # the model downstairs is a wave with the same weights: route 2, written out
    for value in (0.0, first_input, second_input, 1.7):
        assert abs(model(value) - (cosine_weight * np.cos(frequency * value) + sine_weight * np.sin(frequency * value))) < 1e-12
    # the kernel: overlap of the two lifts equals cos(frequency × gap)
    kernel = float(lift(first_input) @ lift(second_input))
    assert abs(kernel - np.cos(frequency * gap)) < 1e-12
    # the slope bound: slope at most size of weights × stretch of the lift (stretch = frequency)
    grid = np.linspace(0, 2 * np.pi, 20001)
    values = np.array([model(v) for v in grid])
    steepest = np.max(np.abs(np.diff(values) / np.diff(grid)))
    assert steepest <= weight_size * frequency + 1e-6 and steepest > 0.999 * weight_size * frequency

    figure, axes = plt.subplots(1, 2, figsize=(11, 4.9), constrained_layout=True, gridspec_kw={"width_ratios": [1.15, 1]})
    axis = axes[0]
    inputs = np.linspace(0, 3.4, 600)
    axis.plot(inputs, [model(v) for v in inputs], color=BLUE, lw=2.2)
    axis.axhline(0, color="black", lw=0.8)
    axis.plot([first_input, second_input], [model(first_input), model(second_input)], "o", color=ORANGE, ms=0)
    axis.plot([first_input], [model(first_input)], "o", color=ORANGE, ms=10)
    axis.plot([second_input], [model(second_input)], "s", color=PURPLE, ms=10)
    axis.annotate("", (second_input, -1.45), (first_input, -1.45), arrowprops=dict(arrowstyle="<->", color="black"))
    axis.text((first_input + second_input) / 2, -1.38, f"gap {gap:g}", ha="center", va="bottom", fontsize=9.5)
    axis.set_ylim(-1.55, 1.5)
    axis.set_xlabel("input")
    axis.set_ylabel("model output")
    axis.set_title("Downstairs: the squiggly line, a wave\n0.6 × cos(2 × input) + 0.8 × sin(2 × input)", fontsize=10.5)
    axis.text(first_input - 0.05, model(first_input) + 0.12, f"input {first_input:g}", color=ORANGE, ha="right", fontsize=9.5)
    axis.text(second_input + 0.06, model(second_input) + 0.12, f"input {second_input:g}", color=PURPLE, fontsize=9.5)

    axis = axes[1]
    theta = np.linspace(0, 2 * np.pi, 400)
    axis.plot(np.cos(theta), np.sin(theta), color=GREY, lw=1.2)
    axis.axhline(0, color="black", lw=0.5)
    axis.axvline(0, color="black", lw=0.5)
    # the flat model upstairs: the output is the shadow of the lifted point on the arrow of the weights
    direction = weights / weight_size
    axis.annotate("", 1.2 * direction, -1.2 * direction, arrowprops=dict(arrowstyle="-", color=BLUE, lw=1.2, ls="--"))
    axis.annotate("", weights * 1.0, (0, 0), arrowprops=dict(arrowstyle="->", color=BLUE, lw=2.4))
    axis.text(-1.3, -1.12, "weights (0.6, 0.8):\nthe flat model, a direction", color=BLUE, fontsize=9.5, va="top")
    for value, colour, marker, name in ((first_input, ORANGE, "o", "lift of input 0.3"), (second_input, PURPLE, "s", "lift of input 0.8")):
        point = lift(value)
        shadow = (point @ direction) * direction
        axis.plot([point[0], shadow[0]], [point[1], shadow[1]], color=colour, ls=":", lw=1.3)
        axis.plot(*point, marker, color=colour, ms=10)
        axis.plot(*shadow, marker, color=colour, ms=5)
    p, q = lift(first_input), lift(second_input)
    axis.text(p[0] + 0.17, p[1] - 0.05, "lift of\ninput 0.3", color=ORANGE, fontsize=9.5, va="top")
    axis.text(q[0] - 0.12, q[1] + 0.1, "lift of\ninput 0.8", color=PURPLE, fontsize=9.5, ha="right")
    start_angle, end_angle = np.degrees(frequency * first_input), np.degrees(frequency * second_input)
    axis.add_patch(Arc((0, 0), 0.7, 0.7, theta1=start_angle, theta2=end_angle, color="black", lw=1.4))
    axis.text(0.05, -0.2, "angle between\nthe lifts =\nfrequency × gap = 1", fontsize=9, va="top")
    axis.text(0.2, -1.62, f"overlap of the two lifts = cos(1) = {kernel:.3f}\n= the kernel, cos(frequency × gap)", ha="center", va="top", fontsize=9.5)
    axis.set_aspect("equal")
    axis.set_xlim(-1.35, 1.7)
    axis.set_ylim(-2.05, 1.5)
    axis.set_title("Upstairs: inputs wound round a circle, the\nmodel is a flat direction (output = shadow)", fontsize=10.5)
    axis.axis("off")
    save(figure, "11-diagram-lift-and-kernel.png")
    return kernel


# ---------------------------------------------------------------------------------------------------------------
# Chapter 12. Plates. A quarter turn in plate_count equal steps keeps cos(turn_angle) ** plate_count of the light.
# ---------------------------------------------------------------------------------------------------------------
def draw_plates():
    def tips(count):
        turn = np.pi / (2 * count)
        strength = np.cos(turn) ** np.arange(count + 1)            # kept after each plate (Malus once per plate)
        angle = turn * np.arange(count + 1)
        return turn, np.column_stack([strength * np.cos(angle), strength * np.sin(angle)])

    # route 2: keep the projection step by step, plate by plate, with a vector
    for count in (1, 2, 10, 100):
        turn, tip_path = tips(count)
        light = np.array([1.0, 0.0])
        for plate in range(1, count + 1):
            axis_direction = np.array([np.cos(plate * turn), np.sin(plate * turn)])
            light = (light @ axis_direction) * axis_direction     # a plate keeps the part along its axis
        assert np.allclose(light, tip_path[-1], atol=1e-12)
    kept_two = np.cos(np.pi / 4) ** 2
    assert abs(kept_two - 0.5) < 1e-12                             # cos(45°) × cos(45°) = one half
    assert abs(np.cos(np.pi / 2)) < 1e-12                          # one plate at 90° blocks everything
    bound = {count: 1 - np.pi ** 2 / (8 * count) for count in (2, 10, 100)}
    for count in bound:
        assert np.cos(np.pi / (2 * count)) ** count >= bound[count]
    assert bound[10] >= 0.87 and bound[100] >= 0.987               # the chapter: 87% and 98.7%

    figure, axes = plt.subplots(1, 3, figsize=(12.5, 5.2))
    figure.subplots_adjust(top=0.82, bottom=0.02, left=0.01, right=0.99)
    titles = {1: "One plate at 90°\nlight kept: 0 (blocked)",
              2: "Two turns of 45°\n(horizontal, 45°, vertical plates)\nlight kept: cos(45°) × cos(45°) = 0.5",
              10: "Ten turns of 9° (plate_count 10)\nlight kept: 0.883, at least 1 − π²/80 = 0.877"}
    for axis, count in zip(axes, (1, 2, 10)):
        turn, tip_path = tips(count)
        axis.add_patch(Arc((0, 0), 2, 2, theta1=0, theta2=90, color=GREY, lw=1, ls="--"))
        for plate in range(1, count + 1):
            direction = np.array([np.cos(plate * turn), np.sin(plate * turn)])
            axis.plot([-0.0, 1.08 * direction[0]], [0, 1.08 * direction[1]], color=GREEN, lw=1.0, alpha=0.7)
        axis.plot(tip_path[:, 0], tip_path[:, 1], color=ORANGE, lw=1.6, marker="o", ms=4)
        axis.annotate("", (1, 0), (0, 0), arrowprops=dict(arrowstyle="->", color=BLUE, lw=2.2))
        final = tip_path[-1]
        axis.annotate("", (final[0], final[1]), (0, 0), arrowprops=dict(arrowstyle="->", color=RED, lw=2.4))
        axis.text(0.5, -0.1, "light in: strength 1", color=BLUE, ha="center", fontsize=9.5)
        if count == 1:
            axis.text(0.06, 0.7, "nothing\npasses", color=RED, fontsize=10)
        else:
            axis.text(final[0] + 0.05, final[1] + 0.07, f"light out: {final[1]:.3g}", color=RED, ha="left", fontsize=9.5, bbox=dict(fc="white", ec="none", pad=1))
        axis.set_aspect("equal")
        axis.set_xlim(-0.12, 1.2)
        axis.set_ylim(-0.2, 1.15)
        axis.axis("off")
        axis.set_title(titles[count], fontsize=10)
    axes[0].text(0.3, 0.45, "green: plate axes\norange: the light after\neach plate", fontsize=9, color="black", va="top")
    save(figure, "12-diagram-plates-turning-light.png")
    return np.cos(np.pi / 20) ** 10


# ---------------------------------------------------------------------------------------------------------------
# Chapter 13. The same factor again and again: 50 layers of gain 0.8, 1.0 and 1.2 on a signal of length 1.
# ---------------------------------------------------------------------------------------------------------------
def draw_factor_chain():
    gains = (0.8, 1.0, 1.2)
    layers = 50
    results = {}
    for gain in gains:
        length = 1.0
        for _ in range(layers):                                    # route 1: repeat the step
            length *= gain
        assert abs(length - gain ** layers) < 1e-9 * max(1.0, gain ** layers)   # route 2: the power
        results[gain] = length
    assert abs(results[0.8] - 1.4e-5) < 0.05e-5                    # chapter: 1.4e-5, 1 and 9100
    assert abs(results[1.0] - 1.0) < 1e-12
    assert abs(results[1.2] - 9100) < 1.0

    figure, axis = plt.subplots(figsize=(11.5, 5.8), constrained_layout=True)
    row_height = 2.6
    labels = {0.8: ("gain 0.8: fades", RED), 1.0: ("gain 1.0: carried unchanged", GREEN), 1.2: ("gain 1.2: blows up", ORANGE)}
    shown = 5                                                       # bars for the signal before the layers and after 4
    for row, gain in enumerate(gains):
        base = (2 - row) * row_height
        name, colour = labels[gain]
        for k in range(shown):
            x = 1.7 * k
            height = gain ** k
            axis.add_patch(plt.Rectangle((x - 0.18, base), 0.36, height, color=colour, alpha=0.85))
            axis.text(x, base + height + 0.07, f"{height:.2g}" if gain != 1.0 else "1", ha="center", fontsize=9.5)
            if k < shown - 1:
                box = FancyBboxPatch((x + 0.5, base + 0.35), 0.7, 0.6, boxstyle="round,pad=0.03", fc="white", ec="black")
                axis.add_patch(box)
                axis.text(x + 0.85, base + 0.65, f"× {gain:g}", ha="center", va="center", fontsize=10)
                axis.annotate("", (x + 0.5, base + 0.65), (x + 0.2, base + 0.65), arrowprops=dict(arrowstyle="->", color="black"))
                axis.annotate("", (x + 1.5, base + 0.65), (x + 1.2, base + 0.65), arrowprops=dict(arrowstyle="->", color="black"))
        axis.text(-0.45, base + 1.0, name, ha="right", va="center", fontsize=10.5, color=colour, fontweight="bold")
        axis.text(1.7 * shown - 0.2, base + 0.65, "…  after 50 layers:", ha="left", va="center", fontsize=10)
        axis.text(1.7 * shown + 2.55, base + 0.65, {0.8: "0.8⁵⁰ = 1.4 × 10⁻⁵", 1.0: "1⁵⁰ = 1", 1.2: "1.2⁵⁰ = 9100"}[gain], ha="left", va="center", fontsize=11, color=colour, fontweight="bold")
        axis.plot([-0.4, 1.7 * shown + 4.8], [base - 0.12, base - 0.12], color=GREY, lw=0.6)
    axis.set_xlim(-4.2, 1.7 * shown + 5.2)
    axis.set_ylim(-0.4, 3 * row_height - 0.2)
    axis.axis("off")
    axis.text(0.0, 3 * row_height - 0.55, "Bar height: length of the signal after 0, 1, 2, 3 and 4 layers (it starts at 1)", fontsize=10)
    axis.set_title("One factor, repeated: a layer multiplies the signal by its gain, every time", fontsize=11.5)
    save(figure, "13-diagram-factor-chain.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 14. Three ways to combine slope: stacking (depth 8, gain 1.3 each: 8.16), averaging, a skip (branch slope).
# ---------------------------------------------------------------------------------------------------------------
def draw_combining_slope():
    gain, depth = 1.3, 8
    running = [1.0]
    for _ in range(depth):
        running.append(running[-1] * gain)                         # route 1: multiply layer by layer
    assert abs(running[-1] - gain ** depth) < 1e-12                # route 2: the power
    assert round(running[-1], 2) == 8.16                           # chapter: 8.16 against 1.3 for one layer
    skip = {}
    for branch_slope in (0.3, 0.9, 1.5):
        low, high = 1 - branch_slope, 1 + branch_slope
        skip[branch_slope] = (low, high)
    assert np.allclose(skip[0.3], (0.7, 1.3)) and np.allclose(skip[0.9], (0.1, 1.9))     # chapter: 0.7 to 1.3, 0.1 to 1.9
    assert abs(skip[1.5][0] + 0.5) < 1e-12                         # chapter: smallest quotient -0.500 for slope 1.5
    # the averaging rule, with two members: no steeper than the steeper member
    member_slopes, shares = np.array([3.0, 1.0]), np.array([0.5, 0.5])
    average_limit = float(shares @ member_slopes)
    assert abs(shares.sum() - 1) < 1e-12 and average_limit <= member_slopes.max() and abs(average_limit - 2.0) < 1e-12

    figure, axes = plt.subplots(1, 3, figsize=(13.5, 4.8), constrained_layout=True)
    axis = axes[0]
    axis.bar(range(depth + 1), running, color=BLUE)
    for k in (0, 1, depth):
        axis.text(k, running[k] + 0.15, f"{running[k]:.3g}" if k < depth else f"{running[k]:.2f}", ha="center", fontsize=9.5)
    axis.set_xlabel("layers stacked (each has slope limit 1.3)")
    axis.set_ylabel("slope limit of the stack")
    axis.set_ylim(0, 9.6)
    axis.set_title("Stacking multiplies:\n1.3 × 1.3 × … (8 times) = 8.16", fontsize=10.5)

    axis = axes[1]
    axis.bar([0, 1], member_slopes, color=[ORANGE, PURPLE], width=0.55)
    axis.bar([2], [average_limit], color=GREEN, width=0.55)
    axis.axhline(member_slopes.max(), color="black", ls="--", lw=1.2)
    axis.text(2.45, member_slopes.max() + 0.08, "steepest member", ha="right", fontsize=9.5)
    axis.set_xticks([0, 1, 2])
    axis.set_xticklabels(["model 1", "model 2", "their average\n(shares ½, ½)"])
    axis.set_ylabel("slope limit")
    axis.set_ylim(0, 4)
    axis.set_title("Averaging never raises it:\nthe average sits at or below the steepest member", fontsize=10.5)
    axis.text(1.0, 3.55, "heights illustrative: the chapter\ngives no numbers for this rule", ha="center", fontsize=8.5, color=GREY)

    axis = axes[2]
    colours = {0.3: GREEN, 0.9: BLUE, 1.5: RED}
    for row, branch_slope in enumerate((0.3, 0.9, 1.5)):
        low, high = skip[branch_slope]
        y = 2 - row
        axis.plot([low, high], [y, y], color=colours[branch_slope], lw=7, solid_capstyle="butt")
        axis.plot([1], [y], "o", color="black", ms=6)
        axis.text(high + 0.08, y + 0.05, f"{low:g} to {high:g}", va="center", fontsize=9.5)
        axis.text(-0.6, y, f"branch slope {branch_slope:g}", va="center", ha="right", fontsize=9.5, color=colours[branch_slope])
    axis.axvline(0, color="black", lw=1)
    axis.text(0.03, -0.55, "0: two inputs merge", fontsize=9, ha="left")
    axis.text(1, 2.45, "black dot: the 1 that the skip adds", ha="center", fontsize=9.5)
    axis.set_xlim(-4.0, 3.9)
    axis.set_ylim(-0.9, 2.8)
    axis.set_yticks([])
    axis.set_xlabel("slope of the layer: output change per unit of input change")
    axis.set_title("A skip adds one: slope between\n1 − branch_slope and 1 + branch_slope", fontsize=10.5)
    save(figure, "14-diagram-three-ways-to-combine.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 15. An average never leaves the region its values span: the average of 2, 4 and 9 lies between 2 and 9.
# The ideal denoiser at an input half way between two examples (five and six fingers) says 5.5.
# ---------------------------------------------------------------------------------------------------------------
def draw_average():
    values = np.array([2.0, 4.0, 9.0])
    weight_sets = [np.array([1 / 3, 1 / 3, 1 / 3]), np.array([0.7, 0.2, 0.1]), np.array([0.05, 0.05, 0.9])]
    averages = []
    for shares in weight_sets:
        assert abs(shares.sum() - 1) < 1e-12
        average = float(shares @ values)                          # route 1: the dot product
        check = sum(share * value for share, value in zip(shares, values))   # route 2: written out
        assert abs(average - check) < 1e-12 and values.min() <= average <= values.max()
        averages.append(average)
    assert abs(averages[0] - 5.0) < 1e-12 and abs(averages[1] - 3.1) < 1e-12 and abs(averages[2] - 8.4) < 1e-12
    # two examples at 0 and 1 with labels 5 and 6; at the midpoint the shares are equal, so the answer is 5.5
    labels = np.array([5.0, 6.0])
    positions = np.array([0.0, 1.0])
    query = 0.5
    for noise_level in (0.1, 0.5, 1.0):                            # equal distance: equal shares, at every noise level
        scores = -((query - positions) ** 2) / (2 * noise_level ** 2)
        shares = np.exp(scores) / np.exp(scores).sum()
        assert abs(shares @ labels - 5.5) < 1e-12 and np.allclose(shares, 0.5)

    figure, axes = plt.subplots(1, 2, figsize=(12, 5.0), constrained_layout=True, gridspec_kw={"width_ratios": [1.5, 1]})
    axis = axes[0]
    axis.axvspan(values.min(), values.max(), color=GREEN, alpha=0.13)
    axis.text(5.5, 5.35, "the region the values span: 2 to 9", ha="center", color=GREEN, fontsize=10)
    for row, (shares, average) in enumerate(zip(weight_sets, averages)):
        y = 4.2 - 1.5 * row
        axis.plot([0.3, 10.2], [y, y], color=GREY, lw=0.8)
        for value, share, colour in zip(values, shares, (ORANGE, BLUE, PURPLE)):
            axis.scatter([value], [y], s=60 + 1300 * share, color=colour, alpha=0.85, zorder=3)
            axis.text(value, y + 0.4, f"share {share:.2g}", ha="center", fontsize=9)
        axis.plot([average], [y - 0.3], marker="^", color="black", ms=13, zorder=4)
        axis.text(average, y - 0.72, f"average {average:.3g}", ha="center", fontsize=9.5, fontweight="bold")
    for value, colour in zip(values, (ORANGE, BLUE, PURPLE)):
        axis.text(value, -0.1, f"value {value:g}", ha="center", fontsize=9.5, color=colour)
    axis.set_xlim(0.3, 10.2)
    axis.set_ylim(-0.5, 5.7)
    axis.set_yticks([])
    axis.set_xlabel("number line (dot area = share of the weight)")
    axis.set_title("Any weights, the average stays between the smallest and the largest value", fontsize=10.5)

    axis = axes[1]
    axis.axhline(0, color="black", lw=0.8)
    axis.set_xlim(-0.35, 1.35)
    axis.set_ylim(-1.0, 3.2)
    for position, label, colour in zip(positions, labels, (ORANGE, PURPLE)):
        axis.plot([position], [0], "s", color=colour, ms=16)
        axis.text(position, -0.45, f"example at {position:g}\nlabel {label:g}", ha="center", fontsize=9.5, color=colour)
        axis.annotate("", (query + (0.04 if position < query else -0.04), 1.08), (position, 0.12),
                      arrowprops=dict(arrowstyle="->", color=colour, lw=1.8))
        axis.text((position + query) / 2 + (-0.05 if position < query else 0.05), 0.75, "share ½", ha="center", fontsize=9.5, color=colour)
    axis.plot([query], [1.15], "o", color="black", ms=11)
    axis.text(query, 1.45, "new input 0.5\nequally far from both", ha="center", fontsize=9.5)
    axis.text(query, 2.35, "answer = ½ × 5 + ½ × 6 = 5.5", ha="center", fontsize=10.5, fontweight="bold",
              bbox=dict(boxstyle="round", fc="white", ec="black"))
    axis.set_yticks([])
    axis.set_xticks([0, 0.5, 1])
    axis.set_xlabel("input")
    axis.set_title("The ideal denoiser between a five-finger\nand a six-finger hand blends them", fontsize=10.5)
    save(figure, "15-diagram-average-as-weights.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 16. The dimple. Model: profile(position) + slope × height, slope 8, vertical error 0.990, profile slope limit 1.
# ---------------------------------------------------------------------------------------------------------------
def draw_dimple():
    slope, vertical_error, profile_slope_limit = 8.0, 0.990, 1.0
    lower = vertical_error / np.sqrt(1 + (profile_slope_limit + slope) ** 2)
    upper = vertical_error / slope
    assert round(lower, 3) == 0.109 and round(upper, 3) == 0.124   # the chapter's bounds, 0.109 and 0.124
    position = 0.5                                                  # where the data point sits (illustrative)
    profile = np.sin(position)
    label = profile + vertical_error
    step_off = (label - profile) / slope                           # the dimple step: height that reaches the label
    assert abs(step_off - upper) < 1e-12 and abs(profile + slope * step_off - label) < 1e-12
    # nearest distance in the cross-section through the data point (position held fixed): point to line
    nearest = vertical_error / np.sqrt(1 + slope ** 2)             # route 1: distance from a point to a line
    heights = np.linspace(-1, 1, 2000001)
    route_two = np.min(np.hypot(heights, profile + slope * heights - label))   # route 2: brute force along the line
    assert abs(nearest - route_two) < 1e-6 and lower <= nearest <= upper
    assert abs(nearest - 0.1228) < 5e-5                            # between the bounds; the chapter's measured 0.122 is a mean
    # loss on the data does not see the slope: at height 0 the model is the profile for every slope
    assert all(abs((profile + k * 0.0) - profile) < 1e-15 for k in (0.5, 2.0, 8.0, 50.0))

    figure, axes = plt.subplots(1, 2, figsize=(11.5, 5.8), constrained_layout=True, gridspec_kw={"width_ratios": [1.15, 1]})
    axis = axes[0]
    position_axis = np.linspace(0, 3.2, 300)
    axis.plot(position_axis, np.sin(position_axis), color=BLUE, lw=2.2, label="what the model does on real data (height 0)")
    axis.plot([position], [label], "*", color=ORANGE, ms=16, label="a data point with its label")
    axis.annotate("", (position, label), (position, profile), arrowprops=dict(arrowstyle="<->", color=RED, lw=1.8))
    axis.text(position + 0.08, (label + profile) / 2, f"vertical error {vertical_error:.3f}\nthe only thing the loss sees", color=RED, fontsize=9.5, va="center")
    axis.axhline(0, color="black", lw=0.6)
    axis.set_xlabel("position along the sheet the real data lies on")
    axis.set_ylabel("output")
    axis.set_ylim(-0.4, 1.75)
    axis.legend(loc="lower right", fontsize=9)
    axis.set_title("On the sheet: the data point is far from the model\nin output, and the loss counts that", fontsize=10.5)

    axis = axes[1]
    height_axis = np.linspace(-0.6, 0.6, 4000)
    axis.plot(height_axis, profile + slope * height_axis, color=BLUE, lw=2.2, label="model, slope 8 off the sheet")
    axis.axvline(0, color="black", lw=0.8)
    axis.text(-0.48, label + 0.2, "the sheet is the\nvertical line (height 0).\nThere the model is 0.990\nbelow the star, off the\npicture.", fontsize=8.5, va="top")
    axis.plot([0], [label], "*", color=ORANGE, ms=16)
    axis.plot([0], [profile], "o", color=BLUE, ms=7)
    axis.annotate("", (step_off, label), (0, label), arrowprops=dict(arrowstyle="->", color=RED, lw=2))
    axis.text(0.2, label + 0.06, f"step off the sheet:\n0.990 / 8 = {upper:.3f}", color=RED, fontsize=9.5)
    foot_height = (vertical_error * slope) / (1 + slope ** 2)       # foot of the perpendicular from the data point to the line
    foot = np.array([foot_height, profile + slope * foot_height])
    axis.plot([0, foot[0]], [label, foot[1]], color=GREEN, lw=2)
    axis.text(-0.48, label - 0.22, f"nearest point of the model:\ndistance {nearest:.3f}", color=GREEN, fontsize=9.5)
    axis.add_patch(Circle((0, label), lower, fill=False, ec=PURPLE, ls="--", lw=1.3))
    axis.text(-0.48, label + 0.37, f"dashed circle: lower bound {lower:.3f}\nthe model never enters it", color=PURPLE, fontsize=9, va="center")
    axis.set_aspect("equal")
    axis.set_xlim(-0.5, 0.5)
    axis.set_ylim(label - 0.45, label + 0.4)
    axis.set_xlabel("height off the sheet")
    axis.set_ylabel("output")
    axis.set_title("Across the sheet at the data point: one tiny step\nstraight off it reaches the label", fontsize=10.5)
    save(figure, "16-diagram-dimple-step.png")


if __name__ == "__main__":
    FIGURES.mkdir(parents=True, exist_ok=True)
    draw_travel()
    draw_kernel_factor()
    kernel_value = draw_lift()
    plate_ten = draw_plates()
    draw_factor_chain()
    draw_combining_slope()
    draw_average()
    draw_dimple()
    print(f"kernel overlap {kernel_value:.4f}; ten plates keep {plate_ten:.4f}")
