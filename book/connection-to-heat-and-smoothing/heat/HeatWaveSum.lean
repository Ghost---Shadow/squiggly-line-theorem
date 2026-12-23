/-
Heat and sums of waves: the four claims for a curve that is not a sine, and the
true worst error of a sum.

`book/connection-to-heat-and-smoothing/heat/README.md` has the plain English of
every proof here.

A sum of waves has one fade per wave, so after heat the band of the curve is
not one number. What it is depends on how the heat time is chosen.

* **The average distance of a heated sine.** At a fixed heat time the average
  nearest distance, over the data and the phase, goes to the average size of the
  labels.
* **A fixed heat time.** A heated sum of waves stays within the sum of the faded
  sizes, so a data point is at the size of its label from it, give or take that
  sum, and when every frequency grows the distance goes to the size of the label.
* **Heat in proportion.** With `frequency² * time` held fixed for every wave,
  the heated sum at `count` times the frequencies is one faded curve, squeezed
  by `count`. A sum of waves almost repeats itself whatever its frequencies are:
  every value it takes comes back, to any accuracy, in every window of some
  fixed length. So the squeezed curve comes near every label in the closure of
  the range of the faded curve, and a shift of at most `window / count` fits it
  exactly to every target strictly inside that range.
* **Flat.** With a uniform phase for each wave, the average loss at a data point
  depends on the faded amplitudes and not on the frequencies.
* **The worst error.** Over all phases, the worst error of a heated sum within a
  tolerance is the largest value, over ONE shift of at most the tolerance, of
  the sum of the worst errors of the waves at that shift.

Definitions:

| Name              | Meaning                                                |
|-------------------|--------------------------------------------------------|
| `GET_SUM_OF_WAVES`| `sum amplitude * sin(frequency * input + phase)`       |
| `GET_FADED`       | the amplitudes after heat                              |
| `GET_WORST_SUM`   | the sum of the worst errors of the waves at one shift  |

Theorems:

* `at_a_fixed_heat_time_the_average_nearest_distance_to_a_heated_sine_goes_to_the_average_label_size`
* `heat_fades_a_sum_of_waves_wave_by_wave`
* `nearest_distance_to_a_heated_sum_of_waves_is_within_the_faded_sizes_of_the_label_size`
* `at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sum_of_waves_goes_to_the_label_size`
* `no_warp_fits_a_heated_sum_of_waves_to_a_target_outside_the_sum_of_the_faded_sizes`
* `heat_in_proportion_turns_a_sum_of_waves_into_one_faded_curve_squeezed`
* `a_sum_of_waves_comes_back_near_any_of_its_values_within_every_window`
* `the_squeezed_sum_of_waves_comes_near_every_label_in_the_closure_of_its_range`
* `a_small_warp_fits_the_squeezed_sum_of_waves_to_any_target_inside_its_range`
* `average_loss_of_a_sum_of_waves_with_uniform_phases_ignores_the_frequencies`
* `heated_sum_of_waves_is_within_the_worst_sum_at_the_shift`
* `heated_sum_of_waves_reaches_the_worst_sum_for_some_phases`
* `the_worst_error_of_a_sum_of_waves_over_all_phases_is_the_largest_worst_sum`
-/
import «connection-to-heat-and-smoothing».heat.HeatFourClaims

namespace SquigglyLine

open MeasureTheory ProbabilityTheory Filter Topology NNReal

/-! ## 1. The average distance of a heated sine -/

/-- The nearest distance to a family of continuous curves is measurable in the
data point and the member of the family together. The infimum over all inputs
is the infimum over the rational ones. -/
lemma nearest_distance_to_a_family_of_continuous_curves_is_measurable
    {Member : Type*}
    [MeasurableSpace Member]
    (curves : Member → RealFunction)
    (each_is_continuous : ∀ member, Continuous (curves member))
    (measurable_in_the_member :
      ∀ input, Measurable fun member => curves member input) :
    Measurable fun pair : Member × DataPoint ℝ =>
      GET_NEAREST_DISTANCE (curves pair.1) pair.2 := by
  have over_the_rationals : ∀ pair : Member × DataPoint ℝ,
      GET_NEAREST_DISTANCE (curves pair.1) pair.2
        = ⨅ rational : ℚ, dist (EMBED_DATA_POINT pair.2)
            (EMBED_DATA_POINT ((rational : ℝ), curves pair.1 rational)) := by
    intro pair
    set point_on_graph := fun input : ℝ =>
      EMBED_DATA_POINT (input, curves pair.1 input) with point_on_graph_def
    have graph_is_continuous : Continuous point_on_graph :=
      (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ ℝ).symm.continuous.comp
        (continuous_id.prodMk (each_is_continuous pair.1))
    have same_closure :
        closure (Set.range fun rational : ℚ => point_on_graph rational)
          = closure (Set.range point_on_graph) := by
      refine Set.Subset.antisymm (closure_mono ?_) (closure_minimal ?_ isClosed_closure)
      · rintro _ ⟨rational, rfl⟩
        exact Set.mem_range_self _
      · exact graph_is_continuous.range_subset_closure_image_dense
            (Rat.denseRange_cast (𝕜 := ℝ)) |>.trans
          (closure_mono (by
            rintro _ ⟨_, ⟨rational, rfl⟩, rfl⟩
            exact ⟨rational, rfl⟩))
    show Metric.infDist (EMBED_DATA_POINT pair.2) (Set.range point_on_graph) = _
    rw [← Metric.infDist_closure, ← same_closure, Metric.infDist_closure,
      Metric.infDist_eq_iInf]
    exact (Set.rangeFactorization_surjective.iInf_comp
      (fun point : Set.range (fun rational : ℚ => point_on_graph rational) =>
        dist (EMBED_DATA_POINT pair.2) (point : Ambient ℝ))).symm
  simp only [over_the_rationals]
  refine Measurable.iInf fun rational => ?_
  have the_other_point : Measurable fun pair : Member × DataPoint ℝ =>
      EMBED_DATA_POINT ((rational : ℝ), curves pair.1 rational) :=
    (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ ℝ).symm.continuous.measurable.comp
      (measurable_const.prodMk
        ((measurable_in_the_member rational).comp measurable_fst))
  have the_data_point : Measurable fun pair : Member × DataPoint ℝ =>
      EMBED_DATA_POINT pair.2 :=
    (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ ℝ).symm.continuous.measurable.comp
      measurable_snd
  exact the_data_point.dist the_other_point

/-- If every curve of a family is within `slack` of the size of the label at
every data point, then so is the average, over the family and the data, of the
nearest distance. -/
lemma average_nearest_distance_to_a_family_is_within_the_slack_of_the_average_label_size
    {Member : Type*}
    [MeasurableSpace Member]
    (member_measure : Measure Member)
    [IsProbabilityMeasure member_measure]
    (data_distribution : DataDistribution)
    [IsProbabilityMeasure data_distribution]
    (curves : Member → RealFunction)
    (each_is_continuous : ∀ member, Continuous (curves member))
    (measurable_in_the_member :
      ∀ input, Measurable fun member => curves member input)
    (slack : ℝ)
    (close : ∀ member data_point,
      abs (GET_NEAREST_DISTANCE (curves member) data_point
        - abs (GET_LABEL data_point)) ≤ slack)
    (labels_have_a_finite_average :
      Integrable (fun data_point => GET_LABEL data_point) data_distribution) :
    ‖(∫ member, ∫ data_point,
          GET_NEAREST_DISTANCE (curves member) data_point
          ∂data_distribution ∂member_measure)
        - ∫ data_point, abs (GET_LABEL data_point) ∂data_distribution‖
      ≤ slack := by
  have size_is_integrable :
      Integrable (fun data_point => abs (GET_LABEL data_point))
        data_distribution := labels_have_a_finite_average.abs
  have distance_is_measurable :=
    nearest_distance_to_a_family_of_continuous_curves_is_measurable curves
      each_is_continuous measurable_in_the_member
  have distance_is_integrable : ∀ member, Integrable
      (fun data_point => GET_NEAREST_DISTANCE (curves member) data_point)
      data_distribution := by
    intro member
    refine (size_is_integrable.add (integrable_const slack)).mono'
      (distance_is_measurable.comp measurable_prodMk_left).aestronglyMeasurable
      (ae_of_all _ fun data_point => ?_)
    have is_not_negative :
        0 ≤ GET_NEAREST_DISTANCE (curves member) data_point := Metric.infDist_nonneg
    rw [Real.norm_eq_abs, abs_of_nonneg is_not_negative]
    have := (abs_le.mp (close member data_point)).2
    simp only [Pi.add_apply]
    linarith
  have inner_is_close : ∀ member,
      ‖(∫ data_point, GET_NEAREST_DISTANCE (curves member) data_point
            ∂data_distribution)
          - ∫ data_point, abs (GET_LABEL data_point) ∂data_distribution‖
        ≤ slack := by
    intro member
    rw [← integral_sub (distance_is_integrable member) size_is_integrable]
    refine (norm_integral_le_of_norm_le_const (C := slack)
      (ae_of_all _ fun data_point => ?_)).trans (by simp)
    rw [Real.norm_eq_abs]
    exact close member data_point
  have inner_is_integrable : Integrable
      (fun member => ∫ data_point,
        GET_NEAREST_DISTANCE (curves member) data_point ∂data_distribution)
      member_measure := by
    refine (integrable_const
      ((∫ data_point, abs (GET_LABEL data_point) ∂data_distribution)
        + slack)).mono'
      (distance_is_measurable.stronglyMeasurable.integral_prod_right'
        ).aestronglyMeasurable (ae_of_all _ fun member => ?_)
    have is_not_negative : 0 ≤ ∫ data_point,
        GET_NEAREST_DISTANCE (curves member) data_point ∂data_distribution :=
      integral_nonneg fun _ => Metric.infDist_nonneg
    rw [Real.norm_eq_abs, abs_of_nonneg is_not_negative]
    have gap := inner_is_close member
    rw [Real.norm_eq_abs] at gap
    have := (abs_le.mp gap).2
    linarith
  have as_one_integral :
      (∫ member, ∫ data_point,
            GET_NEAREST_DISTANCE (curves member) data_point
            ∂data_distribution ∂member_measure)
        - ∫ data_point, abs (GET_LABEL data_point) ∂data_distribution
      = ∫ member, ((∫ data_point,
              GET_NEAREST_DISTANCE (curves member) data_point ∂data_distribution)
          - ∫ data_point, abs (GET_LABEL data_point) ∂data_distribution)
        ∂member_measure := by
    rw [integral_sub inner_is_integrable (integrable_const _)]
    simp
  rw [as_one_integral]
  exact (norm_integral_le_of_norm_le_const (ae_of_all _ inner_is_close)).trans
    (by simp)

/-- **At a fixed heat time the average distance does not vanish.** The average,
over the phase and the data, of the nearest distance to the heated sine goes to
the average size of the labels, when the labels have a finite average size. -/
theorem at_a_fixed_heat_time_the_average_nearest_distance_to_a_heated_sine_goes_to_the_average_label_size
    (amplitude : ℝ)
    {time : ℝ≥0}
    (time_pos : 0 < time)
    (data_distribution : DataDistribution)
    [IsProbabilityMeasure data_distribution]
    (labels_have_a_finite_average :
      Integrable (fun data_point => GET_LABEL data_point) data_distribution) :
    let average_distance := fun frequency : ℝ =>
      ∫ phase, ∫ data_point,
        GET_NEAREST_DISTANCE
          (APPLY_HEAT time
            ((MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase))
          data_point
        ∂data_distribution ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
    let average_label_size :=
      ∫ data_point, abs (GET_LABEL data_point) ∂data_distribution
    Tendsto average_distance atTop (𝓝 average_label_size) := by
  unfold_named_pieces
  have slack_goes_to_zero :
      Tendsto (fun frequency : ℝ => |amplitude| * GET_FADE frequency time)
        atTop (𝓝 0) := by
    have exponent_falls :
        Tendsto (fun frequency : ℝ => -(frequency ^ 2 * (time : ℝ))) atTop atBot :=
      tendsto_neg_atTop_atBot.comp
        ((tendsto_pow_atTop two_ne_zero).atTop_mul_const (by exact_mod_cast time_pos))
    simpa using (Real.tendsto_exp_atBot.comp exponent_falls).const_mul |amplitude|
  have average_is_close : ∀ frequency : ℝ,
      ‖(∫ phase, ∫ data_point,
            GET_NEAREST_DISTANCE
              (APPLY_HEAT time
                ((MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase))
              data_point
            ∂data_distribution
            ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))))
          - ∫ data_point, abs (GET_LABEL data_point) ∂data_distribution‖
        ≤ |amplitude| * GET_FADE frequency time := by
    intro frequency
    have faded : ∀ phase : AddCircle (2 * PI),
        APPLY_HEAT time ((MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase)
          = fun input => amplitude * GET_FADE frequency time
              * Real.Angle.sin
                (((frequency * input : ℝ) : AddCircle (2 * PI)) + phase) := by
      intro phase
      rw [heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude]
      rfl
    refine average_nearest_distance_to_a_family_is_within_the_slack_of_the_average_label_size
      (Member := AddCircle (2 * PI)) AddCircle.haarAddCircle data_distribution
      (fun phase => APPLY_HEAT time
        ((MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase))
      (fun phase => ?_) (fun input => ?_) _ (fun phase data_point => ?_)
      labels_have_a_finite_average
    · rw [faded]
      exact continuous_const.mul
        (sine_on_the_circle_is_continuous.comp
          (((AddCircle.continuous_mk' _).comp
            (continuous_const.mul continuous_id)).add continuous_const))
    · simp only [faded]
      exact measurable_const.mul
        (sine_on_the_circle_is_continuous.measurable.comp
          (measurable_const_add _))
    · exact
        nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size
          amplitude frequency time phase data_point
  rw [tendsto_iff_norm_sub_tendsto_zero]
  exact squeeze_zero (fun _ => norm_nonneg _) average_is_close slack_goes_to_zero

/-! ## 2. A sum of waves after heat -/

/-- **A sum of waves.**
Python: `sum(a * sin(f * input + p) for a, f, p in zip(amplitudes, frequencies,
phases))`. -/
noncomputable def GET_SUM_OF_WAVES
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ) : RealFunction :=
  fun input => ∑ wave, amplitudes wave
    * Real.sin (frequencies wave * input + phases wave)

/-- **The amplitudes after heat**: each wave times its own fade. -/
noncomputable def GET_FADED
    {wave_count : ℕ}
    (amplitudes frequencies : Fin wave_count → ℝ)
    (time : ℝ≥0) : Fin wave_count → ℝ :=
  fun wave => amplitudes wave * GET_FADE (frequencies wave) time

/-- **Heat fades a sum of waves wave by wave.** -/
theorem heat_fades_a_sum_of_waves_wave_by_wave
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (time : ℝ≥0) :
    let heated_sum := APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases)
    let faded_sum  :=
      GET_SUM_OF_WAVES (GET_FADED amplitudes frequencies time) frequencies phases
    heated_sum = faded_sum := by
  unfold_named_pieces
  funext input
  unfold APPLY_HEAT GET_SUM_OF_WAVES GET_FADED
  have each_is_integrable : ∀ wave : Fin wave_count,
      Integrable (fun shift => amplitudes wave
          * Real.sin (frequencies wave * (input + shift) + phases wave))
        (gaussianReal 0 (2 * time)) := by
    intro wave
    refine (integrable_const |amplitudes wave|).mono'
      (by fun_prop) (ae_of_all _ fun shift => ?_)
    rw [Real.norm_eq_abs, abs_mul]
    exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)
  rw [integral_finsetSum _ fun wave _ => each_is_integrable wave]
  refine Finset.sum_congr rfl fun wave _ => ?_
  exact congrFun (heat_keeps_a_wave_a_wave (amplitudes wave) (frequencies wave)
    (phases wave) time) input

/-- A sum of waves is never larger than the sum of the sizes. -/
lemma sum_of_waves_is_at_most_the_sum_of_the_sizes
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (input : ℝ) :
    |GET_SUM_OF_WAVES amplitudes frequencies phases input|
      ≤ ∑ wave, |amplitudes wave| := by
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun wave _ => ?_)
  rw [abs_mul]
  exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)

/-- A sum of waves is continuous. -/
lemma sum_of_waves_is_continuous
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ) :
    Continuous (GET_SUM_OF_WAVES amplitudes frequencies phases) := by
  unfold GET_SUM_OF_WAVES
  fun_prop

/-- **After heat a data point is at the size of its label, give or take the sum
of the faded sizes.** -/
theorem nearest_distance_to_a_heated_sum_of_waves_is_within_the_faded_sizes_of_the_label_size
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (time : ℝ≥0)
    (data_point : DataPoint ℝ) :
    let heated_sum       :=
      APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases)
    let nearest_distance := GET_NEAREST_DISTANCE heated_sum data_point
    let label_size       := |GET_LABEL data_point|
    let faded_sizes      := ∑ wave, |GET_FADED amplitudes frequencies time wave|
    |nearest_distance - label_size| ≤ faded_sizes := by
  unfold_named_pieces
  rw [heat_fades_a_sum_of_waves_wave_by_wave]
  set faded_sum :=
    GET_SUM_OF_WAVES (GET_FADED amplitudes frequencies time) frequencies phases
    with faded_sum_def
  have is_bounded : ∀ input,
      |faded_sum input| ≤ ∑ wave, |GET_FADED amplitudes frequencies time wave| :=
    fun input => sum_of_waves_is_at_most_the_sum_of_the_sizes _ _ _ input
  have at_least :=
    nearest_distance_to_a_bounded_curve_is_at_least_the_label_size_minus_the_bound
      faded_sum is_bounded data_point
  have at_most_vertical :=
    nearest_distance_is_at_most_vertical_distance faded_sum data_point
  have vertical_is_small :
      GET_VERTICAL_ERROR faded_sum data_point
        ≤ |GET_LABEL data_point|
          + ∑ wave, |GET_FADED amplitudes frequencies time wave| := by
    show |GET_LABEL data_point - faded_sum (GET_INPUT data_point)| ≤ _
    refine (abs_sub _ _).trans ?_
    linarith [is_bounded (GET_INPUT data_point)]
  simp only at at_least at_most_vertical
  rw [abs_le]
  constructor <;> linarith

/-- **At a fixed heat time the distance to a sum does not vanish.** Multiply
every frequency by a growing number. The nearest distance from a data point to
the heated sum goes to the size of the label. The phases may change in any
way. -/
theorem at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sum_of_waves_goes_to_the_label_size
    {wave_count : ℕ}
    (amplitudes base_frequencies : Fin wave_count → ℝ)
    (every_wave_moves : ∀ wave, base_frequencies wave ≠ 0)
    (phases : ℝ → Fin wave_count → ℝ)
    {time : ℝ≥0}
    (time_pos : 0 < time)
    (data_point : DataPoint ℝ) :
    let nearest_distance := fun count : ℝ =>
      GET_NEAREST_DISTANCE
        (APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes
          (fun wave => count * base_frequencies wave) (phases count)))
        data_point
    let label_size := |GET_LABEL data_point|
    Tendsto nearest_distance atTop (𝓝 label_size) := by
  unfold_named_pieces
  have faded_sizes_go_to_zero :
      Tendsto (fun count : ℝ => ∑ wave, |GET_FADED amplitudes
        (fun wave => count * base_frequencies wave) time wave|) atTop (𝓝 0) := by
    have each : ∀ wave : Fin wave_count,
        Tendsto (fun count : ℝ => |GET_FADED amplitudes
          (fun wave => count * base_frequencies wave) time wave|) atTop (𝓝 0) := by
      intro wave
      have rate_pos : 0 < base_frequencies wave ^ 2 * (time : ℝ) := by
        have := every_wave_moves wave
        have : (0 : ℝ) < time := by exact_mod_cast time_pos
        positivity
      have exponent_falls : Tendsto
          (fun count : ℝ => -((count * base_frequencies wave) ^ 2 * (time : ℝ)))
          atTop atBot := by
        have rewritten : (fun count : ℝ =>
              -((count * base_frequencies wave) ^ 2 * (time : ℝ)))
            = fun count : ℝ => -(count ^ 2 * (base_frequencies wave ^ 2 * time)) := by
          funext count
          ring
        rw [rewritten]
        exact tendsto_neg_atTop_atBot.comp
          ((tendsto_pow_atTop two_ne_zero).atTop_mul_const rate_pos)
      have := ((Real.tendsto_exp_atBot.comp exponent_falls).const_mul
        (amplitudes wave)).abs
      simpa [GET_FADED, Function.comp] using this
    simpa using tendsto_finsetSum Finset.univ fun wave _ => each wave
  rw [tendsto_iff_norm_sub_tendsto_zero]
  refine squeeze_zero (fun _ => norm_nonneg _) (fun count => ?_) faded_sizes_go_to_zero
  rw [Real.norm_eq_abs]
  exact
    nearest_distance_to_a_heated_sum_of_waves_is_within_the_faded_sizes_of_the_label_size
      amplitudes _ (phases count) time data_point

/-- **No warp fits a target outside the sum of the faded sizes.** -/
theorem no_warp_fits_a_heated_sum_of_waves_to_a_target_outside_the_sum_of_the_faded_sizes
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (time : ℝ≥0)
    (target : RealFunction)
    (warp : RealFunction)
    (input : ℝ)
    (target_is_outside :
      ∑ wave, |GET_FADED amplitudes frequencies time wave| < |target input|) :
    let heated_sum :=
      APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases)
    heated_sum (warp input) ≠ target input := by
  unfold_named_pieces
  rw [heat_fades_a_sum_of_waves_wave_by_wave]
  intro fits
  rw [← fits] at target_is_outside
  exact absurd (sum_of_waves_is_at_most_the_sum_of_the_sizes _ _ _ (warp input))
    (not_le.mpr target_is_outside)

/-! ## 3. Heat in proportion: one faded curve, squeezed -/

/-- **Heat in proportion turns the sum into one faded curve, squeezed.** Give
`count` times the frequencies the heat time `exponent / count²`. The heated sum
is the sum heated for `exponent` at the base frequencies, read at
`count * input`. -/
theorem heat_in_proportion_turns_a_sum_of_waves_into_one_faded_curve_squeezed
    {wave_count : ℕ}
    (amplitudes base_frequencies phases : Fin wave_count → ℝ)
    (count : ℝ)
    (time exponent : ℝ≥0)
    (time_is_in_proportion : count ^ 2 * time = exponent)
    (input : ℝ) :
    let frequencies := fun wave => count * base_frequencies wave
    let heated_sum  :=
      APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases)
    let faded_curve :=
      APPLY_HEAT exponent (GET_SUM_OF_WAVES amplitudes base_frequencies phases)
    heated_sum input = faded_curve (count * input) := by
  unfold_named_pieces
  rw [heat_fades_a_sum_of_waves_wave_by_wave, heat_fades_a_sum_of_waves_wave_by_wave]
  unfold GET_SUM_OF_WAVES GET_FADED
  refine Finset.sum_congr rfl fun wave _ => ?_
  have same_fade : GET_FADE (count * base_frequencies wave) time
      = GET_FADE (base_frequencies wave) exponent := by
    show Real.exp _ = Real.exp _
    congr 1
    rw [← time_is_in_proportion]
    ring
  rw [same_fade]
  congr 2
  ring

/-- **A sum of waves comes back near any of its values within every window.**
For any accuracy there is one length such that every window of that half-length
holds an input where the sum is within the accuracy of its value at any chosen
input. The frequencies may be any numbers. The angles of the waves live on a
product of circles, which is compact, so finitely many inputs cover it. -/
theorem a_sum_of_waves_comes_back_near_any_of_its_values_within_every_window
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    {accuracy : ℝ}
    (accuracy_pos : 0 < accuracy) :
    let curve := GET_SUM_OF_WAVES amplitudes frequencies phases
    ∃ window : ℝ, ∀ chosen_input centre : ℝ, ∃ input,
      |input - centre| ≤ window ∧ |curve input - curve chosen_input| < accuracy := by
  unfold_named_pieces
  set sizes := ∑ wave, |amplitudes wave| with sizes_def
  have sizes_is_not_negative : 0 ≤ sizes := Finset.sum_nonneg fun _ _ => abs_nonneg _
  set closeness := accuracy / (sizes + 1) with closeness_def
  have closeness_pos : 0 < closeness := by positivity
  -- the angles of all the waves, as points of the unit circle
  set angles := fun (input : ℝ) (wave : Fin wave_count) =>
    Complex.exp ((frequencies wave * input : ℝ) * Complex.I) with angles_def
  have angles_are_bounded : Set.range angles ⊆ Metric.closedBall 0 1 := by
    rintro _ ⟨input, rfl⟩
    rw [Metric.mem_closedBall, dist_zero_right, pi_norm_le_iff_of_nonneg zero_le_one]
    intro wave
    rw [angles_def]
    exact (Complex.norm_exp_ofReal_mul_I _).le
  have totally_bounded : TotallyBounded (Set.range angles) :=
    (isCompact_closedBall (0 : Fin wave_count → ℂ) 1).totallyBounded.subset
      angles_are_bounded
  obtain ⟨centres, centres_are_angles, centres_are_finite, centres_cover⟩ :=
    Metric.finite_approx_of_totallyBounded totally_bounded closeness closeness_pos
  choose input_of input_of_spec using fun point (is_centre : point ∈ centres) =>
    centres_are_angles is_centre
  obtain ⟨window, window_spec⟩ : ∃ window : ℝ,
      ∀ point (is_centre : point ∈ centres), |input_of point is_centre| ≤ window := by
    have := centres_are_finite.fintype
    refine ⟨∑ point : centres, |input_of point.1 point.2|, fun point is_centre => ?_⟩
    exact Finset.single_le_sum
      (f := fun point : centres => |input_of point.1 point.2|)
      (fun _ _ => abs_nonneg _) (Finset.mem_univ ⟨point, is_centre⟩)
  refine ⟨window, fun chosen_input centre => ?_⟩
  have covered := centres_cover (Set.mem_range_self (chosen_input - centre))
  simp only [Set.mem_iUnion] at covered
  obtain ⟨point, is_centre, is_near⟩ := covered
  set step := input_of point is_centre with step_def
  refine ⟨centre + step, ?_, ?_⟩
  · rw [add_sub_cancel_left]
    exact window_spec point is_centre
  have each_wave : ∀ wave : Fin wave_count,
      |Real.sin (frequencies wave * (centre + step) + phases wave)
        - Real.sin (frequencies wave * chosen_input + phases wave)| ≤ closeness := by
    intro wave
    have same_point : angles step = point := input_of_spec point is_centre
    have angle_gap : ‖angles (chosen_input - centre) wave - angles step wave‖
        < closeness := by
      rw [← dist_eq_norm, same_point]
      exact lt_of_le_of_lt (dist_le_pi_dist _ _ wave) (Metric.mem_ball.mp is_near)
    -- turning both points by the same angle does not change the gap
    set turn := Complex.exp ((frequencies wave * centre + phases wave : ℝ) * Complex.I)
      with turn_def
    have as_turned : ∀ input : ℝ,
        Real.sin (frequencies wave * (centre + input) + phases wave)
          = (turn * angles input wave).im := by
      intro input
      rw [turn_def, angles_def]
      simp only
      rw [← Complex.exp_add, ← add_mul, ← Complex.ofReal_add,
        Complex.exp_ofReal_mul_I_im]
      congr 1
      ring
    have chosen_as_turned :
        Real.sin (frequencies wave * chosen_input + phases wave)
          = (turn * angles (chosen_input - centre) wave).im := by
      rw [← as_turned, add_sub_cancel]
    rw [as_turned, chosen_as_turned, ← Complex.sub_im, ← mul_sub]
    refine (Complex.abs_im_le_norm _).trans ?_
    rw [norm_mul, turn_def, Complex.norm_exp_ofReal_mul_I, one_mul, norm_sub_rev]
    exact angle_gap.le
  have gap_is_small :
      |GET_SUM_OF_WAVES amplitudes frequencies phases (centre + step)
        - GET_SUM_OF_WAVES amplitudes frequencies phases chosen_input|
        ≤ sizes * closeness := by
    unfold GET_SUM_OF_WAVES
    rw [← Finset.sum_sub_distrib, sizes_def, Finset.sum_mul]
    refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun wave _ => ?_)
    rw [← mul_sub, abs_mul]
    exact mul_le_mul_of_nonneg_left (each_wave wave) (abs_nonneg _)
  refine lt_of_le_of_lt gap_is_small ?_
  rw [closeness_def, mul_div_assoc', div_lt_iff₀ (by positivity)]
  nlinarith

/-- **Vanishes.** The sum squeezed by `count` comes near every data point whose
label is in the closure of the range of the sum, as `count` grows. With the
theorem on heat in proportion, this is the heated sum and the faded range. -/
theorem the_squeezed_sum_of_waves_comes_near_every_label_in_the_closure_of_its_range
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (data_point : DataPoint ℝ)
    (label_is_in_the_range :
      GET_LABEL data_point
        ∈ closure (Set.range (GET_SUM_OF_WAVES amplitudes frequencies phases))) :
    let squeezed := fun count : ℝ => fun input : ℝ =>
      GET_SUM_OF_WAVES amplitudes frequencies phases (count * input)
    let nearest_distance := fun count : ℝ =>
      GET_NEAREST_DISTANCE (squeezed count) data_point
    Tendsto nearest_distance atTop (𝓝 0) := by
  unfold_named_pieces
  set curve := GET_SUM_OF_WAVES amplitudes frequencies phases with curve_def
  rw [Metric.tendsto_atTop]
  intro accuracy accuracy_pos
  have third_pos : 0 < accuracy / 3 := by positivity
  obtain ⟨_, ⟨chosen_input, rfl⟩, label_is_near⟩ :=
    Metric.mem_closure_iff.mp label_is_in_the_range (accuracy / 3) third_pos
  obtain ⟨window, comes_back⟩ :=
    a_sum_of_waves_comes_back_near_any_of_its_values_within_every_window
      amplitudes frequencies phases third_pos
  refine ⟨max 1 (window / (accuracy / 3) + 1), fun count count_is_large => ?_⟩
  have count_is_at_least_one : 1 ≤ count := (le_max_left _ _).trans count_is_large
  have count_pos : 0 < count := by linarith
  obtain ⟨scaled_input, is_in_window, value_is_near⟩ :=
    comes_back chosen_input (count * GET_INPUT data_point)
  rw [Real.dist_eq, sub_zero, abs_of_nonneg
    (show 0 ≤ GET_NEAREST_DISTANCE (fun input => curve (count * input)) data_point
      from Metric.infDist_nonneg)]
  have shift_is_small :
      |GET_INPUT data_point - scaled_input / count| < accuracy / 3 := by
    have as_quotient : GET_INPUT data_point - scaled_input / count
        = -(scaled_input - count * GET_INPUT data_point) / count := by
      field_simp
      ring
    rw [as_quotient, abs_div, abs_neg, abs_of_pos count_pos, div_lt_iff₀ count_pos]
    have enough : window / (accuracy / 3) < count := by
      have := (le_max_right (1 : ℝ) (window / (accuracy / 3) + 1)).trans count_is_large
      linarith
    rw [div_lt_iff₀ third_pos] at enough
    linarith
  have gap_in_height :
      |GET_LABEL data_point - curve (count * (scaled_input / count))|
        < accuracy / 3 + accuracy / 3 := by
    rw [mul_div_cancel₀ _ count_pos.ne']
    rw [Real.dist_eq] at label_is_near
    rw [abs_sub_comm] at value_is_near
    exact lt_of_le_of_lt (abs_sub_le _ (curve chosen_input) _)
      (add_lt_add label_is_near value_is_near)
  have to_that_point :
      GET_NEAREST_DISTANCE (fun input => curve (count * input)) data_point
        ≤ dist (EMBED_DATA_POINT data_point) (EMBED_DATA_POINT
            (scaled_input / count, curve (count * (scaled_input / count)))) :=
    Metric.infDist_le_dist_of_mem (Set.mem_range_self (scaled_input / count))
  have by_pythagoras := distance_between_data_points_is_by_pythagoras data_point
    (scaled_input / count, curve (count * (scaled_input / count)))
  simp only at by_pythagoras
  have at_most_the_two_gaps :
      dist (EMBED_DATA_POINT data_point) (EMBED_DATA_POINT
          (scaled_input / count, curve (count * (scaled_input / count))))
        ≤ |GET_INPUT data_point - scaled_input / count|
          + |GET_LABEL data_point - curve (count * (scaled_input / count))| := by
    rw [by_pythagoras, Real.sqrt_le_left (by positivity)]
    simp only [GET_INPUT, GET_LABEL, Real.dist_eq]
    nlinarith [mul_nonneg
      (abs_nonneg (data_point.1 - scaled_input / count))
      (abs_nonneg (data_point.2 - curve (count * (scaled_input / count))))]
  linarith

/-- **Warp.** Take any two values of the sum and a margin. There is one length
such that, for every squeeze `count`, a shift of at most `length / count` fits
the squeezed sum exactly to any target that stays between the two values by the
margin. -/
theorem a_small_warp_fits_the_squeezed_sum_of_waves_to_any_target_inside_its_range
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (low_input high_input : ℝ)
    {margin : ℝ}
    (margin_pos : 0 < margin) :
    let curve := GET_SUM_OF_WAVES amplitudes frequencies phases
    ∃ window : ℝ, ∀ count : ℝ, 0 < count → ∀ target : RealFunction,
      (∀ input, curve low_input + margin ≤ target input
        ∧ target input ≤ curve high_input - margin) →
      ∃ warp : RealFunction,
        (∀ input, |warp input - input| ≤ window / count)
          ∧ ∀ input, curve (count * warp input) = target input := by
  unfold_named_pieces
  set curve := GET_SUM_OF_WAVES amplitudes frequencies phases with curve_def
  obtain ⟨window, comes_back⟩ :=
    a_sum_of_waves_comes_back_near_any_of_its_values_within_every_window
      amplitudes frequencies phases margin_pos
  refine ⟨window, fun count count_pos target target_is_inside => ?_⟩
  have at_each_input : ∀ input, ∃ warped, |warped - input| ≤ window / count
      ∧ curve (count * warped) = target input := by
    intro input
    obtain ⟨below, below_is_near, below_value⟩ := comes_back low_input (count * input)
    obtain ⟨above, above_is_near, above_value⟩ := comes_back high_input (count * input)
    have target_is_between : target input ∈ Set.uIcc (curve below) (curve above) := by
      have low := (abs_lt.mp below_value).2
      have high := (abs_lt.mp above_value).1
      have inside := target_is_inside input
      refine Set.mem_uIcc_of_le ?_ ?_
      · exact le_of_lt (by linarith [inside.1])
      · exact le_of_lt (by linarith [inside.2])
    obtain ⟨crossing, crossing_is_between, crossing_value⟩ :=
      intermediate_value_uIcc (a := below) (b := above)
        (sum_of_waves_is_continuous amplitudes frequencies phases).continuousOn
        target_is_between
    have crossing_is_near : |crossing - count * input| ≤ window := by
      have inside_the_window : Set.uIcc below above
          ⊆ Set.Icc (count * input - window) (count * input + window) := by
        refine Set.uIcc_subset_Icc ?_ ?_
        · have := abs_le.mp below_is_near
          constructor <;> linarith
        · have := abs_le.mp above_is_near
          constructor <;> linarith
      have := inside_the_window crossing_is_between
      rw [abs_le]
      constructor <;> linarith [this.1, this.2]
    refine ⟨crossing / count, ?_, ?_⟩
    · have as_quotient : crossing / count - input = (crossing - count * input) / count := by
        field_simp
      rw [as_quotient, abs_div, abs_of_pos count_pos]
      exact div_le_div_of_nonneg_right crossing_is_near count_pos.le
    · rw [mul_div_cancel₀ _ count_pos.ne']
      exact crossing_value
  choose warp warp_spec using at_each_input
  exact ⟨warp, fun input => (warp_spec input).1, fun input => (warp_spec input).2⟩

/-! ## 4. Flat: a uniform phase for each wave -/

/-- **With a uniform phase for each wave the frequencies are invisible.** The
average loss at a data point is the same for any two lists of frequencies with
the same amplitudes. So after heat the loss reads the faded amplitudes only, and
with heat in proportion it does not change as the frequencies grow together. -/
theorem average_loss_of_a_sum_of_waves_with_uniform_phases_ignores_the_frequencies
    {wave_count : ℕ}
    (amplitudes frequencies other_frequencies : Fin wave_count → ℝ)
    (loss_fn : RealFunction)
    (data_point : DataPoint ℝ) :
    let phase_measure := Measure.pi fun _ : Fin wave_count =>
      (AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
    let average_loss := fun chosen : Fin wave_count → ℝ =>
      ∫ phases, loss_fn (GET_LABEL data_point - ∑ wave, amplitudes wave
        * Real.Angle.sin
          (((chosen wave * GET_INPUT data_point : ℝ) : AddCircle (2 * PI))
            + phases wave)) ∂phase_measure
    average_loss frequencies = average_loss other_frequencies := by
  unfold_named_pieces
  have turned_away : ∀ chosen : Fin wave_count → ℝ,
      (∫ phases : Fin wave_count → AddCircle (2 * PI),
          loss_fn (GET_LABEL data_point - ∑ wave, amplitudes wave
            * Real.Angle.sin
              (((chosen wave * GET_INPUT data_point : ℝ) : AddCircle (2 * PI))
                + phases wave))
          ∂(Measure.pi fun _ => AddCircle.haarAddCircle))
        = ∫ phases : Fin wave_count → AddCircle (2 * PI),
            loss_fn (GET_LABEL data_point - ∑ wave, amplitudes wave
              * Real.Angle.sin (phases wave))
            ∂(Measure.pi fun _ => AddCircle.haarAddCircle) := by
    intro chosen
    exact integral_add_left_eq_self
      (μ := Measure.pi fun _ : Fin wave_count =>
        (AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))))
      (fun phases : Fin wave_count → AddCircle (2 * PI) =>
        loss_fn (GET_LABEL data_point - ∑ wave, amplitudes wave
          * Real.Angle.sin (phases wave)))
      (fun wave => ((chosen wave * GET_INPUT data_point : ℝ) : AddCircle (2 * PI)))
  show (fun chosen : Fin wave_count → ℝ => _) frequencies = _
  beta_reduce
  exact (turned_away frequencies).trans (turned_away other_frequencies).symm

/-! ## 5. The true worst error of a sum of waves -/

/-- **The sum of the worst errors of the waves at one shift of the input.**
Python: `sum(abs(a) * sqrt(1 + F**2 - 2 * F * cos(f * shift)))`, with
`F = exp(-f**2 * time)`. -/
noncomputable def GET_WORST_SUM
    {wave_count : ℕ}
    (amplitudes frequencies : Fin wave_count → ℝ)
    (time shift : ℝ) : ℝ :=
  ∑ wave, GET_WAVE_WORST_ERROR (amplitudes wave) (frequencies wave) shift time

/-- **The error at one shift is at most the worst sum at that shift.** For every
phases and every data input, with no condition on the tolerance. -/
theorem heated_sum_of_waves_is_within_the_worst_sum_at_the_shift
    {wave_count : ℕ}
    (amplitudes frequencies phases : Fin wave_count → ℝ)
    (time : ℝ≥0)
    (data_input shift : ℝ) :
    let curve        := GET_SUM_OF_WAVES amplitudes frequencies phases
    let heated_curve := APPLY_HEAT time curve
    let error        := |heated_curve (data_input + shift) - curve data_input|
    error ≤ GET_WORST_SUM amplitudes frequencies time shift := by
  unfold_named_pieces
  rw [heat_fades_a_sum_of_waves_wave_by_wave]
  unfold GET_SUM_OF_WAVES GET_FADED GET_WORST_SUM GET_WAVE_WORST_ERROR
  rw [← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun wave _ => ?_)
  simp only
  have at_the_shift : frequencies wave * (data_input + shift) + phases wave
      = (frequencies wave * data_input + phases wave) + frequencies wave * shift := by
    ring
  have factored :
      amplitudes wave * GET_FADE (frequencies wave) time
          * Real.sin (frequencies wave * (data_input + shift) + phases wave)
        - amplitudes wave
          * Real.sin (frequencies wave * data_input + phases wave)
      = amplitudes wave * (GET_FADE (frequencies wave) time
          * Real.sin ((frequencies wave * data_input + phases wave)
              + frequencies wave * shift)
          - Real.sin (frequencies wave * data_input + phases wave)) := by
    rw [at_the_shift]
    ring
  rw [factored, abs_mul]
  exact mul_le_mul_of_nonneg_left (Real.abs_le_sqrt
    (faded_turned_sine_minus_sine_squared_is_at_most_a_number_free_of_the_angle
      _ _ _)) (abs_nonneg _)

/-- There is an angle at which a faded and turned sine, less the sine, is at
its largest. -/
lemma some_angle_makes_the_faded_turned_sine_gap_largest
    (fade turn : ℝ) :
    ∃ angle : ℝ, fade * Real.sin (angle + turn) - Real.sin angle
      = Real.sqrt (1 + fade ^ 2 - 2 * fade * Real.cos turn) := by
  set along := fade * Real.cos turn - 1 with along_def
  set across := fade * Real.sin turn with across_def
  set pointer : ℂ := ⟨across, along⟩ with pointer_def
  have norm_squared : ‖pointer‖ ^ 2 = across * across + along * along := by
    rw [Complex.sq_norm, Complex.normSq_apply]
  have size : 1 + fade ^ 2 - 2 * fade * Real.cos turn = ‖pointer‖ ^ 2 := by
    rw [norm_squared, along_def, across_def]
    nlinarith [Real.sin_sq_add_cos_sq turn]
  refine ⟨Complex.arg pointer, ?_⟩
  have as_wave : fade * Real.sin (Complex.arg pointer + turn)
        - Real.sin (Complex.arg pointer)
      = along * Real.sin (Complex.arg pointer)
        + across * Real.cos (Complex.arg pointer) := by
    rw [Real.sin_add, along_def, across_def]
    ring
  rw [as_wave, size, Real.sqrt_sq (norm_nonneg _)]
  by_cases pointer_is_zero : pointer = 0
  · have across_is_zero : across = 0 := by
      have := congrArg Complex.re pointer_is_zero
      simpa [pointer_def] using this
    have along_is_zero : along = 0 := by
      have := congrArg Complex.im pointer_is_zero
      simpa [pointer_def] using this
    rw [pointer_is_zero, across_is_zero, along_is_zero]
    simp
  · have size_pos : 0 < ‖pointer‖ := norm_pos_iff.mpr pointer_is_zero
    rw [Complex.sin_arg, Complex.cos_arg pointer_is_zero]
    show along * (along / ‖pointer‖) + across * (across / ‖pointer‖) = ‖pointer‖
    field_simp
    nlinarith [norm_squared]

/-- **The worst sum is reached.** For any data input and any shift there are
phases at which the error at that shift equals the worst sum. -/
theorem heated_sum_of_waves_reaches_the_worst_sum_for_some_phases
    {wave_count : ℕ}
    (amplitudes frequencies : Fin wave_count → ℝ)
    (time : ℝ≥0)
    (data_input shift : ℝ) :
    ∃ phases : Fin wave_count → ℝ,
      let curve        := GET_SUM_OF_WAVES amplitudes frequencies phases
      let heated_curve := APPLY_HEAT time curve
      let error        := |heated_curve (data_input + shift) - curve data_input|
      error = GET_WORST_SUM amplitudes frequencies time shift := by
  have each_wave : ∀ wave : Fin wave_count, ∃ phase : ℝ,
      amplitudes wave * GET_FADE (frequencies wave) time
          * Real.sin (frequencies wave * (data_input + shift) + phase)
        - amplitudes wave * Real.sin (frequencies wave * data_input + phase)
      = GET_WAVE_WORST_ERROR (amplitudes wave) (frequencies wave) shift time := by
    intro wave
    obtain ⟨angle, at_the_top⟩ := some_angle_makes_the_faded_turned_sine_gap_largest
      (GET_FADE (frequencies wave) time) (frequencies wave * shift)
    -- a negative amplitude asks for the opposite angle
    obtain ⟨target_angle, signed_gap⟩ : ∃ target_angle : ℝ,
        amplitudes wave * (GET_FADE (frequencies wave) time
            * Real.sin (target_angle + frequencies wave * shift)
          - Real.sin target_angle)
        = |amplitudes wave| * Real.sqrt (1 + GET_FADE (frequencies wave) time ^ 2
            - 2 * GET_FADE (frequencies wave) time
              * Real.cos (frequencies wave * shift)) := by
      rcases le_or_gt 0 (amplitudes wave) with is_not_negative | is_negative
      · exact ⟨angle, by rw [at_the_top, abs_of_nonneg is_not_negative]⟩
      · refine ⟨angle + PI, ?_⟩
        have half_turn : angle + PI + frequencies wave * shift
            = (angle + frequencies wave * shift) + PI := by ring
        rw [half_turn, Real.sin_add_pi, Real.sin_add_pi, ← at_the_top,
          abs_of_neg is_negative]
        ring
    refine ⟨target_angle - frequencies wave * data_input, ?_⟩
    have at_data_input : frequencies wave * data_input
        + (target_angle - frequencies wave * data_input) = target_angle := by ring
    have at_input : frequencies wave * (data_input + shift)
        + (target_angle - frequencies wave * data_input)
        = target_angle + frequencies wave * shift := by ring
    rw [at_data_input, at_input]
    unfold GET_WAVE_WORST_ERROR
    simp only
    rw [show Real.exp (-(frequencies wave ^ 2 * (time : ℝ)))
      = GET_FADE (frequencies wave) time from rfl, ← signed_gap]
    ring
  choose phases phases_spec using each_wave
  refine ⟨phases, ?_⟩
  unfold_named_pieces
  rw [heat_fades_a_sum_of_waves_wave_by_wave]
  have gap_is_the_sum :
      GET_SUM_OF_WAVES (GET_FADED amplitudes frequencies time) frequencies phases
          (data_input + shift)
        - GET_SUM_OF_WAVES amplitudes frequencies phases data_input
      = GET_WORST_SUM amplitudes frequencies time shift := by
    unfold GET_SUM_OF_WAVES GET_FADED GET_WORST_SUM
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun wave _ => phases_spec wave
  rw [gap_is_the_sum]
  exact abs_of_nonneg (Finset.sum_nonneg fun wave _ => by
    unfold GET_WAVE_WORST_ERROR
    positivity)

/-- **The true worst error of a sum of waves over all phases.** There is one
shift within the tolerance whose worst sum bounds the error of every phases, at
every data input and every input within the tolerance, and is reached. -/
theorem the_worst_error_of_a_sum_of_waves_over_all_phases_is_the_largest_worst_sum
    {wave_count : ℕ}
    (amplitudes frequencies : Fin wave_count → ℝ)
    (time : ℝ≥0)
    {tolerance : ℝ}
    (tolerance_is_not_negative : 0 ≤ tolerance) :
    ∃ worst_shift : ℝ, |worst_shift| ≤ tolerance
      ∧ (∀ phases : Fin wave_count → ℝ, ∀ data_input input : ℝ,
          |input - data_input| ≤ tolerance →
          |APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases) input
              - GET_SUM_OF_WAVES amplitudes frequencies phases data_input|
            ≤ GET_WORST_SUM amplitudes frequencies time worst_shift)
      ∧ ∀ data_input : ℝ, ∃ phases : Fin wave_count → ℝ,
          |APPLY_HEAT time (GET_SUM_OF_WAVES amplitudes frequencies phases)
                (data_input + worst_shift)
              - GET_SUM_OF_WAVES amplitudes frequencies phases data_input|
            = GET_WORST_SUM amplitudes frequencies time worst_shift := by
  have worst_sum_is_continuous :
      Continuous (GET_WORST_SUM amplitudes frequencies time) := by
    unfold GET_WORST_SUM GET_WAVE_WORST_ERROR
    fun_prop
  obtain ⟨worst_shift, is_allowed, is_largest⟩ :=
    (isCompact_Icc (a := -tolerance) (b := tolerance)).exists_isMaxOn
      (Set.nonempty_Icc.mpr (by linarith)) worst_sum_is_continuous.continuousOn
  refine ⟨worst_shift, abs_le.mpr is_allowed, ?_, ?_⟩
  · intro phases data_input input is_near
    have at_this_shift :=
      heated_sum_of_waves_is_within_the_worst_sum_at_the_shift amplitudes
        frequencies phases time data_input (input - data_input)
    simp only [add_sub_cancel] at at_this_shift
    exact at_this_shift.trans (is_largest (abs_le.mp is_near))
  · intro data_input
    exact heated_sum_of_waves_reaches_the_worst_sum_for_some_phases amplitudes
      frequencies time data_input worst_shift

end SquigglyLine
