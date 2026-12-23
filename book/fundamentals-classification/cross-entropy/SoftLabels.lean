/-
Cross-entropy against labels that are shares: where it is least, and four
small facts, for the page "Cross-entropy: classification in the same picture".

In plain English.

* **Zero scores cost `log class_count`.** With every score zero the softmax
  gives every class the same share, and the loss is the log of the number of
  classes. A loss near that number at the start of training means the model
  knows nothing yet; a loss above it means it is confidently wrong.
* **The loss is least exactly where the shares are the labels** (Gibbs'
  inequality). Let the labels be positive shares that add to one. The loss is
  `-Σ label * log share`. Subtract the same sum with `log label` in it: what
  is left is `Σ label * (-log (share / label))`, and `log x ≤ x - 1` makes
  each term at least `label - share`. These add to zero, since both the
  labels and the shares add to one. So the loss is at least the entropy of
  the labels. A term is equal to `label - share` only where
  `share / label = 1`, so the loss equals the entropy only if every share is
  its label.
* **What smoothing asks of the scores.** Where the shares are the labels, the
  lead of one score over another is the log of the ratio of their labels. A
  smoothed label has a finite ratio, so the lead it asks for is finite.
* **The push on a score is at most one.** The slope of the loss in a score is
  share minus label, and both are between zero and one.
* **The sigmoid is a softmax of two classes** with scores `score` and zero.

Theorems:
* `cross_entropy_of_zero_scores_is_the_log_of_the_class_count`
* `cross_entropy_is_at_least_the_entropy_of_the_labels`
* `cross_entropy_equals_the_entropy_where_the_shares_are_the_labels`
* `cross_entropy_equals_the_entropy_only_where_the_shares_are_the_labels`
* `where_the_shares_are_the_labels_the_lead_is_the_log_of_the_label_ratio`
* `push_on_a_score_is_at_most_one`
* `sigmoid_is_the_softmax_of_two_classes`
-/
import «fundamentals-the-perceptron-xor-and-no-free-lunch».perceptron.CrossEntropy

namespace SquigglyLine

open Real

section SoftLabels

variable {Classes : Type*} [Fintype Classes]

/-- **Zero scores cost `log class_count`.** With every score zero, the
cross-entropy against any labels is the log of the number of classes. -/
theorem cross_entropy_of_zero_scores_is_the_log_of_the_class_count
    (labels : Classes → ℝ) :
    let zero_scores : Classes → ℝ := fun _ => 0
    let loss        := GET_CROSS_ENTROPY labels zero_scores
    let class_count : ℝ := Fintype.card Classes
    loss = log class_count := by
  intro zero_scores loss class_count
  show GET_CROSS_ENTROPY labels (fun _ => 0) = log (Fintype.card Classes : ℝ)
  simp [GET_CROSS_ENTROPY]

variable [Nonempty Classes]

/-- What is left of a term of the loss after its share of the entropy is
taken off, and why it is at least `label - share`. -/
private theorem one_term_is_at_least_label_minus_share
    {label share : ℝ}
    (label_pos : 0 < label)
    (share_pos : 0 < share) :
    label - share ≤ label * (log label - log share) := by
  have ratio_pos : 0 < share / label := div_pos share_pos label_pos
  have log_ratio_le : log (share / label) ≤ share / label - 1 :=
    log_le_sub_one_of_pos ratio_pos
  rw [log_div share_pos.ne' label_pos.ne'] at log_ratio_le
  have scaled : label * (log share - log label) ≤ label * (share / label - 1) :=
    mul_le_mul_of_nonneg_left log_ratio_le label_pos.le
  have right_side : label * (share / label - 1) = share - label := by
    field_simp
  linarith

/-- **The loss is at least the entropy of the labels** (Gibbs' inequality).
For labels that are positive shares adding to one, the cross-entropy is at
least `-Σ label * log label`, whatever the scores. -/
theorem cross_entropy_is_at_least_the_entropy_of_the_labels
    {labels : Classes → ℝ}
    (labels_are_positive : ∀ i, 0 < labels i)
    (labels_sum_to_one : ∑ i, labels i = 1)
    (scores : Classes → ℝ) :
    let loss             := GET_CROSS_ENTROPY labels scores
    let entropy_of_labels := -∑ i, labels i * log (labels i)
    entropy_of_labels ≤ loss := by
  intro loss entropy_of_labels
  show -∑ i, labels i * log (labels i) ≤ GET_CROSS_ENTROPY labels scores
  rw [cross_entropy_equals_minus_weighted_log_of_shares labels_sum_to_one]
  have terms_add_up :
      ∑ i, (labels i - APPLY_SOFTMAX scores i)
        ≤ ∑ i, labels i * (log (labels i) - log (APPLY_SOFTMAX scores i)) :=
    Finset.sum_le_sum fun i _ =>
      one_term_is_at_least_label_minus_share (labels_are_positive i)
        (softmax_share_is_greater_than_zero scores i)
  have left_is_zero : ∑ i, (labels i - APPLY_SOFTMAX scores i) = 0 := by
    rw [Finset.sum_sub_distrib, labels_sum_to_one, softmax_shares_add_to_one,
      sub_self]
  have split :
      ∑ i, labels i * (log (labels i) - log (APPLY_SOFTMAX scores i))
        = ∑ i, labels i * log (labels i)
          - ∑ i, labels i * log (APPLY_SOFTMAX scores i) := by
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  linarith

/-- **Where the shares are the labels, the loss is the entropy.** -/
theorem cross_entropy_equals_the_entropy_where_the_shares_are_the_labels
    {labels : Classes → ℝ}
    (labels_sum_to_one : ∑ i, labels i = 1)
    {scores : Classes → ℝ}
    (shares_are_the_labels : ∀ i, APPLY_SOFTMAX scores i = labels i) :
    let loss             := GET_CROSS_ENTROPY labels scores
    let entropy_of_labels := -∑ i, labels i * log (labels i)
    loss = entropy_of_labels := by
  intro loss entropy_of_labels
  show GET_CROSS_ENTROPY labels scores = -∑ i, labels i * log (labels i)
  rw [cross_entropy_equals_minus_weighted_log_of_shares labels_sum_to_one]
  simp only [shares_are_the_labels]

/-- **The loss is the entropy only where the shares are the labels.** If the
cross-entropy against positive labels adding to one is as low as their
entropy, every share of the softmax is its label. -/
theorem cross_entropy_equals_the_entropy_only_where_the_shares_are_the_labels
    {labels : Classes → ℝ}
    (labels_are_positive : ∀ i, 0 < labels i)
    (labels_sum_to_one : ∑ i, labels i = 1)
    {scores : Classes → ℝ}
    (loss_is_the_entropy :
      GET_CROSS_ENTROPY labels scores = -∑ i, labels i * log (labels i))
    (chosen_class : Classes) :
    let share := APPLY_SOFTMAX scores chosen_class
    share = labels chosen_class := by
  intro share
  show APPLY_SOFTMAX scores chosen_class = labels chosen_class
  rw [cross_entropy_equals_minus_weighted_log_of_shares labels_sum_to_one]
    at loss_is_the_entropy
  -- Each term's slack is at least zero, and the slacks add to zero.
  have slack_nonneg : ∀ i ∈ Finset.univ,
      0 ≤ labels i * (log (labels i) - log (APPLY_SOFTMAX scores i))
        - (labels i - APPLY_SOFTMAX scores i) :=
    fun i _ => sub_nonneg.mpr
      (one_term_is_at_least_label_minus_share (labels_are_positive i)
        (softmax_share_is_greater_than_zero scores i))
  have slacks_add_to_zero :
      ∑ i, (labels i * (log (labels i) - log (APPLY_SOFTMAX scores i))
        - (labels i - APPLY_SOFTMAX scores i)) = 0 := by
    have split :
        ∑ i, (labels i * (log (labels i) - log (APPLY_SOFTMAX scores i))
          - (labels i - APPLY_SOFTMAX scores i))
          = ∑ i, labels i * log (labels i)
            - ∑ i, labels i * log (APPLY_SOFTMAX scores i)
            - (∑ i, labels i - ∑ i, APPLY_SOFTMAX scores i) := by
      simp only [← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun i _ => by ring
    rw [split, labels_sum_to_one, softmax_shares_add_to_one]
    linarith
  have slack_is_zero :=
    (Finset.sum_eq_zero_iff_of_nonneg slack_nonneg).mp slacks_add_to_zero
      chosen_class (Finset.mem_univ _)
  -- A slack of zero forces the ratio of share to label to be one.
  set label := labels chosen_class with label_def
  have label_pos : 0 < label := labels_are_positive chosen_class
  have share_pos : 0 < APPLY_SOFTMAX scores chosen_class :=
    softmax_share_is_greater_than_zero scores chosen_class
  by_contra share_ne_label
  have ratio_pos : 0 < APPLY_SOFTMAX scores chosen_class / label :=
    div_pos share_pos label_pos
  have ratio_ne_one : APPLY_SOFTMAX scores chosen_class / label ≠ 1 := by
    intro ratio_is_one
    exact share_ne_label ((div_eq_one_iff_eq label_pos.ne').mp ratio_is_one)
  have strict_log :
      log (APPLY_SOFTMAX scores chosen_class / label)
        < APPLY_SOFTMAX scores chosen_class / label - 1 :=
    log_lt_sub_one_of_pos ratio_pos ratio_ne_one
  rw [log_div share_pos.ne' label_pos.ne'] at strict_log
  have scaled :
      label * (log (APPLY_SOFTMAX scores chosen_class) - log label)
        < label * (APPLY_SOFTMAX scores chosen_class / label - 1) :=
    mul_lt_mul_of_pos_left strict_log label_pos
  have right_side :
      label * (APPLY_SOFTMAX scores chosen_class / label - 1)
        = APPLY_SOFTMAX scores chosen_class - label := by
    field_simp
  linarith

/-- **What the labels ask of the scores.** Where the shares of the softmax
are the labels, the lead of one score over another is the log of the ratio of
their labels. A smoothed label has a finite ratio, so it asks for a finite
lead. -/
theorem where_the_shares_are_the_labels_the_lead_is_the_log_of_the_label_ratio
    {labels scores : Classes → ℝ}
    (shares_are_the_labels : ∀ i, APPLY_SOFTMAX scores i = labels i)
    (top other : Classes) :
    let lead        := scores top - scores other
    let label_ratio := labels top / labels other
    lead = log label_ratio := by
  intro lead label_ratio
  show scores top - scores other = log (labels top / labels other)
  have total_pos : 0 < ∑ j, exp (scores j) :=
    sum_of_exponentials_is_greater_than_zero scores
  rw [← shares_are_the_labels top, ← shares_are_the_labels other]
  simp only [APPLY_SOFTMAX]
  rw [div_div_div_cancel_right₀ total_pos.ne', ← exp_sub, log_exp]

/-- **The push on a score is at most one.** For a label between zero and one,
share minus label, the slope of the loss in that score, is at most one in
size. -/
theorem push_on_a_score_is_at_most_one
    {labels : Classes → ℝ}
    (scores : Classes → ℝ)
    (chosen_class : Classes)
    (label_nonneg : 0 ≤ labels chosen_class)
    (label_le_one : labels chosen_class ≤ 1) :
    let push := APPLY_SOFTMAX scores chosen_class - labels chosen_class
    |push| ≤ 1 := by
  intro push
  show |APPLY_SOFTMAX scores chosen_class - labels chosen_class| ≤ 1
  have share_pos : 0 < APPLY_SOFTMAX scores chosen_class :=
    softmax_share_is_greater_than_zero scores chosen_class
  have share_le_one : APPLY_SOFTMAX scores chosen_class ≤ 1 := by
    rw [← softmax_shares_add_to_one scores]
    exact Finset.single_le_sum
      (fun i _ => (softmax_share_is_greater_than_zero scores i).le)
      (Finset.mem_univ chosen_class)
  rw [abs_le]
  constructor <;> linarith

end SoftLabels

/-- **The sigmoid is a softmax of two classes.** With the scores `score` for
"yes" and zero for "no", the share of "yes" is `1 / (1 + exp (-score))`. -/
theorem sigmoid_is_the_softmax_of_two_classes
    (score : ℝ) :
    let two_scores : Bool → ℝ := fun says_yes => if says_yes then score else 0
    let share_of_yes := APPLY_SOFTMAX two_scores true
    let sigmoid      := 1 / (1 + exp (-score))
    share_of_yes = sigmoid := by
  intro two_scores share_of_yes sigmoid
  show APPLY_SOFTMAX (fun says_yes : Bool => if says_yes then score else 0) true
    = 1 / (1 + exp (-score))
  have exp_pos' : 0 < exp score := exp_pos score
  simp only [APPLY_SOFTMAX, Fintype.sum_bool, ite_true, exp_neg]
  simp only [Bool.false_eq_true, ite_false, exp_zero]
  field_simp

end SquigglyLine
