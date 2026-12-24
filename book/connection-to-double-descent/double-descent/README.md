# Double descent

**Proofs:** [`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean), [`DoubleDescent.lean`](DoubleDescent.lean), [`DoubleDescentNoise.lean`](DoubleDescentNoise.lean), [`DoubleDescentSides.lean`](DoubleDescentSides.lean), [`LabelNoiseScores.lean`](LabelNoiseScores.lean).
**Experiments:** [`double_descent.ipynb`](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb), [`noise_on_double_descent.ipynb`](noise_on_double_descent.ipynb), [`double_descent_sides.ipynb`](double_descent_sides.ipynb), [`double_descent_sides_egg_carton.ipynb`](double_descent_sides_egg_carton.ipynb), [`denoising_double_descent.ipynb`](denoising_double_descent.ipynb).
**In the repository:** every proof in full is in five pages: [the travel peak](../double-descent-as-the-travel-peak/README.md), [noise on the curve](../noise-on-double-descent/README.md), [the two sides of the peak](../double-descent-sides/README.md), [the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) and [finding wrong labels](../denoising-with-double-descent/README.md).

> **Why it matters.** A bigger model can get worse and then better again, against the old advice. This
> page shows what that curve looks like in this book's terms and where its pieces are proved.
>
> **Where it fits.** The Learning claim, looked at on test data. It is the doorway to the pages that
> follow, starting with [Double descent, as the travel
> peak](../double-descent-as-the-travel-peak/README.md).

> Grow a model past the size at which it can just fit its training data. The test error
> falls, rises to a peak at that size, and falls again. The peak is where the hardest
> pattern in the labels becomes possible to fit but very expensive, and label noise comes
> through multiplied by one over its strength. Which side of the peak is better is a
> comparison of two straight lines in the noise variance.

**How to read this page.** Section 1 shows the curve. Section 2 fixes the notation, with
the standard names beside the book's words, and the model as PyTorch pseudocode. Section 3
is an example you can do by hand. Sections 4 to 6 are the three theorems, the one that
rests on the most other results first: why there is a peak, what the noise adds, and which
side wins. Section 7 is what the peak says about wrong labels. Section 8 is what to do with
it. Read a theorem's plain words first and its Lean statement only if you want the exact
hypotheses.

**Prerequisites.** **You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md) (travel), [The kernel](../../why-networks-obey-it/the-kernel/README.md) (the kernel),
[Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md),
[Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) and
[Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md). Section 6 also uses
the chapter [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) (the egg carton).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from a notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known.

## The main claim

> Grow a model past the size at which it can just fit its training data. The test error falls,
> rises to a peak at that size, and falls again. The peak is where the hardest pattern in the
> labels becomes possible to fit but very expensive, and label noise comes through multiplied by
> one over its strength.

**The picture** is in [1. The curve](#1-the-curve), and **the Lean statement** is in [4. Why there is a peak](#4-why-there-is-a-peak).

In Lean, the reason for the peak: the weakest strength falls up to the threshold and rises after it. The statement is about that strength, not about the test error.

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

The pages after this one are details, and optional:

- [Double descent, as the travel peak](../double-descent-as-the-travel-peak/README.md)
- [Noise on the double descent curve: three readings](../noise-on-double-descent/README.md)
- [The two sides of the double descent peak](../double-descent-sides/README.md)
- [Denoising a dataset with double descent](../denoising-with-double-descent/README.md)
- [Two labels, one input](../contradicting-labels/README.md)
- [Amplification and distillation](../amplification/README.md)

## 1. The curve

Fit a model to 20 noisy points from a smooth curve, and score it on fresh points. Do this
for models of growing size. The model is a sum of waves, `1, cos πx, sin πx, cos 2πx, …`,
and its parameters say how much of each wave to use.

| parameters | test error | travel to the fit |
|---|---|---|
| 5 | 0.094 | 0.75 |
| 21 | 83 800 | 409 |
| 65 | 0.31 | 0.56 |
| 513 | 0.31 | 0.17 |

(**measured**, medians of 300 data sets.)

![Test error and travel against the number of parameters. Both peak where the model has as many parameters as training points.](double_descent.png)

The error falls, rises to a peak where the model has as many parameters as points, and
falls again. That is **double descent** (**recollected**: Belkin and others, 2019; Nakkiran
and others, 2020 [@belkin2019reconciling; @nakkiran2020double]). The **travel**, how far the weights move from the start to the fit,
peaks in the same place.

![A diagram drawn by the notebook noise_on_double_descent.ipynb from its numbers. Three panels for 9, 20 and 513 parameters on one data set: the true curve, the fit to clean labels and the fit to noisy labels. At 9 the two fits are close. At 20 the noisy fit swings far off the page between the points. At 513 it passes through every noisy label and stays near the true curve between them.](noise-split-diagram.png)

Unable to fit the noise is safe. Barely able is the worst case. Easily able is safe again.

## 2. Setting and notation

| The book's word | Standard name | What it is |
|---|---|---|
| features | design matrix `Φ`, `n` rows, `p` columns | the value of each wave at each training input |
| kernel | Gram matrix `K = Φ Φᵀ` | how alike two training inputs look to the model |
| pattern, strength | eigenvector, eigenvalue of `K` | a way of moving the outputs at the training inputs, and how easily the weights move them that way |
| travel | norm of the weights of the fit | the distance from the start (zero) to the fit |
| smallest-weights fit | minimum-norm interpolant | among the weights that fit every label, the ones nearest to zero |
| amplification | variance factor, `‖influence‖²` | how much of the label noise reaches the prediction at a new input |
| the wall, the threshold | interpolation threshold, `p = n` | the size at which the model can just fit every label |

The model is linear in its weights, so the fit is one line:

```python
def fit(features, labels):                 # features: [n, p], labels: [n]
    return torch.linalg.pinv(features) @ labels
    # p <= n: least squares.  p > n: the smallest weights that fit every label,
    # which is where gradient descent from zero ends up (the chapter The shortest trip).

def predict(new_features, weights):        # new_features: [m, p]
    return new_features @ weights
```

Everything below is for such a fit. A network trained by gradient descent is covered only
as far as it behaves like one (the chapter [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md)).

## 3. An example you can do by hand

Section 5 proves that the expected error at a new input is the error of the fit to clean
labels plus the noise variance times the amplification. Take noise of size 0.2, so a
variance of 0.04, and the numbers measured on one set of 20 inputs (**measured**):

| model | clean error | amplification | expected error at noise 0.2 |
|---|---|---|---|
| left, 9 features | 0.045 | 1.98 | `0.045 + 0.04 × 1.98` = 0.124 |
| at the wall, 20 features | any | 102 000 000 | at least `0.04 × 102 000 000` = 4 080 000 |
| right, 513 waves scaled by `1/k` | 0.012 | 0.68 | `0.012 + 0.04 × 0.68` = 0.039 |
| right, 513 waves at height 1 | 0.305 | 0.034 | `0.305 + 0.04 × 0.034` = 0.306 |

Three things can be read off. The peak is the amplification, not the noise: the same 0.04
is harmless on either side. The right-hand model scaled by `1/k` beats the 9-feature model
at this noise, and the right-hand model at height 1 loses to it. And the two right-hand
models differ in their clean error, not in how they treat noise: both amplify it less than
the left model does.

## 4. Why there is a peak

### Theorem 1 (the weakest strength dips at the wall)

> Take any features, added one at a time, and any training inputs. The strength of the
> hardest pattern to fit falls while features are added up to the number of training
> points, and rises after. It is smallest where the model has exactly as many parameters as
> points (**proved**).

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

*Read aloud:* below the wall each new feature can only make the hardest combination of
weights harder, above the wall each new feature can only make the hardest pattern of
outputs easier, and at the wall the two are the same number.

`GET_WEAKEST_STRENGTH_AT columns count` is the smallest eigenvalue of the model with the
first `count` features: of `Φᵀ Φ` below the wall, of the kernel `Φ Φᵀ` above it.

**Idea of the proof.** Below the wall the weakest strength is a smallest value over weight
vectors, and one more feature adds weight vectors to choose from, so the smallest can only
fall. Above the wall it is a smallest value over output patterns of a sum of squares, one
square per feature, and one more feature adds a square, so it can only rise. At the wall
the matrix is square and the two views agree.

![The weakest strength against the number of features, on a log scale, for 20 training points: it falls to a sharp dip at 20 features and rises again.](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent_weakest_strength.png)

**From strength to travel to error.** The theorem needs no labels. The labels enter through
three results of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) and its page:

- A part of the labels along a pattern costs its size divided by the square root of the
  strength (`travel_along_a_direction_equals_residual_over_root_of_strength`). A weak
  pattern is expensive.
- A pattern of strength zero is not fitted at all, and not paid for
  (`no_fit_along_a_direction_of_zero_strength`). That is the safe left side.
- The fit's output anywhere differs from the starting model's by at most the size of the
  features there times the travel (`fit_near_the_start_is_tame_everywhere`). A short trip
  cannot go wild between the points.

Past the wall, adding features never moves the fit further away
(`more_weights_never_move_the_fit_away`): the second descent of the travel is **proved**.
That the test error peaks with the travel is **measured**, and Section 5 says exactly what
part of it is proved.

**A common misunderstanding.** "The peak is where the model starts to memorise." The model
fits every label from the wall onwards, at 21 parameters and at 513 alike. What is special
at the wall is not that the labels are fitted but that there is only one way to fit them,
and it is expensive. With more parameters there are many ways, and the cheapest one is
gentle (**proved** for the travel, by the result above).

## 5. What the noise adds

### Theorem 2 (clean error plus noise times amplification)

> The expected squared error at a new input is the squared error of the fit to the clean
> labels, plus the noise variance times the amplification. The amplification depends on
> the inputs only, not on the labels (**proved**).

```lean
theorem expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification
    (influence : Outputs)
    (clean_labels : Outputs)
    (truth : ℝ)
    {noise : Outcomes → Outputs}
    {noise_variance : ℝ}
    (recorded_noise_has_mean :
      Integrable (fun outcome => inner ℝ influence
          (noise outcome)) noise_distribution)
    (recorded_noise_sq_has_mean :
      Integrable (fun outcome => inner ℝ influence
          (noise outcome) ^ 2) noise_distribution)
    (recorded_noise_mean_zero :
      ∫ outcome, inner ℝ influence (noise outcome) ∂noise_distribution = 0)
    (recorded_noise_mean_square :
      ∫ outcome, inner ℝ influence (noise outcome) ^ 2 ∂noise_distribution
        = noise_variance * ‖influence‖ ^ 2) :
    let clean_prediction := inner ℝ influence clean_labels
    let clean_error      := (clean_prediction - truth) ^ 2
    let amplification    := ‖influence‖ ^ 2                        -- it depends on the inputs only
    let expected_error   :=
      ∫ outcome, (inner ℝ influence (clean_labels + noise outcome) - truth) ^ 2
        ∂noise_distribution
    expected_error = clean_error + noise_variance * amplification := by
```

*Read aloud:* the prediction is a weighted sum of the labels; the weights are the
`influence`; noise in the labels reaches the prediction through the same weights, and its
average square is the noise variance times the sum of the squared weights.

**Idea of the proof.** The fit is linear in the labels, so the prediction from noisy
labels is the prediction from clean labels plus the same weighted sum of the noise. The
cross term averages to zero. This is the bias and variance split of the chapter [Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) with the
variance written out.

The peak of the curve is a peak of the amplification: a new input uses a pattern that the
training points barely feel, and the amplification is at least the use squared over the
strength (`amplification_is_at_least_use_squared_over_strength`). Three readings of the
curve follow.

- **The height of the peak tells the noise**, as a formula: the noise variance is the gap
  to the noise-free curve divided by the amplification
  (`noise_variance_is_the_gap_over_the_amplification`, **proved**). From one data set it
  gives the noise variance only within a factor of about 30 (**measured**).
- **The gap to the noise-free curve** is the noise variance times the amplification at
  every model size. That is the theorem itself.
- **The second descent does not remove the noise.** The far-right model still passes
  through every noisy label. The noise is only no longer amplified: 0.68 at 513 features
  against 102 million at the wall (**measured**).

![Two panels, waves scaled by 1/k and waves at height 1: the test error against the number of features with and without label noise, and the gap between them, which is the noise variance times the amplification.](noise-three-readings.png)

## 6. Which side of the peak is better

### Theorem 3 (the crossing level)

> Two models, each with a clean error and an amplification. If the left one amplifies
> less and the right one is cleaner, the left model is better exactly when the noise
> variance is above the crossing level, the difference of the clean errors over the
> difference of the amplifications (**proved**).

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

*Read aloud:* each model's expected error is a straight line in the noise variance, and
two straight lines cross once.

In Section 3, the right model scaled by `1/k` against the 5-feature model (clean error
0.105, amplification 0.34) crosses at `(0.105 − 0.012) / (0.68 − 0.34)` = 0.27, a noise
size of 0.52. The target's own size is 0.8. So the left model wins only when the noise is
more than half the size of the signal.

**Both orders occur** (**measured**, 300 draws of the inputs, noise 0.2). For waves at
height 1 the left side wins in every draw. For waves scaled by `1/k` the right side wins in
55% of the draws. What decides it is the right model's clean error: waves at height 1 fit a
needle at each point and predict zero elsewhere, and waves scaled by `1/k` find the curve.

**Where the best model on the left is.** One more feature helps exactly when the signal it
explains is above the noise per point left
(`next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left`,
**proved** in the Gaussian-features model, whose risk formula `GET_GAUSSIAN_FEATURES_RISK`
is **recollected** and taken as a definition). In that model:

- If the unexplained part of the target falls like `1 / p^b` in the number of features,
  the best model has about `b / (b + 1)` of the points as features
  (`slowly_falling_tail_stops_the_best_model_early` and
  `quickly_falling_tail_keeps_the_next_feature_worth_adding`, **proved**, each direction
  under its own hypothesis). For `b = 1` that is half way
  (`with_energy_falling_as_one_over_the_square_the_best_model_is_half_way`).
- Label noise never moves the best model to the right
  (`label_noise_never_moves_the_best_model_to_the_right`).
- For the waves themselves the best left model is at about a third of the points, not half
  (**measured**: 0.35, 0.33 and 0.31 of `n` for 20, 40 and 80 points). Why is **open**.

**Two inputs: the egg carton.** With two inputs, `p` features reach only a frequency of
about `√p`, so the unexplained part falls more slowly.

![A diagram drawn by the notebook double_descent_sides_egg_carton.ipynb from the ordering of its features. One input: 25 features reach frequency 12. Two inputs: 25 features fill only the frequency pairs inside a quarter circle of radius about 2.](sides-egg-carton-reach-diagram.png)

The measured slope of the tail is −0.50 with two inputs and −0.92 with one, which puts the
best left model at about a third of the points against about a half. The left side then has
less to offer: with 40 points and noise 0.2 the right side wins in 86.5% of the draws with
two inputs and in 26.5% with one (**measured**, 200 draws, features scaled by `1/k`; a
second script with its own seed gave 89% and 26% over 100 draws). With features at height 1 the earlier run on the egg carton found the best model
below the peak, as for one input.

![Bars: the right side of the peak wins in 26.5% of draws with one input and 86.5% with two; beside them the median test errors of the best left model and the right model.](sides-egg-carton-which-side.png)

**The right side in the same model** (**proved** from a second recollected formula, Belkin,
Hsu and Xu, 2020 [@belkin2020twomodels]; it held in a simulation of 4000 draws, see
[the two sides of the peak](../double-descent-sides/README.md), Section 8). A target that
fits in half the points is best learned on the left whenever the signal is above the noise
(`target_that_fits_in_half_the_points_is_best_learned_on_the_left_when_signal_is_above_noise`).
A target spread evenly over many weak features is the opposite case: no model on the left
beats predicting zero (`with_equally_weak_features_no_model_on_the_left_beats_predicting_zero`),
and using all the features does exactly when the signal per feature is above the noise per
spare feature.

## 7. What the peak says about wrong labels

The model at the wall is the one that suffers most from a wrong label, and it is the one
that cannot point at it: a model that fits every label has no miss to score
(`model_that_fits_every_label_has_no_miss_to_score`, **proved**). The models on either
side can. The left one misses the wrong label, and the right one has to bend to reach it.

There is a limit that no score gets round. A wrong label on a smooth curve and a correct
label on a curve with a sharp bump give the same training labels, so no score of the
training labels alone tells them apart
(`no_score_of_the_labels_alone_tells_a_wrong_label_from_a_sharp_curve`, **proved**).
Something from outside has to decide: a second label of the same input, a held-out label
near it, or an assumed slope limit. The page on
[finding wrong labels](../denoising-with-double-descent/README.md) has the three rules
and what was measured.

## 8. What to do with it

- **Do not stop at the wall.** A model with about as many parameters as training points is
  the worst choice, and a little more data can put a model there that was safe before.
- **Refuse the weak pattern.** Weight decay and early stopping both do, and early stopping
  does it at least as firmly (`early_stopping_leaves_at_most_what_weight_decay_leaves`,
  the chapter [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)). Either flattens the peak.
- **On the left, use fewer features than half the points**, and fewer still when the labels
  are noisy or the inputs have more than one dimension.
- **On the right, scale the features so that the gentle ones are cheap.** That is what made
  the `1/k` waves find the curve where the waves at height 1 fitted needles.
- **Judge a side by its clean error and its amplification**, the two numbers of Theorem 3,
  not by the number of parameters.

## How this meets the squiggly line

A model that goes wild between its training points is a squiggly line bought with travel.
The chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) showed that nearness is paid for with slope, and the chapter [Travel](../../why-networks-obey-it/travel/README.md) that slope is paid for
with travel. The wall is where the travel is largest, because the kernel of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) has
its weakest pattern there. Far past the wall the fit is squiggly only where the labels force
it to be, at the noisy points themselves, and gentle in between: the benign overfitting of
the chapter [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md).

## What is not shown

- Every theorem is for a fit that is linear in the labels. A trained network is covered
  only where it behaves like one.
- Theorem 1 is about the weakest strength, and the travel bound that follows. That the
  test error peaks at the wall is **measured**, and **proved** only through Theorem 2, for
  the part that the noise adds.
- The two risk formulas of the Gaussian-features model are **recollected** and taken as
  definitions. Both held in simulation; neither is proved in the repository.
- Waves at random inputs are not Gaussian features: the best left model is at a third, not
  half, and why is **open**.
- The egg carton numbers of Section 6 are for one target, one noise level and 40 points.
- Deep double descent against training time, and against the amount of data, are not
  treated.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each for the sum of waves fitted by least squares, with the number of parameters as the dial,
and about the other columns of the [table of variants](../../the-squiggly-line-theorem/the-sine/README.md#variants). The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | For a sum of the waves of this page at any fitted weights: it repeats with period 2 and is no steeper than its weights times its frequencies, so for a data point whose label is one of its values, the nearest distance is at least the vertical error over `√(1 + (squeeze × slope limit)²)` and at most the period over the squeeze (`a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` and `a_curve_that_repeats_takes_each_of_its_values_within_one_period`, [`SqueezedColumn.lean`](../../the-squiggly-line-theorem/any-function/SqueezedColumn.lean)). The squeeze multiplies the input. A label that the fit does not take has only the lower bound. |
| Vanishes | open | from the wall on, the distance to every training label is zero, because the fit passes through it ([Section 4](#4-why-there-is-a-peak)). The distance to a label the model was not fitted to is not measured. |
| Flat | proved | for a random start of the weights of this family (mean zero, no correlation, one variance for the sine and the cosine of a frequency), the average squared miss is the same at every input (`average_squared_miss_of_random_sine_and_cosine_pairs_is_the_same_at_every_input`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). The page fits and does not draw such a start. |
| Warp | open | not studied here. |
| Learns faster | open | the fit is one line of linear algebra, so no steps are counted ([Section 2](#2-setting-and-notation)). The page measures the travel to the fit, which falls past the wall: 0.56 at 65 parameters and 0.17 at 513. |
| Double descent | measured | the test error is 0.094 at 5 parameters, 83 800 at 21 and 0.31 at 65, for 20 training points (medians of 300 data sets, [Section 1](#1-the-curve)). **Proved**: the weakest strength dips at the wall (`weakest_strength_falls_until_the_threshold_and_rises_after`), the travel never grows past it (`more_weights_never_move_the_fit_away`), and the noise adds its variance times the amplification (`expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`). That the test error itself peaks at the wall is measured ([What is not shown](#what-is-not-shown)). |
| Robustness | proved | a slope limit for any fit: a model linear in features moves by at most the sum of weight size times feature slope, per unit of input (`a_model_linear_in_features_with_slope_limits_moves_at_most_the_weighted_slopes`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). At the wall the weights are large and so is the limit (the diagram of [Section 1](#1-the-curve)). No distance to a changed label is measured. |
| Spectral bias | argued | gradient descent on a model like this one fits the strong patterns first and the weak ones last. That is **proved** on the page [the travel peak](../double-descent-as-the-travel-peak/README.md) (`strong_directions_first`), and [Section 8](#8-what-to-do-with-it) uses it: early stopping refuses the weak pattern. That the strong patterns are the low frequencies is not shown. |
| Benign overfitting | measured | the model with 513 waves scaled by `1/k` passes through every noisy label and amplifies the noise by 0.68, against 1.98 for 9 features and 102 million at the wall. Its expected error at noise 0.2 is 0.039 against 0.124 ([Section 3](#3-an-example-you-can-do-by-hand)). With waves at height 1 the noise is amplified even less, 0.034, but the clean error is 0.305: harmless to the noise, and still a poor fit. |
| Depth separation | n/a | the model is one layer of fixed waves. There is no depth to set against width. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | no layers, so no skips and no normalisation. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | proved | The model is linear in its weights over fixed features, so with a decay on the weights less decay gives a longer fit and a loss at least as flat (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). No run with weight decay is measured here. |
| Flat minima | proved | The model is linear in its weights, and the curvature of its loss along a move is `‖predict move‖² + decay × ‖move‖²`. Less decay is flatter and farther (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). A rescaling of the weights changes the curvature and no output, so the units of the weights have to be fixed first (`flatter_is_farther`). |
| Pruning | proved | At a fit, deleting one weight raises the training loss by its square times what one unit of it costs (`deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). The cost on new inputs is not part of the statement. |
| Forgetting | proved | there is one task on this page. For its features the answer is known: with a sine and a cosine of every frequency, every input has the same total feature size, so later training can move the output at every point equally far (`sine_and_cosine_pairs_make_every_point_equally_steadfast`, [stubborn and steadfast](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md)). |
| Edge of stability | proved | With weight decay above zero, gradient descent converges to the fit from every start exactly when the learning rate times the sharpness is under 2 along every eigendirection (`gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). Without decay, the same threshold holds pattern by pattern (`stable_exactly_below_two_over_strength`). The fits of this page are computed without steps. |
| Same kernel | proved | The model is linear in its weights, and `same_kernel_gives_same_training_path` holds for every such model: two of them with the same kernel and the same start error have the same errors at every step. Which other features give this kernel is not worked out on this page. |

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent/noise_on_double_descent.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent/double_descent_sides.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent/double_descent_sides_egg_carton.ipynb
```

Each notebook states its predictions before its runs and prints a table of what held. The
sweep of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)'s notebook, [`the_kernel.ipynb`](the_kernel.ipynb),
gives the table of Section 1 to within the spread of different data sets.

## Check yourself

1. A model has clean error 0.02 and amplification 3. Another has clean error 0.10 and
   amplification 0.5. At what noise variance do they cross, and which is better above it?
2. A model has exactly as many parameters as training points and fits every label. Can its
   misses point at a wrong label?
3. The unexplained part of a target falls like one over the square root of the number of
   features. In the Gaussian-features model, about what share of the points should the best
   model on the left use?

**Answers.** (1) By `left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level`
the crossing level is `(0.10 − 0.02) / (3 − 0.5)` = 0.032. Above it the model that amplifies
less is better, the second one. (2) No. By `model_that_fits_every_label_has_no_miss_to_score`
every miss is zero. (3) About a third: `b / (b + 1)` with `b = 1/2`, by
`slowly_falling_tail_stops_the_best_model_early` and
`quickly_falling_tail_keeps_the_next_feature_worth_adding`.

## Key takeaways

**The big picture.** The peak is set by the inputs and the features, before any label is
seen. The labels decide how much it hurts.

**One line per result.**

- **Theorem 1.** The hardest pattern is hardest exactly where the model has as many
  parameters as training points.
- **Theorem 2.** Expected error = clean error + noise variance × amplification, and the
  peak is a peak of the amplification.
- **Theorem 3.** Left against right is two straight lines in the noise variance: the
  cleaner model wins at low noise, the one that amplifies less at high noise.
- **The best model on the left** uses about `b / (b + 1)` of the points when the
  unexplained part falls like `1 / p^b`: half for a target with a jump and one input, a
  third with two inputs.
- **A wrong label** can be pointed at from either side of the peak, never from the wall,
  and never told from a hard sample by the training labels alone.

## Our contributions

Nothing new: this page is a course that draws together five other pages, which list their own failed predictions and measurements.

- **Known.** Double descent (Belkin and others [@belkin2019reconciling], Nakkiran and others [@nakkiran2020double]).
- **Known.** The bias and variance split of a fit that is linear in the labels, and the risk of minimum-norm least squares with Gaussian features (Belkin, Hsu and Xu, 2020 [@belkin2020twomodels]).

## Bibliography

- [@belkin2019reconciling]
- [@nakkiran2020double]
- [@belkin2020twomodels]

Previous: [Folds](../../connection-to-the-wind-tunnel/folds/README.md) · Next: [The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md)
