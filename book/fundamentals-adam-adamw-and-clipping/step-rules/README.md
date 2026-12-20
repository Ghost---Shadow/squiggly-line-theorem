# Rules for the step: Adam, clipping, low-rank training and rounding

**Proofs:** [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean), [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean), [`AdamW.lean`](../adam-and-clipping/AdamW.lean), [`StepRules.lean`](../adam-and-clipping/StepRules.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean`](../adam-and-clipping/StepRules.lean) unless another file is named),
**argued**, **recollected**, or **open**.

## The idea

Every other note here trains with plain gradient descent, where the step is
in proportion to the gradient. Most networks are trained with something
else. This note takes four common rules and says what each does to travel.

## Adam

Adam divides each coordinate of the gradient by a running estimate of that
coordinate's size (**recollected**: Kingma and Ba 2015). Take the simplest case,
with no memory of earlier steps. The estimate is then the size of the
present gradient, and:

- the step is the sign of the gradient (**proved**: `adam_step_is_the_sign_of_the_gradient`);
- multiplying the loss by a positive number changes nothing (**proved**:
  `adam_step_ignores_the_loss_scale`);
- every coordinate with a gradient moves the same distance (**proved**:
  `adam_moves_every_coordinate_the_same_distance`).

Set this beside `book/fundamentals-strong-directions-first/spectral-bias/README.md`. Under plain
gradient descent the error along a direction of strength `λ` shrinks by the
factor `1 − ηλ` per step. Strong directions are learned first and weak ones
wait. Under the sign rule a gap of `d` closes by `η` per step and takes
`|d| / η` steps, whatever the strength (**proved**: `sign_step_closes_a_gap_by_the_learning_rate`).

So Adam takes away the clock that makes gradient descent learn gentle
functions first. In the terms of the line: the squiggly parts of the fit,
which lie along weak directions, are no longer made to wait. That is a
reason Adam trains faster, and a reason it can fit noise sooner.
(**argued** from the two proved rates)

## AdamW: where the weight decay goes

Notes from 14 Nov 2026. Proofs in
[`book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean`](../adam-and-clipping/AdamW.lean). As above, this is one
coordinate of Adam with no memory.

Weight decay pulls each weight toward zero with a strength `μ`. There are
two places to put that pull.

**Inside the gradient.** Add `μ * weight` to the gradient and let Adam
rescale the sum. Adam divides by the size of what it is given, so the size
of the pull is divided away with everything else.

- The weight moves by exactly `η`, whatever `μ` is (**proved**:
  `decay_inside_adam_is_rescaled_away`).
- With no gradient from the loss, a large weight and a small one both lose
  the same amount `η` (**proved**: `decay_inside_adam_moves_every_weight_alike`). The decay
  is no longer in proportion to the weight.
- Making the loss `c` times larger is the same as making the decay `c` times
  weaker (**proved**: `scaling_the_loss_inside_adam_is_scaling_the_decay`). The decay has no strength of its
  own.

**Outside the rescaling (AdamW).** Take Adam's step on the gradient of the
loss alone, then shrink the weight.

- The step is the weight times `1 - η μ`, minus Adam's step (**proved**:
  `adamw_shrinks_then_steps`).
- With no gradient from the loss every weight shrinks at the same rate, and
  after `n` steps is `(1 - η μ)^n` of what it was (**proved**:
  `adamw_with_no_gradient_shrinks_every_weight`, `adamw_with_no_gradient_after_many_steps`).
- The size of the loss does not change the decay (**proved**:
  `adamw_decay_does_not_depend_on_loss_scale`).

In the terms of `book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md`, weight decay is
a floor on travel: directions weaker than the floor are not learned. Inside
Adam that floor has no fixed height. Only the outside form keeps it. That is
the reason AdamW replaced Adam with a penalty (**recollected**: Loshchilov and
Hutter 2019 [@loshchilov2019decoupled]).

## Gradient clipping

Clipping shortens any gradient longer than a limit `c` to length `c`, and
leaves the rest alone (**recollected**: Pascanu, Mikolov and Bengio 2013;
**proved**: `clipped_gradient_is_at_most_the_limit`, `gradient_within_the_limit_is_left_alone` [@pascanu2013difficulty]).

It is a cap on travel. After `t` steps of size `η` the weights have moved at
most `t·η·c`, whatever the gradients were (**proved**: `clipping_caps_the_travel`).
A fit at distance `d` therefore cannot be reached in fewer than `d / (η·c)`
steps. Clipping is used where one bad step would throw the weights far away,
which is where the slope product of
`book/connection-to-the-shape-of-a-network/network-slope/README.md` is far above one.

## Training inside a subspace

Low-rank adaptation trains a small number of new directions and freezes the
rest (**recollected**: Hu et al. 2021). Earlier work found that many tasks can
be fitted inside a random subspace of far fewer dimensions than the model
has (**recollected**: Li et al. 2018).

Confining the weights to a subspace never shortens the trip. If a fit exists
inside the subspace, it is at least as far from the start as the nearest fit
of the full model (**proved**: `confining_the_weights_never_shortens_the_trip`). This is
`more_weights_never_move_the_fit_away` in [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean) read the other way: adding
directions never lengthens the trip, and removing them never shortens it.

So low-rank training trades travel for parameters. It works well when the
nearest fit of the full model already lies close to the subspace, which is
what "the update has low rank" means (**argued**).

## Rounding the weights

Quantisation stores each weight in a few bits (**recollected**: Courbariaux,
Bengio and David 2015, and much since). That moves the weights by a rounding
error `δ`.

For a model linear in its weights, each output moves by at most the size of
`δ` times the size of the features (**proved**:
`rounding_moves_each_output_a_little`), and the slope changes by at most the size of
`δ` times the stretch of the lift (**proved**:
`rounding_changes_the_slope_a_little`).

So rounding is a small forced trip in weight space, and the damage is that
trip times the stretch. A model whose lift stretches a lot is a model that is
hard to round. By the slope sandwich that is a model whose line runs near
its data by being steep. (**argued**)

## What is not shown

- **Adam with memory.** Real Adam averages over past steps and adds a small
  constant to the divisor. Only the memoryless case is proved.
- **Coordinates against directions.** Adam works on single weights. Spectral
  bias is about directions of the kernel. The comparison is exact only when
  the two line up.
- **That low-rank training finds the fit**, and how far the subspace is from
  the full model's nearest fit.
- **Rounding a deep network.** The bound is for a model linear in its
  weights. Through several layers the error is multiplied by the slope of
  the layers after it (**argued** from [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean)).

## Bibliography

- [@loshchilov2019decoupled]
- [@pascanu2013difficulty]

