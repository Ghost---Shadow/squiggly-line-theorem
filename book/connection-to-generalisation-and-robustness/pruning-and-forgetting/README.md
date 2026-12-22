# Pruning and forgetting

**In the repository:**
[`Pruning.lean`](../fitting-the-noise-without-paying/Pruning.lean),
[`Forgetting.lean`](Forgetting.lean),
[`ForgettingRemedies.lean`](ForgettingRemedies.lean),
[`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean),
notes [`lottery-ticket.md`](../lottery-ticket/README.md) and
[`README.md`](README.md).
**You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [New inputs](../../a-map/new-inputs/README.md).

## The idea

Two habits of people who train models look unrelated. They cut weights
out of a trained network, because most of them seem unneeded. And they
train a network on a second task, and watch it lose the first.

Both are a change to a model that already fits something. In the book's
terms, both are a change to the kernel of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), and a fixed kernel
says exactly what the change costs.

Pruning takes weights away. More weights put the fit nearer (the chapter [Travel](../../why-networks-obey-it/travel/README.md)),
so fewer weights should put it farther. Yet the **lottery ticket**
hypothesis says a small network inside a big one can do as well
(**recollected**: Frankle and Carbin 2019 [@frankle2019lottery]). The proof says when both are
true.

Forgetting is the loss of an old task after training on a new one
(**recollected**: McCloskey and Cohen 1989 [@mccloskey1989catastrophic]; French 1999
[@french1999catastrophic]). The usual
remedies protect the weights the old task relied on (**recollected**:
Kirkpatrick et al. 2017 [@kirkpatrick2017overcoming]). The proof says
that a step on the new task reaches the old task only through one table:
how alike the model finds the old inputs and the new ones.

> Pruning subtracts a kernel, so it slows training and moves the fit
> farther, and it costs nothing along a direction where the dropped
> weights had no strength. A step on a new task changes the old errors
> only through the cross kernel, and by at most the new task's travel
> times the size of the old features.
>
> Against forgetting: a replay step adds the old task's own pull, a penalty by the old
> task's curvature is replay without the data, and a move the old features cannot see
> forgets nothing. Fitting one new input changes an old output by the similarity ratio of
> the two inputs, and more parameters help only when they lower it.

## An example you can do by hand

**Pruning.** Take learning rate 0.1. Along one direction of the labels
the kept weights have strength 2 and the dropped weights have strength 3.
The whole model has strength 5.

- The whole model multiplies its error by `1 − 0.1 × 5 = 0.5` per step.
- The pruned model multiplies it by `1 − 0.1 × 2 = 0.8` per step.

After 3 steps the whole model has `0.5³ = 0.125` of its error left and
the pruned model has `0.8³ = 0.512`. Now suppose the dropped weights had
strength 0. Both models would multiply by 0.8, and nothing is lost.

**Forgetting.** Take learning rate 0.2. At one old input the old error is
1. The cross kernel between that input and the one new input is 0.5, and
the new error is −4. One step on the new task gives

```
old error after = 1 − 0.2 × 0.5 × (−4) = 1.4
```

The step fixed the new input and made the old error larger. If instead
the cross kernel were 0, the old error would stay 1.

![Diagram of the two examples, a schematic drawn by a notebook from the chapter's numbers: the share of the error left over three steps, 0.5, 0.25, 0.125 for the whole model against 0.8, 0.64, 0.512 for the pruned one; and the cross kernel 0.5 between an old input with error 1 and a new input with error minus 4, which turns the old error into 1.4, against 1 for a cross kernel of 0.](../../fundamentals-bias-and-variance/bias-and-variance/diagram-pruning-and-cross-kernel.png)

*Diagram of the two examples above, drawn from their numbers by the notebook [`diagrams.ipynb`](../../fundamentals-bias-and-variance/bias-and-variance/diagrams.ipynb); it is a schematic, not a measurement. On the left the pruned model keeps more of its error at every step. On the right the red bar is the only one that moves, and it moves because the cross kernel is not zero.*

## The statement

The chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) defined the kernel as `predict (adjoint predict ...)`. For
pruning, `whole_predict` is the model with all its weights, `kept_predict`
is the model with the weights you keep, and `dropped_predict` is the model
with the weights you cut. `IS_KERNEL_SUM` says the whole kernel is the
kept kernel plus the dropped kernel. `strengths_add` says that along a
direction where the kept weights have one **strength** (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)) and
the dropped weights have another, the whole model has the sum.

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

*Read aloud:* after any number of steps, the pruned model has at least as
large a share of its error left as the whole model. The condition
`whole_rate_le_one` keeps the learning rate small enough that the whole
model does not overshoot.

Two more results finish the pruning half. `winning_ticket` says that if
the dropped weights have no strength along a direction, the pruned and
whole models keep the same error along it at every step, given the same
starting error. `pruning_moves_the_fit_farther` says that with tight features
(the chapter [Travel](../../why-networks-obey-it/travel/README.md)) on both sides, the travel of the pruned model times
`√kept_strength` equals the travel of the whole model times
`√(kept_strength + dropped_strength)`.

For forgetting there is one set of weights and two tasks. The old task has
`predict` and `labels`. The new task has `new_predict` and `new_labels`.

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

*Read aloud:* a gradient step on the new task changes the old errors by
the learning rate times the **cross kernel** applied to the new errors.
The cross kernel is `predict (adjoint new_predict ...)`: the the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)
kernel, but with the old inputs on one side and the new inputs on the
other. The weights do not appear.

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

*Read aloud:* if gradient descent fits the new task, the old errors have
changed by at most the size of the old features times the new task's
travel. `‖predict‖` is the most that `predict` can stretch a move of the
weights.

Other results in `Forgetting.lean`: `forgetting_along_one_direction` reads the
change along one direction of the old labels, and
`separate_features_forget_nothing` says that if the cross kernel
is zero, any number of steps on the new task leave the old errors exactly
where they were.

## Why it is true

**Strengths add.** The kernel of the whole model is the kept kernel plus
the dropped kernel, by the meaning of `IS_KERNEL_SUM`. Apply both to the
same direction. Each one gives its own strength times the direction, and
the strengths add. The proof is one rewrite.

**Pruning slows a direction.** By the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), one step multiplies the
error along the direction by `1 − learning_rate × strength`. After
`step_count` steps the share left is that factor to the power
`step_count`. The whole model has the larger strength, so its factor is
smaller. This is the strong-directions-first result of the chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md), used
twice: once for the pruned strength and once for the whole one.

**A winning ticket.** With no dropped strength, the whole model has the
same strength as the kept model. Both models then multiply the error by
the same factor each step. If they start with the same error, they keep
the same error.

**The fit moves farther.** With tight features, the travel is the starting
error divided by `√strength` (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)). The pruned model has the kept
strength and the whole model has the sum. With the same starting error,
cross-multiplying gives the statement. With kept strength 1 and dropped
strength 3, the pruned travel is `√4 = 2` times the whole travel.

**Forgetting.** A step on the new task adds `learning_rate × transpose ×
new error` to the weights. The old outputs change by the old matrix times
that. The old error changes by the same amount with a minus sign. That is
the cross kernel applied to the new error. If the cross kernel is zero,
every step adds nothing, and an induction on the step count finishes it.

**The ceiling.** Moving the weights by a distance changes the old outputs
by at most `‖predict‖` times that distance (`forgetting_is_at_most_predict_size_times_distance`).
Gradient descent that fits the new task has moved no further than the
nearest fit (the chapter [One factor, again and again](../../a-map/one-factor/README.md), `gradient_descent_fit_is_the_nearest_fit`). The distance to
the nearest fit is the travel. Put the two together.

## What it explains

**Lottery tickets.** The puzzle was that parameters buy nearness, so
cutting them should hurt, and yet small networks can win. The proof does
not remove the cost. Pruning costs in general. It costs nothing along a
direction where the dropped weights had no strength. So a winning ticket
is not a small model that is as good in every way. It holds all the
strength in the directions the labels use, and what was cut pointed
somewhere the data never looks.

**Forgetting.** A step that corrects an answer at a new input also moves
the answer at every old input the kernel ties to it. If the old label
agrees, that is generalisation. If it disagrees, that is forgetting. It is
the same mechanism as the chapter [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md), with the old task as the test set.
Separate features, meaning a zero cross kernel, give no forgetting at all.
The travel of the new task is the budget that forgetting cannot exceed,
which is a reason for gentle fine-tuning: a small move spends a small
budget.

**What holds firm.** A weight change of length `d` moves the old outputs along
a pattern of strength `s` by at most `√s × d`, and the output at one old point
`i` by at most `√K[i, i] × d`. This book calls the list from smallest to
largest the **steadfastness order**
([preliminaries](../../front-and-back-matter/preliminaries/README.md#stubbornness-order-and-steadfastness-order)).
The patterns that are slowest to learn are the ones later training can disturb
least. These are ceilings over every weight change, by the Cauchy-Schwarz
inequality. The one at a point is proved in Lean
(`output_moves_at_most_length_times_distance`); the one along a pattern is not
stated in that form.

## Three remedies, in the same model

Three remedies for forgetting are in use. Train on some of the old data again, which is
called replay or rehearsal (**recollected**: Robins 1995 [@robins1995catastrophic]).
Penalise a move of the weights that the old task relied on (**recollected**: elastic
weight consolidation, Kirkpatrick et al. 2017). Allow only moves that the old task cannot
see (**recollected**: orthogonal gradient descent, Farajtabar et al. 2020
[@farajtabar2020orthogonal]). [`ForgettingRemedies.lean`](ForgettingRemedies.lean) proves
what each does in the model of this chapter: one set of weights, an old task and a new
task, and a model that is linear in its weights (the setting of Evron et al. 2022
[@evron2022catastrophic], **recollected**).

**An example you can do by hand.** Two weights. The old task has one input with the
features `(1, 0)` and the label 1, so its fits are the line `w1 = 1`. The new task has one
input with the features `(1, 1)` and the label 3, so its fits are the line `w1 + w2 = 3`.
Start at `(1, 0)`. It fits the old task. The new output there is 1, so the new error is 2.

- **No remedy.** The nearest fit of the new task is the start plus `(2 / 2) × (1, 1)`,
  the point `(2, 1)`. The trip has length `√2 = 1.41`. The old output is now 2, so the old
  error is −1.
- **Only moves the old task cannot see.** The old features `(1, 0)` cannot see a move
  along `(0, 1)`. Going that way, the new task is fitted at `(1, 2)`. The old error is
  still 0. The trip has length 2.
- **Replay.** Training on both losses ends where the two lines meet, the same point
  `(1, 2)`.

Keeping the old task did not cost the new task its fit. It cost a longer trip: 2 against
1.41.

![The plane of the two weights. The fits of the old task are the vertical line w1 = 1 and the fits of the new task are the line w1 + w2 = 3. From the start (1, 0), gradient descent on the new task alone goes straight to (2, 1), off the old line. Gradient descent with each step projected goes up the old line to (1, 2). Gradient descent on both losses first follows the new-task path and then bends back to (1, 2).](remedies-diagram.png)

*The example above, **measured**: three runs of gradient descent drawn by the section C8 of
[`forgetting_remedies.ipynb`](forgetting_remedies.ipynb), one marker per step for the first steps. Green: the fits of the old task. Purple: the
fits of the new task. Orange: the new task alone, which ends at `(2, 1)` with an old error
of −1. Blue: only moves the old task cannot see, which ends at `(1, 2)` with an old error
of 0 after a trip of 2. Red: replay, which is pushed off the old line at first and pulled
back to `(1, 2)`. The end points are the stated ones to 3e-15.*

### A penalty by the old task's curvature is replay without the data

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

*Read aloud:* take weights `best_weights` at which the old loss has no slope. At any other
weights, the squared old error is its value at `best_weights` plus the squared size of the
change of the old outputs. So the old loss can be written down without the old data. It
needs `best_weights` and one matrix: the one that turns a move of the weights into the
squared change of the old outputs. That matrix is the curvature of the old loss (its
Hessian; for a squared loss it is also the Fisher information matrix that elastic weight
consolidation uses).

`the_slope_of_the_penalty_is_the_slope_of_the_old_loss` adds that the penalty and the old
loss have the same slope at every setting of the weights. So gradient descent on the new
loss plus the penalty takes exactly the steps of replay. Keeping the curvature is as good
as keeping the old data, in this model. Elastic weight consolidation keeps only the
diagonal of the matrix, and that part is an approximation.

![Two panels. Top: the old loss along a random line through its best weights is a parabola with its lowest value 7.9 at the best weights; the measured points lie on the curve lowest loss plus penalty. Bottom: the formula minus the measured loss is zero at every point for the right best weights and between 0.007 and 0.021 for the control in which the best weights are moved by 0.1.](penalty-is-the-old-loss.png)

***Measured** by the section C3 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb): an old task with 80 examples and 60 weights, so
that its lowest loss is not zero. Blue: the old loss at weights along a random line
through `best_weights`. Green: the lowest loss plus the penalty; over 1 000 random
weights the two agree to 1e-15. Grey: the control, the same formula around weights 0.1
away from the best ones, which is off at every point (lower panel).*

### A replay step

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

*Read aloud:* a gradient step on the sum of the two losses changes the old errors by two
terms. The second, `cross_push`, is the forgetting of the statement above: the cross
kernel applied to the new errors. The first, `own_pull`, is the old task's own kernel
applied to the old errors, and it pulls them towards zero. Replay does not remove the
forgetting term. It sets a pull against it at every step.

![Scatter of the old error measured after one replay step against the old error given by the formula. The blue points lie on the line of equality. Grey points, for the formula without the old task's own pull, are scattered widely around the line.](replay-step.png)

***Measured** by the section C2 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb): 1 000 random weights and learning rates in the
linear setting (60 weights, 15 old examples, 10 new examples that overlap them). Blue:
each component of the old error after one step on both losses, against the formula; the
largest relative gap is 9e-16. Grey: the control, the formula without `own_pull`, which is
off in every draw.*

### A move the old features cannot see forgets nothing

`a_move_the_old_features_cannot_see_forgets_nothing` says: if `predict move = 0`, the old
errors after the move are the old errors before it. Orthogonal gradient descent removes
from every step on the new task its parts along stored slopes of the old outputs, and in
this model that makes every step such a move.

### Why they are true

**Frozen directions.** A model that is linear in its weights adds the effect of a move to
its outputs, and here the effect is zero.

**Replay.** The step adds `learning_rate` times the sum of two slopes to the weights.
Apply `predict` to it and multiply out: one term has the old kernel and one has the cross
kernel.

**The penalty.** Write the old error at any weights as the old error at `best_weights`
minus the change of the old outputs. The squared size of a difference is the two squared
sizes minus twice their inner product. That inner product is the old error at the best
weights matched against a change of the old outputs, which is the slope of the old loss
at `best_weights` matched against the move, and the slope there is zero.

### Measured

**The linear setting.** 60 weights, 15 old examples, 10 new examples that overlap them,
started at a fit of the old task, 200 gradient steps on the new task in six ways.

| run | old loss at step 200 | new loss at step 200 |
|---|---|---|
| no remedy | 1.677 | 7e-26 |
| every step projected onto moves the old features cannot see | 8e-29 | 5e-12 |
| replay | 0.0000116 | 0.0000050 |
| the penalty with the whole curvature matrix | the weights of replay at every step, to 2e-15 | |
| the penalty with the diagonal of the matrix only | 1.292 | 0.216 |
| control: a plain pull towards the old weights | 1.228 | 0.246 |

The first four rows are the theorems (**proved**, and checked here). The fifth had no
prediction: in this setting the diagonal alone kept little, about as much as a plain pull
towards the old weights. The features here are dense and random, so the curvature is far
from diagonal (**measured**, one draw of the setting).

![Two panels against the gradient step. Left: the loss on the old task rises to 1.68 with no remedy, stays at zero for the projected run, rises to 0.5 and falls back to zero for replay with the full-penalty run drawn as circles on the same curve, and levels at 1.29 for the diagonal penalty and 1.23 for the plain pull. Right: the loss on the new task on a log axis falls fastest with no remedy, more slowly for the projected run, more slowly still for replay and the full penalty, and stops falling near 0.2 for the diagonal penalty and the plain pull.](four-ways-linear.png)

***Measured** by the sections C1, C2 and C4 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb). Left: the loss on the old task. Right:
the loss on the new task. Orange: no remedy. Blue: projected steps. Red: replay. Green
circles: the penalty with the whole curvature matrix, which lies on replay. Purple: the
penalty with the diagonal only. Grey: the control. The remedies that keep the old task are
slower on the new one.*

**A network.** A ReLU network 784-256-256-10 was trained on 10 000 images of MNIST (task
A) and then on the same images with their pixels permuted (task B), four ways from the
same weights. Forgetting is the accuracy on A's test set after A minus the same after B.

| run | accuracy on A after B | accuracy on B | forgetting, points | share of the plain run's | distance the weights moved |
|---|---|---|---|---|---|
| no remedy | 86.99 | 92.25 | 3.38 | 1 | 4.15 |
| replay, 1 000 stored images | 88.97 | 92.60 | 1.40 | 0.41 | 5.03 |
| penalty, diagonal, strength 100 | 89.16 | 91.19 | 1.21 | 0.36 | 3.92 |
| projection, 200 stored slopes | 89.60 | 92.27 | 0.77 | 0.23 | 4.19 |

The prediction, written before the run, was that each remedy would leave at most half of
the plain forgetting with the accuracy on B within 5 points. Its own rule made it **not
testable**: the plain forgetting had to be at least 5 points and was 3.38. For the record
all three remedies left under half (**measured**, one seed, no verdict).

One thing the run showed that was not predicted. The penalty was tried at the strengths
100, 1 000 and 10 000, and the last two diverged. A step on the penalty alone multiplies
the distance to the old weights by `1 − learning_rate × strength × importance`, the factor
of the chapter [The largest step](../../connection-to-how-training-works/the-largest-step/README.md),
so it is stable only while `learning_rate × strength × largest importance` is under 2.
Here that product was 0.49, 4.9 and 49 (**measured**; the bound is **proved** for a model
linear in its weights).

![Two panels for the four runs. Left: the accuracy on A's test set after B and on B's test set after B, with a dashed line at the accuracy on A before B, 90.4. Right: the forgetting in points, 3.38 with no remedy, 1.40 for replay, 1.21 for the penalty and 0.77 for projection, with a dashed line at half of the plain run's.](network-remedies.png)

***Measured** by the section P3 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb), one seed. Left: accuracy after task B. Right: the
forgetting of task A. The penalty is the one with strength 100, the only one of the three
strengths that did not diverge.*

## Do more parameters help?

More parameters shorten the travel of the new task, and they can also enlarge the old
task's features, so the ceiling of the statement above does not settle it. One input of
each task does.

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

*Read aloud:* take one old input with the features `old_feature` and one new input with
the features `new_feature`. The move `(new_error / new_kernel) × new_feature` corrects the
new output by exactly `new_error`, and it changes the old output by
`cross_kernel / new_kernel` times `new_error`. Call `cross_kernel / new_kernel` the
**similarity ratio** of the two inputs: how alike the model finds them, over how large it
finds the new one.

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

*Read aloud:* no other move that corrects the new output by `new_error` is shorter. This
is the Cauchy–Schwarz inequality. Gradient descent on the new input from these weights
makes exactly this move (the chapter [One factor, again and again](../../a-map/one-factor/README.md)).

`inputs_at_right_angles_forget_nothing` is the case of a ratio of zero. So the forgetting
from fitting one new input is the similarity ratio times the correction, and nothing else
about the model enters. **More parameters help exactly when they lower that ratio.**

![Two panels. Left: the measured change of the old output divided by the new error against the similarity ratio, for 10 000 random pairs of feature vectors; the points lie on the line of equality, and the pairs at right angles sit at zero. Right: a histogram on a log axis of the length of other moves that fit the new input over the length of the nearest move; every bar is to the right of 1.](similarity-ratio.png)

***Measured** by the sections C5 to C7 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb): 10 000 random pairs of feature vectors in 2
to 50 dimensions. Left, blue: the change of the old output per unit of correction against
the similarity ratio, to 2e-12; orange circle: the pairs made to stand at right angles,
which do not move the old output. Right: other moves that fit the new input are between
1.00006 and millions of times as long as the nearest one; none is shorter.*

Two ways of adding parameters were **measured**, with the prediction written first (it
**held**):

- **A wider layer does not lower the ratio.** For random ReLU features of two inputs at a
  right angle, the mean ratio is 0.384, 0.322, 0.316, 0.320 and 0.319 at the widths 16,
  64, 256, 1 024 and 4 096. For two inputs with cosine 0.9 it is 0.925, 0.919, 0.909,
  0.910 and 0.910. The limits of infinite width are `1 / π = 0.318` and 0.9095 (the arc-cosine
  kernel, **recollected**: Cho and Saul 2009 [@cho2009kernel]). A wider layer makes the
  ratio less random, and that is all: its spread over draws at width 4 096 is 0.11 of the
  spread at width 64.
- **More independent directions in the inputs do.** For two independent random inputs
  used as they are, the mean size of the ratio is `0.80 / √dimension`: 0.20 in 16
  dimensions and 0.012 in 4 096.

![Two panels. Left: the similarity ratio of random ReLU features against the width from 16 to 4 096, mean and a band of one standard deviation, for inputs with cosine 0.9 and inputs at a right angle; the means stay on the dashed limits 0.9095 and 0.3183 and the bands narrow. Right: the mean size of the ratio for independent random inputs against the dimension on log axes, falling on the line root of 2 over pi times the dimension.](width-and-similarity.png)

***Measured** by the section P1 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb). Left: 200 draws of a random ReLU layer per width;
the band is one standard deviation. Green, dashed: the limits of infinite width. Right:
2 000 pairs of independent inputs per dimension, on the line `√(2 / (π × dimension))`.*

**A trained network.** The same two tasks as above, at four widths.

| width | accuracy on A after A | on A after B | on B after B | forgetting, points |
|---|---|---|---|---|
| 32 | 90.01 | 86.00 | 91.49 | 4.01 |
| 128 | 90.25 | 86.19 | 91.69 | 4.06 |
| 512 | 90.51 | 88.29 | 92.48 | 2.22 |
| 2 048 | 91.47 | 89.79 | 92.87 | 1.68 |

The prediction, taken from the random layer above, was that width does not cure
forgetting: at width 2 048 at least half of the forgetting at width 32. Its own rule made
it **not testable**, because the forgetting at width 32 had to be at least 5 points and
was 4.01. For the record the forgetting at 2 048 was 0.42 of that at 32, under the half:
with a verdict allowed, the prediction would have failed. That agrees with the report that
wide networks forget less (**recollected**: Mirzadeh et al. 2022 [@mirzadeh2022wide]). So
a random layer is not the whole account of a trained wide network. Why the trained one
forgets less is **open** here (one seed).

![Two panels against the width of the two hidden layers. Top: the accuracy on A's test set after A rises from 90.0 to 91.5, the accuracy on A after B rises from 86.0 to 89.8, and the accuracy on B after B rises from 91.5 to 92.9. Bottom: the forgetting of A is 4.0, 4.1, 2.2 and 1.7 points at the widths 32, 128, 512 and 2 048, with a dashed line at half of the value at width 32.](network-width.png)

***Measured** by the section P2 of [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb), one seed. Top: accuracy on the test sets. Bottom:
the forgetting of task A, with half of its value at width 32 as a dashed line.*

## What to do about it

- **Measure how alike the two tasks are to the model before you fine-tune.** The
  forgetting from one new input is the similarity ratio times the correction
  (**proved**). Features of old and new inputs that are at right angles cost nothing.
- **If you can keep some old data, replay it.** Each step then carries the old task's own
  pull (**proved**). In the network run 1 000 stored images left 0.41 of the forgetting
  (**measured**, one seed).
- **If you cannot keep the data, keep the curvature.** A penalty by the whole curvature
  matrix at the old weights is replay (**proved** for a model linear in its weights). The
  diagonal is what fits in memory. It kept little in the dense linear setting and left
  0.36 of the forgetting in the network (**measured**).
- **Keep `learning_rate × penalty strength × largest importance` under 2.** Above it the
  penalty itself diverges, as two of the three strengths here did (**measured**).
- **If you can store slopes of the old outputs, project the steps.** A move the old
  features cannot see forgets nothing (**proved**), and the price is a longer trip: 2
  against 1.41 in the example. In the network 200 stored slopes left 0.23 of the
  forgetting (**measured**).
- **Do not count on width alone.** A wider random layer does not change how alike two
  inputs are (**measured**). In the trained network the forgetting fell from 4.0 to 1.7
  points between the widths 32 and 2 048 and did not go away (**measured**, one seed).
- **Fine-tune gently.** The travel of the new task is the budget that forgetting cannot
  exceed (**proved**, the statement above).

## How this meets the squiggly line

Travel (the chapter [Travel](../../why-networks-obey-it/travel/README.md)) is the main idea. In pruning, cutting weights raises
the travel by the exchange rate of `pruning_moves_the_fit_farther`. In
forgetting, the travel of the new task becomes the ceiling on what the old
task can lose. Both use the kernel and the strength of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), and
pruning uses the one factor per step of the chapter [One factor, again and again](../../a-map/one-factor/README.md).

## Run it yourself

The notebook `book/connection-to-generalisation-and-robustness/pruning-and-forgetting/pruning_and_forgetting.ipynb` uses a model linear in its weights, with fixed feature
matrices, and 26 checks (3 more lines in the output are marked "by construction, cannot fail" and are not evidence). An experiment is evidence, not a proof. Every hand example above reproduces: `0.125` and `0.512`,
`1.4`, and `0.25` and `0.81`.

**Pruning.** The model has 20 data points and 120 weights, each pointing at one of 20 directions of the labels; the labels use
10 of them, and the 60 smallest weights point at the other 10 (built that way). The whole kernel equals the kept kernel plus the
dropped kernel for 50 random splits, to rounding. At every fraction pruned, in both orders, the share of error left along each used
direction is `(1 − learning_rate × kept_strength)^step_count` to `10⁻¹⁵` and is at least the whole model's. With a learning rate
that gives `learning_rate × strength = 2.79`, the whole share exceeds the pruned share by up to 49: the condition
`whole_rate_le_one` matters. Pruning the 60 smallest leaves the residual identical to the whole model's at 21 step counts
(**measured**: difference `4 × 10⁻¹⁶`). Pruning 60 at random leaves 0.3596 of the error after 8 steps, against 0.0590 for the whole
model (measured by training).

**measured**, from the notebook:

![Error left after 8 steps against the fraction pruned: flat at the whole model's value for the smallest weights up to one half, rising at once for random pruning, and the curve computed from the formula lying on the measured one](pruning-smallest-against-random.png)

The smallest-first curve lies on the curve computed from the formula (**from the formula**, not a run) and stays flat until the 60 weights that the labels never use are gone, then
rises. Whether magnitude pruning finds such a ticket in a real network is not tested here.

**Travel.** With tight features (kept strength 1, dropped strength 3), the pruned travel is 1.952 and the whole travel is 0.976, so the
product identity holds to rounding and the ratio is 2. The starting vertical error is 1.952 for both, so the longer travel is not
from a larger error. With the kept rows of unequal lengths the identity fails by 0.153.

**Forgetting.** One step on the new task changes the old residual by `−learning_rate` times the cross kernel applied to the new
residual, to `2 × 10⁻¹⁵`, over 100 random cases. With a cross kernel of zero, 100 steps leave the old residual unchanged to
`7 × 10⁻¹⁶`; with an overlapping new task the old residual changes by 0.60 of its length. After fitting the old task, the old
error after fitting an overlapping new task is 2.000 against a ceiling of 5.786 (new-task travel 3.800, starting vertical error
3.901); at right angles it stays at `3 × 10⁻¹⁵`. For 80 descent-fitted cases the change is at most 0.423 of the ceiling. A fit
that is not the nearest one (the control) broke the ceiling in 164 of 200 cases, by up to 5.317.

**measured**, from the notebook (the ceiling is `‖predict‖` times the travel, computed from the matrices):

![Error on the old task against steps on the new task: rising to 2 for the overlapping task and flat at zero for the one at right angles, both below the green ceilings](forgetting-against-steps.png)

The ceiling holds but is loose here: the measured change is well under it. Run it with
`jupyter nbconvert --to notebook --execute --inplace book/connection-to-generalisation-and-robustness/pruning-and-forgetting/pruning_and_forgetting.ipynb`.

**The remedies and the parameters.** The notebook [`forgetting_remedies.ipynb`](forgetting_remedies.ipynb) has the checks and the
runs of the sections [Three remedies](#three-remedies-in-the-same-model) and
[Do more parameters help?](#do-more-parameters-help). The predictions were written first,
in [`PREDICTIONS-forgetting-remedies.md`](PREDICTIONS-forgetting-remedies.md): eight
checks of formulas, which all hold and each of which has a control that fails as it
should, and three hypotheses. One held, and two were not testable by their own rule,
because the network forgot less than the 5 points they needed. It runs in under a minute
on a graphics card; the last cell gives the command.

## What is not shown

- **That real networks contain tickets.** This is the hypothesis, an
  observation about trained networks, and it is not derived here.
  **open**
- **Finding the ticket.** Why cutting the smallest weights should find the
  unused directions is not shown. **open**
- **The starting function.** The two models are compared from the same
  starting error. Dropping weights also changes what a model computes
  before training, and that is not modelled.
- **Deep networks.** Both halves are for a model linear in its weights,
  with fixed features. Kernels of a deep network do not simply add when
  weights are removed, and the cross kernel of a deep network changes as
  it trains. **open**
- **The remedies in a network.** The three statements are for a model linear
  in its weights. In the network they were measured once, on one seed, and
  the prediction about them was not testable. **open**
- **Why a trained wide network forgets less.** A wider random layer leaves
  the similarity ratio where it is, and the trained network still forgot
  less as it got wider. **open**
- **The diagonal penalty.** How much of the curvature its diagonal keeps,
  and when that is enough, is not derived. **open**
- **A harder pair of tasks.** The two tasks here cost the plain network 3 to
  4 points. A pair on which it loses most of the old task is not run.
  **open**

## Check yourself

1. The kept weights have strength 2 along a direction and the dropped
   weights have strength 0 there. After 10 steps, how do the pruned and
   whole models compare along it?
2. Learning rate 0.1, kept strength 1, dropped strength 4. What share of
   the error is left after 2 steps for each model?
3. The old task's features have size 3 and the new task's travel is 0.5.
   At most how much can the old errors change?
4. The old input has the features `(3, 0)` and the new input `(1, 1)`.
   Fitting the new input needs a correction of 2. By how much does the old
   output change?
5. Learning rate 0.05, a penalty of strength 500, and a largest importance
   of 0.3. Is a step on the penalty stable?

**Answers.** (1) They have the same error, from `winning_ticket`, given
the same starting error. (2) The whole strength is 5, and
`0.1 × 5 = 0.5` is at most 1, so `pruning_slows_a_direction_down` applies. The whole
model has `0.5² = 0.25` left and the pruned model has
`(1 − 0.1)² = 0.81` left. (3) At most `3 × 0.5 = 1.5`, from
`forgetting_is_at_most_predict_size_times_travel`, if gradient descent fits the new task.
(4) The similarity ratio is `(3 × 1 + 0 × 1) / (1 + 1) = 1.5`, so the old output
changes by `1.5 × 2 = 3`, from
`fitting_one_new_input_changes_an_old_output_by_the_similarity_ratio`. (5) No:
`0.05 × 500 × 0.3 = 7.5` is above 2.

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

Previous: [Benign overfitting](../benign-overfitting/README.md) · Next: [The dimpled manifold](../the-dimpled-manifold/README.md)
