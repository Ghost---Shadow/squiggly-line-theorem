# Follow-up prediction: one new theorem

Written before the run that adds this check. The first predictions file is not
changed, and its verdicts stand.

The theorem `with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`
was added to `ComputeBudget.lean` after the first run.

| check | number computed | passes if | control, which must fail |
|---|---|---|---|
| T11 | for 500 draws of positive A, B, a, b (powers from 0.2 to 2) and a budget from 1e2 to 1e10: the split with `a u = b v`, against 2000 other splits of the same budget | no other split is smaller by more than a relative 1e-12 | the equal-terms split `u = v`, with a = 1 and b = 0.3 on 200 draws: on every draw some split of the same budget is smaller by more than 1% |

From the formula, not measured. One seed.

## 22 Dec 2026, second addition: the closed form

Written before the run that adds this check. The theorem
`the_best_split_of_a_budget_in_closed_form` was added to `ComputeBudget.lean`
after the run of T11.

| check | number computed | passes if | control, which must fail |
|---|---|---|---|
| T12 | the formula `(a A M^b / (b B)) ^ (1/(a+b))` against the minimiser found by numerical search along the budget, powers (1, 1), (1, 0.3) and (0.34, 0.28), 17 budgets from 1e2 to 1e10, A = 2, B = 8; and on 500 random draws of A, B, a, b, M the identities `N × D = M` and `a u = b v` | formula within a relative 1e-4 of the search at every point; both identities within a relative 1e-10 | the formula with the powers swapped in front (`b A / (a B)`), powers (1, 0.3): differs from the search by more than 10% at every budget |

From the formula and a numerical search, not measured. One seed.
