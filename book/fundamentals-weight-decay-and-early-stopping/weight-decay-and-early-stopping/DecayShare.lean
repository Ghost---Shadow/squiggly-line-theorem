/-
Gradient descent with weight decay: the share learned after a number of steps,
and the edge of stability once momentum is added.

In plain English. Take a pattern of the labels that the model stretches by
`kernel_strength` (`s`), weight decay of strength `decay_strength` (`mu`) and
`factor = 1 - learning_rate * (s + mu)`. Start the weights at the point the
decay pulls towards. Every step moves them along one direction, the pull of the
pattern. The coefficient on that direction is multiplied by `factor` and has
`learning_rate` added, so after `t` steps it is `(1 - factor ^ t) / (s + mu)`.
The model stretches that direction by `s`, so the share of the pattern learned is
`s / (s + mu) * (1 - factor ^ t)`.

With momentum `m` the gap between that coefficient and its resting value
`1 / (s + mu)` obeys exactly the momentum recurrence with no decay, with the
strength raised from `s` to `s + mu`. Started at rest, the gap dies out if and
only if `learning_rate * (s + mu) < 2 * (1 + m)`, for `0 ≤ m < 1`. Under the
edge either the two roots are real and inside `(-1, 1)`, or an energy that is
multiplied by `m` at every step is positive. At the edge and over it, one root
is at most `-1` and the start has a part along it.

* `gradient_descent_with_weight_decay_learns_a_known_share_of_a_pattern`
* `momentum_with_weight_decay_is_momentum_on_the_raised_strength`
* `momentum_from_rest_dies_out_exactly_under_the_edge`
-/
import Mathlib.Tactic.LinearCombination
import Mathlib.Analysis.SpecificLimits.Basic
import «connection-to-double-descent».«double-descent-as-the-travel-peak».WeightDecay
import «fundamentals-strong-directions-first».«spectral-bias».Optimisers

namespace SquigglyLine

open ContinuousLinearMap Filter Topology

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- **The share learned.** Gradient descent with weight decay, started where the
decay pulls towards, has after `step_count` steps learned the share
`s / (s + mu) * (1 - (1 - learning_rate * (s + mu)) ^ step_count)` of a pattern
of strength `s`. -/
theorem gradient_descent_with_weight_decay_learns_a_known_share_of_a_pattern
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (start_weights : Weights) (learning_rate : ℝ)
    {kernel_strength decay_strength : ℝ}
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights :=
      (TAKE_DECAY_STEP predict labels learning_rate decay_strength
        start_weights)^[step_count] start_weights
    let factor := 1 - learning_rate * (kernel_strength + decay_strength)
    let share_learned :=
      kernel_strength / (kernel_strength + decay_strength)
        * (1 - factor ^ step_count)
    let start_residual := GET_RESIDUAL linear_predict labels start_weights
    GET_RESIDUAL linear_predict labels trained_weights
      = (1 - share_learned) • start_residual := by
  unfold_named_pieces
  set start_residual :=
    GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights
    with start_residual_is
  set factor := 1 - learning_rate * (kernel_strength + decay_strength)
    with factor_is
  -- The residual when the weights have moved `coefficient` along the pull.
  have residual_along_the_pull : ∀ coefficient : ℝ,
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          (start_weights + coefficient • adjoint predict start_residual)
        = (1 - coefficient * kernel_strength) • start_residual := by
    intro coefficient
    have moved :
        GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
            (start_weights + coefficient • adjoint predict start_residual)
          = start_residual
            - coefficient • predict (adjoint predict start_residual) := by
      simp only [start_residual_is, GET_RESIDUAL, ContinuousLinearMap.coe_coe,
        map_add, map_smul]
      abel
    rw [moved, residual_is_stretched, smul_smul, sub_smul, one_smul]
  have weights_after : ∀ steps : ℕ,
      (TAKE_DECAY_STEP predict labels learning_rate decay_strength
          start_weights)^[steps] start_weights
        = start_weights
          + ((1 - factor ^ steps) / (kernel_strength + decay_strength))
            • adjoint predict start_residual := by
    intro steps
    induction steps with
    | zero => simp
    | succ steps ih =>
      rw [Function.iterate_succ_apply', ih, TAKE_DECAY_STEP,
        TAKE_GRADIENT_STEP, residual_along_the_pull, map_smul,
        add_sub_cancel_left, smul_smul, smul_smul, add_assoc, add_sub_assoc,
        ← add_smul, ← sub_smul]
      congr 2
      rw [pow_succ, factor_is]
      field_simp
      ring
  rw [weights_after, residual_along_the_pull]
  congr 1
  ring

/-- One step of gradient descent with momentum and weight decay. The state is the
weights now and the weights one step ago. -/
noncomputable def TAKE_DECAY_MOMENTUM_STEP
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (learning_rate momentum decay_strength : ℝ) (start_weights : Weights)
    (state : Weights × Weights) : Weights × Weights :=
  (TAKE_DECAY_STEP predict labels learning_rate decay_strength start_weights
      state.1 + momentum • (state.1 - state.2), state.1)

/-- **Weight decay only raises the strength.** Along a pattern, heavy-ball
training with weight decay is the weight-decay fit plus a gap, and the gap obeys
the momentum recurrence without decay at strength `s + mu`. -/
theorem momentum_with_weight_decay_is_momentum_on_the_raised_strength
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (start_weights : Weights) (learning_rate momentum : ℝ)
    {kernel_strength decay_strength : ℝ}
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_state :=
      (TAKE_DECAY_MOMENTUM_STEP predict labels learning_rate momentum
        decay_strength start_weights)^[step_count]
          (start_weights, start_weights)
    let raised_strength := kernel_strength + decay_strength
    let start_gap := -raised_strength⁻¹
    let gap :=
      (TAKE_MOMENTUM_STEP learning_rate momentum raised_strength)^[step_count]
        (start_gap, start_gap)
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let pull :=
      adjoint predict (GET_RESIDUAL linear_predict labels start_weights)
    trained_state = (ridge_fit + gap.1 • pull, ridge_fit + gap.2 • pull) := by
  unfold_named_pieces
  set start_residual :=
    GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights
    with start_residual_is
  set pull := adjoint predict start_residual with pull_is
  set raised := kernel_strength + decay_strength with raised_is
  set ridge_fit :=
    GET_RIDGE_FIT predict labels start_weights kernel_strength decay_strength
    with ridge_fit_is
  have ridge_is : ridge_fit = start_weights + raised⁻¹ • pull := by
    rw [ridge_fit_is, GET_RIDGE_FIT]
  -- One decay step moves a gap `g` along the pull to `(1 - lr * raised) g`.
  have decay_step_on_a_gap : ∀ gap : ℝ,
      TAKE_DECAY_STEP predict labels learning_rate decay_strength
          start_weights (ridge_fit + gap • pull)
        = ridge_fit + ((1 - learning_rate * raised) * gap) • pull := by
    intro gap
    have as_coefficient :
        ridge_fit + gap • pull = start_weights + (raised⁻¹ + gap) • pull := by
      rw [ridge_is, add_smul, add_assoc]
    have residual_there :
        GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
            (start_weights + (raised⁻¹ + gap) • pull)
          = (1 - (raised⁻¹ + gap) * kernel_strength) • start_residual := by
      have moved :
          GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              (start_weights + (raised⁻¹ + gap) • pull)
            = start_residual - (raised⁻¹ + gap) • predict pull := by
        simp only [start_residual_is, GET_RESIDUAL,
          ContinuousLinearMap.coe_coe, map_add, map_smul]
        abel
      rw [moved, pull_is, residual_is_stretched, smul_smul, sub_smul, one_smul]
    rw [as_coefficient, TAKE_DECAY_STEP, TAKE_GRADIENT_STEP, residual_there,
      map_smul, ← pull_is, add_sub_cancel_left, smul_smul, smul_smul,
      add_assoc, add_sub_assoc, ← add_smul, ← sub_smul, ridge_is,
      add_assoc start_weights, ← add_smul]
    congr 2
    have inverse_cancels : raised⁻¹ * raised = 1 :=
      inv_mul_cancel₀ strengths_sum_ne_zero
    rw [raised_is] at inverse_cancels ⊢
    linear_combination (-learning_rate) * inverse_cancels
  induction step_count with
  | zero =>
    have at_the_start : ridge_fit + (-raised⁻¹) • pull = start_weights := by
      rw [ridge_is, neg_smul, add_neg_cancel_right]
    simp only [Function.iterate_zero, id_eq, at_the_start]
  | succ steps ih =>
    rw [Function.iterate_succ_apply', ih, Function.iterate_succ_apply']
    set gap :=
      (TAKE_MOMENTUM_STEP learning_rate momentum raised)^[steps]
        (-raised⁻¹, -raised⁻¹)
    refine Prod.ext ?_ rfl
    show TAKE_DECAY_STEP predict labels learning_rate decay_strength
          start_weights (ridge_fit + gap.1 • pull)
          + momentum • ((ridge_fit + gap.1 • pull)
            - (ridge_fit + gap.2 • pull))
        = ridge_fit + ((1 + momentum - learning_rate * raised) * gap.1
            - momentum * gap.2) • pull
    rw [decay_step_on_a_gap, add_sub_add_left_eq_sub, ← sub_smul, smul_smul,
      add_assoc, ← add_smul]
    congr 2
    ring

/-- A sequence that obeys `next = root * now + forcing`, with a forcing that
shrinks geometrically, goes to zero. -/
theorem a_shrinking_recurrence_with_a_shrinking_push_goes_to_zero
    {sequence : ℕ → ℝ} {root other push : ℝ}
    (root_is_inside : |root| < 1) (other_is_inside : |other| < 1)
    (obeys : ∀ n, sequence (n + 1) = root * sequence n + other ^ n * push) :
    Tendsto sequence atTop (𝓝 0) := by
  obtain ⟨rate, above_both, rate_under_one⟩ :=
    exists_between (max_lt root_is_inside other_is_inside)
  have above_root : |root| < rate := lt_of_le_of_lt (le_max_left _ _) above_both
  have above_other : |other| < rate :=
    lt_of_le_of_lt (le_max_right _ _) above_both
  have rate_positive : 0 < rate := lt_of_le_of_lt (abs_nonneg _) above_root
  set gap := rate - |root| with gap_is
  have gap_positive : 0 < gap := by rw [gap_is]; linarith
  set size := |sequence 0| + |push| / gap with size_is
  have size_not_negative : 0 ≤ size := by rw [size_is]; positivity
  have size_covers_the_push : |push| ≤ size * gap := by
    rw [size_is, add_mul, div_mul_cancel₀ _ gap_positive.ne']
    nlinarith [abs_nonneg (sequence 0), gap_positive]
  have bounded : ∀ n, |sequence n| ≤ size * rate ^ n := by
    intro n
    induction n with
    | zero =>
      rw [pow_zero, mul_one, size_is]
      exact le_add_of_nonneg_right (by positivity)
    | succ n ih =>
      have push_part : |other ^ n * push| ≤ rate ^ n * (size * gap) := by
        rw [abs_mul, abs_pow]
        exact mul_le_mul (pow_le_pow_left₀ (abs_nonneg _) above_other.le n)
          size_covers_the_push (abs_nonneg _) (pow_nonneg rate_positive.le n)
      have root_part :
          |root * sequence n| ≤ |root| * (size * rate ^ n) := by
        rw [abs_mul]
        exact mul_le_mul_of_nonneg_left ih (abs_nonneg _)
      calc |sequence (n + 1)|
          ≤ |root * sequence n| + |other ^ n * push| := by
            rw [obeys]; exact abs_add_le _ _
        _ ≤ |root| * (size * rate ^ n) + rate ^ n * (size * gap) :=
            add_le_add root_part push_part
        _ = size * rate ^ (n + 1) := by rw [gap_is, pow_succ]; ring
  have bound_goes_to_zero :
      Tendsto (fun n => size * rate ^ n) atTop (𝓝 0) := by
    simpa using
      (tendsto_pow_atTop_nhds_zero_of_lt_one rate_positive.le
        rate_under_one).const_mul size
  exact squeeze_zero_norm
    (fun n => by rw [Real.norm_eq_abs]; exact bounded n) bound_goes_to_zero

/-- **The edge.** Momentum training started at rest in a direction of strength
`strength` dies out if and only if
`learning_rate * strength < 2 * (1 + momentum)`. -/
theorem momentum_from_rest_dies_out_exactly_under_the_edge
    {learning_rate momentum strength start_error : ℝ}
    (the_momentum_is_not_negative : 0 ≤ momentum)
    (the_momentum_is_under_one : momentum < 1)
    (the_step_is_positive : 0 < learning_rate * strength)
    (there_is_an_error : start_error ≠ 0) :
    let state_after := fun step_count : ℕ =>
      (TAKE_MOMENTUM_STEP learning_rate momentum strength)^[step_count]
        (start_error, start_error)
    Tendsto state_after atTop (𝓝 (0, 0))
      ↔ learning_rate * strength < 2 * (1 + momentum) := by
  intro state_after
  set turn := 1 + momentum - learning_rate * strength with turn_is
  have one_step : ∀ n, state_after (n + 1)
      = TAKE_MOMENTUM_STEP learning_rate momentum strength (state_after n) :=
    fun n => Function.iterate_succ_apply' _ _ _
  have now_after : ∀ n, (state_after (n + 1)).1
      = turn * (state_after n).1 - momentum * (state_after n).2 := by
    intro n; rw [one_step]; rfl
  have before_after : ∀ n, (state_after (n + 1)).2 = (state_after n).1 := by
    intro n; rw [one_step]; rfl
  -- Along a real root, the combination `now - other * before` is multiplied by
  -- the root at every step.
  have along_a_root : ∀ root other : ℝ, root + other = turn →
      root * other = momentum → ∀ n,
      (state_after n).1 - other * (state_after n).2
        = root ^ n * (start_error - other * start_error) := by
    intro root other sum_is product_is n
    induction n with
    | zero => simp [state_after]
    | succ n ih =>
      rw [now_after, before_after, pow_succ']
      linear_combination root * ih
        - (state_after n).1 * sum_is
        + (state_after n).2 * product_is
  -- If the second part goes to zero, so does the whole state.
  have enough : Tendsto (fun n => (state_after n).2) atTop (𝓝 0) →
      Tendsto state_after atTop (𝓝 (0, 0)) := by
    intro before_goes
    have now_goes : Tendsto (fun n => (state_after n).1) atTop (𝓝 0) :=
      ((tendsto_add_atTop_iff_nat 1).mpr before_goes).congr before_after
    exact now_goes.prodMk_nhds before_goes
  constructor
  · intro dies
    by_contra not_under
    have at_or_over : 2 * (1 + momentum) ≤ learning_rate * strength :=
      not_lt.mp not_under
    have turn_is_low : turn ≤ -(1 + momentum) := by rw [turn_is]; linarith
    have under_root : (1 - momentum) ^ 2 ≤ turn ^ 2 - 4 * momentum := by
      nlinarith
    set root_of := Real.sqrt (turn ^ 2 - 4 * momentum) with root_of_is
    have root_squared : root_of ^ 2 = turn ^ 2 - 4 * momentum :=
      Real.sq_sqrt (le_trans (sq_nonneg _) under_root)
    have root_is_large : 1 - momentum ≤ root_of := by
      rw [root_of_is]
      exact Real.le_sqrt_of_sq_le under_root
    set low := (turn - root_of) / 2 with low_is
    set high := (turn + root_of) / 2 with high_is
    have sum_is : low + high = turn := by rw [low_is, high_is]; ring
    have product_is : low * high = momentum := by
      rw [low_is, high_is]; linear_combination (-1 / 4 : ℝ) * root_squared
    have low_is_low : low ≤ -1 := by rw [low_is]; linarith
    have high_not_positive : high ≤ 0 := by nlinarith
    have start_part : start_error - high * start_error ≠ 0 := by
      have : start_error - high * start_error = (1 - high) * start_error := by
        ring
      rw [this]
      exact mul_ne_zero (by intro h; linarith) there_is_an_error
    have combination_goes :
        Tendsto (fun n => (state_after n).1 - high * (state_after n).2)
          atTop (𝓝 0) := by
      have both := (dies.fst_nhds).sub ((dies.snd_nhds).const_mul high)
      simpa using both
    have stays_large : ∀ n, |start_error - high * start_error|
        ≤ |(state_after n).1 - high * (state_after n).2| := by
      intro n
      rw [along_a_root low high sum_is product_is n, abs_mul, abs_pow]
      have one_le : (1 : ℝ) ≤ |low| := by
        rw [abs_of_nonpos (by linarith)]; linarith
      exact le_mul_of_one_le_left (abs_nonneg _) (one_le_pow₀ one_le)
    have size_goes := combination_goes.abs
    rw [abs_zero] at size_goes
    exact absurd (ge_of_tendsto' size_goes stays_large)
      (not_le.mpr (abs_pos.mpr start_part))
  · intro under_the_edge
    apply enough
    by_cases real_roots : 4 * momentum ≤ turn ^ 2
    · set root_of := Real.sqrt (turn ^ 2 - 4 * momentum) with root_of_is
      have root_squared : root_of ^ 2 = turn ^ 2 - 4 * momentum :=
        Real.sq_sqrt (by linarith)
      set low := (turn - root_of) / 2 with low_is
      set high := (turn + root_of) / 2 with high_is
      have sum_is : low + high = turn := by rw [low_is, high_is]; ring
      have product_is : low * high = momentum := by
        rw [low_is, high_is]; linear_combination (-1 / 4 : ℝ) * root_squared
      have is_inside : ∀ factor : ℝ, factor ^ 2 = turn * factor - momentum →
          |factor| < 1 := by
        intro factor is_a_root
        exact abs_lt.mpr
          (under_the_momentum_edge_every_real_growth_factor_is_between_minus_one_and_one
            the_momentum_is_under_one the_step_is_positive under_the_edge
            (turn_is ▸ is_a_root))
      have low_inside : |low| < 1 :=
        is_inside low (by linear_combination low * sum_is - product_is)
      have high_inside : |high| < 1 :=
        is_inside high (by linear_combination high * sum_is - product_is)
      refine a_shrinking_recurrence_with_a_shrinking_push_goes_to_zero
        (root := high) (other := low)
        (push := start_error - high * start_error) high_inside low_inside ?_
      intro n
      rw [before_after]
      linear_combination along_a_root low high sum_is product_is n
    · have swings : turn ^ 2 < 4 * momentum := not_le.mp real_roots
      set get_energy := fun state : MomentumState =>
        state.1 ^ 2 - turn * state.1 * state.2 + momentum * state.2 ^ 2
        with get_energy_is
      have energy_after : ∀ n, get_energy (state_after n)
          = momentum ^ n * get_energy (start_error, start_error) := by
        intro n
        induction n with
        | zero => simp [state_after]
        | succ n ih =>
          have one := (a_step_with_momentum_multiplies_the_energy_by_the_momentum
            learning_rate momentum strength (state_after n)).1
          have one' : get_energy (state_after (n + 1))
              = momentum * get_energy (state_after n) := by
            rw [one_step]; exact one
          rw [one', ih, pow_succ']; ring
      set spare := momentum - turn ^ 2 / 4 with spare_is
      have spare_positive : 0 < spare := by rw [spare_is]; linarith
      have before_is_bounded : ∀ n, (state_after n).2 ^ 2
          ≤ momentum ^ n * get_energy (start_error, start_error) / spare := by
        intro n
        rw [← energy_after, le_div_iff₀ spare_positive]
        simp only [get_energy_is, spare_is]
        nlinarith [sq_nonneg ((state_after n).1 - turn * (state_after n).2 / 2)]
      have bound_goes : Tendsto (fun n : ℕ =>
          momentum ^ n * get_energy (start_error, start_error) / spare)
          atTop (𝓝 0) := by
        simpa using
          ((tendsto_pow_atTop_nhds_zero_of_lt_one the_momentum_is_not_negative
            the_momentum_is_under_one).mul_const
              (get_energy (start_error, start_error))).div_const spare
      have square_goes :
          Tendsto (fun n => (state_after n).2 ^ 2) atTop (𝓝 0) :=
        squeeze_zero (fun n => sq_nonneg _) before_is_bounded bound_goes
      have size_goes := square_goes.sqrt
      rw [Real.sqrt_zero] at size_goes
      exact squeeze_zero_norm
        (fun n => by rw [Real.norm_eq_abs, Real.sqrt_sq_eq_abs]) size_goes

end SquigglyLine
