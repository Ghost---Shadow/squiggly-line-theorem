# Predictions: the signed field and the whole trace

Written on 23 Dec 2026, before the cell was run. The claims are theorems, so these checks test that the
code matches the statements. One seed each.

1. 4000 random pairs of points round the line y = sin(3x): |change of the signed field| / distance at most 1 + 1e-6.
2. 40 rays: no travelled length ever passes the first hit (found by a fine search) by more than 1e-6.
3. After 200 steps every ray that hits is within 1e-3 of its first hit, unless it grazes the line.

## Result

All three held: largest change per unit moved 0.999999; no trace passed its first hit (largest travelled length minus first hit -3.5e-8); largest distance left after 200 steps 1.0e-5.
One change of procedure after the first run stopped with an error, thresholds unchanged: each step uses the signed field, not the unsigned distance, because the unsigned distance grows again after a rounding error carries a ray below the line.
