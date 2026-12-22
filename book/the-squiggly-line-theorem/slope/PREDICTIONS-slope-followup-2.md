# Second follow-up predictions for the page Slope: a straight line

Written after `for_a_straight_line_the_nearest_distance_is_the_vertical_error_over_the_stretch`
was added to `Sandwich.lean` and before the notebook section that checks it was run. The
earlier predictions files stand. One seed, CPU, this section run on its own.

The nearest distance is found by a search over points of the curve: a grid of inputs within
the vertical error of the data point, then ten rounds of a finer grid round the best input.
The search does not project onto the line, so it does not use the formula.

**S1, straight lines.** 500 random lines `slope × input + intercept`, slope uniform on
[−10, 10], intercept on [−2, 2], data point uniform on [−2, 2] squared. In every case the
searched nearest distance equals `vertical / √(1 + slope²)` to a relative `1e-9`.

**Control (a), a wrong constant.** With half the slope in the formula, it differs from the
searched distance by more than 1 per cent in at least 90 per cent of the cases.

**Control (b), a curve that is not straight.** `sin(3 × input)`, slope limit 3, 500 random
data points on [−2, 2] squared. In every case `vertical / √10 ≤ nearest ≤ vertical`
(slack `1e-9`), and in at least 90 per cent the nearest distance is more than 1 per cent
above `vertical / √10`: the equality of the straight line fails.
