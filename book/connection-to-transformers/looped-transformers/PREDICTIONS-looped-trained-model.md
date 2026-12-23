# Predictions: does a trained looped transformer shrink or fold, and do more loops help

Written on 23 Dec 2026, **before** the notebook
[`looped_trained_model.ipynb`](looped_trained_model.ipynb) was run. The page is
[Looped transformers](README.md). Each item can fail, and a failed item is reported with its
number. One seed for every model.

## Setting

One block (pre-norm self-attention with 4 heads and an MLP, both added to the state, width 64)
used again and again. Two ways of looping: **plain** (`state <- block(state)`) and **input fed
in** (`state <- block(state + input embedding)`).

- **Pointer chasing.** 8 nodes, a random successor function; the model gets the pairs
  `(node, successor)` and a start node, and answers the node reached after `k` hops. Trained with
  `k` drawn from 1 to 4 and `k` loops. Tested with `k` loops for `k` from 1 to 10.
- **In-context regression.** 16 examples of a linear function of 4 inputs, noise 0, then a query.
  Trained with exactly 4 loops. Tested with 1 to 32 loops.

## What is measured

- **Stretch of one pass:** the largest singular value of the Jacobian of one pass (power
  iteration) at the state after 4 loops; the median over 32 test inputs.
- **Last step:** the length of `state_(t+1) - state_t`.

## Predictions

- **P1 (the trained layer does not shrink).** In all four models the median largest singular
  value of one pass is above 1.
- **P2 (no walk to a fixed point).** In all four models the median step at loop 8 is more than
  half of the median step at loop 4.
- **P3 (pointer chasing does not extrapolate).** In both pointer models the accuracy at `k = 8`
  with 8 loops is below 0.5 (chance is 0.125). Counted only for a model whose accuracy at `k = 4`
  is at least 0.9; otherwise the item is "not reached" for that model.
- **P4 (more loops do not help a fixed-count model).** In both regression models the test error
  with 8 loops is at least 0.95 times the test error with 4 loops.

## Stop rule

One run. Each model trains for a fixed number of steps or 50 seconds, whichever ends first, so
that the whole run is under five minutes. No setting is changed after a result is seen.
