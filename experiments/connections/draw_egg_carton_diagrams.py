"""Diagrams for chapter 50 (the egg carton).

Both are drawn from the numbers of the chapter's text and from a seeded draw; nothing is hand-placed.

    python experiments/connections/draw_egg_carton_diagrams.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns

FIGURES = Path(__file__).resolve().parents[2] / "book" / "figures"
palette = sns.color_palette("deep")
TWO_PI = 2 * np.pi

# ---- Diagram 1: the example by hand. One term, amplitude 2, frequency_x 2, frequency_y 1, both phases 0.
amplitude, frequency_x, frequency_y = 2.0, 2.0, 1.0
start = np.array([0.0, 0.0])
label = 2.0
up_stop = np.array([0.0, np.pi / 2])                 # the wave up is at its top (sin(y) = 1)
across_stop = np.array([np.pi / 4, np.pi / 2])        # the wave across is at its top (sin(2x) = 1)
output_there = amplitude * np.sin(frequency_x * across_stop[0]) * np.sin(frequency_y * across_stop[1])
assert abs(output_there - label) < 1e-12              # the hit: output 2
move = max(abs(across_stop[0] - start[0]), abs(across_stop[1] - start[1]))   # the larger coordinate distance
bound = np.pi / frequency_y                           # the one-term reach bound: max(pi / 2, pi / 1)
assert move <= bound

x_axis = np.linspace(-3.4, 3.4, 600)
y_axis = np.linspace(-3.4, 3.4, 600)
surface = amplitude * np.outer(np.sin(frequency_x * x_axis), np.sin(frequency_y * y_axis))
figure, axis = plt.subplots(figsize=(6.2, 5.4), constrained_layout=True)
image = axis.imshow(surface.T, origin="lower", extent=[x_axis[0], x_axis[-1], y_axis[0], y_axis[-1]],
                    cmap="RdBu_r", vmin=-2, vmax=2)
figure.colorbar(image, ax=axis, shrink=0.8, label="output z")
axis.add_patch(plt.Rectangle((-bound, -bound), 2 * bound, 2 * bound, fill=False, ls="--", ec=palette[2], lw=1.6))
axis.annotate("", xy=up_stop, xytext=start, arrowprops=dict(arrowstyle="->", color="black", lw=2))
axis.annotate("", xy=across_stop, xytext=up_stop, arrowprops=dict(arrowstyle="->", color="black", lw=2))
axis.plot(*start, "o", color="black", ms=8)
axis.plot(*across_stop, "*", color="gold", mec="black", ms=16)
axis.text(0.08, -0.62, "input (0, 0)", fontsize=9)
axis.text(0.08, 0.7, f"up: {np.pi / 2:.3f}", fontsize=9)
axis.text(0.15, 1.85, f"across: {np.pi / 4:.3f}\noutput {output_there:.0f}", fontsize=9)
axis.text(-bound + 0.1, -bound - 0.25, f"dashed box: reach bound π / 1 = {bound:.2f} (larger coordinate distance)", fontsize=8, color=palette[2], va="top")
axis.set_xlabel("input x")
axis.set_ylabel("input y")
axis.set_title(f"One term, amplitude 2, frequencies 2 and 1:\nthe move is {move:.3f}, within {bound:.2f}", fontsize=10)
axis.set_ylim(-3.9, 3.4)
figure.savefig(FIGURES / "egg-carton-by-hand.png", dpi=150)
plt.close(figure)

# ---- Diagram 2: the walk of the dominant-term proof, on a seeded draw with amplitudes 2.0, 0.4, 0.5.
rng = np.random.default_rng(11)
amplitudes = np.array([2.0, 0.4, 0.5])
fx = np.array([2.0, 1.0, 3.0]); fy = np.array([1.0, 2.0, 2.0])
px = rng.uniform(0, TWO_PI, 3); py = rng.uniform(0, TWO_PI, 3)


def surface_at(x, y):
    return sum(amplitudes[t] * np.sin(fx[t] * x + px[t]) * np.sin(fy[t] * y + py[t]) for t in range(3))


edge = amplitudes[0] - amplitudes[1:].sum()
label_walked = 0.35
input_point = np.array([1.3, 2.0])
# Points of the proof, from the closed form of the main term's waves: x where sin(fx x + px) = 1 within pi / fx,
# y_top and y_bottom where sin(fy y + py) = +1 and -1 within pi / fy of the input.
def nearest_where(frequency, phase, start, value):
    angle = (np.arcsin(value) - phase)
    candidates = (angle + np.pi * np.arange(-40, 41) * (2 if value == 1 else 1)) / frequency
    if value == -1:
        candidates = (-np.pi / 2 - phase + TWO_PI * np.arange(-40, 41)) / frequency
    else:
        candidates = (np.pi / 2 - phase + TWO_PI * np.arange(-40, 41)) / frequency
    return candidates[np.argmin(abs(candidates - start))]


across = nearest_where(fx[0], px[0], input_point[0], 1)
y_top = nearest_where(fy[0], py[0], input_point[1], 1)
y_bottom = nearest_where(fy[0], py[0], input_point[1], -1)
assert abs(across - input_point[0]) <= np.pi / fx[0] + 1e-9
assert abs(y_top - input_point[1]) <= np.pi / fy[0] + 1e-9 and abs(y_bottom - input_point[1]) <= np.pi / fy[0] + 1e-9
fraction = np.linspace(0, 1, 400)
height = (1 - fraction) * y_top + fraction * y_bottom
walk = surface_at(across, height)
assert walk[0] >= edge - 1e-9 and walk[-1] <= -edge + 1e-9      # the proof: above the band edge at the top, below at the bottom
crossing = fraction[np.argmin(abs(walk - label_walked))]

figure, axes = plt.subplots(1, 2, figsize=(10.5, 4.2), constrained_layout=True)
grid_x = np.linspace(input_point[0] - 3.3, input_point[0] + 3.3, 400)
grid_y = np.linspace(input_point[1] - 3.3, input_point[1] + 3.3, 400)
image = axes[0].imshow(surface_at(grid_x[:, None], grid_y[None, :]).T, origin="lower", cmap="RdBu_r", vmin=-3, vmax=3,
                       extent=[grid_x[0], grid_x[-1], grid_y[0], grid_y[-1]])
axes[0].plot([across, across], [y_top, y_bottom], color="black", lw=2.5)
axes[0].plot(*input_point, "o", color="black", ms=8)
axes[0].plot([across], [y_top], "^", color=palette[2], ms=11, label="main term at its top")
axes[0].plot([across], [y_bottom], "v", color=palette[3], ms=11, label="main term at its bottom")
reach = max(np.pi / fx[0], np.pi / fy[0])
axes[0].add_patch(plt.Rectangle(input_point - reach, 2 * reach, 2 * reach, fill=False, ls="--", ec="black", lw=1.2))
axes[0].set_title("Plane: the segment (black) lies inside the\nhalf-wave box (dashed)", fontsize=10)
axes[0].set_xlabel("input x"); axes[0].set_ylabel("input y")
axes[0].legend(loc="upper right", fontsize=8, framealpha=0.95)
figure.colorbar(image, ax=axes[0], shrink=0.8, label="output z")

axes[1].plot(fraction, walk, color=palette[0], lw=2, label="surface along the segment")
axes[1].axhline(edge, color=palette[2], ls="--", label=f"band edge ±{edge:.1f}")
axes[1].axhline(-edge, color=palette[2], ls="--")
axes[1].axhline(label_walked, color=palette[1], ls=":", label=f"label {label_walked}")
axes[1].plot(crossing, label_walked, "o", color=palette[1], ms=9)
axes[1].set_xlabel("fraction of the way from the top end to the bottom end")
axes[1].set_ylabel("output z")
axes[1].set_title("Walk: above the edge at one end, below at the other,\nso it crosses every label in between", fontsize=10)
axes[1].legend(fontsize=8)
figure.savefig(FIGURES / "egg-carton-segment.png", dpi=150)
print("saved both; the by-hand move", round(move, 3), "bound", round(bound, 3), "; walk ends", round(walk[0], 3), round(walk[-1], 3), "edge", edge)
