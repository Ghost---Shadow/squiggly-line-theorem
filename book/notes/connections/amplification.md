# Amplification and distillation

**In the repository:** the plan is in
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md), "Priority 3". Depth and the
tent map are in [`Depth.lean`](../../../lean/SquigglyLine/Networks/Depth.lean) and
[`depth-separation.md`](../supporting/network-shape/depth-separation.md). The Lean file for this
page is [`Amplification.lean`](../../../lean/SquigglyLine/Connections/Amplification.lean).

Written on 8 Dec 2026, from the author's definition: "If an RL policy gets the answer right in 5
steps, we distill it down to 1 step." This page is the plain English that comes before the Lean
(step 1 of the order of work). Each claim is marked **proved** (in the Lean file above),
**recalled** (from the literature, not proved here) or **open**.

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
iteration, without an external reward. Expert iteration (Anthony, Tian and Barber, 2017) and
the training loop of AlphaGo Zero, where the search amplifies the network and the network is
trained towards the search (Silver and others, 2017), are **recalled** and to be checked before
they go into `references.bib`. The author points to Robert Miles's video on the loop, "How to Keep Improving When You're Better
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
times.

## Statement 2: the error of a distilled step, used many times (**proved**)

Suppose the student is within `ε` of the step at every state, and the step has slope limit `L`.
Use the student `k` times in a row. Then it is within

    ε × (1 + L + L² + ... + L^(k−1))

of the step used `k` times, at every state.

*Why.* By induction on `k`. After `k + 1` uses, compare `student(a)` with `step(b)`, where `a`
and `b` are the two results after `k` uses. Go through `step(a)`: the student is within `ε` of
it, and `step(a)` is within `L × dist(a, b)` of `step(b)`. So the new error is at most `ε + L ×`
the old one.

This is a standard recursion (**recalled**: it is the error bound of approximate value
iteration, where the step is the Bellman backup, whose slope limit in the largest-difference
distance is the discount `γ`, giving the familiar `ε / (1 − γ)`; Bertsekas and Tsitsiklis,
"Neuro-Dynamic Programming", 1996).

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
25, then 125.

## Statement 5: what a one-layer student of the tent needs (**proved**, from depth separation)

A student with one hidden layer of ReLU units is a straight line between its kinks, and it has
at most one kink per unit. A curve that crosses a level many times needs a kink between
crossings (`two_crossings_hold_a_kink_between_them`). So a one-layer student that stays within
one half of `k` steps of the tent, at the `2^k + 1` grid points where the tent turns, has at
least `2^k − 1` units (`depth_separation_one_unit_per_inner_grid_point`). With Statement 4:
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
the square root). With folding steps the loop stops where a student of that size cannot draw
the next curve, and Statement 5 says where that is for a one-layer student: the limit is set by
the architecture. Which regime a task is in is a property of the
step, measured by one number, its slope limit along the trajectory.

It is the squiggly line theorem seen from the side of the target. An amplified folding policy
is a **squeezed** curve: closer to every label
(`tent_layers_cover_within_one_over_two_to_the_layers`), steeper, and no better at any one
state until it is trained. The student is asked to draw that squeezed curve in one piece.

## What is not shown

- **Real policies are not one function of one number.** A policy in a game maps a board to a
  move, the state is discrete, and a tree search uses the evaluator many times along many
  branches, which is not the same function applied five times in a row. The
  model here is the simplest one in which "five steps into one" can be drawn.
- **The slope limit of a real step is not measured.** Nothing here says which regime Go, or
  any task, is in. For value functions the Bellman backup shrinks (**recalled**), which
  suggests the shrinking regime for value targets; for policies no such statement is made.
- **Approximation, not exact copying.** Statement 4 is about copying the tent on its grid. How
  large the error of a too-small student must be is **recalled** (Telgarsky, 2016) and not
  proved here.
- **Training.** Nothing here says whether gradient descent finds the student.
