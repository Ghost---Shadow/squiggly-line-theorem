# Predictions for the symmetries page

Written before any run of `symmetries_of_the_weights.ipynb`. Not edited after the first run.
All runs: float64, CPU, one seed (seed 0). "Network" is inputs (5 numbers, batch of 64), a first
layer of 16 units with bias, a normalisation, tanh, a linear read-out, squared-error loss against
random targets. "The weights that feed the normalisation" are the first layer's weights and bias
(RMSNorm, layer norm), the weights alone (batch norm, whose bias cancels), or the direction
vectors (weight normalisation).

## Checks of the theorems

| # | theorem | number computed | passes if | control, which must fail the same test |
|---|---|---|---|---|
| C1 | `gradient_through_rms_norm_is_at_right_angles_to_weights`, `gradient_is_at_right_angles_to_the_weights` | largest cosine (absolute) between gradient and weights, 100 random settings, for RMSNorm, layer norm, batch norm (all with epsilon 0) and weight normalisation | at most 1e-10 | no normalisation, and RMSNorm with epsilon 1: median cosine above 1e-3 |
| C2 | `loss_through_rms_norm_is_scale_invariant`, `rms_norm_forgets_the_scale` | largest relative change of the loss under scales 0.01, 0.1, 10, 100 | at most 1e-10 for the same four | no normalisation: change above 1e-2. RMSNorm under scale -1: output changes by more than 0.1 |
| C3 | `root_mean_square_after_rms_norm_equals_one`, `root_mean_square_written_out` | gap of the root mean square from 1 after RMSNorm; gap between length over root of count and root of mean of squares; 1000 random vectors | both at most 1e-12 | before RMSNorm the median gap from 1 is above 0.1; the mean of absolute values differs from the root mean square by more than 1e-2 |
| C4 | `step_at_right_angles_lengthens_the_weights` | relative gap between the growth of squared length and learning rate squared times squared gradient, each of 300 steps, learning rate 0.1, RMSNorm network | at most 1e-6 at every step | no normalisation: gap above 0.5 at some step |
| C5 | `gradient_descent_never_shortens_the_weights` | smallest change of length in one step, 300 steps at learning rates 0.01, 0.1, 1, 10 | not below -1e-12 | no normalisation: length falls at some step |
| C6 | `rescaling_is_a_change_of_step_size` | gap between the two steps, linear model, 100 random settings | at most 1e-12 | step with learning rate over scale (not scale squared): gap above 1e-3 |
| C7 | `pre_norm_leaves_the_skip_path_alone`, `pre_norm_branch_ignores_the_stream_size` | gap between the two sides, 1000 random streams and positive scales | at most 1e-12 | post-norm: what the block adds changes by more than 0.1 (median) |
| C8 | `post_norm_resets_the_size` | gap of the output's root mean square from 1 | at most 1e-12 | pre-norm output: median gap above 0.1 |
| C9 | `balance_after_step` | relative gap between the two sides, 1000 random cases | at most 1e-12 | weight decay 0.1 added to the step: median gap above 1e-3 |
| C10 | `balanced_stays_balanced`, `balanced_layers_have_the_same_size` | largest gap between the two sizes over 200 steps from weights of equal size (both signs) | at most 1e-12 | from 3 and 1: gap stays above 0.5 |
| C11 | `shuffling_hidden_units_gives_the_same_function` | largest change of output, 100 random shuffles | at most 1e-12 | shuffling only the incoming weights: change above 0.1 |

## Hypotheses (claims the page argues or recollects)

Training runs for H1 to H3: one input, 32 hidden units, RMSNorm, tanh, linear read-out; 256
points of `sin(3 x)` plus noise of size 0.3; batches of 16; plain gradient descent; weight decay
only on the weights that feed the normalisation. "Angle" is the angle between those weights
before and after one step, summarised as the root of the mean of squares over a window.

- **H1 (rest angle).** With weight decay, the angle over the last 1000 of 6000 steps is within
  25% of `atan( sqrt(p (2 - p)) / (1 - p) )`, where `p` is learning rate times decay, for the six
  settings (0.05, 0.02), (0.1, 0.01), (0.2, 0.005), (0.1, 0.04), (0.2, 0.02), (0.4, 0.01).
- **H2 (only the product matters).** Within each group of equal product the angles differ by at
  most a factor 1.25. Control: the mean angle of the group with four times the product is between
  1.5 and 2.5 times that of the other group.
- **H3 (no decay, the steps turn less).** With no decay and learning rate 0.2, the angle over the
  last 500 steps is at most half that over the first 500, and the weights end longer than they
  start.
- **H4 (Adam turns as one over length, gradient descent as one over length squared).** On the
  network of C1, multiplying the invariant weights by 10 multiplies the angle of the first step
  by between 0.09 and 0.11 for Adam and between 0.009 and 0.011 for gradient descent.
- **H5 (Adam can shorten a normalised layer).** In 300 Adam steps (learning rate 0.01) on the
  RMSNorm network of C4, the length of the invariant weights falls on at least one step.
- **H6 (decay shrinks imbalance).** With decay `d` added to both steps of the two-weight model,
  the imbalance is multiplied by `(1 - rate d)^2 - rate^2 error^2`, within 1e-12 relative on 1000
  random cases.
- **H7 (match units before averaging).** For a trained network of 32 units, the average of its
  weights with a shuffled copy of itself has at least 5 times the squared error of the network.
  Control: the average with an unshuffled copy has the same error.
- **H8 (epsilon breaks the symmetry for tiny weights).** For RMSNorm with epsilon 1e-5, scaling
  the weights by 10 changes the loss by at most 1e-3 relative, and scaling them by 1e-3 changes it
  by at least 1e-2 relative.

A check or hypothesis that fails is reported as failed. No threshold changes after a run.
