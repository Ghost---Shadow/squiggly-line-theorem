/-
Weights that feed a normalisation layer: the gradient at rescaled weights, a
step with weight decay, the length they settle at, and two layers with decay.
For the page "Symmetries: changes to the weights that leave the line alone".

In plain English.

* **Longer weights, smaller gradient.** A loss that does not change when the
  weights are multiplied by a positive number has, at weights multiplied by
  `scale`, its slope divided by `scale`. The loss at `scale • weights` is the
  loss at `weights`, so a small move `change` at the large weights does what
  the move `change / scale` does at the small ones.
* **A step with weight decay.** For such a loss the gradient is at right
  angles to the weights (`gradient_is_at_right_angles_to_the_weights`). A
  step with decay shrinks the weights by `1 - learning_rate * decay` and adds
  the gradient step at right angles, so by Pythagoras the squared length
  after the step is `(1 - learning_rate * decay)² * length² +
  learning_rate² * gradient_length²`.
* **Where the length settles.** By the first statement the gradient at length
  `length` is `gradient_at_unit_length / length`. If the length is the same
  after the step as before, then
  `length⁴ = learning_rate² * gradient_at_unit_length² /
  (learning_rate * decay * (2 - learning_rate * decay))`. Decay does not make
  such weights small for ever: it sets the length at which the shrinking and
  the sideways step balance. That training reaches this length is measured
  on the page and is not proved here.
* **Two layers, with decay.** For the two-weight model `first * second` the
  difference of the squares is multiplied at each step by
  `(1 - learning_rate * decay)² - learning_rate² * error²`. Without decay
  that factor is `1 - learning_rate² * error²` (`balance_after_step`). With
  a decay step between zero and one and `|learning_rate * error| < 1` the
  factor is below one in size, so the imbalance shrinks at every step: decay
  pulls the two layers into balance. A large step can break this.

Theorems:
* `slope_of_a_scale_invariant_loss_is_divided_by_the_scale`
* `decay_step_at_right_angles_has_this_length`
* `length_where_decay_and_the_sideways_step_balance`
* `decay_pulls_two_layers_into_balance`
* `imbalance_factor_is_below_one_in_size_for_small_steps`
-/
import Mathlib.Analysis.Calculus.FDeriv.Mul
import «connection-to-regularisation-losses-and-games».symmetry.Symmetry

namespace SquigglyLine

section NormalisedWeights

variable {Weights : Type*} [NormedAddCommGroup Weights]
  [InnerProductSpace ℝ Weights]

/-- **Longer weights, smaller gradient.** If a scale invariant loss has the
slope `slope` at `weights`, then at `scale • weights` it has the slope
`slope` divided by `scale`. -/
theorem slope_of_a_scale_invariant_loss_is_divided_by_the_scale
    {loss : Weights → ℝ}
    (loss_is_scale_invariant : IS_SCALE_INVARIANT loss)
    {weights : Weights}
    {slope : Weights →L[ℝ] ℝ}
    (loss_has_slope : HasFDerivAt loss slope weights)
    {scale : ℝ}
    (scale_pos : 0 < scale) :
    let rescaled_weights := scale • weights
    let rescaled_slope   := scale⁻¹ • slope
    HasFDerivAt loss rescaled_slope rescaled_weights := by
  intro rescaled_weights rescaled_slope
  -- The loss is the loss of the weights shrunk back by `scale`.
  have loss_of_shrunk : loss = fun any_weights => loss (scale⁻¹ • any_weights) :=
    funext fun any_weights =>
      (loss_is_scale_invariant scale⁻¹ (inv_pos.mpr scale_pos) any_weights).symm
  have shrink_has_slope :
      HasFDerivAt (fun any_weights : Weights => scale⁻¹ • any_weights)
        (scale⁻¹ • ContinuousLinearMap.id ℝ Weights) (scale • weights) :=
    (hasFDerivAt_id (scale • weights)).const_smul scale⁻¹
  have shrunk_point : scale⁻¹ • scale • weights = weights :=
    inv_smul_smul₀ scale_pos.ne' weights
  have loss_has_slope_at_shrunk :
      HasFDerivAt loss slope (scale⁻¹ • scale • weights) := by
    rw [shrunk_point]
    exact loss_has_slope
  have chain :=
    HasFDerivAt.comp (scale • weights) loss_has_slope_at_shrunk shrink_has_slope
  have slope_of_the_chain :
      slope.comp (scale⁻¹ • ContinuousLinearMap.id ℝ Weights) = scale⁻¹ • slope := by
    ext change
    simp
  rw [slope_of_the_chain] at chain
  rw [loss_of_shrunk]
  exact chain

/-- **A step with weight decay, for a gradient at right angles.** The squared
length after the step is the shrunk squared length plus the squared length of
the gradient step. -/
theorem decay_step_at_right_angles_has_this_length
    {weights gradient : Weights}
    (gradient_is_at_right_angles : inner ℝ gradient weights = 0)
    (learning_rate decay : ℝ) :
    let weights_after_step :=
      (1 - learning_rate * decay) • weights - learning_rate • gradient
    ‖weights_after_step‖ ^ 2
      = (1 - learning_rate * decay) ^ 2 * ‖weights‖ ^ 2
        + learning_rate ^ 2 * ‖gradient‖ ^ 2 := by
  intro weights_after_step
  show ‖(1 - learning_rate * decay) • weights - learning_rate • gradient‖ ^ 2 = _
  rw [norm_sub_sq_real, inner_smul_left, inner_smul_right,
    real_inner_comm gradient weights, gradient_is_at_right_angles, norm_smul,
    norm_smul, mul_pow, mul_pow, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs,
    sq_abs]
  simp

end NormalisedWeights

/-- **Where the length settles.** Let the gradient at length `length` be
`gradient_at_unit_length / length`, as for a scale invariant loss. If a step
with decay leaves the squared length as it was, then the fourth power of the
length is `learning_rate² * gradient_at_unit_length²` over
`learning_rate * decay * (2 - learning_rate * decay)`. -/
theorem length_where_decay_and_the_sideways_step_balance
    {length gradient_at_unit_length learning_rate decay : ℝ}
    (length_pos : 0 < length)
    (decay_is_small : 0 < learning_rate * decay ∧ learning_rate * decay < 2)
    (length_is_unchanged :
      length ^ 2
        = (1 - learning_rate * decay) ^ 2 * length ^ 2
          + learning_rate ^ 2 * (gradient_at_unit_length / length) ^ 2) :
    let shrink_per_step := learning_rate * decay * (2 - learning_rate * decay)
    length ^ 4
      = learning_rate ^ 2 * gradient_at_unit_length ^ 2 / shrink_per_step := by
  intro shrink_per_step
  show length ^ 4
    = learning_rate ^ 2 * gradient_at_unit_length ^ 2
      / (learning_rate * decay * (2 - learning_rate * decay))
  have shrink_pos : 0 < learning_rate * decay * (2 - learning_rate * decay) :=
    mul_pos decay_is_small.1 (by linarith [decay_is_small.2])
  have length_ne_zero : length ≠ 0 := length_pos.ne'
  rw [eq_div_iff shrink_pos.ne']
  have cleared :
      length ^ 2 * length ^ 2
        = (1 - learning_rate * decay) ^ 2 * length ^ 2 * length ^ 2
          + learning_rate ^ 2 * gradient_at_unit_length ^ 2 := by
    have scaled : length ^ 2 * length ^ 2
        = ((1 - learning_rate * decay) ^ 2 * length ^ 2
          + learning_rate ^ 2 * (gradient_at_unit_length / length) ^ 2)
          * length ^ 2 := by
      rw [← length_is_unchanged]
    rw [scaled]
    field_simp
  nlinarith

/-- **Decay pulls two layers into balance.** For the two-weight model
`first_weight * second_weight` with error `error`, one gradient step with
weight decay multiplies the difference of the squares of the weights by
`(1 - learning_rate * decay)² - learning_rate² * error²`. -/
theorem decay_pulls_two_layers_into_balance
    (first_weight second_weight error learning_rate decay : ℝ) :
    let new_first  :=
      (1 - learning_rate * decay) * first_weight
        - learning_rate * error * second_weight
    let new_second :=
      (1 - learning_rate * decay) * second_weight
        - learning_rate * error * first_weight
    let imbalance_after  := new_first ^ 2 - new_second ^ 2
    let imbalance_before := first_weight ^ 2 - second_weight ^ 2
    let factor :=
      (1 - learning_rate * decay) ^ 2 - learning_rate ^ 2 * error ^ 2
    imbalance_after = factor * imbalance_before := by
  intro new_first new_second imbalance_after imbalance_before factor
  show ((1 - learning_rate * decay) * first_weight
        - learning_rate * error * second_weight) ^ 2
      - ((1 - learning_rate * decay) * second_weight
        - learning_rate * error * first_weight) ^ 2
    = ((1 - learning_rate * decay) ^ 2 - learning_rate ^ 2 * error ^ 2)
      * (first_weight ^ 2 - second_weight ^ 2)
  ring

/-- **For small steps the factor is below one in size.** With a decay step
`learning_rate * decay` above zero and at most one, and an error step
`learning_rate * error` below one in size, the factor that multiplies the
imbalance of the two layers is strictly between minus one and one. -/
theorem imbalance_factor_is_below_one_in_size_for_small_steps
    {learning_rate decay error : ℝ}
    (decay_step_pos : 0 < learning_rate * decay)
    (decay_step_le_one : learning_rate * decay ≤ 1)
    (error_step_is_small : |learning_rate * error| < 1) :
    let factor :=
      (1 - learning_rate * decay) ^ 2 - learning_rate ^ 2 * error ^ 2
    |factor| < 1 := by
  intro factor
  show |(1 - learning_rate * decay) ^ 2 - learning_rate ^ 2 * error ^ 2| < 1
  have error_step_squared : learning_rate ^ 2 * error ^ 2 < 1 := by
    have := (sq_lt_one_iff_abs_lt_one (learning_rate * error)).mpr error_step_is_small
    rwa [mul_pow] at this
  have error_step_squared_nonneg : 0 ≤ learning_rate ^ 2 * error ^ 2 := by positivity
  have shrink_below_one : (1 - learning_rate * decay) ^ 2 < 1 := by nlinarith
  have shrink_nonneg : 0 ≤ (1 - learning_rate * decay) ^ 2 := sq_nonneg _
  rw [abs_lt]
  constructor <;> linarith

end SquigglyLine
