/-
Gradient descent at every step: it reaches the fit formula below the edge, and
two models with nearly the same kernel stay near each other all the way.

The model is linear in its weights, `predict weights`. Its kernel is
`K = predict ∘ adjoint predict`. The `floor` of the kernel is a number with
`floor * ‖v‖² ≤ ‖adjoint predict v‖²` for every `v`: the smallest eigenvalue of
`K`, or anything below it.

The plain English of the proofs.

* **The inverse is bounded by one over the floor.** Put `u = K⁻¹ v`. Then
  `floor * ‖u‖² ≤ ⟪K u, u⟫ = ⟪v, u⟫ ≤ ‖v‖ * ‖u‖`. Divide by `‖u‖`.
* **The floor is the smallest eigenvalue.** A symmetric kernel has a basis of
  eigenvectors at right angles. In that basis `⟪K v, v⟫` is the sum of
  eigenvalue times coordinate squared, and no eigenvalue is under the floor.
* **A step shrinks the error.** One step sends the error `r` to
  `r - rate * K r`. Its squared length is
  `‖r‖² - 2 rate ‖A† r‖² + rate² ‖A A† r‖²`, and the last term is at most
  `rate² ‖A‖² ‖A† r‖²`. So below the edge, `rate * ‖A‖² < 2`, each step takes
  away at least `rate * (2 - rate * ‖A‖²) * floor` of the squared length.
* **So descent reaches the fit formula.** The errors go to zero. The weights
  never leave `start + range of A†`, where the distance to the fit is at most
  the error over `√floor`.
* **At most half the edge, the factor is exactly `1 - rate * floor`.** Then
  `B = 1 - rate * K` is symmetric and `⟪B v, v⟫` lies between 0 and
  `(1 - rate * floor) ‖v‖²`. Such an operator shrinks every vector by at least
  that factor.
* **Every step, two models.** The two answers at a test point are sums over the
  steps of the test row matched against the error. Split the difference into the
  difference of the rows and the difference of the errors. The errors shrink
  geometrically, so both sums are bounded by their values for ever, which are
  the two terms of the bound for the fitted curves.
-/
import Mathlib.Analysis.InnerProductSpace.Spectrum
import «connection-to-similarity-and-counting».«same-kernel».SameKernel

namespace SquigglyLine

open ContinuousLinearMap Filter Topology

variable {Weights OtherWeights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup OtherWeights] [InnerProductSpace ℝ OtherWeights]
  [CompleteSpace OtherWeights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

omit [CompleteSpace Outputs] in
/-- **The inverse kernel is bounded by one over the floor.** If
`floor * ‖v‖² ≤ ⟪kernel v, v⟫` for every `v`, then anything that undoes the
kernel makes a vector at most `1 / floor` times as long. -/
theorem an_inverse_of_a_kernel_with_a_floor_stretches_by_at_most_one_over_the_floor
    (kernel kernel_inverse : Outputs → Outputs)
    {floor : ℝ}
    (floor_pos : 0 < floor)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ inner ℝ (kernel vector) vector)
    (kernel_inverse_works : ∀ vector, kernel (kernel_inverse vector) = vector)
    (vector : Outputs) :
    ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor := by
  set answer := kernel_inverse vector with answer_def
  have at_the_answer := kernel_above_floor answer
  rw [show kernel answer = vector from kernel_inverse_works vector] at at_the_answer
  have cauchy_schwarz := real_inner_le_norm vector answer
  rw [le_div_iff₀ floor_pos]
  rcases eq_or_lt_of_le (norm_nonneg answer) with answer_is_zero | answer_pos
  · rw [← answer_is_zero, zero_mul]
    exact norm_nonneg _
  · refine le_of_mul_le_mul_right ?_ answer_pos
    calc ‖answer‖ * floor * ‖answer‖
        = floor * ‖answer‖ ^ 2 := by ring
      _ ≤ ‖vector‖ * ‖answer‖ := at_the_answer.trans cauchy_schwarz

/-- **The floor is the smallest eigenvalue.** A symmetric kernel all of whose
eigenvalues are at least `floor` has `floor * ‖v‖² ≤ ⟪kernel v, v⟫`. -/
theorem a_symmetric_kernel_with_every_eigenvalue_at_least_the_floor_has_that_floor
    {Vectors : Type*} [NormedAddCommGroup Vectors] [InnerProductSpace ℝ Vectors]
    [FiniteDimensional ℝ Vectors]
    (kernel : Vectors →ₗ[ℝ] Vectors)
    (kernel_is_symmetric : kernel.IsSymmetric)
    (floor : ℝ)
    (every_eigenvalue_is_at_least_the_floor :
      ∀ index, floor ≤ kernel_is_symmetric.eigenvalues rfl index)
    (vector : Vectors) :
    floor * ‖vector‖ ^ 2 ≤ inner ℝ (kernel vector) vector := by
  set basis := kernel_is_symmetric.eigenvectorBasis rfl with basis_def
  set eigenvalues := kernel_is_symmetric.eigenvalues rfl with eigenvalues_def
  have the_inner_product :
      inner ℝ (kernel vector) vector
        = ∑ index, eigenvalues index * (inner ℝ (basis index) vector) ^ 2 := by
    rw [← OrthonormalBasis.sum_inner_mul_inner basis (kernel vector) vector]
    refine Finset.sum_congr rfl fun index _ => ?_
    have moved_across :
        inner ℝ (kernel vector) (basis index)
          = eigenvalues index * inner ℝ (basis index) vector := by
      rw [kernel_is_symmetric vector (basis index), basis_def,
        kernel_is_symmetric.apply_eigenvectorBasis rfl index]
      simp only [RCLike.ofReal_real_eq_id, id_eq, real_inner_smul_right]
      rw [real_inner_comm]
    rw [moved_across]
    ring
  have the_squared_length :
      ‖vector‖ ^ 2 = ∑ index, (inner ℝ (basis index) vector) ^ 2 := by
    rw [← basis.sum_sq_norm_inner_right vector]
    exact Finset.sum_congr rfl fun index _ => by rw [Real.norm_eq_abs, sq_abs]
  rw [the_inner_product, the_squared_length, Finset.mul_sum]
  exact Finset.sum_le_sum fun index _ =>
    mul_le_mul_of_nonneg_right (every_eigenvalue_is_at_least_the_floor index)
      (sq_nonneg _)

/-- **Below the edge a step shrinks the error.** With `rate * ‖predict‖² < 2`
one step sends the squared length of an error to at most
`1 - rate * (2 - rate * ‖predict‖²) * floor` times what it was. -/
theorem below_the_edge_a_step_shrinks_the_squared_error_by_a_fixed_share
    (predict : Weights →L[ℝ] Outputs)
    {floor learning_rate : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (below_the_edge : learning_rate * ‖predict‖ ^ 2 < 2)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (error : Outputs) :
    let error_after := error - learning_rate • predict (adjoint predict error)
    let share_taken :=
      learning_rate * (2 - learning_rate * ‖predict‖ ^ 2) * floor
    ‖error_after‖ ^ 2 ≤ (1 - share_taken) * ‖error‖ ^ 2 := by
  intro error_after share_taken
  set pulled := adjoint predict error with pulled_def
  have the_middle_term : inner ℝ error (predict pulled) = ‖pulled‖ ^ 2 := by
    rw [← adjoint_inner_left, ← pulled_def, real_inner_self_eq_norm_sq]
  have the_last_term : ‖predict pulled‖ ^ 2 ≤ ‖predict‖ ^ 2 * ‖pulled‖ ^ 2 := by
    rw [← mul_pow]
    exact pow_le_pow_left₀ (norm_nonneg _) (predict.le_opNorm _) 2
  have expanded :
      ‖error_after‖ ^ 2
        = ‖error‖ ^ 2 - 2 * learning_rate * ‖pulled‖ ^ 2
          + learning_rate ^ 2 * ‖predict pulled‖ ^ 2 := by
    simp only [error_after]
    rw [norm_sub_sq_real, real_inner_smul_right, the_middle_term, norm_smul,
      mul_pow, Real.norm_eq_abs, sq_abs]
    ring
  have floor_at_error := kernel_above_floor error
  rw [← pulled_def] at floor_at_error
  have gain_nonneg :
      0 ≤ learning_rate * (2 - learning_rate * ‖predict‖ ^ 2) :=
    mul_nonneg learning_rate_nonneg (by linarith)
  have from_the_floor :=
    mul_le_mul_of_nonneg_left floor_at_error gain_nonneg
  have from_the_norm :=
    mul_le_mul_of_nonneg_left the_last_term (sq_nonneg learning_rate)
  rw [expanded]
  simp only [share_taken]
  nlinarith [from_the_floor, from_the_norm]

/-- **Gradient descent reaches the fit formula below the edge.** With a kernel
that has a positive floor and `rate * ‖predict‖² < 2`, the weights of gradient
descent tend to `start + A† K⁻¹ residual`. -/
theorem gradient_descent_tends_to_the_fit_formula_below_the_edge
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {floor learning_rate : ℝ}
    (floor_pos : 0 < floor)
    (learning_rate_pos : 0 < learning_rate)
    (below_the_edge : learning_rate * ‖predict‖ ^ 2 < 2)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights := fun step_count : ℕ =>
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights
    let fit := weights + adjoint predict
      (kernel_inverse (GET_RESIDUAL linear_predict labels weights))
    Tendsto trained_weights atTop (𝓝 fit) := by
  intro linear_predict trained_weights fit
  set error := fun step_count : ℕ =>
    GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
      (trained_weights step_count) with error_def
  have next_weights : ∀ step_count,
      trained_weights (step_count + 1)
        = trained_weights step_count
          + learning_rate • adjoint predict (error step_count) := by
    intro step_count
    simp only [trained_weights, Function.iterate_succ_apply']
    rfl
  have next_error : ∀ step_count,
      error (step_count + 1)
        = error step_count
          - learning_rate • predict (adjoint predict (error step_count)) := by
    intro step_count
    have one_step :=
      gradient_step_changes_residual_by_the_kernel predict labels learning_rate
        (trained_weights step_count)
    simp only [error, trained_weights, Function.iterate_succ_apply'] at one_step ⊢
    exact one_step
  -- The share of the squared error that stays after one step.
  set share_taken :=
    learning_rate * (2 - learning_rate * ‖predict‖ ^ 2) * floor with share_def
  set ratio := max (1 - share_taken) 0 with ratio_def
  have share_pos : 0 < share_taken :=
    mul_pos (mul_pos learning_rate_pos (by linarith)) floor_pos
  have ratio_lt_one : ratio < 1 :=
    max_lt (by linarith) one_pos
  have ratio_nonneg : 0 ≤ ratio := le_max_right _ _
  have error_is_small : ∀ step_count,
      ‖error step_count‖ ^ 2 ≤ ratio ^ step_count * ‖error 0‖ ^ 2 := by
    intro step_count
    induction step_count with
    | zero => simp
    | succ previous earlier =>
      have shrunk :=
        below_the_edge_a_step_shrinks_the_squared_error_by_a_fixed_share predict
          learning_rate_pos.le below_the_edge kernel_above_floor (error previous)
      rw [next_error previous]
      calc ‖error previous
              - learning_rate • predict (adjoint predict (error previous))‖ ^ 2
          ≤ (1 - share_taken) * ‖error previous‖ ^ 2 := shrunk
        _ ≤ ratio * ‖error previous‖ ^ 2 :=
            mul_le_mul_of_nonneg_right (le_max_left _ _) (sq_nonneg _)
        _ ≤ ratio * (ratio ^ previous * ‖error 0‖ ^ 2) :=
            mul_le_mul_of_nonneg_left earlier ratio_nonneg
        _ = ratio ^ (previous + 1) * ‖error 0‖ ^ 2 := by ring
  -- The weights stay in `start + range of A†`, seen from the fit.
  have gap_is_pulled_back : ∀ step_count,
      ∃ coefficient, fit - trained_weights step_count
        = adjoint predict coefficient := by
    intro step_count
    induction step_count with
    | zero =>
      exact ⟨kernel_inverse (GET_RESIDUAL linear_predict labels weights), by
        simp [fit, trained_weights]⟩
    | succ previous earlier =>
      obtain ⟨coefficient, gap_is⟩ := earlier
      refine ⟨coefficient - learning_rate • error previous, ?_⟩
      rw [next_weights previous, ← sub_sub, gap_is, map_sub, map_smul]
  have prediction_of_the_fit : predict fit = labels := by
    simp only [fit, map_add, kernel_inverse_works, GET_RESIDUAL, linear_predict,
      ContinuousLinearMap.coe_coe]
    abel
  have gap_is_small : ∀ step_count,
      ‖fit - trained_weights step_count‖ ^ 2 ≤ ‖error step_count‖ ^ 2 / floor := by
    intro step_count
    obtain ⟨coefficient, gap_is⟩ := gap_is_pulled_back step_count
    have error_is : predict (fit - trained_weights step_count) = error step_count := by
      rw [map_sub, prediction_of_the_fit]
      rfl
    set gap := fit - trained_weights step_count with gap_def
    have the_squared_gap : ‖gap‖ ^ 2 = inner ℝ coefficient (error step_count) := by
      rw [← error_is, ← adjoint_inner_left, ← gap_is, real_inner_self_eq_norm_sq]
    have bounded_by_lengths :
        ‖gap‖ ^ 2 ≤ ‖coefficient‖ * ‖error step_count‖ :=
      the_squared_gap ▸ real_inner_le_norm _ _
    have floor_at_coefficient := kernel_above_floor coefficient
    rw [← gap_is] at floor_at_coefficient
    rw [le_div_iff₀ floor_pos]
    rcases eq_or_lt_of_le (sq_nonneg ‖gap‖) with gap_is_zero | gap_pos
    · rw [← gap_is_zero, zero_mul]
      exact sq_nonneg _
    · refine le_of_mul_le_mul_right ?_ gap_pos
      calc ‖gap‖ ^ 2 * floor * ‖gap‖ ^ 2
          = floor * (‖gap‖ ^ 2) ^ 2 := by ring
        _ ≤ floor * (‖coefficient‖ * ‖error step_count‖) ^ 2 := by
            gcongr
        _ = floor * ‖coefficient‖ ^ 2 * ‖error step_count‖ ^ 2 := by ring
        _ ≤ ‖gap‖ ^ 2 * ‖error step_count‖ ^ 2 :=
            mul_le_mul_of_nonneg_right floor_at_coefficient (sq_nonneg _)
        _ = ‖error step_count‖ ^ 2 * ‖gap‖ ^ 2 := mul_comm _ _
  have bound_goes_to_zero :
      Tendsto (fun step_count : ℕ => ratio ^ step_count * ‖error 0‖ ^ 2 / floor)
        atTop (𝓝 0) := by
    have geometric := tendsto_pow_atTop_nhds_zero_of_lt_one ratio_nonneg ratio_lt_one
    simpa using (geometric.mul_const (‖error 0‖ ^ 2)).div_const floor
  have squared_gap_goes_to_zero :
      Tendsto (fun step_count => ‖fit - trained_weights step_count‖ ^ 2)
        atTop (𝓝 0) :=
    squeeze_zero (fun _ => sq_nonneg _)
      (fun step_count => (gap_is_small step_count).trans
        (div_le_div_of_nonneg_right (error_is_small step_count) floor_pos.le))
      bound_goes_to_zero
  have gap_goes_to_zero :
      Tendsto (fun step_count => ‖fit - trained_weights step_count‖) atTop (𝓝 0) := by
    have roots := squared_gap_goes_to_zero.sqrt
    simpa [Real.sqrt_sq (norm_nonneg _)] using roots
  rw [tendsto_iff_norm_sub_tendsto_zero]
  simpa [norm_sub_rev] using gap_goes_to_zero

/-- **At most half the edge, a step shrinks every error by
`1 - rate * floor`.** -/
theorem at_most_half_the_edge_a_step_shrinks_the_error_by_the_rate_times_the_floor
    (predict : Weights →L[ℝ] Outputs)
    {floor learning_rate : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (at_most_half_the_edge : learning_rate * ‖predict‖ ^ 2 ≤ 1)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (error : Outputs) :
    ‖error - learning_rate • predict (adjoint predict error)‖
      ≤ (1 - learning_rate * floor) * ‖error‖ := by
  set step := fun vector : Outputs =>
    vector - learning_rate • predict (adjoint predict vector) with step_def
  have the_form : ∀ first second : Outputs,
      inner ℝ (step first) second
        = inner ℝ first second
          - learning_rate * inner ℝ (adjoint predict first) (adjoint predict second) := by
    intro first second
    simp only [step, inner_sub_left, real_inner_smul_left]
    rw [← adjoint_inner_right predict]
  have the_form_is_nonneg : ∀ vector : Outputs, 0 ≤ inner ℝ (step vector) vector := by
    intro vector
    have pulled_is_short :
        ‖adjoint predict vector‖ ^ 2 ≤ ‖predict‖ ^ 2 * ‖vector‖ ^ 2 := by
      rw [← mul_pow]
      refine pow_le_pow_left₀ (norm_nonneg _) ?_ 2
      have bound := (adjoint predict).le_opNorm vector
      rwa [LinearIsometryEquiv.norm_map] at bound
    rw [the_form, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq]
    nlinarith [mul_le_mul_of_nonneg_left pulled_is_short learning_rate_nonneg,
      mul_le_mul_of_nonneg_right at_most_half_the_edge (sq_nonneg ‖vector‖)]
  change ‖step error‖ ≤ (1 - learning_rate * floor) * ‖error‖
  rcases eq_or_ne error 0 with error_is_zero | error_ne_zero
  · simp [step, error_is_zero]
  have error_pos : 0 < ‖error‖ := norm_pos_iff.mpr error_ne_zero
  have floor_is_under_the_norm : floor ≤ ‖predict‖ ^ 2 := by
    have pulled_is_short :
        ‖adjoint predict error‖ ^ 2 ≤ ‖predict‖ ^ 2 * ‖error‖ ^ 2 := by
      rw [← mul_pow]
      refine pow_le_pow_left₀ (norm_nonneg _) ?_ 2
      have bound := (adjoint predict).le_opNorm error
      rwa [LinearIsometryEquiv.norm_map] at bound
    exact le_of_mul_le_mul_right ((kernel_above_floor error).trans pulled_is_short)
      (pow_pos error_pos 2)
  have factor_nonneg : 0 ≤ 1 - learning_rate * floor := by
    have := mul_le_mul_of_nonneg_left floor_is_under_the_norm learning_rate_nonneg
    linarith
  set factor := 1 - learning_rate * floor with factor_def
  have the_form_is_small : ∀ vector : Outputs,
      inner ℝ (step vector) vector ≤ factor * ‖vector‖ ^ 2 := by
    intro vector
    rw [the_form, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, factor_def]
    nlinarith [mul_le_mul_of_nonneg_left (kernel_above_floor vector) learning_rate_nonneg]
  -- Cauchy-Schwarz for the form `⟪step v, w⟫`, which is symmetric and not negative.
  set other := step error with other_def
  have step_is_linear : ∀ size : ℝ,
      step (error + size • other) = step error + size • step other := by
    intro size
    simp only [step, map_add, map_smul]
    module
  have quadratic : ∀ size : ℝ,
      0 ≤ inner ℝ (step other) other * (size * size)
        + (2 * ‖other‖ ^ 2) * size + inner ℝ (step error) error := by
    intro size
    have at_the_point := the_form_is_nonneg (error + size • other)
    have symmetric : inner ℝ (step other) error = ‖other‖ ^ 2 := by
      rw [the_form, real_inner_comm error other,
        real_inner_comm (adjoint predict error) (adjoint predict other),
        ← the_form, ← other_def, real_inner_self_eq_norm_sq]
    rw [step_is_linear, inner_add_left, inner_add_right, inner_add_right,
      real_inner_smul_left, real_inner_smul_right, real_inner_smul_left,
      real_inner_smul_right, symmetric, ← other_def,
      real_inner_self_eq_norm_sq] at at_the_point
    rw [← other_def]
    linarith
  have discriminant := discrim_le_zero quadratic
  unfold discrim at discriminant
  have product_bound :
      inner ℝ (step other) other * inner ℝ (step error) error
        ≤ (factor * ‖other‖ ^ 2) * (factor * ‖error‖ ^ 2) :=
    mul_le_mul (the_form_is_small other) (the_form_is_small error)
      (the_form_is_nonneg error) (mul_nonneg factor_nonneg (sq_nonneg _))
  rcases eq_or_lt_of_le (norm_nonneg other) with other_is_zero | other_pos
  · rw [← other_is_zero]
    exact mul_nonneg factor_nonneg (norm_nonneg _)
  · refine le_of_pow_le_pow_left₀ two_ne_zero
      (mul_nonneg factor_nonneg (norm_nonneg _)) ?_
    have squared_times : ‖other‖ ^ 2 * ‖other‖ ^ 2
        ≤ (factor * ‖error‖) ^ 2 * ‖other‖ ^ 2 := by
      nlinarith [discriminant, product_bound]
    exact le_of_mul_le_mul_right squared_times (pow_pos other_pos 2)

/-- **Nearly the same kernel, nearly the same answer at every step.** Two models
with the same errors and the same test answer at the start, kernels that differ
by at most `gap`, floors `floor` and `other_floor`, and a rate at most half of
each edge: after any number of steps their test answers differ by at most the
two terms that bound the difference of the fitted curves. -/
theorem nearly_same_kernel_gives_nearly_same_answer_at_every_step
    (predict : Weights →L[ℝ] Outputs)
    (other_predict : OtherWeights →L[ℝ] Outputs)
    (labels : Outputs)
    {floor other_floor gap learning_rate : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (learning_rate_pos : 0 < learning_rate)
    (at_most_half_the_edge : learning_rate * ‖predict‖ ^ 2 ≤ 1)
    (other_at_most_half_the_edge : learning_rate * ‖other_predict‖ ^ 2 ≤ 1)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (other_kernel_above_floor : ∀ vector,
      other_floor * ‖vector‖ ^ 2 ≤ ‖adjoint other_predict vector‖ ^ 2)
    (kernels_are_near : ∀ vector,
      ‖predict (adjoint predict vector)
          - other_predict (adjoint other_predict vector)‖ ≤ gap * ‖vector‖)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    (features : Weights)
    (other_features : OtherWeights)
    (same_start_answer :
      inner ℝ features weights = inner ℝ other_features other_weights)
    (step_count : ℕ) :
    let residual :=
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
    let test_row := predict features
    let other_test_row := other_predict other_features
    let answer := inner ℝ features
      ((TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights)
    let other_answer := inner ℝ other_features
      ((TAKE_GRADIENT_STEP other_predict labels learning_rate)^[step_count]
        other_weights)
    |answer - other_answer|
      ≤ ‖test_row - other_test_row‖ * ‖residual‖ / floor
        + ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
  intro residual test_row other_test_row answer other_answer
  set error := fun count : ℕ =>
    GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
      ((TAKE_GRADIENT_STEP predict labels learning_rate)^[count] weights)
    with error_def
  set other_error := fun count : ℕ =>
    GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
      ((TAKE_GRADIENT_STEP other_predict labels learning_rate)^[count] other_weights)
    with other_error_def
  have next_error : ∀ count, error (count + 1)
      = error count - learning_rate • predict (adjoint predict (error count)) := by
    intro count
    simp only [error, Function.iterate_succ_apply']
    exact gradient_step_changes_residual_by_the_kernel predict labels learning_rate _
  have other_next_error : ∀ count, other_error (count + 1)
      = other_error count
        - learning_rate • other_predict (adjoint other_predict (other_error count)) := by
    intro count
    simp only [other_error, Function.iterate_succ_apply']
    exact gradient_step_changes_residual_by_the_kernel other_predict labels learning_rate _
  -- The two answers, as sums over the steps.
  have answers : ∀ count,
      inner ℝ features ((TAKE_GRADIENT_STEP predict labels learning_rate)^[count] weights)
        = inner ℝ features weights
          + learning_rate * ∑ step ∈ Finset.range count, inner ℝ test_row (error step) := by
    intro count
    induction count with
    | zero => simp
    | succ previous earlier =>
      rw [Function.iterate_succ_apply', gradient_step_moves_a_prediction_through_the_kernel,
        earlier, Finset.sum_range_succ]
      simp only [error, test_row]
      ring
  have other_answers : ∀ count,
      inner ℝ other_features
          ((TAKE_GRADIENT_STEP other_predict labels learning_rate)^[count] other_weights)
        = inner ℝ other_features other_weights
          + learning_rate
            * ∑ step ∈ Finset.range count, inner ℝ other_test_row (other_error step) := by
    intro count
    induction count with
    | zero => simp
    | succ previous earlier =>
      rw [Function.iterate_succ_apply', gradient_step_moves_a_prediction_through_the_kernel,
        earlier, Finset.sum_range_succ]
      simp only [other_error, other_test_row]
      ring
  set factor := 1 - learning_rate * floor with factor_def
  set other_factor := 1 - learning_rate * other_floor with other_factor_def
  -- Both sums of errors are at most the sums for ever.
  have shrink := fun vector => at_most_half_the_edge_a_step_shrinks_the_error_by_the_rate_times_the_floor
    predict learning_rate_pos.le at_most_half_the_edge kernel_above_floor vector
  have other_shrink := fun vector => at_most_half_the_edge_a_step_shrinks_the_error_by_the_rate_times_the_floor
    other_predict learning_rate_pos.le other_at_most_half_the_edge other_kernel_above_floor vector
  have rate_floor_pos : 0 < learning_rate * floor := mul_pos learning_rate_pos floor_pos
  have other_rate_floor_pos : 0 < learning_rate * other_floor :=
    mul_pos learning_rate_pos other_floor_pos
  rcases eq_or_ne residual 0 with no_error | some_error
  · have errors_vanish : ∀ count, error count = 0 := by
      intro count
      induction count with
      | zero => simpa [error] using no_error
      | succ previous earlier => rw [next_error, earlier]; simp
    have other_errors_vanish : ∀ count, other_error count = 0 := by
      intro count
      induction count with
      | zero =>
        have : other_error 0 = residual := by
          simpa [other_error, residual] using same_start_residual.symm
        rw [this, no_error]
      | succ previous earlier => rw [other_next_error, earlier]; simp
    have : answer - other_answer = 0 := by
      simp only [answer, other_answer, answers, other_answers, errors_vanish,
        other_errors_vanish, inner_zero_right, Finset.sum_const_zero, mul_zero,
        add_zero, same_start_answer, sub_self]
    rw [this, abs_zero, no_error]
    simp
  have residual_pos : 0 < ‖residual‖ := norm_pos_iff.mpr some_error
  have factor_nonneg : 0 ≤ factor := by
    have shrunk := (norm_nonneg _).trans (shrink residual)
    exact nonneg_of_mul_nonneg_left shrunk residual_pos
  have other_factor_nonneg : 0 ≤ other_factor := by
    have shrunk := (norm_nonneg _).trans (other_shrink residual)
    exact nonneg_of_mul_nonneg_left shrunk residual_pos
  have error_is_small : ∀ count, ‖error count‖ ≤ factor ^ count * ‖residual‖ := by
    intro count
    induction count with
    | zero => simp [error, residual]
    | succ previous earlier =>
      rw [next_error, pow_succ']
      refine (shrink _).trans ?_
      rw [mul_assoc]
      exact mul_le_mul_of_nonneg_left earlier factor_nonneg
  have error_sum : ∀ count,
      (∑ step ∈ Finset.range count, ‖error step‖)
        ≤ ‖residual‖ / (learning_rate * floor) := by
    intro count
    have geometric : (∑ step ∈ Finset.range count, factor ^ step)
        * (learning_rate * floor) = 1 - factor ^ count := by
      have := geom_sum_mul_neg factor count
      rwa [show 1 - factor = learning_rate * floor by rw [factor_def]; ring] at this
    rw [le_div_iff₀ rate_floor_pos]
    calc (∑ step ∈ Finset.range count, ‖error step‖) * (learning_rate * floor)
        ≤ (∑ step ∈ Finset.range count, factor ^ step * ‖residual‖)
            * (learning_rate * floor) :=
          mul_le_mul_of_nonneg_right
            (Finset.sum_le_sum fun step _ => error_is_small step) rate_floor_pos.le
      _ = ‖residual‖ * (1 - factor ^ count) := by
          rw [← Finset.sum_mul, ← geometric]
          ring
      _ ≤ ‖residual‖ * 1 :=
          mul_le_mul_of_nonneg_left
            (by have := pow_nonneg factor_nonneg count; linarith) (norm_nonneg _)
      _ = ‖residual‖ := mul_one _
  -- The difference of the errors.
  set apart := fun count => error count - other_error count with apart_def
  have apart_next : ∀ count,
      ‖apart (count + 1)‖
        ≤ other_factor * ‖apart count‖ + learning_rate * gap * ‖error count‖ := by
    intro count
    have split : apart (count + 1)
        = (apart count
            - learning_rate • other_predict (adjoint other_predict (apart count)))
          - learning_rate • (predict (adjoint predict (error count))
              - other_predict (adjoint other_predict (error count))) := by
      simp only [apart]
      rw [next_error, other_next_error, map_sub, map_sub]
      module
    rw [split]
    refine (norm_sub_le _ _).trans (add_le_add (other_shrink _) ?_)
    rw [norm_smul, Real.norm_of_nonneg learning_rate_pos.le, mul_assoc]
    exact mul_le_mul_of_nonneg_left (kernels_are_near _) learning_rate_pos.le
  have apart_at_start : apart 0 = 0 := by
    have : error 0 = other_error 0 := by
      simpa [error, other_error] using same_start_residual
    simp [apart, this]
  have apart_sum : ∀ count,
      (∑ step ∈ Finset.range count, ‖apart step‖)
        ≤ gap * ‖residual‖ / (learning_rate * floor * other_floor) := by
    intro count
    have shifted :
        (∑ step ∈ Finset.range (count + 1), ‖apart step‖)
          ≤ other_factor * (∑ step ∈ Finset.range count, ‖apart step‖)
            + learning_rate * gap * ∑ step ∈ Finset.range count, ‖error step‖ := by
      rw [Finset.sum_range_succ', apart_at_start, norm_zero, add_zero,
        Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
      exact Finset.sum_le_sum fun step _ => apart_next step
    have longer :
        (∑ step ∈ Finset.range count, ‖apart step‖)
          ≤ ∑ step ∈ Finset.range (count + 1), ‖apart step‖ := by
      rw [Finset.sum_range_succ]
      linarith [norm_nonneg (apart count)]
    have pushed := mul_le_mul_of_nonneg_left (error_sum count)
      (mul_nonneg learning_rate_pos.le gap_nonneg)
    have simplified :
        learning_rate * gap * (‖residual‖ / (learning_rate * floor))
          = gap * ‖residual‖ / floor := by
      field_simp
    rw [simplified] at pushed
    have solved :
        (∑ step ∈ Finset.range count, ‖apart step‖) * (learning_rate * other_floor)
          ≤ gap * ‖residual‖ / floor := by
      rw [show (∑ step ∈ Finset.range count, ‖apart step‖) * (learning_rate * other_floor)
          = (∑ step ∈ Finset.range count, ‖apart step‖)
            - other_factor * (∑ step ∈ Finset.range count, ‖apart step‖) by
        rw [other_factor_def]; ring]
      linarith
    rw [show gap * ‖residual‖ / (learning_rate * floor * other_floor)
        = gap * ‖residual‖ / floor / (learning_rate * other_floor) by
      field_simp, le_div_iff₀ other_rate_floor_pos]
    exact solved
  -- Put the two halves together.
  have difference :
      answer - other_answer
        = learning_rate * ∑ step ∈ Finset.range step_count,
            (inner ℝ (test_row - other_test_row) (error step)
              + inner ℝ other_test_row (apart step)) := by
    simp only [answer, other_answer]
    rw [answers, other_answers, same_start_answer, add_sub_add_left_eq_sub, ← mul_sub,
      ← Finset.sum_sub_distrib]
    congr 1
    refine Finset.sum_congr rfl fun step _ => ?_
    simp only [apart, inner_sub_left, inner_sub_right]
    ring
  have size :
      |∑ step ∈ Finset.range step_count,
          (inner ℝ (test_row - other_test_row) (error step)
            + inner ℝ other_test_row (apart step))|
        ≤ ‖test_row - other_test_row‖ * (∑ step ∈ Finset.range step_count, ‖error step‖)
          + ‖other_test_row‖ * ∑ step ∈ Finset.range step_count, ‖apart step‖ := by
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun step _ => (abs_add_le _ _).trans
      (add_le_add (abs_real_inner_le_norm _ _) (abs_real_inner_le_norm _ _))
  rw [difference, abs_mul, abs_of_pos learning_rate_pos]
  refine (mul_le_mul_of_nonneg_left (size.trans (add_le_add
    (mul_le_mul_of_nonneg_left (error_sum step_count) (norm_nonneg _))
    (mul_le_mul_of_nonneg_left (apart_sum step_count) (norm_nonneg _))))
    learning_rate_pos.le).trans (le_of_eq ?_)
  field_simp

end SquigglyLine
