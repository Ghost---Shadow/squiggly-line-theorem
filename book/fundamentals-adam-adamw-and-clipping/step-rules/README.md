# Rules for the step: Adam, clipping, low-rank training and rounding

**Proofs:** [`StepRulesTravel.lean`](StepRulesTravel.lean), [`StepRules.lean`](../adam-and-clipping/StepRules.lean), [`AdamW.lean`](../adam-and-clipping/AdamW.lean), [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean), [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean).
**Experiments:** [`step_rules.ipynb`](step_rules.ipynb), with its [predictions](PREDICTIONS-step-rules.md) and [follow-up predictions](PREDICTIONS-step-rules-followup.md); [predictions for Theorems 7, 16, 19 and 22](PREDICTIONS-step-rules-proved-theorems.md).
**In the repository:** the chapter [Adam, AdamW and clipping](../adam-and-clipping/README.md) tells the same proofs more gently.

> **Why it matters.** The settings of an optimiser change how far the weights travel and where they can
> end up. This page states what each rule does, one at a time.
>
> **Where it fits.** The full page behind [Adam, AdamW and clipping](../adam-and-clipping/README.md).
> [Skips and
> normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) follows.

> Most networks are not trained with plain gradient descent. Adam rescales
> each weight's gradient, so only its sign is left. AdamW keeps weight decay
> outside that rescaling. Clipping puts a cap on how far a step can go.
> Low-rank training and rounding restrict where the weights can be. Each of
> these says something exact about how far the weights travel.

**How to read this page.** If you train models and want the advice, read Section 2
(the example by hand) and Section 9 (what to do with it). The sections between are
one theorem at a time: in plain words, in Lean, why it is true, a measured picture.
Theorem 1 comes first because it rests on the most other theorems; it is about
rounding. Adam starts at Section 5.

**Prerequisites.** The words *travel*, *strength* and *kernel* have pictures in
[Preliminaries](../../front-and-back-matter/preliminaries/README.md). The *lift* is in [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **argued**, **recollected** (from the literature, not checked here) or
**open**.

## 1. Four rules

Plain gradient descent takes a step in proportion to the gradient. This page
takes four other rules in common use.

- **Adam** divides each coordinate of the gradient by a running estimate of its
  size (**recollected**: Kingma and Ba 2015 [@kingma2015adam]). The proofs take the simplest case,
  with no memory of earlier steps. The estimate is then the size of the present
  gradient.
- **AdamW** takes Adam's step on the loss alone and applies weight decay
  separately (Loshchilov and Hutter 2019 [@loshchilov2019decoupled], read in the paper).
- **Gradient clipping** shortens any gradient longer than a limit to that length
  (Pascanu, Mikolov and Bengio 2013 [@pascanu2013difficulty], read in the paper).
- **Low-rank adaptation (LoRA)** trains a small number of new directions and
  freezes the rest (Hu et al. 2021 [@hu2021lora], read in the paper). **Rounding**
  (quantisation) stores each weight in a few bits (**recollected**: Courbariaux,
  Bengio and David 2015, and much since).

## 2. An example you can do by hand

![Diagram, a schematic drawn by the notebook step_rules.ipynb from the numbers of this section, not a measurement. Six panels: (1) a gap of 3 falling by 0.5 a step to zero in six steps; (2) one step of decay on weights 4 and 0.1, with decay inside Adam leaving 3.9 and 0 and AdamW leaving 3.8 and 0.095; (3) a weight's share under AdamW falling by 0.95 a step to 0.60 after ten steps; (4) the cap on travel rising by 0.2 a step to 10 after 50 steps; (5) a line of fits in two weights, the nearest fit at distance 2.24 and the fit with the second weight frozen at distance 5; (6) the weights (0.6, -0.35) rounded to (0.5, -0.5).](step-rules-by-hand.png)

*The numbers below, drawn.*

- **Adam.** A weight is off by a gap of 3 and the learning rate is 0.5. Under the
  sign rule the gap goes 3, 2.5, 2, 1.5, 1, 0.5, 0: six steps, for any strength.
  Plain descent on a direction of strength 0.01 multiplies the gap by 0.995 a
  step, so after six steps it is still 2.91.
- **Decay.** `decay = 0.5`, `learning_rate = 0.1`, no gradient from the loss.
  Inside Adam, a weight of 4 and a weight of 0.1 both lose 0.1: the small one is
  gone. Under AdamW each is multiplied by `1 - 0.1 × 0.5 = 0.95`, leaving 3.8
  and 0.095. After ten steps each keeps `0.95 ^ 10`, about 0.60.
- **Clipping.** `limit = 2`, `learning_rate = 0.1`. A gradient of length 100 is
  cut to length 2. After 50 steps the weights have moved at most
  `50 × 0.1 × 2 = 10`, whatever the gradients were.
- **A subspace.** Two weights, one output `w1 + 2 w2`, label 5, start at zero.
  The nearest fit is `(1, 2)`, at distance 2.24. Freeze `w2` and the only fit is
  `(5, 0)`, at distance 5.
- **Rounding.** The weights `(0.6, -0.35)` rounded to halves are `(0.5, -0.5)`.
  The change has length 0.180. With features `(1, 2)` the output moves by 0.40,
  and the bound is `0.180 × 2.236 = 0.403`.

## 3. Setting and notation

`TAKE_ADAM_STEP gradient` is `gradient / √(gradient²)` for one weight.
`TAKE_ADAM_STEP_WITH_L2` puts the pull `decay × weight` inside the gradient
before that rescaling; `TAKE_ADAMW_STEP` rescales the loss gradient alone and
then subtracts the pull. `CLIP limit gradient` is the gradient times
`min 1 (limit / ‖gradient‖)`.

A *lifted model* is `weights · features(input)`: linear in the weights, any
function of the input. Its *travel* is the distance in weight space from the
start to the nearest fit. Theorems about rounding, subspaces and extra weights
are for such models.

The checks in the notebook run the library optimisers of PyTorch with
`betas=(0, 0)` (no memory) and `eps=1e-300`, so they test the rule of the Lean
against the code people use, not against a copy of the formula. Every theorem
below has a check and a control that must break it. All of them passed, and all
the controls broke (**measured**; random draws from one seed, counts in the notebook).
A few of these hold by construction and are not evidence:
[Run it yourself](#12-run-it-yourself) lists them.

## 4. Rounding the weights

Rounding moves the weights by an error `weight_change`.

### Theorem 1. Rounding changes the slope by at most the error times the stretch

*In plain words:* rounding adds to the model a second model, the lifted model of
the error. It can be no steeper than the size of the error times how much the
lift stretches.

**Rests on 3 theorems of the repository:** `lifted_model_slope_is_at_most_tilt_times_stretch`, `lifted_model_changes_at_most_weight_size_times_lift_distance`, `lifted_model_is_additive_in_its_weights`.

```lean
theorem rounding_changes_the_slope_a_little
    [PseudoMetricSpace Inputs]
    {features : FeatureMap Inputs Weights}
    {lift_slope_limit : SlopeLimit}
    (lift_slope_is_bounded : LipschitzWith lift_slope_limit features)
    (weights : Weights)
    (weight_change : Weights) :
    let slope_limit := ‖weight_change‖₊ * lift_slope_limit  -- tilt of the change times stretch of the lift
    LipschitzWith slope_limit fun input =>
      EVALUATE_LIFTED_MODEL features (weights + weight_change) input
        - EVALUATE_LIFTED_MODEL features weights input := by
```

*Read aloud:* the change that rounding makes to the line has slope at most the length of the weight change times the slope limit of the lift.

*Why it is true.* The model is additive in its weights
(`lifted_model_is_additive_in_its_weights`), so the old output cancels and what
is left is the model with weights `weight_change`. A lifted model is no steeper
than the size of its weights times the stretch of the lift.

![Largest slope of the output change against bits per weight, on a log scale. The measured values fall in step with the bound and stay below it.](rounding-changes-the-slope-a-little.png)

*Lift of eight cosines and eight sines, stretch 14.3; 200 random weight vectors.
The largest slope over the bound was 0.89; a change pointed along the lift's
derivative reached 1.00. Without the stretch in the bound, the ratio reached
12.7 (**measured**).*

> **Key takeaway.** How steep the rounding damage can be is set by the stretch of the lift, not only by the number of bits.

### Theorem 2. Rounding moves each output by at most the error times the feature size

*In plain words:* each output is a dot product, and changing the weights by
`weight_change` changes it by at most the length of the change times the length
of the features at that input.

**Rests on 1 theorem of the repository:** `lifted_model_is_additive_in_its_weights`.

```lean
theorem rounding_moves_each_output_a_little
    (features : FeatureMap Inputs Weights)
    (weights : Weights)
    (weight_change : Weights)
    (input : Inputs) :
    let new_output       :=
      EVALUATE_LIFTED_MODEL features (weights + weight_change) input
    let old_output       := EVALUATE_LIFTED_MODEL features weights input
    let change_in_output := |new_output - old_output|
    let rounding_error   := ‖weight_change‖
    let feature_size     := ‖features input‖
    change_in_output ≤ rounding_error * feature_size := by
```

*Read aloud:* each output moves by at most the size of the rounding error times the size of the features.

*Why it is true.* Subtract the old output; one dot product is left, and the
Cauchy-Schwarz inequality bounds it.

![Largest output change against bits per weight, on a log scale, below the bound and parallel to it.](rounding-moves-each-output-a-little.png)

*Same lift and roundings. The largest ratio to the bound was 0.89, an aligned
change reached 1.00, and dropping the feature size broke the bound by 2.83
(**measured**).*

> **Key takeaway.** The output damage depends on the size of the features; the stretch of the lift does not enter it.

### A stretched lift damages the slope, not the outputs

The note this page grew from said that a model whose lift stretches a lot is hard
to round. The two theorems say where that is true. Take features of length one
at every size: `cos kx, sin kx` over `√K`, with fastest wave `K`. At 4 bits the
median output change at `K = 32` is 0.81 times that at `K = 2`, while the median
slope change is 10 times larger (**measured**, 200 weight vectors; predicted at
most 2 and at least 5, **held**).

![Output change and slope change from 4-bit rounding against the fastest wave K. The output change stays level; the slope change rises.](stretched-lifts-and-rounding.png)

So a stretched lift makes rounding rough the curve up between the points without
moving it further at them. By the slope sandwich, a model whose lift stretches a
great deal is one whose line runs near its data by being steep (**argued**).

### Through several layers

Through a deep network the error made in one layer is multiplied by the slopes of
the layers after it (**argued** from [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean),
which proves that a network is no steeper than the product of its layers). In 20
random ReLU networks of four layers, with the first layer rounded to 4 bits, the
output change never exceeded `‖δ‖ ‖x‖ × 27`, the product of the later slopes: at
most 0.08 of it, median 0.023. Without the product the bound was broken by 2.2
(**measured**). The bound is loose: a change seldom points the way the later
layers stretch most.

![Histogram of output change over the bound for 20,000 inputs. With the product of later slopes every ratio is far below one; without it some are above one.](rounding-through-several-layers.png)

## 5. Adam

### Theorem 3. The step is the sign of the gradient

*In plain words:* with no memory, Adam divides a gradient by its own size and
keeps only plus, minus or zero.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem adam_step_is_the_sign_of_the_gradient
    (gradient : ℝ) :
    let step          := TAKE_ADAM_STEP gradient
    let gradient_sign : ℝ := SignType.sign gradient  -- minus one, zero or one
    step = gradient_sign := by
```

*Read aloud:* an Adam step with no memory equals the sign of the gradient.

*Why it is true.* The size of a number is the square root of its square. Split
into positive, zero and negative.

![Adam's step against the gradient. With a tiny eps it is a clean sign; with the default eps of 1e-8 it shrinks to zero for gradients near or below 1e-8.](adam-step-is-the-sign-of-the-gradient.png)

*10,000 gradients from 1e-6 to 1e6: the step is the sign to within 2e-16. With
the default `eps=1e-8` a gradient of 1e-10 gives a step of 0.01, not 1
(**measured**).*

> **Key takeaway.** Memoryless Adam ignores how large a gradient is, down to the size of `eps`.

### Theorem 4. The scale of the loss changes nothing

*In plain words:* multiply the loss by a positive number and every step is the same.

**Rests on 1 theorem of the repository:** `adam_step_is_the_sign_of_the_gradient`.

```lean
theorem adam_step_ignores_the_loss_scale
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (gradient : ℝ) :
    let scaled_step := TAKE_ADAM_STEP (scale * gradient)
    let step        := TAKE_ADAM_STEP gradient
    scaled_step = step := by
```

*Read aloud:* a scaled gradient gives the same step.

*Why it is true.* A positive factor does not change a sign.

![Largest change of a step when the loss is scaled from a millionth to a million: zero for memoryless Adam, large for plain gradient descent.](adam-step-ignores-the-loss-scale.png)

*Adam's steps moved by at most 3e-16 over scales `1e-6` to `1e6`; plain descent
moved by 3,172 at a scale of 1,000 (**measured**).*

> **Key takeaway.** Summing or averaging the loss does not change the step of memoryless Adam.

### Theorem 5. Every coordinate moves the same distance

*In plain words:* a weight with a tiny gradient moves as far as one with a huge one.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem adam_moves_every_coordinate_the_same_distance
    {gradient : ℝ}
    (gradient_ne_zero : gradient ≠ 0) :
    let step_size := |TAKE_ADAM_STEP gradient|
    step_size = 1 := by  -- the sign of a non-zero number is plus or minus one
```

*Read aloud:* if the gradient is not zero, the step has length one, times the learning rate.

*Why it is true.* A sign of a non-zero number is plus or minus one.

![Step size against gradient size on log scales: a flat line for Adam, a diagonal for plain gradient descent.](adam-moves-every-coordinate-the-same-distance.png)

*2,000 gradients: the step sizes differed from 1 by at most 2e-16. A zero
gradient moved 0 (**measured**).*

> **Key takeaway.** Every weight with a gradient moves the full rate, which gives the cap on travel of Theorem 7 (**proved**).

### Theorem 6. A gap closes by the learning rate, whatever the strength

*In plain words:* under the sign rule, each step takes exactly `learning_rate`
off the distance to the target, however weakly that direction is felt.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem sign_step_closes_a_gap_by_the_learning_rate
    {gap : ℝ}
    {learning_rate : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (learning_rate_le_gap : learning_rate ≤ |gap|) :
    let step : ℝ       := learning_rate * SignType.sign gap
    let remaining_gap  := |gap - step|
    let closed_gap     := |gap| - learning_rate  -- the step is `learning_rate` long, aimed at zero
    remaining_gap = closed_gap := by
```

*Read aloud:* a step against the sign of the error leaves a gap of `|gap| - learning_rate`.

*Why it is true.* Aim a step of length `learning_rate` at zero from either side.
While the gap is at least that long, it does not overshoot.

![Gap against step for Adam at strengths 0.01, 1 and 100, which lie on one line, and plain descent at strength 0.01, which hardly moves.](sign-step-closes-a-gap-by-the-learning-rate.png)

*A gap of 3 closed in six steps at rate 0.5 for strengths 0.01, 1 and 100. A rate
above the gap broke the identity (**measured**).*

> **Key takeaway.** The sign rule has one clock for every direction.

### Theorem 7. Adam's travel has a cap

*In plain words:* each coordinate of a memoryless Adam step is at most one in
size, so `step_count` steps move the weights at most
`step_count × learning_rate × √(number of weights)`.

**Rests on 2 theorems of the repository:** `adam_step_is_at_most_one_in_size`, `adam_moves_every_coordinate_the_same_distance`.

```lean
theorem adam_step_is_at_most_one_in_size
    (gradient : ℝ) :
    let step_size := |TAKE_ADAM_STEP gradient|
    step_size ≤ 1 := by
```

```lean
theorem adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count
    (gradients : GradientPerStep (EuclideanSpace ℝ Coordinates))
    (adam_steps : GradientPerStep (EuclideanSpace ℝ Coordinates))
    (steps_are_adam_steps : ∀ step coordinate,
      adam_steps step coordinate = TAKE_ADAM_STEP (gradients step coordinate))
    (learning_rate : ℝ)
    (step_count : ℕ) :
    let total_move : EuclideanSpace ℝ Coordinates :=
      ∑ k ∈ Finset.range step_count, learning_rate • adam_steps k
    let travel       := ‖total_move‖
    let weight_count : ℝ := Fintype.card Coordinates
    let travel_cap : ℝ := step_count * (|learning_rate| * √weight_count)  -- each step is at most `√weight_count` long
    travel ≤ travel_cap := by
```

*Read aloud:* one coordinate of a step is at most one in size; the travel after
`step_count` steps is at most the step count times the rate times the root of the
number of weights.

*Why it is true.* A step is minus one, zero or one in each coordinate, so its
length, the root of the sum of squares, is at most the root of the number of
weights. The triangle inequality adds the steps up.

![Left: the size of one coordinate's memoryless Adam step against the size of the gradient, flat at one. Right: travel against step on a log scale for 10 and 1000 weights; with the same gradient every step the travel lies on its dashed cap, with random gradients far below.](adam-travel-has-a-cap.png)

*10,000 gradients: no coordinate step was larger than 1.000. 1 to 1,000 weights,
200 steps: the travel was never above the cap, and the same gradient every step
reached it. The cap without the root was broken by a factor of 3.2 at 10 weights
and 32 at 1,000 (**measured**, one seed).*

> **Key takeaway.** Memoryless Adam has a speed limit too, and it grows with the square root of the number of weights.

### What the clock means

Under plain gradient descent the error along a direction of strength `s` shrinks
by the factor `1 - learning_rate × s` per step, so strong directions are learned
first and weak ones wait ([Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)). Under the sign rule a gap takes
`|gap| / learning_rate` steps whatever the strength. So Adam takes away the clock
that makes gradient descent learn gentle functions first, and can fit noise
sooner (**argued** from the two rates). Measured, with three strengths 100, 1
and 0.01, one gap of 1 each, real Adam (default betas) against gradient descent:

| steps until the gap is 0.05 | strength 100 | strength 1 | strength 0.01 |
|---|---|---|---|
| gradient descent | 29 | 157 | 15,766 |
| Adam | 163 | 163 | 163 |

Descent's weakest direction took 544 times as long as its strongest; Adam's took
1.0 times (**measured**; predicted at least 100 and at most 3, **held**).

**The speed-up needs the weights to line up with the directions.** Adam works on
single weights; strength belongs to directions. With the same three directions
turned at random in weight space (10 rotations), Adam needed a median of 9,606
steps for the weakest, 59 times as many (from 1,432 to 10,013)
(**measured**; predicted at least 3, **held**).

![Left: steps to close the gap for three strengths, gradient descent growing as strength falls and Adam level. Right: Adam with directions on the axes against Adam rotated, where the weak direction takes about 60 times longer.](adam-takes-away-the-clock.png)

**It does fit noise sooner, in the test.** 64 equally spaced points, waves
`cos kx / k` and `sin kx / k` up to `k = 31`, a signal of two slow waves plus
noise, 20 noise draws. When 90 per cent of the signal was fitted, gradient
descent had fitted 2 per cent of the fast noise (`k` of 8 and above), Adam 63
per cent. The best error against the clean signal over 1,000 steps was 0.0078
for descent and 0.064 for Adam (mean squared, **lower is better**, medians)
(**measured**; predicted at least 3 times more noise, **held** as H3b). The
first way of writing this check, measuring against the clean signal, **failed**:
it was not defined in 4 of 20 draws, and the [follow-up
file](PREDICTIONS-step-rules-followup.md) records the change. The rates were
fixed in advance (1 over the largest strength, and 0.01), so this is one setting.

![Left: share of the fast noise fitted against step, Adam ahead of gradient descent. Right: error against the clean signal, lower is better, gradient descent reaching a much lower minimum.](adam-fits-noise-sooner.png)

## 6. AdamW: where the weight decay goes

Weight decay pulls each weight toward zero with a strength `decay`. There are two
places to put the pull.

### Theorem 8. With no gradient, a weight shrinks by the same factor every step

*In plain words:* after `n` AdamW steps with no pull from the loss, a weight is
`(1 - learning_rate × decay) ^ n` of what it was.

**Rests on 2 theorems of the repository:** `adamw_with_no_gradient_shrinks_every_weight`, `adamw_shrinks_then_steps`.

```lean
theorem adamw_with_no_gradient_after_many_steps
    (learning_rate decay weight : ℝ)
    (step_count : ℕ) :
    let trained_weight :=
      (TAKE_ADAMW_STEP learning_rate decay 0)^[step_count] weight
    let shrink_factor  := 1 - learning_rate * decay
    let total_shrink   := shrink_factor ^ step_count  -- one factor per step
    trained_weight = total_shrink * weight := by
```

*Read aloud:* many steps with no gradient multiply the weight by one shrink factor per step.

*Why it is true.* One step multiplies by the factor (Theorem 9). Repeat by induction.

![Two weights over 100 steps. AdamW falls along the formula; decay inside Adam drops in equal steps and then bounces around zero.](adamw-with-no-gradient-after-many-steps.png)

*`learning_rate = 0.1`, `decay = 0.5`: relative error 6e-16 after 100 steps;
0.599 of a weight left after 10. With the decay inside Adam the weights did not
follow the formula: a weight of 0.1 bounced between 0.1 and 0 (**measured**).*

> **Key takeaway.** AdamW's decay is a rate per step; the number of steps decides how much is left.

### Theorem 9. Every weight shrinks at the same rate

*In plain words:* large and small weights lose the same share.

**Rests on 1 theorem of the repository:** `adamw_shrinks_then_steps`.

```lean
theorem adamw_with_no_gradient_shrinks_every_weight
    (learning_rate decay weight : ℝ) :
    let adamw_step    := TAKE_ADAMW_STEP learning_rate decay 0 weight
    let shrink_factor := 1 - learning_rate * decay
    let shrunk_weight := shrink_factor * weight
    adamw_step = shrunk_weight := by
```

*Read aloud:* with a zero gradient, an AdamW step multiplies the weight by `1 - learning_rate × decay`.

*Why it is true.* Adam's step of zero is zero, and only the shrink is left.

![New weight over old weight against weight size. AdamW is a flat line at 0.95; decay inside Adam goes from large negative values for small weights to near one for large.](adamw-with-no-gradient-shrinks-every-weight.png)

*Weights from 0.001 to 1,000: AdamW's ratio was 0.95 with a spread of 2e-16.
Inside Adam the spread was 100, because a tiny weight is thrown past zero
(**measured**).*

> **Key takeaway.** Only outside the rescaling is the decay in proportion to the weight.

### Theorem 10. AdamW shrinks, then steps

*In plain words:* one AdamW step is a shrink of the weight and then Adam's step on the loss.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem adamw_shrinks_then_steps
    (learning_rate decay gradient weight : ℝ) :
    let adamw_step   := TAKE_ADAMW_STEP learning_rate decay gradient weight
    let shrink_factor := 1 - learning_rate * decay  -- the decay is applied to the weight alone
    let shrunk_then_stepped :=
      shrink_factor * weight - learning_rate * TAKE_ADAM_STEP gradient
    adamw_step = shrunk_then_stepped := by
```

*Read aloud:* AdamW is the weight times `1 - learning_rate × decay`, minus the learning rate times Adam's step.

*Why it is true.* The two terms of the definition, collected.

![New weight from the optimiser against the formula: AdamW lies on the diagonal exactly, decay inside Adam scatters around it.](adamw-shrinks-then-steps.png)

*2,000 random weights and gradients: error 6e-17 for AdamW; decay inside Adam
differed by up to 0.54 (**measured**).*

> **Key takeaway.** The decay and the gradient step do not mix.

### Theorem 11. The size of the loss does not change the decay

*In plain words:* rescaling the loss leaves AdamW's whole step alone, decay included.

**Rests on 2 theorems of the repository:** `adam_step_ignores_the_loss_scale`, `adam_step_is_the_sign_of_the_gradient`.

```lean
theorem adamw_decay_does_not_depend_on_loss_scale
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (learning_rate decay gradient weight : ℝ) :
    let scaled_loss_step :=
      TAKE_ADAMW_STEP learning_rate decay (scale * gradient) weight
    let step := TAKE_ADAMW_STEP learning_rate decay gradient weight
    scaled_loss_step = step := by
```

*Read aloud:* scaling the loss gradient changes neither Adam's step nor the shrink.

*Why it is true.* The gradient enters only through its sign; the shrink does not see it.

![Change of a new weight when the loss is rescaled: zero for AdamW, about 0.2 for decay inside Adam at every scale but one.](adamw-decay-does-not-depend-on-loss-scale.png)

*At a scale of 1,000 AdamW's weights changed by 6e-17, those with decay inside
Adam by 0.2 (**measured**).*

> **Key takeaway.** Under AdamW, `decay` means the same however the loss is scaled.

### Theorem 12. Inside Adam, the strength of the decay is rescaled away

*In plain words:* add `decay × weight` to the gradient and Adam divides it away
with everything else: the weight moves by `learning_rate` whatever `decay` is,
unless the gradient and the pull cancel exactly.

**Rests on 1 theorem of the repository:** `adam_moves_every_coordinate_the_same_distance`.

```lean
theorem decay_inside_adam_is_rescaled_away
    {learning_rate : ℝ}
    {decay : ℝ}
    {gradient : ℝ}
    {weight : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (pull_ne_zero : gradient + decay * weight ≠ 0) :
    let step_size :=
      |TAKE_ADAM_STEP_WITH_L2 learning_rate decay gradient weight - weight|
    step_size = learning_rate := by
```

*Read aloud:* with decay inside Adam, the step length is the learning rate.

*Why it is true.* Adam sees one number, the gradient plus the pull, and returns its sign.

![Size of one step against decay. Inside Adam it is flat at the learning rate; AdamW's move grows with decay.](decay-inside-adam-is-rescaled-away.png)

*Decay from 1e-4 to 100: the move was the rate to within 4e-15 (**measured**).*

> **Key takeaway.** Inside Adam, turning the decay knob does not make the pull stronger.

### Theorem 13. Inside Adam, every weight loses the same amount

*In plain words:* with no loss gradient, decay inside Adam takes the same amount
from a large weight and a small one.

**Rests on 2 theorems of the repository:** `adam_step_ignores_the_loss_scale`, `adam_step_is_the_sign_of_the_gradient`.

```lean
theorem decay_inside_adam_moves_every_weight_alike
    {decay : ℝ}
    (decay_pos : 0 < decay)
    (learning_rate weight : ℝ) :
    let l2_step   := TAKE_ADAM_STEP_WITH_L2 learning_rate decay 0 weight
    let adam_step := weight - learning_rate * TAKE_ADAM_STEP weight
    l2_step = adam_step := by
```

*Read aloud:* decay inside Adam with no gradient is an Adam step on the weight itself.

*Why it is true.* `decay × weight` has the same sign as `weight`.

![Amount lost in one step against weight size: flat for decay inside Adam, proportional for plain descent and for AdamW.](decay-inside-adam-moves-every-weight-alike.png)

*Weights 4 and 0.1 both lost 0.1. Plain descent with a penalty took them in
ratio 40 (**measured**).*

> **Key takeaway.** Inside Adam, decay is not proportional to the weight.

### Theorem 14. Inside Adam, scaling the loss is scaling the decay

*In plain words:* make the loss `scale` times larger and you have made the decay
`scale` times weaker.

**Rests on 2 theorems of the repository:** `adam_step_ignores_the_loss_scale`, `adam_step_is_the_sign_of_the_gradient`.

```lean
theorem scaling_the_loss_inside_adam_is_scaling_the_decay
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (learning_rate decay gradient weight : ℝ) :
    let scaled_loss_step :=
      TAKE_ADAM_STEP_WITH_L2 learning_rate decay (scale * gradient) weight
    let weaker_decay_step :=
      TAKE_ADAM_STEP_WITH_L2 learning_rate (decay / scale) gradient weight
    scaled_loss_step = weaker_decay_step := by
```

*Read aloud:* a scaled loss with decay `decay` steps as the loss itself with decay `decay / scale`.

*Why it is true.* Take the factor `scale` out of the sum; a positive factor does not change the sign.

![Share of steps that change direction against the factor c, two identical curves: loss times c, and decay divided by c.](scaling-the-loss-inside-adam-is-scaling-the-decay.png)

*The two ways agreed to 6e-17 over `c` from 0.001 to 1,000; leaving the decay
unchanged did not (**measured**).*

> **Key takeaway.** Inside Adam the decay has no strength of its own.

In the terms of [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md),
weight decay is a floor on travel: directions weaker than the floor are not
learned. Inside Adam that floor has no fixed height. Only the outside form keeps
it. That is one reason to decay the weights outside Adam. The reason given by
the authors of AdamW is a related one: inside Adam a weight with large gradients
is regularised less than weight decay would regularise it (Loshchilov and Hutter
2019 [@loshchilov2019decoupled], read in the paper).

### With real Adam

The theorems are for Adam with no memory. With PyTorch's default betas and `eps`,
no loss gradient, weights 4 and 0.1, `learning_rate = 0.01`, `decay = 0.5`, 10
steps: the two lost amounts in ratio 1.08 inside Adam and 40 under AdamW. On a
least-squares problem with the loss multiplied by 1,000, AdamW's final weights
changed by 1e-9 (relative) and those with decay inside by 0.11
(**measured**, one data set; predicted 0.9 to 1.1, 39 to 41, at most 1e-3 and at
least 0.05, **held**).

![Left: share of each weight left over ten steps: inside Adam the small weight falls fast while the large one barely moves; AdamW treats them alike. Right: relative change of the final weights when the loss is scaled, about a hundred million times larger inside Adam.](real-adam-inside-and-outside.png)

## 7. Gradient clipping

### Theorem 15. Clipping caps the travel

*In plain words:* after `step_count` steps of gradient descent with clipped
gradients, the weights are at most `step_count × learning_rate × limit` from
where they started.

**Rests on 1 theorem of the repository:** `clipped_gradient_is_at_most_the_limit`.

```lean
theorem clipping_caps_the_travel
    {limit : ℝ}
    (limit_nonneg : 0 ≤ limit)
    (gradients : GradientPerStep Weights)
    (learning_rate : ℝ)
    (step_count : ℕ) :
    let total_move : Weights :=
      ∑ k ∈ Finset.range step_count,
        learning_rate • CLIP limit (gradients k)  -- the steps added up, one per training step
    let travel      := ‖total_move‖
    let travel_cap : ℝ := step_count * (|learning_rate| * limit)  -- each step moves at most `|learning_rate| * limit`
    travel ≤ travel_cap := by
```

*Read aloud:* the distance moved is at most the number of steps times the longest step.

*Why it is true.* Each step has length at most `learning_rate × limit`, and the
triangle inequality adds them up.

![Travel against step on a log scale. Aligned clipped gradients follow the cap exactly; random clipped ones stay below; unclipped ones go far above.](clipping-caps-the-travel.png)

*200 random sequences never went above the cap; gradients all one way reached it
(ratio 1.000); unclipped reached 25 times the cap (**measured**).*

This cap is for the step `learning_rate × CLIP(gradient)`, **not** for Adam,
which rescales the clipped gradient again. Adam's own cap is Theorem 7.

> **Key takeaway.** Clipped descent has a speed limit in weight space, whatever the gradients do.

### Theorem 16. Clipped steps needed for a distance

*In plain words:* if clipped steps have carried the weights some distance, there
were at least `distance / (learning_rate × limit)` of them.

**Rests on 2 theorems of the repository:** `clipping_caps_the_travel`, `clipped_gradient_is_at_most_the_limit`.

```lean
theorem clipped_steps_needed_for_a_distance
    {limit learning_rate distance : ℝ}
    (limit_pos : 0 < limit)
    (learning_rate_ne_zero : learning_rate ≠ 0)
    (gradients : GradientPerStep Weights)
    (step_count : ℕ)
    (moved_at_least_distance :
      distance ≤ ‖∑ k ∈ Finset.range step_count,
        learning_rate • CLIP limit (gradients k)‖) :
    let longest_step := |learning_rate| * limit
    let steps_needed := distance / longest_step
    steps_needed ≤ step_count := by
```

*Read aloud:* the number of steps is at least the distance over the longest step.

*Why it is true.* Theorem 15 says the distance moved is at most the number of
steps times the longest step. Divide by the longest step.

![Steps needed against distance on log scales. Clipped runs with all gradients one way lie on the bound; noisy gradients need more; unclipped runs, the control, need far fewer and go below the bound.](clipped-steps-needed-for-a-distance.png)

*Rate 0.1, limit 2: in 200 noisy runs no distance was reached in fewer steps than
the bound, gradients all one way needed exactly the bound rounded up, and the
unclipped control beat it (**measured**, one seed).*

So a fit at distance `gap` cannot be reached in fewer than
`gap / (learning_rate × limit)` steps of clipped gradient descent (**proved**).

> **Key takeaway.** Before a clipped run, divide the distance you must cover by the longest step: that many steps at least.

### Theorem 17. A clipped gradient is no longer than the limit

*In plain words:* clipping does what it says.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem clipped_gradient_is_at_most_the_limit
    {limit : ℝ}
    (limit_nonneg : 0 ≤ limit)
    (gradient : Weights) :
    let clipped        := CLIP limit gradient
    let clipped_length := ‖clipped‖
    clipped_length ≤ limit := by
```

*Read aloud:* the length of the clipped gradient is at most the limit.

*Why it is true.* The gradient is scaled by at most `limit / ‖gradient‖`.

![Length after clipping against length before, on log scales: along the diagonal up to 2, then flat at 2.](clipped-gradient-is-at-most-the-limit.png)

*10,000 gradients, mine and `torch.nn.utils.clip_grad_norm_`: the longest was the
limit times 1.000; the two differed by at most 5e-7 relative, because torch adds
`1e-6` to the norm (**measured**).*

> **Key takeaway.** After clipping, no gradient is longer than the limit.

### Theorem 18. A gradient within the limit is left alone

*In plain words:* clipping only touches long gradients.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem gradient_within_the_limit_is_left_alone
    {limit : ℝ}
    {gradient : Weights}
    (gradient_ne_zero : gradient ≠ 0)
    (gradient_within_limit : ‖gradient‖ ≤ limit) :
    let clipped := CLIP limit gradient
    clipped = gradient := by
```

*Read aloud:* a non-zero gradient no longer than the limit is unchanged.

*Why it is true.* The scale `min 1 (limit / ‖gradient‖)` is then one.

![Change made by clipping against gradient length over limit: zero up to one, then a straight rising line.](gradient-within-the-limit-is-left-alone.png)

*No change at all up to 0.99 of the limit; longer gradients were changed
(**measured**).*

> **Key takeaway.** Raise the limit until clipping acts only on the rare long steps.

### Theorem 19. Adam with no memory ignores clipping

*In plain words:* clipping the whole gradient and then taking a memoryless Adam
step is the same as not clipping.

**Rests on 2 theorems of the repository:** `adam_step_ignores_the_loss_scale`, `adam_step_is_the_sign_of_the_gradient`.

```lean
theorem adam_with_no_memory_ignores_clipping
    {limit : ℝ}
    (limit_pos : 0 < limit)
    (gradient : EuclideanSpace ℝ Coordinates)
    (coordinate : Coordinates) :
    let clipped_step := TAKE_ADAM_STEP ((CLIP limit gradient) coordinate)
    let step         := TAKE_ADAM_STEP (gradient coordinate)
    clipped_step = step := by
```

*Read aloud:* in every coordinate, the step from the clipped gradient equals the
step from the gradient, for any positive limit.

*Why it is true.* A clipped gradient is the gradient times one positive number,
and a positive factor does not change a sign (Theorem 4). A zero gradient stays
zero.

![Difference that clipping makes to the weights against step. Memoryless Adam stays at zero; Adam with default betas departs after one long gradient at step 51.](adam-with-no-memory-ignores-clipping.png)

*1,000 gradients and limits: no step changed by more than 4e-16. A negative
limit, which the theorem excludes, flipped the steps. With default betas and one
gradient 3,000 long at step 51, the clipped and unclipped weights ended
0.66 apart, relative to their size (**measured**, one seed).*

> **Key takeaway.** Whatever clipping does for Adam, it does through Adam's memory.

### With memory, clipping matters

It does a great deal there. Ten weights, gradients near 1, one bad gradient at
step 50 in a random direction and 1,000 times as long as usual. Over the next
100 steps real Adam made 0.02 of the progress of a run with no bad step; clipped
to twice the usual length, 0.97 (**measured**, median of 20 seeds; predicted at
most 0.5 and at least 0.9, **held**). One huge gradient fills Adam's running
estimate of size, and for many steps afterwards every ordinary step is divided
by it (**argued**).

![Progress along the true direction against step. Without a bad step it climbs steadily; with an unclipped bad step at 50 it goes flat; clipped it climbs almost as before.](clipping-protects-adam-from-one-bad-step.png)

Clipping is used where one bad step would throw the weights far away, which is
where the product of layer slopes in [How steep a network can be](../../connection-to-the-shape-of-a-network/network-slope/README.md) is far above one
(**argued**).

## 8. Training inside a subspace (low-rank training)

Earlier work found that many tasks can be fitted inside a random subspace of far
fewer dimensions than the model has (**recollected**: Li et al. 2018 [@li2018intrinsic]).

### Theorem 20. Confining the weights never shortens the trip

*In plain words:* if the weights may only move inside a subspace, a fit there is
at least as far from the start as the nearest fit of the whole model.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem confining_the_weights_never_shortens_the_trip
    (predict : LinearPredictor Weights Outputs)
    (embed : LinearPredictor SubWeights Weights)
    (embed_keeps_length : ∀ change, ‖embed change‖ = ‖change‖)
    (labels : Outputs)
    (start_weights : SubWeights)
    (some_weights_fit : ∃ weights, predict (embed weights) = labels) :
    let travel_of_full_model :=
      GET_TRAVEL predict labels (embed start_weights)
    let travel_in_subspace   :=
      GET_TRAVEL (predict ∘ₗ embed) labels start_weights
    travel_of_full_model ≤ travel_in_subspace := by
```

*Read aloud:* the travel in the subspace is at least the travel of the full model.

*Why it is true.* A map that keeps lengths sends every fit inside the subspace
to a fit of the full model at the same distance. So the full model has all of
those distances to choose from, and more. It is
`more_weights_never_move_the_fit_away` read the other way.

![Histogram of subspace travel over full travel on a log scale. With lengths kept every ratio is at least one; with the embedding stretched by ten every ratio is below one.](confining-the-weights-never-shortens-the-trip.png)

*200 random problems: the smallest ratio was 1.000, the median 1.32. With an
embedding that stretches by 10, every ratio fell below 1 (**measured**): the
condition that lengths are kept cannot be dropped.*

**What this does and does not say about LoRA.** The updates of a fixed rank are
not a subspace, so this theorem does not cover them. Theorem 22 does: a LoRA fit
is a fit of the full model, so its update `B A` cannot be shorter than the
nearest full fit (**proved**, for an exact fit of a model linear in its weights;
in the rank-4 check below it was 23.5 against 22.0, **measured**). Neither
theorem covers distances measured in the factors `A` and `B`, which do not keep
lengths.

> **Key takeaway.** Measure the travel of a low-rank update on the product, not on the factors.

### Theorem 21. More weights never move the fit away

*In plain words:* add new weights that start at zero, and the nearest fit is no
further than before.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem more_weights_never_move_the_fit_away
    (extra_predict : LinearPredictor ExtraWeights Outputs)
    (some_weights_fit : ∃ weights, predict weights = labels) :  -- otherwise there is no nearest fit to speak of
    let bigger_predict := predict.coprod extra_predict          -- the outputs of the old and the new weights, added
    let bigger_start   := (start_weights, (0 : ExtraWeights))   -- the new weights start at zero
    let travel_of_bigger_model :=
      GET_TRAVEL bigger_predict labels bigger_start
    let travel_of_smaller_model :=
      GET_TRAVEL predict labels start_weights
    travel_of_bigger_model ≤ travel_of_smaller_model := by
```

*Read aloud:* the travel of the bigger model is at most that of the smaller.

*Why it is true.* Every fit of the smaller model is a fit of the bigger one with
the new weights left at zero.

![Travel to the nearest fit against extra weights for eight random problems; every curve falls or stays level.](more-weights-never-move-the-fit-away.png)

*200 random problems: the travel never rose (largest ratio 1.000). When the new
weights started away from zero it rose up to 4.7 times (**measured**).*

> **Key takeaway.** Adding directions, starting at zero, never lengthens the trip.

### Theorem 22. Every fit is at least the travel away

*In plain words:* any weights that fit the data, however they were found (a fixed
rank, a subspace, a mask), are at least as far from the start as the nearest fit.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem every_fit_is_at_least_the_travel_away
    (predict : LinearPredictor Weights Outputs)
    (labels : Outputs)
    (start_weights : Weights)
    {weights : Weights}
    (weights_fit : predict weights = labels) :
    let travel           := GET_TRAVEL predict labels start_weights
    let distance_to_fit  := ‖weights - start_weights‖
    travel ≤ distance_to_fit := by
```

*Read aloud:* the travel is at most the distance from the start to any fit.

*Why it is true.* The travel is defined as the smallest distance over all fits,
and these weights are one of the fits.

![Distance from the start over the travel for three families of fits: with an extra part the data cannot see, with most weights held at zero, and rank-4 fits. All are at or above one; the control, weights that do not fit, lies below one.](every-fit-is-at-least-the-travel-away.png)

*200 random problems for the first two families and 5 seeds for rank 4: the
smallest ratio was 1.01, and the rank-4 median 1.07. Weights that do
not fit (0.9 of the nearest fit) were nearer than the travel (**measured**).*

This covers fits of a fixed rank, which are not a subspace: two rank-4 updates
add up to rank 8. It is about fits that match the data exactly.

> **Key takeaway.** No restriction on the weights can give a fit shorter than the travel.

So low-rank training trades travel for parameters. It works well when the nearest
fit of the full model already lies close to the space searched, which is what
"the update has low rank" means (**argued**).

### Does low rank help? A failed guess

A linear map from 32 inputs to 32 outputs, a true update of rank 4, 16 training
inputs. The guess was that rank-4 training would have a tenth of the test error
of the nearest full fit. **It failed**: 0.64 against 0.51 (relative test error,
**lower is better**, median of 5 seeds). The rank-4 fit matched the training
data exactly (3e-16), but so do many other rank-4 maps that agree on the 16
inputs seen and differ elsewhere (**argued**). The other half of the prediction
held: with a true update of rank 32, rank-4 kept a relative training error of
0.52.

![Left: test error of the nearest full fit and of rank-4 factors with 16 inputs, both large. Right: rank-4 training error is near zero when the true update has rank 4 and large when it has rank 32.](low-rank-training-needs-a-low-rank-update.png)

The follow-up, written before its run, gave 64 noisy inputs (more than the 32
dimensions). Then rank 4 had 0.0013 test error against 0.0073 for the full fit,
when the true update had rank 4; with rank 32 it had 0.52 against 0.0076
(**measured**, 5 seeds; **held**). In this linear test, low rank helped by
averaging out noise when there were enough inputs, not by making up for missing
ones.

![Test error with 64 noisy inputs, lower is better. Rank 4 beats the full fit when the update has rank 4 and is far worse when it has rank 32.](low-rank-training-with-noisy-data.png)

## 9. What to do with it

1. **Use AdamW, not Adam with an L2 penalty**, if you want weight decay to mean
   decay. Inside Adam it has no strength of its own and takes the same amount
   from every weight (**proved** for memoryless Adam; **measured** with real Adam).
2. **Under AdamW, do not retune decay because you rescaled the loss** (sum
   instead of mean, a different number of tokens averaged). With decay inside
   Adam you must (**proved**, memoryless; **measured**, real Adam).
3. **Watch `eps` when gradients are tiny.** At or below `eps` Adam's step shrinks
   toward zero (**measured**).
4. **Clip the gradient norm even with Adam.** One huge gradient poisons Adam's
   memory for many steps (**measured**, a toy problem). Without memory, clipping
   would do nothing (**proved**, Theorem 19).
5. **With plain clipped descent, check the budget.** The weights can move at most
   `steps × learning_rate × limit`; a fit further than that is unreachable
   (**proved**, Theorems 15 and 16). Adam has its own cap, `steps × learning_rate × √(number of weights)` (**proved** without memory, Theorem 7).
6. **On noisy labels, do not assume Adam's speed is free.** In the test it
   fitted fast noise far sooner than gradient descent and reached a worse best
   error (**measured**, one setting). Hold out data and stop early.
7. **Before using LoRA, ask whether the update has low rank** and whether the data
   can pin it down. If the true update has higher rank, the rank you train
   cannot fit it; if the inputs are fewer than the directions, fitting the
   training data says little (**measured**, linear model). Compare a few ranks on
   held-out data.
8. **When quantising, check what you care about.** Output error grows with the
   size of the features; error in the slope, and so behaviour between data
   points, also grows with the stretch of the lift (**proved** bounds,
   **measured** contrast). In a deep network the layers after the rounded one can
   multiply it (**argued**; **measured** as a loose bound).

9. **Do not expect a restriction to shorten the trip.** A LoRA, masked or
   frozen-layer fit of a model linear in its weights is at least as far from the
   start as the nearest full fit (**proved**, Theorem 22). Compare distances on the
   product `B A`, not on the factors.

## 10. How this meets the squiggly line

The idea used is **travel**, the distance the weights move, and the **lift**,
which turns that distance into slope. Gradient descent moves through the kernel,
so each direction has its own rate; the sign rule leaves the kernel out. Clipping,
subspaces and extra weights are statements about how far the weights go. Rounding
is a small forced trip in weight space, and the damage to the slope is that trip
times the stretch. The squiggly parts of a fit lie along weak directions; under
Adam they are no longer made to wait, when weights and directions line up.

## 11. What is not shown

- **Adam with memory, for `eps` above zero.** For `eps = 0` it is proved that a
  rescaled loss changes no weight, and that a decay inside the gradient is then
  divided by the scale
  (`adam_with_memory_and_no_eps_does_not_see_a_rescaling_of_the_loss`,
  `with_the_decay_inside_the_gradient_scaling_the_loss_is_dividing_the_decay`,
  in [Adam, AdamW and clipping](../adam-and-clipping/README.md)). The other
  claims about memory above are **measured** or **argued**.
- **Coordinates against directions.** Adam works on single weights, spectral bias
  on directions of the kernel. The comparison is exact only when the two line up.
- **That Adam trains faster in general**, or that it fits noise sooner outside the
  tests above.
- **Adam's cap on travel with memory.** Theorem 7 is for no memory.
- **That low-rank training finds the fit**, how far the subspace is from the full
  model's nearest fit, and anything about rank as such: the Lean theorems are
  about length-keeping linear maps.
- **Rounding a deep network** by the theorems of this page: they are for a model
  linear in its weights. A limit for a deep stack, each layer's error times the
  later slopes, is proved in
  [Adam, AdamW and clipping](../adam-and-clipping/README.md)
  (`rounding_every_layer_of_a_deep_stack_moves_the_output_by_at_most_each_error_times_the_later_slopes`).
- **The by-hand figures and measurements** are small linear and toy problems. No
  large model was trained (**open**).

## 12. Run it yourself

```bash
cd book/fundamentals-adam-adamw-and-clipping/step-rules
jupyter nbconvert --to notebook --execute --inplace step_rules.ipynb
```

CPU only, a few minutes. The numbers are written to `step_rules_results.json`.
Of 59 checks 57 passed. The two that failed are the first form of the noise
check and the guess that rank 4 helps with 16 inputs.

Some of the 57 are true by construction and could not have failed: the check and
control of Theorem 6, which are the arithmetic of `gap − rate × sign(gap)` with
no optimiser; the check and control of Theorem 18, which use the notebook's own
clipping function; and the controls "a zero-gradient coordinate moves 0",
"at most 0.5 is false", the cap without the square root, the negative limit, the
unclipped travel of 25 times, the embedding times 10, the fit scaled by 0.9 and
the output bound without the feature size.

## 13. Check yourself

1. A gap is 3 and `learning_rate` is 0.5. Under the sign rule, how many steps close
   it for a direction of strength 100? Of strength 0.01?
2. AdamW has `decay = 0.5`, `learning_rate = 0.1` and no gradient from the loss.
   What share of a weight is left after 20 steps?
3. Gradients are clipped to `limit = 5` with `learning_rate = 0.2`, under plain
   gradient descent. A fit is at distance 250. Can 100 steps reach it?
4. You multiply your loss by 10 and use Adam with an L2 penalty. What decay would
   give the old steps?
5. A model has 10,000 weights and runs memoryless Adam for 1,000 steps at rate
   0.001. How far can the weights be from the start?
6. You clip the gradient norm to 1 and then take a memoryless Adam step. What
   changes if you raise the limit to 100?
7. A rank-4 update fits the data at distance 23.5 from the start. Can the nearest
   full fit be at distance 30?

**Answers.** (1) Six for both (Theorem 6). (2) `0.95 ^ 20`, about 0.36 (Theorem 8).
(3) No: at most `100 × 0.2 × 5 = 100` (Theorem 15), so at least 250 steps are
needed (Theorem 16). (4) Ten times the old one, by Theorem 14 (memoryless case). (5) At most `1,000 × 0.001 × √10,000 = 100` (Theorem 7).
(6) Nothing (Theorem 19). (7) No: the rank-4 fit is a fit, so the nearest fit is
at most 23.5 away (Theorem 22).

## Key takeaways

- Memoryless Adam steps by the sign of the gradient: it ignores the scale of the
  loss and gives every direction on an axis the same clock.
- AdamW shrinks every weight at one rate; decay inside Adam has no strength of its own.
- Clipping caps the travel of gradient descent, so a distance needs a minimum number
  of steps. Memoryless Adam cannot see clipping; with Adam it matters through the memory.
- Memoryless Adam moves at most the rate times the root of the number of weights a step.
- Restricting the weights never shortens the trip, for any kind of restriction; low rank is not a magic
  substitute for data.
- Rounding moves outputs by the feature size and slopes by the stretch of the lift.

## Our contributions

Nothing here is a new theorem: the rules are known, and this page adds its own Lean proofs, small
measurements and one failed prediction.

- **Negative result.** The prediction, written before the run, that training rank-4 factors with
  16 training inputs in 32 dimensions would have at most a tenth of the test error of the nearest
  full fit **failed**: the relative test error was 0.64 against 0.51 (median of 5 seeds).
- **New measurement.** On a quadratic with strengths 100, 1 and 0.01, the steps to close a gap
  grew 544 times from the strongest to the weakest direction under gradient descent and 1.0 times
  under Adam. With the directions turned at random (10 rotations) Adam needed a median of 59
  times as many steps for the weakest. **measured**.
- **New measurement.** When 90 per cent of a signal of two slow waves was fitted, gradient descent
  had fitted 2 per cent of the fast noise and Adam 63 per cent (medians over 20 noise draws, one
  setting of the rates). **measured**.
- **New measurement.** After one gradient 1,000 times as long as usual, real Adam made 0.02 of the
  progress of a run without it over the next 100 steps, and 0.97 when gradients were clipped to
  twice the usual length (median of 20 seeds, a toy problem). **measured**.
- **New proof in Lean.** The travel caps of clipped gradient descent and of memoryless Adam
  (each step is bounded, so the triangle inequality bounds the trip); the proofs checked by Lean
  (`clipping_caps_the_travel`,
  `adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count`) were written for this
  book. **proved**.
- **Known.** Sign descent as memoryless Adam, decoupled weight decay (AdamW) and gradient clipping
  (Kingma and Ba 2015 [@kingma2015adam]; Loshchilov and Hutter 2019 [@loshchilov2019decoupled]; Pascanu, Mikolov and Bengio 2013 [@pascanu2013difficulty]).
- **Known.** Low-rank adaptation, training in a random subspace and weight quantisation (Hu and
  others 2021; Li and others 2018 [@li2018intrinsic]; Courbariaux, Bengio and David 2015).

## Bibliography

- [@hu2021lora]
- [@loshchilov2019decoupled]
- [@pascanu2013difficulty]
- [@kingma2015adam]
- [@li2018intrinsic]
