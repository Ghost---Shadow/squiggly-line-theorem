# Predictions: the tent loop as an instance of the theorem for any function

Written before the run. Not edited after it. CPU, seed 41. Loops T = 1..10.
Tent wave: period 1, value `2f` for `f ≤ 1/2` and `2 - 2f` after, `f` the fractional part.

1. **The loop is the squeezed tent wave** (`the_tent_loop_is_a_draw_of_the_squeezed_tent_wave`). Largest gap
   between `T` loops and `wave(2^(T-1) x)`, on a grid of 2^16 + 1 points and 5000 random points of [0, 1], at
   most 1e-12. Control: `wave(2^T x)`: largest gap above 0.5 for every T.
2. **Nearest distance** (`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`). 500 data
   points uniform in the unit square, grid search: largest distance at most `1/2^T + 1e-3`.
3. **Warp** (`the_tent_loop_fits_any_target_after_a_small_warp`). 2000 inputs uniform in [0, 1], random target
   values, roots solved exactly inside [0, 1]. Largest shift over `1/2^T` in [0.9, 1.0]. Control: the bound
   `1/2^(T+1)` is broken at every T.
4. **Flat** (random tent wave, the chapter Folds). Data: inputs uniform in [0, 0.1], labels uniform in [0, 1];
   2000 evenly spaced shifts. The average squared loss is within 0.01 of 1/6 at every T.
   Control: the loop itself (shift 0): spread of its loss over T above 0.05.
