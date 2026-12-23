/-
Why smooth directions are strong in a ReLU layer: the circle.

Take inputs on a circle, each given by its angle, and features
`relu(cos(angle − φ))`, one for every direction `φ`: a ReLU unit that reads
the input through a unit weight vector, without a bias, one unit for every
weight direction. The kernel of these features, the inner product of the
feature vectors of two inputs, depends only on the gap `gap` between the two
angles:

    K(gap) = ∫ over φ in [−π, π] of relu(cos φ) × relu(cos(φ − gap)).

The plain English of the proofs.

* The kernel in closed form (`the_relu_kernel_at_a_gap_up_to_half_a_turn`).
  For a gap between 0 and π the two units are both on exactly for
  `φ` between `gap − π/2` and `π/2`. There the product is
  `cos φ × cos(φ − gap) = (cos gap + cos(2 φ − gap)) / 2`, and integrating
  gives `(sin gap + (π − gap) cos gap) / 2`. This is the arc-cosine kernel of
  Cho and Saul.
* The integrals against the waves
  (`the_wave_integrals_of_the_relu_kernel`). For an even frequency `m`,
  `∫ over [0, π] of (sin θ + (π − θ) cos θ) × cos(m θ) = 4 / (m² − 1)²`, and for
  an odd frequency other than 1 it is 0. The proof writes down an
  antiderivative: with `k = m − 1` and `l = m + 1`, the product is a sum of
  `sin(l θ)`, `sin(k θ)`, `(π − θ) cos(k θ)` and `(π − θ) cos(l θ)`, and each
  has an antiderivative in closed form.
* So the values fall
  (`the_higher_of_two_even_frequencies_is_weaker`): 4 at frequency 0, 4/9 at
  frequency 2, 4/225 at frequency 4, and so on, like `4 / m⁴`.
* The part of the tangent kernel that trains the first layer adds
  `(π − θ) cos θ`, whose integrals are `1 / (m − 1)² + 1 / (m + 1)²` for even
  `m`: they fall too, like `2 / m²`
  (`the_wave_integrals_of_the_first_layer_part`).
* A wave is a direction that the kernel only stretches
  (`a_wave_is_only_stretched_by_an_even_periodic_kernel`): for a kernel of the
  gap that is even and has the period `2 π`,
  `∫ K(x − y) cos(m y) dy = (∫ K(u) cos(m u) du) × cos(m x)`, both integrals
  over a full turn. Substitute `u = x − y`, expand `cos(m x − m u)`, and the
  sine part vanishes because the kernel is even.

So in this model the smooth waves are the strong directions because the kernel
has a kink: its integrals against the waves fall like a power of the
frequency. The odd frequencies from 3 on have strength zero without a bias;
this is known (Basri, Jacobs, Kasten and Kritchman 2019). A network on a line,
with biases and a finite width, is not covered.

Definitions: `GET_RELU_KERNEL`.
-/
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace ReluStrengths

open Real intervalIntegral MeasureTheory

/-- The kernel of one ReLU feature for every direction on the circle, at two
inputs whose angles differ by `gap`.

PyTorch (a sum over many evenly spaced `phi` in place of the integral):
`(relu(cos(phi)) * relu(cos(phi - gap))).sum() * (2 * pi / len(phi))` -/
noncomputable def GET_RELU_KERNEL (gap : ℝ) : ℝ :=
  ∫ direction in -π..π, max (cos direction) 0 * max (cos (direction - gap)) 0

/-- **The ReLU kernel at a gap of up to half a turn** is
`(sin gap + (π − gap) cos gap) / 2`. -/
theorem the_relu_kernel_at_a_gap_up_to_half_a_turn
    {gap : ℝ} (gap_nonneg : 0 ≤ gap) (gap_le_pi : gap ≤ π) :
    let closed_form := (sin gap + (π - gap) * cos gap) / 2
    GET_RELU_KERNEL gap = closed_form := by
  unfold_named_pieces
  unfold GET_RELU_KERNEL
  set product := fun direction => max (cos direction) 0 * max (cos (direction - gap)) 0
    with product_def
  have product_continuous : Continuous product := by
    rw [product_def]
    fun_prop
  have integrable : ∀ a b : ℝ, IntervalIntegrable product volume a b :=
    fun a b => product_continuous.intervalIntegrable a b
  have pi_pos := pi_pos
  have split : ∫ direction in -π..π, product direction
      = (∫ direction in -π..(gap - π / 2), product direction)
        + (∫ direction in (gap - π / 2)..(π / 2), product direction)
        + (∫ direction in (π / 2)..π, product direction) := by
    rw [integral_add_adjacent_intervals (integrable _ _) (integrable _ _),
      integral_add_adjacent_intervals (integrable _ _) (integrable _ _)]
  have before_is_zero : ∫ direction in -π..(gap - π / 2), product direction = 0 := by
    rw [integral_congr (g := fun _ => (0 : ℝ))]
    · simp
    intro direction inside
    rw [Set.uIcc_of_le (by linarith)] at inside
    obtain ⟨low, high⟩ := inside
    show max (cos direction) 0 * max (cos (direction - gap)) 0 = 0
    rcases le_total direction (-(π / 2)) with far | near
    · have : cos direction ≤ 0 := by
        rw [← cos_neg]
        exact cos_nonpos_of_pi_div_two_le_of_le (by linarith) (by linarith)
      rw [max_eq_right this, zero_mul]
    · have : cos (direction - gap) ≤ 0 := by
        rw [← cos_neg]
        exact cos_nonpos_of_pi_div_two_le_of_le (by linarith) (by linarith)
      rw [max_eq_right this, mul_zero]
  have after_is_zero : ∫ direction in (π / 2)..π, product direction = 0 := by
    rw [integral_congr (g := fun _ => (0 : ℝ))]
    · simp
    intro direction inside
    rw [Set.uIcc_of_le (by linarith)] at inside
    obtain ⟨low, high⟩ := inside
    show max (cos direction) 0 * max (cos (direction - gap)) 0 = 0
    have : cos direction ≤ 0 := cos_nonpos_of_pi_div_two_le_of_le low (by linarith)
    rw [max_eq_right this, zero_mul]
  have middle : ∫ direction in (gap - π / 2)..(π / 2), product direction
      = ∫ direction in (gap - π / 2)..(π / 2),
          (cos gap + cos (2 * direction - gap)) / 2 := by
    apply integral_congr
    intro direction inside
    rw [Set.uIcc_of_le (by linarith)] at inside
    obtain ⟨low, high⟩ := inside
    show max (cos direction) 0 * max (cos (direction - gap)) 0
      = (cos gap + cos (2 * direction - gap)) / 2
    have first_on : 0 ≤ cos direction :=
      cos_nonneg_of_mem_Icc ⟨by linarith, high⟩
    have second_on : 0 ≤ cos (direction - gap) :=
      cos_nonneg_of_mem_Icc ⟨by linarith, by linarith⟩
    rw [max_eq_left first_on, max_eq_left second_on]
    have at_the_gap : cos gap
        = cos direction * cos (direction - gap) + sin direction * sin (direction - gap) := by
      rw [← cos_sub]
      congr 1
      ring
    have at_the_sum : cos (2 * direction - gap)
        = cos direction * cos (direction - gap) - sin direction * sin (direction - gap) := by
      rw [← cos_add]
      congr 1
      ring
    rw [at_the_gap, at_the_sum]
    ring
  have antiderivative : ∀ direction : ℝ,
      HasDerivAt (fun x => x * cos gap / 2 + sin (2 * x - gap) / 4)
        ((cos gap + cos (2 * direction - gap)) / 2) direction := by
    intro direction
    have inner_part : HasDerivAt (fun x : ℝ => 2 * x - gap) 2 direction := by
      simpa using ((hasDerivAt_id direction).const_mul 2).sub_const gap
    have line_part : HasDerivAt (fun x : ℝ => x * cos gap / 2) (cos gap / 2) direction := by
      simpa using ((hasDerivAt_id direction).mul_const (cos gap)).div_const 2
    have sine_part := (inner_part.sin).div_const 4
    exact (line_part.add sine_part).congr_deriv (by ring)
  have middle_value : ∫ direction in (gap - π / 2)..(π / 2),
      (cos gap + cos (2 * direction - gap)) / 2 = (sin gap + (π - gap) * cos gap) / 2 := by
    rw [integral_eq_sub_of_hasDerivAt (fun x _ => antiderivative x)
      (Continuous.intervalIntegrable (by fun_prop) _ _)]
    have upper : sin (2 * (π / 2) - gap) = sin gap := by
      rw [show 2 * (π / 2) - gap = π - gap by ring, sin_pi_sub]
    have lower : sin (2 * (gap - π / 2) - gap) = -sin gap := by
      rw [show 2 * (gap - π / 2) - gap = gap - π by ring, sin_sub_pi]
    rw [upper, lower]
    ring
  rw [split, before_is_zero, after_is_zero, middle, middle_value]
  ring

/-- The antiderivative of `(π − θ) cos(k θ)` for a frequency `k` that is not
zero. -/
theorem the_ramp_times_a_wave_has_this_antiderivative
    {k : ℝ} (k_ne_zero : k ≠ 0) (x : ℝ) :
    HasDerivAt (fun θ => (π - θ) * sin (k * θ) / k - cos (k * θ) / k ^ 2)
      ((π - x) * cos (k * x)) x := by
  have inner_part : HasDerivAt (fun θ : ℝ => k * θ) k x := by
    simpa using (hasDerivAt_id x).const_mul k
  have ramp : HasDerivAt (fun θ : ℝ => π - θ) (-1) x := by
    simpa using (hasDerivAt_id x).const_sub π
  have whole := ((ramp.mul inner_part.sin).div_const k).sub (inner_part.cos.div_const (k ^ 2))
  exact whole.congr_deriv (by field_simp; ring)

/-- The integral of `(π − θ) cos(k θ)` over `[0, π]` for a natural number `k`
that is not zero is `(1 − cos(k π)) / k²`; here the frequency may be negative. -/
theorem the_integral_of_the_ramp_times_a_wave
    (k : ℤ) (k_ne_zero : k ≠ 0) :
    ∫ θ in (0 : ℝ)..π, (π - θ) * cos (k * θ) = (1 - cos (k * π)) / (k : ℝ) ^ 2 := by
  have real_ne_zero : (k : ℝ) ≠ 0 := Int.cast_ne_zero.mpr k_ne_zero
  rw [integral_eq_sub_of_hasDerivAt
    (fun x _ => the_ramp_times_a_wave_has_this_antiderivative real_ne_zero x)
    (Continuous.intervalIntegrable (by fun_prop) _ _)]
  simp only [sub_self, zero_mul, zero_div, mul_zero, sin_zero, cos_zero, zero_sub]
  ring

/-- **The integrals of the first-layer part against the waves.** For a
frequency `m` other than 1,
`∫ (π − θ) cos θ cos(m θ)` over `[0, π]` is
`(1 + (−1)^m) / 2 × (1 / (m − 1)² + 1 / (m + 1)²)`. -/
theorem the_wave_integrals_of_the_first_layer_part
    (m : ℕ) (m_ne_one : m ≠ 1) :
    ∫ θ in (0 : ℝ)..π, (π - θ) * cos θ * cos (m * θ)
      = (1 + (-1) ^ m) / 2 * (1 / ((m : ℝ) - 1) ^ 2 + 1 / ((m : ℝ) + 1) ^ 2) := by
  have below_ne_zero : (m : ℤ) - 1 ≠ 0 := by omega
  have above_ne_zero : (m : ℤ) + 1 ≠ 0 := by omega
  have as_two_waves : ∀ θ : ℝ, (π - θ) * cos θ * cos (m * θ)
      = ((π - θ) * cos (((m : ℤ) - 1 : ℤ) * θ)
          + (π - θ) * cos (((m : ℤ) + 1 : ℤ) * θ)) / 2 := by
    intro θ
    push_cast
    rw [show ((m : ℝ) - 1) * θ = m * θ - θ by ring,
      show ((m : ℝ) + 1) * θ = m * θ + θ by ring, cos_sub, cos_add]
    ring
  simp_rw [as_two_waves]
  rw [intervalIntegral.integral_div,
    intervalIntegral.integral_add (Continuous.intervalIntegrable (by fun_prop) _ _)
      (Continuous.intervalIntegrable (by fun_prop) _ _),
    the_integral_of_the_ramp_times_a_wave _ below_ne_zero,
    the_integral_of_the_ramp_times_a_wave _ above_ne_zero]
  push_cast
  rw [show ((m : ℝ) - 1) * π = m * π - π by ring,
    show ((m : ℝ) + 1) * π = m * π + π by ring, cos_sub_pi, cos_add_pi, cos_nat_mul_pi]
  ring

/-- The integral of `sin θ cos(m θ)` over `[0, π]`. -/
theorem the_wave_integrals_of_the_sine
    (m : ℕ) (m_ne_one : m ≠ 1) :
    ∫ θ in (0 : ℝ)..π, sin θ * cos (m * θ)
      = -(1 + (-1) ^ m) / (((m : ℝ) - 1) * ((m : ℝ) + 1)) := by
  have below_ne_zero : (m : ℝ) - 1 ≠ 0 := by
    intro h
    apply m_ne_one
    exact_mod_cast (show (m : ℝ) = 1 by linarith)
  have above_ne_zero : (m : ℝ) + 1 ≠ 0 := by positivity
  have antiderivative : ∀ x : ℝ,
      HasDerivAt (fun θ => cos (((m : ℝ) - 1) * θ) / (2 * ((m : ℝ) - 1))
          - cos (((m : ℝ) + 1) * θ) / (2 * ((m : ℝ) + 1)))
        (sin x * cos (m * x)) x := by
    intro x
    have below : HasDerivAt (fun θ : ℝ => ((m : ℝ) - 1) * θ) ((m : ℝ) - 1) x := by
      simpa using (hasDerivAt_id x).const_mul ((m : ℝ) - 1)
    have above : HasDerivAt (fun θ : ℝ => ((m : ℝ) + 1) * θ) ((m : ℝ) + 1) x := by
      simpa using (hasDerivAt_id x).const_mul ((m : ℝ) + 1)
    have whole := (below.cos.div_const (2 * ((m : ℝ) - 1))).sub
      (above.cos.div_const (2 * ((m : ℝ) + 1)))
    refine whole.congr_deriv ?_
    have low : sin (((m : ℝ) - 1) * x) = sin (m * x) * cos x - cos (m * x) * sin x := by
      rw [sub_mul, one_mul, sin_sub]
    have high : sin (((m : ℝ) + 1) * x) = sin (m * x) * cos x + cos (m * x) * sin x := by
      rw [add_mul, one_mul, sin_add]
    rw [low, high]
    field_simp
    ring
  rw [integral_eq_sub_of_hasDerivAt (fun x _ => antiderivative x)
    (Continuous.intervalIntegrable (by fun_prop) _ _)]
  rw [show ((m : ℝ) - 1) * π = m * π - π by ring,
    show ((m : ℝ) + 1) * π = m * π + π by ring, cos_sub_pi, cos_add_pi, cos_nat_mul_pi]
  simp only [mul_zero, cos_zero]
  field_simp
  ring

/-- **The integrals of the ReLU kernel against the waves.** For a frequency `m`
other than 1, `∫ (sin θ + (π − θ) cos θ) cos(m θ)` over `[0, π]` is
`(1 + (−1)^m) / 2 × 4 / (m² − 1)²`: `4 / (m² − 1)²` for even `m` and zero for
odd `m`. -/
theorem the_wave_integrals_of_the_relu_kernel
    (m : ℕ) (m_ne_one : m ≠ 1) :
    ∫ θ in (0 : ℝ)..π, (sin θ + (π - θ) * cos θ) * cos (m * θ)
      = (1 + (-1) ^ m) / 2 * (4 / ((m : ℝ) ^ 2 - 1) ^ 2) := by
  have below_ne_zero : (m : ℝ) - 1 ≠ 0 := by
    intro h
    apply m_ne_one
    exact_mod_cast (show (m : ℝ) = 1 by linarith)
  have above_ne_zero : (m : ℝ) + 1 ≠ 0 := by positivity
  have two_parts : ∀ θ : ℝ, (sin θ + (π - θ) * cos θ) * cos (m * θ)
      = sin θ * cos (m * θ) + (π - θ) * cos θ * cos (m * θ) := by
    intro θ
    ring
  simp_rw [two_parts]
  rw [intervalIntegral.integral_add (Continuous.intervalIntegrable (by fun_prop) _ _)
      (Continuous.intervalIntegrable (by fun_prop) _ _),
    the_wave_integrals_of_the_sine m m_ne_one,
    the_wave_integrals_of_the_first_layer_part m m_ne_one]
  have square : (m : ℝ) ^ 2 - 1 = ((m : ℝ) - 1) * ((m : ℝ) + 1) := by ring
  rw [square]
  field_simp
  ring

/-- **The higher of two even frequencies is weaker.** -/
theorem the_higher_of_two_even_frequencies_is_weaker
    {low high : ℕ} (low_is_even : Even low) (high_is_even : Even high)
    (low_lt_high : low < high) :
    let get_strength := fun (m : ℕ) =>
      ∫ θ in (0 : ℝ)..π, (sin θ + (π - θ) * cos θ) * cos (m * θ)
    0 < get_strength high ∧ get_strength high < get_strength low := by
  unfold_named_pieces
  have not_one : ∀ m : ℕ, Even m → m ≠ 1 := by
    intro m m_even m_is_one
    rw [m_is_one] at m_even
    exact Nat.not_even_one m_even
  have value : ∀ m : ℕ, Even m →
      ∫ θ in (0 : ℝ)..π, (sin θ + (π - θ) * cos θ) * cos (m * θ)
        = 4 / ((m : ℝ) ^ 2 - 1) ^ 2 := by
    intro m m_even
    rw [the_wave_integrals_of_the_relu_kernel m (not_one m m_even), m_even.neg_one_pow]
    ring
  beta_reduce
  rw [value low low_is_even, value high high_is_even]
  have two_apart : low + 2 ≤ high := by
    obtain ⟨a, ha⟩ := low_is_even
    obtain ⟨b, hb⟩ := high_is_even
    omega
  have high_at_least_two : (2 : ℝ) ≤ (high : ℝ) := by
    exact_mod_cast (show 2 ≤ high by omega)
  have gap : (low : ℝ) + 2 ≤ (high : ℝ) := by exact_mod_cast two_apart
  have low_nonneg : (0 : ℝ) ≤ (low : ℝ) := Nat.cast_nonneg _
  have high_base_pos : 0 < (high : ℝ) ^ 2 - 1 := by nlinarith
  have low_base_ne_zero : (low : ℝ) ^ 2 - 1 ≠ 0 := by
    intro h
    have : (low : ℝ) = 1 := by nlinarith
    exact not_one low low_is_even (by exact_mod_cast this)
  have low_square_pos : 0 < ((low : ℝ) ^ 2 - 1) ^ 2 :=
    lt_of_le_of_ne (sq_nonneg _) (Ne.symm (pow_ne_zero 2 low_base_ne_zero))
  have bases : ((low : ℝ) ^ 2 - 1) ^ 2 < ((high : ℝ) ^ 2 - 1) ^ 2 := by
    apply sq_lt_sq.mpr
    rw [abs_of_pos high_base_pos, abs_lt]
    constructor <;> nlinarith
  exact ⟨by positivity, div_lt_div_of_pos_left (by norm_num) low_square_pos bases⟩

/-- **A wave is only stretched by an even periodic kernel.** For a kernel of the
gap that is even and has the period `2 π`, integrating it against the wave
`cos(m y)` over a full turn gives the same wave, times one number: the integral
of the kernel against the wave. -/
theorem a_wave_is_only_stretched_by_an_even_periodic_kernel
    (kernel : ℝ → ℝ) (kernel_is_continuous : Continuous kernel)
    (kernel_is_even : ∀ gap, kernel (-gap) = kernel gap)
    (kernel_is_periodic : Function.Periodic kernel (2 * π))
    (m : ℕ) (x : ℝ) :
    let strength := ∫ u in -π..π, kernel u * cos (m * u)
    ∫ y in -π..π, kernel (x - y) * cos (m * y) = strength * cos (m * x) := by
  unfold_named_pieces
  set shifted := fun u => kernel u * cos (m * (x - u)) with shifted_def
  have shifted_periodic : Function.Periodic shifted (2 * π) := by
    intro u
    have wave : cos (m * (x - (u + 2 * π))) = cos (m * (x - u)) := by
      rw [show (m : ℝ) * (x - (u + 2 * π)) = m * (x - u) - m * (2 * π) by ring]
      exact cos_sub_nat_mul_two_pi _ m
    simp only [shifted_def, kernel_is_periodic u, wave]
  have substituted : ∫ y in -π..π, kernel (x - y) * cos (m * y)
      = ∫ u in (x - π)..(x + π), shifted u := by
    have same : ∀ y, kernel (x - y) * cos (m * y) = shifted (x - y) := by
      intro y
      simp only [shifted_def, sub_sub_cancel]
    simp_rw [same]
    rw [intervalIntegral.integral_comp_sub_left shifted x, sub_neg_eq_add]
  have moved_window : ∫ u in (x - π)..(x + π), shifted u = ∫ u in -π..π, shifted u := by
    have := shifted_periodic.intervalIntegral_add_eq (x - π) (-π)
    rwa [show x - π + 2 * π = x + π by ring, show -π + 2 * π = π by ring] at this
  have expanded : ∀ u, shifted u
      = cos (m * x) * (kernel u * cos (m * u)) + sin (m * x) * (kernel u * sin (m * u)) := by
    intro u
    simp only [shifted_def]
    rw [mul_sub, cos_sub]
    ring
  have sine_part_vanishes : ∫ u in -π..π, kernel u * sin (m * u) = 0 := by
    have reflected : ∫ u in -π..π, kernel (-u) * sin (m * -u)
        = ∫ u in -π..π, kernel u * sin (m * u) := by
      rw [intervalIntegral.integral_comp_neg (fun u => kernel u * sin (m * u)), neg_neg]
    have flipped : ∫ u in -π..π, kernel (-u) * sin (m * -u)
        = -∫ u in -π..π, kernel u * sin (m * u) := by
      rw [← intervalIntegral.integral_neg]
      apply integral_congr
      intro u _
      show kernel (-u) * sin (m * -u) = -(kernel u * sin (m * u))
      rw [kernel_is_even, mul_neg, sin_neg, mul_neg]
    linarith
  rw [substituted, moved_window]
  simp_rw [expanded]
  rw [intervalIntegral.integral_add (Continuous.intervalIntegrable (by fun_prop) _ _)
      (Continuous.intervalIntegrable (by fun_prop) _ _),
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    sine_part_vanishes]
  ring

/-- **The waves of even frequency are only stretched by the ReLU kernel, by
`4 / (m² − 1)²`.** -/
theorem an_even_wave_is_stretched_by_the_relu_kernel_by_four_over_square
    (m : ℕ) (m_is_even : Even m) (x : ℝ) :
    let strength := 4 / ((m : ℝ) ^ 2 - 1) ^ 2
    ∫ y in -π..π, GET_RELU_KERNEL (x - y) * cos (m * y) = strength * cos (m * x) := by
  unfold_named_pieces
  have product_periodic : ∀ gap : ℝ, Function.Periodic
      (fun direction => max (cos direction) 0 * max (cos (direction - gap)) 0) (2 * π) := by
    intro gap direction
    simp only [show direction + 2 * π - gap = direction - gap + 2 * π by ring, cos_add_two_pi]
  have continuous : Continuous GET_RELU_KERNEL := by
    unfold GET_RELU_KERNEL
    exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
      (μ := volume) (by fun_prop) (-π) π
  have periodic : Function.Periodic GET_RELU_KERNEL (2 * π) := by
    intro gap
    unfold GET_RELU_KERNEL
    simp only [show ∀ direction : ℝ, direction - (gap + 2 * π) = direction - gap - 2 * π from
      fun direction => by ring, cos_sub_two_pi]
  have even : ∀ gap, GET_RELU_KERNEL (-gap) = GET_RELU_KERNEL gap := by
    intro gap
    unfold GET_RELU_KERNEL
    set product := fun direction => max (cos direction) 0 * max (cos (direction - gap)) 0
      with product_def
    have shifted : ∫ direction in -π..π, max (cos direction) 0 * max (cos (direction - -gap)) 0
        = ∫ direction in (-π + gap)..(π + gap), product direction := by
      rw [← intervalIntegral.integral_comp_add_right product gap]
      apply integral_congr
      intro direction _
      show max (cos direction) 0 * max (cos (direction - -gap)) 0 = product (direction + gap)
      simp only [product_def, sub_neg_eq_add, add_sub_cancel_right]
      ring
    have moved := (product_periodic gap).intervalIntegral_add_eq (-π + gap) (-π)
    rw [show -π + gap + 2 * π = π + gap by ring, show -π + 2 * π = π by ring] at moved
    rw [shifted]
    exact moved
  have stretched := a_wave_is_only_stretched_by_an_even_periodic_kernel
    GET_RELU_KERNEL continuous even periodic m x
  simp only at stretched
  have integrable : ∀ a b : ℝ, IntervalIntegrable
      (fun u => GET_RELU_KERNEL u * cos (m * u)) volume a b :=
    fun a b => (continuous.mul (by fun_prop)).intervalIntegrable a b
  have left_half : ∫ u in -π..0, GET_RELU_KERNEL u * cos (m * u)
      = ∫ u in (0 : ℝ)..π, GET_RELU_KERNEL u * cos (m * u) := by
    have := intervalIntegral.integral_comp_neg (a := 0) (b := π)
      (fun u => GET_RELU_KERNEL u * cos (m * u))
    rw [neg_zero] at this
    rw [← this]
    apply integral_congr
    intro u _
    show GET_RELU_KERNEL (-u) * cos (m * -u) = GET_RELU_KERNEL u * cos (m * u)
    rw [even, mul_neg, cos_neg]
  have right_half : ∫ u in (0 : ℝ)..π, GET_RELU_KERNEL u * cos (m * u)
      = (∫ θ in (0 : ℝ)..π, (sin θ + (π - θ) * cos θ) * cos (m * θ)) / 2 := by
    rw [← intervalIntegral.integral_div]
    apply integral_congr
    intro u inside
    rw [Set.uIcc_of_le pi_pos.le] at inside
    show GET_RELU_KERNEL u * cos (m * u) = (sin u + (π - u) * cos u) * cos (m * u) / 2
    have closed := the_relu_kernel_at_a_gap_up_to_half_a_turn inside.1 inside.2
    simp only at closed
    rw [closed]
    ring
  have not_one : m ≠ 1 := by
    intro m_is_one
    rw [m_is_one] at m_is_even
    exact Nat.not_even_one m_is_even
  have strength_is : ∫ u in -π..π, GET_RELU_KERNEL u * cos (m * u)
      = 4 / ((m : ℝ) ^ 2 - 1) ^ 2 := by
    rw [← integral_add_adjacent_intervals (integrable (-π) 0) (integrable 0 π),
      left_half, right_half, the_wave_integrals_of_the_relu_kernel m not_one,
      m_is_even.neg_one_pow]
    ring
  rw [stretched, strength_is]

end ReluStrengths

end SquigglyLine
