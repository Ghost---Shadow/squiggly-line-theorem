# The sine model: which experiment tests which theorem

The sine model is `f(input) = sum over waves of amplitude × sin(frequency × input + phase)`, a Fourier
series with a finite number of terms. This page lists every theorem of the book about it and the
notebook cell that tests it with numbers. It was made on 23 December 2026 and is not regenerated, so a
theorem added later is not in it.

**Result (measured).** 155 theorems. 50 are named by a cell of an earlier notebook. The other
105 had no cell that names them, and each got a check in
[`sine_model_audit.ipynb`](sine_model_audit.ipynb), on the CPU, one seed per check. A second reading
found that not all of them could fail. After the repair of 24 December 2026, **99 checks are counted and
all 99 pass**; the other six theorems have no counted experiment (marked "not counted" in the table). The
rules were written before the first run in [`PREDICTIONS-sine-model-audit.md`](PREDICTIONS-sine-model-audit.md)
and before the rerun in [`PREDICTIONS-sine-model-audit-rerun.md`](PREDICTIONS-sine-model-audit-rerun.md).
The rules of the rerun were written after the gaps of the old checks had been measured, so they are not blind.
Five false statements are given to the checking functions as controls, and all five are rejected.

## How to read this page

The opening gives the result. "What counts" says which theorems are on the list, "How far a check goes" says what a pass is worth, and "The table" gives the notebook cell for each theorem. Every result here is **measured**: the proofs are the Lean theorems the table names.

## What counts

In: a theorem whose statement is about the curve of the sine model with one term or more on a one
dimensional input (its values, slope, distance, loss, heat, training or squeeze), or about the sine and
cosine features of fixed frequencies that the model is linear in.

Out: trigonometry of polarizer angles and waves of light, rotary position scores and attention, the egg
carton (two inputs or more), stacks of sine layers beyond one layer, the standing wave of a quantum
valley, and theorems for any profile that a sine is only one case of. Small facts used inside a proof,
such as the average of a sine round the circle, are left out too. The line is a judgement, and another
reader could draw it elsewhere.

## How far a check goes

A check evaluates the statement at random instances. It cannot show a "for all". A statement about a
limit is read as a trend at large values, and a statement that something exists is read by searching
for it. A cell of an earlier notebook is listed when its text names the theorem; those cells were not
rerun or read again for this page. Cell numbers count from 0.

**What a "pass" is worth.** The first version of this page reported 105 passes. Of those 105, **four
could not fail** and two more added no evidence; these six are no longer counted.

- Three compared a thing with itself: the two on `squeezed_amplitude` (the notebook defines it by the
  statement it then checked) and `squeezing_a_random_phase_sine_multiplies_its_frequency`.
- `one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack` was
  vacuous: with the fitted layer the right side of the bound is above 6 million and the left side at most 1
  (negative at depth 6). The largest vertical errors of the fits are 0.61, 0.96 and 1.1.
- `squiggly_line_theorem` and `the_distance_of_a_sine_is_squeezed_between_two_bounds` only reran or
  collected other checks.

Two checks were replaced by stronger ones, and a control shows that each can fail.

- `layer_of_ramps_following_a_wave_needs_a_unit_per_half_wave` tried random networks only. It now takes
  every choice of kinks from a grid and solves for the least largest vertical error at the checkpoints: at
  3, 4, 5 and 6 waves, two units fewer than waves never come below the amplitude 1.3. At 5 waves, 4 units
  reach 0.342, so the claim that 5 units are needed is rejected. The grid is not every kink position, and
  the nearest distance is not part of this theorem.
- `wave_sum_has_a_best_time_in_the_middle_when_it_falls_first` reran another check. It now draws 50 random
  sums that meet the hypotheses.

What is still weak:

- The three heat-time limits are read where the heated curve is zero in floating point.
- Identities and search misses are held to `1e-7`. Two sampled quantities cannot be: equal marginals of
  sorted samples (`1e-4`) and a Monte Carlo mean (five standard errors). Statements about a limit or about
  something that exists still pass at the threshold written in the check, such as 0.05 for a sum of waves
  coming back near a value.
- The controls show that five false statements are rejected. They do not show that each of the 99 checks
  could reject one.

## The table

### [`SineCloser.lean`](../../the-squiggly-line-theorem/the-sine/SineCloser.lean)

Page: [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `sine_covers_its_band_within_half_a_wave` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `sine_passes_through_any_point_after_a_phase_shift` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `random_phase_sine_is_the_usual_sine` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `random_phase_sine_covers_its_band_within_half_a_wave` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `sine_slope_is_at_most_amplitude_times_frequency` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `nearest_distance_of_sine_is_between_two_bounds` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `sine_fits_any_target_in_its_band_after_a_small_warp` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `expected_nearest_distance_of_sine_is_at_most_half_a_wave` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `expected_nearest_distance_of_sine_goes_to_zero` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `closer_but_no_better` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |

### [`SquigglyLineTheorem.lean`](../../the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean)

Page: [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `the_distance_of_a_sine_is_squeezed_between_two_bounds` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 (not counted) |
| `the_average_distance_of_a_sine_goes_to_zero` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `the_average_loss_of_a_sine_does_not_change_with_frequency` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `a_small_warp_fits_any_target_in_the_band` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `squiggly_line_theorem` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 (not counted) |

### [`SineInstance.lean`](../../the-squiggly-line-theorem/the-sine/SineInstance.lean)

Page: [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `the_random_phase_sine_meets_the_conditions_of_the_theorem` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `squeezing_a_random_phase_sine_multiplies_its_frequency` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 (not counted) |

### [`RandomPhase.lean`](../../the-squiggly-line-theorem/the-sine/RandomPhase.lean)

Page: [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `sine_on_the_circle_is_continuous` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |
| `frequency_does_not_change_the_marginals_of_a_random_phase_sine` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 3 |

### [`Verdict.lean`](../../the-squiggly-line-theorem/the-sine/Verdict.lean)

Page: [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `learning_claim_fails_for_random_phase_sines` | [`the_blind_loss.ipynb`](../../the-squiggly-line-theorem/the-blind-loss/the_blind_loss.ipynb) | 17 |

### [`SineModel.lean`](../../the-squiggly-line-theorem/a-model-that-learns/SineModel.lean)

Page: [A model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `sine_model_slope_is_at_most_the_sum_of_frequency_times_amplitude` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 5 |
| `nearest_distance_of_a_sine_model_is_at_least_the_slope_bound` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 5 |

### [`FourierSeries.lean`](../../connection-to-surfaces-and-waves/the-wave-series/FourierSeries.lean)

Page: [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `wave_sum_slope_is_at_most_amplitudes_times_frequencies` | [`fourier_series.ipynb`](../../connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb) | 2 |
| `geometric_wave_sum_slope_is_at_most_a_geometric_sum` | [`fourier_series.ipynb`](../../connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb) | 4 |
| `geometric_wave_sum_slope_is_below_one_over_one_minus_growth` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 5 |
| `geometric_wave_sum_slope_is_below_a_power_of_growth` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 5 |
| `no_slope_limit_below_the_geometric_sum_holds_for_zero_phases` | [`fourier_series.ipynb`](../../connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb) | 4 |
| `zero_phase_geometric_wave_sum_has_slope_at_least_the_last_term` | [`fourier_series.ipynb`](../../connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb) | 4 |
| `wave_of_the_series_is_at_most_its_amplitude` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 5 |
| `waves_of_the_series_are_summable` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 5 |
| `geometric_wave_sums_converge_to_the_series` | [`fourier_series.ipynb`](../../connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb) | 6 |
| `geometric_series_has_finite_slope` | [`fourier_series.ipynb`](../../connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb) | 6 |
| `geometric_series_pays_the_slope_tax` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 5 |

### [`PhasedWaves.lean`](../../connection-to-surfaces-and-waves/a-trained-wave-series/PhasedWaves.lean)

Page: [A trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `the_linear_model_in_sines_and_cosines_draws_the_phased_waves` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 7 |
| `the_loss_of_the_phased_waves_is_the_loss_of_the_linear_model` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 7 |
| `every_pair_of_sine_and_cosine_weights_is_an_amplitude_and_a_phase` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 7 |
| `the_best_amplitudes_and_phases_are_a_fit_of_the_linear_model` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 7 |
| `moving_the_best_waves_costs_the_move_cost_of_their_change` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 7 |
| `pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 7 |
| `less_decay_on_the_amplitudes_gives_amplitudes_at_least_as_large` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 7 |

### [`PrimeWaves.lean`](../../connection-to-famous-problems/the-waves-of-the-primes/PrimeWaves.lean)

Page: [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `two_prime_wave_stays_inside_its_band` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |
| `two_prime_wave_takes_every_label_inside_its_band` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |
| `two_prime_wave_covers_a_narrower_band` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |
| `two_prime_wave_fits_any_target_after_a_bounded_warp` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |
| `two_prime_wave_slope_is_at_most_amplitudes_times_frequencies` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |
| `two_prime_wave_is_near_the_data_and_pays_the_slope_tax` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |
| `commensurate_wave_misses_part_of_its_band` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |

### [`ClosePrimes.lean`](../../connection-to-famous-problems/the-waves-of-the-primes/ClosePrimes.lean)

Page: [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `two_close_prime_waves_stay_away_from_three_halves_for_a_long_stretch` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |
| `some_large_prime_pair_has_no_three_halves_within_any_given_reach` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 9 |

### [`FourierLimits.lean`](../../connection-to-the-shape-of-a-network/fourier-lift/FourierLimits.lean)

Page: [The Fourier lift: Fourier features, position signals and convolution](../../connection-to-the-shape-of-a-network/fourier-lift/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `squared_distance_of_series_lifts_is_a_sum_of_chords` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `series_lift_stretches_at_most_by_the_root_of_the_summed_squares` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `no_smaller_slope_limit_fits_the_series_lift` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `series_lift_moves_at_least_two_over_pi_of_its_slope_within_half_a_turn` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `sampled_wave_is_the_same_at_frequencies_a_multiple_of_the_count_apart` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `variance_of_the_average_of_independent_random_cosines_is_at_most_one_over_the_count` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `random_vector_frequencies_give_the_bump_of_the_length_of_the_gap` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |

### [`FourierLift.lean`](../../connection-to-the-shape-of-a-network/the-lift/FourierLift.lean)

Page: [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `flat_plane_over_the_circle_is_a_wave` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 24 |
| `fourier_kernel_is_cosine_of_the_gap` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 22 |
| `fourier_kernel_does_not_change_under_a_shift` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 22 |
| `squared_distance_of_fourier_lifts_is_a_chord` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 20 |
| `fourier_lift_stretches_at_most_by_its_frequency` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 10 |
| `wave_slope_is_at_most_size_times_frequency` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 8 |
| `shifting_data_and_question_changes_no_answer` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 18 |

### [`RandomFourier.lean`](../../connection-to-the-shape-of-a-network/the-lift/RandomFourier.lean)

Page: [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `average_cosine_under_a_bell_curve_is_a_bump` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 14 |
| `random_fourier_kernel_is_the_bump_kernel` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 12 |

### [`KernelSpectrum.lean`](../../fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean)

Page: [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `evenly_sampled_wave_sums_to_zero` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `sampled_waves_of_different_frequencies_do_not_overlap` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `gap_kernel_stretches_each_sampled_wave` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `fourier_direction_is_stretched` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `fourier_spectral_bias` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 4 |
| `fourier_series_kernel_sees_only_the_gap` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 16 |
| `fourier_series_direction_is_stretched` | [`fourier_lift.ipynb`](../../connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb) | 6 |

### [`SqueezeTraining.lean`](../../the-squiggly-line-theorem/any-function/SqueezeTraining.lean)

Page: [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `a_squeezed_wave_cannot_fit_two_points_that_the_wave_fits` | [`squeeze_training.ipynb`](../../the-squiggly-line-theorem/any-function/squeeze_training.ipynb) | 8 |
| `squeezed_amplitude_at_a_multiple_of_the_squeeze` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 (not counted) |
| `squeezed_amplitude_is_zero_where_the_squeeze_does_not_divide` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 (not counted) |
| `squeezed_fourier_series_kernel_is_a_sum_of_cosines_at_the_multiplied_frequencies` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `squeezed_fourier_series_stretches_each_sampled_wave_by_its_squeezed_amplitude` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `squeezed_fourier_series_learns_the_multiplied_frequency_on_the_clock_of_the_frequency` | [`squeeze_training.ipynb`](../../the-squiggly-line-theorem/any-function/squeeze_training.ipynb) | 14 |
| `squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide` | [`squeeze_training.ipynb`](../../the-squiggly-line-theorem/any-function/squeeze_training.ipynb) | 14 |
| `with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square` | [`squeeze_training.ipynb`](../../the-squiggly-line-theorem/any-function/squeeze_training.ipynb) | 14 |

### [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)

Page: [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `a_sum_of_whole_number_waves_repeats_after_two_pi` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `sine_moves_at_most_as_much_as_its_angle` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `a_sum_of_waves_moves_at_most_amplitude_times_frequency_per_unit` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `average_squared_miss_of_random_sine_and_cosine_pairs_is_the_same_at_every_input` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |
| `average_over_uniform_random_phases_is_the_same_at_every_input` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 11 |

### [`SineDepth.lean`](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/SineDepth.lean)

Page: [A stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `one_sine_layer_with_bounded_weights_is_no_steeper_than_its_width_allows` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 13 |
| `one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 13 (not counted) |

### [`HeatEquation.lean`](../../connection-to-heat-and-smoothing/heat/HeatEquation.lean)

Page: [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `heat_keeps_a_wave_a_wave` | [`heat_equation.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_equation.ipynb) | 4 |
| `heated_wave_has_slope_fading_with_frequency` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heated_wave_has_slope_at_most_one_over_root_two_e_time` | [`heat_equation.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_equation.ipynb) | 4 |

### [`HeatExact.lean`](../../connection-to-heat-and-smoothing/heat/HeatExact.lean)

Page: [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `faded_turned_sine_minus_sine_squared_is_at_most_a_number_free_of_the_angle` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heated_wave_is_within_its_worst_error` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 2 |
| `heated_wave_reaches_its_worst_error` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 2 |
| `wave_worst_error_is_at_least_the_amplitude_times_the_sine_of_the_turn` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_worst_error_is_smallest_where_the_fade_is_the_cosine_of_the_turn` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 4 |
| `best_time_of_a_wave_is_about_half_the_tolerance_squared` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_worst_error_without_heat_is_twice_the_amplitude_times_the_sine_of_half_the_turn` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 4 |
| `wave_worst_error_is_at_least_the_amplitude_when_the_turn_is_a_quarter_or_more` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heated_wave_is_within_the_amplitude_times_one_plus_the_fade` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heated_wave_reaches_the_amplitude_times_one_plus_the_fade_when_the_tolerance_is_long` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 6 |
| `two_wave_bound_is_smallest_at_a_time_with_a_formula` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 10 |
| `two_waves_of_the_example_are_best_at_log_800_over_24_75` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 10 |
| `heat_keeps_a_summable_series_of_waves_a_series_of_faded_waves` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 22 |
| `heated_series_of_waves_has_a_slope_limit` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 22 |

### [`HeatSandwich.lean`](../../connection-to-heat-and-smoothing/heat/HeatSandwich.lean)

Page: [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `heated_wave_is_within_the_two_part_bound` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_bound_has_the_slope_in_time` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_bound_rises_when_the_tolerance_is_short` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_bound_falls_when_the_tolerance_is_long` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_bound_is_flat_when_the_tolerance_is_the_wavelength_over_two_pi` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_bound_has_no_best_time_after_zero` | [`heat_equation.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_equation.ipynb) | 14 |
| `heated_sum_of_waves_is_within_the_sum_of_the_bounds` | [`heat_exact.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_exact.ipynb) | 43 |
| `wave_sum_bound_has_the_summed_slope_in_time` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_sum_bound_slope_is_continuous` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_sum_bound_has_a_best_time_in_the_middle` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_sum_bound_slope_is_positive_late` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `wave_sum_has_a_best_time_in_the_middle_when_it_falls_first` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `two_waves_of_the_example_have_a_best_time_in_the_middle` | [`heat_equation.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_equation.ipynb) | 14 |

### [`HeatWaveSum.lean`](../../connection-to-heat-and-smoothing/heat/HeatWaveSum.lean)

Page: [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `at_a_fixed_heat_time_the_average_nearest_distance_to_a_heated_sine_goes_to_the_average_label_size` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heat_fades_a_sum_of_waves_wave_by_wave` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `sum_of_waves_is_at_most_the_sum_of_the_sizes` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `sum_of_waves_is_continuous` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `nearest_distance_to_a_heated_sum_of_waves_is_within_the_faded_sizes_of_the_label_size` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sum_of_waves_goes_to_the_label_size` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `no_warp_fits_a_heated_sum_of_waves_to_a_target_outside_the_sum_of_the_faded_sizes` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heat_in_proportion_turns_a_sum_of_waves_into_one_faded_curve_squeezed` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `a_sum_of_waves_comes_back_near_any_of_its_values_within_every_window` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `the_squeezed_sum_of_waves_comes_near_every_label_in_the_closure_of_its_range` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `a_small_warp_fits_the_squeezed_sum_of_waves_to_any_target_inside_its_range` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `average_loss_of_a_sum_of_waves_with_uniform_phases_ignores_the_frequencies` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heated_sum_of_waves_is_within_the_worst_sum_at_the_shift` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `some_angle_makes_the_faded_turned_sine_gap_largest` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heated_sum_of_waves_reaches_the_worst_sum_for_some_phases` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `the_worst_error_of_a_sum_of_waves_over_all_phases_is_the_largest_worst_sum` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |

### [`HeatFourClaims.lean`](../../connection-to-heat-and-smoothing/heat/HeatFourClaims.lean)

Page: [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 4 |
| `draws_of_the_heated_random_phase_sine_are_the_heated_draws` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `random_phase_sine_stays_in_its_band` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `heated_sine_is_within_half_a_wave_of_a_label_in_its_faded_band` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 6 |
| `nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 8 |
| `at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sine_goes_to_the_label_size` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `average_loss_of_a_heated_sine_is_the_same_wherever_the_fade_is_the_same` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 10 |
| `average_squared_miss_of_a_random_phase_sine_is_the_label_squared_plus_half_the_amplitude_squared` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 15 |
| `average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 12 |
| `more_heat_lowers_the_average_squared_miss_of_a_random_phase_sine` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 12 |
| `a_small_warp_fits_a_heated_sine_to_any_target_in_its_faded_band` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 14 |
| `no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 14 |
| `heat_in_proportion_to_the_wavelength_squared_turns_every_sine_into_the_sine_of_one_smaller_amplitude` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 16 |
| `squiggly_line_theorem_after_heat_in_proportion_to_the_wavelength_squared` | [`heat_four_claims.ipynb`](../../connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb) | 22 |

### [`HeatBackwards.lean`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/HeatBackwards.lean)

Page: [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave` | [`heat_backwards.ipynb`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/heat_backwards.ipynb) | 4 |
| `noise_on_the_points_fades_every_wave_measured_on_them` | [`heat_backwards.ipynb`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/heat_backwards.ipynb) | 14 |

### [`SquigglesPerParameter.lean`](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglesPerParameter.lean)

Page: [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `wave_squiggles_are_paid_for_by_the_frequency` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 17 |
| `wave_makes_squiggles_inside_the_unit_stretch` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 17 |

### [`WaveAgainstRamps.lean`](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/WaveAgainstRamps.lean)

Page: [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `wave_is_low_then_high_at_its_checkpoints` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 17 |
| `layer_of_ramps_following_a_wave_needs_a_unit_per_half_wave` | [`sine_model_audit.ipynb`](sine_model_audit.ipynb) | 17 |

### [`Bridge.lean`](../../connection-to-the-wind-tunnel/folds/Bridge.lean)

Page: [Folds](../../connection-to-the-wind-tunnel/folds/README.md)

| Theorem | Notebook | Cell |
|---|---|---|
| `folds_are_one_fourier_term` | [`folds.ipynb`](../../connection-to-the-wind-tunnel/folds/folds.ipynb) | 8 |

## Key takeaways

1. Six theorems of the list have no experiment that counts; every other one has an experiment that names it.
2. A passed check is evidence at random instances, never a proof.
3. Some checks are weak; read "How far a check goes" before counting them.
