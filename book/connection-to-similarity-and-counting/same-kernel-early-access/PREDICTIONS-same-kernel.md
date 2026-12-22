# Predictions for `same_kernel.ipynb`

Written before the first run. This file is not edited after it. A failed check is reported as failed.

Notation. Model A has features `Phi_A(x)` and weights `w`; its output is `Phi_A(x) · w`. The
kernel on the training set is `K = Phi Phi^T`. The test row at `x` is `Phi Phi_A(x)`.
All runs are float64 numpy, one seed, unless said otherwise. "Gap" means the largest
absolute difference of two models' outputs.

Model pairs with the same kernel: (R) the features of A turned by a random rotation;
(M) a model with more features whose features are A's times a random matrix with
orthonormal columns. Model A is a sum of waves with 25 weights on 12 training points.

## Checks, one for each theorem (tolerance, then the control that must fail)

- **C1 `gradient_step_moves_a_prediction_through_the_kernel`.** 200 random weight vectors: one
  step taken by `torch.optim.SGD` on the loss `||y - Phi w||^2 / 2` changes each test answer by
  `learning_rate × test_row · residual` within `1e-10`. Control: the same with weight decay 0.1
  must differ by more than `1e-4`.
- **C2 `gradient_step_changes_residual_by_the_kernel` and `same_kernel_gives_same_training_path`.**
  2000 steps: training errors of A, R and M agree within `1e-10` at every step, and one step
  matches `r - learning_rate K r` within `1e-10`. Control: a model with a different kernel parts
  by more than `1e-3`.
- **C3 `same_kernel_gives_same_predictions`.** 2000 steps, 200 new inputs: the gaps A to R and A
  to M stay below `1e-10` at every step. Controls, each must exceed `1e-3`: (i) features changed
  a little so the kernel differs, (ii) the same training kernel but a different test row, (iii)
  the same kernel and rows but a different answer at the test point at the start, (iv) a
  different learning rate (checked at step 10).
- **C4 `same_kernel_gives_same_final_answer`.** The fits from the formula agree within `1e-9` for
  A, R, M, and each passes through the labels within `1e-8`. Control: with a different test row,
  the answers differ by more than `1e-3`. A second reading of the hypotheses: a model C with the
  same test rows and a different training kernel, given A's `kernel_inverse`, must give the same
  answers within `1e-9` (the theorem has no same-kernel hypothesis) but its "fit" must miss the
  labels by more than `1e-3`.
- **C5 `same_kernel_gives_same_travel`.** Travels of A, R, M agree within a relative `1e-10`.
  Control: a different kernel differs by a relative `1e-3` or more.
- **C6 `same_kernel_gives_same_fitted_curve`.** On a grid of 1000 inputs the fitted curves of A,
  R, M agree within `1e-9`. Control: a different start curve with the same start errors (a start
  that is zero at the training points and not elsewhere) must differ by more than `1e-3`.
- **C7 `same_kernel_gives_same_slope_limit_and_nearest_distance`.** The steepest slope of the
  sampled fitted curve and the nearest distances from 20 new data points agree within `1e-8`; the
  vertical errors are reported beside them. Control: a different kernel differs by more than `1e-3`.
- **C8 `inverses_of_nearly_equal_kernels_differ_by_gap_over_floors`.** 2000 random pairs of
  symmetric positive matrices: observed / bound at most `1 + 1e-9`. An aligned case meets the
  bound within a relative `1e-9`. Control: the bound without the factor `1 / other_floor` must be
  broken in some draw.
- **C9 `nearly_same_kernel_gives_nearly_same_correction`.** 2000 draws with random test rows:
  observed / bound at most `1 + 1e-9`. Control: the bound without its second term must be broken.
- **C10 `nearly_same_kernel_gives_nearly_same_fitted_curve`.** 500 pairs of feature models, 100
  new inputs each: never above the bound (`1 + 1e-9`). The two one-point examples of the page
  give differences 0.0909 (bound 0.309) and 9.0909 (bound 9.0909) within `1e-4`. Control: the
  bound without the second term is broken by the near-threshold example.

## Hypotheses (not proved; thresholds)

- **H0 Descent reaches the fit.** After enough steps with `learning_rate = 1 / largest strength`,
  training from zero is within `1e-8` of the fit formula.
- **H1 In proportion to the kernel gap.** One model, its kernel moved by `t × E` (E positive,
  unit norm), rows fixed: the log-log slope of the largest prediction difference against `t` is
  `1.00 ± 0.05` for `t / floor` in `[1e-6, 1e-2]`, and below `0.2` for `t / floor` in `[1e2, 1e4]`.
  With the features themselves moved by `t × Delta` (kernel and rows both change) the slope
  against the measured kernel gap is `1.00 ± 0.05` for small `t`.
- **H2 The threshold amplifies.** 20 training points, random features, `p` of them, each
  feature matrix moved by a relative `1e-6`: the median (100 draws) difference of the fits at new
  inputs, divided by the relative change of the features, is at least 10 times larger at
  `p = 20` than at `p = 100`.
- **H3 The bound is loose for random changes.** In the draws of H2 at `p = 40`, the median of
  observed / bound is below `0.1`.
- **H4 The optimiser matters.** Rotated features, so the same kernel. With Adam the gap exceeds
  `1e-3` within 500 steps. With momentum 0.9, with weight decay 0.1 from zero, and with
  minibatches taken in the same order, the gap stays below `1e-9`.
- **H5 Networks trained in every layer (one seed).** 14 ReLU networks (widths 16 to 1024, depths
  1 and 3) on one regression task. Over all pairs, the rank correlation (Spearman) between
  `1 - CKA` of the last hidden layer on new inputs and the root-mean-square difference of the
  outputs on new inputs is at least `0.5`.
