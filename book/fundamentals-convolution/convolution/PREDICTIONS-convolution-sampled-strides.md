# Predictions: strides on whole-number positions

Written on 23 Dec 2026, before the cell was run. The claims are theorems, so these checks test that the
code matches the statements. One seed each.

Signal sin(2 pi x + phase), samples 1/1024 apart, strides 0 to 10, 200 random data points per stride with labels in [-1, 1].
1. No distance to the samples exceeds 0.5 / 2^k + (1/2048) sqrt(1 + (2 pi 2^k)^2).
2. At 10 strides (a whole period per stride) no distance is below |label - sin(phase)|.

## Result

Both held: largest distance over bound between 0.58 and 0.88 for strides 0 to 10; at 10 strides the smallest distance minus the gap to the flat line was 2.2e-12, not negative.
