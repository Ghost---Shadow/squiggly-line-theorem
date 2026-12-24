import Mathlib

/-!
# Do weight decay and early stopping give the floor that label smoothing gives

Page: `book/fundamentals-classification/classification/README.md`.

One weight, one example with input `input > 0` and the hard label "yes". The lead of the score is
`input × weight`. The log loss is `log (1 + exp (-lead))`, and `1 / (1 + exp lead)` is the share
still missing, so the gradient step on the weight is `rate × input / (1 + exp lead)`.

**Plain English, weight decay.** At a lowest point of `log loss + decay / 2 × weight²` the slope
is zero: `decay × weight = input / (1 + exp lead)`. Multiply by the input:
`decay × lead = input² / (1 + exp lead)`. The left side rises with the lead and the right side
falls, and the right side is larger for a larger input. So the lead at rest is larger for a larger
input.

**Plain English, early stopping.** A step moves the lead by `rate × input² / (1 + exp lead)`. The
map `lead ↦ lead + push / (1 + exp lead)` never falls when `push ≤ 4`, and it is larger for a
larger push. So by induction, after any number of steps from zero the lead is larger for a larger
input. It is at most `step_count × rate × input²`, so it is finite.

**Plain English, label smoothing.** With the label `smoothed` in `(0, 1)` the slope is
`input × (share - smoothed)`, zero exactly when the share is the label, so the lead at rest is
`log (smoothed / (1 - smoothed))` for every input.

So all three keep the lead finite, and only label smoothing gives the same lead whatever the size
of the input.
-/

namespace HardLabelFloors

/-- With hard labels and a weight decay, the lead at a lowest point is larger for a larger input:
the floor is not the same for every example. -/
theorem weight_decay_gives_a_larger_lead_to_a_larger_input
    {small large decay small_weight large_weight : ℝ}
    (small_pos : 0 < small) (small_lt_large : small < large) (decay_pos : 0 < decay)
    (small_is_lowest : IsLocalMin
      (fun weight => Real.log (1 + Real.exp (-(small * weight))) + decay / 2 * weight ^ 2)
      small_weight)
    (large_is_lowest : IsLocalMin
      (fun weight => Real.log (1 + Real.exp (-(large * weight))) + decay / 2 * weight ^ 2)
      large_weight) :
    small * small_weight < large * large_weight := by
  have at_rest : ∀ input weight : ℝ,
      IsLocalMin (fun w => Real.log (1 + Real.exp (-(input * w))) + decay / 2 * w ^ 2) weight →
      decay * (input * weight) = input ^ 2 / (1 + Real.exp (input * weight)) := by
    intro input weight lowest
    have inner_slope : HasDerivAt (fun w => 1 + Real.exp (-(input * w)))
        (Real.exp (-(input * weight)) * -input) weight := by
      have linear : HasDerivAt (fun w => -(input * w)) (-input) weight := by
        have negated := ((hasDerivAt_id weight).const_mul input).neg
        rw [mul_one] at negated
        exact negated
      exact linear.exp.const_add 1
    have argument_pos : 0 < 1 + Real.exp (-(input * weight)) := by positivity
    have square_slope : HasDerivAt (fun w => decay / 2 * w ^ 2) (decay * weight) weight := by
      refine ((hasDerivAt_pow 2 weight).const_mul (decay / 2)).congr_deriv ?_
      push_cast
      ring
    have slope_is_zero := lowest.hasDerivAt_eq_zero
      ((inner_slope.log argument_pos.ne').add square_slope)
    have share : Real.exp (-(input * weight)) / (1 + Real.exp (-(input * weight)))
        = 1 / (1 + Real.exp (input * weight)) := by
      rw [Real.exp_neg]
      field_simp
      ring
    have decay_times_weight : decay * weight = input / (1 + Real.exp (input * weight)) := by
      have : Real.exp (-(input * weight)) * -input / (1 + Real.exp (-(input * weight)))
          = -(input / (1 + Real.exp (input * weight))) := by
        rw [show Real.exp (-(input * weight)) * -input / (1 + Real.exp (-(input * weight)))
            = -input * (Real.exp (-(input * weight)) / (1 + Real.exp (-(input * weight)))) by
          ring, share]
        ring
      linarith
    linear_combination input * decay_times_weight
  have small_rest := at_rest small small_weight small_is_lowest
  have large_rest := at_rest large large_weight large_is_lowest
  by_contra not_larger
  have leads : large * large_weight ≤ small * small_weight := not_lt.mp not_larger
  have shares : Real.exp (large * large_weight) ≤ Real.exp (small * small_weight) :=
    Real.exp_le_exp.mpr leads
  have squares : small ^ 2 < large ^ 2 := by nlinarith
  have : small ^ 2 / (1 + Real.exp (small * small_weight))
      < large ^ 2 / (1 + Real.exp (large * large_weight)) := by
    apply div_lt_div₀ squares (by linarith) (by positivity) (by positivity)
  rw [← small_rest, ← large_rest] at this
  exact absurd (mul_le_mul_of_nonneg_left leads decay_pos.le) (not_le.mpr this)

/-- The lead after `step_count` steps of gradient descent from a zero weight, where `push` is
`rate × input²`. -/
noncomputable def LEAD_AFTER_STEPS (push : ℝ) : ℕ → ℝ
  | 0 => 0
  | step_count + 1 =>
      let lead := LEAD_AFTER_STEPS push step_count
      lead + push / (1 + Real.exp lead)

/-- One step never turns two leads round, as long as the push is at most four. -/
theorem a_step_keeps_the_order_of_two_leads {push : ℝ} (push_not_negative : 0 ≤ push)
    (push_at_most_four : push ≤ 4) :
    Monotone (fun lead : ℝ => lead + push / (1 + Real.exp lead)) := by
  have slope : ∀ lead : ℝ, HasDerivAt (fun x => x + push / (1 + Real.exp x))
      (1 + -(push * Real.exp lead) / (1 + Real.exp lead) ^ 2) lead := by
    intro lead
    have bottom : HasDerivAt (fun x => 1 + Real.exp x) (Real.exp lead) lead :=
      (Real.hasDerivAt_exp lead).const_add 1
    have fraction := (hasDerivAt_const lead push).div bottom (by positivity)
    have both := (hasDerivAt_id lead).add fraction
    refine both.congr_deriv ?_
    ring
  refine monotone_of_hasDerivAt_nonneg slope fun lead => ?_
  have exp_pos := Real.exp_pos lead
  have bounded : push * Real.exp lead ≤ (1 + Real.exp lead) ^ 2 := by
    nlinarith [sq_nonneg (Real.exp lead - 1)]
  have : push * Real.exp lead / (1 + Real.exp lead) ^ 2 ≤ 1 :=
    (div_le_one (by positivity)).mpr bounded
  rw [Pi.zero_apply, neg_div]
  linarith

/-- With hard labels and a fixed number of steps, the lead is finite and it is larger for a
larger input. -/
theorem stopping_early_gives_a_finite_lead_that_is_larger_for_a_larger_input
    {small_push large_push : ℝ} (small_pos : 0 < small_push) (small_lt_large : small_push < large_push)
    (large_at_most_four : large_push ≤ 4) (step_count : ℕ) (at_least_one : 0 < step_count) :
    LEAD_AFTER_STEPS small_push step_count < LEAD_AFTER_STEPS large_push step_count ∧
      LEAD_AFTER_STEPS large_push step_count ≤ step_count * large_push := by
  have large_pos : 0 < large_push := small_pos.trans small_lt_large
  constructor
  · induction step_count, at_least_one using Nat.le_induction with
    | base =>
      simp only [zero_add, LEAD_AFTER_STEPS, Real.exp_zero]
      linarith
    | succ step_count _ earlier =>
      simp only [LEAD_AFTER_STEPS]
      calc LEAD_AFTER_STEPS small_push step_count
              + small_push / (1 + Real.exp (LEAD_AFTER_STEPS small_push step_count))
          ≤ LEAD_AFTER_STEPS large_push step_count
              + small_push / (1 + Real.exp (LEAD_AFTER_STEPS large_push step_count)) :=
            a_step_keeps_the_order_of_two_leads small_pos.le
              (small_lt_large.le.trans large_at_most_four) earlier.le
        _ < LEAD_AFTER_STEPS large_push step_count
              + large_push / (1 + Real.exp (LEAD_AFTER_STEPS large_push step_count)) := by
            gcongr
  · clear at_least_one
    induction step_count with
    | zero => simp [LEAD_AFTER_STEPS]
    | succ step_count earlier =>
      simp only [LEAD_AFTER_STEPS]
      push_cast
      have small_step : large_push / (1 + Real.exp (LEAD_AFTER_STEPS large_push step_count))
          ≤ large_push :=
        div_le_self large_pos.le (by linarith [Real.exp_pos (LEAD_AFTER_STEPS large_push step_count)])
      linarith

/-- With a smoothed label the lead at a lowest point is the same for every input. -/
theorem label_smoothing_gives_every_input_the_same_lead
    {input smoothed weight : ℝ} (input_pos : 0 < input) (below_one : smoothed < 1)
    (lowest : IsLocalMin
      (fun w => Real.log (1 + Real.exp (input * w)) - smoothed * (input * w)) weight) :
    input * weight = Real.log (smoothed / (1 - smoothed)) := by
  have linear : HasDerivAt (fun w => input * w) input weight := by
    simpa using (hasDerivAt_id weight).const_mul input
  have argument_pos : 0 < 1 + Real.exp (input * weight) := by positivity
  have slope_is_zero := lowest.hasDerivAt_eq_zero
    (((linear.exp.const_add 1).log argument_pos.ne').sub (linear.const_mul smoothed))
  rw [sub_eq_zero, div_eq_iff argument_pos.ne'] at slope_is_zero
  have share : Real.exp (input * weight) = smoothed * (1 + Real.exp (input * weight)) := by
    have := slope_is_zero
    have cancelled : Real.exp (input * weight) * input
        = (smoothed * (1 + Real.exp (input * weight))) * input := by
      rw [this]; ring
    exact mul_right_cancel₀ input_pos.ne' cancelled
  have odds : Real.exp (input * weight) = smoothed / (1 - smoothed) := by
    rw [eq_div_iff (by linarith : 1 - smoothed ≠ 0)]
    linear_combination share
  rw [← odds, Real.log_exp]

end HardLabelFloors
