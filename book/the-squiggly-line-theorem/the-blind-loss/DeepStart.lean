/-
# The squared error at the start: two moments, any depth, and a bias

**Two moments.** The squared error is `y² - 2 y × output + output²`. Its average
over the random start needs the mean and the mean square of the output and
nothing else, so two models with the same two numbers have the same expected
squared error.

**Any depth.** Let every layer of a ReLU network have weights with mean zero,
uncorrelated within a unit, with mean square `2 / width of the layer below`,
with a law that does not change under a change of sign, and independent of the
other layers. Fix what the layers below put out, `h`. One new unit then has mean
square `2 / width × |h|²` before the ReLU and half of that after it. The layer
above has `new width` such units, so the mean of `|new h|² / new width` equals
`|h|² / width`. Independence lets `h` be averaged afterwards. So the mean of
`|h|² / width` is the same at every layer: it is `|x|² / width of the input`.
The output unit has no ReLU, so it keeps the whole of its mean square,
`2 × |x|² / width of the input`, at every depth and every width.

**A bias on the output.** A bias of mean zero, independent of the rest of the
output, adds its mean square to the expected squared error: the cross term is
the mean of the bias times the mean of the rest, which is zero.

Definitions: `RUN_RELU_LAYERS`.
-/
import Mathlib.Probability.Independence.Basic
import Mathlib.Probability.Independence.Integration
import «fundamentals-signals-through-depth».«signals-through-depth».Depth

namespace SquigglyLine

namespace BlindLoss

namespace DeepStart

open MeasureTheory ProbabilityTheory
open scoped ENNReal
open SquigglyLine.SignalDepth

/-! ### Two moments are all the squared error reads -/

/-- The expected squared error of a random output against one label. -/
theorem the_expected_squared_error_reads_only_the_mean_and_the_mean_square
    {Draws : Type*} [MeasurableSpace Draws] {law : Measure Draws}
    [IsProbabilityMeasure law] {output : Draws → ℝ}
    (output_is_square_integrable : MemLp output 2 law) (label : ℝ) :
    let mean := ∫ draw, output draw ∂law
    let mean_square := ∫ draw, output draw ^ 2 ∂law
    ∫ draw, (label - output draw) ^ 2 ∂law
      = label ^ 2 - 2 * label * mean + mean_square := by
  unfold_named_pieces
  have integrable_output : Integrable output law :=
    output_is_square_integrable.integrable one_le_two
  have integrable_square : Integrable (fun draw => output draw ^ 2) law :=
    output_is_square_integrable.integrable_sq
  have expand : ∀ draw, (label - output draw) ^ 2
      = label ^ 2 - 2 * label * output draw + output draw ^ 2 := fun draw => by ring
  have first_two : Integrable (fun draw => label ^ 2 - 2 * label * output draw) law :=
    (integrable_const _).sub (integrable_output.const_mul _)
  simp_rw [expand]
  rw [integral_add first_two integrable_square,
    integral_sub (integrable_const _) (integrable_output.const_mul _),
    integral_const_mul, integral_const]
  simp

/-- **Equal first two moments give equal expected squared error**, for any two
random outputs, on any two sources of randomness. -/
theorem outputs_with_equal_first_two_moments_have_equal_expected_squared_error
    {Draws OtherDraws : Type*} [MeasurableSpace Draws] [MeasurableSpace OtherDraws]
    {law : Measure Draws} {other_law : Measure OtherDraws}
    [IsProbabilityMeasure law] [IsProbabilityMeasure other_law]
    {output : Draws → ℝ} {other_output : OtherDraws → ℝ}
    (output_is_square_integrable : MemLp output 2 law)
    (other_is_square_integrable : MemLp other_output 2 other_law)
    (equal_means : ∫ draw, output draw ∂law = ∫ draw, other_output draw ∂other_law)
    (equal_mean_squares :
      ∫ draw, output draw ^ 2 ∂law = ∫ draw, other_output draw ^ 2 ∂other_law)
    (label : ℝ) :
    ∫ draw, (label - output draw) ^ 2 ∂law
      = ∫ draw, (label - other_output draw) ^ 2 ∂other_law := by
  rw [the_expected_squared_error_reads_only_the_mean_and_the_mean_square
      output_is_square_integrable,
    the_expected_squared_error_reads_only_the_mean_and_the_mean_square
      other_is_square_integrable, equal_means, equal_mean_squares]

/-- **A bias on the output adds its mean square**, if it has mean zero and is
independent of the rest of the output. -/
theorem an_output_bias_of_mean_zero_adds_its_mean_square_to_the_squared_error
    {Draws : Type*} [MeasurableSpace Draws] {law : Measure Draws}
    [IsProbabilityMeasure law] {output bias : Draws → ℝ}
    (output_is_square_integrable : MemLp output 2 law)
    (bias_is_square_integrable : MemLp bias 2 law)
    (bias_is_independent : IndepFun output bias law)
    (bias_has_mean_zero : ∫ draw, bias draw ∂law = 0) (label : ℝ) :
    let error_without_bias := ∫ draw, (label - output draw) ^ 2 ∂law
    let error_with_bias := ∫ draw, (label - (output draw + bias draw)) ^ 2 ∂law
    let mean_square_of_bias := ∫ draw, bias draw ^ 2 ∂law
    error_with_bias = error_without_bias + mean_square_of_bias := by
  unfold_named_pieces
  set miss := fun draw => label - output draw with miss_def
  have miss_in_L2 : MemLp miss 2 law :=
    (memLp_const label).sub output_is_square_integrable
  have miss_and_bias : IndepFun miss bias law :=
    bias_is_independent.comp (φ := fun t => label - t) (ψ := id)
      (measurable_const.sub measurable_id) measurable_id
  have cross_term : ∫ draw, miss draw * bias draw ∂law = 0 := by
    rw [miss_and_bias.integral_fun_mul_eq_mul_integral miss_in_L2.aestronglyMeasurable
      bias_is_square_integrable.aestronglyMeasurable, bias_has_mean_zero, mul_zero]
  have integrable_miss : Integrable (fun draw => miss draw ^ 2) law :=
    miss_in_L2.integrable_sq
  have integrable_cross : Integrable (fun draw => 2 * (miss draw * bias draw)) law :=
    (miss_in_L2.integrable_mul bias_is_square_integrable).const_mul 2
  have expand : ∀ draw, (label - (output draw + bias draw)) ^ 2
      = miss draw ^ 2 - 2 * (miss draw * bias draw) + bias draw ^ 2 := by
    intro draw; simp only [miss_def]; ring
  have first_two :
      Integrable (fun draw => miss draw ^ 2 - 2 * (miss draw * bias draw)) law :=
    integrable_miss.sub integrable_cross
  simp_rw [expand]
  rw [integral_add first_two bias_is_square_integrable.integrable_sq,
    integral_sub integrable_miss integrable_cross, integral_const_mul, cross_term]
  ring

/-! ### A ReLU network of any depth -/

variable (width : ℕ → ℕ)

/-- What the first `depth` ReLU layers put out. -/
def RUN_RELU_LAYERS (input : Fin (width 0) → ℝ)
    (weights : ∀ k, Fin (width (k + 1)) → Fin (width k) → ℝ) :
    ∀ depth, Fin (width depth) → ℝ
  | 0 => input
  | depth + 1 => fun unit =>
      max (∑ i, weights depth unit i * RUN_RELU_LAYERS input weights depth i) 0

variable {width}

theorem the_layers_read_only_the_weights_below
    (input : Fin (width 0) → ℝ)
    (weights other : ∀ k, Fin (width (k + 1)) → Fin (width k) → ℝ) (depth : ℕ)
    (same_below : ∀ k < depth, weights k = other k) :
    RUN_RELU_LAYERS width input weights depth
      = RUN_RELU_LAYERS width input other depth := by
  induction depth with
  | zero => rfl
  | succ depth so_far =>
      funext unit
      simp only [RUN_RELU_LAYERS]
      rw [so_far fun k hk => same_below k (by omega), same_below depth (by omega)]

theorem the_layers_are_measurable_in_their_weights
    {Source : Type*} [MeasurableSpace Source]
    (input : Fin (width 0) → ℝ)
    (weights : Source → ∀ k, Fin (width (k + 1)) → Fin (width k) → ℝ)
    (each_layer_is_measurable : ∀ k, Measurable fun s => weights s k) (depth : ℕ) :
    Measurable fun s => RUN_RELU_LAYERS width input (weights s) depth := by
  induction depth with
  | zero => exact measurable_const
  | succ depth so_far =>
      refine measurable_pi_iff.mpr fun unit => ?_
      refine (Finset.measurable_sum _ fun i _ => ?_).max measurable_const
      exact ((measurable_pi_apply i).comp ((measurable_pi_apply unit).comp
        (each_layer_is_measurable depth))).mul ((measurable_pi_apply i).comp so_far)

/-- **A ReLU network of any depth has expected squared output
`2 × |x|² / input width`.** `depth` hidden layers and then one output unit
without a ReLU: the unit `output_unit` of the layer above the last hidden one. -/
theorem a_relu_network_of_any_depth_has_expected_squared_output_twice_the_squared_input_over_width
    {Draws : Type*} [MeasurableSpace Draws] {law : Measure Draws}
    [IsProbabilityMeasure law]
    (weights : ∀ k, Draws → Fin (width (k + 1)) → Fin (width k) → ℝ)
    (weights_are_measurable : ∀ k, Measurable (weights k))
    (layers_are_independent : iIndepFun weights law)
    (depth : ℕ)
    (widths_are_positive : ∀ k ≤ depth, 0 < width k)
    (weights_are_uncorrelated : ∀ k ≤ depth, ∀ unit,
      HAS_UNCORRELATED_WEIGHTS law (fun i draw => weights k draw unit i)
        (2 / width k))
    (weights_are_symmetric : ∀ k ≤ depth, ∀ unit,
      law.map (fun draw i => -weights k draw unit i)
        = law.map (fun draw i => weights k draw unit i))
    (input : Fin (width 0) → ℝ) (output_unit : Fin (width (depth + 1))) :
    let hidden := fun draw =>
      RUN_RELU_LAYERS width input (fun k => weights k draw) depth
    let output := fun draw => ∑ i, weights depth draw output_unit i * hidden draw i
    let squared_input_length := ∑ i, input i ^ 2
    ∫ draw, output draw ^ 2 ∂law = 2 * squared_input_length / width 0 := by
  unfold_named_pieces
  set hidden := fun k draw =>
    RUN_RELU_LAYERS width input (fun j => weights j draw) k with hidden_def
  set length := ∑ i, input i ^ 2 with length_def
  have length_nonneg : 0 ≤ length := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have entry_measurable : ∀ k unit i, Measurable fun draw => weights k draw unit i :=
    fun k unit i => (measurable_pi_apply i).comp
      ((measurable_pi_apply unit).comp (weights_are_measurable k))
  have hidden_measurable : ∀ k, Measurable (hidden k) := fun k =>
    the_layers_are_measurable_in_their_weights input (fun draw j => weights j draw)
      weights_are_measurable k
  have squared_length_measurable : ∀ m : ℕ,
      Measurable fun h : Fin m → ℝ => ENNReal.ofReal (∑ i, h i ^ 2) := fun m =>
    (Finset.measurable_sum _ fun i _ => (measurable_pi_apply i).pow_const 2).ennreal_ofReal
  -- What a layer puts out is independent of the weights of the next layer.
  have independent_of_next : ∀ k, IndepFun (hidden k) (weights k) law := by
    intro k
    have apart : Disjoint (Finset.range k) {k} := by simp
    have pair := layers_are_independent.indepFun_finset (Finset.range k) {k} apart
      weights_are_measurable
    let extend : (∀ j : Finset.range k, Fin (width (j.1 + 1)) → Fin (width j.1) → ℝ)
        → ∀ j : ℕ, Fin (width (j + 1)) → Fin (width j) → ℝ := fun below j =>
      if h : j ∈ Finset.range k then below ⟨j, h⟩ else 0
    have extend_measurable : ∀ j, Measurable fun below => extend below j := by
      intro j
      by_cases h : j ∈ Finset.range k
      · simp only [extend, dif_pos h]
        exact measurable_pi_apply (⟨j, h⟩ : Finset.range k)
      · simp only [extend, dif_neg h]
        exact measurable_const
    have after := pair.comp
      (φ := fun below => RUN_RELU_LAYERS width input (extend below) k)
      (ψ := fun single => single ⟨k, Finset.mem_singleton_self k⟩)
      (the_layers_are_measurable_in_their_weights input extend extend_measurable k)
      (show Measurable (fun single : (∀ j : ({k} : Finset ℕ),
          Fin (width (j.1 + 1)) → Fin (width j.1) → ℝ) =>
          single ⟨k, Finset.mem_singleton_self k⟩) from
        measurable_pi_apply (⟨k, Finset.mem_singleton_self k⟩ : ({k} : Finset ℕ)))
    have same : hidden k = (fun below => RUN_RELU_LAYERS width input (extend below) k)
        ∘ fun draw (j : Finset.range k) => weights j.1 draw := by
      funext draw
      refine the_layers_read_only_the_weights_below input _ _ k fun j hj => ?_
      simp only [extend, dif_pos (Finset.mem_range.mpr hj)]
    rw [same]
    exact after
  -- Average over the next layer first, with the layers below held fixed.
  have average_next_layer_first : ∀ k (m : ℕ)
      (value : (Fin (width k) → ℝ) → (Fin (width (k + 1)) → Fin (width k) → ℝ) → ℝ≥0∞),
      Measurable (Function.uncurry value) → ∀ factor : ℝ≥0∞,
      (∀ h, ∫⁻ draw, value h (weights k draw) ∂law
          = factor * ENNReal.ofReal (∑ i, h i ^ 2)) →
      ∫⁻ draw, value (hidden k draw) (weights k draw) ∂law
        = factor * ∫⁻ draw, ENNReal.ofReal (∑ i, hidden k draw i ^ 2) ∂law := by
    intro k _ value value_measurable factor inner
    have joint := (indepFun_iff_map_prod_eq_prod_map_map
      (hidden_measurable k).aemeasurable
      (weights_are_measurable k).aemeasurable).mp (independent_of_next k)
    have pair_measurable : Measurable fun draw => (hidden k draw, weights k draw) :=
      (hidden_measurable k).prodMk (weights_are_measurable k)
    calc ∫⁻ draw, value (hidden k draw) (weights k draw) ∂law
        = ∫⁻ p, Function.uncurry value p
            ∂law.map (fun draw => (hidden k draw, weights k draw)) :=
          (lintegral_map value_measurable pair_measurable).symm
      _ = ∫⁻ h, ∫⁻ W, value h W ∂law.map (weights k) ∂law.map (hidden k) := by
          rw [joint, lintegral_prod _ value_measurable.aemeasurable]
          rfl
      _ = ∫⁻ h, factor * ENNReal.ofReal (∑ i, h i ^ 2) ∂law.map (hidden k) := by
          refine lintegral_congr fun h => ?_
          rw [lintegral_map (f := value h)
            (value_measurable.comp measurable_prodMk_left) (weights_are_measurable k)]
          exact inner h
      _ = factor * ∫⁻ draw, ENNReal.ofReal (∑ i, hidden k draw i ^ 2) ∂law := by
          rw [lintegral_const_mul _ (squared_length_measurable _),
            lintegral_map (squared_length_measurable _) (hidden_measurable k)]
  -- One unit, before and after the ReLU, for fixed layers below.
  have unit_in_L2 : ∀ k ≤ depth, ∀ unit (h : Fin (width k) → ℝ),
      MemLp (fun draw => ∑ i, weights k draw unit i * h i) 2 law :=
    fun k hk unit h => memLp_finsetSum _ fun i _ =>
      ((weights_are_uncorrelated k hk unit).square_integrable i).mul_const _
  have folded_in_L2 : ∀ k ≤ depth, ∀ unit (h : Fin (width k) → ℝ),
      Integrable (fun draw => max (∑ i, weights k draw unit i * h i) 0 ^ 2) law := by
    intro k hk unit h
    have measurable_fold :
        Measurable fun draw => max (∑ i, weights k draw unit i * h i) 0 ^ 2 :=
      ((Finset.measurable_sum _ fun i _ =>
        (entry_measurable k unit i).mul_const _).max measurable_const).pow_const 2
    refine (unit_in_L2 k hk unit h).integrable_sq.mono'
      measurable_fold.aestronglyMeasurable (Filter.Eventually.of_forall fun draw => ?_)
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    rcases le_total 0 (∑ i, weights k draw unit i * h i) with sign | sign
    · rw [max_eq_left sign]
    · rw [max_eq_right sign]; simp [sq_nonneg]
  -- The mean of the squared length, layer by layer.
  have length_at_depth : ∀ k ≤ depth,
      ∫⁻ draw, ENNReal.ofReal (∑ i, hidden k draw i ^ 2) ∂law
        = ENNReal.ofReal (width k / width 0 * length) := by
    intro k
    induction k with
    | zero =>
        intro _
        have width_ne : (width 0 : ℝ) ≠ 0 := by
          exact_mod_cast (widths_are_positive 0 (Nat.zero_le _)).ne'
        have start : ∀ draw, hidden 0 draw = input := fun _ => rfl
        simp only [start, lintegral_const, measure_univ, mul_one, div_self width_ne,
          one_mul, ← length_def]
    | succ k so_far =>
        intro hk
        have hk' : k ≤ depth := by omega
        have width_ne : (width k : ℝ) ≠ 0 := by
          exact_mod_cast (widths_are_positive k hk').ne'
        have step := average_next_layer_first k 0
          (fun h W => ENNReal.ofReal (∑ unit, max (∑ i, W unit i * h i) 0 ^ 2))
          (by
            refine (Finset.measurable_sum _ fun unit _ => ?_).ennreal_ofReal
            refine ((Finset.measurable_sum _ fun i _ => ?_).max measurable_const).pow_const 2
            exact ((measurable_pi_apply i).comp
                ((measurable_pi_apply unit).comp measurable_snd)).mul
              ((measurable_pi_apply i).comp measurable_fst))
          (ENNReal.ofReal (width (k + 1) / width k))
          (by
            intro h
            have each_unit : ∀ unit : Fin (width (k + 1)),
                ∫ draw, max (∑ i, weights k draw unit i * h i) 0 ^ 2 ∂law
                  = 2 / width k * (∑ i, h i ^ 2) / 2 := fun unit =>
              a_relu_unit_with_symmetric_uncorrelated_weights_has_half_that_mean_square
                (entry_measurable k unit) (weights_are_uncorrelated k hk' unit)
                (weights_are_symmetric k hk' unit) h
            rw [← ofReal_integral_eq_lintegral_ofReal
                (integrable_finsetSum _ fun unit _ => folded_in_L2 k hk' unit h)
                (Filter.Eventually.of_forall fun draw =>
                  Finset.sum_nonneg fun _ _ => sq_nonneg _),
              integral_finsetSum _ fun unit _ => folded_in_L2 k hk' unit h,
              ← ENNReal.ofReal_mul (by positivity)]
            simp_rw [each_unit]
            rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
            congr 1
            field_simp)
        refine step.trans ?_
        rw [so_far hk', ← ENNReal.ofReal_mul (by positivity)]
        congr 1
        field_simp
  -- The output unit: no ReLU, so the whole mean square.
  have width_ne : (width depth : ℝ) ≠ 0 := by
    exact_mod_cast (widths_are_positive depth le_rfl).ne'
  have output_step := average_next_layer_first depth 0
    (fun h W => ENNReal.ofReal ((∑ i, W output_unit i * h i) ^ 2))
    (by
      refine ((Finset.measurable_sum _ fun i _ => ?_).pow_const 2).ennreal_ofReal
      exact ((measurable_pi_apply i).comp
          ((measurable_pi_apply output_unit).comp measurable_snd)).mul
        ((measurable_pi_apply i).comp measurable_fst))
    (ENNReal.ofReal (2 / width depth))
    (by
      intro h
      have one_unit : ∫ draw, (∑ i, weights depth draw output_unit i * h i) ^ 2 ∂law
          = 2 / width depth * ∑ i, h i ^ 2 :=
        a_unit_with_uncorrelated_weights_has_mean_square_variance_times_squared_input_length
          (weights_are_uncorrelated depth le_rfl output_unit) h
      rw [← ofReal_integral_eq_lintegral_ofReal
          (unit_in_L2 depth le_rfl output_unit h).integrable_sq
          (Filter.Eventually.of_forall fun draw => sq_nonneg _),
        one_unit, ENNReal.ofReal_mul (by positivity)])
  have output_measurable : Measurable fun draw =>
      ∑ i, weights depth draw output_unit i * hidden depth draw i :=
    Finset.measurable_sum _ fun i _ => (entry_measurable depth output_unit i).mul
      ((measurable_pi_apply i).comp (hidden_measurable depth))
  show ∫ draw, (∑ i, weights depth draw output_unit i * hidden depth draw i) ^ 2 ∂law = _
  rw [integral_eq_lintegral_of_nonneg_ae
      (Filter.Eventually.of_forall fun draw => sq_nonneg _)
      (output_measurable.pow_const 2).aestronglyMeasurable,
    output_step, length_at_depth depth le_rfl, ← ENNReal.ofReal_mul (by positivity),
    ENNReal.toReal_ofReal (by positivity)]
  field_simp

end DeepStart

end BlindLoss

end SquigglyLine
