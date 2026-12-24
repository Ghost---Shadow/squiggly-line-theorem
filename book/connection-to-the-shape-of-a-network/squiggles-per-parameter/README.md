# Squiggles per parameter: steps, ramps, leaky ramps, folds and waves

**Proofs:** [`SquigglesPerParameter.lean`](SquigglesPerParameter.lean) (Parts 1, 4 and 6),
[`SquigglePieces.lean`](SquigglePieces.lean) (the count of bends, the ceiling and two tight counts) and
[`WaveSumSquiggles.lean`](WaveSumSquiggles.lean) (Part 7). The others are already in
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

![Three panels: a line of flat pieces from step units, a line of straight pieces from ReLU units and a smooth sine, each crossing a dashed level six times](three-kinds-of-squiggly-line.png)

*The three kinds of squiggly line, each with the same six crossings of the level. A schematic drawn from formulas by the
[notebook](sine_against_relu_and_steps.ipynb), not from a fit.*

**One squiggle** is one crossing of a level. A model *makes `k` squiggles* along increasing inputs `c_0 < c_1 < ...` if it is
below the level at `c_0`, above at `c_1`, below at `c_2` and so on up to `c_k` (`MAKES_SQUIGGLES`, the measure the depth
separation already uses). All models here read one number `x` and give one number.

## The table

| Model | Numbers | Most squiggles | What pays for a squiggle | Status |
|---|---|---|---|---|
| Steps, `K` units in the first layer, anything after | at least `2K` | `K` | one unit each | both **proved** (Part 1) |
| One ReLU layer, `K` units | `3K + 1` | between `K` and `K + 1` | one unit each | **proved** (Part 2, already there) |
| One leaky ReLU layer, `K` units | `3K + 1` | at most `K + 1` | one unit each | **proved** (Part 6) |
| ReLU stack, `d` layers of 2 units | about `6d` | at least `2^d` | one layer doubles them | lower bound and ceiling `3^d` both **proved** (Part 3) |
| Leaky ReLU stack, `d` layers of 2 units | about `6d` | at least `2^d` | one layer doubles them | lower bound **proved** (Part 6) |
| One sine | 3 | any number `k`, but only with frequency above `(k - 1) × π / length` | the size of one number | both halves **proved** (Part 4) |
| A sum of `K` sines | `3K + 1` | fewer than `2K (⌊W length / π⌋ + 1)`, `W` the largest frequency | the largest frequency and the units together | upper bound **proved** (Part 7) |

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

**That `K` squiggles are reached** (**proved**): `-1/2 + sum over j < K of (-1)^j × step(x - j)` is `-1/2` at `x = -1/2`,
`+1/2` at `x = 1/2`, `-1/2` at `x = 3/2`, and so on up to `x = K - 1/2`: `K` squiggles around the level 0. It is true
because the first `i` alternating ones add up to 0 for even `i` and to 1 for odd `i`.

```lean
theorem steps_reach_one_squiggle_per_unit
    (unit_count : ℕ) :
    let later_layers := fun outputs : Fin unit_count → ℝ =>
      -(1 / 2) + ∑ unit : Fin unit_count, (-1 : ℝ) ^ (unit : ℕ) * outputs unit
    let weights := fun _ : Fin unit_count => (1 : ℝ)
    let biases := fun unit : Fin unit_count => -((unit : ℕ) : ℝ)
    let network := GET_STEP_NETWORK later_layers weights biases
    let checkpoints := fun i : ℕ => (i : ℝ) - 1 / 2
    MAKES_SQUIGGLES network checkpoints 0 unit_count := by
```

## Part 2: one ReLU layer (**proved**, already in the repository)

A layer of `K` ReLU units makes at most `K + 1` squiggles (`one_unit_per_crossing_less_one`,
`relu_layer_makes_at_most_unit_count_plus_one_squiggles`), so `k` squiggles need at least `3(k - 1) + 1` numbers on one input
(`relu_layer_squiggles_need_parameters`). `K` units do make `K` squiggles (`relu_layer_makes_squiggles_with_one_per_unit`).

## Part 3: the ReLU stack (**proved** from below and from above)

The tent is two ReLU units: `tent(x) = 2 relu(x) - 4 relu(x - 1/2)` on `[0, 1]`. A stack of `d` tents makes exactly `2^d`
squiggles around the level `1/2` (`tent_zigzag_makes_two_to_the_layers_squiggles`). A single ReLU layer that follows it needs
`2^d - 1` units (`depth_separation_one_unit_per_inner_grid_point`).

**The ceiling** (**proved**; the count is Telgarsky's, 2016 [@telgarsky2016benefits]). A ReLU network with `d` layers of
width `w ≥ 1` on one input makes at most `(w + 1)^d` squiggles, so at most `(2w)^d`. So depth buys at most a constant
factor per layer, and the tent stack (`w = 2`, at least `2^d`, at most `3^d`) is within that.

```lean
theorem relu_stack_makes_at_most_twice_width_to_the_layers_squiggles
    {width : ℕ}
    (width_pos : 0 < width)
    (weights : ℕ → Fin width → Fin width → ℝ)
    (biases : ℕ → Fin width → ℝ)
    (gains : Fin width → ℝ)
    (output_bias : ℝ)
    (layer_count : ℕ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_RELU_STACK weights biases gains output_bias layer_count)
      checkpoints level squiggle_count) :
    let squiggle_limit := (2 * width) ^ layer_count
    squiggle_count ≤ squiggle_limit := by
```

It is true because of a count of bends. A line made of straight pieces crosses a level at most once per piece
(`a_line_makes_at_most_one_more_squiggle_than_it_has_bends`). A weighted sum adds no bend, and one ReLU unit adds at
most one bend to each piece (`one_relu_unit_adds_at_most_one_bend_to_every_piece`), so a layer of width `w` multiplies the
number of pieces by at most `w + 1`.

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

**One layer** (**proved**). A layer of `K` leaky units makes at most `K + 1` squiggles, the same as for ReLU. It is true
because each leaky unit bends at one input only, so the sum has at most `K` bends, and a line with `K` bends makes at most
`K + 1` squiggles.

```lean
theorem leaky_layer_makes_at_most_unit_count_plus_one_squiggles
    {unit_count : ℕ}
    {leak : ℝ}
    (leak_le_one : leak ≤ 1)
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_LEAKY_LAYER leak gains weights biases output_bias)
      checkpoints level squiggle_count) :
    let squiggle_limit := unit_count + 1
    squiggle_count ≤ squiggle_limit := by
```

An earlier proof, `leaky_layer_makes_at_most_unit_count_plus_two_squiggles`, gives `K + 2` by way of the split above: the
leaks of all the units add up to one straight line, which one more ReLU unit draws.

**The stack** (`leaky_tent_is_the_tent`, `leaky_tent_stack_makes_two_to_the_layers_squiggles`). Two leaky units fold like
the tent: from zero on,

    tent(x) = 1 - 2 / (1 - leak) × (leaky_relu(x - 1/2) + leaky_relu(1/2 - x)),

because `leaky_relu(z) + leaky_relu(-z) = (1 - leak) × |z|`. So a stack of `d` such layers makes `2^d` squiggles.

**What it says.** A leak changes nothing in the count: one layer is linear, the stack is exponential, both as for ReLU. What a
leak does change is training (a leaky unit has a slope everywhere, so it never goes dead: `leaky_relu_always_rises`), and
that is a question for the notebook, not for these theorems.

## Part 7: a sum of sines. The frequency and the units pay together (**proved**)

**Model.** `bias + sum over j < K of amplitude_j × sin(frequency_j × x + phase_j)`, with every frequency in `[0, W]`. The level
is the bias.

**Theorem.** `squiggle_count` squiggles along checkpoints that span a length `L` need `squiggle_count < 2K (⌊W L / π⌋ + 1)`.

```lean
theorem a_sum_of_waves_makes_fewer_squiggles_than_twice_the_waves_per_half_turn
    {wave_count : ℕ}
    (amplitudes : Fin wave_count → ℝ)
    (frequencies : Fin wave_count → ℝ)
    (phases : Fin wave_count → ℝ)
    {largest_frequency : ℝ}
    (frequencies_nonneg : ∀ wave, 0 ≤ frequencies wave)
    (frequencies_le : ∀ wave, frequencies wave ≤ largest_frequency)
    (largest_nonneg : 0 ≤ largest_frequency)
    {checkpoints : ℕ → ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_SINE_SUM amplitudes frequencies phases)
      checkpoints 0 squiggle_count) :
    let length := checkpoints squiggle_count - checkpoints 0
    let half_turn_count := ⌊largest_frequency * length / π⌋₊ + 1
    let squiggle_limit := 2 * wave_count * half_turn_count
    squiggle_count < squiggle_limit := by
```

It is true because on a stretch shorter than `π / W` each wave accounts for at most two changes of sign: the operation
`f'' + w² f` removes the wave of frequency `w` and, by Rolle's theorem used twice, loses at most two sign changes
(`rolle_twice_loses_at_most_two_sign_changes`). Cutting the stretch into pieces shorter than `π / W` gives the bound.

**What it does not say.** The bound multiplies the number of waves by the frequency. A sharper bound where the two add,
about `2K + W L / π`, is Pólya's bound on the zeros of an exponential sum (**recollected**, not proved here). For one wave,
Part 4 is sharper by a factor of about 2.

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

The graphs below are drawn by the [notebook](sine_against_relu_and_steps.ipynb) from the same runs (**measured**, one seed).

![Error on fresh points for each model on four targets, as bars](targets-fresh-error.png)

*The table above as bars.*

![The fitted lines of each model on each of the four targets](targets-fits.png)

*What each model drew. The flat, straight and smooth pieces of the diagram at the top are what tells the columns apart.*

![Three panels of error against the number of parameters on data with no pattern](fitted-no-pattern.png)

*Data with no pattern, fitted at equal parameter count.*

![Training error of the best single sine as the frequency budget grows, beside the error after rounding the frequency](one-sine-frequency-budget.png)

*One sine: the frequency pays (Part 4).*

## What is not shown

- **The sharp bound for a sum of sines** (Part 7). The additive bound needs the argument principle, or an argument about
  exponential sums that was not found here.
- **That the ceilings are reached.** The stack ceiling `(w + 1)^d` is not shown to be attained for any `w`, and the leaky
  layer's `K + 1` and the sum of sines' bound have no matching example in Lean.
- **More than one input.** Along a line the step and ReLU counts carry over as in `SwiGLUTrade.lean`; not done for steps.
- **Any claim about training.** The theorems count what can be stored. What gradient descent finds is measured only, on one
  seed and one recipe.
- **Fit to scattered features.** Squiggles count crossings, not where they are. A model with few numbers cannot place many
  crossings freely, whatever its units (argued by counting; not in Lean).

## Our contributions

The counting results are known ones or short consequences of them; what is original here are predictions of the notebook that failed, and proofs written in Lean.

- **Negative result.** At 16 units and on data with no pattern, fitted sines were predicted to have an error below 1.0 outside the training range. It was 2.87, one seed. **failed**.
- **Negative result.** On the same data, the exact best step functions were predicted to have a training error no more than 0.01 above the sines at every number of units. At 1 and 2 units they were more than 0.01 above (0.315 against 0.301 at 1 unit), one seed. **failed**.
- **Negative result.** On a smooth wave, sines were predicted to fit below 0.05 and each of the other three models above 0.3. The sines did, but the exact best step functions reached 0.294, one seed. **failed**.
- **Known.** Depth separation: a stack of small layers makes exponentially more oscillations than one layer of the same size (Telgarsky, 2016). The bounds here for ReLU and leaky ReLU are cases of this, proved in Lean, and so is the ceiling on the squiggles of a ReLU stack. **proved**.
- **Known.** A sum of sines has a number of sign changes bounded by its largest frequency and the number of terms (Rolle's theorem applied repeatedly); the weaker, multiplicative form is proved here. **proved**.
- **Known.** One sine with a free frequency can oscillate any number of times, and the price is paid in the precision of the frequency; a textbook example of a model with few parameters and unbounded capacity.
- **Known.** A network whose first layer is step units changes its output at most once per unit, since everything later sees only those outputs.

## Bibliography

- [@telgarsky2016benefits]
