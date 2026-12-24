# Counting: why a model can draw six fingers

**Proofs:** [`Counting.lean`](../counting/Counting.lean), [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), [`HeatBackwards.lean`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/HeatBackwards.lean), [`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean).
**Experiments:** [`counting_six_fingers.ipynb`](counting_six_fingers.ipynb), with the predictions written before the first run in [`PREDICTIONS-counting.md`](PREDICTIONS-counting.md) and before the second in [`PREDICTIONS-counting-followup.md`](PREDICTIONS-counting-followup.md).
**In the repository:** the chapter [Counting](../counting/README.md) is the short version of the facts about counts.

> **Why it matters.** A count jumps, and a model of averages and limited slope cannot jump. That is a
> reason to expect miscounts.
>
> **Where it fits.** The full page behind [Counting](../counting/README.md). [Same kernel, same
> predictions](../same-kernel/README.md) follows.

> Image models miscount: a hand with six fingers, a horse with five legs. A count is a whole
> number that jumps. A model that averages training examples, or that is smooth, has trouble
> with a jump. An averaging step has most trouble when the count asked for is rare.
>
> This page proves what one denoising step does: it returns an average, which need not be a
> whole number, and a rare six is only visible to it when the noise is low. It then measures
> what a whole sampler does. The exact ideal denoiser does **not** miscount: it copies its
> training pictures. A small trained network does: 28.5% of its samples had a count that no
> training picture has. Two fixes we predicted would work **failed**.

**How to read this page.** Section 1 shows the mistake in a small network. Section 2 fixes
the words and Section 3 is an example you can do by hand. Sections 4 to 8 are the eight
theorems, each with the statement in plain words and in Lean, the idea of the proof and a
measured picture. Sections 9 and 10 measure whole samplers. Section 11 says what to do.

**Prerequisites.** **You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md),
[Attention](../../fundamentals-attention/attention/README.md) and
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).

**Markers.** **Proved**: a Lean theorem, named. **Measured**: a number from the notebook,
one seed. **Argued**: a reason in words or a formula not in Lean. **Recollected**: from the
literature, not checked here. **Open**: not known.

## 1. The mistake

Here is a picture that has nothing but a count. It has 16 slots. Each slot is lit (1) or
dark (0). The count is the number of lit slots, like fingers on a hand. A training set of
2,000 pictures has five lit slots in 90% and six in 10%. A small network is trained to
remove noise from these pictures, and then makes new pictures from pure noise, as image
diffusion models do (**recollected**: Ho, Jain and Abbeel 2020 [@ho2020denoising]).

| lit slots in the sample | 3 | 4 | **5** | **6** | 7 | 8 |
|---|---|---|---|---|---|---|
| share of the training pictures | 0 | 0 | 0.90 | 0.10 | 0 | 0 |
| share of 4,000 samples | 0.024 | 0.237 | 0.491 | 0.224 | 0.024 | 0.000 |

(**measured**). The samples look sharp: only 0.8% have a half-lit slot. But 28.5% have a
count that appears in no training picture. A picture can look right in every place and
still have the wrong number of things.

## 2. Words used

- **Denoiser.** A function that takes a noisy picture and a **noise level** and returns a
  guess at the clean one.
- **Ideal denoiser.** The best possible guess, for a training set, in mean squared error.
  It is an attention head over the training examples: each example gets a **share** (a
  softmax weight) that falls with its squared distance from the noisy input, and the output
  is the examples averaged with those shares. In Lean it is `DENOISE_IDEALLY`; `ATTEND` is
  attention and `APPLY_SOFTMAX` the softmax.
- **Read-out.** Any rule that looks at a picture and says a number, such as a finger count.
- **Slope limit** (Lipschitz constant). The most the output can change per unit change of
  the input.
- In the Lean statements, `Examples` is the list of training examples (it may hold the same
  picture twice), `Space` is the space the pictures live in, and `•` multiplies a point by a
  number.

## 3. An example by hand

**Two hands, equal distances.** Describe a hand by two numbers: its finger count and one
other feature. Hand A is `(5, 0)` and hand B is `(6, 2)`. The noisy input `(7.5, 0)` is at
distance 2.5 from A, since `7.5 - 5 = 2.5`, and at distance `√(1.5² + 2²) = 2.5` from B. So
the two shares are equal, and the ideal denoiser returns half of each: `(5.5, 1)`. A hand
with 5.5 fingers.

**A rare six.** Now keep one number, the count. There are nine hands with five fingers and
one with six. Put the input exactly on the six, at noise level 1. The six scores
`exp(0) = 1`. Each five is at distance 1 and scores `exp(-1/2) = 0.607`. The nine fives
together score `5.459`. So the six gets the share `1 / 6.459 = 0.155`, and the output is
`5.155`. Even at the six, the answer is five. With one five for one six the same sum gives
`5.622`.

![Diagram drawn by the notebook from the numbers of the example. Left: hand A at (5, 0), hand B at (6, 2) and the noisy input at (7.5, 0), both dashed distances 2.5, and the output, a star, at (5.5, 1). Right: two number lines from 5 to 6 with the input on the six; with one five for one six the output is 5.622, with nine fives for one six it is 5.155.](two-hands-and-a-rare-six.png)

*A diagram of the two examples, a schematic drawn by the section "Diagrams" of the
notebook.*

**The price of a jump.** A read-out says 5 for one picture and 6 for a picture at distance
0.2 from it. Its slope is at least `1 / 0.2 = 5`.

## 4. What training aims at

### Theorem 1. No other guess has a smaller weighted squared distance

[`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean)

*In plain words:* the output of the ideal denoiser is the guess with the least expected
squared error. If that guess is 5.155, then training with squared error aims at 5.155.

**Rests on 5 theorems of the repository:** `weighted_mean_is_the_best_single_guess`, `weighted_squared_distance_splits_at_the_mean`, `offsets_from_the_weighted_mean_cancel`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem ideal_denoiser_is_the_best_guess
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space)
    (other_output : Space) :
    let shares :=
      APPLY_SOFTMAX fun j =>
        -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)  -- Gaussian likelihood of each example
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let denoiser_spread := ∑ i, shares i * ‖examples i - denoised‖ ^ 2
    let other_spread    := ∑ i, shares i * ‖examples i - other_output‖ ^ 2
    denoiser_spread ≤ other_spread := by
```

*Read aloud:* weighted by how likely each example is to be the clean one, no output is
closer to the examples, in squared distance, than the denoiser's.

*Why it is true.* The weighted squared distance to any point is the weighted squared
distance to the weighted mean, plus the squared distance from that mean to the point. The
second part is never negative, and is zero only at the mean.

![Expected squared error against the guessed finger count, for nine fives and one six with the input on the six at noise level 1. The curve is lowest at 5.155, cost 0.131; a guess of 5 costs 0.155 and a guess of 6 costs 0.845.](what-the-squared-loss-prefers.png)

In the example, the guess 5.155 costs 0.131, a guess of 5 costs 0.155 and a guess of 6
costs 0.845 (**measured**, on the formula). In 1,000 random cases no other point did better,
and when the examples were scored with equal weights instead, the plain mean beat the output
every time.

> **Key takeaway.** Squared error rewards the average, and the average of counts is not a count.

### Theorem 2. The output never leaves the region of the examples

[`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean)

*In plain words:* whatever the input, the answer is a mix of training examples. It cannot
invent a count below the smallest or above the largest in the data.

**Rests on 5 theorems of the repository:** `attention_output_lies_among_the_values`, `attention_stays_inside_a_region_with_no_dents`, `softmax_share_is_greater_than_zero`, `sum_of_exponentials_is_greater_than_zero`, `softmax_shares_add_to_one`.

```lean
theorem ideal_denoiser_stays_inside_the_examples
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let hull     := convexHull ℝ (Set.range examples)
    denoised ∈ hull := by
```

*Read aloud:* the output lies in the convex hull of the examples, the region you get by
joining them all with straight lines.

*Why it is true.* The shares are positive and add to one, so the output is a weighted
average, and an average of points stays inside any region with no dents that holds them.

![Three training examples as black dots and the region between them shaded. Outputs of the ideal denoiser for 600 inputs all lie inside it. The control, the same outputs pushed three times as far from the plain mean, lies mostly far outside.](outputs-stay-inside-the-examples.png)

Over 1,000 random cases the output never stuck out (at most `7e-15`, rounding). Pushed
three times as far from the mean, as guidance pushes, it stuck out in 91% of them
(**measured**).

> **Key takeaway.** Averaging can blend counts but cannot create one outside the data.

## 5. When can a six come out?

### Theorem 3. At low noise the ideal denoiser returns the nearest example

[`HeatBackwards.lean`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/HeatBackwards.lean)

*In plain words:* if one example is nearer to the input than all the others, then at low
noise the output is that example, even if it is the only six in the data.

**Rests on 4 theorems of the repository:** `cold_softmax_picks_the_top_score`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`, `softmax_share_is_greater_than_zero`.

```lean
theorem ideal_denoiser_at_low_noise_returns_the_nearest_example
    [DecidableEq Examples]
    {examples : Examples → Space}
    {noisy_input : Space}
    {nearest : Examples}
    {margin noise_level width : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (nearest_leads : ∀ j, j ≠ nearest →
      ‖noisy_input - examples nearest‖ ^ 2 + margin
        ≤ ‖noisy_input - examples j‖ ^ 2)
    (examples_are_within_the_width :
      ∀ j, ‖examples j - examples nearest‖ ≤ width) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let miss     := ‖denoised - examples nearest‖
    let tail := Real.exp (-margin / (2 * noise_level ^ 2))
    let others_share_bound := (Fintype.card Examples - 1) * tail  -- at most this much weight is off the nearest example
    miss ≤ width * others_share_bound := by
```

*Read aloud:* if every other example is further by `margin` in squared distance, the output
misses the nearest one by at most `width × (number of examples - 1) × exp(-margin / (2 ×
noise_level²))`.

*Why it is true.* Each other example's share is at most that exponential. The output minus
the nearest example is the others' pull, each pulling by its share times at most `width`.

For the rare six of Section 3 (`margin = 1`, `width = 1`, ten examples) the bound is
`9 × exp(-1 / (2 × noise_level²))`: about `0.00003` at noise level 0.2, and useless at 1.
The theorem needs the nearest example to be **alone**: it does not cover a six that is in
the data several times over.

![Error at the six, six minus the output, against noise level on a log scale, for four shares of six in the data. All are zero at low noise. With half the data six the error stays below one half; with 10%, 1% and 0.1% six it crosses one half at noise levels 0.48, 0.33 and 0.27 and goes towards one.](a-rare-six-needs-low-noise.png)

The graph shows the error at the six for 1,000 training hands (**measured**, on the
formula). The output reads as five (below 5.5) from noise level 0.48 when 10% of hands
have six, from 0.33 at 1%, and from 0.27 at 0.1%. With half the data six it never does.
With 10% six the output at the six is 6.000, 5.45 and 5.155 at noise levels 0.2, 0.5 and 1.
The crossing is where the six's bell, times one, equals the fives' bell, times their number:
`noise_level = gap / √(2 × ln(fives / sixes))` (**proved**, below). In 1,000 random cases the miss
was at most 0.16 of the bound; a margin claimed four times too large broke it in 651.

> **Key takeaway.** A rare count can come out, but only from the low-noise steps, and the rarer it is the lower they must go.

## 6. Blends

### Theorem 4. At equal distances from two examples, half of each

[`Counting.lean`](../counting/Counting.lean)

*In plain words:* a noisy picture half way between a five and a six is denoised to 5.5.

**Rests on 3 theorems of the repository:** `equal_scores_give_the_point_half_way`, `attention_with_equal_scores_is_the_plain_average`, `equal_scores_give_equal_shares`.

```lean
theorem ideal_denoiser_blends_two_equally_far_examples
    (noise_level : ℝ)
    (examples : Fin 2 → Space)
    {noisy_input : Space}
    (equidistant :
      ‖noisy_input - examples 1‖ = ‖noisy_input - examples 0‖) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let midpoint := (1 / 2 : ℝ) • (examples 0 + examples 1)  -- half of each example
    denoised = midpoint := by
```

*Read aloud:* at an input equally far from two examples the denoiser returns their midpoint,
at every noise level.

*Why it is true.* Equal distances give equal scores, and a head with equal scores takes the
plain average (Theorem 5).

The theorem is about **two** examples, one of each. With more copies of one of them the
middle is pulled towards it, as the right panel shows.

![Finger count returned against the noisy input, from 4.5 to 6.5, at noise levels 0.2, 0.5 and 1. With equal copies all three curves pass through 5.5 at input 5.5. With nine fives for one six all three pass through 5.1 there, and reach 5.5 only further right, or not at all.](finger-count-between-two-hands.png)

With equal copies every noise level returns 5.5 at the middle. With nine fives for one six
the middle returns 5.1, and the input at which the output is 5.5 moves to 5.59 at noise
level 0.2, to 6.05 at 0.5, and is not reached below 6.5 at noise level 1 (**measured**, on
the formula). Over 1,000 random equidistant pairs the largest miss from the midpoint was
`2e-12`; moving the input off the middle broke it by up to 7.3.

> **Key takeaway.** Between two counts a denoiser blends, and a rare count loses the middle to the common one.

### Theorem 5. Equal scores give the point half way

[`Counting.lean`](../counting/Counting.lean)

*In plain words:* an attention head that cannot choose between two things returns the middle.

**Rests on 2 theorems of the repository:** `attention_with_equal_scores_is_the_plain_average`, `equal_scores_give_equal_shares`.

```lean
theorem equal_scores_give_the_point_half_way
    (equal_score : ℝ)
    (values : Fin 2 → Space) :
    let scores : Fin 2 → ℝ := fun _ => equal_score
    let output   := ATTEND scores values
    let midpoint := (1 / 2 : ℝ) • (values 0 + values 1)  -- half of each value
    output = midpoint := by
```

*Read aloud:* two equal scores give half of each value.

*Why it is true.* A softmax of equal scores gives equal shares, here one half each.

![Finger count returned by attention over the values 5 and 6 against the score of the six minus the score of the five. The curve rises from 5 to 6 and is at 5.5 when the difference is zero.](equal-scores-give-half.png)

The output is a smooth step in the score difference, and 5.5 sits at zero. In 1,000 random
cases the miss was `2e-14`; scores 1 apart missed by at least 0.23 of the distance between
the values (**measured**).

> **Key takeaway.** An attention head can say "five" only as sharply as its scores differ.

## 7. Smooth read-outs

### Theorem 6. Between two counts there is a half

[`Counting.lean`](../counting/Counting.lean)

*In plain words:* change a picture smoothly from a five to a six and any smooth read-out
passes through 5.5.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem between_two_counts_there_is_a_half
    {readout : RealFunction}
    {count : ℝ}
    (readout_is_continuous : ContinuousOn readout (Set.Icc 0 1))
    (readout_at_start : readout 0 = count)
    (readout_at_end : readout 1 = count + 1) :
    ∃ fraction ∈ Set.Icc (0 : ℝ) 1,
      let half_count := count + 1 / 2
      readout fraction = half_count := by
```

*Read aloud:* a continuous read-out that says `count` at one end of a path and `count + 1`
at the other says `count + 1/2` somewhere between.

*Why it is true.* This is the intermediate value theorem: a curve with no jumps cannot get
from below a level to above it without touching it.

![Five wiggly continuous read-outs that start at 5 and end at 6, each marked with a dot where it first meets the dotted line at 5.5, and a dashed step from 5 to 6 that never meets it.](every-smooth-read-out-passes-the-half.png)

1,000 random read-outs all came within `0.0003` of 5.5 on a fine grid; the step stayed 0.5
away (**measured**). A counter that rounds its answer is a jump added after the model.

> **Key takeaway.** A continuous model cannot refuse the in-between pictures an answer; it must say a half somewhere.

### Theorem 7. Being sharp about a count costs slope

[`Counting.lean`](../counting/Counting.lean)

*In plain words:* to tell a five from a six that looks almost the same, a model must be steep.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem sharp_count_costs_slope
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {model : Model Inputs}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {input other_input : Inputs}
    {count : ℝ}
    (model_at_input : model input = count)
    (model_at_other_input : model other_input = count + 1) :
    let output_change     := (1 : ℝ)  -- from `count` to `count + 1`
    let max_output_change := slope_limit * dist input other_input
    output_change ≤ max_output_change := by
```

*Read aloud:* if the model says `count` at one input and `count + 1` at another, then 1 is
at most its slope limit times their distance.

*Why it is true.* A slope limit says outputs differ by at most the limit times the distance,
and these two outputs differ by exactly 1.

![Largest slope of 1,000 random read-outs against the distance between the two inputs, both on log scales. Every read-out from 5 to 6 is on or above the line one over distance; read-outs from 5 to 5.5, the control, reach down to half of it.](slope-needed-to-tell-counts-apart.png)

The smallest slope times distance over 1,000 read-outs from 5 to 6 was 1.0000002, and from
5 to 5.5 it was 0.50, so the gap of one matters (**measured**).

> **Key takeaway.** Pictures that differ by one finger are close, so telling them apart is expensive in slope.

## 8. Looking only nearby

### Theorem 8. A stack of convolutions sees only its window

[`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean)

*In plain words:* after a few convolution layers, one output cannot know how many fingers
there are far away.

**Rests on 1 theorem of the repository:** `convolution_reads_only_under_its_kernel`.

```lean
theorem convolution_stack_reads_only_its_window
    (kernel_width : ℕ)
    (kernel : Kernel)
    (layer_count : ℕ) :
    let window_size := layer_count * kernel_width  -- each layer reaches `kernel_width` further
    ∀ {signal : Signal} {other_signal : Signal} {position : ℕ},
      let signals_agree := ∀ index, position ≤ index →
        index ≤ position + window_size → signal index = other_signal index
      let output       :=
        (APPLY_CONVOLUTION kernel_width kernel)^[layer_count] signal position
      let other_output :=
        (APPLY_CONVOLUTION kernel_width kernel)^[layer_count] other_signal
          position
      signals_agree → output = other_output := by
```

*Read aloud:* two signals that agree on a window of `layer_count × kernel_width` places
give the same output at its start.

*Why it is true.* One layer reads only what is under its kernel. Each further layer widens
the reach by one kernel, by induction. This is for one kernel repeated, on a line, with no
other layers.

![Mean change of one output of a stack of 4 convolution layers of width 3 against which input was changed. Changes 0 to 8 places after the output move it; changes further away do nothing. A dashed line marks the end of the theorem's window at 12.](a-local-stack-cannot-see-past-its-window.png)

With 4 layers of width 3, nothing past place 8 moved the output, inside the theorem's
window of 12. The window is a safe bound, not the exact reach (**measured**). Kamb and
Ganguli study how locality shapes what convolutional diffusion models draw
(**recollected**: [@kamb2025analytic]). Attention layers see the whole picture, so this
theorem does not apply to them.

> **Key takeaway.** A count is a fact about the whole picture, and a local layer sees only a part.

## 9. From one step to a whole sample

The theorems are about **one** denoising step. A picture is made by many steps, from high
noise to low. So does the blend survive to the end? Two measurements.

**The exact ideal denoiser keeps whole counts** (**measured**, hypothesis held). With 200
training pictures of 12 slots, 180 with five lit and 20 with six, all 2,000 samples had a
clean whole count, and every one was a copy of a training picture. The share of sixes was
0.085 (data: 0.10). Theorem 3 says why: the last steps run at low noise and go to the
nearest example (**argued**). So an exact ideal denoiser does not miscount. It also makes
nothing new, which is called memorisation (**recollected**:
[@gu2025memorization]).

**A smoothed one gives half counts** (**measured**, hypothesis held). Real networks are
smoother than the ideal denoiser, and smoothing it is one way to make new samples
(**recollected**: Scarvelis, Borde and Solomon 2023 [@scarvelis2023closed]). Here the
counts are on a line and the denoiser is averaged over its input with a Gaussian of width
`smoothing`.

| smoothing | samples within 0.25 of 5.5, equal copies | with nine fives for one six |
|---|---|---|
| 0 | 0.0% | 0.0% |
| 0.2 | 0.5% | 0.3% |
| 1.0 | 100% | 100% |

![Histograms of the finger count of 4,000 samples for smoothing 0, 0.2 and 1, with half and with 10% of the data six. At 0 the samples sit at 5 and 6; at 0.2 a few lie in between; at 1 all sit near 5.5.](smoothing-gives-half-counts.png)

At smoothing 1 every sample ends near 5.5, also with nine fives for one six (mean 5.48). The
reason (**argued**): a smoothed step between counts 1 apart has slope
`1 / (smoothing × √(2π))` at its middle. Below 1 the middle attracts the samples, above 1 it
pushes them away, and the change is at smoothing about 0.4. A slope limit that protects a
model also stops it jumping (Theorem 7).

## 10. A small network

The network of Section 1 has three layers of 256 units and 20,000 training steps. It is not
the ideal denoiser: its errors are its own. Four predictions were written before the run;
one held and three **failed** (**measured**, one seed, 4,000 samples each).

| what was trained and asked | reads 5 | reads 6 | other counts |
|---|---|---|---|
| no count given, 10% six | 0.49 | 0.22 | 0.29 |
| count given, asked for five | 0.50 | 0.18 | 0.33 |
| count given, asked for six | 0.30 | 0.47 | 0.23 |
| no count given, half six | 0.44 | 0.33 | 0.23 |

![Share of 4,000 samples by number of lit slots, on a log scale, for the four settings. All four draw counts 3, 4, 7 and sometimes 8, which no training picture has.](counts-a-small-network-draws.png)

- **Held:** at least 1% of samples have a count in no training picture (28.5%).
- **Failed:** the rare six would be under-drawn, below 0.08. It was **over**-drawn, 0.22
  against 0.10. This network does not prefer the common count; it spreads the count around.
- **Failed:** told the count, it would draw it 80% of the time. It drew six 47% of the time
  when asked for six, and five 50% of the time when asked for five.
- **Failed:** with balanced data it would draw six in 35% or more. It drew six in 33%.

**Two fixes, both failed.** After the first run, two more predictions were written.
*Guidance* pushes the output further towards what the count asked for:
`plain + strength × (asked - plain)`. It was predicted to reach 70% sixes at strength 4.
*Giving the network the sum of the noisy slots* was predicted to halve the unseen counts.

![Left: share of samples reading six and share of blurry samples against guidance strength 0 to 8; sixes peak at 0.47 at strength 1 and fall to 0.30, while blurry samples rise to 0.76. Right: counts drawn with and without the sum as an input, nearly identical.](two-remedies-for-the-count.png)

| guidance strength | 0 | 1 | 2 | 4 | 8 |
|---|---|---|---|---|---|
| reads 6 (higher is better) | 0.22 | 0.47 | 0.46 | 0.37 | 0.30 |
| blurry (lower is better) | 0.008 | 0.020 | 0.070 | 0.25 | 0.76 |

Stronger guidance made more blurry pictures, not more sixes. A likely reason is that it
pushes outputs past the average and out of the region of the data, as in the control of
Theorem 2 (**argued**, not checked on the network). With the sum as an input the unseen
counts were 28.9%, against 28.5% without (**measured**).

## 11. What to do with it

1. **Count your samples with a separate counter, do not judge by looks.** In the small
   network 0.8% of samples looked blurry while 28.5% had a count the data never had
   (**measured**). A sharpness or realism score would have missed it.
2. **Count your training data.** Make a histogram of the count you care about. In the ideal
   denoiser a rare count must be reached at a noise level below about
   `gap / √(2 × ln(common / rare))` (**proved**, **measured** on the formula). Rare counts
   depend on the low-noise steps, so do not cut them when you shorten a sampler.
3. **Do not assume balancing or a count label is enough.** In our network a count label
   gave 47% and balanced data 33% (**measured**). Measure your own case.
4. **Do not turn guidance up to fix a count.** Here it raised blur, not accuracy
   (**measured**).
5. **Generate, count, and keep the good ones.** If a share `p` of samples have the right
   count, you need about `1 / p` tries for one that does: about two at 47% (**argued**).
   The counter must be better than the generator.
6. **If something must be a count, put it outside the continuous model.** A layout step
   that places exactly six objects, or a rounding step, can jump. A continuous read-out
   must pass the half (**proved**, Theorem 6). Whether this helps a real image model is
   **open**.
7. **Judge a count read-out by its slope budget.** Two pictures a distance apart need slope
   at least `1 / distance` (**proved**, Theorem 7).

## 12. Where the rare count is lost

These are in [`RareCounts.lean`](RareCounts.lean). All are **proved**. Here `m` training pictures show one count
and `n < m` show the next one up, `gap` further along.

**The ideal denoiser at the rare count returns less than half way exactly when the noise is above
`gap / √(2 ln(m / n))`.**

```lean
theorem a_rare_count_is_pulled_below_half_way_exactly_when_the_noise_is_high
    {common rare : ℕ}
    (rare_is_present : 0 < rare)
    (rare_is_rarer : rare < common)
    {count gap noise_level : ℝ}
    (gap_pos : 0 < gap)
    (noise_pos : 0 < noise_level) :
    let denoised :=
      DENOISE_IDEALLY noise_level (GET_TWO_COUNTS common rare count gap) (count + gap)
    let half_way := count + gap / 2
    let crossing_noise := gap / √(2 * log (common / rare))
    denoised < half_way ↔ crossing_noise < noise_level := by
```

It is true because the output is below half way when the common count has more weight, and its weight is
`m exp(-gap² / (2 noise²))` against `n`.

The left panel of the figure at the end of this section shows the crossing.

> **Key takeaway.** How much noise a rare count survives falls with how much rarer it is, through a square root of a logarithm.

**With the input half way, the output is `a + gap n / (m + n)`**, the share of copies.

```lean
theorem half_way_between_two_counts_the_output_is_the_share_of_copies
    {common rare : ℕ}
    (some_copies : 0 < common + rare)
    (count gap noise_level : ℝ) :
    let half_way := count + gap / 2
    let denoised :=
      DENOISE_IDEALLY noise_level (GET_TWO_COUNTS common rare count gap) half_way
    denoised = count + gap * rare / (common + rare) := by
```

It is true because the two distances are equal, so only the numbers of copies are left in the weights.

With nine fives and one six this is 5.1, the same number that the curve of the left panel of the
figure at the end of this section approaches at high noise, where the output is the plain average.

> **Key takeaway.** Exactly between two counts, the output is read off the share of pictures.

**At low noise, a nearest example held several times is still returned.**

```lean
theorem at_low_noise_the_ideal_denoiser_returns_a_nearest_example_held_several_times
    {Examples Space : Type*} [Fintype Examples] [Nonempty Examples]
    [NormedAddCommGroup Space] [InnerProductSpace ℝ Space] [DecidableEq Space]
    {examples : Examples → Space}
    {noisy_input nearest : Space}
    {margin noise_level width : ℝ}
    (nearest_is_an_example : ∃ i, examples i = nearest)
    (others_are_further : ∀ j, examples j ≠ nearest →
      ‖noisy_input - nearest‖ ^ 2 + margin ≤ ‖noisy_input - examples j‖ ^ 2)
    (examples_are_within_the_width : ∀ j, ‖examples j - nearest‖ ≤ width) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let copies : ℝ := (Finset.univ.filter fun i => examples i = nearest).card
    let others : ℝ := (Finset.univ.filter fun i => examples i ≠ nearest).card
    let tail := exp (-margin / (2 * noise_level ^ 2))
    ‖denoised - nearest‖ ≤ width * (others / copies * tail) := by
```

It is true because every farther example loses its weight faster than any number of copies can make up.

The left end of the left panel, where the output is 6, is an instance.

> **Key takeaway.** No imbalance of copies removes a count at low enough noise.

**The smoothed zero-noise step has the half-way point as its only fixed point when the smoothing is wide
enough, and three when it is narrow.** The condition is needed: "the only fixed point" without it is false.

```lean
theorem the_smoothed_step_has_one_fixed_point_when_the_smoothing_is_wide
    {count gap smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (gap_pos : 0 < gap)
    (smoothing_is_wide : gap ≤ smoothing * √(2 * π))
    (input : ℝ) :
    let half_way := count + gap / 2
    GET_SMOOTHED_STEP count gap smoothing input = input ↔ input = half_way := by
```

```lean
theorem the_smoothed_step_has_three_fixed_points_when_the_smoothing_is_narrow
    {count gap smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (smoothing_is_narrow : smoothing * √(2 * π) < gap) :
    let half_way := count + gap / 2
    let smoothed := GET_SMOOTHED_STEP count gap smoothing
    ∃ low high, low < half_way ∧ half_way < high
      ∧ smoothed low = low ∧ smoothed half_way = half_way ∧ smoothed high = high := by
```

It is true because the slope of the smoothed step is `gap` times the bell, at most `gap / (smoothing √(2π))`.
At or below one, output minus input only falls; above one, it rises through the half-way point and has to
come back on each side. For counts 1 apart the threshold is `1 / √(2π)`, about 0.399.

The right panel of the figure below shows one crossing above the threshold and three below it.

> **Key takeaway.** A smooth enough read-out keeps only the half-way point; sharpness is what gives back two counts.

**The tighter window of a stack**, `layers × (width - 1)` places beyond the first, is
`convolution_stack_reads_only_its_exact_window` of the chapter
[Convolution](../../fundamentals-convolution/convolution/README.md).

![Left: the count the ideal denoiser returns at the six, with nine fives and one six, against the noise level. It is 6 at low noise and falls below the half-way line at noise 0.48. Right: output minus input of the smoothed step. At smoothing 1.0 it crosses zero once, at 0.3 and 0.2 three times.](where-the-rare-six-is-lost-and-the-fixed-points.png)

**Measured** (the section on rare counts in [`counting_six_fingers.ipynb`](counting_six_fingers.ipynb)): no noise
level of 2,000 was on the wrong side of 0.477, half way the output was 5.1, and the fixed points numbered 1, 1,
3, 3 at smoothing 1.0, 0.45, 0.3, 0.2. Predictions in
[`PREDICTIONS-counting-rare-counts.md`](PREDICTIONS-counting-rare-counts.md), all held (checks that the
code matches the theorems, not evidence for them).

## How this meets the squiggly line

Through **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) and
**averages** (the chapter [Averages](../../a-map/averages/README.md)). The theorem says a
line gets near the data by being steep. A count is the limit of that: all step and no slope
anywhere else. An average cannot make a step (Theorems 1 and 2), and a model of limited
slope can only round its corners (Theorems 6 and 7).

## What is not shown

- **That any of this is why real image models draw six fingers.** The theorems are about
  an ideal denoiser, an attention head, a continuous read-out and a convolution stack. The
  network here is a toy with slots. **open**
- **Why the small network miscounts.** It is not the averaging of Theorems 1 and 4 in any
  shown way: the exact ideal denoiser drew clean counts (Section 9). Its errors come from
  its approximation (**argued**). Whether a larger network, longer training or another
  design would remove them is **open**: one network size and one seed were tried.
- **The rare count in a trained network.** Our prediction that it is under-drawn failed. The
  statements about rare counts are about the ideal denoiser.
- **The "about `1 / p` tries"** is **argued**, not in Lean.
- **Sampling.** No theorem here says what a whole sampler returns.
- **That such a model cannot count at all.** It can, at a cost in slope (Theorem 7) and
  with layers that see the whole picture. Newer image models miscount less
  (**recollected**), which fits "expensive" better than "impossible".
- **Attention** sees the whole picture. What it can count, and at what cost, is not analysed.
- **All mistakes being mistakes of number** is an impression of pictures, not a result.

## Run it yourself

[`counting_six_fingers.ipynb`](counting_six_fingers.ipynb) runs the eight checks of the
theorems, the hypotheses and the two fixes, and draws every picture of this page. The eight
theorem checks came out as the proofs say, but they are not extra evidence: they are true by
construction or nearly so, because the code computes the same formulas the theorems are about
(two equal scores give shares of one half, a weighted mean has the smallest weighted squared
distance, a grid slope is at least the average slope, the stack never reads past its window).
They check that the code matches the statements. Most controls are fixed by arithmetic too;
those of Theorems 2 and 3 are the ones that could have come out otherwise. The notebook trains
small networks on the CPU and takes about ten minutes.

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-similarity-and-counting/counting-six-fingers/counting_six_fingers.ipynb
```

## Check yourself

1. There are three hands with five fingers and one with six. The input is equally far from
   all four. What does the ideal denoiser return?
2. A read-out is continuous, says 2 for one picture and 3 for another. What else must it say
   along any path between them?
3. Two pictures are 0.05 apart and a model says 2 and 3. What can you say about its slope?
4. Your model draws the right count in 25% of samples. About how many samples do you need,
   with a perfect counter, to find a good one?

**Answers.** (1) All four shares are equal, so it returns the average: `(3 × 5 + 6) / 4 =
5.25` (a softmax of equal scores gives equal shares, as in Theorem 5). (2) 2.5 somewhere
(Theorem 6). (3) Its slope limit is at least `1 / 0.05 = 20` (Theorem 7). (4) About
`1 / 0.25 = 4` (**argued**).

## Key takeaways

- One denoising step returns an average, which need not be a whole number (Theorems 1, 4, 5).
- It never leaves the region of its examples (Theorem 2).
- At low noise it returns the nearest example, rare or not, if that one is alone (Theorem 3).
- A continuous read-out passes through the half, and telling counts apart costs slope
  (Theorems 6 and 7).
- A local stack cannot count what lies outside its window (Theorem 8).
- The exact ideal denoiser draws whole counts; a small network did not. Count your samples.

## Our contributions

The theorems are known facts about denoisers and continuous functions; the runs on a small network include predictions that failed.

- **Negative result.** Predictions written before the run failed on a small trained network: the rare count six, 10% of the data, would be drawn less than 0.08 of the time (it was 0.22); told the count, the network would draw it 80% of the time (47% for six); with balanced data it would draw six at least 35% of the time (33%). One seed. **failed**.
- **Negative result.** Two fixes predicted after the first run did not work: guidance at strength 4 was to reach 70% sixes (it gave 37%, and more blurry samples), and feeding in the sum of the noisy slots was to halve the counts no training picture has (28.9% against 28.5% without). **failed**.
- **New measurement.** A network of three layers of 256 units gave a count that no training picture has in 28.5% of 4,000 samples, while the exact ideal denoiser gave only clean whole counts. One seed. **measured**.
- **New proof in Lean.** That the ideal denoiser at low noise returns the nearest example, and that a stack of convolutions sees only its window; the proofs checked by Lean (`ideal_denoiser_at_low_noise_returns_the_nearest_example`, `convolution_stack_reads_only_its_window`) were written for this book. **proved**.
- **New proof in Lean.** The noise level above which the ideal denoiser pulls a rare count below half way, and
  the number of fixed points of the smoothed step; the proofs checked by Lean
  (`a_rare_count_is_pulled_below_half_way_exactly_when_the_noise_is_high`,
  `the_smoothed_step_has_one_fixed_point_when_the_smoothing_is_wide`) were written for this book. **proved**.
- **Known.** The optimal denoiser under squared error is the conditional mean, and for a finite data set it copies its training points (memorisation, Gu and others [@gu2025memorization]).
- **Known.** The receptive field of a convolution stack, and its use to explain what diffusion models draw (Kamb and Ganguli).

## Bibliography

- [@gu2025memorization]
- [@ho2020denoising]
- [@kamb2025analytic]
- [@scarvelis2023closed]
