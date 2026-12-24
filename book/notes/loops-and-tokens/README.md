# Loops and tokens: two small experiments on test-time compute

**In the repository:** notebooks [`cycloidal_loops.ipynb`](cycloidal_loops.ipynb),
[`cycloidal_loops_harder.ipynb`](cycloidal_loops_harder.ipynb),
[`egg_carton_tokens.ipynb`](egg_carton_tokens.ipynb) and
[`no_position_control.ipynb`](no_position_control.ipynb), the task and model in [`chase.py`](chase.py),
predictions [`PREDICTIONS-loops-and-tokens.md`](PREDICTIONS-loops-and-tokens.md).
**You need:** [Looped transformers](../../connection-to-transformers/looped-transformers/README.md) and
[Test-time compute](../../connection-to-transformers/test-time-compute/README.md).

A model can be given more computation at test time in two ways: run its layers more times (latent space),
or let it write intermediate tokens (token space). Both are tried here on **pointer chasing**: the input is
a table of 8 pairs "node, next node" in random order and a start node, and the answer is the node reached
after a given number of hops. Every number below is **measured**, with one seed, on the CPU except where the graphics
card is named.

The first run had each node of the table at its own position, and nothing learned, not even one hop: the
final accuracies were about 1 in 7. The second run gives each pair one position. The thresholds were not
changed.

## How to read this page

Two experiments, one section each, then what is not shown. Every number is **measured**; nothing here is proved. A **hop** is one step from a node to the next; **accuracy** is the share of tables answered correctly.

## Looping the middle block more often

A **cycloidal** profile runs the inner layers more often than the layers near the input and the output.
Three blocks with their own weights, six block runs, 4 hops, the same parameters in every row.

![Four rows of six boxes, showing which of the three blocks runs at each of the six steps.](cycloidal-profiles-diagram.png)

| Loop counts | Fresh accuracy | Step where the loss fell below 0.1 (added after the run) |
|---|---|---|
| uniform (2, 2, 2) | 1.000 | 462 |
| cycloidal (1, 4, 1) | 1.000 | 478 |
| first-heavy (4, 1, 1) | 1.000 | 486 |
| last-heavy (1, 1, 4) | 1.000 | 432 |

- **C1 failed.** The cycloidal profile is not 0.05 above the uniform one.
- **C2 held.** A profile reaches 0.9; all four reach 1.0, so the task is too easy to separate them.

![Training loss of the four profiles, which fall together, and four bars of equal height.](cycloidal-loops.png)

### A harder setting: 12 nodes and 6 hops

The same four profiles, with 1,500 steps, on the graphics card. The setting was chosen by a pilot on the uniform
profile only, and the prediction was written before the comparison.

| Loop counts | Fresh accuracy (chance 0.083, higher is better) |
|---|---|
| uniform (2, 2, 2) | 0.764 |
| cycloidal (1, 4, 1) | 0.377 |
| first-heavy (4, 1, 1) | 0.345 |
| last-heavy (1, 1, 4) | 0.842 |

- **H1 failed.** The prediction was that the cycloidal profile leads each of the others by at least 0.05. It is
  0.465 **below** the best of them (**measured**, one seed).
- The profiles are told apart: the largest and smallest differ by 0.497. Last-heavy and uniform differ by only
  0.078, which is not a ranking: the uniform profile with the same seed gave 0.893 in the pilot and 0.764 here.
- **argued:** the loss is still falling at step 1,500, so these accuracies mostly say how early each profile
  left the flat part of the loss. They do not say what each reaches with more steps.

![Training loss of the four profiles: last-heavy and uniform leave the flat part near step 600 to 700, cycloidal and first-heavy near step 900 to 1,000; bars of accuracy on fresh tables follow the same order.](cycloidal-loops-harder.png)

## Writing tokens or looping, asked for more hops than in training

Trained on 1 to 4 hops, tested on 1 to 8. **Direct** is given the hop count, **looped** runs its two blocks
once for each hop, **written** writes each node it visits.

| Accuracy at | 4 hops | 5 hops | 8 hops |
|---|---|---|---|
| direct, learned positions | 0.34 | 0.17 | 0.00 |
| direct, egg carton | 0.995 | 0.00 | 0.00 |
| looped, learned positions | 1.00 | 1.00 | 0.996 |
| looped, egg carton | 1.00 | 1.00 | 0.947 |
| written, learned positions | 1.00 | 0.35 | 0.12 |
| written, egg carton | 1.00 | 1.00 | 1.00 |
| written, no positions (control, added after) | 1.00 | 1.00 | 1.00 |

![Accuracy against the number of hops asked for: the looped models and the written model with the egg carton score stay near 1 up to 8 hops, the written model with learned positions falls after 4.](tokens-against-loops.png)

All five predictions held: looped and written with learned positions reach 0.9 up to 4 hops (T1); written
with learned positions falls to chance at 8 hops (T2), and with the egg carton score it is more than 0.2
higher (T3); looped stays above 0.5 (T4); direct does not extrapolate (T5). With learned positions the
direct model reached only 0.34 at the trained 4 hops, so for that row T5 says little.

**T3 is not evidence for the egg carton score.** The control without any position information also scores
1.00 at 8 hops. This task does not need positions once each pair is one token. What fails is the learned
position vector at a position never seen in training, and the egg carton score does no harm there.

## What is not shown

- One seed, one small task, 8 or 12 nodes. The direct model is only offered hop counts it was trained on, so for
  more than 4 hops it cannot be told what is asked.
- No task here needs positions *and* more steps than in training, which is what would separate the egg
  carton score from no positions at all.
- No comparison of cost: looping repeats the whole input at each step, writing adds one position.
- Whether the gap between the loop profiles survives other seeds or longer training.
- Nothing here is proved.

## Key takeaways

1. Looping the middle block more often did not help: no difference at ceiling, and it was behind on the harder setting.
2. Looping and writing both go past the trained number of hops.
3. Writing does so only without learned position vectors, so this task cannot tell the egg carton score from no positions.

## Our contributions

Small measurements on a toy task.

- **Negative result.** Running the middle block of three more often than the outer ones did not help on pointer chasing: no difference on 4 hops among 8 nodes, where every profile reached 1.0, and 0.377 against 0.764 for uniform loop counts on 6 hops among 12 nodes after 1,500 steps. **measured**, one seed.
- **New measurement.** On pointer chasing, looping and writing both go past the trained number of hops, and writing does so only without learned position vectors. **measured**, one seed.
