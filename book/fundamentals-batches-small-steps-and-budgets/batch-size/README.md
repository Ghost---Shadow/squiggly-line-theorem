# Batch size and learning rate

**Proofs:** [`BatchSize.lean`](../batches-steps-and-budgets/BatchSize.lean), [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean).
**Experiments:** [`batch_size.ipynb`](batch_size.ipynb), with the predictions written before the first run in [`PREDICTIONS-batch-size.md`](PREDICTIONS-batch-size.md) and, for two theorems added later, in [`PREDICTIONS-batch-size-followup.md`](PREDICTIONS-batch-size-followup.md).
**In the repository:** the fuller chapter [Batches, small steps and budgets](../batches-steps-and-budgets/README.md) quotes some of the same theorems beside small steps and the compute budget.

> **Why it matters.** People scale the learning rate with the batch. This page shows when that is exact
> enough and what the leftover term is.
>
> **Where it fits.** The full page on batches behind [Batches, small steps and
> budgets](../batches-steps-and-budgets/README.md). [Many small steps](../small-steps/README.md) is
> next.

> Make the batch twice as big and the learning rate twice as big. For a
> model that is linear in its weights, two small steps then equal one big
> step, up to one term of order `learning_rate²`. With three batches there
> is one such term for each pair of batches, and one term of order
> `learning_rate³`. The gap between two steps and one is never more than
> `learning_rate²` times the second batch's squared size times the first
> push. If two or three batches share nothing, small steps and one big step
> are equal.
>
> All of that is **proved** in Lean, for given batches. On a small network
> on MNIST (one seed) the rule held up to batches of 256 examples, missed
> narrowly at 512 and collapsed at 1024. Where it stops is **measured**,
> not proved. The noise of picking batches by chance is in no theorem here.

**How to read this page.** Sections 1 and 2 give the idea and an example by
hand. Sections 3 to 9 are one theorem each: plain words, the Lean statement,
why it is true, and a measured picture, with those that rest on more of the
others first. Sections 10 to 12 test what the page only argues or recollects.
Section 13 says what to do with it. Read a theorem's plain words first and
its Lean statement only if you want the exact hypotheses.

**Prerequisites.** Gradient descent: move the weights against the slope of
the loss, by a step of size `learning_rate`. The chapter
[The kernel](../../why-networks-obey-it/the-kernel/README.md) says how alike a
model finds two inputs.

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from the notebook), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

## 1. The idea

There is a rule of thumb for training with large batches: if you make the
batch `k` times bigger, make the learning rate `k` times bigger too. It is
called the linear scaling rule. It works up to a point and then stops
working ([@goyal2017accurate], read in the paper).

For a model that is linear in its weights the rule comes out of one
identity. Take two batches of data and compare two ways of using them.

- **One big step:** work out the push from both batches at the current
  weights, and take one step.
- **Two small steps:** take a step on the first batch, then a step on the
  second from where that left you.

The first step moves the weights. So when the second batch is used, its
errors have shifted a little. That shift is the whole difference.

## 2. An example you can do by hand

One weight, starting at 0, `learning_rate = 0.1`, every feature 1. The push
of a batch is its label minus the weight.

| | batch one (label 1) | batch two (label 3) | batch three (label 5) |
|---|---|---|---|
| one by one | 0 to 0.1 | 0.1 to 0.39 | 0.39 to 0.851 |

**Two batches.** One big step goes to `0.1 × (1 + 3) = 0.4`. The small steps
end at 0.39. The gap is `0.01 = 0.1² × 1`: the second batch sees the push of
the first, which was 1.

**Three batches.** One big step goes to `0.1 × (1 + 3 + 5) = 0.9`. The small
steps end at 0.851. There are three pairs of batches. Batch two sees the
first push (1), batch three sees the first push (1) and the second push (3).
That is `0.01 × (1 + 1 + 3) = 0.05`. One more term goes through all three
batches: `0.1³ × 1 = 0.001`. And `0.9 − 0.05 + 0.001 = 0.851`.

![A schematic diagram in two panels drawn by the notebook from the numbers of the example. Top: with two batches, two purple arrows one after another end at 0.39 and one grey arrow for the big step ends at 0.40, a gap of 0.010. Bottom: with three batches, three purple arrows end at 0.851 and the grey arrow ends at 0.90, a gap of 0.049.](two-steps-by-hand.png)

*Diagram drawn by the section "Diagrams" of [`batch_size.ipynb`](batch_size.ipynb). Look at where the two rows end: the small steps fall a little short of the big one, and more so with three batches.*

## 3. The gap is within rate² of zero

**In plain words.** Two small steps and one big step are never further apart
than `learning_rate²`, times the squared size of the second batch's features,
times the size of the first push. The size of the features is their operator
norm (largest singular value).

```lean
theorem two_small_steps_are_within_the_step_size_squared_of_one_big_step
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_push :=
      adjoint first_predict (GET_RESIDUAL first_linear_predict first_labels weights)
    let second_push :=
      adjoint second_predict (GET_RESIDUAL second_linear_predict second_labels weights)
    let one_big_step := weights + learning_rate • (first_push + second_push)
    ‖two_steps - one_big_step‖
      ≤ learning_rate ^ 2 * ‖second_predict‖ ^ 2 * ‖first_push‖ := by
```

*Read aloud:* halve the rate and the most the two can differ falls to a
quarter.

**Why it is true.** By Section 7 the difference is exactly
`rate² × A₂† A₂ p₁`, where `A₂` is the second batch's features and `p₁` the
first push. Going through `A₂` stretches a vector by at most `‖A₂‖`, and
coming back through its transpose by at most `‖A₂‖` again.

![Two log-log panels of the measured gap against a bound, 2000 random problems, with a dashed line where they are equal. Left, the bound of the theorem: every dot lies under the line, many close to it. Right, the control with the first batch's norm: 609 orange crosses lie above the line.](gap-within-the-bound.png)

**Measured** (2000 problems, rates 0.001 to 0.5, one seed): the gap divided by
the bound was at most 0.9743, and 0.45 in the middle case. So on these small
batches the bound is not far off. It is reached: with a first batch that pushes
along the strongest direction of the second, the ratio was 1 to within
`8.7e-13` (200 problems). The control puts the first batch's norm in place of
the second's and was broken on 609 of the 2000 problems, by up to 13.7 times.

**Key takeaway.** The error of the rule has a ceiling, set by
the size of the second batch and the first push.

## 4. The linear scaling rule

**In plain words.** Average the push over a batch of size `batch_size`. Then
two steps at rate `learning_rate` are one step on both batches together, of
size `2 × batch_size`, at rate `2 × learning_rate`, minus a correction of
order `learning_rate²`.

```lean
theorem linear_scaling_rule
    (learning_rate : ℝ)
    (batch_size : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let averaged_rate := learning_rate / batch_size  -- the push is averaged over the batch
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels averaged_rate
        (TAKE_GRADIENT_STEP first_predict first_labels averaged_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let doubled_rate := 2 * learning_rate / (2 * batch_size)  -- twice the batch at twice the rate
    let combined_step :=
      weights + doubled_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    let correction :=
      averaged_rate ^ 2 •
        adjoint second_predict
          (second_predict (adjoint first_predict first_residual))
    two_steps = combined_step - correction := by
```

*Read aloud:* two small steps are the big step with twice the batch and twice
the rate, less what the second batch sees of the first step.

**Why it is true.** `2 × learning_rate / (2 × batch_size)` is
`learning_rate / batch_size`. So the big step uses the same rate on the
summed push, and the rest is Section 7. The rule is that cancellation. Note
that `batch_size` is only a number to divide by: the theorem does not ask
either batch to hold that many examples.

![Gap between two steps and one big step against the learning rate on log axes, median of 200 random problems. With the rate doubled along with the batch the gap rises with slope 2.00. With the rate left unchanged it rises with slope 1.00 and lies far above.](linear-scaling-gap.png)

**Measured** (200 random problems of 6 weights and 5 examples a batch, one
seed): the identity held to a relative `1.4e-11`. The gap without the
correction grew with slope 2.00 in the rate. The control, a big step whose
rate is **not** doubled, grew with slope 1.00. The gap as a share of the big
step grew in proportion to the rate, from `1.5e-05` at rate `1e-4` to
`1.5e-02` at rate 0.1 (slope 1.00, prediction H1 held). So the rule is good
while the rate is small and gets worse as the rate grows. Section 3 bounds the
absolute gap (**proved**). No theorem bounds that relative error.

**Key takeaway.** Scaling the rate with the batch removes the first-order
difference. What is left is second order.

## 5. Batches that share nothing

**In plain words.** If the model sees no input of one batch as like any input
of the other, two small steps equal one big step exactly.

```lean
theorem two_small_steps_equal_one_big_step_for_separate_batches
    (cross_kernel_zero : ∀ vector,
      second_predict (adjoint first_predict vector) = 0)
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let one_big_step :=
      weights + learning_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    two_steps = one_big_step := by
```

*Read aloud:* when the cross kernel is zero, order and grouping do not matter.

**Why it is true.** The correction of Section 7 is the cross kernel applied
to something. If the cross kernel is zero, the term is zero. Section 6 does
the same for three batches.

![Relative gap between two steps and one big step against the overlap between the batches on log axes. With shared features the gap rises in proportion to the overlap, slope 1.00. With nothing shared it stays at rounding level, at most 7.1e-16.](separate-batches-gap.png)

**Measured** (200 problems, batch one on weights 1 to 3 and batch two on
weights 4 to 6, rate 0.3, one seed): the relative gap was at most `7.1e-16`.
The control adds a share of batch one's features to batch two, and the gap
grew in proportion to that share (slope 1.00).

**Key takeaway.** Interference between batches is what they share.

## 6. Three batches that share nothing

**In plain words.** If no later batch sees an input of an earlier batch as
like any of its own, three steps in turn equal one step on all three. That is
three conditions, one for each pair.

```lean
theorem three_small_steps_equal_one_big_step_for_separate_batches
    (second_sees_nothing_of_the_first : ∀ vector,
      second_predict (adjoint first_predict vector) = 0)
    (third_sees_nothing_of_the_first : ∀ vector,
      third_predict (adjoint first_predict vector) = 0)
    (third_sees_nothing_of_the_second : ∀ vector,
      third_predict (adjoint second_predict vector) = 0)
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let third_linear_predict : LinearPredictor Weights ThirdOutputs :=
      third_predict
    let three_steps :=
      TAKE_GRADIENT_STEP third_predict third_labels learning_rate
        (TAKE_GRADIENT_STEP second_predict second_labels learning_rate
          (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights))
    let one_big_step :=
      weights + learning_rate •
        (adjoint first_predict (GET_RESIDUAL first_linear_predict first_labels weights)
          + adjoint second_predict
              (GET_RESIDUAL second_linear_predict second_labels weights)
          + adjoint third_predict
              (GET_RESIDUAL third_linear_predict third_labels weights))
    three_steps = one_big_step := by
```

*Read aloud:* when every pair of batches has a zero cross kernel, one at a
time is the same as all at once.

**Why it is true.** By Section 8 the difference is three pair terms and one
chain through all three. Each pair term is one of the cross kernels, and the
chain begins with one. All are zero.

![Relative gap between three steps and one big step against the overlap between two of the batches, log axes. Three lines, one for each pair that is made to share features, rise with slope 1.00; two of them lie almost on top of each other. With nothing shared the gap stays at rounding level, at most 4.2e-16.](three-separate-batches-gap.png)

**Measured** (200 problems, the three batches on weights 1 and 2, 3 and 4, 5
and 6, rate 0.3, one seed): the relative gap was at most `4.2e-16`. The three
controls each break one condition, by adding a share of an earlier batch's
features to a later one. Each gap grew in proportion to that share (slope
1.00 for all three), so each condition matters.

**Key takeaway.** With three batches it takes all three pairs sharing nothing.

## 7. Two small steps against one big step

**In plain words.** A step on the first batch and then a step on the second
is one step on both at once, minus `learning_rate²` times what the second
batch sees of the first step.

```lean
theorem two_small_steps_against_one_big_step
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let one_big_step :=
      weights + learning_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    let correction :=
      learning_rate ^ 2 •
        adjoint second_predict
          (second_predict (adjoint first_predict first_residual))  -- the first step moved the second batch's outputs
    two_steps = one_big_step - correction := by
```

*Read aloud:* one after the other equals all at once, minus a term that goes
through both batches.

**Why it is true.** The first step changes the second batch's errors by
`learning_rate` times the cross kernel (how alike the model finds the inputs
of the two batches) applied to the first errors. This is
`forgetting_goes_through_the_cross_kernel`, from the page on
[pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md).
The proof puts the shifted errors into the second step and collects terms. So
a step on one batch is also a small act of forgetting, or of learning, for
the other.

![The measured gap between two steps and one big step against the size of the correction in the formula, on log axes, for 200 random problems. The dots lie on the line where the two are equal. The crosses of the control, with the batches swapped in the formula, scatter widely around it.](two-steps-against-formula.png)

**Measured** (200 problems, rates 0.01 to 0.5, one seed): the run matched the
formula to a relative `2.0e-14`. The control swaps the batches in the
correction and leaves a median relative error of 0.067. So the order of the
batches is in the term.

**Key takeaway.** The whole difference is one term, and it needs the two
batches to have something in common.

## 8. Three batches: a term of order rate³

**In plain words.** Three steps one after another are one step on all three,
minus `learning_rate²` times three terms (one for each pair of batches), plus
`learning_rate³` times one term that passes through all three.

```lean
theorem three_small_steps_against_one_big_step_have_a_term_of_order_the_step_size_cubed
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let third_linear_predict : LinearPredictor Weights ThirdOutputs :=
      third_predict
    let three_steps :=
      TAKE_GRADIENT_STEP third_predict third_labels learning_rate
        (TAKE_GRADIENT_STEP second_predict second_labels learning_rate
          (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights))
    let first_push :=
      adjoint first_predict (GET_RESIDUAL first_linear_predict first_labels weights)
    let second_push :=
      adjoint second_predict (GET_RESIDUAL second_linear_predict second_labels weights)
    let third_push :=
      adjoint third_predict (GET_RESIDUAL third_linear_predict third_labels weights)
    let one_big_step :=
      weights + learning_rate • (first_push + second_push + third_push)
    let second_order :=
      learning_rate ^ 2 •
        (adjoint second_predict (second_predict first_push)
          + adjoint third_predict (third_predict first_push)
          + adjoint third_predict (third_predict second_push))  -- one term for each pair of batches
    let third_order :=
      learning_rate ^ 3 •
        adjoint third_predict (third_predict
          (adjoint second_predict (second_predict first_push)))  -- through all three batches
    three_steps = one_big_step - second_order + third_order := by
```

*Read aloud:* pairs take away, and the chain through all three gives a
little back.

**Why it is true.** A later push is computed after the earlier steps. The
third push is changed by the first step, by the second step, and by the part
of the second step that the first had itself changed. That last part carries
three factors of the rate. The proof expands the three steps.

![Size of what is left against the learning rate on log axes, median of 50 problems. The gap to one big step falls with slope 1.99. After the three pair terms are added back, what is left falls with slope 3.00. With one pair term left out it falls with slope 2.01.](three-batches-terms.png)

**Measured** (50 problems, rates 0.001 to 0.1, one seed): the identity held
to a relative `7.9e-14`. The gap had slope 1.99 in the rate, and with the
pair terms added back the rest had slope 3.00. The control, with the term of
batches two and three left out, stayed at slope 2.01. At rate 0.1 the cubed
term was 0.053 times the size of the pair terms (median).

**Key takeaway.** More batches add more pair terms and also higher powers of
the rate.

### Any number of batches, as one theorem

Write the term of a list of batches as the push of the first batch times the
rate, then, for each later batch in turn, minus the rate times that batch's view
of what came before.

```lean
theorem steps_on_any_number_of_batches_are_the_start_plus_one_term_for_every_list_of_batches
    (learning_rate : ℝ)
    (weights : Weights)
    (batch_count : ℕ) :
    let after_the_steps :=
      RUN_STEPS_ON_BATCHES predicts labels learning_rate weights batch_count
    let all_lists := (List.range batch_count).sublists
    let sum_of_terms :=
      (all_lists.map (GET_TERM_OF_BATCHES predicts labels learning_rate weights)).sum
    after_the_steps = weights + sum_of_terms := by
```

*Read aloud:* the weights after one step on each of `batch_count` batches are
the start plus one term for every increasing list of batches.

The lists of length one add up to the big step. The lists of length two are
one term of order `rate²` for each pair, with a minus sign, and a list of
length `k` is a term of order `rate^k` with the sign `(−1)^(k−1)`. With two and
three batches this is Sections 7 and 8 (**argued**: write out the lists). The batches may have
different sizes.

**Why it is true.** By induction on the number of batches. One more step adds
its own push, seen at the start, and minus the rate times its view of
everything the earlier steps did. That view is a sum over the lists so far,
and putting the new batch at the end of each gives the new lists.

```lean
theorem steps_on_any_number_of_separate_batches_equal_one_big_step
    (separate : ∀ earlier later : ℕ, earlier < later → ∀ vector,
      predicts later (adjoint (predicts earlier) vector) = 0)
    (learning_rate : ℝ)
    (weights : Weights)
    (batch_count : ℕ) :
    RUN_STEPS_ON_BATCHES predicts labels learning_rate weights batch_count
      = weights + learning_rate • ∑ batch ∈ Finset.range batch_count,
          GET_PUSH_OF_BATCH predicts labels weights batch := by
```

![Length of the sum of the terms of lists of one to five batches against the learning rate, log axes: five straight lines with slopes one to five.](terms-by-list-length.png)

*A linear model with 6 weights and five batches of 4 examples, one seed (**measured**). The
start plus all 31 terms matches the five steps to `3e-17` at rate 0.1, and the terms of lists of
length `k` have slope `k` on log axes, to three decimals.*

**Why it is true.** No batch sees what the earlier steps did, so each push equals its push at
the start.

**Key takeaway.** Batches that share nothing can be taken in turn or all at once.

*Read aloud:* if no batch sees anything of an earlier one, any number of small
steps are one big step (**proved**).

## 9. The ceiling on the rate

**In plain words.** Take one direction of the loss with some `strength`
(its curvature, or sharpness). If `learning_rate × strength` is above 2, each
step makes the error in that direction bigger. So the rate cannot be scaled
up with the batch for ever.

```lean
theorem step_too_large_grows_the_error
    {learning_rate strength : ℝ}
    (step_too_large : 2 < learning_rate * strength) :
    let factor_size := |1 - learning_rate * strength|
    1 < factor_size := by
```

*Read aloud:* past two over the strength, the factor on the error is larger than 1 in size.

**Why it is true.** One step multiplies the error by
`1 − learning_rate × strength`. Past 2 that factor is below −1: the error
changes sign and grows. The page
[The largest step](../../connection-to-how-training-works/the-largest-step/README.md)
has more.

![Error after 50 gradient steps against learning rate times strength, log vertical axis. Below 2 the error ends under its starting value, down to rounding level near 1. Above 2 it ends above the start and grows quickly.](step-too-large.png)

**Measured** (one quadratic direction, no chance in it): all 20 grid points
above 2 ended with a larger error than the start (at least 11 times), and all
39 points below 1.999 did not (control). Errors under `1e-16` are drawn at
`1e-16`.

**Key takeaway.** Scaling the rate with the batch must stop before
`rate × sharpness` reaches 2. How the sharpness of a batch-averaged loss
changes with the batch is not shown here.

## 10. Where does the rule stop on a small network?

No theorem here is about a network. So we trained one.

A 784-256-256-10 network with ReLU learned MNIST with plain SGD for 4 passes,
one seed, at batch sizes `B` = 32 to 8192. The rate was `base rate × B / 32`.
The rule **holds** at `B` if the final training loss is at most 1.2 times the
loss at `B = 32` of the same base rate. The **break batch** is the first `B`
where it does not.

| arm | break batch | rate there | predicted | result |
|---|---|---|---|---|
| base 0.05, scaled | 512 | 0.8 | between 256 and 4096 | held (H2a) |
| base 0.0125, scaled | 4096 | 1.6 | at least twice 512 | held (H2b) |
| rate fixed at 0.05 (control) | 64 | 0.05 | at most 128 | broke, as it should |

![Two panels against batch size from 32 to 8192, log axes. Left, final training loss: with base rate 0.05 scaled it is flat near 0.07 up to 256, 0.088 at 512 and then 2.30 from 1024; with base rate 0.0125 scaled it is near 0.22 up to 2048 and jumps at 4096; with the rate fixed it rises steadily from 0.07. Right, test error in percent, has the same shape.](training-loss-by-batch.png)

**Measured**, one seed. With base rate 0.05 the loss was 0.0712, 0.0739,
0.0709 and 0.0716 at `B` = 32 to 256 (test error 2.9%). At 512 it was 0.0877,
which is 1.23 times the start: it misses the threshold only narrowly. At 1024
it was 2.30 (test error 89%), which is no better than guessing. With base
rate 0.0125 the loss stayed between 0.19 and 0.25 up to `B = 2048` (rate
0.8), then 2.00 at 4096. With the rate fixed, the loss was already 0.131 at
`B = 64` and 2.26 at 8192.

Both scaled arms collapsed when the rate reached 1.6 (seen in the run, not
predicted). That fits a ceiling on the rate, as in Section 9 (**argued**: the
sharpness of this network was not measured).

**Key takeaway.** The rule bought a factor of 8 in batch size at the higher
base rate and 64 at the lower one, and then failed all at once.

## 11. How this meets the squiggly line

Batches meet through the cross kernel: how alike the model finds far-apart
inputs. A model that can draw a squigglier line has higher frequencies, and
may tie far-apart inputs less. An earlier version of this page claimed that
without a test. Here is one, for one family of features (hypothesis H3,
**held**).

The features were `cos(kx)` and `sin(kx)` for `k` up to `K`, scaled so that
every input has a feature vector of length 1. Batch one was 5 inputs in
[0, 1] and batch two 5 inputs in [π, π + 1].

![Size of the correction term against the highest frequency K from 1 to 64, log axes. For batches far apart it falls from 5.8 to 0.037. For the control, with the same inputs in both batches, it falls only from 5.9 to 2.3.](interference-by-frequency.png)

**Measured** (100 draws, one seed): from `K = 1` to `K = 64` the correction
between far-apart batches fell to 0.006 times its size. The control, with the
same inputs in both batches, fell only to 0.39 times. No theorem says this,
and it was not tried on a network.

**Key takeaway.** In this model, higher top frequency means far-apart batches
interfere less, so one by one and all at once agree more.

## 12. The noise of small batches

Batches picked by chance make the path of training jitter. The size of the
jitter is reported to go as learning rate over batch size
([@smith2018dont], read in the paper). The theorems above are about given batches, not about
chance.

We measured it for linear regression: 4 weights, 1000 noisy examples,
batches drawn with replacement, rates 0.005 to 0.02 and batch sizes 2 to 16
(hypothesis H4, **held**).

![Mean squared distance from the best weights against learning rate over batch size on log axes, 12 runs with four batch sizes. All points lie on one line of slope 1.](noise-rate-over-batch.png)

**Measured** (200 chains for each of 12 settings, one seed): the mean squared
distance from the least squares weights grew with slope 1.005 in `rate / B`.
Settings with the same `rate / B` agreed within 1.5%. The control: at the same
rate alone, the values differed by up to 8.2 times. This is one linear model
and small rates.

**Key takeaway.** In this stand-in, doubling the batch and the rate together
keeps the noise the same.

## 13. What to do with it

- When you double the batch, double the rate: the difference is then second
  order (**proved** for a model linear in its weights and two given batches).
- To know how far two small steps can be from one big one, work out
  `rate² × ‖A₂‖² × ‖p₁‖` (**proved** for a model linear in its weights). On
  random small batches the gap was 0.45 of it in the middle case
  (**measured**).
- Do not expect the rule to hold at any size. Raise the batch in steps and
  watch the loss (**measured**: our network broke between 256 and 1024 at
  base rate 0.05).
- If the loss collapses after scaling, suspect the rate itself and not only
  the batch (**measured**: both arms collapsed at rate 1.6; that the cause is
  sharpness is **argued**).
- If you cannot raise the rate any further, a smaller base rate leaves more
  room to grow the batch (**measured**: 2048 held at base 0.0125). It also
  trained less in the same 4 passes (loss 0.22 against 0.07).
- Do not raise the batch and keep the rate (**measured**: the loss rose at
  once; for two batches the gap is first order, **measured**).
- To keep the noise level, keep `rate / B` fixed (**measured** in linear
  regression).

## What is not shown

- **The size of all the terms together.** The formula for any number of
  batches (Section 8) is **proved**. A bound on the whole gap for more than two
  batches is not: the number of lists doubles with each batch, so adding their
  norms gives a bound that grows with that doubling, and a useful one needs a
  condition on how large the rate times the sharpness is.
- **The noise.** Nothing here models batches picked by chance. The theorems
  are about the push of given batches. Section 12 is a measurement.
- **A bound for the error as a share of the step.** Section 3 bounds the gap,
  not the gap divided by the step, which can be small. It is for two batches.
  No bound is proved for three or more.
- **Where the rule breaks.** **Open.** Section 10 is one network, one data set,
  one seed. No warm-up, momentum or normalisation was tried, and large-batch
  recipes use them ([@goyal2017accurate], read in the paper).
- **The sharpness of an averaged loss.** Section 9 is about one direction.
  How the sharpness changes with the batch is **open** here.
- **Deep networks.** In the theorems the features are fixed, so the kernel
  does not move. **Open.**

## Run it yourself

[`batch_size.ipynb`](batch_size.ipynb) has 25 checks and controls, and all 25
passed. It needs PyTorch, torchvision and the MNIST files that the page on
polarizers uses. On a laptop graphics card it took about 2 minutes.

```bash
python -m jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base book/fundamentals-batches-small-steps-and-budgets/batch-size/batch_size.ipynb
```

The results are saved in `batch_size_results.json`.

## Check yourself

1. One weight at 0, rate 0.2, features 1, labels 1 and 3. Where do two small
   steps end, and where does one big step end?
2. With rate 0.1 and three batches, how many terms of order `rate²` are there,
   and how many of order `rate³`?
3. A direction has strength 40. What is the largest rate that does not make
   its error grow?
4. You trained at batch 64 and rate 0.1. What does the rule give at batch 256?

**Answers.** (1) 0.2, then `0.2 + 0.2 × (3 − 0.2) = 0.76`. One big step:
`0.2 × 4 = 0.8`. The gap is `0.2² × 1 = 0.04`. (2) Three and one. (3)
`2 / 40 = 0.05`. (4) Rate 0.4. Check the loss: the rule is not proved for a
network.

## Key takeaways

- Two small steps equal one big step minus one term of order `rate²`
  (**proved**, linear in the weights).
- Double the batch and the rate: the first-order difference is gone
  (**proved**).
- Three batches add a term of order `rate³` (**proved**).
- Batches that share nothing do not interfere (**proved** for any number).
- The gap between two steps and one is at most `rate² × ‖A₂‖² × ‖p₁‖`
  (**proved**).
- On a small network the rule held to `B = 256`, missed narrowly at 512 and
  collapsed at 1024 (**measured**, one seed).

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Our contributions

No new results: the identity behind the linear scaling rule is elementary, and the page adds
Lean proofs and small measurements.

- **New measurement.** On MNIST with a small ReLU network, scaling the learning rate with the
  batch held up to 256 examples, missed narrowly at 512 and collapsed at 1024, from a base rate
  of 0.05 at batch 32 (one seed). **measured**.
- **New measurement.** For cosine and sine features, the correction term between two far-apart
  batches fell to 0.006 times its size as the top frequency rose from 1 to 64 (100 draws, one
  seed). **measured**.
- **New proof in Lean.** The difference between two gradient steps on two batches and one step
  on both, for a model linear in its weights; the proof checked by Lean
  (`two_small_steps_against_one_big_step`) was written for this book. **proved**.
- **New proof in Lean.** The same for any number of batches, one term for every increasing
  list of batches
  (`steps_on_any_number_of_batches_are_the_start_plus_one_term_for_every_list_of_batches`).
  **proved**.
- **Known.** Unrolling the steps of gradient descent on a linear model into a product of
  matrices.
- **Known.** The linear scaling rule and its breakdown at large batch (Goyal and others 2017).
- **Known.** Gradient noise set by learning rate over batch size (Smith and others 2018 [@smith2018dont]).

## Bibliography

- [@goyal2017accurate]
- [@smith2018dont]
