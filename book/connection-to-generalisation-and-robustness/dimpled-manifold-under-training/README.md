# The dimpled manifold: what training does to the slope off the data

**Proofs:** [`DimpleTraining.lean`](DimpleTraining.lean), [`DimpleLayer.lean`](DimpleLayer.lean), [`Dimple.lean`](../the-dimpled-manifold/Dimple.lean).
**Experiments:** [`dimple_training.ipynb`](dimple_training.ipynb), with the predictions written before the run in [`PREDICTIONS-dimple-training.md`](PREDICTIONS-dimple-training.md) and, for the controls and the curved sheet, in [`PREDICTIONS-dimpled-manifold-followup.md`](PREDICTIONS-dimpled-manifold-followup.md).
**In the repository:** the chapter [The dimpled manifold](../the-dimpled-manifold/README.md) has the model and the first three theorems; this page is about training.

> **Why it matters.** Whether training itself makes the dimples is a separate question from whether they
> exist.
>
> **Where it fits.** The full page behind [The dimpled manifold](../the-dimpled-manifold/README.md).
> [Ensembles and the ideal
> denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) opens the
> next part.

> Real data lies on a thin sheet inside the space of all inputs. The dimpled manifold
> hypothesis says a trained classifier puts its boundary right next to that sheet, so an
> adversarial example is a small step straight off it. In the squiggly line picture the
> step is the error divided by the slope of the model across the sheet.
>
> The loss on real data cannot see that slope. Where the slope across is a weight of its
> own, as in one layer, its gradient is zero and training on real data never moves it: it
> stays where the random start put it. With two layers it is not a weight of its own, and
> it moves with the outer weight, as the end of this summary says. Three things lower
> it. Weight decay multiplies it by a fixed factor at each step, and the adversarial step
> grows by the inverse factor. Noise off the sheet charges the loss the slope squared times
> the noise squared, so the best slope across becomes zero. Training against the worst
> step adds the slope times the budget to the miss. With two layers the slope across is the outer
> weight times an inner weight that does not train, so it grows exactly as much as the
> outer weight grows. The blindness of the loss and the statement for one step are also
> **proved** on a sphere, and so are weight decay, noise and the worst step across the sheet
> and two layers. Noise along the tangent makes zero the wrong slope across (**proved**);
> on a circle noise or a step in every direction is **measured** in Section 8. In one small network (**measured**, one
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
what a trained network does, and Section 10 is what to do with it. Each theorem has its statement in Lean, a reading of it
aloud, what it rests on, the reason, a figure and a key takeaway. Read a theorem's plain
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
[The dimpled manifold](../the-dimpled-manifold/README.md)). The two bounds close up as `K`
grows, so for a large `K` the nearest-point distance is the adversarial step (**argued**
from the two bounds; **measured**: with a profile `sin(3 × position)` and `K = 200` the two
agree within 1.5% for 46 points with an error of at least 0.2).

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

**In plain words.** In one layer, where the slope across is a weight of its own, real data
leaves it to the weight decay alone.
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

*Read aloud:* train the slope across by `step_count` steps with decay and no slope from the
loss. The error over the trained slope is the error over the starting slope, divided by the
share of the slope that is left.

**Rests on:** the first of the two theorems below. The Lean statement has no condition on
`learning_rate × decay`. The step gets longer only when that product is between 0 and 1.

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

*Read aloud:* after `step_count` steps the slope is the share left, `(1 − learning_rate × decay)`
to the power `step_count`, times the start.

```lean
theorem gradient_descent_on_real_data_leaves_the_dimple_slope_where_it_started
    (learning_rate : ℝ)
    (start : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate 0 0)^[step_count] start
    trained = start := by
```

*Read aloud:* with a decay of zero and no slope from the loss, any number of steps gives back
the start.

**Rests on:** the theorem above with `decay = 0`.

**Why it is true.** The step is the weight minus the learning rate times the slope of the
loss plus the decay times the weight. The slope of the loss is zero (Theorem 4). What is
left is the weight times `1 − learning_rate × decay`, and doing that `n` times gives the
power.

**What it means.** Weight decay is usually explained as a preference for small weights.
The step here is the decoupled form used by AdamW ([@loshchilov2019decoupled],
**recollected**), where the decay acts on the weight and not through the gradient.
In one layer it is the only force on the slope across the sheet, and what it buys is a
longer step straight off the sheet. The time it takes to double that distance is
`ln 2 / (learning_rate × decay)` steps (**argued**, from the formula, for a small
`learning_rate × decay`; **measured**: at a product of 0.01 it is 0.50% from the exact step
count, at 0.5 it is 28% off).

![Two panels against the gradient step. Left: the slope across stays at 10 without weight decay and falls on the formula curve with weight decay. Right: the adversarial step stays at 0.1 without decay and rises on a straight line in a log plot with decay.](dimple-slope-under-training.png)

*Gradient descent on real data for 200 steps, starting at `K = 10`, **measured** by the sections C2 and C3 of [`dimple_training.ipynb`](dimple_training.ipynb). Grey: no weight decay; `K` and the adversarial step do not move at all (the gradient from autograd is exactly zero). Blue: with weight decay, measured. Green: the formula `(1 − learning_rate × decay)^n × K₀` on the left and the first step over that factor on the right; the measured values agree to 1e-15.*

![Two panels. Left: the slope across against the step when the training data is off the sheet: without decay it falls from 10 to 8.9, with decay it runs just below the dashed decay formula. Right: two layers with weight decay: the measured slope across rises to 0.86 and then falls to 0.15, while the formula from the outer weight stays at 1.08.](control-data-off-sheet-and-decay.png)

*Controls, **measured** by the follow-up sections of [`dimple_training.ipynb`](dimple_training.ipynb). Left, data off the sheet (heights up to ±0.1): the gradient in `K` is 0.057, not zero; without decay `K` ends at 8.94; with decay the formula is off by 5.4%. The prediction asked for more than 10%, so it **failed** on that number, though the formula is visibly not exact (on the sheet it agrees to 1e-15). Right, two layers with decay: Theorem 2 no longer applies (next section). With `learning_rate × decay = 2.5` in one layer, `|K|` grows from 10 to 577 in 10 steps and the step shortens.*

![Two panels. Left: nearest distance against the slope across on log axes, three points, each falling as the slope rises. Right: the number of steps to double the adversarial step, exact and by the formula, which part at large rate times decay.](nearest-distance-and-decay-clock.png)

***Measured**, follow-up of the notebook. Left: for 50 points the grid-searched nearest distance falls every time `K` rises through 0.5 to 200 (profile `sin(3 × position)`). Right: the exact number of steps to double the adversarial step against `ln 2 / (learning_rate × decay)`.*

**Key takeaway.** In one layer, weight decay with `0 < learning_rate × decay < 1` lengthens the step off the sheet by a fixed factor each step (**proved**).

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

*Read aloud:* for a starting outer weight that is not zero, the slope after is the growth of
the outer weight times the slope before.

**Rests on:** nothing else; it is arithmetic about `outer × inner_across`. That
`inner_across` stays is the third theorem, and it is why the same `inner_across` appears
before and after.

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

*Read aloud:* the output is the output on the sheet plus `outer × inner_across` times the
height.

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

*Read aloud:* at height zero the loss, as a function of the inner weight across, has slope
zero everywhere.

**Why it is true.** On real data the height is zero, so the inner weight across is
multiplied by zero in the output, and the loss does not depend on it. The outer weight
multiplies the whole unit, so it multiplies the slope across too.

**What it means.** This is one answer to "why does the slope across end up large". The
random start gives every unit some weight across the sheet, because the start does not
know where the sheet is. Training then fits the data by making the later layers larger,
and every bit of that growth is passed on to the directions off the sheet. Nothing has to
want a dimple. That later layers grow in training is **measured** in Section 9, and why
they grow is taken up after the figure.

![Two panels against the gradient step. Left: the outer weight and the inner weight along the sheet rise together from 0.5 to 1.41, and the inner weight across the sheet stays at 0.8. Right: the slope across rises from 0.4 to 1.13 on the formula line.](two-layers-dimple.png)

*The model with two layers trained on real data by gradient descent without weight decay, **measured** by the section C6 of [`dimple_training.ipynb`](dimple_training.ipynb). Left: the three weights. The inner weight across the sheet (grey) moves by exactly zero. The outer weight grows 2.83 times. Right: the slope across, `outer × inner_across`, measured (blue), on the formula `outer / outer at the start × slope across at the start` (green), to 4e-16. No data asked for a slope across, and it grew 2.83 times.*

### Why the later layers grow

The labels need a steeper function than the start (slopes up to 3 against about 0.04), so the
layers have to grow, and gradient descent does not put the growth into one layer. For two
weights in a row one step changes the difference of their squares only at second order
([Symmetry](../../connection-to-regularisation-losses-and-games/symmetry/README.md),
`balance_after_step`, **proved** for two weights). In a ReLU network the same holds unit by
unit for small steps: the squared outgoing weights of a unit grow as much as its squared
incoming weights and bias. The first layer's weights that read the sheet must grow to fit,
so the later layers grow with them, and they multiply the slope across as much as the slope
along. Measured over three seeds
([`dimple_seeds_and_growth.ipynb`](dimple_seeds_and_growth.ipynb), predictions written first
in [`PREDICTIONS-dimple-seeds-and-growth.md`](PREDICTIONS-dimple-seeds-and-growth.md);
**measured**):

- With plain gradient descent the change of `outgoing² − (incoming² + bias²)`, summed over
  the hidden units, is under 0.01% of the growth of `outgoing²` (predicted at most 10%:
  **held**). With Adam the sum changes by 4 to 7% of the growth and single units are far from
  balanced, so under Adam the sharing is only rough.
- With the labels multiplied by 0.25, 1 and 4, the later layers end at lengths 5.4, 11 to 13
  and 27 to 32, and the median slope across at 0.52 to 0.57, 1.4 to 1.7 and 4.1 to 4.6
  (predicted to increase in every seed: **held**, both).
- With the two sheet coordinates multiplied by 4, so that the labels need a quarter of the
  slope, the slope across ends lower, 0.64 to 0.87 against 1.4 to 1.7 (**held**).

So the slope across is large because the fit is steep: it is the growth that the data asked
for along the sheet, passed to directions the data says nothing about (**argued** from the
balance and these interventions; not a theorem about the whole network).

The control is the right panel of the figure of controls in Section 4. With a weight decay of 0.1 the inner weight across shrinks by `(1 − learning_rate × decay)` per step, so the slope across no longer follows the outer weight: the formula is off by 87% after 400 steps (**measured**).

**Key takeaway.** Without weight decay, the slope across grows by the factor by which the outer weight grows (**proved**).

## 6. Theorem 3: noise off the sheet and the worst step both charge the slope

**In plain words.** Move a real input off the sheet by a height `+noise` and by `−noise`
and train on both. The average squared loss is the squared miss on the sheet plus
`K² × noise²`. Now the loss sees the slope across, and the best value for it is zero (for a miss that does
not depend on it, as here). An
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

*Read aloud:* for a noise that is not zero, the loss with noise is never below the loss at
slope zero, and equals it only at slope zero.

**Rests on:** nothing else; it takes the formula of the next theorem as its definition of the
loss with noise.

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

*Read aloud:* the average of the squared misses at the heights `noise` and `−noise` is the
squared miss on the sheet plus `slope² × noise²`.

**Rests on:** the definition of the dimpled model. The proof is one line of algebra.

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

*Read aloud:* for a budget of at least zero, no height within it makes the miss larger than
`|miss| + |slope| × budget`, and one height makes it exactly that.

**Rests on:** the triangle inequality. The statement is about the numbers `miss` and `slope`,
with the output taken as `miss − slope × height` wrong.

**Why it is true.** At the two heights the output is the output on the sheet plus and
minus `K × noise`. Square both misses and add: the cross terms cancel. For the worst step,
the miss changes by `K × height`, which is at most `|K| × budget` in size, and the step
that pushes the way the miss already points reaches it.

**What it means.** Training with input noise is the same as a penalty on the slope
([@bishop1995training], **recollected**), and here the penalty lands exactly on the part of
the slope that real data cannot see. Adversarial training ([@madry2018towards],
**recollected**) trains on the worst miss. Its squared loss is `(|miss| + |K| × budget)²`.
Near `K = 0` this rises at the rate `2 × |miss| × budget`, so while a miss is left it pushes
on a small slope harder than noise does. At a perfect fit the charge is `K² × budget²`, the
same shape as for noise (**argued** from the formula; **measured**: slope 0.070 at miss 0.7
and budget 0.05, 2.5e-9 at miss 0, and 0 for noise). Both work only if the noise or the adversary leaves the sheet. A
step along the sheet tests the profile, which real data already trains.

![Two panels. Left: the loss with noise against the slope across for three noise levels, measured markers on parabolas that rise faster for more noise. Right: the worst miss within a budget against the budget for two slopes, markers from a grid search on two straight lines.](noise-charges-the-slope.png)

***Measured** by the sections C4 and C5 of [`dimple_training.ipynb`](dimple_training.ipynb). Left: the average squared loss at the heights `+noise` and `−noise` for three noise levels (markers), on `miss² + K² × noise²` (green), to 9e-16; with 100 000 Gaussian heights in place of the two, the average is within 0.92% of it. Right: the largest miss over a grid of heights within the budget (markers), on `|miss| + |K| × budget` (green), to 4e-16 over 16 cases of signs, slopes and budgets.*

![Two panels. Left: the loss against the slope across with noise on both sides, lowest at zero, and with noise on one side only, lowest at 7. Right: the squared worst-step loss against the slope, rising from zero slope with a tilt when the miss is 0.7 and flat at zero when the miss is 0; the noise loss is flat at zero.](control-one-sided-noise.png)

*Controls, **measured** by the follow-up of the notebook. Left: with noise on one side only the loss is `(miss − K × noise)²` and the best `K` is `miss / noise = 7`, not zero. The `±` pair is needed. Right: the slope of the charge at `K = 0`. Noise along the sheet never enters the height, so it charges nothing. In a flat linear model with noise of 0.3 along and across together, the best `K` is 0 and the best slope along drops from 2 to 1.55 (**measured**, it matches `2 E[p²] / (E[p²] + σ²)`).*

**Key takeaway.** Noise on both sides off a flat sheet makes zero the best slope across, and the worst step adds `|K| × budget` to the miss (**proved**).

## 7. Theorem 4: in one layer, plain training cannot move the slope across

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

*Read aloud:* take any loss of the miss at a real input. As a function of the slope across,
its derivative is zero at every slope.

**Rests on:** the definition of the model; the same fact as the next theorem.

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

*Read aloud:* on a real data point the loss of the dimpled model is the loss of `profile`,
whatever the slope.

**Why it is true.** A function that does not change has slope zero.

**What it means.** A low training loss and a low test loss say nothing about the slope
across the sheet, because test data is on the sheet too. Two models can agree on every
real input and differ without limit in how long the step off the sheet is (**argued** from
the theorem: change `K`). In a network
the same thing holds for every weight that reads only a coordinate off the sheet: its
gradient is the sum over the data of something times that coordinate, and the coordinate
is zero (**proved** for a whole first layer with any later layers, below, and
**measured** for a layer of 64).

The proofs are in [`DimpleLayer.lean`](DimpleLayer.lean). Everything after the sums of the
first layer (biases, activations, later layers, loss) is any function at all, with its
parameters moved by any rule.

```lean
theorem a_first_layer_weight_that_reads_a_zero_coordinate_only_decays
    (after_the_first_sums : Examples → Later → (Units → ℝ) → ℝ)
    (data : Examples → Inputs → ℝ)
    (dead : Inputs)
    (dead_is_zero_on_all_data : ∀ n, data n dead = 0)
    (learning_rate decay : ℝ)
    (move_the_later : (Units → Inputs → ℝ) × Later → Later)
    (start : (Units → Inputs → ℝ) × Later)
    (step_count : ℕ)
    (unit : Units) :
    let trained :=
      (TAKE_STEP_BEHIND_A_FIRST_LAYER after_the_first_sums data learning_rate decay
        move_the_later)^[step_count] start
    let factor_of_one_step := 1 - learning_rate * decay
    trained.1 unit dead = factor_of_one_step ^ step_count * start.1 unit dead := by
```

*Read aloud:* if a coordinate is zero on every training input, then after any number of
steps of gradient descent with weight decay, the weight of any unit that reads it is its
start times `(1 − learning_rate × decay)` to the number of steps.

**Why it is true.** The weight is multiplied by zero in every sum on every example, so the
loss does not change when it changes, its slope is zero, and only the decay moves it. The
statement is about plain gradient descent; that Adam leaves such a weight in place is
**measured**.

![Two panels of the length of the columns of the first weight matrix against the training step. With Adam and no decay the 18 columns off the sheet stay flat while the 2 columns of the sheet grow. With AdamW the 18 columns fall on the formula line.](off-sheet-weights-in-a-network.png)

*A ReLU network of 20, 64, 64 and 1 units trained on data whose last 18 coordinates are zero, **measured** by the sections C8 and C9 of [`dimple_training.ipynb`](dimple_training.ipynb). Orange: the length of the 18 columns of the first weight matrix that read those coordinates. Blue: the length of the 2 columns that read the sheet. Left: Adam with no decay. The 18 columns move by exactly zero in 5 000 steps (also with plain gradient descent), while the 2 columns of the sheet move. Right: AdamW with decay 0.1. The 18 columns are `(1 − learning_rate × decay)^n` times their start (green), 0.6065 after 5 000 steps, to 1e-14.*

The control is in Section 4: when the data leaves the sheet the gradient in `K` is not zero and `K` moves (**measured**).

**Key takeaway.** No amount of real data moves a slope across that is a weight of its own (**proved**).

## 8. Theorem 5: the sheet does not have to be flat

**In plain words.** A curved sheet is described by three things: the **foot** of an input
(the point of the sheet under it), its **height** (how far off the sheet it is), and a way
to **place** an input at a given height over a given point. If these fit together, then the
loss on the sheet does not see the slope across, and any label is one step off the sheet, of
length the error over the slope. Those two statements are **proved**. The statements of
Sections 4 to 6 about training are stated for a curved sheet at the end of this section.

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

*Read aloud:* if `foot` and `height` give back the position and the height of a placed input,
and a height is a length, then the input placed at `error / slope` gets the label and is
`|error| / |slope|` from the point under it.

**Rests on:** its three hypotheses about `foot`, `height` and `place`, and `slope ≠ 0`. They
are asked for every offset, however large.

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

*Read aloud:* at an input on the sheet the loss of the model is the loss of `profile`.

**Rests on:** the first two hypotheses, at offset zero.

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

*Read aloud:* for a point of the sphere and an offset above minus the radius, the scaled point
is `|offset|` away, its length is the radius plus the offset, and scaling it back gives the
point.

**Rests on:** nothing else. It gives the three facts only for offsets above `−radius`, so it
does not by itself meet the hypotheses of the two theorems above, which ask for every
offset. For a step `error / K` smaller than the radius the same argument applies
(**argued**; the version with a bounded offset is not in Lean).

**Why it is true.** The proofs for the flat sheet used only three facts: a placed input
has the position it was placed over, the height it was placed at, and it is that height
away from the sheet. Scaling a point of a sphere by `1 + height / radius` has all three.

**What it means.** The flat sheet was a convenience. What the argument needs is that
"off the sheet" is a direction real data never moves in. The sphere works for heights
above minus the radius. Below that, at offset `−3` on a sphere of radius 2, the length minus
the radius is `−1` and the foot is the opposite point (**measured**). For a sheet with
sharper bends the same holds within the distance where every input has one nearest point of
the sheet (**argued**; the name for that distance is the reach of the manifold). On an
ellipse with half axes 2 and 1, a step `t` along the inward normal at the long end stays `t`
from the sheet for `t ≤ 0.49`; at `t = 1` it is only 0.82 from the sheet (**measured**). So
beyond the bend, `error / K` overstates the distance to the adversarial input.

![Two panels. Left: a circle of radius 2 with six data points on it, and from each one a short segment along the radius to its adversarial point, long for slope 1 and short for slope 5. Right: the measured distance of the adversarial point against the error over the slope, for the circle and for a sphere in ten dimensions, all on the line of equality.](curved-sheet.png)

*A curved sheet, **measured** by the section C7 of [`dimple_training.ipynb`](dimple_training.ipynb). Left: a circle of radius 2 in the plane. Black: data points. Orange and blue: the inputs that get the wrong label, for `K = 1` and `K = 5`; each is on the ray through its data point. Right: the distance from the data point to its adversarial input, measured, against `|error| / K`, for the circle and for a sphere of radius 2 in 10 dimensions. The largest gap is 7e-14, and the loss on the sheet is the same for every `K`.*

**Key takeaway.** On a curved sheet with a foot, a height and a placing map, the loss is still blind and the step is still `error / K` (**proved**); bends limit how far that reaches.

### Training on a curved sheet

Weight decay, noise across the sheet, the worst step across it and two layers carry over to a
curved sheet (**proved**, [`CurvedSheetTraining.lean`](CurvedSheetTraining.lean)). The sheet is
given by `foot`, `height` and `place` as above, but their facts are asked only for offsets smaller
than `reach` and only over the point in question, so a circle or a sphere qualifies with `reach`
equal to its radius.

```lean
theorem on_a_curved_sheet_weight_decay_lengthens_the_step_off_the_sheet
    {Input Position : Type*} [PseudoMetricSpace Input]
    (loss_fn : RealFunction)
    (profile : Position → ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (reach_pos : 0 < reach)
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (a_step_is_as_long_as_its_height :
      ∀ offset, |offset| < reach → dist (place position offset) (place position 0) = |offset|)
    (label : ℝ)
    (learning_rate decay start : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate decay 0)^[step_count] start
    let share_left := (1 - learning_rate * decay) ^ step_count
    let error := label - profile position
    let loss_on_the_sheet := fun slope =>
      loss_fn (label - EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
        (place position 0))
    (∀ slope, HasDerivAt loss_on_the_sheet 0 slope)
      ∧ trained = share_left * start
      ∧ (trained ≠ 0 → |error / trained| < reach → |error / start| < reach →
          EVALUATE_MODEL_ON_A_CURVED_SHEET profile trained foot height
              (place position (error / trained)) = label
            ∧ dist (place position (error / trained)) (place position 0)
                = dist (place position (error / start)) (place position 0) / |share_left|) := by
```

*Why it is true:* at a point of the sheet the height is zero, so the loss does not contain the
slope across, the training step is the flat one, and the step off the sheet is the error over a
slope that has been multiplied by the decay factor at every step.

```lean
theorem on_a_curved_sheet_noise_across_charges_the_slope_across_squared
    {Input Position : Type*}
    (profile : Position → ℝ)
    (slope : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (label : ℝ)
    {noise : ℝ}
    (noise_is_within_reach : |noise| < reach) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let average_loss :=
      ((label - model (place position noise)) ^ 2
        + (label - model (place position (-noise))) ^ 2) / 2
    let miss_on_the_sheet := label - profile position
    average_loss = miss_on_the_sheet ^ 2 + slope ^ 2 * noise ^ 2 := by
```

```lean
theorem on_a_curved_sheet_the_worst_step_across_adds_the_slope_times_the_budget
    {Input Position : Type*}
    (profile : Position → ℝ)
    (slope : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (label : ℝ)
    {budget : ℝ}
    (budget_nonneg : 0 ≤ budget)
    (budget_is_within_reach : budget < reach) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let worst_miss := |label - profile position| + |slope| * budget
    (∀ offset, |offset| ≤ budget → |label - model (place position offset)| ≤ worst_miss)
      ∧ ∃ offset, |offset| ≤ budget
          ∧ |label - model (place position offset)| = worst_miss := by
```

```lean
theorem on_a_curved_sheet_the_slope_across_of_two_layers_follows_the_outer_weight
    {Input Position : Type*}
    (loss_fn : RealFunction)
    (features : Position → ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (reach_pos : 0 < reach)
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (label : ℝ)
    (outer inner_across : ℝ)
    {offset : ℝ}
    (offset_is_within_reach : |offset| < reach) :
    let output := fun weight_across =>
      GET_TWO_LAYER_CURVED_OUTPUT outer features weight_across foot height
    let loss_on_the_sheet := fun weight_across =>
      loss_fn (label - output weight_across (place position 0))
    let slope_across := outer * inner_across
    HasDerivAt loss_on_the_sheet 0 inner_across
      ∧ output inner_across (place position offset)
          = output inner_across (place position 0) + slope_across * offset := by
```

*Why the three are true:* the inputs across the sheet keep the same foot and only change height,
so the algebra is the flat one; the weight that reads the height has no gradient on the sheet.

**What does not carry over** is noise or a step that is not across the sheet. On a sphere a tangent
step ends outside the sphere whichever way it goes, so noise along the tangent does not cancel, and
a step in any direction moves the foot as well as the height.

```lean
theorem on_a_sphere_noise_along_the_tangent_makes_zero_slope_across_not_the_best
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point step : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    (step_is_tangent : inner ℝ point step = (0 : ℝ))
    (step_ne_zero : step ≠ 0)
    (value label : ℝ)
    (there_is_a_miss : label ≠ value) :
    let height := fun input : Space => ‖input‖ - radius
    let average_loss := fun slope : ℝ =>
      ((label - (value + slope * height (point + step))) ^ 2
        + (label - (value + slope * height (point - step))) ^ 2) / 2
    let rise := √(radius ^ 2 + ‖step‖ ^ 2) - radius
    let best_slope := (label - value) / rise
    0 < rise ∧ average_loss best_slope = 0 ∧ 0 < average_loss 0 := by
```

```lean
theorem on_a_sphere_with_a_constant_profile_the_worst_step_in_any_direction_is_the_flat_one
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    (slope miss : ℝ)
    {budget : ℝ}
    (budget_nonneg : 0 ≤ budget)
    (budget_is_at_most_radius : budget ≤ radius) :
    let height := fun input : Space => ‖input‖ - radius
    let miss_after := fun step : Space => |miss - slope * height (point + step)|
    let worst_miss := |miss| + |slope| * budget
    (∀ step, ‖step‖ ≤ budget → miss_after step ≤ worst_miss)
      ∧ ∃ step, ‖step‖ ≤ budget ∧ miss_after step = worst_miss := by
```

```lean
theorem on_a_sphere_some_profile_makes_a_step_in_any_direction_worse_than_the_flat_formula
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point step : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    (step_is_tangent : inner ℝ point step = (0 : ℝ))
    (step_ne_zero : step ≠ 0)
    (slope miss : ℝ) :
    ∃ profile : Space → ℝ,
      let foot := fun input : Space => (radius / ‖input‖) • input
      let height := fun input : Space => ‖input‖ - radius
      let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
      let flat_worst_miss := |miss| + |slope| * ‖step‖
      profile point = 0 ∧ flat_worst_miss < |miss - model (point + step)| := by
```

So for tangent noise of one length and a constant profile the loss is zero at a slope of
`miss / rise`, where `rise` is how far above the sphere the noisy input lies, and it is not zero
at slope zero (**proved**). For noise drawn in every direction, the best slope is **measured**
below and not proved. For the worst step, the flat formula holds in every direction when the
profile is constant, and for any tangent step there is a profile for which the miss is larger
(both **proved**). How often a given profile beats the formula is **measured**.

The same statements, **measured** on a circle of radius 2, with the model
`profile(foot) + K × (length − 2)`.

![Four panels for a circle. Weight decay: the slope across follows the decay formula and stays at 10 without decay. Noise in every direction: the loss is lowest at a slope across of 0.24 on the circle and at zero on a straight sheet. Worst step in any direction: with a constant profile the worst miss equals the flat formula, with a wavy profile it is up to 0.12 above. Two layers: the slope across follows the outer weight.](curved-sheet-training.png)

***Measured** by the follow-up of [`dimple_training.ipynb`](dimple_training.ipynb), one seed.*

| Flat-sheet statement | On the circle |
|---|---|
| Weight decay multiplies `K` by a fixed factor | The same: no decay moves `K` by 0, decay is on the formula to 1e-15 |
| Noise along the radius, `±noise`, charges `K² × noise²` | The same, to 4e-16 (circle and a sphere in 10 dimensions) |
| With noise, the best `K` is 0 | **Not** with noise in every direction: the best `K` is 0.243 at miss 1, noise 0.1, near `1 / (2 × radius) = 0.25`. On a straight sheet it is −0.009, that is 0 within sampling |
| The worst step within `b` gives `\|miss\| + \|K\| × b` | Only along the radius, or for a constant profile (gap 9e-6). A step in any direction also moves the foot: with profile `sin(3 × angle)`, `b = 0.3`, `K = 3`, the worst miss is above the formula by up to 0.12. The prediction was more than 0.1 above it for half of the points; only 15% are, median 0.05: **failed** |
| Two layers: the slope across follows the outer weight | The same: `inner_across` moves by 0, and the formula holds |

Why the noise result differs: noise along the sheet's tangent leaves a circle outwards, so the height has a positive mean, about `noise² / (2 × radius)`. A model that misses uses a small positive `K` to make up part of the miss (**argued**).

![Two panels. Left: on an ellipse, the distance to the sheet equals the step up to 0.5 and falls below it after. Right: the median slope across a circle for a network on raw coordinates rises from 0.015 to 0.6 in training.](curved-sheet-limits.png)

***Measured**, one seed. Left: the ellipse. Right: a ReLU network of 10, 64, 64 and 1 units on raw coordinates, data on a circle of radius 1 in the first 2 of 10 coordinates, trained with Adam for 3 000 steps. The weights that read the 8 coordinates off the plane do not move. The radial slope, which is also off the sheet, goes from 0.015 to 0.60.*

So the curved theorems are about a model written in foot and height. A network fed raw coordinates is not written that way: on a curved sheet the direction across is read by weights that real data does train.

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

### The two failed predictions again, with five seeds and a classifier

The same network over five seeds (start and training points), and a classifier of the same
shape with the labels `sign(sin(3 × p₁) + p₂)` and the logistic loss, whose smallest step is
the one that flips the class and whose guess is `|output| / slope across`
([`dimple_seeds_and_growth.ipynb`](dimple_seeds_and_growth.ipynb), **measured**).

| | regression, five seeds | classifier, five seeds |
|---|---|---|
| share of points with the step within a factor 2 of the guess (predicted at least 0.8 in every seed) | 0.78, 0.86, 0.91, 0.68, 0.88: **failed** | 0.88, 1.00, 0.94, 0.85, 0.94: **held** |
| median share of the squared gradient off the sheet (predicted above 0.5 in every seed) | 0.30 to 0.40: **failed** | 0.05 to 0.08: **failed** |

![Three panels. Left: bars and dots of the share of points whose step is within a factor two of the guess, above the predicted level of 0.8 for the classifier in all five seeds and below it for regression in two. Middle: the share of the squared gradient off the sheet, about 0.3 for regression and 0.06 for the classifier, both far below 0.5. Right: on log axes, the slope across and the size of the later layers both rise with the factor on the labels.](dimple-seeds-and-growth.png)

The local slope gives the step in three seeds of five for regression and in all five for the
classifier, so the first run's failure is a matter of the seed as much as of the method. In the two
failing seeds some points have no step up to length 1000 that changes the output by 0.5 (108 and
303 of 1 000, out of 222 and 318 misses). Most
of the gradient lies along the sheet in every run, and more so for the classifier, whose
slope at the class boundary is far steeper along the sheet than across it.

## 10. What to do with it

- **Do not read robustness from the loss.** A low loss on real data, training or test, is
  the same for every slope across the sheet (**proved**). Measure the slope across
  directly: the length of the gradient of the output in the input, or the smallest step
  that changes the answer.
- **Use weight decay for distance, and know its clock.** On a weight that real data
  cannot train, decay is the only force, and it multiplies them by
  `1 − learning_rate × decay` per step (**proved**). In one run AdamW with decay 0.1 lowered the slope across to 0.68 of the plain value and lengthened the median adversarial step from 0.40 to 0.57 (**measured**, one seed). Of the three tools it did the least in this run. Doubling the step takes about `ln 2 / (learning_rate × decay)` steps (**argued**, **measured** for a small product).
- **Add noise that leaves the sheet.** Noise charges the slope across squared times the
  noise squared (**proved**). In one run, noise of 0.1 on the coordinates off the sheet lowered the slope across to 1.3% of the plain value, and the loss on new real data did not change (**measured**, one seed). The noise has to leave the sheet. If the sheet is not known, noise in every direction does, at the price of also smoothing along the sheet (**measured** on a linear model). On a curved sheet such noise leaves a small slope across in place when the model misses (**measured**, a circle).
- **Train against the worst step when the budget is known.** It adds the slope times
  the budget to the miss (**proved**). In one run it lowered the slope across to 2.5% of the plain value, and the loss on new real data was four times the plain one (**measured**, one seed).
- **Do not expect training on real data to shrink the slope across.** With two layers and no
  weight decay it changes by the factor by which the outer weight changes (**proved**), so it
  grows if that weight grows. With decay it can fall (**measured**). In one run plain training made it 17 times larger than at the start while fitting the data (**measured**, one seed). A model whose later layers grew is not safer for it.
- **Remove what the data does not use, when you can.** A weight that reads only a
  coordinate that is zero on all real data is never trained (**proved** for gradient descent
  on a whole first layer with any later layers). If
  the coordinates off the sheet are known, drop them or project the input onto the sheet
  before the model (**argued**).

## How this meets the squiggly line

The theorem says being near the data has a price, and the price is slope. This page says
where the price is paid and who pays it. It is paid across the sheet, where the loss does
not look ([What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)),
and training on real data without decay neither raises nor lowers it where it is a weight of its own.
With two layers it grows with the outer weight (17 times in the network measured here). Weight decay, noise and an
adversary are three ways to make the loss look there. Each one lowers the slope across.
The two bounds of the chapter [The dimpled manifold](../the-dimpled-manifold/README.md)
both rise when `K` falls, and on a flat sheet the nearest-point distance itself did not fall
in any of 50 points (**measured**; **argued**: a point of the gentler curve is a point of the
steeper one at a smaller height). The vertical error on real data is left alone (**proved**).

## What is not shown

- **Why the later layers grow, as a theorem.** Section 5 gives the reason as balance between
  layers and measures it. That a network of several units trained on these labels must end
  with later layers of a given size is not proved. **Open.**
- **Noise in every direction on a curved sheet.** Noise across the sheet and noise along the
  tangent of a sphere are **proved** (Section 8). The best slope for noise drawn in all
  directions at once is **measured** only. What stands in the way: it is an average over a
  Gaussian of the length of a moved point, `E ‖point + noise‖` and `E ‖point + noise‖²`, and the
  first of these has no closed form; the sign of `E ‖point + noise‖ − radius` would be a short
  proof, the value near `1 / (2 × radius)` is an expansion for small noise.
- **That the step straight off the sheet is the nearest adversarial input.** The theorems give
  an input with the label at distance `error / K`. A step that also moves along the sheet may
  be shorter. **Argued** only for large `K`, from the two bounds.
- **The size of the slope across at the start.** It depends on how the weights are drawn.
  The page takes it as given. **Open** here; it is a question about initialisation.
- **Other optimisers, in Lean.** That a first-layer weight which reads a zero coordinate
  only decays is **proved** for gradient descent. For Adam and AdamW it is **measured**.
- **Sheets with sharp bends.** Theorem 5 asks for a foot, a height and a placing map at
  every offset. A sphere has them only for offsets above minus its radius, and a general
  curved manifold only near the sheet. The training statements of Section 8 ask for them only
  up to `reach`; the first two theorems there still ask for every offset.
- **Classifiers.** The model has a real output and a squared or any other loss of the
  miss. The hypothesis is about decision boundaries. For a boundary `output = 0` the
  height to the boundary is `|output| / K`: the theorem about one step off the sheet with
  label 0 (**proved** as a height at a fixed position; that it is the nearest is **argued**).
- **That real image data is a thin sheet.** Taken from the paper, **recollected**.

## Run it yourself

```bash
cd book/connection-to-generalisation-and-robustness/dimpled-manifold-under-training
python -m jupyter nbconvert --to notebook --execute --inplace dimple_training.ipynb
```

It runs on a processor. The first version took under a minute; with the follow-up sections the last run took 15 minutes on a busy machine. The last cell of the notebook gives the command used here. The predictions were written first, in [`PREDICTIONS-dimple-training.md`](PREDICTIONS-dimple-training.md): nine checks of formulas, which all hold, and six hypotheses, of which four held and two failed. The follow-up file, [`PREDICTIONS-dimpled-manifold-followup.md`](PREDICTIONS-dimpled-manifold-followup.md), has sixteen more (H1 to H8, G1 to G8), of which fourteen held and two failed (H1 and G4).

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
6. A two-layer model's outer weight grows from 0.5 to 4 in training without weight decay. What happens to the
   adversarial step? *(The slope across grows 8 times, so the step is 8 times shorter.)*

## Key takeaways

- The adversarial step is the error over the slope across the sheet, and the loss on real
  data is blind to that slope. With one layer plain training leaves it where the start
  put it (**proved**). With two layers it is the outer weight times an inner weight that
  does not train, so it grows as the outer weight grows (**proved**; 17 times in one
  network, **measured**).
- Weight decay multiplies the slope across by `1 − learning_rate × decay` per step and
  lengthens the adversarial step by the inverse (**proved**).
- Noise off the sheet charges `K² × noise²` and makes zero the best slope across; the
  worst step within a budget charges `|K| × budget` (**proved**).
- With two layers the slope across is the outer weight times an inner weight that does not
  train, so it grows as the outer weight grows (**proved**).
- On a sphere the loss is blind in the same way and the adversarial step is along the
  radius (**proved**). Weight decay, noise across the sheet, the worst step across it and two
  layers act as on a flat sheet (**proved**). Noise along the tangent makes zero the wrong
  slope across (**proved**), and on a circle (**measured**) noise in every
  direction leaves a best slope across of about `1 / (2 × radius)`, not zero.
- One small network, **measured**, one seed: plain training made the slope across 17 times larger with the weights off the sheet unmoved; weight decay brought it to 0.68, an adversary to 2.5% and noise off the sheet to 1.3% of that, the last with no change in the loss on real data. Two predictions **failed**: the local slope gave the adversarial step within a factor 2 for 70% of the points, not 80%, and after training 30% of the squared slope was across the sheet, not more than half. Over five seeds the first failed for regression in two and held for a classifier in all, and the second failed in every run.

## Our contributions

The effects of weight decay, noise and adversarial training are known; the page adds four failed predictions, its own measurements and proofs in Lean.

- **Negative result.** The prediction was that one half over the local slope across gives the
  smallest step off the sheet within a factor 2 for at least 80% of the points. It did so for 70.0%
  (one network, one seed). **failed**.
- **Negative result.** The prediction was that after plain training more than half of the squared
  gradient lies off the sheet. The median share was 0.30 (one seed). **failed**.
- **Negative result.** With data off the sheet, the weight decay formula for the slope across was
  predicted to be off by more than 10%. It was off by 5.4%. **failed**.
- **Negative result.** On a circle, the worst step in any direction was predicted to beat the flat
  formula by more than 0.1 for half of the points. Only 15% did. **failed**.
- **New measurement.** Multiplying the labels by 0.25, 1 and 4 moved the median slope across of
  the trained network from about 0.5 to 1.5 to 4.5, with the later layers growing with it (three
  seeds). **measured**.
- **Negative result.** For a classifier, more than half of the squared gradient was predicted to
  lie off the sheet. The median share was 0.05 to 0.08 (five seeds). **failed**.
- **New measurement.** On a circle of radius 2, noise in every direction left a best slope across
  of 0.243 rather than zero, near `1 / (2 × radius)` (one seed). **measured**.
- **New proof in Lean.** Weight decay, noise across, the worst step across and two layers on a
  curved sheet, and that noise along the tangent of a sphere makes zero the wrong slope across
  (`on_a_sphere_noise_along_the_tangent_makes_zero_slope_across_not_the_best`), proofs written
  for this book. **proved**.
- **New proof in Lean.** What weight decay and noise off the sheet do to the slope across, in a
  model with a flat sheet; the proofs checked by Lean
  (`weight_decay_lengthens_the_adversarial_step_by_the_inverse_factor`,
  `with_noise_off_the_manifold_the_best_dimple_slope_is_zero`) were written for this book.
  **proved**.
- **Known.** Training with input noise acts as a penalty on the slope (Bishop 1995), and
  adversarial training (Madry et al. 2018 [@madry2018towards]).
- **Known.** The dimpled manifold hypothesis (Shamir, Melamed and BenShmuel 2021) and adversarial
  examples (Szegedy et al. 2014 [@szegedy2014intriguing]; Goodfellow et al. 2015 [@goodfellow2015explaining]).

## Bibliography

- [@shamir2021dimpled]
- [@szegedy2014intriguing]
- [@goodfellow2015explaining]
- [@madry2018towards]
- [@bishop1995training]
- [@loshchilov2019decoupled]
