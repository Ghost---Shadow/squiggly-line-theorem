# Follow-up predictions for `tent_clock.ipynb`

Written on 22 Dec 2026, after the first run of the notebook and before the second. This file is not edited after the
second run. The first file, [`PREDICTIONS-tent-clock.md`](PREDICTIONS-tent-clock.md), is left as it was.

## What the first run found

Every wave of the first model was even: `wave(place) = wave(n − place)`, because `TENT(x) = TENT(1 − x)`. So that model
could not tell a place from its mirror place. In 196 of 200 draws of 40 training places, two of the places were
mirror places of each other, and the 40 rows of features had a rank below 40 (the smallest 31, the median 37). The
checks C21 (a), (b) and (c) failed for that reason, and the test error of P2 peaked at 37 features, not in
`[38, 42]`. This was an error in the design of the model, and the run caught it.

Three more things in the first file were errors of its wording, not of the model:

- C2: the control (a clock of 255 places, the squeeze 3) differed by 1.9e-4 where more than 1e-3 was asked. The model
  of that check is smooth, and a smooth model read at every third place looks nearly as it did.
- C20: the weight decay was not rescaled. The theorem rescales the weight, so the decay on the inner weight is
  `scale²` times the decay.
- P2 and P3: the clean target had a root mean square of 0.0925 against a noise of 0.5, so there was almost nothing
  to learn.

P1 failed in two of its three parts and is not run again. P3, P4 and the other checks held. All of that is reported
on the page as it came out.

## The model, corrected

Each wave now comes in two phases, like a cosine and a sine:

- `raw_{f, 0}(place) = TENT(frac(f × place / n))` and `raw_{f, 1}(place) = TENT(frac(f × place / n + 1/4))`, for
  `f = 1 … 128`. That is 256 raw waves on 257 places.
- The order of the features is `(1, 0), (1, 1), (2, 0), (2, 1), …`. "The first `p` features" means this order.
- Norm: all 256, each minus its mean over the clock, are made orthonormal over the clock by symmetric whitening, as
  before. The notebook reports the rank and the condition number.
- Amplitudes: both phases of the frequency `f` have the amplitude `1 / f`.
- The theorem that the second phase is for is `a_wave_in_two_phases_tells_every_place_of_the_circle_apart` in
  [`TentClock.lean`](TentClock.lean), written after the first run.

Everything else (the clock of 257 places, the squeeze, the trained part, the spare features, the seed 0) is as in
the first file.

## Checks

**C22 (new). Two phases tell the places apart.** (a) On 10 001 evenly spaced `x` in `[0, 1)`, the pairs
`(TENT(x), TENT(frac(x + 1/4)))` of two different `x` are never the same pair: the smallest distance between the
pairs of two different grid points is above 1e-5 (the grid spacing is 1e-4 and the slope is 2). Control: the values `TENT(x)` alone are not distinct (the
smallest distance between the values of two different grid points is under 1e-12). (b) For 200 draws of 40 training
places, the 40 by 256 matrix of features has the rank 40 in every draw. Control: with the first phase only, the rank
is below 40 in at least 150 of the 200 draws (the first run had 196).

**C2, with a control that can fail.** As in the first file, with the corrected model. Control: a model that is a
table of standard normal numbers (not smooth) on a clock of 255 places has a summed loss at the squeeze 3 that
differs from the squeeze 1 by more than 1e-2 (relative).

**C3, with a sign.** `wave_{f, phase}(s × place)` is plus or minus `wave_{g, phase}(place)`, where `g` is
`s × f mod n` folded into `1 … 128`; the minus can occur only for the second phase and only when the fold happens
(largest gap under 1e-9, over all `f`, both phases, and `s = 2, 3, 8, 100`). Control as in the first file.

**C11 to C19, on the corrected model.** As in the first file, with "features of index `1 … 32`" read as the
frequencies 1 to 32 in both phases (64 features). The thresholds are unchanged.

**C14 and P4.** As in the first file, with the frequencies 1 to 64 in both phases (128 features) and the target
`wave_{24, 0}`. The thresholds are unchanged: C14 within 1 step of the formula and a ratio between 55 and 75; P4 a
ratio between 16 and 256.

**C20, with the decay rescaled.** As in the first file, and the decay of the rescaled model is 25 times the decay
(`scale² × decay` on the inner weight). The predictions on the training set after 1, 10 and 100 steps equal those of
the model before the change (gap under 1e-9, relative to the labels). Controls: with the decay left at its old
value the gap is above 1e-3; with the learning rate left unchanged the run diverges or differs by more than 1e-3.

**C21, on the corrected model.** 40 random training places, the first `p` features, 200 draws.
(a) and (b) as in the first file, with amplitudes 1.
(c) as in the first file, for `p = 40 … 255`, with the shortest weights from `numpy.linalg.pinv` with
`rcond = 1e-10`.
(d) and (e) as in the first file; (e) with the frequencies 1 to 20 in both phases (40 features).
The tolerances are unchanged.

## Hypotheses

**P2, on the corrected model with a target that can be learned.** As in the first file, with: the first `p` features
for `p = 1 … 256`; the clean target `√257 × (1, −0.8, 0.6, −0.4, 0.2)` on the first five features (a root mean
square of 1.48 over the clock, against the noise 0.5). Prediction, for both settings (amplitudes 1 and amplitudes
`1 / f`): (a) the median test error is largest at a `p` in `[38, 42]`; (b) the median at `p = 256` is at most one
tenth of the median at the peak. For the amplitudes `1 / f` only: (c) the median noise part does not rise by more
than 5% at any step from `p = 40` to `p = 256`. And, for both settings: (d) before the threshold the lowest median
test error is at a `p` between 5 and 15 (the target needs five features).

**P3, with the same target.** As in the first file, with the features of C21 (e) and the target of P2 above. The
three parts and their thresholds are unchanged.

## Reported with no prediction

- The numbers of the first run for C2 (control), C20, C21 (a) to (c) and P2, kept in the results file under the key
  `first_run_one_phase`, and a short section of the notebook that shows the first model again: the evenness, the
  ranks of the 200 draws, and where its test error peaked.
- The rank and the condition number of the 256 raw waves.
- For P2, the lowest median test error after the threshold, and its `p`.
