# Follow-up predictions for `junk_features.ipynb`

Written on 23 Dec 2026, after the first run (checks C1 to C4, hypotheses P1 to P5) and before
the sections below were written or run. This file is not edited after the run. The first
predictions file, [`PREDICTIONS-junk-features.md`](PREDICTIONS-junk-features.md), is unchanged.

`n` = 50 training points everywhere, numpy on the processor, one seed, new random streams that
do not move the streams of the first run.

## Check of a proved formula

| | Claim | Pass | Control that must fail |
|---|---|---|---|
| C5 | `benign_overfitting`: a signal direction of strength 100 and a noise direction of strength 0.01 of the real features (both of length one), junk of 200 features that is exactly even (`J Jᵀ = c I`), ten values of `c` from 0.001 to 1 000, 500 random new inputs for each. The fit computed by `pinv` gives the answers of the formula of the two terms, fits the labels, has a noise term at most `\|overlap\| / c` and a signal term that changes by at most the fraction `c / 100`. | no violation; gaps below 1e-6 | (a) junk with the noise direction taken out of it: at `c` = 1 the noise term is above the cap for more than 80% of the new inputs. (b) a "noise" vector that is not a direction of one strength: the formula misses the labels by more than 0.001. |
| C6 | The floor in `the_damage_of_fitted_noise_is_at_most_overlap_times_noise_over_the_floor` must be a floor: on the 1 000 kernels of C1, with noise and overlap along the weakest direction, the cap computed with the median strength in place of the smallest. | the damage is above that wrong cap in all 1 000 | (this row is itself a control) |

## Hypotheses

| | Prediction |
|---|---|
| P6 | Gaussian junk is not exactly even: with `D` = 800 and variance `1 / D` the smallest eigenvalue of `J Jᵀ`, averaged over 200 draws, is between 0.50 and 0.65, not 1. |
| P7 | Noise that falls along a strong direction is not removed by junk. One feature of squared length 100, labels equal to the part of unit noise along it, Gaussian junk of total strength 1, `D` in 200, 800, 3200, 200 draws: the fitted slope at new inputs is between 0.95 and 1.05 times the slope without junk. Control: with a feature of squared length 1 the ratio is below 0.8. |
| P8 | Copies are not spare features. 55 Gaussian junk features, each written 58 times (3 190 columns), give the same damage as the 55 (relative gap below 1e-6), and more than 10 times the damage of 3 190 separate ones. 200 draws. |
| P9 | Below the threshold, the fit takes up the share `D / n` of the squared noise: for `D` in 10, 20, 30, 40, over 200 draws, the mean share is within 0.02 of `D / 50`. Control: at `D` = 55 the share is not within 0.02 of `55 / 50`. |
| P10 | In one dimension, smoothing or stopping early works where the exact fit does not. 3 200 random ReLU features divided by `√D`, inputs uniform on `[−1, 1]`, labels `sin(πx)` plus noise of variance 0.25, 200 draws, median over draws of the mean squared (vertical) error against `sin(πx)` at 2 000 new inputs: the exact fit is above 1; ridge regression with penalty 0.01 is below 0.25; gradient descent from zero with step `1 / largest eigenvalue`, stopped after 100 steps, is below 0.4. The answer zero has error about 0.5, so both thresholds ask for more than giving up. |

A check that fails stops the notebook. A hypothesis that fails is reported as failed.
