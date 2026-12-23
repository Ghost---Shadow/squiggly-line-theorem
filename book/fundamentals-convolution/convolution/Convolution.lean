/-
Convolution, stride and upsampling.

* **Slope.** A convolution layer is no steeper than the summed sizes of its
  kernel weights, whatever the length of the signal.
* **Locality.** An output depends only on the inputs under the kernel. After
  `layer_count` layers with a kernel of width `kernel_width`, it depends only
  on the inputs within `layer_count * kernel_width` of it.
* **Stride.** Reading every second position is squeezing by two, in the sense
  of `Compression.lean`, so it doubles the slope. Upsampling is squeezing by
  one half, and undoes it.

| Name                  | Meaning                                           |
|-----------------------|---------------------------------------------------|
| `Signal`              | a signal: one number for each position            |
| `Kernel`              | the weights of a convolution: one for each offset |
| `APPLY_CONVOLUTION`   | one convolution layer on a signal                 |

Theorems: `convolution_slope_is_at_most_summed_kernel`, `convolution_reads_only_under_its_kernel`,
`convolution_stack_reads_only_its_window`, `stride_is_squeezing`, `upsampling_is_squeezing_by_one_half`,
`squeezing_twice_multiplies_the_factors`, `stride_after_upsampling_gives_the_signal_back`, `stride_doubles_the_slope`.
-/
import «the-squiggly-line-theorem».«any-function».Compression
import «the-squiggly-line-theorem».«any-function».Instances

namespace SquigglyLine

open NNReal

/-- A signal: one number for each position.
Python: `list[float]`, read as a function of the position. -/
abbrev Signal := ℕ → ℝ

/-- The weights of a convolution: one number for each offset under the
kernel.
Python: `list[float]`. -/
abbrev Kernel := ℕ → ℝ

/-- One convolution layer on a signal: each output is the kernel times the
`kernel_width` inputs that start at its position.
Python: `[sum(kernel[j] * signal[position + j] for j in range(kernel_width))
for position in positions]`. -/
def APPLY_CONVOLUTION
    (kernel_width : ℕ)
    (kernel : Kernel)
    (signal : Signal) : Signal :=
  fun position => ∑ j ∈ Finset.range kernel_width,
    kernel j * signal (position + j)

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
  unfold_named_pieces
  simp only [APPLY_CONVOLUTION]
  rw [← Finset.sum_sub_distrib, Finset.sum_mul]
  calc |∑ j ∈ Finset.range kernel_width,
        (kernel j * signal (position + j)
          - kernel j * other_signal (position + j))|
      ≤ ∑ j ∈ Finset.range kernel_width,
          |kernel j * signal (position + j)
            - kernel j * other_signal (position + j)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ j ∈ Finset.range kernel_width, |kernel j| * max_gap := by
        refine Finset.sum_le_sum fun j _ => ?_
        rw [← mul_sub, abs_mul]
        exact mul_le_mul_of_nonneg_left
          (signals_are_close (position + j)) (abs_nonneg _)

/-- **A convolution is local.** An output depends only on the `kernel_width`
inputs under the kernel. -/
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
  unfold_named_pieces
  refine Finset.sum_congr rfl fun j j_in_range => ?_
  rw [signals_agree (position + j) (Nat.le_add_right position j)
    (Nat.add_lt_add_left (Finset.mem_range.mp j_in_range) position)]

/-- **After `layer_count` layers an output sees only the inputs within
`layer_count * kernel_width` of it.** Two signals that agree on that window
give the same output there, whatever they do elsewhere. -/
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
  unfold_named_pieces
  induction layer_count with
  | zero =>
    intro signal other_signal position signals_agree
    exact signals_agree position le_rfl (by omega)
  | succ layer_count earlier_layers_congr =>
    intro signal other_signal position signals_agree
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
    refine convolution_reads_only_under_its_kernel kernel_width kernel
      fun index index_ge index_lt => ?_
    -- The window of one more layer is the earlier window plus the kernel.
    have window_split :
        (layer_count + 1) * kernel_width
          = layer_count * kernel_width + kernel_width := by
      ring
    exact earlier_layers_congr fun other_index other_ge other_le =>
      signals_agree other_index (by omega) (by omega)

/-- **The window, one position tighter per layer.** A kernel of width
`kernel_width` reads its own position and the `kernel_width - 1` after it.
So each layer reaches `kernel_width - 1` further, and after `layer_count`
layers an output depends only on the inputs from its position up to
`layer_count * (kernel_width - 1)` beyond it. That is
`layer_count * (kernel_width - 1) + 1` positions, which is the reach the
notebook of the chapter “Convolution” measured. `convolution_stack_reads_only_its_window` above allows a
wider window and is a consequence of this one. -/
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
  unfold_named_pieces
  induction layer_count with
  | zero =>
    intro signal other_signal position signals_agree
    exact signals_agree position le_rfl (by simp)
  | succ layer_count earlier_layers_congr =>
    intro signal other_signal position signals_agree
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
    refine convolution_reads_only_under_its_kernel kernel_width kernel
      fun index index_ge index_lt => ?_
    -- The window of one more layer is the earlier window plus the reach of
    -- one kernel.
    have window_split :
        (layer_count + 1) * (kernel_width - 1)
          = layer_count * (kernel_width - 1) + (kernel_width - 1) := by
      ring
    exact earlier_layers_congr fun other_index other_ge other_le =>
      signals_agree other_index (by omega) (by omega)

variable {model : RealFunction}

/-- **Stride is squeezing.** Reading a signal at every second position is
squeezing it sideways by two. -/
theorem stride_is_squeezing
    (model : RealFunction) :
    let strided_model : RealFunction := fun input => model (2 * input)  -- every second position
    let squeezed_model := COMPRESS 2 model
    strided_model = squeezed_model := by
  unfold_named_pieces
  funext input
  simp [COMPRESS]

/-- Upsampling is squeezing by one half: a stretch. -/
theorem upsampling_is_squeezing_by_one_half
    (model : RealFunction) :
    let upsampled_model : RealFunction := fun input => model (input / 2)  -- each position read twice
    let squeezed_model := COMPRESS (1 / 2) model
    upsampled_model = squeezed_model := by
  unfold_named_pieces
  funext input
  simp [COMPRESS, div_eq_inv_mul]

/-- Squeezing twice multiplies the factors. -/
theorem squeezing_twice_multiplies_the_factors
    (outer_factor : ℝ)
    (inner_factor : ℝ)
    (model : RealFunction) :
    let squeezed_twice := COMPRESS outer_factor (COMPRESS inner_factor model)
    let squeezed_once  := COMPRESS (inner_factor * outer_factor) model
    squeezed_twice = squeezed_once := by
  unfold_named_pieces
  funext input
  simp [COMPRESS, mul_assoc]

/-- A stride of two after an upsampling by two gives the signal back. -/
theorem stride_after_upsampling_gives_the_signal_back
    (model : RealFunction) :
    let upsampled_model := COMPRESS (1 / 2) model
    let restored_model  := COMPRESS 2 upsampled_model
    restored_model = model := by
  unfold_named_pieces
  -- The two factors multiply to one.
  have squeezed_twice :
      COMPRESS 2 (COMPRESS (1 / 2) model) = COMPRESS (1 / 2 * 2) model :=
    squeezing_twice_multiplies_the_factors 2 (1 / 2) model
  rw [squeezed_twice]
  funext input
  simp [COMPRESS]

/-- **Each stride doubles the slope** of what the later layers see. -/
theorem stride_doubles_the_slope
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model) :
    let strided_slope_limit := 2 * slope_limit  -- the same climb over half the run
    let strided_model : RealFunction := fun input => model (2 * input)
    LipschitzWith strided_slope_limit strided_model := by
  unfold_named_pieces
  have as_compress :
      (fun input => model (2 * input)) = COMPRESS 2 model :=
    stride_is_squeezing model
  rw [as_compress]
  have compressed_bound := squeezing_multiplies_the_slope_limit slope_is_bounded 2
  simpa using compressed_bound

/-! ### Strides as an instance of the theorem for any function

In plain English. One stride is a squeeze by two (`stride_is_squeezing`) and
two squeezes multiply their factors, so `stride_count` strides are one squeeze
by `2 ^ stride_count`. For a random signal, that makes a draw strided
`stride_count` times the same function as the draw of the squeezed random
signal at the squeeze factor `2 ^ stride_count`. The four claims of the theorem
for any function are statements about the squeezed random model at every squeeze
factor (`OBEYS_THE_FOUR_CLAIMS`), so for a random signal that meets the three
conditions they hold for its strided draws, with the number of strides as the
dial. -/

/-- **Striding `stride_count` times is squeezing by `2 ^ stride_count`.** -/
theorem striding_many_times_is_squeezing_by_two_to_the_number_of_strides
    (model : RealFunction)
    (stride_count : ℕ) :
    let stride : RealFunction → RealFunction :=
      fun a_model => fun input => a_model (2 * input)  -- every second position
    stride^[stride_count] model = COMPRESS (2 ^ stride_count) model := by
  intro stride
  induction stride_count generalizing model with
  | zero =>
    funext input
    simp [COMPRESS]
  | succ stride_count earlier_strides =>
    rw [Function.iterate_succ_apply, earlier_strides (stride model)]
    have one_stride : stride model = COMPRESS 2 model := stride_is_squeezing model
    rw [one_stride]
    have squeezed_twice :
        COMPRESS (2 ^ stride_count) (COMPRESS 2 model)
          = COMPRESS (2 * 2 ^ stride_count) model :=
      squeezing_twice_multiplies_the_factors (2 ^ stride_count) 2 model
    rw [squeezed_twice, pow_succ']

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
  intro stride strided_draw draw_of_the_squeezed_signal
  have as_a_squeeze :=
    striding_many_times_is_squeezing_by_two_to_the_number_of_strides
      (random_signal.eval parameters) stride_count
  simp only at as_a_squeeze
  simp only [strided_draw, draw_of_the_squeezed_signal]
  rw [as_a_squeeze]
  rfl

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
  intro stride strided_model squeeze_factor vertical_error nearest_distance
    slope_bound lower_bound upper_bound
  have as_a_squeeze : strided_model = COMPRESS (2 ^ stride_count) model :=
    striding_many_times_is_squeezing_by_two_to_the_number_of_strides model stride_count
  have squeeze_pos : (0 : ℝ) < 2 ^ stride_count := by positivity
  refine ⟨?_, ?_⟩
  · have sandwich :=
      vertical_error_is_at_most_stretch_times_nearest_distance
        (squeezing_multiplies_the_slope_limit slope_is_bounded
          ⟨2 ^ stride_count, squeeze_pos.le⟩)
        data_point
    change GET_VERTICAL_ERROR (COMPRESS (2 ^ stride_count) model) data_point
        ≤ √(1 + ((2 : ℝ) ^ stride_count * (slope_limit : ℝ)) ^ 2)
          * GET_NEAREST_DISTANCE (COMPRESS (2 ^ stride_count) model) data_point
      at sandwich
    simp only [lower_bound, vertical_error, nearest_distance, slope_bound,
      squeeze_factor, as_a_squeeze]
    rw [div_le_iff₀' (by positivity)]
    exact sandwich
  · simp only [nearest_distance, upper_bound, squeeze_factor, as_a_squeeze]
    exact nearest_distance_is_at_most_reach
      (model_covers.squeezing_divides_the_reach squeeze_pos)
      data_point label_in_range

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
  intro stride strided_model max_shift
  have as_a_squeeze : strided_model = COMPRESS (2 ^ stride_count) model :=
    striding_many_times_is_squeezing_by_two_to_the_number_of_strides model stride_count
  have squeeze_pos : (0 : ℝ) < 2 ^ stride_count := by positivity
  rw [as_a_squeeze]
  exact covering_model_fits_any_target_after_a_small_warp
    (model_covers.squeezing_divides_the_reach squeeze_pos) target target_in_range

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
  intro strided_signal other_strided_signal average_distance average_loss
    other_average_loss
  have squeeze_pos : (0 : ℝ) < 2 ^ stride_count := by positivity
  refine ⟨?_, ?_⟩
  · exact expected_nearest_distance_is_at_most_reach
      (random_signal.compress (2 ^ stride_count))
      (fun parameters =>
        (meets_the_conditions.every_draw_covers parameters).squeezing_divides_the_reach
          squeeze_pos)
      data_distribution labels_in_range
  · exact equal_marginals_give_equal_expected_loss loss_is_measurable
      (squeezing_does_not_change_the_marginals random_signal
        meets_the_conditions.marginals_are_homogeneous
        (2 ^ stride_count) (2 ^ other_count))
      data_distribution

end SquigglyLine
