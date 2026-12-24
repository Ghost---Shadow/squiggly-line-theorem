/-
The kink: the cheapest step from one dimple of the egg carton to the next.

A chain of springs rests on the one-line egg carton `1 - cos(position)`. Its
cost is the spring energy `slope ^ 2 / 2` plus the height in the carton
`1 - cos(curve)`, added up along the chain.

In plain English. The kink `4 arctan(exp input)` has slope
`2 sin(curve / 2)`. Differentiating once more gives `curve'' = sin(curve)`, so
it is a still position of the chain. It starts in the dimple at 0 and ends in
the dimple a full turn further on.

No curve does it more cheaply. The height of the carton is
`1 - cos(curve) = 2 sin(curve / 2) ^ 2`, so
`cost = (|slope| - 2 |sin(curve / 2)|) ^ 2 / 2 + 2 |sin(curve / 2)| |slope|`,
and the first part is not negative. The second part is the travel of the curve
measured with the weight `2 |sin(curve / 2)|`. It is at least the change of
`-4 cos(curve / 2)`, which is 8 from one dimple to the next. For the kink the
square is zero and the travel never turns back, so it costs exactly 8. This is
the Bogomolny bound.

* `the_kink_solves_the_still_chain_equation`
* `the_kink_goes_from_one_dimple_to_the_next`
* `the_cost_of_a_stretch_is_at_least_its_weighted_travel`
* `no_step_to_the_next_dimple_costs_less_than_eight`
* `the_kink_costs_exactly_eight`
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.IntegralEqImproper

namespace SquigglyLine

open Real Filter MeasureTheory
open scoped Topology

noncomputable section

/-- The kink: the step `4 arctan(exp input)`. -/
def MAKE_KINK (input : ℝ) : ℝ := 4 * arctan (exp input)

/-- The cost of the chain at one input: spring energy plus height in the egg
carton. -/
def GET_CHAIN_COST_DENSITY (curve slope : ℝ → ℝ) (input : ℝ) : ℝ :=
  slope input ^ 2 / 2 + (1 - cos (curve input))

/-- The slope of the kink, `2 sin(kink / 2)`. -/
def GET_KINK_SLOPE (input : ℝ) : ℝ := 2 * sin (MAKE_KINK input / 2)

theorem the_height_of_the_carton_is_twice_a_squared_sine (position : ℝ) :
    1 - cos position = 2 * sin (position / 2) ^ 2 := by
  have double_angle := cos_two_mul' (position / 2)
  rw [mul_div_cancel₀ position two_ne_zero] at double_angle
  linarith [sin_sq_add_cos_sq (position / 2)]

/-- **The slope of the kink is `2 sin(kink / 2)`.** -/
theorem the_slope_of_the_kink_is_twice_the_sine_of_half_of_it (input : ℝ) :
    HasDerivAt MAKE_KINK (GET_KINK_SLOPE input) input := by
  have derivative : HasDerivAt MAKE_KINK
      (4 * (1 / (1 + exp input ^ 2) * exp input)) input :=
    ((hasDerivAt_exp input).arctan).const_mul 4
  have same_slope :
      4 * (1 / (1 + exp input ^ 2) * exp input) = GET_KINK_SLOPE input := by
    unfold GET_KINK_SLOPE MAKE_KINK
    have half : 4 * arctan (exp input) / 2 = 2 * arctan (exp input) := by ring
    have root_squared : √(1 + exp input ^ 2) ^ 2 = 1 + exp input ^ 2 :=
      sq_sqrt (by positivity)
    have root_positive : 0 < √(1 + exp input ^ 2) := sqrt_pos.2 (by positivity)
    rw [half, sin_two_mul, sin_arctan, cos_arctan]
    field_simp
    rw [root_squared]
    ring
  rw [← same_slope]
  exact derivative

/-- **The kink is a still position of the chain**: `curve'' = sin(curve)`. -/
theorem the_kink_solves_the_still_chain_equation (input : ℝ) :
    let slope := deriv MAKE_KINK
    HasDerivAt slope (sin (MAKE_KINK input)) input := by
  intro slope
  have slope_is : slope = GET_KINK_SLOPE :=
    funext fun point =>
      (the_slope_of_the_kink_is_twice_the_sine_of_half_of_it point).deriv
  have derivative : HasDerivAt GET_KINK_SLOPE
      (2 * (cos (MAKE_KINK input / 2) * (GET_KINK_SLOPE input / 2))) input :=
    (((the_slope_of_the_kink_is_twice_the_sine_of_half_of_it input).div_const
      2).sin).const_mul 2
  have same_value :
      2 * (cos (MAKE_KINK input / 2) * (GET_KINK_SLOPE input / 2))
        = sin (MAKE_KINK input) := by
    have double_angle := sin_two_mul (MAKE_KINK input / 2)
    rw [mul_div_cancel₀ (MAKE_KINK input) two_ne_zero] at double_angle
    rw [double_angle]
    unfold GET_KINK_SLOPE
    ring
  rw [slope_is, ← same_value]
  exact derivative

/-- **The kink goes from one dimple to the next**: from 0 to a full turn. -/
theorem the_kink_goes_from_one_dimple_to_the_next :
    Tendsto MAKE_KINK atBot (𝓝 0) ∧ Tendsto MAKE_KINK atTop (𝓝 (2 * π)) := by
  constructor
  · have inner : Tendsto (fun input => arctan (exp input)) atBot (𝓝 (arctan 0)) :=
      (continuous_arctan.tendsto 0).comp tendsto_exp_atBot
    have scaled := inner.const_mul 4
    rw [arctan_zero, mul_zero] at scaled
    exact scaled
  · have inner : Tendsto (fun input => arctan (exp input)) atTop (𝓝 (π / 2)) :=
      (tendsto_arctan_atTop.mono_right nhdsWithin_le_nhds).comp tendsto_exp_atTop
    have scaled := inner.const_mul 4
    have full_turn : 4 * (π / 2) = 2 * π := by ring
    rw [full_turn] at scaled
    exact scaled

/-- **A stretch of chain costs at least its weighted travel.** The travel is
measured with the weight `2 |sin(curve / 2)|`, and it is at least the change of
`-4 cos(curve / 2)` between the two ends. -/
theorem the_cost_of_a_stretch_is_at_least_its_weighted_travel
    {curve slope : ℝ → ℝ}
    (has_slope : ∀ input, HasDerivAt curve (slope input) input)
    (slope_is_continuous : Continuous slope)
    {start finish : ℝ}
    (start_le_finish : start ≤ finish) :
    let height := fun input => -4 * cos (curve input / 2)
    let weighted_travel :=
      ∫ input in start..finish, 2 * |sin (curve input / 2)| * |slope input|
    let cost :=
      ∫ input in start..finish, GET_CHAIN_COST_DENSITY curve slope input
    height finish - height start ≤ weighted_travel
      ∧ weighted_travel ≤ cost := by
  intro height weighted_travel cost
  have curve_is_continuous : Continuous curve :=
    continuous_iff_continuousAt.2 fun input => (has_slope input).continuousAt
  have travel_is_continuous : Continuous
      fun input => 2 * |sin (curve input / 2)| * |slope input| := by fun_prop
  have cost_is_continuous :
      Continuous (GET_CHAIN_COST_DENSITY curve slope) := by
    unfold GET_CHAIN_COST_DENSITY
    fun_prop
  have height_slope : ∀ input, HasDerivAt height
      (2 * sin (curve input / 2) * slope input) input := by
    intro input
    have derivative :=
      (((has_slope input).div_const 2).cos).const_mul (-4)
    have same_value :
        -4 * (-sin (curve input / 2) * (slope input / 2))
          = 2 * sin (curve input / 2) * slope input := by ring
    rw [same_value] at derivative
    exact derivative
  have rise_is_continuous : Continuous
      fun input => 2 * sin (curve input / 2) * slope input := by fun_prop
  constructor
  · have rise : ∫ input in start..finish,
        2 * sin (curve input / 2) * slope input
          = height finish - height start :=
      intervalIntegral.integral_eq_sub_of_hasDerivAt
        (fun input _ => height_slope input)
        (rise_is_continuous.intervalIntegrable _ _)
    rw [← rise]
    refine intervalIntegral.integral_mono_on start_le_finish
      (rise_is_continuous.intervalIntegrable _ _)
      (travel_is_continuous.intervalIntegrable _ _) fun input _ => ?_
    refine (le_abs_self _).trans_eq ?_
    rw [abs_mul, abs_mul, abs_two]
  · refine intervalIntegral.integral_mono_on start_le_finish
      (travel_is_continuous.intervalIntegrable _ _)
      (cost_is_continuous.intervalIntegrable _ _) fun input _ => ?_
    unfold GET_CHAIN_COST_DENSITY
    rw [the_height_of_the_carton_is_twice_a_squared_sine,
      ← sq_abs (slope input), ← sq_abs (sin (curve input / 2))]
    nlinarith [sq_nonneg (|slope input| - 2 * |sin (curve input / 2)|)]

/-- **No step from one dimple to the next costs less than 8.** -/
theorem no_step_to_the_next_dimple_costs_less_than_eight
    {curve slope : ℝ → ℝ}
    (has_slope : ∀ input, HasDerivAt curve (slope input) input)
    (slope_is_continuous : Continuous slope)
    (starts_in_a_dimple : Tendsto curve atBot (𝓝 0))
    (ends_in_the_next : Tendsto curve atTop (𝓝 (2 * π)))
    (cost_is_finite : Integrable (GET_CHAIN_COST_DENSITY curve slope)) :
    8 ≤ ∫ input, GET_CHAIN_COST_DENSITY curve slope input := by
  have height_at_start :
      Tendsto (fun input => -4 * cos (curve input / 2)) atBot (𝓝 (-4)) := by
    have limit := ((continuous_cos.tendsto _).comp
      (starts_in_a_dimple.div_const 2)).const_mul (-4)
    simpa using limit
  have height_at_end :
      Tendsto (fun input => -4 * cos (curve input / 2)) atTop (𝓝 4) := by
    have limit := ((continuous_cos.tendsto _).comp
      (ends_in_the_next.div_const 2)).const_mul (-4)
    have half_turn : 2 * π / 2 = π := by ring
    simpa [half_turn] using limit
  have rise : Tendsto
      (fun reach : ℝ => -4 * cos (curve reach / 2)
        - -4 * cos (curve (-reach) / 2)) atTop (𝓝 (4 - -4)) :=
    height_at_end.sub (height_at_start.comp tendsto_neg_atTop_atBot)
  have cost_on_stretches : Tendsto
      (fun reach : ℝ => ∫ input in -reach..reach,
        GET_CHAIN_COST_DENSITY curve slope input) atTop
      (𝓝 (∫ input, GET_CHAIN_COST_DENSITY curve slope input)) :=
    intervalIntegral_tendsto_integral cost_is_finite
      tendsto_neg_atTop_atBot tendsto_id
  have eight : (4 : ℝ) - -4 = 8 := by norm_num
  rw [eight] at rise
  refine le_of_tendsto_of_tendsto rise cost_on_stretches ?_
  filter_upwards [eventually_ge_atTop (0 : ℝ)] with reach reach_nonneg
  have bound := the_cost_of_a_stretch_is_at_least_its_weighted_travel
    has_slope slope_is_continuous (start := -reach) (finish := reach)
    (by linarith)
  exact bound.1.trans bound.2

/-- **The kink costs exactly 8**, so it is a cheapest step. -/
theorem the_kink_costs_exactly_eight :
    let cost := GET_CHAIN_COST_DENSITY MAKE_KINK GET_KINK_SLOPE
    Integrable cost ∧ ∫ input, cost input = 8 := by
  intro cost
  let height := fun input => -4 * cos (MAKE_KINK input / 2)
  have height_slope : ∀ input, HasDerivAt height (cost input) input := by
    intro input
    have derivative :=
      (((the_slope_of_the_kink_is_twice_the_sine_of_half_of_it input).div_const
        2).cos).const_mul (-4)
    have same_value :
        -4 * (-sin (MAKE_KINK input / 2) * (GET_KINK_SLOPE input / 2))
          = cost input := by
      simp only [cost, GET_CHAIN_COST_DENSITY]
      rw [the_height_of_the_carton_is_twice_a_squared_sine]
      unfold GET_KINK_SLOPE
      ring
    rw [same_value] at derivative
    exact derivative
  have cost_nonneg : ∀ input, 0 ≤ cost input := by
    intro input
    simp only [cost, GET_CHAIN_COST_DENSITY]
    have height_nonneg : 0 ≤ 1 - cos (MAKE_KINK input) := by
      linarith [cos_le_one (MAKE_KINK input)]
    positivity
  have limits := the_kink_goes_from_one_dimple_to_the_next
  have height_at_start : Tendsto height atBot (𝓝 (-4)) := by
    have limit := ((continuous_cos.tendsto _).comp
      (limits.1.div_const 2)).const_mul (-4)
    simpa [height, Function.comp_def] using limit
  have height_at_end : Tendsto height atTop (𝓝 4) := by
    have limit := ((continuous_cos.tendsto _).comp
      (limits.2.div_const 2)).const_mul (-4)
    have half_turn : 2 * π / 2 = π := by ring
    simpa [height, Function.comp_def, half_turn] using limit
  have kink_is_continuous : Continuous MAKE_KINK := by
    unfold MAKE_KINK
    fun_prop
  have cost_is_continuous : Continuous cost := by
    simp only [cost]
    unfold GET_CHAIN_COST_DENSITY GET_KINK_SLOPE
    fun_prop
  have cost_is_integrable : Integrable cost := by
    refine integrable_of_intervalIntegral_norm_bounded (l := atTop) 8
      (a := fun reach : ℝ => -reach) (b := fun reach : ℝ => reach)
      (fun reach => cost_is_continuous.integrableOn_Ioc)
      tendsto_neg_atTop_atBot tendsto_id ?_
    filter_upwards [eventually_ge_atTop (0 : ℝ)] with reach reach_nonneg
    have norms : (fun input => ‖cost input‖) = cost :=
      funext fun input => norm_of_nonneg (cost_nonneg input)
    have rise : ∫ input in -reach..reach, cost input
        = height reach - height (-reach) :=
      intervalIntegral.integral_eq_sub_of_hasDerivAt
        (fun input _ => height_slope input)
        (cost_is_continuous.intervalIntegrable _ _)
    rw [norms, rise]
    simp only [height]
    linarith [cos_le_one (MAKE_KINK (-reach) / 2),
      neg_one_le_cos (MAKE_KINK reach / 2)]
  refine ⟨cost_is_integrable, ?_⟩
  have value : ∫ input, cost input = 4 - -4 :=
    integral_of_hasDerivAt_of_tendsto height_slope cost_is_integrable
      height_at_start height_at_end
  rw [value]
  norm_num

end

end SquigglyLine
