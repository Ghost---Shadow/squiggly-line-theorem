# Predictions for the amplification notebook

Written on 8 Dec 2026 by the manager session, **before** `../../book/connection-to-double-descent/amplification/amplification.ipynb` exists and before
any run. The claims are those of
[`book/connection-to-double-descent/amplification/README.md`](../../book/connection-to-double-descent/amplification/README.md) and
[`Amplification.lean`](../../book/connection-to-double-descent/amplification/Amplification.lean). The bounds below
are fixed here and are not moved after the run. A prediction that fails is reported as failed.

## Setup

- **The step, with a dial.** States are numbers from 0 to 1. The step is the tent scaled to
  slope limit `L`: `step(x) = (L / 2) × (1 − |2x − 1|)`. For `L = 2` it is the tent of the book.
  Dial values: `L` in `{0.5, 0.8, 1.6, 2.0}`.
- **Amplify:** apply the current policy 5 times.
- **Distill:** fit a student with one hidden layer of 64 ReLU units and an output bias to the
  amplified policy on 4096 evenly spaced states, squared error, Adam, learning rate `0.003`,
  4000 full-batch steps, 3 seeds. The same budget for every dial value and every round.
- **The loop:** round 1 distils `step^5`. Round `t + 1` distils the round-`t` student applied 5
  times (the student's output is clipped to `[0, 1]` before it is used as a state). 4 rounds.
- **Errors** are mean absolute errors on a test grid of 20,001 states (fine enough for the
  steepest target that is measured exactly, `step^25` at `L = 2` is not: see Q4). Report the
  largest error next to every mean.
- **Turns** of a curve: the number of strict local maxima on the test grid.

## Checks (cannot fail unless the code is wrong; not evidence)

- **C1.** For `L = 2`, `step^5` has 16 local maxima and slope 32 between them
  (`tent_layers_zigzag_on_the_grid`).
- **C2.** Statement 2: distil **one** step (not five) at each `L`, measure
  `ε = largest |student − step|`, then use the student 5 times: the largest
  `|student^5 − step^5|` is at most `ε × (1 + L + L² + L³ + L⁴)`.

## Q1. Shrinking steps are easy and stay easy

For `L = 0.5` and `L = 0.8`: the round-1 target has at most 1 turn; the distillation error
(student against its own target) is below `0.005` in every one of the 4 rounds, on the mean of
the seeds.

## Q2. Folding steps are hard for the same student

The round-1 distillation error at `L = 2.0` is more than 10 times that at `L = 0.5`, and at
`L = 1.6` more than 3 times, on the mean of the seeds.

## Q3. Width is what runs out (L = 2, round 1 only)

Students of width 8, 16, 32, 64, 128, 256, same training budget, target `step^5` (16 teeth;
Statement 5 says at least 31 units are needed to stay within one half at the grid). The error at
width 16 is more than 3 times the error at width 256. Also report, for each width, the share of
the 33 grid points `i / 32` at which the student is within one half of the target: it must be
below 1 for widths 8 and 16 (**this part is the theorem and is a check**).
Stop rule: if the error at width 256 is not below one third of the error at width 16, then
training, not width, is what limits this student, and the page says so.

## Q4. The loop does not follow the true amplified policy when steps fold

At `L = 2`, the true policy after two rounds is `step^25`, which has `2^24` teeth and cannot be
drawn on any grid here; its value at a uniformly drawn state is uniformly spread over `[0, 1]`
(**recalled**: the tent map keeps the uniform distribution), so any fixed curve has mean absolute
error at least about `0.25` against it. This is not measured. What is measured: the turns of the
loop's own target at each round (the student applied 5 times). Prediction: at `L = 2` the turns
of the round-2, round-3 and round-4 targets are each **below 16 × 16 = 256**, far below the
`2^24` and more of the true policy: the loop falls off the true amplified policy after one
round, because the student could not draw it. At `L = 0.5` the loop's target and the true
`step^(5^t)` agree within `0.005` at every round.
Stop rule: if the turns at `L = 2` reach 256 or more in any round, the student is drawing more
folds than predicted and the "runs out of room" picture is wrong for this student.

## Reported without a prediction

The fixed point the loop reaches at each `L`: the round-4 student, drawn, and how much it
changes from round 3 to round 4.

## Verdict (8 Dec 2026, after the run)

From `../../book/connection-to-double-descent/amplification/amplification.ipynb` and `results/amplification.json`. Nothing above was changed after the
run.

| item | measured | verdict |
|---|---|---|
| C1 | `step^5` at `L = 2`: 16 maxima, slope 32 | pass |
| C2 | largest error over bound 0.851 in 12 runs | pass |
| Q1 shrinking steps | 1 turn; errors at most `1.8e-4` in every round | holds |
| Q2 folding steps | round-1 error 0.248 at `L = 2` and 0.104 at `L = 1.6`, against `4.1e-5` at `L = 0.5` | holds |
| Q3 width | error 0.250 at width 16 and 0.227 at width 256, ratio 1.10 (predicted above 3); the theorem part passes | **fails** (stop rule) |
| Q4 the loop's targets | turn counts of 1389 to 2842 in rounds 2 to 4 at `L = 2` (predicted below 256) | **fails** (stop rule) |

**Q3 failed, and its stop rule says what to conclude:** training, not width, limits this student.
A student of width 256 has eight times the 31 units that Statement 5 asks for, and after 4000
steps it is still no better than the constant 0.5 (error about 0.25). The width bound is a floor
that gradient descent did not get near.

**Q4 failed as written, and the measure was badly chosen.** The figure of the loop's targets
shows what happened at `L = 2`: after round 1 the student is the flat line 0.5, and so is every
later target. The turn count of a flat line is rounding noise, a few thousand "maxima" of size
about `1e-16`. So the counts are above 256 while the curve has no folds at all. The prediction's
words fail; what it was meant to test, that the loop leaves the true amplified policy after one
round, is what the figure shows, but that was not the stated test and is not claimed as a
success. A turn count needs a size threshold. The `L = 0.5` half of Q4 holds but is nearly empty:
the true policy is below `1.5e-8` from round 2, so any target near zero agrees.

The seeds disagree at `L = 2` in round 2 (4, 7 and 1389 counted turns), for the same reason.
