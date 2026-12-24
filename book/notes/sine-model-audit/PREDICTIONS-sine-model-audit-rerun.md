# Predictions for the repair of the audit of the sine model (written before the rerun, 24 Dec 2026)

A second reading found checks in `sine_model_audit.ipynb` that could not fail, and tolerances looser than
the `1e-7` of [the first predictions](PREDICTIONS-sine-model-audit.md). Written before the notebook was
rerun, but after a measurement pass of the old checks (for the gaps) and a trial of the new ramp search
(so the ramp prediction is not blind).

**Taken out of the count** (six checks): the two on `squeezed_amplitude` and the one on
`squeezing_a_random_phase_sine_multiplies_its_frequency` (true by construction); the exponential-units
check (vacuous); `the_distance_of_a_sine_is_squeezed_between_two_bounds` and `squiggly_line_theorem`
(they only rerun or collect other checks). That leaves 99 checks. **Prediction: all 99 pass.**

**Changed checks.**

- `wave_sum_has_a_best_time_in_the_middle_when_it_falls_first` draws 50 random sums that meet the
  hypotheses, instead of rerunning another check. Wrong input that must be rejected: a sum whose bound
  rises at time 0.
- `layer_of_ramps_following_a_wave_needs_a_unit_per_half_wave`: for 3 to 6 waves and `count - 2` units,
  the smallest largest-error over every choice of kinks from a grid (least largest error by linear
  programming) is at least the amplitude. Wrong input that must be rejected: the claim that `count` units
  are needed, at 5 waves, where 4 units come below the amplitude.

**Tolerances.** `1e-7` everywhere an identity or a search miss was looser (a found crossing is now refined
by bisection, and the best time too). Two exceptions, where sampling cannot reach `1e-7`:

- equal marginals of sorted samples: `1e-4` (measured gap `3.0e-5`, margin 3.4 times);
- the Monte Carlo mean squared miss: five standard errors of the draws (before: `1e-2`, measured gap
  `5.5e-3`).

The quantile check uses 65 536 phases instead of 4 096, to meet `1e-7`.

**Stop rule.** One run, one seed per check, on the processor. No tolerance is changed after it.
