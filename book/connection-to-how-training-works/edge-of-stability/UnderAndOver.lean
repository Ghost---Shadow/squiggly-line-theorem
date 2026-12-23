/-
# Under the momentum edge, and over the edge of the balanced model

**Under the momentum edge every state dies.** A step with momentum `β` along a
direction of rate `q = learning_rate × strength` makes the errors obey
`e₂ = turn × e₁ - β × e₀` with `turn = 1 + β - q`. Let `r` and `s` be the two
complex roots of `z² = turn × z - β`. If `|β| < 1` and `0 < q < 2 (1 + β)`, both
have size below one: a real root is between `-1` and `1` (the theorem on real
growth factors), and a root that is not real comes with its mirror image, so its
squared size is their product `β`. Then `e₁ - r e₀` is multiplied by `s` at every
step, so it dies as `s ^ t`, and `e` obeys `e_next = r e + (something that dies
geometrically)`, so it dies too.

**Over the edge the balanced model swaps two points.** With both weights equal to
`a`, a step sends `a` to `a (1 + learning_rate (label - a²))`. When
`learning_rate × label > 1`, take `S = √(label + 3 / learning_rate)` and
`D = √(label - 1 / learning_rate)`, and the points `p = (S - D) / 2` and
`q = (S + D) / 2`. Then `p q = 1 / learning_rate` and
`p² + q² = label + 1 / learning_rate`, so a step sends `p` to
`p × learning_rate × q² = q`, and `q` to `p`.
-/
import «connection-to-how-training-works».«edge-of-stability».ProductModel
import «fundamentals-strong-directions-first».«spectral-bias».Optimisers
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Analysis.Complex.Polynomial.Basic

namespace SquigglyLine

namespace EdgeLimits

open Filter SquigglyLine.ProductModel
open scoped Topology

/-- A sequence that is `r` times itself plus a term that dies geometrically,
with both rates of size at most `ρ < 1`, dies. -/
theorem a_sequence_fed_by_a_dying_geometric_term_dies
    (r s c : ℂ) (x : ℕ → ℂ) (ρ : ℝ) (ρ_under_one : ρ < 1)
    (r_small : ‖r‖ ≤ ρ) (s_small : ‖s‖ ≤ ρ) (ρ_pos : 0 < ρ)
    (each_step : ∀ t, x (t + 1) = r * x t + c * s ^ t) :
    Tendsto x atTop (𝓝 0) := by
  have bound : ∀ t : ℕ,
      ‖x t‖ ≤ ρ ^ t * ‖x 0‖ + ‖c‖ / ρ * ((t : ℝ) * ρ ^ t) := by
    intro t
    induction t with
    | zero => simp
    | succ t so_far =>
        have next : ‖x (t + 1)‖ ≤ ρ * ‖x t‖ + ‖c‖ * ρ ^ t := by
          rw [each_step]
          refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
          · rw [norm_mul]
            exact mul_le_mul_of_nonneg_right r_small (norm_nonneg _)
          · rw [norm_mul, norm_pow]
            exact mul_le_mul_of_nonneg_left
              (pow_le_pow_left₀ (norm_nonneg _) s_small t) (norm_nonneg _)
        refine next.trans ?_
        have scaled := mul_le_mul_of_nonneg_left so_far ρ_pos.le
        have same : ρ * (ρ ^ t * ‖x 0‖ + ‖c‖ / ρ * ((t : ℝ) * ρ ^ t)) + ‖c‖ * ρ ^ t
            = ρ ^ (t + 1) * ‖x 0‖ + ‖c‖ / ρ * (((t + 1 : ℕ) : ℝ) * ρ ^ (t + 1)) := by
          push_cast
          rw [pow_succ]
          field_simp
          ring
        linarith
  have dies : Tendsto (fun t : ℕ => ρ ^ t * ‖x 0‖ + ‖c‖ / ρ * ((t : ℝ) * ρ ^ t))
      atTop (𝓝 0) := by
    have geometric := (tendsto_pow_atTop_nhds_zero_of_lt_one ρ_pos.le ρ_under_one).mul_const ‖x 0‖
    have weighted :=
      (tendsto_self_mul_const_pow_of_lt_one ρ_pos.le ρ_under_one).const_mul (‖c‖ / ρ)
    simpa using geometric.add weighted
  exact squeeze_zero_norm bound dies

/-- **Under the momentum edge every state tends to zero.** -/
theorem under_the_momentum_edge_every_state_tends_to_zero
    (learning_rate momentum strength : ℝ)
    (the_momentum_is_above_minus_one : -1 < momentum)
    (the_momentum_is_under_one : momentum < 1)
    (the_step_is_positive : 0 < learning_rate * strength)
    (under_the_edge : learning_rate * strength < 2 * (1 + momentum))
    (state : MomentumState) :
    Tendsto (fun step_count =>
        (TAKE_MOMENTUM_STEP learning_rate momentum strength)^[step_count] state)
      atTop (𝓝 (0, 0)) := by
  set turn := 1 + momentum - learning_rate * strength with turn_def
  set run := fun t =>
    (TAKE_MOMENTUM_STEP learning_rate momentum strength)^[t] state with run_def
  -- The two complex growth factors.
  obtain ⟨root, root_of⟩ := IsAlgClosed.exists_pow_nat_eq
    (((turn : ℂ) ^ 2 - 4 * (momentum : ℂ))) (n := 2) two_pos
  set r : ℂ := ((turn : ℂ) + root) / 2 with r_def
  set s : ℂ := ((turn : ℂ) - root) / 2 with s_def
  have sum_of_roots : r + s = turn := by rw [r_def, s_def]; ring
  have product_of_roots : r * s = momentum := by
    rw [r_def, s_def]; linear_combination (-(1 : ℂ) / 4) * root_of
  have each_is_a_root : ∀ z : ℂ, z = r ∨ z = s →
      z ^ 2 - (turn : ℂ) * z + (momentum : ℂ) = 0 := by
    rintro z (rfl | rfl) <;>
      rw [← sum_of_roots, ← product_of_roots] <;> ring
  have each_is_small : ∀ z : ℂ, z = r ∨ z = s → ‖z‖ < 1 := by
    intro z which
    have equation := each_is_a_root z which
    by_cases real : z.im = 0
    · have as_real : z = (z.re : ℂ) := Complex.ext (by simp) (by simp [real])
      rw [as_real] at equation
      have real_equation : z.re ^ 2 = turn * z.re - momentum := by
        have : z.re ^ 2 - turn * z.re + momentum = 0 := by exact_mod_cast equation
        linarith
      have inside := under_the_momentum_edge_every_real_growth_factor_is_between_minus_one_and_one
        the_momentum_is_under_one the_step_is_positive under_the_edge real_equation
      rw [as_real, Complex.norm_real, Real.norm_eq_abs, abs_lt]
      exact inside
    · have imaginary := congrArg Complex.im equation
      have real_part := congrArg Complex.re equation
      simp only [sq, Complex.add_im, Complex.sub_im, Complex.mul_im, Complex.ofReal_re,
        Complex.ofReal_im, zero_mul, add_zero, Complex.zero_im] at imaginary
      simp only [sq, Complex.add_re, Complex.sub_re, Complex.mul_re, Complex.ofReal_re,
        Complex.ofReal_im, zero_mul, sub_zero, Complex.zero_re] at real_part
      have twice : 2 * z.re = turn := by
        have : z.im * (2 * z.re - turn) = 0 := by linear_combination imaginary
        rcases mul_eq_zero.mp this with h | h
        · exact absurd h real
        · linarith
      have size : Complex.normSq z = momentum := by
        rw [Complex.normSq_apply]
        linear_combination (-1 : ℝ) * real_part + z.re * twice
      have squared : ‖z‖ ^ 2 < 1 := by
        rw [Complex.sq_norm, size]; exact the_momentum_is_under_one
      nlinarith [norm_nonneg z]
  set ρ := max (max ‖r‖ ‖s‖) (1 / 2) with ρ_def
  have ρ_under_one : ρ < 1 :=
    max_lt (max_lt (each_is_small r (Or.inl rfl)) (each_is_small s (Or.inr rfl)))
      (by norm_num)
  have ρ_pos : 0 < ρ := lt_of_lt_of_le (by norm_num) (le_max_right _ _)
  have r_small : ‖r‖ ≤ ρ := (le_max_left _ _).trans (le_max_left _ _)
  have s_small : ‖s‖ ≤ ρ := (le_max_right _ _).trans (le_max_left _ _)
  -- The errors as complex numbers.
  set error : ℕ → ℂ := fun t => ((run t).2 : ℂ) with error_def
  have next : ∀ t, run (t + 1)
      = TAKE_MOMENTUM_STEP learning_rate momentum strength (run t) := fun t => by
    simp only [run_def, Function.iterate_succ_apply']
  have shifted : ∀ t, error (t + 1) = ((run t).1 : ℂ) := fun t => by
    simp only [error_def, next, TAKE_MOMENTUM_STEP]
  have recursion : ∀ t, error (t + 2) = (turn : ℂ) * error (t + 1) - momentum * error t := by
    intro t
    rw [shifted (t + 1), shifted t, next]
    simp only [error_def, TAKE_MOMENTUM_STEP, ← turn_def]
    push_cast
    ring
  have gap : ∀ t, error (t + 1) - r * error t = (error 1 - r * error 0) * s ^ t := by
    intro t
    induction t with
    | zero => simp
    | succ t so_far =>
        have one_more : error (t + 1 + 1) - r * error (t + 1)
            = s * (error (t + 1) - r * error t) := by
          rw [recursion t, ← sum_of_roots, ← product_of_roots]; ring
        rw [one_more, so_far, pow_succ]; ring
  have error_dies : Tendsto error atTop (𝓝 0) :=
    a_sequence_fed_by_a_dying_geometric_term_dies r s (error 1 - r * error 0) error ρ
      ρ_under_one r_small s_small ρ_pos fun t => by
        rw [← gap t]; ring
  have older_dies : Tendsto (fun t => (run t).2) atTop (𝓝 0) := by
    have := (Complex.continuous_re.tendsto 0).comp error_dies
    simpa only [Function.comp_def, error_def, Complex.ofReal_re, Complex.zero_re] using this
  have newer_dies : Tendsto (fun t => (run t).1) atTop (𝓝 0) := by
    have later := (tendsto_add_atTop_iff_nat 1).mpr older_dies
    refine later.congr fun t => ?_
    rw [next]; rfl
  exact newer_dies.prodMk_nhds older_dies

/-- **Over the edge the balanced model swaps two points.** With
`learning_rate × label > 1` there are two different sizes of the weights, and one
step takes each to the other. -/
theorem over_the_edge_the_balanced_step_swaps_two_points
    (learning_rate label : ℝ) (learning_rate_is_positive : 0 < learning_rate)
    (over_the_edge : 1 < learning_rate * label) :
    let sum := Real.sqrt (label + 3 / learning_rate)
    let difference := Real.sqrt (label - 1 / learning_rate)
    let low := (sum - difference) / 2
    let high := (sum + difference) / 2
    low < high
      ∧ TAKE_STEP_ON_OUTER learning_rate label low low = high
      ∧ TAKE_STEP_ON_INNER learning_rate label low low = high
      ∧ TAKE_STEP_ON_OUTER learning_rate label high high = low
      ∧ TAKE_STEP_ON_INNER learning_rate label high high = low := by
  unfold_named_pieces
  set sum := Real.sqrt (label + 3 / learning_rate) with sum_def
  set difference := Real.sqrt (label - 1 / learning_rate) with difference_def
  have rate_ne : learning_rate ≠ 0 := learning_rate_is_positive.ne'
  have above : 0 < label - 1 / learning_rate := by
    rw [sub_pos, div_lt_iff₀ learning_rate_is_positive, mul_comm]
    exact over_the_edge
  have three : 0 < 3 / learning_rate := div_pos three_pos learning_rate_is_positive
  have one : 0 < 1 / learning_rate := div_pos one_pos learning_rate_is_positive
  have sum_sq : sum ^ 2 = label + 3 / learning_rate :=
    Real.sq_sqrt (by linarith)
  have difference_sq : difference ^ 2 = label - 1 / learning_rate :=
    Real.sq_sqrt above.le
  have difference_pos : 0 < difference := Real.sqrt_pos.mpr above
  set low := (sum - difference) / 2 with low_def
  set high := (sum + difference) / 2 with high_def
  have product : learning_rate * (low * high) = 1 := by
    have : low * high = 1 / learning_rate := by
      rw [low_def, high_def]
      linear_combination (1 / 4 : ℝ) * sum_sq - (1 / 4 : ℝ) * difference_sq
    rw [this]; field_simp
  have squares : learning_rate * label = learning_rate * (low ^ 2 + high ^ 2) - 1 := by
    have : low ^ 2 + high ^ 2 = label + 1 / learning_rate := by
      rw [low_def, high_def]
      linear_combination (1 / 2 : ℝ) * sum_sq + (1 / 2 : ℝ) * difference_sq
    rw [this]; field_simp; ring
  have low_to_high : low + learning_rate * (label - low * low) * low = high := by
    linear_combination low * squares + high * product
  have high_to_low : high + learning_rate * (label - high * high) * high = low := by
    linear_combination high * squares + low * product
  refine ⟨by rw [low_def, high_def]; linarith, ?_, ?_, ?_, ?_⟩ <;>
    simp only [TAKE_STEP_ON_OUTER, TAKE_STEP_ON_INNER, GET_MISS]
  exacts [low_to_high, low_to_high, high_to_low, high_to_low]

end EdgeLimits

end SquigglyLine
