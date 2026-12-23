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

## The idea

The chapter [Travel](../travel/README.md) measured how far the weights have to go. This chapter watches
them go, one step of gradient descent at a time. The surprise is that
you never need to look at the weights.

For each pair of data points, ask how much their feature vectors
overlap. Put those numbers in a table. That table is the **kernel**. It
says which data points the model treats as alike.

> One gradient step changes the error by: learning rate, times the
> kernel, times the error. The weights do not appear.

## The statement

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

`adjoint predict` is the matrix of `predict` turned on its side: the
transpose. So `predict (adjoint predict ...)` is the matrix times its
transpose. That is the kernel.

## Why it is true

A gradient step adds `learning_rate × transpose × error` to the weights.
That is what the gradient of squared error is, and it is the definition
of `TAKE_GRADIENT_STEP`. The model is linear, so its outputs change by
the matrix times that. The new error is the old error minus that
change. It is three lines of algebra.

## Same kernel, same learner

Two models with the same kernel go through the same errors at every
step (`same_kernel_gives_same_training_path`), and their nearest fits are
equally far away (`same_kernel_gives_same_travel`). Their weights can be
entirely different things. A Fourier series and a ReLU network with a
trained last layer are the same learner whenever their kernels agree.

## One direction at a time

Some patterns of error are simply scaled by the kernel. Call the scale
the **strength** of the model along that pattern. For an error along a
pattern of strength `strength`, the statement above reads

```
error_after = (1 − learning_rate × strength) × error_before
```

So each step multiplies that part of the error by one fixed factor.

**Try numbers.** With learning rate 0.1 and strength 5 the factor is
0.5: the error halves every step. With strength 0.05 the factor is
0.995, and halving takes about 140 steps. Strong directions are learned
first. Weak ones wait.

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

## Double descent

The travel can be read off the kernel too. Along a pattern of strength
`strength`:

- if the strength is zero, no weights fit that part of the labels
  (`no_fit_along_a_direction_of_zero_strength`);
- if it is positive, the travel is exactly the size of that part divided
  by `√strength` (`travel_along_a_direction_equals_residual_over_root_of_strength`).

Now grow a model past the point where it can just fit its data. Below
that point some strengths are zero: the model cannot fit the noise, and
does not try. Just past it, the last direction to appear is very weak,
so the travel is enormous. Far past it, every direction is strong and
the travel is short.

A fit that is near the start cannot behave wildly: its output anywhere
differs from the starting model's by at most the size of the features
there times the travel (`fit_near_the_start_is_tame_everywhere`). A fit that is far away
has no such leash.

| parameters | test error | travel to the fit |
|---|---|---|
| 5 | 0.097 | 0.76 |
| 21 | 80 800 | 385 |
| 65 | 0.305 | 0.58 |
| 513 | 0.31 | 0.17 |

The table is **measured** by the notebook of this page (medians over 200 data sets,
[run it yourself](#run-it-yourself)). The graph below is from the notebook of the page
[Double descent](../../connection-to-double-descent/double-descent/README.md), which draws its
own data sets, so its values differ a little.

![Test error and travel against the number of parameters. Both peak where the model has as many parameters as training points.](../../connection-to-double-descent/double-descent/double_descent.png)

Unable to fit the noise is safe. Barely able is the worst case. Easily
able is safe again. That is double descent. What the noise adds, which
side of the peak is better and what the peak says about wrong labels are
in the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md).

## Label noise, read off the kernel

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

It is the same division by the strength as in the travel: a weak pattern that the new input
uses passes its noise on enlarged. For waves over 200 draws of 20 inputs the median
amplification is 0.97 at 9 features, 304 million at 20 and 0.69 at 513 (**measured**). The
whole account is [Noise on the double descent curve](../../connection-to-double-descent/noise-on-double-descent/README.md).

## Which side of the peak

Each model's expected error is a straight line in `σ²`: it starts at its clean error and
rises with its amplification. So the model with the smaller clean error wins at little noise
and the one that amplifies less at much noise (**proved**,
`left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level`, for the case that
the larger model amplifies more). Below the peak the best model is where one more feature
removes as much clean error as the noise it lets in. In a model with Gaussian features that
is half way to the peak for a suitable target; for waves at random inputs it is measured at
about a third, because random inputs leave holes. The account is
[The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md).

## The habits of training, for any model linear in its weights

Take any fixed features, and train only the weights, with the loss
`‖predict weights − labels‖² + decay × ‖weights‖²`. This loss is a parabola in every direction, and four
habits of training can be read off it. All are **proved** in [`LinearHabits.lean`](LinearHabits.lean). The
statements hold for every linear map `predict`, so they hold for the waves of this page, for a lift and for
egg cartons. A fit (`IS_A_DECAYED_FIT`) is a weight vector at which the derivative of the loss is zero, and
the best weights are one (`weights_with_the_least_decayed_loss_are_a_fit`).

A move away from a fit costs the squared change of the outputs on the data plus the decay times the squared
move, with nothing else, because the term linear in the move is zero at a fit. This is what later training
forgets, and it is the curvature of the loss.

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

Deleting one weight is such a move, so pruning has an exact price.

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

Less weight decay gives best weights that are at least as long, in a loss that is at least as flat: flatter
is farther.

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

Gradient descent with weight decay above zero converges from every start exactly when the learning rate
times the sharpness is under 2 along every eigendirection. Along an eigendirection the gap is multiplied by
`1 − learning_rate × sharpness` at every step, so a sharpness above `2 / learning_rate` makes that gap grow.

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

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent/the_kernel.ipynb
```

## What is not shown

- **That the test error peaks there.** The travel peak is proved. That
  the test error peaks in the same place is measured.
- **A kernel that moves.** Everything here is for fixed features. In a
  real network the features change as it trains, and the kernel changes
  with them. This is the main limit of the whole repository, and
  the chapter [What is not here](../../what-is-not-here/what-is-not-here/README.md) says more.

## Check yourself

1. The learning rate is 0.5. Along a pattern of strength 1, what happens
   to the error each step? Along a pattern of strength 5?
2. A part of the labels has size 3 along a pattern of strength 0.0001.
   What is the travel for that part?
3. Two models have different weights and different numbers of weights
   but the same kernel. Will their training curves differ?

**Answers.** (1) It halves. At strength 5 the factor is −1.5, so it
grows by half each step and flips sign. (2) `3 / √0.0001`, which is 300.
(3) No.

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

Previous: [Travel](../travel/README.md) · Next: [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md)
