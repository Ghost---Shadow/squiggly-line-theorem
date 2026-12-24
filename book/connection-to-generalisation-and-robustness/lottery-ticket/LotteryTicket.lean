/-
Lottery tickets: which weights can be deleted, and what a ticket is.

`Pruning.lean` (in the folder `fitting-the-noise-without-paying`) says what
pruning does to one direction of the labels: strengths add, pruning slows a
direction down, and a ticket wins on a direction where the dropped weights had
no strength. This file is about the weights themselves. It answers three
questions that page left open: which weight is the cheapest to delete, why a
small weight is often that one, and what changes when the model has two layers.

The plain English of the proofs.

The model. The features of the weights are orthogonal, so each weight has its
own strength (the squared length of its feature; in the standard words, its
entry on the diagonal of the Hessian). The loss above its lowest value is half
the sum of `strength × (weight − best_weight)²`. Every model that is linear in
its weights has this form after a rotation of the weights.

* Deleting a set of weights at the trained weights raises the loss by half the
  sum of `strength × weight²` over the deleted weights
  (`deleting_weights_costs_half_the_strength_times_the_weight_squared`). The
  best weights minus the deleted ones differ from the best weights only in the
  deleted places, and there the difference is the weight itself. This number
  is the saliency of Optimal Brain Damage.
* So a ticket is free exactly when every deleted weight is zero or has no
  strength (`a_ticket_is_free_exactly_when_each_deleted_weight_is_zero_or_has_no_strength`):
  a sum of terms that are not negative is zero only if every term is.
* With equal strengths the smaller weight is the cheaper one to delete
  (`with_equal_strengths_the_smaller_weight_is_the_cheaper_one_to_delete`):
  the cost is the strength times the square, and squaring keeps the order of
  sizes. This is why cutting the smallest weights works when the features are
  normalised.
* With unequal strengths it can be the other way round
  (`with_unequal_strengths_the_smaller_weight_can_be_the_dearer_one_to_delete`):
  a weight of 0.2 with strength 100 costs 2, and a weight of 1 with strength 1
  costs 0.5.
* Swapping a deleted weight for a kept one that has a lower
  `strength × weight²` lowers the cost
  (`swapping_a_deleted_weight_for_one_that_costs_less_lowers_the_cost`): the
  cost is a sum over the deleted set, and the swap replaces one term by a
  smaller one. So the best set of a given size is the one with the smallest
  terms.
* Retraining the ticket wins nothing back
  (`retraining_a_ticket_wins_nothing_back_when_the_features_are_orthogonal`):
  whatever the kept weights are moved to, the deleted places still pay their
  term, and the kept places pay a term that is not negative.
* Training. One step of gradient descent multiplies the gap of each weight
  from its best value by `1 − learning_rate × strength`
  (`each_weight_closes_its_gap_on_its_own_clock`). So a ticket trained alone,
  from the same starting weights, has the same kept weights at every step as
  the whole model (`a_ticket_trained_alone_takes_the_path_it_took_inside_the_whole_model`):
  no weight looks at another weight. And two starts of the same ticket end a
  distance apart that shrinks by the same factor at every step
  (`two_starts_of_a_ticket_end_a_shrinking_distance_apart`): in this model the
  starting weights do not matter in the end.
* A weight started at zero is small after training when its best value is
  small or its clock is slow
  (`a_weight_started_at_zero_is_its_best_value_times_the_share_trained`).

Two weights that do the same job. The loss is half of
`(first + second − 1)² + difference_cost × (first − second)²`. The best
weights are a half each.

* Deleting one of them there costs `(1 + difference_cost) / 8`
  (`deleting_one_of_two_weights_that_share_a_job_costs_an_eighth_of_one_plus_the_difference_cost`).
* After retraining the other weight the cost is
  `difference_cost / (2 × (1 + difference_cost))`, and no value of the kept
  weight does better (`retraining_the_other_weight_wins_back_all_but_the_difference_cost`):
  the loss with the second weight deleted is a parabola in the first, and
  completing the square gives its lowest value. With a small difference cost
  the weight was free to delete although its size was a half. The cost of a
  weight alone overstates what is lost when another weight can take its job
  (Optimal Brain Surgeon).

Two layers. The output is `outer × inner × input`.

* The feature of the outer weight is `inner × input`
  (`the_feature_of_the_outer_weight_is_the_inner_weight_times_the_input`): the
  output is linear in the outer weight.
* So deleting the inner weight leaves the outer weight no feature, and the
  kernel of the pruned model is zero where the kept part of the kernel of the
  whole model is not
  (`deleting_the_inner_weight_leaves_the_outer_weight_no_feature`). Kernels
  add for weights side by side. They do not subtract for weights in a chain.
* Multiplying the outer weight by a number and dividing the inner weight by it
  changes no output (`rescaling_a_unit_changes_no_output`), and it can make the
  inner weight as small as you like
  (`rescaling_a_unit_makes_its_inner_weight_as_small_as_you_like`). So the size
  of one weight of a unit is not a property of the function the network
  computes. The product of the two is.

Definitions: `GET_LOSS_ABOVE_THE_BEST`, `DELETE_WEIGHTS`, `TAKE_STEP`,
`TAKE_STEP_ON_THE_TICKET`, `GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB`,
`GET_TWO_LAYER_OUTPUT`.
-/
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace LotteryTicket

variable {Weights : Type*} [Fintype Weights] [DecidableEq Weights]

/-! ### The model: orthogonal features -/

/-- The loss above its lowest value, for a model whose features are orthogonal:
half the sum of `strength × (weight − best_weight)²`. The strength of a weight
is the squared length of its feature (its entry on the diagonal of the
Hessian).

PyTorch: `0.5 * (strengths * (weights - best_weights) ** 2).sum()` -/
noncomputable def GET_LOSS_ABOVE_THE_BEST
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (weights : Weights → ℝ) : ℝ :=
  ∑ i, strengths i * (weights i - best_weights i) ^ 2 / 2

/-- Delete the weights in `deleted`: set them to zero and keep the others.

PyTorch: `weights * (~deleted)` -/
def DELETE_WEIGHTS
    (deleted : Finset Weights)
    (weights : Weights → ℝ) : Weights → ℝ :=
  fun i => if i ∈ deleted then 0 else weights i

/-- One step of gradient descent on `GET_LOSS_ABOVE_THE_BEST`. The slope of the
loss in weight `i` is `strength i × (weight i − best_weight i)`.

PyTorch: `weights - learning_rate * strengths * (weights - best_weights)` -/
def TAKE_STEP
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (weights : Weights → ℝ) : Weights → ℝ :=
  fun i => weights i - learning_rate *
      (strengths i * (weights i - best_weights i))

/-- One step of gradient descent on the ticket alone: the deleted weights stay
at zero and the kept weights take their step.

PyTorch: `TAKE_STEP(...) * (~deleted)` -/
def TAKE_STEP_ON_THE_TICKET
    (deleted : Finset Weights)
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (weights : Weights → ℝ) : Weights → ℝ :=
  DELETE_WEIGHTS deleted (TAKE_STEP strengths best_weights
      learning_rate weights)

/-! ### What deleting costs -/

/-- **Deleting weights costs half the strength times the weight squared.**
At the trained weights, deleting a set of weights raises the loss by half the
sum of `strength × weight²` over the deleted weights. -/
theorem deleting_weights_costs_half_the_strength_times_the_weight_squared
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights) :
    let ticket := DELETE_WEIGHTS deleted best_weights
    let cost_of_the_ticket := GET_LOSS_ABOVE_THE_BEST strengths best_weights ticket
    let summed_cost := ∑ i ∈ deleted, strengths i * best_weights i ^ 2 / 2
    cost_of_the_ticket = summed_cost := by
  unfold_named_pieces
  unfold GET_LOSS_ABOVE_THE_BEST DELETE_WEIGHTS
  have each_term (i : Weights) :
      strengths i * ((if i ∈ deleted then 0 else best_weights i) -
          best_weights i) ^ 2 / 2
        = if i ∈ deleted then strengths i * best_weights i ^ 2 / 2 else 0 := by
    by_cases is_deleted : i ∈ deleted
    · simp only [is_deleted, ite_true]
      ring
    · simp only [is_deleted, ite_false]
      ring
  simp only [each_term]
  rw [Finset.sum_ite_mem, Finset.univ_inter]

/-- **Deleting one weight costs half its strength times its square.** -/
theorem deleting_one_weight_costs_half_its_strength_times_its_square
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted_weight : Weights) :
    let ticket := DELETE_WEIGHTS {deleted_weight} best_weights
    let cost_of_the_ticket := GET_LOSS_ABOVE_THE_BEST strengths best_weights ticket
    let cost_of_the_weight :=
      strengths deleted_weight * best_weights deleted_weight ^ 2 / 2
    cost_of_the_ticket = cost_of_the_weight := by
  unfold_named_pieces
  have cost_is_a_sum :=
    deleting_weights_costs_half_the_strength_times_the_weight_squared
      strengths best_weights {deleted_weight}
  simp only at cost_is_a_sum
  rw [cost_is_a_sum, Finset.sum_singleton]

/-- **A ticket is free exactly when each deleted weight is zero or has no
strength.** -/
theorem a_ticket_is_free_exactly_when_each_deleted_weight_is_zero_or_has_no_strength
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights)
    (strengths_nonneg : ∀ i, 0 ≤ strengths i) :
    let ticket := DELETE_WEIGHTS deleted best_weights
    let cost_of_the_ticket := GET_LOSS_ABOVE_THE_BEST strengths best_weights ticket
    cost_of_the_ticket = 0
      ↔ ∀ i ∈ deleted, strengths i = 0 ∨ best_weights i = 0 := by
  unfold_named_pieces
  have cost_is_a_sum :=
    deleting_weights_costs_half_the_strength_times_the_weight_squared
      strengths best_weights deleted
  simp only at cost_is_a_sum
  rw [cost_is_a_sum,
    Finset.sum_eq_zero_iff_of_nonneg fun i _ =>
      div_nonneg (mul_nonneg (strengths_nonneg i) (sq_nonneg _)) two_pos.le]
  refine forall₂_congr fun i _ => ?_
  constructor
  · intro term_is_zero
    have product_is_zero : strengths i * best_weights i ^ 2 = 0 := by linarith
    rcases mul_eq_zero.mp product_is_zero with no_strength | square_is_zero
    · exact Or.inl no_strength
    · exact Or.inr (pow_eq_zero_iff two_ne_zero |>.mp square_is_zero)
  · rintro (no_strength | weight_is_zero)
    · rw [no_strength]
      ring
    · rw [weight_is_zero]
      ring

/-- **With equal strengths the smaller weight is the cheaper one to delete.** -/
theorem with_equal_strengths_the_smaller_weight_is_the_cheaper_one_to_delete
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    {smaller larger : Weights}
    (strengths_nonneg : 0 ≤ strengths smaller)
    (same_strength : strengths smaller = strengths larger)
    (weight_is_smaller : |best_weights smaller| ≤ |best_weights larger|) :
    let cost_of_the_smaller :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {smaller} best_weights)
    let cost_of_the_larger :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {larger} best_weights)
    cost_of_the_smaller ≤ cost_of_the_larger := by
  unfold_named_pieces
  have cost_of_the_smaller :=
    deleting_one_weight_costs_half_its_strength_times_its_square
      strengths best_weights smaller
  have cost_of_the_larger :=
    deleting_one_weight_costs_half_its_strength_times_its_square
      strengths best_weights larger
  simp only at cost_of_the_smaller cost_of_the_larger
  rw [cost_of_the_smaller, cost_of_the_larger, ← same_strength]
  have square_is_smaller : best_weights smaller ^ 2 ≤ best_weights larger ^ 2 :=
    sq_le_sq.mpr weight_is_smaller
  have product_is_smaller :=
    mul_le_mul_of_nonneg_left square_is_smaller strengths_nonneg
  linarith

/-- **With unequal strengths the smaller weight can be the dearer one to
delete.** Two weights: 0.2 with strength 100, and 1 with strength 1. The first
is the smaller one. Deleting it costs 2, and deleting the other costs 0.5. -/
theorem with_unequal_strengths_the_smaller_weight_can_be_the_dearer_one_to_delete :
    let strengths : Fin 2 → ℝ := ![100, 1]
    let best_weights : Fin 2 → ℝ := ![1 / 5, 1]
    let cost_of_the_smaller :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {0} best_weights)
    let cost_of_the_larger :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {1} best_weights)
    |best_weights 0| < |best_weights 1|
      ∧ cost_of_the_smaller = 2
      ∧ cost_of_the_larger = 1 / 2 := by
  unfold_named_pieces
  have cost_of_the_smaller :=
    deleting_one_weight_costs_half_its_strength_times_its_square
      (![100, 1] : Fin 2 → ℝ) ![1 / 5, 1] 0
  have cost_of_the_larger :=
    deleting_one_weight_costs_half_its_strength_times_its_square
      (![100, 1] : Fin 2 → ℝ) ![1 / 5, 1] 1
  simp only at cost_of_the_smaller cost_of_the_larger
  rw [cost_of_the_smaller, cost_of_the_larger]
  refine ⟨?_, ?_, ?_⟩
  · simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
    rw [abs_of_pos (by norm_num), abs_of_pos (by norm_num)]
    norm_num
  · simp only [Matrix.cons_val_zero]
    norm_num
  · simp only [Matrix.cons_val_one]
    norm_num

/-- **Swapping a deleted weight for one that costs less lowers the cost.** If
`swapped_out` is deleted, `swapped_in` is kept, and `swapped_in` has the lower
`strength × weight²`, then deleting `swapped_in` in place of `swapped_out`
costs no more. So the best set of a given size holds the smallest terms. -/
theorem swapping_a_deleted_weight_for_one_that_costs_less_lowers_the_cost
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights)
    {swapped_out swapped_in : Weights}
    (was_deleted : swapped_out ∈ deleted)
    (was_kept : swapped_in ∉ deleted)
    (costs_less :
      strengths swapped_in * best_weights swapped_in ^ 2
        ≤ strengths swapped_out * best_weights swapped_out ^ 2) :
    let swapped := insert swapped_in (deleted.erase swapped_out)
    let cost_after_the_swap :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS swapped best_weights)
    let cost_before_the_swap :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS deleted best_weights)
    cost_after_the_swap ≤ cost_before_the_swap := by
  unfold_named_pieces
  have cost_after :=
    deleting_weights_costs_half_the_strength_times_the_weight_squared
      strengths best_weights (insert swapped_in (deleted.erase swapped_out))
  have cost_before :=
    deleting_weights_costs_half_the_strength_times_the_weight_squared
      strengths best_weights deleted
  simp only at cost_after cost_before
  rw [cost_after, cost_before]
  have not_in_the_rest : swapped_in ∉ deleted.erase swapped_out :=
    fun in_the_rest => was_kept (Finset.mem_of_mem_erase in_the_rest)
  rw [Finset.sum_insert not_in_the_rest]
  have split_the_sum :=
    Finset.add_sum_erase deleted
      (fun i => strengths i * best_weights i ^ 2 / 2) was_deleted
  linarith

/-- **Retraining a ticket wins nothing back when the features are orthogonal.**
Any weights that are zero on the deleted set have a loss at least that of the
trained weights with the set deleted. -/
theorem retraining_a_ticket_wins_nothing_back_when_the_features_are_orthogonal
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights)
    (strengths_nonneg : ∀ i, 0 ≤ strengths i)
    (retrained : Weights → ℝ)
    (deleted_stay_zero : ∀ i ∈ deleted, retrained i = 0) :
    let ticket := DELETE_WEIGHTS deleted best_weights
    let cost_of_the_ticket := GET_LOSS_ABOVE_THE_BEST strengths best_weights ticket
    let cost_after_retraining := GET_LOSS_ABOVE_THE_BEST strengths best_weights retrained
    cost_of_the_ticket ≤ cost_after_retraining := by
  unfold_named_pieces
  unfold GET_LOSS_ABOVE_THE_BEST DELETE_WEIGHTS
  refine Finset.sum_le_sum fun i _ => ?_
  by_cases is_deleted : i ∈ deleted
  · simp only [is_deleted, ite_true, deleted_stay_zero i is_deleted]
    exact le_refl _
  · simp only [is_deleted, ite_false, sub_self]
    have term_nonneg :
        0 ≤ strengths i * (retrained i - best_weights i) ^ 2 / 2 :=
      div_nonneg (mul_nonneg (strengths_nonneg i) (sq_nonneg _)) two_pos.le
    simpa using term_nonneg

/-! ### Training a ticket -/

omit [Fintype Weights] [DecidableEq Weights] in
/-- **Each weight closes its gap on its own clock.** After `step_count` steps
the gap of a weight from its best value is the starting gap times
`(1 − learning_rate × strength) ^ step_count`. -/
theorem each_weight_closes_its_gap_on_its_own_clock
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (start : Weights → ℝ)
    (step_count : ℕ)
    (weight : Weights) :
    let trained := (TAKE_STEP strengths best_weights learning_rate)^[step_count] start
    let gap_after := trained weight - best_weights weight
    let share_left := (1 - learning_rate * strengths weight) ^ step_count
    let gap_before := start weight - best_weights weight
    gap_after = share_left * gap_before := by
  unfold_named_pieces
  induction step_count with
  | zero => simp
  | succ step_count gap_so_far =>
    rw [Function.iterate_succ_apply', pow_succ]
    have one_step (weights : Weights → ℝ) :
        TAKE_STEP strengths best_weights learning_rate weights weight -
            best_weights weight
          = (1 - learning_rate * strengths weight)
            * (weights weight - best_weights weight) := by
      unfold TAKE_STEP
      ring
    rw [one_step, gap_so_far]
    ring

omit [Fintype Weights] [DecidableEq Weights] in
/-- **A weight started at zero is its best value times the share trained.** -/
theorem a_weight_started_at_zero_is_its_best_value_times_the_share_trained
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (step_count : ℕ)
    (weight : Weights) :
    let trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] (fun _ => 0)
    let share_trained := 1 - (1 - learning_rate * strengths weight) ^ step_count
    trained weight = best_weights weight * share_trained := by
  unfold_named_pieces
  have gap_closes :=
    each_weight_closes_its_gap_on_its_own_clock strengths best_weights
        learning_rate
      (fun _ => 0) step_count weight
  simp only at gap_closes
  linarith

omit [Fintype Weights] [DecidableEq Weights] in
/-- **Two starts of a ticket end a shrinking distance apart.** The difference
between the same weight after training from two starts is the difference at
the start times `(1 − learning_rate × strength) ^ step_count`. In this model
the starting weights do not matter in the end. -/
theorem two_starts_of_a_ticket_end_a_shrinking_distance_apart
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (start other_start : Weights → ℝ)
    (step_count : ℕ)
    (weight : Weights) :
    let trained := (TAKE_STEP strengths best_weights learning_rate)^[step_count] start
    let other_trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] other_start
    let share_left := (1 - learning_rate * strengths weight) ^ step_count
    trained weight - other_trained weight
      = share_left * (start weight - other_start weight) := by
  unfold_named_pieces
  have gap_closes :=
    each_weight_closes_its_gap_on_its_own_clock strengths best_weights
        learning_rate
      start step_count weight
  have other_gap_closes :=
    each_weight_closes_its_gap_on_its_own_clock strengths best_weights
        learning_rate
      other_start step_count weight
  simp only at gap_closes other_gap_closes
  linear_combination gap_closes - other_gap_closes

omit [Fintype Weights] in
/-- **A ticket trained alone takes the path it took inside the whole model.**
Train the whole model from `start`. Train the ticket alone from the same
start with the deleted weights set to zero. At every step every kept weight
has the same value in both. -/
theorem a_ticket_trained_alone_takes_the_path_it_took_inside_the_whole_model
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (deleted : Finset Weights)
    (start : Weights → ℝ)
    (step_count : ℕ)
    {kept_weight : Weights}
    (is_kept : kept_weight ∉ deleted) :
    let whole_trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] start
    let ticket_trained :=
      (TAKE_STEP_ON_THE_TICKET deleted strengths best_weights learning_rate)^[step_count]
        (DELETE_WEIGHTS deleted start)
    ticket_trained kept_weight = whole_trained kept_weight := by
  unfold_named_pieces
  induction step_count with
  | zero => simp [DELETE_WEIGHTS, is_kept]
  | succ step_count same_so_far =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
    unfold TAKE_STEP_ON_THE_TICKET DELETE_WEIGHTS TAKE_STEP
    simp only [is_kept, ite_false]
    unfold TAKE_STEP_ON_THE_TICKET DELETE_WEIGHTS TAKE_STEP at same_so_far
    rw [same_so_far]

/-! ### Two weights that do the same job -/

/-- The loss of two weights that share a job: half of
`(first + second − 1)² + difference_cost × (first − second)²`. The model wants
the two weights to add to one, and it charges `difference_cost` for a
difference between them. Its lowest value is zero, at a half each.

PyTorch: `0.5 * ((first + second - 1) ** 2 + difference_cost * (first - second) ** 2)` -/
noncomputable def GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB
    (difference_cost : ℝ)
    (first second : ℝ) : ℝ :=
  ((first + second - 1) ^ 2 + difference_cost * (first - second) ^ 2) / 2

/-- **Deleting one of two weights that share a job costs an eighth of one plus
the difference cost**, before the other weight is retrained. This is half the
strength of the weight, `1 + difference_cost`, times its square, a quarter. -/
theorem deleting_one_of_two_weights_that_share_a_job_costs_an_eighth_of_one_plus_the_difference_cost
    (difference_cost : ℝ) :
    let loss_at_the_best := GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost (1 / 2) (1 / 2)
    let loss_after_deleting := GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost (1 / 2) 0
    loss_at_the_best = 0 ∧ loss_after_deleting = (1 + difference_cost) / 8 := by
  unfold_named_pieces
  unfold GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB
  constructor <;> ring

/-- **Retraining the other weight wins back all but the difference cost.** With
the second weight deleted, the loss is at least
`difference_cost / (2 × (1 + difference_cost))` whatever the first weight is,
and it is that at `first = 1 / (1 + difference_cost)`. -/
theorem retraining_the_other_weight_wins_back_all_but_the_difference_cost
    {difference_cost : ℝ}
    (difference_cost_nonneg : 0 ≤ difference_cost) :
    let retrained := 1 / (1 + difference_cost)
    let cost_after_retraining := difference_cost / (2 * (1 + difference_cost))
    GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost retrained 0 = cost_after_retraining
      ∧ ∀ first,
          cost_after_retraining
            ≤ GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost first 0 := by
  unfold_named_pieces
  unfold GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB
  have bottom_pos : 0 < 1 + difference_cost := by linarith
  have completed_square (first : ℝ) :
      ((first + 0 - 1) ^ 2 + difference_cost * (first - 0) ^ 2) / 2
        = difference_cost / (2 * (1 + difference_cost))
          + (1 + difference_cost) / 2 * (first - 1 / (1 + difference_cost))
              ^ 2 := by
    field_simp
    ring
  constructor
  · rw [completed_square]
    simp
  · intro first
    rw [completed_square]
    have square_term_nonneg :
        0 ≤ (1 + difference_cost) / 2 *
            (first - 1 / (1 + difference_cost)) ^ 2 :=
      mul_nonneg (by linarith) (sq_nonneg _)
    linarith

/-! ### Two layers -/

/-- The output of the smallest network with two layers: one unit, an inner
weight and an outer weight.

PyTorch: `outer * inner * input` -/
def GET_TWO_LAYER_OUTPUT (outer inner input : ℝ) : ℝ :=
  outer * inner * input

/-- **The feature of the outer weight is the inner weight times the input.**
The slope of the output in the outer weight is `inner × input`. -/
theorem the_feature_of_the_outer_weight_is_the_inner_weight_times_the_input
    (outer inner input : ℝ) :
    HasDerivAt (fun outer_weight => GET_TWO_LAYER_OUTPUT outer_weight inner input)
      (inner * input) outer := by
  unfold GET_TWO_LAYER_OUTPUT
  have slope_of_a_line :=
    ((hasDerivAt_id outer).mul_const inner).mul_const input
  simpa using slope_of_a_line

/-- **Deleting the inner weight leaves the outer weight no feature.** In the
whole model the outer weight has the feature `inner × input`, so its part of
the kernel at an input is `(inner × input)²`, which is above zero. In the
pruned model the output is zero whatever the outer weight is, and the slope of
the output in the outer weight is zero. The kernel of the pruned model is not
the kept part of the kernel of the whole model. -/
theorem deleting_the_inner_weight_leaves_the_outer_weight_no_feature
    (outer : ℝ)
    {inner input : ℝ}
    (inner_ne_zero : inner ≠ 0)
    (input_ne_zero : input ≠ 0) :
    let kept_part_of_the_whole_kernel := (inner * input) ^ 2
    let output_of_the_pruned_model := fun outer_weight => GET_TWO_LAYER_OUTPUT outer_weight 0 input
    0 < kept_part_of_the_whole_kernel
      ∧ (∀ outer_weight, output_of_the_pruned_model outer_weight = 0)
      ∧ HasDerivAt output_of_the_pruned_model 0 outer := by
  unfold_named_pieces
  refine ⟨?_, ?_, ?_⟩
  · have product_ne_zero := mul_ne_zero inner_ne_zero input_ne_zero
    positivity
  · intro outer_weight
    unfold GET_TWO_LAYER_OUTPUT
    ring
  · have feature :=
      the_feature_of_the_outer_weight_is_the_inner_weight_times_the_input
          outer 0 input
    simpa using feature

/-- **Rescaling a unit changes no output.** Multiply the outer weight by a
number that is not zero and divide the inner weight by it. -/
theorem rescaling_a_unit_changes_no_output
    (outer inner input : ℝ)
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0) :
    GET_TWO_LAYER_OUTPUT (scale * outer) (inner / scale) input
      = GET_TWO_LAYER_OUTPUT outer inner input := by
  unfold GET_TWO_LAYER_OUTPUT
  field_simp

/-- **Rescaling a unit makes its inner weight as small as you like.** For any
bound above zero there is a rescaling that changes no output and puts the
inner weight under the bound. So the size of one weight of a unit is not a
property of the function the network computes. -/
theorem rescaling_a_unit_makes_its_inner_weight_as_small_as_you_like
    (outer inner : ℝ)
    {bound : ℝ}
    (bound_pos : 0 < bound) :
    ∃ scale : ℝ, 0 < scale
      ∧ |inner / scale| < bound
      ∧ ∀ input,
          GET_TWO_LAYER_OUTPUT (scale * outer) (inner / scale) input
            = GET_TWO_LAYER_OUTPUT outer inner input := by
  have scale_pos : 0 < |inner| / bound + 1 := by positivity
  refine ⟨|inner| / bound + 1, scale_pos, ?_, fun input =>
    rescaling_a_unit_changes_no_output outer inner input scale_pos.ne'⟩
  rw [abs_div, abs_of_pos scale_pos, div_lt_iff₀ scale_pos]
  have size_is_covered : |inner| = bound * (|inner| / bound) := by
    field_simp
  nlinarith [abs_nonneg inner]

/-! ### The cheapest weights make the cheapest ticket of their size

In plain English. With orthogonal features the cost of deleting a set of
weights is the sum of the costs of its weights
(`deleting_weights_costs_half_the_strength_times_the_weight_squared`). Suppose
every deleted weight costs no more than every kept weight. Take any other set of
the same size. The two sets share some weights. Of the rest, each set has the
same number, the first set's are all among the cheap weights and the second
set's are all among the kept, dearer ones. So the first sum is no larger. This
is why ranking the weights one by one finds the cheapest ticket when the
features do not overlap; with overlapping features the cost is not a sum over
the weights and the ranking can miss. -/

/-- **The cheapest weights make the cheapest ticket of their size**, for
orthogonal features. -/
theorem the_cheapest_weights_make_the_cheapest_ticket_of_their_size
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted other_deleted : Finset Weights)
    (the_two_sets_have_the_same_size : deleted.card = other_deleted.card)
    (each_deleted_weight_costs_no_more_than_each_kept_one :
      ∀ i ∈ deleted, ∀ j ∉ deleted,
        strengths i * best_weights i ^ 2 ≤ strengths j * best_weights j ^ 2) :
    GET_LOSS_ABOVE_THE_BEST strengths best_weights (DELETE_WEIGHTS deleted best_weights)
      ≤ GET_LOSS_ABOVE_THE_BEST strengths best_weights
          (DELETE_WEIGHTS other_deleted best_weights) := by
  have cost_of_the_first :
      GET_LOSS_ABOVE_THE_BEST strengths best_weights (DELETE_WEIGHTS deleted best_weights)
        = ∑ i ∈ deleted, strengths i * best_weights i ^ 2 / 2 :=
    deleting_weights_costs_half_the_strength_times_the_weight_squared strengths
        best_weights
      deleted
  have cost_of_the_second :
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
          (DELETE_WEIGHTS other_deleted best_weights)
        = ∑ i ∈ other_deleted, strengths i * best_weights i ^ 2 / 2 :=
    deleting_weights_costs_half_the_strength_times_the_weight_squared strengths
        best_weights
      other_deleted
  rw [cost_of_the_first, cost_of_the_second]
  have split_the_first := Finset.sum_inter_add_sum_sdiff deleted other_deleted
    (fun i => strengths i * best_weights i ^ 2 / 2)
  have split_the_second := Finset.sum_inter_add_sum_sdiff other_deleted deleted
    (fun i => strengths i * best_weights i ^ 2 / 2)
  rw [Finset.inter_comm] at split_the_second
  have the_parts_not_shared_have_the_same_size :
      (deleted \ other_deleted).card = (other_deleted \ deleted).card :=
    Finset.card_sdiff_comm the_two_sets_have_the_same_size
  suffices the_parts_not_shared :
      ∑ i ∈ deleted \ other_deleted, strengths i * best_weights i ^ 2 / 2
        ≤ ∑ i ∈ other_deleted \ deleted, strengths i * best_weights i ^ 2 / 2 by
    linarith
  by_cases something_is_swapped : (other_deleted \ deleted).Nonempty
  · obtain ⟨cheapest_kept, cheapest_kept_mem, cheapest_kept_is_least⟩ :=
      Finset.exists_min_image (other_deleted \ deleted)
        (fun i => strengths i * best_weights i ^ 2 / 2) something_is_swapped
    calc ∑ i ∈ deleted \ other_deleted, strengths i * best_weights i ^ 2 / 2
        ≤ (deleted \ other_deleted).card
            • (strengths cheapest_kept * best_weights cheapest_kept ^ 2
                / 2) := by
          refine Finset.sum_le_card_nsmul _ _ _ fun i i_mem => ?_
          have := each_deleted_weight_costs_no_more_than_each_kept_one i
            (Finset.mem_sdiff.mp i_mem).1 cheapest_kept
            (Finset.mem_sdiff.mp cheapest_kept_mem).2
          linarith
      _ = (other_deleted \ deleted).card
            • (strengths cheapest_kept * best_weights cheapest_kept ^ 2
                / 2) := by
          rw [the_parts_not_shared_have_the_same_size]
      _ ≤ ∑ i ∈ other_deleted \ deleted, strengths i * best_weights i ^ 2 / 2 :=
          Finset.card_nsmul_le_sum _ _ _ fun j j_mem =>
              cheapest_kept_is_least j j_mem
  · rw [Finset.not_nonempty_iff_eq_empty] at something_is_swapped
    have nothing_is_swapped_the_other_way : deleted \ other_deleted = ∅ := by
      rw [← Finset.card_eq_zero, the_parts_not_shared_have_the_same_size,
        something_is_swapped, Finset.card_empty]
    rw [nothing_is_swapped_the_other_way, something_is_swapped]

end LotteryTicket

end SquigglyLine
