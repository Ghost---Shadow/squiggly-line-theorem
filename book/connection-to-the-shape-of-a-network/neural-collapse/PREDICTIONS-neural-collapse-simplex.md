# Predictions: the simplex

Written on 23 Dec 2026, before the cell was run. The claims are theorems, so these checks test that the
code matches the statements. One seed each.

1. For K = 2 to 12 the built simplex has every overlap within 1e-12 of -1/(K-1), and rank K - 1.
2. 2000 random sets of K unit arrows in 1 to 20 dimensions: the closest pair is never farther than sqrt(2K/(K-1)).

## Result

Both held: largest overlap error 2.2e-16, rank K - 1 for every K; no random set beat the margin (largest ratio 1.0, at K = 2).
