# Second follow-up: the sharpness of a fit, written before the run

Written on 23 Dec 2026, before the check below was run. Earlier prediction files and their
verdicts stand. The check is of the theorem
`the_sharpness_of_a_fit_of_two_weights_in_a_row_is_the_sum_of_their_squares`
(`LayerRescaling.lean`), with the cost `(outer × inner − target)² / 2`. 64-bit floats, seed 0.

- **S1. The cost against the direction of a shift.** Four fits: `(outer, inner)` = (1, 1),
  (2, 0.5), (3.3, 0.3), (0.5, −2). Shifts of length 1e-4 in 360 directions.
  `2 × cost / length²` equals `(outer² + inner²) × cos²(angle to (inner, outer))` to 1e-3
  of `outer² + inner²`. For shifts of length 0.5 the cost equals the formula of part (1) to
  a gap of 1e-12, the bound of part (2) is never passed by more than 1e-12, and part (3) is
  an equality to 1e-12.
- **S2. The Hessian.** 1 000 random fits (`outer` in [0.2, 4], target in [−3, 3]). The
  largest eigenvalue of the Hessian, by central differences of step 1e-4, equals
  `outer² + inner²` to a relative gap of 1e-5.
- **Control.** At a point that is not a fit (`inner` moved so that
  `target − outer × inner = 0.5`), with the same four weights, the formula of part (1)
  misses the cost by more than 1e-3.
