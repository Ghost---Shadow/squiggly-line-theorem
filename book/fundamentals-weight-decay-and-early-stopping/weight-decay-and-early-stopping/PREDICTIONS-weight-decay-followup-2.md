# Second follow-up: the factor of two, written before its run

Written 23 Dec 2026, after the Lean theorem
`early_stopping_learns_at_most_twice_what_its_matching_weight_decay_learns` was added and before
any measurement of it. The earlier prediction files are unchanged.

- **C17.** Gradient descent run on one direction, `r` = learning rate × strength, 4000 rates on a
  log scale from 1e-4 to 1, 1 to 2000 steps. Ratio = learned share of stopping / learned share of
  the matching decay `t r / (1 + t r)`. Predicted: never below 1 − 1e-9, never above 2 + 1e-9; the
  largest is 2, at r = 1 and one step; over rates at most 0.1 the largest is between 1.29 and 1.36.
- **C17 control.** At r = 1.9 (above 1) the ratio is above 2 at some step count: 2.9 at one step.
