# Cross-entropy: classification in the same picture

**Proofs:** [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean), [`PolicyGradient.lean`](../classification/PolicyGradient.lean), [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean), [`Neighbours.lean`](../../connection-to-similarity-and-counting/neighbours/Neighbours.lean), [`SoftLabels.lean`](SoftLabels.lean), [`ManyClasses.lean`](ManyClasses.lean), [`EdgeOfStability.lean`](EdgeOfStability.lean), [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean).
**Experiments:** [`cross_entropy.ipynb`](cross_entropy.ipynb), with its [predictions](PREDICTIONS-cross-entropy.md), those for [`SoftLabels.lean`](PREDICTIONS-cross-entropy-proved-theorems.md) and one [follow-up](PREDICTIONS-cross-entropy-proved-theorems-followup.md).
**In the repository:** the chapter [Classification](../classification/README.md) is the short version of this page.

> **Why it matters.** Turning scores into shares changes what a large loss and a confident answer mean.
> This page says which parts of the distance picture survive the change.
>
> **Where it fits.** The full page behind [Classification](../classification/README.md), on the Learning
> side. [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)
> follows.

> A classifier turns its scores into shares with a **softmax** and pays the
> **cross-entropy** of those shares against the label. The push on each
> score is its share minus its label. So a classifier that is linear in its
> weights moves through the same kernel as under squared error. What changes is that for a
> sure label no finite score is best.

**How to read this page.** Sections 1 and 2 show the idea and an example by hand.
Section 3 fixes the notation. Sections 4 to 22 are one theorem (or a small group of
theorems) each: in plain words, the Lean statement, why it is
true, and a graph. Sections 23 and 24 are measurements (Theorems 17 to 19 cover parts of them). If you train
classifiers, you can go from Section 2 straight to
[What to do with it](#what-to-do-with-it).

**Prerequisites.** The words *travel*, *kernel*, *residual* and *strength* have
pictures in [Preliminaries](../../front-and-back-matter/preliminaries/README.md). The
chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md) and
[Travel](../../why-networks-obey-it/travel/README.md) help. A derivative and a sum
are all the calculus needed.

**Markers.** Each claim is **proved** (a Lean theorem, named), **measured** (the
notebook, one seed; the number of draws is given with each), **argued**,
**recollected** (from the literature, not checked here) or **open**.

## 1. The idea

The other pages of the book mostly train on squared error. Most classifiers in use
train on something else (**recollected**). A **softmax** turns the scores into
positive shares that add up to one:

    share of class i = exp(score i) / (exp(score 1) + ... + exp(score K))

The **cross-entropy** loss is minus the label-weighted log of the shares. With two
classes the softmax is a **sigmoid**, `1 / (1 + exp(-score))` (**proved**,
Section 18), and the loss is called the log loss.

How much of the picture built on squared error survives? Most of it, and the reason
is one line. Squared error pushes each output by "output minus label".
Cross-entropy pushes each score by "prediction minus label", where the prediction is
the softmax of the scores (**proved**, Section 5). In statistics both are
generalised linear models with their natural link, and every such model has this
form (**recollected**).

## 2. An example you can do by hand

Three classes with scores `(2, 0, 0)` and the label "class 1", written `(1, 0, 0)`.

1. Exponentials: `e²` is about 7.39, then 1 and 1. The total is about 9.39.
2. Shares: divide by the total. About 0.787, 0.107, 0.107. They add up to one.
3. Loss: minus the log of the share of the true class, `-ln 0.787`, about 0.24.
4. Push: share minus label, about `(-0.213, +0.107, +0.107)`.

A gradient step goes against the push. So the first score goes up and the other two
go down.

![Four bar charts, drawn by the notebook, of the example: the scores 2, 0 and 0; their exponentials 7.39, 1.00 and 1.00 with total 9.39; the shares 0.787, 0.107 and 0.107 with a dashed line at 1 for the label of class 1; and the push, share minus label, minus 0.213, plus 0.107 and plus 0.107.](diagram-scores-to-push.png)

Two classes, label "yes". The loss is minus the log of the sigmoid of the score.

| score | sigmoid | loss |
|---|---|---|
| 0 | 0.5 | 0.693 |
| 2 | 0.881 | 0.127 |
| 4 | 0.982 | 0.018 |

The loss keeps falling and is never zero. Now make the label soft: 0.9 in place of 1.
The best score is the one whose sigmoid is 0.9, which is `ln 9`, about 2.2. It is
finite, and the loss stops falling there (Sections 8 and 9).

## 3. Setting and notation

**Scores and shares.** A classifier gives each of `K` classes a score. `APPLY_SOFTMAX
scores i` is the share of class `i`. `GET_CROSS_ENTROPY labels scores` is the loss,
`log (sum of exp scores) - sum of labels × scores`. `GET_LOG_LOSS label score` is the
two-class loss.

**The model.** In Sections 13 to 15 the scores come from a model that is linear in its
weights: `scores = A @ weights`, one row of `A` per example. `adjoint predict` is the
transpose `A.T`, and `predict (adjoint predict u)` is the **kernel** `A @ A.T` applied
to `u`.

**Reading the Lean.** `HasDerivAt f rate x` says that `f` changes at `rate` at the
input `x`. `StrictAnti f` says that a bigger input gives a strictly smaller output.
`TAKE_ERROR_STEP predict error_of rate weights` is one gradient step when the loss
pushes the outputs by `error_of outputs`.

## 4. Theorem 1: the policy gradient is the same push, weighted by the reward

This comes first because
it is the whole idea of the page at once: softmax, cross-entropy and "label minus share".

**In plain words.** A policy picks an action with the softmax of its scores. Move the
scores a little. The expected reward changes at the rate: share of each action, times
its reward, times "that action marked, minus the shares".

**Rests on 6 theorems of the repository:** `sum_of_exponentials_is_greater_than_zero`,
`softmax_share_is_greater_than_zero`, `cross_entropy_equals_minus_weighted_log_of_shares`,
`cross_entropy_slope_is_prediction_minus_label`, `log_of_policy_share_is_minus_cross_entropy`,
`push_on_scores_is_action_minus_prediction`.

```lean
theorem policy_gradient
    (scores direction rewards : Actions → ℝ) :
    let expected_reward_along : ℝ → ℝ := fun fraction =>
      ∑ action,
        APPLY_SOFTMAX (fun i => scores i + fraction * direction i) action
          * rewards action
    let rate := ∑ action, APPLY_SOFTMAX scores action
      * (rewards action
        * ∑ i, (MARK_ACTION action i - APPLY_SOFTMAX scores i) * direction i)
    HasDerivAt expected_reward_along rate 0 := by
```

*Read aloud:* the rate of the expected reward is the sum over actions of share, times
reward, times "marked minus share" summed against the direction.

It stands on two statements. The log of a share is minus a cross-entropy against the
label "this action was taken":

```lean
theorem log_of_policy_share_is_minus_cross_entropy
    (scores : Actions → ℝ)
    (taken_action : Actions) :
    let log_share  := log (APPLY_SOFTMAX scores taken_action)
    let minus_loss := -GET_CROSS_ENTROPY (MARK_ACTION taken_action) scores
    log_share = minus_loss := by
```

*Read aloud:* log of the taken action's share equals minus the cross-entropy against
its mark.

So the push on the scores is "action taken minus prediction":

```lean
theorem push_on_scores_is_action_minus_prediction
    (scores direction : Actions → ℝ)
    (taken_action : Actions) :
    let log_share_along : ℝ → ℝ := fun fraction =>
      log (APPLY_SOFTMAX (fun i => scores i + fraction * direction i)
        taken_action)
    let rate := ∑ i,
      (MARK_ACTION taken_action i - APPLY_SOFTMAX scores i) * direction i
    HasDerivAt log_share_along rate 0 := by
```

*Read aloud:* the log share changes at the rate "mark minus share", summed against
the direction. It is the push of Section 5 with the sign turned, because a reward is
raised and a loss is lowered.

**Why it is true.** The log of a share is minus a cross-entropy, so Section 5 gives its
slope. A share is the exponential of its log, so its slope is the share times the slope
of the log. Add up share times reward.

So a policy-gradient step is a cross-entropy step toward the action taken, weighted by
the reward. Sampling one action and applying its push times its reward gives the
gradient on average (**recollected**: Williams 1992; **measured** below). The baseline
is in [Mixing graphs](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md).

![Left: the rate of the expected reward measured by a finite difference against the rate from the rule, in 300 random cases. With the share weight the dots lie on the diagonal; with the share left out they are scattered. Right: the average of sampled pushes against the number of actions sampled, settling near the exact policy gradient.](policy-gradient-is-a-weighted-push.png)

**Measured**, 300 draws of 2 to 6 actions: rule and finite difference differ by at most
`7e-10` (and by a median of 1.74 without the share weight, the control). The log share
and the push agree to `2e-15` and `1.3e-9` (the first is close to an identity). On one
four-action policy, 100 000 sampled pushes average 0.375 against an exact rate of 0.370.

> **Key takeaway.** Policy gradient is cross-entropy toward the action you took, times the reward.

## 5. Theorem 2: the push is prediction minus label

**In plain words.** Move the scores a little in any direction. The cross-entropy changes
at the rate "share minus label", summed against that direction.

```lean
theorem cross_entropy_slope_is_prediction_minus_label [Nonempty Classes]
    (labels scores direction : Classes → ℝ) :
    let rate := ∑ i, (APPLY_SOFTMAX scores i - labels i) * direction i
    HasDerivAt
      (fun fraction : ℝ =>
        GET_CROSS_ENTROPY labels fun i => scores i + fraction * direction i)
      rate 0 := by
```

*Read aloud:* the slope of the loss along `direction` is the sum of (share minus label)
times direction.

With two classes it is the sigmoid minus the label:

```lean
theorem log_loss_slope_is_prediction_minus_label
    (label : ℝ)
    (score : ℝ) :
    let loss := GET_LOG_LOSS label
    let rate := sigmoid score - label
    HasDerivAt loss rate score := by
```

*Read aloud:* the log loss changes with the score at the rate "sigmoid of the score,
minus the label".

When the labels add to one, the loss used here is the usual one,
`-sum of label × log share` (`cross_entropy_equals_minus_weighted_log_of_shares`, **proved**).

**Why it is true.** The loss is the log of the sum of the exponentials of the scores,
minus the label-weighted scores. Differentiating the log of a sum gives each
exponential over the sum, which is the share. Differentiating the other term gives the
label. Subtract.

![The measured rate of change of the cross-entropy against the rate from the rule, in 300 random cases. With share minus label the dots lie on the diagonal; with score minus label, the squared-error form, they are scattered.](push-is-share-minus-label.png)

**Measured**, 300 draws of 2 to 6 classes with soft labels: the finite-difference rate
and the rule differ by at most `1.2e-9`. The controls miss by up to 19.5 ("score minus
label") and 2.2 ("share" alone). For two classes, on 401 scores, the gap is `1.5e-9`;
the slope of squared error on the sigmoid misses by up to 1.0.

> **Key takeaway.** The gradient at the last layer is `softmax(scores) - label`. Nothing else.

## 6. Theorem 3: the shares are positive, add to one, and ignore a shift

**In plain words.** Every share is greater than zero. Together they make one. Adding the
same number to every score changes nothing.

```lean
theorem softmax_share_is_greater_than_zero [Nonempty Classes]
    (scores : Classes → ℝ)
    (chosen_class : Classes) :
    let share := APPLY_SOFTMAX scores chosen_class
    0 < share := by
```

```lean
theorem softmax_shares_add_to_one [Nonempty Classes]
    (scores : Classes → ℝ) :
    let total_share := ∑ i, APPLY_SOFTMAX scores i
    total_share = 1 := by
```

```lean
theorem softmax_ignores_a_constant_added_to_every_score
    (scores : Examples → ℝ)
    (shift : ℝ) :
    let shifted_shares := APPLY_SOFTMAX (fun i => scores i + shift)
    let shares         := APPLY_SOFTMAX scores
    shifted_shares = shares := by
```

*Read aloud:* each share is positive; the shares total one; the softmax of the shifted
scores is the softmax of the scores.

**Why it is true.** An exponential is positive, and each share is one of the terms of the
total divided by the total. Adding `c` to every score multiplies the top and the bottom
by `exp c`, which cancels.

![Left: the three shares, stacked, as the score of class 1 runs from minus 8 to 8 with the others at 0; dots, computed after adding 50 to every score, lie on the same curve. Right: whether the softmax returns finite numbers against the size of the largest score. The textbook formula fails at 89 in float32 and at 710 in float64; with the largest score subtracted first it never fails up to 1000.](shares-add-to-one-and-ignore-a-shift.png)

**Measured**, 10 000 draws each: the smallest share was `6e-27`, the totals were one to
`4e-16`, and a shift of up to 100 changed no share by more than `3e-15` (doubling the
scores, the control, moved one by 0.37). The shift rule is what keeps a computer safe.
The textbook formula overflows at a top score of 89 in float32 and 710 in float64.
Subtracting the largest score first never fails up to 1000, and by the theorem it gives
the same shares.

> **Key takeaway.** Subtract the largest score before you exponentiate. The shares are the same.

## 7. Theorem 4: temperature never changes the ranking

**In plain words.** Divide every score by the same positive number, the **temperature**.
The shares get sharper or flatter. Their order stays the same.

**Rests on 2 theorems of the repository:** `sum_of_exponentials_is_greater_than_zero`,
`larger_score_has_larger_share`.

```lean
theorem temperature_never_changes_the_ranking
    {temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (scores : Classes → ℝ)
    (first_class second_class : Classes) :
    let cooled_scores : Classes → ℝ := fun class_index => scores class_index / temperature
    let cooled_first   := APPLY_SOFTMAX cooled_scores first_class
    let cooled_second  := APPLY_SOFTMAX cooled_scores second_class
    let first_share    := APPLY_SOFTMAX scores first_class
    let second_share   := APPLY_SOFTMAX scores second_class
    let cooled_order   := cooled_first ≤ cooled_second
    let share_order    := first_share ≤ second_share
    cooled_order ↔ share_order := by
```

*Read aloud:* after dividing by a positive temperature, class one is below class two
exactly when it was before.

```lean
theorem larger_score_has_larger_share
    (scores : Classes → ℝ)
    (first_class second_class : Classes) :
    let first_share   := APPLY_SOFTMAX scores first_class
    let second_share  := APPLY_SOFTMAX scores second_class
    let share_order   := first_share ≤ second_share
    let score_order   := scores first_class ≤ scores second_class
    share_order ↔ score_order := by
```

*Read aloud:* the order of the shares is the order of the scores.

**Why it is true.** The share rises with the score, because every share has the same
total below it. Dividing all scores by a positive number keeps their order, so it keeps
the order of the shares.

![Left: the three shares of the scores 2, 1 and minus 1 against the temperature from 0.1 to 10. They draw together as the temperature rises and never cross. Right, the control: the temperature divides the score of class 1 only, and the line of class 2 crosses that of class 1 near temperature 2.](temperature-keeps-the-ranking.png)

**Measured**, 10 000 draws of 3 to 10 classes, temperatures 0.1 to 10: the order changed
0 times. With a different temperature for each class (the control) the top class changed
in 34% of draws. So one temperature cannot change the accuracy, only the confidence.
More on temperature: [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md).

> **Key takeaway.** One temperature changes how sure the model sounds, never what it answers.

## 8. Theorem 5: the loss of a sure label is never zero

**In plain words.** With at least two classes no share reaches one. So if the label says
"this class, for certain", the loss is positive for every choice of scores. With two classes and the label "yes",
a larger score always has a smaller loss, so no finite score is best.

**Rests on 4 theorems of the repository:** `sum_of_exponentials_is_greater_than_zero`,
`softmax_share_is_greater_than_zero`, `cross_entropy_equals_minus_weighted_log_of_shares`,
`softmax_share_is_less_than_one`.

```lean
theorem cross_entropy_of_a_sure_label_is_greater_than_zero [Nontrivial Classes] [DecidableEq Classes]
    (scores : Classes → ℝ)
    (chosen_class : Classes) :
    let sure_label : Classes → ℝ := Pi.single chosen_class 1
    let loss := GET_CROSS_ENTROPY sure_label scores
    0 < loss := by
```

```lean
theorem softmax_share_is_less_than_one [Nontrivial Classes]
    (scores : Classes → ℝ)
    (chosen_class : Classes) :
    let share := APPLY_SOFTMAX scores chosen_class
    share < 1 := by
```

```lean
theorem log_loss_of_label_yes_is_greater_than_zero
    (score : ℝ) :
    let loss := GET_LOG_LOSS 1 score
    0 < loss := by
```

```lean
theorem no_finite_score_is_best_for_label_yes :
    let loss_for_yes := GET_LOG_LOSS 1
    StrictAnti loss_for_yes := by
```

*Read aloud:* the loss of a sure label is positive; each share is below one; the loss
for "yes" is positive; and it strictly falls as the score grows.

**Why it is true.** Every other class has a positive share, so the true class has less
than all of it. The log of a number below one is negative, so minus the log is
positive. For "yes" the slope of the loss is the sigmoid minus one, which is always
negative.

![Left: the loss against the score for the label 1, which only falls, and for the label 0.9, which has its lowest point at ln 9. Right: the loss of one score with the label 1 after 10, 100, 1000, 10 000 and 100 000 gradient steps, about 1e-1, 1e-2, 1e-3, 1e-4 and 1e-5, a straight line on log axes.](loss-of-a-sure-label-is-never-zero.png)

**Measured**: on 6001 scores from -30 to 30 the loss for "yes" was positive (smallest
`9e-14`) and fell at every step; the loss for the label 0.9 rose somewhere (the control).
With one class the share is exactly 1, which is why the theorem asks for two. Training one
score with the label 1 gives losses of `1e-2`, `1e-3`, `1e-4`, `1e-5` at 100, 1 000,
10 000 and 100 000 steps: ten times the steps for a tenth of the loss.

> **Key takeaway.** With hard labels the training loss never reaches zero. Do not wait for it.

## 9. Theorem 6: a soft label has a finite best score

**In plain words.** If the label is strictly between zero and one, some finite score has
the least loss. It is the score whose prediction equals the label.

```lean
theorem soft_label_has_a_finite_best_score
    {label : ℝ}
    (label_pos : 0 < label)
    (label_lt_one : label < 1) :
    ∃ best_score : ℝ, ∀ score : ℝ,
      let best_loss := GET_LOG_LOSS label best_score
      let loss      := GET_LOG_LOSS label score
      best_loss ≤ loss := by
```

*Read aloud:* for a label strictly between 0 and 1 there is a best score.

```lean
theorem score_whose_prediction_equals_the_label_is_best
    {label best_score : ℝ}
    (prediction_matches : sigmoid best_score = label)
    (score : ℝ) :
    let best_loss := GET_LOG_LOSS label best_score
    let loss      := GET_LOG_LOSS label score
    best_loss ≤ loss := by
```

*Read aloud:* if the sigmoid of a score equals the label, no score has a smaller loss.

**Why it is true.** The slope of the loss is the sigmoid minus the label. It is zero
where they agree. The loss is convex (`log_loss_is_convex`), so that point is the lowest.

![Left: the loss against the score for the labels 0.6, 0.8, 0.9 and 0.99, each with a dot at its lowest point; a label nearer to 1 puts the lowest point further right. Right: the best lead of the true class's score over the others with label smoothing 0.1, against the number of classes: gradient descent lands on the formula for 3, 10 and 100 classes.](soft-label-has-a-best-score.png)

**Measured**: for 200 labels in [0.02, 0.98] the minimum sat at `ln(y / (1 - y))` to
`6e-8`. For the label 1 the lowest grid point was at the edge of the grid (the control).
**Label smoothing** with `K` classes puts `1 - e + e/K` on the true class and `e/K` on
each other one. Then the best lead of the true score is `ln((1 - e + e/K) / (e/K))`:
3.33, 4.51 and 6.80 for 3, 10 and 100 classes at `e = 0.1`, reached by gradient descent
to `2e-9`. The two theorems above are for two classes; Sections 10 to 12 prove, for
any number, that the loss is least where the shares are the labels, and what lead that asks.

> **Key takeaway.** Smoothing turns "push for ever" into "stop at this gap".

## 10. Theorem 7: the loss is at least the entropy of the labels

**In plain words.** Let the labels be positive shares that add to one, as smoothed labels
are. Whatever the scores, the cross-entropy is at least the **entropy** of the labels,
`-sum of label × log label`. This is **Gibbs' inequality**.

**Rests on 5 theorems of the repository:** `sum_of_exponentials_is_greater_than_zero`,
`softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`,
`cross_entropy_equals_minus_weighted_log_of_shares` and a helper lemma of
[`SoftLabels.lean`](SoftLabels.lean), `one_term_is_at_least_label_minus_share`.

```lean
theorem cross_entropy_is_at_least_the_entropy_of_the_labels
    {labels : Classes → ℝ}
    (labels_are_positive : ∀ i, 0 < labels i)
    (labels_sum_to_one : ∑ i, labels i = 1)
    (scores : Classes → ℝ) :
    let loss             := GET_CROSS_ENTROPY labels scores
    let entropy_of_labels := -∑ i, labels i * log (labels i)
    entropy_of_labels ≤ loss := by
```

*Read aloud:* for positive labels adding to one, the entropy of the labels is at most the
cross-entropy.

**Why it is true.** Take the entropy off the loss. What is left is a sum of
`label × (log label - log share)`. Because `log x ≤ x - 1`, each term is at least
`label - share` (the helper lemma). The labels add to one and so do the shares, so these
lower bounds add to zero.

![The loss minus the entropy of the labels for 10 000 random cases, against the largest distance between a share and its label. Every dot is above the dashed zero line, and the dots come down to it only as the distance goes to zero.](loss-is-at-least-the-entropy.png)

**Measured**, 10 000 draws of 2 to 10 classes: the loss minus the entropy was never below
zero (smallest `8e-7`). With labels that do not add to one (the control) the loss fell more
than 0.1 below the entropy in 20% of draws, so that hypothesis is needed.

> **Key takeaway.** With soft labels the training loss has a floor above zero: the entropy of the labels.

## 11. Theorem 8: the loss is the entropy exactly where the shares are the labels

**In plain words.** The floor of Theorem 7 is reached when every share equals its label,
and only then.

**Rests on:** the converse rests on the same 5 theorems as Theorem 7. The forward part
rests on 2: `sum_of_exponentials_is_greater_than_zero`,
`cross_entropy_equals_minus_weighted_log_of_shares`.

```lean
theorem cross_entropy_equals_the_entropy_where_the_shares_are_the_labels
    {labels : Classes → ℝ}
    (labels_sum_to_one : ∑ i, labels i = 1)
    {scores : Classes → ℝ}
    (shares_are_the_labels : ∀ i, APPLY_SOFTMAX scores i = labels i) :
    let loss             := GET_CROSS_ENTROPY labels scores
    let entropy_of_labels := -∑ i, labels i * log (labels i)
    loss = entropy_of_labels := by
```

```lean
theorem cross_entropy_equals_the_entropy_only_where_the_shares_are_the_labels
    {labels : Classes → ℝ}
    (labels_are_positive : ∀ i, 0 < labels i)
    (labels_sum_to_one : ∑ i, labels i = 1)
    {scores : Classes → ℝ}
    (loss_is_the_entropy :
      GET_CROSS_ENTROPY labels scores = -∑ i, labels i * log (labels i))
    (chosen_class : Classes) :
    let share := APPLY_SOFTMAX scores chosen_class
    share = labels chosen_class := by
```

*Read aloud:* if the shares are the labels, the loss is the entropy; and if the loss is the
entropy, each share is its label.

**Why it is true.** Forward: put the labels in place of the shares. Back: each term of
Theorem 7 has a slack that is zero or more. If the loss is the entropy, the slacks add to
zero, so each is zero. A slack is zero only where `share / label = 1`.

The statement is about the shares, not the scores. Adding one number to every score leaves
the shares alone (Theorem 3), so many score vectors reach the floor. That a score vector
reaching it exists is **argued**: take `score = log label`. No theorem here states it.

![Left: the loss as the first of three scores is moved away from the log of its label; it touches the dashed entropy line at one point only. Right: the loss as the same amount is added to all three scores; it lies flat on the entropy line.](loss-touches-the-entropy-only-at-the-labels.png)

**Measured**: at scores `log label + constant` (10 000 draws) the loss was the entropy to
`1e-14`; adding 0.5 to the first score alone raised it by a median 0.016 (the control).
Minimising the loss from random starts (300 draws) left the shares within `6e-9` of the
labels. Adding one constant to all scores did not move the loss, so "the best scores are
unique" is false (that control failed, as it should).

> **Key takeaway.** Cross-entropy is minimised by predicting the label shares, and by nothing else.

## 12. Theorem 9: the labels set the lead

**In plain words.** Where the shares are the labels, the lead of one class's score over
another's is the log of the ratio of their labels.

**Rests on 1 theorem of the repository:** `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem where_the_shares_are_the_labels_the_lead_is_the_log_of_the_label_ratio
    {labels scores : Classes → ℝ}
    (shares_are_the_labels : ∀ i, APPLY_SOFTMAX scores i = labels i)
    (top other : Classes) :
    let lead        := scores top - scores other
    let label_ratio := labels top / labels other
    lead = log label_ratio := by
```

*Read aloud:* if the shares are the labels, score of `top` minus score of `other` is the log
of label of `top` over label of `other`.

**Why it is true.** The two shares have the same total below them. Their ratio is the
exponential of the lead. Take the log.

With Theorem 8 this answers what **label smoothing** asks of a classifier with any number
of classes. Smoothing `e` over `K` classes puts `1 - e + e/K` on the true class and `e/K`
on each other one. At the least loss the true score leads by
`ln((1 - e + e/K) / (e/K))`, a finite number (**proved**: Theorems 8 and 9). For `e = 0.1`
that is 3.33, 4.51 and 6.80 for 3, 10 and 100 classes.

![The lead of the first score over the second at the minimum of the loss, against the log of the ratio of their labels, in 300 random cases: every dot on the diagonal. The control, label ratio minus one, curves away from it.](labels-set-the-lead.png)

**Measured**: at the minimum (300 draws) the lead matched the log ratio to `5e-8`, and the
three smoothing gaps to `2e-9`. "Lead = ratio minus one" (the control) misses by a median
0.30.

> **Key takeaway.** Label smoothing turns "push for ever" into "stop at this lead".

## 13. Theorem 10: the same kernel, whatever the loss

**In plain words.** Whatever pushes the outputs, one step moves them by the kernel applied
to that push.

```lean
theorem error_step_moves_outputs_through_the_kernel
    (predict : Weights →L[ℝ] Outputs)
    (error_of : Outputs → Outputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let stepped_weights :=
      TAKE_ERROR_STEP predict error_of learning_rate weights
    let outputs_after  := predict stepped_weights
    let outputs_before := predict weights
    let kernel_push    :=
      predict (adjoint predict (error_of outputs_before))  -- `K e`, with `K = A A†`
    outputs_after = outputs_before - learning_rate • kernel_push := by
```

*Read aloud:* the outputs after a step are the outputs before it, minus the rate times the
kernel applied to the error.

Squared error is the case "output minus label":

```lean
theorem squared_error_step_is_an_error_step
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let gradient_step :=
      TAKE_GRADIENT_STEP predict labels learning_rate weights
    let error_step :=
      TAKE_ERROR_STEP predict (fun outputs => outputs - labels) learning_rate
        weights
    gradient_step = error_step := by
```

Cross-entropy is the case "prediction minus label" (two classes, total over the examples):

```lean
theorem total_log_loss_slope_is_error_times_features
    (weights direction : Weights) :
    let rate := ∑ i, (sigmoid (predict weights i) - labels i)
      * predict direction i
    HasDerivAt
      (fun fraction : ℝ =>
        GET_TOTAL_LOG_LOSS predict labels (weights + fraction • direction))
      rate 0 := by
```

```lean
theorem overlap_with_pulled_back_vector_is_a_sum
    (error : ExampleScores Examples)
    (direction : Weights) :
    let pulled_back := inner ℝ (adjoint predict error) direction
    let summed      := ∑ i, error i * predict direction i
    pulled_back = summed := by
```

*Read aloud:* the total loss changes at the rate of each example's error times how fast its
score moves; and that sum is the overlap of the direction with `A.T @ error`, so
`A.T @ error` is the gradient.

**Why it is true.** A step adds a multiple of `A.T @ error` to the weights. The model is
linear, so the outputs change by `A @ A.T @ error`. It is the argument of the chapter
[The kernel](../../why-networks-obey-it/the-kernel/README.md), with "output minus label"
replaced by any `error_of`.

![For eight examples, the change of each score in one cross-entropy step: measured, and from the kernel applied to prediction minus label, the two bars equal; without the kernel the bars differ.](one-step-goes-through-the-kernel.png)

**Measured**, 300 random linear models: the step and the kernel formula differ by at most
`5e-15` (matrix algebra, so it could only fail if the code disagreed with the statement).
With the identity in place of the kernel, the median gap is 0.70 (the control). The
finite-difference gradient matches error times features to `3e-9` ("score minus label"
misses by a median of 10).

> **Key takeaway.** A classifier linear in its weights learns through the same kernel. Only the error changes.

## 14. Theorem 11: same kernel, same learner, and least travel

**In plain words.** Two models with the same kernel that start from the same outputs have
the same outputs after every step, under any loss. And training never leaves the
directions of the features, so no weights with the same outputs are nearer to the start.

```lean
theorem same_kernel_gives_same_outputs_for_any_loss
    {predict : Weights →L[ℝ] Outputs}
    {other_predict : OtherWeights →L[ℝ] Outputs}
    (same_kernel : ∀ vector,
      predict (adjoint predict vector)
        = other_predict (adjoint other_predict vector))
    (error_of : Outputs → Outputs)
    (learning_rate : ℝ)
    {start_weights : Weights}
    {other_start_weights : OtherWeights}
    (same_start_outputs :
      predict start_weights = other_predict other_start_weights)
    (step_count : ℕ) :
    let trained_weights :=
      (TAKE_ERROR_STEP predict error_of learning_rate)^[step_count]
        start_weights
    let other_trained_weights :=
      (TAKE_ERROR_STEP other_predict error_of learning_rate)^[step_count]
        other_start_weights
    let outputs       := predict trained_weights
    let other_outputs := other_predict other_trained_weights
    outputs = other_outputs := by
```

*Read aloud:* equal kernels and equal start outputs give equal outputs after any number of
steps.

```lean
theorem training_takes_least_travel_for_any_loss
    (predict : Weights →L[ℝ] Outputs)
    (error_of : Outputs → Outputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ)
    {other_weights : Weights}
    (same_outputs :
      predict other_weights
        = predict ((TAKE_ERROR_STEP predict error_of learning_rate)^[step_count]
            start_weights)) :
    let trained_weights :=
      (TAKE_ERROR_STEP predict error_of learning_rate)^[step_count]
        start_weights
    let trained_distance := ‖trained_weights - start_weights‖
    let other_distance   := ‖other_weights - start_weights‖
    trained_distance ≤ other_distance := by
```

*Read aloud:* the trained weights are no further from the start than any other weights with
the same outputs.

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

So the Fourier model and the ReLU model of
[Fourier and ReLU bridge](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md)
are the same classifier too (**argued**: their kernels agree there).

**Why it is true.** Theorem 10 shows that the outputs move by a rule that mentions only the
kernel and the outputs. Every step adds `A.T @ something`, and a move of that form is the
shortest one that changes the outputs as it does.

![Left: the largest difference between the outputs of two models against the steps: about 1e-15 for a model with rotated weights and the same kernel, and about 1 for a model with another kernel. Right: the distance travelled divided by the least distance to the same outputs, exactly 1 for plain gradient steps and rising to 1.5 when each coordinate of the step is scaled.](same-kernel-and-least-travel.png)

**Measured**, 12 examples and 30 weights, 500 steps: two models with the same kernel had
outputs within `4e-15`, with weights 36 apart; another kernel differed by 2.1 (the
control). Plain steps travelled the least distance to within `2e-14`. Steps with a fixed
per-coordinate scale (factors 0.1 to 10, the control) travelled 1.52 times as far as
needed. A fixed scale is not Adam, and Adam itself was not tested (**open**).

> **Key takeaway.** For a linear model under plain gradient descent, the kernel decides the outputs and the travel is the least possible.

## 15. Theorem 12: one valley, and a budget of movement

**In plain words.** On a straight line between two settings of the weights the
cross-entropy stays below the straight line between the two end losses. So there is no
hill between them. And going a share `t` of the way to better weights removes at least the
share `t` of the gap in loss.

**Rests on 3 theorems of the repository:** `log_loss_slope_is_prediction_minus_label`,
`slope_of_log_loss`, `log_loss_is_convex`. The two corollaries rest on the first statement
as well.

```lean
theorem total_log_loss_on_a_line_is_at_most_the_blend
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let loss_along :=
      GET_TOTAL_LOG_LOSS predict labels
        (MOVE_ALONG start_weights end_weights fraction)
    let start_loss := GET_TOTAL_LOG_LOSS predict labels start_weights
    let end_loss   := GET_TOTAL_LOG_LOSS predict labels end_weights
    let blend      := (1 - fraction) * start_loss + fraction * end_loss  -- the straight line between the end losses
    loss_along ≤ blend := by
```

```lean
theorem no_hill_between_two_settings
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let loss_along :=
      GET_TOTAL_LOG_LOSS predict labels
        (MOVE_ALONG start_weights end_weights fraction)
    let start_loss := GET_TOTAL_LOG_LOSS predict labels start_weights
    let end_loss   := GET_TOTAL_LOG_LOSS predict labels end_weights
    let worse_end  := max start_loss end_loss
    loss_along ≤ worse_end := by
```

```lean
theorem budget_of_movement_buys_its_share_of_log_loss
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let loss_along :=
      GET_TOTAL_LOG_LOSS predict labels
        (MOVE_ALONG start_weights end_weights fraction)
    let start_loss := GET_TOTAL_LOG_LOSS predict labels start_weights
    let end_loss   := GET_TOTAL_LOG_LOSS predict labels end_weights
    let gap        := start_loss - end_loss
    let share_of_gap := fraction * gap
    let loss_removed := start_loss - loss_along
    share_of_gap ≤ loss_removed := by
```

*Read aloud:* the loss on the line is at most the blend of the ends; it is never above the
worse end; going a fraction of the way removes at least that fraction of the gap. For
squared error on the outputs of a linear model the error left along the way to a fit is
exactly `1 - t` (**argued**). Here it is a bound.

**Why it is true.** The log loss is convex in the score, the score is linear in the
weights, and a sum of convex functions is convex.

![Left: the cross-entropy on a line between two random settings of the weights, a smooth dip below the dashed blend of the two ends. Right: squared error on the sigmoid of the same model, on the line where it rises furthest above the blend, a hill of about 2.4.](one-valley.png)

**Measured**, 1000 pairs of settings, 101 points each: the cross-entropy never rose above
the blend; that it never removed less than its share is the same inequality rearranged. Squared error on the sigmoid of the same
model rose above the blend by 2.4 (the control).

> **Key takeaway.** A two-class linear classifier trained on cross-entropy has no bad valleys. Squared error on a sigmoid has hills.

## 16. Theorem 13: the push on a score is at most one

**In plain words.** For a label between zero and one, share minus label is never larger
than one in size.

**Rests on 3 theorems of the repository:** `sum_of_exponentials_is_greater_than_zero`,
`softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`.

```lean
theorem push_on_a_score_is_at_most_one
    {labels : Classes → ℝ}
    (scores : Classes → ℝ)
    (chosen_class : Classes)
    (label_nonneg : 0 ≤ labels chosen_class)
    (label_le_one : labels chosen_class ≤ 1) :
    let push := APPLY_SOFTMAX scores chosen_class - labels chosen_class
    |push| ≤ 1 := by
```

*Read aloud:* the size of share minus label is at most one.

**Why it is true.** A share is between zero and one, and so is the label. Two numbers in
that range are at most one apart.

![Histograms of share minus label over 10 000 random cases. Left, labels between 0 and 1: everything lies between the dashed lines at minus 1 and 1. Right, the control with labels between minus 1 and 2: the histogram spills past both lines.](push-is-at-most-one.png)

**Measured**, 10 000 draws: the largest size was 0.99999. With labels in [-1, 2] (the
control) 33% of draws were above one. The bound is on the gradient **with respect to the
scores**. The gradient on the weights is `A.T` times it, so it also grows with the size of
the features (**argued**).

> **Key takeaway.** However wrong the model is, one example pushes one score by at most one.

## 17. Theorem 14: zero scores cost the log of the number of classes

**In plain words.** With every score zero all shares are equal, and the loss is `ln K`.

**Rests on no other theorem of the repository.**

```lean
theorem cross_entropy_of_zero_scores_is_the_log_of_the_class_count
    (labels : Classes → ℝ) :
    let zero_scores : Classes → ℝ := fun _ => 0
    let loss        := GET_CROSS_ENTROPY labels zero_scores
    let class_count : ℝ := Fintype.card Classes
    loss = log class_count := by
```

*Read aloud:* the loss of the zero scores is the log of the class count, whatever the labels.

**Why it is true.** Each exponential is one, so their sum is `K`. The other part of the
loss is labels times zero.

![Left: the loss with every score zero against the number of classes, on the curve ln K. Right: the distance of the loss from ln K, zero for zero scores and between about 0.1 and 40 for the control with every score 1.](zero-scores-cost-the-log-of-the-class-count.png)

**Measured**, 1 to 1000 classes with arbitrary labels: the gap to `ln K` was exactly zero.
With every score 1 and the same labels (the control, which do not add to one) the median
distance was 4.5.

> **Key takeaway.** At the start of training expect a loss near `ln K`: 2.30 for 10 classes, 6.91 for 1000.

## 18. Theorem 15: the sigmoid is a softmax of two classes

**In plain words.** Give "yes" the score `s` and "no" the score zero. The softmax share of
"yes" is the sigmoid of `s`.

**Rests on no other theorem of the repository.**

```lean
theorem sigmoid_is_the_softmax_of_two_classes
    (score : ℝ) :
    let two_scores : Bool → ℝ := fun says_yes => if says_yes then score else 0
    let share_of_yes := APPLY_SOFTMAX two_scores true
    let sigmoid      := 1 / (1 + exp (-score))
    share_of_yes = sigmoid := by
```

*Read aloud:* the share of "yes" equals one over one plus `exp(-score)`.

**Why it is true.** The share is `exp(s) / (exp(s) + 1)`. Divide top and bottom by `exp(s)`.

![The sigmoid curve with dots, the softmax of the two scores (score, 0), lying on it. A dashed curve, the softmax of (score, minus score), is steeper and misses it.](sigmoid-is-the-softmax-of-two-classes.png)

**Measured**, 10 000 scores in [-30, 30]: the gap was `1e-16`. The control, the scores
`(score, -score)`, **failed as designed the first time**: its median gap was `3.5e-7`,
under the 0.1 predicted, because both curves are flat at 0 or 1 over most of that range.
A second prediction, written before the rerun, used scores in [-3, 3]: the median gap was
0.10, above the 0.05 asked for.

> **Key takeaway.** Binary classification with a sigmoid is the two-class softmax with one score held at zero.

## 19. Theorem 16: many classes on a linear model

**In plain words.** A linear model can give one score for each pair of an example and a
class. The total loss is then convex in the weights, so there is no hill between two
settings. Its slope is "share minus label" carried back through the model.

**Rests on the theorems of Sections 5, 6, 10 and 11.** The file is
[`ManyClasses.lean`](ManyClasses.lean).

```lean
theorem total_cross_entropy_slope_is_share_minus_label_carried_back
    [CompleteSpace Weights]
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (labels : LabelShares Examples Classes)
    (weights direction : Weights) :
    let error := TAKE_CLASS_ERROR labels (predict weights)
    let rate := ⟪adjoint predict error, direction⟫_ℝ
    HasDerivAt
      (fun fraction : ℝ =>
        GET_TOTAL_CROSS_ENTROPY predict labels (weights + fraction • direction))
      rate 0 := by
```

```lean
theorem total_cross_entropy_of_many_classes_is_convex_in_the_weights
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    (labels : LabelShares Examples Classes) :
    ConvexOn ℝ Set.univ (GET_TOTAL_CROSS_ENTROPY predict labels) := by
```

*Read aloud:* along any direction the loss changes at the rate "pulled back error overlapped
with the direction", and the loss is convex in the weights.

**Why it is true.** The slope is Theorem 2 added over the examples. For convexity, take the
shares at a point between two settings. Theorem 7 says each end loses at least the entropy of
those shares, Theorem 8 says the point between loses exactly that, and the rest of the
loss is linear in the scores.

So a gradient step is one of the steps of Theorem 11 with the error `shares - labels`, and
the statements about the same kernel and the least travel hold for any number of classes
(**proved**: they are stated for any error and any space of outputs).

![Left: total loss of a linear model with three classes along a random line of weights, one valley. Right: its slope along the line, by finite differences and by carrying the error back, the two curves on top of each other.](many-classes-one-valley.png)

*12 examples, 3 classes, one random line, one seed (**measured**). The two slopes differ by at
most `1.0e-8`, and every second difference is positive.*

**Takeaway:** nothing about one valley or one kernel depends on there being two classes.

## 20. Theorem 17: on separable data the loss has no lowest point

**In plain words.** Suppose some weights give the correct class of every example the largest
score. Then scaling those weights up lowers the loss at every step, the loss tends to zero,
and no weights give zero.

```lean
theorem on_separated_data_scaling_the_separating_weights_up_lowers_the_loss
    [Nontrivial Classes] [Nonempty Examples]
    {predict : Weights →L[ℝ] ClassScores Examples Classes}
    {correct_class : Examples → Classes}
    {weights : Weights}
    (separated : IS_SEPARATED_BY predict correct_class weights) :
    let loss_at_scale : ℝ → ℝ := fun scale =>
      GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class) (scale • weights)
    StrictAnti loss_at_scale := by
```

```lean
theorem on_separated_data_scaling_the_separating_weights_up_takes_the_loss_to_zero
    {predict : Weights →L[ℝ] ClassScores Examples Classes}
    {correct_class : Examples → Classes}
    {weights : Weights}
    (separated : IS_SEPARATED_BY predict correct_class weights) :
    let loss_at_scale : ℝ → ℝ := fun scale =>
      GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class) (scale • weights)
    Tendsto loss_at_scale atTop (𝓝 0) := by
```

```lean
theorem on_separated_data_the_least_loss_is_zero_and_is_not_attained
    [Nontrivial Classes] [Nonempty Examples]
    {predict : Weights →L[ℝ] ClassScores Examples Classes}
    {correct_class : Examples → Classes}
    {weights : Weights}
    (separated : IS_SEPARATED_BY predict correct_class weights) :
    let all_losses := Set.range
      (GET_TOTAL_CROSS_ENTROPY predict (MAKE_SURE_LABELS correct_class))
    IsGLB all_losses 0 ∧ (0 : ℝ) ∉ all_losses := by
```

*Read aloud:* on separated data, with at least two classes and one example, the greatest
lower bound of the loss over all weights is zero, and zero is not one of the losses.

**Why it is true.** The loss of one example is the log of one plus the exponentials of the
other classes' leads. Those leads are below zero, so each exponential falls towards zero as
the weights are scaled up, and none ever reaches it.

This is about the loss. That gradient descent itself drives the weights to infinity along the
widest margin is a different statement (**recollected**, Section 23).

![Total loss on a log scale against the scale of weights that separate the data: it falls at every step, by a straight line on the log scale once large.](separable-loss-has-no-lowest-point.png)

*The same 12 examples, labelled so that some weights separate them (**measured**): the loss
falls at every one of 400 steps of the scale and is `2.1e-5` at scale 40.*

**Takeaway:** on separable data there is no best set of weights to converge to. Something
else (stopping, decay, soft labels) has to stop the growth.

## 21. Theorem 18: weight decay gives one minimiser, of bounded length

**In plain words.** Let each example's labels be shares, and add `decay / 2 × length²` to the loss, with `decay` positive. Then exactly one setting of the
weights is lowest, and `decay × length²` there is at most `2 × examples × ln K`.

```lean
theorem weight_decay_gives_exactly_one_minimiser_of_bounded_length
    (predict : Weights →L[ℝ] ClassScores Examples Classes)
    {labels : LabelShares Examples Classes}
    (labels_nonneg : ∀ example_index i, 0 ≤ labels example_index i)
    (labels_sum_to_one : ∀ example_index, ∑ i, labels example_index i = 1)
    {decay : ℝ}
    (decay_pos : 0 < decay) :
    let penalised : Weights → ℝ := fun weights =>
      GET_TOTAL_CROSS_ENTROPY predict labels weights + decay / 2 * ‖weights‖ ^ 2
    let example_count : ℝ := Fintype.card Examples
    let class_count : ℝ := Fintype.card Classes
    ∃ best_weights,
      (∀ weights, penalised best_weights ≤ penalised weights) ∧
      (∀ other_weights, (∀ weights, penalised other_weights ≤ penalised weights) →
        other_weights = best_weights) ∧
      decay * ‖best_weights‖ ^ 2 ≤ 2 * (example_count * log class_count) := by
```

*Read aloud:* for labels that are shares and a positive decay, the penalised loss has one
minimiser, and its penalty is at most the loss of the zero weights.

**Why it is true.** The loss is never negative and the penalty grows without limit, so a
lowest point exists. The loss is convex and the penalty is strictly convex, so there is only
one. It is no higher than at zero weights, where the loss is `examples × ln K` (Theorem 14).

![Length of the minimiser against weight decay on log axes, for decays from 0.0001 to 10: it grows as the decay falls and stays well below the bound, the square root of twice 12 times ln 3 over the decay.](weight-decay-bounds-the-weights.png)

*16 decays, the minimiser found by BFGS (**measured**). `decay × length²` is at most 0.16 of
`2 × 12 × ln 3`, so the bound holds with room to spare on this data.*

**Takeaway:** any positive weight decay turns the endless growth of Theorem 17 into a finite
answer. The bound on the length shrinks like `1 / √decay`.

## 22. Theorem 19: squared error on a sigmoid stops pushing when confidently wrong

**In plain words.** For a label between zero and one, the slope of `(sigmoid - label)² / 2`
in the score is at most `exp(-|score|)`. For the label "yes" and a score far below zero it
tends to zero, while the slope of the log loss tends to `-1`.

```lean
theorem squared_error_on_a_sigmoid_has_a_slope_of_at_most_the_exponential_of_minus_the_size_of_the_score
    {label : ℝ}
    (label_nonneg : 0 ≤ label)
    (label_le_one : label ≤ 1)
    (score : ℝ) :
    let loss : ℝ → ℝ := fun input => (sigmoid input - label) ^ 2 / 2
    let rate := (sigmoid score - label) * (sigmoid score * (1 - sigmoid score))
    HasDerivAt loss rate score ∧ |rate| ≤ exp (-|score|) := by
```

```lean
theorem squared_error_slope_vanishes_for_a_confident_wrong_answer_and_log_loss_slope_does_not :
    let squared_loss : ℝ → ℝ := fun score => (sigmoid score - 1) ^ 2 / 2
    let squared_slope : ℝ → ℝ := fun score =>
      (sigmoid score - 1) * (sigmoid score * (1 - sigmoid score))
    let log_slope : ℝ → ℝ := fun score => sigmoid score - 1
    Tendsto squared_loss atBot (𝓝 (1 / 2))
      ∧ Tendsto squared_slope atBot (𝓝 0)
      ∧ Tendsto log_slope atBot (𝓝 (-1)) := by
```

![Size of the slope in the score against the score, for the label yes. The log loss slope goes to one for very negative scores; the squared error slope goes to zero on both sides and stays under exp of minus the size of the score.](squared-error-stops-pushing.png)

*801 scores from -20 to 20 (**measured**). At score -20 the squared error slope is `2.1e-9` and
the log loss slope is -1.000; the bound is never exceeded.*

*Read aloud:* at a confident wrong answer the squared error stays near one half and its slope
goes to zero; the slope of the log loss stays near minus one.

**Why it is true.** The slope is `(sigmoid - label) × sigmoid × (1 - sigmoid)`. The last two
factors multiply to at most `exp(-|score|)`.

**Takeaway:** use cross-entropy with a sigmoid or softmax output. With squared error a badly
wrong, very sure answer is almost never corrected.

## 23. Confidence, and weights that keep growing

Theorems 4, 17 and 18 cover only parts of this section. It is **measured** on small linear models.

**Longer training, more confident.** 100 training examples, 50 inputs, labels drawn from
a noisy true model. 5000 held-out examples fit a temperature. 20 000 test examples.

![Left: mean confidence, confidence on wrong answers and accuracy against gradient steps: confidence climbs from about 0.54 to 0.99 while accuracy stays near 0.69, and after temperature scaling the confidence follows the accuracy. Right: the training loss falls, the test loss climbs from about 0.6 to 9, and the test loss after temperature scaling stays near 0.6.](confidence-grows-and-temperature-repairs.png)

| steps | accuracy | mean confidence | confidence when wrong | test loss |
|---|---|---|---|---|
| 100 | 0.695 | 0.863 | 0.813 | 0.81 |
| 100 000 | 0.673 | 0.988 | 0.982 | 8.80 |

The hypothesis held: the model grew surer, also where it was wrong. A temperature of 46,
fitted on the held-out examples, brought the test loss to 0.60 and the confidence to
0.67, with the accuracy unchanged, as Theorem 4 says it must be. The known drift toward
overconfidence in deep networks is **recollected** (Guo et al. 2017 [@guo2017calibration]).
This toy is linear and badly overfit on purpose, so the size of the repair is its own.

**Growing weights.** 40 points in two separable groups in the plane.

![Left: the length of the weights against steps, climbing for hard labels up to a million steps and levelling off for labels 0.1 and 0.9 and for weight decay 0.01. Middle: one minus the cosine of the angle to the widest-margin direction, falling slowly. Right: the two groups with the boundary after 100 steps, after a million steps, and the widest-margin line.](weights-grow-and-turn.png)

- **Smoothing and weight decay stop the growth.** The length at 100 000 steps over that at
  10 000 was 1.47 with hard labels, 1.00 with labels 0.9 and 0.1, and 1.00 with weight
  decay 0.01.
- **Growth without limit, slowly.** Over the factors of ten from 1 000 steps to 1 000 000
  the length gained 3.4, 4.0 and 4.2. That is close to logarithmic. It was 5.2 at 1 000
  steps and 16.9 at 1 000 000.
- **The direction turns toward the widest margin.** The cosine with it was 0.924 at 100
  steps, 0.994 at 100 000 and 0.995 at 1 000 000. The limit is a theorem of Soudry et al.
  2018 [@soudry2018implicit] (**recollected**). The run shows the approach and also how
  slow it is.

## 24. Speed, and why not squared error

Under squared error the error of a linear model along each direction of the kernel is multiplied by a fixed factor at every step
(**proved** in [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean);
the largest stable step is in [`EdgeOfStability.lean`](EdgeOfStability.lean); see also
[The largest step](../../connection-to-how-training-works/the-largest-step/README.md)).
Under cross-entropy the error is not a linear function of the outputs, so the factor
changes as training goes.

![Left: the share of the error along the strongest kernel direction removed by each step: a flat 0.1 for squared error (drawn while the error is above 1e-8), and for cross-entropy falling from 0.025 to 0.0005 over 2000 steps. Right: the predicted share of the true class for a score that starts confidently wrong: cross-entropy passes one half after 7 steps, squared error on the sigmoid after 426.](rates-change-and-squared-error-stalls.png)

**Measured**, one random model (12 examples, 30 weights): under cross-entropy the share
removed per step along the strongest direction fell by a factor of 51 between step 0 and
step 2000. Under squared error it moved by `2e-7` (over the 159 steps before the error
passed below `1e-8`). A rule for how the rate changes is **open**.

**Why not squared error on the probability.** Start one score at -6 with the label 1.
Cross-entropy passes a prediction of one half in 7 steps. Squared error on the sigmoid
needs 426. Its gradient has an extra factor `sigmoid × (1 - sigmoid)`, which is nearly zero when the model
is confident, even when it is wrong (**proved**, Theorem 19).

## What to do with it

1. **Give your loss the raw scores, not the probabilities.** Use the library's
   cross-entropy or log-softmax. It subtracts the largest score inside, which changes no
   share (**proved**) and avoids overflow (**measured**: the textbook formula fails from a
   top score of 89 in float32).
2. **Do not train a classifier with squared error on the softmax output.** It learns very
   slowly where it is confidently wrong (**measured**, one score) and puts hills in the
   loss (**measured**, a linear model).
3. **Do not wait for the training loss to reach zero.** With hard labels it cannot
   (**proved**). Stop by a held-out loss or a fixed number of steps (**argued**).
4. **If the weights keep growing, give the loss a floor.** Label smoothing gives a finite
   best score (**proved** for two classes, Section 9). With any number of classes the loss
   is least where the shares are the smoothed labels, at a finite lead (**proved**, Sections
   11 and 12). Weight decay levelled the weights off too (**measured**). With soft labels,
   compare the training loss with the entropy of the labels, not with zero (**proved**,
   Section 10).
5. **Watch the held-out loss, not only the accuracy.** In the toy the accuracy moved from
   0.695 to 0.673 while the test loss went from 0.81 to 8.8 (**measured**).
6. **If you need probabilities you can trust, fit one temperature on held-out data.** It
   cannot change the accuracy (**proved**). It took the toy's test loss from 8.8 to 0.60
   (**measured**). A temperature for each class can change the answers (**measured**).
7. **Check your loss at the start.** With all scores zero the loss is `ln K` (**proved**,
   Section 17). A network at its start has small scores, not zero ones, so expect a number
   near it (**argued**). If it is far from that, look for a bug or a large initial scale.
   The gradient on the scores must be `softmax - label` (**proved**, Section 5), and no
   entry of it is larger than one in size for labels in [0, 1] (**proved**, Section 16).
   An entry above one means a bug.
8. **For reinforcement learning, read a policy-gradient step as a cross-entropy step**
   toward the action taken, times the reward (**proved**, one step).

## How this meets the squiggly line

The theorem of the book says that a line gets near the data by being steep. For a model
linear in its weights, doubling the weights doubles every score and the slope of the
function (**argued**). A classifier trained for long on labels it can separate keeps
growing its weights (**measured**, logarithmically, Section 23), so it grows steeper
without limit (**argued**). Cross-entropy is a pressure toward a squigglier line, and
smoothing, weight decay and stopping early hold it back.

The kernel and the least-travel statements are unchanged, so the rest of the supporting
material applies to classifiers with "error" read as "prediction minus label". A
classifier that separates its data has no nearest fit, so "travel to the fit" has no
meaning. Travel to a given loss does (**argued**).

## What is not shown

- The turn to the widest-margin direction: **recollected** (Soudry et al. 2018
  [@soudry2018implicit]), measured on one data set, not formalised.
- The speed under cross-entropy. The rates change (**measured**); how is **open**.
- That some score vector reaches the floor of Theorem 7: **argued** (`score = log label`).
  What it looks like when reached is proved (Sections 11 and 12).
- That gradient descent drives the weights to infinity on separable data: **argued** and
  **measured**. Theorem 17 says the loss has no lowest point; it does not say what the steps
  do.
- That longer training makes deep networks overconfident, and that a temperature repairs
  them: **recollected**. Here it is **measured** on one linear toy, one seed.
- Early stopping: **argued** to limit growth; no theorem here.
- Policy gradient over several steps, where the reward depends on later actions.
- Deep networks. The kernel is fixed, as everywhere in these pages (**open**).
- Adam, momentum and mini-batches. The model theorems are for plain full-batch steps.

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-classification/cross-entropy/cross_entropy.ipynb
```

It needs numpy, scipy and seaborn and runs on a CPU. The first run made 25 checks, one
seed: 16 of theorems, each with a control that must fail, and 9 hypotheses. All held, and
all 16 controls failed as they should. The theorems of `SoftLabels.lean` added 7 checks and
a follow-up (P7b). All held. Of their controls, one (P7) did not fail as predicted; its
corrected version did (Section 18). Much of this is true by
construction, given how the code computes a share and a loss, and is not evidence: checks
2, 6, 7, 8, 9, P5, P6, P7 and P7b (identities of the softmax code), the loss-is-positive
part of check 10 and the edge control of check 11. In the same way the controls of checks 6
and 9 and the "not unique" control of P3 cannot come out otherwise. The kernel step (12)
is matrix algebra, and the two numbers of check 16 are one inequality written twice. They
can only catch a disagreement between code and statement.

## Check yourself

1. Two classes with scores `(0, 0)` and the label `(1, 0)`. What is "prediction minus
   label"?
2. A classifier gives the label "yes" a score of 10. Is its loss zero? Could a higher
   score do better?
3. The label is 0.8. Which score is best, and is it finite?
4. You add 1000 to every score. What happens to the shares, and what may happen to a
   program?
5. After training, you divide all scores by 3. What happens to the accuracy?
6. The labels are `(0.9, 0.1)`. Can the loss be zero? What is the least it can be?
7. A model predicts the shares `(0.7, 0.3)` for the labels `(0.9, 0.1)`. Is its loss at
   the floor?
8. With two classes and labels `(0.9, 0.1)`, by how much does score 1 lead score 2 at the
   least loss?
9. A ten-class classifier has all scores zero. What is its loss?
10. Can one example push one score by 5?
11. Which two scores give a softmax share equal to the sigmoid of `s`?

**Answers.** (1) Both shares are 0.5, so it is `(-0.5, 0.5)`, by
`cross_entropy_slope_is_prediction_minus_label`. (2) No. The loss is positive, about
0.000045 (`log_loss_of_label_yes_is_greater_than_zero`), and a higher score always has a
smaller one (`no_finite_score_is_best_for_label_yes`). (3) The score whose sigmoid is
0.8, which is `ln 4`, about 1.39. It is finite (`soft_label_has_a_finite_best_score`).
(4) Nothing happens to the shares (`softmax_ignores_a_constant_added_to_every_score`). A
program that exponentiates first overflows. (5) Nothing: the ranking is the same
(`temperature_never_changes_the_ranking`). (6) No. At least the entropy,
`-(0.9 ln 0.9 + 0.1 ln 0.1)`, about 0.325
(`cross_entropy_is_at_least_the_entropy_of_the_labels`). (7) No: the floor is reached only
where the shares are the labels
(`cross_entropy_equals_the_entropy_only_where_the_shares_are_the_labels`). (8) By
`ln(0.9 / 0.1) = ln 9`, about 2.2
(`where_the_shares_are_the_labels_the_lead_is_the_log_of_the_label_ratio`). (9) `ln 10`,
about 2.30 (`cross_entropy_of_zero_scores_is_the_log_of_the_class_count`). (10) No, for a
label between 0 and 1 (`push_on_a_score_is_at_most_one`). (11) `s` and 0
(`sigmoid_is_the_softmax_of_two_classes`).

## Key takeaways

- **Theorem 1.** Policy gradient is cross-entropy toward the action taken, times the reward.
- **Theorem 2.** The push on each score is its share minus its label.
- **Theorem 3.** Shares are positive, add to one, and ignore a shift of all scores.
- **Theorem 4.** A temperature never changes the ranking.
- **Theorem 5.** With at least two classes a sure label's loss is never zero; for the two-class "yes" no finite score is best.
- **Theorem 6.** With two classes and a soft label there is a finite best score.
- **Theorem 7.** The loss is at least the entropy of the labels (Gibbs' inequality).
- **Theorem 8.** It equals the entropy exactly where the shares are the labels.
- **Theorem 9.** There the lead of one score over another is the log of their label ratio.
- **Theorem 10.** A linear classifier moves through the same kernel as under squared error.
- **Theorem 11.** Same kernel, same learner; plain descent travels the least.
- **Theorem 12.** One valley; a share of the way buys at least that share of the gap.
- **Theorem 13.** The push on a score is at most one.
- **Theorem 14.** Zero scores cost `ln K`.
- **Theorem 15.** The sigmoid is the softmax of the two scores `(score, 0)`.
- **Theorem 16.** With many classes the loss of a linear model is still one valley.
- **Theorem 17.** On separable data the loss tends to zero and never reaches it.
- **Theorem 18.** Weight decay gives one minimiser, of bounded length.
- **Theorem 19.** Squared error on a sigmoid stops pushing when confidently wrong.

## Our contributions

No new result: the nineteen theorems are standard facts about softmax, cross-entropy and linear classifiers.

- **New measurement.** On a linear toy made to overfit, mean confidence rose from 0.863 at 100 steps to 0.988 at 100 000 and test loss from 0.81 to 8.80; one fitted temperature of 46 brought the test loss to 0.60 (one seed). **measured**.
- **New proof in Lean.** That two models with the same kernel give the same outputs under any loss, and that the cross-entropy of a linear classifier has no hill between two settings; the proofs checked by Lean (`same_kernel_gives_same_outputs_for_any_loss`, `no_hill_between_two_settings`) were written for this book. **proved**.
- **Known.** The softmax gradient, Gibbs' inequality, convexity of logistic loss, temperature scaling (Guo and others, 2017) and the widest-margin limit of gradient descent (Soudry and others, 2018 [@soudry2018implicit]).

## Bibliography

- [@guo2017calibration]
- [@soudry2018implicit]
