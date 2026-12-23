# A network with a slope budget: predictions for the classifier

Written before the first run of [`slope_budget.ipynb`](slope_budget.ipynb) and not edited after it.
Lean: [`SlopeBudget.lean`](SlopeBudget.lean). One seed (seed 0) for every number.

## The setup, fixed now

- MNIST from disk, pixels in [0, 1]. 60,000 to train, 10,000 to test.
- Width 784 (the lift is the identity), 8 blocks, budgets 0, 0.5, 1, 2, 4. Budget 0 is the linear model.
- Block weights start orthogonal, biases at 0. During training each block weight is divided by
  `max(1, its largest singular value)`, estimated by power iteration. The evaluated model is frozen:
  exact singular values in float64.
- Adam, learning rate 1e-3, batch 256, 10 epochs.
- **Main loss: the certificate loss** `sum over wrong classes of relu(1.58 - gap / (|w_y - w_o| e^budget))`.
  Second setting, labelled: cross-entropy, same everything else.
- **Twin:** the same network with no limit on the weights, at branch scale 1/8 (budget 1). Trained
  twice: with cross-entropy (the ordinary network, used in H1 and H4) and with the certificate loss
  (used in the control of C2).
- **Best budget:** the budget above 0 with the highest certified accuracy at radius 1.58 (main loss).
- Attacks: projected gradient in the Euclidean ball on the pixels, no clipping to [0, 1] (the theorem
  does not ask for it), on the first 2000 test inputs.

## Checks of proved statements

- **C1** (fold and branch slope). Every frozen branch has a measured slope at most `scale × (1 + 1e-5)`
  (pairs of test inputs and their nudges, and power iteration). Control: at least one branch of the
  cross-entropy or certificate-loss twin exceeds the scale.
- **C2** (certificate). Frozen models, attack at `0.99 × radius(x)` on every correctly classified input
  of the 2000: 0 answers changed. Control A: the certificate-loss twin, with the same formula as if its
  norms were one, has at least one answer changed. Control B (not pass or fail): the share changed at
  3 and 10 times the radius.
- **C3** (rounding). For float32, float16 and 8-bit weights: the distance between the ideal (float64)
  and computed outputs is at most `8 × e^budget × rounding_error` on every test input, where
  `rounding_error` is the largest difference between the ideal and computed block step at the points
  of the computed stream (rounding of the addition included). Control: the bound without the factor 8.
  I expect this control **not** to break, because `e^budget` leaves room; then the factor is loose here.
- **C4** (running backwards). Per block, given its exact output, the error after `n` rounds is at most
  the bound of the theorem plus 1e-10. The whole stack is inverted to a largest pixel error below 1e-5.
  Control: the cross-entropy twin. If its branch slopes stay below 1 the control shows nothing; second
  control, declared now: the frozen model with every branch scale multiplied by 16 (slope 2) does not
  converge.
- **C5** (gradient). Budgets 0.5 and 1, depths 8 and 64: the ratio of gradient sizes lies in
  `[1 - budget, e^budget]` for every test input. At budget 1 the lower side is 0 and cannot fail.
  Control: the cross-entropy twin at depth 64 has at least one input outside the interval.
- **C6** (kept share). Budgets 0.5 and 1: smallest ratio of feature distance to input distance at least
  `1 - budget` (empty at budget 1). Control: branches `-(0.5/8) × x` break the wrong claim "at least
  0.75". That is true by construction and is no evidence.

## Hypotheses that are not proved

- **H1** (cost). Clean test accuracy of the best budget is within **4 points** of the cross-entropy
  twin. Reason: ordinary networks reach about 98% on MNIST, and certificate-trained Lipschitz networks
  are reported near 95% (recollected).
- **H2** (the nonlinearity earns its keep). Some budget above 0 has certified accuracy at radius 1.58
  higher than budget 0 by at least **1 point**. H2a and H2b: the same at radius 1.0 and 0.5. Risk
  named now: the certificate pays `e^budget` whether or not the stack uses it.
- **H3** (a best budget inside the range). Over budgets 0, 0.5, 1, 2, 4, certified accuracy at 1.58 is
  largest at 0.5, 1 or 2.
- **H4** (attack at 1.58). The best budget, frozen, keeps at least **20 points** more accuracy than the
  cross-entropy twin under the same attack.
- **H5** (optimiser at depth 64, budget 1). Cross-entropy, batch 128, 2000 steps. Three runs: plain SGD
  at 0.1; SGD with the block weights' rate multiplied by 64 (`layer_count / budget²`), readout at 0.1;
  Adam at 1e-3. H5a: the multiplied SGD run ends with test error at most **1.5 times** Adam's. H5b:
  plain SGD ends no more than **1 point** of error below the linear model (SGD 0.1, 2000 steps). The
  link from the two one-weight theorems to a stack is argued, not proved.
- **H6** (depth). At budget 1, certified accuracy at 1.58 with 64 blocks is not more than **3 points**
  below that with 8 blocks.

## What is not a prediction

The sizes of the measured slopes, the tightness of the bounds, the number of certificates that survive
rounding and the number of inversion rounds are reported as measured.
