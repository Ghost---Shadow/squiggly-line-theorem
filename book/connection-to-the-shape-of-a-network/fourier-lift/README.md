# The Fourier lift: Fourier features, position signals and convolution

**Proofs:** [`FourierLift.lean`](../the-lift/FourierLift.lean), [`RandomFourier.lean`](../the-lift/RandomFourier.lean), [`KernelSpectrum.lean`](../../fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean), [`HalvingTime.lean`](HalvingTime.lean), [`FourierLimits.lean`](FourierLimits.lean).
**Experiments:** [`fourier_lift.ipynb`](fourier_lift.ipynb), with the [predictions](PREDICTIONS-fourier-lift.md) and [those for the halving theorems](PREDICTIONS-fourier-lift-proved-theorems.md), each written before its run.
**In the repository:** the pages [The lift](../the-lift/README.md) and [Position embeddings](../position-embeddings/README.md), and the chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md).

> **Why it matters.** The frequencies given to a model decide how steep it can be and what it learns
> first.
>
> **Where it fits.** A use of the lift of [The lift](../the-lift/README.md) on position signals and
> convolution. [Radial basis functions: the width of a bump is its slope](../radial-basis/README.md) is
> next.

> Feed a model sines and cosines of its input, not the input itself. The
> frequencies you pick set three things: how steep the model can be, how
> far apart two inputs must be before it treats them as different, and in
> what order it learns. Pick them too low and the detail is out of reach.
> Pick them too high and the curve can go wrong between the training points.

**How to read this page.** Section 1 shows the problem and Section 2 fixes the
words. Section 3 is an example you can do by hand. Sections 4 to 11 are the
theorems, one at a time: the statement in plain words and in Lean, the idea of
the proof, and a graph of measured numbers. The one with the most behind it
comes first. Section 12 says how to choose the frequencies. If you only want
that, read Sections 3 and 12.

**Prerequisites.** You need the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md) and
[The kernel](../../why-networks-obey-it/the-kernel/README.md), and the page [The lift](../the-lift/README.md) helps.

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured**
(in the notebook), **argued** (a reason in words), **recollected** (from the
literature, not checked here) or **open**. All measurements here use one seed
unless a line says otherwise.

## 1. The phenomenon

A plain network fed raw coordinates draws blurry pictures. Fed sines and
cosines of the coordinates at many frequencies, it draws sharp ones
(**recollected**: Tancik et al. 2020 [@tancik2020fourier]; Mildenhall et al. 2020 [@mildenhall2020nerf]).
The second paper is NeRF, a network that draws a 3D scene. It feeds each
coordinate through sines and cosines whose frequencies double from one to the
next, and calls this a **positional encoding** (**recollected**). Networks are
also reported to learn low frequencies before high ones, which is called
**spectral bias** (**recollected**: Rahaman et al. 2018 [@rahaman2019spectral]).

Here is the same thing small. The target is a slow wave (1 cycle over the
inputs) plus a fast wave (12 cycles). A ReLU network with two hidden layers of
128 units is trained on 256 points for 2000 Adam steps.

![Four panels. Top: a network fed the raw coordinate follows the slow wave and misses the fast one; its missing share of the slow wave falls to near zero while that of the fast wave stays near one. Bottom: the same network fed 64 random Fourier features lies on the target, and both missing shares fall to zero.](raw-coordinate-learns-the-slow-wave-first.png)

With the raw coordinate, after 500 steps 0.4% of the slow wave was still
missing and 98% of the fast one (97% after 2000 steps). Its mean squared error
between the training points was 0.48. With 64 random frequencies in front of
the same network it was 0.000015 (**measured**, one seed, one target). Both
predictions written before the run held.

In the terms of this book the reason is one line. Nearness is bought with
slope, and slope is tilt times stretch. The network's own weights supply only
so much tilt in the time it trains. The Fourier features supply stretch for
free (**argued** from Theorem 3).

## 2. Setting and notation

**The lift.** Wind the input round a circle: `x ↦ (cos(w·x), sin(w·x))`. The
number `w` is the **frequency**, measured in radians per unit of input. A wave
that completes `c` cycles over an input range of length 1 has `w = 2π·c`.

**The model.** Lift the input, then take a flat plane over the circle: two
weights `(a, b)`. With several frequencies, each gets its own circle and its own
two weights, and a **size** (amplitude) that multiplies its two features. Here
this is called the **Fourier series lift**. The model is linear in its weights.

**The kernel** of two inputs is the overlap (dot product) of their lifted
points. A **wave read at the inputs** is the list of values of `cos(k·x)` or
`sin(k·x)` at the training inputs. Its **strength** is the number the kernel
multiplies it by (its eigenvalue).

**Reading the Lean.** `LIFT_BY_FOURIER frequency` is the circle.
`LIFT_BY_FOURIER_SERIES frequency_count amplitude` is the series.
`GET_LIFT_KERNEL features x y` is the kernel. `LipschitzWith L f` says `f`
never changes by more than `L` times the change of its input.

## 3. An example by hand

Three small calculations. The first panel of the diagram is the first one.

![A schematic diagram in three panels, drawn by the notebook from the numbers of this section. Left: the unit circle with the lifted points of inputs 0 and 0.5 at frequency 3 joined by a chord of length 1.363, against an arc of 1.5. Middle: a wave of frequency 1 and size 1 and a wave of frequency 2 and size 0.5, with their values at 8 inputs. Right: the share of error left after each gradient step, falling to a fifth at once for the slow wave and by a fifth per step for the fast one.](the-lift-by-hand-diagram.png)

*A diagram, drawn by the section "Diagrams" of [`fourier_lift.ipynb`](fourier_lift.ipynb) from the numbers below.*

**The stretch.** Take `w = 3` and inputs 0 and 0.5. They go to `(1, 0)` and
`(cos 1.5, sin 1.5) = (0.071, 0.997)`. The straight distance between these two
points (the chord) is 1.363. It is below `3 × 0.5 = 1.5`, the arc. The kernel of
the two inputs is `cos 1.5 = 0.071`.

**The slope.** Take weights `(3, 4)`. The wave is `3·cos 3x + 4·sin 3x`. The
size of the weights is 5, so no slope is above `5 × 3 = 15`.

**The order of learning.** Take 8 inputs evenly spaced over one period, size 1
at frequency 1 and size 0.5 at frequency 2. The strengths are `8/2 × 1² = 4` and
`8/2 × 0.5² = 1`. Run gradient descent with learning rate 0.2. Each step
multiplies the error along the slow wave by `1 − 0.2 × 4 = 0.2`, and along the
fast wave by `1 − 0.2 × 1 = 0.8`. Half of the slow error is gone after 1 step,
half of the fast one after 4. After 10 steps the slow wave has `0.0000001` of
its error left and the fast one `0.11`.

Halving a size made that frequency four times weaker.

## 4. Theorem 1: each frequency is learned at its own rate

*In plain words:* put training inputs evenly over one period, with every frequency
of the lift below half the number of inputs. Then each wave read at them is learned on its own, and each step of gradient descent multiplies
its error by `1 − learning_rate × strength`, where the strength is half the
number of inputs times the square of the wave's size.

[`KernelSpectrum.lean`](../../fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean).
**Rests on 11 theorems of the repository:** `one_step_shrinks_one_direction`, `each_direction_runs_on_its_own_clock`, `gradient_step_changes_residual_by_the_kernel`, `evenly_sampled_wave_sums_to_zero`, `sampled_waves_of_different_frequencies_do_not_overlap`, `gap_kernel_stretches_each_sampled_wave`, `output_at_one_input_is_overlap_with_weights`, `adjoint_of_predictor_sums_the_lifts`, `kernel_of_predictor_in_coordinates`, `fourier_direction_is_stretched`, `kernel_is_symmetric`.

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

*Read aloud:* after `step_count` steps, the error along the wave of this
frequency is its starting error times one fixed factor to the power of the step
count.

**Why it is true.** A wave read at evenly spaced inputs, pushed through the
kernel, comes out as the same wave times a number (Theorem 2). So a gradient
step changes the error along that wave by the same share every time, and no
other wave is touched.

![Two panels of the share of error left against gradient steps, on a log scale, for frequencies 1, 2, 4, 8 and 15. Evenly spaced inputs: straight lines with the formula's dots on them. Inputs moved a little: the lines bend and leave the dots.](low-frequencies-are-learned-first.png)

*64 inputs, sizes `1/k` for frequency `k` up to 15, 500 steps. The gap between
gradient descent and the formula was at most `4.7e-15`. Half of the error was
gone after 1 step at frequency 1, 12 steps at frequency 4 and 173 at frequency
15. The control, the inputs moved by up to 0.3 of the spacing, was off by 0.20
(**measured**).*

> **Key takeaway.** With sizes that fall with frequency, low frequencies are learned first. The sizes you pick are the learning schedule. Theorem 13 says how long each one takes.

## 5. Theorem 2: a sampled wave is only stretched by the kernel

*In plain words:* read a cosine or sine at the evenly spaced inputs and apply
the kernel to that list. You get the same list times
`input_count / 2 × size²`, as long as every frequency of the lift is below half
the number of inputs.

[`KernelSpectrum.lean`](../../fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean).
**Rests on 8 theorems of the repository:** `evenly_sampled_wave_sums_to_zero`, `sampled_waves_of_different_frequencies_do_not_overlap`, `gap_kernel_stretches_each_sampled_wave`, `output_at_one_input_is_overlap_with_weights`, `adjoint_of_predictor_sums_the_lifts`, `kernel_of_predictor_in_coordinates`, `fourier_direction_is_stretched`, `fourier_series_kernel_sees_only_the_gap`.

```lean
theorem fourier_series_direction_is_stretched
    (input_count : ℕ)
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ)
    (frequency : ℕ)
    (phase : ℝ)
    (frequencies_below_half_count : 2 * frequency_count < input_count)
    (frequency_pos : 1 ≤ frequency)
    (frequency_le_count : frequency ≤ frequency_count) :
    let input_at := fun index : ℕ => 2 * PI * index / input_count
    let lifted_inputs := fun index : Fin input_count =>
      LIFT_BY_FOURIER_SERIES frequency_count amplitude (input_at index)
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let wave : EuclideanSpace ℝ (Fin input_count) :=
      WithLp.toLp 2 fun i => cos (frequency * input_at (i : ℕ) - phase)
    let kernel_image := predict (adjoint predict wave)
    let stretched_wave :=
      (input_count / 2 * amplitude frequency ^ 2) • wave  -- the strength of the direction
    kernel_image = stretched_wave := by
```

*Read aloud:* the kernel sends the sampled wave to its strength times itself.

**Why it is true.** A wave read at points that go round a whole number of turns
sums to zero. So two sampled waves of different frequencies do not overlap, and
a wave overlaps itself by half the number of inputs. The kernel is a sum over
frequencies, so only the wave's own frequency survives. This needs the
frequencies below half the number of inputs: above that, a fast wave read at the
inputs looks exactly like a slower one.

![Strength against frequency on a log scale. The 15 measured points lie on the line 32 over k squared. The crosses of a lift with 40 frequencies lie on the line up to about 23 and then rise above it, past the dotted line at half of 64 inputs.](each-wave-has-its-own-strength.png)

*64 inputs, sizes `1/k`. The relative gap was at most `2.0e-13`. The control,
40 frequencies, breaks the condition: the strengths from frequency 24 up are off,
by up to 2.8 times the predicted value, because frequency 24 and frequency 40 look the same at 64
inputs (**measured**).*

> **Key takeaway.** Keep the top frequency below half the number of samples in one period, and each frequency has its own clean strength.

### Aliasing

```lean
theorem sampled_wave_is_the_same_at_frequencies_a_multiple_of_the_count_apart
    {input_count : ℕ}
    (input_count_pos : 0 < input_count)
    (frequency turns : ℤ)
    (phase : ℝ)
    (index : ℕ) :
    let input := 2 * π * index / input_count
    let wave := cos (frequency * input - phase)
    cos ((frequency + turns * input_count : ℤ) * input - phase) = wave
      ∧ cos ((turns * input_count - frequency : ℤ) * input + phase) = wave := by
```

*Why it is true.* At the inputs `2π i / count` the extra angle is a whole number of turns.

## 6. The slope that the frequencies buy

### Theorem 3 (a wave is no steeper than its size times its frequency)

*In plain words:* the output of one circle changes by at most the length of the
two weights times the frequency, per unit of input.

[`FourierLift.lean`](../the-lift/FourierLift.lean).
**Rests on 5 theorems of the repository:** `lifted_model_changes_at_most_weight_size_times_lift_distance`, `lifted_model_slope_is_at_most_tilt_times_stretch`, `fourier_kernel_is_cosine_of_the_gap`, `squared_distance_of_fourier_lifts_is_a_chord`, `fourier_lift_stretches_at_most_by_its_frequency`.

```lean
theorem wave_slope_is_at_most_size_times_frequency
    (frequency : ℝ)
    (weights : CosineSinePair) :
    let slope_limit := ‖weights‖₊ * ‖frequency‖₊  -- tilt of the plane times stretch of the lift
    let wave        :=
      EVALUATE_LIFTED_MODEL (LIFT_BY_FOURIER frequency) weights
    LipschitzWith slope_limit wave :=
```

*Read aloud:* the wave's slope limit is the tilt of the plane times the stretch of the lift.

**Why it is true.** A flat plane changes by at most its tilt times the distance
moved on the plane (the Cauchy-Schwarz inequality). The lift moves two inputs
apart by at most the frequency times their gap (Theorem 4). Multiply.

![Measured steepest slope against the bound for 1000 random weight pairs: the dots with the bound size times 3 lie on the diagonal; the grey dots, with the bound taken as the larger weight times 3, lie above it.](a-wave-is-no-steeper-than-size-times-frequency.png)

*1000 random weight pairs at frequency 3. The steepest slope divided by the
bound was between 0.99999995 and 1: for one wave the bound is reached. The
control, the larger of the two weights in place of their length, was broken by
up to 1.41 times (**measured**).*

> **Key takeaway.** To double the steepness a model can reach, double the frequency or double the weights.

### Theorem 4 (the lift stretches by at most its frequency)

*In plain words:* two inputs never land further apart on the circle than the
frequency times their gap.

[`FourierLift.lean`](../the-lift/FourierLift.lean).
**Rests on 2 theorems of the repository:** `fourier_kernel_is_cosine_of_the_gap`, `squared_distance_of_fourier_lifts_is_a_chord`.

```lean
theorem fourier_lift_stretches_at_most_by_its_frequency
    (frequency : ℝ) :
    let slope_limit := ‖frequency‖₊             -- the size of the frequency, kept as a number that is not negative
    let features    := LIFT_BY_FOURIER frequency
    LipschitzWith slope_limit features := by
```

*Read aloud:* the Fourier lift has slope limit the size of its frequency.

**Why it is true.** The distance between two lifted points is a chord of the
unit circle, and a chord is never longer than its arc, which is the turn
`|w| × gap`.

![Distance between lifted points against the gap between inputs, frequency 3. The measured dots form arches that stay under the line 3 times the gap; a circle of radius 2 gives arches that cross above that line.](the-lift-never-stretches-more-than-its-frequency.png)

*100,000 random pairs: the largest ratio to the bound was 1.000. The control, a
circle of radius 2, reached 2.000 (it is the measured distance doubled, so it
could not have come out otherwise and is not evidence). For pairs with `|w| × gap = 0.1` the ratio was
0.9996, so the bound is nearly reached by near inputs (**measured**). Only "at
most" is proved.*

> **Key takeaway.** The frequency is the stretch. Near inputs are pulled apart by almost exactly that factor, and no pair by more.

**With many frequencies** the stretch is the root of the sum of the squared (size × frequency)
(**proved**, both that the lift never moves faster and that no smaller number works). The file
is [`FourierLimits.lean`](FourierLimits.lean).

```lean
theorem series_lift_stretches_at_most_by_the_root_of_the_summed_squares :
    let slope_limit : ℝ≥0 := ⟨GET_SERIES_LIFT_SLOPE frequency_count amplitude, sqrt_nonneg _⟩
    LipschitzWith slope_limit (LIFT_BY_FOURIER_SERIES frequency_count amplitude) := by
```

```lean
theorem no_smaller_slope_limit_fits_the_series_lift
    {slope_limit : ℝ≥0}
    (slope_is_bounded :
      LipschitzWith slope_limit (LIFT_BY_FOURIER_SERIES frequency_count amplitude)) :
    GET_SERIES_LIFT_SLOPE frequency_count amplitude ≤ slope_limit := by
```

There is also a lower bound: while the fastest circle has turned by at most half a turn, the
lifted points are at least `2 / π` times the slope times the gap apart.

```lean
theorem series_lift_moves_at_least_two_over_pi_of_its_slope_within_half_a_turn
    {input other_input : ℝ}
    (within_half_a_turn : frequency_count * |input - other_input| ≤ π) :
    let lifted := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let slope := GET_SERIES_LIFT_SLOPE frequency_count amplitude
    2 / π * slope * dist input other_input ≤ dist (lifted input) (lifted other_input) := by
```

*Why it is true.* The squared distance is a sum of squared chords. A chord is at most its arc,
and at least `2 / π` of it up to half a turn (Jordan's inequality).

**Measured** for sizes 1 and frequencies 1 to `K`, `K` from 1 to 16: never above the bound,
and at least 0.9999999 of it for near inputs. At `K = 16` it is 38.7, well above the top
frequency 16.

![Largest measured stretch against the number of frequencies, on the curve of the root of the sum of squared frequencies, which rises far above the top frequency alone.](the-stretch-of-many-frequencies.png)

## 7. Random Fourier features

Instead of choosing the frequencies one by one, you can draw many of them at
random from a bell curve (**recollected**: Tancik et al. 2020 [@tancik2020fourier]
do this for coordinate networks). Its standard deviation, the **width**, is the
one number left to choose. The next two theorems say what it does.

### Theorem 5 (random frequencies give the bump kernel)

*In plain words:* average the kernel over frequencies drawn from a bell curve of
variance `σ²`. You get the bump `exp(−σ²·gap²/2)`. Two inputs are alike when
their gap is small against `1/σ`.

[`RandomFourier.lean`](../the-lift/RandomFourier.lean).
**Rests on 2 theorems of the repository:** `fourier_kernel_is_cosine_of_the_gap`, `average_cosine_under_a_bell_curve_is_a_bump`.

```lean
theorem random_fourier_kernel_is_the_bump_kernel
    (variance : ℝ≥0)
    (input other_input : ℝ) :
    let bell_curve     := gaussianReal 0 variance
    let average_kernel :=
      ∫ frequency,
        GET_LIFT_KERNEL (LIFT_BY_FOURIER frequency) input other_input
          ∂bell_curve
    let gap            := input - other_input
    let bump           := Real.exp (-(variance * gap ^ 2) / 2)  -- the radial basis kernel at distance `gap`
    average_kernel = bump := by
```

*Read aloud:* the average Fourier kernel is the radial basis (Gaussian) kernel.

**Why it is true.** Each frequency gives the kernel `cos(w·gap)` (Theorem 8).
The average of that over the bell curve is the bump (Theorem 6).

**By hand.** With `σ = 4`, a gap of 0.25 has kernel `exp(−0.5) = 0.61`. A gap of
0.75 has `exp(−4.5) = 0.011`: the model hardly links the two.

![Kernel against gap. The average over 100,000 random frequencies lies on the Gaussian bump; the average over 64 frequencies follows it roughly and wanders at large gaps; frequencies with four times the variance give a bump half as wide.](random-frequencies-average-to-a-bump.png)

*Variance 16. With 100,000 frequencies the gap to the bump was at most 0.0009.
With 64 it was up to 0.18. The control, variance 64, was off by 0.48
(**measured**, one draw).*

> **Key takeaway.** The width of the bell curve sets how near two inputs must be to be treated as alike. The theorem is about the average; a few features only come close.

### Theorem 6 (the average cosine under a bell curve is a bump)

*In plain words:* draw a frequency from the bell curve and take `cos(gap·w)`. On
average you get `exp(−variance·gap²/2)`.

[`RandomFourier.lean`](../the-lift/RandomFourier.lean).
**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem average_cosine_under_a_bell_curve_is_a_bump
    (variance : ℝ≥0)
    (gap : ℝ) :
    let bell_curve     := gaussianReal 0 variance
    let average_cosine := ∫ frequency, Real.cos (gap * frequency) ∂bell_curve
    let bump           := Real.exp (-(variance * gap ^ 2) / 2)  -- the Gaussian characteristic function at `gap`
    average_cosine = bump := by
```

*Read aloud:* the mean cosine is the Gaussian bump.

**Why it is true.** This is the Fourier transform of the bell curve, which
probability calls the characteristic function. Mathlib has it; the proof takes
its real part.

![Left: the average cosine under a bell curve lies on the bump, while frequencies spread evenly over an interval give a curve that rings below zero. Right: the distance from the bump, about 1e-16 for the bell curve and about 0.1 for the even spread.](average-cosine-under-a-bell-curve.png)

*Computed by quadrature (a weighted sum over 200 frequencies): gap at most
`7e-16`. The control, frequencies spread evenly with the same variance, was off
by 0.26 (**measured**).*

> **Key takeaway.** The bump comes from the bell curve. Another spread of frequencies gives another kernel, some of them ringing.

### How far a finite number of features can be out

*In plain words:* with `D` independent random frequencies the variance of the average kernel is
at most `1 / D`.

```lean
theorem variance_of_the_average_of_independent_random_cosines_is_at_most_one_over_the_count
    {Outcomes : Type*} [MeasurableSpace Outcomes]
    (probability : Measure Outcomes) [IsProbabilityMeasure probability]
    {count : ℕ}
    (count_pos : 0 < count)
    (frequencies : Fin count → Outcomes → ℝ)
    (frequencies_measurable : ∀ j, Measurable (frequencies j))
    (independent : Pairwise fun j other => frequencies j ⟂ᵢ[probability] frequencies other)
    (gap : ℝ) :
    let average_kernel : Outcomes → ℝ := fun outcome =>
      (∑ j, cos (frequencies j outcome * gap)) / count
    variance average_kernel probability ≤ 1 / count := by
```

*Why it is true.* Each cosine is between -1 and 1, so its variance is at most one, and the
variances of independent terms add. For 64 features the standard deviation is at most 0.125.

### Inputs with several coordinates

```lean
theorem random_vector_frequencies_give_the_bump_of_the_length_of_the_gap
    {Coordinates : Type*} [Fintype Coordinates]
    (variance : ℝ≥0)
    (gap : Coordinates → ℝ) :
    let bell_curve := gaussianReal 0 variance
    let frequency_law := Measure.pi fun _ : Coordinates => bell_curve
    let average_kernel := ∫ frequencies, cos (∑ i, frequencies i * gap i) ∂frequency_law
    let squared_length := ∑ i, gap i ^ 2
    average_kernel = exp (-(variance * squared_length) / 2) := by
```

*Why it is true.* With one independent bell-curve frequency for each coordinate,
`exp(i × Σ frequency × gap)` is a product of independent factors, and each averages to the bump
of its own gap.

## 8. Position signals

A transformer is told where each token sits by adding sines and cosines of its
position, at several frequencies (**recollected**: Vaswani et al. 2017 [@vaswani2017attention]).
That is the Fourier lift applied to position.

### Theorem 7 (the kernel of a Fourier series sees only the gap)

*In plain words:* with many frequencies, the overlap of two inputs is a sum of
cosines of their gap, one per frequency, weighted by the squared size.

[`KernelSpectrum.lean`](../../fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean).
**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem fourier_series_kernel_sees_only_the_gap
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ)
    (input : ℝ)
    (other_input : ℝ) :
    let features := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let kernel   := inner ℝ (features input) (features other_input)
    let gap      := input - other_input
    let sum_of_cosines := ∑ k ∈ Icc 1 frequency_count,
      amplitude k ^ 2 * cos (k * gap)
    kernel = sum_of_cosines := by
```

*Read aloud:* the kernel is the sum of squared sizes times cosines of frequency times gap.

**Why it is true.** `cos a · cos b + sin a · sin b = cos(a − b)`, once for each
frequency. The same fact for position signals is
`position_overlap_equals_sum_of_cosines_of_the_gap`, on the page
[Position embeddings](../position-embeddings/README.md).

![Kernel against the gap between inputs. With cosines and sines every dot lies on one curve. With cosines only the dots scatter.](series-kernel-depends-only-on-the-gap.png)

*15 frequencies, 1000 random pairs: gap to the formula at most `9e-16`. The
control, without the sine features, was off by up to 1.20 (**measured**).*

> **Key takeaway.** Use the cosine and the sine of each frequency. With both, the kernel depends on the gap alone.

### Theorem 8 (for one frequency the kernel is the cosine of the turn)

*In plain words:* the overlap of two lifted inputs is `cos(w·(x − y))`.

[`FourierLift.lean`](../the-lift/FourierLift.lean).
**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem fourier_kernel_is_cosine_of_the_gap
    (frequency : ℝ)
    (input : ℝ)
    (other_input : ℝ) :
    let features := LIFT_BY_FOURIER frequency
    let kernel   := GET_LIFT_KERNEL features input other_input
    let gap      := input - other_input
    let cosine_of_the_turn := Real.cos (frequency * gap)  -- two arrows of length 1 overlap by the cosine of the angle between them
    kernel = cosine_of_the_turn := by
```

*Read aloud:* two arrows of length 1 overlap by the cosine of the angle between them.

**Why it is true.** The same angle-difference formula as above.

![Kernel against frequency times gap: the measured dots lie on a cosine; a lift whose sine part turns twice as fast scatters.](the-kernel-is-the-cosine-of-the-turn.png)

*1000 random frequencies and pairs: gap at most `7e-15`. The control, the lift
`(cos wx, sin 2wx)`, was off by up to 1.56 (**measured**).*

So an attention head that scores by this kernel attends by relative position
(**argued** from the two kernel theorems; no attention head is modelled here).
Moving along the sequence by `d` turns every lifted point through the same angle
`w·d` (**recollected**: the angle-addition formulas), which is what rotary
position signals use directly (**recollected**: Su et al. 2021 [@su2021roformer]).
The rotary score is treated on the page [Position embeddings](../position-embeddings/README.md).

> **Key takeaway.** A sine and cosine position signal compares two places by how far apart they are.

## 9. Convolution

A kernel that depends only on the gap gives a learner that does not care where
things are.

### Theorem 9 (shift the data and the question and no answer changes)

*In plain words:* if the kernel ignores a common shift, then shifting every
training input and the question by the same amount gives the same answer, for a
model whose weights are built from the training inputs with fixed coefficients.

[`FourierLift.lean`](../the-lift/FourierLift.lean).
**Rests on 1 theorem of the repository:** `kernel_trick`.

```lean
theorem shifting_data_and_question_changes_no_answer
    (features : FeatureMap Inputs Weights)
    (kernel_ignores_shift :
      ∀ shift input other_input,
        GET_LIFT_KERNEL features (input + shift) (other_input + shift)
          = GET_LIFT_KERNEL features input other_input)
    (examples : Finset Examples)
    (data_inputs : InputPerExample Examples Inputs)
    (coefficients : NumberPerExample Examples)
    (input : Inputs)
    (shift : Inputs) :
    let shifted_weights :=
      ∑ i ∈ examples, coefficients i • features (data_inputs i + shift)  -- weights built from the shifted data
    let weights :=
      ∑ i ∈ examples, coefficients i • features (data_inputs i)   -- weights built from the data as it was
    let shifted_answer :=
      EVALUATE_LIFTED_MODEL features shifted_weights (input + shift)
    let answer := EVALUATE_LIFTED_MODEL features weights input
    shifted_answer = answer := by
```

*Read aloud:* the answer from the shifted data at the shifted question equals the old answer.

**Why it is true.** By the kernel trick the answer is a sum of kernels between
the question and the training inputs. Each of those kernels ignores the shift.
This holds for any lift with such a kernel. Note what is held fixed: the
coefficients.

![Change of the answer against the shift: flat at zero with cosines and sines, large and wavy with cosines only.](shifting-data-and-question-changes-no-answer.png)

*20 training inputs, 200 shifts: change at most `2.7e-15`. The control, cosines
only, changed by up to 5.8 (**measured**).*

A convolution layer builds this in by using the same weights at every place
(**recollected**: LeCun et al. 1989). In the terms used here it is a choice of
lift whose kernel sees only gaps (**argued**). The layer itself is on the page
[Convolution, stride and upsampling](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md).

> **Key takeaway.** A gap-only kernel gives a model that behaves the same everywhere.

## 10. Three small facts underneath

### Theorem 10 (two lifted inputs are a chord apart)

*In plain words:* the squared distance on the circle is `2 − 2·cos(w·gap)`.

[`FourierLift.lean`](../the-lift/FourierLift.lean).
**Rests on 1 theorem of the repository:** `fourier_kernel_is_cosine_of_the_gap`.

```lean
theorem squared_distance_of_fourier_lifts_is_a_chord
    (frequency : ℝ)
    (input : ℝ)
    (other_input : ℝ) :
    let lifted_input     := LIFT_BY_FOURIER frequency input
    let lifted_other     := LIFT_BY_FOURIER frequency other_input
    let squared_distance := ‖lifted_input - lifted_other‖ ^ 2
    let gap              := input - other_input
    let squared_chord    := 2 - 2 * Real.cos (frequency * gap)  -- law of cosines, two sides of length 1: 1 + 1 - 2 cos(angle)
    squared_distance = squared_chord := by
```

*Read aloud:* the squared distance upstairs is the squared chord of the unit circle.

**Why it is true.** It is the law of cosines: `1 + 1 − 2 × the overlap`.

![Squared distance between lifted points against frequency times gap: measured dots on the curve 2 minus 2 cosine; the squared arc rises out of the frame.](lifted-inputs-are-a-chord-apart.png)

*1000 random cases: gap at most `1.4e-14`. The control, the squared arc, is off
without limit (**measured**).*

> **Key takeaway.** Inputs a whole turn apart land on the same point: one frequency cannot tell them apart.

### Theorem 11 (a shift leaves the Fourier kernel as it was)

*In plain words:* move both inputs by the same amount and their overlap stays.

[`FourierLift.lean`](../the-lift/FourierLift.lean).
**Rests on 1 theorem of the repository:** `fourier_kernel_is_cosine_of_the_gap`.

```lean
theorem fourier_kernel_does_not_change_under_a_shift
    (frequency : ℝ)
    (shift : ℝ)
    (input : ℝ)
    (other_input : ℝ) :
    let features       := LIFT_BY_FOURIER frequency
    let shifted_kernel :=
      GET_LIFT_KERNEL features (input + shift) (other_input + shift)
    let kernel         := GET_LIFT_KERNEL features input other_input
    shifted_kernel = kernel := by
```

*Read aloud:* the kernel of the shifted pair is the kernel of the pair.

**Why it is true.** The gap does not change, and the kernel is a function of the gap.

![Change of the kernel against the shift: zero with cosine and sine, spread between -1 and 1 with cosine only.](a-shift-leaves-the-kernel-as-it-was.png)

*1000 shifts: change at most `5.9e-15`. The control, cosine only, changed by up
to 1.00 (**measured**).*

> **Key takeaway.** This is the property Theorem 9 asks for.

### Theorem 12 (a flat plane over the circle is a wave)

*In plain words:* two weights over the circle draw `a·cos(w·x) + b·sin(w·x)`.

[`FourierLift.lean`](../the-lift/FourierLift.lean).
**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem flat_plane_over_the_circle_is_a_wave
    (frequency : ℝ)
    (cosine_weight : ℝ)
    (sine_weight : ℝ)
    (input : ℝ) :
    let features := LIFT_BY_FOURIER frequency
    let weights : CosineSinePair := !₂[cosine_weight, sine_weight]
    let output   := EVALUATE_LIFTED_MODEL features weights input
    let angle    := frequency * input
    let wave     :=
      cosine_weight * Real.cos angle + sine_weight * Real.sin angle  -- the dot product of the weights with (cos, sin)
    output = wave := by
```

*Read aloud:* the model on the Fourier lift is a wave of that frequency.

**Why it is true.** Write out the dot product.

![Two panels. A wave of frequency 3 with a phase is matched exactly by two weights on the circle of frequency 3; a wave of frequency 3.3 is not.](a-flat-plane-over-the-circle-is-a-wave.png)

*A wave of frequency 3, amplitude 2 and phase 1.1 was fitted with vertical error
at most `2.2e-15`; this is close to true by construction, since the target is a sum
of the two features. The control, a wave of frequency 3.3, was missed by up to 1.72
(**measured**).*

> **Key takeaway.** The two weights choose the height and the phase. The frequency is fixed before training.

## 11. How long halving takes

### Theorem 13 (the halving time is between `1/(2·rate)` and `log 2 / rate`)

*In plain words:* call `rate` the learning rate times the strength of a pattern,
at most 1. Each step multiplies the error along the pattern by `1 − rate`. To
halve it takes at least `1/(2·rate)` steps, and `log 2 / rate` steps (about
`0.7/rate`) are always enough.

[`HalvingTime.lean`](HalvingTime.lean).
**Rests on no other theorem of the repository**, only on Mathlib. The two halves:

```lean
theorem halving_the_error_takes_at_least_one_over_twice_the_rate
    {rate : ℝ}
    (rate_pos : 0 < rate)
    (rate_le_one : rate ≤ 1)
    {step_count : ℕ}
    (error_is_halved : (1 - rate) ^ step_count ≤ 1 / 2) :
    let fewest_steps := 1 / (2 * rate)
    fewest_steps ≤ step_count := by
```

```lean
theorem log_two_over_the_rate_steps_halve_the_error
    {rate : ℝ}
    (rate_pos : 0 < rate)
    (rate_le_one : rate ≤ 1)
    {step_count : ℕ}
    (enough_steps : log 2 / rate ≤ step_count) :
    let share_left := (1 - rate) ^ step_count
    share_left ≤ 1 / 2 := by
```

*Read aloud:* if the share left is at most a half, the step count is at least
`1/(2·rate)`; if the step count is at least `log 2 / rate`, the share left is at
most a half.

**Why it is true.** The lower bound is Bernoulli's inequality: `(1 − rate)^steps`
is at least `1 − steps × rate`, so it cannot reach a half before `steps × rate`
does. The upper bound is `1 − rate ≤ exp(−rate)`: after `log 2 / rate` steps the
share is at most `exp(−log 2) = 1/2`.

**What it says about waves.** By Theorem 1, a wave of size `a` on evenly spaced
inputs has `rate = learning_rate × input_count / 2 × a²`. So the halving time
grows as `1/a²`, up to the factor between the two bounds: a wave ten times weaker
takes about ten times as long. The bounds alone say between `10 / (2·log 2) = 7.2`
and `20·log 2 = 13.9` times. With sizes `1/k`, the wave of frequency `k` needs of
the order of `k²` steps.

![Left: steps to halve the error against the rate on log scales; the measured line and the gradient descent dots stay in the band between the two bounds. Right: steps times rate stays between 0.5 and the upper bound rounded up, at about 0.69 for small rates, and crosses both dashed lines of the wrong claims.](the-halving-time-lies-between-two-bounds.png)

*200 rates from `1e-4` to 1, and the 15 waves of the run of Theorem 1. No halving
step was outside `1/(2·rate)` and `log 2 / rate` rounded up; the smallest
`steps × rate` was 0.52, and for rates up to 0.01 it averaged 0.694, close to
`log 2`. Both wrong claims, at least `1/rate` steps and `log 2 / (2·rate)` steps
are enough, were broken. Making the rate ten times smaller multiplied the step
count by 9.4 to 10.6 (**measured**).*

> **Key takeaway.** Halving time is about `0.7 / rate`. Ten times weaker is about ten times slower. Fourier features help by making fast waves strong patterns.

## 12. What to do with it: choosing the frequencies

1. **Fix the units first.** Scale each coordinate to a known range, such as 0 to
   1. A frequency means nothing without the unit of the input (**argued**).
2. **Write down the finest detail you need.** If its cycle is `period` long, its
   frequency is `F = 2π / period`. Lifts whose frequencies stop far below `F`
   cannot make slopes that steep without very large weights (**proved**,
   Theorems 3 and 4, for one wave).
3. **For random features, sweep the width in factors of 2 around `F`**, from
   about `F/4` to `4F`, and score on held-out points that lie between the
   training points (**measured** below).
4. **Read the two errors.** Training error high: the frequencies are too low.
   Training error tiny and held-out error high: too high (**measured**, the
   figure below).
5. **For a fixed list of frequencies on even samples, keep the top one below
   half the number of samples per period** (**proved** that below it each
   frequency is clean, Theorem 2; **measured** below that above it the fit can
   fail between the samples).
6. **Choose the sizes as a learning schedule.** On evenly spaced samples, halving
   the error of a wave takes about `0.7 / rate` steps, with `rate` proportional to
   `size²` (**proved**, Theorems 1 and 13, for a model linear in its weights and
   `rate` at most 1). Halving a size costs about four times the steps. Sizes `1/k` learn smooth parts first and leave
   fast ones for later, which helps with early stopping (**argued**). Equal
   sizes learn all of them at the same speed.
7. **Give each frequency a cosine and a sine** (**proved**, Theorem 7; without
   the sine the formula was **measured** to fail).
8. **Use enough random features.** The kernel theorem is about the average; 64
   frequencies were off by up to 0.18 (**measured**).

**The sweep, measured.** Target: a slow wave plus a faster one, top frequency
`F = 12π`. 64 random training points, 256 random frequencies, ridge penalty
`1e-6`, no noise, medians of 5 draws of the data and frequencies.

![Held-out and training error against the width of the bell curve divided by the top frequency, on log scales. Both are near 0.1 for narrow widths; at one half both drop sharply, the held-out error to 4e-8; wider than that the training error stays tiny while the held-out error climbs back to 0.5.](choosing-the-width-of-the-random-frequencies.png)

| width | `F/16` | `F/4` | `F/2` | `F` | `2F` | `4F` | `16F` |
|---|---|---|---|---|---|---|---|
| held-out error | 0.12 | 0.095 | **4.0e-8** | 7.1e-5 | 0.012 | 0.087 | 0.49 |
| training error | 0.11 | 0.014 | 1.6e-9 | 8.6e-10 | 1.0e-9 | 4.8e-11 | 1.0e-12 |

The prediction held: the best width was in `[F/4, F]`, and both `F/16` and `16F`
were millions of times worse. The best was `F/2`, one step from `F/4`, where the
error was still 0.095. So the low side is a cliff and the high side a slope: **if
in doubt, go somewhat higher** (**measured** on one smooth target without noise;
noise is **open**).

**Above half the samples, measured.** 16 even samples of `cos 3x`, sizes all 1,
nearest fit from zero. With frequencies up to 7 the error between the samples
was `4e-31`. With frequencies up to 15 the training error was still `6e-31`, but
the error between the samples was 0.250: at the 16 samples, `cos 13x` is equal
to `cos 3x`, and the nearest fit uses half of each.

![Two panels. With frequencies up to 7 the fit lies on the target. With frequencies up to 15 it passes through every training point and wiggles between them.](above-half-the-inputs-the-fit-wiggles-between-them.png)

## How this meets the squiggly line

This is the model of the first experiments and of the chapter [Travel](../../why-networks-obey-it/travel/README.md).
The frequency was the dial for squiggliness there. Here it has a precise
meaning: it is the stretch of the lift, and so the limit on slope per unit of
weight. A lift with a very high frequency can make a line that is squiggly
everywhere, including between the data points (**recollected**: the two papers
of Section 1 report noise when frequencies are set too high; **measured** in
Section 12).

## What is not shown

- **That near inputs reach the bound for one wave.** Proved for the lift (Section 6), not for
  the model with given weights.
- **That sharp pictures need the lift**, and any statement about a network's
  training time. Theorem 1 is for a model linear in its weights. The network
  result of Section 1 is one seed on one target.
- **Uneven samples.** Theorems 1 and 2 need evenly spaced inputs over one
  period and whole-number frequencies below half their count. The controls
  show they fail without that.
- **That frequencies above half the samples must hurt.** No theorem says so.
  One case is measured.
- **The best width.** No theorem picks it. The `F/2` of Section 12 is one
  target, no noise, one ridge penalty.
- **Inputs with several coordinates.** Only the average kernel of random frequencies is
  proved. The other theorems have one input number.
- **That the wave's steepest slope equals its weights' length times its
  frequency** is **measured** (Theorem 3), not proved.
- **The chance of a large error of a finite number of features.** The variance is bounded;
  no tail bound sharper than Chebyshev's is stated.
- **A convolution layer itself** is not modelled, only the property it is built
  to have.
- **An attention head** that scores by the Fourier kernel is not modelled.

## Run it yourself

```bash
"C:/ProgramData/miniconda3/python.exe" -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/fourier-lift/fourier_lift.ipynb
```

Any Python with numpy, torch and seaborn does. It runs on the CPU. It saves the
numbers to [`fourier_lift_results.json`](fourier_lift_results.json). All 14
checks passed, all 14 controls failed as they should, and all 6 hypotheses held.
Two of these are not evidence: the radius-2 control of Theorem 4 is true by
construction, and the fit of Theorem 12 is close to it.

## Check yourself

1. Sixteen evenly spaced inputs, a wave of frequency 3 with size 1/3, learning
   rate 0.9/8. How many steps remove half of its error?
2. You want two inputs 0.1 apart to have a kernel near 0.6 under random
   features. What width?
3. You have 100 evenly spaced samples of one period. What is the highest
   frequency you should put in the lift?
4. One wave has `rate = 0.01`. What is the fewest number of steps that could
   halve its error, and how many are sure to be enough?

**Answers.**

1. The strength is `16/2 × 1/9 = 0.89`. The factor is `1 − 0.9/8 × 0.89 = 0.9`.
   `0.9⁶ = 0.53` and `0.9⁷ = 0.48`, so 7 steps (Theorem 1).
2. `exp(−σ² × 0.01/2) = 0.6` gives `σ² = 102`, so `σ` is about 10 (Theorem 5).
3. 49, the largest whole number below half of 100 (Theorem 2).
4. At least `1/(2 × 0.01) = 50`; `log 2 / 0.01 = 69.3`, so 70 are enough
   (Theorem 13).

## Key takeaways

- **Theorem 1.** Each frequency is learned at its own rate, set by the square of its size.
- **Theorem 2.** On even samples each sampled wave has a clean strength, below half the sample count.
- **Theorem 3.** A wave is no steeper than its weights' length times its frequency.
- **Theorem 4.** The frequency is the most the lift stretches.
- **Theorem 5.** Random frequencies give the bump kernel on average; the width sets how near is near.
- **Theorem 6.** The average cosine under a bell curve is a bump.
- **Theorem 7.** With cosines and sines, the overlap depends only on the gap.
- **Theorem 8.** For one frequency it is the cosine of the turn.
- **Theorem 9.** A gap-only kernel gives the same answers wherever you move the problem.
- **Theorems 10 to 12.** The lift is a circle: distances are chords, shifts change no overlap, planes are waves.
- **Theorem 13.** Halving a pattern's error takes between `1/(2·rate)` and `log 2 / rate` steps.
- **Choosing frequencies.** Start near the top frequency of the detail you need, sweep by factors of 2, and score between the training points.

## Our contributions

No new results on this page: it restates Fourier features and spectral bias for linear models, with proofs in Lean and measurements.

- **New measurement.** With 256 random frequencies and no label noise, the held-out error was `4.0e-8`
  when the width of the frequency spread was half the top frequency of the target, against 0.12 at a
  sixteenth of it and 0.49 at sixteen times it (medians of 5 draws, one target). **measured**.
- **New proof in Lean.** For gradient descent on a Fourier series lift with evenly spaced inputs, each
  frequency's error shrinks at its own rate, and halving it takes between `1/(2·rate)` and
  `log 2 / rate` steps; the proofs checked by Lean (`fourier_spectral_bias`,
  `log_two_over_the_rate_steps_halve_the_error`) were written for this book. **proved**.
- **Known.** Fourier features and positional encoding (Tancik and others 2020; Mildenhall and others
  2020), spectral bias (Rahaman and others 2018), random Fourier features, and sinusoidal and rotary
  position signals (Vaswani and others 2017; Su and others 2021).

## Bibliography

- [@tancik2020fourier]
- [@mildenhall2020nerf]
- [@rahaman2019spectral]
- [@vaswani2017attention]
- [@su2021roformer]
