# Predictions for "Signals through depth"

Written 22 December 2026, before any of these checks was run. This file is not edited after the first
run. Seeds: the notebook fixes them. "Fails" below means the control must break the statement.

Earlier checks of the notebook (ReLU slopes at width 512, sigmoid stacks, plates, fold) had been run
before this file was written. Their verdicts are not predictions; they are kept and rerun.

## The theorems

| check | what is computed | prediction and tolerance | control that must fail |
|---|---|---|---|
| T1 `gradient_comes_back_through_the_same_plates` (with `plate_acts_the_same_forwards_and_backwards`) | 300 random stacks of 8 projections in R^6: forward reading against the reading with the plates reversed | gap at most 1e-12 | same order disagrees by more than 1e-3; a ReLU stack read back through transposed weights without the forward switches disagrees by more than 1% (relative) |
| T2 `sigmoid_layers_shrink_differences` (with the two one-sigmoid theorems) | largest finite-difference slope of 1 to 10 stacked sigmoids; output gap over input gap for 100 000 random pairs | at most `(1/4)^n` (factor 1 + 1e-6); one sigmoid reaches 0.25 within 1e-6 | a sigmoid with weight 8 in each layer breaks `(1/4)^n` at every depth |
| T3 `gain_below_one_dies`, `plates_vanish` | size after layers that are orthogonal matrices times `gain` (gain 0.5, 0.9, 0.99, up to 300 layers); light through plates at a fixed turn 0.1, 0.3, 1.0 | every size at most `exp(-n (1 - gain))` | a matrix whose eigenvalues are 0.9 but which also shears, `[[0.9,1],[0,0.9]]`, goes above the bound; plates turned by pi (cos < 0) leave light above `exp(-2 n)` |
| T4 `bypass_plates_blow_up` | 200 lights, 0 to 40 bypass plates on one axis | length at least `2^n` times the first overlap | without the bypass the length is below that bound from 10 plates on, for every light with overlap above 0.01 |
| T5 `amplified_plates_lose_nothing` | 200 random stacks of 1 to 60 axes in R^8, each less than a right angle from the last | distance of the output from the last axis at most 1e-10 | without amplifiers the output length after 60 plates is below 0.5 in every stack; with one axis flipped (turn above a right angle) the distance from the last axis is above 1 |
| T6 `fold_splits_the_squared_size_in_two`, `fold_keeps_half_of_a_symmetric_signal`, `he_gain` | identity on 10^6 numbers; kept share for normal, uniform, coin and Laplace signals (2 million draws each); mean squared output of a ReLU unit over 20 000 weight draws, inputs 10 to 1000 | identity within 1e-12 relative; share 0.5 within 0.005; unit gain 1 within 0.05 at variance `2/n` | a leaky fold (leak 0.3) breaks the identity; the shifted signal `x + 1` keeps more than 0.55; variance `1/n` gives gain 0.5 within 0.05; with one weight shared by all inputs the squared output is not 1 (inputs all equal to 1: expected `n`) |
| T7 `gain_above_one_blows_up` | orthogonal layers times 1.01, 1.1, 1.5, up to 100 layers | size at least `1 + n (gain - 1)` | a tanh network with weight gain 1.5 (width 512, 100 layers): its size stays below `1 + n/2` from layer 10 on |
| T8 `plate_never_lengthens_the_light` | 100 000 random axes and lights in R^5 | length ratio at most 1 + 1e-12 | an axis of length 2 gives a ratio above 1.5 |
| T9 `leaky_relu_slope_is_at_most_one`, `..._at_least_its_leak`, `leaky_relu_always_rises` | 200 000 random pairs, leak 0.01, 0.1, 0.5, 1 | gap ratio within [leak, 1] (1e-9) | leak 1.5 gives ratios above 1; leak -0.2 gives falling pairs; leak 0 (plain ReLU) merges some pairs exactly |
| T10 the three `normalised_layer_...` theorems | 500 random matrices divided by the largest singular value | size 1 within 1e-10; stretch of 1000 random vectors at most 1 | dividing by the largest eigenvalue magnitude instead gives size above 1 in most matrices (more than 90%); the zero matrix has size 0, not 1 |
| T11 `sweep_slope_is_at_most_the_discount`, `repeated_sweeps_pull_every_guess_to_one_answer` | 200 random chains of 2 to 50 states, discounts 0.5, 0.9, 0.99, up to 100 sweeps | gap at most `discount^n` times the first gap (plus 1e-12 for rounding) | rows that add up to 1.3 break the bound |
| T12 `pooling_never_steepens` | 2000 random pairs of functions `a tanh(b x + c)` with `a`, `b` positive | largest sampled slope of the maximum at most the larger of the two limits | the sum of the two breaks that limit in at least half the pairs |

## Claims the page argues or recollects, measured

**Networks against depth.** Width 512, 100 layers, one batch of 64 normal inputs, weight variance
`gain^2 c / width` with `c = 2` for ReLU and `c = 1` for tanh, gains 0.8, 0.9, 1, 1.1, 1.3, 1.5, 20
draws of the weights each. Size is the root mean square of the layer's output. The gradient is that of
a random read-out with respect to the output of each layer. "Slope" is the least squares slope of the
mean log size against the layer, over layers 30 to 100.

- **N1 (ReLU).** Forward slope is `log(gain) - 5/(4 width)` within 0.005, and backward size per layer
  has slope `log(gain)` within 0.008, at all six gains. Control: the slope at another gain (off by
  0.1) is rejected by the same tolerance.
- **N2 (tanh, below).** At gains 0.8 and 0.9 forward and backward slopes are `log(gain)` within 0.01.
- **N3 (tanh, above).** At gains 1.1, 1.3, 1.5 the forward size at layer 100 is within 10% of
  `sqrt(q*)`, where `q* = gain^2 E[tanh(sqrt(q*) z)^2]` (computed by quadrature). So the forward signal
  does **not** blow up. The backward slope is `log(sqrt(chi))` with
  `chi = gain^2 E[(1 - tanh^2(sqrt(q*) z))^2]`, within 0.01 or 20% of it, whichever is larger.
- **N4 (tanh, at gain 1).** The log of the forward size against the log of the layer (20 to 100) has
  slope -0.5 within 0.12. The gradient at the input divided by that at the output is within a factor
  1.5 of the value of the mean field recursion `q_(l+1) = gain^2 E[tanh(sqrt(q_l) z)^2]`, `q_1` the
  variance of the first layer's sum.

**The drift of the size at gain one.** ReLU, one input, 50 layers, widths 64, 128, 256, 512, 400 draws
of the weights each.

- **D1.** The mean of the squared size after 50 layers, over draws, is 1 (times the starting squared
  size) within 4 standard errors.
- **D2.** The mean of the log of the size is `-5 * 50 / (4 width)` within 25%. So a typical network is
  below 1 although the average is 1. Control: the value 0 is farther than 4 standard errors from the
  measured mean at every width.

**Symmetry of the signal** (argued on the page for a random first layer).

- **S1.** For the fixed all-positive input `(1, ..., 1)` of length 100 and 100 000 draws of one unit's
  normal weights, the kept share of the squared weighted sum is 0.5 within 0.01. Control: with weights
  of mean 0.1 and standard deviation 1 the share is above 0.6.

**The best action** (recollected on the page).

- **B1.** 200 random decision processes (3 actions): the sweep that takes the best action brings two
  value tables closer by at least the factor `discount` every time. Control: for two tables that differ by one constant everywhere, the
  factor `discount / 2` is broken in every process.

**Weighted sigmoid stacks** (argued).

- **W1.** For weights 2, 4 and 8 in every layer, the largest slope of an `n` layer stack is at most
  `(w/4)^n`.

**Training** (one seed: one draw of the data, one of the weights). Data: 2000 inputs in R^32, ten
classes given by a random teacher network with one hidden layer. Networks: width 128, hidden depth 5,
20, 50, 100, ReLU and tanh, gains 0.5, 0.9, 1, 1.1, 2, plain gradient descent, 1500 steps on batches
of 128, learning rates 0.0003, 0.001, 0.003, 0.01, 0.03, 0.1, 0.3. A setting **trains** when its best
learning rate (same grid for all) ends with a training accuracy of at least 0.9 times that of the
depth 5, gain 1 network of the same activation.

- **R1.** At depth 100, gain 1 trains, for ReLU and for tanh.
- **R2.** At depth 100, gains 0.5 and 2 do not train, for either.
- **R3.** At depth 100, ReLU does not train at gains 0.9 and 1.1; tanh does not train at 0.9 and does
  train at 1.1.
- **R4.** At depth 5, gains 0.9, 1 and 1.1 all train, for both.
