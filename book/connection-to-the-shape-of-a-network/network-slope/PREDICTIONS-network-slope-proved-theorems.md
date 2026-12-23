# Predictions for the theorems of `TemperatureAndBoundary.lean`

Written on 23 Dec 2026, before the checks of these four theorems were run. This file is not edited
after that run. One seed (0).

| Theorem | Number to compute | Criterion | Control that must fail |
|---|---|---|---|
| `dividing_by_a_temperature_divides_the_slope` | on the plain digit network, the change of (lead / T) over (slope / T) times distance, 20,000 pairs of inputs, T = 0.25, 0.5, 1, 2, 4, 10 | largest ratio at most 1 + 1e-12 | a linear score along its weights with slope / T² claimed at T = 4: ratio above 1 (expected 4) |
| `certificate_does_not_change_with_the_temperature` | certified radius of every test image at the same six temperatures against T = 1 | largest relative difference at most 1e-12 | divide the lead by T and not the slope, T = 4: relative difference above 0.5 (expected 0.75) |
| `no_zero_of_a_linear_score_is_nearer_than_score_over_length` | random linear scores in 2 to 64 dimensions, random zeros of each: distance over \|score\| / ‖w‖ | smallest ratio at least 1 − 1e-9 | claim \|score\| / largest \|wᵢ\| instead: some zero is nearer |
| `a_zero_of_a_linear_score_is_exactly_score_over_length_away` | the zero moved to straight against the weights: its score, and its distance over \|score\| / ‖w‖ | \|score\| at most 1e-9 and ratio within 1e-12 of 1 | step by score / ‖w‖ in place of score / ‖w‖²: a score above 1e-3 at the point reached |

By hand: weights (3, 4), bias −5, point (3, 1). Score 8, length 5, distance 1.6, nearest zero
(2.04, −0.28).
