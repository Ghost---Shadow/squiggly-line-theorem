# The theorem for any function

**Proofs:** [`Compression.lean`](Compression.lean), [`Instances.lean`](Instances.lean), [`SqueezeTraining.lean`](SqueezeTraining.lean), [`SqueezeRobustness.lean`](SqueezeRobustness.lean), [`SqueezeWaveSum.lean`](SqueezeWaveSum.lean).
**Experiments:** [`squeeze.ipynb`](squeeze.ipynb) and [`squeeze_training.ipynb`](squeeze_training.ipynb), with the predictions written before the runs in [`PREDICTIONS-squeeze-training.md`](PREDICTIONS-squeeze-training.md).
**In the repository:** [`TentCloser.lean`](../../connection-to-the-wind-tunnel/folds/TentCloser.lean) uses the theorem for a stack of tent layers.

> **Why it matters.** Without it, the gain from squeezing would look like a property of sine waves only.
> Here any model that is squeezed gets closer to every label and pays for it in slope.
>
> **Where it fits.** The Geometry claim, taken from sines to any function. It follows [The theorem for
> sines](../the-sine/README.md), and the pages on particular models after it can borrow it.

> Take any model and squeeze it sideways: `squeezed_model(input) = model(squeeze × input)`.
> It is closer to every label by the squeeze, steeper by the squeeze, and no better in
> expected loss. That is the theorem for sines with nothing about sines left in it.
>
> In training, a squeezed model is the model on stretched data, and the squeeze has three
> prices. It decides which frequencies are learned first and which are never learned. It can
> make two inputs the same input, and then the loss has a floor and the wall of double
> descent moves. And the smallest change of the input that changes the answer is divided by
> the squeeze, exactly.

**How to read this page.** Section 1 shows the squeeze with numbers. Section 2 fixes the
notation, with the standard names beside the book's words, and the squeeze as PyTorch
pseudocode. Section 3 is an example you can do by hand. Sections 4 to 8 are five theorems,
the one with the most other theorems under it first: the theorem itself, what a squeezed
model learns first, what it cannot tell apart, what the squeeze costs in robustness, and why
all of training reduces to stretched data. Section 9 lists the names the squeeze goes by,
Section 10 the models that meet the conditions and how squiggly a network with random
weights is, and Section 11 is what to do with it. Read a theorem's plain words first and its
Lean statement only if you want the exact hypotheses.

**Prerequisites.** **You need:** the chapters [The theorem for sines](../the-sine/README.md),
[Slope](../slope/README.md) and [What the loss cannot see](../the-blind-loss/README.md).
Sections 5 and 6 use the pages [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)
and [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from a notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The end of the pages about curves. The pages on networks, beginning with
> [Folds](../../connection-to-the-wind-tunnel/folds/README.md), ask what squeezing means for them: folds, depth, and the distance the weights travel.

## 1. One squeeze, three numbers

Look back at the chapter [The theorem for sines](../the-sine/README.md) and ask what was
special about the sine. The answer is: nothing. All that was used is that raising the
frequency squeezes the curve sideways. So take a model that is not a sine, a sum of four
sines with random phases, and squeeze it. Inputs are angles in radians and outputs are plain numbers,
with no physical unit. The squeeze is a ratio, the reach is a distance on the input axis, a slope is
output per unit of input and the loss is a squared height.

| squeeze | reach (how far to the nearest input that gives a wanted label) | steepest slope | average loss at the start |
|---|---|---|---|
| 1 | 2.81 | 2.1 | 0.406 |
| 2 | 1.41 | 4.3 | 0.406 |
| 4 | 0.70 | 8.5 | 0.406 |
| 8 | 0.35 | 17 | 0.406 |

(**measured** by [`squeeze.ipynb`](squeeze.ipynb), one model; the loss is the same to
within 0.0003.)

![Three panels of one model, a sum of four sines, squeezed by 1, 2 and 4, with the input across and the output up. A grey band from -0.6 to 0.6 holds the labels. In each panel an arrow runs from the input 0 to the nearest input where the model says 0.2, of length 1.09, 0.54 and 0.27. The reach shrinks from 2.81 to 1.41 to 0.70 and the steepest slope grows from 2.1 to 4.3 to 8.5.](squeeze.png)

The reach is divided by the squeeze and the slope is multiplied by it. The loss does not
move. Section 4 proves all three for any model. The rest of the page asks what the same
squeeze does once the model is trained.

### How to read the figure

The input is across, where the model is read. The height is the output, which is also the label the model
is asked for. The grey band holds the labels the reach is measured over. All three panels show the same
model, and only the horizontal scale differs: the squeeze by 4 fits four copies of the top panel's pattern
into the same stretch. The heights are the same set of heights, traversed faster.

The arrow is one measurement: from the input 0 to the nearest input where the model says 0.2. Its length is
1.09, then 0.54, then 0.27 (**measured**), halved each time the squeeze doubles. The reach in each title is
the largest such length over every starting input and every label in the band, so no arrow of this kind is
longer than it.

### What "reach" means

The **reach** is a distance along the input axis: the farthest you ever have to walk, from any input, to
find one where the model gives the label you want. The standard name is **covering radius**. The model
**covers within** a reach when this works from every input for every label of a range:

```lean
/-- Near every input, within distance `reach`, the model takes every label
in `label_range`.

    all(any(dist(input, other_input) <= reach and model(other_input) == label
            for other_input in all_inputs)
        for input in all_inputs for label in label_range)
-/
def COVERS_WITHIN
    (model : Model Inputs)
    (reach : ℝ)
    (label_range : Set ℝ) : Prop :=
  ∀ input, ∀ label ∈ label_range, ∃ other_input,
    let is_near        := dist input other_input ≤ reach
    let hits_the_label := model other_input = label
    is_near ∧ hits_the_label
```

The same in Python, over all inputs at once, which no program can run:

```python
def covers_within(model, reach, labels):
    return all(any(abs(x - y) <= reach and model(y) == label for y in all_inputs)
               for x in all_inputs for label in labels)
```

For `sin(x)` and the labels from −1 to 1 the reach is `π`, a distance on the input axis. The worst case is
to stand at a peak and ask for −1: the nearest trough is `π` away on either side. A window of `π` to each
side is one full period, and it needs to be two sided: standing where the sine crosses zero going up, the
half period ahead holds no negative label.

Three things the reach is not. It is not the vertical error, the miss straight up or down. It is not the
nearest distance, which is measured in the plane to the curve and is never more than the reach for a label
in the range. It is not the period: for a sine it is half the period, and a model with no period still has
a reach or has none (**argued**).

Two pictures of a squeeze, each an analogy. **Playback speed:** a recording played twice as fast has the
same sounds, each half as long, as a model squeezed by 2 has the same heights, each half as wide. What it
gets wrong: a recording has a start and an end, and the model is defined on every input. **Nudge size:**
the reach is how hard an input has to be nudged, at most, to change the answer to the one wanted. What it
gets wrong: the nudge is chosen for each input and each label separately, and no one shift serves them all.

### A reminder: the Fourier transform

This is background, and a reader who knows the Fourier transform can skip it. A curve can be written as a
sum of sine waves, each with its own frequency, amplitude and phase. The list of amplitudes and phases
against frequency is its **Fourier transform**: the low frequencies are the slow part of the curve, and the
high ones the fine wiggles. For a function that repeats, the sum is over whole-number frequencies and is
called a Fourier series; for one that does not, the sum becomes an integral. The conditions under which the
sum gives the function back, and the overshoot it makes at a jump, are textbook mathematics
(**recollected**; this book does not prove them).

The part this page needs is one identity. Squeezing a sum of sines multiplies every frequency by the
squeeze and leaves every amplitude and phase alone (**proved**):

```lean
/-- **A squeeze multiplies every frequency and changes nothing else.** -/
theorem squeezing_a_sum_of_sines_multiplies_every_frequency_by_the_squeeze_factor
    {term_count : ℕ}
    (amplitude frequency phase : Fin term_count → ℝ)
    (squeeze_factor : ℝ) :
    let sum_of_sines : RealFunction := fun input =>
      ∑ term, amplitude term * Real.sin (frequency term * input + phase term)
    let sum_at_multiplied_frequencies : RealFunction := fun input =>
      ∑ term, amplitude term
        * Real.sin (squeeze_factor * frequency term * input + phase term)
    COMPRESS squeeze_factor sum_of_sines = sum_at_multiplied_frequencies := by
```

*Read aloud:* reading the sum at `squeeze × input` is the sum with every frequency multiplied by the
squeeze.

So to squeeze is to move the whole list of frequencies up, and the sine of
[the theorem for sines](../the-sine/README.md) is the list with one entry. The same frequencies come back
as features on [the lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) and as the
directions of Section 5.

## 2. Setting and notation

| The book's word | Standard name | What it is |
|---|---|---|
| squeeze, squeeze factor | frequency, input scale, one over the bandwidth or the length scale, `ω₀` of a sine layer | the number the input is multiplied by before the model reads it |
| stretched data | rescaled inputs | the training inputs, each multiplied by the squeeze |
| reach | covering radius | how far any input is, at most, from an input where the model gives a wanted label |
| slope limit | Lipschitz constant | the largest slope of the model (the chapter [Slope](../slope/README.md)) |
| same distribution at every input | stationary, homogeneous one-point marginals | the output at one input, over the draws of the model, has a distribution that does not depend on the input |
| smallest move | distance to the decision boundary, minimal adversarial perturbation | the smallest change of the input that changes the answer to a given label |
| collision | aliasing | two different inputs that the squeezed model reads as the same input |
| strength of a direction | eigenvalue of the kernel matrix (the Gram matrix) | how much the kernel stretches one pattern of errors over the data |
| clock of a direction | convergence rate of an eigenmode | the factor `1 − learning rate × strength` by which the error along it shrinks in one step |
| wall | interpolation threshold | the number of weights at which a model first fits its training set exactly, where the test error peaks |

The squeeze, and the one fact about training that Section 8 proves:

```python
def squeeze(model, factor):                 # COMPRESS in the Lean files
    return lambda x: model(factor * x)      # x: [n, d] or [n]; any number of inputs

# For every setting of the weights (Theorem 5):
#   squeeze(model, factor)(inputs) == model(factor * inputs)
# so training the squeezed model on `inputs` is training the model on `factor * inputs`.

def fourier_series(x, amplitude, K):        # x: [n] -> features: [n, 2K]
    k = torch.arange(1, K + 1)              # the frequencies 1 .. K
    return torch.cat([amplitude(k) * torch.cos(k * x[:, None]),
                      amplitude(k) * torch.sin(k * x[:, None])], dim=1)

def gradient_step(features, labels, weights, rate):    # the step of Sections 5 and 8
    return weights + rate * features.T @ (labels - features @ weights)
```

Section 4 is for **any** model with any number of inputs: a function that gives one output
for one input. Nothing is assumed about layers or weights. Section 7 is as general. Section 8
is for any family of models with weights and any training rule that looks at the model only
through its outputs on the data. Section 6 is for a model of one input that repeats with a
period. Section 5 is for a Fourier series trained by gradient descent on evenly spaced
inputs, the setting of the page
[Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md).

## 3. An example you can do by hand

The model is `sin(x)` and the squeeze is 4, so the squeezed model is `sin(4x)`. The input `x` is an angle
in radians. Outputs and labels are plain numbers, heights on the output axis, and the squeeze is a ratio
with no unit.

**Closer and steeper.** `sin(x)` gives every label between −1 and 1 within `π` of any
input, a distance on the input axis, and its slope is at most 1 (output per unit of input). `sin(4x)` gives
every label within `π / 4` = 0.785, and its slope is at most 4.

**The smallest move.** Stand at the input `π`, where both models say 0, and ask for the
label 0.5. The nearest input where `sin(x)` says 0.5 is `5π/6`, a move of `π/6` = 0.5236
along the input axis. The nearest input where `sin(4x)` says 0.5 is a move of `π/24` = 0.1309: a quarter of it.
The two bounds of Section 7 are the gap in the output over the slope, `0.5 / 4` = 0.125, and the reach,
0.785. Both are distances on the input axis, and 0.1309 is between them.

**A collision.** Two data points: the label 1 at the input 0, and the label −1 at the
input `π/2`. The wave `w₁ cos(x) + w₂ sin(x)` fits both with `w₁ = 1` and `w₂ = −1`.
Squeeze it by 4. At the input 0 it reads the angle 0 and answers `w₁`. At the input `π/2`
it reads the angle `2π`, a whole turn, and answers `w₁` again. One answer for two labels:
the loss, here the sum of the two squared heights of the misses, is `(w₁ − 1)² + (w₁ + 1)²` =
`2w₁² + 2`, never below 2. The squeezed wave is
nearer to every label than the wave is, and it cannot fit two points that the wave fits.

**A clock.** A Fourier series with the amplitude `1/k` (a height) at the frequency `k`, 64 evenly
spaced inputs (a count) and a learning rate of 0.02. The strength of the frequency `k` is
`64/2 × (1/k)²`, so in one step the error along it is multiplied by `1 − 0.64/k²`. The strength, the
factor and the error left, which is a share of the error at the start, have no unit:

| frequency `k` | 1 | 2 | 3 | 4 | 12 |
|---|---|---|---|---|---|
| factor per step | 0.36 | 0.84 | 0.929 | 0.96 | 0.9956 |
| error left after 25 steps | 8 × 10⁻¹² | 0.013 | 0.158 | 0.360 | 0.895 |

Squeeze the series by 3. Its frequencies are now 3, 6, 9, 12, and the frequency `3k` runs
on the clock that `k` had. The error along the frequency 12 is multiplied by 0.96 in a
step, not by 0.9956: after 25 steps 0.360 is left where 0.895 was. The strength went from
`32/144` to `32/16`, nine times more, and nine is the squeeze squared. The frequencies
1, 2, 4, 5, 7, ... are gone from the series, and the error along them never changes.

## 4. What squeezing does before training

### Theorem 1 (closer, steeper, no better)

> Squeeze a random model by a factor. If every draw of it covers the labels within `reach`
> and has slope at most `slope_limit`, and its output has the same distribution at every
> input, then: the nearest distance from a data point to the squeezed curve is between the
> vertical error over `√(1 + (squeeze × slope_limit)²)` and `reach / squeeze`; its average
> goes to zero as the squeeze grows; no expected regression loss changes; and a warp of the
> input of size at most `reach / squeeze` fits any target in the range (**proved**).

The squeeze is one line:

```lean
def COMPRESS (squeeze_factor : ℝ) (model : Model Inputs) : Model Inputs :=
  fun input => model (squeeze_factor • input)
```

The theorem, `squiggly_line_theorem_general`, has the same four claims as the sine version,
with `reach / squeeze_factor` in the place of `PI / frequency`. Here is its first claim.

```lean
    -- Claim 1: the distance is squeezed between two bounds.
    let claim_1_distance_is_squeezed : Prop :=
      ∀ {squeeze_factor : ℝ}, 0 < squeeze_factor →
        ∀ (parameters : random_model.Param) (data_point : DataPoint Inputs),
          let squeezed_model :=
            (random_model.compress squeeze_factor).eval parameters
          let vertical_error   := GET_VERTICAL_ERROR squeezed_model data_point
          let nearest_distance := GET_NEAREST_DISTANCE squeezed_model data_point
          let slope_bound      := √(1 + (squeeze_factor * slope_limit) ^ 2)  -- Pythagoras: 1 across, squeeze_factor * slope_limit up
          let lower_bound      := vertical_error / slope_bound               -- a curve no steeper than that cannot pass any closer
          let upper_bound      := reach / squeeze_factor                     -- the covering distance, squeezed
          let label_is_in_range :=
            GET_LABEL data_point ∈ label_range
          let is_above_lower_bound := lower_bound ≤ nearest_distance
          let is_below_upper_bound := nearest_distance ≤ upper_bound
          label_is_in_range →
            is_above_lower_bound ∧ is_below_upper_bound
```

*Read aloud:* for any squeeze above zero, any draw of the model and any data point whose
label is in range, the nearest distance to the squeezed curve is at least the vertical error
over the slope bound and at most the reach over the squeeze.

The givens of the theorem are the three things the argument needs: every draw of the random
model covers the labels within `reach`, no draw is steeper than `slope_limit`, and the
output has the same distribution at every input (`HAS_HOMOGENEOUS_MARGINALS`). The sine is
the special case of `sin` squeezed by its frequency, with `reach = PI`.

**Idea of the proof.** Three lemmas, one for each of the three numbers of Section 1.

| Fact | Lemma | Why |
|---|---|---|
| closer | `COVERS_WITHIN.squeezing_divides_the_reach` | The squeezed model at an input reads the model at `squeeze × input`. The model hits the wanted label somewhere within `reach` of that. Divide that place by the squeeze: it is an input of the squeezed model that hits the label, within `reach / squeeze`. |
| steeper | `squeezing_multiplies_the_slope_limit` | The same climb now happens over a run that is `squeeze` times shorter. |
| no better | `squeezing_does_not_change_the_marginals` | Squeezing only changes which input is read. If the output has the same distribution at every input, the marginals are the same, so by the chapter [What the loss cannot see](../the-blind-loss/README.md) the expected loss is the same. |

After that the proof is the chapter [The theorem for sines](../the-sine/README.md) again
with new names.

![Diagram of the squeeze, a schematic. Top: the model sin(x) with a window of reach π round the input π and its steepest slope 1; the nearest input where the model says 0.5 is 0.5236 away. Bottom: the squeezed model, sin(4 × input), which is model(4 × input): the window shrinks to π / 4, the nearest input where it says 0.5 is 0.1309 away, and the steepest slope is 4.](../two-distances/diagram-squeeze-axis.png)

*Diagram of the lemma "closer" for the squeeze 4, the example of Section 3, drawn by
`book/the-squiggly-line-theorem/two-distances/diagrams.ipynb`; it is a schematic. Compare
the two shaded windows: the squeezed model reads the old one four times as fast, so its
window is a quarter as wide. Compare the red tangents: the same climb in a quarter of the
run is four times steeper.*

![Bars for the model and the same model squeezed by 8, relative to the model. The reach falls to 0.13, the steepest slope rises to 8, and the average loss at the start stays at 1.](before-and-after-squeeze.png)

*Graph of Theorem 1, **measured** by [`squeeze.ipynb`](squeeze.ipynb) on the sum of four
sines of Section 1. Each bar is the squeezed model's number over the model's number. Look
at the third pair: the reach fell to an eighth and the slope rose eight times, and the
average loss at the start did not move.*

**A common misunderstanding.** "Any number of inputs" does not make this a theorem about
any thin folded sheet, such as the surface of a brain. The model has to be a function: one
output for each input. The claims are about the gap between two distances, the one straight
up and the nearest one. A sheet that folds back over itself has no "straight up", so it has
no vertical error. Then the nearest distance is the only error there is, and closer is
simply better (**argued**).

A second one: more inputs do not call for more terms or more weights. One squeeze factor
divides the reach, whatever the number of inputs. The price is paid in slope. Fitting a
given target function closely is another task, and nothing here says that is cheap.

## 5. What a squeezed model learns first

Theorem 1 says the squeezed model starts nearer to every label. It is tempting to conclude
that it learns faster. Whether it does depends on what the target is made of, and the next
two sections give both halves.

### Theorem 2 (the frequency `squeeze × k` runs on the clock of `k`)

> A Fourier series with the frequencies 1 to `frequency_count`, squeezed by a whole number
> and trained by gradient descent on evenly spaced inputs. The error along the sampled wave
> of frequency `squeeze × k` is multiplied in every step by
> `1 − learning_rate × (input_count / 2) × amplitude(k)²`: the factor that the wave of
> frequency `k` had before the squeeze. The error along a wave whose frequency the squeeze
> does not divide never changes (**proved**).

```lean
theorem squeezed_fourier_series_learns_the_multiplied_frequency_on_the_clock_of_the_frequency
    (input_count : ℕ)
    (frequency_count : ℕ)
    (squeeze : ℕ)
    (amplitude : ℕ → ℝ)
    (base_frequency : ℕ)
    (phase : ℝ)
    (squeeze_pos : 1 ≤ squeeze)
    (frequencies_below_half_count :
      2 * (squeeze * frequency_count) < input_count)
    (base_pos : 1 ≤ base_frequency)
    (base_le_count : base_frequency ≤ frequency_count)
    (labels : EuclideanSpace ℝ (Fin input_count))
    (learning_rate : ℝ)
    (start_weights : FourierSeriesWeights frequency_count)
    (step_count : ℕ) :
    let input_at := fun index : ℕ => 2 * PI * index / input_count
    let features := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let lifted_inputs := fun index : Fin input_count =>
      features (squeeze * input_at index)
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let linear_predict :
        LinearPredictor (FourierSeriesWeights frequency_count)
          (EuclideanSpace ℝ (Fin input_count)) := predict
    let multiplied_frequency : ℕ := squeeze * base_frequency
    let wave : EuclideanSpace ℝ (Fin input_count) :=
      WithLp.toLp 2 fun i =>
        cos (multiplied_frequency * input_at (i : ℕ) - phase)
    let gradient_step := TAKE_GRADIENT_STEP predict labels learning_rate
    let trained_weights := gradient_step^[step_count] start_weights
    let start_residual   := GET_RESIDUAL linear_predict labels start_weights
    let trained_residual := GET_RESIDUAL linear_predict labels trained_weights
    let start_error   := inner ℝ wave start_residual
    let trained_error := inner ℝ wave trained_residual
    let share_left    :=
      (1 - learning_rate * (input_count / 2 * amplitude base_frequency ^ 2))
        ^ step_count  -- the clock of `base_frequency`, not of `squeeze * base_frequency`
    trained_error = share_left * start_error := by
```

*Read aloud:* take the error of the model over the data, and measure how much of it lies
along the sampled wave of frequency `squeeze × base_frequency`. After any number of steps
that amount is the starting amount times the per-step factor of `base_frequency`, raised to
the number of steps.

`frequencies_below_half_count` says that the highest frequency of the squeezed series is
under half the number of inputs, so that no two of its waves look the same on the grid (the
Nyquist limit). `phase` is free: the statement holds for the cosine and the sine of each
frequency, and so for every wave of that frequency.

**Idea of the proof.** The squeezed series at an input is the series at `squeeze × input`,
so its feature of frequency `k` is a wave of frequency `squeeze × k` with the amplitude of
`k`. Its kernel is then a sum of cosines of the gap at the frequencies
`squeeze, 2 × squeeze, ...`
(`squeezed_fourier_series_kernel_is_a_sum_of_cosines_at_the_multiplied_frequencies`). On
evenly spaced inputs the kernel matrix of such a sum stretches each sampled wave by half the
number of inputs times its squared amplitude: that is `fourier_direction_is_stretched` of
the page [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md),
used here with the amplitudes moved to the multiplied frequencies
(`GET_SQUEEZED_AMPLITUDE`). And a direction that the kernel stretches by a number runs on
its own clock (`each_direction_runs_on_its_own_clock`). Nothing new is proved about
training; the squeeze only moves the amplitudes.

Two things follow, each **proved**:

- **What is never learned.** The squeezed amplitude is zero at every frequency the squeeze
  does not divide, so the error along such a wave is the same after any number of steps as
  at the start
  (`squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide`).
- **How much faster.** With the amplitude `scale / k` at the frequency `k`, the strength of
  the frequency `squeeze × k` after the squeeze is the square of the squeeze times what it
  was before
  (`with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square`).

So spectral bias is not removed by a squeeze. It is moved: the series still learns its
strong directions first, and the squeeze decides which frequencies those are.

![Left: for each frequency from 1 to 12, the share of the error left after 25 steps. Without the squeeze the series with four frequencies learns the frequencies 1 to 4. Squeezed by 3 it learns 3, 6, 9 and 12, each marker inside its formula circle, and every other frequency stays at 1. Right: steps to 1% of the starting loss against the squeeze on log axes, for the target sin(12x + 0.7): 876, 384, 220, 100 and 23 steps at the squeezes 2, 3, 4, 6 and 12, on the line of the square of 12 over the squeeze. The squeezes 1, 5 and 7 never get there, and the series with 12 frequencies and no squeeze needs 3 861.](squeeze-spectral-bias.png)

*Graph of Theorem 2, **measured** by the sections C6 and P1 of
[`squeeze_training.ipynb`](squeeze_training.ipynb). Left: 64 evenly spaced inputs, the series with `K = 4` and the amplitude `1/k`, random labels and random starting weights, 25 steps at the rate 0.02. The grey squares are the series as it is and the blue dots the series squeezed by 3. The green circles are the formula of Theorem 2, and the measured shares agree with it to 1.7e-14. Look at the frequency 12: the squeezed series has 0.360 of its error left, the share that the frequency 4 has without the squeeze, and the series without the squeeze has not touched it. Right: 256 random inputs, so outside the evenly spaced setting of the theorem; one seed. The points are measured step counts, and the green line is the law of the clock drawn through the last point.*

What was **measured** (one seed):

- **The clock, on evenly spaced inputs.** After 25 steps the shares of the error left along
  the frequencies 3, 6, 9 and 12 were 8.1 × 10⁻¹², 0.0128, 0.158 and 0.360, the numbers of the
  table of Section 3 for the frequencies 1 to 4, and the other eight frequencies kept a
  share of 1. The kernel matrix stretched the wave of frequency 12 by 2.0000 for the squeezed
  series and by 0.2222 for the series with 12 frequencies and no squeeze: nine times.
- **Faster, on random inputs.** The target `sin(12x + 0.7)` at 256 random inputs, a series
  with 8 frequencies and the amplitude `1/k`, and the steps until the loss is 1% of its
  start. At the squeezes 2, 3, 4, 6 and 12 it took 876, 384, 220, 100 and 23 steps. Times
  the square of `squeeze / 12` that is 24.3, 24.0, 24.4, 25.0 and 23: the law of the clock.
  The prediction (a ratio between 8 and 32 from the squeeze 3 to the squeeze 12; the clock
  says 16, and it was 16.7) **held**.
- **Against a longer series.** A series with 12 frequencies and no squeeze holds the
  frequency 12 at the amplitude `1/12`. It needed 3 861 steps, 168 times the 23 of the
  series squeezed by 12. The prediction (between 72 and 288 times; the clock says 144) **held**.
- **Never.** At the squeezes 1, 5 and 7, where 12 is not the squeeze times a frequency of
  the series, the loss after 200 000 steps was 95.6%, 96.3% and 94.9% of its start, which
  is the least squares floor of each. The prediction that none reaches 1% **held**.

### On random inputs the clock holds in law

On random inputs the sampled waves are not directions of the kernel, so no factor per step is
exact. What is exact is a statement about the draw (**proved**,
[`RandomInputClock.lean`](RandomInputClock.lean)). Draw the inputs uniformly on the circle,
independently. The squeezed series trained on a target read at `squeeze × input` ends with weights
of the same law as the series itself trained on the target:

```lean
theorem on_random_inputs_a_squeezed_fourier_series_has_the_clock_of_the_series_in_law
    {Examples : Type*}
    [Fintype Examples]
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ)
    (target : Model (AddCircle (2 * π)))
    (target_is_continuous : Continuous target)
    (squeeze : ℕ)
    (squeeze_pos : 1 ≤ squeeze)
    (learning_rate : ℝ)
    (start_weights : FourierSeriesWeights frequency_count)
    (step_count : ℕ) :
    let features := LIFT_THE_CIRCLE_BY_FOURIER_SERIES frequency_count amplitude
    let train := fun (lift : FeatureMap (AddCircle (2 * π))
          (FourierSeriesWeights frequency_count))
        (goal : Model (AddCircle (2 * π)))
        (inputs : Examples → AddCircle (2 * π)) =>
      (TAKE_GRADIENT_STEP
        (PREDICT_ON_EXAMPLES fun index => lift (inputs index))
        (WithLp.toLp 2 fun index => goal (inputs index))
        learning_rate)^[step_count] start_weights
    let squeezed_features := fun input => features (squeeze • input)
    let multiplied_target := fun input => target (squeeze • input)
    let uniform_inputs :=
      Measure.pi fun _ : Examples => (volume : Measure (AddCircle (2 * π)))
    let law_of_the_squeezed_training :=
      uniform_inputs.map (train squeezed_features multiplied_target)
    let law_of_the_plain_training := uniform_inputs.map (train features target)
    law_of_the_squeezed_training = law_of_the_plain_training := by
```

*Why it is true:* training the squeezed series on the inputs is, weight for weight, training the
series on `squeeze × inputs` (Theorem 5), and `squeeze × input` of a uniform point of the circle
is again a uniform point, independently for each.

With a target of frequency `k` this says: the squeezed series learns the frequency `squeeze × k`
from random inputs exactly as fast, in law, as the series learns `k`. Every count made on a
training (the steps to a loss, the error along a wave) has the same distribution on both sides. The
same holds for any model and any training rule that reads the model through its outputs
(`on_random_inputs_a_squeeze_changes_the_target_and_not_the_law_of_training`). It does not say
that the error along a wave is multiplied by a fixed factor at each step, and it says nothing
about a frequency the squeeze does not divide, whose target is not a function of
`squeeze × input`.

**A common misunderstanding.** "The squeezed model starts closer to every label, so it
needs fewer steps." Closer is a statement about the nearest point of the curve, sideways.
Training moves the curve up and down at the inputs of the data, and how fast it moves is
set by the strength of the direction the error lies along. A squeeze raises that strength
for the multiples of the squeeze and removes every other frequency from the model.

## 6. What a squeezed model cannot tell apart

### Theorem 3 (a collision costs half the squared gap of the labels)

> A model of one input that repeats with a period, squeezed by a factor. Two inputs whose
> gap, times the squeeze, is a whole number of periods get the same output, whatever the
> weights. If their labels differ, the squared loss on the two points is at least half the
> squared gap of the labels (**proved**).

```lean
theorem a_squeeze_that_makes_two_inputs_collide_costs_at_least_half_the_squared_gap_of_their_labels
    (model_repeats : Function.Periodic model period)
    {input : ℝ}
    {other_input : ℝ}
    {period_count : ℤ}
    (stretched_gap_is_whole_periods :
      squeeze_factor * (input - other_input) = period_count * period)
    (label : ℝ)
    (other_label : ℝ) :
    let squeezed_model := COMPRESS squeeze_factor model
    let loss_at_the_input := (squeezed_model input - label) ^ 2
    let loss_at_the_other :=
      (squeezed_model other_input - other_label) ^ 2
    let loss_on_the_two_points := loss_at_the_input + loss_at_the_other
    let floor := (label - other_label) ^ 2 / 2      -- what one answer for two labels costs at least
    floor ≤ loss_on_the_two_points := by
```

*Read aloud:* if the stretched gap between two inputs is a whole number of periods, then on
those two points the squeezed model loses at least `(label − other_label)² / 2`.

**Idea of the proof.** The squeezed model reads the two inputs at `squeeze × input` and
`squeeze × other_input`, which are a whole number of periods apart, so it gives one output
for both
(`a_squeezed_periodic_model_gives_one_output_at_inputs_whole_periods_apart_after_the_stretch`).
One output for two labels is the subject of the page
[Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md),
and its identity
`two_labels_at_one_input_cost_twice_the_miss_of_the_mean_plus_half_their_squared_gap`
gives the floor.

Four more facts, each **proved**:

- **The period is divided.** A model that repeats every `period`, squeezed by a factor,
  repeats every `period / squeeze` (`squeezing_divides_the_period`).
- **On an even grid.** With `input_count` inputs evenly spaced over one period and a whole
  squeeze, two inputs collide when `input_count` divides the squeeze times the gap of their
  indices (`on_an_even_grid_a_whole_number_squeeze_makes_two_points_collide`). So the
  squeezed model tells apart at most `input_count / gcd(squeeze, input_count)` of them.
- **On whole numbers.** A squeeze and that squeeze plus the period give the same output at
  every whole-number input
  (`on_whole_number_inputs_a_squeeze_and_the_squeeze_plus_the_period_give_the_same_outputs`).
  For a sine this is aliasing, and the chapter
  [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)
  has it as `frequency_and_its_alias_agree_on_whole_numbers`.
- **The example of Section 3.** The wave fits the label 1 at 0 and the label −1 at `π/2`;
  squeezed by 4, every setting of its weights has a loss of at least 2
  (`a_squeezed_wave_cannot_fit_two_points_that_the_wave_fits`).

![Left: the two data points of Section 3, the wave that fits both, and two squeezed waves, each with one height at both inputs; the best of them is the flat line at zero, which misses each label by 1. Right: the number of different outputs on 48 evenly spaced inputs against the squeeze from 1 to 48: measured dots on the steps of 48 over the greatest common divisor of the squeeze and 48.](squeeze-collisions.png)

*Graph of Theorem 3, **measured** by the sections C3 and C5 of
[`squeeze_training.ipynb`](squeeze_training.ipynb). Left: the example of Section 3. The purple wave is `cos(x) − sin(x)` and passes through both points. The blue line is the least squares fit of the wave squeezed by 4: it answers 0 at both inputs, each miss is 1.00, and its loss is 2.000000000000, where the loss of the wave itself is 2.5e-32. The dashed line is another squeezed wave, `sin(4x)`: it too has one height at the two inputs. Right: a model with period `2π` on 48 evenly spaced inputs. The dots are counted from the outputs and the green steps are the formula; all 48 agree. Look at the squeeze 24: the model tells apart 2 of the 48 inputs.*

So "learns faster" has a second half that is false. A squeezed model that starts nearer to
every label can have a loss that never goes under a floor, where the model it was squeezed
from goes to zero. The floor is the spread of the labels inside each group of inputs that
collide, and no number of weights gets under it (**proved**, Theorem 1 of
[Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md);
**measured** here: 24 inputs on a grid of 240, squeezed by 12, fall into 14 groups; the least squares fit with 48 weights has a loss of 6.9823, and the spread of the labels inside the groups is 6.9823, the same to 3e-14).

**A common misunderstanding.** "Collisions are a problem of grids, and real inputs are
real numbers." Two real inputs collide exactly only by accident. But the page
[Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
prices the near collision too: two labels a gap apart need a slope of their difference over
the gap, and after a squeeze the gap that counts is the gap between the stretched inputs
taken around the period. A large squeeze on many inputs puts some pairs close together.

## 7. What squeezing costs in robustness

### Theorem 4 (the smallest move is divided by the squeeze, exactly)

> The smallest change of the input that makes the squeezed model give a label is the
> smallest change that makes the model give it at the stretched input, divided by the
> squeeze. For a model with a slope limit that covers its labels, it lies between the change
> of the output over `squeeze × slope_limit` and `reach / squeeze` (**proved**).

```lean
theorem squeezing_divides_the_smallest_move_to_a_label_by_the_factor
    (model : Model Inputs)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor)
    (input : Inputs)
    (label : ℝ) :
    let squeezed_model  := COMPRESS squeeze_factor model
    let stretched_input := squeeze_factor • input        -- the input the model reads
    let move_after      := GET_SMALLEST_MOVE_TO_LABEL squeezed_model input label
    let move_before     :=
      GET_SMALLEST_MOVE_TO_LABEL model stretched_input label
    move_after = move_before / squeeze_factor := by
```

*Read aloud:* the distance from an input to the nearest input where the squeezed model
gives the label is the same distance for the model, measured from the stretched input,
divided by the squeeze.

```lean
theorem smallest_move_to_a_label_of_a_squeezed_model_is_between_two_bounds_divided_by_the_factor
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (model_covers : COVERS_WITHIN model reach label_range)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor)
    (input : Inputs)
    {label : ℝ}
    (label_in_range : label ∈ label_range) :
    let squeezed_model := COMPRESS squeeze_factor model
    let smallest_move  := GET_SMALLEST_MOVE_TO_LABEL squeezed_model input label
    let output_gap     := |label - squeezed_model input|
    let lower_bound    := output_gap / (squeeze_factor * slope_limit)  -- the slope limit, multiplied by the factor
    let upper_bound    := reach / squeeze_factor                       -- the reach, divided by the factor
    lower_bound ≤ smallest_move ∧ smallest_move ≤ upper_bound := by
```

*Read aloud:* for a label in range, the smallest move of the squeezed model is at least the
change of the output over the squeezed slope limit, and at most the squeezed reach.

`GET_SMALLEST_MOVE_TO_LABEL model input label` is the distance from `input` to the set of
inputs where the model gives `label`. For a classifier that answers by the sign of its
output, the label 0 is the decision boundary, and the smallest move is the distance to it.

**Idea of the proof.** The squeezed model gives the label at an input exactly when the
model gives it at `squeeze × input`. So the inputs where the squeezed model gives the label
are the inputs where the model gives it, each divided by the squeeze. Dividing every point
by the squeeze divides every distance by the squeeze. The two bounds are the two lemmas of
Theorem 1 again: a slope of at most `slope_limit` needs a run of at least the climb over
the slope, and the label is somewhere within the reach.

This is "closer" read from the other side. The squeezed model gives a wanted label at an
input that is `squeeze` times nearer. For someone who wants the answer to stay the same,
that is a loss: within `reach / squeeze` of every input the squeezed model gives every
label of the range
(`a_move_of_the_squeezed_reach_changes_the_answer_to_any_label_in_range`, **proved**).

![Left: on log axes, the smallest move to a label against the squeeze for 15 pairs of an input and a label. Each pair is a straight line that falls like one over the squeeze, with the measured points on it and its lower bound dashed below it. Right: the median smallest move that changes the class against the squeeze for the two moons network. Before training it falls from 0.332 to 0.083 to 0.021, like one over the squeeze. After training it is 0.504, 0.519 and 0.552.](squeeze-robustness.png)

*Graph of Theorem 4, **measured** by the sections C1 and P3 of
[`squeeze_training.ipynb`](squeeze_training.ipynb). Left: the sum of four sines of Section 1, 5 inputs and 3 labels. For each pair the squeezed model is read at `input / squeeze`, so that every squeeze looks at the same point of the model, and the smallest move is found by a root search, not by the formula. The dots are measured, the purple lines are the theorem (the move at squeeze 1, over the squeeze), and the dashed green lines are the lower bound, the output gap over `squeeze × slope limit`. The largest gap between a dot and its line is 0: these squeezes are powers of two, so the two searches agree to the last bit. At inputs that are not matched (the check C1, 75 cases) the largest gap was 1.5e-13, and no move was under 1.02 times its lower bound. Right: the network of the prediction below. Grey: before training, the median over the 91 of 200 test points whose class changes within a move of 1. It is 0.332, 0.083 and 0.021, divided by the squeeze as the theorem says. Blue: after training.*

The theorem is about one setting of the weights. Training changes the weights, so the
question for a trained model was put as a prediction (**measured**, one seed):

- **Before training**, the same weights at the squeezes 1, 4 and 16: the smallest move
  that changes the class at a matched input is the move at squeeze 1 over the squeeze, point
  by point, with a gap of exactly 0 over 200 points. This repeats the theorem in floating
  point and cannot fail.
- **After training** each network until it classifies all 400 training points correctly
  (the two moons, two hidden layers of 64 tanh units, 3 000 steps of Adam), the median
  smallest move that changes the class was 0.504, 0.519 and 0.552 at the squeezes 1, 4 and
  16. The prediction was that the ratio to squeeze 1 would be between 0.4 and 1.1 at
  squeeze 4 and between 0.25 and 1.1 at squeeze 16. The ratios were 1.03 and 1.095, so both
  **held**, the second only just, at the upper end. The guess behind the range, that part
  of the robustness would stay lost, was wrong: none was lost.

So here training gave back all that the squeeze took. Theorem 5 says how that can be: the
squeezed network is the network on data 16 times as wide, with the two classes 16 times as
far apart, and nothing stops it from putting the boundary in the middle again (**argued**).
That it does so is a measurement, not a theorem.

**More networks, data sets and seeds** (**measured**,
[`squeeze_robustness_seeds.ipynb`](squeeze_robustness_seeds.ipynb),
[predictions](PREDICTIONS-squeeze-robustness-seeds.md)). The same procedure on two moons and two
circles, three networks (tanh and ReLU with two hidden layers of 64, tanh with three) and three
seeds each, 18 cells. The median smallest moves over the three seeds, at the squeezes 1, 4 and 16:

| data | network | squeeze 1 | squeeze 4 | squeeze 16 |
|---|---|---|---|---|
| two moons | tanh, 2 × 64 | 0.504 | 0.528 | 0.551 |
| two moons | ReLU, 2 × 64 | 0.522 | 0.529 | 0.522 |
| two moons | tanh, 3 × 64 | 0.513 | 0.527 | 0.539 |
| two circles | tanh, 2 × 64 | 0.444 | 0.443 | 0.376 |
| two circles | ReLU, 2 × 64 | 0.447 | 0.440 | 0.436 |
| two circles | tanh, 3 × 64 | 0.439 | 0.448 | 0.409 |

The predictions that the ratio to squeeze 1 is at least 0.75 in at least 14 of the 18 cells, at
squeeze 16 and at squeeze 4, **held** in 18 of 18 both times. The lowest ratio at squeeze 16 was
0.84 (on the circles, a loss of up to about 15%), the highest 1.10, and every network had a test
accuracy of at least 0.99. So on these small problems a squeeze of 16 costs little or nothing after
training. All of them are two-dimensional problems with two classes.

![The median smallest move at squeeze 4 and at squeeze 16 over that at squeeze 1, for 18 cells of data set, network and seed, on a log axis. All points lie between 0.84 and 1.1, far above the dotted line at one sixteenth, which is the factor at fixed weights.](squeeze-robustness-seeds.png)

**A common misunderstanding.** "A model that is close to every label is a good fit, so it
should be a robust one." Close sideways and robust are the same number seen from two
sides: the distance to the nearest input with another answer. The theorem divides it by the
squeeze, and it does so exactly, not as a bound.

## 8. Squeezing the model is stretching the data

### Theorem 5 (same path, same answers)

> Take a family of models with weights, and any training rule that looks at the model only
> through its outputs at the training inputs. Train the squeezed family on the data, and
> the family on the stretched data, from the same weights. The weights are the same after
> every step, and the trained squeezed model answers a new input as the other answers the
> stretched new input (**proved**).

```lean
theorem a_training_rule_that_reads_only_the_outputs_on_the_data_takes_the_same_path
    (family : Weights → Model Inputs)
    (squeeze_factor : ℝ)
    (data_inputs : InputPerExample Examples Inputs)
    (training_step : TrainingRule Weights Examples)
    (start_weights : Weights)
    (step_count : ℕ)
    (new_input : Inputs) :
    let squeezed_family :=
      fun weights => COMPRESS squeeze_factor (family weights)
    let stretched_inputs : InputPerExample Examples Inputs :=
      fun example_index => squeeze_factor • data_inputs example_index
    let outputs_of_the_squeezed_family :=
      GET_OUTPUTS_ON_DATA squeezed_family data_inputs
    let outputs_on_the_stretched_data :=
      GET_OUTPUTS_ON_DATA family stretched_inputs
    let trained_squeezed :=
      (training_step outputs_of_the_squeezed_family)^[step_count] start_weights
    let trained_on_stretched :=
      (training_step outputs_on_the_stretched_data)^[step_count] start_weights
    let same_weights := trained_squeezed = trained_on_stretched
    let same_answer  :=
      squeezed_family trained_squeezed new_input
        = family trained_on_stretched (squeeze_factor • new_input)
    same_weights ∧ same_answer :=
```

*Read aloud:* run any number of steps of any such rule both ways. The two sets of weights
are equal, and the squeezed model at `new_input` equals the other model at
`squeeze_factor • new_input`.

`training_step` takes the function from weights to the outputs on the data, and the
current weights, and returns the next weights. Gradient descent on any loss is such a rule.
So are momentum, Adam and weight decay, when the memory of the optimiser is counted as part
of the weights. A rule that also looks at the inputs themselves, such as a penalty on the
slope of the model by the input or noise added to the inputs, is not.

**Idea of the proof.** The squeezed model at an input is the model at `squeeze × input`.
That is its definition. So the outputs of the squeezed family at the training inputs are
the outputs of the family at the stretched inputs, for every setting of the weights
(`squeezed_family_on_the_data_is_the_family_on_the_stretched_data`). The two training runs
are then the same computation, and Lean accepts the proof `rfl`: both sides are the same
thing by definition. For a model that is linear in its weights with gradient descent on the
squared error, the statement is
`gradient_descent_on_a_squeezed_lift_is_gradient_descent_on_the_stretched_data`.

![Diagram. Top: the squeezed model sin(2x + 0.5) with three data inputs marked on the curve. Bottom: the model sin(x + 0.5) with the three inputs multiplied by 2. Dashed lines join each point to its partner, and the three heights are the same in both panels.](squeeze-is-stretch-diagram.png)

*Diagram of Theorem 5, drawn by [`squeeze_training.ipynb`](squeeze_training.ipynb); it is
a schematic. The squeezed model reads the data inputs 0.4, 1.1 and 2.0. The model reads
0.8, 2.2 and 4.0. The three heights are the same, and they stay the same when the weights
change, so a loss cannot tell the two panels apart.*

![Left: training loss against the step for the squeezed network on the data and for a copy on the stretched data, with gradient descent and with Adam; in each pair the dashed line lies on the solid one. Right: the trained squeezed network against the input and the other network read at three times the input: one curve, through the 40 training points.](squeeze-training-same-path.png)

*Graph of Theorem 5, **measured** by the section C2 of
[`squeeze_training.ipynb`](squeeze_training.ipynb). A network that is not linear in its weights: two hidden layers of 32 tanh units, 40 points of `sin(5x)`, the squeeze 3, 300 steps. (a) is the squeezed network on the inputs and (b) is a copy on the inputs times 3. With gradient descent and with Adam the largest difference between two weights after training is exactly 0, and so is the largest difference between the answers at 200 new inputs. The two runs do the same floating-point operations, so the graph shows what the theorem says and is not evidence for it.*

**What this buys.** Every result of the book about training applies to a squeezed model,
read with the stretched data in the place of the data. The kernel of a squeezed lift is the
kernel of the lift at the stretched inputs, so by `same_kernel_gives_same_training_path` of
the page [the bridge between the Fourier model and the ReLU wind tunnel](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md)
its training path is fixed by that kernel. The noise term of the page
[noise on the curve](../../connection-to-double-descent/noise-on-double-descent/README.md)
(`expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`) is the
noise term on the stretched data. Theorems 2 and 3 are two cases worked out.

### Where the wall of double descent goes

The chapter [Double descent](../../connection-to-double-descent/double-descent/README.md)
puts the peak of the test error where the number of weights equals the number of points.
The page [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
moves it, for exact copies, to the number of *different* inputs. Put Theorems 3 and 5
together: a squeezed model on gridded data is a model on stretched data with collisions, so
its wall should be at the number of inputs it tells apart. That was written down as a
prediction before the run (**measured**):

- **The setting.** 24 inputs drawn from 240 evenly spaced points, labels `sin(x)` plus
  noise of standard deviation 0.3, the Fourier series with 2 to 48 weights squeezed by 1, 4,
  8 and 12, least squares with the shortest weights, 20 draws of the inputs. `D` is the
  number of inputs the squeezed model tells apart: 24 at the squeeze 1, and between 18 and
  24, 15 and 21, and 12 and 17 at the squeezes 4, 8 and 12.
- **The place of the peak.** The number of weights with the largest test error was within
  2 of `D` in 20, 20, 20 and 19 of the 20 draws. The prediction, at least 16 of 20 for
  every squeeze, **held**.
- **The height of the peak.** This was not predicted: the median height of the peak fell
  from 1.8 × 10⁵ at the squeeze 1 to 1 600, 7.3 and 2.1 at the squeezes 4, 8 and 12. A
  reason in words: the more the squeeze folds the grid onto itself, the fewer places the
  stretched inputs can take and the more evenly they sit (tested below; not proved).
- **A second prediction failed.** With 16 weights fixed, the squeeze with the largest test
  error was predicted to be the one whose `D` is nearest to 16, in at least 14 of the 20
  draws. It was so in 10. Being near the wall does not say how high the wall is.
- **What the squeeze cost here.** At every squeeze above 1 the test error was never under
  0.5, the mean square of the target, at any number of weights. The target `sin(x)` has the
  frequency 1, which no squeeze above 1 divides (Theorem 2).

**Testing the reason** (**measured**, [`squeeze_peak_height.ipynb`](squeeze_peak_height.ipynb),
[predictions](PREDICTIONS-squeeze-peak-height.md), 20 draws of the points). By Theorem 5 the squeezed
model is the model on the stretched inputs, so the test draws the stretched inputs directly from a
grid of `M = 240 / gcd(squeeze, 240)` points and uses no squeeze.

- **Evenness lowers the peak.** With 16 distinct points, the median peak height was 743, 319, 16 and
  0.39 on grids of 240, 60, 30 and 20 points. The prediction, a fall at every step and at least a
  hundredfold in all, **held**.
- **The number of points moves it too.** On the grid of 240, the median peak was 372, 743, 840,
  197 000 and 184 000 for 14, 16, 19, 22 and 24 points. The prediction that the number alone moves it
  by less than a factor of 10 **failed** (about 500). So a squeeze lowers the peak in two ways: it
  leaves fewer distinct points and it puts them on a coarser grid.
- **The second failed prediction, explained.** With 16 weights, the squeeze with the largest test
  error was the one whose 24 × 16 feature matrix had the smallest nonzero singular value in 15 of 20
  draws (predicted at least 14, **held**). The singular value depends on where the stretched inputs
  fall, which the number `D` does not say.

No theorem says why: it would need a lower bound on the smallest singular value of waves sampled at
points of a grid that are not all of it, which this project has not proved.

![Left: the median peak test error for 16 points against the size of the grid they lie on, falling from 743 on 240 points to 0.39 on 20 points, on log axes. Right: the median peak on the grid of 240 against the number of points, rising from 372 at 14 to about 190 000 at 22 and 24.](squeeze-peak-height.png)

![Left: median test error against the number of weights on a log scale for the squeezes 1, 4, 8 and 12 on the first draw of inputs, each with a dashed line at its D: 24, 22, 19 and 14; each curve peaks at or next to its line. Right: the number of weights at the peak against D for all 80 runs; all but one lie in the green band of D plus or minus 2.](squeeze-double-descent.png)

*Graph of the prediction, **measured** by the section P2 of [`squeeze_training.ipynb`](squeeze_training.ipynb). Left: the first draw of the inputs, the median over 200 draws of the noise. Look at the dashed lines: each curve peaks at the number of inputs its squeezed model tells apart (at 24, 22, 18 for a `D` of 19, and 14), not at the 24 points. The peaks are 2 080 and 5.4 × 10⁷ for the squeezes 1 and 4, and 2.0 and 1.3 for 8 and 12. Right: all 20 draws; the points are moved a little so that they do not hide each other.*

**A common misunderstanding.** "Squeezing the model and rescaling the inputs are two
knobs." They are one. Standardising the inputs to half their size and doubling the squeeze
of the model is no change at all, for any model and any such training rule.

## 9. One dial, many names

The squeeze factor turns up all over deep learning under other names. The proofs for the
bump and the stride call `Compression.lean`, as do the egg carton and the tent wave of
Section 10. The sine is the case the theorem was first proved for, and temperature is the
same trade, proved on its own.

| The dial | Where | Page |
|---|---|---|
| frequency of a sine | Fourier features | [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md), [the Fourier lift](../../connection-to-the-shape-of-a-network/fourier-lift/README.md) |
| one over the width of a bump | radial basis functions (`bump_is_the_unit_bump_squeezed`) | [Radial basis functions](../../connection-to-the-shape-of-a-network/radial-basis/README.md) |
| stride of a convolution | reading every second position squeezes by two (`stride_is_squeezing`) | [Convolution](../../fundamentals-convolution/convolution/README.md) |
| one over the temperature | the slope of the scores of a softmax (`temperature_never_changes_the_ranking`) | [How steep a network can be](../../connection-to-the-shape-of-a-network/network-slope/README.md), [Attention](../../fundamentals-attention/attention-one-step-of-training/README.md) |

Outside the book the same dial is the scale of random Fourier features
([@tancik2020fourier]), the `ω₀` that multiplies the input of a sine layer
([@sitzmann2020implicit]), and the inverse of the length scale of a kernel
(**recollected**). Each time, the trade before training is the same: closer, steeper by
the same factor, and no better in loss.

**A common misunderstanding.** The dial is a frequency, and in a circuit a higher
frequency draws more power. So it is tempting to read "steeper" as "costs more energy". The
theorem proves bounds on a slope and on a distance. It says nothing about power, heat or
effort.

## 10. Models that meet the conditions

The theorem asks three things of a random model: every draw covers the labels within a
reach, every draw has a slope limit, and the output has the same distribution at every
input. In Lean the three are one structure, `MEETS_THE_CONDITIONS_OF_THE_THEOREM`, the four
claims are one statement, `OBEYS_THE_FOUR_CLAIMS`, and one theorem joins them,
`a_model_that_meets_the_conditions_obeys_the_four_claims` ([`Instances.lean`](Instances.lean)).
To put a new model under the theorem, prove the three conditions for it. Three models of
the book are proved to meet them:

- the egg carton with one dominant term (`the_egg_carton_meets_the_conditions_of_the_theorem`,
  the chapter [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md));
- the sinusoidal score of an attention head with a dominant channel
  (`the_sinusoidal_score_meets_the_conditions_of_the_theorem`, the chapter
  [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md));
- the tent wave with a random shift, which a stack of tent layers is a squeezed draw of
  (`the_tent_wave_meets_the_conditions_of_the_theorem`, the chapter
  [Folds](../../connection-to-the-wind-tunnel/folds/README.md)).

### How squiggly a network with random weights is

The theorem says what squeezing does. It does not say how squiggly a network with random
weights is to begin with: how small its reach is, and how that changes with depth. No
theorem here answers that. What the literature says, and what was **measured**:

- **Recollected.** A deep tanh network with random weights has two sides. With small weights
  it is ordered: nearby inputs are drawn together, and the output flattens with depth. With
  large weights it is chaotic: nearby inputs are driven apart, and the length of the output
  curve grows exponentially with depth ([@poole2016exponential], [@raghu2017expressive]). A
  ReLU network at its usual start has far fewer linear pieces than depth allows
  ([@hanin2019few]).
- **Measured.** Networks with one input and 64 units a layer, read on `[-1, 1]`: how often
  the output crosses its own median, the median over 20 networks.

| setting | depth 1 | depth 2 | depth 4 | depth 8 | depth 16 |
|---|---|---|---|---|---|
| tanh, weight scale 3 | 1 | 1 | 3 | 7 | 57.5 |
| tanh, weight scale 0.8 | 1 | 1 | 1 | 1 | 1 |
| ReLU, weight scale `√2` | 2 | 2 | 2 | 2 | 2 |

The three predictions **held**: at the scale 3 the count at depth 8 is at least 4 times the
count at depth 2 (7 against 1), at the scale 0.8 it does not grow (1 against 1), and for
ReLU it is under 4 times (2 against 2). At the scale 3 and the depths 4 to 16 some
crossings are one or two grid steps apart, so those counts may be too low.

So depth acts as a squeeze on a random network only when its weights are large. A tanh
network on the chaotic side gets more squiggly with every layer. A ReLU network at the
initialisation in common use does not. The reach itself, read as the largest gap between
two crossings, showed no trend across 20 networks and is in the results file.

![Left: the median number of crossings of the median level against depth on log axes, with the quartiles as bands: tanh with the weight scale 3 rises from 1 to 57.5 at depth 16, tanh with the scale 0.8 stays at 1, and ReLU with the scale root 2 stays at 2. Right: the output of one network of depth 8 for each setting, with its median level dashed.](squeeze-random-networks.png)

*Graph of the three predictions, **measured** by the section P4 of [`squeeze_training.ipynb`](squeeze_training.ipynb), 20 networks for each point; the bands are the quartiles. Left: look at the blue line, the only one that rises with depth. Right: one network of depth 8 of each setting, the first of the 20 whose count is the median count of its setting: 7 crossings, 1 and 2.*

## 11. What to do with it

The squeeze is the scale of the input, and every model has one, whether or not it is
written down: dividing the inputs by their standard deviation is a squeeze.

- **Tune the scale of the input or the scale of the model, not both.** They are one knob
  (Theorem 5, **proved**). A result you have for a model on rescaled data is a result for
  the squeezed model, with no experiment.
- **Do not read the loss at the start to choose a squeeze.** It is the same for every
  squeeze (Theorem 1, **proved**), so it cannot tell a good scale from a bad one.
- **To learn a detail fast, put its frequency at a small multiple of the squeeze.** A
  series whose amplitudes fall like `1/k` learns the frequency `squeeze × k` on the clock
  of `k`, and the strength of that frequency grows by the square of the squeeze (Theorem 2,
  **proved** on evenly spaced inputs). On random inputs the clock holds in law (**proved**, Section 5), and was **measured**: 384 steps at the squeeze 3 against 23 at the squeeze 12 for a target of frequency 12, and 3 861 steps for a series long enough to hold that frequency without a squeeze.
- **Before you raise the squeeze, count the inputs the model can still tell apart.** For a
  model with a period, reduce `squeeze × input` by the period and count the different
  values. If the count is under the number of points, group the points that collide: the
  spread of the labels inside the groups is a floor of the training loss that no size of
  model removes (Theorem 3, **proved**), and the wall of double descent is at that count,
  not at the number of points (**measured**: within 2 of the count in 79 of 80 runs).
- **Count the price in robustness.** At fixed weights the smallest change of the input
  that changes the answer is divided by the squeeze, exactly (Theorem 4, **proved**).
  After training, three small networks on two data sets kept at least 0.84 of their robustness at the squeeze 16 (18 of 18 cells; **measured**, three seeds). Training can give the robustness back, so measure it after training and do not assume either answer.
- **A frequency the squeeze does not divide is not slow. It is absent.** No number of steps
  learns it (**proved**). If the target has detail at frequencies that are not multiples of
  one squeeze, use several squeezes, which is what a set of Fourier features with several
  scales is ([@tancik2020fourier], **recollected**).

## How this meets the squiggly line

The squeeze is the one move of the squiggly line theorem: it makes a line more squiggly
without changing its heights. Theorem 1 is the theorem itself, freed from the sine: the
nearest distance to the curve goes to zero while the vertical distance, which is what the
loss sees, stays where it was on average. The other four theorems say what that gap costs
when the line is trained. Nearness is sideways, and sideways nearness is the same number as
the distance to another answer, so the squeezed line is less robust by exactly the factor
by which it is closer (Theorem 4). Training moves the line vertically at the data, and the
squeeze sets which vertical moves are fast, which are slow, and which cannot be made at all
(Theorems 2 and 3). And since a loss reads the line only at the data, squeezing the line
and stretching the data are one act (Theorem 5).

## What is not shown

- Theorems 1 and 4 are for any model. Theorem 5 is for any training rule that reads the
  model only through its outputs on the data: it does not cover a rule that also reads the
  inputs, such as a penalty on the slope by the input or noise added to the inputs.
- Theorem 2 is for a Fourier series, a model linear in its weights, trained by plain
  gradient descent with the squared error on evenly spaced inputs over one period, with a
  whole-number squeeze and the highest frequency under half the number of inputs. For
  random inputs what is **proved** is equality in law with the series without the squeeze (Section 5):
  there is no exact factor per step there, because the sampled waves are not directions of the
  kernel. For a frequency the squeeze does not divide, on random inputs, nothing is proved: the
  target is not a function of `squeeze × input`, so the argument has nothing to move. Nothing is proved about how a network that
  is not linear in its weights spreads its strength over frequencies after a squeeze.
- Theorem 3 is for exact collisions of a model of one input with a period. A model without
  a period (a ReLU network, a polynomial) has no exact collisions from a squeeze. Near
  collisions are priced by the page
  [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
  and were not measured here.
- Why the peak gets lower as the squeeze grows: **measured** (evenness and the number of distinct
  points), not proved. What stands in the way: a lower bound on the smallest singular value of a
  Fourier feature matrix at points that fill only part of a grid. A full grid makes the waves
  orthogonal, but removing points keeps no useful bound by interlacing, because the full grid already
  has directions of strength zero at the sizes where the peak sits.
- The place of the wall of double descent is **measured**, on one target, one noise level
  and gridded inputs. What is proved is the reduction to stretched data (Theorem 5) and the
  floor (Theorem 3).
- Robustness after training is **measured** on three small networks, two data sets of two
  dimensions and three seeds, not on a larger problem. The theorem is for fixed weights.
- How squiggly a network with random weights is, which is the `reach` of such a network as
  it grows, is **measured** for three settings and not proved. It is the open half of claim
  2 of the chapter [Two distances](../two-distances/README.md). See the chapter
  [What is not here](../../what-is-not-here/what-is-not-here/README.md).

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). Where a claim is proved in both directions, ✅ marks what is proved to hold and ❌ what is proved not to hold. **n/a** means the question cannot be asked of this model, or is asked of its trained form in another row.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `squiggly_line_theorem_general` in `Compression.lean`: the nearest distance is between the vertical error over `√(1 + (squeeze × slope limit)²)` and `reach / squeeze`. |
| Vanishes | proved | the same theorem: the expected nearest distance goes to zero as the squeeze grows, because it is at most `reach / squeeze`. |
| Flat | proved | the same theorem: no expected regression loss changes, because squeezing keeps every one-point marginal. |
| Warp | proved | the same theorem: a warp of size at most `reach / squeeze` fits any target in the range. |
| Learns faster | ✅ proved, ❌ proved false | Theorem 2: a Fourier series squeezed by a whole number learns the frequency `squeeze × k` on the clock of `k`, and with amplitudes `1/k` the strength of that frequency is multiplied by the square of the squeeze. Theorems 2 and 3: a frequency the squeeze does not divide is never learned, and a squeeze that makes two inputs with different labels collide leaves a loss of at least half their squared gap, where the model before the squeeze fits both. **Measured** on random inputs: 876, 384, 220, 100 and 23 steps at the squeezes 2, 3, 4, 6 and 12 for a target of frequency 12, and never at the squeezes 1, 5 and 7. |
| Double descent | measured | with 24 inputs on a grid, the test error of the squeezed series peaked within 2 of the number of inputs the squeezed model tells apart, in 79 of 80 runs (the squeezes 1, 4, 8 and 12, 20 draws of the inputs). What is proved is the reduction (Theorem 5: every theorem of the double descent pages applies with the stretched data) and the floor at a collision (Theorem 3). A second prediction, about which squeeze is worst at a fixed number of weights, failed (10 of 20 draws, 14 needed). |
| Robustness | proved | Theorem 4: the smallest change of the input that changes the answer to a label is divided by the squeeze, exactly, and lies between the output gap over `squeeze × slope limit` and `reach / squeeze`. After training, three networks on two data sets kept at least 0.84 of it at the squeeze 16 (**measured**, three seeds). |
| Spectral bias | proved | Theorem 2: the squeezed series still learns its strong directions first. The squeeze moves the strength of the frequency `k` to the frequency `squeeze × k` and leaves none at the other frequencies. Proved for a Fourier series on evenly spaced inputs, and in law on random inputs. |
| Benign overfitting | n/a | by Theorem 5 a squeezed model in training is the model on stretched data, so the squeeze asks nothing new of a habit of training. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Depth separation | n/a | the theorem is about one function, however it is built. [Folds](../../connection-to-the-wind-tunnel/folds/README.md) answers the question for ReLU networks. |
| Skip and norm | n/a | the theorem has no layers. [Folds](../../connection-to-the-wind-tunnel/folds/README.md) is the row with a stack. |
| Weight decay | n/a | by Theorem 5 a squeezed model in training is the model on stretched data, so the squeeze asks nothing new of a habit of training. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Flat minima | n/a | by Theorem 5 a squeezed model in training is the model on stretched data, so the squeeze asks nothing new of a habit of training. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Pruning | n/a | by Theorem 5 a squeezed model in training is the model on stretched data, so the squeeze asks nothing new of a habit of training. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Forgetting | n/a | by Theorem 5 a squeezed model in training is the model on stretched data, so the squeeze asks nothing new of a habit of training. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Edge of stability | n/a | by Theorem 5 a squeezed model in training is the model on stretched data, so the squeeze asks nothing new of a habit of training. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Same kernel | n/a | by Theorem 5 the kernel of a squeezed lift is the kernel of the lift at the stretched inputs, so the question is the one the unsqueezed model answers. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/the-squiggly-line-theorem/any-function/squeeze.ipynb
jupyter nbconvert --to notebook --execute --inplace book/the-squiggly-line-theorem/any-function/squeeze_training.ipynb
```

[`squeeze.ipynb`](squeeze.ipynb) squeezes a model that is not a single sine: a sum of four
sines with random phases. For squeeze factors 1, 2, 4 and 8 the measured reach is 2.81,
1.41, 0.70 and 0.35, and the steepest slope is 2.1, 4.3, 8.5 and 17. Each is the factor
times the first. The average loss at the start stays at 0.406 at every factor, to within
0.0003. This is one model of one kind. The proof is `squiggly_line_theorem_general`.

[`squeeze_training.ipynb`](squeeze_training.ipynb) runs in about half a minute on a laptop processor, with no graphics card. It checks the proved
statements of Sections 5 to 8 and prints `[PASS]` for each. For each hypothesis it prints
whether the prediction held against the text in
[`PREDICTIONS-squeeze-training.md`](PREDICTIONS-squeeze-training.md), which was written
before the run. Every number of Sections 5 to 10 is in its stored output and in
[`squeeze_training_results.json`](squeeze_training_results.json).

## Check yourself

1. A model covers its labels within 2 and has slope at most 1. You squeeze it by 10. What
   are the new reach and slope limit?
2. For that squeezed model, a data point has vertical error 1. Between which two numbers
   does the nearest distance lie?
3. Why does "no better" need the same distribution at every input?
4. A classifier's nearest input with the other answer is 0.3 away from a test point. You
   multiply every input by 6 before the model reads it and keep the weights. How far is it
   now, and at which point of the old model do you have to look?
5. A model with period `2π` is squeezed by 6 and trained on 48 evenly spaced inputs over
   one period. How many of them can it tell apart? Where do you expect the wall of double
   descent?
6. A Fourier series has the amplitude `1/k` at the frequency `k`. The target is a wave of
   frequency 20. Squeezed by 5, how much stronger is the direction of the target than
   without a squeeze? And squeezed by 3?
7. A random model is squeezed by 10. Which of these changes: the reach, the average squared
   miss at one input over the draws of the model, the largest the nearest distance can be?
8. A curve is a sum of sines of frequencies 1 and 3. Which frequencies does it hold after a
   squeeze by 5?

**Answers.** (1) Reach 0.2 (a distance on the input axis), slope limit 10 (output per unit of input).
(2) The vertical error 1 is a height, and the nearest distance lies between `1 / √101`, about 0.1, and 0.2.
(3) Squeezing changes which input is read at each place. If the output's distribution
differed from input to input, that could change the marginals, and then the chapter
[What the loss cannot see](../the-blind-loss/README.md) would not apply. (4) By
`squeezing_divides_the_smallest_move_to_a_label_by_the_factor` the smallest move of the
squeezed model at an input is the smallest move of the model at 6 times that input, over 6.
So the 0.3 says nothing unless it was measured at 6 times the test point; if it was, the
answer is 0.05. (5) `48 / gcd(6, 48)` = 8, by
`on_an_even_grid_a_whole_number_squeeze_makes_two_points_collide`. The wall is expected at
8 weights, not at 48 (**measured** in Section 8, not proved). (6) Squeezed by 5, the
frequency 20 is `5 × 4` and runs on the clock of 4: its strength is 25 times larger, by
`with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square`.
Squeezed by 3 it is not stronger: 3 does not divide 20, the series has no such frequency,
and the error along it never changes. (7) The reach and the largest nearest distance are a
tenth of what they were. The average miss at one input does not change, if the draws have the
same distribution of outputs at every input. (8) 5 and 15, with the same amplitudes and phases.

## Key takeaways

**The big picture.** A squeeze makes any line more squiggly and brings it near every
label. Nearness is sideways and the loss is vertical, so the squeeze is free before training
and has a price in everything after it.

**One line per result.**

- **Theorem 1.** Squeezed by a factor, any model is closer by the factor, steeper by the
  factor, and no better in expected loss.
- **Theorem 2.** A squeezed Fourier series learns the frequency `squeeze × k` on the clock
  of `k`, faster by the square of the squeeze when amplitudes fall like `1/k`, and never
  learns a frequency the squeeze does not divide.
- **Theorem 3.** A squeeze can make two inputs one input. Then the loss has a floor of half
  the squared gap of their labels, and on an even grid the model tells apart only the
  number of inputs over its greatest common divisor with the squeeze.
- **Theorem 4.** The smallest change of the input that changes the answer is divided by
  the squeeze, exactly.
- **Theorem 5.** Training a squeezed model is training the model on stretched data: same
  weights at every step, same answers.
- **Double descent.** On gridded data the wall is at the number of inputs the squeezed model tells apart, not at the number of points (**measured**, 79 of 80 runs). Which squeeze is worst at a fixed size was not predicted correctly.
- **Random weights.** Depth makes a tanh network with large random weights more squiggly (1, 7 and 57.5 crossings at the depths 2, 8 and 16) and leaves a ReLU network at its usual start as it is (**measured**).
- **What to do.** Tune one scale, not two. Do not judge a squeeze by the loss at the start.
  Put the target's frequencies at small multiples of the squeeze, count the inputs the
  model can still tell apart, and count the robustness you pay.

## Our contributions

No new theorem: the five theorems are known facts about rescaling the input, and what is added
is their Lean proofs, some measurements and one failed prediction.

- **Negative result.** The prediction that, with 16 weights, the squeeze with the largest test
  error is the one whose number of distinct inputs is nearest to 16, in at least 14 of 20
  draws: it was so in 10. **failed**.
- **New proof in Lean.** On inputs drawn uniformly on the circle, a squeezed model trains in law as the model trains on the target without the squeeze (`on_random_inputs_a_squeeze_changes_the_target_and_not_the_law_of_training`); the fact behind it, that a whole multiple of a uniform angle is uniform, is classical. **proved**.
- **New measurement.** The peak of double descent on 16 points was 743 on a grid of 240 and 0.39 on a grid of 20 (20 draws); the prediction that the number of points alone moves it by less than tenfold failed (about 500 times). **measured**.
- **New measurement.** After training, the median smallest class-changing move at squeeze 16 was 0.84 to 1.10 of that at squeeze 1 over 18 cells (two data sets, three networks, three seeds). **measured**.
- **Negative result.** "A squeezed model starts nearer, so it learns faster" is false in
  general: a squeeze can make two inputs with different labels collide, and then the loss has a
  floor that no weights get under. **proved**.
- **New measurement.** On gridded inputs the test error of a squeezed Fourier series peaked
  within 2 of the number of inputs the squeezed model can tell apart, not of the number of
  points, in 79 of 80 runs (four squeezes, 20 draws of the inputs). **measured**.
- **New proof in Lean.** The effect of an input rescaling on the covering radius, the Lipschitz
  constant, the one-point marginals and what a Fourier series can learn; the proofs checked by
  Lean (`squiggly_line_theorem_general`,
  `squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide`) were
  written for this book. **proved**.
- **Known.** Rescaling the input of a model is the same as rescaling its data, and it is the
  scale of random Fourier features, the `ω₀` of a sine layer and the inverse length scale of a
  kernel.
- **Known.** Aliasing, the per-direction convergence rates of gradient descent on a linear model
  (spectral bias), and growth of complexity with depth in tanh networks with large random
  weights (Poole and others, 2016; Raghu and others, 2017).

## Bibliography

- [@tancik2020fourier]
- [@sitzmann2020implicit]
- [@rahaman2019spectral]
- [@poole2016exponential]
- [@raghu2017expressive]
- [@hanin2019few]

Previous: [What the loss cannot see](../the-blind-loss/README.md) · Next: [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)
