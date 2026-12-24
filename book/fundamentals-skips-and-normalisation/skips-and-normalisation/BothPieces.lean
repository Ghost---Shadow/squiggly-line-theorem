/-
A skip and an amplifier, each alone and together, in the model of polarizer
plates.

In plain English. Light goes through a stack of plates.

* A bypass alone, on aligned plates, doubles the light at every plate: after
  `n` plates it is `2 ^ n` times as strong.
* An amplifier alone cannot bring back what a crossed plate blocked: every
  later plate passes on nothing.
* With both, full-strength light stays at full strength after any number of
  plates, whatever their axes, crossed ones included, because the bypass keeps
  the light alive and the amplifier keeps its size.

So in this model each piece fails alone and the two together do not. This is
not a proof that a network needs both: turn the branch of the bypass down to
one over the number of plates and the light keeps a size between one and `e`
with no amplifier at all.

* `a_skip_alone_and_an_amplifier_alone_each_fail_and_together_keep_the_size`
* `a_skip_turned_down_to_one_over_the_depth_keeps_the_size_with_no_amplifier`
-/
import Mathlib.Analysis.Complex.Exponential
import «fundamentals-signals-through-depth».«signals-through-depth».SkipAndNorm

namespace SquigglyLine

variable {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]

/-- A stack of plates, each with a bypass and then an amplifier, lit along
`axes 0`. -/
noncomputable def PASS_THROUGH_NORMED_SKIP_PLATES
    (axes : PlateAxes Space) : LightAfterEachPlate Space
  | 0 => axes 0
  | plate_count + 1 =>
    RENORMALIZE
      (PASS_THROUGH_SKIP_PLATE (axes (plate_count + 1))
        (PASS_THROUGH_NORMED_SKIP_PLATES axes plate_count))

/-- **Each alone fails, together they do not.** The first part is the bypass
alone on aligned plates, the second the amplifier alone after a crossed plate,
the third the two together on any plates. -/
theorem a_skip_alone_and_an_amplifier_alone_each_fail_and_together_keep_the_size
    (axes : PlateAxes Space)
    (axes_have_length_one : ∀ plate_index, ‖axes plate_index‖ = 1)
    (crossed_at : ℕ)
    (one_plate_is_crossed :
      inner ℝ (axes (crossed_at + 1))
        (PASS_THROUGH_NORMED_PLATES axes crossed_at) = 0)
    (plate_count : ℕ) :
    let skip_alone :=
      (PASS_THROUGH_SKIP_PLATE (axes 0))^[plate_count] (axes 0)
    let amplifier_alone :=
      PASS_THROUGH_NORMED_PLATES axes (crossed_at + 1 + plate_count)
    let both := PASS_THROUGH_NORMED_SKIP_PLATES axes plate_count
    ‖skip_alone‖ = 2 ^ plate_count
      ∧ amplifier_alone = 0
      ∧ ‖both‖ = 1 := by
  intro skip_alone amplifier_alone both
  refine ⟨?_, ?_, ?_⟩
  · -- the bypass alone: the light doubles at every aligned plate
    have doubles : ∀ n : ℕ,
        (PASS_THROUGH_SKIP_PLATE (axes 0))^[n] (axes 0)
          = (2 : ℝ) ^ n • axes 0 := by
      intro n
      induction n with
      | zero => simp
      | succ n ih =>
        rw [Function.iterate_succ_apply', ih, PASS_THROUGH_SKIP_PLATE,
          PASS_THROUGH_PLATE, real_inner_smul_right,
          real_inner_self_eq_norm_sq, axes_have_length_one, one_pow, mul_one,
          ← add_smul, pow_succ, mul_two]
    simp only [skip_alone]
    rw [doubles, norm_smul, axes_have_length_one, mul_one, norm_pow,
      Real.norm_ofNat]
  · -- the amplifier alone: nothing comes back after a crossed plate
    have dead : ∀ n : ℕ,
        PASS_THROUGH_NORMED_PLATES axes (crossed_at + 1 + n) = 0 := by
      intro n
      induction n with
      | zero =>
        rw [Nat.add_zero, PASS_THROUGH_NORMED_PLATES]
        exact amplifier_cannot_raise_the_dead one_plate_is_crossed
      | succ n ih =>
        rw [← Nat.add_assoc, PASS_THROUGH_NORMED_PLATES, ih]
        exact amplifier_cannot_raise_the_dead (inner_zero_right _)
    exact dead plate_count
  · -- both: the bypass keeps the light alive, the amplifier keeps its size
    have full : ∀ n : ℕ, ‖PASS_THROUGH_NORMED_SKIP_PLATES axes n‖ = 1 := by
      intro n
      induction n with
      | zero => exact axes_have_length_one 0
      | succ n ih =>
        rw [PASS_THROUGH_NORMED_SKIP_PLATES]
        refine amplifier_gives_full_strength (norm_pos_iff.mp ?_)
        have never_dims :
            ‖PASS_THROUGH_NORMED_SKIP_PLATES axes n‖
              ≤ ‖PASS_THROUGH_SKIP_PLATE (axes (n + 1))
                  (PASS_THROUGH_NORMED_SKIP_PLATES axes n)‖ :=
          plate_with_bypass_never_dims (axes_have_length_one _) _
        linarith
    exact full plate_count

/-- A plate whose branch is turned down: only the share `branch` of what goes
through the plate is added to the light that went around. -/
noncomputable def PASS_THROUGH_GENTLE_SKIP_PLATE
    (branch : ℝ) (axis light : Space) : Space :=
  light + branch • PASS_THROUGH_PLATE axis light

/-- The light after the first `plate_count` gentle plates. -/
noncomputable def PASS_THROUGH_GENTLE_SKIP_PLATES
    (branch : ℝ) (axes : PlateAxes Space) : LightAfterEachPlate Space
  | 0 => axes 0
  | plate_count + 1 =>
    PASS_THROUGH_GENTLE_SKIP_PLATE branch (axes (plate_count + 1))
      (PASS_THROUGH_GENTLE_SKIP_PLATES branch axes plate_count)

/-- **No amplifier needed for a gentle branch.** With the branch at one over the
depth, the light keeps a size between one and `e` through the whole stack,
whatever the axes. -/
theorem a_skip_turned_down_to_one_over_the_depth_keeps_the_size_with_no_amplifier
    (axes : PlateAxes Space)
    (axes_have_length_one : ∀ plate_index, ‖axes plate_index‖ = 1)
    (depth plate_count : ℕ)
    (the_depth_is_positive : 0 < depth)
    (within_the_stack : plate_count ≤ depth) :
    let branch : ℝ := 1 / depth
    let strength :=
      ‖PASS_THROUGH_GENTLE_SKIP_PLATES branch axes plate_count‖
    1 ≤ strength ∧ strength ≤ Real.exp 1 := by
  intro branch strength
  have branch_not_negative : 0 ≤ branch := by
    simp only [branch]; positivity
  have one_plate : ∀ axis light : Space, ‖axis‖ = 1 →
      ‖light‖ ≤ ‖PASS_THROUGH_GENTLE_SKIP_PLATE branch axis light‖
        ∧ ‖PASS_THROUGH_GENTLE_SKIP_PLATE branch axis light‖
          ≤ (1 + branch) * ‖light‖ := by
    intro axis light axis_has_length_one
    constructor
    · refine (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp ?_
      rw [PASS_THROUGH_GENTLE_SKIP_PLATE, PASS_THROUGH_PLATE, smul_smul,
        norm_add_sq_real, real_inner_smul_right, real_inner_comm axis light]
      have cross_term :
          0 ≤ branch * inner ℝ axis light * inner ℝ axis light := by
        rw [mul_assoc]
        exact mul_nonneg branch_not_negative (mul_self_nonneg _)
      nlinarith [sq_nonneg
        ‖(branch * inner ℝ axis light) • axis‖, cross_term]
    · have shadow_is_short : ‖PASS_THROUGH_PLATE axis light‖ ≤ ‖light‖ := by
        rw [plate_keeps_length_of_the_overlap axis_has_length_one]
        have := abs_real_inner_le_norm axis light
        rwa [axis_has_length_one, one_mul] at this
      calc ‖PASS_THROUGH_GENTLE_SKIP_PLATE branch axis light‖
          ≤ ‖light‖ + ‖branch • PASS_THROUGH_PLATE axis light‖ :=
            norm_add_le _ _
        _ = ‖light‖ + branch * ‖PASS_THROUGH_PLATE axis light‖ := by
            rw [norm_smul, Real.norm_of_nonneg branch_not_negative]
        _ ≤ (1 + branch) * ‖light‖ := by
            nlinarith [mul_le_mul_of_nonneg_left shadow_is_short
              branch_not_negative]
  have along_the_stack : ∀ n : ℕ,
      1 ≤ ‖PASS_THROUGH_GENTLE_SKIP_PLATES branch axes n‖
        ∧ ‖PASS_THROUGH_GENTLE_SKIP_PLATES branch axes n‖
          ≤ (1 + branch) ^ n := by
    intro n
    induction n with
    | zero =>
      simp [PASS_THROUGH_GENTLE_SKIP_PLATES, axes_have_length_one]
    | succ n ih =>
      rw [PASS_THROUGH_GENTLE_SKIP_PLATES]
      have step := one_plate (axes (n + 1))
        (PASS_THROUGH_GENTLE_SKIP_PLATES branch axes n)
        (axes_have_length_one _)
      refine ⟨le_trans ih.1 step.1, le_trans step.2 ?_⟩
      rw [pow_succ']
      exact mul_le_mul_of_nonneg_left ih.2 (by linarith)
  refine ⟨(along_the_stack plate_count).1,
    le_trans (along_the_stack plate_count).2 ?_⟩
  have to_the_depth : (1 + branch) ^ plate_count ≤ (1 + branch) ^ depth :=
    pow_le_pow_right₀ (by linarith) within_the_stack
  have under_the_exponential :
      (1 + branch) ^ depth ≤ Real.exp branch ^ depth :=
    pow_le_pow_left₀ (by linarith)
      (by rw [add_comm]; exact Real.add_one_le_exp branch) depth
  have the_power : Real.exp branch ^ depth = Real.exp 1 := by
    rw [← Real.exp_nat_mul]
    congr 1
    simp only [branch]
    have : (depth : ℝ) ≠ 0 := by exact_mod_cast the_depth_is_positive.ne'
    field_simp
  exact le_trans to_the_depth (le_trans under_the_exponential the_power.le)

end SquigglyLine
