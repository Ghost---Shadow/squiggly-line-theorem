/-
Which training rules see only the kernel: momentum and weight decay do, Adam
does not.

A rotation of the weights is a map that keeps lengths and angles (a linear
isometry). Rotated features give the same kernel.

The plain English of the proofs.

* **Momentum and weight decay.** Each step adds up vectors: the pulled back
  error, the weights and the velocity. A rotation of a sum is the sum of the
  rotations, and pulling an error back through rotated features gives the
  rotated pull. So by induction the rotated run has the rotated weights and the
  rotated velocity at every step, and a rotation does not change an inner
  product. The data may differ from step to step, so this covers minibatches.
* **Adam.** Adam divides each coordinate of the step by its own size. From zero,
  with one training point with features `(1, 0)` and label 1, the gradient lies
  along the first axis, and the step makes the answer `rate / (1 + tolerance)`.
  Rotate the features to `(3/5, 4/5)`. Now both coordinates have a gradient and
  both are divided by their own size, and the answer is
  `rate * ((9/25) / (3/5 + tolerance) + (16/25) / (4/5 + tolerance))`, which is
  larger, since each denominator is smaller than `1 + tolerance` and the two
  numerators add up to 1.
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import «connection-to-similarity-and-counting».«same-kernel».SameKernel

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights OtherWeights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup OtherWeights] [InnerProductSpace ℝ OtherWeights]
  [CompleteSpace OtherWeights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- One step of gradient descent with momentum and weight decay, on the weights
and the velocity.
PyTorch: `torch.optim.SGD(lr=..., momentum=..., weight_decay=...)`. -/
noncomputable def TAKE_HEAVY_STEP
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate momentum decay : ℝ)
    (state : Weights × Weights) : Weights × Weights :=
  let push := adjoint predict (labels - predict state.1) - decay • state.1
  let velocity := momentum • state.2 + push
  (state.1 + learning_rate • velocity, velocity)

/-- The state after several steps, where each step may see its own data. -/
noncomputable def RUN_HEAVY_STEPS
    (predicts : ℕ → Weights →L[ℝ] Outputs)
    (labels : ℕ → Outputs)
    (learning_rate momentum decay : ℝ)
    (start : Weights × Weights) : ℕ → Weights × Weights
  | 0 => start
  | step + 1 =>
      TAKE_HEAVY_STEP (predicts step) (labels step) learning_rate momentum decay
        (RUN_HEAVY_STEPS predicts labels learning_rate momentum decay start step)

/-- **Rotated features give equal answers under momentum and weight decay.**
Rotate the features, the start weights and the start velocity. The answer at
every input is then the same after every step, even when every step sees its own
data. -/
theorem rotated_features_give_equal_answers_under_momentum_and_weight_decay
    (rotation : Weights ≃ₗᵢ[ℝ] OtherWeights)
    (predicts : ℕ → Weights →L[ℝ] Outputs)
    (labels : ℕ → Outputs)
    (learning_rate momentum decay : ℝ)
    (weights velocity features : Weights)
    (step_count : ℕ) :
    let other_predicts := fun step => (predicts step).comp
      (rotation.symm.toContinuousLinearEquiv : OtherWeights →L[ℝ] Weights)
    let trained := RUN_HEAVY_STEPS predicts labels learning_rate momentum decay
      (weights, velocity) step_count
    let other_trained := RUN_HEAVY_STEPS other_predicts labels learning_rate
      momentum decay (rotation weights, rotation velocity) step_count
    inner ℝ (rotation features) other_trained.1 = inner ℝ features trained.1 := by
  intro other_predicts trained other_trained
  have pulled_back : ∀ (step : ℕ) (error : Outputs),
      adjoint (other_predicts step) error
        = rotation (adjoint (predicts step) error) := by
    intro step error
    refine ext_inner_right ℝ fun direction => ?_
    rw [adjoint_inner_left]
    have moved : inner ℝ (rotation (adjoint (predicts step) error)) direction
        = inner ℝ (adjoint (predicts step) error) (rotation.symm direction) := by
      rw [← rotation.inner_map_map (adjoint (predicts step) error),
        rotation.apply_symm_apply]
    rw [moved, adjoint_inner_left]
    rfl
  have same_run : ∀ count,
      RUN_HEAVY_STEPS other_predicts labels learning_rate momentum decay
          (rotation weights, rotation velocity) count
        = (rotation (RUN_HEAVY_STEPS predicts labels learning_rate momentum decay
              (weights, velocity) count).1,
            rotation (RUN_HEAVY_STEPS predicts labels learning_rate momentum decay
              (weights, velocity) count).2) := by
    intro count
    induction count with
    | zero => rfl
    | succ previous earlier =>
      have same_outputs : ∀ some_weights,
          other_predicts previous (rotation some_weights)
            = predicts previous some_weights := by
        intro some_weights
        simp [other_predicts]
      simp only [RUN_HEAVY_STEPS, TAKE_HEAVY_STEP, earlier, same_outputs, pulled_back,
        map_add, map_sub, map_smul]
  simp only [other_trained, same_run, trained]
  exact rotation.inner_map_map _ _

/-- One coordinate of the first step of Adam from zero moments, with the bias
correction: `rate * mean / (√mean_square + tolerance)`.
PyTorch: `torch.optim.Adam(lr=..., betas=..., eps=...)`, first step. -/
noncomputable def TAKE_FIRST_ADAM_STEP
    (learning_rate first_decay second_decay tolerance gradient : ℝ) : ℝ :=
  let mean := (1 - first_decay) * gradient / (1 - first_decay)
  let mean_square := (1 - second_decay) * gradient ^ 2 / (1 - second_decay)
  learning_rate * (mean / (Real.sqrt mean_square + tolerance))

/-- **One example where Adam gives different answers.** One training point with
label 1, start weights zero. With features `(1, 0)` the answer at that point
after one step of Adam differs from the answer with the features rotated to
`(3/5, 4/5)`, although the two have the same kernel (the squared length is 1 in
both). -/
theorem one_step_of_adam_on_rotated_features_gives_a_different_answer
    {learning_rate first_decay second_decay tolerance : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (first_decay_lt_one : first_decay < 1)
    (second_decay_lt_one : second_decay < 1)
    (tolerance_nonneg : 0 ≤ tolerance) :
    let step := TAKE_FIRST_ADAM_STEP learning_rate first_decay second_decay tolerance
    let answer := 1 * step 1 + 0 * step 0               -- features (1, 0): the pulled back error is (1, 0)
    let rotated_answer :=
      3 / 5 * step (3 / 5) + 4 / 5 * step (4 / 5)       -- features (3/5, 4/5): the same, rotated
    (1 : ℝ) ^ 2 + 0 ^ 2 = (3 / 5) ^ 2 + (4 / 5) ^ 2 ∧ answer < rotated_answer := by
  intro step answer rotated_answer
  refine ⟨by norm_num, ?_⟩
  have step_is : ∀ gradient : ℝ, 0 ≤ gradient →
      step gradient = learning_rate * (gradient / (gradient + tolerance)) := by
    intro gradient gradient_nonneg
    have first_ne_zero : 1 - first_decay ≠ 0 := by linarith
    have second_ne_zero : 1 - second_decay ≠ 0 := by linarith
    simp only [step, TAKE_FIRST_ADAM_STEP]
    rw [mul_div_cancel_left₀ _ first_ne_zero, mul_div_cancel_left₀ _ second_ne_zero,
      Real.sqrt_sq gradient_nonneg]
  have first_part :
      (9 / 25) / (1 + tolerance) < (9 / 25) / (3 / 5 + tolerance) :=
    div_lt_div_of_pos_left (by norm_num) (by linarith) (by linarith)
  have second_part :
      (16 / 25) / (1 + tolerance) < (16 / 25) / (4 / 5 + tolerance) :=
    div_lt_div_of_pos_left (by norm_num) (by linarith) (by linarith)
  have together :
      1 / (1 + tolerance)
        < (9 / 25) / (3 / 5 + tolerance) + (16 / 25) / (4 / 5 + tolerance) := by
    have the_parts_add_to_one :
        (9 / 25) / (1 + tolerance) + (16 / 25) / (1 + tolerance)
          = 1 / (1 + tolerance) := by
      rw [← add_div]
      norm_num
    linarith
  have scaled := mul_lt_mul_of_pos_left together learning_rate_pos
  simp only [answer, rotated_answer]
  rw [step_is 1 zero_le_one, step_is (3 / 5) (by norm_num), step_is (4 / 5) (by norm_num)]
  calc 1 * (learning_rate * (1 / (1 + tolerance)))
          + 0 * step 0
        = learning_rate * (1 / (1 + tolerance)) := by ring
    _ < learning_rate
          * ((9 / 25) / (3 / 5 + tolerance) + (16 / 25) / (4 / 5 + tolerance)) := scaled
    _ = 3 / 5 * (learning_rate * ((3 / 5) / (3 / 5 + tolerance)))
          + 4 / 5 * (learning_rate * ((4 / 5) / (4 / 5 + tolerance))) := by ring

end SquigglyLine
