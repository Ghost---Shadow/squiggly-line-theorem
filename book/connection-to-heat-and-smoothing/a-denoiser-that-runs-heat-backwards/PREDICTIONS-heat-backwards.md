# Predictions for a denoiser that runs heat backwards, written before the run

Written on 22 Dec 2026, before `heat_backwards.ipynb` existed. Not edited after the run.

The page [A denoiser that runs heat backwards](README.md) was a placeholder. One Lean file,
[`HeatBackwards.lean`](HeatBackwards.lean), holds what can be proved. This file says what the
notebook checks and what it is expected to find.

Words used below. The **noise level** `σ` is the standard deviation of the bell-curve noise added
to a point. The **heat time** of that noise is `t = σ² / 2`, because `APPLY_HEAT` for the time `t`
averages over shifts of variance `2t`. The **ideal denoiser** of the examples `x_1 .. x_N` at the
noise level `σ` is `D(y) = sum_i w_i(y) x_i` with the shares
`w = softmax(-(y - x_i)² / (2σ²))`. The **squeezed curve** is `squeezed(x) = curve(s * x)`.
One seed unless a line says otherwise.

## Checks of proved statements (a failure means a bug in the code or in the proof)

Heat is computed by Gauss-Hermite quadrature with 200 nodes:
`heat(t, f)(x) = sum_j weight_j * f(x + sqrt(4t) * node_j) / sqrt(pi)`.

**C1, squeeze then heat** (`heat_after_a_squeeze_is_a_squeeze_after_heat_for_the_squeeze_squared_times_as_long`).
The curve is `0.6 sin(x + 0.3) + 0.3 sin(3x + 1.1) + 0.2 tanh(2x)`. For the squeezes 0.5, 2 and 3,
the times 0.01, 0.1 and 0.5 and 201 inputs of `[-3, 3]`: heating the squeezed curve for `t` equals
heating the curve for `s² t` and then squeezing it. Fails if the largest gap is above 1e-9.

**C2, heat backwards on one wave**
(`heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave`,
`two_curves_within_one_after_heat_can_be_any_distance_apart_before_it`). For the frequencies 1 to 6
and the time 0.1: heat turns `exp(k² t) sin(kx + 0.4)` into `sin(kx + 0.4)`, to 1e-9 on 201
inputs of `[-3, 3]`. And the example of the page: `exp(10) sin(10x + π/2)` is 22 026.47 at the
input 0, and after heat for the time 0.1 it is within `1 + 1e-6` of zero at every one of 2 001
inputs of `[-3, 3]`. Fails otherwise.

**C3, undoing heat multiplies an error by `exp(k² t)`.** The curve `sin(x) + 0.5 sin(2x)` on 256
evenly spaced inputs of `[0, 2π)`, heated exactly for the time 0.1 (each wave times its fade).
Add a measurement error of standard deviation 1e-6 to every sample, and undo the heat by
multiplying the Fourier coefficient of each frequency `k` by `exp(k² t)`. Over 200 draws of the
error, the root mean square amplitude of the error at frequency `k` after undoing the heat is
`1e-6 * sqrt(2 / 256) * exp(k² t)` for `k = 1 .. 20`. Fails if one of the 20 is off by more than
15%. Also reported: the smallest cutoff `K` at which the curve rebuilt from the frequencies up to
`K` is wrong by more than 1 somewhere (the first draw). The arithmetic says 11 to 14. Fails
outside that range.

**C4, noise on the points fades every wave measured on them**
(`noise_on_the_points_fades_every_wave_measured_on_them`). 2 000 points drawn uniformly from
`[-2, 2]`, the waves `sin(kx + 0.3)` for `k = 1, 2, 3`, the time 0.2. The sum over the points of
the average of the wave over the noise (by the quadrature) equals `exp(-k² t)` times the sum of
the wave over the clean points. Fails if a gap is above 1e-8.

**C5, Tweedie's formula**
(`log_of_the_bell_sum_has_the_slope_of_the_pull_of_the_ideal_denoiser_over_noise_squared`).
The 8 examples `-2.0, -1.4, -1.1, -0.2, 0.3, 0.9, 1.0, 1.8`, the noise levels 0.1, 0.3, 1 and 3,
201 inputs of `[-3, 3]`. The slope of the log of the bell sum, by a central difference of step
`1e-5 σ` on a log-sum-exp, equals `(D(y) - y) / σ²`. Fails if a gap is above `1e-5 (1 + |value|)`.

**C6, the slope of the ideal denoiser**
(`ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared`,
`ideal_denoiser_on_the_line_keeps_the_order_of_its_inputs`,
`ideal_denoiser_slope_is_at_most_half_the_width_over_the_noise_squared`,
`two_examples_reach_that_slope_at_the_point_half_way`). The setting of C5. (a) The slope of `D`
by a central difference of step `1e-5 σ` equals the weighted spread of the examples over `σ²`:
fails if a gap is above `1e-4 (1 + |value|)`. (b) `D` never goes down on the grid. (c) For 50
random sets of 2 to 10 examples drawn uniformly from `[-2, 2]` (seeds 0 to 49), each with one
noise level drawn log-uniformly from `[0.05, 3]`, the largest slope on 4 001 inputs between the
lowest example minus `3σ` and the highest plus `3σ` is at most
`((highest - lowest) / (2σ))²`: fails if it is ever above by more than 1e-9 in ratio. (d) For
two examples the slope half way is `(gap / (2σ))²` to 1e-6 in ratio, for the gaps 0.5, 1, 2 and
the noise levels 0.1, 0.5, 2.

**C7, two examples: a tanh, and the noise level is a squeeze**
(`ideal_denoiser_of_two_examples_is_a_tanh`,
`lowering_the_noise_squeezes_the_denoiser_of_two_examples_by_the_factor_squared`). Examples at
`-a` and `a` for `a = 0.5, 1, 2`, the noise levels 0.1, 0.5, 2, 201 inputs of `[-3, 3]`.
`D(y) = a tanh(a y / σ²)` to 1e-12, and `D` at the noise `σ / 3` at the input `y` equals `D` at
the noise `σ` at the input `9y`, to 1e-12.

**C8, at low noise the ideal denoiser copies the data set**
(`ideal_denoiser_at_low_noise_returns_the_nearest_example`). 30 examples in the plane drawn from
the standard bell curve (seed 0). For each noise level 0.02, 0.05, 0.1, 0.2, 0.5: 500 noisy
inputs, each an example drawn at random plus noise. The distance from `D(y)` to the example
nearest to `y` is at most `width * 29 * exp(-margin / (2σ²))`, with `margin` the second smallest
squared distance from `y` to an example minus the smallest, and `width` the largest distance from
the nearest example to another. Fails if it is ever above the bound by more than 1e-12.

**C9, only the ratio of the gaps to the noise counts**
(`scaling_the_examples_the_input_and_the_noise_scales_the_ideal_denoiser`). The examples of C8,
100 inputs, the noise level 0.3, the scales 0.25, 3 and -2. `D` of the scaled examples at the
scaled noise and the scaled input equals the scale times `D`. Fails above 1e-10.

**C10, the slope tax of denoising**
(`a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples`). Examples at -1 and 1.
Two families of models with the slope limit `L`: `clip(L y, -1, 1)` and `tanh(L y)`. For
`L = 0.5, 1, 2, 5, 10, 50`, the noise levels 0.2, 0.5, 1 and 50 reaches spaced by equal ratios
from 0.01 to 3: the larger of the two misses at `-reach` and `reach` is at least
`tanh(reach / σ²) - L * reach`. Fails if it is ever below by more than 1e-12.

**C11, the error no denoiser removes, two ways**
(`error_no_denoiser_removes_is_noise_squared_times_the_slope_of_the_ideal_denoiser`). Examples at
-1 and 1, the noise levels 0.1, 0.2, 0.5, 1, 2, 4. The average over the noisy inputs (quadrature
over the noise, both examples) of the weighted spread equals `σ²` times the average of the slope
of `D`. Fails if they differ by more than 1e-8.

## Hypotheses (these can fail; a failure is reported as failed)

**P1, a trained network is far less steep than the ideal denoiser where the data is thin, and
the loss does not charge for it.** Examples at -1 and 1. A network with the two inputs `y` and
`ln σ`, three hidden layers of 128 ReLU units and one output, trained to return the clean point:
the loss is the mean of `(network(x + σ noise, ln σ) - x)²` with the example `x` drawn at random,
`σ` drawn log-uniformly from `[0.05, 4]` and a fresh batch of 4 096 at every step. Adam, rate
0.001, 20 000 steps, seed 0. Slopes of the network are central differences of step 0.01.

- **P1a.** At `σ = 2` the slope of the network at the input 0 is within 30% of the ideal slope
  0.25. Fails outside 0.175 to 0.325.
- **P1b.** At `σ = 0.1` the ideal slope at 0 is 100. The slope of the network at 0 is below 50.
  Fails at 50 or above.
- **P1c.** At `σ = 0.1`: the mean squared gap between the network and the ideal denoiser over
  200 000 noisy inputs drawn as in training is below 0.001, while the largest gap over 1 001
  inputs of `[-0.5, 0.5]` is above 0.2. Fails if either does not hold.

**P2, the ideal denoiser copies its training points; a trained network draws new points on the
line.** Training set: the 64 points `(x, sin(3x))` for 64 evenly spaced `x` from `-π` to `π`.
A network with the three inputs `y_1`, `y_2`, `ln σ`, three hidden layers of 256 ReLU units and
two outputs, trained as in P1 with `σ` log-uniform on `[0.01, 5]`, 30 000 steps, seed 0.
Sampler: 2 000 starting points drawn from the bell curve of standard deviation 5, then 60 noise
levels spaced by equal ratios from 5 down to 0.01, and at each the step
`point + (next σ - σ) * (point - D(point, σ)) / σ`. For every final point: the distance to the
nearest training point, and the distance to the line `(x, sin(3x))`, `x` in `[-π, π]`, on 20 000
points of it.

- **P2a.** With the ideal denoiser as `D`, at least 98% of the samples end within 0.05 of a
  training point. Fails below 98%.
- **P2b.** With the trained network as `D`, the median distance to the nearest training point is
  at least twice that of the ideal denoiser's samples, and the median distance to the line is
  below 0.05. Fails if either does not hold.
- **P2c.** The same with the line `(x, sin(12x))`, again 64 points and the same network and
  training: the median distance of the network's samples to their line is at least 3 times that
  for `sin(3x)`. Fails below 3 times.

**P3, the error against the amount of heat.** The network of P1. For each noise level 0.1, 0.2,
0.5, 1, 2, 4: the loss of the network (200 000 fresh noisy inputs) is at most 1.1 times the
least possible error (the average weighted spread of C11) plus 0.001. Fails if one of the six
is above.

The graphs also show, without a prediction: the least possible error against the noise level next
to the two things a denoiser can do without knowing the data (return the noisy point: error `σ²`;
return the mean of the examples: error 1).
