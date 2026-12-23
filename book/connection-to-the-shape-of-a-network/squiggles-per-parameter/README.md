# Squiggles per parameter: steps, ramps, leaky ramps, folds and waves

**Proofs:** [`SquigglesPerParameter.lean`](SquigglesPerParameter.lean) for the new
statements (Parts 1, 4 and 6). The others are already in
[`SwiGLUTrade.lean`](SwiGLUTrade.lean),
[`DepthSeparation.lean`](../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean),
[`WaveAgainstRamps.lean`](WaveAgainstRamps.lean) and
[`Bridge.lean`](../../connection-to-the-wind-tunnel/folds/Bridge.lean).
**Measured:** [`sine_against_relu_and_steps.ipynb`](sine_against_relu_and_steps.ipynb), with its
[predictions](PREDICTIONS-sine-against-relu-and-steps.md).
Written on 9 Dec 2026, steps 1 and 2 of the order of work (plain English, then Lean). No chapter yet.

> **Why it matters.** Different kinds of unit buy different numbers of squiggles per parameter. This
> page counts them side by side.
>
> **Where it fits.** The Parameters claim compared across activations. It follows [Scaling laws: which
> exponents are known before a run](../scaling-laws/README.md).

Each statement is marked:

- **proved**: checked by Lean, no `sorry`, only the three standard axioms;
- **argued**: a reason in words, not checked by Lean;
- **measured**: a number from the notebook, one seed;
- **recollected**: a known result from the literature, not proved or measured here;
- **open**: not shown, and not argued either.

## The idea

Every one of these models draws a squiggly line. They differ in how smooth the line is:

- a **step** network draws it out of flat pieces (the square-wave kind);
- a **ReLU** network draws it out of straight pieces (the tent kind, a low-poly wave), and so does a **leaky ReLU** network;
- a **sine** draws it smooth.

The question is the same for all of them: **how many squiggles does one number buy?**

**One squiggle** is one crossing of a level. A model *makes `k` squiggles* along increasing inputs `c_0 < c_1 < ...` if it is
below the level at `c_0`, above at `c_1`, below at `c_2` and so on up to `c_k` (`MAKES_SQUIGGLES`, the measure the depth
separation already uses). All models here read one number `x` and give one number.

## The table

| Model | Numbers | Most squiggles | What pays for a squiggle | Status |
|---|---|---|---|---|
| Steps, `K` units in the first layer, anything after | at least `2K` | `K` | one unit each | upper bound **proved** (Part 1); that `K` are reached, **argued** |
| One ReLU layer, `K` units | `3K + 1` | between `K` and `K + 1` | one unit each | **proved** (Part 2, already there) |
| One leaky ReLU layer, `K` units | `3K + 1` | at most `K + 2` | one unit each | **proved** (Part 6); `K + 1` **argued** |
| ReLU stack, `d` layers of 2 units | about `6d` | at least `2^d` | one layer doubles them | lower bound **proved** (Part 3, already there); the ceiling is **recollected** |
| Leaky ReLU stack, `d` layers of 2 units | about `6d` | at least `2^d` | one layer doubles them | lower bound **proved** (Part 6) |
| One sine | 3 | any number `k`, but only with frequency above `(k - 1) × π / length` | the size of one number | both halves **proved** (Part 4) |

So three of the six are **linear** (steps, one ReLU layer, one leaky ReLU layer: a squiggle costs a unit) and three are
**exponential** (the two stacks in their layers, the sine in the digits of its frequency). Part 5 says the exponential ones are
the same doubling.

## Part 1: steps. Depth does not help (**proved**)

**Model.** `K` step units read the input, `step(weight_j × x + bias_j)`, where `step(z)` is 1 for `z ≥ 0` and 0 otherwise
(the Heaviside function). Then **any** function of those `K` outputs: a sum with gains, more layers of steps, more layers of
anything. (`GET_STEP_NETWORK`, with `later_layers` an arbitrary function.)

**Theorem** (`step_network_makes_at_most_one_squiggle_per_unit`). If such a network makes `k` squiggles, then `k ≤ K`.

**Proof.** Take two neighbouring checkpoints. The network is below the level at one and above it at the other, so its two
outputs differ. The later layers see only the `K` step outputs, so at least one step unit gives a different output at the two
checkpoints: its jump lies between them. Give that gap to that unit.

No unit gets two gaps. As `x` grows, `weight × x + bias` only rises or only falls, so one step unit goes from 0 to 1 once or
from 1 to 0 once, and never back (`step_unit_changes_at_most_once`). A unit that changed inside one gap has the same output at
both ends of every later gap.

So the `k` gaps go to `k` different units, and `k ≤ K`. ∎

**What it says.** For steps the count is fixed by the first layer. This is the case the author named on 9 Dec 2026 ("you need
N Heaviside calls"), and for steps it holds at any depth.

**That `K` squiggles are reached** (**argued**): `-1/2 + sum over j < K of (-1)^j × step(x - j)` is `-1/2` at `x = -1/2`,
`+1/2` at `x = 1/2`, `-1/2` at `x = 3/2`, and so on up to `x = K - 1/2`: `K` squiggles around the level 0.

## Part 2: one ReLU layer (**proved**, already in the repository)

A layer of `K` ReLU units makes at most `K + 1` squiggles (`one_unit_per_crossing_less_one`,
`relu_layer_makes_at_most_unit_count_plus_one_squiggles`), so `k` squiggles need at least `3(k - 1) + 1` numbers on one input
(`relu_layer_squiggles_need_parameters`). `K` units do make `K` squiggles (`relu_layer_makes_squiggles_with_one_per_unit`).

## Part 3: the ReLU stack (**proved** from below; ceiling **recollected**)

The tent is two ReLU units: `tent(x) = 2 relu(x) - 4 relu(x - 1/2)` on `[0, 1]`. A stack of `d` tents makes exactly `2^d`
squiggles around the level `1/2` (`tent_zigzag_makes_two_to_the_layers_squiggles`). A single ReLU layer that follows it needs
`2^d - 1` units (`depth_separation_one_unit_per_inner_grid_point`).

**The ceiling (recollected, Telgarsky 2016 [@telgarsky2016benefits]; not in Lean, open here).** A ReLU network with `d` layers of width `w` on one input has
at most `(2w)^d` straight pieces. So depth buys at most a constant factor per layer, and the tent stack is within that.

## Part 4: one sine. The frequency pays (**proved**)

**Model.** `bias + amplitude × sin(frequency × x + phase)`: three numbers and a bias, with `frequency ≥ 0`. The level is its
own middle line, `bias`.

**Theorem** (`wave_squiggles_are_paid_for_by_the_frequency`). If the wave makes `k` squiggles around its middle line along
checkpoints `c_0 < ... < c_k`, then

    (k - 1) × π < frequency × (c_k - c_0).

On a stretch of length `length` this reads `k < frequency × length / π + 1`.

**Proof.** Write `angle_i = frequency × c_i + phase`; the angles do not decrease. Number the half turns: `n_i` is the whole
number with `n_i × π ≤ angle_i < (n_i + 1) × π`. Inside one half turn the sine keeps one sign (`sin(angle) = (-1)^n ×
sin(angle - n × π)`, and the last factor is at least 0). At two neighbouring checkpoints the wave is on opposite sides of its
middle line, so the sines have opposite signs, so the two angles are in different half turns: `n_{i+1} ≥ n_i + 1`
(`opposite_signs_of_sine_are_in_different_half_turns`). Adding up, `n_k ≥ n_0 + k`. Then

    angle_k ≥ n_k × π ≥ (n_0 + k) × π > angle_0 + (k - 1) × π. ∎

**The other half** (`wave_makes_squiggles_inside_the_unit_stretch`, from `wave_is_low_then_high_at_its_checkpoints`): with
frequency `(k + 3/2) × π` the wave `sin(frequency × x)` makes `k` squiggles with every checkpoint inside `[0, 1]`.

**What it says.** One sine does make any number of squiggles from three numbers, as the author said on 9 Dec 2026. But on a
fixed stretch the frequency must be above `(k - 1) × π`: a frequency stored in `b` binary digits before the point is below
`2^b`, so it buys fewer than `2^b / π + 1` squiggles. The squiggles are paid for in digits of one number, about one more digit
for each doubling. Measured: rounding a fitted frequency from 61019 to 61000 took the training error from 0.0009 to 1.59
(prediction D3 of the notebook).

## Part 5: the fold and the wave are the same doubling (**proved**, already in the repository)

Look at the tent stack through the fixed lens `sin²(π/2 × y)`. Then `d` tent layers are exactly one wave of frequency `2^d`:

    sin²(π/2 × tent^d(x)) = sin²(2^d × π/2 × x)        (`folds_are_one_fourier_term`)

One tent layer doubles the angle (`one_fold_doubles_the_angle`). So the tent stack is the low-poly sine: a layer of the stack
and a binary digit of the frequency do the same job, one doubling each. That is why both rows of the table are exponential,
and why the sine's advantage over the *stack* is a factor of about `6 × log2(k)` against 3 numbers and not `k` against 3.

## Part 6: leaky ReLU (**proved**)

**The variant.** `leaky_relu(z) = max(z, leak × z)` with `leak` at most 1 (`APPLY_LEAKY_RELU`, already in
`Activations.lean`). The popular setting is `leak = 0.01`, the default of PyTorch's `LeakyReLU`; the proofs hold for every
`leak ≤ 1`, and the stack needs `leak < 1`.

**A leaky ReLU is a ReLU plus a straight line** (`leaky_relu_is_a_relu_plus_a_straight_line`):

    leaky_relu(z) = leak × z + (1 - leak) × relu(z).

**One layer** (`leaky_layer_makes_at_most_unit_count_plus_two_squiggles`). A layer of `K` leaky units makes at most `K + 2`
squiggles. *Proof.* Add up the leaks of all the units: they are one straight line. To the right of the first checkpoint, one
more ReLU unit with its kink at that checkpoint draws the same line (`leaky_layer_is_a_relu_layer_with_one_more_unit`). So on
the checkpoints the leaky layer is a ReLU layer of `K + 1` units plus a constant, and Part 2 gives `k - 1 ≤ K + 1`. ∎

The true bound is `K + 1`, the same as for ReLU (**argued**): the extra unit's kink is at the first checkpoint, not between two
crossings, so it pays for none. The Lean proof reuses `one_unit_per_crossing_less_one` as it stands, which counts every unit.

**The stack** (`leaky_tent_is_the_tent`, `leaky_tent_stack_makes_two_to_the_layers_squiggles`). Two leaky units fold like
the tent: from zero on,

    tent(x) = 1 - 2 / (1 - leak) × (leaky_relu(x - 1/2) + leaky_relu(1/2 - x)),

because `leaky_relu(z) + leaky_relu(-z) = (1 - leak) × |z|`. So a stack of `d` such layers makes `2^d` squiggles.

**What it says.** A leak changes nothing in the count: one layer is linear, the stack is exponential, both as for ReLU. What a
leak does change is training (a leaky unit has a slope everywhere, so it never goes dead: `leaky_relu_always_rises`), and
that is a question for the notebook, not for these theorems.

## What the numbers say (**measured**, one seed)

Twelve units each, error on fresh points. The count of numbers is 37, and 34 for the two stacks. The leak is 0.01.

| Target | Sines | ReLU stack | Leaky ReLU stack | One ReLU layer | One leaky ReLU layer | Steps (exact best fit) |
|---|---|---|---|---|---|---|
| Smooth wave, 24 half waves | 5e-30 | 0.487 | 0.467 | 0.445 | 0.433 | 0.294 |
| Square wave, 12 periods | 0.183 | 0.971 | 0.797 | 0.858 | 0.866 | 0.521 |
| 12 scattered jumps | 0.038 | 0.156 | 0.108 | 0.107 | 0.104 | 0.002 |
| 12 scattered corners | 0.0034 | 0.0087 | 0.0075 | 0.0006 | 0.0009 | 0.0038 |

The leak changed little, as Part 6 says it should for the count: the leaky layer was within a factor 1.6 of the ReLU layer on
every target, and the leaky stack was at or below the ReLU stack on all four (predictions L4 and L5, both held).

The table above explains the first two rows: 24 squiggles need about 24 steps or 24 ramps, and 12 were given. The stacks could
store them (Parts 3 and 6) and training did not find it. The last two rows are targets with as many features as units, where the unit
with the matching shape wins.

## What is not shown

- **The ceiling for the ReLU stack** in Lean (Part 3). It needs a count of straight pieces under sums and compositions.
- **That `K` steps reach `K` squiggles** in Lean (Part 1, argued by an example).
- **Sums of sines.** Part 4 is one wave. For a sum of `K` waves the number of crossings is bounded by the largest frequency
  and `K` together (recollected; not attempted).
- **More than one input.** Along a line the step and ReLU counts carry over as in `SwiGLUTrade.lean`; not done for steps.
- **Any claim about training.** The theorems count what can be stored. What gradient descent finds is measured only, on one
  seed and one recipe.
- **Fit to scattered features.** Squiggles count crossings, not where they are. A model with few numbers cannot place many
  crossings freely, whatever its units (argued by counting; not in Lean).

## Our contributions

The counting results are known ones or short consequences of them; what is original here are predictions of the notebook that failed.

- **Negative result.** At 16 units and on data with no pattern, fitted sines were predicted to have an error below 1.0 outside the training range. It was 2.87, one seed. **failed**.
- **Negative result.** On the same data, the exact best step functions were predicted to have a training error no more than 0.01 above the sines at every number of units. At 1 and 2 units they were more than 0.01 above (0.315 against 0.301 at 1 unit), one seed. **failed**.
- **Negative result.** On a smooth wave, sines were predicted to fit below 0.05 and each of the other three models above 0.3. The sines did, but the exact best step functions reached 0.294, one seed. **failed**.
- **Known.** Depth separation: a stack of small layers makes exponentially more oscillations than one layer of the same size (Telgarsky, 2016). The bounds here for ReLU and leaky ReLU are cases of this, proved in Lean.
- **Known.** One sine with a free frequency can oscillate any number of times, and the price is paid in the precision of the frequency; a textbook example of a model with few parameters and unbounded capacity.
- **Known.** A network whose first layer is step units changes its output at most once per unit, since everything later sees only those outputs.

## Bibliography

- [@telgarsky2016benefits]
