# Many small steps

**Proofs:** [`ThreePolarizers.lean`](ThreePolarizers.lean), [`SmallSteps.lean`](../batches-steps-and-budgets/SmallSteps.lean), [`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean), [`StepLimits.lean`](StepLimits.lean).
**Experiments:** [`small_steps.ipynb`](small_steps.ipynb), with the predictions written before the first run in [`PREDICTIONS-small-steps.md`](PREDICTIONS-small-steps.md).
**In the repository:** the fuller chapter [Batches, small steps and budgets](../batches-steps-and-budgets/README.md) quotes some of the same theorems beside batch size and the compute budget.

> **Why it matters.** Many methods prefer a chain of small jumps to one big one. This page proves when
> that pays and when it does not.
>
> **Where it fits.** A tool of the map, used again by the pages on diffusion and annealing. It follows
> [Batch size and learning rate](../batch-size/README.md).

> Many methods replace one big jump with many small ones. This page
> proves when that pays. If a step of size `step_size` costs
> `cost_rate × step_size²`, then `step_count` equal steps over one
> distance cost `1 / step_count` of one big step, when the costs are added
> up. For light passing through polarizing plates, the share lost is at
> most `angle² / (2 × step_count)`. If a step costs its size instead,
> cutting it up gains nothing. Equal steps are the cheapest cut. With a
> price for each step, the total is least where the price paid equals the
> cost. And for any loss of a step, `step_count` steps lose at most
> `step_count` times the loss of one.
>
> All of that is **proved** in Lean, for numbers charged per step and for
> plates. That a diffusion model, a curriculum or annealing has such a
> cost is **not** proved. The notebook measures three small stand-ins for
> them, and they behaved as the square law says, with one twist. It also
> tried learning-rate warm-up, and that prediction **failed**.

**How to read this page.** Sections 1 and 2 give the idea and an example by
hand. Sections 3 to 13 are one theorem each: plain words, the Lean
statement, why it is true, and a measured picture. Section 14 tests what
the page only argues. Section 15 says what to do with it. Read a theorem's
plain words first and its Lean statement only if you want the exact
hypotheses.

**Prerequisites.** School trigonometry: the cosine of an angle. The chapter
[Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) has the plates in pictures.

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from the notebook), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

## 1. The idea

A lot of methods that work share one move. They replace one big jump with
many small ones (**argued**: this is a way of grouping them).

- A diffusion model does not turn noise into a picture in one go. It removes
  a little noise, many times ([@sohldickstein2015deep; @ho2020denoising], read in the papers).
- A curriculum does not start with the hard task. It moves there by easy
  stages.
- Annealing does not drop the temperature at once. It lowers it slowly.
- A stack of polarizers turns light through a right angle that a single plate
  would block (**proved** for the plates: `quarter_turn_arrives`,
  `two_polarizers`).

The last one has an old name in physics, the quantum Zeno effect: a state
that is checked often enough follows wherever the checks lead it
(**recollected**: Misra and Sudarshan 1977).

Why does cutting a jump into pieces help? And when does it not?

## 2. An example you can do by hand

**Numbers charged per step.** Cover a distance of 1. A step of size
`step_size` costs `step_size²`. One step costs 1. Ten steps of size 0.1 cost
`10 × 0.01 = 0.1`. If a step cost its size instead, ten steps would cost
`10 × 0.1 = 1`, the same as one.

**Plates.** A plate turned by `turn` from the light keeps `cos(turn)` of its
length. To turn the light by 90 degrees:

| plates | each turns by | length kept | the proved floor `1 − angle² / (2 × plates)` |
|---|---|---|---|
| 1 | 90° | 0 | below zero, says nothing |
| 2 | 45° | 0.500 | 0.383 |
| 3 | 30° | 0.650 | 0.589 |
| 4 | 22.5° | 0.729 | 0.692 |

(Arithmetic. The angle in the floor is in radians, `π / 2`.)

![A schematic diagram in three panels drawn by the notebook from the numbers of the example. Grey arrows are the light going in, purple arrows the light after each plate, dotted lines the plate axes. With 1 plate at 90 degrees nothing comes out. With 3 plates the arrow reaches the vertical with length 0.650. With 8 plates it reaches it with length 0.856.](quarter-turn-in-steps.png)

*Diagram drawn by the section "Diagrams" of [`small_steps.ipynb`](small_steps.ipynb) from the plates of the example. Look at how the path gets closer to a circle, which loses nothing.*

## 3. Any turn, in enough plates

**In plain words.** Turn light through any angle, in `plate_count` equal
plates, each turning by at most about 81 degrees. The share lost is at most
`angle² / (2 × plate_count)`. It holds for a quarter turn, a half turn that
flips the sign, or several full turns, given enough plates.

```lean
theorem any_turn_in_enough_plates_keeps_almost_everything
    {plate_count : ℕ}
    (plate_count_pos : 0 < plate_count)
    {angle : ℝ}
    (turn_is_small : (angle / plate_count) ^ 2 ≤ 2) :
    let plate_turn := angle / plate_count
    let guaranteed := 1 - angle ^ 2 / (2 * plate_count)  -- `cost_rate = 1 / 2`: `cos x ≥ 1 - x² / 2`
    let kept       := cos plate_turn ^ plate_count
    guaranteed ≤ kept := by
```

*Read aloud:* if each plate turns by little enough, the plates together keep
at least `1 − angle² / (2 × plate_count)` of the light.

**Why it is true.** A cosine is never below `1 − turn² / 2`. So one plate is
a step with a square-law loss, `cost_rate = 1/2`. Section 4 then does the
counting. This extends `quarter_turn_arrives` (Section 7) to any angle.

The limit of 81 degrees is the hypothesis `(angle / plate_count)² ≤ 2`.

![Share of light lost against the number of plates, on log axes, for a quarter turn, a half turn, a full turn, two turns and minus 3 radians. Each solid curve lies under its dashed bound and both fall with slope about minus one at large counts.](any-turn-loss.png)

**Measured** (no chance in it): at every allowed count up to 4096 the share
kept was above the floor, with a smallest margin of `4.53e-08`. At 4096
plates the quarter turn keeps 0.9997 and the two full turns 0.9809. The
control, the tighter floor with 4 in place of 2, was broken for every angle,
at more than 4000 counts each.

**Key takeaway.** For plates, any turn can be made as cheaply as you like by
cutting it finely enough.

## 4. Small steps keep

**In plain words.** Suppose a step of size `step_size` keeps at least
`1 − cost_rate × step_size²` of what there is. Then `step_count` equal steps
over `distance` keep at least `1 − cost_rate × distance² / step_count`.

```lean
theorem small_steps_keep
    (step_count_pos : 0 < step_count)
    {cost_rate : ℝ}
    {distance : ℝ}
    {keep : RealFunction}
    (step_keeps : ∀ step_size,
      1 - cost_rate * step_size ^ 2 ≤ keep step_size)
    (step_is_small : cost_rate * (distance / step_count) ^ 2 ≤ 1) :
    let step_size  := distance / step_count
    let guaranteed := 1 - cost_rate * distance ^ 2 / step_count
    let kept       := keep step_size ^ step_count
    guaranteed ≤ kept := by
```

*Read aloud:* a square-law loss per step becomes a total loss that shrinks
as one over the number of steps.

**Why it is true.** Each step has size `distance / step_count` and loses at
most `cost_rate × distance² / step_count²`. The steps multiply what is kept.
Bernoulli's inequality says that `(1 − loss)` taken `step_count` times is at
least `1 − step_count × loss` (`learning_cannot_be_hurried`). The
hypothesis `cost_rate × (distance / step_count)² ≤ 1` says one step cannot
lose more than everything.

![Share lost against the number of steps on log axes for three step rules, one minus c s squared, a cosine and a Gaussian, with cost rate 3 and distance 2. All three lie under the dashed bound and join it at large counts.](steps-keep-guarantee.png)

**Measured:** for the three rules and every allowed count from 4 to 4096 the
kept share was above the floor (smallest margin `4.29e-06`). Two controls
broke it, as they should. A rule that loses in proportion to the step keeps
0.0024 at 1000 steps against a floor of 0.988. With one step too large
(`cost_rate × step_size² = 4`, three steps) the kept value is −27 against a
floor of −11, so that hypothesis is needed.

**Key takeaway.** The loss is at most `cost_rate × distance² / step_count`.
It is an upper bound, not the exact loss.

## 5. The summed cost of square-law steps

**In plain words.** Charge each step `cost_rate × step_size²` and add up.
The total is `cost_rate × distance² / step_count`. This is the exact sense
of "`step_count` small steps cost `1 / step_count` of one big one".

```lean
theorem square_law_cost_shrinks_with_step_count
    (step_count_pos : 0 < step_count)
    (cost_rate : ℝ)
    (distance : ℝ) :
    let step_size  := distance / step_count
    let step_cost  := cost_rate * step_size ^ 2  -- a square-law cost
    let total_cost := step_count * step_cost
    let formula    := cost_rate * distance ^ 2 / step_count
    total_cost = formula := by
```

*Read aloud:* many equal square-law steps cost, in all, one over their
number of what one big step costs.

**Why it is true.** There are `step_count` steps, each costing
`cost_rate × (distance / step_count)²`. Multiply.

The cost here is a number charged for each step, summed. It is not the loss
of a training run. For plates the summed cost is only the bound of Section 3.

![Summed cost against the number of steps on log axes for step costs of power 0.5, 1, 1.5, 2 and 3. The fitted slopes are 0.5, 0, minus 0.5, minus 1 and minus 2.](total-cost-by-step-law.png)

**Measured** (a loop that adds the costs, `cost_rate = 3`, `distance = 2`,
up to 10 000 steps): the total matched the formula to a relative `1.3e-13`,
and cubic steps did not (control). This is arithmetic. It could only have
caught a wrong formula.

**Key takeaway.** Square law: a hundred steps cost a hundredth.

**How close is "1 / step_count" for the plates?** One plate at a quarter turn
loses everything. At 4096 plates, `4096 × (share lost)` is 1.2335
(**measured**, prediction H0 held). That is `π² / 8`, and not 1. So the
plates lose about `1.23 / step_count` of what one plate loses, not
`1 / step_count`. The exact `1 / step_count` belongs to the summed cost.

The limit is a theorem, for any turn (**proved**):

```lean
theorem the_loss_of_many_small_square_law_turns_tends_to_half_the_distance_squared
    (distance : ℝ) :
    let kept := fun step_count : ℕ => cos (distance / step_count) ^ step_count
    let scaled_loss := fun step_count : ℕ => step_count * (1 - kept step_count)
    Tendsto scaled_loss atTop (𝓝 (distance ^ 2 / 2)) := by
```

It is squeezed from both sides. From above, Bernoulli gives the bound of Section 3. From below,
`1 − kept` is at least `step_count × (1 − cos) × kept`, the cosine is at most
`1 − turn²/2 + (5/96) turn⁴`, and the share kept tends to 1. For a quarter turn
`distance²/2 = π²/8`.

## 6. A cost in proportion to the step

**In plain words.** If a step costs `cost_rate × step_size`, then
`step_count` steps cost `cost_rate × distance`, the same as one.

```lean
theorem proportional_cost_does_not_shrink
    (step_count_pos : 0 < step_count)
    (cost_rate : ℝ)
    (distance : ℝ) :
    let step_size  := distance / step_count
    let step_cost  := cost_rate * step_size
    let total_cost := step_count * step_cost
    let formula    := cost_rate * distance
    total_cost = formula := by
```

*Read aloud:* when halving a step only halves its cost, nothing is gained.

**Why it is true.** `step_count × cost_rate × distance / step_count` is
`cost_rate × distance`.

The graph of Section 5 shows it: the line of power 1 is flat. **Measured:**
the loop matched `cost_rate × distance` to a relative `1.6e-13`, and square
steps did not (control). The same graph shows other powers. For a cost
`step_size^power`, the total goes as `step_count^(1 − power)`: it falls when
the power is above 1 and grows below it (**argued**: one line of algebra,
not in Lean; the fitted slopes were 0.5, 0, −0.5, −1, −2).

So, for a power law: small steps help when a step's cost falls faster than
its size. Section 13 proves the helpful half for any loss that keeps a share
and falls faster than the step. That a power of 1 or below never helps is
**proved** here only for the summed cost of power 1.

**Key takeaway.** Find out how the cost of a step scales before cutting it up.

## 7. A quarter turn arrives

**In plain words.** A quarter turn in two or more plates comes out pointing
straight up, and loses at most `π² / (8 × plate_count)` of its length.

```lean
theorem quarter_turn_arrives
    {plate_count : ℕ}
    (at_least_two_plates : 2 ≤ plate_count) :                -- then each plate turns by at most 45°, small enough for the bound
    let turn_angle     := PI / (2 * plate_count)             -- a quarter turn is PI / 2, cut into equal steps
    let incoming_light := MAKE_LIGHT 1 0                     -- strength 1, pointing across
    let outgoing_light :=
      PASS_THROUGH_PLATES turn_angle plate_count incoming_light
    let kept_fraction  := cos turn_angle ^ plate_count       -- Malus's law, once per plate
    let light_pointing_up : LightArrow := (0, kept_fraction)
    let lower_bound    := 1 - PI ^ 2 / (8 * plate_count)     -- plate_count * turn_angle ^ 2 / 2, worked out
    let arrives_pointing_up      := outgoing_light = light_pointing_up
    let keeps_most_of_its_length := lower_bound ≤ kept_fraction
    arrives_pointing_up ∧ keeps_most_of_its_length := by
```

*Read aloud:* the light arrives in the right direction, and more plates keep
more of it.

**Why it is true.** By Malus's law each plate keeps `cos(turn_angle)` and
sets the light along its own axis (`light_after_many_plates`). The last
axis is vertical. The losses are at most `turn_angle² / 2` each, and they add
up (`small_turns_lose_little`).

![Share of light lost against the number of plates on log axes: measured dots from running the plates lie just under the proved bound of pi squared over 8 N.](quarter-turn-arrives.png)

**Measured** (the plates run as 2 by 2 matrices, 2 to 4096 plates): the part
of the output pointing across was at most `2.8e-16`, and the length was above
the floor by at least `4.53e-08`. The control, 64 plates all set at 90
degrees (no gradual turn), keeps `6.1e-17` against a floor of 0.981.

**Key takeaway.** The path through many plates is a chain of short chords,
and it ends where you wanted.

## 8. Halving every plate never hurts

**In plain words.** Replace each plate by two of half the turn. At least as
much light gets through, provided each old plate turned by at most 90
degrees either way.

```lean
theorem more_plates_never_hurt
    {turn : ℝ}
    (cos_turn_nonneg : 0 ≤ cos turn)
    (plate_count : ℕ) :
    let kept_by_plates := cos turn ^ plate_count
    let kept_by_halves := cos (turn / 2) ^ (2 * plate_count)  -- two plates of half the turn for each plate
    kept_by_plates ≤ kept_by_halves := by
```

*Read aloud:* doubling the number of plates, with half the turn each, never
loses.

**Why it is true.** One plate keeps no more than two halves (Section 9).
If that one plate's share is not negative, the inequality survives being
raised to a power.

**Any number of plates.** When the whole turn is within a right angle, more equal plates never
keep less, one more plate included (**proved**):

```lean
theorem more_plates_never_hurt_for_any_number_of_plates_within_a_right_angle
    {total_turn : ℝ}
    (turn_within_a_right_angle : |total_turn| ≤ PI / 2)
    {plate_count more_plates : ℕ}
    (plate_count_pos : 0 < plate_count)
    (there_are_more : plate_count ≤ more_plates) :
    let kept_by_fewer := cos (total_turn / plate_count) ^ plate_count
    let kept_by_more  := cos (total_turn / more_plates) ^ more_plates
    kept_by_fewer ≤ kept_by_more := by
```

Add to the `plate_count` plates one plate that does not turn. That is `plate_count + 1` plates
with the same total turn, so they keep at most what `plate_count + 1` equal turns keep
(Section 10). Above a right angle in all, the first theorem of this section still covers
doubling.

![Share of light lost against the number of plates for turns of 0.3, 0.8 and 1.4 radians, solid, and for twice as many plates of half the turn, dashed. Every dashed curve is below its solid one.](more-plates-never-hurt.png)

**Measured:** over turns from −π/2 to π/2 and counts 1 to 50 the halved
stack never kept less (smallest difference 0, at a turn of zero). The control
needs the hypothesis: at a turn of 2 radians and two plates, the halved stack
keeps 0.088 less.

**Key takeaway.** Splitting each step in two is safe, as long as no step
turns past a right angle.

## 9. One plate against two halves

**In plain words.** One plate keeps no more than two plates of half its turn.
This one needs no hypothesis on the turn.

```lean
theorem one_plate_keeps_at_most_two_half_plates
    (turn : ℝ) :
    let kept_by_one_plate  := cos turn
    let kept_by_two_plates := cos (turn / 2) ^ 2
    kept_by_one_plate ≤ kept_by_two_plates := by
```

*Read aloud:* `cos(turn)` is at most `cos(turn / 2)²`.

**Why it is true.** Two turns never keep more than two turns of their average
(`two_turns_keep_at_most_two_equal_turns`). Take the two turns to be `turn`
and zero.

![Share kept with its sign against the turn from minus pi to pi: one plate, cos of the turn, lies below two plates of half the turn everywhere and touches it at zero.](one-plate-against-two.png)

**Measured** on 20 001 turns from −10 to 10: never violated. The reverse
claim was broken, by as much as 1.000 (control).

**Key takeaway.** The very first halving already pays.

## 10. Equal steps keep the most

**In plain words.** With the same total turn and the same number of plates,
no split of the turn among the plates keeps more than equal turns. Each
plate may turn by at most 90 degrees either way.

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

*Read aloud:* the product of the cosines is at most the cosine of the average
turn, once for each plate.

**Why it is true.** Evening out two turns never loses, and the same holds for
any number of them. It is from the page
[Least action](../../fundamentals-the-shortest-trip/least-action/README.md).

![Kept by equal turns minus kept by a random split with the same total, against the number of plates from 2 to 8, on a symmetric log axis: the median and the smallest difference are never below zero.](equal-turns-keep-most.png)

**Measured** (20 000 random splits, 2 to 8 plates, one seed): equal turns
never kept less; the smallest advantage was `1.11e-07`. The control needs the
hypothesis: turns of 180, 180 and 0 degrees keep 1.125 more than three equal
turns.

**Key takeaway.** For plates, spread the turn evenly.

## 11. Equal steps are cheapest

**In plain words.** Cut a distance into `step_count` steps of any sizes, some
of them backwards if you like. With a square-law cost, the summed cost is
never less than that of `step_count` equal steps.

```lean
theorem equal_steps_are_the_cheapest_way_to_cut_a_distance_under_a_square_law_cost
    {cost_rate : ℝ}
    (the_cost_rate_is_not_negative : 0 ≤ cost_rate)
    (step_count_pos : 0 < step_count)
    (steps : Fin step_count → ℝ) :
    let distance := ∑ step, steps step
    let cost_of_equal_steps := cost_rate * distance ^ 2 / step_count
    let cost_of_these_steps := ∑ step, cost_rate * steps step ^ 2
    cost_of_equal_steps ≤ cost_of_these_steps := by
```

*Read aloud:* no other cut of the same distance into the same number of steps
costs less than the equal cut.

**Why it is true.** The square of a sum of `step_count` numbers is at most
`step_count` times the sum of their squares (the Cauchy-Schwarz inequality).
Divide by `step_count` and multiply by `cost_rate`, which must not be
negative.

![Extra cost of random step lists over equal steps, on a log axis, against the number of steps from 2 to 20. Every dot and the line of smallest values lie above zero.](equal-steps-cheapest.png)

**Measured** (20 000 random step lists of 2 to 20 steps, `cost_rate = 3`, one
seed): the extra cost was never below zero, and the smallest was `1.06e-07`.
Equal steps gave zero to `4.4e-16`. Dots under `1e-4` are drawn at `1e-4`.
The control, a cost of `cost_rate × √|step|`, broke the claim: all the
distance in one of two steps costs 4.24, two equal steps cost 6.

**Key takeaway.** Under a square law, spread the distance evenly.

## 12. A price for each step

**In plain words.** Let every step also cost a fixed `price`, say its running
time. The price of all steps plus their square-law cost is never under
`2 × |distance| × √(cost_rate × price)`. When the two parts are equal, the
total is exactly that.

```lean
theorem with_a_price_for_each_step_the_total_is_least_when_the_price_equals_the_cost
    {cost_rate price steps_taken : ℝ}
    (the_cost_rate_is_not_negative : 0 ≤ cost_rate)
    (the_price_is_not_negative : 0 ≤ price)
    (steps_taken_pos : 0 < steps_taken)
    (distance : ℝ) :
    let price_of_the_steps := price * steps_taken
    let cost_of_the_steps := cost_rate * distance ^ 2 / steps_taken
    let least_total := 2 * |distance| * Real.sqrt (cost_rate * price)
    least_total ≤ price_of_the_steps + cost_of_the_steps
      ∧ (price_of_the_steps = cost_of_the_steps →
          price_of_the_steps + cost_of_the_steps = least_total) := by
```

*Read aloud:* the total has a floor, and it is reached where what you pay for
the steps equals what you lose by them.

**Why it is true.** The product of the two parts is
`cost_rate × price × distance²`, whatever the number of steps. Two numbers
with a fixed product have the smallest sum when they are equal.

Setting the parts equal gives `steps_taken = |distance| × √(cost_rate / price)`
(one line of algebra, for a price above zero). The theorem lets `steps_taken`
be any positive number. A run takes a whole number of steps.

![Price of the steps plus their cost against the number of steps on log axes for three prices. Each curve touches its dashed floor at one dot and rises on both sides.](price-and-best-count.png)

**Measured** (from the formula on a grid of 200 000 counts, `cost_rate = 3`,
`distance = 2`, prices 0.001, 0.01 and 0.1): no point lay under the floor, the
grid's best count was within `1.1e-05` of `distance × √(cost_rate / price)`,
and the best whole count was one of its two neighbours (checked here, not in
Lean). Two controls broke as they should: a floor with 2.1 in place of 2, and
a negative `cost_rate` and `price` (total −1.3 against a floor of 0.69).

**Key takeaway.** Stop adding steps when the steps cost as much as they save.

## 13. Any loss of a step

**In plain words.** Whatever one step loses, `step_count` steps lose at most
`step_count` times as much. No square law is needed.

```lean
theorem steps_lose_at_most_the_number_of_steps_times_the_loss_of_one
    {step_loss kept_by_one_step : ℝ}
    (the_step_keeps : 1 - step_loss ≤ kept_by_one_step)
    (the_loss_is_at_most_one : step_loss ≤ 1)
    (step_count : ℕ) :
    1 - step_count * step_loss ≤ kept_by_one_step ^ step_count :=
```

*Read aloud:* if one step keeps at least `1 − step_loss`, then `step_count`
steps keep at least `1 − step_count × step_loss`.

**Why it is true.** It is Bernoulli's inequality
(`learning_cannot_be_hurried`), then raising both sides to a power.

**What it gives for a power law.** Let a step lose at most
`cost_rate × |step_size|^power`, with `step_size = distance / step_count` and
that loss at most 1. Then the whole path loses at most

```
cost_rate × |distance|^power × step_count^(1 − power)
```

(the theorem, with one line of algebra that is not itself in Lean). For a
power above 1 this goes to zero, so more steps help. For a power of 1 or
below it does not fall. It is then only a ceiling, and it does not show that
the true loss fails to fall.

![Share lost against the number of steps on log axes for steps losing 3 times the step to the power 1, 1.5, 2 and 3, with distance 2. Each solid curve lies under its dashed ceiling. For powers above 1 both fall; for power 1 both stay level.](any-step-loss.png)

**Measured** (20 000 random draws and the power laws 0.5 to 3, one seed): the
kept share was never under the floor (smallest gap `7.99e-13`). The controls
broke it: a step that loses twice the stated amount (kept 0.817 against 0.900)
and a loss of 4 for three steps (−27 against −11). For a step that keeps
`exp(−cost_rate × |step_size|^power)` the fitted slopes of the share lost were
−0.476, −0.999 and −2.000 for powers 1.5, 2 and 3, and 0.0000 for power 1, as
predicted (**measured**, H5 held).

**Key takeaway.** A step loss that falls faster than the step is enough.

## 14. What about the other methods?

For each of them the claim would be that its step has a square-law cost. No
theorem here says so. The notebook tests small stand-ins. They are **not**
diffusion models, curricula or annealing runs of real size.

**A denoising step** (hypothesis H1, **held**). Data at two points, blurred;
the denoiser is exact; one dimension. The error of one Euler step fell with
slope 2.032 in the step size, and the error at the end of the whole path fell
with slope −1.016 in the number of steps. The control, a velocity wrong by a
constant, gave slopes 1.000 and −0.009: more steps did not help it.

![Two log-log panels. Left: the error of one denoising step falls with the square of the step size for the exact score and in proportion for a wrong velocity. Right: the error at the end falls as one over the number of steps for the exact score and stays level for the wrong velocity.](denoising-step-error.png)

That one Euler step errs as the square of the step is standard numerical
analysis (**recollected**). What it shows here is that the error that more
steps cannot remove is the error of the model itself (**measured** in this
stand-in).

**A slowly moving well** (H2, **held**). A particle follows the bottom of a
well that moves. Slower movement gave a lag with slope 0.996 in the speed and
a loss with slope 1.995. So the error is second order in the speed for the
**loss**, and only first order for the **distance** behind. The control, a
flat-bottomed well, gave a loss slope of 1.323.

![Two log-log panels against the speed of a well's centre. The lag grows in proportion to the speed and the loss with its square for a well with a curved bottom; both grow more slowly for a flat-bottomed well.](moving-well.png)

For a well with a curved bottom that is exactly a parabola the lag is a theorem (**proved**).
A particle that follows `dx/dt = −stiffness × (x − speed × time)`, from any start, ends up
`speed / stiffness` behind, so the loss `stiffness × lag² / 2` goes as the square of the speed:

```lean
theorem the_lag_behind_a_moving_quadratic_well_tends_to_speed_over_stiffness
    {stiffness speed : ℝ}
    (the_stiffness_is_positive : 0 < stiffness)
    (position : ℝ → ℝ)
    (it_follows_the_slope :
      ∀ time, HasDerivAt position (-(stiffness * (position time - speed * time))) time) :
    let lag := fun time => speed * time - position time
    Tendsto lag atTop (𝓝 (speed / stiffness)) := by
```

It is true because `(lag − speed / stiffness) × exp(stiffness × time)` has derivative zero, so
the lag is `speed / stiffness` plus a part that dies. The measured well above adds a cubic term,
which changes the lag only at higher order in the speed (**argued**).

**A nearby task** (H3, **held**, one seed). A small tanh network fitted to
`sin(3x + 0.7)` was scored on the same curve shifted, before any retraining.
The change of loss grew with slope 1.999 in the shift. The network with one
unit, which fits badly (loss 0.12), gave slope 1.189. So the square law came
with a good fit. This measures the cost of moving the task. It does not show
that a curriculum trains better.

![Change of loss against how far the task moved on log axes: slope 2.00 for a network of width 16 that fits its task, slope 1.19 for a network of width 1 that does not.](nearby-task-cost.png)

**Warm-up** (H4, **failed**). The prediction was that a linear warm-up over
100 steps would let a small tanh network train at a learning rate at least
1.5 times larger. The median over 5 seeds was 1.000. The largest rate that
trained was 0.288 for all 5 seeds without warm-up, and also with it for 4 of
them; one seed reached 1.09. The control, a model linear in its weights, gave
1.000 as predicted. In this set-up, warm-up mostly did not help.

![Two panels: share of 5 seeds that train against the learning rate, with and without warm-up. For the network the two curves drop together near a rate of 0.3, with a few single seeds surviving above it with warm-up. For the linear model they coincide.](warm-up-largest-rate.png)

What is **proved** about warm-up is elsewhere and narrower: a step too large
for a direction makes its error grow (`step_too_large_grows_the_error`). That
this is why warm-up works is **argued**, and this run does not support it for
this network.

## 15. What to do with it

- Before cutting a jump into steps, measure how the cost of one step scales
  with its size. If it falls faster than the size, more steps help
  (**proved** for a loss that keeps a share, Section 13; **proved** that a
  summed cost in proportion to the size gains nothing).
- When the cost is a square law, spend the steps evenly (**proved** for the
  summed cost, Section 11, and for plates within a right angle each).
- Stop adding steps when the price of a step outweighs what it saves. With a
  price per step and a square-law cost, the best number of steps is
  `distance × √(cost_rate / price)` (**proved** that equal parts give the
  least total; solving for the count is one line of algebra, and a run takes
  a neighbouring whole number).
- In a diffusion sampler, more steps remove the error of stepping, not the
  error of the model (**measured** in a one-dimensional stand-in).
- Do not count on warm-up to raise the largest rate without trying it
  (**measured**: it mostly did not here).

## How this meets the squiggly line

A path made of many small turns is a squiggly path. The lemma says such a path
can deliver what a path with a few big turns cannot (**proved** for plates).
Depth buys exactly this: more layers, smaller turns, less lost. It is the
wind tunnel's reason for being long (**argued** for networks; no theorem here
is about a network).

## What is not shown

- **That diffusion models, curricula or annealing have square-law steps.**
  **Open.** Section 11 has small stand-ins only.
- **Warm-up and "easy examples first".** No theorem on this page covers
  either. The warm-up measurement failed its prediction.
- **A moving well that is not a parabola.** The lag theorem is for the parabola. For other
  bottoms only the measurement stands; in the way: no closed form for the solution, so a proof
  would need a comparison argument for the equation that is not written here.
- **A training loss.** The proved costs are numbers charged per step, and the
  light lost in plates. Nothing is proved about gradient steps.
- **What a step really costs to run.** Section 12 assumes the same fixed price
  for every step. Its best count is a real number, not a whole one.
- **Unequal steps beyond summed square costs and plates.** For other costs
  equal steps need not be cheapest (the control of Section 11).
- **That slow powers never help.** Section 13 gives a ceiling. It does not show
  that the true loss stays up when the power is 1 or below.
- **Every count above a right angle.** More plates are proved no worse for every count only when
  the whole turn is within a right angle. In the way for larger turns: the plate that does not
  turn is then not enough, because a single plate may turn past a right angle and its cosine is
  negative.

## Run it yourself

[`small_steps.ipynb`](small_steps.ipynb) has 36 checks and controls; 35
passed and the one that failed is H4. The checks for Sections 11 to 13 were
written first in
[`PREDICTIONS-small-steps-followup.md`](PREDICTIONS-small-steps-followup.md). Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-batches-small-steps-and-budgets/small-steps/small_steps.ipynb
```

The results are saved in `small_steps_results.json`.

## Check yourself

1. A step of size `step_size` costs `3 × step_size²`. Cover a distance of 2
   in 10 steps. What share is guaranteed to be kept, if a step keeps at
   least one minus its cost?
2. A half turn (`angle = π`) is made in 100 plates. What is the floor?
3. A step costs `5 × step_size`. What do 1000 steps over a distance of 2 cost?

**Answers.** (1) By `small_steps_keep`, at least `1 − 3 × 4 / 10 = −0.2`,
which says nothing: too few steps. With 100 steps it is `1 − 0.12 = 0.88`.
(2) `1 − π² / 200 = 0.951`. (3) `5 × 2 = 10`, the same as one step
(`proportional_cost_does_not_shrink`).

## Key takeaways

- Square-law steps: the summed cost is one over the number of steps
  (**proved**).
- Plates: the share lost is at most `angle² / (2 × plate_count)`, and `plate_count` times the
  share lost tends to `angle² / 2` (**proved**), 1.23 for a quarter turn.
- Cost in proportion to size: cutting up gains nothing (**proved**).
- Equal steps are best (**proved** for summed square costs, and for plates).
- With a price per step, the best count makes price and cost equal
  (**proved**).
- Any step loss: at most `step_count` times the loss of one (**proved**).
- That real training methods pay a square law is **open**; the warm-up
  prediction **failed**.

## Our contributions

No new results: the facts about cutting a step into pieces are elementary, and the page adds
one failed prediction and Lean proofs.

- **Negative result.** A linear warm-up over 100 steps was predicted to let a small tanh
  network train at a learning rate at least 1.5 times larger. The median ratio over 5 seeds was
  1.000. **failed**.
- **New proof in Lean.** The bounds for many small steps under a square-law cost, and equal
  steps being cheapest; the proofs checked by Lean (`small_steps_keep`,
  `equal_steps_are_the_cheapest_way_to_cut_a_distance_under_a_square_law_cost`) were written
  for this book. **proved**.
- **Known.** Light turned through many polarisers (Malus's law) and the quantum Zeno effect
  (Misra and Sudarshan 1977).
- **Known.** The limit of the loss of many small turns, and the lag of a particle behind a
  moving parabola, are first-year calculus; the Lean proofs are new here. **proved**.
- **Known.** Bernoulli's inequality and the convexity of a square cost, and the second-order
  error of one Euler step.

## Bibliography

- [@ho2020denoising]
- [@sohldickstein2015deep]
