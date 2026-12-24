# The largest step

**In the repository:**
[`EdgeOfStability.lean`](../../fundamentals-classification/cross-entropy/EdgeOfStability.lean),
[`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean),
[`Warmup.lean`](Warmup.lean),
notes [`edge-of-stability.md`](../edge-of-stability/README.md)
and [`spectral-bias.md`](../../fundamentals-strong-directions-first/spectral-bias/README.md).
**You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md), [One factor, again and again](../../a-map/one-factor/README.md) and [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md).

The words residual, strength and kernel are drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** A learning rate that is too large makes training blow up. The limit can be read
> off the sharpest direction.
>
> **Where it fits.** The Learning side, after [Strong directions
> first](../../fundamentals-strong-directions-first/strong-directions-first/README.md). [The edge of
> stability](../edge-of-stability/README.md) asks what happens near the limit.

## The main claim

> A direction is stable exactly when the learning rate is below
> `2 / strength`. The sharpest direction sets the largest step.

**The picture** is in [The idea](#the-idea), and **the Lean statement** is in [The statement](#the-statement).

In Lean:

```lean
theorem stable_exactly_below_two_over_strength
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (kernel_strength_pos : 0 < kernel_strength) :
    let factor_is_below_one := |1 - learning_rate * kernel_strength| < 1
    let step_is_below_edge  := learning_rate < 2 / kernel_strength  -- `rate < 2`, divided by `kernel_strength`
    factor_is_below_one ↔ step_is_below_edge := by
```

The pages after this one are details, and optional:

- [The edge of stability](../edge-of-stability/README.md)

## The idea

Every practitioner has met a learning rate that is too big. The loss
jumps about, then runs off to infinity. There is a largest step that
training can take.

The chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md) gave the reason. Along a direction of strength `strength`, a
step multiplies the error by `1 − learning_rate × strength`. That factor
is below one in size, and the error shrinks, exactly when
`learning_rate × strength` is between 0 and 2. At 2 the factor is −1. The
error flips sign and never dies down. Past 2 it grows.

**Measured**, on a model that is linear in its weights: the line is the
factor, and the dots are the ratios of the error after one step to the error
before, taken from gradient descent on the model. The shaded band is where the
factor is below one in size.

![The factor against learning rate times strength: a straight line from 1 down to minus 2, the measured dots on it, and the band from 0 to 2 where its size is below one](factor-line.png)

This is the **edge of stability**. People also report that when a
network is trained with full-batch gradient descent, the sharpness of the
loss typically climbs until it reaches `2 / learning_rate` and then hovers
just above it (Cohen et al. 2021 [@cohen2021edge]). For a model that is
linear in its weights, the number 2 is exact.

> A direction is stable exactly when the learning rate is below
> `2 / strength`. The sharpest direction sets the largest step.

## The words, seen

- **Kernel:** a table of how alike the model finds each pair of data points.
- **Strength of a direction:** how much the kernel stretches the error along it.
- **Factor:** what is left of that error after one step, `1 − learning_rate × strength`.
- **Edge:** the learning rate `2 / strength`, where the factor reaches size one.

![A schematic chain of boxes: data and model, the kernel, stretched directions with strengths 1 and 9, a factor for each, an edge 2 / strength for each, and the largest step of the whole model, 2 / strongest = 0.222](chain-of-ideas.png)

*A schematic of the page, not a measurement, with the strengths 1 and 9 of the examples below.*

A direction is **stretched** when the kernel applied to it is the same
direction, scaled: `kernel(direction) = strength × direction` (its standard
name is an eigenvector, and the strength its eigenvalue). Most directions are
turned as well. The statements below are about stretched ones.

![Left: the kernel of five data points as a table of numbers, largest on the diagonal. Right: arrows of length one and their images under the kernel with rows 2, 1 and 1, 2: the arrows along (1, 1) and (1, −1) stay on their lines and are stretched by 3 and 1, the others are turned](kernel-and-stretch.png)

**Measured** ([`guides_to_the_largest_step.ipynb`](guides_to_the_largest_step.ipynb)):
with the kernel on the right, the error along each stretched direction followed
`(1 − learning_rate × strength) ^ step` to `1.7e-16`, a straight line on a log
scale. Along the first axis, which the kernel turns, the log of the error bent
away from a straight line by 0.32: there is no single factor there.

![Size of the error against steps on a log scale: two straight lines along the stretched directions and a bent curve along the first axis](one-factor-each.png)

## An example you can do by hand

A direction has strength 10 and the error starts at 8. Try three
learning rates. The error is a height on the output axis. The strength is
output² per weight² and a learning rate is weight² per output², so
`learning_rate × strength` and the factor have no unit.

| learning rate | `learning_rate × strength` | factor | errors |
|---|---|---|---|
| 0.15 | 1.5 | −0.5 | 8, −4, 2, −1 |
| 0.20 | 2 | −1 | 8, −8, 8, −8 |
| 0.25 | 2.5 | −1.5 | 8, −12, 18, −27 |

The edge is `2 / 10 = 0.2`. Below it the error shrinks, and the sign
flips because the factor is negative. On it the error swings for ever.
Past it, after 3 steps the size is `8 × 1.5³ = 27`. The theorem below
promises at least `8 × (1 + 3 × 0.5) = 20`. It holds.

![Diagram of the example of this chapter, a schematic drawn by a script from the chapter's numbers. Three bowls for a direction of strength 10 with the error starting at 8: at learning rate 0.15 the steps hop across the bottom and land lower (8, −4, 2, −1), at 0.20, the edge 2 / 10, they land on the mirror point at the same height (8, −8, 8, −8), at 0.25 they land higher each time (8, −12, 18, −27).](../../fundamentals-the-shortest-trip/the-shortest-trip/diagram-edge-hops.png)

*Diagram of the table above, drawn from its numbers by `book/fundamentals-the-shortest-trip/the-shortest-trip/diagrams.ipynb`; it is a schematic, and the bowl is drawn as the square of the error. Look at how high each landing point sits: below the edge each hop lands lower, on the edge at the same height, past it higher.*

**Measured**, on a model with strengths 1.03 to 17.28 whose edge is
`2 / strongest = 0.1158`. Half the limit, the limit and 1.05 times the limit
start from the same error. The size of the error is on a log scale.

![Size of the error against steps at half the edge, at the edge and at 1.05 times the edge: the first dies away, the second stays level, the third grows](edge-runs.png)

## The statement

```lean
theorem stable_exactly_below_two_over_strength
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (kernel_strength_pos : 0 < kernel_strength) :
    let factor_is_below_one := |1 - learning_rate * kernel_strength| < 1
    let step_is_below_edge  := learning_rate < 2 / kernel_strength  -- `rate < 2`, divided by `kernel_strength`
    factor_is_below_one ↔ step_is_below_edge := by
```

*Read aloud:* the factor is below one in size exactly when the learning
rate is below `2 / kernel_strength`. The sign `↔` means "exactly when".
The bars `| |` are the size of a number without its sign.

```lean
theorem grows_past_edge
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    (rate_past_edge : 2 ≤ learning_rate * kernel_strength)
    (start_weights : Weights)
    {direction : Outputs}
    (direction_is_stretched :
      predict (adjoint predict direction) = kernel_strength • direction)
    (step_count : ℕ) :
```

*Read aloud:* past the edge, the error along `direction` after
`step_count` steps is at least `1 + step_count × (rate − 2)` times what it
was, with `rate = learning_rate × kernel_strength`. That grows without
limit. The quote stops before the `let` lines, which name the start and
trained sizes of the error. The sister results are `shrinks_below_edge`, where the error
never grows, and `holds_at_edge`, where it keeps its size.

## Why it is true

**The factor.** By the chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md), the error after `step_count` steps is the
factor to the power `step_count`, times the start
(`size_of_error_along_a_direction_after_many_steps`). So everything turns on
whether `|1 − rate|` is below, at or above one. That is
`factor_is_less_than_one_exactly_below_two`: the factor is below one in size exactly when
`rate` is between 0 and 2. Divide by `kernel_strength` for
`stable_exactly_below_two_over_strength`.

**Past the edge.** Then `|1 − rate| = rate − 1` is at least 1, and a
power of `1 + (rate − 2)` is at least `1 + step_count × (rate − 2)`. That
is Bernoulli's inequality again (`powers_past_the_edge_grow_at_least_linearly`).

## Four changes to the step

`Optimisers.lean` follows the same factor through four common changes.

**A schedule.** If the learning rate changes from step to step, what is
left of the error is the product of the factors
(`schedule_multiplies_its_factors`). While every `learning_rate × strength` is between 0
and 2, the error never grows (`schedule_never_grows_the_error_below_the_edge`). A step that is too
large for a direction makes it grow (`step_too_large_grows_the_error`). Warmup starts
small so that the sharpest directions are not hit with a factor above one
before they have settled.

**What a warm-up cannot do.** Small first steps do not by themselves allow a larger final rate. If
the strength of a direction stays the same, a schedule that ends past the edge makes the error
grow without bound, however small its first steps were (**proved**, as long as the warm-up did not
happen to remove the error exactly). The reason is that after the warm-up every factor is larger
than one in size.

```lean
theorem warmup_cannot_make_a_final_rate_past_the_edge_stable
    (learning_rates : ℕ → ℝ) (final_rate strength start_error : ℝ) (warmup_length : ℕ)
    (after_the_warmup : ∀ step, warmup_length ≤ step → learning_rates step = final_rate)
    (past_the_edge : 2 < final_rate * strength)
    (some_error_is_left_by_the_warmup :
      (∏ step ∈ range warmup_length, (1 - learning_rates step * strength)) * start_error ≠ 0) :
    let error_after := fun step_count : ℕ =>
      (∏ step ∈ range step_count, (1 - learning_rates step * strength)) * start_error
    Tendsto (fun more_steps => |error_after (warmup_length + more_steps)|) atTop atTop := by
```

What can protect a warm-up is a strength that falls while the steps are small: while each rate
times the strength of its own step is between 0 and 2, the error never grows (**proved**).

```lean
theorem a_schedule_under_twice_over_the_current_sharpness_never_grows_the_error
    (learning_rates strengths : ℕ → ℝ) (start_error : ℝ) (step_count : ℕ)
    (under_the_current_edge :
      ∀ step, 0 ≤ learning_rates step * strengths step ∧ learning_rates step * strengths step ≤ 2) :
    let error_after :=
      (∏ step ∈ range step_count, (1 - learning_rates step * strengths step)) * start_error
    |error_after| ≤ |start_error| := by
```

So the reading "a small first step keeps the sharpest directions from a factor above one, and that
is why warm-up works" holds only where the sharpness comes down during the warm-up. In a fixed
kernel it does not, and there the reading **failed** (a fixed-kernel run agrees: a final rate of
2.1 grew with and without a warm-up, **measured**,
[spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md)). In a small
network a linear warm-up over 100 steps did not raise the largest rate that trains (ratio 1.000
against a predicted 1.5, 5 seeds, **failed**,
[many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md)). Whether the
sharpness of a real network falls during a warm-up often enough to explain the habit is **open**.

**The condition number.** Say the strengths lie between `weakest` and
`strongest`.

```lean
theorem condition_number_sets_the_speed
    {weakest strongest strength : ℝ}
    (weakest_pos : 0 < weakest)
    (weakest_le_strongest : weakest ≤ strongest)
    (weakest_le_strength : weakest ≤ strength)
    (strength_le_strongest : strength ≤ strongest) :
    let best_step := 2 / (weakest + strongest)  -- balances the two ends of the range
    let factor_size := |1 - best_step * strength|
    let speed := (strongest - weakest) / (strongest + weakest)
    factor_size ≤ speed := by
```

*Read aloud:* with the step `2 / (weakest + strongest)`, every direction
shrinks by at least `(strongest − weakest) / (strongest + weakest)` per
step. By `weakest_direction_shrinks_by_exactly_that_factor` the weakest direction shrinks by
exactly that, so no direction can be promised more. With strengths from 1
to 9 (output² per weight²) the best step is `2 / 10 = 0.2` (weight² per
output²). The factors are 0.8 for strength 1
and −0.8 for strength 9, and the bound is `8 / 10 = 0.8`. The more uneven
the strengths, the closer that speed is to 1.

**Seen as a bowl**, with strengths 1 and 9: a small step creeps along the weak
direction, the best step 0.2 zig-zags across the strong one and gets furthest,
and a step past the edge `2 / 9` swings out along the strong one (**measured**,
12 steps: distance left 4.3, 0.55 and 2.3, from 8.1).

![Left: the edge 2 / strength as a falling curve, with strength 10 at 0.2 and strength 50 at 0.04, stable below. Right: paths of 12 gradient steps in an elongated bowl at learning rates 0.05, 0.2 and 0.23](edge-and-bowl.png)

**Measured**, with strengths 1, 2, 4 and 9: the size of each direction's
factor after one step, at a small step, at the best step and at a step past the
edge.

![Bars for the factor size of four directions at steps 0.05, 0.2 and 0.25: at 0.2 the weakest and strongest bars are equal at 0.8, at 0.25 the strongest bar is above one](many-directions.png)

**Momentum.** With momentum `momentum`, the oscillation that never dies
sits at `learning_rate × strength = 2 × (1 + momentum)` instead of 2
(`momentum_moves_the_edge_of_stability`, `flipping_error_at_the_momentum_edge_keeps_its_size`). With no
momentum this is the plain edge (`momentum_step_with_no_momentum_is_the_plain_step`). Below that edge, for
momentum between −1 and 1, every state tends to zero
(`under_the_momentum_edge_every_state_tends_to_zero`, **proved** on
[the edge of stability](../edge-of-stability/README.md)).

**Steps on part of the data.** An average of steps, each on one client's
gradient, is one step on the averaged gradient (`average_of_steps_is_a_step_on_the_average`).
With one example per client and equal shares, a step on a random example
is the full step on average (`step_on_a_random_example_is_the_full_step_on_average`). That is stochastic
gradient descent in the mean, and federated averaging after one local
step.

## What it explains

It explains where the number `2 / learning_rate` comes from, and why the
loss of a model near the edge swings from side to side. It also says why
a bad condition number slows training: the one step has to be small
enough for the strongest direction, and then the weakest crawls.

It does not explain the climb of the sharpness, nor why training
survives at the edge. In a linear model nothing changes the strengths,
and past the edge the model blows up.

## How this meets the squiggly line

The strength is the kernel's (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)), so the edge is a fact about
the kernel and the learning rate together. The note on flat minima shows
that rescaling the weights changes the step size by the square of the
scale, so what matters is the product `learning_rate × strength`, which
rescaling leaves alone. A squigglier model has stronger directions, so
for a fixed learning rate it sits nearer the edge. The averaging result
is the idea of the chapter [Averages](../../a-map/averages/README.md).

## Can the theory guess the rate of a network?

For a model linear in its weights the edge is `2 / strength`, exactly. For a network the natural guess is `2 / strength`
with the largest strength read at the starting weights. The guess was tested against the largest rate that does not
diverge in 500 steps of full-batch descent, with the predictions and the rule for success
[written first](PREDICTIONS-guessing-the-step.md): at least 90 percent of the settings within a factor of 2, and no
drift with width or depth. One seed for each setting.

![Three panels of measured largest rate against the guess, on log axes, with the line of equality and the lines a
factor of 2 away: dense networks lie mostly far above, transformers under plain descent just above the upper line, and
transformers under Adam below the line of equality, lower for wider models](guessing-the-step.png)

| Case | Settings | Measured over guessed (smallest, median, largest) | Within a factor of 2 | Verdict |
|---|---|---|---|---|
| dense ReLU, plain descent | 9 | 1.9, 5.9, 11.5 | 1 of 9 | **failed** |
| small transformer, plain descent | 6 | 2.04, 2.16, 2.28 | 0 of 6 | **failed** |
| small transformer, Adam | 6 | 0.22, 0.49, 0.78 | 3 of 6 | **failed** |

All **measured**. No ratio under plain descent was below 1.9: here the guess was a safe rate to start from, and too low
as a prediction. For the transformers it was low by nearly the same factor in all six settings, which was not predicted
and has no explanation here (**open**). "Does not diverge" is weaker than "trains": a run whose loss stays large and
finite counts, and the notebook does not separate the two. The guess is therefore not a rule for a network, and it is on
[the wishlist](../../what-is-not-here/wishlist/README.md).

## Try it

<div id="step-calculator"><p><em>On the website this is a calculator: type the strongest and weakest strength and a
learning rate, and read the edge, the best step, each factor and clock, and the steps to reach a share of the
error. The worked examples on this page hold the same numbers.</em></p></div>
<script src="step-calculator.js"></script>

The formulas are checked against the worked examples by `node step-calculator.test.cjs`. The fuller page, with
more settings, is [the sliders for the rules of thumb](../../rules-of-thumb/widget/index.html).

## Run it yourself

[`the_largest_step.ipynb`](the_largest_step.ipynb)
runs plain gradient descent on a model that is linear in its weights (sine
and cosine features, and a square matrix whose strengths 1, 2, 4 and 9 were
set by construction, so that kernel is not evidence), and projects the error on
the kernel's eigenvectors. The factor `1 − learning_rate × strength` matched
along every direction to `3.7e-16` of the start error. The three runs of the
hand example gave `8, −4, 2, −1` and `8, −8, 8, −8` and `8, −12, 18, −27`; the
size 27 is above the promised 20. On the Fourier model, with strengths 1.032 to
17.278 and edge `2 / strongest = 0.1158`, the error after 300 steps was below
the start at 0.5, 0.9 and 0.99 times the edge, above it at 1.01, 1.1 and 1.5
times, and at the edge the error along the strongest direction kept its size to
12 digits. For strengths 1, 2, 4 and 9, one step at 0.2 gave factors 0.8, 0.6,
0.2 and −0.8. Of 1000 rates, each tried for one step, none did better than 0.8
in its worst direction (0.8001, at 0.1999). Shrinking the error 100-fold took 72
steps at 0.05, 21 steps at 0.2, and never happened at 0.25, where one step gave
the strongest direction a factor of size 1.25. A schedule of 12 random rates
matched the product of its factors to `2.6e-16`. Heavy-ball descent at
`learning_rate × strength = 2 × (1 + momentum)` with momentum 0.5 kept the
error at 8 and −8, and at 0.9 and 1.1 times that edge it did not (size 0.0008456
and 1.274e+04 after 20 steps). The one-step equality for 15 single-example steps is algebra, printed as "by
construction, cannot fail", and is not counted. Two local steps before
averaging did differ from two steps on the mean gradient (largest gap 0.148),
which is where that equality stops. The answers below came out as edge 0.04, then −3, 1.8, −1.08, then
0.2 with 0.6. The notebook has 29 checks that can fail, and two lines marked "by
construction, cannot fail" that are not counted. This is evidence for a
fixed kernel, not a proof, and it does not test the open questions below. Run it
with `jupyter nbconvert --to notebook --execute --inplace book/connection-to-how-training-works/the-largest-step/the_largest_step.ipynb`.

## What is not shown

- **Why sharpness rises during training.** For a trained network with an
  activation this is **open**. The obstacle: in the linear model the strengths
  never change, so it has nothing to prove here. [The edge of
  stability](../edge-of-stability/README.md) proves a rise for two weights in a
  row and for a linear network with one hidden layer, and proves that a
  saturating unit loses strength, so no statement for every network is true.
  For a trained network the sign of `⟨gradient, H gradient⟩` would have to be
  found along the path of training.
- **Why training survives at the edge.** **open** A linear model cannot
  survive past the edge (`grows_past_edge`), so the reason needs a strength that
  falls while the error swings. For two weights that fall is proved; that the
  run then converges is **measured**, and the missing piece is a lower bound on
  how much the imbalance of the two weights falls at each swing.
- **Mini-batches.** Only the mean of a random step is proved
  (`step_on_a_random_example_is_the_full_step_on_average`). Whether random
  steps diverge is decided by the second moment of a product of random
  factors, and nothing here states it. **open**
- **Federated averaging after more than one local step.** The equality of one
  local step is false as written for two: two local steps before averaging
  differ from two steps on the mean gradient (**measured**, gap 0.148).
- **Real networks.** All of it is for a fixed kernel. A network's kernel
  moves: in a two-layer ReLU network the three strongest directions of the
  starting kernel stopped being only stretched. The share of their image off
  their own line reached a median of 0.86 at width 16, 0.32 at width 256 and
  0.15 at width 4096 (**measured**, three seeds, 500 steps, step `1 /` the
  largest strength at the start). The prediction that it stays below 0.1 at
  width 4096 **failed**
  ([predictions](PREDICTIONS-kernel-moves.md)). The guess of the rate from the
  starting strength also failed its test on small networks (the section above).

![Turn of the worst of three starting directions against gradient steps for widths 16, 256 and 4096: all rise from zero, and the narrower the network the higher](kernel-moves.png)

## Check yourself

1. A direction has strength 50. What is the largest stable learning rate?
2. With strength 4 and learning rate 0.4, the error starts at 5. What
   are the next three errors?
3. Strengths run from 2 to 8. What is the best step, and how much does the
   weakest direction shrink per step?

**Answers.** (1) Below `2 / 50 = 0.04`, by `stable_exactly_below_two_over_strength`.
(2) The rate is 1.6 and the factor is −0.6, so the errors are −3, 1.8,
−1.08, by `shrinks_below_edge`. (3) `2 / (2 + 8) = 0.2`. The weakest
factor is `1 − 0.2 × 2 = 0.6`, which is `(8 − 2) / (8 + 2)`, by
`weakest_direction_shrinks_by_exactly_that_factor`.

## Our contributions

No new result: this chapter states the largest stable step of gradient descent on a linear model. What is added here is a proof written in Lean.

- **New proof in Lean.** The stability limit `2 / strength` of gradient descent on a quadratic cost and
  the convergence rate set by the condition number; the proofs checked by Lean
  (`stable_exactly_below_two_over_strength`, `condition_number_sets_the_speed`) were written for this
  book. **proved**.
- **Known.** The step size limit of gradient descent on a quadratic, the best fixed step
  `2 / (weakest + strongest)`, the momentum edge of the heavy ball method, and the edge of stability seen
  in networks (Cohen and others 2021).
- **New proof in Lean.** With a fixed sharpness a warm-up cannot make a final rate past the edge stable;
  the proof checked by Lean (`warmup_cannot_make_a_final_rate_past_the_edge_stable`) was written for this
  book. **proved**. The fact is elementary.

## Bibliography

- [@cohen2021edge]

Previous: [The prompt: saying it again, and working in steps](../../connection-to-transformers/the-prompt/README.md) · Next: [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md)
