"""Explanatory diagrams for chapters 25 to 32 of the book, one each.

Every diagram is a schematic: it is drawn from the numbers of its chapter's "An example you can do by hand", and the
script asserts those numbers (each worked out twice, by two different routes) so that text and picture cannot
disagree. Where a chapter has no numbers for a step, the numbers are round and illustrative, and the picture says so.

    python experiments/diagrams/draw_ch25_to_32.py

Images go to book/figures/NN-diagram-<what>.png.
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle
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


def box(axis, x, y, width, height, text, color, fontsize=10, text_color="black", alpha=0.18):
    """A rounded box centred on (x, y) with text in it."""
    axis.add_patch(FancyBboxPatch((x - width / 2, y - height / 2), width, height, boxstyle="round,pad=0.02,rounding_size=0.08",
                                  fc=color, ec=color, alpha=alpha, lw=0))
    axis.add_patch(FancyBboxPatch((x - width / 2, y - height / 2), width, height, boxstyle="round,pad=0.02,rounding_size=0.08",
                                  fc="none", ec=color, lw=1.4))
    axis.text(x, y, text, ha="center", va="center", fontsize=fontsize, color=text_color)


def arrow(axis, start, end, color="black", lw=1.6, style="->", **kwargs):
    axis.annotate("", xy=end, xytext=start, arrowprops=dict(arrowstyle=style, color=color, lw=lw, shrinkA=0, shrinkB=0, **kwargs))


# ---------------------------------------------------------------------------------------------------------------
# Chapter 25. Scores (2, 0, 0), label (1, 0, 0): shares about 0.787, 0.107, 0.107; push = share minus label.
# Two classes, label yes: sigmoid 0.5, 0.881, 0.982 and loss 0.693, 0.127, 0.018; label 0.9 has its best score at ln 9.
# ---------------------------------------------------------------------------------------------------------------
def draw_classification():
    scores = np.array([2.0, 0.0, 0.0])
    label = np.array([1.0, 0.0, 0.0])
    exponentials = np.exp(scores)                                   # route 1: shares from the exponentials
    shares = exponentials / exponentials.sum()
    shares_stable = np.exp(scores - scores.max()) / np.exp(scores - scores.max()).sum()   # route 2: shift by the maximum first
    assert np.allclose(shares, shares_stable, atol=1e-12)
    assert abs(shares.sum() - 1) < 1e-12
    assert round(float(exponentials[0]), 2) == 7.39 and round(float(exponentials.sum()), 2) == 9.39      # "e² about 7.39, total about 9.39"
    assert [round(float(s), 3) for s in shares] == [0.787, 0.107, 0.107]
    push = shares - label
    assert [round(float(p), 3) for p in push] == [-0.213, 0.107, 0.107]
    assert abs(push.sum()) < 1e-12                                  # the push adds up to zero: what the first gains the others lose

    def sigmoid(score):
        return 1 / (1 + np.exp(-score))

    for score, want_sigmoid, want_loss in [(0, 0.5, 0.693), (2, 0.881, 0.127), (4, 0.982, 0.018)]:
        assert round(float(sigmoid(score)), 3) == want_sigmoid
        assert round(float(-np.log(sigmoid(score))), 3) == want_loss                 # route 1: minus the log of the sigmoid
        assert round(float(np.log1p(np.exp(-score))), 3) == want_loss                # route 2: log(1 + e^-score)
    best_soft = np.log(9)
    assert abs(sigmoid(best_soft) - 0.9) < 1e-12 and round(float(best_soft), 1) == 2.2
    assert abs(np.log(0.9 / 0.1) - best_soft) < 1e-12

    figure, axes = plt.subplots(2, 2, figsize=(11, 7.4), constrained_layout=True)
    names = ["class 1", "class 2", "class 3"]
    x = np.arange(3)

    axis = axes[0, 0]
    axis.bar(x, scores, color=BLUE, width=0.55)
    for i in range(3):
        axis.text(i, scores[i] + 0.1, f"score {scores[i]:g}\ne^{scores[i]:g} = {exponentials[i]:.2f}", ha="center", fontsize=9.5)
    axis.set_xticks(x)
    axis.set_xticklabels(names)
    axis.set_ylim(0, 3.1)
    axis.set_ylabel("score")
    axis.set_title(f"1. Scores (2, 0, 0); the exponentials add to {exponentials.sum():.2f}", fontsize=10.5)

    axis = axes[0, 1]
    width = 0.34
    axis.bar(x - width / 2, shares, width, color=ORANGE, label="share (softmax of the scores)")
    axis.bar(x + width / 2, label, width, color=GREY, label="label (1, 0, 0)")
    for i in range(3):
        axis.text(i - width / 2, shares[i] + 0.02, f"{shares[i]:.3f}", ha="center", fontsize=9.5)
    axis.set_xticks(x)
    axis.set_xticklabels(names)
    axis.set_ylim(0, 1.35)
    axis.legend(loc="upper right", fontsize=9)
    axis.set_title(f"2. Shares add up to {shares.sum():g}", fontsize=10.5)

    axis = axes[1, 0]
    colors = [GREEN if p < 0 else RED for p in push]
    axis.bar(x, push, color=colors, width=0.55)
    axis.axhline(0, color="black", lw=1)
    axis.text(0, push[0] - 0.045, f"{push[0]:+.3f}\nscore pushed UP", ha="center", va="top", fontsize=9.5, color=GREEN)
    for i in (1, 2):
        axis.text(i, push[i] + 0.02, f"{push[i]:+.3f}\nscore pushed DOWN", ha="center", va="bottom", fontsize=9.5, color=RED)
    axis.set_xticks(x)
    axis.set_xticklabels(names)
    axis.set_ylim(-0.42, 0.28)
    axis.set_ylabel("share − label")
    axis.set_title("3. The push on each score: prediction minus label", fontsize=10.5)

    axis = axes[1, 1]
    grid = np.linspace(-1.5, 8, 400)
    axis.plot(grid, -np.log(sigmoid(grid)), color=BLUE, lw=2, label="label yes (1): falls for ever, never 0")
    soft = -(0.9 * np.log(sigmoid(grid)) + 0.1 * np.log(1 - sigmoid(grid)))
    axis.plot(grid, soft, color=PURPLE, lw=2, label="label 0.9: lowest at ln 9 = 2.2")
    for score in (0, 2, 4):
        axis.plot([score], [-np.log(sigmoid(score))], "o", color=BLUE, ms=7)
        place = {0: (0.35, 0.93), 2: (2.35, 0.17), 4: (4.2, 0.13)}[score]
        axis.text(place[0], place[1], f"score {score}: loss {-np.log(sigmoid(score)):.3f}", fontsize=9, color=BLUE, va="center")
    axis.plot([best_soft], [soft[np.argmin(abs(grid - best_soft))]], "o", color=PURPLE, ms=8)
    axis.set_ylim(0, 1.5)
    axis.set_xlim(-1.5, 8)
    axis.set_xlabel("score")
    axis.set_ylabel("loss")
    axis.legend(loc="upper right", fontsize=9)
    axis.set_title("4. Two classes: a sure label has no best score,\na soft label has a finite one", fontsize=10.5)
    figure.suptitle("Schematic of the example: softmax shares, the push share − label, and the loss against the score", fontsize=11.5)
    save(figure, "25-diagram-push-on-a-score.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 26. Mistake bound (radius / margin)², radius 10, margin 2 -> 25, margin 1 -> 100.
# The update after a mistake: weights + label × example (illustrative numbers). XOR: the diagonal scores add up equal.
# ---------------------------------------------------------------------------------------------------------------
def draw_perceptron():
    radius, margin = 10, 2
    assert (radius / margin) ** 2 == 25 and (radius / 1) ** 2 == 100 and 25 == radius ** 2 // margin ** 2
    # illustrative update: weights (1, 1), example (-2, 1) with label +1; the score -1 is a mistake (not positive)
    weights = np.array([1.0, 1.0])
    example = np.array([-2.0, 1.0])
    label = 1
    score_before = float(weights @ example)
    assert score_before == -1.0 and score_before <= 0
    new_weights = weights + label * example
    assert np.allclose(new_weights, [-1.0, 2.0])
    score_after = float(new_weights @ example)
    assert score_after == 4.0 and abs(score_after - (score_before + label * (example @ example))) < 1e-12   # rises by the squared length, 5
    # XOR with the chapter's weights 1, 1 and bias -1: scores -1, 1, 0, 0; the two diagonals add to the same number
    corners = [(0, 0), (1, 1), (0, 1), (1, 0)]
    first_weight, second_weight, bias = 1, 1, -1
    flat = [first_weight * a + second_weight * b + bias for a, b in corners]
    assert flat == [-1, 1, 0, 0]
    assert flat[0] + flat[1] == flat[2] + flat[3] == 0
    generator = np.random.default_rng(0)
    for _ in range(1000):                                           # for any weights the two sums agree (route 2: the algebra)
        w1, w2, b = generator.normal(size=3)
        total_wanted_negative = (b) + (w1 + w2 + b)
        total_wanted_positive = (w2 + b) + (w1 + b)
        assert abs(total_wanted_negative - total_wanted_positive) < 1e-12

    figure, axes = plt.subplots(1, 3, figsize=(13.5, 4.9), constrained_layout=True)

    # Panel 1: the bound
    axis = axes[0]
    axis.add_patch(Circle((0, 0), radius, fill=False, ec=BLUE, lw=1.6))
    axis.fill([-margin, margin, margin, -margin], [-10, -10, 10, 10], color=GREY, alpha=0.25)
    axis.axvline(0, color="black", lw=1.6)
    points_right = [(2.6, 5.5), (4, -4), (6, -1.0), (8.5, -3.4), (3.4, 8.2), (7.1, 6.2), (2.3, -8.4), (5, -7.4)]
    points_left = [(-x, y) for x, y in [(2.5, 2.5), (4.4, 7.5), (7.2, -1.0), (3, -6.6), (8.7, 4), (5.5, -1)]]
    for x_, y_ in points_right:
        assert np.hypot(x_, y_) <= radius and x_ >= margin
    for x_, y_ in points_left:
        assert np.hypot(x_, y_) <= radius and x_ <= -margin
    axis.scatter(*zip(*points_right), color=GREEN, s=36, zorder=3)
    axis.scatter(*zip(*points_left), color=RED, s=36, zorder=3)
    arrow(axis, (0, 0), (radius * 0.7071, radius * 0.7071), color=BLUE)
    axis.text(6.3, 3.6, "radius = 10", color=BLUE, rotation=45, fontsize=10, ha="center", va="top")
    arrow(axis, (0, -11.0), (margin, -11.0), color="black", style="<->", lw=1.2)
    axis.text(2.7, -11.0, "margin = 2", ha="left", va="center", fontsize=10)
    axis.text(0, 12.0, "(radius / margin)² = (10 / 2)² = 25", ha="center", fontsize=10.5, color=BLUE)
    axis.text(0, 14.0, "at most 25 mistakes (margin 1: 100)", ha="center", fontsize=10.5, color=BLUE)
    axis.set_xlim(-12, 12)
    axis.set_ylim(-12.5, 15.5)
    axis.set_aspect("equal")
    axis.set_xticks([])
    axis.set_yticks([])
    axis.set_title("1. Examples inside the circle,\nnone inside the grey band round the line", fontsize=10.5)

    # Panel 2: the update after a mistake
    axis = axes[1]
    limit = 4.2
    t = np.linspace(-limit, limit, 2)
    axis.fill([-limit, limit, limit], [limit, -limit, limit], color=ORANGE, alpha=0.10)          # positive side of the old line
    axis.plot(t, -t, color=ORANGE, lw=2, label="boundary before (weights 1, 1)")
    axis.plot(t, t / 2, color=BLUE, lw=2, label="boundary after (weights −1, 2)")
    axis.plot([example[0]], [example[1]], "o", color=GREEN, ms=11, zorder=4)
    axis.annotate("example (−2, 1), label +1\nscore before = −1: a mistake", example, (-4.0, -0.45), fontsize=9.5, color=GREEN, va="center",
                  arrowprops=dict(arrowstyle="->", color=GREEN))
    arrow(axis, (0, 0), weights, color=ORANGE, lw=2)
    arrow(axis, (0, 0), new_weights, color=BLUE, lw=2)
    axis.plot([weights[0], new_weights[0]], [weights[1], new_weights[1]], color=GREEN, lw=1.5, ls="--")
    axis.text(1.0, 0.6, "weights\n(1, 1)", color=ORANGE, fontsize=9.5, ha="left", va="top")
    axis.text(-0.85, 2.3, "new weights\n(−1, 2)", color=BLUE, fontsize=9.5, ha="left", va="bottom")
    axis.text(4.1, 3.95, "add label × example:\n(1, 1) + (−2, 1) = (−1, 2)\nscore after = 4", fontsize=9.5, ha="right", va="top")
    axis.legend(loc="lower left", fontsize=8.5)
    axis.set_xlim(-limit, limit)
    axis.set_ylim(-limit, limit)
    axis.set_aspect("equal")
    axis.set_title("2. A mistake moves the weights toward the example\nand the line turns (illustrative numbers)", fontsize=10.5)

    # Panel 3: XOR
    axis = axes[2]
    axis.plot([0, 1], [0, 1], color=PURPLE, lw=2)
    axis.plot([0, 1], [1, 0], color=PURPLE, lw=2)
    axis.plot([0.5], [0.5], "s", color=PURPLE, ms=9)
    wanted = {(0, 0): "no", (1, 1): "no", (0, 1): "yes", (1, 0): "yes"}
    for (a, b), score in zip(corners, flat):
        color = RED if wanted[(a, b)] == "no" else GREEN
        axis.plot([a], [b], "o", color=color, ms=15, zorder=4)
        dx = -0.17 if a == 0 else 0.17
        dy = -0.1 if b == 0 else 0.1
        axis.text(a + dx, b + dy, f"score {score}\nwants {wanted[(a, b)]}", ha="right" if a == 0 else "left", va="top" if b == 0 else "bottom", fontsize=9.5, color=color)
    axis.annotate("the diagonals share\none midpoint", (0.5, 0.5), (0.5, 1.3), ha="center", fontsize=9.5, color=PURPLE, arrowprops=dict(arrowstyle="->", color=PURPLE))
    axis.text(0.5, -0.50, "(−1) + 1 = 0 = 0 + 0: for any weights and bias,\nscore(0,0) + score(1,1) = score(0,1) + score(1,0).\nSo they cannot be negative, negative, positive, positive.",
              ha="center", va="top", fontsize=9.5)
    axis.set_xlim(-0.75, 1.75)
    axis.set_ylim(-0.95, 1.55)
    axis.set_aspect("equal")
    axis.set_xticks([])
    axis.set_yticks([])
    axis.set_title("3. XOR: the weights 1, 1 and bias −1\ngive scores −1, 1, 0, 0", fontsize=10.5)
    figure.suptitle("Schematic: the mistake bound, one perceptron update, and why no flat score splits XOR", fontsize=11.5)
    save(figure, "26-diagram-perceptron-and-xor.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 27. The critic's best prediction is the share that is real (3 and 1 -> 0.75; 2 and 2 -> 0.5; made 0 -> 1, never
# reached). The spiral: (1, 0) -> (1, 0.1) -> (0.99, 0.2), squared distance 1, 1.01, 1.0201 with learning_rate 0.1.
# ---------------------------------------------------------------------------------------------------------------
def draw_two_players():
    shares = {}
    for real, made in [(3, 1), (2, 2), (2, 0)]:
        shares[(real, made)] = real / (real + made)
    assert shares[(3, 1)] == 0.75 and shares[(2, 2)] == 0.5 and shares[(2, 0)] == 1.0
    assert abs(3 / 4 - (1 - 1 / 4)) < 1e-12                           # route 2: one minus the made share
    learning_rate = 0.1
    state = (1.0, 0.0)
    path = [state]
    for _ in range(2):
        x_, y_ = path[-1]
        path.append((x_ - learning_rate * y_, y_ + learning_rate * x_))
    assert np.allclose(path, [(1, 0), (1, 0.1), (0.99, 0.2)])
    squared = [x_ ** 2 + y_ ** 2 for x_, y_ in path]
    assert np.allclose(squared, [1, 1.01, 1.0201])
    assert np.allclose(squared, [(1 + learning_rate ** 2) ** k for k in range(3)])    # route 2: the chapter's factor 1 + learning_rate²
    assert abs(0.9801 + 0.04 - 1.0201) < 1e-12

    figure = plt.figure(figsize=(11.5, 8.0), constrained_layout=True)
    grid = figure.add_gridspec(2, 2, height_ratios=[1.05, 1.25])
    # the loop
    axis = figure.add_subplot(grid[0, :])
    axis.set_xlim(0, 11.5)
    axis.set_ylim(0, 5.0)
    axis.axis("off")
    box(axis, 1.1, 3.0, 1.7, 0.8, "noise", GREY)
    box(axis, 3.6, 3.0, 1.9, 0.9, "MAKER\nholds x", BLUE)
    box(axis, 6.1, 3.0, 1.9, 0.8, "made sample", BLUE)
    box(axis, 6.1, 1.2, 1.9, 0.8, "real sample", GREEN)
    box(axis, 8.9, 2.1, 1.9, 0.9, "CRITIC\nholds y", ORANGE)
    box(axis, 10.9 - 0.15, 2.1, 1.0, 0.8, "score", GREY)
    arrow(axis, (1.95, 3.0), (2.65, 3.0))
    arrow(axis, (4.55, 3.0), (5.15, 3.0))
    arrow(axis, (7.05, 3.0), (7.95, 2.35))
    arrow(axis, (7.05, 1.2), (7.95, 1.85))
    arrow(axis, (9.85, 2.1), (10.2, 2.1))
    axis.annotate("", xy=(3.6, 3.5), xytext=(8.9, 2.6), arrowprops=dict(arrowstyle="->", color=BLUE, lw=1.6, connectionstyle="arc3,rad=0.35", ls="--"))
    axis.text(6.3, 4.68, "the maker is trained to push the score down (fool the critic)", color=BLUE, fontsize=9.5, ha="center")
    axis.text(9.4, 0.9, "the critic is trained to tell them apart:\nhigh on real samples, low on made ones", color=ORANGE, fontsize=9.5, ha="center", va="center")
    axis.set_title("1. The two players, each stepping on the other's result", fontsize=10.5)

    # the critic at one input
    axis = figure.add_subplot(grid[1, 0])
    cases = [(3, 1), (2, 2), (2, 0)]
    for i, (real, made) in enumerate(cases):
        share = shares[(real, made)]
        axis.bar(i, share, color=GREEN, width=0.55)
        axis.bar(i, 1 - share, bottom=share, color=BLUE, width=0.55, alpha=0.5)
        axis.text(i, 0.5 * share, f"real {real}", ha="center", va="center", fontsize=9.5)
        axis.text(i, share + 0.5 * (1 - share), f"made {made}" if made else "", ha="center", va="center", fontsize=9.5)
        text = f"best critic:\n{real}/{real + made} = {share:g}" if made else "best critic:\n2/2 = 1, never\nreached by a score"
        axis.text(i, 1.06, text, ha="center", va="bottom", fontsize=9.5)
    axis.set_ylim(0, 1.45)
    axis.set_xlim(-0.6, 2.6)
    axis.set_xticks([0, 1, 2])
    axis.set_xticklabels(["made data\nlands here", "real and made\nequal: cannot tell", "no made data\nlands here"], fontsize=9.5)
    axis.set_yticks([0, 0.5, 1])
    axis.set_ylabel("share that is real")
    axis.set_title("2. At one input the best critic predicts the real share", fontsize=10.5)

    # the spiral
    axis = figure.add_subplot(grid[1, 1])
    xs, ys = zip(*path)
    axis.plot([0, 1], [0, 0], color=GREY, lw=1.2, ls=":")
    axis.plot([0], [0], "*", color="black", ms=12)
    axis.text(0.0, -0.045, "rest (0, 0)", ha="center", va="top", fontsize=9.5)
    axis.plot(xs, ys, "-o", color=BLUE, lw=2, ms=8)
    labels = ["start (1, 0): squared distance 1", "(1, 0.1): 1.01", "(0.99, 0.2): 0.9801 + 0.04 = 1.0201"]
    for (px, py), text in zip(path, labels):
        axis.text(px + 0.04, py, text, fontsize=9.5, ha="left", va="center")
    axis.set_xlim(-0.2, 2.4)
    axis.set_ylim(-0.12, 0.28)
    axis.set_xlabel("x (the maker's number)")
    axis.set_ylabel("y (the critic's number)")
    axis.set_title("3. The by-hand spiral: each step multiplies the squared distance\nfrom rest by 1 + learning_rate² = 1.01 (learning_rate 0.1)", fontsize=10.5)
    figure.suptitle("Schematic of the example: the loop, the critic's best prediction, and two steps of the spiral", fontsize=11.5)
    save(figure, "27-diagram-two-player-loop.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 28. Slopes 2, 0.5, 3 and a readout of 1: product 3. Flipping a score of 0.6 under slope 3 needs a move of 0.2.
# A linear model with weights 2, -3, 1: sizes add to 6; a nudge of 0.05 each changes the score by 0.3.
# ---------------------------------------------------------------------------------------------------------------
def draw_network_slope():
    slopes = [2, 0.5, 3, 1]
    product = float(np.prod(slopes))
    assert product == 3.0 and 2 * 0.5 * 3 * 1 == 3
    gaps = [1.0]
    for slope in slopes:
        gaps.append(gaps[-1] * slope)
    assert gaps == [1.0, 2.0, 1.0, 3.0, 3.0] and gaps[-1] == product
    score, slope_limit = 0.6, 3
    move = score / slope_limit
    assert abs(move - 0.2) < 1e-12 and abs(slope_limit * move - score) < 1e-12
    weights = np.array([2.0, -3.0, 1.0])
    nudge = 0.05
    changes = weights * (nudge * np.sign(weights))
    assert np.allclose(changes, [0.1, 0.15, 0.05]) and abs(changes.sum() - 0.3) < 1e-12
    assert abs(nudge * np.abs(weights).sum() - 0.3) < 1e-12 and np.abs(weights).sum() == 6

    figure = plt.figure(figsize=(11.5, 7.6), constrained_layout=True)
    grid = figure.add_gridspec(2, 2, height_ratios=[1.15, 1.0])
    axis = figure.add_subplot(grid[0, :])
    axis.set_xlim(0, 13.2)
    axis.set_ylim(0.7, 4.6)
    axis.axis("off")
    labels = ["original", "after copier 1\nslope 2", "after copier 2\nslope 0.5", "after copier 3\nslope 3", "after readout\nslope 1"]
    xs = [1.3 + 2.65 * i for i in range(5)]
    for i, (x_, gap) in enumerate(zip(xs, gaps)):
        axis.plot([x_ - gap / 4, x_ + gap / 4], [3.2, 3.2], color=BLUE, lw=3, solid_capstyle="butt")
        axis.plot([x_ - gap / 4] * 2, [3.05, 3.35], color=BLUE, lw=2)
        axis.plot([x_ + gap / 4] * 2, [3.05, 3.35], color=BLUE, lw=2)
        axis.text(x_, 3.55, f"gap {gap:g} cm", ha="center", fontsize=10, color=BLUE)
        axis.text(x_, 2.45, labels[i], ha="center", va="top", fontsize=9.5)
    for i, slope in enumerate(slopes):
        x_mid = (xs[i] + xs[i + 1]) / 2
        box(axis, x_mid, 3.2, 0.8, 0.5, f"× {slope:g}", ORANGE, fontsize=11)
    axis.text(6.6, 4.3, "Two points 1 cm apart end up at most 2 × 0.5 × 3 × 1 = 3 cm apart", ha="center", fontsize=11, color=BLUE)
    axis.text(6.6, 1.65, "the slopes multiply along the stack: product = 3, so the whole network has slope at most 3", ha="center", fontsize=10.5)
    axis.text(6.6, 1.15, "(gaps drawn in proportion, at the largest the stack allows; a real network may stretch less)", ha="center", fontsize=9, color=GREY)
    axis.set_title("1. The photocopier chain: each layer stretches a gap by at most its slope", fontsize=10.5)

    axis = figure.add_subplot(grid[1, 0])
    offset = np.linspace(0, 0.4, 100)
    axis.fill_between(offset, 0.6 - slope_limit * offset, 0.6 + slope_limit * offset, color=BLUE, alpha=0.15, label="where a score of slope at most 3 can lie")
    axis.plot(offset, 0.6 - slope_limit * offset, color=BLUE, lw=2)
    axis.axhline(0, color="black", lw=1)
    axis.plot([0], [0.6], "o", color=GREEN, ms=9)
    axis.plot([move], [0], "o", color=RED, ms=9)
    axis.annotate("score 0.6 at the input", (0, 0.6), (0.03, 1.15), fontsize=9.5, arrowprops=dict(arrowstyle="->", color=GREEN), color=GREEN)
    axis.annotate("a move of 0.6 / 3 = 0.2:\nthe earliest the score can reach 0", (move, 0), (0.205, 0.35), fontsize=9.5, arrowprops=dict(arrowstyle="->", color=RED), color=RED)
    axis.set_ylim(-0.35, 1.9)
    axis.set_xlim(0, 0.4)
    axis.set_xlabel("how far the input is moved")
    axis.set_ylabel("score")
    axis.legend(loc="upper right", fontsize=9)
    axis.set_title("2. Flipping a classifier: a move of at least\nscore / slope = 0.2 is needed", fontsize=10.5)

    axis = figure.add_subplot(grid[1, 1])
    x = np.arange(3)
    axis.bar(x, changes, color=[GREEN, GREEN, GREEN], width=0.5)
    for i in range(3):
        sign = "+" if weights[i] > 0 else "−"
        axis.text(i, changes[i] + 0.006, f"{abs(weights[i]):g} × 0.05 = {changes[i]:.2f}", ha="center", fontsize=9.5)
        axis.text(i, -0.014, f"weight {weights[i]:g}".replace("-", "−") + f"\ninput nudged {sign}0.05", ha="center", va="top", fontsize=9.5)
    axis.text(1, 0.205, f"total change {changes.sum():.1f} = 0.05 × (2 + 3 + 1) = 0.05 × 6", ha="center", fontsize=10.5)
    axis.set_ylim(-0.065, 0.23)
    axis.set_xlim(-0.6, 2.6)
    axis.set_xticks([])
    axis.set_ylabel("change of the score")
    axis.set_title("3. A linear model: the best nudge of at most 0.05\nper input moves the score by 0.05 × (sum of sizes)", fontsize=10.5)
    figure.suptitle("Schematic of the example: slopes multiply along a network", fontsize=11.5)
    save(figure, "28-diagram-slopes-multiply.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 29. The line y = 3x. Point (0, 1): nearest point (0.3, 0.9), field sqrt(0.1) = 0.316. Point (1, 0): signed -0.949.
# Half way, (0.15, 0.95): field 0.158. A safe sphere-tracing step is 0.316; the height 1 could overshoot.
# ---------------------------------------------------------------------------------------------------------------
def draw_distance_field():
    root10 = np.sqrt(10)
    def signed(x_, y_):
        return (y_ - 3 * x_) / root10
    point_above, nearest_above = np.array([0.0, 1.0]), np.array([0.3, 0.9])
    point_below = np.array([1.0, 0.0])
    foot_below = np.array([0.1, 0.3])
    assert abs(np.linalg.norm(point_above - nearest_above) - np.sqrt(0.3 ** 2 + 0.1 ** 2)) < 1e-12
    assert abs(np.sqrt(0.1) - 1 / root10) < 1e-12 and round(1 / root10, 3) == 0.316
    assert abs(nearest_above[1] - 3 * nearest_above[0]) < 1e-12                       # the nearest point is on the line
    assert abs(signed(*point_above) - 1 / root10) < 1e-12 and signed(*point_above) > 0
    assert abs(signed(*point_below) + 3 / root10) < 1e-12 and round(signed(*point_below), 3) == -0.949
    assert abs(np.linalg.norm(point_below - foot_below) - 3 / root10) < 1e-12           # route 2: distance to the foot of the perpendicular
    assert abs(foot_below[1] - 3 * foot_below[0]) < 1e-12 and abs((point_below - foot_below) @ np.array([1, 3])) < 1e-12
    half = (point_above + nearest_above) / 2
    assert np.allclose(half, [0.15, 0.95])
    assert abs(abs(3 * 0.15 - 0.95) / root10 - 0.5 / root10) < 1e-12 and round(0.5 / root10, 3) == 0.158
    assert abs(signed(*half) - signed(*point_above) / 2) < 1e-12
    walk = np.linalg.norm(nearest_above - point_above)
    gradient = np.array([-3.0, 1.0]) / root10
    assert abs(np.linalg.norm(gradient) - 1) < 1e-12                                    # the gradient of the field has length 1
    assert abs(np.linalg.norm(np.array([-3.0, 1.0])) - root10) < 1e-12                  # while the height difference y - 3x has gradient length sqrt 10
    assert abs(np.linalg.norm(point_above + walk * gradient * -1 - nearest_above)) < 1e-12 or abs(np.linalg.norm(point_above - walk * gradient - nearest_above)) < 1e-12

    figure, axes = plt.subplots(1, 2, figsize=(13, 5.8), constrained_layout=True, gridspec_kw={"width_ratios": [1.5, 1]})
    axis = axes[0]
    xg, yg = np.meshgrid(np.linspace(-0.9, 1.5, 500), np.linspace(-0.45, 1.35, 400))
    field = signed(xg, yg)
    levels = np.arange(-1.5, 1.51, 0.25)
    axis.contourf(xg, yg, field, levels=np.linspace(-1.5, 1.5, 25), cmap="RdBu", alpha=0.35)
    contours = axis.contour(xg, yg, field, levels=levels, colors="grey", linewidths=0.7)
    axis.clabel(contours, levels=[-1.0, -0.5, 0.5, 1.0], fmt="%g", fontsize=8)
    line_x = np.array([-0.15, 0.45])
    axis.plot(line_x, 3 * line_x, color="black", lw=2.5)
    note = dict(bbox=dict(boxstyle="round", fc="white", ec="none", alpha=0.85))
    axis.text(-0.2, -0.38, "the line y = 3x (field 0)", fontsize=9.5, ha="right", **note)
    axis.add_patch(Circle(tuple(point_above), walk, fill=False, ec=GREEN, lw=1.8, ls="--"))
    axis.add_patch(Circle(tuple(point_above), 1.0, fill=False, ec=RED, lw=1.5, ls=":"))
    axis.plot(*point_above, "o", color=BLUE, ms=9, zorder=5)
    axis.plot(*nearest_above, "o", color="black", ms=6, zorder=5)
    axis.plot(*half, "o", color=ORANGE, ms=8, zorder=5)
    axis.plot(*point_below, "o", color=PURPLE, ms=9, zorder=5)
    axis.plot(*foot_below, "o", color="black", ms=6, zorder=5)
    axis.plot([point_below[0], foot_below[0]], [point_below[1], foot_below[1]], color=PURPLE, lw=2)
    axis.plot([point_above[0], nearest_above[0]], [point_above[1], nearest_above[1]], color=BLUE, lw=2)
    axis.text(-0.87, 1.3, "(0, 1): field +0.316\nnearest point (0.3, 0.9)", fontsize=9.5, color=BLUE, va="top", ha="left", **note)
    axis.text(1.0, -0.08, "(1, 0): field −0.949", fontsize=9.5, color=PURPLE, ha="center", va="top", **note)
    axis.annotate("half way (0.15, 0.95):\nfield 0.158", half, (-0.87, 0.62), fontsize=9.5, color=ORANGE, va="center", arrowprops=dict(arrowstyle="->", color=ORANGE), **note)
    for gx, gy in [(0.45, 0.05), (0.9, 0.55), (1.15, 0.0), (-0.5, 0.15), (0.75, 1.1)]:
        start = np.array([gx, gy])
        arrow(axis, start, start + 0.3 * gradient, color="black", lw=1.3)
    axis.set_xlim(-0.9, 1.5)
    axis.set_ylim(-0.45, 1.35)
    axis.set_aspect("equal")
    axis.set_xlabel("input\ngreen dashed circle: the safe step 0.316; red dotted circle: a step as long as the height, 1, could overshoot\n"
                    "black arrows: the gradient of the field, always length 1 (drawn at 0.3 of its size)", fontsize=9)
    axis.set_ylabel("output")
    axis.set_title("1. The signed distance field of y = 3x\n(blue above the line, red below)", fontsize=10.5)

    axis = axes[1]
    distance = np.linspace(0, walk, 50)
    field_along = signed(*(point_above[:, None] + (nearest_above - point_above)[:, None] * (distance / walk)))
    height_along = (point_above[1] + (nearest_above[1] - point_above[1]) * distance / walk) - 3 * (point_above[0] + (nearest_above[0] - point_above[0]) * distance / walk)
    assert abs(field_along[0] - 1 / root10) < 1e-12 and abs(field_along[-1]) < 1e-12
    assert abs(height_along[0] - 1) < 1e-12 and abs(height_along[-1]) < 1e-12
    assert np.allclose(field_along, signed(*point_above) - distance)                      # rate exactly one
    assert np.allclose(height_along, 1 - root10 * distance)                               # the vertical error falls at rate sqrt 10
    axis.plot(distance, height_along, color=ORANGE, lw=2, label="height above the line (vertical error): slope √10 = 3.16")
    axis.plot(distance, field_along, color=BLUE, lw=2, label="distance field: slope exactly 1")
    axis.plot([0, walk / 2], [1, 0.5], "o", color=ORANGE, ms=7)
    axis.plot([walk / 2], [0.5 / root10], "o", color=BLUE, ms=7)
    axis.text(walk / 2 + 0.01, 0.5 + 0.03, "half way: 0.5", color=ORANGE, fontsize=9.5)
    axis.text(walk / 2 + 0.01, 0.5 / root10 + 0.03, "half way: 0.158", color=BLUE, fontsize=9.5)
    axis.text(0.005, 0.316 + 0.04, "start 0.316", color=BLUE, fontsize=9.5)
    axis.text(0.005, 1.03, "start 1", color=ORANGE, fontsize=9.5)
    axis.set_xlim(0, walk)
    axis.set_ylim(-0.05, 1.35)
    axis.set_xlabel("distance walked from (0, 1) toward the nearest point (0.316 in all)")
    axis.set_ylabel("value")
    axis.legend(loc="upper right", fontsize=9, bbox_to_anchor=(1.0, 0.82))
    axis.set_title("2. Walking straight to the line: the field falls by\nwhat you walk; the height falls three times faster", fontsize=10.5)
    figure.suptitle("Schematic of the example: the field of the line y = 3x and its gradient of length 1", fontsize=11.5)
    save(figure, "29-diagram-distance-field-gradient.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 30. gain 0.9 over 50 layers: 0.005 (bound exp(-5) = 0.0067); gain 1.1: 117 (bound at least 6).
# Ten sigmoid layers: (1/4)^10 = 1 / 1048576. Fold of 3 and -2. He: 100 inputs x 0.02 x 1/2 = 1.
# ---------------------------------------------------------------------------------------------------------------
def draw_gain():
    for gain, want in [(0.9, 0.005), (1.1, 117)]:
        value = gain ** 50
        assert round(value, 3 if gain < 1 else 0) == want
        assert abs(np.exp(50 * np.log(gain)) - value) < 1e-9 * max(1, value)         # route 2: through the logarithm
    assert 0.9 ** 50 <= np.exp(-50 * (1 - 0.9)) and round(float(np.exp(-5)), 4) == 0.0067
    assert 1.1 ** 50 >= 1 + 50 * 0.1 == 6.0 and round(1.1 ** 50) == 117
    assert (1 / 4) ** 10 == 1 / 1048576 and 4 ** 10 == 1048576
    relu = lambda value: max(value, 0)
    for signal, kept_sq, mirror_sq in [(3, 9, 0), (-2, 0, 4)]:
        assert relu(signal) ** 2 == kept_sq and relu(-signal) ** 2 == mirror_sq
        assert kept_sq + mirror_sq == signal ** 2
    input_count = 100
    variance = 2 / input_count
    assert abs(variance - 0.02) < 1e-15
    assert abs(input_count * variance * 0.5 - 1) < 1e-12 and abs(100 * 0.02 * 1 / 2 - 1) < 1e-12

    figure = plt.figure(figsize=(11.5, 8.0), constrained_layout=True)
    grid = figure.add_gridspec(2, 2, height_ratios=[1.35, 1.0])
    axis = figure.add_subplot(grid[0, :])
    axis.set_xlim(0, 14.2)
    axis.set_ylim(0, 6.2)
    axis.axis("off")
    depths = [0, 10, 20, 30, 40, 50]
    xs = np.linspace(1.5, 9.4, 6)
    rows = [(0.9, 4.7, RED, "gain 0.9: dies"), (1.0, 3.1, BLUE, "gain 1: survives"), (1.1, 1.5, GREEN, "gain 1.1: explodes")]
    for gain, y_, color, name in rows:
        axis.text(0.1, y_ + 0.62, name, color=color, fontsize=10.5, fontweight="bold", va="center")
        for depth, x_ in zip(depths, xs):
            value = gain ** depth
            text = f"{value:.3g}" if value < 100 else f"{value:.0f}"
            box(axis, x_, y_, 0.9, 0.62, text, color, fontsize=10.5)
            if depth == 0:
                axis.text(x_, y_ - 0.55, "signal 1", ha="center", fontsize=8.5, color=GREY)
        for x_a, x_b in zip(xs[:-1], xs[1:]):
            arrow(axis, (x_a + 0.5, y_), (x_b - 0.5, y_), color=color, lw=1.3)
            axis.text((x_a + x_b) / 2, y_ + 0.22, "× gain¹⁰", ha="center", fontsize=8, color=color)
    for depth, x_ in zip(depths, xs):
        axis.text(x_, 5.75, f"after {depth} layers", ha="center", fontsize=9.5)
    axis.text(10.5, 4.7, "proved bound:\n≤ exp(−50 × 0.1) = exp(−5) = 0.0067", fontsize=9.5, va="center", color=RED)
    axis.text(10.5, 1.5, "proved bound:\n≥ 1 + 50 × 0.1 = 6 (and it is 117)", fontsize=9.5, va="center", color=GREEN)
    axis.text(10.5, 3.1, "gain¹ is 1 at every depth", fontsize=9.5, va="center", color=BLUE)
    axis.text(7.0, 0.35, "Ten sigmoid layers in a row: slope at most (1/4)¹⁰ = 1 / 1 048 576.", ha="center", fontsize=10)
    axis.set_title("1. One gain per layer, repeated: the size after layers = gain ^ layers (the numbers shown are exact, not measured)", fontsize=10.5)

    axis = figure.add_subplot(grid[1, 0])
    cases = [(3, "signal 3"), (-2, "signal −2")]
    for i, (signal, name) in enumerate(cases):
        kept, mirror = relu(signal) ** 2, relu(-signal) ** 2
        axis.bar(i * 1.5, kept, color=BLUE, width=0.55, label="square the fold keeps" if i == 0 else None)
        axis.bar(i * 1.5, mirror, bottom=kept, color=ORANGE, width=0.55, label="square the mirror image keeps" if i == 0 else None)
        axis.text(i * 1.5, signal ** 2 + 0.3, f"{kept} + {mirror} = {signal ** 2}", ha="center", fontsize=10)
        axis.text(i * 1.5, -0.3, name, ha="center", va="top", fontsize=10)
        if kept:
            axis.text(i * 1.5, kept / 2, f"keeps {relu(signal)}\nsquare {kept}", ha="center", va="center", fontsize=9, color="white")
        if mirror:
            axis.text(i * 1.5, kept + mirror / 2, f"mirror keeps {relu(-signal)}\nsquare {mirror}", ha="center", va="center", fontsize=8.5)
    axis.set_xlim(-0.6, 2.1)
    axis.set_ylim(0, 11.8)
    axis.set_xticks([])
    axis.set_ylabel("squared size")
    axis.legend(loc="upper right", fontsize=8.5, bbox_to_anchor=(1.0, 0.86))
    axis.set_title("2. The fold keeps, on average,\nhalf of the squared size", fontsize=10.5)

    axis = figure.add_subplot(grid[1, 1])
    axis.set_xlim(0, 10)
    axis.set_ylim(0, 6)
    axis.axis("off")
    box(axis, 1.3, 3.8, 2.0, 1.2, "100 inputs\nadded up", BLUE, fontsize=10)
    box(axis, 4.1, 3.8, 2.0, 1.2, "weight variance\n2 / 100 = 0.02", ORANGE, fontsize=10)
    box(axis, 6.9, 3.8, 2.0, 1.2, "the fold keeps\nhalf: 1/2", GREEN, fontsize=10)
    axis.text(2.7, 3.8, "×", ha="center", va="center", fontsize=16)
    axis.text(5.5, 3.8, "×", ha="center", va="center", fontsize=16)
    axis.text(8.2, 3.8, "=", ha="center", va="center", fontsize=16)
    box(axis, 9.15, 3.8, 1.2, 1.2, "gain 1", PURPLE, fontsize=10.5)
    axis.text(5, 2.2, "100 × 0.02 × 1/2 = 1: the factor two of He initialisation\nkeeps the gain at one, so the signal survives every depth", ha="center", fontsize=10)
    axis.set_title("3. Choosing the weights so that the gain is one", fontsize=10.5)
    figure.suptitle("Schematic of the example: a gain repeated at every layer, the fold, and the weights that give gain one", fontsize=11.5)
    save(figure, "30-diagram-gain-and-fold.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 31. Plate axis (1, 0), light (3, 4). Bare: (3, 0). Bypass: (6, 4), (12, 4), (24, 4); squared length 25 -> 52 = 25 + 3 * 9.
# Crossed: light (0, 5). Amplifier: light (1, 0), axis (0.6, 0.8): shadow (0.36, 0.48), length 0.6, amplified to (0.6, 0.8).
# ---------------------------------------------------------------------------------------------------------------
def draw_bypass():
    axis_vector = np.array([1.0, 0.0])
    light = np.array([3.0, 4.0])
    def bare(vector, direction):
        return (direction @ vector) * direction
    def bypass(vector, direction):
        return vector + bare(vector, direction)
    assert np.allclose(bare(light, axis_vector), [3, 0]) and np.linalg.norm(bare(light, axis_vector)) == 3 and np.linalg.norm(light) == 5
    path = [light]
    for _ in range(3):
        path.append(bypass(path[-1], axis_vector))
    assert np.allclose(path, [(3, 4), (6, 4), (12, 4), (24, 4)])
    squares = [float(v @ v) for v in path]
    assert squares == [25, 52, 160, 592]
    for before, after, vector in zip(path[:-1], path[1:], path[:-1]):
        overlap = axis_vector @ before
        assert abs(after @ after - (before @ before + 3 * overlap ** 2)) < 1e-9      # squared length + 3 × overlap²
    assert 25 + 3 * 3 ** 2 == 52 and 52 + 3 * 6 ** 2 == 160 and 160 + 3 * 12 ** 2 == 592
    crossed = np.array([0.0, 5.0])
    assert np.allclose(bare(crossed, axis_vector), [0, 0]) and np.allclose(bypass(crossed, axis_vector), crossed)
    amp_axis = np.array([0.6, 0.8])
    assert abs(np.linalg.norm(amp_axis) - 1) < 1e-12
    amp_light = np.array([1.0, 0.0])
    overlap = float(amp_axis @ amp_light)
    shadow = overlap * amp_axis
    assert abs(overlap - 0.6) < 1e-12 and np.allclose(shadow, [0.36, 0.48]) and abs(np.linalg.norm(shadow) - 0.6) < 1e-12
    assert abs(np.sqrt(0.36 ** 2 + 0.48 ** 2) - 0.6) < 1e-12                          # route 2: by hand
    amplified = shadow / np.linalg.norm(shadow)
    assert np.allclose(amplified, amp_axis)
    assert abs(0.6 * 0.6 - 0.36) < 1e-12                                              # without it: 0.6, then 0.36 after two plates

    figure = plt.figure(figsize=(11.5, 8.0), constrained_layout=True)
    grid = figure.add_gridspec(2, 2, height_ratios=[1.0, 1.25])
    axis = figure.add_subplot(grid[0, :])
    axis.axhline(0, color="black", lw=1)
    axis.annotate("", xy=(27, 0), xytext=(0, 0), arrowprops=dict(arrowstyle="-", color="black", lw=2.5))
    axis.text(26.5, 0.35, "plate axis (1, 0)", ha="right", fontsize=9.5)
    colors = [BLUE, GREEN, ORANGE, RED]
    for vector, color in zip(path, colors):
        arrow(axis, (0, 0), tuple(vector), color=color, lw=2.2)
        axis.plot(*vector, "o", color=color, ms=6)
    texts = ["light (3, 4)\nsquared length 25", "(6, 4)\n52 = 25 + 3 × 3²", "(12, 4)\n160 = 52 + 3 × 6²", "(24, 4)\n592 = 160 + 3 × 12²"]
    for vector, text, color, dy in zip(path, texts, colors, [0.45, 0.45, 0.45, 0.45]):
        axis.text(vector[0], vector[1] + dy, text, ha="center" if vector[0] > 3 else "right", va="bottom", fontsize=9.5, color=color)
    arrow(axis, (3, 4), (3, 0), color=GREY, lw=1.0, style="-")
    axis.plot([3], [0], "s", color=GREY, ms=7)
    axis.text(3.4, -0.95, "bare plate: shadow (3, 0), length 5 falls to 3", fontsize=9.5, color=GREY, va="top")
    axis.set_xlim(-1, 28)
    axis.set_ylim(-2.5, 8.5)
    axis.set_xlabel("across")
    axis.set_ylabel("up")
    axis.set_title("1. With a bypass the part along the axis doubles at every plate; the light leans toward the axis, and never dims", fontsize=10.5)

    axis = figure.add_subplot(grid[1, 0])
    axis.annotate("", xy=(-1.0, 0), xytext=(1.0, 0), arrowprops=dict(arrowstyle="-", color="black", lw=2.5))
    axis.text(0.95, 0.35, "plate axis (1, 0)", ha="right", fontsize=9.5)
    arrow(axis, (0, 0), (0, 5), color=BLUE, lw=2.4)
    axis.text(0.5, 4.8, "light (0, 5): overlap 0\n(a crossed plate)", fontsize=10, color=BLUE, va="top")
    axis.plot([0], [0], "s", color=RED, ms=11)
    axis.text(0.5, 1.7, "bare plate: (0, 0), dark", fontsize=10, color=RED)
    axis.text(0.5, 0.95, "with a bypass: (0, 5), unchanged", fontsize=10, color=GREEN)
    axis.set_xlim(-1.1, 4.2)
    axis.set_ylim(-0.8, 5.6)
    axis.set_aspect("equal")
    axis.set_xticks([])
    axis.set_yticks([])
    axis.set_title("2. A crossed plate", fontsize=10.5)

    axis = figure.add_subplot(grid[1, 1])
    axis.annotate("", xy=(-0.25, -0.333), xytext=(0.95, 1.267), arrowprops=dict(arrowstyle="-", color="black", lw=2.5))
    axis.text(0.45, 1.5, "plate axis (0.6, 0.8)", fontsize=9.5, ha="left", va="center")
    arrow(axis, (0, 0), (1, 0), color=BLUE, lw=2.4)
    axis.text(1.04, -0.02, "light (1, 0)", color=BLUE, fontsize=10, va="center")
    arrow(axis, (0, 0), tuple(shadow), color=ORANGE, lw=2.4)
    axis.text(0.35, 0.18, "shadow (0.36, 0.48)\nlength 0.6", color=ORANGE, fontsize=9.5, ha="left", va="center")
    axis.plot([1, shadow[0]], [0, shadow[1]], color=GREY, lw=1, ls=":")
    arrow(axis, tuple(shadow), tuple(amp_axis), color=GREEN, lw=2.4, ls="--")
    axis.plot(*amp_axis, "o", color=GREEN, ms=8)
    axis.text(0.52, 0.9, "amplifier: divide by 0.6\n(0.6, 0.8), full length", color=GREEN, fontsize=9.5, ha="right", va="bottom")
    axis.set_xlim(-0.3, 1.45)
    axis.set_ylim(-0.4, 1.4)
    axis.set_aspect("equal")
    axis.set_xticks([])
    axis.set_yticks([])
    axis.set_title("3. A plate and an amplifier turn the light without loss\n(without it: 0.6, then 0.36, after two plates)", fontsize=10.5)
    figure.suptitle("Schematic of the example: the bypass, a crossed plate, and the amplifier", fontsize=11.5)
    save(figure, "31-diagram-bypass-and-amplifier.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 32. Tent layer 2 relu(x) - 4 relu(x - 1/2). Three tents on the grid 0, 1/8, ..., 1: 0 1 0 1 0 1 0 1 0.
# k tent layers: 2k neurons, 2^(k-1) peaks, a one-hidden-layer net needs at least 2^(k-1) units (k = 3: 4; k = 10: 20 against 512).
# Price of a slope: slope at most 2, tolerance 0.1: 40 pieces, 80 units.
# ---------------------------------------------------------------------------------------------------------------
def draw_depth_width():
    def relu(value):
        return np.maximum(value, 0)
    def tent(value):
        return 2 * relu(value) - 4 * relu(value - 0.5)
    def tent_direct(value):
        return np.where(value <= 0.5, 2 * value, 2 - 2 * value)
    probe = np.linspace(0, 1, 1001)
    assert np.allclose(tent(probe), tent_direct(probe))
    eighths = np.arange(9) / 8
    stack = eighths.copy()
    for _ in range(3):
        stack = tent(stack)
    assert np.allclose(stack, [0, 1, 0, 1, 0, 1, 0, 1, 0])
    assert np.allclose(tent(np.array([1 / 8, 2 / 8])), [1 / 4, 1 / 2]) and np.allclose(tent(tent(np.array([1 / 8, 2 / 8]))), [1 / 2, 1])
    for k, neurons, peaks, needed in [(1, 2, 1, 1), (2, 4, 2, 2), (3, 6, 4, 4), (10, 20, 512, 512)]:
        assert 2 * k == neurons and 2 ** (k - 1) == peaks and 2 ** (k - 1) == needed
    assert 2 ** 2 == 4 and 2 ** 9 == 512 and 2 * 10 == 20
    slope_limit, tolerance = 2, 0.1
    pieces = int(round(2 * slope_limit / tolerance))
    assert pieces == 40 and 2 * pieces == 80 and abs(2 * slope_limit / pieces - tolerance) < 1e-12 and abs(4 / 40 - 0.1) < 1e-12

    figure = plt.figure(figsize=(12, 8.2), constrained_layout=True)
    grid = figure.add_gridspec(2, 3, height_ratios=[1, 1.1])
    fine = np.linspace(0, 1, 2001)
    for k in (1, 2, 3):
        axis = figure.add_subplot(grid[0, k - 1])
        values = fine.copy()
        grid_values = eighths.copy()
        for _ in range(k):
            values = tent(values)
            grid_values = tent(grid_values)
        axis.plot(fine, values, color=BLUE, lw=2)
        axis.plot(eighths, grid_values, "o", color=ORANGE, ms=6)
        axis.set_ylim(-0.05, 1.5)
        axis.set_xlim(0, 1)
        axis.set_xticks(eighths)
        axis.set_xticklabels(["0", "1/8", "2/8", "3/8", "4/8", "5/8", "6/8", "7/8", "1"], fontsize=7.5)
        axis.set_yticks([0, 1])
        axis.text(0.5, 1.4, f"{2 ** (k - 1)} peak{'s' if k > 1 else ''} from {2 * k} neurons", ha="center", fontsize=10.5, color=BLUE)
        axis.set_title(f"{k} tent layer{'s' if k > 1 else ''}" + ("" if k < 3 else ": 0, 1, 0, 1, 0, 1, 0, 1, 0 on the grid"), fontsize=10)
    axis = figure.add_subplot(grid[1, :])
    layers = np.arange(1, 11)
    axis.plot(layers, 2 ** (layers - 1), "-o", color=RED, lw=2, label="one hidden layer: at least 2^(layers − 1) units")
    axis.plot(layers, 2 * layers, "-o", color=BLUE, lw=2, label="deep tent stack: 2 × layers neurons")
    axis.set_yscale("log")
    axis.set_xticks(layers)
    axis.set_xlabel("tent layers stacked (the zigzag has 2^(layers − 1) peaks)")
    axis.set_ylabel("neurons (log scale)")
    axis.annotate("3 layers: 6 neurons against 4 units", (3, 6), (3.6, 1.7), fontsize=9.5, arrowprops=dict(arrowstyle="->", color=BLUE))
    axis.annotate("10 layers: 20 neurons against 512 units", (10, 20), (6.0, 90), fontsize=10, arrowprops=dict(arrowstyle="->", color=BLUE))
    axis.set_ylim(0.8, 1000)
    axis.legend(loc="upper left", fontsize=9.5)
    axis.set_title("Wide and shallow pays one unit per turn; deep pays two neurons per doubling", fontsize=10.5)
    figure.text(0.5, -0.01, "The price of a slope, from above: slope at most 2, tolerance 0.1, 4 / piece_count ≤ 0.1, so 40 pieces and 2 × 40 = 80 units.",
                ha="center", fontsize=10)
    figure.suptitle("Schematic of the example: three tents make four peaks from six neurons, and what one hidden layer needs", fontsize=11.5)
    save(figure, "32-diagram-deep-narrow-vs-wide.png")


if __name__ == "__main__":
    FIGURES.mkdir(parents=True, exist_ok=True)
    draw_classification()
    draw_perceptron()
    draw_two_players()
    draw_network_slope()
    draw_distance_field()
    draw_gain()
    draw_bypass()
    draw_depth_width()
