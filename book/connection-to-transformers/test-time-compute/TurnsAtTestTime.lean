import Mathlib

/-!
# Which forms of test-time compute can add squiggles

Page: `book/connection-to-transformers/test-time-compute/README.md`.

An average of samples is no steeper than its steepest sample (`average_slope_is_at_most_steepest_member`).
This file asks about the other forms of sampling, and about turns (the number of times a curve
changes from rising to falling) as well as slope.

**Plain English.**
* **Vote.** Take the yes-or-no answers "is `x > 1`", "is `x < 2`" and "is `x > 3`". Each changes
  once. Their majority is no, yes, no, yes at `0, 1.5, 2.5, 4`: it changes three times. So a vote
  can change its answer more often than any voter.
* **Checker.** Give the checker the flat samples `0, 1/count, 2/count, ..., 1`. For a target
  between 0 and 1 the nearest sample is within `1 / (2 × count)`. So the checked answer follows any
  curve in `[0, 1]`, however many turns it has, although each sample has none.
* **Average.** `x³` and `-3x` each turn not at all (one only rises, one only falls). Their average
  is -1, 1, -1, 1 at `-2, -1, 1, 2`: it turns twice. An average adds no slope, but it can add
  turns.
-/

namespace TurnsAtTestTime

/-- The majority of three yes-or-no answers, as the number 1 or 0. -/
noncomputable def MAJORITY_OF_THREE (x : ℝ) : ℝ :=
  if (1 < x ∧ x < 2) ∨ (1 < x ∧ 3 < x) ∨ (x < 2 ∧ 3 < x) then 1 else 0

/-- A vote of three answers that each change once can change three times. -/
theorem a_vote_can_change_its_answer_more_often_than_any_voter :
    let first  := fun x : ℝ => if 1 < x then (1 : ℝ) else 0
    let second := fun x : ℝ => if x < 2 then (1 : ℝ) else 0
    let third  := fun x : ℝ => if 3 < x then (1 : ℝ) else 0
    Monotone first ∧ Antitone second ∧ Monotone third ∧
      (∀ x, MAJORITY_OF_THREE x = if 2 ≤ first x + second x + third x then 1 else 0) ∧
      MAJORITY_OF_THREE 0 = 0 ∧ MAJORITY_OF_THREE 1.5 = 1 ∧
      MAJORITY_OF_THREE 2.5 = 0 ∧ MAJORITY_OF_THREE 4 = 1 := by
  intro first second third
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a b a_le_b
    simp only [first]
    split_ifs <;> linarith
  · intro a b a_le_b
    simp only [second]
    split_ifs <;> linarith
  · intro a b a_le_b
    simp only [third]
    split_ifs <;> linarith
  · intro x
    by_cases one : 1 < x <;> by_cases two : x < 2 <;> by_cases three : 3 < x <;>
      norm_num [MAJORITY_OF_THREE, first, second, third, one, two, three]
  all_goals norm_num [MAJORITY_OF_THREE]

/-- With the flat samples `0, 1/count, ..., 1` and a checker that keeps the nearest, the answer is
within `1 / (2 × count)` of any target between 0 and 1. -/
theorem a_checker_over_flat_samples_follows_any_curve
    {Inputs : Type*} (target : Inputs → ℝ) (count : ℕ) (count_pos : 0 < count)
    (target_in_range : ∀ x, 0 ≤ target x ∧ target x ≤ 1) :
    ∃ picked : Inputs → ℕ, ∀ x,
      picked x ≤ count ∧
      |(picked x : ℝ) / count - target x| ≤ 1 / (2 * count) ∧
      ∀ other ≤ count, |(picked x : ℝ) / count - target x| ≤ |(other : ℝ) / count - target x| := by
  have some_nearest : ∀ x, ∃ best ≤ count,
      ∀ other ≤ count, |(best : ℝ) / count - target x| ≤ |(other : ℝ) / count - target x| := by
    intro x
    obtain ⟨best, best_in, best_is_least⟩ := Finset.exists_min_image (Finset.range (count + 1))
      (fun k : ℕ => |(k : ℝ) / count - target x|) ⟨0, by simp⟩
    exact ⟨best, by simpa [Nat.lt_succ_iff] using best_in,
      fun other small => best_is_least other (by simpa [Nat.lt_succ_iff] using small)⟩
  choose picked picked_small picked_least using some_nearest
  refine ⟨picked, fun x => ⟨picked_small x, ?_, picked_least x⟩⟩
  have count_real : (0 : ℝ) < count := by exact_mod_cast count_pos
  obtain ⟨target_low, target_high⟩ := target_in_range x
  set rounded := ⌊target x * count + 1 / 2⌋₊ with rounded_is
  have rounded_low : (rounded : ℝ) ≤ target x * count + 1 / 2 :=
    Nat.floor_le (by positivity)
  have rounded_high : target x * count + 1 / 2 < rounded + 1 := Nat.lt_floor_add_one _
  have rounded_small : rounded ≤ count := by
    have : rounded < count + 1 := by
      rw [rounded_is, Nat.floor_lt (by positivity)]
      push_cast
      nlinarith
    omega
  refine (picked_least x rounded rounded_small).trans ?_
  have gap : (rounded : ℝ) / count - target x = (rounded - target x * count) / count := by
    field_simp
  rw [gap, abs_div, abs_of_pos count_real,
    show (1 : ℝ) / (2 * count) = (1 / 2) / count by ring]
  gcongr
  rw [abs_le]
  constructor <;> linarith

/-- An average of a curve that only rises and a curve that only falls can turn twice. -/
theorem an_average_of_curves_with_no_turn_can_turn_twice :
    let rising  := fun x : ℝ => x ^ 3
    let falling := fun x : ℝ => -3 * x
    let average := fun x : ℝ => (rising x + falling x) / 2
    Monotone rising ∧ Antitone falling ∧
      average (-2) < average (-1) ∧ average 1 < average (-1) ∧ average 1 < average 2 := by
  intro rising falling average
  refine ⟨(Odd.strictMono_pow (by decide : Odd 3)).monotone, ?_, ?_, ?_, ?_⟩
  · intro a b a_le_b
    simp only [falling]
    linarith
  all_goals norm_num [average, rising, falling]

end TurnsAtTestTime
