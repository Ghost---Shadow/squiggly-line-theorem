/-
The false vacuum picture: a wave in a landscape with two valleys.

The picture is a curve of energy with a ball in a shallow valley (the false
vacuum), a hump, and a deeper valley (the true vacuum). The quantum mechanics
under it is the stationary Schrödinger equation in one dimension. In units
where the mass and Planck's constant are 1 it reads

    -bend / 2 + potential × wave = energy × wave,

where `bend` is the second derivative of the wave. This file proves what the
wave does where the potential is flat: on the floor of a valley and on a flat
hump. A landscape made of flat pieces (a square well, a square hump, a deeper
square well) is the textbook model of the picture.

The plain English of the proofs.

* **On the floor of a valley the wave is a sine**
  (`in_a_flat_valley_the_wave_is_a_sine`). Take
  `amplitude × sin(frequency × x + phase)` with
  `frequency = √(2 × (energy − floor))`. Differentiate twice: the bend is
  `−frequency²` times the wave. Put that in the equation and
  `frequency² / 2 + floor = energy`.
* **A deeper valley makes a squigglier wave**
  (`a_deeper_valley_makes_a_squigglier_wave`). The frequency is the square root
  of twice the height of the energy above the floor, and a square root grows
  with what is under it. So at the same energy the wave has a higher frequency
  in the true vacuum than in the false one.
* **The steepest slope is amplitude times frequency**
  (`the_steepest_slope_of_the_wave_is_amplitude_times_frequency`). The slope is
  `amplitude × frequency × cos`. Its square plus `frequency²` times the squared
  wave is the constant `(amplitude × frequency)²`, because `cos² + sin² = 1`.
* **The wave in a valley obeys the squiggly line theorem**
  (`the_wave_in_a_flat_valley_obeys_the_squiggly_line_theorem`). It is a sine,
  so the theorem for sines applies as it stands, with the frequency read off
  the energy.
* **Under a flat hump the wave does not squiggle**
  (`under_a_flat_hump_the_wave_is_two_exponentials`,
  `under_a_flat_hump_the_wave_crosses_zero_at_most_once`). Where the energy is
  below the potential, a growing and a decaying exponential with the rate
  `√(2 × (top − energy))` solve the equation. If such a wave is zero at two
  different places, multiply each equation by its growing exponential: the two
  say `growing_part × e^(2 × rate × place) = −decaying_part` for two different
  places, and the exponential takes different values there, so both parts are
  zero. A wave that is not zero everywhere crosses zero at most once.
* **What gets through a hump**
  (`through_a_flat_hump_the_wave_shrinks_by_the_exponential_of_rate_times_width`,
  `a_taller_hump_has_a_faster_decay`). The decaying wave a width further on is
  `e^(−rate × width)` times what it was, and the rate grows with the height of
  the hump above the energy.
* **More trial waves never raise the lowest energy**
  (`more_trial_waves_never_raise_the_lowest_energy`). The lowest value over a
  larger family is at most the lowest value over a smaller one inside it. So
  the best energy against the number of trial waves has no hump: it cannot be
  a double descent curve.
* **The resting place of noisy descent is a wave**
  (`the_resting_place_of_noisy_descent_is_a_wave_at_zero_energy`). Take any
  loss with a slope and a curvature, and a temperature. The function
  `e^(−loss / (2 × temperature))` has the bend `wave_potential × wave`, with
  `wave_potential = slope² / (4 × temperature²) − curvature / (2 × temperature)`.
  That is the Schrödinger equation at energy zero in the potential
  `wave_potential / 2`. The proof is the chain rule twice. This is the known
  bridge from gradient descent with noise to a Schrödinger problem.
-/
import Mathlib.Tactic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Sqrt
import «reading-the-proofs».«reading-a-proof».Style
import «the-squiggly-line-theorem».«the-sine».SineCloser

namespace SquigglyLine

namespace FalseVacuum

/-- **The wave in a flat valley obeys the squiggly line theorem.** On the floor
of a valley the wave is a sine whose frequency is `√(2 * (energy - floor))`, so
the nearest distance from a data point in its band is pinned from both sides. -/
theorem the_wave_in_a_flat_valley_obeys_the_squiggly_line_theorem
    (amplitude energy floor : ℝ)
    (energy_is_above_the_floor : floor < energy)
    (phase : SinePhase amplitude (√(2 * (energy - floor))))
    (data_point : DataPoint ℝ)
    (label_in_band : IS_IN_SINE_BAND amplitude (GET_LABEL data_point)) :
    let frequency := √(2 * (energy - floor))                 -- how fast the wave squiggles on this floor
    let wave := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let vertical_error   := GET_VERTICAL_ERROR wave data_point
    let nearest_distance := GET_NEAREST_DISTANCE wave data_point
    let slope_bound      := √(1 + (amplitude * frequency) ^ 2)  -- Pythagoras: 1 across, the steepest slope up
    let lower_bound      := vertical_error / slope_bound
    let upper_bound      := PI / frequency                       -- half a wave
    lower_bound ≤ nearest_distance ∧ nearest_distance ≤ upper_bound := by
  have frequency_pos : 0 < √(2 * (energy - floor)) :=
    Real.sqrt_pos.mpr (by linarith)
  exact nearest_distance_of_sine_is_between_two_bounds amplitude frequency_pos
    phase data_point label_in_band

/-- **In a flat valley the wave is a sine.** Units: mass 1, Planck's constant 1.
The equation is `-bend / 2 + floor * wave = energy * wave`. -/
theorem in_a_flat_valley_the_wave_is_a_sine
    (amplitude phase energy floor : ℝ)
    (energy_is_above_the_floor : floor < energy)
    (position : ℝ) :
    let frequency := √(2 * (energy - floor))                 -- higher energy or a lower floor: more squiggles
    let angle := fun place : ℝ => frequency * place + phase
    let wave := fun place : ℝ => amplitude * Real.sin (angle place)
    let slope := fun place : ℝ => amplitude * frequency * Real.cos (angle place)
    let bend := -(frequency ^ 2) * wave position             -- the second derivative of the wave
    let wave_has_the_slope := HasDerivAt wave (slope position) position
    let slope_has_the_bend := HasDerivAt slope bend position
    let left_side := -bend / 2 + floor * wave position       -- kinetic plus potential part
    let the_equation_holds := left_side = energy * wave position
    wave_has_the_slope ∧ slope_has_the_bend ∧ the_equation_holds := by
  unfold_named_pieces
  have frequency_squared :
      √(2 * (energy - floor)) ^ 2 = 2 * (energy - floor) :=
    Real.sq_sqrt (by linarith)
  have the_angle_moves_at_the_frequency :
      HasDerivAt (fun place : ℝ => √(2 * (energy - floor)) * place + phase)
        (√(2 * (energy - floor))) position := by
    have step :=
      ((hasDerivAt_id position).const_mul
        (√(2 * (energy - floor)))).add_const phase
    simpa using step
  refine ⟨?_, ?_, ?_⟩
  · have step := (the_angle_moves_at_the_frequency.sin).const_mul amplitude
    convert step using 1
    ring
  · have step :=
      (the_angle_moves_at_the_frequency.cos).const_mul
        (amplitude * √(2 * (energy - floor)))
    convert step using 1
    ring
  · linear_combination
      (amplitude * Real.sin (√(2 * (energy - floor)) * position + phase) / 2)
        * frequency_squared

/-- **A deeper valley makes a squigglier wave.** At the same energy the
frequency over the lower floor is the higher one. -/
theorem a_deeper_valley_makes_a_squigglier_wave
    (energy false_floor true_floor : ℝ)
    (the_true_floor_is_lower : true_floor < false_floor)
    (energy_is_above_the_false_floor : false_floor < energy) :
    let frequency_in_the_false_valley := √(2 * (energy - false_floor))
    let frequency_in_the_true_valley := √(2 * (energy - true_floor))
    frequency_in_the_false_valley < frequency_in_the_true_valley := by
  unfold_named_pieces
  exact Real.sqrt_lt_sqrt (by linarith) (by linarith)

/-- **The steepest slope of the wave is amplitude times frequency.** The squared
slope plus `frequency²` times the squared wave is the same at every place. -/
theorem the_steepest_slope_of_the_wave_is_amplitude_times_frequency
    (amplitude frequency phase position : ℝ) :
    let angle := frequency * position + phase
    let wave := amplitude * Real.sin angle
    let slope := amplitude * frequency * Real.cos angle
    let steepest := amplitude * frequency                    -- the slope where the cosine is one
    let squares_add_up := slope ^ 2 + frequency ^ 2 * wave ^ 2 = steepest ^ 2
    let slope_is_at_most_steepest := |slope| ≤ |amplitude| * |frequency|
    squares_add_up ∧ slope_is_at_most_steepest := by
  unfold_named_pieces
  constructor
  · linear_combination
      (amplitude * frequency) ^ 2
        * Real.cos_sq_add_sin_sq (frequency * position + phase)
  · rw [abs_mul, abs_mul]
    have cos_is_at_most_one :=
      Real.abs_cos_le_one (frequency * position + phase)
    have size_is_not_negative : 0 ≤ |amplitude| * |frequency| := by positivity
    calc |amplitude| * |frequency| * |Real.cos (frequency * position + phase)|
        ≤ |amplitude| * |frequency| * 1 :=
          mul_le_mul_of_nonneg_left cos_is_at_most_one size_is_not_negative
      _ = |amplitude| * |frequency| := by ring

/-- **Under a flat hump the wave is two exponentials.** Where the energy is
below the top of the hump, a growing and a decaying exponential solve the
equation `-bend / 2 + top * wave = energy * wave`. -/
theorem under_a_flat_hump_the_wave_is_two_exponentials
    (growing_part decaying_part energy top : ℝ)
    (energy_is_below_the_top : energy < top)
    (position : ℝ) :
    let decay_rate := √(2 * (top - energy))                  -- a taller hump: a faster decay
    let wave := fun place : ℝ =>
      growing_part * Real.exp (decay_rate * place)
        + decaying_part * Real.exp (-(decay_rate * place))
    let slope := fun place : ℝ =>
      growing_part * decay_rate * Real.exp (decay_rate * place)
        - decaying_part * decay_rate * Real.exp (-(decay_rate * place))
    let bend := decay_rate ^ 2 * wave position               -- the same sign as the wave: it curves away from zero
    let wave_has_the_slope := HasDerivAt wave (slope position) position
    let slope_has_the_bend := HasDerivAt slope bend position
    let left_side := -bend / 2 + top * wave position         -- kinetic plus potential part
    let the_equation_holds := left_side = energy * wave position
    wave_has_the_slope ∧ slope_has_the_bend ∧ the_equation_holds := by
  unfold_named_pieces
  have decay_rate_squared :
      √(2 * (top - energy)) ^ 2 = 2 * (top - energy) :=
    Real.sq_sqrt (by linarith)
  have the_exponent_grows :
      HasDerivAt (fun place : ℝ => √(2 * (top - energy)) * place)
        (√(2 * (top - energy))) position := by
    have step := (hasDerivAt_id position).const_mul (√(2 * (top - energy)))
    simpa using step
  have the_exponent_falls :
      HasDerivAt (fun place : ℝ => -(√(2 * (top - energy)) * place))
        (-√(2 * (top - energy))) position :=
    the_exponent_grows.neg
  have growing := the_exponent_grows.exp
  have decaying := the_exponent_falls.exp
  refine ⟨?_, ?_, ?_⟩
  · have step :=
      (growing.const_mul growing_part).add (decaying.const_mul decaying_part)
    convert step using 1
    ring
  · have step :=
      (growing.const_mul (growing_part * √(2 * (top - energy)))).sub
        (decaying.const_mul (decaying_part * √(2 * (top - energy))))
    convert step using 1
    ring
  · linear_combination
      (-(growing_part * Real.exp (√(2 * (top - energy)) * position)
          + decaying_part * Real.exp (-(√(2 * (top - energy)) * position))) / 2)
        * decay_rate_squared

/-- **Under a flat hump the wave crosses zero at most once.** A wave made of a
growing and a decaying exponential that is zero at two different places is zero
everywhere. -/
theorem under_a_flat_hump_the_wave_crosses_zero_at_most_once
    (growing_part decaying_part decay_rate : ℝ)
    (decay_rate_pos : 0 < decay_rate)
    (first_zero second_zero : ℝ)
    (the_zeros_differ : first_zero ≠ second_zero)
    (wave_is_zero_at_the_first :
      growing_part * Real.exp (decay_rate * first_zero)
        + decaying_part * Real.exp (-(decay_rate * first_zero)) = 0)
    (wave_is_zero_at_the_second :
      growing_part * Real.exp (decay_rate * second_zero)
        + decaying_part * Real.exp (-(decay_rate * second_zero)) = 0) :
    let there_is_no_growing_part := growing_part = 0
    let there_is_no_decaying_part := decaying_part = 0
    there_is_no_growing_part ∧ there_is_no_decaying_part := by
  unfold_named_pieces
  -- multiply by the growing exponential: the decaying part stands alone
  have times_the_growing_exponential :
      ∀ place : ℝ,
        growing_part * Real.exp (decay_rate * place)
            + decaying_part * Real.exp (-(decay_rate * place)) = 0 →
          growing_part * Real.exp (2 * decay_rate * place)
            + decaying_part = 0 := by
    intro place wave_is_zero
    have the_two_cancel :
        Real.exp (-(decay_rate * place))
          * Real.exp (decay_rate * place) = 1 := by
      rw [← Real.exp_add]
      simp
    have the_square :
        Real.exp (decay_rate * place) * Real.exp (decay_rate * place)
          = Real.exp (2 * decay_rate * place) := by
      rw [← Real.exp_add]
      ring_nf
    linear_combination
      Real.exp (decay_rate * place) * wave_is_zero
        - growing_part * the_square - decaying_part * the_two_cancel
  have at_the_first :=
    times_the_growing_exponential first_zero wave_is_zero_at_the_first
  have at_the_second :=
    times_the_growing_exponential second_zero wave_is_zero_at_the_second
  have the_exponentials_differ :
      Real.exp (2 * decay_rate * first_zero)
        - Real.exp (2 * decay_rate * second_zero) ≠ 0 := by
    intro they_are_equal
    have same_exponent := Real.exp_injective (sub_eq_zero.mp they_are_equal)
    have twice_rate_is_not_zero : (2 * decay_rate) ≠ 0 := by positivity
    exact the_zeros_differ
      (mul_left_cancel₀ twice_rate_is_not_zero same_exponent)
  have growing_part_is_zero : growing_part = 0 := by
    have product_is_zero :
        growing_part
          * (Real.exp (2 * decay_rate * first_zero)
              - Real.exp (2 * decay_rate * second_zero))
          = 0 := by
      linear_combination at_the_first - at_the_second
    rcases mul_eq_zero.mp product_is_zero with is_zero | is_zero
    · exact is_zero
    · exact absurd is_zero the_exponentials_differ
  refine ⟨growing_part_is_zero, ?_⟩
  rw [growing_part_is_zero] at at_the_first
  linarith

/-- **Through a flat hump the wave shrinks by the exponential of rate times
width.** For the decaying wave. -/
theorem through_a_flat_hump_the_wave_shrinks_by_the_exponential_of_rate_times_width
    (decaying_part decay_rate position width : ℝ) :
    let fall := fun place : ℝ => Real.exp (-(decay_rate * place))
    let wave := fun place : ℝ => decaying_part * fall place
    let share_that_gets_through := fall width                -- smaller for a wider hump or a faster decay
    wave (position + width) = share_that_gets_through * wave position := by
  unfold_named_pieces
  have split :
      Real.exp (-(decay_rate * (position + width)))
        = Real.exp (-(decay_rate * width))
          * Real.exp (-(decay_rate * position)) := by
    rw [← Real.exp_add]
    ring_nf
  show decaying_part * Real.exp (-(decay_rate * (position + width)))
    = Real.exp (-(decay_rate * width))
      * (decaying_part * Real.exp (-(decay_rate * position)))
  rw [split]
  ring

/-- **A taller hump has a faster decay.** -/
theorem a_taller_hump_has_a_faster_decay
    (energy lower_top taller_top : ℝ)
    (energy_is_below_the_lower_top : energy < lower_top)
    (the_second_hump_is_taller : lower_top < taller_top) :
    let decay_rate_under_the_lower := √(2 * (lower_top - energy))
    let decay_rate_under_the_taller := √(2 * (taller_top - energy))
    decay_rate_under_the_lower < decay_rate_under_the_taller := by
  unfold_named_pieces
  exact Real.sqrt_lt_sqrt (by linarith) (by linarith)

/-- **More trial waves never raise the lowest energy.** The lowest value of the
energy over a larger family of trial waves is at most the lowest over a smaller
family inside it. -/
theorem more_trial_waves_never_raise_the_lowest_energy
    {TrialWave : Type*}
    (energy_of : Model TrialWave)
    (smaller_family larger_family : Set TrialWave)
    (the_smaller_is_inside_the_larger : smaller_family ⊆ larger_family)
    (the_smaller_is_not_empty : smaller_family.Nonempty)
    (the_energy_has_a_floor : BddBelow (energy_of '' larger_family)) :
    let lowest_energy_of_the_smaller := sInf (energy_of '' smaller_family)
    let lowest_energy_of_the_larger := sInf (energy_of '' larger_family)
    lowest_energy_of_the_larger ≤ lowest_energy_of_the_smaller := by
  unfold_named_pieces
  exact csInf_le_csInf the_energy_has_a_floor
    (the_smaller_is_not_empty.image energy_of)
    (Set.image_mono the_smaller_is_inside_the_larger)

/-- **The resting place of noisy descent is a wave at zero energy.** For any
loss and temperature, `exp (-loss / (2 * temperature))` has the bend
`wave_potential * wave`: the Schrödinger equation at energy zero in the
potential `wave_potential / 2`. -/
theorem the_resting_place_of_noisy_descent_is_a_wave_at_zero_energy
    (loss slope_of_loss : RealFunction)
    (curvature temperature position : ℝ)
    (temperature_pos : 0 < temperature)
    (the_loss_has_its_slope :
      ∀ place, HasDerivAt loss (slope_of_loss place) place)
    (the_slope_has_its_curvature :
      HasDerivAt slope_of_loss curvature position) :
    let wave := fun place : ℝ => Real.exp (-loss place / (2 * temperature))
    let factor := fun place : ℝ => -slope_of_loss place / (2 * temperature)  -- the slope of the exponent
    let slope_of_wave := fun place : ℝ => factor place * wave place
    let steep_term := slope_of_loss position ^ 2 / (4 * temperature ^ 2)     -- the factor squared
    let curved_term := curvature / (2 * temperature)                         -- minus the slope of the factor
    let wave_potential := steep_term - curved_term           -- steep places and hilltops are high, valley floors are low
    let bend := wave_potential * wave position
    let wave_has_the_slope := HasDerivAt wave (slope_of_wave position) position
    let slope_has_the_bend := HasDerivAt slope_of_wave bend position
    wave_has_the_slope ∧ slope_has_the_bend := by
  unfold_named_pieces
  have temperature_is_not_zero : temperature ≠ 0 := temperature_pos.ne'
  have the_wave_has_its_slope :
      ∀ place,
        HasDerivAt (fun place : ℝ => Real.exp (-loss place / (2 * temperature)))
          (-slope_of_loss place / (2 * temperature)
            * Real.exp (-loss place / (2 * temperature))) place := by
    intro place
    have the_exponent_has_its_slope :
        HasDerivAt (fun place : ℝ => -loss place / (2 * temperature))
          (-slope_of_loss place / (2 * temperature)) place :=
      ((the_loss_has_its_slope place).neg).div_const (2 * temperature)
    have step := the_exponent_has_its_slope.exp
    convert step using 1
    ring
  refine ⟨the_wave_has_its_slope position, ?_⟩
  have the_factor_has_its_slope :
      HasDerivAt (fun place : ℝ => -slope_of_loss place / (2 * temperature))
        (-curvature / (2 * temperature)) position :=
    (the_slope_has_its_curvature.neg).div_const (2 * temperature)
  have step := the_factor_has_its_slope.mul (the_wave_has_its_slope position)
  convert step using 1
  field_simp
  ring

end FalseVacuum

end SquigglyLine
