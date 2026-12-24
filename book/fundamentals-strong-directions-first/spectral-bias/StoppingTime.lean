/-
Spectral bias: when to stop, how long a weak direction takes, and a test
error that goes down, up and down again.

`SpectralBias.lean` proves that each direction of the labels shrinks on its
own clock: after `step_count` steps the share of its error that is left is
`(1 − rate) ^ step_count`, with `rate = learning_rate × strength`. The note
argued three things from that and proved none of them: early stopping,
grokking, and double descent over training time. This file proves a statement
for each. It works with the share left as a number, so it applies to any
direction of any kernel.

The plain English of the proofs.

* The two bounds (`the_share_left_is_between_a_line_and_an_exponential`). For
  a rate between zero and one, `1 − steps × rate ≤ (1 − rate)^steps ≤
  exp(−steps × rate)`. The left side is Bernoulli's inequality. The right
  side: `1 − rate ≤ exp(−rate)`, and raise both sides to the power.
* Early stopping (`stopping_early_keeps_the_signal_and_skips_the_noise`). Stop
  at a step where `steps × noise rate` is at most a small `budget`. By the
  left bound the share of the noise that has been fitted is at most the
  budget. By the right bound the share of the signal that is left is at most
  `exp(−steps × signal rate)`. So the error at new inputs, the squared signal
  left plus the squared noise fitted, is at most
  `signal² × exp(−steps × signal rate)² + noise² × budget²`.
* How long half of a direction takes
  (`half_of_a_direction_takes_between_two_clock_readings`). If the share left
  is at most a half, the left bound gives `steps × rate ≥ 1 / 2`. If
  `steps × rate ≥ log 2`, the right bound gives a share of at most
  `exp(−log 2) = 1 / 2`. So the half-time of a direction is between
  `1 / (2 × rate)` and `log 2 / rate` steps.
* The delay of a weak direction
  (`while_the_strong_direction_is_learned_the_weak_one_has_hardly_moved`). At
  any step where `steps × strong rate` is at most `clock_reading`, the weak
  direction has `steps × weak rate ≤ clock_reading × weak rate / strong rate`,
  so by the left bound at least `1 − clock_reading × weak rate / strong rate`
  of its error is left. This is the shape of grokking in this model: what the
  strong directions carry is fitted, and what the weak direction carries has
  not started.
* Down, up and down again
  (`test_error_can_go_down_up_and_down_again_over_training_time`). Take three
  directions with squared amounts one: a signal with rate 1, noise with rate
  1/2 and a late signal with rate 1/10. The error at new inputs is the squared
  signal left plus the squared noise fitted plus the squared late signal left.
  It is 2 at the start, 1.06 after one step, 1.31 after four steps and 1.0002
  after forty. The proof computes the four numbers.

Definitions: `GET_SHARE_LEFT`, `GET_TEST_ERROR_WITH_THREE_CLOCKS`.
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace StoppingTime

/-- The share of the error along a direction that is left after `step_count`
steps, for `rate = learning_rate × strength`.

PyTorch: `(1 - rate) ** step_count` -/
noncomputable def GET_SHARE_LEFT
    (rate : ℝ)
    (step_count : ℕ) : ℝ :=
  (1 - rate) ^ step_count

/-- **The share left is between a line and an exponential.** -/
theorem the_share_left_is_between_a_line_and_an_exponential
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let share_left := GET_SHARE_LEFT rate step_count
    let line := 1 - step_count * rate
    let exponential := Real.exp (-(step_count * rate))
    line ≤ share_left ∧ share_left ≤ exponential := by
  unfold_named_pieces
  unfold GET_SHARE_LEFT
  constructor
  · have bernoulli := one_add_mul_le_pow (a :=
        -rate) (by linarith [rate_nonneg]) step_count
    have same_base : (1 : ℝ) + -rate = 1 - rate := by ring
    rw [same_base] at bernoulli
    linarith
  · have one_step : 1 - rate ≤ Real.exp (-rate) := by
      have := Real.add_one_le_exp (-rate)
      linarith
    have raised : (1 - rate) ^ step_count ≤ Real.exp (-rate) ^ step_count :=
      pow_le_pow_left₀ (by linarith) one_step step_count
    have exponent : Real.exp (-rate) ^ step_count =
        Real.exp (-(step_count * rate)) := by
      rw [← Real.exp_nat_mul]
      congr 1
      ring
    linarith

/-- The share left is never negative, for a rate of at most one. -/
theorem the_share_left_is_nonnegative
    {rate : ℝ}
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    0 ≤ GET_SHARE_LEFT rate step_count := by
  unfold GET_SHARE_LEFT
  exact pow_nonneg (by linarith) step_count

/-- **Stopping early keeps the signal and skips the noise.** Stop at a step
where `step_count × noise_rate` is at most `budget`. Then at most the share
`budget` of the noise has been fitted, and the error at new inputs, the
squared signal left plus the squared noise fitted, is at most
`signal² × exp(−step_count × signal_rate)² + noise² × budget²`. -/
theorem stopping_early_keeps_the_signal_and_skips_the_noise
    {signal_rate noise_rate : ℝ}
    (signal_rate_nonneg : 0 ≤ signal_rate)
    (signal_rate_le_one : signal_rate ≤ 1)
    (noise_rate_nonneg : 0 ≤ noise_rate)
    (noise_rate_le_one : noise_rate ≤ 1)
    (signal noise : ℝ)
    {budget : ℝ}
    (step_count : ℕ)
    (stopped_before_the_noise_clock : step_count * noise_rate ≤ budget) :
    let signal_left := signal * GET_SHARE_LEFT signal_rate step_count
    let noise_fitted := noise * (1 - GET_SHARE_LEFT noise_rate step_count)
    let error_at_new_inputs := signal_left ^ 2 + noise_fitted ^ 2
    let bound :=
      signal ^ 2 * Real.exp (-(step_count * signal_rate)) ^ 2 + noise ^ 2 * budget ^ 2
    1 - GET_SHARE_LEFT noise_rate step_count ≤ budget ∧ error_at_new_inputs ≤ bound := by
  unfold_named_pieces
  have signal_bounds :=
    the_share_left_is_between_a_line_and_an_exponential signal_rate_nonneg
      signal_rate_le_one step_count
  have noise_bounds :=
    the_share_left_is_between_a_line_and_an_exponential noise_rate_nonneg
      noise_rate_le_one step_count
  simp only at signal_bounds noise_bounds
  have signal_left_nonneg :=
      the_share_left_is_nonnegative signal_rate_le_one step_count
  have noise_fitted_small : 1 - GET_SHARE_LEFT noise_rate step_count ≤
      budget := by
    linarith [noise_bounds.1]
  have noise_fitted_nonneg : 0 ≤ 1 - GET_SHARE_LEFT noise_rate step_count := by
    have at_most_one : GET_SHARE_LEFT noise_rate step_count ≤ 1 := by
      unfold GET_SHARE_LEFT
      exact pow_le_one₀ (by linarith) (by linarith)
    linarith
  refine ⟨noise_fitted_small, ?_⟩
  have signal_squared :
      GET_SHARE_LEFT signal_rate step_count ^ 2
        ≤ Real.exp (-(step_count * signal_rate)) ^ 2 :=
    pow_le_pow_left₀ signal_left_nonneg signal_bounds.2 2
  have noise_squared : (1 - GET_SHARE_LEFT noise_rate step_count) ^ 2 ≤
      budget ^ 2 :=
    pow_le_pow_left₀ noise_fitted_nonneg noise_fitted_small 2
  have signal_term :
      (signal * GET_SHARE_LEFT signal_rate step_count) ^ 2
        ≤ signal ^ 2 * Real.exp (-(step_count * signal_rate)) ^ 2 := by
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_left signal_squared (sq_nonneg signal)
  have noise_term :
      (noise * (1 - GET_SHARE_LEFT noise_rate step_count)) ^ 2 ≤
          noise ^ 2 * budget ^ 2 := by
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_left noise_squared (sq_nonneg noise)
  linarith

/-- **Half of a direction takes between two clock readings.** If the share
left is at most a half, then `step_count × rate` is at least `1 / 2`. And if
`step_count × rate` is at least `log 2`, the share left is at most a half. -/
theorem half_of_a_direction_takes_between_two_clock_readings
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let share_left := GET_SHARE_LEFT rate step_count
    (share_left ≤ 1 / 2 → 1 / 2 ≤ step_count * rate)
      ∧ (Real.log 2 ≤ step_count * rate → share_left ≤ 1 / 2) := by
  unfold_named_pieces
  have bounds :=
    the_share_left_is_between_a_line_and_an_exponential rate_nonneg rate_le_one
        step_count
  simp only at bounds
  constructor
  · intro half_is_learned
    linarith [bounds.1]
  · intro clock_has_run
    have exponential_is_small :
        Real.exp (-(step_count * rate)) ≤ Real.exp (-Real.log 2) :=
      Real.exp_le_exp.mpr (by linarith)
    have exponential_of_minus_log : Real.exp (-Real.log 2) = 1 / 2 := by
      rw [Real.exp_neg, Real.exp_log (by norm_num)]
      norm_num
    linarith [bounds.2]

/-- **While the strong direction is learned the weak one has hardly moved.**
At any step where `step_count × strong_rate` is at most `clock_reading`, at
least the share `1 − clock_reading × weak_rate / strong_rate` of the weak
direction's error is left. -/
theorem while_the_strong_direction_is_learned_the_weak_one_has_hardly_moved
    {strong_rate weak_rate : ℝ}
    (strong_rate_pos : 0 < strong_rate)
    (weak_rate_nonneg : 0 ≤ weak_rate)
    (weak_rate_le_one : weak_rate ≤ 1)
    {clock_reading : ℝ}
    (step_count : ℕ)
    (strong_clock_reads_at_most : step_count * strong_rate ≤ clock_reading) :
    let weak_share_left := GET_SHARE_LEFT weak_rate step_count
    let ratio_of_strengths := weak_rate / strong_rate
    1 - clock_reading * ratio_of_strengths ≤ weak_share_left := by
  unfold_named_pieces
  have weak_bounds :=
    the_share_left_is_between_a_line_and_an_exponential weak_rate_nonneg
      weak_rate_le_one step_count
  simp only at weak_bounds
  have weak_clock : step_count * weak_rate ≤
      clock_reading * (weak_rate / strong_rate) := by
    have steps_bound : (step_count : ℝ) ≤ clock_reading / strong_rate := by
      rw [le_div_iff₀ strong_rate_pos]
      exact strong_clock_reads_at_most
    calc (step_count : ℝ) * weak_rate
        ≤ clock_reading / strong_rate * weak_rate :=
          mul_le_mul_of_nonneg_right steps_bound weak_rate_nonneg
      _ = clock_reading * (weak_rate / strong_rate) := by ring
  linarith [weak_bounds.1]

/-- The error at new inputs with three directions of squared amount one: a
signal, noise, and a late signal. The signal that is left and the noise that
has been fitted both count.

PyTorch: `(1 - a) ** (2 * t) + (1 - (1 - b) ** t) ** 2 + (1 - c) ** (2 * t)` -/
noncomputable def GET_TEST_ERROR_WITH_THREE_CLOCKS
    (signal_rate noise_rate late_rate : ℝ)
    (step_count : ℕ) : ℝ :=
  GET_SHARE_LEFT signal_rate step_count ^ 2
    + (1 - GET_SHARE_LEFT noise_rate step_count) ^ 2
    + GET_SHARE_LEFT late_rate step_count ^ 2

/-- **Test error can go down, up and down again over training time.** With a
signal of rate 1, noise of rate 1/2 and a late signal of rate 1/10, the error
at new inputs is lower after one step than at the start, higher after four
steps than after one, and lower after forty steps than after four. -/
theorem test_error_can_go_down_up_and_down_again_over_training_time :
    let test_error := GET_TEST_ERROR_WITH_THREE_CLOCKS 1 (1 / 2) (1 / 10)
    test_error 1 < test_error 0
      ∧ test_error 1 < test_error 4
      ∧ test_error 40 < test_error 4 := by
  unfold_named_pieces
  unfold GET_TEST_ERROR_WITH_THREE_CLOCKS GET_SHARE_LEFT
  refine ⟨?_, ?_, ?_⟩ <;> norm_num

end StoppingTime

end SquigglyLine
