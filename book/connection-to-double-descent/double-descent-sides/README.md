# The two sides of the double descent peak

**Proofs:** [`DoubleDescentSides.lean`](../double-descent/DoubleDescentSides.lean), on top of [`DoubleDescentNoise.lean`](../double-descent/DoubleDescentNoise.lean).
**Experiments:** [`double_descent_sides.ipynb`](../double-descent/double_descent_sides.ipynb), and for Section 8 [`double_descent_sides_right.ipynb`](double_descent_sides_right.ipynb).

> **Why it matters.** A small model and a large one can both be good, on opposite sides of the peak.
> This page says which to pick and what decides it.
>
> **Where it fits.** The Learning side again, after [Noise on the double descent curve: three
> readings](../noise-on-double-descent/README.md). [Denoising a dataset with double
> descent](../denoising-with-double-descent/README.md) puts the two sides to work.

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

**Prerequisites.** [Noise on the double descent curve](../noise-on-double-descent/README.md), Sections
2 to 4: the *influence*, the *amplification*, and the split
`expected test error = clean error + noise variance × amplification`. The curve itself is
[Double descent, as the travel peak](../double-descent-as-the-travel-peak/README.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in a
notebook), **recollected** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. The question and the short answer

| Question | Answer |
|---|---|
| Is the left side better than the right? | It depends on three numbers, and the theorem says how. Each model has a clean error and an amplification. The left model is better exactly when the noise variance is on the right side of one crossing level (**proved**, Theorems 1 and 2). |
| In our experiments? | Both happen (**measured**, 300 draws of 20 inputs, noise 0.2). With every wave at height 1 the best left model wins in every draw. With waves scaled by `1/k` it is close to even: the right model wins in 55% of the draws. |
| Where on the left is the best model? | Where the next feature's clean gain falls below the noise it lets in (**proved**, Theorem 3). |
| Is that half way? | In the Gaussian-features model, exactly half way when the signal energy on feature `j` falls like `1/j²` and the labels are clean; label noise moves it left (**proved** from a recollected formula, Theorems 6 to 8). The repository's target has that `1/j²` energy on the waves (**measured**). But waves at random inputs are not Gaussian features: there the best model is at about a third of the way with clean labels, and further left with noise (**measured**). |

## 2. Left against right: two straight lines

Take one model on the left of the peak and one on the right. By the split, each has an
expected test error of the form `clean + σ² × amplification`. Against the noise variance
`σ²` that is a straight line: it starts at the clean error and rises with slope equal to the
amplification.

![Two panels, one per family of waves, for one draw of 20 inputs: the expected test error of the best left model and of the right model with 513 features against the noise variance, two straight lines each. For the 1/k waves the two lines start close together and the left model's line stays below: no crossing in this draw. For the waves at height 1 the right model's line starts higher and is almost flat, and the left model's line crosses it at a noise variance of 0.40.](../double-descent/sides-left-against-right.png)

### Theorem 1 (the crossing level)

> If the right model amplifies more than the left one, the left model has the smaller
> expected error exactly when the noise variance is above
> `(left clean − right clean) / (right amplification − left amplification)` (**proved**).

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

**Idea of the proof.** Two lines. Subtract one from the other and solve for `σ²`.

The theorem has no preferred side: swap the two names and it says when the right model is
better. In one sentence for both: **the cleaner model wins below the crossing level, the
model that amplifies less wins above it.**

### Theorem 2 (no crossing)

> If one model is cleaner and also amplifies no more, it is better at every noise level
> (**proved**).

```lean
theorem with_no_more_amplification_on_the_right_the_noise_never_makes_the_left_better
    {left_clean left_amplification right_clean right_amplification
        noise_variance : ℝ}
    (right_is_cleaner : right_clean < left_clean)
    (right_amplifies_no_more : right_amplification ≤ left_amplification)
    (noise_variance_is_not_negative : 0 ≤ noise_variance) :
    let left_error  := left_clean + noise_variance * left_amplification
    let right_error := right_clean + noise_variance * right_amplification
    right_error < left_error := by
```

### Examples (by hand, with measured numbers)

The numbers are from the [noise notebook](../double-descent/noise_on_double_descent.ipynb):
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
      clean_error (best_count + 1) + noise_variance * amplification
          (best_count + 1)
        ≤ clean_error best_count + noise_variance * amplification best_count)
    (no_worse_than_one_more :
      clean_error (best_count + 1) + noise_variance * amplification
          (best_count + 1)
        ≤ clean_error (best_count + 2) + noise_variance * amplification
            (best_count + 2)) :
    let last_clean_gain    :=
        clean_error best_count - clean_error (best_count + 1)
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
the threshold. (**Recollected:** this count is behind Mallows' Cp statistic of 1973.) The peak
belongs to new inputs, where the amplification is not `p / n` but grows without limit
towards the threshold ([the noise page](../noise-on-double-descent/README.md), Section 6).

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

(**recollected**: the mean of an inverse Wishart matrix, a classical result; Belkin, Hsu and Xu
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

![Bars for the energy of the next feature and two curves for the noise per point left, with and without label noise, against the number of features for 40 points. The bars are above the curve until about half way to the threshold; label noise lifts the curve and moves the crossing left.](../double-descent/sides-balance-diagram.png)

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
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance
          point_count
          (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count
            feature_count) :
    GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) 0 point_count
        (feature_count + 1)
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
- **Why `a = 2` is the case in the repository's experiments** (**recollected**, and **measured**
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

The [notebook](../double-descent/double_descent_sides.ipynb) has five
experiments. The predictions were written before the run and are in the notebook word for
word, with what I had already seen when I wrote them (the sweep of the noise notebook for
one draw of 20 inputs, and a scratch simulation of the Gaussian model). Of the 8 that could
fail as predictions, 7 held and 1 failed. The check of the recollected formula held, and the 4
checks of proved statements passed (they can only fail on a bug). I recomputed the first
two rows of the table of "The waves" with my own code and another seed: same minimiser at
20 points, 15 instead of 13 at 40 points (the minimum is flat there).

### The Gaussian model does what the formula says

![The simulated mean risk in the Gaussian-features model for 40 points, with and without label noise, on top of the formula, against the number of features. Both curves fall, turn near 18 features and rise; the one with noise turns a little earlier.](../double-descent/sides-gaussian-model.png)

- **The recollected formula holds in simulation:** for 40 points, 30 feature counts and two
  noise levels, the mean of 2,000 simulated risks is within 2.1 standard errors of it.
- **The best model is half way:** with clean labels the simulated minimum is at 9, 19 and 39
  features for 20, 40 and 80 points; Theorem 7 gives 8.5, 18.5 and 38.5.
- **Noise moves it left:** with noise variance 0.01 the minimum is at 8, 17 and 33.

### The waves: about a third of the way

![Three panels for 20, 40 and 80 random points: the median test error over 300 draws of the inputs against the share of the points used as features, with clean labels and with noise 0.2, and a dotted line at half way. The clean curve is lowest at about a third of the way, the noisy one earlier, and both rise steeply past half way.](../double-descent/sides-best-on-the-left.png)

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

![The unexplained energy of the target after p waves against p + 1 on log-log axes, with a line of slope minus one. The points follow the line.](../double-descent/sides-target-energy.png)

The unexplained energy of the target after `p` waves, fitted on a dense grid, falls with
slope −1.1 against `p + 1` on log-log axes (S3a, **held**: between −1.3 and −0.7). The
model of Theorem 7 has slope −1. So the energy is as the theorem assumes, and by the
argument of Section 5 the Gaussian model would put the best model at about 0.52 of the way.
The waves put it at about a third. **The model's rule does not carry over to waves at
random inputs in numbers.** The next section looks for the reason.

### Why a third and not half

A second notebook takes the two differences apart
([`why_a_third.ipynb`](why_a_third.ipynb), [predictions](PREDICTIONS-why-a-third.md) written
before each run; one seed, 300 draws per number of points, clean labels, medians; all **measured**).

| features | n = 20 | n = 40 | n = 80 |
|---|---|---|---|
| waves at random inputs | 0.45 | 0.33 | 0.34 |
| Gaussian features with the waves' energies | 0.55 | 0.48 | 0.46 |
| waves at evenly spaced inputs | 0.65 | 0.58 | 0.56 |
| waves, one random input in each of n cells | | 0.63 | 0.69 |

(The best count as a share of the points.)

![Three panels for 20, 40 and 80 points: median test error against features as a share of the points, for waves at random inputs, Gaussian features with the same energies, and waves at evenly spaced inputs. The waves at random inputs turn up first.](sides-why-a-third.png)

- **The energies are not the reason.** Gaussian features that leave out exactly the energy the
  waves leave out put the best model near half way (W2, **held**).
- **The random inputs are.** The same waves put it past half way when the inputs are spread
  evenly, and also when they are random but one to a cell, so that no hole is longer than two
  cells (W6, **held**). So the waves stop early because uniform random inputs leave long holes,
  where a fast wave is not held down (**argued** from these interventions). That least squares
  on waves at random points needs about a logarithm times more points than waves is a known
  result (**recollected**: Cohen, Davenport and Leviatan, 2013).
- **Four predictions failed.** At 20 points the share of the waves at random inputs was 0.45,
  outside 0.25 to 0.40 (W1): the minimum is flat, so its place is likely to move with the seed (**argued**; one seed). Evenly spaced inputs
  were predicted to reach above 0.6 and reached 0.56 at 80 points (W3). At half way the waves
  amplify the left-out energy 2.9 and 3.9 times at 40 and 80 points against 1.9 and 2.0 for
  Gaussian features, not the predicted three times the Gaussian factor (W4). The longest hole
  of a draw explains only part of its error (rank correlation 0.56 and 0.54, predicted above
  0.6, W5).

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

![Two panels. One input: 25 features are the constant and a cosine and a sine for each frequency up to 12, drawn as dots along a line. Two inputs: the frequency pairs (k1, k2) drawn as a grid; the first 25 product features fill only the pairs inside a quarter circle of radius about 2. The same number of features reaches a much lower frequency with two inputs.](../double-descent/sides-egg-carton-reach-diagram.png)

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
    let unexplained_after : ℝ → ℝ :=
        fun count => signal_scale / (count + 1) ^ falling_power
    unexplained_after feature_count
      ≤ unexplained_after (feature_count + 1)
          * (1 + falling_power / (feature_count + 1)) := by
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
[`PREDICTIONS-sides-egg-carton.md`](../double-descent/PREDICTIONS-sides-egg-carton.md);
the notebook is
[`double_descent_sides_egg_carton.ipynb`](../double-descent/double_descent_sides_egg_carton.ipynb).
8 of 10 items held and **2 predictions failed** (**measured**). A second reader recomputed the
main numbers with a separate script and seed: the same slopes and best shares, and the right side
winning in 89% and 26% of 100 draws against the notebook's 86.5% and 26.5% of 200.

![The share of the target not explained by the first p features, on log axes. One input falls with slope about minus 0.92; the egg carton stays flat for about the first 20 features and then falls with slope about minus 0.50.](../double-descent/sides-egg-carton-tail.png)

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

![Two panels for 80 points: the Gaussian-features risk with the measured tails, and the median test error of the wave models, against features per point. The egg carton's lowest point is at about 0.31 in both; one input's is at 0.49 and 0.29.](../double-descent/sides-egg-carton-best-left.png)

![Bars: the right side of the peak wins in 26.5% of draws with one input and 86.5% with two; beside them the median test errors of the best left model and the right model.](../double-descent/sides-egg-carton-which-side.png)


## 8. The right side of the peak, in the Gaussian model

Sections 5 and 6 used the Gaussian-features model on the left of the peak only. The same
model has a formula on the right, for the fit with the **smallest weights** among those that
pass through every label (the *minimum-norm interpolant*, also called ridgeless least
squares). With `p > n + 1` features in the model, signal energy `S` on those features
(**explained**) and `T` on the features left out (**unexplained**), the expected squared
error at a fresh input is

`S × (1 − n/p) + (T + σ²) × (p − 1) / (p − n − 1)`

(**recollected**: Belkin, Hsu and Xu 2020 [@belkin2020twomodels], Theorem 1. It is a definition in Lean, not proved
there. The notebook checks it by simulation, below.)

```lean
noncomputable def GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
    (explained unexplained noise_variance point_count feature_count : ℝ) : ℝ :=
```

*In words.* The fit can only move the weights inside the span of the `n` training inputs,
which is `n` of the `p` directions. So it recovers the share `n/p` of the signal on its
features and leaves `1 − n/p` of it out of reach. Everything it cannot explain, `T + σ²`, is
let in with the factor `n / (p − n − 1)`, which is huge just past the peak and falls as
features are added. The two shares move in opposite directions:

![Two curves against the number of features p in the model, from 42 to 400, for 40 points, on log scales. The share of the signal kept out of reach, 1 − n/p, rises from 0.05 towards 1. The share of everything unexplained that is let in, n/(p − n − 1), falls from 40 to 0.11. They cross near p = 105.](sides-right-two-shares-diagram.png)

*The two shares of the formula for 40 points, drawn from the formula. More features lose
more of the signal and let less of the rest in.*

The theorems below are all read off this formula. The one that uses the most of the others
comes first.

### Theorem 13 (a target that fits in half the points is best learned on the left)

> Suppose the whole signal sits on at most half as many features as there are points, and
> the signal energy is above the noise variance. Then the left model with those features
> beats every model on the right of the peak, however many features that model has and
> whichever part of the signal they carry (**proved** from the two recollected formulas).

```lean
theorem target_that_fits_in_half_the_points_is_best_learned_on_the_left_when_signal_is_above_noise
    {signal explained unexplained noise_variance : ℝ}
    {point_count left_feature_count right_feature_count : ℝ}
    (explained_is_not_negative : 0 ≤ explained)
    (unexplained_is_not_negative : 0 ≤ unexplained)
    (the_two_parts_are_the_signal : explained + unexplained = signal)
    (noise_variance_is_positive : 0 < noise_variance)
    (signal_is_above_noise : noise_variance < signal)
    (at_most_half_the_points : 2 * left_feature_count + 1 ≤ point_count)
    (more_than_one_point : 1 < point_count)
    (past_the_peak : point_count + 1 < right_feature_count) :
    let left_risk :=
      GET_GAUSSIAN_FEATURES_RISK 0 noise_variance point_count left_feature_count
    let right_risk :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        right_feature_count
    left_risk < right_risk := by
```

**Idea of the proof.** The left model explains everything, so its error is the noise times
`(n − 1) / (n − p − 1)`, and with `p` at most half of `n` that factor is at most 2: the error
is at most `2σ²`. The right model's error is above its kept signal plus the rest over the
kept share (the step behind Theorem 16). That bound is lowest when the right model's
features carry all the signal, and then it is at least `2 √(signal × σ²)`, which is above
`2σ²` because the signal is above the noise.

**Example (by hand).** 40 points, signal 1 on the first ten features, noise variance 0.25.
Left, 10 features: `0.25 × 39/29 = 0.34`. Right, with 80 features of which 70 are empty:
`1 × (1 − 40/80) + 0.25 × 79/39 = 0.50 + 0.51 = 1.01`. With 120: `0.67 + 0.38 = 1.04`. No
number of features on the right gets below `2 √(1 × 0.25) = 1`.

*So for a target the small model can already hold, going past the peak is a loss, however
far.* The waves at height 1 in Section 6 behave this way (**measured** there: the left side
wins in every draw), though waves at random inputs are not Gaussian features.

### Theorem 14 (equally weak features: when going past the peak is worth it)

> Let the signal be spread equally over `D` features, with `D` at least `n − 1`.
> 1. No model on the left beats predicting zero.
> 2. Past the peak every added feature helps, so the best model on the right has all `D`.
> 3. The model with all `D` features beats predicting zero exactly when the signal per
>    feature is above the noise per spare feature: `σ² / (D − n − 1) < S / D`
>
> (**proved** from the recollected formulas).

```lean
theorem with_equally_weak_features_all_of_them_beat_predicting_zero_exactly_when_signal_per_feature_is_above_noise_per_spare_feature
    {signal noise_variance point_count all_feature_count : ℝ}
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < all_feature_count) :
    let risk_with_all_features :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK signal 0 noise_variance point_count
        all_feature_count
    let risk_of_predicting_zero := signal + noise_variance
    risk_with_all_features < risk_of_predicting_zero
      ↔ noise_variance / (all_feature_count - point_count - 1) < signal / all_feature_count := by
```

```lean
theorem with_equally_weak_features_every_feature_added_past_the_peak_helps
    {signal noise_variance point_count feature_count all_feature_count : ℝ}
    (signal_is_positive : 0 < signal)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count)
    (not_the_last_feature : feature_count + 1 ≤ all_feature_count) :
    let risk_with : ℝ → ℝ := fun count =>
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
          (signal * (count / all_feature_count))
        (signal * (1 - count / all_feature_count))
            noise_variance point_count count
    risk_with (feature_count + 1) < risk_with feature_count := by
```

```lean
theorem with_equally_weak_features_no_model_on_the_left_beats_predicting_zero
    {signal noise_variance point_count feature_count all_feature_count : ℝ}
    (signal_is_not_negative : 0 ≤ signal)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (before_the_peak : feature_count + 1 < point_count)
    (at_least_as_many_features_as_points : point_count - 1
        ≤ all_feature_count) :
    let unexplained := signal * (1 - feature_count / all_feature_count)
    signal + noise_variance
      ≤ GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count
          feature_count := by
```

**Idea of the proof.** On the left, a model with `p` of the `D` features explains the share
`p/D` and pays the factor `(n − 1)/(n − p − 1)` on the rest; with `D ≥ n − 1` the product is
never below 1. On the right, an added feature brings its own share of signal into the model
and damps the rest, and both help. For part 3, write the error with all the features as
"predicting zero, minus the signal recovered, plus the noise let in" (Theorem 17) and
compare the last two.

**Example (by hand).** 40 points, 120 features, signal 1 spread equally. With noise variance
0.25: `1 × (1 − 40/120) + 0.25 × 119/79 = 0.67 + 0.38 = 1.04`, against 1.25 for predicting
zero. Worth it. With noise variance 1.5: `0.67 + 2.26 = 2.93`, against 2.5. Not worth it.
The border is at `σ² = 79/120`, about 0.66.

*This is the opposite case to Theorem 13: a target that no small model can hold. Then the
left side is useless, and the right side is worth it only when the noise is low enough.*

### Theorem 15 (one more feature with no signal)

> Past the peak, adding a feature that carries no signal helps exactly when
> `S / (p (p + 1)) < (T + σ²) / ((p − n − 1)(p − n))`: the signal it puts out of reach is
> less than the noise it damps (**proved**).

```lean
theorem past_the_peak_one_more_empty_feature_helps_exactly_when_it_damps_more_than_it_loses
    {explained unexplained noise_variance point_count feature_count : ℝ}
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count) :
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        (feature_count + 1)
    let signal_lost := explained / (feature_count * (feature_count + 1))
    let noise_damped :=
      (unexplained + noise_variance)
        / ((feature_count - point_count - 1) * (feature_count - point_count))
    risk_with_one_more < risk_now ↔ signal_lost < noise_damped := by
```

**Idea of the proof.** Subtract the formula at `p` from the formula at `p + 1`. The first
term rises by `S n / (p (p + 1))` and the second falls by
`(T + σ²) n / ((p − n − 1)(p − n))`.

**Example (by hand).** 40 points, signal 1 on the first ten features, 46 features in the
model. With noise variance 0.01: signal lost `1/(46 × 47) = 0.00046`, noise damped
`0.01/(5 × 6) = 0.00033`. One more empty feature hurts. With noise variance 1.5 the noise
damped is `1.5/30 = 0.05`, and it helps; it goes on helping at every `p`, because
`(p − 41)(p − 40) < 1.5 p (p + 1)` always.

*Empty features act like a regulariser: they spread the fit over more directions, which
shrinks both the signal and the noise in it.* (**Recollected:** adding features of no signal to
a minimum-norm fit is known to act like ridge regression.)

### Theorem 16 (a floor on the right)

> Past the peak the error is above `2 √(S × (T + σ²))`, whatever the number of features.
> Predicting zero costs `S + T + σ²` (**proved**).

```lean
theorem past_the_peak_the_risk_is_above_twice_the_geometric_mean_of_signal_and_the_rest
    {explained unexplained noise_variance point_count feature_count : ℝ}
    (explained_is_not_negative : 0 ≤ explained)
    (the_rest_is_positive : 0 < unexplained + noise_variance)
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count) :
    2 * Real.sqrt (explained * (unexplained + noise_variance))
      < GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained
          noise_variance
          point_count feature_count := by
```

**Idea of the proof.** The error is above `S k + (T + σ²) / k` for the kept share
`k = 1 − n/p`
(`past_the_peak_the_risk_is_above_kept_signal_plus_the_rest_over_the_kept_share`), and a
number plus a product over that number is at least twice the root of the product.

### Theorem 17 (the formula taken apart)

> Past the peak, the error is the error of predicting zero, minus the signal recovered
> `S × n/p`, plus what is let in, `(T + σ²) × n / (p − n − 1)` (**proved**; it is the formula
> rearranged).

```lean
theorem past_the_peak_the_risk_is_predicting_zero_minus_signal_recovered_plus_noise_let_in
    {explained unexplained noise_variance point_count feature_count : ℝ}
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count) :
    let risk_of_predicting_zero := explained + unexplained + noise_variance
    let signal_recovered := explained * (point_count / feature_count)
    let noise_let_in :=
      (unexplained + noise_variance) * (point_count / (feature_count - point_count - 1))
    GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        feature_count
      = risk_of_predicting_zero - signal_recovered + noise_let_in := by
```

### Measured: the recollected formula, and the three cases

[`double_descent_sides_right.ipynb`](double_descent_sides_right.ipynb):
40 points, 120 features in all, signal energy 1, 4000 draws of the inputs and the noise for
every setting, one seed. The six items were written before the run
([`PREDICTIONS-sides-right-of-the-peak.md`](PREDICTIONS-sides-right-of-the-peak.md))
and all six held.

![Two panels of mean test error against the number of features, on a log scale, with a dotted line at 40 features. Left panel, equal energy on every feature: the error rises to the peak from the left and falls all the way to 120 features on the right, for noise variance 0 and 0.25. Right panel, energy falling as one over j squared: the lowest error is on the left near 20 features; on the right the error falls from the peak, and with no noise it rises again after 46 features. Measured points lie on the lines of the formulas.](sides-right-formula-check.png)

*Both recollected formulas against 4000 draws. Points are measured means with their standard
errors, lines are the formulas.*

- **The recollected formula holds in simulation** (a check, not a proof): at all 32 points on the
  right from 46 to 120 features the mean is within the margin set before the run (4 standard
  errors or 3%), and the largest gap is half the margin. The left formula holds at its 20
  points too. With the `− 1` dropped from `p − n − 1` the same check rejects 15 of the 32
  points, so it can fail.
- **Theorem 13** (signal on the first ten features, noise variance 0.25): the left model with
  10 features has mean error 0.337. The best on the right is 1.004, at 80 features. The floor
  of Theorem 16 is 1.
- **Theorem 14** (equal energies): the mean falls at every step from 46 to 120 features. With
  all 120 it is 1.045 against 1.25 for predicting zero at noise variance 0.25, and 2.928
  against 2.50 at noise variance 1.5, on either side of the border 0.66 as the theorem says.
- **Theorem 15** (signal on the first ten features, the rest empty): at noise variance 1.5
  the mean falls at every step to 120 features. At noise variance 0.01 the lowest point of
  both the measured mean and the formula is at 46 features, and more empty features make it
  worse.

![Two panels, signal on the first ten features only: mean test error against the number of features from 46 to 120. At noise variance 1.5 the error falls all the way. At noise variance 0.01 it is lowest at 46 features and rises after. Measured points lie on the formula's line.](sides-right-empty-features.png)

*Adding features that carry no signal: it helps at high noise and hurts at low noise.
Measured, 4000 draws, one seed.*

A second read with another script and seed (3000 draws) gave the same numbers at seven
points, for example 1.044 ± 0.001 against the formula's 1.043, and 0.335 ± 0.001 against
0.336.

## Key takeaways

- **Left against right is a comparison of two straight lines** in the noise variance. The
  cleaner model wins at low noise, the less amplifying one at high noise.
- **Both orders occur in the repository:** the left side wins in every draw for waves at
  height 1; for waves scaled by `1/k` the right side wins in 55% of the draws at noise 0.2.
- **The best model on the left** is where the next feature's clean gain meets the noise it
  lets in. At the training inputs that cost is exactly `σ² / n` per feature.
- **Half way** is exact in the Gaussian-features model for energy falling as `1/j²` with
  clean labels. Noise moves the best model left; faster decay moves it right.
- **Which side, in the Gaussian model, depends on where the signal sits.** A target that fits
  in half the points is best learned on the left, however large the right model (Theorem 13).
  A signal spread over more features than there are points is out of reach on the left, and
  the right side is worth it exactly when the signal per feature is above the noise per spare
  feature (Theorem 14).
- **Features with no signal act as a regulariser past the peak:** they help when the noise is
  high and hurt when it is low (Theorem 15).
- **For the waves** the best left model is at about a third of the way (0.35, 0.33, 0.31 of
  `n` for 20, 40, 80 points), and at 0.35, 0.28, 0.21 with noise 0.2.

## What is not shown

- The Gaussian formula is **recollected** and taken as a definition in Lean. Its proof (the
  mean of an inverse Wishart matrix) is not in the repository.
- Waves at random inputs are not independent Gaussian features. The measured reason for a
  third rather than half is the holes that random inputs leave; no theorem gives the third.
  What stands in the way: the risk needs the law of the smallest eigenvalues of a random
  trigonometric design matrix, and the repository has no random matrix theory.
- The medians are over 300 draws of the inputs for one target and one noise level.
- The fraction `1 − 1/a` for other rates of decay is **proved** only as two one-sided
  statements (Theorems 10 and 11), each under a hypothesis on how the tail falls over one
  step. Theorem 12 supplies that hypothesis for exponents up to one; for larger exponents
  it is not in Lean.
- The formula on the right of the peak is **recollected** too (Section 8). Its proof is not in the
  repository, and the theorems of Section 8 are about the formula, not about a trained network.
- For the egg carton the exponent of the tail is **argued** and **measured**, not proved. Three and more inputs were not run.
- Everything is for a fit that is linear in the labels.

## Run it yourself

```bash
cd book && lake build «connection-to-double-descent».«double-descent».DoubleDescentSides
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent/double_descent_sides.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/double-descent-sides/double_descent_sides_right.ipynb   # Section 8, about a minute
```

## Our contributions

The failed predictions and the measurements on this page are original; the theorems are consequences of known formulas.

- **Negative result.** The prediction that with waves scaled by 1/k the large model wins in more than 60% of 300 draws failed: it wins in 55%. **failed**.
- **Negative result.** For the egg carton with 40 points the best share of features was predicted to lie between 0.20 and 0.45, and it was 0.025: the best small model is the constant alone. **failed**.
- **New measurement.** For waves at random inputs the best model below the peak uses 0.35, 0.33 and 0.31 of the points for 20, 40 and 80 points (clean labels, medians of 300 draws). **measured**.
- **New proof in Lean.** When one more feature lowers the risk in the Gaussian-features formula; the proofs checked by Lean (for example `next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left`) were written for this book, with the formula itself taken as a definition. **proved**.
- **New measurement.** Gaussian features with the waves' energies put the best model near half way (0.46 to 0.55 of the points), and waves with one random input per cell at 0.63 and 0.69, so the third of the way comes from the holes of uniform random inputs (300 draws). **measured**.
- **Negative result.** Four predictions on the reason for the third failed, among them that the longest hole of a draw ranks its error with correlation above 0.6 (0.56 and 0.54). **failed**.
- **Known.** The risk of least squares with Gaussian features on both sides of the peak (Belkin, Hsu and Xu [@belkin2020twomodels]), and the older question of how many variables to enter in a regression (Breiman and Freedman, 1983).
- **Known.** The leverages of a least-squares fit add up to the number of features, so each feature lets in one share of the noise.

## Bibliography

- [@belkin2020twomodels]
