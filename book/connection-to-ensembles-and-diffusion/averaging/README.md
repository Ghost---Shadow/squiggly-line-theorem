# Averages: ensembles, weight averaging and the ideal denoiser

**Proofs:** [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), [`ModeConnectivity.lean`](ModeConnectivity.lean), [`MovingAverage.lean`](MovingAverage.lean), [`TestTimeCompute.lean`](../../connection-to-transformers/test-time-compute/TestTimeCompute.lean), [`HeatBackwards.lean`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/HeatBackwards.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean), [`JensenAndDenoiserLimits.lean`](JensenAndDenoiserLimits.lean).
**Experiments:** [`averaging.ipynb`](averaging.ipynb), with its [predictions](PREDICTIONS-averaging.md) and [those for the later theorems](PREDICTIONS-averaging-proved-theorems.md).
**In the repository:** the fuller chapter is [Ensembles and the ideal denoiser](../ensembles-and-the-denoiser/README.md).

> **Why it matters.** One fact about squared error stands behind ensembles, weight averaging and
> diffusion models.
>
> **Where it fits.** The full page behind [Ensembles and the ideal
> denoiser](../ensembles-and-the-denoiser/README.md). [Mixing: graphs, noise schedules and
> guidance](../mixing/README.md) finds more averages in disguise.

> Under squared error, the best single guess is a weighted average. So an
> ensemble is never worse than its average member, and a diffusion model's
> ideal answer is an average of its training examples. At low noise that
> average is one example: a copy.

**How to read this page.** Section 1 says which three averages this is about, Section 2 does them
by hand. Sections 3 to 6 give the theorems, each in plain words, in Lean, with why it is true and a
graph of measured numbers. Section 7 says what to do with it. Read a theorem's plain words first and
its Lean statement only if you want the exact hypotheses.

**Prerequisites.** Squared error, a weighted average, and the softmax (positive shares that add to
one; see the chapter [Attention](../../fundamentals-attention/attention/README.md)).

**Markers.** Each claim is marked **proved** (a Lean theorem), **measured** (in the notebook, with
the number of seeds), **argued**, **recollected** (from the literature, not checked here) or
**open**. All measurements are small: tanh networks with one hidden layer of 64 units or a model
that is linear in its weights, 40 noisy training points from `sin(3x) + 0.5 sin(7x)`, on a CPU.

## 1. The idea

The squiggly line theorem says a line gets near the data by being steep. An average of lines is
never steeper than the steepest of them (**proved**, Section 4). So averaging the *outputs* of
models cannot add squiggle. Three well-known methods are averages:

| method | what is averaged |
|---|---|
| ensemble | the answers of several models |
| weight averaging, and the exponential moving average (EMA) | the weights of several models, or of one model at several steps |
| the ideal denoiser of a diffusion model | the training examples |

For the second one the word "output" matters. Averaging the weights of a network is not averaging
its outputs, and it *can* make a model steeper (for `a × b`, Theorem 9 in Section 5 **proves** that the
average of two fits lands above the target; steeper follows for a target of zero or more, **argued**).

## 2. By hand

**An ensemble.** Two models predict 8 and 14 for a label of 10, with share 0.5 each.

```
average prediction   =  0.5 × 8 + 0.5 × 14                =  11
error of the average =  (11 − 10)²                        =  1
average error        =  0.5 × (8 − 10)² + 0.5 × (14 − 10)² =  10
spread               =  0.5 × (8 − 11)² + 0.5 × (14 − 11)² =  9
```

`10 − 9 = 1`. The two models are off on opposite sides, and the average loses what they disagree on.

**Two sets of weights.** The model is `a × b` and the target is 1. Both `(2, 1/2)` and `(1/2, 2)`
fit it. Their average is `(1.25, 1.25)`, whose output is `1.5625`. Averaging two perfect fits
gave a wrong model, and a steeper one in `a × b × input` (the general case is Theorem 9).

**A denoiser.** The training examples are 0 and 4. A noisy input arrives at 1. At noise level 1
the scores are `−(1 − 0)² / 2 = −0.5` and `−(1 − 4)² / 2 = −4.5`, the shares are 0.982 and 0.018,
and the output is 0.07: nearly the nearest example. At noise level 10 the shares are 0.510 and
0.490 and the output is 1.96: nearly the plain average, 2.

![Three schematic panels drawn from the numbers of this section. Left: predictions 8 and 14, their average 11 and the label 10. Middle: the output of a times b along the straight line between two fits of 1; from (2, 1/2) to (1/2, 2) it rises to 1.5625, and to the mirror image it falls to 0. Right: examples 0 and 4 and a noisy input 1; at noise 1 the output sits at 0.07, at noise 10 at 1.96.](three-averages-by-hand.png)

*The three examples of this section, drawn (**proved** arithmetic, a schematic, not a measurement).*

## 3. The best single guess

This is the fact under all three averages. No theorem on this page has more dependencies (Theorem 10
has as many).

### Theorem 1: no guess beats the ideal denoiser

**In plain words.** A diffusion model is trained to remove noise: given a noisy input, return the
clean example that the noise was added to. It cannot know which one. Give each training example a
share that falls with its squared distance from the noisy input. Then no output has a smaller
share-weighted squared distance to the examples than the share-weighted average of the examples.

**Rests on 5 theorems of the repository:** `weighted_mean_is_the_best_single_guess`, `weighted_squared_distance_splits_at_the_mean`, `offsets_from_the_weighted_mean_cancel`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem ideal_denoiser_is_the_best_guess
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space)
    (other_output : Space) :
    let shares :=
      APPLY_SOFTMAX fun j =>
        -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)  -- Gaussian likelihood of each example
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let denoiser_spread := ∑ i, shares i * ‖examples i - denoised‖ ^ 2
    let other_spread    := ∑ i, shares i * ‖examples i - other_output‖ ^ 2
    denoiser_spread ≤ other_spread := by
```

*Read aloud:* with those shares, no other output is closer to the examples, on the share-weighted
squared distance, than the ideal denoiser.

**Why it is true.** The weighted squared distance to any point splits into the weighted squared
distance to the weighted average, plus the squared distance from the average to that point
(`weighted_squared_distance_splits_at_the_mean`). The first part does not depend on the point. The
second is zero only at the average. The denoiser is that average, with softmax shares
(`ideal_denoiser_equals_weighted_mean_of_examples`).

That these softmax shares are the right ones when the noise is Gaussian is Bayes' rule
(**recollected**, not proved here). A simulation agrees: over 4 million draws, the mean clean example
at five noisy values is within 1.53 standard errors of the formula, and the formula at three times
the noise level is off by up to 154 standard errors (**measured**, one seed; this simulation was not in
the predictions file).

![The weighted squared distance of 200 other guesses against their distance from the denoiser's output. All lie on the curve "spread at the average plus distance squared", above the diamond at distance zero.](the-mean-is-the-best-guess.png)

*200 other guesses at one noisy input. **Measured** over 300 inputs in the plane, 8 examples, 200
guesses each: none was better, and each lost by its squared distance (largest gap `1.1e-14`). The
denoiser at three times the noise level lost 0.66 on average.*

> **Key takeaway.** The best a denoiser can do under squared error is an average of the training examples.

## 4. Ensembles

### Theorem 2: error of the average = average error − spread

**In plain words.** Average the answers of several models. The squared error of the average is the
average squared error of the members, minus how far the members are spread round their average.
(This split is **recollected** as Krogh and Vedelsby 1995 [@krogh1995ensembles].)

**Rests on 1 theorem of the repository:** `weighted_squared_distance_to_a_centre_expanded`.

```lean
theorem error_of_the_average_equals_average_error_minus_spread
    (shares_sum_to_one : ∑ i ∈ member_set, shares i = 1)
    (label : ℝ) :
    let blend_error   := (BLEND member_set shares predictions - label) ^ 2
    let average_error :=
      ∑ i ∈ member_set, shares i * (predictions i - label) ^ 2
    let spread        :=
      ∑ i ∈ member_set, shares i *
        (predictions i - BLEND member_set shares predictions) ^ 2
    blend_error = average_error - spread := by
```

*Read aloud:* when the shares add to one, the blend's squared error is the members' average squared
error minus their spread round the blend.

**Why it is true.** Write the weighted sum of squared distances twice, once from the label and once
from the blend. Both contain the same sum of squares, and everything else cancels
(`weighted_squared_distance_to_a_centre_expanded`). The spread is the variance term of the chapter
[Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md).

![Squared vertical error against the input for 20 networks on a log scale: the members' average error in grey, their spread in green, the error of their average in orange, and black dots of average error minus spread lying on the orange line.](error-of-the-average-splits.png)

*20 networks from different starting weights, the same data (**measured**, one seed per network).
Averaged over 200 test points: members 0.0760, spread 0.0027, average 0.0733. The black dots are an
identity (largest gap `1.7e-16`); with shares adding to 1.5 the two sides differ by up to 1.44.*

> **Key takeaway.** What an ensemble gains is exactly its disagreement.

### Theorem 3: the ensemble is never worse than its average member

**In plain words.** The spread is a sum of squares, so it is never negative. With shares that are
not negative, the blend is at least as good as the members are on average. With every share
positive it is strictly better as soon as two members differ (**proved**, below).

**Rests on 2 theorems of the repository:** `error_of_the_average_equals_average_error_minus_spread`, `weighted_squared_distance_to_a_centre_expanded`.

```lean
theorem ensemble_error_is_at_most_average_member_error
    (shares_nonneg : ∀ i ∈ member_set, 0 ≤ shares i)
    (shares_sum_to_one : ∑ i ∈ member_set, shares i = 1)
    (label : ℝ) :
    let blend_error   := (BLEND member_set shares predictions - label) ^ 2
    let average_error :=
      ∑ i ∈ member_set, shares i * (predictions i - label) ^ 2
    blend_error ≤ average_error := by
```

*Read aloud:* with non-negative shares adding to one, the blend's squared error is at most the
average of the members' squared errors.

**Why it is true.** Theorem 2, with a spread that cannot be negative.

It says "average member", not "best member". One good member can beat the ensemble.

![Two log-log panels of the blend's error against the average member error. Left, equal shares: every dot is on or below the diagonal. Right, shares 2 and minus 1: most dots are above it.](the-blend-is-never-worse.png)

*Left: the 20 networks at 200 test points, never above the line (**measured**). Right, the control:
shares 2 and −1, which the theorem excludes, rise above it by up to 0.67.*

> **Key takeaway.** An equal-share ensemble cannot lose to its average member.

**Strictly better.** If every share is positive and two members predict differently, the blend's
error is below the average error.

```lean
theorem ensemble_of_differing_members_is_strictly_better_than_the_average_member
    (shares predictions : Members → ℝ)
    (shares_pos : ∀ i, 0 < shares i)
    (shares_sum_to_one : ∑ i, shares i = 1)
    (two_members_differ : ∃ i j, predictions i ≠ predictions j)
    (label : ℝ) :
    let blend_error := (BLEND Finset.univ shares predictions - label) ^ 2
    let average_error := ∑ i, shares i * (predictions i - label) ^ 2
    blend_error < average_error := by
```

*Read aloud:* positive shares and two differing predictions give a strict inequality.

**Why it is true.** One of the two differing members is away from the blend, so the spread of
Theorem 2 is above zero.

### Theorem 4: an average is no steeper than its steepest member

**In plain words.** Blend several models with shares that are not negative and add to one. The blend
changes no faster than the fastest of them is allowed to.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem average_slope_is_at_most_steepest_member
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {slope_limit : SlopeLimit}
    {lines : Members → Inputs → ℝ}
    (lines_are_bounded : ∀ i ∈ member_set, LipschitzWith slope_limit (lines i))
    (shares_nonneg : ∀ i ∈ member_set, 0 ≤ shares i)
    (shares_sum_to_one : ∑ i ∈ member_set, shares i = 1) :
    LipschitzWith slope_limit fun input =>
      ∑ i ∈ member_set, shares i * lines i input := by
```

*Read aloud:* if every member has slope at most `slope_limit`, so does their blend.

**Why it is true.** A step of the input moves each member by at most `slope_limit` times the step,
so the blend, a weighted average of those moves, cannot move further.

![Left: 20 fitted curves in grey, their average in purple, the target dotted and the training points. Right: bars of the largest slope of each member, all at or below 23.5, and of the average, 13.8.](the-average-is-no-steeper.png)

*The average has largest slope 13.8, the steepest member 23.5 (**measured**). With shares 2 and −1
the blend of two members is steeper than both in 64% of ordered pairs, the control.*

**Does the ensemble give back slope?** Each member fits the data by being squiggly in its own way,
and between the points the squiggles disagree. The guess was that the average cancels enough of them
to be at most 0.9 times as steep as a member on average, and fit the training data no worse. It
**failed** on the first half: 13.8 against a mean of 14.6, a ratio of 0.95 (the training error was
0.0655 against 0.0668). These members, which share their data, squiggle mostly in the same places.
That an ensemble gives back slope is **argued** and only weakly seen here.

> **Key takeaway.** Averaging outputs never adds slope, but it need not remove much.

### Theorem 5: more members stop paying

**In plain words.** Take samples that are each the truth, plus a shared bias, plus noise, and let
any two noises have a shared part `shared_share`. Averaging them removes only the unshared part of
the noise. Reading "samples" as ensemble members at one input is **argued**: it needs every member
to have the same noise variance and the same shared part.

**Rests on 1 theorem of the repository:** `bias_variance`.

```lean
theorem averaging_correlated_samples_stalls_at_the_shared_part
    {Samples : Type*} [Fintype Samples] [DecidableEq Samples] [Nonempty Samples]
    (noise : Outcomes → Samples → ℝ)
    (truth bias : ℝ)
    {noise_variance shared_share : ℝ}
    (noise_has_mean :
      ∀ sample, Integrable (fun outcome => noise outcome sample)
          sampling_distribution)
    (noise_mean_zero :
      ∀ sample, ∫ outcome, noise outcome sample ∂sampling_distribution = 0)
    (products_have_mean :
      ∀ sample other, Integrable
          (fun outcome => noise outcome sample * noise outcome other)
        sampling_distribution)
    (noise_is_correlated :
      ∀ sample other,
        ∫ outcome, noise outcome sample * noise outcome other
            ∂sampling_distribution
          = if sample = other then noise_variance
              else shared_share * noise_variance) :
    let sample_count : ℝ := Fintype.card Samples
    let average_of_samples : Outcomes → ℝ :=
      fun outcome => (∑ sample, (truth + bias + noise outcome sample)) / sample_count
    ∫ outcome, (average_of_samples outcome - truth) ^ 2 ∂sampling_distribution
      = bias ^ 2
        + noise_variance * (shared_share + (1 - shared_share) / sample_count) := by
```

*Read aloud:* the expected squared error is the squared bias, plus the noise variance times
`shared_share + (1 − shared_share) / count`.

**Why it is true.** Write the average of the noise and square it. There are `count` terms of a
sample with itself and all the rest are pairs, which carry only the shared part.

![Left: simulated mean squared error against the number of samples, on the formula with shared part 0.3, well above the dashed formula for independent samples. Right: the test error of blends of 1 to 20 trained networks, falling from 0.0760 to about 0.0734 by five members and flat after.](more-members-stop-paying.png)

*Left: 200,000 draws with bias 0.2 and shared part 0.3 match the formula to 0.15% (**measured**);
the formula for independent samples is 317% off at 20 samples, the control. Right: the 20 networks,
mean of 200 random subsets: 0.0760 with one, 0.0735 with five, 0.0733 with twenty.*

> **Key takeaway.** The floor of an ensemble is what its members share: bias and common mistakes.

### Other losses: log loss

**In plain words.** For two classes and cross-entropy, the loss is convex in the score (the
logit). So the loss of the average score is at most the average of the losses.

```lean
theorem log_loss_is_convex
    (label : ℝ) :
    let loss := GET_LOG_LOSS label
    ConvexOn ℝ Set.univ loss := by
```

*Read aloud:* the log loss, as a function of the score, is convex.

**Why it is true.** Its second derivative is the variance of a yes or no answer, never negative
(**argued** here; the Lean proof is in `CrossEntropy.lean`). The step from convexity to "average of
the losses" is Jensen's inequality:

```lean
theorem log_loss_of_the_average_score_is_at_most_the_average_loss
    (shares scores : Members → ℝ)
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_sum_to_one : ∑ i, shares i = 1)
    (label : ℝ) :
    let average_score := ∑ i, shares i * scores i
    let loss_of_average := GET_LOG_LOSS label average_score
    let average_of_losses := ∑ i, shares i * GET_LOG_LOSS label (scores i)
    loss_of_average ≤ average_of_losses := by
```

*Read aloud:* with non-negative shares adding to one, the loss of the average score is at most the
average of the losses.

Averaging *probabilities* cannot lose either, because `−log` is convex:

```lean
theorem log_loss_of_the_average_probability_is_at_most_the_average_loss
    (shares probabilities : Members → ℝ)
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_sum_to_one : ∑ i, shares i = 1)
    (probabilities_pos : ∀ i, 0 < probabilities i) :
    let average_probability := ∑ i, shares i * probabilities i
    let loss_of_average := -log average_probability
    let average_of_losses := ∑ i, shares i * -log (probabilities i)
    loss_of_average ≤ average_of_losses := by
```

*Read aloud:* `−log` of the average probability is at most the average of the `−log`s.

![Loss of the average score of 20 members against their average loss, 2,000 points: all below the diagonal.](log-loss-of-the-average-score.png)

*20 random score functions, 2,000 points (**measured**): mean loss 1.39 for the members, 0.74 for
the average score, 0.70 for the average probability; neither was ever above the members' average.
Shares 2 and −1 rose above it by up to 7.9. Random scores disagree far more than trained models do,
so the size of the gain says nothing about real ensembles.*

> **Key takeaway.** Averaging logits cannot lose on log loss against the average member.

### Samples of one model, at test time

The members of an ensemble can also be samples of one trained model, drawn when it is used:
dropout left on, or answers sampled at a temperature. The average keeps the bias of the model and
divides only the noise by the count. If the samples are used as tries for a checker, or vote, the
arithmetic changes: for a vote of `k` independent samples that are each right with chance
`p ≥ 1/2`, the majority is not right with chance at most `exp(−2k (p − 1/2)²)` (**proved**):

```lean
theorem majority_of_any_number_of_samples_is_wrong_with_chance_at_most_hoeffding
    {Outcomes : Type*} [MeasurableSpace Outcomes]
    (chance : Measure Outcomes) [IsProbabilityMeasure chance]
    (right : ℕ → Outcomes → ℝ)
    (right_chance : ℝ) (beats_a_coin : 1 / 2 ≤ right_chance)
    (answers_are_measurable : ∀ k, AEMeasurable (right k) chance)
    (answers_are_yes_or_no : ∀ k, ∀ᵐ outcome ∂chance, right k outcome ∈ Set.Icc (0 : ℝ) 1)
    (each_is_right_with_the_chance : ∀ k, ∫ outcome, right k outcome ∂chance = right_chance)
    (answers_are_apart : iIndepFun right chance)
    (vote_count : ℕ) :
    let majority_is_not_right :=
      {outcome | ∑ k ∈ Finset.range vote_count, right k outcome ≤ vote_count / 2}
    chance.real majority_is_not_right
      ≤ Real.exp (-(2 * vote_count * (right_chance - 1 / 2) ^ 2)) := by
```

A small dropout network, one data set, 3 seeds, **measured**: the error of the average of `k`
samples followed `bias² + v / k`, and an exact checker picking the best of 64 had less than a
sixth of the error of their average. The page
[Test-time compute](../../connection-to-transformers/test-time-compute/README.md) takes up votes, checkers, loops and one budget.

![Left, the truth, the average of 200 dropout samples of a small network and its output with dropout off. Right, the mean squared error of the average of k samples against k, on the line bias squared plus v over k.](../../connection-to-transformers/test-time-compute/ttc-network-samples.png)

> **Key takeaway.** Averaging samples removes noise, never the model's bias.

## 5. Weight averaging and the moving average

Ten models cost ten times the compute at test time. Averaging their weights gives one model. This is
done along one training run (**recollected**: Izmailov et al. 2018 [@izmailov2018averaging]; an
exponential moving average with decay 0.9999 in diffusion models, Ho et al. 2020
[@ho2020denoising]), or across several fine-tuned copies (**recollected**: "model soups", Wortsman et
al. 2022 [@wortsman2022soups]).

### Theorem 6: for a model linear in its weights, averaged weights are an ensemble

**In plain words.** If the output is linear in the weights, averaging the weights is averaging the
outputs (`averaging_weights_is_averaging_lines`), so the averaged weights are at least as good as
their members are on average. A moving average is such an average, with shares
`(1 − decay) × decay^age` divided by their total (the shares are **proved** in Theorem 7; that
dividing by the total then meets the conditions of this theorem, weight by weight, is **argued**).

**Rests on 4 theorems of the repository:** `ensemble_error_is_at_most_average_member_error`, `averaging_weights_is_averaging_lines`, `error_of_the_average_equals_average_error_minus_spread`, `weighted_squared_distance_to_a_centre_expanded`.

```lean
theorem averaged_weights_error_is_at_most_average_member_error
    (features : FeatureMap Inputs Weights)
    (member_set : Finset Members)
    {shares : Members → ℝ}
    (member_weights : Members → Weights)
    (shares_nonneg : ∀ i ∈ member_set, 0 ≤ shares i)
    (shares_sum_to_one : ∑ i ∈ member_set, shares i = 1)
    (input : Inputs)
    (label : ℝ) :
    let averaged_weights := ∑ i ∈ member_set, shares i • member_weights i
    let soup_error :=
      (EVALUATE_LIFTED_MODEL features averaged_weights input - label) ^ 2
    let average_member_error :=
      ∑ i ∈ member_set, shares i *
        (EVALUATE_LIFTED_MODEL features (member_weights i) input - label) ^ 2
    soup_error ≤ average_member_error := by
```

*Read aloud:* the squared error of the model with the averaged weights is at most the average of the
members' squared errors.

**Why it is true.** The output of the averaged weights *is* the average output. Apply Theorem 3.

![Two panels of the output of averaged weights against the average output. Left, a linear model: all points on the diagonal. Right, networks: a curve far from the diagonal.](averaged-weights-against-averaged-outputs.png)

*20 fits, each to its own resample of the data (**measured**). Linear model: the two outputs differ
by `2.8e-15` (true by construction, since the output is linear in the weights; not evidence), and the averaged weights have test error 0.048 against 0.073 for the average member.
The control, the 20 networks: they differ by up to 1.09, and the averaged weights have test error
0.26 against 0.076, more than three times worse.*

![Test error against step for a linear model trained on minibatches: the last weights jump about, the moving average is smooth and stays below the share-weighted error of the iterates.](moving-average-under-its-bound.png)

*A moving average with decay 0.99 over 500 noisy steps of a linear model (**measured**): it predicts
the share-weighted average of the iterates' outputs (gap `9e-16`, true by construction for the same
reason) and stays under their
share-weighted error. The control, leaving out the division by the total of the shares after 50
steps (the total is then 0.39), is off by up to 0.63.*

> **Key takeaway.** Where the model is linear in its weights, a weight average is as safe as an ensemble.

### Theorem 7: what a moving average holds

**In plain words.** Start the average at zero. At every step keep `decay` times the old average and
add `1 − decay` times the current weight. Then the average is a weighted sum of the past weights:
the weight of `age` steps ago counts `(1 − decay) × decay^age`. These shares do not add to one. They
add to `1 − decay^steps`.

**Rest on:** the sum on no other theorem of the repository, the total on the sum,
`moving_average_is_a_weighted_sum_of_the_past_weights`.

```lean
theorem moving_average_is_a_weighted_sum_of_the_past_weights
    (decay : ℝ)
    (weights_at : ℕ → ℝ)
    (step_count : ℕ) :
    let share_of := fun step : ℕ => (1 - decay) * decay ^ (step_count - 1 - step)
    GET_MOVING_AVERAGE decay weights_at step_count
      = ∑ step ∈ Finset.range step_count, share_of step * weights_at step := by
```

*Read aloud:* the step-by-step average equals the sum of every past weight times its share.

```lean
theorem moving_average_shares_add_to_one_minus_decay_to_the_steps
    (decay : ℝ)
    (step_count : ℕ) :
    let share_of := fun step : ℕ => (1 - decay) * decay ^ (step_count - 1 - step)
    ∑ step ∈ Finset.range step_count, share_of step = 1 - decay ^ step_count := by
```

*Read aloud:* the shares add to one minus `decay` to the number of steps.

**Why it is true.** A new step multiplies every older share by `decay` and adds the newest weight
with share `1 − decay`; this is induction on the number of steps. The total is the moving average of
weights that are all 1.

**So divide by `1 − decay^steps`.** The missing `decay^steps` sits on the zero the average started
at. Dividing by the total gives shares that add to one (the bias correction used by the Adam
optimiser). The statements are for one weight and a start at zero; for many weights apply them
weight by weight (**argued**). A start at the initial weights is not proved: there the missing share
would sit on the initial weights (**argued**).

![Two panels. Left: the share of each past weight against its age after 60 steps for decays 0.9 and 0.97, dots from running the update step by step lying on the formula's curves. Right: the total of the shares against the number of steps for decays 0.99, 0.999 and 0.9999, rising from near zero to one, later for a larger decay.](who-is-in-a-moving-average.png)

*200 runs with random decay and length (**measured**, one seed): the step-by-step average and the
sum differ by at most `2.2e-16`, and the total is `1 − decay^steps` to `4.4e-16`. The total is 0.395
at decay 0.99 after 50 steps and 0.259 at decay 0.9999 after 3,000. The controls fail: shares one
step too old are off by up to 1.87, and "the shares add to one" is off by up to 0.69.*

> **Key takeaway.** A moving average started at zero is too small by the factor `1 − decay^steps`: divide by it.

### Theorem 8: for a network it is not the same

**In plain words.** Take the smallest "network", `a × b`. Two fits of the same target, joined by a
straight line: a fraction of the way along, the output is off by
`fraction × (1 − fraction) × (first_a − second_a) × (first_b − second_b)`.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem two_layer_hill_exactly
    {first_a first_b second_a second_b target : ℝ}
    (first_fits : first_a * first_b = target)
    (second_fits : second_a * second_b = target)
    (fraction : ℝ) :
    let blended_a      := (1 - fraction) * first_a + fraction * second_a
    let blended_b      := (1 - fraction) * first_b + fraction * second_b
    let output         := blended_a * blended_b
    let hill           :=
      fraction * (1 - fraction)
        * ((first_a - second_a) * (first_b - second_b))  -- largest halfway along, zero at both fits
    let expected_output := target - hill
    output = expected_output := by
```

*Read aloud:* between two fits, the output is the target minus that product.

**Why it is true.** Multiply out. When the two bracketed differences have opposite signs, the
product is negative and the output rises above the target: that is how the average of two fits gets
steeper (Theorem 9). Halfway between a fit and its mirror image, `(−a, −b)`, the output is exactly zero
(`halfway_to_the_mirror_image_everything_is_lost`).

![Left: the output on the line against the formula for 1,000 pairs of fits, on the diagonal. Right: test error along the line between two trained networks; with independent starts it rises to about 0.34 in the middle, with a shared start it stays near 0.065.](the-hill-between-two-fits.png)

*Left: 1,000 random pairs, largest gap `4.4e-16`; with a second end that does not fit, the gap is up
to 0.50, the control. Right: 10 pairs of trained networks, median. Independent starts: test error
0.066 at the ends, 0.343 for the averaged weights. Copies of one network that shared their first 500
steps: 0.069 at the ends, 0.063 for the average. The barrier was predicted to be at most a fifth; it
was below zero (**measured**).*

That weight averaging works when the copies are close enough for the network to behave like a linear
model between them is **argued**; that a shared start gives this is **recollected** (Neyshabur et al.
2020 [@neyshabur2020transferred]; Frankle et al. 2020 [@frankle2020linear]). Networks from separate
starts can sometimes be joined after their hidden units are matched up (**recollected**: Entezari et
al. 2021 [@entezari2022role]; Ainsworth et al. 2022 [@ainsworth2023git]). The chapter
[Mode connectivity](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) goes
further.

> **Key takeaway.** Average the weights of copies that share a start, never of strangers.

### Theorem 9: a blend of two crossed fits is above the target

**In plain words.** Take two fits of `a × b` to the same target, one with the larger first weight
and the other with the larger second weight. Every blend of the two sets of weights, strictly
between them, has an output above the target.

**Rest on:** the formula on no other theorem of the repository, the inequality on the formula,
`blend_of_two_fits_of_a_product_misses_by_the_product_of_the_gaps`.

```lean
theorem blend_of_two_fits_of_a_product_misses_by_the_product_of_the_gaps
    {first second other_first other_second target : ℝ}
    (first_fit : first * second = target)
    (second_fit : other_first * other_second = target)
    (share : ℝ) :
    let blended_first  := share * first + (1 - share) * other_first
    let blended_second := share * second + (1 - share) * other_second
    blended_first * blended_second
      = target
        - share * (1 - share) * (first - other_first) * (second - other_second) := by
```

*Read aloud:* the blended output is the target minus `share × (1 − share)` times the gap of the
first weights times the gap of the second weights.

```lean
theorem blend_of_two_crossed_fits_is_above_the_target
    {first second other_first other_second target : ℝ}
    (first_fit : first * second = target)
    (second_fit : other_first * other_second = target)
    (fits_are_crossed : (first - other_first) * (second - other_second) < 0)
    {share : ℝ}
    (share_pos : 0 < share)
    (share_lt_one : share < 1) :
    let blended_first  := share * first + (1 - share) * other_first
    let blended_second := share * second + (1 - share) * other_second
    target < blended_first * blended_second := by
```

*Read aloud:* if the two gaps have opposite signs and the share is strictly between 0 and 1, the
blended output is above the target.

**Why it is true.** The first statement is Theorem 8's formula, written with the share of the first
fit: multiply out and use both fits. In the second, `share × (1 − share)` is positive and the
product of the gaps is negative, so something positive is added to the target.

**Above is not always steeper.** For a target of zero or more, above the target means larger in
size, so `a × b × input` is steeper than both fits (**argued**, one step from the theorem). For a
negative target it need not be: `(2, −0.5)` and `(−0.5, 2)` both give −1, their midpoint gives 0.56,
which is above −1 and less steep.

![Two panels. Left: the output of blended weights against the share of the first fit; two pairs of crossed fits of 1 rise above the line at 1, and a pair of crossed fits of minus 1 rises above the line at minus 1 to 0.56. Right: blended output minus target against the product of the two gaps for 10,000 pairs: above zero where the gaps have opposite signs, below zero where they have the same sign.](crossed-fits-blend-above-the-target.png)

*10,000 random pairs of fits, targets from −3 to 3 (**measured**, one seed): the formula holds to
`7.1e-15`; all 5,050 crossed pairs were above the target at a random share. The controls: with
`share²` in place of `share × (1 − share)` the formula is off by up to 165, and none of the 4,950
pairs with gaps of the same sign was above the target.*

> **Key takeaway.** An average of the weights of two perfect fits can be wrong, and, for a target of zero
> or more, steeper than both.

### A moving average on a noisy run

![Test error against step for 10 networks, median, log scale: the last weights jump about 0.09, the moving average with decay 0.99 stays near 0.05, and the average with decay 0.9999 started at the initial weights stays near 1.](moving-average-on-a-noisy-run.png)

10 networks, batch 4, Adam with step 0.03, 3,000 steps (**measured**, medians of 10 seeds).

- **Decay 0.99, divided by the total of the shares.** Final test error 0.057 against 0.068 for the
  last weights. The prediction was at most 0.8 times as much and it was 0.84 times: **failed**,
  although the direction held. The last weights jump from step to step, so a single final step is a
  noisy comparison.
- **Decay 0.9999, started at the initial weights, not divided.** After 3,000 steps the initial
  weights still hold `0.9999^3000 = 0.74` of the average (arithmetic). Its test error was 0.90, 13
  times that of the last weights (the prediction, at least twice, held).

> **Key takeaway.** A moving average needs a window shorter than the run, or a bias correction (the
> missing share at a start from zero is **proved**, Theorem 7).

## 6. The ideal denoiser, and why it means memorising

Theorem 1 says the best denoiser is an average of the training examples. Seen as a model, it is one
attention head: the query is the noisy input, the tokens are the training examples, the score is
minus the squared distance over twice the squared noise level. The longer account is
[A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md).

### Theorem 10: its output never leaves the examples

**In plain words.** The output always lies in the smallest region without dents that holds all
training examples (their convex hull).

**Rests on 5 theorems of the repository:** `attention_output_lies_among_the_values`, `attention_stays_inside_a_region_with_no_dents`, `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem ideal_denoiser_stays_inside_the_examples
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let hull     := convexHull ℝ (Set.range examples)
    denoised ∈ hull := by
```

*Read aloud:* the denoised point is in the convex hull of the examples.

**Why it is true.** The shares are positive and add to one, so the output is a blend of the examples.

![The output of the ideal denoiser for five examples on a line against the noisy input at noise levels 0.3, 1 and 3: a staircase, a smooth S-curve and a gentle slope, all between the smallest and largest example.](the-output-stays-inside-the-examples.png)

*From the formula. **Measured** over 3,000 random cases: no output left the interval of the
examples. The control, weights not divided by their sum, left it in 1,004 cases, one third. The
prediction was more than half: **failed** as a prediction about the control, which still shows the
division is needed.*

> **Key takeaway.** An exact denoiser can only blend what it was shown.

### Theorem 11: at low noise it returns a copy

**In plain words.** Suppose one example is nearer to the noisy input than every other, by `margin`
in squared distance. Then the output is within a distance of that example that shrinks like
`exp(−margin / (2 × noise_level²))`.

**Rests on 4 theorems of the repository:** `cold_softmax_picks_the_top_score`, `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem ideal_denoiser_at_low_noise_returns_the_nearest_example
    [DecidableEq Examples]
    {examples : Examples → Space}
    {noisy_input : Space}
    {nearest : Examples}
    {margin noise_level width : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (nearest_leads : ∀ j, j ≠ nearest →
      ‖noisy_input - examples nearest‖ ^ 2 + margin
        ≤ ‖noisy_input - examples j‖ ^ 2)
    (examples_are_within_the_width :
      ∀ j, ‖examples j - examples nearest‖ ≤ width) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let miss     := ‖denoised - examples nearest‖
    let tail := Real.exp (-margin / (2 * noise_level ^ 2))
    let others_share_bound := (Fintype.card Examples - 1) * tail  -- at most this much weight is off the nearest example
    miss ≤ width * others_share_bound := by
```

*Read aloud:* the miss is at most the width of the data times the number of other examples times
that exponential.

**Why it is true.** All the other shares together are at most `(count − 1)` times the exponential,
and each pulls the output by at most `width`.

![Log-log scatter of the distance from the nearest example against the bound, 2,000 random cases, every dot below the diagonal.](low-noise-returns-the-nearest-example.png)

*Random examples in the plane (**measured**): the miss was at most 0.37 of the bound in 1,410 cases
with a bound above `1e-12`. The control, an input equally near two examples (margin zero), stayed half
their distance from both at every noise level.*

> **Key takeaway.** As the noise goes to zero, the best denoiser copies its training set.

### The other end: high noise

With a lot of noise every example gets about the same share, and the output tends to the plain
average of the training set (**proved**):

```lean
theorem ideal_denoiser_at_high_noise_tends_to_the_plain_average
    (examples : Examples → Space)
    (noisy_input : Space) :
    let plain_average := ∑ i, (Fintype.card Examples : ℝ)⁻¹ • examples i
    Tendsto (fun noise_level => DENOISE_IDEALLY noise_level examples noisy_input)
      atTop (𝓝 plain_average) := by
```

*Read aloud:* as the noise level grows without limit, the output tends to the mean of the examples.

At the other end, with several examples equally nearest, the output tends to *their* average; with
one nearest example that is a copy of it (**proved**):

```lean
theorem ideal_denoiser_at_low_noise_tends_to_the_average_of_the_nearest
    (examples : Examples → Space)
    (noisy_input : Space)
    (nearest_ones : Finset Examples)
    (least_square : ℝ)
    (nearest_ones_nonempty : nearest_ones.Nonempty)
    (nearest_are_at_the_least :
      ∀ i ∈ nearest_ones, ‖noisy_input - examples i‖ ^ 2 = least_square)
    (others_are_further :
      ∀ i ∉ nearest_ones, least_square < ‖noisy_input - examples i‖ ^ 2) :
    let nearest_average := ∑ i ∈ nearest_ones, (nearest_ones.card : ℝ)⁻¹ • examples i
    Tendsto (fun noise_level => DENOISE_IDEALLY noise_level examples noisy_input)
      (𝓝[>] 0) (𝓝 nearest_average) := by
```

*Read aloud:* if the examples of one set are all at the least squared distance and every other is
further, then as the noise goes to zero the output tends to the mean of that set.

**Why it is true.** Divide every weight by the weight of a nearest example. Much noise sends every
weight to one; little noise keeps the nearest at one and sends the rest to zero.

**Measured** with 8 examples in the plane: the distance to the plain
average fell 100.0 times when the noise went from 10 to 100 widths of the data, as `1 / noise²`
would.

![Distance from the plain average against the noise level on log scales: flat at low noise, then falling along a dashed line of 1 over noise squared.](high-noise-gives-the-plain-average.png)

*8 examples, 200 noisy inputs, one seed.*

> **Key takeaway.** Much noise gives the mean of the data; little noise gives the mean of the nearest examples.

### Do real models copy?

A sampler starts at pure noise and lowers the noise step by step, moving towards the denoiser's
output each time. With the ideal denoiser, does it only return training points? And with a network?

![Two scatter plots in the plane. With the ideal denoiser all 500 samples sit inside the circles of the 8 training points. With a small trained network the samples spread into streaks between the points; 49.6% are within 0.05 of a training point.](copies-or-something-new.png)

*8 training points, 500 samples, 200 noise levels from 10 to 0.002 (**measured**, one seed). A copy
is a sample within 0.05 of a training point (distance in the plane). Ideal denoiser: 100% copies,
median distance 0.0025. A trained network with two hidden layers of 64: 49.6% copies, median 0.051.
The prediction, at most half, held by less than half a percent: with one seed, read it as "about
half".*

A model that reached its training target exactly would return copies here, and at low noise it
would be very steep between examples. So a model that makes new samples has not reached the target
(**argued**). A slope limit is one reason it cannot: a model with slope at most `slope_limit` misses
the ideal denoiser of two examples by at least
`half_gap × tanh(half_gap × reach / noise_level²) − slope_limit × reach`
(`a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples`, **proved**; the statement
is on the page linked above).

![Worst vertical miss of 200 random networks and of straight lines against their slope limit, all on or above the proved floor, which starts at 0.72 and falls to zero near 19.](a-slope-limit-misses-the-denoiser.png)

*Examples −1 and 1, noise 0.2 (**measured**): all 200 rescaled random networks were at or above the
floor, and a straight line of slope 1 sits exactly on it (0.722).*

What a network draws in place of the ideal denoiser, and why the result looks like a new image, is
**open**. Recollected accounts: diffusion models copy more when the training set is small for the
model (Gu et al. 2025 [@gu2025memorization]), and the limited view and weight sharing of
convolutions let them stitch new images from local pieces (Kamb and Ganguli 2025
[@kamb2025analytic]).

### Where the sampler can end

Write one step of the sampler as `x' = D + (s'/s) × (x − D)`, where `D` is the denoiser's output
at noise level `s` and `s'` is the next level. "With the ideal denoiser the sampler ends at a
training example" is **false** for every start: between two examples, a start exactly half way
never moves (**proved**).

```lean
theorem sampler_started_half_way_between_two_examples_stays_there
    (half_gap : ℝ)
    (noise_levels points : ℕ → ℝ)
    (run : IS_A_SAMPLER_RUN
      (fun noise_level input =>
        DENOISE_IDEALLY noise_level (TWO_EXAMPLES half_gap) input)
      noise_levels points)
    (starts_half_way : points 0 = 0) :
    ∀ k, points k = 0 := by
```

*Read aloud:* a run that starts half way between two examples is half way at every step.

What is true: if a run converges and its limit has one nearest example, the limit **is** that
example, for any number of examples in any dimension (**proved**). So a run cannot settle
anywhere between examples except at a tie.

```lean
theorem sampler_limit_with_one_nearest_example_is_that_example
    {Examples Space : Type*} [Fintype Examples] [Nonempty Examples]
    [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (examples : Examples → Space)
    (noise_levels : ℕ → ℝ)
    (points : ℕ → Space)
    (limit : Space)
    (nearest : Examples)
    (levels_pos : ∀ k, 0 < noise_levels k)
    (levels_fall : ∀ k, noise_levels (k + 1) ≤ noise_levels k)
    (levels_vanish : Tendsto noise_levels atTop (𝓝 0))
    (run : IS_A_SAMPLER_RUN
      (fun noise_level input => DENOISE_IDEALLY noise_level examples input)
      noise_levels points)
    (points_converge : Tendsto points atTop (𝓝 limit))
    (one_nearest :
      ∀ j, j ≠ nearest → ‖limit - examples nearest‖ < ‖limit - examples j‖) :
    limit = examples nearest := by
```

*Read aloud:* for positive noise levels falling to zero, a convergent run whose limit is strictly
nearest to one example converges to that example.

That a run converges at all is proved for two examples on a line, from every start but the middle
(here the right-hand side; the left is the mirror image):

```lean
theorem sampler_with_two_examples_on_a_line_ends_at_the_one_on_its_side
    (half_gap : ℝ)
    (noise_levels points : ℕ → ℝ)
    (half_gap_pos : 0 < half_gap)
    (levels_pos : ∀ k, 0 < noise_levels k)
    (levels_fall : ∀ k, noise_levels (k + 1) ≤ noise_levels k)
    (levels_vanish : Tendsto noise_levels atTop (𝓝 0))
    (run : IS_A_SAMPLER_RUN
      (fun noise_level input =>
        DENOISE_IDEALLY noise_level (TWO_EXAMPLES half_gap) input)
      noise_levels points)
    (starts_on_the_right : 0 < points 0) :
    Tendsto points atTop (𝓝 half_gap) := by
```

*Read aloud:* with examples at `−a` and `a`, every run started above zero ends at `a`.

**Why it is true.** The offsets from a target shrink by `s'/s` at each step, and these factors
multiply to zero, so the point goes where the denoiser's outputs go. With more than two examples,
convergence from a typical start is **open** here; the figure under "Do real models copy?" is its measurement.

![Seven sampler paths with examples at minus 1 and 1, against a noise level falling from 10 to 0.002. The path started at 0 stays at 0; the three above it end at 1 and the three below at minus 1.](sampler-paths-to-two-examples.png)

*Examples −1 and 1, the ideal denoiser, 200 noise levels (**measured**; an illustration of the theorems,
not evidence for them). The start half way stays; the others end within 0.005 of the example on their side.*

> **Key takeaway.** A converging run of the exact sampler can only stop on a training example, or at a
> tie between examples.

## 7. What to do with it

- **Use an ensemble if you can pay for it** (Lakshminarayanan et al. also use it for
  uncertainty, **recollected** [@lakshminarayanan2017ensembles]). Under squared error it cannot be
  worse than the average member (**proved**). Average logits under log loss (**proved**).
- **Measure the spread on validation data before buying more members.** The gain equals the spread
  (**proved**). Members that differ only in their starting weights cut the test error by 4% here
  (0.0760 to 0.0733); linear models fitted to different resamples cut it by 34% (0.073 to 0.048)
  (**measured**, two different model classes, so not a like-for-like comparison).
- **Stop adding members when the curve flattens.** Here five were enough (**measured**). The floor
  is what the members share (**proved** for correlated samples).
- **Do not average the weights of separately trained networks.** Here it made the model 3 to 5 times
  worse (**measured**). Average copies that share a start, and check the averaged model on validation
  data (**measured** and **recollected**). In the model `a × b` the damage has an exact formula, and
  crossed fits always blend to above the target (**proved**, Theorems 8 and 9).
- **With a moving average, check the window against the run.** The window is about
  `1 / (1 − decay)` steps (**argued**). Started at zero, its shares add to `1 − decay^steps`: divide
  by that (**proved**, Theorem 7). Started at the initial weights, they keep `decay^steps` of the
  average (**argued**): start at zero and divide, or start later (**measured**: 13 times worse with
  decay 0.9999 over 3,000 steps).
  Compare it with the last weights on validation data; here it was 16% better (**measured**).
- **For a diffusion model, compare samples with the nearest training item.** The exact denoiser
  copies (**proved** at low noise), and whether your network does is something to measure, not
  assume.
- **Do not count on an ensemble to smooth your model.** It never adds slope (**proved**) but here
  removed little (**measured**).

## 8. How this meets the squiggly line

The theorem says a line gets near the data by being steep, and an average of outputs is no steeper
than the steepest of its members (**proved**). The ensemble keeps the nearness of its members at the
data and, at best, gives back some of the slope they paid for it (**argued**). The denoiser's shares
are set by distance to the training set, the subject of
[Signed distance functions](../../connection-to-the-shape-of-a-network/signed-distance/README.md): it
pulls a noisy point toward the data by an amount that depends on how near the data is (**argued**).
And it is very steep between examples at low noise, which a model with a slope limit cannot draw
(**proved** for two examples).

## 9. What is not shown

- **The shares.** That the Bayes weights are the softmax is recollected (a simulation agrees).
- **Sampling.** That a run of the sampler converges from a typical start with more than two
  examples is measured, not proved. The obstacle: the outputs depend on where the run is, and no
  bound here keeps a run away from the ties between examples.
- **Why real diffusion models make new images.** Open.
- **Weight averaging for networks.** Only the linear case and the two-weight model `a × b` are proved. The
  trained-network results are one small task.
- **The moving average.** The sum and the total of its shares are proved for one weight and a start
  at zero (Theorem 7). A start at the initial weights, the window of `1 / (1 − decay)` steps and the
  joining with Theorem 6 are not in Lean.
- **Ensembles give back slope.** Argued; the measured prediction failed.

## 10. Run it yourself

[`averaging.ipynb`](averaging.ipynb) holds every check and draws every figure; the numbers are saved
in `averaging_results.json`. It takes about a minute and a half on a CPU. From this folder:

```
jupyter nbconvert --to notebook --execute --inplace averaging.ipynb
```

Three checks failed against their [predictions](PREDICTIONS-averaging.md) and are reported above:
the slope of the ensemble (0.95, predicted at most 0.9), the moving average (0.84, predicted at most
0.8) and the control of Theorem 10 (one third left the interval, predicted more than half).

## 11. Check yourself

1. Two models predict 2 and 5 for a label of 3, shares one half each. What are the blend's error,
   the average error and the spread?
2. A moving average with decay 0.999 starts at the initial weights and runs for 1,000 steps. What
   share of it is still the initial weights?
3. What does `a × b` output at the average of the fits `(3, 1/3)` and `(1/3, 3)` of the target 1?
4. The ideal denoiser sees a noisy input half way between the examples 0 and 4. What does it return?

5. A moving average with decay 0.9 starts at zero and sees the weight 5 at each of two steps. What
   is it, and what is it after dividing by the total of the shares?
6. Both `(3, 1)` and `(1, 3)` fit the target 3. Is their midpoint above or below 3?

**Answers.** (1) The blend is 3.5, its error 0.25. The average error is `(1 + 4) / 2 = 2.5`, the
spread `2.25`, and `2.5 − 2.25 = 0.25`. (2) `0.999^1000`, about 0.37. (3) Both weights become
`5/3`, so the output is `25/9`, about 2.78; by the formula, `1 − 1/4 × (8/3) × (−8/3) = 25/9`.
(4) 2: the two scores are equal (`attention_with_equal_scores_is_the_plain_average`). (5) 0.5
after one step, 0.95 after two; the total of the shares is `1 − 0.9² = 0.19`, and `0.95 / 0.19 = 5`
(Theorem 7). (6) Above: the gaps are 2 and −2, so the fits are crossed, and the midpoint `(2, 2)`
gives 4 (Theorem 9).

## Key takeaways

- The best single guess under squared error is a weighted average.
- An ensemble gains exactly what its members disagree on, and is never worse than the average one.
- An average of outputs is no steeper than its steepest member. An average of network weights can be.
- Weight averages are safe for models linear in their weights (proved), and in practice for copies
  that share a start (measured, recollected).
- A moving average started at zero holds `1 − decay^steps` of a whole average (proved): divide by it.
- Two crossed fits of `a × b` blend to above the target (proved).
- The exact denoiser is an average of the training examples, and at low noise a copy of one.

## Our contributions

The results are known; the page adds three failed predictions, a measurement and proofs in Lean.

- **Negative result.** The average of 20 fitted networks was predicted to be at most 0.9 times as
  steep as a member on average. It was 0.95 times as steep. **failed**.
- **Negative result.** A moving average with decay 0.99 was predicted to have at most 0.8 times the
  test error of the last weights. It had 0.84 times (medians of 10 seeds). **failed**.
- **Negative result.** A control for the denoiser, weights not divided by their sum, was predicted
  to leave the interval of the examples in more than half of 3 000 cases. It left it in one third.
  **failed**.
- **New measurement.** Averaging the weights of two trained networks raised the test error from
  0.066 to 0.343 with independent starts, and left it at 0.063 against 0.069 when the two shared
  their first 500 steps (medians of 10 pairs). **measured**.
- **New proof in Lean.** The floor of an average of correlated samples and the error along the line
  between two fits of `a × b`; the proofs checked by Lean
  (`averaging_correlated_samples_stalls_at_the_shared_part`, `two_layer_hill_exactly`) were
  written for this book. **proved**.
- **New proof in Lean.** Jensen's step for an averaged log loss, the two noise limits of the ideal
  denoiser, and that a convergent run of the sampler with the ideal denoiser can end only at a
  training example or a tie; the proofs checked by Lean
  (`sampler_limit_with_one_nearest_example_is_that_example`,
  `ideal_denoiser_at_high_noise_tends_to_the_plain_average`) were written for this book. **proved**.
- **Known.** The ambiguity decomposition (Krogh and Vedelsby 1995), weight averaging (Izmailov et
  al. 2018), model soups (Wortsman et al. 2022) and the bias correction of a moving average.
- **Known.** The posterior-mean denoiser and its copying of training examples at low noise, and
  linear mode connectivity between networks that share a start (Frankle et al. 2020).

## Bibliography

- [@ainsworth2023git]
- [@entezari2022role]
- [@frankle2020linear]
- [@gu2025memorization]
- [@ho2020denoising]
- [@izmailov2018averaging]
- [@kamb2025analytic]
- [@lakshminarayanan2017ensembles]
- [@neyshabur2020transferred]
- [@wortsman2022soups]
- [@krogh1995ensembles]
