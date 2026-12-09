# An audit of the connections

Written on 8 Dec 2026, as item K5 of
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md). The README lists about forty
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
rows it is one slope limit of the other idea's layer. The connections where one statement holds
both a nearest distance and a slope are few: the dimpled manifold, the same kernel, signed
distance functions, the kernel trick, radial basis functions and the network slope.

**The test for a new connection** (from the proposal): name a result that would have been false
without the squiggly line's tools, or a measurement they predicted before it was made.

## Proved

| page | the other idea | a statement that joins them | the measure in it |
|---|---|---|---|
| [`double-descent.md`](../networks/double-descent.md) | double descent | `travel_along_a_direction_equals_residual_over_root_of_strength` | travel; also measured |
| [`lottery-ticket.md`](../supporting/new-inputs/lottery-ticket.md) | lottery tickets and pruning | `pruning_moves_the_fit_farther` | travel |
| [`dimpled-manifold.md`](../supporting/new-inputs/dimpled-manifold.md) | adversarial examples, the dimpled manifold | `nearest_distance_of_dimpled_model_is_between_two_bounds` | nearest distance and slope |
| [`flat-minima.md`](../supporting/training/flat-minima.md) | flat minima | `rescaled_model_travels_farther_by_scale` | travel |
| [`forgetting.md`](../supporting/new-inputs/forgetting.md) | catastrophic forgetting | `forgetting_is_at_most_predict_size_times_travel` | travel |
| [`same-kernel.md`](../supporting/new-inputs/same-kernel.md) | the platonic representation hypothesis | `same_kernel_gives_same_slope_limit_and_nearest_distance` | slope and nearest distance |
| [`depth-separation.md`](../supporting/network-shape/depth-separation.md) | depth separation | `depth_separation` | the tent folds |
| [`vanishing-gradients.md`](../supporting/network-shape/vanishing-gradients.md) | vanishing and exploding gradients | `sigmoid_is_no_steeper_than_one_quarter` | slope |
| [`skip-and-norm.md`](../supporting/network-shape/skip-and-norm.md) | skip connections and normalisation | `depth_does_not_blow_up_the_slope` | slope |
| [`weight-decay.md`](../supporting/training/weight-decay.md) | weight decay | `fit_through_two_examples_needs_slope` | slope |
| [`code-length.md`](../supporting/network-shape/code-length.md) | compression and code length | `folds_throw_away_at_most_one_bit_each` | travel and the tent folds |
| [`gan-game.md`](../supporting/training/gan-game.md) | the GAN game | `critic_of_slope_one_reports_at_most_the_distance` | slope |
| [`signed-distance.md`](../supporting/network-shape/signed-distance.md) | signed distance functions | `nearest_distance_equals_distance_field_at_the_data` | nearest distance and slope |
| [`kernel-trick.md`](../networks/kernel-trick.md) | the kernel trick | `vertical_error_of_lifted_model_is_at_most_stretch_times_nearest_distance` | nearest distance and slope |
| [`fourier-lift.md`](../networks/fourier-lift.md) | Fourier features | `wave_slope_is_at_most_size_times_frequency` | slope |
| [`convolution.md`](../supporting/network-shape/convolution.md) | convolution | `stride_is_squeezing` | squeeze and slope |
| [`neighbours.md`](../supporting/new-inputs/neighbours.md) | nearest neighbours, k-means, contrastive learning | `nearest_neighbour_error_is_at_most_slope_times_distance` | slope and distance |
| [`mixing.md`](../supporting/new-inputs/mixing.md) | graph networks, diffusion schedules, guidance | `averaged_model_is_no_steeper` | slope |
| [`counting.md`](../supporting/new-inputs/counting.md) | why image models miscount | `sharp_count_costs_slope` | slope |
| [`radial-basis.md`](../networks/radial-basis.md) | radial basis functions | `bump_is_the_unit_bump_squeezed` | squeeze, nearest distance and slope |
| [`network-slope.md`](../supporting/network-shape/network-slope.md) | adversarial examples and temperature | `vertical_error_of_network_is_at_most_stretch_times_nearest_distance` | nearest distance and slope |
| [`averaging.md`](../supporting/new-inputs/averaging.md) | ensembles and diffusion | `average_slope_is_at_most_steepest_member` | slope |
| [`step-rules.md`](../supporting/training/step-rules.md) | Adam, clipping, low-rank training | `confining_the_weights_never_shortens_the_trip` | travel and slope |
| [`egg-carton.md`](../connections/egg-carton.md) | the egg carton | `squeezed_egg_carton_covers_its_band_within_a_shorter_reach` | squeeze, reach, slope; also measured |
| [`egg-carton-transformer.md`](../connections/egg-carton-transformer.md) | attention scores | `sinusoidal_score_is_an_egg_carton` | squeeze, reach, slope; measured, two predictions failed |
| [`hyper-egg-carton-reach.md`](../connections/hyper-egg-carton-reach.md) | the egg carton in many inputs | `squeezing_divides_the_reach_and_keeps_the_share` | squeeze and reach |
| [`amplification.md`](../connections/amplification.md) | amplification and distillation | `distilled_step_used_many_times_stays_within_the_error_sum` | slope and the tent folds; measured, two predictions failed |
| [`fourier-series.md`](../connections/fourier-series.md) | Fourier series | `geometric_series_pays_the_slope_tax` | nearest distance and slope; also measured |
| [`heat-equation.md`](../connections/heat-equation.md) | the heat equation | `sandwich_after_heat` | nearest distance and slope; also measured |
| [`long-context-positions.md`](../connections/long-context-positions.md) | stretched positions for long context | `fast_clock_covers_its_band_within_the_trained_length` | reach and slope; no notebook |
| [`swiglu.md`](../connections/swiglu.md) | SwiGLU units | `swish_is_no_steeper_than_one_point_one` | slope; no notebook |
| [`swiglu-trade.md`](../connections/swiglu-trade.md) | gated layers | `sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer` | nearest distance, slope, the tent; measured, two predictions missed |
| [`squiggles-per-parameter.md`](../connections/squiggles-per-parameter.md) | steps, ReLU, leaky ReLU, sine | `step_network_makes_at_most_one_squiggle_per_unit`, `wave_squiggles_are_paid_for_by_the_frequency` | squiggles (crossings of a level) per number; measured, one seed |

## Proved, weakly

The link is there in substance, but the statement does not use the book's own definition, or the
main theorem of the page does not carry it.

| page | the other idea | the statement | why weak |
|---|---|---|---|
| [`benign-overfitting.md`](../supporting/new-inputs/benign-overfitting.md) | benign overfitting | `split_fit_is_the_nearest_fit` | the main theorem has no squiggly-line measure; only the nearest-fit statement is about travel. One prediction (the factor of 100) failed |
| [`universal-approximation.md`](../supporting/network-shape/universal-approximation.md) | universal approximation | `folds_needed_go_as_slope_over_error` | the slope is written as an inequality by hand, and the folds are ReLU ramps, not the tent |
| [`cross-entropy.md`](../supporting/training/cross-entropy.md) | softmax and cross-entropy | `training_takes_least_travel_for_any_loss` | travel is written as a length of weights, not with the travel definition |

## Tools only

| page | the other idea | its main statement |
|---|---|---|
| [`spectral-bias.md`](../supporting/training/spectral-bias.md) | spectral bias, early stopping, grokking | `spectral_bias` |
| [`edge-of-stability.md`](../supporting/training/edge-of-stability.md) | the edge of stability | `stable_exactly_below_two_over_strength` |
| [`mode-connectivity.md`](../supporting/network-shape/mode-connectivity.md) | mode connectivity | `no_barrier` |
| [`neural-collapse.md`](../supporting/network-shape/neural-collapse.md) | neural collapse | `simplex_is_as_far_apart_as_arrows_get` |
| [`information-bottleneck.md`](../supporting/network-shape/information-bottleneck.md) | the information bottleneck | `bottleneck` |
| [`bias-variance.md`](../supporting/new-inputs/bias-variance.md) | bias and variance | `bias_variance` |
| [`batch-size.md`](../supporting/training/batch-size.md) | the linear scaling rule | `linear_scaling_rule` |
| [`capacity.md`](../supporting/network-shape/capacity.md) | storage capacity | `fitting_everything_needs_one_parameter_per_number` |
| [`compute-budget.md`](../supporting/training/compute-budget.md) | the Chinchilla scaling rule | `chinchilla_optimal` |
| [`dropout.md`](../supporting/training/dropout.md) | dropout | `dropout_adds_a_penalty` |
| [`attention.md`](../supporting/network-shape/attention.md) | attention and in-context learning | `depth_merges_the_tokens_at_a_geometric_rate` |
| [`position-embeddings.md`](../networks/position-embeddings.md) | position embeddings | `rotary_score_depends_on_position_gap` |
| [`perceptron.md`](../supporting/training/perceptron.md) | the perceptron, XOR, no free lunch | `perceptron_mistake_bound` |
| [`symmetry.md`](../supporting/training/symmetry.md) | normalisation | `loss_through_rms_norm_is_scale_invariant` |
| [`gain.md`](../supporting/network-shape/gain.md) | He initialisation | `he_gain` |
| [`long-context.md`](../connections/long-context.md) | long context: caches and dropped tokens | `a_stack_of_causal_layers_is_causal` |
| [`long-context-bounds.md`](../connections/long-context-bounds.md) | long-context bounds | `doubling_gaps_reach_exactly_a_power_of_two` |
| [`long-context-state.md`](../connections/long-context-state.md) | long context: carried state | `carried_cache_stack_reads_only_its_reach` |

Each of these pages now ends with a note that says so.

## Analogy, and pages that claim less than their title

| page | what it is |
|---|---|
| [`fourier-fractal.md`](fourier-fractal.md) | **analogy.** Prose only: no Lean statement and no notebook. |
| [`p-versus-np.md`](p-versus-np.md) | The Lean statements are **proved** and are about parity networks and the tent folds. The link to P versus NP itself is the author's reading of a barrier, and the page says it is not progress on the question. As a connection to P versus NP it is an **analogy**. One prediction of its notebook failed (the search found no network at 7 and 8 units). |
| [`riemann-hypothesis.md`](riemann-hypothesis.md) | The Lean statements are **proved** and are about sums of waves at prime frequencies (nearest distance, reach and slope). The page says they say nothing about the zeta function. As a connection to the Riemann hypothesis it is an **analogy**. |
| [`long-context-sources.md`](long-context-sources.md) | Not a connection: a table of checked sources. |

## What the audit found besides

- **Failed predictions are part of the record.** Egg carton transformer (P6, P7b), amplification
  (Q3, Q4), benign overfitting (the factor of 100), the parity search (Z3), the gated layers (two
  misses).
- **No supporting page links its notebook.** The chapter notebooks `ch17` to `ch46` hold the
  predictions; the pages under `supporting/` do not point to them. Not fixed here.
- **[`heat-equation.md`](heat-equation.md) was out of date.** It said that none of it was in
  Lean; `HeatEquation.lean` and `HeatSandwich.lean` exist. A note at its top now says so. The
  lines "Lean: not yet" under each statement are still to be checked one by one.

## The answer to "why does it connect to everything"

Of the 57 pages, 32 have a statement with one of the squiggly line's measures in it, 3 have one
weakly, 18 share only the tools, and the rest are analogies or not connections. The measure that
appears most often is the slope limit alone, and a slope limit can be stated for almost any
function. So the squiggly line connects to many things because **a slope limit is a general
tool**, not because the theorem is behind each of them. The connections that use what is
particular to the theorem, nearness bought by squeezing, are the six named above and the egg
carton pages.
