# A network with a slope budget: smaller settings

Written before the first run of the cut-down notebooks. The author set a limit on 23 Dec 2026: no run on the
graphics card takes more than 5 minutes. The settings shrink; **every threshold of
[PREDICTIONS.md](PREDICTIONS.md) and [PREDICTIONS-2.md](PREDICTIONS-2.md) stays**. One seed unless said.

## What had already run, and is kept

A long run of the reference notebook was stopped after its check C2. It left
[`slope_budget_results.json`](slope_budget_results.json): all twelve 8-block models (budgets 0, 0.5, 1, 2
and 4 with both losses, and the two twins), C1 and C2. Those numbers are kept and not recomputed. H1, H2 and
H3 are judged on them. Their values were known when this file was written.

## `stagewise_training.ipynb`

- Width **1024** (not 2048), **8 blocks** (not 16), budget 1, so scale 1/8. Three seeds for G2.
- T3: batches on the first **10,000** training images. T4: the 8-block model cut at **2, 4 and 6** blocks;
  the control is a 2-block model at scale 1/2.
- Attacks: 2000 test inputs, **40 steps, 1 restart**. C3: **2000** test inputs. C4: 500.
- Extra runs: budgets 4 and 16 only. The extra decays are dropped.
- G5 keeps its rule (stop when the last 4 blocks lowered the held-out error by less than 0.1 points), now
  inside 8 blocks.

## `slope_budget.ipynb` (the reference)

- Trains again only budgets 0, 0.5 and 1 (certificate loss) and the cross-entropy twin, same seed and
  settings, and reports how far their accuracy is from the stored numbers.
- C3 on 2000 test inputs, budget 1. C4 as before on 500. C5 at **depth 8 only**, control the 8-block twin
  (not the 64-block one). C6 at budgets 0.5 and 1. H4 and the curves: 40 steps, 1 restart, a weaker attack
  than planned, which can only raise the accuracy under attack of both models.
- **Dropped:** H5 (optimiser at depth 64) and H6 (depth 64). No 64-block model is trained.
