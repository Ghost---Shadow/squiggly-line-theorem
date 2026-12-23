/-
XOR with ReLUs: two are enough, one is not. For the page "The perceptron".

In plain English. XOR asks for a score that is negative at `(0, 0)` and
`(1, 1)` and positive at `(0, 1)` and `(1, 0)`. No straight line does it.

* **Two ReLUs do.** `max (x - y) 0 + max (y - x) 0` is `|x - y|`: zero where
  the inputs agree and one where they differ. Subtract a half.
* **One ReLU does not.** A score `outer * max (w₁ x + w₂ y + bias) 0 + shift`
  cannot split XOR. Write `p` for the number inside the ReLU at each corner.
  It is a straight line in the inputs, so `p(0,0) + p(1,1) = p(0,1) + p(1,0)`.
  If `outer` is positive, the ReLU must be larger at both mixed corners than
  at both equal corners; then it is switched on at the mixed corners, and
  `p(0,1) + p(1,0)` is larger than `p(0,0) + p(1,1)`, which contradicts the
  line. If `outer` is negative the same argument runs with the corners
  swapped, and if it is zero the score is the same everywhere.

So the smallest network of this kind that solves XOR has two hidden units.

Theorems:
* `two_relus_split_xor`
* `one_relu_does_not_split_xor`
-/
import «fundamentals-the-perceptron-xor-and-no-free-lunch».«the-perceptron».Perceptron

namespace SquigglyLine

/-- **Two ReLUs split XOR.** -/
theorem two_relus_split_xor :
    let score : ScoreFunction :=
      fun first second => max (first - second) 0 + max (second - first) 0 - 1 / 2
    SEPARATES_XOR score := by
  intro score
  show SEPARATES_XOR
    (fun first second => max (first - second) 0 + max (second - first) 0 - 1 / 2)
  simp only [SEPARATES_XOR]
  norm_num

/-- **One ReLU does not split XOR**, whatever its two weights, its bias, the
weight on its output and the shift added at the end. -/
theorem one_relu_does_not_split_xor
    (first_weight second_weight bias outer_weight shift : ℝ) :
    let score : ScoreFunction := fun first second =>
      outer_weight * max (first_weight * first + second_weight * second + bias) 0
        + shift
    ¬ SEPARATES_XOR score := by
  intro score
  show ¬ SEPARATES_XOR (fun first second =>
    outer_weight * max (first_weight * first + second_weight * second + bias) 0
      + shift)
  simp only [SEPARATES_XOR]
  rintro ⟨negative_at_0_0, negative_at_1_1, positive_at_0_1, positive_at_1_0⟩
  -- The ReLU at the four corners, and the number inside it.
  set at_0_0 := max (first_weight * 0 + second_weight * 0 + bias) 0 with at_0_0_def
  set at_1_1 := max (first_weight * 1 + second_weight * 1 + bias) 0 with at_1_1_def
  set at_0_1 := max (first_weight * 0 + second_weight * 1 + bias) 0 with at_0_1_def
  set at_1_0 := max (first_weight * 1 + second_weight * 0 + bias) 0 with at_1_0_def
  have inside_le_0_0 : first_weight * 0 + second_weight * 0 + bias ≤ at_0_0 :=
    le_max_left _ _
  have inside_le_1_1 : first_weight * 1 + second_weight * 1 + bias ≤ at_1_1 :=
    le_max_left _ _
  have inside_le_0_1 : first_weight * 0 + second_weight * 1 + bias ≤ at_0_1 :=
    le_max_left _ _
  have inside_le_1_0 : first_weight * 1 + second_weight * 0 + bias ≤ at_1_0 :=
    le_max_left _ _
  have nonneg_0_0 : 0 ≤ at_0_0 := le_max_right _ _
  have nonneg_1_1 : 0 ≤ at_1_1 := le_max_right _ _
  have nonneg_0_1 : 0 ≤ at_0_1 := le_max_right _ _
  have nonneg_1_0 : 0 ≤ at_1_0 := le_max_right _ _
  -- Where the ReLU is positive it equals the number inside.
  have on_0_0 : 0 < at_0_0 → at_0_0 = first_weight * 0 + second_weight * 0 + bias := by
    intro is_on
    rcases max_cases (first_weight * 0 + second_weight * 0 + bias) 0 with ⟨eq, _⟩ | ⟨eq, _⟩
    · exact eq
    · rw [at_0_0_def, eq] at is_on; exact absurd is_on (lt_irrefl 0)
  have on_1_1 : 0 < at_1_1 → at_1_1 = first_weight * 1 + second_weight * 1 + bias := by
    intro is_on
    rcases max_cases (first_weight * 1 + second_weight * 1 + bias) 0 with ⟨eq, _⟩ | ⟨eq, _⟩
    · exact eq
    · rw [at_1_1_def, eq] at is_on; exact absurd is_on (lt_irrefl 0)
  have on_0_1 : 0 < at_0_1 → at_0_1 = first_weight * 0 + second_weight * 1 + bias := by
    intro is_on
    rcases max_cases (first_weight * 0 + second_weight * 1 + bias) 0 with ⟨eq, _⟩ | ⟨eq, _⟩
    · exact eq
    · rw [at_0_1_def, eq] at is_on; exact absurd is_on (lt_irrefl 0)
  have on_1_0 : 0 < at_1_0 → at_1_0 = first_weight * 1 + second_weight * 0 + bias := by
    intro is_on
    rcases max_cases (first_weight * 1 + second_weight * 0 + bias) 0 with ⟨eq, _⟩ | ⟨eq, _⟩
    · exact eq
    · rw [at_1_0_def, eq] at is_on; exact absurd is_on (lt_irrefl 0)
  rcases lt_trichotomy outer_weight 0 with outer_neg | outer_zero | outer_pos
  · -- A negative outer weight: the ReLU is larger at the equal corners.
    have equal_above_0_1 : at_0_1 < at_0_0 := by
      by_contra not_above
      rw [not_lt] at not_above
      nlinarith [mul_le_mul_of_nonpos_left not_above outer_neg.le]
    have equal_above_1_0 : at_1_0 < at_1_1 := by
      by_contra not_above
      rw [not_lt] at not_above
      nlinarith [mul_le_mul_of_nonpos_left not_above outer_neg.le]
    have is_0_0 := on_0_0 (lt_of_le_of_lt nonneg_0_1 equal_above_0_1)
    have is_1_1 := on_1_1 (lt_of_le_of_lt nonneg_1_0 equal_above_1_0)
    linarith
  · rw [outer_zero] at negative_at_0_0 positive_at_0_1
    linarith
  · -- A positive outer weight: the ReLU is larger at the mixed corners.
    have mixed_above_0_0 : at_0_0 < at_0_1 := by
      by_contra not_above
      rw [not_lt] at not_above
      nlinarith [mul_le_mul_of_nonneg_left not_above outer_pos.le]
    have mixed_above_1_1 : at_1_1 < at_1_0 := by
      by_contra not_above
      rw [not_lt] at not_above
      nlinarith [mul_le_mul_of_nonneg_left not_above outer_pos.le]
    have is_0_1 := on_0_1 (lt_of_le_of_lt nonneg_0_0 mixed_above_0_0)
    have is_1_0 := on_1_0 (lt_of_le_of_lt nonneg_1_1 mixed_above_1_1)
    linarith

end SquigglyLine
