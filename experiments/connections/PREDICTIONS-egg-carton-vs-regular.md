# Predictions: a trained egg carton transformer beside a regular one

Written on 8 Dec 2026 by the manager session, at the author's request ("can we see the
comparison of a trained egg carton transformer with a regular transformer?"), **before**
`../../book/connection-to-transformers/position-score-transformer/egg_carton_vs_regular.ipynb` exists and before any run. The page is
[`book/connection-to-egg-cartons/the-egg-carton-transformer/README.md`](../../book/connection-to-egg-cartons/the-egg-carton-transformer/README.md).
The bounds below are fixed here and are not moved after the run. A prediction that fails is
reported as failed. No theorem of the page says that an egg carton transformer trains better or
worse; these are predictions from judgement, and they are marked as such.

## The four models

All four are the same small transformer and differ **only in how position enters**: 2 layers, 4
heads, width 64, feed-forward width 128, pre-norm, no dropout, the same token embedding, Adam,
learning rate `1e-3`, batch 128, the same data order for a given seed.

- **learned** (regular): a learned vector for each position, added to the token embedding.
- **sinusoidal** (regular, Vaswani and others): the fixed sine and cosine features added to the
  token embedding.
- **rotary** (regular, Su and others): queries and keys turned by the position, nothing added.
- **egg carton**: nothing added to the token embedding. Every head's score is
  `content_score + position_score`, where `content_score` is the usual query times key of the
  token stream, and `position_score(p, q)` is the egg carton of the page: 16 channels for each
  head, each `query_size × key_size × sin(ω_q p + query_angle) × sin(ω_k q + key_angle)`, with
  the sizes and angles trained and the frequencies fixed, drawn once log-uniformly between
  `2π / 256` and `π` (all below `π`, so no two are the same on whole numbers). Sizes start
  Gaussian with standard deviation `1 / 4`, angles uniform.

Report the number of trained parameters of each model. Causal attention for task B, full
attention for tasks A and C.

## The tasks

- **A. Reverse.** Input: 16 random tokens from 32, then a separator, then 16 blanks; the model
  must write the 16 tokens in reverse order at the blanks. Position does all the work.
- **B. Look back.** A sequence of 48 random tokens from 32, causal; at each position the target
  is the token 5 positions earlier (positions 0 to 4 are not scored).
- **C. Sort.** 16 random tokens from 32, then a separator, then 16 blanks; write them in sorted
  order. Content does most of the work; position is needed only to say which blank is which.

For each: 3 seeds, 4000 steps, fresh random batches, accuracy on 2048 held-out sequences every
100 steps. **Length test** for task B only: after training on length 48, accuracy at length 96.

## What is measured

Held-out accuracy against steps; the first step at which it passes 0.95 (or "never"); the final
accuracy; for task B the accuracy at length 96. For the egg carton model, the trained position
score of each first-layer head as a surface over `(p, q)`, drawn beside the same head's surface
at the start.

## Predictions

- **V1. It trains.** The egg carton model reaches 0.95 on all three tasks on at least 2 of 3
  seeds. Stop rule: if it never reaches 0.95 on task A or B on any seed, the position score of
  the page is not enough to carry position in a trained transformer of this size, and the page
  says so.
- **V2. No clear win and no clear loss in speed.** On each task, the median steps-to-0.95 of the
  egg carton model is within a factor of 2 of the median of the best regular model. This is the
  prediction that "closer for scores" buys nothing visible in training (as P7b found for one
  head). Stop rule: if it is more than 2 times faster on at least two tasks, the hopeful reading
  has support here and the page says so; if more than 2 times slower on at least two tasks, the
  page says that.
- **V3. Longer sequences (task B).** At length 96 the learned-position model is at chance
  (below 0.10: it has no vector for positions 48 to 95; give it randomly initialised ones). The
  rotary model keeps accuracy above 0.90. The egg carton model is **below** rotary by more than
  0.10: its score depends on the two positions and not only on their gap, so nothing forces it
  to carry over. Stop rule: if the egg carton model is within 0.10 of rotary at length 96, that
  reason is wrong and the page says so.
- **V4. The trained surface is ridged.** For task B, the trained position score of the head that
  solves the task has its largest values along the diagonal `p − q = 5`: the mean score on that
  diagonal is above the mean score off it by more than 2 standard deviations of the off-diagonal
  scores, in at least one first-layer or second-layer head, on every seed that reached 0.95.
  That is, training turns the bumps of the egg carton into the ridges of the rotary picture.

Reported without a prediction: the sort task's ordering of the four models, and the final
accuracy of every model on every task.

## Verdict

Run on 8 Dec 2026 (`../../book/connection-to-transformers/position-score-transformer/egg_carton_vs_regular.ipynb`, 4000 steps, seeds 0, 1, 2, on the CPU, 72
minutes; numbers in `results/egg_carton_vs_regular.json`). The model called "egg carton"
here is the one now named the position-score transformer
(`book/connection-to-transformers/position-score-transformer/README.md`).

- **V1 holds.** It reaches 0.95 on all three tasks on 3 of 3 seeds.
- **V2 fails, on the slow side, and the stop rule fires.** Median steps to 0.95 against the
  best regular model: task A 700 against 100 (7 times slower), task B 1600 against 100 (16
  times slower), task C 500 against 300 (1.7 times). More than 2 times slower on two tasks.
- **V3 fails in its first clause.** At length 96 on task B: learned 0.49 (predicted below
  0.10), sinusoidal 0.56, rotary 0.997 (predicted above 0.90: holds), position-score 0.50,
  which is 0.50 below rotary (predicted more than 0.10 below: holds). The learned model
  was not at chance; 0.49 is about what a model that is right on the first 48 positions and
  wrong on the rest would score, which was not checked.
- **V4 fails.** On no seed is the mean score on the diagonal `p - q = 5` more than 2
  standard deviations above the rest, in any head of either layer.

Reported without a prediction: every model ends above 0.99 on every task.
