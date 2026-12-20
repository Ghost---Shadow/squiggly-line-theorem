# Storage capacity: what a network can memorise

**Proofs:** [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`Capacity.lean`](../kernel-trick/Capacity.lean), [`DepthSeparation.lean`](../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean), [`Mixtures.lean`](../capacity-and-compression/Mixtures.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean`](../kernel-trick/Capacity.lean) unless another file is named),
**recollected**, or **open**.

## The idea

How much can a network store? The question is old. A single neuron with `N`
inputs can store about `2N` random yes-or-no answers
(**recollected**: Cover 1965; Gardner 1988). Big modern networks can memorise
their whole training set, even with random labels (**recollected**: Zhang et al.
2017 [@zhang2017rethinking]). The rough rule is that capacity goes with the number of parameters.

"Store" here means the hard case: labels with no pattern, so there is nothing
to learn and everything must be remembered. Three counts bound it, and each
is short.

## One parameter for each stored number

Take a model that is linear in its weights, with `m` weights. If it can fit
every possible set of labels on its data points, there are at most `m` data
points (**proved**: `fitting_everything_needs_one_parameter_per_number`). With more points than weights,
some set of labels cannot be fitted, whatever the weights
(**proved**: `too_few_weights_cannot_fit_something`).

This is the threshold in the travel table: 20 points, and no fit until there
are 20 parameters. It is also where double descent has its peak. At the
threshold the model has exactly enough room and none to spare.

## One bit for each stored bit

Now let the weights be anything at all, but written down in `b` bits. Then
there are at most `2^b` settings of the weights, so the network computes at
most `2^b` different functions. To memorise every yes-or-no labelling of `n`
inputs it must compute `2^n` different functions on them. So `n ≤ b`
(**proved**: `memorising_needs_one_bit_per_stored_bit`).

No design of network gets around this. A network cannot store more bits than
it is made of.

## One unit for each turn

For a ReLU network with one hidden layer there is a third count. Labels that
alternate along a line, low, high, low, high, need a unit for every
up-and-down (**proved** earlier: `one_unit_per_turn` in
[`DepthSeparation.lean`](../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean)). So `m` units can follow at most about `m` turns.

## Depth buys pattern, not storage

A stack of `L` folds draws `2^L` turns with only `2L` neurons (**proved**
earlier: `tent_layers_zigzag_on_the_grid`). That looks like storing `2^L` answers in
`2L` neurons. It is not. The stack draws one particular pattern, the same
zigzag at every scale. It cannot be set to an arbitrary pattern of that
length, because by the count of bits it does not hold enough bits.

So the two things a network does are separate:

- **Storing** arbitrary answers costs one parameter, or one bit, for each.
  Depth does not help.
- **Expressing** a pattern with structure can be exponentially cheaper with
  depth.

A network generalises when its data has the second kind of regularity and it
is forced to use it. It memorises when it has the room and nothing stops it.

## Gates, codes and a narrow last layer

Notes from 14 Nov 2026. Proofs in
[`book/connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean`](../capacity-and-compression/Mixtures.lean).

- **Mixture of experts.** A gate gives each expert a share, and the output
  is the experts blended with those shares. Between two inputs the output
  changes by at most the most any expert changes, plus the spread of the
  experts times the total change in the shares (**proved**:
  `gate_adds_slope_only_through_the_spread`). So a gate adds slope only through how far apart
  the experts are. Where they agree the gate adds none, however fast it
  switches. Attention with scores that depend on the input is a gate of
  this kind.
- **The penalty of a variational autoencoder.** The encoder gives each
  input a code drawn from a bell curve with a centre and a width. The
  penalty on that code has the closed form
  `(centre² + width² - 1 - log(width²)) / 2` (**recollected**: Kingma and
  Welling 2014; the closed form is taken as the definition here). It is at
  least half the squared distance of the centre from the origin
  (**proved**: `code_penalty_charges_for_travel`), so it is never negative
  (**proved**: `code_penalty_is_at_least_zero`). It is zero only when the centre is
  zero and the width is one (**proved**: `code_penalty_is_zero_exactly_for_the_code_that_ignores_its_input`): the
  code that is the same for every input. In the terms of
  `../code-length/README.md`, the penalty charges the code for its travel from the
  origin, and a code that travels nowhere says nothing.
- **The softmax bottleneck.** The last layer of a language model scores
  each word by the overlap of the context's `d` hidden numbers with the
  word's `d` numbers. The table of scores, one row per context and one
  column per word, has rank at most `d` (**proved**:
  `softmax_bottleneck`). With more contexts than `d` it cannot be every
  table; for one, it cannot score each context's own word one and every
  other word zero (**proved**: `some_score_table_cannot_be_matched`). A lift into `d`
  dimensions fits any labels on `d` points and no more.

Not shown: that the penalty is the coding distance between two bell curves,
and the bottleneck for the log of the probabilities, where the rank can be
one higher.

## How this meets the squiggly line

A squiggly curve passes near every point, and it is tempting to read that as
"it can fit anything". The counts say otherwise. Passing near points is about
where the curve goes. Fitting chosen labels at chosen inputs is about how many
free numbers the curve has. The tent curve passes within `1 / 2^L` of every
point and has only `2L` neurons to set.

## What is not shown

- **Networks that are not linear in their weights, with exact real weights.**
  The first count is for models linear in their weights and the second needs
  weights of finite precision. For ReLU networks with real weights the known
  bounds are of the order of weights times layers (**recollected**: Bartlett et
  al. 2019 [@bartlett2019nearly]). **open** here.
- **Random labels are the worst case.** Capacity for labels with structure is
  a different and harder question. **open**
- **Associative memories.** The capacity of a Hopfield network is not
  addressed. What its update does is in `../../fundamentals-attention/attention-one-step-of-training/README.md`.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Bibliography

- [@zhang2017rethinking]
- [@bartlett2019nearly]

