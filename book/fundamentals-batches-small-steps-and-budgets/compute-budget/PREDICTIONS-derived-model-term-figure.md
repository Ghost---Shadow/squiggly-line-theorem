# Predictions: the derived model term

Written on 23 Dec 2026, before the cells that draw these figures were run. One seed, CPU (numpy only).
The theorems are proved in Lean; these runs draw them and check that the computation and the statement agree.

The curve `sin(2 π x)` on 0 to 1, slope limit `2 π`; the interpolating ReLU network with `units` pieces, `units` from 4 to 256; the error on 10 001 equally spaced inputs.

- D1. The mean squared error is at most `4 × slope_limit² / units²` at every `units`.
- D2. The bound is loose for this smooth curve: the measured error falls with a log-log slope between -4.5 and -3.5, the bound with -2.
