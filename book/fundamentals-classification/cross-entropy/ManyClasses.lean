/-
Cross-entropy on a linear model with many classes, separable data, weight
decay, and squared error on a sigmoid, for the page "Cross-entropy:
classification in the same picture".

In plain English.

* **Many classes.** A linear model gives one score for each pair of an
  example and a class. The total loss is the sum of the cross-entropies of
  the examples. Its slope in the weights is "share minus label" carried back
  through the model, so a gradient step is a `TAKE_ERROR_STEP`, and the two
  statements about the same kernel and the least travel hold with no change.
* **One valley.** The logarithm of a sum of exponentials is convex. Let the
  shares be those at a point on the line. Gibbs' inequality says each end
  loses at least the entropy of those shares, and the point on the line
  loses exactly that. The rest of the loss is linear in the scores.
* **Separable data.** Suppose some weights give the correct class of every
  example the largest score. The loss of one example is the logarithm of one
  plus the exponentials of the other leads, and every lead of a wrong class
  is below zero. Scaling the weights up makes each exponential fall towards
  zero. So the total loss falls towards zero, and it is never zero because
  an exponential is never zero.
* **Weight decay.** The loss is never negative and the penalty grows without
  limit, so a minimiser exists. The loss is convex and the penalty is
  strictly convex, so there is only one. Its penalty is at most the loss at
  zero weights, which is `example_count × log class_count`.
* **Squared error on a sigmoid.** The slope is
  `(sigmoid - label) × sigmoid × (1 - sigmoid)`. The last two factors are at
  most `exp(-|score|)`.

Theorems:
* `total_cross_entropy_slope_is_share_minus_label_carried_back`
* `total_cross_entropy_of_many_classes_is_convex_in_the_weights`
* `on_separated_data_the_loss_is_above_zero_at_every_setting_of_the_weights`
* `on_separated_data_scaling_the_separating_weights_up_lowers_the_loss`
* `on_separated_data_scaling_the_separating_weights_up_takes_the_loss_to_zero`
* `on_separated_data_the_least_loss_is_zero_and_is_not_attained`
* `weight_decay_gives_exactly_one_minimiser_of_bounded_length`
* `squared_error_on_a_sigmoid_has_a_slope_of_at_most_the_exponential_of_minus_the_size_of_the_score`
* `squared_error_slope_vanishes_for_a_confident_wrong_answer_and_log_loss_slope_does_not`
-/
import «fundamentals-classification».«cross-entropy».SoftLabels
import «reading-the-proofs».«reading-a-proof».Style
import Mathlib.Analysis.Convex.Continuous

namespace SquigglyLine

open Real Filter Topology
open ContinuousLinearMap
open scoped InnerProductSpace

/-! ### The logarithm of a sum of exponentials -/

section LogSumExp

variable {Classes : Type*} [Fintype Classes] [Nonempty Classes]

/-- The logarithm of a sum of exponentials is convex: at a share `fraction` of
the way it is at most the blend of the two ends. -/
theorem log_of_sum_of_exponentials_is_at_most_the_blend
    (start_scores end_scores : Classes → ℝ)
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let between_scores : Classes → ℝ :=
      fun i => (1 - fraction) * start_scores i + fraction * end_scores i
    let between_log := log (∑ j, exp (between_scores j))
    let blend := (1 - fraction) * log (∑ j, exp (start_scores j))
      + fraction * log (∑ j, exp (end_scores j))
    between_log ≤ blend := by
  intro between_scores between_log blend
  set shares : Classes → ℝ := APPLY_SOFTMAX between_scores with shares_def
  have shares_pos : ∀ i, 0 < shares i := fun i =>
    softmax_share_is_greater_than_zero between_scores i
  have shares_sum : ∑ i, shares i = 1 := softmax_shares_add_to_one between_scores
  have at_between := cross_entropy_equals_the_entropy_where_the_shares_are_the_labels
    (labels := shares) (scores := between_scores) shares_sum (fun i => rfl)
  have at_start := cross_entropy_is_at_least_the_entropy_of_the_labels
    (labels := shares) shares_pos shares_sum start_scores
  have at_end := cross_entropy_is_at_least_the_entropy_of_the_labels
    (labels := shares) shares_pos shares_sum end_scores
  simp only [GET_CROSS_ENTROPY] at at_between at_start at_end
  have split_sum : ∑ i, shares i * between_scores i
      = (1 - fraction) * ∑ i, shares i * start_scores i
        + fraction * ∑ i, shares i * end_scores i := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by simp only [between_scores]; ring
  have start_scaled := mul_le_mul_of_nonneg_left at_start (sub_nonneg.mpr fraction_le_one)
  have end_scaled := mul_le_mul_of_nonneg_left at_end fraction_nonneg
  show log (∑ j, exp (between_scores j))
    ≤ (1 - fraction) * log (∑ j, exp (start_scores j))
      + fraction * log (∑ j, exp (end_scores j))
  nlinarith [at_between, start_scaled, end_scaled, split_sum]

/-- Cross-entropy is never negative when the labels are shares. -/
theorem cross_entropy_against_shares_is_at_least_zero
    {labels : Classes → ℝ}
    (labels_nonneg : ∀ i, 0 ≤ labels i)
    (labels_sum_to_one : ∑ i, labels i = 1)
    (scores : Classes → ℝ) :
    let loss := GET_CROSS_ENTROPY labels scores
    0 ≤ loss := by
  intro loss
  have score_below (i : Classes) : scores i ≤ log (∑ j, exp (scores j)) := by
    have single_le : exp (scores i) ≤ ∑ j, exp (scores j) :=
      Finset.single_le_sum (fun j _ => (exp_pos (scores j)).le) (Finset.mem_univ i)
    calc scores i = log (exp (scores i)) := (log_exp _).symm
      _ ≤ log (∑ j, exp (scores j)) := log_le_log (exp_pos _) single_le
  have weighted : ∑ i, labels i * scores i ≤ ∑ i, labels i * log (∑ j, exp (scores j)) :=
    Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (score_below i) (labels_nonneg i)
  rw [← Finset.sum_mul, labels_sum_to_one, one_mul] at weighted
  show 0 ≤ log (∑ j, exp (scores j)) - ∑ i, labels i * scores i
  linarith

end LogSumExp

/-! ### A linear model with many classes -/

/-- One score for each pair of an example and a class. -/
abbrev ClassScores (Examples Classes : Type*) := EuclideanSpace ℝ (Examples × Classes)

/-- For each example, the label of each class. -/
abbrev LabelShares (Examples Classes : Type*) := Examples → Classes → ℝ

section ManyClasses

variable {Examples Classes Weights : Type*} [Fintype Examples] [Fintype Classes]
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]

/-- The total cross-entropy of a linear model over all the examples. -/
noncomputable def GET_TOTAL_CROSS_ENTROPY
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (labels : LabelShares Examples Classes)
    (weights : Weights) : ℝ :=
  ∑ example_index,
    GET_CROSS_ENTROPY (labels example_index) fun class_index =>
      predict weights (example_index, class_index)

/-- "Share minus label" for every example and class. -/
noncomputable def TAKE_CLASS_ERROR
    (labels : LabelShares Examples Classes)
    (scores : ClassScores Examples Classes) : ClassScores Examples Classes :=
  WithLp.toLp 2 fun pair =>
    APPLY_SOFTMAX (fun class_index => scores (pair.1, class_index)) pair.2
      - labels pair.1 pair.2

variable [Nonempty Classes]

/-- **The slope is "share minus label", carried back through the model.** So a
gradient step on the total loss is `TAKE_ERROR_STEP predict
(TAKE_CLASS_ERROR labels)`, and `same_kernel_gives_same_outputs_for_any_loss`
and `training_takes_least_travel_for_any_loss` apply to many classes. -/
theorem total_cross_entropy_slope_is_share_minus_label_carried_back
    [CompleteSpace Weights]
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (labels : LabelShares Examples Classes)
    (weights direction : Weights) :
    let error := TAKE_CLASS_ERROR labels (predict weights)
    let rate := ⟪adjoint predict error, direction⟫_ℝ
    HasDerivAt
      (fun fraction : ℝ =>
        GET_TOTAL_CROSS_ENTROPY predict labels (weights + fraction • direction))
      rate 0 := by
  intro error rate
  have one_example (example_index : Examples) :=
    cross_entropy_slope_is_prediction_minus_label (labels example_index)
      (fun class_index => predict weights (example_index, class_index))
      (fun class_index => predict direction (example_index, class_index))
  have total := HasDerivAt.fun_sum (u := Finset.univ)
    fun example_index _ => one_example example_index
  have same_function :
      (fun fraction : ℝ =>
        GET_TOTAL_CROSS_ENTROPY predict labels (weights + fraction • direction))
      = fun fraction : ℝ => ∑ example_index,
          GET_CROSS_ENTROPY (labels example_index) fun class_index =>
            predict weights (example_index, class_index)
              + fraction * predict direction (example_index, class_index) := by
    funext fraction
    unfold GET_TOTAL_CROSS_ENTROPY
    simp [map_add, map_smul]
  rw [same_function]
  refine total.congr_deriv ?_
  show _ = ⟪adjoint predict error, direction⟫_ℝ
  rw [adjoint_inner_left, PiLp.inner_apply, Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun example_index _ => Finset.sum_congr rfl fun class_index _ => ?_
  simp [error, TAKE_CLASS_ERROR, mul_comm]

/-- **One valley, for many classes.** The total cross-entropy of a linear model
is convex in the weights, whatever the labels. -/
theorem total_cross_entropy_of_many_classes_is_convex_in_the_weights
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (labels : LabelShares Examples Classes) :
    ConvexOn ℝ Set.univ (GET_TOTAL_CROSS_ENTROPY predict labels) := by
  refine ⟨convex_univ, ?_⟩
  intro start_weights _ end_weights _ start_part end_part start_nonneg end_nonneg parts_add
  obtain rfl : start_part = 1 - end_part := by linarith
  have end_le_one : end_part ≤ 1 := by linarith
  simp only [GET_TOTAL_CROSS_ENTROPY, smul_eq_mul]
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum fun example_index _ => ?_
  have blend := log_of_sum_of_exponentials_is_at_most_the_blend
    (fun class_index => predict start_weights (example_index, class_index))
    (fun class_index => predict end_weights (example_index, class_index))
    end_nonneg end_le_one
  have linear_scores (class_index : Classes) :
      predict ((1 - end_part) • start_weights + end_part • end_weights)
          (example_index, class_index)
        = (1 - end_part) * predict start_weights (example_index, class_index)
          + end_part * predict end_weights (example_index, class_index) := by
    simp [map_add, map_smul]
  have linear_sum :
      ∑ i, labels example_index i
          * ((1 - end_part) * predict start_weights (example_index, i)
            + end_part * predict end_weights (example_index, i))
        = (1 - end_part) * (∑ i, labels example_index i * predict start_weights (example_index, i))
          + end_part * (∑ i, labels example_index i * predict end_weights (example_index, i)) := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  simp only [GET_CROSS_ENTROPY, linear_scores]
  rw [linear_sum]
  simp only at blend
  linarith

/-! ### Separable data -/

/-- The weights give the correct class of every example the largest score. -/
def IS_SEPARATED_BY
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (correct_class : Examples → Classes)
    (weights : Weights) : Prop :=
  ∀ example_index class_index, class_index ≠ correct_class example_index →
    predict weights (example_index, class_index)
      < predict weights (example_index, correct_class example_index)

variable [DecidableEq Classes]

/-- The labels "this class, for certain". -/
def MAKE_SURE_LABELS
    (correct_class : Examples → Classes) : LabelShares Examples Classes :=
  fun example_index => Pi.single (correct_class example_index) 1

/-- The loss of one example against a sure label, written in the leads. -/
theorem sure_label_loss_is_the_log_of_the_summed_leads
    (scores : Classes → ℝ)
    (chosen_class : Classes) :
    let loss := GET_CROSS_ENTROPY (Pi.single chosen_class 1) scores
    let summed_leads := ∑ j, exp (scores j - scores chosen_class)
    loss = log summed_leads := by
  intro loss summed_leads
  have total_pos : 0 < ∑ j, exp (scores j) := sum_of_exponentials_is_greater_than_zero scores
  have picked : ∑ i, (Pi.single chosen_class 1 : Classes → ℝ) i * scores i
      = scores chosen_class := by
    simp [Pi.single_apply]
  have leads : ∑ j, exp (scores j - scores chosen_class)
      = (∑ j, exp (scores j)) / exp (scores chosen_class) := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun j _ => exp_sub _ _
  show log (∑ j, exp (scores j)) - ∑ i, (Pi.single chosen_class 1 : Classes → ℝ) i * scores i
    = log (∑ j, exp (scores j - scores chosen_class))
  rw [picked, leads, log_div total_pos.ne' (exp_pos _).ne', log_exp]

/-- **Never zero.** With two or more classes and at least one example, the total
loss against sure labels is above zero at every setting of the weights. -/
theorem on_separated_data_the_loss_is_above_zero_at_every_setting_of_the_weights
    [Nontrivial Classes] [Nonempty Examples]
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (correct_class : Examples → Classes)
    (weights : Weights) :
    let loss :=
      GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class) weights
    0 < loss := by
  intro loss
  exact Finset.sum_pos
    (fun example_index _ => cross_entropy_of_a_sure_label_is_greater_than_zero
      (fun class_index => predict weights (example_index, class_index))
      (correct_class example_index))
    Finset.univ_nonempty

/-- The total loss at scaled weights, written in the leads. -/
theorem loss_at_scaled_weights_is_a_sum_of_logs
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (correct_class : Examples → Classes)
    (weights : Weights)
    (scale : ℝ) :
    let loss := GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class)
      (scale • weights)
    let lead : Examples → Classes → ℝ := fun example_index class_index =>
      predict weights (example_index, class_index)
        - predict weights (example_index, correct_class example_index)
    loss = ∑ example_index,
      log (∑ class_index, exp (scale * lead example_index class_index)) := by
  intro loss lead
  refine Finset.sum_congr rfl fun example_index _ => ?_
  have one := sure_label_loss_is_the_log_of_the_summed_leads
    (fun class_index => predict (scale • weights) (example_index, class_index))
    (correct_class example_index)
  refine one.trans ?_
  congr 1
  refine Finset.sum_congr rfl fun class_index _ => ?_
  simp [lead, map_smul, mul_sub]

/-- **Longer is better.** On separated data the loss falls strictly as the
separating weights are scaled up. -/
theorem on_separated_data_scaling_the_separating_weights_up_lowers_the_loss
    [Nontrivial Classes] [Nonempty Examples]
    {predict : Weights →L[ℝ] ClassScores Examples Classes}
    {correct_class : Examples → Classes}
    {weights : Weights}
    (separated : IS_SEPARATED_BY predict correct_class weights) :
    let loss_at_scale : ℝ → ℝ := fun scale =>
      GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class) (scale • weights)
    StrictAnti loss_at_scale := by
  intro loss_at_scale smaller larger below
  simp only [loss_at_scale, loss_at_scaled_weights_is_a_sum_of_logs]
  refine Finset.sum_lt_sum_of_nonempty Finset.univ_nonempty fun example_index _ => ?_
  refine log_lt_log (sum_of_exponentials_is_greater_than_zero _) ?_
  obtain ⟨other_class, other_ne⟩ := exists_ne (correct_class example_index)
  refine Finset.sum_lt_sum (fun class_index _ => ?_) ⟨other_class, Finset.mem_univ _, ?_⟩
  · rcases eq_or_ne class_index (correct_class example_index) with same | different
    · simp [same]
    · have lead_neg := sub_neg.mpr (separated example_index class_index different)
      exact exp_le_exp.mpr (mul_le_mul_of_nonpos_right below.le lead_neg.le)
  · have lead_neg := sub_neg.mpr (separated example_index other_class other_ne)
    exact exp_lt_exp.mpr (mul_lt_mul_of_neg_right below lead_neg)

/-- **Down to zero.** On separated data the loss at `scale` times the
separating weights tends to zero as the scale grows. -/
theorem on_separated_data_scaling_the_separating_weights_up_takes_the_loss_to_zero
    {predict : Weights →L[ℝ] ClassScores Examples Classes}
    {correct_class : Examples → Classes}
    {weights : Weights}
    (separated : IS_SEPARATED_BY predict correct_class weights) :
    let loss_at_scale : ℝ → ℝ := fun scale =>
      GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class) (scale • weights)
    Tendsto loss_at_scale atTop (𝓝 0) := by
  intro loss_at_scale
  have one_example (example_index : Examples) :
      Tendsto (fun scale : ℝ => log (∑ class_index,
          exp (scale * (predict weights (example_index, class_index)
            - predict weights (example_index, correct_class example_index)))))
        atTop (𝓝 0) := by
    have each (class_index : Classes) :
        Tendsto (fun scale : ℝ =>
            exp (scale * (predict weights (example_index, class_index)
              - predict weights (example_index, correct_class example_index))))
          atTop (𝓝 (if class_index = correct_class example_index then 1 else 0)) := by
      split_ifs with same
      · simp [same]
      · have lead_neg := sub_neg.mpr (separated example_index class_index same)
        exact tendsto_exp_atBot.comp (tendsto_id.atTop_mul_const_of_neg lead_neg)
    have summed := tendsto_finsetSum (Finset.univ : Finset Classes) fun i _ => each i
    rw [Finset.sum_ite_eq' Finset.univ (correct_class example_index) fun _ => (1 : ℝ),
      ite_eq_left (Finset.mem_univ _)] at summed
    have logged := summed.log one_ne_zero
    rwa [log_one] at logged
  have total := tendsto_finsetSum (Finset.univ : Finset Examples) fun e _ => one_example e
  rw [Finset.sum_const_zero] at total
  refine total.congr fun scale => ?_
  exact (loss_at_scaled_weights_is_a_sum_of_logs predict correct_class weights scale).symm

/-- **The least loss is zero and no weights reach it.** -/
theorem on_separated_data_the_least_loss_is_zero_and_is_not_attained
    [Nontrivial Classes] [Nonempty Examples]
    {predict : Weights →L[ℝ] ClassScores Examples Classes}
    {correct_class : Examples → Classes}
    {weights : Weights}
    (separated : IS_SEPARATED_BY predict correct_class weights) :
    let all_losses := Set.range
      (GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class))
    IsGLB all_losses 0 ∧ (0 : ℝ) ∉ all_losses := by
  intro all_losses
  have above (other_weights : Weights) :=
    on_separated_data_the_loss_is_above_zero_at_every_setting_of_the_weights
      predict correct_class other_weights
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · rintro value ⟨other_weights, rfl⟩
    exact (above other_weights).le
  · intro lower_bound is_lower
    exact ge_of_tendsto'
      (on_separated_data_scaling_the_separating_weights_up_takes_the_loss_to_zero separated)
      fun scale => is_lower ⟨scale • weights, rfl⟩
  · rintro ⟨other_weights, is_zero⟩
    exact (above other_weights).ne' is_zero

end ManyClasses

/-! ### Weight decay -/

section Decay

variable {Examples Classes Weights : Type*} [Fintype Examples] [Fintype Classes] [Nonempty Classes]
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights] [FiniteDimensional ℝ Weights]

/-- **One minimiser, of bounded length.** With any labels that are shares and
any positive decay, the penalised total cross-entropy of a linear model has
exactly one minimiser, and `decay × length²` is at most
`2 × example_count × log class_count`. -/
theorem weight_decay_gives_exactly_one_minimiser_of_bounded_length
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    {labels : LabelShares Examples Classes}
    (labels_nonneg : ∀ example_index i, 0 ≤ labels example_index i)
    (labels_sum_to_one : ∀ example_index, ∑ i, labels example_index i = 1)
    {decay : ℝ}
    (decay_pos : 0 < decay) :
    let penalised : Weights → ℝ := fun weights =>
      GET_TOTAL_CROSS_ENTROPY predict labels weights + decay / 2 * ‖weights‖ ^ 2
    let example_count : ℝ := Fintype.card Examples
    let class_count : ℝ := Fintype.card Classes
    ∃ best_weights,
      (∀ weights, penalised best_weights ≤ penalised weights) ∧
      (∀ other_weights, (∀ weights, penalised other_weights ≤ penalised weights) →
        other_weights = best_weights) ∧
      decay * ‖best_weights‖ ^ 2 ≤ 2 * (example_count * log class_count) := by
  intro penalised example_count class_count
  have convex_loss := total_cross_entropy_of_many_classes_is_convex_in_the_weights predict labels
  have loss_nonneg (weights : Weights) : 0 ≤ GET_TOTAL_CROSS_ENTROPY predict labels weights :=
    Finset.sum_nonneg fun e _ =>
      cross_entropy_against_shares_is_at_least_zero (labels_nonneg e) (labels_sum_to_one e) _
  have at_zero : penalised 0 = example_count * log class_count := by
    have one (e : Examples) : GET_CROSS_ENTROPY (labels e)
        (fun class_index => predict (0 : Weights) (e, class_index)) = log class_count := by
      have zeros : (fun class_index => predict (0 : Weights) (e, class_index))
          = fun _ => (0 : ℝ) := by
        funext class_index; simp
      rw [zeros]
      exact cross_entropy_of_zero_scores_is_the_log_of_the_class_count (labels e)
    show (∑ e, GET_CROSS_ENTROPY (labels e) fun class_index => predict (0 : Weights) (e, class_index))
      + decay / 2 * ‖(0 : Weights)‖ ^ 2 = _
    rw [norm_zero, zero_pow two_ne_zero, mul_zero, add_zero,
      Finset.sum_congr rfl fun e _ => one e]
    simp [example_count]
  have penalised_continuous : Continuous penalised := by
    have loss_continuous : Continuous (GET_TOTAL_CROSS_ENTROPY predict labels) :=
      continuousOn_univ.mp (convex_loss.continuousOn isOpen_univ)
    exact loss_continuous.add ((continuous_norm.pow 2).const_mul _)
  set radius := sqrt (2 * penalised 0 / decay) with radius_def
  have penalised_zero_nonneg : 0 ≤ penalised 0 := by
    have := loss_nonneg 0
    show 0 ≤ GET_TOTAL_CROSS_ENTROPY predict labels 0 + decay / 2 * ‖(0 : Weights)‖ ^ 2
    positivity
  have zero_inside : (0 : Weights) ∈ Metric.closedBall (0 : Weights) radius :=
    Metric.mem_closedBall_self (sqrt_nonneg _)
  obtain ⟨best_weights, _, best_in_ball⟩ :=
    (isCompact_closedBall (0 : Weights) radius).exists_isMinOn ⟨0, zero_inside⟩
      penalised_continuous.continuousOn
  have best_at_most_zero : penalised best_weights ≤ penalised 0 := best_in_ball zero_inside
  have is_best (weights : Weights) : penalised best_weights ≤ penalised weights := by
    by_cases inside : weights ∈ Metric.closedBall (0 : Weights) radius
    · exact best_in_ball inside
    · rw [Metric.mem_closedBall, dist_zero_right, not_le] at inside
      have squared : 2 * penalised 0 / decay < ‖weights‖ ^ 2 := by
        have := pow_lt_pow_left₀ inside (sqrt_nonneg _) two_ne_zero
        rwa [radius_def, sq_sqrt (by positivity)] at this
      rw [div_lt_iff₀ decay_pos] at squared
      have := loss_nonneg weights
      have large : penalised 0 < penalised weights := by
        show penalised 0 < GET_TOTAL_CROSS_ENTROPY predict labels weights
          + decay / 2 * ‖weights‖ ^ 2
        nlinarith
      linarith
  refine ⟨best_weights, is_best, ?_, ?_⟩
  · intro other_weights other_is_best
    have same_value : penalised other_weights = penalised best_weights :=
      le_antisymm (other_is_best _) (is_best _)
    have halves : (1 / 2 : ℝ) + 1 / 2 = 1 := by norm_num
    have convex_at_middle := convex_loss.2 (Set.mem_univ other_weights) (Set.mem_univ best_weights)
      (show (0 : ℝ) ≤ 1 / 2 by norm_num) (show (0 : ℝ) ≤ 1 / 2 by norm_num) halves
    simp only [smul_eq_mul] at convex_at_middle
    have middle_length : ‖(1 / 2 : ℝ) • other_weights + (1 / 2 : ℝ) • best_weights‖ ^ 2
        = (‖other_weights‖ ^ 2 + ‖best_weights‖ ^ 2) / 2
          - ‖other_weights - best_weights‖ ^ 2 / 4 := by
      rw [← smul_add, norm_smul, mul_pow]
      have law := parallelogram_law_with_norm ℝ other_weights best_weights
      rw [Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
      nlinarith [law]
    have middle_not_below := is_best ((1 / 2 : ℝ) • other_weights + (1 / 2 : ℝ) • best_weights)
    have gap_small : ‖other_weights - best_weights‖ ^ 2 ≤ 0 := by
      simp only [penalised] at same_value middle_not_below
      rw [middle_length] at middle_not_below
      have : decay * ‖other_weights - best_weights‖ ^ 2 ≤ 0 := by nlinarith
      exact nonpos_of_mul_nonpos_right this decay_pos
    have gap_zero : ‖other_weights - best_weights‖ = 0 :=
      pow_eq_zero_iff two_ne_zero |>.mp (le_antisymm gap_small (sq_nonneg _))
    exact sub_eq_zero.mp (norm_eq_zero.mp gap_zero)
  · have := loss_nonneg best_weights
    have bounded : decay / 2 * ‖best_weights‖ ^ 2 ≤ penalised 0 := by
      refine le_trans ?_ best_at_most_zero
      show decay / 2 * ‖best_weights‖ ^ 2
        ≤ GET_TOTAL_CROSS_ENTROPY predict labels best_weights + decay / 2 * ‖best_weights‖ ^ 2
      linarith
    rw [at_zero] at bounded
    linarith

end Decay

/-! ### Squared error on a sigmoid -/

/-- **The slope vanishes at both ends.** For any label between zero and one, the
slope in the score of `(sigmoid score - label)² / 2` is at most
`exp(-|score|)` in size. -/
theorem squared_error_on_a_sigmoid_has_a_slope_of_at_most_the_exponential_of_minus_the_size_of_the_score
    {label : ℝ}
    (label_nonneg : 0 ≤ label)
    (label_le_one : label ≤ 1)
    (score : ℝ) :
    let loss : ℝ → ℝ := fun input => (sigmoid input - label) ^ 2 / 2
    let rate := (sigmoid score - label) * (sigmoid score * (1 - sigmoid score))
    HasDerivAt loss rate score ∧ |rate| ≤ exp (-|score|) := by
  intro loss rate
  have share_pos := sigmoid_pos score
  have share_lt_one := sigmoid_lt_one score
  constructor
  · have squared := (((hasDerivAt_sigmoid score).sub_const label).pow 2).div_const 2
    refine squared.congr_deriv ?_
    simp only [rate]
    ring
  · have error_small : |sigmoid score - label| ≤ 1 := by
      rw [abs_le]
      constructor <;> linarith
    have below_exp (input : ℝ) : sigmoid input ≤ exp input := by
      rw [sigmoid_def, exp_neg]
      rw [inv_le_comm₀ (by positivity) (exp_pos _)]
      linarith [inv_pos.mpr (exp_pos input)]
    have product_small : sigmoid score * (1 - sigmoid score) ≤ exp (-|score|) := by
      rcases le_total score 0 with negative | positive
      · rw [abs_of_nonpos negative, neg_neg]
        nlinarith [below_exp score]
      · rw [abs_of_nonneg positive]
        have other := below_exp (-score)
        rw [sigmoid_neg] at other
        nlinarith
    have product_nonneg : 0 ≤ sigmoid score * (1 - sigmoid score) := by
      have : 0 ≤ 1 - sigmoid score := by linarith
      positivity
    simp only [rate, abs_mul (sigmoid score - label), abs_of_nonneg product_nonneg]
    calc |sigmoid score - label| * (sigmoid score * (1 - sigmoid score))
        ≤ 1 * (sigmoid score * (1 - sigmoid score)) :=
          mul_le_mul_of_nonneg_right error_small product_nonneg
      _ ≤ exp (-|score|) := by rw [one_mul]; exact product_small

/-- **Confidently wrong.** With the label "yes" and a score going to minus
infinity, the slope of squared error on the sigmoid goes to zero while the
loss stays near `1 / 2`, and the slope of the log loss goes to `-1`. -/
theorem squared_error_slope_vanishes_for_a_confident_wrong_answer_and_log_loss_slope_does_not :
    let squared_loss : ℝ → ℝ := fun score => (sigmoid score - 1) ^ 2 / 2
    let squared_slope : ℝ → ℝ := fun score =>
      (sigmoid score - 1) * (sigmoid score * (1 - sigmoid score))
    let log_slope : ℝ → ℝ := fun score => sigmoid score - 1
    Tendsto squared_loss atBot (𝓝 (1 / 2))
      ∧ Tendsto squared_slope atBot (𝓝 0)
      ∧ Tendsto log_slope atBot (𝓝 (-1)) := by
  intro squared_loss squared_slope log_slope
  have share := tendsto_sigmoid_atBot
  have error := share.sub_const (1 : ℝ)
  refine ⟨?_, ?_, ?_⟩
  · have squared := (error.pow 2).div_const 2
    norm_num at squared
    exact squared
  · have product := error.mul (share.mul (share.const_sub 1))
    norm_num at product
    exact product
  · simpa [log_slope] using error

end SquigglyLine
