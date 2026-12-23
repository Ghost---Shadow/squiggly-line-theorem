# Predictions for the page on averages, written before the first run

Notebook: `averaging.ipynb`. This file is not edited after the first run. A check that fails is
reported as failed. One seed of the random number generator for everything, unless a line says
otherwise. CPU only.

Common set-up. Target `sin(3 x) + 0.5 sin(7 x)` on inputs from -1 to 1. 40 training points, label
noise of size 0.3. 200 test points without noise. "Networks" are tanh networks with one hidden
layer of 64 units, trained by full-batch Adam. "Linear model" means linear in its weights: fixed
random ReLU features with a trained readout.

## Checks of theorems (each with a control that must fail)

1. `error_of_the_average_equals_average_error_minus_spread`. 20 networks, equal shares, 200 test
   points. Largest gap between the two sides at most 1e-10. Control: shares that add to 1.5; the
   gap must exceed 0.01 somewhere.
2. `ensemble_error_is_at_most_average_member_error`. Same members. Largest excess of the blend's
   error over the average error at most 1e-12. Control: shares 2 and -1 on two members, over all
   ordered pairs; the excess must exceed 0.01 somewhere.
3. `average_slope_is_at_most_steepest_member`. Largest slope on a grid of 20,001 points. The blend
   of 20 is at most the steepest member (tolerance 1e-9). Control: shares 2 and -1; in at least one
   tenth of the ordered pairs the blend is steeper than both members.
4. `averaging_correlated_samples_stalls_at_the_shared_part`. 200,000 draws, bias 0.2, noise
   variance 1, shared share 0.3, counts 1, 2, 5, 20, 100. Measured mean squared error within 3 per
   cent of the formula at every count. Control: the formula with shared share 0 is off by more than
   20 per cent at count 20.
5. `averaging_weights_is_averaging_lines` and `averaged_weights_error_is_at_most_average_member_error`.
   20 linear models, each fitted to its own resample. Largest gap between the output of the averaged
   weights and the average output at most 1e-9, and the averaged weights' error never above the
   average member error (excess at most 1e-10). Control: the same with the 20 networks; the output of
   the averaged weights differs from the average output by more than 0.1 somewhere.
6. The same two theorems for an exponential moving average. A linear model trained by minibatch
   gradient descent; the moving average (decay 0.99, divided by the total of its shares) predicts the
   share-weighted average of the predictions of the iterates, gap at most 1e-9. Control: without the
   division by the total of the shares, after 50 steps, the gap exceeds 0.01.
7. `two_layer_hill_exactly` and `halfway_to_the_mirror_image_everything_is_lost`. 1,000 random
   pairs of fits of `a * b = 1`, random fractions: largest gap between output and the formula at most
   1e-10; halfway to the mirror image the output is exactly zero. Control: a second end that does
   not fit (product 1.5) breaks the formula by more than 0.01.
8. `weighted_squared_distance_splits_at_the_mean`, `weighted_mean_is_the_best_single_guess`,
   `ideal_denoiser_is_the_best_guess`, `ideal_denoiser_equals_weighted_mean_of_examples`. 300 random
   inputs, 8 examples in the plane, 200 other outputs each: no other output is better (excess of the
   denoiser at most 1e-10), and each loses by the squared distance (gap at most 1e-9). Control: the
   denoiser at three times the noise level loses by more than 0.01 on average.
9. `ideal_denoiser_stays_inside_the_examples`. 3,000 inputs on a line, far outside the data too:
   all outputs between the smallest and largest example. Control: weights not divided by their sum
   leave the interval in more than half of the cases.
10. `ideal_denoiser_at_low_noise_returns_the_nearest_example`. 2,000 random inputs and noise levels
    where one example is nearest: miss divided by the bound at most 1. Control: an input equally near
    two examples (margin zero) stays at least 0.4 of their distance from either, at every noise level.
11. `a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples`. Examples -1 and 1,
    noise 0.2, reach = noise level squared. Random networks and best lines with slope limits 1 to 30:
    worst miss at the two points at least the shortfall. Control: a model steeper than the limit used
    in the formula (the denoiser itself, with limit 1 put into the formula) misses by less than the
    shortfall.
12. `log_loss_is_convex`. 20 score functions, labels 0 and 1: the loss of the average score is never
    above the average loss (excess at most 1e-12). Control: shares 2 and -1 break it by more than 0.01.

## Hypotheses (claims argued or recollected, with thresholds)

- H1 (the ensemble gives back slope, argued). The largest slope of the blend of 20 networks is at
  most 0.9 times the mean largest slope of the members, and its training error is at most the average
  training error of the members.
- H2 (weight averaging works when the copies share a start, argued). Two networks, independent
  starts, against two copies of one network trained 500 steps and then apart, each on its own
  minibatches. The barrier (test error at the midpoint of the weights minus the mean test error of the
  two ends) of the shared-start pair is at most 0.2 times that of the independent pair. Median over 10
  pairs of each kind (10 seeds).
- H3 (a moving average helps a noisy run, recollected). Minibatch training with a large step, moving
  average of the weights with decay 0.99, divided by the total of its shares: test error at the end at
  most 0.8 times that of the last weights. Median over 10 seeds.
- H4 (bias of the starting weights). With decay 0.9999 over 3,000 steps and no division by the total
  of the shares (the average started at the initial weights), the test error is at least twice that of
  the last weights. Median over the same 10 seeds.
- H5 (high noise gives the plain average, argued). The distance from the ideal denoiser to the plain
  average of the examples falls by a factor between 50 and 200 when the noise level goes from 10 to
  100 times the width of the data.
- H6 (an exact denoiser only returns copies, argued). 8 training points in the plane, 500 samples,
  noise level lowered from 10 to 0.002 in 200 steps (each step moves towards the denoiser's output in
  proportion to the fall of the noise). With the ideal denoiser at least 99 per cent of the samples
  end within 0.05 of a training point.
- H7 (a smoother denoiser does not copy, argued). The same with a small trained network as denoiser:
  at most half of the samples end within 0.05 of a training point.
- H8 (more members stop paying, from the measured spread). With the 20 networks, the test error of a
  blend of k members (mean over 200 random subsets) gains at least 3 times as much from 1 to 5
  members as from 5 to 20.
