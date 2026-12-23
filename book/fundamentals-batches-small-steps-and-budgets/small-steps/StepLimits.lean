/-
Many small steps: the three statements the page had only measured or argued.

**The limit for the plates.** Turn light through `distance` radians in
`step_count` equal plates. The share lost is `1 - cos(distance / step_count) ^
step_count`. Times `step_count` it tends to `distance² / 2`. From above: a
cosine is at least `1 - turn² / 2`, and `step_count` losses add at most
(Bernoulli). From below: `1 - c ^ n` is `(1 - c)` times `1 + c + … + c ^ (n-1)`,
and each of those `n` terms is at least `c ^ n`. A cosine is at most
`1 - turn² / 2 + (5/96) turn⁴`, and `c ^ n` tends to one.

**More plates never hurt, for every count.** Take `plate_count` plates that
each turn by `total / plate_count`, and one more plate that does not turn. That
is `plate_count + 1` plates with the same total turn, so they keep at most what
`plate_count + 1` equal turns keep (`equal_turns_keep_the_most`).

**The lag behind a moving quadratic well.** The bottom of the well is at
`speed * time` and the particle follows `dx/dt = -stiffness (x - speed time)`.
The lag behind the bottom, `gap`, obeys `d gap/dt = speed - stiffness gap`. So
`(gap - speed / stiffness) * exp(stiffness * time)` has derivative zero and is a
constant: the lag is `speed / stiffness` plus a part that dies.

* `the_loss_of_many_small_square_law_turns_tends_to_half_the_distance_squared`
* `more_plates_never_hurt_for_any_number_of_plates_within_a_right_angle`
* `the_lag_behind_a_moving_quadratic_well_tends_to_speed_over_stiffness`
-/
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import «fundamentals-the-shortest-trip».«the-shortest-trip».LeastAction

namespace SquigglyLine

open Real Filter Topology

/-- The loss of `step_count` equal plates that turn light by `distance` in all,
times `step_count`, tends to half the distance squared. So the plates lose about
`distance² / (2 step_count)`, the bound of
`any_turn_in_enough_plates_keeps_almost_everything`, and no less in the limit. -/
theorem the_loss_of_many_small_square_law_turns_tends_to_half_the_distance_squared
    (distance : ℝ) :
    let kept := fun step_count : ℕ => cos (distance / step_count) ^ step_count
    let scaled_loss := fun step_count : ℕ => step_count * (1 - kept step_count)
    Tendsto scaled_loss atTop (𝓝 (distance ^ 2 / 2)) := by
  intro kept scaled_loss
  -- the lower and the upper side of the squeeze
  let lower := fun step_count : ℕ =>
    (distance ^ 2 / 2 - 5 / 96 * distance ^ 4 / (step_count : ℝ) ^ 2)
      * (1 - distance ^ 2 / 2 / step_count)
  have lower_tends : Tendsto lower atTop (𝓝 (distance ^ 2 / 2)) := by
    have first : Tendsto
        (fun step_count : ℕ => 5 / 96 * distance ^ 4 / (step_count : ℝ) ^ 2)
        atTop (𝓝 0) :=
      tendsto_const_nhds.div_atTop
        ((tendsto_pow_atTop two_ne_zero).comp tendsto_natCast_atTop_atTop)
    have second : Tendsto
        (fun step_count : ℕ => distance ^ 2 / 2 / (step_count : ℝ)) atTop (𝓝 0) :=
      tendsto_const_nhds.div_atTop tendsto_natCast_atTop_atTop
    have product := (first.const_sub (distance ^ 2 / 2)).mul (second.const_sub 1)
    simpa using product
  have enough : ∀ᶠ step_count : ℕ in atTop,
      max |distance| (distance ^ 2) + 1 ≤ (step_count : ℝ) :=
    tendsto_natCast_atTop_atTop.eventually_ge_atTop _
  have facts : ∀ᶠ step_count : ℕ in atTop,
      lower step_count ≤ scaled_loss step_count
        ∧ scaled_loss step_count ≤ distance ^ 2 / 2 := by
    filter_upwards [enough] with step_count large
    set count : ℝ := (step_count : ℝ) with count_def
    have size_small : |distance| + 1 ≤ count :=
      le_trans (by linarith [le_max_left |distance| (distance ^ 2)]) large
    have square_small : distance ^ 2 + 1 ≤ count :=
      le_trans (by linarith [le_max_right |distance| (distance ^ 2)]) large
    have count_pos : 0 < count := by linarith [abs_nonneg distance]
    set turn := distance / count with turn_def
    have turn_small : |turn| ≤ 1 := by
      rw [turn_def, abs_div, abs_of_pos count_pos, div_le_one count_pos]
      linarith
    have cos_nonneg : 0 ≤ cos turn :=
      (cos_pos_of_le_one turn_small).le
    have cos_at_most_one : cos turn ≤ 1 := cos_le_one turn
    have from_below : 1 - turn ^ 2 / 2 ≤ cos turn := one_sub_sq_div_two_le_cos
    have from_above : cos turn ≤ 1 - turn ^ 2 / 2 + 5 / 96 * turn ^ 4 := by
      have bound := (abs_le.mp (cos_bound turn_small)).2
      have fourth : |turn| ^ 4 = turn ^ 4 := by
        rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, pow_mul, sq_abs]
      rw [fourth] at bound
      linarith
    -- Bernoulli: the losses add up to at most this
    have bernoulli : 1 - count * (1 - cos turn) ≤ cos turn ^ step_count := by
      have step := one_add_mul_le_pow (a := cos turn - 1) (by linarith) step_count
      rw [show (1 : ℝ) + (cos turn - 1) = cos turn by ring, ← count_def] at step
      linarith
    -- and each term of the geometric sum is at least the last power
    have sum_is_large :
        count * cos turn ^ step_count ≤ ∑ index ∈ Finset.range step_count, cos turn ^ index := by
      have term : ∀ index ∈ Finset.range step_count,
          cos turn ^ step_count ≤ cos turn ^ index := by
        intro index inside
        exact pow_le_pow_of_le_one cos_nonneg cos_at_most_one
          (Finset.mem_range.mp inside).le
      have total := Finset.sum_le_sum term
      rwa [Finset.sum_const, Finset.card_range, nsmul_eq_mul] at total
    have loss_at_least :
        (1 - cos turn) * (count * cos turn ^ step_count) ≤ 1 - cos turn ^ step_count := by
      rw [← mul_neg_geom_sum (cos turn) step_count]
      exact mul_le_mul_of_nonneg_left sum_is_large (by linarith)
    have scaled_is : scaled_loss step_count = count * (1 - cos turn ^ step_count) := rfl
    have square_of_turn : count ^ 2 * turn ^ 2 = distance ^ 2 := by
      rw [turn_def]
      field_simp
    have fourth_of_turn : count ^ 2 * turn ^ 4 = distance ^ 4 / count ^ 2 := by
      rw [turn_def]
      field_simp
    have scaled_turn_loss :
        distance ^ 2 / 2 - 5 / 96 * distance ^ 4 / count ^ 2 ≤ count ^ 2 * (1 - cos turn) := by
      have times := mul_le_mul_of_nonneg_left
        (show turn ^ 2 / 2 - 5 / 96 * turn ^ 4 ≤ 1 - cos turn by linarith) (sq_nonneg count)
      have left : count ^ 2 * (turn ^ 2 / 2 - 5 / 96 * turn ^ 4)
          = distance ^ 2 / 2 - 5 / 96 * distance ^ 4 / count ^ 2 := by
        rw [show count ^ 2 * (turn ^ 2 / 2 - 5 / 96 * turn ^ 4)
              = count ^ 2 * turn ^ 2 / 2 - 5 / 96 * (count ^ 2 * turn ^ 4) by ring,
          square_of_turn, fourth_of_turn]
        ring
      linarith
    have scaled_turn_loss_at_most : count ^ 2 * (1 - cos turn) ≤ distance ^ 2 / 2 := by
      have times := mul_le_mul_of_nonneg_left
        (show 1 - cos turn ≤ turn ^ 2 / 2 by linarith) (sq_nonneg count)
      have right : count ^ 2 * (turn ^ 2 / 2) = distance ^ 2 / 2 := by
        rw [← square_of_turn]
        ring
      linarith
    have kept_is_large : 1 - distance ^ 2 / 2 / count ≤ cos turn ^ step_count := by
      have small : count * (1 - cos turn) ≤ distance ^ 2 / 2 / count := by
        rw [le_div_iff₀ count_pos]
        linarith [show count * (1 - cos turn) * count = count ^ 2 * (1 - cos turn) by ring]
      linarith
    have second_factor_nonneg : 0 ≤ 1 - distance ^ 2 / 2 / count := by
      rw [sub_nonneg, div_le_one count_pos]
      linarith [sq_nonneg distance]
    refine ⟨?_, ?_⟩
    · rw [scaled_is]
      have first_nonneg : 0 ≤ count ^ 2 * (1 - cos turn) :=
        mul_nonneg (sq_nonneg _) (by linarith)
      calc lower step_count
          ≤ count ^ 2 * (1 - cos turn) * (1 - distance ^ 2 / 2 / count) :=
            mul_le_mul_of_nonneg_right scaled_turn_loss second_factor_nonneg
        _ ≤ count ^ 2 * (1 - cos turn) * cos turn ^ step_count :=
            mul_le_mul_of_nonneg_left kept_is_large first_nonneg
        _ = count * ((1 - cos turn) * (count * cos turn ^ step_count)) := by ring
        _ ≤ count * (1 - cos turn ^ step_count) :=
            mul_le_mul_of_nonneg_left loss_at_least count_pos.le
    · rw [scaled_is]
      calc count * (1 - cos turn ^ step_count)
          ≤ count * (count * (1 - cos turn)) :=
            mul_le_mul_of_nonneg_left (by linarith) count_pos.le
        _ = count ^ 2 * (1 - cos turn) := by ring
        _ ≤ distance ^ 2 / 2 := scaled_turn_loss_at_most
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' lower_tends tendsto_const_nhds
    (facts.mono fun _ both => both.1) (facts.mono fun _ both => both.2)

/-- With a total turn of at most a right angle, more equal plates never keep
less: not only twice as many, any number more. -/
theorem more_plates_never_hurt_for_any_number_of_plates_within_a_right_angle
    {total_turn : ℝ}
    (turn_within_a_right_angle : |total_turn| ≤ PI / 2)
    {plate_count more_plates : ℕ}
    (plate_count_pos : 0 < plate_count)
    (there_are_more : plate_count ≤ more_plates) :
    let kept_by_fewer := cos (total_turn / plate_count) ^ plate_count
    let kept_by_more  := cos (total_turn / more_plates) ^ more_plates
    kept_by_fewer ≤ kept_by_more := by
  intro kept_by_fewer kept_by_more
  -- one plate more, then repeat
  have one_more : ∀ count : ℕ, 0 < count →
      cos (total_turn / count) ^ count ≤ cos (total_turn / (count + 1 : ℕ)) ^ (count + 1) := by
    intro count count_pos
    have count_at_least_one : (1 : ℝ) ≤ count := by exact_mod_cast count_pos
    have share_within : |total_turn / count| ≤ PI / 2 := by
      rw [abs_div, Nat.abs_cast]
      exact (div_le_self (abs_nonneg _) count_at_least_one).trans turn_within_a_right_angle
    let turn : Option (Fin count) → ℝ :=
      fun plate => plate.elim 0 (fun _ => total_turn / count)
    have within : ∀ plate ∈ (Finset.univ : Finset (Option (Fin count))),
        turn plate ∈ Set.Icc (-(PI / 2)) (PI / 2) := by
      intro plate _
      cases plate with
      | none =>
        have half_turn_nonneg : (0 : ℝ) ≤ PI / 2 := (abs_nonneg _).trans turn_within_a_right_angle
        exact ⟨by simpa [turn] using half_turn_nonneg, by simpa [turn] using half_turn_nonneg⟩
      | some _ => exact abs_le.mp share_within
    have equal_is_best :=
      equal_turns_keep_the_most (Finset.univ : Finset (Option (Fin count)))
        ⟨none, Finset.mem_univ _⟩ turn within
    simp only [Fintype.prod_option, Fintype.sum_option, Finset.card_univ, Fintype.card_option,
      Fintype.card_fin, turn, Option.elim_none, Option.elim_some, cos_zero, one_mul, zero_add,
      Finset.prod_const, Finset.sum_const, nsmul_eq_mul] at equal_is_best
    have count_ne_zero : (count : ℝ) ≠ 0 := by positivity
    rwa [mul_div_cancel₀ _ count_ne_zero] at equal_is_best
  induction more_plates, there_are_more using Nat.le_induction with
  | base => exact le_rfl
  | succ count at_least previous =>
    exact le_trans previous (one_more count (lt_of_lt_of_le plate_count_pos at_least))

/-- A particle that follows a moving quadratic well lags behind its bottom by
`speed / stiffness` in the long run, wherever it starts. The loss at the bottom
of such a well goes as the square of the lag, so as the square of the speed. -/
theorem the_lag_behind_a_moving_quadratic_well_tends_to_speed_over_stiffness
    {stiffness speed : ℝ}
    (the_stiffness_is_positive : 0 < stiffness)
    (position : ℝ → ℝ)
    (it_follows_the_slope :
      ∀ time, HasDerivAt position (-(stiffness * (position time - speed * time))) time) :
    let lag := fun time => speed * time - position time
    Tendsto lag atTop (𝓝 (speed / stiffness)) := by
  intro lag
  have stiffness_ne_zero : stiffness ≠ 0 := the_stiffness_is_positive.ne'
  let kept := fun time => (lag time - speed / stiffness) * exp (stiffness * time)
  have kept_is_flat : ∀ time, HasDerivAt kept 0 time := by
    intro time
    have lag_moves : HasDerivAt lag (speed - stiffness * lag time) time := by
      have bottom := (hasDerivAt_id time).const_mul speed
      have both : HasDerivAt lag
          (speed * 1 - -(stiffness * (position time - speed * time))) time :=
        bottom.sub (it_follows_the_slope time)
      exact both.congr_deriv (by simp only [lag]; ring)
    have growth : HasDerivAt (fun time => exp (stiffness * time))
        (exp (stiffness * time) * stiffness) time := by
      simpa using ((hasDerivAt_id time).const_mul stiffness).exp
    have product := (lag_moves.sub_const (speed / stiffness)).mul growth
    refine HasDerivAt.congr_deriv (show HasDerivAt kept _ time from product) ?_
    field_simp
    ring
  have kept_is_constant : ∀ time, kept time = kept 0 := fun time =>
    is_const_of_deriv_eq_zero (fun time => (kept_is_flat time).differentiableAt)
      (fun time => (kept_is_flat time).deriv) time 0
  have lag_is : lag = fun time => speed / stiffness + kept 0 * exp (-(stiffness * time)) := by
    funext time
    rw [← kept_is_constant time]
    simp only [kept, exp_neg]
    field_simp
    ring
  have dies : Tendsto (fun time => exp (-(stiffness * time))) atTop (𝓝 0) :=
    tendsto_exp_neg_atTop_nhds_zero.comp
      (tendsto_id.const_mul_atTop the_stiffness_is_positive)
  rw [lag_is]
  simpa using (dies.const_mul (kept 0)).const_add (speed / stiffness)

end SquigglyLine
