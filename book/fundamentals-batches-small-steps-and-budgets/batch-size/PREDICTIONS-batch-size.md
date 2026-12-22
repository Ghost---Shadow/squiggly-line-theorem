# Predictions for Batch size and learning rate

Written before the first run of `batch_size.ipynb`. Not edited after it.

A "step" is one gradient step on squared error for one batch, `weights + rate × X'(y − X weights)`,
which is `TAKE_GRADIENT_STEP` in Lean. A "gap" is the Euclidean norm of the difference between two
weight vectors. "Relative residual" is the norm of (run minus formula) divided by the norm of the
whole step taken. Theorem checks use random Gaussian batches: 6 weights, 5 examples a batch,
features divided by √5, one seed.

## One check for each theorem

| # | Theorem | Number computed | Passes if | Control, which must fail |
|---|---|---|---|---|
| T1 | `linear_scaling_rule` | two steps at `rate / B` against the combined step at `2·rate / (2B)` minus the correction, 200 random problems, `B` = 5; and the gap without the correction over rates 1e-4 to 1e-1 | relative residual ≤ 1e-10, and the log-log slope of the gap is in [1.95, 2.05] | the big step at the **unscaled** rate `rate / (2B)`: its gap has slope in [0.95, 1.05] |
| T2 | `two_small_steps_against_one_big_step` | run gap against the formula's correction, 200 random problems, rates 0.01 to 0.5 | relative residual ≤ 1e-10 | the correction with the batches swapped (first batch looking at the second's push) leaves a relative residual above 1e-4 in the median |
| T3 | `three_small_steps_..._step_size_cubed` | on 50 random problems, rates 1e-3 to 1e-1: (a) three steps minus one big step, plus the pair terms, minus the cubed term; (b) the slope of the run gap; (c) the slope of the run gap with the three pair terms added back | (a) relative residual ≤ 1e-10; (b) slope in [1.95, 2.05]; (c) slope in [2.95, 3.05] | leaving out the pair term of batches two and three: the slope of what is left is in [1.95, 2.05], not 3 |
| T4 | `two_small_steps_equal_one_big_step_for_separate_batches` | batch one uses weights 1 to 3, batch two weights 4 to 6: gap at rate 0.3, 200 problems | relative gap ≤ 1e-12 | adding `overlap` times batch one's features to batch two's: the gap grows, with log-log slope against `overlap` (1e-4 to 1e-2) in [0.95, 1.05] |
| T5 | `step_too_large_grows_the_error` | error after 50 gradient steps on `strength·(w − 1)² / 2`, rate × strength on a grid from 0.05 to 3 | every point with rate × strength > 2.001 ends with a larger error than it started | points with rate × strength in [0.05, 1.999] must not all grow (none may) |

The three batch terms: the sizes of the formula's own terms scale as `rate²` and `rate³` by
construction, so only the slopes from the run, (b) and (c), count.

## Claims the page argues or recollects

**H1. The relative error of the rule grows in proportion to the rate.** Gap divided by the norm of
the big step, random problems of T1: log-log slope against the rate (1e-4 to 1e-2) in [0.95, 1.05].

**H2. The linear scaling rule works up to a batch size and then stops.** MNIST, a network
784-256-256-10 with ReLU, cross-entropy averaged over the batch, plain SGD, 4 passes over the data,
one seed. Batch sizes `B` = 32, 64, ..., 8192. Rate `base_rate × B / 32`. The rule **holds** at `B`
when the final loss on the whole training set is at most 1.2 times the final loss at `B` = 32 of the
same arm (a loss that is not finite does not hold). The **break batch** is the first `B` that does
not hold.

- H2a: with `base_rate` 0.05 the break batch exists and is in [256, 4096].
- H2b: with `base_rate` 0.0125 the break batch is at least twice that of H2a (or there is none).
- H2 control: with the rate **not** scaled (0.05 at every `B`) the break batch is at most 128.

**H3. A model with higher frequencies ties far-apart batches less.** Features
`cos(k x), sin(k x)`, `k` = 1 to `K`, divided by √K, so that every input has a feature vector of
length 1 whatever `K` is. Batch one is 5 inputs in [0, 1], batch two 5 inputs in [π, π + 1],
random labels, 100 draws. The size is the norm of the correction at rate 1. Prediction: the median
at `K` = 64 is at most 0.2 times the median at `K` = 1. Control: batch two has the **same** inputs
as batch one (new labels); the same ratio must stay above 0.2.

**H4. The noise of small batches goes as rate over batch size.** Linear regression with 4 weights
and 1000 examples whose labels carry noise, batches drawn at random with replacement. After a burn
in, measure the mean squared distance of the weights from the least squares solution. Rates 0.005,
0.01, 0.02; batch sizes 2, 4, 8, 16. Prediction: the log-log slope of that distance against
`rate / B`, over all 12 runs, is in [0.9, 1.1], and runs with equal `rate / B` agree within 25
percent. Control: against the rate alone (same 12 runs) the values at one rate differ by more than
a factor of 4. One seed.
