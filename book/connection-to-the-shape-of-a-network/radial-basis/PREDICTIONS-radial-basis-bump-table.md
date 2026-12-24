# Predictions: the bump table

Written on 23 Dec 2026, before the cell was run. The claims are theorems, so these checks test that the
code matches the statements. One seed each.

1. 300 random ridge fits: length of heights over (length of labels / ridge) at most 1 + 1e-9.
2. 100 random ridge fits: the miss at a left-out point, from a refit, matches height / inverse entry within 1e-6 relative.
3. Steepest slope of the unit bump on a grid of step 1e-5 is within 1e-6 of exp(-1/2) = 0.606531.

## Result

All three held. Largest ratio 0.992; largest leave-one-out mismatch 8.0e-13 (relative); steepest slope 0.6065307.

## A picture for the two theorems without one (written before the run)

Twelve inputs spaced 1 apart, widths 0.2 to 10. Predictions: (a) the computed smallest eigenvalue of the
bump table is above zero and well above rounding for widths up to 1; (b) at width 10 it is below 1e-13 in
size, although the theorem says the exact one is positive; (c) refit misses and height over inverse entry
agree to 1e-6 relative at width 0.6 with ridge 0.01. The picture is a check of the code against theorems,
not evidence for them.

Result: all three held. Least eigenvalue up to width 1 was 0.054; at width 10 the computed one was -1.8e-16; the largest relative mismatch was 1.1e-15.
