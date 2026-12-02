"""Diagrams for chapter 52 (heat).

Both are schematics drawn from the numbers of the chapter's examples. Heat for a time is the average of
the curve against a bell curve of variance 2 * time. Nothing is hand-placed: every curve is computed here
(by closed form and, as a check, by quadrature or by sampling), and every number written on a picture is
computed here and asserted.

    python experiments/connections/draw_heat_equation_diagrams.py

Diagram 1 (heat-by-hand.png): three curves heated for time 0.5 and time 2, with the bell curve of variance
2 * time under each: a wave sin(input), a step (bounded by 1), a cone |input| (slope limit 1).
Diagram 2 (heat-noise-is-heat.png): noise of spread 1 on the input of sin(input) is heat for time 0.5, and
a charge for the variance of the noisy output.
"""
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns

FIGURES = Path(__file__).resolve().parents[2] / "book" / "figures"
palette = sns.color_palette("deep")
BLUE, ORANGE, GREEN, RED, PURPLE, BROWN, GREY = (palette[0], palette[1], palette[2], palette[3],
                                                 palette[4], palette[5], palette[7])
TIMES = [0.5, 2.0]
TIME_COLOURS = [PURPLE, BROWN]
BOUND = 1.0          # the step is bounded by 1
SLOPE_LIMIT = 1.0    # the cone has slope limit 1


def kernel(shift, time):
    """The bell curve of mean 0 and variance 2 * time."""
    return np.exp(-shift ** 2 / (4 * time)) / math.sqrt(4 * math.pi * time)


def heat_by_quadrature(curve, inputs, time):
    """Average of curve(input + shift) against the bell of variance 2 * time, by a Riemann sum."""
    spread = math.sqrt(2 * time)
    shifts = np.linspace(-9 * spread, 9 * spread, 20001)
    weights = kernel(shifts, time)
    weights = weights / weights.sum()
    return np.array([np.sum(weights * curve(x + shifts)) for x in inputs])


def step(inputs):
    return BOUND * np.sign(inputs)


def cone(inputs):
    return SLOPE_LIMIT * np.abs(inputs)


def wave(inputs):
    return np.sin(inputs)


def erf_array(values):
    return np.array([math.erf(v) for v in values])


def heated_step(inputs, time):
    return BOUND * erf_array(inputs / math.sqrt(4 * time))


def heated_cone(inputs, time):
    return SLOPE_LIMIT * (inputs * erf_array(inputs / math.sqrt(4 * time))
                          + math.sqrt(4 * time / math.pi) * np.exp(-inputs ** 2 / (4 * time)))


def heated_wave(inputs, time):
    return math.exp(-time) * np.sin(inputs)


# ---- The numbers of the by-hand example, each computed here and asserted against the chapter's text.
numbers = {}
for time in TIMES:
    numbers[time] = dict(
        fade=math.exp(-time),                                          # a wave of frequency 1: slope at 0
        wave_ceiling=1 / math.sqrt(2 * math.e * time),                 # 1 / sqrt(2 e time)
        step_slope=BOUND / math.sqrt(math.pi * time),                  # bound / sqrt(pi time)
        cone_move=SLOPE_LIMIT * math.sqrt(4 * time / math.pi),         # slope_limit sqrt(4 time / pi)
    )
assert abs(numbers[0.5]["fade"] - 0.6065) < 5e-5 and abs(numbers[2.0]["fade"] - 0.1353) < 5e-5
assert abs(numbers[0.5]["wave_ceiling"] - 0.6065) < 5e-5      # reached: frequency 1 = 1 / sqrt(2 * 0.5)
assert abs(numbers[2.0]["wave_ceiling"] - 0.3033) < 5e-5
assert abs(numbers[0.5]["step_slope"] - 0.7979) < 5e-5 and abs(numbers[2.0]["step_slope"] - 0.3989) < 5e-5
assert abs(numbers[0.5]["cone_move"] - 0.7979) < 5e-5 and abs(numbers[2.0]["cone_move"] - 1.5958) < 5e-5
for time in TIMES:                                                     # the product is free of time
    assert abs(numbers[time]["step_slope"] * numbers[time]["cone_move"] - 2 * BOUND * SLOPE_LIMIT / math.pi) < 1e-12
assert abs(2 * BOUND * SLOPE_LIMIT / math.pi - 0.6366) < 5e-5

# the closed forms against a quadrature of the definition (a check that the picture is the definition)
check_inputs = np.linspace(-3, 3, 13)
for time in TIMES:
    assert np.max(np.abs(heat_by_quadrature(wave, check_inputs, time) - heated_wave(check_inputs, time))) < 1e-6
    assert np.max(np.abs(heat_by_quadrature(cone, check_inputs, time) - heated_cone(check_inputs, time))) < 1e-4
    off_zero = check_inputs[check_inputs != 0]
    assert np.max(np.abs(heat_by_quadrature(step, off_zero, time) - heated_step(off_zero, time))) < 2e-3
    step_slope_by_difference = (heated_step(np.array([1e-5]), time) - heated_step(np.array([-1e-5]), time))[0] / 2e-5
    assert abs(step_slope_by_difference - numbers[time]["step_slope"]) < 1e-6
    cone_move_by_quadrature = heat_by_quadrature(cone, np.array([0.0]), time)[0]
    assert abs(cone_move_by_quadrature - numbers[time]["cone_move"]) < 1e-4
    assert abs(heated_cone(np.array([0.0]), time)[0] - numbers[time]["cone_move"]) < 1e-12

# the sandwich numbers for the class: bound 1, slope limit 1, time 0.5
slope_after_heat = min(SLOPE_LIMIT, numbers[0.5]["step_slope"])
stretch = math.sqrt(1 + slope_after_heat ** 2)
assert abs(stretch - 1.2793) < 5e-5 and abs(numbers[0.5]["cone_move"] / stretch - 0.6237) < 5e-5

# ---- Diagram 1: the example by hand.
figure, axes = plt.subplots(2, 3, figsize=(11.5, 6.4), constrained_layout=True,
                            gridspec_kw={"height_ratios": [3, 1.15]})
inputs = np.linspace(-5, 5, 1201)

# column 1: a wave
axis = axes[0, 0]
axis.plot(inputs, wave(inputs), color=GREY, lw=1.8, label="before heat: sin(input)")
for time, colour in zip(TIMES, TIME_COLOURS):
    axis.plot(inputs, heated_wave(inputs, time), color=colour, lw=2,
              label=f"time {time:g}: {numbers[time]['fade']:.4f} × sin(input)")
    reach = np.array([-0.9, 0.9])
    axis.plot(reach, numbers[time]["fade"] * reach, color=colour, ls="--", lw=1.8)
axis.set_title("A wave of frequency 1 shrinks\nslope at 0: 1, 0.6065, 0.1353", fontsize=10)
axis.set_ylim(-1.55, 1.55)
axis.legend(fontsize=7.5, loc="lower center")

# column 2: a step
axis = axes[0, 1]
axis.plot(inputs, step(inputs), color=GREY, lw=1.8, label="before heat: step, bounded by 1")
for time, colour in zip(TIMES, TIME_COLOURS):
    axis.plot(inputs, heated_step(inputs, time), color=colour, lw=2,
              label=f"time {time:g}: slope at 0 is {numbers[time]['step_slope']:.4f}")
    reach = np.array([-1.0, 1.0])
    axis.plot(reach, numbers[time]["step_slope"] * reach, color=colour, ls="--", lw=1.8)
axis.set_title("A step gets a slope, falling like 1 / √time\nbound / √(π × time)", fontsize=10)
axis.set_ylim(-1.55, 1.55)
axis.legend(fontsize=7.5, loc="lower right")

# column 3: a cone
axis = axes[0, 2]
axis.plot(inputs, cone(inputs), color=GREY, lw=1.8, label="before heat: |input|, slope limit 1")
for time, colour in zip(TIMES, TIME_COLOURS):
    axis.plot(inputs, heated_cone(inputs, time), color=colour, lw=2,
              label=f"time {time:g}: tip moved up {numbers[time]['cone_move']:.4f}")
    axis.annotate("", xy=(0, numbers[time]["cone_move"]), xytext=(0, 0),
                  arrowprops=dict(arrowstyle="<->", color=colour, lw=1.4, shrinkA=0, shrinkB=0,
                                  mutation_scale=9))
axis.set_title("A cone is raised at its tip, by √(4 × time / π)\nthe slope limit 1 is kept", fontsize=10)
axis.set_ylim(-0.4, 4.6)
axis.legend(fontsize=7.5, loc="upper center")

for column in range(3):
    axes[0, column].set_xlabel("input")
    axes[0, column].set_xlim(-5, 5)
axes[0, 0].set_ylabel("output")

# bottom row: the bell curve of variance 2 * time, the weights of the average at input 0
shifts = np.linspace(-5, 5, 801)
for column in range(3):
    axis = axes[1, column]
    for time, colour in zip(TIMES, TIME_COLOURS):
        axis.plot(shifts, kernel(shifts, time), color=colour, lw=2,
                  label=f"time {time:g}: variance {2 * time:g}, spread {math.sqrt(2 * time):g}")
        axis.axvspan(-math.sqrt(2 * time), math.sqrt(2 * time), color=colour, alpha=0.07)
    axis.set_xlabel("shift (the curve at 0 + shift is weighed)")
    axis.set_xlim(-5, 5)
    axis.set_ylim(0, 0.62)
    axis.legend(fontsize=7.5, loc="upper right")
axes[1, 0].set_ylabel("weight of a shift")
figure.savefig(FIGURES / "heat-by-hand.png", dpi=150)
plt.close(figure)

# ---- Diagram 2: noise on the input is heat. Noise of spread 1 is heat for time 0.5, plus a charge.
NOISE_SPREAD = 1.0
noise_time = NOISE_SPREAD ** 2 / 2
assert noise_time == 0.5
rng = np.random.default_rng(52)
draws = rng.normal(0.0, NOISE_SPREAD, 4000)
label_input = math.pi / 2
label = 1.0                                                          # the curve's own value at pi / 2
heated_value = math.exp(-noise_time)                                 # heat of sin at pi / 2
charge = (1 + math.exp(-2)) / 2 - math.exp(-1)                       # variance of cos(noise)
heated_loss = (heated_value - label) ** 2
noisy_loss_formula = heated_loss + charge
noisy_loss_direct = (1 + math.exp(-2)) / 2 - 2 * math.exp(-0.5) + 1    # E (cos(noise) - 1)^2, expanded
assert abs(noisy_loss_formula - noisy_loss_direct) < 1e-12           # the identity of the chapter
assert abs(heated_value - 0.6065) < 5e-5 and abs(charge - 0.1998) < 5e-5
assert abs(heated_loss - 0.1548) < 5e-5 and abs(noisy_loss_formula - 0.3546) < 5e-5
assert charge <= (SLOPE_LIMIT * NOISE_SPREAD) ** 2                  # the charge is at most slope_limit^2 * spread^2 = 1
sampled = np.sin(label_input + draws)
assert abs(sampled.mean() - heated_value) < 0.03                    # the seeded sample is near the closed forms
assert abs(sampled.var() - charge) < 0.02
assert abs(np.mean((sampled - label) ** 2) - noisy_loss_formula) < 0.02

figure, (left, right) = plt.subplots(1, 2, figsize=(11, 4.4), constrained_layout=True,
                                     gridspec_kw={"width_ratios": [1.5, 1]})
curve_inputs = np.linspace(-2.2, 5.2, 800)
for index in range(8):
    left.plot(curve_inputs, np.sin(curve_inputs + draws[index]), color=GREY, lw=0.9, alpha=0.6,
              label="the curve seen through 8 noisy inputs: sin(input + noise)" if index == 0 else None)
left.plot(curve_inputs, np.sin(curve_inputs), color="black", lw=1.8, label="the curve: sin(input)")
average = np.array([np.sin(x + draws).mean() for x in curve_inputs])
left.plot(curve_inputs, average, color=PURPLE, lw=2.4, label="average of 4000 noisy copies")
left.plot(curve_inputs, heated_wave(curve_inputs, noise_time), color=GREEN, lw=1.4, ls="--",
          label="heat for time 0.5: 0.6065 × sin(input)")
assert np.max(np.abs(average - heated_wave(curve_inputs, noise_time))) < 0.06
left.axvline(label_input, color=BLUE, lw=1, ls=":")
left.set_xlabel("input")
left.set_ylabel("output")
left.set_title("Noise of spread 1 on the input: the average is the heated curve", fontsize=10)
left.legend(fontsize=7.5, loc="lower right")
left.set_ylim(-1.5, 1.6)

right.hist(sampled, bins=40, color=GREY, alpha=0.75, density=True,
           label="noisy outputs at input π/2")
right.axvline(label, color="black", lw=1.6, label="label and curve value: 1")
right.axvline(heated_value, color=PURPLE, lw=2.2, label=f"their average, the heated value: {heated_value:.4f}")
right.annotate("", xy=(heated_value + math.sqrt(charge), 0.85), xytext=(heated_value - math.sqrt(charge), 0.85),
               arrowprops=dict(arrowstyle="<->", color=ORANGE, lw=1.8, shrinkA=0, shrinkB=0), zorder=5)
right.text(-0.4, 0.85, f"charge = variance of the\nnoisy output = {charge:.4f}\n(spread √charge = {math.sqrt(charge):.2f})",
           ha="center", va="center", fontsize=8, color=ORANGE,
           bbox=dict(boxstyle="round,pad=0.25", fc="white", ec=ORANGE), zorder=5)
right.set_xlabel("output of the noisy curve at input π/2")
right.set_ylabel("share of draws (density)")
right.set_title(f"Noisy loss {noisy_loss_formula:.4f} = heated loss {heated_loss:.4f} + charge {charge:.4f}", fontsize=10)
right.legend(fontsize=7.5, loc="upper left")
right.set_ylim(0, 1.5)
figure.savefig(FIGURES / "heat-noise-is-heat.png", dpi=150)
plt.close(figure)

print("saved both; wave fade", round(numbers[0.5]["fade"], 4), round(numbers[2.0]["fade"], 4),
      "; step slope", round(numbers[0.5]["step_slope"], 4), round(numbers[2.0]["step_slope"], 4),
      "; cone move", round(numbers[0.5]["cone_move"], 4), round(numbers[2.0]["cone_move"], 4),
      "; product", round(2 / math.pi, 4), "; noise: heated value", round(heated_value, 4),
      "charge", round(charge, 4), "noisy loss", round(noisy_loss_formula, 4))
