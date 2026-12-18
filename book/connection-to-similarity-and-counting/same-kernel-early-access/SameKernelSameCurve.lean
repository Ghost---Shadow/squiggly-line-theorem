/-
Same kernel, same squiggly line.

`../same-kernel/SameKernel.lean` proves that two models with the same kernel give the same
answer at one test point. Applied at every input, the two fitted curves are
the same function. So everything the squiggly line theorem measures on a curve
(its slope limit, its nearest distance to a data point) is the same for both:
the squiggliness of the fit belongs to the kernel, not to the architecture.

The plain English is in `book/connection-to-similarity-and-counting/same-kernel-early-access/README.md`.

* `same_kernel_gives_same_fitted_curve`
* `same_kernel_gives_same_slope_limit_and_nearest_distance`
-/
import «connection-to-similarity-and-counting».«same-kernel».SameKernel
import «the-squiggly-line-theorem».«two-distances».Defs

namespace SquigglyLine

open ContinuousLinearMap
open scoped NNReal

variable {Weights OtherWeights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup OtherWeights] [InnerProductSpace ℝ OtherWeights]
  [CompleteSpace OtherWeights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]
  {predict : Weights →L[ℝ] Outputs}
  {other_predict : OtherWeights →L[ℝ] Outputs}

/-- **Same kernel, same fitted curve.** Two models that start with the same
residual, have the same test row at every input and draw the same curve at
the start, draw the same curve after the fit. -/
theorem same_kernel_gives_same_fitted_curve
    {Inputs : Type*}
    (kernel_inverse : Outputs → Outputs)
    (labels : Outputs)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    (features : Inputs → Weights)
    (other_features : Inputs → OtherWeights)
    (same_test_rows : ∀ input,
      predict (features input) = other_predict (other_features input))
    (same_start_curve : ∀ input,
      inner ℝ (features input) weights
        = inner ℝ (other_features input) other_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let other_linear_predict : LinearPredictor OtherWeights Outputs :=
      other_predict
    let fit := weights + adjoint predict
      (kernel_inverse (GET_RESIDUAL linear_predict labels weights))
    let other_fit := other_weights + adjoint other_predict
      (kernel_inverse (GET_RESIDUAL other_linear_predict labels other_weights))
    let fitted_curve : Model Inputs := fun input =>
      inner ℝ (features input) fit
    let other_fitted_curve : Model Inputs := fun input =>
      inner ℝ (other_features input) other_fit
    fitted_curve = other_fitted_curve := by
  intro linear_predict other_linear_predict fit other_fit fitted_curve
    other_fitted_curve
  funext input
  exact same_kernel_gives_same_final_answer kernel_inverse labels
    same_start_residual (same_test_rows input) (same_start_curve input)

/-- **Same kernel, same squiggly line.** The two fitted curves have the same
slope limits and the same nearest distance to every data point. -/
theorem same_kernel_gives_same_slope_limit_and_nearest_distance
    {Inputs : Type*} [SeminormedAddCommGroup Inputs]
    (kernel_inverse : Outputs → Outputs)
    (labels : Outputs)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    (features : Inputs → Weights)
    (other_features : Inputs → OtherWeights)
    (same_test_rows : ∀ input,
      predict (features input) = other_predict (other_features input))
    (same_start_curve : ∀ input,
      inner ℝ (features input) weights
        = inner ℝ (other_features input) other_weights)
    (slope_limit : ℝ≥0)
    (data_point : DataPoint Inputs) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let other_linear_predict : LinearPredictor OtherWeights Outputs :=
      other_predict
    let fit := weights + adjoint predict
      (kernel_inverse (GET_RESIDUAL linear_predict labels weights))
    let other_fit := other_weights + adjoint other_predict
      (kernel_inverse (GET_RESIDUAL other_linear_predict labels other_weights))
    let fitted_curve : Model Inputs := fun input =>
      inner ℝ (features input) fit
    let other_fitted_curve : Model Inputs := fun input =>
      inner ℝ (other_features input) other_fit
    let same_slope_limit :=
      LipschitzWith slope_limit fitted_curve
        ↔ LipschitzWith slope_limit other_fitted_curve
    let same_nearest_distance :=
      GET_NEAREST_DISTANCE fitted_curve data_point
        = GET_NEAREST_DISTANCE other_fitted_curve data_point
    same_slope_limit ∧ same_nearest_distance := by
  intro linear_predict other_linear_predict fit other_fit fitted_curve
    other_fitted_curve same_slope_limit same_nearest_distance
  have same_curve : fitted_curve = other_fitted_curve :=
    same_kernel_gives_same_fitted_curve kernel_inverse labels
      same_start_residual features other_features same_test_rows
      same_start_curve
  show (LipschitzWith slope_limit fitted_curve
        ↔ LipschitzWith slope_limit other_fitted_curve)
      ∧ GET_NEAREST_DISTANCE fitted_curve data_point
        = GET_NEAREST_DISTANCE other_fitted_curve data_point
  exact ⟨by rw [same_curve], by rw [same_curve]⟩

end SquigglyLine
