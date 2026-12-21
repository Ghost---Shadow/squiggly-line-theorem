# Predictions for the travel-loss notebook

Written on 8 Dec 2026 by the manager session, **before** `../../book/details-travel/travel-loss/travel_loss.ipynb` exists and before
any run. The claims are those of
[`book/details-travel/travel-loss/README.md`](README.md) and
[`TravelLoss.lean`](TravelLoss.lean). The bounds below are fixed
here and are not moved after the run. A prediction that fails is reported as failed.

## Setup

- **Data.** 20 training inputs drawn once, uniformly from `[0, 2π]`. Two sets of labels, each
  run separately: **smooth** (`sin(x) + 0.1 × Gaussian noise`) and **random** (uniform in
  `[-1, 1]`). Seeds fixed and printed.
- **The model** is `start(x) + features(x) @ weights`, weights starting at zero. The residual at
  the start is `labels - start(training inputs)`.
- **First dial, the starting curve:** `start(x) = sin(ω x + phase)`, amplitude 1 (held fixed),
  `ω` in `{1, 2, 4, 8, 16, 32, 64}`, 400 phases drawn uniformly for each `ω`. The zero start is
  run beside them.
- **Two fixed sets of features:**
  - **waves:** `1`, `sin(k x)`, `cos(k x)` for `k = 1 .. 20` (41 features, band 20);
  - **ReLU:** 400 features `relu(a x + b) / √400`, `a` standard Gaussian, `b` uniform in
    `[-2π, 2π]` times `|a|` with a sign chosen so the kinks `-b / a` are spread over
    `[-2π, 4π]`; drawn once.
- **Travel loss** is `residual @ solve(K, residual)` with `K = A @ A.T`, in float64. Report the
  condition number of each `K`. If a condition number is above `1e12`, say so and add a ridge of
  `1e-10 × largest eigenvalue`, reported.
- **Nearest distance:** for each start, the mean over the 20 training points of the Euclidean
  distance from the point `(x_i, y_i)` to the starting curve, with the curve sampled at 200
  points per wavelength at least; the **vertical residual** `|y_i - start(x_i)|` is reported
  next to it.

## Checks (cannot fail unless the code is wrong; not evidence)

- **C1.** For both feature sets, the travel loss equals the squared length of the minimum-norm
  weights that fit the residual (`lstsq`), to a relative `1e-6`
  (`travel_loss_equals_travel_squared`).
- **C2.** For every `ω` and every phase, the average of the travel losses at `phase` and
  `phase + π` equals the zero start's travel loss plus the travel loss of the start itself, to a
  relative `1e-8` (`start_and_its_mirror_average_to_zero_start_plus_start`).
- **C3. The second dial (control).** Zero start, wave features with band `10, 12, 16, 24, 32,
  64`: the travel loss never rises as the band grows (`more_features_never_lengthen_the_trip`;
  the feature sets are nested).

## S1. The ordinary loss does not track the nearest distance (the chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md))

The mean squared error at the start, averaged over the phases, is the same at every `ω`: every
pair of `ω` differs by less than 3 standard errors of the difference.

## S2. The nearest distance falls with the squeeze (the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md))

The mean nearest distance at `ω = 16` is below one quarter of that at `ω = 1`, for both label
sets. The mean vertical residual does not fall (within 10% at every `ω`).

## S3. The travel loss does not fall with the nearest distance (the main prediction)

Write `extra(ω)` for the mean travel loss over the phases minus the zero start's travel loss. By
Statement 4 it is the mean kernel-norm of the starting sine and does not depend on the labels.

- **Waves.** For `ω` in the band (`1, 2, 4, 8, 16`), `extra(ω)` is at most `1.0` (the sine is one
  of the features, with weight 1, and the minimum-norm fit is no longer) and at least `0.1`, and
  the largest is less than 3 times the smallest: roughly flat. For `ω` outside the band
  (`32, 64`), `extra(ω)` is larger than every value in the band.
- **ReLU.** `extra(ω)` rises with `ω`: `extra(16)` is more than 10 times `extra(1)`.
- So for both feature sets and both label sets, the mean travel loss at `ω = 16` is **not**
  smaller than at `ω = 1`, while the nearest distance is 4 times smaller or more.

**Stop rule.** If the mean travel loss at `ω = 16` is more than 20% below that at `ω = 1` for
either feature set and either label set, the prediction is wrong there: claim 3 holds for the
travel loss in that setting, and the page says so.

Also report, without a prediction: the share of single draws (phase by phase) whose travel loss
is below the zero start's, for each `ω`.

## S4. A network at its start (the tangent kernel)

A ReLU network with one hidden layer, both layers trained, output scaled by `1 / √width`,
standard Gaussian weights, hidden biases standard Gaussian, on the first 10 of the training
inputs with the smooth labels. The starting curve is the network's own output at the start.
Widths 64, 256, 1024, 4096; 3 seeds. Full-batch gradient descent on half the squared error,
learning rate `1 / largest eigenvalue of the tangent kernel at the start`, until the residual is
below 1% of its starting length or 200,000 steps, on the graphics card if it is free (the author
cleared it on 8 Dec 2026).

Let `fitted = residual at the start − residual at the end`. Prediction: at width 4096 the
measured travel (Euclidean, all weights) is within 10% of
`√(fitted @ solve(K_start, fitted))`, on the mean of the seeds; and the relative gap shrinks from
width 64 to width 4096. Report how much the tangent kernel moved (relative change in Frobenius
norm) at each width, and the steps used.
Stop rule: if the gap at width 4096 is above 10%, the travel loss is not a good measure of a
network's trip at this width, and the page says so.

## Verdict (8 Dec 2026, after the run)

From `../../book/details-travel/travel-loss/travel_loss.ipynb` and `results/travel_loss.json`. Nothing above was changed after the run.
The run was on the CPU.

| item | measured | verdict |
|---|---|---|
| C1, C2, C3 | largest relative gaps `5e-8` and `2e-13`; the travel loss never rises with the band | pass |
| S1 ordinary loss | largest difference 2.14 standard errors (smooth), 1.72 (random) | holds |
| S2 nearest distance | ratio at `ω = 16` to `ω = 1`: 0.104 and 0.098; vertical residual within 1.0% | holds |
| S3 travel loss | waves: `extra` 0.41 to 0.51 in the band, 1.21 and 0.91 outside; ReLU: `extra(16) / extra(1)` above 1000; the mean travel loss at `ω = 16` is 1.05 to 86 times that at `ω = 1` | holds (the stop rule is not met) |
| S4 a network | at width 4096 the measured travel is about 7.1 against 2.49 from the kernel, a gap of 187%; the gap does not shrink with width; no run reached the 1% residual in 200,000 steps | **fails** (stop rule) |

**S3 held: claim 3 is false for the travel loss too.** The nearest distance fell about ten times
from `ω = 1` to `ω = 16` and the mean travel loss did not fall for either set of features or
labels. One thing the prediction's wording got wrong without changing its verdict: "`extra` does
not depend on the labels" is exact only as an average over mirror pairs; over 400 drawn phases
it agreed for the waves (largest difference 0.035) and not for the badly conditioned ReLU kernel
(condition number `4.0e9`).

**S4 failed.** The tangent kernel moved only 2% at width 4096, and still the weights travelled
about three times as far as the kernel formula says. The helper split the move: about 2.0 of it
lies in the directions the starting kernel sees and about 6.9 outside them. So for this network,
trained this way, the travel loss at the start is not a measure of the trip. One width-64 seed
had a singular kernel and needed the ridge.

