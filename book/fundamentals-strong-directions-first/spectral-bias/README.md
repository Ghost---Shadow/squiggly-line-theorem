# Spectral bias: strong directions first

**Proofs:** [`StoppingTime.lean`](StoppingTime.lean), [`TurningTwice.lean`](TurningTwice.lean), [`ReluStrengths.lean`](ReluStrengths.lean), [`Optimisers.lean`](Optimisers.lean), [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean), [`KernelSpectrum.lean`](../strong-directions-first/KernelSpectrum.lean).
**Experiments:** [`spectral_bias.ipynb`](spectral_bias.ipynb), with the predictions written before each run in [`PREDICTIONS-spectral-bias.md`](PREDICTIONS-spectral-bias.md) and four follow-up files ([1](PREDICTIONS-spectral-bias-followup.md), [2](PREDICTIONS-spectral-bias-followup2.md), [3](PREDICTIONS-spectral-bias-followup3.md), [4](PREDICTIONS-spectral-bias-followup-4.md)); [`turning_and_smoothness.ipynb`](turning_and_smoothness.ipynb) ([predictions](PREDICTIONS-spectral-bias-turning.md)) and [`grokking.ipynb`](grokking.ipynb) ([predictions](PREDICTIONS-spectral-bias-grokking.md)).
**In the repository:** the chapter [Strong directions first](../strong-directions-first/README.md) has the plain-English proof of the clock; this page is what follows from it.

> **Why it matters.** The speed of learning differs from pattern to pattern, and the squigglier patterns
> are not automatically the slow ones.
>
> **Where it fits.** The full page behind [Strong directions
> first](../strong-directions-first/README.md). [Bias and
> variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) then asks what the slow
> patterns cost on new data.

> A model does not learn everything at the same speed. For a model that is linear in its
> weights, gradient descent multiplies the error along each direction of the labels by
> `1 − learning_rate × strength` at every step. So each direction runs on its own clock, of
> about `1 / (learning_rate × strength)` steps, and strong directions are learned first.
>
> Three things that are usually told as separate stories follow from the clocks. Stopping
> early keeps a signal on a fast clock and skips noise on a slow one, with a bound on the
> error at new inputs. A weak direction shows nothing for about its clock and is then
> learned, which is the shape of grokking. And with three clocks the error at new inputs
> can go down, up and down again, and must when the three clocks are far enough apart and the
> late signal outweighs the noise. The same factor also reads off a schedule, the condition
> number, momentum and steps on part of the data. **Measured**: a small
> network reached 10% of the error of a low frequency 37 times sooner than of a high one
> (one seed), and in a least-squares model near the threshold the best stopping step had
> 9% of the error of training to the end (50 draws). Two predictions failed: a
> random-features model built with three groups of strengths did not end below its middle
> peak, and a late direction had 82% of its squared error left at step 100, not over 90%.
> A real grokking run on addition modulo 97 was not a long clock: the network frozen at its
> start reached 0% test accuracy and the trained one 100% (one seed).
> With momentum 0.9 the strong directions are no longer finished first: three strengths a
> hundred times apart got under 1% within 7 steps of each other.

**How to read this page.** Section 1 is the idea in one picture. Section 2 fixes the
notation, with the standard names beside the book's words, and the model as pseudocode.
Section 3 is an example you can do by hand. Sections 4 to 10 are nine theorems, the one with
the most other theorems under it first: early stopping, down-up-down, the late direction,
the two bounds on a clock, four changes to the step, three more about momentum, and the
Fourier case. Two further results sit beside Theorems 2 and 9: when the error must turn
twice, and why the smooth waves are strong in a layer of ReLU units. Section 11 is what
a network does, a real grokking run among it, and Section 12 is what to do with it.

**Prerequisites.** **You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md)
and [Strong directions first](../strong-directions-first/README.md). Section 8 meets the
page [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The chapter [Strong directions first](../strong-directions-first/README.md)
> proves the clock. This page asks what a practitioner sees because of it: when to stop,
> why a curve can sit still and then move, and why the test error can turn twice.

## 1. The idea in one picture

A network is reported to learn the smooth, slowly changing part of a function first and
the fine wiggles later ([@rahaman2019spectral], **recollected**). This is called spectral
bias. For a model that is linear in its weights it is one line of algebra.

Recall the kernel `K`. One step of gradient descent sends the error `r` to `r − η K r`,
where `η` is the learning rate. Pick a direction `u` of the labels that the kernel only
stretches: `K u = λ u`. Call `λ` the **strength** of that direction. Each step multiplies
the part of the error along `u` by `1 − η λ`. After `t` steps the share that is left is
`(1 − η λ)^t`. The directions do not talk to each other.

![The share of the error left against the training step on a log axis, for three rates. Each curve stays near one, then falls to zero around its own clock, marked by a dotted line at 2, 20 and 200 steps. The slowest curve is labelled not started at step 3 and learned near step 1 000.](clocks-diagram.png)

*Three directions with the rates 0.5, 0.05 and 0.005. Each curve is `(1 − rate)^t`, and the dotted line is its clock `1 / rate`: 2, 20 and 200 steps. When the first direction is learned the third has not started. Drawn from the formula.*

## 2. Setting and notation

| The book's word | Standard name | Symbol here | Meaning |
|---|---|---|---|
| direction | eigenvector of the kernel (Gram) matrix | `u` | a pattern of the labels that the kernel only stretches |
| strength | eigenvalue of the kernel | `λ` | how hard the model's features push along the direction |
| rate | step size times eigenvalue | `rate = η λ` | the share of the error removed per step |
| share left | residual along an eigenvector | `(1 − rate)^t` | the part of the error along the direction after `t` steps |
| clock | time constant | `1 / rate` | the number of steps a direction takes |
| stopping step | early stopping time, iteration as regulariser | `t` | where training is stopped |
| condition number | condition number | `κ = M / m` | the largest strength over the smallest |
| edge | edge of stability | `η λ = 2` | above it the error along the direction grows |
| error at new inputs | test error, risk | | the squared signal not yet fitted plus the squared noise fitted |

```python
def share_left(rate, step_count):                   # rate = learning_rate * strength
    return (1 - rate) ** step_count

def error_at_new_inputs(signal, noise, signal_rate, noise_rate, t):
    signal_left = signal * share_left(signal_rate, t)
    noise_fitted = noise * (1 - share_left(noise_rate, t))
    return signal_left ** 2 + noise_fitted ** 2

def half_time_is_between(rate):
    return 1 / (2 * rate), math.log(2) / rate

def three_clocks(t, a=1.0, b=0.5, c=0.1):            # signal, noise, late signal
    return share_left(a, t) ** 2 + (1 - share_left(b, t)) ** 2 + share_left(c, t) ** 2
```

## 3. An example you can do by hand

The learning rate is 1. The signal lies along a direction of strength 0.5, so its rate is
0.5. The noise lies along a direction of strength 0.001. Both have the amount 1.

- **After 10 steps.** The signal left is `0.5¹⁰ = 0.001`. The noise fitted is
  `1 − 0.999¹⁰ = 0.00996`, under the line `10 × 0.001 = 0.01`. The error at new inputs is
  `0.001² + 0.00996² = 0.0001`.
- **After 10 000 steps.** The signal left is zero to many digits. The noise fitted is
  `1 − 0.999¹⁰⁰⁰⁰ = 0.99995`. The error at new inputs is 1. Training to the end fitted all
  the noise, and stopping at step 10 fitted 1% of it.
- **The half-time of the noise.** Between `1 / (2 × 0.001) = 500` and
  `ln 2 / 0.001 = 693` steps. The true value is 693.
- **Three clocks.** Rates 1, 0.5 and 0.1, amounts 1. The error at new inputs is
  `1 + 0 + 1 = 2` at the start, `0 + 0.25 + 0.81 = 1.06` after one step,
  `0 + 0.879 + 0.430 = 1.31` after four steps, and `0 + 1 + 0.0002 = 1.0002` after forty.
  Down, up, down.

## 4. Theorem 1: stopping early keeps the signal and skips the noise

**In plain words.** Stop at a step where the noise's clock has hardly started:
`t × noise rate` is at most a small `budget`. Then at most the share `budget` of the noise
has been fitted. The signal that is left is at most `exp(−t × signal rate)` of what it
was. So the error at new inputs is at most
`signal² × exp(−t × signal rate)² + noise² × budget²`.

```lean
theorem stopping_early_keeps_the_signal_and_skips_the_noise
    {signal_rate noise_rate : ℝ}
    (signal_rate_nonneg : 0 ≤ signal_rate)
    (signal_rate_le_one : signal_rate ≤ 1)
    (noise_rate_nonneg : 0 ≤ noise_rate)
    (noise_rate_le_one : noise_rate ≤ 1)
    (signal noise : ℝ)
    {budget : ℝ}
    (step_count : ℕ)
    (stopped_before_the_noise_clock : step_count * noise_rate ≤ budget) :
    let signal_left := signal * GET_SHARE_LEFT signal_rate step_count
    let noise_fitted := noise * (1 - GET_SHARE_LEFT noise_rate step_count)
    let error_at_new_inputs := signal_left ^ 2 + noise_fitted ^ 2
    let bound :=
      signal ^ 2 * Real.exp (-(step_count * signal_rate)) ^ 2 + noise ^ 2 * budget ^ 2
    1 - GET_SHARE_LEFT noise_rate step_count ≤ budget ∧ error_at_new_inputs ≤ bound := by
```

**Why it is true.** The share left of any direction is between the line `1 − t × rate` and
the exponential `exp(−t × rate)` (Theorem 4). The line says the noise cannot be hurried.
The exponential says the signal runs out.

**What it means.** There is a window of stopping steps, from a few signal clocks to a
small part of a noise clock. The window is wide when the strengths are far apart, and it
closes when they are not: with a signal rate of 0.5 the number of steps with an error under
0.05 was 250, 23, 6, 0 and 0 for noise rates of 0.001, 0.01, 0.03, 0.1 and 0.3
(**measured**, H5 held; the theorem gives only the upper bound). This is the statement the note used to argue. It is the reason
the number of steps acts like a regulariser ([@yao2007early], **recollected**). What it
needs from the data is that the signal lies along strong directions; the noise is spread
over all directions (**proved** on the page
[Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)),
so most of it is on slow clocks (**argued**) and the part on fast clocks is fitted with the signal.

![Three panels. Left: against the stopping step on log axes, the squared signal left falls steeply, the squared noise fitted rises as a straight line and then levels off, and their sum has a sharp minimum near step 9 under the dashed proved bound. Middle: the best stopping step falls from 23 to 3 as the noise variance grows from 0.01 to 1. Right: the mean error at new inputs at the best step is about a tenth of the error at step 100 000, for each of four noise variances.](early-stopping-window.png)

***Measured** by the sections C4, P2 and P3 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Left: one signal direction of rate 0.5 and one noise direction of rate 0.001, by gradient descent. Blue: the squared signal left. Orange: the squared noise fitted. Purple: their sum, the error at new inputs. Green, dashed: the bound of Theorem 1 with `budget = t × noise rate`; the error is never above it. Middle and right: 40 labels, 60 features, strengths falling as `1 / k²`, the signal in the 3 strongest directions, 50 draws of the noise. Middle: the median best stopping step for four noise variances: 23, 15, 9 and 3. Right: the mean error at the best step (purple) and at step 100 000 (grey).*

**Rests on** `the_share_left_is_between_a_line_and_an_exponential` (Theorem 4) and `the_share_left_is_nonnegative`.

> **Key takeaway.** Stop while the noise's clock has hardly started: the noise fitted is at most `t × noise rate`.

## 5. Theorem 2: the error at new inputs can go down, up and down again

**In plain words.** Take three directions: a signal on a fast clock, noise on a middle
clock, and a second part of the signal on a slow clock. The error at new inputs falls
while the first signal is learned, rises while the noise is fitted, and falls again when
the late signal is learned.

```lean
theorem test_error_can_go_down_up_and_down_again_over_training_time :
    let test_error := GET_TEST_ERROR_WITH_THREE_CLOCKS 1 (1 / 2) (1 / 10)
    test_error 1 < test_error 0
      ∧ test_error 1 < test_error 4
      ∧ test_error 40 < test_error 4 := by
```

**Why it is true.** The proof computes the error at steps 0, 1, 4 and 40 for the rates 1,
1/2 and 1/10: it is 2, 1.06, 1.31 and 1.0002.

**What it means.** This is double descent over training time, also called epoch-wise
double descent ([@nakkiran2020double], **recollected**). In this model it needs nothing but
clocks of three lengths, which is the explanation given for linear models and two-layer
networks by [@heckel2021early] (**recollected**). The theorem is one example with numbers,
so it shows the shape can happen. It does not say when it must.

![Two panels of the error at new inputs against the training step on a log axis. Left: the three clocks of the theorem: 2 at the start, 1.06 after one step, 1.31 after four and 1.0002 after forty, with the four proved points marked. Right: a random-features model with three groups of strengths: the mean error falls to 3.7 at step 1, rises to 7.9 near step 146, dips a little, and then rises to 9.9.](down-up-down.png)

***Measured** by the sections C7 and P4 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Left: gradient descent on three directions with the rates 1, 1/2 and 1/10 (purple), and the four values that Theorem 2 proves (orange); they agree to 4e-16. Right: the model of the prediction P4, 40 directions in three groups of strengths with noise in all of them, the mean of 50 draws. It goes down, up, a little down and then up for good, and ends 26% above its middle peak. The prediction was that it ends at least 5% below it (green, dashed): **failed**.*

**Rests on** no other theorem of the repository: it is arithmetic on four steps.

> **Key takeaway.** Three clocks of different lengths are enough for the error to turn twice.

### When the error must turn twice

**In plain words.** Theorem 2 is one set of numbers. Here is a condition. Take two small
numbers, `leftover` (the share of a direction not yet learned) and `started` (how far a slow
clock has run). Suppose each clock is so much slower than the one before it that
`rate of the next × (log (1 / leftover) + 1) ≤ started × rate of the one before`. Then there
are a first moment at which the signal is learned and the noise has hardly started, and a
second at which the noise is fitted and the late signal has hardly started. If the three
amounts satisfy three inequalities, the error at new inputs falls to the first moment, rises to
the second and falls again (**proved**). For small `leftover` and `started` the inequalities
say: the squared noise is well above `signal² × leftover²` and `late² × 2 × started`, and the
squared late signal is well above `noise² × 2 × leftover`.

```lean
theorem the_error_turns_twice_when_the_clocks_are_far_apart
    {signal noise late signal_rate noise_rate late_rate leftover started : ℝ}
    (signal_rate_pos : 0 < signal_rate) (signal_rate_le_one : signal_rate ≤ 1)
    (noise_rate_pos : 0 < noise_rate) (noise_rate_le_one : noise_rate ≤ 1)
    (late_rate_pos : 0 < late_rate) (late_rate_le_one : late_rate ≤ 1)
    (leftover_pos : 0 < leftover) (leftover_le_one : leftover ≤ 1)
    (started_nonneg : 0 ≤ started) (started_le_one : started ≤ 1)
    (noise_clock_is_much_slower :
      noise_rate * (Real.log (1 / leftover) + 1) ≤ started * signal_rate)
    (late_clock_is_much_slower :
      late_rate * (Real.log (1 / leftover) + 1) ≤ started * noise_rate)
    (the_first_fall : noise ^ 2 * started ^ 2 < signal ^ 2 * (1 - leftover ^ 2))
    (the_rise : signal ^ 2 * leftover ^ 2 + noise ^ 2 * started ^ 2 + late ^ 2
      < noise ^ 2 * (1 - leftover) ^ 2 + late ^ 2 * (1 - started) ^ 2)
    (the_second_fall :
      noise ^ 2 < noise ^ 2 * (1 - leftover) ^ 2 + late ^ 2 * (1 - started) ^ 2) :
    let test_error :=
      GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate late_rate
    ∃ first_step second_step third_step : ℕ,
      first_step < second_step ∧ second_step < third_step
        ∧ test_error first_step < test_error 0
        ∧ test_error first_step < test_error second_step
        ∧ test_error third_step < test_error second_step := by
```

*Read aloud:* "if the clocks are far apart and the three inequalities hold, there are three
steps in order at which the error at new inputs has fallen, risen and fallen again."

**Why it is true.** At the first moment at most `leftover` of the signal is left and at most
`started` of the noise is fitted, so the error is at most
`signal² leftover² + noise² started² + late²`. At the second it is at least
`noise² (1 − leftover)² + late² (1 − started)²`. After very many steps it is the squared
noise. Three inequalities between these bounds give the three turns. The checkpoints are
`log (1 / leftover)` divided by the rate, rounded up
(`the_error_turns_twice_when_the_checkpoints_see_the_three_clocks`).

![The error at new inputs against the training step on a log axis for the rates 1, 1/50 and 1/2000 and three amounts of one. It starts at 2, falls to near 1, rises to near 2 and falls towards the dashed line at 1, the squared noise, with the start and the two checkpoints marked.](turns-twice.png)

*Drawn from the formula by [`turning_and_smoothness.ipynb`](turning_and_smoothness.ipynb):
rates 1, 1/50 and 1/2000, all amounts 1, `leftover = started = 0.1`.*

The condition is sufficient and not necessary. Of 20 000 random settings, 177 satisfied it and
every one of them turned twice; of the first 4 000 (only those were searched), 3 971 settings that did not satisfy it, 2 252 turned twice as
well (**measured**). The rates 1, 1/2 and 1/10 of Theorem 2 are closer together than it asks.

> **Key takeaway.** Clocks far apart and a late signal that outweighs the noise fitted beside it
> make the error turn twice.

## 6. Theorem 3: a weak direction is learned late

**In plain words.** Half of a direction takes between `1 / (2 × rate)` and `ln 2 / rate`
steps. And while a strong direction is being learned, a weak one has hardly moved: at any
step where the strong clock reads at most `c`, at least `1 − c × weak rate / strong rate`
of the weak direction's error is still there.

```lean
theorem while_the_strong_direction_is_learned_the_weak_one_has_hardly_moved
    {strong_rate weak_rate : ℝ}
    (strong_rate_pos : 0 < strong_rate)
    (weak_rate_nonneg : 0 ≤ weak_rate)
    (weak_rate_le_one : weak_rate ≤ 1)
    {clock_reading : ℝ}
    (step_count : ℕ)
    (strong_clock_reads_at_most : step_count * strong_rate ≤ clock_reading) :
    let weak_share_left := GET_SHARE_LEFT weak_rate step_count
    let ratio_of_strengths := weak_rate / strong_rate
    1 - clock_reading * ratio_of_strengths ≤ weak_share_left := by
```

```lean
theorem half_of_a_direction_takes_between_two_clock_readings
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let share_left := GET_SHARE_LEFT rate step_count
    (share_left ≤ 1 / 2 → 1 / 2 ≤ step_count * rate)
      ∧ (Real.log 2 ≤ step_count * rate → share_left ≤ 1 / 2) := by
```

**Why it is true.** Both come from the two bounds of Theorem 4. The line gives the "not
before", and the exponential gives the "by then".

**What it means.** Suppose the training labels are carried mostly by strong directions,
and what matters at new inputs is carried by a weak one. Then the training loss falls at
once, and the error at new inputs sits still for about `1 / (weak rate)` steps and then
falls (**argued** from the two clocks; the losses are **measured** below, one run). On a log axis of steps that looks sudden. This is the shape of grokking
([@power2022grokking], **recollected**) in a model with a fixed kernel (**proved** for the
two clocks; that a real grokking run is this and not a change of the features is
**open**).

![Two panels. Left: the measured number of steps to learn half of a direction against its rate on log axes, eight points between the lines one over twice the rate and log two over the rate plus one. Right: the share of a weak direction left against the reading of the strong clock, for strength ratios 10, 100 and 1 000; each curve stays above its dotted floor.](half-time-of-a-direction.png)

***Measured** by the sections C5 and C6 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Left: the first step at which the share left is at most a half, for eight rates from 0.001 to 0.5 (blue): 693, 285, 118, 48, 20, 8, 4 and 1 steps. Green, dashed: `1 / (2 × rate)`. Green: `ln 2 / rate`, and dotted the same plus one, because a step count is a whole number. Right: the share of the weak direction left while the strong clock reads up to 5, for three ratios of the strengths, each above its floor `1 − 5 × weak rate / strong rate` (dotted).*

![The training loss and the error at new inputs against the training step on a log axis, each as a share of its start. The training loss falls to 5 percent in one step. The error at new inputs is still at 82 percent at step 100 and falls below 10 percent near step 1 150.](late-learning.png)

***Measured** by the section P5 of [`spectral_bias.ipynb`](spectral_bias.ipynb), one run. A least-squares model with a strong group of 10 directions (strength 1) that carries 95% of the energy of the training labels and one weak direction (strength 0.001) that carries what matters at new inputs. Blue: the training loss. Purple: the squared error at new inputs. The training loss is under 10% of its start after one step. The error at new inputs is under 10% from step 1 151. At step 100 it is at 81.9%; the prediction said above 90% and **failed**, because it was written for the error and the measurement is its square (`0.905² = 0.819`).*

**Rests on** Theorem 4, for both statements.

> **Key takeaway.** A weak direction shows little for about its clock and is then learned.

## 7. Theorem 4: the share left is between a line and an exponential

**In plain words.** For a rate between zero and one, the share of the error left after `t`
steps is at least `1 − t × rate` and at most `exp(−t × rate)`. A stronger direction has
less left at every step. A direction of strength zero keeps all of its error for ever.

```lean
theorem the_share_left_is_between_a_line_and_an_exponential
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let share_left := GET_SHARE_LEFT rate step_count
    let line := 1 - step_count * rate
    let exponential := Real.exp (-(step_count * rate))
    line ≤ share_left ∧ share_left ≤ exponential := by
```

For a kernel and its directions the same is `spectral_bias`, and the two facts beside it:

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

```lean
theorem direction_of_zero_strength_is_never_learned
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    {direction : Outputs}
    (kernel_kills_direction : predict (adjoint predict direction) = 0)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights
    let start_error   := inner ℝ direction
      (GET_RESIDUAL linear_predict labels start_weights)
    let trained_error := inner ℝ direction
      (GET_RESIDUAL linear_predict labels trained_weights)
    trained_error = start_error := by
```

![The size of the error along three directions against the training step on a log axis. The direction of strength 1 is learned at once, the one of strength 0.01 falls over a few hundred steps, and the one of strength zero stays at one for all 1 000 steps, with momentum (dotted) and without.](zero-strength-never-learned.png)

***Measured** by the section Z1 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Over 1 000 steps the error along the direction of strength zero moved by at most 3e-16, with momentum 0 and 0.9 (dotted). The control, strength 0.01, is learned.*

That one step multiplies the error along a direction by `1 − rate`, and `t` steps by its
power, is `one_step_shrinks_one_direction` and `each_direction_runs_on_its_own_clock`
(**proved**).

**Why it is true.** The line is Bernoulli's inequality. The exponential: `1 − rate` is at
most `exp(−rate)`, and both sides are raised to the power `t`.

**What it means.** The exponential says every direction with some strength is learned in
the end. The line says it cannot be hurried: until `t` is near `1 / rate` almost all of
the error is still there. In this model a plateau of the loss can be a gap between two clocks
and not the end of learning (**argued**; a direction of strength zero also gives a plateau,
and that one never ends).

![Two panels. Left: the measured share left against the step for six rates on a log axis, markers on straight formula lines, steeper for larger rates. Right: for the rate 0.01 the measured share left lies in the shaded gap between the line one minus step times rate, which reaches zero at step 100, and the exponential.](share-left-between-two-bounds.png)

***Measured** by the sections C1 to C3 of [`spectral_bias.ipynb`](spectral_bias.ipynb), gradient descent on a least-squares model with 40 labels and 60 features. Left: the share of the error left along six directions of the kernel (markers), on `(1 − rate)^t` (lines); the largest relative gap is 1e-10. Right: the rate 0.01. Blue: measured. Green, dashed: the line `1 − t × rate`. Green, wide: `exp(−t × rate)`. The measured share is between the two at every step, and a direction of strength zero keeps all of its error.*

**Rests on** no other theorem (the bounds use Mathlib only); `strong_directions_first` rests on `larger_rate_leaves_a_smaller_share`, and the zero-strength statement on `each_direction_runs_on_its_own_clock`.

> **Key takeaway.** The share left is squeezed between `1 − t × rate` and `exp(−t × rate)`.

## 8. Theorem 5: the same factor under four changes to the step

**In plain words.** Everything above comes from the factor `1 − η λ`. Four common changes
to the step can be read off the same factor.

**A schedule.** If the learning rate changes from step to step, what is left of the error
is the product of the factors. While every `η_t λ` is between zero and two the error never
grows, and a step that is too large for a direction makes its error grow. Warmup starts
with small steps. In a fixed kernel this does not move the edge: with a final rate of 2.1 the
error grew with and without a 20-step warmup, to 6e7 and 4e16 times its start after 400 steps
(**measured**, H7 held). That warmup protects a network whose strongest directions weaken
during training is **argued**.

```lean
theorem schedule_multiplies_its_factors
    (learning_rates : LearningRatePerStep)
    (strength : ℝ)
    (step_count : ℕ)
    (error : ℝ) :
    let remaining_error :=
      RUN_SCHEDULE learning_rates strength step_count error
    let factors := ∏ step ∈ Finset.range step_count,
      (1 - learning_rates step * strength)  -- each step shrinks the error by one factor
    remaining_error = factors * error := by
```

**The condition number.** With strengths between `m` and `M`, the step `2 / (m + M)`
shrinks every direction by at least `(M − m) / (M + m)` per step and the weakest by
exactly that. With `κ = M / m` the factor is `(κ − 1) / (κ + 1)`: the more uneven the
strengths, the slower the step `2 / (m + M)`. No other constant step does better: that is the
next theorem (**proved**). On a grid of 4 001 steps for strengths from 1 to 100 the best was
0.019800, against `2 / 101 = 0.019802` (**measured**, H8 held).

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

### No constant learning rate beats the gap over the sum

**In plain words.** Take only the weakest and the strongest direction, of strengths `m` and
`M`. Whatever the learning rate, one of the two keeps at least `(M − m) / (M + m)` of its
error at each step, and the rate `2 / (M + m)` reaches that. This is the classical best rate
of gradient descent on a quadratic; `M / m` is the condition number.

```lean
theorem no_learning_rate_shrinks_the_weakest_and_the_strongest_direction_faster_than_the_gap_over_the_sum
    {weakest strongest : ℝ}
    (weakest_pos : 0 < weakest)
    (weakest_le_strongest : weakest ≤ strongest)
    (learning_rate : ℝ) :
    let best_factor := (strongest - weakest) / (strongest + weakest)
    let get_worst_factor := fun (a_learning_rate : ℝ) =>
      max |1 - a_learning_rate * weakest| |1 - a_learning_rate * strongest|
    best_factor ≤ get_worst_factor learning_rate
      ∧ get_worst_factor (2 / (strongest + weakest)) = best_factor := by
```

*Read aloud:* "For every learning rate, the larger of the two factors in size is at least the
gap of the strengths over their sum, and at the rate two over the sum it equals it."

**Why it is true.** For both factors to be smaller in size, the weakest would need
`η (M + m) > 2` and the strongest `η (M + m) < 2`. At `η = 2 / (M + m)` the two factors are
the same number with opposite signs.

![Two panels. Left: the worse of the two error factors per step against the learning rate times the strongest strength, for strengths 1 and 2, 1 and 10, and 1 and 100. Each curve falls, touches its dotted level line at one point and rises. Right: on log axes, the steps to 1 percent error against the condition number: at the best constant rate 5, 23, 231 and 2 303 on the formula crosses, and with momentum 4, 12, 45 and 164.](best-constant-rate.png)

***Measured** by the sections R1, H11 and H12 of [`spectral_bias.ipynb`](spectral_bias.ipynb), two directions. Left: on 1 001 rates each, no worse factor is under its line, and at `2 / (M + m)` it is on it to 3e-16. Right: the steps until both errors are at most 1%, at the best rate: 5, 23, 231 and 2 303 for `κ` = 2, 10, 100 and 1 000, as `ln 100 / ln(1 / line)` rounded up (H11 held). Control, momentum: 4, 12, 45 and 164 (H12 held), and its factor over 100 steps at `κ` = 10 is 0.69 under a line of 0.82.*

The line binds plain steps with one constant rate only: momentum beats it, because it swings
and every swinging direction then loses its energy at `β` a step (Theorem 8).

**Rests on** no other theorem of the repository, only on Mathlib.

> **Key takeaway.** With one constant rate and no momentum, the condition number alone decides the speed.

**Momentum.** With momentum `β`, an error that flips sign every step keeps its size at
`η λ = 2 (1 + β)` (**proved**). That is one orbit at the boundary. What happens on each
side of it is Theorems 6 to 8, in Section 9.

```lean
theorem momentum_moves_the_edge_of_stability
    {learning_rate momentum strength : ℝ}
    (at_edge : learning_rate * strength = 2 * (1 + momentum))
    (amplitude : ℝ) :
    let flipping_state : MomentumState := (amplitude, -amplitude)
    let next_state :=
      TAKE_MOMENTUM_STEP learning_rate momentum strength flipping_state
    let flipped_state : MomentumState := (-amplitude, amplitude)
    next_state = flipped_state := by
```

**Steps on part of the data.** The average of one step by each of several clients,
weighted by their shares of the data, is one step on all the data. With one example per
client this is stochastic gradient descent in the mean.

```lean
theorem average_of_steps_is_a_step_on_the_average
    {shares : Parts → ℝ}
    (shares_sum_to_one : ∑ k, shares k = 1)
    (learning_rate : ℝ)
    (weights : Weights)
    (gradients : Parts → Weights) :
    let averaged_step : Weights :=
      ∑ k, shares k • (weights - learning_rate • gradients k)
    let step_on_average : Weights :=
      weights - learning_rate • ∑ k, shares k • gradients k
    averaged_step = step_on_average := by
```

The other statements of [`Optimisers.lean`](Optimisers.lean) are
`schedule_never_grows_the_error_below_the_edge`, `step_too_large_grows_the_error`,
`weakest_direction_shrinks_by_exactly_that_factor`,
`flipping_error_at_the_momentum_edge_keeps_its_size` and
`step_on_a_random_example_is_the_full_step_on_average` (all **proved**).

![Two parts. Left: the size of the error along a direction under a changing learning rate, measured markers on the product of the factors, falling by fourteen orders of magnitude in 70 steps, and a second run with a step above the edge that grows steadily. Right: three small panels for momentum 0, 0.5 and 0.9: a sign-flipping error shrinks just below the edge, keeps its size at the edge, and grows just above it.](schedule-and-edge.png)

***Measured** by the sections C8 and C10 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Left: a learning rate that changes at every step. Blue: the error along one direction. Green: the product of the factors `1 − η_t λ`, to 2e-15. Orange: a constant step with `η λ = 2.1`, which grows by 1.1 per step. Right: momentum 0, 0.5 and 0.9, where the edge `2 (1 + β)` is 2, 3 and 3.8. Grey: at the edge the sign-flipping error keeps its size, to 2e-13. Blue: at 0.99 of the edge it shrinks. Orange: at 1.01 of the edge it grows.*

![The error factor per step against the condition number on a log axis. The measured factor of the weakest direction lies on the curve kappa minus one over kappa plus one, rising from a third at 2 towards one at 1 000, and the factors of the other directions lie under it.](condition-number-sets-the-speed.png)

***Measured** by the section C9 of [`spectral_bias.ipynb`](spectral_bias.ipynb). The step `2 / (m + M)` on kernels with condition numbers from 2 to 1 000. Blue: the factor by which the weakest direction shrinks per step, on `(κ − 1) / (κ + 1)` (green), to 3e-15. Grey: the other directions, none above it. At a condition number of 100 the weakest direction keeps 98% of its error per step.*

![Two panels. Left: the weights after averaging one step by each of five clients against the weights after one full step, all on the line of equality. Right: a histogram of how one weight moves in a step on each single example, spread from minus 0.06 to 0.08, with their mean and the full step marked at the same place.](average-of-steps.png)

***Measured** by the section C11 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Left: every weight after the average of five clients' steps, weighted by their shares of the data, against the same weight after one step on all the data; the largest gap is 2e-16. Right: the move of one weight in a step on each single example (grey). Their mean (blue) is the full step (orange, dashed), to 4e-16. A single example can move the weight the other way.*

**Rests on** no other theorem of the repository (each of the four is proved from its definitions and Mathlib).

> **Key takeaway.** Schedules, the condition number, momentum and averaged steps are all read off the factor of one step.

## 9. Theorems 6 to 8: momentum, and which directions are learned first

Heavy ball keeps a share `β` of the last move. Along one direction a step sends the error
`(now, before)` to `(turn × now − β × before, now)`, with `turn = 1 + β − rate`. The page
[The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md#theorem-6-over-the-momentum-edge-a-flipping-error-grows)
reads the same three theorems for one direction. Here the question is the order in which
many directions are learned.

### Theorem 6: over the momentum edge one direction grows alone

**In plain words.** If a direction's rate is over `2 (1 + β)`, there is a state along it
that every step multiplies by one number below `−1`. The other directions do not notice.

```lean
theorem over_the_momentum_edge_a_flipping_error_grows_by_the_same_factor_at_every_step
    {learning_rate momentum strength : ℝ}
    (the_momentum_is_not_negative : 0 ≤ momentum)
    (over_the_edge : 2 * (1 + momentum) < learning_rate * strength)
    (amplitude : ℝ) :
    let turn := 1 + momentum - learning_rate * strength
    let factor := (turn - Real.sqrt (turn ^ 2 - 4 * momentum)) / 2
    let state : MomentumState := (factor * amplitude, amplitude)
    factor < -1
      ∧ TAKE_MOMENTUM_STEP learning_rate momentum strength state
          = (factor * (factor * amplitude), factor * amplitude) := by
```

*Read aloud:* "If the momentum is not negative and the rate is over twice one plus the
momentum, the lower root of `z² = turn × z − momentum` is below `−1`, and a step multiplies
both entries of the state `(factor × a, a)` by it."

**Why it is true.** A state that one step only rescales by `z` needs `z² = turn × z − β`.
Over the edge this quadratic is negative at `z = −1`, so one root lies to the left of it.

![Three panels, for momentum 0, 0.5 and 0.9, of the size of the error along four directions against the step on a log axis. In each the one direction over the edge rises along a straight line with the slope of its factor, while the directions of rate 0.1, 0.01 and 0.001 stay level or fall.](momentum-one-direction-over-the-edge.png)

***Measured** by the section M1 of [`spectral_bias.ipynb`](spectral_bias.ipynb). One direction at 1.1 times its edge and three under it, heavy ball on the weights. From the state of the theorem the error is `factor^step` times its start to 2e-14, with factors −1.20, −1.46 and −1.77. From rest (drawn) it soon takes the same slope. The control was predicted as "at 0.9 times the edge no run from rest is ever larger than its start" and **failed**: the largest size was 2.8, because an error with momentum can overshoot before it dies. The corrected control, predicted in a second file, held: over steps 100 to 200 the size is at most 0.016.*

**Rests on** no other theorem of the repository, only on Mathlib.

> **Key takeaway.** Too large a learning rate breaks the strongest direction first, while the weak ones carry on.

### Theorem 7: under the edge no real factor reaches one

**In plain words.** Under the edge, with a momentum below 1, a real number that a state can
be multiplied by at every step is strictly between `−1` and `1`.

```lean
theorem under_the_momentum_edge_every_real_growth_factor_is_between_minus_one_and_one
    {learning_rate momentum strength factor : ℝ}
    (the_momentum_is_under_one : momentum < 1)
    (the_step_is_positive : 0 < learning_rate * strength)
    (under_the_edge : learning_rate * strength < 2 * (1 + momentum))
    (the_factor_is_a_root :
      factor ^ 2 = (1 + momentum - learning_rate * strength) * factor - momentum) :
    -1 < factor ∧ factor < 1 := by
```

*Read aloud:* "If the momentum is under one, the rate is positive and under twice one plus
the momentum, and `z` solves `z² = turn × z − momentum`, then `z` lies strictly between
`−1` and `1`."

**Why it is true.** Put `z ≤ −1` or `z ≥ 1` into the quadratic: with these rates the two
sides cannot be equal.

**What it does not say.** When the error swings (`turn² < 4 β`) there is no real factor and
this theorem says nothing; Theorem 8 is for that case.

![The error factor per step against the strength of the direction on a log axis, for momentum 0, 0.5 and 0.9. Every curve is under one. Without momentum the factor falls as the strength grows, to zero at strength 1. With momentum the curve falls and then lies flat at the square root of the momentum: 0.71 for 0.5 and 0.95 for 0.9.](momentum-factor-by-strength.png)

***Measured** by the section M2 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Markers: the factor measured from the recursion at 65 strengths where the factors are real; they are the root of larger size to 5e-15, and the largest is 0.999. Lines: that root, and `√β` where the error swings. Control: at 1.1 times the edge the lower root is −1.77. With momentum 0.9 every strength above about 0.0027 has the same factor.*

**Rests on** no other theorem of the repository, only on Mathlib.

That every state along such a direction tends to zero is **proved** (`under_the_momentum_edge_every_state_tends_to_zero`, on the page [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md#also-proved-under-the-momentum-edge-every-state-dies-and-the-two-swapped-points)).

> **Key takeaway.** Under the edge every direction dies, and with momentum many of them die at the same speed.

### Theorem 8: a step multiplies an energy by the momentum

**In plain words.** Take `energy = now² − turn × now × before + β × before²`. One step
multiplies it by exactly `β`, whatever the strength of the direction. When the error swings
the energy is positive.

```lean
theorem a_step_with_momentum_multiplies_the_energy_by_the_momentum
    (learning_rate momentum strength : ℝ) (state : MomentumState) :
    let turn := 1 + momentum - learning_rate * strength
    let get_energy := fun (a_state : MomentumState) =>
      a_state.1 ^ 2 - turn * a_state.1 * a_state.2 + momentum * a_state.2 ^ 2
    get_energy (TAKE_MOMENTUM_STEP learning_rate momentum strength state)
        = momentum * get_energy state
      ∧ 4 * momentum * get_energy state
          = (2 * momentum * state.2 - turn * state.1) ^ 2
            + (4 * momentum - turn ^ 2) * state.1 ^ 2 := by
```

*Read aloud:* "For every rate, momentum and state the energy after a step is the momentum
times the energy before, and four times the momentum times the energy is a square plus
`(4 × momentum − turn²) × now²`."

**Why it is true.** Both are identities: multiply out.

**What it means for the order.** The strength of a direction is not in the factor `β`. So
every swinging direction loses its energy at one speed, and the size of its error at `√β`
a step. The equalities are **proved**; this reading of them is **argued** (one line) and
**measured** below. Momentum therefore does not keep the clocks of Section 1. A weak
direction is sped up, by about `1 / (1 − β)`, and a strong one can be slowed down.

![Two panels against the step, both log axes in the share of the start. Left: the energy along directions of strength 1, 0.1, 0.01 and 0.001 lies on one straight line, 0.9 to the power of the step. Right: without the cross term the same four runs wiggle and do not follow the line.](momentum-energy-by-direction.png)

***Measured** by the section M3 of [`spectral_bias.ipynb`](spectral_bias.ipynb), momentum 0.9. The first check, a step-to-step ratio of `β` to a relative gap of 1e-6, **failed** at 7e-6: the energy falls to 1e-9 of its start and runs into rounding. The corrected check, predicted in a third file, held: `energy after − β × energy before` is at most 2e-13 of the starting energy. Control: without the cross term the ratio is off by up to 4.7.*

![Three panels, for momentum 0, 0.5 and 0.9, of the size of the error along four directions against the training step on log axes. Without momentum the four curves fall one after another, strongest first. With momentum 0.9 the directions of strength 1, 0.1 and 0.01 swing and fall together, and only the direction of strength 0.001 comes later.](momentum-which-first.png)

***Measured** by the sections H1 to H4 of [`spectral_bias.ipynb`](spectral_bias.ipynb), one model, four directions, learning rate 1. With momentum 0.9 the errors of strength 1, 0.1 and 0.01 each shrink by 0.9487 = `√0.9` a step (H1 held). They still reach half of their start in order, at steps 1, 3 and 13, and the weak one at step 73 (H2 held). The last step above 1% is 87, 80 and 84: the order is gone (H3 held); without momentum it is 0, 43 and 458. The weak direction reaches half 9.5 times sooner than without momentum (693 against 73, H4 held).*

**Rests on** no other theorem of the repository, only on Mathlib.

> **Key takeaway.** With momentum, "strong first" holds for the first big drop, not for when a direction is finished.

## 10. Theorem 9: in the Fourier model the strength of a frequency is its allowed size squared

**In plain words.** Take inputs evenly spaced over one period and a model whose features
are waves, the wave of frequency `k` with a coefficient of size `a_k`. Then the sampled
wave of frequency `m` is a direction that the kernel only stretches, and its strength is
`N / 2 × a_m²`. If high frequencies are given small sizes, the smooth part is learned
first and the squiggles last.

```lean
theorem fourier_spectral_bias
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
    (frequency_le_count : frequency ≤ frequency_count)
    (labels : EuclideanSpace ℝ (Fin input_count))
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ) :
    let input_at := fun index : ℕ => 2 * PI * index / input_count
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let linear_predict :
        LinearPredictor Weights (EuclideanSpace ℝ (Fin input_count)) := predict
    let wave : EuclideanSpace ℝ (Fin input_count) :=
      WithLp.toLp 2 fun i => cos (frequency * input_at (i : ℕ) - phase)
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights
    let start_error   := inner ℝ wave
      (GET_RESIDUAL linear_predict labels start_weights)
    let trained_error := inner ℝ wave
      (GET_RESIDUAL linear_predict labels trained_weights)
    let share_left    :=
      (1 - learning_rate * (input_count / 2 * amplitude frequency ^ 2))
        ^ step_count  -- one factor per step, the strength is that of the wave
    trained_error = share_left * start_error := by
```

It rests on `fourier_direction_is_stretched`, and the loss after `t` steps as a sum over
the directions is `loss_after_many_steps_is_a_sum_over_directions` (both **proved**, in
[`KernelSpectrum.lean`](../strong-directions-first/KernelSpectrum.lean)).

![Two panels. Left: the strength of the wave sin(k pi x) in a ReLU network at its starting weights, on a log axis, falling steadily from 582 at k = 1 to 8.5 at k = 8. Right: the slope limit of the Fourier model fitting noise labels, as a share of its final value, rising slowly from zero to 0.28 at step 200.](smooth-first-strength-and-slope.png)

***Measured** by the sections H6 and H10 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Left: a ReLU network of the size used in Section 11, at its starting weights (one seed): the strength falls at every `k` and is 69 times larger at `k = 1` than at `k = 8` (held). Right: the Fourier model with `a_k = 1 / k` and white noise labels, 20 draws: the slope limit grows at every step, and at step 4 it is at most 1.8% of its final value (predicted under 25%: held).*

**What it means.** Which directions are strong depends on the model. That the sizes fall
with frequency is a choice of model here. For a layer of ReLU units on a circle they do fall
(**proved**, below). For deep networks and for inputs on a line it is reported
([@rahaman2019spectral], **recollected**); Section 11 measures it for one.

**Rests on** `fourier_direction_is_stretched` and `each_direction_runs_on_its_own_clock`.

> **Key takeaway.** In this model the sizes allowed to the frequencies decide which are learned first.

### Why the smooth waves are strong in a layer of ReLU units

**In plain words.** Theorem 9 takes the sizes of the frequencies as a choice. In a layer of
ReLU units they are not chosen. Put the inputs on a circle, each given by its angle, and take
one unit `relu(cos(angle − φ))` for every direction `φ`, with no bias. The kernel depends only
on the gap between two angles, and it is `(sin gap + (π − gap) cos gap) / 2` for a gap up to
half a turn. It has a kink at gap zero. The wave of even frequency `m` is a direction that this
kernel only stretches, by `4 / (m² − 1)²`: 4 for the constant, 4/9 at frequency 2, 4/225 at
frequency 4 (**proved**). So the smooth waves are the strong ones, like `1 / m⁴`.

```lean
theorem the_relu_kernel_at_a_gap_up_to_half_a_turn
    {gap : ℝ} (gap_nonneg : 0 ≤ gap) (gap_le_pi : gap ≤ π) :
    let closed_form := (sin gap + (π - gap) * cos gap) / 2
    GET_RELU_KERNEL gap = closed_form := by
```

```lean
theorem an_even_wave_is_stretched_by_the_relu_kernel_by_four_over_square
    (m : ℕ) (m_is_even : Even m) (x : ℝ) :
    let strength := 4 / ((m : ℝ) ^ 2 - 1) ^ 2
    ∫ y in -π..π, GET_RELU_KERNEL (x - y) * cos (m * y) = strength * cos (m * x) := by
```

*Read aloud:* "integrating the kernel against the wave of even frequency `m` gives the same
wave times `4 / (m² − 1)²`."

**Why it is true.** Two units are both on for the directions from `gap − π/2` to `π/2`, and
integrating the product of the two cosines there gives the closed form. A kernel that depends
only on the gap, is even and repeats, only stretches a wave
(`a_wave_is_only_stretched_by_an_even_periodic_kernel`). The number it stretches by is an
integral of `(sin θ + (π − θ) cos θ) cos(mθ)`, which has an antiderivative in closed form
(`the_wave_integrals_of_the_relu_kernel`, `the_higher_of_two_even_frequencies_is_weaker`).

The kernel of training the input weights as well adds `(π − θ) cos θ`, whose integrals
against the even waves are `1 / (m − 1)² + 1 / (m + 1)²`
(`the_wave_integrals_of_the_first_layer_part`, **proved**). They fall too, only like `1 / m²`.
They are the eigenvalues that Basri, Jacobs, Kasten and Kritchman derive for that kernel
([@basri2019convergence], read on 23 Dec 2026; their normalisation differs by `π²`). The odd
frequencies from 3 on have strength zero without a bias, which the same paper reports.

![Strength against frequency on a log axis: the proved values 4 over (m squared minus 1) squared as a line, the eigenvalues of the kernel matrix on 4 096 inputs lying on it at the even frequencies 0 to 8, and the medians of 20 networks of 4 096 random units falling with them.](relu-circle-strengths.png)

***Measured** by [`turning_and_smoothness.ipynb`](turning_and_smoothness.ipynb). The
eigenvalues on 4 096 inputs agree with the formula to 3e-11 at frequencies 0, 2, 4, 6 and 8,
and those at 3, 5 and 7 are under 1e-16. With 4 096 random units, unit weights replaced by
Gaussian ones and 512 inputs, the strength fell from frequency 0 to 1, 2, 4, 6 and 8 in 20 of
20 seeds.*

**What it does not cover.** A network on a line, with biases and a finite number of units, and
features that move in training.

> **Key takeaway.** The kink of the ReLU kernel makes its strengths fall like a power of the
> frequency.

## 11. What a network does

**A network learns the low frequency first.** A ReLU network of 1, 256, 256 and 1 units,
Adam, 256 evenly spaced inputs, and the target `sin(π x) + sin(8 π x)`. Project the error
onto the two waves at every step.

| | reaches 50% of its start | reaches 10% of its start |
|---|---|---|
| low frequency, `sin(π x)` | step 3 | step 44 |
| high frequency, `sin(8 π x)` | step 844 | step 1 633 |

The low frequency reached 10% 37 times sooner (predicted at least 5 times: **held**, one
seed). The first run of the notebook gave step 1 575 for the high frequency and a ratio of 36;
the rerun with the same seed gave these. Until about step 500 the high-frequency part had not moved: its curve is flat at 1
while the low one is at 2%. That is the picture of Section 1 in a model whose kernel is
not fixed (**measured**). Why the low frequency is strong at the start has a proof for a
layer of ReLU units on a circle (Section 10); this network, on a line and with biases, is not
covered by it.

![Two panels on log axes. Left: the low-frequency and the high-frequency part of the error of a network against the training step. The low part falls below 10 percent at step 44 while the high part stays at one until about step 500 and falls below 10 percent at step 1 633. Right: the measured strength of each Fourier direction against its frequency, on the line N over two times the coefficient size squared, falling from 32 at frequency 1 to 0.08 at frequency 20.](network-low-frequency-first.png)

***Measured** by the sections P1 and C12 of [`spectral_bias.ipynb`](spectral_bias.ipynb). Left: the network. Blue: the part of the error along `sin(π x)` over its start. Orange: the part along `sin(8 π x)`. The dashed lines mark where each reaches 10% (dotted). One seed. Right: the Fourier model on 64 evenly spaced inputs with coefficient sizes `a_k = 1 / k`. The sampled waves of frequency 1 to 20 are only stretched by the kernel, with the strength `N / 2 × a_m²` (green), to 9e-14.*

**Early stopping near the threshold.** A least-squares model with 40 labels and 60
features, strengths falling as `1 / k²`, the signal in the 3 strongest directions, and
label noise of variance 0.25. The mean error at new inputs over 50 draws is lowest at step
8, where it is 0.85. At step 100 000 it is 9.73. Stopping at the best step leaves 9% of
the error of training to the end (predicted under 50%: **held**). The best step is set by
the noise: its median is 23, 15, 9 and 3 steps for noise variances of 0.01, 0.0625, 0.25
and 1 (predicted to fall at every step: **held**).

**Down, up and down again did not appear on request.** The prediction P4 built a
random-features model with three groups of strengths and expected the shape of Theorem 2.
The mean error went down to 3.70 at step 1, up to 7.88 at step 146, dipped a little, and
then rose to 9.94: it ended 26% above the middle peak, not 5% below it (**failed**). The
noise in the 17 weakest directions, fitted last, cost more than the late half of the
signal won back. The notebook also ran other signal sizes, with no prediction: the shape
is there when the squared signal is 20 or 40 and absent at 1, 3, 10 and 12 (**measured**,
not predicted). That suggests the second descent needs the late signal to outweigh the noise
that is fitted along with it (**argued**), and Theorem 2 is an example, not a rule.

**A real grokking run was not a long clock.** The task is addition modulo 97 on one-hot
inputs, with 40% of the 9 409 pairs for training, one hidden layer of 512 ReLU units and AdamW
with weight decay 1. The predictions were written first and all held (**measured**, one seed).

| | test accuracy |
|---|---|
| the trained network, step 4 500 | 95% (training reached 99% at step 300) |
| the trained network, step 20 000 | 100% |
| the network linearised at its start, trained 20 000 steps | 0% (training 99%) |
| ridge regression on the features of the start, five penalties | at most 0.07% |
| ridge regression on the features at step 300, when training was fitted | at most 0.21% |
| ridge regression on the features at step 20 000 | 100% |

The test that separates the two explanations is the fit that gradient descent ends at. On
fixed features it is a least-squares solution, so it says what any number of steps would
reach. On the features of the start it does not generalise, and neither does the network
linearised there. So no clock of the starting kernel explains the second rise: the features
changed, by 6.6 times their size at the start. Theorem 3 gives the shape of grokking in a fixed
kernel; it is not what happened in this run.

![Training and test accuracy against the step on a log axis. The full network reaches full training accuracy by step 300 and full test accuracy after step 4 500. The network linearised at its start reaches full training accuracy and its test accuracy stays at zero.](grokking-fixed-against-moving.png)

***Measured** by [`grokking.ipynb`](grokking.ipynb), one seed, 140 seconds on a graphics
card. Purple: test accuracy of the trained network. Grey: its training accuracy. Blue dotted
and orange: training and test accuracy of the network linearised at its start.*

## 12. What to do with it

- **Read a plateau as a gap between clocks.** A direction of rate `r` has learned less
  than half of its target before `1 / (2 r)` steps (**proved**). In a small network the high-frequency part of the error sat at 100% for 500 steps while the low-frequency part fell to 2%, and then it was learned (**measured**, one seed). Before calling a run converged, wait a few times longer than the last drop took.
- **Stop early when the labels are noisy and the model is near the threshold.** The noise
  fitted by step `t` is at most `t × noise rate` (**proved**). With 40 labels and 60 features, the best stopping step left 9% of the error of training to the end, and the best step fell from 23 to 3 as the noise variance rose from 0.01 to 1 (**measured**, 50 draws). More noise means stop sooner.
- **Do not expect one best stopping step when the signal has a slow part.** With three
  clocks the error at new inputs turns twice (**proved** for one example). It did so in a random-features model only when the late signal outweighed the noise fitted with it (**measured**; a prediction that it would at one size **failed**). If the validation error rises, look once more after ten times as many steps before taking the first minimum.
- **Do not expect waiting to do what only new features can.** On addition modulo 97 the fit
  on the starting features, which is where any number of steps ends, had 0.07% test accuracy
  and the trained network 100% (**measured**, one seed). Look at whether the features move
  before counting on a longer run.
- **If the late part matters, shorten its clock instead of waiting.** The clock is
  `1 / (η λ)`: raise the strength of the weak direction by rescaling or lifting the input,
  or use an optimiser that evens out the rates (**argued**). In the least-squares model, ten times the weak strength cut the steps to 10% of its squared error from 1 151 to 115 (**measured**, H9 held). A direction of rate 0.001 needed 1 151 steps to get under 10% of its squared error, while the training loss was under 10% after one step (**measured**, one run).
- **Set the learning rate from the strongest direction and the patience from the
  weakest.** The edge is `η λ = 2` for the strongest and `2 (1 + β)` with momentum (**proved**: over it a
  state grows, under it no real factor reaches one), and without momentum the time is
  `1 / (η λ)` for the weakest (**proved**). The ratio `M / m` is the condition number, and no constant rate shrinks both ends
  faster than `(κ − 1) / (κ + 1)` a step (**proved**). To go faster, use momentum: 45 steps
  against 231 at `κ = 100` (**measured**).
- **With momentum, do not read the order of finishing from the strengths.** Every swinging
  direction dies at `√β` a step (**proved** for its energy; **measured** for its size).
  Momentum 0.9 brought the weak direction to half 9.5 times sooner and took the strong one
  from 1 step to 87 to get under 1% (**measured**).
- **Make the frequencies you want first the strong ones.** In the Fourier model the
  strength of a frequency is `N / 2` times its allowed size squared (**proved**).

## How this meets the squiggly line

In the Fourier model the strength of a frequency is the square of the size its coefficient
is allowed. So the order in which squiggles appear during training is set by the same
sizes that set how squiggly the model is at the start: the smooth part first, the
squiggles last (**proved** for the clocks). Stopping early is then a limit on squiggliness
that nobody wrote down, and training to the end removes it: with noise labels the slope limit
at step 4 was under 2% of its final value (**measured**, 20 draws; a bound on the slope limit
after `t` steps is not proved).

## What is not shown

- **Deep networks.** The kernel of a deep network changes while it trains. The statements
  here are for a fixed kernel. The order of frequencies in one small network is
  **measured** in Section 11. **Open** in general.
- **That smooth means strong in general.** Proved for one layer of ReLU units on a circle
  with no bias and a unit for every direction (Section 10). On a line, with biases, a finite
  width and several layers it is **open** here: the kernel then depends on more than the gap,
  and its eigenvectors are not waves.
- **Grokking in general.** One run, one task, one seed showed a change of the features.
  Whether every grokking run does is **open**; a fixed kernel can show the same curve
  (Theorem 3).
- **When the error at new inputs must turn twice.** A sufficient condition is proved
  (Section 5). A necessary one is not: 2 252 of 3 971 settings outside it turned twice too.
- **The closing window and the slope limit during training.** Measured only.
- **Schedules against the condition number.** The best rate is proved for one constant rate,
  not for a rate that changes, and the speed of momentum at its best setting is only
  measured.
- **Step size.** The bounds need a rate of at most one for the direction in question.
- **Every state under the momentum edge.** Theorem 7 covers real factors and Theorem 8 the
  energy; that every state dies under the edge is **proved** on the page [The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md#also-proved-under-the-momentum-edge-every-state-dies-and-the-two-swapped-points).
- **The noise of a random example around its mean, and federated averaging after more than
  one local step.** Not shown.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Run it yourself

```bash
cd book/fundamentals-strong-directions-first/spectral-bias
python -m jupyter nbconvert --to notebook --execute --inplace spectral_bias.ipynb
```

It takes a few minutes; the network of Section 11 is the only one trained in this notebook. The last cell of the notebook gives the command used here. The predictions were written first, in [`PREDICTIONS-spectral-bias.md`](PREDICTIONS-spectral-bias.md): twelve checks of formulas, which all hold and each of which has a control that fails as it should, and five hypotheses, of which three held and two failed. The follow-up files add the momentum checks and ten hypotheses, H1 to H10, which all held. A fourth file adds the check of the best constant rate (R1) with H11 and H12, which held. One control (M1) and one check (M3) failed as first written; both are reported above and their corrected forms, predicted before the rerun, passed. The two newer notebooks: `turning_and_smoothness.ipynb` runs on a processor in under a minute (T1, T2, R1 to R3 held); `grokking.ipynb` needs a graphics card, `python ../../../scripts/machine_lock.py gpu run -- python -m jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=300 --ExecutePreprocessor.kernel_name=conda-base grokking.ipynb` (G1 to G5 held).

## Check yourself

1. The learning rate is 0.1 and a direction has strength 2. What share of its error is
   left after 10 steps? *(0.8¹⁰ ≈ 0.107.)*
2. A direction has rate 0.002. Between which two step counts is its half-time? *(Between
   1 / 0.004 = 250 and ln 2 / 0.002 ≈ 347.)*
3. The signal has rate 0.2 and the noise has rate 0.0005. You stop at step 40. At most how
   much of the noise has been fitted, and at most how much of the signal is left?
   *(40 × 0.0005 = 2% of the noise; exp(−8) ≈ 0.03% of the signal.)*
4. Strengths lie between 1 and 100. What does the best plain step shrink the weakest
   direction by, per step? *(99 / 101 ≈ 0.98.)*
5. With momentum 0.9 and a learning rate of 0.01, above which strength does a
   sign-flipping error stop shrinking? *(2 × 1.9 / 0.01 = 380.)*
6. With momentum 0.9, by what factor per step does a swinging direction's error shrink,
   and does it depend on the strength? *(`√0.9 ≈ 0.95`; no.)*
7. Why can the error at new inputs rise in the middle of training? *(The noise on a middle
   clock is being fitted while the late part of the signal has not started.)*

## Key takeaways

- Each direction of the labels shrinks by `1 − learning_rate × strength` per step, on its
  own clock; the share left is between `1 − t × rate` and `exp(−t × rate)` (**proved**).
- Stopping at a step where the noise clock reads at most `budget` fits at most that share
  of the noise, and bounds the error at new inputs (**proved**).
- Half of a direction takes between `1 / (2 × rate)` and `ln 2 / rate` steps, and a weak
  direction has hardly moved while a strong one is learned (**proved**).
- With three clocks the error at new inputs can go down, up and down again, and must when the
  clocks are far enough apart and the amounts satisfy three inequalities (**proved**).
- In a layer of ReLU units on a circle the wave of even frequency `m` has the strength
  `4 / (m² − 1)²` (**proved**).
- A grokking run on addition modulo 97 was a change of the features and not a long clock of
  the starting kernel (**measured**, one seed).
- A schedule multiplies its factors, the condition number sets the speed, momentum moves
  the edge to `2 (1 + β)`, and the average of steps is a step on the average (**proved**).
- No constant learning rate shrinks both the weakest and the strongest direction faster than
  `(M − m) / (M + m)` a step (**proved**); momentum does (**measured**).
- With momentum a swinging direction's energy falls by `β` a step, whatever its strength
  (**proved**), so strong directions are no longer finished first (**measured**).
- **Measured**: a ReLU network reached 10% of the low-frequency error at step 44 and of the high-frequency error at step 1 633 (one seed); near the threshold the best stopping step had 9% of the error of training to the end, and it came sooner with more noise (50 draws). Two predictions **failed**: a three-group model did not end below its middle peak, and a late direction had 82% of its squared error left at step 100.

## Our contributions

No new results: the theory here is the standard analysis of gradient descent on a quadratic
and known facts about ReLU kernels, and the page adds Lean proofs, small measurements and two
failed predictions.

- **Negative result.** A random-features model with three groups of strengths was predicted to
  end at least 5% below its middle peak, as a down, up and down curve. It ended 26% above it
  (mean of 50 draws). **failed**.
- **Negative result.** In a model with one weak direction, the error at new inputs was
  predicted to be above 90% of its start at step 100. The squared error was 81.9% (one run);
  the page says the prediction was written for the error and not its square. **failed**.
- **New measurement.** Spectral bias in a ReLU network: the error along the low frequency
  reached 10% of its start at step 44 and along the high frequency at step 1 633 (one seed).
  **measured**.
- **New measurement.** With momentum 0.9, three directions with strengths a hundred times apart
  got under 1% within 7 steps of each other, so the strong ones no longer finished first.
  **measured**.
- **New proof in Lean.** Early stopping as a regulariser and the frequency bias of a
  Fourier-feature kernel; the proofs checked by Lean
  (`stopping_early_keeps_the_signal_and_skips_the_noise`, `fourier_spectral_bias`) were written
  for this book. **proved**.
- **New proof in Lean.** A sufficient condition for the error at new inputs to turn twice
  (`the_error_turns_twice_when_the_clocks_are_far_apart`), and the closed form and wave
  strengths of the ReLU kernel on a circle
  (`an_even_wave_is_stretched_by_the_relu_kernel_by_four_over_square`). **proved**.
- **New measurement.** On addition modulo 97 the network linearised at its start reached 0%
  test accuracy and the trained one 100% (one seed). **measured**.
- **Known.** The arc-cosine kernel of ReLU features and its eigenvalues on the circle (Cho and
  Saul 2009, recollected; Basri and others [@basri2019convergence]), and that grokking goes
  with a change of the features (recollected).
- **Known.** Spectral bias (Rahaman and others 2019 [@rahaman2019spectral]), early stopping as regularisation (Yao and
  others 2007), and epoch-wise double descent from several time scales (Nakkiran and others
  2019; Heckel and Yilmaz 2021 [@heckel2021early]).
- **Known.** The best constant learning rate and the factor (κ − 1) / (κ + 1) for gradient
  descent on a quadratic, and the stability edge 2 (1 + β) of heavy ball momentum: classical
  optimisation.

## Bibliography

- [@rahaman2019spectral]
- [@yao2007early]
- [@nakkiran2020double]
- [@heckel2021early]
- [@power2022grokking]
- [@basri2019convergence]
