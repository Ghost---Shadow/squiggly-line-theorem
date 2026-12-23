# Predictions for the page "How steep a network can be, and what that slope costs"

Written on 23 Dec 2026, before any run of `network_slope.ipynb`. This file is not edited after the
first run. A check that fails is reported as failed. One seed (0) throughout.

Words used below. The **slope limit** of a map is its Lipschitz constant. The **size** of a matrix is
its spectral norm, the largest singular value. "Violation" means left side minus right side of an
inequality, so it must be at most the tolerance.

## Checks of theorems, each with a control that must fail

| # | Theorem | Number to compute | Tolerance | Control that must fail |
|---|---|---|---|---|
| 1 | `vertical_error_of_network_is_at_most_stretch_times_nearest_distance` | largest of vertical error minus √(1+P²) × nearest distance, over 30 random one-input ReLU networks and 20 data points each; P is the product of the sizes | 1e-6 | claim P = 0 (vertical ≤ nearest): violated at one point or more |
| 2 | `network_slope_is_at_most_product_of_layer_slopes` | largest measured ratio of output distance to input distance over the product of layer slopes, random networks of depth 1 to 6 | ratio ≤ 1 + 1e-9 | identity weights with activation 2·ReLU, product still claimed 1: ratio above 1 |
| 3 | `relu_slope_is_at_most_one` | largest ratio over 100,000 pairs of numbers | ≤ 1 + 1e-12 | 2·ReLU: ratio above 1 |
| 4 | `layer_slope_is_at_most_weight_size` | largest ratio over the size, with a pair aligned to the top singular vector, activation tanh | ratio ≤ 1 + 1e-9 | activation 3·tanh: ratio above 1 |
| 5 | `backpropagation_runs_the_layers_in_reverse` | largest entry of (BA)ᵀ − AᵀBᵀ | 1e-12 | BᵀAᵀ on square matrices: largest entry above 0.1 |
| 6 | `gradient_coming_back_is_at_most_the_same_product` | largest of ‖(BA)ᵀ‖ / (‖B‖ ‖A‖) over 500 pairs | ≤ 1 + 1e-12 | the root mean square singular value in place of ‖·‖: ratio above 1 for some pair |
| 7 | `flipping_a_classifier_needs_a_move_of_score_over_slope` | on trained digit classifiers, attack radius found minus certified radius (margin over slope), every correctly read test image | at least −1e-6 | a linear classifier with half its true slope claimed: certificate above the attack radius on some image |
| 8 | `worst_small_nudge_moves_the_score_by_size_times_summed_weights` | error of predicted score change, d = 1 to 4096 | 1e-9 relative | the all-plus nudge instead of the sign nudge: error above 1% |
| 9 | `no_nudge_moves_the_score_by_more` | largest score change over the bound, all 4096 corners of the box for d = 12 | ≤ 1 + 1e-12 | a nudge of size 1.05 × the limit: ratio above 1 |
| 10 | `larger_score_has_larger_share` | disagreements between the order of shares and the order of scores, 10,000 pairs | 0 | scores divided by a negative temperature: disagreements above 0 |
| 11 | `temperature_never_changes_the_ranking` | top answer changed on any digit test image, T from 0.1 to 10 | 0 | a different temperature for each answer: some top answer changes |
| 12 | `average_score_rises_as_temperature_falls_cross_multiplied` | lower side minus higher side over higher side, 2,000 random draws | 1e-12 | swap lower and higher: violated |
| 13 | `colder_sampler_picks_better_on_average` | largest fall of the average score along a rising grid of β, 500 score vectors | 1e-12 | the average of a second, different quality in place of the score that is sampled: falls somewhere |
| 14 | `cold_softmax_picks_the_top_score` | miss minus (n−1)·exp(−gap/T), 2,000 draws | 1e-12 | drop the factor (n−1), all other scores tied at gap below: violated |
| 15 | `normalised_layer_size_is_at_most_one`, `normalised_layer_size_equals_one` | size after division, 200 random matrices | \|size − 1\| ≤ 1e-10 | the zero matrix: size 0, not 1 |
| 16 | `critic_of_slope_one_reports_at_most_the_distance` | total gap over total distance, random slope-one critics | ≤ 1 + 1e-12 | a critic of slope two: ratio above 1 |
| 17 | `distance_field_slope_is_at_most_one` | largest ratio of change of the field to distance moved, 20,000 pairs near a sine | ≤ 1 + 1e-4 (the field is computed on a polyline) | the signed height y − f(x) as the field: ratio above 1 |
| 18 | `snapping_moves_output_at_most_slope_times_distance` | output change over K × distance to the entry | ≤ 1 + 1e-12 | claim half of K: ratio above 1 |
| 19 | `nearest_entry_is_the_gentlest_snap` | output change at the nearest entry over K × distance to any other entry | ≤ 1 + 1e-12 | snap to the farthest entry: ratio above 1 for some pair |

## The by-hand example

Weights: first layer diag(3, 1), ReLU, readout (0.8, −0.6), no bias. At the input (1, 1): score 1.8,
slope bound 3, certified radius 0.6, true distance to a flip 1.8/√6.12 = 0.7276 (tolerance 1e-4).
Dividing the first layer by 3, or the score by T = 2, leaves the certified radius at 0.6 (tolerance
1e-12).

## Hypotheses (claims the page only argues or recollects)

Data: the 8×8 digits set of scikit-learn, pixels scaled to [0, 1], 1,000 images to train, 300 to
validate, 497 to test. Network: 64, 128, 128, 10 with ReLU, Adam, 200 epochs, batch 64. Three
trainings: plain; weight decay (AdamW, decay 0.1); spectral normalisation (every weight matrix divided
by its size at every step, the logits multiplied by a fixed 10). Certified radius of an image: the
smallest over the other answers j of (score_y − score_j) / (slope of that difference), where the slope
is the size of the difference of the two readout rows times the sizes of the earlier layers. Attack
radius: the smallest ball in which projected gradient ascent finds another top answer (bisection).

- **H1.** In the plain network the certificate is far below what an attack finds: the median of attack
  radius over certified radius is at least 3.
- **H2.** Spectral normalisation raises the median certified radius at least 5 times over plain, with a
  test accuracy at most 5 points lower.
- **H3.** Weight decay raises the median certified radius at least 2 times over plain.
- **H4.** For the plain network, a temperature fitted on the validation images is above 1, lowers the
  test cross-entropy by at least 20%, and leaves every certified radius unchanged (tolerance 1e-9
  relative).
- **H5.** The entropy of the softmax never rises as β = 1/T rises from 0 (500 random score vectors,
  tolerance 1e-12).
- **H6.** A random network is far less steep than the product of its layers: at depth 6 the median of
  the largest measured ratio over the product is below 0.2.
