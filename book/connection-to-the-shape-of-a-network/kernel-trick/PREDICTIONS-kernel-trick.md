# Predictions for the page "Squiggly below, flat above: the kernel trick"

Written before any run of `kernel_trick.ipynb`. This file is not edited after the first run.
All runs are float64 on the CPU. "Fails as it should" means the control shows the difference
stated for it.

## Checks of the theorems the page states

| # | Theorem(s) | What is computed | Pass if | Control, which must fail |
|---|---|---|---|---|
| By hand | the example | points -1, 0, 1 with labels 1, 0, 1, lift (1, x, x²): coefficients, f(2), ridge fit at penalty 1 | coefficients (0.5, -1, 0.5), f(2) = 4, ridge fit 0.25 + 0.5 z², each to 1e-12 | the same coefficients with the kernel 1 + xz miss the label at 0 by more than 0.1 |
| C1 | `vertical_error_of_lifted_model_is_at_most_stretch_times_nearest_distance` | 500 random one-wave models and data points; vertical error against stretch × nearest distance | no case with vertical > stretch × nearest × (1 + 1e-6) | without the factor (vertical ≤ nearest) is broken in at least 10% of cases |
| C2 | `same_kernel_gives_same_predictions` | two models of different width with the same kernel and test row, gradient descent from zero, 300 steps | largest difference of the test answers below 1e-9 | one feature of the second model scaled by 1.5: difference above 1e-3 |
| C3 | `lifted_model_slope_is_at_most_tilt_times_stretch`, `fourier_lift_stretches_at_most_by_its_frequency` | 200 random one-wave models: largest slope on a fine grid over a full period | slope ≤ size × frequency × (1 + 1e-9), and at least 0.999 of it; lift distance ≤ frequency × gap | the bound size × frequency / 2 is broken in every case |
| C4 | `lifted_model_is_flat_model_after_the_lift`, `flat_model_of_a_blend_is_the_blend`, `point_is_on_the_line_exactly_when_its_lift_is_on_the_plane`, `squiggly_boundary_is_a_flat_boundary_upstairs` | 1000 random blends and points, one random lift | blend difference below 1e-10; on the line and on the plane agree in every case; same boundary | a plane with a squared term added upstairs breaks the blend by more than 1e-2 |
| C5 | `kernel_trick` | 200 random starts, coefficients and new inputs, 200 ReLU features, 12 data points | relative difference below 1e-9 | a weight change with a part outside the span of the data: difference above 1e-2 in the median |
| C6 | `gradient_descent_stays_in_the_directions_of_the_features`, `training_stays_in_the_directions_of_the_features` | 12 points, 40 features, 2000 steps, squared loss and logistic loss: share of the move outside the span | share below 1e-9 for both losses | Adam on the same problem: share above 1e-2 |
| C7 | `lift_kernel_is_symmetric`, `lift_kernel_over_all_pairs_is_a_squared_length`, `lift_kernel_over_all_pairs_is_at_least_zero` | 200 random data sets of 15 points | symmetry to 1e-12; sum equals squared length to 1e-8 relative; smallest eigenvalue ≥ -1e-9 × largest | the box "kernel" 1 if the inputs are closer than 1, else 0, has a smallest eigenvalue below -0.1 on some data set |
| C8 | `travel_depends_on_the_kernel_only` | 200 problems, 12 points, 40 features: length of the least-squares move against sqrt(r·K⁻¹r) | relative difference below 1e-8 | the formula with the diagonal of K only is off by more than 10% in the median |
| C9 | `gradient_step_changes_residual_by_the_kernel` | 100 steps of gradient descent against r ← r − rate·K r | difference below 1e-10 | the same recursion with the kernel of the first 20 features only is off by more than 1e-2 |
| C10 | `weight_decay_leaves_a_share_of_the_residual`, `weight_decay_fit_is_a_resting_point`, `weight_decay_is_spare_parameters` | residual along one pattern of the kernel, 40 penalties, the minimiser of the penalised squared error solved directly | left-over share equals penalty / (strength + penalty) to 1e-9; new-input answer equals the formula to 1e-9 | labels that are not along one pattern: the share formula is off by more than 1e-2 |
| C11 | `too_few_weights_cannot_fit_something`, `any_function_is_flat_in_some_lift` | 5 fixed features, random labels on 3 to 12 points; and the lift made of the fitted function itself | largest miss below 1e-8 at up to 5 points and above 0.05 in the median at 6 or more; the one-feature lift fits to 1e-12 | on 8 points the 5 fixed features (median miss) do not fit: the same check run as if 8 ≤ 5 fails |

## Hypotheses (claims the page argues or recollects)

One hidden layer of ReLU units, one input, 8 training points, full-batch gradient descent on
the squared error for 2000 steps with rate 1 / (largest strength of the tangent kernel at the
start). "Gap" is the root mean square difference, on 101 test inputs, between the trained
network and its linearisation at the start trained the same way. Widths 16, 64, 256, 1024,
4096; median of 5 seeds.

- **H1, a wide network is close to its tangent kernel.** With output scaled by 1/sqrt(width),
  gap(4096) / gap(16) ≤ 0.2, and the relative change of the tangent kernel on the training
  points also falls by a factor of at least 5. Control: with output scaled by 1/width the
  gap ratio stays above 0.5.
- **H2, the kernel fit and the feature fit are the same ridge regression.** For labels that are
  not along one pattern, ridge regression on 500 features and kernel ridge regression give the
  same test answers to 1e-8. Control: a kernel penalty twice as large differs by more than 1e-3.
- **H3, leave-one-out for free.** The error at a left-out point is c_i / (G⁻¹)_ii with
  G = K + penalty. It equals refitting without the point to 1e-8. Control: the training
  residual penalty × c_i differs by more than 10% in the median.
- **H4, leave-one-out picks a good kernel width and penalty.** 40 noisy points of a smooth
  curve, Gaussian kernel, a grid of widths and penalties, 50 draws: the test error of the
  pick by leave-one-out is at most 1.5 times the best on the grid, in the median. Control:
  the pick by training error is at least 2 times the best in the median.

## Stop rule

One run. A failed check is reported as failed. A rerun with a changed design needs a
follow-up predictions file written first.
