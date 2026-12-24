# Flat minima: flatter is farther

**Proofs:** [`Reparam.lean`](../symmetry/Reparam.lean), [`LayerRescaling.lean`](LayerRescaling.lean), [`DeepFloor.lean`](DeepFloor.lean), [`PacBayes.lean`](PacBayes.lean), [`ProductModel.lean`](../../connection-to-how-training-works/edge-of-stability/ProductModel.lean).
**Experiments:** [`flat_minima.ipynb`](flat_minima.ipynb), with the predictions written before the run in [`PREDICTIONS-flat-minima.md`](PREDICTIONS-flat-minima.md) and, for the later checks, in [`PREDICTIONS-flat-minima-followup.md`](PREDICTIONS-flat-minima-followup.md).
**In the repository:** the chapter [Symmetry: flat minima and normalisation](../symmetry/README.md) has the rescaling of a whole model; this page adds the rescaling of one layer against the next, and what a flat place is good for.

> **Why it matters.** If flatness can be changed without changing the line, it cannot by itself explain
> how the line behaves.
>
> **Where it fits.** The full page behind [Symmetry: flat minima and
> normalisation](../symmetry/README.md). [Symmetries: changes to the weights that leave the line
> alone](../symmetries-of-the-weights/README.md) lists more such changes.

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
> sharpness with the gap was −0.73, in the other direction (one seed). In a repeat with five
> seeds, training to a loss near zero and starts of four sizes, it was +0.96 (**measured**),
> with the size of the start driving much of it.

**How to read this page.** Section 1 is the idea in one picture. Section 2 fixes the
notation, with the standard names beside the book's words, and the models as pseudocode.
Section 3 is an example you can do by hand. Sections 4 to 9 are six theorems, the one with
the most other theorems under it first: flatter is farther, rescaling is a change of step
size, the two limits on scaling the layers, the ReLU that allows it, what a flat place
buys, and a cost of an error that no scaling of the layers changes. Section 10 is what
trained networks do, and Section 11 is what to do with it.

**Prerequisites.** **You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md)
and [Symmetry: flat minima and normalisation](../symmetry/README.md). Sections 6 and 10 meet the page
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
function. The sharpness of the loss at such a pair is `outer² + inner²` (**proved**,
Section 9). It is 2 at the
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
- **A share of each layer.** `outer = 2`, `inner = 0.5`, target 1. Make each weight 10%
  larger: the output is `2.2 × 0.55 = 1.21` and the loss `0.21² / 2 = 0.02205`. At
  `(1, 1)` it is the same, `1.1 × 1.1 = 1.21`. Add 0.1 to each weight instead: at
  `(2, 0.5)` the loss is `(2.1 × 0.6 − 1)² / 2 = 0.0338`, and at `(1, 1)` it is 0.02205.

## 4. Theorem 1: flatter is farther

**In plain words.** Take a model that is linear in its weights and a number `c` that is
not zero. Write a new model whose parameters are `c` times the old ones and which divides
them by `c` before use. Then the error is the same, the loss curves `c²` times less in
every direction, and the nearest fit is `|c|` times as far from the start. Along one
direction of the labels of strength `λ`, `strength × travel² = error²`, and rescaling
does not touch the right side.

**Rests on 5 theorems of the repository:** `rescaled_model_has_same_error`, `rescaled_model_is_flatter_by_scale_squared`, `rescaled_model_travels_farther_by_scale`, `fit_distances_scale_with_the_rescaling`, `rescaled_model_gives_same_outputs`.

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

**Rests on 5 theorems of the repository:** `travel_along_a_direction_equals_residual_over_root_of_strength`, `root_of_squared_size_over_strength_equals_size_over_root`, `kernel_is_symmetric`, `length_of_pulled_back_solution_depends_on_kernel_only`, `travel_depends_on_the_kernel_only`.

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

> **Key takeaway.** A flatness number means something only once the units of the parameters are fixed: ten times flatter is `√10` times farther.

## 5. Theorem 2: rescaling is a change of step size

**In plain words.** One step of gradient descent on the rescaled model with the learning
rate `lr` is one step on the old model with the learning rate `lr / c²`.

**Rests on 3 theorems of the repository:** `rescaled_model_has_same_error`, `rescaled_model_gives_same_outputs`, `adjoint_of_rescaled_model`.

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

> **Key takeaway.** Rescaling a model changes how fast training goes and nothing about which functions it passes through.

## 6. Theorem 3: scaling the layers can make a fit as sharp as you like, and no flatter than twice the output

**In plain words.** In the product model divide `outer` by `c` and multiply `inner` by
`c`. The output is the same and the strength becomes `outer² / c² + c² × inner²`. For
every bound there is a `c` that puts the strength above it. And for every `c` the
strength is at least `2 × |outer × inner|`, twice the size of the output.

**Rests on no other theorem of the repository** (both statements below; they use the definition of the strength).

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
evidence about the function or about how it was written. For a chain of `L` weights,
`output = w_1 × … × w_L`, the strength was never under `L × |output|^(2 (L − 1) / L)` and
the weights of equal size reached it, for `L` from 2 to 6 and 10 000 draws each
(**measured**, one seed; it is the inequality of the arithmetic and geometric means, not in
Lean).

![The strength against the scale c on log axes. Measured points lie on the curve outer squared over c squared plus c squared times inner squared, which has its lowest point at the balanced c of 1.37 on the dashed floor of twice the output, and rises without limit on both sides. Three squares mark the scales that pass the bounds 10, 1 000 and 1 000 000.](strength-against-the-scale.png)

***Measured** by the sections C2 to C4 of [`flat_minima.ipynb`](flat_minima.ipynb), for `outer = 1.5` and `inner = 0.8`. Blue: the strength after scaling the layers by `c`, from finite differences of the model. Green: the formula. Dashed: the floor `2 × |outer × inner| = 2.4`. Purple star: the balanced scale, which reaches the floor to 7e-16. Orange squares: the scales `√((bound + 1) / inner²)` for the bounds 10, 1 000 and 1 000 000; the strengths there are 11.1, 1 001 and 1 000 001. Of 10 000 random draws none is under the floor.*

> **Key takeaway.** A sharp fit says nothing about the function; a flat one says a little, because the function sets a floor.

## 7. Theorem 4: a ReLU lets one layer be scaled up and the next down

**In plain words.** A ReLU passes a positive scale through: `relu(c × x) = c × relu(x)`
for `c ≥ 0`. So a hidden unit `outer × relu(inner × input)` gives the same output with
`inner` multiplied by `c > 0` and `outer` divided by `c`.

**Rests on 1 theorem of the repository:** `a_relu_passes_a_positive_scale_through`.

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

**Why it is true.** The larger of `c × x` and zero is `c` times the larger of `x` and
zero, because multiplying by a number that is not negative keeps the order. The `c` comes
out of the ReLU and cancels against the `1 / c`.

**What it means.** This is the rescaling of part of the parameters that the note left
open. It needs `c` to be positive, and it needs an activation that passes a scale
through: a ReLU does (**proved**). On the 10 000 draws of the first check a leaky ReLU
did too (largest gap 4.4e-16), and a tanh changed the output by more than 0.001 in 94% of
the draws (**measured**). In a trained network with two hidden layers of 64
ReLU units (training loss 0.0006), multiplying the first layer by `c` and dividing the
second by `c` changed the outputs on 2 000 new inputs by at most 5.6e-16 of their
largest size. The sharpness went from 39.9 to 785 at `c = 0.1` (19.7 times) and to 2 220
at `c = 10` (55.6 times). The relative sharpness was 1.4744 at all five scales, to 15
digits (all three predicted: **held**, one seed).

![The output of one hidden unit against its input for the scales 0.1, 1 and 10: three lines that lie on top of each other, zero for negative inputs and falling for positive ones. A grey control line for the scale minus 1 is different: it is nonzero for negative inputs.](relu-passes-the-scale.png)

***Measured** by the section C1 of [`flat_minima.ipynb`](flat_minima.ipynb). One hidden unit with `outer = −1.38` and `inner = 2.77`, written with `outer / c` and `c × inner` for `c` of 0.1, 1 and 10 (drawn with different widths so that all three can be seen). They are the same function: over 10 000 random draws the largest relative gap is 4e-16. Grey: the control with `c = −1`, which is a different function; a negative scale changed the output in 9 977 of the 10 000 draws.*

![Against the scale c of the first layer on log axes, for five scales from 0.1 to 10: the sharpness of a trained network is lowest, about 40, at c of 1 and rises to about 800 at 0.1 and 2 200 at 10, while the relative sharpness is a level line at 1.47.](network-layer-rescaling.png)

***Measured** by the section P1 of [`flat_minima.ipynb`](flat_minima.ipynb), one trained network, one seed. Blue: the largest eigenvalue of the Hessian of the training loss after the first layer is multiplied by `c` and the second divided by `c`. Green: the relative sharpness, the largest eigenvalue of `D H D`. The function is the same at all five scales (the outputs change by at most 5.6e-16 of their largest size). The solver agrees with the exact Hessian to 2e-15.*

> **Key takeaway.** With a ReLU between two layers, how the size is split between them is not a property of the function.

## 8. Theorem 5: a flat place is one where an error in the weights is cheap

**In plain words.** Along one direction let the loss be `strength / 2 × weight²`. Move the
weight by `shift` up and by `shift` down. On average the loss rises by
`strength / 2 × shift²`. If the shift is a fixed share of the weight, that cost does not
change when the model is rescaled.

**Rests on no other theorem of the repository** (both statements below).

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

**What it means.** This is what a flat minimum is good for with the units fixed: an error
in the weights of a given size costs little. In the least-squares model written with
parameters 2 and 10 times as large, Gaussian noise of standard deviation 0.01 and rounding to
a grid of step 0.01 cost `1 / c²` as much as before, within 0.3% of `trace(H) / c²` times
`0.01² / 2` and `0.01² / 24` (**measured**, 20 000 draws, one seed). A change of the data is a
different matter. A change of the labels moves the best parameters `c` times as far in the
model that is `c²` times flatter, so keeping the old parameters costs exactly the same
(0.0862 at `c` of 0.1, 1 and 10), and a change of length 1 along the pattern of any of the 8
directions costs 0.5, whatever its strength, from 19 to 81 (**measured**, one seed). So a
flat place does not by itself make a change of the labels cheap. Sharpness-aware
minimisation looks for flat places by lowering the loss at the worst nearby weights
([@foret2021sharpness], **recollected**). Its radius is in the units of the weights, so it
has the problem of Theorem 1. Measuring the shift as a share of each weight removes it; this
is called adaptive sharpness ([@kwon2021asam], **recollected**), and here it is the relative
sharpness. The cost of such a shift does not change under the rescaling of Theorem 1
(**proved** for one direction) or the scaling of the layers of Theorem 4 (**proved** for two
weights in a row, Section 9).

![Two panels on log axes. Left: the measured mean cost of a shift against the size of the shift for three directions of strengths 81.3, 32.4 and 19.2, each on its line strength over two times shift squared. Right: against the scale c, the cost of a shift of 1 percent of the weights is level, and the cost of a fixed shift of 0.01 falls as one over c squared.](cost-of-a-shift.png)

***Measured** by the sections C5 and C6 of [`flat_minima.ipynb`](flat_minima.ipynb), the least-squares model of C7. Left: the mean of the loss at the weights shifted up and down along a direction, minus the loss at the weights, for three of the eight directions (markers), on `strength / 2 × shift²` (green), to 2e-12. Right: the same model rescaled by `c`. Blue: a shift of 1% of the size of the weights costs the same at every `c`. Orange: a shift of the fixed size 0.01 costs `1 / c²` of what it did (green, dashed).*

> **Key takeaway.** A flat place makes an error of a fixed size cheap; only the cost of an error that is a share of the weight is the same in all units tried here.

### Why a flat place can mean a small gap

**In plain words.** Fix the units first, then draw the weights at random around the trained
ones. A flat place keeps the training loss of these shifted weights low, and a fit near the
start keeps their law close to the law chosen before the data. The standard PAC-Bayes bound
(McAllester, in the form of Catoni and Alquier; **recollected** names, **proved** here in
[`PacBayes.lean`](PacBayes.lean)) turns the two into a bound on the test loss. With
probability at least `1 − failure` over `count` examples, for every law of the weights
chosen after seeing them, the mean gap is at most
`(divergence + log(1 / failure)) / rate + rate / (8 × count)`. The divergence
(Kullback-Leibler) is from the law chosen before the data, and the loss is between 0 and 1.

```lean
theorem for_every_posterior_at_once_the_mean_gap_is_bounded_by_the_divergence
    (sample_law : Measure Sample) [IsProbabilityMeasure sample_law]
    (prior : Measure Weights) [IsProbabilityMeasure prior]
    (gap : Sample → Weights → ℝ)
    (gap_is_measurable : Measurable (Function.uncurry gap))
    (gap_is_at_most_one : ∀ sample weights, |gap sample weights| ≤ 1)
    {count rate failure : ℝ}
    (rate_pos : 0 < rate)
    (failure_pos : 0 < failure)
    (each_gap_is_sub_gaussian : ∀ weights,
      ∫ sample, exp (rate * gap sample weights) ∂sample_law ≤ exp (rate ^ 2 / (8 * count))) :
    let the_bound_holds_for := fun (sample : Sample) =>
      ∀ posterior : Measure Weights, IsProbabilityMeasure posterior → posterior ≪ prior →
        Integrable (llr posterior prior) posterior →
        ∫ weights, gap sample weights ∂posterior
          ≤ ((klDiv posterior prior).toReal + log (1 / failure)) / rate + rate / (8 * count)
    sample_law.real {sample | ¬ the_bound_holds_for sample} ≤ failure := by
```

Its hypothesis on each single setting of the weights holds for independent examples:

```lean
theorem the_gap_of_an_average_of_independent_bounded_losses_is_sub_gaussian
    (data_law : Measure Example) [IsProbabilityMeasure data_law]
    (loss : Example → ℝ)
    (loss_is_measurable : Measurable loss)
    (loss_is_between_zero_and_one : ∀ an_example, loss an_example ∈ Set.Icc (0 : ℝ) 1)
    {count : ℕ}
    (count_pos : 0 < count) :
    let sample_law := Measure.pi fun _ : Fin count => data_law
    let test_loss := ∫ an_example, loss an_example ∂data_law
    let gap := fun sample : Fin count → Example =>
      test_loss - (∑ index, loss (sample index)) / count
    ∀ rate : ℝ, Integrable (fun sample => exp (rate * gap sample)) sample_law
      ∧ ∫ sample, exp (rate * gap sample) ∂sample_law ≤ exp (rate ^ 2 / (8 * count)) := by
```

**Why it is true.** Markov's inequality over the data bounds the mean, under the first law,
of the exponential of `rate × gap`, and the change of measure from the first law to any
other costs the divergence.

**What it means.** For Gaussian shifts of standard deviation `σ` around weights `w`, with
the first law centred at the start `w₀`, the divergence is `‖w − w₀‖² / (2 σ²)`
(**recollected**, not proved here), and by Theorem 5 the training loss of the shifted weights
exceeds the loss at `w` by about `σ² / 2` times the trace of the Hessian (**argued**, to
second order). So a small gap bound needs both a flat place and a short distance, in the
same units. Rescaling all weights by `c` divides the trace by `c²`, multiplies the squared
distance by `c²`, and leaves the bound unchanged when `σ` is scaled with the weights. The
bound is for the randomly shifted model, not for `w` itself, and `σ` and `rate` have to be
chosen before the data. It is an upper bound: it does not say that a sharp place has a
large gap, and the failed prediction of Section 10 does not contradict it.

**Key takeaway.** Flat and near together bound the gap of the shifted model; flat alone
does not.

## 9. Theorem 6: the cost of a share of each layer ignores the scaling of the layers

**In plain words.** Two weights in a row, with the output `outer × inner`. Make `outer`
larger by a share of itself and `inner` by a share of itself. The cost of this does not
change when one layer is scaled up and the next down. At a fit it is
`target² × (outer_share + inner_share + outer_share × inner_share)² / 2`: only the target and
the two shares are in it.

**Two layers, proved (22 Dec 2026).** [`LayerRescaling.lean`](LayerRescaling.lean)

**Rests on no other theorem of the repository.**

```lean
theorem the_cost_of_shifting_each_layer_by_a_share_of_itself_does_not_change_under_scaling_the_layers
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (outer inner target outer_share inner_share : ℝ) :
    let get_cost := fun (an_outer an_inner : ℝ) =>
      (an_outer * (1 + outer_share) * (an_inner * (1 + inner_share)) - target) ^ 2 / 2
    get_cost (outer / scale) (scale * inner) = get_cost outer inner
      ∧ (outer * inner = target →
          get_cost outer inner
            = target ^ 2
                * (outer_share + inner_share + outer_share * inner_share) ^ 2 / 2) := by
```

*Read aloud:* for any scale that is not zero, the cost of the two shifts is the same before
and after scaling the layers, and at a fit it is the formula above.

**Why it is true.** The output after the two shifts is
`outer × inner × (1 + outer_share) × (1 + inner_share)`. The weights enter only through
`outer × inner`, and scaling one layer up and the next down keeps that product. At a fit
the product is the target, and what is left over the target is
`target × (outer_share + inner_share + outer_share × inner_share)`.

![Two panels on log axes against the scale c from 0.1 to 10, for the weights 1/c and c with the target 1. Left: the measured sharpness falls from 100 to 2 at c equal to 1 and rises to 100 again, on the line outer squared plus inner squared. Right: the cost of shifting each weight by 10 percent of itself is a level line at 0.022, while the control, shifting each weight by 0.1, falls from 0.52 to 0.022 at c equal to 1 and rises again.](shares-of-two-layers.png)

***Measured** by the section F1 of [`flat_minima.ipynb`](flat_minima.ipynb), the two weights `1 / c` and `c` with the target 1. Left: the sharpness `outer² + inner²` (green curve, **proved**; markers measured) is 2 at `c = 1` and 100.01 at `c` of 0.1 and 10. Right: each weight made 10% larger (blue) costs 0.02205 at every `c`, on the formula (green). Grey: the control, 0.1 added to each weight, costs 0.02205 at `c = 1` and 0.5202 at `c` of 0.1 and 10. Over 10 000 random draws the theorem holds to 7e-13.*

**The curve in the left panel.** It is the sharpness of the fit, `outer² + inner²`, and it
is **proved**. In plain words: at a fit, the largest curvature of the loss is the sum of the
squares of the two weights.

```lean
theorem the_sharpness_of_a_fit_of_two_weights_in_a_row_is_the_sum_of_their_squares
    (outer inner target : ℝ)
    (the_model_fits : outer * inner = target)
    (outer_shift inner_shift size : ℝ) :
    let get_cost := fun (an_outer an_inner : ℝ) => (an_outer * an_inner - target) ^ 2 / 2
    let get_output_change := fun (an_outer_shift an_inner_shift : ℝ) =>
      inner * an_outer_shift + outer * an_inner_shift
    let sharpness := outer ^ 2 + inner ^ 2
    get_cost (outer + outer_shift) (inner + inner_shift)
        = (get_output_change outer_shift inner_shift + outer_shift * inner_shift) ^ 2 / 2
      ∧ get_output_change outer_shift inner_shift ^ 2
          ≤ sharpness * (outer_shift ^ 2 + inner_shift ^ 2)
      ∧ get_output_change (size * inner) (size * outer) ^ 2
          = sharpness * ((size * inner) ^ 2 + (size * outer) ^ 2) := by
```

*Why it is true:* to first order the output moves by `inner × outer_shift + outer × inner_shift`,
whose square is at most `(outer² + inner²)` times the squared length of the shift, with
equality along `(inner, outer)`. The page on
[the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) has a
figure of its own for this theorem (its Theorem 9).

**What it means.** This is the second kind of rescaling, and the answer to it is the same as
for the first: measure the error as a share of each weight. For a whole layer of many units
it is proved below. In the trained network of Section 7, giving every one of the 128 hidden
units its own scale between 0.1 and 10 changed no output (4.5e-16), multiplied the sharpness
by 62 and left the relative sharpness at 1.4744 (**measured**, one seed of scales).

> **Key takeaway.** Errors that are shares of the weights see the function and not how it is split between two layers.

### A layer of many units

The same holds for a whole layer with a ReLU, `outer @ relu(inner @ input)`,
where every unit has its own scale.

```lean
theorem scaling_each_unit_by_its_own_positive_scale_keeps_the_output_of_the_layer
    {scale : Units → ℝ}
    (scales_are_positive : ∀ unit, 0 < scale unit)
    (outer : Units → ℝ)
    (inner : Units → Axes → ℝ)
    (input : Axes → ℝ) :
    let scaled_outer := fun unit => outer unit / scale unit
    let scaled_inner := fun unit axis => scale unit * inner unit axis
    GET_LAYER_OUTPUT scaled_outer scaled_inner input
      = GET_LAYER_OUTPUT outer inner input := by
```

```lean
theorem the_cost_of_shifting_each_weight_of_a_layer_by_a_share_ignores_the_scales_of_the_units
    {Cost : Type*}
    {scale : Units → ℝ}
    (scales_are_positive : ∀ unit, 0 < scale unit)
    (get_cost : ((Axes → ℝ) → ℝ) → Cost)
    (outer outer_share : Units → ℝ)
    (inner inner_share : Units → Axes → ℝ) :
    let shifted_cost := fun (an_outer : Units → ℝ) (an_inner : Units → Axes → ℝ) =>
      get_cost (GET_LAYER_OUTPUT
        (fun unit => an_outer unit * (1 + outer_share unit))
        (fun unit axis => an_inner unit axis * (1 + inner_share unit axis)))
    shifted_cost (fun unit => outer unit / scale unit)
        (fun unit axis => scale unit * inner unit axis)
      = shifted_cost outer inner := by
```

*Read aloud:* give every unit its own positive scale: the outputs do not change,
and neither does any cost of shifting every weight by a share of itself.

```lean
theorem a_layer_with_a_unit_that_is_on_can_be_written_as_sharp_as_you_like
    (outer : Units → ℝ)
    (inner : Units → Axes → ℝ)
    (input : Axes → ℝ)
    {the_unit : Units}
    (the_unit_is_on : 0 < GET_UNIT_INPUT inner input the_unit)
    (bound : ℝ) :
    ∃ scale : Units → ℝ, (∀ unit, 0 < scale unit)
      ∧ GET_LAYER_OUTPUT (fun unit => outer unit / scale unit)
          (fun unit axis => scale unit * inner unit axis) input
        = GET_LAYER_OUTPUT outer inner input
      ∧ bound < GET_LAYER_STRENGTH (fun unit => outer unit / scale unit)
          (fun unit axis => scale unit * inner unit axis) input := by
```

```lean
theorem no_scaling_of_the_units_is_flatter_than_twice_the_input_length_times_the_output
    {scale : Units → ℝ}
    (scales_are_positive : ∀ unit, 0 < scale unit)
    (outer : Units → ℝ)
    (inner : Units → Axes → ℝ)
    (input : Axes → ℝ) :
    let input_length := Real.sqrt (∑ axis, input axis ^ 2)
    let strength := GET_LAYER_STRENGTH (fun unit => outer unit / scale unit)
      (fun unit axis => scale unit * inner unit axis) input
    2 * input_length * |GET_LAYER_OUTPUT outer inner input| ≤ strength := by
```

*Read aloud:* if one unit is on at an input, some scales keep the output and make
the strength there larger than any bound; and no scales make it smaller than
twice the length of the input times the size of the output (**proved**).

**Why it is true.** A ReLU passes a positive scale through, unit by unit.
Shifting every weight by a share and then scaling is the same as scaling and
then shifting, so the shifted outputs agree too. For a unit that is on, the
squared output of its ReLU grows as the scale squared. For the floor, each
unit's two parts have a product that the scale does not change.

The **strength** here is the squared length of the gradient of the output at one
input, for weights where no unit sits exactly at zero. It is the sharpness of a
squared error at a fit on that one input. The theorems are for one input, one
output and one hidden layer. The sharpness over a whole data set is not in
them.

### Any number of layers

**In plain words.** A bias-free ReLU network scales by `c` when one layer is scaled by
`c > 0`. So layers scaled by positive numbers whose product is one give the same function,
and the gradient in each layer is divided by that layer's number (all **proved**, in
[`DeepFloor.lean`](DeepFloor.lean)).

```lean
theorem a_deep_relu_network_is_homogeneous_in_each_layer
    {scale : ℝ}
    (scale_nonneg : 0 ≤ scale)
    (before after : List (Units → Units → ℝ))
    (weight : Units → Units → ℝ)
    (readout input : Units → ℝ) :
    let output := GET_NETWORK_OUTPUT (before ++ weight :: after) readout input
    let inner_layer_scales :=
      GET_NETWORK_OUTPUT (before ++ (scale • weight) :: after) readout input = scale * output
    let readout_scales :=
      GET_NETWORK_OUTPUT (before ++ weight :: after) (scale • readout) input = scale * output
    inner_layer_scales ∧ readout_scales := by
```

```lean
theorem scaling_the_layers_keeps_the_function_and_divides_each_layers_slope
    (output : (∀ layer, Weights layer) → ℝ)
    (homogeneous_in_each_layer : ∀ (weights : ∀ layer, Weights layer) (layer : Layer) (c : ℝ),
      0 < c → output (Function.update weights layer (c • weights layer)) = c * output weights)
    {scale : Layer → ℝ}
    (scales_are_positive : ∀ layer, 0 < scale layer)
    (scales_multiply_to_one : ∏ layer, scale layer = 1)
    (weights : ∀ layer, Weights layer)
    (the_layer : Layer)
    (slope : Weights the_layer →L[ℝ] ℝ)
    (the_output_has_that_slope : HasFDerivAt
      (fun moved => output (Function.update weights the_layer moved)) slope
      (weights the_layer)) :
    let scaled := fun layer => scale layer • weights layer
    let same_function := output scaled = output weights
    let slope_is_divided := HasFDerivAt
      (fun moved => output (Function.update scaled the_layer moved))
      ((scale the_layer)⁻¹ • slope) (scaled the_layer)
    same_function ∧ slope_is_divided := by
```

So let `part l` be the squared length of the gradient in layer `l`. After scaling, the
strength is the sum of `part l / scale l²`, and it has a floor: the number of layers times
the geometric mean of the parts. The floor is reached.

```lean
theorem the_floor_of_the_strength_over_all_scalings_is_the_layer_count_times_the_geometric_mean
    (part : Layer → ℝ)
    (parts_are_positive : ∀ layer, 0 < part layer) :
    let get_strength := fun scale : Layer → ℝ => ∑ layer, part layer / scale layer ^ 2
    let is_a_scaling := fun scale : Layer → ℝ =>
      (∀ layer, 0 < scale layer) ∧ ∏ layer, scale layer = 1
    let no_scaling_is_flatter := ∀ scale, is_a_scaling scale → GET_FLOOR part ≤ get_strength scale
    let one_scaling_reaches_it :=
      ∃ scale, is_a_scaling scale ∧ get_strength scale = GET_FLOOR part
    no_scaling_is_flatter ∧ one_scaling_reaches_it := by
```

**Over a data set** the sharpness of a fit is the largest of such sums over the unit
directions `v` in the space of outputs, since the output along `v` is again homogeneous in
each layer. A **mixture** is an average of the parts of several directions. Every mixture is a
floor, and the flattest scaling reaches the floor of one of them. So the floor over all
scalings is the largest, over mixtures, of the layer count times the geometric mean (**proved**;
that a flattest scaling exists is assumed in the second statement).

```lean
theorem every_mixture_of_directions_is_a_floor_for_the_sharpness
    {parts : Set (Layer → ℝ)}
    (parts_are_compact : IsCompact parts)
    (parts_are_nonneg : ∀ part ∈ parts, ∀ layer, 0 ≤ part layer)
    {mixture : Layer → ℝ}
    (is_a_mixture : mixture ∈ closure (convexHull ℝ parts))
    (log_scale : Layer → ℝ)
    (scales_multiply_to_one : ∑ layer, log_scale layer = 0) :
    GET_FLOOR mixture ≤ GET_SHARPNESS parts log_scale := by
```

```lean
theorem the_flattest_scaling_reaches_the_floor_of_some_mixture_of_directions
    {parts : Set (Layer → ℝ)}
    (parts_are_compact : IsCompact parts)
    (there_is_a_direction : parts.Nonempty)
    (parts_are_nonneg : ∀ part ∈ parts, ∀ layer, 0 ≤ part layer)
    (flattest : Layer → ℝ)
    (its_scales_multiply_to_one : ∑ layer, flattest layer = 0)
    (none_is_flatter : ∀ log_scale : Layer → ℝ, ∑ layer, log_scale layer = 0 →
      GET_SHARPNESS parts flattest ≤ GET_SHARPNESS parts log_scale) :
    ∃ mixture ∈ closure (convexHull ℝ parts),
      GET_SHARPNESS parts flattest = GET_FLOOR mixture := by
```

**Why it is true.** The floor for one direction is the inequality of the arithmetic and
geometric means. For several directions, suppose no mixture gave every layer an equal share
at the flattest scaling. A hyperplane then separates the shares of the top directions from
the equal share, and a small change of the scales along its normal lowers every direction,
which is impossible at the flattest scaling.

The sharpness here is the largest eigenvalue of the Gauss-Newton matrix, which is the whole
Hessian at an exact fit where no unit sits at zero (**argued**). The parameters scaled are
the layers as a whole, not each unit.

## 10. What trained networks do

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

### The same question with five seeds

The test was repeated with the run made to answer it (23 Dec 2026): five seeds, training to
a loss under 5e-5 on labels with no noise, and a start written at 0.5 to 2 times its usual
size, so that the gaps differ more. Twenty-four networks per seed, 128 training inputs, all
120 reached the target. The predictions were written first, in
[`PREDICTIONS-flat-minima-gap.md`](PREDICTIONS-flat-minima-gap.md), with the bar of the
first test.

| over the five seeds, median | predicted | measured |
|---|---|---|
| largest gap over smallest gap | at least 3 | 13.3 |
| rank correlation of the sharpness with the gap | at least +0.3 | +0.96 (0.87 to 0.98) |
| rank correlation of the relative sharpness with the gap | at least +0.3 | +0.93 (0.92 to 0.98) |

All three **held** (**measured**). In this task the flatter networks had the smaller gap, in
every seed. The sharpness here is the largest eigenvalue of the Gauss-Newton matrix, which
is the whole Hessian at a loss of zero.

Much of this is the size of the start, which moves both the sharpness and the gap: the
median gap was 0.006, 0.017, 0.036 and 0.067 at the sizes 0.5, 1, 1.5 and 2. Looked at
after the run, with no prediction: among the networks of one seed and one size the median
rank correlation of the sharpness with the gap was 0.09, 0.83, 0.94 and 0.89. So the link
is there at three sizes and not at the smallest. The first test and this one differ in the
task, the target loss, the label noise and the spread of the starts, and which of these
turned the sign around is **open**.

![Gap against sharpness and against relative sharpness on log axes, one colour per seed: the points rise together from a gap near 0.005 at low sharpness to about 0.1 at high sharpness.](sharpness-and-the-gap-five-seeds.png)

***Measured** by [`flat_minima_gap.ipynb`](flat_minima_gap.ipynb), five seeds, 120 networks. Each dot is one trained network. Left: the gap against the sharpness. Right: against the relative sharpness.*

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

## 11. What to do with it

- **Do not compare two models by sharpness unless their weights are in the same units.**
  Rescaling changes the sharpness by `c²`, and scaling one layer up and the next down
  changes it too, with the function unchanged (**proved**). Different normalisation layers, weight decay
  or initial scales are different units. In a trained ReLU network, scaling the first layer by 10 and the second by 1/10 changed no output and multiplied the sharpness by 56 (**measured**).
- **Read a sharp minimum as no evidence and a flat one as some.** A function can be
  written as sharply as you like and no flatter than its floor (**proved** for the
  product model).
- **If you report a flatness, report one that rescaling cannot fake.** Use the sharpness
  for shifts that are a share of each weight. For one weight,
  `sharpness × weight²` is unchanged by a change of its scale (**proved**). For two layers the
  sharpness of the fit times the squared size of the weights is not such a number: scaling one
  layer up and the next down changes it (in the product model it is `(outer² + inner²)²`). In the network of Section 7 that product was 946 and 2 316 times larger at the scales 0.1 and 10, while the relative sharpness was 1.4744 at all five (**measured**, one seed).
- **Balance the layers before measuring.** Among the ways of writing a function the
  balanced one is the flattest (**proved** for the product model), so the sharpness after
  balancing is a property of the function.
- **To get a flat place, raise the learning rate before reaching for a special
  optimiser.** A fit holds only where the sharpness is under `2 / lr` (**proved** for a
  model that is linear in its weights). Across twelve networks the final sharpness followed the learning rate with a rank correlation of −0.97 (**measured**, one seed). Do not expect a smaller gap from that alone: the prediction that the flatter networks would have the smaller gap **failed** in the same run.
- **Count the price.** Under a change of scale, a flatter way of writing the same
  function has weights that are farther from the start, and one step is then a smaller
  step (**proved**). Balancing two layers is the other way round: the balanced writing is
  the flattest and its weights are the smallest (**proved** for the product model).

## Also proved: the Hessian under rescaling, and a chain of L weights

In [`HessianScale.lean`](HessianScale.lean) (**proved**).

**A positive rescaling of each weight keeps the Hessian scaled by the weights.** If multiplying each weight by its own positive number never changes the loss, then `w_i × w_j × H_ij` is the same before and after.

```lean
theorem a_positive_rescaling_of_each_weight_keeps_the_hessian_scaled_by_the_weights
    {Index : Type*} [Fintype Index] [DecidableEq Index]
    (loss : (Index → ℝ) → ℝ) (scale : Index → ℝ)
    (scale_is_positive : ∀ i, 0 < scale i)
    (the_loss_does_not_see_the_scale : ∀ w, loss (fun i => scale i * w i) = loss w)
    (weights : Index → ℝ) (i j : Index) :
    let rescaled := fun k => scale k * weights k
    let get_hessian_entry := fun (at_weights : Index → ℝ) =>
      iteratedFDeriv ℝ 2 loss at_weights ![Pi.single i 1, Pi.single j 1]
    rescaled i * rescaled j * get_hessian_entry rescaled
      = weights i * weights j * get_hessian_entry weights := by
```

It is true because the loss is unchanged as a function, so its second derivatives agree, and each direction is stretched by its own number.

**For `L` weights in a row the sharpness of a fit is `Σ g_i²`**, where `g_i` is the input times the product of the other weights: it is the largest second derivative of the loss over directions of length one.

```lean
theorem the_sharpness_of_a_fit_of_a_chain_is_the_sum_of_the_squared_slopes
    (input target : ℝ) (weights : Fin L → ℝ)
    (the_chain_fits : (∏ i, weights i) * input = target)
    (some_slope : ∑ i, GET_CHAIN_SLOPE input weights i ^ 2 ≠ 0) :
    let sharpness := ∑ i, GET_CHAIN_SLOPE input weights i ^ 2
    let get_curvature := fun direction : Fin L → ℝ =>
      deriv (deriv fun t : ℝ =>
        ((∏ i, (weights i + t * direction i)) * input - target) ^ 2 / 2) 0
    IsGreatest (get_curvature '' {direction | ∑ i, direction i ^ 2 = 1}) sharpness := by
```

**The least sharpness of a fit is `L × (target^(2(L−1)) × input²)^(1/L)`, reached when the weights are equal in size.**

```lean
theorem the_least_sharpness_of_a_fit_of_weights_in_a_row_is_reached_when_they_are_equal_in_size
    (L_is_positive : 0 < L) (input target : ℝ) (input_ne_zero : input ≠ 0)
    (target_ne_zero : target ≠ 0) :
    let get_sharpness := fun weights : Fin L → ℝ =>
      ∑ i, GET_CHAIN_SLOPE input weights i ^ 2
    let fits := fun weights : Fin L → ℝ => (∏ i, weights i) * input = target
    let least := L * (target ^ (2 * (L - 1)) * input ^ 2) ^ ((L : ℝ)⁻¹)
    (∀ weights, fits weights → least ≤ get_sharpness weights)
      ∧ (∀ weights, fits weights → (∀ i j, |weights i| = |weights j|) →
          get_sharpness weights = least)
      ∧ ∃ weights, fits weights ∧ ∀ i j, |weights i| = |weights j| := by
```

It is true because the product of the `g_i²` is the same at every fit, so their sum is smallest when they are equal (the inequality of the arithmetic and geometric means).

![Box plots of sharpness over the bound for 10 000 random fits at each length of chain from 2 to 6, on a log axis. No box goes under the line at 1, and longer chains sit higher.](chain-sharpness.png)

**Measured** ([`chain_sharpness.ipynb`](chain_sharpness.ipynb), one seed, [prediction](PREDICTIONS-chain-sharpness.md) held): the lowest ratio was 1.0000000001 and fits of equal size were at 1 to 1e-15. The run takes the sharpness to be the sum of the squared slopes, as proved above, so it checks the formula of the bound and not the Hessian.

## How this meets the squiggly line

The squiggly line theorem measures steepness in data space: how fast the output changes
when the input changes. Rescaling the parameters leaves that alone, because it leaves the
function alone. This is the reason to measure there. A statement about the steepness of
the function is a statement about the model. A statement about the flatness of the loss
is partly a statement about how the parameters were written down. The floor of Theorem 3
is the part that is not: twice the size of the output, which the function fixes.

## What is not shown

- **Deep networks.** The floor over all scalings of whole layers is **proved** (end of
  Section 9), for a bias-free ReLU network. It has a formula for one input and is a largest
  value over mixtures for a data set. Not covered: biases, a separate scale for every unit of
  every layer, and the whole Hessian away from a fit. **Open.**
- **Whether flat valleys generalise once the units are fixed.** Section 10 has two small
  tests with opposite signs: twelve networks and one seed, then 120 networks and five seeds
  where the size of the start drives much of the link. **Open.**
- **Why a flat place should mean a small gap.** The PAC-Bayes bound of Section 8 is the link,
  for the model with randomly shifted weights and a fit near the start (**proved**). For the
  trained weights themselves there is no bound here, and how tight the bound is for the
  networks of Section 10 was not measured. **Open.**
- **Other symmetries.** Permuting the hidden units, and the scale freedom of weights that
  feed a normalisation, are in the chapter [Symmetry: flat minima and normalisation](../symmetry/README.md).

## Run it yourself

```bash
cd book/connection-to-regularisation-losses-and-games/flat-minima
python -m jupyter nbconvert --to notebook --execute --inplace flat_minima.ipynb
```

The five-seed repeat is [`flat_minima_gap.ipynb`](flat_minima_gap.ipynb), which trains on the graphics card in two runs of under five minutes. The first notebook runs in about five minutes on a processor. The last cell of the notebook gives the command used here. The predictions were written first, in [`PREDICTIONS-flat-minima.md`](PREDICTIONS-flat-minima.md): seven checks of formulas, which all hold and each of which has a control that fails as it should, and three hypotheses, of which two held and one failed. The later file has two more checks of formulas, with their controls, and six hypotheses (on layer scaling in the network, activations, noise, a change of the labels and the floor of a chain), all of which held.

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
- A flat place is one where a shift of the weights is cheap, `strength / 2 × shift²`
  (**proved**). A shift that is a share of each weight has a cost that rescaling and the
  scaling of two layers do not change (**proved**); a shift of a fixed size does not
  (**measured**).
- **Measured**, one seed: in a trained ReLU network scaling the layers by 10 changed no output and made the loss 56 times sharper, and the relative sharpness did not move; across twelve networks the sharpness followed the learning rate (rank correlation −0.97). The prediction that flatter networks have the smaller gap **failed** (rank correlation −0.73), and held in a five-seed repeat where the size of the start varied too (+0.96).

## Our contributions

The theorems are small cases of known facts; a prediction that failed and the measurements in small trained networks are original to this page.

- **New measurement.** In a repeat with five seeds, training to a loss under 5e-5 and starts of four sizes, the sharpness had a median rank correlation of 0.96 with the gap over 24 networks per seed; the size of the start drives much of it. **measured**.
- **Negative result.** The sharpness of twelve trained networks was predicted to have a rank correlation of at least +0.3 with the gap between test and training loss. It was -0.73, one seed. **failed**.
- **New measurement.** In a trained ReLU network, scaling one layer by 10 and the next by 1/10 changed no output and made the loss 56 times sharper, while the relative sharpness did not move. One seed. **measured**.
- **New measurement.** Across the twelve networks the final sharpness had a rank correlation of -0.97 with the learning rate. One seed. **measured**.
- **New proof in Lean.** The cost of shifting each of two layers by a share of itself does not change when the layers are rescaled, and a fit can be made as sharp as you like by rescaling; the proofs checked by Lean (`the_cost_of_shifting_each_layer_by_a_share_of_itself_does_not_change_under_scaling_the_layers`, `a_fit_can_be_made_as_sharp_as_you_like`) were written for this book. **proved**.
- **New proof in Lean.** The same facts for a hidden layer of many units, each with its own
  scale (`the_cost_of_shifting_each_weight_of_a_layer_by_a_share_ignores_the_scales_of_the_units`).
  **proved**.
- **New proof in Lean.** Rescaling keeps `w_i w_j H_ij`, and the least sharpness of a fit of a
  chain of `L` weights is reached by weights of equal size. Both are elementary. **proved**.
- **New proof in Lean.** The floor of the strength over all scalings of the layers of a deep ReLU network, for one input and, over a data set, as the largest floor of a mixture of directions (`the_flattest_scaling_reaches_the_floor_of_some_mixture_of_directions`). **proved**.
- **Known.** The PAC-Bayes bound on the gap of a model with randomly shifted weights (McAllester; Catoni; Alquier), checked here by Lean.
- **Known.** Reparametrisation makes sharpness arbitrary (Dinh and others, 2017), and adaptive sharpness, which measures shifts relative to the weights (Kwon and others, 2021).
- **Known.** Training at the edge of stability, where the sharpness settles near two over the learning rate, and flatter minima from large rates and small batches (Keskar and others, 2017 [@keskar2017large]).

## Bibliography

- [@hochreiter1997flat]
- [@keskar2017large]
- [@dinh2017sharp]
- [@mulayoff2020unique]
- [@foret2021sharpness]
- [@kwon2021asam]
- [@jiang2020fantastic]
