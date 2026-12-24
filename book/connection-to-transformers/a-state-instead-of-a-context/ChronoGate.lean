import Mathlib

/-!
# The scale of chrono initialisation beside the forget gate that remembers

Page: `book/connection-to-transformers/a-state-instead-of-a-context/README.md`.

Chrono initialisation (Tallec and Ollivier 2018, recollected) draws a number `u` evenly from
`[1, longest - 1]` and sets the bias of the forget gate to `log u`. With a zero input and a zero
state the gate is then `1 / (1 + exp (-log u)) = u / (1 + u)`.

**Plain English.** One minus the gate is `1 / (1 + u)`, which lies between `1 / longest` and
`1 / 2`. It is at most `1 / step_count` exactly when `u ≥ step_count - 1`, and these `u` form a
stretch of length `longest - step_count` out of `longest - 2`. At `u = step_count - 1` the gate
is `1 - 1 / step_count`, and its `step_count`-th power, the share of a memory left after
`step_count` steps, is between `exp (-step_count / (step_count - 1))` and `exp (-1)`, by the two
standard bounds on the logarithm.

This is about the gate at the start of training, with a zero input and state. It is not a theorem
about a trained network.
-/

namespace ChronoGate

open MeasureTheory

/-- The forget gate at the start, when its bias is the logarithm of `u`. -/
noncomputable def GATE_AT_THE_START (u : ℝ) : ℝ := 1 / (1 + Real.exp (-Real.log u))

/-- With that bias, one minus the gate is one over one plus `u`. -/
theorem one_minus_the_chrono_gate_is_one_over_one_plus_the_draw {u : ℝ} (u_pos : 0 < u) :
    1 - GATE_AT_THE_START u = 1 / (1 + u) := by
  unfold GATE_AT_THE_START
  rw [Real.exp_neg, Real.exp_log u_pos]
  have : 0 < 1 + u := by linarith
  field_simp
  ring

/-- Every draw leaves one minus the gate between one over the longest span and one half, and it
is at most one over `step_count` exactly for the draws from `step_count - 1` on. -/
theorem chrono_gates_are_within_one_over_the_span_of_one
    {longest u step_count : ℝ} (u_at_least_one : 1 ≤ u) (u_at_most : u ≤ longest - 1)
    (span_pos : 0 < step_count) :
    (1 / longest ≤ 1 - GATE_AT_THE_START u ∧ 1 - GATE_AT_THE_START u ≤ 1 / 2) ∧
      (1 - GATE_AT_THE_START u ≤ 1 / step_count ↔ step_count - 1 ≤ u) := by
  rw [one_minus_the_chrono_gate_is_one_over_one_plus_the_draw (by linarith)]
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · exact one_div_le_one_div_of_le (by linarith) (by linarith)
  · exact one_div_le_one_div_of_le (by norm_num) (by linarith)
  · rw [one_div_le_one_div (by linarith) span_pos]
    constructor <;> intro <;> linarith

/-- The draws whose gate is within one over `step_count` of one form a stretch of length
`longest - step_count`, out of the `longest - 2` that are drawn from. -/
theorem the_draws_that_remember_form_a_stretch_of_known_length
    {longest step_count : ℝ} (span_at_least_two : 2 ≤ step_count) :
    volume {u ∈ Set.Icc 1 (longest - 1) | 1 - GATE_AT_THE_START u ≤ 1 / step_count}
      = ENNReal.ofReal (longest - step_count) := by
  have same_set :
      {u ∈ Set.Icc 1 (longest - 1) | 1 - GATE_AT_THE_START u ≤ 1 / step_count}
        = Set.Icc (step_count - 1) (longest - 1) := by
    ext u
    simp only [Set.mem_setOf_eq, Set.mem_Icc]
    constructor
    · rintro ⟨⟨at_least_one, at_most⟩, remembers⟩
      exact ⟨(chrono_gates_are_within_one_over_the_span_of_one at_least_one at_most
        (by linarith)).2.mp remembers, at_most⟩
    · rintro ⟨remembers, at_most⟩
      have at_least_one : 1 ≤ u := by linarith
      exact ⟨⟨at_least_one, at_most⟩, (chrono_gates_are_within_one_over_the_span_of_one
        at_least_one at_most (by linarith)).2.mpr remembers⟩
  rw [same_set, Real.volume_Icc]
  congr 1
  ring

/-- The unit drawn at `u = step_count - 1` keeps between `exp (-step_count / (step_count - 1))`
and `exp (-1)` of a memory after `step_count` steps. -/
theorem the_chrono_gate_for_a_span_keeps_about_one_over_e_after_that_many_steps
    (step_count : ℕ) (at_least_two : 2 ≤ step_count) :
    let kept := GATE_AT_THE_START ((step_count : ℝ) - 1) ^ step_count
    Real.exp (-((step_count : ℝ) / ((step_count : ℝ) - 1))) ≤ kept ∧ kept ≤ Real.exp (-1) := by
  intro kept
  have span : (2 : ℝ) ≤ step_count := by exact_mod_cast at_least_two
  have span_pos : (0 : ℝ) < step_count := by linarith
  have gate_is : GATE_AT_THE_START ((step_count : ℝ) - 1) = 1 - 1 / (step_count : ℝ) := by
    have := one_minus_the_chrono_gate_is_one_over_one_plus_the_draw
      (u := (step_count : ℝ) - 1) (by linarith)
    rw [show (1 : ℝ) + ((step_count : ℝ) - 1) = step_count by ring] at this
    linarith
  have gate_pos : 0 < 1 - 1 / (step_count : ℝ) := by
    rw [sub_pos, div_lt_one span_pos]; linarith
  have kept_is : kept = Real.exp (step_count * Real.log (1 - 1 / (step_count : ℝ))) := by
    simp only [kept, gate_is]
    rw [Real.exp_nat_mul, Real.exp_log gate_pos]
  rw [kept_is, Real.exp_le_exp, Real.exp_le_exp]
  constructor
  · have lower := Real.one_sub_inv_le_log_of_pos gate_pos
    have inverse : 1 - (1 - 1 / (step_count : ℝ))⁻¹ = -(1 / ((step_count : ℝ) - 1)) := by
      have : (step_count : ℝ) - 1 ≠ 0 := by linarith
      field_simp
      ring
    rw [inverse] at lower
    have scaled := mul_le_mul_of_nonneg_left lower span_pos.le
    have shape : (step_count : ℝ) * -(1 / ((step_count : ℝ) - 1))
        = -((step_count : ℝ) / ((step_count : ℝ) - 1)) := by ring
    linarith
  · have upper := Real.log_le_sub_one_of_pos gate_pos
    have scaled := mul_le_mul_of_nonneg_left upper span_pos.le
    have shape : (step_count : ℝ) * (1 - 1 / (step_count : ℝ) - 1) = -1 := by
      field_simp
      ring
    linarith

end ChronoGate
