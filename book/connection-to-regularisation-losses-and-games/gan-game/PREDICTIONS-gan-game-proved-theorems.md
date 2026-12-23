# Predictions for the theorems of `GanStepRules.lean`

Written after the theorems were proved and before these checks were run. Not edited after it.
One seed (1). `rate` is the learning rate. The `x y` runs made earlier for hypotheses H2, H4 and
H6 had already been seen; the checks below use new random states and rates.

**P1. Extragradient** (`extragradient_step_multiplies_the_distance_by_a_factor`,
`extragradient_factor_is_below_one_for_a_small_rate`). 1000 random states, rates uniform in
(-1, 1): squared distance after over before equals `1 - rate^2 + rate^4`, relative gap at most
1e-12, and that factor lies in (0, 1) every time.
Controls: the factor without the last term, `1 - rate^2`, must miss by a median of more than 1e-2.
For rates in (1.05, 2) the factor must be above one every time.

**P2. Alternating steps** (`alternating_steps_keep_a_tilted_ellipse`,
`tilted_ellipse_bounds_the_distance`). From (1, 0), rates 0.05, 0.5 and 1.5, 10000 steps: the
relative change of `x^2 + y^2 - rate x y` is at most 1e-9. On 1000 random states and rates in
(-2, 2): `(1 - |rate| / 2) (x^2 + y^2)` is at most the kept quantity (slack 1e-12).
Controls: the untilted `x^2 + y^2` must change by more than 1 per cent at each of the three rates.
The stronger bound with `|rate| / 4` in place of `|rate| / 2` must be broken by some state. At
rate 2.2 (outside the bound) the squared distance must exceed 1000 within 200 steps.

**P3. Two rates** (`two_rates_still_spiral_outward`). 1000 random states, maker rate and critic
rate uniform in (0, 1): `critic rate x^2 + maker rate y^2` after over before equals
`1 + maker rate x critic rate`, relative gap at most 1e-12, above one every time.
Control: the unweighted `x^2 + y^2` against the same factor must miss by a median of more
than 1e-2.
