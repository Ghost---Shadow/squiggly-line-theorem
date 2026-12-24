/-
A tent stack on a clock, with a trained last layer.

The model. The inputs are whole numbers. They are added and the sum is read on
a clock of `clock_size` places. A stack of tent layers (two ReLU units each)
turns the place into waves, one wave from each layer, and the wave of a layer
has twice the squiggles of the layer below. A skip carries every wave to the
last layer. Only the last layer is trained: one weight for each direction of
the waves, by gradient descent, with or without weight decay. This is a linear
probe on frozen features.

The file has four parts.

**The clock.** A squeeze that shares no factor with the clock size only
reorders the places.

* `a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places`. Such a
  squeeze has an inverse on the clock, so multiplying by it is one to one and
  onto.
* `summed_over_the_clock_a_squeezed_model_is_the_model`. A sum over all places
  does not depend on their order.
* `the_average_loss_over_all_shifts_is_the_same_at_every_squeeze`. Fix one
  place and let the shift run over the clock. The squeezed model is then read
  at every place once, and so is the model without the squeeze.
* `every_frequency_on_the_clock_is_the_squeeze_times_exactly_one_frequency`.
  One to one and onto, said for frequencies.
* `a_tent_layer_keeps_the_energy_of_the_wave_on_an_odd_clock`. One more tent
  layer reads the wave at twice the place. On an odd clock, 2 shares no factor
  with the clock size.
* `after_a_squeeze_that_shares_no_factor_every_table_of_labels_can_still_be_fitted`.
  The squeeze can be undone, so no two places collide: read the labels through
  the undoing.

**Whole numbers.** The squiggly line theorem is for inputs that are real
numbers. On a clock the fit has to land on a whole place.

* `rounding_the_fit_to_a_whole_place_costs_at_most_the_slope_times_the_squeeze_over_twice_the_clock`.
  The nearest whole place is at most half a place away. The squeezed model
  reads `squeeze × place / clock_size`, so half a place moves its input by
  `squeeze / (2 × clock_size)`, and the output by at most the slope limit times
  that.
* `the_two_prices_of_a_squeeze_on_a_clock_are_least_where_they_are_equal`. The
  reach of the squeezed curve is `reach / squeeze` and the price of rounding is
  `slope × squeeze / (2 × clock_size)`. Their sum is at least twice the square
  root of their product, which does not depend on the squeeze, and at the
  squeeze `√(2 × clock_size × reach / slope)` the two are equal.
* `at_the_best_squeeze_both_prices_vanish_as_the_clock_grows`. That lowest sum
  is `√(2 × reach × slope / clock_size)`, a constant over the clock size under
  a square root.
* `moving_one_place_changes_the_answer_by_at_most_the_slope_times_the_squeeze_over_the_clock`.
  One place moves the input of the model by `squeeze / clock_size`.

**The tent layer.**

* `a_tent_layer_merges_two_inputs_and_a_skip_keeps_them_apart`. The tent of
  `input` and of `1 − input` are the same number, so nothing that reads only
  the output of the layer can give the input back. The pair of the input and
  its tent tells any two inputs apart.
* `a_wave_in_two_phases_tells_every_place_of_the_circle_apart`. On a clock the
  input itself is not a wave, so the skip cannot carry it. A second copy of the
  wave, shifted by a quarter turn, does the same work. The tent says where the
  input is up to a reflection, `input` or `1 − input`. The shifted tent is not
  the same at those two, unless they are the same place. The proof goes
  through the straight pieces of the two waves.

**The trained last layer, one direction at a time.** The loss of a weight in a
direction of strength `strength` is
`strength × (weight − target)² + decay × weight²`.

* `the_loss_of_a_readout_weight_is_the_loss_of_a_linear_denoiser`. Divide the
  weight by the target. The loss is `target²` times the loss of the linear
  denoiser with the strength as its spread and the decay as its squared noise,
  and a step of gradient descent is a step of the denoiser.
* `the_readout_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap`.
  Complete the square.
* `gradient_descent_on_a_readout_weight_multiplies_its_gap_by_the_same_factor_at_every_step`
  and `the_readout_converges_exactly_when_the_step_times_the_sharpness_is_under_two`.
  The slope of a parabola is its sharpness times the gap.
* `the_direction_with_more_strength_is_learned_first` and
  `a_squeeze_that_multiplies_the_strength_of_the_target_shrinks_its_gap_faster`.
  The factor falls as the strength grows.
* `weight_decay_shrinks_a_weak_direction_more_than_a_strong_one`,
  `less_weight_decay_is_flatter_and_farther`.
* `a_floor_caps_the_noise_a_direction_lets_into_its_weight`. The noise in the
  labels along a direction enters the weight multiplied by
  `√strength / (strength + floor)`. Since `2 × √strength × √floor` is at most
  `strength + floor`, that is at most `1 / (2 × √floor)`, however weak the
  direction. Without a floor it is `1 / √strength`, which has no limit.
* `pruning_a_readout_direction_costs_at_most_its_strength_times_its_target_squared`,
  `moving_a_readout_weight_costs_the_curvature_times_the_squared_move`,
  `a_rescaled_readout_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps`.

**The noise in the weights, before and after the threshold.**

* `the_noise_in_the_weight_of_a_feature_is_set_by_what_is_left_of_it`. Take the
  other features out of one feature. What is left is orthogonal to the others.
  Its inner product with a least squares fit is the weight of the feature times
  the squared length of what is left. So the weight is the inner product of
  the labels with `what_is_left / ‖what_is_left‖²`, and noise in the labels
  enters the weight amplified by `1 / ‖what_is_left‖²`.
* `one_more_feature_can_only_shorten_what_is_left_of_a_feature`. What is left
  after one more feature is taken out is orthogonal to the difference, so by
  Pythagoras it is no longer. Before the threshold the noise in every weight
  can only grow with each feature.
* `past_the_threshold_one_more_feature_never_lengthens_the_shortest_weights`.
  The old weights with a zero for the new feature still fit. The shortest
  weights that fit are no longer than those. After the threshold the weights
  that fit the noise can only shrink with each feature.
* `on_waves_orthonormal_over_the_clock_the_error_is_the_squared_length_of_the_weights_through_the_amplitudes`.
  Parseval. The error over the whole clock of a sum of orthonormal waves is the
  sum of the squares of its coefficients. A coefficient is an amplitude times a
  weight, so with amplitudes of at most one the error is at most the squared
  length of the weights, and equal to it when every amplitude is one.
* `weights_that_fit_with_a_weak_spare_feature_for_each_training_point_are_as_long_as_the_ridge_loss_over_the_floor`.
  Give every training point its own feature of height `√floor`. Then any
  weights of the waves fit every label once the spare weights take up what is
  left, `(labels − prediction) / √floor`. Their squared length is
  `‖labels − prediction‖² / floor`. So the shortest weights that fit every
  label are the weights of the waves with the lowest ridge loss, with the
  floor as the weight decay.
-/
import Mathlib.Tactic
import Mathlib.Data.ZMod.Basic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-the-wind-tunnel».folds.Depth
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».LinearDenoiser

namespace SquigglyLine

namespace TentClock

/-! ### The clock -/

/-- **A squeeze that shares no factor with the clock reorders its places.** -/
theorem a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places
    (clock_size squeeze : ℕ)
    (no_common_factor : Nat.Coprime squeeze clock_size) :
    Function.Bijective (fun place : ZMod clock_size => (squeeze : ZMod clock_size) * place) := by
  have reorders :=
      (Units.mulLeft (ZMod.unitOfCoprime squeeze no_common_factor)).bijective
  have the_same_map :
      (⇑(Units.mulLeft (ZMod.unitOfCoprime squeeze no_common_factor)))
        = fun place : ZMod clock_size => (squeeze : ZMod clock_size) *
            place := by
    funext place
    simp [ZMod.coe_unitOfCoprime]
  rw [← the_same_map]
  exact reorders

/-- **Summed over the clock, a squeezed model is the model.** Whatever is
measured at each place, its sum over the places read through the squeeze is its
sum over the places. -/
theorem summed_over_the_clock_a_squeezed_model_is_the_model
    (clock_size squeeze : ℕ) [NeZero clock_size]
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (measured : ZMod clock_size → ℝ) :
    ∑ place, measured ((squeeze : ZMod clock_size) * place) = ∑ place, measured place :=
  (a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places
      clock_size squeeze
    no_common_factor).sum_comp measured

/-- **The average loss over all shifts is the same at every squeeze.** The
shift is the random phase of the theorem for sines. -/
theorem the_average_loss_over_all_shifts_is_the_same_at_every_squeeze
    (clock_size squeeze : ℕ) [NeZero clock_size]
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (model labels : ZMod clock_size → ℝ) :
    let loss_of_the_squeezed_model :=
      ∑ shift, ∑ place, (model ((squeeze : ZMod clock_size) * (place + shift)) - labels place) ^ 2
    let loss_of_the_model :=
      ∑ shift, ∑ place, (model (place + shift) - labels place) ^ 2
    loss_of_the_squeezed_model = loss_of_the_model := by
  unfold_named_pieces
  rw [Finset.sum_comm]
  conv_rhs => rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun place _ => ?_
  have every_place_once :
      Function.Bijective
        (fun shift : ZMod clock_size => (squeeze : ZMod clock_size) *
            (place + shift)) :=
    (a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places
        clock_size squeeze
      no_common_factor).comp (Equiv.addLeft place).bijective
  have with_the_squeeze :=
    every_place_once.sum_comp (fun read_at =>
        (model read_at - labels place) ^ 2)
  have without_the_squeeze :=
    (Equiv.addLeft place).bijective.sum_comp (fun read_at =>
        (model read_at - labels place) ^ 2)
  simp only [Equiv.coe_addLeft] at without_the_squeeze
  rw [with_the_squeeze, without_the_squeeze]

/-- **Every frequency on the clock is the squeeze times exactly one
frequency.** No frequency is lost to the squeeze, and none is reached twice. -/
theorem every_frequency_on_the_clock_is_the_squeeze_times_exactly_one_frequency
    (clock_size squeeze : ℕ)
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (target_frequency : ZMod clock_size) :
    ∃! base_frequency : ZMod clock_size,
      (squeeze : ZMod clock_size) * base_frequency = target_frequency :=
  (a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places
      clock_size squeeze
    no_common_factor).existsUnique target_frequency

/-- **A tent layer keeps the energy of the wave on an odd clock.** One more
tent layer reads the wave at twice the place. -/
theorem a_tent_layer_keeps_the_energy_of_the_wave_on_an_odd_clock
    (clock_size : ℕ) [NeZero clock_size]
    (the_clock_is_odd : Nat.Coprime 2 clock_size)
    (wave : ZMod clock_size → ℝ) :
    let energy_after_one_more_layer := ∑ place, wave (2 * place) ^ 2
    let energy_before := ∑ place, wave place ^ 2
    energy_after_one_more_layer = energy_before := by
  unfold_named_pieces
  have reordered :=
    summed_over_the_clock_a_squeezed_model_is_the_model clock_size 2
        the_clock_is_odd
      (fun place => wave place ^ 2)
  simpa using reordered

/-- **After a squeeze that shares no factor, every table of labels can still
be fitted.** No two places collide: whatever the labels are, some table read
through the squeeze gives every place its own label. -/
theorem after_a_squeeze_that_shares_no_factor_every_table_of_labels_can_still_be_fitted
    (clock_size squeeze : ℕ)
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (labels : ZMod clock_size → ℝ) :
    ∃ table : ZMod clock_size → ℝ,
      ∀ place, table ((squeeze : ZMod clock_size) * place) = labels place := by
  have reorders :=
    a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places
        clock_size squeeze
      no_common_factor
  obtain ⟨undo, undoes_the_squeeze, _⟩ :=
      Function.bijective_iff_has_inverse.mp reorders
  exact ⟨fun read_at => labels (undo read_at), fun place =>
      congrArg labels (undoes_the_squeeze place)⟩

/-! ### Whole numbers -/

/-- **Rounding the fit to a whole place costs at most the slope times the
squeeze over twice the clock.** The curve of the squeezed model passes through
the target at a place that is a real number. The nearest whole place is at most
half a place away, and there the model misses the target by at most
`slope_limit * squeeze / (2 * clock_size)`. -/
theorem rounding_the_fit_to_a_whole_place_costs_at_most_the_slope_times_the_squeeze_over_twice_the_clock
    (model : ℝ → ℝ)
    (slope_limit squeeze clock_size target real_place : ℝ)
    (the_model_has_a_slope_limit : ∀ a b, |model a - model b| ≤ slope_limit * |a - b|)
    (slope_limit_nonneg : 0 ≤ slope_limit)
    (squeeze_pos : 0 < squeeze)
    (clock_size_pos : 0 < clock_size)
    (the_curve_fits_at_the_real_place : model (squeeze * real_place / clock_size) = target) :
    let whole_place : ℤ := round real_place
    let miss_at_the_whole_place := |model (squeeze * whole_place / clock_size) - target|
    |(whole_place : ℝ) - real_place| ≤ 1 / 2
      ∧ miss_at_the_whole_place ≤ slope_limit * squeeze / (2 * clock_size) := by
  unfold_named_pieces
  have half_a_place : |(round real_place : ℝ) - real_place| ≤ 1 / 2 := by
    rw [abs_sub_comm]
    exact abs_sub_round real_place
  refine ⟨half_a_place, ?_⟩
  rw [← the_curve_fits_at_the_real_place]
  have the_inputs :
      squeeze * (round real_place : ℝ) / clock_size - squeeze * real_place /
          clock_size
        = squeeze / clock_size * ((round real_place : ℝ) - real_place) := by
    ring
  calc |model (squeeze * (round real_place : ℝ) / clock_size)
          - model (squeeze * real_place / clock_size)|
      ≤ slope_limit
          * |squeeze * (round real_place : ℝ) / clock_size -
              squeeze * real_place / clock_size| :=
        the_model_has_a_slope_limit _ _
    _ = slope_limit * (squeeze / clock_size *
        |(round real_place : ℝ) - real_place|) := by
        rw [the_inputs, abs_mul,
            abs_of_pos (div_pos squeeze_pos clock_size_pos)]
    _ ≤ slope_limit * (squeeze / clock_size * (1 / 2)) := by
        have ratio_nonneg : 0 ≤ squeeze / clock_size :=
            (div_pos squeeze_pos clock_size_pos).le
        gcongr
    _ = slope_limit * squeeze / (2 * clock_size) := by
        field_simp

/-- **The two prices of a squeeze on a clock are least where they are equal.**
The reach of the squeezed curve falls as `reach / squeeze`. The price of
rounding to a whole place rises as `slope_limit * squeeze / (2 * clock_size)`.
Their sum is never below `√(2 * reach * slope_limit / clock_size)`, and the two
are equal at the squeeze `√(2 * clock_size * reach / slope_limit)`. -/
theorem the_two_prices_of_a_squeeze_on_a_clock_are_least_where_they_are_equal
    (reach slope_limit clock_size squeeze : ℝ)
    (reach_pos : 0 < reach)
    (slope_limit_pos : 0 < slope_limit)
    (clock_size_pos : 0 < clock_size)
    (squeeze_pos : 0 < squeeze) :
    let price_of_the_reach := fun any_squeeze : ℝ => reach / any_squeeze
    let price_of_rounding := fun any_squeeze : ℝ => slope_limit * any_squeeze / (2 * clock_size)
    let best_squeeze := √(2 * clock_size * reach / slope_limit)
    √(2 * reach * slope_limit / clock_size) ≤ price_of_the_reach squeeze + price_of_rounding squeeze
      ∧ price_of_the_reach best_squeeze = price_of_rounding best_squeeze := by
  unfold_named_pieces
  constructor
  · rw [Real.sqrt_le_left (by positivity)]
    have the_product :
        reach / squeeze * (slope_limit * squeeze / (2 * clock_size))
          = reach * slope_limit / (2 * clock_size) := by
      field_simp
    have twice_the_product :
        2 * reach * slope_limit / clock_size
          = 4 * (reach / squeeze * (slope_limit * squeeze /
              (2 * clock_size))) := by
      rw [the_product]
      field_simp
      ring
    rw [twice_the_product]
    nlinarith [sq_nonneg (reach / squeeze - slope_limit * squeeze /
        (2 * clock_size))]
  · have under_the_root_pos : 0 < 2 * clock_size * reach / slope_limit :=
        by positivity
    have best_pos : 0 < √(2 * clock_size * reach / slope_limit) :=
        Real.sqrt_pos.mpr under_the_root_pos
    have best_squared :
        √(2 * clock_size * reach / slope_limit) ^ 2 =
            2 * clock_size * reach / slope_limit :=
      Real.sq_sqrt under_the_root_pos.le
    rw [div_eq_div_iff best_pos.ne' (by positivity)]
    have rearranged :
        slope_limit * √(2 * clock_size * reach / slope_limit)
            * √(2 * clock_size * reach / slope_limit)
          = slope_limit * √(2 * clock_size * reach / slope_limit) ^ 2 := by
      ring
    rw [rearranged, best_squared]
    field_simp

/-- **At the best squeeze both prices vanish as the clock grows.** The lowest
sum of the two prices is `√(2 * reach * slope_limit / clock_size)`. -/
theorem at_the_best_squeeze_both_prices_vanish_as_the_clock_grows
    (reach slope_limit : ℝ) :
    Filter.Tendsto (fun clock_size : ℕ => √(2 * reach * slope_limit / clock_size))
      Filter.atTop (nhds 0) := by
  have under_the_root :
      Filter.Tendsto (fun clock_size :
          ℕ => 2 * reach * slope_limit / (clock_size : ℝ))
        Filter.atTop (nhds 0) :=
    tendsto_const_div_atTop_nhds_zero_nat (2 * reach * slope_limit)
  have the_root := (Real.continuous_sqrt.tendsto 0).comp under_the_root
  rw [Real.sqrt_zero] at the_root
  exact the_root

/-- **Moving one place changes the answer by at most the slope times the
squeeze over the clock.** This is what the squeeze costs in robustness: the
smallest change of a whole-number input is one place. -/
theorem moving_one_place_changes_the_answer_by_at_most_the_slope_times_the_squeeze_over_the_clock
    (model : ℝ → ℝ)
    (slope_limit squeeze clock_size place : ℝ)
    (the_model_has_a_slope_limit : ∀ a b, |model a - model b| ≤ slope_limit * |a - b|)
    (squeeze_pos : 0 < squeeze)
    (clock_size_pos : 0 < clock_size) :
    let change_of_the_answer :=
      |model (squeeze * (place + 1) / clock_size) - model (squeeze * place / clock_size)|
    change_of_the_answer ≤ slope_limit * squeeze / clock_size := by
  unfold_named_pieces
  have one_step :=
    the_model_has_a_slope_limit (squeeze * (place + 1) / clock_size)
        (squeeze * place / clock_size)
  have the_inputs :
      squeeze * (place + 1) / clock_size - squeeze * place / clock_size =
          squeeze / clock_size := by
    ring
  rw [the_inputs, abs_of_pos (div_pos squeeze_pos clock_size_pos)] at one_step
  calc |model (squeeze * (place + 1) / clock_size) -
      model (squeeze * place / clock_size)|
      ≤ slope_limit * (squeeze / clock_size) := one_step
    _ = slope_limit * squeeze / clock_size := by ring

/-! ### The tent layer -/

/-- **A tent layer merges two inputs, and a skip keeps them apart.** On the
unit interval the tent of `input` and of `1 - input` are equal. So no readout
of the layer alone gives the input back. The pair of the input and its tent
tells any two inputs apart. -/
theorem a_tent_layer_merges_two_inputs_and_a_skip_keeps_them_apart :
    (∀ input ∈ Set.Icc (0 : ℝ) 1, APPLY_TENT input = APPLY_TENT (1 - input))
      ∧ (∀ readout : ℝ → ℝ, ∃ input ∈ Set.Icc (0 : ℝ) 1, readout (APPLY_TENT input) ≠ input)
      ∧ Function.Injective (fun input : ℝ => (input, APPLY_TENT input)) := by
  have merges : ∀ input ∈ Set.Icc (0 : ℝ) 1, APPLY_TENT input =
      APPLY_TENT (1 - input) := by
    intro input in_unit
    obtain ⟨input_nonneg, input_le_one⟩ := in_unit
    simp only [APPLY_TENT, max_def]
    split_ifs <;> linarith
  refine ⟨merges, ?_, ?_⟩
  · intro readout
    by_contra gives_every_input_back
    push Not at gives_every_input_back
    have at_zero := gives_every_input_back 0 ⟨le_refl _, zero_le_one⟩
    have at_one := gives_every_input_back 1 ⟨zero_le_one, le_refl _⟩
    have merged := merges 0 ⟨le_refl _, zero_le_one⟩
    rw [sub_zero] at merged
    rw [merged] at at_zero
    linarith
  · intro first second same_pair
    exact (Prod.mk.inj same_pair).1

/-- What the tent and the tent of the place a quarter turn on are, on each of
the four quarters of the circle. -/
lemma the_two_waves_on_each_quarter_of_the_circle
    (place : ℝ)
    (nonneg : 0 ≤ place)
    (below_one : place < 1) :
    let wave := APPLY_TENT place
    let shifted_wave := APPLY_TENT (Int.fract (place + 1 / 4))
    let first_quarter_case :=
      place < 1 / 4 ∧ wave = 2 * place
        ∧ shifted_wave = 2 * place + 1 / 2
    let second_quarter_case :=
      1 / 4 ≤ place ∧ place < 1 / 2 ∧ wave = 2 * place
        ∧ shifted_wave = 3 / 2 - 2 * place
    let third_quarter_case :=
      1 / 2 ≤ place ∧ place < 3 / 4 ∧ wave = 2 - 2 * place
        ∧ shifted_wave = 3 / 2 - 2 * place
    let fourth_quarter_case :=
      3 / 4 ≤ place ∧ wave = 2 - 2 * place
        ∧ shifted_wave = 2 * place - 3 / 2
    first_quarter_case ∨ second_quarter_case
      ∨ third_quarter_case ∨ fourth_quarter_case := by
  unfold_named_pieces
  have shift_stays_inside : ∀ place : ℝ, 0 ≤ place → place < 3 / 4 →
      Int.fract (place + 1 / 4) = place + 1 / 4 := fun place nonneg below =>
    Int.fract_eq_self.mpr ⟨by linarith, by linarith⟩
  have shift_wraps_around : ∀ place : ℝ, 3 / 4 ≤ place → place < 1 →
      Int.fract (place + 1 / 4) = place - 3 / 4 := by
    intro place above below
    rw [Int.fract_eq_iff]
    exact ⟨by linarith, by linarith, ⟨1, by push_cast; ring⟩⟩
  have tent_rises : ∀ place : ℝ, 0 ≤ place → place ≤ 1 / 2 →
      APPLY_TENT place = 2 * place := by
    intro place nonneg below
    simp only [APPLY_TENT, max_def]
    split_ifs <;> linarith
  have tent_falls : ∀ place : ℝ, 1 / 2 ≤ place → place ≤ 1 →
      APPLY_TENT place = 2 - 2 * place := by
    intro place above below
    simp only [APPLY_TENT, max_def]
    split_ifs <;> linarith
  rcases lt_or_ge place (1 / 4) with first_quarter | past_first
  · left
    refine ⟨first_quarter, tent_rises place nonneg (by linarith), ?_⟩
    rw [shift_stays_inside place nonneg (by linarith),
      tent_rises _ (by linarith) (by linarith)]
    ring
  rcases lt_or_ge place (1 / 2) with second_quarter | past_second
  · right; left
    refine ⟨past_first, second_quarter,
        tent_rises place nonneg second_quarter.le, ?_⟩
    rw [shift_stays_inside place nonneg (by linarith),
      tent_falls _ (by linarith) (by linarith)]
    ring
  rcases lt_or_ge place (3 / 4) with third_quarter | past_third
  · right; right; left
    refine ⟨past_second, third_quarter,
        tent_falls place past_second below_one.le, ?_⟩
    rw [shift_stays_inside place nonneg third_quarter,
      tent_falls _ (by linarith) (by linarith)]
    ring
  · right; right; right
    refine ⟨past_third, tent_falls place (by linarith) below_one.le, ?_⟩
    rw [shift_wraps_around place past_third below_one,
      tent_rises _ (by linarith) (by linarith)]
    ring

/-- **A wave in two phases tells every place of the circle apart.** The place
is a number in `[0, 1)`, read around the circle. The tent wave alone gives the
same height at `place` and at `1 - place`. With the tent wave shifted by a
quarter turn beside it, two places with the same two heights are the same
place. This is the pair of a cosine and a sine, made of tents. -/
theorem a_wave_in_two_phases_tells_every_place_of_the_circle_apart
    (first_place second_place : ℝ)
    (first_on_the_circle : first_place ∈ Set.Ico (0 : ℝ) 1)
    (second_on_the_circle : second_place ∈ Set.Ico (0 : ℝ) 1)
    (same_height_of_the_wave : APPLY_TENT first_place = APPLY_TENT second_place)
    (same_height_of_the_shifted_wave :
      APPLY_TENT (Int.fract (first_place + 1 / 4)) = APPLY_TENT (Int.fract (second_place + 1 / 4))) :
    first_place = second_place := by
  obtain ⟨first_nonneg, first_below_one⟩ := first_on_the_circle
  obtain ⟨second_nonneg, second_below_one⟩ := second_on_the_circle
  rcases the_two_waves_on_each_quarter_of_the_circle first_place first_nonneg
      first_below_one with
    ⟨_, first_wave, first_shifted⟩ | ⟨_, _, first_wave, first_shifted⟩
      | ⟨_, _, first_wave, first_shifted⟩ | ⟨_, first_wave, first_shifted⟩ <;>
  rcases the_two_waves_on_each_quarter_of_the_circle second_place second_nonneg
      second_below_one with
    ⟨_, second_wave, second_shifted⟩ | ⟨_, _, second_wave, second_shifted⟩
      | ⟨_, _, second_wave, second_shifted⟩ | ⟨_, second_wave,
          second_shifted⟩ <;>
  linarith

/-! ### The trained last layer, one direction at a time -/

/-- The loss of one weight of the last layer, in a direction of the features
with the strength `strength`, when the weight that fits is `target`.

    PyTorch: `strength * (weight - target) ** 2 + decay * weight ** 2` -/
def GET_READOUT_LOSS (strength decay target weight : ℝ) : ℝ :=
  strength * (weight - target) ^ 2 + decay * weight ^ 2

/-- The weight with the lowest loss (ridge regression in one direction).

    Python: `strength * target / (strength + decay)` -/
noncomputable def GET_BEST_WEIGHT (strength decay target : ℝ) : ℝ :=
  strength * target / (strength + decay)

/-- One step of gradient descent on the loss of a weight.

    PyTorch: `weight -= learning_rate * weight.grad` -/
def TAKE_READOUT_STEP (strength decay target learning_rate weight : ℝ) : ℝ :=
  weight - learning_rate * (2 * strength * (weight - target) +
      2 * decay * weight)

/-- **The loss of a readout weight is the loss of a linear denoiser.** With the
weight divided by the target, the strength as the spread and the decay as the
squared noise. A step of gradient descent on the weight is a step of the
denoiser. -/
theorem the_loss_of_a_readout_weight_is_the_loss_of_a_linear_denoiser
    (strength decay target learning_rate weight : ℝ)
    (the_decay_is_not_negative : 0 ≤ decay)
    (there_is_a_target : target ≠ 0) :
    let gain := weight / target
    let noise := √decay
    GET_READOUT_LOSS strength decay target weight
        = target ^ 2 * LinearDenoiser.GET_DENOISING_LOSS strength noise gain
      ∧ TAKE_READOUT_STEP strength decay target learning_rate weight
        = target * LinearDenoiser.TAKE_STEP strength noise learning_rate gain := by
  unfold_named_pieces
  unfold GET_READOUT_LOSS TAKE_READOUT_STEP LinearDenoiser.GET_DENOISING_LOSS
    LinearDenoiser.TAKE_STEP
  rw [Real.sq_sqrt the_decay_is_not_negative]
  constructor <;> field_simp

/-- **The readout loss is its lowest value plus the curvature times the squared
gap.** -/
theorem the_readout_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
    (strength decay target weight : ℝ)
    (there_is_something_to_fit : 0 < strength + decay) :
    let best_weight := GET_BEST_WEIGHT strength decay target
    let lowest_loss := strength * decay * target ^ 2 / (strength + decay)
    let curvature := strength + decay
    GET_READOUT_LOSS strength decay target weight
      = lowest_loss + curvature * (weight - best_weight) ^ 2 := by
  unfold_named_pieces
  unfold GET_READOUT_LOSS GET_BEST_WEIGHT
  have not_zero : strength + decay ≠ 0 := there_is_something_to_fit.ne'
  field_simp
  ring

/-- **Gradient descent on a readout weight multiplies its gap by the same
factor at every step.** The factor is one minus the learning rate times the
sharpness `2 * (strength + decay)`. -/
theorem gradient_descent_on_a_readout_weight_multiplies_its_gap_by_the_same_factor_at_every_step
    (strength decay target learning_rate start_weight : ℝ)
    (there_is_something_to_fit : 0 < strength + decay)
    (steps : ℕ) :
    let best_weight := GET_BEST_WEIGHT strength decay target
    let sharpness := 2 * (strength + decay)
    let factor := 1 - learning_rate * sharpness
    let weight_after := (TAKE_READOUT_STEP strength decay target learning_rate)^[steps] start_weight
    weight_after - best_weight = factor ^ steps * (start_weight - best_weight) := by
  unfold_named_pieces
  have not_zero : strength + decay ≠ 0 := there_is_something_to_fit.ne'
  have one_step (weight : ℝ) :
      TAKE_READOUT_STEP strength decay target learning_rate weight
          - GET_BEST_WEIGHT strength decay target
        = (1 - learning_rate * (2 * (strength + decay)))
          * (weight - GET_BEST_WEIGHT strength decay target) := by
    unfold TAKE_READOUT_STEP GET_BEST_WEIGHT
    field_simp
    ring
  induction steps with
  | zero => simp
  | succ steps so_far =>
    rw [Function.iterate_succ_apply', one_step, so_far]
    ring

/-- **The readout converges exactly when the step times the sharpness is under
two.** -/
theorem the_readout_converges_exactly_when_the_step_times_the_sharpness_is_under_two
    (strength decay learning_rate : ℝ)
    (there_is_something_to_fit : 0 < strength + decay)
    (learning_rate_pos : 0 < learning_rate) :
    let sharpness := 2 * (strength + decay)
    let factor := 1 - learning_rate * sharpness
    |factor| < 1 ↔ learning_rate * sharpness < 2 := by
  unfold_named_pieces
  have product_pos : 0 < learning_rate * (2 * (strength + decay)) :=
      by positivity
  rw [abs_lt]
  constructor
  · intro inside
    linarith [inside.1]
  · intro under_two
    constructor <;> linarith

/-- **The direction with more strength is learned first.** Its factor is the
smaller one. -/
theorem the_direction_with_more_strength_is_learned_first
    (weak_strength strong_strength decay learning_rate : ℝ)
    (the_strong_direction_is_stronger : weak_strength < strong_strength)
    (learning_rate_pos : 0 < learning_rate) :
    let factor_of_the_strong := 1 - learning_rate * (2 * (strong_strength + decay))
    let factor_of_the_weak := 1 - learning_rate * (2 * (weak_strength + decay))
    factor_of_the_strong < factor_of_the_weak := by
  unfold_named_pieces
  nlinarith

/-- **A squeeze that multiplies the strength of the target shrinks its gap
faster.** With amplitudes of one over the frequency, a squeeze multiplies the
strength of the frequencies it reaches by its square. -/
theorem a_squeeze_that_multiplies_the_strength_of_the_target_shrinks_its_gap_faster
    (strength decay learning_rate squeeze : ℝ)
    (strength_pos : 0 < strength)
    (the_squeeze_is_above_one : 1 < squeeze)
    (learning_rate_pos : 0 < learning_rate) :
    let strength_after_the_squeeze := squeeze ^ 2 * strength
    let factor_after_the_squeeze := 1 - learning_rate * (2 * (strength_after_the_squeeze + decay))
    let factor_before := 1 - learning_rate * (2 * (strength + decay))
    factor_after_the_squeeze < factor_before := by
  unfold_named_pieces
  have squeeze_squared_above_one : 1 < squeeze ^ 2 := by nlinarith
  have stronger : strength < squeeze ^ 2 * strength := by
    nlinarith [mul_pos (sub_pos.mpr squeeze_squared_above_one) strength_pos]
  nlinarith

/-- **Weight decay shrinks a weak direction more than a strong one.** The best
weight is the target times `strength / (strength + decay)`. -/
theorem weight_decay_shrinks_a_weak_direction_more_than_a_strong_one
    (weak_strength strong_strength decay target : ℝ)
    (weak_strength_pos : 0 < weak_strength)
    (the_strong_direction_is_stronger : weak_strength < strong_strength)
    (decay_pos : 0 < decay) :
    let kept_share := fun strength : ℝ => strength / (strength + decay)
    GET_BEST_WEIGHT strong_strength decay target = kept_share strong_strength * target
      ∧ kept_share weak_strength < kept_share strong_strength
      ∧ kept_share strong_strength < 1 := by
  unfold_named_pieces
  unfold GET_BEST_WEIGHT
  have weak_total_pos : 0 < weak_strength + decay := by linarith
  have strong_total_pos : 0 < strong_strength + decay := by linarith
  refine ⟨by ring, ?_, ?_⟩
  · rw [div_lt_div_iff₀ weak_total_pos strong_total_pos]
    nlinarith
  · rw [div_lt_one strong_total_pos]
    linarith

/-- **Less weight decay is flatter and farther.** The sharpness is smaller and
the best weight is farther from a start at zero. -/
theorem less_weight_decay_is_flatter_and_farther
    (strength less_decay more_decay target : ℝ)
    (strength_pos : 0 < strength)
    (less_decay_is_not_negative : 0 ≤ less_decay)
    (there_is_more_decay : less_decay < more_decay)
    (there_is_a_target : target ≠ 0) :
    let sharpness := fun decay : ℝ => 2 * (strength + decay)
    sharpness less_decay < sharpness more_decay
      ∧ |GET_BEST_WEIGHT strength more_decay target| < |GET_BEST_WEIGHT strength less_decay target| := by
  unfold_named_pieces
  unfold GET_BEST_WEIGHT
  have less_total_pos : 0 < strength + less_decay := by linarith
  have more_total_pos : 0 < strength + more_decay := by linarith
  have target_size_pos : 0 < |target| := abs_pos.mpr there_is_a_target
  constructor
  · linarith
  · rw [abs_div, abs_div, abs_mul, abs_of_pos strength_pos,
        abs_of_pos less_total_pos,
      abs_of_pos more_total_pos, div_lt_div_iff₀ more_total_pos less_total_pos]
    nlinarith [mul_pos strength_pos target_size_pos]

/-- **A floor caps the noise a direction lets into its weight.** Noise in the
labels along a direction enters the weight multiplied by
`√strength / (strength + floor)`. That is at most `1 / (2 * √floor)`, however
weak the direction, and never above the `1 / √strength` of a fit with no
floor. -/
theorem a_floor_caps_the_noise_a_direction_lets_into_its_weight
    (strength floor : ℝ)
    (strength_pos : 0 < strength)
    (floor_pos : 0 < floor) :
    let amplification_with_the_floor := √strength / (strength + floor)
    let amplification_without_a_floor := 1 / √strength
    amplification_with_the_floor ≤ 1 / (2 * √floor)
      ∧ amplification_with_the_floor ≤ amplification_without_a_floor := by
  unfold_named_pieces
  have root_strength_pos : 0 < √strength := Real.sqrt_pos.mpr strength_pos
  have root_floor_pos : 0 < √floor := Real.sqrt_pos.mpr floor_pos
  have root_strength_squared : √strength ^ 2 = strength :=
      Real.sq_sqrt strength_pos.le
  have root_floor_squared : √floor ^ 2 = floor := Real.sq_sqrt floor_pos.le
  have total_pos : 0 < strength + floor := by linarith
  constructor
  · rw [div_le_div_iff₀ total_pos (by positivity)]
    nlinarith [sq_nonneg (√strength - √floor)]
  · rw [div_le_div_iff₀ total_pos root_strength_pos]
    nlinarith

/-- **Pruning a readout direction costs at most its strength times its target
squared.** A direction of no strength costs nothing to drop. -/
theorem pruning_a_readout_direction_costs_at_most_its_strength_times_its_target_squared
    (strength decay target : ℝ)
    (the_strength_is_not_negative : 0 ≤ strength)
    (the_decay_is_not_negative : 0 ≤ decay)
    (there_is_something_to_fit : 0 < strength + decay) :
    let loss_when_pruned := GET_READOUT_LOSS strength decay target 0
    let lowest_loss := GET_READOUT_LOSS strength decay target (GET_BEST_WEIGHT strength decay target)
    let cost := loss_when_pruned - lowest_loss
    cost = strength ^ 2 * target ^ 2 / (strength + decay) ∧ cost ≤ strength * target ^ 2 := by
  unfold_named_pieces
  have not_zero : strength + decay ≠ 0 := there_is_something_to_fit.ne'
  have the_cost :
      GET_READOUT_LOSS strength decay target 0
          - GET_READOUT_LOSS strength decay target
              (GET_BEST_WEIGHT strength decay target)
        = strength ^ 2 * target ^ 2 / (strength + decay) := by
    unfold GET_READOUT_LOSS GET_BEST_WEIGHT
    field_simp
    ring
  refine ⟨the_cost, ?_⟩
  rw [the_cost, div_le_iff₀ there_is_something_to_fit]
  nlinarith
      [mul_nonneg (mul_nonneg the_strength_is_not_negative
      the_decay_is_not_negative)
    (sq_nonneg target)]

/-- **Moving a readout weight costs the curvature times the squared move.**
This is what is forgotten when the weight is moved away from its best value by
later training. -/
theorem moving_a_readout_weight_costs_the_curvature_times_the_squared_move
    (strength decay target move : ℝ)
    (there_is_something_to_fit : 0 < strength + decay) :
    let best_weight := GET_BEST_WEIGHT strength decay target
    let what_is_forgotten :=
      GET_READOUT_LOSS strength decay target (best_weight + move)
        - GET_READOUT_LOSS strength decay target best_weight
    what_is_forgotten = (strength + decay) * move ^ 2 := by
  unfold_named_pieces
  rw [the_readout_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap strength decay
      target _ there_is_something_to_fit,
    the_readout_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap strength decay
      target (GET_BEST_WEIGHT strength decay target) there_is_something_to_fit]
  ring

/-- **A rescaled readout weight with its step divided by the scale squared
takes the same steps.** The weight is written as `scale * inner_weight`. The
sharpness in the inner weight is `scale²` times the sharpness in the weight,
and the product of the learning rate and the sharpness is the same. -/
theorem a_rescaled_readout_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps
    (strength decay target learning_rate scale inner_weight : ℝ)
    (the_scale_is_not_zero : scale ≠ 0) :
    let weight := scale * inner_weight
    let slope_in_the_weight := 2 * strength * (weight - target) + 2 * decay * weight
    let slope_in_the_inner_weight := scale * slope_in_the_weight       -- the chain rule
    let inner_weight_after := inner_weight - learning_rate / scale ^ 2 * slope_in_the_inner_weight
    let sharpness_in_the_weight := 2 * (strength + decay)
    let sharpness_in_the_inner_weight := scale ^ 2 * sharpness_in_the_weight
    scale * inner_weight_after = TAKE_READOUT_STEP strength decay target learning_rate weight
      ∧ learning_rate / scale ^ 2 * sharpness_in_the_inner_weight
        = learning_rate * sharpness_in_the_weight := by
  unfold_named_pieces
  unfold TAKE_READOUT_STEP
  constructor <;> field_simp

/-! ### The noise in the weights, before and after the threshold -/

variable {Outputs : Type*} [NormedAddCommGroup Outputs]
    [InnerProductSpace ℝ Outputs]

/-- **The noise in the weight of a feature is set by what is left of it.** Take
the other features out of the chosen feature; `what_is_left` is orthogonal to
them. For a least squares fit, the weight of the chosen feature is the inner
product of the labels with `what_is_left / ‖what_is_left‖²`. So noise in the
labels enters that weight amplified by `1 / ‖what_is_left‖²`. -/
theorem the_noise_in_the_weight_of_a_feature_is_set_by_what_is_left_of_it
    {feature_count : ℕ}
    (features : Fin feature_count → Outputs)
    (weights : Fin feature_count → ℝ)
    (labels : Outputs)
    (chosen : Fin feature_count)
    (taken_out : Fin feature_count → ℝ)
    (what_is_left : Outputs)
    (the_fit_is_least_squares :
      ∀ feature, inner ℝ (features feature) (labels - ∑ i, weights i • features i) = 0)
    (the_others_are_taken_out :
      what_is_left = features chosen - ∑ i, taken_out i • features i)
    (nothing_of_the_chosen_is_taken_out : taken_out chosen = 0)
    (what_is_left_is_orthogonal_to_the_others :
      ∀ other, other ≠ chosen → inner ℝ what_is_left (features other) = 0)
    (something_is_left : what_is_left ≠ 0) :
    let influence := (1 / ‖what_is_left‖ ^ 2) • what_is_left
    let amplification := ‖influence‖ ^ 2
    weights chosen = inner ℝ influence labels ∧ amplification = 1 / ‖what_is_left‖ ^ 2 := by
  unfold_named_pieces
  have length_pos : 0 < ‖what_is_left‖ := norm_pos_iff.mpr something_is_left
  have orthogonal_to_the_residual :
      inner ℝ what_is_left (labels - ∑ i, weights i • features i) = 0 := by
    rw [the_others_are_taken_out, inner_sub_left, sum_inner]
    simp [real_inner_smul_left, the_fit_is_least_squares]
  have the_taken_out_part_is_orthogonal :
      inner ℝ what_is_left (∑ i, taken_out i • features i) = 0 := by
    rw [inner_sum]
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [real_inner_smul_right]
    by_cases is_chosen : i = chosen
    · rw [is_chosen, nothing_of_the_chosen_is_taken_out, zero_mul]
    · rw [what_is_left_is_orthogonal_to_the_others i is_chosen, mul_zero]
  have overlap_with_the_chosen :
      inner ℝ what_is_left (features chosen) = ‖what_is_left‖ ^ 2 := by
    have the_chosen : features chosen = what_is_left + ∑ i,
        taken_out i • features i := by
      rw [the_others_are_taken_out]
      abel
    rw [the_chosen, inner_add_right, the_taken_out_part_is_orthogonal, add_zero,
      real_inner_self_eq_norm_sq]
  have with_the_fit :
      inner ℝ what_is_left (∑ i, weights i • features i) =
          weights chosen * ‖what_is_left‖ ^ 2 := by
    rw [inner_sum, Finset.sum_eq_single chosen]
    · rw [real_inner_smul_right, overlap_with_the_chosen]
    · intro other _ is_other
      rw [real_inner_smul_right, what_is_left_is_orthogonal_to_the_others other
          is_other, mul_zero]
    · intro not_there
      exact absurd (Finset.mem_univ chosen) not_there
  have with_the_labels :
      inner ℝ what_is_left labels = weights chosen * ‖what_is_left‖ ^ 2 := by
    have split : labels = (labels - ∑ i, weights i • features i) + ∑ i,
        weights i • features i := by
      abel
    rw [split, inner_add_right, orthogonal_to_the_residual, zero_add,
        with_the_fit]
  constructor
  · rw [real_inner_smul_left, with_the_labels]
    field_simp
  · rw [norm_smul, Real.norm_of_nonneg (by positivity)]
    field_simp

/-- **One more feature can only shorten what is left of a feature.** With one
more feature taken out, what is left is orthogonal to the difference, which is
made of the other features. So it is no longer than before, and the noise that
enters the weight is amplified at least as much. -/
theorem one_more_feature_can_only_shorten_what_is_left_of_a_feature
    {Feature : Type*}
    (others_and_the_new_one : Finset Feature)
    (features : Feature → Outputs)
    (difference_weights : Feature → ℝ)
    (what_is_left what_is_left_with_one_more : Outputs)
    (the_difference_is_made_of_the_other_features :
      what_is_left - what_is_left_with_one_more
        = ∑ i ∈ others_and_the_new_one, difference_weights i • features i)
    (with_one_more_it_is_orthogonal_to_them :
      ∀ i ∈ others_and_the_new_one, inner ℝ what_is_left_with_one_more (features i) = 0)
    (something_is_left : what_is_left_with_one_more ≠ 0) :
    ‖what_is_left_with_one_more‖ ≤ ‖what_is_left‖
      ∧ 1 / ‖what_is_left‖ ^ 2 ≤ 1 / ‖what_is_left_with_one_more‖ ^ 2 := by
  have orthogonal_to_the_difference :
      inner ℝ what_is_left_with_one_more (what_is_left -
          what_is_left_with_one_more) = 0 := by
    rw [the_difference_is_made_of_the_other_features, inner_sum]
    refine Finset.sum_eq_zero fun i is_one_of_them => ?_
    rw [real_inner_smul_right, with_one_more_it_is_orthogonal_to_them i
        is_one_of_them, mul_zero]
  have pythagoras :
      ‖what_is_left‖ ^ 2
        = ‖what_is_left_with_one_more‖ ^ 2 +
            ‖what_is_left - what_is_left_with_one_more‖ ^ 2 := by
    have split :
        what_is_left = what_is_left_with_one_more +
            (what_is_left - what_is_left_with_one_more) := by
      abel
    conv_lhs => rw [split]
    rw [norm_add_sq_real, orthogonal_to_the_difference]
    ring
  have squares :
      ‖what_is_left_with_one_more‖ ^ 2 ≤ ‖what_is_left‖ ^ 2 := by
    rw [pythagoras]
    linarith [sq_nonneg ‖what_is_left - what_is_left_with_one_more‖]
  have shorter : ‖what_is_left_with_one_more‖ ≤ ‖what_is_left‖ :=
    (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp squares
  have length_pos : 0 < ‖what_is_left_with_one_more‖ :=
      norm_pos_iff.mpr something_is_left
  exact ⟨shorter, one_div_le_one_div_of_le (by positivity) squares⟩

/-- **Past the threshold one more feature never lengthens the shortest
weights.** The weights that fit the labels with the old features still fit with
a zero for the new feature. So the shortest weights that fit with one more
feature are no longer. The labels can be pure noise. -/
theorem past_the_threshold_one_more_feature_never_lengthens_the_shortest_weights
    {feature_count : ℕ}
    (features : Fin (feature_count + 1) → Outputs)
    (labels : Outputs)
    (weights : Fin feature_count → ℝ)
    (shortest_with_one_more : Fin (feature_count + 1) → ℝ)
    (the_old_weights_fit : ∑ i, weights i • features i.castSucc = labels)
    (it_is_the_shortest_that_fits :
      ∀ other : Fin (feature_count + 1) → ℝ, ∑ i, other i • features i = labels →
        ∑ i, shortest_with_one_more i ^ 2 ≤ ∑ i, other i ^ 2) :
    ∑ i, shortest_with_one_more i ^ 2 ≤ ∑ i, weights i ^ 2 := by
  have with_a_zero := it_is_the_shortest_that_fits (Fin.snoc weights 0) (by
    rw [Fin.sum_univ_castSucc]
    simp [the_old_weights_fit])
  have the_zero_adds_no_length :
      ∑ i, (Fin.snoc weights 0 : Fin (feature_count + 1) → ℝ) i ^ 2 =
          ∑ i, weights i ^ 2 := by
    rw [Fin.sum_univ_castSucc]
    simp
  rw [the_zero_adds_no_length] at with_a_zero
  exact with_a_zero

/-- **On waves orthonormal over the clock, the error is the squared length of
the weights through the amplitudes.** The error over the whole clock is the sum
of the squares of `amplitude * weight_error`. With no amplitude above one it is
at most the squared length of the weight errors. -/
theorem on_waves_orthonormal_over_the_clock_the_error_is_the_squared_length_of_the_weights_through_the_amplitudes
    {feature_count : ℕ}
    (waves : Fin feature_count → Outputs)
    (the_waves_are_orthonormal : Orthonormal ℝ waves)
    (amplitudes weight_errors : Fin feature_count → ℝ)
    (no_amplitude_is_above_one : ∀ i, |amplitudes i| ≤ 1) :
    let error_over_the_clock := ‖∑ i, (amplitudes i * weight_errors i) • waves i‖ ^ 2
    error_over_the_clock = ∑ i, (amplitudes i * weight_errors i) ^ 2
      ∧ error_over_the_clock ≤ ∑ i, weight_errors i ^ 2 := by
  unfold_named_pieces
  have parseval :
      ‖∑ i, (amplitudes i * weight_errors i) • waves i‖ ^ 2
        = ∑ i, (amplitudes i * weight_errors i) ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, the_waves_are_orthonormal.inner_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp [sq]
  refine ⟨parseval, ?_⟩
  rw [parseval]
  refine Finset.sum_le_sum fun i _ => ?_
  have amplitude_squared_at_most_one : amplitudes i ^ 2 ≤ 1 := by
    rw [← sq_abs]
    exact pow_le_one₀ (abs_nonneg _) (no_amplitude_is_above_one i)
  rw [mul_pow]
  nlinarith [sq_nonneg (weight_errors i)]

/-- **Weights that fit with a weak spare feature for each training point are as
long as the ridge loss over the floor.** Each training point has its own
feature of height `√floor`. Any weights of the waves then fit every label, and
the squared length of all the weights is the ridge loss of the weights of the
waves, with the floor as the weight decay, divided by the floor. So the
shortest weights that fit every label are those of ridge regression. -/
theorem weights_that_fit_with_a_weak_spare_feature_for_each_training_point_are_as_long_as_the_ridge_loss_over_the_floor
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (predict : Weights → Outputs)
    (labels : Outputs)
    (floor : ℝ)
    (floor_pos : 0 < floor)
    (wave_weights : Weights) :
    let ridge_loss := ‖labels - predict wave_weights‖ ^ 2 + floor * ‖wave_weights‖ ^ 2
    (∃ spare_weights : Outputs, predict wave_weights + √floor • spare_weights = labels)
      ∧ ∀ spare_weights : Outputs, predict wave_weights + √floor • spare_weights = labels →
          ‖wave_weights‖ ^ 2 + ‖spare_weights‖ ^ 2 = ridge_loss / floor := by
  unfold_named_pieces
  have root_pos : 0 < √floor := Real.sqrt_pos.mpr floor_pos
  constructor
  · refine ⟨(√floor)⁻¹ • (labels - predict wave_weights), ?_⟩
    rw [smul_smul, mul_inv_cancel₀ root_pos.ne', one_smul]
    abel
  · intro spare_weights the_fit_goes_through_every_label
    have what_the_spare_weights_take_up :
        labels - predict wave_weights = √floor • spare_weights := by
      rw [← the_fit_goes_through_every_label]
      abel
    rw [what_the_spare_weights_take_up, norm_smul, mul_pow,
      Real.norm_of_nonneg (Real.sqrt_nonneg floor), Real.sq_sqrt floor_pos.le]
    field_simp
    ring

/-! ## Two questions of a training run: which labels are wrong, and how much decay

In plain English. With one spare feature of height `√floor` for each training
point, a fit goes through every label, so the spare weight of a point carries
exactly what the waves left of its label, divided by the height. A label far
from what the waves say has a large spare weight.

A weight with strength `s` and decay `d` keeps `s / (s + d)` of its target `a`,
so it is off by `a * d / (s + d)`, and noise `σ` in the labels enters it with
the spread `σ * √s / (s + d)`. The expected squared error is the sum of the two
squares. It is least at `d = σ² / a²`, whatever the strength: the classical
best ridge. -/

/-- **With a spare feature for each training point, the spare weight is what
the waves left of the label, over the height of the spare feature.** -/
theorem the_spare_weight_of_a_training_point_is_what_the_waves_left_of_its_label_over_the_height
    (wave_part label spare_weight floor : ℝ)
    (the_floor_is_positive : 0 < floor)
    (the_point_is_fitted : wave_part + Real.sqrt floor * spare_weight = label) :
    spare_weight = (label - wave_part) / Real.sqrt floor := by
  have the_height_is_positive : 0 < Real.sqrt floor :=
      Real.sqrt_pos.mpr the_floor_is_positive
  rw [eq_div_iff the_height_is_positive.ne']
  linarith [mul_comm spare_weight (Real.sqrt floor)]

/-- **The expected squared error of a readout weight is least at the decay
`noise² / target²`, whatever the strength.** The error is the squared bias
`(target * decay / (strength + decay))²` plus the variance
`noise² * strength / (strength + decay)²`. -/
theorem the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared
    (strength target noise decay : ℝ)
    (the_strength_is_positive : 0 < strength)
    (the_target_is_not_zero : target ≠ 0)
    (the_decay_is_not_negative : 0 ≤ decay) :
    let squared_bias := (target * decay / (strength + decay)) ^ 2
    let variance := noise ^ 2 * strength / (strength + decay) ^ 2
    let best_decay := noise ^ 2 / target ^ 2
    let least_error := noise ^ 2 * target ^ 2 / (target ^ 2 * strength + noise ^ 2)
    least_error ≤ squared_bias + variance
      ∧ (target * best_decay / (strength + best_decay)) ^ 2
          + noise ^ 2 * strength / (strength + best_decay) ^ 2 = least_error := by
  intro squared_bias variance best_decay least_error
  have target_squared_is_positive : 0 < target ^ 2 := by positivity
  have the_sum_is_positive : 0 < strength + decay := by linarith
  have the_other_sum_is_positive : 0 < target ^ 2 * strength + noise ^ 2 := by
    have := mul_pos target_squared_is_positive the_strength_is_positive
    have := sq_nonneg noise
    linarith
  constructor
  · have as_one_fraction : squared_bias + variance
        = (target ^ 2 * decay ^ 2 + noise ^ 2 * strength) /
            (strength + decay) ^ 2 := by
      simp only [squared_bias, variance]
      field_simp
    rw [as_one_fraction]
    simp only [least_error]
    rw [div_le_div_iff₀ the_other_sum_is_positive (by positivity)]
    nlinarith [mul_nonneg the_strength_is_positive.le
      (sq_nonneg (target ^ 2 * decay - noise ^ 2))]
  · have the_best_sum : strength + best_decay
        = (target ^ 2 * strength + noise ^ 2) / target ^ 2 := by
      simp only [best_decay]
      field_simp
    rw [the_best_sum]
    simp only [best_decay, least_error]
    field_simp
    ring

/-! ## A squeeze commutes with the whitening

In plain English. The features are a table: one row for each place on the
clock, one column for each wave. A squeeze by a factor that has an inverse on
the clock sends each place to another place and misses none, so it only
reorders the rows of the table. The table of inner products of the columns
(the Gram matrix) adds over all the rows, so it does not change when the rows
are reordered. The whitening is computed from that table alone, whatever rule
is used (the inverse square root for the symmetric whitening). So the squeezed
features are whitened by the same matrix, and whitening the squeezed features
gives the whitened features, squeezed. -/

section SqueezeAndWhitening

variable {Place Wave : Type*} [Fintype Place] [Fintype Wave]

omit [Fintype Wave] in
/-- **Reordering the rows of the features does not change their Gram matrix.** -/
theorem reordering_the_places_does_not_change_the_gram_matrix
    (features : Matrix Place Wave ℝ)
    (reorder : Equiv.Perm Place) :
    let reordered_features := features.submatrix reorder id  -- row `place` is the old row `reorder place`
    reordered_features.transpose * reordered_features
      = features.transpose * features := by
  intro reordered_features
  ext wave other_wave
  simp only [Matrix.mul_apply, Matrix.transpose_apply, reordered_features,
    Matrix.submatrix_apply, id_eq]
  exact Equiv.sum_comp reorder fun place =>
      features place wave * features place other_wave

/-- **A squeeze commutes with the whitening.** If a squeeze only reorders the
places on the clock, then whitening the squeezed features gives the whitened
features, squeezed. This holds for any rule that computes the whitening matrix
from the Gram matrix; the symmetric whitening uses its inverse square root. -/
theorem a_squeeze_commutes_with_the_whitening
    (features : Matrix Place Wave ℝ)
    (squeeze : Equiv.Perm Place)
    (get_whitening_matrix : Matrix Wave Wave ℝ → Matrix Wave Wave ℝ) :
    let whiten : Matrix Place Wave ℝ → Matrix Place Wave ℝ :=
      fun some_features =>
        some_features * get_whitening_matrix (some_features.transpose * some_features)
    let squeezed_features := features.submatrix squeeze id
    whiten squeezed_features = (whiten features).submatrix squeeze id := by
  intro whiten squeezed_features
  simp only [whiten, squeezed_features]
  rw [reordering_the_places_does_not_change_the_gram_matrix features squeeze]
  ext place wave
  simp [Matrix.mul_apply]

/-- **On a clock, multiplying by a factor that has an inverse reorders the
places.** So the squeeze by such a factor is a reordering, and the two
theorems above apply to it. -/
theorem a_squeeze_by_a_factor_with_an_inverse_reorders_the_clock
    {clock_size : ℕ}
    (factor : (ZMod clock_size)ˣ) :
    let squeeze : ZMod clock_size → ZMod clock_size :=
        fun place => factor * place
    Function.Bijective squeeze := by
  intro squeeze
  exact (Units.mulLeft factor).bijective

end SqueezeAndWhitening

end TentClock

end SquigglyLine
