# Predictions for the amplification notebook

Written on 8 Dec 2026 by the manager session, **before** `amplification.ipynb` exists and before
any run. The claims are those of
[`book/notes/connections/amplification.md`](../../book/notes/connections/amplification.md) and
[`Amplification.lean`](../../lean/SquigglyLine/Connections/Amplification.lean). The bounds below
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
