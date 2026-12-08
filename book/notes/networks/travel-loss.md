# A loss that measures travel

**In the repository:** the plan is in
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md), "A loss that measures
travel". The blindness of the ordinary loss is [chapter 5](../../05-the-blind-loss.md); the
travel is [chapter 9](../../09-travel.md) and the kernel is
[chapter 10](../../10-the-kernel.md). The Lean file for this page is
[`TravelLoss.lean`](../../../lean/SquigglyLine/Networks/TravelLoss.lean).

Written on 8 Dec 2026, as the plain English that comes before the Lean (step 1 of the order of
work). Each claim is marked **proved** (in the Lean file above, or the one named), **recalled**
(from the literature, not checked here) or **open**.

> Measure the residual with the inverse kernel, and the loss is the squared distance from the
> weights to the nearest fit. That loss can tell two curves apart when their errors at the
> training points are the same size. Whether it is smaller for a squigglier start is not known
> yet.

## The author's question

On 6 Dec 2026: can the loss be changed so that it always indicates the travel distance? Then,
for that loss, claim 3 of the conjecture (a smaller nearest distance means a smaller loss at the
start) might be true.

## Where claim 3 fails today

Chapter 5 proves claim 3 false for every loss that reads one input at a time: squared error,
absolute error, any sum of one term per training point. Such a loss sees the vertical error at
each training point and nothing else.

## The loss

For a model that is linear in its weights, with feature matrix `A` (one row per training point),
write

    residual = labels - A @ weights
    K        = A @ A.T                          # the kernel on the training points
    travel_loss = residual @ solve(K, residual)

This is not a new quantity. It is the squared length of the residual in the kernel's own space
(the norm of the reproducing-kernel Hilbert space; a Mahalanobis distance with `K` in the place
of the covariance). The same expression with the neural tangent kernel is the complexity measure
in a generalization bound for wide two-layer networks (**recalled**: Arora, Du, Hu, Li and Wang,
2019; to be checked before it goes into `references.bib`).

## Statement 1: the travel loss is the travel, squared (**proved**)

At any weights, `travel_loss` equals the squared distance from those weights to the nearest
weights that fit the labels (`travel_loss_equals_travel_squared`).

*Why.* The repository already has both halves. The shortest move that cancels the residual is
`A.T @ solve(K, residual)` (`travel_depends_on_the_kernel_only`), and the squared length of that
move is `residual @ solve(K, residual)`
(`length_of_pulled_back_solution_depends_on_kernel_only`).

For a linear model the kernel does not change during training, so this holds at every step, not
only at the start: the loss is always the rest of the trip, squared.

## Statement 2: it does not read one input at a time (**proved**)

Two models can have the same output at the training point and the same label, and different
travel losses (`travel_loss_does_not_read_one_input_at_a_time`). So the travel loss is not a
function of the outputs and the labels, which every loss of chapter 5 is.

*The example in the Lean file, by hand.* One training point, label 1, both models start at
output 0. Model one has one feature of size 1: it must move its weight by 1, and its travel loss
is `1`. Model two has one feature of size 2: it must move its weight by 1/2, and its travel loss
is `1/4`. The ordinary loss is the same for both.

*A second example by hand, with two training points.* Two features, as unit vectors with cosine
`0.5` between them, so `K = [[1, 0.5], [0.5, 1]]`. Take two residuals with the same size at each
point:

- `(1, 1)`, both errors on the same side: `solve(K, residual) = (1, 1) / 1.5`, and the travel
  loss is `2 / 1.5 = 1.33`.
- `(1, -1)`, errors on opposite sides: `solve(K, residual) = (1, -1) / 0.5`, and the travel loss
  is `2 / 0.5 = 4`.

The squared error is `2` in both cases. The travel loss is three times larger when the errors
alternate. The inverse kernel couples the two training points: with similar features, errors of
opposite sign are expensive to fix.

## Statement 3: more features never lengthen the trip (**proved**)

If a bigger model contains a smaller one (the smaller model's weights sit inside the bigger
model's, with the same lengths and the same outputs), then from the same start the bigger
model's travel loss is no larger (`more_features_never_lengthen_the_trip`).

*Why.* The smaller model's shortest move is also a move of the bigger model, and it cancels the
same residual. The bigger model's own shortest move is no longer than any move that does.

This is a **control**, not a result about squiggle. It is true for every family of features. So
an experiment that adds waves to the features from a zero start will see the travel loss fall,
and that fall says nothing about claim 3.

## Statement 4: a start and its mirror image (**proved**)

Give the model a starting curve whose outputs at the training points are `start`. The residual
is then `labels - start`. The mirror image of that start, `-start`, leaves `labels + start`.
The average of the two travel losses is

    travel_loss(labels) + travel_loss(start)

(`start_and_its_mirror_average_to_zero_start_plus_start`): the zero start's travel loss, plus
the travel loss of the starting curve itself, which is never negative. So the two together
travel no less, on average, than the zero start
(`start_and_its_mirror_travel_no_less_on_average_than_the_zero_start`).

*Why.* The travel loss is a quadratic form, `q(v) = v @ solve(K, v)`. For any such form
`q(a - b) + q(a + b) = 2 q(a) + 2 q(b)`: the cross terms cancel.

*What it means for a random-phase sine.* Moving the phase by a half turn turns
`sin(ω x + phase)` into its mirror image, and a uniform phase is as likely to be one as the
other. So **on average over the phase, a sine start of any frequency has a larger travel loss
than the zero start**, by the kernel-norm of the sine on the training points. That the average
over a uniform phase equals this average over mirror pairs is a fact about the uniform
distribution and is not in the Lean file (**recalled**).

*By hand.* The two-point kernel above, `K = [[1, 0.5], [0.5, 1]]`, labels `(1, 1)`, start
`(1, -1)`. The residuals are `(0, 2)` and `(2, 0)`, each with travel loss `4 / 0.75 = 5.33`.
The zero start has `1.33` and the start itself has `4`, and `1.33 + 4 = 5.33`.

So for claim 3 the question is narrower than it looked: with the amplitude fixed, does the
kernel-norm of the starting sine **fall** as its frequency rises? A kernel that prefers smooth
functions says no. That is the notebook's question.

## Two dials

"Squigglier" can mean two things here.

- **The starting curve:** how squiggly the model's output is before training, with the features
  fixed.
- **The features:** how many waves the kernel has.

Statement 3 is about the second dial. Claim 3 is about the first. The experiment (T3) holds the
features fixed and turns the first dial, and runs the second beside it as the control.

## What it does and does not make true

With this loss, claim 3 reads "a smaller nearest distance means a shorter travel". That is
**open**. The nearest distance is measured in the picture of the curve; the travel is measured
in weight space. Three outcomes are possible: the travel loss falls with the nearest distance,
does not move with it, or rises. The second by-hand example is a warning for the third: a start
whose errors alternate in sign between neighbouring training points is far from a fit in weight
space, and a squigglier starting curve makes such alternation more likely. Statement 4 points
the same way. The prediction is written in
[`PREDICTIONS-travel-loss.md`](../../../experiments/part1/PREDICTIONS-travel-loss.md), before
the notebook exists.

## The limits

- **The kernel has to be invertible.** That needs at least as many features as training points.
  Below that there is no fit and no nearest fit; use the pseudo-inverse and report the part of
  the residual that cannot be fitted separately.
- **Near the threshold the loss is huge.** The weakest strength is smallest there
  (`weakest_strength_falls_until_the_threshold_and_rises_after`), so `solve(K, residual)` is
  large. This is double descent seen through the loss.
- **For a network the kernel moves.** The identity is exact for a linear model. For a network it
  holds at the start with the tangent kernel at the starting weights, and approximately while
  the kernel stays put (**recalled**: the lazy regime). How far it drifts is to be measured.
- **It costs a solve of size `n`.** One `n × n` kernel and one linear solve for each evaluation.
- **Training on it is a different optimizer.** The gradient of the travel loss moves the weights
  along `A.T @ solve(K, residual)`, the Gauss-Newton step (**recalled**): every pattern is fitted
  at the same rate. That removes the order in which patterns are learned (chapter 18) and with
  it what early stopping does against noise. It is a measure, not a recommended training loss.

## What is not shown

- Whether the travel loss at the start falls for a squigglier starting curve (T2's stretch item
  and T3). **open**
- Anything for a model that is not linear in its weights, beyond the start.
