# The rate of one recurrent weight: predictions, written before the run (23 Dec 2026)

One weight, one input of 1 at the start, `step_count` multiplications, target weight 1.2, half the
squared error, gradient descent from the target weight times 1.000001, 200 steps. The ceiling is
`2 / (step_count × 1.2^(step_count − 1))²`. Step counts 5, 10, 20, 40.

1. At 0.9 of the ceiling the distance to the target after 200 steps is below the distance at the
   start, at every step count.
2. At 1.1 of the ceiling the distance after 200 steps is above 100 times the distance at the start,
   at every step count.
3. The forget bias: at rate 1.9, from the target bias plus 0.01, the distance after 200 steps is not
   above the distance at the start, for gates 0.5, 0.9 and 0.99 and the same step counts.
