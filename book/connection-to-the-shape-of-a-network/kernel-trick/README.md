# Squiggly below, flat above: the kernel trick

**Proofs:** [`Lift.lean`](../the-lift/Lift.lean), [`FourierLift.lean`](../the-lift/FourierLift.lean), [`PushThrough.lean`](PushThrough.lean), [`Capacity.lean`](Capacity.lean), [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean), [`SameKernel.lean`](../../connection-to-similarity-and-counting/same-kernel/SameKernel.lean), [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean), [`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean), [`RidgeAndGram.lean`](RidgeAndGram.lean).
**Experiments:** [`kernel_trick.ipynb`](kernel_trick.ipynb), with its [predictions](PREDICTIONS-kernel-trick.md), the [later predictions](PREDICTIONS-kernel-trick-proved-theorems.md) for Theorem 11 and [results](kernel_trick_results.json).
**In the repository:** the chapters [The lift](../the-lift/README.md) and [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md).

> **Why it matters.** A line that looks squiggly in the input is flat in a larger space. That is why
> linear methods can fit curves.
>
> **Where it fits.** The full page behind [The lift](../the-lift/README.md). [The Fourier lift: Fourier
> features, position signals and convolution](../fourier-lift/README.md) chooses sines and cosines as
> the features.

> A model that is linear in its weights draws a squiggly line in the input,
> and that line is a flat plane in a longer list of features, the lift. To fit
> it you never need the list: you need only the kernel, the overlap of two
> lifted inputs, and the fit is a weighted sum of kernels at the training
> points.

**How to read this page.** Sections 1 to 3 give the question, the words and an
example you can do by hand. Section 4 has the theorems, each in plain words and
in Lean, with the idea of the proof and a graph of measured numbers. Section 5
is about wide networks and the neural tangent kernel, and Section 6 says what to
do with it. Read a theorem's plain words first and its Lean statement only if
you want the exact hypotheses. These began as notes of 12 Nov 2026, written
before the proofs and updated once they were done.

**Prerequisites.** Matrices, transposes and eigenvalues. The words *travel*,
*residual*, *strength* and *kernel* have pictures in
[Preliminaries](../../front-and-back-matter/preliminaries/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem), **measured** (in
the notebook), **argued**, **recollected** (from the literature, not checked
here) or **open**.

## 1. The question

Is a squiggly line in few dimensions the same thing as a flat plane in many?

For every model that is linear in its weights the answer is yes, exactly
(**proved**, Theorem 4). There is one catch: the list of features has to be
chosen before the labels are seen (Theorem 12).

## 2. Setting and words

Such a model works in two moves.

- **Lift.** Send the input `x` to a list of features `φ(x)`. The list is
  usually much longer than the input. For the Fourier model the features are
  `cos(πx), sin(πx), cos(2πx), sin(2πx), …`.
- **Weigh.** Multiply each feature by its weight and add up: `f(x) = w · φ(x)`.

The space of feature lists is called **upstairs** here, and the input
**downstairs**.

- **The kernel** of two inputs is the overlap of their lifts,
  `k(x, z) = φ(x) · φ(z)`, an inner product.
- **The kernel matrix** `K` has one row and one column per training point:
  `K[i, j] = k(x_i, x_j)`. With `A` the matrix whose row `i` is `φ(x_i)`,
  `K = A @ A.T`.
- **A pattern** is an eigenvector of `K`, a way the outputs at the training
  points can move together. Its **strength** is the eigenvalue.
- **The residual** `r` is what is still missing: labels minus the outputs at
  the start. The **travel** is how far the weights must move from the start to
  the nearest fit.
- **Kernel ridge regression** is least squares on the lifted inputs with a
  penalty `λ‖w‖²`, written with `K` alone:
  `f(z) = k(z, training points) @ solve(K + λ I, y)` (with a start of zero).
  `λ` is the weight decay (**recollected**: Hoerl and Kennard 1970
  [@hoerl1970ridge]; Rasmussen and Williams 2006 [@rasmussen2006gaussian]).

In the Lean files, `features` is the lift `φ`, `predict` is the matrix `A` and
`adjoint predict` its transpose, so `predict (adjoint predict r)` is `K r`.
`GET_LIFT_KERNEL features x z` is `k(x, z)`.

## 3. An example you can do by hand

Three training points: `x = -1, 0, 1` with labels `1, 0, 1`. No straight line fits them. Take the lift `φ(x) = (1, x, x²)`.
Its kernel is

```
k(x, z) = 1 + x z + x² z²
```

**Step 1, the kernel matrix.** For the three points,

```
K = [[3, 1, 1],
     [1, 1, 1],
     [1, 1, 3]]
```

**Step 2, solve `K c = y`.** By symmetry `c = (a, b, a)`. The first row says
`4a + b = 1`, the second says `2a + b = 0`. So `a = 1/2` and `b = -1`.

**Step 3, predict with kernels only.** For a new input `z`,

```
f(z) = 1/2 k(-1, z) - k(0, z) + 1/2 k(1, z)
     = 1/2 (1 - z + z²) - 1 + 1/2 (1 + z + z²)
     = z²
```

A parabola downstairs. The weights upstairs are
`w = c @ A = (0, 0, 1)`: one weight, on `x²`. At `z = 2` both routes give 4.
You never needed `w` to predict.

**Step 4, with a penalty `λ = 1`.** Solve `(K + I) c = y`: `5a + b = 1` and
`2a + 2b = 0`, so `a = 1/4`, `b = -1/4`, and `f(z) = 1/4 + z²/2`. At the
training points it says `3/4, 1/4, 3/4`. What is left, `y - f`, is
`(1/4, -1/4, 1/4)`, which is `λ c`.

**Step 5, a pattern.** The vector `(1, 0, -1)` is an eigenvector of `K` with
strength 2. Labels along it, with penalty 2, keep a share
`2 / (2 + 2) = 1/2` of their error.

![Three panels for the training points -1, 0 and 1 with labels 1, 0 and 1. Left: downstairs the fit is the parabola z squared through the three points. Middle: against the feature x squared the same fit is a straight line, and the points x = -1 and x = 1 land on one spot. Right: three curves, half the kernel at -1, minus the kernel at 0 and half the kernel at 1, and their sum, the parabola.](by-hand-the-kernel-sum.png)

The notebook gets `c = (0.5, -1, 0.5)`, `f(2) = 4` and the penalised fit to
`2e-16` (**measured**). The control written for this check, the same
coefficients with the kernel `1 + x z`, was predicted to miss the label at 0.
**It failed**: it misses nothing at 0, because the coefficients add to zero
there. It does miss the label at `-1` (0 instead of 1), but that was not the
test written down.

## 4. The theorems

### Theorem 1. The vertical error is at most the stretch times the nearest distance

**In plain words.** A lifted model can be close to a data point sideways while
being far from it vertically, but only by a factor set by the size of the
weights and the stretch of the lift.

**Rests on 6 theorems of the repository:** `lifted_model_changes_at_most_weight_size_times_lift_distance`, `lifted_model_slope_is_at_most_tilt_times_stretch`, `cauchy_schwarz_in_the_plane`, `vertical_error_is_at_most_stretch_times_nearest_distance`, `footpoint_is_on_the_line`, `distance_between_data_points_is_by_pythagoras`.

```lean
theorem vertical_error_of_lifted_model_is_at_most_stretch_times_nearest_distance
    {Inputs : Type*}
    [SeminormedAddCommGroup Inputs]
    {features : FeatureMap Inputs Weights}
    {lift_slope_limit : SlopeLimit}
    (lift_slope_is_bounded : LipschitzWith lift_slope_limit features)
    (weights : Weights)
    (data_point : DataPoint Inputs) :
    let model            := EVALUATE_LIFTED_MODEL features weights
    let vertical_error   := GET_VERTICAL_ERROR model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let slope_limit      := ‖weights‖ * lift_slope_limit  -- tilt of the plane times stretch of the lift
    let stretch          := √(1 + slope_limit ^ 2)        -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance := by
```

*Read aloud:* the vertical error is at most the square root of one plus (size of
the weights times stretch of the lift) squared, times the nearest distance.

**Why it is true.** The line rises at most `‖w‖ × stretch` for each unit across
(Theorem 3). Walk from the data point to the nearest point of the line: going
across by `d` can bring the line at most `‖w‖ × stretch × d` closer in height.
Pythagoras joins the two legs.

![Two log-log scatter plots of 500 random one-wave models, vertical error up (lower is better). Left, against stretch times nearest distance: every orange dot is on or below the diagonal. Right, the control against the nearest distance alone: almost every dot is above the diagonal.](vertical-error-against-stretch-times-distance.png)

**Measured** on 500 random models and points: no case above the bound (largest
ratio of vertical error to bound 0.9999). Without the factor, 99.8 per cent of
the cases break.

> **Key takeaway.** The loss only sees the vertical error; the nearest distance can be smaller, by no more than the stretch.

### Theorem 2. Same kernel, same predictions

**In plain words.** Two models that look nothing alike inside but have the same
kernel on the training set, the same overlaps with a test input, the same start
errors and the same start answer give the same answer at the test input after
every step of gradient descent.

**Rests on 3 theorems of the repository:** `gradient_step_moves_a_prediction_through_the_kernel`, `gradient_step_changes_residual_by_the_kernel`, `same_kernel_gives_same_training_path`.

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

*Read aloud:* same kernel, same residual, same test row and same answer at the
start give the same answer after any number of steps.

**Why it is true.** One step changes the test answer by the learning rate times
the test row matched against the residual. The residuals of the two models stay
equal because each step changes them through `K` only (Theorem 9). So both
answers receive the same correction at every step.

![Test answer against gradient step. The curve of a 30-feature model and the dashed curve of a 75-feature model with the same kernel lie on top of each other; a dotted curve, one feature scaled by 1.5, ends visibly higher.](same-kernel-same-answers-at-every-step.png)

**Measured**, one seed, 300 steps: a 30-feature and a 75-feature model differ by
at most `1.5e-15`; the control, with one feature scaled by 1.5, differs by
0.025.

> **Key takeaway.** Gradient descent on a linear model cannot see the features, only their overlaps.

### Theorem 3. Slope is at most the size of the weights times the stretch

**In plain words.** The plane upstairs is flat, so all the squiggle is in the
lift. If the lift stretches distances by at most `K`, the line is no steeper
than the size of the weights times `K`.

**Rests on 1 theorem of the repository:** `lifted_model_changes_at_most_weight_size_times_lift_distance`.

```lean
theorem lifted_model_slope_is_at_most_tilt_times_stretch
    [PseudoMetricSpace Inputs]
    {features : FeatureMap Inputs Weights}
    {lift_slope_limit : SlopeLimit}
    (lift_slope_is_bounded : LipschitzWith lift_slope_limit features)
    (weights : Weights) :
    let tilt        := ‖weights‖₊              -- the size of the weights, kept as a number that is not negative
    let slope_limit := tilt * lift_slope_limit  -- tilt of the plane times stretch of the lift
    let model       := EVALUATE_LIFTED_MODEL features weights
    LipschitzWith slope_limit model :=
```

*Read aloud:* the model is Lipschitz with constant size of the weights times the
stretch of the lift.

**Why it is true.** A difference of two outputs is `w · (φ(x) - φ(z))`, at most
`‖w‖ ‖φ(x) - φ(z)‖` (Cauchy and Schwarz), and the lift moves the two apart by
at most `K |x - z|`.

One sine wave shows it. The lift `x ↦ (cos ωx, sin ωx)` winds the input round a
circle, and a flat plane over that circle, cut and unrolled, is the wave
`a cos ωx + b sin ωx` (**proved**: `flat_plane_over_the_circle_is_a_wave`). This
lift stretches by at most its frequency:

**Rests on 2 theorems of the repository:** `fourier_kernel_is_cosine_of_the_gap`, `squared_distance_of_fourier_lifts_is_a_chord`.

```lean
theorem fourier_lift_stretches_at_most_by_its_frequency
    (frequency : ℝ) :
    let slope_limit := ‖frequency‖₊             -- the size of the frequency, kept as a number that is not negative
    let features    := LIFT_BY_FOURIER frequency
    LipschitzWith slope_limit features := by
```

*Read aloud:* two inputs are no further apart upstairs than the frequency times
their gap downstairs.

**Why it is true.** Upstairs the two points are the ends of a chord of the unit
circle, and a chord is no longer than its arc, `ω` times the gap.

![The largest measured slope against size of the weights times frequency for 200 random waves. All dots lie on the green line of equality; the dotted control line at half the value is below every dot.](slope-against-size-times-stretch.png)

**Measured** on 200 random waves: the largest slope is the bound to three
decimals (the bound is reached), so the control, half the bound, is broken in
every case (that follows from the first number and is not a separate test). No pair of inputs tried was further apart upstairs than the frequency
times its gap.

So there are two ways to buy a squigglier line: a lift that stretches more, or
bigger weights. Raising the frequency is the first. Training is the second.

> **Key takeaway.** Slope = tilt of the plane times stretch of the lift, at most.

### Theorem 4. Flat above, squiggly below

**In plain words.** The model is a flat function applied after the lift. A
point is on the squiggly line exactly when its lift is on the flat plane, and a
squiggly decision boundary is a flat one upstairs.

**Rests on:** nothing else in the repository, except that the second statement uses `data_point_is_on_the_line_exactly_when_label_is_output`.

```lean
theorem lifted_model_is_flat_model_after_the_lift :
    let model_downstairs := EVALUATE_LIFTED_MODEL features weights
    let flat_after_lift  := EVALUATE_FLAT_MODEL weights ∘ features  -- `∘` chains two functions: lift first, then the flat one
    model_downstairs = flat_after_lift :=
```

*Read aloud:* the model downstairs is the flat function composed with the lift.

```lean
theorem flat_model_of_a_blend_is_the_blend
    (feature_vector : Weights)
    (other_vector : Weights)
    (fraction : ℝ) :
    let blended_vector :=
      (1 - fraction) • feature_vector + fraction • other_vector   -- `•` scales a vector by a number; the two shares add up to 1
    let value_at_blend := EVALUATE_FLAT_MODEL weights blended_vector
    let value_at_first := EVALUATE_FLAT_MODEL weights feature_vector
    let value_at_other := EVALUATE_FLAT_MODEL weights other_vector
    let blended_value  :=
      (1 - fraction) * value_at_first + fraction * value_at_other  -- the same shares, now of two numbers
    value_at_blend = blended_value := by
```

*Read aloud:* the flat function at a blend of two feature lists is the same
blend of its two values.

```lean
theorem point_is_on_the_line_exactly_when_its_lift_is_on_the_plane
    (data_point : DataPoint Inputs) :
    let squiggly_line := GET_GRAPH (EVALUATE_LIFTED_MODEL features weights)
    let flat_plane    := GET_GRAPH (EVALUATE_FLAT_MODEL weights)
    let lifted_point : DataPoint Weights :=
      (features data_point.1, data_point.2)                       -- lift the input (`.1`), keep the label (`.2`)
    let is_on_the_line  := EMBED_DATA_POINT data_point ∈ squiggly_line
    let is_on_the_plane := EMBED_DATA_POINT lifted_point ∈ flat_plane
    is_on_the_line ↔ is_on_the_plane := by
```

*Read aloud:* a data point is on the line exactly when its lifted point is on
the plane.

```lean
theorem squiggly_boundary_is_a_flat_boundary_upstairs :
    let squiggly_boundary :=
      {input | EVALUATE_LIFTED_MODEL features weights input = 0}  -- the inputs the classifier scores zero
    let flat_boundary :=
      {feature_vector | EVALUATE_FLAT_MODEL weights feature_vector = 0}  -- a flat plane through the origin
    let inputs_lifted_onto_it := features ⁻¹' flat_boundary       -- `⁻¹'`: every input that the lift sends into the set
    squiggly_boundary = inputs_lifted_onto_it :=
```

*Read aloud:* the inputs scored zero are the inputs whose lifts lie on a flat
plane through the origin.

**Why it is true.** Each is the definition of the model read in a new way. The
blend rule is the linearity of the inner product. The last one is the picture
behind support vector machines (**recollected**: Boser, Guyon and Vapnik 1992 [@boser1992margin]).

![Two scatter plots of the value at a blend of two feature lists against the blend of the two values. Left, a flat plane upstairs: every dot on the diagonal. Right, the control, a bent surface: dots scattered far above and below it.](blend-upstairs-flat-and-bent.png)

**Measured**, one random lift, 1000 blends: the two sides differ by at most
`1.8e-15`; the bent control differs by up to 39.5. The notebook's checks of the
three other statements compute the same expression twice, so they are true by
construction and are not evidence.

> **Key takeaway.** For a fixed lift, everything squiggly is in the lift and everything learned is flat.

### Theorem 5. The kernel trick

**In plain words.** If the weights moved from their start only along the lifted
data points, then the prediction at a new input is the old prediction plus, for
each data point, a number times the kernel between that point and the new input.
The lift itself is never needed.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem kernel_trick
    (examples : Finset Examples)
    (start_weights : Weights)
    (data_inputs : InputPerExample Examples Inputs)
    (coefficients : NumberPerExample Examples)
    (input : Inputs) :
    let weight_change :=
      ∑ i ∈ examples, coefficients i • features (data_inputs i)   -- each lifted data point, scaled by its own number
    let end_weights    := start_weights + weight_change
    let new_prediction := EVALUATE_LIFTED_MODEL features end_weights input
    let old_prediction :=
      EVALUATE_LIFTED_MODEL features start_weights input
    let kernel_with_the_data :=
      ∑ i ∈ examples,
        coefficients i * GET_LIFT_KERNEL features (data_inputs i) input  -- only the kernel appears: no feature vector is left
    new_prediction = old_prediction + kernel_with_the_data := by
```

*Read aloud:* new prediction equals old prediction plus the sum over the data
of coefficient times kernel.

**Why it is true.** An inner product with a sum is the sum of the inner
products, and `φ(x_i) · φ(z)` is the kernel. The plane upstairs can have any
number of dimensions, even infinitely many, and the work stays downstairs: the
theorem is stated for any inner product space.

![Size of the difference between the answer of the weights and the kernel sum, 200 random cases, on a log scale. Dots for weights moved along the lifted data sit near 1e-15. Crosses for the control, with a part of the move outside, sit mostly between 1e-4 and 1.](kernel-sum-against-the-weights.png)

**Measured**, 200 cases, 200 random ReLU features and 12 data points: relative
difference at most `6.3e-16`. The control (part of the move outside the span of
the data) differs by a median of 0.0041. **Its predicted threshold, a median
above 0.01, failed.** The control is still about thirteen orders of magnitude
above the real check, but the number written down was too high.

> **Key takeaway.** Weights built from the data need only the kernel.

### Theorem 6. Training keeps the weights in the directions of the features

**In plain words.** After any number of steps of gradient descent, the weights
differ from the start by a combination of the lifted training points. So the
kernel trick applies to a trained model. This holds for the squared loss and for
any other way of reading the error.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem gradient_descent_stays_in_the_directions_of_the_features
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ) :
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights
    ∃ vector : Outputs,
      let moved_weights := start_weights + adjoint predict vector
      trained_weights = moved_weights := by
```

*Read aloud:* the trained weights are the start plus the transpose of `A`
applied to some vector with one number per training point.

```lean
theorem training_stays_in_the_directions_of_the_features
    (predict : Weights →L[ℝ] Outputs)
    (error_of : Outputs → Outputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ) :
    ∃ vector : Outputs,
      let trained_weights :=
        (TAKE_ERROR_STEP predict error_of learning_rate)^[step_count]
          start_weights
      let moved_weights := start_weights + adjoint predict vector
      trained_weights = moved_weights := by
```

*Read aloud:* the same, whatever function turns outputs into errors.

**Why it is true.** Every step adds `A.T` times something, and a sum of such
terms is again `A.T` times something.

`A.T c` is the sum `Σ cᵢ φ(xᵢ)` of Theorem 5, which is what a transpose does. The statement at the
end of this section joins the two.

![Share of the weight movement that lies outside the span of the lifted data, against the training step, on a log scale. Squared loss and logistic loss stay near 1e-15. The control, Adam, stays near 0.7.](gradient-descent-stays-adam-leaves.png)

**Measured**, one seed, 2000 steps: share outside `3e-15` (squared) and `2e-15`
(logistic). The control, Adam, ends with 0.70 of its movement outside: scaling
each weight's step on its own leaves the span.

> **Key takeaway.** Plain gradient descent gives a kernel model; Adam on the same features does not.

**The join with the kernel trick** (**proved**). After any number of steps, with any loss, the
model's output is the start's output plus a weighted sum of kernels at the training examples.

```lean
theorem after_any_number_of_gradient_steps_the_model_is_start_plus_kernels
    {Examples Space : Type*} [Fintype Examples]
    [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (features : Examples → Space)
    (weights : ℕ → Space)
    (pushes : ℕ → Examples → ℝ)
    (learning_rate : ℝ)
    (gradient_steps : ∀ t, weights (t + 1)
      = weights t - learning_rate • ∑ i, pushes t i • features i)
    (step_count : ℕ) :
    ∃ coefficients : Examples → ℝ, ∀ input_features : Space,
      let output := inner ℝ (weights step_count) input_features
      let start_output := inner ℝ (weights 0) input_features
      let kernel_sum :=
        ∑ i, coefficients i * inner ℝ (features i) input_features
      output = start_output + kernel_sum := by
```

*Read aloud:* there are coefficients, one for each example, such that at every input the output is
the start plus their sum against the kernels.

*Why it is true.* Every step adds a combination of the features of the examples.

### Theorem 7. A kernel from a lift is symmetric and never negative

**In plain words.** The kernel does not care which input comes first, and summed
over all pairs of data points with any weights it is never below zero, because
the sum is the squared length of one vector upstairs.

**Rests on:** nothing else for the first two; the third rests on the second.

```lean
theorem lift_kernel_is_symmetric
    (input : Inputs)
    (other_input : Inputs) :
    let kernel         := GET_LIFT_KERNEL features input other_input
    let swapped_kernel := GET_LIFT_KERNEL features other_input input
    kernel = swapped_kernel :=
```

*Read aloud:* `k(x, z) = k(z, x)`.

```lean
theorem lift_kernel_over_all_pairs_is_a_squared_length
    (examples : Finset Examples)
    (data_inputs : InputPerExample Examples Inputs)
    (coefficients : NumberPerExample Examples) :
    let kernel_over_all_pairs :=
      ∑ i ∈ examples, ∑ j ∈ examples,
        coefficients i * coefficients j
          * GET_LIFT_KERNEL features (data_inputs i) (data_inputs j)  -- every pair `(i, j)`, a data point with itself included
    let vector_upstairs :=
      ∑ i ∈ examples, coefficients i • features (data_inputs i)   -- each lifted data point, scaled by its own number
    let squared_length := ‖vector_upstairs‖ ^ 2
    kernel_over_all_pairs = squared_length := by
```

*Read aloud:* the weighted sum over all pairs is the squared length of the
weighted sum of lifted points.

```lean
theorem lift_kernel_over_all_pairs_is_at_least_zero
    (examples : Finset Examples)
    (data_inputs : InputPerExample Examples Inputs)
    (coefficients : NumberPerExample Examples) :
    let kernel_over_all_pairs :=
      ∑ i ∈ examples, ∑ j ∈ examples,
        coefficients i * coefficients j
          * GET_LIFT_KERNEL features (data_inputs i) (data_inputs j)  -- every pair `(i, j)`, a data point with itself included
    0 ≤ kernel_over_all_pairs := by
```

*Read aloud:* that sum is at least zero.

**Why it is true.** Multiply out the squared length. In matrix words: all
eigenvalues of `K` are zero or more. The other direction, that every symmetric
never-negative kernel comes from some lift, is a known theorem
(**recollected**: Mercer, Moore and Aronszajn) and is not proved here.

![Eigenvalues of two 15 by 15 similarity matrices in increasing order. The kernel from a lift has none below zero. The control, a box similarity equal to 1 for inputs closer than 1, has six clearly negative eigenvalues.](lift-kernel-has-no-negative-strength.png)

**Measured**, 200 data sets of 15 points: the smallest eigenvalue over the
largest is at worst `-2e-16` (rounding). The control, "1 if the inputs are
closer than 1", reaches `-1.86`, so it is no lift's kernel.

> **Key takeaway.** A negative eigenvalue means your similarity is not a kernel.

**The converse for finitely many points** (**proved**). A symmetric table with `cᵀ K c ≥ 0` for
every `c` is `A Aᵀ`: row `i` of `A` is a lift of example `i` with these inner products.

```lean
theorem a_symmetric_table_with_no_negative_strength_is_a_table_of_inner_products
    {Examples : Type*} [Fintype Examples]
    (table : Matrix Examples Examples ℝ)
    (table_is_symmetric : tableᵀ = table)
    (no_negative_strength : ∀ c : Examples → ℝ, 0 ≤ c ⬝ᵥ (table *ᵥ c)) :
    ∃ lifts : Matrix Examples Examples ℝ, table = lifts * liftsᵀ := by
```

*Read aloud:* a symmetric table of no negative strength is a table of inner products.

Symmetry cannot be dropped: the quarter turn of the plane has `cᵀ K c = 0` for every `c` and is no
`A Aᵀ` (**proved**, `without_symmetry_no_negative_strength_is_not_enough`).

### Theorem 8. The travel sees only the kernel

**In plain words.** The distance from the start to the nearest fit is the length
of `A.T K⁻¹ r`. Its square is `r · K⁻¹ r`. No feature appears once `K` is
known. With no penalty this fit is kernel regression.

**Rests on 1 theorem of the repository:** `length_of_pulled_back_solution_depends_on_kernel_only`.

```lean
theorem travel_depends_on_the_kernel_only
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel   := GET_TRAVEL linear_predict labels start_weights
    let residual := GET_RESIDUAL linear_predict labels start_weights
    let pullback := adjoint predict (kernel_inverse residual)  -- the move that cancels the residual
    travel = ‖pullback‖ := by
```

*Read aloud:* the travel is the length of the move along the features that
cancels the residual.

**Why it is true.** That move fits. Any other fit differs from it by a move at
right angles to every lifted data point, which only adds length. The hypothesis
`kernel_inverse_works` says `K` can be inverted, so every list of outputs can be
fitted.

![Log-log scatter of the square root of r K inverse r against the length of the shortest fitting move, 200 problems: every dot on the diagonal. Crosses for the control, which uses only the diagonal of K, lie far below it.](travel-from-the-kernel-alone.png)

**Measured**, 200 problems: relative difference at most `3e-14`. The control,
the diagonal of `K` only, is off by a median of 68 per cent.

> **Key takeaway.** `r · K⁻¹ r` is the squared travel: cheap along strong patterns, dear along weak ones.

### Theorem 9. One training step changes the errors by the kernel only

**In plain words.** One step of gradient descent takes the errors `r` to
`r - rate × K r`.

**Rests on no other theorem of the repository**, only on Mathlib.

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

*Read aloud:* the error after is the error before minus the rate times `K`
applied to it.

**Why it is true.** The step adds `rate × A.T r` to the weights, so the outputs
gain `rate × A A.T r`.

![Size of the training error against the step, on a log scale. Gradient descent on the weights and the recursion with K lie on top of each other and fall to 1e-8. The control, the recursion with a kernel of 20 of the 60 features, falls far more slowly.](errors-follow-the-kernel.png)

**Measured**, one seed, 100 steps: difference `3e-16`; control, 0.16.

> **Key takeaway.** The training curve of a linear model is fixed by `K`, the labels and the rate.

### Theorem 10. Kernel ridge regression along one pattern

**In plain words.** Let the residual lie along one pattern of strength `s`. With
penalty `λ` the share `λ / (s + λ)` of the error is left, gradient descent with
weight decay rests at that fit (`decay_step_rests_at_the_weight_decay_fit`), and
the answer at a new input moves by the overlap of its test row with `r`, divided
by `s + λ`.

**Rests on:** the second statement rests on the first; the others on Mathlib only.

```lean
theorem weight_decay_leaves_a_share_of_the_residual
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let ridge_residual :=
      GET_RESIDUAL linear_predict labels ridge_fit
    let start_residual :=
      GET_RESIDUAL linear_predict labels start_weights
    let share_left     :=
      decay_strength / (kernel_strength + decay_strength)  -- the penalty's part of the total pull
    let left_over      := share_left • start_residual
    ridge_residual = left_over := by
```

*Read aloud:* what is left is the penalty's share, `λ / (s + λ)`, of what was
missing.

```lean
theorem weight_decay_fit_is_a_resting_point
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let data_pull    :=
      adjoint predict (GET_RESIDUAL linear_predict labels ridge_fit)
    let penalty_pull := decay_strength • (ridge_fit - start_weights)
    data_pull = penalty_pull := by
```

*Read aloud:* at this fit the pull of the data equals the pull of the penalty.

```lean
theorem weight_decay_is_spare_parameters
    (features : Weights)
    (kernel_strength : ℝ)
    (decay_strength : ℝ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let answer_at_fit   := inner ℝ features ridge_fit
    let answer_at_start := inner ℝ features start_weights
    let overlap         := inner ℝ (predict features)
      (GET_RESIDUAL linear_predict labels start_weights)
    let shift           := overlap / (kernel_strength + decay_strength)
    answer_at_fit = answer_at_start + shift := by
```

*Read aloud:* the answer at a new input is the start answer plus the overlap of
its test row with the residual, over `s + λ`.

**Why it is true.** On one pattern `K` is just the number `s`, so the fit is
`start + A.T r / (s + λ)`, and the three facts follow by substitution.

For **any** labels the two solves give the same weights: that is Theorem 11.

![Share of the error left against the penalty on a log axis. The curve penalty over strength plus penalty and the dots for labels along one pattern coincide and pass one half where the penalty equals the strength. The dotted control, random labels, leaves the curve in the middle.](ridge-leaves-its-share.png)

**Measured**, one seed, 40 penalties: the share matches to `5e-16`; the control
(labels not along one pattern) misses the formula by up to 0.053.

> **Key takeaway.** The penalty divides each pattern's work by `s + λ`, so weak patterns stop being dear.

### Theorem 11. Ridge on the features equals ridge on the kernel

**In plain words.** Ridge regression can be solved two ways. One inverts a
matrix with a row for each feature, the other a matrix with a row for each
example. Both give the same weights, for every list of labels. With far more
features than examples, solve the small one.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem ridge_on_features_equals_ridge_on_the_kernel
    (feature_table : Matrix Examples Features ℝ)
    (decay : ℝ)
    (feature_side_is_invertible :
      IsUnit (feature_tableᵀ * feature_table
        + decay • (1 : Matrix Features Features ℝ)).det)
    (kernel_side_is_invertible :
      IsUnit (feature_table * feature_tableᵀ
        + decay • (1 : Matrix Examples Examples ℝ)).det) :
    let feature_side :=
      feature_tableᵀ * feature_table + decay • (1 : Matrix Features Features ℝ)
    let kernel_side :=
      feature_table * feature_tableᵀ + decay • (1 : Matrix Examples Examples ℝ)
    feature_side⁻¹ * feature_tableᵀ = feature_tableᵀ * kernel_side⁻¹ := by
```

*Read aloud:* `(AᵀA + λ)⁻¹ Aᵀ` equals `Aᵀ (AAᵀ + λ)⁻¹`. This is the
push-through identity.

**Why it is true.** `(AᵀA + λ) Aᵀ` and `Aᵀ (AAᵀ + λ)` are both
`AᵀAAᵀ + λAᵀ`. Multiply by the two inverses.

**What is assumed.** That both matrices can be inverted. This is true for every
`λ > 0`; the theorem takes it as a hypothesis, and it is **proved** separately below. The theorem
also does not say
that these weights are the one and only minimiser of the ridge loss
`‖y - A w‖² + λ‖w‖²` (**argued**). Multiplying the weights by `φ(z)` gives
`k(z, X) (K + λI)⁻¹ y` (**argued**: one more transpose, not a Lean statement).

![Relative difference of the two sides against the penalty, on log scales, for three shapes of feature table. Solid lines lie between 1e-15 and 3e-12, falling as the penalty grows. Dotted control lines, the kernel side with twice the penalty, lie between 3e-4 and 1.](feature-side-equals-kernel-side.png)

**Measured**, one seed, 20 tables for each of 10×200, 30×30 and 80×15, five
penalties: the relative difference is at most `2.8e-12`. The control, the kernel
side with penalty `2λ`, was predicted to differ by more than `1e-3` in every
case. **It failed**: the smallest difference is `2.9e-4`, at the smallest
penalty, where doubling it changes little. An earlier check of the same claim on
500 features and 30 points gave the same test answers to `7e-14`, against 0.099
for its control.

> **Key takeaway.** Solve whichever side is smaller: features or examples.

**Both matrices are invertible for a positive penalty** (**proved**), so the assumption of
Theorem 11 always holds when `λ > 0`.

```lean
theorem both_ridge_matrices_are_invertible_for_a_positive_decay
    {Examples Features : Type*} [Fintype Examples] [Fintype Features]
    [DecidableEq Examples] [DecidableEq Features]
    (feature_table : Matrix Examples Features ℝ)
    {decay : ℝ}
    (decay_pos : 0 < decay) :
    let feature_side :=
      feature_tableᵀ * feature_table + decay • (1 : Matrix Features Features ℝ)
    let kernel_side :=
      feature_table * feature_tableᵀ + decay • (1 : Matrix Examples Examples ℝ)
    IsUnit feature_side.det ∧ IsUnit kernel_side.det := by
```

*Read aloud:* for `λ > 0`, `AᵀA + λ` and `AAᵀ + λ` both have an inverse.

**Leave-one-out from one solve** (**proved**). Let `G = K + λ` and `c = G⁻¹ y`. Fit on all
examples but number `i`. Its miss on example `i` is `c_i / (G⁻¹)_ii`.

```lean
theorem leave_one_out_error_is_coefficient_over_diagonal_of_the_inverse
    (table : Matrix Examples Examples ℝ)
    (table_is_definite : table.PosDef)
    (labels : Examples → ℝ)
    (left_out : Examples)
    (coefficients : Examples → ℝ)
    (zero_at_the_left_out : coefficients left_out = 0)
    (solves_the_other_rows :
      ∀ j, j ≠ left_out → (table *ᵥ coefficients) j = labels j) :
    let error := labels left_out - (table *ᵥ coefficients) left_out
    let full_coefficient := (table⁻¹ *ᵥ labels) left_out
    let inverse_diagonal := table⁻¹ left_out left_out
    error = full_coefficient / inverse_diagonal := by
```

*Read aloud:* for coefficients that are zero at the left-out example and solve every other row,
label minus prediction there is the full coefficient over the diagonal entry of the inverse.

*Why it is true.* Subtract from `c` the multiple `c_i / (G⁻¹)_ii` of column `i` of `G⁻¹`. The result
is zero at `i` and solves the other rows. Such coefficients exist
(`there_are_coefficients_that_leave_one_example_out`). The figure of the leave-one-out pick in the
advice below is measured with this formula.

### Theorem 12. The catch: fix the lift first

**In plain words.** Any function at all is flat in some lift: take the function
itself as the one feature. So "it is flat upstairs" says nothing unless the lift
is fixed before the labels are seen. A fixed lift with fewer weights than data
points cannot fit some labels.

**Rests on:** the first on nothing else; the second on `fitting_everything_needs_one_parameter_per_number`.

```lean
theorem any_function_is_flat_in_some_lift
    {Inputs : Type*}
    (model : Model Inputs) :
    ∃ features : FeatureMap Inputs ℝ,
      let lifted_model := EVALUATE_LIFTED_MODEL features 1  -- the feature is one number, and the weight is the number 1
      lifted_model = model :=
```

*Read aloud:* for every model there is a lift in which it is the flat function
with weight 1.

```lean
theorem too_few_weights_cannot_fit_something
    (predict : Weights →ₗ[ℝ] Outputs)
    (too_few_weights : finrank ℝ Weights < finrank ℝ Outputs) :    -- fewer weights than data points
    ∃ labels : Outputs,
      let no_weights_fit_them := ∀ weights, predict weights ≠ labels
      no_weights_fit_them := by
```

*Read aloud:* with fewer weights than outputs, some labels are fitted by no
weights.

**Why it is true.** A linear map cannot reach more dimensions than it starts
from. That is the real content of the lift: a fixed one buys a fixed amount of
squiggle.

![Largest miss against the number of training points for five fixed Fourier features, on a log scale. Up to five points the miss is about 1e-14; from six points it jumps to about 1.](five-features-fit-five-points.png)

**Measured**, 100 label sets per size, 5 features: the largest miss is at most
`1.2e-14` up to 5 points and the median miss is at least 0.34 from 6 points on.
That the one-feature lift fits exactly is true by construction (the code takes the
labels as the feature) and is not evidence.

> **Key takeaway.** Flatness upstairs is only a statement when upstairs was chosen first.

## 5. Wide networks: the neural tangent kernel

The last layer of any network is a flat plane over a lift, and the lift is
everything before it (**argued**: it is the definition of a last linear layer).

- **Frozen earlier layers.** The lift is fixed and Section 4 applies as it
  stands.
- **All layers trained.** Freeze the slope of the output in the weights at the
  start: `f(x; θ) ≈ f(x; θ₀) + ∇f(x; θ₀) · (θ - θ₀)`. This approximation is
  linear in the change of weights, with features `∇f(x; θ₀)`, so Section 4
  applies to **it** (**argued**, by construction). Its kernel, the inner product
  of two gradients, is the **neural tangent kernel**.
- **When is the approximation good?** When the network is very wide, with the
  output scaled by `1/√width`, and trained gently, the lift barely moves
  (**recollected**: Jacot and others 2018 [@jacot2018ntk]; Chizat and others
  2019 say that the scaling is what does it [@chizat2019lazy]).
- **Otherwise** the lift moves during training. The network is choosing its own
  upstairs, which is what "learning features" means. Nothing here covers that
  (**open**).

A small test: one hidden layer of ReLU units, 8 training points, 2000 steps,
compared with its own linearisation trained the same way (**measured**, median
of 5 seeds):

| width | 16 | 64 | 256 | 1024 | 4096 |
|---|---|---|---|---|---|
| gap to the linearised model (lower is better) | 0.204 | 0.136 | 0.095 | 0.063 | 0.030 |
| relative change of the tangent kernel | 1.12 | 0.49 | 0.092 | 0.033 | 0.015 |
| control, output scaled by `1/width`: gap | 0.60 | 0.63 | 0.60 | 0.58 | 0.59 |

![Three panels. Left: the gap between the network and its tangent kernel model falls with width for the 1 over square root of width scaling and stays flat for the 1 over width control. Middle: the relative change of the kernel falls from about 1 to 0.015, and stays near 1 for the control. Right: at width 16 the network and its linearisation differ visibly; at width 4096 they nearly coincide through the 8 training points.](wide-network-and-its-tangent-kernel.png)

The gap fell by a factor of 7 from width 16 to 4096 (predicted: at least 5), the
kernel change by a factor of 76, and the control did not fall (ratio 0.99). The
hypothesis **held** on this one small problem. It is no evidence about deep
networks.

## 6. What to do with it

1. **Fit kernel ridge regression first, as a baseline** (**argued**). With a few
   thousand points or fewer it is one linear solve. It needs `n × n` numbers,
   however long the lift is. Pretrained embeddings with a frozen backbone are a
   lift, so this applies to them as they stand. If there are fewer features than
   examples, solve on the feature side instead: the weights are the same
   (**proved**, Theorem 11, when both matrices can be inverted).

   ```python
   K = kernel(X, X)                      # n x n
   c = np.linalg.solve(K + lam * np.eye(len(X)), y)
   prediction = kernel(X_new, X) @ c
   ```

2. **Choose the width and the penalty by leave-one-out, from one solve.** With
   `G = K + λI` and `c = G⁻¹ y`, the vertical error at point `i` when it is left
   out of the fit is `c_i / (G⁻¹)_ii` (**recollected**:
   [@rasmussen2006gaussian]; **measured**: equal to 40 refits to `3e-15`, while
   the training residual `λ c` is off by a median of 20 per cent).

   ```python
   G_inverse = np.linalg.inv(K + lam * np.eye(len(X)))
   left_out_errors = (G_inverse @ y) / np.diag(G_inverse)
   ```

3. **Never choose them by the training error** (**measured**). Over 50 draws of
   40 noisy points, the training-error pick had a test error a median of 4500
   times the best on the grid. The leave-one-out pick was a median 1.55 times
   the best, and 4 times or worse in one draw in ten. **The prediction of at
   most 1.5 failed.** Leave-one-out is far better, not a guarantee.

   ![Left: the leave-one-out errors from one solve lie on the diagonal against errors from refitting, while the training residuals are too small. Right: box plots of test error over best test error, on a log scale: the leave-one-out pick is near 1, the training-error pick is between a hundred and a hundred thousand.](leave-one-out-from-one-solve.png)

4. **Look at the eigenvalues of a home-made similarity** (**proved** for lift
   kernels that none is negative; **measured** that the box similarity has
   `-1.86`). A negative one means it is not a kernel, and the formulas of this
   page do not apply.
5. **Know which optimiser gives the kernel answer.** Plain gradient descent from
   zero stays in the span of the data (**proved**); Adam did not (**measured**,
   0.70 of the movement outside). To get the kernel fit of a linear head, solve
   it directly or use plain gradient descent.
6. **To ask whether your network behaves as a kernel**, compute the tangent
   kernel on a few inputs before and after training and take the relative change.
   A small change says the linearised picture is usable; a change near 1 says
   the features were learned (**argued**; the numbers 0.015 and 1.1 above are
   for a tiny network).
7. **To limit squiggle, limit weights times stretch** (**proved**, Theorem 3):
   use weight decay on the last layer, or lower frequencies in the lift.

## 7. How this meets the squiggly line

The squiggly line is a flat plane seen through the lift. Its slope is at most
the tilt times the stretch, and that slope sets how far the vertical error and
the nearest distance can differ (Theorem 1). Training moves the tilt, the travel
measures by how much, and the kernel gives the travel as `r · K⁻¹ r` without
ever naming a feature.

## What is not shown

- **A lift that moves.** Networks that learn features. **Open.**
- **Ridge regression as a minimiser.** That the ridge solution is the unique minimiser of the
  penalised squared error is **argued**; it needs the completion of the square, not written.
- **The nearest fit with no penalty at a new input**, `f(z) = f₀(z) + k(z, X) K⁻¹ r`,
  and that gradient descent with a small enough rate tends to it: **argued**.
- **The converse for kernels on all inputs** (Mercer, Moore and Aronszajn): **recollected**. Proved
  is the table of finitely many points; all inputs at once need a Hilbert space built from the
  kernel.
- **That wide networks follow their tangent kernel:** **recollected**, and
  **measured** on one small network only.
- **How much stretch a given lift has.** For the Fourier lift of one frequency
  it is at most that frequency (**proved**). Several frequencies side by side,
  at most `√(Σωⱼ²)`, is **argued**. Other lifts are not computed here.
  The sine wave picture is also in the chapter on the
  [Fourier lift](../fourier-lift/README.md).
- **Failed predictions:** the control of the by-hand check, the size of the
  control in Theorem 5, the control in Theorem 11, and the 1.5 bound for the
  leave-one-out pick.

## Run it yourself

From this folder, on the CPU, under a minute:

```
C:\ProgramData\miniconda3\python.exe -m jupyter nbconvert --to notebook --execute --inplace kernel_trick.ipynb
```

One seed per check unless said otherwise (the network test uses 5).

## Check yourself

**1.** With the lift `φ(x) = (1, x)`, what is `k(2, 3)`?

*Answer.* `1 + 2 × 3 = 7`.

**2.** In the example, what does the fit say at `z = 3`, with and without the
penalty 1?

*Answer.* Without: `9`. With: `1/4 + 9/2 = 4.75`.

**3.** A similarity matrix is `[[0, 1], [1, 0]]`. Is it the kernel of a lift?

*Answer.* No. With weights `(1, -1)` the sum over all pairs is `-2`, below zero
(Theorem 7).

**4.** A pattern has strength 0.01 and the residual along it has size 1. How far
must the weights travel, and what share is left with penalty 0.01?

*Answer.* `1/√0.01 = 10`. With the penalty, half is left.

**5.** Why does "any network's output is linear in some features" not help you
predict how it generalises?

*Answer.* The features could be the output itself (Theorem 12). Only a lift fixed
before the labels says something.

**6.** There are 1000 examples and 50 features. Which matrix do you invert for
ridge regression?

*Answer.* The 50 by 50 one, `AᵀA + λ`. It gives the same weights as the 1000 by
1000 kernel solve (Theorem 11).

## Key takeaways

- A model linear in its weights is a flat plane over a lift.
- A kernel is the inner product of two lifted inputs; it is symmetric and never negative.
- A trained fit is a sum of kernels at the training points.
- Ridge regression gives the same weights solved over features or over examples.
- Gradient descent, the travel and the test answers are all set by the kernel.
- A penalty `λ` turns the division by the strength `s` into a division by `s + λ`.
- Choose kernels by leave-one-out, not by training error.
- A wide network with the right scaling stays near its tangent kernel; a narrow or differently scaled one does not.

## Our contributions

No new results on this page: it restates kernel ridge regression in the words of the book, with proofs in Lean and some failed predictions.

- **Negative result.** The prediction that the width and ridge penalty picked by leave-one-out have a
  median test error at most 1.5 times the best on the grid **failed**: the median was 1.55, and one draw
  in ten was 4 times the best or worse.
- **Negative result.** Three predicted thresholds for controls **failed**: the hand example did not miss
  the label at 0, one gap had a median of 0.0041 against a predicted 0.01, and the smallest difference
  for a mismatched ridge penalty was `2.9e-4` against a predicted `1e-3`.
- **New proof in Lean.** The equality of ridge regression solved over features and over examples, and
  the squared distance to the nearest fit as a function of the kernel alone; the proofs checked by Lean
  (`ridge_on_features_equals_ridge_on_the_kernel`, `travel_depends_on_the_kernel_only`) were written for
  this book. **proved**.
- **New proof in Lean.** The leave-one-out error from one solve, invertibility of both ridge
  matrices and the gradient-descent model as a sum of kernels; the proofs checked by Lean
  (`leave_one_out_error_is_coefficient_over_diagonal_of_the_inverse`,
  `after_any_number_of_gradient_steps_the_model_is_start_plus_kernels`) were written for this book.
  **proved**.
- **Known.** The kernel trick and kernel ridge regression (Hoerl and Kennard 1970; Rasmussen and
  Williams 2006), the neural tangent kernel (Jacot and others 2018) and the lazy regime (Chizat and
  others 2019).

## Bibliography

- [@chizat2019lazy]
- [@hoerl1970ridge]
- [@jacot2018ntk]
- [@rasmussen2006gaussian]
- [@boser1992margin]
