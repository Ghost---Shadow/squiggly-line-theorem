/-
No free lunch for a learner that sees the other labels, the exact distance to a
flat boundary, a perceptron on scaled examples, and a sure label with a loss as
small as wished. For the page "The perceptron, XOR and no free lunch".

In plain English.

* **A learner that sees training labels.** It may use every label but the one at
  the unseen input. Flipping that one label changes nothing it sees, so it
  answers the same, and it was right before exactly when it is wrong after.
  The flip pairs the labellings.
* **The distance to the boundary.** For a direction of length one the point
  `x - score * direction` has score zero and is `|score|` away. No point of the
  boundary is nearer (the bound already proved).
* **Scaled examples.** Starting from zero, after any number of examples the
  weights on the scaled examples are the scale times the old weights. So every
  score is the scale squared times the old one, with the same sign, and the
  same examples are mistakes.
* **A sure label.** Score `m` for the sure class and zero for the others has
  loss `log (1 + (K - 1) e^(-m)) ≤ (K - 1) e^(-m)`, below any positive number
  for `m` large enough.

Theorems:
* `no_free_lunch_for_a_learner_that_sees_the_other_labels`
* `distance_to_a_flat_boundary_is_the_size_of_the_score`
* `scaling_every_example_leaves_the_perceptron_mistakes_alone`
* `a_sure_label_has_cross_entropy_below_any_tolerance`
-/
import «fundamentals-the-perceptron-xor-and-no-free-lunch».«the-perceptron».Perceptron
import «fundamentals-the-perceptron-xor-and-no-free-lunch».perceptron.CrossEntropy

namespace SquigglyLine

open Real

/-! ### No free lunch -/

/-- **No free lunch for a learner that sees training labels.** The learner is
any rule from a labelling to a guess at `input` that does not look at the label
at `input`. Over all labellings it is right exactly as often as it is wrong. -/
theorem no_free_lunch_for_a_learner_that_sees_the_other_labels
    {Inputs : Type*} [Fintype Inputs] [DecidableEq Inputs]
    (input : Inputs)
    (learner : (Inputs → Bool) → Bool)
    (does_not_see_the_label : ∀ labels other,
      learner (Function.update labels input other) = learner labels) :
    let right := Finset.univ.filter fun labels => learner labels = labels input
    let wrong := Finset.univ.filter fun labels => learner labels ≠ labels input
    right.card = wrong.card := by
  unfold_named_pieces
  set flip := fun labels : Inputs → Bool =>
    Function.update labels input (!labels input) with flip_def
  have flip_twice : ∀ labels, flip (flip labels) = labels := by
    intro labels
    simp only [flip_def, Function.update_self, Bool.not_not, Function.update_idem,
      Function.update_eq_self]
  have flip_guess : ∀ labels, learner (flip labels) = learner labels := fun labels =>
    does_not_see_the_label labels _
  have flip_label : ∀ labels, flip labels input = !labels input := fun labels =>
    Function.update_self _ _ _
  refine Finset.card_nbij' flip flip ?_ ?_ (fun labels _ => flip_twice labels)
    (fun labels _ => flip_twice labels)
  · intro labels right
    simp only [Finset.coe_filter, Finset.mem_univ, true_and,
      Set.mem_setOf_eq] at right ⊢
    rw [flip_guess, flip_label, right]
    cases labels input <;> decide
  · intro labels wrong
    simp only [Finset.coe_filter, Finset.mem_univ, true_and,
      Set.mem_setOf_eq] at wrong ⊢
    rw [flip_guess, flip_label]
    revert wrong
    cases labels input <;> cases learner labels <;> decide

/-! ### The distance to a flat boundary -/

/-- **For a direction of length one the distance to the flat boundary is the
size of the score**, not only at least it. -/
theorem distance_to_a_flat_boundary_is_the_size_of_the_score
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (direction : Space)
    (direction_has_length_one : ‖direction‖ = 1)
    (point : Space) :
    let score := inner ℝ direction point
    let distance_to_boundary :=
      Metric.infDist point (GET_FLAT_BOUNDARY direction)
    distance_to_boundary = |score| := by
  unfold_named_pieces
  refine le_antisymm ?_
    (margin_is_a_distance_to_the_boundary direction_has_length_one.le point)
  -- Step straight back along the direction by the score.
  set foot := point - inner ℝ direction point • direction with foot_def
  have on_boundary : foot ∈ GET_FLAT_BOUNDARY direction := by
    change inner ℝ direction foot = 0
    rw [foot_def, inner_sub_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq, direction_has_length_one]
    ring
  refine (Metric.infDist_le_dist_of_mem on_boundary).trans_eq ?_
  rw [dist_eq_norm, foot_def, sub_sub_cancel, norm_smul,
    direction_has_length_one, mul_one, Real.norm_eq_abs]

/-! ### A perceptron on scaled examples -/

/-- The perceptron's weights after seeing `count` examples, from zero: on a
mistake (score times label not positive) add the example times its label. -/
noncomputable def RUN_THE_PERCEPTRON
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (examples : ℕ → Space)
    (labels : ℕ → ℝ) : ℕ → Space
  | 0 => 0
  | count + 1 =>
    let weights := RUN_THE_PERCEPTRON examples labels count
    if labels count * inner ℝ weights (examples count) ≤ 0 then
      weights + labels count • examples count
    else weights

/-- **Scaling every example by one positive number changes no mistake**, and
scales the weights by that number. -/
theorem scaling_every_example_leaves_the_perceptron_mistakes_alone
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (examples : ℕ → Space)
    (labels : ℕ → ℝ)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (count : ℕ) :
    let weights := RUN_THE_PERCEPTRON examples labels count
    let scaled_weights :=
      RUN_THE_PERCEPTRON (fun i => scale • examples i) labels count
    let mistake :=
      labels count * inner ℝ weights (examples count) ≤ 0
    let mistake_after_scaling :=
      labels count * inner ℝ scaled_weights (scale • examples count) ≤ 0
    scaled_weights = scale • weights ∧ (mistake_after_scaling ↔ mistake) := by
  unfold_named_pieces
  have same_test : ∀ (weights example_now : Space) (label : ℝ),
      label * inner ℝ (scale • weights) (scale • example_now) ≤ 0
        ↔ label * inner ℝ weights example_now ≤ 0 := by
    intro weights example_now label
    rw [real_inner_smul_left, real_inner_smul_right]
    have square_pos : 0 < scale * scale := mul_pos scale_pos scale_pos
    have regrouped : label * (scale * (scale * inner ℝ weights example_now))
        = scale * scale * (label * inner ℝ weights example_now) := by ring
    rw [regrouped]
    exact ⟨fun h => nonpos_of_mul_nonpos_right h square_pos,
      fun h => mul_nonpos_of_nonneg_of_nonpos square_pos.le h⟩
  have scaled : RUN_THE_PERCEPTRON (fun i => scale • examples i) labels count
      = scale • RUN_THE_PERCEPTRON examples labels count := by
    induction count with
    | zero => simp [RUN_THE_PERCEPTRON]
    | succ count earlier =>
      simp only [RUN_THE_PERCEPTRON, earlier, same_test]
      split
      · rw [smul_add, smul_comm]
      · rfl
  exact ⟨scaled, by rw [scaled]; exact same_test _ _ _⟩

/-! ### A sure label -/

/-- **Some finite scores bring the cross-entropy of a sure label below any
positive number.** -/
theorem a_sure_label_has_cross_entropy_below_any_tolerance
    {Classes : Type*} [Fintype Classes] [DecidableEq Classes] [Nonempty Classes]
    (sure_class : Classes)
    {tolerance : ℝ}
    (tolerance_pos : 0 < tolerance) :
    ∃ scores : Classes → ℝ,
      let sure_label : Classes → ℝ := Pi.single sure_class 1
      GET_CROSS_ENTROPY sure_label scores < tolerance := by
  set class_count := (Fintype.card Classes : ℝ) with count_def
  have count_pos : 0 < class_count := by
    rw [count_def]
    exact_mod_cast Fintype.card_pos
  set lead := log (class_count / tolerance) with lead_def
  refine ⟨Pi.single sure_class lead, ?_⟩
  unfold_named_pieces
  have total : ∑ j, exp ((Pi.single sure_class lead : Classes → ℝ) j)
      = exp lead + (class_count - 1) := by
    have each : ∀ j, exp ((Pi.single sure_class lead : Classes → ℝ) j)
        = 1 + if j = sure_class then exp lead - 1 else 0 := by
      intro j
      by_cases same : j = sure_class
      · simp [same]
      · simp [same]
    simp only [each, Finset.sum_add_distrib, Finset.sum_ite_eq',
      Finset.mem_univ, if_true, Finset.sum_const, Finset.card_univ,
      nsmul_eq_mul, mul_one, ← count_def]
    ring
  have score_of_label :
      ∑ i, (Pi.single sure_class 1 : Classes → ℝ) i
        * (Pi.single sure_class lead : Classes → ℝ) i = lead := by
    simp [Pi.single_apply]
  have others_nonneg : 0 ≤ class_count - 1 := by
    have : (1 : ℝ) ≤ class_count := by
      rw [count_def]
      exact_mod_cast Fintype.card_pos
    linarith
  have small : exp (-lead) = tolerance / class_count := by
    rw [exp_neg, lead_def, exp_log (div_pos count_pos tolerance_pos), inv_div]
  have split : exp lead + (class_count - 1)
      = exp lead * (1 + (class_count - 1) * exp (-lead)) := by
    have undo : exp lead * exp (-lead) = 1 := by
      rw [← exp_add, add_neg_cancel, exp_zero]
    linear_combination (-(class_count - 1)) * undo
  have inside_pos : 0 < 1 + (class_count - 1) * exp (-lead) := by
    have := mul_nonneg others_nonneg (exp_pos (-lead)).le
    linarith
  rw [GET_CROSS_ENTROPY, total, score_of_label, split,
    log_mul (exp_pos _).ne' inside_pos.ne', log_exp, add_sub_cancel_left]
  refine (log_le_sub_one_of_pos inside_pos).trans_lt ?_
  rw [add_sub_cancel_left, small, ← mul_div_assoc, div_lt_iff₀ count_pos]
  nlinarith

end SquigglyLine
