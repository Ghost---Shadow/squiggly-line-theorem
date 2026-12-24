# Adam, AdamW and clipping

**In the repository:**
[`StepRules.lean`](StepRules.lean),
[`AdamW.lean`](AdamW.lean),
[`AdamMemory.lean`](AdamMemory.lean),
[`AdamWeakDirections.lean`](AdamWeakDirections.lean),
note [`step-rules.md`](../step-rules/README.md).
**You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md), [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) and [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md).
The words *travel*, *strength* and *kernel* have pictures in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Most networks are not trained with plain gradient descent. This page asks what
> changes when only the sign of the gradient is kept or the step is cut.
>
> **Where it fits.** A fundamental about the step rule, on the Learning side. [Rules for the step: Adam,
> clipping, low-rank training and rounding](../step-rules/README.md) has the statements in full.

## The main claim

> With no memory, an Adam step is the sign of the gradient. So a gap
> closes by `learning_rate` per step whatever the strength, and decay
> put inside the rescaling is divided away with everything else.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the example of this chapter, a schematic drawn by a script from the chapter's numbers. Left: the length of one step in a strong direction (strength 100) and a weak one (strength 0.01) for plain descent, 150 and 0.015, and for the sign rule, 0.5 in both. Middle: the gap of 3 closing by 0.5 a step to zero in 6 steps under the sign rule, against 2.91 left after 6 steps under plain descent with strength 0.01. Right: a weight of 4 and a weight of 0.1 after one step with decay put inside Adam (3.9 and 0) and with AdamW (3.8 and 0.095).](diagram-adam-scaling.png)

In Lean, the first sentence of the claim:

```lean
theorem adam_step_is_the_sign_of_the_gradient
    (gradient : ℝ) :
    let step          := TAKE_ADAM_STEP gradient
    let gradient_sign : ℝ := SignType.sign gradient  -- minus one, zero or one
    step = gradient_sign := by
```

The pages after this one are details, and optional:

- [Rules for the step: Adam, clipping, low-rank training and rounding](../step-rules/README.md)

## The idea

Every chapter so far trained with plain gradient descent: the step is in
proportion to the gradient. Most networks are trained with something
else. If you have used Adam, you have seen that it does not much care how
large the loss is. If you have used AdamW, you have seen that its weight
decay is a separate setting that behaves.

This chapter takes the simplest form of Adam, one weight at a time and
with no memory of earlier steps. Adam divides the gradient by its own
size. What is left is its sign.

> With no memory, an Adam step is the sign of the gradient. So a gap
> closes by `learning_rate` per step whatever the strength, and decay
> put inside the rescaling is divided away with everything else.

The same chapter covers **gradient clipping**, which cuts a long gradient
down to a limit, and says what it does to travel.

## An example you can do by hand

A weight is off by a gap of 3, and the learning rate is 0.5. The gap, and every
weight and step below, is a distance in weight units. Under the sign rule the
learning rate is such a distance per step. Under plain descent the product of
learning rate and strength, and so the factor, has no unit. Step numbers are
counts.

- Under plain gradient descent (the chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)) a direction of strength 100
  has factor `1 − 0.5 × 100`, far below minus one, so it blows up. A
  direction of strength 0.01 has factor 0.995, so after 6 steps the gap is
  still about 2.9.
- Under the sign rule the gap goes 3, 2.5, 2, 1.5, 1, 0.5, 0. That is 6
  steps, for any strength.

Now weight decay with `decay = 0.5` and `learning_rate = 0.1`, and no
gradient from the loss.

- Decay inside Adam: a weight of 4 and a weight of 0.1 both lose 0.1 a
  step. The small one is gone in one step. The pull is not in proportion
  to the weight.
- AdamW: every weight is multiplied by `1 − 0.1 × 0.5 = 0.95` a step.
  After 10 steps each is 0.95 to the power 10, about 0.60, of what it was. The
  factor 0.95 and the share 0.60 have no unit.

![Diagram of the example of this chapter, a schematic drawn by a script from the chapter's numbers. Left: the length of one step in a strong direction (strength 100) and a weak one (strength 0.01) for plain descent, 150 and 0.015, and for the sign rule, 0.5 in both. Middle: the gap of 3 closing by 0.5 a step to zero in 6 steps under the sign rule, against 2.91 left after 6 steps under plain descent with strength 0.01. Right: a weight of 4 and a weight of 0.1 after one step with decay put inside Adam (3.9 and 0) and with AdamW (3.8 and 0.095).](diagram-adam-scaling.png)

*Diagram of the example above, drawn from its numbers by `book/fundamentals-the-shortest-trip/the-shortest-trip/diagrams.ipynb`; it is a schematic, not a measurement, and it does not draw the clipping paragraph. On the left, look at the two orange bars: whatever the strength, the sign rule takes the same step. On the right, look at the small weight: inside Adam it is gone, under AdamW it keeps its proportion.*

Clipping: with `limit = 2` and `learning_rate = 0.1`, a gradient of
length 100 is cut to length 2. After 50 steps the weights have moved at
most `50 × 0.1 × 2 = 10`, whatever the gradients were. The limit 2 and the
length 100 are lengths of a gradient (loss per weight unit), 50 is a count of
steps and 10 is a distance in weight units.

## The statement

```lean
/-- **The step is the sign of the gradient.** -/
theorem adam_step_is_the_sign_of_the_gradient
    (gradient : ℝ) :
    let step          := TAKE_ADAM_STEP gradient
    let gradient_sign : ℝ := SignType.sign gradient  -- minus one, zero or one
    step = gradient_sign := by
```

*Read aloud:* an Adam step with no memory equals minus one, zero or one,
the sign of the gradient.

`TAKE_ADAM_STEP gradient` is the gradient divided by its own size,
`gradient / √(gradient²)`. The theorem `adam_step_ignores_the_loss_scale` says that
multiplying the loss by a positive number changes nothing, and
`adam_moves_every_coordinate_the_same_distance` says every coordinate with a gradient moves the same
distance.

```lean
theorem sign_step_closes_a_gap_by_the_learning_rate
    {gap : ℝ}
    {learning_rate : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (learning_rate_le_gap : learning_rate ≤ |gap|) :
    let step : ℝ       := learning_rate * SignType.sign gap
    let remaining_gap  := |gap - step|
    let closed_gap     := |gap| - learning_rate  -- the step is `learning_rate` long, aimed at zero
    remaining_gap = closed_gap := by
```

*Read aloud:* a step of size `learning_rate` against the sign of the
error leaves a gap of `|gap| - learning_rate`, so the strength of the
direction never appears.

```lean
theorem adamw_shrinks_then_steps
    (learning_rate decay gradient weight : ℝ) :
    let adamw_step   := TAKE_ADAMW_STEP learning_rate decay gradient weight
    let shrink_factor := 1 - learning_rate * decay  -- the decay is applied to the weight alone
    let shrunk_then_stepped :=
      shrink_factor * weight - learning_rate * TAKE_ADAM_STEP gradient
    adamw_step = shrunk_then_stepped := by
```

*Read aloud:* AdamW shrinks the weight by `1 - learning_rate × decay`,
then takes Adam's step.

`TAKE_ADAMW_STEP` takes Adam's step on the loss gradient alone and then
applies the decay. `TAKE_ADAM_STEP_WITH_L2` is the other form: the pull
`decay * weight` is added to the gradient first, and Adam rescales the
sum.

The other results of the two files are named here. For the inside form,
`decay_inside_adam_is_rescaled_away` says the weight moves by exactly `learning_rate`
whatever `decay` is, `decay_inside_adam_moves_every_weight_alike` says a large weight and
a small one lose the same amount, and `scaling_the_loss_inside_adam_is_scaling_the_decay` says a larger loss
is the same as a weaker decay. For AdamW, `adamw_with_no_gradient_shrinks_every_weight` and
`adamw_with_no_gradient_after_many_steps` give the factor
`(1 - learning_rate × decay)` per step, to the power `step_count` after
that many steps, and `adamw_decay_does_not_depend_on_loss_scale` says the size of the loss does not
change the decay. For clipping, `clipped_gradient_is_at_most_the_limit` says a clipped gradient is
no longer than the limit, `gradient_within_the_limit_is_left_alone` says a gradient within the
limit is left alone, and `clipping_caps_the_travel` says

```
travel  ≤  step_count × (|learning_rate| × limit)
```

**Run.** Plain descent, the sign rule and clipped descent on one landscape with a strong direction (strength 100)
and a weak one (strength 0.01), 200 steps each, and the length of one step against the length of the gradient.

![Left: paths in the plane of a strong and a weak weight for plain descent, the sign rule and clipped descent; right: step length against gradient length for the three rules, with the clipping cap](three-step-rules.png)

## Why it is true

**Adam.** The size of a real number is the square root of its square.
Dividing a number by its size leaves its sign: plus one if it was
positive, minus one if negative, zero if it was zero. That is
`adam_step_is_the_sign_of_the_gradient`, proved by splitting into the three cases. A positive
scale does not change a sign, which gives `adam_step_ignores_the_loss_scale`. A gap that is
at least one step long loses exactly one step, on either side of zero,
which gives `sign_step_closes_a_gap_by_the_learning_rate`.

**Inside or outside.** Put the decay inside, and Adam sees one number,
the gradient plus `decay × weight`, and returns its sign. Both the size of
the loss and the size of the decay are gone. Put it outside, and the
shrink is a plain multiplication of the weight, so `adamw_shrinks_then_steps` is
just the two terms collected. Repeating it `step_count` times gives the
power.

**Clipping.** The clipped gradient is the gradient times
`min 1 (limit / ‖gradient‖)`. That scale is at most `limit / ‖gradient‖`,
so the length is at most `limit`. Each step is then at most
`|learning_rate| × limit`, and the triangle inequality adds them up.

## What it explains

- **Adam trains fast and ignores the scale of the loss.** The chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) said
  strong directions are learned first and weak ones wait, each on its own
  clock. The sign rule has one clock for all of them: a gap of `gap` takes
  `|gap| / learning_rate` steps. That Adam removes the wait for weak
  directions is **proved** when the weak direction is one of the weights and
  **failed** when it is not ([below](#adam-and-the-weak-directions)).
- **Why AdamW replaced Adam with an L2 penalty.** The reason given by Loshchilov
  and Hutter 2019 [@loshchilov2019decoupled] (read in the paper) is that inside
  Adam a weight with large gradients is regularised less than weight decay would
  regularise it. A second reason is this page's own. The chapter [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) read weight decay as a floor on travel.
  Inside Adam that floor has no fixed height, because the loss can be
  rescaled to move it. Only the outside form keeps it.
- **Why clipping is used where one bad step is costly.** Pascanu, Mikolov and
  Bengio 2013 [@pascanu2013difficulty] (read in the paper) rescale a gradient
  longer than a threshold, against exploding gradients. It is a cap on travel: a fit at
  distance `gap` cannot be reached in fewer than
  `gap / (learning_rate × limit)` steps.

The file also holds two smaller results on the same theme. Confining the
weights to a subspace never shortens the trip, `confining_the_weights_never_shortens_the_trip`.
Rounding the weights by `weight_change` moves each output by at most
`‖weight_change‖` times the size of the features,
`rounding_moves_each_output_a_little`, and the slope by at most that times the
stretch of the lift, `rounding_changes_the_slope_a_little`.

## Adam and the weak directions

The sign rule looks at each weight on its own. So the answer depends on whether the weak
direction is one of the weights.

**When it is (proved).** For one weight on the loss `strength × gap²`, the sign rule has moved
`step_count × rate` until it arrives, whatever the strength. Gradient descent has moved at most
`step_count × 2 × rate × strength × gap`. So when `2 × strength × gap < 1` the sign rule is ahead at
every step count. With label noise `noise` on a feature of size `size` this is
`2 × size × noise < 1`: the weaker the feature, the sooner Adam has fitted more of its noise.

```lean
theorem sign_steps_move_a_weak_weight_further_than_gradient_descent
    {rate strength start_gap : ℝ} (rate_pos : 0 < rate) (strength_pos : 0 < strength)
    (start_gap_pos : 0 < start_gap) (weak : 2 * strength * start_gap < 1)
    (rate_is_small : 2 * rate * strength ≤ 1)
    (step_count : ℕ) (at_least_one_step : 0 < step_count)
    (not_yet_arrived : step_count * rate ≤ start_gap) :
    let moved_by_sign_steps :=
      start_gap - GAP_AFTER_SIGN_STEPS rate strength start_gap step_count
    let moved_by_gradient_descent :=
      start_gap - (1 - 2 * rate * strength) ^ step_count * start_gap
    moved_by_gradient_descent < moved_by_sign_steps := by
```

**When it is not (proved).** Take two weights whose strong direction is their half sum and whose
weak direction is their half difference. While the strong part of the gradient is the larger one,
both gradients have its sign, both weights move by the same amount, and the weak direction does
not move at all. So "Adam removes the wait of the weak directions" is false as a general
statement.

```lean
theorem sign_steps_leave_a_turned_weak_direction_where_it_was
    {rate strong weak start_u start_v : ℝ} (weak_pos : 0 < weak) (step_count : ℕ)
    (strong_part_still_larger :
      ∀ step < step_count, weak * |start_v| < strong * (start_u - step * rate)) :
    let weights := WEIGHTS_AFTER_SIGN_STEPS rate strong weak
      (start_u + start_v, start_u - start_v) step_count
    (weights.1 + weights.2) / 2 = start_u - step_count * rate ∧
      (weights.1 - weights.2) / 2 = start_v := by
```

**Adam with its memory (measured).** With `torch.optim.Adam` (decays 0.9 and 0.999), strong
direction 1, weak direction 0.001 and rate 0.001, the weak direction halved after 584 steps when it
was a weight (the strong one too: 584) and after 10 048 steps when the two weights were turned by
45 degrees, 17 times later. Gradient descent took 3 466 steps either way. No randomness, so one run.
All three predictions held
([`PREDICTIONS-weak-directions.md`](PREDICTIONS-weak-directions.md)).
Only the turned run could have gone either way: Adam divides each weight's step by the size of that weight's own
slopes, so two aligned directions keep the same time (up to its small constant), and gradient descent does not
depend on a turn at all.

![Size of the weak coordinate against the step on a log axis: Adam with the weak direction along a weight falls first at about 600 steps, gradient descent at about 3 500, Adam with turned weights only at about 10 000](adam-weak-directions.png)

***Measured** by [`adam_weak_directions.ipynb`](adam_weak_directions.ipynb). Blue: Adam, weak direction along a weight. Orange: Adam, weights turned by 45 degrees. Grey: gradient descent, the same either way. Dotted: half the start.*

A real network has no reason to keep its weak directions along single weights, so which of the two
cases is closer to it is **open**.

## How this meets the squiggly line

The idea used is **travel** (the chapter [Travel](../../why-networks-obey-it/travel/README.md)) and the **kernel** (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)).
Gradient descent moves through the kernel, so each direction has its own
rate. The sign rule leaves the kernel out. Clipping and rounding are
statements about how far the weights go, and the lift (the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)) turns
that distance into slope. By the slope sandwich (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)), a model
whose lift stretches a great deal is one that runs near its data by being
steep, and it is also the model that is hardest to round (**argued**).

## Run it yourself

[`adam_and_clipping.ipynb`](adam_and_clipping.ipynb)
uses one weight at a time with a quadratic loss, and Adam with no memory.
Nothing in it is a fit to data or a training run, so "run" below means a step
rule iterated on a weight, and "from the formula" means one step evaluated.
From the formula: the Adam step equals the sign of the gradient for 10 000
gradients over 12 orders of magnitude, and scaling the loss changes no step.
Run: a gap of 3 with `learning_rate` 0.5 closes in 6 steps for strengths
0.01, 1 and 100. Plain descent at strength 0.01 leaves a gap of 2.9111 after
6 steps, and at strength 100 the gap reaches 4.15e+10. To get within the
learning rate of zero at strength 0.01, plain descent took 358 steps and the
sign rule 5. Inside Adam, a weight of 4 and a weight of 0.1 each lose 0.1
in one step (from the formula), while plain descent with an L2 penalty loses
0.2 from the large one and 0.005 from the small one, a ratio of 40.0 (control,
from the formula). Exact iteration of the rule (by construction, not evidence): with a zero
gradient AdamW leaves 0.5987 of every weight after 10 steps and 0.3585 after
20, because each step is literally the weight times `1 - learning_rate * decay`.
Run: clipped gradients were never longer than the limit, and travel over 100
steps never exceeded the cap of 20. The largest of 200 random sequences
travelled 3.374, far from the cap, so random sequences do not test the bound;
300 slowly rotating and 300 partly aligned sequences (each with a clipped
length of 2 on every step) reached 0.99958 and 1.00000 of the cap and none
went above it. Aligned gradients reached 20.000000, which is the equality
case. Unclipped sequences travelled up to 1014, a ratio of 50.7 to the cap,
and the control asks only that this be above the cap. Of the checks, 19 could
fail and passed. Eight are printed as by construction and are not counted:
that every Adam coordinate moves by exactly 1 (and that a coordinate moves by
exactly `learning_rate` inside Adam, and that each sign step removes exactly
`learning_rate` from the gap), that scaling the loss is dividing the decay
inside Adam, the AdamW power check above, that AdamW is the shrink then Adam's
step, that a gradient within the limit is left alone (the definition of the
clip), and that a cap of 100 is below 250. These are checks, not proofs. They do
not test Adam with memory, and the comparison of coordinates with directions
is made only on a landscape whose directions are the coordinates.

## Adam with its memory

Real Adam keeps a running average of the gradients and one of their squares, and
divides the first by the square root of the second. With the small constant
`eps` set to zero, the loss can still be rescaled without changing anything:

```lean
theorem adam_with_memory_and_no_eps_does_not_see_a_rescaling_of_the_loss
    (first_memory second_memory rate : ℝ)
    (gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ)
    {scale : ℝ} (scale_pos : 0 < scale)
    (step_count : ℕ) :
    let scaled_gradient := fun step weight i => scale * gradient step weight i
    (RUN_ADAM first_memory second_memory rate 0 0 scaled_gradient start step_count).weight
      = (RUN_ADAM first_memory second_memory rate 0 0 gradient start step_count).weight := by
```

*Read aloud:* multiply every gradient by a positive number, and Adam with its
memory visits the same weights.

**Why it is true.** The first average is multiplied by the number and the second
by its square, so the number cancels in the division.

The same cancellation rescales a decay that sits inside the gradient:

```lean
theorem with_the_decay_inside_the_gradient_scaling_the_loss_is_dividing_the_decay
    (first_memory second_memory rate decay : ℝ)
    (gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ)
    {scale : ℝ} (scale_pos : 0 < scale)
    (step_count : ℕ) :
    let scaled_gradient := fun step weight i => scale * gradient step weight i
    (RUN_ADAM first_memory second_memory rate decay 0 scaled_gradient start step_count).weight
      = (RUN_ADAM first_memory second_memory rate (decay / scale) 0 gradient start
          step_count).weight := by
```

*Read aloud:* with the decay added to the gradient, a loss `scale` times larger
is the same run as a decay `scale` times weaker.

A decoupled decay is left alone:

```lean
theorem decoupled_decay_with_memory_does_not_see_a_rescaling_of_the_loss
    (first_memory second_memory rate decay : ℝ)
    (gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ)
    {scale : ℝ} (scale_pos : 0 < scale)
    (step_count : ℕ) :
    let scaled_gradient := fun step weight i => scale * gradient step weight i
    (RUN_ADAM first_memory second_memory rate 0 decay scaled_gradient start step_count).weight
      = (RUN_ADAM first_memory second_memory rate 0 decay gradient start step_count).weight := by
```

*Read aloud:* with the decay outside the division, rescaling the loss changes no
weight, and the decay keeps its strength.

With the decay inside, two loss scales can even step in opposite directions
(`with_the_decay_inside_two_loss_scales_can_step_in_opposite_directions`, one
weight at 1, gradient -1, decay 2: the first step goes to 0 at scale 1 and to 2
at scale 4).

## Rounding a deep stack

```lean
theorem rounding_every_layer_of_a_deep_stack_moves_the_output_by_at_most_each_error_times_the_later_slopes
    (layers rounded_layers : ∀ layer, Stream layer → Stream (layer + 1))
    (slope : ℕ → ℝ≥0)
    (error : ℕ → ℝ)
    (each_rounded_layer_is_no_steeper :
      ∀ layer, LipschitzWith (slope layer) (rounded_layers layer))
    (input : Stream 0)
    (rounding_changes_each_layer_by_at_most :
      ∀ layer, dist (layers layer (RUN_DEEP layers input layer))
        (rounded_layers layer (RUN_DEEP layers input layer)) ≤ error layer)
    (depth : ℕ) :
    dist (RUN_DEEP layers input depth) (RUN_DEEP rounded_layers input depth)
      ≤ ∑ layer ∈ Finset.range depth,
          error layer * ∏ later ∈ Finset.Ico (layer + 1) depth, (slope later : ℝ) := by
```

*Read aloud:* the output moves by at most the sum, over the layers, of what
rounding that layer changes times the slopes of all the layers after it.

**Why it is true.** One more layer multiplies the distance so far by at most its
slope and adds its own rounding error. For a matrix followed by a fold, that
error is at most the change of the matrix times the size of the layer's input
(`rounding_a_matrix_before_a_fold_changes_the_layer_by_at_most_the_change_times_the_input`).
The limit is a product of slopes, so it can be very loose.

## What is not shown

- **Adam with `eps` above zero.** A rescaling of the loss then changes the step.
  The statements above are for `eps = 0`, in exact arithmetic; where a gradient
  has been zero at every step, the Lean division gives 0.
- **Coordinates against directions.** Adam works on single weights.
  the chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) is about directions of the kernel. The comparison is exact
  only when the two line up.
- **That low-rank training finds the fit**, and how far a subspace is from
  the full model's nearest fit.

## Check yourself

1. A gap is 3 and `learning_rate` is 0.5. Under the sign rule, how many
   steps close it for a direction of strength 100? For strength 0.01?
2. AdamW has `decay = 0.5` and `learning_rate = 0.1` and no gradient from
   the loss. What fraction of a weight is left after 20 steps?
3. Gradients are clipped to `limit = 5` with `learning_rate = 0.2`. A fit
   is at distance 250. Can 100 steps reach it?

**Answers.** (1) Six for both: by `sign_step_closes_a_gap_by_the_learning_rate` each step removes
`learning_rate = 0.5` from the gap, and the strength does not appear.
(2) By `adamw_with_no_gradient_after_many_steps` it is `0.95 ^ 20`, about 0.36.
(3) No. By `clipping_caps_the_travel` the weights move at most
`100 × (0.2 × 5) = 100`, and 250 needs at least `250 / 1 = 250` steps. In (1) to
(3) a gap and a distance are in weight units, steps are counts, and the fraction
in (2) has no unit.

## Our contributions

No new result: this page restates Adam with no memory, AdamW and gradient clipping, with proofs of
their simplest cases. What is added here is a proof written in Lean.

- **New proof in Lean.** A memoryless Adam step is the sign of the gradient, and a step against
  the sign shrinks a gap by the learning rate (sign descent); the proofs checked by Lean
  (`adam_step_is_the_sign_of_the_gradient`, `sign_step_closes_a_gap_by_the_learning_rate`) were
  written for this book. **proved**.
- **New proof in Lean.** A sign step moves a weak direction without a wait when it is one of the weights,
  and does not move it at all while the strong part of the gradient is the larger one when the weights are
  turned; the proofs checked by Lean (`sign_steps_move_a_weak_weight_further_than_gradient_descent`,
  `sign_steps_leave_a_turned_weak_direction_where_it_was`) were written for this book. **proved**.
- **New measurement.** Real Adam reached half of a weak direction 17 times later with the weights turned by
  45 degrees than with the weak direction along a weight (a two-weight loss, one run). **measured**.
- **Known.** Adam read without memory as sign descent, and AdamW's decoupled weight decay against
  an L2 penalty inside Adam (Kingma and Ba 2015 [@kingma2015adam]; Loshchilov and Hutter 2019 [@loshchilov2019decoupled]).
- **New proof in Lean.** Adam with its averages and `eps = 0` visits the same weights when the loss
  is rescaled, decoupled decay included, and rounding moves a deep stack by at most each layer's
  error times the later slopes; the proofs checked by Lean
  (`adam_with_memory_and_no_eps_does_not_see_a_rescaling_of_the_loss`,
  `rounding_every_layer_of_a_deep_stack_moves_the_output_by_at_most_each_error_times_the_later_slopes`)
  were written for this book. **proved**.
- **Known.** Gradient norm clipping, which bounds the length of each step (Pascanu, Mikolov and
  Bengio 2013 [@pascanu2013difficulty]).

## Bibliography

- [@loshchilov2019decoupled]
- [@pascanu2013difficulty]
- [@kingma2015adam]

Previous: [Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md) · Next: [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md)
