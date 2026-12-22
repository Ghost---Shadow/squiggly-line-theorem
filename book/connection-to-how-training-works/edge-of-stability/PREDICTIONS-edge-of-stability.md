# Predictions for the edge of stability, written before the run

Written on 22 Dec 2026, before [`edge_of_stability.ipynb`](edge_of_stability.ipynb)
existed. This file is not edited after the run. The results are in the notebook and on
the page [The edge of stability](README.md). The proofs are in
[`ProductModel.lean`](ProductModel.lean).

## The model

The **product model** has two weights. Its output on the input 1 is `outer × inner`. The
loss is half the squared miss, `miss = label − outer × inner`. One step of gradient
descent with the learning rate `lr`:

```python
miss = label - outer * inner
outer, inner = outer + lr * miss * inner, inner + lr * miss * outer
```

`strength = outer² + inner²`, `imbalance = outer² − inner²`, and the **edge** is
`2 / lr`. All runs use 64-bit floats.

## Checks of formulas

Each check has a threshold and a control that must fail it.

- **C1. The miss after a step.** For 10 000 random draws (`outer`, `inner` uniform in
  [−3, 3], `label` uniform in [−3, 3], `lr` uniform in [0.001, 0.5]) the miss after a
  step is `miss × (1 − lr × strength) − lr² × miss² × outer × inner`, to a relative gap
  of 1e-9. Control: the formula without the second term must miss by more than 1e-3 on
  at least one draw.
- **C2. The strength after a step** is
  `strength × (1 + lr² × miss²) + 4 × lr × miss × outer × inner`, same draws, relative
  gap 1e-9. Control: the formula with 2 in place of 4.
- **C3. The imbalance after a step** is `(1 − lr² × miss²) × imbalance`, same draws,
  relative gap 1e-9 (absolute 1e-9 where the imbalance is below 1e-6). Control: the
  factor `1 − lr × miss²`.
- **C4. A swinging miss shrinks the imbalance.** Of the draws with
  `0 < lr² × miss² < 2` and an imbalance above 1e-6 in size, none has a larger
  imbalance in size after the step. Control: among draws with `lr² × miss² > 2.5`
  (draw new ones with `lr` up to 3 if needed) at least one grows.
- **C5. The strength at a fit.** For labels 0.5, 1, 2 and 4, at 200 points on the curve
  `outer × inner = label` (`outer` from 0.2 to 5), `strength² = imbalance² + 4 × label²`
  to 1e-9, the smallest strength on the curve is `2 × |label|` to 1e-3 (a grid), and it
  is at the balanced point. Control: `strength² = imbalance² + 2 × label²`.
- **C6. The strength grows while the output is short of the label.** Of the draws of C1
  with `miss × outer × inner > 0`, none has a smaller strength after the step. Control:
  among the draws with `miss × outer × inner < 0` at least one shrinks.
- **C7. The label zero.** For 10 000 draws with `label = 0`, the strength after a step
  is `strength + lr × miss² × (lr × strength − 4)` to a relative gap of 1e-9, and no
  draw with `lr × strength < 4` and a miss above 1e-6 has a larger strength after the
  step. Control: among draws with `lr × strength > 4.5` at least one grows.
- **C8. Sharpening from a small balanced start.** `outer = inner = 0.1`, `label = 4`,
  `lr = 0.01` (the edge is 200), 5 000 steps. The strength never falls from one step to
  the next (allow 1e-12), the imbalance stays below 1e-12, and the strength ends within
  1e-6 of `2 × label = 8`. Control: the same run from `outer = inner = 3` (the output
  overshoots the label) has a step where the strength falls.
- **C9. The three fates in a model that is linear in its weights.** One direction of
  strength 10, error 1 at the start, 60 steps, at `lr × strength` of 1, 2 and 2.1: the
  size of the error after `t` steps is `|1 − lr × strength|^t` to 1e-9 relative, so it
  falls, keeps its size to 1e-12, and grows. Control: the rate 2.1 judged against "does
  not grow" must fail.

## Hypotheses

One run each, no seed is needed for P1 to P3 (they are deterministic). P4 and P5 use one
seed.

- **P1. The product model comes back from past the edge.** `label = 1`, `lr = 0.2`, so
  the edge is 10 and the flattest fit has the strength 2. Start on the curve of fits
  moved off by 1%: `outer × inner = 0.99`, with a strength of 1.1, 1.2 and 1.5 times
  the edge (`outer > inner > 0`). Run 100 000 steps. **Prediction:** for all three
  starts (a) the size of the miss first grows to at least 10 times its start, (b) the
  size of the imbalance never rises from one step to the next, (c) the run ends at a
  fit (miss below 1e-8 in size), and (d) the strength at the end is between 0.5 and 1.0
  times the edge. **It fails** if any of the four fails for any start.
- **P2. The catapult.** `label = 0`, `lr = 0.2` (edge 10; the strength must be under
  `4 / lr = 20` for the theorem). Start with `outer × inner = 0.01` and a strength of
  1.25, 1.5 and 1.75 times the edge, and a fourth start at 2.25 times the edge (above
  `4 / lr`). 100 000 steps. **Prediction:** the first three (a) have a loss that rises
  to at least 100 times its start before it falls, (b) end with a miss below 1e-8, and
  (c) end with a strength below the edge; the fourth diverges (the miss passes 1e6 in
  size). **It fails** if any part fails.
- **P3. With no fit that is flat enough, training does not blow up and does not
  converge.** Balanced start `outer = inner = 0.5`, `lr = 0.2`, and a label with
  `2 × label = 1.1 × edge`, that is `label = 5.5`. Every fit then has a strength above
  the edge (C5). 100 000 steps. **Prediction:** (a) the miss stays below `|label|` in
  size at every step after the first 100, (b) the loss is above 1e-6 at each of the
  last 1 000 steps, and (c) the run ends in a cycle of period two: the miss at the last
  step and the miss two steps before agree to 1e-6, and the last two misses differ by
  more than 1e-3. **It fails** if any part fails. Also scan `2 × lr × label` from 1.5 to
  2.5 in 101 values and record, for each, whether the run converges, cycles or
  diverges; the scan has no prediction.
- **P4. In a small network the sharpness rises to the edge and stays there.** A tanh
  network with 1, 32, 32 and 1 units, the default PyTorch initialisation, seed 0. The
  inputs are 20 evenly spaced points in [−1, 1] and the labels are the Chebyshev
  polynomial of degree 4 at those points. The loss is the mean squared error over the
  20 points, plain full-batch gradient descent. The **sharpness** is the largest
  eigenvalue of the Hessian of that loss in the weights.
  The learning rates are set by a rule, not by looking at the outcome:
  1. A reference run with a learning rate small enough that `lr × sharpness` stays under
     0.5 throughout (start with 0.01; if it is violated, halve the rate and run again),
     for 200 000 steps or until the loss is under 1e-4 of its start, whichever is
     first. Its flow time is `T = lr × steps` and its highest sharpness is `s_ref`.
  2. Two main runs with `lr_A = 2 / (0.5 × s_ref)` and `lr_B = 2 / (0.25 × s_ref)`, each
     for the flow time `T` (so `T / lr` steps, at most 400 000).
  **Prediction:** (a) `s_ref` is at least 2 times the sharpness at the start, (b) in
  each main run the median sharpness over the second half of the steps is between 0.85
  and 1.15 times `2 / lr`, (c) in each main run the loss goes up on at least 1% of the
  steps of the second half, and (d) each main run ends with a loss below 10% of its
  start. **It fails** if any part fails for either run.
- **P5. With momentum the edge moves to `2 × (1 + momentum) / lr`.** The same network,
  data, seed and reference run. Heavy-ball momentum 0.9 (PyTorch `SGD(momentum=0.9)`,
  no dampening), `lr_M = 3.8 / (0.5 × s_ref)`, for `T × (1 − 0.9) / lr_M` steps.
  **Prediction:** the median sharpness over the second half of the steps is between 0.8
  and 1.2 times `3.8 / lr_M`. **It fails** otherwise.

## What a failure means

Each hypothesis is reported as held or failed by the rule above, with the numbers. A
failed hypothesis stays on the page as failed.
