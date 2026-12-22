# Predictions for the page Travel: follow-up

Written after the first run of the notebook and before the run of its new section 10.
`PREDICTIONS-travel.md` is unchanged and its verdicts stand. This file adds one theorem that
was not in Lean when the first file was written.

## T7 `training_changes_the_slope_by_at_most_the_travel_times_the_slope_of_the_features`

The features here have a constant slope, `feature_slope = sqrt(2 * sum of k^2)` over the
frequencies `k` of the model. The slope of a function of the input is taken as the largest
change between neighbouring points of a grid of 20 000 points on `[0, 2 pi]`, divided by
the grid step (this can only be too small, never too large).

**Check.** Nested models of 21 to 1025 weights, 40 seeds, start at zero, end at the nearest
fit: the slope of the fitted curve is at most `travel * feature_slope` in every one of the
runs (tolerance `1e-9` relative). The same for the change `end curve - start curve` with the
random starts of the main experiment.

**Controls, both must fail.**
(a) The same bound with the feature slope of the 21-weight model used for every size is
broken in at least one run.
(b) The theorem bounds the change, not the slope of a model that started elsewhere: with a
start that already nearly fits (labels are its own outputs plus noise of size 0.01), the
slope of the trained curve is above `travel * feature_slope` in at least one of 40 seeds.

**The bound is reached by some move.** A move of the weights along the derivative of the
features at one input has slope equal to `length of the move * feature_slope` there
(within `1e-6` relative). This shows the constant cannot be lowered. The theorem does not
state it.

No prediction is made for how far below the bound the fitted curves are.
