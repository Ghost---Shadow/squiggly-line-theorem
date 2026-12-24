# Smoothing: what blurring a curve buys and what it costs

**Proofs:** [`HeatSandwich.lean`](HeatSandwich.lean), [`HeatExact.lean`](HeatExact.lean), [`HeatFourClaims.lean`](HeatFourClaims.lean), [`HeatEquation.lean`](HeatEquation.lean), [`HeatRamp.lean`](HeatRamp.lean), [`HeatWaveSum.lean`](HeatWaveSum.lean), [`HeatSeveralInputs.lean`](HeatSeveralInputs.lean).
**Experiments:** [`heat_equation.ipynb`](heat_equation.ipynb), [`heat_exact.ipynb`](heat_exact.ipynb) and [`heat_four_claims.ipynb`](heat_four_claims.ipynb), with the predictions of the last two written before the runs in [`PREDICTIONS-heat-exact.md`](PREDICTIONS-heat-exact.md) and [`PREDICTIONS-heat-four-claims.md`](PREDICTIONS-heat-four-claims.md). Two more: [`heat_wave_sum.ipynb`](heat_wave_sum.ipynb) ([predictions](PREDICTIONS-heat-wave-sum.md)) and [`heat_noise_seeds.ipynb`](heat_noise_seeds.ipynb) ([predictions](PREDICTIONS-heat-noise-seeds.md)).
**In the repository:** the plain English of the first proofs is the note [`heat-equation`](../heat-equation/README.md). The page leans on [Slope](../../the-squiggly-line-theorem/slope/README.md) and [Nearness](../../the-squiggly-line-theorem/nearness/README.md).

> **Why it matters.** Smoothing makes a curve gentler and moves it away from its data. This page states
> the price of each.
>
> **Where it fits.** A tool that runs the book's trade between slope and distance backwards. [Heat and
> the squiggly line](../heat-equation/README.md) holds the early note.

> Smooth a curve: replace each value by a weighted average of the values around it. A curve
> that was only bounded gets a slope limit, which falls like 1 over the root of the amount of
> smoothing. A curve that had a slope limit keeps it and is moved, by at most that limit times
> the root of the amount. So slope is bought with distance, and the product of the two has a
> ceiling that no single curve reaches. Noise on the input is this smoothing plus a charge.
> For an input that may be wrong by a tolerance, the best amount of smoothing for one wave is
> noise of about the size of the tolerance, and it helps little unless the wave is short.
> A smoothed sine is a sine of a smaller amplitude, so the squiggly line theorem holds for
> it in a narrower band, and a fixed amount of smoothing flattens a sine that is squiggly
> enough.

**How to read this page.** Section 1 shows a steep curve being smoothed, with numbers.
Section 2 fixes the notation, with the standard names beside the book's words, and the
smoothing as PyTorch pseudocode. Section 3 is an example you can do by hand. Sections 4 to 8
are the five theorems, the one that the most other results rest on first: what smoothing
buys and what it costs, the cost exactly, the worst error when the input is wrong, noise on
the input, and what smoothing does to one wave. Section 9 asks what is left of the four
claims of the squiggly line theorem after smoothing. Section 10 is what to do with it: how
much to smooth, when it helps, and how to do it. Read a theorem's plain words first and its Lean
statement only if you want the exact hypotheses.

**Prerequisites.** **You need:** the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md),
[Slope](../../the-squiggly-line-theorem/slope/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and
[Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md). Section 7 uses the chapter
[Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from a notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

## The main claim

> Smooth a curve by replacing each value with a weighted average of the values around it. A curve
> that was only bounded gets a slope limit, and a curve that had a slope limit keeps it and is
> moved, by at most that limit times the root of the amount of smoothing. So slope is bought with
> distance.

**The picture** is in [1. A curve that is too steep](#1-a-curve-that-is-too-steep), and **the Lean statement** is in [4. What smoothing buys and what it costs](#4-what-smoothing-buys-and-what-it-costs).

In Lean, smoothing with its slope limit, its error ceiling and the two bounds on the distance:

```lean
theorem toasted_sandwich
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

The pages after this one are details, and optional:

- [Heat and the squiggly line](../heat-equation/README.md)
- [A denoiser that runs heat backwards](../a-denoiser-that-runs-heat-backwards/README.md)
- [The false vacuum: a wave in two valleys](../a-wave-in-two-valleys/README.md)

## 1. A curve that is too steep

The squiggly line theorem charges a model for its slope. Take a zigzag that stays between −1
and 1 and has slope 3 or −3 everywhere, and smooth it more and more.

| Amount of smoothing (`time`) | Largest slope after | Largest vertical move | Slope × move (its ceiling is 1.9099) |
|---|---|---|---|
| 0.005 | 2.9954 | 0.2394 | 0.7170 |
| 0.042 | 1.8085 | 0.6824 | 1.2342 |
| 0.352 | 0.3571 | 1.1530 | 0.4118 |
| 2.950 | 0.0969 | 1.2260 | 0.1188 |
| 20 | 0.0235 | 1.1853 | 0.0279 |

(**measured**, one seeded zigzag, `heat_equation.ipynb`. Before any smoothing the slope is 3
and nothing has moved.)

![Measured largest slope, measured largest vertical error and their product against heat time on log axes, for a reflected zigzag with bound 1 and slope limit 3, with the two bounds and the product ceiling](heat-slope-and-error.png)

The slope falls and the curve moves away from where it was. Nothing is free: by the time
the slope is down to 1.8, the curve is 0.68 away from itself somewhere, on a curve whose
whole height is 2. The rest of the page says how much slope a given amount of
smoothing buys (Section 4), what it costs exactly (Section 5), and when the trade is worth
making (Sections 6 and 9).

## 2. Setting and notation

| The book's word | Standard name | What it is |
|---|---|---|
| heat for a time `time` | Gaussian smoothing, Gaussian blur, the Weierstrass transform, the solution formula of the heat equation | the average of the curve at nearby inputs, where the weight of a shift is a bell curve of mean 0 and variance `2 × time` |
| bell curve | Gaussian, normal density | the weight of the average. Its spread (standard deviation) is `√(2 × time)` |
| bound | sup norm, `L∞` norm | the largest size of the curve |
| slope limit | Lipschitz constant | the largest slope of the curve (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) |
| movement | approximation error, the bias of the smoother | how far the heated curve is from the curve, at one input |
| fade | Fourier multiplier, Gaussian low-pass filter | `exp(-frequency² × time)`, what heat multiplies a wave by |
| tolerance | perturbation radius, the `ε` of robustness | how far wrong the input may be |
| turn | phase shift | `frequency × tolerance`, how far the angle of a wave moves when the input is wrong by the tolerance |
| worst error within the tolerance | robust error, adversarial error for one input | the largest vertical distance between the heated curve at an input within the tolerance and the label |
| noise spread | standard deviation of the input noise, `σ` | the spread of the bell curve that shakes the input. It is heat for `time = noise_spread² / 2` |
| charge | variance term | the variance of the output over the noise |

The Lean files call the smoothing **heat**, and so does the rest of this page. The name
comes from the heat equation, of which this average is the solution formula
(**recollected**, textbook). The Lean never uses the equation, and nothing here is
about temperature. `heat_equation.ipynb` checks the link on a zigzag: the two sides of the
equation differ by 5.73e-05 of the largest second difference, against 0.500 for a bell of
variance `time`.

The smoothing, and the worst error within a tolerance:

```python
def apply_heat(curve, inputs, time, draws=4096):
    # the average of the curve at nearby inputs; the shifts have variance 2 * time
    shifts = torch.randn(draws, 1) * math.sqrt(2 * time)
    return curve(inputs + shifts).mean(dim=0)          # inputs and result: (points,)

def worst_error_within(curve, heated_curve, data_inputs, tolerance, offsets=401):
    # the largest vertical distance between the heated curve at an input within
    # `tolerance` of a data input and the label of that data point
    nudges = torch.linspace(-tolerance, tolerance, offsets)[:, None]
    return (heated_curve(data_inputs + nudges) - curve(data_inputs)).abs().max()
```

In Lean the first is one line. `RealFunction` is a function from numbers to numbers,
`gaussianReal 0 (2 * time)` is the bell curve, `∫ shift, ... ∂(...)` is the average over the
shift, and `ℝ≥0` is the numbers that are not negative.

```lean
noncomputable def APPLY_HEAT
    (time : ℝ≥0)
    (curve : RealFunction) : RealFunction :=
  fun input => ∫ shift, curve (input + shift) ∂(gaussianReal 0 (2 * time))
```

## 3. An example you can do by hand

Take two times, 0.5 and 2. The bell has variance 1 (spread 1) at the first and 4 (spread 2)
at the second.

- **A wave.** `sin(input)`: amplitude 1, frequency 1. Heat leaves it a wave times the fade
  `exp(-frequency² × time)`: `exp(-0.5)` = 0.6065 at time 0.5 and `exp(-2)` = 0.1353 at
  time 2. These are its slopes at input 0.
- **A step.** The curve that is −1 left of 0 and 1 right of it is bounded by 1 and has no
  slope at 0. Heated, its slope at 0 is `1 / √(π × time)`: `1 / √1.5708` = 0.7979 at time
  0.5 and `1 / √6.2832` = 0.3989 at time 2.
- **A cone.** `|input|` has slope limit 1. Heat raises its tip by the mean of `|shift|`,
  `√(4 × time / π)`: `√0.6366` = 0.7979 at time 0.5 and `√2.5465` = 1.5958 at time 2.
- **The product.** 0.7979 × 0.7979 = 0.6366 and 0.3989 × 1.5958 = 0.6366, both
  `2 × bound × slope_limit / π` = `2 / π` for bound 1 and slope limit 1.
- **A cone cut off at the bound.** The step has no slope limit and the cone has no bound.
  Cut the cone off at height 2 and lower it by 1: it now stays between −1 and 1. Heat raises
  its tip by the mean of `min(|shift|, 2)`, which is 0.7809 at time 0.5 and 1.2625
  at time 2: less than the cone's 0.7979 and 1.5958, because far shifts count as 2 and no
  more.
- **A wrong input.** `sin(0.5 × input)`, and the input may be wrong by 1. The angle is then
  wrong by the turn `0.5 × 1 = 0.5`. With no heat the worst error is `2 × sin(0.25)` =
  0.4948. The best heat is the one whose fade is `cos(0.5)` = 0.8776: time
  `−log(0.8776) / 0.25` = 0.5223, where the worst error is `sin(0.5)` = 0.4794. The gain is
  the factor `cos(0.25)` = 0.969, three parts in a hundred. Half the tolerance squared is
  0.5, close to 0.5223.

![Top: three curves before heat and after heat for time 0.5 and 2: a wave of frequency 1 that shrinks, a step that gets slopes 0.7979 and 0.3989 at input 0, and a cone whose tip is raised by 0.7979 and 1.5958. Bottom: the bell curves of variance 1 and 4 that do the averaging. A schematic of the example.](heat-by-hand.png)

*Diagram of the first three items, drawn from their numbers by the `## Diagrams` section of
`heat_equation.ipynb`; it is a schematic, not a measurement. In the top row, look at the
grey curve before heat and the two heated curves: the wave only shrinks, the step gets a
slope, and the cone rises at its tip and keeps its slope elsewhere. In the bottom row, look
at the wider, lower bell for time 2: the wider the bell, the more the curve moves.*

## 4. What smoothing buys and what it costs

### Theorem 1 (the toasted sandwich)

The sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md), after heat: a toasted sandwich. That is
its name in Lean, `toasted_sandwich`.

> A curve bounded by `bound` with slope limit `slope_limit`, heated for `time`, has slope at
> most `min(slope_limit, bound / √(π × time))`. A data point that was on the curve is now at
> a vertical distance of at most `min(slope_limit × √(4 × time / π), 2 × bound)` from it,
> and its nearest distance to the heated curve is between that vertical distance over
> `√(1 + slope²)` and the vertical distance itself. (**proved**)

```lean
theorem toasted_sandwich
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

*Read aloud:* for a curve with a bound and a slope limit and a data point on it, after heat
the model has slope limit `GET_SLOPE_AFTER_HEAT`, its vertical error is at most
`GET_ERROR_AFTER_HEAT`, and its nearest distance to the data point is between the vertical
error over the stretch and the vertical error.

`LipschitzWith` is the slope limit of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md), and
`GET_VERTICAL_ERROR` and `GET_NEAREST_DISTANCE` are its two distances. The theorem is built
from two statements that are each worth knowing alone.

**What it buys: a bounded curve gets a slope limit.**
`heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time` needs no slope at all. A
measurable curve that is never larger than `bound` in size has, after heat for any positive
time, slope at most `bound / √(π × time)`. A step, a square wave, a curve with no slope
limit anywhere: all of them. `heated_curve_is_bounded_by_the_same_bound` adds that heat
keeps the bound. The step of the example reaches the constant (**argued**: the heated step
is `bound × erf(input / √(4 × time))`, textbook, and the notebook measures the ratio 1.0000
at every time; the Lean states the upper bound).

**What it costs: a curve with a slope limit is moved.**
`heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root` says that at every
input, heat moves a curve of slope limit `slope_limit` by at most
`slope_limit × √(4 × time / π)`. The cone reaches it
(`heat_moves_the_cone_by_exactly_that_much`), and heat never steepens
(`heat_keeps_a_slope_limit`).

**The product.** The slope bound falls like `1 / √time`, the error bound rises like
`√time`, and the roots cancel:

```
slope bound × error bound = 2 × bound × slope_limit / π     (for every time)
```

`slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi` says the product of
the capped bounds is never above that number, and
`slope_times_error_after_heat_is_the_ceiling_exactly_between_two_times` says it equals it
for times between `bound² / (π × slope_limit²)` and `π × bound² / slope_limit²`: 0.3183 and
3.1416 for bound 1 and slope limit 1, so both example times are inside. Outside, one cap
bites and the product is smaller.

**Idea of the proof.** Two heated values are averages of the same curve against two bells,
one moved sideways by the gap between the inputs. They differ by at most `bound` times the
area between the bells. The bells cross in the middle, and the area between them is at most
twice the gap times the peak height `1 / √(4 × π × time)`: the gap over `√(π × time)`. For
the cost: at a shift the curve changes by at most `slope_limit × |shift|`, so the heated
value differs by at most `slope_limit` times the mean of `|shift|`, which is
`√(4 × time / π)` (`average_distance_under_the_heat_bell_is_root_four_time_over_pi`). The
slope limit is kept because each shifted copy has it. The rest is the sandwich of the
chapter [Slope](../../the-squiggly-line-theorem/slope/README.md).

![Three panels. Left: largest slope after heat against heat time on log axes for a step, a square wave and a steep zigzag, all bounded by 1, under the line 1 over the root of pi times the time; the step lies on the line. Middle: largest movement against heat time for a cone, a triangle wave and a zigzag of slope limit 1, under the line root of 4 times the time over pi; the cone lies on the line. Right: 300 data points, nearest distance against vertical error, all between the line nearest equals vertical and a lower line.](heat-theorem-1-sandwich.png)

*Graph of Theorem 1, **measured** by the section "Graphs for the theorems" of
`heat_exact.ipynb`; the heat is done on a grid, not by a formula. Left, what heat buys:
three curves bounded by 1. Look at the circles, the step: they lie on the bound
`1 / √(π × time)` at all 12 times (smallest ratio 0.99997), so the bound cannot be lowered.
The square wave leaves the line once two of its jumps are inside the bell. Middle, what it
costs: three curves with slope limit 1. The cone lies on `√(4 × time / π)` (smallest ratio
0.99999). Right, the toasted sandwich for a zigzag with bound 1 and slope limit 3 at heat time
0.05: each dot is a data point on the curve before heat, with its vertical error to the
heated curve across and its nearest distance up. All 300 dots are between the two lines.
The lower line uses the slope after heat, `min(3, 1 / √(π × 0.05))` = 2.52. The upper side
holds for any curve, so the lower side is the evidence here.*

**A common misunderstanding.** "Smooth until slope and error balance." The two bounds are
for two different curves: the step is the worst case for the slope and the cone for the
error. Balancing them optimises a curve that does not exist. Section 5 says what one curve
can do, and Section 6 says that for the class "bounded, with a slope limit" no amount in the
middle beats the better of doing nothing and flattening.

## 5. The cost, exactly

The error bound of Theorem 1 takes the smaller of two numbers after averaging. Taking the
smaller before averaging is sharper, and it is the exact answer.

### Theorem 2 (heat moves a curve by at most the average capped distance)

> A curve bounded by `bound` with slope limit `slope_limit` is moved by heat, at every
> input, by at most the average of `min(slope_limit × |shift|, 2 × bound)` over the bell.
> The cone cut off at the bound is moved by exactly that much at its tip, so no smaller
> number holds for every such curve. The average is never above the error bound of
> Theorem 1. (**proved**)

```lean
theorem heat_moves_a_bounded_curve_with_a_slope_limit_by_at_most_the_average_capped_distance
    (curve : RealFunction)
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (input : ℝ) :
    let heated_curve := APPLY_HEAT time curve
    let movement     := |heated_curve input - curve input|
    let ceiling      :=
      ∫ shift, min ((slope_limit : ℝ) * |shift|) (2 * bound) ∂(gaussianReal 0
          (2 * time))
    movement ≤ ceiling := by
```

*Read aloud:* at every input, heat moves a curve that is bounded by `bound` and has slope
limit `slope_limit` by at most the average, over the shift, of the smaller of
`slope_limit × |shift|` and `2 × bound`.

`heat_moves_the_clipped_cone_by_exactly_that_much` is the curve that reaches it, with the
proof that it is bounded by `bound` and has the slope limit.
`average_capped_distance_is_at_most_the_old_error_bound` is the comparison with Theorem 1.
In closed form, with `σ² = 2 × time` and `c = 2 × bound / slope_limit`, the average is
`slope_limit × σ × √(2 / π) × (1 − exp(−c² / (2 × σ²))) + 2 × bound × erfc(c / (σ × √2))`
(**proved**, for a positive time and slope limit; `GET_ERF` is the error function
`2/√π × ∫ exp(−u²)` and `erfc = 1 − erf`):

```lean
theorem average_capped_distance_has_a_closed_form
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (slope_limit_pos : 0 < slope_limit) :
    let average     :=
      ∫ shift, min ((slope_limit : ℝ) * |shift|) (2 * bound)
        ∂(gaussianReal 0 (2 * time))
    let spread      := √(2 * (time : ℝ))
    let cut         := 2 * (bound : ℝ) / slope_limit
    let near_part   := slope_limit * spread * √(2 / PI)
      * (1 - Real.exp (-cut ^ 2 / (2 * spread ^ 2)))
    let far_part    := 2 * bound * (1 - GET_ERF (cut / (spread * √2)))
    average = near_part + far_part := by
```

*Read aloud:* the average of the capped distance is a part from the shifts short of the cut,
plus `2 × bound` times the weight of the bell beyond it.

The proof splits the average at the cut, where the bell times the shift has the antiderivative
`−σ²` times the bell.

**Idea of the proof.** At a shift the curve changes by at most `slope_limit × |shift|`
because of the slope limit, and by at most `2 × bound` because both values are at most
`bound` in size. So it changes by at most the smaller. Heat averages that. For the cut-off
cone at its tip the change at a shift is exactly the smaller, so the average is exact.

![Largest movement against heat time on a log axis for bound 1 and slope limit 3: the error bound of Theorem 1 in grey, which is cut off at 2, the cost of Theorem 2 in green below it, the measured movement of the cut-off cone on the green line, and a triangle wave and a zigzag below it.](heat-theorem-2-cost.png)

*Graph of Theorem 2, **measured** by the same section, for bound 1 and slope limit 3. Grey:
the error bound of Theorem 1. Green: the cost of Theorem 2. Look at the circles, the
cut-off cone: they lie on the green line at all 30 times (largest gap 6 parts in a
million), so the cost is reached. The triangle wave and the zigzag, which have the same
bound and slope limit, stay under it. The cost is 0.70 of the old bound at time 0.35, where
the old bound's cap starts to bite.*

**What it settles: no curve reaches the product ceiling.** On a zigzag and two triangle
waves the measured product of slope and movement reaches 0.61 to 0.66 of the ceiling
`2 × bound × slope_limit / π` (Section 1, and "Run it yourself"). Does any curve come
closer, and does one reach it? Three things are known.

- **No curve reaches it.** With the cost of Theorem 2 in place of the error bound of
  Theorem 1, the
  product of the two proved bounds is at most 0.9951 of the ceiling, at every time (from the
  formula: the bounds are **proved**, their product is computed).
- **The steepest heated curve is the ramp cut off at the bound** (**proved**). Its heated slope
  limit is `slope_limit × erf(bound / (slope_limit × √(4 × time)))`: the slope limit times the
  weight of the bell on the ramp. Every curve with that bound and slope limit has it after heat
  (`heated_curve_has_slope_at_most_slope_limit_times_erf`), and the ramp has no smaller one
  (`no_smaller_slope_limit_holds_for_the_heated_ramp`). A linear programme over curves on a
  grid, for three pairs of bound and slope limit and six times, had already found a largest
  heated slope between 0.999999 and 1.000005 of that number (**measured**). The prediction
  written before that run **failed** on its second clause, that the programme's best curve is
  the ramp: where the bell is too narrow to reach the bound, a constant can be added to the
  ramp without changing its slope, and the programme returned a ramp shifted by up to 0.586 of
  the bound.
- **One curve has both extremes.** Put a ramp from `−bound` to `bound` at one place and,
  far from it, a dip from `bound` down to `−bound` and back. The ramp gives the largest
  slope and the dip the largest movement. **Measured**: its largest heated slope times its largest
  movement is 0.8507 of the ceiling at its best time, against 0.8509 for the product of the
  two sharp values (from the formula). The prediction, between 0.84 and 0.86, held. The best
  time is `0.75 × (bound / slope_limit)²` on a grid of 60 times, and 0.72 from the formula. A
  triangle wave reaches 0.612 and the cut-off cone alone 0.708. The two pairs of bound and
  slope limit tried are the same curve rescaled, so this is one piece of evidence.

The two statements of the steepest curve, in Lean:

```lean
theorem heated_curve_has_slope_at_most_slope_limit_times_erf
    (curve : RealFunction)
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (slope_limit_pos : 0 < slope_limit)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve) :
    let heated_curve  := APPLY_HEAT time curve
    let reach         := (bound : ℝ) / (slope_limit * √(4 * time))
    let heated_limit  := (slope_limit : ℝ) * GET_ERF reach
    let has_that_slope : Prop :=
      LipschitzWith (Real.toNNReal heated_limit) heated_curve
    has_that_slope := by
```

```lean
theorem no_smaller_slope_limit_holds_for_the_heated_ramp
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (bound_pos : 0 < bound)
    (slope_limit_pos : 0 < slope_limit) :
    let ramp          := GET_RAMP bound slope_limit
    let heated_ramp   := APPLY_HEAT time ramp
    let reach         := (bound : ℝ) / (slope_limit * √(4 * time))
    let heated_limit  := (slope_limit : ℝ) * GET_ERF reach
    let is_bounded       : Prop := ∀ input, |ramp input| ≤ bound
    let has_the_slope    : Prop := LipschitzWith slope_limit ramp
    let nothing_smaller  : Prop :=
      ∀ other_limit : ℝ≥0, LipschitzWith other_limit heated_ramp →
        heated_limit ≤ other_limit
    is_bounded ∧ has_the_slope ∧ nothing_smaller := by
```

*Read aloud:* after heat, every curve of the class has slope at most `slope_limit × erf(reach)`,
and the ramp has no slope limit below that.

The proof writes the heated slope as an average of the slope under the bell, pairs each shift
`r` with `−r`, and integrates by parts: what is averaged is then the rise from `−r` to `r`,
against a positive weight. The rise is at most `2 × slope_limit × r` and at most `2 × bound`,
and the ramp has exactly the smaller of the two.

![The ramp-and-dip curve before heat and after heat at its best time. The steepest slope of the heated curve is in the middle of the ramp and the largest movement is at the bottom of the dip. A schematic drawn from the curve of the experiment.](heat-ramp-and-dip.png)

![Slope times movement over the ceiling against heat time, for bound 1 and slope limit 3: the product of the two bounds of Theorem 1, the product with the cost of Theorem 2, the product of the two sharp values, and measured points for the ramp-and-dip curve, a triangle wave and the cut-off cone.](heat-product-against-time.png)

*The first picture is a schematic drawn from the curve of the experiment. The second is a
graph: the points are **measured** and the lines are from the formula. In the schematic,
look at the two marks: the steepest heated slope, 1.75, is in the middle of the ramp, and
the largest movement, 0.93, is at the bottom of the dip. In the graph, look at the black
points on the purple line: one curve reaches the product of the two sharp values at every
time. The grey line is the product of the two bounds of Theorem 1, flat at the ceiling
between two times. The green line uses the cost of Theorem 2 and reaches 0.9951 at one
time. Nothing measured is above the purple line.*

**A common misunderstanding.** "The product ceiling is the exchange rate of slope for
distance." It is a ceiling of two bounds. The rate a curve actually gets is lower, and it
depends on the time: the best any curve does is 0.85 of the ceiling, at one amount of
smoothing, and far less at the others.

## 6. An input that is wrong by a tolerance

Lower slope is wanted because an input may be wrong. Let `tolerance` be how far wrong it may
be. The question is the worst vertical error over inputs within `tolerance` of the data
input, after heat. The first bound to hand adds the two parts: the movement at the data
input, plus `tolerance` times the slope. For one wave that is
`|amplitude| × (1 − fade) + tolerance × |amplitude| × |frequency| × fade`
(`GET_WAVE_ROBUST_BOUND`, `heated_wave_is_within_the_two_part_bound`). It is a bound, and
it gives the wrong advice. The true worst error has a formula.

### Theorem 3 (the worst error of one heated wave)

> For one wave and a tolerance of at most half a wavelength, the worst error after heat is
> `|amplitude| × √(1 + fade² − 2 × fade × cos(turn))`, with `turn = frequency × tolerance`.
> It is reached. It is smallest where the fade equals `cos(turn)`, at the time
> `−log(cos(turn)) / frequency²`, and there it is `|amplitude| × |sin(turn)|`. With no heat it
> is `2 × |amplitude| × |sin(turn / 2)|`. So the best heat multiplies the worst error by
> `cos(turn / 2)`, and no heat does better. (**proved**)

```lean
theorem heated_wave_is_within_its_worst_error
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (tolerance : ℝ)
    (time : ℝ≥0)
    (data_input : ℝ)
    (input : ℝ)
    (input_is_near : |input - data_input| ≤ tolerance)
    (tolerance_is_at_most_half_a_wavelength : |frequency| * tolerance ≤ PI) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    let robust_error := |heated_wave input - wave data_input|
    let worst_error  := GET_WAVE_WORST_ERROR amplitude frequency tolerance time
    robust_error ≤ worst_error := by
```

*Read aloud:* after heat for `time`, at every input within `tolerance` of the data input,
the heated wave is within `GET_WAVE_WORST_ERROR` of the label, when `|frequency| × tolerance`
is at most π.

`GET_WAVE_WORST_ERROR` is the formula of the plain statement, and
`heated_wave_reaches_its_worst_error` gives a data input and an input at which the error
equals it. The best time:

```lean
theorem wave_worst_error_is_smallest_where_the_fade_is_the_cosine_of_the_turn
    (amplitude : ℝ)
    (frequency : ℝ)
    (tolerance : ℝ)
    (frequency_ne_zero : frequency ≠ 0)
    (turn_is_under_a_quarter : 0 < Real.cos (frequency * tolerance)) :
    let best_time := -Real.log (Real.cos (frequency * tolerance)) / frequency ^
        2
    let floor     := |amplitude| * |Real.sin (frequency * tolerance)|
    let worst_at_best := GET_WAVE_WORST_ERROR amplitude frequency tolerance
        best_time
    let time_is_not_negative : Prop := 0 ≤ best_time
    let floor_is_reached     : Prop := worst_at_best = floor
    time_is_not_negative ∧ floor_is_reached := by
```

*Read aloud:* if the cosine of the turn is positive, the time
`−log(cos(turn)) / frequency²` is not negative, and at that time the worst error is exactly
`|amplitude| × |sin(turn)|`.

`wave_worst_error_is_at_least_the_amplitude_times_the_sine_of_the_turn` says no time does
better, and
`wave_worst_error_without_heat_is_twice_the_amplitude_times_the_sine_of_half_the_turn` is
the value at time 0. The rest of the picture, all **proved**:

| The tolerance, in wavelengths | The turn | Best time | Worst error, no heat to best heat | Gain |
|---|---|---|---|---|
| under a quarter | under π/2 | `−log(cos(turn)) / frequency²`, between `log(1 + turn²) / (2 × frequency²)` and `−log(1 − turn²/2) / frequency²`, about `tolerance² / 2` | `2 × sin(turn/2)` to `sin(turn)`, times the amplitude | the factor `cos(turn/2)`: 0.969 at turn 0.5, 0.878 at turn 1 |
| a quarter to a half | π/2 to π | none: no time is as good as flattening | `2 × sin(turn/2)` to 1, times the amplitude | a factor between 0.71 and 0.5 |
| a half or more | π or more | none: more heat is always better | `1 + fade`, from 2 to 1, times the amplitude | the factor 0.5 |

The bracket of the first row is `best_time_of_a_wave_is_about_half_the_tolerance_squared`,
the second row is
`wave_worst_error_is_at_least_the_amplitude_when_the_turn_is_a_quarter_or_more`, and the
third is `heated_wave_is_within_the_amplitude_times_one_plus_the_fade` with
`heated_wave_reaches_the_amplitude_times_one_plus_the_fade_when_the_tolerance_is_long`.
Heat for the time `tolerance² / 2` is input noise of spread `tolerance`.

![For one wave of frequency 0.5 and tolerance 1, against heat time on a log axis: the two-part bound, which only rises, and the true worst error, from the formula and measured, which dips to sin(0.5) at the best time 0.5223.](heat-one-wave-best-time.png)

*The graph is from the formula (the lines) and **measured** (the points, with heat done by
numerical integration and not by the fade). Look at the orange line under the green one:
the bound only rises, and the true worst error falls to 0.4794 at time 0.5223 before it
rises. The fall is small, from 0.4948: the factor 0.969.*

**Idea of the proof.** Heat keeps the wave a wave and multiplies it by the fade
(Theorem 5). Write the angle at the wrong input as the angle at the data input plus a turn.
The error is then `fade × sin(angle + turn) − sin(angle)` times the amplitude, which is a
wave in the angle: `along × sin(angle) + across × cos(angle)` with
`along = fade × cos(turn) − 1` and `across = fade × sin(turn)`. Its size is
`√(along² + across²)` = `√(1 + fade² − 2 × fade × cos(turn))`, reached at the angle that
points along it. The turn that makes this largest is the largest one allowed, because the
cosine falls up to half a turn. Under the root is `(fade − cos(turn))² + sin²(turn)`, which
is smallest where the fade is the cosine.

**A common misunderstanding.** "One wave has no best amount of smoothing." That is true of
the two-part bound, and not of the wave: the bound rises for ever if
`tolerance × |frequency|` is below 1, falls for ever if it is above 1, and is flat at 1
(`wave_bound_rises_when_the_tolerance_is_short`,
`wave_bound_falls_when_the_tolerance_is_long`, `wave_bound_has_no_best_time_after_zero`).
The true worst error of the wave with `tolerance × |frequency|` = 0.5 falls first, to its
smallest value at time 0.5223, and only then rises. A bound that adds two worst cases, at
two different inputs, cannot see that.

### Sums of waves, and curves known only by a bound and a slope limit

**A sum of waves.** The two-part bound of a sum is the sum of the bounds of its waves
(`GET_WAVE_SUM_ROBUST_BOUND`, `heated_sum_of_waves_is_within_the_sum_of_the_bounds`), and
heat kills the highest waves first. If the bound falls at time 0 and one wave has
`tolerance × |frequency|` below 1, some time after 0 gives its smallest value
(`wave_sum_has_a_best_time_in_the_middle_when_it_falls_first`). For one low wave and one
high wave the time has a formula (**proved**):

```lean
theorem two_wave_bound_is_smallest_at_a_time_with_a_formula
    (low_amplitude : ℝ)
    (high_amplitude : ℝ)
    (low_frequency : ℝ)
    (high_frequency : ℝ)
    (tolerance : ℝ)
    (low_amplitude_ne_zero : low_amplitude ≠ 0)
    (high_amplitude_ne_zero : high_amplitude ≠ 0)
    (low_frequency_ne_zero : low_frequency ≠ 0)
    (frequencies_are_ordered : |low_frequency| < |high_frequency|)
    (tolerance_is_short_for_the_low_wave : tolerance * |low_frequency| < 1)
    (tolerance_is_long_for_the_high_wave : 1 < tolerance * |high_frequency|) :
    let bound     := fun time : ℝ =>
      GET_WAVE_ROBUST_BOUND low_amplitude low_frequency tolerance time
        + GET_WAVE_ROBUST_BOUND high_amplitude high_frequency tolerance time
    let low_pull  := |low_amplitude| * (1 - tolerance * |low_frequency|)
        * low_frequency ^ 2
    let high_pull := |high_amplitude| * (tolerance * |high_frequency| - 1)
        * high_frequency ^ 2
    let best_time := Real.log (high_pull / low_pull) / (high_frequency ^ 2
        - low_frequency ^ 2)
    ∀ time, bound best_time ≤ bound time := by
```

*Read aloud:* for a low wave whose bound rises and a high wave whose bound falls, the sum of
the two bounds is smallest at the logarithm of the ratio of the two pulls, over the
difference of the squared frequencies. A pull is how fast that wave's bound moves at time 0.

For the example of the page, amplitudes 1 and 1, frequencies 0.5 and 5, tolerance 1, the
pulls are 0.125 and 100 and the time is `log(800) / 24.75` = 0.2701
(`two_waves_of_the_example_are_best_at_log_800_over_24_75`). The **measured** worst error
of the same two waves is smallest earlier, at 0.093 (5 seeded draws of the phases): 2.32
with no heat, 1.47 at 0.093, 1.99 at time 30, against the bound's 1.90 at 0.093. The bound
adds the worst cases of the two waves, which need two different wrong inputs.

**The worst error of a sum, over all phases** (**proved**). Give both waves the same shift of
the input, take each wave's worst error at that shift, and add. The largest such sum over one
shift within the tolerance is the worst error over all phases and all data inputs.

```lean
theorem the_worst_error_of_a_sum_of_waves_over_all_phases_is_the_largest_worst_sum
    {wave_count : ℕ}
    (amplitudes frequencies : Fin wave_count → ℝ)
    (time : ℝ≥0)
    {tolerance : ℝ}
    (tolerance_is_not_negative : 0 ≤ tolerance) :
    ∃ worst_shift : ℝ, |worst_shift| ≤ tolerance
      ∧ (∀ phases : Fin wave_count → ℝ, ∀ data_input input : ℝ,
          |input - data_input| ≤ tolerance →
          |APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases) input
              - GET_SUM_OF_WAVES amplitudes frequencies phases data_input|
            ≤ GET_WORST_SUM amplitudes frequencies time worst_shift)
      ∧ ∀ data_input : ℝ, ∃ phases : Fin wave_count → ℝ,
          |APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases)
                (data_input + worst_shift)
              - GET_SUM_OF_WAVES amplitudes frequencies phases data_input|
            = GET_WORST_SUM amplitudes frequencies time worst_shift := by
```

*Read aloud:* one shift within the tolerance has a worst sum that no phases exceed, and at
every data input some phases reach it.

`GET_WORST_SUM` adds `GET_WAVE_WORST_ERROR` of each wave with the shift in the place of the
tolerance. The upper side is the triangle inequality at one shift, and it is reached because
each phase can be chosen on its own. So a sum of waves has a formula with one maximum over one
number. For the two waves of the page it is smallest at time 0.0937, where it is 1.4667
(from the formula, `heat_wave_sum.ipynb`; the prediction of a time in `[0.085, 0.105]` **held**,
and one value of the formula had been worked out by hand before the run). That is the measured
0.093 and 1.466. No random draw of phases, data input and shift came above the formula
(200,000 at each of 5 times). For one FIXED choice of phases the worst error can be smaller,
because not every pair of angles then occurs; no formula is given for that.

![Worst vertical error within the tolerance against heat time on a log axis for the two waves: the two-part bound above, falling to 1.54 at time 0.27, and the worst error over all phases below it, smallest at time 0.094.](heat-worst-sum.png)

![Worst vertical error within the tolerance against heat time on a log axis, for two waves of frequencies 0.5 and 5 and tolerance 1: the two-part bound falls from 5 to 1.54 at time 0.27 and rises to 2; the measured error falls from 2.2 to 1.47 at time 0.095, is nearly level up to time 1 and rises to 2.](heat-two-waves-best-time.png)

*Graph of the two waves of the example, drawn by the same section; the bound is from its
formula and the points are **measured** (one seeded draw of the phases, 60 times). The
dashed line is the best time of the bound, 0.270, where the bound is 1.537. The dotted line
is the smallest measured error, 1.467 at time 0.095. Look at the level stretch of the points
between 0.1 and 1: the measured error at the bound's best time is 1.482, only 0.015 above
its smallest. The theorem is about the bound, and the bound's best time is a good choice
for the error here without being its best.*

When every wave is long compared with the tolerance, the sum gains as little as one wave
does. **Measured**, for six waves with frequencies 0.3 to 1.2 and tolerance 0.4 (largest
turn 0.48, one seed): the worst error is 1.5661 with no heat and 1.5352 at its best time
0.080, the factor 0.980. The prediction, between 0.96 and 1.00, held. The time 0.080 is
`tolerance² / 2`.

**A bound and a slope limit only.** If all that is known of the curve is `bound` and
`slope_limit`, the worst error within the tolerance is at most the error bound plus
`tolerance` times the slope bound (`GET_CLASS_ROBUST_BOUND`). Without the two caps that has
a floor, `√(8 × tolerance × bound × slope_limit / π)`, at the time
`tolerance × bound / (2 × slope_limit)` (`uncapped_class_bound_is_at_least_its_floor`,
`uncapped_class_bound_reaches_its_floor_at_the_balance_time`). With the caps, the bound that
actually holds, `class_bound_is_never_below_the_better_end` says it is at least
`min(tolerance × slope_limit, 2 × bound)`: the first is the limit at time 0 (do nothing),
the second at infinite time (flatten)
(`class_bound_tends_to_do_nothing_as_time_goes_to_zero`,
`class_bound_tends_to_flatten_as_time_goes_to_infinity`). So from those two numbers alone,
no amount of smoothing in the middle is known to beat the better end (**proved**). A gain
comes from knowing the waves of the curve.

![Two panels, worst vertical error within the tolerance against heat time on a log axis, for bound 1 and slope limit 3. Left, tolerance 0.2: the capped bound rises from 0.71 past 2 and comes back to 2; the uncapped bound is a bowl with its floor 1.24 at time 0.033; the measured errors of a cut-off cone, a triangle wave and a zigzag start at 0.6 and rise. Right, tolerance 1.5: the capped bound starts at 4.6, rises to 5.1, and falls to 2.15; the measured errors start near 2 and stay at or below it.](heat-class-bound-ends.png)

*Graph of the class bound, drawn by the section "Graphs for the theorems" of
`heat_exact.ipynb` for bound 1 and slope limit 3; the bounds are from their formulas and
the markers are **measured** on three curves of the class. Left, tolerance 0.2: "do
nothing" is 0.6 and "flatten" is 2. Right, tolerance 1.5: 4.5 and 2. Look at the green
line, the bound that holds: it is never below the better end (the dashed line on the left,
the dotted one on the right), and in between it goes above both. The grey bowl is the bound
without its caps, and its floor (the diamond) is above the better end in both panels: 1.24
against 0.6, and 3.39 against 2. So the balance time is not a recommendation. Every
measured error is under the green line (at most 0.96 of it). On the right the cut-off cone
has its smallest error, 1.79, at time 0.97, a little under its two ends, 2.00 and 1.93: one
curve can gain in the middle, although the bound of its class cannot say so.*

## 7. Noise on the input is heat, plus a charge

### Theorem 4 (the noisy loss is the heated loss plus the variance)

> Shake the input with a bell curve of spread `noise_spread`. The average squared error is
> the squared error of the curve heated for `noise_spread² / 2`, plus the variance of the
> noisy output. For a curve with slope limit `slope_limit` that variance is at most
> `slope_limit² × noise_spread²`. A line reaches that, and at the tip of a cone it is
> `1 − 2/π` = 0.3634 of it. (**proved**)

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

*Read aloud:* if the input is shaken by a bell of spread `noise_spread`, the average squared
error is the squared error of the curve heated for `noise_spread² / 2`, plus the variance of
the noisy output.

`MemLp ... 2` says the noisy output has a finite second moment, and `variance` is its
variance over the noise. The ceiling of the charge is
`noise_charge_is_at_most_slope_limit_squared_times_spread_squared`, joined to the identity
in `input_noise_is_heat_plus_a_charge_for_a_curve_with_a_slope_limit`. Heat leaves a line
unchanged (`heat_leaves_a_line_unchanged`) and its charge is exactly
`slope² × noise_spread²`
(`input_noise_on_a_line_costs_slope_squared_times_spread_squared`): the statement
`input_noise_is_a_charge_on_slope` of the chapter
[Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md). At a kink the charge is
smaller: `noise_charge_at_the_tip_of_a_cone_is_one_minus_two_over_pi_of_the_ceiling`. For
any loss convex in the prediction the noisy loss is at least the loss of the heated curve
(`noisy_loss_is_at_least_the_loss_of_the_heated_curve`).

**Idea of the proof.** Expand the squared error around the mean of the noisy output:
`(mean − label)²` plus the variance. The mean is the heated curve, since
`2 × time = noise_spread²`. The variance is at most the average squared distance from
`curve(input)`, which is at most `slope_limit² × noise_spread²`. At the tip of the cone the
noisy output is `slope_limit × |shift|`: its average square is
`slope_limit² × noise_spread²` and its average is `slope_limit × noise_spread × √(2/π)`,
so the variance is `1 − 2/π` of the ceiling. The convex case is Jensen's inequality.

![Left: the curve sin(input), eight copies of it seen through noisy inputs, their average over 4000 draws and the heated curve 0.6065 times sin(input) lying on top of it. Right: a histogram of the noisy outputs at input π/2, with the label 1, their average 0.6065 and the spread of the charge 0.1998. A schematic of an example, with a seeded sample.](heat-noise-is-heat.png)

*Diagram of the theorem, drawn by the `## Diagrams` section of `heat_equation.ipynb` for
`sin(input)` with `noise_spread` 1, so `time` is 0.5. It is a schematic: the closed forms
are asserted in the notebook, and the sample is seeded. On the left, look at the purple
average lying on the green heated curve: the average over noise is heat. On the right (bars
cut off at the top), look at the gap between the label 1 and the average 0.6065, and at the
spread around the average. The noisy loss for the label 1 is `(0.6065 − 1)² + 0.1998` =
0.1548 + 0.1998 = 0.3546. The charge is below the ceiling `slope_limit² × noise_spread²` = 1.*

![Left: for sin(2x) with its own values as labels, against the input: the loss of the heated curve, the charge, their sum, and Monte Carlo dots of the noisy loss lying on the sum. Right: the charge over its ceiling against the input for a line, which is at 1, a cone, which dips to 0.36 at its tip, and sin(2x), which stays between 0.18 and 0.56.](heat-theorem-4-noise-charge.png)

*Graph of Theorem 4, **measured** by the section "Graphs for the theorems" of
`heat_exact.ipynb`, with noise spread 0.4 (heat time 0.08) and slope limit 2. Left: the
curve `sin(2x)`, and at each of 41 inputs the label is the curve's own value. The lines are
by quadrature: the loss of the heated curve, the charge, and their sum. Each dot is the
average squared error over 200,000 noisy inputs. Look at the dots on the purple line: the
largest gap is 3.0 standard errors. The loss is not zero although every label is on the
curve: that is the heated loss plus the charge. Right: the charge over its ceiling
`slope_limit² × noise_spread²` = 0.64. The line `2x` is at the ceiling everywhere. The cone
`2|x|` is at `1 − 2/π` = 0.3634 at its tip and back at the ceiling a few noise spreads
away. `sin(2x)` is at 0.5640 at input 0.*

**A common misunderstanding.** "Training with noise on the input trains the smoothed
model." The loss it minimises is the loss of the heated curve plus the charge, and the
charge is not zero, so the minimiser is not the heat of the plain fit. How far apart the two are depends on the fit
(**measured**, one seed each: a model linear in the weights of the waves of frequencies 1 to
15, 30 training points, noise spread 0.2).

| The 30 training inputs | Plain fit | Plain fit, then heat | Fit to noisy copies of the inputs |
|---|---|---|---|
| evenly spaced: average squared error on noisy test inputs | 0.1802 | 0.1540 | 0.1560 |
| drawn at random: the same | 6.8 × 10⁸ | 3.1 × 10⁸ | 0.2050 |

With evenly spaced inputs the plain fit is sound, and the last two are nearly the same
model: their weights differ by 3.2%. With inputs drawn at random, 31 features for 30 points
put the plain fit on the peak of [double descent](../../connection-to-double-descent/double-descent/README.md), and it is wild.
Heat of a wild fit is still wild. The fit to noisy copies is not: the charge holds its
weights down (their length is 1.05, against 36 897 for the plain fit), and heat after the
fact cannot do that. The prediction written before the run, that the noisy fit is the best
of the three and differs from the heated plain fit by more than 10%, held on the random
inputs. It would have **failed** on the evenly spaced ones, which were added after the first
run, so it is not a general rule.

**More seeds, and a trained network** (**measured**, `heat_noise_seeds.ipynb`, the same target
and noise; CPU). Twenty seeds for the least-squares fit of waves, and ten for a network of two tanh layers
of 64 units, the case the first run did not have. Median error on the noisy test inputs, with
the median vertical residual on the 30 training points in brackets:

| Model and training inputs | Plain | Plain, then heat | Noisy inputs |
|---|---|---|---|
| waves, evenly spaced | 0.1879 (0.000) | 0.1579 (0.163) | 0.1586 (0.166) |
| waves, at random | 1.9 × 10⁷ (0.000) | 7.8 × 10⁶ (1241) | 0.2095 (0.173) |
| network, evenly spaced | 0.1905 (0.007) | 0.1609 (0.164) | 0.1578 (0.171) |
| network, at random | 0.2254 (0.036) | 0.1750 (0.155) | 0.2086 (0.167) |

For the waves the earlier picture repeats: at random inputs, training with noise wins in all
20 seeds, and evenly spaced the last two are within 0.3 per cent in the median. Both
predictions **held**. The network is different at random inputs: smoothing after training
beat training with noise in 9 of 10 seeds. The prediction, that noise would win in at least 8,
**failed**, 1 of 10. Evenly spaced, noise won in 9 of 10, as predicted. Smoothing after training
beat the plain network in all 20 runs (**held**). So the rule that only training with noise helps
belongs to the fit that is wild, and a network trained by Adam here was not wild.

![Four panels of noisy test error for the plain fit, the plain fit after heat and the fit to noisy inputs, one dot per seed: for waves at random inputs only the noisy fit stays small; for the network at random inputs smoothing after training is lowest.](heat-noise-seeds.png)

![For the 30 inputs drawn at random: the plain fit, the plain fit after heat and the fit to noisy copies of the inputs. Left, their average squared error on clean and on noisy test inputs, on a log axis. Right, the three fitted curves over the training points: the first two leave the picture, the third stays near the points. One seed.](heat-noise-training.png)

*The graph is **measured**, for the inputs drawn at random only. Look at the left panel: the
first two models are nine powers of ten above the third.*

## 8. What heat does to one wave, and to a series of waves

### Theorem 5 (heat keeps a wave a wave)

> Heat for `time` turns a wave into the same wave, with the same frequency and phase, times
> the fade `exp(-frequency² × time)`. A series of waves whose amplitudes have a finite sum
> of sizes is heated wave by wave, and after any positive time it has a slope limit, even
> if it had none before. (**proved**)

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

*Read aloud:* heat for `time` turns a wave into the same wave, with the same frequency and
phase, times `exp(-frequency² × time)`.

By `heated_wave_has_slope_fading_with_frequency` the slope limit of the heated wave is
`|amplitude| × |frequency| × fade`. `heated_wave_has_slope_at_most_one_over_root_two_e_time`
says it is at most `|amplitude| / √(2 × e × time)` whatever the frequency, with e = 2.718...,
and `fading_slope_reaches_one_over_root_two_e_time` says the frequency `1 / √(2 × time)`
reaches it. A high wave dies faster than a low one, because the fade has the frequency
squared in it: a wave of frequency 2 has fade `exp(-4 × time)` against `exp(-time)` for
frequency 1. Squeezing a wave by 2 (the chapter
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)) gives the same fade as waiting four times
as long, so a squeezed sine is among the first things heat removes.

![Left: size after heat over size before against frequency for heat times 0.1, 0.5 and 2: measured dots on the curves exp of minus frequency squared times time. Right: largest slope after heat against frequency for the same times: each curve rises, touches its dashed ceiling at a starred frequency and falls to zero.](heat-theorem-5-fade.png)

*Graph of Theorem 5, **measured** by the same section (heat by quadrature, amplitude 1).
Left: the dots are the measured size of the heated wave and the lines are the fade
`exp(-frequency² × time)`; the worst gap is 2.4e-10. Right: the largest slope after heat.
The dashed lines are the ceilings `1 / √(2 × e × time)` and the stars are at the frequency
`1 / √(2 × time)`. Look to the right of a star: there a squigglier wave is less steep after
heat than a calmer one.*

**A series without end.** The same holds for a series of waves, not only for a finite sum.
`heat_keeps_a_summable_series_of_waves_a_series_of_faded_waves` says heat of the series is
the series of the faded waves, when the sizes of the amplitudes have a finite sum.
`heated_series_of_waves_has_a_slope_limit` says the heated series has slope at most that
sum over `√(π × time)`. The fractal curves of the chapter
[Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) are such series: amplitudes `2^-k` and
frequencies `3^k` have a finite sum of sizes, 1, and slopes `1.5^k` that grow without limit.
**Measured** on the partial sums: without heat the largest slope is 1.5 with one term and 386
with twelve. After heat for time 0.001 it levels off at 5.1967 from the fourth term on, and
for time 0.01 at 2.3741 from the third, under the bounds 17.84 and 5.64.

![Largest slope of the partial sums of the series with amplitudes 2^-k and frequencies 3^k against the number of terms, on a log axis: without heat it grows by 1.5 a term, and after heat for two times it levels off under the bound 1 over the root of pi times the time.](heat-series-slope.png)

**Idea of the proof.** Split `sin(frequency × (input + shift) + phase)` into the sine at the
input times `cos(frequency × shift)`, plus the cosine at the input times
`sin(frequency × shift)`. The bell is even and that sine is odd, so the second part
averages to 0. The first is the average cosine under a bell of variance `2 × time`,
`exp(-frequency² × time)` (`average_cosine_under_a_bell_curve_is_a_bump`, from
`RandomFourier.lean`, met in the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)). For the series, the
average and the sum may be swapped because the sizes of the terms have a finite sum, and the
series is bounded by that sum, so the bounded-curve statement of Section 4 applies.

**A common misunderstanding.** "A fractal curve cannot be smoothed, it is rough at every
scale." It has no slope limit, and any positive amount of heat gives it one. Each scale is a
wave, and heat fades the waves one by one, the finest first.

## 9. The squiggly line theorem after smoothing

The theorem for sines makes four claims about a sine with a random phase as its frequency
grows: its distance to a data point is squeezed between two bounds, the distance vanishes,
the average loss is flat, and a small warp of the input fits any target in the band. What
is left of the four after smoothing? One fact answers all of them.

### Theorem 6 (a smoothed sine is a sine of a faded amplitude)

> Heat a sine with a random phase. Every draw is again a sine, with the same frequency and
> the same phase, and with its amplitude multiplied by the fade `exp(-frequency² × time)`.
> So every theorem about sines holds for the heated sine, with the smaller amplitude
> (**proved**).

```lean
theorem heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude
    (amplitude frequency : ℝ)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI)) :
    let fade        := GET_FADE frequency time
    let sine        := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let faded_sine  := (MAKE_RANDOM_PHASE_SINE (amplitude * fade)
        frequency).eval phase
    let heated_sine := APPLY_HEAT time sine
    heated_sine = faded_sine := by
```

*Read aloud:* heat for `time` turns each sine of the family into the sine of amplitude
`amplitude × fade`, at the same frequency and the same phase.

`MAKE_RANDOM_PHASE_SINE amplitude frequency` is the family of the theorem for sines:
`amplitude × sin(frequency × input + phase)` with the phase drawn uniformly round the
circle. `.eval phase` is the curve of one phase. `GET_FADE frequency time` is
`exp(-frequency² × time)`. The theorem is Theorem 5 written for that family.

The fade depends on the frequency, and that decides what happens to the claims. The theorem
for sines compares frequencies at one amplitude. After heat for a fixed time a higher
frequency has a smaller amplitude too, so the band that the sine sweeps closes as the
frequency grows. If the heat time is `exponent / frequency²` instead, which is smoothing
over a fixed share of the wavelength, the fade is the same at every frequency.

| Claim | Heat for a fixed time | Heat in proportion: `frequency² × time` fixed |
|---|---|---|
| Squeezed | ✅ **holds** for labels in the faded band | ✅ **holds**, with the smaller amplitude |
| Vanishes | ❌ **fails**: the distance goes to the size of the label | ✅ **holds** for labels in the smaller band |
| Flat | ❌ **fails**: the loss falls with the fade, and is flat only along a fixed fade | ✅ **holds** |
| Warp | ✅ **holds** for targets in the faded band; ❌ no warp fits a target outside it | ✅ **holds**, for the smaller band |

All eight cells are **proved**. The rest of the section goes through them.

![Left: a sine of frequency 3 before heat and after heat for times 0.02, 0.1 and 0.3: the same wave at heights 1, 0.84, 0.41 and 0.07, with the band of the last one shaded. Right: amplitude after heat over amplitude before against frequency for the three times, measured dots on the curves exp of minus frequency squared times time.](heat-claims-faded-sine.png)

*Diagram of Theorem 6, drawn by `heat_four_claims.ipynb` with the heat done as an average
over the bell, not by the formula. Left: one sine of frequency 3 before heat and after heat
for three times. Look at the zero crossings: they do not move, so the frequency and the
phase are kept, and only the height changes, to 0.835, 0.407 and 0.067 of what it was. The
shaded strip is the faded band of the last one. Right: the fade against the frequency. The
dots are **measured** and the lines are `exp(-frequency² × time)`; the worst gap between a
heated sine and the faded sine is 2.2e-15 over 5 frequencies, 4 times and 8 phases.*

**Vanishes: only inside the faded band.** A heated sine is still within half a wave,
`π / frequency`, of every label in its faded band
(`heated_sine_is_within_half_a_wave_of_a_label_in_its_faded_band`, **proved**). It cannot
come near a label outside the band:

```lean
theorem nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size
    (amplitude frequency : ℝ)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI))
    (data_point : DataPoint ℝ) :
    let fade             := GET_FADE frequency time
    let sine             := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval
        phase
    let heated_sine      := APPLY_HEAT time sine
    let nearest_distance := GET_NEAREST_DISTANCE heated_sine data_point
    let label_size       := |GET_LABEL data_point|
    |nearest_distance - label_size| ≤ |amplitude| * fade := by
```

*Read aloud:* the nearest distance from a data point to a heated sine is the size of its
label, give or take the faded amplitude.

So at a fixed heat time the distance does not vanish. As the frequency grows the fade goes
to zero, the curve goes to the flat line at zero, and the distance goes to the size of the
label
(`at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sine_goes_to_the_label_size`,
**proved** at every data point and whatever the phases). The average over the data and the
phase goes to the average size of the labels, when that size is finite (**proved**):

```lean
theorem at_a_fixed_heat_time_the_average_nearest_distance_to_a_heated_sine_goes_to_the_average_label_size
    (amplitude : ℝ)
    {time : ℝ≥0}
    (time_pos : 0 < time)
    (data_distribution : DataDistribution)
    [IsProbabilityMeasure data_distribution]
    (labels_have_a_finite_average :
      Integrable (fun data_point => GET_LABEL data_point) data_distribution) :
    let average_distance := fun frequency : ℝ =>
      ∫ phase, ∫ data_point,
        GET_NEAREST_DISTANCE
          (APPLY_HEAT time
            ((MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase))
          data_point
        ∂data_distribution ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
    let average_label_size :=
      ∫ data_point, abs (GET_LABEL data_point) ∂data_distribution
    Tendsto average_distance atTop (𝓝 average_label_size) := by
```

*Read aloud:* at a fixed heat time, the average nearest distance goes to the average size of the
labels as the frequency grows. It is true because at every point the two differ by at most the
faded amplitude, and so do their averages.

The lower half holds for any bounded curve: it is at least
`|label| − bound` away
(`nearest_distance_to_a_bounded_curve_is_at_least_the_label_size_minus_the_bound`).

Between a frequency too low to be near and one so high that heat has flattened it, some
frequency is nearest. **Measured** (one seed, labels uniform on `[-1, 1]`, 2,000 data points, 16 phases; the
prediction was written first and **held**): without heat the average nearest distance falls
at every step of the frequency and is 0.029 at frequency 32. With heat for time 0.05 it is
lowest at frequency 3.3, where it is 0.328 (vertical error 0.582), and at frequency 32 it is
0.4976, the average label size of the sample, with the vertical error equal to it. A second prediction also **held**: the nearest frequency moves up as the heat time shrinks.
For heat times 0.2, 0.05 and 0.0125 it is 2.12, 3.47 and 5.69, a factor of 1.64 for each
quartering of the time, where the prediction allowed 1.5 to 2.2 and a rough count gave 1.74.
The grid of 60 frequencies has steps of a factor 1.086, so the measured factor is 1.64 to
within one step either way, 1.51 to 1.78.

![Left: average nearest distance against frequency on a log axis. Without heat it falls to 0.03 at frequency 32. With heat for times 0.2, 0.05 and 0.0125 it follows that curve down, turns at a lowest point marked by a triangle at frequencies 2.1, 3.5 and 5.7, and comes back up to the dashed line at the average label size, 0.5. Right: with heat time 0.3 over frequency squared, the average nearest distance falls with the frequency under the line pi over frequency, for labels in the smaller band and for labels on minus one to one.](heat-claims-vanishes.png)

*Graph of "vanishes", **measured** by `heat_four_claims.ipynb` (one seed). Left: heat for
a fixed time. Look at each blue curve: it follows the grey curve of the sine without heat
down, turns at its lowest point (triangle) and returns to the dashed line, the average
label size. The green line is the bound `π / frequency`, which a heated sine obeys only for
labels in its faded band. Right: heat in proportion, `time = 0.3 / frequency²`. The
distance falls with the frequency again and stays under `π / frequency`. For labels in the
smaller band `[-0.7408, 0.7408]` it is 0.029 at frequency 32. For labels on `[-1, 1]` it is
0.059 there, heading for the dashed line at 0.0335, the average distance from a label to
the smaller band, which it cannot go below.*

**Flat: only along a fixed fade.** The average loss of a heated sine depends on the fade
alone:

```lean
theorem average_loss_of_a_heated_sine_is_the_same_wherever_the_fade_is_the_same
    (amplitude : ℝ)
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)
    (data_distribution : DataDistribution)
    (frequency other_frequency : ℝ)
    (time other_time : ℝ≥0)
    (same_fade : frequency ^ 2 * time = other_frequency ^ 2 * other_time) :
    let loss_here :=
      (MAKE_HEATED_RANDOM_PHASE_SINE amplitude frequency time).expected
        (GET_RESIDUAL_LOSS loss_fn) data_distribution
    let loss_there :=
      (MAKE_HEATED_RANDOM_PHASE_SINE amplitude other_frequency
          other_time).expected
        (GET_RESIDUAL_LOSS loss_fn) data_distribution
    loss_here = loss_there := by
```

*Read aloud:* two frequencies and two heat times with the same `frequency² × time` have the
same average loss, for every loss that reads the residual.

`MAKE_HEATED_RANDOM_PHASE_SINE` is the family after heat, and
`draws_of_the_heated_random_phase_sine_are_the_heated_draws` says each of its draws is a
draw of the sine, heated. Across fades the loss is not flat. For the squared loss the
average over the phase is, at every data point, `label² + (amplitude × fade)² / 2`
(`average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared`,
**proved**). So more heat means a lower loss
(`more_heat_lowers_the_average_squared_miss_of_a_random_phase_sine`, **proved**), and so
does a higher frequency at a fixed time.

`label²` is the loss of the flat line at zero. A sine with a random phase knows nothing
about the labels, so it adds half its squared amplitude to that loss, and heat takes away
what it adds. That is not learning: the best a random-phase sine can become by fading is the
line at zero. Compare the theorem for sines, where a squigglier line was closer and no
better. After heat for a fixed time a squigglier line ends up farther from a label and
better in average squared loss. **Measured**: at
three pairs of frequency and time with `frequency² × time` = 0.5 the average squared and
absolute losses agree within 0.24 standard errors (20,000 data points each), and at a
different fade they differ by 38 and 26 standard errors. The average squared miss matches
the formula to 3e-16 at 6 data points and 10 heat times.

![Left: average squared loss against heat time for frequencies 1, 2 and 5: all start at 0.834 and fall to the dashed line at 0.334, the loss of the flat line at zero, the higher the frequency the faster. Right: the same points against frequency squared times heat time lie on one curve.](heat-claims-loss.png)

*Graph of "flat", **measured** by `heat_four_claims.ipynb` (labels uniform on `[-1, 1]`,
average over the phases; the lines are the formula). Left: the loss against the heat time
is not flat. It starts at 0.834, which is the average squared label 0.334 plus one half, and
falls to the dashed line at 0.334, the loss of the flat line at zero. Look at the three
speeds: at heat time 0.05 the sine of frequency 5 is already at 0.375 and the sine of
frequency 1 is still at 0.787. Right: the same points against `frequency² × time`. They
fall on one curve: the loss reads the fade and nothing else.*

**Warp: only inside the faded band.** A warp that moves each input by at most half a wave
makes the heated sine equal to any target that stays in its faded band
(`a_small_warp_fits_a_heated_sine_to_any_target_in_its_faded_band`, **proved**). No warp
fits it to a target that leaves that band at even one input, because a warp only chooses
where to read the curve, and the curve is nowhere that high
(`no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band`, **proved**).
**Measured**: for the target `0.9 × sin(0.7 × input + 0.4)` and a sine of frequency 6, at
each of 21 heat times every one of the 200 inputs where the target is inside the faded band
is fitted by a shift of at most 0.438 (half a wave is 0.524), and at no input where it is
outside does the heated sine reach the target's height anywhere.

![Left: a heated sine of frequency 6 inside its shaded faded band of half-height 0.49, a dashed target that swings from minus 0.9 to 0.9, three data points inside the band each with a short arrow to a nearby input where the sine has the target's height, and nine crosses on data points outside the band. Right: the share of 200 inputs that can be fitted against heat time, falling from 1 at time 0 to 0.24 at time 0.02 and to 0 by time 0.12, on the line for the share of inputs with the target inside the faded band.](heat-claims-warp.png)

*Graph of "warp", **measured** by `heat_four_claims.ipynb`. Left: heat time 0.02 at
frequency 6, so the fade is 0.487. The three data points inside the shaded band are each
moved to a nearby input (the circle) where the heated sine has the target's height. The
nine crosses are data points where the target is outside the band: no input has the sine
that high. Right: the share of the 200 inputs that a warp can fit, against the heat time.
Look at the dots on the green line, the share of inputs where the target is inside the
faded band: the two are equal at all 21 times, and the share is zero once the band has
closed below the target.*

**All four, with heat in proportion.**

```lean
theorem heat_in_proportion_to_the_wavelength_squared_turns_every_sine_into_the_sine_of_one_smaller_amplitude
    (amplitude exponent frequency : ℝ)
    (time : ℝ≥0)
    (time_is_in_proportion : frequency ^ 2 * time = exponent)
    (phase : AddCircle (2 * PI)) :
    let smaller_amplitude := amplitude * Real.exp (-exponent)
    let sine              := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval
        phase
    let smaller_sine      := (MAKE_RANDOM_PHASE_SINE smaller_amplitude
        frequency).eval phase
    let heated_sine       := APPLY_HEAT time sine
    heated_sine = smaller_sine := by
```

*Read aloud:* give each frequency the heat time `exponent / frequency²`, and the heated
sines are the sines of the one amplitude `amplitude × exp(-exponent)`.

In plain numbers, `frequency² × time = exponent` is a noise spread of
`√(2 × exponent) / frequency`, which is `√(2 × exponent) / (2 × π)` wavelengths. For
`exponent` 0.3 that is 0.123 of a wavelength and the fade is 0.7408. Then the theorem for
sines holds as it stands for the smaller amplitude
(`squiggly_line_theorem_after_heat_in_proportion_to_the_wavelength_squared`, **proved**):
squeezed, vanishing, flat and warped, for labels and targets in the smaller band. **Measured**, with the prediction written first and **held**: with `time = 0.3 / frequency²`
and labels in the smaller band the average nearest distance stays under `π / frequency` and
is 0.029 at frequency 32. With labels on `[-1, 1]` it is 0.059 there, 0.025 above the average
distance from a label to the smaller band, 0.0335. The prediction allowed 0.03. A note at
the end of the predictions file still says 0.02, from before the prediction was loosened
ahead of the run; against 0.02 it would have failed.

**Sums of waves** (**proved**, `HeatWaveSum.lean`, for any finite sum and any frequencies).
Heat fades each wave by its own fade (`heat_fades_a_sum_of_waves_wave_by_wave`), so the band is
not one number.

- **At a fixed heat time** the heated sum is within the sum of the faded sizes of zero, so as
  every frequency grows the distance goes to the size of the label
  (`at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sum_of_waves_goes_to_the_label_size`)
  and no warp fits a target outside that sum
  (`no_warp_fits_a_heated_sum_of_waves_to_a_target_outside_the_sum_of_the_faded_sizes`).
- **With heat in proportion** (`count² × time` fixed, frequencies `count` times the base ones)
  the heated sum is one faded curve squeezed by `count`
  (`heat_in_proportion_turns_a_sum_of_waves_into_one_faded_curve_squeezed`). The band is the
  range of that curve. It vanishes and it warps there, even when the frequencies are not
  multiples of one frequency:

```lean
theorem the_squeezed_sum_of_waves_comes_near_every_label_in_the_closure_of_its_range
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (data_point : DataPoint ℝ)
    (label_is_in_the_range :
      GET_LABEL data_point
        ∈ closure (Set.range (GET_SUM_OF_WAVES amplitudes frequencies phases))) :
    let squeezed := fun count : ℝ => fun input : ℝ =>
      GET_SUM_OF_WAVES amplitudes frequencies phases (count * input)
    let nearest_distance := fun count : ℝ =>
      GET_NEAREST_DISTANCE (squeezed count) data_point
    Tendsto nearest_distance atTop (𝓝 0) := by
```

```lean
theorem a_small_warp_fits_the_squeezed_sum_of_waves_to_any_target_inside_its_range
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (low_input high_input : ℝ)
    {margin : ℝ}
    (margin_pos : 0 < margin) :
    let curve := GET_SUM_OF_WAVES amplitudes frequencies phases
    ∃ window : ℝ, ∀ count : ℝ, 0 < count → ∀ target : RealFunction,
      (∀ input, curve low_input + margin ≤ target input
        ∧ target input ≤ curve high_input - margin) →
      ∃ warp : RealFunction,
        (∀ input, |warp input - input| ≤ window / count)
          ∧ ∀ input, curve (count * warp input) = target input := by
```

*Read aloud:* the squeezed curve comes near every label that its range comes near, and a shift
of at most `window / count` fits it exactly to every target that stays a margin inside two of
its values.

  The reason is that a sum of waves almost repeats itself
  (`a_sum_of_waves_comes_back_near_any_of_its_values_within_every_window`): the angles of the
  waves are a point on a product of circles, which is compact, so finitely many inputs cover all
  the positions the angles take, and every value comes back within a fixed window. Squeezing by
  `count` shrinks the window to `window / count`. The window is not given by a formula.
- **Flat.** With a uniform phase for each wave, the average loss at a data point does not
  depend on the frequencies, only on the faded amplitudes
  (`average_loss_of_a_sum_of_waves_with_uniform_phases_ignores_the_frequencies`). At a fixed
  heat time it is not flat, as the single sine above shows.

**Measured** (one seed, frequencies `count` and `count × √2`): with heat in proportion the
average nearest distance falls from 0.618 to 0.036 at `count` 64 (the average vertical error goes
only from 0.93 to 0.83), and at the fixed time 0.05 it is 0.6530 at `count` 64, the average size of
the labels (nearest and vertical alike; the heated curve is zero in floating point there). The prediction for the fixed time
**held**; the prediction that the first would be under 0.03 at 64 **failed**, at 0.0357.

![Average nearest distance against count on a log axis for two waves of frequencies count and count times root two: with heat time 0.3 over count squared it falls towards zero, with heat time 0.05 it rises to the average label size.](heat-wave-sum-distance.png)

**Idea of the proof.** A phase on the circle is a real angle wrapped round, and for a real
phase the statement is Theorem 5. For the distance from below: every point of a curve that
stays within `bound` is at a height of at most `bound`, so it is at least `|label| − bound`
from a point at the height `label`, in height alone. From above: straight up or down is one
way to reach the curve. For the squared loss, multiply out `(label − a × sin(angle))²`. Over
a uniform angle the sine averages to zero, because half a turn on it is its own negative.
The squared sine averages to a half, because a quarter turn on it is the squared cosine and
the two add up to one. The rest is the theorem for sines with the smaller amplitude.

**A common misunderstanding.** "Smoothing keeps a squiggly model near the data and only
takes away its slope." That is true while the smoothing is short against the wavelength. A
noise spread of half a wavelength leaves a fade of `exp(-π² / 2)` = 0.0072: the wave is
gone, and with it everything the wave was near.

### Inputs of more than one dimension

Now the input is a point of a space of `d` dimensions, and heat averages over a ball of noise,
`√(2 × time)` times a standard normal vector (`APPLY_HEAT_IN`, all **proved** in
`HeatSeveralInputs.lean`). One fact carries most of it: a standard normal vector is a normal
number along any one direction plus, independently, the part across of another normal vector
(`a_standard_normal_vector_is_a_number_along_a_direction_plus_the_rest_across`). So heat in
`d` dimensions is heat along a line, averaged over the rest.

| On one input | On `d` inputs |
|---|---|
| slope after heat at most `bound / √(π × time)` | the same, with no `d`, in every direction |
| moved by at most `slope_limit × √(4 × time / π)` | at most `slope_limit × √(2 × time × d)` (the exact cost is the average capped length of the noise) |
| product of the two at most `2 × bound × slope_limit / π` | at most `bound × slope_limit × √(2 × d / π)` |
| a wave is faded by `exp(−frequency² × time)` | by `exp(−‖waves‖² × time)` |
| worst error of a wave within a tolerance | the same formula with `‖waves‖` as the frequency, reached |
| charge of noise at most `slope_limit² × spread²` | at most `slope_limit² × spread² × d` |

```lean
theorem heated_bounded_curve_of_many_inputs_has_slope_at_most_bound_over_root_pi_time
    (curve : Space → ℝ)
    (bound : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (curve_is_measurable : Measurable curve)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound) :
    let slope_limit  : ℝ≥0 := Real.toNNReal (bound / Real.sqrt (PI * time))
    let heated_curve := APPLY_HEAT_IN time curve
    LipschitzWith slope_limit heated_curve := by
```

```lean
theorem heat_moves_a_slope_limit_curve_of_many_inputs_by_at_most_slope_limit_times_root
    (curve : Space → ℝ)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (input : Space) :
    let dimension := (Module.finrank ℝ Space : ℝ)
    let movement  := |APPLY_HEAT_IN time curve input - curve input|
    movement ≤ slope_limit * √(2 * time * dimension) := by
```

*Read aloud:* a bounded curve of many inputs gets the same slope limit as a curve of one, and
a curve with a slope limit is moved by at most that limit times the root of `2 × time × d`.

So the slope that smoothing buys does not depend on the dimension, and the price does, like
`√d`. At `d = 1` the price bound `√(2 × time)` is above the sharp `√(4 × time / π)` of
Theorem 1. A plane wave `amplitude × sin(⟨waves, input⟩ + phase)` can also be warped to any
value in its faded band by a shift of at most `π / ‖waves‖`
(`a_short_shift_fits_a_heated_plane_wave_to_any_value_in_its_faded_band`). The other claims of
Section 9 are not stated for many inputs.

## 10. What to do with it

Smoothing is done three ways, and they are the same operation: blur the model's output over
the input, average its predictions over noisy copies of the input at test time (randomized
smoothing, **recollected**: Cohen, Rosenfeld and Kolter 2019 [@cohen2019certified]), or add
noise to the inputs while training (**recollected**: Bishop 1995 [@bishop1995training], who
shows it acts as a penalty on slope). The first two are exactly heat (**proved** for the
average, Theorem 4). The third is heat plus the charge.

### Decide whether smoothing can help at all

Compare the tolerance with the wavelengths in the model.

1. **Find the turn** of each wave you can name: `frequency × tolerance`. For a model that is
   not a sum of waves, use its fastest wiggle: a quarter wavelength is the distance from a
   zero to the next peak.
2. **The tolerance is well under a quarter of every wavelength.** Smoothing gains at most
   the factor `cos(turn / 2)`: three parts in a hundred at turn 0.5 (**proved**). Do not
   expect robustness from it. The error within the tolerance is then about
   `amplitude × turn`, the slope times the tolerance, and only a lower slope in the fit
   itself reduces it.
3. **The tolerance is a quarter wavelength or more of some waves.** Those waves cannot be
   right at a wrong input, and the best thing to do with them is to remove them
   (**proved**: Theorem 3, rows 2 and 3). This is where smoothing pays: up to half of their
   error.

### Choose the amount

- **To be robust on the long waves:** noise spread equal to the tolerance, which is heat for
  `tolerance² / 2` (**proved** as a bracket, Theorem 3).
- **To remove a short wave:** its fade is `exp(-frequency² × time)`. A fade of 0.01 needs
  `time = 4.6 / frequency²`, a noise spread of `3.03 / frequency`: about half a wavelength.
  A wave with a third of that frequency keeps the fade `exp(-4.6 / 9)` = 0.60, so the cost
  to the waves you want is not small unless they are far slower.
- **To keep a wave you want:** it keeps 0.9 of its amplitude only if the noise spread is at
  most 0.073 of its wavelength (`frequency² × time` at most 0.105), and a half only up to
  0.187 of its wavelength (**proved**, the fade of Theorem 5). Anything the model fits at a
  finer scale than that is given up (Section 9).
- **Do not balance the two bounds of Theorem 1.** That time, `tolerance × bound /
  (2 × slope_limit)`, is the best of a bound without its caps, for no curve in particular
  (Section 6).
- **Look at the cost before you pay.** The curve moves by at most the average capped
  distance of Theorem 2, at most `slope_limit × noise_spread × √(2 / π)` =
  `0.80 × slope_limit × noise_spread`. That is error on clean inputs.

### Do it

- **At test time** (randomized smoothing): average the model over `draws` noisy copies of
  the input. The average is the heated model, with a standard error of at most
  `slope_limit × noise_spread / √draws` (the root of the charge of Theorem 4 over the
  number of draws). It costs `draws` forward passes.
- **While training** (noise on the input): the loss is the heated loss plus the charge, so
  the fit is pulled towards a lower slope where the data allows it, and the model deployed
  is one forward pass. Which is
  better depends on the plain fit (**measured**, Section 7): if it is sound, smoothing
  afterwards does as well; if it is wild, as near the peak of double descent, only training
  with the noise helps. A small network trained by Adam was not wild on 30 inputs drawn at
  random, and smoothing it afterwards beat training with noise in 9 of 10 seeds (**measured**),
  so try both.
- **Check it.** Measure the worst error within the tolerance directly, with the
  `worst_error_within` of Section 2, before and after. The two-part bound overstates the
  error and gives the wrong sign of the trend for a long wave (Section 6).

## How this meets the squiggly line

The squiggly line theorem charged for slope. Heat reduces that charge, and Theorem 1 puts
the result into the sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md): with a lower slope the two
distances come together, because the nearest distance is at least the vertical one over
`√(1 + slope²)`. The price is paid in the vertical distance, the one the loss sees, and
Theorem 2 is that price exactly. Heat is the opposite of the squeeze of the chapter
[The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md): the squeeze multiplies every frequency, and heat multiplies each
wave by a fade that falls with the frequency squared. The `tolerance` of Section 6 is the
chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md)'s "a small shift cashes it in", in numbers: a wave a quarter
wavelength or more inside the tolerance is exactly the one a small shift cashes in, and it
is the one heat should remove. The other claims of the chapter
[The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), closer to every label and no better in expected
loss, are answered in Section 9: a smoothed sine is a sine of a faded amplitude, so both
hold in a narrower band while the smoothing is in proportion to the wavelength, and both
fail for a fixed amount of smoothing, where a squigglier sine ends up farther from the
labels and lower in loss.

## What is not shown

- **The worst error of a sum of waves at fixed phases has no formula.** The worst over all
  phases is proved. At one choice of phases only the pairs of angles that the data inputs
  produce occur. When the frequencies are not multiples of one frequency every pair comes near
  (Kronecker's theorem, **recollected**, textbook), and then the two worst errors should agree;
  that theorem is not used here, and for commensurate frequencies they differ.
- **The worst error is not the book's loss.** `tolerance` has a meaning, but it is a choice
  of objective. For an average over wrong inputs instead of a worst case, the answer is
  Theorem 4, not Theorem 3.
- **The sharpness of `bound / √(π × time)` is argued, not in Lean.** A bounded curve with no
  slope limit at all is the worst case. The ramp theorem gives it in the limit:
  `slope_limit × erf(bound / (slope_limit × √(4 × time)))` goes to `bound / √(π × time)` as the
  slope limit grows. That limit was not written in Lean.
- **The claims are answered for waves.** Section 9 is about one sine and finite sums of sines.
  For a general curve after heat only the first claim is proved (Theorem 1). The window of a
  sum of waves has no formula: compactness gives that it exists, and a size would need the
  Diophantine properties of the frequencies.
- **A series without end** is not in the statements about sums: the compactness step is used on
  finitely many circles. An infinite product of circles is compact too, but the step from closeness
  there to closeness of the sum needs the tail bounded first, and it was not written.
- **Many inputs.** The bounds, one wave and the noise charge are proved. The best time of a
  bound for a sum of waves, the capped-distance closed form and the sharpness of the price
  `√(2 × time × d)` are not stated there. The exact cost is the average capped length of the
  noise, whose law is the chi distribution; no closed form of it is used.
- **Training.** Noise on the input averages the loss, which is not gradient descent, and no
  theorem says a trained network follows heat. The measurements of Section 7 are on one target,
  one noise size and small models.
- **Nothing here is fitted with layers in a theorem.** The questions that need a trained
  network are on the page [a denoiser that runs heat backwards](../a-denoiser-that-runs-heat-backwards/README.md), where they are open.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each for its own model,
a curve after heat for a time `time` (`APPLY_HEAT`). The dial is `time`, and it turns the other way: more heat makes
the curve less squiggly. The first claim is answered for any curve. The next three are answered for the sine with a
random phase after heat, and each is proved in both directions: ✅ marks what is proved to hold and ❌ what is proved not to hold.
The rows after the four claims are the further questions of the tables of the variants: does the model learn faster,
does it show double descent, and what does each habit of training do to it. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model, and the row says why.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `toasted_sandwich`, the sandwich after heat: for a data point on the curve before heat, the nearest distance to the heated curve is between the vertical error over `√(1 + slope²)` and the vertical error, with the slope after heat at most `GET_SLOPE_AFTER_HEAT` and the vertical error at most `GET_ERROR_AFTER_HEAT`. The slope bound falls like `1 / √time` and the error bound rises like `√time`, and their product is at most `2 × bound × slope_limit / π` at every time (`slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi`). The exact cost is the average capped distance (`heat_moves_a_bounded_curve_with_a_slope_limit_by_at_most_the_average_capped_distance`). **Measured**: both sides held at 2914 data points. The upper side here is the vertical error, not a reach that falls with the dial. |
| Vanishes | ✅ proved, ❌ proved false | For a sine after heat (Section 9). ✅ It holds inside the faded band: the nearest distance is at most `π / frequency` for a label within `amplitude × fade` (`heated_sine_is_within_half_a_wave_of_a_label_in_its_faded_band`), and with the heat time in proportion to `1 / frequency²` the claim holds as it stands for the smaller band (`squiggly_line_theorem_after_heat_in_proportion_to_the_wavelength_squared`). ❌ At a fixed heat time it fails: the distance is within `amplitude × fade` of the size of the label and goes to it as the frequency grows (`nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size`, `at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sine_goes_to_the_label_size`). Measured: with heat for time 0.05 the average nearest distance is lowest at frequency 3.3 (0.328) and is the average label size, 0.4976, at frequency 32. |
| Flat | ✅ proved, ❌ proved false | For a sine after heat (Section 9). ✅ The average loss depends on the fade alone, so it is the same wherever `frequency² × time` is the same, for every loss on the residual (`average_loss_of_a_heated_sine_is_the_same_wherever_the_fade_is_the_same`), so with the heat time in proportion to `1 / frequency²` it is flat. ❌ It is not flat in the heat time or, at a fixed time, in the frequency: the average squared miss is `label² + (amplitude × fade)² / 2`, which falls as the fade falls (`average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared`, `more_heat_lowers_the_average_squared_miss_of_a_random_phase_sine`). |
| Warp | ✅ proved, ❌ proved false | For a sine after heat (Section 9). ✅ A warp of at most `π / frequency` fits it to any target in its faded band (`a_small_warp_fits_a_heated_sine_to_any_target_in_its_faded_band`). ❌ No warp fits it to a target that leaves that band (`no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band`), so at a fixed heat time the claim fails for the band the sine had before heat. Measured: the share of inputs a warp can fit equals the share where the target is inside the faded band, at 21 heat times. |
| Learns faster | n/a | The curve is given and nothing is trained by steps. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction. |
| Double descent | n/a | No model size is varied, so there is no curve of test error against size. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is measured, and proved false for a fit on fresh noise. |
| Robustness | proved | For one wave the worst error over inputs within `tolerance` is exact: `GET_WAVE_WORST_ERROR`, reached (`heated_wave_is_within_its_worst_error`, `heated_wave_reaches_its_worst_error`), smallest at the time `−log(cos(turn)) / frequency²` (`wave_worst_error_is_smallest_where_the_fade_is_the_cosine_of_the_turn`), and the best heat gains the factor `cos(turn / 2)`. For a sum of waves there is a bound with a best time in the middle, with a formula for two waves (`two_wave_bound_is_smallest_at_a_time_with_a_formula`). For the class of curves with a bound and a slope limit, no time beats the better end (`class_bound_is_never_below_the_better_end`). **Measured**: for two waves the best time of the error is 0.093, and of the bound 0.2701. These are statements about a given curve under heat, not about a trained network. |
| Spectral bias | n/a | Nothing is trained by steps, so nothing is learned first. What is proved is the fade of heat: a wave stays a wave and is multiplied by `exp(-frequency² × time)` (`heat_keeps_a_wave_a_wave`), so heat removes the high waves first. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction. |
| Benign overfitting | n/a | No theorem here is about a fit to noisy labels. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is measured. |
| Depth separation | n/a | The model is a curve of one input and has no layers. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved false for the cases studied. |
| Skip and norm | n/a | The model has no layers. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for the skip. |
| Weight decay | n/a | There are no weights in the theorems. The regulariser on this page is noise on the input, which is heat plus a charge (`input_noise_is_heat_plus_a_variance_charge`). The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction and refuted for a small network. |
| Flat minima | n/a | No loss is minimised over weights in the theorems. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction. |
| Pruning | n/a | There are no weights to remove. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction. |
| Forgetting | n/a | Nothing is trained by steps, so nothing is forgotten. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction. |
| Edge of stability | n/a | There is no training step. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction. |
| Same kernel | n/a | Nothing is trained by steps, so there is no kernel of training to compare. The question is asked of [a denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page), where it is proved for a denoiser with one gain in each direction. |

## Run it yourself

Three notebooks. `heat_equation.ipynb` computes heat by quadrature on a fine lattice, and by a
Monte Carlo average where noted; its predictions and stop rules are in its cells, written
before each run, and its 43 checks pass. `heat_exact.ipynb` checks the theorems of
`HeatExact.lean` and five hypotheses whose predictions were written first, in
`PREDICTIONS-heat-exact.md`, and it draws a graph for each theorem with the heat done on a
grid. `heat_four_claims.ipynb` checks the theorems of `HeatFourClaims.lean` and three
hypotheses, with the predictions in `PREDICTIONS-heat-four-claims.md`. "From the formula" marks a formula of the Lean evaluated, not
a measurement. This is evidence and not a proof: the Lean proves, the notebooks measure.

| Claim | Measured |
|---|---|
| Heat is the bell of variance `2 × time` | Zigzag at time 0.3: relative gap between time derivative and second derivative 5.73e-05; 0.500 with variance `time`. Monte Carlo against quadrature at 5 inputs: within 0.43 standard errors (24.1 to 309.1 with spread `√time`). |
| A wave | 24 draws: largest gap to `amplitude × fade × sin` 1.64e-15 times the amplitude (0.250 with the fade of the other convention). Largest slope against the ceiling: 4.28875 against 4.28882 at time 0.01, 0.19180 against 0.19180 at time 5; never above it, at least 0.99998 of it at four times, peak at 0.997 of `1 / √(2 × time)`. Control: at frequency `1 / √time` the slope is 0.858 of the ceiling. |
| A bounded curve | 5 curves, 7 times: largest slope over `bound / √(π × time)` is 1.000000 at most, over 35 cases. The step reaches 1.0000 at every time. The square wave: 1.0000 at times 0.01 and 0.03, 0.0037 at time 3. Control: the curve `input` with bound taken as 6 has slope 1.0000 against the bound 3.3851 at time 1 (holds), 0.6180 at time 30 and 0.3385 at time 100 (broken). |
| A slope limit | Slope limit 3, 4 curves, 6 times: largest move over `slope_limit × √(4 × time / π)` 0.999992, largest heated slope over the slope limit 1.000000; the cone is at least 0.999992. Control: the root of the size of the input has no slope limit and moves 3.44 times what its coarse slope allows. |
| The toasted sandwich | 3 curves (bound 1, slope limits 3, 3 and 0.5), 40 times: largest slope over its bound 1.000000, largest error over its bound 0.999993. At 2914 data points the nearest distance is at most the vertical error and at least the vertical error over the stretch. Control: with slope 0 the lower bound is false at 2254 of 2816 points with an error. |
| The product of the bounds | From the formula: the product of the bounds of Theorem 1 equals the ceiling between the two times (worst gap 3.3e-16) and is at most 0.99436 of it outside. Measured, largest slope times error over the ceiling: 0.6115 for a triangle wave (time 0.022), 0.6566 for a reflected zigzag (time 0.034), 0.6118 for a gentle triangle wave (time 0.823). |
| The worst error of one wave | 8 cases with the tolerance at most half a wavelength: measured largest distance against `GET_WAVE_WORST_ERROR`, worst gap 4.8e-08. Best time, 4 cases: equal to the formula to the grid spacing; smallest value within 2.4e-08 of the amplitude times the sine of the turn; value at time 0 within 2.9e-08 of its formula. Half a wavelength or more, 6 cases: within 9.3e-09 of the amplitude times `1 + fade`. Control: for frequency 5 and tolerance 1 at time 0.01 the short-tolerance formula gives 1.0792 against the measured 1.7788. |
| The average capped distance | Seeded zigzags, 3 pairs of bound and slope limit, 6 times: the largest movement is 0.999992 of the cost of Theorem 2, and the cost is never above the error bound of Theorem 1 (0.725 of it at time 0.306 for bound 1 and slope limit 3). Closed form against quadrature: 4.4e-16. This checks the code more than the theorem: an average with positive weights obeys the inequality term by term. |
| The steepest curve | Linear programme over curves on a grid, 3 pairs, 6 times: largest heated slope between 0.999999 and 1.000005 of `slope_limit × erf(bound / (slope_limit × √(4 × time)))`. The best curve is the cut-off ramp up to a constant: 0.586 of the bound apart as returned (the prediction **failed** there), 0.0021 with the constant removed. |
| One curve, both extremes | Ramp and dip, 60 times: slope times movement over the ceiling 0.8507 at best, against 0.8509 from the formula. Triangle wave 0.612, cut-off cone alone 0.708. |
| Long waves gain little | Six waves, frequencies 0.3 to 1.2, tolerance 0.4, 104 721 data inputs: worst error 1.56614 with no heat, 1.53524 at time 0.080, the factor 0.9803. |
| A series | Amplitudes `2^-k`, frequencies `3^k`, 1 to 12 terms, a grid of 2²² points: heated partial sums within 5.6e-16 of the faded series; largest heated slope 0.42 of `1 / √(π × time)`; without heat the increments of the slope grow by 1.5 a term. |
| Noise while training | One seed each. Inputs drawn at random: noisy test error 684 210 078.6393 (plain), 308 804 311.2166 (plain, then heat), 0.2050 (noisy copies). Evenly spaced inputs, added after the first run: 0.1802, 0.1540, 0.1560, and the weights of the last two 3.2% apart. |
| Best time, bound, two waves | From the formula, amplitudes 1 and 1, frequencies 0.5 and 5, tolerance 1: bound 5.5 at time 0 and 2 at large time; smallest value 1.53732 at time 0.27009, where its slope in time is -8.3e-17. Five more seeded pairs of a low and a high wave: the searched best time is within 4.7e-06 of the formula of `two_wave_bound_is_smallest_at_a_time_with_a_formula` (grid spacing 1e-05). |
| Best time, measured error, same waves | 5 seeded draws of the phases, 81 times: the error is under the bound everywhere (largest error minus bound -7.0e-04). Best time 0.093 in all five. Error 2.3200 to 2.3225 at time 0, 1.4651 to 1.4669 at 0.093, 1.9904 to 1.9990 at 30; bound at 0.093: 1.9030. |
| A heated sine is a faded sine | `heat_four_claims.ipynb`, heat as an average over the bell: worst gap to `amplitude × fade × sine` 2.2e-15 (5 frequencies, 4 times, 8 phases). With `time = 0.3 / frequency²` the heated sine is the sine of amplitude 0.7408 to 2.8e-15. |
| Vanishes, after heat | Labels in the faded band: largest nearest distance 0.83 of `π / frequency` (36 cases). Labels on `[-1, 1]`, time 0.05: the nearest distance is within the fade of the label size at every data point (smallest margin 1.5e-05, the grid error). Average nearest distance: lowest at frequency 3.3 (0.328, vertical 0.582), 0.4976 at frequency 32 against a label size of 0.4976; without heat 0.029 at 32 (vertical 0.750). |
| Flat, after heat | Three pairs with `frequency² × time` = 0.5: losses agree within 0.24 standard errors; a pair at another fade differs by 38 (squared) and 26 (absolute). Average squared miss against `label² + fade² / 2`: gap 3.3e-16, and it falls from each of 10 heat times to the next. |
| Warp, after heat | Target `0.9 × sin(0.7 × input + 0.4)`, frequency 6, 200 inputs, 21 heat times: 0 inputs inside the faded band missed (largest shift 0.438 against half a wave 0.524), 0 inputs outside it reached. |
| Noise is heat | `noise_spread` 0.4 (`time` 0.08), slope limit 2, 3 curves, 8 inputs, 10^6 draws. Mean within 1.91 standard errors of the heat at all 24 points (19 of 24 beyond 4 with twice the time). Noisy loss against heated loss plus charge: largest deviation 1.90 standard errors. Charges 0.0302 to 0.6400 against the ceiling 0.64: the cone reaches 1.0000 away from its tip and 0.3634 at its tip (the **proved** value `1 − 2/π`), the zigzag 0.5745, `sin(2 × input)` 0.5640. Control: for `input²`, no slope limit, the variance is 5.816 against 0.64. |

Of the five hypotheses of `heat_exact.ipynb`, three held (the control of the wave formula,
the ramp and dip, the long waves), one **failed** on one clause (the best curve of the
linear programme is the ramp only up to a constant), and one held on the design it was
written for and not on a second one (noise while training). Its six checks of proved
statements pass. Every number of that notebook has one seed.

The three hypotheses of `heat_four_claims.ipynb` held (one seed): the average nearest
distance at a fixed heat time has a lowest point in the frequency and returns to the label
size (P1); the lowest point moves up by a factor of 1.64 for each quartering of the heat
time, with 1.5 to 2.2 predicted (P2); with heat in proportion the distance falls again (P3,
held at the tolerance 0.03 as written; see Section 9). Two parts of these could not have
failed, because they follow from the proved bounds: the return to the label size at
frequency 32, and the distance staying above the distance to the smaller band.

Two more notebooks came after these: `heat_wave_sum.ipynb` (sums of waves; one seed, its
prediction W3 **failed** at 0.0357 against 0.03) and `heat_noise_seeds.ipynb` (noise while
training on 20 and 10 seeds).

Run them with

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/heat/heat_equation.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/heat/heat_exact.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/heat/heat_four_claims.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/heat/heat_wave_sum.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/heat/heat_noise_seeds.ipynb
```

## Check yourself

1. A wave has amplitude 1 and frequency 2, and the input may be wrong by 0.25. What is the
   worst error with no smoothing, what is the best amount of smoothing, what is the worst
   error then, and what noise spread is that?
2. A curve is bounded by 3 and has slope limit 2. What is the ceiling of the product of the
   two bounds of Theorem 1, for which times does the product equal it, and does any curve
   reach it?
3. A cone with slope 0.5 is seen through input noise of spread 2. What is the charge at its
   tip, and what is it for a line of the same slope?
4. A sine of amplitude 1 and frequency 4 with a random phase is heated for time 0.1. A data
   point has the label 0.9. Between which two numbers is its nearest distance to the heated
   sine, what is the average squared miss over the phase, and can a warp fit the heated sine
   to a target that is 0.5 somewhere?

**Answers.** (1) The turn is `2 × 0.25` = 0.5, under a quarter wavelength (π/2). With no
smoothing the worst error is `2 × sin(0.25)` = 0.4948
(`wave_worst_error_without_heat_is_twice_the_amplitude_times_the_sine_of_half_the_turn`).
The best time is `−log(cos(0.5)) / 2²` = `0.1306 / 4` = 0.0326, where the worst error is
`sin(0.5)` = 0.4794
(`wave_worst_error_is_smallest_where_the_fade_is_the_cosine_of_the_turn`). The noise spread
is `√(2 × 0.0326)` = 0.2555, close to the tolerance 0.25. The gain is the factor
`cos(0.25)` = 0.969. (2) The ceiling is `2 × 3 × 2 / π` = 3.8197
(`slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi`). The product of
the two bounds equals it between `9 / (4 × π)` = 0.7162 and `9 × π / 4` = 7.0686
(`slope_times_error_after_heat_is_the_ceiling_exactly_between_two_times`). No curve reaches
it: the cost is at most the average capped distance, which is below the error bound of
Theorem 1 (Section 5). (3) The ceiling of the charge is `0.5² × 2²` = 1. A line reaches it
(`input_noise_on_a_line_costs_slope_squared_times_spread_squared`). At the tip of the cone
the charge is `1 − 2/π` = 0.3634
(`noise_charge_at_the_tip_of_a_cone_is_one_minus_two_over_pi_of_the_ceiling`). (4) The fade
is `exp(-4² × 0.1)` = `exp(-1.6)` = 0.2019, so the heated sine is a sine of amplitude
0.2019. The nearest distance is within 0.2019 of 0.9: between 0.6981 and 1.1019
(`nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size`). The
average squared miss is `0.9² + 0.2019² / 2` = 0.81 + 0.0204 = 0.8304, against 0.81 + 0.5 =
1.31 before heat
(`average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared`).
No warp fits a target that reaches 0.5, since 0.5 is above 0.2019
(`no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band`).

## Key takeaways

**The big picture.** Smoothing buys a lower slope and pays for it in vertical distance, the
distance the loss sees. It is worth paying where the input can be wrong by a quarter
wavelength or more of what the model has fitted, and close to worthless where it cannot.

**One line per result.**

- **Theorem 1, the toasted sandwich.** After heat a bounded curve has slope at most `bound / √(π × time)`, a curve
  with a slope limit is moved by at most `slope_limit × √(4 × time / π)`, and the product of
  the two bounds is at most `2 × bound × slope_limit / π`.
- **Theorem 2.** The exact cost is the average of `min(slope_limit × |shift|, 2 × bound)`,
  reached by the cone cut off at the bound. No curve reaches the product ceiling; a ramp and
  a dip far apart reach 0.85 of it.
- **Theorem 3.** The worst error of one heated wave within a tolerance is
  `|amplitude| × √(1 + fade² − 2 × fade × cos(turn))`. The best heat has fade `cos(turn)`,
  which is input noise of about the size of the tolerance, and gains the factor
  `cos(turn / 2)`. From a quarter wavelength on, flattening the wave is best.
- **Bounds and best times.** The two-part bound of one wave has no best time and the wave
  itself has one. For two waves the bound's best time is
  `log(high pull / low pull) / (high frequency² − low frequency²)`. From a bound and a slope
  limit alone, no time in the middle beats the better end.
- **Theorem 4.** Noise on the input is heat for `noise_spread² / 2`, plus a charge of at
  most `slope_limit² × noise_spread²`: all of it for a line, 0.3634 of it at the tip of a
  cone.
- **Theorem 5.** Heat multiplies a wave by `exp(-frequency² × time)`. A series of waves
  with a finite sum of amplitudes gets a slope limit after any positive time.
- **Theorem 6.** A smoothed sine is a sine of amplitude `amplitude × fade`. With a fixed
  amount of smoothing a sine that is squiggly enough is flattened: its distance goes to the
  size of the label and its average squared loss falls to that of the line at zero. With
  smoothing in proportion to the wavelength all four claims of the theorem for sines hold,
  in a narrower band.
- **What to do.** Compare the tolerance with the wavelengths. Set the noise spread to the
  tolerance, remove the waves that are a quarter wavelength or more inside it, and measure
  the worst error within the tolerance, not a bound on it.
- **The two distances.** A lower slope brings the nearest distance and the vertical distance
  together, and the vertical one is where the price is paid.

## Our contributions

The facts about Gaussian smoothing are known; here they are tied to the theorem for sines, proved in Lean, and one clause of a prediction failed.

- **New link.** Gaussian smoothing turns a sine with a random phase into the same sine with a smaller amplitude, so the claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) hold in a narrower band when the smoothing shrinks with the wavelength and some fail when it is fixed. **proved**.
- **Negative result.** The prediction, written before the run, that the curve with the steepest slope after smoothing found by a linear programme would be the ramp cut off at the bound failed on that clause: the programme returned the ramp shifted by up to 0.586 of the bound. **failed**.
- **New proof in Lean.** The slope and movement bounds of a heated curve, and the exact worst error of one heated wave within a tolerance; the proofs checked by Lean (`toasted_sandwich`, `heated_wave_reaches_its_worst_error`) were written for this book. **proved**.
- **New proof in Lean.** The worst error of a sum of waves over all phases, the two claims of nearness and warp for a squeezed sum of waves with any frequencies, and the slope and cost bounds on inputs of many dimensions, checked by Lean (`the_worst_error_of_a_sum_of_waves_over_all_phases_is_the_largest_worst_sum`, `heated_curve_has_slope_at_most_slope_limit_times_erf`). **proved**.
- **Known.** Gaussian smoothing (the Weierstrass transform, the solution of the heat equation) and how it trades slope for approximation error.
- **Known.** Randomized smoothing (Cohen, Rosenfeld and Kolter, 2019) and training with input noise as a penalty on slope (Bishop, 1995).

## Bibliography

- [@bishop1995training]
- [@cohen2019certified]

Previous: [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) · Next: [Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md)
