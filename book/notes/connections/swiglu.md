# SwiGLU: a gate that multiplies, and a smooth ReLU as the gate

**Proofs:** [`SwiGLU.lean`](../../../lean/SquigglyLine/Connections/SwiGLU.lean). The plan is section G of
[the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md); the items are in
[PROGRESS.md](../../../PROGRESS.md). Written on 2 Dec 2026, steps 1 and 2 of the order of work (plain English, then
Lean). No experiment and no chapter yet.

Each statement is marked:

- **proved**: checked by Lean in the file above, no `sorry`, only the three standard axioms;
- **argued**: a reason in words, not checked by Lean;
- **open**: not shown, and not argued either.

## The layer

A SwiGLU feed-forward layer sends an input vector `x` to a sum of units. One unit is

    swish(gate_weights . x) * (value_weights . x),        swish(z) = z * sigmoid(z)

Two readouts of `x` are multiplied, and the first goes through the swish first. The same layer with no swish
(`swish(z)` replaced by `z`) is the "bilinear" layer, and I call its gate the **plain gate**. The older layer
sends `x` to a sum of `relu(weights . x)`. (Shazeer 2020 for the form and Ramachandran et al. 2017 for the swish,
both **recalled**, not checked against the papers.)

Lean: `GET_SWISH`, `GET_READOUT`, `GET_GATED_UNIT` (the plain gate), `GET_BIT_SIGN`.

## G1. One gated unit multiplies

### The unit reads one input, and the product of two readouts is the product of two inputs (**proved**)

**Statement.** A readout whose only weight is a `1` at position `i` outputs `x[i]`
(`readout_of_a_single_weight_is_that_input`). So the plain gated unit with a `1` at `i` in the gate and a `1` at
`j` in the value outputs `x[i] * x[j]` (`one_gated_unit_computes_the_product_of_two_inputs`). It holds for
`i = j` too, where it is `x[i]^2`.

**Why.** The sum `weights[0] * x[0] + weights[1] * x[1] + ...` has every term zero except the one at position `i`,
whose weight is `1`. The unit is the product of the two readouts.

### For two bits the product is the parity (**proved**)

**Statement.** Write an off bit as `+1` and an on bit as `-1` (`GET_BIT_SIGN`). For two bits, the parity
(0 if an even number are on, 1 if an odd number are, `GET_PARITY` of the parity chapter) equals
`(1 - unit_output) / 2`, where `unit_output` is the plain gated unit with a `1` at position 0 in the gate and a `1`
at position 1 in the value, reading the signs
(`one_gated_unit_computes_the_parity_of_two_bits`).

**Why.** Four cases. Both off: signs `+1, +1`, product `+1`, parity 0, and `(1 - 1) / 2 = 0`. One on: product `-1`,
parity 1, and `(1 + 1) / 2 = 1`. Both on: signs `-1, -1`, product `+1`, count of on bits 2 (even), parity 0.

**So:** the gate does in one unit, for two bits, what the parity chapter says a ReLU network pays for with bends: the
function that flips whenever either bit flips. Here the cost is one unit for the plain gate. A statement about
what a ReLU layer pays for the same function is the open item below.

### Close to zero the swish is half its input plus a quarter of its square (**proved**)

**Statement.** For **every** real `z`,

    | swish(z) - (z / 2 + z^2 / 4) |  <=  z^4 / 48

(`swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power`). The proposal said `O(z^4)` and "under `3e-6` at
`|z| = 0.1`". The exact constant is `1/48`, which is also the leading term of the true error, so it cannot be
lowered. At `|z| <= 0.1` the bound is `2.084e-6`
(`swish_error_near_zero_is_below_three_millionths` states the `3e-6` of the proposal). The largest measured error
on a grid of 200 001 points of `[-0.1, 0.1]` is `2.0813e-6` (a numerical check, not a proof).

**Why.** Three steps.

1. The slope of `g(z) = sigmoid(z) - 1/2 - z/4` is `sigmoid * (1 - sigmoid) - 1/4`, which is at most 0
   (`sigmoid_slope_is_at_most_one_quarter`: the product `s * (1 - s)` is at most `1/4`). So `g` never rises, and
   `g(0) = 0`: it is at most 0 for `z >= 0` and at least 0 for `z <= 0`. With `sigmoid(z) >= 1/2` for `z >= 0`,
   this gives `|sigmoid(z) - 1/2| <= |z| / 4`.
2. The slope of `h(z) = g(z) + z^3 / 48` is `1/16 z^2 - (sigmoid - 1/2)^2`, since
   `sigmoid * (1 - sigmoid) = 1/4 - (sigmoid - 1/2)^2`. By step 1 it is at least 0, so `h` never falls and
   `h(0) = 0`. For `z >= 0` that gives `-z^3 / 48 <= g(z) <= 0`; for `z <= 0` it gives `0 <= g(z) <= -z^3 / 48`.
   So `|g(z)| <= |z|^3 / 48` (`sigmoid_is_a_quarter_line_up_to_a_cube`).
3. `swish(z) - z/2 - z^2/4 = z * g(z)`, so its size is at most `|z| * |z|^3 / 48 = z^4 / 48`.

**Consequence (**proved**).** For one SwiGLU unit with gate `a` and value `b`, `swish(a) * b` is within
`a^4 * |b| / 48` of the bilinear unit `(a / 2 + a^2 / 4) * b`
(`swiglu_unit_is_a_bilinear_unit_plus_small_terms`). So close to zero a SwiGLU unit is a bilinear unit, plus a term
of the fourth power in the gate. Note what "bilinear" means here. The plain gate gives `a * b`. The swish gate gives `(a / 2) * b + (a^2 / 4) * b`
up to the fourth-power term: half the plain unit, plus a term that is the square of the gate times the value. So the
swish layer is a bilinear layer with the cross term halved and a square term added, not the plain bilinear layer
itself. I do not claim that the plain gate is the limit of the swish layer. I claim the line above.

### A product has slope growing with the box (**proved**)

The proposal's phrase "on `|a|, |b| <= R` the product `a * b` has slope up to `R` in each factor". Here is the exact
statement, in three parts.

1. **One factor.** If `|fixed_factor| <= R`, then
   `|a * fixed_factor - a' * fixed_factor| <= R * |a - a'|`
   (`product_slope_in_one_factor_is_at_most_the_box_size`). It is the best possible: with the fixed factor equal to
   `R` the left side is exactly `R * |a - a'|` (`product_slope_in_one_factor_can_reach_the_box_size`).
2. **Both factors.** If `|a| <= R` and `|b'| <= R`, then
   `|a * b - a' * b'| <= R * (|a - a'| + |b - b'|)`
   (`product_changes_by_at_most_the_box_size_times_both_changes`). **Why:** the change of the product is
   `a * (b - b') + (a - a') * b'`, and the triangle inequality bounds each part.
3. **On the whole box.** On `{|a| <= R, |b| <= R}`, with the distance between two points the larger of the two
   changes, the product is Lipschitz with constant `2 * R`
   (`product_is_no_steeper_than_twice_the_box_size_on_a_box`, in `LipschitzOnWith` form). Note: `2 * R`, not `R`. The
   proposal's "slope `R` in each factor" is part 1; "in both factors at once" costs a factor 2.

**A SwiGLU unit on a box** (**proved**, `swiglu_unit_changes_by_at_most_its_slope_in_each_factor`): with
`|gate| <= R` and `|other_value| <= R`, the unit `swish(gate) * value` changes by at most
`R * (11/10 * |gate change| + |value change|)`. It uses `|swish(z)| <= |z|`
(`swish_is_at_most_its_input_in_size`: the sigmoid lies between 0 and 1) and part 2, with the swish slope of the next
section.

**What this gives up, for the book.** A ReLU layer has slope at most the size of its weights
(`relu_slope_is_at_most_one`). The product has slope up to `R`, so a layer that multiplies is steeper where its
input is large, and the product of slopes across layers (chapter 28) is larger. That is the honest reading of the
proved bounds. That a trained network's slope really grows this way is **open**.

## G2. The swish is a smooth gate

### The slope of the swish lies between -1/10 and 11/10 (**proved**)

**Statement.** The swish has slope `sigmoid(z) + z * sigmoid(z) * (1 - sigmoid(z))` at `z`
(`swish_has_the_slope_it_is_given`), and for every real `z`

    -1/10  <=  slope  <=  11/10

(`swish_slope_is_at_most_one_point_one`, `swish_slope_is_at_least_minus_one_tenth`). The two constants are exact
statements, not "about". The true extremes, by a numerical search on 2 000 001 points of `[-10, 10]`, are `1.09984` at
`z = 2.39936` and `-0.09984` at `z = -2.39936`; those are the roots of the second derivative of the swish, which have
no closed form. So the proposal's `z = +-2.4` is correct to two digits; I did not prove the location, and the
constants `1.1` and `-0.1` have a slack of `1.6e-4`.

**Why (upper bound).** Write `s = sigmoid(z)` and `t = exp(-z)`. Then `s * (1 + t) = 1` and `1 - s = s * t`. The
claim `s + z * s * (1 - s) <= 11/10` multiplies out, using these two facts, to

    z  <=  exp(z) / 10 + 11 * exp(-z) / 10 + 6/5.

This holds for every real `z`. Put `u = exp(z)`. The inequality `log x <= x - 1` at `x = u / 11` gives
`z <= log 11 + u / 11 - 1`, and `log 11 < 12/5` because `exp(12/5) > 11` (the first nine terms of the exponential
series at `12/5` add to `11.0137`). Then

    exp(z)/10 + 11 exp(-z)/10 + 6/5 - (7/5 + u/11)  =  (u - 11)^2 / (110 u)  >=  0.

The constants `1/10`, `11/10` and `6/5` are chosen so that the square is exact, with its minimum at `u = 11`,
`z = log 11 = 2.3979`. The margin is the gap between `log 11` and `12/5`, which is why the slack is small.

**Why (lower bound).** The swish minus half its input is even: `swish(-z) = swish(z) - z`. So the slope at `-z` is
`1` minus the slope at `z` (`swish_slope_and_its_mirror_add_to_one`). The lower bound is the upper bound at `-z`:
`1 - 11/10 = -1/10`.

**Consequences (**proved**).**

- `swish_is_no_steeper_than_one_point_one`: the swish is Lipschitz with constant `11/10`
  (`LipschitzWith`, from `|slope| <= 11/10`).
- `swish_change_is_within_the_slope_bounds_times_the_input_change`: for `first <= second`,
  `-1/10 * (second - first) <= swish(second) - swish(first) <= 11/10 * (second - first)`.

**What it gives up, for the book.** The bound is `11/10`, not `1`. A stack of `n` swish layers with weights of size
at most 1 has slope at most `(11/10)^n` by the Lipschitz statement and the composition rule of
`NetworkSlope.lean`, where a ReLU stack has at most 1. That is a bound. That the slope of a real stack gets near
`(11/10)^n` is **open**: it needs every layer to sit at `z = 2.4` at once.

### The swish has no flat region (**argued**, with a numerical check)

The slope formula is negative for `z < -1.2785` (where the swish dips under zero and comes back), and positive
for `z > -1.2785`; it is zero only at that one point. This is from a root search and a grid of 400 001 points on
`[-20, 20]`, not from Lean. So a unit with a negative input passes a gradient, which a ReLU does not. The proved
statement is the pair of bounds above.

## What is not shown

- **The number of ReLU units that `x * y` needs** (G1, the item left out). The route is the identity
  `x * y = ((x + y)^2 - (x - y)^2) / 4` and the bound for `x^2` in `UniversalApproximation.lean`. **Open.**
- **That a SwiGLU layer needs fewer parameters than a ReLU layer** for `x * y` or for parity. Only the SwiGLU side
  (one unit for the plain gate) is proved. G4 of the proposal, with its predictions, is not started.
- **That the swish layer computes `x_i * x_j` exactly.** Only the plain gate does. The swish layer matches the
  bilinear form up to `z^4 / 48` near zero and nowhere else.
- **Anything about training**: why SwiGLU is reported to beat ReLU at equal parameters, whether gradient descent finds
  the product unit, or how the slope of a trained layer behaves. All **open**.
- **G3** (the gate as a choice made by the input) is a reading, **my reading**, and has no statement here.
- **The location of the slope extremes**, `+-2.39936`, is numerical only.
