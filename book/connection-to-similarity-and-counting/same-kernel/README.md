# Same kernel, same predictions

**In the repository:**
[`SameKernel.lean`](SameKernel.lean),
note [`README.md`](../same-kernel-early-access/README.md).
**You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [New inputs](../../a-map/new-inputs/README.md).

> **Why it matters.** Two models that look nothing alike can answer alike. The kernel says when.
>
> **Where it fits.** A use of the chapter on [The
> kernel](../../why-networks-obey-it/the-kernel/README.md) to compare models. [Same kernel, same
> predictions (early access)](../same-kernel-early-access/README.md) has more.

## Preliminaries

You need these words first:

- [residual](../../front-and-back-matter/preliminaries/README.md#residual), the errors at the training points;
- [features](../../front-and-back-matter/preliminaries/README.md#the-feature-matrix-a), the fixed numbers a model linear in its weights multiplies by the weights;
- [the kernel](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength), how alike the model finds two inputs, from the chapter
  [The kernel](../../why-networks-obey-it/the-kernel/README.md);
- the learning rate, the size of one step of gradient descent;
- [travel](../../front-and-back-matter/preliminaries/README.md#travel), how far the weights move to the nearest fit, from the chapter
  [Travel](../../why-networks-obey-it/travel/README.md).

## The idea

People who compare neural networks often compare their **kernels**: for
every pair of inputs, a number saying how alike the network finds them.
The chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) showed that for a model linear in its weights, the kernel on
the training set decides every training error at every step. The weights
drop out.

The question for a new input is the same. Two models can look nothing
alike inside. One is a Fourier series, the other a ReLU network. They can
have different numbers of weights. If their kernels agree, do they make
the same prediction at a test point?

To answer for a test point you need one more row of numbers. The **test
row** says how alike the test point is to each training point. It is the
row the kernel would have if the test point were added to the table.

> If two models have the same kernel on the training set, the same test
> row, the same errors at the start and the same answer at the test
> point at the start, then they give the same answer at the test point
> after every step of gradient descent, and at the fit that training
> heads for.

## An example you can do by hand

There is one training point, with label 10, and both models start with
all weights at zero. The learning rate is 0.02.

The units: the label, the errors and the answers of the models are
heights on the output axis. The features are numbers with no unit, so
the weights are counted in the same unit as the output. The learning
rate, the kernel and the test row are numbers with no unit.

- **Model A** has two weights. The training point has features `(3, 4)`.
  The test point has features `(1, 0)`. A model's answer is the features
  multiplied entry by entry with the weights, then added up.
- **Model B** has one weight. The training point has feature 5. The test
  point has feature 0.6.

The kernel on the training set is the features of the training point
against themselves. For A it is `3×3 + 4×4 = 25`. For B it is `5×5 = 25`.
The test row is the test features against the training features. For A it
is `1×3 + 0×4 = 3`. For B it is `0.6×5 = 3`. Same kernel, same test row.

**Step 1.** The error is 10. Model A adds `0.02 × 10 × (3, 4)` to its
weights, which is `(0.6, 0.8)`. Its answer at the training point is
`3×0.6 + 4×0.8 = 5`. Its answer at the test point is `1×0.6 + 0×0.8 =
0.6`. Model B adds `0.02 × 10 × 5 = 1` to its weight. Its answer at the
training point is `5×1 = 5`. At the test point it is `0.6×1 = 0.6`.

**Step 2.** The error is 5. Model A adds `(0.3, 0.4)` and is at
`(0.9, 1.2)`. Its test answer is 0.9. Model B adds `0.02 × 5 × 5 = 0.5`,
is at 1.5, and its test answer is `0.6×1.5 = 0.9`.

The weights are `(0.9, 1.2)` against `1.5`. The test answers are 0.9
against 0.9. The same rule produced both numbers, and the rule is
`0.02 × test_row × error`. Step 1 gives `0.02 × 3 × 10 = 0.6`. Step 2
gives `0.02 × 3 × 5 = 0.3`.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: over two steps the weights of model A (0.6, 0.8 then 0.9, 1.2) and of model B (1 then 1.5) differ, while their answers at the training point (0, 5, 7.5) and at the test point (0, 0.6, 0.9) lie on each other, each test step being 0.02 times the test row 3 times the error.](../../fundamentals-bias-and-variance/bias-and-variance/diagram-same-test-answers.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams.ipynb`](../../fundamentals-bias-and-variance/bias-and-variance/diagrams.ipynb); it is a schematic, not a measurement. Look at the left panel against the right one: the weights part company, and the test answers do not.*

## The statement

First, what one step does to the answer at a test point.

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

*Read aloud:* one gradient step moves the answer at a test point by the
learning rate times the test row matched against the current errors.

`inner ℝ a b` is the **inner product**: multiply the entries of `a` and
`b` in pairs and add. It is how a linear model turns features and weights
into an answer. `predict features` is the test row: the model applied to
the test point's features. The `residual` is the list of errors on the
training set, as in the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md). Neither `weights` nor `stepped_weights`
appears in the `correction`.

Now the main result.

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

*Read aloud:* two models with the same kernel, the same test row, the
same starting errors and the same starting answer at the test point
give the same answer there after any number of steps.

The two models have weight spaces `Weights` and `OtherWeights` that need
not be alike. `same_kernel` says that applying the model to its own
transpose (`adjoint`, the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)) gives the same result in both. The
notation `^[step_count]` means "apply the step `step_count` times".

A third result, `same_kernel_gives_same_final_answer`, says the same about the fit
that training heads for: start weights plus the transpose applied to the
inverse kernel acting on the errors. Its answer at the test point is the
same in both models.

## Why it is true

The first theorem is three rewrites. A gradient step adds a multiple of
the transpose of the model, applied to the errors, to the weights. The
answer at a test point is an inner product with the weights, so it
changes by an inner product with that addition. Moving the transpose
across the inner product turns it into the model applied to the test
features. That is the test row. The weights have disappeared.

The second theorem is an induction on the number of steps. At zero steps
the claim is the assumption `same_start_answer`. Suppose the two answers
agree after some steps. The next step adds the same correction to both:
the test rows are equal by `same_test_row`, and the errors are equal
because the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) showed that models with the same kernel go through
the same errors (`same_kernel_gives_same_training_path`). Equal answers plus
equal corrections are equal answers.

The third theorem needs no induction. The fit is the start plus one
fixed correction, and the correction depends only on the test row and the
errors.

## What it explains

The **platonic representation hypothesis** says that different networks,
trained in different ways and even on different kinds of data, drift
towards the same way of representing the world, and that "the same way"
can be measured with kernels (Huh, Cheung, Wang and Isola
2024 [@huh2024platonic], read in the paper). The hypothesis is a claim about real networks. It is not proved
here.

What this chapter adds is what the hypothesis would buy. Once two models
have the same kernel, architecture, width and the values of the weights
are all invisible, for training (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)) and now for prediction as
well. "These networks have the same representation" and "these networks
are the same learner" become one statement, not two.

## The same kernel draws the same squiggly line

The answer at one test point extends to every input at once. If two models have the same kernel on the
training set, the same test row at every input and the same start, their fitted curves are one function
(**proved**, [`SameKernelSameCurve.lean`](../same-kernel-early-access/SameKernelSameCurve.lean)).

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

So they have the same slope everywhere and the same nearest distance to every data point
(`same_kernel_gives_same_slope_limit_and_nearest_distance`). How squiggly a fit is belongs to the kernel
and the start, not to the architecture.

![Seven training points and three fitted curves. Network A, nine waves, and network B, thirty mixed features with the same kernel, draw one curve. Network C, thirty ReLU units with another kernel, passes through the same points along a different line.](../same-kernel-early-access/same-kernel-two-networks-one-curve.png)

The drawing is one data set, made by
[`same_kernel_through_the_threshold.ipynb`](../same-kernel-early-access/same_kernel_through_the_threshold.ipynb):
networks A and B differ by at most `2e-15`, A and C by up to 4.8 (**measured**).

Real kernels agree only roughly. Then the two curves differ at a new input by at most a term for the test
rows plus a term for the kernels (**proved**,
[`NearlySameKernel.lean`](../same-kernel-early-access/NearlySameKernel.lean)). Each term is divided by the
kernels' **floors**, the least a kernel stretches any vector.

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

Near the threshold of [double descent](../../connection-to-double-descent/double-descent/README.md) the
floors are tiny, so the bound allows two curves to be far apart. In a test with a wave model and a ReLU
model of equal rank, the curves were furthest apart at the threshold (distance 261 at 21 wave features,
0.77 at 513), while the two kernels still shared 0.98 of their nearest neighbours; their centred alignment,
another measure of agreement, was low there (0.22) (**measured**, 200 data sets, one seed). The bound
itself is loose by many powers of ten in that test.

![Three graphs against the number of wave features: the distance between the two fitted curves peaks at 21; the neighbour score of the two kernels is near 1 there; the two-term bound lies far above the observed difference.](../same-kernel-early-access/same-kernel-through-the-threshold.png)

## How this meets the squiggly line

This is the **kernel** idea of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) applied to a new point. The
nearest fit of the chapter [Travel](../../why-networks-obey-it/travel/README.md) is the end of the trip, and the third theorem
says the answer at the test point at the end of that trip is the same for
both models. The chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) already said that their trips are equally long
(`same_kernel_gives_same_travel`). Together: the same trip, the same arrival
point as seen from the test point.

## Run it yourself

[`same_kernel.ipynb`](same_kernel.ipynb) uses
models linear in their weights. Model A is a Fourier lift (sines and cosines
of frequencies 1 to 4, 8 weights). Model B has 30 weights and features that
are a random isometric image of A's, so the kernel and the test row are the
same, and its start weights are a different object, corrected only so that
the start errors and the start answers at the 5 test inputs equal A's. All
numbers below are **measured**, with one fixed seed. An experiment is evidence, not a proof.

- **One step.** The change of the test answer in one step equals
  `learning_rate × test_row · residual` to `3.1e-15` over 50 random weight
  vectors. This is an identity of the update rule the code applies, so it is
  printed as "by construction, cannot fail" and is not evidence.
- **Every step (measured).** Two training runs of 20 001 steps, one per model,
  over 5 test inputs: the largest gap between the answers of A and B is
  `1.1e-15`. The answers moved by up to 0.998, so the agreement is not for
  lack of change.
- **Controls (measured).** A model with a different kernel (16 weights,
  frequencies 0.7 to 5.6), started with the same errors and test answers,
  parts from A by up to 0.561, reached at step 28 and still 0.561 at the
  end. A model with the same kernel but a different test row (its test
  features shifted by noise) parts by up to 0.674, reached at step 41 and
  still 0.674 at the end.
- **Descent lands on the fit (measured).** 20 000 steps of descent end within
  `5.6e-16` of the fit that training heads for, in both models.
- **The fit itself (from the formula, not measured).** The test answers at
  the fit differ between A and B by `6.7e-16`, and the model with the other
  kernel has a fit that differs from A's by up to 0.561.

![The answers of two models with the same kernel at five test inputs against steps, left, and the largest gap between model answers against steps, right, for the same-kernel model and for two controls](same-kernel-same-answers.png)

The figure is **measured**. On the left the answers of A (solid) and B
(dashed) lie on each other at all five test inputs. On the right the gap for
B stays at rounding level for the run, while the gap for the different-kernel
model (D) and for the different-test-row model (E) rises to 0.561 and 0.674
within the first 41 steps and stays there.

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-similarity-and-counting/same-kernel/same_kernel.ipynb
```

## What is not shown

The proofs are for models **linear in their weights**, with a **fixed
kernel**.

- **That kernels converge.** This is the hypothesis itself. It is
  **open**. In the way: it is a claim about trained deep networks, and
  every model here has a kernel fixed by construction, so the theorems of
  this page cannot even state it.
- **Nearly the same kernel.** Real kernels would agree only roughly.
  That nearly equal kernels give nearly equal fitted curves is **proved**, with a
  bound, on the page [Same kernel, same predictions (early access)](../same-kernel-early-access/README.md)
  (`nearly_same_kernel_gives_nearly_same_fitted_curve`). The same bound holds
  after every step of gradient descent, for a rate at most half of each model's
  edge (**proved**, `nearly_same_kernel_gives_nearly_same_answer_at_every_step`,
  on that page). Larger rates are **open**: there the errors change sign and the
  factor used in the proof is no longer a bound. In the way: a bound on
  the difference of the two runs that does not use that factor being
  positive.
- **Kernels that move.** A deep network's kernel changes while it
  trains. The result is for kernels that stay fixed. **open**. In the
  way: the induction above uses one kernel at every step, so a moving
  kernel needs a second bound, on how far the kernel moves in training,
  which this repository does not have for a deep network.

## Check yourself

1. In the example, what is the answer of both models at the test point
   after step 3, if the learning rate stays 0.02?
2. Model B is changed so that its test feature is 1.2, with everything
   else as before. Does the theorem still say its test answers equal
   those of model A?
3. Model A is given a thousand weights, still with the same kernel and
   the same test row as model B. What can you say about their answers at
   the fit that training heads for?

**Answers.** (1) The error is 10, then 5, then 2.5, so it halves each
step, since `1 − 0.02 × 25 = 0.5`. The correction at step 3 is `0.02 × 3 × 2.5 =
0.15`, so the answer goes from 0.9 to 1.05 in both models. (2) No. The
test row of B would be `1.2×5 = 6`, which is not the 3 of model A, so
`same_test_row` fails, and the first step already differs: `0.02 × 6 ×
10 = 1.2` against 0.6. (3) They are equal, by `same_kernel_gives_same_final_answer`,
because the number of weights does not appear in its assumptions.

## Our contributions

The result is the standard kernel view of gradient descent on a model linear in its weights; the Lean proof was written for this book.

- **New proof in Lean.** For models linear in their weights, the predictions of gradient descent depend on the kernel, the test row and the start; the proof checked by Lean (`same_kernel_gives_same_predictions`) was written for this book. **proved**.
- **Known.** Two models linear in their weights with one kernel, one test row at every input and one start draw one fitted curve; checked by Lean in `same_kernel_gives_same_fitted_curve`. **proved**.
- **Known.** Kernel gradient descent: a linear model trained on squared error is described by its kernel and not by its weights.
- **Known.** The platonic representation hypothesis (Huh, Cheung, Wang and Isola, 2024), which the page states and does not prove.

## Bibliography

- [@huh2024platonic]

Previous: [Counting](../counting/README.md) · Next: [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md)
