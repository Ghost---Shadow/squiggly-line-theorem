# Predictions for the follow-up runs of "Two labels, one input"

Date: 23 Dec 2026. Written before any of these runs; not edited afterwards. The notebook is
`contradicting_labels_followup.ipynb`. One seed for every trained network. A failed prediction is reported as
failed with its number.

## F1. Why the score at the contradicted input swings (plain gradient descent, cross-entropy)

The reading to be tested: the step is too large for the curvature of the loss (the "edge of stability" of
Cohen and others, 2021). The network, data, seed and loss are those of the run of Section 5 (13 points, rate
0.01, 20 000 steps). "Swing" is the largest minus the smallest score at the doubled input over the last 2 000
steps. "Sharpness" is the largest eigenvalue of the second derivative of the summed loss by the weights, found
by power iteration every 500 steps.

- **F1a.** At rate 0.01 the median of rate × sharpness over steps 10 000 to 20 000 is between 1.4 and 2.6.
- **F1b.** At rate 0.00125 (an eighth), run for the same 20 000 steps, the swing over the last 2 000 steps is
  less than a tenth of the swing at rate 0.01.
- **F1c.** At rate 0.00125 the loss of the two contradicting points alone, at step 20 000, is within 0.001 of
  `2 log 2`, so those two reach their floor.
- **F1d.** At rate 0.01 the loss of the two contradicting points alone, averaged over the last 2 000 steps, is
  more than 0.001 above `2 log 2`.

## F2. The reading of the failed prediction about the weights of the waves

The reading: the weight norm begins to grow with the shrinking gap only once the slope the pair needs
(`1 / gap`) passes the slope the rest of the curve already has. Test: 33 waves, smallest weights, the data of
Section 6 with the background labels `sin(k x)` for `k` in 1, 3, 6 (the pair's labels `sin(k × 0.3)` and that
plus 1). `S0` is the largest slope of the smallest fit to the background and the left copy alone, `N0` its weight
norm. The onset gap is the largest gap on a grid of 60 gaps, evenly spaced in the logarithm from 0.3 to 0.001,
from which on downwards the fit of both copies has norm at least `1.5 × N0`.

- **F2.** For each of the three `k`, `1 / (onset gap)` is within a factor 3 of `S0`.

## F3. The reading of the failed prediction about the gap at which weight decay gives up

The reading: the network gives up when the weights that fitting both labels would cost more weight decay than
the fit saves. Then a stronger decay gives up at a larger gap. Network and data of Section 6, weight decay
`1e-4`, `1e-3`, `1e-2`, gaps 0.03, 0.01, 0.006, 0.003, 0.002, 0.001, 5 000 Adam steps as before. "Gives up at a
gap": the two outputs differ by less than 0.5.

- **F3a.** The largest gap at which the network gives up is not smaller for a larger decay, and is strictly
  larger at `1e-2` than at `1e-4` (a decay that never gives up on the grid counts as gap 0).
- **F3b.** The alternative that 5 000 steps were too few: at decay `1e-3` and gap 0.003, with 20 000 steps, the
  network still gives up.

## F4. Naming the wrong label by counting flags

Data and rule of P13 (40 inputs, 5 planted near copies, noise 0.05, slope limit 3, tolerance 0.15, 200 draws).
For each planted pair, call wrong the label that is in more flagged pairs; a tie counts as not named.

- **F4.** The wrong label is named in at least 90% of the 1 000 planted pairs.

## F5. Choosing the slope limit and the tolerance without knowing the truth

The noise level is estimated from the data alone: with the inputs sorted, take the differences of neighbouring
labels; the estimate is the median of their absolute values divided by `0.6745 × √2` (a difference-based
estimator). The slope limit is the largest slope of a fit by waves to all 45 points, the number of waves chosen
from 3, 5, 7, 9, 11, 13 by five-fold cross-validation on the absolute error. The tolerance is three times the
noise estimate. The same 200 draws as F4.

- **F5a.** The median noise estimate is between 0.035 and 0.1 (the truth is 0.05).
- **F5b.** The median chosen slope limit is between 2 and 6 (the truth is 3).
- **F5c.** With these two chosen values the count of F4 still names the wrong label in at least 90% of pairs.

## F6. A stronger weight decay, and early stopping, against merging

Data of P12 (10 inputs, each with a copy a gap away, 30 draws of the inputs, 200 of the noise, 60 waves).
Ridge strengths `1e-3, 1e-2, 1e-1, 1, 10`; early stopping as gradient descent from zero on half the summed
squared loss with step `1 / (largest singular value)²`, stopped after `10, 100, 1 000, 10 000, 100 000` steps.
For each treatment the best strength or step count is chosen **with hindsight** on the clean test error, which
favours the treatment; merging gets no such choice.

- **F6a.** At gaps 0.003 and 0.0003 the best ridge strength gives a median error within a factor 2 of merging.
- **F6b.** At gaps 0.003 and 0.0003 the best step count gives a median error within a factor 2 of merging.

## F7. More than one input dimension, and more than two classes

- **F7a** (checks `cross_entropy_of_many_classes_is_least_at_the_share_of_each_class`, cannot fail once the
  optimiser arrives): a softmax over three scores trained on one input with 3, 2 and 1 labels of the three
  classes gives probabilities within 0.001 of 1/2, 1/3, 1/6.
- **F7b.** Inputs in 5 dimensions, 40 random ReLU features to 2 to 80, least squares with the smallest weights,
  labels `sin(3 x₁) + x₂` plus noise 0.3, 30 draws of the inputs and noise. With 20 inputs each given twice the
  median test error peaks at a feature count within 2 of 20, and not of 40. With each second copy moved a
  distance 0.001 away, the peak is within 4 of 40.
