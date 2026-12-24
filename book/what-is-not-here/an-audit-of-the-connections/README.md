# An audit of the connections

> **Why it matters.** A connection that only sounds alike is weaker than one with a proof. This page
> sorts the links by their kind.
>
> **Where it fits.** An aside that checks the pages on connections. It is not a step of the argument.

Written on 8 Dec 2026, as item K5 of
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md). The first pass sorted the pages of
that date, and its tables list 48. On 24 Dec 2026 the parts whose names start with "connection to"
held 95 pages, and the tables listed 37 of them. The other 58 were sorted on 24 Dec 2026 by a second
pass, from the pages' own status tables, contributions and named Lean statements, and not by the first
auditor. They are in the tables headed "Second pass". With them the tables list 106 pages: 57 proved,
9 proved weakly, 4 measured, 30 tools only, and 6 analogies or not connections (**measured**, by
counting table rows). The README lists about forty
ideas that the squiggly line "connects to", and this folder holds sixteen more pages. The author
asked why the squiggly line seems to connect to everything. Part of the answer is that not every
connection is of the same kind. This page sorts them.

## The classes

- **proved:** a Lean statement that has the other idea's own objects in it **and** one of the
  squiggly line's own measures: a slope limit, a nearest distance or reach, a squeeze, the
  travel, or the tent folds.
- **measured:** a notebook result with a prediction written before the run, which could have
  come out the other way.
- **tools only:** there is a Lean theorem about the other idea in a simplified model, but its
  statement has none of the squiggly line's measures in it. The page shares methods with the
  book (kernels, lengths of weights). It is a true statement and it is **not evidence for the
  conjecture**.
- **analogy:** shared words or pictures, with no theorem and no measurement.

**How it was done, and its limit.** A helper listed the Lean statements each page names and
looked for the measures in the statements (hypotheses and conclusion, not the comments). The
session that wrote this page read the table and did not re-read every statement. A row marked
proved says that the measure is **in** the statement, not that the statement is deep: for many
rows it is one slope limit of the other idea's layer. In the first pass, the connections where one statement holds
both a nearest distance and a slope are few: the dimpled manifold, the same kernel, signed
distance functions, the kernel trick, radial basis functions and the network slope.

**The second pass, 24 Dec 2026.** A script listed the Lean statements each page names and marked
those with a word for a measure; the statements in doubt were read. A page is put by its statements,
as in the first pass, so a measured page whose statements have no measure is under "Tools only". The
table "Measured" holds the pages with a prediction and a result but no Lean statement of their own.
Where a short page has the same statements as a longer page sorted earlier, it has that page's class.

**The test for a new connection** (from the proposal): name a result that would have been false
without the squiggly line's tools, or a measurement they predicted before it was made.

## Proved

| page | the other idea | a statement that joins them | the measure in it |
|---|---|---|---|
| [`connection-to-double-descent/double-descent/README.md`](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) | double descent | `travel_along_a_direction_equals_residual_over_root_of_strength` | travel; also measured |
| [`lottery-ticket.md`](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) | lottery tickets and pruning | `pruning_moves_the_fit_farther` | travel |
| [`dimpled-manifold.md`](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md) | adversarial examples, the dimpled manifold | `nearest_distance_of_dimpled_model_is_between_two_bounds` | nearest distance and slope |
| [`flat-minima.md`](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) | flat minima | `rescaled_model_travels_farther_by_scale` | travel |
| [`connection-to-similarity-and-counting/same-kernel/README.md`](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) | the platonic representation hypothesis | `same_kernel_gives_same_slope_limit_and_nearest_distance` | slope and nearest distance |
| [`skip-and-norm.md`](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | skip connections and normalisation | `depth_does_not_blow_up_the_slope` | slope |
| [`code-length.md`](../../connection-to-the-shape-of-a-network/code-length/README.md) | compression and code length | `folds_throw_away_at_most_one_bit_each` | travel and the tent folds |
| [`gan-game.md`](../../connection-to-regularisation-losses-and-games/gan-game/README.md) | the GAN game | `critic_of_slope_one_reports_at_most_the_distance` | slope |
| [`signed-distance.md`](../../connection-to-the-shape-of-a-network/signed-distance/README.md) | signed distance functions | `nearest_distance_equals_distance_field_at_the_data` | nearest distance and slope |
| [`kernel-trick.md`](../../connection-to-the-shape-of-a-network/kernel-trick/README.md) | the kernel trick | `vertical_error_of_lifted_model_is_at_most_stretch_times_nearest_distance` | nearest distance and slope |
| [`fourier-lift.md`](../../connection-to-the-shape-of-a-network/fourier-lift/README.md) | Fourier features | `wave_slope_is_at_most_size_times_frequency` | slope |
| [`fundamentals-convolution/convolution/README.md`](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md) | convolution | `stride_is_squeezing` | squeeze and slope |
| [`connection-to-similarity-and-counting/neighbours/README.md`](../../connection-to-similarity-and-counting/nearness-in-use/README.md) | nearest neighbours, k-means, contrastive learning | `nearest_neighbour_error_is_at_most_slope_times_distance` | slope and distance |
| [`connection-to-ensembles-and-diffusion/mixing/README.md`](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | graph networks, diffusion schedules, guidance | `averaged_model_is_no_steeper` | slope |
| [`connection-to-similarity-and-counting/counting/README.md`](../../connection-to-similarity-and-counting/counting-six-fingers/README.md) | why image models miscount | `sharp_count_costs_slope` | slope |
| [`radial-basis.md`](../../connection-to-the-shape-of-a-network/radial-basis/README.md) | radial basis functions | `bump_is_the_unit_bump_squeezed` | squeeze, nearest distance and slope |
| [`network-slope.md`](../../connection-to-the-shape-of-a-network/network-slope/README.md) | adversarial examples and temperature | `vertical_error_of_network_is_at_most_stretch_times_nearest_distance` | nearest distance and slope |
| [`averaging.md`](../../connection-to-ensembles-and-diffusion/averaging/README.md) | ensembles and diffusion | `average_slope_is_at_most_steepest_member` | slope |
| [`step-rules.md`](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md) | Adam, clipping, low-rank training | `confining_the_weights_never_shortens_the_trip` | travel and slope |
| [`egg-carton.md`](../../connection-to-egg-cartons/the-egg-carton/README.md) | the egg carton | `squeezed_egg_carton_covers_its_band_within_a_shorter_reach` | squeeze, reach, slope; also measured |
| [`egg-carton-transformer.md`](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | attention scores | `sinusoidal_score_is_an_egg_carton` | squeeze, reach, slope; measured, two predictions failed |
| [`../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md`](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md) | the egg carton in many inputs | `squeezing_divides_the_reach_and_keeps_the_share` | squeeze and reach |
| [`../../connection-to-double-descent/amplification/README.md`](../../connection-to-double-descent/amplification/README.md) | amplification and distillation | `distilled_step_used_many_times_stays_within_the_error_sum` | slope and the tent folds; measured, two predictions failed |
| [`../../connection-to-heat-and-smoothing/heat-equation/README.md`](../../connection-to-heat-and-smoothing/heat-equation/README.md) | the heat equation | `toasted_sandwich` | nearest distance and slope; also measured |
| [`../../connection-to-transformers/long-context-positions/README.md`](../../connection-to-transformers/long-context-positions/README.md) | stretched positions for long context | `fast_clock_covers_its_band_within_the_trained_length` | reach and slope; no notebook |
| [`../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md`](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md) | steps, ReLU, leaky ReLU, sine | `step_network_makes_at_most_one_squiggle_per_unit`, `wave_squiggles_are_paid_for_by_the_frequency` | squiggles (crossings of a level) per number; measured, one seed |

### Second pass, 24 Dec 2026

| page | the other idea | a statement that joins them | the measure in it |
|---|---|---|---|
| [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md) | two labels at one input | `two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover` | slope; also measured |
| [Denoising a dataset with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md) | finding wrong labels | `two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right` | slope |
| [Double descent](../../connection-to-double-descent/double-descent/README.md) | double descent, the course page | `travel_along_a_direction_equals_residual_over_root_of_strength` | travel; also measured |
| [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) | double descent on a surface | `with_heights_one_over_j_plus_k_every_term_has_nearly_the_same_slope` | slope; also measured |
| [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) | ensembles and the ideal denoiser | `average_slope_is_at_most_steepest_member` | slope, as on the short page on averaging |
| [Mixing: graphs, noise schedules and guidance](../../connection-to-ensembles-and-diffusion/mixing/README.md) | graph networks, diffusion schedules, guidance | `averaged_model_is_no_steeper` | slope |
| [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) | parity and tent layers | `the_tent_stack_is_squeezed_between_two_bounds` | tent folds and nearest distance |
| [Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md) | gated layers | `sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer` | slope and nearest distance; a prediction failed |
| [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | forgetting a first task | `forgetting_is_at_most_predict_size_times_travel` | travel; also measured |
| [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | the dimpled manifold | `nearest_distance_of_dimpled_model_is_between_two_bounds` | nearest distance and slope |
| [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md) | diffusion denoisers and heat | `a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples` | slope; also measured |
| [The false vacuum: a wave in two valleys](../../connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md) | a wave in two valleys | `the_wave_in_a_flat_valley_obeys_the_squiggly_line_theorem` | nearest distance and slope |
| [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md) | smoothing by heat | `toasted_sandwich` | nearest distance and slope; also measured |
| [Symmetry: flat minima and normalisation](../../connection-to-regularisation-losses-and-games/symmetry/README.md) | flat minima and normalisation | `rescaled_model_travels_farther_by_scale` | travel, as on the page on flat minima |
| [Two players: the GAN game](../../connection-to-regularisation-losses-and-games/two-players/README.md) | the GAN game | `critic_of_slope_one_reports_at_most_the_distance` | slope |
| [Counting](../../connection-to-similarity-and-counting/counting/README.md) | why image models miscount | `sharp_count_costs_slope` | slope |
| [Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md) | nearest neighbours, k-means, contrastive learning | `nearest_neighbour_error_is_at_most_slope_times_distance` | slope and distance |
| [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md) | the platonic representation hypothesis | `same_kernel_gives_same_slope_limit_and_nearest_distance` | slope and nearest distance |
| [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) | sums of waves and fractal curves | `no_slope_limit_below_the_geometric_sum_holds_for_zero_phases` | slope |
| [A network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md) | a network with a slope budget | `a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget` | slope; also measured |
| [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md) | memorisation and compression | `folds_throw_away_at_most_one_bit_each` | travel and the tent folds, as on the page on code length |
| [Real architectures: questions the proofs answer](../../connection-to-the-shape-of-a-network/real-architectures/README.md) | real architectures | `a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget` | slope; also measured |
| [Scaling laws: which exponents are known before a run](../../connection-to-the-shape-of-a-network/scaling-laws/README.md) | scaling laws | `a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size` | slope; also measured |
| [The distance field](../../connection-to-the-shape-of-a-network/the-distance-field/README.md) | the distance to a set | `nearest_distance_equals_distance_field_at_the_data` | nearest distance |
| [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) | feature maps | `lifted_model_slope_is_at_most_tilt_times_stretch` | slope |
| [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) | the slope of a network | `vertical_error_of_network_is_at_most_stretch_times_nearest_distance` | nearest distance and slope |
| [Folds](../../connection-to-the-wind-tunnel/folds/README.md) | folding in deep networks | `nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers` | nearest distance and the tent folds; also measured |
| [The bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md) | Fourier features and ReLU layers | `travel_depends_on_the_kernel_only` | travel |
| [Looped transformers, as the wind tunnel in a loop](../../connection-to-transformers/looped-transformers/README.md) | looped transformers | `nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers` | nearest distance and the tent folds; also measured |
| [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md) | positions for long context | `stretched_position_code_is_less_steep` | slope |
| [A continuous Q, K and V: thinning the keys](../../connection-to-transformers/thinned-keys/README.md) | thinning the keys of attention | `moving_the_keys_moves_the_output_by_at_most` | slope; a prediction failed |

## Proved, weakly

The link is there in substance, but the statement does not use the book's own definition, or the
main theorem of the page does not carry it.

| page | the other idea | the statement | why weak |
|---|---|---|---|
| [`connection-to-generalisation-and-robustness/benign-overfitting/README.md`](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | benign overfitting | `split_fit_is_the_nearest_fit` | the main theorem has no squiggly-line measure; only the nearest-fit statement is about travel. One prediction (the factor of 100) failed |
| [`cross-entropy.md`](../../fundamentals-classification/cross-entropy/README.md) | softmax and cross-entropy | `training_takes_least_travel_for_any_loss` | travel is written as a length of weights, not with the travel definition |

### Second pass, 24 Dec 2026

| page | the other idea | the statement | why weak |
|---|---|---|---|
| [Noise on the double descent curve: three readings](../../connection-to-double-descent/noise-on-double-descent/README.md) | noise on double descent | `more_features_never_lengthen_the_trip` | travel, but the page's own results on noise have no measure |
| [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md) | benign overfitting, the short page | `split_fit_is_the_nearest_fit` | as on the longer page above |
| [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) | hard choices and temperature | `snapping_moves_output_at_most_slope_times_distance` | slope, but the two results in the page's contributions have no measure |
| [A stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md) | a stack of sine layers | `a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` | a bound for any curve, applied in words; the page is a placeholder |
| [A trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md) | a trained wave series | `a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` | a bound for any curve, applied in words; the page is a placeholder |
| [Attending to less: long context, part 2](../../connection-to-transformers/attending-to-less/README.md) | sparse attention patterns | `stride_doubles_the_slope` | slope, but the page's own results on reach count positions |
| [Test-time compute: three ways to spend more on one question](../../connection-to-transformers/test-time-compute/README.md) | test-time compute | `distilled_step_used_many_times_stays_within_the_error_sum` | slope, in one part of the page; its own new results have no measure |

## Measured

No page was put here by the first pass. These four were put here by the second.

| page | the other idea | what was measured |
|---|---|---|
| [Waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md) | waves fitted to the primes | ten fitted waves against the first ten zeros of the zeta function |
| [How many different features a ReLU layer has at the training points](../../connection-to-the-wind-tunnel/relu-rank/README.md) | the rank of a ReLU layer | a prediction on kernel eigenvalues, which failed |
| [Tent waves and hinges: the two wave families with ReLUs](../../connection-to-the-wind-tunnel/relu-tent-families/README.md) | tent waves and hinges | two predicted test errors, both failed in the median |
| [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md) | a position term in the attention score | predictions against regular transformers, which failed |

## Tools only

| page | the other idea | its main statement |
|---|---|---|
| [`spectral-bias.md`](../../fundamentals-strong-directions-first/spectral-bias/README.md) | spectral bias, early stopping, grokking | `spectral_bias` |
| [`edge-of-stability.md`](../../connection-to-how-training-works/edge-of-stability/README.md) | the edge of stability | `stable_exactly_below_two_over_strength` |
| [`mode-connectivity.md`](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) | mode connectivity | `no_barrier` |
| [`neural-collapse.md`](../../connection-to-the-shape-of-a-network/neural-collapse/README.md) | neural collapse | `simplex_is_as_far_apart_as_arrows_get` |
| [`information-bottleneck.md`](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md) | the information bottleneck | `bottleneck` |
| [`bias-variance.md`](../../fundamentals-bias-and-variance/bias-variance/README.md) | bias and variance | `bias_variance` |
| [`batch-size.md`](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md) | the linear scaling rule | `linear_scaling_rule` |
| [`capacity.md`](../../connection-to-the-shape-of-a-network/capacity/README.md) | storage capacity | `fitting_everything_needs_one_parameter_per_number` |
| [`compute-budget.md`](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) | the Chinchilla scaling rule | `chinchilla_optimal` |
| [`dropout.md`](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md) | dropout | `dropout_adds_a_penalty` |
| [`fundamentals-attention/attention/README.md`](../../fundamentals-attention/attention-one-step-of-training/README.md) | attention and in-context learning | `depth_merges_the_tokens_at_a_geometric_rate` |
| [`position-embeddings.md`](../../connection-to-the-shape-of-a-network/position-embeddings/README.md) | position embeddings | `rotary_score_depends_on_position_gap` |
| [`perceptron.md`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md) | the perceptron, XOR, no free lunch | `perceptron_mistake_bound` |
| [`connection-to-regularisation-losses-and-games/symmetry/README.md`](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | normalisation | `loss_through_rms_norm_is_scale_invariant` |
| [`../../connection-to-transformers/long-context/README.md`](../../connection-to-transformers/long-context/README.md) | long context: caches and dropped tokens | `a_stack_of_causal_layers_is_causal` |
| [`../../connection-to-transformers/long-context-bounds/README.md`](../../connection-to-transformers/long-context-bounds/README.md) | long-context bounds | `doubling_gaps_reach_exactly_a_power_of_two` |
| [`../../connection-to-transformers/long-context-state/README.md`](../../connection-to-transformers/long-context-state/README.md) | long context: carried state | `carried_cache_stack_reads_only_its_reach` |

Each of the pages of the first pass now ends with a note that says so.

### Second pass, 24 Dec 2026

These pages were not edited.

| page | the other idea | its main statement, or why it is here |
|---|---|---|
| [The two sides of the double descent peak](../../connection-to-double-descent/double-descent-sides/README.md) | the two sides of the double descent peak | `next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left` |
| [Rubber discs packed in a frame: the pressure comes from the walls](../../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md) | packed rubber discs (the squeeze is mechanical, not of the input) | `disc_in_a_square_packing_is_squeezed_by_row_push_minus_column_push` |
| [A trained plate between two polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md) | optical networks with a polarizer plate (the travel is of light, not of weights) | `one_plate_cannot_steer_a_glowing_point` |
| [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) | layers as polarizers | `quarter_turn_arrives` |
| [A plate of squeezed rubber discs: how one disc works](../../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md) | one squeezed disc as a wave plate | `disc_keeps_all_the_light` |
| [Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md) | which points a model holds on to | `a_steadier_point_with_a_twin_is_learned_faster_than_a_lone_point` |
| [The largest step](../../connection-to-how-training-works/the-largest-step/README.md) | the largest stable step | `stable_exactly_below_two_over_strength` |
| [The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md) | mode connectivity and neural collapse | `no_barrier` |
| [The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md) | the wind tunnel in plain words | the page cites Lean files and names no statement, so the measure in them could not be checked from it |
| [A state instead of a context](../../connection-to-transformers/a-state-instead-of-a-context/README.md) | recurrent state and forget gates (the reach counts positions) | `a_recurrent_weight_is_stable_below_two_over_the_squared_slope_of_its_power_and_unstable_above` |
| [Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md) | the key-value cache and merged tokens | `stored_outputs_stay_right_when_tokens_are_added` |
| [Putting less in](../../connection-to-transformers/putting-less-in/README.md) | dropping and summarising tokens | `dropping_tokens_moves_the_average_by_at_most_the_dropped_share` |
| [The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md) | repeating the prompt | `repeated_token_gets_the_share_of_one_copy_with_log_added` |

## Analogy, and pages that claim less than their title

| page | what it is |
|---|---|
| [`../../connection-to-surfaces-and-waves/fourier-fractal/README.md`](../../connection-to-surfaces-and-waves/fourier-fractal/README.md) | **analogy.** Prose only: no Lean statement and no notebook. |
| [`../../connection-to-famous-problems/riemann-hypothesis/README.md`](../../connection-to-famous-problems/riemann-hypothesis/README.md) | The Lean statements are **proved** and are about sums of waves at prime frequencies (nearest distance, reach and slope). The page says they say nothing about the zeta function. As a connection to the Riemann hypothesis it is an **analogy**. |
| [`../../connection-to-transformers/long-context-sources/README.md`](../../connection-to-transformers/long-context-sources/README.md) | Not a connection: a table of checked sources. |

### Second pass, 24 Dec 2026

| page | what it is |
|---|---|
| [What is in `results/`](../../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/results/README.md) | **Not a connection**: a list of the result files of the page above it. |
| [Squeezed rubber discs as plates you can set by hand](../../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md) | **Analogy.** A summary of a video and of textbook optics, with no Lean statement and no notebook. |
| [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) | The Lean statements are **proved** and are about sums of waves at prime frequencies. Sorted as its short page on the Riemann hypothesis is: as a connection to that problem it is an **analogy**. |

### The slope of tanh and a travelling hump (added 23 Dec 2026)

**Verdict: analogy**, as far as a tanh layer goes. The Korteweg-de Vries equation,
`height_t + 6 × height × height_x + height_xxx = 0`, describes long waves on shallow water. Its
single travelling hump, a **soliton**, is `(speed / 2) × sech(√speed / 2 × (x − speed × t))^2`
(**recollected**). And `sech^2` is the slope of `tanh`, since the slope of `tanh` is `1 − tanh^2`
(standard calculus). So the two share a shape. What does not carry over (**argued**):

- In the wave, the height, the width and the speed are tied together: a taller hump is narrower and
  faster. A unit `outer_weight × tanh(weight × input + bias)` of a layer has a slope hump of height
  `outer_weight × weight` and width `1 / weight`, and the two are set freely.
- The hump keeps its shape because the spreading of the water and its nonlinearity cancel while it
  travels. Nothing travels in a tanh layer: the input is not time, and training does not move the
  bumps by this equation.
- No theorem of the book and no measurement follows from the likeness.

One link about `tanh` itself is closer, and it is still not about networks. Charge a curve
`slope^2 / 2` for moving and `(1 − height^2)^2 / 2` for being away from the two heights `−1` and `1`.
The cheapest step from one to the other has `slope = 1 − height^2`, so it is `tanh` (the kink of the
"phi to the fourth" model, **recollected**; the same square-completing argument as for the
[kink on the egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md#a-kink-on-a-one-line-egg-carton),
not checked in Lean for this case). A network with `tanh` units pays no such cost.

## What the audit found besides

- **Failed predictions are part of the record.** Egg carton transformer (P6, P7b), amplification
  (Q3, Q4), benign overfitting (the factor of 100), the parity search (Z3), the gated layers (two
  misses).
- **No supporting page links its notebook.** The chapter notebooks `ch17` to `ch46` hold the
  predictions; the pages under `supporting/` do not point to them. Not fixed here.
- **[`../../connection-to-heat-and-smoothing/heat-equation/README.md`](../../connection-to-heat-and-smoothing/heat-equation/README.md) was out of date.** It said that none of it was in
  Lean; `HeatEquation.lean` and `HeatSandwich.lean` exist. Its lines "Lean:" under each
  statement were checked one by one on 23 Dec 2026 and now name the theorems.

## The answer to "why does it connect to everything"

Of the 57 pages counted on 8 Dec 2026 (the tables list 48 on 24 Dec), 32 had a statement with one of the squiggly line's measures in it, 3 had one
weakly, 18 shared only the tools, and the rest are analogies or not connections. The measure that
appears most often is the slope limit alone, and a slope limit can be stated for almost any
function. So the squiggly line connects to many things because **a slope limit is a general
tool**, not because the theorem is behind each of them. The connections that use what is
particular to the theorem, nearness bought by squeezing, are the six named above and the egg
carton pages.

With the second pass, 57 of the 106 listed pages have a statement with a measure in it and 9 have
one weakly. The second pass counts 58 pages, several of which restate a page already listed, so these
are counts of pages and not of separate connections. It did not repeat the search for statements
that hold nearness bought by squeezing.

## Our contributions

Nothing new: this page sorts the connections claimed elsewhere in the book by how strong their
evidence is, and adds no result to them.
