# Follow-up predictions for the edge of stability, written before the run

Written on 22 Dec 2026, after the first run and before any of the checks below was run.
The first file, [`PREDICTIONS-edge-of-stability.md`](PREDICTIONS-edge-of-stability.md), and
its verdicts stand. This file is not edited after the run. The checks are new sections of
[`edge_of_stability.ipynb`](edge_of_stability.ipynb). All runs use 64-bit floats. Random
draws use the seed 0; the other runs are deterministic. One seed.

## Momentum: checks of theorems

The step is `now, before = turn × now − momentum × before, now`, with
`turn = 1 + momentum − rate` and `rate = lr × strength`. The momentum is `beta` below.

- **M0. The flipping state at the edge** (`momentum_moves_the_edge_of_stability`). For
  beta 0, 0.5, 0.9, 0.99 and `rate = 2 × (1 + beta)`, the state `(1, −1)` has the size of
  `now` equal to 1 for 100 steps, to 1e-10. Control: at 1.01 times that rate the same
  claim fails.
- **M1. Over the edge a factor repeats**
  (`over_the_momentum_edge_a_flipping_error_grows_by_the_same_factor_at_every_step`). For
  beta 0, 0.5, 0.9, 0.99 and rate 1.001, 1.01, 1.1, 1.5 times `2 × (1 + beta)`, from
  `(factor × a, a)` with `a = 0.001` and `factor` the lower root of
  `z² = turn × z − beta`: `factor < −1`, and `now / before` equals `factor` to a relative
  gap of 1e-9 at each of 30 steps. Control: at 0.9 times the edge, for the same four
  momenta, the state `(1, −1)` is smaller after 200 steps than at the start (it does not
  grow).
- **M2. The stability map** (`under_the_momentum_edge_every_real_growth_factor_is_between_minus_one_and_one`,
  and the claim that is only argued: every state shrinks under the edge). Grid of 100
  momenta from 0 to 0.99 and 210 rates from 0.02 to 4.2, without the points within 0.02 of
  the line `rate = 2 × (1 + beta)`. From the state `(1, 0)`, 4 000 steps, the state scaled
  back to size one after each step. The per-step factor is the exponential of the mean log
  growth over the last 2 000 steps. **Prediction:** (a) every point under the line has a
  factor below 1, (b) every point over the line has a factor above 1, (c) every point with
  `4 × beta − turn² > 0.01` has a factor within 0.01 of `sqrt(beta)`. Also (d) at every
  grid point under the line, every real root of `z² = turn × z − beta` is strictly between
  −1 and 1. Control: the line without momentum, `rate = 2`, puts at least one point on the
  wrong side.
- **M3. The energy** (`a_step_with_momentum_multiplies_the_energy_by_the_momentum`). For
  10 000 draws (beta uniform in [0, 1.2], rate in [0, 5], `now` and `before` in [−3, 3])
  the energy `now² − turn × now × before + beta × before²` after a step is beta times the
  energy before, to 1e-10 of `(1 + |turn| + beta)` times the sum of the squared sizes of
  the two states; and `4 × beta × energy` equals the square plus `(4 × beta − turn²) × now²`
  to the same tolerance. Control: the form `now² + beta × before²` misses the first equality
  by more than 1e-3 on at least one draw.

## Claims the page argued or left without a theorem

Each is a hypothesis with a threshold. `held` or `failed` is computed.

- **Q1. The sharpness at a fit of the product model is `outer² + inner²`.** 1 000 random
  fits (`outer` in [0.2, 4], label in [−3, 3], `inner = label / outer`). The largest
  eigenvalue of the Hessian of the loss, computed by automatic differentiation, equals the
  strength to a relative gap of 1e-9. Control: with `inner` moved so that the miss is 0.5,
  at least one of them differs by more than 1e-3.
- **Q2. A linear model's sharpness does not change.** A linear model with 3 weights on 10
  random points, mean squared loss: the largest eigenvalue of the Hessian at 100 random
  weight vectors differs from that at zero by at most 1e-9 relative. Control: the same
  measurement on the product model (label 1) differs by more than 1e-3.
- **Q3. In the product model a fit holds only under the edge.** `lr = 0.2`, label 1. 100
  fits with strength from 3 to 30 (none within 0.1 of the edge 10), each started with the
  product moved to `1 − 1e-6`, 100 000 steps. Under the edge the end strength is within
  1e-3 of the start; over the edge it differs by more than 0.05. Control: the same rule
  with the line at 12.5 (`2.5 / lr`) is wrong for at least one fit.
- **Q4. Past the edge a small miss flips and grows.** The fits of Q3 over the edge, miss
  set to 1e-6 by moving the product: one step gives a new miss divided by the old within
  1e-3 of `1 − lr × strength`, and below −1.
- **Q5. With a label of zero, runs between `2 / strength` and `4 / strength` converge and
  runs above diverge.** `lr = 0.2`, start output 0.01, 200 starts with `lr × strength` from
  2.05 to 3.95 and 200 from 4.2 to 8, 100 000 steps. **Prediction:** every one of the first
  ends with a miss below 1e-8 and `lr × strength` below 2; every one of the second passes
  1e6 in size. Control: the convergence claim applied to the second group fails.
- **Q6. From a small balanced start the strength rises to `2 × label` and no further,
  while `lr × label` is at most one half.** Labels 0.5, 1, 2, 4, 8, `2 × lr × label` of 0.1,
  0.5, 0.9, 1.0, start `outer = inner = 0.05`, 100 000 steps. The strength never falls (by
  more than 1e-12), never passes `2 × label + 1e-9`, and ends within 1e-6 of it. Control:
  with `2 × lr × label = 1.5` the strength passes `2 × label + 1e-9` for at least one label.
- **Q7. The cycle of period two has a closed form.** With balanced weights and
  `lr × label > 1` the step swaps the two weights
  `a = (sqrt(label + 3 / lr) − sqrt(label − 1 / lr)) / 2` and
  `b = (sqrt(label + 3 / lr) + sqrt(label − 1 / lr)) / 2`. **Prediction:** (a) for labels 1
  and 5.5 and 50 values of `lr × label` from 1.01 to 3, one step from `a` lands on `b` and
  one from `b` on `a`, to 1e-9 relative; (b) for labels 1 and 5.5 and 20 values of
  `lr × label` from 1.01 to 1.2, the run from `outer = inner = sqrt(label) / 2` ends on
  these two weights, to 1e-9, after 100 000 steps. Control: at `lr × label = 0.9` the same
  run ends on one weight, `sqrt(label)`.
- **Q8. Multiplying all weights of a network by one number is a change of the learning
  rate.** A tanh network 1, 8, 1 on 10 points written as `theta = c × phi`, for `c` of 0.5,
  2 and 3: 200 steps of gradient descent on `phi` with rate `lr` give the same `theta` as
  200 steps on `theta` with rate `lr × c²`, to 1e-9 relative. Control: with rate `lr × c`
  they differ by more than 1e-6.
