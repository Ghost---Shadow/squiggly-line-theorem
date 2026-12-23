/-
A denoiser you can train on paper: one gain per direction.

`HeatBackwards.lean` is about the ideal denoiser, which is a formula and is not
trained. This file is about the smallest denoiser that is trained: in each
direction of the data it multiplies the noisy point by one number, the gain.
For this model the loss is an exact parabola in the gain, and each habit of
training becomes a statement that can be proved. It is the known linear
shrinkage (the Wiener filter).

One direction. The clean points have the mean square `spread` in it, the noise
has the mean square `noise ^ 2`, and the two are not correlated.

The plain English of the proofs.

* **The loss is a parabola in the gain**
  (`the_loss_of_a_linear_denoiser_is_a_parabola_in_its_gain`). The error on one
  noisy point is `gain × (clean + kick) − clean`, which is
  `(gain − 1) × clean + gain × kick`. Square it and average: the clean part
  gives `(gain − 1)² × spread`, the kick gives `gain² × noise²`, and the cross
  term is zero because the kicks are not correlated with the points.
* **The best gain** (`the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap`).
  Complete the square. The loss is its lowest value plus
  `(spread + noise²) × (gain − best_gain)²`, with
  `best_gain = spread / (spread + noise²)`. The best gain is at least 0 and
  below 1 (`the_best_gain_is_at_least_zero_and_below_one`): the fitted
  denoiser never makes a point larger, so its weights cannot blow up.
* **Flat before training, not after**
  (`before_training_the_loss_is_the_same_at_every_noise_level_and_after_it_rises_with_the_noise`).
  At a gain of zero the loss is `spread`, whatever the noise. At the best gain
  it is `spread × noise² / (spread + noise²)`, which rises with the noise.
* **One step of gradient descent**
  (`a_step_of_gradient_descent_multiplies_the_gap_by_one_minus_the_step_times_the_sharpness`).
  The slope of a parabola is its sharpness times the gap, so a step multiplies
  the gap to the best gain by `1 − learning_rate × sharpness`, with
  `sharpness = 2 × (spread + noise²)`. After any number of steps the gap is
  that factor to the power of the number of steps
  (`after_many_steps_the_gap_is_the_factor_to_the_power_of_the_steps`).
* **The edge of stability**
  (`the_gain_converges_exactly_when_the_step_times_the_sharpness_is_under_two`).
  The factor is inside `(−1, 1)` exactly when `learning_rate × sharpness < 2`.
* **More noise: nearer and faster**
  (`more_noise_starts_nearer_and_shrinks_the_gap_faster`). From a gain of zero
  the gap is the best gain, which falls as the noise grows, and the factor
  falls too.
* **Strong directions first, and noise evens the clocks**
  (`the_direction_with_more_spread_is_learned_first`,
  `noise_makes_the_clocks_of_two_directions_more_alike`). The factor of a
  direction with more spread is smaller. The ratio of the two sharpnesses,
  `(strong + noise²) / (weak + noise²)`, is below `strong / weak`.
* **Weight decay is more noise** (`weight_decay_is_more_noise`). Adding
  `decay × gain²` to the loss gives the loss at the squared noise
  `noise² + decay`. Multiply out.
* **Pruning a direction** (`pruning_a_direction_costs_its_best_gain_times_its_spread`).
  With the gain set to zero the loss is the spread. The lowest loss is
  `spread × noise² / (spread + noise²)`. The difference is
  `spread² / (spread + noise²)`, which is at most `spread² / noise²`.
* **Two noise levels and one gain**
  (`one_gain_for_two_noise_levels_is_trained_at_the_mean_squared_noise`,
  `moving_the_gain_to_another_noise_level_costs_the_curvature_times_the_squared_move`).
  The average of the two losses is the loss at the mean of the two squared
  noises. A gain moved from its best value costs the curvature times the
  squared move, by the completed square.
* **A skip connection** (`with_a_skip_the_trip_is_the_noise_share`). With a
  skip the model is `noisy + residual_gain × noisy`, so the gain is
  `1 + residual_gain`. From a start at zero, the trip to the best model is
  `spread / (spread + noise²)` without the skip and
  `noise² / (spread + noise²)` with it. The two add up to 1, and the skip is
  the shorter trip exactly when `noise² < spread`.
* **Less noise is flatter and farther** (`less_noise_is_flatter_and_farther`).
  The sharpness falls with the noise and the best gain rises.
* **A bell with noise added is a wider bell**
  (`a_bell_with_noise_added_is_a_wider_bell`). If the clean points follow a
  bell curve with the variance `spread` and the noise is an independent bell
  with the variance `noise_squared`, the noisy points follow a bell with the
  variance `spread + noise_squared`. This is Mathlib's theorem on the sum of
  two independent bell-distributed numbers. It is the statement "the density
  of the noisy points is the heated density of the clean points" for a bell.
* **For a bell the ideal denoiser is the linear one**
  (`for_a_bell_the_ideal_denoiser_is_the_linear_denoiser_with_the_best_gain`).
  The logarithm of a bell of variance `spread + noise²` is a constant minus
  `x² / (2 × (spread + noise²))`, and its slope is `−x / (spread + noise²)`.
  Tweedie's formula, the input plus `noise²` times that slope, is then
  `spread / (spread + noise²)` times the input: the best gain. So for
  bell-shaped data no denoiser of any shape beats the linear one.
* **A gain fitted on a sample**
  (`a_gain_fitted_on_a_sample_costs_at_most_the_squared_error_of_its_spread_over_the_curvature`).
  A finite sample gives a spread that is a little wrong, and the gain fitted
  to it is `sample_spread / (sample_spread + noise²)`. By the completed square
  its extra loss on new points is the curvature times the squared error of
  the gain, and the error of the gain is
  `noise² × (sample_spread − spread) / ((sample_spread + noise²) × (spread + noise²))`.
  Since `noise² ≤ sample_spread + noise²`, the extra loss is at most
  `(sample_spread − spread)² / (spread + noise²)`. Nothing is divided by a
  spread alone, so a direction with almost no spread cannot blow the fit up.
* **A stack of linear layers** (`a_stack_of_linear_layers_is_one_gain`). Each
  layer multiplies by its gain, so the stack multiplies by the product. Depth
  adds no function to a linear denoiser.
* **The same steps under another scale**
  (`a_rescaled_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps`).
  Write the gain as `scale × weight` and divide the learning rate by `scale²`.
  The slope in the weight is `scale` times the slope in the gain, so the gain
  moves exactly as before.
-/
import Mathlib.Tactic
import Mathlib.Probability.Distributions.Gaussian.Real
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace LinearDenoiser

/-- The expected squared error of the denoiser `gain × noisy_point` in one
direction: the clean points have the mean square `spread`, the noise has the
mean square `noise ^ 2`.

    PyTorch: `noisy = clean + noise * torch.randn_like(clean)`, then
    `((gain * noisy - clean) ** 2).mean()` -/
def GET_DENOISING_LOSS (spread noise gain : ℝ) : ℝ :=
  (gain - 1) ^ 2 * spread + gain ^ 2 * noise ^ 2

/-- The gain with the lowest loss (the Wiener filter).
Python: `spread / (spread + noise ** 2)`. -/
noncomputable def GET_BEST_GAIN (spread noise : ℝ) : ℝ :=
  spread / (spread + noise ^ 2)

/-- The second derivative of the loss in the gain.
Python: `2 * (spread + noise ** 2)`. -/
def GET_SHARPNESS (spread noise : ℝ) : ℝ :=
  2 * (spread + noise ^ 2)

/-- One step of gradient descent on the loss.

    PyTorch: `gain -= learning_rate * gain.grad` -/
def TAKE_STEP (spread noise learning_rate gain : ℝ) : ℝ :=
  gain - learning_rate * (2 * (gain - 1) * spread + 2 * gain * noise ^ 2)

/-- **The loss of a linear denoiser is a parabola in its gain.** For any finite
set of clean points and kicks of noise whose cross term averages to zero. -/
theorem the_loss_of_a_linear_denoiser_is_a_parabola_in_its_gain
    {Example : Type*} [Fintype Example]
    (clean kick : Example → ℝ)
    (spread noise gain : ℝ)
    (the_spread_is_the_mean_square_of_the_points :
      (∑ example_, clean example_ ^ 2) / Fintype.card Example = spread)
    (the_noise_squared_is_the_mean_square_of_the_kicks :
      (∑ example_, kick example_ ^ 2) / Fintype.card Example = noise ^ 2)
    (the_kicks_are_not_correlated_with_the_points :
      (∑ example_, clean example_ * kick example_) / Fintype.card Example = 0) :
    let noisy := fun example_ => clean example_ + kick example_
    let error := fun example_ => gain * noisy example_ - clean example_
    let mean_squared_error :=
      (∑ example_, error example_ ^ 2) / Fintype.card Example
    mean_squared_error = GET_DENOISING_LOSS spread noise gain := by
  unfold_named_pieces
  unfold GET_DENOISING_LOSS
  have one_example :
      ∀ example_,
        (gain * (clean example_ + kick example_) - clean example_) ^ 2
          = (gain - 1) ^ 2 * clean example_ ^ 2
            + gain ^ 2 * kick example_ ^ 2
            + 2 * gain * (gain - 1) * (clean example_ * kick example_) := by
    intro example_
    ring
  simp only [one_example, Finset.sum_add_distrib, ← Finset.mul_sum, add_div,
    mul_div_assoc]
  rw [the_spread_is_the_mean_square_of_the_points,
    the_noise_squared_is_the_mean_square_of_the_kicks,
    the_kicks_are_not_correlated_with_the_points]
  ring

/-- **The loss is its lowest value plus the curvature times the squared gap.**
The lowest value is `spread * noise² / (spread + noise²)`, at the best gain. -/
theorem the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
    (spread noise gain : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2) :
    let best_gain := GET_BEST_GAIN spread noise
    let lowest_loss := spread * noise ^ 2 / (spread + noise ^ 2)   -- what no gain removes
    let curvature := spread + noise ^ 2                            -- half the sharpness
    let loss := GET_DENOISING_LOSS spread noise gain
    loss = lowest_loss + curvature * (gain - best_gain) ^ 2 := by
  unfold_named_pieces
  unfold GET_DENOISING_LOSS GET_BEST_GAIN
  have not_zero : spread + noise ^ 2 ≠ 0 := there_is_something_to_fit.ne'
  field_simp
  ring

/-- **The best gain is at least zero and below one.** The fitted denoiser never
makes a point larger. -/
theorem the_best_gain_is_at_least_zero_and_below_one
    (spread noise : ℝ)
    (the_spread_is_not_negative : 0 ≤ spread)
    (there_is_noise : noise ≠ 0) :
    let best_gain := GET_BEST_GAIN spread noise
    let it_is_not_negative := 0 ≤ best_gain
    let it_is_below_one := best_gain < 1
    it_is_not_negative ∧ it_is_below_one := by
  unfold_named_pieces
  unfold GET_BEST_GAIN
  have noise_squared_pos : 0 < noise ^ 2 := by positivity
  have total_pos : 0 < spread + noise ^ 2 := by linarith
  constructor
  · exact div_nonneg the_spread_is_not_negative total_pos.le
  · rw [div_lt_one total_pos]
    linarith

/-- **Before training the loss is the same at every noise level, and after it
rises with the noise.** At a gain of zero the loss is the spread. At the best
gain it is `spread * noise² / (spread + noise²)`. -/
theorem before_training_the_loss_is_the_same_at_every_noise_level_and_after_it_rises_with_the_noise
    (spread less_noise more_noise : ℝ)
    (the_spread_is_positive : 0 < spread)
    (less_noise_is_not_negative : 0 ≤ less_noise)
    (there_is_more_noise : less_noise < more_noise) :
    let loss_at_the_start_with_less := GET_DENOISING_LOSS spread less_noise 0
    let loss_at_the_start_with_more := GET_DENOISING_LOSS spread more_noise 0
    let fit_with_less := GET_BEST_GAIN spread less_noise
    let fit_with_more := GET_BEST_GAIN spread more_noise
    let loss_at_the_fit_with_less :=
      GET_DENOISING_LOSS spread less_noise fit_with_less
    let loss_at_the_fit_with_more :=
      GET_DENOISING_LOSS spread more_noise fit_with_more
    let less_noise_starts_at_the_spread := loss_at_the_start_with_less = spread
    let more_noise_starts_at_the_spread := loss_at_the_start_with_more = spread
    let more_noise_ends_higher :=
      loss_at_the_fit_with_less < loss_at_the_fit_with_more
    less_noise_starts_at_the_spread
      ∧ more_noise_starts_at_the_spread
      ∧ more_noise_ends_higher := by
  unfold_named_pieces
  have squares : less_noise ^ 2 < more_noise ^ 2 := by nlinarith
  have less_total_pos : 0 < spread + less_noise ^ 2 := by positivity
  have more_total_pos : 0 < spread + more_noise ^ 2 := by positivity
  have the_fit (noise : ℝ) (total_pos : 0 < spread + noise ^ 2) :
      GET_DENOISING_LOSS spread noise (GET_BEST_GAIN spread noise)
        = spread * noise ^ 2 / (spread + noise ^ 2) := by
    have completed :=
      the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
        spread noise (GET_BEST_GAIN spread noise) total_pos
    simpa using completed
  refine ⟨by simp [GET_DENOISING_LOSS], by simp [GET_DENOISING_LOSS], ?_⟩
  rw [the_fit less_noise less_total_pos, the_fit more_noise more_total_pos,
    div_lt_div_iff₀ less_total_pos more_total_pos]
  nlinarith [mul_pos the_spread_is_positive the_spread_is_positive]

/-- **A step of gradient descent multiplies the gap by one minus the step times
the sharpness.** -/
theorem a_step_of_gradient_descent_multiplies_the_gap_by_one_minus_the_step_times_the_sharpness
    (spread noise learning_rate gain : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2) :
    let best_gain := GET_BEST_GAIN spread noise
    let factor := 1 - learning_rate * GET_SHARPNESS spread noise   -- the same at every step
    let gain_after := TAKE_STEP spread noise learning_rate gain
    gain_after - best_gain = factor * (gain - best_gain) := by
  unfold_named_pieces
  unfold TAKE_STEP GET_BEST_GAIN GET_SHARPNESS
  have not_zero : spread + noise ^ 2 ≠ 0 := there_is_something_to_fit.ne'
  field_simp
  ring

/-- **After many steps the gap is the factor to the power of the steps.** -/
theorem after_many_steps_the_gap_is_the_factor_to_the_power_of_the_steps
    (spread noise learning_rate start_gain : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2)
    (steps : ℕ) :
    let best_gain := GET_BEST_GAIN spread noise
    let factor := 1 - learning_rate * GET_SHARPNESS spread noise
    let gain_after := (TAKE_STEP spread noise learning_rate)^[steps] start_gain
    gain_after - best_gain = factor ^ steps * (start_gain - best_gain) := by
  unfold_named_pieces
  induction steps with
  | zero => simp
  | succ steps so_far =>
    rw [Function.iterate_succ_apply',
      a_step_of_gradient_descent_multiplies_the_gap_by_one_minus_the_step_times_the_sharpness
        spread noise learning_rate _
        there_is_something_to_fit,
      so_far]
    ring

/-- **The gain converges exactly when the step times the sharpness is under
two.** The factor of a step is inside `(-1, 1)` exactly then. -/
theorem the_gain_converges_exactly_when_the_step_times_the_sharpness_is_under_two
    (spread noise learning_rate : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2)
    (learning_rate_pos : 0 < learning_rate) :
    let sharpness := GET_SHARPNESS spread noise
    let factor := 1 - learning_rate * sharpness
    let the_gap_shrinks := |factor| < 1
    let the_step_is_under_the_edge := learning_rate * sharpness < 2  -- the edge of stability
    the_gap_shrinks ↔ the_step_is_under_the_edge := by
  unfold_named_pieces
  have sharpness_pos : 0 < GET_SHARPNESS spread noise := by
    unfold GET_SHARPNESS
    linarith
  have product_pos : 0 < learning_rate * GET_SHARPNESS spread noise :=
    mul_pos learning_rate_pos sharpness_pos
  rw [abs_lt]
  constructor
  · intro inside
    linarith [inside.1]
  · intro under_two
    constructor <;> linarith

/-- **More noise starts nearer and shrinks the gap faster.** From a gain of
zero the gap is the best gain. -/
theorem more_noise_starts_nearer_and_shrinks_the_gap_faster
    (spread less_noise more_noise learning_rate : ℝ)
    (the_spread_is_positive : 0 < spread)
    (less_noise_is_not_negative : 0 ≤ less_noise)
    (there_is_more_noise : less_noise < more_noise)
    (learning_rate_pos : 0 < learning_rate) :
    let gap_at_the_start_with_less := GET_BEST_GAIN spread less_noise
    let gap_at_the_start_with_more := GET_BEST_GAIN spread more_noise
    let factor_with_less := 1 - learning_rate * GET_SHARPNESS spread less_noise
    let factor_with_more := 1 - learning_rate * GET_SHARPNESS spread more_noise
    let more_noise_starts_nearer :=
      gap_at_the_start_with_more < gap_at_the_start_with_less
    let more_noise_shrinks_faster := factor_with_more < factor_with_less
    more_noise_starts_nearer ∧ more_noise_shrinks_faster := by
  unfold_named_pieces
  unfold GET_BEST_GAIN GET_SHARPNESS
  have squares : less_noise ^ 2 < more_noise ^ 2 := by nlinarith
  have less_total_pos : 0 < spread + less_noise ^ 2 := by positivity
  constructor
  · exact div_lt_div_of_pos_left the_spread_is_positive less_total_pos
      (by linarith)
  · nlinarith

/-- **The direction with more spread is learned first.** Its factor is the
smaller one. -/
theorem the_direction_with_more_spread_is_learned_first
    (weak_spread strong_spread noise learning_rate : ℝ)
    (the_strong_direction_has_more_spread : weak_spread < strong_spread)
    (learning_rate_pos : 0 < learning_rate) :
    let sharpness_of_the_strong := GET_SHARPNESS strong_spread noise
    let sharpness_of_the_weak := GET_SHARPNESS weak_spread noise
    let factor_of_the_strong := 1 - learning_rate * sharpness_of_the_strong
    let factor_of_the_weak := 1 - learning_rate * sharpness_of_the_weak
    factor_of_the_strong < factor_of_the_weak := by
  unfold_named_pieces
  unfold GET_SHARPNESS
  nlinarith

/-- **Noise makes the clocks of two directions more alike.** The ratio of the
two sharpnesses is below the ratio of the two spreads. -/
theorem noise_makes_the_clocks_of_two_directions_more_alike
    (weak_spread strong_spread noise : ℝ)
    (the_weak_spread_is_positive : 0 < weak_spread)
    (the_strong_direction_has_more_spread : weak_spread < strong_spread)
    (there_is_noise : noise ≠ 0) :
    let sharpness_of_the_strong := GET_SHARPNESS strong_spread noise
    let sharpness_of_the_weak := GET_SHARPNESS weak_spread noise
    let ratio_with_noise := sharpness_of_the_strong / sharpness_of_the_weak
    let ratio_without_noise := strong_spread / weak_spread
    ratio_with_noise < ratio_without_noise := by
  unfold_named_pieces
  unfold GET_SHARPNESS
  have noise_squared_pos : 0 < noise ^ 2 := by positivity
  rw [div_lt_div_iff₀ (by positivity) the_weak_spread_is_positive]
  nlinarith

/-- **Weight decay is more noise.** The loss with `decay * gain²` added is the
loss at the squared noise `noise² + decay`. -/
theorem weight_decay_is_more_noise
    (spread noise decay gain : ℝ)
    (the_decay_is_not_negative : 0 ≤ decay) :
    let penalty := decay * gain ^ 2
    let loss_with_decay := GET_DENOISING_LOSS spread noise gain + penalty
    let larger_noise := √(noise ^ 2 + decay)
    loss_with_decay = GET_DENOISING_LOSS spread larger_noise gain := by
  unfold_named_pieces
  unfold GET_DENOISING_LOSS
  rw [Real.sq_sqrt (by positivity)]
  ring

/-- **Pruning a direction costs its best gain times its spread.** With the gain
set to zero the loss is the spread. -/
theorem pruning_a_direction_costs_its_best_gain_times_its_spread
    (spread noise : ℝ)
    (the_spread_is_not_negative : 0 ≤ spread)
    (there_is_noise : noise ≠ 0) :
    let loss_when_pruned := GET_DENOISING_LOSS spread noise 0
    let best_gain := GET_BEST_GAIN spread noise
    let lowest_loss := GET_DENOISING_LOSS spread noise best_gain
    let cost := loss_when_pruned - lowest_loss
    let cost_is_the_gain_times_the_spread := cost = best_gain * spread
    let cost_is_small_when_noise_is_large := cost ≤ spread ^ 2 / noise ^ 2
    cost_is_the_gain_times_the_spread ∧ cost_is_small_when_noise_is_large := by
  unfold_named_pieces
  unfold GET_DENOISING_LOSS GET_BEST_GAIN
  have noise_squared_pos : 0 < noise ^ 2 := by positivity
  have total_pos : 0 < spread + noise ^ 2 := by linarith
  have the_cost :
      (0 - 1) ^ 2 * spread + 0 ^ 2 * noise ^ 2
          - ((spread / (spread + noise ^ 2) - 1) ^ 2 * spread
              + (spread / (spread + noise ^ 2)) ^ 2 * noise ^ 2)
        = spread / (spread + noise ^ 2) * spread := by
    field_simp
    ring
  refine ⟨the_cost, ?_⟩
  rw [the_cost, div_mul_eq_mul_div, ← sq]
  exact div_le_div_of_nonneg_left (by positivity) noise_squared_pos
    (by linarith)

/-- **One gain for two noise levels is trained at the mean squared noise.** -/
theorem one_gain_for_two_noise_levels_is_trained_at_the_mean_squared_noise
    (spread first_noise second_noise gain : ℝ) :
    let first_loss := GET_DENOISING_LOSS spread first_noise gain
    let second_loss := GET_DENOISING_LOSS spread second_noise gain
    let mean_of_the_two_losses := (first_loss + second_loss) / 2
    let mean_noise := √((first_noise ^ 2 + second_noise ^ 2) / 2)  -- root mean square
    mean_of_the_two_losses = GET_DENOISING_LOSS spread mean_noise gain := by
  unfold_named_pieces
  unfold GET_DENOISING_LOSS
  rw [Real.sq_sqrt (by positivity)]
  ring

/-- **Moving the gain to another noise level costs the curvature times the
squared move.** The gain was best for the old noise and is moved to the best
gain of a new noise. -/
theorem moving_the_gain_to_another_noise_level_costs_the_curvature_times_the_squared_move
    (spread old_noise new_noise : ℝ)
    (there_is_something_to_fit : 0 < spread + old_noise ^ 2) :
    let old_best := GET_BEST_GAIN spread old_noise
    let new_best := GET_BEST_GAIN spread new_noise
    let loss_after_the_move := GET_DENOISING_LOSS spread old_noise new_best
    let loss_before_the_move := GET_DENOISING_LOSS spread old_noise old_best
    let what_is_forgotten := loss_after_the_move - loss_before_the_move
    let curvature := spread + old_noise ^ 2                  -- half the sharpness
    what_is_forgotten = curvature * (new_best - old_best) ^ 2 := by
  unfold_named_pieces
  rw [the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
      spread old_noise (GET_BEST_GAIN spread new_noise)
      there_is_something_to_fit,
    the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
      spread old_noise (GET_BEST_GAIN spread old_noise)
      there_is_something_to_fit]
  ring

/-- **With a skip the trip is the noise share.** From a start at zero, the trip
to the best model is the best gain without a skip and one minus it with a skip.
The skip is the shorter trip exactly when the squared noise is below the
spread. -/
theorem with_a_skip_the_trip_is_the_noise_share
    (spread noise : ℝ)
    (the_spread_is_not_negative : 0 ≤ spread)
    (there_is_noise : noise ≠ 0) :
    let trip_without_a_skip := |GET_BEST_GAIN spread noise - 0|      -- the gain itself is trained
    let trip_with_a_skip := |(GET_BEST_GAIN spread noise - 1) - 0|   -- the gain is 1 + residual_gain
    let signal_share := spread / (spread + noise ^ 2)
    let noise_share := noise ^ 2 / (spread + noise ^ 2)
    let without_is_the_signal_share := trip_without_a_skip = signal_share
    let with_is_the_noise_share := trip_with_a_skip = noise_share
    let the_trips_add_to_one := trip_without_a_skip + trip_with_a_skip = 1
    let the_skip_is_shorter := trip_with_a_skip < trip_without_a_skip
    let noise_is_below_the_spread := noise ^ 2 < spread
    without_is_the_signal_share
      ∧ with_is_the_noise_share
      ∧ the_trips_add_to_one
      ∧ (the_skip_is_shorter ↔ noise_is_below_the_spread) := by
  unfold_named_pieces
  have noise_squared_pos : 0 < noise ^ 2 := by positivity
  have total_pos : 0 < spread + noise ^ 2 := by linarith
  have in_range := the_best_gain_is_at_least_zero_and_below_one spread noise
    the_spread_is_not_negative there_is_noise
  have without_a_skip :
      |GET_BEST_GAIN spread noise - 0| = spread / (spread + noise ^ 2) := by
    rw [sub_zero, abs_of_nonneg in_range.1]
    rfl
  have with_a_skip :
      |(GET_BEST_GAIN spread noise - 1) - 0|
        = noise ^ 2 / (spread + noise ^ 2) := by
    rw [sub_zero, abs_of_neg (by linarith [in_range.2])]
    unfold GET_BEST_GAIN
    field_simp
    ring
  refine ⟨without_a_skip, with_a_skip, ?_, ?_⟩
  · rw [without_a_skip, with_a_skip, ← add_div, div_self total_pos.ne']
  · rw [without_a_skip, with_a_skip, div_lt_div_iff_of_pos_right total_pos]

/-- **Less noise is flatter and farther.** The sharpness falls with the noise
and the best gain, which is the trip from a start at zero, rises. -/
theorem less_noise_is_flatter_and_farther
    (spread less_noise more_noise : ℝ)
    (the_spread_is_positive : 0 < spread)
    (less_noise_is_not_negative : 0 ≤ less_noise)
    (there_is_more_noise : less_noise < more_noise) :
    let sharpness_with_less := GET_SHARPNESS spread less_noise
    let sharpness_with_more := GET_SHARPNESS spread more_noise
    let gain_with_less := GET_BEST_GAIN spread less_noise
    let gain_with_more := GET_BEST_GAIN spread more_noise
    let less_noise_is_flatter := sharpness_with_less < sharpness_with_more
    let less_noise_is_farther := gain_with_more < gain_with_less
    less_noise_is_flatter ∧ less_noise_is_farther := by
  unfold_named_pieces
  unfold GET_SHARPNESS GET_BEST_GAIN
  have squares : less_noise ^ 2 < more_noise ^ 2 := by nlinarith
  have less_total_pos : 0 < spread + less_noise ^ 2 := by positivity
  constructor
  · linarith
  · exact div_lt_div_of_pos_left the_spread_is_positive less_total_pos
      (by linarith)

/-- **A rescaled weight with its step divided by the scale squared takes the
same steps.** The gain is written as `scale * weight`, and gradient descent is
run on the weight. -/
theorem a_rescaled_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps
    (spread noise learning_rate scale weight : ℝ)
    (the_scale_is_not_zero : scale ≠ 0) :
    let gain := scale * weight
    let slope_in_the_gain := 2 * (gain - 1) * spread + 2 * gain * noise ^ 2
    let slope_in_the_weight := scale * slope_in_the_gain           -- the chain rule
    let weight_after := weight - learning_rate / scale ^ 2 * slope_in_the_weight
    scale * weight_after = TAKE_STEP spread noise learning_rate gain := by
  unfold_named_pieces
  unfold TAKE_STEP
  field_simp

/-- **A gain fitted on a sample costs at most the squared error of its spread
over the curvature.** The gain is the best one for the spread of a sample, and
is used on new points whose spread is the true one. -/
theorem a_gain_fitted_on_a_sample_costs_at_most_the_squared_error_of_its_spread_over_the_curvature
    (true_spread sample_spread noise : ℝ)
    (the_true_spread_is_not_negative : 0 ≤ true_spread)
    (the_sample_spread_is_not_negative : 0 ≤ sample_spread)
    (there_is_noise : noise ≠ 0) :
    let fitted_gain := GET_BEST_GAIN sample_spread noise
    let best_gain := GET_BEST_GAIN true_spread noise
    let fitted_loss := GET_DENOISING_LOSS true_spread noise fitted_gain
    let best_loss := GET_DENOISING_LOSS true_spread noise best_gain
    let extra_loss := fitted_loss - best_loss
    let error_of_the_spread := sample_spread - true_spread
    let sample_total := sample_spread + noise ^ 2
    let curvature := true_spread + noise ^ 2
    let exact_value :=
      noise ^ 4 * error_of_the_spread ^ 2 / (sample_total ^ 2 * curvature)
    let extra_loss_is_exactly := extra_loss = exact_value
    let extra_loss_is_at_most :=
      extra_loss ≤ error_of_the_spread ^ 2 / curvature
    extra_loss_is_exactly ∧ extra_loss_is_at_most := by
  unfold_named_pieces
  have noise_squared_pos : 0 < noise ^ 2 := by positivity
  have true_total_pos : 0 < true_spread + noise ^ 2 := by linarith
  have sample_total_pos : 0 < sample_spread + noise ^ 2 := by linarith
  have the_extra_loss :
      GET_DENOISING_LOSS true_spread noise (GET_BEST_GAIN sample_spread noise)
          - GET_DENOISING_LOSS true_spread noise
            (GET_BEST_GAIN true_spread noise)
        = noise ^ 4 * (sample_spread - true_spread) ^ 2
          / ((sample_spread + noise ^ 2) ^ 2 * (true_spread + noise ^ 2)) := by
    rw [the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
        true_spread noise (GET_BEST_GAIN sample_spread noise) true_total_pos,
      the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
        true_spread noise (GET_BEST_GAIN true_spread noise) true_total_pos]
    unfold GET_BEST_GAIN
    field_simp
    ring
  refine ⟨the_extra_loss, ?_⟩
  rw [the_extra_loss]
  have the_noise_share_is_at_most_one :
      noise ^ 4 / (sample_spread + noise ^ 2) ^ 2 ≤ 1 := by
    rw [div_le_one (by positivity)]
    nlinarith
  have as_a_product :
      noise ^ 4 * (sample_spread - true_spread) ^ 2
          / ((sample_spread + noise ^ 2) ^ 2 * (true_spread + noise ^ 2))
        = noise ^ 4 / (sample_spread + noise ^ 2) ^ 2
          * ((sample_spread - true_spread) ^ 2
            / (true_spread + noise ^ 2)) := by
    field_simp
  rw [as_a_product]
  exact mul_le_of_le_one_left (by positivity) the_noise_share_is_at_most_one

/-- **A stack of linear layers is one gain.** Each layer multiplies by its
gain. Depth adds no function to a linear denoiser. -/
theorem a_stack_of_linear_layers_is_one_gain
    (gains : List ℝ)
    (noisy_input : ℝ) :
    let multiply_by := fun gain signal : ℝ => gain * signal  -- one linear layer
    let through_the_stack := gains.foldr multiply_by noisy_input
    through_the_stack = gains.prod * noisy_input := by
  unfold_named_pieces
  induction gains with
  | nil => simp
  | cons gain rest so_far =>
    rw [List.foldr_cons, List.prod_cons, so_far]
    ring

/-- **A bell with noise added is a wider bell.** The clean points follow a bell
of variance `spread`, the kicks of noise an independent bell of variance
`noise_squared`. The noisy points follow a bell whose variance is the sum. -/
theorem a_bell_with_noise_added_is_a_wider_bell
    {Outcome : Type*} {measurable_outcomes : MeasurableSpace Outcome}
    {chance : MeasureTheory.Measure Outcome}
    (spread noise_squared : NNReal)
    (clean kick : Outcome → ℝ)
    (the_kicks_do_not_depend_on_the_points :
      ProbabilityTheory.IndepFun clean kick chance)
    (the_points_follow_a_bell :
      ProbabilityTheory.HasLaw clean
        (ProbabilityTheory.gaussianReal 0 spread) chance)
    (the_kicks_follow_a_bell :
      ProbabilityTheory.HasLaw kick
        (ProbabilityTheory.gaussianReal 0 noise_squared) chance) :
    let noisy := clean + kick
    let wider_bell :=
      ProbabilityTheory.gaussianReal 0 (spread + noise_squared)
    chance.map noisy = wider_bell := by
  unfold_named_pieces
  have sum_of_two_bells :=
    ProbabilityTheory.gaussianReal_add_gaussianReal_of_indepFun
      the_kicks_do_not_depend_on_the_points the_points_follow_a_bell
      the_kicks_follow_a_bell
  simpa using sum_of_two_bells

/-- **For a bell the ideal denoiser is the linear denoiser with the best gain.**
Tweedie's formula, the input plus `noise²` times the slope of the log density
of the noisy points, applied to a bell of variance `spread + noise²`. -/
theorem for_a_bell_the_ideal_denoiser_is_the_linear_denoiser_with_the_best_gain
    (spread noise log_of_the_height input : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2) :
    let log_density := fun place : ℝ =>
      log_of_the_height - place ^ 2 / (2 * (spread + noise ^ 2))   -- the logarithm of a bell of variance spread + noise²
    let slope_of_the_log_density := -input / (spread + noise ^ 2)
    let tweedie := input + noise ^ 2 * slope_of_the_log_density
    let the_log_density_has_that_slope :=
      HasDerivAt log_density slope_of_the_log_density input
    let linear_denoised := GET_BEST_GAIN spread noise * input
    let tweedie_is_the_linear_denoiser := tweedie = linear_denoised
    the_log_density_has_that_slope ∧ tweedie_is_the_linear_denoiser := by
  unfold_named_pieces
  have not_zero : spread + noise ^ 2 ≠ 0 := there_is_something_to_fit.ne'
  constructor
  · have the_square :
        HasDerivAt (fun place : ℝ => place ^ 2) (2 * input) input := by
      simpa using hasDerivAt_pow 2 input
    have the_square_scaled :
        HasDerivAt (fun place : ℝ => place ^ 2 / (2 * (spread + noise ^ 2)))
          (2 * input / (2 * (spread + noise ^ 2))) input :=
      the_square.div_const _
    have step :
        HasDerivAt
          (fun place : ℝ =>
            log_of_the_height - place ^ 2 / (2 * (spread + noise ^ 2)))
          (0 - 2 * input / (2 * (spread + noise ^ 2))) input :=
      (hasDerivAt_const input log_of_the_height).sub the_square_scaled
    convert step using 1
    field_simp
    ring
  · unfold GET_BEST_GAIN
    field_simp
    ring

end LinearDenoiser

end SquigglyLine
