# Predictions, second round: training with nothing to tune, and attention from the same pieces

Written before any run of this round, and not edited after one. It replaces an earlier draft of this file
(gates and channel groups) under which **no run on the graphics card was made**; only crash tests of its code
ran on the CPU (2 steps, tiny sizes). One of them printed the measured slope of an untrained window block as
14 times its scale; A3 below was written knowing that. The first round
([PREDICTIONS-language-model.md](PREDICTIONS-language-model.md)) is finished and its failures stand.

## Part 1: the stagewise model

Notebook: [`slope_budget_language_model_stagewise.ipynb`](slope_budget_language_model_stagewise.ipynb). The
recipe of [`StagewiseTraining.lean`](StagewiseTraining.lean), per position. Fixed before the run:

- Data of the first round. 8 blocks, causal kernel 3, dilations 1 to 128, budget 8, so `scale` = 1.
- Embedding: one-hot (rows of norm 1). The stream is the embedding and the running prediction (2 x 235
  channels). The target is the one-hot next character.
- `first`: 4096 features; each of the three taps is a Gaussian matrix divided by 3 times its largest singular
  value, so the tap sum is 1. `bias`: per feature, minus the convolution output at a training position drawn
  at random, so that each fold sits at a data point.
- `decay` = 0.001 x the mean diagonal entry of `features.T @ features`. `solved` is divided by
  `max(1, its largest singular value)`.
- One pass per block over the whole training text in windows of 256, as the Adam model sees it.
- Scores are `temperature x prediction`; the one temperature is fitted on 200 training batches (the
  cross-entropy is convex in it: **argued**). Validation loss on the first round's 200 batches.
- Seeds 0, 1, 2 of the fixed draws.

Checks: **S-T2** after each block the measured training squared error does not rise and falls by at least
`(2 - s) / s x ||added||^2`, `s` the block's shrinkage (control: adding 2.5 times the solved fit instead
raises the error). **S-T4** the model cut to its first 2 blocks equals a 2-block model fitted with the same
scale, difference exactly 0 (control: fitted with scale budget/2 it differs). **S-T3** the first block's
matrix from sums in batches of 64 and of 37 windows differs by at most 0.01 of its size (control: leaving out
the last tenth of the data moves it more than 10 times as much). **S-window** a change 511 places back
moves no score (control: 510 back moves one). **S-influence** no swap of 2000 moves a log-probability past
`2 x temperature x e^8 x sqrt(2)`.

Hypotheses (mean over the 3 seeds):

- **S1.** The validation loss is above the Adam-trained frozen model's 1.337 and below **2.337**. Reason: the
  cap on the matrix shrinks every fit by its norm, which the temperature can undo in size but not the
  boosting that was lost; and fixed folds do not adapt to the data.
- **S2.** It is at least **0.5** above the twin's 1.020.
- **S3.** It is at least **0.7** above nanoGPT's 0.858.
- **S4.** Fitting one model takes less wall-clock time than the 391 s of the Adam run at budget 8.
- **S5.** The spread (largest minus smallest) of the loss over the 3 seeds is at most **0.02**.

## Part 2: attention from the same pieces

Notebook: [`slope_budget_language_model_attention.ipynb`](slope_budget_language_model_attention.ipynb).
Look-up: 64 random symbols out of 8; the target at a position is the symbol that followed the most recent
earlier occurrence of the current symbol; positions without one are not scored; **chance is 12.5 percent**.
Conv models: 6 blocks, dilations 1 to 32, width 128, budget 8. Reference: a causal transformer of 2 layers,
width 128, 4 heads, learned positions. Adam, 3000 steps, batch 128. One seed.

- **window** (g): `q, k, v` dense per position; for offsets `s = 1 .. 32`,
  `match[t, s] = sum over channels of min(|q[t]|, |k[t - s]|) + offset_bias[s]`, `sparsemax` over `s`
  (temperature 1), `out = sum of weights x v / max(|v|, 1)`, `branch = scale x second(out)`. The learned
  `offset_bias` was added to the construction: without it the block cannot tell one offset from another.
  Twin: `q . k / sqrt(width)`, softmax, no clip, no limit.
- **window fixed** (g'): the same with fixed random `q, k, v` (128 channels, norm 1), 4 heads of 32 with the
  fixed offset biases `-rate x (s - 1)`, rates 0, 0.1, 1 and 10; only `second` is solved, block by block, as
  in Part 1 (decay rule the same), on 3000 batches of sequences.
- **A1.** The transformer is above **90 percent**.
- **A2.** The plain fold stack, frozen at budget 8, stays below **50 percent**.
- **A3.** The measured branch slope of the frozen window block **exceeds** its scale (the sum over channels
  of minima, and one value read by up to 32 positions; the composite limit is argued, not proved).
- **A4.** The frozen window model is at least **30 points** above the frozen plain fold model.
- **A5.** The fixed-feature window model (g') stays more than **30 points** below the trained one (g).
  Reason: random `q` and `k` cannot say "compare my symbol with the symbol before that position".

If card time remains (the true-product channel groups without softmax, `q, k, v` of 70 channels in heads of
7, a product per tap of the dilated convolution; with and without a layer norm; MaxMin in place of the fold):

- **D1.** The product variant is within **10 points** of the transformer.
- **D2.** It is at least **5 points** above the MaxMin twin.
- **E1.** A layer norm after each block changes the product variant's accuracy by at most **5 points**.
