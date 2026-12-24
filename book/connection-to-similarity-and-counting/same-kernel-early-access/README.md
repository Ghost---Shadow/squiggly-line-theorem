# Same kernel, same predictions (early access)

**Proofs:** [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean), [`SameKernel.lean`](../same-kernel/SameKernel.lean), [`SameKernelSameCurve.lean`](SameKernelSameCurve.lean), [`NearlySameKernel.lean`](NearlySameKernel.lean), [`EveryStep.lean`](EveryStep.lean), [`TrainingRules.lean`](TrainingRules.lean).
**Experiments:** [`same_kernel.ipynb`](same_kernel.ipynb), with the predictions written before the first run in [`PREDICTIONS-same-kernel.md`](PREDICTIONS-same-kernel.md); two more pictures in [`every_step_pictures.ipynb`](every_step_pictures.ipynb), with [their predictions](PREDICTIONS-same-kernel-every-step.md).
**In the repository:** the chapter [Same kernel, same predictions](../same-kernel/README.md) tells the first part of this story more gently.

> **Why it matters.** Agreement of kernels on the training points is not the whole story at a new input.
> This page says what else is needed.
>
> **Where it fits.** The fuller page behind [Same kernel, same predictions](../same-kernel/README.md),
> marked early access.

> Take two models that are linear in their weights. Give them the same
> labels, the same learning rate, the same kernel on the training points,
> the same kernel between each new input and the training points, and the
> same outputs at the start. Then plain gradient descent gives them the
> same predictions after every step, whatever their weights are and however
> many they have. That is **proved** in Lean. When the kernels only nearly
> agree, the two fits differ by at most a bound, **proved**, which grows as
> the kernels get close to losing a direction.
>
> None of this is a theorem about networks trained in every layer. In one
> small test on such networks, the alignment of their last layers did
> **not** predict how well their outputs agreed: that prediction **failed**.

**How to read this page.** Sections 1 and 2 give the idea and an example by
hand. Sections 3 to 9 are about the same kernel, sections 10 to 12 about
nearly the same kernel: each theorem has its plain words, the Lean
statement, why it is true, and a measured picture. Sections 13 and 14 test
what no theorem covers. Section 15 says what to do with it. Read a theorem's
plain words first and its Lean statement only if you want the exact
hypotheses.

**Prerequisites.** Vectors, matrices and inner products. A kernel is
explained in Section 1; the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) has more.

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from the notebook), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

## 1. The idea

The platonic representation hypothesis says that different networks, trained
in different ways and even on different kinds of data, are drifting towards
the same way of representing the world (**recollected** [@huh2024platonic]).
"The same way" is measured with kernels: for each pair of inputs, how alike
does the network think they are?

That is a claim about real networks, and nothing here proves it. What can be
asked is what it would buy. If two models have the same kernel, do they
behave the same?

**The words.** A model **linear in its weights** answers a new input with
`features · weights`, where the features depend on the input and not on the
weights. A Fourier series with trainable coefficients is one. So is the last
layer of a network whose other layers are frozen.

- The **kernel** on the training points is the table of `features · features`
  for every pair of training points.
- The **test row** of a new input is the same quantity between that input and
  each training point. It is the extra row the table would have.
- The **residual** is the list of training errors, label minus output.

The kernel on the training points alone is **not** enough. A new input needs
its test row too. "Same kernel" for predictions means the same kernel between
any input and the training points.

## 2. An example you can do by hand

One training point, with label 10. Both models start with all weights at
zero. The learning rate is 0.02.

- **Model A** has two weights. The training point has features `(3, 4)`, the
  test point `(1, 0)`.
- **Model B** has one weight. The training point has feature 5, the test
  point 0.6.

The kernel is `3×3 + 4×4 = 25` for A and `5×5 = 25` for B. The test row is
`1×3 + 0×4 = 3` for A and `0.6×5 = 3` for B.

| step | residual | A's weights | B's weight | A's test answer | B's test answer |
|---|---|---|---|---|---|
| 0 | 10 | (0, 0) | 0 | 0 | 0 |
| 1 | 5 | (0.6, 0.8) | 1 | 0.6 | 0.6 |
| 2 | 2.5 | (0.9, 1.2) | 1.5 | 0.9 | 0.9 |
| 3 | 1.25 | (1.05, 1.4) | 1.75 | 1.05 | 1.05 |

The weights have nothing in common. The test answers are equal, because both
move by `0.02 × test_row × residual`.

![A schematic diagram in three panels drawn by the notebook from the numbers of the example. Left: model A has two weights and moves along a line from (0, 0) through (0.6, 0.8) and (0.9, 1.2) to (1.05, 1.4). Middle: model B has one weight and goes 0, 1, 1.5, 1.75. Right: the answers of both models at the test point, 0, 0.6, 0.9, 1.05, lie on each other.](two-models-one-answer.png)

*Diagram drawn by the section "Diagrams" of [`same_kernel.ipynb`](same_kernel.ipynb). Look at the two weight spaces, then at the right panel.*

## 3. Same predictions at every step

This is the main result.

**In plain words.** Two models linear in their weights. Same kernel on the
training points, same test row at a new input, same labels, same learning
rate, same residual at the start, same answer at the new input at the start.
Then after any number of steps of gradient descent they give the same answer
there.

```lean
theorem same_kernel_gives_same_predictions
    (same_kernel : ∀ vector,
      predict (adjoint predict vector)
        = other_predict (adjoint other_predict vector))
    (labels : Outputs)
    (learning_rate : ℝ)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    {features : Weights}
    {other_features : OtherWeights}
    (same_test_row : predict features = other_predict other_features)
    (same_start_answer :
      inner ℝ features weights = inner ℝ other_features other_weights)
    (step_count : ℕ) :
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights
    let other_trained_weights :=
      (TAKE_GRADIENT_STEP other_predict labels learning_rate)^[step_count]
        other_weights
    let answer       := inner ℝ features trained_weights
    let other_answer := inner ℝ other_features other_trained_weights
    answer = other_answer := by
```

*Read aloud:* what the kernel, the test row and the start fix, the weights
cannot change.

**Exactly what is assumed.** Each model is linear in its weights, and the two
weight spaces may differ. The training is full-batch gradient descent on half
the squared error, with one learning rate for both and nothing else: no
momentum, no Adam, no weight decay, no minibatches (Section 13 is about
those). The learning rate may be any number: if the training diverges, both
diverge together. A start at all zero weights gives both "same start"
hypotheses at once.

**Why it is true.** By induction on the steps. At step 0 the answers are
equal by assumption. One step adds `learning_rate × test_row · residual` to
each answer (Section 4). The test rows are equal by assumption, and the
residuals stay equal because they follow the kernel only (Section 5). Equal
answers plus equal additions are equal answers.

![Largest gap between model A's answers and the other models' answers at 200 new inputs against gradient steps, on a log scale. The two models with the same kernel stay near 1e-15. Controls with another kernel, another test row or another start answer jump to between 0.2 and 0.7 and stay. The control with another learning rate starts near 0.07 and falls back to rounding level by step 2000.](gap-between-predictions-at-every-step.png)

**Measured** (one seed; 12 training points; model A is a sum of waves with 25
weights, R is A with its features rotated, M has 70 weights and the same
kernel): over 2000 steps the largest gap was `4.4e-15`, while the answers
themselves moved by up to 1.16. All four controls broke it: another kernel
(gap 0.24), the same kernel with another test row (0.64), another start
answer (0.50), another learning rate (0.073 at step 10). The last gap closes
again by step 2000, because both runs reach the same fit: the learning rate
changes the path, not where it ends here.

**Key takeaway.** Under these hypotheses a model is its kernel, at every
step.

## 4. One step

**In plain words.** One gradient step changes the answer at a new input by the
learning rate times the test row matched against the residual.

```lean
theorem gradient_step_moves_a_prediction_through_the_kernel
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights)
    (features : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let stepped_weights :=
      TAKE_GRADIENT_STEP predict labels learning_rate weights
    let answer_after  := inner ℝ features stepped_weights
    let answer_before := inner ℝ features weights
    let test_row      := predict features  -- how alike the test point is to each training point
    let residual      := GET_RESIDUAL linear_predict labels weights
    let correction    := learning_rate * inner ℝ test_row residual
    answer_after = answer_before + correction := by
```

*Read aloud:* the weights move, but the answer only hears about it through the
test row.

**Why it is true.** A step adds `learning_rate × features_matrix.T · residual`
to the weights. The answer is an inner product with the weights. Move the
transpose to the other side of the inner product and it becomes the test row.

![Two scatter panels of the measured change of a test answer against the learning rate times the test row matched with the residual. For plain gradient descent the points lie on the line of equality; with weight decay 0.1 they also look close to the line but differ by up to 0.049.](one-step-through-the-test-row.png)

**Measured** (200 random weight vectors; the step taken by `torch.optim.SGD`,
not by the formula): the two agree to `3.1e-15`. The control, weight decay
0.1, is off by up to 0.049. The eye cannot see that on the graph; the number
can.

**Key takeaway.** The one place the weights enter an answer's change is the
test row.

## 5. Same errors

**In plain words.** On the training points, one step turns the residual `r`
into `r - learning_rate × K r`. So two models with the same kernel and the
same residual at the start have the same residual at every step.

```lean
theorem gradient_step_changes_residual_by_the_kernel
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let stepped_weights :=
      TAKE_GRADIENT_STEP predict labels learning_rate weights
    let residual_after := GET_RESIDUAL linear_predict labels stepped_weights
    let residual_before := GET_RESIDUAL linear_predict labels weights
    let kernel_applied  := predict (adjoint predict residual_before)  -- `K r`, with `K = A A†`
    residual_after = residual_before - learning_rate • kernel_applied := by
```

```lean
theorem same_kernel_gives_same_training_path
    (same_kernel : ∀ vector,
      predict (adjoint predict vector)
        = other_predict (adjoint other_predict vector))
    (labels : Outputs)
    (learning_rate : ℝ)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let other_linear_predict : LinearPredictor OtherWeights Outputs :=
      other_predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights
    let other_trained_weights :=
      (TAKE_GRADIENT_STEP other_predict labels learning_rate)^[step_count]
        other_weights
    let residual       := GET_RESIDUAL linear_predict labels trained_weights
    let other_residual :=
      GET_RESIDUAL other_linear_predict labels other_trained_weights
    residual = other_residual := by
```

*Read aloud:* training errors follow the kernel only.

**Why it is true.** Apply Section 4 at every training point at once: the test
rows become the kernel. Then repeat.

![Size of the training errors against gradient steps for three models with the same kernel, whose curves lie on each other, and a control with another kernel, whose curve is a little lower for most of the run.](training-errors-step-by-step.png)

**Measured:** for A, R and M the residuals agree to `1.0e-15` over 2000 steps,
and each step matches `r - learning_rate × K r` to `5.1e-16`. The control with
another kernel parts from them by up to 0.058.

**Key takeaway.** Two models with one kernel have one training curve.

## 6. The same answer at the end

**In plain words.** The fit that training heads for is the start weights plus
`features_matrix.T · K⁻¹ · residual`. Its answer at a new input depends on the
start answer, the test row and the residual.

```lean
theorem same_kernel_gives_same_final_answer
    (kernel_inverse : Outputs → Outputs)
    (labels : Outputs)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    {features : Weights}
    {other_features : OtherWeights}
    (same_test_row : predict features = other_predict other_features)
    (same_start_answer :
      inner ℝ features weights = inner ℝ other_features other_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let other_linear_predict : LinearPredictor OtherWeights Outputs :=
      other_predict
    let fit := weights + adjoint predict
      (kernel_inverse (GET_RESIDUAL linear_predict labels weights))
    let other_fit := other_weights + adjoint other_predict
      (kernel_inverse (GET_RESIDUAL other_linear_predict labels other_weights))
    let answer       := inner ℝ features fit
    let other_answer := inner ℝ other_features other_fit
    answer = other_answer := by
```

*Read aloud:* equal start, equal test row, equal residual, and one shared
`kernel_inverse` give equal answers.

**Read the hypotheses.** There is **no** same-kernel hypothesis here.
`kernel_inverse` is any function, and the same one is used for both models.
The expression called `fit` is a fit, one that passes through the labels, only
when `kernel_inverse` really inverts that model's kernel. So the theorem says
what the page needs when the two kernels are equal and invertible. The theorem
also does not say that gradient descent gets there.

**Why it is true.** The answer is `start answer + test_row ·
kernel_inverse(residual)`, and each of the three pieces is shared.

![Three scatter panels of answers at the fit against model A's answers at 200 new inputs. The model with the same kernel lies on the line of equality. The control with another test row is scattered around it. Model C, with the same test rows but another kernel and A's inverse, lies on the line although its fit misses the labels.](final-answers-agree.png)

**Measured:** A, R and M agree to `1.2e-15`, and each passes through the labels
to `1.1e-15`. With another test row the answers differ by up to 0.64. Model C
has A's test rows but a kernel that differs from A's by 1.5 (operator norm).
Given A's inverse it answers as A does, to `1.6e-15`, and its "fit" misses the
labels by up to 0.59: the warning above is real. Gradient descent from zero
came within `4.3e-15` of the formula after 1712 steps at a learning rate of one
over the largest strength (**measured**). That it always does is the next
theorem.

### Gradient descent gets there, below the edge

The **edge** is the rate at which `rate × ‖predict‖²` reaches 2. The floor is
a number with `floor × ‖v‖² ≤ ‖adjoint predict v‖²`: the smallest eigenvalue
of the kernel, or anything below it.

```lean
theorem gradient_descent_tends_to_the_fit_formula_below_the_edge
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {floor learning_rate : ℝ}
    (floor_pos : 0 < floor)
    (learning_rate_pos : 0 < learning_rate)
    (below_the_edge : learning_rate * ‖predict‖ ^ 2 < 2)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights := fun step_count : ℕ =>
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights
    let fit := weights + adjoint predict
      (kernel_inverse (GET_RESIDUAL linear_predict labels weights))
    Tendsto trained_weights atTop (𝓝 fit) := by
```

*Read aloud:* with a positive floor and a rate below the edge, the weights tend
to the start plus the pulled back inverse kernel applied to the start error.

**Why it is true.** One step takes away at least a fixed share of the squared
error (`below_the_edge_a_step_shrinks_the_squared_error_by_a_fixed_share`). The
weights never leave the directions that the data can pull them in, and there the
distance to the fit is at most the error over `√floor`.

![Distance of the weights to the fit formula against gradient steps, on log scales, for one linear model. At a rate times squared size of the features of 1.5, below the edge, the distance falls from 4.4 to rounding level. At 2.1, above the edge, it grows without limit.](limit-below-the-edge.png)

A graph drawn by [`every_step_pictures.ipynb`](every_step_pictures.ipynb) (**measured**, one seed, 8 training points,
20 weights): from 4.4 the distance falls to 2e-14 below the edge and grows to 9e7 above it.

**Key takeaway.** At the end too, only the test row and the errors matter.

## 7. The same distance to go

**In plain words.** The **travel** is the distance in weight space from the
start to the nearest weights that fit. Two models with the same invertible
kernel and the same start residual have the same travel, although their weight
spaces differ.

```lean
theorem same_kernel_gives_same_travel
    (same_kernel : ∀ vector,
      predict (adjoint predict vector)
        = other_predict (adjoint other_predict vector))
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let other_linear_predict : LinearPredictor OtherWeights Outputs :=
      other_predict
    let travel       := GET_TRAVEL linear_predict labels weights
    let other_travel := GET_TRAVEL other_linear_predict labels other_weights
    travel = other_travel := by
```

*Read aloud:* same kernel, same errors, same length of trip.

**Why it is true.** The squared travel is `residual · K⁻¹ residual`
(`travel_depends_on_the_kernel_only`), and no weight appears in it.

![Bar chart of the distance from the start weights to the fit: 1.8202 for the models with 25 weights, rotated, and with 70 weights, and 1.9006 for a control with another kernel.](travel-of-three-models.png)

**Measured:** travel 1.8202 for A, R and M, equal to the last digit printed.
The control with another kernel travels 1.9006, 4.4% more.

**Key takeaway.** Adding weights without changing the kernel does not shorten
the trip.

## 8. The same fitted curve

**In plain words.** Apply Section 6 at every input. If the test rows agree at
every input, the start curves agree at every input and the start residuals
agree, the two fitted curves are the same function.

```lean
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
```

*Read aloud:* one set of test rows and one start curve give one fitted curve.

**Why it is true.** It is the theorem of Section 6, once for each input. The
same warning holds: these are fits only when `kernel_inverse` inverts the
kernels.

![Fitted curves through 12 training points. The curves of the models with 25 weights, rotated and with 70 weights lie on each other. A control that starts from another curve, equal to zero at the training points, passes through the same points but wiggles away between them.](fitted-curves-and-a-different-start.png)

**Measured** (1000 inputs): the three curves agree to `1.3e-15`. The control
starts from a curve that is zero at every training point and not elsewhere.
Its kernel, test rows and start residual are A's, and its fitted curve differs
by up to 0.50. So "same start curve" is needed: what a model draws where there
is no data at the start stays in the fit.

**Key takeaway.** Between the data points, the start counts as much as the
kernel.

## 9. The same squiggly line

**In plain words.** Same curve, so same slope limit and same nearest distance
from any data point to the curve.

```lean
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
```

*Read aloud:* what the squiggly line theorem measures on the fitted curve is
the same for both.

**Why it is true.** Section 8 says the two curves are one function.

![Three bar charts for models A, R, M and a control with another kernel. Steepest slope 8.734 for A, R and M and 8.580 for the control. Mean nearest distance 0.070 and 0.069. Mean vertical error 0.242 and 0.243.](slope-and-distance.png)

**Measured** (steepest slope on 20 001 inputs, 20 new noisy data points): A, R
and M have slope 8.734 (they agree to `9.7e-13`), mean nearest distance 0.0697
and mean vertical error 0.2422. The control with another kernel has slope
8.580, mean nearest distance 0.0688 and mean vertical error 0.2429; one of its
nearest distances differs from A's by 0.012. (It is a different model, not a
better one: one seed, 20 points.)

**Key takeaway.** Within models linear in their weights, the squiggliness of
the fit belongs to the kernel and the start, not to the weights.

## 10. Nearly the same kernel, nearly the same curve

Real kernels agree only roughly. At the training points both fits pass through
the labels, so there is nothing to bound there. The question is about a new
input.

**The setting.** Each model has its kernel `K` on the training points and, for
a new input, its test row `k`. Both start from the same curve and have the same
residual `r`. The fitted answer is `start + k · K⁻¹ r`. The **floor** `s` of a
kernel is the least it stretches any vector (for a symmetric kernel, its
smallest eigenvalue), so that `‖K⁻¹ v‖ ≤ ‖v‖ / s`. The **gap** `δ` is the most
the two kernels differ on a unit vector (the operator norm of the difference).

**In plain words.** The two fitted curves differ by at most

```
‖k1 − k2‖ × ‖r‖ / s1   +   ‖k2‖ × δ × ‖r‖ / (s1 × s2)
```

The first term is the price of different test rows, the second of different
kernels.

```lean
theorem nearly_same_kernel_gives_nearly_same_fitted_curve
    {Inputs : Type*}
    (predict : Weights →L[ℝ] Outputs)
    (other_predict : OtherWeights →L[ℝ] Outputs)
    (kernel_inverse other_kernel_inverse : Outputs →L[ℝ] Outputs)
    {floor other_floor gap : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (inverse_undoes_kernel : ∀ vector,
      kernel_inverse (predict (adjoint predict vector)) = vector)
    (other_kernel_undoes_inverse : ∀ vector,
      other_predict (adjoint other_predict (other_kernel_inverse vector))
        = vector)
    (inverse_is_bounded : ∀ vector,
      ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor)
    (other_inverse_is_bounded : ∀ vector,
      ‖other_kernel_inverse vector‖ ≤ ‖vector‖ / other_floor)
    (kernels_are_near : ∀ vector,
      ‖predict (adjoint predict vector)
          - other_predict (adjoint other_predict vector)‖ ≤ gap * ‖vector‖)
    (residual : Outputs)
    (weights : Weights)
    (other_weights : OtherWeights)
    (features : Inputs → Weights)
    (other_features : Inputs → OtherWeights)
    (same_start_curve : ∀ input,
      inner ℝ (features input) weights
        = inner ℝ (other_features input) other_weights)
    (input : Inputs) :
    let fit := weights + adjoint predict (kernel_inverse residual)
    let other_fit :=
      other_weights + adjoint other_predict (other_kernel_inverse residual)
    let test_row := predict (features input)
    let other_test_row := other_predict (other_features input)
    |inner ℝ (features input) fit - inner ℝ (other_features input) other_fit|
      ≤ ‖test_row - other_test_row‖ * ‖residual‖ / floor
        + ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
```

*Read aloud:* close test rows and close kernels give close curves, provided
neither kernel is nearly flat in some direction.

**By hand, far from trouble.** One training point. `K1 = 1`, `K2 = 1.1`, test
rows 0.5 and 0.6, residual 2. The corrections are `0.5 × 2 / 1 = 1` and
`0.6 × 2 / 1.1 = 1.091`. They differ by 0.091. The bound is
`0.1 × 2 / 1 + 0.6 × 0.1 × 2 / 1.1 = 0.2 + 0.109 = 0.309`.

**By hand, with small kernels.** `K1 = 0.01`, `K2 = 0.011`, test row 0.5 for
both, residual 2. The corrections are `0.5 × 2 / 0.01 = 100` and
`0.5 × 2 / 0.011 = 90.9`. **Two kernels that differ by 0.001, which is a tenth
of their own size, draw curves that are 9.09 apart at this input.** The second
term is `0.5 × 0.001 × 2 / (0.01 × 0.011) = 9.09`, and it is met exactly.

**Why it is true.** The start curves cancel. What is left is
`k1 · K1⁻¹ r − k2 · K2⁻¹ r`. Add and subtract `k2 · K1⁻¹ r`. One piece has the
difference of the rows, the other the difference of the inverses (Sections 11
and 12).

![Top: the fitted curve of model A and of a model whose wave frequencies are stretched by 0.3 per cent, which lie almost on each other. Bottom, on a log scale: the observed difference of the two curves, at most 0.018, and the proved bound, about 10.](fitted-curves-nearly-same-kernel.png)

**Measured** (500 pairs of random feature models, 2 to 9 training points, 100
new inputs each): the difference was never above the bound, and came as close
as 0.995 of it; the median was 0.020 of it. In the example drawn (kernel gap
0.072, floor 0.28) the curves differ by at most 0.018 while the bound is about
10. The control, the bound without its second term, is broken by the
small-kernel example above (9.09 against 0). Both one-point examples came out
as written.

**What it does not say.** The bound is an upper limit: the curves need not
differ. It is about the two fits, not about the steps on the way, and each
kernel must be invertible.

**Key takeaway.** A small kernel gap is only small compared with the floor.

### The bound on the inverse, from the smallest eigenvalue

The theorem above assumes `‖K⁻¹ v‖ ≤ ‖v‖ / s`. It follows from the floor.

```lean
theorem an_inverse_of_a_kernel_with_a_floor_stretches_by_at_most_one_over_the_floor
    (kernel kernel_inverse : Outputs → Outputs)
    {floor : ℝ}
    (floor_pos : 0 < floor)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ inner ℝ (kernel vector) vector)
    (kernel_inverse_works : ∀ vector, kernel (kernel_inverse vector) = vector)
    (vector : Outputs) :
    ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor := by
```

```lean
theorem a_symmetric_kernel_with_every_eigenvalue_at_least_the_floor_has_that_floor
    {Vectors : Type*} [NormedAddCommGroup Vectors] [InnerProductSpace ℝ Vectors]
    [FiniteDimensional ℝ Vectors]
    (kernel : Vectors →ₗ[ℝ] Vectors)
    (kernel_is_symmetric : kernel.IsSymmetric)
    (floor : ℝ)
    (every_eigenvalue_is_at_least_the_floor :
      ∀ index, floor ≤ kernel_is_symmetric.eigenvalues rfl index)
    (vector : Vectors) :
    floor * ‖vector‖ ^ 2 ≤ inner ℝ (kernel vector) vector := by
```

*Read aloud:* a symmetric kernel whose eigenvalues are all at least the floor
stretches `⟪K v, v⟫` by at least the floor, and its inverse is then at most one
over the floor.

**Why it is true.** Put `u = K⁻¹ v`. Then `floor × ‖u‖²` is at most `⟪v, u⟫`,
which is at most `‖v‖ × ‖u‖`.

### At every step, not only at the fit

```lean
theorem nearly_same_kernel_gives_nearly_same_answer_at_every_step
    (predict : Weights →L[ℝ] Outputs)
    (other_predict : OtherWeights →L[ℝ] Outputs)
    (labels : Outputs)
    {floor other_floor gap learning_rate : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (learning_rate_pos : 0 < learning_rate)
    (at_most_half_the_edge : learning_rate * ‖predict‖ ^ 2 ≤ 1)
    (other_at_most_half_the_edge : learning_rate * ‖other_predict‖ ^ 2 ≤ 1)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (other_kernel_above_floor : ∀ vector,
      other_floor * ‖vector‖ ^ 2 ≤ ‖adjoint other_predict vector‖ ^ 2)
    (kernels_are_near : ∀ vector,
      ‖predict (adjoint predict vector)
          - other_predict (adjoint other_predict vector)‖ ≤ gap * ‖vector‖)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    (features : Weights)
    (other_features : OtherWeights)
    (same_start_answer :
      inner ℝ features weights = inner ℝ other_features other_weights)
    (step_count : ℕ) :
    let residual :=
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
    let test_row := predict features
    let other_test_row := other_predict other_features
    let answer := inner ℝ features
      ((TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights)
    let other_answer := inner ℝ other_features
      ((TAKE_GRADIENT_STEP other_predict labels learning_rate)^[step_count]
        other_weights)
    |answer - other_answer|
      ≤ ‖test_row - other_test_row‖ * ‖residual‖ / floor
        + ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
```

*Read aloud:* with a rate at most half of each model's edge, after any number of
steps the two test answers differ by at most the same two terms as the two fits.

**Why it is true.** Each answer is a sum over the steps of the test row matched
against the error. Both errors shrink by at least `1 − rate × floor` at each
step, so the sums are at most their values for ever, which give the two terms.

![Difference of the two test answers against gradient steps, on log scales, for one pair of models with nearly the same features. The curve starts at zero, rises and levels off below a dashed horizontal line, the bound.](bound-at-every-step.png)

A graph drawn by [`every_step_pictures.ipynb`](every_step_pictures.ipynb) (**measured**, one seed): over 200 pairs and
2000 steps the difference was never above the bound. With equal test rows the bound without its second term was passed
in all 200 pairs, so the kernel term is needed.

**Key takeaway.** The bound on the end also holds on the way there, for small enough rates.

### Two different families through the threshold

The hypothesis measures agreement of representations. This asks whether agreement of kernels still means
agreement of curves where the floors are small. All **measured**, 200 data sets, one seed, in
[`same_kernel_through_the_threshold.ipynb`](same_kernel_through_the_threshold.ipynb), with
[predictions written first](PREDICTIONS-same-kernel-through-the-threshold.md). Model F is a sum of waves
with `P` features; model R is a ReLU layer with as many units as give it the same rank at the 20 training
points. The *neighbour score* is the share of the 10 nearest neighbours of an input, in the kernel's own
distance, that the two models have in common. The *alignment* (CKA) compares the two kernels as tables.

| `P` | ReLU units | curve distance | neighbour score | alignment |
|---|---|---|---|---|
| 9 | 10 | 0.29 | 0.98 | 0.33 |
| 19 | 51 | 76 | 0.98 | 0.23 |
| **21** | **76** | **261** | **0.98** | **0.22** |
| 41 | 149 | 1.3 | 0.79 | 0.16 |
| 513 | 1,869 | 0.77 | 0.59 | 0.08 |

![Three graphs against the number of wave features, with a dashed line at 20. Left: the distance between the two fitted curves, a sharp peak at 21. Middle: the neighbour score, near 1 up to 25 features and lower after; the centred alignment, low throughout and falling. Right: the observed difference of the fits and the two-term bound, the bound above by more than seven powers of ten.](same-kernel-through-the-threshold.png)

Both predictions held: the curve distance is largest at 21, and the neighbour score there is at least 0.5.
Three things limit what this says.

- The two measures of agreement disagree. The neighbour score is 0.98 at the threshold and the alignment
  is 0.22. "The kernels agree and the curves do not" holds for the first measure only.
- The score is as high far below the threshold, where the curves are close. It does not move with the
  curve distance at all.
- The peak of the distance is mostly the wave model's own double descent: its curve swings far out at 21
  features. The two-term bound held in every draw it was checked on (those whose smaller floor is above
  `10^-8`, which near the threshold leaves many out) and is loose by a factor of ten million or more,
  because the floor of the ReLU kernel is about `10^-9`; it does not explain the size of the difference.

## 11. The correction

**In plain words.** The same bound, for the correction alone, with the test
rows given as any two lists of numbers.

```lean
theorem nearly_same_kernel_gives_nearly_same_correction
    (kernel other_kernel kernel_inverse other_kernel_inverse :
      Outputs →L[ℝ] Outputs)
    {floor other_floor gap : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (inverse_undoes_kernel : ∀ vector, kernel_inverse (kernel vector) = vector)
    (other_kernel_undoes_inverse : ∀ vector,
      other_kernel (other_kernel_inverse vector) = vector)
    (inverse_is_bounded : ∀ vector,
      ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor)
    (other_inverse_is_bounded : ∀ vector,
      ‖other_kernel_inverse vector‖ ≤ ‖vector‖ / other_floor)
    (kernels_are_near : ∀ vector,
      ‖kernel vector - other_kernel vector‖ ≤ gap * ‖vector‖)
    (residual test_row other_test_row : Outputs) :
    |inner ℝ test_row (kernel_inverse residual)
        - inner ℝ other_test_row (other_kernel_inverse residual)|
      ≤ ‖test_row - other_test_row‖ * ‖residual‖ / floor
        + ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
```

*Read aloud:* one term for the rows, one for the kernels.

**Why it is true.** Split the difference in two, as above, and use that an
inner product is at most the product of the lengths.

![Observed difference of the two corrections against the proved bound for 2000 random draws, both on log scales. Every point lies below the line of equality.](correction-difference-against-bound.png)

**Measured** (2000 random kernels of size 8): observed over bound was at most
0.42, median 0.028. The control without the second term is broken in 43% of the
draws, by up to 1610 times.

**Key takeaway.** For random draws the bound is loose; it is still needed in
both terms.

## 12. The two inverses

**In plain words.** If two kernels differ by at most `δ` on every unit vector,
their inverses differ on the residual by at most `δ × ‖r‖ / (s1 × s2)`.

```lean
theorem inverses_of_nearly_equal_kernels_differ_by_gap_over_floors
    (kernel other_kernel kernel_inverse other_kernel_inverse :
      Outputs →L[ℝ] Outputs)
    {floor other_floor gap : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (inverse_undoes_kernel : ∀ vector, kernel_inverse (kernel vector) = vector)
    (other_kernel_undoes_inverse : ∀ vector,
      other_kernel (other_kernel_inverse vector) = vector)
    (inverse_is_bounded : ∀ vector,
      ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor)
    (other_inverse_is_bounded : ∀ vector,
      ‖other_kernel_inverse vector‖ ≤ ‖vector‖ / other_floor)
    (kernels_are_near : ∀ vector,
      ‖kernel vector - other_kernel vector‖ ≤ gap * ‖vector‖)
    (residual : Outputs) :
    ‖kernel_inverse residual - other_kernel_inverse residual‖
      ≤ gap * ‖residual‖ / (floor * other_floor) := by
```

*Read aloud:* the gap is divided by both floors.

**Why it is true.** Write `w = K2⁻¹ r`. Then `K1⁻¹ r − w = K1⁻¹ (K2 w − K1 w)`,
because `K2 w = r` and `K1⁻¹ K1 w = w`. Its length is at most `δ ‖w‖ / s1`, and
`‖w‖ ≤ ‖r‖ / s2`. This is the standard perturbation bound for the inverse of a
matrix (**recollected**).

![Left: observed over bound against the floor of the first kernel for 2000 random pairs, all below 1, and an aligned case exactly at 1 for every floor. Right: with the kernel moved by a tenth of its floor along its weakest direction, the difference grows from 0.09 at floor 1 to 91 at floor 0.001, on the bound.](inverse-difference-against-the-floor.png)

**Measured:** random pairs reached at most 0.58 of the bound. When the kernel
is moved along its weakest direction and the residual lies there, the bound is
**met**, to `3.3e-15` at every floor tried. So it cannot be improved without
assuming more (**measured**, and by hand above; no theorem states it). The
control without `1 / s2` is broken in 63% of the draws.

**Key takeaway.** Small floors make small gaps expensive, and the worst case is
real.

## 13. What no theorem here covers: how far apart, and which optimiser

**Is the difference in proportion to the kernel gap?** A theorem gives only an
upper bound. **Measured** (20 training points, 60 features, hypothesis H1,
**held**): with the test rows fixed and the kernel moved, the log-log slope of
the largest prediction difference against the gap was 0.9998 while the gap was
under a hundredth of the floor. It was 0.075 once the gap was 100 to 10 000
floors: the difference stops growing. With the features themselves moved, so
that rows and kernel both change, the slope was 1.0000.

![Two log-log panels. Left: the prediction difference grows in proportion to the kernel gap up to a gap of about the floor, then levels off near 2. Right: with the features moved, the difference is in proportion to the measured kernel gap.](difference-against-kernel-gap.png)

**Near the interpolation threshold**, where a model has as many features as
training points, the floor is tiny (**measured**, H2, **held**; 20 training
points, random ReLU features, 100 draws). Every feature value was changed by
about one part in a million. Per unit of relative change, the median difference
of the two fits at new inputs was 121 with 20 features and 2.8 with 100: 42
times more. The fit is also larger there (typical size 4.0 against 0.98), so
relative to the fit the factor is about 10. The median floor was `2.6e-5`
against `9.2e-3`. This is the double descent peak seen as a disagreement
between near twins (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), "Double descent").

**How close does a random change come to the bound?** Not close (H3,
**held**): at 40 features the median of observed over bound was `3.6e-7` and
the largest `2.2e-5`. The bound guards against the worst direction, and a
random change does not find it.

![Left: difference of the two fits per unit feature change against the number of features, on log scales, falling from about 120 at 20 features to under 2 at 200. Right: histogram of the logarithm of observed over bound at 40 features, centred near minus 6.5, far left of the bound at 0.](threshold-amplifies.png)

**The optimiser matters** (H4, **held**). A and its rotation R have one kernel.
With Adam they part by up to 1.04. With momentum 0.9, with weight decay 0.1
from zero weights, and with minibatches of 4 taken in the same order, they stay
together to `1.1e-15`.

![Largest gap between a model and its rotation against steps for four training rules. Adam is near 1; momentum, weight decay and minibatches stay near 1e-15.](optimiser-matters.png)

The reason: the other three rules only add up gradients and weights, and a
rotation of the features rotates those sums. Adam rescales each weight by
itself, so it depends on which directions are called "weights", and the kernel
forgets that. Both halves are theorems.

```lean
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
```

*Read aloud:* rotate the features, the start weights and the start velocity, and
every answer after every step is the same under momentum and weight decay, even
when every step sees its own data.

```lean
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
```

*Read aloud:* one training point, label 1, start at zero: after one step of Adam
the features `(1, 0)` and the rotated features `(3/5, 4/5)` give different
answers, although their kernels are equal.

The first theorem is about any rotation (**proved**). The second is one example
and one step (**proved**): with tolerance 0 the two answers are the rate and
1.4 times the rate. It does not say by how much two Adam runs differ later.

**Key takeaway.** Momentum and weight decay do not see which directions are called weights. Adam does.

## 14. Networks trained in every layer

Here the features move during training, so no theorem on this page applies.
In very wide networks of a particular scaling the kernel is known to stay
nearly fixed (**recollected** [@jacot2018ntk; @chizat2019lazy]); nothing here
checks that.

**The test** (one seed). 14 ReLU networks, widths 16 to 1024, depths 1 and 3,
trained with Adam on the same 500 points in 10 dimensions. For each of the 91
pairs: the centred kernel alignment (CKA, a similarity of two kernels from 0 to
1) of their last hidden layers on 2000 new inputs, and the root-mean-square
difference of their outputs there.

**The prediction (H5) failed.** The rank correlation between `1 − CKA` and the
output difference had to be at least 0.5. It was **0.33**.

![Two scatter panels over 91 pairs of networks. Left: output difference against one minus alignment. Pairs of equal depth sit at low values and rise with them; pairs of depth 1 with depth 3 form a separate cloud near 0.8 with output differences like the rest. Right: output difference against the sum of the two test errors, with no upward trend.](networks-alignment-against-agreement.png)

Looked at **after** the run, so only a lead: among pairs of depth 1 the
correlation was 0.80, among pairs of depth 3 it was 0.57, and among pairs that
mix the depths it was −0.02. The mixed pairs had a much lower alignment (mean
`1 − CKA` 0.81, against 0.17 and 0.15) and about the same output difference
(mean 0.33, against 0.30 and 0.32). The sum of the two test errors did not
predict the difference either (−0.27). The outputs differed by 0.17 to 0.43,
and each network's test error was between 0.29 and 0.43: the networks
disagree about as much as they err.

CKA is not the kernel of the theorems. It looks at one layer, and it ignores
the overall scale, while a kernel four times larger trains like a learning rate
four times larger (**argued**). This test does not use the kernel of the
training, so it neither supports nor refutes the theorems.

## 15. What to do with it

- To check whether two heads trained on frozen features will behave alike,
  compare `features · features.T` on the training points **and** between new
  and training points. If both agree, do not expect training to separate them
  (**proved** for plain gradient descent on half the squared error).
- Do not expect that with Adam (**measured**: a rotation of the features
  changed the predictions by up to 1.04). With momentum, weight decay or a
  fixed batch order it held here (**measured**).
- Before trusting "our kernels nearly agree", compare the gap with the
  smallest eigenvalue, not with the size of the kernel (**proved** bound).
- Near the interpolation threshold, expect nearly identical models to disagree
  between the data points (**measured**).
- Mind the start. Two equal kernels with different start curves give different
  fits (**measured**, Section 8).
- Do not read a high or low CKA between two trained networks as agreement or
  disagreement of their outputs, especially across depths (**measured** on one
  seed of one small task).

## How this meets the squiggly line

The squiggly line theorem measures a fitted curve: how steep it can be and how
near it passes to the data. For models linear in their weights, two models with
the same test rows and the same start draw the same curve (**proved**), so they
have the same slope limits and the same nearest distances. Width, the basis and
the values of the weights are invisible.

With nearly the same kernel the curves are near (**proved**, with the floors in
the denominator). Near the threshold the floors are small, and two models that
agree closely in their kernels may draw different lines between the points.
Whether real pairs of networks do so for this reason is **open**.

## What is not shown

- **That kernels converge.** That is the hypothesis itself. **Open.**
- **That two well-trained networks of different designs end up alike.** No
  theorem here says so. It is **recollected**, and the small test of Section 14
  found them disagreeing about as much as they err.
- **Networks trained in every layer.** Their kernels move. **Open** here.
- **The converse.** That models with the same predictions for all labels have
  the same kernel is not proved.
- **Other training rules.** Momentum, weight decay and minibatches are
  **proved** for rotated features (Section 13), and Adam differs in one example
  after one step (**proved**). Models with one kernel that are not rotations of
  each other are not covered for these rules, and neither is how far Adam runs
  drift apart over many steps: the sign-like step is not a linear function of
  the error, so the kernel argument does not apply.
- **Why the two families part where they do** (**open**). The distance between a wave fit and a ReLU fit
  peaks at the threshold, and neither the neighbour score nor the bound accounts for it. What stands in the
  way: the bound divides by the floors, which makes it far too large there to say anything about size.
- **Proportionality.** The difference was in proportion to a small gap
  (**measured**); only an upper bound is proved.
- **Sharpness.** The bound is met in chosen cases (**measured**); no theorem
  says so.
- **The steps on the way near the edge.** The bound at every step (Section 10)
  and the limit (Section 6) need a floor above zero, and the bound at every step
  needs a rate at most half the edge. Between half the edge and the edge the
  errors change sign from step to step, and the factor `1 − rate × floor` used
  in the proof is no longer a bound.

## Run it yourself

[`same_kernel.ipynb`](same_kernel.ipynb) has 41 checks, controls and
hypotheses; 40 passed and the one that failed is H5. Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-similarity-and-counting/same-kernel-early-access/same_kernel.ipynb
```

The results are saved in `same_kernel_results.json`. All runs use one seed.

## Check yourself

1. In the example of Section 2, what do both models answer at the test point
   after step 4?
2. Model B's test feature is changed to 1.2 and nothing else. Does the theorem
   of Section 3 still apply?
3. `K1 = 0.01`, `K2 = 0.02`, test row 0.5 for both, residual 2. How far apart
   are the two corrections, and what is the bound?
4. Two heads on frozen features have the same kernel and test rows. You train
   both with Adam. Are their predictions equal?

**Answers.** (1) The residual at step 3 is 1.25, so the step adds
`0.02 × 3 × 1.25 = 0.075`, and both answer 1.125. (2) No. B's test row is now
`1.2 × 5 = 6`, not 3, and the first step gives 1.2 against 0.6. (3)
`0.5 × 2 / 0.01 = 100` and `0.5 × 2 / 0.02 = 50`, so 50 apart. The bound is
`0 + 0.5 × 0.01 × 2 / (0.01 × 0.02) = 50`: met. (4) Not in general:
one step of Adam already differs in the example of Section 13 (**proved**), and
in the notebook the predictions differed.

## Key takeaways

- **Proved:** models linear in their weights, with the same labels, learning
  rate, kernel, test row and start, make the same predictions after every step
  of gradient descent.
- **Proved:** with the same test rows and the same start curve, the fitted
  curves are the same function, with the same slope limits and nearest
  distances.
- **Proved:** with nearly the same kernel, the fits differ by at most a row term
  plus a kernel term divided by both floors, and so do the answers at every step.
- **Proved:** gradient descent reaches the fit formula below the edge; rotated
  features give equal answers under momentum and weight decay; Adam does not.
- **Measured:** the difference is in proportion to a small gap, is much larger
  near the threshold, and Adam breaks the equality.
- **Failed:** alignment of last layers did not predict agreement of 14 small
  networks (rank correlation 0.33, one seed).
- **Open:** that real networks' kernels converge, and anything about networks
  trained in every layer.

## Our contributions

The theory is standard kernel regression and matrix perturbation; one prediction about trained networks failed.

- **Negative result.** The prediction, written before the run, that the alignment of the last layers (CKA) of 14 small networks would rank how much their outputs differ, with a rank correlation of at least 0.5, failed: it was 0.33. One seed. **failed**.
- **New measurement.** A model and a rotation of its features, which have one kernel, stayed together to 1.1e-15 under momentum, weight decay and minibatches and parted by up to 1.04 under Adam. One seed. **measured**.
- **New proof in Lean.** A perturbation bound for two kernel fits, a term for the test rows plus a term for the kernels divided by both smallest eigenvalues; the proof checked by Lean (`nearly_same_kernel_gives_nearly_same_fitted_curve`) was written for this book. **proved**.
- **New proof in Lean.** The limit of gradient descent below the edge, the bound at every step
  for nearly equal kernels, equal answers of rotated features under momentum and weight decay,
  and one step of Adam that differs
  (`nearly_same_kernel_gives_nearly_same_answer_at_every_step`). **proved**.
- **New measurement.** A wave model and a ReLU model of equal rank shared 0.98 of their 10 nearest neighbours at the threshold while their fitted curves were furthest apart there (distance 261, against 0.77 at 513 features); their centred alignment was 0.22. 200 data sets, one seed. **measured**.
- **Known.** Kernel regression and kernel gradient descent for models linear in their weights.
- **Known.** The sensitivity of a linear solve to its matrix grows as the smallest eigenvalue falls, which near the interpolation threshold is the peak of double descent. That Adam depends on the choice of coordinates is also known.

## Bibliography

- [@huh2024platonic]
- [@jacot2018ntk]
- [@chizat2019lazy]
