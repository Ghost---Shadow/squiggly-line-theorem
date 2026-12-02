"""Diagrams for chapter 51 (the wave series).

Both are schematics drawn from the numbers of the chapter's example: amplitude_ratio 0.5 and
frequency_ratio 1.2, so growth 0.6, and three waves. Nothing is hand-placed, and every number written
on a picture is computed here and asserted.

    python experiments/connections/draw_fourier_series_diagrams.py
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns

FIGURES = Path(__file__).resolve().parents[2] / "book" / "figures"
palette = sns.color_palette("deep")
BLUE, ORANGE, GREEN, RED, PURPLE, GREY = palette[0], palette[1], palette[2], palette[3], palette[4], palette[7]

amplitude_ratio, frequency_ratio, wave_count = 0.5, 1.2, 3
growth = abs(amplitude_ratio) * abs(frequency_ratio)
amplitude = amplitude_ratio ** np.arange(wave_count)           # 1, 0.5, 0.25
frequency = frequency_ratio ** np.arange(wave_count)           # 1, 1.2, 1.44
contribution = amplitude * frequency                           # amplitude times frequency of each wave
assert np.allclose(contribution, growth ** np.arange(wave_count))      # 1, 0.6, 0.36
total = contribution.sum()
whole_series = 1 / (1 - growth)
tail = whole_series - total                                    # the waves from the fourth on
assert abs(total - 1.96) < 1e-12 and abs(whole_series - 2.5) < 1e-12 and abs(tail - 0.54) < 1e-12


def wave_sum(input, phase):
    return sum(amplitude[i] * np.sin(frequency[i] * input + phase[i]) for i in range(wave_count))


def slope_at_zero(phase):
    step = 1e-6
    return (wave_sum(step, phase) - wave_sum(-step, phase)) / (2 * step)


zero_phase = np.zeros(wave_count)
flipped_phase = np.array([0.0, np.pi, 0.0])                    # the second wave starts falling
assert abs(slope_at_zero(zero_phase) - total) < 1e-6           # all waves climb at 0: the bound is reached
slope_flipped = slope_at_zero(flipped_phase)
assert abs(slope_flipped - 0.76) < 1e-6                        # 1 - 0.6 + 0.36

# ---- Diagram 1: the example by hand: three waves, their sum, and each wave's share of the slope at input 0.
figure, (curves, bars) = plt.subplots(1, 2, figsize=(10.5, 4.3), constrained_layout=True,
                                       gridspec_kw={"width_ratios": [1.25, 1]})
inputs = np.linspace(-2.2, 2.2, 600)
labels = ["wave 0: amplitude 1, frequency 1", "wave 1: amplitude 0.5, frequency 1.2",
          "wave 2: amplitude 0.25, frequency 1.44"]
for i, colour in enumerate([BLUE, ORANGE, GREEN]):
    curves.plot(inputs, amplitude[i] * np.sin(frequency[i] * inputs), color=colour, lw=1.4, label=labels[i])
curves.plot(inputs, wave_sum(inputs, zero_phase), color="black", lw=2.4, label="sum of the three waves")
reach = np.array([-0.9, 0.9])
curves.plot(reach, total * reach, color=RED, ls="--", lw=1.8, label=f"tangent at input 0: slope {total:.2f}")
curves.plot(0, 0, "o", color="black", ms=6)
curves.set_xlabel("input")
curves.set_ylabel("output")
curves.set_title("All phases zero: every wave climbs at input 0", fontsize=10)
curves.legend(fontsize=8, loc="lower right", framealpha=0.95)
curves.set_ylim(-2.4, 2.4)

left = 0.0
colours = [BLUE, ORANGE, GREEN]
for i in range(wave_count):
    bars.barh(0, contribution[i], left=left, color=colours[i], edgecolor="white", height=0.55)
    bars.text(left + contribution[i] / 2, 0, f"wave {i}\n{contribution[i]:.2f}", ha="center", va="center", fontsize=9, color="white")
    left += contribution[i]
bars.barh(0, tail, left=left, color="none", edgecolor=GREY, hatch="///", height=0.55)
bars.text(left + tail / 2, 0, f"later waves\n{tail:.2f}", ha="center", va="center", fontsize=8, color="black",
          bbox=dict(boxstyle="round,pad=0.15", fc="white", ec="none", alpha=0.9))
bars.vlines(total, -0.45, 0.9, color=RED, ls="--", lw=1.6)
bars.vlines(whole_series, -0.45, 0.9, color=GREY, ls=":", lw=1.6)
bars.text(total - 0.04, 0.95, f"three waves\n{total:.2f}", ha="right", va="bottom", fontsize=9, color=RED)
bars.text(whole_series + 0.04, 0.95, f"1 / (1 - growth)\n= {whole_series:.2f}", ha="left", va="bottom", fontsize=9, color="dimgrey")
bars.text(0.05, -0.95,
          f"If the second wave starts falling (phase π), its share is −{contribution[1]:.2f}\n"
          f"and the slope at input 0 is 1 − 0.60 + 0.36 = {slope_flipped:.2f}, below the bound.",
          fontsize=8.5, va="top")
bars.set_xlim(0, 3.3)
bars.set_ylim(-1.7, 1.6)
bars.set_yticks([])
bars.set_xlabel("slope: amplitude × frequency, added up over the waves")
bars.set_title("Each wave's share of the slope limit (growth 0.6)", fontsize=10)
figure.savefig(FIGURES / "fourier-series-by-hand.png", dpi=150)
plt.close(figure)

# ---- Diagram 2: why growth below 1 converges and growth above 1 does not: the shares by wave number.
figure, axes = plt.subplots(1, 2, figsize=(10.5, 4.0), constrained_layout=True)
for axis, case_growth, title in [(axes[0], 0.6, "growth 0.6: the shares shrink, the total stops"),
                                 (axes[1], 1.5, "growth 1.5: the shares grow, the total grows")]:
    count = 10
    wave = np.arange(count)
    share = case_growth ** wave
    running = np.cumsum(share)                                  # bound after wave + 1 waves: 1 + growth + ...
    axis.bar(wave + 1, share, color=BLUE, alpha=0.75, label="share of wave number (growth ^ wave)")
    axis.plot(wave + 1, running, "o-", color=PURPLE, ms=4, label="bound for that many waves (sum of the shares)")
    if case_growth < 1:
        axis.axhline(1 / (1 - case_growth), color=GREEN, ls="--", label=f"1 / (1 - growth) = {1 / (1 - case_growth):.1f}")
        assert np.all(running < 1 / (1 - case_growth))
    else:
        counts = np.arange(1, count + 1)
        axis.plot(counts, case_growth ** counts / (case_growth - 1), color=GREEN, ls="--",
                  label="growth ^ waves / (growth - 1)")
        assert np.all(running <= case_growth ** counts / (case_growth - 1))
    axis.set_xlabel("wave number (1 is the first wave)")
    axis.set_ylabel("slope")
    axis.set_title(title, fontsize=10)
    axis.set_xticks(range(1, count + 1))
    axis.legend(fontsize=8, loc="upper left" if case_growth > 1 else "center right")
figure.savefig(FIGURES / "fourier-series-geometric.png", dpi=150)
plt.close(figure)
print("saved both; three-wave bound", round(total, 4), "whole series", whole_series, "tail", round(tail, 4),
      "; slope at 0 with the second wave flipped", round(slope_flipped, 4))
