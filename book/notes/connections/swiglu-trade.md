# SwiGLU against ReLU: what a product costs, and where the trade turns

**Proofs:** [`SwiGLUTrade.lean`](../../../lean/SquigglyLine/Connections/SwiGLUTrade.lean). It builds on
[`swiglu.md`](swiglu.md) and [`SwiGLU.lean`](../../../lean/SquigglyLine/Connections/SwiGLU.lean) (the gated unit, the swish, the
slope of a product). The plan is G1 and G4 of [the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md).
Written on 2 Dec 2026, steps 1 and 2 of the order of work (plain English, then Lean). No experiment and no chapter yet.

Each statement is marked:

- **proved**: checked by Lean in the file above, no `sorry`, only the three standard axioms;
- **argued**: a reason in words, not checked by Lean;
- **open**: not shown, and not argued either.

## The three layers

All three read an input vector `x` of `d` numbers and give one number. Each readout has a bias, and the output has a bias.
(`GET_READOUT` of `SwiGLU.lean` is the readout `weights . x`.)

- **ReLU layer**, `m` units (`GET_RELU_LAYER`): `output_bias + sum_j gain_j * relu(weights_j . x + bias_j)`.
  Parameters: `m * (d + 2) + 1` (`d` weights, a bias and a gain per unit, one output bias).
- **Gated layer** with gate function `phi`, `m` units (`GET_GATED_LAYER`):
  `output_bias + sum_j gain_j * phi(gate_weights_j . x + gate_bias_j) * (value_weights_j . x + value_bias_j)`.
  Parameters: `m * (2 * d + 3) + 1`. The **bilinear layer** is `phi(z) = z`. The **SwiGLU layer** is
  `phi(z) = swish(z) = z * sigmoid(z)`.

I count the gain as a parameter in the gated layer although a scalar output makes it redundant with the value weights (this
follows the three matrices of the usual layer). Dropping it changes `2 * d + 3` to `2 * d + 2` and nothing else.

**One squiggle** is one crossing of a level. A model *makes `k` squiggles* along increasing inputs `c_0 < c_1 < ...` if it is
below the level at `c_0`, above at `c_1`, below at `c_2` and so on up to `c_k`: it has to cross the level between every two
neighbours, so `k` times (`MAKES_SQUIGGLES`). This is the measure the depth separation already uses
(`one_unit_per_crossing_less_one`). "Along a line" means: the layer at `start + t * direction`, as a function of the one number
`t` (`GET_POINT_ON_LINE`).

## Part 1 (G1): the number of ReLU units that `x * y` needs

### Statement (**proved**, with the class and the norm stated)

**Class.** A ReLU layer with *one hidden layer* of `m` units: any real weights, biases and gains, and an output bias, on
`d` inputs, two of which (`i` and `j`, different) are multiplied. Not deeper networks (see "What is not shown").

**Norm.** The largest error over the box where every entry is within `R` of zero (the sup norm over the box). The proof uses only
the points with `x_i = x_j = t` and every other entry 0, `0 <= t <= R`.

**Theorem** (`relu_layer_needs_more_units_as_the_error_falls`). If for every input in the box
`|layer(x) - x_i * x_j| <= eps`, then

    R^2  <=  8 * eps * (m + 1)^2.

Read it as `m + 1 >= R / sqrt(8 * eps)`: for a fixed box the units grow like one over the square root of the error.
Consequences, **proved**: no layer is exactly the product on a box of any size (`relu_layer_is_never_exactly_a_product`), and for
every `N` there is an error under which more than `N` units are needed
(`units_needed_are_unbounded_as_the_error_falls`).

**Why.**

1. *Restrict to a line.* Put `x_i = x_j = t` and every other entry 0. Then `x_i * x_j = t^2`, and unit `j` reads
   `s_j * t + c_j` with `s_j = w_i + w_j` and `c_j` its bias. So the layer along this line is
   `output_bias + sum_j gain_j * relu(s_j * t + c_j)`: a one-hidden-layer network of one variable with the same `m` units
   (`relu_layer_along_a_line_is_a_shallow_network`; it is `EVALUATE_SHALLOW_NETWORK` of the depth separation plus a constant).
2. *Some stretch has no kink.* A unit with `s_j != 0` has one kink at `t = -c_j / s_j`; a unit with `s_j = 0` has none.
   Cut `[0, R]` into `m + 1` equal stretches of length `h = R / (m + 1)`. If every stretch held a kink strictly inside it,
   choose a unit with its kink in each stretch. Two stretches share no inside point, and a unit has one kink, so the `m + 1`
   choices are different units: `m + 1 <= m`, false (`some_stretch_of_an_even_cut_has_no_kink`; the counting of
   `one_unit_per_turn`, with stretches in place of turns).
3. *There the network is a straight line.* A ReLU unit whose kink is not inside a stretch is a line on it
   (`relu_unit_is_straight_away_from_its_kink`), and a sum of lines and a constant is a line
   (`network_with_no_kink_inside_is_a_straight_line`). So on that stretch `[a, b]`, `b - a = h`, the layer equals
   `slope * t + intercept`.
4. *A parabola is not a line.* Let `mid = (a + b) / 2`. For any line `L`, `L(a) + L(b) - 2 L(mid) = 0`. For `t^2` the same
   combination is `a^2 + b^2 - 2 mid^2 = (b - a)^2 / 2 = h^2 / 2`. Each of the three values of the layer is within `eps` of
   `t^2` (the three points are in the box), so
   `h^2 / 2 = |(a^2 + b^2 - 2 mid^2) - (layer(a) + layer(b) - 2 layer(mid))| <= 4 * eps`.
   So `h^2 <= 8 * eps`, and `h = R / (m + 1)` gives the statement.

**The constant for this argument is the right one** (**argued**, standard). The best straight line to `t^2` on a stretch of
length `h` is off by exactly `h^2 / 8` somewhere (the Chebyshev error `f'' * h^2 / 16` with `f'' = 2`), so three points cannot
give more than `h^2 <= 8 * eps`. Whether `m + 1 ~ R / sqrt(8 * eps)` units are also *enough* for `x * y` is **open** here: it needs
`x * y = ((x + y)^2 - (x - y)^2) / 4` and a piecewise-linear interpolation of the square with error `h^2 / 8`; the existing
`relu_network_close` gives an error of order `1 / m`, not `1 / m^2`.

**The proposal's statement.** The proposal says "a ReLU layer with `k` units makes at most `k + 1` pieces in one input, so
approximating `x * y` needs a number of units that grows as `eps` falls". That is right for a layer with one hidden layer and it
is what is proved, with the rate `1 / sqrt(eps)`. It needs that hypothesis: a deep ReLU network can square a number to error
`eps` with about `log(1 / eps)` units (Yarotsky 2017, **recalled**, not checked), by the folds of the tent chapter. So for deep ReLU
networks the units do not grow like `1 / sqrt(eps)`, and the statement of the proposal is false without "one hidden layer".

## Part 2 (G4 step 1): the most squiggles per parameter

### ReLU: at most `m + 1` squiggles (**proved**), and `m` are reached (**proved**)

A ReLU layer with `m` units, along any line, is the network of Part 1 step 1. By `one_unit_per_crossing_less_one`, if it makes
`k` squiggles it has at least `k - 1` units (`relu_layer_makes_at_most_unit_count_plus_one_squiggles`). In parameters,
`(k - 1) * (d + 2) + 1 <= p` (`relu_layer_squiggles_need_parameters`): at best about `1 / (d + 2)` squiggle per parameter.

`m` units make `m` squiggles. The saw `relu(s t) - 2 relu(s t - 1) + 2 relu(s t - 2) - ...` (gains `1, -2, 2, -2, ...`, kinks at
`t = 0, 1/s, 2/s, ...`) takes the values `0, 1, 0, 1, ...` at the points `i / s`; the partial sums of the gains are `1, -1, 1, ...`
and the value at `i` is the sum of gains times `(i - j)` over `j < i`, by induction
(`saw_gains_add_up_to_plus_or_minus_one`, `saw_alternates_between_zero_and_one`, `saw_layer_makes_unit_count_squiggles`).
So the most squiggles that `m` units make is `m` or `m + 1`. That the upper bound `m + 1` itself is reached only from `m = 3` on, not for `m = 1, 2`, is
**argued** by a count of slopes (a ReLU unit changes the slope on one side of its kink only, and with two units three pieces of
alternating slope sign are impossible); it is not in Lean.

### Bilinear: at most 2 squiggles, for every number of parameters (**proved**)

Along a line every readout is `alpha * t + beta`. One unit of the plain gate is a product of two such, a polynomial of degree at
most 2 in `t`, and a sum of such is one too. So the whole bilinear layer along the line is `A t^2 + B t + C`, whatever `m` and `d` are
(`bilinear_layer_along_a_line_is_a_quadratic`).

A quadratic makes at most 2 squiggles (`quadratic_makes_at_most_two_squiggles`). Suppose it were below the level at `c_0`, above at
`c_1`, below at `c_2`, above at `c_3`. For `h(t) = A t^2 + B t + C` the slope between two points `p < q` is `A (p + q) + B`. It is
positive between `c_0` and `c_1`, negative between `c_1` and `c_2` and positive between `c_2` and `c_3`. Comparing the first two,
`A (c_2 - c_0) < 0`, so `A < 0`. Comparing the last two, `A (c_3 - c_1) > 0`, so `A > 0`. Contradiction
(`bilinear_layer_makes_at_most_two_squiggles`).

**So the proposal's guess dies for the bilinear layer.** The proposal says a gated layer makes more squiggles per parameter
"because a product of two linear maps in the input has up to twice the degree of one". The degree is 2 and it stays 2 when units
are added: a sum of quadratics is a quadratic. The count is bounded by 2 for any `p`, so squiggles per parameter goes to 0 as `p` grows,
where ReLU's stays near `1 / (d + 2)`. The plain bilinear layer is **worse** than the ReLU layer on any target that needs 3 or
more squiggles.

### SwiGLU: at least what a ReLU layer makes, unit for unit (**proved**); at most, **open**

*Lower bound.* The swish is a ReLU with the corner rounded, and the rounding shrinks when the argument is scaled up. For every `z`,
`|swish(z) - max z 0| = |z| / (1 + e^|z|) < 1`, since `e^w >= w + 1` (`swish_is_within_one_of_relu`). So for a scale `s > 0`,
`|swish(s z) / s - max z 0| <= 1 / s` for every `z` (`scaled_swish_is_within_one_over_scale_of_relu`). Now take a ReLU layer with
units `(w_j, c_j, g_j)` and output bias `o`. The SwiGLU layer with gate weights `s * w_j`, gate bias `s * c_j`, value weights all 0,
value bias `1 / s`, the same gains and output bias, has unit `j` equal to `g_j * swish(s * z_j) / s`, within `|g_j| / s` of the ReLU
unit at every input. So the two layers differ by at most `(sum |g_j|) / s` everywhere (`swiglu_layer_follows_relu_layer`). The value
readout is a constant here: the gating is used only for the swish.
If the ReLU layer makes `k` squiggles along a line, it is at a positive distance from the level at each of the `k + 1` checkpoints
(finitely many strict inequalities, `squiggles_survive_a_small_change`), so for `s` large the SwiGLU layer, with the same `m`, makes the
same `k` squiggles (`swiglu_layer_makes_the_squiggles_of_a_relu_layer`).

*What this says and does not say.* A SwiGLU layer with `m` units makes at least as many squiggles as a ReLU layer with `m` units. Its
parameters are `m * (2 d + 3) + 1`, more than ReLU's `m * (d + 2) + 1`: at the same `p` it has fewer units, about `(d + 2) / (2 d + 3)` of
them (4/7 for `d = 2`, tending to 1/2). **Correction of 2 Dec 2026.** An earlier version of this page said that what is proved gives SwiGLU fewer
squiggles per parameter than ReLU. That was wrong, or at least unsupported: a lower bound cannot show it, because it says nothing about how many
squiggles a SwiGLU layer can make above the ReLU count. What is proved is only that a SwiGLU layer makes at least the squiggles of a ReLU layer with
the same units. Whether SwiGLU makes more or fewer squiggles per parameter is **measured, not proved**, and the measurement is mixed
(`experiments/connections/swiglu_trade.ipynb`, a search, so it gives upper limits on what is needed and no lower bounds): one swish unit
`swish(t) * (t - 2)` with 8 parameters at `d = 2` makes 3 squiggles, where a ReLU layer needs at least `(3 - 1) * (2 + 2) + 1 = 9` (Lean); for the
tent zigzag the fewest parameters found are 8 (SwiGLU) against 9 (ReLU) for `k = 2`, 15 against 13 for `k = 4`, and 29 against 29 for `k = 8`.

*Upper bound.* I have no upper bound on the squiggles of a SwiGLU layer in `p`. The unit along a line is
`swish(alpha t + beta) * (gamma t + delta)`, an exponential-type function, and a sum of `m` of them has no zero count that I can prove
short of the general theory of such functions (which gives a bound that is exponential in `m`). It is **open** whether a SwiGLU unit
can make more squiggles than a ReLU unit by using both factors at once. So **the guess "a gated layer makes more squiggles per
parameter" is dead for the bilinear layer and not proved either way for the SwiGLU layer** (the notebook measured it, and the result is mixed, see the correction above); the stop rule of the proposal for the SwiGLU layer
waits on that upper bound.

## Part 3 (G4 step 2): the fewest parameters for a target with `k` squiggles

A target with `k` squiggles is a function that makes them (`MAKES_SQUIGGLES`) with a margin: it is `margin` below the level at the even
checkpoints and `margin` above at the odd ones. A layer that is within less than `margin` of it at the checkpoints makes the same `k`
squiggles (`following_a_target_makes_its_squiggles`). The example is the tent zigzag of the depth chapter: `APPLY_TENT^[n]` is 0 at
even and 1 at odd points of the grid `i / 2^n`, so with level 1/2 and margin 1/2 it has `2^n` squiggles
(`tent_zigzag_makes_two_to_the_layers_squiggles`, `following_the_tent_zigzag_makes_its_squiggles`).

| Layer | At least | At most |
|---|---|---|
| ReLU | `(k - 1) * (d + 2) + 1` parameters (**proved**, `relu_layer_following_the_tent_zigzag_needs_these_parameters` for the tent) | `k * (d + 2) + 1` (**proved**, `relu_layer_makes_squiggles_with_one_per_unit`) |
| Bilinear | no number of parameters, for `k >= 3` (**proved**, `bilinear_layer_cannot_follow_a_tent_zigzag_of_two_layers`) | |
| SwiGLU | **open** | `k * (2 d + 3) + 1` (**proved**, `swiglu_layer_makes_squiggles_with_one_per_unit`) |

For the tent zigzag with `n` layers, `k = 2^n`: a ReLU layer within 1/2 on the grid needs at least `2^n - 1` units; a bilinear layer
cannot do it for `n >= 2`; a SwiGLU layer does it with `2^n` units. The unit counts of ReLU and SwiGLU agree and SwiGLU pays the factor
`(2 d + 3) / (d + 2)` in parameters. (The deep ReLU network of the tent chapter does it with `2 n` units; that is not a one-hidden-layer
network and the lower bound does not apply to it.)

**Parity.** I do not state a parity version for `m` bits. A walk through the cube of bit strings that flips one bit at a time makes
`m` squiggles of the parity, but its points are not on a straight line in the input space, so the squiggle argument along a line does not
apply to it as it stands. The proposal's "parity of `m` bits" prediction is **open** here.

## Part 4 (G4 step 3): the sandwich side by side, and where the trade turns

The sandwich (chapter 28): for a model of slope at most `K`, the vertical error is at most `sqrt(1 + K^2)` times the nearest distance
(`vertical_error_is_at_most_stretch_times_nearest_distance`).

**Slopes** (distance: the largest entry, `GET_WEIGHT_SIZE` the sum of the sizes of the entries of a weight vector).

- ReLU layer: slope at most `K_relu = sum_j |g_j| * size(w_j)`, whatever the input size is (**proved**,
  `relu_layer_is_no_steeper_than_its_weights`: a ReLU has slope at most 1, a readout changes by at most `size(w) * move`,
  `readout_changes_by_at_most_weight_size_times_the_move`). This is global.
- SwiGLU layer on the box of size `R`, when every gate readout and every value readout stays within `R` on the box:
  `K_swiglu(R) = R * sum_j |g_j| * (11/10 * size(gate_weights_j) + size(value_weights_j))` (**proved**,
  `swiglu_layer_is_no_steeper_than_its_box_times_its_weights`, from `swiglu_unit_changes_by_at_most_its_slope_in_each_factor`). It
  grows in proportion to `R`.

**The sandwich on a box.** The sandwich needs a slope bound everywhere and the SwiGLU layer has one only on a box. So I clip the
input to the box first (`CLIP_TO_BOX`, which does not move two inputs apart) and run the layer: the clipped layer equals the layer on the
box and has the slope limit `K_swiglu(R)` on all inputs (`clipped_swiglu_layer_is_no_steeper_than_its_box_times_its_weights`, **proved**).
Then the sandwich applies to both layers, side by side: the vertical error of the ReLU layer is at most `sqrt(1 + K_relu^2)` times its
nearest distance, and that of the clipped SwiGLU layer at most `sqrt(1 + K_swiglu(R)^2)` times its own nearest distance
(`sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer`, **proved**). The nearest distance of the clipped layer is to the graph of the
clipped layer, which outside the box is flat in the clipped directions; it is not the nearest distance to the graph of the unclipped layer.

**Where the trade turns** (**proved**, `swiglu_bound_is_smaller_exactly_below_the_turning_size`). Suppose the SwiGLU layer reaches the nearest
distance `delta_swiglu = ratio * delta_relu` and its slope limit is `c * R` (`c = K_swiglu(R) / R`). The sandwich bounds are
`sqrt(1 + (c R)^2) * delta_swiglu` and `sqrt(1 + K_relu^2) * delta_relu`. The first is the smaller exactly when

    R  <  R_turn  =  sqrt( max( (1 + K_relu^2) / ratio^2  -  1 , 0 ) ) / c.

So below R-turn the SwiGLU bound is the better one, and from R-turn on the ReLU bound is. This is an algebra statement about the two
bounds. It does not say that the real errors compare in the same way: both are upper bounds. The `ratio` is the advantage that the squiggles
buy; Parts 2 and 3 do not give a value for it (they give `ratio = 1` at best, from the same unit count), so it is a **parameter**.
With `ratio = 1` the trade turns at `R = K_relu / c`, the size where the SwiGLU slope bound passes the ReLU one. With `ratio < 1`, R-turn is
larger.

**The product at equal parameters** (the one target where all three layers can be compared with a theorem on each side).

- One bilinear unit, with a `1` at `i` in the gate and a `1` at `j` in the value, is **exactly** `x_i * x_j` at every input
  (`one_bilinear_unit_is_exactly_a_product`, **proved**). Its parameters: `2 d + 4`.
- A ReLU layer with no more parameters than that has at most one unit, so by Part 1 its error on the box of size `R` is at least `R^2 / 32`
  (`relu_layer_with_the_parameters_of_one_gated_unit_misses_the_product`, **proved**).
- The SwiGLU layer is not exact: `swish` is not the identity. With **four** units, whatever the error asked, it gets there:
  `x * y = ((x + y)^2 - (x - y)^2) / 4`, and `swish(z) + swish(-z) = z^2 / 2` up to `z^4 / 24`
  (`swish_and_its_mirror_make_half_a_square`, from the `z^4 / 48` of `SwiGLU.lean`). Units read `+-s (x + y)` and `+-s (x - y)` with a constant
  value `1` and gains `+-1 / (2 s^2)`. The error is at most `2 s^2 R^4 / 3`, so `s^2 = tolerance / (R^4 + 1)` is small enough
  (`four_swiglu_units_make_a_product_to_any_error`, **proved**). Its parameters: `4 * (2 d + 3) + 1`, whatever the error.

So for `x * y` on a box the trade does not turn. A one-hidden-layer ReLU layer needs `m + 1 >= R / sqrt(8 eps)` units and so a number of
parameters that grows without bound as the error falls; a bilinear layer is exact with `2 d + 4`; a SwiGLU layer reaches any error with
`8 d + 13`. The price of the steep layer (slope in proportion to `R`) is in the sandwich bound above, not in this comparison.

## What is not shown

- **Deep ReLU networks.** Parts 1 to 3 are about one hidden layer. A deep ReLU network squares a number with about `log(1 / eps)` units and
  makes `2^depth` squiggles with `2 * depth` units (the tent chapter), so the lower bounds do not apply to it. Comparing a deep ReLU network
  with a SwiGLU layer is **open**.
- **An upper bound on the squiggles of a SwiGLU layer**, and so whether SwiGLU makes more squiggles per parameter than ReLU (the proposal's
  guess, which survives only for the swish gate). **Open.**
- **That `R / sqrt(8 eps)` units are enough** for `x * y` in one hidden layer. **Open** (the lower bound only).
- **Parity of `m` bits.** The prediction of the proposal. **Open** (see Part 3).
- **The value of `ratio`** for any real target: the turning size is a formula in `ratio`, with no value computed here.
- **Where the real errors, not their sandwich bounds, compare.** The turning size compares two upper bounds.
- **Anything about training**: whether gradient descent finds the product unit, the saw, or the four SwiGLU units. **Open.**
- **Any claim about language models.**
