/-
Optimisers: schedules, the condition number, momentum, and steps on part of
the data.

`../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean` shows that gradient descent multiplies the error in a
direction of strength `strength` by `1 - learning_rate * strength` at every
step. This file follows that one number through four common changes to the
step.

* **A schedule.** With a step size that changes, what is left of the error
  is the product of the factors `1 - learning_rates step * strength`. A factor
  is at most one in size exactly while `learning_rates step * strength` is
  between zero and two, which is what warmup protects.
* **The condition number.** With strengths between `weakest` and `strongest`,
  the step `2 / (weakest + strongest)` shrinks every direction by at least
  `(strongest - weakest) / (strongest + weakest)`, and the weakest direction
  by exactly that.
* **Momentum.** With momentum `momentum` the oscillation that never dies sits
  at `learning_rate * strength = 2 * (1 + momentum)`, not at
  `learning_rate * strength = 2`.
* **Steps on part of the data.** An average of steps, each on one client's or
  one example's gradient, is one step on the averaged gradient. That covers
  stochastic gradient descent on average, and federated averaging after one
  local step.

Definitions: `RUN_SCHEDULE`, `TAKE_MOMENTUM_STEP`.

Theorems:

* `schedule_multiplies_its_factors`                 a schedule multiplies its factors;
* `schedule_never_grows_the_error_below_the_edge`             while every factor is at most one in size,
                                   the error never grows;
* `step_too_large_grows_the_error`             a step that is too large makes the error
                                   grow (why warmup);
* `condition_number_sets_the_speed`       the condition number sets the speed;
* `weakest_direction_shrinks_by_exactly_that_factor`   and the weakest direction hits that speed
                                   exactly;
* `momentum_step_with_no_momentum_is_the_plain_step`    with no momentum it is the plain step;
* `momentum_moves_the_edge_of_stability`       momentum moves the edge of stability;
* `flipping_error_at_the_momentum_edge_keeps_its_size`  at that edge the flipping error never
                                   dies and never grows;
* `average_of_steps_is_a_step_on_the_average`          an average of steps is a step on the
                                   average;
* `step_on_a_random_example_is_the_full_step_on_average`              a step on a random example is the full step
                                   on average.
-/
import «fundamentals-adam-adamw-and-clipping».«adam-and-clipping».StepRules

namespace SquigglyLine

/-- One step size for each step of training.
Python: `list[float]`. -/
abbrev LearningRatePerStep := ℕ → ℝ

/-- The error now and the error one step ago, in one direction.
Python: `tuple[float, float]`. -/
abbrev MomentumState := ℝ × ℝ

/-- What is left of the error in a direction of strength `strength` after
`step_count` steps, when step number `step` has size `learning_rates step`.
Python: `for step in range(step_count):
error = (1 - learning_rates[step] * strength) * error`. -/
def RUN_SCHEDULE
    (learning_rates : LearningRatePerStep)
    (strength : ℝ) : ℕ → ℝ → ℝ
  | 0, error => error
  | step_count + 1, error =>
    (1 - learning_rates step_count * strength)
      * RUN_SCHEDULE learning_rates strength step_count error

/-- **A schedule multiplies its factors.** -/
theorem schedule_multiplies_its_factors
    (learning_rates : LearningRatePerStep)
    (strength : ℝ)
    (step_count : ℕ)
    (error : ℝ) :
    let remaining_error :=
      RUN_SCHEDULE learning_rates strength step_count error
    let factors := ∏ step ∈ Finset.range step_count,
      (1 - learning_rates step * strength)  -- each step shrinks the error by one factor
    remaining_error = factors * error := by
  unfold_named_pieces
  induction step_count with
  | zero => simp [RUN_SCHEDULE]
  | succ step_count earlier_steps =>
    rw [RUN_SCHEDULE, earlier_steps, Finset.prod_range_succ]
    ring

/-- While every `learning_rates step * strength` is between zero and two, the
error never grows. -/
theorem schedule_never_grows_the_error_below_the_edge
    {learning_rates : LearningRatePerStep}
    {strength : ℝ}
    (steps_are_stable : ∀ step,
      0 ≤ learning_rates step * strength
        ∧ learning_rates step * strength ≤ 2)
    (step_count : ℕ)
    (error : ℝ) :
    let remaining_error :=
      |RUN_SCHEDULE learning_rates strength step_count error|
    let starting_error  := |error|
    remaining_error ≤ starting_error := by
  unfold_named_pieces
  induction step_count with
  | zero => simp [RUN_SCHEDULE]
  | succ step_count earlier_steps =>
    -- A factor between -1 and 1 cannot make the error larger.
    have factor_le_one : |1 - learning_rates step_count * strength| ≤ 1 := by
      rw [abs_le]
      constructor <;>
        linarith [(steps_are_stable step_count).1,
          (steps_are_stable step_count).2]
    rw [RUN_SCHEDULE, abs_mul]
    calc |1 - learning_rates step_count * strength|
          * |RUN_SCHEDULE learning_rates strength step_count error|
        ≤ 1 * |error| :=
          mul_le_mul factor_le_one earlier_steps (abs_nonneg _) zero_le_one
      _ = |error| := one_mul _

/-- **Why warmup.** A step that is too large for a direction makes its error
grow. -/
theorem step_too_large_grows_the_error
    {learning_rate strength : ℝ}
    (step_too_large : 2 < learning_rate * strength) :
    let factor_size := |1 - learning_rate * strength|
    1 < factor_size := by
  unfold_named_pieces
  rw [abs_of_neg (by linarith)]
  linarith

/-- **The condition number sets the speed.** With strengths between `weakest`
and `strongest` and the step `2 / (weakest + strongest)`, every direction
shrinks by at least `(strongest - weakest) / (strongest + weakest)` a step. -/
theorem condition_number_sets_the_speed
    {weakest strongest strength : ℝ}
    (weakest_pos : 0 < weakest)
    (weakest_le_strongest : weakest ≤ strongest)
    (weakest_le_strength : weakest ≤ strength)
    (strength_le_strongest : strength ≤ strongest) :
    let best_step := 2 / (weakest + strongest)  -- balances the two ends of the range
    let factor_size := |1 - best_step * strength|
    let speed := (strongest - weakest) / (strongest + weakest)
    factor_size ≤ speed := by
  unfold_named_pieces
  have sum_pos : 0 < weakest + strongest := by linarith
  have factor_eq :
      1 - 2 / (weakest + strongest) * strength
        = (weakest + strongest - 2 * strength) / (weakest + strongest) := by
    field_simp
  rw [factor_eq, abs_div, abs_of_pos sum_pos, add_comm strongest weakest]
  refine div_le_div_of_nonneg_right ?_ sum_pos.le
  rw [abs_le]
  constructor <;> linarith

/-- The weakest direction shrinks by exactly that factor, so no direction can
be promised more. -/
theorem weakest_direction_shrinks_by_exactly_that_factor
    {weakest strongest : ℝ}
    (weakest_pos : 0 < weakest)
    (weakest_le_strongest : weakest ≤ strongest) :
    let best_step := 2 / (weakest + strongest)
    let weakest_factor := 1 - best_step * weakest
    let speed := (strongest - weakest) / (strongest + weakest)
    weakest_factor = speed := by
  unfold_named_pieces
  have sum_ne_zero : weakest + strongest ≠ 0 := by linarith
  have swapped_sum_ne_zero : strongest + weakest ≠ 0 := by linarith
  have cleared :
      2 / (weakest + strongest) * weakest * (strongest + weakest)
        = 2 * weakest := by
    rw [add_comm strongest weakest, mul_assoc,
      mul_comm weakest (weakest + strongest), ← mul_assoc,
      div_mul_cancel₀ _ sum_ne_zero]
  rw [eq_div_iff swapped_sum_ne_zero]
  linear_combination -cleared

/-- One step of gradient descent with momentum `momentum`, in a direction of
strength `strength`. The state is the error now and the error one step ago.
Python: `(error + momentum * (error - error_before)
- learning_rate * strength * error, error)`. -/
def TAKE_MOMENTUM_STEP
    (learning_rate momentum strength : ℝ)
    (state : MomentumState) : MomentumState :=
  ((1 + momentum - learning_rate * strength) * state.1
      - momentum * state.2, state.1)

/-- With no momentum it is the plain step. -/
theorem momentum_step_with_no_momentum_is_the_plain_step
    (learning_rate strength : ℝ)
    (state : MomentumState) :
    let momentum_step :=
      TAKE_MOMENTUM_STEP learning_rate 0 strength state
    let plain_step : MomentumState :=
      ((1 - learning_rate * strength) * state.1, state.1)
    momentum_step = plain_step := by
  unfold_named_pieces
  simp [TAKE_MOMENTUM_STEP]

/-- **Momentum moves the edge of stability.** At
`learning_rate * strength = 2 * (1 + momentum)` an error that flips sign at
every step is carried forward at full size. -/
theorem momentum_moves_the_edge_of_stability
    {learning_rate momentum strength : ℝ}
    (at_edge : learning_rate * strength = 2 * (1 + momentum))
    (amplitude : ℝ) :
    let flipping_state : MomentumState := (amplitude, -amplitude)
    let next_state :=
      TAKE_MOMENTUM_STEP learning_rate momentum strength flipping_state
    let flipped_state : MomentumState := (-amplitude, amplitude)
    next_state = flipped_state := by
  unfold_named_pieces
  refine Prod.ext ?_ rfl
  show (1 + momentum - learning_rate * strength) * amplitude
      - momentum * -amplitude = -amplitude
  rw [at_edge]
  ring

/-- At that edge the flipping error never dies and never grows. -/
theorem flipping_error_at_the_momentum_edge_keeps_its_size
    {learning_rate momentum strength : ℝ}
    (at_edge : learning_rate * strength = 2 * (1 + momentum))
    (amplitude : ℝ)
    (step_count : ℕ) :
    let flipping_state : MomentumState := (amplitude, -amplitude)
    let trained_state :=
      (TAKE_MOMENTUM_STEP learning_rate momentum strength)^[step_count]
        flipping_state
    let sign_flip : ℝ := (-1) ^ step_count  -- one sign change per step
    let flipped_amplitude := sign_flip * amplitude
    let expected_state : MomentumState :=
      (flipped_amplitude, -flipped_amplitude)
    trained_state = expected_state := by
  unfold_named_pieces
  induction step_count with
  | zero => simp
  | succ step_count earlier_steps =>
    have one_flip (value : ℝ) :
        TAKE_MOMENTUM_STEP learning_rate momentum strength (value, -value)
          = (-value, value) :=
      momentum_moves_the_edge_of_stability at_edge value
    rw [Function.iterate_succ_apply', earlier_steps, one_flip]
    ext <;> simp [pow_succ]

/-! ### Momentum away from the edge

In plain English. Write `turn = 1 + momentum - learning_rate * strength`. One
step sends `(now, before)` to `(turn * now - momentum * before, now)`.

Over the edge, `learning_rate * strength > 2 * (1 + momentum)`, there is a state
that every step multiplies by one number below `-1`: it flips sign and grows.

Under the edge two facts cover the two cases. If a state is multiplied by a real
number at every step, that number is strictly between `-1` and `1`. And the
energy `now² - turn * now * before + momentum * before²` is multiplied by
exactly `momentum` at every step, whatever the settings; when
`turn² < 4 * momentum` (the error swings) that energy is positive, so the state
shrinks by `√momentum` a step. -/

/-- **Over the momentum edge a flipping error grows by the same factor at
every step.** The factor is the lower root of `z² = turn * z - momentum` and it
is below `-1`. -/
theorem over_the_momentum_edge_a_flipping_error_grows_by_the_same_factor_at_every_step
    {learning_rate momentum strength : ℝ}
    (the_momentum_is_not_negative : 0 ≤ momentum)
    (over_the_edge : 2 * (1 + momentum) < learning_rate * strength)
    (amplitude : ℝ) :
    let turn := 1 + momentum - learning_rate * strength
    let factor := (turn - Real.sqrt (turn ^ 2 - 4 * momentum)) / 2
    let state : MomentumState := (factor * amplitude, amplitude)
    factor < -1
      ∧ TAKE_MOMENTUM_STEP learning_rate momentum strength state
          = (factor * (factor * amplitude), factor * amplitude) := by
  intro turn factor state
  have the_turn_is_far_below : turn < -(1 + momentum) := by
    simp only [turn]; linarith
  have under_the_root_is_positive : 0 < turn ^ 2 - 4 * momentum := by
    nlinarith [sq_nonneg (1 - momentum)]
  have the_root_squared :
      Real.sqrt (turn ^ 2 - 4 * momentum) ^ 2 = turn ^ 2 - 4 * momentum :=
    Real.sq_sqrt under_the_root_is_positive.le
  have the_root_is_not_negative : 0 ≤ Real.sqrt (turn ^ 2 - 4 * momentum) :=
    Real.sqrt_nonneg _
  have the_factor_is_a_root : factor ^ 2 = turn * factor - momentum := by
    simp only [factor]
    nlinarith [the_root_squared]
  refine ⟨?_, ?_⟩
  · simp only [factor]
    by_contra not_below
    push Not at not_below
    nlinarith [the_root_squared, the_root_is_not_negative]
  · refine Prod.ext ?_ rfl
    show (1 + momentum - learning_rate * strength) * (factor * amplitude)
        - momentum * amplitude = factor * (factor * amplitude)
    have coefficient_is_the_turn :
        (1 + momentum - learning_rate * strength) = turn := rfl
    rw [coefficient_is_the_turn]
    linear_combination (-amplitude) * the_factor_is_a_root

/-- **Under the momentum edge every real growth factor is strictly between
`-1` and `1`.** A growth factor is a real root of `z² = turn * z - momentum`. -/
theorem under_the_momentum_edge_every_real_growth_factor_is_between_minus_one_and_one
    {learning_rate momentum strength factor : ℝ}
    (the_momentum_is_under_one : momentum < 1)
    (the_step_is_positive : 0 < learning_rate * strength)
    (under_the_edge : learning_rate * strength < 2 * (1 + momentum))
    (the_factor_is_a_root :
      factor ^ 2 = (1 + momentum - learning_rate * strength) * factor - momentum) :
    -1 < factor ∧ factor < 1 := by
  constructor
  -- Suppose the factor is at most -1: the quadratic is then positive there.
  · by_contra not_above
    push Not at not_above
    have room_below_the_edge :
        0 ≤ 3 + momentum - learning_rate * strength := by linarith
    have distance_below_minus_one : 0 ≤ -(factor + 1) := by linarith
    nlinarith [sq_nonneg (factor + 1),
      mul_nonneg room_below_the_edge distance_below_minus_one]
  -- Suppose the factor is at least 1: the same on the other side.
  · by_contra not_below
    push Not at not_below
    have coefficient_is_nonneg :
        0 ≤ 1 - momentum + learning_rate * strength := by linarith
    have distance_above_one : 0 ≤ factor - 1 := by linarith
    nlinarith [sq_nonneg (factor - 1),
      mul_nonneg coefficient_is_nonneg distance_above_one]

/-- **A step with momentum multiplies the energy by the momentum.** The energy
of a state `(now, before)` is `now² - turn * now * before + momentum * before²`.
Four times the momentum times the energy is a square plus
`(4 * momentum - turn²) * now²`, so the energy is positive when the error swings. -/
theorem a_step_with_momentum_multiplies_the_energy_by_the_momentum
    (learning_rate momentum strength : ℝ) (state : MomentumState) :
    let turn := 1 + momentum - learning_rate * strength
    let get_energy := fun (a_state : MomentumState) =>
      a_state.1 ^ 2 - turn * a_state.1 * a_state.2 + momentum * a_state.2 ^ 2
    get_energy (TAKE_MOMENTUM_STEP learning_rate momentum strength state)
        = momentum * get_energy state
      ∧ 4 * momentum * get_energy state
          = (2 * momentum * state.2 - turn * state.1) ^ 2
            + (4 * momentum - turn ^ 2) * state.1 ^ 2 := by
  intro turn get_energy
  constructor
  -- The energy of the next state, written out.
  · show ((1 + momentum - learning_rate * strength) * state.1
            - momentum * state.2) ^ 2
          - turn * ((1 + momentum - learning_rate * strength) * state.1
              - momentum * state.2) * state.1
          + momentum * state.1 ^ 2
        = momentum * (state.1 ^ 2 - turn * state.1 * state.2
            + momentum * state.2 ^ 2)
    simp only [turn]
    ring
  · simp only [get_energy]
    ring

variable {Parts Weights : Type*} [Fintype Parts] [AddCommGroup Weights]
  [Module ℝ Weights]

/-- **An average of steps is a step on the average.** Let each client `k`,
holding the share `shares k` of the data, take one step from the same weights
on its own gradient. The average of where they land is one step on the
gradient of all the data. -/
theorem average_of_steps_is_a_step_on_the_average
    {shares : Parts → ℝ}
    (shares_sum_to_one : ∑ k, shares k = 1)
    (learning_rate : ℝ)
    (weights : Weights)
    (gradients : Parts → Weights) :
    let averaged_step : Weights :=
      ∑ k, shares k • (weights - learning_rate • gradients k)
    let step_on_average : Weights :=
      weights - learning_rate • ∑ k, shares k • gradients k
    averaged_step = step_on_average := by
  unfold_named_pieces
  simp only [smul_sub, Finset.sum_sub_distrib, ← Finset.sum_smul,
    shares_sum_to_one, one_smul, Finset.smul_sum]
  congr 1
  exact Finset.sum_congr rfl fun k _ => smul_comm _ _ _

/-- **A step on a random example is the full step on average.** -/
theorem step_on_a_random_example_is_the_full_step_on_average
    [Nonempty Parts]
    (learning_rate : ℝ)
    (weights : Weights)
    (gradients : Parts → Weights) :
    let mean_of_steps : Weights :=
      (Fintype.card Parts : ℝ)⁻¹
        • ∑ i, (weights - learning_rate • gradients i)
    let step_on_mean : Weights :=
      weights - learning_rate
        • ((Fintype.card Parts : ℝ)⁻¹ • ∑ i, gradients i)
    mean_of_steps = step_on_mean := by
  unfold_named_pieces
  have card_ne_zero : (Fintype.card Parts : ℝ) ≠ 0 := by
    exact_mod_cast Fintype.card_ne_zero
  -- Equal shares `1 / card` sum to one.
  have equal_shares_sum_to_one :
      ∑ _k : Parts, (Fintype.card Parts : ℝ)⁻¹ = 1 := by
    rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul,
      mul_inv_cancel₀ card_ne_zero]
  have averaged :
      ∑ k, (Fintype.card Parts : ℝ)⁻¹
          • (weights - learning_rate • gradients k)
        = weights - learning_rate
          • ∑ k, (Fintype.card Parts : ℝ)⁻¹ • gradients k :=
    average_of_steps_is_a_step_on_the_average equal_shares_sum_to_one
      learning_rate weights gradients
  rwa [← Finset.smul_sum, ← Finset.smul_sum] at averaged

/-! ### No learning rate beats the gap over the sum

In plain English. Gradient descent multiplies the error along a direction of
strength `s` by `1 - learning_rate * s` at every step. Take the weakest and the
strongest direction. A small learning rate leaves the weakest one nearly
untouched, and a large one makes the strongest one swing. The best that one
learning rate can do for both is the factor
`(strongest - weakest) / (strongest + weakest)`, reached at
`learning_rate = 2 / (strongest + weakest)`. If both factors were smaller, the
weakest direction would need `learning_rate * (strongest + weakest) > 2` and
the strongest would need it under 2. This is the classical best rate of
gradient descent on a quadratic; the ratio `strongest / weakest` is the
condition number. -/

/-- **No learning rate shrinks both the weakest and the strongest direction
faster than the gap over the sum**, and `2 / (strongest + weakest)` reaches
it. -/
theorem no_learning_rate_shrinks_the_weakest_and_the_strongest_direction_faster_than_the_gap_over_the_sum
    {weakest strongest : ℝ}
    (weakest_pos : 0 < weakest)
    (weakest_le_strongest : weakest ≤ strongest)
    (learning_rate : ℝ) :
    let best_factor := (strongest - weakest) / (strongest + weakest)
    let get_worst_factor := fun (a_learning_rate : ℝ) =>
      max |1 - a_learning_rate * weakest| |1 - a_learning_rate * strongest|
    best_factor ≤ get_worst_factor learning_rate
      ∧ get_worst_factor (2 / (strongest + weakest)) = best_factor := by
  intro best_factor get_worst_factor
  have strongest_pos : 0 < strongest :=
    lt_of_lt_of_le weakest_pos weakest_le_strongest
  have sum_pos : 0 < strongest + weakest := by linarith
  constructor
  · by_contra both_are_smaller
    simp only [get_worst_factor, best_factor, not_le, max_lt_iff]
      at both_are_smaller
    obtain ⟨the_weakest_shrinks, the_strongest_shrinks⟩ := both_are_smaller
    have from_the_weakest := (abs_lt.mp the_weakest_shrinks).2
    have from_the_strongest := (abs_lt.mp the_strongest_shrinks).1
    rw [lt_div_iff₀ sum_pos] at from_the_weakest
    rw [neg_lt, lt_div_iff₀ sum_pos] at from_the_strongest
    -- The weakest wants the rate above the balance, the strongest below it.
    have rate_is_large :
        0 < weakest * (learning_rate * (strongest + weakest) - 2) := by
      nlinarith
    have rate_is_small :
        0 < strongest * (2 - learning_rate * (strongest + weakest)) := by
      nlinarith
    have rate_is_above_two :=
      (mul_pos_iff_of_pos_left weakest_pos).mp rate_is_large
    have rate_is_below_two :=
      (mul_pos_iff_of_pos_left strongest_pos).mp rate_is_small
    linarith
  · simp only [get_worst_factor, best_factor]
    have at_the_weakest :
        1 - 2 / (strongest + weakest) * weakest
          = (strongest - weakest) / (strongest + weakest) := by
      field_simp
      ring
    have at_the_strongest :
        1 - 2 / (strongest + weakest) * strongest
          = -((strongest - weakest) / (strongest + weakest)) := by
      field_simp
      ring
    rw [at_the_weakest, at_the_strongest, abs_neg, max_self]
    exact abs_of_nonneg (div_nonneg (by linarith) sum_pos.le)

end SquigglyLine
