/-
Cells of the tables of the variants that several models share.

`book/the-squiggly-line-theorem/any-function/README.md` has the theorem for any function. The
tables of the variants ask the same questions of many models. Three questions have one answer
for a whole class of models, and this file proves those answers.

**Flat (claim 3).** Some waves each get a random phase, uniform on the circle. Whatever is done
with the phased waves afterwards (summed with any amplitudes, or fed to more layers), the average
loss is the same at every input. Reason: moving the input by `shift` turns every phase by the same
amount each time, and turning a uniform phase leaves it uniform. A second form needs no phases:
a model that is linear in random weights with mean zero and no correlation has the average squared
miss `label ^ 2 + sum of variance × feature ^ 2`, so a sine and a cosine with one variance at each
frequency give the same miss at every input.

**Vanishes and warp (claims 2 and 4), for a periodic curve.** A curve with period `period` that is
squeezed by `squeeze` takes every value it ever takes within `period / squeeze` of every input.
No continuity is needed. So the nearest distance to such a value goes to zero as the squeeze grows,
and any target made of such values is fitted by a warp of at most `period / squeeze`.

**Robustness.** A small change of the input moves the output by at most the slope limit times the
change. The work is the slope limit: for a model linear in features with slope limits, for a sum
of waves, for a product of waves (the egg carton), for a stack of tent layers and for a stack of
sine layers.

To do, not attempted: a warp or a vanishing bound for a sum of waves whose frequencies have no
common period (the waves of the primes show that the reach then need not shrink).
-/
import Mathlib.Analysis.Normed.Group.AddCircle
import Mathlib.MeasureTheory.Integral.Pi
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import «connection-to-the-wind-tunnel».folds.Depth

namespace SquigglyLine

open MeasureTheory Real

/-- The circle of phases has positive length. -/
local instance : Fact (0 < 2 * Real.pi) := ⟨by positivity⟩

/-! ## Flat: a random phase in every wave -/

/-- **With a uniform random phase in every wave, the average of anything computed from the phased
waves is the same at every input.** `rest_of_model` is everything that happens after the phases:
a sum of sines with any amplitudes, later layers, a loss against a label. -/
theorem average_over_uniform_random_phases_is_the_same_at_every_input
    {wave_count : ℕ}
    (frequency : Fin wave_count → ℝ)
    (rest_of_model : (Fin wave_count → AddCircle (2 * Real.pi)) → ℝ)
    (input : ℝ) :
    -- the input turns each wave by its frequency times the input, and the phase is added
    let turned_by_input : Fin wave_count → AddCircle (2 * Real.pi) :=
      fun wave => ((input * frequency wave : ℝ) : AddCircle (2 * Real.pi))
    (∫ phases, rest_of_model (turned_by_input + phases))
      = ∫ phases, rest_of_model phases := by
  unfold_named_pieces
  exact integral_add_left_eq_self rest_of_model _

/-! ## Flat: uncorrelated random weights -/

/-- **A model linear in random weights with mean zero and no correlation has the average squared
miss `label ^ 2` plus the sum of each variance times its feature squared.** -/
theorem average_squared_miss_with_uncorrelated_weights_is_label_squared_plus_the_weighted_features
    {Draw : Type*} [MeasurableSpace Draw]
    (draw_measure : Measure Draw) [IsProbabilityMeasure draw_measure]
    {Index : Type*} [Fintype Index] [DecidableEq Index]
    (weight : Index → Draw → ℝ)
    (variance : Index → ℝ)
    (feature_value : Index → ℝ)  -- the features at the input that is looked at
    (label : ℝ)
    (weight_is_square_integrable : ∀ index, MemLp (weight index) 2 draw_measure)
    (mean_is_zero : ∀ index, ∫ draw, weight index draw ∂draw_measure = 0)
    (uncorrelated : ∀ index other,
      ∫ draw, weight index draw * weight other draw ∂draw_measure
        = if index = other then variance index else 0) :
    let output : Draw → ℝ := fun draw => ∑ index, weight index draw * feature_value index
    (∫ draw, (output draw - label) ^ 2 ∂draw_measure)
      = label ^ 2 + ∑ index, variance index * feature_value index ^ 2 := by
  unfold_named_pieces
  have product_integrable : ∀ index other,
      Integrable (fun draw => weight index draw * weight other draw) draw_measure :=
    fun index other =>
      (weight_is_square_integrable index).integrable_mul (weight_is_square_integrable other)
  have weight_integrable : ∀ index, Integrable (weight index) draw_measure :=
    fun index => (weight_is_square_integrable index).integrable one_le_two
  have expand : ∀ draw, (∑ index, weight index draw * feature_value index - label) ^ 2
      = (∑ index, ∑ other, feature_value index * feature_value other
            * (weight index draw * weight other draw))
        - (∑ index, 2 * label * feature_value index * weight index draw) + label ^ 2 := by
    intro draw
    have square_of_sum : (∑ index, weight index draw * feature_value index) ^ 2
        = ∑ index, ∑ other, feature_value index * feature_value other
            * (weight index draw * weight other draw) := by
      rw [sq, Finset.sum_mul_sum]
      exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring
    have linear_part : ∑ index, 2 * label * feature_value index * weight index draw
        = 2 * label * ∑ index, weight index draw * feature_value index := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => by ring
    rw [linear_part, ← square_of_sum]
    ring
  have quadratic_integrable : Integrable (fun draw => ∑ index, ∑ other,
      feature_value index * feature_value other
        * (weight index draw * weight other draw)) draw_measure :=
    integrable_finsetSum _ fun index _ => integrable_finsetSum _ fun other _ =>
      (product_integrable index other).const_mul _
  have linear_integrable : Integrable (fun draw =>
      ∑ index, 2 * label * feature_value index * weight index draw) draw_measure :=
    integrable_finsetSum _ fun index _ => (weight_integrable index).const_mul _
  have quadratic_value : (∫ draw, ∑ index, ∑ other, feature_value index * feature_value other
        * (weight index draw * weight other draw) ∂draw_measure)
      = ∑ index, variance index * feature_value index ^ 2 := by
    rw [integral_finsetSum _ fun index _ => integrable_finsetSum _ fun other _ =>
      (product_integrable index other).const_mul _]
    refine Finset.sum_congr rfl fun index _ => ?_
    rw [integral_finsetSum _ fun other _ => (product_integrable index other).const_mul _]
    simp only [integral_const_mul, uncorrelated, mul_ite, mul_zero, Finset.sum_ite_eq,
      Finset.mem_univ, ite_true]
    ring
  have linear_value : (∫ draw, ∑ index, 2 * label * feature_value index * weight index draw
      ∂draw_measure) = 0 := by
    rw [integral_finsetSum _ fun index _ => (weight_integrable index).const_mul _]
    simp [integral_const_mul, mean_is_zero]
  simp only [expand]
  have split_off_constant := integral_add (quadratic_integrable.sub linear_integrable)
    (integrable_const (μ := draw_measure) (label ^ 2))
  have split_the_difference := integral_sub quadratic_integrable linear_integrable
  simp only [Pi.sub_apply] at split_off_constant
  rw [split_off_constant, split_the_difference, quadratic_value, linear_value, integral_const]
  simp [add_comm]

/-- **With a random weight on a sine and on a cosine at each frequency, one variance for the two,
the average squared miss does not depend on the input**: it is `label ^ 2` plus the total of the
variances. A constant term is the frequency 0. -/
theorem average_squared_miss_of_random_sine_and_cosine_pairs_is_the_same_at_every_input
    {Draw : Type*} [MeasurableSpace Draw]
    (draw_measure : Measure Draw) [IsProbabilityMeasure draw_measure]
    {pair_count : ℕ}
    (weight : Fin pair_count ⊕ Fin pair_count → Draw → ℝ)  -- left: sines, right: cosines
    (variance frequency : Fin pair_count → ℝ)
    (label input : ℝ)
    (weight_is_square_integrable : ∀ index, MemLp (weight index) 2 draw_measure)
    (mean_is_zero : ∀ index, ∫ draw, weight index draw ∂draw_measure = 0)
    (uncorrelated : ∀ index other,
      ∫ draw, weight index draw * weight other draw ∂draw_measure
        = if index = other then Sum.elim variance variance index else 0) :
    let feature : Fin pair_count ⊕ Fin pair_count → ℝ :=
      Sum.elim (fun pair => sin (frequency pair * input)) (fun pair => cos (frequency pair * input))
    let output : Draw → ℝ := fun draw => ∑ index, weight index draw * feature index
    (∫ draw, (output draw - label) ^ 2 ∂draw_measure) = label ^ 2 + ∑ pair, variance pair := by
  intro feature output
  have miss :=
    average_squared_miss_with_uncorrelated_weights_is_label_squared_plus_the_weighted_features
      draw_measure weight (Sum.elim variance variance) feature label
      weight_is_square_integrable mean_is_zero uncorrelated
  rw [miss, Fintype.sum_sum_type]
  simp only [feature, Sum.elim_inl, Sum.elim_inr]
  rw [← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun pair _ => ?_
  rw [← mul_add, sin_sq_add_cos_sq, mul_one]

/-- **With one feature and a random weight, two inputs where the feature differs in size have
different average squared misses.** So a single bump is not flat at the start. -/
theorem average_squared_miss_differs_where_the_feature_differs_in_size
    {Draw : Type*} [MeasurableSpace Draw]
    (draw_measure : Measure Draw) [IsProbabilityMeasure draw_measure]
    (weight : Draw → ℝ)
    {variance first_feature second_feature label : ℝ}
    (variance_positive : 0 < variance)
    (sizes_differ : first_feature ^ 2 ≠ second_feature ^ 2)
    (weight_is_square_integrable : MemLp weight 2 draw_measure)
    (mean_is_zero : ∫ draw, weight draw ∂draw_measure = 0)
    (variance_is : ∫ draw, weight draw * weight draw ∂draw_measure = variance) :
    let average_miss : ℝ → ℝ := fun feature_value =>
      ∫ draw, (weight draw * feature_value - label) ^ 2 ∂draw_measure
    average_miss first_feature ≠ average_miss second_feature := by
  unfold_named_pieces
  have miss : ∀ feature_value : ℝ,
      (∫ draw, (weight draw * feature_value - label) ^ 2 ∂draw_measure)
        = label ^ 2 + variance * feature_value ^ 2 := by
    intro feature_value
    have one_weight :=
      average_squared_miss_with_uncorrelated_weights_is_label_squared_plus_the_weighted_features
        draw_measure (fun _ : Unit => weight) (fun _ => variance) (fun _ => feature_value) label
        (fun _ => weight_is_square_integrable) (fun _ => mean_is_zero)
        (fun _ _ => by simpa using variance_is)
    simpa using one_weight
  dsimp only
  rw [miss, miss]
  intro equal
  exact sizes_differ (mul_left_cancel₀ variance_positive.ne' (by linarith))

/-! ## Vanishes and warp: a periodic curve, squeezed -/

/-- **A periodic curve squeezed by `squeeze` takes every one of its values within
`period / squeeze` of every input.** -/
theorem a_squeezed_periodic_curve_takes_each_of_its_values_within_a_period_over_the_squeeze
    {curve : ℝ → ℝ}
    {period : ℝ}
    (period_positive : 0 < period)
    (curve_repeats : Function.Periodic curve period)
    {squeeze : ℝ}
    (squeeze_positive : 0 < squeeze)
    (input value_input : ℝ) :
    let squeezed_curve : ℝ → ℝ := fun position => curve (squeeze * position)
    ∃ position, |position - input| ≤ period / squeeze
      ∧ squeezed_curve position = curve value_input := by
  unfold_named_pieces
  -- the copy of `value_input` in the period that starts at `squeeze * input`
  obtain ⟨copy, copy_in_window, same_value⟩ :=
    curve_repeats.exists_mem_Ico period_positive value_input (squeeze * input)
  refine ⟨copy / squeeze, ?_, ?_⟩
  · have shift_is : copy / squeeze - input = (copy - squeeze * input) / squeeze := by
      field_simp
    rw [shift_is, abs_div, abs_of_pos squeeze_positive]
    gcongr
    rw [abs_le]
    constructor <;> linarith [copy_in_window.1, copy_in_window.2]
  · show curve (squeeze * (copy / squeeze)) = curve value_input
    rw [mul_div_cancel₀ _ squeeze_positive.ne', same_value]

/-- **Any target made of values of a periodic curve is fitted exactly by the squeezed curve after
a warp of at most `period / squeeze`.** -/
theorem a_squeezed_periodic_curve_fits_any_target_made_of_its_values_after_a_small_warp
    {curve : ℝ → ℝ}
    {period : ℝ}
    (period_positive : 0 < period)
    (curve_repeats : Function.Periodic curve period)
    {squeeze : ℝ}
    (squeeze_positive : 0 < squeeze)
    (target : ℝ → ℝ)
    (target_is_made_of_values : ∀ input, target input ∈ Set.range curve) :
    ∃ warp : ℝ → ℝ, ∀ input,
      |warp input - input| ≤ period / squeeze
        ∧ curve (squeeze * warp input) = target input := by
  have each_input : ∀ input, ∃ position, |position - input| ≤ period / squeeze
      ∧ curve (squeeze * position) = target input := by
    intro input
    obtain ⟨value_input, value_is⟩ := target_is_made_of_values input
    obtain ⟨position, near, hits⟩ :=
      a_squeezed_periodic_curve_takes_each_of_its_values_within_a_period_over_the_squeeze
        period_positive curve_repeats squeeze_positive input value_input
    exact ⟨position, near, hits.trans value_is⟩
  choose warp warp_works using each_input
  exact ⟨warp, warp_works⟩

/-- **A sum of waves whose frequencies are whole numbers repeats after `2π`**, whatever the
amplitudes and phases. -/
theorem a_sum_of_whole_number_waves_repeats_after_two_pi
    {wave_count : ℕ}
    (amplitude phase : Fin wave_count → ℝ)
    (frequency : Fin wave_count → ℤ) :
    let wave_sum : ℝ → ℝ := fun input =>
      ∑ wave, amplitude wave * sin (frequency wave * input + phase wave)
    Function.Periodic wave_sum (2 * Real.pi) := by
  unfold_named_pieces
  intro input
  refine Finset.sum_congr rfl fun wave _ => ?_
  congr 1
  rw [show (frequency wave : ℝ) * (input + 2 * Real.pi) + phase wave
      = ((frequency wave : ℝ) * input + phase wave) + (frequency wave : ℤ) * (2 * Real.pi) by
    ring]
  exact sin_add_int_mul_two_pi _ _

/-! ## Robustness: the slope limit of each model -/

/-- **A model linear in features with slope limits moves by at most the sum of weight size times
feature slope, per unit of input moved.** -/
theorem a_model_linear_in_features_with_slope_limits_moves_at_most_the_weighted_slopes
    {Input : Type*} [PseudoMetricSpace Input]
    {feature_count : ℕ}
    (weight : Fin feature_count → ℝ)
    (feature : Fin feature_count → Input → ℝ)
    (feature_slope : Fin feature_count → ℝ)
    (feature_has_slope_limit : ∀ index first second,
      |feature index first - feature index second| ≤ feature_slope index * dist first second)
    (first second : Input) :
    let model : Input → ℝ := fun input => ∑ index, weight index * feature index input
    let slope_limit : ℝ := ∑ index, |weight index| * feature_slope index
    |model first - model second| ≤ slope_limit * dist first second := by
  unfold_named_pieces
  rw [← Finset.sum_sub_distrib, Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun index _ => ?_)
  rw [← mul_sub, abs_mul, mul_assoc]
  exact mul_le_mul_of_nonneg_left (feature_has_slope_limit index first second) (abs_nonneg _)

/-- A sine moves by at most as much as its angle. -/
theorem sine_moves_at_most_as_much_as_its_angle
    (first_angle second_angle : ℝ) :
    |sin first_angle - sin second_angle| ≤ |first_angle - second_angle| := by
  exact abs_sin_sub_sin_le first_angle second_angle

/-- **A sum of waves moves by at most the sum of amplitude times frequency, per unit of input.** -/
theorem a_sum_of_waves_moves_at_most_amplitude_times_frequency_per_unit
    {wave_count : ℕ}
    (amplitude frequency phase : Fin wave_count → ℝ)
    (first second : ℝ) :
    let wave_sum : ℝ → ℝ := fun input =>
      ∑ wave, amplitude wave * sin (frequency wave * input + phase wave)
    let slope_limit : ℝ := ∑ wave, |amplitude wave| * |frequency wave|
    |wave_sum first - wave_sum second| ≤ slope_limit * |first - second| := by
  unfold_named_pieces
  have each_wave : ∀ (wave : Fin wave_count) (left right : ℝ),
      |sin (frequency wave * left + phase wave) - sin (frequency wave * right + phase wave)|
        ≤ |frequency wave| * dist left right := by
    intro wave left right
    refine (sine_moves_at_most_as_much_as_its_angle _ _).trans (le_of_eq ?_)
    rw [Real.dist_eq, ← abs_mul]
    congr 1
    ring
  simpa [Real.dist_eq] using
    a_model_linear_in_features_with_slope_limits_moves_at_most_the_weighted_slopes
      amplitude (fun wave input => sin (frequency wave * input + phase wave))
      (fun wave => |frequency wave|) each_wave first second

/-- **A product of sines, one for each coordinate, moves by at most the frequency times the sum of
the changes of the coordinates.** This is the egg carton in any number of inputs. -/
theorem a_product_of_sines_moves_at_most_the_frequency_times_the_total_change
    {Coordinate : Type*}
    (coordinates : Finset Coordinate)
    (frequency : ℝ)
    (first second : Coordinate → ℝ) :
    let egg_carton : (Coordinate → ℝ) → ℝ := fun point =>
      ∏ coordinate ∈ coordinates, sin (frequency * point coordinate)
    let total_change : ℝ := ∑ coordinate ∈ coordinates, |first coordinate - second coordinate|
    |egg_carton first - egg_carton second| ≤ |frequency| * total_change := by
  unfold_named_pieces
  classical
  induction coordinates using Finset.induction_on with
  | empty => simp
  | insert added rest added_is_new induction_step =>
    simp only [Finset.prod_insert added_is_new, Finset.sum_insert added_is_new]
    have product_size : ∀ point : Coordinate → ℝ,
        |∏ coordinate ∈ rest, sin (frequency * point coordinate)| ≤ 1 := by
      intro point
      rw [Finset.abs_prod]
      exact Finset.prod_le_one₀ (fun _ _ => abs_nonneg _) fun _ _ => abs_sin_le_one _
    have first_factor : |sin (frequency * first added) - sin (frequency * second added)|
        ≤ |frequency| * |first added - second added| := by
      refine (sine_moves_at_most_as_much_as_its_angle _ _).trans (le_of_eq ?_)
      rw [← mul_sub, abs_mul]
    set first_rest := ∏ coordinate ∈ rest, sin (frequency * first coordinate)
    set second_rest := ∏ coordinate ∈ rest, sin (frequency * second coordinate)
    calc |sin (frequency * first added) * first_rest
            - sin (frequency * second added) * second_rest|
        = |(sin (frequency * first added) - sin (frequency * second added)) * first_rest
            + sin (frequency * second added) * (first_rest - second_rest)| := by
          congr 1; ring
      _ ≤ |sin (frequency * first added) - sin (frequency * second added)| * |first_rest|
            + |sin (frequency * second added)| * |first_rest - second_rest| := by
          rw [← abs_mul, ← abs_mul]; exact abs_add_le _ _
      _ ≤ (|frequency| * |first added - second added|) * 1
            + 1 * (|frequency| * ∑ coordinate ∈ rest, |first coordinate - second coordinate|) := by
          gcongr
          · exact product_size first
          · exact abs_sin_le_one _
      _ = |frequency| * (|first added - second added|
            + ∑ coordinate ∈ rest, |first coordinate - second coordinate|) := by ring

/-- The tent layer is at most twice as steep as the identity. -/
theorem the_tent_layer_has_slope_limit_two : LipschitzWith 2 APPLY_TENT := by
  refine LipschitzWith.of_dist_le_mul fun first second => ?_
  simp only [Real.dist_eq, NNReal.coe_ofNat]
  -- the tent is 1 minus the distance to 1/2, doubled, and cut off outside [0, 1]
  unfold APPLY_TENT
  rw [abs_le]
  have size_bounds := abs_le.1 (le_refl |first - second|)
  constructor <;>
    rcases max_cases first 0 with ⟨e1, h1⟩ | ⟨e1, h1⟩ <;>
    rcases max_cases (first - 1 / 2) 0 with ⟨e2, h2⟩ | ⟨e2, h2⟩ <;>
    rcases max_cases second 0 with ⟨e3, h3⟩ | ⟨e3, h3⟩ <;>
    rcases max_cases (second - 1 / 2) 0 with ⟨e4, h4⟩ | ⟨e4, h4⟩ <;>
    simp only [e1, e2, e3, e4] <;> linarith [size_bounds.1, size_bounds.2]

/-- **`layer_count` tent layers move by at most `2 ^ layer_count` per unit of input.** -/
theorem a_stack_of_tent_layers_has_slope_limit_two_to_the_layers
    (layer_count : ℕ) :
    LipschitzWith (2 ^ layer_count) (APPLY_TENT^[layer_count]) :=
  the_tent_layer_has_slope_limit_two.iterate layer_count

/-- One sine layer: a linear map of the values, a bias, and a sine of each entry. -/
noncomputable def APPLY_SINE_LAYER
    {width : ℕ}
    (weight : (Fin width → ℝ) →L[ℝ] (Fin width → ℝ))
    (bias values : Fin width → ℝ) : Fin width → ℝ :=
  fun unit => sin (weight values unit + bias unit)

/-- A sine layer has slope at most the size of its weights (largest absolute row sum). -/
theorem a_sine_layer_has_slope_at_most_the_size_of_its_weights
    {width : ℕ}
    (weight : (Fin width → ℝ) →L[ℝ] (Fin width → ℝ))
    (bias : Fin width → ℝ) :
    LipschitzWith ‖weight‖₊ (APPLY_SINE_LAYER weight bias) := by
  refine LipschitzWith.of_dist_le_mul fun first second => ?_
  rw [dist_pi_le_iff (by positivity)]
  intro unit
  have angle_change : |(weight first unit + bias unit) - (weight second unit + bias unit)|
      ≤ ‖weight‖₊ * dist first second := by
    have entry := dist_le_pi_dist (weight first) (weight second) unit
    have whole := weight.lipschitzWith.dist_le_mul first second
    rw [Real.dist_eq] at entry
    rw [add_sub_add_right_eq_sub]
    exact entry.trans whole
  rw [Real.dist_eq]
  exact (sine_moves_at_most_as_much_as_its_angle _ _).trans angle_change

/-- The stack of sine layers: layer 0 first. -/
noncomputable def APPLY_SINE_STACK
    {width : ℕ}
    (weight : ℕ → (Fin width → ℝ) →L[ℝ] (Fin width → ℝ))
    (bias : ℕ → Fin width → ℝ) :
    ℕ → (Fin width → ℝ) → (Fin width → ℝ)
  | 0, values => values
  | layer_count + 1, values =>
      APPLY_SINE_LAYER (weight layer_count) (bias layer_count)
        (APPLY_SINE_STACK weight bias layer_count values)

/-- **A stack of sine layers has slope at most the product of the sizes of its weights.** -/
theorem a_stack_of_sine_layers_has_slope_at_most_the_product_of_the_weight_sizes
    {width : ℕ}
    (weight : ℕ → (Fin width → ℝ) →L[ℝ] (Fin width → ℝ))
    (bias : ℕ → Fin width → ℝ)
    (layer_count : ℕ) :
    LipschitzWith (∏ layer ∈ Finset.range layer_count, ‖weight layer‖₊)
      (APPLY_SINE_STACK weight bias layer_count) := by
  induction layer_count with
  | zero => exact LipschitzWith.id
  | succ layer_count induction_step =>
    rw [Finset.prod_range_succ, mul_comm]
    exact (a_sine_layer_has_slope_at_most_the_size_of_its_weights
      (weight layer_count) (bias layer_count)).comp induction_step

end SquigglyLine
