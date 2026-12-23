/-
The floor of the sharpness over all scalings of the layers of a deep ReLU
network.

`LayerRescaling.lean` finds the floor for two layers. This file finds it for
any number of layers.

* A bias-free ReLU network is homogeneous of degree one in each layer: scale
  one layer by `c > 0` and the output is scaled by `c`
  (`a_deep_relu_network_is_homogeneous_in_each_layer`).
* For every function with that property, scaling the layers by positive
  numbers with product one keeps the function, and the gradient in layer `l` is
  divided by the scale of layer `l`
  (`scaling_the_layers_keeps_the_function_and_divides_each_layers_slope`).
* So with `k l` the squared gradient length in layer `l`, the strength after
  scaling is `∑ l, k l / scale l ^ 2`. Its floor is the number of layers times
  the geometric mean of the `k l`, and it is reached
  (`the_floor_of_the_strength_over_all_scalings_is_the_layer_count_times_the_geometric_mean`).
* Over a data set the sharpness is the largest of such sums over the unit
  directions `v` in the space of outputs. Every mixture of directions gives a
  lower bound, and at the flattest scaling some mixture reaches it
  (`every_mixture_of_directions_is_a_floor_for_the_sharpness`,
  `the_flattest_scaling_reaches_the_floor_of_some_mixture_of_directions`).

A scale is written `exp (−t l / 2)` in the last two theorems, so that the sum
is `∑ l, exp (t l) × k l` and "the scales have product one" is `∑ l, t l = 0`.
-/
import Mathlib.Analysis.MeanInequalities
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.Calculus.FDeriv.Comp
import Mathlib.Analysis.Calculus.FDeriv.Const
import Mathlib.Analysis.Calculus.FDeriv.Linear
import Mathlib.Analysis.SpecialFunctions.Pow.NNReal
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace DeepFloor

open Real

/-! ### A deep ReLU network is homogeneous in each layer -/

section Network

variable {Units : Type*} [Fintype Units]

/-- One layer: the weights applied to the values, then a ReLU.

PyTorch: `torch.relu(weight @ values)` -/
def APPLY_LAYER (values : Units → ℝ) (weight : Units → Units → ℝ) : Units → ℝ :=
  fun unit => max (∑ other, weight unit other * values other) 0

/-- A bias-free ReLU network: the layers one after the other, then a linear
readout. -/
def GET_NETWORK_OUTPUT (layers : List (Units → Units → ℝ)) (readout input : Units → ℝ) : ℝ :=
  ∑ unit, readout unit * layers.foldl APPLY_LAYER input unit

lemma a_layer_passes_positive_scales
    {weight_scale value_scale : ℝ}
    (weight_scale_nonneg : 0 ≤ weight_scale) (value_scale_nonneg : 0 ≤ value_scale)
    (values : Units → ℝ) (weight : Units → Units → ℝ) :
    APPLY_LAYER (value_scale • values) (weight_scale • weight)
      = (weight_scale * value_scale) • APPLY_LAYER values weight := by
  funext unit
  have sum_scales :
      (∑ other, (weight_scale • weight) unit other * (value_scale • values) other)
        = (weight_scale * value_scale) * ∑ other, weight unit other * values other := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun other _ => ?_
    simp only [Pi.smul_apply, smul_eq_mul]
    ring
  simp only [APPLY_LAYER, Pi.smul_apply, smul_eq_mul] at sum_scales ⊢
  rw [sum_scales, mul_max_of_nonneg _ _ (mul_nonneg weight_scale_nonneg value_scale_nonneg),
    mul_zero]

/-- **A deep ReLU network is homogeneous of degree one in each layer.** Scaling
one layer by a number that is not negative scales the output by it. The readout
is a layer too. -/
theorem a_deep_relu_network_is_homogeneous_in_each_layer
    {scale : ℝ}
    (scale_nonneg : 0 ≤ scale)
    (before after : List (Units → Units → ℝ))
    (weight : Units → Units → ℝ)
    (readout input : Units → ℝ) :
    let output := GET_NETWORK_OUTPUT (before ++ weight :: after) readout input
    let inner_layer_scales :=
      GET_NETWORK_OUTPUT (before ++ (scale • weight) :: after) readout input = scale * output
    let readout_scales :=
      GET_NETWORK_OUTPUT (before ++ weight :: after) (scale • readout) input = scale * output
    inner_layer_scales ∧ readout_scales := by
  unfold_named_pieces
  have values_scale : ∀ (layers : List (Units → Units → ℝ)) (values : Units → ℝ) (c : ℝ),
      0 ≤ c → layers.foldl APPLY_LAYER (c • values) = c • layers.foldl APPLY_LAYER values := by
    intro layers
    induction layers with
    | nil => intro values c _; rfl
    | cons head tail step =>
        intro values c c_nonneg
        have first := a_layer_passes_positive_scales zero_le_one c_nonneg values head
        rw [one_smul, one_mul] at first
        rw [List.foldl_cons, List.foldl_cons, first, step _ c c_nonneg]
  constructor
  · unfold GET_NETWORK_OUTPUT
    rw [List.foldl_append, List.foldl_append, List.foldl_cons, List.foldl_cons]
    have first := a_layer_passes_positive_scales scale_nonneg zero_le_one
      (before.foldl APPLY_LAYER input) weight
    rw [one_smul, mul_one] at first
    rw [first, values_scale _ _ _ scale_nonneg, Finset.mul_sum]
    refine Finset.sum_congr rfl fun unit _ => ?_
    simp only [Pi.smul_apply, smul_eq_mul]
    ring
  · unfold GET_NETWORK_OUTPUT
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun unit _ => ?_
    simp only [Pi.smul_apply, smul_eq_mul]
    ring

end Network

/-! ### What the scaling does to the gradient -/

section Slopes

variable {Layer : Type*} [Fintype Layer] [DecidableEq Layer]
variable {Weights : Layer → Type*} [∀ layer, NormedAddCommGroup (Weights layer)]
  [∀ layer, NormedSpace ℝ (Weights layer)]

/-- **Scaling the layers keeps the function and divides each layer's slope by
its scale.** For every function that is homogeneous of degree one in each layer,
and positive scales with product one. -/
theorem scaling_the_layers_keeps_the_function_and_divides_each_layers_slope
    (output : (∀ layer, Weights layer) → ℝ)
    (homogeneous_in_each_layer : ∀ (weights : ∀ layer, Weights layer) (layer : Layer) (c : ℝ),
      0 < c → output (Function.update weights layer (c • weights layer)) = c * output weights)
    {scale : Layer → ℝ}
    (scales_are_positive : ∀ layer, 0 < scale layer)
    (scales_multiply_to_one : ∏ layer, scale layer = 1)
    (weights : ∀ layer, Weights layer)
    (the_layer : Layer)
    (slope : Weights the_layer →L[ℝ] ℝ)
    (the_output_has_that_slope : HasFDerivAt
      (fun moved => output (Function.update weights the_layer moved)) slope
      (weights the_layer)) :
    let scaled := fun layer => scale layer • weights layer
    let same_function := output scaled = output weights
    let slope_is_divided := HasFDerivAt
      (fun moved => output (Function.update scaled the_layer moved))
      ((scale the_layer)⁻¹ • slope) (scaled the_layer)
    same_function ∧ slope_is_divided := by
  unfold_named_pieces
  have scale_some : ∀ (some_layers : Finset Layer) (a_weights : ∀ layer, Weights layer),
      output (fun layer => if layer ∈ some_layers then scale layer • a_weights layer
          else a_weights layer)
        = (∏ layer ∈ some_layers, scale layer) * output a_weights := by
    intro some_layers a_weights
    induction some_layers using Finset.induction_on with
    | empty => simp
    | insert new_layer old_layers is_new step =>
        set old := fun layer => if layer ∈ old_layers then scale layer • a_weights layer
          else a_weights layer with old_def
        have as_update : (fun layer => if layer ∈ insert new_layer old_layers
              then scale layer • a_weights layer else a_weights layer)
            = Function.update old new_layer (scale new_layer • old new_layer) := by
          funext layer
          by_cases same : layer = new_layer
          · subst same
            simp [old_def, is_new]
          · simp [old_def, Finset.mem_insert, same]
        rw [as_update, homogeneous_in_each_layer _ _ _ (scales_are_positive new_layer), step,
          Finset.prod_insert is_new, mul_assoc]
  have scale_all : ∀ a_weights : ∀ layer, Weights layer,
      output (fun layer => scale layer • a_weights layer) = output a_weights := by
    intro a_weights
    have := scale_some Finset.univ a_weights
    simpa [scales_multiply_to_one] using this
  refine ⟨scale_all weights, ?_⟩
  have scale_ne : scale the_layer ≠ 0 := (scales_are_positive the_layer).ne'
  have slice_is_the_old_slice :
      (fun moved => output (Function.update (fun layer => scale layer • weights layer)
          the_layer moved))
        = fun moved => output (Function.update weights the_layer ((scale the_layer)⁻¹ • moved)) := by
    funext moved
    have as_scaled : Function.update (fun layer => scale layer • weights layer) the_layer moved
        = fun layer => scale layer •
            Function.update weights the_layer ((scale the_layer)⁻¹ • moved) layer := by
      funext layer
      by_cases same : layer = the_layer
      · subst same
        simp [smul_smul, mul_inv_cancel₀ scale_ne]
      · simp [Function.update_of_ne same]
    rw [as_scaled, scale_all]
  rw [slice_is_the_old_slice]
  have shrink : HasFDerivAt (fun moved : Weights the_layer => (scale the_layer)⁻¹ • moved)
      ((scale the_layer)⁻¹ • ContinuousLinearMap.id ℝ (Weights the_layer))
      (scale the_layer • weights the_layer) :=
    ((scale the_layer)⁻¹ • ContinuousLinearMap.id ℝ (Weights the_layer)).hasFDerivAt
  have at_the_point : (scale the_layer)⁻¹ • scale the_layer • weights the_layer
      = weights the_layer := by
    rw [smul_smul, inv_mul_cancel₀ scale_ne, one_smul]
  have chained := HasFDerivAt.comp (scale the_layer • weights the_layer)
    (g := fun moved => output (Function.update weights the_layer moved))
    (by rw [at_the_point]; exact the_output_has_that_slope) shrink
  refine chained.congr_fderiv ?_
  ext move
  simp

end Slopes

/-! ### The floor along one direction -/

section Floor

variable {Layer : Type*} [Fintype Layer] [Nonempty Layer]

/-- The number of layers times the geometric mean of the parts. -/
noncomputable def GET_FLOOR (part : Layer → ℝ) : ℝ :=
  Fintype.card Layer * (∏ layer, part layer) ^ ((Fintype.card Layer : ℝ)⁻¹)

lemma the_floor_is_at_most_every_weighted_sum
    (part weight : Layer → ℝ)
    (parts_nonneg : ∀ layer, 0 ≤ part layer)
    (weights_pos : ∀ layer, 0 < weight layer)
    (weights_multiply_to_one : ∏ layer, weight layer = 1) :
    GET_FLOOR part ≤ ∑ layer, weight layer * part layer := by
  have count_pos : (0 : ℝ) < Fintype.card Layer := by exact_mod_cast Fintype.card_pos
  have means := geom_mean_le_arith_mean_weighted Finset.univ
    (fun _ : Layer => ((Fintype.card Layer : ℝ))⁻¹) (fun layer => weight layer * part layer)
    (fun _ _ => by positivity)
    (by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_inv_cancel₀ count_pos.ne'])
    (fun layer _ => mul_nonneg (weights_pos layer).le (parts_nonneg layer))
  rw [finset_prod_rpow _ _ (fun layer _ => mul_nonneg (weights_pos layer).le (parts_nonneg layer)),
    Finset.prod_mul_distrib, weights_multiply_to_one, one_mul, ← Finset.mul_sum] at means
  unfold GET_FLOOR
  have := mul_le_mul_of_nonneg_left means count_pos.le
  rwa [← mul_assoc (Fintype.card Layer : ℝ), mul_inv_cancel₀ count_pos.ne', one_mul] at this
  where
  finset_prod_rpow (s : Finset Layer) (f : Layer → ℝ) (nonneg : ∀ i ∈ s, 0 ≤ f i) :
      ∀ power : ℝ, ∏ i ∈ s, f i ^ power = (∏ i ∈ s, f i) ^ power :=
    fun power => Real.finsetProd_rpow s f nonneg power

/-- **The floor of the strength over all scalings is the layer count times the
geometric mean.** `part layer` is the squared gradient length in one layer. No
positive scales with product one give a smaller sum of `part / scale²`, and if
no part is zero one choice gives exactly that. -/
theorem the_floor_of_the_strength_over_all_scalings_is_the_layer_count_times_the_geometric_mean
    (part : Layer → ℝ)
    (parts_are_positive : ∀ layer, 0 < part layer) :
    let get_strength := fun scale : Layer → ℝ => ∑ layer, part layer / scale layer ^ 2
    let is_a_scaling := fun scale : Layer → ℝ =>
      (∀ layer, 0 < scale layer) ∧ ∏ layer, scale layer = 1
    let no_scaling_is_flatter := ∀ scale, is_a_scaling scale → GET_FLOOR part ≤ get_strength scale
    let one_scaling_reaches_it :=
      ∃ scale, is_a_scaling scale ∧ get_strength scale = GET_FLOOR part
    no_scaling_is_flatter ∧ one_scaling_reaches_it := by
  unfold_named_pieces
  have count_pos : (0 : ℝ) < Fintype.card Layer := by exact_mod_cast Fintype.card_pos
  constructor
  · rintro scale ⟨scales_pos, scales_one⟩
    have bound := the_floor_is_at_most_every_weighted_sum part
      (fun layer => (scale layer ^ 2)⁻¹) (fun layer => (parts_are_positive layer).le)
      (fun layer => by have := scales_pos layer; positivity)
      (by rw [Finset.prod_inv_distrib, Finset.prod_pow, scales_one]; norm_num)
    refine bound.trans_eq (Finset.sum_congr rfl fun layer _ => ?_)
    rw [div_eq_mul_inv, mul_comm]
  · set mean := (∏ layer, part layer) ^ ((Fintype.card Layer : ℝ)⁻¹) with mean_def
    have product_pos : 0 < ∏ layer, part layer :=
      Finset.prod_pos fun layer _ => parts_are_positive layer
    have mean_pos : 0 < mean := Real.rpow_pos_of_pos product_pos _
    have mean_power : mean ^ Fintype.card Layer = ∏ layer, part layer := by
      rw [mean_def]
      exact Real.rpow_inv_natCast_pow product_pos.le Fintype.card_ne_zero
    refine ⟨fun layer => Real.sqrt (part layer / mean), ⟨fun layer => ?_, ?_⟩, ?_⟩
    · exact Real.sqrt_pos.mpr (div_pos (parts_are_positive layer) mean_pos)
    · have each_nonneg : ∀ layer, 0 ≤ part layer / mean :=
        fun layer => (div_pos (parts_are_positive layer) mean_pos).le
      have squared : (∏ layer, Real.sqrt (part layer / mean)) ^ 2 = 1 := by
        rw [← Finset.prod_pow]
        simp_rw [Real.sq_sqrt (each_nonneg _)]
        rw [Finset.prod_div_distrib, Finset.prod_const, Finset.card_univ, mean_power,
          div_self product_pos.ne']
      have nonneg : 0 ≤ ∏ layer, Real.sqrt (part layer / mean) :=
        Finset.prod_nonneg fun layer _ => Real.sqrt_nonneg _
      nlinarith
    · have each : ∀ layer, part layer / Real.sqrt (part layer / mean) ^ 2 = mean := by
        intro layer
        rw [Real.sq_sqrt (div_pos (parts_are_positive layer) mean_pos).le]
        have := (parts_are_positive layer).ne'
        field_simp
      simp_rw [each]
      rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
      rfl

/-! ### The floor over a data set -/

/-- The sharpness after scaling: the largest weighted sum over the directions.
`parts` holds, for each unit direction in the space of outputs, the squared
gradient length in each layer. -/
noncomputable def GET_SHARPNESS (parts : Set (Layer → ℝ)) (log_scale : Layer → ℝ) : ℝ :=
  sSup ((fun part => ∑ layer, exp (log_scale layer) * part layer) '' parts)

omit [Nonempty Layer] in
lemma the_sum_is_continuous (log_scale : Layer → ℝ) :
    Continuous fun part : Layer → ℝ => ∑ layer, exp (log_scale layer) * part layer := by
  fun_prop

lemma every_direction_is_under_the_sharpness
    {parts : Set (Layer → ℝ)} (parts_are_compact : IsCompact parts) (log_scale : Layer → ℝ)
    {part : Layer → ℝ} (is_a_direction : part ∈ parts) :
    ∑ layer, exp (log_scale layer) * part layer ≤ GET_SHARPNESS parts log_scale :=
  le_csSup (parts_are_compact.image (the_sum_is_continuous log_scale)).bddAbove
    ⟨part, is_a_direction, rfl⟩

/-- **Every mixture of directions is a floor for the sharpness**, at every
scaling whose product is one. -/
theorem every_mixture_of_directions_is_a_floor_for_the_sharpness
    {parts : Set (Layer → ℝ)}
    (parts_are_compact : IsCompact parts)
    (parts_are_nonneg : ∀ part ∈ parts, ∀ layer, 0 ≤ part layer)
    {mixture : Layer → ℝ}
    (is_a_mixture : mixture ∈ closure (convexHull ℝ parts))
    (log_scale : Layer → ℝ)
    (scales_multiply_to_one : ∑ layer, log_scale layer = 0) :
    GET_FLOOR mixture ≤ GET_SHARPNESS parts log_scale := by
  set good := {point : Layer → ℝ | (∀ layer, 0 ≤ point layer) ∧
    ∑ layer, exp (log_scale layer) * point layer ≤ GET_SHARPNESS parts log_scale} with good_def
  have good_is_convex : Convex ℝ good := by
    rintro first ⟨first_nonneg, first_under⟩ second ⟨second_nonneg, second_under⟩ a b
      a_nonneg b_nonneg a_b
    refine ⟨fun layer => ?_, ?_⟩
    · exact add_nonneg (mul_nonneg a_nonneg (first_nonneg layer))
        (mul_nonneg b_nonneg (second_nonneg layer))
    · have split : ∑ layer, exp (log_scale layer) * (a • first + b • second) layer
          = a * (∑ layer, exp (log_scale layer) * first layer)
            + b * ∑ layer, exp (log_scale layer) * second layer := by
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun layer _ => ?_
        simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
        ring
      rw [split]
      calc _ ≤ a * GET_SHARPNESS parts log_scale + b * GET_SHARPNESS parts log_scale :=
            add_le_add (mul_le_mul_of_nonneg_left first_under a_nonneg)
              (mul_le_mul_of_nonneg_left second_under b_nonneg)
        _ = GET_SHARPNESS parts log_scale := by rw [← add_mul, a_b, one_mul]
  have good_is_closed : IsClosed good := by
    have as_intersection : good = (⋂ layer, {point : Layer → ℝ | 0 ≤ point layer}) ∩
        {point | ∑ layer, exp (log_scale layer) * point layer
          ≤ GET_SHARPNESS parts log_scale} := by
      ext point
      simp [good_def]
    rw [as_intersection]
    exact (isClosed_iInter fun layer => isClosed_le continuous_const (continuous_apply layer)).inter
      (isClosed_le (the_sum_is_continuous log_scale) continuous_const)
  have directions_are_good : parts ⊆ good := fun part is_one =>
    ⟨parts_are_nonneg part is_one,
      every_direction_is_under_the_sharpness parts_are_compact log_scale is_one⟩
  have mixture_is_good : mixture ∈ good :=
    closure_minimal (convexHull_min directions_are_good good_is_convex) good_is_closed is_a_mixture
  exact (the_floor_is_at_most_every_weighted_sum mixture (fun layer => exp (log_scale layer))
    mixture_is_good.1 (fun _ => exp_pos _)
    (by rw [← exp_sum, scales_multiply_to_one, exp_zero])).trans mixture_is_good.2

/-- **The flattest scaling reaches the floor of some mixture of directions.** So
the floor of the sharpness over all scalings is the largest, over mixtures of
directions, of the layer count times the geometric mean of the parts. -/
theorem the_flattest_scaling_reaches_the_floor_of_some_mixture_of_directions
    {parts : Set (Layer → ℝ)}
    (parts_are_compact : IsCompact parts)
    (there_is_a_direction : parts.Nonempty)
    (parts_are_nonneg : ∀ part ∈ parts, ∀ layer, 0 ≤ part layer)
    (flattest : Layer → ℝ)
    (its_scales_multiply_to_one : ∑ layer, flattest layer = 0)
    (none_is_flatter : ∀ log_scale : Layer → ℝ, ∑ layer, log_scale layer = 0 →
      GET_SHARPNESS parts flattest ≤ GET_SHARPNESS parts log_scale) :
    ∃ mixture ∈ closure (convexHull ℝ parts),
      GET_SHARPNESS parts flattest = GET_FLOOR mixture := by
  classical
  set top := GET_SHARPNESS parts flattest with top_def
  set share : (Layer → ℝ) → (Layer → ℝ) :=
    fun part layer => exp (flattest layer) * part layer with share_def
  have count_pos : (0 : ℝ) < Fintype.card Layer := by exact_mod_cast Fintype.card_pos
  have share_is_continuous : Continuous share := by
    simp only [share_def]
    fun_prop
  -- the point where every layer has the same share of the sharpness
  set level : Layer → ℝ := fun _ => top / Fintype.card Layer with level_def
  have level_is_reached : level ∈ closure (convexHull ℝ
      (share '' {part ∈ parts | ∑ layer, share part layer = top})) := by
    by_contra is_not
    obtain ⟨functional, threshold, level_below, hull_above⟩ :=
      geometric_hahn_banach_point_closed (convex_convexHull ℝ _).closure isClosed_closure is_not
    set coefficient : Layer → ℝ := fun layer => functional (Pi.single layer 1) with coefficient_def
    have functional_is_a_sum : ∀ point : Layer → ℝ,
        functional point = ∑ layer, point layer * coefficient layer := by
      intro point
      conv_lhs => rw [← Finset.univ_sum_single point]
      rw [map_sum]
      refine Finset.sum_congr rfl fun layer _ => ?_
      have : Pi.single layer (point layer) = point layer • (Pi.single layer 1 : Layer → ℝ) := by
        rw [← Pi.single_smul, smul_eq_mul, mul_one]
      rw [this, map_smul, smul_eq_mul]
    set average := (∑ layer, coefficient layer) / Fintype.card Layer with average_def
    set direction : Layer → ℝ := fun layer => average - coefficient layer with direction_def
    have direction_sums_to_zero : ∑ layer, direction layer = 0 := by
      simp only [direction_def, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ,
        nsmul_eq_mul, average_def]
      field_simp
      ring
    set margin := threshold - functional level with margin_def
    have margin_pos : 0 < margin := by rw [margin_def]; linarith
    set tilt : (Layer → ℝ) → ℝ := fun part => ∑ layer, share part layer * direction layer
      with tilt_def
    have tilt_is_continuous : Continuous tilt := by
      simp only [tilt_def, share_def]
      fun_prop
    have total_is_continuous : Continuous fun part => ∑ layer, share part layer :=
      the_sum_is_continuous flattest
    have top_directions_tilt_down : ∀ part ∈ parts, ∑ layer, share part layer = top →
        tilt part ≤ -margin := by
      intro part is_one is_top
      have above := hull_above (share part)
        (subset_closure (subset_convexHull ℝ _ ⟨part, ⟨is_one, is_top⟩, rfl⟩))
      have level_value : functional level = average * top := by
        rw [functional_is_a_sum, average_def]
        simp only [level_def]
        rw [← Finset.mul_sum]
        ring
      have tilt_value : tilt part = average * top - functional (share part) := by
        rw [functional_is_a_sum, ← is_top, Finset.mul_sum, ← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl fun layer _ => ?_
        simp only [direction_def]
        ring
      rw [tilt_value, margin_def, level_value]
      linarith
    -- the directions that do not tilt down stay away from the top
    set flat_ones := parts ∩ {part | -(margin / 2) ≤ tilt part} with flat_ones_def
    have flat_ones_are_compact : IsCompact flat_ones :=
      parts_are_compact.inter_right (isClosed_le continuous_const tilt_is_continuous)
    obtain ⟨gap, gap_pos, flat_ones_are_below⟩ : ∃ gap > 0, ∀ part ∈ flat_ones,
        ∑ layer, share part layer ≤ top - gap := by
      rcases flat_ones.eq_empty_or_nonempty with empty | nonempty
      · exact ⟨1, one_pos, fun part member => by simp [empty] at member⟩
      · obtain ⟨highest, highest_member, highest_is_max⟩ :=
          flat_ones_are_compact.exists_isMaxOn nonempty total_is_continuous.continuousOn
        have under : ∑ layer, share highest layer ≤ top :=
          every_direction_is_under_the_sharpness parts_are_compact flattest highest_member.1
        have strictly : ∑ layer, share highest layer < top := by
          refine lt_of_le_of_ne under fun is_top => ?_
          have down := top_directions_tilt_down highest highest_member.1 is_top
          have not_down : -(margin / 2) ≤ tilt highest := highest_member.2
          linarith
        refine ⟨top - ∑ layer, share highest layer, by linarith, fun part member => ?_⟩
        have := highest_is_max member
        simp only [Set.mem_ofPred_eq] at this
        linarith
    obtain ⟨tilt_bound, tilt_bound_holds⟩ :=
      parts_are_compact.exists_bound_of_continuousOn tilt_is_continuous.continuousOn
    set second : (Layer → ℝ) → ℝ := fun part => ∑ layer, share part layer * direction layer ^ 2
      with second_def
    have second_is_continuous : Continuous second := by
      simp only [second_def, share_def]
      fun_prop
    obtain ⟨second_bound, second_bound_holds⟩ :=
      parts_are_compact.exists_bound_of_continuousOn second_is_continuous.continuousOn
    obtain ⟨widest, widest_is⟩ : ∃ widest : ℝ, widest = 1 + ∑ layer, |direction layer| :=
      ⟨_, rfl⟩
    have widest_pos : 0 < widest := by
      rw [widest_is]
      exact add_pos_of_pos_of_nonneg one_pos (Finset.sum_nonneg fun _ _ => abs_nonneg _)
    have tilt_bound_nonneg : 0 ≤ tilt_bound := by
      obtain ⟨part, is_one⟩ := there_is_a_direction
      exact (norm_nonneg _).trans (tilt_bound_holds part is_one)
    have second_bound_nonneg : 0 ≤ second_bound := by
      obtain ⟨part, is_one⟩ := there_is_a_direction
      exact (norm_nonneg _).trans (second_bound_holds part is_one)
    -- a small enough step along `direction`
    set step := min (1 / widest) (min (gap / (2 * (tilt_bound + second_bound + 1)))
      (margin / (4 * (second_bound + 1)))) with step_def
    have step_pos : 0 < step :=
      lt_min (by positivity) (lt_min (by positivity) (by positivity))
    have step_le_widest : step ≤ 1 / widest := min_le_left _ _
    have step_le_gap : step ≤ gap / (2 * (tilt_bound + second_bound + 1)) :=
      (min_le_right _ _).trans (min_le_left _ _)
    have step_le_margin : step ≤ margin / (4 * (second_bound + 1)) :=
      (min_le_right _ _).trans (min_le_right _ _)
    have step_le_one : step ≤ 1 := by
      refine step_le_widest.trans ?_
      rw [div_le_one widest_pos, widest_is]
      exact le_add_of_nonneg_right (Finset.sum_nonneg fun _ _ => abs_nonneg _)
    set moved : Layer → ℝ := fun layer => flattest layer + step * direction layer with moved_def
    have moved_sums_to_zero : ∑ layer, moved layer = 0 := by
      simp only [moved_def, Finset.sum_add_distrib, ← Finset.mul_sum, its_scales_multiply_to_one,
        direction_sums_to_zero, mul_zero, add_zero]
    have each_is_below : ∀ part ∈ parts, ∑ layer, exp (moved layer) * part layer < top := by
      intro part is_one
      have small : ∀ layer, |step * direction layer| ≤ 1 := by
        intro layer
        rw [abs_mul, abs_of_pos step_pos]
        have under_widest : |direction layer| ≤ widest := by
          rw [widest_is]
          have := Finset.single_le_sum (f := fun l => |direction l|) (fun _ _ => abs_nonneg _)
            (Finset.mem_univ layer)
          linarith
        calc step * |direction layer| ≤ (1 / widest) * widest :=
              mul_le_mul step_le_widest under_widest (abs_nonneg _) (by positivity)
          _ = 1 := one_div_mul_cancel widest_pos.ne'
      have expanded : ∑ layer, exp (moved layer) * part layer
          ≤ (∑ layer, share part layer) + step * tilt part + step ^ 2 * second part := by
        simp only [tilt_def, second_def]
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
        refine Finset.sum_le_sum fun layer _ => ?_
        have near := (abs_le.mp (abs_exp_sub_one_sub_id_le (small layer))).2
        have share_nonneg : 0 ≤ share part layer :=
          mul_nonneg (exp_pos _).le (parts_are_nonneg part is_one layer)
        have split : exp (moved layer) * part layer
            = share part layer * exp (step * direction layer) := by
          simp only [moved_def, share_def, exp_add]
          ring
        rw [split]
        have : exp (step * direction layer)
            ≤ 1 + step * direction layer + (step * direction layer) ^ 2 := by linarith
        calc share part layer * exp (step * direction layer)
            ≤ share part layer
                * (1 + step * direction layer + (step * direction layer) ^ 2) :=
              mul_le_mul_of_nonneg_left this share_nonneg
          _ = _ := by ring
      have second_le : second part ≤ second_bound :=
        (le_abs_self _).trans (second_bound_holds part is_one)
      have tilt_le : tilt part ≤ tilt_bound :=
        (le_abs_self _).trans (tilt_bound_holds part is_one)
      have total_le : ∑ layer, share part layer ≤ top :=
        every_direction_is_under_the_sharpness parts_are_compact flattest is_one
      have square_le : step ^ 2 ≤ step := by nlinarith
      by_cases tilts : -(margin / 2) ≤ tilt part
      · have below := flat_ones_are_below part ⟨is_one, tilts⟩
        have first_order : step * tilt part ≤ step * tilt_bound :=
          mul_le_mul_of_nonneg_left tilt_le step_pos.le
        have second_order : step ^ 2 * second part ≤ step * second_bound :=
          (mul_le_mul_of_nonneg_left second_le (sq_nonneg _)).trans
            (mul_le_mul_of_nonneg_right square_le second_bound_nonneg)
        have in_all : step * (tilt_bound + second_bound + 1) ≤ gap / 2 := by
          have := (le_div_iff₀ (by positivity)).mp step_le_gap
          linarith
        nlinarith
      · have first_order : step * tilt part ≤ step * (-(margin / 2)) :=
          mul_le_mul_of_nonneg_left (le_of_lt (not_le.mp tilts)) step_pos.le
        have second_order : step ^ 2 * second part ≤ step * (step * second_bound) := by
          have := mul_le_mul_of_nonneg_left second_le (sq_nonneg step)
          nlinarith
        have in_all : step * second_bound < margin / 2 := by
          have := (le_div_iff₀ (by positivity)).mp step_le_margin
          nlinarith
        have := mul_lt_mul_of_pos_left in_all step_pos
        nlinarith
    obtain ⟨highest, highest_member, highest_is⟩ :=
      (parts_are_compact.image (the_sum_is_continuous moved)).sSup_mem
        (there_is_a_direction.image _)
    have lower : GET_SHARPNESS parts moved < top := by
      unfold GET_SHARPNESS
      rw [← highest_is]
      exact each_is_below highest highest_member
    exact absurd (none_is_flatter moved moved_sums_to_zero) (not_le.mpr lower)
  -- turn the shares back into parts
  set unshare : (Layer → ℝ) → (Layer → ℝ) :=
    fun point layer => exp (-flattest layer) * point layer with unshare_def
  have unshare_is_linear : IsLinearMap ℝ unshare := by
    constructor
    · intro first second
      funext layer
      simp only [unshare_def, Pi.add_apply]
      ring
    · intro c point
      funext layer
      simp only [unshare_def, Pi.smul_apply, smul_eq_mul]
      ring
  have unshare_is_continuous : Continuous unshare := by
    simp only [unshare_def]
    fun_prop
  refine ⟨unshare level, ?_, ?_⟩
  · have undone : unshare '' (share '' {part ∈ parts | ∑ layer, share part layer = top})
        = {part ∈ parts | ∑ layer, share part layer = top} := by
      rw [Set.image_image]
      have : ∀ part : Layer → ℝ, unshare (share part) = part := by
        intro part
        funext layer
        simp only [unshare_def, share_def]
        rw [← mul_assoc, ← exp_add, neg_add_cancel, exp_zero, one_mul]
      simp only [this, Set.image_id']
    have carried : unshare level ∈ closure (unshare '' convexHull ℝ
        (share '' {part ∈ parts | ∑ layer, share part layer = top})) :=
      image_closure_subset_closure_image unshare_is_continuous ⟨level, level_is_reached, rfl⟩
    rw [unshare_is_linear.image_convexHull, undone] at carried
    exact closure_mono (convexHull_mono (Set.sep_subset _ _)) carried
  · have top_nonneg : 0 ≤ top := by
      obtain ⟨part, is_one⟩ := there_is_a_direction
      exact (Finset.sum_nonneg fun layer _ =>
        mul_nonneg (exp_pos _).le (parts_are_nonneg part is_one layer)).trans
        (every_direction_is_under_the_sharpness parts_are_compact flattest is_one)
    have product : ∏ layer, unshare level layer
        = (top / Fintype.card Layer) ^ Fintype.card Layer := by
      simp only [unshare_def, level_def]
      rw [Finset.prod_mul_distrib, ← exp_sum, Finset.sum_neg_distrib, its_scales_multiply_to_one,
        neg_zero, exp_zero, one_mul, Finset.prod_const, Finset.card_univ]
    unfold GET_FLOOR
    rw [product, Real.pow_rpow_inv_natCast (by positivity) Fintype.card_ne_zero]
    field_simp

end Floor

end DeepFloor

end SquigglyLine
