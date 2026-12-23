/-
# Weight decay: where descent goes, spare features, and the kept share

**Descent with decay tends to the ridge fit.** The ridge fit `r` is the point
where the two pulls balance: `predict† (labels - predict r) = decay (r - start)`.
Write the error as `weights - r`. One step of gradient descent with decay sends it
to `error - learning_rate (predict† predict error + decay error)`. Along an
eigenvector of `predict† predict` with eigenvalue `μ` the error is multiplied by
`1 - learning_rate (μ + decay)`. With `decay > 0` and
`learning_rate (‖predict‖² + decay) < 2` every such factor has size below one, so
every part of the error dies, from any start. This also holds along directions of
strength zero.

**Tight spare features answer as ridge does.** Add spare features with
`spare spare† = decay × identity`: they stretch every direction of the outputs by
`decay`. Let `r` solve `predict† (labels - predict r) = decay r` and set
`α = (labels - predict r) / decay`. Then `r = predict† α`, and `(r, spare† α)`
fits the labels. Any other fit differs from it by a move `(a, b)` with
`predict a + spare b = 0`, which is at right angles to `(predict† α, spare† α)`.
So by Pythagoras `(r, spare† α)` is the one shortest fit. At a new input, whose
spare features are zero, it answers with `r`, which is the ridge answer.

**The kept share.** Along a direction of strength `s`, weight decay keeps the
share `s / (s + decay)` of the pattern. With `ratio = s / decay` this is
`ratio / (1 + ratio)`, which is between half of `min ratio 1` and `min ratio 1`.

Definitions: `GET_KEPT_SHARE`.
-/
import «connection-to-double-descent».«double-descent-as-the-travel-peak».WeightDecay
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».Moves

namespace SquigglyLine

namespace DecayAndSpare

open ContinuousLinearMap Filter
open scoped Topology
open SquigglyLine.WeightMoves

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- **Descent with decay tends to the ridge fit**, from any weights. -/
theorem descent_with_decay_tends_to_the_ridge_fit_along_every_direction
    [FiniteDimensional ℝ Weights]
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (learning_rate decay : ℝ) (learning_rate_is_positive : 0 < learning_rate)
    (decay_is_positive : 0 < decay)
    (step_is_under_the_edge : learning_rate * (‖predict‖ ^ 2 + decay) < 2)
    (start_weights ridge_fit any_weights : Weights)
    (pulls_balance : (adjoint predict) (labels - predict ridge_fit)
      = decay • (ridge_fit - start_weights)) :
    Tendsto (fun step_count =>
        (TAKE_DECAY_STEP predict labels learning_rate decay start_weights)^[step_count]
          any_weights)
      atTop (𝓝 ridge_fit) := by
  obtain ⟨direction, strength, directions⟩ :=
    a_linear_model_has_orthonormal_directions_of_strength_at_most_its_squared_size
      predict
  set run := fun t =>
    (TAKE_DECAY_STEP predict labels learning_rate decay start_weights)^[t]
      any_weights with run_def
  set error := fun t => run t - ridge_fit with error_def
  have each_step : ∀ t, error (t + 1)
      = error t - learning_rate
          • ((adjoint predict) (predict (error t)) + decay • error t) := by
    intro t
    have next : run (t + 1)
        = TAKE_DECAY_STEP predict labels learning_rate decay start_weights (run t) := by
      exact Function.iterate_succ_apply' _ t any_weights
    have data_pull : (adjoint predict) (labels - predict (run t))
        = decay • (ridge_fit - start_weights)
          - (adjoint predict) (predict (error t)) := by
      have residual : labels - predict (run t)
          = (labels - predict ridge_fit) - predict (error t) := by
        simp only [error_def, map_sub]; abel
      rw [residual, map_sub, pulls_balance]
    simp only [error_def] at data_pull ⊢
    rw [next, TAKE_DECAY_STEP, TAKE_GRADIENT_STEP, GET_RESIDUAL]
    show run t + learning_rate • (adjoint predict) (labels - predict (run t))
      - (learning_rate * decay) • (run t - start_weights) - ridge_fit = _
    rw [data_pull]
    module
  have each_part_dies : ∀ i,
      Tendsto (fun t => inner ℝ (direction i) (error t)) atTop (𝓝 0) := by
    intro i
    obtain ⟨eigen, strength_nonneg, strength_le⟩ := directions i
    rw [funext fun t => the_part_of_the_error_along_a_direction_shrinks_by_its_own_factor
      predict learning_rate decay (strength i) eigen error each_step t]
    have factor_small : |1 - learning_rate * (strength i + decay)| < 1 := by
      have positive : 0 < learning_rate * (strength i + decay) :=
        mul_pos learning_rate_is_positive (by linarith)
      have below : learning_rate * (strength i + decay)
          ≤ learning_rate * (‖predict‖ ^ 2 + decay) :=
        mul_le_mul_of_nonneg_left (by linarith) learning_rate_is_positive.le
      rw [abs_lt]; constructor <;> linarith
    simpa using (tendsto_pow_atTop_nhds_zero_of_abs_lt_one factor_small).mul_const
      (inner ℝ (direction i) (error 0))
  have error_dies : Tendsto error atTop (𝓝 0) := by
    have as_parts : error = fun t =>
        ∑ i, inner ℝ (direction i) (error t) • direction i := by
      funext t; exact (direction.sum_repr' (error t)).symm
    rw [as_parts]
    simpa using tendsto_finsetSum Finset.univ
      fun i _ => (each_part_dies i).smul_const (direction i)
  have back := error_dies.add_const ridge_fit
  simpa only [error_def, sub_add_cancel, zero_add] using back

variable {SpareWeights : Type*} [NormedAddCommGroup SpareWeights]
  [InnerProductSpace ℝ SpareWeights] [CompleteSpace SpareWeights]

/-- **Tight spare features of strength `decay` answer as ridge does, for any
labels.** With spare features that stretch every output direction by `decay`, the
shortest fit of the two models together keeps exactly the ridge weights on the
first. -/
theorem tight_spare_features_of_strength_decay_answer_as_ridge_does_for_any_labels
    (predict : Weights →L[ℝ] Outputs) (spare : SpareWeights →L[ℝ] Outputs)
    (decay : ℝ) (decay_is_positive : 0 < decay)
    (spare_is_tight : ∀ pattern, spare ((adjoint spare) pattern) = decay • pattern)
    (labels : Outputs) (ridge_weights : Weights)
    (pulls_balance : (adjoint predict) (labels - predict ridge_weights)
      = decay • ridge_weights) :
    let alpha := decay⁻¹ • (labels - predict ridge_weights)
    let spare_weights := (adjoint spare) alpha
    predict ridge_weights + spare spare_weights = labels
      ∧ ∀ (weights : Weights) (other_spare : SpareWeights),
          predict weights + spare other_spare = labels →
            ‖weights‖ ^ 2 + ‖other_spare‖ ^ 2
              = ‖ridge_weights‖ ^ 2 + ‖spare_weights‖ ^ 2
                + (‖weights - ridge_weights‖ ^ 2
                  + ‖other_spare - spare_weights‖ ^ 2) := by
  unfold_named_pieces
  set alpha := decay⁻¹ • (labels - predict ridge_weights) with alpha_def
  have ridge_is_transposed : ridge_weights = (adjoint predict) alpha := by
    rw [alpha_def, map_smul, pulls_balance, inv_smul_smul₀ decay_is_positive.ne']
  have it_fits : predict ridge_weights + spare ((adjoint spare) alpha) = labels := by
    rw [spare_is_tight, alpha_def, smul_inv_smul₀ decay_is_positive.ne']
    abel
  refine ⟨it_fits, fun weights other_spare other_fits => ?_⟩
  set a := weights - ridge_weights with a_def
  set b := other_spare - (adjoint spare) alpha with b_def
  have move_answers_nothing : predict a + spare b = 0 := by
    have same : predict weights + spare other_spare
        = predict ridge_weights + spare ((adjoint spare) alpha) := by
      rw [other_fits, it_fits]
    rw [a_def, b_def, map_sub, map_sub]
    rw [← sub_eq_zero] at same
    rw [← same]
    abel
  have right_angle : inner ℝ ridge_weights a + inner ℝ ((adjoint spare) alpha) b = 0 := by
    rw [ridge_is_transposed, adjoint_inner_left, adjoint_inner_left, ← inner_add_right,
      move_answers_nothing, inner_zero_right]
  have weights_split : weights = ridge_weights + a := by rw [a_def]; abel
  have spare_split : other_spare = (adjoint spare) alpha + b := by rw [b_def]; abel
  rw [weights_split, spare_split, norm_add_sq_real, norm_add_sq_real]
  linarith

/-- The share of a pattern of strength `strength` that weight decay `decay`
keeps. -/
noncomputable def GET_KEPT_SHARE (strength decay : ℝ) : ℝ :=
  strength / (strength + decay)

/-- **The kept share against `strength / decay`, on both sides**: it is
`ratio / (1 + ratio)`, between half of `min ratio 1` and `min ratio 1`. -/
theorem the_kept_share_is_between_half_of_and_all_of_the_smaller_of_ratio_and_one
    (strength decay : ℝ) (strength_is_not_negative : 0 ≤ strength)
    (decay_is_positive : 0 < decay) :
    let ratio := strength / decay
    let kept := GET_KEPT_SHARE strength decay
    kept = ratio / (1 + ratio)
      ∧ min ratio 1 / 2 ≤ kept
      ∧ kept ≤ min ratio 1 := by
  unfold_named_pieces
  set ratio := strength / decay with ratio_def
  have ratio_nonneg : 0 ≤ ratio := div_nonneg strength_is_not_negative decay_is_positive.le
  have total_pos : 0 < 1 + ratio := by linarith
  have as_ratio : GET_KEPT_SHARE strength decay = ratio / (1 + ratio) := by
    have : 0 < strength + decay := by linarith
    rw [GET_KEPT_SHARE, ratio_def]
    field_simp
    ring
  refine ⟨as_ratio, ?_, ?_⟩
  · rw [as_ratio, le_div_iff₀ total_pos]
    rcases le_total ratio 1 with h | h
    · rw [min_eq_left h]; nlinarith
    · rw [min_eq_right h]; linarith
  · rw [as_ratio, div_le_iff₀ total_pos]
    rcases le_total ratio 1 with h | h
    · rw [min_eq_left h]; nlinarith
    · rw [min_eq_right h]; linarith

end DecayAndSpare

end SquigglyLine
