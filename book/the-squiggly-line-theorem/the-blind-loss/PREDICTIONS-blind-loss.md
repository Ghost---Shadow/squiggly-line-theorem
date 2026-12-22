# Predictions for `the_blind_loss.ipynb`, written before the new checks were run

Written on 22 December 2026, before any new cell was executed. The older checks of the notebook
(flat against jagged, the spread of their losses, the coin flips, the sine marginals, the PyTorch
widths) had been run before; they are kept unchanged and are not re-predicted here. This file is
not edited after the first run.

All averages are over random starting weights. "Draws" means independent starting weights. The
random seed is fixed, one seed for the whole run.

## One check for every theorem

### C1. `expected_squared_error_at_start_is_same_at_two_widths`

One input, 0.5. `outer_scale` 2. Network A: width 2, outer weights plus or minus 1 (a coin),
hidden unit `relu(w * input + b)` with standard normal `w`, `b` (mean square 0.625). Network B:
width 1024, Gaussian outer weights of mean square 2/1024, hidden unit
`sqrt(1.25) * sin(w * input + b)` with `b` uniform on the circle (mean square 0.625).
1,000,000 draws each.

- Prediction: for labels 0, 0.5 and -1 the two mean squared errors differ by less than 0.04.
- Beside it (not a theorem): the two mean *absolute* errors at label 0 differ by more than 0.03.
- Control that must fail: B with hidden mean square 0.5 (amplitude 1) differs from A in squared
  error by more than 0.2.

### C2. `expected_squared_error_at_start_has_no_width`

ReLU hidden units as A above, Gaussian outer weights, widths 1, 2, 4, 16, 64, 256, 1024,
1,000,000 draws each.

- Prediction: mean squared error within 0.04 of `label^2 + 1.25` for every width and labels 0,
  0.5, -1.
- Control that must fail: add an output bias uniform on `[-1/sqrt(width), 1/sqrt(width)]`. At
  width 1 the error then misses the formula by more than 0.25.

### C3. `output_mean_is_zero_and_mean_square_has_no_width`

Same networks, three outer weight laws: Gaussian, uniform, coin, each with mean square
2/width.

- Prediction: |mean output| < 0.01 and |mean square output - 1.25| < 0.03 at every width and law.
- Control 1 that must fail: weight mean square 2 (not divided by width). Mean square at width 1024
  is more than 100 times that at width 1.
- Control 2 that must fail: weights with mean `0.6 * sqrt(2/width)` and the same mean square
  2/width. At width 1024 the mean square is more than 10 times 1.25 and the mean output is more
  than 0.5.

### C4. `learning_claim_fails_for_random_phase_sines`

`sin(frequency * input + phase)`, phase uniform, frequencies 1, 2, 4, 8, 16, 32, 64. 20 data
points, inputs uniform on [0, 1], labels uniform on [-1, 1]. 2,000 phases per frequency.

- Prediction: every frequency's mean squared error is within 4 standard errors of the exact
  `mean(label^2) + 1/2`.
- Beside it: the mean vertical error changes by less than 0.02 across frequencies, and the mean
  nearest distance at frequency 64 is less than 0.25 of that at frequency 1.

### C5. `shared_marginals_never_start_closer` (and its hypothesis)

Control for C4 that must fail: the same sines with the phase fixed at 0 (marginals then depend on
the frequency). The squared error then differs across frequencies by more than 0.05.

### C6. `equal_marginals_give_equal_expected_loss`

Flat against jagged, uniform on [-1, 1]. 20 data sets of 50 points (inputs uniform on [0, 1],
labels uniform on [-1, 1]), 100,000 draws. Losses of the residual: squared, absolute, Huber
(threshold 0.5), log cosh.

- Prediction: the two averages differ by less than 0.005 for every data set and loss.
- Also (not covered by the theorem, argued): binary cross-entropy of `sigmoid(output)` against
  labels 0 or 1 differs by less than 0.005.
- Control 1 that must fail: jagged uniform on [-0.5, 0.5]. Its squared error differs from the flat
  model's by more than 0.2.
- Control 2 that must fail: a cost reading two inputs, |output(first) - output(second)|. Flat and
  jagged differ by more than 0.6.

### C7. `expected_loss_at_a_point_is_an_average_over_the_marginal`

Model `input * u`, `u` uniform on [-1, 1]; its marginal at an input is uniform on
[-|input|, |input|]. Label 0.3, inputs 0.25, 0.5, 0.75, 1. 1,000,000 draws against numerical
integration over the marginal. Losses: squared, absolute, log cosh.

- Prediction: average over draws within 0.004 of the integral over the marginal at that input.
- Control that must fail: integrating against the marginal at input `1.25 - input` misses by more
  than 0.03 for squared and absolute loss.

## Hypotheses about what the page only argues

Inputs: points on the unit circle, `(cos t, sin t)`, 64 equally spaced. Targets `sin(t)`
("smooth") and `sin(12 t)` ("rough"). All networks have no bias in the ReLU case and a mean
squared output of 1 at every input at the start (He scale). Sine networks:
`sqrt(2/width) * sum c_j sin(frequency * (w_j . x) + b_j)`, width 256, `b` uniform.

### H1. At step zero, very different structures have the same expected loss

ReLU (hidden layers, width): (1,4), (1,64), (1,1024), (4,16), (4,256), (8,64); sine with
frequency 1 and 12. 4,000 draws each.

- H1a: every structure's mean squared error is within 0.075 of 1.5, both targets.
- H1b: the mean absolute error is *not* the same: largest minus smallest over structures is more
  than 0.05.
- H1c: the two sine networks, which have the same marginals, differ in absolute error by less than
  0.03, while the mean |d output / d t| of the frequency 12 one is more than 5 times that of the
  frequency 1 one.
- Control that must fail: unscaled standard normal weights. Mean squared error at (4,256) is more
  than 100 times that at (1,4).

### H2. The loss starts to see structure with the first step

Full-batch gradient descent, learning rate 0.05, 512 draws. Sine networks train the outer weights
`c` only. ReLU networks (1,16), (1,1024), (4,16), (4,128), (8,64) train all layers, in the form
where each layer's sum is multiplied by `sqrt(2 / width)`. Steps 0, 1, 10, 100, 1000.

- H2a: at step 0 every structure is within 0.15 of 1.5.
- H2b: smooth target, one step: the sine of frequency 1 lowers its mean loss more than 3 times as
  much as the sine of frequency 12, and the difference of the two drops is more than 5 standard
  errors.
- H2c: smooth target, step 100: loss of frequency 1 is below half the loss of frequency 12.
- H2d: rough target, step 1000: loss of frequency 12 is below half the loss of frequency 1.
- H2e: by step 100 the ReLU structures no longer agree: largest minus smallest mean loss is more
  than 0.1 for the smooth target.

## A derivation checked by the kept PyTorch setting

### H3. The last-layer bias adds `1 / (3 * width)`

PyTorch default initialisation, one input, one hidden layer. 4,000 networks per width 4, 16, 64,
256, 1024.

- Prediction: mean of (error with the last bias) minus (error with it set to zero) is within 4
  standard errors of `1 / (3 * width)` at every width; without the bias the mean is within 4
  standard errors of `1/3 + 2/27`.
- Control that must fail: at width 4 the same difference is *not* within 4 standard errors of 0.
