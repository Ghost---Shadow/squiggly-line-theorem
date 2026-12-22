# Predictions for the compute budget page

Written before the first run of `compute_budget.ipynb`. Not edited after it.

Names: `N` is the parameter count, `D` the data count, `budget = N × D`,
`u = A / N^a` is the model term, `v = B / D^b` the data term.

## Part 1: one check for each theorem (from the formula, not measured)

Random draws use one seed. "rel" is a relative tolerance.

| check | theorem | number computed | passes if | control, which must fail |
|---|---|---|---|---|
| T1 | `chinchilla_optimal` | floor plus loss of the balanced split against 2000 other splits of the same budget, 200 draws of A, B, budget | no other split is smaller by more than rel 1e-12 | the floor is given a part that depends on the split (`0.5 × (u + v)` removed from large N): some split beats the balanced one |
| T2 | `balanced_is_optimal_for_any_common_power` | the same with powers 0.3, 0.5, 1, 2 | as T1 | powers 1 and 0.3, balanced split `u = v`: some split beats it |
| T3 | `balanced_is_optimal` | the same with power 1 | as T1 | negative A and B (hypothesis broken): some split is smaller |
| T4 | `sum_with_fixed_product_is_at_least_twice_the_root` | `(u + v)² − 4AB / budget` on 1e5 draws with any signs | never below −1e-12 × scale | factor 5 in place of 4: broken |
| T5 | `balanced_split_loss_squared` | `(u + v)²` against `4AB / budget` at balanced splits | rel 1e-12 | the split with N doubled and D halved differs by more than rel 0.1 |
| T6 | `balanced_split_has_a_fixed_ratio` | `N / D` at the numerically found best split, budgets 1e2 to 1e12, powers 1 | equals `A / B` to rel 1e-4 | powers 0.34, 0.28: the ratio changes by more than a factor 2 over those budgets |
| T7 | `balanced_split_scales_together` | `u / v` after scaling both counts by 0.01 to 100 | 1 to rel 1e-12 | powers 0.34, 0.28: moves from 1 by more than 0.1 |
| T8 | `with_unequal_powers_…_ratio_of_the_powers` | the best split of a budget by numerical search, 200 draws of A, B, a, b, budget; `a u / (b v)` there; the bound | ratio 1 to rel 1e-4; `u + v` never below the bound (rel 1e-12) | the equal-terms split `u = v` with a = 2 b: loses more than 1% to the best |
| T9 | `the_budget_fixes_a_product_of_powers_of_the_two_terms` | `u^b v^a` against `A^b B^a / budget^(ab)` | rel 1e-10 | `u^a v^b` (powers the wrong way round) varies along one budget by more than rel 0.1 |
| T10 | `gibbs` | average log-loss minus entropy, 1e4 draws, 8 outcomes | never below −1e-12 | a "model" whose probabilities add to 1.5: some draw goes below |

## Part 2: a measured sweep

Model: ridge regression on `N` random ReLU features. Target: a fixed sum of
20 tanh units on 6 inputs, scaled to variance 1. Training labels carry
Gaussian noise of standard deviation 0.2. The ridge penalty is chosen on a
separate noisy validation set. The excess loss is the mean squared error
against the noise-free target on 4000 fresh points, so the floor is known and
removed. Grid: `N` = 8, 16, …, 2048; `D` = 64, 128, …, 8192. 5 seeds; the
value of a cell is the geometric mean over seeds. The loss is a vertical
error; no nearest distance is used on this page.

The form `u + v` is fitted by least squares on the logarithm of the excess,
**only on cells with budget ≤ 2^17**. The held-out budgets are 2^18, 2^19,
2^20 and 2^21. "Predicted split" is the `N` with `a u = b v` under the fitted
form, clipped to the range of `N` that the grid has on that budget.

- **H1 (the form fits).** On the fitting cells the median relative error of
  the fitted excess is at most 0.20, and on the held-out cells (all cells with
  budget > 2^17) at most 0.30. Control: the one-term form `C / budget^c`,
  fitted the same way, has a median relative error at least twice as large on
  the fitting cells.
- **H2 (the split is where the theorem says).** On at least 3 of the 4
  held-out budgets the sweep's best `N` is within a factor of 2 of the
  predicted `N` (one grid step).
- **H3 (it costs little).** On at least 3 of the 4 held-out budgets the excess
  at the grid cell nearest the predicted split is within 10% of the best
  excess on that budget. Control: the cell 4 grid steps (a factor 16 in `N`)
  away, on whichever side the grid has, is **not** within 10% on at least 3
  of the 4.
- **H4 (unequal powers matter).** The fitted powers differ, and the summed
  regret over the held-out budgets of the rule `a u = b v` is no larger than
  that of the equal-terms rule `u = v`.
- **H5 (how the best split grows).** The fitted slope of `log(best N)` against
  `log(budget)`, over budgets 2^14 to 2^21, is within 0.15 of `b / (a + b)`
  from the fit.

H2 and H3 are the test of the page's claim. If H1 fails, H2 to H5 are still
reported, and the form is said not to fit this sweep.
