/-
The sine with a random phase is an instance of the theorem for any function.

In plain English. The theorem for any function (`squiggly_line_theorem_general`)
asks three things of a random model: every draw reaches every label of the
range within one distance, no draw is steeper than one limit, and the output
has the same distribution at every input. The sine with a random phase has all
three, and each was already proved for the theorem for sines:

* every draw passes through every value of its band within half a wave
  (`random_phase_sine_covers_its_band_within_half_a_wave`);
* its slope is at most the amplitude times the frequency
  (`sine_slope_is_at_most_amplitude_times_frequency`);
* a uniformly random phase makes the output at every input the same random
  number, the profile at a uniform phase
  (`marginal_of_random_phase_wave_is_profile_at_uniform_phase`).

So the sine meets the three conditions
(`the_random_phase_sine_meets_the_conditions_of_the_theorem`). Squeezing the
sine sideways by a factor multiplies its frequency by that factor
(`squeezing_a_random_phase_sine_multiplies_its_frequency`), so the squeeze
factor of the general theorem is the frequency of the theorem for sines, and
the four claims for sines are the four claims of the general theorem read for
this model.
-/
import «the-squiggly-line-theorem».«the-sine».SineCloser
import «the-squiggly-line-theorem».«any-function».Instances

namespace SquigglyLine

open Real

/-- **The sine with a random phase meets the three conditions of the theorem
for any function**, with reach half a wave, slope limit the amplitude times
the frequency, and the band of the sine as the range of the labels. -/
theorem the_random_phase_sine_meets_the_conditions_of_the_theorem
    (amplitude : ℝ)
    {frequency : ℝ}
    (frequency_pos : 0 < frequency) :
    let random_sine := MAKE_RANDOM_PHASE_SINE amplitude frequency
    let half_wave := π / frequency                                  -- a full wave is 2 * π / frequency wide
    let slope_limit : SlopeLimit := ‖amplitude‖₊ * ‖frequency‖₊     -- the steepest a sine of this size climbs
    let band := GET_SINE_BAND amplitude                             -- the labels the sine can take
    MEETS_THE_CONDITIONS_OF_THE_THEOREM random_sine half_wave slope_limit band := by
  intro random_sine half_wave slope_limit band
  refine ⟨?_, ?_, ?_⟩
  · -- Every draw covers its band within half a wave.
    intro phase
    exact random_phase_sine_covers_its_band_within_half_a_wave amplitude
      frequency_pos phase
  · -- No draw is steeper than amplitude times frequency.
    intro phase
    obtain ⟨real_phase, rfl⟩ :
        ∃ real_phase : ℝ, (real_phase : AddCircle (2 * π)) = phase :=
      QuotientAddGroup.mk_surjective phase
    have as_the_usual_sine :=
      random_phase_sine_is_the_usual_sine amplitude frequency real_phase
    simp only at as_the_usual_sine
    simp only [random_sine]
    rw [as_the_usual_sine]
    exact sine_slope_is_at_most_amplitude_times_frequency amplitude frequency
      real_phase
  · -- The output has the same distribution at every input.
    intro input other_input
    show (MAKE_RANDOM_PHASE_WAVE _ _ frequency).marginal input
      = (MAKE_RANDOM_PHASE_WAVE _ _ frequency).marginal other_input
    rw [marginal_of_random_phase_wave_is_profile_at_uniform_phase,
      marginal_of_random_phase_wave_is_profile_at_uniform_phase]

/-- **Squeezing a sine multiplies its frequency.** A draw of the random-phase
sine, squeezed sideways by `squeeze_factor`, is the draw with the same phase of
the sine whose frequency is `frequency * squeeze_factor`. So the squeeze factor
of the theorem for any function is the frequency of the theorem for sines. -/
theorem squeezing_a_random_phase_sine_multiplies_its_frequency
    (amplitude frequency squeeze_factor : ℝ)
    (phase : Angle) :
    let squeezed_sine :=
      ((MAKE_RANDOM_PHASE_SINE amplitude frequency).compress squeeze_factor).eval phase
    let faster_sine :=
      (MAKE_RANDOM_PHASE_SINE amplitude (frequency * squeeze_factor)).eval phase
    squeezed_sine = faster_sine := by
  intro squeezed_sine faster_sine
  funext input
  show amplitude * Angle.sin ((↑(frequency * (squeeze_factor • input)) : Angle) + phase)
    = amplitude * Angle.sin ((↑(frequency * squeeze_factor * input) : Angle) + phase)
  rw [smul_eq_mul, mul_assoc]

end SquigglyLine
