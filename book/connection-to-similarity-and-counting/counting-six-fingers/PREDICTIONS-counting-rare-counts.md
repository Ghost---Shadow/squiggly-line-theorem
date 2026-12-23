# Predictions: rare counts and the smoothed step

Written on 23 Dec 2026, before the cell was run. The claims are theorems, so these checks test that the
code matches the statements. One seed each.

1. Nine fives and one six: the output at the six is below 5.5 at every noise level above 1/sqrt(2 ln 9) = 0.4771 and above 5.5 below it (grid of 2000 levels, none wrong).
2. Half way the output is 5 + 1/10 = 5.1 within 1e-12.
3. Smoothed step: exactly 1 crossing of output = input at smoothing 1.0 and 0.45, exactly 3 at 0.3 and 0.2 (the threshold is 1/sqrt(2 pi) = 0.3989).

## Result

All three held: crossing 0.47703, no level on the wrong side; half way 5.1; fixed points 1, 1, 3, 3 at smoothing 1.0, 0.45, 0.3, 0.2.
