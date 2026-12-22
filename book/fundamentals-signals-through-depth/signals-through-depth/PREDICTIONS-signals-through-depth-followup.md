# Predictions for "Signals through depth": follow-up

Written 22 December 2026, after the first run of [`PREDICTIONS-signals-through-depth.md`](PREDICTIONS-signals-through-depth.md)
(96 of 102 passed) and before the runs below. The first verdicts stand. Three failures had a fault in the
design, and are tested again here with a corrected design. This file is not edited after its run.

| first failure | what was wrong with the design | follow-up |
|---|---|---|
| T2 control: a weight of 8 did not break `(1/4)^n` | a stack `sigmoid(8 h)` saturates: from the second layer the input is far from 0 | F1 |
| N3: the forward size of tanh at gains 1.3 and 1.5 | `sqrt(q*)` is the size of the sum before the tanh; the notebook measures the output, whose size is `sqrt(q*) / gain`. This explanation was found from the numbers, so it is tested on new gains and new seeds | F2 |
| R1 and R3: gain 1 did not train 100 layers, and tanh at 1.1 stopped at 0.88 | 1500 steps may be too few to tell slow from stuck | F3 |

- **F1.** Stacks `h -> sigmoid(w h - w/2)`, which keep `h = 1/2` fixed. For `w = 8` the largest slope of
  `n = 1` to 10 layers is `(w/4)^n` within 1%, so `(1/4)^n` is broken at every depth. Control: for
  `w = 2` the slope stays at most `(1/2)^n`.
- **F2.** tanh, width 512, 100 layers, 20 draws with new seeds, gains 1.2, 1.4, 2.0: the root mean square
  output at layer 100 is `sqrt(q*) / gain` within 5%. Control: `sqrt(q*)` is off by more than 10% at all
  three.
- **F3.** The training of R1 to R3 again at depth 100 with 6000 steps (four times as many), gains 0.9, 1,
  1.1, learning rates 0.001, 0.003, 0.01, 0.03, the same data and the same criterion (training accuracy at
  least 0.9). One seed. Predictions: tanh trains at gains 1 and 1.1 and not at 0.9; ReLU trains at gain 1
  and not at 0.9 or 1.1.
