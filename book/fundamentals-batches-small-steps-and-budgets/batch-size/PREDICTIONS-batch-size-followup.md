# Predictions for Batch size and learning rate, follow-up

Written before the run that first computes these checks. Two theorems were added to `BatchSize.lean`
after the first run. `PREDICTIONS-batch-size.md` is unchanged and its verdicts stand.

Random Gaussian batches, 6 weights, 5 examples a batch, features divided by √5, one seed.
`‖A‖` is the operator norm (largest singular value) of a batch's features.

| # | Theorem | Number computed | Passes if | Control, which must fail |
|---|---|---|---|---|
| T6 | `two_small_steps_are_within_the_step_size_squared_of_one_big_step` | gap between two steps and one big step, divided by `rate² ‖A₂‖² ‖first push‖`, on 2000 problems: rates log-uniform in 0.001 to 0.5, batch two's features multiplied by a factor log-uniform in 1/3 to 3 | the ratio is never above 1 + 1e-9 | the same bound with `‖A₁‖²` in place of `‖A₂‖²` is broken on at least 1 problem in 100 |
| T6b | the same, is the bound reachable? | batch one is a single example along the strongest direction of batch two; 200 problems, rate 0.1 | the ratio is within 1e-9 of 1 | none (part of T6) |
| T7 | `three_small_steps_equal_one_big_step_for_separate_batches` | batches on weights 1 and 2, 3 and 4, 5 and 6; rate 0.3, 200 problems; relative gap to one big step | at most 1e-12 | three controls, one for each hypothesis: add `overlap` times an earlier batch's features to a later batch (one to two, one to three, two to three); each median relative gap has log-log slope against `overlap` (1e-4 to 1e-2) in [0.95, 1.05] |

How tight the bound is on random problems (median and largest ratio) is reported, with no threshold.
