# Predictions for the page "Skip connections and normalisation, as polarizers"

Written on 22 Dec 2026, before any run of `skip_and_norm.ipynb`. Not edited after the first run.
Seeds: the notebook uses random number generator seed 0 for draws. Training uses seeds 0, 1, 2.

"By construction" marks a check whose code forces the answer. It is run and printed, and it is
not counted as evidence.

## Checks, one group for each theorem group of the page

**A. Depth** (`residual_layer_slope_is_at_most_one_plus_branch`,
`residual_stack_slope_is_at_most_compound_growth`, `compound_growth_is_at_most_the_exponential`,
`depth_does_not_blow_up_the_slope`). Branch `(budget / layer_count) × tanh(matrix × input)`,
matrix orthogonal (random for each layer, or the identity for all), 4 dimensions, budget 2,
layer counts 1, 2, 4, ..., 256, 4000 pairs of close inputs.

- Largest stretch of a gap is at most `(1 + 2 / layer_count) ^ layer_count` and at most `e^2`
  (relative tolerance 1e-9), for both kinds of matrix.
- One layer with branch slope 0.25, 0.5, 0.9, 1.5: largest stretch at most `1 + slope`.
- `(1 + x / count) ^ count ≤ e^x` on a grid (by construction: from the formula).
- Control (must break the bound): identity branches with 1.5 times the budget, 256 layers,
  stretch above `e^2`.

**B. Plate and amplifier** (`plate_keeps_length_of_the_overlap`,
`plate_and_amplifier_turn_without_loss`, `amplified_plates_lose_nothing`). 8 dimensions, 5000
random unit axes and unit lights with positive overlap; 200 stacks of 40 plates with turns drawn
between 0 and 85 degrees.

- Shadow length equals the size of the overlap, error below 1e-12.
- Output equals the axis, error below 1e-10. End of each stack equals the last axis, error below 1e-8.
- Control (must fail): a negative overlap gives minus the axis (distance 2, above 1.9). One turn
  of 100 degrees in a stack leaves the end at distance above 1.9 from the last axis.

**C. Full strength, and nothing from nothing** (`amplifier_gives_full_strength`,
`plate_and_amplifier_give_full_strength`, `amplifier_of_nothing_is_nothing`,
`crossed_plate_blocks`, `amplifier_cannot_raise_the_dead`).

- Vectors of length 1e-8 to 1e8 come out with length 1, error below 1e-12.
- Any non-zero overlap of either sign: length 1 after plate and amplifier, error below 1e-12.
- Exactly crossed light (coordinate axes): output exactly zero (by construction).
- Control (must fail): the amplifier `light / (length + 1)` does not give length 1 (error above 0.1
  for lights of length 1).

**D. Bypass never dims** (`squared_length_after_a_plate_with_bypass`,
`plate_with_bypass_never_dims`, `crossed_plate_with_bypass_does_nothing`). 5000 draws in 2 to 16
dimensions.

- Squared length is before plus `3 × overlap^2`, relative error below 1e-10. No draw gets shorter.
- Light made orthogonal to the axis passes unchanged, error below 1e-12.
- Controls (must fail): axis of length 1.5 breaks the identity (mean relative error above 0.1).
  The branch `-input` gives length 0 (below 1e-12). The branch `relu(-input)` sends every
  all-negative input to zero (largest output below 1e-12).

**E. Turning part of the way** (`part_along_the_axis_doubles`, `rest_is_left_as_it_was`,
`part_along_the_axis_after_many_bypass_plates`, `bypass_plates_get_closer_and_never_arrive`).

- 1 to 20 plates on one axis: overlap is `2^count` times the start (relative error below 1e-10),
  the off-axis part is unchanged (relative error below 1e-9), the tangent of the angle left halves
  at each plate (ratio 0.5 within 1e-9), and the angle stays above 0.
- The turn made at the first plate is more than 1.5 times the turn made at the third, for light
  starting at 60 degrees (the turns are not equal).
- Control (must fail): 5 plates on different random axes change the off-axis part measured against
  the first axis (relative change above 0.1).

**F. A gentle branch** (`skip_keeps_points_apart`, `residual_layer_merges_no_two_inputs`,
`residual_layer_always_rises`, `residual_layer_never_turns`). Branch `slope × tanh(matrix × input)`,
4 dimensions, slopes 0.1 to 0.9, 20000 pairs; one input: `slope × sin(input)` on [-10, 10].

- Smallest gap ratio is at least `1 - slope` (tolerance 1e-12) and above 0.
- One input, slope below 1: no decreasing step on the grid.
- Control (must fail): slope 2 gives a smallest ratio below 0.05 and decreasing steps.

**G. The memory cell** (`cell_slope_is_the_forget_gate`, `gate_never_moves_two_memories_apart`,
`open_gate_is_a_skip_through_time`, `memory_gap_after_many_steps_is_product_of_gates`). All
by construction.

- 100 steps with random gates: the gap is the product of the gates times the start gap
  (relative error below 1e-9).
- Gate 1: the gap is unchanged (error below 1e-12).
- Control: gate 1.1 for 50 steps makes the gap more than 100 times larger.

**H. RMSNorm** (`rms_norm_forgets_the_scale`, `root_mean_square_after_rms_norm_equals_one`,
`pre_norm_leaves_the_skip_path_alone`, `post_norm_resets_the_size`). 16 entries, scales 1e-3 to
1e3, branch a random tanh layer.

- Output of the norm unchanged by scale (error below 1e-10); root mean square 1 (error below 1e-12).
- Pre-norm block of a scaled stream is scaled stream plus the old addition (relative error below 1e-9).
- Post-norm output has root mean square 1 (error below 1e-12).
- Control (must fail): a norm with 1 added to the divisor changes with scale (above 0.1).

**I. Equal turns** (`equal_turns_keep_the_most`). 10000 random lists of 2 to 20 turns within
plus or minus 90 degrees.

- Product of cosines is at most the cosine of the mean turn to the power of the count
  (tolerance 1e-12).
- Control (must fail): turns 0, 0, 180, 180 degrees break the inequality by more than 0.5.

## Hypotheses for claims that no theorem covers

**H1** (recollected: the two tricks make deep networks trainable). ReLU networks of width 64 and
depth 64 hidden layers, He initialisation, Adam 1e-3, 2000 steps of 256 points, target
`sin(3 a) × cos(3 b)` on the square [-1, 1]^2, mean over seeds 0, 1, 2 of the test mean squared
error. Four nets: plain; skip (`h + relu(W h)`); norm (`relu(W rmsnorm(h))`); skip with norm
(`h + relu(W rmsnorm(h))`). Hypothesis: skip with norm has less than half the test error of plain.
Holds if the ratio of the means is below 0.5. Depth 4 is run as well, with no prediction about order.

**H2** (argued: a bypass alone lets the signal grow). At initialisation, depth 32, seeds 0, 1, 2:
the root mean square of the activations after the last layer over that after the first. Hypothesis:
the skip net grows by more than 100, the skip net with norm by less than 20.

**H3** (argued: batch normalisation is a different operation). A batch of 32 examples of 16
normal features. Hypothesis: after batch normalisation the root mean square of one example differs
from example to example (standard deviation above 0.1), and the output for one example changes by
more than 0.1 (largest entry) when the other 31 are replaced. For RMSNorm the change is below
1e-12 (by construction).
