# Convolution, stride and upsampling

**Proofs:** [`ConvolutionShift.lean`](ConvolutionShift.lean), [`ConvolutionStacks.lean`](ConvolutionStacks.lean), [`Convolution.lean`](../convolution/Convolution.lean), [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean), [`TentWave.lean`](../../connection-to-the-wind-tunnel/folds/TentWave.lean).
**Experiments:** [`convolution_stride.ipynb`](convolution_stride.ipynb), with the predictions written before the first run in [`PREDICTIONS-convolution-stride.md`](PREDICTIONS-convolution-stride.md) and one more check, written before the second, in [`PREDICTIONS-convolution-stride-followup.md`](PREDICTIONS-convolution-stride-followup.md). The checks of the theorems of `ConvolutionShift.lean` have their own [predictions](PREDICTIONS-convolution-stride-proved-theorems.md).
**In the repository:** the chapter [Convolution](../convolution/README.md) is the fuller account, with strides read against the four claims.

> **Why it matters.** Strides and upsampling change what a network can notice and where. This page
> states the limits.
>
> **Where it fits.** The full page behind [Convolution](../convolution/README.md).
> [Attention](../../fundamentals-attention/attention/README.md) is next.

> A convolution layer slides one short list of weights along a signal. The same few
> weights are used everywhere, so the layer cannot be steeper than the sum of their sizes
> and cannot see farther than the list is long. A stride keeps every second position,
> which squeezes the signal sideways by two. Upsampling stretches it back.

Notes from 14 Nov 2026, extended on 23 Dec 2026.

**How to read this page.** Section 1 does one layer, one stride and one upsampling by hand.
Section 2 fixes the notation. Sections 3 to 9 take the theorems one at a time: the statement in
plain words and in Lean, the idea of the proof, a picture with measured numbers. Sections 10 and 11
measure what the theorems do not cover: what a stride does to fast waves and to odd shifts, and what
sharing weights buys. If you build networks, read Section 12 first.

**Prerequisites.** *Slope* and *nearest distance* are in [Slope](../../the-squiggly-line-theorem/slope/README.md) and the [Preliminaries](../../front-and-back-matter/preliminaries/README.md). Squeezing a model is in [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md). No signal processing is assumed.

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (the notebook,
one seed, with the number of draws), **argued** (a reason in words), **recollected** (from the
literature, not checked here) or **open**.

## 1. One layer, one stride, one upsampling, by hand

Take the signal `1, 2, 4, 4, 1, 0, 0` and the kernel `1, 0, -1`. Put the kernel at a position,
multiply number by number, and add. At position 2 that is `1×4 + 0×4 + (−1)×1 = 3`. Doing it at
all five positions where the kernel fits gives `−3, −2, 3, 4, 1`.

- **Stride 2** keeps every second output: `−3, 3, 1`.
- **Upsampling by repeating** writes each number twice: `−3, −3, 3, 3, 1, 1`. It is not the
  output we had before the stride: `−2` and `4` are gone.
- **Transposed convolution** puts zeros between the numbers and then convolves. On the flat input
  `1, 1, 1, …` with the kernel `1, 3, 1` it gives `2, 3, 2, 3, …`: stripes from a flat signal.

![A diagram of the worked example: a row for the signal 1, 2, 4, 4, 1, 0, 0; the kernel 1, 0, -1 placed at position 2 with the sum that gives 3; the output row -3, -2, 3, 4, 1; the strided row -3, 3, 1; the repeated row -3, -3, 3, 3, 1, 1; and a striped row 2, 3, 2, 3 for a transposed convolution of a flat input.](diagram-convolve-stride-and-upsample-by-hand.png)

*Drawn by the notebook from the numbers it computed.*

## 2. Setting and notation

A **signal** is one number for each position. A **kernel** of width `n` is `n` weights. One layer is
`output[p] = kernel[0] × signal[p] + … + kernel[n−1] × signal[p + n − 1]`, which Lean calls
`APPLY_CONVOLUTION`. Deep-learning libraries call this convolution; mathematics calls it
cross-correlation, because the kernel is not flipped. The signal here has one dimension.

**Stride** and **upsampling** are stated in Lean for a signal that is a function of a **real**
position: a stride is `input ↦ model(2 × input)` and upsampling is `input ↦ model(input / 2)`.
A network works on whole-number positions, which is a sample of such a function. The difference
matters. Sections 7 to 9 have theorems about samples too (`KEEP_EVERY_SECOND` keeps every second
sample and `REPEAT_EVERY_SAMPLE` writes each one twice), and Sections 7, 10 and 11 measure the rest.

`COMPRESS factor model` is `input ↦ model(factor × input)`. `COVERS_WITHIN model reach labels`
says that within `reach` of any position the model takes every value in `labels`.

## 3. Strides: closer, and no better in loss

### The two bounds

*In plain words.* A signal that reaches every label within a fixed distance, and is no steeper
than a limit, is read with `k` strides. Its distance to a data point is then at most the reach
divided by `2^k`, and at least the vertical error divided by a factor that grows with `2^k`.

```lean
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

*Read aloud:* after `k` strides, the vertical error over the new Pythagoras factor is at most the
nearest distance, which is at most the reach over `2^k`.

*Why it is true.* `k` strides are one squeeze by `2^k`. A squeeze divides the reach by the factor
and multiplies the slope limit by it. The rest is the two bounds of
[Slope](../../the-squiggly-line-theorem/slope/README.md) and [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md).

![Distance against the number of strides from 0 to 6 on a log scale. The average nearest distance and the average lower bound lie on each other and halve with each stride, below the upper bound 0.5 over 2 to the k. The average vertical error stays level near 0.34.](a-strided-signal-stays-between-two-bounds.png)

**Measured** on a tent wave (up and down once per unit of position, reach 1/2, slope 2), 200
shifts, 200 data points: no pair out of 280,000 broke either bound. The average nearest distance
fell from 0.150 to 0.0026 while the average vertical error stayed at 0.335 (lower is better for
both). The lower bound is reached (the two averages agree to rounding): the tent is straight with one
slope size, and for labels between 0 and 1 the nearest point lies on the neighbouring piece. The
control, a lower bound that keeps the slope at 2 for every `k`, was broken 240,000 times.

> **Key takeaway.** Each stride halves how far you must go along the input. It does not move the vertical error, which is what the loss sees.

### The average loss does not move

*In plain words.* Take a random signal whose output is spread the same way at every position. Then
striding it brings it closer to the data on average, and changes no expected loss.

```lean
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

*Read aloud:* the average nearest distance is at most the reach over `2^k`, and the average loss
after `k` strides equals the average loss after any other number of strides.

*Why it is true.* A strided draw is a draw of the squeezed random signal. Squeezing moves which
position you read, and every position has the same spread of outputs, so the loss cannot tell.

The tent wave with a random shift meets the three conditions
(`the_tent_wave_meets_the_conditions_of_the_theorem`, **proved**).

![Two panels against the number of strides. Left: the average and largest nearest distance of the tent wave halve with each stride and stay under the bound 0.5 over 2 to the k, while the average vertical error stays level. Right: the average squared loss with a random shift stays level just above one sixth, while with the shift fixed at 0 it jumps between 0.01 and 0.20.](strides-bring-a-tent-wave-closer-and-leave-the-loss.png)

**Measured** with 200 equally spaced shifts and 200 data points (`x` in [0, 0.2], `y = 5x`): the
average squared loss was 0.1685 at every `k` from 0 to 6 (the exact value is 1/6; lower is
better). The largest nearest distance was 0.89 to 0.996 of the bound, so the bound for one more
stride is broken. The control, the shift fixed at 0, had a loss between 0.014 and 0.196.

> **Key takeaway.** A stride buys nearness along the input and buys nothing in loss. The loss is flat only if the signal looks the same everywhere.

## 4. A stride is a squeeze, and it doubles the slope limit

### The stride

*In plain words.* Reading a signal at every second position is squeezing it sideways by two.

```lean
theorem stride_is_squeezing
    (model : RealFunction) :
    let strided_model : RealFunction := fun input => model (2 * input)  -- every second position
    let squeezed_model := COMPRESS 2 model
    strided_model = squeezed_model := by
```

*Read aloud:* the strided model and the model squeezed by two are the same function.

*Why it is true.* It is the definition of `COMPRESS`, read at the factor two. Its use is that
everything proved about squeezing now applies to strides. Many strides multiply their factors
(`striding_many_times_is_squeezing_by_two_to_the_number_of_strides`).

![A signal made of straight pieces, the same signal squeezed sideways by two, and orange dots at every second position of the first. The dots lie on the squeezed signal.](a-stride-is-the-signal-squeezed-by-two.png)

The dots and the squeezed curve agree with difference 0 (**measured**). That is forced by the
definitions, so it is a picture and not evidence. A squeeze by three differs by up to 1.60.

> **Key takeaway.** A stride is not a new operation to analyse: it is a squeeze.

### The slope

*In plain words.* If the signal is no steeper than a limit, the strided signal is no steeper than
twice that limit.

```lean
theorem stride_doubles_the_slope
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model) :
    let strided_slope_limit := 2 * slope_limit  -- the same climb over half the run
    let strided_model : RealFunction := fun input => model (2 * input)
    LipschitzWith strided_slope_limit strided_model := by
```

*Read aloud:* slope at most `L` before the stride means slope at most `2L` after it.

*Why it is true.* The strided signal makes the same climb over half the run. So what later layers
see wiggles twice as often per position.

![Left: the steepest slope after a stride against the steepest slope before, for 100 signals on real positions, all on the line of twice. Right: on samples, a histogram of the largest step after a stride over the largest step before, mostly between 0.6 and 1.4 for white noise, with the slow sine at 2.](a-stride-and-the-steepest-slope.png)

On real positions the steepest slope was exactly doubled for all 100 signals, and a limit of 1.9
times is broken (**measured**). On samples a step after a stride is two old steps, so it is at
most doubled (**argued**). For 200 white-noise signals the median rise was 0.90, not 2: two steps
of noise often cancel. For a slow sine it was 2.00 (**measured**).

> **Key takeaway.** A stride doubles the slope limit. A smooth signal uses all of it; noise need not.

## 5. One layer is no steeper than its summed kernel

*In plain words.* Change every input by at most `d`. No output of the layer changes by more than
`d` times the sum of the sizes of the weights, however long the signal is.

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

*Read aloud:* the output gap is at most the summed sizes of the weights times the input gap.

*Why it is true.* An output difference is a sum of weights times input differences. Each input
difference is at most `d`, so the sum is at most `d` times the summed sizes.

![Left: the largest output change against the bound, for random changes and 1,800 random kernels of width 1 to 9; all dots are on or below the diagonal. Right: the true worst case of a stack of layers over the product of the layer bounds, falling from 1 at one layer to 0.01 at twelve.](output-change-against-the-kernel-bound.png)

**Measured**, 200 kernels for each width 1 to 9: the ratio of output change to bound never passed
1, and a change that follows the signs of the weights reached it (to within `5e-16`). The control,
the plain sum of the weights instead of the sum of sizes, was broken by a factor of up to 6720.

### A stack of layers

*In plain words.* For a **stack**, multiplying the layer bounds gives a bound: `L` layers change an
output by at most the summed sizes to the power `L`, times the change of the input.

```lean
theorem a_stack_of_convolutions_moves_by_at_most_the_summed_kernel_to_the_power_of_the_layer_count
    (kernel_width : ℕ)
    (kernel : Kernel)
    (layer_count : ℕ)
    {signal other_signal : Signal}
    {max_gap : ℝ}
    (signals_are_close : ∀ position, |signal position - other_signal position| ≤ max_gap)
    (position : ℕ) :
    let layer := APPLY_CONVOLUTION kernel_width kernel
    let output_gap := |layer^[layer_count] signal position - layer^[layer_count] other_signal position|
    let kernel_size := ∑ j ∈ Finset.range kernel_width, |kernel j|
    output_gap ≤ kernel_size ^ layer_count * max_gap := by
```

*Read aloud:* after `layer_count` layers the output gap is at most the summed sizes, to that power,
times the input gap.

*Why it is true.* One layer multiplies the largest gap by at most the summed sizes (the theorem
above), and every output of one layer is an input of the next.

When is it reached? For one layer always, by moving each input in the direction of the sign of its
weight (`the_one_layer_bound_is_reached`). For a stack it is reached when no weight is negative
(`the_stack_bound_is_reached_when_no_weight_is_negative`). In general it is not: two layers of the
kernel `1, 1, −1` move an output by at most 7 times the input change, while the product is 9
(`the_stack_bound_is_not_reached_by_two_layers_of_one_one_minus_one`). All are **proved**.

The right panel of the figure above shows how loose the product is. For eight layers of width 3 with different Gaussian weights the true worst case was a
median 0.081 of the product (200 stacks; the largest was 0.71). At twelve layers it was 0.011.

> **Key takeaway.** For one layer the sum of weight sizes is exact (**proved**). For a deep stack the product of those sums overstates many times over (a median of 12 times at eight layers).

## 6. How far a stack can see

*In plain words.* One output depends only on the inputs under its kernel. After `L` layers of
width `n` it depends only on `L × (n − 1) + 1` inputs.

```lean
theorem convolution_reads_only_under_its_kernel
    (kernel_width : ℕ)
    (kernel : Kernel)
    {signal : Signal}
    {other_signal : Signal}
    {position : ℕ}
    (signals_agree : ∀ index, position ≤ index →
      index < position + kernel_width → signal index = other_signal index) :
    let output       :=
      APPLY_CONVOLUTION kernel_width kernel signal position
    let other_output :=
      APPLY_CONVOLUTION kernel_width kernel other_signal position
    output = other_output := by
```

*Read aloud:* two signals that agree under the kernel give the same output there.

```lean
theorem convolution_stack_reads_only_its_exact_window
    (kernel_width : ℕ)
    (kernel : Kernel)
    (layer_count : ℕ) :
    let reach_of_one_layer := kernel_width - 1          -- the positions a kernel reads beyond its own
    let window_reach := layer_count * reach_of_one_layer
    ∀ {signal : Signal} {other_signal : Signal} {position : ℕ},
      let signals_agree := ∀ index, position ≤ index →
        index ≤ position + window_reach → signal index = other_signal index
      let output       :=
        (APPLY_CONVOLUTION kernel_width kernel)^[layer_count] signal position
      let other_output :=
        (APPLY_CONVOLUTION kernel_width kernel)^[layer_count] other_signal
          position
      signals_agree → output = other_output := by
```

*Read aloud:* after `L` layers of the same kernel, signals that agree up to `L × (n − 1)` positions
ahead give the same output.

*Why it is true.* A kernel reads its own position and the `n − 1` after it. Each layer adds that
much to the reach. The Lean statement is for one kernel repeated, with no other operation between.

![Three panels. Left: measured number of inputs one output reads against the number of layers, for widths 3 and 5, on the lines L times (n minus 1) plus 1. Middle: share of squared weight against offset for twenty layers of width 3, a narrow hump inside the middle half of a window of 41, against a flat line for one wide layer. Right: inputs read with a stride of 2 after each layer, growing from 3 to 127, against 3 to 13 without strides.](how-far-a-stack-of-layers-can-see.png)

**Measured:** for widths 3 and 5 and 1 to 6 layers, the farthest input that changed an output was
exactly `L × (n − 1)` positions away, and a window one shorter was broken.

Two things the theorem does not say:

- **The far edge hardly matters** (**measured**). Twenty linear layers of width 3 with Gaussian weights have a
  window of 41. The middle 21 positions held a median 99.9 per cent of the summed squared weights
  (200 stacks; the lowest was 82 per cent). One layer of 41 Gaussian weights held 51 per cent
  there. These are random weights with no nonlinearity; trained networks were not measured.
- **The window of a stack with strides** is not in that statement. It is the next one.

### A stride after every layer

*In plain words.* With a stride of 2 after each of `L` layers of width `n`, one output reads at
most `(n − 1) × (2^L − 1) + 1` inputs, and the input at the far end of that window is read.

```lean
theorem a_strided_stack_reads_only_its_window
    (kernel_width : ℕ)
    (kernel : Kernel)
    (layer_count : ℕ) :
    ∀ {signal other_signal : Signal} {position : ℕ},
      let window_start := position * 2 ^ layer_count
      let window_reach := (kernel_width - 1) * (2 ^ layer_count - 1)
      let layers := (APPLY_STRIDED_LAYER kernel_width kernel)^[layer_count]
      (∀ index, window_start ≤ index → index ≤ window_start + window_reach →
        signal index = other_signal index) →
      layers signal position = layers other_signal position := by
```

*Read aloud:* signals that agree from `position × 2^L` for `(n − 1) × (2^L − 1)` places further give
the same output of the strided stack.

*Why it is true.* Going back one layer, the start of the window doubles, and the far end doubles and
moves on by `n − 1`. That the far end is really read is
`the_far_end_of_the_window_of_a_strided_stack_is_read`: a change there alone moves the output by the
last weight to the power `L` times the change, which is not zero unless the last weight is.

For width 3 this is `2 × (2^L − 1) + 1` inputs: 3, 7, 15, 31, 63, 127 for one to six layers. The
right panel of the figure above has the measured counts.

> **Key takeaway.** The window is a hard limit, computed from the shapes alone, and strides widen it quickly. Inside it, a deep stack with random weights listens mostly to the middle.

## 7. Upsampling, and the way back

*In plain words.* Upsampling is a squeeze by one half. Upsample and then stride, and you have the
signal you started with.

```lean
theorem upsampling_is_squeezing_by_one_half
    (model : RealFunction) :
    let upsampled_model : RealFunction := fun input => model (input / 2)  -- each position read twice
    let squeezed_model := COMPRESS (1 / 2) model
    upsampled_model = squeezed_model := by
```

*Read aloud:* reading at half the position is squeezing by one half.

```lean
theorem stride_after_upsampling_gives_the_signal_back
    (model : RealFunction) :
    let upsampled_model := COMPRESS (1 / 2) model
    let restored_model  := COMPRESS 2 upsampled_model
    restored_model = model := by
```

*Read aloud:* squeeze by one half, then by two, and nothing has changed.

*Why it is true.* Squeezes multiply their factors, and `1/2 × 2 = 1`.

![Left: a sine on 24 samples; striding and then repeating gives a staircase that misses the signal, repeating and then striding gives it back exactly. Right: the relative error of both orders against the frequency of the sine; repeat then stride is at zero, stride then repeat rises from 0.09 to 1.34.](only-one-order-gives-the-signal-back.png)

### The same on samples

*In plain words.* Write every sample twice, then keep every second one. The signal is back, sample
for sample.

```lean
theorem keeping_every_second_after_repeating_gives_the_signal_back
    (signal : Signal) :
    let repeated_then_strided := KEEP_EVERY_SECOND (REPEAT_EVERY_SAMPLE signal)
    repeated_then_strided = signal := by
```

*Read aloud:* repeating and then striding does nothing.

*Why it is true.* The kept sample number `p` sits at position `2p` of the repeated signal, which is
a copy of sample `2p // 2 = p`.

![A staircase made by writing each of ten samples twice, with a dot on every second position and a cross for the sample before; each dot sits on its cross.](repeat-then-stride-returns-every-sample.png)

**Measured**, 200 white-noise signals of 1024 samples: the difference was exactly 0. The control,
stride first and repeat second, differed by at least 3.47 in every one.

> **Key takeaway.** Repetition loses nothing, and a stride can take it straight out again.

**Read the order.** Both theorems above are upsample first, stride second. A U-shaped network
(**recollected**) goes the other way: down, then up. On real positions both orders give the signal
back, because nothing is lost by a squeeze of a function. **On samples they do not.** A stride
throws half the samples away. **Measured** on 1024 samples: repeat then stride gave the signal
back with difference 0. Stride then repeat had a relative error of 0.99 on white noise, 0.09 on a
sine of 0.02 cycles per sample and 1.34 at 0.4 cycles per sample (lower is better). The figure
at the start of this section shows both orders.

*In plain words.* Stride first and repeat second, and some signals do not come back.

```lean
theorem repeating_after_a_stride_does_not_give_every_signal_back :
    ∃ signal : Signal, REPEAT_EVERY_SAMPLE (KEEP_EVERY_SECOND signal) ≠ signal := by
```

*Read aloud:* there is a signal that stride then repeat changes.

*Why it is true.* On the signal 0, 1, 0, 1 the stride keeps only the zeros.

### Transposed convolution

The other common way up puts zeros between the samples and then convolves. By the arithmetic of
Section 1, on a flat signal with kernel `(a, b, c)` the outputs alternate between `a + c` and `b`
(**argued**; **measured** exactly for 200 random kernels). They are flat only if `a + c = b`.
Repeating first and then convolving gave a flat output for all 200.

![Output for a flat input of ones. Zeros between the samples followed by the kernel 1, 3, 1 gives a zigzag between 0.8 and 1.2 after scaling; repeating each sample and then the same kernel gives a flat line.](transposed-convolution-stripes-a-flat-signal.png)

> **Key takeaway.** Up then down returns the signal. Down then up does not, and a transposed convolution can draw stripes on the way.

## 8. A convolution moves with its input

*In plain words.* Shift the input by some places and convolve. You get the old output, shifted by
the same places. Standard name: **shift equivariance**.

```lean
theorem convolution_moves_with_its_input
    (kernel_width : ℕ)
    (kernel : Kernel)
    (signal : Signal)
    (shift : ℕ) :
    let convolved_shifted := APPLY_CONVOLUTION kernel_width kernel (SHIFT_SIGNAL shift signal)
    let shifted_convolved := SHIFT_SIGNAL shift (APPLY_CONVOLUTION kernel_width kernel signal)
    convolved_shifted = shifted_convolved := by
```

*Read aloud:* convolving the shifted signal equals shifting the convolved signal.

*Why it is true.* Every position uses the same weights on the inputs that start there. Move the
inputs and the sums move with them. `SHIFT_SIGNAL shift signal` reads `signal` `shift` places
further on; a signal here has no right edge, so nothing falls off.

### After a stride, even shifts still carry over

*In plain words.* Keep every second output. Now an input shift of `2k` places gives an output shift
of `k` places.

```lean
theorem strided_convolution_moves_half_as_far_for_an_even_shift
    (kernel_width : ℕ)
    (kernel : Kernel)
    (signal : Signal)
    (shift : ℕ) :
    let strided_of_shifted :=
      KEEP_EVERY_SECOND
        (APPLY_CONVOLUTION kernel_width kernel (SHIFT_SIGNAL (2 * shift) signal))
    let shifted_strided :=
      SHIFT_SIGNAL shift
        (KEEP_EVERY_SECOND (APPLY_CONVOLUTION kernel_width kernel signal))
    strided_of_shifted = shifted_strided := by
```

*Read aloud:* shift by twice as much before the layer, and the strided output shifts by that much.

*Why it is true.* Output `p` of the strided layer is output `2p` of the layer. Moving the input by
`2k` turns it into output `2p + 2k = 2 (p + k)`, which is strided output `p + k`.

The theorem says nothing about an input shift by an odd number. That no output shift matches one,
for a suitable signal, is **proved** in Section 10.

![Three panels. Without a stride, the output of an input moved by 4 lies on the output moved by 4. With a stride of 2, an input moved by 4 lies on the strided output moved by 2. With a stride of 2 and an input moved by 3, the crosses match neither the strided output moved by 1 nor by 2.](shifts-pass-through-a-convolution-and-only-even-ones-through-a-stride.png)

**Measured**, 20 random kernels of each width 1 to 9, shifts up to 17: with no stride and with even
shifts the largest difference was 0 (2,880 and 1,440 cases). Controls: a shift one place larger
differed by up to 20; for odd input shifts the median difference was 6.9 against a move by `k` and
6.6 against `k + 1`.

> **Key takeaway.** A convolution is shift equivariant. After a stride of two it is so only for even shifts.

## 9. A small blur weakens fast waves

*In plain words.* Average each sample with its two neighbours, with weights one quarter, one half,
one quarter. A wave of `f` cycles per sample comes out `cos²(πf)` times as tall: a slow wave
passes almost whole, the fastest wave (half a cycle per sample) is removed.

```lean
theorem small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency
    (frequency phase position : ℝ) :
    let wave := fun any_position : ℝ =>
      cos (2 * π * frequency * any_position + phase)
    let blurred :=
      (wave (position - 1) + 2 * wave position + wave (position + 1)) / 4
    let gain := cos (π * frequency) ^ 2
    blurred = gain * wave position := by
```

*Read aloud:* the blurred value is the squared cosine of `π` times the frequency, times the middle
value.

*Why it is true.* The two neighbours of a cosine add up to `2 cos(2πf)` times the middle one. The
average is then `(1 + cos 2πf) / 2`, which is `cos²(πf)`.

![The gain of the blur against frequency from -1 to 1. Measured dots lie on the curve cos squared of pi f, which is 1 at frequency 0 and 0 at one half. A dashed curve, cos of pi f without the square, goes negative and misses the dots.](the-small-blur-keeps-the-squared-cosine-of-a-wave.png)

**Measured**, 10,000 draws of frequency, phase and position: the largest miss was `8e-15`. The
control, the cosine without the square, missed by up to 2.0.

> **Key takeaway.** The blur is a filter with a known gain: it spares slow waves and removes the fastest.

## 10. What a stride does to fast waves and to odd shifts

This section is all about samples. It has two theorems, on the folding of fast waves and on a shift
by one, and the measured sizes of both effects.

**Fast waves fold.** A wave of `f` cycles per sample becomes one of `2f` cycles after a stride,
as long as `f` is at most 0.25. Faster waves cannot be told from slower ones: they come out at
`|2f − round(2f)|`, with the phase kept or reversed (**proved**, below; **measured** at six
frequencies; the name is aliasing). A wave at 0.4 comes out at 0.2, looking like a wave at 0.1 that was there all along.
The blur of [Section 9](#9-a-small-blur-weakens-fast-waves) before the stride keeps `cos²(πf)` of a
wave's amplitude (**proved**): 0.90 at `f = 0.1`, 0.095 at `f = 0.4` (**measured** on strided waves,
matching to `1e-15`).

![Left: cycles per sample after a stride against before, rising to 0.5 at 0.25 and falling back to zero at 0.5, with measured dots on it. Right: the share of amplitude a blur keeps, falling from 1 to 0 with frequency, with measured dots on the curve.](fast-waves-fold-under-a-stride.png)

```lean
theorem a_stride_reads_a_wave_as_the_wave_of_the_folded_frequency
    (frequency phase : ℝ)
    (position : ℕ) :
    let whole_turns := round (2 * frequency)
    let left_over := 2 * frequency - whole_turns
    let folded := |left_over|
    let folded_phase := if 0 ≤ left_over then phase else -phase
    folded ≤ 1 / 2 ∧
      cos (2 * π * frequency * (2 * position) + phase)
        = cos (2 * π * folded * position + folded_phase) := by
```

*Read aloud:* a wave of `f` cycles per sample, read at every second sample, is a wave of
`|2f − round(2f)|` cycles per sample, which is at most one half.

*Why it is true.* A whole number of turns does not show at whole positions, and the sign of what is
left only reverses the phase.

**A shift by one changes the answer.** Shift the input of a stride-2 layer by two samples and the
output shifts by one, exactly (**proved**, [Section 8](#8-a-convolution-moves-with-its-input)). Shift it
by one and the output is a different signal
(**measured**, white noise of length 512, 200 random kernels of width 3): a median relative change
of 1.41, where 0 would mean no change. With the blur before the stride the change was 0.86, and
the median ratio of the two was 0.66. So the blur helps, and does not cure.

*In plain words.* For a kernel whose weights at even and at odd offsets give different sums on the
signal 0, 1, 0, 1, a shift by one is matched by no output shift at all.

```lean
theorem a_shift_by_one_is_not_carried_by_a_strided_layer
    (kernel_width : ℕ)
    (kernel : Kernel)
    (sums_differ :
      ∑ j ∈ Finset.range kernel_width, kernel j * ALTERNATING_SIGNAL j
        ≠ ∑ j ∈ Finset.range kernel_width, kernel j * ALTERNATING_SIGNAL (j + 1))
    (output_shift : ℕ) :
    let strided_of_shifted :=
      APPLY_STRIDED_LAYER kernel_width kernel (SHIFT_SIGNAL 1 ALTERNATING_SIGNAL)
    let shifted_strided :=
      SHIFT_SIGNAL output_shift
        (APPLY_STRIDED_LAYER kernel_width kernel ALTERNATING_SIGNAL)
    strided_of_shifted ≠ shifted_strided := by
```

*Read aloud:* if the two sums differ, the strided output of the shifted signal is not the strided
output moved by any number of places.

*Why it is true.* On this signal the strided layer reads the odd weights, and on the shifted signal
the even ones. Both outputs are constant, so if the two sums differ neither is a shift of the other.

![A histogram over 200 kernels of the relative change in the output of a stride-2 layer when the input is shifted by one sample. Without blur the changes centre near 1.4; with a blur before the stride they centre near 0.9.](a-shift-by-one-changes-a-strided-output.png)

The page [The Fourier lift](../../connection-to-the-shape-of-a-network/fourier-lift/README.md) shows
a shift property for a Fourier kernel, which is a different thing.

> **Key takeaway.** A stride is harmless to slow signals and not to fast ones. For odd shifts it also breaks the promise that shifting the input shifts the output.

## 11. What sharing the weights buys

A convolution on a signal of 64 positions with width 3 has 3 weights. A dense layer from 64 to 64
has 4096. Both can express the true rule used here, `output[p] = 0.5 x[p] + x[p+1] − 0.5 x[p+2]`
(positions wrap around), with noise of size 0.1 added. Both are fitted by least squares.

![Two panels of test squared error against the number of training signals. Left, the true rule is the same at every position: the convolution sits at the noise level from 2 signals on, while the dense layer stays near 1, spikes at 64 and reaches the noise only after 128. Right, the true rule differs by position: the convolution stays near 1.5 for every count and the dense layer learns it from 128 signals.](weight-sharing-needs-fewer-examples.png)

**Measured**, medians of 20 draws, 200 test signals:

| training signals | convolution | dense |
|---|---|---|
| 8 | 0.0101 | 1.33 |
| 64 | 0.0100 | 2.52 |
| 256 | 0.0100 | 0.0133 |

(test squared error, lower is better; the noise alone is 0.01). The dense spike at 64 signals is
where it has as many unknowns per output as examples, the peak of
[Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md).
The control is a true rule with different weights at each position: the convolution stayed at 1.49
with 128 signals, where the dense layer reached 0.020. Sharing weights is an assumption, and it
pays only when the assumption is true.

> **Key takeaway.** Weight sharing turns 4096 unknowns into 3. That is worth a great deal if the rule is the same everywhere, and nothing if it is not.

## 12. What to do with it

1. **Compute the window before you train.** For `L` layers of width `n` without strides it is
   `L × (n − 1) + 1` (**proved** for one linear kernel repeated; **measured** exact). With a
   stride of 2 after each width-3 layer it is `2 × (2^L − 1) + 1` (**proved**, Section 6). If the label
   depends on inputs farther apart than that, no setting of the weights can use them (**argued**
   for networks with a pointwise nonlinearity: the reach is the same).
2. **Do not count on the edge of the window.** Leave a margin: more layers or strides than the
   bare window asks for (**argued** from the measurement of random linear stacks in Section 6).
3. **Check a layer's gain by the sum of the sizes of its weights.** It is the exact largest change
   for one layer (**proved**, Section 5). Do not read the product over many
   layers as what the network does; it was far too large (**measured**).
4. **Blur before you stride** when the signal has fast detail and the answer should not depend on a
   one-sample shift. The blur keeps `cos²(πf)` of a wave (**proved**, Section 9); that it shrinks the
   change under a shift is **measured** (Section 10). The price is the fast detail itself: 90 per cent
   of the amplitude at 0.4 cycles per sample.
5. **To go up, repeat or interpolate and then convolve.** Repetition loses nothing (**proved**,
   Section 7). A transposed convolution stripes a flat signal unless its weights happen to balance
   (**measured** and by hand).
6. **In a down-and-up network, carry the fine detail around the bottleneck** with a skip
   connection. Down then up cannot bring back what the stride dropped (**measured**; that U-shaped
   networks use such skips is **recollected**).
7. **Share weights when the rule is the same at every position.** It saved more than a factor of
   thirty in training signals here (**measured**). Where position matters, the convolution did
   not learn it at any count tried (**measured**, the control).
8. **Count each stride as a doubling of slope for what comes after** (**proved** as a limit). On a
   smooth signal the whole doubling is used.
9. **Test shift robustness with odd shifts.** A stride-2 convolution passes every even shift exactly
   (**proved**, Section 8), so a test with even shifts cannot find the problem. With `L` strides of 2
   the harmless shifts are the multiples of `2^L` (**argued**, by repeating the theorem; no
   nonlinearity or padding is in it).

## How this meets the squiggly line

Through **slope** and through the general theorem. A convolution layer's slope is set by a few
kernel weights, and it makes squiggle locally. A stride is a squeeze in the exact sense of
[`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean): closer,
steeper by the same factor, and no better in loss.

## What is not shown

- **Images.** The kernel here has one dimension, and there is one channel.
- **Whole-number positions.** The statements about reach, slope limit and loss under strides are for
  real positions. What happens to them on samples is measured here and in
  [Convolution](../convolution/README.md), not proved.
- **Sizes of the odd-shift effect.** That a shift by one has no matching output shift is proved for
  one signal. How large the change is on other signals, and how much a blur shrinks it, is measured.
- **Transposed convolution stripes** and **weight sharing** have no Lean theorem here.
- **Stacks of different kernels.** The stack bound and the two windows are proved for one kernel
  repeated, with nothing between the layers.
- **Trained networks.** Nothing here was trained by gradient descent. The concentration of the
  window was measured for random linear layers only.
- **Pooling as the way to downsample.** Max pooling of two lines is in
  [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md).
- **Padding and the edges of the signal.** The signal here goes on for ever in one direction, or
  wraps around in some of the experiments.

## Run it yourself

From the repository root:

```
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-convolution/convolution-stride-and-upsampling/convolution_stride.ipynb
```

CPU only, well under a minute. It writes the figures and `convolution_stride_results.json`. All 44
checks and hypotheses held, controls included (one seed). Several of the 44 are true by construction,
cannot fail on correct code and are not evidence: T4, T7, P1, P2, P3, the sign-aligned reach of T2,
"never above 2" of H5, the shift by two of H7, H8 and its control, and the narrower-window controls of
T3 and H4 and the 1.9 control of T5 (which follow from their main checks).

## Check yourself

1. A kernel is `1, 0, −1`. Every input changes by at most 0.5. How much can an output change?
2. Five layers of width 3. How many inputs can one output read without strides, and with a stride
   of 2 after each layer?
3. A flat signal of ones goes through a transposed convolution with kernel `2, 4, 1`. What comes
   out?
4. A wave of 0.35 cycles per sample is strided by 2. Where does it appear?
5. The input of a convolution layer without stride is shifted by 7. How does the output move?
6. The input of a stride-2 layer is shifted by 6. How does the output move? And for 5?
7. Each of `3, 1, 4` is written twice and every second number is kept. What is left?
8. What does the blur `[1, 2, 1] / 4` keep of a wave of a quarter cycle per sample?

**Answers.** (1) `(1 + 0 + 1) × 0.5 = 1`, by `convolution_slope_is_at_most_summed_kernel`.
(2) `5 × 2 + 1 = 11` without strides (`convolution_stack_reads_only_its_exact_window`), and
`2 × (2^5 − 1) + 1 = 63` with them (`a_strided_stack_reads_only_its_window`). (3) It alternates between `a + c = 3`
and `b = 4`. (4) At `|0.7 − 1| = 0.3` cycles per sample. (5) By 7 places
(`convolution_moves_with_its_input`). (6) By 3 places
(`strided_convolution_moves_half_as_far_for_an_even_shift`); for 5 the theorem promises nothing.
(7) `3, 1, 4` (`keeping_every_second_after_repeating_gives_the_signal_back`).
(8) `cos²(π/4) = 1/2`, by `small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency`.

## Key takeaways

- **A convolution is small and local.** Its gain is at most the sum of its weight sizes, and its
  window is `L × (n − 1) + 1` positions, or `(n − 1) × (2^L − 1) + 1` with a stride after every
  layer (**proved**).
- **A stride is a squeeze.** It doubles the slope limit, halves the reach and leaves the expected
  loss of a random signal that looks the same everywhere alone (**proved**, on real positions).
- **Shifts pass through a convolution, and even shifts through a stride of two** (**proved**).
- **A small blur keeps `cos²(πf)` of a wave** (**proved**), so it removes the fastest waves before
  a stride can fold them.
- **On samples a stride loses information.** Up then down returns the signal (**proved** for
  repetition); down then up does not. Fast waves fold, and a shift by one can have no matching
  output shift (**proved**; how large the change is, **measured**).
- **Sharing weights saves examples** only when the rule is the same everywhere (**measured**).

## Our contributions

No new result as theory: this page restates standard facts on convolution, subsampling and aliasing,
and adds small measurements of its own.

- **New measurement.** In 200 random linear stacks of twenty layers of width 3, the middle 21 of
  the 41 positions in the window held a median 99.9 per cent of the summed squared weights (the
  lowest was 82 per cent). **measured**.
- **New measurement.** For stacks of eight layers of width 3 with Gaussian weights, the true worst
  case was a median 0.081 of the product of the layer bounds (200 stacks). **measured**.
- **New measurement.** A shift of the input by one sample changed the output of a stride-2 layer by
  a median relative 1.41, and by 0.86 with a small blur before the stride (white noise, 200 random
  kernels). **measured**.
- **New proof in Lean.** A small blur scales a wave by the squared cosine of its frequency, and a
  stack of convolutions reads only its exact window; the proofs checked by Lean
  (`small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency`,
  `convolution_stack_reads_only_its_exact_window`) were written for this book. **proved**.
- **New proof in Lean.** The window of a stack with a stride after every layer, a shift by one
  matched by no output shift after a stride, and the folded frequency of a strided wave; the proofs
  checked by Lean (`a_strided_stack_reads_only_its_window`,
  `a_shift_by_one_is_not_carried_by_a_strided_layer`,
  `a_stride_reads_a_wave_as_the_wave_of_the_folded_frequency`) were written for this book. **proved**.
- **Known.** The effective receptive field (Luo and others 2016 [@luo2016receptive]), and loss of shift invariance
  under striding with blurring as the remedy (Zhang 2019 [@zhang2019shiftinvariant]).
- **Known.** Aliasing under subsampling (the sampling theorem), checkerboard stripes from
  transposed convolution, and weight sharing needing fewer examples.
