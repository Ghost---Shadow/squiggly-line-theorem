# Scaling laws: which exponents are known before a run

**Proofs:** [`ScalingLaws.lean`](ScalingLaws.lean), [`ScalingLimits.lean`](ScalingLimits.lean) and [`WidthLaw.lean`](WidthLaw.lean); the other laws are quoted from [`ComputeBudget.lean`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/ComputeBudget.lean), [`TentCloser.lean`](../../connection-to-the-wind-tunnel/folds/TentCloser.lean), [`StagewiseTraining.lean`](../a-network-with-a-slope-budget/StagewiseTraining.lean), [`LinearDenoiser.lean`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/LinearDenoiser.lean) and [`SlopeBudget.lean`](../a-network-with-a-slope-budget/SlopeBudget.lean).
**Experiments:** [`scaling_laws.ipynb`](scaling_laws.ipynb), with its [predictions](PREDICTIONS.md) and the [follow-up for section 5](PREDICTIONS-2.md), and [`scaling_limits.ipynb`](scaling_limits.ipynb) with its [predictions](PREDICTIONS-3.md).
**In the repository:** the notebook, its [results](scaling_laws_results.json) and the figures, in the folder of this page.

> **Why it matters.** People who train models fit scaling laws after many
> runs. Some exponents can be written down before the first run, and this page
> says which, for which model, and which cannot. The proved data law is an upper
> limit for the worst target on a grid. It does not predict a real learning
> curve: on MNIST the measured exponent was about 0.33, and one over the
> measured dimension is about 0.067.
>
> **Where it fits.** This page is an application of the book's picture (a
> vertical error is at most a slope times a horizontal distance), not a
> further step in the argument for the three claims.

A **scaling law** says how the error falls as something grows:
`error ≈ constant × size ^ (-exponent)`. The exponent says how fast.

| what grows | form of the law | exponent | what fixes it | status | known before a run? |
|---|---|---|---|---|---|
| data, on a grid, worst target of a given slope | `(model_slope + target_slope) / 2 × count ^ (-1 / dimension)` | `1 / dimension` | the dimension of the inputs | **proved** (upper limit) | **yes**, given both slopes and the dimension |
| data, no method, worst target of a given slope | at least `slope / 2 × grid_size ^ -1` with fewer than `grid_size ^ dimension` inputs | `1 / dimension` | the dimension | **proved** (lower limit) | **yes** |
| data, random inputs, the worst point | chance of a miss beyond `1 / grid_size` is at most `cells × (1 - 1 / cells) ^ count` | `1 / dimension`, up to a logarithm | the dimension | **proved** (upper limit) | **yes** |
| data, random inputs (largest distance to an input) | a power law | near `1 / dimension` | the dimension | **measured**; the predicted band **failed** in 3 and 4 dimensions (0.356, 0.265) | no, not proved |
| data, smooth target | falls faster | near `2 / dimension` | the smoothness of the target | **measured** | no, unless you know the smoothness |
| data, real digits | power law | 0.32 to 0.33 | not known | **measured** | no |
| width, one input, weights set by hand | `2 × slope_limit / units` | 1 | one input coordinate | **proved** | **yes** |
| width, random features, solved readout, target an average of them | squared training error at most `bound ^ 2 / width` | at least 1/2 for the error | averaging | **proved** (upper limit) | **yes**, given the bound |
| width, random folds, test digits wrong | power law | 0.39 | not known | **measured** | no |
| depth, the tent network | `1 / 2 ^ layers` (nearest distance) | exponential in depth | each fold doubles | **proved** | **yes**, for that network |
| steps of gradient descent, one parabola | gap × `factor ^ steps` | exponential in steps | step size × sharpness | **proved** | **yes**, given the sharpness |
| blocks of training, shrinkage from 0 to 2 | the squared error never rises | no rate | what each block fits | **proved** | only that it does not rise |
| split of a budget | balance the two terms by their powers | follows from the two | the two measured powers and costs | **proved** (split) | no: the powers are measured |

**How to read this page.** Section 1 is the law for the data. It rests on
sections 2 and 3, so read them if you want the reasons. Sections 4 and 5 are
the other laws of the book. Sections 6 to 8 are random inputs, the width and
real data. Section 9 says what to do. If you train models, read the table and
section 9.

**Prerequisites.** The slope of a function (its **Lipschitz constant**: how
many times farther apart two outputs can be than their inputs), and
[Preliminaries](../../front-and-back-matter/preliminaries/README.md).

**Markers.** **proved** (a Lean theorem, named), **measured** (the notebook),
**argued** (reasoning written here, not in Lean), **recollected** (from the
literature, not checked here), **failed** (a prediction that did not hold),
**open**.

**About the numbers.** One seed for every number, except random inputs (H1),
which are the mean of five. Lines named C check a proved statement and have a
control that should fail; lines named H are hypotheses that no theorem proves.

The distance on this page is the **largest difference over the coordinates**
(the **supremum distance**), unless a section says otherwise, and slopes are
measured in it.

## 1. The law for the data

**In plain words.** Cut every side of the unit cube into `grid_size` equal
parts. Put one training input at the middle of each small cube, so there are
`grid_size ^ dimension` of them. Let the model and the target each have a slope
limit, and let the model fit the target at every training input. Then nowhere
in the cube is the model farther from the target than the two slopes added,
divided by `2 × grid_size`.

```lean
theorem a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size
    {dimension : ℕ}
    (grid_size : ℕ)
    (grid_size_pos : 0 < grid_size)
    {model target : (Fin dimension → ℝ) → ℝ}
    {model_slope target_slope : ℝ≥0}
    (model_is_no_steeper : LipschitzWith model_slope model)
    (target_is_no_steeper : LipschitzWith target_slope target)
    (the_model_fits_the_grid :
      ∀ indices : Fin dimension → Fin grid_size,
        model (GET_GRID_POINT grid_size indices) = target (GET_GRID_POINT grid_size indices))
    (new_input : Fin dimension → ℝ)
    (new_input_is_in_the_cube :
      ∀ coordinate, 0 ≤ new_input coordinate ∧ new_input coordinate ≤ 1) :
    |model new_input - target new_input|
      ≤ (model_slope + target_slope) / (2 * grid_size) := by
```

*Read aloud:* a model that fits the grid is off, anywhere in the cube, by at
most the two slopes over twice the grid size.

With `count = grid_size ^ dimension` training inputs, `grid_size` is
`count ^ (1 / dimension)`. So the limit is
`(model_slope + target_slope) / 2 × count ^ (-1 / dimension)`. **The exponent
of the data is one over the dimension.** It is the rate of nearest-neighbour
regression for a Lipschitz target, and the **curse of dimensionality**
(**recollected** as standard names and results).

**Why it is true.** Take any new input. Some grid point is within half a step
of it (section 3). The model fits that point, so only the two slopes over that
short distance can separate the model from the target (section 2).

**By hand.** One input, four training inputs at 1/8, 3/8, 5/8 and 7/8, both
slopes 1. The limit is (1 + 1) / (2 × 4) = 0.25. To bring it to 0.05 you need
`grid_size` = 2 / (2 × 0.05) = 20. That is 20 inputs in one dimension, 400 in
two, and 20 ^ 10 = 10,240,000,000,000 in ten.

**Halving the limit** doubles `grid_size`, which multiplies the count by
`2 ^ dimension`:

```lean
theorem halving_the_error_limit_needs_two_to_the_dimension_times_the_data
    (dimension grid_size : ℕ) :
    (2 * grid_size) ^ dimension = 2 ^ dimension * grid_size ^ dimension :=
```

*Read aloud:* a grid twice as fine has `2 ^ dimension` times as many points.

**Checked** (C1, **measured**). Dimensions 1 to 4, grid sizes 4 to 64 (fewer
in higher dimensions), two targets (triangle waves of slope 3, and the distance
to the grid), two models (the label of the nearest grid point, and the lowest
function of a chosen slope through the labels). In all 72 cases the largest
error was at most the limit; the largest ratio of error to limit was 1.00 and
the smallest 0.33. For the distance-to-the-grid target every label is zero, so
its 36 cases are true by construction (section 3); only the 36 with triangle
waves compare anything less direct. The control, the limit with `2 × grid_size`, was broken in
70 of 72 cases. The nearest-label model has no slope limit, so its limit comes
from the target alone, not from the theorem.

**The exponent** (C2, **measured**, with a catch). For the worst target, the
distance to the grid, the fitted exponents in dimensions 1 to 4 were 1.000,
0.500, 0.333 and 0.250. This could hardly fail: the target is built so that the
error is a fixed share of `1 / grid_size`. The points in the figure sit on the
lines for the same reason.

![Log error against log count for dimensions 1 to 4. The measured errors of the worst target sit on the proved limit lines, and the lines get flatter as the dimension grows.](error-against-count.png)

> **Key takeaway.** On a grid, the proved limit for the worst target falls at
> the power `1 / dimension`; the slopes change only the constant. It is a limit,
> not a forecast of your learning curve.

### 1.1 Slope limits on the cube are enough

```lean
theorem a_model_that_fits_a_grid_with_slopes_on_the_cube_is_within_the_two_slopes_over_twice_the_grid_size
    {dimension : ℕ}
    (grid_size : ℕ)
    (grid_size_pos : 0 < grid_size)
    {model target : (Fin dimension → ℝ) → ℝ}
    {model_slope target_slope : ℝ≥0}
    (model_is_no_steeper_on_the_cube : LipschitzOnWith model_slope model (UNIT_CUBE dimension))
    (target_is_no_steeper_on_the_cube : LipschitzOnWith target_slope target (UNIT_CUBE dimension))
    (the_model_fits_the_grid :
      ∀ indices : Fin dimension → Fin grid_size,
        model (GET_GRID_POINT grid_size indices) = target (GET_GRID_POINT grid_size indices))
    (new_input : Fin dimension → ℝ)
    (new_input_is_in_the_cube : new_input ∈ UNIT_CUBE dimension) :
    |model new_input - target new_input|
      ≤ (model_slope + target_slope) / (2 * grid_size) := by
```

*Read aloud:* the same limit holds when the model and the target have their
slope limits only on the unit cube.

**Why it is true.** The proof compares a point of the cube with a grid point,
which is also in the cube.

### 1.2 No method does better on the worst target

```lean
theorem no_method_beats_the_slope_over_twice_the_grid_size_on_the_worst_target
    {dimension count : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    (fewer_inputs_than_cells : count < grid_size ^ dimension)
    (inputs : Fin count → Fin dimension → ℝ)
    (slope : ℝ≥0)
    (method : (Fin count → ℝ) → (Fin dimension → ℝ) → ℝ) :
    ∃ target : (Fin dimension → ℝ) → ℝ, LipschitzWith slope target ∧
      ∃ new_input ∈ UNIT_CUBE dimension,
        (slope : ℝ) / (2 * grid_size)
          ≤ |method (fun sample => target (inputs sample)) new_input - target new_input| := by
```

*Read aloud:* take any training inputs, fewer than `grid_size ^ dimension`, and
any rule that turns their labels into a model; some target of the given slope
makes the model miss by at least `slope / (2 × grid_size)` somewhere in the cube.

**Why it is true.** With more small cubes than inputs, the middle of one small
cube is at least half a step from every input
(`with_more_grid_points_than_inputs_one_grid_point_is_half_a_step_from_every_input`).
A cone on that middle and its mirror image are zero at every input, so the rule
sees the same labels and answers the same, and it is wrong by the height of the
cone for one of the two. The exponent `1 / dimension` cannot be beaten by any
method, for the worst target. It says nothing about a particular target.

## 2. A new input is no worse than its nearest fitted example allows

**In plain words.** The model fits one training input exactly. Walk from it to
a new input. The model changes by at most its slope times the distance, and so
does the target.

```lean
theorem error_on_a_new_input_is_at_most_the_two_slopes_times_the_distance_to_a_fitted_example
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {model target : Inputs → ℝ}
    {model_slope target_slope : ℝ≥0}
    (model_is_no_steeper : LipschitzWith model_slope model)
    (target_is_no_steeper : LipschitzWith target_slope target)
    (new_input training_input : Inputs)
    (the_model_fits_the_training_input : model training_input = target training_input) :
    |model new_input - target new_input|
      ≤ (model_slope + target_slope) * dist new_input training_input := by
```

*Read aloud:* the error at a new input is at most the two slopes added, times
the distance to an input the model fits.

**Why it is true.** Start at the same value and move apart at most as fast as
the two slopes added. It holds in any space with a distance, not only the cube.

**By hand.** Slopes 1 and 1, fitted input 0.375, new input 0.5. The distance is
0.125, so the error is at most 0.25. The model that falls while the target
rises reaches it.

![Schematic drawn from the numbers of the example, a diagram of the two cones: the target rises and the model falls from the same fitted example, both at slope 1, and the orange gap at the new input is twice the blue distance.](diagram-two-cones.png)

> **Key takeaway.** An error on a new input is a slope times a distance. The
> slopes are about the model and the task, the distance is about the data.

## 3. A grid leaves no point farther than half a step

**In plain words.** Every point of the cube lies in one small cube, and is
within half its side of the middle, in every coordinate.

```lean
theorem every_point_of_the_unit_cube_is_within_half_a_step_of_a_grid_point
    {dimension : ℕ}
    (grid_size : ℕ)
    (grid_size_pos : 0 < grid_size)
    (point : Fin dimension → ℝ)
    (point_is_in_the_cube : ∀ coordinate, 0 ≤ point coordinate ∧ point coordinate ≤ 1) :
    ∃ indices : Fin dimension → Fin grid_size,
      dist point (GET_GRID_POINT grid_size indices) ≤ 1 / (2 * grid_size) := by
```

*Read aloud:* for every point of the cube there is a grid point within half a
step of it.

It rests on the same fact for the interval,
`every_point_of_the_unit_interval_is_within_half_a_step_of_a_grid_point`,
used once for each coordinate. The count is the second half:

```lean
theorem the_grid_has_grid_size_to_the_dimension_points
    (dimension grid_size : ℕ) :
    Fintype.card (Fin dimension → Fin grid_size) = grid_size ^ dimension := by
```

*Read aloud:* one choice out of `grid_size` in each of `dimension` coordinates.

![Schematic drawn from the numbers of the example, a diagram of the grid: the square cut into 4 by 4 small squares with a training input in the middle of each, and a new input within one eighth of the nearest.](diagram-grid-half-steps.png)

**Checked** (C3). 20,000 random points per grid were all within half a step,
and each grid had `grid_size ^ dimension` distinct points. By construction,
cannot fail.

> **Key takeaway.** To be near everything in a cube, you need points as the
> power of its dimension.

## 4. The split of a budget between the model and the data

Suppose the loss above its floor is a model term that falls as a power of the
model size plus a data term that falls as a power of the data size, and the
budget fixes model size × data size. The chapter
[Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md)
builds this up; here is the statement that uses two different exponents.

```lean
theorem with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers
    {param_cost data_cost param_power data_power : ℝ}
    {best_param_count best_data_count param_count data_count : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (best_param_count_pos : 0 < best_param_count)
    (best_data_count_pos : 0 < best_data_count)
    (param_count_pos : 0 < param_count) (data_count_pos : 0 < data_count)
    (same_budget : best_param_count * best_data_count = param_count * data_count)
    (in_the_ratio_of_the_powers :
      param_power * (param_cost / best_param_count ^ param_power)
        = data_power * (data_cost / best_data_count ^ data_power)) :
    param_cost / best_param_count ^ param_power + data_cost / best_data_count ^ data_power
      ≤ param_cost / param_count ^ param_power + data_cost / data_count ^ data_power := by
```

*Read aloud:* the best split is the one where each term times its own power is
the same.

**Why it is true.** The budget fixes a product of powers of the two terms
(`the_budget_fixes_a_product_of_powers_of_the_two_terms`), so the sum depends
on how the two terms are shared, and the share in the ratio of the powers is
the least. With equal powers this is the equal split
(`balanced_is_optimal_for_any_common_power`), and it keeps its shape when
both sizes are multiplied by one factor (`balanced_split_scales_together`).

**Checked** (C4, **measured**). Four choices of costs and powers: a search
over 200,001 splits agreed with the theorem to within 0.31 of one search step.
The control, the split with equal terms, was worse by 5.8, 11 and 14 percent
where the powers differ.

![Model term, data term and their sum against model size on log axes. The sum is lowest at the split of the theorem, to the right of the split where the two terms are equal.](budget-split.png)

> **Key takeaway.** The split is proved; the two powers you put into it are
> measured. It is not a law you have before a run.

## 5. Depth, width, steps and blocks

**Depth.** For the network of tent layers, from any input there is an input
within `1 / 2 ^ layer_count` where the output is any label you like.

```lean
theorem tent_layers_cover_within_one_over_two_to_the_layers
    (layer_count : ℕ)
    {input label : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1)
    (label_in_unit : label ∈ Set.Icc (0 : ℝ) 1) :
    let unit_interval := Set.Icc (0 : ℝ) 1
    let max_gap := 1 / 2 ^ layer_count  -- each layer halves the gap, starting from 1
    let is_close := fun (other_input : ℝ) => |input - other_input| ≤ max_gap
    let hits_label := fun (other_input : ℝ) =>
      APPLY_TENT^[layer_count] other_input = label
    ∃ other_input ∈ unit_interval,
      is_close other_input ∧ hits_label other_input := by
```

*Read aloud:* each layer halves how far you must walk to reach any label.

This is a law for the **nearest distance** of one fixed network, not for the
error of a model trained on a task. See
[Folds](../../connection-to-the-wind-tunnel/folds/README.md).

**Width.** For one input coordinate, a network with `piece_count` ReLU ramps,
with weights set by hand, is within `2 × slope_limit / piece_count` of any
function of that slope
(`ramps_follow_the_function_piece_by_piece`, in
[Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)).
A power law with exponent 1, against an exponential law in the depth of the
tent network. The two laws say different things, so do not compare their
numbers directly (**argued**).

**Steps of gradient descent**, on one parabola:

```lean
theorem a_step_of_gradient_descent_multiplies_the_gap_by_one_minus_the_step_times_the_sharpness
    (spread noise learning_rate gain : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2) :
    let best_gain := GET_BEST_GAIN spread noise
    let factor := 1 - learning_rate * GET_SHARPNESS spread noise   -- the same at every step
    let gain_after := TAKE_STEP spread noise learning_rate gain
    gain_after - best_gain = factor * (gain - best_gain) := by
```

*Read aloud:* every step multiplies the gap to the best weight by the same
number.

So after `steps` steps the gap is `factor ^ steps` times the first one
(`LinearDenoiser.after_many_steps_the_gap_is_the_factor_to_the_power_of_the_steps`).
It is an exponential fall when the size of the factor is under 1, known once
the sharpness is known.

**Blocks of training.** A block solved in closed form and added with a
shrinkage between 0 and 2 lowers the squared error by at least a known share of what it
fitted:

```lean
theorem a_stage_takes_shrinkage_times_two_minus_shrinkage_of_its_size_off_the_squared_error
    {Data : Type*} [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (residual fitted : Data)
    (fitted_lies_inside_the_residual : ‖fitted‖ ^ 2 ≤ inner ℝ residual fitted)
    {shrinkage : ℝ}
    (shrinkage_nonneg : 0 ≤ shrinkage) :
    ‖residual - shrinkage • fitted‖ ^ 2
      ≤ ‖residual‖ ^ 2 - shrinkage * (2 - shrinkage) * ‖fitted‖ ^ 2 := by
```

*Read aloud:* the squared error falls by at least `shrinkage × (2 -
shrinkage)` times the squared size of what the block fitted.

How much a block fits is not known before it is solved, so this gives no rate.

**The four laws, measured** (D1 to D4, one seed, predictions in
[PREDICTIONS-2.md](PREDICTIONS-2.md), all held).

- **Depth.** With 1 to 14 tent layers the reach was 1.00 times
  `1 / 2 ^ layers` at every depth, so the limit is tight. The control,
  `1 / 2 ^ (layers + 1)`, was broken at all 14.
- **Width.** With the same number of units, one hidden layer of ramps had
  error `1 / (2 × pieces)` on the distance to its knots (exponent 1.000, a
  quarter of the theorem's limit; by construction of the target) and exponent
  1.96 on `sin(5x)`. Both stayed under `2 × slope / pieces`. The control,
  `slope / (4 × pieces)`, was broken at all 14.
- **Steps.** The loss above its lowest value was `factor ^ (2 × steps)` times
  the first, to within a relative 4e-9, for factors 0.75 and -0.5. With factor
  -1.25 (the control) it grew 650,000 times in 30 steps.
- **Blocks.** Over twelve blocks of 8 random folds, shrinkage one half, the
  squared error fell from 164 to 3.8. Each fall was between 1.000 and 1.001
  times `0.75 × ‖fitted‖²`. The limit is nearly an equality here because the
  decay is small. With shrinkage 2.5 (the control) the error rose at all 12
  blocks.

![Four panels. (a) On a log scale the reach of the tent layers falls in a straight line on its limit, while the errors of the one-layer ramp networks bend as power laws. (b) The loss under gradient descent falls in straight lines at the factor squared per step. (c) The fall of the squared error at each block sits on its limit. (d) Shrinkage one half lowers the squared error, shrinkage 2.5 raises it.](depth-width-steps-blocks.png)

Panel (a) shows two shapes, exponential and power. The reach and the error are
different quantities.

**The slope you need** is not a scaling law, but the law needs it. You can read
it from the data before training:

```lean
theorem fitting_two_examples_needs_a_slope_of_their_rise_over_their_distance
    {Space Label : Type*} [PseudoMetricSpace Space] [PseudoMetricSpace Label]
    {model : Space → Label}
    {slope_limit : ℝ≥0}
    (model_is_no_steeper : LipschitzWith slope_limit model)
    {input other_input : Space} {label other_label : Label}
    (the_model_fits_the_first : model input = label)
    (the_model_fits_the_second : model other_input = other_label) :
    dist label other_label ≤ slope_limit * dist input other_input := by
```

*Read aloud:* a model that fits two examples is at least as steep as their rise
over their distance.

The largest such ratio over your pairs is a lower limit for the target slope,
not the slope itself. For a stack with a slope budget, the model slope is also
known before training
(`a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`,
[Real architectures](../real-architectures/README.md)).

## 6. Random inputs, and a smooth target

**Random inputs.** Draw the inputs independently and uniformly in the cube.
A small cube stays empty with a chance that can be written down, and when none
is empty every point is within one step of an input:

```lean
theorem random_inputs_leave_a_point_far_from_all_of_them_with_share_at_most_cells_times_missing
    {dimension count : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size) :
    let draws := Measure.pi fun _ : Fin count => UNIFORM_ON_CUBE dimension
    let cells := grid_size ^ dimension
    let miss  := 1 - ENNReal.ofReal (1 / grid_size) ^ dimension
    draws {inputs | ∃ point ∈ UNIT_CUBE dimension,
        ∀ sample, 1 / (grid_size : ℝ) < dist point (inputs sample)}
      ≤ cells * miss ^ count := by
```

*Read aloud:* the chance that some point of the cube is farther than
`1 / grid_size` from all of `count` random inputs is at most the number of small
cubes times the chance that one of them is missed by all draws.

**Why it is true.** One draw lands in a given small cube with chance
`1 / cells`; the draws are independent; there are `cells` small cubes to miss.
The limit is small once `count` is a few times `cells × log(cells)`, so the rate
is the grid's rate with a logarithm. When every point has an input within
`1 / grid_size`, a model that fits is within the two slopes over `grid_size`
(`a_model_that_fits_inputs_within_a_step_of_every_point_is_within_the_two_slopes_over_the_grid_size`).
This is about the largest miss over the cube, not the mean miss.

**Checked** (C5, held; **measured**). In 36 cases (dimensions 1 to 3, 2000 drawn
training sets each) the share of sets with an empty small cube was at most the
limit plus three standard errors. The control, the limit with twice the count,
was broken in 18.

**The measured exponent** (H1, **failed** in 3 and 4 dimensions). Real training inputs
are not on a grid. The largest distance from 200,000 test points to the
nearest of 100 to 30,000 random inputs (in one dimension it was computed
exactly), mean of five seeds:

| dimension | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| predicted band | 0.75 to 1.05 | 0.375 to 0.525 | 0.25 to 0.35 | 0.19 to 0.26 |
| measured exponent | 0.90 | 0.46 | **0.356** | **0.265** |

The exponents stayed close to `1 / dimension`, but in three and four
dimensions they came out slightly above the band. A logarithm was expected to
slow them down below `1 / dimension` (**recollected**). A possible reason it
did not: at small counts the corners of the cube are unusually empty, so the
curve starts high and falls fast (**argued**, not tested).

**A smooth target** (H2, held). For `sin(2π × coordinate)` averaged over the
coordinates, joined up by straight pieces on the grid and continued straight
past the outermost points, the fitted exponents were 2.08, 1.05 and 0.72 in
dimensions 1, 2 and 3: about `2 / dimension`. The law is for the worst target
of its slope, and a smooth target is not the worst. The continuation past the
edge matters: holding the value constant there would leave an error that falls
only as `1 / grid_size` (**argued**).

![Measured exponent against one over the dimension. The grid with the worst target sits on the line one over dimension, random inputs close to it, the smooth target near the line two over dimension.](exponent-against-dimension.png)

> **Key takeaway.** On a grid, `1 / dimension` is what you can count on without
> knowing more about the target. For the smooth target measured here the
> exponent was about twice that.

## 7. The width, when the readout is solved

Fix random features and solve for the readout. This is a trained network: each
block of [the model with a slope budget](../a-network-with-a-slope-budget/README.md)
is one. Suppose the target on the training inputs is an average of features,
`target = E[coefficient × feature]`, with `‖coefficient × feature‖ ≤ bound`.

```lean
theorem a_solved_readout_over_width_random_features_has_mean_squared_error_at_most_bound_squared_over_width
    {Draw : Type*} [MeasurableSpace Draw] (law : Measure Draw) [IsProbabilityMeasure law]
    {points : ℕ} (feature : Draw → EuclideanSpace ℝ (Fin points)) (coefficient : Draw → ℝ)
    (feature_measurable : Measurable feature) (coefficient_measurable : Measurable coefficient)
    {bound : ℝ} (their_product_is_bounded : ∀ draw, ‖coefficient draw • feature draw‖ ≤ bound)
    (target : EuclideanSpace ℝ (Fin points))
    (target_is_the_average :
      ∀ point, target point = ∫ draw, coefficient draw * feature draw point ∂law)
    (width : ℕ) (width_pos : 0 < width)
    (solved : (Fin width → Draw) → Fin width → ℝ)
    (the_solved_weights_are_the_best :
      ∀ (chosen : Fin width → Draw) (weights : Fin width → ℝ),
      ‖∑ j, solved chosen j • feature (chosen j) - target‖ ^ 2
        ≤ ‖∑ j, weights j • feature (chosen j) - target‖ ^ 2) :
    ∫ chosen, ‖∑ j, solved chosen j • feature (chosen j) - target‖ ^ 2
        ∂(Measure.pi fun _ : Fin width => law)
      ≤ bound ^ 2 / width := by
```

*Read aloud:* averaged over the draw of the features, the squared training error
of the best readout is at most `bound ^ 2 / width`.

**Why it is true.** Giving feature `j` the weight `coefficient / width` makes the
model a mean of independent draws whose average is the target, and such a mean
misses by at most `bound ^ 2 / width` in mean square. The solved weights are no
worse. So the squared error has exponent at least 1 and the error itself at
least 1/2, in any dimension. This is the Monte Carlo rate of Maurey and Barron
and of random features (**recollected** as names). It is an upper limit, for the
training inputs, for targets that are such averages. It is not about test error
and not about a network whose features are trained.

**Checked** (C6, **measured**). Random cosine features, 500 inputs in 20
dimensions, 200 draws: the mean squared error was under the limit at every width
from 10 to 640. The control, `bound ^ 2 / (1000 × width)`, was predicted to be
broken at every width and **failed**: it was broken at widths 10 to 320 and not
at 640. The check also does not show that the limit is close: it is 45 to 430
times above the error at widths 10 to 320. The fitted exponent (H6) was 10.8,
but the last width, 640, has more features than there are inputs and fits them
exactly; from 10 to 320 the exponent is about 1.7 (read off the two ends).

## 8. Real data: MNIST

**The dimension the digits fill** (H3, held). If the inputs filled all 784
pixel dimensions, the distance to the nearest neighbour would barely fall with
more data. It fell steadily: the mean distance from 2000 test digits to the
nearest training digit (Euclidean, pixels in [0, 1]) went from 5.61 at 1000
digits to 4.26 at 60,000. The fitted exponent 0.067 gives a dimension of
**about 15**, the **intrinsic dimension** of the data. The estimate is rough: it
reads one number from one distance and one range of counts.

![Mean nearest distance against count of training digits on log axes. The points fall on a straight line of dimension 15, far from the nearly flat line for dimension 784.](mnist-nearest-distance.png)

**The learning curves** (H4, held, one seed). Two recipes with nothing to
tune: one nearest neighbour, and ridge regression on 2000 fixed random fold
features (one linear solve). Test error on 10,000 digits:

| training digits | 500 | 1000 | 2000 | 4000 | 8000 | 16000 | 32000 | 60000 |
|---|---|---|---|---|---|---|---|---|
| nearest neighbour | 0.150 | 0.117 | 0.089 | 0.068 | 0.056 | 0.042 | 0.036 | 0.031 |
| ridge on random folds | 0.179 | 0.198 | 0.157 | 0.095 | 0.068 | 0.060 | 0.056 | 0.053 |

The fitted exponents were 0.33 and 0.32, above `1 / 15` = 0.067 and far above
`1 / 784` = 0.0013. The predicted band, 0.2 to 0.5, held. The prediction also
said "closer to `1 / 15` than to `1 / 784`": that part was easy to satisfy,
since any exponent above about 0.034, halfway between the two, passes it. The
share of wrong digits is not the quantity of the theorem, and the digits are
not a grid, so the comparison with `1 / 15` is only a rough one. The
ridge curve also rose between 500 and 1000 digits, near where the count meets
the number of features: the shape of
[double descent](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
(**argued**), so one power law is a poor description of it.

![Test error against training digits on log axes. Both curves fall with exponent near one third, much faster than the dashed slope one over fifteen and the dotted slope one over 784. The ridge curve has a bump at 1000 digits.](mnist-learning-curves.png)

**Width** (H5, held, one seed; **not proved**). The ridge model at 60,000
digits with 125, 250, 500, 1000, 2000 and 4000 features had test errors 0.150,
0.117, 0.095, 0.070, 0.053 and 0.039, falling at every doubling, with fitted
exponent 0.39.

![Test error against number of random fold features on log axes, falling steadily with exponent 0.39.](width-curve.png)

**Why the digits fall faster than one over fifteen** (H7 and H8, held; one seed).
The law bounds the height of the miss of a target with a slope limit. The share
of wrong digits is a different quantity. On the same 2000 test digits and the
same nearest training digit, the mean miss of two targets of slope at most one
in pixel distance (a random projection; the distance to a fixed image; 20 of
each) fell with exponents 0.064 and 0.094, near `1 / 15`, while the share of
wrong labels fell with exponent 0.32 (**measured**). So the digits do not
contradict the dimension: a label is wrong only when a digit of another class is
nearer than every digit of its own, and that happens in a share of cases that
the law says nothing about. Why that share has the exponent it has, and not
another, is **open**.

![Left: squared training error of a solved readout against its width, under the limit bound squared over width; the value at width 640, 2e-31, is off the scale and drawn as a triangle on the floor of the axis. Right: the share of wrong digits falls much faster than the miss of two targets with a slope limit on the same digits.](width-and-digits-exponents.png)

> **Key takeaway.** Real data has a much smaller dimension than its pixel
> count, and its error can fall much faster than the worst case. Both are
> measured, not known before the run.

## 9. What to do with it

- Estimate the dimension your data fills before you plan data: fit the fall of
  the nearest-neighbour distance against the count (**measured** on MNIST, rough).
- Read `2 ^ dimension` as the data it takes to halve the worst-case limit
  (**proved** for a grid). At dimension 15 that would be 32,768 times
  (**argued**: the theorem is about a grid in a cube, and 15 is an estimate from
  Euclidean distances between digits). Do not read it
  as what your error will do: on MNIST the error halved far sooner
  (**measured**).
- Fit your own learning curve on a few sizes before you buy data (**argued**):
  the exponent of the test error is not given by the dimension.
- Where the data is high-dimensional and the target can be steep, do not count
  on more data helping fast: the guarantee improves slowly (**proved**, for a
  grid), and no method does better for the worst target (**proved**).
- Do not count pixels. Count the dimension the data fills (**measured**).
- Split a budget between model and data only after you have measured both
  exponents: give each term times its power the same value (**proved** for the
  two-term form of section 4).
- Do not expect depth and width to scale alike: for the constructions here depth
  gives an exponential law and width a power law (**proved**, for those
  networks only).
- Compute the largest rise over distance between your examples before
  training: a model that fits them cannot be flatter (**proved**).

## How this meets the squiggly line

The law is the book's picture. A vertical error is at most a slope times a
horizontal distance. The slopes come from the model and the task. The distance
comes from how densely the data covers the inputs, and on a grid that is half a
step. The exponent is only the rate at which half a step shrinks when you add
points, which is `count ^ (-1 / dimension)`.

## What is not shown

- The upper and lower limits are for the **worst** target of a given slope, in
  the supremum distance, with a model that fits exactly. Noisy labels are not
  covered.
- The law does not predict a learning curve. On MNIST the measured exponents
  were 0.33 and 0.32 for wrong digits, far from one over the measured dimension
  (0.067). The measured account in section 8 does not derive 0.33.
- It is not the law of language models. Those report power laws of the loss in
  the number of parameters, the data and the compute (**recollected**: Kaplan
  and others [@kaplan2020scaling]), and a best split between model size and data
  (**recollected**: Hoffmann and others [@hoffmann2022chinchilla]). Their
  exponents are fitted to runs, not derived.
- The link between the data exponent of a network and the dimension of the data
  manifold is **recollected** from the literature, not proved here.
- The exponent for the width is proved for solved readouts on training inputs
  only. Nothing here derives one for test error, for a network with all layers
  trained, or for compute. What stands in the way: the features then move with
  the training, so they are no longer independent draws.
- MNIST results are one data set, one seed, two simple recipes.

## Key takeaways

- **The data exponent in the limit for the worst target on a grid is
  `1 / dimension`, known before a run** (proved as an upper limit). It does not
  predict your learning curve.
- Real data fills far fewer dimensions than its pixels (measured: about 15 of
  784).
- The test error on MNIST fell with exponent about 0.33, not 0.067 (measured,
  one seed), so the exponent you will see is not known in advance.
- One prediction failed: random inputs in 3 and 4 dimensions gave exponents
  0.356 and 0.265, just above the predicted bands. One control of the second
  notebook also failed (C6, the width of a solved readout, section 7).

## Run it yourself

The notebook checks the law on grids (C1, C2), the grid and the count (C3),
the budget split (C4), random inputs, a smooth target, MNIST's nearest
distances, two learning curves and a width curve (H1 to H5), and the laws of
section 5 (D1 to D4). It uses the CPU
and took under a minute on one machine. MNIST must be on disk. From the
repository root:

```bash
python -m jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=3600 book/connection-to-the-shape-of-a-network/scaling-laws/scaling_laws.ipynb
```

The checks of random inputs, of the solved readout and of the two exponents on
the digits (C5, C6, H6 to H8) are in the second notebook:

```bash
python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/scaling-laws/scaling_limits.ipynb
```

## Check yourself

1. Data fills 5 dimensions, both slopes are 2, and you have 100,000 inputs on a
   grid. What is the limit on the error?
2. You want half that limit. How much more data?
3. Two terms have powers 0.5 and 0.25. How large is the model term against the
   data term at the best split?

**Answers.** 1. `grid_size` = 100,000 ^ (1 / 5) = 10, so the limit is
(2 + 2) / 20 = 0.2, by
`a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size`.
2. 32 times, by
`halving_the_error_limit_needs_two_to_the_dimension_times_the_data`.
3. Half as large: 0.5 × model term = 0.25 × data term, by
`with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`.

## Our contributions

The laws are known; this page gathers them, proves some in Lean and measures them, with one band of predictions that failed.

- **Negative result.** For random inputs, the exponent of the largest nearest distance was predicted to lie in 0.25 to 0.35 in three dimensions and 0.19 to 0.26 in four. It was 0.356 and 0.265, mean of five seeds. **failed**.
- **New measurement.** On MNIST the nearest training distance fits an intrinsic dimension of about 15, and the test error falls with exponent 0.33 for one nearest neighbour and 0.32 for ridge regression on random folds, far above `1 / 15`. One seed. **measured**.
- **New proof in Lean.** No method beats the `1 / dimension` rate on the worst target, random inputs cover the cube at that rate up to a logarithm, and a solved readout over random features has squared training error at most `bound ^ 2 / width`; the proofs checked by Lean (`no_method_beats_the_slope_over_twice_the_grid_size_on_the_worst_target`, `a_solved_readout_over_width_random_features_has_mean_squared_error_at_most_bound_squared_over_width`) were written for this book. **proved**.
- **New proof in Lean.** The `1 / dimension` upper limit for a Lipschitz target on a grid, and the best split of a budget between two power law terms; the proofs checked by Lean (`a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size`, `with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`) were written for this book. **proved**.
- **Known.** The curse of dimensionality for Lipschitz interpolation: the error falls as the count of data to the power `-1 / dimension`.
- **Known.** Fitted scaling laws of language models and the compute-optimal split of a budget (Kaplan and others, 2020; Hoffmann and others, 2022).

## Bibliography

- [@hoffmann2022chinchilla]
- [@kaplan2020scaling]
