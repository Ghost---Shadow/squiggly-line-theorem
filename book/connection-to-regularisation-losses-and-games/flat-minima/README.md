# Flat minima: flatter is farther

**Proofs:** [`Reparam.lean`](../symmetry/Reparam.lean), [`LayerRescaling.lean`](LayerRescaling.lean), [`ProductModel.lean`](../../connection-to-how-training-works/edge-of-stability/ProductModel.lean).
**Experiments:** [`flat_minima.ipynb`](flat_minima.ipynb), with the predictions written before the run in [`PREDICTIONS-flat-minima.md`](PREDICTIONS-flat-minima.md).
**In the repository:** the chapter [Symmetry: flat minima and normalisation](../symmetry/README.md) has the rescaling of a whole model; this page adds the rescaling of one layer against the next, and what a flat place is good for.

> There is an old belief that a network generalises well when training ends in a flat
> place, a wide valley of the loss. There is also a known objection: the same network can
> be written with rescaled parameters, and the valley is then as narrow or as wide as you
> like, with not one output changed.
>
> Both sides can be made exact. Rescaling all the parameters by `c` makes the loss
> flatter by `c²` and moves every fit `|c|` times farther away, so flat means far.
> Scaling one layer up and the next one down keeps the function too; it can make a fit as
> sharp as you like, and it cannot make it flatter than a floor that belongs to the
> function. What a flat place buys is a low cost for an error in the weights, and that
> cost survives rescaling only when the error is measured as a share of each weight.
> **Measured**: in a trained ReLU network, scaling one layer by 10 and the next by
> 1/10 changed no output and made the loss 56 times sharper, while the sharpness for
> shifts measured as a share of each weight did not move. Across twelve trained networks
> the sharpness followed the learning rate (rank correlation −0.97). One prediction
> **failed**: the flatter networks did not have the smaller gap. The rank correlation of
> sharpness with the gap was −0.73, in the other direction (one seed).

**How to read this page.** Section 1 is the idea in one picture. Section 2 fixes the
notation, with the standard names beside the book's words, and the models as pseudocode.
Section 3 is an example you can do by hand. Sections 4 to 8 are five theorems, the one with
the most other theorems under it first: flatter is farther, rescaling is a change of step
size, the two limits on scaling the layers, the ReLU that allows it, and what a flat
place buys. Section 9 is what trained networks do, and Section 10 is what to do with it.

**Prerequisites.** **You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md)
and [Symmetry: flat minima and normalisation](../symmetry/README.md). Sections 6 and 9 meet the page
[The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The chapter [Symmetry: flat minima and normalisation](../symmetry/README.md) is about changes to the
> parameters that leave the function alone. This page asks what such a change does to the
> flatness of the loss, and so how much a measured flatness can say about the function.

## 1. The idea in one picture

The belief is from Hochreiter and Schmidhuber ([@hochreiter1997flat]) and was revived for
large batches by Keskar and others ([@keskar2017large]): flat minima generalise, sharp
ones do not (both **recollected**). The objection is from Dinh and others
([@dinh2017sharp], **recollected**): in a ReLU network multiply one layer by `c` and
divide the next by `c`. The function is the same, and the minimum can be made as sharp as
you like.

The smallest model with two layers has two weights, and its output is their product,
`outer × inner`. Every pair of weights on the curve `outer × inner = 1` is the same
function. The sharpness of the loss at such a pair is `outer² + inner²`. It is 2 at the
balanced pair `(1, 1)`, 4.25 at `(2, 0.5)` and 16.06 at `(4, 0.25)`.

![Two panels. Left: the plane of the two weights with the curve outer times inner equals 1 and three points on it: (1, 1) with strength 2, (2, 0.5) with strength 4.25 and (4, 0.25) with strength 16.06. Right: the loss across the valley at each of the three points, three parabolas of the same lowest value, the one at (4, 0.25) the narrowest.](rescaling-diagram.png)

*The product model for the label 1, drawn from the formulas. Left: every point of the green curve is the same function. Right: the loss along the steepest direction at the three marked points, `strength / 2 × shift²`. The function is the same, and the loss curves 8 times more at `(4, 0.25)` than at `(1, 1)`. No point of the curve is flatter than the balanced one.*

## 2. Setting and notation

| The book's word | Standard name | Symbol here | Meaning |
|---|---|---|---|
| rescaling | reparametrisation | `c` | writing the same model with parameters `c` times as large |
| scaling the layers | layer-wise rescaling, a symmetry of ReLU networks | `outer / c`, `c × inner` | one layer up and the next down |
| sharpness | largest eigenvalue of the Hessian of the loss | | how fast the slope of the loss changes in its sharpest direction |
| strength | eigenvalue of the kernel; at a fit, the curvature of the loss along a direction | `λ` | in the product model `outer² + inner²` |
| travel | distance from the start to the nearest fit (minimum-norm solution) | | how far the weights have to go |
| cost of a shift | loss under weight noise; what sharpness-aware minimisation lowers | `λ / 2 × shift²` | what an error in the weights costs |
| relative sharpness | adaptive sharpness | largest eigenvalue of `D H D`, `D = diag(\|w\|)` | the sharpness for shifts that are a share of each weight |
| gap | generalisation gap | | the loss on new data minus the loss on the training data |

```python
def rescaled_model(model, c):                        # the same function of c * weights
    return lambda weights: model(weights / c)

def scale_the_layers(outer, inner, c):               # needs c > 0
    return outer / c, c * inner

def hidden_unit(outer, inner, x):
    return outer * torch.relu(inner * x)

def strength_of_the_product_model(outer, inner):
    return outer ** 2 + inner ** 2

def mean_cost_of_a_shift(strength, shift):           # Theorem 5
    return strength / 2 * shift ** 2

def relative_sharpness(hessian, weights):
    d = torch.diag(weights.abs())
    return torch.linalg.eigvalsh(d @ hessian @ d)[-1]
```

## 3. An example you can do by hand

- **A whole model.** One weight `θ`, the prediction is `3 × θ`, the label is 6, and the
  start is `θ = 0`. The fit is at `θ = 2`, so the travel is 2. The curvature of the loss
  is `3² = 9`. The error at the start is 6. Check: `9 × 2² = 36 = 6²`.
- **The same model rescaled by 10.** The prediction is `0.3 × θ'`. The curvature is
  `0.09`, a hundred times flatter. The fit is at `θ' = 20`, ten times farther. Check:
  `0.09 × 20² = 36`. And one step of gradient descent with the learning rate 1 on the
  rescaled model is one step with the learning rate 0.01 on the first one.
- **Two layers.** `outer = 2`, `inner = 0.5`: the output is 1 and the strength is
  `4 + 0.25 = 4.25`. With `c = 2` the weights are `(1, 1)`, the output is still 1 and
  the strength is 2. With `c = 0.25` the weights are `(8, 0.125)`, the output is still 1
  and the strength is `64 + 0.016 = 64.02`.
- **As sharp as you like.** To pass a strength of 1 000 from `(2, 0.5)`, take
  `c = √(1001 / 0.25) = 63.3`. Then `(c × inner)² = 1001`.
- **Not flatter than the floor.** Twice the output is 2, and no `c` gives a strength
  under 2. The balanced `c = 2` reaches it.
- **The cost of a shift.** With a curvature of 9, moving the weight by 0.1 up and down
  costs `9 / 2 × 0.1² = 0.045` on average. In the model rescaled by 10 the same shift of
  0.1 costs `0.09 / 2 × 0.01 = 0.00045`, and a shift of the same share of the weight,
  which is now 1.0, costs `0.09 / 2 × 1 = 0.045` again.

## 4. Theorem 1: flatter is farther

**In plain words.** Take a model that is linear in its weights and a number `c` that is
not zero. Write a new model whose parameters are `c` times the old ones and which divides
them by `c` before use. Then the error is the same, the loss curves `c²` times less in
every direction, and the nearest fit is `|c|` times as far from the start. Along one
direction of the labels of strength `λ`, `strength × travel² = error²`, and rescaling
does not touch the right side.

```lean
theorem flatter_is_farther
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (start_weights : Weights) :
    let rescaled_predict : LinearPredictor Weights Outputs :=
      RESCALE scale predict
    let linear_predict : LinearPredictor Weights Outputs := predict
    let error_is_kept :=
      GET_RESIDUAL rescaled_predict labels (scale • start_weights)
        = GET_RESIDUAL linear_predict labels start_weights
    let loss_is_flatter := ∀ move : Weights,
      ‖RESCALE scale predict move‖ ^ 2 = ‖predict move‖ ^ 2 / scale ^ 2
    let fit_is_farther :=
      GET_TRAVEL rescaled_predict labels (scale • start_weights)
        = |scale| * GET_TRAVEL linear_predict labels start_weights
    error_is_kept ∧ loss_is_flatter ∧ fit_is_farther := by
```

```lean
theorem strength_times_travel_squared_does_not_change
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {kernel_strength : ℝ}
    (kernel_strength_pos : 0 < kernel_strength)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel          := GET_TRAVEL linear_predict labels start_weights
    let residual_size   :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let strength_times_travel_sq := kernel_strength * travel ^ 2
    let error_sq                 := residual_size ^ 2
    strength_times_travel_sq = error_sq := by
```

The three parts are `rescaled_model_has_same_error`,
`rescaled_model_is_flatter_by_scale_squared` and
`rescaled_model_travels_farther_by_scale`; the kernel is weaker by `c²` too
(`rescaled_kernel_is_weaker_by_scale_squared`); the outputs are the same
(`rescaled_model_gives_same_outputs`). All **proved**.

**Why it is true.** The new model divides by `c`, so a move of the weights changes the
output `c` times less, and the square of that is the curvature. A fit of the old model at
`θ` is a fit of the new one at `c × θ`, so all distances are multiplied by `|c|`.

**What it means.** A valley can be made ten times flatter, and every fit then moves `√10`
times farther away. Flatness and distance are two readings of one number. Neither says
anything about the function before the units of the parameters are fixed.

![Against the scale c on log axes from 0.1 to 10: the measured sharpness falls on the line old over c squared, the measured distance to the nearest fit rises on the line old times c, and strength times travel squared for the sharpest direction stays level.](flatter-is-farther.png)

***Measured** by the section C7 of [`flat_minima.ipynb`](flat_minima.ipynb), a least-squares model with 40 examples and 8 features written with parameters `c` times as large. Blue: the sharpness, on `old / c²`. Orange: the distance from the start to the nearest fit, on `old × |c|`. Red: `strength × travel²` along the sharpest direction, which does not change. Green: the formulas. The largest relative gaps are 1e-16, 1e-16 and 3e-14.*

## 5. Theorem 2: rescaling is a change of step size

**In plain words.** One step of gradient descent on the rescaled model with the learning
rate `lr` is one step on the old model with the learning rate `lr / c²`.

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

**Why it is true.** The gradient of the new model is the old one divided by `c`, and the
new weights are `c` times the old ones, so in the old units the step is divided by `c²`.

**What it means.** Gradient descent is not blind to rescaling: the only thing rescaling
changes about training is how fast it goes. The product `lr × sharpness` is what stays
the same. That is why the largest stable learning rate is `2 / sharpness`
(`stable_exactly_below_two_over_strength`, **proved**), and why "which valley does
training find" depends on the units.

![Two panels of the loss against the step of gradient descent. Left: the rescaled model with the learning rate lr as markers on the line of the old model with lr over c squared; the two coincide while the loss falls. Right: the same two with the control, the old model with lr itself, which grows without limit on a log axis.](rescaling-is-a-step-size.png)

***Measured** by the section C7 of [`flat_minima.ipynb`](flat_minima.ipynb), with `c = 2` and `lr = 0.0492`, half the edge of the rescaled model. Left: fifty steps on the rescaled model with `lr` (blue markers) and on the old model with `lr / c²` (purple line) give the same losses, to 2e-16. Right: the control in grey. The old model with `lr` itself is at twice its edge and diverges, so the equality is not an accident of a small step.*

## 6. Theorem 3: scaling the layers can make a fit as sharp as you like, and no flatter than twice the output

**In plain words.** In the product model divide `outer` by `c` and multiply `inner` by
`c`. The output is the same and the strength becomes `outer² / c² + c² × inner²`. For
every bound there is a `c` that puts the strength above it. And for every `c` the
strength is at least `2 × |outer × inner|`, twice the size of the output.

```lean
theorem a_fit_can_be_made_as_sharp_as_you_like
    (outer : ℝ)
    {inner : ℝ}
    (inner_ne_zero : inner ≠ 0)
    (bound : ℝ) :
    ∃ scale : ℝ, 0 < scale ∧
      (outer / scale) * (scale * inner) = outer * inner ∧
      bound < GET_STRENGTH (outer / scale) (scale * inner) := by
```

```lean
theorem no_scaling_of_the_layers_is_flatter_than_twice_the_output
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (outer inner : ℝ) :
    2 * |outer * inner| ≤ GET_STRENGTH (outer / scale) (scale * inner) := by
```

The formula is `the_strength_after_scaling_the_layers`, and the balanced pair of weights
reaches the floor (`the_flattest_fit_is_the_balanced_one`, in
[`ProductModel.lean`](../../connection-to-how-training-works/edge-of-stability/ProductModel.lean)).
All **proved**.

**Why it is true.** For the first, take `c² = (bound + 1) / inner²`: the second term alone
is `bound + 1`. For the second, `(outer / c − c × inner)²` is not negative, and
multiplied out it is the strength minus twice the output.

**What it means.** This is the objection of [@dinh2017sharp] in the smallest model, with a
second half that the whole-model rescaling does not have. Sharp says nothing: any
function can be written sharply. Flat says something: the function sets a floor, and the
balanced way of writing it is the flattest. For deeper linear networks the flattest
minima are reported to be the balanced ones as well ([@mulayoff2020unique],
**recollected**). So a low sharpness is evidence about the function, and a high one is
evidence about the function or about how it was written.

![The strength against the scale c on log axes. Measured points lie on the curve outer squared over c squared plus c squared times inner squared, which has its lowest point at the balanced c of 1.37 on the dashed floor of twice the output, and rises without limit on both sides. Three squares mark the scales that pass the bounds 10, 1 000 and 1 000 000.](strength-against-the-scale.png)

***Measured** by the sections C2 to C4 of [`flat_minima.ipynb`](flat_minima.ipynb), for `outer = 1.5` and `inner = 0.8`. Blue: the strength after scaling the layers by `c`, from finite differences of the model. Green: the formula. Dashed: the floor `2 × |outer × inner| = 2.4`. Purple star: the balanced scale, which reaches the floor to 7e-16. Orange squares: the scales `√((bound + 1) / inner²)` for the bounds 10, 1 000 and 1 000 000; the strengths there are 11.1, 1 001 and 1 000 001. Of 10 000 random draws none is under the floor.*

## 7. Theorem 4: a ReLU lets one layer be scaled up and the next down

**In plain words.** A ReLU passes a positive scale through: `relu(c × x) = c × relu(x)`
for `c ≥ 0`. So a hidden unit `outer × relu(inner × input)` gives the same output with
`inner` multiplied by `c > 0` and `outer` divided by `c`.

```lean
theorem scaling_one_layer_up_and_the_next_down_keeps_the_output
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (outer inner input : ℝ) :
    let scaled_outer := outer / scale
    let scaled_inner := scale * inner
    GET_HIDDEN_UNIT_OUTPUT scaled_outer scaled_inner input
      = GET_HIDDEN_UNIT_OUTPUT outer inner input := by
```

It rests on `a_relu_passes_a_positive_scale_through` (**proved**).

**Why it is true.** The larger of `c × x` and zero is `c` times the larger of `x` and
zero, because multiplying by a number that is not negative keeps the order. The `c` comes
out of the ReLU and cancels against the `1 / c`.

**What it means.** This is the rescaling of part of the parameters that the note left
open. It needs `c` to be positive, and it needs an activation that passes a scale
through: a ReLU or a leaky ReLU does, a tanh does not. In a trained network with two hidden layers of 64
ReLU units (training loss 0.0006), multiplying the first layer by `c` and dividing the
second by `c` changed the outputs on 2 000 new inputs by at most 5.6e-16 of their
largest size. The sharpness went from 39.9 to 785 at `c = 0.1` (19.7 times) and to 2 220
at `c = 10` (55.6 times). The relative sharpness was 1.4744 at all five scales, to 15
digits (all three predicted: **held**, one seed).

![The output of one hidden unit against its input for the scales 0.1, 1 and 10: three lines that lie on top of each other, zero for negative inputs and falling for positive ones. A grey control line for the scale minus 1 is different: it is nonzero for negative inputs.](relu-passes-the-scale.png)

***Measured** by the section C1 of [`flat_minima.ipynb`](flat_minima.ipynb). One hidden unit with `outer = −1.38` and `inner = 2.77`, written with `outer / c` and `c × inner` for `c` of 0.1, 1 and 10 (drawn with different widths so that all three can be seen). They are the same function: over 10 000 random draws the largest relative gap is 4e-16. Grey: the control with `c = −1`, which is a different function; a negative scale changed the output in 9 977 of the 10 000 draws.*

![Against the scale c of the first layer on log axes, for five scales from 0.1 to 10: the sharpness of a trained network is lowest, about 40, at c of 1 and rises to about 800 at 0.1 and 2 200 at 10, while the relative sharpness is a level line at 1.47.](network-layer-rescaling.png)

***Measured** by the section P1 of [`flat_minima.ipynb`](flat_minima.ipynb), one trained network, one seed. Blue: the largest eigenvalue of the Hessian of the training loss after the first layer is multiplied by `c` and the second divided by `c`. Green: the relative sharpness, the largest eigenvalue of `D H D`. The function is the same at all five scales (the outputs change by at most 5.6e-16 of their largest size). The solver agrees with the exact Hessian to 2e-15.*

## 8. Theorem 5: a flat place is one where an error in the weights is cheap

**In plain words.** Along one direction let the loss be `strength / 2 × weight²`. Move the
weight by `shift` up and by `shift` down. On average the loss rises by
`strength / 2 × shift²`. If the shift is a fixed share of the weight, that cost does not
change when the model is rescaled.

```lean
theorem the_mean_cost_of_a_shift_of_the_weight_is_half_the_strength_times_the_shift_squared
    (strength weight shift : ℝ) :
    let loss_here := GET_LOSS_ALONG_A_DIRECTION strength weight
    let loss_shifted_up := GET_LOSS_ALONG_A_DIRECTION strength (weight + shift)
    let loss_shifted_down := GET_LOSS_ALONG_A_DIRECTION strength (weight - shift)
    (loss_shifted_up + loss_shifted_down) / 2 - loss_here = strength / 2 * shift ^ 2 := by
```

```lean
theorem the_cost_of_a_relative_shift_does_not_change_under_rescaling
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (strength weight share : ℝ) :
    let cost := strength / 2 * (share * weight) ^ 2
    let rescaled_strength := strength / scale ^ 2
    let rescaled_weight := scale * weight
    let rescaled_cost := rescaled_strength / 2 * (share * rescaled_weight) ^ 2
    rescaled_cost = cost := by
```

**Why it is true.** `(w + s)² + (w − s)²` is `2 w² + 2 s²`: the cross terms cancel. Under
rescaling the strength is divided by `c²` and a shift that is a share of the weight is
multiplied by `c`, so its square brings the `c²` back.

**What it means.** This is what a flat minimum is good for with the units fixed: noise in
the weights, a rounding of them, or a small change of the data that moves the best
weights costs little. Sharpness-aware minimisation looks for such places by lowering the
loss at the worst nearby weights ([@foret2021sharpness], **recollected**). Its radius is
in the units of the weights, so it has the problem of Theorem 1. Measuring the shift as
a share of each weight removes it; this is called adaptive sharpness
([@kwon2021asam], **recollected**), and here it is the relative sharpness. It does not
change under the rescaling of Theorem 1 or the scaling of the layers of Theorem 4
(**proved** for one direction, **measured** for a network in Section 7).

![Two panels on log axes. Left: the measured mean cost of a shift against the size of the shift for three directions of strengths 81.3, 32.4 and 19.2, each on its line strength over two times shift squared. Right: against the scale c, the cost of a shift of 1 percent of the weights is level, and the cost of a fixed shift of 0.01 falls as one over c squared.](cost-of-a-shift.png)

***Measured** by the sections C5 and C6 of [`flat_minima.ipynb`](flat_minima.ipynb), the least-squares model of C7. Left: the mean of the loss at the weights shifted up and down along a direction, minus the loss at the weights, for three of the eight directions (markers), on `strength / 2 × shift²` (green), to 2e-12. Right: the same model rescaled by `c`. Blue: a shift of 1% of the size of the weights costs the same at every `c`. Orange: a shift of the fixed size 0.01 costs `1 / c²` of what it did (green, dashed).*

## 9. What trained networks do

Large studies report that measures built on sharpness are among the better predictors of
the gap, and that many measures built on the size of the weights are not
([@jiang2020fantastic], **recollected**). Here is one small test.

Twelve ReLU networks of the same shape and the same start were trained by stochastic
gradient descent with the learning rates 0.02, 0.05, 0.1 and 0.2 and the batch sizes 16,
64 and 512, on 512 noisy examples (512 is all the data), each until its training loss
was under 0.03. All twelve got there. Their sharpness ranges from 8.3 to 44.4 and their
gap from 0.131 to 0.165.

| | predicted | measured |
|---|---|---|
| rank correlation of the sharpness with the gap | at least +0.3 | −0.73 |
| the same after scaling the layers of each network by its own random `c` | lower by at least 0.2 | −0.30 |
| rank correlation of the relative sharpness with the gap | at least +0.3 | −0.67, the same before and after the scaling |

The prediction **failed**: in this run the flatter networks had the larger gap. Two
things came out as the theorems say. The scaling of the layers changed no output and
moved the first correlation from −0.73 to −0.30, so a ranking by sharpness is not a
ranking of functions. And the relative sharpness gave the same ranking before and after.
What the run does not support is the belief itself. It is a weak test: the gaps of the
best and the worst network differ by 0.034, training stopped at a threshold above zero,
and there is one seed. It is reported as a failed prediction and not as a refutation of
the belief (**measured**).

![Three panels with one marker per network, the gap up and a log axis across. Left: the gap against the sharpness, falling, rank correlation minus 0.73. Middle: the gap against the sharpness after a random scaling of the layers, scattered, rank correlation minus 0.30. Right: the gap against the relative sharpness, falling, rank correlation minus 0.67. Marker shapes give the batch sizes 16, 64 and 512.](sharpness-and-the-gap.png)

***Measured** by the section P2 of [`flat_minima.ipynb`](flat_minima.ipynb), twelve networks, one seed. The gap is the loss on 2 000 new inputs minus the training loss. Left: against the sharpness. Middle: against the sharpness after each network's first layer is multiplied by its own `c` between 0.1 and 10 and its second divided by it; the functions and the gaps are the same, the horizontal positions are not. Right: against the relative sharpness, which that scaling does not change. The predicted sign was positive in the left and right panels, and both came out negative.*

What set the sharpness in that run was the learning rate. Over the twelve networks the
rank correlation of the learning rate with the final sharpness is −0.97 (predicted at
most −0.5: **held**). With all the data in each step the sharpness ended at 0.44, 0.99,
1.01 and 0.99 times `2 / lr` for the learning rates 0.02, 0.05, 0.1 and 0.2 (predicted
at most 1.05: **held**): the three larger rates sit at the edge, and the smallest had
not reached it when training stopped. With batches of 16 the sharpness is lower still:
40.2, 29.9, 16.5 and 8.3 against 44.4, 39.7, 20.2 and 9.9. So in this run a flat
minimum is what a large learning rate and small batches leave behind (**measured**, one
seed). The page [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) has the mechanism.

![The sharpness at the end of training against the learning rate on log axes, one line per batch size. The lines for batch sizes 64 and 512 lie on the dashed line two over the learning rate for learning rates 0.05 to 0.2 and below it at 0.02; the line for batch size 16 is lower everywhere.](learning-rate-and-sharpness.png)

***Measured** by the section P3 of [`flat_minima.ipynb`](flat_minima.ipynb), the twelve networks of the last figure. Green, dashed: `2 / learning rate`, the edge of stability. With all the data in each step (red) the sharpness ends on that line for the three larger learning rates. Smaller batches (blue, 16) end flatter at every learning rate.*

## 10. What to do with it

- **Do not compare two models by sharpness unless their weights are in the same units.**
  Rescaling changes the sharpness by `c²` and scaling the layers by any factor above one,
  with the function unchanged (**proved**). Different normalisation layers, weight decay
  or initial scales are different units. In a trained ReLU network, scaling the first layer by 10 and the second by 1/10 changed no output and multiplied the sharpness by 56 (**measured**).
- **Read a sharp minimum as no evidence and a flat one as some.** A function can be
  written as sharply as you like and no flatter than its floor (**proved** for the
  product model).
- **If you report a flatness, report one that rescaling cannot fake.** Use the sharpness
  for shifts that are a share of each weight, or `sharpness × size of the weights²`
  (**proved** invariant for one direction). The relative sharpness of that network was 1.4744 at all five scales (**measured**).
- **Balance the layers before measuring.** Among the ways of writing a function the
  balanced one is the flattest (**proved** for the product model), so the sharpness after
  balancing is a property of the function.
- **To get a flat place, raise the learning rate before reaching for a special
  optimiser.** A fit holds only where the sharpness is under `2 / lr` (**proved** for a
  model that is linear in its weights). Across twelve networks the final sharpness followed the learning rate with a rank correlation of −0.97 (**measured**, one seed). Do not expect a smaller gap from that alone: the prediction that the flatter networks would have the smaller gap **failed** in the same run.
- **Count the price.** A flatter way of writing the same function has weights that are
  farther from the start, and one step is then a smaller step (**proved**).

## How this meets the squiggly line

The squiggly line theorem measures steepness in data space: how fast the output changes
when the input changes. Rescaling the parameters leaves that alone, because it leaves the
function alone. This is the reason to measure there. A statement about the steepness of
the function is a statement about the model. A statement about the flatness of the loss
is partly a statement about how the parameters were written down. The floor of Theorem 3
is the part that is not: twice the size of the output, which the function fixes.

## What is not shown

- **Deep networks, exactly.** Theorem 4 is one hidden unit and Theorem 3 is two weights.
  For a network the scaling of the layers is **measured** in Section 7, and the floor of
  the sharpness over all ways of writing a deep network is not derived here. **Open.**
- **Whether flat valleys generalise once the units are fixed.** Section 9 is one small
  test, twelve networks and one seed. It is not an answer. **Open.**
- **Why a flat place should mean a small gap.** Theorem 5 says an error in the weights is
  cheap there. That a small change of the data moves the best weights only a little, and
  that this is the gap, is **argued** here and not proved.
- **Other symmetries.** Permuting the hidden units, and the scale freedom of weights that
  feed a normalisation, are in the chapter [Symmetry: flat minima and normalisation](../symmetry/README.md).

## Run it yourself

```bash
cd book/connection-to-regularisation-losses-and-games/flat-minima
python -m jupyter nbconvert --to notebook --execute --inplace flat_minima.ipynb
```

It runs in about a minute on a processor. The last cell of the notebook gives the command used here. The predictions were written first, in [`PREDICTIONS-flat-minima.md`](PREDICTIONS-flat-minima.md): seven checks of formulas, which all hold and each of which has a control that fails as it should, and three hypotheses, of which two held and one failed.

## Check yourself

1. A model is rescaled by `c = 4`. What happens to the curvature of its loss and to the
   distance to the nearest fit? *(The curvature is divided by 16; the distance is
   multiplied by 4.)*
2. Along a direction the strength is 25 and the error at the start is 10. How far is the
   nearest fit? *(`25 × travel² = 100`, so 2.)*
3. One step with the learning rate 0.5 on a model rescaled by 5 is a step with which
   learning rate on the old model? *(0.5 / 25 = 0.02.)*
4. `outer = 3`, `inner = 1 / 3`. What is the strength, what is the lowest strength any
   scaling of the layers can reach, and which `c` reaches it? *(9.11; twice the output,
   2; `c = 3`, which gives the weights (1, 1).)*
5. Why does the scaling of the layers need a positive `c`? *(A ReLU passes only a scale
   that is not negative through; a negative one changes which side is cut off.)*
6. The curvature along a direction is 8. What does a shift of 0.5 up and down cost on
   average? *(8 / 2 × 0.25 = 1.)*

## Key takeaways

- Rescaling a model by `c` keeps every output, divides the curvature of the loss by `c²`
  and multiplies the distance to the nearest fit by `|c|`; `strength × travel²` is the
  squared error and does not change (**proved**).
- One step on the rescaled model is a step with `lr / c²` on the old one (**proved**).
- Scaling one layer up and the next down keeps the function of a ReLU unit, can make the
  fit as sharp as you like, and cannot make it flatter than twice the output
  (**proved**).
- A flat place is one where a shift of the weights is cheap, `strength / 2 × shift²`, and
  only a shift measured as a share of the weight has a cost that rescaling does not
  change (**proved**).
- **Measured**, one seed: in a trained ReLU network scaling the layers by 10 changed no output and made the loss 56 times sharper, and the relative sharpness did not move; across twelve networks the sharpness followed the learning rate (rank correlation −0.97). The prediction that flatter networks have the smaller gap **failed** (rank correlation −0.73).

## Bibliography

- [@hochreiter1997flat]
- [@keskar2017large]
- [@dinh2017sharp]
- [@mulayoff2020unique]
- [@foret2021sharpness]
- [@kwon2021asam]
- [@jiang2020fantastic]
