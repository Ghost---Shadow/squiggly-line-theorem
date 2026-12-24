# A chain of Markov chains

**Proofs:** [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean), [`MarkovChains.lean`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean).

> **Why it matters.** Gradient descent can be read as a chain whose states are chains, which makes its
> long run behaviour plain.
>
> **Where it fits.** A detail of the chapter on [The
> kernel](../../why-networks-obey-it/the-kernel/README.md), an aside.

Notes from 11 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in [`book/fundamentals-attention/attention-one-step-of-training/MarkovChains.lean`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean) unless
another file is named) or **recollected** (not derived here).

## The main claim

> Training is a chain with no memory whose every link is itself such a chain, through the layers.

This is a reading of the network, and [Where the comparison is loose](#where-the-comparison-is-loose) says
where it fails. The five facts listed under [What was to prove](#what-was-to-prove-all-five-now-proved)
are **proved**. This page has no diagram. In Lean, the step of the outer chain, in which the next error
depends only on the current one:

```lean
theorem gradient_step_changes_residual_by_the_kernel
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let stepped_weights :=
      TAKE_GRADIENT_STEP predict labels learning_rate weights
    let residual_after := GET_RESIDUAL linear_predict labels stepped_weights
    let residual_before := GET_RESIDUAL linear_predict labels weights
    let kernel_applied  := predict (adjoint predict residual_before)  -- `K r`, with `K = A A†`
    residual_after = residual_before - learning_rate • kernel_applied := by
```

The details are in [The inner chain](#the-inner-chain-through-the-layers) and
[The outer chain](#the-outer-chain-through-training).

## What a Markov chain is

A Markov chain is a process with no memory. Where it goes next depends only on
where it is now, not on how it got there.

Training a deep network has this shape twice over. One chain runs through the
layers. Another runs through the training steps. Every step of the second runs
the first.

## The inner chain: through the layers

A bird's position after a layer depends only on its position before that
layer. Nothing earlier is kept. Every stack in this project works this way:

- the wind tunnel: each fan acts on what the last fan left;
- the polarizers: each plate acts on what the last plate passed;
- the folds: each fold acts on the previous output.

### The photon is a Markov chain in the full sense

For one photon there is real chance at every step. The photon is in one of two
states: **alive** or **absorbed**. At a plate turned by `θ` from the last:

- an alive photon stays alive with probability `c = cos² θ`, and is absorbed
  with probability `1 − c`;
- an absorbed photon stays absorbed.

So after `n` plates the probability of still being alive is `cⁿ`
(**proved**: `photon_chain_after_many_plates`). This is the square of the length we proved earlier,
`cos(θ)ⁿ`: brightness is length squared.

"Absorbed" is a state the chain never leaves. That is the photon's version of
a dead neuron.

### What having no memory costs

A chain with no memory can lose information and can never get it back. Three
facts we met separately are all this one fact.

- **Merged stays merged.** If two birds are at the same place after some
  layer, they are at the same place after every later layer (**proved**:
  `merged_stays_merged`).
- **The flock never spreads over more places.** Count the distinct places the
  flock occupies. That count can fall from layer to layer. It can never rise
  (**proved**: `flock_never_spreads_over_more_places`).
- **Dead stays dead.** If every layer leaves the dead state where it is, a
  bird that reaches it stays there (**proved**: `dead_stays_dead`). A blocked photon stays
  blocked, and a bird at the origin stays at the origin under any fan with no
  bias.

This is why depth is not free. Each layer is a chance to fold usefully and
also a chance to lose something for good.

## The outer chain: through training

The weights after a training step depend only on the weights before it. For a
model that is linear in its weights we proved the rule for the error:

```
error ← error − η · K · error
```

(**proved**: `gradient_step_changes_residual_by_the_kernel`.) The next error depends only on the
current error. That is a chain with no memory.

When the features are orthogonal with squared length `c`, the kernel `K` just
multiplies by `c`, and the chain can be solved in closed form:

```
error after t steps = (1 − η·c)ᵗ × error at the start
```

(**proved**: `HAS_TIGHT_FEATURES.residual_after_many_gradient_steps`.) Three things
follow at once.

- With the step size `η = 1/c`, the factor is zero. **One step lands on a
  fit** (**proved**: `HAS_TIGHT_FEATURES.one_gradient_step_fits`). This is why the 513-parameter Fourier model trained in
  3 steps: its features are nearly orthogonal.
- With a smaller step the error shrinks by the same factor every step.
- With a step larger than `2/c` the factor is bigger than 1 in size and the
  error grows. That is training blowing up.

With random mini-batches the outer chain has real chance in it, like the
photon (**recollected**).

## One chain inside the other

Each training step does three things:

1. runs the inner chain forward, layer by layer, to get the outputs;
2. compares them with the labels to get the error;
3. runs the inner chain backward, layer by layer, to turn that error into a
   change of weights. This is backprop.

So the whole of training is a chain whose every link is itself a chain.

## Where the comparison is loose

- Most of these chains have no chance in them. The fans and folds are fixed
  rules, so the next state is certain. The randomness is in the weights, drawn
  once at the start, not in the steps. The photon and mini-batch training are
  the exceptions.
- A network with skip connections that reach back several layers does
  remember. Its inner chain is not memoryless.
- A full network trained in every layer does not obey the simple rule
  `error ← error − η·K·error`, because `K` itself changes as the weights move.

## What was to prove (all five now proved)

1. Merged stays merged, for any stack of layers.
2. The number of occupied places never rises.
3. Dead stays dead; in particular for a polarizer and for a fan.
4. The photon's two-state chain: after `n` plates it is alive with
   probability `cⁿ`, and absorbed is never left.
5. The closed form for the outer chain with orthogonal features, and the
   one-step fit at `η = 1/c`.

## Our contributions

Nothing new: this page reads the layers of a network and the steps of training as Markov chains,
using standard facts.

- **Known.** A two-state Markov chain with one absorbing state, and the fact that a deterministic
  layer cannot separate inputs that an earlier layer has merged. **proved**.
- **Known.** Gradient descent on a linear model with squared loss multiplies the error by (I - ηK) at
  each step; with orthogonal features of one length, one step of size 1/c reaches a fit. **proved**.
