# Dropout is weight decay

**Proofs:** [`Dropout.lean`](../dropout-and-noise/Dropout.lean), [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean`](../dropout-and-noise/Dropout.lean) unless another file is named),
**argued**, **recollected**, or **open**.

## The idea

Dropout switches off a random part of the model at every training step. In
the usual form each feature is kept with probability `p` and, if kept, is
scaled up by `1 / p` so that nothing changes on average (**recollected**:
Srivastava et al. 2014).

That sounds unlike any other habit in training. For a model that is linear in
its weights, with squared error, it is weight decay under another name. The
result is known (**recollected**: Srivastava et al. 2014, section 9; Wager, Wang
and Liang 2013 for generalized linear models [@wager2013dropout]). Here it is proved and tied to
the rest.

## One example

Take one example. Feature `j` adds its **share** to the model's answer: the
feature times its weight. Dropout multiplies each share by a random mask.

Suppose the masks are independent, equal to one on average, and have variance
`v`. Then

```
expected squared error under dropout
    =  plain squared error  +  v × (sum of the squared shares)
```

(**proved**: `dropout_adds_a_penalty`.) The first term is what training
without dropout would see. The second is a penalty, and it is paid by every
weight that is doing work.

The reason is the bias and variance split of
`book/fundamentals-bias-and-variance/bias-variance/README.md`. The masks leave the answer
right on average and add noise around it. Squared error charges for noise,
and the noise in a sum of independent shares is the sum of their own noises.

For the usual mask the variance is `(1 − p) / p` (**proved**:
`variance_of_the_keep_mask`). Keeping half the features gives `v = 1`. Keeping nine
in ten gives `v = 1/9`.

## Over the data

Add up over the examples. The penalty on weight `j` is

```
v × (weight j)² × (total squared size of feature j over the data)
```

(**proved**: `dropout_adds_a_penalty_over_a_dataset`.) So dropout is weight decay
with a separate rate for each weight, set by how large its feature is on the
data.

If every feature has the same total squared size `c`, the penalty is `v × c`
times the squared length of the weights (**proved**:
`dropout_is_weight_decay_for_equal_features`). That is plain weight decay. The
Fourier features come close to this: every sine and cosine has about the same
total squared size on scattered points (**argued**).

## How this meets the squiggly line

`book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md` shows what weight decay of
strength `μ` does: along a direction of the labels of strength `λ` it leaves
the share `μ / (λ + μ)` of the error. Directions weaker than `μ` are not
learned. Dropout does the same with `μ = v × c`.

A direction that is not learned is a long trip not taken. So dropout is a
limit on travel, set by the dropout rate.

It is also a limit on slope. A model linear in its weights is no steeper than
the size of its weights times the stretch of its lift
(`book/connection-to-the-shape-of-a-network/kernel-trick/README.md`). Dropout keeps the weights small, so it
keeps the line from getting squigglier than the data pays for. (**argued**)

## What is not shown

- **Decay toward zero.** The dropout penalty pulls the weights toward zero.
  [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean) pulls them toward where they started. The two agree for
  a start at zero.
- **Other losses.** The identity is exact for squared error. For
  cross-entropy it holds to second order only (**recollected**: Wager, Wang and
  Liang 2013 [@wager2013dropout]).
- **Dropout inside a deep network.** Masks on hidden units pass through
  later layers that are not linear. Nothing here covers that. **open**
- **Dropout as an average of many thinned networks.** A different account of
  the same habit (**recollected**: Srivastava et al. 2014). Not treated.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Bibliography

- [@wager2013dropout]

