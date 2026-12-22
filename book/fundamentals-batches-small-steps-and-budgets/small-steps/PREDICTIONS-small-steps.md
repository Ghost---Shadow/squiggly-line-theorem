# Predictions for Many small steps

Written before the first run of `small_steps.ipynb`. Not edited after it. "Loss" below is the
share of the light that is lost, `1 − share kept`, unless said otherwise.

## One check for each theorem

| # | Theorem | Number computed | Passes if | Control, which must fail |
|---|---|---|---|---|
| T1 | `any_turn_in_enough_plates_keeps_almost_everything` | `cos(angle / N)^N − (1 − angle² / (2N))` for angles π/2, π, 2π, 4π, −3 and every allowed `N` up to 4096 | smallest value ≥ −1e-12 | the tighter bound `1 − angle² / (4N)` is broken at some `N` for every angle |
| T2 | `quarter_turn_arrives` | 2 by 2 plate matrices run for `N` = 2 to 4096: the across part of the light out, and its length minus `1 − π² / (8N)` | across part ≤ 1e-9 in size, and length − bound ≥ −1e-12 | `N` plates all at 90° (no gradual turn) break the bound at `N` = 64 |
| T3 | `small_steps_keep` | `keep(D/N)^N − (1 − c D² / N)` for `keep` = `1 − c s²`, `cos(s√(2c))` and `exp(−c s²)`, `c` = 3, `D` = 2, allowed `N` up to 4096 | smallest value ≥ −1e-12 | (a) `keep = 1 − c|s|` breaks the bound at `N` = 1000; (b) `c (D/N)² = 4` with `N` = 3 breaks it |
| T4 | `square_law_cost_shrinks_with_step_count` | `c s²` added up in a loop over `N` = 1 to 10 000 steps, against `c D² / N` | relative gap ≤ 1e-10 | steps of cost `c s³` do not match `c D² / N` at `N` = 100 |
| T5 | `proportional_cost_does_not_shrink` | `c s` added up in a loop, against `c D` | relative gap ≤ 1e-10 | steps of cost `c s²` do not match `c D` at `N` = 100 |
| T6 | `more_plates_never_hurt` | `cos(turn/2)^(2N) − cos(turn)^N`, turns in [−π/2, π/2], `N` = 1 to 50 | smallest value ≥ −1e-12 | a turn of 2 radians with `N` = 2 (cosine below zero) gives a negative value |
| T7 | `one_plate_keeps_at_most_two_half_plates` | `cos(turn/2)² − cos(turn)`, turns in [−10, 10] | smallest value ≥ −1e-12 | the reverse inequality is broken |
| T8 | `equal_turns_keep_the_most` | `cos(mean turn)^N − product of cos(turn)` over 20 000 random splits, `N` = 2 to 8, turns in [−π/2, π/2] | smallest value ≥ −1e-12 | turns (π, π, 0) give a negative value |

## Claims the page argues or recollects

**H0. "N small steps cost 1 / N of one big one", for the plates.** For a quarter turn the loss of
one plate is 1. Prediction: `N × loss(N) / loss(1)` at `N` = 4096 is within 1 percent of
π²/8 = 1.2337, so it is more than 20 percent away from 1. The "1 / N" sentence is exact for the
summed square cost and not for the light lost. Control: the summed square cost gives 1.0000.

**H1. A denoising step has a square-law error.** Data: two points at ±1 blurred with width 0.2.
Noise added with standard deviation `sigma`. The denoiser is exact. One Euler step of the
probability flow from `sigma` = 1 down by `s` = 0.2, 0.1, 0.05, 0.025, 0.0125: the fitted slope
of the mean error against `s` is between 1.8 and 2.2. From `sigma` = 2 to 0.2 in `N` = 16 to 1024
equal steps: the fitted slope of the end error against `N` is between −1.2 and −0.8. Control: the
velocity is wrong by a constant 0.2. The one-step slope must be below 1.5 and the end-error slope
above −0.3.

**H2. A system moved slowly has an error of second order in the speed.** A particle runs down a
well `gap² / 2 + gap⁴ / 4` whose centre moves a distance 1 in time `T` = 8 to 256. At the end:
the fitted slope of the lag (a distance) against speed is between 0.9 and 1.1, and that of the
height in the well (the loss) is between 1.8 and 2.2. So "second order" holds for the loss and
not for the lag. Control: a flat-bottomed well `gap⁴ / 4`; the loss slope must be below 1.6.

**H3. The cost of a nearby task is second order in how far the task moved.** A tanh network with
one hidden layer of 16 units is fitted to `sin(3x + 0.7)` on [−1, 1]. It is scored, without
retraining, on `sin(3x + 0.7 + shift)`, shifts 0.02 to 0.5. The fitted slope of the change of loss
against shift is between 1.8 and 2.2. Control: a network with 1 unit, which fits badly; its slope
must be below 1.5. One seed.

**H4. Warm-up lets you use a larger learning rate.** The same kind of network (16 units), full-batch
gradient descent, 500 steps, rates on a grid of 30 from 0.02 to 5 (geometric). A rate "survives" if
the loss stays finite and ends below a tenth of its start. Linear warm-up over the first 100
steps. Prediction: the median over 5 seeds of (largest surviving rate with warm-up) / (without) is
at least 1.5. Control: a model linear in its weights, whose sharpness cannot change; there the
ratio must be below 1.2.

## Stop rule

One run of the notebook. If a check fails it is reported as failed and no threshold changes. A
changed design gets a second predictions file.
