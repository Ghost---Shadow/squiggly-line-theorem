# Predictions for the page "Signed distance functions"

Written before any run of [`signed_distance.ipynb`](signed_distance.ipynb). This file is not edited
after the first run.

## Set-up

The line is `y = sin(kx)`: amplitude 1, slope limit `k`, so squiggliness changes and height does not.
The box is `x` in `[-3, 3]`, `y` in `[-2, 2]`. The **field** is the distance to the polyline through
400 001 samples of the line on `[-8, 8]`, computed segment by segment. The **height** is
`|y - sin(kx)|` (the vertical error). The signed distance takes the sign of `y - sin(kx)`.
One seed everywhere. A ray "passes through" when the trace goes further along the ray than the
first crossing of the line (found by marching the ray in steps of 0.0005) by more than 0.001.
`k` is 1, 2, 4, 8 unless a check says otherwise.

## Checks, one for each theorem on the page

| # | Theorem | Computed, and the tolerance | Control that must fail |
|---|---|---|---|
| C1 | `height_overstates_the_distance`, `height_overstates_by_at_most_the_stretch`, `signed_distance_has_the_size_of_nearest_distance` | 20 000 random points per `k`: `field <= height + 1e-6` and `height <= sqrt(1+k^2) * field + 1e-6` for all of them; the largest `height/field` is at least 0.95 of `sqrt(1+k^2)` | the bound with slope limit `k/2` is broken by at least one point for every `k` |
| C2 | `safe_step_from_the_height_alone` | 3 000 points per `k`, 64 directions, step `0.999 * height / sqrt(1+k^2)`: no endpoint on the other side of the line | step `0.999 * height`: at least 10 per cent of points have a direction that ends on the other side, for `k` = 4 and 8 |
| C3 | `distance_field_slope_is_at_most_one` | 20 000 random pairs per `k`, gaps from 0.001 to 0.5: largest change of the field per unit moved at most `1 + 1e-6` | the height changes by more than 1.5 per unit for some pair, for `k` = 2, 4, 8 |
| C4 | `step_shorter_than_the_field_cannot_reach_the_line` | sphere tracing 2 000 rays per `k` with step `0.999 * field`: no ray passes through | step equal to the height: at least 5 per cent of rays that cross the line pass through, for `k` = 4 and 8 |
| C5 | `safe_step_from_the_height_alone`, on rays | the same rays with step `0.999 * height / sqrt(1+k^2)`: no ray passes through | as C4 |
| C6 | `distance_falls_at_rate_one_toward_the_nearest_point`, `fall_in_distance_equals_length_walked`, `distance_field_falls_at_rate_one_toward_the_line` | 3 000 walks per `k` a random fraction `t` toward the nearest point: field equals `(1-t)` times the start field within `1e-6` | toward the point straight above or below instead: off by more than `1e-3` in at least 50 per cent of walks |
| C7 | `slope_of_distance_cannot_be_less_than_one`, `every_point_has_a_nearest_point_with_rate_one` | the random pairs of C3 already reach at least 0.999 per unit | none that is independent: said as such |
| C8 | `distance_field_is_zero_exactly_on_the_line` | 5 000 points on the sine: field at most `1e-6` | the same points moved 0.01 up: field above `1e-4` at all of them |
| C9 | the example by hand, line `y = 3x`, point `(0, 1)` | field 0.3162; straight down with steps as long as the field, the height left is `(1 - 1/sqrt(10))^n`; first below 0.001 at `n = 19` | a step as long as the height, toward the nearest point, ends below the line |

`tube_is_where_the_field_is_less_than_radius` and `nearest_distance_equals_distance_field_at_the_data`
are definitions read two ways. They are not checked: any check would be by construction.

## Hypotheses, for what the page only argues or recollects

- **H1 (eikonal, not in Lean).** At 20 000 random points the gradient of the signed distance (central
  difference, step `1e-5`) has length within 0.01 of 1 at 97 per cent or more, for every `k`.
  Control: for the height this share is 20 per cent or less at `k` = 4 and 8.
- **H2 (signed distance has slope limit one, not in Lean).** Over 20 000 pairs per `k`, half of them on
  opposite sides of the line, the largest change of the signed distance per unit is at most `1 + 1e-6`.
  Control: `sign * (field + 0.1)` changes by more than 2 per unit.
- **H3 (a field is easier to learn than a height).** The same small network, the same points and steps,
  fits `y - sin(kx)` and the signed distance. Error is root mean square error on fresh points divided by
  the standard deviation of the target (lower is better). Prediction: at `k` = 4 and at `k` = 8 the
  field's error is at most 0.8 times the height's.
- **H4 (the eikonal term).** At `k` = 4: adding `0.1 * mean((|grad g| - 1)^2)` to the distance regression
  makes the mean of `| |grad g| - 1 |` at most half of what it is without. With only points on the line
  and their normals (no distances), the same mean without the eikonal term is at least 3 times that with it.
- **H5 (sphere tracing a learned field).** Network fitted to distances at `k` = 4: full steps `g` pass
  through the line on at least 1 per cent of crossing rays; steps `g - e`, where `e` is the 99.9th
  percentile of `|g - field|` on fresh points, pass through on at most 0.1 per cent.
- **H6 (a squigglier line has a field that is small in more of space).** The share of the box with
  field below 0.1 rises strictly over `k` = 1, 2, 4, 8, 16. Control: the share with height below 0.1
  stays within 10 per cent of its value at `k` = 1.
