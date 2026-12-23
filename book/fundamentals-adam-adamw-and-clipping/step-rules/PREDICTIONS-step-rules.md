# Predictions for the step rules page

Written on 23 Dec 2026, before any run of `step_rules.ipynb`. Not edited after the first run.

Conventions. float64, CPU. "Memoryless Adam" is `torch.optim.Adam(betas=(0, 0), eps=1e-300)`,
and AdamW the same with `torch.optim.AdamW`, so the checks test a library optimiser against the
Lean statement, not a copy of the formula. Most of these checks confirm an identity that Lean has
already proved: they test that the library and the page speak of the same rule. Each control must
fail, that is, the number named must break the bound or identity.

## One check for every theorem

| theorem | number to compute | pass if | control (must break) |
|---|---|---|---|
| `rounding_changes_the_slope_a_little` | largest slope of the output change over `‖δ‖ L`, 200 weight draws, 2 to 8 bits | at most `1 + 1e-9`; an aligned `δ` reaches 0.999 | the bound without the stretch `L` |
| `rounding_moves_each_output_a_little` | largest output change over `‖δ‖ ‖features‖` | at most `1 + 1e-9`; aligned `δ` reaches 0.999999 | the bound without the feature size |
| `adam_step_is_the_sign_of_the_gradient` | largest `|step - sign|`, 10,000 gradients from 1e-6 to 1e6 | at most 1e-12 | the default `eps=1e-8` with gradients near 1e-10: off by 0.5 or more |
| `adam_step_ignores_the_loss_scale` | largest change of step when the loss is times 1000 | at most 1e-12 | plain gradient descent step changes |
| `adam_moves_every_coordinate_the_same_distance` | largest `||step| - 1|` | at most 1e-12 | a coordinate with zero gradient moves 0 |
| `sign_step_closes_a_gap_by_the_learning_rate` | `|gap - step| - (|gap| - rate)`, 1000 pairs with `rate <= |gap|` | at most 1e-12 | pairs with `rate > |gap|` |
| `adamw_with_no_gradient_after_many_steps` | relative error of `w_100` against `(1 - rate decay)^100 w_0` | at most 1e-12 | Adam with the decay inside: error at least 0.1 |
| `adamw_with_no_gradient_shrinks_every_weight` | spread of `w_new / w` over weights 1e-3 to 1e3 | at most 1e-12 | decay inside Adam: spread at least 0.5 |
| `adamw_shrinks_then_steps` | error against `(1 - rate decay) w - rate sign(g)` | at most 1e-12 (relative to max(1, |w|)) | decay inside Adam differs by at least 1e-3 |
| `adamw_decay_does_not_depend_on_loss_scale` | change of the new weight when the gradient is times 1000 | at most 1e-12 | decay inside Adam changes by at least 0.05 rate |
| `decay_inside_adam_is_rescaled_away` | `||move| / rate - 1|` for decay 1e-4 to 100 | at most 1e-9 | AdamW's move varies with decay by at least 0.1 rate |
| `decay_inside_adam_moves_every_weight_alike` | move of weights 4 and 0.1, no loss gradient | both equal `rate` within 1e-12 | plain descent with a penalty: moves in ratio 40 |
| `scaling_the_loss_inside_adam_is_scaling_the_decay` | `(scale g, decay)` against `(g, decay / scale)` | at most 1e-12 | `(g, decay)` differs somewhere |
| `clipping_caps_the_travel` | travel over cap, 200 random gradient sequences | at most `1 + 1e-12`; aligned gradients reach 0.999999 | unclipped travel goes above the cap |
| `clipped_gradient_is_at_most_the_limit` | largest clipped length over limit, 10,000 gradients, my clip and `clip_grad_norm_` | at most `1 + 1e-12` | unclipped lengths go above 1 |
| `gradient_within_the_limit_is_left_alone` | largest change to a gradient of length at most 0.99 limit | exactly 0 | a longer gradient is changed |
| `confining_the_weights_never_shortens_the_trip` | subspace travel over full travel, 200 problems, orthonormal embedding | at least `1 - 1e-9` | embedding times 10 (lengths not kept): ratio below 1 in at least half |
| `more_weights_never_move_the_fit_away` | bigger travel over smaller travel, 200 problems | at most `1 + 1e-9` | new weights start away from zero: ratio above 1 at least once |

## Hypotheses for the claims the page argues or recollects

- **H1, Adam takes away the clock** (argued). Diagonal quadratic, strengths 100, 1, 0.01, gap 1
  each. Steps until the gap is at most 0.05. Gradient descent with rate 1.9/100, Adam with default
  betas and rate 0.01. Prediction: weakest over strongest at least 100 for descent, at most 3 for Adam.
- **H2, the gain needs coordinates and directions to line up** (argued). The same quadratic turned
  by 10 random rotations. Prediction: Adam's median steps to bring the weakest direction within
  0.05 are at least 3 times the steps without rotation.
- **H3, Adam fits noise sooner** (argued). 64 equally spaced points, features `cos kx / k`,
  `sin kx / k`, k = 1 to 31; labels `cos x + 0.5 sin 2x` plus noise 0.3; 20 noise draws. At the first
  step where the error on the two signal directions is at most 0.1 of the signal, the share of the noise
  in directions k >= 8 already fitted. Prediction: Adam's median share is at least 3 times that of
  gradient descent (rate 1 over the largest strength).
- **H4, with real Adam (default betas, eps 1e-8) the inside and outside forms still differ** (recollected).
  No loss gradient, weights 4 and 0.1, rate 0.01, decay 0.5, 10 steps. Prediction: ratio of the amounts
  lost is between 0.9 and 1.1 inside, between 39 and 41 for AdamW. On a least-squares problem with the loss
  times 1000: AdamW's final weights change by at most 1e-3 (relative), the inside form's by at least 0.05.
- **H5, clipping and Adam** (argued). (a) With memoryless Adam, clipping by the norm changes no step
  (at most 1e-12). (b) With default betas: 10 weights, gradients 1 plus noise, one bad gradient at
  step 50, in a random direction and 1000 times the typical length. Progress along the true direction over steps 51 to 150, over that of the run with
  no spike, median of 20 seeds. Prediction: at most 0.5 unclipped, at least 0.9 when clipped to twice
  the typical length.
- **H6, low-rank training works when the update has low rank** (argued). Linear map 32 to 32, 16
  training inputs, 5 seeds. True update of rank 4: rank-4 factors (Adam) have at most 0.1 of the test
  error of the nearest full fit. True update of rank 32: rank 4 keeps a relative training error of at
  least 0.1. In the first case the rank-4 update is at least as long as the nearest full fit.
- **H7, a stretched lift is hard to round** (argued). Features `cos kx, sin kx` over `sqrt(K)`,
  K = 2 and 32 (all of length 1), 200 random unit weight vectors, 4 bits. Prediction: median output
  damage at K = 32 is at most 2 times that at K = 2; median slope damage at least 5 times.
- **H8, through several layers the error is multiplied by the slopes after it** (argued). Random ReLU
  networks of 4 layers, first layer rounded to 4 bits, 1000 inputs, 20 networks. Output change over
  `‖δ‖ ‖x‖ × product of the later spectral norms` is at most 1, median at most 0.5; without the product
  the bound is broken (control; the later layers have spectral norm 3).
