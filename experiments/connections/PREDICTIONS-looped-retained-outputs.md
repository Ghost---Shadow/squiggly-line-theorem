# Predictions: keeping every loop's output, and double descent against the loop count

Written on 18 Dec 2026 by the manager session, **before** the notebook
[`../../book/connection-to-transformers/looped-transformers/looped_retained_outputs.ipynb`](../../book/connection-to-transformers/looped-transformers/looped_retained_outputs.ipynb) exists, and committed before it is
run. The page is [`looped-transformers.md`](../../book/connection-to-transformers/looped-transformers/README.md) (a
new section "Keeping every loop's output") and the Lean file is
[`LoopedNetworks.lean`](../../book/connection-to-transformers/looped-transformers/LoopedNetworks.lean) (section
`RetainedLoops`).

The author's three questions (18 Dec 2026): does the doubling of squiggles per loop mean a double
descent of the error against the loop count; do the retained outputs of every loop make a full
Fourier series; and does the `1/k` scaling help here as it did for waves (with against without).

Each item is a **prediction** (it can fail), or a **check of a proved statement** (it can fail only
on a bug or a broken hypothesis). A failed prediction is reported as failed and is not edited.

## The reasoning, written before the run

- The output after loop `t` of the tent layer is a triangle wave with `2^(t-1)` teeth. Keeping all
  of them gives **one wave per octave**, all with the same phase. A Fourier series has two waves
  (sine and cosine) at **every** whole frequency. So the retained outputs should reach the targets
  made of triangle waves at frequencies 1, 2, 4, ... that are the same at `x` and `1 - x`, and
  little else. The parabola `x (1 - x)` is one of them, with weights `1 / 4^t` (proved).
- A double descent needs a model that can fit the training labels exactly at some size, with more
  than one way to do it beyond that size. The last output alone has `2^T` pieces but only two
  numbers in its readout, so it cannot fit 20 noisy labels at any `T`: no peak expected. A readout
  of all retained outputs has `T + 2` numbers, so it fits 20 labels exactly from `T = 18` on: a
  peak is expected there.
- Past loop 6 or so the outputs at 20 random inputs look like random numbers that have nothing to do
  with the target. A smallest-weights fit on such features forgets the signal as features are added
  (the share `n / p` of it is kept; `GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK`). So the second
  descent should stop near the error of predicting the mean, far above the best model on the left.
- The `1/k` scale worked for waves because each octave holds many waves: the high ones are a cheap
  crowd that takes up the noise. Here each octave holds one feature and `k = 2^t`, so the scale
  `1 / 2^t` only makes the late loops too expensive to use: the fit past the wall should stay close
  to the bad fit at the wall. A gentle scale, one over the loop number, should do better.
  Below the wall no scale changes the fit
  (`scaling_the_retained_outputs_does_not_change_what_a_readout_can_reach`).

## The setting

- **Inputs** are uniform on `[0, 1]`, drawn as whole numbers `m` below `2^256` and read as
  `m / 2^256`. The tent loop is run **exactly** on the whole numbers (`m -> 2m` when
  `m <= 2^255`, else `m -> 2^257 - 2m`) and converted to a float only at the end. In floats the
  tent loop reaches 0 after about 53 loops for every input, which would spoil everything past that.
- `g_t(x)` is the output after `t` loops, `t >= 1`. The **retained features** for `T` loops are the
  constant, `x`, and `g_1 ... g_T`: `T + 2` numbers in the readout.
- **Targets:** parabola `x (1 - x)`; wave `0.5 cos(2 pi x)` (the same at `x` and `1 - x`, frequency
  1); wave 3 `0.5 cos(6 pi x)` (the same at `x` and `1 - x`, frequency 3); tilted wave
  `0.5 sin(2 pi x)` (opposite at `x` and `1 - x`).
- **Unexplained share** of a target by a set of features: the mean square of what is left after
  the least squares fit on the grid `j / 2^16`, `j = 0 ... 2^16`, divided by the mean square of the
  target minus its mean.
- **Heights:** height 1 is the features as they are. Height `1/t` divides `g_t` by `t`. Height
  `1/2^t` divides `g_t` by `2^t` (one over the frequency). The constant and `x` are never scaled.
- **Fits:** `numpy.linalg.lstsq(features, labels, rcond=None)`, which is least squares while
  `T + 2 <= n` and the fit of smallest weights beyond. Print how many singular values it drops.
- Test error: mean squared distance to the noise-free target on 2000 fresh inputs.

## Items

**Section 1. The parabola with fixed weights.** 1000 random inputs, `T = 0 ... 15`, the readout
`sum over t <= T of g_t(x) / 4^t`.

- **C1a (check of a proved statement).** For every input and `T`, the miss
  `x (1 - x) - readout` is at least `-1e-15` and at most `1 / 4^(T + 1) + 1e-15`
  (`retained_tent_loops_fit_the_parabola_within_one_over_four_to_the_loops_plus_one`).
- **C1b (check that the bound is not loose).** For every `T <= 10` the largest miss over the 1000
  inputs is at least 0.9 times `1 / 4^(T + 1)`.

**Section 2. What the retained outputs reach.** `T = 12`, on the grid.

- **C2a (check).** Parabola: unexplained share below `1e-9`.
- **P2b (prediction).** Wave, frequency 1: unexplained share between 0.005 and 0.025 (the triangle
  wave of loop 1 holds `96 / pi^4`, about 98.5%, of its energy at its first frequency).
- **P2c (prediction).** Wave 3: unexplained share at least 0.95.
- **P2d (prediction).** Tilted wave: unexplained share between 0.35 and 0.43 (only `x` can help:
  `1 - 6 / pi^2`, about 0.39), and the same within `1e-6` for `T` = 4, 8 and 12.
- **C2e (check of a proved statement).** For 1000 random inputs and `T = 12`, random weights:
  the readout at `x` and at `1 - x` differ by less than `1e-9`
  (`readout_of_retained_tent_loops_is_the_same_at_mirrored_inputs`; compute `1 - x` exactly, as
  `2^256 - m`).
- **P2f (prediction; a check of what is missing, not a method).** Add a second loop started at
  `x + 1/3` (modulo 1; on the whole numbers, `m + round(2^256 / 3)` modulo `2^256`) and keep its 12
  outputs too. The tilted wave's unexplained share falls below 0.10.

**Section 3. Double descent against the loop count.** `n = 20` training inputs, labels the wave
`0.5 cos(2 pi x)` plus noise `N(0, 0.1^2)`, 300 draws, `T` = 1 ... 100. Four models: **last
output only** (constant and `g_T`: two numbers); **retained** at height 1, at height `1/t` and at
height `1/2^t`. The median over the draws of the test error is "the error" below. The target's
variance is 0.125.

- **P3a (prediction).** Last output only has no peak: for every `T` from 12 to 100 the error is
  between 0.9 and 1.3 times 0.125, and its largest value over all `T` is below 1.5 times 0.125.
- **P3b (prediction).** Retained, height 1, has a peak at the wall `T + 2 = n`: the error at
  `T = 18` is at least 10 times the error at `T = 10` and at least 3 times the error at `T = 100`.
- **C3c (check of a proved statement).** For `T <= 12` the three heights give the same fit: the
  largest difference between their predictions on the test inputs, over the draws, is below
  `1e-6`.
- **P3d (prediction).** Height `1/2^t` gives no second descent: its error at `T = 100` is at
  least 10 times its error at `T = 10`.
- **P3e (prediction).** Height `1/t` beats height 1 past the wall: its error at `T = 100` is
  lower.
- **P3f (prediction).** Going past the wall is not worth it here: for height 1 the lowest error
  over `T <= 16` is at least 5 times lower than the error at `T = 100`. The same for height `1/t`
  with the factor 2.

**Section 4. The layer itself trained, one model per loop count.** The model is
`c0 + c1 * layer^T(x)` with `layer(x) = a1 relu(w1 x + b1) + a2 relu(w2 x + b2)`: 8 numbers, all
trained, for `T` = 1 ... 10. Same data as section 3 with `n = 20`, 20 draws. PyTorch, double
precision, Adam with step 0.01 for 3000 steps, full batch, 5 starts per fit (the tent's numbers
`a = (2, -4)`, `w = (1, 1)`, `b = (0, -0.5)`, `c = (0, 1)`, each plus `N(0, 0.1^2)`); keep the
start with the lowest training error. The graphics card may be used; this is small enough for
the processor.

- **P4a (prediction).** No loop count lets 8 numbers fit the 20 noisy labels: for every `T` the
  median training error is above 0.0025 (a quarter of the noise variance).
- **P4b (prediction).** No peak in the test error: the largest median test error over `T` is
  below 0.25 (twice the target's variance).
- **P4c (prediction).** A few loops are enough for a target of frequency 1: the loop count with
  the lowest median test error is at most 4.

Printed with no prediction: for each model of section 3, the lowest error and the `T` where it is
reached; the error at `T` = 10, 18, 30, 100; how many singular values `lstsq` dropped at
`T` = 18, 30, 100 for each height; the unexplained shares of section 2 for `T` = 4, 8, 12; for
section 4 the median training and test error at every `T`, and the share of fits where training
did not move away from its start (training error within 1% of the start's).
