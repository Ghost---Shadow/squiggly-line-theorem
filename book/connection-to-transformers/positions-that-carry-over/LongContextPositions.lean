/-
Long context: stretched positions, slow clocks, and attention as random waves.
The plain English is in `book/connection-to-transformers/long-context-positions/README.md`.

* **A3, first.** Stretch every position by `trained_length / new_length`. Every
  gap of the longer context becomes a gap of at most the trained length
  (`stretched_positions_put_every_gap_inside_the_trained_range`), a position
  of the new range lands in the trained range
  (`stretched_positions_stay_inside_the_trained_range`), and stretching is the
  same as slowing every clock (`stretching_positions_slows_every_clock`).
  The price: the code of a stretched position is less steep, so a reader that
  must tell neighbours apart needs more slope
  (`stretched_position_code_is_less_steep`,
  `telling_neighbours_apart_takes_more_slope_after_stretching`).
* **A3, second.** A clock that has turned once round within the trained length
  has shown every phase
  (`fast_clock_shows_every_phase_inside_the_trained_range`); a slower one has
  not (`slow_clock_misses_a_phase_inside_the_trained_range`); after
  stretching, no clock shows a new phase
  (`stretched_clock_shows_only_phases_seen_in_training`). In the form of
  `COVERS_WITHIN`: `fast_clock_covers_its_band_within_the_trained_length`.
* **B5.** For keys of one length, the attention weights are an average of
  random cosine waves, divided by the sum over the keys
  (`attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total`,
  and with a wave of the query times a wave of the key:
  `attention_weight_is_the_average_of_random_query_and_key_waves_over_their_total`).
  This is the sine and cosine construction, not the positive features that
  the Performer uses.

Definitions of the file:

| Name                     | Meaning                                  |
|--------------------------|------------------------------------------|
| `GET_STRETCHED_POSITION` | a position, multiplied by trained / new  |

Statements name each quantity with a `let`; hypotheses and exists/forall forms
stay as they are.

Also `average_cosine_of_a_random_direction_is_a_bump`: the average of
`cos (frequency . direction)` over the standard bell curve of a space.
-/
import Mathlib.Probability.Distributions.Gaussian.Multivariate
import «connection-to-the-shape-of-a-network».«the-lift».Positions
import «connection-to-the-shape-of-a-network».«the-lift».RandomFourier
import «connection-to-similarity-and-counting».neighbours.Neighbours
import «the-squiggly-line-theorem».«the-sine».SineCloser

namespace SquigglyLine

open Real

/-! ## A3: stretched positions -/

section Stretch

/-- A position, stretched: multiplied by `trained_length / new_length`.
Python: `position * trained_length / new_length`. -/
noncomputable def GET_STRETCHED_POSITION
    (trained_length : ℝ)
    (new_length : ℝ)
    (position : ℝ) : ℝ :=
  position * (trained_length / new_length)

/-- **Every gap inside the trained range.** Two positions of the longer
context are at most `new_length` apart. After stretching, they are at most
`trained_length` apart: a gap that the model was trained on. -/
theorem stretched_positions_put_every_gap_inside_the_trained_range
    {trained_length : ℝ}
    {new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    (position : ℝ)
    (other_position : ℝ)
    (gap_is_in_the_new_range : |position - other_position| ≤ new_length) :
    let stretched_position :=
      GET_STRETCHED_POSITION trained_length new_length position
    let other_stretched   :=
      GET_STRETCHED_POSITION trained_length new_length other_position
    let gap               := |position - other_position|
    let stretched_gap     := |stretched_position - other_stretched|
    let stretch           := trained_length / new_length
    let gap_is_scaled     := stretched_gap = gap * stretch  -- `stretch ≥ 0` comes out of `| |`
    let gap_is_trained    := stretched_gap ≤ trained_length
    gap_is_scaled ∧ gap_is_trained := by
  unfold_named_pieces
  have new_length_is_positive : 0 < new_length :=
    lt_of_lt_of_le trained_length_is_positive new_length_is_at_least_trained
  have stretch_is_not_negative : 0 ≤ trained_length / new_length :=
    (div_pos trained_length_is_positive new_length_is_positive).le
  have gap_is_scaled :
      |GET_STRETCHED_POSITION trained_length new_length position
        - GET_STRETCHED_POSITION trained_length new_length other_position|
        = |position - other_position| * (trained_length / new_length) := by
    simp only [GET_STRETCHED_POSITION]
    rw [← sub_mul, abs_mul, abs_of_nonneg stretch_is_not_negative]
  refine ⟨gap_is_scaled, ?_⟩
  rw [gap_is_scaled]
  calc |position - other_position| * (trained_length / new_length)
      ≤ new_length * (trained_length / new_length) :=
        mul_le_mul_of_nonneg_right gap_is_in_the_new_range
          stretch_is_not_negative
    _ = trained_length := by field_simp

/-- A position of the new range, `0` to `new_length`, is stretched into the
trained range, `0` to `trained_length`. -/
theorem stretched_positions_stay_inside_the_trained_range
    {trained_length : ℝ}
    {new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    {position : ℝ}
    (position_is_in_the_new_range : position ∈ Set.Icc 0 new_length) :
    let stretched_position :=
      GET_STRETCHED_POSITION trained_length new_length position
    let trained_range : Set ℝ := Set.Icc 0 trained_length
    stretched_position ∈ trained_range := by
  unfold_named_pieces
  have new_length_is_positive : 0 < new_length :=
    lt_of_lt_of_le trained_length_is_positive new_length_is_at_least_trained
  have stretch_is_not_negative : 0 ≤ trained_length / new_length :=
    (div_pos trained_length_is_positive new_length_is_positive).le
  refine ⟨mul_nonneg position_is_in_the_new_range.1
    stretch_is_not_negative, ?_⟩
  calc position * (trained_length / new_length)
      ≤ new_length * (trained_length / new_length) :=
        mul_le_mul_of_nonneg_right position_is_in_the_new_range.2
          stretch_is_not_negative
    _ = trained_length := by field_simp

/-- **Stretching is slowing every clock.** The angle of a stretched position
is the angle of the position at a frequency multiplied by
`trained_length / new_length`. -/
theorem stretching_positions_slows_every_clock
    (trained_length : ℝ)
    (new_length : ℝ)
    (frequency : ℝ)
    (position : ℝ) :
    let stretched_position :=
      GET_STRETCHED_POSITION trained_length new_length position
    let stretched_angle := stretched_position * frequency
    let slower_frequency := frequency * (trained_length / new_length)
    let slower_angle := position * slower_frequency
    stretched_angle = slower_angle := by
  unfold_named_pieces
  simp only [GET_STRETCHED_POSITION]
  ring

end Stretch

/-! ### The price in slope for a position code -/

section Price

variable {Code : Type*} [PseudoMetricSpace Code]

/-- **The code of a stretched position is less steep.** A position code is
any map from positions to a space, with two codes never further apart than
`code_slope` times the gap. The code of the stretched positions has slope
at most `trained_length / new_length` times as large: neighbouring tokens are
closer together in the code by that factor. This is "squeezing multiplies the
slope limit" for a code with many coordinates. -/
theorem stretched_position_code_is_less_steep
    {trained_length : ℝ}
    {new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    (code : ℝ → Code)
    {code_slope : ℝ}
    (code_slope_is_bounded :
      ∀ position other_position : ℝ,
        dist (code position) (code other_position)
          ≤ code_slope * |position - other_position|)
    (position : ℝ)
    (other_position : ℝ) :
    let stretched_code :=
      fun place =>
        code (GET_STRETCHED_POSITION trained_length new_length place)
    let stretch        := trained_length / new_length
    let code_gap       := dist (stretched_code position)
                            (stretched_code other_position)
    let gap            := |position - other_position|
    let stretched_slope_limit := stretch * code_slope  -- same climb, shorter run
    code_gap ≤ stretched_slope_limit * gap := by
  unfold_named_pieces
  have new_length_is_positive : 0 < new_length :=
    lt_of_lt_of_le trained_length_is_positive new_length_is_at_least_trained
  have stretch_is_not_negative : 0 ≤ trained_length / new_length :=
    (div_pos trained_length_is_positive new_length_is_positive).le
  have gap_is_scaled :
      |GET_STRETCHED_POSITION trained_length new_length position
        - GET_STRETCHED_POSITION trained_length new_length other_position|
        = |position - other_position| * (trained_length / new_length) := by
    simp only [GET_STRETCHED_POSITION]
    rw [← sub_mul, abs_mul, abs_of_nonneg stretch_is_not_negative]
  refine (code_slope_is_bounded _ _).trans ?_
  rw [gap_is_scaled]
  exact le_of_eq (by ring)

/-- **The price of telling neighbours apart.** A reader takes the code of a
position and gives a number, with slope at most `reader_slope`. If, on the
stretched code, it tells two positions apart by at least
`needed_difference`, then `reader_slope` is at least
`needed_difference / (stretch * code_slope * gap)`. Without stretching the
same argument gives `needed_difference / (code_slope * gap)`. So the slope
that the argument asks of the reader is divided by the stretch, that is,
multiplied by `new_length / trained_length`. -/
theorem telling_neighbours_apart_takes_more_slope_after_stretching
    {trained_length : ℝ}
    {new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    (code : ℝ → Code)
    {code_slope : ℝ}
    (code_slope_is_positive : 0 < code_slope)
    (code_slope_is_bounded :
      ∀ position other_position : ℝ,
        dist (code position) (code other_position)
          ≤ code_slope * |position - other_position|)
    (reader : Code → ℝ)
    {reader_slope : ℝ}
    (reader_slope_is_not_negative : 0 ≤ reader_slope)
    (reader_slope_is_bounded :
      ∀ point other_point : Code,
        |reader point - reader other_point|
          ≤ reader_slope * dist point other_point)
    {position other_position : ℝ}
    (positions_are_apart : position ≠ other_position)
    {needed_difference : ℝ}
    (reader_tells_them_apart :
      needed_difference ≤
        |reader (code (GET_STRETCHED_POSITION trained_length new_length
            position))
          - reader (code (GET_STRETCHED_POSITION trained_length new_length
            other_position))|) :
    let stretch := trained_length / new_length
    let gap     := |position - other_position|
    let slope_needed_without_stretching :=
      needed_difference / (code_slope * gap)
    let slope_needed_with_stretching :=
      needed_difference / (stretch * code_slope * gap)
    let reader_is_steep_enough :=
      slope_needed_with_stretching ≤ reader_slope
    let price_is_the_stretch :=
      slope_needed_with_stretching
        = slope_needed_without_stretching / stretch
    reader_is_steep_enough ∧ price_is_the_stretch := by
  unfold_named_pieces
  have new_length_is_positive : 0 < new_length :=
    lt_of_lt_of_le trained_length_is_positive new_length_is_at_least_trained
  have stretch_is_positive : 0 < trained_length / new_length :=
    div_pos trained_length_is_positive new_length_is_positive
  have gap_is_positive : 0 < |position - other_position| :=
    abs_pos.mpr (sub_ne_zero.mpr positions_are_apart)
  have run_is_positive :
      0 < trained_length / new_length * code_slope
        * |position - other_position| := by positivity
  constructor
  · rw [div_le_iff₀ run_is_positive]
    have code_gap_is_small :
        dist (code (GET_STRETCHED_POSITION trained_length new_length position))
          (code (GET_STRETCHED_POSITION trained_length new_length
            other_position))
          ≤ trained_length / new_length * code_slope
            * |position - other_position| :=
      stretched_position_code_is_less_steep
        trained_length_is_positive new_length_is_at_least_trained code
        code_slope_is_bounded position other_position
    calc needed_difference
        ≤ _ := reader_tells_them_apart
      _ ≤ reader_slope * dist _ _ := reader_slope_is_bounded _ _
      _ ≤ reader_slope * (trained_length / new_length * code_slope
            * |position - other_position|) :=
          mul_le_mul_of_nonneg_left code_gap_is_small
            reader_slope_is_not_negative
  · field_simp

end Price

/-! ## A3: only a slow clock needs the squeeze -/

section Clocks

/-- **A fast clock has shown every phase.** If the clock turns once round
within the trained length (`frequency * trained_length ≥ 2π`), the phase at
every position, however far, is the phase at some trained position. -/
theorem fast_clock_shows_every_phase_inside_the_trained_range
    {trained_length : ℝ}
    {frequency : ℝ}
    (frequency_is_positive : 0 < frequency)
    (clock_turns_once_in_the_trained_length :
      2 * π ≤ frequency * trained_length)
    (position : ℝ) :
    let phase_here    := LIFT_BY_FOURIER frequency position
    let trained_phase := fun trained_position =>
      LIFT_BY_FOURIER frequency trained_position
    ∃ trained_position ∈ Set.Icc 0 trained_length,
      trained_phase trained_position = phase_here := by
  unfold_named_pieces
  have two_pi_is_positive : (0 : ℝ) < 2 * π := by positivity
  -- The angle is some whole turns plus a remainder in `[0, 2π)`.
  set angle := frequency * position with angle_def
  set whole_turns : ℤ := ⌊angle / (2 * π)⌋ with whole_turns_def
  set remainder := angle - whole_turns * (2 * π) with remainder_def
  have remainder_is_not_negative : 0 ≤ remainder := by
    have := Int.floor_le (angle / (2 * π))
    rw [le_div_iff₀ two_pi_is_positive] at this
    linarith
  have remainder_is_less_than_a_turn : remainder < 2 * π := by
    have := Int.lt_floor_add_one (angle / (2 * π))
    rw [div_lt_iff₀ two_pi_is_positive] at this
    linarith
  refine ⟨remainder / frequency, ⟨div_nonneg remainder_is_not_negative
    frequency_is_positive.le, ?_⟩, ?_⟩
  · rw [div_le_iff₀ frequency_is_positive]
    linarith
  · have angle_is_remainder :
        frequency * (remainder / frequency) = remainder := by
      field_simp
    -- Whole turns change neither the cosine nor the sine.
    have same_cosine :
        Real.cos remainder = Real.cos (frequency * position) := by
      rw [remainder_def, angle_def]
      exact Real.cos_sub_int_mul_two_pi _ _
    have same_sine : Real.sin remainder = Real.sin (frequency * position) := by
      rw [remainder_def, angle_def]
      exact Real.sin_sub_int_mul_two_pi _ _
    clear_value remainder
    ext index
    fin_cases index
    · simp [LIFT_BY_FOURIER, angle_is_remainder, same_cosine]
    · simp [LIFT_BY_FOURIER, angle_is_remainder, same_sine]

/-- **A slow clock has not.** If the clock has not turned once round within
the trained length, but does within the new length, some position of the new
range shows a phase that no trained position shows. -/
theorem slow_clock_misses_a_phase_inside_the_trained_range
    {trained_length : ℝ}
    {new_length : ℝ}
    {frequency : ℝ}
    (frequency_is_positive : 0 < frequency)
    (trained_length_is_positive : 0 < trained_length)
    (clock_is_slow_in_the_trained_length :
      frequency * trained_length < 2 * π)
    (clock_turns_once_in_the_new_length :
      2 * π ≤ frequency * new_length) :
    ∃ position ∈ Set.Icc 0 new_length,
      ∀ trained_position ∈ Set.Icc 0 trained_length,
        LIFT_BY_FOURIER frequency trained_position
          ≠ LIFT_BY_FOURIER frequency position := by
  -- The unseen angle is halfway between where the trained range ends and a
  -- full turn.
  set unseen_angle := (frequency * trained_length + 2 * π) / 2
    with unseen_angle_def
  have unseen_is_past_the_trained_angles :
      frequency * trained_length < unseen_angle := by
    rw [unseen_angle_def]; linarith
  have unseen_is_less_than_a_turn : unseen_angle < 2 * π := by
    rw [unseen_angle_def]; linarith
  have angle_is_positive : 0 < frequency * trained_length :=
    mul_pos frequency_is_positive trained_length_is_positive
  refine ⟨unseen_angle / frequency,
    ⟨div_nonneg (by linarith) frequency_is_positive.le, ?_⟩, ?_⟩
  · rw [div_le_iff₀ frequency_is_positive]
    linarith
  · intro trained_position trained_position_in_range same_phase
    obtain ⟨trained_position_is_not_negative,
        trained_position_is_at_most⟩ := trained_position_in_range
    have trained_angle_is_not_negative : 0 ≤ frequency * trained_position :=
      mul_nonneg frequency_is_positive.le trained_position_is_not_negative
    have trained_angle_is_at_most : frequency * trained_position
        ≤ frequency * trained_length :=
      mul_le_mul_of_nonneg_left trained_position_is_at_most
        frequency_is_positive.le
    have same_cosine := congrArg (fun phase => phase 0) same_phase
    have same_sine := congrArg (fun phase => phase 1) same_phase
    have unseen_angle_is_frequency_times_position :
        frequency * (unseen_angle / frequency) = unseen_angle := by
      field_simp
    simp only [LIFT_BY_FOURIER, unseen_angle_is_frequency_times_position]
      at same_cosine same_sine
    simp at same_cosine same_sine
    -- Equal cosine and sine mean the angles differ by whole turns, and they
    -- are less than one turn apart.
    have cosine_of_the_difference :
        Real.cos (frequency * trained_position - unseen_angle) = 1 := by
      rw [Real.cos_sub, same_cosine, same_sine]
      nlinarith [Real.sin_sq_add_cos_sq unseen_angle]
    have difference_is_zero := (Real.cos_eq_one_iff_of_lt_of_lt
      (by linarith) (by linarith)).mp cosine_of_the_difference
    linarith

/-- **After stretching, no clock shows a new phase.** The phase of the
stretched clock at any position of the new range is the phase at a trained
position. -/
theorem stretched_clock_shows_only_phases_seen_in_training
    {trained_length : ℝ}
    {new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    (frequency : ℝ)
    {position : ℝ}
    (position_is_in_the_new_range : position ∈ Set.Icc 0 new_length) :
    let stretched_phase := LIFT_BY_FOURIER frequency
      (GET_STRETCHED_POSITION trained_length new_length position)
    ∃ trained_position ∈ Set.Icc 0 trained_length,
      LIFT_BY_FOURIER frequency trained_position = stretched_phase := by
  unfold_named_pieces
  exact ⟨_, stretched_positions_stay_inside_the_trained_range
    trained_length_is_positive new_length_is_at_least_trained
    position_is_in_the_new_range, rfl⟩

/-- **The coverage form.** If the clock turns half a round within the trained
length (`frequency * trained_length ≥ π`), the sine clock takes every value
of `[-1, 1]` within `trained_length` of every position. -/
theorem fast_clock_covers_its_band_within_the_trained_length
    {trained_length : ℝ}
    {frequency : ℝ}
    (frequency_is_positive : 0 < frequency)
    (clock_turns_half_a_round_in_the_trained_length :
      π ≤ frequency * trained_length) :
    let clock : RealFunction := fun position => sin (frequency * position)
    let band : Set ℝ := Set.Icc (-1) 1  -- every value the sine takes
    COVERS_WITHIN clock trained_length band := by
  unfold_named_pieces
  have half_wave_fits : π / frequency ≤ trained_length := by
    rw [div_le_iff₀ frequency_is_positive]
    linarith
  intro position label label_in_band
  obtain ⟨other_position, is_near, hits_the_label⟩ :=
    sine_covers_its_band_within_half_a_wave 1 0 frequency_is_positive
      position label (by simpa [GET_SINE_BAND] using label_in_band)
  exact ⟨other_position, is_near.trans half_wave_fits,
    by simpa using hits_the_label⟩

end Clocks

/-! ## B5: attention weights are an average of random waves -/

section RandomWaves

open MeasureTheory ProbabilityTheory NNReal

variable {Examples Space : Type*} [Fintype Examples] [NormedAddCommGroup Space]
  [InnerProductSpace ℝ Space]

/-- **Attention as random waves, one wave of the distance.** The keys all
have the same length, the query has any length, the temperature is positive.
The attention weight of a key is the average of `cos (frequency * distance)`
over frequencies from the bell curve of variance `1 / temperature`, divided by
the sum of that average over all the keys. `distance` is the distance from the
query to the key.

This is the sine and cosine construction. It is not the positive random
features that the Performer uses. -/
theorem attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total
    {query : Space}
    {keys : Examples → Space}
    {key_length : ℝ}
    (keys_have_same_length : ∀ key, ‖keys key‖ = key_length)
    {temperature : ℝ}
    (temperature_is_positive : 0 < temperature)
    (chosen_key : Examples) :
    let attention_weights :=
      APPLY_SOFTMAX fun key => inner ℝ query (keys key) / temperature
    let bell_curve   :=
      gaussianReal 0 (1 / temperature).toNNReal  -- variance is 1 / temperature
    let wave_average := fun key =>
      ∫ frequency, Real.cos (frequency * ‖query - keys key‖) ∂bell_curve
    let total        := ∑ key, wave_average key
    let weight_of_chosen := attention_weights chosen_key
    let share_of_chosen  := wave_average chosen_key / total
    weight_of_chosen = share_of_chosen := by
  unfold_named_pieces
  -- Each average is the bump of the distance (the project's random Fourier
  -- theorem, with the other input at zero).
  have wave_average_is_the_bump : ∀ key : Examples,
      ∫ frequency, Real.cos (frequency * ‖query - keys key‖)
          ∂(gaussianReal 0 (1 / temperature).toNNReal)
        = Real.exp (-‖query - keys key‖ ^ 2 / (2 * temperature)) := by
    intro key
    have bump := random_fourier_kernel_is_the_bump_kernel
      (1 / temperature).toNNReal ‖query - keys key‖ 0
    simp only [fourier_kernel_is_cosine_of_the_gap, sub_zero] at bump
    rw [bump, Real.coe_toNNReal _ (by positivity)]
    congr 1
    field_simp
  -- The weights are the softmax of minus half the squared distance over
  -- the temperature.
  have weights_are_the_softmax_of_distance :
      APPLY_SOFTMAX (fun key => inner ℝ query (keys key) / temperature)
        = APPLY_SOFTMAX
          fun key => -‖query - keys key‖ ^ 2 / (2 * temperature) :=
    softmax_of_overlap_equals_softmax_of_distance keys_have_same_length
      temperature
  rw [weights_are_the_softmax_of_distance]
  simp only [wave_average_is_the_bump, APPLY_SOFTMAX]

/-- The average of `cos (frequency vector . direction)` over the standard bell
curve of a space is `exp (-|direction|² / 2)`: the real part of the
characteristic function of the bell curve. -/
theorem average_cosine_of_a_random_direction_is_a_bump
    [FiniteDimensional ℝ Space] [MeasurableSpace Space] [BorelSpace Space]
    (direction : Space) :
    let bell_curve     := stdGaussian Space
    let average_cosine :=
      ∫ frequency, Real.cos (inner ℝ frequency direction) ∂bell_curve
    let bump           := Real.exp (-‖direction‖ ^ 2 / 2)
    average_cosine = bump := by
  unfold_named_pieces
  -- The wave `exp (i * angle)` has size one, so it is integrable.
  have integrable_wave :
      Integrable
        (fun frequency : Space =>
          Complex.exp (↑(inner ℝ frequency direction) * Complex.I))
        (stdGaussian Space) := by
    refine (integrable_const (1 : ℝ)).mono' ?_
      (ae_of_all _ fun frequency => ?_)
    · exact (by fun_prop : Continuous fun frequency : Space =>
        Complex.exp (((inner ℝ frequency direction : ℝ) : ℂ)
          * Complex.I)).aestronglyMeasurable
    · rw [Complex.norm_exp_ofReal_mul_I]
  have real_part_integral :
      ∫ frequency, RCLike.re
          (Complex.exp (↑(inner ℝ frequency direction) * Complex.I))
          ∂(stdGaussian Space)
        = RCLike.re (∫ frequency,
          Complex.exp (↑(inner ℝ frequency direction) * Complex.I)
          ∂(stdGaussian Space)) := integral_re integrable_wave
  have real_part_is_cos : ∀ frequency : Space,
      RCLike.re
          (Complex.exp (↑(inner ℝ frequency direction) * Complex.I))
        = Real.cos (inner ℝ frequency direction) :=
    fun frequency => Complex.exp_ofReal_mul_I_re _
  simp only [real_part_is_cos] at real_part_integral
  have characteristic_function :
      ∫ frequency,
          Complex.exp (↑(inner ℝ frequency direction) * Complex.I)
          ∂(stdGaussian Space)
        = Complex.exp (((-‖direction‖ ^ 2 / 2 : ℝ) : ℂ)) := by
    have := charFun_stdGaussian (E := Space) direction
    rw [charFun_apply] at this
    rw [this]
    push_cast
    rfl
  rw [real_part_integral, characteristic_function]
  exact Complex.exp_ofReal_re _

/-- **Attention as random waves, a wave of the query times a wave of the
key.** The same, with the frequency a random vector: `scale` times a draw from
the standard bell curve of the space, where `scale² = 1 / temperature`. The
wave of a point `x` is the pair `(cos (frequency . x), sin (frequency . x))`.
The attention weight of a key is the average, over frequencies, of the dot
product of the pair of the query with the pair of the key, divided by the sum
of that average over all the keys.

This is the sine and cosine construction. It is not the positive random
features that the Performer uses. -/
theorem attention_weight_is_the_average_of_random_query_and_key_waves_over_their_total
    [FiniteDimensional ℝ Space] [MeasurableSpace Space] [BorelSpace Space]
    {query : Space}
    {keys : Examples → Space}
    {key_length : ℝ}
    (keys_have_same_length : ∀ key, ‖keys key‖ = key_length)
    {temperature : ℝ}
    (temperature_is_positive : 0 < temperature)
    (chosen_key : Examples) :
    let attention_weights :=
      APPLY_SOFTMAX fun key => inner ℝ query (keys key) / temperature
    let bell_curve   := stdGaussian Space
    let scale        := Real.sqrt (1 / temperature)
    let angle        := fun frequency (point : Space) =>
      scale * inner ℝ frequency point  -- the frequency vector is `scale • frequency`
    let wave_average := fun key =>
      ∫ frequency,
        (Real.cos (angle frequency query)
            * Real.cos (angle frequency (keys key))
          + Real.sin (angle frequency query)
            * Real.sin (angle frequency (keys key))) ∂bell_curve
    let total        := ∑ key, wave_average key
    let weight_of_chosen := attention_weights chosen_key
    let share_of_chosen  := wave_average chosen_key / total
    weight_of_chosen = share_of_chosen := by
  unfold_named_pieces
  -- The dot product of the two pairs is the cosine of the difference of the
  -- angles, which is the angle of the difference of the points.
  have wave_average_is_the_bump : ∀ key : Examples,
      ∫ frequency,
          (Real.cos (Real.sqrt (1 / temperature) * inner ℝ frequency query)
            * Real.cos (Real.sqrt (1 / temperature)
              * inner ℝ frequency (keys key))
            + Real.sin (Real.sqrt (1 / temperature)
              * inner ℝ frequency query)
              * Real.sin (Real.sqrt (1 / temperature)
                * inner ℝ frequency (keys key))) ∂(stdGaussian Space)
        = Real.exp (-‖query - keys key‖ ^ 2 / (2 * temperature)) := by
    intro key
    have scale_squared : Real.sqrt (1 / temperature) ^ 2 = 1 / temperature :=
      Real.sq_sqrt (by positivity)
    have integrand_is_one_cosine : ∀ frequency : Space,
        Real.cos (Real.sqrt (1 / temperature) * inner ℝ frequency query)
            * Real.cos (Real.sqrt (1 / temperature)
              * inner ℝ frequency (keys key))
          + Real.sin (Real.sqrt (1 / temperature) * inner ℝ frequency query)
            * Real.sin (Real.sqrt (1 / temperature)
              * inner ℝ frequency (keys key))
          = Real.cos (inner ℝ frequency
              (Real.sqrt (1 / temperature) • (query - keys key))) := by
      intro frequency
      rw [← Real.cos_sub, inner_smul_right, inner_sub_right]
      congr 1
      ring
    simp only [integrand_is_one_cosine]
    rw [average_cosine_of_a_random_direction_is_a_bump, norm_smul,
      mul_pow, Real.norm_of_nonneg (Real.sqrt_nonneg _), scale_squared]
    congr 1
    field_simp
  have weights_are_the_softmax_of_distance :
      APPLY_SOFTMAX (fun key => inner ℝ query (keys key) / temperature)
        = APPLY_SOFTMAX
          fun key => -‖query - keys key‖ ^ 2 / (2 * temperature) :=
    softmax_of_overlap_equals_softmax_of_distance keys_have_same_length
      temperature
  rw [weights_are_the_softmax_of_distance]
  simp only [wave_average_is_the_bump, APPLY_SOFTMAX]

end RandomWaves

end SquigglyLine
