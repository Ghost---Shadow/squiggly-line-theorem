# Dropout, noise and other regularisers

**In the repository:**
[`Dropout.lean`](Dropout.lean),
[`Regularisers.lean`](Regularisers.lean),
notes [`dropout.md`](../dropout/README.md) and
[`../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md`](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md).
**You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md), [One factor, again and again](../../a-map/one-factor/README.md) and [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md).
The words *strength*, *pattern* and *slope* have pictures in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Dropout, input noise and weight penalties look unrelated. In the simple model they
> are close relatives, so you can tell what each one adds.
>
> **Where it fits.** A fundamental on the Learning side. [Dropout is weight decay](../dropout/README.md)
> proves the closest of these relations in full.

## The main claim

> Under dropout, the expected squared error is the plain squared error
> plus a penalty: the variance of the mask times the sum of the squared
> shares of the features.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the example of this chapter, a schematic drawn by a script from the chapter's numbers. Five stacked bars for the answer made of the share 3 of feature 1 and the share 1 of feature 2, each times its mask: no dropout gives 4, and the four mask outcomes 0 and 0, 0 and 2, 2 and 0, 2 and 2 give answers 0, 2, 6 and 8 with squared errors 16, 4, 4 and 16, which average to 10.](diagram-dropout-masks.png)

In Lean:

```lean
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

The pages after this one are details, and optional:

- [Dropout is weight decay](../dropout/README.md)

## The idea

**Dropout** switches off a random part of the model at every training
step. In the usual form each feature is kept with probability
`keep_probability`, and if kept it is scaled up by `1 / keep_probability`,
so that nothing changes on average. Srivastava et al. 2014
[@srivastava2014dropout] instead multiply the weights by the keep
probability at test time, and note this form as another way to the same
effect (section 10, read in the paper). That sounds unlike weight decay. For a model that is linear in its
weights, with squared error, it is weight decay under another name. This
is known (Srivastava et al. 2014 [@srivastava2014dropout, section 9];
Wager, Wang and Liang 2013 [@wager2013dropout]; both read in the papers).
Here it is proved.

The same idea works for other habits that add noise or a nudge. Each one
turns out to be a charge on slope, or a floor on travel, as in the chapter [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md).

> Under dropout, the expected squared error is the plain squared error
> plus a penalty: the variance of the mask times the sum of the squared
> shares of the features.

## An example you can do by hand

One example with label 4. Two features, and the model's answer is the
sum of two **shares** (a feature times its weight). The shares are 3 and
1, so with no dropout the answer is 4 and the plain error is 0. The label,
the shares and the answers are heights on the output axis, an error is a
squared height, and a mask, its probability and its variance have no unit.

Keep each feature with probability `1 / 2`. Each mask is then 0 or 2 with
equal chance. Its mean is 1, and its variance is
`(1 − 1/2) / (1/2) = 1`. The four outcomes are equally likely:

| masks | answer | squared error |
|---|---|---|
| 0, 0 | 0 | 16 |
| 0, 2 | 2 | 4 |
| 2, 0 | 6 | 4 |
| 2, 2 | 8 | 16 |

The mean squared error is `(16 + 4 + 4 + 16) / 4 = 10`. The formula says
`0 + 1 × (3² + 1²) = 10`. It matches. With keep probability `9 / 10` the
variance is `(1/10) / (9/10) = 1/9`, and the penalty is `10 / 9`.

![Diagram of the example of this chapter, a schematic drawn by a script from the chapter's numbers. Five stacked bars for the answer made of the share 3 of feature 1 and the share 1 of feature 2, each times its mask: no dropout gives 4, and the four mask outcomes 0 and 0, 0 and 2, 2 and 0, 2 and 2 give answers 0, 2, 6 and 8 with squared errors 16, 4, 4 and 16, which average to 10.](diagram-dropout-masks.png)

*Diagram of the example above, drawn from its numbers by `book/fundamentals-the-shortest-trip/the-shortest-trip/diagrams.ipynb`; it is a schematic, not a measurement. Look at the dashed line at the label 4: the plain answer sits on it, and the four random masks land off it by 4, 2, 2 and 4, whose squares average to the penalty 10.*

Noise on the input works the same way. Take the line `2 × input` at
input 1 with label 2, and add noise of `+0.5` or `−0.5` with equal
chance. The spread is 0.5. The answers are 3 and 1, both off by 1, so
the mean squared error is 1. The formula says `0 + 0.5² × 2² = 1`. Here the
input, the noise and its spread are distances on the input axis, 2 is a slope
(output per input), and the answers and the label are heights.

## The statement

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

*Read aloud:* when the masks are independent, average to one and have
variance `mask_variance`, the average squared error is the plain squared
error plus `mask_variance` times the sum of the squared shares.

`probability` says how likely each random draw is. `GET_AVERAGE` is the
average over those draws. The first hypothesis only says the averages
exist.

Two more results turn this into weight decay. Over a whole set of
examples, the penalty on weight `j` is its square times the total squared
size of feature `j` over the data (`dropout_adds_a_penalty_over_a_dataset`). If
every feature has the same total squared size `feature_size`, the
penalty is `mask_variance × feature_size` times the squared length of the
weights (`dropout_is_weight_decay_for_equal_features`). That is weight decay
of the chapter [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) with `decay_strength = mask_variance × feature_size`. The
usual mask has variance `(1 − keep_probability) / keep_probability`
(`variance_of_the_keep_mask`).

```lean
/-- **Noise on the input is a charge on slope.** Average the squared error of
the line `slope * input` over input noise of mean zero and spread
`noise_spread`. The result is the plain squared error plus
`noise_spread² * slope²`. -/
theorem input_noise_is_a_charge_on_slope
    {chances noises : Outcomes → ℝ}
    {noise_spread : ℝ}
    (chances_sum_to_one : ∑ j, chances j = 1)
    (noise_has_mean_zero : ∑ j, chances j * noises j = 0)
    (noise_has_variance :
      ∑ j, chances j * noises j ^ 2 = noise_spread ^ 2)
    (slope input label : ℝ) :
    let noisy_error := ∑ j,
      chances j * (label - slope * (input + noises j)) ^ 2
    let plain_error := (label - slope * input) ^ 2
    let noise_charge := noise_spread ^ 2 * slope ^ 2
    noisy_error = plain_error + noise_charge := by
```

*Read aloud:* noise on the input adds `noise_spread²` times `slope²` to
the average squared error.

**Exact enumeration against the formula.** Average squared error against the noise level, for dropout on one example (left) and for noise on the input (right). The points are exact averages over every mask or noise value; the green line is the plain loss plus the penalty, from the formula:

![Average squared error against mask variance (left) and input-noise spread (right): the exact averages (points), the plain loss (grey), and the plain loss plus the penalty from the formula (green); the points lie on the green line](penalty-on-average.png)

The slope of the line `slope × input` is `slope`, so this is a charge on
slope, the quantity of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md).

```lean
/-- **Lasso sets a weak direction to exactly zero.** If the target is no larger
than the penalty, the best weight is zero. -/
theorem lasso_sets_a_weak_direction_to_zero
    {penalty target : ℝ}
    (target_within_penalty : |target| ≤ penalty)
    (weight : ℝ) :
    let zero_cost := GET_LASSO_COST penalty target 0
    let cost      := GET_LASSO_COST penalty target weight
    zero_cost ≤ cost := by
```

*Read aloud:* if the target is no bigger than the penalty, weight zero
costs no more than any other weight.

`GET_LASSO_COST penalty target weight` is half the squared miss of the
target plus `penalty` times the size of the weight. Weight decay, with
`GET_RIDGE_COST`, uses the square of the weight instead. By
`weight_decay_only_shrinks` its best weight is `target / (1 + penalty)`, which is
zero only when the target is. By `lasso_shortens_a_strong_direction_by_the_penalty`, a target above the
penalty is kept, shortened by exactly the penalty.

## Why it is true

**Dropout.** The masks leave the answer right on average, so the mean of
the answer is the sum of the shares. Their variances add, because the
masks are independent, and each share's variance is `mask_variance` times
the share squared. Now use the old fact that the mean of a square is the
square of the mean plus the variance. Applied to the error, that is the
plain loss plus the penalty. These are `mean_of_answer`,
`variance_of_answer` and `variance_of_error` in the proof.

**Noise.** Expand the square. The cross term has a factor that averages
to zero. The last term is the spread squared times the slope squared.

**Lasso.** The pull of the target on the weight is at most
`penalty × |weight|` when the target is within the penalty. The quadratic
then cannot beat zero.

## What it explains

Dropout needs no separate story. For squared error it is weight decay,
with a rate set by the dropout rate and the size of the features, and
the chapter [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) says what weight decay does: patterns weaker than the penalty
are not learned. The note also reads other habits as charges.

- **Adversarial training.** No nudge of size at most `size_limit` on
  each input lowers a linear score by more than `size_limit` times the
  summed sizes of the weights (`worst_nudge_costs_at_most_size_times_summed_weights`), and one nudge
  lowers it by exactly that (`worst_nudge_costs_exactly_that`). With a nudge of
  0.1 and weights 2 and −3, the score drops by `0.1 × 5 = 0.5`.
- **Stochastic depth.** Keep a residual branch with chance `keep_chance`.
  On average the layer is the input plus `keep_chance` times the branch
  (`stochastic_depth_on_average`). With chance 0.8, input 5 and branch 10 that
  is `5 + 8 = 13`.
- **Mixup.** A model that fits every blend of two examples is straight
  between them (`mixup_asks_for_the_least_slope`), so it has the least slope that any
  line through both can have (`fit_through_two_examples_needs_slope`).
- **Distillation.** Against a teacher's soft label, the teacher's own
  score is a best score (`distillation_gives_a_finite_target`). A hard label has none.

## How this meets the squiggly line

Every item above is a limit on slope or on travel. Noise and adversarial
nudges charge slope directly: the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) says a model that is much nearer to a
label than its error is steep, and these charges make slope cost something. Dropout keeps the
weights small, and a model linear in its weights is no steeper than the
size of its weights times the stretch of its lift (the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)). That
last step is **argued** in the note, not proved here.

## Run it yourself

[`dropout_and_noise.ipynb`](dropout_and_noise.ipynb)
checks these on models linear in their weights, listing every dropout mask
so that each average is exact (the table values are exact, not measured). Of its
printed lines, 27 are checks that could fail and passed, and 5 are printed as "by
construction, cannot fail" and are not counted as evidence: the noise being
rescaled to mean zero, the worst nudge, the stochastic depth mean, and the two
lines of figure 1, which re-run the identities of Claims 2 and 4 on 16 points. Two
runs print the same lines. The table's 10 and `10 / 9` come out exact as 10.000000
and 1.111111. Over
100 random cases (five keep probabilities, eight features) the dropout
identity holds to a relative gap of `1.0e-15`, and noise on the input to
`7.0e-16` over 200 cases. Breaking a hypothesis breaks the result: with one
mask shared by all features the formula is off by a relative 830, with masks
that are not one on average by 100, and with noise of mean 0.2 by 6.8. Over a
data set with equal feature sizes the exact dropout loss is plain loss plus
`mask_variance × feature_size` times the squared length of the weights, and
no nudge lowers it at the weight-decay solution (2000 random nudges, a weak
check). A direct check is stronger: the gradient of the exact dropout loss
at the solution, by central differences, has norm 3.6e-11, and the solution
agrees with `numpy.linalg.lstsq` on the augmented system to 2.4e-15 (for the
feature sizes 1 to 6 and the per-feature solution, 6.2e-11 and 1.3e-14). With feature sizes 1 to 6,
one decay strength is no longer the minimiser: its loss is 2.8% above that
of a strength per feature. Lasso gives weight 0 for all 300 weak targets and
shortens a strong target by the penalty; weight decay never gives 0 there.
The adversarial score drops by exactly 0.5 for the worst nudge, which holds by how
that nudge is chosen (by construction, not a check). No random nudge in the box
(100 000 of them, largest drop 0.4984) and none at a random corner of the box
(2000 of them, largest drop 0.5000) lowers it by more; the score is linear in the
nudge, so this could fail only on a bug. The stochastic depth mean of 13 is from the formula, not a measurement.

For the slope step that the chapter calls argued, 15 points and 20 sine and cosine
weights, the fit trained with dropout (sampled masks, keep probability 0.5) has a weight length of
0.435 against 3.082 for the fit that matches every label, and a steepest
slope of 2.884 against 33.689 (a ratio of 0.09). The closed-form dropout fit, which is from the formula, differs from the
trained one by 0.001 (relative) and gives the same numbers.

**Measured.** Two fits to the same 15 points, one trained with sampled dropout masks:

![Two fits to 15 points, with the true sin(x): without dropout (grey) passes through every point and ranges from -6.942 to 5.670, trained with dropout (purple) ranges from -0.698 to 0.602, against -1 to 1 for sin(x)](fit-with-and-without-dropout.png)

The error against the true `sin(x)` is 1.949 without dropout and 0.497
with it. These are evidence from one seed, not proofs. Mixup and
distillation are not tested. Command:
`jupyter nbconvert --to notebook --execute --inplace book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/dropout_and_noise.ipynb`.

## What is not shown

- These are statements for a model linear in its weights, with squared
  error and a fixed kernel. What stands in the way of more: the proof expands
  the square of a sum that is linear in the masks. After a nonlinearity there
  is no such sum, and for a network that trains its features the kernel moves.
- The dropout penalty pulls the weights towards zero. The chapter [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)'s decay
  pulls them towards where they started. The two agree for a start at
  zero. This is a difference between the two penalties, not a missing proof.
- For cross-entropy the dropout identity holds to second order only
  (Wager, Wang and Liang 2013 [@wager2013dropout], read in the paper). An exact
  identity is not to be had this way: the average of the log-loss over the
  masks has no closed form, and the second-order formula is measurably off for
  large shares (the page [Dropout is weight decay](../dropout/README.md)).
  Neither the formula nor a bound on its remainder is in Lean here.
- Dropout inside a deep network is **open**. The average of a nonlinear layer
  over its masks is not the layer at the average mask, so there is no identity
  of this kind to state.
- Lasso is shown for one weight, not many. With many weights whose features
  overlap, the minimiser has no formula to state, and the case of features at
  right angles, which splits into single weights, is not written out.
- That Fourier features have nearly equal total size on scattered points,
  which makes dropout close to plain weight decay there, is **argued**. A cosine
  and a sine of one frequency have squares that add to exactly 1. One feature
  on its own does not have a fixed size: on random points it is near half the
  number of points only with high probability, so a proof needs a
  concentration bound and a probability model of the points, and neither is set
  up here.

## Check yourself

1. Keep probability is `1 / 4`. What is the mask variance? With shares 2
   and 2 and a label of 4, what is the expected squared error?
2. Noise of spread 0.1 is added to the input of a line of slope 5. What
   is the charge?
3. Penalty 1 and target 0.8. What is the best weight for lasso? For weight
   decay?

**Answers.** (1) By `variance_of_the_keep_mask`, `(1 − 1/4) / (1/4) = 3`. The plain
error is 0, so by `dropout_adds_a_penalty` the penalty is
`3 × (2² + 2²) = 24`. (2) `0.1² × 5² = 0.25`, by `input_noise_is_a_charge_on_slope`.
(3) Lasso gives 0, since `0.8 ≤ 1` (`lasso_sets_a_weak_direction_to_zero`). Weight decay
gives `0.8 / (1 + 1) = 0.4`, by `weight_decay_only_shrinks`. In (1) the shares
and the label are heights and the penalty is a squared height. In (2) the spread
is a distance on the input axis, the slope is output per input and the charge is
a squared height. In (3) the numbers have no unit.

## Our contributions

No new results: each identity here is known, and the page adds Lean proofs.

- **New proof in Lean.** Dropout as an added penalty and input noise as a penalty on slope; the
  proofs checked by Lean (`dropout_adds_a_penalty`, `input_noise_is_a_charge_on_slope`) were
  written for this book. **proved**.
- **Known.** Dropout on a linear model with squared error is ridge regression (Srivastava and
  others 2014; Wager, Wang and Liang 2013), and training with input noise is Tikhonov
  regularisation (Bishop 1995).
- **Known.** Lasso's soft threshold, the worst case of adversarial training for a linear score,
  stochastic depth, mixup and distillation.

## Bibliography

- [@srivastava2014dropout]
- [@wager2013dropout]

Previous: [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) · Next: [Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md)
