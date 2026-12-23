# Predictions for the capacity notebook

Written on 23 Dec 2026, before the first run of `capacity.ipynb`. Not edited after it. One seed
throughout; counts of draws are stated with each check.

## Checks of the theorems

Each check names a number, a tolerance and a control that must fail.

| Check | Theorem | Prediction | Control that must fail |
|---|---|---|---|
| C1 | `one_unit_per_turn` | 20,000 random one-hidden-layer ReLU networks with 1 to 8 units: none has more up-and-downs than units. A hand-built network reaches `floor((units + 1) / 2)` for 2 to 8 units (one unit: none), and no random one exceeds that (argued from the count of kinks). | A stack of tent layers (not one hidden layer) with 6 layers, 12 units, has more than 12 up-and-downs. |
| C2 | `tent_layers_zigzag_on_the_grid` | For 1 to 20 layers every grid value equals 0 or 1 as the parity says, difference exactly 0. | The same network on the grid of `3^k` steps does not alternate 0 and 1. |
| C3 | `tent_layers_cover_within_one_over_two_to_the_layers` | 2,000 random points of the unit square, 1 to 12 layers: the nearest input that hits the label is within `1 / 2^layers` (tolerance 1e-12). | A label of 1.5, outside the unit interval, is hit by no input. |
| C4 | `hopfield_recall_equals_ideal_denoiser_for_any_state` | 2,000 draws with stored patterns of one length: recall and ideal denoiser differ by at most 1e-10. | Stored patterns of different lengths: the median difference is above 0.01. |
| C5 | `fitting_everything_needs_one_parameter_per_number`, `too_few_weights_cannot_fit_something` | 20 weights, linear in the weights, 40 random label sets per point count: share fitted exactly is 1 up to 20 points and 0 from 21. | Yes-or-no labels read from the sign of the same model (not the labels themselves): at 30 points the share fitted is above 0.3. |
| C6 | `memorising_needs_one_bit_per_stored_bit` | Threshold units with weights on a grid: the most points with every labelling is at most the bit count. This is forced and is printed as such. | One real weight in `sign(sin(weight × input))` gives all 256 labellings of 8 inputs. |
| C7 | `table_lookup_fits_anything` | One feature for each of 100 inputs fits any labels, error 0. This is forced. | With 99 features some labels are missed by at least 0.5. |
| C8 | `no_flat_boundary_splits_xor`, `one_lifted_feature_splits_xor` | Corners of a square, a flat score with 3 weights: exactly 14 of 16 labellings, the two missing are XOR and its opposite. With the product as a fourth weight: 16 of 16. | The 3-weight score is the control of the 4-weight one. |
| C9 | `softmax_bottleneck` | 30 sizes: the score table of 40 contexts and 30 words has rank at most `hidden_size`. | The table of log probabilities has rank `hidden_size + 1` (below the full rank). |
| C10 | `some_score_table_cannot_be_matched` | 50 contexts: no table of rank `d` comes closer to the identity than `sqrt(50 - d)` (500 random tables per `d`, each fitted by least squares on one side). | With `d = 50` the identity is matched (error below 1e-8). |
| C11 | `anchor_scores_highest_at_itself` | 200 distinct points on a circle, 2 hidden numbers: each point's own score is highest, 200 of 200. | Points of different lengths with the squared-length term left out: fewer than 200. |
| C12 | `gate_adds_slope_only_through_the_spread` | 20,000 random blends of 5 experts: the change never exceeds the limit. | The limit without the gate term is exceeded. |
| C13 | `code_penalty_charges_for_travel`, `code_penalty_is_at_least_zero`, `code_penalty_is_zero_exactly_for_the_code_that_ignores_its_input` | A grid of 401 centres and 400 widths: penalty minus half squared centre is at least -1e-12; the only zero is at centre 0, width 1. | Width 0, with Lean's `log 0 = 0`: the penalty is negative. |

## Hypotheses (argued or recollected, not proved)

- **H1 (Cover's count, recollected).** Weights in a space of dimension 20, a flat score through
  the origin, random points, 400 random labellings per point count. Share separable: at least
  0.99 at 20 points, between 0.4 and 0.6 at 40, at most 0.05 at 60. Every measured share within
  0.08 of the formula. Control: points that lie in a subspace of dimension 10 give a share
  between 0.4 and 0.6 at 20 points.
- **H2 (classical Hopfield capacity, recollected, about 0.138 patterns per unit).** 500 units,
  Hebb weights, started on a stored pattern and run until it stops. Mean overlap with the
  pattern at least 0.97 at 0.10 patterns per unit and at most 0.60 at 0.20.
- **H3 (a softmax memory stores more patterns than units, recollected).** 64 units, 1,000
  stored patterns, start with 6 signs flipped, one update at inverse temperature 50: at least
  99 per cent recalled exactly. Control: at inverse temperature 1, at most 50 per cent.
- **H4 (capacity goes with the number of parameters, recollected).** One-hidden-layer ReLU
  networks of widths 8, 16, 32, 64 on 20 inputs, random yes-or-no labels, full-batch Adam, 4,000
  steps. `n*` is the largest tried point count fitted to 99 per cent. The slope of
  `log n*` against `log parameters` is between 0.8 and 1.2, and `n* / parameters` is between 0.3
  and 4 at every width. Control: labels from a linear rule are fitted at 5 points per parameter.
- **H5 (depth does not help storage, argued).** At about 700 parameters, one hidden layer and
  three hidden layers have `n*` within a factor of 1.5 of each other.
