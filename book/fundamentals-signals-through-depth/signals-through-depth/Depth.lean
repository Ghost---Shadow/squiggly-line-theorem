/-
# What depth does to a signal

Three facts about a stack of layers.

**One unit.** A unit adds up `weight × input` over its inputs. Let the weights be
random, with mean zero, uncorrelated, each with mean square `v` (independent
weights of mean zero and variance `v` are such weights). Then the mean square of
the unit is `v × |x|²`: in the square of the sum, the terms with two different
weights average to zero. If the law of the weights does not change when all of
them change sign, the unit is as often `t` as `-t`. A ReLU keeps the positive
half, and `max(t, 0)² + max(-t, 0)² = t²`, so the mean square after the ReLU is
half of `v × |x|²`.

**Layers of norm at most `g`.** A layer that moves two inputs apart at most `g`
times is `g`-Lipschitz. Slopes multiply, so a stack of `depth` such layers is
`g ^ depth`-Lipschitz. If each layer sends zero to zero, the output is at most
`g ^ depth` times the input. The gradient that comes back through the stack is
the transpose of its derivative, and the norm of the derivative is at most the
Lipschitz constant, so it grows by at most `g ^ depth` too. At a point where the
stack has no derivative, Lean takes the derivative to be zero.

**Sigmoid layers with weights.** A layer `input ↦ sigmoid(weight × input + bias)`
has slope at most `|weight| / 4`. A stack of `depth` of them, with every
`|weight|` at most `weight_bound`, has slope at most `(weight_bound / 4) ^ depth`.

Definitions: `HAS_UNCORRELATED_WEIGHTS`, `RUN_STACK`, `RUN_SIGMOID_STACK`.
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.MeasureTheory.Function.L2Space
import «fundamentals-signals-through-depth».«signals-through-depth».Activations

namespace SquigglyLine

namespace SignalDepth

open MeasureTheory Real NNReal
open scoped ENNReal

/-! ### One unit -/

/-- Random weights with mean square `variance` whose different entries are
uncorrelated. Independent weights of mean zero and variance `variance` satisfy
this. -/
structure HAS_UNCORRELATED_WEIGHTS {Draws Index : Type*} [MeasurableSpace Draws]
    [DecidableEq Index] (law : Measure Draws) (weight : Index → Draws → ℝ)
    (variance : ℝ) : Prop where
  square_integrable : ∀ i, MemLp (weight i) 2 law
  second_moment : ∀ i j,
    ∫ draw, weight i draw * weight j draw ∂law = if i = j then variance else 0

variable {Draws : Type*} [MeasurableSpace Draws] {Index : Type*} [Fintype Index]
  [DecidableEq Index] {law : Measure Draws} {weight : Index → Draws → ℝ}
  {variance : ℝ}

/-- **A unit with uncorrelated weights of mean square `v` has mean square
`v × |x|²`.** -/
theorem a_unit_with_uncorrelated_weights_has_mean_square_variance_times_squared_input_length
    (weights_are_uncorrelated : HAS_UNCORRELATED_WEIGHTS law weight variance)
    (input : Index → ℝ) :
    let unit := fun draw => ∑ i, weight i draw * input i
    let squared_input_length := ∑ i, input i ^ 2
    ∫ draw, unit draw ^ 2 ∂law = variance * squared_input_length := by
  unfold_named_pieces
  have each_term : ∀ i j : Index,
      Integrable (fun draw => input i * input j * (weight i draw * weight j draw)) law :=
    fun i j => ((weights_are_uncorrelated.square_integrable i).integrable_mul
      (weights_are_uncorrelated.square_integrable j)).const_mul _
  have square_as_pairs : ∀ draw, (∑ i, weight i draw * input i) ^ 2
      = ∑ i, ∑ j, input i * input j * (weight i draw * weight j draw) := by
    intro draw
    rw [sq, Finset.sum_mul_sum]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
  simp_rw [square_as_pairs]
  rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => each_term i j,
    Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [integral_finsetSum _ fun j _ => each_term i j]
  simp_rw [integral_const_mul, weights_are_uncorrelated.second_moment, mul_ite, mul_zero]
  rw [Finset.sum_ite_eq Finset.univ i, ite_eq_left (Finset.mem_univ i)]
  ring

/-- **After a ReLU the unit keeps half of that mean square**, if the law of its
weights does not change when all of them change sign. -/
theorem a_relu_unit_with_symmetric_uncorrelated_weights_has_half_that_mean_square
    (weight_is_measurable : ∀ i, Measurable (weight i))
    (weights_are_uncorrelated : HAS_UNCORRELATED_WEIGHTS law weight variance)
    (weights_are_symmetric :
      law.map (fun draw i => -weight i draw) = law.map (fun draw i => weight i draw))
    (input : Index → ℝ) :
    let unit := fun draw => ∑ i, weight i draw * input i
    let folded_unit := fun draw => max (unit draw) 0
    let squared_input_length := ∑ i, input i ^ 2
    ∫ draw, folded_unit draw ^ 2 ∂law = variance * squared_input_length / 2 := by
  unfold_named_pieces
  set unit := fun draw => ∑ i, weight i draw * input i with unit_def
  have unit_square :
      ∫ draw, unit draw ^ 2 ∂law = variance * ∑ i, input i ^ 2 :=
    a_unit_with_uncorrelated_weights_has_mean_square_variance_times_squared_input_length
      weights_are_uncorrelated input
  have unit_measurable : Measurable unit :=
    Finset.measurable_sum _ fun i _ => (weight_is_measurable i).mul_const _
  have unit_in_L2 : MemLp unit 2 law :=
    memLp_finsetSum _ fun i _ =>
      (weights_are_uncorrelated.square_integrable i).mul_const _
  -- The folded unit and the folded mirrored unit have the same mean square.
  let folded_square := fun weights : Index → ℝ => max (∑ i, weights i * input i) 0 ^ 2
  have folded_square_measurable : Measurable folded_square :=
    ((Finset.measurable_sum _ fun i _ =>
      (measurable_pi_apply i).mul_const _).max measurable_const).pow_const 2
  have mirrored_is_the_same :
      ∫ draw, max (-unit draw) 0 ^ 2 ∂law = ∫ draw, max (unit draw) 0 ^ 2 ∂law := by
    have changed := congrArg (fun m => ∫ weights, folded_square weights ∂m)
      weights_are_symmetric
    have mirrored_measurable :
        Measurable (fun (draw : Draws) (i : Index) => -weight i draw) :=
      measurable_pi_iff.mpr fun i => (weight_is_measurable i).neg
    have weights_measurable :
        Measurable (fun (draw : Draws) (i : Index) => weight i draw) :=
      measurable_pi_iff.mpr weight_is_measurable
    rw [integral_map mirrored_measurable.aemeasurable
        folded_square_measurable.aestronglyMeasurable,
      integral_map weights_measurable.aemeasurable
        folded_square_measurable.aestronglyMeasurable] at changed
    simpa only [folded_square, neg_mul, Finset.sum_neg_distrib] using changed
  -- The two folds together give the square of the unit.
  have two_folds : ∀ t : ℝ, max t 0 ^ 2 + max (-t) 0 ^ 2 = t ^ 2 := by
    intro t
    rcases le_total 0 t with h | h
    · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h)]; ring
    · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h)]; ring
  have folded_in_L2 : ∀ sign : ℝ,
      Integrable (fun draw => max (sign * unit draw) 0 ^ 2) law := by
    intro sign
    refine (unit_in_L2.const_mul sign).integrable_sq.mono'
      (((unit_measurable.const_mul sign).max measurable_const).pow_const 2).aestronglyMeasurable
      (Filter.Eventually.of_forall fun draw => ?_)
    rw [Real.norm_of_nonneg (sq_nonneg _)]
    nlinarith [two_folds (sign * unit draw), sq_nonneg (max (-(sign * unit draw)) 0)]
  have sum_of_folds :
      ∫ draw, max (unit draw) 0 ^ 2 ∂law + ∫ draw, max (-unit draw) 0 ^ 2 ∂law
        = ∫ draw, unit draw ^ 2 ∂law := by
    have plus : Integrable (fun draw => max (unit draw) 0 ^ 2) law := by
      simpa using folded_in_L2 1
    have minus : Integrable (fun draw => max (-unit draw) 0 ^ 2) law := by
      simpa using folded_in_L2 (-1)
    rw [← integral_add plus minus]
    simp_rw [two_folds]
  show ∫ draw, max (unit draw) 0 ^ 2 ∂law = _
  linarith

/-! ### Layers of norm at most `gain` -/

variable {Space : ℕ → Type*} [∀ k, NormedAddCommGroup (Space k)]
  [∀ k, InnerProductSpace ℝ (Space k)] [∀ k, CompleteSpace (Space k)]

/-- The first `depth` layers of a stack, one after the other. -/
def RUN_STACK (layer : ∀ k, Space k → Space (k + 1)) :
    ∀ depth, Space 0 → Space depth
  | 0 => fun input => input
  | depth + 1 => fun input => layer depth (RUN_STACK layer depth input)

omit [∀ k, InnerProductSpace ℝ (Space k)] [∀ k, CompleteSpace (Space k)] in
/-- **Layers that stretch by at most `gain` make a stack that stretches by at
most `gain ^ depth`.** -/
theorem a_stack_of_layers_of_norm_at_most_gain_stretches_at_most_gain_to_the_depth
    (layer : ∀ k, Space k → Space (k + 1)) (gain : ℝ≥0)
    (each_layer_stretches_at_most_gain : ∀ k, LipschitzWith gain (layer k))
    (depth : ℕ) :
    LipschitzWith (gain ^ depth) (RUN_STACK layer depth) := by
  induction depth with
  | zero => rw [pow_zero]; exact LipschitzWith.id
  | succ depth so_far =>
      rw [pow_succ']
      exact (each_layer_stretches_at_most_gain depth).comp so_far

omit [∀ k, InnerProductSpace ℝ (Space k)] [∀ k, CompleteSpace (Space k)] in
/-- **The output is at most `gain ^ depth` times the input**, when each layer
sends zero to zero. -/
theorem the_output_of_the_stack_is_at_most_gain_to_the_depth_times_the_input
    (layer : ∀ k, Space k → Space (k + 1)) (gain : ℝ≥0)
    (each_layer_stretches_at_most_gain : ∀ k, LipschitzWith gain (layer k))
    (each_layer_keeps_zero : ∀ k, layer k 0 = 0)
    (depth : ℕ) (input : Space 0) :
    ‖RUN_STACK layer depth input‖ ≤ (gain : ℝ) ^ depth * ‖input‖ := by
  have stack_of_zero : ∀ n, RUN_STACK layer n (0 : Space 0) = 0 := by
    intro n
    induction n with
    | zero => rfl
    | succ n so_far => simp only [RUN_STACK, so_far, each_layer_keeps_zero]
  have bound :=
    (a_stack_of_layers_of_norm_at_most_gain_stretches_at_most_gain_to_the_depth
      layer gain each_layer_stretches_at_most_gain depth).dist_le_mul input 0
  rwa [stack_of_zero, dist_zero_right, dist_zero_right, NNReal.coe_pow] at bound

/-- **The gradient grows by at most `gain ^ depth`.** A gradient `at_the_output`
of the loss at the top of the stack comes back to the input as the transpose of
the derivative applied to it. -/
theorem the_gradient_through_the_stack_is_at_most_gain_to_the_depth_times_the_gradient_at_the_top
    (layer : ∀ k, Space k → Space (k + 1)) (gain : ℝ≥0)
    (each_layer_stretches_at_most_gain : ∀ k, LipschitzWith gain (layer k))
    (depth : ℕ) (input : Space 0) (at_the_output : Space depth) :
    let derivative := fderiv ℝ (RUN_STACK layer depth) input
    let at_the_input := derivative.adjoint at_the_output
    ‖at_the_input‖ ≤ (gain : ℝ) ^ depth * ‖at_the_output‖ := by
  unfold_named_pieces
  have derivative_is_short :
      ‖fderiv ℝ (RUN_STACK layer depth) input‖ ≤ (gain : ℝ) ^ depth := by
    rw [← NNReal.coe_pow]
    exact norm_fderiv_le_of_lipschitz ℝ
      (a_stack_of_layers_of_norm_at_most_gain_stretches_at_most_gain_to_the_depth
        layer gain each_layer_stretches_at_most_gain depth)
  refine (ContinuousLinearMap.le_opNorm _ _).trans
    (mul_le_mul_of_nonneg_right ?_ (norm_nonneg _))
  rwa [LinearIsometryEquiv.norm_map]

/-! ### Sigmoid layers with weights -/

/-- The first `depth` layers of a chain of sigmoid units, each with its own
weight and bias. -/
noncomputable def RUN_SIGMOID_STACK (weight bias : ℕ → ℝ) : ℕ → ℝ → ℝ
  | 0 => fun input => input
  | depth + 1 => fun input =>
      sigmoid (weight depth * RUN_SIGMOID_STACK weight bias depth input + bias depth)

/-- **A stack of sigmoid layers has slope at most `(|w| / 4) ^ depth`.** Every
weight is at most `weight_bound` in size. -/
theorem a_stack_of_sigmoid_layers_has_slope_at_most_quarter_weight_bound_to_the_depth
    (weight bias : ℕ → ℝ) (weight_bound : ℝ≥0)
    (each_weight_is_bounded : ∀ k, ‖weight k‖₊ ≤ weight_bound)
    (depth : ℕ) :
    let stack_slope_limit : SlopeLimit := (weight_bound / 4) ^ depth
    LipschitzWith stack_slope_limit (RUN_SIGMOID_STACK weight bias depth) := by
  unfold_named_pieces
  induction depth with
  | zero => rw [pow_zero]; exact LipschitzWith.id
  | succ depth so_far =>
      have affine : LipschitzWith weight_bound
          (fun h : ℝ => weight depth * h + bias depth) := by
        refine LipschitzWith.of_dist_le_mul fun a b => ?_
        have size : ‖weight depth‖ ≤ (weight_bound : ℝ) := by
          exact_mod_cast each_weight_is_bounded depth
        rw [dist_add_right, Real.dist_eq, Real.dist_eq, ← mul_sub, abs_mul]
        exact mul_le_mul_of_nonneg_right size (abs_nonneg _)
      have quarter : LipschitzWith (1 / 4) sigmoid :=
        sigmoid_is_no_steeper_than_one_quarter
      have one_more := (quarter.comp affine).comp so_far
      have same_limit : (weight_bound / 4) ^ (depth + 1)
          = 1 / 4 * weight_bound * (weight_bound / 4) ^ depth := by
        rw [pow_succ']; ring
      rw [same_limit]
      exact one_more

end SignalDepth

end SquigglyLine
