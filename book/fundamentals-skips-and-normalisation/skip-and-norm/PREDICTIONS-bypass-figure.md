# Predictions: a plate with a bypass

Written on 23 Dec 2026, before the cells that draw these figures were run. One seed, CPU (numpy only).
The theorems are proved in Lean; these runs draw them and check that the computation and the statement agree.

- B1. For 2000 random lights and unit axes in 8 dimensions, the squared length after a plate with a bypass over the squared length before is `1 + 3 × share` (share: squared overlap over squared length) within `1e-12`. True by construction.
- B2. No ratio is below 1. Control: the bare plate's ratio is below 1 for every draw.
