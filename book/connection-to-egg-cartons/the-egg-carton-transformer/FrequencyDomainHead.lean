/-
Q, K and V in the frequency domain.

A head of the egg carton transformer stores, for each channel, a frequency, an
amplitude and a phase on the query side and on the key side. When the values
are also written as waves over the position, the product `Q K V` (without the
softmax) can be done on those numbers alone: a channel hears the wave of `V`
at its key frequency and answers with a wave at its query frequency.

A context has `length` positions `0, 1, ..., length - 1`. A **grid wave** has
frequency `2 π waves / length` for a whole number `waves`: it fits the context
a whole number of times.

The plain English is in `book/connection-to-egg-cartons/the-egg-carton-transformer/README.md`, section
"Stored as waves".

* `frequency_and_its_alias_agree_on_whole_numbers`
* `grid_wave_adds_to_zero_over_the_context`
* `different_grid_waves_multiply_and_add_to_zero`
* `same_grid_waves_multiply_and_add_to_half_the_length`
* `channel_that_hears_its_frequency_answers_at_its_query_frequency`
* `channel_that_hears_another_frequency_answers_nothing`
* `head_that_reads_the_gap_keeps_each_wave`
* `gap_round_a_padded_circle_is_the_gap_on_the_line`
* `head_on_a_line_is_two_sums_round_the_circle_divided`
* `a_score_with_a_query_term_and_a_key_term_is_still_two_sums_round_the_circle_divided`
-/
import «connection-to-egg-cartons».«the-egg-carton».EggCartonTransformer
import Mathlib.Data.ZMod.ValMinAbs

namespace SquigglyLine

open Real Finset

/-- **A frequency and its alias agree on whole numbers.** On whole-number
positions the frequency `frequency + 2 π` gives the same numbers as
`frequency`. So a table of scores cannot tell the two apart. -/
theorem frequency_and_its_alias_agree_on_whole_numbers
    (frequency phase : ℝ) (position : ℤ) :
    sin ((frequency + 2 * π) * position + phase)
      = sin (frequency * position + phase) := by
  have angle_split :
      (frequency + 2 * π) * position + phase
        = (frequency * position + phase) + position * (2 * π) := by ring
  rw [angle_split]
  exact Real.sin_add_int_mul_two_pi _ _

/-- **A grid wave adds to zero over the context.** A wave that fits the
context a whole number of times, and is not constant on it, has as much above
zero as below. -/
theorem grid_wave_adds_to_zero_over_the_context
    {length : ℕ} (length_pos : 0 < length) (waves : ℤ)
    (wave_is_not_constant : ¬ (length : ℤ) ∣ waves) (phase : ℝ) :
    ∑ position ∈ range length,
        cos (2 * π * waves / length * position + phase) = 0 := by
  have length_ne_zero : (length : ℂ) ≠ 0 := by exact_mod_cast length_pos.ne'
  set turn : ℂ := Complex.exp (2 * π * Complex.I * waves / length) with turn_def
  have full_circle : turn ^ length = 1 := by
    rw [turn_def, ← Complex.exp_nat_mul]
    have : (length : ℂ) * (2 * π * Complex.I * waves / length)
        = waves * (2 * π * Complex.I) := by
      field_simp
    rw [this]
    exact Complex.exp_int_mul_two_pi_mul_I waves
  have turn_ne_one : turn ≠ 1 := by
    intro turn_is_one
    rw [turn_def, Complex.exp_eq_one_iff] at turn_is_one
    obtain ⟨multiple, is_multiple⟩ := turn_is_one
    apply wave_is_not_constant
    refine ⟨multiple, ?_⟩
    have two_pi_I_ne_zero : (2 * π * Complex.I : ℂ) ≠ 0 := by
      simp [Real.pi_ne_zero]
    field_simp at is_multiple
    have : (waves : ℂ) = ((length * multiple : ℤ) : ℂ) := by
      rw [is_multiple]; push_cast; ring
    exact_mod_cast this
  have turns_add_to_zero : ∑ position ∈ range length, turn ^ position = 0 := by
    have := geom_sum_mul turn length
    rw [full_circle, sub_self] at this
    exact (mul_eq_zero.mp this).resolve_right (sub_ne_zero.mpr turn_ne_one)
  have each_term_is_a_real_part : ∀ position : ℕ,
      cos (2 * π * waves / length * position + phase)
        = (Complex.exp (phase * Complex.I) * turn ^ position).re := by
    intro position
    rw [turn_def, ← Complex.exp_nat_mul, ← Complex.exp_add]
    have : (phase * Complex.I
          + (position : ℂ) * (2 * π * Complex.I * waves / length))
        = ((2 * π * waves / length * position + phase : ℝ) : ℂ) * Complex.I := by
      push_cast; ring
    rw [this, Complex.exp_ofReal_mul_I_re]
  calc ∑ position ∈ range length,
          cos (2 * π * waves / length * position + phase)
      = ∑ position ∈ range length,
          (Complex.exp (phase * Complex.I) * turn ^ position).re :=
        sum_congr rfl fun position _ => each_term_is_a_real_part position
    _ = (Complex.exp (phase * Complex.I)
          * ∑ position ∈ range length, turn ^ position).re := by
        rw [mul_sum, Complex.re_sum]
    _ = 0 := by rw [turns_add_to_zero, mul_zero, Complex.zero_re]

/-- The product of two sines, as a difference of two cosines. -/
private theorem product_of_sines (first second : ℝ) :
    sin first * sin second
      = (cos (first - second) - cos (first + second)) / 2 := by
  rw [cos_sub, cos_add]; ring

/-- **Different grid waves multiply and add to zero.** Two waves of different
grid frequencies, multiplied position by position and added over the context,
give zero, whatever their phases. -/
theorem different_grid_waves_multiply_and_add_to_zero
    {length waves other_waves : ℕ}
    (waves_pos : 0 < waves) (other_waves_pos : 0 < other_waves)
    (both_fit : waves + other_waves < length)
    (frequencies_differ : waves ≠ other_waves) (phase other_phase : ℝ) :
    ∑ position ∈ range length,
        sin (2 * π * waves / length * position + phase)
          * sin (2 * π * other_waves / length * position + other_phase)
      = 0 := by
  have length_pos : 0 < length := by omega
  have difference_is_a_grid_wave :
      ∑ position ∈ range length,
          cos (2 * π * ((waves : ℤ) - other_waves : ℤ) / length * position
            + (phase - other_phase)) = 0 := by
    apply grid_wave_adds_to_zero_over_the_context length_pos
    intro divides
    rcases lt_or_gt_of_ne frequencies_differ with smaller | larger
    · have : (length : ℤ) ∣ ((other_waves : ℤ) - waves) := by
        have := dvd_neg.mpr divides
        simpa using this
      have := Int.le_of_dvd (by omega) this
      omega
    · have := Int.le_of_dvd (by omega) divides
      omega
  have sum_is_a_grid_wave :
      ∑ position ∈ range length,
          cos (2 * π * ((waves : ℤ) + other_waves : ℤ) / length * position
            + (phase + other_phase)) = 0 := by
    apply grid_wave_adds_to_zero_over_the_context length_pos
    intro divides
    have := Int.le_of_dvd (by omega) divides
    omega
  have each_product : ∀ position : ℕ,
      sin (2 * π * waves / length * position + phase)
          * sin (2 * π * other_waves / length * position + other_phase)
        = (cos (2 * π * ((waves : ℤ) - other_waves : ℤ) / length * position
              + (phase - other_phase))
            - cos (2 * π * ((waves : ℤ) + other_waves : ℤ) / length * position
              + (phase + other_phase))) / 2 := by
    intro position
    rw [product_of_sines]
    congr 2 <;> congr 1 <;> push_cast <;> ring
  rw [sum_congr rfl fun position _ => each_product position, ← sum_div,
    sum_sub_distrib, difference_is_a_grid_wave, sum_is_a_grid_wave]
  simp

/-- **The same grid wave twice multiplies and adds to half the length.** Two
waves of one grid frequency, multiplied and added over the context, give half
the length times the cosine of the difference of their phases. -/
theorem same_grid_waves_multiply_and_add_to_half_the_length
    {length waves : ℕ} (waves_pos : 0 < waves)
    (wave_fits : 2 * waves < length) (phase other_phase : ℝ) :
    ∑ position ∈ range length,
        sin (2 * π * waves / length * position + phase)
          * sin (2 * π * waves / length * position + other_phase)
      = length / 2 * cos (phase - other_phase) := by
  have length_pos : 0 < length := by omega
  have sum_is_a_grid_wave :
      ∑ position ∈ range length,
          cos (2 * π * ((waves : ℤ) + waves : ℤ) / length * position
            + (phase + other_phase)) = 0 := by
    apply grid_wave_adds_to_zero_over_the_context length_pos
    intro divides
    have := Int.le_of_dvd (by omega) divides
    omega
  have each_product : ∀ position : ℕ,
      sin (2 * π * waves / length * position + phase)
          * sin (2 * π * waves / length * position + other_phase)
        = (cos (phase - other_phase)
            - cos (2 * π * ((waves : ℤ) + waves : ℤ) / length * position
              + (phase + other_phase))) / 2 := by
    intro position
    rw [product_of_sines]
    congr 2 <;> congr 1 <;> push_cast <;> ring
  rw [sum_congr rfl fun position _ => each_product position, ← sum_div,
    sum_sub_distrib, sum_is_a_grid_wave, sum_const, card_range]
  simp
  ring

/-- **A channel that hears its frequency answers at its query frequency.**
One channel, without the softmax. Its key wave and the wave of the values have
the same grid frequency. Then the output at the query position is one wave at
the channel's query frequency, and its amplitude is the product of the three
amplitudes, times half the length, times the cosine of the phase difference
between the key and the values.
Python: `(Q @ K.T) @ V` for one channel and one wave of `V`. -/
theorem channel_that_hears_its_frequency_answers_at_its_query_frequency
    {length waves : ℕ} (waves_pos : 0 < waves) (wave_fits : 2 * waves < length)
    (query_amplitude key_amplitude value_amplitude : ℝ)
    (query_frequency query_phase key_phase value_phase query_position : ℝ) :
    let Q := query_amplitude * sin (query_frequency * query_position + query_phase)
    let K := fun key_position : ℕ =>
      key_amplitude * sin (2 * π * waves / length * key_position + key_phase)
    let V := fun key_position : ℕ =>
      value_amplitude * sin (2 * π * waves / length * key_position + value_phase)
    let answer_amplitude :=
      query_amplitude * key_amplitude * value_amplitude
        * (length / 2 * cos (key_phase - value_phase))
    ∑ key_position ∈ range length, Q * K key_position * V key_position
      = answer_amplitude * sin (query_frequency * query_position + query_phase) := by
  intro Q K V answer_amplitude
  have key_meets_values :=
    same_grid_waves_multiply_and_add_to_half_the_length waves_pos wave_fits
      key_phase value_phase
  calc ∑ key_position ∈ range length, Q * K key_position * V key_position
      = query_amplitude * sin (query_frequency * query_position + query_phase)
          * key_amplitude * value_amplitude
          * ∑ key_position ∈ range length,
              sin (2 * π * waves / length * key_position + key_phase)
                * sin (2 * π * waves / length * key_position + value_phase) := by
        rw [mul_sum]
        exact sum_congr rfl fun key_position _ => by simp only [Q, K, V]; ring
    _ = answer_amplitude
          * sin (query_frequency * query_position + query_phase) := by
        rw [key_meets_values]; simp only [answer_amplitude]; ring

/-- **A channel that hears another frequency answers nothing.** If the wave of
the values has a different grid frequency from the channel's key wave, the
channel's output is zero at every query position. -/
theorem channel_that_hears_another_frequency_answers_nothing
    {length waves value_waves : ℕ}
    (waves_pos : 0 < waves) (value_waves_pos : 0 < value_waves)
    (both_fit : waves + value_waves < length)
    (frequencies_differ : waves ≠ value_waves)
    (query_reading key_amplitude value_amplitude key_phase value_phase : ℝ) :
    ∑ key_position ∈ range length,
        query_reading
          * (key_amplitude
              * sin (2 * π * waves / length * key_position + key_phase))
          * (value_amplitude
              * sin (2 * π * value_waves / length * key_position + value_phase))
      = 0 := by
  have key_misses_values :=
    different_grid_waves_multiply_and_add_to_zero waves_pos value_waves_pos
      both_fit frequencies_differ key_phase value_phase
  calc ∑ key_position ∈ range length,
          query_reading
            * (key_amplitude
                * sin (2 * π * waves / length * key_position + key_phase))
            * (value_amplitude
                * sin (2 * π * value_waves / length * key_position + value_phase))
      = query_reading * key_amplitude * value_amplitude
          * ∑ key_position ∈ range length,
              sin (2 * π * waves / length * key_position + key_phase)
                * sin (2 * π * value_waves / length * key_position
                    + value_phase) := by
        rw [mul_sum]
        exact sum_congr rfl fun key_position _ => by ring
    _ = 0 := by rw [key_misses_values, mul_zero]

/-- **A head that reads the gap keeps each wave.** Positions go round a circle
of `length` places. The weights of the head depend only on the gap between the
query and the key (as with rotary positions, softmax included). Then a wave in
the values comes out as the same wave, multiplied by one number, the `gain`.
A wave on the circle is written as a function `wave` with
`wave (a + b) = wave a * wave b`.
Python: `weights @ wave == gain * wave` for a circulant `weights`. -/
theorem head_that_reads_the_gap_keeps_each_wave
    {length : ℕ} [NeZero length]
    (weight_of_gap : ZMod length → ℂ)
    (wave : ZMod length → ℂ)
    (wave_turns_sums_into_products : ∀ first second,
      wave (first + second) = wave first * wave second)
    (query_position : ZMod length) :
    let gain := ∑ gap, weight_of_gap gap * wave (-gap)
    ∑ key_position, weight_of_gap (query_position - key_position)
        * wave key_position
      = gain * wave query_position := by
  intro gain
  have by_gap :
      ∑ key_position, weight_of_gap (query_position - key_position)
          * wave key_position
        = ∑ gap, weight_of_gap gap * wave (query_position - gap) :=
    Fintype.sum_equiv (Equiv.subLeft query_position) _ _ fun key_position => by
      simp [Equiv.subLeft]
  rw [by_gap]
  simp only [gain, sum_mul]
  refine sum_congr rfl fun gap _ => ?_
  rw [sub_eq_add_neg, add_comm, wave_turns_sums_into_products]
  ring

/-! ## A context with ends, put on a padded circle -/

/-- **On a padded circle the gap is the gap on the line.** Put a context of
`length` tokens on a circle of at least twice as many places. Then the gap
between two tokens, measured the short way round the circle, is their gap on
the line. So going round the circle never joins the last token to the
first. -/
theorem gap_round_a_padded_circle_is_the_gap_on_the_line
    {length circle : ℕ} [NeZero circle]
    (circle_is_padded : 2 * length ≤ circle)
    {query_position key_position : ℕ}
    (query_is_a_token : query_position < length)
    (key_is_a_token : key_position < length) :
    ZMod.valMinAbs ((query_position : ZMod circle) - (key_position : ZMod circle))
      = (query_position : ℤ) - key_position := by
  rw [ZMod.valMinAbs_spec]
  refine ⟨by push_cast; ring, ?_, ?_⟩ <;> omega

/-- **A head on a line is two sums round the circle, divided.** The tokens are
the places of the circle where `is_a_token` holds; the rest are blanks. The
weight of a key is `kernel` of the gap (the exponential of the score; zero
for a gap the head may not look at, as with a causal mask). Then the softmax
average over the tokens equals one sum over the whole circle of
`kernel × mask × V`, divided by another of `kernel × mask`. Each of the two is
a sum that the Fourier transform does.
Python: `(conv(kernel, mask * V) / conv(kernel, mask))`. -/
theorem head_on_a_line_is_two_sums_round_the_circle_divided
    {circle : ℕ} [NeZero circle]
    (tokens : Finset (ZMod circle))
    (kernel V : ZMod circle → ℝ)
    (query_position : ZMod circle) :
    let mask := fun place : ZMod circle => if place ∈ tokens then (1 : ℝ) else 0
    let weight := fun key_position : ZMod circle =>
      kernel (query_position - key_position)
        / ∑ other_key ∈ tokens, kernel (query_position - other_key)
    ∑ key_position ∈ tokens, weight key_position * V key_position
      = (∑ place, kernel (query_position - place) * (mask place * V place))
          / (∑ place, kernel (query_position - place) * mask place) := by
  intro mask weight
  have top_is_a_sum_over_tokens :
      ∑ place, kernel (query_position - place) * (mask place * V place)
        = ∑ key_position ∈ tokens,
            kernel (query_position - key_position) * V key_position := by
    rw [← Finset.sum_subset (Finset.subset_univ tokens)]
    · exact sum_congr rfl fun place is_token => by simp [mask, is_token]
    · intro place _ is_blank
      simp [mask, is_blank]
  have bottom_is_a_sum_over_tokens :
      ∑ place, kernel (query_position - place) * mask place
        = ∑ key_position ∈ tokens, kernel (query_position - key_position) := by
    rw [← Finset.sum_subset (Finset.subset_univ tokens)]
    · exact sum_congr rfl fun place is_token => by simp [mask, is_token]
    · intro place _ is_blank
      simp [mask, is_blank]
  rw [top_is_a_sum_over_tokens, bottom_is_a_sum_over_tokens, sum_div]
  exact sum_congr rfl fun key_position _ => by simp only [weight]; ring

/-- **A score with a query term and a key term is still two sums round the
circle.** The score of a key is a number for the query, plus a number for the
key, plus a part that reads the gap. The number for the query cancels in the
softmax; the number for the key goes with the value, into the mask. So such a
head needs no `n × n` table either, although its score does not read the gap
alone.
Python: `conv(exp(gap_score), mask * exp(key_score) * V) / conv(exp(gap_score), mask * exp(key_score))`. -/
theorem a_score_with_a_query_term_and_a_key_term_is_still_two_sums_round_the_circle_divided
    {circle : ℕ} [NeZero circle]
    (tokens : Finset (ZMod circle))
    (gap_score key_score V : ZMod circle → ℝ)
    (query_score : ℝ)
    (query_position : ZMod circle) :
    let score := fun key_position : ZMod circle =>
      query_score + key_score key_position + gap_score (query_position - key_position)
    let weight := fun key_position : ZMod circle =>
      exp (score key_position) / ∑ other_key ∈ tokens, exp (score other_key)
    let key_mask := fun place : ZMod circle =>
      if place ∈ tokens then exp (key_score place) else 0
    ∑ key_position ∈ tokens, weight key_position * V key_position
      = (∑ place, exp (gap_score (query_position - place)) * (key_mask place * V place))
          / (∑ place, exp (gap_score (query_position - place)) * key_mask place) := by
  intro score weight key_mask
  have sum_over_tokens : ∀ values : ZMod circle → ℝ,
      ∑ place, exp (gap_score (query_position - place)) * (key_mask place * values place)
        = ∑ key_position ∈ tokens, exp (gap_score (query_position - key_position))
            * (exp (key_score key_position) * values key_position) := by
    intro values
    rw [← Finset.sum_subset (Finset.subset_univ tokens)]
    · exact sum_congr rfl fun place is_token => by simp [key_mask, is_token]
    · intro place _ is_blank
      simp [key_mask, is_blank]
  have exp_score : ∀ key_position, exp (score key_position)
      = exp query_score * (exp (gap_score (query_position - key_position))
          * exp (key_score key_position)) := by
    intro key_position
    simp only [score, exp_add]
    ring
  have top := sum_over_tokens V
  have bottom := sum_over_tokens fun _ => 1
  simp only [mul_one] at bottom
  rw [top, bottom, sum_div]
  refine sum_congr rfl fun key_position _ => ?_
  simp only [weight, exp_score, ← mul_sum]
  rw [div_mul_eq_mul_div, mul_assoc, mul_div_mul_left _ _ (exp_ne_zero query_score), mul_assoc]

end SquigglyLine
