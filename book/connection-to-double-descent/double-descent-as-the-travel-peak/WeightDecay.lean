/-
Weight decay, early stopping and spare parameters are one thing.

Follow a direction of the labels that the kernel stretches by
`kernel_strength`. Weight decay adds a penalty `decay_strength` on the distance
of the weights from their start.

* `weight_decay_leaves_a_share_of_the_residual` : the weight-decay fit leaves the share
  `decay_strength / (kernel_strength + decay_strength)` of the error.
* `weight_decay_fit_is_a_resting_point`, `decay_step_rests_at_the_weight_decay_fit` : it is where gradient descent
  with weight decay comes to rest.
* `weight_decay_is_spare_parameters` : it moves the answer at a new input by the overlap divided
  by `kernel_strength + decay_strength`. This is the benign-overfitting formula
  with the strength of the dropped features equal to `decay_strength`.
* `early_stopping_leaves_at_most_what_weight_decay_leaves` : stopping after `step_count` steps leaves at most
  `1 / (1 + step_count * rate)` of the error, where
  `rate = learning_rate * kernel_strength`.
* `matching_penalty_gives_the_same_share` : and that is the share weight decay leaves when
  `decay_strength = 1 / (learning_rate * step_count)`.

Definitions and theorems:

* `GET_RIDGE_FIT`          the fit that weight decay rests at;
* `TAKE_DECAY_STEP`        one step of gradient descent with weight decay;
* `early_stopping_leaves_at_most_what_weight_decay_leaves`  early stopping cuts at least as hard;
* `early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half`  and by at most a half;
* `matching_penalty_gives_the_same_share`         the matching penalty;
* `ridge_fit_lowers_the_residual_by_its_pull_over_the_total_strength`  the
                             residual at that fit;
* `weight_decay_leaves_a_share_of_the_residual`      what weight decay leaves;
* `weight_decay_fit_is_a_resting_point`       the resting point;
* `decay_step_rests_at_the_weight_decay_fit`     gradient descent with weight decay rests there;
* `weight_decay_is_spare_parameters`         weight decay is spare parameters.
-/
import Mathlib.Tactic.LinearCombination
import «connection-to-double-descent».«double-descent-as-the-travel-peak».SpectralBias

namespace SquigglyLine

/-! ### The share of the error left -/

section Share

/-- **Early stopping cuts at least as hard as weight decay.** After
`step_count` steps at rate `rate` the share of the error left is at most
`1 / (1 + step_count * rate)`. -/
theorem early_stopping_leaves_at_most_what_weight_decay_leaves
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let stopped_share := (1 - rate) ^ step_count
    let ridge_share   := 1 / (1 + step_count * rate)
    stopped_share ≤ ridge_share := by
  unfold_named_pieces
  have exponent_nonneg : 0 ≤ (step_count : ℝ) * rate :=
    mul_nonneg (Nat.cast_nonneg step_count) rate_nonneg
  -- `1 - rate` is at most `exp (-rate)`, and `exp x` is at least `1 + x`.
  calc (1 - rate) ^ step_count ≤ Real.exp (-(step_count * rate)) :=
        learning_does_run_out rate_le_one step_count
    _ = 1 / Real.exp (step_count * rate) := by rw [Real.exp_neg, one_div]
    _ ≤ 1 / (1 + step_count * rate) :=
        one_div_le_one_div_of_le (by linarith)
          (by linarith [Real.add_one_le_exp ((step_count : ℝ) * rate)])

/-- **Early stopping and its matching weight decay differ by at most a half.**
The share of the error that weight decay leaves, `1 / (1 + step_count * rate)`,
is above the share that early stopping leaves, `(1 - rate) ^ step_count`, by at
most `1 / 2`. In plain English: if `step_count * rate` is at least one, the first
share is itself at most a half. If it is under one, the second share is at least
`1 - step_count * rate` (Bernoulli), and the gap is at most
`(step_count * rate)² / (1 + step_count * rate)`, under a half. One step at rate
one reaches the half. -/
theorem early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let stopped_share := (1 - rate) ^ step_count
    let ridge_share   := 1 / (1 + step_count * rate)
    ridge_share - stopped_share ≤ 1 / 2 := by
  intro stopped_share ridge_share
  have exponent_nonneg : 0 ≤ (step_count : ℝ) * rate :=
    mul_nonneg (Nat.cast_nonneg step_count) rate_nonneg
  have stopped_share_nonneg : 0 ≤ stopped_share :=
    pow_nonneg (by linarith) step_count
  have bernoulli : 1 - step_count * rate ≤ stopped_share :=
    learning_cannot_be_hurried rate_le_one step_count
  have denominator_pos : 0 < 1 + (step_count : ℝ) * rate := by linarith
  have ridge_share_times :
      ridge_share * (1 + step_count * rate) = 1 := by
    simp only [ridge_share]
    field_simp
  by_cases many_steps : 1 ≤ (step_count : ℝ) * rate
  · nlinarith
  · push Not at many_steps
    nlinarith [mul_nonneg exponent_nonneg exponent_nonneg]

/-- **The matching penalty.** Weight decay with
`decay_strength = 1 / (learning_rate * step_count)` leaves the share
`1 / (1 + step_count * (learning_rate * kernel_strength))`. -/
theorem matching_penalty_gives_the_same_share
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    {step_count : ℕ}
    (learning_rate_pos : 0 < learning_rate)
    (step_count_pos : 0 < step_count)
    (kernel_strength_nonneg : 0 ≤ kernel_strength) :
    let decay_strength := 1 / (learning_rate * step_count)  -- the penalty that matches `step_count` steps of early stopping
    let ridge_share    := decay_strength / (kernel_strength + decay_strength)
    let stopped_share  :=
      1 / (1 + step_count * (learning_rate * kernel_strength))
    ridge_share = stopped_share := by
  unfold_named_pieces
  have step_count_real_pos : (0 : ℝ) < step_count := by
    exact_mod_cast step_count_pos
  have decay_denominator_pos : 0 < learning_rate * step_count :=
    mul_pos learning_rate_pos step_count_real_pos
  have sum_pos : 0 < kernel_strength + 1 / (learning_rate * step_count) :=
    add_pos_of_nonneg_of_pos kernel_strength_nonneg
      (one_div_pos.mpr decay_denominator_pos)
  have stopped_denominator_pos :
      0 < 1 + step_count * (learning_rate * kernel_strength) :=
    add_pos_of_pos_of_nonneg one_pos
      (mul_nonneg step_count_real_pos.le
        (mul_nonneg learning_rate_pos.le kernel_strength_nonneg))
  rw [div_eq_div_iff sum_pos.ne' stopped_denominator_pos.ne']
  field_simp
  ring

/-! ### Early stopping learns at most twice what its matching weight decay learns

In plain English. Write `r` for the learning rate times the strength of a
direction, between zero and one, and `t` for the number of steps. Early stopping
has learned the share `1 - (1 - r) ^ t` of that direction. Weight decay of the
matching strength `1 / (learning_rate * t)` learns the share
`t * r / (1 + t * r)`. The theorem above the last says early stopping learns no
less. This one says it learns no more than twice as much: `(1 - r) ^ t` is at
least `1 - t * r` (Bernoulli's inequality) and at least zero, so the learned
share is at most the smaller of `t * r` and one, and the smaller of `x` and one
is at most `2 * x / (1 + x)`. -/

/-- **Early stopping learns at most twice what its matching weight decay
learns, in every direction.** -/
theorem early_stopping_learns_at_most_twice_what_its_matching_weight_decay_learns
    {rate_times_strength : ℝ}
    (rate_times_strength_nonneg : 0 ≤ rate_times_strength)
    (rate_times_strength_le_one : rate_times_strength ≤ 1)
    (step_count : ℕ) :
    let learned_by_stopping := 1 - (1 - rate_times_strength) ^ step_count
    let learned_by_decay    :=
      step_count * rate_times_strength / (1 + step_count * rate_times_strength)
    learned_by_stopping ≤ 2 * learned_by_decay := by
  intro learned_by_stopping learned_by_decay
  have bernoulli : 1 + (step_count : ℝ) * (-rate_times_strength)
      ≤ (1 + -rate_times_strength) ^ step_count :=
    one_add_mul_le_pow (by linarith) step_count
  have what_is_left_is_not_negative :
      0 ≤ (1 - rate_times_strength) ^ step_count :=
    pow_nonneg (by linarith) step_count
  have steps_times_rate_nonneg : 0 ≤ (step_count : ℝ) * rate_times_strength :=
    mul_nonneg (Nat.cast_nonneg step_count) rate_times_strength_nonneg
  have denominator_pos :
      0 < 1 + (step_count : ℝ) * rate_times_strength := by linarith
  have at_most_the_steps :
      learned_by_stopping ≤ step_count * rate_times_strength := by
    simp only [learned_by_stopping]
    have base_as_a_difference :
        (1 + -rate_times_strength) = 1 - rate_times_strength := by ring
    rw [base_as_a_difference] at bernoulli
    linarith
  have at_most_one : learned_by_stopping ≤ 1 := by
    simp only [learned_by_stopping]
    linarith
  simp only [learned_by_decay]
  rw [← mul_div_assoc, le_div_iff₀ denominator_pos]
  rcases le_total ((step_count : ℝ) * rate_times_strength) 1
    with few_steps | many_steps
  · nlinarith [mul_nonneg steps_times_rate_nonneg (sub_nonneg.mpr few_steps)]
  · nlinarith

/-! ### Weight decay caps the travel one pattern can cause

In plain English. Along a pattern of strength `s`, a fit with weight decay
`decay` moves the weights by `|residual| * √s / (s + decay)`, where `residual`
is the part of the labels along the pattern that the start misses. Without
decay that is `|residual| / √s`, which has no ceiling as `s` goes to zero: this
is the peak of double descent. With decay it is at most
`|residual| / (2 * √decay)` whatever `s` is, because `2 * √s * √decay` is at
most `s + decay` (the square of `√s - √decay` is not negative). The pattern of
strength equal to the decay reaches the cap. -/

/-- **Weight decay caps the travel one pattern can cause**, whatever the
strength of the pattern, and the pattern whose strength equals the decay
reaches the cap. -/
theorem weight_decay_caps_the_travel_one_pattern_can_cause
    {kernel_strength decay_strength : ℝ}
    (kernel_strength_nonneg : 0 ≤ kernel_strength)
    (decay_strength_pos : 0 < decay_strength)
    (residual : ℝ) :
    let get_travel := fun (a_strength : ℝ) =>
      |residual| * Real.sqrt a_strength / (a_strength + decay_strength)
    let cap := |residual| / (2 * Real.sqrt decay_strength)
    get_travel kernel_strength ≤ cap ∧ get_travel decay_strength = cap := by
  intro get_travel cap
  have root_of_decay_pos : 0 < Real.sqrt decay_strength :=
    Real.sqrt_pos.mpr decay_strength_pos
  have root_of_strength_nonneg : 0 ≤ Real.sqrt kernel_strength :=
    Real.sqrt_nonneg _
  have square_of_root_of_strength :
      Real.sqrt kernel_strength * Real.sqrt kernel_strength
        = kernel_strength := Real.mul_self_sqrt kernel_strength_nonneg
  have square_of_root_of_decay :
      Real.sqrt decay_strength * Real.sqrt decay_strength
        = decay_strength := Real.mul_self_sqrt decay_strength_pos.le
  constructor
  · simp only [get_travel, cap]
    rw [div_le_div_iff₀ (by linarith) (by positivity)]
    have twice_the_roots_is_at_most_the_sum :
        Real.sqrt kernel_strength * (2 * Real.sqrt decay_strength)
          ≤ kernel_strength + decay_strength := by
      nlinarith [sq_nonneg
        (Real.sqrt kernel_strength - Real.sqrt decay_strength)]
    calc |residual| * Real.sqrt kernel_strength
          * (2 * Real.sqrt decay_strength)
        = |residual| * (Real.sqrt kernel_strength
            * (2 * Real.sqrt decay_strength)) := by ring
      _ ≤ |residual| * (kernel_strength + decay_strength) :=
          mul_le_mul_of_nonneg_left twice_the_roots_is_at_most_the_sum
            (abs_nonneg residual)
  · simp only [get_travel, cap]
    rw [div_eq_div_iff (by linarith) (by positivity)]
    linear_combination (2 * |residual|) * square_of_root_of_decay

end Share

/-! ### The fit that weight decay rests at -/

section Fit

open ContinuousLinearMap

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- The fit that weight decay with penalty `decay_strength` rests at, when the
error at the start lies along a direction of strength `kernel_strength`. -/
noncomputable def GET_RIDGE_FIT
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (start_weights : Weights)
    (kernel_strength : ℝ)
    (decay_strength : ℝ) : Weights :=
  start_weights + (kernel_strength + decay_strength)⁻¹ •
    adjoint predict
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights)

/-- One step of gradient descent with weight decay `decay_strength` towards the
start `start_weights`. -/
noncomputable def TAKE_DECAY_STEP
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (decay_strength : ℝ)
    (start_weights : Weights)
    (weights : Weights) : Weights :=
  TAKE_GRADIENT_STEP predict labels learning_rate weights
    - (learning_rate * decay_strength) • (weights - start_weights)

variable (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
  (start_weights : Weights) {kernel_strength decay_strength : ℝ}

/-- The fit moves the residual down by the kernel's pull on it, divided by the
total strength. -/
theorem ridge_fit_lowers_the_residual_by_its_pull_over_the_total_strength :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let ridge_residual := GET_RESIDUAL linear_predict labels ridge_fit
    let start_residual := GET_RESIDUAL linear_predict labels start_weights
    let pull           := predict (adjoint predict start_residual)
    let total_strength := kernel_strength + decay_strength
    ridge_residual = start_residual - total_strength⁻¹ • pull := by
  unfold_named_pieces
  simp only [GET_RESIDUAL, GET_RIDGE_FIT, ContinuousLinearMap.coe_coe,
    map_add, map_smul]
  abel

/-- **What weight decay leaves.** The share
`decay_strength / (kernel_strength + decay_strength)` of the error. -/
theorem weight_decay_leaves_a_share_of_the_residual
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let ridge_residual :=
      GET_RESIDUAL linear_predict labels ridge_fit
    let start_residual :=
      GET_RESIDUAL linear_predict labels start_weights
    let share_left     :=
      decay_strength / (kernel_strength + decay_strength)  -- the penalty's part of the total pull
    let left_over      := share_left • start_residual
    ridge_residual = left_over := by
  unfold_named_pieces
  -- The fit moves the residual down by its pull, divided by the total.
  have residual_after_fit :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          (GET_RIDGE_FIT predict labels start_weights kernel_strength
            decay_strength)
        = GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights
          - (kernel_strength + decay_strength)⁻¹
            • predict (adjoint predict
              (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
                start_weights)) :=
    ridge_fit_lowers_the_residual_by_its_pull_over_the_total_strength predict
      labels start_weights
  have inverse_cancels :
      (kernel_strength + decay_strength)⁻¹
        * (kernel_strength + decay_strength) = 1 :=
    inv_mul_cancel₀ strengths_sum_ne_zero
  have share_coefficient :
      decay_strength / (kernel_strength + decay_strength)
        = 1 - (kernel_strength + decay_strength)⁻¹ * kernel_strength := by
    rw [div_eq_inv_mul]
    linear_combination inverse_cancels
  rw [residual_after_fit, residual_is_stretched, smul_smul, share_coefficient,
    sub_smul, one_smul]

/-- **The resting point.** At the weight-decay fit, the pull of the data and
the pull of the penalty balance. -/
theorem weight_decay_fit_is_a_resting_point
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let data_pull    :=
      adjoint predict (GET_RESIDUAL linear_predict labels ridge_fit)
    let penalty_pull := decay_strength • (ridge_fit - start_weights)
    data_pull = penalty_pull := by
  unfold_named_pieces
  have ridge_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          (GET_RIDGE_FIT predict labels start_weights kernel_strength
            decay_strength)
        = (decay_strength / (kernel_strength + decay_strength))
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights :=
    weight_decay_leaves_a_share_of_the_residual predict labels start_weights
      strengths_sum_ne_zero residual_is_stretched
  rw [ridge_residual, map_smul, GET_RIDGE_FIT, add_sub_cancel_left, smul_smul,
    div_eq_mul_inv]

/-- **Gradient descent with weight decay rests there.** -/
theorem decay_step_rests_at_the_weight_decay_fit
    (learning_rate : ℝ)
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let stepped_fit :=
      TAKE_DECAY_STEP predict labels learning_rate decay_strength
        start_weights ridge_fit
    stepped_fit = ridge_fit := by
  unfold_named_pieces
  have stationary :
      adjoint predict
          (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
            (GET_RIDGE_FIT predict labels start_weights kernel_strength
              decay_strength))
        = decay_strength
          • (GET_RIDGE_FIT predict labels start_weights kernel_strength
              decay_strength - start_weights) :=
    weight_decay_fit_is_a_resting_point predict labels start_weights
      strengths_sum_ne_zero residual_is_stretched
  rw [TAKE_DECAY_STEP, TAKE_GRADIENT_STEP, stationary, smul_smul,
    add_sub_cancel_right]

/-- **Weight decay is spare parameters.** The answer at a new input with
features `features` moves by the overlap divided by
`kernel_strength + decay_strength`. -/
theorem weight_decay_is_spare_parameters
    (features : Weights)
    (kernel_strength : ℝ)
    (decay_strength : ℝ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let answer_at_fit   := inner ℝ features ridge_fit
    let answer_at_start := inner ℝ features start_weights
    let overlap         := inner ℝ (predict features)
      (GET_RESIDUAL linear_predict labels start_weights)
    let shift           := overlap / (kernel_strength + decay_strength)
    answer_at_fit = answer_at_start + shift := by
  unfold_named_pieces
  rw [GET_RIDGE_FIT, inner_add_right, real_inner_smul_right,
    adjoint_inner_right]
  ring

end Fit

end SquigglyLine
