# Noise on the double descent curve: three readings

**Proofs:** [`DoubleDescentNoise.lean`](../double-descent/DoubleDescentNoise.lean), with [`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean) [`BiasVariance.lean`](BiasVariance.lean) and [`AmplificationByPattern.lean`](AmplificationByPattern.lean).
**Experiments:** [`noise_on_double_descent.ipynb`](../double-descent/noise_on_double_descent.ipynb) and [`noise_over_input_draws.ipynb`](noise_over_input_draws.ipynb).

> **Why it matters.** Real labels are noisy. This page separates the error that noise causes from the
> error that would be there anyway, so the peak can be blamed on the right thing.
>
> **Where it fits.** A closer look at the peak of [Double descent](../double-descent/README.md), on the
> Learning side. [The two sides of the double descent peak](../double-descent-sides/README.md) then
> compares its two sides.

> For a fit that is linear in the labels, the expected test error is the error
> without noise, plus the noise variance times one number that the inputs fix:
> the amplification. The peak of the curve is a peak of the amplification. The
> gap to the noise-free curve is the noise variance times the amplification.
> And the error comes down again past the peak because the amplification comes
> down, not because the noise is gone.

**How to read this page.** Section 1 is the author's graph with the three readings on it.
Section 2 fixes the words, with one example by hand. Sections 3 to 7 are the theorems, one
at a time: the statement in plain words and in Lean, and the idea of the proof. Section 8
has the measured numbers. Read a theorem's plain words first and its Lean statement only if
you want the exact hypotheses.

**Prerequisites.** *Strength*, *travel* and *kernel* each have a picture in
[Preliminaries](../../front-and-back-matter/preliminaries/README.md). The double-descent note's Theorem 1 (the weakest
strength dips at the threshold) is used twice.

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. The three readings

![The test error against the number of parameters, for waves at the same scale (blue) and waves scaled by 1/k (green), peaking where there are as many parameters as points. The author's marks: a bracket from the bottom to the peak labelled "how much noise the dataset has"; a bracket left of the peak labelled "how much accuracy gain we can get if we removed all noise"; and on the right the question "even with noisy data, error still goes down, why? the model can afford to record this one-off noise without destroying the underlying pattern?"](../double-descent/proposal-noise-on-double-descent.png)

The author's three readings (11 Dec 2026):

1. The height of the peak says how much noise the dataset has.
2. The gap down to the lower curve is the accuracy we would gain if all the noise were
   removed.
3. Even with noisy data the error goes down again, because a big model can afford to
   "record" the one-off noise without destroying the underlying pattern.

**In short, what the theorems say about each.**

| Reading | Verdict | What it needs |
|---|---|---|
| 1 | Right, as a formula: the noise variance is the height above the noise-free curve, divided by the amplification (**proved**, Theorem 4). | The amplification, which the inputs fix, and the noise-free height. From one data set the estimate is rough (**measured**). |
| 2 | Right, exactly: the gap is the noise variance times the amplification, at every model size (**proved**, Theorem 3). | The fit must be linear in the labels. |
| 3 | Right in its first half: the pattern is never destroyed, at any model size, the peak included (**proved**, Theorem 1). The second half needs a change of wording: the recorded noise is still there at new inputs, it is only no longer amplified (**proved** as a ceiling, Theorem 7). | Past the threshold; features whose length does not grow as fast as the weakest strength. |

## 2. Setting and notation

**The model.** There are `n` training points and `p` features. Row `i` of the matrix `A` is
the feature vector of training input `i`. The labels are `y = f + ε`: the **clean labels**
`f` (the true curve at the training inputs) plus the **noise** `ε`. The fit is the one
nearest to zero weights, `w = pinv(A) @ y`: least squares when `p ≤ n`, the smallest
weights that pass through every point when `p > n`.

**Linear in the labels.** For a new input with feature vector `a`, the prediction is
`a @ w = c @ y`, where `c = pinv(A).T @ a` has one number per training label. Call `c` the
**influence**: `c[i]` is how much label `i` moves the prediction at the new input. The
influence depends on the inputs only, never on the labels.

**The amplification** at the new input is `|c|²`, the sum of the squared influences. It is a
pure number: label units in, label units out.

**The noise.** Each label's noise is zero on average, has variance `σ²`, and the noise on
two different labels is uncorrelated. The average `E` is over the noise only. The inputs
are held fixed throughout.

**Example (by hand).** One training point, one feature. The feature has value 0.1 at the
training input and 1 at the new input. The fit is `w = y / 0.1`, so the prediction at the new
input is `10 y`: the influence is 10 and the amplification is 100. Label noise of size 0.2
(variance 0.04) arrives at the new input with variance `0.04 × 100 = 4`. The feature was
weak where the label was and strong where the question is.

**What the Lean assumes.** The theorems hold for any influence vector `c`, so for any fit
that is linear in the labels: least squares, the fit nearest to the start, a ridge, a kernel
method, a fixed number of gradient steps from zero. A trained network is not linear in its
labels, so for one this is a model, the same one as in the double-descent note.

## 3. The noise is fitted beside the pattern

### Theorem 1 (superposition)

> The prediction from noisy labels is the prediction from the clean labels, plus what the
> same fit makes of the noise alone (**proved**).

```lean
theorem prediction_from_noisy_labels_is_clean_prediction_plus_recorded_noise
    (influence : Outputs)
    (clean_labels : Outputs)
    (noise : Outputs) :
    let noisy_prediction := inner ℝ influence (clean_labels + noise)
    let clean_prediction := inner ℝ influence clean_labels
    let recorded_noise   := inner ℝ influence noise
    noisy_prediction = clean_prediction + recorded_noise := by
```

**Idea of the proof.** The prediction is a weighted sum of the labels, and a weighted sum of
`f + ε` is the weighted sum of `f` plus the weighted sum of `ε`.

This is the first half of reading 3, and it is stronger than the reading: recording the
noise does not touch the fit of the pattern at **any** model size, the peak included. At the
peak the pattern's fit is as good as it would be without noise. What is wrong there is the
second term, the fit of the noise.

![Three panels for 9, 20 and 513 parameters: the true curve, the fit to the clean labels, the fit to the noise alone around zero, and the fit to the noisy labels, which is the sum of the two.](../double-descent/noise-split-diagram.png)

> **Key takeaway.** A linear fit never trades the pattern for the noise. It fits both, and
> the two fits add.

## 4. The split

### Lemma 2 (independent noise has the same variance along every direction)

> If the noise on different labels is uncorrelated with variance `σ²` each, then any
> weighted sum of it, with weights `d`, has mean square `σ² × |d|²` (**proved**).

```lean
theorem uncorrelated_label_noise_has_the_same_variance_along_every_direction
    {Points : Type*} [Fintype Points] [DecidableEq Points]
    (noise : Outcomes → Points → ℝ)
    (direction : Points → ℝ)
    {noise_variance : ℝ}
    (products_have_mean :
      ∀ point other, Integrable
          (fun outcome => noise outcome point * noise outcome other)
        noise_distribution)
    (noise_is_uncorrelated :
      ∀ point other,
        ∫ outcome, noise outcome point * noise outcome other ∂noise_distribution
          = if point = other then noise_variance else 0) :
    let noise_along_direction : NoiseTerm Outcomes :=
      fun outcome => ∑ point, direction point * noise outcome point
    ∫ outcome, noise_along_direction outcome ^ 2 ∂noise_distribution
      = noise_variance * ∑ point, direction point ^ 2 := by
```

**Idea of the proof.** The square of a sum is a sum over all pairs. A pair of two different
labels averages to zero. A label with itself averages to `σ²`.

### Theorem 3 (the split, and reading 2)

> The expected squared error at a new input is the squared error of the fit to the clean
> labels, plus the noise variance times the amplification (**proved**).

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

*In words:* `E (prediction − truth)² = (clean prediction − truth)² + σ² × |c|²`.

**Idea of the proof.** By Theorem 1 the error is a fixed miss plus the recorded noise. The
recorded noise is zero on average, so the cross term averages to zero
(`bias_variance`, already in the repository). The mean square of the recorded noise is
`σ² |c|²` by Lemma 2.

**Reading 2 is this theorem, moved to one side:**

```lean
theorem gap_to_the_noise_free_curve_is_noise_variance_times_amplification
    {expected_error clean_error noise_variance amplification : ℝ}
    (error_splits : expected_error
        = clean_error + noise_variance * amplification) :
    let gap := expected_error - clean_error
    gap = noise_variance * amplification := by
```

The gap between the noisy curve and the noise-free curve is `σ² × amplification`, at every
model size. Removing all the label noise gains exactly that, and nothing else changes.

**Example (by hand), continued.** In the example of Section 2 the true answer at the new
input is `10 f`, so the clean error is zero and the whole expected error is the gap, 4.

> **Key takeaway.** There are two curves under the one that is measured: the clean part and
> the noise part. The noise part is `σ²` times a curve that can be computed from the inputs
> before a single label is seen.

## 5. Reading 1: the height

### Theorem 4 (the noise variance from the height)

> The noise variance is the height of the curve above the noise-free curve, divided by the
> amplification (**proved**).

```lean
theorem noise_variance_is_the_gap_over_the_amplification
    {expected_error clean_error noise_variance amplification : ℝ}
    (error_splits : expected_error
        = clean_error + noise_variance * amplification)
    (amplification_is_positive : 0 < amplification) :
    let gap := expected_error - clean_error
    noise_variance = gap / amplification := by
```

So the height does say how much noise there is, and the reading is right. Three things stand
between the formula and a number:

- **The amplification has to be known.** It can be: it is computed from the inputs alone. But
  at the threshold it is enormous and changes by orders of magnitude from one draw of the
  inputs to the next (**measured** in the denoising draft: from 22 thousand to 23 trillion).
  A tall peak can be a little noise greatly amplified.
- **The noise-free height has to be known,** and with real data it is not. The noise-free
  curve has a bump of its own at the threshold ([the double-descent note, "Without
  noise"](../double-descent-as-the-travel-peak/README.md#without-noise)).
- **The theorem is about the average over the noise.** One data set is one draw. At the
  threshold nearly all of the amplification is along one pattern, so one draw gives `σ²`
  times the square of a single random number (**argued**; **measured** in Section 8).

> **Key takeaway.** The peak is a noise meter with a very large and very jumpy gain. Read
> away from the threshold, where the gain is modest and shared between many patterns, the
> same formula gives a steadier number.

## 6. The peak is a peak of the amplification

### Theorem 5 (a new input that uses a weak direction amplifies the noise)

> Take any weight direction `v`. Its **strength** is `|A v|²`: how much the training points
> feel it. The new input **uses** it by `a @ v`. Then the amplification is at least
> `use² / strength` (**proved**, for a fit that is exact on the labels the model itself can
> produce; least squares is, with no more features than points).

```lean
theorem amplification_is_at_least_use_squared_over_strength
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (exact_on_the_models_own_labels :
      ∀ weights, inner ℝ influence (predict weights) = inner ℝ features weights)
    (direction : Weights) :
    let use           := inner ℝ features direction    -- how much the new input uses the direction
    let strength      := ‖predict direction‖ ^ 2        -- how much the training points feel it
    let amplification := ‖influence‖ ^ 2
    use ^ 2 ≤ amplification * strength := by
```

**Idea of the proof.** Feed the fit the labels `A v`. It must answer `a @ v` at the new
input, and its answer is `c @ (A v)`, which is at most `|c| × |A v|` (Cauchy-Schwarz). So
`|a @ v| ≤ |c| × |A v|`: a weak direction that the new input uses forces a long influence.

**Why this is the peak.** The weakest strength falls as features are added, down to the
threshold (**proved**, Theorem 1 of the [double-descent note](../double-descent-as-the-travel-peak/README.md)). So the
lower bound of Theorem 5 grows as the model approaches the threshold from the left, for
every new input that uses the weakest direction.

**Example (by hand).** The example of Section 2 is this theorem with one direction:
strength `0.1² = 0.01`, use 1, amplification at least `1 / 0.01 = 100`. It is exactly 100.

### All the patterns at once

> Split the training set into patterns that the fit treats one by one. The amplification is
> the sum over the patterns of `use² / strength` (**proved**, past the threshold, for a
> basis of patterns in which the kernel is diagonal with every strength positive).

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

**Idea of the proof.** The influence solves `K c = A a`. Along a pattern the kernel only
multiplies by the strength, so the share of `c` along it is `⟪a, A.T u⟫ / s`. The pattern's
weight direction is `A.T u / √s`, which gives `use / √s`, and Pythagoras adds the squares.
At or below the threshold the same sum holds over the weight directions
(`amplification_below_the_threshold_is_the_sum_of_use_squared_over_strength`, same file).
Theorem 5 is one term of this sum.

## 7. The second descent, and reading 3

### Theorem 6 (a strong kernel keeps the amplification small)

> Past the threshold, if every pattern has strength at least `s`, the amplification at a new
> input is at most `|a|² / s`: the squared length of its feature vector over the weakest
> strength (**proved**).

```lean
theorem amplification_is_at_most_feature_length_squared_over_kernel_floor
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (influence_solves_the_kernel_equation :
      predict (adjoint predict influence) = predict features)
    {kernel_floor : ℝ}
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector) :
    let amplification := ‖influence‖ ^ 2
    kernel_floor * amplification ≤ ‖features‖ ^ 2 := by
```

In the Lean statement the influence is given by the equation it solves,
`K c = A a` with `K = A @ A.T`, which holds for the fit nearest to zero. `kernel_floor` is
the weakest strength.

**Idea of the proof.** Pull the influence back to the weights: `g = A.T @ c`. The kernel
equation gives `|g|² = a @ g`, so `g` is no longer than `a`. And `|g|²` is the strength of
`c` as a pattern, at least `s |c|²`. Together: `s |c|² ≤ |a|²`.

### Theorem 7 (reading 3: what the recorded noise costs at a new input)

> Past the threshold, the noise part of the expected test error is at most
> `σ² × |a|² / s` (**proved**).

```lean
theorem noise_part_is_at_most_noise_variance_times_feature_length_squared_over_kernel_floor
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (influence_solves_the_kernel_equation :
      predict (adjoint predict influence) = predict features)
    {kernel_floor : ℝ}
    (kernel_floor_pos : 0 < kernel_floor)
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector)
    {noise_variance : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance) :
    let noise_part := noise_variance * ‖influence‖ ^ 2
    noise_part ≤ noise_variance * (‖features‖ ^ 2 / kernel_floor) := by
```

**Why the error comes down again.** Past the threshold the weakest strength `s` rises with
every feature added (**proved**, `weakest_output_strength_rises_as_features_are_added`). So
the ceiling of Theorem 7 falls whenever the feature length `|a|²` grows more slowly than
`s`. For the waves scaled by `1/k`, `|a|²` is at most `1 + (1 + 1/4 + 1/9 + ...) < 2.65`
however many waves there are (**argued**: a constant feature, and for each `k` a sine and a
cosine of size `1/k`, whose squares add up to `1/k²`), so the ceiling falls as long as `s`
rises. For waves all at height 1, `|a|²` grows with every wave, and the ceiling need not fall.

**Reading 3, reworded.** "The model can afford to record the noise without destroying the
underlying pattern" is right in both halves, with one correction:

- *Without destroying the pattern:* true at every size, by Theorem 1.
- *Can afford to record the noise:* at the training inputs the big model reproduces every
  noisy label exactly, so the noise is recorded in full. What a big model can afford is to
  record it **with short weights**: more features never lengthen the trip (**proved**,
  `more_features_never_lengthen_the_trip`), and a short trip moves the curve little between
  the points (**proved**, `output_moves_at_most_length_times_distance`).
- *The correction:* the noise does not go away at new inputs. Its mean square there is
  `σ² × amplification`, and the amplification comes down from its peak to a modest number,
  not to zero (**measured**, Section 8). The gap of reading 2 is still open on the right.

> **Key takeaway.** The curve comes down on the right because the amplification does. The
> noise is still in the fit, passed on at about its own size instead of blown up.

## 8. Measured

The [notebook](../double-descent/noise_on_double_descent.ipynb) uses the
setting of the double-descent note: 20 training inputs (one draw, seed 9), the target
`0.8 sin(1.5π x)`, noise of size 0.2 on every label (`σ² = 0.04`), waves as features, and
400 test inputs. The features are taken in the order constant, cos 1, sin 1, cos 2, sin 2
and so on, so every count from 1 exists and 20 is exactly the threshold. Averages are over
2,000 draws of the noise. **One draw of the inputs**: every number below is for these 20
inputs. The predictions were written before the run and are in the notebook word for word;
of the 6 that could fail, 5 held and 1 failed. The 10 checks of proved statements all
passed (they can only fail on a bug).

### The two curves under the curve

![Two panels, waves scaled by 1/k and waves at height 1, test error against the number of features on log axes: the expected test error, the clean part and the noise part. Near the threshold of 20 features the noise part is the whole curve, about 100 times the clean part. Past it, for the 1/k waves both parts come down and the noise part stays the larger; for the waves at height 1 the noise part falls to a thousandth while the clean part goes back up to 0.3.](../double-descent/noise-three-readings.png)

| features | clean part | amplification | noise part `σ² ×` amplification | expected test error (formula) | measured |
|---|---|---|---|---|---|
| 9 | 0.045 | 1.98 | 0.079 | 0.124 | 0.123 |
| 20 | 58,000 | 102 million | 4.09 million | 4.14 million | 3.98 million |
| 21 (`1/k` waves) | 24,000 | 93 million | 3.72 million | 3.74 million | 3.61 million |
| 513 (`1/k` waves) | 0.012 | 0.68 | 0.027 | 0.040 | 0.039 |
| 513 (waves at height 1) | 0.305 | 0.034 | 0.0014 | 0.306 | 0.306 |

(**measured**; the last column is the average over the 2,000 noise draws.)

- **The split holds** (a check of Theorem 3): formula and measurement agree within 2.7
  standard errors at each of the 48 model sizes, in both families. The measured values are
  all a little low because the same 2,000 draws are used at every size, and their sample
  variance is 0.981 of `σ²`.
- **Up to the threshold the two families are the same fit**, because rescaling the features
  does not change what they can produce. They differ only past it.
- **At 9 features the noise is already most of the error:** 0.079 of 0.124.
- **At the threshold the amplification is 102 million.** Label noise of variance 0.04
  becomes a test error of 4 million.
- **The clean part peaks too** (58,000): the noise-free curve has its own bump, as the
  double-descent note found.

### Reading 2: the gap

The gap `σ² × amplification` is largest at 20 features in both families (prediction N2d,
**held**). For the `1/k` waves it is 4.09 million there and 0.027 at 513 features: 150
million times smaller, and still more than twice the clean part (0.012). On the right,
removing the noise would take the error of these 20 inputs from 0.040 to 0.012.

### Reading 1: the height, from one data set

![Two histograms of the estimate of the noise variance from one data set, divided by the true one, on a log axis: at 20 features and at 10 features. Both are spread over about two factors of ten around 1, with medians below 1; at 10 features 622 of 2,000 estimates are negative and not drawn.](../double-descent/noise-estimate-spread.png)

For each of the 2,000 noise draws, the estimate of Theorem 4: that data set's test error,
minus the clean part, over the amplification.

| features | mean | median | 5th percentile | 95th percentile | negative |
|---|---|---|---|---|---|
| 20 | 0.96 `σ²` | 0.59 `σ²` | 0.029 `σ²` | 3.2 `σ²` | 33 of 2,000 |
| 10 | 0.94 `σ²` | 0.36 `σ²` | −0.33 `σ²` | 3.95 `σ²` | 622 of 2,000 |

(**measured**)

- **On average the formula is right** (a check of Theorem 4): 0.96 `σ²` and 0.94 `σ²`,
  against the 0.981 of these draws.
- **From one data set it is rough** (prediction N2b, **held**, narrowly): at the threshold
  the 95th percentile is 110 times the 5th. The prediction asked for more than 100 and
  expected about 1,000. The spread is narrower than expected because the weakest direction
  carries 75% of the amplification, not all of it (prediction N3b, **held**: at least half).
- **Away from the threshold it is not steadier. This prediction failed** (N2c: at 10
  features, the 95th percentile under 30 times the 5th). 622 of the 2,000 estimates are
  negative. The reason I gave before the run left something out (**argued**, after the
  run): one data set's error also has a cross term, twice the clean miss times the recorded
  noise. It averages to zero, but in one draw it does not, and at 10 features the clean part
  (0.113) is as large as the noise part (0.157), so the cross term can outweigh the noise
  part. At the threshold the noise part is 70 times the clean part and the cross term
  matters less.

So the height is a noise meter with these error bars: from one data set, within a factor of
about 30 either way at the threshold, given the amplification and the clean part exactly.

### The peak and the second descent

![The amplification against the number of features for the 1/k waves on log axes, with the lower bound of Theorem 5 from the weakest direction on the left of the threshold and the ceiling of Theorem 6 on the right. The lower bound meets the curve near the threshold. The ceiling is about 100 times above the curve.](../double-descent/noise-amplification-sandwich.png)

- **Left of the threshold, the weakest direction is most of the amplification.** The lower
  bound of Theorem 5, with the weakest direction, is 75% of the amplification at 20
  features (79% with the waves at height 1, whose weakest direction is a different one) and
  87% or more of it from 12 to 19 features.
- **Right of the threshold, the ceiling holds and is loose.** The amplification is at most
  16% of the ceiling of Theorem 6 at every test input (`1/k` waves; 89% for the waves at
  height 1). At 513 features the mean ceiling is about 100 and the amplification is 0.68.
- **The weakest strength rises** from `3.5 × 10⁻¹⁰` at 20 features to 0.024 at 513 with no
  falling step (a check of the proved theorem), and the ceiling falls by a factor of
  60 million (prediction N4c, **held**: more than 10).

### Reading 3: recorded, not removed

![Three panels for 9, 20 and 513 features on one data set: the true curve, the fit to the clean labels, the fit to the noise alone, and the fit to the noisy labels, which is the sum of the two. At 20 features both fits leave the frame. At 513 features the fit to the noise is a zigzag through the 20 noise values, about as large as the noise.](../double-descent/noise-split-diagram.png)

- **At 513 features the amplification is 0.68** (prediction N4d, **held**: between 0.3 and
  1.5). The noise reaches a new input at about 0.8 of its own size (`√0.68`). It is not
  removed: it is 69% of the error there.
- **At the training inputs the amplification is exactly 1** for every model past the
  threshold (**measured**, 1.000000): each noisy label is reproduced in full.
- **The waves at height 1 are the other way round.** Their amplification falls to 0.034, so
  almost none of the noise reaches a new input. But their clean part goes back to 0.305, the
  error of predicting zero: the fit is a needle at each point (the double-descent note,
  "The three regions"). The noise is recorded in the needles, and so is the pattern.

The last point is the one caution about reading 3. A big model can record the noise without
destroying the pattern (Theorem 1), and can keep the recorded noise small at new inputs
(Theorem 7). Whether it has also *found* the pattern is the clean part, a separate
question, and the family of features decides it.

### Over many draws of the inputs

The numbers above are for one draw of the 20 inputs. Over 200 other draws
([`noise_over_input_draws.ipynb`](noise_over_input_draws.ipynb),
[predictions](PREDICTIONS-noise-draws-of-inputs.md) written before the run; all **measured**):

| features (`1/k` waves) | amplification, 5th percentile | median | 95th percentile |
|---|---|---|---|
| 9 | 0.57 | 0.97 | 8.6 |
| 10 | 0.68 | 1.4 | 39 |
| 20 | 18 thousand | 304 million | `2 × 10¹⁶` |
| 513 | 0.68 | 0.69 | 7.7 |

The shape survives: modest below the threshold, enormous at it, about 0.7 far past it. In all
200 draws the amplification at 20 features is more than 100 times that at 513. The size of
the peak does not survive: it spreads over twelve powers of ten from draw to draw, so the
102 million of the one draw above says little about the next one.

![Left, histograms over 200 draws of the inputs of the log of the amplification at 9, 10, 20 and 513 features: the 20-feature histogram is far to the right and very wide. Right, a histogram of the residual estimate of the noise variance over the truth, for the page's inputs and 10 features, centred near 3.3 rather than 1.](noise-over-input-draws.png)

### An estimate with no test error in it

The estimate of Reading 1 takes a test error, which holds a cross term between the clean miss
and the recorded noise. The classical **residual variance** estimate reads none: fit `p < n`
features and divide the squared length of the training residual by `n − p`. Its own cross
term, between the clean labels and the noise, is zero when the features can express the
clean labels, because the residual then holds noise only (**proved**):

```lean
theorem residual_of_noisy_labels_is_the_residual_of_the_noise_when_features_express_the_clean_labels
    (predict : Weights →L[ℝ] Outputs)
    (fit : Outputs →L[ℝ] Outputs)
    (fit_keeps_the_models_own_labels : ∀ weights, fit (predict weights) = predict weights)
    (clean_labels noise : Outputs)
    (clean_labels_are_a_label_set_of_the_model : ∃ weights, predict weights = clean_labels) :
    let noisy_labels    := clean_labels + noise
    let residual        := noisy_labels - fit noisy_labels
    let noise_residual  := noise - fit noise
    residual = noise_residual := by
```

On the page's inputs with 10 features (2000 noise draws, **measured**):

- **It is much steadier:** the 95th percentile is 2.9 times the 5th, against a failure of
  the test error estimate at the same size (prediction R1, **held**: under 30).
- **It is biased upward, and the prediction failed** (R2: bias under half of `σ²`). The mean
  is `3.3 σ²`. Ten waves cannot express the clean labels at these inputs, and what they miss
  is counted as noise: `2.3 σ²` of bias. Over 200 draws of the inputs the median bias is
  `0.27 σ²` and the 95th percentile `2.6 σ²` (R3, **held** for the median).

So the cross term goes away only together with the clean miss. An estimate that removes it
for features that cannot express the clean labels is **open**.

## Key takeaways

- **One formula carries all three readings:** expected test error = clean error + noise
  variance × amplification, and the amplification depends on the inputs only.
- **Reading 2** is the formula itself. **Reading 1** is the formula solved for the noise
  variance; it needs the amplification and the noise-free height.
- **The peak** is where a new input uses a weight direction that the training points barely
  feel. **The second descent** is the weakest strength rising again.
- **Reading 3:** the pattern is never destroyed, and the noise is never removed. Past the
  threshold it is only no longer amplified.
- **Measured, on one set of 20 inputs:** the amplification is 2 at 9 features, 102 million at
  the threshold and 0.68 at 513. From one data set the height gives the noise variance
  within a factor of about 30.

## What is not shown

- Everything is for inputs held fixed, averaged over the label noise. Nothing is said about
  the average over draws of the inputs.
- The test truth has no noise here. If the test labels are noisy too, `σ²` is added to
  every point of the curve.
- Theorems 5 and 6 are a floor on one side of the threshold and a ceiling on the other. That
  the amplification itself falls with every feature past the threshold is not proved, and
  need not be true.
- Estimating the noise-free height from data, which reading 1 needs, is **open**.
- A trained network is not linear in its labels.
- Most measurements are for one draw of the 20 inputs; only the amplification and the residual
  estimate were repeated over draws. One noise level.
- A noise estimate from one data set with no bias and no cross term, when the features cannot
  express the clean labels. What stands in the way: the data hold only the sum of the clean
  labels and the noise, so the part the features miss cannot be told from noise without an
  assumption on the target. Using several model sizes at once is not attempted.

## Run it yourself

```bash
cd book && lake build «connection-to-double-descent».«double-descent».DoubleDescentNoise
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent/noise_on_double_descent.ipynb
```

## Our contributions

One failed prediction and some measured numbers are original here; the split of the error is known.

- **Negative result.** The prediction that the noise estimate from one data set is steady away from the threshold failed: at 10 features 622 of 2000 estimates were negative. **failed**.
- **New measurement.** For one draw of 20 inputs, the noise amplification is 1.98 at 9 features, 102 million at 20 and 0.68 at 513, and the peak's height gives the noise variance from one data set only within a factor of about 30 (2000 noise draws). **measured**.
- **New proof in Lean.** The bias and variance split of a linear smoother, with a floor and a ceiling for its variance; the proofs checked by Lean (`amplification_is_at_least_use_squared_over_strength`, `amplification_is_at_most_feature_length_squared_over_kernel_floor`) were written for this book. **proved**.
- **New proof in Lean.** The amplification as the sum of use squared over strength over all patterns; the proof checked by Lean (`amplification_past_the_threshold_is_the_sum_of_use_squared_over_strength`) was written for this book. **proved**.
- **Negative result.** The residual estimate of the noise on the page's 20 inputs was predicted to have bias under half the noise variance; with 10 features it has 2.3 times the noise variance. **failed**.
- **Known.** The residual variance estimate of least squares, and the pattern expansion of the variance of a linear fit.
- **Known.** Expected error of a linear smoother equals the error on clean labels plus the noise variance times the sum of squared weights, and a small eigenvalue blows the variance up at the interpolation threshold.
