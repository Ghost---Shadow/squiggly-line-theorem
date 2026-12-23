/-
Batch norm, layer norm and weight norm are scale invariant, and what that does
to a gradient step. For the page "Symmetries: changes to the weights that leave
the line alone".

In plain English.

* **Standard scores forget a positive scale.** Subtract the mean and divide by
  the standard deviation. Multiply every number by `scale > 0` first: the mean
  and the deviation are multiplied by `scale` too, so the scores are as before.
* **Layer norm** takes standard scores across the entries of one example,
  **batch norm** across the examples of a batch for one entry. The layer in
  front is linear in its weights, so scaling the weights scales what is
  normalised, and the loss does not move. This is for no `eps` in the divisor,
  and for the statistics of the batch in hand.
* **Weight norm** divides the weight vector by its length, which forgets a
  positive scale.
* **A step from `scale • weights`.** The gradient there is the gradient at
  `weights` divided by `scale`
  (`slope_of_a_scale_invariant_loss_is_divided_by_the_scale`). So a step of
  size `rate` from `scale • weights` lands at `scale` times where a step of
  size `rate / scale²` from `weights` lands.

Theorems:
* `standard_scores_forget_a_positive_scale`
* `loss_through_layer_norm_is_scale_invariant`
* `loss_through_batch_norm_is_scale_invariant`
* `loss_through_weight_norm_is_scale_invariant`
* `a_step_from_scaled_weights_is_the_scaled_step_with_the_rate_divided_by_the_scale_squared`
-/
import Mathlib.Analysis.InnerProductSpace.LinearMap
import «connection-to-regularisation-losses-and-games».«symmetries-of-the-weights».NormalisedWeights

namespace SquigglyLine

open Real

section StandardScores

variable {Index : Type*} [Fintype Index]

/-- The mean of a list of numbers. -/
noncomputable def GET_MEAN
    (values : Index → ℝ) : ℝ :=
  (∑ i, values i) / Fintype.card Index

/-- The standard deviation of a list of numbers. -/
noncomputable def GET_STANDARD_DEVIATION
    (values : Index → ℝ) : ℝ :=
  √((∑ i, (values i - GET_MEAN values) ^ 2) / Fintype.card Index)

/-- Each number, less the mean, over the standard deviation.
Python: `(values - values.mean()) / values.std()`. -/
noncomputable def TAKE_STANDARD_SCORES
    (values : Index → ℝ) : Index → ℝ :=
  fun i => (values i - GET_MEAN values) / GET_STANDARD_DEVIATION values

/-- **Standard scores forget a positive scale.** -/
theorem standard_scores_forget_a_positive_scale
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (values : Index → ℝ) :
    let scaled_scores := TAKE_STANDARD_SCORES fun i => scale * values i
    let scores := TAKE_STANDARD_SCORES values
    scaled_scores = scores := by
  intro scaled_scores scores
  have mean : GET_MEAN (fun i => scale * values i) = scale * GET_MEAN values := by
    simp only [GET_MEAN, ← Finset.mul_sum, mul_div_assoc]
  have deviation : GET_STANDARD_DEVIATION (fun i => scale * values i)
      = scale * GET_STANDARD_DEVIATION values := by
    simp only [GET_STANDARD_DEVIATION, mean, ← mul_sub, mul_pow, ← Finset.mul_sum, mul_div_assoc]
    rw [Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq scale_pos.le]
  funext i
  simp only [scaled_scores, scores, TAKE_STANDARD_SCORES, mean, deviation, ← mul_sub]
  exact mul_div_mul_left _ _ scale_pos.ne'

end StandardScores

section Layers

variable {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
variable {Examples Entries : Type*} [Fintype Examples] [Fintype Entries]

/-- **Layer norm.** Any loss read after standard scores across the entries of
each example is scale invariant in the weights of the linear layer in front. -/
theorem loss_through_layer_norm_is_scale_invariant
    (layer : Weights →ₗ[ℝ] (Examples → Entries → ℝ))
    (loss : (Examples → Entries → ℝ) → ℝ) :
    let loss_of_weights : Weights → ℝ := fun weights =>
      loss fun example_index => TAKE_STANDARD_SCORES (layer weights example_index)
    IS_SCALE_INVARIANT loss_of_weights := by
  intro loss_of_weights scale scale_pos weights
  show loss_of_weights (scale • weights) = loss_of_weights weights
  refine congrArg loss (funext fun example_index => ?_)
  have scaled : layer (scale • weights) example_index
      = fun entry => scale * layer weights example_index entry := by
    funext entry
    simp [map_smul]
  rw [scaled]
  exact standard_scores_forget_a_positive_scale scale_pos _

/-- **Batch norm.** Any loss read after standard scores across the batch, entry
by entry, is scale invariant in the weights of the linear layer in front. -/
theorem loss_through_batch_norm_is_scale_invariant
    (layer : Weights →ₗ[ℝ] (Examples → Entries → ℝ))
    (loss : (Entries → Examples → ℝ) → ℝ) :
    let loss_of_weights : Weights → ℝ := fun weights =>
      loss fun entry => TAKE_STANDARD_SCORES fun example_index => layer weights example_index entry
    IS_SCALE_INVARIANT loss_of_weights := by
  intro loss_of_weights scale scale_pos weights
  show loss_of_weights (scale • weights) = loss_of_weights weights
  refine congrArg loss (funext fun entry => ?_)
  have scaled : (fun example_index => layer (scale • weights) example_index entry)
      = fun example_index => scale * layer weights example_index entry := by
    funext example_index
    simp [map_smul]
  rw [scaled]
  exact standard_scores_forget_a_positive_scale scale_pos _

/-- **Weight norm.** Any loss of the weights divided by their length is scale
invariant. -/
theorem loss_through_weight_norm_is_scale_invariant
    (loss : Weights → ℝ) :
    let loss_of_weights : Weights → ℝ := fun weights => loss (‖weights‖⁻¹ • weights)
    IS_SCALE_INVARIANT loss_of_weights := by
  intro loss_of_weights scale scale_pos weights
  show loss (‖scale • weights‖⁻¹ • (scale • weights)) = loss (‖weights‖⁻¹ • weights)
  rw [norm_smul, Real.norm_of_nonneg scale_pos.le, smul_smul, mul_inv, mul_comm scale⁻¹,
    mul_assoc, inv_mul_cancel₀ scale_pos.ne', mul_one]

/-- **A step from longer weights is a smaller step.** Let `slope` be the slope
of a scale invariant loss at `weights`, so that `gradient` is the vector with
`slope change = ⟪gradient, change⟫`. Then at `scale • weights` the slope is
given by `gradient / scale`, and a step of size `rate` from there lands at
`scale` times where a step of size `rate / scale²` from `weights` lands. -/
theorem a_step_from_scaled_weights_is_the_scaled_step_with_the_rate_divided_by_the_scale_squared
    {loss : Weights → ℝ}
    (loss_is_scale_invariant : IS_SCALE_INVARIANT loss)
    {weights gradient : Weights}
    (loss_has_gradient : HasFDerivAt loss (innerSL ℝ gradient) weights)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (rate : ℝ) :
    let scaled_gradient := scale⁻¹ • gradient
    HasFDerivAt loss (innerSL ℝ scaled_gradient) (scale • weights) ∧
      scale • weights - rate • scaled_gradient
        = scale • (weights - (rate / scale ^ 2) • gradient) := by
  intro scaled_gradient
  constructor
  · have divided := slope_of_a_scale_invariant_loss_is_divided_by_the_scale
      loss_is_scale_invariant loss_has_gradient scale_pos
    have same : innerSL ℝ scaled_gradient = scale⁻¹ • innerSL ℝ gradient := by
      ext change
      simp [scaled_gradient, inner_smul_left]
    rw [same]
    exact divided
  · have rates : scale * (rate / scale ^ 2) = rate * scale⁻¹ := by
      field_simp
    simp only [scaled_gradient, smul_sub, smul_smul, rates]

end Layers

end SquigglyLine
