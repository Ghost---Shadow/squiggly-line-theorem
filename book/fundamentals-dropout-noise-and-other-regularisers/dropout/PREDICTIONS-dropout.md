# Predictions for `dropout.ipynb`

Written before the first run of the notebook. This file is not edited after that run.

Words used below. `p` is the keep probability, `r = 1 − p` the drop rate, `v = r / p` the variance of the
inverted dropout mask, `c_j` the total squared size of feature `j` over the examples. "Gap" means
`|left − right| / |right|`. "Exact" means an average over all `2^d` masks of `d` features.

## Checks of theorems (one per theorem stated on the page)

| Check | Theorem | What is computed | Passes if | Control, which must fail |
|---|---|---|---|---|
| C1 | `dropout_is_weight_decay_for_equal_features` | exact dropout loss against plain loss `+ v c ‖w‖²`, 100 random cases, `d = 8`, columns scaled to one size | largest gap below `1e-10` | columns of unequal size, `c` = their mean: largest gap above `1e-2` |
| C2 | `dropout_adds_a_penalty_over_a_dataset` | exact loss against plain `+ v Σ_j c_j w_j²`, 100 cases, unequal sizes | largest gap below `1e-10` | one mask shared by all features: largest gap above `1e-2` |
| C3 | `dropout_adds_a_penalty` | one example, exact loss against plain `+ v Σ shares²`, 200 cases | largest gap below `1e-10` | masks not scaled up (0 or 1): largest gap above `1e-2` |
| C4 | `variance_of_the_keep_mask` | variance of 2,000,000 sampled masks against `(1 − p) / p`, `p` in 0.1, 0.5, 0.9 | relative error below 0.01 at each `p` | the unscaled Bernoulli variance `p (1 − p)`: relative error above 0.1 at each `p` |
| C5 | `weight_decay_leaves_a_share_of_the_residual` | residual of the exact dropout minimiser when the labels lie along one singular direction of strength `λ`, against `μ / (λ + μ)` of the labels, `μ = v c`, 100 cases | largest gap below `1e-8` | labels along two directions of different strength: smallest gap above `1e-3` |
| C6 | `lifted_model_slope_is_at_most_tilt_times_stretch` | steepest slope of dropout fits (15 points, sines and cosines of frequency 1 to 10, rates 0 to 0.9) against `‖w‖ × L`, `L = sqrt(Σ k²)` | slope at most the bound in every fit | the bound with `L = 1`: broken by at least one fit |

## Hypotheses (claims the page argues or recollects)

- **H1 (PyTorch, the conversion rule).** A linear layer with one output, `nn.MSELoss` (mean) and plain SGD
  on 8 features and 64 examples, full batch. Run A: `nn.Dropout(r)` on the inputs, no weight decay. Run B:
  no dropout, `weight_decay = 2 v m`, where `m` is the mean squared feature value (all columns have the
  same `m`). Prediction: at `r` = 0.2 and 0.5 the averaged weights of run A are within 5% (relative
  Euclidean distance) of the weights of run B. Control: run B with `weight_decay = v m` (the factor 2
  forgotten) is more than 10% away from run A. Counts against it: a distance of 5% or more.
- **H2 (unequal sizes).** With column sizes 1 to 8 (in units of `m`), no single weight decay reproduces the
  exact dropout minimiser: the best single value (searched on a fine grid) leaves the weights more than
  10% away. Dividing each column by its root mean square first brings one value to within `1e-8`.
- **H3 (the best rate).** Ridge-like data: `d = 20` standard normal features, true weights normal with
  variance `1/20`, noise of standard deviation σ. Predicted best drop rate `r* = λ / (n + λ)` with
  `λ = 20 σ²`, for `n` in 40, 160, 640 and σ in 0.5, 2. Passes if the drop rate with the smallest mean
  test error (400 data sets, exact dropout minimiser, grid step 0.005) is within 0.05 of `r*` in all six
  cases, and the best rate falls as `n` grows at each σ.
- **H4 (cross-entropy).** Logistic loss, `d = 10` shares, exact over all 1024 masks, `r = 0.2`, 200
  cases. The second order penalty is `(v / 2) p̂ (1 − p̂) Σ shares²`, with `p̂` the sigmoid of the
  undropped score. Prediction: its median relative error against the exact added loss is below 5% at
  share scale 0.1 and above 20% at share scale 3. Counts against it: either threshold missed.
- **H5 (hidden layer).** A network with one hidden ReLU layer of 16 units, dropout on the hidden units,
  exact over 4000 sampled masks used for both networks. Multiply each hidden unit's output by `k_j` and
  divide its outgoing weight by `k_j`, `k_j` between 0.2 and 5: the dropout loss changes by a gap below
  `1e-10`, the squared length of all weights changes by more than 10%. This is a corollary of C2 and
  so should hold; the control is the squared length.
- **H6 (Fourier features have about the same size).** Sines and cosines of frequency 1 to 10 at `n`
  points uniform on `[−π, π]`. Prediction: median over 200 point sets of the largest column size over the
  smallest is below 1.3 at `n = 200`. `n = 15` and `n = 1000` are reported with no threshold.

One seed for each experiment; the counts of cases are given above.
