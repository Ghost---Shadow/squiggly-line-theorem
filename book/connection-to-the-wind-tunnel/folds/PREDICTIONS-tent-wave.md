# Predictions for the tent wave

Written on 23 Dec 2026, before any run. This file is not edited after the first run.
The statements are those of [`TentWave.lean`](TentWave.lean). The run is the section "The tent wave" of
[`folds.ipynb`](folds.ipynb). CPU, NumPy, float64, no training, seed 8.

## Set up

- `W(x) = 2 |x - round(x)|` is the tent wave. `T(x) = 2 max(x, 0) - 4 max(x - 1/2, 0)` is the tent layer and
  `T^L` is `L` of them in a row.
- Inputs are multiples of `1/4096` (or of `1/2^14`), so that the arithmetic is exact and a tolerance of `0`
  means equality of floats.
- A check passes only if the number is within its tolerance. Its control must come out as stated, and so must fail
  the claim of the check.
- Evidence, not proof: each check samples finitely many inputs.

## Checks

| # | Theorem | Number that must come out | Tolerance | Control that must fail |
|---|---|---|---|---|
| 1 | `tent_wave_ignores_a_whole_number_shift` | largest `\|W(x + k) - W(x)\|` over inputs in [-8, 8] and whole `k` in [-50, 50] is 0 | 0 | a shift of 1/2, not a whole number: largest gap 1 |
| 2 | `tent_wave_repeats_every_whole_number` | largest `\|W(x + 1) - W(x)\|` over [-64, 64] is 0 | 0 | period 1/2: largest gap 1 |
| 3 | `tent_wave_is_even` | largest `\|W(-x) - W(x)\|` over [-8, 8] is 0 | 0 | the wave shifted by 1/4 is not even: largest gap 1 |
| 4 | `tent_wave_near_zero` | largest `\|W(x) - 2\|x\|\|` over `\|x\| <= 1/2` is 0 | 0 | `1/2 < \|x\| <= 3/2`: largest gap 2 |
| 5 | `tent_wave_is_the_tent_on_the_unit_interval` | largest `\|W(x) - T(x)\|` over [0, 1] is 0 | 0 | inputs in [-1, 2]: largest gap 2 |
| 6 | `tent_layers_are_the_tent_wave_at_a_scaled_input` | largest `\|T^(n+1)(x) - W(2^n x)\|` over [0, 1], for `n` = 0 to 11, is 0 | 0 | (a) scale `2^(n+1)`: largest gap 1 for every `n`; (b) inputs in [-1, 0) and (1, 2]: largest gap 2 for `n` = 0 and 1 for `n` >= 1 |
| 7 | `tent_wave_has_slope_at_most_two` | largest difference quotient, over neighbouring grid points and 100000 random pairs, is 2 | at most 2 + 1e-9, and at least 2 - 1e-9 | the limit 1.9 is exceeded |
| 8 | `shifted_tent_wave_covers_the_unit_interval_within_half_a_period` | over 200 random shifts, inputs and labels in [0, 1], the largest distance from the input to the nearest input where the shifted wave has the label is 1/2; the wave there gives the label | distance at most 1/2 + 1e-12 and at least 1/2 - 1e-12; label gap at most 1e-12 | reach 0.49 is not enough; a label of 1.1 is never taken (smallest gap 0.1) |
| 9 | `tent_wave_profile_is_continuous` | largest step of the profile over a circle step `h = 2^-j`, `j` = 2 to 12, across the seam too, is `2h` | 0 | a sawtooth profile (`x` mod 1) has a largest step of `1 - h` for each `h` |
| 10 | `random_tent_wave_is_the_tent_wave_shifted` | largest `\|T((x + s) mod 1) - W(x + s)\|` (the profile on the circle, written as the tent on [0, 1)) over shifts `s` in [-20, 20] is 0 | 0 | a wave of frequency 2 on the circle: largest gap 1 |
| 11 | `the_tent_wave_meets_the_conditions_of_the_theorem` | (cover) the largest distance of check 8, over phases, at most 1/2; (slope) the largest quotient over 200 draws at most 2; (same distribution) with 4096 equally spaced shifts and 50 random real inputs, the largest distance between the empirical distribution of the output and the uniform one on [0, 1] is 0 | cover 1e-12, slope 1e-9, distribution at most 2/4096 | a shift uniform on [0, 1/2) only: the distributions at inputs 0 and 1/4 differ by 0.5 (within 1e-3) |
| 12 | `tent_layers_are_the_tent_wave_squeezed` | largest `\|T^(n+1)(x) - T((2^n x + 0) mod 1)\|` over [0, 1], `n` = 0 to 11, is 0 | 0 | the draw with shift 1/4 instead of 0: largest gap 1/2 for every `n` |
| 13 | `tent_layers_fit_any_target_after_a_small_warp` | for `L` = 1 to 12, targets sine `1/2 + sin(2 pi x)/2`, ramp `x`, bump `exp(-((x - 1/2)/0.15)^2)` and constant 1, at 2001 inputs: a warp exists inside [0, 1], the largest smallest warp is at most `1/2^L`, and the network gives the target at the warped input | warp at most `1/2^L + 1e-12`; target gap at most 1e-9 | (a) constant target 1 with budget `0.99/2^L` fails, because its largest smallest warp is exactly `1/2^L` (within 1e-12); (b) a target of value 1.2, outside [0, 1], has no warp (smallest gap 0.2) |

The smallest warp is found by running the network on its breakpoints `k/2^L`, solving each straight piece for the
target value, and taking the solution nearest to the input.

## One hypothesis that could go either way

**H1.** For the sine, the ramp and the bump the bound is not loose by a factor of two: at every `L` from 1 to 12 the
largest smallest warp is above `1/2^(L+1)`. No theorem says this. If one `L` of one target is at or below
`1/2^(L+1)`, H1 has failed.
