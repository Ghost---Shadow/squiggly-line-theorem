# Bias and variance

**In the repository:**
[`BiasVariance.lean`](../../connection-to-double-descent/noise-on-double-descent/BiasVariance.lean),
note [`bias-variance.md`](../bias-variance/README.md).
**You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md), [New inputs](../../a-map/new-inputs/README.md) and [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md). The chapter [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md) follows on from this one.

> **Why it matters.** Bigger is not the whole story of bias and variance. What matters is the dial that
> sets how strongly weak patterns are pulled down.
>
> **Where it fits.** A fundamental read in the kernel picture. [Bias and variance, and what the dial
> is](../bias-variance/README.md) has the statements in full.

## The main claim

> The expected squared error at a new input is exactly the bias squared
> plus the variance. Raising the floor raises the bias and lowers the
> variance.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: at floor 1 the signal term is 1.5, bias minus 0.5, and the two noise draws give answers 2 and 1 with squared errors 0 and 1, mean 0.5; and stacked bars of bias squared and variance at floors 0, 1 and 3 add up to 1, 0.5 and 1.0625.](diagram-bias-plus-variance.png)

In Lean, the first sentence of the claim:

```lean
theorem bias_variance
    {noise_part : NoiseTerm Outcomes}
    (noise_part_has_mean : Integrable noise_part noise_distribution)  -- `Integrable`: its average exists
    (noise_part_sq_has_mean :
      Integrable (fun outcome => noise_part outcome ^ 2)
        noise_distribution)
    (noise_part_mean_zero :
      ∫ outcome, noise_part outcome ∂noise_distribution = 0)       -- `∫ ... ∂`: the average over the draws of the noise
    (bias : ℝ) :
    let mean_squared_error :=
      ∫ outcome, (bias + noise_part outcome) ^ 2 ∂noise_distribution
    let variance           :=
      ∫ outcome, noise_part outcome ^ 2 ∂noise_distribution        -- the mean is zero, so the mean square is the variance
    mean_squared_error = bias ^ 2 + variance := by                 -- the cross term `2 * bias * noise_part` averages to zero
```

The pages after this one are details, and optional:

- [Bias and variance, and what the dial is](../bias-variance/README.md)

## Preliminaries

You need these words first:

- [strength](../../front-and-back-matter/preliminaries/README.md#strength) of a direction, the number the kernel stretches it by, from the chapter
  [The kernel](../../why-networks-obey-it/the-kernel/README.md);
- the overlap of two lists of numbers: multiply them entry by entry and add;
- floor: a number added to every strength, which the section "The idea" explains;
- noise: a random part of the training labels, zero on average;
- variance: for a number that is zero on average, the average of its square.

## The idea

An old rule about model size is the **bias and variance trade-off**
(Geman, Bienenstock and Doursat 1992 [@geman1992bias], read in the paper). A model that is too
stiff misses the pattern. That miss is the **bias**. A model that is too
loose follows the noise in its training labels. That is the **variance**.
The best model sits in between.

Double descent (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)) seemed to break the rule, because very loose
models do well. The kernel picture keeps the rule, and shows what it
turns on. It is not the size of the model. It is a **floor** added to the
strength of every direction (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) called the strength of a
direction `strength`). A floor can come from weight decay, from stopping
early, or from spare parameters.

At a new input, a fit with a floor is off from the ideal answer by two
terms. One does not depend on the noise: the bias. One does: it carries
the noise, and its square, averaged over the draws of the noise, is the
variance.

> The expected squared error at a new input is exactly the bias squared
> plus the variance. Raising the floor raises the bias and lowers the
> variance.

## An example you can do by hand

Take a signal that has overlap 6 with the new input, along a direction of
strength 3. The right answer is `6 / 3 = 2`. Take noise along a direction
of strength 1, whose overlap with the new input is `+1` or `−1` with
equal chance, so it is zero on average.

The units: the overlaps (6 and `±1`), the signal term, the noise term,
the right answer, the answers, the errors and the bias are heights on the
output axis. The strengths, the floor and the bias factor are numbers
with no unit. The squared errors and the variance are in squared output
units.

With a floor of 1, the fit divides by the raised strengths. The signal
term is `6 / (3 + 1) = 1.5`. It is 0.5 below the right answer. The bias
factor is `1 / (3 + 1) = 0.25`, and `2 × 0.25 = 0.5`, so the bias is
`−0.5`. The noise term is `±1 / (1 + 1) = ±0.5`.

- Noise `+1`: the answer is `1.5 + 0.5 = 2`. The error is 0.
- Noise `−1`: the answer is `1.5 − 0.5 = 1`. The error is `−1`.

The mean of the squared errors is `(0 + 1) / 2 = 0.5`. The split says
`bias² + variance = 0.5² + 1 / 2² = 0.25 + 0.25 = 0.5`. It agrees.

Now move the floor.

| floor | bias | variance | bias² + variance |
|---|---|---|---|
| 0 | 0 | 1 | 1 |
| 1 | −0.5 | 0.25 | 0.5 |
| 3 | −1 | 0.0625 | 1.0625 |

At floor 3 the signal term is `6 / 6 = 1`, so the bias is `−1`. The noise
term is `±1 / 4`, so the variance is `1 / 4² = 0.0625`. The bias grows
down the table and the variance shrinks. Their sum falls and then rises.
That is the old U-shaped curve, with the floor as its dial.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: at floor 1 the signal term is 1.5, bias minus 0.5, and the two noise draws give answers 2 and 1 with squared errors 0 and 1, mean 0.5; and stacked bars of bias squared and variance at floors 0, 1 and 3 add up to 1, 0.5 and 1.0625.](diagram-bias-plus-variance.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams.ipynb`](diagrams.ipynb); it is a schematic, not a measurement. On the left the two answers sit half a unit either side of the signal term, so the error is bias plus noise. On the right the orange part grows and the blue part shrinks as the floor rises.*

**Measured** over 40 000 redraws of the noise, the points sit on the formula curves. The right panel compares the measured error at floor 1 with bias squared plus variance from the formulas (0.503 against 0.500), and shows the same comparison failing when the noise part has mean 0.5 (0.250 against 0.750):

![Squared bias, variance and measured error against the floor, formula curves with measured points on top, and a control where the noise has mean 1 beside the zero-mean case](bias-plus-variance.png)

## The statement

The bias first. A floor shrinks the signal term by a fixed fraction.

```lean
theorem floor_shrinks_the_signal_term
    (signal_overlap : ℝ)
    {signal_strength : ℝ}
    {floor : ℝ}
    (signal_strength_ne_zero : signal_strength ≠ 0)                -- so that the divisions below make sense
    (raised_strength_ne_zero : signal_strength + floor ≠ 0) :
    let true_signal_term   := signal_overlap / signal_strength     -- the right answer: the overlap over the strength
    let fitted_signal_term :=
      signal_overlap / (signal_strength + floor)                   -- the fit divides by the strength with the floor added
    let bias_factor        := GET_BIAS_FACTOR signal_strength floor
    fitted_signal_term - true_signal_term
      = -(true_signal_term * bias_factor) := by                    -- minus: the floor pulls the answer towards zero
```

*Read aloud:* with a floor, the signal term comes out too small by the
right answer times `floor / (signal_strength + floor)`.

`GET_BIAS_FACTOR signal_strength floor` is that fraction. It is 0 with no
floor and close to 1 with a very high one. In the example it was 0.25.

Now the two parts together.

```lean
theorem bias_variance
    {noise_part : NoiseTerm Outcomes}
    (noise_part_has_mean : Integrable noise_part noise_distribution)  -- `Integrable`: its average exists
    (noise_part_sq_has_mean :
      Integrable (fun outcome => noise_part outcome ^ 2)
        noise_distribution)
    (noise_part_mean_zero :
      ∫ outcome, noise_part outcome ∂noise_distribution = 0)       -- `∫ ... ∂`: the average over the draws of the noise
    (bias : ℝ) :
    let mean_squared_error :=
      ∫ outcome, (bias + noise_part outcome) ^ 2 ∂noise_distribution
    let variance           :=
      ∫ outcome, noise_part outcome ^ 2 ∂noise_distribution        -- the mean is zero, so the mean square is the variance
    mean_squared_error = bias ^ 2 + variance := by                 -- the cross term `2 * bias * noise_part` averages to zero
```

*Read aloud:* if the noise part is zero on average, the average of
`(bias + noise_part) ^ 2` is `bias ^ 2` plus the average of
`noise_part ^ 2`.

A `NoiseTerm` is a number that depends on the random draw of the noise.
The symbol `∫ ... ∂noise_distribution` is the average of what is written
over all those draws. The first two assumptions only say that the
averages exist.

Three more results finish the picture. `expected_squared_error_splits_into_signal_and_noise` applies
`bias_variance` to the fit with a signal and a noise, and gives the
variance as the mean square of the noise overlap divided by
`(noise_strength + floor) ^ 2`. `raising_the_floor_raises_the_bias` says a higher floor
gives a larger bias factor, for a positive `signal_strength`.
`raising_the_floor_lowers_the_variance` says a higher floor gives a smaller
`1 / (noise_strength + floor)`, so the noise is divided by more.

## Why it is true

**The bias.** Subtract the two fractions. The difference of
`signal_overlap / (signal_strength + floor)` and
`signal_overlap / signal_strength` is the right answer times
`floor / (signal_strength + floor)`, with a minus sign. It is algebra
with a common denominator.

**They add.** Multiply out `(bias + noise_part) ^ 2`. It is `bias ^ 2`,
plus `2 × bias × noise_part`, plus `noise_part ^ 2`. Average the three
terms one at a time. The first is a constant. The last is the variance.
The middle one is a constant times the average of the noise part, and
that average is zero. So the cross term vanishes.

**The dial.** In `expected_squared_error_splits_into_signal_and_noise` the error is the bias plus the noise
divided by its raised strength. Dividing a random number by a fixed one divides its mean
square by the square of the fixed one, which gives the variance above. The two monotone
results are comparisons of fractions with the floor in the denominator.

## What it explains

The trade-off is real, and its dial is the floor. A high floor gives a
stiff model: it shrinks the pattern along with the noise. A low floor
gives a loose one: it keeps the pattern and lets the noise through at
full size.

Why does double descent not break the rule? The classical U-shaped curve
is what you see when model size acts only as the floor. But size also
changes the strengths. With barely enough parameters the noise direction
is very weak, `noise_strength` is tiny, the floor is near zero, and the
variance `1 / (noise_strength + floor) ^ 2` is large. That is the peak.
More parameters raise the floor again through spare features, and the
variance comes down. This account is **argued** from the formulas above
and from the travel peak of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md). That a real sweep of model size
moves the strengths and the floor this way is **measured** there for one
model, and is not proved.

So there is one trade-off and two ways of moving along it. The old rule
describes the first. Double descent shows the second.

## How this meets the squiggly line

This uses the **travel** of the chapter [Travel](../../why-networks-obey-it/travel/README.md) and the **kernel** of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md).
Variance is the cost of a long trip: fitting noise along a weak direction
means moving far in parameter space, and the function is disturbed
everywhere. Bias is the cost of refusing the trip. The floor sets how
long a trip the model will take.

## Run it yourself

[`bias_and_variance.ipynb`](bias_and_variance.ipynb)
fits ridge regression, a model linear in its weights, with two directions of
strength 3 (signal) and 1 (noise), a new input `(1, 1)` and true answer 2, as in
the example. The floor is the ridge penalty. All numbers below are **measured**.
An experiment is evidence, not a proof.

- **The bias formula, by construction.** On 1000 random triples the formula
  agrees with its own algebra to `7e-15`. This cannot fail and is not
  evidence. The measured bias below is the test.
- **The sum.** At 25 floors from 0 to 6, with 40 000 noise draws each, the
  measured bias, variance and mean squared error stay within 0.10, 1.57 and 1.58
  standard errors of the formulas. The same noise draws serve all 25 floors, so
  these 25 comparisons are correlated, not independent.
- **The table.** Fitted, the table rows are: floor 0, bias `−0.0005`, variance
  `1.0112`, error `1.0112`. Floor 1: `−0.5003`, `0.2528`, `0.5031`. Floor 3:
  `−1.0001`, `0.0632`, `1.0635`. All are within 4 standard errors of the
  values the formulas give in the table above (from the formula, not measured).
- **The U.** The measured error is 1.011 at floor 0, 0.490 at its minimum, and
  1.799 at floor 6. The measured minimum is at floor 0.75 on the grid, and the
  formulas put it at 0.791. The notebook also checks that the measured squared
  bias does not fall and the measured variance does not rise as the floor
  rises, up to 4 standard errors of slack, and both hold.
- **Control.** With noise of mean 1 along the noise direction, the noise part has
  measured mean 0.5014 (0.5000 from the formulas), and the measured error is
  0.2495 against 0.2500 from `(bias + m)^2 + variance`. The chapter's sum,
  bias squared plus the mean square of the noise part, is 0.7509. That the gap
  `−0.5014` equals `2 × bias × measured mean` is algebra, by construction, and is
  not evidence.

The noise is laid along the single noise direction, as the chapter assumes.
Run it with
`jupyter nbconvert --to notebook --execute --inplace book/fundamentals-bias-and-variance/bias-and-variance/bias_and_variance.ipynb`.

## What is not shown

The proofs are for a **fixed kernel**, with **one signal direction and
one noise direction**.

- **Many directions.** With many, each direction has its own two terms,
  and for noises that are uncorrelated in pairs the expected squared error
  is the square of the summed biases plus the sum of the variances
  (**proved**, `expected_squared_error_splits_over_many_directions_with_uncorrelated_noise`,
  on the page [Bias and variance, and what the dial is](../bias-variance/README.md)).
  Correlated noise is **open**. In the way: the cross terms between
  directions stay, so the variance is no longer a sum over directions, and
  no theorem here handles the covariance matrix.
- **Bias from the wrong model.** Bias here comes only from the floor. A
  model that cannot express the pattern at all has a further bias that
  this account leaves out. In the way: the theorems take the right answer
  to be the signal overlap over its strength, so every pattern in them can
  be expressed.
- **Deep networks.** The kernel is fixed. **open**. In the way: in a deep
  network the strengths and directions change during training, and the
  split above divides by fixed strengths.

## Check yourself

1. The bias is 2 and the noise part is `+1` or `−1` with equal chance.
   What is the expected squared error?
2. A signal has strength 3. The floor goes from 1 to 2. What happens to
   the bias factor? A noise direction has strength 1. What happens to
   `1 / (noise_strength + floor)`?
3. Suppose the noise part were always `+1`. Would
   `bias ^ 2 + variance` still equal the mean squared error when the
   bias is 1?

**Answers.** (1) The two outcomes are `(2 + 1) ^ 2 = 9` and
`(2 − 1) ^ 2 = 1`, which average to 5. The split gives `2 ^ 2 + 1 = 5`,
as `bias_variance` says. (2) The bias factor `floor / (signal_strength +
floor)` goes from `1 / 4 = 0.25` to `2 / 5 = 0.4`, so it rises, as
`raising_the_floor_raises_the_bias` says. The other quantity goes from `1 / 2` to `1 / 3`,
so it falls, as `raising_the_floor_lowers_the_variance` says. (3) No. The mean squared
error is `(1 + 1) ^ 2 = 4`, and `bias ^ 2 + variance = 1 + 1 = 2`. The
theorem needs `noise_part_mean_zero`, and here the mean is 1, so the
cross term does not vanish.

**Where it comes from** (read in the papers): the bias and variance decomposition as used for networks [@geman1992bias], and ridge regression [@hoerl1970ridge].

## Our contributions

Nothing new: this page restates the bias and variance trade-off of ridge regression in the
words of the book.

- **Known.** The bias and variance decomposition (Geman, Bienenstock and Doursat 1992) for
  ridge regression, where the floor is the ridge penalty.

## Bibliography

- [@geman1992bias]
- [@hoerl1970ridge]

Previous: [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) · Next: [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
