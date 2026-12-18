# Predictions: a sine against ReLU units and step units, at the same parameter count

Written on 9 Dec 2026, before the notebook `../../book/connection-to-the-shape-of-a-network/squiggles-per-parameter/sine_against_relu_and_steps.ipynb` exists.

**The author's claim (9 Dec 2026).** At the same number of trainable parameters a sine reaches a
lower trained loss than ReLU units or Heaviside steps, and this holds even on data with no
pattern: "ReLU shoots off to +inf or -inf and Heaviside stays where it landed; only sine wiggles
and that wiggling brings it close to the data on average." The author's picture is the lane game
(three lanes, coins at random): "staying in one place nets you less".

**The manager's claim.** On data with no pattern a wiggle that does not see the data adds
`amplitude² / 2` to the mean squared error; a fitted sine can lower the *training* loss a lot,
through the digits of its frequency, but not the loss on fresh data; each unit wins on the
target made of its own shape.

Both are tested below. Related Lean: `layer_of_ramps_following_a_wave_needs_a_unit_per_half_wave`
(`book/connection-to-the-shape-of-a-network/squiggles-per-parameter/WaveAgainstRamps.lean`),
`tent_zigzag_makes_two_to_the_layers_squiggles` and `relu_layer_squiggles_need_parameters`
(`book/connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`). Nothing below is proved in Lean.

One seed (seed 0) for everything. CPU only. "MSE" is the mean squared error. "Flat" is the
constant at the mean of the training values.

## The models

For `K` units, all with `3K + 1` numbers:

- **Sines:** `bias + sum of amplitude_k × sin(frequency_k × x + phase_k)`.
- **ReLU layer:** `bias + sum of gain_k × relu(weight_k × x + offset_k)`.
- **Steps:** `bias + sum of gain_k × step(weight_k × x + offset_k)`, `step` the Heaviside function.
  A step uses only its position and height, so `2K + 1` of its numbers matter. Said in the
  notebook wherever counts are compared.
- **Deep ReLU** (part E only): three hidden layers of width 3, 34 numbers.

How each is fitted, the same in parts C and E:

- **Sines, ReLU layer, deep ReLU:** Adam on the full batch, 20 restarts, the restart with the
  lowest training MSE is kept. Sine frequencies start uniform in `[0, 200]`.
- **Steps:** cannot be trained by gradient (the slope is zero), so they get the exact best fit:
  the best piecewise-constant function with `K` jumps, by dynamic programming. This favours the
  steps and is said next to every comparison.

## Part A: the lane game

Lanes -1, 0, 1. The coin's lane is uniform and independent at each of 1,000,000 steps. Players
who cannot see the coin: stay in the middle; stay in the edge lane +1; weave at random
(uniform); weave as a sine (`round(sin(0.37 × step))`, which spends a third of the time in each
lane). Scores: the share of steps in the coin's lane (hits), and the mean squared distance to
the coin. Exact values by enumeration next to the simulated ones.

- **A1 (hits tie).** All four hit rates are within 0.002 of 1/3. *Fails if* any is outside. If
  weaving beats staying by more than 0.002, the author's picture holds for hits.
- **A2 (distance).** Mean squared distance: middle 2/3, random weave 4/3, sine weave 4/3,
  edge 5/3, each within 0.01. *Fails if* any is outside. If either weave is below the middle
  lane, the author's picture holds for distance.
- **A3 (a pattern makes moving pay; control).** Coins in runs: each coin stays in the last
  coin's lane with probability 0.9, else uniform over the three. A player who moves to the last
  coin's lane hits more than 0.9 of the time; the middle-lane player stays within 0.005 of 1/3.
  *Fails if* either is outside.

## Part B: a wiggle that is not fitted, on data with no pattern

10,000 points, `x` uniform in `[0, 1]`, `y` uniform in `[-1, 1]` and independent of `x`.
Predictors that see only the mean of `y`: flat; `mean + amplitude × sin(frequency × x + phase)`
for amplitudes 0.25, 0.5, 1 and frequencies 5, 50, 500 (phase random); a step stuck in one lane
(`mean + 0.5`); a ramp that leaves the range (`mean + 8 × relu(x - 0.5)`).

- **B1.** Flat MSE within 0.01 of 1/3. Each sine's MSE within 0.02 of `1/3 + amplitude² / 2`
  (0.365, 0.458, 0.833) at every frequency. *Fails if* any is outside. If any sine is below
  flat by more than 0.005, the author's claim holds here.
- **B2 (order).** Flat < sine of amplitude 0.5 < stuck step (0.583 predicted) < sine of
  amplitude 1 < ramp (3.0 predicted). So a small wiggle around the middle beats sitting in an
  off-centre lane, and everything beats the ramp. *Fails if* the order differs.
- The mean absolute error is printed next to each MSE; predicted to give the same order.

## Part C: fitted at equal parameter count, on data with no pattern

Training set: 200 points, `x` uniform in `[0, 1]`, `y` uniform in `[-1, 1]`, independent.
Fresh set in range: 2,000 new points from the same law. Fresh set out of range: 2,000 points
with `x` uniform in `[1, 2]`. `K` = 1, 2, 4, 8, 16 for the sines, the ReLU layer and the steps.

- **C1 (nobody beats flat on fresh data).** For every model and `K`, the fresh in-range MSE is
  not below flat's by more than 0.01. *Fails if* any is. If the sines are below flat by more
  than 0.01 at most `K`, the author's claim holds on fresh data.
- **C2 (training loss: sine below ReLU).** At every `K` of 2 or more the sines' training MSE
  is below the ReLU layer's. This is the author's claim for the training loss, and the
  manager expects it to hold here. *Fails if* the ReLU layer is lower at any such `K`.
- **C3 (training loss: steps at their exact best are not above the sines).** At every `K` the
  steps' training MSE is at most the sines' plus 0.01. *Fails if* the sines are lower by more
  than 0.01 at any `K`. (Least sure of the three.)
- **C4 (the gain in training is paid back on fresh data).** At `K = 16` the sines and the steps
  each have a fresh in-range MSE above flat's by at least 0.03. *Fails if* either is closer.
- **C5 (out of range).** At `K = 16` the ReLU layer has the largest out-of-range MSE of the
  three, the sines' is below 1.0, and flat's is the lowest of all. *Fails if* any part differs.

## Part D: one sine against one hinge and one step; the digits of the frequency

Training set: 8 points, `x` uniform in `[0, 1]`, `y` uniform in `[-1, 1]`. Fresh set: 2,000.
Four numbers each. **One sine:** for every frequency on a grid of step 0.05 up to a budget
(10, 100, 1,000, 10,000, 100,000), the best bias, amplitude and phase by least squares; keep
the best frequency. **One hinge** (one ReLU unit): the best kink position on a grid of 2,000
places, both directions, gain and bias by least squares. **One step:** the exact best.

- **D1 (training loss: the sine wins, by searching).** At budget 100,000 the sine's training
  MSE is below 10% of flat's training MSE, and below the hinge's and the step's. This is the
  author's claim for the training loss at four numbers, and the manager expects it to hold.
  *Fails if* it is not below all three marks. (That the training MSE cannot rise with the
  budget is by construction and is not counted.)
- **D2 (fresh data).** At every budget the sine's fresh MSE is at or above flat's fresh MSE
  less 0.01. *Fails if* it is lower at any budget.
- **D3 (the digits carry it).** Round the best frequency at budget 100,000 to three
  significant digits, keep the other three numbers: the training MSE is above flat's.
  *Fails if* it stays below.

## Part E: targets with a pattern, and targets made of each unit's shape

400 training points evenly spaced in `[0, 1]`, no noise; 2,000 fresh points uniform in
`[0, 1]`. `K = 12` (37 numbers; the deep ReLU has 34). Four targets: (a) a smooth wave,
`sin(2π × 12 × x)`; (b) a square wave with 12 periods (heights -1 and 1); (c) 12 jumps at
scattered places with scattered heights; (d) a continuous broken line with 12 corners at
scattered places and scattered slopes. Targets (c) and (d) are scaled to the range `[-1, 1]`.

- **E1 (smooth wave).** The sines have the lowest fresh MSE of the four models and it is below
  0.05; each of the other three is above 0.3. *Fails if* any part differs.
- **E2 (square wave: a repeated shape with jumps).** The sines have the lowest fresh MSE and
  it is below 0.25; the steps are above 0.5. This is the author's point of 9 Dec ("many jumps")
  in the case where the manager agreed. *Fails if* any part differs.
- **E3 (scattered jumps).** The steps have the lowest fresh MSE, below 0.02, and the sines'
  is at least five times the steps'. If the sines are lowest, the author's claim ("even if they
  don't repeat in a pattern, sine still wins") holds here. *Fails if* any part differs.
- **E4 (scattered corners).** The ReLU layer or the deep ReLU has the lowest fresh MSE. If the
  sines are lowest, the author's claim holds here. *Fails if* the sines or the steps are
  lowest. (The manager is least sure of this one: a broken line is mostly low frequencies, and
  Adam may not find the corners.)

## What would settle the disagreement

The author's claim holds on pattern-free data if C1 fails in the sines' favour (fresh data), or
in the weaker training-loss form if C2 and D1 hold. It holds without a pattern in the target's
features if E3 and E4 come out for the sines. The manager's claim fails if B1 or C1 fails.

## Added later on 9 Dec 2026, before any leaky run: leaky ReLU

The author asked for leaky ReLU in the mix, in a popular variant. The first run above (parts A
to E, 13 of 17 held) is not changed; its numbers must come out the same when the notebook is run
again with the new models added.

**The variant.** `leaky_relu(z) = max(z, 0.01 × z)`, the default of PyTorch's `LeakyReLU`. The
leak 0.01 is fixed, not trained, and not counted as a number of the model.

**The new models.**

- **Leaky layer:** `bias + sum of gain_k × leaky_relu(weight_k × x + offset_k)`, `3K + 1` numbers.
  Parts C and E. Fitted and started exactly as the ReLU layer, with its own seed.
- **Deep leaky ReLU:** the deep ReLU with every `relu` replaced by `leaky_relu`, 34 numbers.
  Part E only. Fitted and started exactly as the deep ReLU, with its own seed.

**What the Lean file says about them** (`SquigglesPerParameter.lean`, part 3): a leaky layer is a
ReLU layer plus one straight line, so one layer still pays a unit per squiggle; two leaky units
fold like the tent, so a stack can double its squiggles per layer as the ReLU stack can.

**Predictions.**

- **L1 (part C, training loss: sine below leaky).** At every `K` of 2 or more the sines'
  training MSE is below the leaky layer's. *Fails if* the leaky layer is lower at any such `K`.
- **L2 (part C: the leaky layer tracks the ReLU layer).** At every `K` the leaky layer's
  training MSE is within 0.02 of the ReLU layer's, and its fresh in-range MSE within 0.03.
  *Fails if* either is outside at any `K`.
- **L3 (part C: nobody beats flat, leaky included).** At every `K` the leaky layer's fresh
  in-range MSE is not below flat's by more than 0.01. *Fails if* it is at any `K`.
- **L4 (part E, one layer).** On each of the four targets the leaky layer's fresh MSE is within
  a factor 3 of the ReLU layer's, either way. *Fails if* it is outside on any target.
- **L5 (part E, deep: a leak keeps units alive).** The deep leaky ReLU's fresh MSE is at most
  the deep ReLU's on at least three of the four targets. *Fails if* on fewer than three.
  (Least sure.)
- **L6 (part E: the winners do not change).** With the two leaky models added, the sines are
  still lowest on the smooth wave and the square wave, the steps on the scattered jumps, and on
  the scattered corners the lowest is one of the four ReLU-kind models (ReLU layer, leaky layer,
  deep ReLU, deep leaky ReLU). *Fails if* any of the four differs.
