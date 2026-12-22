# Predictions for the four claims after heat, written before the run

Written on 22 Dec 2026, before `heat_four_claims.ipynb` existed. Not edited after the run.

The model is the sine with a random phase after heat for a time `time`:
`APPLY_HEAT(time, lambda x: amplitude * sin(frequency * x + phase))`. In every run the heat is
done numerically (the average over a bell of variance `2 * time`), never by the formula
`amplitude * fade * sin(...)` that is being checked. `fade = exp(-frequency² * time)`.

Setting of every run unless it says otherwise: amplitude 1, data inputs uniform on `[-3, 3]`,
phases uniform on the circle, one seed.

## Checks of proved statements (a failure means a bug in the code or in the proof)

**C1, the one fact** (`heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude`).
For 5 frequencies from 0.5 to 8, 4 heat times from 0.01 to 1 and 8 phases, the heated sine
equals `amplitude * fade * sin(frequency * x + phase)` on a grid of inputs.
Fails if the largest gap is above 1e-6.

**C2, vanishes inside the faded band**
(`heated_sine_is_within_half_a_wave_of_a_label_in_its_faded_band`). Labels drawn uniformly
inside the faded band. The nearest distance to the heated sine is at most `π / frequency`.
Fails if any measured distance is above `π / frequency` plus the grid error stated in the cell.

**C3, the distance is the label size, give or take the faded amplitude**
(`nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size`).
Labels uniform on `[-1, 1]`, heat time 0.05, 12 frequencies from 0.5 to 16.
Fails if `|nearest distance − |label||` is above `fade` plus the grid error at any data point.

**C4, flat along a fixed fade**
(`average_loss_of_a_heated_sine_is_the_same_wherever_the_fade_is_the_same`). Three pairs
(frequency, time) with `frequency² × time = 0.5`: (1, 0.5), (2, 0.125), (5, 0.02). Squared loss
and absolute loss, labels uniform on `[-1, 1]`, 20,000 data points and 64 evenly spaced phases.
Fails if two average losses differ by more than 5 standard errors of their difference.

**C5, the average squared miss**
(`average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared`,
`more_heat_lowers_the_average_squared_miss_of_a_random_phase_sine`). At 6 data points and 10
heat times from 0 to 2 at frequency 2, the average over 4,096 evenly spaced phases of the
squared miss is `label² + (amplitude × fade)² / 2`.
Fails if the largest gap is above 1e-6, or if the average does not fall from each time to the next.

**C6, warp inside the faded band, and not outside**
(`a_small_warp_fits_a_heated_sine_to_any_target_in_its_faded_band`,
`no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band`). Target
`0.9 × sin(0.7 x + 0.4)`, frequency 6, 200 inputs. For each heat time from 0 to 0.2 build the
warp by a search over the inputs within `π / frequency` of each input.
Fails if, at an input where `|target| ≤ fade`, no input within `π / frequency` (plus the grid
step) has the heated sine at the target's height to 1e-4; or if, at an input where
`|target| > fade`, any input on the whole grid has the heated sine at the target's height.
The share of the 200 inputs that can be fitted must equal the share with `|target| ≤ fade`.

**C7, in proportion**
(`heat_in_proportion_to_the_wavelength_squared_turns_every_sine_into_the_sine_of_one_smaller_amplitude`).
With `time = 0.3 / frequency²` and 6 frequencies from 1 to 32, the heated sine is the sine of
amplitude `exp(-0.3)` = 0.7408. Fails if the largest gap is above 1e-6.

## Hypotheses (these can fail, and a failure is reported as a failure)

**P1. At a fixed heat time the average nearest distance has a lowest point in the frequency,
and then rises to the average label size.** Labels uniform on `[-1, 1]` (average size 0.5),
heat time 0.05, 16 frequencies from 0.25 to 32, 2,000 data points, 16 phases.
Prediction: (a) without heat the average nearest distance falls at every step of the frequency
from 1 on, and is below 0.05 at frequency 32; (b) with heat it is lowest at a frequency between
2 and 6, and (c) at frequency 32 it is within 0.01 of the average label size of the sample
(0.5 up to the sampling error).
P1 fails if any of (a), (b), (c) is false. (c) is implied by the proved bound, (a) and (b) are not.

**P2. The lowest average nearest distance moves to higher frequencies as the heat time
shrinks.** Heat times 0.2, 0.05, 0.0125 (each a quarter of the one before). A rough count
(the distance inside the band falls like `1 / frequency`, the distance to a closing band rises
like `(frequency² × time)²`) gives a lowest point at a frequency that grows like
`time^(-2/5)`, a factor 1.74 for each quartering; if the lowest point sat at a fixed fade the
factor would be 2.
Prediction: the frequency of the lowest average nearest distance, found on a grid of 60
frequencies from 0.25 to 32 with log spacing, grows by a factor between 1.5 and 2.2 from each
time to the next.
P2 fails if either factor is outside `[1.5, 2.2]`.

**P3. With heat in proportion to the wavelength squared the distance vanishes again, for
labels in the smaller band only.** `time = 0.3 / frequency²`, frequencies 1 to 32.
Prediction: for labels uniform in the smaller band `[-0.7408, 0.7408]` the average nearest
distance is at most `π / frequency` at every frequency and below 0.06 at frequency 32; for
labels uniform on `[-1, 1]` it stays above the average distance from a label to the smaller
band, `(1 − 0.7408)² / 2` = 0.0336 (computed for the sample), and is within 0.03 of it at
frequency 32.
P3 fails if either half is false. (The first half is implied by the proved bound; the second
half's "within 0.02" is not.)
