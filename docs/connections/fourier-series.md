# How steep is a sum of waves? Fourier series and fractals, step 1 and 2

Written on 2 Dec 2026. Every proof below is in
[`lean/SquigglyLine/Connections/FourierSeries.lean`](../../lean/SquigglyLine/Connections/FourierSeries.lean).
The plan is section I of [the proposal of 1 Dec 2026](../../book/proposals/proposal-20261201.md),
and the notes on the series itself are [fourier-fractal.md](fourier-fractal.md).

Each statement carries a mark.

- **proved**: the Lean file has it, with no `sorry` and only the three standard axioms.
- **argued**: the reasoning is here and nothing more.
- **open**: not done.

## The setting

A sum of `wave_count` waves is

    wave_sum(input) = sum over i < wave_count of
        amplitude[i] * sin(frequency[i] * input + phase[i])

The geometric case is the Weierstrass-type series of the notes, with amplitudes
`amplitude_ratio ^ i` and frequencies `frequency_ratio ^ i` (`r` and `s` in the proposal) and
any phases. Write

    growth = |amplitude_ratio| * |frequency_ratio|

for what the proposal calls `r * s`. Wave `i` has amplitude times frequency equal to
`growth ^ i` in absolute value, so each wave is `growth` times as steep as the one before.

"Slope at most `K`" means `LipschitzWith K`: the curve never rises or falls by more than `K`
times the distance along the input. This is the form the sandwich of chapter 28 takes.

**Two changes from the proposal.**

1. The proposal writes `r * s`. Lean has `|r| * |s|`, so that negative ratios are covered. For
   `r, s >= 0` they are the same.
2. The proposal says that for `r * s < 1` the limit is a curve of finite slope. That needs one
   more hypothesis, `|r| < 1`, to say that the series exists at all. Take `r = 2` and
   `s = 0.1`: then `r * s = 0.2 < 1`, but the amplitudes `2 ^ i` grow, the waves
   `sin(0.1 ^ i * x + phase)` tend to `sin(phase)`, and the sum does not converge. The slope
   bound for the **partial sums** needs only `growth < 1`. The statements about the **series**
   need both.

## 1. The slope of a sum of `N` waves

**Statement (proved: `wave_sum_slope_is_at_most_amplitudes_times_frequencies`).** For any
amplitudes, frequencies and phases, and any number `wave_count` of waves, the sum has slope at
most `sum over i < wave_count of |amplitude[i]| * |frequency[i]|`.

**Why.** One wave `amplitude * sin(frequency * input + phase)` has slope at most
`|amplitude| * |frequency|`: the sine never changes faster than its angle, and the angle changes
by `frequency` per unit of input (`sine_slope_is_at_most_amplitude_times_frequency`). The change
of a sum is the sum of the changes of its terms. The absolute value of a sum is at most the sum
of the absolute values. So the change of the sum between two inputs is at most the sum of the
changes of the waves, each at most `|amplitude| * |frequency|` times the distance. Add them up
and take the distance out of the sum. This is the two-wave proof of
`two_prime_wave_slope_is_at_most_amplitudes_times_frequencies`, with the sum over a list
instead of two lines.

**What is not shown.** That the bound is reached. It is not reached in general: the waves do not
all climb at once. Statement 3 shows it is reached for special phases.

## 2. The partial sums of the geometric series

**Statement 2a (proved: `geometric_wave_sum_slope_is_at_most_a_geometric_sum`).** The first
`wave_count` terms of the geometric series have slope at most

    1 + growth + growth^2 + ... + growth^(wave_count - 1).

**Why.** Statement 1 with `|amplitude_ratio ^ i| * |frequency_ratio ^ i| = growth ^ i`.

**Statement 2b (proved: `geometric_wave_sum_slope_is_below_one_over_one_minus_growth`).** If
`growth < 1`, every partial sum, for every `wave_count`, has slope at most `1 / (1 - growth)`.

**Why.** A geometric sum with ratio below 1 is below the whole series, `1 / (1 - growth)`: all
terms are not negative, so cutting the series short can only lower the sum.

**Statement 2c (proved: `geometric_wave_sum_slope_is_below_a_power_of_growth`).** If
`growth > 1`, the partial sum has slope at most `growth ^ wave_count / (growth - 1)`.

**Why.** The geometric sum equals `(growth ^ wave_count - 1) / (growth - 1)`, and dropping the
`- 1` on top only raises it.

So for `r * s < 1` the slope bound does not grow with the number of terms, and for `r * s > 1`
it grows like `(r * s) ^ wave_count`, as the proposal says.

**What is not shown.** Statements 2b and 2c are upper bounds on the slope. On their own, a
bound that grows says nothing about the curve. Statement 3 gives the matching lower bound for
special phases. For general phases, the largest slope may be smaller than the bound.

## 3. The bound is real, not slack

**Statement (proved: `no_slope_limit_below_the_geometric_sum_holds_for_zero_phases`).** Take
`amplitude_ratio >= 0`, `frequency_ratio >= 0` and all phases zero. If the partial sum of
`wave_count` terms has slope at most `K`, then
`1 + growth + ... + growth^(wave_count - 1) <= K`.

**Why.** With zero phases every wave is `amplitude_ratio ^ i * sin(frequency_ratio ^ i * input)`,
whose derivative at input 0 is `(amplitude_ratio * frequency_ratio) ^ i * cos(0) =
growth ^ i`. All the waves climb together at 0. So the derivative of the sum at 0 is exactly the
geometric sum. A curve of slope at most `K` has a derivative of size at most `K` wherever it has
one (`HasDerivAt.le_of_lipschitz`).

**Statement (proved: `zero_phase_geometric_wave_sum_has_slope_at_least_the_last_term`).** In
the same setting, with `0 < wave_count`, the slope limit is at least `growth ^ (wave_count - 1)`.

**Why.** The last term of the geometric sum is one of its terms, and they are all not negative.

So for `growth > 1` the slope of the partial sum with zero phases does grow like
`growth ^ wave_count`, between `growth ^ (wave_count - 1)` and `growth ^ wave_count /
(growth - 1)`. For `growth < 1` it is between the first term, `1`, and `1 / (1 - growth)`;
the lower bound is the whole partial sum.

**What is not shown.** For random phases, the typical slope may be lower. This is not claimed
either way. Zero phases is a choice that lines every wave up at input 0; that is the point of
the choice.

## 4. The series, the limit

**Statement 4a (proved: `geometric_wave_sums_converge_to_the_series`).** If `|amplitude_ratio| <
1`, then at every input, for any `frequency_ratio` and phases, the partial sums tend to the
value of the series (`GET_GEOMETRIC_SERIES`, the sum of all the waves) as `wave_count` grows.

**Why.** Each wave is at most `|amplitude_ratio| ^ i` in size, because `|sin| <= 1`, and the
geometric series of these sizes converges. A series that is bounded by a convergent series of
sizes converges, and its partial sums tend to its sum.

**Statement 4b (proved: `geometric_series_has_finite_slope`).** If `|amplitude_ratio| < 1` and
`growth < 1`, the series has slope at most `1 / (1 - growth)`.

**Why.** Take two inputs. The values of the partial sums at those inputs tend to the values of
the series (4a). Every partial sum changes by at most `1 / (1 - growth)` times the distance
between the inputs (2b). That fixed bound passes to the limit of the differences.

**Statement 4c (proved: `geometric_series_pays_the_slope_tax`).** For the series of 4b, the
vertical error at any data point is at most `sqrt(1 + (1 / (1 - growth))^2)` times the distance to
the nearest point of the series. This is 4b put into the sandwich
`vertical_error_is_at_most_stretch_times_nearest_distance`.

**What is not shown.** About the limit for `growth > 1`: nothing. The series may well exist
there (take `|amplitude_ratio| < 1`), and then 4a says the partial sums converge to it, but
whether the limit has a finite slope is not decided here, and for the classical
Weierstrass parameters it fails (the series is not differentiable anywhere, a classical fact,
**recalled** and not proved here). The Lean file says only that the slope bounds of the partial sums grow. Nor
is anything said about the fractal dimension `D = 2 + log r / log s`, or about the series being
continuous in the fractal regime.

## 5. A lower bound on crossings for a lacunary sum

**Status: open.** Not attempted in this step. The proposal's claim is that the first `N` terms
of a fractal series cross their mean level about `s ^ N` times. The difficulty: the amplitudes
fall (`r < 1`), so the top wave is the smallest, and it does not dominate the sum. What
it can do is add `r ^ N * s ^ N` to the slope where the slower waves are nearly flat, so
each of its half waves must be shown to cross a level the slower waves have moved. That needs a
statement about where the slower waves are, and for general phases it is not clear to me that
it is true. The counts in the proposal (5, 9, 21 for `r = 0.5, s = 3`) are numerical. Nothing
here is **argued** beyond that.
