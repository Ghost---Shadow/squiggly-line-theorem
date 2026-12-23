# Predictions: the terms of five batches

Written on 23 Dec 2026, before the cells that draw these figures were run. One seed, CPU (numpy only).
The theorems are proved in Lean; these runs draw them and check that the computation and the statement agree.

A linear model with 6 weights and five batches of 4 random examples, one step on each.

- A1. The start plus one term for every increasing list of batches equals the weights after the five steps within `1e-10` (31 lists).
- A2. The length of the sum of the terms of lists of length `k` grows with the rate with a log-log slope within 0.05 of `k`, for `k` from 1 to 5, at rates from `1e-4` to `1e-2`.
