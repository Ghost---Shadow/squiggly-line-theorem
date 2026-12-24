# Convolution

**In the repository:**
[`Convolution.lean`](Convolution.lean),
note [`README.md`](../convolution-stride-and-upsampling/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) and [Three ways to combine slope](../../a-map/combining-slope/README.md).

> **Why it matters.** A small kernel reused everywhere is the basic layer of image and audio models.
> This page asks what it does to slope and how far it can see.
>
> **Where it fits.** A fundamental about one layer type, using [Three ways to combine
> slope](../../a-map/combining-slope/README.md). [Convolution, stride and
> upsampling](../convolution-stride-and-upsampling/README.md) goes further.

## Preliminaries

You need these words first:

- a signal, one number at each position along a line;
- [slope](../../front-and-back-matter/preliminaries/README.md#slope), how far the output moves for each step of the input;
- [nearest distance](../../front-and-back-matter/preliminaries/README.md#nearest-distance-and-vertical-error) and [reach](../../front-and-back-matter/preliminaries/README.md#reach), of the chapter
  [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md);
- the kernel of this page, the few weights a layer slides along the signal. It is not
  [the kernel of training](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength).

## The main claim

> A convolution layer is no steeper than the summed sizes of its kernel
> weights, whatever the length of the signal. A stride of two doubles
> the slope.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of a width-3 kernel 1, −2, 1 sliding along two signals of length 5, a schematic drawn by a script from the chapter's numbers: signal A is all 5s and signal B is 5.1, 4.9, 5.1, 4.9, 5.1. At position 0 the outputs are 0 and 0.4, as in the example; positions 1 and 2 continue the same pattern for illustration and give gaps of 0.4 each, equal to the bound 4 × 0.1.](diagram-kernel-sliding.png)

In Lean, the first sentence of the claim:

```lean
theorem convolution_slope_is_at_most_summed_kernel
    (kernel_width : ℕ)
    (kernel : Kernel)
    {signal : Signal}
    {other_signal : Signal}
    {max_gap : ℝ}
    (signals_are_close :
      ∀ position, |signal position - other_signal position| ≤ max_gap)
    (position : ℕ) :
    let output_gap  :=
      |APPLY_CONVOLUTION kernel_width kernel signal position
        - APPLY_CONVOLUTION kernel_width kernel other_signal position|
    let kernel_size := ∑ j ∈ Finset.range kernel_width, |kernel j|
    let gap_limit   := kernel_size * max_gap
    output_gap ≤ gap_limit := by
```

The pages after this one are details, and optional:

- [Convolution, stride and upsampling](../convolution-stride-and-upsampling/README.md)

## The idea

A convolution layer slides one small kernel along a signal. At every
position it multiplies the few inputs under the kernel by the kernel's
weights and adds them up. The same weights are used at every position.
In Python:

```
[sum(kernel[j] * signal[position + j] for j in range(kernel_width))
 for position in positions]
```

People use convolutions because a pattern means the same wherever it
appears, and because a kernel has few weights however long the signal is.
This chapter asks the question of the chapter [Three ways to combine slope](../../a-map/combining-slope/README.md): what does the layer do to
slope? And two more: how far can an output see, and what do stride and
upsampling do to squiggle? The signal has one dimension.

> A convolution layer is no steeper than the summed sizes of its kernel
> weights, whatever the length of the signal. A stride of two doubles
> the slope.

## An example you can do by hand

Take a kernel of width 3 with weights `1, −2, 1`. A width counts positions.
The weights and their summed sizes, `1 + 2 + 1 = 4`, are multipliers with no
unit. The signal values and outputs are heights. Two signals whose values
differ by at most 0.1 at every position have outputs that differ by at most
`4 × 0.1 = 0.4`.

Check one position. Let the signal be `5, 5, 5` under the kernel and the
other signal be `5.1, 4.9, 5.1`. The output is `1×5 − 2×5 + 1×5 = 0` for
the first and `5.1 − 9.8 + 5.1 = 0.4` for the second. The gap is 0.4, and
the bound is reached.

![Diagram of a width-3 kernel 1, −2, 1 sliding along two signals of length 5, a schematic drawn by a script from the chapter's numbers: signal A is all 5s and signal B is 5.1, 4.9, 5.1, 4.9, 5.1. At position 0 the outputs are 0 and 0.4, as in the example; positions 1 and 2 continue the same pattern for illustration and give gaps of 0.4 each, equal to the bound 4 × 0.1.](diagram-kernel-sliding.png)

*Diagram of the example above, drawn from its numbers by `book/fundamentals-convolution/convolution/diagrams.ipynb`; it is a schematic, not a measurement. The first block is the check of the text; the other two positions use the same kernel on the same pattern (an illustration, not in the text). Look at the three coloured weights: they are the same at every position, and the gap between the two outputs is 0.4 each time, the summed sizes 4 times the input gap 0.1.*

**Locality.** The output at one position depends on the three inputs
under the kernel. Stack two such layers: the second output reads three
outputs of the first, and those read inputs a little further on. The
theorem below allows a window of `2 × 3 = 6` positions.

**Stride.** Let `model` have slope at most 3, which is 3 of output per unit of
input. Reading it at every second
position gives `model(2 × input)`. Moving the input by 0.1 moves the
argument by 0.2, so the output moves by at most `3 × 0.2 = 0.6`: slope at
most 6.

## The statement

```lean
/-- **A convolution is no steeper than its summed kernel.** If two signals
differ by at most `max_gap` everywhere, their outputs differ by at most
`max_gap` times the summed sizes of the kernel weights. The length of the
signal does not enter. -/
theorem convolution_slope_is_at_most_summed_kernel
    (kernel_width : ℕ)
    (kernel : Kernel)
    {signal : Signal}
    {other_signal : Signal}
    {max_gap : ℝ}
    (signals_are_close :
      ∀ position, |signal position - other_signal position| ≤ max_gap)
    (position : ℕ) :
    let output_gap  :=
      |APPLY_CONVOLUTION kernel_width kernel signal position
        - APPLY_CONVOLUTION kernel_width kernel other_signal position|
    let kernel_size := ∑ j ∈ Finset.range kernel_width, |kernel j|
    let gap_limit   := kernel_size * max_gap
    output_gap ≤ gap_limit := by
```

*Read aloud:* if two signals differ by at most `max_gap` at every
position, then at any position their convolutions differ by at most the
summed sizes of the kernel weights times `max_gap`.

`Signal` is a number for each position, `Kernel` a weight for each offset,
and `APPLY_CONVOLUTION` is the Python above. `∑ j ∈ Finset.range
kernel_width, |kernel j|` adds the sizes `|kernel 0|, |kernel 1|, ...`.
The kernel size is the whole bill, so the slope a layer can add is set by
its few weights.

```lean
/-- **Stride is squeezing.** Reading a signal at every second position is
squeezing it sideways by two. -/
theorem stride_is_squeezing
    (model : RealFunction) :
    let strided_model : RealFunction := fun input => model (2 * input)  -- every second position
    let squeezed_model := COMPRESS 2 model
    strided_model = squeezed_model := by
```

*Read aloud:* reading a model at every second position is exactly the
model squeezed by a factor of two.

`COMPRESS` is the squeeze of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md). The result that follows from it
is the slope claim.

```lean
/-- **Each stride doubles the slope** of what the later layers see. -/
theorem stride_doubles_the_slope
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model) :
    let strided_slope_limit := 2 * slope_limit  -- the same climb over half the run
    let strided_model : RealFunction := fun input => model (2 * input)
    LipschitzWith strided_slope_limit strided_model := by
```

*Read aloud:* if `model` has slope at most `slope_limit`, then `model`
read at every second position has slope at most `2 × slope_limit`.

Two more results are named here. `convolution_reads_only_under_its_kernel` says an output
depends only on the `kernel_width` inputs under the kernel, and
`convolution_stack_reads_only_its_window` says that after `layer_count` layers it
depends only on the inputs within `layer_count * kernel_width` of it.
`convolution_stack_reads_only_its_exact_window` is tighter: it depends
only on the inputs within `layer_count * (kernel_width - 1)` of it.
`upsampling_is_squeezing_by_one_half` says stretching by two is squeezing by one half,
and `stride_after_upsampling_gives_the_signal_back` says a stride of two after an upsampling gives the
signal back.

## Why it is true

**Slope.** Each output is a sum of kernel weights times inputs. Two
outputs differ by a sum of kernel weights times input gaps. Each input gap
is at most `max_gap`, so the sum is at most the sum of the weight sizes
times `max_gap`. No position and no length of signal enters.

**Locality.** An output reads only `kernel_width` inputs. If two signals
agree on those, the sums agree term by term. For `layer_count` layers,
each layer reaches further. A kernel reads its own position and the
`kernel_width - 1` positions after it, so each layer adds
`kernel_width - 1` to the reach. The first theorem counts `kernel_width`
for each layer, which is one too many for each layer and still true. The
tighter theorem counts `kernel_width - 1`.

**Measured:** one input of a stack of width-3 kernels is raised by 1, and the
output change is plotted against how far away it was. It is exactly zero
beyond the window, which the array indexing forces; what could fail is the
change inside the reach, and it is above zero there.

![Output change against the distance of the changed input, for 1, 2 and 3 layers of width-3 kernels, with the window the theorem allows drawn at 3, 6 and 9 positions](output-change-against-distance.png)

**Stride.** The function `fun input => model (2 * input)` and
`COMPRESS 2 model` are the same function, by unfolding the definition. So
everything proved about squeezing applies. In particular `stride_doubles_the_slope` is
the squeeze theorem of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) read for a factor of two: the same climb
over half the run. Upsampling is `model(input / 2)`, which is a squeeze
by one half, and two squeezes multiply their factors
(`squeezing_twice_multiplies_the_factors`), so `2 × 1/2 = 1` and the signal comes back.

## Strides as an instance of the theorem for any function

One stride squeezes by two, and two squeezes multiply their factors. So `k` strides are one squeeze
by `2^k`, and [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) can be read with the number of strides as its dial.

The signal in these statements is a **function of a real position**. A strided layer on whole-number
positions reads a sample of it. And two of the four claims (the average distance vanishes, the loss is
flat) need a **random** signal that meets three conditions: every draw reaches every label within a fixed
reach, no draw is steeper than a fixed slope, and the output has the same distribution at every position.
These are conditions to be checked. A given signal does not have them for free.

```lean
/-- **Claims 2 and 3 for a strided random signal.** For a random signal that
meets the three conditions of the theorem for any function: after
`stride_count` strides the average nearest distance is at most
`reach / 2 ^ stride_count`, and the average loss is the same after any two
numbers of strides. The strided random signal is the squeezed one
(`a_strided_draw_is_a_draw_of_the_squeezed_random_signal`). -/
theorem strides_bring_a_random_signal_closer_and_leave_its_loss_alone
    {random_signal : RandomFunction ℝ}
    {reach : ℝ}
    {slope_limit : SlopeLimit}
    {label_range : Set ℝ}
    (meets_the_conditions :
      MEETS_THE_CONDITIONS_OF_THE_THEOREM random_signal reach slope_limit
        label_range)
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)
    (data_distribution : DataDistributionOver ℝ)
    [MeasureTheory.IsProbabilityMeasure data_distribution]
    (labels_in_range :
      ∀ᵐ data_point ∂data_distribution,
        GET_LABEL data_point ∈ label_range)
    (stride_count other_count : ℕ) :
    let strided_signal := random_signal.compress (2 ^ stride_count)
    let other_strided_signal := random_signal.compress (2 ^ other_count)
    let average_distance :=
      strided_signal.expected GET_NEAREST_DISTANCE data_distribution
    let average_loss :=
      strided_signal.expected (GET_RESIDUAL_LOSS loss_fn) data_distribution
    let other_average_loss :=
      other_strided_signal.expected (GET_RESIDUAL_LOSS loss_fn) data_distribution
    average_distance ≤ reach / 2 ^ stride_count
      ∧ average_loss = other_average_loss := by
```

*Read aloud:* for a random signal that meets the three conditions, after `stride_count` strides the
average nearest distance is at most `reach / 2^stride_count`, and the average loss is the same after any
two numbers of strides.

```lean
/-- **A draw strided `stride_count` times is a draw of the random signal
squeezed by `2 ^ stride_count`.** So the claims of the theorem for any
function, which are about the squeezed random model at every squeeze factor,
are claims about the strided draws. -/
theorem a_strided_draw_is_a_draw_of_the_squeezed_random_signal
    (random_signal : RandomFunction ℝ)
    (parameters : random_signal.Param)
    (stride_count : ℕ) :
    let stride : RealFunction → RealFunction :=
      fun a_model => fun input => a_model (2 * input)
    let strided_draw := stride^[stride_count] (random_signal.eval parameters)
    let draw_of_the_squeezed_signal :=
      (random_signal.compress (2 ^ stride_count)).eval parameters
    strided_draw = draw_of_the_squeezed_signal := by
```

```lean
/-- **Claim 1 for a strided signal.** A signal that reaches every label within
`reach` and is no steeper than `slope_limit`, strided `stride_count` times, has
its nearest distance to a data point between two bounds: the vertical error
over `√(1 + (2 ^ stride_count × slope_limit)²)` below, and
`reach / 2 ^ stride_count` above. Each stride halves the upper bound. -/
theorem a_strided_signal_is_squeezed_between_two_bounds
    {reach : ℝ}
    {label_range : Set ℝ}
    {slope_limit : SlopeLimit}
    (model_covers : COVERS_WITHIN model reach label_range)
    (slope_is_bounded : LipschitzWith slope_limit model)
    (stride_count : ℕ)
    (data_point : DataPoint ℝ)
    (label_in_range : GET_LABEL data_point ∈ label_range) :
    let stride : RealFunction → RealFunction :=
      fun a_model => fun input => a_model (2 * input)
    let strided_model := stride^[stride_count] model
    let squeeze_factor : ℝ := 2 ^ stride_count                           -- one factor of two per stride
    let vertical_error   := GET_VERTICAL_ERROR strided_model data_point
    let nearest_distance := GET_NEAREST_DISTANCE strided_model data_point
    let slope_bound      := √(1 + (squeeze_factor * slope_limit) ^ 2)    -- Pythagoras: 1 across, the strided slope up
    let lower_bound      := vertical_error / slope_bound
    let upper_bound      := reach / squeeze_factor
    lower_bound ≤ nearest_distance ∧ nearest_distance ≤ upper_bound := by
```

*Read aloud:* a signal that reaches every label within `reach` and is no steeper than `slope_limit`,
strided `stride_count` times, has its nearest distance to a data point at least the vertical error over
the Pythagoras factor of the new slope, and at most `reach / 2^stride_count`.

```lean
/-- **Claim 4 for a strided signal.** A signal that reaches every label within
`reach`, strided `stride_count` times, fits any target with values in range
after a warp that moves no position by more than `reach / 2 ^ stride_count`. -/
theorem a_strided_signal_fits_any_target_after_a_warp_halved_by_each_stride
    {reach : ℝ}
    {label_range : Set ℝ}
    (model_covers : COVERS_WITHIN model reach label_range)
    (stride_count : ℕ)
    (target : Model ℝ)
    (target_in_range : ∀ input, target input ∈ label_range) :
    let stride : RealFunction → RealFunction :=
      fun a_model => fun input => a_model (2 * input)
    let strided_model := stride^[stride_count] model
    let max_shift : ℝ := reach / 2 ^ stride_count  -- halves with every stride
    ∃ warp : WarpOver ℝ,
      (∀ input, dist input (warp input) ≤ max_shift)
        ∧ ∀ input, strided_model (warp input) = target input := by
```

```lean
/-- **Striding `stride_count` times is squeezing by `2 ^ stride_count`.** -/
theorem striding_many_times_is_squeezing_by_two_to_the_number_of_strides
    (model : RealFunction)
    (stride_count : ℕ) :
    let stride : RealFunction → RealFunction :=
      fun a_model => fun input => a_model (2 * input)  -- every second position
    stride^[stride_count] model = COMPRESS (2 ^ stride_count) model := by
```

**Why it is true.** Induction on the number of strides: each stride is `COMPRESS 2`, and squeezes
multiply. Everything else is then the theorem for any function, read at the squeeze factor `2^k`.

**Rests on** `stride_is_squeezing`, `squeezing_twice_multiplies_the_factors`, and the theorems of the
chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) for squeezed models.

**Key takeaway:** each stride halves how far you must go along the input, and does nothing to the loss.

![Four panels against the number of strides, 0 to 6. Top left: the average and largest nearest distance halve with each stride and stay between the lower and upper bounds, while the average vertical error stays near 0.75. Top right: the average loss with a random phase stays near 0.83, while the control with phase always 0 moves between 0.44 and 0.91. Bottom left: the largest warp needed sits just under reach over 2 to the k. Bottom right: on whole-number positions only, the distance follows the bound up to 3 strides and then rises again.](strides-as-squeezing.png)

**Measured** (the last section of [`convolution.ipynb`](convolution.ipynb), seed 41, 100 phases, 200 data
points; predictions in [`PREDICTIONS-convolution-instances.md`](PREDICTIONS-convolution-instances.md), all held),
for the signal `sin(2πx + phase)`, which has reach 0.5 and slope limit `2π`:

- The average nearest distance fell from 0.147 at no stride to 0.0024 at six. No point broke either
  bound. Control: strides of three, judged with the factor two, broke the lower bound.
- The average squared loss stayed between 0.81 and 0.85 (the expected value is 0.833). Control: without
  the random phase it ran from 0.44 to 0.91.
- The largest shift needed was 0.98 to 0.99 of `0.5 / 2^k`, so the bound for one more stride is broken.
- **On whole-number positions only** (1024 samples to a period, strided by array slicing), which no
  theorem here covers: the largest distance stayed under `0.5 / 2^k` for up to 3 strides and broke it from
  4 on. The average at six strides was 0.053, which is 22 times the average on real positions. The samples
  left are too far apart to keep following the squeeze.

### Strides on whole-number positions

On whole-number positions the signal is only sampled. Measure inputs so that the samples are `spacing` apart,
and write `K = 2^k` for the squeeze after `k` strides. Two statements are **proved**, in
[`StridedSamples.lean`](StridedSamples.lean).

**The distance to the samples is at most `reach / K + (spacing / 2) √(1 + (L K)²)`**, where `L` is the slope
limit. The first term falls with the strides and the second grows with them.

```lean
theorem the_distance_to_the_samples_of_a_strided_signal_is_at_most_reach_plus_the_sampling_error
    {model : RealFunction}
    {reach : ℝ}
    {label_range : Set ℝ}
    {slope_limit : SlopeLimit}
    (model_covers : COVERS_WITHIN model reach label_range)
    (slope_is_bounded : LipschitzWith slope_limit model)
    {spacing : ℝ}
    (spacing_pos : 0 < spacing)
    (stride_count : ℕ)
    (data_point : DataPoint ℝ)
    (label_in_range : GET_LABEL data_point ∈ label_range) :
    let squeeze_factor : ℝ := 2 ^ stride_count                -- one factor of two per stride
    let strided_model := fun input => model (squeeze_factor * input)
    let samples := GET_SAMPLED_GRAPH strided_model spacing
    let distance := Metric.infDist (EMBED_DATA_POINT data_point) samples
    let squeezed_reach := reach / squeeze_factor
    let sampling_error := spacing / 2 * √(1 + (squeeze_factor * slope_limit) ^ 2)
    distance ≤ squeezed_reach + sampling_error := by
```

It is true because the squeezed curve takes the label within `reach / K`, the next sample is at most half a
spacing away, and over that the curve changes by at most `L K spacing / 2`. The wavelength is divided by `K`,
so the second term grows like the spacing over the wavelength.

**When `K × spacing` is a whole period, every sample reads the same value**, and no data point is nearer to the
samples than its label is to that value.

```lean
theorem a_stride_of_a_whole_period_leaves_only_a_flat_line_of_samples
    {model : RealFunction}
    {period spacing : ℝ}
    (model_repeats : Function.Periodic model period)
    (stride_count : ℕ)
    (stride_is_a_period : 2 ^ stride_count * spacing = period)
    (data_point : DataPoint ℝ) :
    let strided_model := fun input => model (2 ^ stride_count * input)
    let samples := GET_SAMPLED_GRAPH strided_model spacing
    let distance := Metric.infDist (EMBED_DATA_POINT data_point) samples
    let gap_to_the_flat_line := |GET_LABEL data_point - model 0|
    gap_to_the_flat_line ≤ distance := by
```

It is true because every sample then falls at the same place in the period.

Between these two, at which stride the distance turns upward is **measured** only: no lower bound that grows
with `k` is proved for strides short of a whole period.

![Log plot of the largest nearest distance against the number of strides from 0 to 10, on 1,024 samples to a period. It follows reach over 2 to the k for a few strides, then rises again, and stays below the proved bound at every stride.](strides-on-samples-fall-then-rise.png)

**Measured** (the section on sampled strides in [`convolution.ipynb`](convolution.ipynb), one seed, 200 points for
each stride): the largest distance was between 0.58 and 0.88 of the bound for strides 0 to 10, and at 10 strides,
a whole period per stride, none was below the gap to the flat line. Predictions in
[`PREDICTIONS-convolution-sampled-strides.md`](PREDICTIONS-convolution-sampled-strides.md), both held. They are checks
that the code matches the theorems, not evidence for them.

## What it explains

Why convolutional networks are cheap. The slope a layer can add is
bounded by a few numbers, and the bound does not grow with the length of
the signal. A kernel of three weights is as steep as it is, on a signal of
ten positions or a million.

Why they find local patterns. By the locality result, a squiggle made by
the layers is made from a window of the input, and the same kernel makes
it at every position.

**Measured:** shifting the signal by 5 positions shifts the output of a
convolution by 5 positions, and a layer whose weights depend on the position
does not do this.

![Signal and shifted signal, the outputs of a convolution (the shifted output and the output of the shifted signal coincide) and of a position-dependent control layer (they differ)](shift-commutes-with-convolution.png)

Why downsampling and upsampling go together in a U-shaped network. A
stride squeezes and an upsample stretches, and the two undo each other
exactly. What the proof adds is that the squeeze has a price: each stride
doubles the slope of what later layers see, and with it the frequency.

## How this meets the squiggly line

Through **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) and through the general theorem of
**nearness** (the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)). A convolution layer's slope is
set by a few kernel weights, and it makes squiggle locally. A stride is a
squeeze in the exact sense of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md): closer, steeper by the same
factor, and no better in loss. This is the first of the three answers of
the chapter [Three ways to combine slope](../../a-map/combining-slope/README.md): stacking multiplies slope.

## What depth does that channels cannot

A layer of kernel width `kernel_width` reads `kernel_width` inputs for one output, whatever its number of
channels. So no single layer of that width computes what a stack of two or more such layers can
(**proved**, [`ConvolutionDepth.lean`](ConvolutionDepth.lean)): the stack reaches an input that the single
layer never reads. The statement is at a fixed width. One layer with a kernel of width
`layer_count × (kernel_width − 1) + 1` reaches as far, with no more weights per channel.

```lean
theorem no_single_layer_of_the_same_width_computes_what_a_deeper_stack_computes
    (kernel_width : ℕ)
    (width_at_least_two : 2 ≤ kernel_width)
    (layer_count : ℕ)
    (depth_at_least_two : 2 ≤ layer_count)
    (one_layer : Signal → ℝ)
    (reads_only_its_window : ∀ signal other_signal : Signal,
      (∀ index, index < kernel_width → signal index = other_signal index) →
        one_layer signal = one_layer other_signal) :
    ∃ signal : Signal,
      one_layer signal
        ≠ (APPLY_CONVOLUTION kernel_width
            (GET_LAST_TAP_KERNEL kernel_width))^[layer_count] signal 0 := by
```

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for a signal read with strides, where the dial is the number of strides and each stride squeezes by two, and about
thirteen questions the theorem does not ask, from learning faster to having the same kernel. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | For a signal that is a function of a real position, strided `k` times: the nearest distance is at least the vertical error over `√(1 + (2^k × slope_limit)²)` and at most `reach / 2^k` (`a_strided_signal_is_squeezed_between_two_bounds`), given that the signal reaches every label within `reach` and is no steeper than `slope_limit`. A strided layer on whole-number positions is a sample of such a signal: **measured**, the upper bound held up to 3 strides and broke from 4 on ([Strides as an instance](#strides-as-an-instance-of-the-theorem-for-any-function)). |
| Vanishes | proved | For a random signal that meets the three conditions of the theorem for any function (covering, bounded slope, same distribution at every position): the average nearest distance after `k` strides is at most `reach / 2^k` (`strides_bring_a_random_signal_closer_and_leave_its_loss_alone`). The conditions have to be checked; a given signal does not have them for free. Real positions, not samples ([Strides as an instance](#strides-as-an-instance-of-the-theorem-for-any-function)). |
| Flat | proved | For the same random signal and under the same three conditions: the average loss is the same after any two numbers of strides (`strides_bring_a_random_signal_closer_and_leave_its_loss_alone`). **Measured** for a sine with a random phase: 0.81 to 0.85 over 0 to 6 strides; without the random phase 0.44 to 0.91. |
| Warp | proved | A signal that reaches every label within `reach`, strided `k` times, fits any target with values in that range after a warp of at most `reach / 2^k` (`a_strided_signal_fits_any_target_after_a_warp_halved_by_each_stride`). The positions are real numbers: a warp to a whole-number position is not covered. |
| Learns faster | open | Nothing is trained on this page. Whether a network with more strides reaches a given loss in fewer steps is not studied ([A model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md) asks it for sines). |
| Double descent | open | No test error is computed here ([Double descent](../../connection-to-double-descent/double-descent/README.md)). |
| Robustness | proved | `convolution_slope_is_at_most_summed_kernel`: when the input changes by at most `max_gap` at every position, the output of a layer changes by at most the summed kernel sizes times `max_gap`, at any length of signal. Measured: the ratio never passed 1, and a search reached 1.000 at every kernel width from 1 to 9. Each stride doubles the slope of what the later layers see (`stride_doubles_the_slope`), which is the cost of the squeeze ([the dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md) says it for networks). |
| Spectral bias | open | Not studied here: whether a convolution learns its low frequencies before its high ones ([Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md) does it for a fixed kernel). |
| Benign overfitting | open | No noisy labels are fitted here ([Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)). |
| Depth separation | proved | At a fixed kernel width: no single layer of that width, with any number of channels, computes what a stack of two or more layers computes (`no_single_layer_of_the_same_width_computes_what_a_deeper_stack_computes`, [above](#what-depth-does-that-channels-cannot)). One layer with a wider kernel reaches as far with no more weights, so the separation is in reach at a fixed width, not in the number of weights. |
| Skip and norm | open | The layers of this page have no skip and no normalisation ([Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md)). |
| Weight decay | open | Nothing is trained here. The proved slope bound is the summed sizes of the kernel weights, so smaller weights give a gentler layer, but weight decay itself is not studied ([Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)). |
| Flat minima | open | No loss is minimised here ([Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)). |
| Pruning | open | Not studied here ([Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)). |
| Forgetting | open | Not studied here ([Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)). |
| Edge of stability | open | Nothing is trained here, so no step size is chosen ([The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)). |
| Same kernel | open | Not studied here. The kernel of this page is the list of weights of a layer, which is another thing than the kernel of [Same kernel, same predictions (early access)](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md). |

## Run it yourself

The notebook [`convolution.ipynb`](convolution.ipynb)
uses a one-dimensional convolution layer on random seeded signals, and a sine
for stride. It has 8 checks that could fail, all passing, and 3 lines that are
not counted: two identities printed as "by construction, cannot fail" and one
line printed as "from the formula, one sine". The numbers below are measured
on the random kernels and signals, except where a line says otherwise: an
experiment is evidence, not a proof.

- **By hand.** Kernel `1, −2, 1`: the outputs are 0 and 0.4, and the gap
  equals the bound 0.4.
- **Slope.** Over 200 random kernels and signals of length 10, 1000 and
  100 000, the largest output gap over the bound was 0.997, 1.000 and 1.000,
  never above 1. Random gaps come near the bound only for narrow kernels (by
  kernel width 1 to 9 the largest ratio was 1.000, 1.000, 0.994, 0.982, 0.971,
  0.957, 0.944, 0.890, 0.904), so an adversarial search was added: for each
  width 1 to 9, 20 kernels, 300 steps of coordinate search over the gap. The
  largest ratio was 1.000 at every width, never above 1 (to 1e-9). With the gap lined up with the kernel signs, the kernel
  `0.5, 0.5, −1` and gap 2 give exactly 4. Control: a layer whose weights are
  scaled by a number that depends on the position is not a convolution, and
  its output gap was 1.81, 11.67 and 1001.73 times the bound at the three
  lengths. Those three numbers are the control's own scale factor at the
  chosen position, not measured from a model; they show that the length
  enters such a layer.
- **Locality.** For 1, 2 and 3 layers of width 3, changing an input beyond
  3, 6 and 9 positions left the output exactly unchanged, also with a ReLU
  between the layers; that is forced by the array indexing and is printed as
  by construction, not counted. The checks that could fail are that every
  change inside the exact reach was above 0 (smallest 0.504, 0.649 and 0.128
  for 1, 2 and 3 layers) and that the farthest input that mattered was at 3, 5 and 7
  positions (measured). That is inside the window the first theorem allows, and it is
  exactly the window of the tighter one: `layer_count × (3 − 1) + 1`
  positions is 3, 5 and 7. The measurement came first; the tighter theorem
  (`convolution_stack_reads_only_its_exact_window`) was proved after it.
- **Shift.** The largest difference between the output of the shifted signal
  and the shifted output was 0 for the convolution, and 1.179 for the
  control (the largest output is 0.872).
- **Stride.** This is not a run of a strided layer. It reads the slope of
  one hand-picked function, `sin(6x)`, and is printed as "from the formula,
  one sine" and not counted: the discrete strided convolution was not run.
  `sin(3x)` has slope 3.0000, and read at every second position 6.0000. An input step of 0.1 moved the output by at most 0.5910 (bound 0.6).
  A slope of 1.5000 became 6.0000 after two strides. That a stride is the
  squeeze `COMPRESS 2`, and that a stride after an upsampling gives back the
  model, are identities of the definitions (difference 0.0e+00, by
  construction, cannot fail): they are not evidence.
- **Strides as an instance.** The last section of the notebook has its own predictions and verdicts, not
  counted in the 8 above; its numbers are in [Strides as an instance](#strides-as-an-instance-of-the-theorem-for-any-function).
  It samples a sine and slices the array. It does not run a strided convolution layer with a kernel.

Run it with
`jupyter nbconvert --to notebook --execute --inplace book/fundamentals-convolution/convolution/convolution.ipynb`.

## What is not shown

- **Images.** The kernel here has one dimension.
- **The four claims on whole-number positions.** The claims are for real positions. On samples only an upper
  bound on the distance and the flat line at a whole period are proved; where the distance turns upward is
  **measured**.
- **Pooling as the way to downsample.** Max pooling of two lines is in
  the note on vanishing gradients, not here.
- **Padding and the edges of the signal.** The signal here goes on for
  ever in one direction.
- **Whether real kernels reach the bound.** The theorem is an upper
  limit. A trained kernel is usually gentler.

## Check yourself

1. A kernel has weights `0.5, 0.5, −1`. Two signals differ by at most 2
   everywhere. How far apart can their outputs be?
2. After four layers with kernels of width 5, how many positions can an
   output depend on, by `convolution_stack_reads_only_its_window`?
3. A model has slope at most 1.5. What is the slope limit after two
   strides of two in a row?

**Answers.** (1) The summed sizes are `0.5 + 0.5 + 1 = 2`, so at most
`2 × 2 = 4`, by `convolution_slope_is_at_most_summed_kernel`. (2) The window is
`4 × 5 = 20` positions further on by `convolution_stack_reads_only_its_window`, and
`4 × 4 = 16` further on by the tighter theorem. (3) One stride gives `2 × 1.5 = 3`
by `stride_doubles_the_slope`. A second stride is applied to the strided
model, which has slope at most 3, so it gives `2 × 3 = 6`.

**Where it comes from** (recollected): the growing receptive field of stacked convolutions is used to effect in [@vandenoord2016wavenet].

## Our contributions

No new result: this page restates the gain, window and stride of a convolution layer in the words of
this book. What is added here is a proof written in Lean.

- **New proof in Lean.** A signal read with strides keeps the four claims of the squeeze theorem
  for this book's model, with stated conditions; the proofs checked by Lean
  (`a_strided_signal_is_squeezed_between_two_bounds`,
  `strides_bring_a_random_signal_closer_and_leave_its_loss_alone`) were written for this book.
  **proved**.
- **New proof in Lean.** No single layer of a given kernel width computes what a stack of two or more
  such layers computes. The proof checked by Lean
  (`no_single_layer_of_the_same_width_computes_what_a_deeper_stack_computes`) was written for this book.
  **proved**.
- **Known.** The largest change of a convolution's output is at most the sum of the sizes of the
  kernel weights times the largest change of its input (Young's inequality, the operator norm in
  the largest-entry norm).
- **New proof in Lean.** On samples, the distance after `k` strides is at most the squeezed reach plus a
  sampling error that grows with the strides; the proof checked by Lean
  (`the_distance_to_the_samples_of_a_strided_signal_is_at_most_reach_plus_the_sampling_error`) was written for
  this book. **proved**.
- **Known.** Shift equivariance and the receptive field of stacked convolutions, and subsampling as
  a rescaling of the input, with aliasing when the samples are too far apart.

## Bibliography

- [@vandenoord2016wavenet]

Previous: [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) · Next: [Attention](../../fundamentals-attention/attention/README.md)
