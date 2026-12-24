# A network with a slope budget

**Proofs:** [`SlopeBudget.lean`](SlopeBudget.lean), [`StagewiseTraining.lean`](StagewiseTraining.lean) and [`NormCertificate.lean`](NormCertificate.lean), built on [`RealArchitectures.lean`](../real-architectures/RealArchitectures.lean) and [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean).
**Experiments:** [`stagewise_training.ipynb`](stagewise_training.ipynb) (the model of the page) and [`slope_budget.ipynb`](slope_budget.ipynb) (the network trained by Adam), with the predictions [first](PREDICTIONS.md), [second](PREDICTIONS-2.md) and [third](PREDICTIONS-3.md), and [`rules_and_certificate.ipynb`](rules_and_certificate.ipynb) (sections 10 and 11) with its [predictions](PREDICTIONS-rules.md).
**Added on 23 Dec 2026:** the proofs [`WindowAttention.lean`](WindowAttention.lean), [`ReadoutByCrossEntropy.lean`](ReadoutByCrossEntropy.lean), [`ConvolutionNorm.lean`](ConvolutionNorm.lean) and [`RoundingAndBackwards.lean`](RoundingAndBackwards.lean); the notebooks [`window_attention_limit.ipynb`](window_attention_limit.ipynb), [`readout_and_convolution.ipynb`](readout_and_convolution.ipynb), [`lookup_by_key.ipynb`](lookup_by_key.ipynb) and [`cap_on_characters.ipynb`](cap_on_characters.ipynb), with their [predictions](PREDICTIONS-4.md).
**In the repository:** the two notebooks, [`slope_budget_tools.py`](slope_budget_tools.py), the results ([stagewise](stagewise_training_results.json), [stored long run](slope_budget_results.json), [checks](slope_budget_checks_results.json)) and the figures, in the folder of this page.

> **Why it matters.** Anyone can make a model. This one is built to remove some
> of the guesswork: its promises hold for every setting of its weights (with the
> norm limits kept), and it is trained by one linear solve per block, with no
> learning rate. Width, depth and budget remain choices.
>
> **The price, up front** (**measured**). On MNIST the model trained by solves
> got 0.956 of clean test inputs right and **certified none** at radius 0.5, 1.0
> or 1.58. The network of the same budget trained by Adam for the radius got
> 0.902 clean and certified 0.741, 0.486 and 0.165; the network with no limit got
> 0.970 and has no certificate. As a character model the solves reached a
> validation loss of about 2.61, against 1.337 for Adam with the limits, 1.020
> without them and 0.858 for a transformer (nanoGPT).
>
> **Where it fits.** An application of the book's tools to a whole model, not a
> further step in the argument for the three claims. It follows
> [Real architectures](../real-architectures/README.md) and uses its slope budget.

The idea in three sentences. Do not formalise a trained network. Fix a way of
building a network such that a list of promises holds for every setting of its
weights, prove each promise once, and let training choose among the networks
that keep them. Then measure what the promises cost. These are established ideas:
**Lipschitz networks**, **invertible residual networks**, the **certified
radius** of Lipschitz-margin training, **spectral normalisation**, and
**stagewise additive modelling** (gradient boosting with random features and
ridge regression). Nothing here is claimed as new, except that the chain is
machine-checked from the block to the certificate.

![Schematic drawn by the notebook stagewise_training.ipynb. Top: the stream holds the input and a running prediction; a block applies a fixed matrix, the fold, a solved matrix, and adds its share to the prediction. Bottom: a block is trained by one pass of sums, one linear solve, a division by the norm, and is then frozen.](diagram-stagewise.png)

**What was run.** One seed for every number, except the three seeds of G2 and
of the character model trained by solves (section 9). From 23 Dec 2026 each run
on the graphics card was capped at 5 minutes (set by the author); the two
character-model runs of section 9 made before that took 38 and 55 minutes. The
cap cut: width 2048 and 16 blocks (the model of the page has 1024 and 8), attacks
of more than 40 steps and one restart, the extra decay runs, every 64-block
network (H6, the 64-block gradient check), plain gradient descent (H5) and most of
the attention runs. A longer run of the Adam network, stopped after its check
C2, left all its accuracies and those two checks; they are quoted as **stored
run**. The second notebook trained budgets 0, 0.5, 1 and the twin again and got
the stored accuracies exactly.

**Markers.** **proved** (a Lean theorem, named), **measured** (a notebook),
**argued** (reasoning written here, not in Lean), **recollected** (from the
literature, not checked here), **failed** (a prediction that did not hold),
**open**. Lines named C and T check a statement and have a control that should
fail; lines named H and G are hypotheses that no theorem proves. A measured
slope (**Lipschitz constant**) is the largest ratio found, so it is a lower
estimate.

## The questions a practitioner asks

| The question | The answer in this model | Status |
|---|---|---|
| What learning rate? Which optimiser? What schedule or warm-up? | None. Each block is one linear solve, and the solved weights are the best ones for that block, before they are divided by their norm. | **proved** (`weights_that_solve_the_normal_equations_are_the_best_weights`), **measured** (T1) |
| Will training diverge? | No: a block added with any shrinkage between zero and two never raises the **training** squared error. That says nothing about test error. | **proved** (`a_block_fitted_by_ridge_regression_never_raises_the_squared_error`) |
| How should the block scale or the initialisation be set? | `budget / depth`; every scale the budget allows is safe up to two, and the fixed matrices are scaled to a norm of one. | **proved** (`the_shrinkage_of_a_capped_block_is_between_zero_and_its_scale`, `a_matrix_divided_by_its_norm_when_above_one_does_not_stretch`) |
| How many epochs? When do I stop? | One pass over the data per block. The error after each block is known; stop where the held-out error stops falling, read from one run. In our 8 blocks it had not stopped. | **proved** that one run gives every smaller depth; the rule stopped at 24 blocks in a later run (section 10), **measured** |
| What batch size? | It does not matter beyond rounding: the solve uses sums over the examples. | **argued**, **measured** (T3: relative difference 5.5 × 10⁻⁷) |
| How deep? | With the budget split over the blocks, any depth keeps the slope limit; one run gives the model of every smaller depth at the same scale per block. | **proved** (`the_first_layers_of_a_stack_do_not_depend_on_the_later_ones`) |
| How wide? | Not answered by a theorem. Wider fits more per block and the solve costs the cube of the width. Up to 4096 every doubling still helped, so take the widest you can afford. | **measured** (section 10) |
| What weight decay? | The decay of the solve, by one fixed rule, not shown to be the best. The best decay for a readout is the noise squared over the target squared on the page [A tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md). | **proved** there, not for this stack |
| How steep may the model be (the budget)? | At least what the data forces, read before training. On MNIST that asks nothing, so the budget is still a choice. At a fixed gap, every unit of budget divides the certified radius by `e`. A rule on held-out error is in section 10. | **proved** as a necessary condition; the rule is **measured** |
| Is my data contradictory? | The same pass over pairs shows the pairs no model of that slope can fit. See [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md). | **proved** |
| How much data do I need? | On a grid of inputs the error limit falls like one over the count to the power one over the dimension, so halving it takes `2 ^ dimension` times the data (`a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size`, [Scaling laws](../scaling-laws/README.md)). | **proved** for a grid of inputs |
| How far can an input move before the answer changes? | Not within `gap / (sqrt(2) × e^budget)`. For the model of the page this radius is small: median 0.06, and **no** test input is certified at 0.5 or above. | **proved**, **measured** (nearly useless for this model) |
| Will float16 or 8-bit weights change the answer? | The stream moves by at most `depth × e^budget × rounding error`; an answer can still change or lose its certificate. In 8 bits, the share certified even at radius 0 after the rounding margin fell from 0.94 to 0.79 (2000 inputs). | **proved** for the blocks and the readout (the input not covered); **measured** |
| Do gradients explode or vanish with depth? | Training uses none. For fine-tuning by backpropagation the gradient stays within `[1 - budget, e^budget]`, for a budget of at most one. At budget 1, that of the model of the page, the lower end is 0 and says nothing. | **proved** |
| Can the features be traced back to the input? (Not the class.) | Yes: every block with scale below 1 runs backwards by repeated subtraction. | **proved** for a block, **measured** for the stack |
| How much can one token of the context change a prediction? Which tokens can matter at all? | At most twice the slope times the distance of the two embeddings; only the tokens in the window. The number is loose, and for the model trained by solves it says nothing (3.1 million nats). Not for the attention block of section 9. | **proved** for the convolution blocks (section 9), **measured** |
| Does it give the same result every time? | Up to the fixed draws of the first matrices: 0.09 points of accuracy over three draws. | **measured** (G2) |
| Does a bigger model beat a smaller one? | More blocks at the same scale: never worse on the training squared error. | **proved** on training error; new data **measured** (the character loss rose after 2 or 3 blocks); width not run |
| Is the answer right? What will the model say? | Not answered. The promises bound how far an answer can move, not what it is. | not answered |
| Which features are best? | Not answered: the features are fixed draws, not learned. This is the price of the recipe. | **measured** (G1) |
| Cross-entropy or squared error? | The blocks use squared error. A readout can be trained with cross-entropy afterwards with no step size (section 2). | **proved** (descent), **measured** (0.967 against 0.956) |

## The promises

| promise | in plain words | holds for | status | what was seen |
|---|---|---|---|---|
| Certificate | No nudge below `gap / (readout slope × e^budget)` changes the answer. | every weight, frozen model | **proved** | 0 answers changed inside the radius; the median radius of the model of the page is only 0.06 |
| Branch slope | A branch is at most as steep as its scale. | every weight with norms at most 1 | **proved** | largest measured 0.99 of the scale |
| Pieces | Some pieces can go into a block without spending slope: a gate from two folds, sorting a pair, the nearest point of a convex set. | every input (the gate: numbers not negative) | **proved** for each piece alone | the window-attention block built from them measured 9.7 times its scale (section 9): **its certificates are invalid** |
| Rounding | Rounding in the blocks moves the output by at most `depth × e^budget × error per block`. | every weight | **proved** | 0 inputs above the limit |
| Backwards | A block with scale below 1 can be run backwards. | scale below 1 | **proved** | 5 rounds to 10⁻⁵ pixels |
| Gradient range | The gradient through the stack stays in `[1 - budget, e^budget]`. | budget at most 1 | **proved** | 0 of 2000 inputs outside |
| Training | A block never raises the training squared error. | shrinkage between 0 and 2 | **proved** | 8 of 8 blocks |

## 1. The certificate

**In plain words.** The **gap** is the score of the winning class minus the
score of another class. It is a vertical distance. If the gap cannot fall
faster than a known slope, you have to move the input at least `gap / slope`
before it reaches zero. That is a horizontal distance, and it is a lower limit
on the distance to the boundary. This is the picture of the book.

The result rests on `a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`
([Real architectures](../real-architectures/README.md)), which rests on
`residual_stack_slope_is_at_most_compound_growth`
([Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md)),
and on the lemma `a_nudge_within_the_certified_radius_does_not_change_the_winner`.

```lean
theorem a_stack_with_a_slope_budget_keeps_its_answer_within_margin_over_slope
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {Class : Type*}
    (readout : Space → Class → ℝ)
    (winner other : Class)
    {readout_gap_slope : ℝ≥0}
    (readout_gap_is_no_steeper :
      LipschitzWith readout_gap_slope
        (fun features => readout features winner - readout features other))
    (input nudged_input : Space) :
    let stack  := RUN_RESIDUAL_LAYERS branches layer_count
    let margin := readout (stack input) winner - readout (stack input) other
    let slope  := readout_gap_slope * Real.exp budget
    slope * dist input nudged_input < margin →
      readout (stack nudged_input) other < readout (stack nudged_input) winner := by
```

*Read aloud:* if each of `layer_count` branches has its share of the budget, and
the gap of the readout is at most `readout_gap_slope` steep in the features,
then no nudge smaller than the margin divided by `readout_gap_slope × e^budget`
lets the other class overtake the winner.

**Why it is true.** The stack stretches a distance by at most `e ^ budget`. The
readout stretches it by at most `readout_gap_slope`. So the gap moves by at most
the product times the nudge, and while that is below the margin the gap stays
positive.

**How pessimistic.** `e ^ budget` is an upper limit. The limit
`(1 + budget / depth) ^ depth` is also proved
(`residual_stack_slope_is_at_most_compound_growth`) and is a little smaller. The
true slope is smaller again: for the Adam network at budget 4 the largest slope
found was 19.6, against 54.6 (**measured**, stored run).

**By hand.** One input, one block with budget 0.5:
`feature = x + 0.5 × |x − 1|`, which is at most 1.5 steep. Two classes with
scores `feature − 0.5` and `0.5 − feature`, so the gap is `2 × feature − 1` and
the readout slope is 2. At `x = 2` the feature is 2.5 and the gap is 4. The
certified radius is `4 / (2 × e^0.5) = 4 / 3.30 = 1.21`. The gap really reaches
zero at `x = 0`, a distance of 2. The certificate is true and loose.

![Schematic drawn by the notebook slope_budget.ipynb from the numbers of the example: the gap against the input, the line of steepest fall 3.30 from the point, the certified radius 1.21 and the true distance 2.](diagram-certificate.png)

The model has a lift, blocks with a share of the budget each, and a readout:

![Schematic of the model drawn by the notebook slope_budget.ipynb, with the list of promises above it.](diagram-model.png)

**On the Adam network** (C2, **measured**, stored run, 200 steps and four
restarts). Projected gradient inside `0.99 × radius` changed **0** answers for
all five budgets (median radius 1.03 at budget 0.5). The control is the twin,
with no limit on its weights, and the same formula: the attack changed **1800 of
1800** answers. At 3 times the radius all answers changed for budgets 0, 0.5, 1
and 2, so there the certificate is within a factor 3 of this attack.

**On the model of the page** (C2, **measured**, 40 steps, one restart). 0 of
1875 answers changed inside `0.99 × radius`, and 0 at 3 and at 10 times the
radius. The median radius is 0.06, so the certificate is very loose here (or
the attack too weak). The control, a copy with its solved matrices rescaled to
norm 50 and the same formula, lost 1852.

**Under the same attack** (H4, held; **measured**, 40 steps, one restart, 2000
inputs). At radius 1.58 the Adam network with budget 0.5 kept 31.2% and the
twin 9.7%, a difference of 21.5 points against a threshold of 20.

![Left: certified accuracy and accuracy under attack against radius for budgets 0, 0.5 and 1, and the twin under attack. The attack curves lie on or above the certified curves. Right: clean and certified accuracy of the stored run against budget.](certified-accuracy.png)

> **Key takeaway.** The certificate is the gap over the slope. It never failed
> and it pays `e^budget`. Always report the gap beside the radius.

## 2. Training by one solve per block

**In plain words.** The stream is `[input, prediction]`. A block computes
features with a fixed random matrix and the fold, solves for the weights that
best predict what is still wrong, divides that matrix by `max(1, its norm)`, and
adds `budget / depth` times its output to the prediction. There is no learning
rate, schedule, warm-up, optimiser or number of epochs.

```python
prediction = zeros(batch, 10)
for block in blocks:
    features   = (cat([x, prediction], 1) @ block.first.T + block.bias).abs()   # first: fixed, norm 1
    solved     = solve(F.T @ F + decay * eye, F.T @ (target - prediction)).T    # sums over one pass
    second     = solved / max(1, largest_singular_value(solved))
    prediction = prediction + scale * features @ second.T
```

The bias of each unit is `-first @ [anchor, 0]` for a random training image, so
every fold sits at a data point. The decay is `0.001 × trace(F.T @ F) / width`.
Both rules were written before the run.

```lean
theorem weights_that_solve_the_normal_equations_are_the_best_weights
    {Weights Data : Type*}
    [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (features : Weights →ₗ[ℝ] Data)
    (residual : Data)
    {decay : ℝ}
    (decay_nonneg : 0 ≤ decay)
    (solved : Weights)
    (normal_equations :
      ∀ direction,
        inner ℝ (residual - features solved) (features direction)
          = decay * inner ℝ solved direction)
    (other : Weights) :
    ‖residual - features solved‖ ^ 2 + decay * ‖solved‖ ^ 2
      ≤ ‖residual - features other‖ ^ 2 + decay * ‖other‖ ^ 2 := by
```

*Read aloud:* weights that satisfy the normal equations give a squared error
plus decay no larger than that of any other weights.

**Why it is true.** The objective is a bowl. At the solved weights its slope is
zero in every direction, so a move only adds the squared size of its predictions
and `decay` times its own squared size.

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

*Read aloud:* subtracting `shrinkage` times the fitted part takes at least
`shrinkage × (2 − shrinkage) × ‖fitted‖²` off the squared error.

```lean
theorem a_block_fitted_by_ridge_regression_never_raises_the_squared_error
    {Weights Data : Type*}
    [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (features : Weights →ₗ[ℝ] Data)
    (residual : Data)
    {decay : ℝ}
    (decay_nonneg : 0 ≤ decay)
    (solved : Weights)
    (normal_equations :
      ∀ direction,
        inner ℝ (residual - features solved) (features direction)
          = decay * inner ℝ solved direction)
    {shrinkage : ℝ}
    (shrinkage_nonneg : 0 ≤ shrinkage)
    (shrinkage_le_two : shrinkage ≤ 2) :
    ‖residual - shrinkage • features solved‖ ^ 2 ≤ ‖residual‖ ^ 2 := by
```

*Read aloud:* for any shrinkage between zero and two, a block fitted by ridge
regression does not raise the squared error.

**Why it is true.** At the solved weights the residual overlaps the fitted part
by at least the fitted part's own squared size
(`what_ridge_regression_fits_lies_inside_the_residual`). Expanding the square
then gives the drop. Dividing the matrix by its norm leaves a shrinkage between
zero and the scale (`the_shrinkage_of_a_capped_block_is_between_zero_and_its_scale`)
and a matrix that does not stretch
(`a_matrix_divided_by_its_norm_when_above_one_does_not_stretch`).

**By hand.** Two examples, residual `(3, 1)`, one feature `(1, 1)`, decay 2. The
weight is `(1×3 + 1×1) / (1 + 1 + 2) = 1`, so the fitted part is `(1, 1)`. With
shrinkage a half the new residual is `(2.5, 0.5)`. The squared error goes from
10 to 6.5, a drop of 3.5, at least `0.5 × 1.5 × 2 = 1.5`.

![Schematic drawn from the numbers of the example: the residual (3, 1), the fitted part (1, 1), half of it, and the new residual (2.5, 0.5).](diagram-one-block.png)

**On the model of the page** (**measured**).

- T1, held. In block 1 the normal equations hold to a relative 2.8 × 10⁻¹⁵, and
  none of 400 random moves lowered the objective (12,770). Control: weights
  solved with 100 times the decay give 14,060.
- T2, held. The drop over the proved limit was between 1.001 and 1.002 in all 8
  blocks. No shrinkage up to 2 raised the error. Control: 2.5 raised it.
- T3 (**argued**), held. Batches of 1 and of 64 gave solved weights within
  5.5 × 10⁻⁷ (relative, on 10,000 images). Control: one batch left out moved
  them by 0.04.

The solved matrices had norms between 2.1 and 2.6, so the shrinkage actually
used was 0.048 to 0.060, under half the scale of 1/8. The training squared
error fell from 60,000 to 31,535.

![Left: training and test error against the number of blocks. Middle: squared error after each block beside the proved limit. Right: squared error against shrinkage for blocks 1 and 8, below the starting error up to shrinkage 2 and above it after.](stagewise-error.png)

> **Key takeaway.** A block cannot make the training squared error worse, so
> there is nothing to tune for stability.

### A readout by cross-entropy with no step size

**In plain words.** The blocks are frozen, so the readout is a linear map of fixed features and the
cross-entropy is convex in it. It can still be trained with no learning rate. For one example, changing the
scores by `h` raises the cross-entropy by at most its slope along `h` plus a quarter of `‖h‖²` (Hoeffding's
lemma for the class the softmax draws). That is a quadratic in the change of the weights, and its minimum is
one linear solve with the same matrix `X'X / 2` at every step. The standard names are the quadratic upper
bound of Böhning and a majorise-minimise step; neither is new.

```lean
theorem a_readout_step_that_solves_the_quadratic_bound_never_raises_the_cross_entropy
    {Weights Example Class : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [Fintype Example] [Fintype Class] [DecidableEq Class] [Nonempty Class]
    (features : Weights →ₗ[ℝ] (Example → Class → ℝ))
    (answers : Example → Class)
    (weights step : Weights)
    {damping : ℝ}
    (damping_nonneg : 0 ≤ damping)
    (step_solves_the_normal_equations : ∀ direction : Weights,
      (∑ sample, ∑ label,
        (features step sample label / 2
          + (GET_PROBABILITY (features weights sample) label
              - if label = answers sample then 1 else 0))
          * features direction sample label)
        + damping * inner ℝ step direction = 0) :
    let loss := fun any_weights : Weights =>
      ∑ sample, -GET_LOG_PROBABILITY (features any_weights sample) (answers sample)
    loss (weights + step)
      ≤ loss weights - (∑ sample, ∑ label, features step sample label ^ 2) / 4 := by
```

*Read aloud:* a step that solves the normal equations of the bound, with a damping that is not negative,
lowers the summed cross-entropy by at least a quarter of the summed squares of the score changes.

**Why it is true.** The bound holds for each example
(`the_cross_entropy_rises_by_at_most_its_slope_plus_a_quarter_of_the_squared_change`), and at the solved step
the slope is minus half the summed squares, less the damping.

**Measured** (one seed; [`readout_and_convolution.ipynb`](readout_and_convolution.ipynb), predictions in
[PREDICTIONS-4.md](PREDICTIONS-4.md)). The readout was fitted on a constant, the input and the prediction of a
rebuilt model of the page. R1, held: the training loss fell at all 300 steps (from 2.303 to 0.058 nats per
image, 10 s). R2, held: test accuracy 0.9672 against 0.9562 for the model's own squared-error prediction. The
control did not break: steps 8 times longer raised the loss 0 times, so the monotone fall alone says little
about how tight the bound is. 300 steps and the damping are fixed choices made before the run, and the steeper
readout changes the certificate, which was not measured for it.

![Left: training cross-entropy against the step, for the step of the theorem and for one 8 times longer. Right: test accuracy of the cross-entropy readout against the step, above the squared-error prediction of the model.](readout-by-cross-entropy.png)

## 3. One run gives every depth

```lean
theorem the_first_layers_of_a_stack_do_not_depend_on_the_later_ones
    {Space : Type*} [NormedAddCommGroup Space]
    {branches other_branches : ℕ → Space → Space}
    (layer_count : ℕ)
    (the_branches_agree_below :
      ∀ layer_index, layer_index < layer_count →
        branches layer_index = other_branches layer_index) :
    RUN_RESIDUAL_LAYERS branches layer_count
      = RUN_RESIDUAL_LAYERS other_branches layer_count := by
```

*Read aloud:* two stacks whose branches agree below `layer_count` are the same
stack up to `layer_count`. The graph of section 2 (left panel) shows the error at
every depth, read from one run.

**Why it is true.** A block is fitted after the blocks below it and never changes
them.

**The fine print.** The cut model has the same scale per block, so its total
budget is smaller. It is not the model you would train with that depth and the
whole budget.

**Measured** (T4, held). Models trained with 2, 4 and 6 blocks at scale 1/8
differ from the 8-block model cut there by exactly 0.0. Control: 2 blocks at
scale 1/2 differ by 0.39. The draws of a block do not depend on the depth, so the
0.0 is true by construction: it checks that the code repeats itself.

**The depth rule** (G5, held). Test error after each block: 0.0552, 0.0499,
0.0464, 0.0468, 0.0453, 0.0447, 0.0445, 0.0438. It was lowest at the last block,
and the rule "stop when the last 4 blocks gained less than 0.1 points" never
fired in 8 blocks. The rule was therefore not tested. Choosing a depth on the
test set and reporting the test error would also be selection; hold some data
out.

> **Key takeaway.** Train as deep as you can afford once, then read the depth.

## 4. The budget, read from the data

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

*Read aloud:* a model that gives two inputs their two labels needs a slope of at
least the distance of the labels over the distance of the inputs.

```lean
theorem a_stack_with_a_slope_budget_fits_two_examples_only_if_e_to_the_budget_covers_their_rise_over_their_distance
    {Space Label : Type*} [NormedAddCommGroup Space] [PseudoMetricSpace Label]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {readout : Space → Label}
    {readout_slope : ℝ≥0}
    (readout_is_no_steeper : LipschitzWith readout_slope readout)
    {input other_input : Space} {label other_label : Label}
    (the_model_fits_the_first :
      readout (RUN_RESIDUAL_LAYERS branches layer_count input) = label)
    (the_model_fits_the_second :
      readout (RUN_RESIDUAL_LAYERS branches layer_count other_input) = other_label) :
    dist label other_label
      ≤ readout_slope * Real.exp budget * dist input other_input := by
```

*Read aloud:* a stack with a budget can fit two examples only if the readout
slope times `e^budget` times their distance reaches the distance of their labels.

The score of a class is no steeper than its row of the readout
(`a_score_is_no_steeper_than_its_readout_row`). Here the readout takes the
prediction part of the stream, so its slope is 1, two one-hot labels are
`sqrt(2)` apart, and the least budget is `log(sqrt(2) / nearest distance)`.

**Measured** (T5, held). Over all pairs of the 60,000 training images, the
nearest pair with different labels is a 1 and a 7 at distance 2.40. The least
budget is −0.53: the condition **asks nothing on MNIST**. On 99,998 random pairs
the outputs moved at most 0.085 times as far as the inputs, under `e`. Control:
the same two labels on two inputs 0.01 apart need a budget of 4.95, and the
model's outputs there differ by 0.0004 (this follows from the slope limit, so the
control could not have come out otherwise).

![The two nearest training images with different labels, a 1 and a 7, at distance 2.40.](nearest-differently-labelled-pair.png)

**What the data does not decide.** Extra runs (they decide nothing) had test
accuracy 0.956 at budget 1, 0.967 at budget 4 and 0.970 at budget 16, and all
three certified nothing at radius 0.5 and above. More budget helped accuracy and
costs certified radius. This choice remains.

> **Key takeaway.** The data gives a lower limit on the budget, and it can be
> empty. It does not give the budget.

## 5. Rounding

**In plain words.** Lean reasons about real numbers and a computer rounds. If
every block as computed is within `rounding_error` of the ideal block, the
streams are apart by at most `layer_count × e^budget × rounding_error`. It rests
on `a_stack_with_rounded_branches_stays_within_depth_times_the_rounding_error`.

```lean
theorem a_stack_with_a_slope_budget_and_rounded_branches_stays_within_depth_times_e_to_the_budget_times_the_rounding_error
    {Space : Type*} [NormedAddCommGroup Space]
    {branches rounded_branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {rounding_error : ℝ}
    (each_branch_is_rounded_by_at_most :
      ∀ layer_index point,
        dist (branches layer_index point) (rounded_branches layer_index point)
          ≤ rounding_error)
    (input : Space) :
    dist (RUN_RESIDUAL_LAYERS branches layer_count input)
        (RUN_RESIDUAL_LAYERS rounded_branches layer_count input)
      ≤ layer_count * Real.exp budget * rounding_error := by
```

*Read aloud:* with every branch within its share and every rounded branch within
`rounding_error`, the two outputs differ by at most
`layer_count × e^budget × rounding_error`.

**Why it is true.** Each block multiplies the difference of the two streams by
at most `1 + share` and adds one rounding error.

**How it is checked.** The error of a computed block, the addition included, is
measured at the points of the computed stream. The theorem asks for it at every
point; for one input, define the rounded block to equal the ideal one everywhere
else (**argued**). The readout and the certificate after rounding follow.

**The readout and the certificate** (**proved**, [`RoundingAndBackwards.lean`](RoundingAndBackwards.lean)). A
computed score is off by at most the readout slope times the error of the stream, plus the rounding of the
readout itself. And if every computed gap is within `gap_error` of the ideal one, the computed network keeps
its answer while `slope × distance` is below the computed gap minus twice `gap_error`. Rounding of the input is
still not covered.

```lean
theorem a_rounded_stack_with_a_rounded_readout_moves_a_score_by_at_most_slope_times_the_stream_error_plus_the_readout_error
    {Space : Type*} [NormedAddCommGroup Space]
    {branches rounded_branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {rounding_error : ℝ}
    (each_branch_is_rounded_by_at_most :
      ∀ layer_index point,
        dist (branches layer_index point) (rounded_branches layer_index point)
          ≤ rounding_error)
    (score rounded_score : Space → ℝ)
    {score_slope : ℝ≥0}
    (score_is_no_steeper : LipschitzWith score_slope score)
    {readout_error : ℝ}
    (the_readout_is_rounded_by_at_most :
      ∀ features, |rounded_score features - score features| ≤ readout_error)
    (input : Space) :
    |rounded_score (RUN_RESIDUAL_LAYERS rounded_branches layer_count input)
        - score (RUN_RESIDUAL_LAYERS branches layer_count input)|
      ≤ score_slope * (layer_count * Real.exp budget * rounding_error) + readout_error := by
```

```lean
theorem a_rounded_model_keeps_its_answer_within_the_computed_gap_minus_twice_the_error_over_slope
    {Space : Type*} [PseudoMetricSpace Space]
    {gap rounded_gap : Space → ℝ}
    {gap_slope : ℝ≥0}
    (gap_is_no_steeper : LipschitzWith gap_slope gap)
    {gap_error : ℝ}
    (rounded_gap_is_close : ∀ point, |rounded_gap point - gap point| ≤ gap_error)
    (input nudged_input : Space)
    (nudge_is_within_the_radius :
      gap_slope * dist input nudged_input < rounded_gap input - 2 * gap_error) :
    0 < rounded_gap nudged_input := by
```

*Read aloud:* the score error is the slope times the stream error plus the readout error, and an answer is kept
within the computed gap minus twice the error, over the slope.

**Measured** (C3, held; 2000 inputs). No input was above the limit, in either
model. Largest difference over limit: 0.10 to 0.14.

| certified, budget 1, at radius | float64 | float16 | 8-bit weights |
|---|---|---|---|
| Adam network, 0.5 | 0.674 | 0.605 | 0.556 |
| Adam network, 1.58 | 0.107 | 0.077 | 0.048 |
| model of the page, 0.05 | 0.591 | 0.563 | 0.223 |

In float32 nothing was lost. The control, the limit without the factor
`layer_count`, broke for one input of the model of the page in 8 bits and for
none of the Adam network, so that factor is nearly all slack here.

![The largest measured difference, the proved limit and the error of one block for float32, float16 and 8-bit weights, Adam network at budget 1.](rounding-bound.png)

> **Key takeaway.** float32 keeps the certificate; float16 and 8 bits cost some
> of it, and the theorem says how much at most.

## 6. A block run backwards

**In plain words.** To find `input` with `input + branch(input) = output`, repeat
`guess = output − branch(guess)`. The branch shrinks differences, so every round
multiplies the error by its slope (Banach's fixed point theorem).

```lean
theorem the_input_of_a_residual_layer_is_found_by_repeated_subtraction
    {Space : Type*} [NormedAddCommGroup Space] [CompleteSpace Space]
    {branch : Space → Space}
    {slope_limit : ℝ≥0}
    (slope_is_below_one : slope_limit < 1)
    (branch_is_no_steeper : LipschitzWith slope_limit branch)
    (output : Space) :
    ∃ input, input + branch input = output ∧
      ∀ (first_guess : Space) (round_count : ℕ),
        dist ((fun guess => output - branch guess)^[round_count] first_guess) input
          ≤ dist first_guess (output - branch first_guess)
            * (slope_limit : ℝ) ^ round_count / (1 - slope_limit) := by
```

*Read aloud:* with a branch of slope below one, every output has an input, and
the loop approaches it with an error that falls like the slope to the number of
rounds.

**By hand.** Branch `0.5 × |x − 1|`, output 2.5 (the input is 2). Start at 2.5.
Round 1 gives 1.75, round 2 gives 2.125, round 3 gives 1.9375. The errors are
0.5, 0.25, 0.125 and 0.0625: halved each round.

![Schematic drawn from the numbers of the example: the guesses 2.5, 1.75, 2.125, 1.9375 approaching the input 2.](diagram-running-backwards.png)

The theorem above is about one block. The whole stack is covered too
([`RoundingAndBackwards.lean`](RoundingAndBackwards.lean)):

```lean
theorem a_stack_of_branches_of_slope_below_one_has_exactly_one_input_for_every_output
    {Space : Type*} [NormedAddCommGroup Space] [CompleteSpace Space]
    {branches : ℕ → Space → Space}
    {slope_limit : ℝ≥0}
    (slope_is_below_one : slope_limit < 1)
    (branches_are_no_steeper :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    (layer_count : ℕ) :
    Function.Bijective (RUN_RESIDUAL_LAYERS branches layer_count) := by
```

```lean
theorem the_error_of_running_a_stack_backwards_is_at_most_the_leftovers_each_enlarged_by_the_blocks_before
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {slope_limit : ℝ≥0}
    (slope_is_below_one : slope_limit < 1)
    (branches_are_no_steeper :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    (layer_count : ℕ)
    (input : Space)
    (recovered : ℕ → Space)
    {leftover : ℝ}
    (each_block_is_undone_up_to_the_leftover :
      ∀ layer_index, layer_index < layer_count →
        dist (recovered layer_index + branches layer_index (recovered layer_index))
          (recovered (layer_index + 1)) ≤ leftover)
    (starts_at_the_output :
      recovered layer_count = RUN_RESIDUAL_LAYERS branches layer_count input) :
    dist (recovered 0) input
      ≤ leftover * ∑ index ∈ Finset.range layer_count,
          (1 / (1 - (slope_limit : ℝ))) ^ (index + 1) := by
```

*Read aloud:* with every branch of slope below one, each output of the stack comes from exactly one input; and
if each block is undone up to a leftover, the error at the input is at most the leftover times the sum of the
powers of `1 / (1 - slope)`.

**Why it is true.** One block keeps at least `1 - slope` of every distance and reaches every output, so the
stack is one-to-one and onto; going down from the output, each earlier block can enlarge the error so far by at
most `1 / (1 - slope)`.

**Measured** (C4, held). Adam network, budget 1: each block is within the limit,
and the stack is inverted to below 10⁻⁵ pixels in 5 rounds per block (500
images). The twin, whose largest branch slope is 2.17, did not converge in 40
rounds, and neither did the network with every scale 16 times larger. Model of
the page: 3 rounds. There the input is part of the stream and no block changes
it, so getting the input back is true by construction and no evidence. Its control (slopes raised by hand) was weak: after 20
rounds the error was 1.5 × 10⁻⁴, above 10⁻⁵ but not diverging.

![Error of running one block backwards against rounds, with the proved limit. The measured line stops falling near 10⁻¹⁵, the precision of float64.](running-backwards.png)

![Eight test digits, their features after the stack, the digits recovered by running backwards, and the difference, which is flat.](digits-and-reconstructions.png)

> **Key takeaway.** The features lose nothing: you can get the input back.

## 7. The gradient through the stack

```lean
theorem the_gradient_through_a_stack_with_a_slope_budget_neither_explodes_nor_vanishes
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    {branch_matrices : ℕ → Space →L[ℝ] Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (budget_le_one : budget ≤ 1)
    (each_matrix_has_its_share :
      ∀ layer_index, ‖branch_matrices layer_index‖ ≤ budget / layer_count)
    (gradient : Space) :
    let arrived :=
      RUN_RESIDUAL_LAYERS (fun layer_index => ⇑(branch_matrices layer_index))
        layer_count gradient
    (1 - (budget : ℝ)) * ‖gradient‖ ≤ ‖arrived‖
      ∧ ‖arrived‖ ≤ Real.exp budget * ‖gradient‖ := by
```

*Read aloud:* for a budget of at most one, the gradient that arrives at the
input is between `1 − budget` and `e^budget` times the gradient sent from the
output.

**Why it is true.** Backpropagation multiplies by the identity plus a small
matrix per block, which is the same stack with linear branches
(`a_stack_of_linear_branches_sends_zero_to_zero`). It then follows from the slope
limit and from the kept share of a residual stack.

**Measured** (C5, held; 2000 inputs, 8 blocks). Adam network: ratios 1.21 to 1.41
at budget 0.5 and 1.76 to 2.08 at budget 1. Control, the twin: 2.15 to 43.6,
outside on 1999 of 2000. Model of the page: 1.00 to 1.06, and a copy rescaled to
norm 50 left the interval on all 2000. At budget 1 the lower end is 0 and cannot
fail. The 64-block check was not run.

No two inputs are merged either (C6, held): with budget 0.5 feature distances
stayed at least 0.99 of input distances, against the promised 0.5
(`a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance`).
The control is true by construction: branches `−(0.5 / 8) x` keep only 0.60,
which breaks a claim of 0.75.

![Gradient size ratio per test input for budgets 0.5 and 1 and for the twin, with the proved interval.](gradient-ratio.png)

**If you train the stack by gradient.** The scale of a branch enters twice under
plain gradient descent and once under Adam, in a one-weight example
(**proved**: `a_step_of_plain_gradient_descent_moves_a_scaled_branch_by_the_square_of_its_scale`,
`the_gradient_of_half_the_squared_error_of_a_scaled_branch`,
`the_first_adam_step_moves_a_scaled_branch_by_its_scale`). Whether multiplying
the plain rate by `depth / budget²` repairs a deep stack was H5. It was **not
run**.

> **Key takeaway.** Depth does not change the range of the gradient.

## 8. The pieces a block may hold

The fold is no steeper than one, so two matrices of norm at most one around it
give a branch as steep as its scale
(`a_fold_branch_with_unit_weights_has_the_slope_of_its_scale`).

```lean
theorem the_fold_is_no_steeper_than_one {width : ℕ} :
    LipschitzWith 1 (FOLD (width := width)) := by
```

```lean
theorem a_fold_branch_with_unit_weights_has_the_slope_of_its_scale
    {width hidden_width : ℕ}
    (scale : ℝ≥0)
    {first : EuclideanSpace ℝ (Fin width) →L[ℝ] EuclideanSpace ℝ (Fin hidden_width)}
    {second : EuclideanSpace ℝ (Fin hidden_width) →L[ℝ] EuclideanSpace ℝ (Fin width)}
    (first_does_not_stretch : ‖first‖ ≤ 1)
    (second_does_not_stretch : ‖second‖ ≤ 1)
    (bias : EuclideanSpace ℝ (Fin hidden_width)) :
    LipschitzWith scale (FOLD_BRANCH scale first second bias) := by
```

*Read aloud:* folding two points never moves them apart, and a branch of two
matrices that do not stretch, with a fold between, is at most `scale` steep.

**Why it is true.** `||a| − |b||` is at most `|a − b|` in every coordinate, and
slopes of a chain multiply. The fold is that of
[Folds](../../connection-to-the-wind-tunnel/folds/README.md).

**Measured** (C1, held). Adam network: largest branch slope over scale 0.90 to
0.99 (stored run); the twins reached 17 and 37. Model of the page: 0.48; a copy
with norm 50 reached 25.

Other pieces, each taken alone, spend no slope either. **A block assembled from
them need not keep the limit:** the window-attention block of section 9 measured
9.7 times its scale, so its certificates are invalid as built. A gate:

```lean
theorem two_folds_make_a_gate
    (query value : ℝ)
    (query_nonneg : 0 ≤ query)
    (value_nonneg : 0 ≤ value) :
    |query + value| - |query - value| = 2 * min query value := by
```

*Read aloud:* for numbers that are not negative, `|a + b| − |a − b|` is twice
the smaller.

Also `sorting_a_pair_keeps_its_length` and
`the_nearest_point_of_a_convex_set_moves_no_more_than_the_point`. A weighted
average is handled by
`a_weighted_average_of_bounded_values_moves_by_at_most_the_values_plus_the_weights`.
Section 9 measures the block built from the gate, the convex set and the average.
Sorting a pair was not run.

![Left: the difference of two folds lies on twice the smaller of a query and a value. Middle: sorting a pair reflects it across the diagonal. Right: two match vectors and their nearest points among the weights that add to one, which are no further apart.](diagram-pieces.png)

### The largest singular value of a convolution, exactly

A convolution with wrap-around (positions form a finite group, such as the pixels of an image on a torus) has
the largest singular value `max` over frequencies of the largest singular value of its **symbol**, the taps
turned by the frequency and added: the discrete Fourier transform (Sedghi, Gupta and Long use this for
convolutional layers, **recollected**). **proved** ([`ConvolutionNorm.lean`](ConvolutionNorm.lean)): it is an
upper limit,

```lean
theorem a_circular_convolution_is_no_steeper_than_its_largest_symbol
    {Input Output : Type*} [NormedAddCommGroup Input] [InnerProductSpace ℂ Input]
    [NormedAddCommGroup Output] [InnerProductSpace ℂ Output]
    (taps : Position → Input →L[ℂ] Output)
    (steepness : ℝ)
    (every_symbol_is_below : ∀ frequency : AddChar Position ℂ,
      ‖GET_CONVOLUTION_SYMBOL taps frequency‖ ≤ steepness)
    (signal : Position → Input) :
    ∑ position, ‖CONVOLVE_CIRCULARLY taps signal position‖ ^ 2
      ≤ steepness ^ 2 * ∑ position, ‖signal position‖ ^ 2 := by
```

and it is reached, because a single frequency comes out multiplied by the symbol:

```lean
theorem a_single_frequency_comes_out_multiplied_by_the_symbol
    {Input Output : Type*} [NormedAddCommGroup Input] [NormedSpace ℂ Input]
    [NormedAddCommGroup Output] [NormedSpace ℂ Output]
    (taps : Position → Input →L[ℂ] Output)
    (frequency : AddChar Position ℂ)
    (channels : Input) :
    CONVOLVE_CIRCULARLY taps (fun position => frequency position • channels)
      = fun position => frequency position • GET_CONVOLUTION_SYMBOL taps frequency channels := by
```

*Read aloud:* if every symbol stretches by at most `steepness`, so does the convolution; and the input
`frequency × u` comes out as `frequency × symbol(u)`.

**Why it is true.** Parseval turns sizes of signals into sizes of Fourier coefficients, and a coefficient of
the output is the symbol applied to the coefficient of the input.

**Measured** (V1 and V2, held; 5 random cases on an 8 by 8 grid,
[`readout_and_convolution.ipynb`](readout_and_convolution.ipynb)). The symbols give the largest singular value
of the full matrix to a relative 1.7 × 10⁻¹⁵. The sum over taps used in section 9 is 1.9 to 2.2 times that
exact value. The zero-padded convolution was never above the circular one on a padded grid (at most 0.97 of
it), which is a measurement, not a theorem here. **Not done:** the model of the page was not rebuilt with
convolutions, and not run on images larger than MNIST.

## 9. The same blocks as a language model

**Question.** Can the blocks of this page be a language model, what can be said
about it before it is trained, and what does that cost?

**The model.** A causal convolutional character model (established: WaveNet,
ByteNet and gated convolutional language models, **recollected**):

```python
stream = embedding(tokens)          # every row of the table has norm at most 1
for block in blocks:                # 8 blocks, dilation 1, 2, 4, ..., 128
    stream = stream + (budget / 8) * block.second((block.first(stream) + block.bias).abs())
scores = readout(stream)            # per position, no limit
```

`first` is a convolution of kernel 3 that reads the past only; `second` is a
linear map at each position. Both must not stretch a whole sequence. For
`second` that is its largest singular value. For `first` we add up the largest
singular values of its three taps: a tap is a shift, which does not stretch,
after a linear map, and a sum of maps is at most as steep as the sum of their
slopes (**proved**:
`a_sum_of_taps_is_no_steeper_than_the_sum_of_their_slopes`). The frozen model that is evaluated divides each
matrix by its exact limit in float64, when the limit is above 1. There is no
normalisation layer, no dropout and no attention: dot-product attention has no
slope limit on an unbounded input (**recollected**).

![The causal stack. Left: the positions the first four blocks read, 31 of them, none later than the one predicted from. Right: the eight blocks, whose window is 511 positions.](language-model-diagram.png)

The model has 4,902,379 weights, about half of the 10.7 million of the nanoGPT
transformer. The data are the characters of the `README.md` files of the book
(4.9 million, 235 different ones). The **twin** is the budget 8 model with no
limit on any weight or row, from the same initial weights. Each model trained for
2000 steps of Adam. One seed for every number in this section.

**Two promises.**

1. **A window.** The scores at a position do not depend on tokens more than 510
   places back (**proved** for window layers:
   `a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii`, on
   [Real architectures](../real-architectures/README.md); that a causal layer
   also never reads the future is by construction).
2. **One token can move a prediction only so far.** Swap one token `a` of the
   context for `b`. The input sequence moves by exactly the distance between the
   two rows of the embedding. The stack is at most `e ^ budget` steep
   (**proved**: `a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`),
   and the score of a character is at most the norm of its readout row steep in
   the stream (**proved**: `a_score_is_no_steeper_than_its_readout_row`). So every
   log-probability, at every position, moves by
   at most `2 × largest readout row × e ^ budget × ‖embedding[a] − embedding[b]‖`.

```lean
theorem changing_the_input_moves_every_log_probability_by_at_most_twice_slope_times_distance
    {Space : Type*} [PseudoMetricSpace Space]
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (scores : Space → Class → ℝ)
    {score_slope : ℝ≥0}
    (each_score_is_no_steeper :
      ∀ label, LipschitzWith score_slope (fun input => scores input label))
    (input other_input : Space)
    (chosen : Class) :
    |GET_LOG_PROBABILITY (scores other_input) chosen
        - GET_LOG_PROBABILITY (scores input) chosen|
      ≤ 2 * (score_slope * dist input other_input) := by
```

*Read aloud:* if no score is steeper than `score_slope`, two inputs at a distance
`d` give log-probabilities at most `2 × score_slope × d` apart.

**Why it is true.** Every score moves by at most the slope times the distance.
The log-probability is a score minus the logarithm of the summed exponentials,
and each of the two moves by at most that much. Sharper, only the spread of the
score changes counts, since a shift common to all scores changes no probability
(**proved**: `a_log_probability_moves_by_at_most_the_spread_of_the_nudges`).

**By hand.** Budget 1, largest readout row of norm 2, two embedding rows at
distance 1: the limit is 2 × 2 × 2.72 × 1 = 10.9 nats. For the step from
scores to log-probabilities: two characters with scores (0, 0) become (1, −1).
The second log-probability goes from −0.69 to −2.13, a change of 1.43, within
twice the change of 1 in the scores.

**Checks** (**measured**).

| check | result | control |
|---|---|---|
| C1: every frozen branch at most its scale steep | largest slope over scale 0.95, 0.92, 0.93, 0.88 for budgets 1, 2, 4, 8 | the twin: 5.85, broken |
| C2: a change outside the window moves nothing | exactly 0.0 at 511 places back | 510 places back moves a score, by 1e-15 to 1e-12 in the limited models (rounding size) and 1e-3 in the twin |
| C3: no swap moves a log-probability past the limit | 0 of 2000 swaps over it, for each budget | see below |

C3 had two controls, both on the twin. Against the limit of budget 8 with every
weight taken to have norm one (9589 nats), no swap went over: the control **did
not break**, as the predictions file said it would not, so it shows nothing.
Against the same formula with budget 1 (8.7 nats), 1821 of 2000 swaps went over.
The second shows that the measurement can exceed a limit of this form. It does
not show that the constrained models' limits were close to failing.

The tap-sum limit of `first` is 1.05 to 1.37 times the slope measured by power
iteration (a lower estimate, on 256 positions).

**How loose the limit is** (the prediction "below 1 percent for every budget"
**failed**):

| budget | largest limit | largest measured change | largest change over its own limit |
|---|---|---|---|
| 1 | 76 nats | 14.1 nats | 23 % |
| 2 | 180 nats | 17.0 nats | 12 % |
| 4 | 922 nats | 30.7 nats | 3.7 % |
| 8 | 39,090 nats | 50.5 nats | 0.15 % |

With the compound growth `(1 + budget / 8) ^ 8` of the older theorem
`residual_stack_slope_is_at_most_compound_growth` in place of `e ^ budget`, the
shares are 24, 15, 7.8 and 1.8 percent.

![One point per swap, per budget: the proved limit of that swap, the measured change at the swapped position and at the last position, on a log axis. No measured point reaches the limit. At the last position the change falls with distance in a saw-tooth that restarts at each dilation. Changes below 1e-12 are drawn at 1e-12.](language-model-influence-limit.png)

**What it costs** (**measured**, best validation loss of the frozen model in nats
per character, evaluated every 250 steps).

| budget 1 | budget 2 | budget 4 | budget 8 | twin | nanoGPT transformer |
|---|---|---|---|---|---|
| 2.557 | 2.377 | 1.938 | 1.337 | 1.020 | 0.858 |

- **H1, failed.** The best budget (8) is 0.32 nats behind the twin; the
  prediction allowed 0.15.
- **H2, failed.** It is 0.48 nats behind the transformer; the prediction allowed
  0.35. The transformer's number comes from an earlier, shorter copy of the book
  (4.7 million characters), so the two are not on identical data.
- **H3, held.** The loss falls at each step of the budget from 1 to 8. The
  limited models were still falling at step 2000, so these are not their final
  losses. The twin was best at step 1250 and then rose (1.050 at step 2000).

![Validation loss against training step for budgets 1, 2, 4 and 8, the twin, and the transformer's 0.858 as a line.](language-model-loss-curves.png)

![Left: validation loss against budget, with the twin and the transformer as lines. Right: the largest proved limit and the largest measured change against budget, on a log axis: the limit grows much faster.](language-model-budget.png)

**How the model uses its allowance** (H4, **held**, and weaker than it looks).
The mean change of a log-probability in the budget 8 model is 14.5 nats when the
swapped token is the latest one read and 3.8 × 10⁻⁸ nats when it is at distance
64, a factor of 4 × 10⁸, where 10 was asked (twin: 179). But distances 1, 2, 4,
…, 256 are the hardest to reach for a stack with these dilations: distance 64 is
an offset of 63, which takes six blocks' taps to cover, while distance 65 is one
tap of one block. The saw-tooth of the influence graph shows changes around
0.1 nats near distance 65 (**measured**, read off the graph). So the factor is
a fact about distance 64, not about everything that far back.

![Mean and largest change of a log-probability against the distance of the swapped token, at distances 1, 2, 4 and so on to 256, for the budget 8 model and the twin.](language-model-influence-by-distance.png)

The notebook prints a sample of text from the budget 8 model and one from the
twin.

**What the limit does not say.**

- It bounds how far a prediction can move, not what the model predicts, and not
  whether it is right.
- It is loose, and looser the larger the budget: at budget 8, where the model is
  best, it allows hundreds of times more than was seen.
- It is the same for a token 1 place back and 500 places back. Only the window
  separates them.
- The swaps were random. A search for the worst swap was not made, so the
  measured changes are lower estimates of the worst case.
- Attention is not covered. Neither is a normalisation layer.
- The Lean theorems are about real numbers. The checks ran in float64 with
  weights frozen in float64; the validation losses ran the same weights in
  float32.

> **Key takeaway.** The promises hold for the trained model, and they are not
> free: at these sizes the limited model is 0.32 nats behind its twin, and the
> proved limit on one token's influence is far above what the model does.

*In the notebook:* [`slope_budget_language_model.ipynb`](slope_budget_language_model.ipynb),
with its [predictions](PREDICTIONS-language-model.md) and
[results](slope_budget_language_model_results.json). The whole run took 38 minutes
on a laptop graphics card.

### Trained with nothing to tune

**Question.** Can the model be trained with no learning rate, no schedule and no
number of epochs, and what does that cost?

**The recipe** ([`StagewiseTraining.lean`](StagewiseTraining.lean)). The stream
holds the character (one-hot) and a running prediction, which starts at zero.
Each block is a fixed causal convolution into 4096 features (drawn at random, tap
sum of norm 1, each fold placed at a data point) and then **one linear solve**:
ridge regression of what is still wrong, the matrix divided by `max(1, its
norm)`. Scores are one fitted `temperature` times the prediction (the
cross-entropy is convex in it, **argued**). What is fixed by a rule chosen before
the run and not tuned: the 4096 features, the decay (0.001 of the mean diagonal),
the budget 8 and the eight blocks. Three seeds of the random draws.

**Checks** (**measured**).

| check | theorem | result | control |
|---|---|---|---|
| the training error falls at every block by at least the guarantee | `a_stage_takes_shrinkage_times_two_minus_shrinkage_of_its_size_off_the_squared_error` (any shrinkage between zero and two) | 24 of 24 blocks, fall at least 1.01 times the guarantee | shrinkage 2.5 raised the error in 24 of 24 |
| the first 2 blocks are the 2-block model | `the_first_layers_of_a_stack_do_not_depend_on_the_later_ones` | difference exactly 0 | fitted with scale budget/2: 0.064 apart |
| the order of the sums does not matter beyond rounding | none for floating point | batches of 37 against 64 move the first matrix by 0.5 % | leaving out a tenth of the data: 11 % |
| window | `a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii` | 511 places back: exactly 0 | 510 back: 1e-15 (rounding size) |
| influence of one token | `changing_the_input_moves_every_log_probability_by_at_most_twice_slope_times_distance` | 0 of 2000 swaps over the limit | none that could break |

The second row is true by construction (a block's draws do not depend on the
depth) and is no evidence; its control only shows that the scale matters. The
last row could not have failed either.

The influence limit is true and says almost nothing: it is 3.1 million nats (the
temperature is 365), and the largest change seen was 26.6 nats. With the spread
of the readout rows in its place
(`a_log_probability_moves_by_at_most_the_spread_of_the_nudges`) it is 2.2
million.

**What it costs** (**measured**, validation loss in nats per character).

| stagewise, seeds 0, 1, 2 | Adam, budget 8, frozen | Adam, twin | nanoGPT | character counts only |
|---|---|---|---|---|
| 2.613, 2.612, 2.619 | 1.337 | 1.020 | 0.858 | 3.481 |

- **S1, failed.** The mean is 2.615; the prediction was below 2.337.
- **S2 and S3, held** (predicted losses): 1.59 behind the twin, 1.76 behind
  nanoGPT.
- **S4, failed.** Fitting took 335, 391 and 339 seconds, against 391 for the Adam
  run; the prediction was that every seed takes less. The card was warm and the
  times include the measurements of the first check.
- **S5, held.** The three seeds are 0.007 apart.

![Left: the fall of the training squared error at each block, measured and guaranteed, for three seeds. Right: validation loss against the number of blocks, with the Adam models, nanoGPT and the character counts as lines.](language-model-stagewise-fit.png)

**Why it is so far behind** (**argued** from the numbers). The solved matrices
have norms of 94 to 252, so dividing by the norm leaves each block 0.4 to 1.1
percent of its fit. All eight blocks together take 2.7 percent off the training
squared error. The promise "`second` does not stretch" and the fixed, weak
features do not fit together. The loss is also not the squared error: it was
best with 2 or 3 blocks (2.41) and rose after that while the squared error kept
falling.

**The cap taken away** (**measured**, one seed,
[`cap_on_characters.ipynb`](cap_on_characters.ipynb), predictions in [PREDICTIONS-4.md](PREDICTIONS-4.md);
2048 features and a quarter of the training windows, so these two runs are compared only with each other).

| solved matrix | best validation loss (nats) | at blocks | share of the squared error a block takes off |
|---|---|---|---|
| divided by its norm, scale 1 | 2.614 | 2 | 0.2 to 0.9 percent |
| used as solved, shrinkage 1 | 2.386 | 5 | 33 percent at block 1, then 0.6 to 4.9 percent |

C1, C2 and C3 held: every capped shrinkage was below 0.018 (the norms are 57 to 168); removing the cap gained
0.23 nats; the result stayed 1.05 above Adam with the limits (1.337). The uncapped stack spends a slope budget
equal to the sum of the norms, about 157, so its limit `e^157` says nothing. So the cap is one cause and not the
main one: even the budget the solve itself asks for does not close the gap. A rule for the budget or the
depth that closes it was **not found**. That the fixed random features are what holds the model back is
**argued**, not measured.

![Left: share of the squared error each block takes off, with and without the cap. Right: validation loss against the number of blocks, both above the line of the Adam model with limits.](cap-on-characters.png)

> **Key takeaway.** The recipe removes the tuning and keeps every promise, and it
> is repeatable to 0.007 nats. It does not give a good language model: at 2.6
> nats it is nearer to counting characters than to the model trained by Adam.

*In the notebook:* [`slope_budget_language_model_stagewise.ipynb`](slope_budget_language_model_stagewise.ipynb),
with [predictions](PREDICTIONS-language-model-2.md), Part 1.

### Attention from the same pieces

**Question** (the author's). A kernel-1 convolution can make keys, queries and
values in groups of channels. Can the convolutions above them then do attention
without saying so?

**Each run here was capped at 5 minutes** of the graphics card. The run below took
2 minutes, and it is small. Cut because of the cap: the frozen plain fold block,
the true-product channel groups without softmax (with and without a layer norm),
MaxMin, and the book text. A larger run planned before the cap never got the card
and produced no numbers: its hypotheses A1 to A5, D1, D2 and E1 were **not
run**. The stagewise run and the first character-model run of section 9 were made
before the cap and were longer.

**The window-attention block.** At each position, `q, k, v` come from the stream.
The match with each of the 16 positions before is `sum over channels of
min(|q|, |k|)`, plus one learned number per offset (without it the block cannot
tell one offset from another). **Sparsemax** across the offsets makes the weights
add to 1, so the positions compete; the output is the weighted sum of the values,
clipped to length 1. The min is the gate of `two_folds_make_a_gate`; sparsemax is
the nearest point of the simplex
(`the_nearest_point_of_a_convex_set_moves_no_more_than_the_point`); the average
of bounded values is
`a_weighted_average_of_bounded_values_moves_by_at_most_the_values_plus_the_weights`
(all **proved**). The slope limit of the assembled block is proved below; the block of this run was not divided
by it.

![Schematic: one position weighs the keys and values of the positions before it; the weights add to one.](language-model-attention-diagram.png)

**The slope limit of the assembled block** (**proved**, [`WindowAttention.lean`](WindowAttention.lean)). The
match is divided by the root of the channel count. Then, between two sequences of queries, keys and values, the
outputs are apart by at most `sqrt(window)` times the move of the values plus `size limit × window` times the
move of the queries and keys, for every setting of the offsets:

```lean
theorem a_window_attention_block_stretches_by_at_most_root_window_on_values_plus_window_times_size_on_queries_and_keys
    {Position Stored Value : Type*} [Fintype Position] [Fintype Stored]
    [NormedAddCommGroup Value] [NormedSpace ℝ Value]
    {window channels : ℕ}
    (read_at : Position → Fin window → Stored)
    (each_offset_reads_each_place_once :
      ∀ offset, Function.Injective (fun position => read_at position offset))
    (queries other_queries : Position → EuclideanSpace ℝ (Fin channels))
    (keys other_keys : Stored → EuclideanSpace ℝ (Fin channels))
    (values other_values : Stored → Value)
    (offsets : Position → Fin window → ℝ)
    (value_size_limit : ℝ)
    (value_size_limit_nonneg : 0 ≤ value_size_limit)
    (other_values_are_clipped : ∀ place, ‖other_values place‖ ≤ value_size_limit)
    (weights other_weights : Position → EuclideanSpace ℝ (Fin window))
    (weights_are_allowed :
      ∀ position, weights position ∈ WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window)
    (other_weights_are_allowed :
      ∀ position, other_weights position ∈ WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window)
    (weights_are_sparsemax : ∀ position,
      ‖GET_WINDOW_MATCH (queries position) (fun offset => keys (read_at position offset))
            (offsets position) - weights position‖
        = ⨅ candidate : WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window,
            ‖GET_WINDOW_MATCH (queries position) (fun offset => keys (read_at position offset))
              (offsets position) - candidate‖)
    (other_weights_are_sparsemax : ∀ position,
      ‖GET_WINDOW_MATCH (other_queries position)
            (fun offset => other_keys (read_at position offset))
            (offsets position) - other_weights position‖
        = ⨅ candidate : WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE window,
            ‖GET_WINDOW_MATCH (other_queries position)
              (fun offset => other_keys (read_at position offset))
              (offsets position) - candidate‖) :
    let output       := fun position =>
      ∑ offset, weights position offset • values (read_at position offset)
    let other_output := fun position =>
      ∑ offset, other_weights position offset • other_values (read_at position offset)
    let values_move  := Real.sqrt (∑ place, ‖values place - other_values place‖ ^ 2)
    let queries_and_keys_move := Real.sqrt
      (∑ position, ‖queries position - other_queries position‖ ^ 2
        + ∑ place, ‖keys place - other_keys place‖ ^ 2)
    Real.sqrt (∑ position, ‖output position - other_output position‖ ^ 2)
      ≤ Real.sqrt window * values_move
        + value_size_limit * window * queries_and_keys_move := by
```

*Read aloud:* sparsemax weights, gate matches and clipped values give a block whose outputs move by at most
`sqrt(window) × values' move + size × window × queries' and keys' move`.

**Why it is true.** A gate match moves no further than its query and key; the sparsemax weights move no further
than the matches; each value and key is read by at most `window` positions; the two parts add by Minkowski.

So if `q`, `k` and `v` each move no further than the stream, dividing the block by
`sqrt(window) + size × window × sqrt(2)` makes it spend no slope:

```lean
theorem a_window_block_divided_by_root_window_plus_window_times_size_times_root_two_does_not_stretch
    (window value_size_limit values_move queries_move keys_move stream_move output_move : ℝ)
    (window_pos : 0 < window)
    (value_size_limit_nonneg : 0 ≤ value_size_limit)
    (stream_move_nonneg : 0 ≤ stream_move)
    (values_move_little : values_move ≤ stream_move)
    (queries_move_little : queries_move ^ 2 ≤ stream_move ^ 2)
    (keys_move_little : keys_move ^ 2 ≤ stream_move ^ 2)
    (block_bound : output_move ≤ Real.sqrt window * values_move
      + value_size_limit * window * Real.sqrt (queries_move ^ 2 + keys_move ^ 2)) :
    let steepness := Real.sqrt window + value_size_limit * window * Real.sqrt 2
    output_move / steepness ≤ stream_move := by
```

For a window of 16 and values of length 1 the number is 26.6. It explains the 9.7 measured below: the block as
first built was divided by nothing. **Measured** (W1 and W2, held; one frozen block with random matrices,
[`window_attention_limit.ipynb`](window_attention_limit.ipynb)): a search by gradient ascent found a largest
slope of 3.35 for the block not divided and 0.126 for the divided one, about 8 times below the limit of 1. So
the number is safe and loose.

![The largest slope found against the step of the search, for the block divided by the number of the theorem and not divided, with the limit of 1.](window-attention-limit.png)

**The task.** 32 random symbols out of 4. The target is the symbol that followed
the most recent earlier occurrence of the current symbol; chance is 25 percent.
Five blocks, width 64, about 83,000 weights (transformer 86,000), 800 steps, one
seed (**measured**).

| model | accuracy | largest branch slope over its scale |
|---|---|---|
| causal transformer, 2 layers | 100.0 % | |
| plain fold convolutions, no limit | 99.2 % | 3.0 |
| window attention, true product and softmax, no limit | 99.8 % | 34 |
| window attention, frozen | 99.8 % | **9.7** (at most 1 was wanted) |
| window attention, fixed random `q, k, v`, only `second` solved | 65.2 % | |

![Look-up accuracy of the five models, with chance at 25 percent.](language-model-attention-accuracy.png)

- **B1, held.** The transformer solves the task.
- **B2, failed.** The plain fold stack was predicted to stay below 70 percent; it
  reached 99.2. At this length ordinary convolutions solve the look-up, so the
  task does not separate attention from convolution.
- **B3, B4, held.** The unlimited window block and the frozen one both reach 99.8.
- **B5, held, and it matters.** The measured slope of a frozen window branch is
  9.7 times its scale. The "slope-limited" block is **not** slope-limited; the
  likely reasons (**argued**) are that the sum over 64 channels of minima can be
  steeper than 1, and that one value is read by many positions. The window and influence certificates of this page **are not valid**
  for this variant.
- **B6, held.** With fixed random `q, k, v` and only the last matrix solved, the
  accuracy is 65.2, above chance and far below the trained block. The training
  error fell at every block by at least the guarantee.

**What this answers, for the first task.** Little. A plain stack of convolutions solves this look-up
(99.2 percent, **measured**), so the task does not separate attention from
convolution, and nothing follows from it about attention or about whether the
plain stack forms keys, queries and values inside: nothing here looked inside it.
The channel-group construction without softmax was not run.

**A task the plain stack cannot solve** (**measured**, one seed, [`lookup_by_key.ipynb`](lookup_by_key.ipynb),
predictions in [PREDICTIONS-4.md](PREDICTIONS-4.md)). 16 pairs "key value" with different keys out of 64, then
8 queries; the value after a queried key is scored (chance 6 percent). Five blocks, width 64, about 93,000
weights, 2500 steps, each model at most 60 seconds.

| model | accuracy | steps |
|---|---|---|
| causal transformer, 2 layers | 99.2 % | 2500 |
| plain fold convolutions, no limit | 15.8 % | 2500 |
| convolutions and window attention from key, query and value channel groups, softmax, no limit | 47.4 % | 2500 |
| frozen stack of the proved attention block | 6.7 % | 500 |

- **L2, held.** The plain stack stayed between 10 and 17 percent at every one of 25 evaluations.
- **L1, held, only just in time.** The transformer read 19 percent at step 2400 and 99 at step 2500: it learned
  the look-up in the last hundred steps of this run.
- **L3, held**, on the last step: 47.4 against 15.8. The attention stack read at least 99 percent at every
  evaluation up to step 2400 and fell in the last hundred steps; no learning rate was tuned. So the task
  separates a stack with attention from the plain one, and the final numbers depend on where training stops.
  That both the transformer and the attention stack change in exactly the last of the 25 intervals is
  **unexplained**, and the run was not repeated: do not rest anything on L1 or on the size of the gap in L3.
- **Three seeds, mostly cut by time** (**measured**, [`lookup_by_key_seeds.ipynb`](lookup_by_key_seeds.ipynb),
  predictions in [PREDICTIONS-lookup-seeds.md](PREDICTIONS-lookup-seeds.md)). The same three models, seeds 0 to 2,
  with a time cap for each. The card ran slower than in the first run: the transformer stopped at steps 1523, 1426
  and 608, the attention stack at 2026, 2537 and 971, the plain stack at 544, 382 and 778. Seed 0 repeated the
  first run's accuracies at every step it reached. **Held:** the plain stack stayed below 18 percent, and the
  attention stack was above 95 percent at step 100, on all three seeds; at the steps all three models of a seed
  reached (500, 300, 600) the gap was 83, 85 and 83 points, so L3 (at least 20) holds there. **Not tested:** L1,
  and whether the fall at step 2500 repeats. Only one attention run got to step 2500 (seed 1, 99.6 percent, no
  fall), and no transformer run did; up to where they stopped, all three transformers were below 19 percent.
  **Failed as written:** the transformer was predicted to reach 90 percent within the run on at least two seeds, and
  none did (the notebook prints this one as not tested, a rule that the predictions file does not have). The
  new predictions call a gap of 32 points an artefact if two seeds show more than 60 at the last step reached.
  That is met, but those steps come long before the fall, where the first run also showed 83, so it says nothing
  about step 2500.

![Accuracy against training step over three seeds, one panel for each model: the attention stack is near 100 percent from step 100, the transformer and the plain stack stay below 19 percent, and most runs stop before step 2500.](lookup-by-key-seeds.png)

- **L4, held.** The block divided by the number of the theorem (74.8 for a window of 48) is at chance after 500
  steps, which is all it got in the 60 seconds. The predictions gave every convolutional model the same number
  of steps and this one got a fifth of them, so L4 is not a fair comparison. A certified attention block that
  learns this task is **open**.

![Accuracy of the looked-up value against training step for the four models, with chance.](lookup-by-key.png)

*In the notebook:* [`slope_budget_language_model_attention.ipynb`](slope_budget_language_model_attention.ipynb),
with its [predictions](PREDICTIONS-language-model-3.md).

## 10. Rules for the width, the budget and the depth

The first 50,000 training images fit the model, the last 10,000 are held out,
and each rule reads only the held-out share of wrong digits. The rules and the
predictions were written [before the run](PREDICTIONS-rules.md). One seed.

| what | rule | what it chose | test digits wrong |
|---|---|---|---|
| width, at 8 blocks and budget 1 | double from 256 while a doubling gains 0.1 points | 4096, the largest tried: the rule **never stopped** | 2.64 % |
| depth and budget, width 1024, scale 1/8 a block | stop when the last 4 blocks gained less than 0.1 points | stopped at 24 blocks, budget 3 | 3.52 % |
| budget, width 1024, 8 blocks | the smallest budget within 0.5 points of the best held-out error | budget 4 (the best was 8) | 3.30 % |

- **W1, held.** The held-out error fell at every doubling: 6.58, 5.00, 3.89,
  3.02, 2.28 percent. In this range the width is limited by memory and time, not
  by a rule.
- **D1, held.** The stopping rule fired at 24 blocks.
- **B1, held.** Over budgets 0.5 to 16 the held-out error was lowest at 8, and
  a budget of 16 was worse than 8.
- **E1, held.** The test error was 0.31 to 0.37 points above the held-out error
  for the three kept models.

The rules fix the choices; they do not say the choices are best, and the two
rules that touch the budget disagree (3 and 4), since one adds depth and the
other does not. A larger budget costs certified radius as `e ^ budget`
(section 1), which a rule on the error does not see.

![Held-out share of wrong digits against width, falling at every doubling; against the number of blocks, with the stop at 24; and against the budget at 8 blocks, lowest at 8 with the kept budget 4.](rules-for-width-depth-budget.png)

## 11. The stored weights, checked in whole numbers

The theorems ask that no matrix stretches. A norm computed in floating point
does not show that. Store each matrix as whole numbers over `2 ^ 30`, find a
helper matrix from a rounded Cholesky factor, and form what is left over,
`4 ^ 30 × I − Pᵀ P − Qᵀ Q`, in exact whole-number arithmetic. If each diagonal
entry is at least the sum of the sizes of the rest of its row, the matrix does
not stretch:

```lean
theorem whole_number_weights_that_pass_the_check_do_not_stretch
    {Rows Columns Others : Type*} [Fintype Rows] [Fintype Columns] [Fintype Others]
    [DecidableEq Columns]
    (whole_weights : Matrix Rows Columns ℤ) (whole_helper : Matrix Others Columns ℤ)
    (scale : ℤ) (scale_pos : 0 < scale)
    (the_check_passes :
      let leftover : Matrix Columns Columns ℤ :=
        scale ^ 2 • (1 : Matrix Columns Columns ℤ)
          - whole_weightsᵀ * whole_weights - whole_helperᵀ * whole_helper
      ∀ i, ∑ j ∈ Finset.univ.erase i, |leftover i j| ≤ leftover i i)
    (x : Columns → ℝ) :
    let weights : Matrix Rows Columns ℝ := Matrix.of fun r c => (whole_weights r c : ℝ) / scale
    ∑ r, (weights *ᵥ x) r ^ 2 ≤ ∑ c, x c ^ 2 := by
```

*Read aloud:* weights `P / scale` that pass the check in whole numbers lengthen
no vector.

**Why it is true.** A symmetric matrix whose diagonal outweighs each row has no
negative direction
(`a_symmetric_matrix_whose_diagonal_outweighs_each_row_has_no_negative_direction`),
so `‖x‖²` is at least `‖A x‖² + ‖Q x‖²`. Where `Q` came from does not matter: a
bad helper makes the check fail. The norm is then at most one
(`a_matrix_that_does_not_stretch_has_norm_at_most_one`).

**Measured** (model of the page, one seed). S1, held: all 16 matrices pass.
S2, held: the same matrices times 1.001 pass in none. S3, held: the accuracy
with the stored weights is 95.62 %, as before.

**What this does not cover.** The whole numbers are checked by the notebook, not
by Lean's kernel, so the check is as trustworthy as that code (its product is
compared with Python's unbounded integers on a small matrix). The Adam networks
of the other sections were not checked. Rounding in the forward pass is section
5.

## What the promises cost

| | clean | certified 0.5 | 1.0 | 1.58 | training |
|---|---|---|---|---|---|
| **model of the page** (budget 1, one solve per block) | 0.956 | 0 | 0 | 0 | 4.7 s |
| Adam, budget 1, trained for the radius | 0.902 | 0.741 | 0.486 | 0.165 | 36 s |
| Adam, budget 0.5, trained for the radius | 0.908 | 0.775 | 0.555 | 0.253 | 32 s |
| Adam, budget 0 (linear), trained for the radius | 0.892 | 0.768 | 0.583 | 0.318 | 4 s |
| Adam, budget 1, cross-entropy | 0.983 | 0.147 | 0 | 0 | not compared |
| twin (no limit), cross-entropy | 0.970 | no certificate | | | not compared |

(**measured**; the Adam rows are the stored run, 10,000 test inputs.)

As a character model (validation loss in nats, section 9) the price is larger:
solves 2.61, Adam with the limits 1.337, Adam without 1.020, nanoGPT 0.858.

- **G1, held.** The model of the page is above the Adam network trained for the
  radius and 1.4 points below the twin. It is 2.7 points below the constrained
  network trained by Adam with cross-entropy, which is the fairer measure of
  what fixed features cost.
- **G2, held.** Three draws: 0.9562, 0.9571, 0.9567.
- **G3, held.** 4.7 s against 36 s of Adam training.
- **G4, held.** The model of the page certifies nothing at 0.5 and above. Its
  gaps are small: each block takes a small share of what it fitted. At radius
  0.05 it certifies 59%. **If you need a certificate, use the network trained
  for it.**
- **H1, failed.** The best budget by certified accuracy (0.5) is 6.2 points below
  the twin in clean accuracy, against a threshold of 4.
- **H2, H2a, H2b, failed.** No budget above 0 beat the linear model by 1 point of
  certified accuracy. Best budget above 0 against linear: 0.253 against 0.318 at
  1.58, 0.555 against 0.583 at 1.0, 0.775 against 0.768 at 0.5.
- **H3, failed.** The best budget for certified accuracy at 1.58 was 0, the
  linear model (0.318). The nonlinearity did not earn its keep there.
- **H6 (64 blocks), H5 (plain gradient descent)**: not run, cut by the time cap.

![Left: test accuracy of the model of the page, the Adam network and the twin. Right: certified accuracy; the model of the page has none at these radii.](stagewise-against-adam.png)

## What the promises do not say

- They bound how far an output can move, not what the network says. Nothing
  here says the answer is right.
- The certificate is in Euclidean distance on the pixels. A shift of the image
  by one pixel is small to a person and far in that distance.
- `e^budget` is an upper limit; the true slope is lower, so radii are
  pessimistic.
- The proofs are about real numbers. Section 5 says what rounding costs, for the
  blocks and the readout (not the input), and section 11 checks the norm limits of the stored weights
  exactly, outside Lean.
- Never raising the **training** squared error says nothing about test error or
  accuracy.
- The best solved weights are best for one block's objective, not for the whole
  network, and they are then divided by their norm.
- Dot-product attention is not covered, because a product has no slope limit on
  unbounded inputs (**recollected**). A windowed attention whose match is a `min`
  gate and whose weights are a sparsemax has a **proved** slope limit (section 9)
  once divided by 26.6 for a window of 16. The run that measured 9.7 times its
  scale was not divided, so its certificates are invalid as built, and the divided
  block did not learn the look-up in the time given (**measured**).

## The other statements named on this page

Each name the page calls proved and does not quote above, as the source has it, grouped by file.

```lean
theorem a_matrix_that_does_not_stretch_has_norm_at_most_one
    {rows columns : ℕ}
    (map : EuclideanSpace ℝ (Fin columns) →L[ℝ] EuclideanSpace ℝ (Fin rows))
    (weights : Matrix (Fin rows) (Fin columns) ℝ)
    (map_is_the_matrix : ∀ x r, map x r = (weights *ᵥ (⇑x)) r)
    (does_not_stretch : ∀ x : Fin columns → ℝ, ∑ r, (weights *ᵥ x) r ^ 2 ≤ ∑ c, x c ^ 2) :
    ‖map‖ ≤ 1 := by
```

```lean
theorem a_symmetric_matrix_whose_diagonal_outweighs_each_row_has_no_negative_direction
    {Index : Type*} [Fintype Index] [DecidableEq Index]
    (leftover : Matrix Index Index ℝ)
    (symmetric : ∀ i j, leftover i j = leftover j i)
    (diagonal_outweighs : ∀ i, ∑ j ∈ Finset.univ.erase i, |leftover i j| ≤ leftover i i)
    (x : Index → ℝ) :
    0 ≤ ∑ i, ∑ j, x i * (leftover i j * x j) := by
```

```lean
theorem the_cross_entropy_rises_by_at_most_its_slope_plus_a_quarter_of_the_squared_change
    {Class : Type*} [Fintype Class] [DecidableEq Class] [Nonempty Class]
    (scores change : Class → ℝ)
    (answer : Class) :
    -GET_LOG_PROBABILITY (fun label => scores label + change label) answer
      ≤ -GET_LOG_PROBABILITY scores answer
        + ∑ label, (GET_PROBABILITY scores label - if label = answer then 1 else 0)
            * change label
        + (∑ label, change label ^ 2) / 4 := by
```

```lean
theorem a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index)) :
    let stack             := RUN_RESIDUAL_LAYERS branches layer_count
    let stack_slope_limit := Real.toNNReal (Real.exp budget)
    LipschitzWith stack_slope_limit stack := by
```

```lean
theorem a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (budget_le_one : budget ≤ 1)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    (input other_input : Space) :
    (1 - (budget : ℝ)) * dist input other_input
      ≤ dist (RUN_RESIDUAL_LAYERS branches layer_count input)
          (RUN_RESIDUAL_LAYERS branches layer_count other_input) := by
```

```lean
theorem a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii
    {Value : Type*}
    {layers : ℕ → (ℤ → Value) → (ℤ → Value)}
    {radii : ℕ → ℕ}
    (each_layer_reads_its_window :
      ∀ layer_index, READS_ONLY_A_WINDOW (radii layer_index) (layers layer_index))
    (layer_count : ℕ) :
    READS_ONLY_A_WINDOW (∑ layer_index ∈ Finset.range layer_count, radii layer_index)
      (RUN_WINDOW_LAYERS layers layer_count) := by
```

```lean
theorem residual_stack_slope_is_at_most_compound_growth
    {branches : ℕ → Space → Space}
    (slopes_are_bounded :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    (layer_count : ℕ) :
    let stack_slope_limit := (1 + slope_limit) ^ layer_count  -- every layer can add `1 + slope_limit`
    let stack             := RUN_RESIDUAL_LAYERS branches layer_count
    LipschitzWith stack_slope_limit stack := by
```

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

```lean
theorem a_log_probability_moves_by_at_most_the_spread_of_the_nudges
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (scores nudged_scores : Class → ℝ)
    (lowest_nudge highest_nudge : ℝ)
    (every_nudge_is_at_least :
      ∀ label, lowest_nudge ≤ nudged_scores label - scores label)
    (every_nudge_is_at_most :
      ∀ label, nudged_scores label - scores label ≤ highest_nudge)
    (chosen : Class) :
    |GET_LOG_PROBABILITY nudged_scores chosen - GET_LOG_PROBABILITY scores chosen|
      ≤ highest_nudge - lowest_nudge := by
```

```lean
theorem a_nudge_within_the_certified_radius_does_not_change_the_winner
    {Space : Type*} [PseudoMetricSpace Space]
    {gap : Space → ℝ}
    {gap_slope : ℝ≥0}
    (gap_is_no_steeper : LipschitzWith gap_slope gap)
    (input nudged_input : Space)
    (nudge_is_within_the_radius : gap_slope * dist input nudged_input < gap input) :
    0 < gap nudged_input := by
```

```lean
theorem a_score_is_no_steeper_than_its_readout_row
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (readout_row : Space)
    (offset : ℝ) :
    LipschitzWith ‖readout_row‖₊ (fun features => inner ℝ readout_row features + offset) := by
```

```lean
theorem a_stack_of_linear_branches_sends_zero_to_zero
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    (branch_matrices : ℕ → Space →L[ℝ] Space)
    (layer_count : ℕ) :
    RUN_RESIDUAL_LAYERS (fun layer_index => ⇑(branch_matrices layer_index)) layer_count 0
      = 0 := by
```

```lean
theorem a_stack_with_rounded_branches_stays_within_depth_times_the_rounding_error
    {Space : Type*} [NormedAddCommGroup Space]
    {branches rounded_branches : ℕ → Space → Space}
    {slope_limit : ℝ≥0}
    (slopes_are_bounded :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    {rounding_error : ℝ}
    (each_branch_is_rounded_by_at_most :
      ∀ layer_index point,
        dist (branches layer_index point) (rounded_branches layer_index point)
          ≤ rounding_error)
    (layer_count : ℕ)
    (input : Space) :
    dist (RUN_RESIDUAL_LAYERS branches layer_count input)
        (RUN_RESIDUAL_LAYERS rounded_branches layer_count input)
      ≤ layer_count * (1 + (slope_limit : ℝ)) ^ layer_count * rounding_error := by
```

```lean
theorem a_step_of_plain_gradient_descent_moves_a_scaled_branch_by_the_square_of_its_scale
    (scale feature weight target learning_rate : ℝ) :
    let output   := fun any_weight : ℝ => scale * any_weight * feature
    let error    := output weight - target
    let gradient := scale * feature * error  -- of `(output - target) ^ 2 / 2` in the weight
    let stepped  := weight - learning_rate * gradient
    output stepped - output weight
      = -(learning_rate * scale ^ 2 * feature ^ 2 * error) := by
```

```lean
theorem a_sum_of_taps_is_no_steeper_than_the_sum_of_their_slopes
    {Space Output : Type*} [PseudoMetricSpace Space] [SeminormedAddCommGroup Output]
    {tap_count : ℕ}
    (taps : Fin tap_count → Space → Output)
    (tap_slopes : Fin tap_count → ℝ≥0)
    (each_tap_is_no_steeper : ∀ tap, LipschitzWith (tap_slopes tap) (taps tap)) :
    LipschitzWith (∑ tap, tap_slopes tap) (fun sequence => ∑ tap, taps tap sequence) := by
```

```lean
theorem a_weighted_average_of_bounded_values_moves_by_at_most_the_values_plus_the_weights
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    {position_count : ℕ}
    (weights other_weights : Fin position_count → ℝ)
    (values other_values : Fin position_count → Space)
    (value_size_limit value_move : ℝ)
    (weights_nonneg : ∀ position, 0 ≤ weights position)
    (weights_sum_to_one : ∑ position, weights position = 1)
    (other_values_are_bounded : ∀ position, ‖other_values position‖ ≤ value_size_limit)
    (values_move_by_at_most :
      ∀ position, ‖values position - other_values position‖ ≤ value_move) :
    ‖∑ position, weights position • values position
        - ∑ position, other_weights position • other_values position‖
      ≤ value_move
        + value_size_limit * ∑ position, |weights position - other_weights position| := by
```

```lean
theorem sorting_a_pair_keeps_its_length
    (first second : ℝ) :
    let larger  := (first + second) / 2 + |first - second| / 2
    let smaller := (first + second) / 2 - |first - second| / 2
    larger = max first second ∧ smaller = min first second
      ∧ larger ^ 2 + smaller ^ 2 = first ^ 2 + second ^ 2 := by
```

```lean
theorem the_first_adam_step_moves_a_scaled_branch_by_its_scale
    (scale feature weight stepped learning_rate : ℝ)
    (the_step_has_the_size_of_the_learning_rate : |stepped - weight| = |learning_rate|) :
    let output := fun any_weight : ℝ => scale * any_weight * feature
    |output stepped - output weight| = |learning_rate| * |scale| * |feature| := by
```

```lean
theorem the_gradient_of_half_the_squared_error_of_a_scaled_branch
    (scale feature weight target : ℝ) :
    HasDerivAt
      (fun any_weight : ℝ => (scale * any_weight * feature - target) ^ 2 / 2)
      (scale * feature * (scale * weight * feature - target)) weight := by
```

```lean
theorem the_nearest_point_of_a_convex_set_moves_no_more_than_the_point
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    {allowed : Set Space}
    (allowed_is_convex : Convex ℝ allowed)
    {point other_point nearest other_nearest : Space}
    (nearest_is_allowed : nearest ∈ allowed)
    (other_nearest_is_allowed : other_nearest ∈ allowed)
    (nearest_is_nearest :
      ‖point - nearest‖ = ⨅ candidate : allowed, ‖point - candidate‖)
    (other_nearest_is_nearest :
      ‖other_point - other_nearest‖ = ⨅ candidate : allowed, ‖other_point - candidate‖) :
    dist nearest other_nearest ≤ dist point other_point := by
```

```lean
theorem a_matrix_divided_by_its_norm_when_above_one_does_not_stretch
    {Matrices : Type*} [NormedAddCommGroup Matrices] [NormedSpace ℝ Matrices]
    (solved : Matrices) :
    ‖(1 / max 1 ‖solved‖) • solved‖ ≤ 1 := by
```

```lean
theorem the_shrinkage_of_a_capped_block_is_between_zero_and_its_scale
    (scale solved_norm : ℝ)
    (scale_nonneg : 0 ≤ scale) :
    let shrinkage := scale / max 1 solved_norm
    0 ≤ shrinkage ∧ shrinkage ≤ scale := by
```

```lean
theorem what_ridge_regression_fits_lies_inside_the_residual
    {Weights Data : Type*}
    [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (features : Weights →ₗ[ℝ] Data)
    (residual : Data)
    {decay : ℝ}
    (decay_nonneg : 0 ≤ decay)
    (solved : Weights)
    (normal_equations :
      ∀ direction,
        inner ℝ (residual - features solved) (features direction)
          = decay * inner ℝ solved direction) :
    ‖features solved‖ ^ 2 ≤ inner ℝ residual (features solved) := by
```

## How it scales

The features of the model of the page are not learned. On MNIST that cost 2.7
points against the same constraints with learned weights (**measured**). On
harder images and on text expect a larger price (**argued**). The solve costs the
cube of the width and the sums the square per example (**argued**). Images need
convolutions whose norm is computed, and text a causal stack (section 9).
Networks of this family are reported to certify less and to be less accurate
than unconstrained ones on larger image tasks (**recollected**). Whether one
solve per block stays useful at that size is **open**.

## What to do with it

- One solve per block removes the learning rate and is stable on the training
  error (**proved**). Do not expect a useful certificate or a good language model
  from it (**measured**).
- Keep the shrinkage between zero and two (**proved**).
- Read the depth from one run on held-out data (**proved** that one run gives
  every depth; the rule is **measured** and was not triggered).
- Compute the least budget from your data first, and do not expect it to choose
  the budget (**proved** / **measured**).
- Read a certified radius as gap over `readout slope × e^budget`, and print the
  gap (**proved**).
- Keep float32 for a certificate; recompute the limit before using float16 or
  8 bits (**proved** for the blocks and the readout, **measured**).
- If the certificate is the goal, train for the radius, and compare with the
  linear model first: on MNIST at radius 1.58 and 1.0 it certified more than any
  budget tried (**measured**, one seed).

## How this meets the squiggly line

The certificate is the picture of the book: a vertical error over a slope is a
horizontal distance. The loss and the scores see the vertical gap; the
certificate turns it into a distance to the boundary by paying the slope. Report
the gap beside every Euclidean radius.

## Check yourself

1. A gap of 3, a readout slope of 1.5 and a budget of `log 2`: what is the
   certified radius?
2. A block is added with shrinkage 3. Can the training squared error rise?
3. You cut a 16-block model to 4 blocks. What is its total budget, if the whole
   had budget 1?

**Answers.** 1. `3 / (1.5 × 2) = 1`. 2. Yes: the limit
`s × (2 − s) × ‖fitted‖²` is negative above 2, and the theorem of section 2 no
longer forbids a rise. 3. A quarter: the scale per block stays 1/16.

## Run it yourself

From the repository root, with MNIST on disk. Each of the two commands below
takes under 5 minutes on a laptop graphics card (the notebooks of section 9 give
their own commands; the first two of them ran 38 and 55 minutes, the attention
one 2). Run the second one first only if you want to rebuild the
checks of the Adam network; the first reads the stored numbers.

```
python scripts/machine_lock.py gpu run -- python -m jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=300 book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/stagewise_training.ipynb
python scripts/machine_lock.py gpu run -- python -m jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=300 book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/slope_budget.ipynb
```

## Our contributions

The ideas are established ones; what belongs to this page is a Lean chain from the block to the certificate, and the predictions that failed.

- **Negative result.** At certified radius 0.5, 1.0 and 1.58 on MNIST, a budget above 0 was predicted to beat the linear model (budget 0) by 1 point. None did: at 1.58 the best certified 0.253 against 0.318, one seed. **failed**.
- **Negative result.** The character model with slope limits, trained by Adam, was predicted to end within 0.15 nats of its twin with no limits. It ended 0.32 nats behind, one seed. **failed**.
- **Negative result.** The character model trained by one solve per block was predicted to reach a validation loss below 2.337 nats. The mean of three seeds was 2.615. **failed**.
- **Negative result.** The largest measured change of a log-probability was predicted to be below 1 percent of its proved limit for every budget. It was 23 percent at budget 1. **failed**.
- **Negative result.** A plain stack of fold convolutions was predicted to stay below 70 percent on a look-up task meant to need attention. It reached 99.2 percent, one seed. **failed**.
- **New proof in Lean.** The slope limit of the assembled window-attention block (`a_window_attention_block_stretches_by_at_most_root_window_on_values_plus_window_times_size_on_queries_and_keys`). **proved**.
- **New proof in Lean.** A readout step with no step size that never raises the cross-entropy, from Böhning's bound and Hoeffding's lemma (`a_readout_step_that_solves_the_quadratic_bound_never_raises_the_cross_entropy`); the method is known. **proved**.
- **New proof in Lean.** The largest singular value of a circular convolution is the largest of its symbols (`a_circular_convolution_is_no_steeper_than_its_largest_symbol`); known from Sedghi, Gupta and Long. **proved**.
- **Negative result.** Removing the cap on the solved matrix was predicted to leave the character model above 1.837 nats, and it did: it reached 2.386, one seed. **measured**.
- **New measurement.** A window attention block built from pieces that each spend no slope measured 9.7 times its allowed scale, so its certificates are not valid. One seed. **measured**.
- **New proof in Lean.** A check in whole numbers that a stored matrix does not stretch; the proof checked by Lean (`whole_number_weights_that_pass_the_check_do_not_stretch`) was written for this book. **proved**.
- **New measurement.** Rules on held-out error fixed the depth (stop at 24 blocks) and the budget (4 at 8 blocks); a width rule did not stop up to 4096. One seed. **measured**.
- **New proof in Lean.** The certified radius of a Lipschitz network and the descent of stagewise ridge regression; the proofs checked by Lean (`a_stack_with_a_slope_budget_keeps_its_answer_within_margin_over_slope`, `a_block_fitted_by_ridge_regression_never_raises_the_squared_error`) were written for this book. **proved**.
- **Known.** Lipschitz networks, invertible residual networks, the certified radius of Lipschitz-margin training, spectral normalisation, and stagewise additive modelling with random features and ridge regression.
