# Hard choices and temperature

**In the repository:**
[`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean),
[`Temperature.lean`](../../connection-to-the-shape-of-a-network/network-slope/Temperature.lean),
notes [`../../fundamentals-attention/attention/README.md`](../../fundamentals-attention/attention-one-step-of-training/README.md) and
[`network-slope.md`](../../connection-to-the-shape-of-a-network/network-slope/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [Averages](../../a-map/averages/README.md) and [Attention](../../fundamentals-attention/attention/README.md).

> **Why it matters.** The temperature dial changes a model's answers a great deal. This page says what
> it does to the shares and to the slope.
>
> **Where it fits.** A tool about softmax, after
> [Attention](../../fundamentals-attention/attention/README.md). [Neighbours](../neighbours/README.md)
> follows.

## The main claim

> As the temperature falls, the average score of a sample never falls,
> and the top score takes nearly all the share.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the example, a schematic drawn by a script from the chapter's numbers. Left: the shares of the scores 3, 1 and 0 at temperature 1 (0.844, 0.114, 0.042), at temperature 0.5 (0.980, 0.018, 0.002) and in the limit of a hard choice, with the average scores 2.65, 2.96 and 3 and the misses of the top score under their bounds 0.27 and 0.037. Right: a hard step, its stand-in 2 times input and the straight-through function, which equals 1 at the point 0.3 and has slope 2; the place of the jump is illustrative.](../../fundamentals-convolution/convolution/diagram-cooling-to-a-hard-choice.png)

In Lean, the part of the claim about the top score:

```lean
theorem cold_softmax_picks_the_top_score
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_miss    := 1 - APPLY_SOFTMAX cold_scores top
    let bound       :=
      (Fintype.card Choices - 1) * exp (-gap / temperature)  -- each of the other choices has share at most exp (-gap / temperature)
    top_miss ≤ bound := by
```

The pages after this one are details, and optional:

- [Neighbours](../neighbours/README.md)
- [Nearness in use: neighbours, k-means, contrastive learning](../nearness-in-use/README.md)
- [Counting](../counting/README.md)
- [Counting: why a model can draw six fingers](../counting-six-fingers/README.md)
- [Same kernel, same predictions](../same-kernel/README.md)
- [Same kernel, same predictions (early access)](../same-kernel-early-access/README.md)

## Preliminaries

You need these words first:

- score: a number a model gives each possible answer; higher is better;
- share and softmax: the softmax turns scores into shares that add to one. See the chapter
  [Attention](../../fundamentals-attention/attention/README.md);
- [slope](../../front-and-back-matter/preliminaries/README.md#slope): how much the output changes for each unit the input moves;
- weighted average: see the chapter [Averages](../../a-map/averages/README.md).

## The idea

Anyone who has sampled text from a language model has met the
temperature dial. Turn it down and the model repeats its favourite
answer. Turn it up and the answers vary, and some are worse.

Sampling at a temperature means taking the softmax of the scores
divided by the temperature. The softmax turns scores into shares that
add up to one, as in the chapter [Attention](../../fundamentals-attention/attention/README.md). Dividing by a small temperature makes
the gaps between scores large, so the best score takes almost all the
share. In the limit the softmax is a **hard choice**: it picks the top
score and nothing else.

A hard choice is a step. All its slope sits at the jump, and nowhere
else. That is the squiggly line again, in its sharpest form. This
chapter proves two things about the dial and one thing about getting a
gradient through a hard choice.

> As the temperature falls, the average score of a sample never falls,
> and the top score takes nearly all the share.

## An example you can do by hand

Three answers have scores 3, 1 and 0. A score has no unit of its own, and the temperature is
measured in the same points as the scores. The exponentials are about 20.09,
2.72 and 1, with no unit, and they add up to about 23.81.

At temperature 1 the shares are the exponentials divided by that total:
0.844, 0.114 and 0.042, parts of one. The average score of a sample is
`3 × 0.844 + 1 × 0.114 + 0 × 0.042`, about 2.65 points. The top score misses
`1 − 0.844 = 0.156` of the share.

At temperature 0.5 the scores become 6, 2 and 0. The exponentials are
about 403.4, 7.39 and 1, adding up to about 411.8. The shares are
0.980, 0.018 and 0.002. The average score is about 2.96, which is
higher. The top score misses only 0.020.

The top score leads the others by at least 2 points. That number, 2, is the
`gap` in the statement below. There are three answers, so the statement
promises a miss of at most `2 × exp(−2 / temperature)`. At temperature 1
that is `2 × 0.135 = 0.27`, and the true miss, 0.156, is under it. At
temperature 0.5 it is `2 × 0.018 = 0.037`, and the true miss, 0.020, is
under that.

**The straight-through trick.** A hard step has slope zero away from its
jump, so gradient descent cannot see through it. Take a hard step with
value 1, an output, at the point 0.3 on the input axis, and a gentle stand-in `2 × input` with
slope 2, two units of output per unit of input.
Define `through(input) = hard(0.3) − soft(0.3) + soft(input)`. At the
point 0.3 it is `1 − 0.6 + 0.6 = 1`: the value of the hard step. Its slope
is 2: the slope of the stand-in.

![Diagram of the example, a schematic drawn by a script from the chapter's numbers. Left: the shares of the scores 3, 1 and 0 at temperature 1 (0.844, 0.114, 0.042), at temperature 0.5 (0.980, 0.018, 0.002) and in the limit of a hard choice, with the average scores 2.65, 2.96 and 3 and the misses of the top score under their bounds 0.27 and 0.037. Right: a hard step, its stand-in 2 times input and the straight-through function, which equals 1 at the point 0.3 and has slope 2; the place of the jump is illustrative.](../../fundamentals-convolution/convolution/diagram-cooling-to-a-hard-choice.png)

*Diagram of the examples above, drawn from their numbers by `book/fundamentals-convolution/convolution/diagrams.ipynb`; it is a schematic, not a measurement. On the left, look at the blue bar: as the temperature falls it takes more of the share, the average score rises, and the miss stays under the bound. On the right, the blue line has the height of the grey step at 0.3 and the slope of the orange line; the text does not say where the step jumps, so it is drawn at 0.*

## The statement

```lean
/-- **A cold softmax picks the top score.** If score `top` leads every other
by at least `gap`, then at temperature `temperature` its share is within
`(choice_count - 1) * exp (-gap / temperature)` of one. -/
theorem cold_softmax_picks_the_top_score
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_miss    := 1 - APPLY_SOFTMAX cold_scores top
    let bound       :=
      (Fintype.card Choices - 1) * exp (-gap / temperature)  -- each of the other choices has share at most exp (-gap / temperature)
    top_miss ≤ bound := by
```

*Read aloud:* if the top score leads every other by at least `gap`, then
the share the top score fails to get is at most the number of other
choices times `exp(−gap / temperature)`.

`APPLY_SOFTMAX` is the softmax of the chapter [Attention](../../fundamentals-attention/attention/README.md). `Fintype.card Choices` is
the number of choices. As `temperature` falls, `−gap / temperature`
becomes very negative, and the bound goes to zero.

**Measured** for the scores 3, 1 and 0, the softmax at three temperatures
is on the left, and the share the top score misses, against the
temperature and under the bound `2 × exp(−2 / temperature)`, is on the
right:

![Left, softmax shares of the scores 3, 1, 0 at temperatures 2, 1 and 0.25, the top share growing as it gets colder; right, the measured miss of the top score against temperature, always under the bound](dial-and-bound.png)

```lean
/-- **A colder sampler picks better answers on average.** With
`inverse_temperature` one over the temperature, the average score of a sample
from the softmax never falls as `inverse_temperature` rises. -/
theorem colder_sampler_picks_better_on_average [Nonempty Answers]
    (scores : Answers → ℝ)
    {lower higher : ℝ}
    (lower_le_higher : lower ≤ higher) :
    let lower_average :=
      ∑ i, APPLY_SOFTMAX (fun j => lower * scores j) i * scores i
    let higher_average :=
      ∑ i, APPLY_SOFTMAX (fun j => higher * scores j) i * scores i
    lower_average ≤ higher_average := by
```

*Read aloud:* the average score of a sample, drawn from the softmax of
the scores times `inverse_temperature`, never falls when
`inverse_temperature` is raised.

`inverse_temperature` is one over the temperature, so a high one is a
cold sampler. The sum `∑ i, share i * scores i` is the average score:
each score weighted by its share.

**Measured** for five random lists of six scores, the average score of a
sample against the inverse temperature rises and levels off at the top
score (left). On the right, for one list, the share of the runner-up is a
control: it rises and then falls, so the theorem is about the average and
not about every share:

![Left, average score against inverse temperature for five lists, never falling and levelling at each top score; right, the runner-up share for one list, rising then falling](average-against-inverse-temperature.png)

The other results of the two files are named here. `hard_step_sends_no_gradient_back`
says a hard step has slope zero away from its jump.
`straight_through_forward_is_the_hard_step` says the trick `APPLY_STRAIGHT_THROUGH` has the
value of the hard step. `straight_through_backward_has_the_stand_in_slope` says it has the
slope of the stand-in. `hopfield_recall_equals_ideal_denoiser` says that for patterns and
a state of length one, the update of a modern Hopfield network is the
ideal denoiser of the chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).
`hopfield_recall_equals_ideal_denoiser_for_any_state` says the same with
less assumed: the state may have any length, and the patterns need only
have the same length as each other. `snapping_moves_output_at_most_slope_times_distance` and
`nearest_entry_is_the_gentlest_snap` say that replacing a code by an entry of a
codebook moves a decoder's output by at most its slope times the distance
to the entry, and that the nearest entry gives the smallest bound.

## Why it is true

**The cold softmax.** The shares add up to one, so what the top score
misses is exactly what the other choices hold between them
(`miss_is_others_share`). Take one other choice. Its share is its
exponential divided by the total, and the total is at least the top
score's exponential. So its share is at most the ratio of the two
exponentials, which is `exp` of its score minus the top score, all
divided by the temperature. The top score leads by at least `gap`, so
that is at most `exp(−gap / temperature)` (`other_share_le`). Add up the
bound once for each of the other choices.

**The average score.** The average score is a ratio: the sum of each
score times its exponential, over the sum of the exponentials
(`average_form`). To compare two values of `inverse_temperature`,
multiply both sides out. Then the claim is about a double sum over every
pair of answers. For one pair, the better answer gains more weight from
the larger `inverse_temperature` than the worse one does, and that gain
is the non-negative term `pair_gain`. Adding the terms over all pairs
gives `average_score_rises_as_temperature_falls_cross_multiplied`, and the theorem follows.

**The straight-through trick.** Forward, the two stand-in terms cancel
and leave the hard value. Backward, the first two terms are constants, so
only the slope of `soft` is left.

## What it explains

**Temperature as a dial for the slope.** Dividing the scores by a
temperature changes their slope by that factor, and never changes their
order. The same dial is used to repair an overconfident
classifier after training, under the name temperature scaling: one temperature is fitted on held-out
data, and no predicted class changes (Guo et al. 2017 [@guo2017calibration], read in the paper). The two proofs
here give the sampling side. One dial moves quality up and variety down,
and the dial is the slope of the scores: the colder the sampler, the
steeper, the closer to a hard choice.

**Gumbel-softmax.** The cold softmax is the gentle stand-in used when a
network has to pick. The bound says how close it is to the pick it
stands in for.

**Straight-through gradients.** The trick keeps the value of a step and
borrows the slope of a line. The proofs say exactly that, and no more:
they do not say the borrowed slope points the right way.

**Hopfield recall.** Recalling a stored pattern is denoising. The state
moves toward the stored patterns nearest to it and never leaves the
region they span.

## How this meets the squiggly line

Through **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) and **averages** (the chapter [Averages](../../a-map/averages/README.md)). A hard
choice is all slope at one point. A softmax is the average that lets you
pay for that slope gradually, with the temperature as the price. The
colder the temperature, the more slope is bought, and the more of the
softness is lost.

## Run it yourself

The notebook
[`hard_choices_and_temperature.ipynb`](hard_choices_and_temperature.ipynb)
makes 15 checks with seeded random draws. It is evidence, not a proof. It
checks the hand example: the shares are 0.844, 0.114, 0.042 and 0.980,
0.018, 0.002, and the averages are 2.646 and 2.957, as above. The bound
`(count − 1) × exp(−gap / temperature)` holds in all 24000 cases (2000
lists of 2 to 12 scores, 12 temperatures); the smallest bound minus miss
is −1.1e-16, in a list of 2 choices with the gap over the temperature
at 18.9. For two choices the miss is `exp(−x) / (1 + exp(−x))`, so the
bound is not exact there: it is tight to rounding only because the gap over
the temperature is large. With twice the true gap, as a control, the bound fails in 10986 of
those cases, by up to 0.267. The average score never falls as the sampler
gets colder in 2000 lists over 200 inverse temperatures (the smallest step
is −1.8e-15). As a control, the runner-up share is not monotone in 1667 of
the 2000 lists. For the straight-through trick, the value 1 and the slope 2 at 0.3 hold
by construction, so the notebook prints them as such and does not count
them as evidence. What it does check is that the hard step has slope 0 at
0.3 and a difference quotient of 50000 at its jump. The Hopfield update equals the ideal
denoiser to 1.0e-15 over 500 draws; patterns of unequal length, as a
control, break it by up to 0.950. The recollected vector is 3.6e-15 from the
span of the patterns. For a decoder with slope limit 6.897, no snap
breaks the bound in 6000 pairs (the largest change per distance is 1.790).
This claim has no control: the bound is the definition of a slope limit
applied to two points, and a false slope limit would fail trivially.

One thing the experiment found beyond the first statement: the equality
with the denoiser also holds, to 7.5e-16, for a state of length 1.5. So
the hypothesis that the state has length one was stronger than needed.
This is now **proved**:
`hopfield_recall_equals_ideal_denoiser_for_any_state` drops the hypothesis
on the state, and asks of the patterns only that they all have the same
length. The reason is short. The overlap score and the squared-distance
score of a pattern differ by half the squared length of the state plus half
the squared length of the pattern, over the temperature. If that is the same
number for every pattern, a softmax does not see it. The control in the
notebook, patterns of unequal length, is exactly the case this does not
cover.

Run it with
`jupyter nbconvert --to notebook --execute --inplace book/connection-to-similarity-and-counting/hard-choices-and-temperature/hard_choices_and_temperature.ipynb`.

## What is not shown

- **Any measure of variety that falls at every step.** Only the two ends
  are proved: the average score rises, and a cold softmax puts nearly all
  its share on the top score. A measure such as the entropy is not shown
  to fall at each step.
- **The Gumbel noise.** It makes the pick a random draw from the softmax.
  It is not shown.
- **That the straight-through slope is a good direction.** Only that it is
  the slope of the stand-in.
- **The classic Hopfield network of 1982,** with its energy that only
  falls. Only the modern update, for patterns and a state of length one.
- **The codebook as it is trained.** Only the cost of one snap.

## Check yourself

1. Two answers have scores 2 and 0. At temperature 1, how little of the
   share can the top score have?
2. The same scores, at temperature 0.5. What does the bound say now?
3. In the straight-through trick above, what is the value and the slope
   at the point 0.3?

**Answers.** (1) The gap is 2 and there is one other choice, so the miss
is at most `exp(−2) = 0.135` (`cold_softmax_picks_the_top_score`). The top score
has at least 0.86. (2) The miss is at most `exp(−4)`, about 0.018, so the
top share is at least 0.98. (3) The value is 1, by `straight_through_forward_is_the_hard_step`,
and the slope is 2, by `straight_through_backward_has_the_stand_in_slope`.

## Our contributions

The results are known ones; the Lean proofs of them were written for this book.

- **New proof in Lean.** A cold softmax puts nearly all its share on the top score, and the average score of a sample never falls as the temperature falls; the proofs checked by Lean (`cold_softmax_picks_the_top_score`, `colder_sampler_picks_better_on_average`) were written for this book. **proved**.
- **Known.** The softmax temperature and temperature scaling for calibration (Guo and others, 2017
  [@guo2017calibration], read in the paper).
- **Known.** The straight-through gradient estimator, and the update of a modern Hopfield network as a softmax average of the stored patterns.

## Bibliography

- [@guo2017calibration]

Previous: [Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md) · Next: [Neighbours](../neighbours/README.md)
