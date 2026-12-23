/-
A stride on whole-number positions: the signal is only sampled.

In plain English. A strided layer on whole-number positions reads the signal
at samples only. Measure inputs so that the samples are `spacing` apart. After
`k` strides the signal is squeezed by `K = 2ᵏ`, and its curve is no longer
there: only the points over the samples are.

* **Upper bound.** The squeezed curve takes the label within `reach / K`
  of the input. The nearest sample is within half a spacing of that place, and
  between them the squeezed curve changes by at most `L × K × spacing / 2`.
  So the nearest distance to the samples is at most
  `reach / K + (spacing / 2) × √(1 + (L K)²)`. The first term falls with the
  strides and the second grows with them. In terms of the wavelength `λ`,
  which is divided by `K`, the first is a fixed share of `λ` and the second
  grows like `spacing / λ`.
* **Aliasing.** When the spacing times `K` is a whole period of the signal,
  every sample reads the same value. The samples then lie on a flat line, and
  no data point with another label is nearer than the difference. So past some
  number of strides the distance is no longer small.

Theorems:
* `the_distance_to_the_samples_of_a_strided_signal_is_at_most_reach_plus_the_sampling_error`
* `a_stride_of_a_whole_period_leaves_only_a_flat_line_of_samples`
-/
import «fundamentals-convolution».convolution.Convolution

namespace SquigglyLine

open Real NNReal

/-- The points of the curve over the samples `spacing` apart.
Python: `[(m * spacing, model(m * spacing)) for m in all_integers]`. -/
def GET_SAMPLED_GRAPH
    (model : RealFunction)
    (spacing : ℝ) : Set (Ambient ℝ) :=
  Set.range fun m : ℤ => EMBED_DATA_POINT ((m : ℝ) * spacing, model ((m : ℝ) * spacing))

/-- **The distance to the samples of a strided signal** is at most the squeezed
reach plus the error of sampling, which grows with the squeeze. -/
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
  intro squeeze_factor strided_model samples distance squeezed_reach sampling_error
  have squeeze_pos : 0 < squeeze_factor := pow_pos two_pos _
  -- A place within the squeezed reach where the squeezed curve takes the label.
  obtain ⟨far_input, is_near, hits⟩ :=
    model_covers (squeeze_factor * data_point.1) (GET_LABEL data_point) label_in_range
  set crossing := far_input / squeeze_factor with crossing_def
  have crossing_value : strided_model crossing = GET_LABEL data_point := by
    show model (squeeze_factor * (far_input / squeeze_factor)) = _
    rw [mul_div_cancel₀ _ squeeze_pos.ne']
    exact hits
  have crossing_near : |data_point.1 - crossing| ≤ squeezed_reach := by
    have same : data_point.1 - crossing
        = (squeeze_factor * data_point.1 - far_input) / squeeze_factor := by
      rw [crossing_def]
      field_simp
    rw [same, abs_div, abs_of_pos squeeze_pos]
    exact div_le_div_of_nonneg_right (by rwa [Real.dist_eq] at is_near) squeeze_pos.le
  -- The sample next to that place.
  set m := round (crossing / spacing) with m_def
  have sample_near : |crossing - (m : ℝ) * spacing| ≤ spacing / 2 := by
    have nearest := abs_sub_round (crossing / spacing)
    have same : crossing - (m : ℝ) * spacing
        = spacing * (crossing / spacing - round (crossing / spacing)) := by
      rw [← m_def]
      field_simp
    rw [same, abs_mul, abs_of_pos spacing_pos]
    nlinarith
  have value_near : |GET_LABEL data_point - strided_model ((m : ℝ) * spacing)|
      ≤ squeeze_factor * slope_limit * (spacing / 2) := by
    have change := slope_is_bounded.dist_le_mul (squeeze_factor * crossing)
      (squeeze_factor * ((m : ℝ) * spacing))
    rw [Real.dist_eq, Real.dist_eq, ← mul_sub, abs_mul, abs_of_pos squeeze_pos] at change
    rw [← crossing_value]
    refine change.trans ?_
    rw [mul_comm squeeze_factor (slope_limit : ℝ), mul_assoc]
    exact mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left sample_near squeeze_pos.le) slope_limit.coe_nonneg
  -- Triangle: along to the crossing, then to the sample.
  let sample_point : DataPoint ℝ := ((m : ℝ) * spacing, strided_model ((m : ℝ) * spacing))
  let crossing_point : DataPoint ℝ := (crossing, GET_LABEL data_point)
  have sample_is_a_sample : EMBED_DATA_POINT sample_point ∈ samples := ⟨m, rfl⟩
  refine (Metric.infDist_le_dist_of_mem sample_is_a_sample).trans ?_
  refine (dist_triangle _ (EMBED_DATA_POINT crossing_point) _).trans (add_le_add ?_ ?_)
  · rw [distance_between_data_points_is_by_pythagoras data_point crossing_point]
    have flat : dist data_point.2 crossing_point.2 = 0 := dist_self _
    rw [flat, zero_pow two_ne_zero, add_zero, Real.sqrt_sq dist_nonneg, Real.dist_eq]
    exact crossing_near
  · rw [distance_between_data_points_is_by_pythagoras crossing_point sample_point]
    have across : dist crossing_point.1 sample_point.1 ≤ spacing / 2 := by
      rw [Real.dist_eq]
      exact sample_near
    have up : dist crossing_point.2 sample_point.2
        ≤ squeeze_factor * slope_limit * (spacing / 2) := by
      rw [Real.dist_eq]
      exact value_near
    have half_nonneg : 0 ≤ spacing / 2 := by positivity
    calc √(dist crossing_point.1 sample_point.1 ^ 2
            + dist crossing_point.2 sample_point.2 ^ 2)
        ≤ √((spacing / 2) ^ 2 + (squeeze_factor * slope_limit * (spacing / 2)) ^ 2) :=
          Real.sqrt_le_sqrt (add_le_add (pow_le_pow_left₀ dist_nonneg across 2)
            (pow_le_pow_left₀ dist_nonneg up 2))
      _ = sampling_error := by
          rw [show (spacing / 2) ^ 2 + (squeeze_factor * slope_limit * (spacing / 2)) ^ 2
              = (spacing / 2) ^ 2 * (1 + (squeeze_factor * slope_limit) ^ 2) by ring,
            Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq half_nonneg]

/-- **A stride of a whole period leaves a flat line of samples.** If the
squeeze times the spacing is a period of the signal, every sample reads the
same value, and no data point is nearer to the samples than its label is to
that value. -/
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
  intro strided_model samples distance gap_to_the_flat_line
  have samples_exist : samples.Nonempty := ⟨_, ⟨0, rfl⟩⟩
  refine (Metric.le_infDist samples_exist).mpr ?_
  rintro _ ⟨m, rfl⟩
  have flat : strided_model ((m : ℝ) * spacing) = model 0 := by
    show model (2 ^ stride_count * ((m : ℝ) * spacing)) = model 0
    rw [show (2 : ℝ) ^ stride_count * ((m : ℝ) * spacing)
        = (m : ℝ) * period by rw [← stride_is_a_period]; ring]
    exact model_repeats.int_mul_eq m
  rw [distance_between_data_points_is_by_pythagoras data_point
    ((m : ℝ) * spacing, strided_model ((m : ℝ) * spacing))]
  refine Real.le_sqrt_of_sq_le ?_
  have label_part : dist data_point.2 (strided_model ((m : ℝ) * spacing))
      = gap_to_the_flat_line := by
    rw [Real.dist_eq, flat]
  show gap_to_the_flat_line ^ 2
    ≤ dist data_point.1 ((m : ℝ) * spacing) ^ 2
      + dist data_point.2 (strided_model ((m : ℝ) * spacing)) ^ 2
  rw [label_part]
  exact le_add_of_nonneg_left (sq_nonneg _)

end SquigglyLine
