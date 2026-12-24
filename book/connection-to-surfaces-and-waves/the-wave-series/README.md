# Sums of waves and fractal curves

**In the repository:**
[`FourierSeries.lean`](FourierSeries.lean),
[`LacunaryZigzag.lean`](LacunaryZigzag.lean),
notebook [`fourier_series.ipynb`](fourier_series.ipynb).
**You need:** the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), [Slope](../../the-squiggly-line-theorem/slope/README.md) and [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md).

> **Why it matters.** A sum of waves can be made as steep as you like. This page says how steep, and how
> little is known about the limit.
>
> **Where it fits.** The Geometry claim for many waves, after [The theorem for
> sines](../../the-squiggly-line-theorem/the-sine/README.md) and [The waves of the
> primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md). [Is a Fourier series a
> fractal?](../fourier-fractal/README.md) asks about the limit.

The chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) gave one sine a random phase. The chapter [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) added two waves. This
chapter adds as many as you like, and asks how steep the sum can be. The
answer is proved, and it can be read off the waves one at a time. What the
sum looks like in the limit, when it gets steeper without end, is mostly not
shown. The section "What is not shown" is part of the result.

Each statement is marked. **Proved**: checked by Lean in the file named
above. **Measured**: the notebook's output only, read off curves on a grid.
**Open**: neither proved nor refuted here.

## The main claim

> The slope of a sum of waves is at most the sum of amplitude times
> frequency over the waves. With growth below 1 that sum has a limit, so the
> slope stays bounded however many waves you add. With growth above 1 the
> bound grows, and for waves that start together the slope really does.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Left: three waves with phase zero, their sum, and the tangent of slope 1.96 at input 0. Right: a bar of the three shares, 1.00, 0.60 and 0.36, adding to 1.96, then a hatched bar of the later waves, 0.54, reaching 1 / (1 - growth) = 2.50. A schematic of the example.](fourier-series-by-hand.png)

In Lean, the first sentence of the claim:

```lean
theorem wave_sum_slope_is_at_most_amplitudes_times_frequencies
    (amplitude : ℕ → ℝ)
    (frequency : ℕ → ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ) :
    let wave_sum := GET_WAVE_SUM amplitude frequency phase wave_count
    let slope_limit : SlopeLimit :=  -- each wave climbs at most amplitude * frequency
      ∑ i ∈ Finset.range wave_count, ‖amplitude i‖₊ * ‖frequency i‖₊
    LipschitzWith slope_limit wave_sum := by
```

The pages after this one are details, and optional:

- [Is a Fourier series a fractal?](../fourier-fractal/README.md)
- [A stack of sine layers](../a-stack-of-sine-layers/README.md)
- [A trained wave series](../a-trained-wave-series/README.md)

## The idea

A **Fourier series** writes a curve as a sum of waves, each with its own
**amplitude** (how tall), **frequency** (how fast) and **phase** (where it
starts):

```
wave_sum(input) = sum over waves of amplitude × sin(frequency × input + phase)
```

One wave is a squiggly line of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md). A sum of waves is another one. The
simplest family has each wave smaller and faster than the one before by a
fixed factor: the amplitudes are `amplitude_ratio ^ wave` and the frequencies
are `frequency_ratio ^ wave`, for wave number 0, 1, 2 and so on. Such a sum is
of the Weierstrass type. Write **growth** for
`|amplitude_ratio| × |frequency_ratio|`. Each wave is `growth` times as steep
as the one before, because a wave climbs at most its amplitude times its
frequency.

> The slope of a sum of waves is at most the sum of amplitude times
> frequency over the waves. With growth below 1 that sum has a limit, so the
> slope stays bounded however many waves you add. With growth above 1 the
> bound grows, and for waves that start together the slope really does.

(**Proved**, with the limits in "What is not shown".)

## An example you can do by hand

Take `amplitude_ratio` 0.5 and `frequency_ratio` 1.2, so growth is
`0.5 × 1.2` = 0.6. Take three waves, all with phase 0.

| Wave | Amplitude | Frequency | Amplitude × frequency |
|---|---|---|---|
| 0 | 1 | 1 | 1 |
| 1 | 0.5 | 1.2 | 0.6 |
| 2 | 0.25 | 1.44 | 0.36 |

- **Slope limit of the three waves.** `1 + 0.6 + 0.36` = 1.96. The sum
  never rises or falls by more than 1.96 per unit of input.
- **It is reached.** With every phase 0, every wave has slope equal to its
  amplitude times its frequency at input 0, because the cosine there is 1.
  So the slope of the sum at 0 is exactly 1.96, and no smaller limit holds.
- **It is not always reached.** Give wave 1 the phase π, so that it starts
  falling. Its share becomes −0.6, and the slope at input 0 is
  `1 − 0.6 + 0.36` = 0.76. The limit 1.96 still holds. It is only an upper
  bound.
- **Every later wave.** The waves from number 3 on have shares 0.216,
  0.1296, and so on, adding to `0.6 ^ 3 / (1 − 0.6)` = 0.54. So all the waves
  together add to `1.96 + 0.54` = 2.5, which is `1 / (1 − 0.6)`. However many
  waves you add, the limit stays 2.5.
- **The tax.** For a limit of 1.96 the stretch of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) is
  `√(1 + 1.96 ^ 2)`, about 2.20. For 2.5 it is `√(1 + 2.5 ^ 2)`, about 2.69.
- **Growth above 1.** Keep `amplitude_ratio` 0.5 and take `frequency_ratio` 3,
  so growth is 1.5. The shares of three waves are 1, 1.5 and 2.25, adding to
  4.75. The bound for growth above 1 is `1.5 ^ 3 / (1.5 − 1)` = 6.75.

![Left: three waves with phase zero, their sum, and the tangent of slope 1.96 at input 0. Right: a bar of the three shares, 1.00, 0.60 and 0.36, adding to 1.96, then a hatched bar of the later waves, 0.54, reaching 1 / (1 - growth) = 2.50. A schematic of the example.](fourier-series-by-hand.png)

*Diagram of the example above, drawn from its numbers by
the `## Diagrams` section of `book/connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb`; it is a schematic,
not a measurement. On the left, look at the black sum and the dashed tangent
at input 0. On the right, look at the shares adding up to the dashed line at
1.96 and the hatched rest reaching the dotted line at 2.50.*

## The statement

The first statement is for any waves. Here `ℕ → ℝ` is a list of numbers, one
for each wave, and `‖x‖₊` is the size of `x`, its absolute value.

```lean
theorem wave_sum_slope_is_at_most_amplitudes_times_frequencies
    (amplitude : ℕ → ℝ)
    (frequency : ℕ → ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ) :
    let wave_sum := GET_WAVE_SUM amplitude frequency phase wave_count
    let slope_limit : SlopeLimit :=  -- each wave climbs at most amplitude * frequency
      ∑ i ∈ Finset.range wave_count, ‖amplitude i‖₊ * ‖frequency i‖₊
    LipschitzWith slope_limit wave_sum := by
```

*Read aloud:* whatever the amplitudes, frequencies and phases, the sum of
the first `wave_count` waves never changes by more than the sum of
`|amplitude| × |frequency|`, over those waves, times the distance moved.

`Finset.range wave_count` is the waves numbered 0 up to `wave_count - 1`.
`LipschitzWith slope_limit` is the slope limit of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md).

The geometric case follows. For every number of waves, the first
`wave_count` waves have slope at most `1 + growth + ... + growth ^ (wave_count - 1)`
(`geometric_wave_sum_slope_is_at_most_a_geometric_sum`). With growth below 1,
every partial sum has slope at most `1 / (1 - growth)`
(`geometric_wave_sum_slope_is_below_one_over_one_minus_growth`). With growth
above 1, at most `growth ^ wave_count / (growth - 1)`
(`geometric_wave_sum_slope_is_below_a_power_of_growth`).

The second statement says the bound is real. It takes zero phases and
ratios that are not negative.

```lean
theorem no_slope_limit_below_the_geometric_sum_holds_for_zero_phases
    {amplitude_ratio : ℝ}
    {frequency_ratio : ℝ}
    (amplitude_ratio_nonneg : 0 ≤ amplitude_ratio)
    (frequency_ratio_nonneg : 0 ≤ frequency_ratio)
    (wave_count : ℕ)
    {slope_limit : SlopeLimit}
    (slope_is_bounded :
      LipschitzWith slope_limit
        (GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio
          (fun _ => 0) wave_count)) :
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let geometric_sum : SlopeLimit :=
      ∑ i ∈ Finset.range wave_count, growth ^ i
    geometric_sum ≤ slope_limit := by
```

*Read aloud:* with every phase zero, any slope limit that holds for the sum
is at least `1 + growth + ... + growth ^ (wave_count - 1)`.

`zero_phase_geometric_wave_sum_has_slope_at_least_the_last_term` is the
consequence that the limit is at least `growth ^ (wave_count - 1)`, the last
share. For growth above 1 this grows like `growth ^ wave_count`, so the bound
cannot be improved by more than a constant factor.

The third statement is about the whole series. `GET_GEOMETRIC_SERIES` is the
sum of all the waves.

```lean
theorem geometric_series_has_finite_slope
    {amplitude_ratio : ℝ}
    {frequency_ratio : ℝ}
    (amplitude_ratio_is_small : ‖amplitude_ratio‖₊ < 1)
    (growth_is_less_than_one :
      GET_GROWTH amplitude_ratio frequency_ratio < 1)
    (phase : ℕ → ℝ) :
    let series := GET_GEOMETRIC_SERIES amplitude_ratio frequency_ratio phase
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let slope_limit : SlopeLimit := (1 - growth)⁻¹  -- the same limit as for every partial sum
    LipschitzWith slope_limit series := by
```

*Read aloud:* if the amplitude ratio is below 1 in size and the growth is
below 1, the series with every wave in it has slope at most `1 / (1 - growth)`.

The two hypotheses do different jobs. `geometric_wave_sums_converge_to_the_series`
says that with the first one alone, the partial sums tend to the series at
every input. `geometric_series_pays_the_slope_tax` puts the third statement
into the sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md): the vertical error is at most
`√(1 + slope_limit ^ 2)` times the nearest distance.

**Two corrections to the proposal** that asked for this chapter's results.
First, the proposal wrote the product of the two ratios, and Lean has the
product of their sizes, so that negative ratios are covered. For ratios that
are not negative they are the same. Second, the proposal said that growth
below 1 gives a curve of finite slope. That needs `|amplitude_ratio| < 1`
too, to say that the series exists at all.

**A common misunderstanding.** "Growth below 1 makes the series exist." It
does not. Take `amplitude_ratio` 2 and `frequency_ratio` 0.1. The growth is
0.2, but the amplitudes `2 ^ wave` grow, and the waves tend to `sin(phase)`
because the frequencies `0.1 ^ wave` tend to zero. The sum does not settle.
Each partial sum still has slope at most `1 / (1 - 0.2)` = 1.25, by the
statement for partial sums, which needs only growth below 1. The statements
about the series need both. The notebook runs this case in "Run it yourself".

## Why it is true

**One wave.** A sine changes at most as fast as its angle, and the angle
changes by `frequency` per unit of input. So `amplitude × sin(frequency ×
input + phase)` has slope at most `|amplitude| × |frequency|`
(`sine_slope_is_at_most_amplitude_times_frequency`).

**A sum of waves.** The change of a sum is the sum of the changes of its
terms. The size of a sum is at most the sum of the sizes. So between two
inputs the sum changes by at most the sum of the changes of the waves, each
at most its own share times the distance. Add the shares and take the
distance out. This is the two-wave proof of the chapter [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md), for any number of
waves.

**The geometric case.** For wave number `wave`, `|amplitude_ratio ^ wave|`
times `|frequency_ratio ^ wave|` is `growth ^ wave`. So the shares are 1,
`growth`, `growth ^ 2`, and so on. With growth below 1 the sum of all the
shares is `1 / (1 - growth)`, and a partial sum of numbers that are not
negative is below the whole. With growth above 1 the partial sum is
`(growth ^ wave_count - 1) / (growth - 1)`, and dropping the `- 1` on top can
only raise it.

![Bars of the share growth ^ wave for wave numbers 1 to 10, with the running bound and its limit, for growth 0.6 on the left and growth 1.5 on the right.](fourier-series-geometric.png)

*Diagram of the geometric sum, drawn from the growths 0.6 and 1.5 by
the `## Diagrams` section of `book/connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb`; it is a
schematic of the bound, not a measurement. On the left, look at the bars
shrinking so that the running bound flattens under the dashed limit 2.5. On
the right, the bars grow and the running bound follows the dashed curve
upwards.*

**The bound is real.** With zero phases and ratios that are not negative,
wave number `wave` is `amplitude_ratio ^ wave × sin(frequency_ratio ^ wave ×
input)`. Its slope at input 0 is exactly `growth ^ wave`, because the cosine
at 0 is 1. All the waves climb at once, so the slope of the sum at 0 is the
whole geometric sum. A curve with slope limit `slope_limit` has a slope of
size at most `slope_limit` wherever it has one. So `slope_limit` is at least
the geometric sum. The last share is one of its terms, and all are not
negative, which gives the second theorem.

**The limit.** Each wave of the series is at most `|amplitude_ratio| ^ wave`
in size, because a sine is at most 1. A series bounded by a convergent series
of sizes converges, so with `|amplitude_ratio| < 1` the partial sums tend to
the series. For the slope, take two inputs. The partial sums at them tend to
the values of the series. Each partial sum changes by at most
`1 / (1 - growth)` times the distance between the inputs. A fixed bound on
the differences passes to the limit.

## What it explains

A Fourier series is a sum of waves, so this statement reads the slope of a
curve off its coefficients. A curve whose amplitudes fall faster than its
frequencies rise has a bounded slope. A curve whose amplitudes fall more
slowly has a slope bound that grows with the number of waves, and the zero
phase case shows that this growth is real for waves that start together.
The statement holds for any amplitudes, frequencies and phases, so it also
covers a model that is a sum of sines with chosen frequencies and amplitudes
of any size, but it says nothing about how such a model is trained.

The proof adds a number to the picture of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md). There, a sine is steeper
the more it is squeezed. Here, you can say how steep a whole sum is, and see
which waves it comes from: the shares by wave number are the diagram above.
The egg carton of the chapter [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) has the same bound for a surface, a sum over
terms of amplitude times the frequencies.

## How this meets the squiggly line

It uses slope (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)), the sandwich between the nearest distance and the
vertical error (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)), and the sine of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), one wave at a time. It
proves only the slope side. The other two claims of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), closer to
every label and no better in expected loss, are not proved here for sums of
waves with growth.

## Zigzags and crossings of a fast, tall enough sum (**proved**)

Take the sum up to wave number `top`, `sum of r^n sin(s^n x + phase_n)`, with `r s > 1 + π/2`, and step along the inputs by
half a period of the fastest wave, `π / s^top`. In each step the fastest wave moves by `2 r^top` and all the slower ones
together by at most `π r^top / (r s - 1)`. So the sum goes down, up, down, up, by at least
`r^top (2 - π / (r s - 1))`: one zigzag for each period of the fastest wave.

A layer of ReLU units that follows these zigzags, to within half that step, needs one unit for each.

```lean
theorem a_layer_that_follows_a_lacunary_sum_needs_a_unit_per_zigzag
    {Index : Type*}
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {amplitude_ratio frequency_ratio : ℝ}
    (amplitude_ratio_pos : 0 < amplitude_ratio)
    (frequency_ratio_pos : 0 < frequency_ratio)
    (growth_above_one : 1 < amplitude_ratio * frequency_ratio)
    (phase : ℕ → ℝ)
    (top : ℕ)
    (turn_count : ℕ)
    (follows : ∀ i, 1 ≤ i → i ≤ 2 * turn_count + 1 →
      let input := GET_LACUNARY_CHECKPOINT frequency_ratio phase top i
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias input
        - GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
            (top + 1) input|
        < GET_LACUNARY_GAP amplitude_ratio frequency_ratio top / 2) :
    let unit_count := units.card
    turn_count ≤ unit_count := by
```

With `r < 1` the sum stays within `1 / (1 - r)`, so the many tall steps must pile up on some level.

```lean
theorem a_lacunary_sum_crosses_some_level_often
    {amplitude_ratio frequency_ratio : ℝ}
    (amplitude_ratio_pos : 0 < amplitude_ratio)
    (amplitude_ratio_lt_one : amplitude_ratio < 1)
    (frequency_ratio_pos : 0 < frequency_ratio)
    (growth_is_large : 1 + π / 2 < amplitude_ratio * frequency_ratio)
    (phase : ℕ → ℝ)
    (top : ℕ)
    (step_count : ℕ) :
    let series := GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
      (top + 1)
    let point := GET_LACUNARY_CHECKPOINT frequency_ratio phase top
    let step_range := fun i =>
      Set.uIoc (series (point i)) (series (point (i + 1)))
    let gap := GET_LACUNARY_GAP amplitude_ratio frequency_ratio top
    let least_count := (step_count : ℝ) * gap * (1 - amplitude_ratio) / 2
    ∃ (level : ℝ) (steps : Finset ℕ),
      (∀ i ∈ steps, i < step_count ∧ level ∈ step_range i)
        ∧ least_count ≤ steps.card := by
```

On a stretch of fixed length there are about `s^top` steps, so the units needed grow like `s^top`, and some level is
crossed about `(r s)^top` times. The tolerance the layer is held to shrinks like `r^top`. It is true because the count of
steps that pass a level, averaged over all levels, is at least the total height climbed divided by the height of the box.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model, or is asked of its trained form in another row.

| Claim | Status | Why |
|---|---|---|
| Squeezed | measured | the lower bound is **proved**: the slope of a sum of waves is at most the sum of amplitude times frequency, so the vertical error is at most the stretch times the nearest distance (`geometric_series_pays_the_slope_tax`). That the curve gets closer is **measured**: the mean nearest distance was 0.7701, 0.5873 and 0.5498 for frequency ratios 1.2, 2 and 3 ([run it yourself](#run-it-yourself)). No reach is proved, so there is no upper bound. |
| Vanishes | proved | for frequencies that are whole numbers and the whole sum squeezed by `squeeze` (every frequency multiplied by it): the sum repeats after `2π`, so it takes each value it ever takes within `2π / squeeze` of every input (`a_sum_of_whole_number_waves_repeats_after_two_pi` and `a_squeezed_periodic_curve_takes_each_of_its_values_within_a_period_over_the_squeeze`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). Frequencies with no common period are not covered, and adding more waves is not this dial. |
| Flat | proved | with an independent uniform random phase in every wave, the average of any loss is the same at every input, for any amplitudes and frequencies (`average_over_uniform_random_phases_is_the_same_at_every_input`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). |
| Warp | proved | under the conditions of claim 2: any target made of values of the sum is fitted after a warp of at most `2π / squeeze` (`a_squeezed_periodic_curve_fits_any_target_made_of_its_values_after_a_small_warp`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). |
| Learns faster | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Double descent | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Robustness | proved | the sum moves by at most the sum of amplitude times frequency, per unit of input (`a_sum_of_waves_moves_at_most_amplitude_times_frequency_per_unit`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). |
| Spectral bias | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Benign overfitting | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Depth separation | n/a | The model has one layer, so there is no depth to compare with width. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has no stack of layers to skip or to normalise. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Flat minima | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Pruning | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Forgetting | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Edge of stability | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |
| Same kernel | n/a | the amplitudes, frequencies and phases of this page are fixed, and nothing is trained. The question is asked of the trained sum of sines, [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), and of a sum of waves fitted by least squares, [double descent](../../connection-to-double-descent/double-descent/README.md). The question is asked of [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page), where it is open. |

## Run it yourself

The notebook `book/connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb` evaluates sums of
waves on a grid and reads the slope as the largest difference quotient.
Nothing is trained. The predictions and stop rules are in its first cell,
written before any cell was run, and the same criterion is applied to every
case. A difference quotient never exceeds the true slope, so a measured slope
can fall a little under the true one, by at most 0.3 percent here, and never
above it. Every number below is printed by the notebook. This is evidence and
not a proof: the Lean proves, the notebook measures. A bound written "from
the formula" is the Lean bound evaluated, not a measurement.

| Claim | Measured |
|---|---|
| Any sum, upper bound | 300 random draws of 2 to 8 waves: the largest measured slope over the bound is 0.999420, never above 1. The median is 0.881, and 0.829 for the 204 draws with at least 4 waves. |
| Control, waves aligned | 300 draws with positive amplitudes and frequencies and zero phases: measured over bound between 0.9972 and 0.999192. The measured slope is above the largest single wave and above the root of the sum of squares in every draw (share 1.000 each). |
| Partial sums, 14 waves, zero phases | Growth 0.7 (`amplitude_ratio` 0.35, `frequency_ratio` 2): 3.311, with the limit `1 / (1 - 0.7)` = 3.333 from the formula. Growth 1 (0.5 and 2): 13.996 against 14. Growth 1.5 (0.75 and 2): 581.192 against 581.859. Over all 882 measurements none is above the geometric sum or the closed form. With zero phases, measured over geometric sum is in [0.9989, 1.000000]. |
| Random phases | Median slope at 14 waves: 2.376, 10.387 and 483.409 for growth 0.7, 1 and 1.5. Median measured over geometric sum at 14 waves: 0.718 and 0.742 for growth 0.7 and 1, and 0.831 for growth 1.5 (no prediction was written for that one). |
| Bounded, or growing | Growth 0.7: median slope at 14 waves over at 6 waves is 1.097. Growth 1.5: fitted factor per wave 1.515 for random phases and 1.527 for zero phases. Growth 1: the zero-phase slope at 14 waves over that at 7 waves is 1.999. |
| Control, growth not below 1 | The zero-phase slope at 14 waves is 4.20 times `1 / (1 - 0.7)` at growth 1 and 174.4 times at growth 1.5. |
| The series | `amplitude_ratio` 0.5 and `frequency_ratio` 1.4, a 30-wave sum standing in for the series, 5 draws: largest slope 3.0688 against 3.3333. Largest difference between the slopes at 30 and 20 waves: 0.001089, where the formula allows 0.002585. Gaps in value to the 30-wave sum shrink by at least 9.34e+05 from 5 waves to 25. |
| Control, `amplitude_ratio` 2 | With `frequency_ratio` 0.1 the growth is 0.2. The largest partial-sum slope is 1.1691, under 1.25. The values at input 0.5 of the 30-wave and 20-wave sums differ by 6.107e+08. With `amplitude_ratio` 0.5 and the same frequency ratio the largest slope is 1.0352 and the gap is 5.574e-07. |
| Slope tax | `amplitude_ratio` 0.5, 8 waves, each curve scaled to peak 1, 300 data points at each of the `frequency_ratio` values 1.2, 2.0 and 3.0: nearest distance at most vertical error at most stretch times nearest distance at all 900 points. Slope limits 2.056, 5.754 and 26.333; smallest slack +0.0133, +0.0147 and +0.0021. Mean vertical error 0.8856, 0.8014 and 0.8088; mean nearest distance 0.7701, 0.5873 and 0.5498, so nearest over vertical is 0.884, 0.733 and 0.623. |
| Control, a limit that is too small | Using only the first wave's share as the slope limit, the sandwich fails at 48, 187 and 286 of 300 points. |

![Measured slope of a sum of waves against the number of waves, for growth 0.7, 1 and 1.5, with the bound from the formula on the same axes](fourier-series-slope.png)

Each panel of the graph is **measured**, drawn from the partial-sum rows
of the table above: look at the purple dots, the zero-phase slope, lying on the
green bound, and at the grey random-phase curve staying under it. For growth
0.7 both flatten under the dashed limit, and for growth 1.5 both keep rising.

Run it with `jupyter nbconvert --to notebook --execute --inplace
book/connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb`.

## What is not shown

- **Crossings of the middle line are open.** The proposal's claim is that the first terms cross their mean level about
  `frequency_ratio ^ wave_count` times. What is proved is the zigzag count above and that some level, not a named one, is
  crossed about `(r s)^top` times, both for `r s > 1 + π/2`. The obstacle for the middle line is that the fastest wave is
  the smallest and crosses the level only where the slower waves are within `r^top` of it. Smaller growth, and deep
  networks, are not treated.
- **Nothing is shown about the limit for growth above 1.** The series may
  exist there, with `|amplitude_ratio| < 1`, and the partial sums then
  converge to it. Whether the limit has a finite slope is not decided. For the
  classical Weierstrass parameters it does not: the series is nowhere
  differentiable (**recollected**, a classical fact, not proved here). The Lean
  says only that the slope bounds of the partial sums grow.
- **No fractal dimension, and no continuity in the fractal regime.** Neither
  is stated or proved, so the title's word "fractal" names the setting and not
  a result.
- **Random phases.** The lower bound is for zero phases, which line every wave
  up at input 0. For random phases the typical slope may be lower. The
  notebook measures that it is, in the cases it runs (medians 0.718, 0.742 and
  0.831 of the geometric sum at 14 waves), and the Lean says nothing about it.
- **Only the slope part of the theorem.** Closer to every label, and no better
  in expected loss, are not proved for these sums.
- **The model is a simplified one.** The amplitudes, frequencies and phases
  are fixed, and nothing is trained. Nothing here is about what real networks
  do. The notebook reads slopes on a grid for a few settings.

## Check yourself

1. Take `amplitude_ratio` 0.5 and `frequency_ratio` 4. What is the growth,
   what slope limit do the first three waves have, and what bound does the
   statement for growth above 1 give? Does the Lean say the series has a
   finite slope?
2. Take `amplitude_ratio` 0.8 and `frequency_ratio` 0.5. What slope limit
   does the series have, and what is the stretch of the sandwich?
3. Why is growth below 1 not enough for the series to exist, and which
   statement needs which hypothesis?

**Answers.** (1) The growth is `0.5 × 4` = 2. The shares of three waves are
1, 2 and 4, so the limit is 7, by
`geometric_wave_sum_slope_is_at_most_a_geometric_sum`. The bound for growth
above 1 is `2 ^ 3 / (2 − 1)` = 8, by
`geometric_wave_sum_slope_is_below_a_power_of_growth`. Both hold. The series
exists, because `|amplitude_ratio| < 1`, but `geometric_series_has_finite_slope`
needs growth below 1, so the Lean does not say whether its slope is finite.
(2) The growth is `0.8 × 0.5` = 0.4, and the amplitude ratio is below 1, so
`geometric_series_has_finite_slope` applies. The slope limit is
`1 / (1 − 0.4)` = 5/3, about 1.667. The stretch is `√(1 + (5/3) ^ 2)` =
`√34 / 3`, about 1.944, by `geometric_series_pays_the_slope_tax`. (3) With
`amplitude_ratio` 2 and `frequency_ratio` 0.1 the growth is 0.2 but the
amplitudes grow. `geometric_wave_sums_converge_to_the_series` needs
`|amplitude_ratio| < 1`, and the notebook measures a gap of 6.107e+08 between
the 20-wave and 30-wave sums there. The statement for partial sums,
`geometric_wave_sum_slope_is_below_one_over_one_minus_growth`, needs only
growth below 1, and the notebook's largest partial-sum slope, 1.1691, is under
its limit 1.25. The statement for the series needs both.

**Where it comes from** (recollected): a continuous series of waves with no derivative anywhere is Weierstrass's [@weierstrass1872nondifferentiable].

## Our contributions

The bounds are elementary facts about sums of sines; the Lean proofs were written for this book.

- **New proof in Lean.** The Lipschitz constant of a geometric sum of waves: finite when the growth is below 1, and at least the geometric sum for waves in zero phase; the proofs checked by Lean (`geometric_series_has_finite_slope`, `no_slope_limit_below_the_geometric_sum_holds_for_zero_phases`) were written for this book. **proved**.
- **New proof in Lean.** A squeezed periodic curve takes each of its values within a period over the
  squeeze, and uniform random phases give the same average loss at every input; the proofs checked by Lean
  (`a_squeezed_periodic_curve_takes_each_of_its_values_within_a_period_over_the_squeeze`,
  `average_over_uniform_random_phases_is_the_same_at_every_input`) were written for this book.
  Both facts are elementary. **proved**.
- **Known.** The slope of a Fourier sum is at most the sum of amplitude times frequency.
- **Known.** The fastest term of a lacunary series dominates its increments when the frequencies grow fast enough (Weierstrass's argument), and a ReLU layer needs a unit per turn; the proofs checked by Lean (`a_layer_that_follows_a_lacunary_sum_needs_a_unit_per_zigzag`, `a_lacunary_sum_crosses_some_level_often`) were written for this book. **proved**.
- **Known.** Series of the Weierstrass type (Weierstrass, 1872), nowhere differentiable for suitable parameters.

## Bibliography

- [@weierstrass1872nondifferentiable]

Previous: [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md) · Next: [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md)
