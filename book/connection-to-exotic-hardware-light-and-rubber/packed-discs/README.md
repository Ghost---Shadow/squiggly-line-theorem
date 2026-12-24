# Rubber discs packed in a frame: the pressure comes from the walls

**Proofs:** [`PackedDiscs.lean`](PackedDiscs.lean), on top of [`RubberDisc.lean`](../polarizers/RubberDisc.lean).
**Experiments:** [`packed_discs.ipynb`](packed_discs.ipynb) (predictions in [`PREDICTIONS-packed-discs.md`](PREDICTIONS-packed-discs.md)).

> **Why it matters.** Discs in a frame cannot be squeezed one at a time, which changes what there is to
> train.
>
> **Where it fits.** The end of the hardware aside, after [A plate of squeezed rubber discs: how one
> disc works](../rubber-disc-plate/README.md).

> You cannot squeeze one disc in the middle of a plate. You can only push the
> walls. The push travels through the contacts between the discs, and each
> disc's squeeze is whatever the packing makes of it. So the trainable numbers
> are the pushes on the walls, a few hundred, not two per disc.

**Where the idea comes from.** Rubber discs between polarizers, and the force chains that
show in them when they are pressed, are from [Steve Mould's video on photoelastic discs](https://www.youtube.com/watch?v=FaxbxdI64UM)
(notes in [../rubber-discs/README.md](../rubber-discs/README.md)). The models, proofs and experiments here are
this project's.

**How to read this page.** Section 1 is the idea. Section 2 fixes the notation.
Section 3 is the model as PyTorch pseudocode. Sections 4 to 6 are the facts
that can be worked out by hand, each in plain words and in Lean. Section 7 is
an example to do by hand. Section 8 says what is measured, and section 9 what
is not shown.

**Prerequisites.** [How one disc works](../rubber-disc-plate/README.md): a squeezed disc
is a wave plate with an axis (the direction of the squeeze) and a delay (how
hard).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here) or **open**.

## 1. The idea

The plates trained in the chapter [Layers as polarizers](../polarizers/README.md) give every disc its own direction and its own
force, as if each disc had its own clamp. That cannot be built (the author's
correction, 3 Dec 2026). In a plate that can be built, the discs sit packed in
a frame. Two walls of the frame are fixed. The other two are rows of small
pistons, one per disc at the wall, and each piston can be pushed with its own
force. Those pushes are the settings.

The squiggly line of the book is the curve a model draws through its settings.
Here the settings are the wall pushes, and the question is the book's usual
one: which patterns of squeeze can those few numbers reach, and which are out
of reach whatever the walls do.

## 2. Setting and notation

- **Disc.** All discs have the same size. A disc touches its neighbours and
  perhaps a wall. Each touching point is a **contact**.
- **Push.** `push[c]` is the force at contact `c`, positive when it presses.
  **Recollected:** a smooth (frictionless) contact pushes along the line between
  the two centres.
- **Direction.** `direction[c]` is the angle of contact `c` seen from the
  centre of the disc, from the row direction.
- **Squeeze.** Two numbers per disc:

      squeeze_rows     = sum(push[c] * cos(2 * direction[c]))
      squeeze_diagonal = sum(push[c] * sin(2 * direction[c]))

  **Recollected:** the average stress in a disc is the sum over its contacts of
  `push × direction ⊗ direction`, divided by the area (the Love-Weber formula
  of granular mechanics). The two numbers above are the part of that stress
  that is not the same in all directions. The angle is doubled because a push
  from the left and a push from the right squeeze the disc the same way.
- **Axis and delay.** The axis of the disc is half the angle of the point
  `(squeeze_rows, squeeze_diagonal)`, and the delay is `gain` times its
  length. **Recollected:** the delay is in proportion to the difference of the
  two principal stresses (the stress-optic law). `gain` is not known for a
  real rubber.
- **Assumed.** One disc is one uniform wave plate, as on the page for one
  disc. Contacts are linear springs that stay closed (the frame is pressed
  hard enough first). A contact cannot pull; the notebook counts the contacts
  where the model says it would.

## 3. The model, as PyTorch pseudocode

Every disc is still, so the forces on it add to zero. With linear springs that
is one linear system. Its answer is linear in the wall pushes, so it is solved
once and kept as a matrix.

```python
class PackedDiscPlate(nn.Module):
    def __init__(self, packing):                    # "square" or "honeycomb"
        centres, contacts, pistons = build_packing(packing)
        stiffness = assemble_springs(centres, contacts)       # (2 * discs, 2 * discs)
        # one column per piston: the contact pushes when that piston pushes with force 1
        self.push_per_piston = contact_pushes(stiffness, contacts, pistons)   # (contacts, pistons)
        self.to_rows = cos_two_directions(contacts)           # (discs, contacts)
        self.to_diagonal = sin_two_directions(contacts)       # (discs, contacts)
        self.raw_wall_push = nn.Parameter(torch.zeros(len(pistons)))          # the settings

    def forward(self, light):
        wall_push = F.softplus(self.raw_wall_push)            # a wall can only push
        push = self.push_per_piston @ wall_push               # every contact, linear in the walls
        squeeze_rows = self.to_rows @ push
        squeeze_diagonal = self.to_diagonal @ push
        axis_angle = 0.5 * torch.atan2(squeeze_diagonal, squeeze_rows)
        delay = torch.sqrt(squeeze_rows ** 2 + squeeze_diagonal ** 2)   # gain folded into the pushes
        return apply_wave_plate(light, axis_angle, delay)     # discs.py
```

Only the last two lines are not linear in the settings.

## 4. A straight row is its own force chain

### Theorem 1 (every contact in a pushed row carries the push). Proved.

In a straight row of smooth discs, pushed at one end by a piston and held at
the other by a fixed wall, every contact carries the piston's push.

**Idea of the proof.** A disc in the row has two contacts in the row direction,
one each side. It is still, so the two pushes are equal. Go along the row from
the piston: each contact equals the one before.

```lean
theorem every_contact_in_a_pushed_row_carries_the_push
    (push : ℕ → ℝ)
    (wall_push : ℝ)
    (number_of_discs : ℕ)
    (wall_is_first : push 0 = wall_push)
    (each_disc_is_still : ∀ disc < number_of_discs, push (disc + 1) = push disc) :
    ∀ contact ≤ number_of_discs, push contact = wall_push := by
```

So in a square packing (straight rows and straight columns) the force chains
are the rows and the columns themselves. A push on one piston loads one line of
discs and no other.

## 5. What a disc feels

### Theorem 2 (row push minus column push). Proved.

A disc in a square packing has four contacts. Left and right carry the row
push, below and above the column push. Then `squeeze_rows = 2 × (row push −
column push)` and `squeeze_diagonal = 0`.

```lean
theorem disc_in_a_square_packing_is_squeezed_by_row_push_minus_column_push
    (row_push column_push : ℝ) :
    SQUEEZE_ALONG_THE_ROWS Finset.univ
        ![row_push, row_push, column_push, column_push]
        ![0, π, π / 2, π / 2 + π]
      = 2 * (row_push - column_push)
    ∧ SQUEEZE_ALONG_THE_DIAGONAL Finset.univ
        ![row_push, row_push, column_push, column_push]
        ![0, π, π / 2, π / 2 + π]
      = 0 := by
```

Two things follow. The axis of every disc lies along the rows or along the
columns, never in between. And a disc pressed equally from both sides is not
squeezed at all.

### Theorem 3 (equal pushes from six sides do nothing). Proved.

In a honeycomb packing a disc has six neighbours, a sixth of a turn apart.
With the same push from all six, both squeeze numbers are zero, whichever way
the packing is turned.

```lean
theorem disc_pushed_equally_from_six_sides_is_not_squeezed
    (same_push first_direction : ℝ) :
    SQUEEZE_ALONG_THE_ROWS (Finset.range 6)
        (fun _ => same_push) (fun neighbour => first_direction + neighbour * (π / 3)) = 0
    ∧ SQUEEZE_ALONG_THE_DIAGONAL (Finset.range 6)
        (fun _ => same_push) (fun neighbour => first_direction + neighbour * (π / 3)) = 0 := by
```

**Idea of the proof.** The doubled angles are a third of a turn apart, and
three waves a third of a turn apart add to zero.

So even pressure shows nothing between crossed polarizers. Only the uneven
part of the pushes is seen. This is why a photograph of pressed discs shows
the chains and not the pressure (**recollected**: Majmudar and Behringer 2005).

## 6. What the walls of a square packing can and cannot set

### Theorem 4 (a row part minus a column part). Proved.

In a square packing the delay of disc `(row, column)` is `gain × 2 × (row
push − column push)`. So for the four discs at the corners of any rectangle,

    delay(r, c) − delay(r, c') − delay(r', c) + delay(r', c') = 0.

```lean
theorem square_packing_delay_is_a_row_part_minus_a_column_part
    {Row Column : Type*}
    (gain : ℝ)
    (row_push : Row → ℝ)
    (column_push : Column → ℝ)
    (delay : Row → Column → ℝ)
    (delay_follows_the_squeeze :
      ∀ row column, delay row column = gain * (2 * (row_push row - column_push column)))
    (row other_row : Row) (column other_column : Column) :
    delay row column - delay row other_column
      - delay other_row column + delay other_row other_column = 0 := by
```

### Corollary 5 (no checkerboard). Proved.

No pushes on the walls give four discs the delays `1, −1` over `−1, 1`
(`square_packing_cannot_show_a_checkerboard`). The mixed difference of a
checkerboard is 4, not 0.

### Theorem 6 (along the polarizers it is dark). Proved.

Put the rows along the first polarizer. Every axis is along a polarizer, so
the second polarizer passes no light, whatever the walls do
(`square_packing_along_the_polarizers_is_dark`, from the one-disc formula
`sin(2 × axis)² × sin(delay / 2)²`).

### Theorem 7 (on the diagonal: one row wave times one column wave). Proved.

Turn the packing an eighth of a turn against the polarizers. Then the light
that passes disc `(row, column)` is

    1/2 × (1 − exp(i × row_delay) × exp(−i × column_delay)).

```lean
theorem square_packing_on_the_diagonal_is_a_row_wave_times_a_column_wave
    (row_delay column_delay : ℝ) :
    let passed_light :=
      (PASS_THROUGH_WAVE_PLATE (π / 4) (row_delay - column_delay) ((1, 0) : ComplexLight)).2
    passed_light = (1 / 2 : ℂ) *
      (1 - Complex.exp (row_delay * Complex.I) * Complex.exp (-(column_delay * Complex.I))) := by
```

Where the row push is the larger one, the plate is a clear copy of the light minus a mask
that is a product of one list of phases down the rows and one along the columns. In the
standard words: there the mask has rank one.

**Correction (8 Dec 2026).** The first version of this page said that of the whole plate.
That was wrong. Where the column push is the larger one, the disc is squeezed along the
columns, and the light it passes has the opposite sign:

    −1/2 × (1 − exp(i × (column_delay − row_delay)))

(`disc_squeezed_along_the_columns_on_the_diagonal`, **proved**). So the whole plate is
rank one only if every row push is above every column push, or the other way round. A
trained plate mixes the two (its axis map in section 8 shows both), and is not a rank-one
mask. What does hold for every disc is the brightness:

### Theorem 8 (the brightness depends only on the difference of the two pushes). Proved.

On the diagonal, a disc passes `sin((row_delay − column_delay) / 2)²` of the light,
whichever push is larger (`disc_on_the_diagonal_passes_by_the_difference_of_its_pushes`).
The plate still has only 192 numbers for 96 by 96 discs, against 9216 delays for the
plate with one clamp per disc.

### Theorem 9 (turning a square packing only dims it). Proved.

Turn the packing by any angle `turn` against the polarizers. Every disc, squeezed along
the rows or along the columns, passes `sin(2 × turn)` times what it passes at an eighth
of a turn (`turning_a_square_packing_only_dims_it`). The picture on the screen is the
same picture, dimmer. An eighth of a turn is the brightest, and no turn is dark
(Theorem 6 is the case `turn = 0`).

### Theorem 10 (two discs with one axis add their delays). Proved.

With no gap between two plates, a disc behind a disc with the same axis is one disc whose
delay is the sum (`two_discs_with_one_axis_add_their_delays`). So two square packings
pressed face to face with their rows lined up, both squeezed the same way, are one square
packing. Whatever a stack adds has to come from the gap between the plates, where the
light spreads, or from plates turned differently.

### Why one plate is not enough and a stack is

Proofs: [`StackedPlates.lean`](StackedPlates.lean).

A plate acts on each pixel by itself: it multiplies that pixel's light by one number.
Only the gap moves light sideways. With one plate the order is *plate, then gap*. With
two it is *plate, gap, plate, gap*.

- **Theorem 11 (one plate cannot steer the light of one pixel). Proved, for any gap.**
  Light one pixel. Whatever the plate does to it, the light reaches any two points of the
  screen in the same proportion, the one the gap alone fixes
  (`one_plate_cannot_steer_the_light_of_one_pixel`). The plate can dim that pattern and
  shift its phase. It cannot move it. And in the range of pressures used here (short of a disc
  that glows, see section 9) a disc cannot add light to its pixel
  (`one_disc_only_dims_its_pixel`).
- **Theorem 12 (two plates with a gap between them can). Proved, for a toy gap on two
  pixels** that sends each pixel's light half to each. One plate and one gap: half the
  light lands on each pixel, whatever the plate
  (`one_mask_then_a_gap_splits_one_pixel_evenly`). Plate, gap, plate, gap: the first pixel
  gets `(1 + cos(difference)) / 2` of the light and the second the rest, where
  `difference` is the difference of the second plate's two phases
  (`two_masks_with_a_gap_between_steer_one_pixel`). At 0 all the light goes one way; at
  half a turn all of it goes the other.

The second plate works because it meets light that has already spread, and the second
gap turns its phases into a choice of where the light lands. In the standard words this
is a Mach-Zehnder interferometer, and stacks of phase plates with gaps are how
multi-plane light converters are built (**recollected**, no source checked here).

**What this does not show.** It is the mechanism, not the accuracy. One plate is not
powerless on a digit: a digit lights many pixels, and their light interferes after the
gap, which is how one plate reaches 0.54. The toy gap is not diffraction. Nothing here
says why the honeycomb stays at 0.18 even when stacked.

## 7. An example you can do by hand

Four discs, two rows and two columns. Row pushes 3 and 1, column pushes 2 and
0, gain 1/2.

| | column push 2 | column push 0 |
|---|---|---|
| **row push 3** | delay 3 − 2 = 1 | delay 3 − 0 = 3 |
| **row push 1** | delay 1 − 2 = −1 | delay 1 − 0 = 1 |

The mixed difference is `1 − 3 − (−1) + 1 = 0`, as Theorem 4 says. The disc
with delay −1 is squeezed along the columns: a squeeze across is a negative
squeeze (`squeeze_across_is_a_negative_squeeze`).

## 8. What is measured

All **measured** in `book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs.ipynb`; the predictions were written
first (`book/connection-to-exotic-hardware-light-and-rubber/packed-discs/PREDICTIONS-packed-discs.md`) and all four hold. The square
packing has 96 by 96 discs and 192 pistons; the honeycomb has 10505 discs and 150 pistons.

![Force chains in a square packing and in a honeycomb](packed-discs-diagram-force-chains.png)

*A few pistons pushed. Line thickness is the push at each contact. In the square packing
the push stays in its row or column (Theorem 1); in the honeycomb it runs down the two slanted lines of the packing and spreads from there.
Red contacts are the ones the model says would pull. They sit beside a pushed piston. A
real contact cannot pull, it opens, so there the model is only right if the frame is
pressed evenly first (the last graph of this section).*

![The by-hand example drawn](packed-discs-diagram-square-is-rows-minus-columns.png)

| What | Measured | Predicted |
|---|---|---|
| Solved square packing against Theorems 1, 2 and 4 | largest error 9.1e-14 | below 1e-8 |
| Honeycomb under even pressure, middle discs: delay against a push on the top alone | 0.0084 | below 0.05 |
| Honeycomb, one piston: spread at 16 rows against 8 rows | 1.89 | 1.6 to 2.4 |
| Contacts that would have to pull, random pushes | square none; honeycomb 1.0% at worst | below 5% |

![How one piston's load spreads with depth](packed-discs-one-piston-spread.png)

![Delay under even pressure and under a push on the top alone](packed-discs-even-pressure.png)

![Share of contacts that would have to pull](packed-discs-pulling-contacts.png)

"Even pressure" means the same force per length of wall. With the same force per piston
the honeycomb is not evenly pressed and the ratio is 0.42.

### Trained through the walls on the digits

**Measured** in [`packed_discs_trained.ipynb`](packed_discs_trained.ipynb):
the plate of the chapter [Layers as polarizers](../polarizers/README.md), with only the pushes on the wall pistons trained (same recipe,
data and three seeds as the earlier disc plates). Three of the four predictions hold.

![Test accuracy of the wall-pressed plates against the printed plate and the plate with one clamp per disc](packed-discs-trained-accuracy.png)

![The axis of each disc with the packing along the polarizers and turned an eighth of a turn](packed-discs-trained-diagram-turn.png)

*"Turned an eighth of a turn" means the frame of discs is turned 45 degrees against the
two polarizers (drawn here with the frame kept upright, so the red axes are what turn).
Every axis then sits halfway between the polarizers, where a disc passes the most light.
One plate of discs is used, a single layer, as in the printed plate of the chapter [Layers as polarizers](../polarizers/README.md).*

| Plate | Trained numbers | Test accuracy (higher is better) | Light on the screen |
|---|---|---|---|
| Printed polarizer plate | 9216 | 0.879 | 0.019 |
| One clamp per disc | 18432 | 0.923 | |
| Square packing, rows along the polarizer | 192 | 0.104 (chance is 0.10) | 9e-34 |
| Square packing, turned an eighth of a turn | 192 | 0.539 | 0.046 |
| Honeycomb, not turned | 150 | 0.147 | 0.001 |

- **Along the polarizers nothing happens**, as Theorem 6 says: no light, no gradient, chance.
- **Turned an eighth of a turn, 192 wall pushes read the digits at 0.54.** It is far below the plates that set every disc (0.34 below
  the printed plate), and far above chance.
- **The honeycomb is worse, not better.** I predicted the opposite. Its trained plate is
  below: the delay and the axis change slowly across the plate, and most axes lie along
  a polarizer, where a disc is dark. A reading, not tested: the push spreads as it
  travels, so the walls can only set smooth patterns in the middle of the plate. Turned an
  eighth of a turn the honeycomb scores 0.179, hardly better (next subsection). Its trained pushes also need 11% to
  12% of the contacts to pull, which a real packing cannot do without an even push first.

![Trained wall pushes, delays and axes of the two plates](packed-discs-trained-plates.png)

![What the screen shows for four digits](packed-discs-trained-screen.png)

### Turned, with a random film, and stacked

**Measured** in [`packed_discs_turns_and_stacks.ipynb`](packed_discs_turns_and_stacks.ipynb),
with the predictions written first
([`PREDICTIONS-packed-discs-turns-and-stacks.md`](PREDICTIONS-packed-discs-turns-and-stacks.md));
five of eight hold. The author cut the seeds during the run, so the three-plate stacks
rest on **one seed** each.

![The stack: plates of discs one after another with a gap between them](packed-discs-diagram-stack.png)

![Test accuracy of every wall-pressed plate and stack](packed-discs-stacks-accuracy.png)

| Plate | Trained numbers | Test accuracy (higher is better) | Seeds |
|---|---|---|---|
| One square plate, turned 45 degrees | 192 | 0.539 | 3 |
| Two square plates | 384 | 0.806 | 2 |
| Three square plates | 576 | 0.891 | 1 |
| Three square plates, each at a random turn | 576 | 0.889 | 1 |
| One square plate, random polarizer film | 192 | 0.523 | 3 |
| One honeycomb plate, turned 45 degrees | 150 | 0.179 | 3 |
| Three honeycomb plates | 450 | 0.189 | 1 |
| One honeycomb plate, random polarizer film | 150 | 0.187 | 3 |
| One printed plate | 9216 | 0.879 | 3 |
| Three printed plates (`pol_stack3`) | 27648 | 0.975 | 3 |

- **Stacking is what works.** Two square plates reach 0.81 and three reach 0.89, level
  with one printed plate, from 576 wall pushes against 9216 printed angles. I predicted
  the stack would stay at least 0.05 below the printed plate; that was wrong. Theorem 10
  says the gain cannot come from the plates alone, so it comes from the gap between them.
- **Like for like, the printed plates are still ahead:** three printed plates score 0.975.
- **The turn only dims** (Theorem 9): 0.56 at 11.25, 22.5 and 33.75 degrees, and the
  light on the screen follows `sin(2 × turn)²` to within 4%. Random turns in a stack
  change nothing measurable (0.889 against 0.891).

![Accuracy and light against the turn of the packing](packed-discs-turns-accuracy.png)

- **A random polarizer film** lights the aligned square packing (0.52) but does not beat
  simply turning it (0.54).
- **The honeycomb stays near 0.18** whatever is done to it: turned, filmed or stacked.
  Why is **open**; the reading above (its pushes spread, so it sets only smooth patterns)
  is still not tested.

**Run it yourself.**

    python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs.ipynb

## Real contacts, and the wave a row of balls carries

The discs here are joined by straight-line springs: twice the overlap, twice the push. Real contacts
are not quite like that (all **recollected**, from standard contact mechanics and not checked against
a source here, except where said).

- **Two balls** push back as the overlap to the power 3/2 (Hertz). This is the law of the Newton's
  cradle.
- **Two flat discs**, touching along a line as cylinders do, are close to a straight-line spring, with
  a slowly varying (logarithmic) correction. A short web search on 23 Dec 2026 found the straight-line
  form quoted for parallel cylinders; the correction is from memory. So the 3/2 law is the one for
  balls, and a plate of flat discs is nearer to the model of this page than a layer of balls would be.
- **A tap along a row of balls** that are barely pressed together travels as one short hump that keeps
  its shape, a **solitary wave** (Nesterenko 1983 [@nesterenko1983propagation]). The 3/2 law is what makes it: with no squeeze to
  begin with there is no ordinary speed of sound for it to spread at.

**This is about a moving tap, not the still squeeze the plate uses.** The pistons are set, the discs
come to rest, and the light is sent through discs that do not move. No solitary wave enters.

**Do Theorems 1 to 10 change under a 3/2 law? No** (**argued**, from their statements). Theorem 1 uses
only that each disc is still, so that the two contacts of a disc in a row carry equal pushes. Theorems
2 to 10 take the contact pushes, or the delays made from them by the stress-optic law, as given and do
geometry and optics on them. None of them has a spring law in its hypotheses. What would change is how
the contact pushes follow from the wall pushes **where statics alone does not decide it**, as in the
honeycomb: then `push_per_piston` is no longer one matrix, because the stiffness of each contact grows
with its own load. Small changes of the wall pushes around a firm squeeze would still act through a
matrix, a different one for each squeeze. In the square packing each row and column carries its own
piston's push whatever the law, so the plate's squeezes are the same. **Not run:** no honeycomb with a
3/2 law or with the logarithmic one was computed here.

## Light in a gap that answers to brightness

The second plate of a stack works because the gap spreads light and the plates only delay it. In some
materials the delay also grows with the brightness of the light itself (the **Kerr effect**). There a
beam can bend its own front inwards by as much as it spreads, and travels without spreading: an
**optical soliton** (**recollected**; in two directions across the beam the balance is known to be
unstable).

Such a gap is not linear, and `one_plate_cannot_steer_the_light_of_one_pixel` needs a linear one: it
writes the gap as a fixed table from pixels to screen points. What would replace it (**argued**, not
in Lean):

- A Kerr gap still does not care about a common shift of phase: shift all the light that enters by one
  angle and all of the screen light is shifted by that angle. So the plate's **delay** on the one lit
  pixel still moves nothing that the screen can see.
- The plate's **dimming** now can. In a linear gap, half as much light makes the same pattern, fainter.
  In a Kerr gap it spreads by a different amount, so the pattern changes its shape. A passive disc can
  only dim its pixel, so the choice runs from the pattern of the full light to the pattern of no
  self-focusing.

**Open:** how far this reaches in a real material at the power a plate would see, whether a stack with
Kerr gaps reads digits better, and whether such light can be set where one wants it. Nothing was
simulated.

## 9. What is not shown

- **A honeycomb in general. Open.** Theorem 3 is the one honeycomb fact proved.
  How a push spreads there is solved with numbers, not by hand.
- **Friction, discs of several sizes, contacts that open.** Not in the model.
  Real force chains in a disordered packing are known to be uneven
  (**recollected**: Majmudar and Behringer 2005).
- **A real rubber.** `gain` is not known, and a real disc is not one uniform
  wave plate: the delay is largest where the force enters.
- **A disc pressed until it glows.** "A disc cannot add light to its pixel"
  (`one_disc_only_dims_its_pixel`) is about a passive disc, one that only delays light.
  Press a disc hard enough to glow red hot and it gives off light of its own, which the
  model does not have (the author's remark, 8 Dec 2026). **Recollected, not checked:** that
  glow is not polarized and does not interfere with the digit's light, so it would add an
  even background and wash out the ten windows; and rubber softens and breaks down long
  before it glows, so the plate would stop being this plate first. It is the same
  joke as the internet meme about slapping a chicken hard enough to cook it: the energy
  has to go somewhere, and here it would go into heat and not into a better classifier.

## Exercise for the reader

Try each exercise yourself first. Then check your answer with an LLM: give it your answer
and this page, and ask it to find what is wrong.

This is MNIST. Try other datasets, such as fingerprint scans or retina scans: a plate
like this could be a biometric scanner that needs no battery (the author's suggestion,
8 Dec 2026).

**Open.** Nothing here was run on fingerprints or retinas, so how well any of these
plates would tell two people apart is not known. What the pages do say: the plate itself
uses no power, since discs and polarizers only pass or delay light. The light source and
whatever reads the ten windows are outside the plate. To try it, swap the dataset in
[`packed_discs_trained.ipynb`](packed_discs_trained.ipynb)
(or in the notebook of the chapter [Layers as polarizers](../polarizers/README.md) for the printed plate), keep the recipe, and write down
what accuracy you expect before the run.

**A second exercise: an analog comparator.** A comparator takes two inputs, A and B, each
any number in a range, and its output says which one is larger. Design one from the parts
of this page: discs, pushes, polarizers and a screen with windows. Let A and B be two
pushes. Theorem 8 gives a start: on the diagonal a disc passes light by the difference of
its two pushes. But the brightness there is `sin²((row − column) / 2)`, which is the same
for A − B and for B − A. What do you add so that the screen can tell the two apart? And
since in this range of pressures a disc only dims light (`one_disc_only_dims_its_pixel`), what is left for the reader of the
windows to do? Not run here, and no answer is given on this page.

## Key takeaways

- The settings of a plate that can be built are the pushes on its walls.
- In a square packing the force chains are the rows and columns, a disc feels
  row push minus column push, and its axis lies along the rows or columns.
- So a square packing along the polarizers is dark, and turned an eighth of a
  turn each disc passes `sin²` of half the difference of its two pushes: no checkerboard
  of delays, 192 numbers for 96 by 96. (It is a rank-one mask only where the row pushes
  are all the larger ones.)
- Even pressure on a honeycomb shows nothing. Only uneven pushes are seen.
- Trained on the digits through 192 wall pushes, the turned square packing scores 0.54
  against 0.88 for the printed plate; aligned it is dark; the honeycomb scores 0.15
  (0.147) not turned and 0.18 (0.179) turned an eighth of a turn.
- Three square plates with gaps between them score 0.89 from 576 wall pushes (one seed),
  level with one printed plate. Three printed plates score 0.975.

## Our contributions

One model and two failed predictions on this page are new as far as a short search can tell; the mechanics and the optics are known.

- **New model.** A trainable optical plate made of packed photoelastic discs, in which the only trained numbers are the pushes on the walls of the frame, simulated with one to three plates on the MNIST digits. **measured**. Looked for: "photoelastic discs optical neural network trainable squeezed discs diffractive classifier boundary forces" and "mechanically reconfigurable photoelastic waveplate array diffractive deep neural network stress-induced birefringence training MNIST"; the searches found photoelastic force sensing read by neural networks and other reconfigurable diffractive networks, and no plate trained through wall forces.
- **Negative result.** The prediction that a honeycomb packing reads the digits better than a square packing. With one plate, not turned, the honeycomb scored 0.147 (0.179 when turned an eighth of a turn) and the square packing turned by an eighth of a turn scored 0.539. **failed**.
- **Negative result.** The prediction that a stack of wall-pressed plates stays at least 0.05 below the printed plate. Three square plates scored 0.891 against 0.879 (one seed for the stack). **failed**.
- **New measurement.** A square packing trained through 192 wall pushes read the digits at 0.539 (3 seeds), two plates at 0.806 (2 seeds) and three at 0.891 (one seed). **measured**.
- **New proof in Lean.** In a square packing of smooth discs each disc is squeezed by its row push minus its column push, which follows from the statics of a straight row. The proof checked by Lean (`disc_in_a_square_packing_is_squeezed_by_row_push_minus_column_push`) was written for this book. **proved**.
- **Known.** Force chains in packed discs, the average stress of a disc from its contact forces and the stress-optic law (Majmudar and Behringer 2005; Christoffersen, Mehrabadi and Nemat-Nasser 1981).
- **Known.** Phase plates with gaps between them steer light, as in a Mach-Zehnder interferometer and multi-plane light converters.

## Bibliography

- Steve Mould, video on photoelastic discs,
  <https://www.youtube.com/watch?v=FaxbxdI64UM> (the source of the idea).
- Majmudar and Behringer (2005), contact forces measured in photoelastic discs
  (`majmudar2005contact`).
- Christoffersen, Mehrabadi and Nemat-Nasser (1981), the average stress of a
  packing from its contact forces (`christoffersen1981micromechanical`).
