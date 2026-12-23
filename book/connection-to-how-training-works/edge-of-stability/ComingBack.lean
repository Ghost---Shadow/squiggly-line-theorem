/-
Coming back from past the edge: where a run can land, and a wider model.

`ProductModel.lean` has two weights, `outer` and `inner`, and one label. This
file adds two things.

**Where a run can land.** The plain English of the proof of
`a_run_that_settles_lands_under_the_edge`. Near a fit a step multiplies the
miss by `1 − learning_rate × strength − learning_rate² × miss × outer × inner`.
If the run converges to a fit whose strength is above `2 / learning_rate`,
that factor converges to a number under −1. So after some step the size of the
miss grows at every step. A miss that is not zero and grows cannot converge to
zero. So a run that converges to a fit and never hits one exactly ends at a
strength of at most `2 / learning_rate`. With the imbalance, which only
shrinks while `learning_rate × |miss| ≤ 1`, this gives a second ceiling: the
strength at the end is at most `√(imbalance at the start² + 4 × label²)`
(`a_run_that_settles_lands_no_sharper_than_its_start_allows`).

**A wider model: two layers of a linear network.** The output is the inner
product of two weight vectors `outer` and `inner`, of any length, on one input
with one label. A step adds `learning_rate × miss × inner` to `outer` and
`learning_rate × miss × outer` to `inner`. Two quantities change in a simple
way at every step:

* the imbalance `‖outer‖² − ‖inner‖²` is multiplied by `1 − (learning_rate × miss)²`;
* the Gram determinant `‖outer‖² ‖inner‖² − ⟨outer, inner⟩²`, which is zero
  when the two vectors are parallel, is multiplied by its square.

And the strength `‖outer‖² + ‖inner‖²` satisfies
`strength² = imbalance² + 4 × Gram determinant + 4 × output²`. So at a fit
`strength² = excess + 4 × label²`, where the **excess**
`imbalance² + 4 × Gram determinant` is multiplied by exactly
`(1 − (learning_rate × miss)²)²` at every step. A swinging miss therefore makes
the model's excess strictly smaller: it moves towards flatter fits, for every
width. The proof is algebra: expand the inner products.

Not covered: activation functions, more than two layers, and more than one
label.

Definitions: `TAKE_STEP_ON_A_VECTOR`, `GET_EXCESS`.
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import «connection-to-how-training-works».«edge-of-stability».ProductModel

namespace SquigglyLine

namespace ComingBack

open ProductModel Filter Topology

/-- **A run that settles lands under the edge.** A run of the product model that
converges to a fit, and never has a miss of exactly zero, ends at a strength of
at most `2 / learning_rate`. -/
theorem a_run_that_settles_lands_under_the_edge
    {learning_rate label end_outer end_inner : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (outer inner : ℕ → ℝ)
    (outer_steps : ∀ t, outer (t + 1) = TAKE_STEP_ON_OUTER learning_rate label (outer t) (inner t))
    (inner_steps : ∀ t, inner (t + 1) = TAKE_STEP_ON_INNER learning_rate label (outer t) (inner t))
    (outer_settles : Tendsto outer atTop (𝓝 end_outer))
    (inner_settles : Tendsto inner atTop (𝓝 end_inner))
    (the_end_is_a_fit : GET_MISS label end_outer end_inner = 0)
    (never_exactly_fit : ∀ t, GET_MISS label (outer t) (inner t) ≠ 0) :
    let end_strength := GET_STRENGTH end_outer end_inner
    let edge := 2 / learning_rate
    end_strength ≤ edge := by
  unfold_named_pieces
  by_contra above_the_edge
  have rate_above_two : 2 < learning_rate * GET_STRENGTH end_outer end_inner := by
    have := (div_lt_iff₀ learning_rate_pos).mp (not_le.mp above_the_edge)
    linarith
  set miss := fun t => GET_MISS label (outer t) (inner t) with miss_def
  set factor := fun t => 1 - learning_rate * GET_STRENGTH (outer t) (inner t)
    - learning_rate ^ 2 * miss t * (outer t * inner t) with factor_def
  have miss_steps : ∀ t, miss (t + 1) = miss t * factor t := by
    intro t
    have after := the_miss_after_a_step_is_the_linear_step_minus_a_second_order_term
      learning_rate label (outer t) (inner t)
    simp only at after
    simp only [miss_def, factor_def, outer_steps, inner_steps]
    rw [after]
    ring
  have miss_settles : Tendsto miss atTop (𝓝 0) := by
    have product := outer_settles.mul inner_settles
    have whole := product.const_sub label
    rw [show label - end_outer * end_inner = 0 from the_end_is_a_fit] at whole
    exact whole
  have factor_settles : Tendsto factor atTop
      (𝓝 (1 - learning_rate * GET_STRENGTH end_outer end_inner)) := by
    have strength := (outer_settles.pow 2).add (inner_settles.pow 2)
    have linear_part := (strength.const_mul learning_rate).const_sub 1
    have second_part := (miss_settles.const_mul (learning_rate ^ 2)).mul
      (outer_settles.mul inner_settles)
    have whole := linear_part.sub second_part
    simp only [mul_zero, zero_mul, sub_zero] at whole
    exact whole
  have eventually_under : ∀ᶠ t in atTop, factor t < -1 :=
    factor_settles.eventually_lt_const (by linarith)
  obtain ⟨start, under_from_start⟩ := eventually_atTop.mp eventually_under
  have size_never_shrinks : ∀ n, |miss start| ≤ |miss (start + n)| := by
    intro n
    induction n with
    | zero => simp
    | succ n earlier =>
      refine le_trans earlier ?_
      rw [show start + (n + 1) = start + n + 1 by ring, miss_steps, abs_mul]
      have size_of_factor : 1 ≤ |factor (start + n)| := by
        have := under_from_start (start + n) (Nat.le_add_right _ _)
        rw [abs_of_neg (by linarith)]
        linarith
      exact le_mul_of_one_le_right (abs_nonneg _) size_of_factor
  have size_settles : Tendsto (fun n => |miss (start + n)|) atTop (𝓝 0) := by
    have shifted := (miss_settles.comp (tendsto_add_atTop_nat start)).abs
    rw [abs_zero] at shifted
    exact shifted.congr fun n => by rw [Function.comp, add_comm]
  have size_is_zero : |miss start| ≤ 0 :=
    ge_of_tendsto' size_settles size_never_shrinks
  exact never_exactly_fit start (abs_nonpos_iff.mp size_is_zero)

/-- **A run that settles lands no sharper than its start allows.** While
`(learning_rate × miss)² ≤ 2` at every step, the imbalance never grows in size,
so the strength of the fit the run lands on is at most
`√(imbalance at the start² + 4 × label²)`. -/
theorem a_run_that_settles_lands_no_sharper_than_its_start_allows
    {learning_rate label end_outer end_inner : ℝ}
    (outer inner : ℕ → ℝ)
    (outer_steps : ∀ t, outer (t + 1) = TAKE_STEP_ON_OUTER learning_rate label (outer t) (inner t))
    (inner_steps : ∀ t, inner (t + 1) = TAKE_STEP_ON_INNER learning_rate label (outer t) (inner t))
    (outer_settles : Tendsto outer atTop (𝓝 end_outer))
    (inner_settles : Tendsto inner atTop (𝓝 end_inner))
    (the_end_is_a_fit : GET_MISS label end_outer end_inner = 0)
    (the_miss_is_never_too_large :
      ∀ t, learning_rate ^ 2 * GET_MISS label (outer t) (inner t) ^ 2 ≤ 2) :
    let end_strength := GET_STRENGTH end_outer end_inner
    let ceiling := Real.sqrt (GET_IMBALANCE (outer 0) (inner 0) ^ 2 + 4 * label ^ 2)
    end_strength ≤ ceiling := by
  unfold_named_pieces
  set imbalance := fun t => GET_IMBALANCE (outer t) (inner t) with imbalance_def
  have never_grows : ∀ t, |imbalance t| ≤ |imbalance 0| := by
    intro t
    induction t with
    | zero => exact le_rfl
    | succ t earlier =>
      refine le_trans ?_ earlier
      have after := the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step
        learning_rate label (outer t) (inner t)
      simp only at after
      simp only [imbalance_def, outer_steps, inner_steps]
      rw [after, abs_mul]
      have factor_at_most_one :
          |1 - learning_rate ^ 2 * GET_MISS label (outer t) (inner t) ^ 2| ≤ 1 := by
        rw [abs_le]
        have := the_miss_is_never_too_large t
        have nonneg : 0 ≤ learning_rate ^ 2 * GET_MISS label (outer t) (inner t) ^ 2 := by
          positivity
        constructor <;> linarith
      exact mul_le_of_le_one_left (abs_nonneg _) factor_at_most_one
  have imbalance_settles : Tendsto imbalance atTop
      (𝓝 (GET_IMBALANCE end_outer end_inner)) :=
    (outer_settles.pow 2).sub (inner_settles.pow 2)
  have end_imbalance_small : |GET_IMBALANCE end_outer end_inner| ≤ |imbalance 0| :=
    le_of_tendsto' imbalance_settles.abs never_grows
  have at_the_fit :=
    at_a_fit_the_strength_squared_is_the_imbalance_squared_plus_four_label_squared
      label end_outer end_inner the_end_is_a_fit
  simp only at at_the_fit
  have squares : GET_IMBALANCE end_outer end_inner ^ 2 ≤ imbalance 0 ^ 2 :=
    sq_le_sq.mpr end_imbalance_small
  have strength_nonneg : 0 ≤ GET_STRENGTH end_outer end_inner := by
    unfold GET_STRENGTH
    positivity
  rw [Real.le_sqrt strength_nonneg (by positivity), at_the_fit]
  simp only [imbalance_def] at squares
  linarith

variable {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]

/-- One step of gradient descent on one of the two weight vectors: it moves by
the miss times the other one.

PyTorch: `own + learning_rate * (label - outer @ inner) * other` -/
def TAKE_STEP_ON_A_VECTOR (learning_rate miss : ℝ) (own other : Weights) : Weights :=
  own + (learning_rate * miss) • other

/-- The excess of the two weight vectors: the squared imbalance plus four times
the Gram determinant. It is zero exactly when the two have the same length and
are parallel.

PyTorch: `(a @ a - b @ b) ** 2 + 4 * ((a @ a) * (b @ b) - (a @ b) ** 2)` -/
noncomputable def GET_EXCESS (outer inner_weights : Weights) : ℝ :=
  (‖outer‖ ^ 2 - ‖inner_weights‖ ^ 2) ^ 2
    + 4 * (‖outer‖ ^ 2 * ‖inner_weights‖ ^ 2 - inner ℝ outer inner_weights ^ 2)

/-- **In two linear layers a step scales the excess by a square.** Imbalance
and Gram determinant are multiplied by `1 − (learning_rate × miss)²` and by its
square, for weight vectors of any length. -/
theorem in_two_linear_layers_a_step_scales_the_excess_by_a_square
    (learning_rate miss : ℝ) (outer inner_weights : Weights) :
    let new_outer := TAKE_STEP_ON_A_VECTOR learning_rate miss outer inner_weights
    let new_inner := TAKE_STEP_ON_A_VECTOR learning_rate miss inner_weights outer
    let factor := 1 - (learning_rate * miss) ^ 2
    GET_EXCESS new_outer new_inner = factor ^ 2 * GET_EXCESS outer inner_weights := by
  unfold_named_pieces
  unfold GET_EXCESS TAKE_STEP_ON_A_VECTOR
  simp only [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right,
    real_inner_smul_left, real_inner_smul_right, real_inner_comm outer inner_weights]
  ring

/-- **In two linear layers the strength of a fit is the excess and the label.**
The strength is `‖outer‖² + ‖inner‖²`, and at a fit its square is the excess
plus four times the label squared. So every fit has a strength of at least
twice the size of the label. -/
theorem in_two_linear_layers_the_strength_squared_of_a_fit_is_the_excess_plus_four_label_squared
    (label : ℝ) (outer inner_weights : Weights)
    (weights_fit_the_label : inner ℝ outer inner_weights = label) :
    let strength := ‖outer‖ ^ 2 + ‖inner_weights‖ ^ 2
    strength ^ 2 = GET_EXCESS outer inner_weights + 4 * label ^ 2
      ∧ 2 * |label| ≤ strength := by
  unfold_named_pieces
  unfold GET_EXCESS
  rw [weights_fit_the_label]
  refine ⟨by ring, ?_⟩
  have cauchy_schwarz := abs_real_inner_le_norm outer inner_weights
  rw [weights_fit_the_label] at cauchy_schwarz
  nlinarith [sq_nonneg (‖outer‖ - ‖inner_weights‖), cauchy_schwarz]

/-- **In two linear layers a swinging miss shrinks the excess.** -/
theorem in_two_linear_layers_a_swinging_miss_shrinks_the_excess
    (learning_rate miss : ℝ) (outer inner_weights : Weights)
    (miss_is_not_zero : 0 < (learning_rate * miss) ^ 2)
    (miss_is_not_too_large : (learning_rate * miss) ^ 2 < 2)
    (there_is_an_excess : 0 < GET_EXCESS outer inner_weights) :
    let new_outer := TAKE_STEP_ON_A_VECTOR learning_rate miss outer inner_weights
    let new_inner := TAKE_STEP_ON_A_VECTOR learning_rate miss inner_weights outer
    GET_EXCESS new_outer new_inner < GET_EXCESS outer inner_weights := by
  unfold_named_pieces
  have after := in_two_linear_layers_a_step_scales_the_excess_by_a_square
    learning_rate miss outer inner_weights
  simp only at after
  rw [after]
  have factor_is_below_one : (1 - (learning_rate * miss) ^ 2) ^ 2 < 1 := by
    have product := mul_pos miss_is_not_zero (sub_pos.mpr miss_is_not_too_large)
    nlinarith [product]
  calc (1 - (learning_rate * miss) ^ 2) ^ 2 * GET_EXCESS outer inner_weights
      < 1 * GET_EXCESS outer inner_weights :=
        mul_lt_mul_of_pos_right factor_is_below_one there_is_an_excess
    _ = GET_EXCESS outer inner_weights := one_mul _

end ComingBack

end SquigglyLine
