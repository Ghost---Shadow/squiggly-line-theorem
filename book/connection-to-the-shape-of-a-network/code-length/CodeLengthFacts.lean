/-
No code shortens many strings, and what a floor under every prediction costs.
For the page "Compression and code length".

In plain English. A model that predicts the next label gives every list of
labels a chance, and the chances add to at most one. The code length of a
list is minus the logarithm, base two, of its chance.

* **Few strings get a short code.** At most `1 / threshold` strings can have
  chance `threshold` or more, because the chances add to at most one.
* **A code shortens only a small share of random strings.** Among
  `string_count` strings, the uniform code gives each the chance
  `1 / string_count`. A string whose code is shorter than that by
  `log₂ saving` bits has chance at least `saving / string_count`, and at most
  the share `1 / saving` of the strings can have it. With `saving = 2 ^ k`:
  no model, however large, shortens more than one random labelling in `2 ^ k`
  by `k` bits. So a model that predicts the labels of a held-out stream well
  has found structure; it cannot have been lucky often.
* **Mixing in a uniform guess caps the cost of a label.** If each prediction
  is mixed with the uniform guess over `class_count` classes with share
  `mix`, every label has chance at least `mix / class_count` and costs at
  most `log₂ (class_count / mix)` bits, however wrong the model is. This is
  why a predictor that is scored by code length never predicts zero.

Theorems:
* `few_strings_get_a_short_code`
* `a_code_shortens_only_a_small_share_of_the_strings`
* `mixing_in_a_uniform_guess_caps_the_cost_of_a_label`
-/
import Mathlib.Analysis.SpecialFunctions.Log.Base
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open Real

section Counting

variable {Strings : Type*} [Fintype Strings]

open Classical in
/-- **Few strings get a short code.** If the chances are at least zero and add
to at most one, at most `1 / threshold` strings have chance `threshold` or
more. -/
theorem few_strings_get_a_short_code
    (chance : Strings → ℝ)
    (chance_nonneg : ∀ string, 0 ≤ chance string)
    (chances_add_to_at_most_one : ∑ string, chance string ≤ 1)
    {threshold : ℝ}
    (threshold_pos : 0 < threshold) :
    let strings_with_a_short_code :=
      Finset.univ.filter fun string => threshold ≤ chance string
    (strings_with_a_short_code.card : ℝ) ≤ 1 / threshold := by
  intro strings_with_a_short_code
  rw [le_div_iff₀ threshold_pos]
  calc (strings_with_a_short_code.card : ℝ) * threshold
      = ∑ _string ∈ strings_with_a_short_code, threshold := by
        rw [Finset.sum_const, nsmul_eq_mul]
    _ ≤ ∑ string ∈ strings_with_a_short_code, chance string :=
        Finset.sum_le_sum fun string string_is_short =>
          (Finset.mem_filter.mp string_is_short).2
    _ ≤ ∑ string, chance string :=
        Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
          fun string _ _ => chance_nonneg string
    _ ≤ 1 := chances_add_to_at_most_one

open Classical in
/-- **A code shortens only a small share of the strings.** The strings whose
chance is at least `saving` times the uniform chance `1 / string_count` are
at most the share `1 / saving` of all strings. -/
theorem a_code_shortens_only_a_small_share_of_the_strings
    [Nonempty Strings]
    (chance : Strings → ℝ)
    (chance_nonneg : ∀ string, 0 ≤ chance string)
    (chances_add_to_at_most_one : ∑ string, chance string ≤ 1)
    {saving : ℝ}
    (saving_pos : 0 < saving) :
    let string_count := (Fintype.card Strings : ℝ)
    let strings_with_a_shorter_code :=
      Finset.univ.filter fun string => saving / string_count ≤ chance string
    (strings_with_a_shorter_code.card : ℝ) / string_count ≤ 1 / saving := by
  intro string_count strings_with_a_shorter_code
  have string_count_pos : 0 < string_count := by
    show (0 : ℝ) < (Fintype.card Strings : ℝ)
    exact_mod_cast Fintype.card_pos
  have count_bound :=
    few_strings_get_a_short_code chance chance_nonneg chances_add_to_at_most_one
      (threshold := saving / string_count) (div_pos saving_pos string_count_pos)
  simp only at count_bound
  have as_ratio : 1 / (saving / string_count) = string_count / saving := by
    rw [one_div, inv_div]
  rw [as_ratio] at count_bound
  rw [div_le_iff₀ string_count_pos]
  calc (strings_with_a_shorter_code.card : ℝ)
      ≤ string_count / saving := count_bound
    _ = 1 / saving * string_count := by ring

end Counting

/-- **Mixing in a uniform guess caps the cost of a label.** A prediction mixed
with the uniform guess over `class_count` classes, with share `mix`, costs at
most `log₂ (class_count / mix)` bits, whatever chance the model gave. -/
theorem mixing_in_a_uniform_guess_caps_the_cost_of_a_label
    {model_chance mix class_count : ℝ}
    (model_chance_nonneg : 0 ≤ model_chance)
    (mix_pos : 0 < mix)
    (mix_le_one : mix ≤ 1)
    (class_count_pos : 0 < class_count) :
    let mixed_chance := mix / class_count + (1 - mix) * model_chance
    let cost_in_bits := -logb 2 mixed_chance
    cost_in_bits ≤ logb 2 (class_count / mix) := by
  intro mixed_chance cost_in_bits
  show -logb 2 (mix / class_count + (1 - mix) * model_chance)
    ≤ logb 2 (class_count / mix)
  have floor_pos : 0 < mix / class_count := div_pos mix_pos class_count_pos
  have floor_le : mix / class_count
      ≤ mix / class_count + (1 - mix) * model_chance := by
    have : 0 ≤ (1 - mix) * model_chance :=
      mul_nonneg (by linarith) model_chance_nonneg
    linarith
  have log_floor :
      logb 2 (mix / class_count)
        ≤ logb 2 (mix / class_count + (1 - mix) * model_chance) :=
    logb_le_logb_of_le (by norm_num) floor_pos floor_le
  have flipped : logb 2 (class_count / mix) = -logb 2 (mix / class_count) := by
    rw [← logb_inv, inv_div]
  rw [flipped]
  linarith

end SquigglyLine
