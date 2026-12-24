# Benign overfitting: fitting the noise without paying for it

**Proofs:** [`JunkFeatures.lean`](JunkFeatures.lean), [`GaussianJunk.lean`](GaussianJunk.lean), [`BenignOverfitting.lean`](../../fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean), [`Pruning.lean`](Pruning.lean).
**Experiments:** [`junk_features.ipynb`](junk_features.ipynb), with the predictions written before the run in [`PREDICTIONS-junk-features.md`](PREDICTIONS-junk-features.md) and, for a second run,
[`PREDICTIONS-fitting-the-noise-followup.md`](PREDICTIONS-fitting-the-noise-followup.md); [`related_junk.ipynb`](related_junk.ipynb) ([predictions](PREDICTIONS-fitting-the-noise-shared.md)) and [`moving_features.ipynb`](moving_features.ipynb) ([predictions](PREDICTIONS-fitting-the-noise-network.md)).
**In the repository:** the chapter [Benign overfitting](../benign-overfitting/README.md) is the short version of Theorem 1.

> **Why it matters.** Noise that goes into many weak directions does little harm at new inputs. That
> changes what exact fitting means.
>
> **Where it fits.** The full page behind [Benign overfitting](../benign-overfitting/README.md).
> [Pruning and forgetting](../pruning-and-forgetting/README.md) is next.

> A model can fit every training label exactly, wrong labels included, and still answer
> well at new inputs. The fit at a new input is a sum over directions, and in each
> direction it is the overlap with the new input divided by the strength of the model in
> that direction. Noise in a weak direction is divided by a small number, and that is the
> damage. Features that have nothing to do with the task add strength to every direction,
> so they cap the damage, and they barely touch a signal that was strong already.
>
> The junk does not have to be even: any kernel whose strength is at least a floor in
> every direction caps the damage at the overlap times the noise over the floor. Noise
> that is unrelated between training points and equally large does not pick weak
> directions, so with few strong directions nearly all of it is in the weak ones. And
> when the junk of a new input is unrelated to that of a training input, their overlap
> over the squared junk strength is one over the junk count.
> **Measured** (200 draws, one seed): with 50 training points of pure noise the damage is
> 12.75 at 55 junk features and 0.016 at 3 200, and from 100 junk features on it is within
> 3.0% of the textbook `n / (D − n − 1)`; a strong signal keeps 99% of itself; uneven junk
> does twice the damage of even junk; and junk that is related between nearby inputs does
> not help at all. All ten hypotheses held. One of the two controls of the check of
> Theorem 1 broke the bound less often than predicted (**failed**, Section 4).

**How to read this page.** Section 1 is the puzzle in three numbers. Section 2 fixes the
notation, with the standard names beside the book's words, and the model as pseudocode.
Section 3 is an example you can do by hand. Sections 4 to 7 are four theorems, the one
with the most other theorems under it first: overfitting is harmless when the junk
strength sits between the two strengths, the junk can be uneven, more junk means less
unrelated junk overlaps less, and noise that is spread evenly gives `k` directions the
share `k / n`. Section 8 is what the measurements say, and Section 9 is what to do with
it.

**Prerequisites.** **You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md),
[The kernel](../../why-networks-obey-it/the-kernel/README.md) and
[New inputs](../../a-map/new-inputs/README.md). The page
[Lottery tickets: what pruning costs](../lottery-ticket/README.md) uses the same fact,
that strengths add, in the other direction.

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The chapters on double descent say that a model with just enough
> parameters to fit its data pays a high price for fitting noise ([@belkin2019reconciling],
> **recollected**). This page is the other
> side of that peak: with many spare features the same exact fit costs almost nothing.

## 1. The puzzle in three numbers

Big networks fit their training labels exactly, mistakes and all, and still do well on new
data ([@zhang2017rethinking], **recollected**). For some linear models it is proved that
fitting the noise can be harmless ([@bartlett2020benign], **recollected**). The old advice
said a model that fits the noise must do badly.

Take a model with one strong direction, of strength 100, that carries the real pattern,
and one weak direction, of strength 0.01, that happens to line up with the mistakes in
the labels. The fit at a new input adds the overlap over the strength for each direction.
With an overlap of 1 in both:

| | strength | what the direction adds at a new input |
|---|---|---|
| signal | 100 | `1 / 100 = 0.01` per unit of signal |
| noise | 0.01 | `1 / 0.01 = 100` per unit of noise |
| noise, with junk of strength 1 | `0.01 + 1` | `1 / 1.01 = 0.99` per unit of noise |
| signal, with junk of strength 1 | `100 + 1` | `1 / 101 = 0.0099`, a change of 1% |

The weak direction made the noise a hundred times louder. Junk features of strength 1 cut
that by a factor of 100 and changed the signal by 1%. The model still fits every label
exactly in all four rows.

![Two bar charts on log axes for a signal direction and a noise direction, without junk and with junk of strength 1. Left: the strength goes from 100 to 101 for the signal and from 0.01 to 1.01 for the noise. Right: the term at a new input goes from 0.01 to 0.0099 for the signal and from 100 to 0.99 for the noise.](junk-diagram.png)

*The example of this section, drawn from the formulas of Theorem 1. Grey: without junk. Purple: with junk of strength 1 added to both directions. Left: the strength of each direction. Right: what each direction adds at a new input for an overlap of 1, the overlap over the strength. The junk lowers the noise term a hundred times and the signal term by 1%.*

## 2. Setting and notation

| The book's word | Standard name | Symbol here | Meaning |
|---|---|---|---|
| strength of a direction | eigenvalue of the kernel (Gram) matrix | `λ` | how hard the model's features push along a direction of the labels |
| signal, noise | target function, label noise | | the real pattern, and the mistakes in the labels |
| the nearest fit | minimum-norm interpolator, ridgeless regression | | the fit with the smallest weights that fits every label |
| overlap | kernel vector of the test point, `k(x, X)` | `overlap` | how much a new input shares with the training inputs along a direction |
| junk features | spare, irrelevant or tail features | | features that have nothing to do with the labels |
| junk strength | the ridge that the tail features act as (effective regularisation) | `c` | the strength the junk adds to every direction |
| floor | smallest eigenvalue of the kernel | `floor` | the least strength in any direction |
| junk count | number of tail features | `D` | how many junk features there are |
| damage | variance term of the test error | | the mean square of what the fitted noise adds at new inputs |

```python
def nearest_fit(features, labels):                 # fits every label exactly
    return numpy.linalg.pinv(features) @ labels

def answer_at_a_new_input(overlap, strength, part_of_the_labels):
    return sum(overlap[d] * part_of_the_labels[d] / strength[d] for d in directions)

def with_junk(strength, junk_strength):            # strengths add
    return {d: strength[d] + junk_strength for d in directions}

def damage_cap(overlap, noise, floor):             # Theorem 2
    return numpy.linalg.norm(overlap) * numpy.linalg.norm(noise) / floor
```

## 3. An example you can do by hand

Fifty training points, three strong directions, and noise of variance 1 in the labels.

- **Where the noise is.** Noise is spread evenly over the 50 directions (Theorem 4). The
  three strong directions hold `3 / 50 = 6%` of it. The other 94% is in weak directions.
- **Without junk.** A weak direction of strength 0.01 turns a unit of noise with a unit of
  overlap into `1 / 0.01 = 100` at a new input.
- **With 800 junk features.** Give each the variance `1 / 800`, so that together they add a
  strength of about 1 to every direction. If they added exactly 1, the noise term would be
  at most `1 / 1 = 1` per unit of overlap. Gaussian junk is not exactly even: its smallest
  strength was 0.581 on average over 200 draws (**measured**), so the cap is about
  `1 / 0.58 = 1.7`. But the overlap of a new input with a training input through the junk
  is itself small: its mean square over the squared junk strength is `1 / 800`
  (Theorem 3). Summed over the 50 training points the damage is about `50 / 800 = 0.06`
  (**argued** from Theorem 3; the textbook value for Gaussian junk is
  `n / (D − n − 1) = 50 / 749 = 0.067`, [@belkin2020twomodels], **proved** in Section 6).
- **The signal.** A direction of strength 100 becomes 101. The signal term changes by 1%.

## 4. Theorem 1: overfitting is harmless when the junk strength sits between the two strengths

**In plain words.** Split the labels into a signal and a noise, each along one direction
of the real features with a single strength (an eigenvector of their kernel): a strong one
for the signal and a weak one for the noise. The nearest fit fits both exactly. With junk
of exactly the strength `c` in every direction, the noise term at a new input is at most the overlap over `c`, and the signal
term changes by at most the fraction `c / λs` of itself. So fitting the noise is harmless
when `c` is far above the strength of the noise direction and far below the strength of
the signal direction.

```lean
theorem benign_overfitting
    (kernel_is_sum : IS_KERNEL_SUM whole_predict real_predict junk_predict)
    {junk_strength : ℝ}
    (junk_strength_pos : 0 < junk_strength)
    (junk_is_tight : HAS_TIGHT_FEATURES junk_predict junk_strength)
    {signal noise : Outputs}
    {signal_strength noise_strength : ℝ}
    (signal_strength_pos : 0 < signal_strength)
    (noise_strength_nonneg : 0 ≤ noise_strength)
    (signal_is_eigen :
      real_predict (adjoint real_predict signal) = signal_strength • signal)
    (noise_is_eigen :
      real_predict (adjoint real_predict noise) = noise_strength • noise)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_splits :
      GET_RESIDUAL (whole_predict : Weights →ₗ[ℝ] Outputs) labels
        start_weights = signal + noise)
    (query_features : Weights) :
    let signal_total := signal_strength + junk_strength  -- real and junk strengths add (IS_KERNEL_SUM)
    let noise_total  := noise_strength + junk_strength
    let fit :=
      GET_SPLIT_FIT whole_predict start_weights signal noise signal_total
        noise_total
    let fits_exactly := whole_predict fit = labels
    let answer_moves :=
      inner ℝ query_features fit
        = inner ℝ query_features start_weights
          + inner ℝ (whole_predict query_features) signal / signal_total
          + inner ℝ (whole_predict query_features) noise / noise_total
    let noise_term_is_capped :=
      |inner ℝ (whole_predict query_features) noise / noise_total|
        ≤ ‖whole_predict query_features‖ * ‖noise‖ / junk_strength
    fits_exactly ∧ answer_moves ∧ noise_term_is_capped := by
```

It rests on what the fit does at a new input, on the cap, and on the signal:

```lean
theorem answer_of_split_fit_at_a_new_input
    (whole_predict : Weights →L[ℝ] Outputs)
    (start_weights : Weights)
    (query_features : Weights)
    (signal : Outputs)
    (noise : Outputs)
    (signal_strength : ℝ)
    (noise_strength : ℝ) :
    let fit :=
      GET_SPLIT_FIT whole_predict start_weights signal noise signal_strength
        noise_strength
    let new_answer   := inner ℝ query_features fit
    let start_answer := inner ℝ query_features start_weights
    let signal_move  :=
      inner ℝ (whole_predict query_features) signal / signal_strength
    let noise_move   :=
      inner ℝ (whole_predict query_features) noise / noise_strength
    new_answer = start_answer + signal_move + noise_move := by
```

```lean
theorem noise_damage_at_a_new_input_is_at_most_its_cap
    (whole_predict : Weights →L[ℝ] Outputs)
    (query_features : Weights)
    (noise : Outputs)
    {noise_strength junk_strength : ℝ}
    (noise_strength_nonneg : 0 ≤ noise_strength)
    (junk_strength_pos : 0 < junk_strength) :
    let overlap := inner ℝ (whole_predict query_features) noise
    let damage  := |overlap / (noise_strength + junk_strength)|
    let damage_cap :=
      ‖whole_predict query_features‖ * ‖noise‖ / junk_strength  -- Cauchy–Schwarz bounds the overlap
    damage ≤ damage_cap := by
```

```lean
theorem signal_is_nearly_untouched_by_junk
    (overlap : ℝ)
    {signal_strength junk_strength : ℝ}
    (signal_strength_pos : 0 < signal_strength)
    (junk_strength_nonneg : 0 ≤ junk_strength) :
    let signal_term  := overlap / signal_strength
    let changed_term := overlap / (signal_strength + junk_strength)
    let loss         := |signal_term - changed_term|
    let allowed_loss := |signal_term| * (junk_strength / signal_strength)  -- the fraction of the term that is lost
    loss ≤ allowed_loss := by
```

That the fit fits both parts and is the nearest one is `split_fit_fits_signal_and_noise`
and `split_fit_is_the_nearest_fit`, and that the junk adds its strength to every
direction is `strengths_add` in [`Pruning.lean`](Pruning.lean) (all **proved**).

*Read aloud:* "if the junk adds the strength `c` to every direction, and what is left to
fit is a signal along one direction and noise along another, then the fit with both
divided by their total strengths fits the labels, moves a new answer by two terms, and the
noise term is at most the overlap times the noise over `c`."

**Why it is true.** Each part of the labels is divided by the strength of its direction.
Adding `c` to a strength of 0.01 changes everything, and adding it to a strength of 100
changes almost nothing.

**What it means.** The junk takes over the job of fitting the noise on the training set.
It does that cheaply, and it carries little of the noise to new inputs. The peak of
double descent is the case with barely enough strength in the noise direction (**argued**;
the peak is **measured** in Section 8).

![Two panels on log axes against the junk strength c. Left: the noise term over its cap. With exactly even junk the largest value of 500 new inputs rises from 0.05 to 0.5 and stays under the line at 1; with junk that misses the noise direction the median rises from 0.001 to about 30 and crosses the line near c = 2. Right: the fraction of the signal term lost, on or under the line c over 100.](even-junk-two-terms.png)

***Measured** by the section C5 of [`junk_features.ipynb`](junk_features.ipynb): 50 training points, a signal direction of strength 100, a noise direction of strength 0.01, 200 junk features made exactly even, 500 new inputs, one seed. The fit of `pinv` agrees with the formula to 5.3e-15 and fits the labels to 5.8e-14. Left, purple: the noise term over its cap never passes 0.502. Grey, the control: the same junk with the noise direction taken out of it. Right: the signal term loses at most the fraction `c / 100`.*

*The controls.* With the noise direction taken out of the junk, the term breaks the cap
for 32.8% of new inputs at `c = 1` and for 97.0% at `c = 1 000`. So the cap does need junk
in the noise direction. The prediction said more than 80% at `c = 1`: it **failed**. The
overlap in the cap is the whole overlap, the large signal features included, so the cap
is looser than the prediction assumed. A second control gives the formula a "noise" that
is not along a direction of one strength: the formula then misses the labels by 0.003,
against 5.8e-14 (predicted more than 0.001: **held**).

> **Key takeaway.** Junk of strength `c` in every direction caps the noise term at the
> overlap times the noise over `c`, and costs the signal at most the fraction `c / λs`.

## 5. Theorem 2: the junk does not have to be even

**In plain words.** Theorem 1 gave the junk the same strength in every direction. That is
not needed. Take any kernel, junk included, whose strength is at least `floor` in every
direction. Then the weights that fit the noise are no longer than the noise over the
floor, and the damage at a new input is at most the length of its overlap times the
length of the noise over the floor.

```lean
theorem the_damage_of_fitted_noise_is_at_most_overlap_times_noise_over_the_floor
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (kernel : Space → Space)
    {floor : ℝ}
    (floor_pos : 0 < floor)
    (strength_is_at_least_the_floor : ∀ x, floor * ‖x‖ ^ 2 ≤ ⟪kernel x, x⟫)
    (noise weights overlap : Space)
    (weights_fit_the_noise : kernel weights = noise) :
    let damage := |⟪overlap, weights⟫|
    let cap := ‖overlap‖ * ‖noise‖ / floor
    damage ≤ cap := by
```

```lean
theorem a_kernel_with_a_floor_shrinks_what_it_solves_for
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (kernel : Space → Space)
    {floor : ℝ}
    (floor_pos : 0 < floor)
    (strength_is_at_least_the_floor : ∀ x, floor * ‖x‖ ^ 2 ≤ ⟪kernel x, x⟫)
    (weights : Space) :
    ‖weights‖ ≤ ‖kernel weights‖ / floor := by
```

*Read aloud:* "if the kernel has at least the strength `floor` in every direction, then
the weights that fit the noise add at most the overlap times the noise over the floor."

**Why it is true.** The strength of the kernel along the weights is at least
`floor × |weights|²`. By the inequality of Cauchy and Schwarz it is at most
`|kernel weights| × |weights|`. Divide by `floor × |weights|`. The damage is an inner
product with the overlap, and Cauchy and Schwarz bounds that too.

**What it means.** Real spare features are not orthogonal and not equally strong. The cap
is set by the weakest direction of the whole kernel, its smallest eigenvalue (**proved**),
and junk tightens the cap as much as it raises that floor. It is a cap, not the damage
itself: in the draws below the damage of a random noise vector stays at most 0.141 of it.
Junk that leaves one direction weak leaves the cap large, and Theorem 1's control shows
the term growing when the junk misses the noise (**measured**).

![Two panels on log axes. Left: for 1 000 random kernels the measured damage against the cap. The random cases are under the line of equality, the cases along the weakest direction lie on it, and a control that uses the median strength as the floor lies above it. Right: the damage against the junk count for even and for uneven junk; both fall, and the uneven one is about twice as high.](uneven-junk-cap.png)

***Measured** by the sections C1, C6 and P4 of [`junk_features.ipynb`](junk_features.ipynb). Left: 1 000 random positive definite kernels of size 50, a strong part plus uneven junk. Orange: the damage `|overlap · weights|` for a random noise vector and a random overlap, against the cap `|overlap| × |noise| / floor`; none is above the line. Blue: the noise and the overlap both along the weakest direction, where the two sides are equal to 2.7e-13, so a floor 1% too large fails in all 1 000. Grey, the control: the median strength used as the floor; the damage is 7.3 to 21.4 times that wrong cap. Right: the damage of fitted noise against the junk count, for Gaussian junk of equal variances (blue) and of lognormal variances with the same total (orange), means of 200 draws. At 800 junk features the uneven junk does 2.07 times the damage (predicted between 1.5 and 5: **held**).*

> **Key takeaway.** The weakest strength of the whole kernel, junk included, caps the
> damage; even junk is not needed.

## 6. Theorem 3: unrelated junk overlaps by one part in the junk count

**In plain words.** The cap of Theorem 2 has the overlap of the new input in it, and junk
adds to that overlap too. It adds little. If the junk features of a new input are
unrelated to those of a training input, the mean square of their overlap is the variance
of one junk feature times the junk strength of the training input. Over the squared junk
strength that is one over the junk count.

```lean
theorem the_junk_overlap_over_the_junk_strength_falls_as_one_over_the_junk_count
    {variance : ℝ}
    (variance_pos : 0 < variance)
    {junk_count : ℕ}
    (junk_count_pos : 0 < junk_count) :
    let junk_strength := (junk_count : ℝ) * variance
    let mean_square_overlap := variance * junk_strength
    mean_square_overlap / junk_strength ^ 2 = 1 / (junk_count : ℝ) := by
```

```lean
theorem the_mean_square_along_a_direction_is_the_variance_times_the_squared_length
    {Index : Type*} [Fintype Index] [DecidableEq Index]
    (direction : Index → ℝ)
    (variance : ℝ)
    (second_moment : Index → Index → ℝ)
    (entries_are_uncorrelated_with_equal_variance :
      ∀ a b, second_moment a b = if a = b then variance else 0) :
    let mean_square_along_the_direction :=
      ∑ a, ∑ b, direction a * direction b * second_moment a b
    let squared_length := ∑ a, direction a ^ 2
    mean_square_along_the_direction = variance * squared_length := by
```

*Read aloud:* "with `D` junk features of one variance, the variance times the junk
strength, over the junk strength squared, is one over `D`." The second lemma says that
this first expression is the mean square of the overlap, when the entries of the new junk
are uncorrelated and of equal variance.

**Why it is true.** The overlap is a sum of products of two unrelated numbers, one for
each junk feature. The mean of its square is a double sum in which every cross term is
zero. What is left is the variance times the squared length of the training input's junk.
With `D` junk features of that variance the squared length is `D × variance`.

**What it means.** This is the assumption the note used to make in words: "the junk of a
new input is unrelated to the junk of the training inputs". Neither theorem is about the
damage. With the assumption, adding this overlap up over the training points suggests
damage near the number of training points over the junk count (**argued**; **measured** in
Section 8). Without it, the damage need not fall: Section 8 measures junk that is related
between nearby inputs. The theorem is stated for the table
of second moments, so it is a statement about averages, **proved** as algebra; that an
average over draws is near it is **measured**.

![The mean square of the overlap over the squared junk strength against the junk count on log axes. For unrelated junk four measured points at 50, 200, 800 and 3 200 lie on the line one over the junk count; for related junk, the control, four points stay near 0.5.](junk-overlap-against-count.png)

***Measured** by the section C4 of [`junk_features.ipynb`](junk_features.ipynb). The junk of 20 000 new inputs against the junk of one training input, for four junk counts. Blue: the mean square of the overlap over the squared junk strength. Green: `1 / D`. The largest gap is 0.56%. Grey, the control: junk of which half the variance is shared by the two inputs; the same ratio is then 25.5 to 1 600 times `1 / D` and does not fall.*

> **Key takeaway.** Junk that is unrelated between inputs overlaps less the more of it
> there is; junk that is related does not.

### The exact damage for Gaussian features

Theorem 3 gives the rate for one overlap. When every entry of the features is an
independent standard Gaussian, the whole damage has a closed form: with `n` training
inputs, `D ≥ n + 2` features and pure noise labels of size `noise_size`, the mean over
training inputs, noise and a new input of the squared output of the nearest fit is
`noise_size² × n / (D − n − 1)` (**proved**; the formula is in
[@belkin2020twomodels]). Scaling all features by one number does not change it.

```lean
theorem the_damage_of_fitting_noise_with_gaussian_features_is_n_over_d_minus_n_minus_one
    (n : ℕ)
    (two_spare_features : n + 2 ≤ Module.finrank ℝ E)
    (noise_size : ℝ) :
    let random_inputs := Measure.pi fun _ : Fin n => stdGaussian E
    let random_noise := stdGaussian (EuclideanSpace ℝ (Fin n))
    let new_input := stdGaussian E
    let damage :=
      ∫⁻ x, ∫⁻ noise, ∫⁻ z, ENNReal.ofReal
          (⟪GET_NEAREST_FIT_WEIGHTS x (noise_size • noise), z⟫ ^ 2)
          ∂new_input ∂random_noise ∂random_inputs
    let feature_count := (Module.finrank ℝ E : ℝ)
    damage = ENNReal.ofReal (noise_size ^ 2 * (n / (feature_count - n - 1))) := by
```

*Read aloud:* draw the training inputs, the noise and a new input; the mean squared output
of the nearest fit of the noise at the new input is the noise size squared times `n` over
`D − n − 1`.

**Why it is true.** A new Gaussian input turns the output into the squared length of the
fitted weights, and the noise turns that into the sum of the diagonal of the inverse Gram
matrix. One diagonal entry is one over the squared distance of one training input from the
span of the others. That distance is the length of a Gaussian vector with `D − n + 1`
coordinates, and the mean of one over its square is `1 / (D − n − 1)`.

## 7. Theorem 4: evenly spread noise puts the share k / n in k directions

**In plain words.** The note assumed that the noise lies in weak directions. Noise does
not choose. If the mistakes in the labels are unrelated from one training point to the
next and equally large, then along every direction the mean square of the noise is the
same, its variance (the second lemma of Theorem 3, with the noise in place of the junk).
Theorem 4 then counts: `k` strong directions out of `n` hold the share `k / n` of the mean
squared noise, and the rest is in the weak directions because that is where most directions are.

```lean
theorem noise_puts_an_equal_share_in_every_direction
    {variance : ℝ}
    (variance_pos : 0 < variance)
    (strong_count : ℕ)
    {direction_count : ℕ}
    (direction_count_pos : 0 < direction_count) :
    let noise_in_the_strong_directions := (strong_count : ℝ) * variance
    let all_the_noise := (direction_count : ℝ) * variance
    noise_in_the_strong_directions / all_the_noise
      = (strong_count : ℝ) / (direction_count : ℝ) := by
```

*Read aloud:* "`k` times the variance, over `n` times the variance, is `k` over `n`."

**Why it is true.** The variance cancels. That every direction holds the same variance is
the double sum of Theorem 3, with the noise in place of the junk and a direction of length
one.

**What it means.** The assumption "the signal is simple and the noise is not" has two
halves. The second half needs no luck when the mistakes are unrelated from point to point
and equally large: such noise does not line up with a few directions. Mistakes that are
related, say all labels of one class shifted alike, are not covered. The first half is the
other assumption, that the pattern lies along a few strong directions. The 6% of the noise
that does fall in the strong directions is fitted like signal. Junk far weaker than those
directions does not remove it: the term changes by at most the fraction `c / λs`
(**proved**, `signal_is_nearly_untouched_by_junk`, which holds for any overlap). With a
direction of strength 100 and junk of strength 1, noise along it kept 0.993, 0.991 and
0.990 of its effect at 200, 800 and 3 200 junk features; along a direction of strength 1,
the control, it kept 0.577, 0.517 and 0.505 (**measured**, section P7, 200 draws,
predicted: **held**).

![Two panels. Left: the mean square of the noise along each of the 50 directions of a kernel, strongest first; every bar is at the variance, 0.25, the three strong directions included. Right: the share of the squared noise in the k strongest directions against k, measured points on the straight line k over 50, and above it the control, noise bent towards the strong directions.](noise-is-spread-evenly.png)

***Measured** by the sections C2 and C3 of [`junk_features.ipynb`](junk_features.ipynb). Noise of variance 0.25 in 50 labels. Left: its mean square along each direction of a kernel with 3 strong directions (purple) and 47 weak ones (blue), over 20 000 draws; green is the variance. Right: the share of the squared noise in the `k` strongest directions, on the line `k / 50`. The 3 strong directions hold 0.06004 of it, against `3 / 50 = 0.06`. Grey, the control: noise bent towards the strong directions puts 0.344 there.*

> **Key takeaway.** Noise that is unrelated and equally large at every training point gives
> each direction the same share; few strong directions get little of it.

## 8. What the measurements say

Fifty training points whose labels are pure noise of variance 1, `D` junk features with
independent Gaussian entries, and the fit with the smallest weights. The damage is the mean
square of the fit at 2 000 new inputs, averaged over 200 draws of the training set (one
seed).

| junk count `D` | 30 | 45 | 55 | 75 | 100 | 200 | 800 | 3 200 |
|---|---|---|---|---|---|---|---|---|
| damage | 1.60 | 12.90 | 12.75 | 2.16 | 1.00 | 0.33 | 0.068 | 0.016 |
| `n / (D − n − 1)` | | | 12.5 | 2.08 | 1.02 | 0.336 | 0.0668 | 0.0159 |

- **Far past the threshold the damage is near the number of training points over the junk
  count.** From 100 to 3 200 junk features the measured damage is within 3.0% of `n / (D − n − 1)`
  (predicted within 15%: **held**), and it falls at every step.
- **At the threshold it is the opposite.** The damage at 55 junk features is 39 times the
  damage at 200 (predicted more than 10 times: **held**). This is the peak of double
  descent, seen from the noise alone.
- Left of the threshold there are fewer features than labels, the labels are not all
  fitted, and the damage is small again because little of the noise is fitted at all: at
  10, 20, 30 and 40 features the fit takes up the shares 0.203, 0.402, 0.597 and 0.801 of
  the squared noise, near `D / 50`; at 55 it takes up 1.000 (section P9, 200 draws,
  predicted within 0.02: **held**).

![The damage at new inputs against the number of junk features on log axes. It rises from 0.26 at 10 features to about 13 on both sides of 50, the number of training points, and then falls along the formula curve to 0.016 at 3 200.](damage-against-junk-count.png)

***Measured** by the sections P1 and P2 of [`junk_features.ipynb`](junk_features.ipynb). Blue: the damage of fitted noise, the mean of 200 draws. Green: the textbook value `n / (D − n − 1)` for Gaussian features ([@belkin2020twomodels], **proved** in Section 6). Dotted: `D = n = 50`. `D = 50` itself is not run.*

**The signal is kept when it is strong.** Add one signal feature of squared length 100
over the training set, make the labels that feature plus noise, and give the junk a total
strength of 1. The slope of the fitted answers against the true signal at new inputs is
0.993, 0.991 and 0.990 at 200, 800 and 3 200 junk features (predicted above 0.95:
**held**). Theorem 1 says the signal changes by at most `c / λs = 1%`. With a weak signal
of squared length 1, the same as the junk strength, the slopes are 0.65, 0.52 and 0.52
(no prediction was written for this): at 800 and 3 200 features, where the junk is nearly
even, it takes about half of the signal, as `λs / (λs + c) = 1 / 2` says (**argued** for
exactly even junk).

![Two panels. Left: bars of the slope of the fitted answers against the true signal for 200, 800 and 3 200 junk features, all at 0.99, above the dashed line at 0.95. Right: the damage against the feature count on log axes for three kinds of features: Gaussian junk falls from 1 to 0.016; ReLU features of inputs in 20 dimensions level off near 0.7; ReLU features of inputs in 1 dimension stay between 19 and 59 in the median and in the thousands in the mean.](signal-kept-and-related-junk.png)

***Measured** by the sections P3 and P5 of [`junk_features.ipynb`](junk_features.ipynb), 200 draws, one seed. Left: the slope of the fitted answers against the true signal at new inputs. Right: the damage of fitted noise for Gaussian junk (blue), for random ReLU features of inputs in 20 dimensions (purple) and for random ReLU features of inputs in 1 dimension (orange; filled is the mean, open is the median of the draws).*

**Junk that is related between nearby inputs does not help.** Replace the Gaussian junk
by random ReLU features `relu(a × x + b)` of an input `x` in one dimension. Two inputs that
are near each other now have nearly the same features, so the assumption of Theorem 3
fails. With 3 200 such features the median damage over the draws is 36.9, where Gaussian
junk gives 0.016 (predicted above 0.2: **held**). The mean is 3 920 and is carried by a few
draws, so the median is the number to quote. In 13 of the 200 draws the solver did not fit
every label to 1e-6, and with only the exact fits the median is 37.7. The damage does not
fall as features are added: the medians are 18.8, 46.2, 59.1, 47.8, 32.9 and 36.9 from 100
to 3 200 features.

For inputs in 20 dimensions the same ReLU features sit in between: the damage is 2.07 at
100 features and levels off near 0.71 at 3 200. It does not explode and it does not go to
zero. So "many spare features" is not enough by itself. They have to be unrelated between
inputs, and that is easier in many dimensions than in one (**measured**).

### When related junk is harmless

**What is proved already.** Theorem 2 never asks the junk to be unrelated between inputs. It
asks the whole kernel to keep a floor, a least strength in every direction. Related junk is
harmless when the floor stays large against the overlap of a new input times the noise, and
the question is what the relation does to the floor (**proved**, as a cap).

**A shared part is harmless.** Let every input, new ones included, share a part of its junk:
each feature is `√(1 − ρ) × own + √ρ × shared`. Two inputs are then related with correlation
`ρ`. The relation lies along one direction, the constant one: with exactly even parts the
junk kernel is `c (1 − ρ)` in every direction plus `c ρ n` in that one, so the floor is
`c (1 − ρ)`, and what the new input takes along the constant direction is close to the mean of
the noise, whose mean square is `1 / n` (**argued**). So the damage should be near
`1 / n + n / (D − n − 1)`. **Measured**, 200 draws, one seed, `n = 50`, predicted first and
held: at 3 200 junk features the damage was 0.0358 for `ρ = 0.5` and 0.0364 for `ρ = 0.9`
against 0.0359 from the formula, and 0.0163 without a shared part.

![The damage of fitted noise against the number of junk features on log axes for shared parts 0, 0.5 and 0.9. Without a shared part it falls to 0.016; with one it follows the dashed line 1/n plus n over (D minus n minus 1) to 0.036.](shared-junk-damage.png)

***Measured** by [`related_junk.ipynb`](related_junk.ipynb).*

**Junk related by nearness is another matter.** When nearby inputs have nearly the same junk,
the relation lies along very many directions, and the floor falls towards zero as training
points crowd. The literature sorts this by how fast the kernel's eigenvalues fall, for ridgeless
kernel regression with many training points: a fall like a power of the index leaves a
damage that stays a fixed multiple of the noise (**tempered**: the Laplace kernel, the ReLU
tangent kernel on a sphere), a much faster fall lets it grow without limit (catastrophic: the
Gaussian kernel), and a fall only just fast enough to be summable is benign
([@mallinar2022tempered], read on 23 Dec 2026). That result rests on an approximation that its
authors say is not rigorous, so it is **argued** there and not proved here. The one-dimensional
ReLU features above have a damage far above the noise and are not a test of it.

**There, do not fit exactly.** Take the same 3 200 ReLU features of a one-dimensional
input, labels `sin(πx)` plus noise of variance 0.25, and measure the squared vertical error
against `sin(πx)` at new inputs. The median over 200 draws is 6.32 for the exact fit,
0.0322 for ridge regression with penalty 0.01, 0.154 for gradient descent stopped after
100 steps of size one over the largest eigenvalue, and 0.500 for answering zero (section
P10; all predicted: **held**). One penalty and one step count were tried.

![Four horizontal bars on a log axis, the median squared vertical error: exact fit 6.32, ridge with penalty 0.01 0.0322, stopped after 100 steps 0.154, answer zero 0.5.](smoothing-in-one-dimension.png)

***Measured** by the section P10 of [`junk_features.ipynb`](junk_features.ipynb), 200 draws, one seed, 3 200 features.*

### A network whose features move

Every theorem above is for a fixed kernel. Frei, Chatterji and Bartlett prove that a two-layer
network with a smooth leaky activation, trained by gradient descent, fits noisy labels and still
classifies new points near the noise level, when the dimension is far above the squared number
of training points and the other conditions of their theorem hold ([@frei2022benign], read on
23 Dec 2026). No theorem of this repository covers a network.

**Measured**, five seeds, predictions written first: 50 points in `d` dimensions, two Gaussian
clusters, a tenth of the training labels flipped, 512 leaky ReLU units with the output weights
fixed, gradient descent from a tiny start.

| | all noisy labels fitted | error against the clean labels | first layer moved, times its start |
|---|---|---|---|
| `d = 2000` | 5 of 5 seeds | 0.000 | 7.8 to 9.3 |
| `d = 2` | 0 of 5 seeds | 0.003 to 0.010 | 570 to 1 100 |

The first prediction, that the high-dimensional runs fit every noisy label and err at most 2% on
clean ones, **held**. The second, that the first layer moves at least ten times its start,
**failed**: it moved 7.8 to 9.3 times. The control **failed** as written: in two dimensions the
network never fitted the flipped labels within 20 000 steps, so it could not show harmful
overfitting. It did not overfit at all.

![The error against clean labels against the dimension of the input on a log axis, five seeds each. Crosses, where not every label was fitted, at dimensions 2, 10 and 50, with errors up to 0.08; circles at 200, 1 000 and 2 000 near zero. The dashed line at 0.1 is the share of flipped labels.](moving-features-benign.png)

***Measured** by [`moving_features.ipynb`](moving_features.ipynb). The sweep over dimensions 10
to 1 000 had no prediction. Crosses: not every noisy label was fitted.*

## 9. What to do with it

- **If you fit noisy labels exactly, be far past the threshold.** For unrelated spare
  features the damage is about the number of training points over their number (**argued**; for
  Gaussian features it is `n / (D − n − 1)` exactly, **proved**). With 50 noisy labels the damage was 1.0 times the noise variance at 100 spare features, 0.33 at 200, and 0.016 at 3 200 (**measured**).
- **Stay away from "as many parameters as training points".** At 55 features for 50 labels the damage was 12.75 times the noise variance, 39 times the value at 200 features (**measured**).
- **Look at the weakest direction, not the average one.** The cap is the noise over the
  smallest eigenvalue of the kernel (**proved**). Spare features with unequal variances and the same total did 2.07 times the damage of equal ones (**measured**).
- **Do not count features that move together as spare.** Theorem 3 needs the junk of a new input to be unrelated to the junk of the training inputs (**proved** under that assumption). Random ReLU features of a one-dimensional input left a median damage of 37 times the noise variance at 3 200 features, and in 20 dimensions the damage levelled off at 0.71 (**measured**). Copies do not count at all: 55 features written 58 times each (3 190 columns) gave the damage of the 55, 11.93, where 3 190 separate ones gave 0.016 (**measured**, section P8).
- **In low dimension, do not fit the noise exactly.** Add a ridge penalty or stop early: on a one-dimensional sine the median squared vertical error fell from 6.32 to 0.032 and to 0.154 (**measured**, one setting of each).
- **Keep the signal strong.** Junk changes the signal by the fraction `c / λs`
  (**proved**). Scale or choose features so that the pattern lies along strong directions,
  far above the junk strength. A signal 100 times the junk strength kept 99% of itself; a signal equal to the junk strength kept half (**measured**).
- **Expect the part of the noise that falls in the strong directions to stay.** For evenly
  spread noise it is the share `k / n` (**proved**), and it is fitted like signal. Weak junk
  barely touches it (**proved**); junk strong enough to remove it would take the signal too
  (**argued**). Cleaner labels help.

## Also proved: repeated features, and the share a projection keeps

In [`Shares.lean`](Shares.lean) (**proved**).

**Repeated features give the same shortest fit.** Copy every feature `copies` times. The shortest fit spreads each weight evenly over its copies, and it answers every input as before. This is why many copies of one junk feature are one feature.

```lean
theorem repeated_features_give_the_same_shortest_fit
    (features : Data → Feature → ℝ) (labels : Data → ℝ)
    (copies : ℕ) (at_least_one_copy : 0 < copies)
    (weights : Feature → ℝ)
    (weights_are_shortest : IS_A_SHORTEST_FIT features labels weights) :
    let repeated := fun (x : Data) (p : Feature × Fin copies) => features x p.1
    let spread := fun p : Feature × Fin copies => weights p.1 / copies
    IS_A_SHORTEST_FIT repeated labels spread
      ∧ ∀ other, IS_A_SHORTEST_FIT repeated labels other →
          ∀ new_input : Feature → ℝ,
            ∑ p : Feature × Fin copies, new_input p.1 * other p
              = ∑ i, new_input i * weights i := by
```

It is true because adding the copies of a weight turns a fit of the big model into a fit of the small one that is not too long, and the shortest fit is the only one of its length.

**A projection of rank `D` keeps the share `D / n` of even noise.** Theorem 4 counts directions of one basis; this takes any subspace.

```lean
theorem an_orthogonal_projection_of_rank_D_keeps_the_share_D_over_n_of_even_noise
    {Draws : Type*} [MeasurableSpace Draws] {law : Measure Draws}
    {n : ℕ} (basis : OrthonormalBasis (Fin n) ℝ Noise) (noise : Draws → Noise)
    (variance : ℝ) (variance_is_positive : 0 < variance)
    (noise_is_even : HAS_UNCORRELATED_WEIGHTS law
      (fun i draw => inner ℝ (basis i) (noise draw)) variance)
    (space : Submodule ℝ Noise) :
    let D := Module.finrank ℝ space
    let kept := ∫ draw, ‖space.orthogonalProjectionOnto (noise draw)‖ ^ 2 ∂law
    let whole := ∫ draw, ‖noise draw‖ ^ 2 ∂law
    kept = D * variance ∧ whole = n * variance ∧ kept / whole = D / n := by
```

It is true because even noise has mean square `variance` along every unit direction, and the projection is made of `D` of them.

![Share of the noise kept against the rank of the projection from 1 to 50. Even noise lies on the line D over n. Noise with one loud coordinate starts near two thirds.](projection-share.png)

**Measured** ([`projection_share.ipynb`](projection_share.ipynb), 20 000 draws, one seed, [prediction](PREDICTIONS-projection-share.md) held): the largest miss from `D / n` was 0.0008.

## How this meets the squiggly line

More parameters put a fit nearer: that was the result of the chapter
[Travel](../../why-networks-obey-it/travel/README.md). This page is the same fact seen
from the test set. The spare features shorten the trip to a fit that includes the noise,
and a short trip disturbs the function little. Double descent is the case with too few
spare features, where the trip is long. Benign overfitting is the case with plenty. The
page [Lottery tickets: what pruning costs](../lottery-ticket/README.md) takes features
away and the trip gets longer.

## What is not shown

- **Deep networks.** The kernel is fixed in every theorem here. A network with moving
  features is **measured** in one setting, two layers, five seeds, and proved in the
  literature for high dimensions (Section 8). A theorem for it here would need the dynamics of
  the activation pattern under gradient descent, which Mathlib and this repository lack.
- **The exact damage for junk that is not Gaussian.** The value `n / (D − n − 1)` is
  **proved** for Gaussian features (Section 6). For other junk Theorem 3 gives the rate
  `1 / D` for one overlap, not the constant, and no theorem here bounds the damage summed
  over the training points.
- **That independent draws have the assumed second moments.** Theorem 3 takes the table of
  second moments as given. That random draws are near it is **measured**.
- **That the pattern lies along strong directions.** This is the one assumption left of
  "the signal is simple and the noise is not". It is a statement about the data and the
  features together. **Open** in general.
- **Junk that is related between inputs.** A shared part is **argued** and **measured** to
  cost `1 / n`. For junk related by nearness the sorting into benign, tempered and catastrophic
  is from the literature and rests on an approximation; no theorem here gives the damage.

## Run it yourself

```bash
cd book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying
python -m jupyter nbconvert --to notebook --execute --inplace junk_features.ipynb
```

Nothing is trained; it runs on a processor, and took 532 seconds on a busy machine (147
seconds for the first run's sections alone on a quieter one). The predictions were written
first, in [`PREDICTIONS-junk-features.md`](PREDICTIONS-junk-features.md) (checks C1 to C4,
hypotheses P1 to P5) and in
[`PREDICTIONS-fitting-the-noise-followup.md`](PREDICTIONS-fitting-the-noise-followup.md)
(checks C5 and C6, hypotheses P6 to P10). All checks of formulas passed and all ten
hypotheses held. One threshold failed: a control of C5 broke the cap for 32.8% of new
inputs, not more than 80% as predicted.

The two newer notebooks run on a processor: `related_junk.ipynb` (S1 and S2 held) and
`moving_features.ipynb`, about twelve minutes (B1 held, B2 and B3 failed).

## Check yourself

1. A noise direction has strength 0.02 and the junk adds 2. By what factor does the noise
   term at a new input fall? *(From 1 / 0.02 = 50 to 1 / 2.02 ≈ 0.5: about 100.)*
2. The signal direction has strength 400 and the junk adds 2. By how much does the signal
   term change? *(By at most 2 / 400 = 0.5%.)*
3. A kernel has strengths 50, 3, 1 and 0.5 with junk included. Noise of length 2 and an
   overlap of length 0.1: what is the cap on the damage? *(0.1 × 2 / 0.5 = 0.4.)*
4. 100 training points, 5 strong directions. What share of the label noise lies in the
   strong directions? *(5 / 100 = 5%.)*
5. 100 training points and 10 000 unrelated junk features. About how large is the damage
   per unit of noise variance? *(About 100 / 10 000 = 0.01.)*
6. Why do 10 000 copies of the same junk feature not help? *(They are one feature. The
   junk of a new input is then fully related to the junk of the training inputs, and
   Theorem 3 does not apply. Measured with 55 features
   written 58 times each: the damage is that of the 55.)*

## Key takeaways

- The fit at a new input divides each part of the labels by the strength of its
  direction; junk adds strength to every direction, so it caps the noise term at the
  overlap over the junk strength and changes the signal term by `c / λs` (**proved**).
- The junk can be uneven: the cap is the overlap times the noise over the smallest
  strength of the whole kernel (**proved**).
- The overlap that junk adds between a new input and a training input falls as one over
  the junk count, when the junk of different inputs is unrelated (**proved** for the
  second moments).
- Noise that is unrelated and equally large at every training point is spread evenly over
  directions, so `k` strong directions out of `n` hold `k / n` of it (**proved** for the
  second moments).
- **Measured**, 200 draws, one seed: the damage of 50 fitted noise labels is `n / (D − n − 1)` to 3.0% from 100 to 3 200 Gaussian junk features and peaks near `D = n` (12.90 at 45, 12.75 at 55); a strong signal keeps 99% of itself; uneven junk does twice the damage; ReLU features of a one-dimensional input leave a median damage of 37 however many there are, and there a ridge penalty or early stopping beats the exact fit.

## Our contributions

The results are known; the page adds proofs in Lean, its own measurements and one failed threshold.

- **Negative result.** A control of the cap on the damage was predicted to break the cap for more
  than 80% of new inputs. It broke it for 32.8%. **failed**.
- **New measurement.** Spare features that move together do not protect: with 3 200 random ReLU
  features of a one-dimensional input the median damage of fitted noise was 36.9 times the noise
  variance, against 0.016 for independent Gaussian junk (200 draws, one seed). **measured**.
- **New measurement.** A part of the junk that every input shares raised the damage of fitted
  noise from 0.016 to 0.036 at 3 200 features, near `1 / n + n / (D − n − 1)` (200 draws, one
  seed). **measured**.
- **New measurement.** A two-layer network fitted 4 to 10 flipped labels of 50 in 2 000
  dimensions and made no error on 10 000 clean test points (five seeds). **measured**.
- **Negative result.** Its first layer was predicted to move at least ten times its start and
  moved 7.8 to 9.3 times; in two dimensions the control could not fit the flipped labels.
  **failed**.
- **New proof in Lean.** The exact damage of fitted noise with Gaussian features,
  `noise_size² × n / (D − n − 1)`, a textbook value
  (`the_damage_of_fitting_noise_with_gaussian_features_is_n_over_d_minus_n_minus_one`). **proved**.
- **New proof in Lean.** Repeated features give the same shortest fit, and an orthogonal
  projection of rank `D` keeps the share `D / n` of even noise. Both are textbook facts. **proved**.
- **Known.** The sorting of overfitting into benign, tempered and catastrophic (Mallinar and
  others [@mallinar2022tempered]) and benign overfitting of two-layer networks in high dimensions
  (Frei and others [@frei2022benign]).
- **New proof in Lean.** Benign overfitting and the bound on the variance of the fit by the smallest
  eigenvalue of the kernel; the proofs checked by Lean (`benign_overfitting`,
  `the_damage_of_fitted_noise_is_at_most_overlap_times_noise_over_the_floor`) were written for
  this book. **proved**.
- **Known.** Benign overfitting of ridgeless regression and the tail features acting as a ridge
  (Bartlett, Long, Lugosi and Tsigler 2020 [@bartlett2020benign]).
- **Known.** The variance `n / (D − n − 1)` of the minimum-norm fit with Gaussian features and its
  peak at `D = n`, the double descent curve (Belkin, Hsu and Xu 2020 [@belkin2020twomodels]; Belkin et al. 2019).

## Bibliography

- [@zhang2017rethinking]
- [@bartlett2020benign]
- [@belkin2019reconciling]
- [@belkin2020twomodels]
- [@mallinar2022tempered]
- [@frei2022benign]
