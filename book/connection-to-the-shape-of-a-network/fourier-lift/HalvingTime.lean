/-
How many steps it takes to halve the error of one wave. For the page on
Fourier features and position signals.

In plain English. Under gradient descent on a linear model the error along
one pattern is multiplied by `1 - rate` at every step, where `rate` is the
learning rate times the strength of the pattern (spectral bias: strong
patterns first). After `step_count` steps it is `(1 - rate) ^ step_count` of
what it was.

* **At least `1 / (2 * rate)` steps.** `(1 - rate) ^ step_count` is at least
  `1 - step_count * rate` (Bernoulli's inequality). If it has fallen to a
  half, `step_count * rate` is at least a half.
* **At most `log 2 / rate` steps.** `1 - rate` is at most `exp (-rate)`, so
  `(1 - rate) ^ step_count` is at most `exp (-rate * step_count)`, which is a
  half once `step_count` reaches `log 2 / rate`.

So the halving time of a pattern is between `0.5 / rate` and `0.7 / rate`: a
wave ten times weaker takes about ten times as long (between 7.2 and 13.9
times, by the two bounds). Fourier features help because they make the fast
waves strong patterns.

Theorems:
* `halving_the_error_takes_at_least_one_over_twice_the_rate`
* `log_two_over_the_rate_steps_halve_the_error`
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open Real

/-- **Halving takes at least `1 / (2 * rate)` steps.** If the share of the
error left after `step_count` steps, `(1 - rate) ^ step_count`, is at most a
half, then `step_count` is at least `1 / (2 * rate)`. -/
theorem halving_the_error_takes_at_least_one_over_twice_the_rate
    {rate : ℝ}
    (rate_pos : 0 < rate)
    (rate_le_one : rate ≤ 1)
    {step_count : ℕ}
    (error_is_halved : (1 - rate) ^ step_count ≤ 1 / 2) :
    let fewest_steps := 1 / (2 * rate)
    fewest_steps ≤ step_count := by
  intro fewest_steps
  show 1 / (2 * rate) ≤ step_count
  -- Bernoulli: the share left is at least `1 - step_count * rate`.
  have bernoulli : 1 + (step_count : ℝ) * (-rate) ≤ (1 + -rate) ^ step_count :=
    one_add_mul_le_pow (by linarith) step_count
  have share_left : (1 + -rate) ^ step_count = (1 - rate) ^ step_count := by
    rw [← sub_eq_add_neg]
  rw [share_left] at bernoulli
  rw [div_le_iff₀ (by linarith)]
  nlinarith

/-- **`log 2 / rate` steps are enough.** Once `step_count` is at least
`log 2 / rate`, the share of the error left is at most a half. -/
theorem log_two_over_the_rate_steps_halve_the_error
    {rate : ℝ}
    (rate_pos : 0 < rate)
    (rate_le_one : rate ≤ 1)
    {step_count : ℕ}
    (enough_steps : log 2 / rate ≤ step_count) :
    let share_left := (1 - rate) ^ step_count
    share_left ≤ 1 / 2 := by
  intro share_left
  show (1 - rate) ^ step_count ≤ 1 / 2
  have one_step : 1 - rate ≤ exp (-rate) := by
    have := add_one_le_exp (-rate)
    linarith
  have many_steps : (1 - rate) ^ step_count ≤ exp (-rate) ^ step_count :=
    pow_le_pow_left₀ (by linarith) one_step step_count
  have as_one_exp : exp (-rate) ^ step_count = exp (-rate * step_count) := by
    rw [← exp_nat_mul]
    ring_nf
  have exponent_bound : -rate * step_count ≤ -log 2 := by
    rw [div_le_iff₀ rate_pos] at enough_steps
    nlinarith
  have exp_bound : exp (-rate * step_count) ≤ exp (-log 2) :=
    exp_le_exp.mpr exponent_bound
  have half : exp (-log 2) = 1 / 2 := by
    rw [exp_neg, exp_log (by norm_num : (0 : ℝ) < 2)]
    norm_num
  linarith

end SquigglyLine
