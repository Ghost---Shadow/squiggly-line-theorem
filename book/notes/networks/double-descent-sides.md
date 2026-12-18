# The two sides of the double descent peak

**Proofs:** [`DoubleDescentSides.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentSides.lean), on top of [`DoubleDescentNoise.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentNoise.lean).
**Experiments:** [`double_descent_sides.ipynb`](../../../experiments/connections/double_descent_sides.ipynb).

> Each side's expected test error is a straight line in the noise variance. The model with
> the smaller clean error wins when the noise is small, the model that amplifies less wins
> when the noise is large, and the two lines cross at one noise level. On the left, the
> best model is where the next feature removes as much clean error as the noise it lets in.
> In a standard model with signal energy falling like one over the square of the feature
> number, that place is exactly half way to the peak. For the waves of the repository it is
> measured at about a third of the way.

**How to read this page.** Section 1 is the question and the short answer. Section 2 is
left against right. Sections 3 to 5 are about where the best model on the left is: the
general rule, the exact count at the training inputs, and a stated model in which "half
way" is a theorem. Section 6 has the measured numbers. Section 7 is the egg carton: two
inputs.

**Where this comes from.** The author's ask in the
[proposal of 15 Dec 2026](../../proposals/proposal-20261215.md), "Is it worth going beyond the
double descent wall?": a Lean proof which checks whether the left side of the peak is
better than the right; and, the same day, "if the left side is better, where on it is the
best model? Eyeballing it, about halfway to the peak. Try to formalize this too."

**Prerequisites.** [Noise on the double descent curve](noise-on-double-descent.md), Sections
2 to 4: the *influence*, the *amplification*, and the split
`expected test error = clean error + noise variance × amplification`. The curve itself is
[Double descent, as the travel peak](double-descent.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in a
notebook), **recalled** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. The question and the short answer

| Question | Answer |
|---|---|
| Is the left side better than the right? | It depends on three numbers, and the theorem says how. Each model has a clean error and an amplification. The left model is better exactly when the noise variance is on the right side of one crossing level (**proved**, Theorems 1 and 2). |
| In our experiments? | Both happen (**measured**, 300 draws of 20 inputs, noise 0.2). With every wave at height 1 the best left model wins in every draw. With waves scaled by `1/k` it is close to even: the right model wins in 55% of the draws. |
| Where on the left is the best model? | Where the next feature's clean gain falls below the noise it lets in (**proved**, Theorem 3). |
| Is that half way? | In the Gaussian-features model, exactly half way when the signal energy on feature `j` falls like `1/j²` and the labels are clean; label noise moves it left (**proved** from a recalled formula, Theorems 6 to 8). The repository's target has that `1/j²` energy on the waves (**measured**). But waves at random inputs are not Gaussian features: there the best model is at about a third of the way with clean labels, and further left with noise (**measured**). |

## 2. Left against right: two straight lines

Take one model on the left of the peak and one on the right. By the split, each has an
expected test error of the form `clean + σ² × amplification`. Against the noise variance
`σ²` that is a straight line: it starts at the clean error and rises with slope equal to the
amplification.

![Two panels, one per family of waves, for one draw of 20 inputs: the expected test error of the best left model and of the right model with 513 features against the noise variance, two straight lines each. For the 1/k waves the two lines start close together and the left model's line stays below: no crossing in this draw. For the waves at height 1 the right model's line starts higher and is almost flat, and the left model's line crosses it at a noise variance of 0.40.](../../figures/sides-left-against-right.png)

### Theorem 1 (the crossing level)

> If the right model amplifies more than the left one, the left model has the smaller
> expected error exactly when the noise variance is above
> `(left clean − right clean) / (right amplification − left amplification)` (**proved**).

```lean
theorem left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level
    {left_clean left_amplification right_clean right_amplification noise_variance : ℝ}
    (right_amplifies_more : left_amplification < right_amplification) :
    let left_error     := left_clean + noise_variance * left_amplification
    let right_error    := right_clean + noise_variance * right_amplification
    let crossing_level :=
      (left_clean - right_clean) / (right_amplification - left_amplification)
    left_error < right_error ↔ crossing_level < noise_variance := by
```

**Idea of the proof.** Two lines. Subtract one from the other and solve for `σ²`.

The theorem has no preferred side: swap the two names and it says when the right model is
better. In one sentence for both: **the cleaner model wins below the crossing level, the
model that amplifies less wins above it.**

### Theorem 2 (no crossing)

> If one model is cleaner and also amplifies no more, it is better at every noise level
> (**proved**).

```lean
theorem with_no_more_amplification_on_the_right_the_noise_never_makes_the_left_better
    {left_clean left_amplification right_clean right_amplification noise_variance : ℝ}
    (right_is_cleaner : right_clean < left_clean)
    (right_amplifies_no_more : right_amplification ≤ left_amplification)
    (noise_variance_is_not_negative : 0 ≤ noise_variance) :
    let left_error  := left_clean + noise_variance * left_amplification
    let right_error := right_clean + noise_variance * right_amplification
    right_error < left_error := by
```

### Examples (by hand, with measured numbers)

The numbers are from the [noise notebook](../../../experiments/connections/noise_on_double_descent.ipynb):
one draw of 20 inputs, the target `0.8 sin(1.5π x)`, 400 test inputs (**measured**).

| model | clean error | amplification |
|---|---|---|
| left, 5 features | 0.105 | 0.34 |
| left, 9 features | 0.045 | 1.98 |
| right, 513 waves scaled by `1/k` | 0.012 | 0.68 |
| right, 513 waves at height 1 | 0.305 | 0.034 |

- **`1/k` waves, right against the 9-feature model.** The right model is cleaner (0.012
  against 0.045) and amplifies less (0.68 against 1.98). By Theorem 2 it is better at every
  noise level.
- **`1/k` waves, right against the 5-feature model.** The right model is cleaner but
  amplifies more. The crossing level is `(0.105 − 0.012) / (0.68 − 0.34) = 0.27`, a noise
  size of 0.52. The target's own size is 0.8. So the left model wins only when the noise is
  more than half the size of the signal.
- **Waves at height 1, right against the 9-feature model.** Now the left model is the
  cleaner one, and the right one amplifies less. The crossing level is
  `(0.305 − 0.045) / (1.98 − 0.034) = 0.13`, a noise size of 0.37. At the noise used in the
  repository (0.2) the left model wins.

So "the left side is better" and "the right side is better" are both true in the
repository's own experiments, for different families and different draws of the inputs
(Section 6 counts them over 300 draws). What decides it is the right model's
clean error: 0.012 for the `1/k` waves, which find the pattern, and 0.305 for the waves at
height 1, which fit a needle at each point and predict zero elsewhere.

> **Key takeaway.** Going past the wall is worth it when the model on the far side has a
> small clean error. Its amplification is small there in either family. The clean error is
> what differs.

## 3. Where the best model on the left is: the balance

### Theorem 3 (the balance)

> Number the models by their feature count. At the best one, the last feature removed at
> least as much clean error as the noise it let in, and the next feature would remove no
> more than it lets in (**proved**).

```lean
theorem best_model_on_the_left_balances_clean_gain_against_noise_let_in
    (clean_error amplification : ℕ → ℝ)
    (noise_variance : ℝ)
    (best_count : ℕ)
    (no_worse_than_one_fewer :
      clean_error (best_count + 1) + noise_variance * amplification (best_count + 1)
        ≤ clean_error best_count + noise_variance * amplification best_count)
    (no_worse_than_one_more :
      clean_error (best_count + 1) + noise_variance * amplification (best_count + 1)
        ≤ clean_error (best_count + 2) + noise_variance * amplification (best_count + 2)) :
    let last_clean_gain    := clean_error best_count - clean_error (best_count + 1)
    let last_noise_let_in  :=
      noise_variance * (amplification (best_count + 1) - amplification best_count)
    let next_clean_gain    := clean_error (best_count + 1) - clean_error (best_count + 2)
    let next_noise_let_in  :=
      noise_variance * (amplification (best_count + 2) - amplification (best_count + 1))
    last_noise_let_in ≤ last_clean_gain ∧ next_clean_gain ≤ next_noise_let_in := by
```

Here the *noise let in* by a feature is `σ²` times the rise of the amplification when it is
added.

**Idea of the proof.** The best model is no worse than its two neighbours. Write the two
comparisons with the split and move the terms.

This is the whole answer in general: the place of the best model is set by two curves, the
clean gains (which fall, if the features are ordered with the important ones first) and the
noise let in (which rises towards the peak). The next two sections say what the second
curve is.

## 4. At the training inputs: exactly one share per feature

### Theorem 4 (the amplification adds up to the feature count)

> For least squares with `p` independent features, the amplification at the training inputs,
> added up over the `n` inputs, is exactly `p`, whatever the features are (**proved**).

```lean
theorem squared_influences_at_the_training_inputs_add_up_to_the_feature_count
    (feature_matrix : Matrix Points Features ℝ)
    (features_are_independent : IsUnit (feature_matrixᵀ * feature_matrix).det) :
    let fitted_label_matrix := GET_FITTED_LABEL_MATRIX feature_matrix
    let amplification_at : Points → ℝ :=
      fun point => ∑ label, fitted_label_matrix point label ^ 2
    ∑ point, amplification_at point = Fintype.card Features := by
```

**Idea of the proof.** The matrix `H = A (AᵀA)⁻¹ Aᵀ` turns the labels into the fitted
labels. Fitting twice is fitting once (`H H = H`), and `H` is symmetric, so the sum of the
squares of its entries is its trace. The trace of `H` is the trace of `(AᵀA)⁻¹ AᵀA`, the
identity on `p` features: `p`.

### Theorem 5 (each feature lets in one share of the noise)

> So at the training inputs the noise part of the error is `σ² × p / n` on average: each
> feature lets in `σ² / n` (**proved**).

```lean
theorem at_the_training_inputs_each_feature_lets_in_one_share_of_the_noise
    [Nonempty Points]
    (feature_matrix : Matrix Points Features ℝ)
    (features_are_independent : IsUnit (feature_matrixᵀ * feature_matrix).det)
    (noise_variance : ℝ) :
    let fitted_label_matrix := GET_FITTED_LABEL_MATRIX feature_matrix
    let point_count : ℝ := Fintype.card Points
    let feature_count : ℝ := Fintype.card Features
    let mean_noise_part :=
      (∑ point, noise_variance * ∑ label, fitted_label_matrix point label ^ 2) / point_count
    mean_noise_part = noise_variance * (feature_count / point_count) := by
```

At the training inputs, then, a feature is worth adding exactly when it removes more clean
error than `σ² / n`, and there is no peak: the cost per feature is the same all the way to
the threshold. (**Recalled:** this count is behind Mallows' Cp statistic of 1973.) The peak
belongs to new inputs, where the amplification is not `p / n` but grows without limit
towards the threshold ([the noise page](noise-on-double-descent.md), Section 6).

**Example (by hand).** Two points, one feature with values 3 and 4. Then
`H = [[9, 12], [12, 16]] / 25`. The sum of the squares of its entries is
`(81 + 144 + 144 + 256) / 625 = 1`: one feature, one share.

## 5. A stated model in which "half way" is a theorem

To say where the balance falls at new inputs, a model of the features is needed. Take the
standard one.

**The Gaussian-features model.** Every feature of every input is an independent standard
normal number. The label is a weighted sum of all the features plus noise of variance `σ²`.
The model fits the first `p` features by least squares on `n` points. The signal on the
features left out has total energy `T(p)`, the **unexplained** energy. Then the expected
squared error at a fresh input (counting that input's own noise) is

`(T(p) + σ²) × (n − 1) / (n − p − 1)`

(**recalled**: the mean of an inverse Wishart matrix, a classical result; Belkin, Hsu and Xu
2019 use this form to study double descent. The notebook checks it by simulation.)

*In words:* the features left out are independent of the ones used, so their signal acts as
more noise. The total noise `T(p) + σ²` is then amplified by `1 + p / (n − p − 1)`.

In Lean this formula is the definition of the model's risk:

```lean
noncomputable def GET_GAUSSIAN_FEATURES_RISK
    (unexplained noise_variance point_count feature_count : ℝ) : ℝ :=
  (unexplained + noise_variance) * (point_count - 1) / (point_count - feature_count - 1)
```

### Theorem 6 (the rule for one more feature)

> One more feature lowers the risk exactly when its energy is more than
> `(T(p) + σ²) / (n − p − 1)`: everything the model cannot explain now, divided by the
> points left over (**proved** from the formula).

```lean
theorem next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
    {unexplained next_energy noise_variance point_count feature_count : ℝ}
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count) :
    let points_left := point_count - feature_count - 1
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance point_count
        (feature_count + 1)
    risk_with_one_more < risk_now ↔ (unexplained + noise_variance) / points_left < next_energy := by
```

**Idea of the proof.** Write the two risks, cross-multiply, and cancel.

This is Theorem 3 made concrete. The right-hand side rises towards the threshold for two
reasons: fewer points are left over, and (relative to the energies still to come) more is
unexplained.

### Theorem 7 (energy falling as one over the square: half way)

> No label noise, and the unexplained energy after `p` features is `C / (p + 1)`, so feature
> `j` carries `C / (j (j + 1))`, about `C / j²`. Then one more feature helps exactly while
> `2p + 3 < n`. The best model has about half as many features as points (**proved** from
> the formula).

```lean
theorem with_energy_falling_as_one_over_the_square_the_best_model_is_half_way
    {signal_scale point_count feature_count : ℝ}
    (signal_scale_is_positive : 0 < signal_scale)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count) :
    let unexplained_after : ℝ → ℝ := fun count => signal_scale / (count + 1)
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK (unexplained_after feature_count) 0 point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK (unexplained_after (feature_count + 1)) 0 point_count
        (feature_count + 1)
    risk_with_one_more < risk_now ↔ 2 * feature_count + 3 < point_count := by
```

**Idea of the proof.** By Theorem 6 the next feature helps when
`C / ((p + 1)(p + 2)) > C / ((p + 1)(n − p − 1))`, that is when `p + 2 < n − p − 1`.

**Example (by hand).** `n = 11` points, `C = 1`.

| features now | unexplained | noise per point left | energy of the next feature | one more helps? |
|---|---|---|---|---|
| 3 | 1/4 | (1/4) / 7 = 0.036 | 1/20 = 0.050 | yes (`9 < 11`) |
| 4 | 1/5 | (1/5) / 6 = 0.033 | 1/30 = 0.033 | no, a tie (`11 < 11` fails) |
| 5 | 1/6 | (1/6) / 5 = 0.033 | 1/42 = 0.024 | no |

The best model has 4 features (5 ties with it), and the threshold is at 11.

![Bars for the energy of the next feature and two curves for the noise per point left, with and without label noise, against the number of features for 40 points. The bars are above the curve until about half way to the threshold; label noise lifts the curve and moves the crossing left.](../../figures/sides-balance-diagram.png)

### Theorem 8 (label noise moves the best model to the left)

> If one more feature helps when the labels are noisy, it also helps when they are clean
> (**proved** from the formula). So the best model with noise has no more features than the
> best model without.

```lean
theorem label_noise_never_moves_the_best_model_to_the_right
    {unexplained next_energy noise_variance point_count feature_count : ℝ}
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (helps_with_noise :
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance point_count
          (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count feature_count) :
    GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) 0 point_count (feature_count + 1)
      < GET_GAUSSIAN_FEATURES_RISK unexplained 0 point_count feature_count := by
```

### Theorem 9 (half way is where the noise starts to be amplified)

> In this model the amplification is `p / (n − p − 1)`. It is above 1 exactly when
> `2p > n − 1`: past half way, the noise arrives at a new input larger than it was on the
> labels; before half way, smaller (**proved** from the formula).

```lean
theorem in_the_gaussian_model_noise_is_amplified_exactly_past_half_way
    {point_count feature_count : ℝ}
    (room_for_the_fit : 1 < point_count - feature_count) :
    let amplification := feature_count / (point_count - feature_count - 1)
    1 < amplification ↔ point_count - 1 < 2 * feature_count := by
```

### Why one over the square, and what other spectra give

- **Other rates of decay** (**argued**, replacing sums by integrals). If the energy on
  feature `j` falls like `1 / j^a` with `a > 1`, the same calculation without noise puts the
  best model at the fraction `1 − 1/a` of the way to the threshold: a third of the way for
  `a = 1.5`, half way for `a = 2`, two thirds for `a = 3`. Faster decay means the unexplained
  rest is small sooner, so less is amplified and the model can go further.
- **Why `a = 2` is the case in the repository's experiments** (**recalled**, and **measured**
  in Section 6). The features are waves of period 2, and the target `0.8 sin(1.5π x)` does
  not repeat with period 2: continued periodically it has a jump. The wave amplitudes of a
  function with a jump fall like `1/k`, so its energies fall like `1/k²`.
- **A target made of exactly `k` equal features** gives a different answer: every feature up
  to `k` helps or none does, so the best model has `k` features wherever `k` is (from
  Theorem 6, **argued**). "Half way" is a statement about targets whose energy trails off,
  not about every target.

> **Key takeaway.** The author's "about half way" is exact in the textbook model for a
> signal whose energy trails off like one over the square. It is the place where the model
> starts to amplify instead of damp, and where the next feature's energy meets the noise per
> point left. Section 6 measures where it is for the waves: earlier, at about a third.

## 6. Measured

The [notebook](../../../experiments/connections/double_descent_sides.ipynb) has five
experiments. The predictions were written before the run and are in the notebook word for
word, with what I had already seen when I wrote them (the sweep of the noise notebook for
one draw of 20 inputs, and a scratch simulation of the Gaussian model). Of the 8 that could
fail as predictions, 7 held and 1 failed. The check of the recalled formula held, and the 4
checks of proved statements passed (they can only fail on a bug). I recomputed the first
two rows of the table of "The waves" with my own code and another seed: same minimiser at
20 points, 15 instead of 13 at 40 points (the minimum is flat there).

### The Gaussian model does what the formula says

![The simulated mean risk in the Gaussian-features model for 40 points, with and without label noise, on top of the formula, against the number of features. Both curves fall, turn near 18 features and rise; the one with noise turns a little earlier.](../../figures/sides-gaussian-model.png)

- **The recalled formula holds in simulation:** for 40 points, 30 feature counts and two
  noise levels, the mean of 2,000 simulated risks is within 2.1 standard errors of it.
- **The best model is half way:** with clean labels the simulated minimum is at 9, 19 and 39
  features for 20, 40 and 80 points; Theorem 7 gives 8.5, 18.5 and 38.5.
- **Noise moves it left:** with noise variance 0.01 the minimum is at 8, 17 and 33.

### The waves: about a third of the way

![Three panels for 20, 40 and 80 random points: the median test error over 300 draws of the inputs against the share of the points used as features, with clean labels and with noise 0.2, and a dotted line at half way. The clean curve is lowest at about a third of the way, the noisy one earlier, and both rise steeply past half way.](../../figures/sides-best-on-the-left.png)

Waves as features, the target `0.8 sin(1.5π x)`, inputs drawn uniformly, 300 draws for each
number of points. At each feature count the median over the draws; then the count with the
smallest median (**measured**).

| points `n` | best model, clean labels | as a share of `n` | best model, noise 0.2 | as a share of `n` | amplification first above 1 |
|---|---|---|---|---|---|
| 20 | 7 | 0.35 | 7 | 0.35 | at 10 features (0.50) |
| 40 | 13 | 0.33 | 11 | 0.28 | at 18 (0.45) |
| 80 | 25 | 0.31 | 17 | 0.21 | at 32 (0.40) |

- **The best model is before half way** (prediction S2a, **held**: between 0.30 and 0.55 of
  `n`; the numbers are at the low end of that window). The author's eyeballed "about half
  way" is about a third here.
- **The best count is odd every time** (S2b, **held**). The target is an odd function, so
  on average only the sines carry its energy, and an odd count ends on a sine.
- **Noise moves the best model left** (S2c, **held**), as Theorem 8 says for the Gaussian
  model: from 25 to 17 features at 80 points.
- **The share does not rise with more points** (S2e, **held**: 0.35, 0.33, 0.31). With my
  other seed the 40-point value was 0.375, so this trend is within the wobble of a flat
  minimum.
- **The amplification passes 1 at 0.50, 0.45 and 0.40 of the way** (S2d, **held**, at the
  edge of its window for 20 points). In the Gaussian model it does so at half way
  (Theorem 9).
- **From one draw to the next the best count varies:** it lies between 0.30 and 0.55 of `n`
  in 50%, 63% and 68% of the draws.

### The target's energy does fall like one over the square

![The unexplained energy of the target after p waves against p + 1 on log-log axes, with a line of slope minus one. The points follow the line.](../../figures/sides-target-energy.png)

The unexplained energy of the target after `p` waves, fitted on a dense grid, falls with
slope −1.1 against `p + 1` on log-log axes (S3a, **held**: between −1.3 and −0.7). The
model of Theorem 7 has slope −1. So the energy is as the theorem assumes, and by the
argument of Section 5 the Gaussian model would put the best model at about 0.52 of the way.
The waves put it at about a third. **The model's rule does not carry over to waves at
random inputs in numbers.** Why is **open**; what differs is known: the waves are not
independent of each other at random inputs, and their error rises much faster past half way
than the model's (compare the two figures above).

### Left against right, over 300 draws

`n = 20`, noise 0.2, the best left model of each draw against the model with 513 features
(**measured**).

| family | best left wins | right wins | median error, left | median error, right | median crossing variance |
|---|---|---|---|---|---|
| waves at height 1 | 100% | 0% | 0.089 | 0.311 | 0.50 (in 291 draws) |
| waves scaled by `1/k` | 45% | 55% | 0.089 | 0.078 | 0.094 (in 203 draws) |

- **Waves at height 1: the left side wins in every draw** (S4b, **held**: more than 90%).
- **Waves scaled by `1/k`: close to even. This prediction failed** (S4a: the right model
  wins in more than 60% of the draws; it does in 55%). The one draw I had seen (the examples
  of Section 2, where the right model wins clearly) was not typical. Note that the left
  model here is the best of 19, chosen in hindsight for each draw; the right model is one
  fixed size.
- **The crossing rule agrees with the direct comparison in all 600 cases** (a check of
  Theorems 1 and 2). For the `1/k` waves: in 190 draws the right model amplifies more and
  there is a crossing; in 65 the left model is cleaner and amplifies no more; in 32 the
  right model is; in 13 the left model amplifies more.

So the answer to "is it worth going beyond the wall" for these waves: with features at
height 1, no; with features scaled by `1/k`, about as often as not at this noise level, and
more often the smaller the noise is (the right model is usually the cleaner one, and the
cleaner model wins below the crossing).

### One share per feature

For 5 draws of 20 inputs and 1 to 18 features, the amplification summed over the training
inputs equals the feature count to 12 digits (a check of Theorem 4).

## 7. Two inputs: the egg carton

The proposal asks for the same with two inputs, where the target is an **egg carton**: a
product of a wave in each input, here `0.8 sin(1.5π x₁) sin(1.5π x₂)`. The features are
products of one wave in `x₁` and one in `x₂`, taken in the order of `k₁² + k₂²`.

Sections 2 to 4 do not change: they never used the number of inputs. The lines in the
noise variance (Theorems 1 and 2), the balance (Theorem 3) and one share of the noise per
feature (Theorems 4 and 5) hold as they stand. What changes is **how fast the target's
unexplained part falls** as features are added, and with it where the best model on the
left is.

![Two panels. One input: 25 features are the constant and a cosine and a sine for each frequency up to 12, drawn as dots along a line. Two inputs: the frequency pairs (k1, k2) drawn as a grid; the first 25 product features fill only the pairs inside a quarter circle of radius about 2. The same number of features reaches a much lower frequency with two inputs.](../../figures/sides-egg-carton-reach-diagram.png)

**Why it falls more slowly** (**argued**). With one input, `p` features reach frequency
`p / 2`. With two inputs, the pairs up to frequency `K` number about `K²` times a constant,
so `p` features reach only about `√p`. A target with a jump at the edge of the square has
energy about `1 / (k₁² k₂²)` on the pair `(k₁, k₂)`. What is left beyond radius `K` is
mostly the pairs next to the axes, and adds up to about `1 / K`. So the unexplained part
falls as about `1 / p` with one input and as about `1 / √p` with two.

### Theorems 10 and 11 (the speed of the tail sets the best model)

In the Gaussian-features model of Section 5, let the unexplained part fall like
`1 / p^b` (the energy on feature `j` then falls like `1 / j^a` with `a = b + 1`, the `a` of
Section 5).

> If the tail falls no faster than that over a step, and `b × (points left after the
> step) ≤ p + 1`, one more feature does not lower the risk. If it falls at least that fast,
> there is no label noise, and `(b + 1) p + 2b + 1 < b n`, one more feature lowers the
> risk. Together: the best model on the left has about `b / (b + 1)` of the points as
> features (**proved**, each direction under its hypothesis on the tail).

```lean
theorem slowly_falling_tail_stops_the_best_model_early
    {unexplained_now unexplained_with_one_more noise_variance : ℝ}
    {point_count feature_count falling_power : ℝ}
    (unexplained_with_one_more_is_not_negative : 0 ≤ unexplained_with_one_more)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count)
    (tail_falls_slowly :
      unexplained_now
        ≤ unexplained_with_one_more * (1 + falling_power / (feature_count + 1)))
    (past_the_best_share :
      falling_power * (point_count - feature_count - 2) ≤ feature_count + 1) :
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_now noise_variance point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_with_one_more noise_variance point_count
        (feature_count + 1)
    risk_now ≤ risk_with_one_more := by
```

```lean
theorem quickly_falling_tail_keeps_the_next_feature_worth_adding
    {unexplained_now unexplained_with_one_more : ℝ}
    {point_count feature_count falling_power : ℝ}
    (unexplained_with_one_more_is_positive : 0 < unexplained_with_one_more)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count)
    (tail_falls_quickly :
      unexplained_with_one_more * (1 + falling_power / (feature_count + 1))
        ≤ unexplained_now)
    (before_the_best_share :
      (falling_power + 1) * feature_count + 2 * falling_power + 1
        < falling_power * point_count) :
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_now 0 point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_with_one_more 0 point_count (feature_count + 1)
    risk_with_one_more < risk_now := by
```

**Idea of the proof.** By Theorem 6 a feature helps when the tail falls by more than one
share of the points left: `T(p + 1) (n − p − 1) < T(p) (n − p − 2)`. A tail `1 / p^b` falls
by the factor `1 + b / (p + 1)` over a step, to first order. Setting that against
`1 + 1 / (n − p − 2)` gives `b (n − p − 2)` against `p + 1`.

For `b = 1` the second theorem's condition is `2p + 3 < n`: Theorem 7 again.

### Theorem 12 (a power tail with exponent at most one is slow)

> The tail `C / (p + 1)^b` with `0 ≤ b ≤ 1` meets the hypothesis of Theorem 10 at every
> count (**proved**; Bernoulli's inequality for real exponents).

```lean
theorem power_tail_with_exponent_at_most_one_falls_slowly
    {signal_scale feature_count falling_power : ℝ}
    (signal_scale_is_not_negative : 0 ≤ signal_scale)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (falling_power_is_not_negative : 0 ≤ falling_power)
    (falling_power_is_at_most_one : falling_power ≤ 1) :
    let unexplained_after : ℝ → ℝ := fun count => signal_scale / (count + 1) ^ falling_power
    unexplained_after feature_count
      ≤ unexplained_after (feature_count + 1) * (1 + falling_power / (feature_count + 1)) := by
```

**Example (by hand).** `n = 80` points.

| tail | `b` | best share `b / (b + 1)` | best feature count, about |
|---|---|---|---|
| one input, target with a jump: `1 / p` | 1 | 1/2 | 39 (one more helps while `2p + 3 < 80`) |
| egg carton with a jump: `1 / √p` | 1/2 | 1/3 | at most 26 (`0.5 × (78 − p) ≤ p + 1` from `p = 26` on) |
| a smoother target: `1 / p²` | 2 | 2/3 | at least 52 (one more helps while `3p + 5 < 160`) |

So with the same kind of target, **two inputs move the best model on the left further
left**: to about a third of the points in the model, against half with one input. The
left side has less to offer, and the question "is it worth going beyond the wall" tilts
towards yes.

### Measured (one run, fixed seeds)

The items were written before the run in
[`PREDICTIONS-sides-egg-carton.md`](../../../experiments/connections/PREDICTIONS-sides-egg-carton.md);
the notebook is
[`double_descent_sides_egg_carton.ipynb`](../../../experiments/connections/double_descent_sides_egg_carton.ipynb).
8 of 10 items held and **2 predictions failed** (**measured**). A second reader recomputed the
main numbers with a separate script and seed: the same slopes and best shares, and the right side
winning in 89% and 26% of 100 draws against the notebook's 86.5% and 26.5% of 200.

![The share of the target not explained by the first p features, on log axes. One input falls with slope about minus 0.92; the egg carton stays flat for about the first 20 features and then falls with slope about minus 0.50.](../../figures/sides-egg-carton-tail.png)

- **The tail.** Slope −0.50 for the egg carton and −0.92 for one input (both predicted). The
  first 20 features explain 20% of the egg carton and 96% of the one-input target.
- **The best model on the left** with the measured tails in the Gaussian formula: 0.31 and 0.28 of
  the points at `n` = 80 and 160 for the egg carton, 0.49 and 0.48 for one input. For the waves
  themselves (200 draws, no noise): 0.33 and 0.33 for the egg carton, below one input in every case.
- **Failed: the egg carton at 40 points.** We predicted a best share between 0.20 and 0.45. It
  is 0.025: the best left model is the constant alone, because the tail is still flat where 40
  points end. **Failed too:** the waves' best share was predicted to be at most 0.30, and is 0.33
  at 80 and 160 points.
- **Which side wins** (`n = 40`, noise 0.2, 200 draws, the left model chosen in hindsight): the
  right side wins in 86.5% of the draws with two inputs and 26.5% with one. Median test errors:
  0.162 (best left) against 0.143 (right) for the egg carton, 0.041 against 0.050 for one input.

![Two panels for 80 points: the Gaussian-features risk with the measured tails, and the median test error of the wave models, against features per point. The egg carton's lowest point is at about 0.31 in both; one input's is at 0.49 and 0.29.](../../figures/sides-egg-carton-best-left.png)

![Bars: the right side of the peak wins in 26.5% of draws with one input and 86.5% with two; beside them the median test errors of the best left model and the right model.](../../figures/sides-egg-carton-which-side.png)


## Key takeaways

- **Left against right is a comparison of two straight lines** in the noise variance. The
  cleaner model wins at low noise, the less amplifying one at high noise.
- **Both orders occur in the repository:** the left side wins in every draw for waves at
  height 1; for waves scaled by `1/k` the right side wins in 55% of the draws at noise 0.2.
- **The best model on the left** is where the next feature's clean gain meets the noise it
  lets in. At the training inputs that cost is exactly `σ² / n` per feature.
- **Half way** is exact in the Gaussian-features model for energy falling as `1/j²` with
  clean labels. Noise moves the best model left; faster decay moves it right.
- **For the waves** the best left model is at about a third of the way (0.35, 0.33, 0.31 of
  `n` for 20, 40, 80 points), and at 0.35, 0.28, 0.21 with noise 0.2.

## What is not shown

- The Gaussian formula is **recalled** and taken as a definition in Lean. Its proof (the
  mean of an inverse Wishart matrix) is not in the repository.
- Waves at random inputs are not independent Gaussian features. The measurement gives a
  third of the way, not half, and why is **open**.
- The medians are over 300 draws of the inputs for one target and one noise level.
- The fraction `1 − 1/a` for other rates of decay is **proved** only as two one-sided
  statements (Theorems 10 and 11), each under a hypothesis on how the tail falls over one
  step. Theorem 12 supplies that hypothesis for exponents up to one; for larger exponents
  it is not in Lean.
- The right side of the peak in the Gaussian model (its formula past the threshold) is not
  used here.
- For the egg carton the exponent of the tail is **argued** and **measured**, not proved. Three and more inputs were not run.
- Everything is for a fit that is linear in the labels.

## Run it yourself

```bash
cd lean && lake build SquigglyLine.Networks.DoubleDescentSides
jupyter nbconvert --to notebook --execute --inplace experiments/connections/double_descent_sides.ipynb
```
