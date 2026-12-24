# Predictions: what being closer costs

Written before the run of the cell "What being closer costs" of [`sine_theorem.ipynb`](sine_theorem.ipynb), on
24 Dec 2026. The statements checked are proved in [`CostOfCloseness.lean`](CostOfCloseness.lean), so a failed
check would mean that the code or the reading of the theorem is wrong.

Setting: amplitude 1, target distances 0.5, 0.2, 0.1, 0.05 and 0.02, and at each the sine of frequency
`π / target` with 200 data points, each with a random phase of its own, the input uniform in `[-1, 1]` and the
label uniform in the band `[-1, 1]`. One seed.

1. The largest nearest distance over the 200 points, divided by the target, is at most 1.001 at every target
   (0.001 for the sampling of the curve).
2. At every point the slope that the lower bound asks for, `√((vertical error / target)² − 1)`, is at most the
   sine's slope limit `π / target`.
