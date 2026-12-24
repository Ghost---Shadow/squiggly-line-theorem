# An audit of the connections

> **Why it matters.** A connection that only sounds alike is weaker than one with a proof. This page
> sorts the links by their kind.
>
> **Where it fits.** An aside that checks the pages on connections. It is not a step of the argument.

Written on 8 Dec 2026, as item K5 of
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md). Every count on this page is
the one of that date: pages added since are not sorted. On 24 Dec 2026 the parts whose
names start with "connection to" hold 95 pages, and the tables below list 37 of them, so
58 are not sorted (**measured**, by counting files and table rows). The tables list 48
pages in all, the other 11 being outside those parts. The README lists about forty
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

## Proved, weakly

The link is there in substance, but the statement does not use the book's own definition, or the
main theorem of the page does not carry it.

| page | the other idea | the statement | why weak |
|---|---|---|---|
| [`connection-to-generalisation-and-robustness/benign-overfitting/README.md`](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | benign overfitting | `split_fit_is_the_nearest_fit` | the main theorem has no squiggly-line measure; only the nearest-fit statement is about travel. One prediction (the factor of 100) failed |
| [`cross-entropy.md`](../../fundamentals-classification/cross-entropy/README.md) | softmax and cross-entropy | `training_takes_least_travel_for_any_loss` | travel is written as a length of weights, not with the travel definition |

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

Each of these pages now ends with a note that says so.

## Analogy, and pages that claim less than their title

| page | what it is |
|---|---|
| [`../../connection-to-surfaces-and-waves/fourier-fractal/README.md`](../../connection-to-surfaces-and-waves/fourier-fractal/README.md) | **analogy.** Prose only: no Lean statement and no notebook. |
| [`../../connection-to-famous-problems/riemann-hypothesis/README.md`](../../connection-to-famous-problems/riemann-hypothesis/README.md) | The Lean statements are **proved** and are about sums of waves at prime frequencies (nearest distance, reach and slope). The page says they say nothing about the zeta function. As a connection to the Riemann hypothesis it is an **analogy**. |
| [`../../connection-to-transformers/long-context-sources/README.md`](../../connection-to-transformers/long-context-sources/README.md) | Not a connection: a table of checked sources. |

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

## Our contributions

Nothing new: this page sorts the connections claimed elsewhere in the book by how strong their
evidence is, and adds no result to them.
