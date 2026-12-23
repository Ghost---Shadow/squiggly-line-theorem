/-
The two parts of the test error past the threshold.

The labels are a clean target plus noise, and the shortest fit is linear in
the labels, so the error has a part from the noise and a part from the clean
labels.

**The clean part, every amplitude one.** The true weights of the clean target
fit its labels. The shortest fit is at right angles to what it misses
(Pythagoras), so its error is the squared length of the true weights minus the
squared length of the shortest fit. One more feature never lengthens the
shortest fit. So the clean part of the error never falls with one more
feature.

**The noise part, falling amplitudes.** It can rise with one more feature. The
example has four orthonormal waves on seven places, two training places and
the amplitudes of the model, `1, 1, 1/2, 1/2` (two phases of the first
frequency, two of the second). The noise is one unit of label at one training
place or the other, so the sum of the two errors is the expected error for
noise of variance one. With three waves it is 32 and with four 35.2. The waves
of the example are not tent waves: the example shows that the fall does not
follow from the waves being orthonormal and the amplitudes not rising.
-/
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace TentClock

/-- A shortest fit is at right angles to the difference from any other fit:
Pythagoras. -/
theorem any_fit_is_the_shortest_fit_plus_a_part_at_right_angles
    {Outputs : Type*} [AddCommGroup Outputs] [Module ℝ Outputs]
    {count : ℕ}
    (features : Fin count → Outputs)
    (labels : Outputs)
    (shortest other : Fin count → ℝ)
    (shortest_fits : ∑ i, shortest i • features i = labels)
    (other_fits : ∑ i, other i • features i = labels)
    (it_is_the_shortest_that_fits :
      ∀ any : Fin count → ℝ, ∑ i, any i • features i = labels →
        ∑ i, shortest i ^ 2 ≤ ∑ i, any i ^ 2) :
    ∑ i, other i ^ 2 = ∑ i, shortest i ^ 2 + ∑ i, (other i - shortest i) ^ 2 := by
  set across := ∑ i, shortest i * (other i - shortest i) with across_def
  set apart := ∑ i, (other i - shortest i) ^ 2 with apart_def
  have along_the_line : ∀ step : ℝ,
      ∑ i, (shortest i + step * (other i - shortest i)) ^ 2
        = ∑ i, shortest i ^ 2 + 2 * step * across + step ^ 2 * apart := by
    intro step
    rw [across_def, apart_def, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib,
      ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have every_point_of_the_line_fits : ∀ step : ℝ,
      ∑ i, (shortest i + step * (other i - shortest i)) • features i = labels := by
    intro step
    simp only [add_smul, mul_smul, sub_smul, Finset.sum_add_distrib, ← Finset.smul_sum,
      Finset.sum_sub_distrib, shortest_fits, other_fits, sub_self, smul_zero, add_zero]
  have at_right_angles : across = 0 := by
    have apart_nonneg : 0 ≤ apart := Finset.sum_nonneg fun i _ => sq_nonneg _
    have no_shorter := it_is_the_shortest_that_fits _
      (every_point_of_the_line_fits (-(across / (apart + 1))))
    rw [along_the_line] at no_shorter
    have positive : 0 < apart + 1 := by linarith
    have gain : 2 * -(across / (apart + 1)) * across + (-(across / (apart + 1))) ^ 2 * apart
        = -(across ^ 2 * (apart + 2) / (apart + 1) ^ 2) := by
      field_simp
      ring
    have not_positive : across ^ 2 * (apart + 2) / (apart + 1) ^ 2 ≤ 0 := by linarith
    have numerator := (div_le_iff₀ (by positivity)).mp not_positive
    rw [zero_mul] at numerator
    have square_is_zero : across ^ 2 = 0 := by
      nlinarith [sq_nonneg across]
    exact pow_eq_zero_iff two_ne_zero |>.mp square_is_zero
  have the_end_of_the_line := along_the_line 1
  rw [at_right_angles] at the_end_of_the_line
  simpa using the_end_of_the_line

/-- **With every amplitude one, the clean part of the error never falls with
one more feature, past the threshold.** `target` are the true weights of the
clean labels, `old` and `new` the shortest fits without and with the feature. -/
theorem past_the_threshold_one_more_feature_never_lowers_the_clean_part_of_the_error
    {Outputs : Type*} [AddCommGroup Outputs] [Module ℝ Outputs]
    {count : ℕ}
    (features : Fin (count + 1) → Outputs)
    (labels : Outputs)
    (target : Fin count → ℝ)
    (the_labels_are_clean : ∑ i, target i • features i.castSucc = labels)
    (old : Fin count → ℝ)
    (old_fits : ∑ i, old i • features i.castSucc = labels)
    (old_is_the_shortest :
      ∀ any : Fin count → ℝ, ∑ i, any i • features i.castSucc = labels →
        ∑ i, old i ^ 2 ≤ ∑ i, any i ^ 2)
    (new : Fin (count + 1) → ℝ)
    (new_fits : ∑ i, new i • features i = labels)
    (new_is_the_shortest :
      ∀ any : Fin (count + 1) → ℝ, ∑ i, any i • features i = labels →
        ∑ i, new i ^ 2 ≤ ∑ i, any i ^ 2) :
    let target_with_a_zero : Fin (count + 1) → ℝ := Fin.snoc target 0
    let clean_error_before := ∑ i, (target i - old i) ^ 2
    let clean_error_after := ∑ i, (target_with_a_zero i - new i) ^ 2
    clean_error_before ≤ clean_error_after := by
  intro target_with_a_zero clean_error_before clean_error_after
  have old_with_a_zero_fits :
      ∑ i, (Fin.snoc old 0 : Fin (count + 1) → ℝ) i • features i = labels := by
    simp [Fin.sum_univ_castSucc, old_fits]
  have target_with_a_zero_fits : ∑ i, target_with_a_zero i • features i = labels := by
    simp [target_with_a_zero, Fin.sum_univ_castSucc, the_labels_are_clean]
  have new_is_no_longer : ∑ i, new i ^ 2 ≤ ∑ i, old i ^ 2 := by
    have no_longer := new_is_the_shortest _ old_with_a_zero_fits
    simpa [Fin.sum_univ_castSucc] using no_longer
  have before := any_fit_is_the_shortest_fit_plus_a_part_at_right_angles
    (fun i => features i.castSucc) labels old target old_fits the_labels_are_clean
    old_is_the_shortest
  have after := any_fit_is_the_shortest_fit_plus_a_part_at_right_angles
    features labels new target_with_a_zero new_fits target_with_a_zero_fits new_is_the_shortest
  have the_zero_adds_nothing : ∑ i, target_with_a_zero i ^ 2 = ∑ i, target i ^ 2 := by
    simp [target_with_a_zero, Fin.sum_univ_castSucc]
  simp only [clean_error_before, clean_error_after]
  linarith

/-- **With the amplitudes `1, 1, 1/2, 1/2`, the noise part of the error can
rise with one more feature past the threshold.** Two training places (0 and 1),
four orthonormal waves on seven places. `three` and `four` hold, for each of
the two units of noise, the shortest fit with three and with four waves. -/
theorem past_the_threshold_with_falling_amplitudes_the_noise_part_of_the_error_can_rise :
    let waves : Fin 4 → Fin 7 → ℝ :=
      ![![0, -1/4, -2/4, -3/4, -1/4, -1/4, 0],
        ![0, -1/4, -2/4, 1/4, 3/4, -1/4, 0],
        ![-1/4, 1/4, 2/4, -2/4, 2/4, -1/4, -1/4],
        ![-1/4, 3/4, -2/4, 0, 0, 1/4, -1/4]]
    let amplitude : Fin 4 → ℝ := ![1, 1, 1/2, 1/2]
    let three : Fin 2 → Fin 4 → ℝ := ![![-2, -2, -8, 0], ![-2, -2, 0, 0]]
    let four : Fin 2 → Fin 4 → ℝ := ![![-16/5, -16/5, -28/5, -12/5], ![-8/5, -8/5, -4/5, 4/5]]
    let training_place : Fin 2 → Fin 7 := ![0, 1]
    let answer := fun (weights : Fin 4 → ℝ) (place : Fin 7) =>
      ∑ k, weights k * (amplitude k * waves k place)
    let fits_the_noise := fun (weights : Fin 4 → ℝ) (noisy : Fin 2) =>
      ∀ i, answer weights (training_place i) = if i = noisy then 1 else 0
    let noise_part := fun (weights : Fin 2 → Fin 4 → ℝ) =>
      ∑ noisy, ∑ place, answer (weights noisy) place ^ 2
    (∀ j k, ∑ place, waves j place * waves k place = if j = k then 1 else 0)
      ∧ (∀ noisy, fits_the_noise (three noisy) noisy
          ∧ ∀ other, other 3 = 0 → fits_the_noise other noisy →
              ∑ k, three noisy k ^ 2 ≤ ∑ k, other k ^ 2)
      ∧ (∀ noisy, fits_the_noise (four noisy) noisy
          ∧ ∀ other, fits_the_noise other noisy →
              ∑ k, four noisy k ^ 2 ≤ ∑ k, other k ^ 2)
      ∧ noise_part three = 32 ∧ noise_part four = 176 / 5 := by
  intro waves amplitude three four training_place answer fits_the_noise noise_part
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro j k
    fin_cases j <;> fin_cases k <;> simp [waves, Fin.sum_univ_succ] <;> norm_num
  · intro noisy
    refine ⟨?_, ?_⟩
    · intro i
      fin_cases noisy <;> fin_cases i <;>
        simp [answer, three, training_place, waves, amplitude, Fin.sum_univ_succ] <;> norm_num
    · intro other no_fourth fits
      have first := fits 0
      have second := fits 1
      fin_cases noisy <;>
        simp [answer, training_place, waves, amplitude, three, Fin.sum_univ_succ, no_fourth]
          at first second ⊢ <;>
        nlinarith [sq_nonneg (other 0 + 2), sq_nonneg (other 1 + 2), sq_nonneg (other 2 + 8),
          sq_nonneg (other 2)]
  · intro noisy
    refine ⟨?_, ?_⟩
    · intro i
      fin_cases noisy <;> fin_cases i <;>
        simp [answer, four, training_place, waves, amplitude, Fin.sum_univ_succ] <;> norm_num
    · intro other fits
      have first := fits 0
      have second := fits 1
      fin_cases noisy <;>
        simp [answer, training_place, waves, amplitude, four, Fin.sum_univ_succ]
          at first second ⊢
      · nlinarith [sq_nonneg (other 0 + 16/5), sq_nonneg (other 1 + 16/5),
          sq_nonneg (other 2 + 28/5), sq_nonneg (other 3 + 12/5)]
      · nlinarith [sq_nonneg (other 0 + 8/5), sq_nonneg (other 1 + 8/5),
          sq_nonneg (other 2 + 4/5), sq_nonneg (other 3 - 4/5)]
  · simp [noise_part, answer, three, waves, amplitude, Fin.sum_univ_succ]
    norm_num
  · simp [noise_part, answer, four, waves, amplitude, Fin.sum_univ_succ]
    norm_num

end TentClock

end SquigglyLine
