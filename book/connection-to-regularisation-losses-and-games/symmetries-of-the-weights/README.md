# Symmetries: changes to the weights that leave the line alone

**Proofs:** [`RmsNorm.lean`](../symmetry/RmsNorm.lean), [`Symmetry.lean`](../symmetry/Symmetry.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`](../symmetry/Symmetry.lean) unless another file is named),
**argued**, **recollected**, or **open**.

## The idea

Travel is measured in weight space. The line lives in function space. The two
do not match one to one: many settings of the weights draw the same line.
A change to the weights that leaves the line alone is called a symmetry.

Along a symmetry the loss has no slope, so training does not move that way.
It moves at right angles. `book/connection-to-regularisation-losses-and-games/flat-minima/README.md` used one
symmetry to show that flatness can be changed without changing the function.
This note takes three symmetries and reads off what each does to training.

## Normalisation: rescaling everything

Batch normalisation and layer normalisation divide a layer's output by its
own size (**recollected**: Ioffe and Szegedy 2015; Ba, Kiros and Hinton 2016 [@ioffe2015batch; @ba2016layer]).
So multiplying all the weights that feed the layer by a positive number
changes nothing downstream. The loss is the same.

For any loss with that property:

- The gradient is at right angles to the weights (**proved**:
  `gradient_is_at_right_angles_to_the_weights`).
- So a gradient step of size `η` adds `η²·‖gradient‖²` to the squared size of
  the weights (**proved**: `step_at_right_angles_lengthens_the_weights`).
- The weights never get shorter (**proved**: `gradient_descent_never_shortens_the_weights`).

Two things follow for the squiggly line.

**The size of the weights stops meaning slope.** Without normalisation, the
slope of a layer is at most the size of its weights
(`book/connection-to-the-shape-of-a-network/network-slope/README.md`). With it, the weights can
be any size and draw the same line. So "small weights, gentle line" no longer
holds for these layers, and weight decay on them does not limit slope
directly.

**What weight decay does there is set the step size.** The weights grow with
every step. The same step then turns them through a smaller angle. Weight
decay pulls them back and keeps the angle from shrinking (**argued**;
**recollected**: van Laarhoven 2017 [@vanlaarhoven2017l2]; Hoffer et al. 2018 [@hoffer2018norm]).

## RMSNorm and pre-norm

Notes from 14 Nov 2026. Proofs in
[`book/connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean`](../symmetry/RmsNorm.lean).

RMSNorm divides a vector by its root mean square: the root of the mean of
the squares of its entries (**proved**: `root_mean_square_written_out`). It does not
subtract the mean, as layer normalisation does.

- **It forgets the scale.** Multiply the vector by any positive number and
  the output is the same (**proved**: `rms_norm_forgets_the_scale`). The output has
  root mean square one (**proved**: `root_mean_square_after_rms_norm_equals_one`).
- **So everything above applies.** Any loss read through an RMSNorm is scale
  invariant (**proved**: `loss_through_rms_norm_is_scale_invariant`), and its
  gradient is at right angles to the weights (**proved**:
  `gradient_through_rms_norm_is_at_right_angles_to_weights`). Subtracting the mean was not
  needed for this.

Where the normalisation sits in a residual block matters.

- **Pre-norm**: the branch reads the normalised stream and its output is
  added to the stream as it was. Scale the stream, and the skip path carries
  the scale through while the branch adds exactly what it added before
  (**proved**: `pre_norm_leaves_the_skip_path_alone`, `pre_norm_branch_ignores_the_stream_size`). The skip path
  is left alone.
- **Post-norm**: the sum is normalised. The output always has root mean
  square one (**proved**: `post_norm_resets_the_size`), so the skip path
  is rescaled at every block and there is no untouched path from input to
  output.

That is the usual reason given for why pre-norm transformers train more
easily at depth (**recollected**: Xiong et al. 2020 [@xiong2020layer]). How fast either one
trains is not shown here.

## Deep linear networks: rescaling one layer against the next

Take the smallest network with depth: two weights multiplied, `a·b`. Doubling
`a` and halving `b` leaves the product alone.

One gradient step changes `a² − b²` by the factor `1 − η²·(a·b − y)²`
(**proved**: `balance_after_step`). For a small step that is almost no change
at all. So:

- layers of equal size stay of equal size (**proved**:
  `balanced_stays_balanced`), and
- each then carries the same share of the slope: `|a| = |b|` (**proved**:
  `balanced_layers_have_the_same_size`).

Training does not let one layer take all the slope while the other sits near
zero, unless it started that way. This is the conservation law behind the
theory of deep linear networks (**recollected**: Saxe, McClelland and Ganguli
2014; Arora, Cohen and Hazan 2018 [@saxe2014exact; @arora2018optimization]). It is also why the product of the layer
sizes in the slope bound is spread evenly over the layers in practice
(**argued**).

## Relabelling the hidden units

Shuffle the units of a hidden layer, taking each unit's incoming and outgoing
weights along with it. The function is the same (**proved**:
`shuffling_hidden_units_gives_the_same_function`).

So every fit comes in as many copies as there are ways to shuffle the units.
Two trained networks may sit far apart in weight space only because their
units are numbered differently. The travel that matters is to the nearest
copy (**argued**). The conjecture that two trained networks have no hill
between them once their units are matched up (**recollected**: Entezari et al.
2022 [@entezari2022role; @ainsworth2023git]) is a statement about that nearest copy. It is open, and listed in
`book/what-is-not-here/wishlist/README.md`.

## How this meets the squiggly line

The theorem ties nearness to slope, and slope is a property of the line.
Travel is a property of the weights. Symmetries are the gap between the two.
Each result above says how training behaves in that gap: it does not move
along it, it drifts outward across it, or it holds a balance fixed.

## What is not shown

- **Normalisation over a batch.** The proofs use only that the loss does not
  change under rescaling. What batch statistics do beyond that is open
  (`book/what-is-not-here/wishlist/README.md`, item 21).
- **The effective step size.** That the angle turned shrinks as the weights
  grow is argued, not proved.
- **More than two layers, and matrices.** The balance law is proved for two
  numbers.
- **No hill after matching units.** Open.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Bibliography

- [@ioffe2015batch]
- [@ba2016layer]
- [@vanlaarhoven2017l2]
- [@hoffer2018norm]
- [@xiong2020layer]
- [@saxe2014exact]
- [@arora2018optimization]
- [@entezari2022role]
- [@ainsworth2023git]

