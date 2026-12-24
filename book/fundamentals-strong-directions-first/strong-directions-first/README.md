# Strong directions first

**In the repository:**
[`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean),
[`KernelSpectrum.lean`](KernelSpectrum.lean),
note [`spectral-bias.md`](../spectral-bias/README.md).
**You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [One factor, again and again](../../a-map/one-factor/README.md).

The words residual, pattern, strength and kernel are drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Training gets the broad shape early and the fine detail late. Knowing why tells
> you what stopping early will leave out.
>
> **Where it fits.** The Learning claim, one direction at a time. [Spectral bias: strong directions
> first](../spectral-bias/README.md) has the full account.

## The main claim

> Each direction of the error has its own clock, of about
> `1 / (learning_rate × strength)` steps. A strong direction is learned
> first, no direction can be hurried, and every direction with some
> strength is learned in the end.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the example of this chapter, a schematic drawn by a script from the chapter's numbers. Left: the error split into a strong and a weak part, both taken as 1 at the start (illustrative), moving from (1, 1) in steps; the strong part falls to 0.001 by step 10 while the weak part is 0.951, and the weak part reaches 0.37 only at step 200. Right: bars of the share left after 10 and 200 steps for strengths 5 and 0.05.](../../fundamentals-the-shortest-trip/the-shortest-trip/diagram-two-clocks.png)

In Lean, the two bounds on one direction of the error:

```lean
theorem spectral_bias
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    (rate_le_one : learning_rate * kernel_strength ≤ 1)
    (start_weights : Weights)
    {direction : Outputs}
    (direction_is_stretched :
      predict (adjoint predict direction) = kernel_strength • direction)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights
    let start_error   := inner ℝ direction
      (GET_RESIDUAL linear_predict labels start_weights)
    let trained_error := inner ℝ direction
      (GET_RESIDUAL linear_predict labels trained_weights)
    let rate          := learning_rate * kernel_strength
    let lower_bound   := (1 - step_count * rate) * |start_error|
    let upper_bound   := Real.exp (-(step_count * rate)) * |start_error|
    let not_hurried   := lower_bound ≤ |trained_error|
    let runs_out      := |trained_error| ≤ upper_bound
    not_hurried ∧ runs_out := by
```

The pages after this one are details, and optional:

- [Spectral bias: strong directions first](../spectral-bias/README.md)

## The idea

People who train networks see a pattern. Early in training the model has
the broad shape of the data and misses the fine detail. The detail comes
later. This is called **spectral bias**: in experiments that fit sums of
sine waves, deep ReLU networks learn the low frequencies, the smooth,
slow-changing part, first and the fine wiggles later (Rahaman et al. 2019
[@rahaman2019spectral]).

The model of this page is a model linear in its weights, so its kernel is
fixed, trained by full-batch gradient descent. The geometric decay below is
what this model gives. It is an assumption about real training, not
something observed there.

For a model that is linear in its weights, this is one line of algebra
from the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md). Along a pattern of strength `strength`, one gradient
step multiplies the error by `1 − learning_rate × strength`. Strong
patterns shrink fast. Weak ones shrink slowly. A pattern of strength
zero does not shrink at all.

> Each direction of the error has its own clock, of about
> `1 / (learning_rate × strength)` steps. A strong direction is learned
> first, no direction can be hurried, and every direction with some
> strength is learned in the end.

**A common misunderstanding.** "Spectral" here does not mean a spectrum
of sine waves. It means the spectrum of the kernel: its strengths, which
are its eigenvalues. The statement below is about any direction the
kernel only stretches. Those directions are sines in one special case:
inputs evenly spaced over a period, and a kernel that depends only on
the gap between two inputs, as the Fourier kernel of the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) does.
With unevenly spaced inputs the sines are no longer such directions.
The special case is **proved** below, in "The Fourier version". The
failure for uneven inputs is **measured** in the notebook.

## An example you can do by hand

Take learning rate 0.1 and two directions, as in the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md). One has
strength 5, so `rate = learning_rate × strength = 0.5`. The other has
strength 0.05, so its rate is 0.005. A strength is output² per weight² and
the learning rate is weight² per output², so a rate has no unit.

The clocks are `1 / 0.5 = 2` steps and `1 / 0.005 = 200` steps, counts of
gradient steps. A share of error left has no unit.

After 10 steps the share of error left is:

- strong: `0.5^10`, about 0.001. It is learned.
- weak: `0.995^10`, about 0.951. Almost nothing has happened.

After 200 steps the weak direction has `0.995^200`, about 0.37 left. One
clock has run, and about two thirds of the error has gone.

![Diagram of the example of this chapter, a schematic drawn by a script from the chapter's numbers. Left: the error split into a strong and a weak part, both taken as 1 at the start (illustrative), moving from (1, 1) in steps; the strong part falls to 0.001 by step 10 while the weak part is 0.951, and the weak part reaches 0.37 only at step 200. Right: bars of the share left after 10 and 200 steps for strengths 5 and 0.05.](../../fundamentals-the-shortest-trip/the-shortest-trip/diagram-two-clocks.png)

*Diagram of the example above, drawn from its numbers by `book/fundamentals-the-shortest-trip/the-shortest-trip/diagrams.ipynb`; it is a schematic, and the start error of 1 in each direction is illustrative, because the chapter gives none. On the left, look at the path: it runs left along the strong direction first and only then down the weak one. On the right, look at the purple bars: the weak direction is still at 0.951 when the strong one is gone.*

## The statement

```lean
theorem spectral_bias
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    (rate_le_one : learning_rate * kernel_strength ≤ 1)
    (start_weights : Weights)
    {direction : Outputs}
    (direction_is_stretched :
      predict (adjoint predict direction) = kernel_strength • direction)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights
    let start_error   := inner ℝ direction
      (GET_RESIDUAL linear_predict labels start_weights)
    let trained_error := inner ℝ direction
      (GET_RESIDUAL linear_predict labels trained_weights)
    let rate          := learning_rate * kernel_strength
    let lower_bound   := (1 - step_count * rate) * |start_error|
    let upper_bound   := Real.exp (-(step_count * rate)) * |start_error|
    let not_hurried   := lower_bound ≤ |trained_error|
    let runs_out      := |trained_error| ≤ upper_bound
    not_hurried ∧ runs_out := by
```

*Read aloud:* along a direction that the kernel only stretches, the
error left after `step_count` steps is at least `1 − step_count × rate`
of what it was and at most `exp(−step_count × rate)` of it. Here `inner`
measures how much of the error lies along `direction`, and `Real.exp` is
the exponential, the number `e` raised to a power. The condition
`rate_le_one` says the step is not too big for this direction.

The second statement compares two directions.

```lean
theorem strong_directions_first
    {learning_rate : ℝ}
    {weak_strength : ℝ}
    {strong_strength : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (weak_le_strong : weak_strength ≤ strong_strength)
    (strong_rate_le_one : learning_rate * strong_strength ≤ 1)
    (step_count : ℕ) :
    let strong_rate  := learning_rate * strong_strength
    let weak_rate    := learning_rate * weak_strength
    let strong_share := (1 - strong_rate) ^ step_count
    let weak_share   := (1 - weak_rate) ^ step_count
    strong_share ≤ weak_share := by
```

*Read aloud:* at every step, the strong direction has no more error
left than the weak one.

Two more results complete the picture.
`each_direction_runs_on_its_own_clock` gives the exact share,
`(1 − learning_rate × kernel_strength) ^ step_count`, and
`direction_of_zero_strength_is_never_learned` says that a direction of
strength zero keeps its error for ever.

## Why it is true

**One step.** The kernel only stretches `direction`, by `kernel_strength`.
A gradient step removes `learning_rate` times the kernel applied to the
error. Along `direction` that is `learning_rate × kernel_strength` of the
error. So the error is multiplied by `1 − learning_rate × kernel_strength`
(`one_step_shrinks_one_direction`).

**Many steps.** Repeat. Each step multiplies by the same factor, so
`step_count` steps multiply by its power. The directions do not talk to
each other.

**The two bounds.** The share left is `(1 − rate) ^ step_count`, with `rate`
between 0 and 1.

**The lower bound** is `1 − step_count × rate`, Bernoulli's inequality
(`learning_cannot_be_hurried`). Each step removes the share `rate` of what is
left. What is left shrinks, so each step removes less than `rate` of the
start error. After `step_count` steps no more than `step_count × rate` of the
start has gone. It says something only while `step_count × rate` is below 1,
that is, before one clock has run: no direction can be hurried.

**The upper bound** is `exp(−step_count × rate)` (`learning_does_run_out`).
The curve `exp(−x)` lies above its tangent line `1 − x`, so one step keeps at
most `exp(−rate)`, and `step_count` steps keep at most that to the power
`step_count`. Stepping by a share each time never decays more slowly than the
smooth decay at the same rate: every direction with a rate above zero is
learned in the end.

The comparison of two directions is `larger_rate_leaves_a_smaller_share`: a
larger rate, up to 1, leaves a smaller share.

## All the directions at once

So far the chapter has followed one direction. Now take them all.

Suppose the outputs have a full set of directions that the kernel only
stretches, each of length 1 and at right angles to the others. A kernel
always has such a set. Mathlib proves it
(`LinearMap.IsSymmetric.eigenvectorBasis`). Here the set is taken as
given.

Split the starting error into its parts along these directions. Each
part shrinks by its own factor, and no part leaks into another. So the
squared loss is a sum with one term for each direction:

```
squared loss after step_count steps
  = sum over the directions of
    (1 − learning_rate × strength) ^ (2 × step_count) × (start part)²
```

```lean
theorem loss_after_many_steps_is_a_sum_over_directions
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (directions : OrthonormalBasis Directions ℝ Outputs)
    (strength : Directions → ℝ)
    (directions_are_stretched :
      ∀ i, predict (adjoint predict (directions i))
        = strength i • directions i)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights
    let start_error   := GET_RESIDUAL linear_predict labels start_weights
    let trained_error := GET_RESIDUAL linear_predict labels trained_weights
    let squared_loss  := ‖trained_error‖ ^ 2
    let sum_of_squares := ∑ i,
      ((1 - learning_rate * strength i) ^ step_count) ^ 2
        * inner ℝ (directions i) start_error ^ 2
    squared_loss = sum_of_squares := by
```

*Read aloud:* `directions` is the full set, and `OrthonormalBasis` says
they have length 1 and are at right angles. `directions_are_stretched`
says the kernel stretches each one by its own `strength`. The squared
length of the error after training is the sum, over the directions, of
the squared factor times the squared start part.

The proof is short. An error is the sum of its parts along such a set,
and its squared length is the sum of their squares, which is the theorem
of Pythagoras. Each part is covered by
`each_direction_runs_on_its_own_clock` above.
`residual_after_many_steps_is_a_sum_over_directions` says the same for the error itself.

So the loss curve of a model that is linear in its weights is a sum of
decaying terms. The strong directions are gone early. What is left later
is the weak ones.

## The Fourier version

In one case the directions can be written down, and they are waves.

Take `input_count` inputs, evenly spaced over one period. Take a model
whose kernel depends only on the gap between two inputs and is a sum of
cosines of that gap, where frequency `k` enters with the square of
`amplitude k`. A Fourier series has such a kernel. Its features are
`amplitude k × cos(k × input)` and `amplitude k × sin(k × input)` for
each frequency `k`, and the overlap of the features of two inputs is the
sum of `amplitude k ² × cos(k × gap)` (`fourier_series_kernel_sees_only_the_gap`). Keep
every frequency below half the number of inputs.

> Then the wave of a given frequency, read off at the inputs, is a
> direction the kernel only stretches. Its strength is half the number
> of inputs times the square of the amplitude at that frequency.

```lean
theorem fourier_direction_is_stretched
    {Weights : Type*} [NormedAddCommGroup Weights]
    [InnerProductSpace ℝ Weights] [CompleteSpace Weights]
    (input_count : ℕ)
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ)
    (lifted_inputs : Fin input_count → Weights)
    (kernel_is_cosines :
      let input_at := fun index : ℕ => 2 * PI * index / input_count
      ∀ input_index other_index : Fin input_count,
        inner ℝ (lifted_inputs input_index) (lifted_inputs other_index)
        = ∑ k ∈ Icc 1 frequency_count, amplitude k ^ 2
            * cos (k * (input_at input_index - input_at other_index)))
    (frequency : ℕ)
    (phase : ℝ)
    (frequencies_below_half_count : 2 * frequency_count < input_count)
    (frequency_pos : 1 ≤ frequency)
    (frequency_le_count : frequency ≤ frequency_count) :
    let input_at := fun index : ℕ => 2 * PI * index / input_count
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let wave : EuclideanSpace ℝ (Fin input_count) :=
      WithLp.toLp 2 fun i => cos (frequency * input_at (i : ℕ) - phase)
    let kernel_image := predict (adjoint predict wave)
    let stretched_wave :=
      (input_count / 2 * amplitude frequency ^ 2) • wave  -- the strength of the direction
    kernel_image = stretched_wave := by
```

*Read aloud:* `input_at` is the evenly spaced input with number `index`.
`kernel_is_cosines` says the kernel of two inputs is the sum of cosines
of their gap. `wave` is a cosine of the given frequency, with any
`phase`, read at each input. With phase 0 it is the cosine. With a
phase of a quarter turn it is the sine. `PREDICT_ON_EXAMPLES` gives the
model's outputs on the inputs as a function of the weights. The last
line says that the kernel sends the wave to
`input_count / 2 × amplitude frequency ²` times itself.

So `spectral_bias` applies to the wave, with that strength.
`fourier_spectral_bias` states the factor: each step multiplies the
error along the wave by
`1 − learning_rate × input_count / 2 × amplitude frequency ²`.
`fourier_series_direction_is_stretched` is the same statement for the
Fourier series itself, with nothing assumed about the kernel.

**An example.** Take 8 inputs (a count), amplitude 1 at frequency 1 and
amplitude 0.1 at frequency 3 (output per unit of weight). The strengths are
`8 / 2 × 1 = 4` and `8 / 2 × 0.01 = 0.04`, in output² per weight². With
learning rate 0.1 (weight² per output²) the clocks are `1 / 0.4 = 2.5` steps
and `1 / 0.004 = 250` steps. The smooth wave is
learned a hundred times sooner, because its coefficient is allowed to be
ten times larger.

**Why it is true.** There are three steps.

1. *A wave read at evenly spaced points cancels.* Read a cosine at
   points that go round a whole number of turns in equal steps. The
   values sum to zero, unless each step is itself a whole number of
   turns (`evenly_sampled_wave_sums_to_zero`). To see it, multiply each value by
   twice the sine of half a step. That turns it into the difference of
   two sines. The differences telescope, and the two sines that are left
   are a whole number of turns apart, so they are equal.
2. *Two different waves do not overlap.* The product of two cosines is
   half the cosine of the sum of the two angles plus half the cosine of
   their difference. Summed over the inputs, each half is a wave as in
   step 1, so it cancels. There is one exception. When the two
   frequencies are equal the difference is constant, and the sum is half
   the number of inputs (`sampled_waves_of_different_frequencies_do_not_overlap`). Keeping the frequencies
   below half the number of inputs is what stops the sum of two
   frequencies from being a whole number of turns per step.
3. *The kernel in coordinates.* Give each input a number. The kernel
   sends this list to a new list: at each input, the sum over all the
   inputs of the kernel between the two, times the number
   (`kernel_of_predictor_in_coordinates`). Put the wave in and use step 2
   once for each frequency. Only the wave's own frequency is left.

## What it explains

All three readings below hold in the model. For a network they are
**argued** or **open**.

**The order of learning.** The directions of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) are learned in
order of strength. The proof does not say which directions are strong in a
real network. For common networks the strong ones are reported to be the
smooth ones. Here the strengths are given, not derived. **open**

**Early stopping.** Suppose the true pattern lies in strong directions and
the noise lies in weak ones. Stop after 20 steps in the example. The
strong share is `0.5^20`, about one in a million. The weak share is about
0.90, and `spectral_bias` says it cannot be below `1 − 20 × 0.005 = 0.9`.
So the pattern is fitted and the noise has hardly been touched. This is
**argued** from the two bounds. That real data splits this way is **open**.

**Grokking.** A network sometimes fits its training data early and only
much later does well on new data. If the part that generalises lies in a
weak direction, its clock is long. The lower bound says nothing visible
happens for about that long, and the upper bound says it does get learned.
That is a statement about a fixed kernel. In one real grokking run, addition modulo 97, it was
not what happened: the model linearised at its starting weights (a fixed kernel) reached 0.07%
test accuracy at most and the trained network 100%, so the features changed (**measured**, one
seed, Section "A real grokking run was not a long clock" of
[spectral bias](../spectral-bias/README.md)). As an account of that run the long clock of a weak
direction **failed**. Whether every grokking run changes its features is **open**.

## How this meets the squiggly line

This is the kernel of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), read one direction at a time. In the
Fourier model on evenly spaced inputs, the strength of a frequency is
half the number of inputs times the square of the size its coefficient
is allowed (`fourier_direction_is_stretched`). If high frequencies get small sizes, the smooth
part is learned first and the squiggles last. So the order in which
squiggles appear in training is set by the same sizes that set how
squiggly the model is at the start.

## Run it yourself

[`strong_directions_first.ipynb`](strong_directions_first.ipynb)
trains models that are linear in their weights by real full-batch gradient
descent, and compares the error along each direction with the statement. These
are measurements on examples, not proofs. The proof is `spectral_bias`.

**One factor per direction, between the two bounds.** The model has 12 data
points and 8 weights, so its kernel has 4 strengths equal to zero; the other
8 run from 12.85 down to 0.043. The learning rate is 0.9 divided by the
strongest strength, so every `rate` is at most 0.9. Over 400 steps the
**measured** error along each of the 12 directions differs from
`(1 − rate) ^ step` times its start by at most `8e-15`. It lies between the
two bounds of `spectral_bias` to within `2e-14`, and the four directions of
strength zero do not move. The control is an error that starts along a
coordinate axis, which the kernel does not only stretch. It leaves its line
(it reaches 0.42 away from it), and the largest gap between the log of its
size and a straight line is 0.38, against `3e-12` for an eigen-direction.

![Share of the start error left against gradient steps for five directions of a linear model, each between its two bounds](two-bounds.png)

The solid curves are **measured**; the dashed bounds are **from the formula**.
Each direction has its own slope. The measured share first fell below `1e-4` at step 4, 30, 48 and
178 for the four strongest directions shown, while the weakest shown
(clock 335.6 steps) was still at 0.303 at step 400. The dots mark one clock of each.

**Where the bounds are tight, and where the lower one is empty.** In the same
run, 2685 points of (direction, step) have `step × rate` at least 1. At every
one of them the lower bound is not positive, so it says nothing there; that is
algebra (the notebook prints it as "by construction, cannot fail") and is not counted as a
check. The upper bound (from the formula) divided by the **measured** share, taken at the step where `step × rate`
is 0.1, 0.5, 1, 2 and 5, had medians (over the directions that had not yet
fallen below `1e-6`) of 1.002, 1.037, 1.078, 1.213 and 1.634. The lower bound
divided by the share had medians 1.000, 0.838, 0, 0, 0; the zeros are from the formula. The largest upper-bound-over-share ratios
in those five groups were 1.022, 4.066, 4.066, 16.530 and 2.299. A formula worked out for this
section says the log of that ratio is between `step × rate² / 2` and
`step × rate² / (2 (1 − rate))`. At all 1424 points where the
share was above `1e-6` none was outside, but that is **from the formula**: the measured
share already equals `(1 − rate) ^ step`, so this is the series for `−ln(1 − rate)` and not
independent evidence. So the upper bound is tight when
`rate` is small and loose when the rate is near 1, and the lower bound is useful only for
the first clock.

**The Fourier case.** With 16 inputs evenly spaced over one period and
features `amplitude × cos(k × input)` and `amplitude × sin(k × input)` for
`k` from 1 to 7, with `amplitude = 1 / k`, the sampled cosines and sines were
only stretched by the kernel, to within `3e-14`, each with strength
`(number_of_inputs / 2) × amplitude²`, which is `8 / k²`, to within a relative
`2e-15`. Gradient descent then needed 1, 3, 7, 12, 19, 28 and 38 steps to
remove half of the error for `k` from 1 to 7. The same numbers came from the
cosines, from the sines and from the formula `(1 − rate) ^ step`. For evenly
spaced inputs that the cosines and sines are only stretched by the kernel is
proved by `fourier_series_direction_is_stretched`; the run measures what that theorem states. The control moves each input by up
to 0.3 of the spacing. The sampled cosines and sines were then not eigen-directions: the
gap was between 0.03 and 0.94, and the strengths read off them were off from
`8 / k²` by a relative error of up to 1.8.

![Left: strength of the kernel along the cosine of each frequency, for evenly and unevenly spaced inputs, against the formula. Right: steps until half the error is gone, measured on evenly spaced inputs, against the formula](fourier-order.png)

The points are **measured** and the lines are **from the formula**. The order in which frequencies are learned here
follows the strengths, which come from the choice `amplitude = 1 / k`; the
experiment does not show that real networks choose such sizes.

**A step that is too big.** The same model, with the learning rate set so that
the strongest direction has `rate` equal to 0.5, 1, 1.5, 2 and 2.5. The error
along it was `(1 − rate) ^ step` times its start at every step, to within
`3e-14` (relative to the largest value). For `rate` at most 1 neither bound was
broken. For `rate` above 1 the sign changed at every one of 30 steps, and
the upper bound was broken at all 30 steps, since the hypothesis `rate_le_one` does not hold. The size after 30
steps was `9e-10` at rate 1.5, 1 at rate 2, and `2e5` at rate 2.5.

To run it:

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-strong-directions-first/strong-directions-first/strong_directions_first.ipynb
```

It makes 18 checks and prints the same lines every time. The runs outside the model are in
[`outside_the_model.ipynb`](outside_the_model.ipynb).

## Outside the model

Predictions written first in [`PREDICTIONS-outside-the-model.md`](PREDICTIONS-outside-the-model.md), run in
[`outside_the_model.ipynb`](outside_the_model.ipynb): the same two bounds along the three strongest
directions of the starting kernel that carry start error, 200 steps, the strongest rate 0.2, CPU, five seeds
where there is randomness. All **measured**, on 16 points.

| Setting | Points inside the band | Above the upper bound | Below the lower bound |
|---|---|---|---|
| full batch, linear model (control) | 100% | 0% | 0% |
| batches of 4 | 26.6% | 70.9% | 2.6% |
| batches of 1 | 19.9% | 76.9% | 3.2% |
| tanh network, weight scale 0.3 | 11.1% | 66.5% | 22.3% |
| tanh network, weight scale 1 | 28.9% | 61.2% | 9.8% |
| tanh network, weight scale 3 | 22.3% | 74.7% | 3.0% |

Both bounds break when either assumption is dropped, the upper one more often. The lower bound breaks too:
a share sometimes fell faster than `1 − step_count × rate` allows. The first run failed its own control
because it measured directions that held no start error; the predictions file says so.

![Four panels of the share of error left against gradient steps with the band between the bounds: inside it for the full batch linear model, a noisy floor above it for batches of one point, and curves that leave it for a tanh network at two weight scales](outside-the-model.png)

*Only the strongest of the three directions is drawn; the table counts all three.*

## What is not shown

- **That real training decays exponentially.** It does in this model. With
  mini-batches or a kernel that moves, the share left a band that holds in the
  model (the table above). **open**
- **Deep networks.** The kernel of a deep network changes while it
  trains. The statement here is for a fixed kernel. **open**
- **That smooth means strong.** For the Fourier model on evenly spaced
  inputs the strengths now follow from the sizes of the coefficients. A
  model that gives its high frequencies small sizes learns the smooth
  part first. That the sizes fall with frequency is a choice of model,
  not a result. For a real network the strengths are those of its own
  kernel, and which directions are strong there is **open**.
- **Uneven inputs and fast waves.** With unevenly spaced inputs the
  waves are no longer directions the kernel only stretches. At half the
  number of inputs or above, a fast wave read at the inputs looks like a
  slower one. Neither case is covered by the Fourier version.
- **Step size.** The bounds need `learning_rate × strength ≤ 1` for the
  direction in question. The chapter [The largest step](../../connection-to-how-training-works/the-largest-step/README.md) covers larger steps.

## Check yourself

1. The learning rate is 0.01 and a direction has strength 20. What is its
   clock, and how much error is left after 5 steps?
2. A direction has strength 0. After a million steps, how much of its
   error is left?
3. Directions of strength 2 and 3 are trained with learning rate 0.1.
   Which has less error left after 4 steps?

4. Sixteen evenly spaced inputs, and frequency 2 has amplitude 0.5.
   What is the strength of that wave?

**Answers.** (1) The rate is `0.01 × 20 = 0.2`, so the clock is 5 steps.
After 5 steps the share is `0.8^5`, about 0.33. It lies between the bounds
`1 − 5 × 0.2 = 0` and `exp(−1)`, about 0.37. (2) All of it, by
`direction_of_zero_strength_is_never_learned`. (3) The one of strength 3:
`0.7^4` is about 0.24, and `0.8^4` is about 0.41. That is
`strong_directions_first` with rates 0.3 and 0.2. (4) Half the number
of inputs times the square of the amplitude: `16 / 2 × 0.25 = 2`, by
`fourier_direction_is_stretched`.

## Our contributions

No new result: this page restates spectral bias for models that are linear in their weights.

- **New proof in Lean.** The error along each eigendirection of the kernel, and that sampled waves are eigendirections on evenly spaced inputs; the proofs checked by Lean (`spectral_bias`, `fourier_direction_is_stretched`) were written for this book. **proved**.
- **Known.** Gradient descent on least squares shrinks each eigendirection of the kernel at its own rate, so strong directions are learned first; spectral bias in networks is reported by Rahaman and others (2019) [@rahaman2019spectral].
- **Known.** On evenly spaced inputs a kernel that depends only on the gap is circulant, and Fourier modes are its eigenvectors.

## Bibliography

- [@rahaman2019spectral]

Previous: [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md) · Next: [Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md)
