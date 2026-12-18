/-
Finding wrong labels with the models on either side of the double descent
peak: what the scores can and cannot tell.

A score that is linear in the labels moves by the shift of a wrong label times
one entry of its matrix. That gives a condition under which the wrong label has
the largest score. No score of the labels alone can tell a wrong label from a
correct label on a sharp curve: the two give the same labels. Something from
outside has to decide, and three such things are stated. The last section is
distillation: what a student trained on a teacher's answers can and cannot
drop of the label noise.

The plain English of every proof here is in
`book/notes/networks/denoising-with-double-descent.md`.

Theorems:

* `shifting_one_label_moves_each_linear_score_by_the_shift_times_its_weight`,
  `shifted_label_has_the_largest_score_when_the_shift_is_large_enough`: scores
  that are linear in the labels.
* `leverage_is_between_zero_and_one`,
  `influence_on_another_fit_is_at_most_root_of_leverage_times_one_minus_leverage`,
  `miss_of_a_shifted_label_moves_by_the_shift_times_one_minus_leverage`,
  `model_that_fits_every_label_has_no_miss_to_score`: the left model's miss.
* `a_wrong_label_and_a_sharp_curve_give_the_same_labels`,
  `no_score_of_the_labels_alone_tells_a_wrong_label_from_a_sharp_curve`: what
  cannot be told apart.
* `two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`,
  `label_that_does_not_come_back_was_wrong`: two things from outside.
* `models_that_disagree_by_more_than_twice_the_tolerance_cannot_both_be_right`,
  `at_risk_test_sample_is_never_where_left_and_right_disagree`,
  `at_risk_status_is_the_same_in_both_stories_away_from_the_bump`,
  `no_model_is_right_in_both_stories_inside_the_bump`: test samples and the
  three models.
* `student_of_a_teacher_that_fits_every_label_is_trained_on_the_noisy_labels`,
  `student_with_the_teachers_features_copies_the_teacher_at_the_training_inputs`,
  `student_fit_never_holds_more_than_it_was_handed`: distillation.
-/
import Mathlib.Data.Matrix.Mul
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Basic.Real.Basic
import SquigglyLine.Style

namespace SquigglyLine

open Matrix

/-! ### Scores that are linear in the labels -/

section LinearScores

variable {Points : Type*} [DecidableEq Points]

/-- The labels with one of them shifted: the label of `wrong_point` gets
`shift` added. Python: `labels[wrong_point] += shift`. -/
def SHIFT_ONE_LABEL (labels : Points → ℝ) (wrong_point : Points) (shift : ℝ) : Points → ℝ :=
  fun point => labels point + if point = wrong_point then shift else 0

variable [Fintype Points]

/-- **A wrong label moves each linear score by the shift times one weight.** A
score `score_matrix @ labels` at `point` moves by `shift` times the entry of
the matrix at (`point`, `wrong_point`). -/
theorem shifting_one_label_moves_each_linear_score_by_the_shift_times_its_weight
    (score_matrix : Matrix Points Points ℝ)
    (labels : Points → ℝ)
    (wrong_point : Points)
    (shift : ℝ)
    (point : Points) :
    (score_matrix *ᵥ SHIFT_ONE_LABEL labels wrong_point shift) point
      = (score_matrix *ᵥ labels) point + shift * score_matrix point wrong_point := by
  unfold SHIFT_ONE_LABEL
  simp only [Matrix.mulVec, dotProduct, mul_add, Finset.sum_add_distrib, mul_ite, mul_zero,
    Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  ring

/-- **The wrong label has the largest score when the shift is large enough.**
The scores of the clean labels are at most `clean_score_size` in size. If the
shift, times the gap between the score matrix's own entry at the wrong point
and its entry for another point, is more than twice `clean_score_size`, then
the wrong point's score is larger than the other point's. -/
theorem shifted_label_has_the_largest_score_when_the_shift_is_large_enough
    (score_matrix : Matrix Points Points ℝ)
    (clean_labels : Points → ℝ)
    (wrong_point other_point : Points)
    (shift : ℝ)
    {clean_score_size : ℝ}
    (clean_scores_are_small :
      ∀ point, |(score_matrix *ᵥ clean_labels) point| ≤ clean_score_size)
    (shift_is_large_enough :
      2 * clean_score_size
        < |shift| * (|score_matrix wrong_point wrong_point|
            - |score_matrix other_point wrong_point|)) :
    let scores := score_matrix *ᵥ SHIFT_ONE_LABEL clean_labels wrong_point shift
    |scores other_point| < |scores wrong_point| := by
  unfold_named_pieces
  rw [shifting_one_label_moves_each_linear_score_by_the_shift_times_its_weight,
    shifting_one_label_moves_each_linear_score_by_the_shift_times_its_weight]
  have other_score_is_small :
      |(score_matrix *ᵥ clean_labels) other_point
          + shift * score_matrix other_point wrong_point|
        ≤ clean_score_size + |shift| * |score_matrix other_point wrong_point| := by
    calc |(score_matrix *ᵥ clean_labels) other_point
            + shift * score_matrix other_point wrong_point|
        ≤ |(score_matrix *ᵥ clean_labels) other_point|
            + |shift * score_matrix other_point wrong_point| := abs_add_le _ _
      _ ≤ clean_score_size + |shift| * |score_matrix other_point wrong_point| := by
          rw [abs_mul]
          linarith [clean_scores_are_small other_point]
  have wrong_score_is_large :
      |shift| * |score_matrix wrong_point wrong_point| - clean_score_size
        ≤ |(score_matrix *ᵥ clean_labels) wrong_point
            + shift * score_matrix wrong_point wrong_point| := by
    have moved_part :
        |shift * score_matrix wrong_point wrong_point|
          ≤ |(score_matrix *ᵥ clean_labels) wrong_point
              + shift * score_matrix wrong_point wrong_point|
            + |(score_matrix *ᵥ clean_labels) wrong_point| := by
      have triangle := abs_sub_le
        ((score_matrix *ᵥ clean_labels) wrong_point
          + shift * score_matrix wrong_point wrong_point)
        ((score_matrix *ᵥ clean_labels) wrong_point) 0
      calc |shift * score_matrix wrong_point wrong_point|
          = |((score_matrix *ᵥ clean_labels) wrong_point
                + shift * score_matrix wrong_point wrong_point)
              - (score_matrix *ᵥ clean_labels) wrong_point| := by
            congr 1
            ring
        _ ≤ |(score_matrix *ᵥ clean_labels) wrong_point
                + shift * score_matrix wrong_point wrong_point|
              + |(score_matrix *ᵥ clean_labels) wrong_point| := abs_sub _ _
    rw [abs_mul] at moved_part
    linarith [clean_scores_are_small wrong_point]
  nlinarith [other_score_is_small, wrong_score_is_large]

end LinearScores

/-! ### The left model's miss

For least squares the fitted labels are `fitted_label_matrix @ labels`, and
the matrix is symmetric and fitting twice is fitting once
(`fitted_label_matrix_is_symmetric`, `fitting_twice_is_fitting_once`). The
miss is `(1 - fitted_label_matrix) @ labels`. The entry of the matrix at
(`point`, `point`) is the point's *leverage*: how much of its own label the fit
takes. -/

section LeftMiss

variable {Points : Type*} [Fintype Points] [DecidableEq Points]

omit [DecidableEq Points] in
/-- The leverage of a point is the sum of the squared entries of its row. -/
theorem leverage_is_the_sum_of_the_squares_of_its_row
    (fitted_label_matrix : Matrix Points Points ℝ)
    (matrix_is_symmetric : fitted_label_matrixᵀ = fitted_label_matrix)
    (fitting_twice_is_fitting_once_here :
      fitted_label_matrix * fitted_label_matrix = fitted_label_matrix)
    (point : Points) :
    fitted_label_matrix point point = ∑ other, fitted_label_matrix point other ^ 2 := by
  have entry_of_the_square :
      (fitted_label_matrix * fitted_label_matrix) point point
        = ∑ other, fitted_label_matrix point other * fitted_label_matrix other point := by
    simp [Matrix.mul_apply]
  rw [fitting_twice_is_fitting_once_here] at entry_of_the_square
  rw [entry_of_the_square]
  refine Finset.sum_congr rfl fun other _ => ?_
  have mirrored : fitted_label_matrix other point = fitted_label_matrix point other := by
    have entry := congrFun (congrFun matrix_is_symmetric point) other
    simpa [Matrix.transpose_apply] using entry
  rw [mirrored]
  ring

omit [DecidableEq Points] in
/-- **Leverage is between zero and one.** A point's own label counts for
between nothing and all of its fitted value. -/
theorem leverage_is_between_zero_and_one
    (fitted_label_matrix : Matrix Points Points ℝ)
    (matrix_is_symmetric : fitted_label_matrixᵀ = fitted_label_matrix)
    (fitting_twice_is_fitting_once_here :
      fitted_label_matrix * fitted_label_matrix = fitted_label_matrix)
    (point : Points) :
    0 ≤ fitted_label_matrix point point ∧ fitted_label_matrix point point ≤ 1 := by
  have leverage_is_a_sum_of_squares :=
    leverage_is_the_sum_of_the_squares_of_its_row fitted_label_matrix matrix_is_symmetric
      fitting_twice_is_fitting_once_here point
  have own_square_is_one_term :
      fitted_label_matrix point point ^ 2
        ≤ ∑ other, fitted_label_matrix point other ^ 2 :=
    Finset.single_le_sum (f := fun other => fitted_label_matrix point other ^ 2)
      (fun other _ => sq_nonneg _) (Finset.mem_univ point)
  have leverage_is_not_negative : 0 ≤ fitted_label_matrix point point := by
    rw [leverage_is_a_sum_of_squares]
    exact Finset.sum_nonneg fun other _ => sq_nonneg _
  refine ⟨leverage_is_not_negative, ?_⟩
  rw [← leverage_is_a_sum_of_squares] at own_square_is_one_term
  nlinarith

/-- **The influence on another point's fit is limited by the leverage.** The
squared influence of the label of `wrong_point` on the fit at another point is
at most `leverage × (1 - leverage)`, so at most one quarter. -/
theorem influence_on_another_fit_is_at_most_root_of_leverage_times_one_minus_leverage
    (fitted_label_matrix : Matrix Points Points ℝ)
    (matrix_is_symmetric : fitted_label_matrixᵀ = fitted_label_matrix)
    (fitting_twice_is_fitting_once_here :
      fitted_label_matrix * fitted_label_matrix = fitted_label_matrix)
    {wrong_point other_point : Points}
    (points_differ : other_point ≠ wrong_point) :
    let leverage := fitted_label_matrix wrong_point wrong_point
    fitted_label_matrix other_point wrong_point ^ 2 ≤ leverage * (1 - leverage) := by
  unfold_named_pieces
  have leverage_is_a_sum_of_squares :=
    leverage_is_the_sum_of_the_squares_of_its_row fitted_label_matrix matrix_is_symmetric
      fitting_twice_is_fitting_once_here wrong_point
  have two_terms_of_the_sum :
      ∑ other ∈ ({wrong_point, other_point} : Finset Points),
          fitted_label_matrix wrong_point other ^ 2
        ≤ ∑ other, fitted_label_matrix wrong_point other ^ 2 :=
    Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
      (fun other _ _ => sq_nonneg _)
  rw [Finset.sum_pair (Ne.symm points_differ), ← leverage_is_a_sum_of_squares]
    at two_terms_of_the_sum
  have mirrored :
      fitted_label_matrix other_point wrong_point
        = fitted_label_matrix wrong_point other_point := by
    have entry := congrFun (congrFun matrix_is_symmetric wrong_point) other_point
    simpa [Matrix.transpose_apply] using entry
  rw [mirrored]
  nlinarith

/-- **The miss at a wrong label moves by the shift times one minus the
leverage.** The fit takes the share `leverage` of the wrong label, and the
rest shows up as miss. -/
theorem miss_of_a_shifted_label_moves_by_the_shift_times_one_minus_leverage
    (fitted_label_matrix : Matrix Points Points ℝ)
    (labels : Points → ℝ)
    (wrong_point : Points)
    (shift : ℝ) :
    let miss_matrix := 1 - fitted_label_matrix
    let leverage := fitted_label_matrix wrong_point wrong_point
    (miss_matrix *ᵥ SHIFT_ONE_LABEL labels wrong_point shift) wrong_point
      = (miss_matrix *ᵥ labels) wrong_point + shift * (1 - leverage) := by
  unfold_named_pieces
  rw [shifting_one_label_moves_each_linear_score_by_the_shift_times_its_weight]
  simp [Matrix.sub_apply]

/-- **A model that fits every label has no miss to score.** With as many
features as points, or more, the fitted labels are the labels, and the miss is
zero whatever the labels are. This is why the middle and the right model need
another score. -/
theorem model_that_fits_every_label_has_no_miss_to_score
    (fitted_label_matrix : Matrix Points Points ℝ)
    (model_fits_every_label : fitted_label_matrix = 1)
    (labels : Points → ℝ) :
    let miss_matrix := 1 - fitted_label_matrix
    miss_matrix *ᵥ labels = 0 := by
  unfold_named_pieces
  rw [model_fits_every_label, sub_self, Matrix.zero_mulVec]

end LeftMiss

/-! ### A wrong label, or a correct label on a sharp curve -/

section WrongOrHard

/-- **A wrong label and a sharp curve give the same labels.** Take a true curve
and shift the label of one training point. There is another curve, equal to
the first at every other input and higher by the shift at that one input, whose
correct labels are exactly the same. -/
theorem a_wrong_label_and_a_sharp_curve_give_the_same_labels
    {Inputs Points : Type*} [DecidableEq Inputs] [DecidableEq Points]
    (true_curve : Inputs → ℝ)
    (input_of : Points → Inputs)
    (inputs_are_distinct : Function.Injective input_of)
    (wrong_point : Points)
    (shift : ℝ) :
    ∃ sharp_curve : Inputs → ℝ,
      sharp_curve (input_of wrong_point) = true_curve (input_of wrong_point) + shift
        ∧ (∀ input, input ≠ input_of wrong_point → sharp_curve input = true_curve input)
        ∧ (fun point => sharp_curve (input_of point))
            = SHIFT_ONE_LABEL (fun point => true_curve (input_of point)) wrong_point shift := by
  refine ⟨fun input => true_curve input + if input = input_of wrong_point then shift else 0,
    by simp, ?_, ?_⟩
  · intro input input_is_elsewhere
    simp [input_is_elsewhere]
  · funext point
    unfold SHIFT_ONE_LABEL
    by_cases same_point : point = wrong_point
    · simp [same_point]
    · have input_is_elsewhere : input_of point ≠ input_of wrong_point :=
        fun same_input => same_point (inputs_are_distinct same_input)
      simp [same_point, input_is_elsewhere]

/-- **No score of the labels alone tells the two apart.** Whatever is computed
from the training labels (a fitted model, a score, a flag) comes out the same
for the wrong label on the first curve and the correct labels of the sharp
curve. -/
theorem no_score_of_the_labels_alone_tells_a_wrong_label_from_a_sharp_curve
    {Inputs Points Result : Type*} [DecidableEq Inputs] [DecidableEq Points]
    (true_curve : Inputs → ℝ)
    (input_of : Points → Inputs)
    (inputs_are_distinct : Function.Injective input_of)
    (wrong_point : Points)
    (shift : ℝ)
    (score : (Points → ℝ) → Result) :
    ∃ sharp_curve : Inputs → ℝ,
      (∀ input, input ≠ input_of wrong_point → sharp_curve input = true_curve input)
        ∧ score (fun point => sharp_curve (input_of point))
            = score (SHIFT_ONE_LABEL (fun point => true_curve (input_of point))
                wrong_point shift) := by
  obtain ⟨sharp_curve, _, same_elsewhere, same_labels⟩ :=
    a_wrong_label_and_a_sharp_curve_give_the_same_labels true_curve input_of
      inputs_are_distinct wrong_point shift
  exact ⟨sharp_curve, same_elsewhere, by rw [same_labels]⟩

/-- **With a slope limit, two labels too far apart cannot both be nearly
right.** If the true curve has slope limit `slope_limit`, and two labels differ
by more than the limit allows over the distance between their inputs plus
twice the tolerance, then at least one of them is off by more than the
tolerance. -/
theorem two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right
    (true_curve : ℝ → ℝ)
    {slope_limit : ℝ}
    (curve_is_gentle :
      ∀ input other_input,
        |true_curve input - true_curve other_input| ≤ slope_limit * |input - other_input|)
    (input other_input label other_label tolerance : ℝ)
    (labels_are_too_far_apart :
      slope_limit * |input - other_input| + 2 * tolerance < |label - other_label|) :
    tolerance < |label - true_curve input|
      ∨ tolerance < |other_label - true_curve other_input| := by
  by_contra both_are_nearly_right
  push Not at both_are_nearly_right
  obtain ⟨label_is_near, other_label_is_near⟩ := both_are_nearly_right
  have labels_are_close :
      |label - other_label|
        ≤ |label - true_curve input| + |true_curve input - true_curve other_input|
          + |true_curve other_input - other_label| := by
    calc |label - other_label|
        = |(label - true_curve input) + (true_curve input - true_curve other_input)
            + (true_curve other_input - other_label)| := by
          congr 1
          ring
      _ ≤ |(label - true_curve input) + (true_curve input - true_curve other_input)|
            + |true_curve other_input - other_label| := abs_add_le _ _
      _ ≤ |label - true_curve input| + |true_curve input - true_curve other_input|
            + |true_curve other_input - other_label| := by
          linarith [abs_add_le (label - true_curve input)
            (true_curve input - true_curve other_input)]
  rw [abs_sub_comm (true_curve other_input) other_label] at labels_are_close
  linarith [curve_is_gentle input other_input]

/-- **A label that does not come back was wrong.** Label the same input a
second time. If the second label is within the tolerance of the truth and the
two labels differ by more than twice the tolerance, the first label was off by
more than the tolerance. -/
theorem label_that_does_not_come_back_was_wrong
    (truth first_label second_label tolerance : ℝ)
    (second_is_nearly_right : |second_label - truth| ≤ tolerance)
    (labels_disagree : 2 * tolerance < |first_label - second_label|) :
    tolerance < |first_label - truth| := by
  have triangle : |first_label - second_label|
      ≤ |first_label - truth| + |truth - second_label| := abs_sub_le _ _ _
  rw [abs_sub_comm truth second_label] at triangle
  linarith

end WrongOrHard

/-! ### Test samples and the three models -/

section TestSamples

/-- **Two models that disagree by more than twice the tolerance cannot both be
right.** -/
theorem models_that_disagree_by_more_than_twice_the_tolerance_cannot_both_be_right
    (left_prediction right_prediction test_label tolerance : ℝ)
    (models_disagree : 2 * tolerance < |left_prediction - right_prediction|) :
    ¬ (|left_prediction - test_label| ≤ tolerance
        ∧ |right_prediction - test_label| ≤ tolerance) := by
  rintro ⟨left_is_right, right_is_right⟩
  have triangle : |left_prediction - right_prediction|
      ≤ |left_prediction - test_label| + |test_label - right_prediction| := abs_sub_le _ _ _
  rw [abs_sub_comm test_label right_prediction] at triangle
  linarith

/-- A test sample is *at risk* when the left and the right model are right on
it (within the tolerance) and the middle model is not.
Python: `left_ok & right_ok & ~middle_ok`. -/
def IS_AT_RISK (left_prediction middle_prediction right_prediction test_label tolerance : ℝ) :
    Prop :=
  |left_prediction - test_label| ≤ tolerance
    ∧ |right_prediction - test_label| ≤ tolerance
    ∧ tolerance < |middle_prediction - test_label|

/-- **An at-risk test sample is never where left and right disagree.** At an
at-risk sample the left and the right model are within twice the tolerance of
each other, and the middle model is away from both. -/
theorem at_risk_test_sample_is_never_where_left_and_right_disagree
    {left_prediction middle_prediction right_prediction test_label tolerance : ℝ}
    (sample_is_at_risk :
      IS_AT_RISK left_prediction middle_prediction right_prediction test_label tolerance) :
    |left_prediction - right_prediction| ≤ 2 * tolerance
      ∧ 0 < |middle_prediction - left_prediction|
      ∧ 0 < |middle_prediction - right_prediction| := by
  obtain ⟨left_is_right, right_is_right, middle_is_wrong⟩ := sample_is_at_risk
  refine ⟨?_, ?_, ?_⟩
  · by_contra models_disagree
    push Not at models_disagree
    exact models_that_disagree_by_more_than_twice_the_tolerance_cannot_both_be_right
      left_prediction right_prediction test_label tolerance models_disagree
      ⟨left_is_right, right_is_right⟩
  · have triangle : |middle_prediction - test_label|
        ≤ |middle_prediction - left_prediction| + |left_prediction - test_label| :=
      abs_sub_le _ _ _
    linarith
  · have triangle : |middle_prediction - test_label|
        ≤ |middle_prediction - right_prediction| + |right_prediction - test_label| :=
      abs_sub_le _ _ _
    linarith

/-- **Away from the bump, a test sample is at risk in both stories or in
neither.** The wrong-label story and the sharp-curve story give the same three
models. Where the sharp curve equals the first curve, the test label is the
same too, so the sample's status is the same. -/
theorem at_risk_status_is_the_same_in_both_stories_away_from_the_bump
    (left_prediction middle_prediction right_prediction truth bump tolerance : ℝ)
    (test_input_is_outside_the_bump : bump = 0) :
    IS_AT_RISK left_prediction middle_prediction right_prediction truth tolerance
      ↔ IS_AT_RISK left_prediction middle_prediction right_prediction (truth + bump)
          tolerance := by
  rw [test_input_is_outside_the_bump, add_zero]

/-- **Inside the bump, no model is right in both stories.** Where the sharp
curve is higher than the first curve by more than twice the tolerance, a
prediction within the tolerance of one of them is not within the tolerance of
the other. So a test label there decides between the stories. -/
theorem no_model_is_right_in_both_stories_inside_the_bump
    (prediction truth bump tolerance : ℝ)
    (bump_is_tall : 2 * tolerance < |bump|) :
    ¬ (|prediction - truth| ≤ tolerance ∧ |prediction - (truth + bump)| ≤ tolerance) := by
  rintro ⟨right_without_the_bump, right_with_the_bump⟩
  have triangle : |bump| ≤ |prediction - truth| + |prediction - (truth + bump)| := by
    calc |bump| = |(prediction - truth) - (prediction - (truth + bump))| := by
          congr 1
          ring
      _ ≤ |prediction - truth| + |prediction - (truth + bump)| := abs_sub _ _
  linarith

end TestSamples

/-! ### Distillation -/

section Distillation

/-- **A student of a teacher that fits every label is trained on the noisy
labels.** If the teacher's answers at the training inputs are the noisy labels
themselves, training the student on the teacher's answers there is training
it on the noisy labels. -/
theorem student_of_a_teacher_that_fits_every_label_is_trained_on_the_noisy_labels
    {Inputs Points Model : Type*}
    (teacher : Inputs → ℝ)
    (input_of : Points → Inputs)
    (noisy_labels : Points → ℝ)
    (teacher_fits_every_label : ∀ point, teacher (input_of point) = noisy_labels point)
    (train : (Points → ℝ) → Model) :
    train (fun point => teacher (input_of point)) = train noisy_labels := by
  have same_labels : (fun point => teacher (input_of point)) = noisy_labels :=
    funext teacher_fits_every_label
  rw [same_labels]

variable {Points : Type*} [Fintype Points]

/-- **A student with the teacher's features copies the teacher.** At the
training inputs, a student that can fit whatever the teacher fits
(`student_matrix * teacher_matrix = teacher_matrix`) returns the teacher's
fitted labels unchanged, the fitted noise included. -/
theorem student_with_the_teachers_features_copies_the_teacher_at_the_training_inputs
    (teacher_matrix student_matrix : Matrix Points Points ℝ)
    (student_can_fit_what_the_teacher_fits : student_matrix * teacher_matrix = teacher_matrix)
    (labels : Points → ℝ) :
    student_matrix *ᵥ (teacher_matrix *ᵥ labels) = teacher_matrix *ᵥ labels := by
  rw [Matrix.mulVec_mulVec, student_can_fit_what_the_teacher_fits]

/-- **The student's fit never holds more than it was handed.** A least squares
student's fitted values (`student_matrix` symmetric, and fitting twice is
fitting once) have a sum of squares at most that of what it was trained on. In
particular the student's share of the teacher's noise is at most the teacher's
noise at the inputs the student was trained on. -/
theorem student_fit_never_holds_more_than_it_was_handed
    (student_matrix : Matrix Points Points ℝ)
    (matrix_is_symmetric : student_matrixᵀ = student_matrix)
    (fitting_twice_is_fitting_once_here : student_matrix * student_matrix = student_matrix)
    (handed : Points → ℝ) :
    ∑ point, (student_matrix *ᵥ handed) point ^ 2 ≤ ∑ point, handed point ^ 2 := by
  -- The fit and what is left over are at right angles.
  have fit_against_fit_is_fit_against_handed :
      (student_matrix *ᵥ handed) ⬝ᵥ (student_matrix *ᵥ handed)
        = (student_matrix *ᵥ handed) ⬝ᵥ handed := by
    rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, matrix_is_symmetric,
      Matrix.mulVec_mulVec, fitting_twice_is_fitting_once_here]
  have left_over_is_not_negative :
      0 ≤ ∑ point, (handed point - (student_matrix *ᵥ handed) point) ^ 2 :=
    Finset.sum_nonneg fun point _ => sq_nonneg _
  have left_over_expanded :
      ∑ point, (handed point - (student_matrix *ᵥ handed) point) ^ 2
        = ∑ point, handed point ^ 2
          - 2 * ((student_matrix *ᵥ handed) ⬝ᵥ handed)
          + (student_matrix *ᵥ handed) ⬝ᵥ (student_matrix *ᵥ handed) := by
    simp only [dotProduct, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun point _ => ?_
    ring
  have fit_sum_of_squares :
      ∑ point, (student_matrix *ᵥ handed) point ^ 2
        = (student_matrix *ᵥ handed) ⬝ᵥ (student_matrix *ᵥ handed) := by
    simp only [dotProduct]
    refine Finset.sum_congr rfl fun point _ => ?_
    ring
  rw [left_over_expanded, ← fit_against_fit_is_fit_against_handed] at left_over_is_not_negative
  rw [fit_sum_of_squares]
  linarith

end Distillation

end SquigglyLine
