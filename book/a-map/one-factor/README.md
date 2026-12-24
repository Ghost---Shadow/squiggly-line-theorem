# One factor, again and again

**In the repository:** the proofs and the notes of the parts that this page maps sit in the folders of the parts named in the contents.
**You need:** the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md).
**The proofs, one by one:** the chapters [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md) to [Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md).

> **Why it matters.** Many results of deep learning come down to one number multiplied again and again.
>
> **Where it fits.** A map page: it opens the four short chapters of the map. [Three ways to combine
> slope](../combining-slope/README.md) is next.

This map takes the tools built for curves and for networks and points them at
well-known results of deep learning. It is a map: four short chapters.
The pages linked at the top of each map page go over the same ground one proof at a time. Nothing here is needed for the
theorem. Every statement is for a simplified model, most often one with a
fixed kernel, and each linked note says what it does not show.

## Preliminaries

You need these words first:

- [residual](../../front-and-back-matter/preliminaries/README.md#residual), the error left at the data points;
- [the kernel and its strengths](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength), one [strength](../../front-and-back-matter/preliminaries/README.md#strength) for
  each [pattern](../../front-and-back-matter/preliminaries/README.md#pattern);
- the learning rate, the size of one step of gradient descent, and the rule of
  [The kernel](../../why-networks-obey-it/the-kernel/README.md): one step multiplies the error along a
  pattern by `1 − learning_rate × strength`;
- [travel](../../front-and-back-matter/preliminaries/README.md#travel), how far the weights move.

## The idea

The chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) found that one step of gradient descent multiplies the error
along a direction by `1 − learning_rate × strength`. So `n` steps
multiply it by that factor `n` times.

That shape, one step multiplies by a factor, is the most common
statement in the repository. It is always proved the same way, by
repeating one step. And only three things can happen:

- the factor is **below one** in size: the thing fades;
- it is **exactly one**: the thing is carried unchanged;
- it is **above one**: the thing blows up.

![Diagram of one factor repeated, a schematic drawn by a script from the chapter's numbers: a signal of length 1 passes through layers of gain 0.8, 1.0 and 1.2, and after 50 layers its length is 1.4 times ten to the minus five, 1 and 9100.](../../connection-to-the-shape-of-a-network/the-lift/diagram-factor-chain.png)

*Diagram of the three cases, drawn from the numbers of the experiment below by
`book/connection-to-the-shape-of-a-network/the-lift/diagrams.ipynb`; it is a schematic, not a measurement. Look at the bars in each
row: the same multiplication at every layer makes them shrink, stay level or
grow, and 50 layers turn that into 1.4 × 10⁻⁵, 1 and 9100.*

## What it explains about training

| What practitioners see | The factor says | Proof |
|---|---|---|
| Networks learn the coarse pattern first. | Each direction has its own clock, `1 / (learning_rate × strength)`. Strong directions finish first. | [`SpectralBias`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean) |
| Stopping early keeps out noise. | Noise sits in weak directions, and their clocks have not run yet. | [`SpectralBias`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean) |
| There is a largest learning rate. | The error shrinks when `learning_rate × strength` is below 2, holds at 2 and grows past it. | [`EdgeOfStability`](../../fundamentals-classification/cross-entropy/EdgeOfStability.lean) |
| Weight decay and early stopping do the same job. | Decay leaves the share `decay / (strength + decay)` of the error. Stopping after `t` steps cuts at least as hard as decay `1 / (learning_rate × t)`. | [`WeightDecay`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean) |
| Learning-rate schedules. | With a changing step size, the error left is the product of the factors. | [`Optimisers`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean) |
| Badly scaled problems train slowly. | The best single step size shrinks the slowest direction by `(strongest − weakest) / (strongest + weakest)`. | [`Optimisers`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean) |
| Double the batch, double the learning rate. | Two steps on two batches equal one step on both, up to a term of order `learning_rate²`. | [`BatchSize`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/BatchSize.lean) |
| Adam ignores the scale of the gradient. | With no memory, Adam steps by the sign of the gradient, so a gap closes by `learning_rate` per step whatever the strength. | [`StepRules`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean) |
| Flat minima are good, but sharpness is slippery. | Rescaling the weights by `c` keeps every output, makes the loss flatter by `c²` and the fit farther by `c`. | [`Reparam`](../../connection-to-regularisation-losses-and-games/symmetry/Reparam.lean) |

Two more results make the rest of this map possible.

- **Gradient descent takes the shortest trip.** It moves the weights
  only along the features. So any fit it reaches is the nearest one to
  where it started (`gradient_descent_fit_is_the_nearest_fit` in
  [`LeastAction`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean)).
  The travel of the chapter [Travel](../../why-networks-obey-it/travel/README.md) is the trip training really makes.
- **Classification is the same machine.** The cross-entropy loss pushes
  each score by "prediction minus label", the same form as squared
  error. So a classifier moves through the same kernel
  ([`CrossEntropy`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean)).
  One difference: for a hard yes-or-no label, no finite score is best,
  so the loss asks for more slope for ever. A soft label has a finite
  best score. That is what label smoothing and distillation use.

## The same factor outside training

| Where | The factor | What happens |
|---|---|---|
| A signal passing through layers | the gain of one layer | below one it dies with depth, above one it explodes |
| Sigmoid layers | at most `1/4` | fades |
| Weight decay | `1 − learning_rate × decay` | every weight fades |
| Adding noise step by step, as in diffusion | `1 − noise_share` | the signal fades |
| Layers of attention alone | below one | the tokens merge |
| Two players stepping at once, as in a GAN | `1 + learning_rate²` | blows up |

Training, depth, time and noise are one calculation. Skip connections,
open gates and normalisation (the chapter [Three ways to combine slope](../combining-slope/README.md)) are all ways to hold the
factor at one.

## Run it yourself

[`one_factor.ipynb`](one_factor.ipynb) checks the
rows of the first table and one row of the second on a model that is linear in
its weights (a Fourier series, 21 weights, 60 random inputs, each column scaled
by its frequency so the strengths run from 1.20 down to 0.0034). All numbers
below are **measured**. An experiment is evidence, not a proof.

![Each direction fades on its own clock](own-clocks.png)

- **Own clocks.** The error along every kernel direction after 1, 5, 50 and 400
  steps equals the factor to the power of the step count, to `6e-15`. The steps
  to remove 90 percent run from 3.3 for the strongest direction to 1622 for the
  weakest, and never decrease as strength falls.
- **Early stopping.** With a smooth signal plus noise, the error against the
  clean signal is lowest at step 38 (0.132) and ends at 0.243 after 20 000
  steps. At step 38 the strongest direction is learned to over 99 percent and
  the weakest five to between 5 and 15 percent.
- **The largest rate.** Along the strongest direction, learning rate times
  strength 1.9 leaves 0.0018 of the error after 60 steps, 2.0 leaves exactly 1,
  and 2.1 grows it to 304.5. Each equals the factor to the power 60.

![Below 2 the error shrinks, at 2 it holds, above 2 it grows](edge-of-stability.png)

- **Decay and stopping.** Ridge leaves the share `decay / (strength + decay)`
  to `2e-14`. After 10, 100 and 1000 steps, at decay `1 / (learning_rate ×
  steps)`, the share left stopped is below both `1 / (1 + steps × rate ×
  strength)` and the ridge share in every direction. The closest it comes is
  ratio 1.000 to the ridge share at 10 steps (the bound is nearly tight there)
  and 0.585 at 1000. A decay ten times smaller leaves less than stopping in some
  direction.
- **Schedules.** A random schedule and a decaying one of 50 steps each leave the
  product of their factors, to `6e-15`. Using only the mean rate misses by
  0.0011 and 0.0024.
- **Two batches.** Two steps on two batches of 30 points equal one step on both
  minus the stated term, to rounding. The gap between them has log-log slope
  2.00 against the learning rate over `1e-5` to `1e-2`.
- **The sign rule.** In runs whose strengths differ by a factor of 10 000, the
  largest gap falls by exactly 0.0100 per step at learning rate 0.01. One plain
  gradient step on the strongest direction leaves 0.4999, 0.4940 and 0.0989 of 0.5.
- **Layers.** Fifty orthogonal layers of gain 0.8, 1.0 and 1.2 turn a signal of
  length 1 into `1.4e-5`, 1 and 9100, which is the gain to the power 50 for every
  signal. Random layers that are not orthogonal do not give one factor: the
  spread of the log-length is 0.88.

![A signal dies, holds or explodes](gain-through-layers.png)

Not run: the rows on badly scaled problems, flat minima, Adam beyond the sign
rule, and the other rows of the second table.

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/a-map/one-factor/one_factor.ipynb
```

## What is not shown

All of this is for a fixed kernel. Real networks change their features
as they train, and then the strengths move. The notes say, result by
result, what survives.

## Check yourself

A strength is a squared output change per squared weight change, and a
learning rate is its inverse. Their product, and each factor below, is a
plain number with no unit, and a step is a count.

1. The learning rate is 0.01. One direction has strength 100, another
   has strength 1. What happens to the error along each?
2. The strongest direction has strength 50. Which learning rates make
   training blow up?
3. In the two-player game the squared distance from the resting point is
   multiplied by `1 + learning_rate²` each step. With learning rate 0.1,
   what has happened after 100 steps?

**Answers.** (1) The factor for the first is 0 (no unit): learned in one step. For
the second it is 0.99: halving takes about 69 steps (a count). (2) Above
`2 / 50`, which is 0.04, in units of one over a strength. (3) `1.01 ^ 100` is about 2.7,
a ratio of squared distances. The players are
further from rest than when they started, and it only gets worse.

**Where it comes from** (recollected): signals and gradients that shrink or grow through repeated factors are studied in [@glorot2010understanding; @pascanu2013difficulty].

## Our contributions

Nothing new: this page is a map that gathers known facts about one repeated factor.

- **Known.** Gradient descent on a quadratic loss multiplies the error along each eigendirection by 1 − learning rate × eigenvalue, with what follows for early stopping, weight decay and the largest step.
- **Known.** A repeated gain below or above one gives vanishing or exploding signals.

## Bibliography

- [@glorot2010understanding]
- [@pascanu2013difficulty]

Previous: [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) · Next: [Three ways to combine slope](../combining-slope/README.md)
