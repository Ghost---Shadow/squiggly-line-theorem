# Symmetries: changes to the weights that leave the line alone

**Proofs:** [`NormalisedWeights.lean`](NormalisedWeights.lean), [`NormLayers.lean`](NormLayers.lean), [`RmsNorm.lean`](../symmetry/RmsNorm.lean), [`Symmetry.lean`](../symmetry/Symmetry.lean), and one theorem of [`Reparam.lean`](../symmetry/Reparam.lean).
**Experiments:** [`symmetries_of_the_weights.ipynb`](symmetries_of_the_weights.ipynb), with its [predictions](PREDICTIONS-symmetries.md) the [follow-up predictions](PREDICTIONS-symmetries-followup.md) and those for the [newly proved theorems](PREDICTIONS-symmetries-proved-theorems.md).
**In the repository:** the fuller chapter [Symmetry: flat minima and normalisation](../symmetry/README.md) and the chapter [Flat minima](../flat-minima/README.md).

> **Why it matters.** Many settings of the weights draw the same line. Knowing which changes are
> invisible keeps a measure of the weights from being mistaken for a fact about the model.
>
> **Where it fits.** A companion to [Symmetry: flat minima and normalisation](../symmetry/README.md) and
> [Flat minima: flatter is farther](../flat-minima/README.md). [Two players: the GAN
> game](../two-players/README.md) follows.

> Many settings of the weights draw the same line. For a layer followed by a normalisation
> (batch norm, layer norm, RMSNorm, weight normalisation), the size of the weights is one such
> free setting. So the gradient never points along the weights, plain gradient descent only makes
> them longer, and a longer layer turns less for the same step. Weight decay holds the length
> down, and at rest the angle turned per step depends only on the learning rate times the decay.

**How to read this page.** Section 1 says what a symmetry is. Section 2 works one example by
hand. Sections 3 to 5 prove what normalisation does to the gradient and to the length of the
weights. Section 6 says what weight decay does there: the step and the resting length are proved,
the angle per step is argued and measured. Sections 7 to 9 take three other symmetries: pre-norm blocks, two layers in a row, and
the order of the hidden units. If you train models, read Sections 2, 6 and 10.

**Prerequisites.** Vectors, dot products (the cosine of the angle between two vectors is their
dot product over their lengths) and gradient descent. Nothing about Lean is needed to read the
plain words.

**Markers.** **proved** (a Lean theorem, named), **measured** (the notebook, one seed unless
said), **argued** (a calculation or reason, not in Lean), **recollected** (from the literature,
not checked here) and **open**.

## 1. The idea

Travel is measured in weight space. The line lives in function space. The two do not match one
to one: many settings of the weights draw the same line. A change to the weights that leaves the
line alone is called a **symmetry**.

Along a symmetry the loss has no slope, so training is not pushed that way. It moves at right
angles. The chapter [Flat minima](../flat-minima/README.md) used one symmetry to show that
flatness can be changed without changing the function. This page takes four symmetries and reads
off what each does to training.

## 2. An example by hand

A layer has two weights, `(3, 4)`, and its output is normalised: only the direction of the
weights matters. Take the loss `1 - first_weight / length`, which is zero when the weights point
along the first axis. It does not change if the weights are multiplied by any positive number.

At `(3, 4)`, with length 5, the loss is `1 - 3/5 = 0.4`. Its gradient is
`(-16/125, 12/125) = (-0.128, 0.096)`.

- **Right angles.** `3 × (-0.128) + 4 × 0.096 = 0`.
- **One step** with learning rate 5 adds `(0.64, -0.48)`. The new weights are `(3.64, 3.52)`.
- **Longer.** The squared length is `13.2496 + 12.3904 = 25.64`, which is `25 + 0.8²`: the old
  squared length plus the squared step.
- **The line turned** by `atan(0.8 / 5)`, about 9.09 degrees.

Now take weights `(30, 40)`. They draw **the same line**. The gradient is ten times shorter,
`(-0.0128, 0.0096)`, so the same step adds `(0.064, -0.048)`, and the angle is
`atan(0.08 / 50)`, about 0.092 degrees. A layer ten times longer turns **a hundred times less**.

With weight decay, shrink first. With learning rate times decay equal to 0.1, `(3, 4)` becomes
`(2.7, 3.6)`, of length 4.5. The step then gives `(3.34, 3.12)`, of squared length
`20.25 + 0.64 = 20.89`. The layer is shorter than before the step, and it turned by about 10.1
degrees.

![Three panels in the plane of two weights. Left: the weights (3, 4) on a circle of radius 5, a step at right angles to them to (3.64, 3.52), turning the line by 9.09 degrees. Middle: the weights (30, 40), which draw the same line; the step is ten times shorter and the line turns by 0.0917 degrees. Right: weight decay first shrinks (3, 4) along itself, then the step is taken, ending at (3.34, 3.12) with squared length 20.89.](symmetries-by-hand.png)

*The three examples above, drawn from their numbers. Purple is the weights, blue the step, grey
the shrinking by weight decay. A diagram, not a measurement.*

## 3. A normalised layer: the gradient is at right angles to the weights

Batch normalisation and layer normalisation divide a layer's output by its own size
(**recollected**: Ioffe and Szegedy 2015; Ba, Kiros and Hinton 2016
[@ioffe2015batch; @ba2016layer]). RMSNorm divides by the root mean square and does not subtract
the mean. Weight normalisation divides each unit's weights by their length. In every case,
multiplying the weights that feed the normalisation by a positive number changes nothing
downstream.

### Theorem 1. Through an RMSNorm, the gradient has no part along the weights

*In plain words:* read any loss through an RMSNorm. Its gradient is at right angles to the
vector that was normalised.

**Rests on 4 theorems of the repository:** `gradient_is_at_right_angles_to_the_weights`, `loss_through_rms_norm_is_scale_invariant`, `rms_norm_forgets_the_scale`, `scaling_a_vector_scales_its_root_mean_square`.

```lean
theorem gradient_through_rms_norm_is_at_right_angles_to_weights
    (loss : EntryVector Entries → ℝ)
    {weights gradient : EntryVector Entries}
    (gradient_gives_the_rate :
      HasDerivAt
        (fun stretch : ℝ =>
          loss (NORMALIZE_BY_RMS (weights + stretch • weights)))
        (inner ℝ gradient weights) 0) :
    let rate_along_the_weights := inner ℝ gradient weights
    rate_along_the_weights = 0 := by
```

*Read aloud:* if `gradient` gives the rate at which the loss changes when the weights are
stretched, then the dot product of gradient and weights is zero.

*Why it is true.* RMSNorm gives the same output for a vector and for any positive multiple of
it. So stretching the vector does not change the loss, the rate of change along the stretch is
zero, and that rate is the dot product of the gradient with the vector.

Note the hypothesis: the loss is read through the normalisation, and `gradient_gives_the_rate`
says the loss has a rate of change there. The theorem is about the vector that is normalised.
When the normalised vector is a layer's output, rescaling the layer's weights and bias rescales
that output, so the same argument holds for them (**argued**).

*Figure:* the RMSNorm dots of the figure under Theorem 2, at rounding level.

> **Key takeaway.** An RMSNorm removes the size of a vector, so the loss cannot push on it.

### Theorem 2. The same for any loss that ignores the scale

*In plain words:* if multiplying the weights by a positive number never changes the loss, the
gradient is at right angles to the weights.

*Why it is true.* As for Theorem 1: the loss is constant along the stretch, so its rate of change there is zero.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem gradient_is_at_right_angles_to_the_weights
    {loss : Weights → ℝ}
    (loss_is_scale_invariant : IS_SCALE_INVARIANT loss)
    {weights gradient : Weights}
    (gradient_gives_the_rate :
      HasDerivAt
        (fun stretch : ℝ => loss (weights + stretch • weights))  -- the loss, as the weights are stretched along themselves
        (inner ℝ gradient weights)                               -- its rate of change ...
        0) :                                                     -- ... at no stretch at all
    let rate_along_the_weights := inner ℝ gradient weights
    rate_along_the_weights = 0 := by  -- a dot product of zero: at right angles
```

*Read aloud:* for a scale invariant loss, the gradient is at right angles to the weights.

`IS_SCALE_INVARIANT loss` says `loss(scale * weights) == loss(weights)` for every positive
`scale`. This is the theorem to use for batch norm, layer norm and weight normalisation: that
their loss is scale invariant is **proved** below, without `eps`.

![A dot plot on a log scale of the absolute cosine between the gradient and the weights, 100 random settings for each of six layers. RMSNorm, layer norm, batch norm and weight normalisation are all near 1e-17, which is rounding. No normalisation and RMSNorm with epsilon 1 are near 0.02 to 0.05.](gradient-is-at-right-angles.png)

**Measured** (100 random settings of a layer of 16 units): the largest cosine was `7e-17` for
RMSNorm, layer norm, batch norm (all with epsilon 0) and weight normalisation. The controls, no
normalisation and RMSNorm with epsilon 1, had median cosines 0.045 and 0.019.

> **Key takeaway.** Behind a normalisation, training cannot push along the size of the weights.

### Theorem 3. Longer weights, smaller gradient

*In plain words:* take a loss that ignores the scale of the weights. Make the weights `scale`
times longer. The function and the loss stay the same, and the gradient is `scale` times shorter.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem slope_of_a_scale_invariant_loss_is_divided_by_the_scale
    {loss : Weights → ℝ}
    (loss_is_scale_invariant : IS_SCALE_INVARIANT loss)
    {weights : Weights}
    {slope : Weights →L[ℝ] ℝ}
    (loss_has_slope : HasFDerivAt loss slope weights)
    {scale : ℝ}
    (scale_pos : 0 < scale) :
    let rescaled_weights := scale • weights
    let rescaled_slope   := scale⁻¹ • slope
    HasFDerivAt loss rescaled_slope rescaled_weights := by
```

*Read aloud:* if the loss has derivative `slope` at `weights`, then at `scale` times the weights
it has derivative `slope` divided by `scale`.

*Why it is true.* The loss at the large weights is the loss of the weights shrunk back by
`scale`. So a small move there does what a move `scale` times smaller does at the small weights.
This is the chain rule.

The hypotheses: the loss is scale invariant, it is differentiable at `weights`, and `scale` is
positive.

![The length of the gradient against the factor the weights are multiplied by, on log scales. The RMSNorm layer's points lie on the line that divides the gradient at 1 by the factor, from 4 at a factor of 0.1 to 0.004 at 100. The layer without normalisation does not follow it, and a line that divides by the factor squared is far off.](longer-weights-smaller-gradient.png)

**Measured** (RMSNorm layer, 100 settings, scales 0.1, 3, 10 and 100): the gradient matched the
gradient at the start divided by the scale to a relative `7e-16`. Two controls failed as they
should: dividing by the scale squared was off by a median of 5.5 (relative), and without
normalisation the median gap was 1.1.

> **Key takeaway.** Ten times longer weights have a ten times shorter gradient, for the same function.

### Theorem 4. RMSNorm forgets the scale

**Rests on 1 theorem of the repository:** `scaling_a_vector_scales_its_root_mean_square`.

```lean
theorem rms_norm_forgets_the_scale
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (vector : EntryVector Entries) :
    let normalised_scaled := NORMALIZE_BY_RMS (scale • vector)
    let normalised        := NORMALIZE_BY_RMS vector
    normalised_scaled = normalised := by
```

*Read aloud:* the RMSNorm of `scale` times a vector is the RMSNorm of the vector, for positive
`scale`.

*Why it is true.* The root mean square of `scale * vector` is `scale` times that of `vector`,
and the two factors cancel.

The scale must be positive: a negative one flips the output.

*Figure:* the flat lines of the figure under Theorem 6, left.

> **Key takeaway.** Only the direction of the vector gets through an RMSNorm.

### Theorem 5. So a loss read through it is scale invariant

**Rests on 2 theorems of the repository:** `rms_norm_forgets_the_scale`, `scaling_a_vector_scales_its_root_mean_square`.

```lean
theorem loss_through_rms_norm_is_scale_invariant
    (loss : EntryVector Entries → ℝ) :
    let loss_through_norm : EntryVector Entries → ℝ :=
      fun weights => loss (NORMALIZE_BY_RMS weights)
    IS_SCALE_INVARIANT loss_through_norm := by
```

*Read aloud:* any loss of the normalised vector is a scale invariant loss of the vector.

*Why it is true.* The loss only ever sees the normalised vector, which does not change
(Theorem 4).

*Figure:* the left panel of the figure under Theorem 6.

> **Key takeaway.** Whatever comes after the normalisation, the whole loss ignores the scale.

### Theorem 6. The output has root mean square one

**Rests on 1 theorem of the repository:** `scaling_a_vector_scales_its_root_mean_square`.

```lean
theorem root_mean_square_after_rms_norm_equals_one
    [Nonempty Entries]
    {vector : EntryVector Entries}
    (vector_ne_zero : vector ≠ 0) :
    let normalised_rms := GET_ROOT_MEAN_SQUARE (NORMALIZE_BY_RMS vector)
    normalised_rms = 1 := by
```

*Read aloud:* a vector that is not zero has root mean square one after RMSNorm.

*Why it is true.* It is divided by its own root mean square.

The definition used here is the usual one (**proved**, no other theorem used):

```lean
theorem root_mean_square_written_out
    (vector : EntryVector Entries) :
    let root_mean_square := GET_ROOT_MEAN_SQUARE vector
    let root_of_mean     := √((∑ i, vector i ^ 2) / Fintype.card Entries)
    root_mean_square = root_of_mean := by
```

*Read aloud:* length over the root of the number of entries is the root of the mean of the
squares.

![Left: the loss against the factor the weights are multiplied by, on a log scale from 0.01 to 100. RMSNorm, layer norm and batch norm are flat lines; without normalisation the loss moves from 0.87 to 2.5. Right: a histogram of the root mean square of 1000 random vectors, spread from 0.45 to 1.75, and a single line at 1 for the same vectors after RMSNorm.](the-loss-ignores-the-scale.png)

**Measured:** over scales 0.01 to 100 and 100 settings, the loss moved by at most `4e-15`
(relative) behind each normalisation, and by 0.71 without. A scale of -1 moved the RMSNorm output
by 6.5. After RMSNorm, 1000 random vectors had root mean square one to `2e-16`; before it, the
median gap from one was 0.12.

**Epsilon.** Code adds a small `eps` inside the root, and then the symmetry is only approximate.
**Measured** with `eps = 1e-5`: multiplying the weights by 10 changed the loss by at most
`7e-7`, and multiplying them by 0.001 changed it by up to 25% (median 12%).

![The relative change of the loss against the factor the weights are multiplied by, for RMSNorm with epsilon 1e-5, on log scales. Above 1 the change stays below a millionth; below 1 it grows as the weights shrink, to about 0.25 at a factor of 1e-5.](epsilon-breaks-it-for-tiny-weights.png)

> **Key takeaway.** A normalised layer's output does not say how large its weights are, unless they are so small that `eps` matters.

### Batch norm, layer norm and weight norm are scale invariant

*In plain words:* all three fit the hypothesis of the theorems above. This is for no `eps` in
the divisor, and, for batch norm, for the statistics of the batch in hand. The file is
[`NormLayers.lean`](NormLayers.lean).

```lean
theorem loss_through_layer_norm_is_scale_invariant
    (layer : Weights →ₗ[ℝ] (Examples → Entries → ℝ))
    (loss : (Examples → Entries → ℝ) → ℝ) :
    let loss_of_weights : Weights → ℝ := fun weights =>
      loss fun example_index => TAKE_STANDARD_SCORES (layer weights example_index)
    IS_SCALE_INVARIANT loss_of_weights := by
```

```lean
theorem loss_through_batch_norm_is_scale_invariant
    (layer : Weights →ₗ[ℝ] (Examples → Entries → ℝ))
    (loss : (Entries → Examples → ℝ) → ℝ) :
    let loss_of_weights : Weights → ℝ := fun weights =>
      loss fun entry => TAKE_STANDARD_SCORES fun example_index => layer weights example_index entry
    IS_SCALE_INVARIANT loss_of_weights := by
```

```lean
theorem loss_through_weight_norm_is_scale_invariant
    (loss : Weights → ℝ) :
    let loss_of_weights : Weights → ℝ := fun weights => loss (‖weights‖⁻¹ • weights)
    IS_SCALE_INVARIANT loss_of_weights := by
```

*Why it is true.* A positive factor multiplies the mean and the standard deviation by the same
factor, so the standard scores do not move. Dividing a vector by its length removes the factor.

*Figure:* the left panel of the figure under Theorem 6, where all three draw flat lines.

> **Key takeaway.** Theorems 2, 3, 7 and 8 apply to all the common normalisations, not only to RMSNorm.

### A step from longer weights is a smaller step

```lean
theorem a_step_from_scaled_weights_is_the_scaled_step_with_the_rate_divided_by_the_scale_squared
    {loss : Weights → ℝ}
    (loss_is_scale_invariant : IS_SCALE_INVARIANT loss)
    {weights gradient : Weights}
    (loss_has_gradient : HasFDerivAt loss (innerSL ℝ gradient) weights)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (rate : ℝ) :
    let scaled_gradient := scale⁻¹ • gradient
    HasFDerivAt loss (innerSL ℝ scaled_gradient) (scale • weights) ∧
      scale • weights - rate • scaled_gradient
        = scale • (weights - (rate / scale ^ 2) • gradient) := by
```

*Read aloud:* a step of size `rate` from `scale × weights` lands at `scale` times where a step
of size `rate / scale²` from `weights` lands.

*Why it is true.* The gradient at the longer weights is divided by `scale` (Theorem 3), and a step of
that size, counted in units of weights `scale` times longer, is smaller again by `scale`.

*Figure:* the middle panel of the figure of Section 2 is one case: weights ten times longer, the line turns a hundred times less.

> **Key takeaway.** For a scale invariant layer, the effective learning rate is the rate divided by the squared length.

## 4. The weights only get longer

### Theorem 7. A step at right angles adds its own square

*In plain words:* take a step at right angles to the weights. The new squared length is the old
one plus the squared length of the step.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem step_at_right_angles_lengthens_the_weights
    {weights gradient : Weights}
    (gradient_is_at_right_angles : inner ℝ gradient weights = 0)
    (learning_rate : ℝ) :
    let weights_after_step  := weights - learning_rate • gradient  -- one step of gradient descent
    let step_length_squared := learning_rate ^ 2 * ‖gradient‖ ^ 2
    ‖weights_after_step‖ ^ 2 = ‖weights‖ ^ 2 + step_length_squared := by  -- Pythagoras: the step is at right angles
```

*Read aloud:* after the step, squared length equals old squared length plus learning rate squared
times squared gradient.

*Why it is true.* Pythagoras: the step is the other side of a right angle.

*Figure:* the left panel of the figure under Theorem 8, where the running sum of squared steps lies on the growth.

> **Key takeaway.** The growth of a normalised layer is a record of the steps it has taken.

### Theorem 8. Gradient descent never shortens them

**Rests on 1 theorem of the repository:** `step_at_right_angles_lengthens_the_weights`.

```lean
theorem gradient_descent_never_shortens_the_weights
    {weights gradient : Weights}
    (gradient_is_at_right_angles : inner ℝ gradient weights = 0)
    (learning_rate : ℝ) :
    let weights_after_step := weights - learning_rate • gradient
    ‖weights‖ ≤ ‖weights_after_step‖ := by
```

*Read aloud:* the length before the step is at most the length after it.

*Why it is true.* The squared length grew by a square, and a square is not negative.

Both theorems are about one **plain** gradient step, with no momentum, no Adam and no weight
decay.

![Three panels. Left: the change of the squared length of an RMSNorm layer's weights over 300 gradient steps, rising to 0.001, with the running sum of squared steps lying on it. Middle: the same layer without normalisation; its squared length first falls by 0.12 and ends 0.7 higher, far from the sum of squared steps. Right: the length of the normalised layer for four learning rates, all never falling; at rate 10 it jumps from 10.5 to 12 and later to 13.3.](weights-never-get-shorter.png)

**Measured:** over 300 steps at learning rate 0.1, the growth of the squared length matched the
squared step to a relative `3e-7` at every step. Without normalisation it was off by a factor of
up to 220, and the weights got shorter.

One check **failed** as first designed. At learning rate 10 the read-out layer, which is not
normalised, diverged, and the numbers became not-a-number. With the read-out held fixed (a
design written before the rerun), the length never fell at rates 0.01, 0.1, 1 and 10. The right
panel is that rerun.

> **Key takeaway.** Under plain gradient descent, a normalised layer's weights can only grow.

## 5. In a linear model, a rescaling is a change of step size

Theorem 7 says the weights grow. What does growth do to the step? For a **linear** model the
answer is a theorem: writing the same model with weights `scale` times larger is the same as
dividing the learning rate by `scale²`.

### Theorem 9. Rescaling is a change of step size

**Rests on 2 theorems of the repository:** `rescaled_model_has_same_error`, `adjoint_of_rescaled_model`.

```lean
theorem rescaling_is_a_change_of_step_size
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let rescaled_step :=
      TAKE_GRADIENT_STEP (RESCALE scale predict) labels learning_rate
        (scale • weights)
    let original_step :=
      scale • TAKE_GRADIENT_STEP predict labels (learning_rate / scale ^ 2)
        weights
    rescaled_step = original_step := by
```

*Read aloud:* one step of the rescaled model is one step of the old model with learning rate over
`scale²`, then rescaled.

*Why it is true.* The rescaled model divides its weights by `scale`, so its gradient is divided by
`scale`; and a move of the new weights counts for `1 / scale` of itself in the old ones.

This is **not** a theorem about normalised layers: it is about a linear model and squared error.
It shows the same `1 / scale²` as the hand example of Section 2.

![A scatter plot: one step of the rescaled model against one step of the old model with a smaller rate, then rescaled. With the rate divided by the scale squared all blue dots lie on the diagonal; with the rate divided by the scale only, grey dots leave it.](rescaling-is-a-step-size.png)

**Measured:** on 100 random linear models the two steps agreed to `8e-16`. The control, the rate
divided by `scale` and not `scale²`, was off by a median of 8%.

> **Key takeaway.** Larger weights for the same function means a smaller effective step, by the square.

## 6. What weight decay does to a normalised layer

The size of the weights of a normalised layer does not change the line. So weight decay on them
does not limit the slope of the line. What it changes is **how far the layer turns per step**
(**recollected**: van Laarhoven 2017; Hoffer and others 2018
[@vanlaarhoven2017l2; @hoffer2018norm]).

Write `r` for the length of the weights, `η` for the learning rate, `λ` for the decay and `g1`
for the length of the gradient at length one. By Theorem 3 the gradient at length `r` has length
`g1 / r` (**proved**). Two theorems then give the step and the length it settles at.

### Theorem 10. A step with weight decay

*In plain words:* shrink the weights, then step at right angles to them. The new squared length is
the shrunk squared length plus the squared step.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem decay_step_at_right_angles_has_this_length
    {weights gradient : Weights}
    (gradient_is_at_right_angles : inner ℝ gradient weights = 0)
    (learning_rate decay : ℝ) :
    let weights_after_step :=
      (1 - learning_rate * decay) • weights - learning_rate • gradient
    ‖weights_after_step‖ ^ 2
      = (1 - learning_rate * decay) ^ 2 * ‖weights‖ ^ 2
        + learning_rate ^ 2 * ‖gradient‖ ^ 2 := by
```

*Read aloud:* after a step with decay, the squared length is `(1 - ηλ)²` times the old squared
length, plus `η²` times the squared gradient.

*Why it is true.* The shrunk weights still point the same way, so the gradient is still at right
angles to them. Then it is Pythagoras. That the gradient is at right angles is Theorem 2.

So a step of plain SGD with decay gives `new_length² = (1 - ηλ)² r² + η² g1² / r²`.

*Figure:* the left panel of the figure under Theorem 11.

> **Key takeaway.** Decay takes length away and the sideways step puts some back.

### Theorem 11. Where the length settles

*In plain words:* if one step leaves the length as it was, the length is fixed by the learning
rate, the decay and the gradient at length one.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem length_where_decay_and_the_sideways_step_balance
    {length gradient_at_unit_length learning_rate decay : ℝ}
    (length_pos : 0 < length)
    (decay_is_small : 0 < learning_rate * decay ∧ learning_rate * decay < 2)
    (length_is_unchanged :
      length ^ 2
        = (1 - learning_rate * decay) ^ 2 * length ^ 2
          + learning_rate ^ 2 * (gradient_at_unit_length / length) ^ 2) :
    let shrink_per_step := learning_rate * decay * (2 - learning_rate * decay)
    length ^ 4
      = learning_rate ^ 2 * gradient_at_unit_length ^ 2 / shrink_per_step := by
```

*Read aloud:* if the squared length is unchanged by the step, with the gradient taken as `g1 / r`,
then `r⁴ = η² g1² / (ηλ (2 - ηλ))`.

*Why it is true.* Multiply the equation by `r²`, move the `r⁴` terms to one side, and divide by
`1 - (1 - ηλ)² = ηλ (2 - ηλ)`, which is positive for `0 < ηλ < 2`.

The theorem is about a length that does **not change in one step**. It does not say that training
reaches that length (**measured** below), and it takes `g1` as the same number before and after.

![Left: the squared length after a step with decay against the shrunk squared length plus the squared step, 1000 random cases. With the gradient at right angles every point is on the diagonal; without, the points scatter. Right: the length of a two-weight vector over 20000 steps with decay, from three starting lengths and for three settings. Each group of three curves ends on one pale line, the length given by the formula.](decay-step-and-the-settled-length.png)

**Measured:** the two sides of Theorem 10 agreed to `4e-16` on 1000 random cases; with a gradient
not at right angles the median gap was 0.15. For Theorem 11, the length found by bisection on the
unchanged-length equation matched the formula (fourth powers, relative) to `4e-15` in 1000 cases,
and so did 20000 real vector steps from three starting lengths (`3e-15`). The control, the
small-product approximation `2 ηλ` in place of `ηλ (2 - ηλ)`, was off by a median of 1.06.

> **Key takeaway.** Decay does not shrink a normalised layer for ever: it sets the length at which shrinking and the sideways step balance.

### The angle per step

At that length, the angle turned in one step is
`atan( sqrt(ηλ (2 - ηλ)) / (1 - ηλ) )`, which for small `ηλ` is about `sqrt(2 ηλ)`
(**argued**: the sideways step `η g1 / r` over the shrunk length `(1 - ηλ) r`; the angle is not in
Lean).

The gradient's size has dropped out. **At rest, the angle per step depends only on the product
`ηλ`.** Doubling the learning rate and halving the decay leaves it where it was. The assumptions
are: plain SGD, one normalised layer, and a `|g1|` that changes slowly. Momentum, Adam and a
learning rate schedule are not covered.

![Two panels over 6000 steps of training with weight decay. Left: the degrees the layer turns per step on a log scale. The three runs with learning rate times decay equal to 0.001 all settle on one line near 2.56 degrees, the three with 0.004 on another near 5.1 degrees, and the run without decay stays near 0.26 degrees. Right: the length of the weights; runs with decay fall to different lengths, between 1.3 and 2.8, and the run without decay rises slowly from 8.6 to 9.2.](weight-decay-sets-the-turn-per-step.png)

**Measured** (32 units, RMSNorm, noisy data, batches of 16, one seed, 6000 steps; six settings).
The angles over the last 1000 steps were 0.995 to 1.001 of the formula: about 2.55 degrees for
all three settings with `ηλ = 0.001`, and 5.12 degrees for all three with `ηλ = 0.004`, although
the settled lengths differed by a factor of two. Within a group the angles differed by at most
0.5%; between the groups they differed by a factor of 2.00.

The first run of this experiment **failed** (ratios 0.26 to 1.01): at learning rates 0.2 and 0.4
the read-out, which is not normalised, diverged. The numbers above are the rerun with the read-out
given its own learning rate of 0.02, written down before it was run. The three settings that did
not diverge had already matched in the first run.

**Without decay** the weights grow and the angle should fall. The prediction that it would at
least halve over 6000 steps **failed**: it fell only from 0.31 to 0.26 degrees, because the layer
started long (8.6) and grew slowly, to 9.2.

### Adam turns differently

Adam divides each gradient by its own running size, so its step does not shrink when the gradient
does (the first step is the sign of the gradient, **proved**: `adam_step_is_the_sign_of_the_gradient`
in the chapter [Adam and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md)).

![Left: degrees turned by the first step against the factor the weights are multiplied by, on log scales. Gradient descent falls as one over the length squared, Adam as one over the length, each on its dashed reference line. Right: the length of an RMSNorm layer's weights over 300 Adam steps, rising to 42.45 and then falling to 41.55.](adam-turns-differently.png)

**Measured:** with the weights ten times longer, the first step turned 0.010 times as far under
gradient descent and 0.100 times as far under Adam. And Adam **shortened** the normalised layer on
229 of 300 steps: Theorem 8 is not about Adam. Whether the `ηλ` rule holds for AdamW
(decoupled weight decay [@loshchilov2019decoupled]) was not tested (**open**).

> **Key takeaway.** For plain SGD with decay, turn learning rate times decay, not either one alone.

## 7. Pre-norm and post-norm

Where the normalisation sits in a residual block matters.

- **Pre-norm**: the branch reads the normalised stream, and its output is added to the stream as
  it was.
- **Post-norm**: the sum of stream and branch is normalised.

### Theorem 12. Pre-norm leaves the skip path alone

**Rests on 2 theorems of the repository:** `rms_norm_forgets_the_scale`, `scaling_a_vector_scales_its_root_mean_square`.

```lean
theorem pre_norm_leaves_the_skip_path_alone
    (branch : NormBranch Entries)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (stream : EntryVector Entries) :
    let scaled_block   := APPLY_PRE_NORM_BLOCK branch (scale • stream)
    let carried_scale  := scale • stream + branch (NORMALIZE_BY_RMS stream)
    scaled_block = carried_scale := by
```

*Read aloud:* scaling the stream scales the skip path, and the branch adds what it added before.

*Why it is true.* The branch reads the normalised stream, which does not change.

*Figure:* the two panels under Theorem 14.

> **Key takeaway.** In a pre-norm block the incoming stream reaches the output as it was.

### Theorem 13. What a pre-norm branch adds ignores the size of the stream

**Rests on 3 theorems of the repository:** `pre_norm_leaves_the_skip_path_alone`, `rms_norm_forgets_the_scale`, `scaling_a_vector_scales_its_root_mean_square`.

```lean
theorem pre_norm_branch_ignores_the_stream_size
    (branch : NormBranch Entries)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (stream : EntryVector Entries) :
    let added_to_scaled := APPLY_PRE_NORM_BLOCK branch (scale • stream)
      - scale • stream
    let added           := APPLY_PRE_NORM_BLOCK branch stream - stream
    added_to_scaled = added := by
```

*Read aloud:* block of the scaled stream minus the scaled stream equals block of the stream minus
the stream.

*Why it is true.* Subtract the skip path from Theorem 12.

*Figure:* the flat line in the left panel of the figure under Theorem 14.

> **Key takeaway.** A pre-norm branch cannot tell a large stream from a small one.

### Theorem 14. Post-norm resets the size at every block

**Rests on 2 theorems of the repository:** `root_mean_square_after_rms_norm_equals_one`, `scaling_a_vector_scales_its_root_mean_square`.

```lean
theorem post_norm_resets_the_size
    [Nonempty Entries]
    (branch : NormBranch Entries)
    {stream : EntryVector Entries}
    (sum_ne_zero : stream + branch stream ≠ 0) :
    let block_rms := GET_ROOT_MEAN_SQUARE (APPLY_POST_NORM_BLOCK branch stream)
    block_rms = 1 := by
```

*Read aloud:* if stream plus branch is not zero, the block's output has root mean square one.

*Why it is true.* The last thing the block does is an RMSNorm (Theorem 6). So the skip path is
rescaled at every block, and there is no untouched path from input to output.

![Two panels against the factor the input stream is multiplied by. Left: the size of what the block adds to its input. Pre-norm is a flat line; post-norm changes and grows with the factor. Right: the root mean square of the output. Post-norm is flat at 1; pre-norm grows with the factor.](pre-norm-and-post-norm.png)

**Measured** (1000 random streams, scales 0.01 to 100, a `tanh` branch): the two sides of
Theorems 12 and 13 agreed to `3e-14`, against a median change of 3.8 in what a post-norm block
adds. After post-norm the root mean square was one to `2e-16`; after pre-norm the median gap from
one was 0.45.

The usual reason given for why pre-norm transformers train more easily at depth is this untouched
path (**recollected**: Xiong and others 2020 [@xiong2020layer]). How fast either one trains is not
shown here.

> **Key takeaway.** Pre-norm keeps a path the normalisation never touches; post-norm does not.

## 8. Two layers in a row: rescaling one against the next

Take the smallest network with depth: two weights multiplied, `a·b`. Doubling `a` and halving `b`
leaves the product alone.

### Theorem 15. One step barely changes the imbalance

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem balance_after_step
    (first_weight second_weight label learning_rate : ℝ) :
    let error := GET_PRODUCT_ERROR first_weight second_weight label
    let first_weight_after :=
      TAKE_STEP_ON_FIRST_WEIGHT first_weight second_weight label learning_rate
    let second_weight_after :=
      TAKE_STEP_ON_SECOND_WEIGHT first_weight second_weight label learning_rate
    let imbalance_before := first_weight ^ 2 - second_weight ^ 2  -- zero when the two layers have the same size
    let imbalance_after  := first_weight_after ^ 2 - second_weight_after ^ 2
    let shrink_factor    := 1 - learning_rate ^ 2 * error ^ 2  -- no first power of `learning_rate`: a small step barely moves it
    imbalance_after = imbalance_before * shrink_factor := by
```

*Read aloud:* one gradient step multiplies `a² - b²` by `1 - learning_rate² × error²`.

*Why it is true.* Write out the two steps and subtract the squares. The terms in the first power
of the learning rate cancel.

*Figure:* the left panel of the figure under Theorem 17, the curve without decay.

> **Key takeaway.** The imbalance changes only at second order in the learning rate.

### Theorem 16. Equal layers stay equal

**Rests on 1 theorem of the repository:** `balance_after_step`.

```lean
theorem balanced_stays_balanced
    (first_weight second_weight label learning_rate : ℝ)
    (layers_are_balanced : first_weight ^ 2 = second_weight ^ 2) :
    let first_weight_after :=
      TAKE_STEP_ON_FIRST_WEIGHT first_weight second_weight label learning_rate
    let second_weight_after :=
      TAKE_STEP_ON_SECOND_WEIGHT first_weight second_weight label learning_rate
    first_weight_after ^ 2 = second_weight_after ^ 2 := by
```

*Read aloud:* if the squares are equal before the step, they are equal after it.

*Why it is true.* The imbalance is zero, and a factor times zero is zero.

*Figure:* the flat line at zero in the right panel of the figure under Theorem 17.

> **Key takeaway.** Balance, once there, is never lost under plain gradient descent in this model.

### Theorem 17. Equal layers carry the same share of the slope

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem balanced_layers_have_the_same_size
    {first_weight second_weight : ℝ}
    (layers_are_balanced : first_weight ^ 2 = second_weight ^ 2) :
    let first_size  := |first_weight|
    let second_size := |second_weight|
    first_size = second_size :=
```

*Read aloud:* equal squares mean equal sizes.

*Why it is true.* A square root.

![Two panels over 200 gradient steps. Left: the imbalance a squared minus b squared from a equal 3 and b equal 1. Without decay it stays just under 8; with decay 0.1 it falls towards zero. Right: the difference in size. From equal weights it stays at zero; from 3 and 1 it stays near 2.2; from 3 and 1 with decay it falls towards zero.](layers-stay-balanced.png)

**Measured:** the formula of Theorem 15 held to `1.5e-15` in 1000 random cases. From 0.7 and 0.7
(either sign) the two sizes never differed; from 3 and 1 they still differed by 2.2 after 200
steps. With weight decay 0.1 the formula of Theorem 15 is wrong (median gap 0.031): decay needs
its own factor, Theorem 18.

This is the conservation law behind the theory of deep linear networks (**recollected**: Saxe,
McClelland and Ganguli; Arora, Cohen and Hazan 2018
[@saxe2014exact; @arora2018optimization]). That it spreads the slope evenly over the layers of a
real network is **argued**.

> **Key takeaway.** Training keeps whatever balance the layers start with.

### Theorem 18. Decay changes the factor, and pulls the layers together

*In plain words:* with weight decay, one step still multiplies `a² - b²` by a single factor, now
`(1 - learning_rate × decay)² - learning_rate² × error²`.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem decay_pulls_two_layers_into_balance
    (first_weight second_weight error learning_rate decay : ℝ) :
    let new_first  :=
      (1 - learning_rate * decay) * first_weight
        - learning_rate * error * second_weight
    let new_second :=
      (1 - learning_rate * decay) * second_weight
        - learning_rate * error * first_weight
    let imbalance_after  := new_first ^ 2 - new_second ^ 2
    let imbalance_before := first_weight ^ 2 - second_weight ^ 2
    let factor :=
      (1 - learning_rate * decay) ^ 2 - learning_rate ^ 2 * error ^ 2
    imbalance_after = factor * imbalance_before := by
```

*Read aloud:* the imbalance after a step with decay is that factor times the imbalance before.

*Why it is true.* Write out the two steps and subtract the squares; the cross terms cancel.

The imbalance shrinks when the factor is between -1 and 1. A second theorem says when that is
sure: a decay step `learning_rate × decay` above zero and at most one, and an error step
`learning_rate × error` below one in size.

```lean
theorem imbalance_factor_is_below_one_in_size_for_small_steps
    {learning_rate decay error : ℝ}
    (decay_step_pos : 0 < learning_rate * decay)
    (decay_step_le_one : learning_rate * decay ≤ 1)
    (error_step_is_small : |learning_rate * error| < 1) :
    let factor :=
      (1 - learning_rate * decay) ^ 2 - learning_rate ^ 2 * error ^ 2
    |factor| < 1 := by
```

*Read aloud:* for small steps the factor is strictly between minus one and one.

*Why it is true.* The first square is at least zero and below one, and the second is at least
zero and below one; a difference of two such numbers is between minus one and one.

So with small steps the imbalance shrinks at every step (**proved**, the two theorems together),
and decay removes an imbalance that plain training keeps. For small steps the factor is just under
1, by about `2 × learning_rate × decay`. With large steps this can fail: outside the conditions
the first theorem still gives the factor, and nothing here bounds its size.

![The imbalance after one step with decay against a factor times the imbalance before, 1000 random cases. With the factor that includes decay every point is on the diagonal; with the factor without decay the points scatter.](decay-pulls-two-layers-into-balance.png)

**Measured:** the two sides agreed to `3e-15` on 1000 random cases (random weights, error, rate
and decay). The control, the factor without decay, was off by a median of 0.23.

> **Key takeaway.** With small steps, weight decay evens out two layers that plain training would leave unequal.

## 9. Relabelling the hidden units

Shuffle the units of a hidden layer, taking each unit's incoming and outgoing weights along with
it.

### Theorem 19. The function is the same

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem shuffling_hidden_units_gives_the_same_function
    (activation : RealFunction)
    (read_input : InputReaders HiddenUnits Inputs)
    (output_weights : HiddenUnits → ℝ)
    (shuffle : Shuffle HiddenUnits) :
    let shuffled_network :=
      EVALUATE_ONE_HIDDEN_LAYER activation
        (read_input ∘ shuffle) (output_weights ∘ shuffle)  -- both reordered the same way: each unit keeps its own output weight
    let original_network :=
      EVALUATE_ONE_HIDDEN_LAYER activation read_input output_weights
    shuffled_network = original_network := by
```

*Read aloud:* a network with its units reordered is the same function of the input.

*Why it is true.* A sum does not depend on the order of its terms.

So every fit comes in as many copies as there are ways to shuffle the units. Two trained networks
may sit far apart in weight space only because their units are numbered differently. The travel
that matters is to the nearest copy (**argued**).

![The squared error along the straight line in weight space from a trained network to a copy of it, on a log scale. To a shuffled copy, which draws the same function, the error rises from 0.00014 to about 4 in the middle. To an unshuffled copy it is flat.](shuffled-units-do-not-average.png)

**Measured:** over 100 shuffles the output moved by at most `3e-15`; shuffling only the incoming
weights moved it by a median of 9.9. A trained network of 32 units and a shuffled copy of it (a
weight distance of 17.5 apart, the same function) each had squared error 0.00014. Their average
had 3.8.

The conjecture that two independently trained networks have no hill between them once their units
are matched up (**recollected**: Entezari and others; Ainsworth and others
[@entezari2022role; @ainsworth2023git]) is about that nearest copy. It is **open**, and listed in
[the wishlist](../../what-is-not-here/wishlist/README.md).

> **Key takeaway.** Before you average or compare two checkpoints unit by unit, match the units.

## 10. What to do with it

1. **Do not read the size of a normalised layer's weights as slope or complexity.** The output
   does not change with it (**proved** for RMSNorm, and without `eps` for layer norm, batch norm and
   weight normalisation).
2. **With plain SGD, tune learning rate times weight decay for those layers.** At rest it alone
   sets the angle per step, about `sqrt(2 × learning_rate × decay)` radians. The resting length
   behind it is **proved** (Theorem 11); the angle is **argued** and **measured** on one layer,
   one seed. To turn twice as far per step, multiply the product by
   four.
3. **Log two numbers per normalised layer:** the length of its weights and the angle between the
   weights before and after a step. A growing length with a falling angle is a learning rate that
   is decaying by itself: longer weights have a smaller gradient (**proved**, Theorem 3), and so
   turn less (**argued**).
4. **Without decay, expect the length to only grow** under plain gradient descent (**proved**), so
   the same learning rate turns the layer less over time (**argued**; in the measured run the fall
   was slow).
5. **Under Adam, do not carry rule 2 over.** The turn scales as one over the length, not one over
   the length squared, and the length can fall (**measured**).
6. **Keep `eps` small against the layer's output.** For weights near zero the symmetry breaks
   (**measured**).
7. **If you rescale the weights of a trained batch-norm network by hand,** recompute the running
   statistics: at test time they are fixed numbers and do not rescale with the weights
   (**argued**, not measured).
8. **Match hidden units before averaging two checkpoints** (**proved** that shuffling keeps the
   function; **measured** that averaging a shuffled copy ruins it). Matching methods themselves
   were not tested here.
9. **In a chain of two weights, weight decay evens out the sizes** when the steps are small
   (**proved** factor, Theorem 18). Carrying this to real layers is **argued**.

## 11. How this meets the squiggly line

The theorem ties nearness to slope, and slope is a property of the line. Travel is a property of
the weights. Symmetries are the gap between the two. Each result above says how training behaves
in that gap: it does not move along a symmetry (Theorems 1 and 2), it drifts outward across it
(Theorems 7 and 8) until decay holds it (Theorem 11), or it holds a balance fixed (Theorem 16).

Without normalisation, the slope of a layer is at most the size of its weights (the chapter
[Network slope](../../connection-to-the-shape-of-a-network/network-slope/README.md)). With
it, the weights can be any size and draw the same line. So "small weights, gentle line" no longer
holds for these layers.

## What is not shown

- **Normalisation with `eps` and running statistics.** The invariance of layer norm and batch
  norm is proved without `eps`, for the batch in hand. What batch statistics do beyond that is
  **open** ([the wishlist](../../what-is-not-here/wishlist/README.md), item 21).
- **The angle per step and the `ηλ` rule.** The resting length is proved (Theorem 11). That
  training reaches it, and the angle formula, are **argued** and **measured**.
- **Momentum, Adam, schedules and many layers at once** for the `ηλ` rule: **open**.
- **Pre-norm trains faster than post-norm:** **recollected**, not tested.
- **More than two layers, and matrices.** The balance laws are proved for two numbers.
- **No hill after matching units.** **Open**.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Run it yourself

[`symmetries_of_the_weights.ipynb`](symmetries_of_the_weights.ipynb) runs every check and draws
every figure on a CPU in a few minutes, with one seed. From the repository root:

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/symmetries_of_the_weights.ipynb
```

The numbers are saved in [`symmetries_results.json`](symmetries_results.json). The predictions
that failed (C5 as first designed, H1, H2, H3 in the first run, and H3b) are printed as `FAIL`.
Some passes are true by construction and are not evidence: the root mean square of one after
dividing by the root mean square (C3 and the post-norm output of C8), the exact zero gap from
equal starts (C10), and the control of H7, where averaging a network with itself gives the network.

## Check yourself

1. Weights `(6, 8)` take a step of learning rate 0.2 along `(8, -6)`, at right angles to them.
   What is their length afterwards?
2. A normalised layer's weights are doubled, with the function unchanged. By what factor does the
   angle of one plain gradient step change? Of one Adam step, roughly?
3. You train with learning rate 0.1 and decay 0.0005 on a normalised layer, plain SGD. About what
   angle per step do you expect once it has settled?
4. You raise the learning rate to 0.4 and keep the angle. What decay?
5. A scale invariant loss has a gradient of length 0.6 at some weights of length 2. What is its
   length at the same weights multiplied by 3?
6. Weights of length 2 take a step with `learning_rate × decay = 0.1`, along a gradient step of
   length 0.3 at right angles to them. What is the new squared length?
7. With learning rate 0.1, decay 0.1 and gradient 1 at length one, at what length does the layer
   settle?
8. In the two-weight model take weights 3 and 1, error 0.5, learning rate 0.1, decay 1. What is
   the imbalance after one step?

**Answers.** (1) By Theorem 7 the squared length grows by `0.2² × 10² = 4`, from 100 to 104, so
the length is about 10.2. (2) A quarter for gradient descent; a half for Adam (**measured** at
ten times: a hundredth and a tenth). (3) `ηλ = 0.00005`, so about `sqrt(0.0001) = 0.01` radians,
0.57 degrees (**argued**). (4) `0.0005 / 4 = 0.000125`, keeping the product. (5) `0.6 / 3 = 0.2`
(Theorem 3). (6) `0.9² × 4 + 0.3² = 3.33` (Theorem 10). (7) `ηλ = 0.01`, so
`r⁴ = 0.01 / (0.01 × 1.99) = 0.5025` and `r` is about 0.84 (Theorem 11). (8) The factor is
`0.9² - 0.05² = 0.8075`, times 8 is 6.46 (Theorem 18).

## Key takeaways

- **Theorem 1.** Behind an RMSNorm the gradient is at right angles to the weights.
- **Theorem 2.** The same for any loss that ignores the scale of the weights.
- **Theorem 3.** Weights `scale` times longer have a gradient `scale` times shorter.
- **Theorems 4 to 6.** RMSNorm forgets the scale, so the loss does, and its output has root mean square one.
- **Theorems 7 and 8.** A plain gradient step adds its own square to the squared length; the length never falls.
- **Theorem 9.** In a linear model, weights `scale` times larger means a learning rate `scale²` times smaller.
- **Theorems 10 and 11.** With decay, a step has a known length, and the length settles where `r⁴ = η² g1² / (ηλ (2 - ηλ))`.
- **The turn per step** at that length depends only on `ηλ` (**argued**, **measured**).
- **Theorems 12 to 14.** Pre-norm leaves the skip path alone; post-norm resets the size at every block.
- **Theorems 15 to 17.** Two layers keep their balance under gradient descent.
- **Theorem 18.** With decay the imbalance is multiplied by `(1 - ηλ)² - η² error²`.
- **Theorem 19.** Shuffled hidden units draw the same function.

## Our contributions

The symmetries and their effects are known; a prediction that failed, one set of measurements and the Lean proofs are what this page adds.

- **Negative result.** Without weight decay, the angle turned per step by a normalised layer was predicted to at least halve over 6000 steps. It fell only from 0.31 to 0.26 degrees, one seed. **failed**.
- **New measurement.** With plain gradient descent and weight decay, the angle per step at rest matched the formula in the product of learning rate and decay to a ratio of 0.995 to 1.001, in the rerun written down after a first run that failed. Six settings, one seed. **measured**.
- **New proof in Lean.** The length at which weight decay and a step at right angles balance, and the factor by which decay multiplies the imbalance of two weights; the proofs checked by Lean (`length_where_decay_and_the_sideways_step_balance`, `decay_pulls_two_layers_into_balance`) were written for this book. **proved**.
- **Known.** Scale invariance of normalised layers and the effective learning rate under weight decay (van Laarhoven, 2017; Hoffer and others, 2018).
- **Known.** The balance laws of deep linear networks (Saxe and others, 2014 [@saxe2014exact]; Arora and others, 2018), the permutation symmetry of hidden units, and pre-norm against post-norm (Xiong and others, 2020).

## Bibliography

- [@ioffe2015batch]
- [@ba2016layer]
- [@vanlaarhoven2017l2]
- [@hoffer2018norm]
- [@loshchilov2019decoupled]
- [@xiong2020layer]
- [@saxe2014exact]
- [@arora2018optimization]
- [@entezari2022role]
- [@ainsworth2023git]
