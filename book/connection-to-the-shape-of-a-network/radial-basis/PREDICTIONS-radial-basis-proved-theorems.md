# Predictions: the theorems of `BumpSums.lean`

Written on 23 Dec 2026, before the run of checks C9 to C11 in `radial_basis.ipynb`. Not edited after it.
numpy on the CPU, one seed each. The bump at distance `t` is `b(t) = exp(-(t / width)^2 / 2)`.

| Check | Theorem (Lean name) | What is computed | Passes if | Control that must fail |
|---|---|---|---|---|
| C9 | `sum_of_bumps_far_from_every_centre_is_small` | 500 random networks (1 to 30 bumps), each at an input a gap from the nearest centre: size of the output / (sum of sizes of heights x b(gap)). Also 100 networks with all centres at one place and heights of one sign | largest ratio <= 1 + 1e-12, and the one-place networks give 1 to within 1e-9 | the largest height in place of the sum is broken (ratio > 1) |
| C10 | `heights_are_bounded_when_the_bumps_barely_overlap` | 1000 exact fits of 5, 20 or 80 inputs with every row's other overlaps adding to r < 1, half with labels of alternating sign: largest height x (1 - r) / largest label | largest ratio <= 1 + 1e-12 | the bound without the 1 / (1 - r) (largest height <= largest label) is broken in at least one fit |
| C11 | `two_close_points_with_opposite_labels_need_heights_of_label_over_one_minus_overlap` | two points distance 1 apart, labels 1 and -1, 60 widths from 0.2 to 100: heights from a linear solve against 1 / (1 - b(1)) | relative gap <= 1e-8 at every width | 1 / (1 + b(1)) is off by more than 10% at some width |

Not a theorem (the limit is argued): as the width grows the height is close to `2 width^2`. **Prediction:** at
width 100 the height over `2 width^2` is within 0.001 of 1.
