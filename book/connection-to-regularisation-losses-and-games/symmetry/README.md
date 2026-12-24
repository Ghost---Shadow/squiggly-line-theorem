# Symmetry: flat minima and normalisation

**In the repository:**
[`Reparam.lean`](Reparam.lean),
[`Symmetry.lean`](Symmetry.lean),
[`RmsNorm.lean`](RmsNorm.lean),
[`RestingTurn.lean`](RestingTurn.lean),
notes [`flat-minima.md`](../flat-minima/README.md) and
[Symmetries: changes to the weights that leave the line alone](../symmetries-of-the-weights/README.md).
**You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [One factor, again and again](../../a-map/one-factor/README.md).

> **Why it matters.** A wide valley of the loss is said to generalise better, yet the same network can
> be rewritten with a narrow one.
>
> **Where it fits.** A fundamental about the difference between the weights and the line they draw.
> [Flat minima: flatter is farther](../flat-minima/README.md) has it in full.

## Preliminaries

You need these words first:

- [travel](../../front-and-back-matter/preliminaries/README.md#travel), how far the weights move;
- [the kernel and its strengths](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength), of [The kernel](../../why-networks-obey-it/the-kernel/README.md);
- the gradient, the rate of change of the loss with each weight, and the learning rate, the size of one
  step against it;
- [sharpness](../../connection-to-how-training-works/the-largest-step/README.md), how strongly the loss
  bends: a flat valley has a small one;
- [slope](../../front-and-back-matter/preliminaries/README.md#slope), of the line the network draws.

## The main claim

> Rescaling a model by `scale` keeps every output, makes the loss
> flatter by `scale²` and the nearest fit farther by `|scale|`. For
> a loss that ignores the scale of the weights, the gradient is at
> right angles to the weights, so training only makes them longer.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the examples of this chapter, a schematic drawn by a script from the chapter's numbers. Left: the error squared against the weight for the model 2 times weight, with its fit at 2, and for the rescaled model 0.2 times weight, with a wider valley and its fit at 20, both starting at 16. Middle: the weights (3, 4) on a circle of length 5 and a step at right angles to them. Right: a zoom showing the length squared rising from 25 to 25.25.](diagram-symmetry.png)

In Lean, the first sentence of the claim:

```lean
theorem flatter_is_farther
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (start_weights : Weights) :
    let rescaled_predict : LinearPredictor Weights Outputs :=
      RESCALE scale predict
    let linear_predict : LinearPredictor Weights Outputs := predict
    let error_is_kept :=
      GET_RESIDUAL rescaled_predict labels (scale • start_weights)
        = GET_RESIDUAL linear_predict labels start_weights
    let loss_is_flatter := ∀ move : Weights,
      ‖RESCALE scale predict move‖ ^ 2 = ‖predict move‖ ^ 2 / scale ^ 2
    let fit_is_farther :=
      GET_TRAVEL rescaled_predict labels (scale • start_weights)
        = |scale| * GET_TRAVEL linear_predict labels start_weights
    error_is_kept ∧ loss_is_flatter ∧ fit_is_farther := by
```

The pages after this one are details, and optional:

- [Flat minima: flatter is farther](../flat-minima/README.md)
- [Symmetries: changes to the weights that leave the line alone](../symmetries-of-the-weights/README.md)
- [Two players: the GAN game](../two-players/README.md)
- [The GAN game: the best critic, and why the players spiral](../gan-game/README.md)

## The idea

People who train models like flat minima: a wide valley of the loss is
said to generalise better than a narrow one (Hochreiter and
Schmidhuber 1997 [@hochreiter1997flat]; Keskar et al. 2017 [@keskar2017large]).
There is a known objection. For a network with rectifier units you can
rewrite the same function with rescaled parameters and make a minimum
arbitrarily sharp, without changing one output (Dinh, Pascanu, Bengio and
Bengio 2017 [@dinh2017sharp]).

Behind both is one fact. The line lives in function space and the weights
live in weight space, and many settings of the weights draw the same
line. A change to the weights that leaves the line alone is a
**symmetry**. The loss has no slope along it, so training does not move
that way.

> Rescaling a model by `scale` keeps every output, makes the loss
> flatter by `scale²` and the nearest fit farther by `|scale|`. For
> a loss that ignores the scale of the weights, the gradient is at
> right angles to the weights, so training only makes them longer.

## An example you can do by hand

The numbers have no physical unit. An output, a label and an error are
heights on the output axis; a weight, a travel and a length of weights are
distances in weight space.

**Rescaling.** A model has output `2 × weight`. The label is 4 and the
start is 0. The fit is weight 2, so the travel is 2. Rescale by 10: the
model is now `0.2 × weight`, the fit is weight 20 and the travel is 20,
ten times farther. The kernel, in output² per weight², was `2 × 2 = 4` and is now
`0.2 × 0.2 = 0.04`, a hundred times weaker. Strength times travel
squared is `4 × 2² = 16` before and `0.04 × 20² = 16` after, and the
error squared is `4² = 16`, all in output².

**Right angles.** Weights `(3, 4)` have length 5, a distance in weight
space. The vector `(4, −3)`
has dot product `12 − 12 = 0` with them. Step with `learning_rate = 0.1`
along it: the weights become `(2.6, 4.3)`, with squared length
`6.76 + 18.49 = 25.25`. That is `25 + 0.1² × 25`, the old squared length
plus the squared step.

![Diagram of the examples of this chapter, a schematic drawn by a script from the chapter's numbers. Left: the error squared against the weight for the model 2 times weight, with its fit at 2, and for the rescaled model 0.2 times weight, with a wider valley and its fit at 20, both starting at 16. Middle: the weights (3, 4) on a circle of length 5 and a step at right angles to them. Right: a zoom showing the length squared rising from 25 to 25.25.](diagram-symmetry.png)

*Diagram of the first two examples above, drawn from their numbers by `book/fundamentals-the-shortest-trip/the-shortest-trip/diagrams.ipynb`; it is a schematic, not a measurement, and the step in the middle panel is drawn four times as long. On the left, look at the two valleys: the same outputs, a hundredth of the curvature and ten times the travel. On the right, look at the dashed circle: a step at a right angle always lands outside the circle it left.*

**Balance.** The model is `first_weight × second_weight`, the label is 0,
`first_weight = 3`, `second_weight = 1` and `learning_rate = 0.1`, three
numbers without a unit, like the two weights' squares below. The error is 3,
a height on the output axis. The weights become `3 − 0.1 × 3 × 1 = 2.7` and
`1 − 0.1 × 3 × 3 = 0.1`. The imbalance `first² − second²` goes from
`9 − 1 = 8` to `7.29 − 0.01 = 7.28`, which is 8 times
`1 − 0.1² × 3² = 0.91`.

## The statement

```lean
theorem flatter_is_farther
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (start_weights : Weights) :
    let rescaled_predict : LinearPredictor Weights Outputs :=
      RESCALE scale predict
    let linear_predict : LinearPredictor Weights Outputs := predict
    let error_is_kept :=
      GET_RESIDUAL rescaled_predict labels (scale • start_weights)
        = GET_RESIDUAL linear_predict labels start_weights
    let loss_is_flatter := ∀ move : Weights,
      ‖RESCALE scale predict move‖ ^ 2 = ‖predict move‖ ^ 2 / scale ^ 2
    let fit_is_farther :=
      GET_TRAVEL rescaled_predict labels (scale • start_weights)
        = |scale| * GET_TRAVEL linear_predict labels start_weights
    error_is_kept ∧ loss_is_flatter ∧ fit_is_farther := by
```

*Read aloud:* rescaling by `scale` keeps the error, divides the
curvature of the loss by `scale²`, and multiplies the travel by
`|scale|`.

`RESCALE scale predict` is the model with its parameters in other units:
the new parameters are `scale` times the old ones, and are divided by
`scale` before use. `∧` means "and". The three parts are
`rescaled_model_has_same_error`, `rescaled_model_is_flatter_by_scale_squared` and `rescaled_model_travels_farther_by_scale`. The same
file shows `rescaled_kernel_is_weaker_by_scale_squared` (the kernel is weaker by `scale²`) and
`rescaling_is_a_change_of_step_size`: a step of the rescaled model with step size
`learning_rate` is a step of the old model with step size
`learning_rate / scale²`.

**Measured** on a linear model with 3 outputs and 6 weights, with the sharpness
found by autograd and the travel by running gradient descent to the labels. The
points sit on the proved lines at every scale from 0.1 to 30.

![Two panels against the rescaling. Left: sharpness of the loss, falling as one over scale squared, measured points on the proved line. Right: travel of gradient descent, rising in proportion to the scale, measured points on the proved line, with the unscaled travel as a dotted level.](flatter-is-farther.png)

```lean
theorem step_at_right_angles_lengthens_the_weights
    {weights gradient : Weights}
    (gradient_is_at_right_angles : inner ℝ gradient weights = 0)
    (learning_rate : ℝ) :
    let weights_after_step  := weights - learning_rate • gradient  -- one step of gradient descent
    let step_length_squared := learning_rate ^ 2 * ‖gradient‖ ^ 2
    ‖weights_after_step‖ ^ 2 = ‖weights‖ ^ 2 + step_length_squared := by  -- Pythagoras: the step is at right angles
```

*Read aloud:* a step at right angles to the weights adds exactly the
squared step to their squared length.

`inner ℝ gradient weights` is the dot product, and `‖ ‖` is length. The
theorem `gradient_is_at_right_angles_to_the_weights` says that a **scale invariant**
loss (`IS_SCALE_INVARIANT`: unchanged when all weights are multiplied by
a positive number) has a gradient at right angles to the weights. Then
`gradient_descent_never_shortens_the_weights` says the weights never get shorter.

**Measured** on a one-hidden-layer network with an RMSNorm after the hidden
layer, trained by gradient descent with `learning_rate = 0.1` from long weights.
The dashed curve adds up the measured squared steps, so it is the Pythagoras
check summed and not a separate test. The same network without the norm
loses length.

![Length of the weights against gradient steps. The normalised layer rises very slightly and lies on the curve built from its measured steps; the same network without the norm falls from 20.5 to 15.7.](weights-only-grow.png)

```lean
theorem balance_after_step
    (first_weight second_weight label learning_rate : ℝ) :
    let error := GET_PRODUCT_ERROR first_weight second_weight label
    let first_weight_after :=
      TAKE_STEP_ON_FIRST_WEIGHT first_weight second_weight label learning_rate
    let second_weight_after :=
      TAKE_STEP_ON_SECOND_WEIGHT first_weight second_weight label learning_rate
    let imbalance_before := first_weight ^ 2 - second_weight ^ 2  -- zero when the two layers have the same size
    let imbalance_after  := first_weight_after ^ 2 - second_weight_after ^ 2
    let shrink_factor    := 1 - learning_rate ^ 2 * error ^ 2  -- no first power of `learning_rate`: a small step barely moves it
    imbalance_after = imbalance_before * shrink_factor := by
```

*Read aloud:* one gradient step multiplies the gap between the two
squared weights by `1 - learning_rate² × error²`.

From this, `balanced_stays_balanced` says equal layers stay equal, and
`balanced_layers_have_the_same_size` says each then carries the same share of the
slope. Two more results: `shuffling_hidden_units_gives_the_same_function` says shuffling the
hidden units of a one-layer network gives the same function, and for
RMSNorm, `rms_norm_forgets_the_scale` says it forgets the scale.

## Why it is true

**Rescaling.** The model is divided by `scale` and the weights multiplied
by it, so the outputs cancel. Dividing the outputs by `scale` divides
their squares by `scale²`, which is the curvature. The fits are the
weights that give the labels, and they are all multiplied by `scale`, so
the nearest is `|scale|` times as far. Since `strength × travel²` equals
the error squared (`strength_times_travel_squared_does_not_change`), flat and far are one
number read two ways.

**Right angles.** Stretch the weights a little along themselves. That is
rescaling, so the loss does not change, so its rate of change is zero.
The rate of change is the dot product of the gradient with the weights.
Then `norm_sub_sq_real` expands the square of the step, and the cross
term is that dot product, which is zero. What is left is Pythagoras.

**Balance.** Write out the two steps and subtract the squares. The terms
in the first power of `learning_rate` cancel, and `ring` collects the
rest.

**RMSNorm.** It divides a vector by its root mean square, so doubling the
vector doubles the divisor, and the output is unchanged.
`loss_through_rms_norm_is_scale_invariant` then feeds this into the right
angles result, giving `gradient_through_rms_norm_is_at_right_angles_to_weights`.

## What it explains

- **Flatness depends on units.** A valley made ten times flatter costs a
  fit that is `√10` times as far, when rescaling by `√10`. So flatness on
  its own says nothing about the function. Flat means far, sharp means
  near, until you fix how the parameters are measured.
- **Normalised layers grow.** For weights that feed a normalisation, which
  removes their scale (Ioffe and Szegedy 2015; Ba, Kiros and Hinton 2016
  [@ioffe2015batch; @ba2016layer]; for layer normalisation the scale of the
  whole weight matrix), a step never shortens them (**proved**, for plain
  gradient descent). The size of those weights then stops meaning
  slope. That weight decay on them sets the step size
  (van Laarhoven 2017 [@vanlaarhoven2017l2]; Hoffer et al. 2018 [@hoffer2018norm])
  is **proved** for plain gradient descent at the resting length
  ([below](#the-angle-that-weight-decay-sets)).
- **Pre-norm against post-norm.** `pre_norm_leaves_the_skip_path_alone` and
  `pre_norm_branch_ignores_the_stream_size` say a pre-norm branch adds what it always
  added, and the skip path carries the scale through.
  `post_norm_resets_the_size` says post-norm resets the size at every
  block. Neither theorem says why pre-norm trains more easily. Xiong et al.
  2020 [@xiong2020layer] give a reason these theorems do not cover: at
  initialisation the expected gradients of the parameters near the output
  layer are large in a post-norm Transformer and well behaved in a pre-norm
  one (their mean field analysis).
- **Layers stay in balance.** The law behind deep linear networks, stated
  there for gradient flow, that is for steps of vanishing size (Saxe,
  McClelland and Ganguli 2014; Arora, Cohen and Hazan 2018
  [@saxe2014exact; @arora2018optimization]).

## The angle that weight decay sets

For weights that feed a normalisation the direction is all that matters, so the step that counts
is the angle turned. With plain gradient descent and decay, once the length has stopped changing,
every step turns the weights by `arccos (1 − rate × decay)`, whatever the gradient is (**proved**).
The reason is that the gradient has no part along the weights, so the part of the new weights
along the old ones is `(1 − rate × decay)` times them, and at rest the lengths are equal.

```lean
theorem at_the_resting_length_each_step_turns_the_weights_by_the_same_angle
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (weights gradient : Weights) (rate decay : ℝ)
    (weights_are_not_zero : weights ≠ 0)
    (gradient_is_at_right_angles : ⟪weights, gradient⟫ = 0)
    (length_is_at_rest : ‖(1 - rate * decay) • weights - rate • gradient‖ = ‖weights‖) :
    let next := (1 - rate * decay) • weights - rate • gradient
    angle weights next = Real.arccos (1 - rate * decay) := by
```

That angle is between `√(2 × rate × decay)` and `π / 2` times it (**proved**):

```lean
theorem the_turn_at_rest_is_about_the_root_of_twice_rate_times_decay
    (rate_times_decay : ℝ) (not_negative : 0 ≤ rate_times_decay)
    (at_most_two : rate_times_decay ≤ 2) :
    let turn := Real.arccos (1 - rate_times_decay)
    Real.sqrt (2 * rate_times_decay) ≤ turn ∧
      turn ≤ Real.pi / 2 * Real.sqrt (2 * rate_times_decay) := by
```

So at the resting length the rate times the decay is the effective step size. This says nothing
about Adam or momentum, nor about whether the length comes to rest. With mini-batches the size of
the gradient changes from step to step and the length is at rest only on average (**argued**).

## How this meets the squiggly line

The theorem ties nearness to slope in data space (the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) and [Slope](../../the-squiggly-line-theorem/slope/README.md)).
Rescaling leaves the function alone, and so leaves that slope alone.
This is the reason to measure steepness of the function and not
flatness of the loss. The **travel** (the chapter [Travel](../../why-networks-obey-it/travel/README.md)) and the **kernel**
(the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)) both do change, which is why this chapter is about the gap
between weights and line.

## Run it yourself

[`symmetry.ipynb`](symmetry.ipynb) runs
`jupyter nbconvert --to notebook --execute --inplace book/connection-to-regularisation-losses-and-games/symmetry/symmetry.ipynb`
and makes 23 checks that can fail. It prints 9 more lines marked "by construction,
cannot fail", which are not evidence: the linear rescaling identity and its
half-rescaling control, the two worked-example kernel lines, RMS equal to 1, the
summed Pythagoras curve, the hand numbers 7.28 and 6, and equal weights staying
equal.

On a linear model the **measured** sharpness times `scale²` and the travel over
`|scale|` were each the same at all 8 scales to `6e-16`, and the travel of gradient
descent matched the least-squares travel. The by-hand example (travel 2 then 20,
kernel 4 then 0.04, and 16 both times) is **from the formula**, not measured. As a
control, rescaling only half the weights by 10 broke both laws: sharpness times
`scale²` was 52.4 times the old sharpness, and the travel was 0.62 of `scale` times
the old travel. Through a real forward pass of a ReLU network, rescaling kept the
outputs to `5e-15`, while scaling only the first layer moved them by 144.3.

In the network with an RMSNorm, the cosine between gradient and weights was at most
`7e-17` over 100 settings, against 0.65 without the norm, and the loss changed by a
relative 45.968 under a scale of 7 without the norm. Over 300 steps the squared
length grew by the squared step (largest relative gap `7e-10`), and the length went
from 20.5310 to 20.5391 and never fell; without the norm it fell to 15.676.

The balance formula held to `4e-15` in 1000 random cases. From weights 3 and 1,
200 steps of 0.1 took the imbalance from 8.0000 to 7.6788, within `4e-15` of the
start times the product of the shrink factors. With weight decay 0.1 the formula
missed by 5% on average. RMSNorm ignored a positive scale and flipped under a
negative one. Shuffling hidden units kept the function to `2e-15`, and shuffling
only the first layer changed it by 17.9. These are checks by measurement, not
proofs.

## What is not shown

- **Deep networks.** The rescaling rule covers the whole model. Scaling
  one layer up and the next down is the balance case, proved only for two
  numbers. For matrices the balance law is exact only for gradient flow; a
  step of finite size adds a term in `learning_rate²`, and a matrix form of
  `balance_after_step` has not been written. That flat valleys generalise
  once units are fixed is **open**: it is a statement about unseen data,
  which no theorem here models, and the two small tests on
  [Flat minima](../flat-minima/README.md) point in opposite directions.
- **Normalisation over a batch.** The proofs use only that the loss does
  not change under rescaling. What batch statistics do beyond that is
  **open**: a batch ties the examples together and depends on which ones
  were drawn, and no precise claim about either has been stated to prove.
- **The effective step size.** The angle at the resting length is proved for plain gradient
  descent. That the length comes to rest, and what Adam or momentum do, is not proved: the
  obstacle is that the size of the gradient changes along the path, so the length follows a
  recursion with a moving term.
- **No hill after matching units.** That two trained networks have no hill
  between them once their units are matched is **open**. It is proved for a
  shuffled copy ([Mode connectivity](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md)).
  For two networks trained separately, no property of them is known that
  says their units have matching partners.

## Check yourself

1. A model is rescaled by 2. By what factor does the loss curvature
   change, and by what factor does the travel change?
2. Weights `(6, 8)` take a step of `learning_rate = 0.2` along `(8, −6)`,
   at right angles to them. What is their length afterwards?
3. In the balance example the layers are `3` and `1`, the label is 2 and
   `learning_rate = 0.5`. What is the imbalance after one step?

**Answers.** (1) Both factors have no unit. By `rescaled_model_is_flatter_by_scale_squared` the curvature is divided by
`2² = 4`, and by `rescaled_model_travels_farther_by_scale` the travel is multiplied by 2. (2) The
squared length grows by `0.2² × 10²`, which is 4. It was
`6² + 8² = 100`, so it is 104 (weight²) and the length, a distance in weight space, is about 10.2, by
`step_at_right_angles_lengthens_the_weights`. (3) The error, a height on the output axis, is `3 × 1 − 2 = 1`,
so the imbalance `8` is multiplied by `1 − 0.5² × 1² = 0.75`, giving 6,
by `balance_after_step`.

## Our contributions

The results are known ones; the Lean proofs of them were written for this book.

- **New proof in Lean.** Rescaling a linear model keeps its outputs, makes the loss flatter and the fit farther, and gradient descent keeps the balance of two layers up to a known factor; the proofs checked by Lean (`flatter_is_farther`, `balance_after_step`) were written for this book. **proved**.
- **New proof in Lean.** At the resting length one step of gradient descent with weight decay turns
  scale-free weights by `arccos (1 − rate × decay)` whatever the gradient; the proof checked by Lean
  (`at_the_resting_length_each_step_turns_the_weights_by_the_same_angle`) was written for this book.
  **proved**. That weight decay sets an effective step size behind a normalisation is known.
- **Known.** The reparametrisation objection to flat minima (Dinh, Pascanu, Bengio and Bengio, 2017).
- **Known.** Scale invariance behind a normalisation, the growth of the weights, and the balance law of deep linear networks (van Laarhoven, 2017; Saxe, McClelland and Ganguli, 2014 [@saxe2014exact]; Arora, Cohen and Hazan, 2018).

## Bibliography

- [@hochreiter1997flat]
- [@keskar2017large]
- [@dinh2017sharp]
- [@ioffe2015batch]
- [@ba2016layer]
- [@vanlaarhoven2017l2]
- [@hoffer2018norm]
- [@xiong2020layer]
- [@saxe2014exact]
- [@arora2018optimization]

Previous: [The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md) · Next: [Two players: the GAN game](../two-players/README.md)
