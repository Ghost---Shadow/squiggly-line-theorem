# Predictions: harm, taken apart

Written on 18 Dec 2026 by the manager session, **before** the notebook
[`../../book/connection-to-double-descent/denoising-with-double-descent/harm_of_a_sample.ipynb`](../../book/connection-to-double-descent/denoising-with-double-descent/harm_of_a_sample.ipynb) exists, and committed before it is run. The page
is [`denoising-with-double-descent.md`](../../book/connection-to-double-descent/denoising-with-double-descent/README.md),
subsection "Other labelled points: harm", and the Lean is the section `Harm` of
[`LabelNoiseScores.lean`](../../book/connection-to-double-descent/double-descent/LabelNoiseScores.lean). The earlier harm
experiment is section 5 of [`../../book/connection-to-double-descent/double-descent/denoising_double_descent.ipynb`](../../book/connection-to-double-descent/double-descent/denoising_double_descent.ipynb).

The author's ask (18 Dec 2026): for "Other labelled points: harm", see if anything can be
formalized in Lean and proved which gives insight.

Each item is a **prediction** (it can fail), a **check of a derived formula** or of a **recalled
identity** (it fails if the formula is wrong for these models), or **by construction** (it cannot
fail and is not evidence). A failed item is reported as failed and is not edited. No number of this
file was computed by a program.

## What was proved, and the reasoning written before the run

- `harm = error on the held-out points with the sample − error without it`. Write `missing` for
  what the model without the sample still misses at each held-out point, and `move` for how far the
  sample moves each prediction. Then harm is the squared move minus twice the overlap of the move
  with what was missing, and a sample helps exactly when more than half of its move lands on what
  was missing (**proved**). Harm reads the move, not the label.
- For a fit that is linear in the labels, `move = weight × surprise`: the sample's weight at each
  held-out point, times its surprise, which is its label minus what the model fitted without it
  predicts at its input (**recalled**: the leave-one-out identity for least squares and for the
  fit of smallest weights). Then harm is a parabola in the surprise, and the sample helps exactly
  when its surprise is between zero and twice the best surprise, `asked / reach`, with
  `reach = sum of weight²` and `asked = sum of weight × missing` (**proved**).
- So a correct sample on a real bump counts as harmful when the bump is narrow next to the model's
  response: the model spreads the sample's height over held-out points where the bump is lower.
  The crossing should be near "the bump is half as wide as the response". The right model
  (513 waves scaled by `1/k`) responds over about the spacing of the training points; the left
  model (9 features) responds over a much wider stretch. So the left model should count a correct
  hard sample as harmful more often.
- A wrong label on smooth ground, where nothing was missing, harms by `reach × shift²`
  (**proved**). Noise of size `σ` on the held-out labels changes the harm by `−2 × sum(move ×
  noise)` (**proved**), a random number of mean zero and standard deviation `2 σ × root(sum of
  move²)` (**derived**). So a wrong label stands out by `|shift| × root(reach) / (2σ)` standard
  deviations: it grows as the root of the number of held-out points within reach.
- At the wall, the model fitted without one sample has 19 points and 20 features: it is just past
  its own wall, and its prediction at the left-out input is wild. So **every** sample is a
  surprise there, wrong label or not, and harm measures little.

## The setting (as in section 5 of the earlier notebook, unless said)

- `N = 20` training inputs uniform on `[-1, 1]`; target `0.8 sin(1.5 π x)`; the truth is the target
  plus a bump `exp(−((x − c) / width)²)` at a centre `c` uniform on `[-0.8, 0.8]`.
- Sample 0 is the **hard sample**: its input is `c + U(−0.02, 0.02)` and its label is correct.
  Sample 1 is the **wrong label**: its label is shifted by `+1` or `−1`. The other 18 are
  ordinary. No noise on the training labels.
- Models, by `features(x, p, decaying)` and `numpy.linalg.lstsq(..., rcond=None)` of the earlier
  notebook: **left** (9 features, height 1), **middle** (20 features, height 1), **right** (513
  features, scaled by `1/k`).
- Held-out points: 1000 inputs uniform on `[-1, 1]` with the truth as label (clean), unless said.
- Harm is the **sum** of squared errors on the held-out points with the sample, minus the sum
  without it (the Lean definition `GET_HARM`; the earlier notebook used the mean, which has the
  same sign).
- 300 data sets per setting, seeds `numpy.random.default_rng([18, 12, 11, setting, data_set])`.

## Items

- **B1 (by construction, not evidence).** For 20 data sets, right model, every sample: the harm
  from two refits equals `sum(move²) − 2 sum(move × missing)` with `move` and `missing` taken from
  the same two refits, within `1e-9`
  (`harm_is_the_squared_move_minus_twice_its_overlap_with_what_was_missing`).
- **R2 (check of a recalled identity).** For 20 data sets and every sample `i`: the prediction at
  the held-out points of the model fitted **with** sample `i`, minus that of the model fitted
  **without** it, equals `weight × surprise`, where `weight` is column `i` of
  `features(held) @ pinv(features(train))` and `surprise = y_i − (the without-model's prediction
  at x_i)`. Largest absolute difference below `1e-6` for the left and for the right model. For the
  middle model the difference is printed with no threshold (the fit at the wall is badly
  conditioned).
- **P3 (prediction).** Bump width 0.08, right model: the hard sample **helps** (harm below zero)
  in at least 80% of the data sets.
- **P4 (prediction).** Bump width 0.01, right model: the hard sample **counts as harmful** (harm
  above zero) in at least 80% of the data sets, although its label is correct.
- **P5 (prediction).** Right model, widths 0.01, 0.02, 0.04, 0.08, 0.16: the share of data sets in
  which the hard sample counts as harmful is at least 0.5 at 0.01, at most 0.2 at 0.08 and at
  0.16, and never rises by more than 0.05 from one width to the next.
- **P6 (prediction).** Width 0.08: the share of data sets in which the hard sample counts as
  harmful is larger for the left model than for the right model.
- **P7 (prediction).** Width 0.08, right model: the wrong label counts as harmful in at least 90%
  of the data sets.
- **P8 (prediction).** The same with only 40 held-out points that carry noise `N(0, 0.2²)`: the
  wrong label counts as harmful in at least 85% of the data sets.
- **D9 (check of a derived formula).** Width 0.08, right model, 40 held-out points, the first 20
  data sets, the wrong label: over 2000 redraws of the noise on the held-out labels, the standard
  deviation of the harm is within 10% of `2 × 0.2 × root(sum of move²)` in every one of the 20
  data sets, and `|mean of the noisy harm − clean harm| <= 0.1 × that standard deviation` in at
  least 18 of the 20.
- **P10 (prediction).** At the wall every sample is a surprise. Width 0.08: the median, over data
  sets and over the 18 ordinary samples, of `|surprise|` is at least 5 times larger for the middle
  model than for the right model.
- **P11 (prediction).** The window decides, sample by sample. Width 0.08, right model, all 20
  samples of all 300 data sets with `reach > 1e-12`: the sign of the harm from two refits agrees
  with "the surprise is strictly between zero and twice `asked / reach`" in at least 99.9% of the
  samples (it is exact up to rounding, given R2;
  `sample_helps_exactly_when_its_surprise_is_between_zero_and_twice_the_best_one`).

Printed with no prediction: for each model at width 0.08, the median `reach`, the median
`|surprise|` and the share counted as harmful, separately for the hard sample, the wrong label and
the ordinary samples; for the right model at each width, the median of `asked / reach` and of the
surprise of the hard sample; the share of data sets in which the wrong label has the **largest**
harm of the 20 samples, for clean held-out points and for 40 noisy ones (the earlier notebook's
"flags the wrong label").
