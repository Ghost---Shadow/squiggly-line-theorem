/-
Fourier series and fractals: how steep is a sum of waves?

`book/connection-to-surfaces-and-waves/the-wave-series/README.md` has the plain English of every proof
here. The notes it builds on are `book/connection-to-surfaces-and-waves/fourier-fractal/README.md`.

A sum of waves, each with its own amplitude, frequency and phase, is one
squiggly line:

    wave_sum(input) = sum over i < wave_count of
        amplitude[i] * sin(frequency[i] * input + phase[i])

The geometric case is the Weierstrass-type series of the notes. The
amplitudes are `amplitude_ratio ^ i` and the frequencies are
`frequency_ratio ^ i`, with any phases. Write `growth` for
`|amplitude_ratio| * |frequency_ratio|`. Each wave is `growth` times as steep
as the one before.

What is proved, in three parts.

* **Any sum of waves.** The slope of the sum of the first `wave_count`
  waves is at most the sum of `|amplitude| * |frequency|`. This is the
  two-wave proof of `../../connection-to-famous-problems/the-waves-of-the-primes/PrimeWaves.lean`, for any number of waves.
* **The partial sums of the geometric series.** The slope of the first
  `wave_count` terms is at most `1 + growth + ... + growth ^ (wave_count - 1)`.
  With `growth < 1` this is below `1 / (1 - growth)` for every
  `wave_count`. With `growth > 1` it is below `growth ^ wave_count / (growth -
  1)`. The bound is not slack: with zero phases and non-negative ratios, no
  smaller slope limit holds, so the slope of the partial sums is at least
  `growth ^ (wave_count - 1)`.
* **The limit.** With `|amplitude_ratio| < 1` the partial sums converge at
  every input to the series. With `|amplitude_ratio| < 1` and `growth < 1`
  the series has slope at most `1 / (1 - growth)`, and the sandwich applies
  to it. Nothing is proved about the limit for `growth > 1`, and nothing
  about fractal dimension.

Note that `growth < 1` alone does not make the series exist: with
`|amplitude_ratio| >= 1` and a small frequency ratio the amplitudes do not
fall. The statements about the series ask for both.

Definitions:

| Name                      | Meaning                                       |
|---------------------------|-----------------------------------------------|
| `GET_WAVE_SUM`            | the sum of the first `wave_count` waves       |
| `GET_GEOMETRIC_WAVE_SUM`  | the same, with amplitudes `amplitude_ratio ^ i`|
|                           | and frequencies `frequency_ratio ^ i`         |
| `GET_GEOMETRIC_SERIES`    | the infinite sum, where it exists             |
| `GET_GROWTH`              | the slope factor from one wave to the next    |

Theorems, by part:

* Any sum of waves: `wave_sum_slope_is_at_most_amplitudes_times_frequencies`.
* Partial sums: `geometric_wave_sum_slope_is_at_most_a_geometric_sum`,
  `geometric_wave_sum_slope_is_below_one_over_one_minus_growth`,
  `geometric_wave_sum_slope_is_below_a_power_of_growth`,
  `no_slope_limit_below_the_geometric_sum_holds_for_zero_phases`,
  `zero_phase_geometric_wave_sum_has_slope_at_least_the_last_term`.
* The limit: `geometric_wave_sums_converge_to_the_series`,
  `geometric_series_has_finite_slope`, `geometric_series_pays_the_slope_tax`.

Not done: the number of crossings of a lacunary sum, and the kinks a ReLU
network then needs.
-/
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import «the-squiggly-line-theorem».slope.Sandwich
import «the-squiggly-line-theorem».«the-sine».SineCloser

namespace SquigglyLine

open Real NNReal

/-- The sum of the first `wave_count` waves, as a function of the input.
Python: `sum(amplitude[i] * sin(frequency[i] * input + phase[i])
for i in range(wave_count))`. -/
noncomputable def GET_WAVE_SUM
    (amplitude : ℕ → ℝ)
    (frequency : ℕ → ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ) : RealFunction :=
  fun input =>
    ∑ i ∈ Finset.range wave_count,
      amplitude i * sin (frequency i * input + phase i)

/-- The Weierstrass-type sum of the first `wave_count` waves: the amplitudes
are `amplitude_ratio ^ i` and the frequencies are `frequency_ratio ^ i`.
Python: `sum(amplitude_ratio ** i * sin(frequency_ratio ** i * input + phase[i])
for i in range(wave_count))`. -/
noncomputable def GET_GEOMETRIC_WAVE_SUM
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ) : RealFunction :=
  GET_WAVE_SUM (fun i => amplitude_ratio ^ i) (fun i => frequency_ratio ^ i)
    phase wave_count

/-- The Weierstrass-type series, with every wave in it: the limit of the
sums above. It is a real function only where the sum converges, which
`geometric_wave_sums_converge_to_the_series` shows for
`|amplitude_ratio| < 1`. -/
noncomputable def GET_GEOMETRIC_SERIES
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ) : RealFunction :=
  fun input =>
    ∑' i : ℕ,
      amplitude_ratio ^ i * sin (frequency_ratio ^ i * input + phase i)

/-- How much steeper each wave is than the one before: the product of the two
ratios, in absolute value. Below 1 the waves lose steepness; above 1 they
gain it.
Python: `abs(amplitude_ratio) * abs(frequency_ratio)`. -/
noncomputable def GET_GROWTH
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ) : SlopeLimit :=
  ‖amplitude_ratio‖₊ * ‖frequency_ratio‖₊

/-! ## Any sum of waves -/

/-- **A sum of waves has slope at most the sum of amplitude times
frequency.** The first `wave_count` waves, with any amplitudes, frequencies
and phases: the sum has slope at most `|amplitude i| * |frequency i|`, added
up over the waves. -/
theorem wave_sum_slope_is_at_most_amplitudes_times_frequencies
    (amplitude : ℕ → ℝ)
    (frequency : ℕ → ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ) :
    let wave_sum := GET_WAVE_SUM amplitude frequency phase wave_count
    let slope_limit : SlopeLimit :=  -- each wave climbs at most amplitude * frequency
      ∑ i ∈ Finset.range wave_count, ‖amplitude i‖₊ * ‖frequency i‖₊
    LipschitzWith slope_limit wave_sum := by
  unfold_named_pieces
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  -- Each wave moves by at most its own share of the slope limit.
  have each_wave :
      ∀ i ∈ Finset.range wave_count,
        |amplitude i * sin (frequency i * input + phase i)
            - amplitude i * sin (frequency i * other_input + phase i)|
          ≤ ‖amplitude i‖₊ * ‖frequency i‖₊ * dist input other_input := by
    intro i _
    have wave_is_lipschitz :=
      (sine_slope_is_at_most_amplitude_times_frequency
        (amplitude i) (frequency i) (phase i)).dist_le_mul input other_input
    simpa [Real.dist_eq] using wave_is_lipschitz
  simp only [Real.dist_eq, GET_WAVE_SUM, ← Finset.sum_sub_distrib,
    NNReal.coe_sum, NNReal.coe_mul, coe_nnnorm]
  calc |∑ i ∈ Finset.range wave_count,
          (amplitude i * sin (frequency i * input + phase i)
            - amplitude i * sin (frequency i * other_input + phase i))|
      ≤ ∑ i ∈ Finset.range wave_count,
          |amplitude i * sin (frequency i * input + phase i)
            - amplitude i * sin (frequency i * other_input + phase i)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ Finset.range wave_count,
          ‖amplitude i‖₊ * ‖frequency i‖₊ * |input - other_input| := by
        refine Finset.sum_le_sum fun i in_range => ?_
        simpa [Real.dist_eq] using each_wave i in_range
    _ = (∑ i ∈ Finset.range wave_count,
          (‖amplitude i‖₊ : ℝ) * ‖frequency i‖₊) * |input - other_input| := by
        rw [Finset.sum_mul]

/-! ## The partial sums of the geometric series -/

/-- **The first terms of the series have slope at most a geometric sum.** With
amplitudes `amplitude_ratio ^ i` and frequencies `frequency_ratio ^ i`, the
slope of the first `wave_count` terms is at most
`1 + growth + growth ^ 2 + ...` up to `growth ^ (wave_count - 1)`. -/
theorem geometric_wave_sum_slope_is_at_most_a_geometric_sum
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ) :
    let wave_sum :=
      GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase wave_count
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let slope_limit : SlopeLimit :=
      ∑ i ∈ Finset.range wave_count, growth ^ i  -- wave i is growth ^ i as steep as wave 0
    LipschitzWith slope_limit wave_sum := by
  unfold_named_pieces
  have lipschitz_with_each_wave :=
    wave_sum_slope_is_at_most_amplitudes_times_frequencies
      (fun i => amplitude_ratio ^ i) (fun i => frequency_ratio ^ i)
      phase wave_count
  have terms_equal :
      ∑ i ∈ Finset.range wave_count,
          ‖amplitude_ratio ^ i‖₊ * ‖frequency_ratio ^ i‖₊
        = ∑ i ∈ Finset.range wave_count,
          GET_GROWTH amplitude_ratio frequency_ratio ^ i :=
    Finset.sum_congr rfl fun i _ => by simp [GET_GROWTH, mul_pow]
  rw [← terms_equal]
  exact lipschitz_with_each_wave

/-- **With `growth < 1`, every partial sum has slope below `1 / (1 - growth)`.**
The bound does not depend on `wave_count`: adding more terms never makes the
slope limit worse. -/
theorem geometric_wave_sum_slope_is_below_one_over_one_minus_growth
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ)
    (growth_is_less_than_one :
      GET_GROWTH amplitude_ratio frequency_ratio < 1) :
    let wave_sum :=
      GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase wave_count
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let slope_limit : SlopeLimit := (1 - growth)⁻¹  -- the sum of the whole geometric series
    LipschitzWith slope_limit wave_sum := by
  unfold_named_pieces
  refine (geometric_wave_sum_slope_is_at_most_a_geometric_sum
    amplitude_ratio frequency_ratio phase wave_count).weaken ?_
  exact sum_le_hasSum (f := fun i =>
      GET_GROWTH amplitude_ratio frequency_ratio ^ i)
    (Finset.range wave_count) (fun _ _ => bot_le)
    (NNReal.hasSum_geometric growth_is_less_than_one)

/-- **With `growth > 1`, the slope limit grows like `growth ^ wave_count`.**
Every partial sum has slope at most `growth ^ wave_count / (growth - 1)`. The
next theorem shows this growth is real and not slack. -/
theorem geometric_wave_sum_slope_is_below_a_power_of_growth
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (wave_count : ℕ)
    (growth_is_greater_than_one :
      1 < GET_GROWTH amplitude_ratio frequency_ratio) :
    let wave_sum :=
      GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase wave_count
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let slope_limit : SlopeLimit :=
      growth ^ wave_count / (growth - 1)  -- (growth ^ wave_count - 1) / (growth - 1), a little rounded up
    LipschitzWith slope_limit wave_sum := by
  unfold_named_pieces
  refine (geometric_wave_sum_slope_is_at_most_a_geometric_sum
    amplitude_ratio frequency_ratio phase wave_count).weaken ?_
  set growth := GET_GROWTH amplitude_ratio frequency_ratio with growth_def
  have growth_is_greater_than_one_as_real : (1 : ℝ) < growth := by
    exact_mod_cast growth_is_greater_than_one
  have sum_equals :
      (∑ i ∈ Finset.range wave_count, (growth : ℝ) ^ i)
        = ((growth : ℝ) ^ wave_count - 1) / ((growth : ℝ) - 1) :=
    geom_sum_eq growth_is_greater_than_one_as_real.ne' wave_count
  rw [← NNReal.coe_le_coe]
  push_cast
  rw [NNReal.coe_sub growth_is_greater_than_one.le, NNReal.coe_one, sum_equals]
  exact div_le_div_of_nonneg_right (by linarith) (by linarith)

/-- **The bound is not slack.** Take zero phases and non-negative ratios, so
that every wave starts rising at input 0. Then no slope limit smaller than
`1 + growth + ... + growth ^ (wave_count - 1)` holds for the partial sum: its
slope at input 0 is exactly that. -/
theorem no_slope_limit_below_the_geometric_sum_holds_for_zero_phases
    {amplitude_ratio : ℝ}
    {frequency_ratio : ℝ}
    (amplitude_ratio_nonneg : 0 ≤ amplitude_ratio)
    (frequency_ratio_nonneg : 0 ≤ frequency_ratio)
    (wave_count : ℕ)
    {slope_limit : SlopeLimit}
    (slope_is_bounded :
      LipschitzWith slope_limit
        (GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio
          (fun _ => 0) wave_count)) :
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let geometric_sum : SlopeLimit :=
      ∑ i ∈ Finset.range wave_count, growth ^ i
    geometric_sum ≤ slope_limit := by
  unfold_named_pieces
  -- The slope at input 0 is the sum of the slopes of the waves, each at its steepest.
  have slope_at_zero :
      HasDerivAt
        (GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio
          (fun _ => 0) wave_count)
        (∑ i ∈ Finset.range wave_count,
          amplitude_ratio ^ i * (frequency_ratio ^ i
            * cos (frequency_ratio ^ i * 0 + 0))) 0 := by
    unfold GET_GEOMETRIC_WAVE_SUM GET_WAVE_SUM
    have sum_has_slope := HasDerivAt.fun_sum (u := Finset.range wave_count)
      (A := fun i (input : ℝ) =>
        amplitude_ratio ^ i * sin (frequency_ratio ^ i * input + 0))
      (A' := fun i =>
        amplitude_ratio ^ i * (cos (frequency_ratio ^ i * 0 + 0)
          * (frequency_ratio ^ i * 1)))
      (x := 0) fun i _ =>
        (((hasDerivAt_id (0 : ℝ)).const_mul (frequency_ratio ^ i)).add_const
          0).sin.const_mul (amplitude_ratio ^ i)
    simpa [mul_comm, mul_left_comm] using sum_has_slope
  have slope_norm := slope_at_zero.le_of_lipschitz slope_is_bounded
  have slope_equals :
      (∑ i ∈ Finset.range wave_count,
          amplitude_ratio ^ i * (frequency_ratio ^ i
            * cos (frequency_ratio ^ i * 0 + 0)))
        = ((∑ i ∈ Finset.range wave_count,
              GET_GROWTH amplitude_ratio frequency_ratio ^ i
            : SlopeLimit) : ℝ) := by
    push_cast
    refine Finset.sum_congr rfl fun i _ => ?_
    simp [GET_GROWTH, Real.norm_of_nonneg amplitude_ratio_nonneg,
      Real.norm_of_nonneg frequency_ratio_nonneg, mul_pow]
  rw [slope_equals, Real.norm_of_nonneg (NNReal.coe_nonneg _)] at slope_norm
  exact_mod_cast slope_norm

/-- **The slope of the zero-phase partial sums is at least `growth` to the
last power.** With non-negative ratios and `0 < wave_count`, any slope limit
of the sum of the first `wave_count` terms is at least
`growth ^ (wave_count - 1)`. For `growth > 1` that grows like
`growth ^ wave_count`, so the bound of the previous theorems cannot be
improved by more than a constant. -/
theorem zero_phase_geometric_wave_sum_has_slope_at_least_the_last_term
    {amplitude_ratio : ℝ}
    {frequency_ratio : ℝ}
    (amplitude_ratio_nonneg : 0 ≤ amplitude_ratio)
    (frequency_ratio_nonneg : 0 ≤ frequency_ratio)
    {wave_count : ℕ}
    (wave_count_pos : 0 < wave_count)
    {slope_limit : SlopeLimit}
    (slope_is_bounded :
      LipschitzWith slope_limit
        (GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio
          (fun _ => 0) wave_count)) :
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let last_term := growth ^ (wave_count - 1)  -- the steepest wave is the last one
    last_term ≤ slope_limit := by
  unfold_named_pieces
  refine le_trans ?_
    (no_slope_limit_below_the_geometric_sum_holds_for_zero_phases
      amplitude_ratio_nonneg frequency_ratio_nonneg wave_count slope_is_bounded)
  exact Finset.single_le_sum (f := fun i =>
      GET_GROWTH amplitude_ratio frequency_ratio ^ i) (fun _ _ => bot_le)
    (Finset.mem_range.mpr (Nat.sub_lt wave_count_pos one_pos))

/-! ## The limit -/

/-- Each wave of the series is at most as large as `|amplitude_ratio| ^ i`. -/
private theorem wave_of_the_series_is_at_most_its_amplitude
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (input : ℝ)
    (i : ℕ) :
    let wave :=
      amplitude_ratio ^ i * sin (frequency_ratio ^ i * input + phase i)
    let wave_size := ‖wave‖
    let amplitude_size := ‖amplitude_ratio‖ ^ i  -- the sine is at most 1
    wave_size ≤ amplitude_size := by
  unfold_named_pieces
  rw [norm_mul, norm_pow]
  exact mul_le_of_le_one_right (by positivity)
    (by simpa using abs_sin_le_one _)

/-- The waves of the series add up, at every input, when
`|amplitude_ratio| < 1`. -/
private theorem waves_of_the_series_are_summable
    {amplitude_ratio : ℝ}
    (amplitude_ratio_is_small : ‖amplitude_ratio‖ < 1)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (input : ℝ) :
    let wave := fun i : ℕ =>
      amplitude_ratio ^ i * sin (frequency_ratio ^ i * input + phase i)
    Summable wave := by
  unfold_named_pieces
  exact Summable.of_norm_bounded
    (summable_geometric_of_lt_one (norm_nonneg _) amplitude_ratio_is_small)
    (wave_of_the_series_is_at_most_its_amplitude _ _ _ _)

/-- **The partial sums converge to the series.** With `|amplitude_ratio| < 1`,
at every input the sum of the first `wave_count` waves tends to the value of
the series as `wave_count` grows. This holds for any `frequency_ratio`, small
or large: it is the amplitudes that decide. -/
theorem geometric_wave_sums_converge_to_the_series
    {amplitude_ratio : ℝ}
    (amplitude_ratio_is_small : ‖amplitude_ratio‖₊ < 1)
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (input : ℝ) :
    let partial_sum := fun wave_count =>
      GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase wave_count
        input
    let series_value :=
      GET_GEOMETRIC_SERIES amplitude_ratio frequency_ratio phase input
    Filter.Tendsto partial_sum Filter.atTop (nhds series_value) := by
  unfold_named_pieces
  have amplitude_ratio_norm_is_small : ‖amplitude_ratio‖ < 1 := by
    exact_mod_cast amplitude_ratio_is_small
  exact (waves_of_the_series_are_summable amplitude_ratio_norm_is_small
    frequency_ratio phase input).hasSum.tendsto_sum_nat

/-- **The series has finite slope when `growth < 1`.** With
`|amplitude_ratio| < 1` and `growth < 1`, the series, the limit of the partial
sums, has slope at most `1 / (1 - growth)`. The limit of curves of bounded
slope is a curve of bounded slope. -/
theorem geometric_series_has_finite_slope
    {amplitude_ratio : ℝ}
    {frequency_ratio : ℝ}
    (amplitude_ratio_is_small : ‖amplitude_ratio‖₊ < 1)
    (growth_is_less_than_one :
      GET_GROWTH amplitude_ratio frequency_ratio < 1)
    (phase : ℕ → ℝ) :
    let series := GET_GEOMETRIC_SERIES amplitude_ratio frequency_ratio phase
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let slope_limit : SlopeLimit := (1 - growth)⁻¹  -- the same limit as for every partial sum
    LipschitzWith slope_limit series := by
  unfold_named_pieces
  have amplitude_ratio_norm_is_small : ‖amplitude_ratio‖ < 1 := by
    exact_mod_cast amplitude_ratio_is_small
  have partial_sums_are_lipschitz :=
    fun wave_count =>
      geometric_wave_sum_slope_is_below_one_over_one_minus_growth
        amplitude_ratio frequency_ratio phase wave_count
        growth_is_less_than_one
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  -- Two partial sums differ by at most the bound times the gap; take the limit.
  have gap_of_partial_sums :
      ∀ wave_count : ℕ,
        |GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
              wave_count input
            - GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
              wave_count other_input|
          ≤ ((1 - GET_GROWTH amplitude_ratio frequency_ratio)⁻¹ : SlopeLimit)
              * dist input other_input := by
    intro wave_count
    simpa [Real.dist_eq] using
      (partial_sums_are_lipschitz wave_count).dist_le_mul input other_input
  have tendsto_gap :
      Filter.Tendsto
        (fun wave_count : ℕ =>
          |GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
              wave_count input
            - GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
              wave_count other_input|)
        Filter.atTop
        (nhds |GET_GEOMETRIC_SERIES amplitude_ratio frequency_ratio phase input
          - GET_GEOMETRIC_SERIES amplitude_ratio frequency_ratio phase
            other_input|) :=
    ((geometric_wave_sums_converge_to_the_series amplitude_ratio_is_small
        frequency_ratio phase input).sub
      (geometric_wave_sums_converge_to_the_series amplitude_ratio_is_small
        frequency_ratio phase other_input)).abs
  rw [Real.dist_eq]
  exact le_of_tendsto tendsto_gap
    (Filter.Eventually.of_forall gap_of_partial_sums)

/-- **The series pays the slope tax.** With `|amplitude_ratio| < 1` and
`growth < 1`, the vertical error of the series at any data point is at most
the stretch `√(1 + slope_limit ^ 2)` times the distance to the nearest point
of the series. This is the sandwich of the chapter “The slope of a network”, for a curve with
infinitely many waves. -/
theorem geometric_series_pays_the_slope_tax
    {amplitude_ratio : ℝ}
    {frequency_ratio : ℝ}
    (amplitude_ratio_is_small : ‖amplitude_ratio‖₊ < 1)
    (growth_is_less_than_one :
      GET_GROWTH amplitude_ratio frequency_ratio < 1)
    (phase : ℕ → ℝ)
    (data_point : DataPoint ℝ) :
    let series := GET_GEOMETRIC_SERIES amplitude_ratio frequency_ratio phase
    let growth := GET_GROWTH amplitude_ratio frequency_ratio
    let slope_limit : SlopeLimit := (1 - growth)⁻¹
    let vertical_error   := GET_VERTICAL_ERROR series data_point
    let nearest_distance := GET_NEAREST_DISTANCE series data_point
    let stretch          := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance :=
  vertical_error_is_at_most_stretch_times_nearest_distance
    (geometric_series_has_finite_slope amplitude_ratio_is_small
      growth_is_less_than_one phase)
    data_point

end SquigglyLine
