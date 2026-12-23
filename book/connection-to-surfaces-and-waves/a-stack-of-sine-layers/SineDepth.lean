/-
Depth against width, for stacks of sine layers with bounded weights.

The stack is `sin(weight × sin(weight × ... sin(weight × x)))`, one unit in
each layer. One hidden layer of sine units is
`offset + sum over units of outer × sin(inner × x + phase)`.

With every inner weight at most `weight` in size and every outer weight at most
`outer_bound`, one hidden layer needs at least
`(1 - tolerance) × (2 × weight / π) ^ depth / (outer_bound × weight)` units to
stay within `tolerance` of the stack. For `weight` above `π / 2` that number
grows exponentially with the depth, while the stack itself has one unit per
layer.

Why. The stack climbs from 0 to 1 within a distance of `(π / (2 × weight)) ^
depth`, because each layer multiplies the slope at zero by the weight. It is
odd, so it falls to -1 the same distance to the left. A model that stays close
to it has to climb as steeply, and one hidden layer can only be as steep as the
sum of the sizes of its outer weights times its inner weights.

What this does not cover: unbounded weights. One sine unit with a large enough
inner weight turns as often as wanted.

| Name                  | Meaning                                  |
|-----------------------|------------------------------------------|
| `DRAW_SINE_STACK`     | `depth` sine layers of one unit each     |
| `DRAW_SINE_LAYER`     | one hidden layer of sine units           |
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

namespace SquigglyLine.SineDepth

open Real Set

/-- `depth` sine layers, each with the same weight.
Python: `for _ in range(depth): x = sin(weight * x)`. -/
noncomputable def DRAW_SINE_STACK (weight : ℝ) (depth : ℕ) : ℝ → ℝ :=
  (fun input => sin (weight * input))^[depth]

/-- One hidden layer of sine units.
Python: `offset + sum(c * sin(w * x + b) for c, w, b in units)`. -/
noncomputable def DRAW_SINE_LAYER
    {unit_count : ℕ}
    (outer inner phase : Fin unit_count → ℝ)
    (offset : ℝ)
    (input : ℝ) : ℝ :=
  offset + ∑ unit_index,
    outer unit_index * sin (inner unit_index * input + phase unit_index)

/-- The stack is odd. -/
theorem the_sine_stack_is_odd (weight : ℝ) (depth : ℕ) (input : ℝ) :
    DRAW_SINE_STACK weight depth (-input)
      = -DRAW_SINE_STACK weight depth input := by
  induction depth with
  | zero => rfl
  | succ depth previous =>
    simp only [DRAW_SINE_STACK, Function.iterate_succ_apply'] at previous ⊢
    rw [previous, mul_neg, sin_neg]

/-- **The stack climbs to 1 within `(π / (2 × weight)) ^ depth` of zero.** -/
theorem the_sine_stack_climbs_to_one_within_a_distance_that_shrinks_with_depth
    (weight : ℝ)
    (weight_large : π / 2 ≤ weight)
    (depth : ℕ) :
    ∃ climb : ℝ, 0 < climb
      ∧ climb * (2 * weight / π) ^ depth ≤ 1
      ∧ DRAW_SINE_STACK weight depth climb = 1 := by
  have weight_positive : 0 < weight := lt_of_lt_of_le (by positivity) weight_large
  have quarter_over_weight_small : π / (2 * weight) ≤ 1 := by
    rw [div_le_one (by positivity)]
    linarith
  -- what is carried up the layers
  suffices carried : ∃ climb : ℝ, 0 < climb
      ∧ DRAW_SINE_STACK weight depth climb = 1
      ∧ ContinuousOn (DRAW_SINE_STACK weight depth) (Icc 0 climb)
      ∧ MonotoneOn (DRAW_SINE_STACK weight depth) (Icc 0 climb)
      ∧ ∀ input ∈ Icc 0 climb,
          (2 * weight / π) ^ depth * input
            ≤ DRAW_SINE_STACK weight depth input by
    obtain ⟨climb, positive, top, _, _, above_line⟩ := carried
    refine ⟨climb, positive, ?_, top⟩
    have := above_line climb (right_mem_Icc.mpr positive.le)
    rw [top, mul_comm] at this
    exact this
  induction depth with
  | zero =>
    refine ⟨1, one_pos, rfl, continuousOn_id, monotoneOn_id, ?_⟩
    intro input _
    simp [DRAW_SINE_STACK]
  | succ depth previous =>
    obtain ⟨climb, positive, top, continuous, monotone, above_line⟩ := previous
    have layer : ∀ input, DRAW_SINE_STACK weight (depth + 1) input
        = sin (weight * DRAW_SINE_STACK weight depth input) := fun input => by
      simp only [DRAW_SINE_STACK, Function.iterate_succ_apply']
    have at_zero : DRAW_SINE_STACK weight depth 0 = 0 := by
      have := the_sine_stack_is_odd weight depth 0
      rw [neg_zero] at this
      linarith
    -- the point where the lower layers reach a quarter turn over the weight
    have target_in_range : π / (2 * weight)
        ∈ Icc (DRAW_SINE_STACK weight depth 0)
            (DRAW_SINE_STACK weight depth climb) := by
      rw [at_zero, top]
      exact ⟨by positivity, quarter_over_weight_small⟩
    obtain ⟨next_climb, next_in, reaches⟩ :=
      intermediate_value_Icc positive.le continuous target_in_range
    have next_positive : 0 < next_climb := by
      rcases next_in.1.eq_or_lt with zero | positive
      · rw [← zero, at_zero] at reaches
        exact absurd reaches (by positivity)
      · exact positive
    have shorter : Icc 0 next_climb ⊆ Icc 0 climb :=
      Icc_subset_Icc_right next_in.2
    have phase_in : ∀ input ∈ Icc 0 next_climb,
        0 ≤ weight * DRAW_SINE_STACK weight depth input
          ∧ weight * DRAW_SINE_STACK weight depth input ≤ π / 2 := by
      intro input inside
      have from_zero := monotone (left_mem_Icc.mpr positive.le)
        (shorter inside) inside.1
      have to_top := monotone (shorter inside) next_in inside.2
      rw [at_zero] at from_zero
      rw [reaches] at to_top
      refine ⟨mul_nonneg weight_positive.le from_zero, ?_⟩
      calc weight * DRAW_SINE_STACK weight depth input
          ≤ weight * (π / (2 * weight)) :=
            mul_le_mul_of_nonneg_left to_top weight_positive.le
        _ = π / 2 := by field_simp
    refine ⟨next_climb, next_positive, ?_, ?_, ?_, ?_⟩
    · rw [layer, reaches, show weight * (π / (2 * weight)) = π / 2 by field_simp,
        sin_pi_div_two]
    · rw [show DRAW_SINE_STACK weight (depth + 1)
          = fun input => sin (weight * DRAW_SINE_STACK weight depth input)
          from funext layer]
      exact continuous_sin.comp_continuousOn
        ((continuous.mono shorter).const_smul weight)
    · intro first first_in second second_in ordered
      rw [layer, layer]
      refine monotoneOn_sin ?_ ?_
        (mul_le_mul_of_nonneg_left
          (monotone (shorter first_in) (shorter second_in) ordered)
          weight_positive.le)
      · exact ⟨by linarith [(phase_in first first_in).1, pi_pos],
          (phase_in first first_in).2⟩
      · exact ⟨by linarith [(phase_in second second_in).1, pi_pos],
          (phase_in second second_in).2⟩
    · intro input inside
      rw [layer]
      have jordan := mul_le_sin (phase_in input inside).1 (phase_in input inside).2
      calc (2 * weight / π) ^ (depth + 1) * input
          = 2 / π * (weight * ((2 * weight / π) ^ depth * input)) := by
            rw [pow_succ]
            ring
        _ ≤ 2 / π * (weight * DRAW_SINE_STACK weight depth input) := by
            have := above_line input (shorter inside)
            gcongr
        _ ≤ sin (weight * DRAW_SINE_STACK weight depth input) := jordan

/-- One hidden layer of sines is no steeper than the summed sizes of its outer
weights times its inner weights. -/
theorem one_sine_layer_with_bounded_weights_is_no_steeper_than_its_width_allows
    {unit_count : ℕ}
    (outer inner phase : Fin unit_count → ℝ)
    (offset outer_bound weight : ℝ)
    (outer_small : ∀ unit_index, |outer unit_index| ≤ outer_bound)
    (inner_small : ∀ unit_index, |inner unit_index| ≤ weight)
    (first second : ℝ) :
    |DRAW_SINE_LAYER outer inner phase offset first
        - DRAW_SINE_LAYER outer inner phase offset second|
      ≤ unit_count * (outer_bound * weight) * |first - second| := by
  have one_unit : ∀ unit_index : Fin unit_count,
      |outer unit_index * sin (inner unit_index * first + phase unit_index)
        - outer unit_index * sin (inner unit_index * second + phase unit_index)|
      ≤ outer_bound * weight * |first - second| := by
    intro unit_index
    have sine_gap : ∀ left right : ℝ, |sin left - sin right| ≤ |left - right| := by
      intro left right
      have := lipschitzWith_sin.dist_le_mul left right
      simpa [Real.dist_eq] using this
    have gap := sine_gap (inner unit_index * first + phase unit_index)
      (inner unit_index * second + phase unit_index)
    rw [show inner unit_index * first + phase unit_index
          - (inner unit_index * second + phase unit_index)
        = inner unit_index * (first - second) by ring, abs_mul] at gap
    rw [← mul_sub, abs_mul, mul_assoc]
    have outer_bound_nonneg : 0 ≤ outer_bound :=
      (abs_nonneg _).trans (outer_small unit_index)
    exact mul_le_mul (outer_small unit_index)
      (gap.trans (mul_le_mul_of_nonneg_right (inner_small unit_index)
        (abs_nonneg _)))
      (abs_nonneg _) outer_bound_nonneg
  unfold DRAW_SINE_LAYER
  rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans
    ((Finset.sum_le_sum (fun unit_index _ => one_unit unit_index)).trans ?_)
  simp [mul_assoc]

/-- **Depth separation for sine layers with bounded weights.** One hidden layer
that stays within `tolerance` of the stack needs a number of units that grows
like `(2 × weight / π) ^ depth`. -/
theorem one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack
    {unit_count : ℕ}
    (outer inner phase : Fin unit_count → ℝ)
    (offset outer_bound weight tolerance : ℝ)
    (depth : ℕ)
    (weight_large : π / 2 ≤ weight)
    (outer_small : ∀ unit_index, |outer unit_index| ≤ outer_bound)
    (inner_small : ∀ unit_index, |inner unit_index| ≤ weight)
    (stays_close : ∀ input,
      |DRAW_SINE_LAYER outer inner phase offset input
        - DRAW_SINE_STACK weight depth input| ≤ tolerance) :
    (1 - tolerance) * (2 * weight / π) ^ depth
      ≤ unit_count * (outer_bound * weight) := by
  obtain ⟨climb, positive, short, top⟩ :=
    the_sine_stack_climbs_to_one_within_a_distance_that_shrinks_with_depth
      weight weight_large depth
  have bottom : DRAW_SINE_STACK weight depth (-climb) = -1 := by
    rw [the_sine_stack_is_odd, top]
  have steep := one_sine_layer_with_bounded_weights_is_no_steeper_than_its_width_allows
    outer inner phase offset outer_bound weight outer_small inner_small
    climb (-climb)
  have close_right := abs_le.mp (stays_close climb)
  have close_left := abs_le.mp (stays_close (-climb))
  rw [top] at close_right
  rw [bottom] at close_left
  have climbs : 2 - 2 * tolerance
      ≤ unit_count * (outer_bound * weight) * (2 * climb) := by
    have width : |climb - -climb| = 2 * climb := by
      rw [sub_neg_eq_add, abs_of_pos (by linarith)]
      ring
    rw [width] at steep
    have := (abs_le.mp steep).2
    linarith [close_right.1, close_left.2]
  have slope_nonneg : (0 : ℝ) ≤ unit_count * (outer_bound * weight) := by
    rcases Nat.eq_zero_or_pos unit_count with none | some_units
    · simp [none]
    · have weight_nonneg : 0 ≤ weight :=
        (abs_nonneg _).trans (inner_small ⟨0, some_units⟩)
      have bound_nonneg : 0 ≤ outer_bound :=
        (abs_nonneg _).trans (outer_small ⟨0, some_units⟩)
      positivity
  have power_positive : 0 < (2 * weight / π) ^ depth := by
    have : 0 < weight := lt_of_lt_of_le (by positivity) weight_large
    positivity
  calc (1 - tolerance) * (2 * weight / π) ^ depth
      ≤ (unit_count * (outer_bound * weight) * climb)
          * (2 * weight / π) ^ depth :=
        mul_le_mul_of_nonneg_right (by linarith) power_positive.le
    _ = unit_count * (outer_bound * weight)
          * (climb * (2 * weight / π) ^ depth) := by ring
    _ ≤ unit_count * (outer_bound * weight) * 1 :=
        mul_le_mul_of_nonneg_left short slope_nonneg
    _ = unit_count * (outer_bound * weight) := mul_one _

end SquigglyLine.SineDepth
