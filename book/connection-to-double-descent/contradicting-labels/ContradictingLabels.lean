/-
Contradicting labels: the same input with two different labels.

A model gives one output for one input, so it cannot fit both labels. This file
says what is left. With a squared loss the loss on a data set with repeated
inputs is the loss against the mean label of each input, plus a part that no
model changes: the spread of the labels inside each input. With cross-entropy
the best probability is the share of each label, and the floor is finite, where
a label that is never contradicted has no best probability at all. When the two
copies are moved a gap apart, the model can fit both only with a slope of the
difference of the labels over the gap, and with a smaller slope limit it pays
half the square of what the slope cannot cover.

The plain English of every proof here is in
`book/connection-to-double-descent/contradicting-labels/README.md`.

Theorems:

* `labels_minus_their_mean_add_up_to_zero_inside_an_input`: what a mean is, used
  in the split.
* `two_labels_a_distance_apart_cost_half_the_square_of_the_shortfall_in_any_dimension`:
  the two copies moved apart, for inputs in any metric space and vector outputs.
* `cross_entropy_of_many_classes_is_least_at_the_share_of_each_class`:
  cross-entropy with any number of classes.

* `loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread`,
  `no_model_has_a_loss_below_the_spread_inside_the_inputs`,
  `loss_equals_the_spread_exactly_when_the_model_gives_the_mean_label`,
  `models_are_ordered_by_their_loss_against_the_mean_labels`,
  `no_model_fits_every_label_when_one_input_has_two_labels`: a whole data set.
* `swapping_the_labels_of_two_points_at_one_input_changes_no_models_loss`,
  `the_label_with_fewer_copies_is_farther_from_the_mean_label`: which of the
  two labels is the wrong one.
* `two_labels_at_one_input_cost_twice_the_miss_of_the_mean_plus_half_their_squared_gap`,
  `at_the_mean_label_the_gradients_of_the_samples_cancel_and_do_not_vanish`: one
  input with two labels.
* `cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label`,
  `one_yes_and_one_no_cost_at_least_two_log_two`,
  `a_label_that_is_never_contradicted_has_no_best_probability`,
  `a_smoothed_label_has_a_best_probability_of_one_minus_the_smoothing`:
  cross-entropy.
* `absolute_loss_of_two_labels_is_at_least_their_gap`,
  `with_the_absolute_loss_the_label_with_more_copies_is_a_best_answer`: a loss
  that the label with fewer copies cannot pull.
* `two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover`,
  `splitting_the_shortfall_reaches_that_cost`,
  `fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap`,
  `fitting_two_labels_needs_travel_of_their_difference_over_the_feature_distance`:
  the two copies moved apart.
* `an_extra_input_that_differs_lets_a_model_fit_both_labels`: what the data set
  lacks is something that tells the two copies apart. Give each point one more
  number, such as a number made from the page the answer came from. If the two
  numbers differ, the line through the two points fits both labels, with the
  slope of the theorem above.
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style
import «the-squiggly-line-theorem».«two-distances».Defs
import «fundamentals-batches-small-steps-and-budgets».«compute-budget».CodeLength

namespace SquigglyLine

namespace ContradictingLabels

/-! ## A data set in which inputs repeat -/

section RepeatedInputs

variable {Points Inputs : Type*} [Fintype Points] [DecidableEq Inputs]

/-- The mean of the labels that the data set gives at one input. An input that
no point has gets the mean 0. Python: `labels[input_of == input].mean()`. -/
noncomputable def GET_MEAN_LABEL
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (input : Inputs) : ℝ :=
  let points_here := Finset.univ.filter (fun point => input_of point = input)
  (∑ point ∈ points_here, labels point) / points_here.card

/-- The squared loss of a model on the data set. The model gives one output for
one input, whatever label came with it.
Python: `((model(inputs) - labels) ** 2).sum()`. -/
def GET_SQUARED_LOSS
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs) : ℝ :=
  ∑ point, (model (input_of point) - labels point) ^ 2

/-- The loss against the mean labels: every point counts, so an input that
occurs twice counts twice.
Python: `((model(inputs) - mean_labels) ** 2).sum()`. -/
noncomputable def GET_LOSS_AGAINST_MEAN_LABELS
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs) : ℝ :=
  ∑ point, (model (input_of point) - GET_MEAN_LABEL input_of labels (input_of point)) ^ 2

/-- The spread of the labels inside the inputs: how far each label is from the
mean label of its own input, squared and added up.
Python: `((labels - mean_labels) ** 2).sum()`. -/
noncomputable def GET_SPREAD_INSIDE_INPUTS
    (input_of : Points → Inputs)
    (labels : Points → ℝ) : ℝ :=
  ∑ point, (labels point - GET_MEAN_LABEL input_of labels (input_of point)) ^ 2

/-- Inside one input the labels' distances from their mean add up to zero. -/
theorem labels_minus_their_mean_add_up_to_zero_inside_an_input
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (input : Inputs) :
    let points_here := Finset.univ.filter (fun point => input_of point = input)
    let distances_added_up :=
      ∑ point ∈ points_here, (GET_MEAN_LABEL input_of labels input - labels point)
    distances_added_up = 0 := by
  intro points_here distances_added_up
  show ∑ point ∈ points_here, (GET_MEAN_LABEL input_of labels input - labels point) = 0
  rw [Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul]
  by_cases no_point_here : points_here.card = 0
  · have is_empty : points_here = ∅ := Finset.card_eq_zero.mp no_point_here
    simp [is_empty]
  · have count_ne_zero : (points_here.card : ℝ) ≠ 0 := by exact_mod_cast no_point_here
    have mean_times_count :
        (points_here.card : ℝ) * GET_MEAN_LABEL input_of labels input
          = ∑ point ∈ points_here, labels point := by
      show (points_here.card : ℝ) * ((∑ point ∈ points_here, labels point) / points_here.card)
          = ∑ point ∈ points_here, labels point
      field_simp
    rw [mean_times_count, sub_self]

/-- **The split.** The loss of any model on a data set with repeated inputs is
its loss against the mean labels plus the spread inside the inputs. The model is
in the first part only. -/
theorem loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread
    [Fintype Inputs]
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs) :
    let loss              := GET_SQUARED_LOSS input_of labels model
    let loss_against_mean := GET_LOSS_AGAINST_MEAN_LABELS input_of labels model
    let spread            := GET_SPREAD_INSIDE_INPUTS input_of labels
    loss = loss_against_mean + spread := by
  intro loss loss_against_mean spread
  set mean_label := GET_MEAN_LABEL input_of labels with mean_label_def
  -- the cross term is zero: add it up input by input
  have cross_term_is_zero :
      ∑ point, (model (input_of point) - mean_label (input_of point))
        * (mean_label (input_of point) - labels point) = 0 := by
    rw [← Finset.sum_fiberwise (s := Finset.univ) (g := input_of)]
    apply Finset.sum_eq_zero
    intro input _
    have same_input :
        ∀ point ∈ Finset.univ.filter (fun point => input_of point = input),
          (model (input_of point) - mean_label (input_of point))
              * (mean_label (input_of point) - labels point)
            = (model input - mean_label input) * (mean_label input - labels point) := by
      intro point point_is_here
      rw [(Finset.mem_filter.mp point_is_here).2]
    rw [Finset.sum_congr rfl same_input, ← Finset.mul_sum,
      labels_minus_their_mean_add_up_to_zero_inside_an_input input_of labels input, mul_zero]
  have square_splits :
      ∀ point,
        (model (input_of point) - labels point) ^ 2
          = (model (input_of point) - mean_label (input_of point)) ^ 2
            + (labels point - mean_label (input_of point)) ^ 2
            + 2 * ((model (input_of point) - mean_label (input_of point))
                * (mean_label (input_of point) - labels point)) := by
    intro point
    ring
  show GET_SQUARED_LOSS input_of labels model
      = GET_LOSS_AGAINST_MEAN_LABELS input_of labels model + GET_SPREAD_INSIDE_INPUTS input_of labels
  unfold GET_SQUARED_LOSS GET_LOSS_AGAINST_MEAN_LABELS GET_SPREAD_INSIDE_INPUTS
  rw [Finset.sum_congr rfl (fun point _ => square_splits point), Finset.sum_add_distrib,
    Finset.sum_add_distrib, ← Finset.mul_sum, cross_term_is_zero, mul_zero, add_zero]

/-- No model has a loss below the spread inside the inputs. -/
theorem no_model_has_a_loss_below_the_spread_inside_the_inputs
    [Fintype Inputs]
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs) :
    let spread := GET_SPREAD_INSIDE_INPUTS input_of labels
    let loss   := GET_SQUARED_LOSS input_of labels model
    spread ≤ loss := by
  unfold_named_pieces
  have split :=
    loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread input_of labels model
  have loss_against_mean_is_not_negative :
      0 ≤ GET_LOSS_AGAINST_MEAN_LABELS input_of labels model :=
    Finset.sum_nonneg (fun point _ => sq_nonneg _)
  simp only at split
  linarith

/-- The loss is exactly the spread when the model gives the mean label at every
input of the data set, and only then. -/
theorem loss_equals_the_spread_exactly_when_the_model_gives_the_mean_label
    [Fintype Inputs]
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs) :
    let loss   := GET_SQUARED_LOSS input_of labels model
    let spread := GET_SPREAD_INSIDE_INPUTS input_of labels
    let loss_is_the_spread := loss = spread
    let model_gives_the_mean_label :=
      ∀ point, model (input_of point) = GET_MEAN_LABEL input_of labels (input_of point)
    loss_is_the_spread ↔ model_gives_the_mean_label := by
  unfold_named_pieces
  have split :=
    loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread input_of labels model
  simp only at split
  rw [split]
  constructor
  · intro loss_is_spread
    have loss_against_mean_is_zero : GET_LOSS_AGAINST_MEAN_LABELS input_of labels model = 0 := by
      linarith
    unfold GET_LOSS_AGAINST_MEAN_LABELS at loss_against_mean_is_zero
    have each_term_is_zero :=
      (Finset.sum_eq_zero_iff_of_nonneg (fun point _ => sq_nonneg _)).mp loss_against_mean_is_zero
    intro point
    have term_is_zero := each_term_is_zero point (Finset.mem_univ point)
    exact sub_eq_zero.mp ((pow_eq_zero_iff (two_ne_zero)).mp term_is_zero)
  · intro model_gives_mean
    have loss_against_mean_is_zero : GET_LOSS_AGAINST_MEAN_LABELS input_of labels model = 0 := by
      unfold GET_LOSS_AGAINST_MEAN_LABELS
      apply Finset.sum_eq_zero
      intro point _
      rw [model_gives_mean point, sub_self]
      ring
    rw [loss_against_mean_is_zero, zero_add]

/-- Two models differ in loss by exactly what they differ against the mean
labels, so the raw labels and the mean labels put any two models in the same
order. -/
theorem models_are_ordered_by_their_loss_against_the_mean_labels
    [Fintype Inputs]
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs)
    (other_model : Model Inputs) :
    let loss                    := GET_SQUARED_LOSS input_of labels model
    let other_loss              := GET_SQUARED_LOSS input_of labels other_model
    let loss_against_mean       := GET_LOSS_AGAINST_MEAN_LABELS input_of labels model
    let other_loss_against_mean := GET_LOSS_AGAINST_MEAN_LABELS input_of labels other_model
    loss - other_loss = loss_against_mean - other_loss_against_mean := by
  unfold_named_pieces
  have split :=
    loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread input_of labels model
  have other_split :=
    loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread input_of labels
      other_model
  simp only at split other_split
  linarith

omit [DecidableEq Inputs] in
/-- When one input has two different labels, every model has a loss above zero:
no model, of any size, fits every label. -/
theorem no_model_fits_every_label_when_one_input_has_two_labels
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs)
    {point other_point : Points}
    (same_input : input_of point = input_of other_point)
    (different_labels : labels point ≠ labels other_point) :
    let loss := GET_SQUARED_LOSS input_of labels model
    0 < loss := by
  unfold_named_pieces
  unfold GET_SQUARED_LOSS
  by_contra loss_is_not_positive
  have loss_is_zero :
      ∑ point, (model (input_of point) - labels point) ^ 2 = 0 :=
    le_antisymm (not_lt.mp loss_is_not_positive) (Finset.sum_nonneg (fun point _ => sq_nonneg _))
  have each_term_is_zero :=
    (Finset.sum_eq_zero_iff_of_nonneg (fun point _ => sq_nonneg _)).mp loss_is_zero
  have fits_point : model (input_of point) = labels point :=
    sub_eq_zero.mp ((pow_eq_zero_iff (two_ne_zero)).mp (each_term_is_zero point (Finset.mem_univ _)))
  have fits_other_point : model (input_of other_point) = labels other_point :=
    sub_eq_zero.mp
      ((pow_eq_zero_iff (two_ne_zero)).mp (each_term_is_zero other_point (Finset.mem_univ _)))
  rw [same_input] at fits_point
  exact different_labels (fits_point.symm.trans fits_other_point)

omit [DecidableEq Inputs] in
/-- Swap the labels of two points that have the same input. The loss of every
model stays the same. So nothing computed from losses says which of the two
labels is the wrong one. -/
theorem swapping_the_labels_of_two_points_at_one_input_changes_no_models_loss
    [DecidableEq Points]
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs)
    {point other_point : Points}
    (same_input : input_of point = input_of other_point) :
    let swapped_labels := fun any_point => labels (Equiv.swap point other_point any_point)
    let loss_after_the_swap := GET_SQUARED_LOSS input_of swapped_labels model
    let loss_before         := GET_SQUARED_LOSS input_of labels model
    loss_after_the_swap = loss_before := by
  intro swapped_labels loss_after_the_swap loss_before
  show GET_SQUARED_LOSS input_of swapped_labels model = GET_SQUARED_LOSS input_of labels model
  unfold GET_SQUARED_LOSS
  apply Fintype.sum_equiv (Equiv.swap point other_point)
  intro any_point
  have input_is_kept :
      input_of (Equiv.swap point other_point any_point) = input_of any_point := by
    by_cases is_point : any_point = point
    · rw [is_point, Equiv.swap_apply_left]
      exact same_input.symm
    · by_cases is_other_point : any_point = other_point
      · rw [is_other_point, Equiv.swap_apply_right]
        exact same_input
      · rw [Equiv.swap_apply_of_ne_of_ne is_point is_other_point]
  show (model (input_of any_point) - labels (Equiv.swap point other_point any_point)) ^ 2
      = (model (input_of (Equiv.swap point other_point any_point))
          - labels (Equiv.swap point other_point any_point)) ^ 2
  rw [input_is_kept]

end RepeatedInputs

/-! ## Which of the two labels is the wrong one -/

/-- One input has `copies` points with one label and `other_copies` points with
another. Each label is as far from the mean label as the share of the *other*
label, times the gap between them. So the label with fewer copies is the one
farther from the mean, and with equal copies both are equally far. -/
theorem the_label_with_fewer_copies_is_farther_from_the_mean_label
    {label other_label copies other_copies : ℝ}
    (copies_pos : 0 < copies)
    (other_copies_pos : 0 < other_copies) :
    let mean_label := (copies * label + other_copies * other_label) / (copies + other_copies)
    let share       := copies / (copies + other_copies)
    let other_share := other_copies / (copies + other_copies)
    let label_is_as_far_as_the_other_share :=
      |label - mean_label| = other_share * |label - other_label|
    let other_label_is_as_far_as_its_other_share :=
      |other_label - mean_label| = share * |label - other_label|
    label_is_as_far_as_the_other_share ∧ other_label_is_as_far_as_its_other_share := by
  intro mean_label share other_share first_distance second_distance
  have total_pos : 0 < copies + other_copies := by linarith
  have label_minus_mean : label - mean_label = other_share * (label - other_label) := by
    show label - (copies * label + other_copies * other_label) / (copies + other_copies)
        = other_copies / (copies + other_copies) * (label - other_label)
    field_simp
    ring
  have other_label_minus_mean : other_label - mean_label = share * (other_label - label) := by
    show other_label - (copies * label + other_copies * other_label) / (copies + other_copies)
        = copies / (copies + other_copies) * (other_label - label)
    field_simp
    ring
  refine ⟨?_, ?_⟩
  · show |label - mean_label| = other_share * |label - other_label|
    rw [label_minus_mean, abs_mul, abs_of_pos (div_pos other_copies_pos total_pos)]
  · show |other_label - mean_label| = share * |label - other_label|
    rw [other_label_minus_mean, abs_mul, abs_of_pos (div_pos copies_pos total_pos),
      abs_sub_comm]

/-! ## One input with two labels -/

/-- The loss of one output against two labels at the same input: twice the miss
of their mean, plus half their squared gap. -/
theorem two_labels_at_one_input_cost_twice_the_miss_of_the_mean_plus_half_their_squared_gap
    (output label other_label : ℝ) :
    let mean_label := (label + other_label) / 2
    let loss       := (output - label) ^ 2 + (output - other_label) ^ 2
    let split_loss :=                                  -- two samples, so twice the miss
      2 * (output - mean_label) ^ 2 + (label - other_label) ^ 2 / 2
    loss = split_loss := by
  intro mean_label loss split_loss
  show (output - label) ^ 2 + (output - other_label) ^ 2
      = 2 * (output - (label + other_label) / 2) ^ 2 + (label - other_label) ^ 2 / 2
  ring

/-- At the mean label the gradients of the two samples add up to zero, and each
has the size of the gap between the labels. The loss has stopped falling and
each single sample still pulls. -/
theorem at_the_mean_label_the_gradients_of_the_samples_cancel_and_do_not_vanish
    (label other_label : ℝ) :
    let mean_label     := (label + other_label) / 2
    -- the derivative of `(output - label) ^ 2` by the output, at the mean label
    let gradient       := 2 * (mean_label - label)
    let other_gradient := 2 * (mean_label - other_label)
    let they_cancel           := gradient + other_gradient = 0
    let first_has_the_gap     := |gradient| = |label - other_label|
    let second_has_the_gap    := |other_gradient| = |label - other_label|
    they_cancel ∧ first_has_the_gap ∧ second_has_the_gap := by
  intro mean_label gradient other_gradient cancel first_gap second_gap
  show gradient + other_gradient = 0
    ∧ |gradient| = |label - other_label| ∧ |other_gradient| = |label - other_label|
  have gradient_is_the_gap : gradient = other_label - label := by
    show 2 * ((label + other_label) / 2 - label) = other_label - label
    ring
  have other_gradient_is_the_gap : other_gradient = label - other_label := by
    show 2 * ((label + other_label) / 2 - other_label) = label - other_label
    ring
  refine ⟨by rw [gradient_is_the_gap, other_gradient_is_the_gap]; ring, ?_, ?_⟩
  · rw [gradient_is_the_gap, abs_sub_comm]
  · rw [other_gradient_is_the_gap]

/-! ## Cross-entropy -/

/-- The cross-entropy of a probability of "yes" against `yes_count` labels that
say yes and `no_count` labels that say no, all at one input.
Python: `-(yes_count * log(p)) - no_count * log(1 - p)`. -/
noncomputable def GET_CROSS_ENTROPY
    (yes_count no_count : ℝ)
    (probability : ℝ) : ℝ :=
  -(yes_count * Real.log probability) - no_count * Real.log (1 - probability)

/-- The cross-entropy of contradicting labels is least at the share of the
labels that say yes. -/
theorem cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label
    {yes_count no_count probability : ℝ}
    (some_say_yes : 0 < yes_count)
    (some_say_no : 0 < no_count)
    (probability_pos : 0 < probability)
    (probability_below_one : probability < 1) :
    let share               := yes_count / (yes_count + no_count)
    let loss_at_the_share   := GET_CROSS_ENTROPY yes_count no_count share
    let loss_of_the_model   := GET_CROSS_ENTROPY yes_count no_count probability
    loss_at_the_share ≤ loss_of_the_model := by
  intro share loss_at_the_share loss_of_the_model
  show GET_CROSS_ENTROPY yes_count no_count share
    ≤ GET_CROSS_ENTROPY yes_count no_count probability
  have total_pos : 0 < yes_count + no_count := by linarith
  have share_pos : 0 < share := div_pos some_say_yes total_pos
  have rest_is : 1 - share = no_count / (yes_count + no_count) := by
    show 1 - yes_count / (yes_count + no_count) = no_count / (yes_count + no_count)
    field_simp
    ring
  have rest_pos : 0 < 1 - share := by
    rw [rest_is]
    exact div_pos some_say_no total_pos
  have rest_of_probability_pos : 0 < 1 - probability := by linarith
  -- the logarithm of a ratio is at most the ratio minus one
  have yes_part :
      Real.log probability - Real.log share ≤ probability / share - 1 := by
    rw [← Real.log_div probability_pos.ne' share_pos.ne']
    exact Real.log_le_sub_one_of_pos (div_pos probability_pos share_pos)
  have no_part :
      Real.log (1 - probability) - Real.log (1 - share)
        ≤ (1 - probability) / (1 - share) - 1 := by
    rw [← Real.log_div rest_of_probability_pos.ne' rest_pos.ne']
    exact Real.log_le_sub_one_of_pos (div_pos rest_of_probability_pos rest_pos)
  have yes_scaled :
      yes_count * (Real.log probability - Real.log share)
        ≤ yes_count * (probability / share - 1) :=
    mul_le_mul_of_nonneg_left yes_part some_say_yes.le
  have no_scaled :
      no_count * (Real.log (1 - probability) - Real.log (1 - share))
        ≤ no_count * ((1 - probability) / (1 - share) - 1) :=
    mul_le_mul_of_nonneg_left no_part some_say_no.le
  have yes_ratio : yes_count * (probability / share - 1)
      = probability * (yes_count + no_count) - yes_count := by
    show yes_count * (probability / (yes_count / (yes_count + no_count)) - 1)
      = probability * (yes_count + no_count) - yes_count
    field_simp
  have no_ratio : no_count * ((1 - probability) / (1 - share) - 1)
      = (1 - probability) * (yes_count + no_count) - no_count := by
    rw [rest_is]
    field_simp
  unfold GET_CROSS_ENTROPY
  rw [yes_ratio] at yes_scaled
  rw [no_ratio] at no_scaled
  nlinarith [yes_scaled, no_scaled]

/-- One label that says yes and one that says no, at one input: the
cross-entropy is at least `2 log 2`, whatever probability the model gives. -/
theorem one_yes_and_one_no_cost_at_least_two_log_two
    {probability : ℝ}
    (probability_pos : 0 < probability)
    (probability_below_one : probability < 1) :
    let floor := 2 * Real.log 2                     -- each of the two labels costs log 2
    let loss  := GET_CROSS_ENTROPY 1 1 probability
    floor ≤ loss := by
  unfold_named_pieces
  have least_at_the_share :=
    cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label
      (yes_count := 1) (no_count := 1) one_pos one_pos probability_pos probability_below_one
  have cost_at_one_half : GET_CROSS_ENTROPY 1 1 ((1 : ℝ) / (1 + 1)) = 2 * Real.log 2 := by
    unfold GET_CROSS_ENTROPY
    have rest_is_half : (1 : ℝ) - 1 / (1 + 1) = 1 / (1 + 1) := by norm_num
    have log_of_half : Real.log ((1 : ℝ) / (1 + 1)) = -Real.log 2 := by
      rw [one_add_one_eq_two, one_div, Real.log_inv]
    rw [rest_is_half, log_of_half]
    ring
  simp only at least_at_the_share
  linarith

/-- A label that is never contradicted has no best probability: whatever the
model gives, a probability nearer to one costs less. Contradicting labels give
the loss a floor that is reached; a clean label gives none. -/
theorem a_label_that_is_never_contradicted_has_no_best_probability
    {probability : ℝ}
    (probability_pos : 0 < probability)
    (probability_below_one : probability < 1) :
    ∃ better_probability,
      let is_nearer_to_one := probability < better_probability ∧ better_probability < 1
      let costs_less       := -Real.log better_probability < -Real.log probability
      is_nearer_to_one ∧ costs_less := by
  suffices plain : ∃ better_probability,
      (probability < better_probability ∧ better_probability < 1)
        ∧ -Real.log better_probability < -Real.log probability from plain
  refine ⟨(probability + 1) / 2, ⟨by linarith, by linarith⟩, ?_⟩
  have log_is_larger : Real.log probability < Real.log ((probability + 1) / 2) :=
    Real.log_lt_log probability_pos (by linarith)
  linarith

/-- Label smoothing gives every label a small contradiction on purpose: a share
`smoothing` of the label says no. The best probability is then one minus the
smoothing, so the loss has a floor that is reached. -/
theorem a_smoothed_label_has_a_best_probability_of_one_minus_the_smoothing
    {smoothing probability : ℝ}
    (smoothing_pos : 0 < smoothing)
    (smoothing_below_one : smoothing < 1)
    (probability_pos : 0 < probability)
    (probability_below_one : probability < 1) :
    let yes_weight           := 1 - smoothing
    let loss_at_the_smoothed := GET_CROSS_ENTROPY yes_weight smoothing yes_weight
    let loss_of_the_model    := GET_CROSS_ENTROPY yes_weight smoothing probability
    loss_at_the_smoothed ≤ loss_of_the_model := by
  unfold_named_pieces
  have least_at_the_share :=
    cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label
      (yes_count := 1 - smoothing) (no_count := smoothing)
      (by linarith) smoothing_pos probability_pos probability_below_one
  have share_is : (1 - smoothing) / (1 - smoothing + smoothing) = 1 - smoothing := by
    rw [sub_add_cancel, div_one]
  simp only at least_at_the_share
  rw [share_is] at least_at_the_share
  exact least_at_the_share

/-! ## A loss that the label with fewer copies cannot pull -/

/-- With the absolute loss, two labels at one input cost at least their gap,
whatever the model answers. -/
theorem absolute_loss_of_two_labels_is_at_least_their_gap
    (output label other_label : ℝ) :
    let gap  := |label - other_label|
    let loss := |output - label| + |output - other_label|
    gap ≤ loss := by
  unfold_named_pieces
  have path : label - other_label = -(output - label) + (output - other_label) := by ring
  calc |label - other_label|
      = |-(output - label) + (output - other_label)| := by rw [← path]
    _ ≤ |-(output - label)| + |output - other_label| := abs_add_le _ _
    _ = |output - label| + |output - other_label| := by rw [abs_neg]

/-- With the absolute loss, the label with more copies is a best answer: no
other answer costs less. The label with fewer copies does not pull the answer
towards itself, where with the squared loss it pulls by its share. -/
theorem with_the_absolute_loss_the_label_with_more_copies_is_a_best_answer
    {label other_label copies other_copies : ℝ}
    (other_copies_not_negative : 0 ≤ other_copies)
    (more_copies : other_copies ≤ copies)
    (output : ℝ) :
    let loss_at := fun answer : ℝ =>
      copies * |answer - label| + other_copies * |answer - other_label|
    loss_at label ≤ loss_at output := by
  intro loss_at
  show copies * |label - label| + other_copies * |label - other_label|
      ≤ copies * |output - label| + other_copies * |output - other_label|
  rw [sub_self, abs_zero, mul_zero, zero_add]
  have gap_is_covered :
      other_copies * |label - other_label|
        ≤ other_copies * (|output - label| + |output - other_label|) :=
    mul_le_mul_of_nonneg_left
      (absolute_loss_of_two_labels_is_at_least_their_gap output label other_label)
      other_copies_not_negative
  have more_copies_cost_more :
      other_copies * |output - label| ≤ copies * |output - label| :=
    mul_le_mul_of_nonneg_right more_copies (abs_nonneg _)
  rw [mul_add] at gap_is_covered
  linarith

/-! ## The two copies moved apart -/

/-- Two labels at inputs a gap apart, and a model whose outputs at the two
inputs differ by at most the slope limit times the gap. The model pays at least
half the square of the shortfall: the part of the difference of the labels that
the slope cannot cover. -/
theorem two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover
    {output other_output label other_label slope_limit gap : ℝ}
    (outputs_obey_the_slope_limit : |output - other_output| ≤ slope_limit * gap) :
    let shortfall := |label - other_label| - slope_limit * gap
    0 ≤ shortfall →
      shortfall ^ 2 / 2 ≤ (output - label) ^ 2 + (other_output - other_label) ^ 2 := by
  intro shortfall shortfall_is_not_negative
  -- go from one label to the other through the two outputs
  have labels_differ_by_at_most :
      |label - other_label|
        ≤ |output - label| + |output - other_output| + |other_output - other_label| := by
    have path : label - other_label
        = -(output - label) + (output - other_output) + (other_output - other_label) := by ring
    calc |label - other_label|
        = |-(output - label) + (output - other_output) + (other_output - other_label)| := by
          rw [← path]
      _ ≤ |-(output - label) + (output - other_output)| + |other_output - other_label| :=
          abs_add_le _ _
      _ ≤ |-(output - label)| + |output - other_output| + |other_output - other_label| := by
          gcongr
          exact abs_add_le _ _
      _ = |output - label| + |output - other_output| + |other_output - other_label| := by
          rw [abs_neg]
  have shortfall_is_at_most_the_two_misses :
      shortfall ≤ |output - label| + |other_output - other_label| := by
    show |label - other_label| - slope_limit * gap ≤ |output - label| + |other_output - other_label|
    linarith
  have misses_are_not_negative :
      0 ≤ |output - label| + |other_output - other_label| := by positivity
  have squares_of_the_misses :
      (output - label) ^ 2 + (other_output - other_label) ^ 2
        = |output - label| ^ 2 + |other_output - other_label| ^ 2 := by
    rw [sq_abs, sq_abs]
  rw [squares_of_the_misses]
  nlinarith [sq_nonneg (|output - label| - |other_output - other_label|),
    mul_self_le_mul_self shortfall_is_not_negative shortfall_is_at_most_the_two_misses]

/-- That cost is reached: move each output half the shortfall towards the other
label. (Stated with the smaller label first; the other order is the same with
the names swapped.) -/
theorem splitting_the_shortfall_reaches_that_cost
    {label other_label slope_limit gap : ℝ}
    (smaller_label_first : label ≤ other_label)
    (slope_times_gap_is_not_negative : 0 ≤ slope_limit * gap) :
    let shortfall    := |label - other_label| - slope_limit * gap
    let output       := label + shortfall / 2
    let other_output := other_label - shortfall / 2
    let obeys_the_slope_limit := |output - other_output| ≤ slope_limit * gap
    let cost := (output - label) ^ 2 + (other_output - other_label) ^ 2
    let cost_is_the_floor := cost = shortfall ^ 2 / 2
    obeys_the_slope_limit ∧ cost_is_the_floor := by
  intro shortfall output other_output obeys cost cost_is_floor
  show |output - other_output| ≤ slope_limit * gap
    ∧ (output - label) ^ 2 + (other_output - other_label) ^ 2 = shortfall ^ 2 / 2
  have difference_of_labels : |label - other_label| = other_label - label := by
    rw [abs_sub_comm]
    exact abs_of_nonneg (by linarith)
  have shortfall_is : shortfall = other_label - label - slope_limit * gap := by
    show |label - other_label| - slope_limit * gap = other_label - label - slope_limit * gap
    rw [difference_of_labels]
  have outputs_differ_by : output - other_output = -(slope_limit * gap) := by
    show label + shortfall / 2 - (other_label - shortfall / 2) = -(slope_limit * gap)
    rw [shortfall_is]
    ring
  refine ⟨?_, ?_⟩
  · rw [outputs_differ_by, abs_neg, abs_of_nonneg slope_times_gap_is_not_negative]
  · show (label + shortfall / 2 - label) ^ 2 + (other_label - shortfall / 2 - other_label) ^ 2
        = shortfall ^ 2 / 2
    ring

/-- A model that fits both labels needs a slope of at least the difference of
the labels over the gap. As the gap goes to zero that slope has no limit: the
contradiction is the demand for a vertical line. -/
theorem fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap
    {label other_label slope_limit gap : ℝ}
    (gap_pos : 0 < gap)
    (outputs_obey_the_slope_limit : |label - other_label| ≤ slope_limit * gap) :
    let needed_slope := |label - other_label| / gap
    needed_slope ≤ slope_limit := by
  unfold_named_pieces
  rw [div_le_iff₀ gap_pos]
  exact outputs_obey_the_slope_limit

/-- A model that is linear in its weights, `weights · features`. If it fits two
labels, its weights are at least as long as the difference of the labels over
the distance between the two feature vectors. As two inputs with different
labels come together, the weights that fit both grow without limit. -/
theorem fitting_two_labels_needs_travel_of_their_difference_over_the_feature_distance
    {Features : Type*} [NormedAddCommGroup Features] [InnerProductSpace ℝ Features]
    (weights features other_features : Features)
    {label other_label : ℝ}
    (fits_label : inner ℝ weights features = label)
    (fits_other_label : inner ℝ weights other_features = other_label) :
    let label_gap        := |label - other_label|
    let feature_distance := ‖features - other_features‖
    label_gap ≤ ‖weights‖ * feature_distance := by
  unfold_named_pieces
  rw [← fits_label, ← fits_other_label, ← inner_sub_right]
  exact abs_real_inner_le_norm weights (features - other_features)

/-! ## More than one input dimension, and outputs that are vectors -/

/-- The bound of the two copies moved apart, for inputs from any space with a
distance and for outputs that are vectors, such as one score per class. The gap
is the distance between the two inputs, in the distance in which the slope limit
is measured. -/
theorem two_labels_a_distance_apart_cost_half_the_square_of_the_shortfall_in_any_dimension
    {Inputs Outputs : Type*}
    [PseudoMetricSpace Inputs]
    [SeminormedAddCommGroup Outputs]
    (model : Inputs → Outputs)
    (slope_limit : NNReal)
    (slope_is_bounded : LipschitzWith slope_limit model)
    (input other_input : Inputs)
    (label other_label : Outputs) :
    let shortfall  := ‖label - other_label‖ - slope_limit * dist input other_input
    let miss       := ‖model input - label‖
    let other_miss := ‖model other_input - other_label‖
    let there_is_a_shortfall := 0 ≤ shortfall
    let cost_is_at_least_half_its_square := shortfall ^ 2 / 2 ≤ miss ^ 2 + other_miss ^ 2
    there_is_a_shortfall → cost_is_at_least_half_its_square := by
  intro shortfall miss other_miss there_is_a_shortfall cost_bound shortfall_is_not_negative
  show shortfall ^ 2 / 2 ≤ miss ^ 2 + other_miss ^ 2
  have outputs_are_close :
      ‖model input - model other_input‖ ≤ slope_limit * dist input other_input := by
    rw [← dist_eq_norm]
    exact slope_is_bounded.dist_le_mul input other_input
  -- go from one label to the other through the two outputs
  have path : label - other_label
      = -(model input - label) + (model input - model other_input)
        + (model other_input - other_label) := by abel
  have labels_differ_by_at_most :
      ‖label - other_label‖
        ≤ miss + ‖model input - model other_input‖ + other_miss := by
    rw [path]
    refine (norm_add_le _ _).trans (add_le_add ((norm_add_le _ _).trans ?_) le_rfl)
    rw [norm_neg]
  have shortfall_is_at_most_the_two_misses : shortfall ≤ miss + other_miss := by
    show ‖label - other_label‖ - slope_limit * dist input other_input ≤ miss + other_miss
    linarith
  nlinarith [sq_nonneg (miss - other_miss),
    mul_self_le_mul_self shortfall_is_not_negative shortfall_is_at_most_the_two_misses]

/-! ## More than two classes -/

/-- The cross-entropy of one vector of probabilities against the labels that the
data set gives at one input: `counts` says how often each class occurs there.
Python: `-(counts * log(probabilities)).sum()`. -/
noncomputable def GET_CLASS_CROSS_ENTROPY
    {Classes : Type*}
    [Fintype Classes]
    (counts : Classes → ℝ)
    (probabilities : Classes → ℝ) : ℝ :=
  ∑ a_class, counts a_class * -Real.log (probabilities a_class)

/-- With any number of classes, the cross-entropy at one input is least when each
class gets the share of the labels that name it. -/
theorem cross_entropy_of_many_classes_is_least_at_the_share_of_each_class
    {Classes : Type*}
    [Fintype Classes]
    (counts : Classes → ℝ)
    (probabilities : Classes → ℝ)
    (counts_are_not_negative : ∀ a_class, 0 ≤ counts a_class)
    (there_is_a_label : 0 < ∑ a_class, counts a_class)
    (probabilities_are_positive : ∀ a_class, 0 < probabilities a_class)
    (probabilities_add_up_to_one : ∑ a_class, probabilities a_class = 1) :
    let total             := ∑ a_class, counts a_class
    let share             := fun a_class => counts a_class / total
    let loss_at_the_share := GET_CLASS_CROSS_ENTROPY counts share
    let loss_of_the_model := GET_CLASS_CROSS_ENTROPY counts probabilities
    loss_at_the_share ≤ loss_of_the_model := by
  intro total share loss_at_the_share loss_of_the_model
  have total_is_not_zero : total ≠ 0 := there_is_a_label.ne'
  have shares_add_up_to_one : ∑ a_class, share a_class = 1 := by
    show ∑ a_class, counts a_class / total = 1
    rw [← Finset.sum_div]
    exact div_self total_is_not_zero
  -- Gibbs: no model beats the entropy of the shares
  have no_model_beats_the_shares :=
    gibbs share probabilities
      (fun a_class => div_nonneg (counts_are_not_negative a_class) there_is_a_label.le)
      probabilities_are_positive
      (by rw [probabilities_add_up_to_one, shares_add_up_to_one])
  simp only at no_model_beats_the_shares
  -- a count is the total times the share
  have loss_is_total_times_the_loss_by_shares :
      ∀ model_probabilities : Classes → ℝ,
        GET_CLASS_CROSS_ENTROPY counts model_probabilities
          = total * ∑ a_class, share a_class * -Real.log (model_probabilities a_class) := by
    intro model_probabilities
    rw [GET_CLASS_CROSS_ENTROPY, Finset.mul_sum]
    refine Finset.sum_congr rfl (fun a_class _ => ?_)
    show counts a_class * -Real.log (model_probabilities a_class)
      = total * (counts a_class / total * -Real.log (model_probabilities a_class))
    rw [← mul_assoc, mul_div_cancel₀ _ total_is_not_zero]
  show GET_CLASS_CROSS_ENTROPY counts share ≤ GET_CLASS_CROSS_ENTROPY counts probabilities
  rw [loss_is_total_times_the_loss_by_shares share,
    loss_is_total_times_the_loss_by_shares probabilities]
  exact mul_le_mul_of_nonneg_left no_model_beats_the_shares there_is_a_label.le

/-! ## Something from outside that tells the copies apart -/

/-- Two points with the same input and different labels cannot both be fitted
(`no_model_fits_every_label_when_one_input_has_two_labels`). Give each point
one more number, an extra input that the data set did not have: for example a
number made from the page the answer came from. If the two extra inputs differ,
a model that reads the extra input fits both labels: the line through the two
points. Its slope along the extra input is the difference of the labels over
the gap of the extra inputs, the least slope that
`fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap` allows. -/
theorem an_extra_input_that_differs_lets_a_model_fit_both_labels
    {Inputs : Type*}
    (input : Inputs)
    {extra other_extra label other_label : ℝ}
    (extras_differ : extra ≠ other_extra) :
    let slope := (other_label - label) / (other_extra - extra)   -- the difference of the labels over the gap
    let model : Inputs × ℝ → ℝ :=
      fun point => label + slope * (point.2 - extra)              -- it reads only the extra input
    let fits_label       := model (input, extra) = label
    let fits_other_label := model (input, other_extra) = other_label
    fits_label ∧ fits_other_label := by
  intro slope model fits_label fits_other_label
  have gap_is_not_zero : other_extra - extra ≠ 0 :=
    sub_ne_zero.mpr (Ne.symm extras_differ)
  refine ⟨?_, ?_⟩
  · show label + (other_label - label) / (other_extra - extra) * (extra - extra) = label
    rw [sub_self, mul_zero, add_zero]
  · show label + (other_label - label) / (other_extra - extra) * (other_extra - extra)
        = other_label
    rw [div_mul_cancel₀ _ gap_is_not_zero]
    ring

end ContradictingLabels

end SquigglyLine
