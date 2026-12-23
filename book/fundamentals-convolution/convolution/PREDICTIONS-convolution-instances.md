# Predictions: strides as an instance of the theorem for any function

Written before the run. Not edited after it. CPU, seed 41.

Signal `s(x) = sin(2πx + phase)`, phase uniform. Reach 0.5, slope limit 2π, labels in [-1, 1].
Data: 200 points, input uniform in [0, 0.1], label uniform in [-1, 1]. 100 phases. Strides k = 0..6,
strided signal `s(2^k x)`.

1. **Two bounds** (`a_strided_signal_is_squeezed_between_two_bounds`). Nearest distance found on a grid of
   4001 points across `x ± 0.5/2^k`. For all k, phases and points: `error/√(1+(2π·2^k)²) ≤ d + 1e-9` and
   `d ≤ 0.5/2^k + 1e-3`.
   Control: strides of **three** checked with the factor 2: the lower bound is broken at some point for
   every k = 2..6.
2. **Average distance** (claim 2). The average d is under `0.5/2^k` for every k.
3. **Flat loss** (claim 3). The average squared loss is within 0.03 of 0.8333 at every k.
   Control: the same signal with phase 0 (no random phase): the spread of the loss over k is above 0.2.
4. **Warp** (`a_strided_signal_fits_any_target_after_a_warp_halved_by_each_stride`). 2000 inputs with random
   target values in [-1, 1], 100 phases, roots solved exactly. Largest shift over `0.5/2^k` is in [0.9, 1.0]
   for every k. Control: the bound `0.5/2^(k+1)` is broken at every k.
5. **Whole-number positions** (not covered by any theorem). The signal sampled at whole numbers, 1024 to a
   period, x = position/1024, strided by array slicing. Hypothesis: the largest nearest distance to the
   samples stays under `0.5/2^k` for k = 0, 1, 2 and breaks it for k = 5, 6; at k = 6 the average
   distance is more than twice the average on real positions.
