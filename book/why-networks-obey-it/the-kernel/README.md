# The kernel

**In the repository:**
[`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean),
[`DoubleDescent.lean`](../../connection-to-double-descent/double-descent/DoubleDescent.lean),
notes [`../../connection-to-double-descent/double-descent/README.md`](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) and
[`fourier-and-relu-bridge.md`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md).
**You need:** the chapter [Travel](../travel/README.md).

> **Why it matters.** The weights need not be watched at all: a table of how alike the data points are
> decides how the training errors fall.
>
> **Where it fits.** A tool that the Learning claim rests on, after [Travel](../travel/README.md). Many
> later pages use it.

> **The main claim.** For a model that is linear in its weights, one gradient step changes the error on
> the data by the learning rate times the kernel times the error. So the training errors, the distance
> the weights travel and the peak of double descent can all be read off one table of how alike the data
> points are (the first two **proved**; where the test error peaks is **measured**).

## Preliminaries

You need the chapter [Travel](../travel/README.md) and these words, drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md):

- [slope](../../front-and-back-matter/preliminaries/README.md#slope) and [residual](../../front-and-back-matter/preliminaries/README.md#residual) (the error),
- [the feature matrix](../../front-and-back-matter/preliminaries/README.md#the-feature-matrix-a), the table of the features at the data points,
- [travel](../../front-and-back-matter/preliminaries/README.md#travel), how far the weights have to move,
- [pattern](../../front-and-back-matter/preliminaries/README.md#pattern), [strength](../../front-and-back-matter/preliminaries/README.md#strength) and
  [the kernel and its weakest strength](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength).

## How to read this page

Section 1 shows the effect. Section 2 fixes the words and symbols. Sections 3 to 6 hold the numbered
statements: the step and its factor, the travel and double descent, label noise, and four habits of
training. Then come the four claims, the experiments, what is not shown, questions and the takeaways.

Each claim is marked. **proved**: a Lean theorem says it. **measured**: a notebook shows it for the
cases run. **recollected**: taken from a paper that was not read again here. **open**: not settled.

## 1. The phenomenon

The chapter [Travel](../travel/README.md) measured how far the weights have to go. This chapter watches
them go, one step of gradient descent at a time. The surprise is that
you never need to look at the weights.

For each pair of data points, ask how much their feature vectors
overlap. Put those numbers in a table. That table is the **kernel**. It
says which data points the model treats as alike.

> One gradient step changes the error by: learning rate, times the
> kernel, times the error. The weights do not appear.

Here are two models fitted to the same labels. They have different numbers of weights, and their
weights are different, but their kernels are equal. Their errors fall together.

![The errors of two models with the same kernel, against the number of gradient steps: the two curves lie on each other.](../../connection-to-double-descent/double-descent/same-kernel-same-errors.png)

| model | weights | largest gap to the first model's errors, over 200 steps |
|---|---|---|
| same kernel, other weights | 23 against 17 | 2e-15 |
| another kernel, same starting error | | 0.76 |

The numbers are **measured** ([run it yourself](#run-it-yourself)).

## 2. Setting and notation

- **The model** is `predict`, a linear map from a list of weights to a list of outputs, one output for
  each data point. Its transpose is `adjoint predict`.
- **The error** (also the residual) is `labels − predict weights`.
- **The kernel** is `predict (adjoint predict ...)`: the matrix of `predict` times its transpose, one row
  and one column for each data point.
- **A pattern** is a list of numbers, one per data point, that the kernel only scales. The scale is its
  **strength**. In standard words these are the eigenvectors and eigenvalues of the kernel.
- **Travel** is the distance from the starting weights to the nearest weights that fit every label.

**What the theorems assume.** The Lean statements hold for every linear map `predict`: any features, any
data points, any number of inputs. The waves of the experiments and the small matrices of the diagrams
are only examples, chosen to make the pictures legible. A network whose features move is not covered.

## 3. One step, and what follows from it

### Definition 1 (the kernel)

For each pair of data points, take the overlap of their feature vectors. The table of these numbers is
the kernel, `predict (adjoint predict ...)`.

### The statement

**Theorem 1 (one step).**

> One gradient step changes the error by: learning rate, times the kernel, times the error (**proved**).

[`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean)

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

*In words:* the error after a step is the error before it, less the learning rate times the kernel
applied to the error before it.

`adjoint predict` is the matrix of `predict` turned on its side: the
transpose. So `predict (adjoint predict ...)` is the matrix times its
transpose. That is the kernel.

**Idea of the proof.** A gradient step adds `learning_rate × transpose × error` to the weights.
That is what the gradient of squared error is, and it is the definition
of `TAKE_GRADIENT_STEP`. The model is linear, so its outputs change by
the matrix times that. The new error is the old error minus that
change. It is three lines of algebra.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: for three data points and four weights, bars of the error before one step, of the learning rate times the kernel times that error, and of the error after, which is the difference of the first two.](kernel-one-step.png)

> **Key takeaway.** The weights never appear: the kernel and the error decide the next error.

### Same kernel, same learner

**Theorem 2 (same kernel).**

> Two models with the same kernel go through the same errors at every
step (`same_kernel_gives_same_training_path`), and their nearest fits are
equally far away (`same_kernel_gives_same_travel`). Their weights can be
entirely different things. A Fourier series and a ReLU network with a
trained last layer are the same learner whenever their kernels agree.

(**Proved.**) [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean)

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

*In words:* equal kernels and equal starting errors give equal errors after every number of steps, and,
where every output can be produced, equal travel.

**Idea of the proof.** Theorem 1 gives the next error from the kernel and the error alone, so two models
that agree on both stay together, step by step. The travel is a formula in the same two things.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: on the left the size of the error of a model with 4 weights and of a model with 6 weights and the same kernel, lying on each other over 12 steps; on the right their weights, which differ.](kernel-same-kernel.png)

> **Key takeaway.** For training, a model is its kernel.

### One direction at a time

**Theorem 3 (one factor per step).**

> Along a pattern of strength `strength`, one step multiplies the error by
> `1 − learning_rate × strength` (**proved**).

[`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean)

```lean
theorem one_step_shrinks_one_direction
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights)
    {direction : Outputs}
    {kernel_strength : ℝ}
    (direction_is_stretched :
      predict (adjoint predict direction) = kernel_strength • direction) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let next_weights :=
      TAKE_GRADIENT_STEP predict labels learning_rate weights
    let error_before := inner ℝ direction
      (GET_RESIDUAL linear_predict labels weights)
    let error_after  := inner ℝ direction
      (GET_RESIDUAL linear_predict labels next_weights)
    let shrink       := 1 - learning_rate * kernel_strength  -- the step removes `learning_rate * kernel_strength` of the error
    error_after = shrink * error_before := by
```

*In words:* the part of the error that lies along a pattern is multiplied by one fixed number.

**Idea of the proof.** Apply Theorem 1 and read it along the pattern: the kernel only scales the pattern,
by its strength.

**Try numbers.** A strength is a squared output change per squared weight change, and the learning rate
is its inverse, so their product and the factor are plain numbers with no unit. With learning rate 0.1 and
strength 5 the factor is 0.5: the error along the pattern, in units of the output, halves every step. With
strength 0.05 the factor is 0.995, and halving takes about 140 steps. Strong directions are learned first.
Weak ones wait.

![Diagram of the one factor per step, a schematic drawn by a script from the chapter's numbers: on the left the factor 1 minus learning rate times strength against strength, with the points for strength 5 (factor 0.5) and strength 0.05 (factor 0.995) and the limit at learning rate times strength 2; on the right the error left against steps for those two directions.](../../connection-to-the-shape-of-a-network/the-lift/diagram-one-factor-per-step.png)

*Diagram of the numbers above (learning rate 0.1), drawn from them by
`book/connection-to-the-shape-of-a-network/the-lift/diagrams.ipynb`; it is a schematic, not a measurement. On the left, look at where the two
points sit on the line: the factor is the whole story. On the right, look at
the two curves: half the error is gone after 1 step for strength 5, and after
about 140 steps for strength 0.05.*

This one factor is behind a long list of known effects, and the chapter [One factor, again and again](../../a-map/one-factor/README.md)
goes through them. Two are worth having now.

- If `learning_rate × strength` is above 2, the factor is below −1 and
  the error grows. That is the largest usable learning rate.
- With tight features (the chapter [Travel](../travel/README.md)) every direction has the same strength,
  so the whole error shrinks by `(1 − learning_rate × squared_length)`
  per step, and the learning rate `1 / squared_length` fits in one step.

> **Key takeaway.** Strong patterns are learned first, and a learning rate above 2 over the largest strength makes the error grow.

## 4. The travel and double descent

The travel can be read off the kernel too.

**Theorem 4 (the price of a pattern).**

> A part of the error along a pattern of strength zero cannot be fitted by any weights. Along a pattern
> of positive strength, the travel is the size of that part divided by `√strength` (**proved**).

[`DoubleDescent.lean`](../../connection-to-double-descent/double-descent/DoubleDescent.lean)

```lean
theorem no_fit_along_a_direction_of_zero_strength
    (predict : Weights →L[ℝ] Outputs)
    {residual : Outputs}
    (residual_ne_zero : residual ≠ 0)
    (kernel_kills_residual : predict (adjoint predict residual) = 0) :
    let can_be_produced := ∃ step : Weights, predict step = residual
    ¬ can_be_produced := by
```

```lean
theorem travel_along_a_direction_equals_residual_over_root_of_strength
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {strength : ℝ}
    (strength_pos : 0 < strength)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_is_stretched : IS_STRETCHED_BY predict strength
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights)) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let price         := √strength  -- travel is residual over `√strength`
    travel = residual_size / price := by
```

*In words:* a weak pattern is expensive to fit, and a pattern of no strength cannot be bought at all.

**Idea of the proof.** The nearest fit moves the weights along `adjoint predict` of the pattern. The
squared length of that move is the squared size of the error divided by the strength.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: the travel for an error of size 3 against the strength, on log scales, a straight line, with the points at strength 4 (travel 1.5) and strength 0.0001 (travel 300).](kernel-travel-and-strength.png)

> **Key takeaway.** Travel is the error divided by the root of the strength.

**Theorem 5 (a fit near the start is tame).**

> A fit's output at any input differs from the starting model's by at most the size of the features there
> times the travel (**proved**).

```lean
theorem fit_near_the_start_is_tame_everywhere
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel := GET_TRAVEL linear_predict labels start_weights
    ∃ weights : Weights,
      let fits_the_data := predict weights = labels
      let output_change := GET_OUTPUT_CHANGE weights start_weights
      let allowed       := fun features : Weights => ‖features‖ * travel
      let is_tame       := ∀ features, output_change features ≤ allowed features
      fits_the_data ∧ is_tame := by
```

*In words:* there is a fit whose output, anywhere, moves by no more than a multiple of its travel.

**Idea of the proof.** The change of the output is the inner product of the features with the move of the
weights, and an inner product is at most the product of the two lengths.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: the change of the output at 200 new inputs against the size of their features, every point under the line of slope equal to the travel.](kernel-tame.png)

> **Key takeaway.** A short travel is a leash on the curve everywhere, not only at the data.

A fit that is far away has no such leash.

### Double descent

Now grow a model past the point where it can just fit its data. Below
that point some strengths are zero: the model cannot fit the noise, and
does not try. Just past it, the last direction to appear is very weak,
so the travel is enormous. Far past it, every direction is strong and
the travel is short.

| parameters | test error | travel to the fit |
|---|---|---|
| 5 | 0.097 | 0.76 |
| 21 | 80 800 | 385 |
| 65 | 0.305 | 0.58 |
| 513 | 0.31 | 0.17 |

In the table the parameters are a count of weights, the test error is a squared height (squared output
units) and the travel is a distance in the space of weights. It is **measured** by the notebook of this page (medians over 200 data sets,
[run it yourself](#run-it-yourself)). The graph below is from the notebook of the page
[Double descent](../../connection-to-double-descent/double-descent/README.md), which draws its
own data sets, so its values differ a little.

![Test error and travel against the number of parameters. Both peak where the model has as many parameters as training points.](../../connection-to-double-descent/double-descent/double_descent.png)

Unable to fit the noise is safe. Barely able is the worst case. Easily
able is safe again. That is double descent. What the noise adds, which
side of the peak is better and what the peak says about wrong labels are
in the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md).

### The shape of the dip

Why does the weak direction appear just there? The **weakest strength** is the smallest strength of any
pattern the model can move at all. Below as many features as data points it is taken over the ways to
combine the features, and from there on over the patterns.

**Theorem (the weakest strength dips at the threshold).**

> Add features one at a time. The weakest strength falls until there are as many features as training
> points, and rises after (**proved**, for any features and any points).

[`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean)

```lean
theorem weakest_strength_falls_until_the_threshold_and_rises_after
    [FiniteDimensional ℝ Outputs]
    (columns : ℕ → Outputs)
    (some_training_point : 0 < Module.finrank ℝ Outputs) :
    let point_count := Module.finrank ℝ Outputs
    let strength    := GET_WEAKEST_STRENGTH_AT columns
    let falls_until_the_threshold :=
      ∀ parameter_count later_count,
        1 ≤ parameter_count → parameter_count ≤ later_count →
        later_count ≤ point_count →
        strength later_count ≤ strength parameter_count
    let rises_after_the_threshold :=
      ∀ parameter_count later_count,
        point_count ≤ parameter_count → parameter_count ≤ later_count →
        strength parameter_count ≤ strength later_count
    falls_until_the_threshold ∧ rises_after_the_threshold := by
```

*In words:* adding features one at a time, the weakest strength never rises before the threshold and never
falls after it.

**Idea of the proof.** Below the threshold a new feature adds ways to combine the old ones, so the worst
combination can only get worse. Above it a new feature adds one more square to the strength of every
pattern, so none can fall. With as many of one as of the other, the two measures agree. The lemmas are on
[Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md#4-the-double-descent-theorem-the-weakest-pattern-is-weakest-at-the-threshold).

![The weakest strength against the number of features, on a log scale, for 30 data sets of 20 points and their median. Every curve falls to a sharp dip at 20 features and rises after it.](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent_weakest_strength.png)

The graph is **measured**, from [`double_descent.ipynb`](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb).
Which pattern is the weakest one? With two data points close together it is up at one of them and down at
the other, since hardly any feature tells them apart:

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: on the left the weakest pattern of 8 data points at 8 features, as bars, large and of opposite signs at the two close inputs 0.50 and 0.53; on the right the weakest strength against the number of features, falling to its lowest value at 8 and rising after.](kernel-weakest-pattern.png)

> **Key takeaway.** The hardest pattern is hardest exactly where the features are as many as the points.

The theorem places the dip of the weakest strength. It does not say how deep it is, and it is not a
statement about the test error (see [What is not shown](#what-is-not-shown)).

### When the features are ReLU units

With random ReLU units in place of waves, and only the output weights fitted, 20 units do not give 20
different features: units that bend between the same two data points repeat one another up to a straight
line. The kernel has rank 14 at 20 units (median, bends spread over the data), not 20, and rank 20 arrives
only at 97 units (**measured**,
[How many different features a ReLU layer has](../../connection-to-the-wind-tunnel/relu-rank/README.md)). On one
input the test error then has a broad hump and no sharp peak at 20. From two input dimensions up the peak
is at the size where the kernel reaches full rank, and at 10 and 20 dimensions that is 20 units again
(**measured**, one seed). So count the directions of the kernel, not the units. The account is in
[Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md#the-relu-layer-which-does-not-peak-at-20).

## 5. Label noise, read off the kernel

**Theorem 6 (the amplification).**

Put noise of variance `σ²` on every label. For a fit that is linear in the labels the
expected test error is the error without noise plus `σ²` times one number, the
**amplification**, which the inputs fix (**proved**,
`expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`). The
kernel's patterns give that number directly: it is the sum over the patterns of
`use² / strength`, where the use is how much the new input leans on the pattern's weight
direction (**proved** past the threshold):

```lean
theorem amplification_past_the_threshold_is_the_sum_of_use_squared_over_strength
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (pattern : OrthonormalBasis Patterns ℝ Outputs)
    (strength : Patterns → ℝ)
    (strength_is_positive : ∀ k, 0 < strength k)
    (patterns_do_not_mix : ∀ k,
      predict (adjoint predict (pattern k)) = strength k • pattern k)
    (influence_solves_the_kernel_equation :
      predict (adjoint predict influence) = predict features) :
    let weight_direction := fun k => (Real.sqrt (strength k))⁻¹ • adjoint predict (pattern k)
    let use              := fun k => inner ℝ features (weight_direction k)
    let amplification    := ‖influence‖ ^ 2
    amplification = ∑ k, use k ^ 2 / strength k := by
```

*In words:* the number that multiplies the noise is a sum over the patterns, and each term is divided by
the strength of its pattern.

**Idea of the proof.** The output at the new input is a weighted sum of the labels, with weights
`influence`. Writing `influence` in the patterns gives one term for each, since the patterns are at right
angles.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: three bars, one for each pattern of a three point example, of the squared use over the strength; they add up to the amplification 1.91.](kernel-amplification.png)

It is the same division by the strength as in the travel: a weak pattern that the new input
uses passes its noise on enlarged. For waves over 200 draws of 20 inputs the median
amplification is 0.97 at 9 features, 304 million at 20 and 0.69 at 513 (**measured**). The
whole account is [Noise on the double descent curve](../../connection-to-double-descent/noise-on-double-descent/README.md).

> **Key takeaway.** A weak pattern that the new input uses passes its noise on enlarged.

### Which side of the peak

**Theorem 7 (the crossing level).**

Each model's expected error is a straight line in `σ²`: it starts at its clean error and
rises with its amplification. So the model with the smaller clean error wins at little noise
and the one that amplifies less at much noise (**proved**,
`left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level`, for the case that
the larger model amplifies more). Below the peak the best model is where one more feature
removes as much clean error as the noise it lets in. In a model with Gaussian features that
is half way to the peak for a suitable target; for waves at random inputs it is measured at
about a third, because random inputs leave holes. The account is
[The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md).

```lean
theorem left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level
    {left_clean left_amplification right_clean right_amplification
        noise_variance : ℝ}
    (right_amplifies_more : left_amplification < right_amplification) :
    let left_error     := left_clean + noise_variance * left_amplification
    let right_error    := right_clean + noise_variance * right_amplification
    let crossing_level :=
      (left_clean - right_clean) / (right_amplification - left_amplification)
    left_error < right_error ↔ crossing_level < noise_variance := by
```

*In words:* the model that amplifies less wins exactly when the noise is above one level.

**Idea of the proof.** Both errors are straight lines in the noise variance, and two straight lines of
different slopes cross once.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: two straight lines of expected test error against noise variance, clean error 0.3 with amplification 0.2 and clean error 0.1 with amplification 0.7, crossing at noise variance 0.4.](kernel-crossing.png)

> **Key takeaway.** Which size of model is better depends on how noisy the labels are.

## 6. Four habits of training

### The habits of training, for any model linear in its weights

Take any fixed features, and train only the weights, with the loss
`‖predict weights − labels‖² + decay × ‖weights‖²`. This loss is a parabola in every direction, and four
habits of training can be read off it. All are **proved** in [`LinearHabits.lean`](LinearHabits.lean). The
statements hold for every linear map `predict`, so they hold for the waves of this page, for a lift and for
egg cartons. A fit (`IS_A_DECAYED_FIT`) is a weight vector at which the derivative of the loss is zero, and
the best weights are one (`weights_with_the_least_decayed_loss_are_a_fit`).

**Theorem 8 (the cost of a move).**

A move away from a fit costs the squared change of the outputs on the data plus the decay times the squared
move, with nothing else, because the term linear in the move is zero at a fit. This is what later training
forgets, and it is the curvature of the loss. (**Proved.**)

```lean
theorem the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (fit move : Weights)
    (is_a_fit : IS_A_DECAYED_FIT predict labels decay fit) :
    GET_DECAYED_LOSS predict labels decay (fit + move)
      = GET_DECAYED_LOSS predict labels decay fit
        + GET_MOVE_COST predict decay move := by
```

*In words:* the loss after a move from a fit is the loss at the fit plus the cost of the move.

**Idea of the proof.** The loss is a parabola in the move. Its linear term is zero at a fit, and the squared term is the cost.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: the loss along a line through a fit, with dots for the fit loss plus the move cost lying on the curve.](kernel-move-cost.png)

> **Key takeaway.** Around a fit the cost of a move is exact, not an estimate.

**Theorem 9 (the price of pruning).**

Deleting one weight is such a move, so pruning has an exact price. (**Proved.**)

```lean
theorem deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit
    {WeightIndex : Type*} [Fintype WeightIndex] [DecidableEq WeightIndex]
    (predict : EuclideanSpace ℝ WeightIndex →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (fit : EuclideanSpace ℝ WeightIndex)
    (is_a_fit : IS_A_DECAYED_FIT predict labels decay fit)
    (deleted : WeightIndex) :
    let unit_of_the_weight := EuclideanSpace.single deleted (1 : ℝ)
    let pruned := fit - fit deleted • unit_of_the_weight
    GET_DECAYED_LOSS predict labels decay pruned
      = GET_DECAYED_LOSS predict labels decay fit
        + fit deleted ^ 2
          * GET_MOVE_COST predict decay unit_of_the_weight := by
```

*In words:* deleting a weight raises the loss by its square times the cost of one unit of it.

**Idea of the proof.** Deleting a weight is the move that subtracts it, so Theorem 8 gives the price.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: for each of four weights, the rise of the loss when it is deleted and the price of the theorem, two bars of equal height.](kernel-pruning-price.png)

> **Key takeaway.** A small weight on a cheap unit is the one to delete first.

**Theorem 10 (flatter is farther).**

Less weight decay gives best weights that are at least as long, in a loss that is at least as flat: flatter
is farther. (**Proved.**)

```lean
theorem less_decay_gives_a_longer_fit_in_a_flatter_loss
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (small_decay large_decay : ℝ)
    (less_decay : small_decay < large_decay)
    (small_fit large_fit : Weights)
    (small_is_best : ∀ weights,
      GET_DECAYED_LOSS predict labels small_decay small_fit
        ≤ GET_DECAYED_LOSS predict labels small_decay weights)
    (large_is_best : ∀ weights,
      GET_DECAYED_LOSS predict labels large_decay large_fit
        ≤ GET_DECAYED_LOSS predict labels large_decay weights) :
    ‖large_fit‖ ≤ ‖small_fit‖
      ∧ ∀ direction,
        GET_MOVE_COST predict small_decay direction
          ≤ GET_MOVE_COST predict large_decay direction := by
```

*In words:* with less decay the best weights are at least as long and the loss is at least as flat.

**Idea of the proof.** Compare the two losses at each other's best weights and add the two inequalities. The curvature along a move contains the decay times its squared length.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: the length of the best weights falling and the cost of one fixed move rising as the decay grows.](kernel-less-decay.png)

> **Key takeaway.** Less weight decay gives a longer fit in a flatter loss.

**Theorem 11 (the edge of stability).**

Gradient descent with weight decay above zero converges from every start exactly when the learning rate
times the sharpness is under 2 along every eigendirection. Along an eigendirection the gap is multiplied by
`1 − learning_rate × sharpness` at every step, so a sharpness above `2 / learning_rate` makes that gap grow. (**Proved.**)

```lean
theorem gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two
    (predict : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay learning_rate : ℝ)
    (decay_positive : 0 < decay)
    (rate_positive : 0 < learning_rate)
    (fit : Weights)
    (is_a_fit : IS_A_DECAYED_FIT predict labels decay fit) :
    (∀ start, Tendsto
        (fun step_count =>
          (TAKE_DECAYED_STEP predict labels decay learning_rate)^[step_count]
            start)
        atTop (𝓝 fit))
      ↔ ∀ (eigenvalue : ℝ) (direction : Weights), direction ≠ 0 →
          GET_HALF_CURVATURE predict decay direction
            = eigenvalue • direction →
          learning_rate * (2 * eigenvalue) < 2 := by
```

*In words:* gradient descent with decay reaches the fit from every start exactly when the learning rate times every sharpness is under 2.

**Idea of the proof.** Along an eigendirection the gap to the fit is multiplied by the same number at every step, as in Theorem 3. It dies out exactly when that number is below 1 in size.

![Diagram, drawn from the numbers of its cell in `diagrams_the_kernel.ipynb`, a schematic and not a measurement: the distance to the fit over 40 steps, shrinking at learning rate times sharpness 1.9 and growing at 2.1.](kernel-edge.png)

> **Key takeaway.** Sharpness times learning rate under 2 is the whole test for this model.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model and its
own dial: the model of the chapter [Travel](../travel/README.md), linear in its weights with fixed features, trained by gradient descent on
squared error and made bigger by adding weights. The rows after the first four are questions the theorem does not ask.
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem),
**open**, and **refuted** (measured, and the prediction failed). **n/a** means the question cannot be asked of this model.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | For the fixed Fourier features of this page, at any weights: the model repeats with period `2 × PI`, so for a data point whose label is one of its values, the nearest distance is at least the vertical error over `√(1 + (squeeze × slope limit)²)` and at most the period over the squeeze (`a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` and `a_curve_that_repeats_takes_each_of_its_values_within_one_period`, [`SqueezedColumn.lean`](../../the-squiggly-line-theorem/any-function/SqueezedColumn.lean)). The squeeze multiplies the input. Other features need not repeat. |
| Vanishes | open | For the same reason. The table of this page has the test error and the travel, not the nearest distance. |
| Flat | proved | with fixed Fourier features and a random start (mean zero, no correlation, one variance for the sine and the cosine of a frequency), the average squared miss at the start is the same at every input (`average_squared_miss_of_random_sine_and_cosine_pairs_is_the_same_at_every_input`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). Other features need not be flat. |
| Warp | open | The input is never moved on this page. |
| Learns faster | argued | Each step multiplies the error along a pattern by `1 − learning_rate × strength`. Far past the point where the model can just fit, every pattern is strong, so the error goes in few steps, and with tight features one step is enough ([one direction at a time](#one-direction-at-a-time), [double descent](#double-descent)). The travel is measured: 385 at 21 weights and 0.17 at 513. The steps against the size are counted in the chapter [Travel](../travel/README.md#what-the-experiment-shows). |
| Double descent | measured | The median over 200 data sets with 20 noisy training points: the test error is 0.097 at 5 weights, 80 800 at 21, 0.305 at 65 and 0.31 at 513, and the travel is 0.76, 385, 0.58 and 0.17 ([run it yourself](#run-it-yourself)). The travel along a pattern is proved: no fit at strength zero (`no_fit_along_a_direction_of_zero_strength`), and the size over `√strength` otherwise (`travel_along_a_direction_equals_residual_over_root_of_strength`). That the test error peaks where the travel does is measured, not proved. |
| Robustness | proved | a model linear in features with slope limits moves by at most the sum of weight size times feature slope, per unit of input (`a_model_linear_in_features_with_slope_limits_moves_at_most_the_weighted_slopes`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). A bound on one fit, not a comparison of sizes. |
| Spectral bias | proved | Along a pattern of strength `strength`, one step multiplies the error by `1 − learning_rate × strength` (`one_step_shrinks_one_direction` in [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean), which is the statement of this page read along one pattern). So strong patterns are learned first ([one direction at a time](#one-direction-at-a-time)). Measured for every pattern of the kernel, to `5e-14`. In standard words the patterns are the eigenvectors of the kernel and the strengths are its eigenvalues. |
| Benign overfitting | open | With 65 and 513 weights the model fits all 20 noisy points and its test error is 0.305 and 0.31. That is safe next to 80 800 at the peak, and about three times the 0.097 of the model with 5 weights, which cannot fit the noise. When fitting the noise costs nothing is not settled here ([fitting the noise without paying](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) is the place). |
| Depth separation | n/a | The model is one layer of fixed features, so there is no depth to compare with width. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has no stack of layers to skip or to normalise. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | proved | The model is linear in its weights over fixed features, so with a decay on the weights less decay gives a longer fit and a loss at least as flat (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](#the-habits-of-training-for-any-model-linear-in-its-weights)). No run with weight decay is measured here. |
| Flat minima | proved | The model is linear in its weights, and the curvature of its loss along a move is `‖predict move‖² + decay × ‖move‖²`. Less decay is flatter and farther (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](#the-habits-of-training-for-any-model-linear-in-its-weights)). A rescaling of the weights changes the curvature and no output, so the units of the weights have to be fixed first (`flatter_is_farther`). |
| Pruning | proved | At a fit, deleting one weight raises the training loss by its square times what one unit of it costs (`deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit`, [the habits of a linear model](#the-habits-of-training-for-any-model-linear-in-its-weights)). The cost on new inputs is not part of the statement. |
| Forgetting | proved | At a fit, any move of the weights costs exactly the squared change of the outputs on the data plus the decay times the squared move (`the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost`, [the habits of a linear model](#the-habits-of-training-for-any-model-linear-in-its-weights)). |
| Edge of stability | proved | The threshold only. The factor `1 − learning_rate × strength` is below one in size exactly when the learning rate is below `2 / strength` (`stable_exactly_below_two_over_strength` in [`EdgeOfStability.lean`](../../fundamentals-classification/cross-entropy/EdgeOfStability.lean)), so above it the error grows ([one direction at a time](#one-direction-at-a-time)). Measured on the strongest pattern: at `learning_rate × strength` of 1.9 the error falls to 0.016 in 39 steps, and at 2.1 it grows from 1 to 41. The kernel is fixed here, so the page says nothing about why the sharpness of a real network rises to that edge. |
| Same kernel | proved | Two models with the same kernel go through the same errors at every step (`same_kernel_gives_same_training_path`), and their nearest fits are equally far away (`same_kernel_gives_same_travel`), both in [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean) ([same kernel, same learner](#same-kernel-same-learner)). Measured: 23 weights against 17 with one kernel, largest gap `2e-15` over 200 steps. |

## Run it yourself

[`the_kernel.ipynb`](../../connection-to-double-descent/double-descent/the_kernel.ipynb) uses a model that is linear in its
weights: fixed Fourier features, with the kernel `features @ features.T`. Each experiment checks one claim.

- **One step.** Against PyTorch's own gradient step, the error after one step
  equals the old error minus the learning rate times the kernel times the old
  error, to within `2e-15`, for random weights.
- **Same kernel.** A second model with 23 weights instead of 17, different
  weights, and the same kernel goes through the same errors as the first for
  200 steps (largest gap `2e-15`). A model with a different kernel and the same
  starting error does not (gap 0.76).
- **One factor per step.** Along every pattern of the kernel the error is
  multiplied by `1 − learning_rate × strength` (gap `5e-14`). On the strongest
  pattern, at `learning_rate × strength` of 1.9 the error falls to 0.016 in 39
  steps, and at 2.1 it grows to 41 from a start of 1.
- **Travel.** For each of 12 patterns the travel is the size divided by the
  root of the strength (gap `2e-10`), and for a mix the travel squared is the
  sum of those terms.
- **Double descent.** 20 noisy training points, 2000 held-out test points, and
  the number of weights swept from 3 to 513 (1 to 256 Fourier terms), median
  over 200 data sets. Both the test error and the travel peak at 21 weights,
  one more than the 20 training points, where the model has just enough terms
  to fit. The measured test error is 0.097 at 5 weights, 80 800 at 21, 0.305 at
  65 and 0.31 at 513. The travel is 0.76, 385, 0.58 and 0.17. These are the
  numbers of the table in the section [Double descent](#double-descent). The test-error
  peak is measured here, not proved.

![The error along a pattern is multiplied by one factor each step.](../../connection-to-double-descent/double-descent/factor-per-step.png)

![Two models with the same kernel have the same errors.](../../connection-to-double-descent/double-descent/same-kernel-same-errors.png)

![Test error and travel against the number of weights, both peaking at 21.](../../connection-to-double-descent/double-descent/double-descent.png)

These are measurements of one model, not proofs. The Lean theorems cover
every linear model.

The diagrams of the numbered statements are drawn, and each statement asserted on their numbers, by
[`diagrams_the_kernel.ipynb`](diagrams_the_kernel.ipynb). Run the experiments with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent/the_kernel.ipynb
```

## What is not shown

- **That the test error peaks there.** The travel peak is proved. That
  the test error peaks in the same place is measured. What stands in the way: the test error depends on
  how much a new input leans on each weak pattern (the use in Theorem 6), and the strengths do not fix
  those uses. A proof needs a law for the features of the training and new inputs, and a mean of one over
  the strength under it. The repository takes the Gaussian formula as a definition and has no such result
  for waves (**argued**).
- **A kernel that moves.** Everything here is for fixed features. In a
  real network the features change as it trains, and the kernel changes
  with them. This is the main limit of the whole repository, and
  the chapter [What is not here](../../what-is-not-here/what-is-not-here/README.md) says more. What stands
  in the way: Theorem 1 uses that the model is linear in its weights. With moving features each step has its
  own kernel, and a proof needs a bound on how far the kernel moves, which for wide networks rests on
  random initialisation and a width that grows. Neither is stated in the repository.
- **Vanishes** (open in the table above). The model here is made bigger by adding weights, not by squeezing
  its input. What stands in the way: the theorem needs every label taken within a shrinking distance of
  every input, and nothing forces a trained fit to do that. The fit with 513 weights travels 0.17 and can
  stay close to flat between the data.
- **Warp** (open). What stands in the way: a warp reaches the target only if the fitted curve takes every
  value of the target near every input, the covering condition, and no theorem gives it for a fit found by
  gradient descent.
- **Benign overfitting** (open). What stands in the way: the added error is the noise variance times the
  amplification, and showing that it goes to zero needs how the strengths of the kernel fall off for random
  inputs. No such statement is proved for these waves.

## Check yourself

1. The learning rate is 0.5. Along a pattern of strength 1, what happens
   to the error each step? Along a pattern of strength 5?
2. A part of the labels has size 3 (in units of the output) along a pattern
   of strength 0.0001. What is the travel for that part?
3. Two models have different weights and different numbers of weights
   but the same kernel. Will their training curves differ?

**Answers.** (1) It halves. At strength 5 the factor, a number with no unit, is −1.5, so the error
grows by half each step and flips sign. (2) `3 / √0.0001`, which is 300, a distance in the space of
weights. (3) No.

## Key takeaways

1. Training a model that is linear in its weights can be followed without looking at the weights: the
   kernel and the error are enough.
2. The strength of a pattern sets both how fast it is learned and how far the weights travel for it.
3. A model that can only just fit its data has a very weak pattern, so it travels far and passes noise on.
4. All of this is for fixed features.

- **Theorem 1.** The next error is the error less learning rate times kernel times error.
- **Theorem 2.** Equal kernels give equal errors and equal travel.
- **Theorem 3.** Each pattern's error is multiplied by one factor per step.
- **Theorem 4.** Travel is the size over the root of the strength.
- **Theorem 5.** A short travel bounds the change of the output everywhere.
- **Theorem 6.** The noise is amplified by a sum of squared use over strength.
- **Theorem 7.** Two models swap places at one noise level.
- **Theorem 8.** A move from a fit costs exactly its move cost.
- **Theorem 9.** Pruning a weight has an exact price.
- **Theorem 10.** Less decay: longer weights, flatter loss.
- **Theorem 11.** Descent converges exactly under learning rate times sharpness 2.
- **The shape of the dip.** The weakest strength falls until the features are as many as the points, then rises.

**Where it comes from** (recollected): ridge regression [@hoerl1970ridge], the neural tangent kernel [@jacot2018ntk] and double descent [@belkin2019reconciling].

## Our contributions

No new result is claimed here: this page restates gradient descent on a linear model in terms of its kernel.

- **New proof in Lean.** One gradient step changes the residual by the learning rate times the kernel times the residual. The proof checked by Lean (`gradient_step_changes_residual_by_the_kernel`) was written for this book. **proved**.
- **New proof in Lean.** For any model linear in its weights: a move away from a fit costs exactly its
  move cost, and gradient descent with weight decay converges from every start exactly when the learning
  rate times the sharpness is under 2 along every eigendirection. The proofs checked by Lean
  (`the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost`,
  `gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two`) were
  written for this book. **proved**.
- **Known.** Ridge regression, its shrinking with the decay and the stability limit of gradient descent on
  a quadratic (Hoerl and Kennard 1970).
- **Known.** Kernel gradient descent: each eigendirection of the kernel has its own rate, as in the neural tangent kernel account (Jacot and others 2018).
- **Known.** Double descent of the minimum norm fit, with its peak where the model can only just fit the data (Belkin and others 2019).

## Bibliography

- [@hoerl1970ridge]
- [@jacot2018ntk]
- [@belkin2019reconciling]

Previous: [Travel](../travel/README.md) · Next: [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md)
