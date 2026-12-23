# Amplification and distillation

**In the repository:** the plan is in
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md), "Priority 3". Depth and the
tent map are in [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean) and
[`fundamentals-depth-against-width/depth-against-width/README.md`](../../fundamentals-depth-against-width/depth-against-width/README.md). The Lean file for this
page is [`Amplification.lean`](Amplification.lean).

> **Why it matters.** People shrink many steps of a model into one. This page asks what makes the short
> model harder to learn than it looks.
>
> **Where it fits.** A tool of the map that reads distillation as a change of slope. It closes the pages
> on double descent.

Written on 8 Dec 2026, from the author's definition: "If an RL policy gets the answer right in 5
steps, we distill it down to 1 step." This page is the plain English that comes before the Lean
(step 1 of the order of work). Each claim is marked **proved** (in the Lean file above),
**recollected** (from the literature, not proved here) or **open**.

> Distilling 5 steps into 1 asks a one-step model to draw the step function applied 5 times.
> If each step shrinks distances, that curve is flatter than one step and errors do not pile
> up. If each step stretches distances, that curve is steeper and has more turns each round,
> and a model of fixed size runs out.

## The loop

- **Amplify.** Take a policy that improves an answer a little each time it is applied, and
  apply it several times (or run a search on top of it). The result is better than one
  application.
- **Distill.** Train a model to give that result in one application.
- **Repeat.** The distilled model is the new policy.

These are the established names. Iterated amplification is from Christiano, Shlegeris and
Amodei, "Supervising strong learners by amplifying weak experts", 2018
[@christiano2018amplification], the paper the author asked to be cited (8 Dec 2026). Its
abstract, read for this page, describes building a training signal for a hard problem by
combining solutions to easier subproblems, and calls the scheme closely related to expert
iteration, without an external reward. Expert iteration is from Anthony, Tian and Barber, 2017 [@anthony2017thinking]: tree search plans new policies and a deep network generalises the plans.
AlphaGo Zero (Silver and others, 2017 [@silver2017mastering]) trains a network to predict the
move choices of its own search and the winner of its own games. For these two the title, authors
and venue were checked on 8 Dec 2026 and the abstracts were read in summary only, so what is said
about them stays **recollected**. The author points to Robert Miles's video on the loop, "How to Keep Improving When You're Better
Than Any Teacher: Iterated Distillation and Amplification"; this page was checked against a
transcript of it that the author supplied (8 Dec 2026).

**What the video says that this page uses.** A fast evaluator of moves (intuition, or a network)
is *amplified* by using it many times inside a tree search, which gives a slower and stronger
evaluator of the same type. It is *distilled* by training the fast evaluator on the outputs of
the slow one. The loop is repeated, and it ends at a fixed point: either the fast evaluator is
already so good that the search adds nothing, or, for hard problems, an evaluator of that size
and architecture cannot learn any more from its amplified self. The strength of the end result
is set by the architecture, not by where the loop started. The two regimes below are a model of
those two endings.

## The model of this page

One step is a function `step` from a state to a state. The answer after `k` steps is `step`
applied `k` times, written `step^k`. Distilling asks for a `student` with
`student(x) ≈ step^k(x)` for every state `x`. The states are points of a space with a distance;
for the pictures they are real numbers.

A function has **slope limit** `L` if it moves two states at most `L` times as far apart as they
were (the book's word for a Lipschitz constant).

## Statement 1: the slope limits multiply (**proved**)

If `step` has slope limit `L`, then `step^k` has slope limit `L^k`.

*Why.* Each application multiplies the distance between two states by at most `L`. Do it `k`
times. In Lean this is `steps_multiply_the_slope_limit`.

## Statement 2: the error of a distilled step, used many times (**proved**)

Suppose the student is within `ε` of the step at every state, and the step has slope limit `L`.
Use the student `k` times in a row. Then it is within

    ε × (1 + L + L² + ... + L^(k−1))

of the step used `k` times, at every state.

*Why.* By induction on `k`. After `k + 1` uses, compare `student(a)` with `step(b)`, where `a`
and `b` are the two results after `k` uses. Go through `step(a)`: the student is within `ε` of
it, and `step(a)` is within `L × dist(a, b)` of `step(b)`. So the new error is at most `ε + L ×`
the old one. In Lean this is `distilled_step_used_many_times_stays_within_the_error_sum`.

This is a standard recursion (**recollected**: it is the error bound of approximate value
iteration, where the step is the Bellman backup, whose slope limit in the largest-difference
distance is the discount `γ`, giving the familiar `ε / (1 − γ)`; Bertsekas and Tsitsiklis,
"Neuro-Dynamic Programming", 1996).

## Statement 3: with shrinking steps the error stays bounded (**proved**)

If moreover `L < 1`, then the student used `k` times is within `ε / (1 − L)` of the step used
`k` times, for every `k`.

*Why.* The error sum of Statement 2 is a geometric series, and with `L < 1` all its partial sums
are at most `1 / (1 − L)`. In Lean this is `shrinking_steps_keep_the_error_bounded`.

## The two regimes

**Shrinking steps, `L < 1`.** The curve `step^k` has slope limit `L^k`, which goes to zero: the
amplified answer hardly depends on where it started. The error sum is at most `ε / (1 − L)`
however many steps are taken (**proved**, Statement 3). Distilling is easy and stays easy.

*Example by hand.* The Newton step for the square root of 2 is `step(x) = (x + 2/x) / 2`. On
states from 1 upwards its slope is between `−1/2` and `1/2`, so `L = 1/2`. From `x = 1`:
`1.5`, `1.4167`, `1.41422`, and so on. Five steps from any state between 1 and 3 land within
`0.0001` of `1.41421`. The curve to distil is, to that precision, the flat line `1.41421`. "The
policy gets the answer in 5 steps; distil it to 1" is here "learn a constant".

**Folding steps, `L > 1`.** The curve `step^k` can be `L^k` times as steep, and it can turn many
more times.

*Example by hand.* The tent, `tent(x) = 1 − |2x − 1|` on states from 0 to 1, has slope limit 2
and one turn. Applied `k` times it has slope `2^k` and goes up and down `2^(k−1)` times
(`tent_layers_zigzag_on_the_grid`, **proved** earlier). Five steps: slope 32, sixteen teeth.

## Statement 4: rounds of amplifying raise the steps to a power (**proved**)

One round of amplifying `k` steps turns `step` into `step^k`. A second round turns that into
`(step^k)^k = step^(k × k)`. After `t` rounds the curve to distil is `step^(k^t)`: 5 steps, then
25, then 125. In Lean this is `rounds_of_amplifying_raise_the_steps_to_a_power`.

## Statement 5: what a one-layer student of the tent needs (**proved**, from depth separation)

A student with one hidden layer of ReLU units is a straight line between its kinks, and it has
at most one kink per unit. A curve that crosses a level many times needs a kink between
crossings (`two_crossings_hold_a_kink_between_them`). So a one-layer student that stays within
one half of `k` steps of the tent, at the `2^k + 1` grid points where the tent turns, has at
least `2^k − 1` units (`one_layer_student_of_tent_steps_needs_a_unit_per_inner_grid_point`,
which calls `depth_separation_one_unit_per_inner_grid_point`). With Statement 4
(`one_layer_student_of_amplified_tent_needs_a_unit_per_inner_grid_point`):
after `t` rounds of 5 steps the student needs at least `2^(5^t) − 1` units. One round: 31. Two
rounds: more than 33 million.

A deeper student does not have this problem for the tent: `k` layers of two units copy `k`
steps exactly (that is how `APPLY_TENT` is defined). So the cost of distilling folding steps is
a cost of **flattening depth into width**, and it is the depth-separation cost the book already
has.

## What it says about the loop

The loop "amplify, then distil into the same one-step model" is safe in the shrinking regime
and runs out of room in the folding regime. These are the video's two endings. With shrinking
steps the amplified answer stops changing because the answer is reached (for the Newton step,
the square root). With folding steps the loop stops where the student cannot draw
the next curve. Statement 5 gives a floor on the width for a one-layer student; the experiment
below found that training gives out well before that floor. Which regime a task is in is a property of the
step, measured by one number, its slope limit along the trajectory.

It is the squiggly line theorem seen from the side of the target. An amplified folding policy
is a **squeezed** curve: closer to every label
(`tent_layers_cover_within_one_over_two_to_the_layers`), steeper, and no better at any one
state until it is trained. The student is asked to draw that squeezed curve in one piece.

## What was measured

[`amplification.ipynb`](amplification.ipynb), with the
predictions written before it existed
([`PREDICTIONS-amplification.md`](PREDICTIONS-amplification.md)).
The step is the tent scaled to slope limit `L`; the student has one hidden layer of 64 ReLU
units; one round amplifies 5 steps and distils; 4 rounds, 3 seeds. All **measured**.

![Diagram, a schematic drawn from the formulas, not a measurement: one step and five steps of the scaled tent, for slope limit 0.5, where five steps are nearly flat, and for slope limit 2, where five steps have 16 teeth.](amplification-diagram-two-regimes.png)

- **Shrinking steps are easy and stay easy** (Q1, holds): for `L = 0.5` and `0.8` the
  distillation error is at most `1.8e-4` in every round.
- **Folding steps are hard for the same student** (Q2, holds): the round-1 error is 0.248 at
  `L = 2` and 0.104 at `L = 1.6`, against `4.1e-5` at `L = 0.5`.

  ![Graph of the measured distillation error against the round, one line per slope limit, on a logarithmic axis, with the spread over three seeds.](amplification-error-by-round.png)

- **Width was not what ran out** (Q3, **fails**): a student of width 256, eight times the 31
  units of Statement 5, is no better than width 16 after the same training (error 0.227 against
  0.250; a constant 0.5 scores about 0.25). Statement 5 is a floor on the width, and gradient
  descent did not get near it. For this student the limit is training.

  ![Graph of the measured error of the student against its width for slope limit 2, with a vertical line at 31 units, the fewest a one-layer student can have.](amplification-width.png)

- **The loop collapses to a flat line** (Q4, **fails** as written): at `L = 2` the round-1
  student is close to the constant 0.5, so every later target is that constant applied to
  itself. The prediction counted turns and expected fewer than 256; the count came out in the
  thousands, because the turns of a flat line are rounding noise. The count was a bad measure,
  and the prediction is recorded as failed.

  ![Graph of the loop's own target at rounds 1 to 4 for slope limit 2 and one seed: 16 teeth at round 1, then a flat line at 0.5 in rounds 2, 3 and 4.](amplification-loop-targets.png)

**What this does to the picture above.** The two regimes are there: shrinking steps distil to
`1e-4`, folding steps do not distil at all. But the reason the folding loop stops, in this
experiment, is not the width count of Statement 5. The student fails to learn 16 teeth even
with room to spare, falls back to the average, and the loop then amplifies the average. That is
the video's second ending, "a network of that size and architecture just isn't able to learn
how to be better", with the limit set by what training can find, which is below what the
architecture can draw.

## What is not shown

- **Real policies are not one function of one number.** A policy in a game maps a board to a
  move, the state is discrete, and a tree search uses the evaluator many times along many
  branches, which is not the same function applied five times in a row. The
  model here is the simplest one in which "five steps into one" can be drawn.
- **The slope limit of a real step is not measured.** Nothing here says which regime Go, or
  any task, is in. For value functions the Bellman backup shrinks (**recollected**), which
  suggests the shrinking regime for value targets; for policies no such statement is made.
- **Approximation, not exact copying.** Statement 5 is about copying the tent on its grid. How
  large the error of a too-small student must be is **recollected** (Telgarsky, 2016 [@telgarsky2016benefits]) and not
  proved here.
- **Training.** Nothing here says whether gradient descent finds the student.

## Our contributions

No new theorem: the bounds are standard, and what belongs to this book is a tie to depth separation and a small experiment with two failed predictions.

- **New link.** Iterated distillation of a folding step is read here as a case of depth separation: after each round of amplifying, a student with one hidden layer needs exponentially more units to draw the tent. **proved**.
- **Negative result.** The prediction that width is what runs out failed: at slope limit 2 a student of width 256 did no better than one of width 16 (error 0.227 against 0.250, three seeds), although 31 units are the proved floor for one round. **failed**.
- **Negative result.** The prediction about the loop counted turns and expected fewer than 256; the count came out in the thousands, because the target had collapsed to a flat line and the turns were rounding noise. **failed**.
- **New measurement.** Distilling 5 steps into a one-layer student of 64 units: error at most 1.8e-4 for slope limits 0.5 and 0.8, and 0.248 in the first round for slope limit 2 (three seeds). **measured**.
- **Known.** Iterated amplification (Christiano, Shlegeris and Amodei, 2018), expert iteration (Anthony, Tian and Barber, 2017), the error bound of approximate value iteration, and depth separation for the tent map (Telgarsky, 2016).

## Bibliography

- [@christiano2018amplification]
- [@anthony2017thinking]
- [@silver2017mastering]
- [@telgarsky2016benefits]

