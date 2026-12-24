# Pruning and forgetting

**Proofs:** [`Pruning.lean`](../fitting-the-noise-without-paying/Pruning.lean), [`Forgetting.lean`](Forgetting.lean), [`ForgettingRemedies.lean`](ForgettingRemedies.lean), [`DiagonalPenalty.lean`](DiagonalPenalty.lean), [`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean), [`DoubleDescent.lean`](../../connection-to-double-descent/double-descent/DoubleDescent.lean).
**Experiments:** [`pruning_and_forgetting.ipynb`](pruning_and_forgetting.ipynb), with predictions written first in [`PREDICTIONS-pruning-and-forgetting.md`](PREDICTIONS-pruning-and-forgetting.md) and [`PREDICTIONS-pruning-and-forgetting-followup.md`](PREDICTIONS-pruning-and-forgetting-followup.md); [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb), with [`PREDICTIONS-forgetting-remedies.md`](PREDICTIONS-forgetting-remedies.md); [`forgetting_harder.ipynb`](forgetting_harder.ipynb), with [`PREDICTIONS-forgetting-harder.md`](PREDICTIONS-forgetting-harder.md).
**In the repository:** the page [Lottery tickets](../lottery-ticket/README.md) is the fuller treatment of pruning.

> **Why it matters.** Cutting weights and learning a second task both change a fit that already works.
> This page says what each costs.
>
> **Where it fits.** An application of travel and the kernel to two practical problems. [Stubbornness
> and steadfastness: two orders, one ellipse](../stubborn-and-steadfast/README.md) follows.

> Cutting weights out of a model, and training it on a second task, are both a
> change to a model that already fits something. A fixed kernel says what each
> change costs. **Pruning** subtracts a kernel: along a shared direction, with a
> small enough step, the pruned model learns no faster than the whole one, and when the kept and dropped
> features are both **tight** (every direction has the same strength) the fit moves
> farther. **Forgetting** goes only through the **cross kernel**, how alike the
> model finds old and new inputs, and it is at most the size of the old features
> times the distance the weights moved. Replay adds the old task's own pull, a
> penalty by the old curvature is replay without the data, and a move the old
> features cannot see forgets nothing.
>
> All of that is **proved** in Lean, for a model that is **linear in its weights**.
> On a small ReLU network the ceiling built from its slopes held in all 28
> readings and the cross kernel ordered five new tasks correctly (**measured**, one
> seed). The prediction that the ceiling would be loose by more than half
> **failed**.

**How to read this page.** Section 1 gives the idea and Section 2 two examples by
hand. Sections 3 to 21 are one theorem each: plain words, the Lean statement, why
it is true and a measured picture with a control. Sections 3 to 8 are about how
far weights move and about pruning, 9 to 14 about forgetting, 15 to 21 about the
remedies and the size of the model. Sections 22 to 24 measure networks. Section 25
says what to do with it. Read a theorem's plain words first and its Lean statement
only if you want the exact hypotheses.

**Prerequisites.** The chapters [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [New inputs](../../a-map/new-inputs/README.md). Matrices and their transposes are enough linear algebra.

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from a notebook), **argued** (a reason in words), **recollected**
(from the literature, not checked here) or **open**.

## 1. The idea

Two habits of people who train models look unrelated. They cut weights out of a
trained network, because most of them seem unneeded. And they train a network on a
second task, and watch it lose the first.

Both are a change to the kernel of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md).

Pruning takes weights away. More weights put the fit nearer (the chapter [Travel](../../why-networks-obey-it/travel/README.md)), so fewer should put it farther. Yet the **lottery ticket** hypothesis says a small network inside a big one can do as well ([@frankle2019lottery], read in the paper).

Forgetting is the loss of an old task after training on a new one (French's review [@french1999catastrophic], read in the paper). French credits the first observation to McCloskey and Cohen (**recollected** [@mccloskey1989catastrophic]: their chapter was not read). The usual remedies protect what the old task relied on ([@kirkpatrick2017overcoming], read in the paper).

A few words are used all over the page.

- A model **linear in its weights** has outputs `features × weights`, with fixed
  features. Its matrix of features is `predict`. This is also the setting of
  Evron and others for forgetting ([@evron2022catastrophic], read in the paper).
- The **kernel** is `predict (adjoint predict ...)`. A direction of the labels has
  a **strength** (eigenvalue) if the kernel only stretches it by that number.
- The **residual**, or old error, is `labels − outputs`: the vertical error.
- The **travel** of a task is the distance from the start to the nearest weights
  that fit it.
- The **cross kernel** `predict (adjoint new_predict ...)` has the old inputs on
  one side and the new ones on the other.

## 2. Examples you can do by hand

**Pruning.** The learning rate, the strengths and the shares of error in
this example are numbers with no unit. Take learning rate 0.1. Along one direction of the labels the kept
weights have strength 2 and the dropped weights strength 3. The whole model has
strength 5. The whole model multiplies its error by `1 − 0.1 × 5 = 0.5` per step,
the pruned one by `1 − 0.1 × 2 = 0.8`. After 3 steps they have `0.125` and `0.512`
of their error left. If the dropped weights had strength 0, both would multiply by
0.8 and nothing would be lost.

**Forgetting.** The old and new errors are heights on the output axis; the
learning rate and the cross kernel have no unit. Take learning rate 0.2. At one old input the old error is 1, the
cross kernel with the one new input is 0.5 and the new error is −4. One step on
the new task gives

```
old error after = 1 − 0.2 × 0.5 × (−4) = 1.4
```

The step fixed the new input and made the old error larger. With a cross kernel of
0 the old error would stay 1.

![A schematic in two panels drawn from the numbers of the examples. Left: the share of error left over three steps, 1, 0.5, 0.25, 0.125 for the whole model against 1, 0.8, 0.64, 0.512 for the pruned one. Right: with a cross kernel of 0.5 the old error goes from 1 to 1.4; with a cross kernel of 0 it stays 1.](by-hand-diagram.png)

*Diagram drawn by the section "Diagrams" of [`pruning_and_forgetting.ipynb`](pruning_and_forgetting.ipynb) from the numbers above; a schematic, not a measurement. Look at the right panel: the only bar that moves is the one with a cross kernel.*

**Three remedies, two weights.** The old task has one input with features `(1, 0)`
and label 1 (a height on the output axis; the features have no unit, so the weights
and the trips between them are counted in output units), so its fits are the line `w1 = 1`. The new task has features `(1, 1)`
and label 3, so its fits are `w1 + w2 = 3`. Start at `(1, 0)`, which fits the old
task; the new error is 2.

- **No remedy.** Gradient descent ends at `(2, 1)` after a trip of `√2 = 1.41`. The
  old error is now −1.
- **Only moves the old task cannot see**, along `(0, 1)`: it ends at `(1, 2)`, the
  old error still 0, after a trip of 2.
- **Replay**, training on both losses, ends where the lines meet, at `(1, 2)`.

Keeping the old task did not cost the new task its fit. It cost a longer trip.

![The plane of the two weights. The fits of the old task are the line w1 = 1, those of the new task the line w1 + w2 = 3. From (1, 0), gradient descent on the new task alone goes to (2, 1), off the old line; with projected steps it goes up the old line to (1, 2); on both losses it bends off the line and returns to (1, 2).](remedies-diagram.png)

*The example above, **measured**: three runs of gradient descent (section C8 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb)). The end points are the stated ones to 3e-15.*

## 3. Forgetting is at most the size of the old features times the travel

**In plain words.** If gradient descent fits the new task, the old errors have
changed by no more than: the most the old features can stretch a move of the
weights, times the travel of the new task. The new task must really be fitted.
The theorem says nothing about a run stopped early or about a small learning rate.

```lean
theorem forgetting_is_at_most_predict_size_times_travel
    (predict : Weights →L[ℝ] Outputs)
    (new_predict : Weights →L[ℝ] NewOutputs)
    (labels : Outputs)
    (new_labels : NewOutputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ)
    (new_fit :
      new_predict
        ((TAKE_GRADIENT_STEP new_predict new_labels learning_rate)^[step_count]
          start_weights) = new_labels) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let new_linear_predict : LinearPredictor Weights NewOutputs := new_predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP new_predict new_labels learning_rate)^[step_count]
        start_weights
    let residual_change :=
      ‖GET_RESIDUAL linear_predict labels trained_weights
        - GET_RESIDUAL linear_predict labels start_weights‖
    let new_travel :=
      GET_TRAVEL new_linear_predict new_labels start_weights
    let ceiling := ‖predict‖ * new_travel
    residual_change ≤ ceiling := by
```

*Read aloud:* if the new task is fitted after `step_count` steps, the old
residual has moved at most `‖predict‖ × new_travel`.

**Why it is true.** A move of the weights changes the old outputs by at most
`‖predict‖` times its length (Section 7). Gradient descent that reaches a fit has
moved no further than the nearest fit
(`gradient_descent_fit_is_the_nearest_fit`, chapter [One factor, again and again](../../a-map/one-factor/README.md)).

![Two histograms of the change of the old errors over the ceiling, for 500 starts. Fits reached by gradient descent all lie below the ceiling at 1, between about 0.3 and 0.6. Fits placed three travels further out spread to both sides of 1.](ceiling-by-travel.png)

**Measured** (one setting, 500 starts): the largest change over ceiling was 0.577
for the fits reached by descent. The control, a fit that is not the nearest, broke
the ceiling in 341 of 500 starts, up to 1.775 times.

![Error on the old task against steps on the new task: rising to 2 for the overlapping new task and flat at zero for the one at right angles, both far below their ceilings.](forgetting-against-steps.png)

**Measured** (an earlier run): an overlapping new task raised the old error from 0
to 2.000 against a ceiling of 5.786 (new-task travel 3.800, starting new error
3.901); in 80 cases the change was at most 0.423 of the ceiling.

**Key takeaway.** For a fitted new task, the travel is the budget forgetting cannot exceed.

## 4. Pruning moves the fit farther

**In plain words.** Suppose the kept features and the dropped features are each
**tight**: every direction of the labels has the same strength. Then the travel of
the pruned model is `√((kept + dropped) / kept)` times that of the whole model,
from the same starting error. This holds only for tight features.

```lean
theorem pruning_moves_the_fit_farther
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (kept_strength_pos : 0 < kept_strength)
    (dropped_strength_nonneg : 0 ≤ dropped_strength)
    (kept_tight : HAS_TIGHT_FEATURES kept_predict kept_strength)
    (dropped_tight : HAS_TIGHT_FEATURES dropped_predict dropped_strength)
    (labels : Outputs)
    {kept_weights : KeptWeights}
    {whole_weights : WholeWeights}
    (same_start_residual :
      GET_RESIDUAL (kept_predict : KeptWeights →ₗ[ℝ] Outputs) labels
          kept_weights
        = GET_RESIDUAL (whole_predict : WholeWeights →ₗ[ℝ] Outputs) labels
          whole_weights) :
    let kept_linear : LinearPredictor KeptWeights Outputs := kept_predict
    let whole_linear : LinearPredictor WholeWeights Outputs := whole_predict
    let whole_strength := kept_strength + dropped_strength
    let kept_travel    := GET_TRAVEL kept_linear labels kept_weights
    let whole_travel   := GET_TRAVEL whole_linear labels whole_weights
    let pruned_side    := kept_travel * √kept_strength
    let whole_side     := whole_travel * √whole_strength  -- travel is error over `√strength`
    pruned_side = whole_side := by
```

*Read aloud:* pruned travel times `√kept_strength` equals whole travel times
`√(kept_strength + dropped_strength)`.

**Why it is true.** With tight features the travel is the error over `√strength`
(chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)). The whole model has strength `kept + dropped` (Section 5). The errors are equal, so cross-multiply.

![Travel of the pruned model over travel of the whole model against the dropped strength from 0 to 8. The points for tight features lie on the curve square root of one plus the dropped strength; the squares for kept rows of unequal length lie above it.](pruned-travel.png)

**Measured** (gradient descent to a fit, kept strength 1): the ratio matched the
formula to 4.4e-16. The control, kept rows of unequal length, was off by at least
0.036 at every positive dropped strength. In the hand-sized case with dropped
strength 3 the travels are 1.952 and 0.976, from the same starting error 1.952.

**Key takeaway.** With tight features, cutting weights lengthens the trip by the root of the strength ratio.

## 5. Tight blocks make a tight whole

**In plain words.** If the kept features are tight with one strength and the
dropped features tight with another, the whole model is tight with the sum.

```lean
theorem HAS_TIGHT_FEATURES.whole_model_has_tight_features
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (kept_tight : HAS_TIGHT_FEATURES kept_predict kept_strength)
    (dropped_tight : HAS_TIGHT_FEATURES dropped_predict dropped_strength) :
    let whole_strength := kept_strength + dropped_strength
    HAS_TIGHT_FEATURES whole_predict whole_strength := by
```

*Read aloud:* two tight blocks add to one tight model.

**Why it is true.** The whole kernel is the sum of the two (`IS_KERNEL_SUM`), and
each only stretches every vector by its strength.

![Histogram of the eigenvalues of the whole kernel over kept plus dropped strength: with two tight blocks every one is 1; with unequal rows in the dropped block they spread from about 0.4 to 2.](tight-features-add.png)

**Measured** (200 draws): every eigenvalue matched the sum to 2.7e-15. The control,
unequal rows in the dropped block, spread the eigenvalues by at least 0.100 of the
sum in every draw. The agreement is true by construction (the two blocks are built as
tight and their kernels are added), so it checks the code and is not evidence.

**Key takeaway.** Tightness survives adding blocks, so Section 4 applies to the whole model.

## 6. Strengths add

**In plain words.** If the kept weights only stretch a direction by
`kept_strength`, and the dropped ones by `dropped_strength`, the whole model
stretches it by the sum. It needs the same direction for both.

```lean
theorem strengths_add
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    {direction : Outputs}
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (kept_stretches :
      kept_predict (adjoint kept_predict direction)
        = kept_strength • direction)
    (dropped_stretches :
      dropped_predict (adjoint dropped_predict direction)
        = dropped_strength • direction) :
    let whole_strength := kept_strength + dropped_strength
    let whole_kernel   := whole_predict (adjoint whole_predict direction)
    let stretched      := whole_strength • direction
    whole_kernel = stretched := by
```

*Read aloud:* along a shared direction the whole kernel multiplies by the sum.

**Why it is true.** Apply the two kernels to the direction and add.

![Left: the measured strength of the whole model against kept plus dropped strength, on the line of equality. Right: histograms of the relative gap, near 1e-15 for a shared direction and near 1 for the control.](strengths-add.png)

**Measured** (200 draws): largest relative gap 8.1e-16. The control, a dropped
kernel that does not only stretch the direction, was off by over 1e-3 in every
draw (median 0.319). The agreement is true by construction (the kernel of the whole
is the sum of two matrices built to have those strengths), so it checks the code and is
not evidence.

**Key takeaway.** Along a shared direction a model is as strong as its parts together.

## 7. Pruning slows a direction down

**In plain words.** Along that direction, the pruned model has at least as large a
share of its error left as the whole model after any number of steps, if the whole
model's rate times strength is at most 1.

```lean
theorem pruning_slows_a_direction_down
    {learning_rate : ℝ}
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (dropped_strength_nonneg : 0 ≤ dropped_strength)
    (whole_rate_le_one :
      learning_rate * (kept_strength + dropped_strength) ≤ 1)
    (step_count : ℕ) :
    let whole_strength := kept_strength + dropped_strength
    let whole_share    := (1 - learning_rate * whole_strength) ^ step_count
    let pruned_share   := (1 - learning_rate * kept_strength) ^ step_count
    whole_share ≤ pruned_share := by
```

*Read aloud:* the whole model is never behind.

**Why it is true.** One step multiplies the error by `1 − rate × strength`. The
whole model has the larger strength, so the smaller factor, and no factor is
negative (chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)).

![Two panels of the share of error left against gradient steps. With rate times whole strength 0.5 the whole model stays below the pruned one. With 2.5 the whole model oscillates and grows to about 25 while the pruned one is at zero.](pruning-slows.png)

**Measured** (1 000 draws): never violated. The control, rate times whole strength
between 2 and 3, broke it by up to 255.

**Key takeaway.** Pruning slows learning, as long as the step is not too large for the whole model.

## 8. A winning ticket

**In plain words.** If the dropped weights have no strength along a direction, and
both models start with the same error along it, they keep the same error there at
every step.

```lean
theorem winning_ticket
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    (labels : Outputs)
    (learning_rate : ℝ)
    {direction : Outputs}
    {kept_strength : ℝ}
    (kept_stretches :
      kept_predict (adjoint kept_predict direction)
        = kept_strength • direction)
    (dropped_kills_direction :
      dropped_predict (adjoint dropped_predict direction) = 0)
    {kept_weights : KeptWeights}
    {whole_weights : WholeWeights}
    (same_start_error :
      inner ℝ direction
          (GET_RESIDUAL (kept_predict : KeptWeights →ₗ[ℝ] Outputs) labels
            kept_weights)
        = inner ℝ direction
          (GET_RESIDUAL (whole_predict : WholeWeights →ₗ[ℝ] Outputs) labels
            whole_weights))
    (step_count : ℕ) :
    let kept_linear : LinearPredictor KeptWeights Outputs := kept_predict
    let whole_linear : LinearPredictor WholeWeights Outputs := whole_predict
    let kept_trained  :=
      (TAKE_GRADIENT_STEP kept_predict labels learning_rate)^[step_count]
        kept_weights
    let whole_trained :=
      (TAKE_GRADIENT_STEP whole_predict labels learning_rate)^[step_count]
        whole_weights
    let kept_error  := inner ℝ direction
      (GET_RESIDUAL kept_linear labels kept_trained)
    let whole_error := inner ℝ direction
      (GET_RESIDUAL whole_linear labels whole_trained)
    kept_error = whole_error := by
```

*Read aloud:* what was cut did no work along this direction.

**Why it is true.** With no dropped strength the two models have the same strength,
so the same factor per step.

![Histogram of the largest gap between the pruned and whole errors over 30 steps: near 1e-15 when the dropped weights have no strength along the direction, and between 0.001 and 1 when they have strength 1.](winning-ticket-gap.png)

**Measured** (200 draws): largest gap 8.1e-16; the control, dropped strength 1,
differed by over 1e-3 in every draw.

![Error left after 8 steps against the fraction pruned: flat at the whole model's value for the smallest weights up to one half, rising at once for random pruning, and the curve from the formula on the measured one.](pruning-smallest-against-random.png)

**Measured** (an earlier run, a model built so that the 60 smallest of 120 weights
point at directions the labels never use): cutting them left the residual the same
to 4.4e-16; cutting 60 at random left 0.3596 of the error after 8 steps against
0.0590 (mean of 20 draws). This shows what a ticket is, not that size finds one in
a real network (**open**).

**Key takeaway.** A ticket holds all the strength in the directions the labels use.

## 9. Forgetting goes through the cross kernel

**In plain words.** A gradient step on the new task changes the old errors by the
learning rate times the cross kernel applied to the new errors. The weights appear
only through those errors.

```lean
theorem forgetting_goes_through_the_cross_kernel
    (predict : Weights →L[ℝ] Outputs)
    (new_predict : Weights →L[ℝ] NewOutputs)
    (labels : Outputs)
    (new_labels : NewOutputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let new_linear_predict : LinearPredictor Weights NewOutputs := new_predict
    let stepped_weights :=
      TAKE_GRADIENT_STEP new_predict new_labels learning_rate weights
    let residual_after  := GET_RESIDUAL linear_predict labels stepped_weights
    let residual_before := GET_RESIDUAL linear_predict labels weights
    let new_residual    := GET_RESIDUAL new_linear_predict new_labels weights
    let cross_push      := predict (adjoint new_predict new_residual)  -- the cross kernel applied to the new error
    residual_after = residual_before - learning_rate • cross_push := by
```

*Read aloud:* new errors, seen through how alike the inputs are, land on the old errors.

**Why it is true.** The step adds `learning_rate × adjoint new_predict (new error)`
to the weights. The old outputs change by `predict` of that.

![Old error after one step from the formula against measured: the cross kernel formula lies on the line of equality, the control with the old kernel scatters widely.](cross-kernel-step.png)

**Measured** (1 000 draws): relative gap at most 4.7e-16. The control, the old
kernel in place of the cross kernel, was off by over 1e-3 in every draw. The two
sides are the same matrix products in two orders, so the agreement is true by
construction and is not evidence.

A step that corrects an answer at a new input also moves the answer at every old
input the kernel ties to it. If the old label agrees, that is generalisation; if it
disagrees, forgetting (**argued**; the step formula is what is proved).

**Key takeaway.** No cross kernel, no forgetting.

## 10. Forgetting along one direction

**In plain words.** Read the old error along one direction of the old labels. It
changes by the learning rate times the new task's view of that direction, matched
against the new errors.

```lean
theorem forgetting_along_one_direction
    (predict : Weights →L[ℝ] Outputs)
    (new_predict : Weights →L[ℝ] NewOutputs)
    (labels : Outputs)
    (new_labels : NewOutputs)
    (learning_rate : ℝ)
    (weights : Weights)
    (direction : Outputs) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let new_linear_predict : LinearPredictor Weights NewOutputs := new_predict
    let stepped_weights :=
      TAKE_GRADIENT_STEP new_predict new_labels learning_rate weights
    let error_after :=
      inner ℝ direction (GET_RESIDUAL linear_predict labels stepped_weights)
    let error_before :=
      inner ℝ direction (GET_RESIDUAL linear_predict labels weights)
    let new_residual := GET_RESIDUAL new_linear_predict new_labels weights
    let new_view :=
      inner ℝ (new_predict (adjoint predict direction)) new_residual
    error_after = error_before - learning_rate * new_view := by
```

*Read aloud:* each old direction is disturbed by what the new task sees of it.

**Why it is true.** Take the inner product of Section 9 with the direction and move
the two adjoints across.

![Old error along a direction from the formula against measured: the formula lies on the line of equality, the control with another direction's view scatters.](forgetting-one-direction.png)

**Measured** (1 000 draws): gap at most 1.3e-15; the control, another direction's
view, was off in every draw. As in Section 9, the agreement is true by construction.

**Key takeaway.** An old pattern the new inputs do not see is left alone.

## 11. Separate features forget nothing

**In plain words.** If the cross kernel is zero, any number of steps on the new task
leaves the old errors exactly where they were.

```lean
theorem separate_features_forget_nothing
    (predict : Weights →L[ℝ] Outputs)
    (new_predict : Weights →L[ℝ] NewOutputs)
    (cross_kernel_zero : ∀ vector, predict (adjoint new_predict vector) = 0)
    (labels : Outputs)
    (new_labels : NewOutputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP new_predict new_labels learning_rate)^[step_count]
        start_weights
    let residual_after  := GET_RESIDUAL linear_predict labels trained_weights
    let residual_before := GET_RESIDUAL linear_predict labels start_weights
    residual_after = residual_before := by
```

*Read aloud:* if `predict (adjoint new_predict vector)` is zero for every vector,
the old residual never moves.

**Why it is true.** Each step's push is zero (Section 9); induct on the step count.

![Change of the old errors against steps on the new task: flat at zero for a new task with zero cross kernel, rising to 0.32 for an overlapping one.](separate-features.png)

**Measured** (one setting): over 1 000 steps the change was at most 5.9e-16 of the
old error; the control, an overlapping task, reached 0.322.

**Key takeaway.** Features at right angles cost nothing.

## 12. Forgetting is at most the size times the distance

**In plain words.** However the weights got there, moving them a distance `d`
changes the old errors by at most `‖predict‖ × d`.

```lean
theorem forgetting_is_at_most_predict_size_times_distance
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (weights : Weights)
    (other_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let residual_change :=
      ‖GET_RESIDUAL linear_predict labels other_weights
        - GET_RESIDUAL linear_predict labels weights‖
    let weight_distance := ‖other_weights - weights‖
    let ceiling         := ‖predict‖ * weight_distance  -- operator norm: the most `predict` stretches a move
    residual_change ≤ ceiling := by
```

*Read aloud:* the change of the old residual is at most the operator norm of the
old features times the distance moved.

**Why it is true.** The change of the old residual is `predict` of the move, and a
matrix stretches a vector by at most its largest singular value.

![Change of the old errors against the distance the weights moved for 2000 moves: every point under the line of the largest stretch, half of them above the dashed line of the mean stretch.](ceiling-by-distance.png)

**Measured** (2 000 moves): no move above the ceiling (largest ratio 0.981), and the
worst direction reaches it to 1e-10. The control, the mean singular value in place
of the largest, was broken by 1 000 moves.

**Key takeaway.** Forgetting is at most what the distance moved allows.

## 13. The ceiling at one input

**In plain words.** At one old input with features of length `l`, the output moves
by at most `l` times the distance moved.

```lean
theorem output_moves_at_most_length_times_distance
    (features : Weights)
    (weights : Weights)
    (start_weights : Weights) :
    let output_here    := inner ℝ features weights
    let output_start   := inner ℝ features start_weights
    let output_change  := |output_here - output_start|
    let distance_moved := ‖weights - start_weights‖
    output_change ≤ ‖features‖ * distance_moved := by
```

*Read aloud:* one output changes by at most its feature length times the distance.

**Why it is true.** The Cauchy–Schwarz inequality.

![Change of one output against length times distance for 2000 draws: with this input's own length every point is on or under the ceiling; with the mean length of all inputs many are above.](ceiling-at-one-point.png)

**Measured** (2 000 draws): never above the ceiling; the control, the mean feature
length, was broken in 504.

Along a whole pattern of strength `s` the matching ceiling is `√s × d`, and it is
reached (**proved**, `outputs_along_a_pattern_move_at_most_root_strength_times_distance`
and `some_weight_change_moves_a_pattern_by_root_strength_times_its_length`, in
[`Steadfastness.lean`](../stubborn-and-steadfast/Steadfastness.lean)). The book
calls the list from smallest to largest ceiling the **steadfastness order**
([preliminaries](../../front-and-back-matter/preliminaries/README.md#stubbornness-order-and-steadfastness-order)).

**Key takeaway.** Inputs with short features are hard to disturb.

## 14. A move the old features cannot see

**In plain words.** If the old features cannot see a move of the weights, the old
errors after it are the old errors before it.

```lean
theorem a_move_the_old_features_cannot_see_forgets_nothing
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (weights move : Weights)
    (old_features_cannot_see_the_move : predict move = 0) :
    let old_error_before := labels - predict weights
    let old_error_after := labels - predict (weights + move)
    old_error_after = old_error_before := by
```

*Read aloud:* `predict move = 0` means no forgetting.

**Why it is true.** The model adds the effect of a move to its outputs, and here
the effect is zero. Orthogonal gradient descent removes from each step its parts
along stored slopes of the old outputs ([@farajtabar2020orthogonal], read in the paper).
When every step is passed through such a map, a whole run forgets nothing (Section 15).

![Change of the old errors against the length of the move on a log axis: moves the old features cannot see are near 1e-15, other moves near 0.5.](unseen-move.png)

**Measured** (1 000 moves): projected moves changed the old errors by at most
1.8e-15 (relative); the control, the unprojected moves, by a median 0.509.

**Key takeaway.** Hidden directions are free to use.

## 15. Projected steps forget nothing, for any number of them

**In plain words.** Pass every step on the new task through a map that drops all
the old features can see. Then no old output ever changes, whatever the new task,
the learning rate and the number of steps. This is the idea of **orthogonal
gradient descent** ([@farajtabar2020orthogonal], read in the paper) and of **gradient
projection memory** ([@saha2021gradient], read in the paper).

```lean
theorem steps_projected_off_the_old_features_forget_nothing
    (predict : Weights →L[ℝ] Outputs)
    (project : Weights →L[ℝ] Weights)
    (the_old_model_cannot_see_a_projected_step : ∀ step, predict (project step) = 0)
    (learning_rate : ℝ)
    (raw_steps : ℕ → Weights)
    (weights : ℕ → Weights)
    (each_step_is_projected :
      ∀ n, weights (n + 1) = weights n - learning_rate • project (raw_steps n))
    (step_count : ℕ) :
    predict (weights step_count) = predict (weights 0) := by
```

*Read aloud:* if the old model cannot see any projected step, then after
`step_count` projected steps its outputs are the outputs at the start.

**Why it is true.** One step changes the old outputs by `predict` of a projected
step, which is zero. Then count the steps.

**Rests on no other theorem of the repository**, only on Mathlib.

![Three panels against gradient steps on log axes. Old task: plain steps change the old outputs by about 0.3, a projection that misses one old feature by about 0.1, projected steps stay near 1e-15. New task: all three reach zero loss, the projected run last. New task partly inside the old features: plain steps reach zero, the projected run and the control stop at about 0.16, the least loss off the old features.](projected-steps.png)

**Measured** (60 weights, 15 old examples, 2 000 steps, one draw of the setting;
section T19 of [`pruning_and_forgetting.ipynb`](pruning_and_forgetting.ipynb)). The
change of the old outputs, over the old error at the start:

| new task | plain steps | projected steps | control: projection misses one old feature |
|---|---|---|---|
| 10 examples that overlap the old ones | 0.275 | 1.4e-15 | 0.113 |
| the same and 3 examples inside the old features | 0.297 | 7.3e-14 | 0.062 |

On the first task the projected run still reaches zero new loss, since 45 free
directions are left, but it moves further (4.41 against 3.49). On the second it
ends at a loss of 0.160, which is 2.2% of the starting loss: the least that any
move unseen by the old task can reach (they agree to 4e-16 of the start). Plain
steps reach zero there. With 1 000 random steps at rate 10 the projected run
changed the old outputs by 4.5e-13 at most, and the unprojected one by 213.

The theorem needs `project` to hide every step from the whole old model. In a
network the slopes are stored for a sample and change as the weights move, so
this does not carry over (**open**).

**Key takeaway.** Projecting protects the old task completely, and gives up
whatever part of the new task needs the old features.

## 16. A replay step pulls the old errors back

**In plain words.** A step on the sum of the two losses changes the old errors by
two terms: the old task's own pull towards zero, and the forgetting of Section 9.

```lean
theorem a_replay_step_pulls_the_old_errors_back
    (predict : Weights →L[ℝ] Outputs)
    (new_predict : Weights →L[ℝ] NewOutputs)
    (labels : Outputs)
    (new_labels : NewOutputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let old_error := labels - predict weights
    let new_error := new_labels - new_predict weights
    let stepped_weights :=
      weights + learning_rate • (adjoint predict old_error + adjoint new_predict new_error)
    let old_error_after := labels - predict stepped_weights
    let own_pull := predict (adjoint predict old_error)          -- the old kernel applied to the old error
    let cross_push := predict (adjoint new_predict new_error)    -- the cross kernel applied to the new error
    old_error_after = old_error - learning_rate • own_pull - learning_rate • cross_push := by
```

*Read aloud:* replay does not remove the push of the new task; it sets a pull against it.

**Why it is true.** Apply `predict` to the step and multiply out.

![Old error measured after one replay step against the formula: the points lie on the line of equality; without the old task's own pull they scatter widely.](replay-step.png)

**Measured** (1 000 draws): largest relative gap 9e-16; the control, the formula
without `own_pull`, was off in every draw. Replay is an old remedy (**recollected**
[@robins1995catastrophic]).

**Key takeaway.** Replay keeps a pull on the old task at every step.

## 17. The old loss is its lowest value plus a penalty on the move

**In plain words.** Take weights at which the old loss has no slope. At any other
weights, the squared old error is its value there plus the squared change of the
old outputs. So the old loss can be written without the old data: it needs those
weights and one matrix.

```lean
theorem the_old_loss_is_its_lowest_value_plus_a_penalty_on_the_move
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (best_weights weights : Weights)
    (old_loss_has_no_slope_at_the_best_weights :
      adjoint predict (labels - predict best_weights) = 0) :
    let old_error := labels - predict weights
    let lowest_old_error := labels - predict best_weights
    let change_of_the_old_outputs := predict (weights - best_weights)
    ‖old_error‖ ^ 2 = ‖lowest_old_error‖ ^ 2 + ‖change_of_the_old_outputs‖ ^ 2 := by
```

*Read aloud:* old error squared equals lowest error squared plus the squared change
of the outputs.

**Why it is true.** Write the error as the lowest error minus the change. The cross
term is the slope of the loss at the best weights, which is zero.

![The old loss along a line through its best weights: the measured points lie on the curve lowest loss plus penalty; the formula around weights moved by 0.1 is off at every point.](penalty-is-the-old-loss.png)

**Measured** (80 examples, 60 weights, 1 000 draws): the two agree to 1e-15; the
control, best weights moved by 0.1, is off at every point.

The matrix is the curvature (Hessian) of the old loss. For this squared loss it is
also the Fisher information used by elastic weight consolidation, which keeps only
its diagonal ([@kirkpatrick2017overcoming], read in the paper; not in Lean).

**Key takeaway.** For a model linear in its weights, curvature replaces the data.

## 18. The slope of the penalty is the slope of the old loss

**In plain words.** At every setting of the weights, the penalty and the old loss
have the same slope. So a gradient step with the penalty is the step replay takes.

```lean
theorem the_slope_of_the_penalty_is_the_slope_of_the_old_loss
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (best_weights weights : Weights)
    (old_loss_has_no_slope_at_the_best_weights :
      adjoint predict (labels - predict best_weights) = 0) :
    let old_error := labels - predict weights
    let slope_of_the_penalty := adjoint predict (predict (weights - best_weights))
    let slope_of_the_old_loss := - adjoint predict old_error
    slope_of_the_penalty = slope_of_the_old_loss := by
```

*Read aloud:* `adjoint predict (predict (weights − best_weights))` is minus
`adjoint predict old_error`.

**Why it is true.** Split the old error as in Section 17; the part at the best
weights has no slope. That whole runs then coincide follows by induction
(**argued**; not stated in Lean).

![Left: slope of the penalty against slope of the old loss by central differences, on the line of equality. Right: histograms of the relative gap, near 1e-10 at the best weights and near 0.01 when they are moved.](slope-of-the-penalty.png)

**Measured** (100 draws, one setting): relative gap at most 3.7e-10 against finite
differences; the control, best weights moved by 0.1, at least 7.7e-3. In the run
of Section 23 the full penalty followed replay's weights at every step to 2e-15.

**Key takeaway.** A penalty by the whole curvature is replay.

## 19. Fitting one new input changes an old output by the similarity ratio

**In plain words.** Correct the output at one new input by the shortest move. The
output at an old input changes by `cross_kernel / new_kernel` times the
correction. Call that the **similarity ratio**: how alike the model finds the two
inputs, over how large it finds the new one.

```lean
theorem fitting_one_new_input_changes_an_old_output_by_the_similarity_ratio
    (old_feature : Weights)
    {new_feature : Weights}
    (new_feature_ne_zero : new_feature ≠ 0)
    (new_error : ℝ) :
    let new_kernel := inner ℝ new_feature new_feature
    let cross_kernel := inner ℝ old_feature new_feature
    let move := (new_error / new_kernel) • new_feature
    let change_of_the_new_output := inner ℝ new_feature move
    let change_of_the_old_output := inner ℝ old_feature move
    change_of_the_new_output = new_error
      ∧ change_of_the_old_output = cross_kernel / new_kernel * new_error := by
```

*Read aloud:* the new output changes by the new error, the old one by the ratio
times it.

**Why it is true.** The move is a multiple of the new features, so both changes are
inner products with them.

![Formula against measured change of the old output per unit of correction: the similarity ratio lies on the line of equality, the control with the old input's length below does not.](one-new-input.png)

**Measured** (10 000 random pairs, 2 to 50 dimensions): relative gap at most
9.1e-13; the control, the old input's squared length in the denominator, was off in
0.999 of pairs. The measured change is computed from the same nearest move that the
ratio comes from, so the agreement is true by construction and is not evidence.

The correction is the ratio times the new error, and both depend on the model
(**proved**). Gradient descent on the one new input makes this move (**proved**, [below](#also-proved-how-far-the-weights-move); first read from
`gradient_descent_fit_is_the_nearest_fit` and Section 20).

**Key takeaway.** For one input, more parameters help when they lower the ratio or the new error.

## 20. No move that fits the new input is shorter

**In plain words.** Every other move that corrects the new output by the same amount
is at least as long.

```lean
theorem no_move_that_fits_the_new_input_is_shorter
    {new_feature : Weights}
    (new_feature_ne_zero : new_feature ≠ 0)
    (new_error : ℝ)
    (other_move : Weights)
    (other_move_fits_the_new_input : inner ℝ new_feature other_move = new_error) :
    let new_kernel := inner ℝ new_feature new_feature
    let nearest_move := (new_error / new_kernel) • new_feature
    ‖nearest_move‖ ≤ ‖other_move‖ := by
```

*Read aloud:* the nearest move is the nearest.

**Why it is true.** By Cauchy–Schwarz the correction is at most the length of the
feature times the length of the move.

![Histogram of the length of other fitting moves over the length of the nearest one: all are at or above 1; the control at 0.9 is left of them.](shortest-move.png)

**Measured** (10 000 pairs): the shortest other move was 1.000012 times as long. The
control, 0.9 of the nearest move, is shorter and misses the new output by 10% (the
10% follows from how the control is built).

**Key takeaway.** You cannot correct an input with less movement.

## 21. Inputs at right angles forget nothing

**In plain words.** If the old and new features are at right angles, fitting the
new input leaves the old output alone.

```lean
theorem inputs_at_right_angles_forget_nothing
    {old_feature new_feature : Weights}
    (features_are_at_right_angles : inner ℝ old_feature new_feature = 0)
    (new_error : ℝ) :
    let new_kernel := inner ℝ new_feature new_feature
    let move := (new_error / new_kernel) • new_feature
    inner ℝ old_feature move = 0 := by
```

*Read aloud:* zero similarity, zero change.

**Why it is true.** The move is along the new features, which the old input does not see.

![Histogram of the change of the old output: near 1e-16 for features at right angles and between 0.001 and 1 for the control.](right-angles.png)

**Measured** (10 000 pairs): largest scaled change 7.2e-15; before the right angle
was made, every pair changed by over 1e-6.

**Key takeaway.** Inputs the model keeps apart do not disturb each other.

## 22. A small network

The theorems are about a model linear in its weights. A network is not. This is
what a small one did (**measured**, one seed). A ReLU network 784-128-128-10 learned
the MNIST digits 0 to 4 with a squared loss (probe accuracy 98.2% on 500 test
images), then the digits 5 to 9 with the same ten outputs. The stand-in for the
size of the old features is the largest stretch of the probe's outputs by a small
move of the weights after the first task (largest singular value of the Jacobian),
67.0.

**The ceiling held, and was not very loose.** At the rates 0.01, 0.03, 0.1 and 0.3,
read at 1 to 1 000 steps, the change of the old outputs was at most size times
distance in all 28 readings (H1, **held**), at most 0.579 of it and as little as
0.091. The prediction that it would stay under 0.5 (H2) **failed**: the first steps
use 0.58 of the ceiling. The control, the stretch of a random move, was broken in
every reading (by at least 7.6 times). Change rose with distance (rank correlation
0.99, against 0.84 with the number of steps; H3 **held**). The old accuracy fell
from 98.2% to 1% after 1 000 steps at rate 0.1.

![Two panels against the distance moved, for four learning rates. Left: the change of the old outputs falls under the line size times distance, above the dashed line of a random move's stretch, and the four rates lie on one curve. Right: change over ceiling starts near 0.58 and falls to 0.09.](network-distance.png)

**A smaller rate was not gentler.** Run until the loss on the new task first fell to
0.1, the rates 0.01, 0.03 and 0.1 needed 1236, 413 and 124 steps and arrived having
moved 1.61, 1.61 and 1.62, with the old outputs changed by 23.62, 23.63 and 23.63
(H4, **held**: the largest is 1.0006 times the smallest). The old accuracy was 12.8%
in all three.

**One new input followed the similarity ratio.** For 300 pairs of an old image and
a new one, the old output's change per unit of correction (correction 0.1) matched
the ratio computed from the network's slopes: correlation 0.996, median gap 0.012
(H5, **held**). Shuffled ratios gave −0.11 and pixel cosine alone 0.72. With a
correction of 1 the correlation was 0.97 and the gap 0.042 (no prediction).

![Two panels of the measured change of the old output per unit correction against the similarity ratio. With correction 0.1 the points hug the line of equality; with correction 1 they scatter a little more; shuffled ratios form a cloud.](network-new-input.png)

**The cross kernel said which new task forgets.** New tasks were the digits 5 to 9
with 0%, 25%, 50%, 75% and 100% of the pixels permuted. The **push** is the cross
kernel applied to the new error at the start. After one small step the change of
the old outputs was rate times push to within 0.07% (H6a, **held**; the control,
another task's push, missed by at least 17%). After 100 steps the five changes were
ordered as the five pushes (rank correlation 1.0, H6b **held**): from 18.4 with no
pixels permuted down to 12.2 with all of them, and old accuracy 41% up to 97%. The
permuted tasks were also learned less (new accuracy 84% down to 73%), so this is not
a comparison at equal learning.

![Left: the change of the old outputs after one step against rate times push, five points on the line of equality. Right: the change after 100 steps against the push, rising from the fully permuted task to the unpermuted one.](network-cross-kernel.png)

## 23. The remedies in a model and in a network

**The linear setting.** 60 weights, 15 old examples, 10 new examples that overlap
them, started at a fit of the old task, 200 gradient steps (**measured**, one draw).

| run | old loss at step 200 | new loss at step 200 |
|---|---|---|
| no remedy | 1.677 | 7e-26 |
| steps projected onto moves the old features cannot see (orthogonal gradient descent) | 8e-29 | 5e-12 |
| replay | 0.0000116 | 0.0000050 |
| penalty by the whole curvature matrix | replay's weights at every step, to 2e-15 | |
| penalty by the diagonal only | 1.292 | 0.216 |
| control: a plain pull towards the old weights | 1.228 | 0.246 |

All numbers in this table are **measured**. What is **proved** is narrower: that
projected steps leave the old outputs alone for any number of steps (Sections 14
and 15), that a replay step is the formula of Section 16, and that the full penalty
has replay's slope (Section 18). No theorem says that replay brings the old loss back to zero. The
diagonal kept little here, where the features are dense and random.

![Loss on the old and new task against gradient steps for the six runs: no remedy rises to 1.68, projected stays at zero, replay and the full penalty rise and return to zero, the diagonal penalty and the plain pull level near 1.25.](four-ways-linear.png)

**A network.** A ReLU network 784-256-256-10, 10 000 MNIST images (task A) and then
the same with pixels permuted (task B), four ways from the same weights.

| run | accuracy on A after B | accuracy on B | forgetting, points | share of plain | distance moved |
|---|---|---|---|---|---|
| no remedy | 86.99 | 92.25 | 3.38 | 1 | 4.15 |
| replay, 1 000 stored images | 88.97 | 92.60 | 1.40 | 0.41 | 5.03 |
| penalty, diagonal, strength 100 | 89.16 | 91.19 | 1.21 | 0.36 | 3.92 |
| projection, 200 stored slopes | 89.60 | 92.27 | 0.77 | 0.23 | 4.19 |

The prediction, that each remedy would leave at most half the plain forgetting, was
**not testable** by its own rule: the plain forgetting had to be at least 5 points
and was 3.38. For the record all three left under half (**measured**, one seed, no
verdict). Note that replay moved *further* than no remedy and forgot less: distance
sets a ceiling, not the amount.

The penalty strengths 1 000 and 10 000 diverged. A step on the penalty alone
multiplies the distance to the old weights by `1 − rate × strength × importance`
(chapter [The largest step](../../connection-to-how-training-works/the-largest-step/README.md)),
so it needs `rate × strength × largest importance` under 2; here the product was
0.49, 4.9 and 49 (**measured**; the bound is **proved** for a linear model).

![Accuracy on A and B after task B, and forgetting of A, for the four runs: 3.38, 1.40, 1.21 and 0.77 points.](network-remedies.png)

### A harder pair of tasks, five seeds

The plain run above forgot under 5 points, so the prediction could not be tested. It was run
again (23 Dec 2026) with a harder task B: the same pixels permuted, and every label moved up
by one, on the same ten outputs. Everything else is as above, with five seeds; the numbers
are medians.

| run | forgetting, points | share of plain | accuracy on B |
|---|---|---|---|
| no remedy | 12.82 | 1 | 91.52 |
| replay, 1 000 stored images | 1.21 | 0.09 | 91.24 |
| penalty, diagonal, strength 100 | 1.33 | 0.10 | 89.91 |
| projection, 200 stored slopes | 2.06 | 0.16 | 91.85 |

The prediction, that each remedy leaves at most half the plain forgetting with at most 5
points of accuracy on B given up, **held** for all three (**measured**). The penalty
strengths 1 000 and 10 000 diverged in all five seeds, so strength 100, the smallest tried, was chosen every time.

### How much of the curvature the diagonal keeps

**In plain words.** A move changes the old outputs by a sum, one part for each weight:
`move_i × feature_i`. The old loss rises by half the squared length of the sum. The diagonal
penalty keeps only the sum of the squared lengths of the parts, and drops every product of
two different parts. Three statements say what that costs (all **proved**, in
[`DiagonalPenalty.lean`](DiagonalPenalty.lean)). Averaged over the signs of the parts, the
full curvature is the diagonal one.

```lean
theorem the_mean_of_the_full_curvature_over_all_signs_is_the_diagonal_curvature
    {count : ℕ}
    (part : Fin count → Outputs) :
    let with_signs := fun signs : Fin count → Bool => fun index => FLIP (signs index) (part index)
    let sum_over_signs := ∑ signs : Fin count → Bool, GET_FULL_CURVATURE (with_signs signs)
    sum_over_signs = 2 ^ count * GET_DIAGONAL_CURVATURE part := by
```

It is at most the number of parts times the diagonal one.

```lean
theorem the_full_curvature_is_at_most_the_count_times_the_diagonal_curvature
    {count : ℕ}
    (part : Fin count → Outputs) :
    GET_FULL_CURVATURE part ≤ count * GET_DIAGONAL_CURVATURE part := by
```

And if every two parts are at a cosine of at most `coherence`, the two differ by at most
`coherence × (count − 1)` times the diagonal one.

```lean
theorem with_nearly_orthogonal_features_the_diagonal_curvature_is_nearly_the_full_one
    {count : ℕ}
    (part : Fin count → Outputs)
    {coherence : ℝ}
    (coherence_nonneg : 0 ≤ coherence)
    (every_two_are_nearly_orthogonal : ∀ first second, first ≠ second →
      |⟪part first, part second⟫| ≤ coherence * ‖part first‖ * ‖part second‖) :
    let full := GET_FULL_CURVATURE part
    let diagonal := GET_DIAGONAL_CURVATURE part
    |full - diagonal| ≤ coherence * (count - 1) * diagonal := by
```

**When that is enough.** The diagonal is the whole curvature when the features of different
weights are at right angles, and it is close when `coherence × (count − 1)` is small. A move
whose signs have nothing to do with the features gets the right curvature on average. A move
that training makes is not such a move. In the network of width 256, with the Fisher matrix
of 1 000 images of A, the full curvature along the move of the plain run was 9.9 times the
diagonal one on the original pair and 17.7 times on the harder pair (predicted at least 3 on
the original pair: **held**). With the signs of the same move drawn at random (by the first statement the mean must be near 1, so this checks the code and is no evidence) it was 0.99
times (**measured**, five seeds, medians). So the diagonal penalty sees about a tenth of the
cost of the move training wants to make. It still cut the forgetting to a tenth on the harder
pair, at a strength of 100: a penalty strength can make up a factor that is about the same in
every direction (**argued**; whether the factor is the same in the directions that matter is
**open**).

![Bars of full curvature over diagonal curvature: 9.9 for the plain move on the original pair, 17.7 on the harder pair, and 0.99 for the same move with random signs.](diagonal-curvature.png)

***Measured** by [`forgetting_harder.ipynb`](forgetting_harder.ipynb), width 256, five seeds. The dashed line is 1, where the diagonal is the whole curvature.*

## 24. Do more parameters help?

The ceiling of Section 3 does not settle it, since more parameters can also enlarge
the old features. Section 19 does, for one input. Two ways of adding parameters were
**measured**, with the prediction written first (it **held**).

- **A wider random layer does not lower the ratio.** For random ReLU features of two
  inputs at a right angle the mean ratio is 0.384, 0.322, 0.316, 0.320 and 0.319 at
  widths 16 to 4 096; for cosine 0.9 it is 0.925, 0.919, 0.909, 0.910 and 0.910.
  The infinite-width limits are `1/π = 0.318` and 0.9095 (from the arc-cosine
  kernel of [@cho2009kernel], read in the paper). Width only makes the ratio less random.
- **More independent directions in the inputs do.** For independent random inputs
  the mean size of the ratio is `0.80 / √dimension`: 0.20 in 16 dimensions, 0.012 in
  4 096.

![Left: the similarity ratio of random ReLU features against width, means on the limits 0.9095 and 0.3183 with narrowing bands. Right: the mean ratio for independent inputs falling with dimension on the line root of 2 over pi times the dimension.](width-and-similarity.png)

**A trained network** (the tasks of Section 23 at four widths, one seed):

| width | accuracy on A after A | on A after B | on B after B | forgetting, points |
|---|---|---|---|---|
| 32 | 90.01 | 86.00 | 91.49 | 4.01 |
| 128 | 90.25 | 86.19 | 91.69 | 4.06 |
| 512 | 90.51 | 88.29 | 92.48 | 2.22 |
| 2 048 | 91.47 | 89.79 | 92.87 | 1.68 |

The prediction that width does not cure forgetting was **not testable** by its own
rule (4.01 points, under 5). For the record the forgetting at width 2 048 was 0.42
of that at 32, so with a verdict it would have failed. That agrees with the report
that wide networks forget less ([@mirzadeh2022wide], read in the paper). Why is
**open** here.

![Accuracy and forgetting against the width of the two hidden layers: forgetting 4.0, 4.1, 2.2 and 1.7 points at widths 32, 128, 512 and 2048.](network-width.png)

### Where the gain from width comes from

The same widths with five seeds, and the harder pair of Section 23 (23 Dec 2026). The
**linearised** network is the network after task A with its output replaced by its first-order
expansion in the weights, then trained on B with the same batches. It has the starting kernel
and no change of features. Medians of five seeds.

| width | forgetting, original pair | linearised | forgetting, harder pair | linearised | change of A's features, original pair |
|---|---|---|---|---|---|
| 32 | 4.01 | 20.6 | 16.2 | 30.2 | 0.30 |
| 128 | 2.70 | 12.1 | 11.5 | 20.3 | 0.29 |
| 512 | 2.57 | 11.3 | 13.7 | 18.8 | 0.29 |
| 2 048 | 1.68 | 7.0 | 12.8 | 15.6 | 0.30 |

Two predictions were written first. That the linearised network's forgetting at width 2 048
is at most 0.75 of that at 32 **held** (0.34). That the features of A, the last hidden layer
on A's test images, move at most half as much at width 2 048 **failed**: the relative change
was 1.01 times that at 32. So on the original pair the gain from width is not that wider
networks change their features less. It is already in the kernel the network has when task B
starts (**measured**). This kernel is that of all the weights after training on A, not that of
one random layer of Section 19, whose ratio does not move with width. Why it changes with
width is **open**. The trained network forgot less than its linearisation at every width, so
changing the features helped here. On the harder pair width helped less: the share at 2 048
was 0.79, so the prediction that the forgetting there is at least half of that at 32
**held**.

![Forgetting against width on two panels, the original and the harder pair, median and range of five seeds. The linearised network lies above the trained one and falls with width on both pairs; the trained one falls on the original pair and hardly on the harder.](width-and-the-linearised-network.png)

***Measured** by [`forgetting_harder.ipynb`](forgetting_harder.ipynb), five seeds. Circles: the trained network. Squares: the linearised network. The band is the range over seeds.*

## 25. What to do with it

- **Watch how far the weights move.** For a model linear in its weights the old
  errors change by at most size times distance (**proved**). In a small network the
  linearised ceiling held (**measured**, one seed).
- **Do not count on a small learning rate to be gentle.** Reaching the same new-task
  loss, three rates moved the same distance and forgot the same (**measured**, one
  seed, plain gradient descent). Stopping earlier, at a higher new loss, moves less.
- **Check how alike old and new inputs are to the model before fine-tuning.** One new
  input disturbs an old output by the similarity ratio times the correction
  (**proved** for a linear model; **measured** in a network).
- **If you can keep some old data, replay it.** Each step then carries the old task's
  own pull (**proved**). 1 000 stored images left 0.41 of the forgetting (**measured**,
  one seed).
- **If you cannot keep the data, keep the curvature.** The whole matrix is replay
  (**proved** for a linear model). The diagonal is what fits in memory: it kept
  little in the dense linear setting and left 0.36 of the forgetting in the network
  (**measured**), and 0.10 on a harder pair (five seeds). It is the whole curvature only
  when the features are at right angles (**proved**), so tune its strength.
- **Keep `rate × penalty strength × largest importance` under 2** (**proved** for a
  linear model, on the penalty alone, in the chapter on the largest step; two of
  three strengths here diverged, **measured**).
- **If you can tell which moves the old model sees, project the steps.** A run of
  steps it cannot see changes no old output, for any length and rate (**proved**,
  linear model). The price is a longer trip (2 against 1.41 by hand), and what
  needs the old features is not learned (**measured**, Section 15). In a network,
  200 stored slopes left 0.23 of the forgetting, not zero (**measured**, one seed).
- **Do not count on width alone** (**measured**: a random layer keeps the ratio; a
  trained network forgot less when wider but not nothing).
- **When pruning, ask whether the cut weights carry strength in the directions your
  labels use.** If not, the cost along them is zero (**proved**). How to find such
  weights in a real network is **open** here.

## Also proved: how far the weights move

Two statements about gradient descent itself, in [`Moves.lean`](Moves.lean) (**proved**).

**When a fit exists, the weights never move farther than the travel**, at any step, arrived or not, if `learning_rate × |predict|² ≤ 1`. Section 3 asks that descent has arrived at a fit; this does not.

```lean
theorem gradient_descent_never_moves_farther_than_the_travel_when_a_fit_exists
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (learning_rate : ℝ) (learning_rate_is_not_negative : 0 ≤ learning_rate)
    (step_is_small : learning_rate * ‖predict‖ ^ 2 ≤ 1)
    (start_weights : Weights) (a_fit_exists : ∃ fit, predict fit = labels)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] start_weights
    let travel := GET_TRAVEL linear_predict labels start_weights
    ‖trained - start_weights‖ ≤ travel := by
```

It is true because along each eigenvector of the model the weights cover a share between zero and one of the way to any fit, after any number of steps.

![Distance moved over travel against gradient steps, largest over 200 random linear problems. At rate times squared size 1 the curve rises to 1 and stays there; at 1.9 it passes 1.7.](weight-moves.png)

**Measured** ([`weight_moves.ipynb`](weight_moves.ipynb), 200 problems, one seed, [prediction](PREDICTIONS-weight-moves.md) held): the largest ratio was 1.000000000000004; above the step size condition it reached 1.74.

**One new input moves the weights by exactly `(error / |features|²) × features`**, in the limit of gradient descent on it, for `0 < learning_rate × |features|² < 2`.

```lean
theorem training_on_one_new_input_moves_the_weights_by_error_over_squared_length_times_features
    (features : Weights) (features_ne_zero : features ≠ 0)
    (target learning_rate : ℝ) (start_weights : Weights)
    (step_is_positive : 0 < learning_rate * ‖features‖ ^ 2)
    (step_is_under_the_edge : learning_rate * ‖features‖ ^ 2 < 2) :
    let error := target - inner ℝ features start_weights
    let move := (error / ‖features‖ ^ 2) • features
    Tendsto (fun step_count =>
        (TAKE_STEP_ON_ONE_INPUT features target learning_rate)^[step_count]
          start_weights)
      atTop (𝓝 (start_weights + move)) := by
```

It is true because every step is along the features, and the error is multiplied by `1 − learning_rate × |features|²` each time.

## How this meets the squiggly line

The main idea is travel, from the chapter [Travel](../../why-networks-obey-it/travel/README.md). In pruning with tight features on both sides, cutting weights raises the travel by the root of the strength ratio (Section 4). In forgetting, the travel of the new task is the ceiling on what the old task can lose (Section 3). Both use the kernel and strength of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), and pruning uses one factor per step (chapter [One factor, again and again](../../a-map/one-factor/README.md)).

## Which points stay put: steadfastness

Pruning and a new task both move the weights. How far the output at point `i` can move for a
weight change of a given length is set by one number, the sum of the point's squared features,
`K[i, i]`: the squared change is at most `K[i, i]` times the squared length of the change
(**proved**, `output_at_a_point_moves_at_most_root_steadfastness_times_distance`). The book calls
a point with a small number **steadfast**. Deleting weights is such a change, so the ceiling holds
for pruning too.

It is a ceiling and not a forecast. On 200 random ReLU features, the rank correlation across 12
points between `√K[i, i]` and the damage of pruning the smallest weights was 0.13 (**measured**,
200 seeds), and the prediction of more than 0.3 **failed**. The account is
[Stubbornness and steadfastness](../stubborn-and-steadfast/README.md).

## What is not shown

- **That real networks contain tickets**, and that cutting the smallest weights
  finds the unused directions. **Open**. Frankle and Carbin report such subnetworks in
  small networks ([@frankle2019lottery], read in the paper).
- **The starting function.** The two models are compared from the same starting
  error. Dropping weights also changes what a model computes before training.
- **Deep networks.** All theorems are for fixed features. Kernels of a deep network
  do not simply add when weights are removed, and its cross kernel changes as it
  trains. The network measurements of Section 22 are one seed, one small network,
  one pair of tasks each. **Open**.
- **Whole trajectories.** That replay and the full penalty give the same run is
  **argued** and measured, not stated in Lean.
- **Projection in a network.** Section 15 assumes the projection hides each step
  from the whole old model. Stored slopes of a sample in a network do not: **open**.
  Nor is it proved how much of a new task a projected run must leave unlearned
  (**measured** in one setting).
- **The diagonal penalty.** How far the diagonal can be from the whole curvature is bounded
  (**proved**, linear model) and measured in one network. Why the penalty worked there while
  seeing a tenth of the cost is **argued**.
- **That replay returns the old loss to zero.** **Measured** in one setting; no theorem.
- **Why a trained wide network forgets less.** It is in the kernel at the start of task B and
  not in a smaller change of features (**measured**). Why that kernel changes with width is
  **open**.
- **The limits of infinite width** (`1/π`, 0.9095) and the mean ratio
  `√(2/(π × dimension))` are from the literature ([@cho2009kernel], read in the paper) and
  **argued**, and both are measured.
- **A small learning rate at matched loss** (H4) is **measured** only, with plain
  full-batch gradient descent; momentum, Adam and weight decay were not tried.

## Run it yourself

[`pruning_and_forgetting.ipynb`](pruning_and_forgetting.ipynb) has claims 0 to 5 (the
hand examples and the earlier linear checks), one check and control for each theorem
(T1 to T19, except T12 and T13, Sections 16 and 17, which are in the other
notebook) and the six network hypotheses of Section 22. Of 58 checks and
controls none failed (some of them, said in Sections 5, 6, 9, 10, 19 and 20, hold by
how the data is built); of the hypotheses, H1, H3, H4, H5, H6a and H6b held and H2
failed. Two runs gave the same results file. T19 (Section 15) was added later, stands
alone on the CPU and saves `projected_steps_results.json`; its seven checks and
controls all passed. Run it from this folder (a graphics
card is used; a few minutes):

```bash
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base pruning_and_forgetting.ipynb
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base forgetting_remedies.ipynb
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base forgetting_harder.ipynb
```

The second has the remedies and width runs of Sections 16, 17, 23 and 24: eight
checks of formulas, which all hold and whose controls fail as they should, and three
hypotheses, of which one held and two were not testable. The third notebook repeats the two
untestable ones on a harder pair and adds the width and curvature runs, five seeds; it runs on
the graphics card, one seed per execution.

## Check yourself

1. The kept weights have strength 2 along a direction and the dropped weights have
   strength 0 there. After 10 steps, how do the pruned and whole models compare
   along it?
2. Learning rate 0.1, kept strength 1, dropped strength 4. What share of the error
   is left after 2 steps for each model?
3. The old features have size 3 and the new task's travel is 0.5. Gradient descent
   fits the new task. At most how much can the old errors change?
4. The old input has features `(3, 0)` and the new input `(1, 1)`. Fitting the new
   input needs a correction of 2. By how much does the old output change?
5. Learning rate 0.05, a penalty of strength 500, largest importance 0.3. Is a step
   on the penalty stable?

**Answers.** (1) Equal errors, by `winning_ticket`, given the same start. (2) The
whole strength is 5 and `0.1 × 5 = 0.5 ≤ 1`: the whole model has `0.5² = 0.25`
left, the pruned model `0.9² = 0.81`. (3) At most `3 × 0.5 = 1.5`
(`forgetting_is_at_most_predict_size_times_travel`). (4) The ratio is
`(3 × 1) / (1 + 1) = 1.5`, so the old output changes by 3. (5) No:
`0.05 × 500 × 0.3 = 7.5`, above 2.

## Key takeaways

- Forgetting goes only through the cross kernel, and is at most size times distance
  (**proved** for a model linear in its weights).
- A fitted new task's travel bounds it (**proved**).
- Pruning is free along directions the cut weights did not serve, and with tight
  features it moves the fit farther (**proved**).
- Steps the old model cannot see change no old output, however many there are
  (**proved**); what needs the old features is then not learned (**measured**).
- Replay and the full curvature penalty act on the forgetting directly
  (**proved**); how much any remedy saves in a network is **measured** once.
- At equal new-task loss, a smaller rate forgot the same (**measured**, one seed).

## Our contributions

The bounds are elementary facts of linear models and most remedies are known; the page adds proofs in Lean, measurements on small networks and one failed prediction.

- **Negative result.** The prediction was that the change of the old outputs in a small network
  would stay under 0.5 of the ceiling (size of the old features times distance moved). It reached
  0.579 (one seed). **failed**.
- **New measurement.** In the same network, three learning rates run to the same loss on the new
  task moved the same distance (1.61 to 1.62) and changed the old outputs by the same amount
  (23.62 to 23.63), with plain full-batch gradient descent and one seed. **measured**.
- **New measurement.** The change of an old output per unit of correction on one new image matched
  the similarity ratio computed from the network's slopes, with correlation 0.996 over 300 pairs
  (one seed). **measured**.
- **New proof in Lean.** Facts about forgetting and its remedies in a model linear in its weights;
  the proofs checked by Lean (`forgetting_is_at_most_predict_size_times_travel`,
  `steps_projected_off_the_old_features_forget_nothing`) were written for this book. **proved**.
- **New proof in Lean.** Gradient descent on a linear model is never farther from the start than
  the travel, and on one input it moves the weights by `(error / |features|²) × features`. Both
  are textbook facts. **proved**.
- **New measurement.** On MNIST with a harder second task, replay, the diagonal penalty and projection left 9, 10 and 16 per cent of the plain forgetting (five seeds). **measured**.
- **New measurement.** A linearised network forgets less when wider, while the features of the first task move as much at every width (five seeds). **measured**.
- **New measurement.** Along the move of plain training the full curvature was 9.9 times the diagonal one, and 0.99 times with random signs, which the proof requires to be near 1 (five seeds). **measured**.
- **Known.** Catastrophic forgetting (McCloskey and Cohen; French) and its remedies: replay,
  elastic weight consolidation (Kirkpatrick et al. 2017 [@kirkpatrick2017overcoming]) and orthogonal gradient descent
  (Farajtabar et al. 2020).
- **Known.** Forgetting in linear models (Evron et al. 2022) and the lottery ticket hypothesis
  (Frankle and Carbin 2019).

## Bibliography

- [@frankle2019lottery]
- [@kirkpatrick2017overcoming]
- [@mccloskey1989catastrophic]
- [@french1999catastrophic]
- [@robins1995catastrophic]
- [@farajtabar2020orthogonal]
- [@evron2022catastrophic]
- [@cho2009kernel]
- [@mirzadeh2022wide]
- [@saha2021gradient]

Previous: [Benign overfitting](../benign-overfitting/README.md) · Next: [The dimpled manifold](../the-dimpled-manifold/README.md)
