# The dimpled manifold: what training does to the slope off the data

**Proofs:** [`DimpleTraining.lean`](DimpleTraining.lean), [`Dimple.lean`](../the-dimpled-manifold/Dimple.lean).
**Experiments:** [`dimple_training.ipynb`](dimple_training.ipynb), with the predictions written before the run in [`PREDICTIONS-dimple-training.md`](PREDICTIONS-dimple-training.md).
**In the repository:** the chapter [The dimpled manifold](../the-dimpled-manifold/README.md) has the model and the first three theorems; this page is about training.

> Real data lies on a thin sheet inside the space of all inputs. The dimpled manifold
> hypothesis says a trained classifier puts its boundary right next to that sheet, so an
> adversarial example is a small step straight off it. In the squiggly line picture the
> step is the error divided by the slope of the model across the sheet.
>
> The loss on real data cannot see that slope, so its gradient in it is zero and training
> on real data never moves it: it stays where the random start put it. Three things do move
> it. Weight decay multiplies it by a fixed factor at each step, and the adversarial step
> grows by the inverse factor. Noise off the sheet charges the loss the slope squared times
> the noise squared, so the best slope across becomes zero. Training against the worst
> step charges the slope times the budget. With two layers the slope across is the outer
> weight times an inner weight that does not train, so it grows exactly as much as the
> outer weight grows. None of this needs a flat sheet: the same statements hold on a
> sphere. In one small network (**measured**, one
> seed) plain training made the slope across 17 times larger while the weights that read
> the directions off the sheet did not move at all; noise off the sheet brought it down to
> 1.3% of that with the same loss on real data. Two predictions failed: the local slope
> predicted the adversarial step within a factor 2 for 70% of the points, not 80%, and
> after training most of the slope was along the sheet, not across it.

**How to read this page.** Section 1 is the hypothesis in a picture. Section 2 fixes the
notation, with the standard names beside the book's words, and the model as PyTorch
pseudocode. Section 3 is an example you can do by hand. Sections 4 to 8 are five theorems,
the one with the most other theorems under it first: what weight decay does to the
adversarial step, what two layers do to the slope across, what noise and adversarial
training charge, why plain training cannot move the slope, and curved sheets. Section 9 is
what a trained network does, and Section 10 is what to do with it. Read a theorem's plain
words first and its Lean statement only if you want the exact hypotheses.

**Prerequisites.** **You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md)
and [The dimpled manifold](../the-dimpled-manifold/README.md). Section 6 uses the page
[Smoothing](../../connection-to-heat-and-smoothing/heat/README.md) for what noise does
to a function.

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The chapter [The dimpled manifold](../the-dimpled-manifold/README.md)
> says a model can be gentle along the data and steep across it, and that the loss cannot
> tell. It left open what training does to the steep part. This page answers that for a
> flat sheet, for two layers and for a sphere, and measures it on a network.

## 1. The hypothesis in a picture

Shamir, Melamed and BenShmuel proposed the dimpled manifold model in 2021
([@shamir2021dimpled], **recollected**). It was a large part of the inspiration for the
squiggly line. Adversarial examples themselves are older ([@szegedy2014intriguing],
[@goodfellow2015explaining], **recollected**).

Real data does not fill its space. Images lie on a thin sheet inside the space of all
pixel grids. Call the sheet the **data manifold**. The hypothesis says a trained
classifier draws its boundary along the sheet, and dips it a little to one side or the
other, in shallow dimples, to put each training example on the correct side. An
adversarial example is then a small step straight off the sheet, across a dimple. The step
is small because the boundary was already next to the data. It looks like noise because it
points in a direction no real data goes.

In the terms of this book: split an input into its **position** on the sheet and its
**height** off it. Real data has height zero. Take a model that is some function of the
position plus a slope times the height. The inputs where the model gives a wrong label
form a second sheet, at the height `(wrong label − output) / slope`. A steeper slope
brings that second sheet nearer to the data.

![Two panels with the position on the sheet across and the height off the sheet up. The sheet is the line at height zero with three data points on it. A curve above it marks where the model gives the wrong label, and an arrow goes from each data point straight up to the curve. With slope 1 the curve is about one unit above the sheet, and with slope 5 it is about a fifth of a unit above.](dimple-diagram.png)

*The model `profile(position) + K × height`. Black: the sheet, with three real data points. Purple: the inputs where the model gives a wrong label, at the height `(wrong label − profile(position)) / K`. Blue: the adversarial step, straight off the sheet. Left: `K = 1`. Right: `K = 5`, where every step is a fifth as long. The loss on the three data points is the same in both panels. Drawn from the formulas of the chapter [The dimpled manifold](../the-dimpled-manifold/README.md).*

## 2. Setting and notation

| The book's word | Standard name | Symbol here | Meaning |
|---|---|---|---|
| the sheet | data manifold | | where real inputs lie |
| position | coordinates on the manifold | `position` | where an input is on the sheet |
| height | off-manifold (normal) coordinate | `height` | how far an input is off the sheet; zero for real data |
| profile | the function restricted to the manifold | `profile` | what the model does on real data |
| slope across | off-manifold gradient norm, normal Lipschitz constant | `K` | the slope of the model in the height |
| slope along | on-manifold gradient norm | | the slope of the model in the position |
| adversarial step | minimal adversarial perturbation | `error / K` | the shortest step off the sheet that changes the output by `error` |
| weight decay | L2 regularisation, decoupled as in AdamW | `decay` | each step also subtracts `learning_rate × decay × weight` |
| noise off the sheet | input noise augmentation | `noise` | a random height added to a real input in training |
| budget | perturbation radius, epsilon | `budget` | the largest step the adversary may take |

The model and the one step of training that this page studies:

```python
def model(position, height, K):
    return profile(position) + K * height          # real data has height == 0

def take_step_on_the_slope_across(K, learning_rate, decay, slope_of_the_loss):
    return K - learning_rate * (slope_of_the_loss + decay * K)

def adversarial_input(position, wrong_label, K):
    return position, (wrong_label - profile(position)) / K   # straight off the sheet

def two_layers(position, height, outer, inner_along, inner_across):
    return outer * (inner_along * position + inner_across * height)   # K == outer * inner_across
```

The squiggly line theorem measures how near a model's curve is to a data point. For this
model the nearest-point distance of a real data point is between the vertical error over
`√(1 + (slope along + K)²)` and the vertical error over `K`
(**proved**: `nearest_distance_of_dimpled_model_is_between_two_bounds`, in the chapter
[The dimpled manifold](../the-dimpled-manifold/README.md)). So for a large `K` the
nearest-point distance is the adversarial step.

## 3. An example you can do by hand

A real input sits at a position where the model gives 0.3. The label that an adversary
wants is 1, so the error to make up is 0.7. The slope across the sheet starts at `K = 10`.

- **The adversarial step.** `0.7 / 10 = 0.07`, straight off the sheet.
- **Plain training.** The loss at the real input is a function of `1 − 0.3` or of the true
  label minus 0.3. Neither contains `K`. Its slope in `K` is zero, and after any number of
  steps `K` is still 10 and the step is still 0.07.
- **Weight decay.** With a learning rate of 0.1 and a decay of 0.5, each step multiplies
  `K` by `1 − 0.1 × 0.5 = 0.95`. After 14 steps `K = 10 × 0.95¹⁴ = 4.88` and the step is
  `0.7 / 4.88 = 0.143`: twice as far, after about 14 steps.
- **Noise off the sheet.** Train on the input moved off the sheet by `+0.1` and by `−0.1`.
  The model gives `0.3 + 10 × 0.1 = 1.3` and `0.3 − 1 = −0.7`. Against a true label of 0.3
  the squared losses are `1² = 1` and `1² = 1`, so the average is 1, where real data alone
  gave 0. The formula says `0² + 10² × 0.1² = 1`. The only way to lower it is a smaller `K`.
- **The worst step.** With a budget of 0.05 the adversary can make the miss as large as
  `|0| + 10 × 0.05 = 0.5`.
- **Two layers.** `outer = 2` and `inner_across = 5` give `K = 10`. Training on real data
  moves `outer` to 6 and cannot move `inner_across`. Now `K = 30` and the adversarial step
  is `0.7 / 30 = 0.023`: three times nearer, because the outer weight is three times
  larger.

## 4. Theorem 1: weight decay lengthens the adversarial step

**In plain words.** On real data the slope across the sheet feels only the weight decay.
Each step multiplies it by `1 − learning_rate × decay`. The adversarial step is the error
over that slope, so each step divides it by the same factor, and it grows. With no
decay the slope across stays exactly where it started.

```lean
theorem weight_decay_lengthens_the_adversarial_step_by_the_inverse_factor
    (learning_rate : ℝ)
    (decay : ℝ)
    (start : ℝ)
    (error : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate decay 0)^[step_count] start
    let share_left := (1 - learning_rate * decay) ^ step_count
    let step_after := error / trained
    let step_before := error / start
    step_after = step_before / share_left := by
```

It rests on the factor itself, and on the case with no decay:

```lean
theorem weight_decay_shrinks_the_dimple_slope_by_a_fixed_factor_each_step
    (learning_rate : ℝ)
    (decay : ℝ)
    (start : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate decay 0)^[step_count] start
    let share_left := (1 - learning_rate * decay) ^ step_count
    trained = share_left * start := by
```

```lean
theorem gradient_descent_on_real_data_leaves_the_dimple_slope_where_it_started
    (learning_rate : ℝ)
    (start : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate 0 0)^[step_count] start
    trained = start := by
```

**Why it is true.** The step is the weight minus the learning rate times the slope of the
loss plus the decay times the weight. The slope of the loss is zero (Theorem 4). What is
left is the weight times `1 − learning_rate × decay`, and doing that `n` times gives the
power.

**What it means.** Weight decay is usually explained as a preference for small weights.
The step here is the decoupled form used by AdamW ([@loshchilov2019decoupled],
**recollected**), where the decay acts on the weight and not through the gradient.
Here it is the only force on the slope across the sheet, and what it buys is distance to
the nearest adversarial input. The time it takes to double that distance is
`ln 2 / (learning_rate × decay)` steps (**argued**, from the formula, for a small
`learning_rate × decay`).

![Two panels against the gradient step. Left: the slope across stays at 10 without weight decay and falls on the formula curve with weight decay. Right: the adversarial step stays at 0.1 without decay and rises on a straight line in a log plot with decay.](dimple-slope-under-training.png)

*Gradient descent on real data for 200 steps, starting at `K = 10`, **measured** by the sections C2 and C3 of [`dimple_training.ipynb`](dimple_training.ipynb). Grey: no weight decay; `K` and the adversarial step do not move at all (the gradient from autograd is exactly zero). Blue: with weight decay, measured. Green: the formula `(1 − learning_rate × decay)^n × K₀` on the left and the first step over that factor on the right; the measured values agree to 1e-15.*

## 5. Theorem 2: with two layers the slope across grows with the outer weight

**In plain words.** Put a unit between the input and the output. It has a weight along the
sheet and a weight across it, and an outer weight multiplies what it computes. The slope
across is the outer weight times the inner weight across. Real data cannot train the inner
weight across. It does train the outer weight. So the slope across is multiplied by
whatever factor the outer weight grows by.

```lean
theorem the_dimple_slope_of_two_layers_grows_with_the_outer_weight
    {outer_before : ℝ}
    (outer_after : ℝ)
    (inner_across : ℝ)
    (outer_before_ne_zero : outer_before ≠ 0) :
    let dimple_slope_before := outer_before * inner_across
    let dimple_slope_after := outer_after * inner_across
    let growth_of_the_outer_weight := outer_after / outer_before
    dimple_slope_after = growth_of_the_outer_weight * dimple_slope_before := by
```

```lean
theorem the_dimple_slope_of_two_layers_is_the_outer_weight_times_the_inner_weight_across
    (outer inner_along inner_across : ℝ)
    (position height : ℝ) :
    let output := GET_TWO_LAYER_DIMPLED_OUTPUT outer inner_along inner_across position height
    let output_on_the_sheet :=
      GET_TWO_LAYER_DIMPLED_OUTPUT outer inner_along inner_across position 0
    let dimple_slope := outer * inner_across
    output = output_on_the_sheet + dimple_slope * height := by
```

```lean
theorem the_slope_of_the_loss_in_the_inner_weight_across_is_zero_on_real_data
    (loss_fn : RealFunction)
    (outer inner_along : ℝ)
    (position : ℝ)
    (label : ℝ)
    (inner_across : ℝ) :
    HasDerivAt
      (fun weight_across =>
        loss_fn (label
          - GET_TWO_LAYER_DIMPLED_OUTPUT outer inner_along weight_across position 0))
      0 inner_across := by
```

**Why it is true.** On real data the height is zero, so the inner weight across is
multiplied by zero in the output, and the loss does not depend on it. The outer weight
multiplies the whole unit, so it multiplies the slope across too.

**What it means.** This is one answer to "why does the slope across end up large". The
random start gives every unit some weight across the sheet, because the start does not
know where the sheet is. Training then fits the data by making the later layers larger,
and every bit of that growth is passed on to the directions off the sheet. Nothing has to
want a dimple. That later layers grow in training is **measured** in Section 9, not
proved.

![Two panels against the gradient step. Left: the outer weight and the inner weight along the sheet rise together from 0.5 to 1.41, and the inner weight across the sheet stays at 0.8. Right: the slope across rises from 0.4 to 1.13 on the formula line.](two-layers-dimple.png)

*The model with two layers trained on real data by gradient descent, **measured** by the section C6 of [`dimple_training.ipynb`](dimple_training.ipynb). Left: the three weights. The inner weight across the sheet (grey) moves by exactly zero. The outer weight grows 2.83 times. Right: the slope across, `outer × inner_across`, measured (blue), on the formula `outer / outer at the start × slope across at the start` (green), to 4e-16. No data asked for a slope across, and it grew 2.83 times.*

## 6. Theorem 3: noise off the sheet and the worst step both charge the slope

**In plain words.** Move a real input off the sheet by a height `+noise` and by `−noise`
and train on both. The average squared loss is the squared miss on the sheet plus
`K² × noise²`. Now the loss sees the slope across, and the best value for it is zero. An
adversary who may move the input by at most `budget` can make the miss as large as
`|miss| + |K| × budget`, and no larger.

```lean
theorem with_noise_off_the_manifold_the_best_dimple_slope_is_zero
    (miss : ℝ)
    (slope : ℝ)
    {noise : ℝ}
    (noise_ne_zero : noise ≠ 0) :
    let loss_with_noise := miss ^ 2 + slope ^ 2 * noise ^ 2
    let loss_at_slope_zero := miss ^ 2
    loss_at_slope_zero ≤ loss_with_noise
      ∧ (loss_with_noise = loss_at_slope_zero ↔ slope = 0) := by
```

```lean
theorem noise_off_the_manifold_charges_the_dimple_slope_squared
    {Position : Type*}
    (profile : Model Position)
    (slope : ℝ)
    (position : Position)
    (label : ℝ)
    (noise : ℝ) :
    let dimpled_model := EVALUATE_DIMPLED_MODEL profile slope
    let input_above : DimpledInput Position := (position, noise)
    let input_below : DimpledInput Position := (position, -noise)
    let average_loss :=
      ((label - dimpled_model input_above) ^ 2 + (label - dimpled_model input_below) ^ 2) / 2
    let miss_on_the_sheet := label - profile position
    average_loss = miss_on_the_sheet ^ 2 + slope ^ 2 * noise ^ 2 := by
```

```lean
theorem the_worst_step_off_the_manifold_adds_the_slope_times_the_budget
    (miss : ℝ)
    (slope : ℝ)
    {budget : ℝ}
    (budget_nonneg : 0 ≤ budget) :
    let worst_miss := |miss| + |slope| * budget
    (∀ height, |height| ≤ budget → |miss - slope * height| ≤ worst_miss)
      ∧ ∃ height, |height| ≤ budget ∧ |miss - slope * height| = worst_miss := by
```

**Why it is true.** At the two heights the output is the output on the sheet plus and
minus `K × noise`. Square both misses and add: the cross terms cancel. For the worst step,
the miss changes by `K × height`, which is at most `|K| × budget` in size, and the step
that pushes the way the miss already points reaches it.

**What it means.** Training with input noise is the same as a penalty on the slope
([@bishop1995training], **recollected**), and here the penalty lands exactly on the part of
the slope that real data cannot see. Adversarial training ([@madry2018towards],
**recollected**) charges the slope itself, not its square, so it does not stop pushing
when the slope is small. Both work only if the noise or the adversary leaves the sheet. A
step along the sheet tests the profile, which real data already trains.

![Two panels. Left: the loss with noise against the slope across for three noise levels, measured markers on parabolas that rise faster for more noise. Right: the worst miss within a budget against the budget for two slopes, markers from a grid search on two straight lines.](noise-charges-the-slope.png)

***Measured** by the sections C4 and C5 of [`dimple_training.ipynb`](dimple_training.ipynb). Left: the average squared loss at the heights `+noise` and `−noise` for three noise levels (markers), on `miss² + K² × noise²` (green), to 9e-16; with 100 000 Gaussian heights in place of the two, the average is within 0.92% of it. Right: the largest miss over a grid of heights within the budget (markers), on `|miss| + |K| × budget` (green), to 4e-16 over 16 cases of signs, slopes and budgets.*

## 7. Theorem 4: plain training cannot move the slope across

**In plain words.** On real data the loss is the same for every slope across the sheet, so
its slope in `K` is zero. Gradient descent has nothing to follow.

```lean
theorem the_slope_of_the_loss_in_the_dimple_slope_is_zero_on_real_data
    {Position : Type*}
    (loss_fn : RealFunction)
    (profile : Model Position)
    (position : Position)
    (label : ℝ)
    (slope : ℝ) :
    HasDerivAt
      (fun dimple_slope =>
        loss_fn (label
          - EVALUATE_DIMPLED_MODEL profile dimple_slope (PLACE_ON_MANIFOLD position)))
      0 slope := by
```

It is the calculus form of a theorem of the chapter
[The dimpled manifold](../the-dimpled-manifold/README.md):

```lean
theorem loss_on_the_manifold_does_not_see_the_dimple_slope
    (loss_fn : RealFunction)
    (profile : Model Position)
    (slope : ℝ)
    (position : Position)
    (label : ℝ) :
    let dimpled_model := EVALUATE_DIMPLED_MODEL profile slope
    let data_point : DataPoint (DimpledInput Position) :=
      (PLACE_ON_MANIFOLD position, label)
    let loss_of_dimpled := GET_RESIDUAL_LOSS loss_fn dimpled_model data_point
    let loss_of_profile := loss_fn (label - profile position)
    loss_of_dimpled = loss_of_profile := by
```

**Why it is true.** A function that does not change has slope zero.

**What it means.** A low training loss and a low test loss say nothing about the slope
across the sheet, because test data is on the sheet too. Two models can agree on every
real input and differ without limit in how near their adversarial inputs are. In a network
the same thing holds for every weight that reads only a coordinate off the sheet: its
gradient is the sum over the data of something times that coordinate, and the coordinate
is zero (**measured** below for a whole first layer; **proved** for one unit).

![Two panels of the length of the columns of the first weight matrix against the training step. With Adam and no decay the 18 columns off the sheet stay flat while the 2 columns of the sheet grow. With AdamW the 18 columns fall on the formula line.](off-sheet-weights-in-a-network.png)

*A ReLU network of 20, 64, 64 and 1 units trained on data whose last 18 coordinates are zero, **measured** by the sections C8 and C9 of [`dimple_training.ipynb`](dimple_training.ipynb). Orange: the length of the 18 columns of the first weight matrix that read those coordinates. Blue: the length of the 2 columns that read the sheet. Left: Adam with no decay. The 18 columns move by exactly zero in 5 000 steps (also with plain gradient descent), while the 2 columns of the sheet move. Right: AdamW with decay 0.1. The 18 columns are `(1 − learning_rate × decay)^n` times their start (green), 0.6065 after 5 000 steps, to 1e-14.*

## 8. Theorem 5: the sheet does not have to be flat

**In plain words.** A curved sheet is described by three things: the **foot** of an input
(the point of the sheet under it), its **height** (how far off the sheet it is), and a way
to **place** an input at a given height over a given point. If these fit together, then
everything above holds: the loss on the sheet does not see the slope across, and any label
is one step off the sheet, of length the error over the slope.

```lean
theorem on_a_curved_sheet_any_label_is_one_step_off_the_sheet
    {Input Position : Type*} [PseudoMetricSpace Input]
    (profile : Position → ℝ)
    {slope : ℝ}
    (slope_ne_zero : slope ≠ 0)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    (foot_of_a_placed_input : ∀ position offset, foot (place position offset) = position)
    (height_of_a_placed_input : ∀ position offset, height (place position offset) = offset)
    (a_step_is_as_long_as_its_height :
      ∀ position offset, dist (place position offset) (place position 0) = |offset|)
    (position : Position)
    (label : ℝ) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let adversarial_input := place position ((label - profile position) / slope)
    let input_on_the_sheet := place position 0
    model adversarial_input = label
      ∧ dist adversarial_input input_on_the_sheet = |label - profile position| / |slope| := by
```

```lean
theorem on_a_curved_sheet_the_loss_does_not_see_the_slope_across
    {Input Position : Type*}
    (loss_fn : RealFunction)
    (profile : Position → ℝ)
    (slope : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    (foot_of_a_placed_input : ∀ position offset, foot (place position offset) = position)
    (height_of_a_placed_input : ∀ position offset, height (place position offset) = offset)
    (position : Position)
    (label : ℝ) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let input_on_the_sheet := place position 0
    loss_fn (label - model input_on_the_sheet) = loss_fn (label - profile position) := by
```

A sphere is such a sheet. The step off it is along the radius:

```lean
theorem a_sphere_is_a_curved_sheet
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    {offset : ℝ}
    (offset_is_above_minus_radius : -radius < offset) :
    let placed := (1 + offset / radius) • point
    let foot_of_placed := (radius / ‖placed‖) • placed
    dist placed point = |offset|
      ∧ ‖placed‖ - radius = offset
      ∧ foot_of_placed = point := by
```

**Why it is true.** The proofs for the flat sheet used only three facts: a placed input
has the position it was placed over, the height it was placed at, and it is that height
away from the sheet. Scaling a point of a sphere by `1 + height / radius` has all three.

**What it means.** The flat sheet was a convenience. What the argument needs is that
"off the sheet" is a direction real data never moves in. The sphere works for heights
above minus the radius, which is as far as the foot of an input is defined. For a sheet
with sharper bends the same holds within the distance where every input has one nearest
point of the sheet (**argued**; the name for that distance is the reach of the manifold).

![Two panels. Left: a circle of radius 2 with six data points on it, and from each one a short segment along the radius to its adversarial point, long for slope 1 and short for slope 5. Right: the measured distance of the adversarial point against the error over the slope, for the circle and for a sphere in ten dimensions, all on the line of equality.](curved-sheet.png)

*A curved sheet, **measured** by the section C7 of [`dimple_training.ipynb`](dimple_training.ipynb). Left: a circle of radius 2 in the plane. Black: data points. Orange and blue: the inputs that get the wrong label, for `K = 1` and `K = 5`; each is on the ray through its data point. Right: the distance from the data point to its adversarial input, measured, against `|error| / K`, for the circle and for a sphere of radius 2 in 10 dimensions. The largest gap is 7e-14, and the loss on the sheet is the same for every `K`.*

## 9. What a trained network does

Inputs have 20 coordinates. The sheet is the first 2, and the other 18 are zero on all
real data. There are 1 000 training points, the label is `sin(3 × p₁) + p₂`, and the
network is a ReLU network of 20, 64, 64 and 1 units trained with Adam for 5 000 steps. At
a point, the **slope across** is the length of the gradient of the output in the 18
coordinates and the **slope along** is its length in the 2. Five ways of training are
compared, with one seed each: the start before any training, plain training, AdamW with
decay 0.1, Gaussian noise of standard deviation 0.1 on the 18 coordinates, and training
against a step of 0.1 off the sheet along the gradient of the loss.

![Two bar charts over five ways of training. Left: the median slope across and the median slope along. The slope along is about 2.2 for every trained network. The slope across is 0.08 at the start, 1.43 after plain training, 0.96 with weight decay and near zero with noise or an adversary off the sheet. Right: the loss on new real points, near 1 at the start and between 0.00002 and 0.0001 for the four trained networks.](slope-across-after-training.png)

***Measured** by the sections P1 and P3 to P6 of [`dimple_training.ipynb`](dimple_training.ipynb), one seed. Left: the median over the 1 000 training points of the slope across (purple) and the slope along (blue). Right: the mean squared loss on 1 000 new real points, on a log axis. The four trained networks do the same job on real data and differ by a factor of 80 in the slope across.*

| way of training | slope across | slope along | loss on new real points | median smallest step off the sheet for a change of 0.5 |
|---|---|---|---|---|
| the start | 0.082 | 0.044 | 0.93 | 18.1 |
| plain | 1.43 | 2.27 | 0.000022 | 0.40 |
| weight decay 0.1 | 0.96 | 2.22 | 0.000050 | 0.57 |
| noise off the sheet | 0.018 | 2.19 | 0.000021 | 20.6 |
| adversary off the sheet | 0.035 | 2.32 | 0.000093 | beyond 1 000 |

- **Plain training made the slope across 17 times larger** (0.082 to 1.43; predicted more
  than 1.5 times: **held**). The 18 columns of the first layer that read the directions off
  the sheet did not move (Section 7), so all of that growth came from the layers after
  them, which is what Theorem 2 says for one unit.
- **Weight decay lowered it to 0.68 of the plain value** (predicted under 0.7: **held**,
  narrowly). The first-layer columns alone fell to 0.61, so the later layers gave a little
  back. The median adversarial step grew from 0.40 to 0.57.
- **Noise off the sheet removed it**: 1.3% of the plain value (predicted under 25%:
  **held**), with the same loss on new real points (0.000021 against 0.000022). The median
  adversarial step went from 0.40 to 20.6. Real data could not tell the two networks apart.
- **An adversary off the sheet did the same**: 2.5% of the plain value (predicted under
  50%: **held**). For 930 of the 1 000 points no step off the sheet up to 1 000 changed the
  output by 0.5. It cost more on real data than noise did: the loss on new points is four
  times the plain one.
- **Most of the slope was not across the sheet.** The prediction was that after plain
  training more than half of the squared gradient lies off the sheet. It **failed**: the
  median share is 0.30 (it is 0.77 at the start, where 18 of 20 random directions are off
  the sheet). The slope along the sheet, 2.27, is what the labels need: `sin(3 × p₁)` has
  slopes up to 3. So in this run the shortest way to change the output is along the sheet.
  That is not an adversarial example, because along the sheet the true label changes too.
  What the run supports is the weaker statement: a slope across of 1.43 that no data asked
  for, where 0.018 does the same job.

![Two panels. Left: for the plain network, the measured smallest step off the sheet against one half over the slope across, on log axes. Most points lie on the line of equality inside a band of a factor two, and a minority lie far above it. Right: bars of the median smallest step for the five ways of training: 18.1 at the start, 0.40 plain, 0.57 with weight decay, 20.6 with noise, and beyond 1 000 with an adversary.](adversarial-distance-in-a-network.png)

***Measured** by the section P2 of [`dimple_training.ipynb`](dimple_training.ipynb), one seed. Left: the plain network. For each training point, the smallest step along the gradient in the 18 coordinates that raises the output by 0.5 (found on a grid and then by bisection) against the guess `0.5 / slope across`. Green: equality, with the band of a factor 2. The 64 points that never reach the change are not drawn. Right: the median of that smallest step for each way of training (higher is safer). The hatched bar is a median beyond the largest step tried.*

The formula of the page is that the adversarial step is the error over the slope across.
For a network the slope is local, so the prediction was that the measured smallest step is
within a factor 2 of `0.5 / slope across` for at least 80% of the points. It **failed**:
70.0% are. The median of measured over guessed is 1.03, so where the guess is right it is
right closely, and it is never too long by much: the points off the line are all above it.
A ReLU network is a straight piece only near the point. A step of 0.4 leaves that piece,
the slope across changes, and for 64 of the 1 000 points the output never rises by 0.5 in
that direction at all. So the local slope gives the adversarial step when the step is
short, and a lower bound in practice when it is not (**measured**, one seed; the formula
is **proved** only for a slope that is the same at every height).

## 10. What to do with it

- **Do not read robustness from the loss.** A low loss on real data, training or test, is
  the same for every slope across the sheet (**proved**). Measure the slope across
  directly: the length of the gradient of the output in the input, or the smallest step
  that changes the answer.
- **Use weight decay for distance, and know its clock.** On the weights that real data
  cannot train, decay is the only force, and it multiplies them by
  `1 − learning_rate × decay` per step (**proved**). In one run AdamW with decay 0.1 lowered the slope across to 0.68 of the plain value and lengthened the median adversarial step from 0.40 to 0.57 (**measured**, one seed). It is the slowest of the three tools: doubling the step takes `ln 2 / (learning_rate × decay)` steps.
- **Add noise that leaves the sheet.** Noise charges the slope across squared times the
  noise squared (**proved**). In one run, noise of 0.1 on the coordinates off the sheet lowered the slope across to 1.3% of the plain value, and the loss on new real data did not change (**measured**, one seed). The noise has to leave the sheet. If the sheet is not known, noise in every direction does, at the price of also smoothing along the sheet.
- **Train against the worst step when the budget is known.** It charges the slope times
  the budget (**proved**). In one run it lowered the slope across to 2.5% of the plain value, and the loss on new real data was four times the plain one (**measured**, one seed).
- **Expect the slope across to grow with training, not shrink.** With two layers it grows
  by the factor by which the outer weight grows (**proved**). In one run plain training made it 17 times larger than at the start while fitting the data (**measured**, one seed). A model that has trained longer, or whose later layers are larger, is not safer for it.
- **Remove what the data does not use, when you can.** A weight that reads only a
  coordinate that is zero on all real data is never trained (**proved** for one unit). If
  the coordinates off the sheet are known, drop them or project the input onto the sheet
  before the model (**argued**).

## How this meets the squiggly line

The theorem says being near the data has a price, and the price is slope. This page says
where the price is paid and who pays it. It is paid across the sheet, where the loss does
not look ([What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)),
and training on real data neither raises nor lowers it. Weight decay, noise and an
adversary are three ways to make the loss look there. Each one lowers the slope across,
and by the two bounds of the chapter [The dimpled manifold](../the-dimpled-manifold/README.md)
each one moves the curve away from the data in the nearest-point sense while leaving the
vertical error on real data alone.

## What is not shown

- **Why the later layers grow.** Theorem 2 says the slope across grows by the growth of
  the outer weight. That the outer weights grow is measured here once and not proved.
  **Open.**
- **The size of the slope across at the start.** It depends on how the weights are drawn.
  The page takes it as given. **Open** here; it is a question about initialisation.
- **Networks with more than one unit, in Lean.** That a first-layer weight which reads a
  zero coordinate does not train is **proved** for one unit and **measured** for a layer
  of 64. The general statement is the same argument and is not written in Lean.
- **Sheets with sharp bends.** Theorem 5 covers any sheet with a foot, a height and a
  placing map, and shows a sphere has them. A general curved manifold has them only near
  the sheet. **Argued.**
- **Classifiers.** The model has a real output and a squared or any other loss of the
  miss. The hypothesis is about decision boundaries. For a boundary `output = 0` the
  adversarial step is `|output| / K`, which is the same formula (**argued**).
- **That real image data is a thin sheet.** Taken from the paper, **recollected**.

## Run it yourself

```bash
cd book/connection-to-generalisation-and-robustness/dimpled-manifold
python -m jupyter nbconvert --to notebook --execute --inplace dimple_training.ipynb
```

It runs in under a minute on a processor (five small networks, 5 000 steps each). The last cell of the notebook gives the command used here. The predictions were written first, in [`PREDICTIONS-dimple-training.md`](PREDICTIONS-dimple-training.md): nine checks of formulas, which all hold, and six hypotheses, of which four held and two failed.

## Check yourself

1. A model has `K = 20` across the sheet and misses a wanted wrong label by 0.5. How long
   is the adversarial step? *(0.5 / 20 = 0.025.)*
2. You train for 1 000 more steps on real data with no weight decay. What is `K` now?
   *(Still 20. The slope of the loss in `K` is zero.)*
3. With `learning_rate = 0.01` and `decay = 0.1`, by what factor has the adversarial step
   grown after 1 000 steps? *(1 / (1 − 0.001)¹⁰⁰⁰ ≈ e ≈ 2.72.)*
4. Noise of size 0.1 off the sheet, `K = 20`, a perfect fit on the sheet. What is the loss
   with noise? *(0 + 20² × 0.1² = 4.)*
5. Why does noise along the sheet not help? *(It moves the input to another real
   position, where the profile is already trained. The slope across never enters.)*
6. A two-layer model's outer weight grows from 0.5 to 4 in training. What happens to the
   adversarial step? *(The slope across grows 8 times, so the step is 8 times shorter.)*

## Key takeaways

- The adversarial step is the error over the slope across the sheet, and the loss on real
  data is blind to that slope, so plain training leaves it where the start put it
  (**proved**).
- Weight decay multiplies the slope across by `1 − learning_rate × decay` per step and
  lengthens the adversarial step by the inverse (**proved**).
- Noise off the sheet charges `K² × noise²` and makes zero the best slope across; the
  worst step within a budget charges `|K| × budget` (**proved**).
- With two layers the slope across is the outer weight times an inner weight that does not
  train, so it grows as the outer weight grows (**proved**).
- The same holds on a sphere, with the step along the radius (**proved**).
- One small network, **measured**, one seed: plain training made the slope across 17 times larger with the weights off the sheet unmoved; weight decay brought it to 0.68, an adversary to 2.5% and noise off the sheet to 1.3% of that, the last with no change in the loss on real data. Two predictions **failed**: the local slope gave the adversarial step within a factor 2 for 70% of the points, not 80%, and after training 30% of the squared slope was across the sheet, not more than half.

## Bibliography

- [@shamir2021dimpled]
- [@szegedy2014intriguing]
- [@goodfellow2015explaining]
- [@madry2018towards]
- [@bishop1995training]
- [@loshchilov2019decoupled]
