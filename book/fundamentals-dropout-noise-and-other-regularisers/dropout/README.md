# Dropout is weight decay

**Proofs:** [`DropoutOneFeature.lean`](DropoutOneFeature.lean), [`DropoutManyFeatures.lean`](DropoutManyFeatures.lean), [`Dropout.lean`](../dropout-and-noise/Dropout.lean), [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean), [`Lift.lean`](../../connection-to-the-shape-of-a-network/the-lift/Lift.lean).
**Experiments:** [`dropout.ipynb`](dropout.ipynb), with its [predictions](PREDICTIONS-dropout.md) written before the run, and [those](PREDICTIONS-dropout-proved-theorems.md) for the theorems of Sections 6, 11 and 12.
**In the repository:** the fuller chapter [Dropout, noise and other regularisers](../dropout-and-noise/README.md) has the same theorems beside input noise, lasso and mixup.

> **Why it matters.** A random switch during training turns out to be a penalty on the weights, one that
> can be written down.
>
> **Where it fits.** The full page behind [Dropout, noise and other
> regularisers](../dropout-and-noise/README.md), a tool of the map. [Batches, small steps and
> budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md)
> follows.

> Dropout switches features off at random while a model trains. For a model that is
> linear in its weights, with squared error, that is the same as adding a penalty on
> the weights. With features of one size it is exactly weight decay, and the dropout
> rate sets its strength. With features of different sizes, or another loss, or
> hidden layers that train, it is not the same.

**How to read this page.** Sections 1 to 3 set up the question and do it by hand.
Sections 4 to 12 are one theorem each. Theorem 1, which rests on the most others, comes first;
the rest are in the order the reading needs. Each has the
statement in plain words and in Lean, the idea of the proof and a picture of measured
numbers. If you came to choose a dropout rate, read Section 3 and then Section 13.

**Prerequisites.** Squared error, and weight decay (also called ridge regression or an
L2 penalty). The chapter
[Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
says what weight decay does to a fit.

**Markers.** **Proved**: a Lean theorem, named. **Measured**: a number from the notebook,
one seed for each experiment. **Argued**: a reason in words or a line of algebra that is
not in Lean. **Recollected**: from the literature, not checked here. **Open**: not known.

## 1. The idea

Dropout switches off a random part of the model at every training step. In the usual
form each feature is kept with probability `p` and, if kept, is scaled up by `1 / p`, so
that nothing changes on average. Srivastava et al. 2014 [@srivastava2014dropout] instead
multiply the weights by `p` at test time, and note the `1 / p` form as another way to the
same effect (section 10, read in the paper). The **drop
rate** is `r = 1 − p`. In PyTorch, `nn.Dropout(r)` takes the drop rate.

That sounds unlike any other habit in training. For a model that is linear in its
weights, with squared error, it is weight decay under another name. The result is known
(Srivastava et al. 2014 [@srivastava2014dropout, section 9]; Wager, Wang and Liang 2013 for
generalised linear models [@wager2013dropout]; both read in the papers). Here it is proved and tied to the rest of
the book.

## 2. Setting and notation

| On this page | Standard name | What it is |
|---|---|---|
| feature | input of the last layer, activation | one column of numbers, one for each example |
| share | contribution | a feature times its weight |
| mask | dropout mask | `1 / p` with chance `p`, else `0` |
| mask variance, `v` | variance of the mask | `r / (1 − r)` (Theorem 5) |
| feature size, `c_j` | squared norm of column `j` | sum over the examples of feature `j` squared |
| `m_j` | mean square of feature `j` | `c_j` divided by the number of examples |
| decay strength, `μ` | ridge parameter, `λ` in most books | the loss gets `μ × ‖weights‖²` added |
| strength, `λ` | eigenvalue of `featuresᵀ features`, squared singular value | how much the examples feel a direction of the weights |
| travel | distance of the weights from the start | the start on this page is zero |

The model is `answer = Σ_j feature_j × weight_j`. Only the weights train. Each feature
gets its own mask, drawn independently of the others. This covers dropout on the input of
a linear layer. It does not cover training the layers that make the features.

## 3. Two examples by hand

**Two features, one example.** The label is 4. The two shares are 3 and 1, so with no
dropout the answer is 4 and the error is 0. Keep each feature with chance `1 / 2`. Each
mask is then 0 or 2, and `v = 1`. The four outcomes are equally likely. The label,
the shares and the answers are heights on the output axis, an error is a squared
height, and the masks and `v` have no unit:

| masks | answer | squared error |
|---|---|---|
| 0, 0 | 0 | 16 |
| 0, 2 | 2 | 4 |
| 2, 0 | 6 | 4 |
| 2, 2 | 8 | 16 |

The mean is `(16 + 4 + 4 + 16) / 4 = 10`. The formula of Theorem 4 says
`0 + 1 × (3² + 1²) = 10`.

**One feature, two examples.** The feature is 1 and 2, the labels are 2 and 4. Without
dropout the weight 2 fits both. The feature size is `c = 1² + 2² = 5`. The loss is
`5 (w − 2)²`. With `Dropout(0.5)` it becomes `5 (w − 2)² + 1 × 5 w²`, which is least at
`w = 1`. **The weight is halved:** it is the keep probability times the weight without
dropout (**proved** for any one feature: Sections 6 and 11). The labels are heights
on the output axis, the feature is output per weight unit, `w` is a number of weight
units, and the loss is a squared height.

![Diagram of the two examples of this section, a schematic drawn by the notebook from their numbers. Left: stacked bars of the answer, made of the share 3 and the share 1, each times its mask, for no dropout and for the four masks, with a dashed line at the label 4 and the squared errors 0, 16, 4, 4 and 16 above the bars. Right: the loss against the one weight, without dropout (grey), least at w = 2, and with dropout one half (purple), least at w = 1.](diagram-dropout-by-hand.png)

*Diagram of the two examples (a schematic from their numbers, not a measurement). Left:
the plain answer is on the label and the four masks miss it by 4, 2, 2 and 4, whose
squares average to 10. Right: the penalty moves the best weight from 2 to 1.*

## 4. Theorem 1: with features of one size, dropout is weight decay

**In plain words.** Suppose every feature has the same size `c` on the data. Then the
expected loss under dropout is the plain loss plus `v × c` times the squared length of
the weights. That is weight decay with `μ = v × c`.

```lean
/-- **Dropout is weight decay.** If every feature has the same total squared
size `feature_size`, the penalty is `mask_variance * feature_size` times the
squared length of the weights. -/
theorem dropout_is_weight_decay_for_equal_features
    {mask : RandomMask Features Outcomes}
    (masks_are_square_integrable :
      ∀ feature, MemLp (mask feature) 2 probability)
    (masks_are_independent : ARE_MASKS_INDEPENDENT probability mask)
    (masks_are_one_on_average : ARE_MASKS_ONE_ON_AVERAGE probability mask)
    {mask_variance : ℝ}
    (masks_have_this_variance :
      ARE_MASKS_OF_VARIANCE probability mask mask_variance)
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (weights : Features → ℝ)
    {feature_size : ℝ}
    (features_have_equal_size :
      ∀ feature, ∑ i, feature_values i feature ^ 2 = feature_size) :  -- true after the usual normalisation of the inputs
    let total_expected_dropout_loss :=
      ∑ i, GET_AVERAGE probability fun outcome =>
        (labels i - ∑ j, mask j outcome * (feature_values i j * weights j)) ^ 2
    let total_plain_loss :=
      ∑ i, (labels i - ∑ j, feature_values i j * weights j) ^ 2
    let decay_strength           := mask_variance * feature_size  -- more dropout or larger features: stronger decay
    let squared_length_of_weights := ∑ j, weights j ^ 2           -- what weight decay penalises
    let weight_decay := decay_strength * squared_length_of_weights
    total_expected_dropout_loss = total_plain_loss + weight_decay := by
```

*Read aloud:* when the masks are independent, one on average and of variance `v`, and all
features have the same size, the expected squared error under dropout is the plain
squared error plus `v` times that size times the squared length of the weights.

**Why it is true.** It is Theorem 2 with every `c_j` equal to `c`. The common factor comes
out of the sum, and what is left is the squared length of the weights.

![Loss added by dropout, with all masks listed, against the weight decay term, on logarithmic axes. The points for features of equal size (purple) lie on the green line. The points for features of unequal size (grey), for which the mean size was used, scatter around it.](equal-sizes-dropout-adds-weight-decay.png)

*100 cases with 8 features (**measured**). With equal sizes the largest relative gap is
`7e-16`. The control, with sizes from 1 to 8 and their mean put in for `c`, misses by up
to 53%.*

**Do real features have one size?** Sines and cosines of frequency 1 to 10 at random
points come close only when there are many points. The largest size over the smallest was
2.0 at 15 points, 1.20 at 200 and 1.08 at 1,000 (**measured**, median of 200 point sets).

**Takeaway:** standardised features make dropout plain weight decay; the rate sets `μ`.

## 5. Theorem 2: in general, a decay of its own for each weight

**In plain words.** Over a set of examples, dropout adds `v × c_j × weight_j²` for each
feature `j`. A weight on a large feature pays more than a weight on a small one.

```lean
/-- **Over a set of examples.** Example `i` has features `feature_values i`
and label `labels i`, the weights are `weights`. The penalty on weight `j` is
its square times the total squared size of feature `j` over the examples. -/
theorem dropout_adds_a_penalty_over_a_dataset
    {mask : RandomMask Features Outcomes}
    (masks_are_square_integrable :
      ∀ feature, MemLp (mask feature) 2 probability)
    (masks_are_independent : ARE_MASKS_INDEPENDENT probability mask)
    (masks_are_one_on_average : ARE_MASKS_ONE_ON_AVERAGE probability mask)
    {mask_variance : ℝ}
    (masks_have_this_variance :
      ARE_MASKS_OF_VARIANCE probability mask mask_variance)
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (weights : Features → ℝ) :
    let total_expected_dropout_loss :=
      ∑ i, GET_AVERAGE probability fun outcome =>
        (labels i - ∑ j, mask j outcome * (feature_values i j * weights j)) ^ 2  -- share of feature j: value times weight
    let total_plain_loss :=
      ∑ i, (labels i - ∑ j, feature_values i j * weights j) ^ 2
    let penalty :=
      mask_variance * ∑ j, (∑ i, feature_values i j ^ 2) * weights j ^ 2  -- (value * weight)² = value² * weight², per example
    total_expected_dropout_loss = total_plain_loss + penalty := by
```

*Read aloud:* the expected squared error under dropout, summed over the examples, is the
plain summed squared error plus `v` times the sum over features of feature size times
weight squared.

**Why it is true.** Apply Theorem 4 to each example, with shares
`feature × weight`. Then add up feature by feature instead of example by example.

![Loss added by dropout against the penalty of the formula, logarithmic axes. With a mask for each feature (purple) the points lie on the green line. With one mask shared by all features (grey) they scatter around it.](each-weight-pays-for-its-feature-size.png)

*100 cases with unequal feature sizes (**measured**). The largest relative gap is `7e-16`.
The control, one mask shared by all features, breaks the independence of the masks and
misses by up to 48%.*

**Takeaway:** the penalty follows the size of each feature, so scaling a feature up and its
weight down changes nothing for dropout and does change weight decay.

Two things follow, and both can be measured.

**No single weight decay copies dropout on features of unequal size.** With mean squared
sizes 1 to 8 and `Dropout(0.5)`, the best single decay strength, searched on a fine grid,
left the weights 38% away from the dropout minimiser. Dividing each feature by its root
mean square first, then using one decay, gave the same model to `3e-16` (true by
construction: it is the same linear system, so this is not a test; one data set of 40
examples and 8 features).

![Bars of the weight times the root mean square of its feature, for 8 features of mean squared size 1 to 8. The dropout weights (purple) and the best single weight decay (grey) differ clearly on several features. Black dots, standardise then one weight decay, sit on the purple bars.](one-weight-decay-cannot-copy-dropout.png)

*The best single decay strength is wrong for both the small and the large features
(**measured**).*

**Rescaling a hidden unit does not change the dropout loss.** Multiply a ReLU unit by
`k` and divide its outgoing weight by `k`. The shares are the same, so by Theorem 2 the
dropout loss is the same (**proved** for the features and weights of the loss, Theorem 9 in
Section 12; that a ReLU unit passes a positive `k` through is **argued**). The squared length
of the weights is not the same (**measured**). In a network with 16 hidden units the dropout loss moved by `2e-16`,
while the squared length of all weights went from 51 to 399 (**measured**; the unchanged loss
holds by construction, since the shares are the same numbers).

## 6. Theorem 3: with one feature, the best weight is the shrunk weight

**In plain words.** With one feature, the loss under dropout is least at the least squares
weight divided by `1 + v`.

```lean
/-- **Dropout with one feature is least at the shrunk weight.** For a mask
variance that is at least zero, no weight has a lower plain loss plus dropout
penalty than the least-squares weight divided by `1 + mask_variance`. -/
theorem dropout_with_one_feature_is_least_at_the_shrunk_weight
    (labels feature_values : Examples → ℝ)
    {mask_variance : ℝ}
    (mask_variance_nonneg : 0 ≤ mask_variance)
    (feature_is_not_zero : ∑ i, feature_values i ^ 2 ≠ 0)
    (weight : ℝ) :
    let feature_size  := ∑ i, feature_values i ^ 2
    let dropout_loss  := fun any_weight : ℝ =>
      ∑ i, (labels i - feature_values i * any_weight) ^ 2
        + mask_variance * (feature_size * any_weight ^ 2)
    let least_squares_weight := (∑ i, feature_values i * labels i) / feature_size
    let shrunk_weight := least_squares_weight / (1 + mask_variance)
    dropout_loss shrunk_weight ≤ dropout_loss weight := by
```

*Read aloud:* for a mask variance of at least zero and a feature that is not all zero, no
weight has a lower plain loss plus dropout penalty than the least squares weight divided by
one plus the mask variance.

The loss in this statement is the formula of Theorem 2, plain loss plus penalty. Theorem 2 is
what says that it is the expected loss under dropout.

**Why it is true.** With one feature, the plain loss and the penalty are both parabolas in the
weight, so their sum is one too. The lemma
`loss_plus_dropout_penalty_is_a_parabola_around_the_shrunk_weight` writes the sum as its value
at the shrunk weight plus `c (1 + v)` times the squared distance to it. That extra term is never
negative.

![Two panels of the best weight under dropout divided by the least squares weight. Left, against the mask variance v: the numerical minimisers of 100 cases (purple) lie on the green curve 1 / (1 + v), which falls from 1 to about 0.17. Right, against the keep share p, for the usual mask: the minimisers lie on the green line p, and the grey dashed curve p squared lies below it.](one-feature-dropout-shrinks-the-least-squares-weight.png)

*Left panel (**measured**, 100 cases of 6 examples, one seed): the numerical minimiser of the
expected loss and `w_ls / (1 + v)` differ by at most `8e-7`, and 1,000 random weights in each
case never did better. The control, a penalty without the feature size, is off by up to 75%.*

**Takeaway:** dropout scales down the least squares weight of a single feature, by `1 / (1 + v)`.

## 7. Theorem 4: one example, plain error plus a penalty

**In plain words.** For one example, the expected squared error under dropout is the
error without dropout, plus `v` times the sum of the squared shares.

```lean
/-- **Dropout adds a penalty.** One example with label `label`. Feature `j`
contributes the share `shares j` (the feature times its weight) to the
answer, and dropout multiplies it by `mask j`. If the masks are independent,
one on average and of variance `mask_variance`, the expected squared error is
the plain squared error plus `mask_variance` times the sum of the squared
shares. -/
theorem dropout_adds_a_penalty
    {mask : RandomMask Features Outcomes}
    (masks_are_square_integrable :
      ∀ feature, MemLp (mask feature) 2 probability)  -- each mask has a finite average and variance, so the averages below exist
    (masks_are_independent : ARE_MASKS_INDEPENDENT probability mask)  -- so that the variances of the shares add up
    (masks_are_one_on_average : ARE_MASKS_ONE_ON_AVERAGE probability mask)
    {mask_variance : ℝ}
    (masks_have_this_variance :
      ARE_MASKS_OF_VARIANCE probability mask mask_variance)
    (label : ℝ)
    (shares : Features → ℝ) :
    let dropout_adds_a_penalty :=
      GET_AVERAGE probability fun outcome =>
        let noisy_answer := ∑ j, mask j outcome * shares j  -- each share, multiplied by its mask
        (label - noisy_answer) ^ 2
    let plain_loss := (label - ∑ j, shares j) ^ 2           -- the squared error with no dropout
    let penalty    := mask_variance * ∑ j, shares j ^ 2     -- the variance of the noisy answer: independent variances add
    dropout_adds_a_penalty = plain_loss + penalty := by      -- mean of a square = square of the mean + variance
```

*Read aloud:* when the masks are independent, average to one and have variance `v`, the
average squared error is the plain squared error plus `v` times the sum of the squared
shares.

**Why it is true.** The masks leave the answer right on average and add noise around it.
The mean of a square is the square of the mean plus the variance (the
[bias and variance](../../fundamentals-bias-and-variance/bias-variance/README.md) split).
The noises of the shares are independent, so their variances add.

![Expected squared error against plain error plus penalty, logarithmic axes. With kept features scaled by 1 over p (purple) the points lie on the green line. With kept features not scaled up (grey) they fall below it.](one-example-error-is-plain-plus-penalty.png)

*200 cases with 6 features, all masks listed (**measured**). The largest relative gap is
`9e-16`. The control, masks of 0 or 1 with no scaling, is not one on average and misses
by up to 97%.*

**Takeaway:** the first term is what training without dropout would see; the second is
paid by every weight that is doing work.

## 8. Theorem 5: how strong the usual mask is

**In plain words.** The mask that keeps with probability `p` and scales by `1 / p` has
variance `(1 − p) / p`.

```lean
/-- The usual dropout mask is `1 / keep_probability` with probability
`keep_probability` and `0` otherwise. Its mean is one and its variance,
written out over the two outcomes, is
`(1 - keep_probability) / keep_probability`. -/
theorem variance_of_the_keep_mask
    {keep_probability : ℝ}
    (keep_probability_ne_zero : keep_probability ≠ 0) :
    let kept_part :=
      keep_probability * (1 / keep_probability - 1) ^ 2       -- kept: the mask is 1 / keep_probability; take off the mean, 1
    let dropped_part := (1 - keep_probability) * (0 - 1) ^ 2  -- dropped: the mask is 0; take off the mean, 1
    let mask_variance := kept_part + dropped_part             -- variance: the average squared distance from the mean
    let drop_to_keep_ratio :=
      (1 - keep_probability) / keep_probability               -- chance of dropping over chance of keeping
    mask_variance = drop_to_keep_ratio := by
```

*Read aloud:* the variance of the usual mask is the chance of dropping over the chance of
keeping.

**Why it is true.** The mask takes two values. Write the average squared distance from 1
over the two cases and simplify.

![Mask variance against keep probability, on a logarithmic axis. The green curve (1 − p) / p passes through the points from sampled masks. The grey dashed curve p (1 − p), for masks without scaling, lies far below except near p = 1.](variance-of-the-keep-mask.png)

*2,000,000 sampled masks at each of `p = 0.1, 0.5, 0.9` (**measured**): relative error at
most 0.2%. The control `p (1 − p)` is wrong by at least 23%.*

| drop rate `r` | 0.05 | 0.1 | 0.2 | 0.3 | 0.5 | 0.8 |
|---|---|---|---|---|---|---|
| `v = r / (1 − r)` | 0.053 | 0.11 | 0.25 | 0.43 | 1 | 4 |

**Takeaway:** the strength of dropout is not proportional to its rate. It grows without
limit as the rate nears 1.

## 9. Theorem 6: what this decay leaves unlearned

**In plain words.** Take a direction of the labels of strength `λ`. Weight decay of
strength `μ` leaves the share `μ / (λ + μ)` of the error along it. Directions much weaker
than `μ` are hardly learned.

```lean
/-- **What weight decay leaves.** The share
`decay_strength / (kernel_strength + decay_strength)` of the error. -/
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

*Read aloud:* if the error at the start lies along a direction of strength `λ`, the error
left at the weight decay fit is `μ / (λ + μ)` of it.

**Why it is true.** Along that direction the fit is one number. The data pull it with
strength `λ` and the penalty pulls it back with strength `μ`, so the penalty keeps the
share `μ / (λ + μ)`.

The theorem is about weight decay. That the dropout minimiser is this weight decay fit,
with `μ = v × c` and a start at zero, is read off Theorem 1 (**argued**) and checked below.

![Share of the error left against drop rate, for a strong direction (purple) and a weak one (orange). The curves of the formula pass through the points of the dropout minimiser. The weak direction is mostly left unlearned already at small rates.](weak-directions-are-left-unlearned.png)

*Features of equal size `c = 3` (**measured**, gap `7e-16` over 100 cases). The control,
labels along two directions, misses the formula by at least 0.10. The curves drawn have
`λ = 6` and `λ = 0.21`. The minimiser here is solved from the penalty of Theorem 2, so the
agreement holds by construction (linear algebra), not as a test of dropout.*

**Takeaway:** dropout does not shrink all directions alike; it gives up the weak ones
first.

## 10. Theorem 7: shorter weights, lower slope limit

**In plain words.** A model linear in its weights is no steeper than the length of its
weights times the stretch of its lift (the map from the input to the features).

```lean
/-- **Slope is tilt times stretch.** If the lift stretches distances by at
most `lift_slope_limit`, the line is no steeper than the size of the weights
times `lift_slope_limit`. -/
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

*Read aloud:* if the lift stretches distances by at most `L`, the model's slope is at most
the length of the weights times `L`.

**Why it is true.** The model is an inner product of the weights with the features.
Cauchy and Schwarz bound a change of the output by the length of the weights times how far
the features move.

The theorem bounds the slope by the weights. It does not say that dropout makes the
weights short. That part is **argued** from the penalty and measured here.

![Median slope against drop rate on a logarithmic axis, for fits of 15 points with 20 sine and cosine features. The bound, length of weights times stretch (green), lies above the steepest slope of the fit (purple) at every rate. Both drop sharply from rate 0 to rate 0.02 and then fall slowly.](dropout-lowers-the-slope-limit.png)

*Medians of 20 data sets, noise 0.3 on `sin` (**measured**). The median steepest slope is
250 with no dropout and 3.8 at rate 0.5. The slope never passed 0.76 of the bound. The
control bound with stretch 1 was broken by all 180 fits.*

**Takeaway:** short weights limit how squiggly a linear model can be (**proved**); that
dropout keeps them short is **argued** and measured.

## 11. Theorem 8: the usual mask shrinks by the keep share

**In plain words.** For the usual mask, dividing by `1 + v` is the same as multiplying by the
keep share `p`.

```lean
/-- **The usual mask shrinks by the keep share.** The usual dropout mask with
keep share `keep_share` has variance `(1 - keep_share) / keep_share`, and
dividing by one plus that variance is multiplying by the keep share. -/
theorem usual_mask_shrinks_the_least_squares_weight_by_the_keep_share
    {keep_share : ℝ}
    (keep_share_pos : 0 < keep_share)
    (least_squares_weight : ℝ) :
    let mask_variance := (1 - keep_share) / keep_share
    let shrunk_weight := least_squares_weight / (1 + mask_variance)
    shrunk_weight = keep_share * least_squares_weight := by
```

*Read aloud:* with keep share above zero, the least squares weight divided by one plus
`(1 − p) / p` is `p` times the least squares weight.

**Why it is true.** `1 + (1 − p) / p = 1 / p`.

Together with Theorem 3, for `p` of at most 1: **the best weight of one feature under dropout
is the keep share times the least squares weight.** With several features this is not proved here.

The right panel of the figure in Section 6 is the check: at 20 keep shares from 0.05 to 1 the
numerical minimiser over all mask outcomes, divided by the least squares weight, was `p` to
within `3e-8` (**measured**, one data set). The control `p²` is far off.

**Takeaway:** `Dropout(0.2)` on a single feature gives 0.8 of the least squares weight.

## 12. Theorem 9: dropout does not see a rescaling of a feature

**In plain words.** Multiply a feature by a number that is not zero and divide its weight by the
same number. The loss under dropout stays as it was.

```lean
/-- **Dropout does not see a rescaling of a feature.** Multiply the values of
each feature `j` by `factors j`, which is not zero, and divide its weight by
`factors j`. The plain loss and the dropout penalty are both as before. The
squared length of the weights, which weight decay reads, changes unless every
factor is one or minus one; that half is not proved here. -/
theorem dropout_loss_does_not_see_a_rescaling_of_a_feature
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (weights factors : Features → ℝ)
    (factors_are_not_zero : ∀ j, factors j ≠ 0)
    (mask_variance : ℝ) :
    let dropout_loss := fun (values : FeatureTable Examples Features)
        (any_weights : Features → ℝ) =>
      ∑ i, (labels i - ∑ j, values i j * any_weights j) ^ 2
        + mask_variance * ∑ j, (∑ i, values i j ^ 2) * any_weights j ^ 2
    let rescaled_values  : FeatureTable Examples Features :=
      fun i j => feature_values i j * factors j
    let rescaled_weights : Features → ℝ := fun j => weights j / factors j
    dropout_loss rescaled_values rescaled_weights
      = dropout_loss feature_values weights := by
```

*Read aloud:* for factors that are not zero, the plain loss plus the dropout penalty of the
rescaled features and weights equals that of the originals.

**Why it is true.** Every product `feature × weight` is as before, and so is every
`feature size × weight²`.

The statement is about the loss alone. That weight decay changes under the same rescaling is not
part of it (it does not change if every factor is `1` or `−1`).

![Loss after rescaling against loss before, logarithmic axes, 100 cases. Dropout (purple) lies exactly on the green line of no change. Plain loss with weight decay (grey) scatters around the line. Features rescaled with the weights not divided (orange) lie mostly far above it.](rescaling-a-feature-leaves-the-dropout-loss.png)

*100 cases with 6 features, factors of size 0.2 to 5 with random signs (**measured**, one seed).
The dropout loss, with all 64 masks listed, moved by at most `4e-16`, as it must by construction
(every product is the same number). Under the same rescaling
the loss with weight decay moved by up to 185%.*

**Takeaway:** the units of a feature do not matter to dropout. They do to weight decay.

### With many features: the minimiser, the gradient and the length

*In plain words:* with any number of features the best weights under dropout solve
`(AᵀA + v × diag(c)) w = Aᵀ y`, where `c` holds the total squared size of each feature.
There is exactly one such setting when `v > 0` and no feature is zero everywhere. The file is
[`DropoutManyFeatures.lean`](DropoutManyFeatures.lean).

```lean
theorem dropout_with_many_features_has_exactly_one_minimiser_and_it_solves_the_normal_equations
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    {mask_variance : ℝ}
    (mask_variance_pos : 0 < mask_variance)
    (no_feature_is_zero : ∀ j, 0 < GET_FEATURE_SIZE feature_values j) :
    let loss := GET_DROPOUT_LOSS labels feature_values mask_variance
    ∃ solution,
      SOLVES_DROPOUT_NORMAL_EQUATIONS labels feature_values mask_variance solution ∧
      (∀ weights, loss solution ≤ loss weights) ∧
      (∀ other, (∀ weights, loss other ≤ loss weights) → other = solution) := by
```

*Why it is true.* Around a solution of those equations the loss is its value there plus a sum
of squares, and the matrix sends only the zero vector to zero.

```lean
theorem dropout_gradient_is_the_plain_gradient_plus_twice_variance_size_weight
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (mask_variance : ℝ)
    (weights direction : Features → ℝ) :
    let plain_gradient : Features → ℝ := fun j =>
      -2 * ∑ i, feature_values i j
        * (labels i - GET_LINEAR_ANSWERS feature_values weights i)
    let dropout_gradient : Features → ℝ := fun j =>
      plain_gradient j
        + 2 * mask_variance * GET_FEATURE_SIZE feature_values j * weights j
    HasDerivAt
      (fun fraction : ℝ => GET_DROPOUT_LOSS labels feature_values mask_variance
        (fun j => weights j + fraction * direction j))
      (∑ j, direction j * dropout_gradient j) 0 := by
```

*Read aloud:* along any direction the loss changes by the plain gradient plus
`2 × v × size × weight`, feature by feature.

```lean
theorem size_weighted_length_of_the_minimiser_falls_as_the_mask_variance_grows
    {labels : Examples → ℝ}
    {feature_values : FeatureTable Examples Features}
    {small_variance large_variance : ℝ}
    (variance_grows : small_variance < large_variance)
    {small_minimiser large_minimiser : Features → ℝ}
    (small_is_best : ∀ weights,
      GET_DROPOUT_LOSS labels feature_values small_variance small_minimiser
        ≤ GET_DROPOUT_LOSS labels feature_values small_variance weights)
    (large_is_best : ∀ weights,
      GET_DROPOUT_LOSS labels feature_values large_variance large_minimiser
        ≤ GET_DROPOUT_LOSS labels feature_values large_variance weights) :
    let weighted_length : (Features → ℝ) → ℝ := fun weights =>
      ∑ j, GET_FEATURE_SIZE feature_values j * weights j ^ 2
    weighted_length large_minimiser ≤ weighted_length small_minimiser := by
```

*Why it is true.* Each of two minimisers is at least as good as the other for its own loss.
Adding the two inequalities leaves that the penalty cannot rise when `v` rises.

With features of one size this is the length of the weights
(`length_of_the_minimiser_falls_as_the_mask_variance_grows_for_features_of_one_size`). With
unequal sizes the plain length can **grow** (**proved** false as a general statement): for
the two features `(0, -1)` and `(2, 3)` with labels `(-2, -3)` it grows from 1 at no dropout
to about 1.07 at `v = 1/4`
(`with_features_of_unequal_size_the_length_of_the_minimiser_can_grow_with_the_mask_variance`).

### The mask as a random variable, and the best keep share

```lean
theorem keep_mask_law_is_a_probability_with_mean_one_and_variance_drop_over_keep
    {keep_share : ℝ}
    (keep_share_pos : 0 < keep_share)
    (keep_share_le_one : keep_share ≤ 1) :
    let law := MAKE_KEEP_MASK_LAW keep_share
    IsProbabilityMeasure law
      ∧ ∫ mask, mask ∂law = 1
      ∧ variance (fun mask => mask) law = (1 - keep_share) / keep_share := by
```

*In plain words:* suppose the least squares weight is the true weight plus noise of mean zero
and variance `s²`, which is so for one feature, or for features at right angles and of one
size. Then the keep share with the least expected squared miss is
`signal / (signal + noise)`.

```lean
theorem expected_miss_is_least_at_the_keep_share_signal_over_signal_plus_noise
    {Outcomes Features : Type*} [MeasurableSpace Outcomes] [Fintype Features]
    (probability : Measure Outcomes) [IsProbabilityMeasure probability]
    (true_weights : Features → ℝ)
    (noise : Features → Outcomes → ℝ)
    (noise_is_square_integrable : ∀ j, MemLp (noise j) 2 probability)
    (noise_is_zero_on_average : ∀ j, ∫ outcome, noise j outcome ∂probability = 0)
    {noise_variance : ℝ}
    (noise_has_this_variance : ∀ j, variance (noise j) probability = noise_variance)
    (total_is_not_zero :
      ∑ j, true_weights j ^ 2 + Fintype.card Features * noise_variance ≠ 0)
    (keep_share : ℝ) :
    let expected_miss : ℝ → ℝ := fun share =>
      ∑ j, ∫ outcome, (share * (true_weights j + noise j outcome) - true_weights j) ^ 2
        ∂probability
    let signal := ∑ j, true_weights j ^ 2
    let total_noise := Fintype.card Features * noise_variance
    let best_share := signal / (signal + total_noise)
    expected_miss keep_share
      = expected_miss best_share + (signal + total_noise) * (keep_share - best_share) ^ 2 := by
```

*Why it is true.* The expected miss is `(p - 1)² × signal + p² × noise`, a parabola in `p`.
With `signal = features × τ²` and `noise = features × σ² / n` the best drop rate is
`σ² / (n τ² + σ²)`, the `μ / (n + μ)` of Section 13. For correlated features it is an
approximation (**measured** in Section 13).

## 13. What to do with it

**Where the identity holds.** Dropout on the inputs of a linear layer, squared error,
a mask for each feature, only that layer training.

- **Know what rate you are choosing.** The strength is `v = r / (1 − r)`, not `r`.
  **Proved** (`variance_of_the_keep_mask`).
- **Translating to `weight_decay` in PyTorch.** For one output, `nn.MSELoss` (mean) and
  `SGD`: `weight_decay = 2 × r / (1 − r) × m`, where `m` is the mean square of the inputs
  of that layer and all inputs have the same `m`. The loss under dropout is, per example,
  the plain loss plus `v m ‖w‖²`, and `weight_decay` adds `weight_decay × w` to the
  gradient, hence the 2. **Argued** from Theorem 1, and **measured**: 40,000 full
  batch steps on 64 examples and 8 features, with a falling learning rate and the weights
  averaged over the last half. The dropout run and the decay run ended
  0.07% apart at `r = 0.2` (`weight_decay = 0.5`) and 0.2% apart at `r = 0.5`
  (`weight_decay = 2`). Forgetting the 2 left them 15% and 37% apart.

![Distance between the weights of a dropout run and of a weight decay run, against SGD step, for Dropout 0.2 and 0.5. With weight_decay = 2v (purple) the distance falls to between about 0.005 and 0.04. With weight_decay = v (grey) it stays near 0.15 and 0.37.](pytorch-dropout-rate-as-weight-decay.png)

*The run with `weight_decay = 2v` is the one that matches dropout (**measured**). The figure
shows the weights at each step, which still jitter from the masks; the numbers in the text
are for the averaged weights.*

- **Read the shrinkage off the keep share.** For one feature the best weight under dropout is
  `1 − r` times the least squares weight. **Proved** (Sections 6 and 11).
- **Do not rescale features to tune dropout.** Changing the units of a feature, with its weight,
  leaves the loss under dropout as it was; only the rate changes its strength. **Proved**
  (Section 12).
- **Standardise the inputs of the layer, or dropout and weight decay differ.** Then one
  number serves all weights. **Proved** (`dropout_is_weight_decay_for_equal_features`)
  and **measured** (Section 5).
- **Choose the rate from the noise and the amount of data.** For features of mean square
  1, true weights of variance `τ²` and label noise `σ²`, the usual ridge choice is
  `μ = σ² / τ²`, so the best drop rate is about `r* = μ / (n + μ)` on `n` examples
  (**argued** from standard ridge regression, **recollected**, with `μ = v × n`). More
  noise: drop more. More data: drop less. In runs with 20 features, `n` of 40, 160 and
  640 and noise 0.5 and 2, the best rate on test error was within 0.014 of `r*` in all
  six (**measured**, 400 data sets each).

| noise σ | examples `n` | predicted `r*` | best rate | test error at best | at rate 0 | at rate 0.5 |
|---|---|---|---|---|---|---|
| 0.5 | 40 | 0.11 | 0.12 | 0.43 | 0.51 | 0.62 |
| 0.5 | 160 | 0.03 | 0.035 | 0.29 | 0.29 | 0.53 |
| 0.5 | 640 | 0.008 | 0.005 | 0.26 | 0.26 | 0.51 |
| 2 | 40 | 0.67 | 0.68 | 4.7 | 8.1 | 4.8 |
| 2 | 160 | 0.33 | 0.345 | 4.35 | 4.59 | 4.38 |
| 2 | 640 | 0.11 | 0.115 | 4.11 | 4.13 | 4.29 |

![Test squared error against drop rate, for noise 0.5 (left) and 2 (right), with 40, 160 and 640 examples. The dots at the lowest error sit on the dotted predicted rates. The best rate moves left as the number of examples grows.](the-best-drop-rate-falls-with-more-data.png)

*The test error includes the noise itself (0.25 and 4), which no rate removes. A rate of
0.5 doubled the error at noise 0.5 and 640 examples (**measured**). **A rate of 0.5 is not
a safe default.** Try a few rates against held out data, starting low when data is
plentiful.*

- **Turn dropout off at test time** (`model.eval()`). With the kept features scaled by
  `1 / p` in training, no other correction is needed. **Recollected** for the practice.
  The scaling itself matters: without it the identity of Theorem 4 misses by up to 97%
  (**measured**).
- **Cross-entropy: not plain weight decay.** To second order the added loss is
  `v / 2 × p̂ (1 − p̂) × Σ shares²`, where `p̂` is the model's probability
  (Wager, Wang and Liang [@wager2013dropout], read in the paper). Confident examples pay
  little: the factor `4 p̂ (1 − p̂)` had median 0.99 at share size 0.1 and 0.01 at
  share size 3. The formula itself was off by 0.2% at share size 0.1, by 24% at size 1
  and by 93% at size 3 (**measured**, median of 200 cases, `r = 0.2`). Do not convert a
  dropout rate into a weight decay for a classifier with the rule above.

![Relative error of the second order penalty against the size of the shares, logarithmic axes. The error rises from about 0.0002 at size 0.03 to 0.93 at size 3.](cross-entropy-penalty-holds-only-to-second-order.png)

*The second order formula is good for small shares only (**measured**).*

- **Hidden layers that train, and `AdamW`: not covered.** A ReLU network can rescale its
  units without changing the dropout loss, but not without changing weight decay
  (Section 5). `AdamW` applies decay outside the gradient, so the rule above was not
  derived for it (**open**).

## How this meets the squiggly line

A direction that is not learned (Theorem 6) is a long trip not taken. So dropout is a
limit on travel, set by the dropout rate (**argued**). It is also a limit on slope:
shorter weights give a lower slope limit (Theorem 7). So dropout keeps the line from
getting squigglier than the data pays for (**argued**; measured for one family of fits in
Section 10).

## What is not shown

- **Decay towards zero.** The dropout penalty pulls the weights towards zero.
  [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean)
  pulls them towards where they started. The two agree for a start at zero. This
  is a difference between the two penalties, not a missing proof.
- **Other losses.** The identity is exact for squared error. For cross-entropy it holds
  to second order only ([@wager2013dropout], read in the paper; **measured** above).
  In the way of an exact statement: the average of the log-loss over the masks has
  no closed form. A bound on the remainder of the second-order formula is not in
  Lean here.
- **That dropout lowers the slope** of the fit is measured, not proved. Theorem 7
  bounds the slope limit by the length of the weights, and shorter weights lower
  that bound, not the slope itself: features can cancel each other, so a
  statement for every data set may well be false (**argued**, no counterexample
  is proved here).
- **The best rate with correlated features.** The best keep share is **proved** for features
  at right angles and of one size. In general it is **measured**. In the way: the
  dropout penalty is diagonal in the features, while the error splits into
  directions of the kernel, and the two splits agree only in that special case.
- **Dropout inside a deep network.** Masks on hidden units pass through later layers that
  are not linear. Nothing here covers that (**open**): the average of a nonlinear
  layer over its masks is not the layer at the average mask.
- **Dropout as an average of many thinned networks.** A different account of the same
  habit (Srivastava et al. 2014 [@srivastava2014dropout], read in the paper). Not
  treated. For a linear model the average over the masks of the prediction is the
  prediction at the average mask, so there is little to say; for a deep network
  the scaled weights only approximate the average, and no bound on the error of
  that approximation is here.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

*Note.* The audit was written when the Lean statements of this page were those about dropout
and weight decay. Theorem 7, a slope limit for any model linear in its weights, has been
quoted here since. It does not mention dropout, so the finding stands.

## Run it yourself

[`dropout.ipynb`](dropout.ipynb) holds every check, control, hypothesis and figure of
this page. All passed, and each control failed as it should. Some hold by construction and are
not evidence: C5 (the minimiser is solved in closed form), the standardised half of H2, the
unchanged loss of H5 and of P3. It takes about two minutes
on a CPU. From the folder of this page:

```
jupyter nbconvert --to notebook --execute --inplace dropout.ipynb
```

The predictions are in [PREDICTIONS-dropout.md](PREDICTIONS-dropout.md) and the numbers
in [`dropout_results.json`](dropout_results.json); the predictions for Sections 6, 11 and 12 are in
[PREDICTIONS-dropout-proved-theorems.md](PREDICTIONS-dropout-proved-theorems.md).

## Check yourself

1. The keep probability is `1 / 4`. What is `v`? With shares 2 and 2 and a label of 4,
   what is the expected squared error?
2. One feature has value 3 on one example, label 6. What is the best weight under
   `Dropout(0.2)`?
3. A linear layer has inputs of mean square 1, one output, mean squared error and `SGD`.
   Which `weight_decay` matches `Dropout(0.1)`?
4. You double one input feature and halve its weight. What happens to the dropout loss
   and to the weight decay term?

5. One feature, least squares weight 6, mask variance 2. Which weight is best under dropout?
6. Least squares weight 10, one feature, `Dropout(0.3)`. Which weight is best?
7. A feature is multiplied by `−4` and its weight divided by `−4`. What happens to the loss
   under dropout?

**Answers.** (1) `v = (1 − 1/4) / (1/4) = 3`. The plain error is 0, so the error is
`3 × (2² + 2²) = 24`. (2) The loss is `9 (w − 2)² + 0.25 × 9 w²`, least at
`w = 2 / 1.25 = 1.6`, which is `0.8 × 2`. (3) `2 × 0.1 / 0.9 = 0.22`. (4) The share is
unchanged, so the dropout loss is unchanged. The weight's decay term is a quarter of what
it was. (5) `6 / (1 + 2) = 2` (Theorem 3). (6) `0.7 × 10 = 7` (Theorems 3 and 8).
(7) Nothing: it is unchanged (Theorem 9). In these answers `v`, the keep
probability and the factor 4 have no unit, labels and shares are heights on the
output axis, errors and losses are squared heights, and weights are numbers of
weight units.

## Key takeaways

- **Theorem 1.** Features of one size `c`: dropout is weight decay with `μ = v × c`.
- **Theorem 2.** In general each weight pays `v × c_j × weight²`.
- **Theorem 3.** One feature: the best weight is the least squares weight over `1 + v`.
- **Theorem 4.** One example: plain error plus `v` times the squared shares.
- **Theorem 5.** `v = r / (1 − r)`.
- **Theorem 6.** Weight decay, and so dropout with equal sizes, gives up weak directions
  first.
- **Theorem 7.** Short weights mean a low slope limit.
- **Theorem 8.** For the usual mask that is the keep share times the least squares weight.
- **Theorem 9.** Rescaling a feature and its weight does not change the loss under dropout.
- **In practice.** Standardise, choose the rate from noise and data, and do not carry the
  identity to cross-entropy or to trained hidden layers.

## Our contributions

No new results: the identity between dropout and weight decay is known, and the page adds Lean
proofs and measurements.

- **New measurement.** The drop rate with the lowest test error was within 0.014 of the rate
  that standard ridge regression predicts, in six settings of noise and sample size (400 data
  sets each). **measured**.
- **New proof in Lean.** Dropout on a linear model as weight decay, and its loss unchanged when
  a feature is rescaled; the proofs checked by Lean
  (`dropout_is_weight_decay_for_equal_features`,
  `dropout_loss_does_not_see_a_rescaling_of_a_feature`) were written for this book. **proved**.
- **Known.** Dropout as ridge regression with a penalty of its own for each feature (Srivastava
  and others 2014, section 9; Wager, Wang and Liang 2013).

## Bibliography

- [@srivastava2014dropout]
- [@wager2013dropout]
