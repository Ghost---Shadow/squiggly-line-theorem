# Predictions: the bump table

Written on 23 Dec 2026, before the cell was run. The claims are theorems, so these checks test that the
code matches the statements. One seed each.

1. 300 random ridge fits: length of heights over (length of labels / ridge) at most 1 + 1e-9.
2. 100 random ridge fits: the miss at a left-out point, from a refit, matches height / inverse entry within 1e-6 relative.
3. Steepest slope of the unit bump on a grid of step 1e-5 is within 1e-6 of exp(-1/2) = 0.606531.

## Result

All three held. Largest ratio 0.992; largest leave-one-out mismatch 8.0e-13 (relative); steepest slope 0.6065307.
