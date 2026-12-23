# Predictions for "Real architectures", written before any run

Written 23 Dec 2026, before the notebook was first executed. This file is not edited after a run.
A follow-up gets its own file, written before its run.

One seed (seed 0) for every number unless a line says otherwise. **C** lines check a proved
statement on a real model; each has a control, a wrong version of the claim, that must fail.
**H** lines are hypotheses that no theorem here proves; each has a threshold.

A measured slope (Lipschitz constant) is always a **lower** estimate: the largest of random-pair
ratios and power iteration on the Jacobian at a few points.

## 1. A residual stack with a slope budget

Real models: a residual MLP stack (width 64, `x + scale * W2 relu(W1 x)`, depths 4 to 256) and a
stack of `torchvision.models.resnet.BasicBlock` (16 channels, 8 by 8 images, batch norm in eval
mode, depths 4 to 64).

- **C1.** With every branch scaled so that its slope is at most `budget / depth` (both weight
  matrices or convolutions set to norm 1, `budget = 1`), the measured slope of both stacks is at
  most `e ^ 1` at every depth. Control: the bound `e ^ (1/2)` must be broken by a stack of linear
  branches `(1 / depth) * identity` at depth 256. That control is true by construction and is no
  evidence. On the random blocks, I expect `e ^ (1/2)` **not** to be broken (the bound is loose
  there); whether it is broken is reported either way.
- **C2.** With `budget = 0.5`, the smallest singular value of the Jacobian of the residual MLP
  stack, at 5 points, is at least `1 - 0.5` at every depth. Control: `1 - 0.25` must be broken by
  linear branches `-(0.5 / depth) * identity` at depth 256 (true by construction, no evidence).
  The `BasicBlock` is left out: it applies ReLU after the addition, which keeps no lower share.
- **H1.** With branch scale 1 and the initialisation torchvision's `ResNet` uses (`kaiming_normal_`,
  fan out, ReLU; batch norm weight 1), the `BasicBlock` stack has a
  measured slope that grows by more than 1.2 per block: `slope(depth) ^ (1 / depth) > 1.2` at every
  depth from 4 to 64.
- **H2.** A residual MLP of depth 64 and width 64, no normalisation, on a regression task (16
  inputs, target from a random two-layer tanh teacher, scaled to variance 1; `kaiming_normal_`
  weights in the branches), plain SGD with
  learning rate 0.05, batch 128, 2000 steps: with branch scale `1 / 64` the final mean squared
  error is below 0.5; with branch scale 1 it is not (or is not finite). The error of a linear model
  trained the same way is reported next to it, without a threshold.

## 2. The first step of Adam

Real models: `torchvision.models.resnet18` (batch of 16 random 64 by 64 images, 1000 classes) and
an `nn.TransformerEncoder` of 2 layers with a classifier. Learning rate 1e-3.

- **C3.** `torch.optim.Adam` with `eps=0` in float64: of the weights with a nonzero gradient, all
  move at step one by between 0.999999 and 1.000001 learning rates. Control: the same statement at
  step **two**, with a new batch, must fail (share inside 0.99 to 1.01 below 95 percent).
- **H3.** In float32 with the default `eps=1e-8`, the share of all weights that move by 0.99 to 1.01
  learning rates at step one is above 95 percent, on both models, for `Adam` and for `AdamW`
  (default `weight_decay=0.01`).
- **H4.** Under plain SGD with learning rate 1e-3 the same share is below 5 percent on both models.
- **H5.** With a linear warm-up over 100 steps (`rate at step t = 1e-3 * t / 100`), the distance
  from the start after 10 Adam steps on ResNet-18 is at most 0.1 of the distance without warm-up.
  What is proved is a cap on each, for memoryless Adam only; the ratio of the two distances is not.

## 3. A low-rank adapter

Real model: an MLP 32-64-8 with ReLU, first trained on a random teacher, then frozen. The task is a
change of the first layer's 64 by 32 weight by a matrix `needed` of rank `k = 8` with singular
values 8, 7, ..., 1. The adapter is `up @ down` with `up` starting at zero.

- **C4.** For `r` in 1, 2, 4, 8, 16, `matrix_rank(adapted - frozen)` is at most `r` (float64).
  Control: "at most `r - 1`" must fail for every `r`.
- **C5.** For `r < 8` the adapter never equals the needed change: the relative error
  `|up @ down - needed|^2 / |needed|^2` stays above 1e-6. Control: at `r = 8` and 16 it goes below
  1e-6 under the layer loss of H6.
- **H6.** Trained with Adam on the mean squared error of the **layer's** output for Gaussian
  inputs, the relative error ends below 1 percent when `r >= 8` and is at least the share of the
  squared singular values beyond `r` (the Eckart-Young floor, recollected) when `r < 8`, and at most
  1.05 times that floor. The floor half cannot fail (it is a theorem of linear algebra); the two
  other halves can.
- **H7.** The same, trained on the mean squared error of the **network's** output (through the ReLU
  and the second layer of width 8): below 1 percent when `r >= 8`, and at most 1.5 times the floor
  when `r < 8`.

## 4. The heads of an attention layer

Real model: `nn.MultiheadAttention(64, heads)` with heads 1, 2, 4, 8, 16, 32, on 64 tokens, float64.

- **C6.** Each head's pre-softmax score table has numerical rank at most `64 / heads`. The softmax
  of the table computed here equals the attention weights the module returns. Control: rank at most
  `64 / heads - 1` must fail.
- **H8.** A 2-layer transformer encoder of embedding 64 trained to sort 16 tokens out of 64 (3000
  Adam steps, batch 128) loses at least 5 points of token accuracy on new sequences when the heads
  go from 8 (head size 8) to 64 (head size 1). Heads 1, 4, 16 are reported too.

## 5. The stream of a transformer

Real models: stacks of `nn.TransformerEncoderLayer(d_model=64, nhead=8, batch_first=True,
dropout=0)` at initialisation, 48 layers, random token vectors of variance 1, float64. Layers are
built one by one (independent weights) unless the line says `nn.TransformerEncoder`.

- **C7.** Pre-norm (`norm_first=True`): counting each attention and each feed-forward branch as one
  block, the size of every token after `j` blocks is at most its size at the start plus the sum of
  `j` limits computed from the weights alone. Control: the version with no growth term ("no token
  ends larger than it started") must fail.
- **H9.** Pre-norm: the size of `stream_after_k_layers - start` (mean over tokens) grows like a
  power of `k` with exponent between 0.45 and 1.0 (fit on log-log axes over k from 8 to 48).
- **H10.** Post-norm (`norm_first=False`): the mean token size after every layer is within 10
  percent of 8, the square root of 64. This holds by construction of the final LayerNorm at
  initialisation and is no evidence.
- **H11.** `nn.TransformerEncoder`, which copies one layer 48 times, has a larger exponent than the
  independently built stack, by at least 0.15.

## 6. The window of a convolution stack

Real models: 10 layers of `nn.Conv1d(16, 16, 3, padding=1)` with ReLU (radius 1, so 10 in all), and
6 layers of `nn.Conv2d(8, 8, 3, padding=1)` with ReLU. Float64.

- **C8.** Changing inputs farther than `depth * radius` from the centre leaves the centre output
  exactly unchanged. Control: "farther than `depth * radius - 1`" must fail (a change at distance
  `depth * radius` moves the output).
- **C9.** A layer that is not a window layer breaks it: with `nn.GroupNorm(1, 16)` after each
  convolution, a change at distance 30 moves the centre output. (This is a check of the hypothesis
  of the theorem, not of the theorem.)
- **H12.** The effective window is smaller: of the sum of the absolute gradient of the centre output
  to the inputs, averaged over 200 random inputs, at least 90 percent lies within 5 positions of the
  centre (half the proved window) for the 1D stack at initialisation.
