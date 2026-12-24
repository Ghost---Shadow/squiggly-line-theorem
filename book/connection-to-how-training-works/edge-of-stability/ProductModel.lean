/-
The edge of stability in the smallest model whose kernel moves.

`EdgeOfStability.lean` (in the folder `cross-entropy`) proves that a direction
of strength `λ` is stable under gradient descent exactly when the learning
rate is below `2 / λ`. In a model that is linear in its weights the strength
never changes, so that file cannot say why the sharpness of a real network
rises during training, or why training survives when it reaches the edge. This
file takes the smallest model whose strength does change: the output is the
product of two weights, `outer × inner`, on the input 1, with the loss half
the squared miss.

Words. The **miss** is `label − outer × inner`. The **strength** is the
squared length of the gradient of the output in the weights,
`outer² + inner²`; at a fit it is the sharpness of the loss. The **imbalance**
is `outer² − inner²`.

The plain English of the proofs.

* One step. The gradient of the loss in `outer` is `−miss × inner`, and in
  `inner` it is `−miss × outer`. So a step adds `learning_rate × miss × inner`
  to `outer` and `learning_rate × miss × outer` to `inner`.
* The miss after a step
  (`the_miss_after_a_step_is_the_linear_step_minus_a_second_order_term`) is
  `miss × (1 − learning_rate × strength) − learning_rate² × miss² × outer × inner`.
  The first part is the step of a model that is linear in its weights, with
  the strength of the moment. The proof multiplies out.
* The strength after a step
  (`the_strength_after_a_step`) is
  `strength × (1 + learning_rate² × miss²) + 4 × learning_rate × miss × outer × inner`.
  So while the miss and the output have the same sign, which is the case while
  the output is still short of the label, every step makes the strength larger
  (`the_strength_grows_while_the_output_is_short_of_the_label`). This is the
  rise of the sharpness during training, in this model.
* The imbalance after a step
  (`the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step`) is
  `(1 − learning_rate² × miss²) × imbalance`. So a small miss leaves it almost
  alone, and a miss that swings with a size between zero and `√2 / learning_rate`
  makes it strictly smaller in size
  (`a_swinging_miss_shrinks_the_imbalance`).
* At a fit the strength is fixed by the imbalance
  (`at_a_fit_the_strength_squared_is_the_imbalance_squared_plus_four_label_squared`):
  `(outer² + inner²)² = (outer² − inner²)² + 4 × (outer × inner)²`, and
  `outer × inner` is the label. So the strength of a fit is at least twice the
  size of the label, and the balanced fit is the flattest one
  (`the_flattest_fit_is_the_balanced_one`).

* With a label of zero the miss is minus the output, and the strength after
  a step is `strength + learning_rate × miss² × (learning_rate × strength − 4)`
  (`with_a_label_of_zero_the_strength_changes_by_the_step_times_the_miss_squared`).
  So while `learning_rate × strength` is below four, every step with a miss
  makes the strength smaller
  (`with_a_label_of_zero_the_strength_falls_while_the_rate_is_below_four`).
  Between two and four the miss grows and the strength falls: the loss goes
  up first and comes down once the strength is under the edge. This is called
  the catapult.

Read together: past the edge the miss swings and grows (the theorem of the
linear model). A swinging miss shrinks the imbalance. A smaller imbalance
means the fits nearby are flatter. That is how this model comes back from past
the edge. The last step, that the model then settles at a fit, is measured in
the notebook and not proved here.

Definitions: `GET_MISS`, `GET_STRENGTH`, `GET_IMBALANCE`,
`TAKE_STEP_ON_OUTER`, `TAKE_STEP_ON_INNER`.
-/
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace ProductModel

/-- The miss of the product model on the input 1.

PyTorch: `label - outer * inner` -/
def GET_MISS (label outer inner : ℝ) : ℝ :=
  label - outer * inner

/-- The strength: the squared length of the gradient of the output.

PyTorch: `outer ** 2 + inner ** 2` -/
def GET_STRENGTH (outer inner : ℝ) : ℝ :=
  outer ^ 2 + inner ^ 2

/-- The imbalance of the two weights.

PyTorch: `outer ** 2 - inner ** 2` -/
def GET_IMBALANCE (outer inner : ℝ) : ℝ :=
  outer ^ 2 - inner ^ 2

/-- One step of gradient descent on the outer weight.

PyTorch: `outer + learning_rate * (label - outer * inner) * inner` -/
def TAKE_STEP_ON_OUTER (learning_rate label outer inner : ℝ) : ℝ :=
  outer + learning_rate * GET_MISS label outer inner * inner

/-- One step of gradient descent on the inner weight.

PyTorch: `inner + learning_rate * (label - outer * inner) * outer` -/
def TAKE_STEP_ON_INNER (learning_rate label outer inner : ℝ) : ℝ :=
  inner + learning_rate * GET_MISS label outer inner * outer

/-- **The miss after a step is the linear step minus a second-order term.** -/
theorem the_miss_after_a_step_is_the_linear_step_minus_a_second_order_term
    (learning_rate label outer inner : ℝ) :
    let miss := GET_MISS label outer inner
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_miss := GET_MISS label new_outer new_inner
    new_miss
      = miss * (1 - learning_rate * strength)
        - learning_rate ^ 2 * miss ^ 2 * (outer * inner) := by
  unfold_named_pieces
  unfold TAKE_STEP_ON_OUTER TAKE_STEP_ON_INNER GET_MISS GET_STRENGTH
  ring

/-- **The strength after a step.** -/
theorem the_strength_after_a_step
    (learning_rate label outer inner : ℝ) :
    let miss := GET_MISS label outer inner
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_strength := GET_STRENGTH new_outer new_inner
    new_strength
      = strength * (1 + learning_rate ^ 2 * miss ^ 2)
        + 4 * learning_rate * miss * (outer * inner) := by
  unfold_named_pieces
  unfold TAKE_STEP_ON_OUTER TAKE_STEP_ON_INNER GET_MISS GET_STRENGTH
  ring

/-- **The strength grows while the output is short of the label.** If the miss
and the output have the same sign, a step with a positive learning rate makes
the strength larger. -/
theorem the_strength_grows_while_the_output_is_short_of_the_label
    {learning_rate : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (label outer inner : ℝ)
    (output_is_short_of_the_label : 0 < GET_MISS label outer inner * (outer * inner)) :
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_strength := GET_STRENGTH new_outer new_inner
    strength < new_strength := by
  unfold_named_pieces
  have after_a_step := the_strength_after_a_step learning_rate label outer inner
  simp only at after_a_step
  rw [after_a_step]
  have strength_nonneg : 0 ≤ GET_STRENGTH outer inner := by
    unfold GET_STRENGTH
    positivity
  have second_order_nonneg :
      0 ≤ GET_STRENGTH outer inner *
          (learning_rate ^ 2 * GET_MISS label outer inner ^ 2) :=
    mul_nonneg strength_nonneg (by positivity)
  have first_order_pos :
      0 < 4 * learning_rate * GET_MISS label outer inner * (outer * inner) := by
    have scaled :=
        mul_pos (mul_pos (by norm_num : (0 : ℝ) < 4) learning_rate_pos)
      output_is_short_of_the_label
    linarith [scaled]
  nlinarith [second_order_nonneg, first_order_pos]

/-- **The imbalance after a step is scaled by one minus the squared step.** -/
theorem the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step
    (learning_rate label outer inner : ℝ) :
    let miss := GET_MISS label outer inner
    let imbalance := GET_IMBALANCE outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_imbalance := GET_IMBALANCE new_outer new_inner
    new_imbalance = (1 - learning_rate ^ 2 * miss ^ 2) * imbalance := by
  unfold_named_pieces
  unfold TAKE_STEP_ON_OUTER TAKE_STEP_ON_INNER GET_MISS GET_IMBALANCE
  ring

/-- **A swinging miss shrinks the imbalance.** If `learning_rate² × miss²` is
above zero and below two, and the weights are not balanced, the imbalance is
strictly smaller in size after the step. -/
theorem a_swinging_miss_shrinks_the_imbalance
    (learning_rate label outer inner : ℝ)
    (miss_is_not_zero : 0 < learning_rate ^ 2 * GET_MISS label outer inner ^ 2)
    (miss_is_not_too_large : learning_rate ^ 2 * GET_MISS label outer inner ^ 2 < 2)
    (weights_are_not_balanced : GET_IMBALANCE outer inner ≠ 0) :
    let imbalance := GET_IMBALANCE outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_imbalance := GET_IMBALANCE new_outer new_inner
    |new_imbalance| < |imbalance| := by
  unfold_named_pieces
  have after_a_step :=
    the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step
      learning_rate label outer inner
  simp only at after_a_step
  rw [after_a_step, abs_mul]
  have factor_is_below_one :
      |1 - learning_rate ^ 2 * GET_MISS label outer inner ^ 2| < 1 := by
    rw [abs_lt]
    constructor <;> linarith
  have imbalance_size_pos : 0 < |GET_IMBALANCE outer inner| :=
    abs_pos.mpr weights_are_not_balanced
  calc |1 - learning_rate ^ 2 * GET_MISS label outer inner ^ 2| *
      |GET_IMBALANCE outer inner|
      < 1 * |GET_IMBALANCE outer inner| :=
        mul_lt_mul_of_pos_right factor_is_below_one imbalance_size_pos
    _ = |GET_IMBALANCE outer inner| := one_mul _

/-- **At a fit the strength squared is the imbalance squared plus four times
the label squared.** -/
theorem at_a_fit_the_strength_squared_is_the_imbalance_squared_plus_four_label_squared
    (label outer inner : ℝ)
    (weights_fit_the_label : GET_MISS label outer inner = 0) :
    let strength := GET_STRENGTH outer inner
    let imbalance := GET_IMBALANCE outer inner
    strength ^ 2 = imbalance ^ 2 + 4 * label ^ 2 := by
  unfold_named_pieces
  unfold GET_MISS at weights_fit_the_label
  have label_is_the_product : label = outer * inner := by linarith
  rw [label_is_the_product]
  unfold GET_STRENGTH GET_IMBALANCE
  ring

/-- **The flattest fit is the balanced one.** Every fit has a strength of at
least twice the size of the label, and a fit with no imbalance has exactly
that. -/
theorem the_flattest_fit_is_the_balanced_one
    (label outer inner : ℝ)
    (weights_fit_the_label : GET_MISS label outer inner = 0) :
    let strength := GET_STRENGTH outer inner
    let imbalance := GET_IMBALANCE outer inner
    2 * |label| ≤ strength ∧ (imbalance = 0 → strength = 2 * |label|) := by
  unfold_named_pieces
  have squared :=
    at_a_fit_the_strength_squared_is_the_imbalance_squared_plus_four_label_squared
      label outer inner weights_fit_the_label
  simp only at squared
  have strength_nonneg : 0 ≤ GET_STRENGTH outer inner := by
    unfold GET_STRENGTH
    positivity
  have twice_label_squared : (2 * |label|) ^ 2 = 4 * label ^ 2 := by
    rw [mul_pow, sq_abs]
    norm_num
  constructor
  · have squares_compare : (2 * |label|) ^ 2 ≤
        GET_STRENGTH outer inner ^ 2 := by
      rw [twice_label_squared, squared]
      nlinarith [sq_nonneg (GET_IMBALANCE outer inner)]
    exact le_of_sq_le_sq squares_compare strength_nonneg
  · intro weights_are_balanced
    have squares_are_equal : GET_STRENGTH outer inner ^ 2 =
        (2 * |label|) ^ 2 := by
      rw [twice_label_squared, squared, weights_are_balanced]
      ring
    have twice_label_nonneg : 0 ≤ 2 * |label| := by positivity
    exact (sq_eq_sq₀ strength_nonneg twice_label_nonneg).mp squares_are_equal

/-- **With a label of zero the strength changes by the step times the miss
squared.** -/
theorem with_a_label_of_zero_the_strength_changes_by_the_step_times_the_miss_squared
    (learning_rate outer inner : ℝ) :
    let miss := GET_MISS 0 outer inner
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate 0 outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate 0 outer inner
    let new_strength := GET_STRENGTH new_outer new_inner
    new_strength
      = strength + learning_rate * miss ^ 2 *
          (learning_rate * strength - 4) := by
  unfold_named_pieces
  unfold TAKE_STEP_ON_OUTER TAKE_STEP_ON_INNER GET_MISS GET_STRENGTH
  ring

/-- **With a label of zero the strength falls while the rate is below four.**
The rate is `learning_rate × strength`. Between two and four the miss grows
and the strength falls: the catapult. -/
theorem with_a_label_of_zero_the_strength_falls_while_the_rate_is_below_four
    {learning_rate : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (outer inner : ℝ)
    (rate_is_below_four : learning_rate * GET_STRENGTH outer inner < 4)
    (miss_is_not_zero : GET_MISS 0 outer inner ≠ 0) :
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate 0 outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate 0 outer inner
    let new_strength := GET_STRENGTH new_outer new_inner
    new_strength < strength := by
  unfold_named_pieces
  have after_a_step :=
    with_a_label_of_zero_the_strength_changes_by_the_step_times_the_miss_squared
      learning_rate outer inner
  simp only at after_a_step
  rw [after_a_step]
  have miss_squared_pos : 0 < GET_MISS 0 outer inner ^ 2 :=
    lt_of_le_of_ne (sq_nonneg _) (Ne.symm (pow_ne_zero 2 miss_is_not_zero))
  have step_times_miss_squared_pos :
      0 < learning_rate * GET_MISS 0 outer inner ^ 2 :=
    mul_pos learning_rate_pos miss_squared_pos
  nlinarith [step_times_miss_squared_pos, rate_is_below_four]

end ProductModel

end SquigglyLine
