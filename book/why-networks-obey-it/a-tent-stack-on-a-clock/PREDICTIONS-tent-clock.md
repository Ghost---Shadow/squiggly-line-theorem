# Predictions for `tent_clock.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after the run. What came
out is in the page [A tent stack on a clock](README.md) and in `tent_clock_results.json`.

The proofs are in [`TentClock.lean`](TentClock.lean). The checks C1 to C21 measure each proved formula on numbers; each
has a control that must fail where one is named. The hypotheses P1 to P4 are not proved and can fail. float64, numpy
and scipy only, one seed (0) unless a line says otherwise.

## The model in numbers

- `TENT(x) = 2 × max(x, 0) − 4 × max(x − 1/2, 0)`, the tent layer of the book, on `[0, 1]`.
- The clock has `n = 257` places (a prime, so odd) unless a line says otherwise. Two tokens `a` and `b` are added and
  the place is `(a + b) mod n`.
- The raw wave of frequency `f` is `raw_f(place) = TENT((f × place mod n) / n)`, for `f = 1 … 128`. A stack of
  `k + 1` tent layers on a channel of odd squeeze `j` makes the frequency `j × 2^k`; the notebook may compute
  `raw_f` directly, and checks once that `TENT` applied `k + 1` times to `(j × place mod n) / n` is `raw_f` for
  `f = j × 2^k mod n` (with `f` and `n − f` the same wave).
- **Norm.** The 128 raw waves, each minus its mean over the clock, are made orthonormal over the clock by symmetric
  whitening (ZCA): `waves = raw × (rawᵀ raw)^(−1/2)`, a 257 by 128 matrix with `wavesᵀ waves = 1`. The notebook
  reports the rank and the condition number of `rawᵀ raw`. If the rank is below 128 it says so and uses the largest
  set of frequencies `1 … F` that has full rank.
- **Amplitudes.** The feature of index `f` is `(1 / f) × wave`. At the squeeze `s` (sharing no factor with `n`) the
  feature of index `f` is `(1 / f) × wave_f(s × place mod n)`.
- **Trained part.** One weight for each feature, least squares, gradient descent from zero.
- **Spare features.** One for each training place: `√floor` at that place and zero at every other place.
- The error "over the clock" is the sum of the squared error over all 257 places, divided by 257 when a mean is
  quoted. The vertical error is reported next to every Euclidean distance.

## Checks of the proved formulas

**C1. A squeeze that shares no factor reorders the places.** For `n = 257` and every `s = 1 … 256`, the places
`s × place mod n` are all 257 places, each once. Control: for `n = 255` and `s = 3, 5, 15, 17` some place is hit
more than once.

**C2. Flat.** Random labels (standard normal) on the clock and the model `Σ_f weight_f × feature_f` with random
weights. The sum over all shifts and all places of `(model(s × (place + shift)) − label(place))²` is the same at
`s = 1, 2, 3, 8, 100, 256` (largest relative gap to `s = 1` under 1e-12). Control: for `n = 255` the same sum at
`s = 3` differs from `s = 1` by more than 1e-3 (relative).

**C3. Every frequency is the squeeze times exactly one frequency, and the whitened waves move with the squeeze.**
For `s = 2, 3, 8, 100`: every `t` in `1 … 256` is `s × b mod n` for exactly one `b`. And `wave_f(s × place)` is
`wave_g(place)` with `g = s × f mod n` folded into `1 … 128` (largest gap under 1e-9, over all `f`). Control: the same
with Gram-Schmidt in place of symmetric whitening has a gap above 1e-3 for some `f`.

**C4. A tent layer keeps the energy on an odd clock.** For a random wave on the clock, `Σ wave(2 × place)²` equals
`Σ wave(place)²` at `n = 257` (relative gap under 1e-12). Control: at `n = 256` it differs by more than 1e-3.

**C5. Every table of labels can still be fitted.** For `s = 2, 3, 8, 100` and random labels, the table
`labels(undo(read_at))` read at `s × place` returns the labels exactly (gap 0). Control: at `n = 255`, `s = 3` at
least two places with different labels read the same entry.

**C6. Rounding costs at most `slope × squeeze / (2 × n)`.** Model: `raw_1` as a function of a real place (slope limit
2 in the variable `place / n`). 10 000 draws of a squeeze in `1 … 128`, a real place and the target the curve has
there. At the nearest whole place the miss is at most `2 × squeeze / (2 × n)` in every draw; report the largest ratio
of miss to bound (it must be at most 1, and above 0.9 for the bound to be seen as tight). Control: the bound with
`squeeze / (4 × n)` in place of `squeeze / (2 × n)` is broken in at least 10% of the draws.

**C7. The two prices.** For `n = 257`, `reach = 1/2`, `slope = 2`: over `s = 1 … 128` the sum
`reach / s + slope × s / (2 × n)` is never below `√(2 × reach × slope / n)`, and the two prices are equal at
`√(2 × n × reach / slope)` (gap under 1e-12). Measured, not from the formula: for 2 000 random targets `(x0, y0)`,
`x0` uniform on `[0, 1)`, `y0` uniform on `[0, 1]`, the largest distance from a target to the nearest point
`(place / n, raw_1(s × place))` of the squeezed model, with `x` read around the clock, is at most
`reach / s + 1 / (2 × n) + slope × s / (2 × n)` for every `s = 1 … 128` (the middle term is the half place of the
rounding, which the two prices leave out because it does not depend on the squeeze). No control.

**C8. Moving one place.** For every `s = 1 … 128` and every place, `|raw_1(s × (place + 1)) − raw_1(s × place)|` is at
most `2 × s / n`, read through the real line (the wave of slope 2 at the input `s × place / n`); report the largest
ratio. Control: the bound `s / n` is broken for some place at every `s`.

**C9. A tent layer merges two inputs; a skip keeps them apart.** On 10 001 evenly spaced inputs in `[0, 1]`:
`TENT(x) = TENT(1 − x)` (gap under 1e-15). The best readout of the input from `TENT(x)` alone (the mean of the inputs
that share an output, computed by binning) has a root mean square error above 0.2; with the skip (the pair
`(x, TENT(x))`) a linear readout has error under 1e-12.

**C10. The loss of a readout weight is the loss of a linear denoiser.** 1 000 draws of `strength` in `[0.05, 10]`,
`decay` in `[0, 3]`, `target` in `[−3, 3]` away from zero, `weight` in `[−5, 5]`:
`strength × (weight − target)² + decay × weight²` equals
`target² × ((gain − 1)² × strength + gain² × decay)` with `gain = weight / target` (relative gap under 1e-12), and the
loss measured on data (200 samples of a feature, labels `target × feature`, the mean squared error plus
`decay × weight²`) equals it too, with the sample mean square of the feature as the strength (relative gap under
1e-10).

**C11. The completed square, on the model.** Training set: 128 random places of the clock, features of index `1 … 32`
at the squeeze 1, labels from random target weights. In the eigen-directions of `featuresᵀ features` (strength = the
eigenvalue), with `decay` in `{0, 0.01, 1}`: the loss at 1 000 random weights equals the lowest loss plus
`Σ (strength + decay) × (weight − best_weight)²` (relative gap under 1e-10), where the lowest loss is found by
`numpy.linalg.lstsq` on the stacked system, not from the formula.

**C12. Gradient descent multiplies each gap by the same factor at every step.** Same setting, `decay = 0.01`,
learning rate `0.9 / (largest strength + decay)`. After 1, 10 and 100 steps of gradient descent on the real loss, the
gap of every eigen-direction equals `factor ^ steps × start gap` with `factor = 1 − learning_rate × 2 × (strength +
decay)`; the gap between the two, divided by the start gap, is under 1e-9 in every direction. Control: with the factor
of the neighbouring direction the same quantity is above 1e-3 for some direction.

**C13. Converges exactly when `learning_rate × sharpness < 2`.** Same setting. With
`learning_rate × sharpness of the strongest direction = 1.9` the gap of that direction after 400 steps is under 1e-9 of
its start; with 2.1 it is above 1e9 times its start.

**C14. More strength first, and the squeeze on the whole clock.** Training on all 257 places, features of index
`1 … 64`, no decay, the target `wave_24`. At the squeeze 1 the target is the feature of index 24 and at the squeeze 8
the feature of index 3. The number of steps until the loss is under 1% of its start, measured by running gradient
descent with the same learning rate `0.4` for both, is within 1 step of `log(0.1) / log|1 − learning_rate × 2 / f²|`
(with `f = 24` and `f = 3`), and the ratio of the two counts is between 55 and 75 (the strengths differ by 64).
Control: with all amplitudes 1 the two counts are equal.

**C15. Weight decay shrinks a weak direction more.** Setting of C11, decays `0.01` and `1`: the fitted weight of each
eigen-direction (from `lstsq` on the stacked system) is the target weight times `strength / (strength + decay)`
(relative gap under 1e-8), and that share rises with the strength.

**C16. Less weight decay is flatter and farther.** Same fits: the largest eigenvalue of the Hessian of the loss,
computed by finite differences, is `2 × (largest strength + decay)` (relative gap under 1e-5), and the length of the
fitted weights is larger at every smaller decay over `{1, 0.1, 0.01, 0.001, 0}`.

**C17. A floor caps the noise let into a weight.** Setting of C11 with labels that are pure noise (standard normal),
20 000 draws, `floor` in `{0.001, 0.1}` as the decay. The standard deviation of the fitted weight along each
eigen-direction is `√strength / (strength + floor)` (within 3%), and none is above `1.03 / (2 × √floor)` (the 3% is
the sampling error of a standard deviation from 20 000 draws). Control: with no floor the largest is above
`1 / (2 × √0.001)`.

**C18. Pruning.** Setting of C11, `decay = 0.01`: setting the fitted weight of one eigen-direction to zero raises the
measured loss by `strength² × target² / (strength + decay)` (relative gap under 1e-8), at most
`strength × target²`.

**C19. Moving a weight.** Same: moving the fitted weight of a direction by `move` in `{0.1, 1}` raises the measured
loss by `(strength + decay) × move²` (relative gap under 1e-8).

**C20. A rescaled weight takes the same steps.** Setting of C12 with every feature multiplied by `scale = 5` and the
learning rate divided by 25: the predictions on the training set after 1, 10 and 100 steps equal those of the model
before the change (gap under 1e-9, relative to the labels). Control: with the learning rate left unchanged the run
diverges or differs by more than 1e-3.

**C21. The noise in the weights, before and after the threshold, and the two identities.** 40 random training places,
features of index `1 … 128` in order, amplitudes 1, 200 draws of the places.
(a) For `p ≤ 40`: the least squares weight of feature `j` is the inner product of the labels with
`what_is_left / ‖what_is_left‖²` (gap under 1e-8 relative), where `what_is_left` is the feature with the other
`p − 1` taken out by `lstsq`; over 20 000 noise draws on one set of places the variance of the weight is
`1 / ‖what_is_left‖²` (within 5%) for `p = 20` and `j = 1, 10, 20`.
(b) For every `j` and every draw, `‖what_is_left‖` at `p + 1` features is at most that at `p` (relative tolerance
1e-6), for `p = j … 39`; count the violations (must be 0).
(c) For pure-noise labels and every draw, the squared length of the shortest weights that fit (from `pinv`) at
`p + 1` features is at most that at `p`, for `p = 40 … 127` (relative tolerance 1e-6); count the violations (must be
0).
(d) Parseval: for random weights the error over the clock of `Σ amplitude × weight × wave` is
`Σ (amplitude × weight)²` (relative gap under 1e-10), and at most `Σ weight²` with amplitudes `1 / f`.
(e) Spare features: with the features of index `1 … 40` at amplitudes `1 / f` and one spare feature for each of the 40
training places, `floor` in `{1e-4, 1e-2, 1}`: the shortest weights that fit (from `pinv` of the 40 by 80 matrix)
leave a training error under 1e-12 of the label energy, their wave part equals the ridge weights with the floor as
the decay (relative gap under 1e-6), and their squared length is the ridge loss over the floor (relative gap under
1e-6). Control: the ridge weights at a decay of twice the floor differ by more than 1e-3.

## Hypotheses (not proved; they can fail)

**P1. On a clock the best squeeze is near `√(n / 2)`, and the nearest distance at the best squeeze falls as the clock
grows.** Clocks `n = 101, 1009, 10007` (primes). The model is `raw_1` at the squeeze `s`; the squeezes are all of
`1 … 40` and about 30 more on a geometric grid up to `(n − 1) / 2`. For 2 000 random targets as in C7, the mean
nearest Euclidean distance (and beside it the mean vertical error at the place nearest in `x`) is measured at every
squeeze. Prediction: (a) for each clock the squeeze with the smallest mean distance is between `√(n / 2) / 3` and
`3 × √(n / 2)`; (b) the smallest mean distance at `n = 101` is between 5 and 20 times that at `n = 10007` (the bound
gives `√(10007 / 101) = 9.95`); (c) at the largest squeeze measured the mean distance is at least 3 times the smallest,
for every clock. Each part is reported as held or failed, and the whole as held only if all three hold.

**P2. The test error itself peaks at the threshold.** 40 random training places, labels = a clean target (the waves of
index 1 to 5 with the coefficients `1, −0.8, 0.6, −0.4, 0.2`) plus noise of standard deviation 0.5; least squares for
`p ≤ 40` features and the shortest weights that fit for `p > 40`, `p = 1 … 128`; 200 draws of places and noise; the
test error is the mean over the whole clock against the clean target. Two settings: amplitudes 1 and amplitudes
`1 / f`. The noise part (the fit of the noise alone) and the clean part (the fit of the clean labels alone) are
reported apart. Prediction, for both settings: (a) the median test error is largest at a `p` in `[38, 42]`; (b) the
median at `p = 128` is at most one tenth of the median at the peak. For the amplitudes `1 / f` only, which no theorem
covers past the threshold: (c) the median noise part does not rise by more than 5% at any step from `p = 40` to
`p = 128`.

**P3. With spare features there is a best floor inside the range.** The setting of C21(e) (40 training places, the
features of index `1 … 40` at amplitudes `1 / f`, one spare feature for each training place), the labels of P2, 200
draws, `floor` in `{1e-6, 1e-5, 1e-4, 1e-3, 1e-2, 1e-1, 1, 10, 100}`. The test error is the mean over the 217 places
that are not training places. Prediction: (a) the training error is zero at every floor (under 1e-6 of the label
energy); (b) the floor with the smallest median test error is not the first and not the last of the list; (c) at that
floor the median test error is at most one tenth of the median at `floor = 1e-6`.

**P4. On part of the clock the squeezed model still learns the target sooner.** As C14, but the training set is 128
random places (one draw), so the directions are no longer the features. Features of index `1 … 64`, amplitudes
`1 / f`, the target `wave_24`, the learning rate `0.9 / largest strength` of each model. Prediction: the number of
steps until the training loss is under 1% of its start is between 16 and 256 times larger at the squeeze 1 than at
the squeeze 8 (the strengths on the whole clock differ by 64). Runs stop at 200 000 steps; a run that has not reached
1% by then is reported as "not reached" and the hypothesis as not testable.

## Reported with no prediction

- The rank and the condition number of the raw waves, and the largest overlap between two raw waves of the same stack
  (frequencies 1, 2, 4, …, 128) before the norm.
- For P1, the mean distance at every squeeze and every clock.
- For P2, the `p` of the lowest median test error before the threshold and after it.
- The run time.
