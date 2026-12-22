# Follow-up predictions for Many small steps

Written before the run that adds these checks. The first file,
[`PREDICTIONS-small-steps.md`](PREDICTIONS-small-steps.md), is unchanged and its verdicts stand.
Three theorems were added to Lean after that run.

| # | Theorem | Number computed | Passes if | Control, which must fail |
|---|---|---|---|---|
| T9 | `equal_steps_are_the_cheapest_way_to_cut_a_distance_under_a_square_law_cost` | `c Σ s² − c D² / N` over 20 000 random step lists of 2 to 20 steps, steps of either sign, `c` = 3, `D` their sum | smallest value ≥ −1e-10, and equal steps give a value of at most 1e-12 in size | with a cost `c √|s|`, some list is cheaper than equal steps over the same distance |
| T10 | `with_a_price_for_each_step_the_total_is_least_when_the_price_equals_the_cost` | `price × N + c D² / N − 2 |D| √(c × price)` for `c` = 3, `D` = 2, prices 0.001, 0.01, 0.1, on 200 000 real `N` from 0.1 to 1000 | smallest value ≥ −1e-10; the grid minimiser is within 0.1 percent of `D √(c / price)`; at that `N` the two parts and the floor agree to a relative 1e-10; the best whole number is one of its two neighbours | the floor with 2.1 in place of 2 is broken at every price; with `c` and `price` both negative the inequality is broken |
| T11 | `steps_lose_at_most_the_number_of_steps_times_the_loss_of_one` | `kept^N − (1 − N × loss)` for 20 000 random draws, loss in [−0.01, 1], kept at or above `1 − loss`, `N` 1 to 200; and for `kept` = `1 − c|s|^p` with `p` = 0.5, 1, 1.5, 2, 3, `c` = 3, `D` = 2, every `N` up to 4096 with `c (D/N)^p ≤ 1` | smallest value ≥ −1e-9 (relative to the size of the floor, when that exceeds 1) | (a) a step that keeps `1 − 2 × loss` breaks the floor `1 − N × loss`; (b) `loss` = 4 with `N` = 3 breaks it |

**H5. For a power law the floor's rate is the true rate.** A step keeps `exp(−c |s|^p)`, `c` = 3,
`D` = 2. The fitted slope of the share lost against `N`, over `N` from 1000 to 100 000, is within 0.05
of `1 − p` for `p` = 1.5, 2 and 3. Control: for `p` = 1 the share lost does not fall (slope within 0.05
of 0).
