/-
A row of bumps with a random shift is an instance of the theorem for any
function.

In plain English. Put one Gaussian bump at every multiple of `2π`, all of one
width, and add them up. Then shift the whole row by a uniformly random amount
and squeeze it sideways by `frequency`. The centres are then `2π / frequency`
apart. This meets the three conditions of the theorem for any function.

* **Reach.** The row repeats every `2π`. Within half a period of any input
  there is a centre and there is a point half way between two centres, so
  every value between the value at a centre and the value half way is taken
  within that distance.
* **Slope.** The slope of one bump at `t` is at most `exp(-(t / width)² / 4)`
  over the width. These bounds add up over all the centres, uniformly over
  one period, and the row repeats, so the whole row has one slope limit.
* **Same distribution everywhere.** A uniformly random shift makes the output
  at every input the same random number.

Theorems:
* `the_row_of_bumps_repeats_every_two_pi`
* `the_row_of_bumps_has_a_slope_limit`
* `the_random_row_of_bumps_meets_the_conditions_of_the_theorem`
-/
import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Analysis.Real.Pi.Bounds
import «the-squiggly-line-theorem».«the-sine».RandomPhase
import «the-squiggly-line-theorem».«any-function».Instances
import «connection-to-the-shape-of-a-network».«the-lift».RadialBasis

namespace SquigglyLine

open Real NNReal

/-- The row of bumps: one bump of width `width` at every multiple of `2π`,
all added up.
Python: `sum(GET_BUMP(width, x - 2 * pi * n) for n in all_integers)`. -/
noncomputable def GET_ROW_OF_BUMPS
    (width input : ℝ) : ℝ :=
  ∑' n : ℤ, GET_BUMP width (input - 2 * π * n)

/-- `exp(-rate × n²)` adds up over all the integers. -/
theorem bell_heights_at_the_integers_add_up
    {rate : ℝ}
    (rate_pos : 0 < rate) :
    Summable fun n : ℤ => exp (-(rate * (n : ℝ) ^ 2)) := by
  have over_naturals : Summable fun n : ℕ => exp (-(rate * (n : ℝ) ^ 2)) := by
    refine Summable.of_nonneg_of_le (fun _ => (exp_pos _).le) (fun n => ?_)
      (summable_geometric_of_lt_one (exp_pos (-rate)).le
        (exp_lt_one_iff.mpr (neg_neg_of_pos rate_pos)))
    rw [← exp_nat_mul]
    refine exp_le_exp.mpr ?_
    have square_ge : (n : ℝ) ≤ (n : ℝ) ^ 2 := by
      exact_mod_cast Nat.le_self_pow two_ne_zero n
    nlinarith
  refine Summable.of_nat_of_neg ?_ ?_
  · simpa using over_naturals
  · simpa using over_naturals

/-- A centre `2πn` is far from an input of size at most `limit`. -/
theorem the_squared_distance_to_a_far_centre_is_large
    {input limit : ℝ}
    (input_is_within : |input| ≤ limit)
    (n : ℤ) :
    2 * π ^ 2 * (n : ℝ) ^ 2 - limit ^ 2 ≤ (input - 2 * π * n) ^ 2 := by
  have square_le : input ^ 2 ≤ limit ^ 2 := by
    rw [← sq_abs input]
    exact pow_le_pow_left₀ (abs_nonneg _) input_is_within 2
  nlinarith [sq_nonneg (2 * input - 2 * π * n)]

/-- The bumps of the row add up at every input. -/
theorem the_row_of_bumps_adds_up
    {width : ℝ}
    (width_pos : 0 < width)
    (input : ℝ) :
    Summable fun n : ℤ => GET_BUMP width (input - 2 * π * n) := by
  have rate_pos : 0 < π ^ 2 / width ^ 2 := by positivity
  refine Summable.of_nonneg_of_le (fun _ => (bump_is_greater_than_zero _ _).le)
    (fun n => ?_)
    ((bell_heights_at_the_integers_add_up rate_pos).mul_left
      (exp (|input| ^ 2 / (2 * width ^ 2))))
  rw [GET_BUMP, ← exp_add]
  refine exp_le_exp.mpr ?_
  have far := the_squared_distance_to_a_far_centre_is_large (le_refl |input|) n
  have same : |input| ^ 2 / (2 * width ^ 2) + -(π ^ 2 / width ^ 2 * (n : ℝ) ^ 2)
      = -(2 * π ^ 2 * (n : ℝ) ^ 2 - |input| ^ 2) / width ^ 2 / 2 := by
    field_simp
    ring
  rw [same, div_pow]
  refine div_le_div_of_nonneg_right ?_ zero_le_two
  rw [neg_div]
  exact neg_le_neg (div_le_div_of_nonneg_right far (sq_nonneg _))

/-- **The row repeats every `2π`.** -/
theorem the_row_of_bumps_repeats_every_two_pi
    (width : ℝ) :
    Function.Periodic (GET_ROW_OF_BUMPS width) (2 * π) := by
  intro input
  unfold GET_ROW_OF_BUMPS
  rw [← (Equiv.addRight (1 : ℤ)).tsum_eq
    (fun n : ℤ => GET_BUMP width (input + 2 * π - 2 * π * n))]
  refine tsum_congr fun n => ?_
  congr 1
  simp only [Equiv.coe_addRight, Int.cast_add, Int.cast_one]
  ring

/-- The slope of one bump is at most a wider bell over the width. -/
theorem the_slope_of_a_bump_is_below_a_wider_bell
    {width : ℝ}
    (width_pos : 0 < width)
    (offset : ℝ) :
    let slope := exp (-(offset / width) ^ 2 / 2) * (-(offset / width) / width)
    HasDerivAt (GET_BUMP width) slope offset
      ∧ |slope| ≤ exp (-(offset / width) ^ 2 / 4) / width := by
  intro slope
  constructor
  · have inner := (((hasDerivAt_id offset).div_const width).pow 2).neg.div_const 2
    have chain := inner.exp
    have value : exp (-(id offset / width) ^ 2 / 2)
        * (-(((2 : ℕ) : ℝ) * (id offset / width) ^ (2 - 1) * (1 / width)) / 2) = slope := by
      simp only [slope, id_eq, Nat.cast_ofNat, Nat.add_one_sub_one, pow_one]
      ring
    rw [← value]
    exact chain
  · have size : |offset / width| ≤ exp ((offset / width) ^ 2 / 4) := by
      have line_below := add_one_le_exp ((offset / width) ^ 2 / 4)
      nlinarith [sq_abs (offset / width), sq_nonneg (|offset / width| - 2)]
    show |exp (-(offset / width) ^ 2 / 2) * (-(offset / width) / width)|
      ≤ exp (-(offset / width) ^ 2 / 4) / width
    rw [abs_mul, abs_of_pos (exp_pos _), abs_div, abs_neg, abs_of_pos width_pos,
      ← mul_div_assoc]
    refine div_le_div_of_nonneg_right ?_ width_pos.le
    calc exp (-(offset / width) ^ 2 / 2) * |offset / width|
        ≤ exp (-(offset / width) ^ 2 / 2) * exp ((offset / width) ^ 2 / 4) :=
          mul_le_mul_of_nonneg_left size (exp_pos _).le
      _ = exp (-(offset / width) ^ 2 / 4) := by
          rw [← exp_add]
          congr 1
          ring

/-- **The row of bumps has a slope limit.** -/
theorem the_row_of_bumps_has_a_slope_limit
    {width : ℝ}
    (width_pos : 0 < width) :
    ∃ slope_limit : ℝ≥0, LipschitzWith slope_limit (GET_ROW_OF_BUMPS width) := by
  -- One bound for every term, on the open window `(-8, 8)`, which holds a whole period.
  let bound : ℤ → ℝ := fun n =>
    exp (8 ^ 2 / (4 * width ^ 2)) / width
      * exp (-(π ^ 2 / (2 * width ^ 2) * (n : ℝ) ^ 2))
  have bound_adds_up : Summable bound :=
    (bell_heights_at_the_integers_add_up (by positivity)).mul_left _
  let term_slope : ℤ → ℝ → ℝ := fun n x =>
    exp (-((x - 2 * π * n) / width) ^ 2 / 2) * (-((x - 2 * π * n) / width) / width)
  have term_derivative : ∀ (n : ℤ) (x : ℝ),
      HasDerivAt (fun y => GET_BUMP width (y - 2 * π * n)) (term_slope n x) x := by
    intro n x
    exact (the_slope_of_a_bump_is_below_a_wider_bell width_pos (x - 2 * π * n)).1.comp_sub_const
      x (2 * π * n)
  have term_bound : ∀ (n : ℤ) (x : ℝ), x ∈ Set.Ioo (-8 : ℝ) 8 → ‖term_slope n x‖ ≤ bound n := by
    intro n x x_mem
    rw [Real.norm_eq_abs]
    refine (the_slope_of_a_bump_is_below_a_wider_bell width_pos (x - 2 * π * n)).2.trans ?_
    have within : |x| ≤ 8 := abs_le.mpr ⟨x_mem.1.le, x_mem.2.le⟩
    have far := the_squared_distance_to_a_far_centre_is_large within n
    have product : bound n
        = exp (-(2 * π ^ 2 * (n : ℝ) ^ 2 - 8 ^ 2) / width ^ 2 / 4) / width := by
      simp only [bound]
      rw [div_mul_eq_mul_div, ← exp_add]
      congr 2
      field_simp
      ring
    rw [product, div_pow]
    refine div_le_div_of_nonneg_right (exp_le_exp.mpr ?_) width_pos.le
    refine div_le_div_of_nonneg_right ?_ (by norm_num)
    rw [neg_div]
    exact neg_le_neg (div_le_div_of_nonneg_right far (sq_nonneg _))
  have row_derivative : ∀ x ∈ Set.Ioo (-8 : ℝ) 8,
      HasDerivAt (GET_ROW_OF_BUMPS width) (∑' n, term_slope n x) x := by
    intro x x_mem
    exact hasDerivAt_tsum_of_isPreconnected bound_adds_up isOpen_Ioo isPreconnected_Ioo
      (fun n y _ => term_derivative n y) term_bound
      (show (0 : ℝ) ∈ Set.Ioo (-8 : ℝ) 8 by norm_num)
      (the_row_of_bumps_adds_up width_pos 0) x_mem
  have total_nonneg : 0 ≤ ∑' n, bound n :=
    tsum_nonneg fun n => by positivity
  have everywhere : ∀ x : ℝ, DifferentiableAt ℝ (GET_ROW_OF_BUMPS width) x
      ∧ ‖deriv (GET_ROW_OF_BUMPS width) x‖ ≤ ∑' n, bound n := by
    intro x
    obtain ⟨k, k_places, _⟩ := existsUnique_sub_zsmul_mem_Ico Real.two_pi_pos x 0
    set base := x - k • (2 * π) with base_def
    have two_pi_small : 2 * π < 8 := by linarith [Real.pi_lt_d2]
    have base_mem : base ∈ Set.Ioo (-8 : ℝ) 8 := by
      have low := k_places.1
      have high := k_places.2
      exact ⟨by linarith, by linarith⟩
    have shifted : (fun y => GET_ROW_OF_BUMPS width (y - k • (2 * π)))
        = GET_ROW_OF_BUMPS width :=
      funext fun y => (the_row_of_bumps_repeats_every_two_pi width).sub_zsmul_eq k
    have here : HasDerivAt (GET_ROW_OF_BUMPS width) (∑' n, term_slope n base) x := by
      have moved := (row_derivative base base_mem).comp_sub_const x (k • (2 * π))
      rwa [shifted] at moved
    refine ⟨here.differentiableAt, ?_⟩
    rw [here.deriv]
    exact tsum_of_norm_bounded bound_adds_up.hasSum fun n => term_bound n base base_mem
  refine ⟨(∑' n, bound n).toNNReal, lipschitzWith_of_nnnorm_deriv_le
    (fun x => (everywhere x).1) fun x => ?_⟩
  rw [← NNReal.coe_le_coe, coe_nnnorm, Real.coe_toNNReal _ total_nonneg]
  exact (everywhere x).2

/-- The row of bumps as one period on the circle. -/
noncomputable def GET_ROW_PROFILE
    (width : ℝ) : Profile (2 * π) :=
  (the_row_of_bumps_repeats_every_two_pi width).lift

/-- The row is continuous on the circle, so the random row is a random
variable at every input. -/
theorem the_row_profile_is_measurable
    {width : ℝ}
    (width_pos : 0 < width) :
    Measurable (GET_ROW_PROFILE width) := by
  obtain ⟨slope_limit, has_slope⟩ := the_row_of_bumps_has_a_slope_limit width_pos
  have on_circle : Continuous (GET_ROW_PROFILE width : AddCircle (2 * π) → ℝ) :=
    has_slope.continuous.quotient_liftOn' _
  exact on_circle.measurable

/-- The row of bumps with a uniformly random shift, its centres
`2π / frequency` apart. -/
noncomputable def MAKE_RANDOM_ROW_OF_BUMPS
    {width : ℝ}
    (width_pos : 0 < width)
    (frequency : ℝ) : RandomFunction ℝ :=
  MAKE_RANDOM_PHASE_WAVE (GET_ROW_PROFILE width) (the_row_profile_is_measurable width_pos)
    frequency

/-- **A row of bumps with a random shift meets the three conditions of the
theorem for any function**, with reach half the spacing of the centres and the
labels between the value half way and the value at a centre. -/
theorem the_random_row_of_bumps_meets_the_conditions_of_the_theorem
    {width frequency : ℝ}
    (width_pos : 0 < width)
    (frequency_pos : 0 < frequency) :
    ∃ slope_limit : SlopeLimit,
      let random_row := MAKE_RANDOM_ROW_OF_BUMPS width_pos frequency
      let half_spacing := π / frequency
      let labels :=
        Set.uIcc (GET_ROW_OF_BUMPS width π) (GET_ROW_OF_BUMPS width 0)
      MEETS_THE_CONDITIONS_OF_THE_THEOREM random_row half_spacing slope_limit labels := by
  obtain ⟨row_slope, row_has_slope⟩ := the_row_of_bumps_has_a_slope_limit width_pos
  refine ⟨row_slope * ‖frequency‖₊, ?_⟩
  intro random_row half_spacing labels
  have periodic := the_row_of_bumps_repeats_every_two_pi width
  have draw_is : ∀ shift : ℝ,
      random_row.eval (shift : AddCircle (2 * π))
        = fun input => GET_ROW_OF_BUMPS width (frequency * input + shift) := by
    intro shift
    funext input
    show GET_ROW_PROFILE width
      (((frequency * input : ℝ) : AddCircle (2 * π)) + (shift : AddCircle (2 * π))) = _
    rw [← AddCircle.coe_add]
    rfl
  have every_shift : ∀ parameters : AddCircle (2 * π),
      ∃ shift : ℝ, (shift : AddCircle (2 * π)) = parameters :=
    fun parameters => QuotientAddGroup.mk_surjective parameters
  refine ⟨?_, ?_, ?_⟩
  · intro parameters
    obtain ⟨shift, rfl⟩ := every_shift parameters
    rw [draw_is]
    intro input label label_mem
    set place := frequency * input + shift with place_def
    -- A centre and a point half way, both within half a period of `place`.
    set centre := 2 * π * round (place / (2 * π)) with centre_def
    set middle := π + 2 * π * round ((place - π) / (2 * π)) with middle_def
    have near_grid : ∀ value : ℝ, |value - 2 * π * round (value / (2 * π))| ≤ π := by
      intro value
      have nearest := abs_sub_round (value / (2 * π))
      have scaled : value - 2 * π * round (value / (2 * π))
          = 2 * π * (value / (2 * π) - round (value / (2 * π))) := by
        field_simp
      rw [scaled, abs_mul, abs_of_pos Real.two_pi_pos]
      nlinarith [Real.pi_pos]
    have centre_near : |centre - place| ≤ π := by
      rw [abs_sub_comm]
      exact near_grid place
    have middle_near : |middle - place| ≤ π := by
      rw [abs_sub_comm, show place - middle
        = (place - π) - 2 * π * round ((place - π) / (2 * π)) by
          simp only [middle_def]; ring]
      exact near_grid (place - π)
    have at_centre : GET_ROW_OF_BUMPS width centre = GET_ROW_OF_BUMPS width 0 := by
      have := periodic.int_mul (round (place / (2 * π))) 0
      rwa [zero_add, mul_comm] at this
    have at_middle : GET_ROW_OF_BUMPS width middle = GET_ROW_OF_BUMPS width π := by
      have := periodic.int_mul (round ((place - π) / (2 * π))) π
      rwa [mul_comm] at this
    have label_between : label ∈ Set.uIcc (GET_ROW_OF_BUMPS width middle)
        (GET_ROW_OF_BUMPS width centre) := by
      rw [at_centre, at_middle]
      exact label_mem
    obtain ⟨point, point_mem, hits⟩ :=
      intermediate_value_uIcc row_has_slope.continuous.continuousOn label_between
    have point_near : |point - place| ≤ π := by
      have inside : Set.uIcc middle centre ⊆ Set.Icc (place - π) (place + π) := by
        refine Set.uIcc_subset_Icc ?_ ?_
        · have := abs_le.mp middle_near
          exact ⟨by linarith [this.1], by linarith [this.2]⟩
        · have := abs_le.mp centre_near
          exact ⟨by linarith [this.1], by linarith [this.2]⟩
      have bounds := inside point_mem
      exact abs_le.mpr ⟨by linarith [bounds.1], by linarith [bounds.2]⟩
    have back : frequency * ((point - shift) / frequency) + shift = point := by
      field_simp
      ring
    refine ⟨(point - shift) / frequency, ?_, ?_⟩
    · show dist input ((point - shift) / frequency) ≤ π / frequency
      rw [Real.dist_eq, show input - (point - shift) / frequency
          = -(point - place) / frequency by
            simp only [place_def]; field_simp; ring,
        abs_div, abs_neg, abs_of_pos frequency_pos]
      exact div_le_div_of_nonneg_right point_near frequency_pos.le
    · show GET_ROW_OF_BUMPS width (frequency * ((point - shift) / frequency) + shift) = label
      rw [back]
      exact hits
  · intro parameters
    obtain ⟨shift, rfl⟩ := every_shift parameters
    rw [draw_is]
    refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
    refine (row_has_slope.dist_le_mul _ _).trans_eq ?_
    rw [Real.dist_eq, Real.dist_eq, show frequency * input + shift
        - (frequency * other_input + shift) = frequency * (input - other_input) by ring,
      abs_mul, NNReal.coe_mul, coe_nnnorm, Real.norm_eq_abs, mul_assoc]
  · intro input other_input
    show (MAKE_RANDOM_PHASE_WAVE _ _ frequency).marginal input
      = (MAKE_RANDOM_PHASE_WAVE _ _ frequency).marginal other_input
    rw [marginal_of_random_phase_wave_is_profile_at_uniform_phase,
      marginal_of_random_phase_wave_is_profile_at_uniform_phase]

end SquigglyLine
