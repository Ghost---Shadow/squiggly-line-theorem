"""Explanatory diagrams for chapters 33 to 40 of the book, one each.

Every diagram is a schematic: it is drawn from the numbers of its chapter's text, and the script asserts those
numbers (each worked out twice, by two different routes) so that text and picture cannot disagree. Where a
picture needs a number the chapter does not give (the other positions of a sliding kernel, the scores that give
the chapter's shares, the layers of a squeezed flock), the number is a round illustrative one and the script
says so next to it.

    python experiments/diagrams/draw_ch33_to_40.py

Images go to book/figures/NN-diagram-<what>.png.
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, Arc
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


def box(axis, x, y, width, height, text, face="white", edge=GREY, size=10, colour="black", weight="normal", lw=1.2):
    """A rounded box centred on (x, y) with centred text."""
    axis.add_patch(FancyBboxPatch((x - width / 2, y - height / 2), width, height,
                                  boxstyle="round,pad=0.0,rounding_size=0.12", fc=face, ec=edge, lw=lw))
    axis.text(x, y, text, ha="center", va="center", fontsize=size, color=colour, fontweight=weight)


def arrow(axis, start, end, colour="black", lw=1.4, style="->", rad=0.0, ls="-"):
    axis.annotate("", xy=end, xytext=start,
                  arrowprops=dict(arrowstyle=style, color=colour, lw=lw, ls=ls, connectionstyle=f"arc3,rad={rad}",
                                  shrinkA=0, shrinkB=0))


def clean(value, digits=2):
    """Format a number without trailing zeros and without a minus sign on zero."""
    text = f"{value:.{digits}f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text.replace("-", "−")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 33. Convolution. Kernel 1, -2, 1 (summed sizes 4). Signal 5, 5, 5 against 5.1, 4.9, 5.1: outputs 0 and 0.4.
# The chapter gives one position; the other positions continue the same pattern (illustrative).
# ---------------------------------------------------------------------------------------------------------------
def draw_convolution():
    kernel = np.array([1.0, -2.0, 1.0])
    signal_a = np.array([5.0, 5.0, 5.0, 5.0, 5.0])
    signal_b = np.array([5.1, 4.9, 5.1, 4.9, 5.1])
    max_gap = 0.1
    kernel_size = np.abs(kernel).sum()
    bound = kernel_size * max_gap
    assert kernel_size == 4 and abs(bound - 0.4) < 1e-12                       # the chapter: 1 + 2 + 1 = 4, 4 x 0.1 = 0.4
    assert np.max(np.abs(signal_a - signal_b)) <= max_gap + 1e-12

    def apply(signal, position):                                               # route 1: the chapter's Python
        return sum(kernel[j] * signal[position + j] for j in range(3))

    positions = [0, 1, 2]
    out_a = np.array([apply(signal_a, p) for p in positions])
    out_b = np.array([apply(signal_b, p) for p in positions])
    assert np.allclose(out_a, np.correlate(signal_a, kernel, "valid"))        # route 2: numpy
    assert np.allclose(out_b, np.correlate(signal_b, kernel, "valid"))
    assert abs(out_a[0]) < 1e-12 and abs(out_b[0] - 0.4) < 1e-12              # the chapter: 0 and 0.4
    assert abs(5.1 - 9.8 + 5.1 - 0.4) < 1e-12                                  # the chapter's arithmetic: 5.1 - 9.8 + 5.1
    gaps = np.abs(out_a - out_b)
    assert np.allclose(gaps, bound) and np.all(gaps <= bound + 1e-12)          # the bound is reached at every position

    figure, axis = plt.subplots(figsize=(11, 7.0))
    axis.set_xlim(0, 13.4)
    axis.set_ylim(-1.55, 9.1)
    axis.axis("off")
    colours = [ORANGE, PURPLE, GREEN]
    cell_x = lambda index: 2.3 + 1.15 * index
    for position in positions:
        top = 7.7 - 2.75 * position
        colour = colours[position]
        axis.text(0.1, top - 0.55, "signal A", fontsize=10, va="center", color=GREY)
        axis.text(0.1, top - 1.25, "signal B", fontsize=10, va="center", color=GREY)
        for index in range(5):
            inside = position <= index < position + 3
            for row, signal in ((0.55, signal_a), (1.25, signal_b)):
                box(axis, cell_x(index), top - row, 1.0, 0.55, clean(signal[index], 1), face=colour if inside else "white",
                    edge=colour if inside else GREY, size=10, colour="white" if inside else "black", lw=1.2)
        for j in range(3):
            box(axis, cell_x(position + j), top + 0.2, 1.0, 0.5, clean(kernel[j]), face="white", edge=colour, size=11,
                colour=colour, weight="bold", lw=1.6)
            axis.plot([cell_x(position + j)] * 2, [top - 0.0, top - 0.25], color=colour, lw=1.0, ls=":")
        axis.text(cell_x(position + 1), top + 0.72, f"kernel at position {position}", ha="center", fontsize=9.5, color=colour)
        # the sums, worked out from the same numbers
        sum_a = " + ".join(f"{clean(kernel[j])}×{clean(signal_a[position + j], 1)}" for j in range(3))
        sum_b = " + ".join(f"{clean(kernel[j])}×{clean(signal_b[position + j], 1)}" for j in range(3))
        axis.text(8.35, top - 0.55, f"A: {sum_a} = {clean(out_a[position], 1)}", fontsize=9.5, va="center")
        axis.text(8.35, top - 1.25, f"B: {sum_b} = {clean(out_b[position], 1)}", fontsize=9.5, va="center")
        axis.text(8.35, top - 1.9, f"gap |A − B| = {clean(gaps[position], 1)}", fontsize=9.5, va="center", color=colour, fontweight="bold")
    axis.text(8.35, 7.7 + 0.45, "output at each position (the sum under the kernel)", fontsize=10, fontweight="bold")
    axis.text(6.7, -1.2,
              f"The same three weights are used at every position. Summed sizes 1 + 2 + 1 = {kernel_size:g}, max_gap {max_gap:g},\n"
              f"so the bound is {kernel_size:g} × {max_gap:g} = {bound:g}: reached at every position here. The signal could be any length.",
              ha="center", va="center", fontsize=10.5, bbox=dict(boxstyle="round", fc="white", ec=GREY))
    axis.set_title("A kernel slides along two signals that differ by 0.1 everywhere: its outputs differ by 0.4", fontsize=11.5)
    save(figure, "33-diagram-kernel-sliding.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 34. Capacity and compression. 10 bits give 2 ** 10 = 1024 settings; 11 inputs need 2 ** 11 = 2048.
# 6 birds, 2 colours: the number of places never goes up and never falls below 2 (the layers drawn are illustrative).
# ---------------------------------------------------------------------------------------------------------------
def draw_capacity():
    bit_count = 10
    settings = 2 ** bit_count
    assert settings == 1024 and 2 ** 11 == 2048 and 2 ** 11 == 2 * settings     # the chapter: it has half of what it needs
    assert (1 << 10) == 1024 and (1 << 11) == 2048
    labellings = {inputs: 2 ** inputs for inputs in (9, 10, 11)}
    assert all((labellings[n] <= settings) == (n <= bit_count) for n in labellings)  # 10 is the most inputs it can memorise

    colour_of_bird = ["A", "A", "A", "B", "B", "B"]                           # 6 birds, 2 colours
    layers = [[[0], [1], [2], [3], [4], [5]],
              [[0, 1], [2], [3, 4], [5]],
              [[0, 1, 2], [3, 4], [5]],
              [[0, 1, 2], [3, 4, 5]]]                                           # illustrative: each layer merges places
    counts = [len(layer) for layer in layers]
    assert counts == [6, 4, 3, 2]
    assert all(counts[i] >= counts[i + 1] for i in range(len(counts) - 1))     # never goes up
    assert max(counts) <= 6 and min(counts) >= 2                              # between the number of labels and of birds
    for layer in layers:
        for place in layer:
            assert len({colour_of_bird[bird] for bird in place}) == 1          # two colours never share a place
    for earlier, later in zip(layers, layers[1:]):                            # a merged place stays merged
        for place in earlier:
            assert any(set(place) <= set(bigger) for bigger in later)

    figure, axes = plt.subplots(1, 2, figsize=(11.5, 5.4), gridspec_kw={"width_ratios": [0.85, 1.25]}, constrained_layout=True)
    axis = axes[0]
    names = ["9 inputs\n(512 labellings)", "10 inputs\n(1024 labellings)", "11 inputs\n(2048 labellings)"]
    heights = [labellings[9], labellings[10], labellings[11]]
    bar_colours = [GREEN, GREEN, RED]
    axis.bar(range(3), heights, color=bar_colours, width=0.55)
    axis.axhline(settings, color="black", ls="--", lw=1.5)
    axis.text(-0.45, settings + 60, "settings of 10-bit weights: 2\u00b9\u2070 = 1024", fontsize=9.5, va="bottom")
    for index, height in enumerate(heights):
        inside = height >= settings
        axis.text(index, height - 80 if inside else height + 40, f"2^{int(np.log2(height))} = {height}", ha="center",
                  va="top" if inside else "bottom", fontsize=10, color="white" if inside else "black", fontweight="bold")
    axis.annotate("11 inputs need 2048 settings,\nthe network has half of that", (1.72, 1500), (0.6, 1600), fontsize=9.5, color=RED, ha="center",
                  va="center", arrowprops=dict(arrowstyle="->", color=RED))
    axis.set_xticks(range(3))
    axis.set_xticklabels(names, fontsize=9.5)
    axis.set_ylim(0, 2400)
    axis.set_ylabel("how many (labellings needed, settings available)")
    axis.set_title("Counting bits: one setting gives one labelling,\nso 10 bits memorise at most 10 inputs", fontsize=10.5)

    axis = axes[1]
    axis.set_xlim(-0.6, 4.1)
    axis.set_ylim(-1.2, 6.2)
    axis.axis("off")
    column_x = [0.0, 1.4, 2.8, 4.1 - 0.3]
    place_colours = {"A": ORANGE, "B": BLUE}
    bird_y = [5.5 - 1.0 * bird for bird in range(6)]
    centres = []
    for column, layer in enumerate(layers):
        centres.append({tuple(place): (column_x[column], float(np.mean([bird_y[b] for b in place]))) for place in layer})
    for column, layer in enumerate(layers):
        for place in layer:
            x, y = centres[column][tuple(place)]
            colour = place_colours[colour_of_bird[place[0]]]
            tall = 0.38 + 1.0 * (len(place) - 1)
            axis.add_patch(FancyBboxPatch((x - 0.2, y - tall / 2), 0.4, tall, boxstyle="round,pad=0.0,rounding_size=0.1", fc="white", ec=colour, lw=2))
            for bird in place:
                axis.plot([x], [bird_y[bird]], "o", color=colour, ms=7)
        axis.text(column_x[column], -0.35, f"layer {column}: {counts[column]} places", ha="center", va="center", fontsize=10)
    for column in range(3):
        for place in layers[column]:
            x0, y0 = centres[column][tuple(place)]
            for bigger in layers[column + 1]:
                if set(place) <= set(bigger):
                    x1, y1 = centres[column + 1][tuple(bigger)]
                    arrow(axis, (x0 + 0.22, y0), (x1 - 0.24, y1), colour=GREY, lw=1.2)
    axis.text(2.0, 6.0, "6 birds, 3 orange and 3 blue. A place holds birds of one colour only,\nand a merged place stays merged, so the count never goes up.",
              ha="center", va="center", fontsize=9.5)
    axis.text(1.95, -0.95, "walls: places \u2264 birds (6) above, places \u2265 colours (2) below", ha="center", va="center", fontsize=9.5, color=GREY)
    axis.set_title("Squeezing places: 6, 4, 3, 2 (layers illustrative, the walls the chapter's)", fontsize=10.5)
    figure.suptitle("Two counts: bits of weights, and places for birds", fontsize=11.5)
    save(figure, "34-diagram-counting-bits-and-places.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 35. The landscape. first x second: (2, 3) and (3, 2) both give 6, halfway (2.5, 2.5) gives 6.25;
# the mirror (-2, -3) also gives 6 and halfway is (0, 0): output 0. Three unit arrows at 120 degrees overlap by -0.5.
# ---------------------------------------------------------------------------------------------------------------
def draw_landscape():
    target = 6.0
    fit_one, fit_two, mirror = np.array([2.0, 3.0]), np.array([3.0, 2.0]), np.array([-2.0, -3.0])
    for fit in (fit_one, fit_two, mirror):
        assert fit[0] * fit[1] == target
    half = 0.5 * (fit_one + fit_two)
    output_half = half[0] * half[1]
    hill = 0.5 * 0.5 * ((fit_one[0] - fit_two[0]) * (fit_one[1] - fit_two[1]))   # fraction (1 - fraction) x difference x difference
    assert abs(hill + 0.25) < 1e-12 and abs(output_half - 6.25) < 1e-12           # the chapter: hill -0.25, output 6.25
    assert abs(target - hill - output_half) < 1e-12                                # 6 - (-0.25) = 6.25
    middle = 0.5 * (fit_one + mirror)
    assert np.allclose(middle, 0) and middle[0] * middle[1] == 0                   # the mirror: halfway is (0, 0), output 0
    # route 2: walk along the line and read the output at every blend
    for fraction in np.linspace(0, 1, 11):
        blended = (1 - fraction) * fit_one + fraction * fit_two
        expected = target - fraction * (1 - fraction) * (fit_one[0] - fit_two[0]) * (fit_one[1] - fit_two[1])
        assert abs(blended[0] * blended[1] - expected) < 1e-12

    angles = np.radians([90, 210, 330])
    arrows = np.column_stack([np.cos(angles), np.sin(angles)])
    class_count = 3
    overlaps = {(i, j): float(arrows[i] @ arrows[j]) for i in range(3) for j in range(3) if i != j}
    assert all(abs(value + 0.5) < 1e-12 for value in overlaps.values())            # each overlap is -0.5
    assert np.allclose(arrows.sum(axis=0), 0)                                      # they add up to zero
    assert abs(-1 / (class_count - 1) + 0.5) < 1e-12                                # the limit for three classes is -1/2
    assert abs(np.cos(np.radians(120)) + 0.5) < 1e-12

    figure, axes = plt.subplots(1, 2, figsize=(11.5, 5.6), gridspec_kw={"width_ratios": [1.35, 1]}, constrained_layout=True)
    axis = axes[0]
    first = np.linspace(0.9, 4.6, 200)
    axis.plot(first, target / first, color=GREY, lw=2)
    axis.plot(-first, -target / first, color=GREY, lw=2)
    axis.text(1.9, 1.15, "every pair of weights\nwith first × second = 6\n(every fit)", color=GREY, fontsize=9.5, ha="left", va="top")
    axis.plot([fit_one[0], fit_two[0]], [fit_one[1], fit_two[1]], color=BLUE, lw=2.2)
    axis.plot([fit_one[0], mirror[0]], [fit_one[1], mirror[1]], color=RED, lw=2.2, ls="--")
    for point, label, offset, ha in ((fit_one, "fit (2, 3)", (-0.15, 0.3), "right"), (fit_two, "fit (3, 2)", (0.15, 0.1), "left"),
                                     (mirror, "mirror (−2, −3)", (0.2, -0.45), "left")):
        axis.plot(*point, "o", color="black", ms=8, zorder=5)
        axis.text(point[0] + offset[0], point[1] + offset[1], label, fontsize=10, ha=ha)
    axis.plot(*half, "o", color=BLUE, ms=11, zorder=6, mfc="white", mew=2)
    axis.annotate(f"halfway (2.5, 2.5): output {output_half:g}\noff by 0.25 = 6 − hill, hill = {clean(hill)}", half, (2.9, 4.15), fontsize=9.5, ha="center",
                  color=BLUE, arrowprops=dict(arrowstyle="->", color=BLUE))
    axis.plot(0, 0, "o", color=RED, ms=11, mfc="white", mew=2, zorder=6)
    axis.annotate("halfway to the mirror (0, 0):\noutput 0, whatever the target", (0, 0), (2.7, -2.6), fontsize=9.5, color=RED, ha="center",
                  arrowprops=dict(arrowstyle="->", color=RED))
    axis.axhline(0, color="black", lw=0.6)
    axis.axvline(0, color="black", lw=0.6)
    axis.set_xlim(-5, 5)
    axis.set_ylim(-4.6, 5.0)
    axis.set_xlabel("first weight")
    axis.set_ylabel("second weight")
    axis.set_title("The hill: two weights multiplied. Two fits of the target 6,\nand the straight lines between them leave the fits", fontsize=10.5)

    axis = axes[1]
    axis.set_aspect("equal")
    axis.axis("off")
    axis.set_xlim(-1.7, 1.7)
    axis.set_ylim(-1.55, 1.7)
    colours = [BLUE, ORANGE, GREEN]
    for index in range(3):
        arrow(axis, (0, 0), arrows[index] * 1.0, colour=colours[index], lw=2.6)
        axis.text(*(arrows[index] * 1.2), f"class {index + 1}", ha="center", va="center", color=colours[index], fontsize=10)
    for start, end in ((90, 210), (210, 330), (330, 450)):
        axis.add_patch(Arc((0, 0), 0.7, 0.7, theta1=start + 12, theta2=end - 12, color="black", lw=1))
    for angle in (150, 270, 30):
        axis.text(0.55 * np.cos(np.radians(angle)), 0.55 * np.sin(np.radians(angle)), "120°", ha="center", va="center", fontsize=9.5)
    axis.text(0, -1.42, "each pair overlaps by cos 120° = −0.5, the limit −1 / 2\nthe three arrows add up to zero",
              ha="center", va="center", fontsize=9.5)
    axis.set_title("Three classes: unit arrows as far apart as they get", fontsize=10.5)
    figure.suptitle("Both pictures are schematics of the chapter's by-hand numbers", fontsize=11)
    save(figure, "35-diagram-hill-and-arrows.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 36. Attention. Values 2, 4, 9; shares 0.5, 0.25, 0.25; output 4.25. Equal scores give shares 1/3 and output 5.
# The scores that give the chapter's shares are not in the text: ln 2, 0, 0 do (illustrative).
# ---------------------------------------------------------------------------------------------------------------
def draw_attention():
    values = np.array([2.0, 4.0, 9.0])
    shares = np.array([0.5, 0.25, 0.25])
    scores = np.array([np.log(2.0), 0.0, 0.0])                                   # illustrative: they give the chapter's shares
    softmax = np.exp(scores) / np.exp(scores).sum()
    assert np.allclose(softmax, shares)                                          # route 1: the softmax of the scores
    assert abs(shares.sum() - 1) < 1e-12
    output = float(shares @ values)
    assert abs(output - 4.25) < 1e-12                                            # the chapter: 1 + 1 + 2.25 = 4.25
    assert abs((0.5 * 2) + (0.25 * 4) + (0.25 * 9) - 4.25) < 1e-12               # route 2: by hand
    assert list(shares * values) == [1.0, 1.0, 2.25]
    equal = np.exp(np.zeros(3)) / 3
    assert abs(float(equal @ values) - 5.0) < 1e-12                              # equal scores: the plain average, 5
    assert values.min() <= output <= values.max()                                # in the stretch from 2 to 9

    figure = plt.figure(figsize=(11.5, 7.0))
    grid = figure.add_gridspec(2, 1, height_ratios=[3.1, 1.5], hspace=0.12, left=0.02, right=0.98, top=0.93, bottom=0.12)
    axis = figure.add_subplot(grid[0])
    axis.set_xlim(0, 12.6)
    axis.set_ylim(0.2, 5.2)
    axis.axis("off")
    heads = {0.9: "token", 2.5: "value", 4.6: "score", 7.0: "share", 9.2: "share × value", 11.6: "output"}
    for x, text in heads.items():
        axis.text(x, 4.85, text, ha="center", fontsize=10.5, fontweight="bold")
    rows = [3.8, 2.8, 1.8]
    colours = [BLUE, ORANGE, GREEN]
    for index, y in enumerate(rows):
        box(axis, 0.9, y, 1.1, 0.62, f"token {index + 1}", edge=colours[index], colour=colours[index], size=10)
        box(axis, 2.5, y, 0.9, 0.62, clean(values[index]), edge=colours[index], size=11, weight="bold")
        box(axis, 4.0, y, 1.0, 0.62, clean(scores[index], 2), edge=GREY, size=10.5)
        box(axis, 7.0, y, 1.0, 0.62, clean(shares[index]), edge=colours[index], size=11, weight="bold")
        box(axis, 9.2, y, 1.9, 0.62, f"{clean(shares[index])} × {clean(values[index])} = {clean(shares[index] * values[index])}", edge=colours[index], size=10)
        arrow(axis, (4.55, y), (5.55, y), colour=GREY)
        arrow(axis, (6.3, y), (6.45, y), colour=GREY)
        arrow(axis, (7.55, y), (8.2, y), colour=GREY)
        arrow(axis, (3.0, y), (8.2, y + 0.0), colour="white", lw=0.1)
        arrow(axis, (10.2, y), (10.9, 2.8), colour=GREY)
    # the value feeds the product: a thin arc over the shares
    for index, y in enumerate(rows):
        axis.annotate("", xy=(8.7, y + 0.33), xytext=(2.5, y + 0.33),
                      arrowprops=dict(arrowstyle="->", color=colours[index], lw=0.9, ls=":", connectionstyle="arc3,rad=-0.12"))
    axis.add_patch(FancyBboxPatch((5.45, 1.35), 0.9, 3.0, boxstyle="round,pad=0.0,rounding_size=0.12", fc="#f2f2f2", ec=BROWN, lw=1.6))
    axis.text(5.9, 2.85, "softmax", rotation=90, ha="center", va="center", fontsize=11, color=BROWN, fontweight="bold")
    box(axis, 11.7, 2.8, 1.2, 0.9, f"1 + 1 + 2.25\n= {clean(output)}", edge=RED, colour=RED, size=10.5, weight="bold", lw=2)
    axis.text(7.0, 1.05, "shares are positive and add to 1", ha="center", fontsize=9.5)
    axis.text(4.0, 1.05, "scores chosen to give\nthese shares (illustrative)", ha="center", va="center", fontsize=9.5, color=GREY)
    axis.set_title("One head, one query: scores become shares by a softmax, and the output is the values averaged with those shares", fontsize=11)

    line = figure.add_subplot(grid[1])
    line.set_xlim(0.6, 10.4)
    line.set_ylim(-0.9, 1.1)
    line.axhline(0, color="black", lw=1)
    line.axvspan(values.min(), values.max(), ymin=0.40, ymax=0.62, color=GREY, alpha=0.25)
    for value, colour, name in zip(values, colours, ("token 1", "token 2", "token 3")):
        line.plot([value], [0], "o", color=colour, ms=11, zorder=4)
        line.text(value, 0.55, f"{name}: {clean(value)}", ha="center", color=colour, fontsize=9.5)
    line.plot([output], [0], "D", color=RED, ms=12, zorder=5)
    line.text(output, -0.5, f"output {clean(output)}", ha="center", color=RED, fontsize=10, fontweight="bold")
    line.plot([5], [0], "x", color="black", ms=9, mew=2, zorder=5)
    line.text(5.6, -0.5, "equal scores: the plain average, 5", ha="left", fontsize=9.5)
    line.text(10.3, 0.62, "grey: the stretch from 2 to 9\nthe output never leaves it", ha="right", fontsize=9.5, va="center")
    line.set_yticks([])
    line.spines["left"].set_visible(False)
    line.set_xlabel("value")
    save(figure, "36-diagram-scores-shares-values.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 37. Ensembles: predictions 8 and 14, label 10, shares 0.5: error of the average 1 = average error 10 - spread 9.
# Denoiser: examples 0 and 4, noisy input 1; noise_level 1 gives output about 0.07, noise_level 10 about 1.96.
# ---------------------------------------------------------------------------------------------------------------
def draw_ensemble():
    predictions = np.array([8.0, 14.0])
    shares = np.array([0.5, 0.5])
    label = 10.0
    average = float(shares @ predictions)
    error_of_average = (average - label) ** 2
    average_error = float(shares @ (predictions - label) ** 2)
    spread = float(shares @ (predictions - average) ** 2)
    assert average == 11 and error_of_average == 1 and average_error == 10 and spread == 9     # the chapter's four lines
    assert abs(error_of_average - (average_error - spread)) < 1e-12                            # 10 - 9 = 1
    assert (0.5 * 4 + 0.5 * 16, 0.5 * 9 + 0.5 * 9) == (10, 9)                                  # route 2: written out

    examples = np.array([0.0, 4.0])
    noisy = 1.0

    def denoise(noise_level):
        scores = -(noisy - examples) ** 2 / (2 * noise_level ** 2)
        share = np.exp(scores) / np.exp(scores).sum()
        return scores, share, float(share @ examples)

    scores_1, share_1, out_1 = denoise(1.0)
    scores_10, share_10, out_10 = denoise(10.0)
    assert np.allclose(scores_1, [-0.5, -4.5]) and np.allclose(scores_10, [-0.005, -0.045])
    assert abs(share_1[0] - 1 / (1 + np.exp(-4))) < 1e-12 and abs(share_1[0] - 0.982) < 5e-4 and abs(share_1[1] - 0.018) < 5e-4
    assert abs(out_1 - 0.07) < 0.005                                                           # about 0.07
    assert abs(share_10[0] - 0.51) < 0.005 and abs(share_10[1] - 0.49) < 0.005
    assert abs(out_10 - 1.96) < 0.005                                                          # about 1.96, near the average 2
    assert abs(examples.mean() - 2) < 1e-12

    figure = plt.figure(figsize=(12, 6.4))
    grid = figure.add_gridspec(2, 2, width_ratios=[1.0, 1.0], height_ratios=[1.0, 1.0], hspace=0.45, wspace=0.12,
                               left=0.04, right=0.98, top=0.90, bottom=0.08)
    line = figure.add_subplot(grid[0, 0])
    line.set_xlim(5, 17)
    line.set_ylim(-1.25, 1.55)
    line.axhline(0, color="black", lw=1)
    for value, name in zip(predictions, ("model 1: 8", "model 2: 14")):
        line.plot([value], [0], "o", color=BLUE, ms=11, zorder=4)
        line.text(value, 0.3, name, ha="center", color=BLUE, fontsize=10)
    line.plot([label], [0], "*", color=GREEN, ms=18, zorder=5)
    line.text(label, 0.35, "label 10", ha="center", color=GREEN, fontsize=10, fontweight="bold")
    line.plot([average], [0], "D", color=RED, ms=11, zorder=5)
    line.text(average, -0.35, "average 11\n(shares 0.5, 0.5)", ha="center", va="top", color=RED, fontsize=10)
    for value in predictions:
        line.annotate("", (average, 0.85), (value, 0.85), arrowprops=dict(arrowstyle="<->", color=PURPLE))
    line.text(9.5, 1.03, "spread: 3 and 3", color=PURPLE, ha="center", fontsize=9.5)
    line.text(12.5, 1.03, "(distances from the average)", color=PURPLE, ha="center", fontsize=9)
    line.set_yticks([])
    line.spines["left"].set_visible(False)
    line.set_xlabel("prediction")
    line.set_title("Two models, off by 2 and by 4, on opposite sides", fontsize=10.5)

    bars = figure.add_subplot(grid[1, 0])
    bars.barh([1], [average_error], color=ORANGE, height=0.5)
    bars.barh([0], [error_of_average], color=RED, height=0.5)
    bars.barh([0], [spread], left=[error_of_average], color=PURPLE, height=0.5)
    bars.text(average_error / 2, 1, "average error = 0.5 × 4 + 0.5 × 16 = 10", ha="center", va="center", color="white", fontsize=10, fontweight="bold")
    bars.text(0.5, 0, "1", ha="center", va="center", color="white", fontsize=10, fontweight="bold")
    bars.text(error_of_average + spread / 2, 0, "spread = 9", ha="center", va="center", color="white", fontsize=10, fontweight="bold")
    bars.text(error_of_average / 2, -0.42, "error of\nthe average", ha="center", va="top", color=RED, fontsize=9.5)
    bars.set_xlim(0, 10.2)
    bars.set_ylim(-1.1, 1.5)
    bars.set_yticks([])
    bars.spines["left"].set_visible(False)
    bars.set_xlabel("squared error")
    bars.set_title("10 − 9 = 1: the average loses what the models disagree on", fontsize=10.5)

    denoiser = figure.add_subplot(grid[:, 1])
    denoiser.set_xlim(-1.0, 5.2)
    denoiser.set_ylim(-0.4, 6.0)
    denoiser.axis("off")
    for y, noise, share, out, scores in ((4.6, 1, share_1, out_1, scores_1), (1.7, 10, share_10, out_10, scores_10)):
        denoiser.plot([-0.5, 4.5], [y, y], color="black", lw=1)
        for tick in (0, 1, 2, 3, 4):
            denoiser.plot([tick, tick], [y - 0.06, y + 0.06], color="black", lw=1)
            denoiser.text(tick, y - 0.28, str(tick), ha="center", fontsize=8.5, color=GREY)
        for example, s, sc in zip(examples, share, scores):
            denoiser.plot([example], [y], "s", color=BLUE, ms=12, zorder=4)
            denoiser.text(example, y + 0.5, f"example {int(example)}\nscore {clean(sc, 3)}\nshare {s:.3f}", ha="center", fontsize=9, color=BLUE, va="bottom")
        denoiser.plot([noisy], [y], "o", color=ORANGE, ms=10, zorder=5, mfc="white", mew=2)
        denoiser.text(noisy + 0.05, y - 0.68, "noisy input 1", color=ORANGE, fontsize=9.5, ha="center")
        denoiser.plot([out], [y], "D", color=RED, ms=11, zorder=6)
        denoiser.text(out + 0.2 if out < 1 else out + 0.05, y + (-1.12 if out < 1 else -0.68), f"output {out:.2f}", color=RED, fontsize=10, fontweight="bold",
                      ha="left" if out < 1 else "center")
        denoiser.text(-0.9, y + 0.95, f"noise_level {noise}", fontsize=10.5, fontweight="bold", va="bottom")
    denoiser.text(2.0, 0.35, "noise_level 10: shares near 0.5 and 0.5, output near\nthe plain average of the examples, 2", ha="center", fontsize=9.5)
    denoiser.text(2.0, 3.05, "noise_level 1: nearly the nearest example", ha="center", fontsize=9.5)
    denoiser.set_title("The ideal denoiser: an attention head over the training examples", fontsize=10.5)
    figure.suptitle("Averages by hand: an ensemble of two models, and the denoiser (schematic of the chapter's numbers)", fontsize=11.5)
    save(figure, "37-diagram-ensemble-and-denoiser.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 38. Mixing. Three nodes, weight_floor 0.2, rows like 0.5, 0.3, 0.2: spread at most 0.4 x range per layer
# (10 -> 4 -> 1.6 -> 0.64). Noising: noise_rate 0.1, ten steps keep 0.9 ** 10 = about 0.35 of the signal.
# The node values 0, 5, 10 and the rows other than (0.5, 0.3, 0.2) are illustrative.
# ---------------------------------------------------------------------------------------------------------------
def draw_mixing():
    weight_floor = 0.2
    node_count = 3
    weights = np.array([[0.5, 0.3, 0.2], [0.2, 0.5, 0.3], [0.3, 0.2, 0.5]])
    assert np.allclose(weights.sum(axis=1), 1) and weights.min() >= weight_floor - 1e-12
    factor = 1 - node_count * weight_floor
    assert abs(factor - 0.4) < 1e-12                                              # the chapter: 1 - 3 x 0.2 = 0.4
    value_range = 10.0
    bounds = [value_range * factor ** layer for layer in range(4)]
    assert np.allclose(bounds, [10, 4, 1.6, 0.64])                                # 10, 4, 1.6, 0.64
    assert abs(0.4 ** 3 - 0.064) < 1e-12 and abs(0.4 ** 3 * 10 - 0.64) < 1e-12
    nodes = [np.array([0.0, 5.0, 10.0])]                                          # illustrative values, range 10
    for _ in range(3):
        nodes.append(weights @ nodes[-1])
    spreads = [float(v.max() - v.min()) for v in nodes]
    assert all(spread <= bound + 1e-12 for spread, bound in zip(spreads, bounds))  # the theorem, checked on this example
    assert all(v.min() >= -1e-12 and v.max() <= 10 + 1e-12 for v in nodes)

    rate = 0.1
    split = (1.0, 0.0)
    signal, noise = [1.0], [0.0]
    for _ in range(10):                                                           # route 1: the schedule step by step
        split = ((1 - rate) * split[0], (1 - rate) * split[1] + rate)
        signal.append(split[0])
        noise.append(split[1])
    assert abs(signal[10] - 0.9 ** 10) < 1e-12                                    # route 2: the product
    assert abs(signal[10] - 0.35) < 0.005 and abs(noise[10] - 0.65) < 0.005       # about 0.35 and 0.65
    assert all(abs(s + n - 1) < 1e-12 for s, n in zip(signal, noise))

    figure, axes = plt.subplots(1, 3, figsize=(13, 5.0), gridspec_kw={"width_ratios": [0.8, 1.15, 1.1]}, constrained_layout=True)
    axis = axes[0]
    axis.imshow(weights, cmap="Blues", vmin=0, vmax=0.8)
    for i in range(3):
        for j in range(3):
            axis.text(j, i, clean(weights[i, j]), ha="center", va="center", fontsize=12, fontweight="bold",
                      color="white" if weights[i, j] > 0.4 else "black")
    axis.set_xticks(range(3))
    axis.set_xticklabels([f"from node {j + 1}" for j in range(3)], fontsize=9)
    axis.set_yticks(range(3))
    axis.set_yticklabels([f"node {i + 1}" for i in range(3)], fontsize=9)
    axis.set_title("One layer: every node takes a\nweighted sum. Rows add to 1,\nevery weight at least 0.2", fontsize=10)
    axis.spines[:].set_visible(False)
    axis.tick_params(length=0)
    axis.set_xlabel("first row 0.5, 0.3, 0.2 is the chapter's;\nthe others are illustrative", fontsize=9)

    axis = axes[1]
    colours = [BLUE, ORANGE, GREEN]
    for layer in range(4):
        middle = 0.5 * (nodes[layer].max() + nodes[layer].min())
        axis.bar([layer], [bounds[layer]], bottom=[middle - bounds[layer] / 2], color=GREY, alpha=0.3, width=0.55)
        axis.text(layer, middle + bounds[layer] / 2 + 0.3 if layer else 10.8, f"{bounds[layer]:g}", ha="center", fontsize=9.5, fontweight="bold")
    for node in range(3):
        axis.plot(range(4), [nodes[layer][node] for layer in range(4)], "o-", color=colours[node], lw=1.6, ms=7, label=f"node {node + 1}")
    axis.set_xticks(range(4))
    axis.set_xticklabels(["start", "1 layer", "2 layers", "3 layers"])
    axis.set_ylim(-0.7, 11.6)
    axis.set_ylabel("node value")
    axis.legend(loc="center right", fontsize=9)
    axis.set_title("Grey: the most two nodes may differ,\n10 × 0.4 per layer = 10, 4, 1.6, 0.64", fontsize=10)

    axis = axes[2]
    steps = np.arange(11)
    axis.stackplot(steps, signal, noise, colors=[BLUE, ORANGE], alpha=0.85, labels=["share of the signal", "share of the noise"])
    axis.text(5, 0.28, "signal  0.9 per step", color="white", ha="center", fontsize=10, fontweight="bold")
    axis.text(5, 0.86, "noise", color="black", ha="center", fontsize=10)
    axis.plot([10], [signal[10]], "o", color="black", ms=7)
    axis.annotate(f"after 10 steps: signal 0.9¹⁰ = {signal[10]:.2f},\nnoise {noise[10]:.2f}", (10, signal[10]), (4.1, 0.58), fontsize=9.5,
                  arrowprops=dict(arrowstyle="->"), bbox=dict(boxstyle="round", fc="white", ec=GREY))
    axis.set_xlim(0, 10)
    axis.set_ylim(0, 1)
    axis.set_xlabel("noising steps (noise_rate 0.1)")
    axis.set_ylabel("share of the variance")
    axis.set_title("Noising: keep 0.9 of the signal,\nadd 0.1 of fresh noise", fontsize=10)
    figure.suptitle("Mixing, two ways (schematic drawn from the chapter's numbers)", fontsize=11.5)
    save(figure, "38-diagram-mixing-graph-and-noise.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 39. Temperature. Scores 3, 1, 0: shares 0.844, 0.114, 0.042 at temperature 1; 0.980, 0.018, 0.002 at 0.5.
# Straight-through: soft = 2 x input, hard value 1 at 0.3; through(0.3) = 1, slope 2 (the jump at 0 is illustrative).
# ---------------------------------------------------------------------------------------------------------------
def draw_temperature():
    scores = np.array([3.0, 1.0, 0.0])

    def softmax(temperature):
        exps = np.exp(scores / temperature)
        return exps / exps.sum()

    one, half = softmax(1.0), softmax(0.5)
    assert np.allclose(np.exp(scores), [20.09, 2.72, 1.0], atol=0.01) and abs(np.exp(scores).sum() - 23.81) < 0.01
    assert np.allclose(one, [0.844, 0.114, 0.042], atol=5e-4)
    assert np.allclose(half, [0.980, 0.018, 0.002], atol=5e-4)
    assert abs(np.exp([6, 2, 0]).sum() - 411.8) < 0.1
    average_one, average_half = float(one @ scores), float(half @ scores)
    assert abs(average_one - 2.65) < 0.005 and abs(average_half - 2.96) < 0.005 and average_half > average_one
    miss_one, miss_half = 1 - one[0], 1 - half[0]
    assert abs(miss_one - 0.156) < 5e-4 and abs(miss_half - 0.020) < 5e-4
    gap, others = 2.0, 2
    bound_one, bound_half = others * np.exp(-gap / 1.0), others * np.exp(-gap / 0.5)
    assert abs(bound_one - 0.27) < 0.005 and abs(bound_half - 0.037) < 0.001       # the chapter: 0.27 and 0.037
    assert miss_one <= bound_one and miss_half <= bound_half

    figure, axes = plt.subplots(1, 2, figsize=(12, 5.2), gridspec_kw={"width_ratios": [1.35, 1]}, constrained_layout=True)
    axis = axes[0]
    rows = [(2, "temperature 1\nscores 3, 1, 0", one, average_one, miss_one, bound_one),
            (1, "temperature 0.5\nscores 6, 2, 0", half, average_half, miss_half, bound_half),
            (0, "temperature → 0\nthe hard choice", np.array([1.0, 0.0, 0.0]), 3.0, 0.0, 0.0)]
    colours = [BLUE, ORANGE, GREEN]
    names = ["top score 3", "score 1", "score 0"]
    for y, label, share, average, miss, bound in rows:
        left = 0.0
        for index in range(3):
            if share[index] > 0:
                axis.barh([y], [share[index]], left=[left], color=colours[index], height=0.52, label=names[index] if y == 2 else None)
                if share[index] > 0.07:
                    axis.text(left + share[index] / 2, y, f"{share[index]:.3f}" if y < 2 or index == 0 else f"{share[index]:.3f}", ha="center", va="center",
                              color="white", fontsize=10, fontweight="bold")
            left += share[index]
        if y == 0:
            axis.text(0.5, y - 0.46, "share 1, 0, 0", ha="center", fontsize=9.5, color="black")
        else:
            small = [f"{share[1]:.3f}", f"{share[2]:.3f}"]
            axis.text(1.012, y + 0.02, f"others {small[0]}, {small[1]}", fontsize=9.5, va="bottom", color="black")
        axis.text(1.012, y - 0.1, f"average score {average:.2f}", fontsize=9.5, va="top")
        if y > 0:
            axis.text(1.012, y - 0.33, f"top misses {miss:.3f} ≤ {bound:.3f}", fontsize=9.5, va="top", color=RED)
        else:
            axis.text(1.012, y - 0.33, "top misses 0", fontsize=9.5, va="top", color=RED)
    axis.set_yticks([2, 1, 0])
    axis.set_yticklabels([r[1] for r in rows], fontsize=9.5)
    axis.set_xlim(0, 1)
    axis.set_ylim(-0.75, 2.5)
    axis.set_xticks([0, 0.25, 0.5, 0.75, 1])
    axis.set_xlabel("share of the softmax")
    axis.set_xticks([0, 0.25, 0.5, 0.75, 1])
    axis.spines["right"].set_visible(False)
    axis.legend(loc="upper center", ncol=3, fontsize=9, bbox_to_anchor=(0.5, 1.0), frameon=False)
    axis.set_title("Cooling the dial: the top score takes the share; bound = 2 × exp(−2 / temperature)", fontsize=10.5, pad=24)
    axis.margins(x=0)

    axis = axes[1]
    soft = lambda x: 2 * x                                                        # the gentle stand-in, slope 2
    hard = lambda x: np.where(x >= 0, 1.0, 0.0)                                   # a hard step (jump at 0: illustrative)
    point = 0.3
    through = lambda x: hard(np.array(point)) - soft(point) + soft(x)
    assert abs(float(hard(np.array(point))) - 1) < 1e-12 and abs(soft(point) - 0.6) < 1e-12
    assert abs(float(through(point)) - 1.0) < 1e-12                               # the chapter: 1 - 0.6 + 0.6 = 1
    assert abs(float(through(point + 1e-6) - through(point - 1e-6)) / 2e-6 - 2) < 1e-6   # slope 2
    xs = np.linspace(-0.5, 0.9, 400)
    axis.plot(xs, hard(xs), color=GREY, lw=2.2, label="hard step: slope 0 except at its jump")
    axis.plot(xs, soft(xs), color=ORANGE, lw=1.6, ls="--", label="stand-in 2 × input: slope 2")
    axis.plot(xs, through(xs), color=BLUE, lw=2.4, label="through = hard(0.3) − soft(0.3) + soft(input)")
    axis.plot([point], [1], "o", color=BLUE, ms=10, zorder=5)
    axis.plot([point], [0.6], "o", color=ORANGE, ms=8, zorder=5)
    axis.annotate("at 0.3: 1 − 0.6 + 0.6 = 1\nthe value of the hard step,\nthe slope of the stand-in", (point, 1), (-0.45, 1.75), fontsize=9.5,
                  arrowprops=dict(arrowstyle="->", color=BLUE), color=BLUE)
    axis.set_ylim(-0.35, 2.35)
    axis.set_xlim(-0.5, 0.9)
    axis.set_xlabel("input")
    axis.set_ylabel("output")
    axis.legend(loc="lower right", fontsize=8.5)
    axis.set_title("Straight-through: the value of the hard step,\nthe slope of the stand-in (jump at 0 illustrative)", fontsize=10.5)
    figure.suptitle("Schematic drawn from the chapter's numbers", fontsize=11, y=1.03)
    save(figure, "39-diagram-cooling-to-a-hard-choice.png")


# ---------------------------------------------------------------------------------------------------------------
# Chapter 40. Neighbours. Truth 2x, training inputs 1, 4, 6, query 3: copy model(4) = 8, truth 6, error 2 = 2 x 1.
# k-means: points 0, 2, 7, 9, centres 0 and 10: cost 134, then 14, then 4.
# ---------------------------------------------------------------------------------------------------------------
def draw_neighbours():
    model = lambda x: 2 * x
    slope = 2.0
    training = np.array([1.0, 4.0, 6.0])
    query = 3.0
    distances = np.abs(training - query)
    nearest = int(np.argmin(distances))
    assert training[nearest] == 4 and distances[nearest] == 1                     # nearest is 4, at distance 1
    copy = model(training[nearest])
    error = abs(model(query) - copy)
    assert copy == 8 and model(query) == 6 and error == 2                         # the chapter: 8 versus 6, error 2
    assert error <= slope * distances[nearest] and error == slope * 1             # bound 2 x 1 = 2, met exactly
    assert all(error <= slope * d for d in distances)                             # and every other distance gives a larger bound

    points = np.array([0.0, 2.0, 7.0, 9.0])

    def cost(assignment, centres):
        return float(sum((points[i] - centres[assignment[i]]) ** 2 for i in range(4)))

    centres_start = np.array([0.0, 10.0])
    wrong = [0, 0, 0, 0]                                                           # 7 and 9 given the centre 0
    cost_wrong = cost([0, 0, 0, 0], centres_start)
    nearest_assignment = [int(np.argmin(np.abs(centres_start - p))) for p in points]
    assert nearest_assignment == [0, 0, 1, 1]
    cost_assigned = cost(nearest_assignment, centres_start)
    centres_moved = np.array([points[[0, 1]].mean(), points[[2, 3]].mean()])
    assert np.allclose(centres_moved, [1, 8])
    cost_moved = cost(nearest_assignment, centres_moved)
    assert (cost_wrong, cost_assigned, cost_moved) == (134, 14, 4)                 # the chapter: 134, 14, 4
    assert (0 + 4 + 49 + 81, 0 + 4 + 9 + 1, 1 + 1 + 1 + 1) == (134, 14, 4)         # route 2: written out
    assert cost_wrong >= cost_assigned >= cost_moved

    figure = plt.figure(figsize=(12, 7.2))
    grid = figure.add_gridspec(4, 1, height_ratios=[2.4, 1.0, 1.0, 1.0], hspace=0.85, left=0.06, right=0.97, top=0.91, bottom=0.07)
    top = figure.add_subplot(grid[0])
    xs = np.linspace(0, 7.4, 100)
    top.plot(xs, model(xs), color=GREY, lw=2, label="the truth, model(x) = 2x, slope 2")
    for index, value in enumerate(training):
        top.plot([value], [model(value)], "s", color=BLUE, ms=10, zorder=4, label="training inputs 1, 4, 6" if index == 0 else None)
        top.plot([value, value], [0, model(value)], color=BLUE, lw=0.8, ls=":")
    top.plot([query, query], [0, model(query)], color=ORANGE, lw=1, ls=":")
    top.plot([query], [model(query)], "o", color=ORANGE, ms=11, zorder=5, label="truth at the query 3: 6")
    top.plot([query], [copy], "o", color=RED, ms=11, zorder=5, mfc="white", mew=2, label="copied label model(4) = 8")
    top.annotate("", (4, 0.35), (3, 0.35), arrowprops=dict(arrowstyle="<->", color=GREEN, lw=1.6))
    top.text(3.5, 0.55, "distance 1", ha="center", color=GREEN, fontsize=9.5)
    top.annotate("", (3.0, model(query)), (3.0, copy), arrowprops=dict(arrowstyle="<->", color=RED, lw=1.8))
    top.text(2.85, 7.0, "copy error 2\n= slope 2 × distance 1", color=RED, fontsize=10, ha="right", va="center")
    top.plot([3, 4], [8, 8], color=RED, lw=1, ls="--")
    top.text(5.5, 3.2, "the other inputs are farther:\n1 is at distance 2, 6 at distance 3,\nso their bounds are 4 and 6", fontsize=9.5, ha="center", va="center")
    top.set_xlim(0, 7.4)
    top.set_ylim(0, 13.2)
    top.set_xlabel("input")
    top.set_ylabel("label")
    top.legend(loc="upper left", fontsize=9)
    top.set_title("Nearest neighbours: the query 3 copies the label of the training input 4; a line meets the bound exactly", fontsize=10.5)

    stages = [("1. 7 and 9 wrongly given the centre 0", [0, 0, 0, 0], centres_start, cost_wrong, "0 + 4 + 49 + 81 = 134"),
              ("2. each point moves to its nearest centre", nearest_assignment, centres_start, cost_assigned, "0 + 4 + 9 + 1 = 14"),
              ("3. each centre moves to the mean of its points", nearest_assignment, centres_moved, cost_moved, "1 + 1 + 1 + 1 = 4")]
    group_colours = [BLUE, ORANGE]
    for index, (title, assignment, centres, total, text) in enumerate(stages):
        axis = figure.add_subplot(grid[index + 1])
        axis.axhline(0, color="black", lw=0.8)
        for point, owner in zip(points, assignment):
            axis.plot([point], [0], "o", color=group_colours[owner], ms=11, zorder=4)
            axis.plot([point, centres[owner]], [0, 0], color=group_colours[owner], lw=1.2, alpha=0.6, zorder=2)
        for owner, centre in enumerate(centres):
            axis.plot([centre], [0], "X", color=group_colours[owner], ms=14, mec="black", zorder=5)
        axis.set_xlim(-1, 11)
        axis.set_ylim(-0.6, 0.6)
        axis.set_yticks([])
        axis.spines["left"].set_visible(False)
        axis.set_xticks([0, 2, 7, 9] + ([10] if index < 2 else []))
        axis.text(-0.9, 0.42, title, fontsize=10, va="center")
        axis.text(10.9, 0.42, f"cost {text}", fontsize=10, va="center", ha="right", fontweight="bold")
        if index == 0:
            axis.text(5.0, -0.42, "k-means: round dots are the points 0, 2, 7, 9; crosses are the centres (0 and 10); colour = which centre", fontsize=8.5, ha="center", va="center", color=GREY)
    figure.suptitle("Neighbours by hand: the nearest label, and a k-means cost that goes 134, 14, 4 (schematic of the chapter's numbers)", fontsize=11.5)
    save(figure, "40-diagram-nearest-and-kmeans.png")


if __name__ == "__main__":
    FIGURES.mkdir(parents=True, exist_ok=True)
    draw_convolution()
    draw_capacity()
    draw_landscape()
    draw_attention()
    draw_ensemble()
    draw_mixing()
    draw_temperature()
    draw_neighbours()
