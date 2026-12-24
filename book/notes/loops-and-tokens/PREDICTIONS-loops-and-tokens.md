# Predictions for loops and tokens (written before the runs, 23 Dec 2026)

Task: pointer chasing on a table of 8 pairs "node, next node" in random order. Chance is 1 in 8. Small
transformers (width 64, 4 heads), AdamW, one seed, on the CPU. Accuracy is on 2,000 fresh tables.

## Cycloidal loops (`cycloidal_loops.ipynb`)

Three blocks with their own weights, run a total of 6 times, 4 hops. Profiles of loop counts:
uniform (2, 2, 2), cycloidal (1, 4, 1), first-heavy (4, 1, 1), last-heavy (1, 1, 4). All four have the same
parameters and the same number of block runs. 4,000 steps each.

- **C1 (the hypothesis of the idea).** The cycloidal profile has a fresh accuracy at least 0.05 above the
  uniform profile.
- **C2.** At least one profile reaches 0.9. If none does, the comparison says little and is reported so.

## Token space against latent space (`egg_carton_tokens.ipynb`)

Trained on 1 to 4 hops, tested on 1 to 8. Three ways to answer: **direct** (2 blocks, the hop count given
as a token), **looped** (2 blocks, run once per hop), **written** (2 causal blocks that write each node
visited, one token per hop). Each with **learned** position vectors and with the **egg carton** position
score in place of them. 6,000 steps each.

- **T1.** At 4 hops and fewer, looped and written reach 0.9 with learned positions.
- **T2.** At 8 hops, written with learned positions is at most 0.3, because the positions of the later
  written nodes were never seen in training.
- **T3.** At 8 hops, written with the egg carton score is above written with learned positions by at
  least 0.2.
- **T4.** At 8 hops, looped is at least 0.5 with either position scheme.
- **T5.** Direct is at most 0.3 at 8 hops with either scheme.

A prediction that fails is reported as failed. No threshold is changed after the run.

## Added after the first run (the predictions and thresholds above are unchanged)

First run of `cycloidal_loops.ipynb`, each node of the table at its own position: all four profiles at
0.139 to 0.140 accuracy (chance 0.125). **C1 failed and C2 failed**, and the comparison said nothing.
The first run of `egg_carton_tokens.ipynb` was stopped by its time limit after the same sign: the direct
model was at chance even for one hop. Changed for the second run: each pair of the table is one position
(the two embeddings added). Nothing else.

## A harder setting for the loop profiles (`cycloidal_loops_harder.ipynb`, written 24 Dec 2026, before the run)

**Setting.** 12 nodes (chance 1 in 12) and 6 hops, instead of 8 nodes and 4 hops. The same model, the same
four profiles, 6 block runs, 1,500 steps of 128 tables, one seed, on the graphics card (on the loaded
machine one profile did not finish on the processor in the time allowed).

**How it was chosen.** A pilot on the uniform profile only, which is not a result. 8 nodes with 6 or 8 hops
and 4,000 steps: 1.000 (8 hops on a ring of 8 returns to the start, so that one says nothing). 16 nodes with
3, 4 or 6 hops and 1,500 steps: at chance. 10 nodes, 5 hops: 1.000. 12 nodes, 4 hops: 1.000. 12 nodes,
6 hops: 0.893.

- **H1.** The cycloidal profile (1, 4, 1) has a fresh accuracy at least 0.05 above each of the other three.
- **No difference.** If the largest and smallest of the four accuracies differ by less than 0.05, the four are
  reported as not told apart. One seed cannot separate a small lead from the luck of the seed: a lead under
  0.10 is a weak sign either way.
- **Not testable.** If all four are 0.95 or more, or all four are 0.167 (twice chance) or less.
