# A network with a slope budget: predictions for training without guesswork

Written before the first run of [`stagewise_training.ipynb`](stagewise_training.ipynb) and not edited after
it. Lean: [`StagewiseTraining.lean`](StagewiseTraining.lean), [`SlopeBudget.lean`](SlopeBudget.lean).
The numbers of the Adam-trained reference network ([PREDICTIONS.md](PREDICTIONS.md)) were known when this
was written: at budget 1 clean accuracy 0.902 and 0.73 minutes of training, its twin 0.970. A first run of
the reference notebook was cut off after its check C4; it is run again in full, without H5 (not run).

## The recipe, fixed now

- MNIST, pixels in [0, 1], all 60,000 training images. Target: the one-hot label. Stream: `[input, prediction]`.
- **16 blocks, width 2048, budget 1** (scale 1/16 per block). Seed 0 for every number except G2.
- `first`: a Gaussian matrix of size 2048 × 794 divided by its largest singular value, never trained.
- `bias`: `-first @ [anchor, 0]`, where the anchor of each unit is a training image drawn at random, so
  every fold sits at a data point.
- The draws of block `k` of seed `s` use a generator seeded by `1000 s + k`, so they do not depend on the depth.
- `decay = 1e-3 × trace(FtF) / width`, computed block by block. Not tuned.
- `second = solved / max(1, largest singular value of solved)`. Features in float32, sums and solve in float64.
- Certificate: gap between two parts of the prediction, over `sqrt(2) × e^budget`.
- Labelled extra runs, one seed each, which decide nothing: budgets 0.5, 4 and 16; decay 100 times smaller
  and 100 times larger.

## Checks of proved statements

- **T1** (best weights). Block 1: the normal equations hold to a relative residual below 1e-8, and none of
  400 random moves (relative sizes 1e-3 to 1) lowers squared error plus decay. Control: the weights solved
  with 100 times the decay are beaten by another choice.
- **T2** (no block raises the error). For all 16 blocks the drop of the training squared error is at least
  `shrinkage (2 - shrinkage) ‖fitted‖²` (up to 1e-6 relative). One block at a time, shrinkages 0.25, 0.5, 1,
  1.5 and 2 never raise the error. Control: 2.5, or else 4, raises it for some block.
- **T3** (batch size, argued). Batches of 1, 64, 4096 and a shuffled order give solved weights that differ by
  less than 1e-6 relative. Control: leaving out one batch of 64 changes them by more than that.
- **T4** (one run gives every depth). Models trained with 4, 8 and 12 blocks **at the same scale 1/16** differ
  from the 16-block model cut there by exactly 0.0. Control: a 4-block model at scale 1/4 differs.
- **T5** (the slope two examples need). The readout onto the prediction has slope 1, so the least budget is
  `log(sqrt(2) / d)` with `d` the smallest distance between differently labelled training images (all pairs).
  I expect `d > sqrt(2)`: the condition asks nothing on MNIST. On 100,000 random pairs the trained models
  obey `‖f(x) - f(x')‖ ≤ e^budget ‖x - x'‖`. Control: two copies of the nearest pair brought to distance 0.01
  need a budget above 4, and the budget 1 model cannot tell them apart by their labels.
- **C1 to C6** of the reference network, on the stagewise model, with the same thresholds and controls
  (depth 16; C5 and C6 at budgets 1 and 0.5).

## Hypotheses

- **G1** (price). Test accuracy is at most **3 points** below the Adam-trained frozen network at budget 1, and
  at most **5 points** below its twin.
- **G2** (no luck). Over seeds 0, 1 and 2 the test accuracy varies by less than **0.5 points** (largest minus
  smallest).
- **G3** (time). The whole stagewise training takes less wall-clock time than the Adam run at budget 1.
  I expect the float64 sums to cost about as much, so this can go either way.
- **G4** (certificate). The Adam-trained frozen network (budget 1, trained for the radius) has the higher
  certified accuracy at 1.58, 1.0 and 0.5; the stagewise model is below **1%** at 0.5 and above, because its
  gaps are at most about 1 and `1 / (sqrt(2) e) = 0.26`.
- **G5** (depth). The held-out (test) error keeps falling: its minimum is within 0.1 points of the value at 16
  blocks. The rule for the depth is then: stop when the last 4 blocks lowered the held-out error by less than
  0.1 points. That is a measurement along one run.
