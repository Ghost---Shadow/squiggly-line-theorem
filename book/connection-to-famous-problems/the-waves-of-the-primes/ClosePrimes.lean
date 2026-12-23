/-
Two primes that are close make a wave that stays away from a label for a long stretch.

`book/connection-to-famous-problems/the-waves-of-the-primes/README.md` shows that the sum of the
waves of two different primes covers a band within a reach, and gets the reach from compactness,
with no number. This file answers whether that reach shrinks as the primes grow. It does not.

`cos (x log p) + cos (x log q)` is a fast wave under a slow envelope `2 cos (x gap / 2)`, where
`gap = log q - log p`. Around `x = π / gap` the envelope is near zero, so the sum stays below 1 in
size and never takes the label `3 / 2`, which is inside its band from -2 to 2. The stretch without
the label is as long as `1 / gap`. There are pairs of primes as large as we like with `gap` as
small as we like, because the sum of one over the primes diverges: if every prime past some point
were followed by the next only after a fixed factor, the primes would grow geometrically and the
sum would converge.

So for the label `3 / 2` with both amplitudes 1, the nearest distance does not go to zero as the
primes grow (claim 2), and no small warp fits the wave to the constant target `3 / 2` (claim 4).

To do, not attempted: the same for the fraction of all pairs of primes, and for unequal
amplitudes.
-/
import Mathlib.NumberTheory.SumPrimeReciprocals
import Mathlib.Analysis.SpecificLimits.Basic
import «connection-to-famous-problems».«the-waves-of-the-primes».PrimeWaves

namespace SquigglyLine

open Real

/-- **Past any point there are two primes whose ratio is below any factor above 1.** -/
theorem past_any_point_two_primes_are_within_any_factor_above_one
    (at_least : ℕ)
    {excess : ℝ}
    (excess_positive : 0 < excess) :
    ∃ first_prime second_prime : ℕ, first_prime.Prime ∧ second_prime.Prime ∧
      at_least < first_prime ∧ first_prime < second_prime ∧
      (second_prime : ℝ) < (1 + excess) * first_prime := by
  by_contra no_close_pair
  push Not at no_close_pair
  let prime_number : ℕ → ℕ := Nat.nth Nat.Prime
  have primes_are_endless : (Set.ofPred Nat.Prime).Infinite := Nat.infinite_setOfPred_prime
  have prime_number_is_prime : ∀ index, (prime_number index).Prime :=
    fun index => Nat.nth_mem_of_infinite primes_are_endless index
  have prime_number_climbs : StrictMono prime_number := Nat.nth_strictMono primes_are_endless
  -- past position `at_least + 1` every prime is larger than `at_least`
  let start := at_least + 1
  have large_from_start : ∀ step, at_least < prime_number (step + start) := by
    intro step
    have := prime_number_climbs.le_apply (x := step + start)
    omega
  have grows : ∀ step, (1 + excess) ^ step * (prime_number start : ℝ)
      ≤ prime_number (step + start) := by
    intro step
    induction step with
    | zero => simp
    | succ step induction_step =>
      have next : (1 + excess) * (prime_number (step + start) : ℝ)
          ≤ prime_number (step + 1 + start) :=
        no_close_pair _ _ (prime_number_is_prime _) (prime_number_is_prime _)
          (large_from_start step) (prime_number_climbs (by omega))
      calc (1 + excess) ^ (step + 1) * (prime_number start : ℝ)
          = (1 + excess) * ((1 + excess) ^ step * prime_number start) := by ring
        _ ≤ (1 + excess) * prime_number (step + start) := by
          gcongr
        _ ≤ prime_number (step + 1 + start) := next
  -- so the reciprocals are below a geometric series, and their sum converges
  have shrink_factor_below_one : (1 + excess)⁻¹ < 1 := inv_lt_one_of_one_lt₀ (by linarith)
  have reciprocals_past_start_converge :
      Summable (fun step => (1 : ℝ) / prime_number (step + start)) := by
    refine Summable.of_nonneg_of_le (fun _ => by positivity) (fun step => ?_)
      ((summable_geometric_of_lt_one (by positivity) shrink_factor_below_one).mul_right
        (1 / (prime_number start : ℝ)))
    have start_positive : (0 : ℝ) < prime_number start := by
      exact_mod_cast (prime_number_is_prime start).pos
    rw [inv_pow, ← one_div, one_div_mul_one_div]
    exact one_div_le_one_div_of_le (by positivity) (grows step)
  have reciprocals_converge : Summable (fun index => (1 : ℝ) / prime_number index) :=
    (summable_nat_add_iff (f := fun index => (1 : ℝ) / prime_number index) start).1
      reciprocals_past_start_converge
  apply not_summable_one_div_on_primes
  have zero_off_the_primes : ∀ number ∉ Set.range prime_number,
      Set.indicator {p : ℕ | p.Prime} (fun n : ℕ => (1 : ℝ) / n) number = 0 := by
    intro number not_listed
    refine Set.indicator_of_notMem (fun number_is_prime => not_listed ?_) _
    rw [Nat.range_nth_of_infinite primes_are_endless]
    exact number_is_prime
  refine (prime_number_climbs.injective.summable_iff zero_off_the_primes).1 ?_
  refine reciprocals_converge.congr fun index => ?_
  exact (Set.indicator_of_mem (prime_number_is_prime index) (fun n : ℕ => (1 : ℝ) / n)).symm

/-- **Within `1 / (2 gap)` of `π / gap`, the two waves do not reach `3 / 2` anywhere within
`1 / (2 gap)`.** `gap` is the difference of the logarithms of the two primes. -/
theorem two_close_prime_waves_stay_away_from_three_halves_for_a_long_stretch
    {first_prime second_prime : ℕ}
    (first_is_prime : first_prime.Prime)
    (first_is_smaller : first_prime < second_prime)
    {input position : ℝ} :
    let gap : ℝ := Real.log second_prime - Real.log first_prime
    let wave := MAKE_TWO_PRIME_WAVE first_prime second_prime 1 1
    |input - PI / gap| ≤ 1 / (2 * gap) →
    |position - input| < 1 / (2 * gap) →
    wave position ≠ 3 / 2 := by
  intro gap wave input_near_the_quiet_point position_near wave_hits
  have first_positive : (0 : ℝ) < first_prime := by exact_mod_cast first_is_prime.pos
  have gap_positive : 0 < gap := by
    have : Real.log first_prime < Real.log second_prime :=
      Real.log_lt_log first_positive (by exact_mod_cast first_is_smaller)
    exact sub_pos.2 this
  set offset := position - PI / gap with offset_is
  have offset_small : |offset| ≤ 1 / gap := by
    have triangle := abs_sub_le position input (PI / gap)
    have halves : 1 / (2 * gap) + 1 / (2 * gap) = 1 / gap := by field_simp; norm_num
    rw [offset_is]
    linarith
  -- the sum of two cosines is twice a fast cosine times the envelope
  have sum_is_product : wave position
      = 2 * cos (position * (Real.log first_prime + Real.log second_prime) / 2)
          * cos (position * gap / 2) := by
    show 1 * cos (position * Real.log first_prime)
        + 1 * cos (position * Real.log second_prime) = _
    rw [one_mul, one_mul, cos_add_cos]
    congr 1
    · congr 2; ring
    · rw [← cos_neg]; congr 1; show -_ = position * gap / 2; simp only [gap]; ring
  have envelope_small : |cos (position * gap / 2)| ≤ 1 / 2 := by
    have half_angle : position * gap / 2 = offset * gap / 2 + PI / 2 := by
      rw [offset_is]; field_simp; ring
    rw [half_angle, show (PI / 2 : ℝ) = Real.pi / 2 from rfl, cos_add_pi_div_two, abs_neg]
    refine abs_sin_le_abs.trans ?_
    rw [abs_div, abs_mul, abs_of_pos gap_positive, abs_two]
    have := mul_le_mul_of_nonneg_right offset_small gap_positive.le
    rw [one_div_mul_cancel gap_positive.ne'] at this
    linarith
  have size_of_wave : |wave position| ≤ 1 := by
    rw [sum_is_product, abs_mul, abs_mul, abs_two]
    have fast := abs_cos_le_one (position * (Real.log first_prime + Real.log second_prime) / 2)
    calc 2 * |cos (position * (Real.log first_prime + Real.log second_prime) / 2)|
            * |cos (position * gap / 2)|
        ≤ 2 * 1 * (1 / 2) := by gcongr
      _ = 1 := by norm_num
  rw [wave_hits] at size_of_wave
  norm_num at size_of_wave

/-- **There are pairs of primes, as large as we like, whose wave misses the label `3 / 2` for a
stretch longer than any reach.** So the reach of the prime wave does not shrink as the primes
grow. -/
theorem some_large_prime_pair_has_no_three_halves_within_any_given_reach
    (at_least : ℕ)
    (reach : ℝ) :
    ∃ first_prime second_prime : ℕ, first_prime.Prime ∧ second_prime.Prime ∧
      at_least < first_prime ∧ first_prime < second_prime ∧
      ∃ input : ℝ, ∀ position, |position - input| ≤ reach →
        MAKE_TWO_PRIME_WAVE first_prime second_prime 1 1 position ≠ 3 / 2 := by
  set long_reach := max reach 1 with long_reach_is
  have long_reach_positive : 0 < long_reach := lt_of_lt_of_le one_pos (le_max_right _ _)
  obtain ⟨first_prime, second_prime, first_is_prime, second_is_prime, large, smaller, close⟩ :=
    past_any_point_two_primes_are_within_any_factor_above_one at_least
      (excess := 1 / (4 * long_reach)) (by positivity)
  refine ⟨first_prime, second_prime, first_is_prime, second_is_prime, large, smaller, ?_⟩
  set gap := Real.log second_prime - Real.log first_prime with gap_is
  have first_positive : (0 : ℝ) < first_prime := by exact_mod_cast first_is_prime.pos
  have second_positive : (0 : ℝ) < second_prime := by exact_mod_cast second_is_prime.pos
  have gap_positive : 0 < gap := by
    have : Real.log first_prime < Real.log second_prime :=
      Real.log_lt_log first_positive (by exact_mod_cast smaller)
    exact sub_pos.2 this
  have gap_small : gap ≤ 1 / (4 * long_reach) := by
    have ratio_small : (second_prime : ℝ) / first_prime ≤ 1 + 1 / (4 * long_reach) := by
      rw [div_le_iff₀ first_positive]; exact close.le
    have log_of_ratio := Real.log_le_sub_one_of_pos (div_pos second_positive first_positive)
    rw [Real.log_div second_positive.ne' first_positive.ne'] at log_of_ratio
    linarith
  have reach_fits : reach < 1 / (2 * gap) := by
    have : 2 * long_reach ≤ 1 / (2 * gap) := by
      rw [le_div_iff₀ (by positivity)]
      have := mul_le_mul_of_nonneg_left gap_small (by positivity : 0 ≤ 4 * long_reach)
      rw [mul_one_div_cancel (by positivity)] at this
      linarith
    linarith [le_max_left reach 1]
  refine ⟨PI / gap, fun position near => ?_⟩
  exact two_close_prime_waves_stay_away_from_three_halves_for_a_long_stretch
    first_is_prime smaller (input := PI / gap) (by rw [sub_self, abs_zero]; exact div_nonneg one_pos.le (by linarith))
    (lt_of_le_of_lt near reach_fits)

end SquigglyLine
