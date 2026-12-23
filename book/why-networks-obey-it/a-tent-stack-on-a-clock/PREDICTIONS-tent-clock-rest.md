# Predictions for the questions of Section 15 marked "not yet", and a hard case of the wrong-label finder

Written on 23 Dec 2026, before the notebook `tent_clock_rest.ipynb` was run. It is not edited
after the run. A check or hypothesis that fails is reported as failed, and no threshold is changed.

The model is the one of `tent_clock_questions.ipynb`: a clock of 257 places, waves in two
phases made orthonormal over the clock, amplitudes `1 / f`, one trained linear layer. Seed 0.
The clean target is `√257 × (1, −0.8, 0.6, −0.4, 0.2)` on the first five waves (its root mean
square over the clock is 1.48).

## B. Batch size

40 waves (frequencies 1 to 20), 128 places drawn once, noise 0.5 on the labels. The loss is the
mean squared error over the batch, the batch is drawn with replacement at every step, no decay.
The learning rate is a tenth of the largest stable rate of full-batch descent. After the gap of
the mean has closed, the excess of the training loss over the least squares loss is averaged over
the last half of the steps, 20 runs for each batch size 1, 8, 32.

- **B1.** excess(1) / excess(8) is between 6 and 10, and excess(8) / excess(32) is between 3 and 5.
- **B2.** The largest learning rate (on a grid of factors of 2^(1/4)) at which the training loss
  after 2 000 steps is below its start in all of 20 runs is at least 2 times smaller at batch 1
  than at full batch.

## G. Delayed generalisation

80 waves (frequencies 1 to 40), 40 places, noise 0, decay 0.001, full-batch descent on the sum
of squared errors plus decay, at half the largest stable rate. Two starts: all weights zero, and
weights drawn from a bell curve of standard deviation 20. `t_train` is the first step at which the
training error (mean square) is under 1% of the mean square of the labels. `t_test` is the first
step from which the error over the whole clock stays within 1.1 times its value at the end of the
run (the exact value of the fixed point of the descent). 100 draws of the places, medians.

- **G1.** From the large start `t_test / t_train` is at least 20.
- **G2.** From the zero start `t_test / t_train` is at most 5.

## O. Adam against gradient descent

The whole clock, the five waves of the frequencies 1 to 5 in the first phase, every target weight
2, no noise, start zero. Steps until the weight of a wave is within 1% of its target and stays
there.

- **O1.** Gradient descent (at half the largest stable rate) needs at least 15 times as many steps
  for frequency 5 as for frequency 1.
- **O2.** Adam (rate 0.01, the default betas) needs at most 2 times as many steps for frequency 5
  as for frequency 1.

## L. Cross-entropy against squared error

The task turned into two classes: the sign of the clean target at a place. 40 waves, 128 places,
each label flipped with chance 0.1. A linear layer on the waves trained by (a) the squared error
on labels −1 and 1 and (b) the logistic loss (cross-entropy of two classes), each with its own
best decay from a grid of 9 values from 1e-4 to 1 chosen on the accuracy over the clock. 100
draws, mean accuracy on the clock against the clean sign.

- **L1.** The two mean accuracies differ by at most 0.03.

## N. The noise part with more places

40 waves, no decay, least squares; places drawn with replacement from the clock, `n` = 64, 128,
256, 512, 1024, 2048; noise variance 1. The noise part is the mean over the clock of the variance
of the prediction, computed exactly from the drawn places. 200 draws, medians.

- **N1.** `n × noise part / 40` is between 0.9 and 1.15 for every `n` from 512 up (the noise part
  falls like `1 / n`).
- **N2 (a check of `one_more_training_place_never_raises_the_noise_part`).** Over 200 draws, adding
  one place never raises the noise part by more than 1e-12 of it.

## W. The wrong-label finder on a hard case

The setting of Q1b (128 places, 13 wrong labels, floor 0.01, noise 0.1, 200 draws), with the
precision of the first 13.

- **W1.** Errors of ±0.3 (three times the noise), target in the waves: the median precision is at
  least 0.6.
- **W2.** Errors of ±0.3, and a target with a part the 40 waves do not contain (the waves of the
  columns 61 and 91, root mean square 0.3 over the clock): the median precision is at most 0.4.
- **W3.** Errors of ±3 and the same missing part: the median precision is at least 0.9.

Reported with no prediction: errors of ±0.2 and ±0.5, and missing parts of root mean square 0.1.
