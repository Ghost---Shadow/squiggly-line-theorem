# SwiGLU against ReLU: what a product costs, and where the trade turns

**Proofs:** [`SwiGLUTrade.lean`](../../lean/SquigglyLine/Connections/SwiGLUTrade.lean). It builds on
[`swiglu.md`](swiglu.md) and [`SwiGLU.lean`](../../lean/SquigglyLine/Connections/SwiGLU.lean) (the gated unit, the swish, the
slope of a product). The plan is G1 and G4 of [the proposal of 1 Dec 2026](../../book/proposals/proposal-20261201.md).
Written on 2 Dec 2026, steps 1 and 2 of the order of work (plain English, then Lean). No experiment and no chapter yet.

Each statement is marked:

- **proved**: checked by Lean in the file above, no `sorry`, only the three standard axioms;
- **argued**: a reason in words, not checked by Lean;
- **open**: not shown, and not argued either.

## The three layers

All three read an input vector `x` of `d` numbers and give one number. Each has a bias on every readout and one bias
on the output. (`GET_READOUT` of `SwiGLU.lean` is the readout `weights . x`.)

- **ReLU layer**, `m` units: `output_bias + sum_j gain_j * relu(weights_j . x + bias_j)`.
  Parameters: `m * (d + 2) + 1` (`d` weights, a bias and a gain per unit, one output bias).
- **Gated layer** with gate function `phi`, `m` units:
  `output_bias + sum_j gain_j * phi(gate_weights_j . x + gate_bias_j) * (value_weights_j . x + value_bias_j)`.
  Parameters: `m * (2 * d + 3) + 1`. The **bilinear layer** is `phi(z) = z`. The **SwiGLU layer** is
  `phi(z) = swish(z) = z * sigmoid(z)`.

I count the gain as a parameter in the gated layer although a scalar output makes it redundant with the value weights
(this follows the three matrices of the usual layer). Dropping it changes `2 * d + 3` to `2 * d + 2` and nothing else.

**One squiggle** is one crossing of a level. A model *makes `k` squiggles* along increasing inputs `c_0 < c_1 < ...` if it is
below the level at `c_0`, above at `c_1`, below at `c_2` and so on up to `c_k`: it has to cross the level between every
two neighbours, so `k` times. This is the measure the existing depth separation uses (`one_unit_per_crossing_less_one`).
A *line* in the input space is `start + t * direction`; "along a line" means the layer as a function of the one number `t`.

## Part 1 (G1): the number of ReLU units that `x * y` needs

### Statement (**proved**, with the class and the norm stated)

**Class.** A ReLU layer with *one hidden layer* of `m` units: any real weights, biases and gains, and an output bias, on
`d >= 2` inputs. Not deeper networks (see "What is not shown").

**Norm.** The largest error over the box `|x_k| <= R` for every entry `k`. It is the sup norm; the proof uses only the points of
the box with `x_i = x_j = t` and all other entries zero.

**Theorem.** If for every input in the box `|layer(x) - x_i * x_j| <= eps` (`i` and `j` two different positions), then

    R^2  <=  8 * eps * (m + 1)^2.

Read it as `m + 1 >= R / sqrt(8 * eps)`: the units grow like one over the square root of the error, for a fixed box. So no
number of units makes the error zero (`eps = 0` forces `R = 0`), and for every `N` there is an error under which more than
`N` units are needed (`units_needed_are_unbounded_as_the_error_falls`).

**Why.**

1. *Restrict to a line.* Put `x_i = x_j = t` and every other entry 0, for `t` in `[0, R]`. Then `x_i * x_j = t^2`, and unit
   `j` reads `s_j * t + c_j` with `s_j = w_i + w_j` and `c_j` its bias. So the layer along this line is
   `output_bias + sum_j gain_j * relu(s_j * t + c_j)`: a one-hidden-layer network of one variable with the same `m` units. This
   is the same shape as `EVALUATE_SHALLOW_NETWORK` of the depth separation, plus a constant.
2. *Some stretch has no kink.* A unit with `s_j != 0` has one kink at `t = -c_j / s_j`; a unit with `s_j = 0` has none.
   Cut `[0, R]` into `m + 1` equal stretches of length `h = R / (m + 1)`. If every stretch held a kink strictly inside it,
   choose a unit with its kink in each stretch. Two stretches share no inside point, and a unit has one kink, so
   the `m + 1` choices are different units: `m + 1 <= m`, false. So some stretch has no kink strictly inside.
   (This is the counting of `one_unit_per_turn`, with stretches in place of turns.)
3. *There the network is a straight line.* A ReLU unit whose kink is not inside a stretch is a line on it
   (`relu_unit_is_straight_away_from_its_kink`), and a sum of lines and a constant is a line. So on that stretch
   `[a, b]`, `b - a = h`, the layer equals `slope * t + intercept`.
4. *A parabola is not a line.* Let `mid = (a + b) / 2`. For any line `L`, `L(a) + L(b) - 2 L(mid) = 0`. For `t^2` the same
   combination is `a^2 + b^2 - 2 mid^2 = (b - a)^2 / 2 = h^2 / 2`. Each of the three values of the layer is within `eps` of
   `t^2` (the three points are in the box), so
   `h^2 / 2 = |(a^2 + b^2 - 2 mid^2) - (layer(a) + layer(b) - 2 layer(mid))| <= 4 * eps`.
   So `h^2 <= 8 * eps`, and `h = R / (m + 1)` gives the statement.

**The constant is the right one for this argument.** The best straight line to `t^2` on a stretch of length `h` is off by
exactly `h^2 / 8` somewhere (the Chebyshev error `f'' * h^2 / 16` with `f'' = 2`), so `h^2 <= 8 * eps` cannot be improved by a
better choice of three points. Whether `m + 1 ~ R / sqrt(8 * eps)` units are also *enough* for `x * y` is **open** here (it needs
`x * y = ((x + y)^2 - (x - y)^2) / 4` and a piecewise-linear interpolation of the square with error `h^2 / 8`; the existing
`relu_network_close` only gives an error of order `1 / m`, not `1 / m^2`).

**The proposal's statement.** The proposal says "a ReLU layer with `k` units makes at most `k + 1` pieces in one input, so
approximating `x * y` needs a number of units that grows as `eps` falls". That is right for a layer with one hidden layer and it
is what is proved, with the rate `1 / sqrt(eps)`. It needs the hypothesis of one hidden layer: a deep ReLU network can square a
number to error `eps` with about `log(1 / eps)` units (Yarotsky 2017, **recalled**, not checked), by the folds of
the tent chapter. So "the number of ReLU units grows as `eps` falls" is false for deep ReLU networks in the form `1 / sqrt(eps)`.

## Part 2 (G4 step 1): the most squiggles per parameter

I use the same three layers. "Along a line" is as above.

### ReLU: at most `m + 1` squiggles (**proved**), and `m` are reached (**proved**, see below)

A ReLU layer with `m` units, along any line, is the network of Part 1 step 1 (one variable, `m` units, plus a constant). By
`one_unit_per_crossing_less_one`, if it makes `k` squiggles it has at least `k - 1` units. So `k <= m + 1`. In parameters,
`(k - 1) * (d + 2) + 1 <= p`: at best about `1 / (d + 2)` squiggle per parameter.
The gap of one at the top: the bound `k <= m + 1` is reached from `m = 3` on and not for `m = 1, 2` (by a count of slopes, **argued**
and not in Lean); what is proved in Lean is that `m` units make `m` squiggles (a saw of `m` ramps).

### Bilinear: at most 2 squiggles, for every number of parameters (**proved**)

Along a line `x = start + t * direction` every readout is `alpha * t + beta`. So one gated unit with `phi(z) = z` is a product of
two such, a polynomial of degree at most 2 in `t`, and a sum of polynomials of degree at most 2 is one too. So the whole
bilinear layer along the line is `A t^2 + B t + C`, whatever `m` and `d` are.

A quadratic makes at most 2 squiggles. Suppose it were below the level at `c_0`, above at `c_1`, below at `c_2`, above at `c_3`.
For `h(t) = A t^2 + B t + C` the slope between two points `p < q` is `A (p + q) + B`. It is positive between `c_0` and `c_1`, negative
between `c_1` and `c_2` and positive between `c_2` and `c_3`. Comparing the first two, `A (c_2 - c_0) < 0`, so `A < 0`. Comparing
the last two, `A (c_3 - c_1) > 0`, so `A > 0`. Contradiction.

**So the proposal's guess dies for the bilinear layer.** The proposal says a gated layer makes more squiggles per parameter
"because a product of two linear maps in the input has up to twice the degree of one". The degree is 2 and it stays 2 when
units are added: summing quadratics gives a quadratic. The count is bounded by 2 for any `p`, so squiggles per parameter goes
to 0 as `p` grows, where ReLU's stays near `1 / (d + 2)`. The plain bilinear layer is therefore **worse** than the ReLU layer on
any target that needs 3 or more squiggles.

### SwiGLU: at least what a ReLU layer makes, unit for unit (**proved**); at most, **open**

*Lower bound.* The swish is a ReLU with the corner rounded, and the rounding shrinks when the argument is scaled up. For every `z`,
`|swish(z) - max z 0| = |z| / (1 + e^|z|) < 1` (since `1 + e^w > w` for `w >= 0`). So for a scale `alpha > 0`,
`|swish(alpha z) / alpha - max z 0| <= 1 / alpha`, for every `z`: the scaling `swish(alpha z) = alpha * swish_{1/alpha-corner}(z)`.
Now take a ReLU layer with units `(w_j, c_j, g_j)` and output bias `o`. The SwiGLU layer with gate weights `alpha * w_j`, gate bias
`alpha * c_j`, value weights all 0, value bias `1 / alpha`, the same gains `g_j` and the same output bias has unit `j` equal to
`g_j * swish(alpha * z_j) / alpha`, within `|g_j| / alpha` of the ReLU unit, at every input. So the two layers differ by at most
`(sum |g_j|) / alpha` everywhere (`swiglu_layer_follows_relu_layer`). The value readout does not
need to be non-constant for this, so it uses the gating only as a bias.
If the ReLU layer makes `k` squiggles along a line, it is at a positive distance from the level at each of the `k + 1` checkpoints
(finitely many strict inequalities), so for `alpha` large the SwiGLU layer, with the same `m`, makes the same `k` squiggles
(`swiglu_layer_makes_the_squiggles_of_a_relu_layer`).

*What this says and does not say.* A SwiGLU layer with `m` units makes at least as many squiggles as a ReLU layer with `m` units. But
its parameters are `m * (2 d + 3) + 1`, more than ReLU's `m * (d + 2) + 1`: for the same `p` it has fewer units, about
`(d + 2) / (2 d + 3)` of them (between 1/2 and 2/3 of them for `d >= 1`; for `d = 2`, 4/7). So what is proved gives SwiGLU fewer
squiggles per parameter than ReLU, not more.

*Upper bound.* I do not have an upper bound on the squiggles of a SwiGLU layer in `p`. The unit along a line is
`swish(alpha t + beta) * (gamma t + delta)`, an exponential-type function, and a sum of `m` of them has no zero count that I can
prove short of the general theory of such functions (a bound that is exponential in `m` is what the general theory gives).
It is **open** whether a SwiGLU unit can make more squiggles than a ReLU unit by using both factors at once.
So **the guess "a gated layer makes more squiggles per parameter" is dead for the bilinear layer and untested for the SwiGLU
layer**, and what the proposal's stop rule would say about the SwiGLU layer waits on that upper bound or on the run.

## Part 3 (G4 step 2): the fewest parameters for a target with `k` squiggles

A *target with `k` squiggles and margin `margin`* is a function that, at `k + 1` increasing inputs, is `margin` below the level
at the even ones and `margin` above at the odd ones. A layer that is within less than `margin` of the target at those inputs
makes the same `k` squiggles (`following_a_target_makes_its_squiggles`). The example is the tent zigzag of the depth chapter:
`APPLY_TENT^[n]`, which is 0 at even and 1 at odd points of the grid `i / 2^n`, so with level 1/2 and margin 1/2 it has `2^n` squiggles.

| Layer | At least | At most |
|---|---|---|
| ReLU | `(k - 1) * (d + 2) + 1` parameters (**proved**) | `k * (d + 2) + 1` (**proved**, the saw of `k` ramps) |
| Bilinear | no number of parameters, if `k >= 3` (**proved**) | |
| SwiGLU | **open** | `k * (2 d + 3) + 1`, to any error above 0 (**proved**, from the saw and Part 2) |

For the tent zigzag with `n` layers: `k = 2^n`, so a ReLU layer within 1/2 on the grid needs at least `2^n - 1` units, and
`(2^n - 1) * (d + 2) + 1` parameters; a bilinear layer cannot do it for `n >= 2`; a SwiGLU layer does it with `2^n` units.
That is the same count as ReLU (`2^n` units for both), and a larger parameter count for SwiGLU by the factor `(2 d + 3) / (d + 2)`.

**Parity.** I do not state a parity version for `m` bits. A line through the cube of bit strings flips one bit at a time, and
the parity along it makes one squiggle per flip: along a walk of `m` flips that is `m` squiggles. That is Part 3 with `k = m`,
but the line has to pass through the points of the cube, which are not on a straight line in the input space, so the
squiggle argument does not apply to it as it stands. What ParityZigzag proves is for the zigzag of the tent. So the proposal's
"parity of `m` bits" prediction is **open** here.

## Part 4 (G4 step 3): the sandwich side by side, and where the trade turns

The sandwich (chapter 28): for a model of slope at most `K`, the vertical error is at most `sqrt(1 + K^2)` times the nearest
distance.

**Slopes** (the box `|x_k| <= R`, distance the sup norm).

- ReLU layer: slope at most `K_relu = sum_j |g_j| * ||w_j||_1`, whatever `R` is (**proved**: a ReLU has slope at most 1, a readout
  changes by at most `||w||_1 * ||change||_inf`). This is global.
- SwiGLU layer on the box, when every gate readout and every value readout stays within `R` on the box:
  `K_swiglu(R) = R * sum_j |g_j| * (11/10 * ||gate_weights_j||_1 + ||value_weights_j||_1)` (**proved**, from
  `swiglu_unit_changes_by_at_most_its_slope_in_each_factor`). It grows in proportion to `R`.

**The sandwich on a box.** The sandwich of the Theorem folder needs the slope bound everywhere. A SwiGLU layer is steep only
on a box, so I prove the same sandwich with the data point and the line both restricted to the box: for a model of slope at
most `K` on the box and a data point whose input is in the box,
`vertical_error <= sqrt(1 + K^2) * nearest_distance_to_the_line_over_the_box` (**proved**, same proof as the global one).
The nearest distance is taken to the part of the line above the box; a point of the line outside the box is not counted.

**Where the trade turns.** Suppose the SwiGLU layer reaches the nearest distance `delta_swiglu` and the ReLU layer
`delta_relu`, with `delta_swiglu = ratio * delta_relu`. The ratio is the advantage that the squiggles buy; Parts 2 and 3
do not give a value for it, so it is a **parameter**. The sandwiches give the vertical-error bounds
`sqrt(1 + (c R)^2) * delta_swiglu` and `sqrt(1 + K_relu^2) * delta_relu`, with `c = K_swiglu(R) / R`. The first is the smaller one
exactly when

    R  <  R_turn  =  sqrt((1 + K_relu^2) / ratio^2  -  1) / c        (when ratio < 1 is a gain).

So below `R_turn` the SwiGLU bound is the better one, and above it the ReLU bound (**proved**,
`swiglu_bound_is_smaller_exactly_below_the_turning_size`, an algebra statement about the two bounds, with no claim about the
real layers beyond the two slope bounds and the box sandwich). With `ratio = 1` (no advantage) it turns at `R = K_relu / c`, the
size where the SwiGLU slope bound passes the ReLU one. With `ratio < 1`, `R_turn` is larger, and it grows like `1 / ratio`.

For `x * y` itself the trade does not turn: one bilinear unit (with 1 in the gate and 1 in the value) is exact on every box, so the
nearest distance and the vertical error are 0, and a ReLU layer has error at least `R^2 / (8 (m + 1)^2)`. At equal parameter
count, the gated layer with `m_gated` units has `m_gated * (2 d + 3) + 1` parameters, which for `m_gated = 1` is
`2 d + 4`, and a ReLU layer with that many parameters or fewer has fewer than `(2 d + 3) / (d + 2) + 1 <= 3` units...
the statement is `product_needs_more_relu_units_than_one_gated_unit_below_this_error` in the Lean file, **proved**.

## What is not shown

- **Deep ReLU networks.** Parts 1 to 3 are about one hidden layer. A deep ReLU network squares a number with about `log(1 / eps)`
  units and makes `2^depth` squiggles with `2 * depth` units (the tent chapter), so the lower bounds do not apply to it.
  Comparing a deep ReLU network with a SwiGLU layer is **open**.
- **The upper bound on the squiggles of a SwiGLU layer**, and so whether SwiGLU makes more squiggles per parameter than ReLU
  (the proposal's guess, which survives only for the swish gate). **Open.**
- **That `m + 1 ~ R / sqrt(8 eps)` units are enough** for `x * y` in one hidden layer. **Open** (the lower bound only).
- **Parity of `m` bits.** The prediction of the proposal. **Open** (see Part 3).
- **Anything about training**: whether gradient descent finds the product unit, or the saw. **Open**.
- **That the value `ratio` is below 1** for any real target. The turning size is a formula in `ratio`.
- **Any claim about language models.**
