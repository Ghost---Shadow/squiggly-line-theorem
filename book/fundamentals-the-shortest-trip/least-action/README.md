# The trained path as a path of least action

**Proofs:** [`DoubleDescent.lean`](../../connection-to-double-descent/double-descent/DoubleDescent.lean), [`LeastAction.lean`](../the-shortest-trip/LeastAction.lean).

> **Why it matters.** The old principle of least action has an exact counterpart in training, for a
> model that is linear in its weights.
>
> **Where it fits.** The full page behind [The shortest trip](../the-shortest-trip/README.md). [Strong
> directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) asks
> which part of the fit is learned first.

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean`](../the-shortest-trip/LeastAction.lean)), **recollected**, or **open**.

## The idea

We train a network by lowering its loss, a step at a time. So what training
arrives at should be, in some sense, the cheapest route: the path of least
resistance. Physics has a name for this, the principle of least action. A ball
rolls along the path that costs least, and light takes the quickest route.

The idea has two parts that can be made exact, one for each of the two chains
in this project.

## Through training: the nearest fit

Gradient descent does not wander. At each step it moves the parameters only in
directions that change the outputs on the data. It never spends movement on a
direction that leaves every output where it was (**proved**:
`gradient_descent_stays_in_the_directions_of_the_features`).

That has a sharp consequence.

> Whenever gradient descent arrives at a fit, it is the fit nearest to where
> it started. No other fit could have been reached with less movement.

(**proved**: `gradient_descent_fit_is_the_nearest_fit`.) So of all the parameter
settings that fit the data, training
picks the one that needed the least travel. This is the least-action statement
for the outer chain. The "action" is the distance moved in parameter space.

It also says what kind of function comes out. Least travel from a start means
the fitted function stays as close as possible to the starting function, which
is what `fit_near_the_start_is_tame_everywhere` in the double-descent work already used.

## Through the layers: the evenest path

For the inner chain take the polarizers, where everything is exact. To turn
light through a fixed angle you may use any sequence of plates. Which sequence
loses the least?

Compare two plates that turn by `a` and then `b` with two plates that each
turn by the average, `(a + b) / 2`. The total turn is the same. The even pair
never loses more:

```
cos(a) × cos(b)  ≤  cos((a + b) / 2)²
```

(**proved**: `two_turns_keep_at_most_two_equal_turns`.) So any uneven pair of neighbouring
turns can be improved by
evening it out. The best path is the one with no uneven pair left: every step
the same size. In the space where the vibration lives that is the path of
constant turning, the arc of a circle, which is the straightest path there is
on a circle.

So the least-loss route through plates is the evenest one. A related report,
which this does not explain: in trained language models the path through the
activations of the successive words of a sentence turns less after the middle
layers than at the input (Hosseini and Fedorenko [@hosseini2023straighten]).
That is a turn from word to word, not the turn of one layer.

## What this gives the wind tunnel picture

A trained wind tunnel would then be least-action twice over:

- its weights are the nearest ones that fit, and
- the flock moves through it by even steps, with no wasted turning.

Both say the same thing in different spaces: no movement that was not needed.

## What is not shown

- **Deep networks.** The first result is for models that are linear in their
  parameters. For a real network, gradient descent is known to favour some
  solutions over others, but "the nearest fit" is exact only in the linear
  case. **open**
- **Reaching the fit.** Gradient descent usually approaches a fit without
  landing on it exactly. The statement covers the case where it lands. With
  orthogonal features it lands in one step.
- **Turns of more than a quarter turn.** For any number of plates, each
  turning by at most a quarter turn either way, the equal split keeps the
  most (`equal_turns_keep_the_most`: the mean inequality, then Jensen's
  inequality for the cosine). Past a quarter turn a plate flips the sign of
  the light and the equal split need not be best.
- **That a trained network's layers do turn evenly.** Nothing here derives it,
  and no report of it is relied on. **open**

## Our contributions

Nothing new: these notes read the minimum-norm bias of gradient descent and an inequality for cosines as two cases of least action, a comparison that is not itself proved.

- **Known.** The implicit bias of gradient descent on linear least squares towards the solution nearest the start.
- **Known.** Equal turns keep the most, which is Jensen's inequality for the cosine; straighter sentence trajectories in trained language models are reported by Hosseini and Fedorenko (2023).

## Bibliography

- [@hosseini2023straighten]

