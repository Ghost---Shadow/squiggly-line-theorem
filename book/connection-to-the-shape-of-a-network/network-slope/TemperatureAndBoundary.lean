/-
Temperature does not change a certificate, and the exact distance from a
point to the boundary of a linear score. For the page "How steep a network
can be".

In plain English.

* **Dividing the scores by a temperature divides the slope by it.** If the
  score changes by at most `slope` times the distance between two inputs,
  then the score over `temperature` changes by at most
  `slope / temperature` times that distance.
* **A certificate does not change with the temperature.** A certificate is
  the lead of the top answer divided by the slope: no input nearer than that
  can change the answer. The temperature divides the lead and the slope
  alike, so the quotient is as it was. A model does not become more robust
  by being cooled, nor less robust by being warmed.
* **For a linear score the certificate is exact.** The score
  `⟨weights, point⟩ + bias` is zero somewhere at distance exactly
  `|score| / ‖weights‖` from the point, and nowhere nearer. Nearer is ruled
  out by Cauchy–Schwarz: moving by `move` changes the score by at most
  `‖weights‖ * ‖move‖`. The point at that distance is reached by moving
  straight against the weights.

Theorems:
* `dividing_by_a_temperature_divides_the_slope`
* `certificate_does_not_change_with_the_temperature`
* `no_zero_of_a_linear_score_is_nearer_than_score_over_length`
* `a_zero_of_a_linear_score_is_exactly_score_over_length_away`
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

/-- **Dividing by a temperature divides the slope.** -/
theorem dividing_by_a_temperature_divides_the_slope
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {score : Inputs → ℝ}
    {slope : ℝ}
    (score_has_slope :
      ∀ point other_point,
        |score point - score other_point| ≤ slope * dist point other_point)
    {temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (point other_point : Inputs) :
    let cooled_score := fun any_point => score any_point / temperature
    let cooled_slope := slope / temperature
    |cooled_score point - cooled_score other_point|
      ≤ cooled_slope * dist point other_point := by
  intro cooled_score cooled_slope
  show |score point / temperature - score other_point / temperature|
    ≤ slope / temperature * dist point other_point
  rw [← sub_div, abs_div, abs_of_pos temperature_pos, div_mul_eq_mul_div]
  exact div_le_div_of_nonneg_right (score_has_slope point other_point)
    temperature_pos.le

/-- **A certificate does not change with the temperature.** The lead over the
slope is the same after both are divided by the temperature. -/
theorem certificate_does_not_change_with_the_temperature
    (lead slope : ℝ)
    {temperature : ℝ}
    (temperature_ne_zero : temperature ≠ 0) :
    let cooled_lead  := lead / temperature
    let cooled_slope := slope / temperature
    cooled_lead / cooled_slope = lead / slope := by
  intro cooled_lead cooled_slope
  show lead / temperature / (slope / temperature) = lead / slope
  rcases eq_or_ne slope 0 with slope_is_zero | slope_ne_zero
  · simp [slope_is_zero]
  · field_simp

section LinearScore

variable {Inputs : Type*} [NormedAddCommGroup Inputs] [InnerProductSpace ℝ Inputs]

/-- **No zero of a linear score is nearer than score over length.** If the
score `⟨weights, zero_point⟩ + bias` is zero, then `zero_point` is at least
`|⟨weights, point⟩ + bias| / ‖weights‖` away from `point`. -/
theorem no_zero_of_a_linear_score_is_nearer_than_score_over_length
    {weights : Inputs}
    (weights_ne_zero : weights ≠ 0)
    (bias : ℝ)
    (point zero_point : Inputs)
    (score_is_zero : inner ℝ weights zero_point + bias = 0) :
    let score := inner ℝ weights point + bias
    |score| / ‖weights‖ ≤ ‖point - zero_point‖ := by
  intro score
  show |inner ℝ weights point + bias| / ‖weights‖ ≤ ‖point - zero_point‖
  have length_pos : 0 < ‖weights‖ := norm_pos_iff.mpr weights_ne_zero
  rw [div_le_iff₀ length_pos]
  have score_is_a_difference :
      inner ℝ weights point + bias = inner ℝ weights (point - zero_point) := by
    rw [inner_sub_right]
    linarith
  rw [score_is_a_difference, mul_comm]
  exact abs_real_inner_le_norm weights (point - zero_point)

/-- **A zero of a linear score is exactly score over length away.** Moving
straight against the weights by `score / ‖weights‖²` reaches a zero of the
score, and that zero is `|score| / ‖weights‖` away. -/
theorem a_zero_of_a_linear_score_is_exactly_score_over_length_away
    {weights : Inputs}
    (weights_ne_zero : weights ≠ 0)
    (bias : ℝ)
    (point : Inputs) :
    let score      := inner ℝ weights point + bias
    let zero_point := point - (score / ‖weights‖ ^ 2) • weights
    inner ℝ weights zero_point + bias = 0
      ∧ ‖point - zero_point‖ = |score| / ‖weights‖ := by
  intro score zero_point
  have length_pos : 0 < ‖weights‖ := norm_pos_iff.mpr weights_ne_zero
  constructor
  · show inner ℝ weights (point - (score / ‖weights‖ ^ 2) • weights) + bias = 0
    rw [inner_sub_right, inner_smul_right, real_inner_self_eq_norm_sq]
    have cancel : score / ‖weights‖ ^ 2 * ‖weights‖ ^ 2 = score := by
      field_simp
    rw [cancel]
    show inner ℝ weights point - (inner ℝ weights point + bias) + bias = 0
    ring
  · show ‖point - (point - (score / ‖weights‖ ^ 2) • weights)‖
      = |score| / ‖weights‖
    rw [sub_sub_cancel, norm_smul, Real.norm_eq_abs, abs_div, abs_pow,
      abs_norm]
    field_simp

end LinearScore

end SquigglyLine
