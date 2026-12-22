# Heat: smoothing as a way to be less steep

**In the repository:**
[`HeatEquation.lean`](HeatEquation.lean),
[`HeatSandwich.lean`](HeatSandwich.lean),
note [`heat-equation.md`](../heat-equation/README.md),
notebook [`heat_equation.ipynb`](heat_equation.ipynb).
**You need:** the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), [Slope](../../the-squiggly-line-theorem/slope/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md), and the chapter [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) for the last statement.

The squiggly line theorem charges a model for its slope. This chapter asks
how a curve that is far too steep can be made less steep, and what that
costs. The way is to smooth it: replace each value by an average of the
values around it. The bounds are exact and proved. How best to choose the
amount of smoothing is only partly settled, and the section "What is not
shown" is part of the result.

Each statement is marked. **Proved**: checked by Lean in the files named
above. **Argued**: written out in plain English in the note, not in Lean.
**Measured**: the notebook's output only. **Recollected**: textbook, not
proved here.

## The idea

People who train models blur images and add noise to inputs, and expect a
smoother model. Here smoothing has one definition. **Heat for a time `time`**
turns a curve into a new one. Its value at an input is the average of the
old curve at nearby inputs, where the weight of a shift is a bell curve of
mean 0 and **variance** `2 × time` (spread `√(2 × time)`). Time 0 changes
nothing, and a longer time spreads the average wider. The name comes from
the heat equation, of which this average is the solution formula
(**recollected**, textbook). The Lean never uses the equation. The notebook
checks the link on a zigzag: the two sides of the equation differ by 5.73e-05
of the largest second difference, against 0.500 for a bell of variance `time`.

> After heat, a curve that was only bounded has a slope limit that falls like
> 1 over the root of the time. A curve with a slope limit keeps it, and is
> moved by at most that limit times the root of the time. So the product of
> the slope you buy and the distance you pay does not depend on the time.
> Noise on the input is heat, plus a charge.

(**Proved**, with the limits in "What is not shown".)

## An example you can do by hand

Take two times, 0.5 and 2. The bell has variance 1 (spread 1) at the first
and 4 (spread 2) at the second.

- **A wave.** `sin(input)`: amplitude 1, frequency 1. Heat leaves it a wave
  times the fade `exp(-frequency² × time)`: `exp(-0.5)` = 0.6065 at time 0.5
  and `exp(-2)` = 0.1353 at time 2. These are its slopes at input 0. The
  ceiling for any frequency is `1 / √(2 × e × time)`, with e = 2.718...: at
  time 0.5 it is `1 / √e` = 0.6065, reached because frequency 1 is
  `1 / √(2 × 0.5)`; at time 2 it is 0.3033, above 0.1353.
- **A step.** The curve that is -1 left of 0 and 1 right of it is bounded by
  1 and has no slope at 0. Heated, its slope at 0 is `1 / √(π × time)`:
  `1 / √1.5708` = 0.7979 at time 0.5 and `1 / √6.2832` = 0.3989 at time 2.
- **A cone.** `|input|` has slope limit 1. Heat raises its tip by the mean of
  `|shift|`, `√(4 × time / π)`: `√0.6366` = 0.7979 at time 0.5 and `√2.5465`
  = 1.5958 at time 2.
- **The product.** 0.7979 × 0.7979 = 0.6366 and 0.3989 × 1.5958 = 0.6366, both
  `2 × bound × slope_limit / π` = `2 / π` for bound 1 and slope limit 1.
- **The sandwich.** At time 0.5 a curve with bound 1 and slope limit 1 has
  heated slope and vertical error at most 0.7979. The stretch of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) is
  `√(1 + 0.7979²)` = 1.2793. If the error is at its bound, the nearest
  distance is between `0.7979 / 1.2793` = 0.6237 and 0.7979.

![Top: three curves before heat and after heat for time 0.5 and 2: a wave of frequency 1 that shrinks, a step that gets slopes 0.7979 and 0.3989 at input 0, and a cone whose tip is raised by 0.7979 and 1.5958. Bottom: the bell curves of variance 1 and 4 that do the averaging. A schematic of the example.](heat-by-hand.png)

*Diagram of the example above, drawn from its numbers by
the `## Diagrams` section of `book/connection-to-heat-and-smoothing/heat/heat_equation.ipynb`; it is a schematic,
not a measurement. In the top row, look at the grey curve before heat and the
two heated curves: the wave only shrinks, the step gets a slope, and the cone
rises at its tip and keeps its slope elsewhere. In the bottom row, look at the
wider, lower bell for time 2: the wider the bell, the more the curve moves.*

The step and the cone are different curves. The step is bounded and has no
slope limit, the cone has a slope limit and no bound. No curve here is extreme
for both.

## The statement

The definition. `RealFunction` is a function from numbers to numbers, and
`gaussianReal 0 (2 * time)` is the bell of mean 0 and variance `2 * time`.

```lean
noncomputable def APPLY_HEAT
    (time : ℝ≥0)
    (curve : RealFunction) : RealFunction :=
  fun input => ∫ shift, curve (input + shift) ∂(gaussianReal 0 (2 * time))
```

The first statement is for one wave: heat keeps it a wave and fades it.

```lean
theorem heat_keeps_a_wave_a_wave
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let fade         := Real.exp (-(frequency ^ 2 * time))  -- the average cosine under a bell curve of variance `2 * time`
    let faded_wave   := fun input : ℝ =>
      amplitude * fade * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    heated_wave = faded_wave := by
```

*Read aloud:* heat for `time` turns a wave into the same wave, with the same
frequency and phase, times `exp(-frequency² × time)`.

`∫ shift, ... ∂(...)` is the average over the shift, and `ℝ≥0` is the numbers
that are not negative. By `heated_wave_has_slope_fading_with_frequency` the
slope limit is `|amplitude| × |frequency| × fade`.
`heated_wave_has_slope_at_most_one_over_root_two_e_time` says it is at most
`|amplitude| / √(2 × e × time)` whatever the frequency, and
`fading_slope_reaches_one_over_root_two_e_time` says the frequency
`1 / √(2 × time)` reaches it. A high wave dies faster than a low one, because
the fade has the frequency squared in it.

The second statement needs no slope at all. The curve only has to be bounded.

```lean
theorem heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time
    (curve : RealFunction)
    (bound : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (curve_is_measurable : Measurable curve)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound) :
    let slope_limit  : ℝ≥0 := Real.toNNReal (bound / Real.sqrt (PI * time))  -- `bound` times the area between two bells
    let heated_curve := APPLY_HEAT time curve
    LipschitzWith slope_limit heated_curve := by
```

*Read aloud:* a measurable curve that is never larger than `bound` in size has,
for every positive time, a heated version of slope limit
`bound / √(π × time)`.

`Measurable` only rules out curves too wild to average, and `LipschitzWith
slope_limit` is the slope limit of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md).
`heated_curve_is_bounded_by_the_same_bound` adds that heat keeps the bound.
The constant is sharp: the step of the example reaches it (**argued**: the
formula `bound × erf(input / √(4 × time))` is textbook, and the notebook
measures the ratio 1.0000 at every time). The Lean states only the upper
bound.

The third statement is the price. A curve with a slope limit is moved.

```lean
theorem heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root
    (curve : RealFunction)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (input : ℝ) :
    let heated_curve := APPLY_HEAT time curve
    let movement     := |heated_curve input - curve input|
    let ceiling      := slope_limit * Real.sqrt (4 * time / PI)
    movement ≤ ceiling := by
```

*Read aloud:* at every input, heat for `time` moves a curve of slope limit
`slope_limit` by at most `slope_limit × √(4 × time / π)`.

The mean distance of the bell is
`average_distance_under_the_heat_bell_is_root_four_time_over_pi`.
`heat_moves_the_cone_by_exactly_that_much` says the cone reaches the bound, so
no smaller constant holds. `heat_keeps_a_slope_limit` says the heated curve
still has the slope limit: heat never steepens.

The fourth statement puts these into the sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md), with
`GET_SLOPE_AFTER_HEAT` = `min(slope_limit, bound / √(π × time))` and
`GET_ERROR_AFTER_HEAT` = `min(slope_limit × √(4 × time / π), 2 × bound)`.

```lean
theorem sandwich_after_heat
    (curve : RealFunction)
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (data_input : ℝ) :
    let heated_curve     := APPLY_HEAT time curve
    let data_point       : DataPoint ℝ := (data_input, curve data_input)
    let slope_after_heat := GET_SLOPE_AFTER_HEAT bound slope_limit time
    let error_ceiling    := GET_ERROR_AFTER_HEAT bound slope_limit time
    let vertical_error   := GET_VERTICAL_ERROR heated_curve data_point
    let nearest_distance := GET_NEAREST_DISTANCE heated_curve data_point
    let stretch          := √(1 + slope_after_heat ^ 2)  -- Pythagoras: 1 across, slope up
    let slope_is_at_most_that : Prop :=
      LipschitzWith (Real.toNNReal slope_after_heat) heated_curve
    let error_is_at_most_that : Prop := vertical_error ≤ error_ceiling
    let distance_is_at_least  : Prop :=
      vertical_error / stretch ≤ nearest_distance
    let distance_is_at_most   : Prop := nearest_distance ≤ vertical_error
    slope_is_at_most_that ∧ error_is_at_most_that
      ∧ distance_is_at_least ∧ distance_is_at_most := by
```

*Read aloud:* for a curve with a bound and a slope limit and a data point on
it, after heat the model has slope limit `GET_SLOPE_AFTER_HEAT`, its vertical
error is at most `GET_ERROR_AFTER_HEAT`, and its nearest distance to the data
point is between the vertical error over the stretch and the vertical error.

The two bounds trade. The slope bound falls like `1 / √time`, the error bound
rises like `√time`, and the roots cancel:

```
slope bound × error bound = 2 × bound × slope_limit / π     (for every time)
```

`slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi` says the
product of the capped bounds is never above that number.
`slope_times_error_after_heat_is_the_ceiling_exactly_between_two_times` says it
equals it exactly for times between `bound² / (π × slope_limit²)` and
`π × bound² / slope_limit²`: 0.3183 and 3.1416 for bound 1 and slope limit 1,
so both example times are inside. Outside, one cap bites and the product is
smaller.

**A common misunderstanding.** "The best time is where slope and error
balance." Let `tolerance` be how far wrong the input may be. The worst vertical
error over inputs within `tolerance` is at most the error bound plus
`tolerance` times the slope bound, `GET_CLASS_ROBUST_BOUND`. Without the two
caps that has a floor, `√(8 × tolerance × bound × slope_limit / π)`, reached at
time `tolerance × bound / (2 × slope_limit)`
(`uncapped_class_bound_is_at_least_its_floor`,
`uncapped_class_bound_reaches_its_floor_at_the_balance_time`). With the caps,
the bound that actually holds, `class_bound_is_never_below_the_better_end` says
it is at least `min(tolerance × slope_limit, 2 × bound)`. The first is the
limit at time 0 (do nothing), the second at infinite time (flatten), and the
bound tends to each (`class_bound_tends_to_do_nothing_as_time_goes_to_zero`,
`class_bound_tends_to_flatten_as_time_goes_to_infinity`). So for the class
"bounded by `bound`, slope limit `slope_limit`" no time in between beats the
better end.

For a particular curve the answer differs. One wave has the bound
`|amplitude| × (1 - fade) + tolerance × |amplitude| × |frequency| × fade`
(`GET_WAVE_ROBUST_BOUND`). It rises for ever if `tolerance × |frequency|` is
below 1 (`wave_bound_rises_when_the_tolerance_is_short`), falls for ever if it
is above 1 (`wave_bound_falls_when_the_tolerance_is_long`), and is flat at 1
(`wave_bound_is_flat_when_the_tolerance_is_the_wavelength_over_two_pi`). So
`wave_bound_has_no_best_time_after_zero`. A sum of waves adds the bounds of its
waves (`GET_WAVE_SUM_ROBUST_BOUND`), and heat kills the highest waves first. If
the bound falls at time 0 and one wave has `tolerance × |frequency|` below 1,
some time after 0 gives its smallest value
(`wave_sum_has_a_best_time_in_the_middle_when_it_falls_first`). The Lean's own
example is `two_waves_of_the_example_have_a_best_time_in_the_middle`: amplitudes
1 and 1, frequencies 0.5 and 5, tolerance 1. The Lean says that the time
exists, not what it is.

The fifth statement is about noise.

```lean
theorem input_noise_is_heat_plus_a_variance_charge
    (curve : RealFunction)
    (noise_spread : ℝ≥0)
    (input : ℝ)
    (label : ℝ)
    (output_is_square_integrable :
      MemLp (fun shift => curve (input + shift)) 2
        (gaussianReal 0 (noise_spread ^ 2))) :
    let noise        := gaussianReal 0 (noise_spread ^ 2)
    let time         : ℝ≥0 := noise_spread ^ 2 / 2  -- heat bell variance is `2 * time`
    let noisy_output := fun shift : ℝ => curve (input + shift)
    let noisy_loss   := ∫ shift, (noisy_output shift - label) ^ 2 ∂noise
    let heated_loss  := (APPLY_HEAT time curve input - label) ^ 2
    let charge       := variance noisy_output noise
    noisy_loss = heated_loss + charge := by
```

*Read aloud:* if the input is shaken by a bell of spread `noise_spread`, the
average squared error is the squared error of the curve heated for
`noise_spread² / 2`, plus the variance of the noisy output.

`MemLp ... 2` says the noisy output has a finite second moment, and `variance`
is its variance over the noise. For a curve of slope limit `slope_limit` the
charge is between 0 and `slope_limit² × noise_spread²`
(`noise_charge_is_at_most_slope_limit_squared_times_spread_squared`, joined to
the identity in `input_noise_is_heat_plus_a_charge_for_a_curve_with_a_slope_limit`).
For any loss convex in the prediction the noisy loss is at least the loss of
the heated curve (`noisy_loss_is_at_least_the_loss_of_the_heated_curve`). Heat
leaves a line unchanged (`heat_leaves_a_line_unchanged`) and the charge is
exactly `slope² × noise_spread²`
(`input_noise_on_a_line_costs_slope_squared_times_spread_squared`): the
statement `input_noise_is_a_charge_on_slope` of the chapter [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md).

## Why it is true

**One wave.** Split `sin(frequency × (input + shift) + phase)` into the sine
at the input times `cos(frequency × shift)`, plus the cosine at the input
times `sin(frequency × shift)`. The bell is even and that sine is odd, so the
second part averages to 0. The first is the average cosine under a bell of
variance `2 × time`, `exp(-frequency² × time)`
(`average_cosine_under_a_bell_curve_is_a_bump`, from `RandomFourier.lean`, met in the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)). The
slope follows because a sine changes at most as fast as its angle. For the
ceiling, call `2 × frequency² × time` the number. The claim is that
`number × exp(-number) × e` is at most 1, which is `number + 1 ≤ exp(number)`
taken at `number - 1`.

**A bounded curve.** Two heated values are averages of the same curve against
two bells, one moved sideways by the gap. They differ by at most `bound` times
the area between the bells. The bells cross in the middle, and the area between
them is at most twice the gap times the peak height `1 / √(4 × π × time)`.
That is the gap over `√(π × time)`.

**A slope limit.** At a shift the curve changes by at most
`slope_limit × |shift|`, so the heated value differs by at most `slope_limit`
times the mean of `|shift|`. That mean is twice the variance times the peak:
`2 × 2 × time / (2 × √(π × time))` = `√(4 × time / π)`. The slope limit is
kept because each shifted copy has it, and an average of numbers at most a
limit is at most the limit.

**The sandwich.** Compose these with the sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md). The error is
at most `2 × bound` because the curve and its heated version are each at most
`bound` in size. The product is `√time` against `1 / √time`.

**The best time.** The bound of one wave is `|amplitude|` plus
`(tolerance × |frequency| - 1) × |amplitude| × fade`
(`wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade`) and the fade only
falls, so the sign of `tolerance × |frequency| - 1` decides rise or fall at
every time. For a sum, the slope of the bound in time is continuous. Negative
at 0 and positive later, it makes the smallest value on the stretch between
fall in the middle. For the class, the uncapped bound is two terms whose
product is free of time, so it is at least twice the root of that product.
With the caps there are three cases: slope cap, error cap, neither.

**Noise.** Expand the squared error around the mean of the noisy output:
`(mean - label)²` plus the variance. The mean is the heated curve, since
`2 × time = noise_spread²`. The variance is at most the average squared
distance from `curve(input)`, at most `slope_limit² × noise_spread²`. The
convex case is Jensen's inequality.

![Left: the curve sin(input), eight copies of it seen through noisy inputs, their average over 4000 draws and the heated curve 0.6065 times sin(input) lying on top of it. Right: a histogram of the noisy outputs at input π/2, with the label 1, their average 0.6065 and the spread of the charge 0.1998. A schematic of an example, with a seeded sample.](heat-noise-is-heat.png)

*Diagram of the noise statement, drawn by
the `## Diagrams` section of `book/connection-to-heat-and-smoothing/heat/heat_equation.ipynb` for `sin(input)` with
`noise_spread` 1, so `time` is 0.5. It is a schematic: the closed forms are
asserted in the script, and the sample is seeded. On the left, look at the
purple average lying on the green heated curve: the average over noise is
heat. On the right (bars cut off at the top), look at the gap between the
label 1 and the average 0.6065, and at the spread around the average. The
noisy loss for the label 1 is `(0.6065 - 1)² + 0.1998` = 0.1548 + 0.1998 =
0.3546, which is also `(1 + exp(-2)) / 2 - 2 × exp(-0.5) + 1` computed
directly. The charge is below the ceiling `slope_limit² × noise_spread²` = 1.*

## What it explains

Adding noise to the input is common practice, and the expectation is a
smoother model (**recollected**, common practice, no source named here). For
squared error and a curve with a slope limit, the proof says what that is:
noise of spread `noise_spread` is the loss of the curve heated for
`noise_spread² / 2`, plus a charge of at most `slope_limit² × noise_spread²`,
the line's charge of the chapter [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) with the slope replaced by the slope limit.
Heat also kills fast waves first. A wave of frequency 2 has fade
`exp(-4 × time)` against `exp(-time)` for frequency 1, and squeezing a wave by
2 (the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)) gives the same fade as waiting four times as long. A squeezed
sine is among the first things heat removes. And the slope bought with heat is
paid for in distance, at a price that does not depend on the time: the product
`2 × bound × slope_limit / π`.

## How this meets the squiggly line

It uses slope and the sandwich (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)), nearness (the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md)) and the sine
(the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)), and it is an average, the idea of part VI. Heat is the opposite of
the squeeze: the squeeze multiplies every frequency, and heat multiplies each
wave by a fade that falls with the frequency squared. The squiggly line
theorem charged for slope. Heat reduces that charge at a price in distance,
and the `tolerance` of the best-time question is the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md)'s "a small shift
cashes it in", in numbers. Nothing here concerns the other two claims of
the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), closer to every label and no better in expected loss.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each for its own model,
a curve after heat for a time `time` (`APPLY_HEAT`). The dial is `time`, and it turns the other way: more heat makes
the curve less squiggly.
The rows after the four claims are the further questions of the tables of the variants: does the model learn faster,
does it show double descent, and what does each habit of training do to it. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model, and the row says why.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `sandwich_after_heat`: for a data point on the curve before heat, the nearest distance to the heated curve is between the vertical error over `√(1 + slope²)` and the vertical error, with the slope after heat at most `GET_SLOPE_AFTER_HEAT` and the vertical error at most `GET_ERROR_AFTER_HEAT`. The slope bound falls like `1 / √time` and the error bound rises like `√time`, and their product is at most `2 × bound × slope_limit / π` at every time (`slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi`). **Measured**: both sides held at 2914 data points. The upper side here is the vertical error, not a reach that falls with the dial. |
| Vanishes | open | The section "How this meets the squiggly line" says that nothing on this page concerns "closer to every label". What is proved is how far heat moves a curve with a slope limit: at most `slope_limit × √(4 × time / π)` (`heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root`), a bound that grows with the time. |
| Flat | open | The same sentence: nothing on this page concerns "no better in expected loss". |
| Warp | open | No warp theorem is stated. The `tolerance` of the best-time question is a shift of the input of a given size, and the page uses it to bound the worst error, not to fit a target. |
| Learns faster | n/a | "The curve is given and nothing is trained." The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Double descent | n/a | Nothing is fitted to data, so there is no test error. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Robustness | proved | The robust bound of the page is the error bound plus `tolerance` times the slope bound (`GET_CLASS_ROBUST_BOUND`): a bound on the worst vertical error over inputs within `tolerance`. For the class of curves with a bound and a slope limit, no time beats the better end (`class_bound_is_never_below_the_better_end`). For one wave the bound has no best time after zero (`wave_bound_has_no_best_time_after_zero`), and for a sum of waves it can have one in the middle (`wave_sum_has_a_best_time_in_the_middle_when_it_falls_first`). **Measured**: for two waves the best time of the error is 0.093, and of the bound 0.2701. These are statements about a given curve under heat, not about a trained network. |
| Spectral bias | n/a | Nothing is trained, so nothing is learned first. What is proved is the fade of heat: a wave stays a wave and is multiplied by `exp(-frequency² × time)` (`heat_keeps_a_wave_a_wave`), so heat removes the high waves first. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Benign overfitting | n/a | Nothing is fitted to noisy labels. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Depth separation | n/a | The model is a curve of one input and has no layers. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has no layers. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | n/a | There are no weights. The regulariser on this page is noise on the input, which is heat plus a charge (`input_noise_is_heat_plus_a_variance_charge`). The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Flat minima | n/a | No loss is minimised over weights. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Pruning | n/a | There are no weights to remove. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Forgetting | n/a | Nothing is trained, so nothing is forgotten. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Edge of stability | n/a | There is no training step. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |
| Same kernel | n/a | Nothing is trained, so there is no kernel of training to compare. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is open. |

## Run it yourself

The notebook `book/connection-to-heat-and-smoothing/heat/heat_equation.ipynb` computes heat by
quadrature on a fine lattice, and by a Monte Carlo average where noted. It
trains nothing. Its predictions and stop rules are in its cells, written
before each run, and its 43 checks pass. "From the formula" marks a formula of
the Lean evaluated, not a measurement. This is evidence and not a proof: the
Lean proves, the notebook measures.

| Claim | Measured |
|---|---|
| Heat is the bell of variance `2 × time` | Zigzag at time 0.3: relative gap between time derivative and second derivative 5.73e-05; 0.500 with variance `time`. Monte Carlo against quadrature at 5 inputs: within 0.43 standard errors (24.1 to 309.1 with spread `√time`). |
| A wave | 24 draws: largest gap to `amplitude × fade × sin` 1.64e-15 times the amplitude (0.250 with the fade of the other convention). Largest slope against the ceiling: 4.28875 against 4.28882 at time 0.01, 0.19180 against 0.19180 at time 5; never above it, at least 0.99998 of it at four times, peak at 0.997 of `1 / √(2 × time)`. Control: at frequency `1 / √time` the slope is 0.858 of the ceiling. |
| A bounded curve | 5 curves, 7 times: largest slope over `bound / √(π × time)` is 1.000000 at most, over 35 cases. The step reaches 1.0000 at every time. The square wave: 1.0000 at times 0.01 and 0.03, 0.0037 at time 3. Control: the curve `input` with bound taken as 6 has slope 1.0000 against the bound 3.3851 at time 1 (holds), 0.6180 at time 30 and 0.3385 at time 100 (broken). |
| A slope limit | Slope limit 3, 4 curves, 6 times: largest move over `slope_limit × √(4 × time / π)` 0.999992, largest heated slope over the slope limit 1.000000; the cone is at least 0.999992. Control: `√|input|` has no slope limit and moves 3.44 times what its coarse slope allows. |
| The sandwich | 3 curves (bound 1, slope limits 3, 3 and 0.5), 40 times: largest slope over its bound 1.000000, largest error over its bound 0.999993. At 2914 data points the nearest distance is at most the vertical error and at least the vertical error over the stretch. Control: with slope 0 the lower bound is false at 2254 of 2816 points with an error. |
| The product | From the formula: the product of the bounds equals the ceiling between the two times (worst gap 3.3e-16) and is at most 0.99436 of it outside. Measured, largest slope times error over the ceiling: 0.6115 for a triangle wave (time 0.022), 0.6566 for a reflected zigzag (time 0.034), 0.6118 for a gentle triangle wave (time 0.823). |
| Best time, bound, two waves | From the formula, amplitudes 1 and 1, frequencies 0.5 and 5, tolerance 1: bound 5.5 at time 0 and 2 at large time; smallest value 1.53732 at time 0.27009, where its slope in time is -8.3e-17. Its slope at time 0 is -99.8750. |
| Best time, measured error, same waves | 5 seeded draws of the phases, 81 times: the error is under the bound everywhere (largest error minus bound -7.0e-04). Best time 0.093 in all five. Error 2.3200 to 2.3225 at time 0, 1.4651 to 1.4669 at 0.093, 1.9904 to 1.9990 at 30; bound at 0.093: 1.9030. |
| One wave, frequency 0.5 and 5 | Frequency 0.5: bound increasing, measured error 0.4948 at time 0, 0.4794 at its best time 0.521, 0.9995 at time 30. Frequency 5: 2.0000 at time 0, best time 1.587 with 1.0000, 1.0000 at time 30. The measured values are within 1.9e-08 and 5.6e-06 of `√(1 + fade² - 2 × fade × cos(0.5))` and `1 + fade`. |
| Noise is heat | `noise_spread` 0.4 (`time` 0.08), slope limit 2, 3 curves, 8 inputs, 10^6 draws. Mean within 1.91 standard errors of the heat at all 24 points (19 of 24 beyond 4 with twice the time). Noisy loss against heated loss plus charge: largest deviation 1.90 standard errors. Charges 0.0302 to 0.6400 against the ceiling 0.64: the cone reaches 1.0000, the zigzag 0.5745, `sin(2 × input)` 0.5640. Control: for `input²`, no slope limit, the variance is 5.816 against 0.64. |

![Measured largest slope, measured largest vertical error and their product against heat time on log axes, for a reflected zigzag with bound 1 and slope limit 3, with the two bounds and the product ceiling](heat-slope-and-error.png)

The graph is **measured**, from the sandwich and product rows. Look at the
purple slope and the orange error: the slope starts at its limit 3 and falls
under the dashed green bound, and the error rises from near 0 under the dotted
green bound. The brown product stays under the grey ceiling
`2 × bound × slope_limit / π` = 1.90986, and never touches it.

Run it with `jupyter nbconvert --to notebook --execute --inplace
book/connection-to-heat-and-smoothing/heat/heat_equation.ipynb`.

## What is not shown

- **The product ceiling is sharp for the two bounds, not for measurements.** The
  Lean proves the product of the two bounds equals the ceiling between two
  times. The measured product of the real slope and the real error reaches only
  0.66 of it (0.6566 at best) on the curves tried, and no single curve was found
  that attains it. The step is extreme for the slope bound and the cone for the
  error bound, and they are different curves. Whether a curve with both a bound
  and a slope limit comes closer is open here.
- **The bound's best time is not the error's.** For the two waves the bound's
  best time is 0.2701 and the measured error's is 0.093. Both are in the
  middle, and they differ: the bound is a worst case. The Lean says a best time
  of the bound exists and gives no value.
- **One wave: bound and error disagree.** For frequency 0.5 and tolerance 1 the
  bound is monotone, but the real error is not: it is
  `√(1 + fade² - 2 × fade × cos(0.5))` with `fade = exp(-frequency² × time)`,
  smallest at time 0.521 (value `sin(0.5)` = 0.4794). That formula is **argued**,
  derived for the notebook and in neither the Lean nor the note, and measured
  to within 1.9e-08. "No best time for one wave" is about the bound.
- **For the class "bounded by `bound`, slope limit `slope_limit`" there is no
  interior best time.** The bound is at least `min(tolerance × slope_limit,
  2 × bound)`. A gain from heat for a given curve comes from its waves, not from
  these two numbers.
- **The objective is a choice.** `tolerance` has a meaning, but it is not the
  book's loss. For another objective the best time differs.
- **The sharpness of `bound / √(π × time)` is argued**, as above, and so is the
  worst-case error of a wave. The Lean states upper bounds only.
- **One input, finite sums.** Every statement is for a curve of one input. The
  sums of waves are finite, so the fractal series of the chapter [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) is not covered.
- **The charge.** `slope_limit² × noise_spread²` is reached by a line and is
  well below it near a kink (0.3634 of it at the tip of the cone). The
  minimiser of heated loss plus charge is not the heated curve, because the
  charge is not zero (**argued**, a reading).
- **The model is a simplified one.** The curve is given and nothing is trained.
  Nothing here says that a trained network follows heat. Noise on the input
  averages the loss, which is not gradient descent.

## Check yourself

1. A wave has amplitude 2 and frequency 2. What is its slope limit after heat
   for time 0.125, and does it reach the ceiling for every frequency?
2. A curve is bounded by 3 and has slope limit 2. What is the ceiling of the
   product of the two bounds, for which times does the product equal it, and
   what are the two bounds at time 2?
3. A line with slope 0.5 is seen through input noise of spread 2. What is the
   charge, and what is the heated line?

**Answers.** (1) The fade is `exp(-2² × 0.125)` = `exp(-0.5)` = 0.6065, so the
slope limit is `2 × 2 × 0.6065` = 2.426, by
`heated_wave_has_slope_fading_with_frequency`. The ceiling is
`2 / √(2 × e × 0.125)` = `2 / 0.8243` = 2.426. They are equal, because
frequency 2 is `1 / √(2 × 0.125)`, the frequency of
`fading_slope_reaches_one_over_root_two_e_time`. (2) The ceiling is
`2 × 3 × 2 / π` = 3.8197, by
`slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi`. The
product equals it between `9 / (4 × π)` = 0.7162 and `9 × π / 4` = 7.0686, by
`slope_times_error_after_heat_is_the_ceiling_exactly_between_two_times`, so time
2 is inside. The slope bound is `min(2, 3 / √(2 × π))` = `min(2, 1.1968)` = 1.1968
and the error bound is `min(2 × √(8 / π), 6)` = `min(3.1915, 6)` = 3.1915. Their
product is 3.8197. (3) Heat leaves a line unchanged
(`heat_leaves_a_line_unchanged`), so the heated line is the line. The charge is
`0.5² × 2²` = 1, by
`input_noise_on_a_line_costs_slope_squared_times_spread_squared`, and the noisy
loss is the plain loss plus 1.

Previous: [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) · Next: [Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md)
