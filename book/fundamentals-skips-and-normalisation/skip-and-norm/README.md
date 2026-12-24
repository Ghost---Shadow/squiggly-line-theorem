# Skip connections and normalisation, as polarizers

**Proofs:** [`BypassAngle.lean`](BypassAngle.lean), [`Residual.lean`](../skips-and-normalisation/Residual.lean), [`SkipAndNorm.lean`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean), [`RmsNorm.lean`](../../connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean), [`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean).
**Experiments:** [`skip_and_norm.ipynb`](skip_and_norm.ipynb), with predictions written first in [`PREDICTIONS-skip-and-norm.md`](PREDICTIONS-skip-and-norm.md) and [`PREDICTIONS-skip-and-norm-followup.md`](PREDICTIONS-skip-and-norm-followup.md).
**In the repository:** the longer chapter [Skips and normalisation](../skips-and-normalisation/README.md) tells the same story more gently.

> **Why it matters.** A skip and a normalisation have a simple geometric reading, which makes it easier
> to say what they can and cannot do.
>
> **Where it fits.** The full page behind [Skips and
> normalisation](../skips-and-normalisation/README.md).
> [Convolution](../../fundamentals-convolution/convolution/README.md) is next.

> A skip connection adds a layer's input to its output. A normalisation
> rescales a layer's output to a standard size. For a layer that is a
> projection (a "plate"), the first never shortens the signal and the second gives whatever gets through
> the plate a length of one. For other layers, each promise needs its own
> hypothesis: a branch that sends zero to zero and has slope limit below one can
> change the length of the signal by at most that share, but a branch of slope
> one can cancel it.

**How to read this page.** Sections 1 to 3 set up the picture and an example
you can do by hand. Section 4 is the table to read first: it says for which
layers each statement is proved. Sections 5 to 13 give one theorem group each:
plain words, the Lean statement, the idea of the proof, a graph of measured
numbers. Section 14 reports the measurements no theorem covers, including
training. Read a theorem's plain words first and its Lean statement only if you
want the exact hypotheses.

**Prerequisites.** Vectors, their length and their dot product. The picture of
a layer as a plate is from the chapter [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md), and slope from the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (in the notebook), **argued**, **recollected** (from the
literature, not checked here) or **open**.

These began as notes from 12 and 14 Nov 2026, written before the proofs and
updated after.

## 1. The question

Two tricks made very deep networks trainable: skip connections and
normalisation (**recollected**: He et al. 2016 [@he2016deep]; Ioffe and Szegedy 2015; Ba, Kiros
and Hinton 2016 [@ioffe2015batch; @ba2016layer; @he2016deep]). What are they, as optics?
Section 14 trains small networks with and without them. The result is less
tidy than the sentence above.

## 2. The words

In the polarizer picture a layer is a **plate**. Light that meets a plate
keeps only its shadow on the plate's axis: its projection onto a line. A turn
of angle `turn` keeps `cos(turn)` of the length, and a plate at a right angle
to the light blocks it. A plate is written here for light of any number of
dimensions, so the statements hold for activations of any width.

- A **skip connection** adds a layer's input to its output. In optics: split
  the beam, send one part through the plate and one part around it, then join
  them. This is a **plate with a bypass**.
- **Normalisation** rescales a layer's output to a standard size. In optics:
  an **amplifier** after the plate.
- The **branch** of a residual layer is whatever the skip goes around. A
  **residual layer** is `input + branch(input)`. A plate with a bypass is the
  residual layer whose branch is a plate.
- The **slope limit** of a branch (its Lipschitz constant) is the most it can
  stretch the gap between two inputs.

![Diagram, a schematic drawn by the notebook from the numbers of the example: light (3, 4) through a plate with a bypass becomes (6, 4); three such plates give (6, 4), (12, 4), (24, 4) with squared lengths 52, 160, 592; light (1, 0) through a plate with axis (0.6, 0.8) leaves a shadow of length 0.6 that the amplifier brings back to (0.6, 0.8).](diagram-bypass-and-amplifier.png)

*Diagram of the example below. It is a schematic, not a measurement.*

## 3. An example you can do by hand

Light is written `(across, up)`. The plate has axis `(1, 0)` and the light is
`(3, 4)`.

The overlap with the axis is 3, so the shadow is `(3, 0)`. A bare plate gives
`(3, 0)`: the length falls from 5 to 3. With a bypass the output is
`(3, 4) + (3, 0) = (6, 4)`. Its squared length is `36 + 16 = 52`, and
`25 + 3 × 3² = 52`. The part along the axis doubled and the rest did not move.
A second plate with a bypass gives `(12, 4)`, a third `(24, 4)`.

Now a crossed plate. The light is `(0, 5)`, the overlap is 0, and a bare plate
gives `(0, 0)`: dark. With a bypass the light comes out as `(0, 5)`.

For the amplifier, light `(1, 0)` meets a plate with axis `(0.6, 0.8)`. The
overlap is 0.6, the shadow is `(0.36, 0.48)`, of length 0.6. The amplifier
divides by 0.6 and gives `(0.6, 0.8)`: the axis, at full length.

## 4. Which layers each statement is proved for

The short sentence "a skip keeps any layer from dimming or blocking the
signal, and a normalisation restores its strength" is too broad. Here is what
is proved.

| Statement | Proved for | Not for |
|---|---|---|
| Never shorter than before | a **plate** (projection on a line) with a bypass, axis of length one (`plate_with_bypass_never_dims`) | any other branch. The branch `-input` gives output zero; the branch `relu(-input)` sends every all-negative input to zero (**measured**, controls; the arithmetic is one line) |
| Length between `1 - slope_limit` and `1 + slope_limit` times the input's | any branch with that slope limit that **sends zero to zero** (`a_skip_keeps_the_size_of_the_signal_within_the_slope_of_the_branch`) | a branch with `branch(0)` not zero; a slope limit of one or more gives no lower bound |
| The gap after `depth` layers stays at least `(1 - slope_limit) ^ depth` | residual layers, the same or different, each with slope limit at most one (`with_a_skip_the_gap_is_at_least_the_kept_share_to_the_depth`, `a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth`) | a steeper branch; at slope limit one the bound is zero |
| Crossed light passes unchanged | a plate with a bypass (`crossed_plate_with_bypass_does_nothing`) | other branches |
| No two inputs are merged | **any** branch with slope limit below one (`residual_layer_merges_no_two_inputs`) | slope limit one or more |
| Full length after normalising | **any** non-zero signal (`amplifier_gives_full_strength`); under RMSNorm, any post-norm branch whose sum with the stream is not zero (`post_norm_resets_the_size`) | a signal that is exactly zero, and a divisor with a constant added |
| The output lands on the axis | a **plate** with positive overlap, then the amplifier (`plate_and_amplifier_turn_without_loss`) | negative overlap (it lands on minus the axis) |
| The stack's slope stays below `e ^ exponent` | branches with slope limit `exponent / layer_count` each (`depth_does_not_blow_up_the_slope`) | branches whose slope does not shrink with depth |

So with a gentle branch a skip cannot block (nothing is merged, and if the
branch sends zero to zero the length keeps at least the share
`1 - slope_limit`), but it can
dim: the branch `-0.5 × input` halves the length. With a branch of slope one it
can block:

```lean
theorem a_branch_of_slope_one_can_merge_two_inputs
    {Vectors : Type*} [NormedAddCommGroup Vectors]
    (input other_input : Vectors)
    (the_inputs_differ : input ≠ other_input) :
    let branch : Vectors → Vectors := fun vector => -vector
    let layer := ADD_SKIP branch
    LipschitzWith 1 branch ∧ layer input = layer other_input
      ∧ ¬ Function.Injective layer := by
```

*Read aloud:* the branch minus the input has slope one, and with the skip every
input goes to zero, so any two different inputs are merged (**proved**).

A normalisation restores the **length**, not the information: two
different inputs can leave a normaliser as the same vector.

![Length after over length before, against the angle between light and axis, from 0 to 90 degrees. A plate with a bypass falls from 2 to 1 and never goes below the line at 1. A bare plate falls from 1 to 0. The branch minus half the input is a flat line at 0.5, and the branch minus the input a flat line at 0.](which-layers-dim.png)

*Measured. The two orange lines are branches that are not plates: the first
halves every signal, the second kills every signal, skip or no skip.*

## 5. Theorem 1: depth does not blow up the slope

**Rests on 3 theorems of the repository:** `residual_layer_slope_is_at_most_one_plus_branch`, `residual_stack_slope_is_at_most_compound_growth`, `compound_growth_is_at_most_the_exponential`.

**In plain words.** Share a fixed slope budget, `exponent`, equally among
`layer_count` residual layers. The whole stack then stretches no gap by more
than `e ^ exponent`, however many layers there are (**proved**). Each layer is
no steeper than one plus its branch, and `layer_count` of them multiply.

```lean
theorem depth_does_not_blow_up_the_slope
    {branches : ℕ → Space → Space}
    {exponent : ℝ≥0}
    {layer_count : ℕ}
    (slopes_are_bounded :
      ∀ layer_index,
        LipschitzWith (exponent / layer_count) (branches layer_index))
    (input : Space)
    (other_input : Space) :
    let stack        := RUN_RESIDUAL_LAYERS branches layer_count
    let output_gap   := dist (stack input) (stack other_input)
    let input_gap    := dist input other_input
    let growth_limit := Real.exp exponent  -- the most that `layer_count` layers can stretch a gap
    output_gap ≤ growth_limit * input_gap := by

theorem residual_layer_slope_is_at_most_one_plus_branch
    (slope_is_bounded : LipschitzWith slope_limit branch) :
    let layer_slope_limit := 1 + slope_limit  -- the input passes through, the branch adds its own slope
    let layer             := ADD_SKIP branch
    LipschitzWith layer_slope_limit layer := by

theorem residual_stack_slope_is_at_most_compound_growth
    {branches : ℕ → Space → Space}
    (slopes_are_bounded :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    (layer_count : ℕ) :
    let stack_slope_limit := (1 + slope_limit) ^ layer_count  -- every layer can add `1 + slope_limit`
    let stack             := RUN_RESIDUAL_LAYERS branches layer_count
    LipschitzWith stack_slope_limit stack := by

theorem compound_growth_is_at_most_the_exponential
    {exponent : ℝ}
    (exponent_nonneg : 0 ≤ exponent)
    (layer_count : ℕ) :
    let layer_growth := 1 + exponent / layer_count  -- each layer grows by its share of the exponent
    let stack_growth := layer_growth ^ layer_count
    let exp_growth   := Real.exp exponent
    stack_growth ≤ exp_growth := by
```

*Read aloud:* one residual layer is at most one plus its branch's slope limit
steep; a stack of them is at most the product; and the product of
`layer_count` factors `1 + exponent / layer_count` never passes `e` to the
power `exponent`.

**Why it is true.** The layer's output gap is at most the
input gap plus the branch gap, so it is at most `1 + slope_limit` times the input gap. Stacking
multiplies these factors. Then `1 + share <= exp(share)`, raised to the power
`layer_count`, gives the exponential.

![Two panels. Left, slope budget 2: the largest stretch of a small gap against the number of layers. Skip stacks with aligned branches climb from 3.0 to 7.33 just below the line e squared, those with random branches stay below 3.4, and the control with 1.5 times the budget climbs to 19.7. Right: the same branches without the skip collapse towards zero.](stretch-against-depth.png)

*Measured, 4 dimensions, 4000 pairs of close inputs for each depth, one draw.
Branches `(2 / layer_count) × tanh(matrix × input)`. With the same matrix in
every layer the stretch reaches 7.332 at 256 layers, under `e^2 = 7.389`. With
random rotations it is at most 3.40. The control with 1.5 times the budget
reaches 19.74. Without the skip, the same branches stretch by `1.5e-5` at 8
layers and `3.6e-15` at 16.*

> **Key takeaway.** Give each of many residual branches a small slope and the whole stack stays gentle at any depth.

A plain stack of copies of a layer with slope limit `slope_limit` brings two
inputs within `slope_limit ^ depth` of their distance (**proved**,
`without_a_skip_the_gap_is_at_most_the_slope_to_the_depth`, Section 10). For
layers that differ it is **argued**: compose the bounds.

## 6. Theorem 2: with an amplifier the loss is gone

**Rests on 2 theorems of the repository:** `plate_and_amplifier_turn_without_loss`, `plate_keeps_length_of_the_overlap`.

**In plain words.** Send full-strength light that starts along the first axis through any number of plates, each
turned less than a right angle from the last, with an amplifier after each. It
comes out along the last axis at full strength (**proved**). Without
amplifiers the length left is the product of the cosines.

```lean
theorem amplified_plates_lose_nothing
    {axes : PlateAxes Space}
    (axes_have_length_one : ∀ plate_index, ‖axes plate_index‖ = 1)
    (each_turn_is_under_a_right_angle :
      ∀ plate_index,
        0 < inner ℝ (axes (plate_index + 1)) (axes plate_index))
    (plate_count : ℕ) :
    let light_after_plates := PASS_THROUGH_NORMED_PLATES axes plate_count
    let last_axis          := axes plate_count
    light_after_plates = last_axis := by

theorem plate_and_amplifier_turn_without_loss
    (axis_has_length_one : ‖axis‖ = 1)
    (turn_is_under_a_right_angle : 0 < inner ℝ axis light) :       -- a positive overlap: less than 90 degrees from the axis
    let light_after_plate     := PASS_THROUGH_PLATE axis light
    let light_after_amplifier := RENORMALIZE light_after_plate
    light_after_amplifier = axis := by

theorem plate_keeps_length_of_the_overlap
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space) :
    let strength_after_plate := ‖PASS_THROUGH_PLATE axis light‖
    let size_of_overlap      := |inner ℝ axis light|               -- for light of strength 1 this is `|cos(angle to the axis)|`
    strength_after_plate = size_of_overlap := by
```

*Read aloud:* if each axis has a positive overlap with the one before, the
light after the plates and amplifiers is exactly the last axis; one plate and
amplifier turn any light of positive overlap onto the axis; and a plate alone
leaves light as long as the overlap (Malus's law).

**Why it is true.** After a plate the light is the overlap times the axis, of
length the size of the overlap. The amplifier divides by that length. If the
overlap is positive, what is left is the axis. The stack is an induction: the
light arrives on the last axis, so one more step puts it on the next.

![Two panels. Left, length of the light through 30 plates each turned 0.5 radian, log scale: the bare plate falls to 0.020, the amplified plate stays at 1, the plate with a bypass grows to 34 million. Right, distance from each plate's axis at full strength against the number of plates, each turned 20 degrees: bare plates drift further at every plate, up to about 0.5, and amplified plates stay at zero (lower is better).](amplifier-turns-without-loss.png)

*Measured. Over 200 random stacks of 40 plates in 8 dimensions, the worst
distance of the end from the last axis was `3.9e-16`. Controls: one turn of 100
degrees, or a negative overlap, gave the opposite of the axis (distance 2).*

> **Key takeaway.** With an amplifier, the size of each turn stops mattering, as long as each is under a right angle.

## 7. Theorem 3: full strength from any overlap, nothing from nothing

**Rests on 2 theorems of the repository:** `amplifier_gives_full_strength`, `plate_keeps_length_of_the_overlap` (the other statements here use `crossed_plate_blocks` and `amplifier_of_nothing_is_nothing`).

**In plain words.** Any light that gets through a plate at all, with either
sign, is brought back to length one. Light that a crossed plate blocked stays
dark: there is nothing to amplify (**proved**).

```lean
theorem plate_and_amplifier_give_full_strength
    (axis_has_length_one : ‖axis‖ = 1)
    (light_is_not_crossed : inner ℝ axis light ≠ 0) :
    let light_after_plate := PASS_THROUGH_PLATE axis light
    let strength_after    := ‖RENORMALIZE light_after_plate‖
    strength_after = 1 := by

theorem amplifier_gives_full_strength
    (light_is_not_zero : light ≠ 0) :                              -- there has to be some light to amplify
    let strength_after := ‖RENORMALIZE light‖
    strength_after = 1 := by

theorem amplifier_cannot_raise_the_dead
    (light_is_crossed : inner ℝ axis light = 0) :
    let light_after_plate     := PASS_THROUGH_PLATE axis light
    let light_after_amplifier := RENORMALIZE light_after_plate
    light_after_amplifier = 0 := by

theorem crossed_plate_blocks
    (light_is_crossed : inner ℝ axis light = 0) :                  -- no overlap: the light is at a right angle to the axis
    let light_after_plate := PASS_THROUGH_PLATE axis light
    light_after_plate = 0 := by

theorem amplifier_of_nothing_is_nothing :
    let no_light : Space := 0
    RENORMALIZE no_light = 0 := by
```

*Read aloud:* any non-zero overlap ends at length one; any non-zero light is
amplified to length one; crossed light ends at nothing.

**Why it is true.** Dividing a non-zero vector by its length gives length one.
A crossed plate outputs the zero vector, and Lean's convention that one over
zero is zero sends it to zero. A real amplifier would have to make the same
choice.

![Length that comes out against the angle between light and axis from 0 to 180 degrees. The bare plate follows the size of the cosine, falling to 0 at 90 degrees. The plate and amplifier is at 1 everywhere except exactly 90 degrees. A divisor with 1e-5 added is indistinguishable from it on this scale.](full-strength-at-every-angle.png)

*Measured: lengths from `1e-8` to `1e8` came out as 1 within `3.3e-16`. Two
limits of real arithmetic. At 90 degrees the computed cosine is `6e-17`, not 0,
and the amplifier gave length 1: exact crossing does not survive rounding. A
divisor with `1e-5` added gives a shadow of length `1e-6` back at length 0.091,
not 1. The control `light / (length + 1)` misses length 1 by at least 0.5.*

> **Key takeaway.** An amplifier keeps what survives from fading. It cannot bring back what was blocked.

## 8. Theorem 4: a plate with a bypass never dims

**Rests on 1 theorem of the repository:** `squared_length_after_a_plate_with_bypass`.

**In plain words.** A bare plate can only lose length. A plate with a bypass
can only gain it: its squared length is the old one plus three times the
squared overlap (**proved**). A crossed plate with a bypass does nothing, so no
single **plate** with a bypass can kill the signal. A general branch can (see
Section 4).

```lean
theorem squared_length_after_a_plate_with_bypass
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space) :
    let overlap                 := inner ℝ axis light
    let squared_strength_before := ‖light‖ ^ 2
    let squared_strength_after  :=
      ‖PASS_THROUGH_SKIP_PLATE axis light‖ ^ 2
    squared_strength_after
      = squared_strength_before + 3 * overlap ^ 2 := by            -- the part along the axis doubles: `2 ^ 2 - 1 ^ 2 = 3`

theorem plate_with_bypass_never_dims
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space) :
    let strength_before := ‖light‖
    let strength_after  := ‖PASS_THROUGH_SKIP_PLATE axis light‖
    strength_before ≤ strength_after := by

theorem crossed_plate_with_bypass_does_nothing
    (light_is_crossed : inner ℝ axis light = 0) :
    let light_after_plate := PASS_THROUGH_SKIP_PLATE axis light
    light_after_plate = light := by                                -- nothing goes through, so only the bypassed light is left
```

*Read aloud:* the squared length after is the squared length before plus three
times the squared overlap; so it is never shorter; and crossed light passes
unchanged.

**Why it is true.** The part of the light along the axis is counted twice, the
part across it once. So the squared length is the across part plus four times
the along part, which is the old squared length plus three times the along
part.

![Squared length after a plate over squared length before, against the share of the light along the axis, for 2,000 random lights. The plate with a bypass lies on the line one plus three times the share, never below one; the bare plate lies on the share itself, always below one.](a-bypass-never-dims.png)

*2,000 random lights and axes in 8 dimensions, one seed. The largest miss from the line is
`9e-16`: true by construction, since the graph computes what the theorem states. The control,
the bare plate, always loses length. The graph in Section 4 shows the same over many layers.*

*Measured, 5000 random lights in 2 to 16 dimensions: the identity holds to a
relative error of `5.4e-16`, no draw got shorter, and crossed light changed by
at most `8.9e-16`. Control: an axis of length 1.5 breaks the identity (mean
relative error 0.20).*

> **Key takeaway.** A plate with a bypass never makes the signal shorter. This is a fact about plates, not about skips in general.

## 9. Theorem 5: the light turns part of the way and never arrives

**Rests on 2 theorems of the repository:** `part_along_the_axis_doubles`, `rest_is_left_as_it_was`.

**In plain words.** A bare plate snaps the light onto its axis. A plate with a
bypass doubles the part along the axis and leaves the rest. After many such
plates with the same axis the rest is still there (**proved**). If the overlap is positive and the light
is off the axis, it leans towards the axis at every plate and never reaches
it: the tangent of the angle left is halved each time (**proved**, below). Crossed light does not move
at all, and light with a negative overlap leans towards minus the axis (**argued**).

```lean
theorem bypass_plates_get_closer_and_never_arrive
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (plate_count : ℕ) :
    let light_after          :=
      (PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light
    let off_axis_part_before := light - PASS_THROUGH_PLATE axis light
    let off_axis_part_after  :=
      light_after - PASS_THROUGH_PLATE axis light_after
    off_axis_part_after = off_axis_part_before := by               -- only the part along the axis grows: never fully aligned

theorem part_along_the_axis_after_many_bypass_plates
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (plate_count : ℕ) :
    let overlap_before := inner ℝ axis light
    let light_after    :=
      (PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light           -- `^[plate_count]`: the plate applied that many times
    let overlap_after  := inner ℝ axis light_after
    overlap_after = 2 ^ plate_count * overlap_before := by         -- doubled once at each plate

theorem part_along_the_axis_doubles
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space) :
    let overlap_before := inner ℝ axis light
    let overlap_after  :=
      inner ℝ axis (PASS_THROUGH_SKIP_PLATE axis light)
    overlap_after = 2 * overlap_before := by                       -- once from the bypass, once through the plate

theorem rest_is_left_as_it_was
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space) :
    let light_after          := PASS_THROUGH_SKIP_PLATE axis light
    let off_axis_part_before := light - PASS_THROUGH_PLATE axis light  -- the light minus its shadow on the axis
    let off_axis_part_after  :=
      light_after - PASS_THROUGH_PLATE axis light_after
    off_axis_part_after = off_axis_part_before := by
```

*Read aloud:* the part off the axis after any number of plates is what it was;
the overlap has been multiplied by two for each plate; one plate doubles the
overlap; and one plate leaves the off-axis part alone.

**Why it is true.** The plate only produces light along the axis, so the bypass
adds only along the axis. The off-axis part is never touched, and the along
part is doubled once at each plate.

![Two panels for light starting 60 degrees from the axis. Left: the angle left against plates passed falls 60, 40.9, 23.4, 12.2, 6.2 degrees and stays above zero. Right: the turn made at each plate is 19.1, 17.5, 11.2, 6.0, 3.1 degrees and keeps shrinking.](turning-part-of-the-way.png)

*Measured. Over 20 plates the overlap was `2^count` times the start to
`5.6e-16`, and the tangent ratio was 0.5 to `3.9e-13`. The turns are not equal:
the first is 1.71 times the third. Control: five different axes changed the
off-axis part (by 1.99 times its own size).*

```lean
theorem the_angle_after_bypass_plates_halves_its_tangent_and_never_reaches_zero
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (overlap_is_positive : 0 < inner ℝ axis light)
    (the_light_is_off_the_axis : light - PASS_THROUGH_PLATE axis light ≠ 0)
    (plate_count : ℕ) :
    let light_after := (PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light
    Real.tan (angle axis light_after)
        = Real.tan (angle axis light) / 2 ^ plate_count
      ∧ 0 < angle axis light_after := by
```

*Read aloud:* for light with a positive overlap that is off the axis, the
tangent of the angle left after `plate_count` plates is the tangent at the start
divided by `2^plate_count`, and the angle is never zero.

**Why it is true.** The tangent is the length off the axis over the length
along it. The first never changes and the second doubles at each plate. A
positive number halved any number of times is still positive.

Without normalisation the bypassed light also grows without limit: the part
along the axis is `2^count` times its start, when the overlap is not zero.

```lean
theorem the_length_after_bypass_plates_grows_without_limit
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (overlap_is_not_zero : inner ℝ axis light ≠ 0) :
    let length_after := fun plate_count : ℕ =>
      ‖(PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light‖
    Tendsto length_after atTop atTop := by
```

*Read aloud:* unless the light is crossed with the axis, its length after the
plates grows past every bound (**proved**).

> **Key takeaway.** A bypass plate never discards the part off its axis; it only adds along the axis.

## 10. Theorem 6: a gentle branch merges nothing and never turns

**Rests on 1 theorem of the repository:** `skip_keeps_points_apart` (and `residual_layer_always_rises` for the last statement).

**In plain words.** If the branch has slope limit below one, the skip keeps two
outputs at least `1 - slope_limit` times as far apart as their inputs, so no two
inputs give the same output. With one input such a layer is always rising: it
never turns (**proved**). A fold merges inputs; a skip with a gentle branch
cannot.

```lean
theorem skip_keeps_points_apart
    (slope_is_bounded : LipschitzWith slope_limit branch)
    (input : Space)
    (other_input : Space) :
    let kept_share : ℝ := 1 - slope_limit  -- the skip keeps all, the branch can undo at most `slope_limit`
    let input_gap      := dist input other_input
    let output_gap     := dist (ADD_SKIP branch input)
                          (ADD_SKIP branch other_input)
    kept_share * input_gap ≤ output_gap := by

theorem residual_layer_merges_no_two_inputs
    (slope_is_bounded : LipschitzWith slope_limit branch)
    (slope_limit_lt_one : slope_limit < 1) :
    let layer := ADD_SKIP branch
    Function.Injective layer := by

theorem residual_layer_always_rises
    {branch : RealFunction}
    (slope_is_bounded : LipschitzWith slope_limit branch)
    (slope_limit_lt_one : slope_limit < 1) :
    let layer := ADD_SKIP branch
    StrictMono layer := by

theorem residual_layer_never_turns
    {branch : RealFunction}
    (slope_is_bounded : LipschitzWith slope_limit branch)
    (slope_limit_lt_one : slope_limit < 1) :
    let layer := ADD_SKIP branch
    NEVER_TURNS layer := by
```

*Read aloud:* outputs are at least one minus the slope limit as far apart as
inputs; so a limit below one merges nothing; with one input the layer rises; so
it never turns.

**Why it is true.** The branch can undo at most `slope_limit` of the input gap,
and the skip keeps all of it. What is left is positive when the limit is below
one.

![Output gap over input gap against the slope limit of the branch. The largest measured ratio lies on the line one plus slope. The smallest lies on one minus slope up to a slope of 1, where it reaches zero, and stays near zero, between 0.04 and 0.05, above it.](gap-ratio-against-branch-slope.png)

*Measured, 4 dimensions, 20,000 pairs for each slope. At slopes 0.1 to 0.9 the
smallest ratio was 0.9, 0.7, 0.5, 0.3 and 0.1, the bound itself (the branch
points back at the input). Control: at slope 2 the smallest ratio was 0.040,
and with one input the layer `x + 2 sin(x)` has falling stretches, while
slopes 0.1, 0.5 and 0.9 have none.*

So a turn has to be bought in the branch: with a single input, the output can
fall only where the branch has slope below minus one (**argued**: the slope of
the layer is one plus the slope of the branch). The theorem needs the slope
limit below one everywhere; a statement about where a steeper branch turns the
layer is not in Lean.

> **Key takeaway.** A residual network keeps the signal by default. It can only merge or turn through branches that are steep enough.

### The size of the signal

**Rests on 2 theorems of the repository:** `skip_keeps_points_apart`, `residual_layer_slope_is_at_most_one_plus_branch`.

**In plain words.** If the branch sends zero to zero and has slope limit
`slope_limit`, the output of the residual layer is between `1 - slope_limit`
and `1 + slope_limit` times as long as its input (**proved**).

```lean
theorem a_skip_keeps_the_size_of_the_signal_within_the_slope_of_the_branch
    (slope_is_bounded : LipschitzWith slope_limit branch)
    (the_branch_sends_zero_to_zero : branch 0 = 0)
    (input : Space) :
    (1 - slope_limit) * ‖input‖ ≤ ‖ADD_SKIP branch input‖
      ∧ ‖ADD_SKIP branch input‖ ≤ (1 + slope_limit) * ‖input‖ := by
```

*Read aloud:* for a branch that sends zero to zero, the layer changes the
length of the signal by at most the slope limit, up or down.

**Why it is true.** Take the second input to be zero. The layer then sends it
to zero, so the gap between the two outputs is the length of the output. The
two gap bounds above are the two length bounds. Without `branch(0) = 0` the
second output is not zero, and the gap is no longer a length.

![Length out over length in against the slope limit of the branch. The smallest and largest measured ratios lie inside the two dashed bounds one minus slope and one plus slope. The control, a branch that does not send zero to zero, has one cross near zero and one in the thousands.](size-of-the-signal.png)

*Measured, 4 dimensions, 6 matrices, 4000 inputs each, seed 1: at slopes 0.1 to 0.9 the smallest ratio was 0.9,
0.7, 0.5, 0.3 and 0.1 and the largest 1.1, 1.3, 1.5, 1.7 and 1.9, on the bounds
to within `2e-9`. At slope 1 the smallest was `1.1e-9`: no lower bound is left.
Control, slope 0.5 with a constant of length 1 added: the ratio runs from 0 (at
the input the layer sends to zero) to about 10,000 (at tiny inputs).*

> **Key takeaway.** A gentle branch that leaves zero alone can change the size of the signal only by its slope limit.

### Depth with and without the skip

**Without the skip: rests on no other theorem of the repository**, only on Mathlib. **With the skip: rests on 1**, `skip_keeps_points_apart`.

**In plain words.** Repeat one layer `depth` times. Without a skip, a layer of
slope limit `slope_limit` leaves two inputs at most `slope_limit ^ depth` times
as far apart as they were: below one, the gap dies. With the skip and a branch
of slope limit at most one, the gap is at least `(1 - slope_limit) ^ depth`
times what it was (**proved**). Below one, it is never zero.

```lean
theorem without_a_skip_the_gap_is_at_most_the_slope_to_the_depth
    {layer : Space → Space}
    (slope_is_bounded : LipschitzWith slope_limit layer)
    (depth : ℕ)
    (input other_input : Space) :
    dist (layer^[depth] input) (layer^[depth] other_input)
      ≤ (slope_limit : ℝ) ^ depth * dist input other_input := by

theorem with_a_skip_the_gap_is_at_least_the_kept_share_to_the_depth
    (slope_is_bounded : LipschitzWith slope_limit branch)
    (the_slope_is_at_most_one : slope_limit ≤ 1)
    (depth : ℕ)
    (input other_input : Space) :
    (1 - (slope_limit : ℝ)) ^ depth * dist input other_input
      ≤ dist ((ADD_SKIP branch)^[depth] input) ((ADD_SKIP branch)^[depth] other_input) := by
```

*Read aloud:* a plain stack shrinks a gap at least at the rate of the slope
limit; a residual stack shrinks it at most at the rate of the kept share.

**Why it is true.** Each plain layer multiplies the gap by at most
`slope_limit`. Each residual layer multiplies it by at least
`1 - slope_limit`, the lower bound on gaps of `skip_keeps_points_apart`. Do it `depth`
times.

![Output gap over input gap against the number of layers, log axis. The dashed line is 0.5 to the power depth. The largest ratio of the plain stack lies on or below it and the smallest ratio of the residual stack on or above it. The controls cross the line: a plain stack of slope 1.5 lies above it and a residual stack with branch slope 0.9 falls below it.](gap-against-depth.png)

*Measured, 4 dimensions, slope 0.5, 1 to 30 layers, 4000 pairs for each of 6
matrices, seed 1: at 30 layers the smallest ratio with the skip and the
largest without it are both `9.3e-10`, which is `0.5 ^ 30`, so the orange dots
cover the blue ones. Controls: a plain stack of slope 1.5 reaches `1.5e5`, and
a skip with branch slope 0.9 falls to `1.0e-30`, both on the wrong side of
`0.5 ^ depth`.*

#### Layers that differ

**Rests on 1 theorem of the repository:** `skip_keeps_points_apart`.

**In plain words.** The layers need not be copies. With `layer_count` residual
layers whose branches all have slope limit at most `slope_limit`, at most one,
the gap between two outputs is at least `(1 - slope_limit) ^ layer_count` of
the gap between the inputs (**proved**). The matching ceiling,
`(1 + slope_limit) ^ layer_count`, is
`residual_stack_slope_is_at_most_compound_growth` of Section 5.

```lean
theorem a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth
    {branches : ℕ → Space → Space}
    (slopes_are_bounded :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    (the_slope_is_at_most_one : slope_limit ≤ 1)
    (layer_count : ℕ)
    (input other_input : Space) :
    (1 - (slope_limit : ℝ)) ^ layer_count * dist input other_input
      ≤ dist (RUN_RESIDUAL_LAYERS branches layer_count input)
          (RUN_RESIDUAL_LAYERS branches layer_count other_input) := by
```

*Read aloud:* a stack of different gentle residual layers shrinks a gap at most
at the rate of the kept share.

**Why it is true.** Each layer keeps at least `1 - slope_limit` of the gap it is
given, and the shares multiply.

![Output gap over input gap against the number of layers, log axis. A shaded band, the gap ratios of ten stacks of 30 different random branches of slope 0.5, stays between the dashed lines 0.5 to the depth and 1.5 to the depth. One control, slope 3 in every layer, runs above the upper line. The other, one layer of slope 1 at layer 15, follows the lower line up to layer 14 and then drops to zero.](gap-against-depth-different-layers.png)

*Measured, 4 dimensions, 10 stacks of 30 layers, 4000 pairs each, seed 2: at 30
layers the gap ratios run from 0.016 to 90, between `0.5 ^ 30 = 9.3e-10` and
`1.5 ^ 30 = 1.9e5`. At every depth the smallest ratio was at least 1.07 times
the floor and the largest at most 0.99 times the ceiling. Controls: slope 3 in
every layer reaches `1.1e9` at 30 layers, above the ceiling; one layer of slope
1 among layers of slope 0.5 brings the gap to zero, below the floor.*

The two rates are both `0.5 ^ depth` at slope 0.5, one a ceiling and one a
floor. A floor that shrinks with depth is not a promise that a deep signal
stays large (**argued**: it only says it is not zero).

> **Key takeaway.** Without a skip, `slope_limit ^ depth` is the most a gap can keep for copies
> of one layer. With a skip and a branch slope of at most one, `(1 - slope_limit) ^ depth` is the
> least, even when the layers differ.

## 11. Theorem 7: the memory cell is a skip through time

**The product rests on no other theorem of the repository.** `gate_never_moves_two_memories_apart` rests on `cell_slope_is_the_forget_gate`.

**In plain words.** One step of the memory cell of an LSTM keeps a share
`forget_gate` of the cell and adds something new. The slope per step is that
share: never above one for a gate between zero and one, and exactly one with
the gate open. Over many steps the gates multiply (**proved**).

```lean
theorem memory_gap_after_many_steps_is_product_of_gates
    (forget_gates : ℕ → ℝ)
    (input_gates : ℕ → ℝ)
    (candidates : ℕ → ℝ)
    (step_count : ℕ)
    (cell : ℝ)
    (other_cell : ℝ) :
    let new_gap     :=
      RUN_CELL forget_gates input_gates candidates step_count cell
        - RUN_CELL forget_gates input_gates candidates step_count other_cell
    let all_forgets := ∏ i ∈ Finset.range step_count, forget_gates i
    let old_gap     := cell - other_cell
    new_gap = all_forgets * old_gap := by

theorem cell_slope_is_the_forget_gate
    {forget_gate : ℝ}
    (forget_gate_nonneg : 0 ≤ forget_gate)
    (input_gate : ℝ)
    (candidate : ℝ)
    (cell : ℝ)
    (other_cell : ℝ) :
    let new_gap := |UPDATE_CELL forget_gate input_gate candidate cell
                    - UPDATE_CELL forget_gate input_gate candidate other_cell|
    let old_gap := |cell - other_cell|
    new_gap = forget_gate * old_gap := by

theorem gate_never_moves_two_memories_apart
    {forget_gate : ℝ}
    (forget_gate_nonneg : 0 ≤ forget_gate)
    (forget_gate_le_one : forget_gate ≤ 1)
    (input_gate : ℝ)
    (candidate : ℝ)
    (cell : ℝ)
    (other_cell : ℝ) :
    let new_gap := |UPDATE_CELL forget_gate input_gate candidate cell
                    - UPDATE_CELL forget_gate input_gate candidate other_cell|
    let old_gap := |cell - other_cell|
    new_gap ≤ old_gap := by

theorem open_gate_is_a_skip_through_time
    (input_gate : ℝ)
    (candidate : ℝ)
    (cell : ℝ)
    (other_cell : ℝ) :
    let new_gap := UPDATE_CELL 1 input_gate candidate cell
                   - UPDATE_CELL 1 input_gate candidate other_cell
    let old_gap := cell - other_cell
    new_gap = old_gap := by
```

*Read aloud:* after many steps the gap between two memories is the product of
all the gates times the starting gap; one step multiplies it by the gate; a
gate at most one never widens it; and an open gate carries it unchanged.

**Why it is true.** The new candidate is the same for both memories and
cancels, leaving the gate times the old difference.

![The gap between two memories over 50 steps, log scale. With forget gate 0.9 it falls to 0.0052, with 1.0 it stays at 1, with 1.1 it climbs to 117.](memory-gap-through-time.png)

*These checks are by construction (the code is the formula) and are not
evidence. The graph draws the theorem. The control, a gate of 1.1, is outside
the hypothesis of `gate_never_moves_two_memories_apart`, and the gap grows.*

An open gate is how an LSTM avoids the fading of the chapter [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) (**argued**: the
theorem is about the cell only, not the whole recurrent network).

> **Key takeaway.** The gap between two memories is multiplied by each forget gate on the way.

## 12. Theorem 8: RMSNorm restores the size, for any branch

**Rests on 2 theorems of the repository:** `root_mean_square_after_rms_norm_equals_one` and `scaling_a_vector_scales_its_root_mean_square`.

**In plain words.** RMSNorm divides a vector by its root mean square. Its
output does not change when the input is multiplied by a positive number, and
for a non-zero input it has root mean square one. A block that normalises the sum
(**post-norm**) therefore has output of size one when that sum is not zero. A block that
normalises inside the branch (**pre-norm**) leaves the skip path alone: what
the branch adds does not depend on the size of the stream (**proved**, for any
branch).

```lean
theorem post_norm_resets_the_size
    [Nonempty Entries]
    (branch : NormBranch Entries)
    {stream : EntryVector Entries}
    (sum_ne_zero : stream + branch stream ≠ 0) :
    let block_rms := GET_ROOT_MEAN_SQUARE (APPLY_POST_NORM_BLOCK branch stream)
    block_rms = 1 := by

theorem rms_norm_forgets_the_scale
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (vector : EntryVector Entries) :
    let normalised_scaled := NORMALIZE_BY_RMS (scale • vector)
    let normalised        := NORMALIZE_BY_RMS vector
    normalised_scaled = normalised := by

theorem root_mean_square_after_rms_norm_equals_one
    [Nonempty Entries]
    {vector : EntryVector Entries}
    (vector_ne_zero : vector ≠ 0) :
    let normalised_rms := GET_ROOT_MEAN_SQUARE (NORMALIZE_BY_RMS vector)
    normalised_rms = 1 := by

theorem pre_norm_leaves_the_skip_path_alone
    (branch : NormBranch Entries)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (stream : EntryVector Entries) :
    let scaled_block   := APPLY_PRE_NORM_BLOCK branch (scale • stream)
    let carried_scale  := scale • stream + branch (NORMALIZE_BY_RMS stream)
    scaled_block = carried_scale := by
```

*Read aloud:* when the sum is not zero, a post-norm block's output has root mean square one;
RMSNorm forgets a positive scale; a non-zero vector leaves it with root mean square one; and scaling the
stream of a pre-norm block scales only the carried part.

**Why it is true.** The root mean square scales with the vector, so the scale
cancels in the division.

![Root mean square against the scale of the incoming stream, log axes. The stream grows with the scale. The pre-norm output is flat for small scales and follows the stream for large ones. What the pre-norm branch adds is a flat line. The post-norm output is flat at 1.](rms-norm-sizes.png)

*Measured, 16 entries, 500 draws, scales `1e-3` to `1e3`: the output moved by
`8.9e-16` under a change of scale, and the pre-norm identity held to `2.2e-15`.
Control: with 1 added to the divisor the output changed by 1.81.*

> **Key takeaway.** Post-norm resets the size of the stream; pre-norm makes only the branch ignore it.

## 13. Theorem 9: even turns lose least (bare plates)

**Rests on no other theorem of the repository**, only on Mathlib.

**In plain words.** Plates that each turn by at most a quarter turn keep the
most length when all turn by the average angle (**proved**). This is about
**bare** plates.

```lean
theorem equal_turns_keep_the_most
    {Plates : Type*}
    (plates : Finset Plates)
    (plates_nonempty : plates.Nonempty)
    (turn : Plates → ℝ)
    (turns_within_quarter :
      ∀ plate ∈ plates, turn plate ∈ Set.Icc (-(PI / 2)) (PI / 2)) :
    let plate_count     := plates.card
    let kept_by_turns   := ∏ plate ∈ plates, cos (turn plate)
    let average_turn    := (∑ plate ∈ plates, turn plate) / plate_count
    let kept_by_average := cos average_turn ^ plate_count
    kept_by_turns ≤ kept_by_average := by
```

*Read aloud:* the product of the cosines of the turns is at most the cosine of
the average turn, raised to the number of plates.

**Why it is true.** The geometric mean is at most the arithmetic mean, and the
cosine curves downwards on a half turn, so the mean of the cosines is at most
the cosine of the mean.

![Length kept by uneven turns against length kept by equal turns, for 10,000 random lists of turns: every dot lies on or below the diagonal.](even-turns-keep-most.png)

*Measured: over 10,000 lists of 2 to 20 turns the product never exceeded the
even-turn value. Control: turns of 0, 0, 180, 180 degrees break it by 1.*

A network with skip connections is often described as turning its signal a
little at each layer, which this theorem would favour (**argued**, and weakly:
the theorem is about bare plates, and the bypass plates of Theorem 5 turn by
unequal amounts and lose no length at all).

> **Key takeaway.** For a fixed number of bare plates and a fixed total turn, equal turns lose least. It says nothing directly about residual networks.

## 14. What the theorems do not reach: three measurements

**H1, training (predicted: skip with norm has under half the test error of a
plain net at depth 64).** ReLU nets of width 64, He initialisation, Adam
`1e-3`, 2000 steps, target `sin(3a) × cos(3b)`, seeds 0, 1, 2. "Norm" divides
by the root mean square before each branch.

| depth | net | test mean squared error (mean) | root (vertical error) | the three seeds |
|---|---|---|---|---|
| 4 | plain | 0.00026 | 0.016 | 0.00031, 0.00028, 0.00018 |
| 4 | skip | 0.0027 | 0.052 | 0.0037, 0.0028, 0.0016 |
| 4 | norm | 0.00036 | 0.019 | 0.00043, 0.00031, 0.00035 |
| 4 | skip and norm | 0.00070 | 0.026 | 0.0011, 0.00056, 0.00046 |
| 64 | plain | 0.082 | 0.29 | 0.25, 0.00070, 0.000083 |
| 64 | skip | 7.6e28 | 2.8e14 | 1.4e26, 9.7e28, 1.3e29 |
| 64 | norm | 0.25 | 0.50 | 0.25, 0.26, 0.25 |
| 64 | skip and norm | 0.018 | 0.13 | 0.0063, 0.046, 0.0018 |

![Three panels. Test error against training step (lower is better) at 4 layers, where the four nets all learn and plain is lowest; at 64 layers, where skip without norm is far off the top, norm alone is flat, and plain and skip with norm are low; and activation size against layer at initialisation, where skip alone grows about ten millionfold and skip with norm about fifteenfold.](deep-networks-with-and-without.png)

*Measured.* The ratio of the means at depth 64 is 0.22, so **H1 held by the
rule written down before the run**. It should not be read as support: the mean
of the plain nets is large because one seed of three did not learn, and the
other two plain seeds did better than every skip-with-norm seed. Three seeds
and one small task do not show that the two tricks are needed here
(**open**).

**H2, growth (predicted: a skip alone grows by over 100 from layer 1 to layer
32, skip with norm by under 20): held.** The factors were 9.9 million for skip,
15 for skip with norm, 0.67 for plain and 0.91 for norm alone (**measured**, 3
seeds). This is why the skip-only net of the table failed.

**H3, batch normalisation (predicted: it is a different operation): held.**
After batch normalisation of 32 examples of 16 features, the root mean square
of one example varied across examples (standard deviation 0.19), and the first
example's output moved by up to 1.67 when the other 31 were replaced. Under
RMSNorm it moved by 0 (**measured**, one draw).

## 15. What to do with it

- **Normalise a deep residual network.** A skip without norm grew its
  activations ten millionfold over 32 layers and failed to train
  (**measured**, 3 seeds; this setup only).
- **Keep branches gentle if depth is large.** A budget shared as
  `exponent / layer_count` keeps the stack's slope below `e ^ exponent`
  (**proved**). Nothing here enforces that budget in training (**open**).
- **Do not rely on a skip to protect a signal against any branch.** It does so
  for plates (**proved**); a branch of slope one can cancel the input
  (**measured**, control).
- **Do not expect normalisation to revive a dead unit.** Nothing in, nothing out
  (**proved**), and a divisor with a constant added does not restore tiny
  signals to full length (**measured**).
- **Do not assume the tricks are needed.** At depth 4 the plain net was best,
  and at depth 64 two of three plain seeds learned well (**measured**).

## How this meets the squiggly line

Through **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)). A skip adds one to the slope limit of its branch (the chapter [Three ways to combine slope](../../a-map/combining-slope/README.md)),
and a stack of gentle ones stays inside `e ^ exponent`. A fold merges points
(the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)); a skip with a gentle branch cannot. So with one input a turn has to be bought
in the branch, where its slope is below minus one (**argued**).

## What is not shown

- **Which normalisation.** The plate statements rescale one example to length
  one, which is closest to layer normalisation and RMSNorm (**argued**). RMSNorm
  is proved in Theorem 8. Layer normalisation also subtracts the mean, and batch
  normalisation rescales each feature across a batch; neither is modelled
  (**open**).
- **ReLU branches.** A plate keeps the shadow on a line. A ReLU layer keeps the
  nearest point in a quadrant. Sections 6 to 9 are for plates; Sections 5, 10
  and 12 take any branch that meets their hypotheses.
- **Plain stacks of different layers.** With a skip, the depth bounds are proved
  for layers that differ. Without one, the ceiling `slope_limit ^ depth` is
  proved for one layer repeated only (**argued** for layers that differ).
- **Real optics.** Joining two beams and amplifying light both have costs that
  the picture leaves out. It is a picture of the arithmetic, not a design
  (**open**).
- **Plates on different axes.** The halving of the tangent and the growth of the
  length are for one axis repeated. With a new axis at each plate the part off
  one axis is not kept by the next, so there is no single tangent to follow.
- **Training.** No theorem here is about gradient descent (**open**). Section 14
  is a measurement on one small task.
- **Why designers use both.** A bypass alone lets the signal grow and an
  amplifier alone is helpless after a crossed plate. That may be why networks
  use both (**argued**, a reading).
- **The history claim** that the tricks made deep networks trainable is
  **recollected**.

## Run it yourself

```bash
python -m jupyter nbconvert --to notebook --execute --inplace book/fundamentals-skips-and-normalisation/skip-and-norm/skip_and_norm.ipynb
```

The notebook runs 73 checks, all passed: 50 that could fail, 18 controls that
could fail and 5 by construction. The section on layers that differ has its
predictions in [`PREDICTIONS-skip-and-norm-followup-2.md`](PREDICTIONS-skip-and-norm-followup-2.md). The sections for the two theorem groups added after the first run have
their own predictions in [`PREDICTIONS-skip-and-norm-followup.md`](PREDICTIONS-skip-and-norm-followup.md). It saves [`skip_and_norm_results.json`](skip_and_norm_results.json).
It takes about nine minutes with a free graphics card, much longer with a shared
one, almost all of it training.

## Check yourself

1. Light `(1, 2)` meets a plate with axis `(1, 0)` and a bypass. What comes
   out, and what is its squared length?
2. A residual branch has slope limit 0.5 and two inputs are 4 apart. Between what values must the
gap between the outputs be?
3. A layer computes `input + branch(input)` with branch `-input`. Which theorem
   of this page applies?

**Answers.** (1) The overlap is 1, the shadow `(1, 0)`, so the output is
`(2, 2)`, of squared length `8 = 5 + 3 × 1²`
(`squared_length_after_a_plate_with_bypass`). (2) Between `0.5 × 4 = 2` and
`1.5 × 4 = 6` (`skip_keeps_points_apart`,
`residual_layer_slope_is_at_most_one_plus_branch`). (3) `a_branch_of_slope_one_can_merge_two_inputs`, and
nothing protects the signal: the branch is not a plate and its slope limit is 1, not below 1. The
output is zero.

## Key takeaways

- **Theorem 1.** A shared slope budget keeps a residual stack's slope bounded at any depth.
- **Theorem 2.** With an amplifier after each plate, turns under a right angle lose nothing.
- **Theorem 3.** An amplifier restores any non-zero signal and cannot revive a zero one.
- **Theorem 4.** A plate with a bypass never shortens the signal.
- **Theorem 5.** It doubles the part along the axis, so light with a positive overlap that starts off the axis turns part of the way and never arrives.
- **Theorem 6.** A branch with slope limit below one merges nothing and, with one input, never turns.
  If it also sends zero to zero, the length changes by at most that share, and `depth` copies keep at least `(1 - slope_limit) ^ depth` of a gap (residual layers that differ do too), while a plain stack of copies keeps at most `slope_limit ^ depth`.
- **Theorem 7.** A memory cell's gap is multiplied by each forget gate.
- **Theorem 8.** Normalising the sum by RMSNorm restores the size for any branch, when the sum is not zero.
- **Theorem 9.** Among bare plates, even turns lose least.

## Our contributions

Nothing here is a new theorem: the statements are elementary facts on residual layers and
normalisation, with Lean proofs and small measurements made for this page.

- **New measurement.** At initialisation, activations of a 32-layer ReLU network with skips and no
  normalisation grew 9.9 million times from layer 1 to layer 32, against 15 times with skips and
  normalisation (3 seeds). **measured**.
- **New measurement.** At depth 64 the test mean squared error was 0.082 for a plain network and
  0.018 with skips and normalisation, but the plain mean is large because one seed of three did
  not learn; at depth 4 the plain network was best (3 seeds, one small task). **measured**.
- **New proof in Lean.** Bounds on how much of a gap survives a stack of residual layers, and the
  fact that equal turns keep the most length; the proofs checked by Lean
  (`a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth`,
  `equal_turns_keep_the_most`) were written for this book. **proved**.
- **New proof in Lean.** A branch of slope one that merges two inputs, the halving of the
  tangent after plates with a bypass, and the growth of the length
  (`the_angle_after_bypass_plates_halves_its_tangent_and_never_reaches_zero`). **proved**.
- **Known.** Residual connections, RMS normalisation and batch normalisation (He and others 2016 [@he2016deep];
  Ioffe and Szegedy 2015; Ba, Kiros and Hinton 2016).
- **Known.** The bi-Lipschitz bounds of a residual layer with a contracting branch, and the LSTM
  memory cell as a skip through time.

## Bibliography

- [@he2016deep]
- [@ioffe2015batch]
- [@ba2016layer]
