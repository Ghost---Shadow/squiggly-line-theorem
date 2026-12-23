/-
The four claims for the parity network, read on the counts it is given.

`book/connection-to-famous-problems/parity-is-a-zigzag/README.md` builds `layer_count` tent layers
that read the share `count / 2 ^ layer_count` and give the parity of the count. The inputs are
whole numbers. Because the output changes at every step of the count, every count has both labels
0 and 1 at most one step away, which is `1 / 2 ^ layer_count` in the share. So the nearest distance
to either label goes to zero as the layers grow (claim 2), and any target with values 0 and 1 is
fitted by moving each count by at most one (claim 4).

For a label strictly between 0 and 1 the same claims are false: no count gives such a value, so no
warp of counts fits it.
-/
import «connection-to-the-wind-tunnel».folds.Depth

namespace SquigglyLine

/-- The tent layers at a count give 0 for an even count and 1 for an odd one. -/
theorem tent_layers_at_a_count_give_its_parity
    (layer_count count : ℕ)
    (count_fits : count ≤ 2 ^ layer_count) :
    APPLY_TENT^[layer_count] ((count : ℝ) / 2 ^ layer_count)
      = if Even count then 0 else 1 :=
  tent_layers_zigzag_on_the_grid layer_count count count_fits

/-- **Every count has a count at most one step away where the network gives the wanted bit.** -/
theorem every_count_has_each_bit_at_most_one_step_away
    (layer_count count : ℕ)
    (count_fits : count ≤ 2 ^ layer_count)
    (wanted_bit : Bool) :
    let wanted : ℝ := if wanted_bit then 1 else 0
    let top_count : ℕ := 2 ^ layer_count
    ∃ near_count : ℕ, near_count ≤ top_count ∧ near_count ≤ count + 1 ∧ count ≤ near_count + 1 ∧
      APPLY_TENT^[layer_count] ((near_count : ℝ) / 2 ^ layer_count) = wanted := by
  intro wanted top_count
  have top_is_positive : 1 ≤ top_count := Nat.one_le_two_pow
  have has_wanted : ∀ near_count : ℕ, near_count ≤ top_count →
      (Even near_count ↔ wanted_bit = false) →
      APPLY_TENT^[layer_count] ((near_count : ℝ) / 2 ^ layer_count) = wanted := by
    intro near_count near_fits parity_matches
    rw [tent_layers_at_a_count_give_its_parity layer_count near_count near_fits]
    cases wanted_bit with
    | false => simp [wanted, parity_matches.2 rfl]
    | true =>
      have : ¬ Even near_count := fun even => Bool.noConfusion (parity_matches.1 even)
      simp [wanted, this]
  by_cases already : Even count ↔ wanted_bit = false
  · exact ⟨count, count_fits, by omega, by omega, has_wanted count count_fits already⟩
  · have flips : ∀ other : ℕ, (Even other ↔ ¬ Even count) → (Even other ↔ wanted_bit = false) := by
      intro other other_flips
      rw [other_flips]
      tauto
    rcases Nat.eq_zero_or_pos count with count_is_zero | count_positive
    · refine ⟨1, top_is_positive, by omega, by omega, has_wanted 1 top_is_positive ?_⟩
      exact flips 1 (by simp [count_is_zero])
    · have below_fits : count - 1 ≤ top_count := le_trans (Nat.sub_le _ _) count_fits
      refine ⟨count - 1, below_fits, by omega, by omega, has_wanted _ below_fits ?_⟩
      refine flips _ ?_
      rw [Nat.even_sub (by omega)]
      simp

/-- **Any target with values 0 and 1 on the counts is fitted by moving each count at most one
step.** -/
theorem any_bit_target_is_fitted_by_moving_each_count_at_most_one_step
    (layer_count : ℕ)
    (target : ℕ → Bool) :
    let top_count : ℕ := 2 ^ layer_count
    ∃ warp : ℕ → ℕ, ∀ count ≤ top_count,
      warp count ≤ top_count ∧ warp count ≤ count + 1 ∧ count ≤ warp count + 1 ∧
      APPLY_TENT^[layer_count] ((warp count : ℝ) / 2 ^ layer_count)
        = if target count then 1 else 0 := by
  intro top_count
  have each_count : ∀ count, ∃ near_count : ℕ, count ≤ top_count →
      near_count ≤ top_count ∧ near_count ≤ count + 1 ∧ count ≤ near_count + 1 ∧
      APPLY_TENT^[layer_count] ((near_count : ℝ) / 2 ^ layer_count)
        = if target count then 1 else 0 := by
    intro count
    by_cases count_fits : count ≤ top_count
    · obtain ⟨near_count, works⟩ :=
        every_count_has_each_bit_at_most_one_step_away layer_count count count_fits (target count)
      exact ⟨near_count, fun _ => works⟩
    · exact ⟨0, fun fits => absurd fits count_fits⟩
  choose warp warp_works using each_count
  exact ⟨warp, warp_works⟩

/-- **No count gives a value strictly between 0 and 1.** So a label such as `1 / 2` is at no
distance from any count, and no warp of counts fits it. -/
theorem no_count_gives_a_value_strictly_between_zero_and_one
    (layer_count count : ℕ)
    (count_fits : count ≤ 2 ^ layer_count)
    {label : ℝ}
    (label_positive : 0 < label)
    (label_below_one : label < 1) :
    APPLY_TENT^[layer_count] ((count : ℝ) / 2 ^ layer_count) ≠ label := by
  rw [tent_layers_at_a_count_give_its_parity layer_count count count_fits]
  split_ifs <;> intro equal <;> linarith

end SquigglyLine
