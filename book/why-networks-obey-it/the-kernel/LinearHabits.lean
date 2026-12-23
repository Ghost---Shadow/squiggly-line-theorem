/-
The habits of training, for any model that is linear in its weights.

A model that is linear in its weights over fixed features, whatever the
features are (waves, a lift, egg cartons), is one linear map `predict` from
the weights to the outputs on the data. The training loss with weight decay is
`‖predict weights - labels‖² + decay × ‖weights‖²`. It is a parabola in every
direction, and that settles the habits.

* At a fit, a move of the weights costs `‖predict move‖² + decay × ‖move‖²`,
  exactly. This is the price of forgetting, and the curvature of the loss.
* Deleting one weight is one such move, so pruning has an exact price.
* Less weight decay gives a flatter loss around a longer fit.
* Gradient descent converges from every start exactly when the learning rate
  times the sharpness is under 2 in every eigendirection.

Why. Expand the square around the fit. The term linear in the move is zero,
because the fit is where the derivative is zero, and what is left is the
square of the move. For gradient descent, the gap to the fit along an
eigendirection of `predict† predict + decay` is multiplied by the same number
at every step.

| Name                  | Meaning                                                    |
|-----------------------|------------------------------------------------------------|
| `GET_DECAYED_LOSS`    | squared error plus `decay` times the squared weights       |
| `IS_A_DECAYED_FIT`    | the derivative of that loss is zero in every direction     |
| `GET_MOVE_COST`       | `‖predict move‖² + decay × ‖move‖²`                        |
| `TAKE_DECAYED_STEP`   | one step of gradient descent on that loss                  |

The same kernel is in `Kernel.lean` (`same_kernel_gives_same_training_path`).
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecificLimits.Normed

namespace SquigglyLine.LinearHabits

open scoped InnerProductSpace
open Filter Topology

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]

/-- The training loss with weight decay.
Python: `sum((predict @ w - labels) ** 2) + decay * sum(w ** 2)`. -/
noncomputable def GET_DECAYED_LOSS
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (weights : Weights) : ℝ :=
  ‖predict weights - labels‖ ^ 2 + decay * ‖weights‖ ^ 2

/-- The derivative of the loss is zero in every direction. -/
def IS_A_DECAYED_FIT
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (fit : Weights) : Prop :=
  ∀ direction,
    ⟪predict fit - labels, predict direction⟫_ℝ
      + decay * ⟪fit, direction⟫_ℝ = 0

/-- What a move of the weights away from a fit costs. -/
noncomputable def GET_MOVE_COST
    (predict : Weights →ₗ[ℝ] Outputs)
    (decay : ℝ)
    (move : Weights) : ℝ :=
  ‖predict move‖ ^ 2 + decay * ‖move‖ ^ 2

/-- The loss after any move, fit or not. -/
theorem the_loss_after_a_move_is_the_loss_plus_the_slope_along_it_plus_the_move_cost
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (weights move : Weights) :
    let slope_along_the_move :=
      ⟪predict weights - labels, predict move⟫_ℝ
        + decay * ⟪weights, move⟫_ℝ
    GET_DECAYED_LOSS predict labels decay (weights + move)
      = GET_DECAYED_LOSS predict labels decay weights
        + 2 * slope_along_the_move
        + GET_MOVE_COST predict decay move := by
  intro slope_along_the_move
  have split_error :
      predict (weights + move) - labels
        = (predict weights - labels) + predict move := by
    rw [map_add]
    abel
  simp only [slope_along_the_move, GET_DECAYED_LOSS, GET_MOVE_COST,
    split_error, norm_add_sq_real]
  ring

/-- **A move away from the fit costs exactly the move cost.** This is the price
of forgetting and the curvature of the loss. -/
theorem the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (fit move : Weights)
    (is_a_fit : IS_A_DECAYED_FIT predict labels decay fit) :
    GET_DECAYED_LOSS predict labels decay (fit + move)
      = GET_DECAYED_LOSS predict labels decay fit
        + GET_MOVE_COST predict decay move := by
  rw [the_loss_after_a_move_is_the_loss_plus_the_slope_along_it_plus_the_move_cost,
    is_a_fit move]
  ring

/-- A weight vector that no other beats is a fit. -/
theorem weights_with_the_least_decayed_loss_are_a_fit
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (best : Weights)
    (is_best : ∀ weights,
      GET_DECAYED_LOSS predict labels decay best
        ≤ GET_DECAYED_LOSS predict labels decay weights) :
    IS_A_DECAYED_FIT predict labels decay best := by
  intro direction
  set slope := ⟪predict best - labels, predict direction⟫_ℝ
    + decay * ⟪best, direction⟫_ℝ with slope_def
  set curve := GET_MOVE_COST predict decay direction with curve_def
  have along_the_line : ∀ step : ℝ, 0 ≤ curve * (step * step) + (2 * slope) * step + 0 := by
    intro step
    have not_below := is_best (best + step • direction)
    rw [the_loss_after_a_move_is_the_loss_plus_the_slope_along_it_plus_the_move_cost]
      at not_below
    have move_cost_scales :
        GET_MOVE_COST predict decay (step • direction)
          = curve * (step * step) := by
      simp only [curve_def, GET_MOVE_COST, map_smul, norm_smul, mul_pow,
        Real.norm_eq_abs, sq_abs]
      ring
    simp only [map_smul, real_inner_smul_right, move_cost_scales] at not_below
    rw [slope_def]
    nlinarith [not_below]
  have discriminant := discrim_le_zero along_the_line
  unfold discrim at discriminant
  nlinarith [sq_nonneg slope, discriminant]

/-- **Less weight decay is flatter and farther.** The best weights under the
smaller decay are at least as long, and the loss around them is at least as
flat in every direction. -/
theorem less_decay_gives_a_longer_fit_in_a_flatter_loss
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (small_decay large_decay : ℝ)
    (less_decay : small_decay < large_decay)
    (small_fit large_fit : Weights)
    (small_is_best : ∀ weights,
      GET_DECAYED_LOSS predict labels small_decay small_fit
        ≤ GET_DECAYED_LOSS predict labels small_decay weights)
    (large_is_best : ∀ weights,
      GET_DECAYED_LOSS predict labels large_decay large_fit
        ≤ GET_DECAYED_LOSS predict labels large_decay weights) :
    ‖large_fit‖ ≤ ‖small_fit‖
      ∧ ∀ direction,
        GET_MOVE_COST predict small_decay direction
          ≤ GET_MOVE_COST predict large_decay direction := by
  constructor
  · have small_wins := small_is_best large_fit
    have large_wins := large_is_best small_fit
    unfold GET_DECAYED_LOSS at small_wins large_wins
    have squares : ‖large_fit‖ ^ 2 ≤ ‖small_fit‖ ^ 2 := by
      nlinarith [small_wins, large_wins]
    exact le_of_pow_le_pow_left₀ two_ne_zero (norm_nonneg _) squares
  · intro direction
    unfold GET_MOVE_COST
    nlinarith [mul_le_mul_of_nonneg_right less_decay.le
      (sq_nonneg ‖direction‖)]

/-- **Deleting one weight at a fit has an exact price**: its square times what
one unit of it costs. -/
theorem deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit
    {WeightIndex : Type*} [Fintype WeightIndex] [DecidableEq WeightIndex]
    (predict : EuclideanSpace ℝ WeightIndex →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (fit : EuclideanSpace ℝ WeightIndex)
    (is_a_fit : IS_A_DECAYED_FIT predict labels decay fit)
    (deleted : WeightIndex) :
    let unit_of_the_weight := EuclideanSpace.single deleted (1 : ℝ)
    let pruned := fit - fit deleted • unit_of_the_weight
    GET_DECAYED_LOSS predict labels decay pruned
      = GET_DECAYED_LOSS predict labels decay fit
        + fit deleted ^ 2
          * GET_MOVE_COST predict decay unit_of_the_weight := by
  intro unit_of_the_weight pruned
  have pruned_is_a_move :
      pruned = fit + (-fit deleted) • unit_of_the_weight := by
    simp only [pruned, neg_smul, sub_eq_add_neg]
  rw [pruned_is_a_move,
    the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost
      predict labels decay fit _ is_a_fit]
  simp only [GET_MOVE_COST, map_smul, norm_smul, mul_pow, norm_neg,
    Real.norm_eq_abs, sq_abs]
  ring

section EdgeOfStability

variable [FiniteDimensional ℝ Weights] [FiniteDimensional ℝ Outputs]

/-- Half the second derivative of the loss: `predict† predict + decay`. -/
noncomputable def GET_HALF_CURVATURE
    (predict : Weights →ₗ[ℝ] Outputs)
    (decay : ℝ) : Weights →ₗ[ℝ] Weights :=
  LinearMap.adjoint predict ∘ₗ predict + decay • LinearMap.id

/-- One step of gradient descent on the loss with weight decay.
Python: `w - rate * 2 * (predict.T @ (predict @ w - labels) + decay * w)`. -/
noncomputable def TAKE_DECAYED_STEP
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay learning_rate : ℝ)
    (weights : Weights) : Weights :=
  weights - (2 * learning_rate)
    • (LinearMap.adjoint predict (predict weights - labels) + decay • weights)

/-- **The edge of stability.** With weight decay above zero there are
directions that are eigendirections of the curvature, and gradient descent
converges to the fit from every start exactly when the learning rate times the
sharpness (twice the eigenvalue) is under 2 in each of them. -/
theorem gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay learning_rate : ℝ)
    (decay_positive : 0 < decay)
    (rate_positive : 0 < learning_rate)
    (fit : Weights)
    (is_a_fit : IS_A_DECAYED_FIT predict labels decay fit) :
    (∀ start, Tendsto
        (fun step_count =>
          (TAKE_DECAYED_STEP predict labels decay learning_rate)^[step_count]
            start)
        atTop (𝓝 fit))
      ↔ ∀ (eigenvalue : ℝ) (direction : Weights), direction ≠ 0 →
          GET_HALF_CURVATURE predict decay direction
            = eigenvalue • direction →
          learning_rate * (2 * eigenvalue) < 2 := by
  set curvature := GET_HALF_CURVATURE predict decay with curvature_def
  -- the fit is a resting point
  have fit_rests :
      LinearMap.adjoint predict (predict fit - labels) + decay • fit = 0 := by
    apply ext_inner_right ℝ
    intro direction
    rw [inner_add_left, inner_zero_left, LinearMap.adjoint_inner_left,
      real_inner_smul_left]
    exact is_a_fit direction
  -- one step multiplies the gap to the fit
  have gap_step : ∀ weights,
      TAKE_DECAYED_STEP predict labels decay learning_rate weights - fit
        = (weights - fit) - (2 * learning_rate) • curvature (weights - fit) := by
    intro weights
    have gradient_is_curvature_of_gap :
        LinearMap.adjoint predict (predict weights - labels) + decay • weights
          = curvature (weights - fit) := by
      rw [← sub_zero
        (LinearMap.adjoint predict (predict weights - labels) + decay • weights),
        ← fit_rests]
      simp only [curvature_def, GET_HALF_CURVATURE, LinearMap.add_apply,
        LinearMap.comp_apply, LinearMap.smul_apply, LinearMap.id_apply,
        map_sub]
      abel
    unfold TAKE_DECAYED_STEP
    rw [gradient_is_curvature_of_gap]
    abel
  -- along an eigendirection the gap is a geometric sequence
  have gap_along : ∀ (eigenvalue : ℝ) (direction : Weights),
      curvature direction = eigenvalue • direction →
      ∀ (size : ℝ) (step_count : ℕ),
        (TAKE_DECAYED_STEP predict labels decay learning_rate)^[step_count]
            (fit + size • direction) - fit
          = (size * (1 - 2 * learning_rate * eigenvalue) ^ step_count)
              • direction := by
    intro eigenvalue direction is_eigen size step_count
    induction step_count with
    | zero => simp
    | succ step_count previous =>
      rw [Function.iterate_succ_apply', gap_step, previous, map_smul, is_eigen,
        smul_smul, smul_smul, ← sub_smul]
      congr 1
      ring
  -- the eigenvalues are at least the decay
  have eigenvalue_positive : ∀ (eigenvalue : ℝ) (direction : Weights),
      direction ≠ 0 → curvature direction = eigenvalue • direction →
      0 < eigenvalue := by
    intro eigenvalue direction nonzero is_eigen
    have quadratic :
        ⟪curvature direction, direction⟫_ℝ
          = ‖predict direction‖ ^ 2 + decay * ‖direction‖ ^ 2 := by
      simp only [curvature_def, GET_HALF_CURVATURE, LinearMap.add_apply,
        LinearMap.comp_apply, LinearMap.smul_apply, LinearMap.id_apply,
        inner_add_left, LinearMap.adjoint_inner_left, real_inner_smul_left,
        real_inner_self_eq_norm_sq]
    rw [is_eigen, real_inner_smul_left, real_inner_self_eq_norm_sq] at quadratic
    have length_positive : 0 < ‖direction‖ ^ 2 := by
      have := norm_pos_iff.mpr nonzero
      positivity
    have : 0 < eigenvalue * ‖direction‖ ^ 2 := by
      rw [quadratic]
      have := mul_pos decay_positive length_positive
      positivity
    exact pos_of_mul_pos_left this length_positive.le
  constructor
  · intro converges eigenvalue direction nonzero is_eigen
    have gap_goes_to_zero :
        Tendsto (fun step_count =>
          (1 - 2 * learning_rate * eigenvalue) ^ step_count • direction)
          atTop (𝓝 0) := by
      have shifted := (converges (fit + (1 : ℝ) • direction)).sub_const fit
      rw [sub_self] at shifted
      refine shifted.congr (fun step_count => ?_)
      rw [gap_along eigenvalue direction is_eigen, one_mul]
    have sizes := gap_goes_to_zero.norm
    simp only [norm_smul, norm_pow, norm_zero] at sizes
    have powers : Tendsto
        (fun step_count : ℕ => ‖1 - 2 * learning_rate * eigenvalue‖ ^ step_count)
        atTop (𝓝 0) := by
      have divided := sizes.div_const ‖direction‖
      rw [zero_div] at divided
      refine divided.congr (fun step_count => ?_)
      rw [mul_div_assoc, div_self (norm_ne_zero_iff.mpr nonzero), mul_one]
    rw [tendsto_pow_atTop_nhds_zero_iff_norm_lt_one, norm_norm,
      Real.norm_eq_abs, abs_lt] at powers
    linarith [powers.1]
  · intro under_two start
    have symmetric : curvature.IsSymmetric := by
      intro first second
      simp only [curvature_def, GET_HALF_CURVATURE, LinearMap.add_apply,
        LinearMap.comp_apply, LinearMap.smul_apply, LinearMap.id_apply,
        inner_add_left, inner_add_right, LinearMap.adjoint_inner_left,
        LinearMap.adjoint_inner_right, real_inner_smul_left,
        real_inner_smul_right]
    set basis := symmetric.eigenvectorBasis rfl with basis_def
    set values := symmetric.eigenvalues rfl with values_def
    have is_eigen : ∀ index, curvature (basis index)
        = values index • basis index := fun index => by
      simp [basis_def, values_def]
    -- the gap after any number of steps, direction by direction
    have gap_formula : ∀ step_count,
        (TAKE_DECAYED_STEP predict labels decay learning_rate)^[step_count]
            start - fit
          = ∑ index, (basis.repr (start - fit) index
              * (1 - 2 * learning_rate * values index) ^ step_count)
                • basis index := by
      intro step_count
      induction step_count with
      | zero =>
        simp only [Function.iterate_zero, id_eq, pow_zero, mul_one]
        exact (basis.sum_repr (start - fit)).symm
      | succ step_count previous =>
        rw [Function.iterate_succ_apply', gap_step, previous, map_sum,
          Finset.smul_sum, ← Finset.sum_sub_distrib]
        refine Finset.sum_congr rfl (fun index _ => ?_)
        rw [map_smul, is_eigen, smul_smul, smul_smul, ← sub_smul]
        congr 1
        ring
    have every_term : ∀ index, Tendsto (fun step_count : ℕ =>
        (basis.repr (start - fit) index
          * (1 - 2 * learning_rate * values index) ^ step_count) • basis index)
        atTop (𝓝 0) := by
      intro index
      have nonzero : basis index ≠ 0 := basis.orthonormal.ne_zero index
      have value_positive :=
        eigenvalue_positive _ _ nonzero (is_eigen index)
      have below := under_two _ _ nonzero (is_eigen index)
      have small : |1 - 2 * learning_rate * values index| < 1 := by
        have := mul_pos rate_positive value_positive
        rw [abs_lt]
        constructor <;> linarith
      have powers := tendsto_pow_atTop_nhds_zero_of_abs_lt_one small
      have scaled := (powers.const_mul
        (basis.repr (start - fit) index)).smul_const (basis index)
      simpa using scaled
    have gap_goes_to_zero := tendsto_finsetSum Finset.univ
      (fun index _ => every_term index)
    rw [Finset.sum_const_zero] at gap_goes_to_zero
    have back := (gap_goes_to_zero.congr
      (fun step_count => (gap_formula step_count).symm)).add_const fit
    simpa using back

end EdgeOfStability

end SquigglyLine.LinearHabits
