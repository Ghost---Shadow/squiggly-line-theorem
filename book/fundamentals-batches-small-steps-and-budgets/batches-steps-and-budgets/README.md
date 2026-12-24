# Batches, small steps and budgets

**In the repository:**
[`BatchSize.lean`](BatchSize.lean),
[`SmallSteps.lean`](SmallSteps.lean),
[`ComputeBudget.lean`](ComputeBudget.lean),
notes [`batch-size.md`](../batch-size/README.md),
[`small-steps.md`](../small-steps/README.md) and
[`compute-budget.md`](../compute-budget/README.md).
**You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md), [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) and [One factor, again and again](../../a-map/one-factor/README.md).
The words *residual*, *kernel* and *strength* have pictures in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Batch size, step size and compute are chosen before any run. This page shows what
> a simple model says about each choice.
>
> **Where it fits.** The Learning side, about how training is spent. The three pages after it take one
> rule each.

## The main claim

> Two small steps on two batches equal one big step on both, minus a term
> of size `learning_rate²`. Many steps cost less when each step's cost
> grows as the square of its size. Under a fixed budget, the loss is
> smallest when the two terms of the loss are equal.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the three examples of this chapter, a schematic drawn by a script from the chapter's numbers. Left: two small steps on two batches end at weight 0.39 and one big step ends at 0.4, a gap of 0.01. Middle: the cost of covering distance 1 is 1 in one step, 0.1 in ten steps when the cost is the square of the step, and 1 in ten steps when the cost is the step. Right: the two terms of the loss at 10 and 10, 20 and 5, and 40 and 2.5, summing to 1, 0.8 and 1.](diagram-batches-steps-budget.png)

In Lean, the first of the three statements, two small steps against one big step:

```lean
theorem two_small_steps_against_one_big_step
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let one_big_step :=
      weights + learning_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    let correction :=
      learning_rate ^ 2 •
        adjoint second_predict
          (second_predict (adjoint first_predict first_residual))  -- the first step moved the second batch's outputs
    two_steps = one_big_step - correction := by
```

The pages after this one are details, and optional:

- [Batch size and learning rate](../batch-size/README.md)
- [Many small steps](../small-steps/README.md)
- [Chinchilla: how to split a compute budget](../compute-budget/README.md)

## The idea

Three rules of practice are about how to spend training. Make the batch
`factor` times bigger and the learning rate `factor` times bigger (Goyal et al. 2017
[@goyal2017accurate], read in the paper). Cut one big jump into many small ones, as diffusion
and annealing do. Split a fixed compute budget between model size and
data. Each has a short proof for a simple model.

> Two small steps on two batches equal one big step on both, minus a term
> of size `learning_rate²`. Many steps cost less when each step's cost
> grows as the square of its size. Under a fixed budget, the loss is
> smallest when the two terms of the loss are equal.

## An example you can do by hand

**Batches.** One weight, starting at 0, with `learning_rate = 0.1`. Batch
one has feature 1 and label 1. Batch two has feature 1 and label 3.
Two small steps: the first residual is 1, so the weight becomes 0.1. The
second residual is `3 − 0.1 = 2.9`, so the weight becomes
`0.1 + 0.1 × 2.9 = 0.39`. One big step: `0.1 × (1 + 3) = 0.4`. The gap is
0.01, which is `0.1² × 1 × 1 × 1`, the learning rate squared times the
cross term. The feature is 1 and has no unit, so the labels, the weights (which
are also the model's answers), the residuals and the gap are heights on the
output axis; `learning_rate` has no unit.

**Steps.** A step of size `step_size` costs `step_size²`. Cover distance 1. One step costs
1. Ten steps of size 0.1 cost `10 × 0.01 = 0.1`. If the cost were the step size itself,
ten steps would cost `10 × 0.1 = 1`, no better than one. Step sizes and the
distance 1 are lengths on one toy scale, and a cost is an amount of loss, in the
toy units where a step of size 1 costs 1.

**Budget.** Let `param_cost = 8` and `data_cost = 2`, and spend 100 units
of `param_count × data_count`. At 20 parameters and 5 data the terms are
`8 / 20 = 0.4` and `2 / 5 = 0.4`: balanced, loss above the floor 0.8. At
10 and 10 the loss is `0.8 + 0.2 = 1.0`, and at 40 and 2.5 it is
`0.2 + 0.8 = 1.0`. Both are worse. `param_count` and `data_count` are counts,
each cost is an amount of loss times a count, and each term and the total are
amounts of loss.

![Diagram of the three examples of this chapter, a schematic drawn by a script from the chapter's numbers. Left: two small steps on two batches end at weight 0.39 and one big step ends at 0.4, a gap of 0.01. Middle: the cost of covering distance 1 is 1 in one step, 0.1 in ten steps when the cost is the square of the step, and 1 in ten steps when the cost is the step. Right: the two terms of the loss at 10 and 10, 20 and 5, and 40 and 2.5, summing to 1, 0.8 and 1.](diagram-batches-steps-budget.png)

*Diagram of the examples above, drawn from their numbers by `book/fundamentals-the-shortest-trip/the-shortest-trip/diagrams.ipynb`; it is a schematic, not a measurement. In each panel look at the comparison the example makes: the 0.01 gap between the arrows, the short green bar of ten small steps, and the lowest stack, where the two terms are equal.*

## The statement

```lean
theorem two_small_steps_against_one_big_step
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let one_big_step :=
      weights + learning_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    let correction :=
      learning_rate ^ 2 •
        adjoint second_predict
          (second_predict (adjoint first_predict first_residual))  -- the first step moved the second batch's outputs
    two_steps = one_big_step - correction := by
```

*Read aloud:* a step on the first batch then a step on the second is one
step on both, minus `learning_rate²` times what the second batch sees of
the first step.

`first_predict` and `second_predict` are the two batches' features. The
correction passes through the cross kernel of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), how alike the
model finds the inputs of one batch and the other.
`two_small_steps_equal_one_big_step_for_separate_batches` says that when that is zero the two
ways are equal. `linear_scaling_rule` restates it with the push averaged
over the batch: two steps at `learning_rate` on batches of `batch_size`
are one step on `2 × batch_size` at `2 × learning_rate`, minus the same
correction.

```lean
theorem small_steps_keep
    (step_count_pos : 0 < step_count)
    {cost_rate : ℝ}
    {distance : ℝ}
    {keep : RealFunction}
    (step_keeps : ∀ step_size,
      1 - cost_rate * step_size ^ 2 ≤ keep step_size)
    (step_is_small : cost_rate * (distance / step_count) ^ 2 ≤ 1) :
    let step_size  := distance / step_count
    let guaranteed := 1 - cost_rate * distance ^ 2 / step_count
    let kept       := keep step_size ^ step_count
    guaranteed ≤ kept := by
```

*Read aloud:* if a step of size `step_size` keeps at least
`1 − cost_rate × step_size²`, then `step_count` steps together keep at
least `1 − cost_rate × distance² / step_count`.

The counting behind it is `square_law_cost_shrinks_with_step_count`. When a step costs its
size instead, `proportional_cost_does_not_shrink` shows the total does not fall. For
polarizers, `any_turn_in_enough_plates_keeps_almost_everything` says any angle in `plate_count` plates
keeps at least `1 − angle² / (2 × plate_count)`.

```lean
theorem balanced_is_optimal
    {param_cost data_cost : ℝ}
    {param_count data_count : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (param_cost_nonneg : 0 ≤ param_cost)
    (data_cost_nonneg : 0 ≤ data_cost)
    (balanced_param_count_pos : 0 < balanced_param_count)
    (balanced_data_count_pos : 0 < balanced_data_count)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count)
    (same_budget :
      balanced_param_count * balanced_data_count = param_count * data_count) :
    let balanced_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        balanced_param_count balanced_data_count
    let other_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost param_count data_count
    balanced_loss ≤ other_loss := by
```

*Read aloud:* if a split is balanced, no other split with the same
budget has a smaller loss above the floor.

`GET_LOSS_ABOVE_FLOOR` is `param_cost / param_count + data_cost /
data_count`. `IS_BALANCED_SPLIT` says the two terms are equal. The same
file shows the ratio at the best split is `param_cost / data_cost`
whatever the budget (`balanced_split_has_a_fixed_ratio`), and scaling both counts by one
factor keeps it balanced (`balanced_split_scales_together`).

## Why it is true

**Batches.** The first step moves the weights. So when the second batch
takes its step, its error has shifted by what the first step did to its
outputs. That shift is the kernel between the batches applied to the
first error. The proof rewrites the second step with that shifted error
and collects terms.

**Steps.** `step_count` steps each cost about `cost_rate × (distance /
step_count)²`. The total is `cost_rate × distance² / step_count`. Then
`1 − n × cost` is at most `(1 − cost)^n` (Bernoulli), which turns the
total cost into the guarantee.

**Budget.** The square of a sum is at least four times the product
(`sum_with_fixed_product_is_at_least_twice_the_root`). The product of the two terms is
`param_cost × data_cost / budget`, the same for every split. A balanced
split reaches the bound (`balanced_split_loss_squared`), so nothing beats it. At the
best split the loss above the floor, squared, is
`4 × param_cost × data_cost / budget`.

## What it explains

Doubling the batch and the learning rate keeps each example's effect, up
to the correction. The correction is of size `learning_rate²`, so the rule
works while the learning rate is small. It also hits the ceiling of
the chapter [The largest step](../../connection-to-how-training-works/the-largest-step/README.md): a step is stable only below `2 / sharpness`.

Small steps help exactly when the cost of a step falls faster than its
size. The note says diffusion, curricula and annealing might have that
square law. That is **argued**, not proved. The old name for the
polarizers is the quantum Zeno effect (**recollected**: Misra and Sudarshan
1977).

For a budget, the fitted loss of Hoffmann et al. 2022 [@hoffmann2022chinchilla] (read in the paper) has a
model term and a data term. With both powers equal to one, parameters and
data should grow together: for four times the compute, double each. The
loss above the floor falls as one over the square root of the budget. The
fitted powers 0.34 and 0.28 are measurements.

## How this meets the squiggly line

Batches use the kernel and the cross kernel of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md). A squigglier
model ties fewer far inputs together, so its batches interfere less. Small
steps are the polarizers of the chapter [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md): many small turns deliver what a
few big ones lose. In the budget, the model term is the cost of a curve
that cannot bend enough, so a squigglier target has a larger
`param_cost`, and by `balanced_split_has_a_fixed_ratio` wants more parameters per datum.
That last link is the note's reading.

## Run it yourself

[`batches_steps_and_budgets.ipynb`](batches_steps_and_budgets.ipynb)
uses a model linear in its weights for batches, plates run as 2 by 2 matrices
for steps, and a scan of the loss `param_cost / param_count + data_cost /
data_count` for the budget. It has 17 checks that can fail. Lines the notebook
prints as "by construction, cannot fail" or "from the formula" (the summed step
costs against their closed forms, the small-steps hypothesis on the grid used,
the scaling of both counts, the chapter's own answers, the hand numbers of the
budget example and the best loss squared against `4 × param_cost × data_cost /
budget`) are not counted and are not evidence. The step control and the budget
scans evaluate the chapter's formula, so they are scans of the formula, not
runs of a model.

**Batches (measured).** With two random batches of 5 examples on 6 weights, the
gap between one big step and two small steps matched the correction of
`two_small_steps_against_one_big_step` to a relative `9.1e-13` at eight learning rates from
0.001 to 0.1. The fitted slope of gap against learning rate on log axes was
2.000000. The linear scaling rule matched to `2.6e-15` at three learning rates.
When the two batches are built on disjoint weights the gap was `3.1e-16`. The
control is a `tanh` model, which is not linear in its weights: the formula
missed its gap by a relative 2.02 to 2.03, so the hypothesis is needed.

**Steps (measured, plates run).** For light sent through plates turning a
quarter of a turn in `step_count` plates, the share kept was at least
`1 − distance² / (2 × step_count)` at every count from 2 to 4096, with a
smallest slack of `4.53e-08`. At 4096 plates it keeps 0.9997. The control, a
step whose cost is in proportion to its size, is **from the formula**, not a
run: it keeps 0.2912 at 4096 steps.

**Budget (a scan of the formula).** For budgets 100, 400 and 10 000 the best of
20 001 scanned splits was the balanced one (20, 40 and 200 parameters), with
parameters per datum 4.0000 each time, and the best loss fell with a fitted
power of −0.50000 of the budget. The control uses the unequal powers 0.34 and
0.28: the equal-terms split then lost between 9.9 and 13.4 percent more than
the best, so the proof does not carry over.

These are evidence, not proofs. Nothing here tests why a real loss has this
form, or whether diffusion has square-law steps.

![Size of one big step minus two small steps against the learning rate, on log axes: the linear model lies on the line of slope 2, the tanh model lies below it](gap-against-learning-rate.png)

The purple dots are **measured** gaps; they sit on the green line, which is
`learning_rate²` times the cross term evaluated at learning rate 1. The grey
squares (the control) lie below it.

![Share of amplitude lost against the number of steps: the plates run follow the green bound, the formula for a cost in proportion to the step levels off](steps-lost-against-count.png)

The purple dots are **measured** (plates run) and follow the green bound
`cost_rate × distance² / step_count`. The grey squares are **from the formula**
and level off.

![Loss above the floor against the parameter count at a fixed budget, from the formula, with its two terms crossing at 20 parameters](budget-minimum.png)

This curve is **from the formula**; its minimum sits where the two terms cross,
at 20 parameters.

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/batches_steps_and_budgets.ipynb
```

## What is not shown

- Batches: the theorem on this page has two batches, a fixed kernel and no
  chance in choosing them. Any number of batches is **proved** on the page
  [Batch size and learning rate](../batch-size/README.md). A moving kernel is
  in the way for a network: the second step then uses another matrix, and
  nothing here bounds how far it moved.
- The jitter that goes as learning rate over batch size (Smith et al. 2018
  [@smith2018dont], read in the paper) is **open**. Smith and others read
  gradient descent with chance batches as a stochastic differential equation.
  Nothing in the Lean files models batches picked by chance, or the limit of
  many small steps that leads to that equation.
- Steps: that diffusion, curricula or annealing have square-law steps is
  **open**. It is a property of a trained system, not something that follows
  from the definitions: on the page [Many small steps](../small-steps/README.md)
  a stand-in for denoising has it when the score is exact and loses it when the
  model is wrong. The price of running more steps is counted there.
- Budget: why loss has this form is **open**. It is a fit to measurements, and
  only a bound on the model term is derived, for curves of one input (page
  [Chinchilla: how to split a compute budget](../compute-budget/README.md));
  no such derivation of the data term is here. Compute as parameters times
  data is an assumption. For unequal powers, the balance in proportion to
  the powers is **proved** on that page, for the two-term loss
  (`with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`).

## Check yourself

1. In the batch example, make the learning rate 0.2. What is the gap
   between two small steps and one big step?
2. A step of size `step_size` costs `3 × step_size²`. Cover distance 2 in 10 steps. What
   share is guaranteed to be kept?
3. With `param_cost = 8` and `data_cost = 2` and a budget of 400, what
   split is balanced and what is the loss above the floor?

**Answers.** (1) By `two_small_steps_against_one_big_step` the gap is
`0.2² × 1 × 1 × 1 = 0.04`. Check: the weight goes to 0.2, then
`0.2 + 0.2 × 2.8 = 0.76`, against `0.2 × 4 = 0.8`. (2) By
`small_steps_keep` it is at least `1 − 3 × 2² / 10 = −0.2`, which says
nothing yet: the steps are too few. With 100 steps it is `1 − 0.12 =
0.88`. (3) Balanced means `8 / param_count = 2 / data_count` with
`param_count × data_count = 400`. So `param_count` is four times
`data_count`, which gives `data_count = 10` and `param_count = 40`. The loss is `0.2 + 0.2 = 0.4`, and its square
0.16 is `4 × 16 / 400` as `balanced_split_loss_squared` says. The units are
those of the examples: heights in (1), a share with no unit in (2), and counts
and amounts of loss in (3).

## Our contributions

No new results: this page restates known rules for batch size, many small steps and the compute
budget for simple models.

- **New proof in Lean.** The gap between two gradient steps and one, and the balanced split of
  a two-term loss; the proofs checked by Lean (`two_small_steps_against_one_big_step`,
  `balanced_is_optimal`) were written for this book. **proved**.
- **Known.** The linear scaling rule (Goyal and others 2017), the quantum Zeno effect (Misra
  and Sudarshan 1977) and the split of compute between model and data (Hoffmann and others
  2022).

## Bibliography

- [@goyal2017accurate]
- [@hoffmann2022chinchilla]
- [@smith2018dont]

Previous: [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) · Next: [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md)
