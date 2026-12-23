/-
When the error at new inputs must turn twice.

`StoppingTime.lean` gives one example of an error at new inputs that goes
down, up and down again: three directions with the rates 1, 1/2 and 1/10 and
all amounts one. This file gives a condition on the rates and the amounts
under which it must happen.

Words. Three directions: a **signal** of squared amount `signal²` with a fast
rate, **noise** of squared amount `noise²` with a middle rate, and a **late
signal** of squared amount `late²` with a slow rate. The error at new inputs
is the squared signal left plus the squared noise fitted plus the squared late
signal left. A rate is `learning_rate × strength`.

The plain English of the proof. Take two checkpoints and two small numbers,
`leftover` and `started`. At the first checkpoint at most the share `leftover`
of the signal is left, and the noise clock reads at most `started`. At the
second at most the share `leftover` of the noise is left unfitted, and the
late clock reads at most `started`. Then

* the error at the first checkpoint is at most
  `signal² leftover² + noise² started² + late²`,
* the error at the second is at least
  `noise² (1 − leftover)² + late² (1 − started)²`,
* the error at the start is `signal² + late²`, and after very many steps it is
  near `noise²`, because both signals are learned and all the noise is fitted.

So three inequalities between the amounts give the three turns: the first fall
needs `noise² started² < signal² (1 − leftover²)`, the rise needs the upper
bound of the first checkpoint to be under the lower bound of the second, and
the second fall needs the lower bound of the second checkpoint to be above
`noise²`. That is `the_error_turns_twice_when_the_checkpoints_see_the_three_clocks`.

Checkpoints of that kind exist when the clocks are far enough apart. Take for
the first `⌈log (1 / leftover) / signal_rate⌉` steps and for the second
`⌈log (1 / leftover) / noise_rate⌉` steps. The conditions become conditions on
the rates alone: `noise_rate × (log (1 / leftover) + 1) ≤ started × signal_rate`
and the same between the late and the noise rate. That is
`the_error_turns_twice_when_the_clocks_are_far_apart`.

The condition is sufficient, not necessary: the rates of the example of
`StoppingTime.lean` are closer together than it asks.
-/
import Mathlib.Analysis.SpecificLimits.Basic
import «fundamentals-strong-directions-first».«spectral-bias».StoppingTime

namespace SquigglyLine

namespace TurningTwice

open StoppingTime Filter Topology

/-- The error at new inputs with three directions: the squared signal left, the
squared noise fitted and the squared late signal left.

PyTorch: `(signal * (1 - a) ** t) ** 2 + (noise * (1 - (1 - b) ** t)) ** 2
+ (late * (1 - c) ** t) ** 2` -/
noncomputable def GET_ERROR_OF_THREE_DIRECTIONS
    (signal noise late signal_rate noise_rate late_rate : ℝ)
    (step_count : ℕ) : ℝ :=
  (signal * GET_SHARE_LEFT signal_rate step_count) ^ 2
    + (noise * (1 - GET_SHARE_LEFT noise_rate step_count)) ^ 2
    + (late * GET_SHARE_LEFT late_rate step_count) ^ 2

/-- After very many steps both signals are learned and all the noise is fitted,
so the error at new inputs tends to the squared noise. -/
theorem after_very_many_steps_the_error_is_the_squared_noise
    (signal noise late : ℝ)
    {signal_rate noise_rate late_rate : ℝ}
    (signal_rate_pos : 0 < signal_rate) (signal_rate_le_one : signal_rate ≤ 1)
    (noise_rate_pos : 0 < noise_rate) (noise_rate_le_one : noise_rate ≤ 1)
    (late_rate_pos : 0 < late_rate) (late_rate_le_one : late_rate ≤ 1) :
    Tendsto (GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate late_rate)
      atTop (𝓝 (noise ^ 2)) := by
  have dies : ∀ rate : ℝ, 0 < rate → rate ≤ 1 →
      Tendsto (fun step_count => GET_SHARE_LEFT rate step_count) atTop (𝓝 0) := by
    intro rate rate_pos rate_le_one
    unfold GET_SHARE_LEFT
    exact tendsto_pow_atTop_nhds_zero_of_lt_one (by linarith) (by linarith)
  have signal_term := ((dies signal_rate signal_rate_pos signal_rate_le_one).const_mul signal).pow 2
  have noise_term :=
    (((dies noise_rate noise_rate_pos noise_rate_le_one).const_sub 1).const_mul noise).pow 2
  have late_term := ((dies late_rate late_rate_pos late_rate_le_one).const_mul late).pow 2
  have all_terms := (signal_term.add noise_term).add late_term
  have limit : (signal * 0) ^ 2 + (noise * (1 - 0)) ^ 2 + (late * 0) ^ 2 = noise ^ 2 := by ring
  rw [limit] at all_terms
  exact all_terms

/-- **The error turns twice when the checkpoints see the three clocks.** At the
first checkpoint the signal is learned and the noise has hardly started, at the
second the noise is fitted and the late signal has hardly started. If the
amounts satisfy the three inequalities, the error at new inputs is lower at the
first checkpoint than at the start, higher at the second than at the first, and
lower again at some later step. -/
theorem the_error_turns_twice_when_the_checkpoints_see_the_three_clocks
    {signal noise late signal_rate noise_rate late_rate leftover started : ℝ}
    (signal_rate_pos : 0 < signal_rate) (signal_rate_le_one : signal_rate ≤ 1)
    (noise_rate_pos : 0 < noise_rate) (noise_rate_le_one : noise_rate ≤ 1)
    (late_rate_pos : 0 < late_rate) (late_rate_le_one : late_rate ≤ 1)
    (leftover_le_one : leftover ≤ 1) (started_le_one : started ≤ 1)
    (first_step second_step : ℕ)
    (signal_is_learned_at_first : GET_SHARE_LEFT signal_rate first_step ≤ leftover)
    (noise_has_hardly_started_at_first : first_step * noise_rate ≤ started)
    (noise_is_fitted_at_second : GET_SHARE_LEFT noise_rate second_step ≤ leftover)
    (late_has_hardly_started_at_second : second_step * late_rate ≤ started)
    (the_first_fall : noise ^ 2 * started ^ 2 < signal ^ 2 * (1 - leftover ^ 2))
    (the_rise : signal ^ 2 * leftover ^ 2 + noise ^ 2 * started ^ 2 + late ^ 2
      < noise ^ 2 * (1 - leftover) ^ 2 + late ^ 2 * (1 - started) ^ 2)
    (the_second_fall :
      noise ^ 2 < noise ^ 2 * (1 - leftover) ^ 2 + late ^ 2 * (1 - started) ^ 2) :
    let test_error :=
      GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate late_rate
    test_error first_step < test_error 0
      ∧ test_error first_step < test_error second_step
      ∧ ∃ third_step > second_step, test_error third_step < test_error second_step := by
  unfold_named_pieces
  have at_start : GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate
      late_rate 0 = signal ^ 2 + late ^ 2 := by
    unfold GET_ERROR_OF_THREE_DIRECTIONS GET_SHARE_LEFT
    simp
  have at_first : GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate
      late_rate first_step
        ≤ signal ^ 2 * leftover ^ 2 + noise ^ 2 * started ^ 2 + late ^ 2 := by
    have signal_left_nonneg := the_share_left_is_nonnegative signal_rate_le_one first_step
    have late_left_nonneg := the_share_left_is_nonnegative late_rate_le_one first_step
    have late_left_le_one : GET_SHARE_LEFT late_rate first_step ≤ 1 := by
      unfold GET_SHARE_LEFT
      exact pow_le_one₀ (by linarith) (by linarith)
    have noise_bounds := the_share_left_is_between_a_line_and_an_exponential
      noise_rate_pos.le noise_rate_le_one first_step
    simp only at noise_bounds
    have noise_fitted_le : 1 - GET_SHARE_LEFT noise_rate first_step ≤ started := by
      linarith [noise_bounds.1]
    have noise_fitted_nonneg : 0 ≤ 1 - GET_SHARE_LEFT noise_rate first_step := by
      have : GET_SHARE_LEFT noise_rate first_step ≤ 1 := by
        unfold GET_SHARE_LEFT
        exact pow_le_one₀ (by linarith) (by linarith)
      linarith
    unfold GET_ERROR_OF_THREE_DIRECTIONS
    rw [mul_pow, mul_pow, mul_pow]
    have first_term := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ signal_left_nonneg signal_is_learned_at_first 2) (sq_nonneg signal)
    have second_term := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ noise_fitted_nonneg noise_fitted_le 2) (sq_nonneg noise)
    have third_term := mul_le_mul_of_nonneg_left
      (pow_le_one₀ (n := 2) late_left_nonneg late_left_le_one) (sq_nonneg late)
    linarith
  have at_second : noise ^ 2 * (1 - leftover) ^ 2 + late ^ 2 * (1 - started) ^ 2
      ≤ GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate late_rate
          second_step := by
    have late_bounds := the_share_left_is_between_a_line_and_an_exponential
      late_rate_pos.le late_rate_le_one second_step
    simp only at late_bounds
    have late_left_ge : 1 - started ≤ GET_SHARE_LEFT late_rate second_step := by
      linarith [late_bounds.1]
    have noise_fitted_ge : 1 - leftover ≤ 1 - GET_SHARE_LEFT noise_rate second_step := by
      linarith
    unfold GET_ERROR_OF_THREE_DIRECTIONS
    rw [mul_pow, mul_pow, mul_pow]
    have second_term := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (by linarith) noise_fitted_ge 2) (sq_nonneg noise)
    have third_term := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (by linarith) late_left_ge 2) (sq_nonneg late)
    have first_term : 0 ≤ signal ^ 2 * GET_SHARE_LEFT signal_rate second_step ^ 2 := by
      positivity
    linarith
  refine ⟨?_, ?_, ?_⟩
  · rw [at_start]
    linarith
  · linarith
  · have tends := after_very_many_steps_the_error_is_the_squared_noise signal noise late
      signal_rate_pos signal_rate_le_one noise_rate_pos noise_rate_le_one
      late_rate_pos late_rate_le_one
    have limit_is_below : noise ^ 2 <
        GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate late_rate
          second_step := lt_of_lt_of_le the_second_fall at_second
    have eventually_below := tends.eventually_lt_const limit_is_below
    obtain ⟨third_step, is_below, is_later⟩ :=
      (eventually_below.and (eventually_gt_atTop second_step)).exists
    exact ⟨third_step, is_later, is_below⟩

/-- **The error turns twice when the clocks are far apart.** If the noise rate
is small against the signal rate and the late rate small against the noise
rate, and the amounts satisfy the three inequalities, then there are steps
`first < second < third` at which the error at new inputs has fallen, risen and
fallen again. -/
theorem the_error_turns_twice_when_the_clocks_are_far_apart
    {signal noise late signal_rate noise_rate late_rate leftover started : ℝ}
    (signal_rate_pos : 0 < signal_rate) (signal_rate_le_one : signal_rate ≤ 1)
    (noise_rate_pos : 0 < noise_rate) (noise_rate_le_one : noise_rate ≤ 1)
    (late_rate_pos : 0 < late_rate) (late_rate_le_one : late_rate ≤ 1)
    (leftover_pos : 0 < leftover) (leftover_le_one : leftover ≤ 1)
    (started_nonneg : 0 ≤ started) (started_le_one : started ≤ 1)
    (noise_clock_is_much_slower :
      noise_rate * (Real.log (1 / leftover) + 1) ≤ started * signal_rate)
    (late_clock_is_much_slower :
      late_rate * (Real.log (1 / leftover) + 1) ≤ started * noise_rate)
    (the_first_fall : noise ^ 2 * started ^ 2 < signal ^ 2 * (1 - leftover ^ 2))
    (the_rise : signal ^ 2 * leftover ^ 2 + noise ^ 2 * started ^ 2 + late ^ 2
      < noise ^ 2 * (1 - leftover) ^ 2 + late ^ 2 * (1 - started) ^ 2)
    (the_second_fall :
      noise ^ 2 < noise ^ 2 * (1 - leftover) ^ 2 + late ^ 2 * (1 - started) ^ 2) :
    let test_error :=
      GET_ERROR_OF_THREE_DIRECTIONS signal noise late signal_rate noise_rate late_rate
    ∃ first_step second_step third_step : ℕ,
      first_step < second_step ∧ second_step < third_step
        ∧ test_error first_step < test_error 0
        ∧ test_error first_step < test_error second_step
        ∧ test_error third_step < test_error second_step := by
  unfold_named_pieces
  have log_nonneg : 0 ≤ Real.log (1 / leftover) := by
    apply Real.log_nonneg
    rw [le_div_iff₀ leftover_pos]
    linarith
  -- a clock of the rate `rate` run for `log (1 / leftover) / rate` steps, rounded up
  have checkpoint : ∀ rate slower : ℝ, 0 < rate → rate ≤ 1 → 0 ≤ slower →
      slower * (Real.log (1 / leftover) + 1) ≤ started * rate →
      ∃ step_count : ℕ, GET_SHARE_LEFT rate step_count ≤ leftover
        ∧ step_count * slower ≤ started := by
    intro rate slower rate_pos rate_le_one slower_nonneg far_apart
    refine ⟨⌈Real.log (1 / leftover) / rate⌉₊, ?_, ?_⟩
    · have bounds := the_share_left_is_between_a_line_and_an_exponential rate_pos.le
        rate_le_one ⌈Real.log (1 / leftover) / rate⌉₊
      simp only at bounds
      have enough_steps : Real.log (1 / leftover)
          ≤ (⌈Real.log (1 / leftover) / rate⌉₊ : ℝ) * rate := by
        have := Nat.le_ceil (Real.log (1 / leftover) / rate)
        rwa [div_le_iff₀ rate_pos] at this
      have exponential_is_small :
          Real.exp (-((⌈Real.log (1 / leftover) / rate⌉₊ : ℝ) * rate)) ≤ leftover := by
        have log_of_inverse : Real.log (1 / leftover) = -Real.log leftover := by
          rw [one_div, Real.log_inv]
        calc Real.exp (-((⌈Real.log (1 / leftover) / rate⌉₊ : ℝ) * rate))
            ≤ Real.exp (Real.log leftover) := Real.exp_le_exp.mpr (by linarith)
          _ = leftover := Real.exp_log leftover_pos
      linarith [bounds.2]
    · have few_steps : (⌈Real.log (1 / leftover) / rate⌉₊ : ℝ)
          ≤ (Real.log (1 / leftover) + 1) / rate := by
        have below := (Nat.ceil_lt_add_one (div_nonneg log_nonneg rate_pos.le)).le
        have one_le : (1 : ℝ) ≤ 1 / rate := by
          rw [le_div_iff₀ rate_pos]
          linarith
        rw [add_div]
        linarith
      calc (⌈Real.log (1 / leftover) / rate⌉₊ : ℝ) * slower
          ≤ (Real.log (1 / leftover) + 1) / rate * slower :=
            mul_le_mul_of_nonneg_right few_steps slower_nonneg
        _ = slower * (Real.log (1 / leftover) + 1) / rate := by ring
        _ ≤ started := by
            rw [div_le_iff₀ rate_pos]
            exact far_apart
  obtain ⟨first_step, signal_learned, noise_not_started⟩ :=
    checkpoint signal_rate noise_rate signal_rate_pos signal_rate_le_one noise_rate_pos.le
      noise_clock_is_much_slower
  obtain ⟨second_step, noise_fitted, late_not_started⟩ :=
    checkpoint noise_rate late_rate noise_rate_pos noise_rate_le_one late_rate_pos.le
      late_clock_is_much_slower
  have turns := the_error_turns_twice_when_the_checkpoints_see_the_three_clocks
    signal_rate_pos signal_rate_le_one noise_rate_pos noise_rate_le_one
    late_rate_pos late_rate_le_one leftover_le_one started_le_one first_step second_step signal_learned noise_not_started noise_fitted
    late_not_started the_first_fall the_rise the_second_fall
  simp only at turns
  obtain ⟨first_fall, rise, third_step, is_later, second_fall⟩ := turns
  have first_is_before_second : first_step < second_step := by
    by_contra not_before
    have later : second_step ≤ first_step := not_lt.mp not_before
    have second_started : (second_step : ℝ) * noise_rate ≤ started := by
      have : (second_step : ℝ) ≤ (first_step : ℝ) := by exact_mod_cast later
      exact le_trans (mul_le_mul_of_nonneg_right this noise_rate_pos.le) noise_not_started
    have bounds := the_share_left_is_between_a_line_and_an_exponential noise_rate_pos.le
      noise_rate_le_one second_step
    simp only at bounds
    have the_two_are_apart : started < 1 - leftover := by
      by_contra not_apart
      have le_started : 1 - leftover ≤ started := not_lt.mp not_apart
      have squares : noise ^ 2 * (1 - leftover) ^ 2 ≤ noise ^ 2 * started ^ 2 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) le_started 2)
          (sq_nonneg noise)
      have late_shrinks : late ^ 2 * (1 - started) ^ 2 ≤ late ^ 2 := by
        have : (1 - started) ^ 2 ≤ 1 := pow_le_one₀ (by linarith) (by linarith)
        calc late ^ 2 * (1 - started) ^ 2 ≤ late ^ 2 * 1 :=
              mul_le_mul_of_nonneg_left this (sq_nonneg late)
          _ = late ^ 2 := mul_one _
      have signal_term : 0 ≤ signal ^ 2 * leftover ^ 2 := by positivity
      linarith
    linarith [bounds.1]
  exact ⟨first_step, second_step, third_step, first_is_before_second, is_later,
    first_fall, rise, second_fall⟩

end TurningTwice

end SquigglyLine
