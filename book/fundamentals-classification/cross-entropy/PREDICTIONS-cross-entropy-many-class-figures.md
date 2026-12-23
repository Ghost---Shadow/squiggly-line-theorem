# Predictions: figures for Theorems 16 to 19

Written on 23 Dec 2026, before the cells that draw these figures were run. One seed, CPU (numpy only).
The theorems are proved in Lean; these runs draw them and check that the computation and the statement agree.

Linear model, 12 examples of 5 numbers, 3 classes, labels that some weights separate.

- M1 (Theorem 16). Along one random line of weights, the finite-difference slope matches the pulled-back error overlapped with the direction within `1e-5` at every point, and every second difference is at least `-1e-9`.
- M2 (Theorem 17). Along the separating weights the loss falls at every step of a grid of scales from 0 to 40 (while it is above `1e-12`) and ends under `1e-3`.
- M3 (Theorem 18). For decays from `1e-4` to 10, `decay × length²` of the minimiser is at most `2 × examples × ln 3`, and the length grows as the decay falls.
- M4 (Theorem 19). For scores from -20 to 20 and the label 1, the size of the squared-error slope is at most `exp(-|score|)`; at score -20 it is under `1e-8` while the log-loss slope is under -0.999.
