/-
The penalised game, optimistic steps, running averages, and the cross-entropy
game on one point. For the page on the GAN game.

In plain English.

* **Which sequences go to zero.** Each number of a linear game on two
  numbers obeys `next = T × current - D × previous`. Let `r` and `s` be the
  two roots of `r² - T r + D`. Then `current - r × previous` is multiplied by
  `s` at each step, so the sequence goes to zero when both roots are below
  one in size. A real root of that size or more gives a start that stays.
* **The penalised game** `x y - p y² / 2`, rate `m` for the maker and `c` for
  the critic: `T = 2 - c p` and `D = 1 - c p + m c`. The roots are inside the
  unit disc exactly when `1 - T + D > 0`, `1 + T + D > 0` and `D < 1`. These
  read `m c > 0`, `c (2 p - m) < 4` and `m < p`.
* **Optimism** steps with `2 × new slope - old slope`. In one complex number
  `z = x + i y` it reads `z_next = (1 + 2 i rate) z - i rate z_previous`. Both
  roots are inside the unit disc exactly when `3 rate² < 1` and the rate is
  not zero.
* **Running averages.** The sum of the critic's numbers is the distance the
  maker has moved, over the rate, and the other way round. Taking turns the
  players stay bounded, so the averages fall like one over the number of
  steps. Stepping together the players move out geometrically, so the averages
  grow without limit.
* **The cross-entropy game on one point.** At rest the step has the
  derivative of the penalised game at half the rate. So with a penalty above a
  quarter of the rate the real game, started near rest, goes to rest.

Theorems:
* `penalised_game_converges_from_every_start_exactly_when_the_penalty_beats_both_rates`
* `optimistic_steps_converge_from_every_start_exactly_when_three_rate_squared_is_below_one`
* `when_the_players_take_turns_the_running_averages_tend_to_rest`
* `when_the_players_step_together_the_running_averages_leave_rest`
* `the_cross_entropy_game_has_at_rest_the_derivative_of_the_penalised_game_at_half_the_rate`
* `without_a_penalty_the_linearised_cross_entropy_game_moves_outward`
* `a_cross_entropy_game_with_a_penalty_above_a_quarter_of_the_rate_comes_to_rest_from_nearby`
-/
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Analysis.SpecialFunctions.Sigmoid
import Mathlib.Analysis.Calculus.FDeriv.Pow
import Mathlib.Analysis.Calculus.FDeriv.Prod
import Mathlib.Analysis.Calculus.FDeriv.Mul
import «connection-to-regularisation-losses-and-games».«gan-game».GanStepRules

namespace SquigglyLine

open Filter Topology Real

/-! ### Which sequences go to zero -/

/-- A sequence with `z (n+2) = (r + s) z (n+1) - r s z n` goes to zero when
both roots are below one in size. -/
theorem second_order_sequence_with_small_roots_goes_to_zero
    {r s : ℂ}
    (first_root_small : ‖r‖ < 1)
    (second_root_small : ‖s‖ < 1)
    (z : ℕ → ℂ)
    (recurrence : ∀ n, z (n + 2) = (r + s) * z (n + 1) - r * s * z n) :
    Tendsto z atTop (𝓝 0) := by
  set q : ℝ := max (max ‖r‖ ‖s‖) (1 / 2) with q_def
  have q_pos : 0 < q := lt_of_lt_of_le (by norm_num) (le_max_right _ _)
  have q_lt_one : q < 1 := max_lt (max_lt first_root_small second_root_small) (by norm_num)
  have r_le : ‖r‖ ≤ q := (le_max_left _ _).trans (le_max_left _ _)
  have s_le : ‖s‖ ≤ q := (le_max_right _ _).trans (le_max_left _ _)
  set w0 := z 1 - r * z 0 with w0_def
  have rest (n : ℕ) : z (n + 1) - r * z n = s ^ n * w0 := by
    induction n with
    | zero => simp [w0_def]
    | succ n earlier =>
      rw [recurrence, pow_succ]
      linear_combination s * earlier
  have bound (n : ℕ) : ‖z n‖ ≤ q ^ n * ‖z 0‖ + (n * q ^ n) * (‖w0‖ / q) := by
    induction n with
    | zero => simp
    | succ n earlier =>
      have next : z (n + 1) = r * z n + s ^ n * w0 := by
        linear_combination rest n
      calc ‖z (n + 1)‖ ≤ ‖r‖ * ‖z n‖ + ‖s‖ ^ n * ‖w0‖ := by
            rw [next]
            refine (norm_add_le _ _).trans (le_of_eq ?_)
            rw [norm_mul, norm_mul, norm_pow]
        _ ≤ q * (q ^ n * ‖z 0‖ + (n * q ^ n) * (‖w0‖ / q)) + q ^ n * ‖w0‖ := by
            gcongr
        _ = q ^ (n + 1) * ‖z 0‖ + (((n + 1 : ℕ) : ℝ) * q ^ (n + 1)) * (‖w0‖ / q) := by
            push_cast
            field_simp
            ring
  have first := tendsto_pow_atTop_nhds_zero_of_lt_one q_pos.le q_lt_one
  have second := tendsto_self_mul_const_pow_of_lt_one q_pos.le q_lt_one
  have limit := (first.mul_const ‖z 0‖).add (second.mul_const (‖w0‖ / q))
  rw [zero_mul, zero_mul, add_zero] at limit
  exact squeeze_zero_norm bound limit

/-- The two roots of `r² - trace r + determinant`. -/
theorem two_roots_of_a_quadratic
    (trace determinant : ℂ) :
    ∃ r s : ℂ, r + s = trace ∧ r * s = determinant := by
  obtain ⟨square_root, is_root⟩ :=
    IsAlgClosed.exists_pow_nat_eq (trace ^ 2 - 4 * determinant) two_pos
  refine ⟨(trace + square_root) / 2, (trace - square_root) / 2, by ring, ?_⟩
  linear_combination (-1 / 4 : ℂ) * is_root

/-- **Jury's test, one direction.** With `1 - T + D > 0`, `1 + T + D > 0` and
`D < 1`, every root of `r² - T r + D` is below one in size. -/
theorem every_root_is_below_one_in_size_under_the_three_conditions
    {trace determinant : ℝ}
    (at_one : 0 < 1 - trace + determinant)
    (at_minus_one : 0 < 1 + trace + determinant)
    (determinant_below_one : determinant < 1)
    {r : ℂ}
    (is_root : r ^ 2 - trace * r + determinant = 0) :
    ‖r‖ < 1 := by
  have real_part := congrArg Complex.re is_root
  have imaginary_part := congrArg Complex.im is_root
  simp only [sq, Complex.add_re, Complex.sub_re, Complex.mul_re, Complex.ofReal_re,
    Complex.ofReal_im, Complex.zero_re, zero_mul, sub_zero] at real_part
  simp only [sq, Complex.add_im, Complex.sub_im, Complex.mul_im, Complex.ofReal_re,
    Complex.ofReal_im, Complex.zero_im, zero_mul, add_zero] at imaginary_part
  have size : ‖r‖ ^ 2 = r.re ^ 2 + r.im ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    ring
  have squared_below_one : ‖r‖ ^ 2 < 1 := by
    rw [size]
    by_cases is_real : r.im = 0
    · rw [is_real] at real_part ⊢
      have above : -1 < r.re := by
        by_contra below
        rw [not_lt] at below
        nlinarith [mul_nonneg (show 0 ≤ -1 - r.re by linarith)
          (show 0 ≤ 1 - r.re + trace by linarith)]
      have below : r.re < 1 := by
        by_contra beyond
        rw [not_lt] at beyond
        nlinarith [mul_nonneg (show 0 ≤ r.re - 1 by linarith)
          (show 0 ≤ r.re + 1 - trace by linarith)]
      nlinarith
    · have twice : 2 * r.re = trace := by
        have : r.im * (2 * r.re - trace) = 0 := by linear_combination imaginary_part
        rcases mul_eq_zero.mp this with zero | zero
        · exact absurd zero is_real
        · linarith
      have : r.re ^ 2 + r.im ^ 2 = determinant := by
        linear_combination -real_part + r.re * twice
      linarith
  nlinarith [norm_nonneg r]

/-! ### The penalised game -/

/-- One simultaneous step of the game with payoff `x y - penalty y² / 2`. -/
def TAKE_PENALISED_STEP
    (maker_rate critic_rate penalty : ℝ)
    (state : PlayerNumbers) : PlayerNumbers :=
  (state.1 - maker_rate * state.2,
    state.2 + critic_rate * (state.1 - penalty * state.2))

/-- **The penalised game converges exactly when `m < penalty` and
`c (2 penalty - m) < 4`.** -/
theorem penalised_game_converges_from_every_start_exactly_when_the_penalty_beats_both_rates
    {maker_rate critic_rate : ℝ}
    (maker_rate_pos : 0 < maker_rate)
    (critic_rate_pos : 0 < critic_rate)
    (penalty : ℝ) :
    let step := TAKE_PENALISED_STEP maker_rate critic_rate penalty
    let converges := ∀ start : PlayerNumbers,
      Tendsto (fun step_count => step^[step_count] start) atTop (𝓝 0)
    converges ↔ maker_rate < penalty ∧ critic_rate * (2 * penalty - maker_rate) < 4 := by
  intro step converges
  set trace := 2 - critic_rate * penalty with trace_def
  set determinant := 1 - critic_rate * penalty + maker_rate * critic_rate with determinant_def
  have at_one : 0 < 1 - trace + determinant := by
    have := mul_pos maker_rate_pos critic_rate_pos
    simp only [trace_def, determinant_def]
    linarith
  have minus_one_is : 1 + trace + determinant
      = 4 - critic_rate * (2 * penalty - maker_rate) := by
    simp only [trace_def, determinant_def]
    ring
  have below_one_is : determinant < 1 ↔ maker_rate < penalty := by
    rw [determinant_def]
    constructor
    · intro below
      by_contra not_below
      rw [not_lt] at not_below
      nlinarith [mul_le_mul_of_nonneg_left not_below critic_rate_pos.le]
    · intro below
      nlinarith [mul_lt_mul_of_pos_left below critic_rate_pos]
  constructor
  · intro all_converge
    obtain ⟨r, s, root_sum, root_product⟩ := two_roots_of_a_quadratic trace determinant
    have each_root_small (root : ℂ) (is_root : root ^ 2 - trace * root + determinant = 0) :
        ‖root‖ < 1 := by
      -- The complex start `(m, 1 - root)` is multiplied by `root` at each step.
      set real_start : PlayerNumbers := (maker_rate, 1 - root.re)
      set imaginary_start : PlayerNumbers := (0, -root.im)
      have follows (n : ℕ) :
          (((step^[n] real_start).1 : ℂ) + Complex.I * ((step^[n] imaginary_start).1 : ℂ)
              = maker_rate * root ^ n)
            ∧ (((step^[n] real_start).2 : ℂ) + Complex.I * ((step^[n] imaginary_start).2 : ℂ)
              = (1 - root) * root ^ n) := by
        induction n with
        | zero =>
          refine ⟨by simp [real_start, imaginary_start], ?_⟩
          simp only [Function.iterate_zero, id_eq, pow_zero, mul_one, real_start,
            imaginary_start]
          push_cast
          linear_combination (-1 : ℂ) * Complex.re_add_im root
        | succ n earlier =>
          obtain ⟨first, second⟩ := earlier
          rw [trace_def, determinant_def] at is_root
          simp only [Function.iterate_succ_apply', step, TAKE_PENALISED_STEP]
          push_cast at is_root ⊢
          constructor
          · rw [pow_succ]
            linear_combination first - (maker_rate : ℂ) * second
          · rw [pow_succ]
            linear_combination (1 - (critic_rate : ℂ) * penalty) * second
              + (critic_rate : ℂ) * first + root ^ n * is_root
      have real_goes := (Complex.continuous_ofReal.tendsto _).comp
        ((continuous_fst.tendsto _).comp (all_converge real_start))
      have imaginary_goes := (Complex.continuous_ofReal.tendsto _).comp
        ((continuous_fst.tendsto _).comp (all_converge imaginary_start))
      have both := real_goes.add (imaginary_goes.const_mul Complex.I)
      simp only [Prod.fst_zero, Complex.ofReal_zero, mul_zero, add_zero] at both
      have powers : Tendsto (fun n => (maker_rate : ℂ) * root ^ n) atTop (𝓝 0) :=
        both.congr fun n => (follows n).1
      have maker_ne : (maker_rate : ℂ) ≠ 0 := by exact_mod_cast maker_rate_pos.ne'
      have alone := powers.const_mul ((maker_rate : ℂ)⁻¹)
      simp only [← mul_assoc, inv_mul_cancel₀ maker_ne, one_mul, mul_zero] at alone
      exact tendsto_pow_atTop_nhds_zero_iff_norm_lt_one.mp alone
    have r_small := each_root_small r (by rw [← root_sum, ← root_product]; ring)
    have s_small := each_root_small s (by rw [← root_sum, ← root_product]; ring)
    -- From the two roots back to the conditions.
    have product_small : |determinant| < 1 := by
      have : ‖(determinant : ℂ)‖ < 1 := by
        rw [← root_product, norm_mul]
        exact mul_lt_one_of_nonneg_of_lt_one_left (norm_nonneg _) r_small s_small.le
      simpa using this
    have minus_one : 0 < 1 + trace + determinant := by
      by_contra not_positive
      rw [not_lt] at not_positive
      -- Then there is a real root at `-1` or below.
      have discriminant : 0 ≤ trace ^ 2 - 4 * determinant := by
        nlinarith [sq_nonneg (trace + 2)]
      set x := (trace - √(trace ^ 2 - 4 * determinant)) / 2 with x_def
      have square := sq_sqrt discriminant
      have x_is_root : x ^ 2 - trace * x + determinant = 0 := by
        rw [x_def]
        linear_combination (1 / 4 : ℝ) * square
      have small := each_root_small x (by exact_mod_cast x_is_root)
      rw [Complex.norm_real, Real.norm_eq_abs, abs_lt] at small
      have trace_below : trace < 0 := by
        have := (abs_lt.mp product_small).1
        linarith
      have root_nonneg := sqrt_nonneg (trace ^ 2 - 4 * determinant)
      have : trace + 2 ≤ √(trace ^ 2 - 4 * determinant) := by
        rcases le_total (trace + 2) 0 with negative | positive
        · linarith
        · exact le_sqrt_of_sq_le (by nlinarith)
      rw [x_def] at small
      linarith [small.1]
    refine ⟨below_one_is.mp (abs_lt.mp product_small).2, ?_⟩
    linarith [minus_one_is]
  · rintro ⟨maker_below, critic_small⟩ start
    have minus_one : 0 < 1 + trace + determinant := by linarith [minus_one_is]
    have determinant_small := below_one_is.mpr maker_below
    obtain ⟨r, s, root_sum, root_product⟩ := two_roots_of_a_quadratic trace determinant
    have r_small := every_root_is_below_one_in_size_under_the_three_conditions at_one minus_one
      determinant_small (r := r) (by rw [← root_sum, ← root_product]; ring)
    have s_small := every_root_is_below_one_in_size_under_the_three_conditions at_one minus_one
      determinant_small (r := s) (by rw [← root_sum, ← root_product]; ring)
    have goes_to_zero (read : PlayerNumbers → ℝ)
        (obeys : ∀ state, read (step (step state))
          = trace * read (step state) - determinant * read state) :
        Tendsto (fun n => read (step^[n] start)) atTop (𝓝 0) := by
      have complex_limit := second_order_sequence_with_small_roots_goes_to_zero r_small s_small
        (fun n => (read (step^[n] start) : ℂ)) fun n => by
          simp only [Function.iterate_succ_apply', root_sum, root_product]
          exact_mod_cast obeys (step^[n] start)
      have back := (Complex.continuous_re.tendsto _).comp complex_limit
      simpa [Function.comp_def] using back
    have first := goes_to_zero Prod.fst fun state => by
      simp only [step, TAKE_PENALISED_STEP, trace_def, determinant_def]
      ring
    have second := goes_to_zero Prod.snd fun state => by
      simp only [step, TAKE_PENALISED_STEP, trace_def, determinant_def]
      ring
    exact first.prodMk_nhds second

/-! ### Optimism -/

/-- One optimistic step of the game `x y`: the slope used is twice the new one
less the old one. The state is the pair (where the players are, where they
were). -/
def TAKE_OPTIMISTIC_STEP
    (learning_rate : ℝ)
    (state : PlayerNumbers × PlayerNumbers) : PlayerNumbers × PlayerNumbers :=
  ((state.1.1 - learning_rate * (2 * state.1.2 - state.2.2),
    state.1.2 + learning_rate * (2 * state.1.1 - state.2.1)),
    state.1)

/-- The roots for optimism are inside the unit disc when `3 rate² < 1`. -/
theorem optimism_roots_are_below_one_in_size
    {learning_rate : ℝ}
    (rate_ne_zero : learning_rate ≠ 0)
    (rate_small : 3 * learning_rate ^ 2 < 1)
    {r : ℂ}
    (is_root : r ^ 2 - (1 + 2 * learning_rate * Complex.I) * r
      + learning_rate * Complex.I = 0) :
    ‖r‖ < 1 := by
  have real_part := congrArg Complex.re is_root
  have imaginary_part := congrArg Complex.im is_root
  simp [sq, Complex.mul_re, Complex.mul_im] at real_part imaginary_part
  have size : ‖r‖ ^ 2 = r.re ^ 2 + r.im ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    ring
  -- Put `r = (1 + 2 i rate + w) / 2`; then `w² = 1 - 4 rate²`.
  set u := 2 * r.re - 1 with u_def
  set v := 2 * r.im - 2 * learning_rate with v_def
  have difference : u ^ 2 - v ^ 2 = 1 - 4 * learning_rate ^ 2 := by
    rw [u_def, v_def]
    linear_combination 4 * real_part
  have product : u * v = 0 := by
    rw [u_def, v_def]
    linear_combination 2 * imaginary_part
  have size_in_w : 4 * ‖r‖ ^ 2 = (1 + u) ^ 2 + (2 * learning_rate + v) ^ 2 := by
    rw [size, u_def, v_def]
    ring
  have squared_below_one : ‖r‖ ^ 2 < 1 := by
    have rate_square_pos : 0 < learning_rate ^ 2 := by positivity
    rcases mul_eq_zero.mp product with u_zero | v_zero
    · rw [u_zero] at difference size_in_w
      have v_square : v ^ 2 = 4 * learning_rate ^ 2 - 1 := by linarith
      have mixed : (learning_rate * v) ^ 2 < (1 - 2 * learning_rate ^ 2) ^ 2 := by
        rw [mul_pow, v_square]
        nlinarith
      have mixed_small : |learning_rate * v| < 1 - 2 * learning_rate ^ 2 :=
        abs_lt_of_sq_lt_sq mixed (by linarith)
      have := le_abs_self (learning_rate * v)
      nlinarith
    · rw [v_zero] at difference size_in_w
      have u_square : u ^ 2 = 1 - 4 * learning_rate ^ 2 := by linarith
      have u_below : u < 1 := by nlinarith
      nlinarith
  nlinarith [norm_nonneg r]

/-- **Optimism converges exactly when `3 rate² < 1`** (and the rate is not
zero), from every pair of starting states. -/
theorem optimistic_steps_converge_from_every_start_exactly_when_three_rate_squared_is_below_one
    {learning_rate : ℝ}
    (rate_ne_zero : learning_rate ≠ 0) :
    let step := TAKE_OPTIMISTIC_STEP learning_rate
    let converges := ∀ start : PlayerNumbers × PlayerNumbers,
      Tendsto (fun step_count => (step^[step_count] start).1) atTop (𝓝 0)
    converges ↔ 3 * learning_rate ^ 2 < 1 := by
  intro step converges
  set as_complex : PlayerNumbers → ℂ := fun state => state.1 + state.2 * Complex.I
    with as_complex_def
  have complex_step (state : PlayerNumbers × PlayerNumbers) :
      as_complex (step state).1
        = (1 + 2 * learning_rate * Complex.I) * as_complex state.1
          - learning_rate * Complex.I * as_complex state.2 := by
    simp only [as_complex_def, step, TAKE_OPTIMISTIC_STEP]
    push_cast
    linear_combination
      (-(learning_rate : ℂ) * (2 * state.1.2 - state.2.2)) * Complex.I_sq
  have previous_is (state : PlayerNumbers × PlayerNumbers) : (step state).2 = state.1 := rfl
  constructor
  · intro all_converge
    by_contra too_fast
    rw [not_lt] at too_fast
    -- A root of size at least one, and a start that follows its powers.
    have discriminant : 0 ≤ 4 * learning_rate ^ 2 - 1 := by nlinarith
    set w := √(4 * learning_rate ^ 2 - 1) with w_def
    have w_square : w ^ 2 = 4 * learning_rate ^ 2 - 1 := sq_sqrt discriminant
    have w_nonneg : 0 ≤ w := sqrt_nonneg _
    obtain ⟨sign, sign_square, aligned⟩ :
        ∃ sign : ℝ, sign ^ 2 = 1 ∧ sign * learning_rate = |learning_rate| := by
      rcases le_total 0 learning_rate with positive | negative
      · exact ⟨1, by norm_num, by rw [one_mul, abs_of_nonneg positive]⟩
      · exact ⟨-1, by norm_num, by rw [neg_one_mul, abs_of_nonpos negative]⟩
    set r : ℂ := ⟨1 / 2, learning_rate + sign * w / 2⟩ with r_def
    have is_root : r ^ 2 = (1 + 2 * learning_rate * Complex.I) * r
        - learning_rate * Complex.I := by
      apply Complex.ext
      · simp [r_def, sq, Complex.mul_re, Complex.mul_im]
        linear_combination (-(w ^ 2) / 4) * sign_square + (-1 / 4 : ℝ) * w_square
      · simp [r_def, sq, Complex.mul_re, Complex.mul_im]
        ring
    have large : 1 ≤ ‖r‖ := by
      have size : ‖r‖ ^ 2 = 1 / 4 + (learning_rate + sign * w / 2) ^ 2 := by
        rw [Complex.sq_norm, Complex.normSq_apply, r_def]
        ring
      have expanded : (learning_rate + sign * w / 2) ^ 2
          = learning_rate ^ 2 + |learning_rate| * w + w ^ 2 / 4 := by
        rw [← aligned]
        linear_combination (w ^ 2 / 4) * sign_square
      have third : 1 ≤ 3 * |learning_rate| ^ 2 := by rwa [sq_abs]
      have abs_nonneg_rate := abs_nonneg learning_rate
      have w_large : |learning_rate| ^ 2 ≤ w ^ 2 := by
        rw [w_square, sq_abs]
        nlinarith
      have w_at_least : |learning_rate| ≤ w :=
        (sq_le_sq₀ abs_nonneg_rate w_nonneg).mp w_large
      have : 1 ≤ ‖r‖ ^ 2 := by
        rw [size, expanded, w_square]
        nlinarith [mul_le_mul_of_nonneg_left w_at_least abs_nonneg_rate, sq_abs learning_rate]
      nlinarith [norm_nonneg r]
    set start : PlayerNumbers × PlayerNumbers := ((r.re, r.im), (1, 0)) with start_def
    have follows (n : ℕ) :
        as_complex (step^[n] start).1 = r ^ (n + 1)
          ∧ as_complex (step^[n] start).2 = r ^ n := by
      induction n with
      | zero =>
        refine ⟨?_, by simp [as_complex_def, start_def]⟩
        simp [as_complex_def, start_def, Complex.re_add_im]
      | succ n earlier =>
        obtain ⟨now, before⟩ := earlier
        rw [Function.iterate_succ_apply']
        refine ⟨?_, by rw [previous_is, now]⟩
        rw [complex_step, now, before]
        linear_combination (-(r ^ n)) * is_root
    have goes := all_converge start
    have continuous_complex : Continuous as_complex := by
      rw [as_complex_def]
      fun_prop
    have limit := (continuous_complex.tendsto 0).comp goes
    have at_zero : as_complex 0 = 0 := by simp [as_complex_def]
    rw [at_zero] at limit
    have powers : Tendsto (fun n => r ^ (n + 1)) atTop (𝓝 0) :=
      limit.congr fun n => (follows n).1
    have small := tendsto_pow_atTop_nhds_zero_iff_norm_lt_one.mp
      ((tendsto_add_atTop_iff_nat (f := fun n => r ^ n) 1).mp powers)
    linarith
  · intro rate_small start
    obtain ⟨r, s, root_sum, root_product⟩ := two_roots_of_a_quadratic
      (1 + 2 * learning_rate * Complex.I) (learning_rate * Complex.I)
    have r_small := optimism_roots_are_below_one_in_size rate_ne_zero rate_small (r := r)
      (by rw [← root_sum, ← root_product]; ring)
    have s_small := optimism_roots_are_below_one_in_size rate_ne_zero rate_small (r := s)
      (by rw [← root_sum, ← root_product]; ring)
    have complex_limit := second_order_sequence_with_small_roots_goes_to_zero r_small s_small
      (fun n => as_complex (step^[n] start).1) fun n => by
        simp only [Function.iterate_succ_apply', root_sum, root_product]
        rw [complex_step, previous_is]
    have first := (Complex.continuous_re.tendsto _).comp complex_limit
    have second := (Complex.continuous_im.tendsto _).comp complex_limit
    simp only [Complex.zero_re, Complex.zero_im] at first second
    have both := first.prodMk_nhds second
    refine both.congr fun n => ?_
    simp [as_complex_def]

/-! ### Running averages -/

/-- The average of the states before step `step_count`, each player on its
own. -/
noncomputable def GET_RUNNING_AVERAGE
    (step : PlayerNumbers → PlayerNumbers)
    (start : PlayerNumbers)
    (step_count : ℕ) : PlayerNumbers :=
  (step_count : ℝ)⁻¹ • ∑ k ∈ Finset.range step_count, step^[k] start

/-- **Taking turns, the running averages tend to rest**, for a rate below two
in size. -/
theorem when_the_players_take_turns_the_running_averages_tend_to_rest
    {learning_rate : ℝ}
    (rate_ne_zero : learning_rate ≠ 0)
    (rate_below_two : |learning_rate| < 2)
    (start : PlayerNumbers) :
    let average := GET_RUNNING_AVERAGE (TAKE_ALTERNATING_STEP learning_rate) start
    Tendsto average atTop (𝓝 0) := by
  intro average
  set state : ℕ → PlayerNumbers :=
    fun n => (TAKE_ALTERNATING_STEP learning_rate)^[n] start with state_def
  have next (n : ℕ) : state (n + 1) = TAKE_ALTERNATING_STEP learning_rate (state n) :=
    Function.iterate_succ_apply' _ _ _
  -- The kept quantity bounds both players for ever.
  set kept := start.1 ^ 2 + start.2 ^ 2 - learning_rate * start.1 * start.2 with kept_def
  have stays (n : ℕ) : (state n).1 ^ 2 + (state n).2 ^ 2
      - learning_rate * (state n).1 * (state n).2 = kept := by
    induction n with
    | zero => rfl
    | succ n earlier =>
      rw [next]
      have once := alternating_steps_keep_a_tilted_ellipse learning_rate (state n)
      simp only at once
      rw [once, earlier]
  set reach := kept / (1 - |learning_rate| / 2) with reach_def
  have margin : 0 < 1 - |learning_rate| / 2 := by linarith
  have bounded (n : ℕ) : (state n).1 ^ 2 + (state n).2 ^ 2 ≤ reach := by
    have ellipse := tilted_ellipse_bounds_the_distance learning_rate (state n)
    simp only at ellipse
    rw [stays n] at ellipse
    rw [reach_def, le_div_iff₀' margin]
    exact ellipse
  have each_bounded (n : ℕ) : |(state n).1| ≤ √reach ∧ |(state n).2| ≤ √reach := by
    have := bounded n
    constructor
    · exact abs_le_sqrt (by nlinarith [sq_nonneg (state n).2])
    · exact abs_le_sqrt (by nlinarith [sq_nonneg (state n).1])
  have sum_of_critic (n : ℕ) :
      learning_rate * ∑ k ∈ Finset.range n, (state k).2 = (state 0).1 - (state n).1 := by
    induction n with
    | zero => simp
    | succ n earlier =>
      rw [Finset.sum_range_succ, mul_add, earlier, next]
      simp only [TAKE_ALTERNATING_STEP]
      ring
  have sum_of_maker (n : ℕ) :
      learning_rate * ∑ k ∈ Finset.range n, (state k).1
        = (state n).2 - (state 0).2 + learning_rate * ((state 0).1 - (state n).1) := by
    induction n with
    | zero => simp
    | succ n earlier =>
      rw [Finset.sum_range_succ, mul_add, earlier, next]
      simp only [TAKE_ALTERNATING_STEP]
      ring
  have over_count (total : ℕ → ℝ) (limit_size : ℝ) (small : ∀ n, |total n| ≤ limit_size) :
      Tendsto (fun n : ℕ => (n : ℝ)⁻¹ * total n) atTop (𝓝 0) := by
    refine squeeze_zero_norm (a := fun n : ℕ => limit_size / n) (fun n => ?_)
      (tendsto_const_div_atTop_nhds_zero_nat limit_size)
    rw [Real.norm_eq_abs, abs_mul, abs_inv, Nat.abs_cast, div_eq_inv_mul]
    exact mul_le_mul_of_nonneg_left (small n) (by positivity)
  have rate_size_pos : 0 < |learning_rate| := abs_pos.mpr rate_ne_zero
  have size_of_sum (read : PlayerNumbers → ℝ) (right : ℕ → ℝ) (limit_size : ℝ)
      (equation : ∀ n, learning_rate * ∑ k ∈ Finset.range n, read (state k) = right n)
      (right_small : ∀ n, |right n| ≤ limit_size) (n : ℕ) :
      |∑ k ∈ Finset.range n, read (state k)| ≤ limit_size / |learning_rate| := by
    rw [le_div_iff₀' rate_size_pos, ← abs_mul, equation]
    exact right_small n
  have critic := size_of_sum Prod.snd _ (√reach + √reach) sum_of_critic fun n =>
    (abs_sub _ _).trans (add_le_add (each_bounded 0).1 (each_bounded n).1)
  have maker := size_of_sum Prod.fst _
    (√reach + √reach + |learning_rate| * (√reach + √reach)) sum_of_maker fun n => by
      refine (abs_add_le _ _).trans (add_le_add ?_ ?_)
      · exact (abs_sub _ _).trans (add_le_add (each_bounded n).2 (each_bounded 0).2)
      · rw [abs_mul]
        exact mul_le_mul_of_nonneg_left
          ((abs_sub _ _).trans (add_le_add (each_bounded 0).1 (each_bounded n).1))
          (abs_nonneg _)
  have first := over_count _ _ maker
  have second := over_count _ _ critic
  refine (first.prodMk_nhds second).congr fun n => ?_
  refine Prod.ext ?_ ?_
  · simp [average, GET_RUNNING_AVERAGE, state_def, Prod.fst_sum]
  · simp [average, GET_RUNNING_AVERAGE, state_def, Prod.snd_sum]

/-- **Stepping together, the running averages leave rest**: their squared
distance from it grows without limit. -/
theorem when_the_players_step_together_the_running_averages_leave_rest
    {learning_rate : ℝ}
    (rate_ne_zero : learning_rate ≠ 0)
    {start : PlayerNumbers}
    (start_is_not_rest : 0 < start.1 ^ 2 + start.2 ^ 2) :
    let average := GET_RUNNING_AVERAGE (TAKE_GAME_STEP learning_rate) start
    Tendsto (fun n => (average n).1 ^ 2 + (average n).2 ^ 2) atTop atTop := by
  intro average
  set state : ℕ → PlayerNumbers :=
    fun n => (TAKE_GAME_STEP learning_rate)^[n] start with state_def
  have next (n : ℕ) : state (n + 1) = TAKE_GAME_STEP learning_rate (state n) :=
    Function.iterate_succ_apply' _ _ _
  set growth := 1 + learning_rate ^ 2 with growth_def
  set distance := start.1 ^ 2 + start.2 ^ 2 with distance_def
  have growth_above_one : 1 < growth := by
    have : 0 < learning_rate ^ 2 := by positivity
    linarith
  have size (n : ℕ) : (state n).1 ^ 2 + (state n).2 ^ 2 = growth ^ n * distance := by
    induction n with
    | zero => simp [state_def, distance_def]
    | succ n earlier =>
      rw [next, pow_succ]
      simp only [TAKE_GAME_STEP, growth_def]
      rw [growth_def] at earlier
      linear_combination (1 + learning_rate ^ 2) * earlier
  have sum_of_critic (n : ℕ) :
      learning_rate * ∑ k ∈ Finset.range n, (state k).2 = start.1 - (state n).1 := by
    induction n with
    | zero => simp [state_def]
    | succ n earlier =>
      rw [Finset.sum_range_succ, mul_add, earlier, next]
      simp only [TAKE_GAME_STEP]
      ring
  have sum_of_maker (n : ℕ) :
      learning_rate * ∑ k ∈ Finset.range n, (state k).1 = (state n).2 - start.2 := by
    induction n with
    | zero => simp [state_def]
    | succ n earlier =>
      rw [Finset.sum_range_succ, mul_add, earlier, next]
      simp only [TAKE_GAME_STEP]
      ring
  set lower : ℕ → ℝ := fun n =>
    (distance / 2 * growth ^ n - distance) / (learning_rate ^ 2 * (n : ℝ) ^ 2) with lower_def
  have above_lower : ∀ n, lower n ≤ (average n).1 ^ 2 + (average n).2 ^ 2 := by
    intro n
    rcases eq_or_ne n 0 with rfl | n_ne_zero
    · simp [lower_def, average, GET_RUNNING_AVERAGE]
    have count_ne : (n : ℝ) ≠ 0 := by exact_mod_cast n_ne_zero
    have maker : (average n).1 = ((state n).2 - start.2) / (learning_rate * n) := by
      have : (average n).1 = (n : ℝ)⁻¹ * ∑ k ∈ Finset.range n, (state k).1 := by
        simp [average, GET_RUNNING_AVERAGE, state_def, Prod.fst_sum]
      rw [this, ← sum_of_maker]
      field_simp
    have critic : (average n).2 = (start.1 - (state n).1) / (learning_rate * n) := by
      have : (average n).2 = (n : ℝ)⁻¹ * ∑ k ∈ Finset.range n, (state k).2 := by
        simp [average, GET_RUNNING_AVERAGE, state_def, Prod.snd_sum]
      rw [this, ← sum_of_critic]
      field_simp
    have together : (average n).1 ^ 2 + (average n).2 ^ 2
        = (((state n).2 - start.2) ^ 2 + (start.1 - (state n).1) ^ 2)
          / (learning_rate ^ 2 * (n : ℝ) ^ 2) := by
      rw [maker, critic]
      ring
    rw [together, lower_def]
    refine div_le_div_of_nonneg_right ?_ (by positivity)
    have := size n
    nlinarith [sq_nonneg ((state n).2 - 2 * start.2), sq_nonneg ((state n).1 - 2 * start.1)]
  refine tendsto_atTop_mono above_lower ?_
  have ratio : Tendsto (fun n : ℕ => (n : ℝ) ^ 2 / growth ^ n) atTop (𝓝 0) :=
    tendsto_pow_const_div_const_pow_of_one_lt 2 growth_above_one
  have ratio_positive : Tendsto (fun n : ℕ => (n : ℝ) ^ 2 / growth ^ n) atTop (𝓝[>] 0) := by
    refine tendsto_nhdsWithin_iff.mpr ⟨ratio, ?_⟩
    filter_upwards [eventually_ge_atTop 1] with n at_least_one
    have : (0 : ℝ) < n := by exact_mod_cast at_least_one
    have : 0 < growth := by linarith
    exact Set.mem_Ioi.mpr (by positivity)
  have blows_up : Tendsto (fun n : ℕ => growth ^ n / (n : ℝ) ^ 2) atTop atTop := by
    refine ratio_positive.inv_tendsto_nhdsGT_zero.congr fun n => ?_
    simp [inv_div]
  have small : Tendsto (fun n : ℕ => distance / (n : ℝ) ^ 2) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop
      ((tendsto_pow_atTop two_ne_zero).comp tendsto_natCast_atTop_atTop)
  have rate_square_pos : 0 < learning_rate ^ 2 := by positivity
  have total := tendsto_atTop_add_right_of_le' atTop (-distance)
    (blows_up.const_mul_atTop (show 0 < distance / 2 by linarith))
    ((small.neg).eventually (eventually_ge_nhds (show -distance < -0 by linarith)))
  refine (total.atTop_div_const rate_square_pos).congr fun n => ?_
  simp only [lower_def]
  ring

/-! ### The cross-entropy game on one point -/

/-- One simultaneous step of the cross-entropy game with one made point at the
maker's number `x`, the real point at zero, the critic's score `y × input`,
and a penalty `penalty × y² / 2` on the critic. -/
noncomputable def TAKE_CROSS_ENTROPY_GAME_STEP
    (learning_rate penalty : ℝ)
    (state : PlayerNumbers) : PlayerNumbers :=
  (state.1 + learning_rate * (sigmoid (-(state.1 * state.2)) * state.2),
    state.2 - learning_rate
      * (sigmoid (state.1 * state.2) * state.1 + penalty * state.2))

/-- The slopes the step follows are those of the two cross-entropy losses:
`-log (sigmoid score)` for the maker, `-log (1 - sigmoid score) + penalty
× y² / 2` for the critic. -/
theorem cross_entropy_game_step_follows_the_slopes_of_the_two_losses
    (penalty x y : ℝ) :
    HasDerivAt (fun maker => -log (sigmoid (maker * y)))
        (-(sigmoid (-(x * y)) * y)) x
      ∧ HasDerivAt (fun critic => -log (1 - sigmoid (x * critic)) + penalty * critic ^ 2 / 2)
        (sigmoid (x * y) * x + penalty * y) y := by
  constructor
  · have score : HasDerivAt (fun maker : ℝ => maker * y) y x := by
      simpa using (hasDerivAt_id x).mul_const y
    have share := (hasDerivAt_sigmoid (x * y)).comp x score
    have logged := (share.log (sigmoid_pos _).ne').neg
    refine logged.congr_deriv ?_
    have := (sigmoid_pos (x * y)).ne'
    simp only [Function.comp_apply, sigmoid_neg]
    field_simp
  · have score : HasDerivAt (fun critic : ℝ => x * critic) x y := by
      simpa using (hasDerivAt_id y).const_mul x
    have share := (hasDerivAt_sigmoid (x * y)).comp y score
    have other : 1 - sigmoid (x * y) ≠ 0 := by
      have := sigmoid_lt_one (x * y)
      linarith
    have logged := ((share.const_sub 1).log other).neg
    have squared := (((hasDerivAt_pow 2 y).const_mul penalty).div_const 2)
    refine (logged.add squared).congr_deriv ?_
    simp only [Function.comp_apply]
    field_simp
    ring

/-- **At rest the derivative is that of the penalised game** with both rates
halved and the penalty doubled, with the critic's sign turned round. -/
theorem the_cross_entropy_game_has_at_rest_the_derivative_of_the_penalised_game_at_half_the_rate
    (learning_rate penalty : ℝ) :
    ∃ derivative : PlayerNumbers →L[ℝ] PlayerNumbers,
      HasFDerivAt (TAKE_CROSS_ENTROPY_GAME_STEP learning_rate penalty) derivative 0
        ∧ ∀ change : PlayerNumbers,
          derivative change
            = (change.1 + learning_rate / 2 * change.2,
              change.2 - learning_rate * (change.1 / 2 + penalty * change.2)) := by
  have first : HasFDerivAt (fun state : PlayerNumbers => state.1)
      (ContinuousLinearMap.fst ℝ ℝ ℝ) 0 := hasFDerivAt_fst
  have second : HasFDerivAt (fun state : PlayerNumbers => state.2)
      (ContinuousLinearMap.snd ℝ ℝ ℝ) 0 := hasFDerivAt_snd
  have score := first.mul second
  have share_of (inner : PlayerNumbers → ℝ) (inner_derivative : PlayerNumbers →L[ℝ] ℝ)
      (has : HasFDerivAt inner inner_derivative 0) (at_rest : inner 0 = 0) :
      HasFDerivAt (fun state => sigmoid (inner state))
        (((1 : ℝ) / 4) • inner_derivative) 0 := by
    have outer := hasDerivAt_sigmoid (inner 0)
    rw [at_rest, sigmoid_zero] at outer
    have quarter : (2 : ℝ)⁻¹ * (1 - 2⁻¹) = 1 / 4 := by norm_num
    rw [quarter] at outer
    rw [← at_rest] at outer
    exact outer.comp_hasFDerivAt 0 has
  have maker_share := share_of _ _ score.neg (by simp)
  have critic_share := share_of _ _ score (by simp)
  have whole := (first.add ((maker_share.mul second).const_mul learning_rate)).prodMk
    (second.sub (((critic_share.mul first).add (second.const_mul penalty)).const_mul
      learning_rate))
  refine ⟨_, whole, fun change => ?_⟩
  ext <;> simp [sigmoid_zero] <;> ring

/-- **With no penalty the linearised game moves outward** by the factor
`1 + rate² / 4` in squared distance. -/
theorem without_a_penalty_the_linearised_cross_entropy_game_moves_outward
    (learning_rate : ℝ)
    (state : PlayerNumbers) :
    let stepped := TAKE_PENALISED_STEP (learning_rate / 2) (learning_rate / 2) 0 state
    stepped.1 ^ 2 + stepped.2 ^ 2
      = (1 + learning_rate ^ 2 / 4) * (state.1 ^ 2 + state.2 ^ 2) := by
  intro stepped
  simp only [stepped, TAKE_PENALISED_STEP]
  ring

/-- **A penalty above `rate / 4` brings the real game to rest**, from any
start near enough. The second condition, `rate / 2 × (4 penalty - rate / 2) <
4`, holds for all small rates. -/
theorem a_cross_entropy_game_with_a_penalty_above_a_quarter_of_the_rate_comes_to_rest_from_nearby
    {learning_rate penalty : ℝ}
    (rate_pos : 0 < learning_rate)
    (penalty_above : learning_rate / 4 < penalty)
    (rate_small : learning_rate / 2 * (4 * penalty - learning_rate / 2) < 4) :
    ∀ᶠ start in 𝓝 (0 : PlayerNumbers),
      Tendsto (fun step_count =>
        (TAKE_CROSS_ENTROPY_GAME_STEP learning_rate penalty)^[step_count] start)
        atTop (𝓝 0) := by
  set game := TAKE_CROSS_ENTROPY_GAME_STEP learning_rate penalty with game_def
  obtain ⟨derivative, has_derivative, values⟩ :=
    the_cross_entropy_game_has_at_rest_the_derivative_of_the_penalised_game_at_half_the_rate
      learning_rate penalty
  have half_rate : 0 < learning_rate / 2 := by linarith
  have linear_converges :=
    (penalised_game_converges_from_every_start_exactly_when_the_penalty_beats_both_rates
      half_rate half_rate (2 * penalty)).mpr ⟨by linarith, by
        have : 2 * (2 * penalty) - learning_rate / 2 = 4 * penalty - learning_rate / 2 := by
          ring
        rw [this]
        exact rate_small⟩
  -- The derivative is the penalised step with the critic's sign turned round.
  set turn : PlayerNumbers → PlayerNumbers := fun state => (state.1, -state.2) with turn_def
  have turned (n : ℕ) (state : PlayerNumbers) :
      (derivative ^ n) state
        = turn ((TAKE_PENALISED_STEP (learning_rate / 2) (learning_rate / 2)
            (2 * penalty))^[n] (turn state)) := by
    induction n with
    | zero => simp [turn_def]
    | succ n earlier =>
      rw [pow_succ', mul_apply_eq_comp, earlier, Function.iterate_succ_apply',
        values]
      refine Prod.ext ?_ ?_ <;> simp only [turn_def, TAKE_PENALISED_STEP] <;> ring
  have powers_go (state : PlayerNumbers) :
      Tendsto (fun n => (derivative ^ n) state) atTop (𝓝 0) := by
    have turn_continuous : Continuous turn := by
      rw [turn_def]
      fun_prop
    have limit := (turn_continuous.tendsto 0).comp (linear_converges (turn state))
    have at_zero : turn 0 = 0 := by simp [turn_def]
    rw [at_zero] at limit
    exact limit.congr fun n => (turned n state).symm
  -- So some power of the derivative shrinks every vector.
  obtain ⟨block, block_small⟩ : ∃ block : ℕ, ‖derivative ^ block‖ < 1 := by
    have one := (powers_go (1, 0)).norm
    have other := (powers_go (0, 1)).norm
    rw [norm_zero] at one other
    have sum_goes := one.add other
    rw [add_zero] at sum_goes
    obtain ⟨block, small⟩ :=
      (sum_goes.eventually_lt_const (show (0 : ℝ) < 1 / 2 by norm_num)).exists
    refine ⟨block, lt_of_le_of_lt (ContinuousLinearMap.opNorm_le_bound _ (by positivity)
      fun vector => ?_) (show (1 : ℝ) / 2 < 1 by norm_num)⟩
    have split : vector = vector.1 • ((1, 0) : PlayerNumbers) + vector.2 • (0, 1) := by
      ext <;> simp
    have bound_one : |vector.1| ≤ ‖vector‖ := norm_fst_le vector
    have bound_two : |vector.2| ≤ ‖vector‖ := norm_snd_le vector
    calc ‖(derivative ^ block) vector‖
        ≤ |vector.1| * ‖(derivative ^ block) (1, 0)‖
          + |vector.2| * ‖(derivative ^ block) (0, 1)‖ := by
          conv_lhs => rw [split]
          rw [map_add, map_smul, map_smul]
          refine (norm_add_le _ _).trans (le_of_eq ?_)
          rw [norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs]
      _ ≤ ‖vector‖ * ‖(derivative ^ block) (1, 0)‖
          + ‖vector‖ * ‖(derivative ^ block) (0, 1)‖ := by gcongr
      _ ≤ 1 / 2 * ‖vector‖ := by
          have := mul_le_mul_of_nonneg_left small.le (norm_nonneg vector)
          linarith
  have rest : game 0 = 0 := by
    rw [game_def]
    simp [TAKE_CROSS_ENTROPY_GAME_STEP]
  have block_derivative : HasFDerivAt game^[block] (derivative ^ block) 0 :=
    has_derivative.iterate rest block
  have block_rest : game^[block] 0 = 0 := Function.iterate_fixed rest block
  -- Near rest one block multiplies the size by a factor below one.
  obtain ⟨factor, above, below_one⟩ := exists_between block_small
  have factor_nonneg : 0 ≤ factor := (norm_nonneg _).trans above.le
  have near : ∀ᶠ state in 𝓝 (0 : PlayerNumbers), ‖game^[block] state‖ ≤ factor * ‖state‖ := by
    have little := (hasFDerivAt_iff_isLittleO_nhds_zero.mp block_derivative).def
      (sub_pos.mpr above)
    filter_upwards [little] with state small
    rw [zero_add, block_rest, sub_zero] at small
    calc ‖game^[block] state‖
        ≤ ‖game^[block] state - (derivative ^ block) state‖ + ‖(derivative ^ block) state‖ := by
          have := norm_add_le (game^[block] state - (derivative ^ block) state)
            ((derivative ^ block) state)
          rwa [sub_add_cancel] at this
      _ ≤ (factor - ‖derivative ^ block‖) * ‖state‖ + ‖derivative ^ block‖ * ‖state‖ :=
          add_le_add small ((derivative ^ block).le_opNorm state)
      _ = factor * ‖state‖ := by ring
  have block_positive : 0 < block := by
    rcases Nat.eq_zero_or_pos block with zero | positive
    · rw [zero, pow_zero, ContinuousLinearMap.one_def, ContinuousLinearMap.norm_id] at block_small
      exact absurd block_small (lt_irrefl _)
    · exact positive
  obtain ⟨radius, radius_pos, inside⟩ := Metric.eventually_nhds_iff.mp near
  refine Metric.eventually_nhds_iff.mpr ⟨radius, radius_pos, fun start start_near => ?_⟩
  rw [dist_zero_right] at start_near
  have blocks (count : ℕ) :
      ‖(game^[block])^[count] start‖ ≤ factor ^ count * ‖start‖ := by
    induction count with
    | zero => simp
    | succ count earlier =>
      have still_inside : ‖(game^[block])^[count] start‖ < radius :=
        lt_of_le_of_lt (earlier.trans (mul_le_of_le_one_left (norm_nonneg _)
          (pow_le_one₀ factor_nonneg below_one.le))) start_near
      rw [Function.iterate_succ_apply', pow_succ', mul_assoc]
      exact (inside (by rwa [dist_zero_right])).trans
        (mul_le_mul_of_nonneg_left earlier factor_nonneg)
  have block_starts : Tendsto (fun count => (game^[block])^[count] start) atTop (𝓝 0) := by
    refine squeeze_zero_norm blocks ?_
    have := (tendsto_pow_atTop_nhds_zero_of_lt_one factor_nonneg below_one).mul_const ‖start‖
    rwa [zero_mul] at this
  have game_continuous : Continuous game := by
    rw [game_def]
    unfold TAKE_CROSS_ENTROPY_GAME_STEP
    have := continuous_sigmoid
    fun_prop
  have each_offset (offset : ℕ) :
      Tendsto (fun count => game^[offset] ((game^[block])^[count] start)) atTop (𝓝 0) := by
    have limit := ((game_continuous.iterate offset).tendsto 0).comp block_starts
    rwa [Function.iterate_fixed rest offset] at limit
  rw [Metric.tendsto_atTop]
  intro wanted wanted_pos
  have all_offsets : ∀ᶠ count in atTop, ∀ offset ∈ Finset.range block,
      dist (game^[offset] ((game^[block])^[count] start)) 0 < wanted := by
    rw [eventually_all_finset]
    exact fun offset _ => (each_offset offset).eventually (Metric.ball_mem_nhds 0 wanted_pos)
  obtain ⟨first_count, from_then⟩ := eventually_atTop.mp all_offsets
  refine ⟨block * first_count, fun step_count late => ?_⟩
  have split : game^[step_count] start
      = game^[step_count % block] ((game^[block])^[step_count / block] start) := by
    rw [← Function.iterate_mul, ← Function.iterate_add_apply, Nat.mod_add_div]
  rw [split]
  refine from_then _ ?_ _ (Finset.mem_range.mpr (Nat.mod_lt _ block_positive))
  exact (Nat.le_div_iff_mul_le block_positive).mpr (by rwa [mul_comm])

end SquigglyLine
