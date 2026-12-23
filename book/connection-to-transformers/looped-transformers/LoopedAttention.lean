/-
Looped attention whose scores depend on the tokens.

The layer takes `tokens`, scores token `j` for token `i` by
`sharpness × tokens i × tokens j`, takes the softmax, averages the tokens with
those weights, and mixes `1 - mix` of the input back in.

**It shrinks while `mix × (1 + 2 × sharpness × size²) < 1`**, for tokens no
larger than `size`. Split the change of a new token into two parts. The old
weights on the changed tokens move it by at most the largest token change `gap`.
The changed weights on the new tokens move it by at most `size` times the summed
change of the weights. A softmax changes, in summed size, by at most the largest
change of a score (differentiate along the straight line between the two score
lists: the derivative of `Σ sign_j × weight_j` is the weighted covariance of the
signs with the score changes), and a score changes by at most
`2 × sharpness × size × gap`.

**It need not shrink otherwise.** Two tokens `-1, 1` against `-2, 2`, with
sharpness `log 2`: the tokens move by 1, the averaged tokens by `1779 / 1285`,
so with three quarters of the average kept the layer still spreads them.
-/
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

section LoopedAttention

variable {Tokens : Type*} [Fintype Tokens] [Nonempty Tokens]

/-- The softmax of a list of scores.
Python: `np.exp(score) / np.exp(score).sum()`. -/
noncomputable def GET_SOFTMAX_WEIGHT (score : Tokens → ℝ) (j : Tokens) : ℝ :=
  Real.exp (score j) / ∑ k, Real.exp (score k)

theorem softmax_weights_are_not_negative_and_add_to_one (score : Tokens → ℝ) :
    (∀ j, 0 ≤ GET_SOFTMAX_WEIGHT score j) ∧ ∑ j, GET_SOFTMAX_WEIGHT score j = 1 := by
  have total_is_positive : 0 < ∑ k, Real.exp (score k) :=
    Finset.sum_pos (fun k _ => Real.exp_pos _) Finset.univ_nonempty
  refine ⟨fun j => div_nonneg (Real.exp_pos _).le total_is_positive.le, ?_⟩
  unfold GET_SOFTMAX_WEIGHT
  rw [← Finset.sum_div, div_self total_is_positive.ne']

/-- **The softmax weights change, summed, by at most the largest change of a
score.** -/
theorem softmax_weights_change_by_at_most_the_largest_change_of_a_score
    (score other_score : Tokens → ℝ) {score_gap : ℝ}
    (scores_are_close : ∀ j, |other_score j - score j| ≤ score_gap) :
    let change := fun j => GET_SOFTMAX_WEIGHT other_score j - GET_SOFTMAX_WEIGHT score j
    ∑ j, |change j| ≤ score_gap := by
  intro change
  have gap_is_not_negative : 0 ≤ score_gap :=
    (abs_nonneg _).trans (scores_are_close (Classical.arbitrary Tokens))
  -- The signs of the changes turn the summed size into one difference.
  set sign : Tokens → ℝ := fun j => if 0 ≤ change j then 1 else -1 with sign_name
  set step : Tokens → ℝ := fun j => other_score j - score j with step_name
  set on_the_way : ℝ → Tokens → ℝ := fun u j => score j + u * step j with on_the_way_name
  set signed : ℝ → ℝ := fun u =>
    (∑ j, sign j * Real.exp (on_the_way u j)) / ∑ k, Real.exp (on_the_way u k) with signed_name
  have total_is_positive : ∀ u, 0 < ∑ k, Real.exp (on_the_way u k) := fun u =>
    Finset.sum_pos (fun k _ => Real.exp_pos _) Finset.univ_nonempty
  have signed_is_the_signed_weights : ∀ u,
      signed u = ∑ j, sign j * GET_SOFTMAX_WEIGHT (on_the_way u) j := by
    intro u
    simp only [signed_name, GET_SOFTMAX_WEIGHT, mul_div_assoc', Finset.sum_div]
  have summed_size_is_a_difference : ∑ j, |change j| = signed 1 - signed 0 := by
    have at_start : on_the_way 0 = score := by
      funext j; simp [on_the_way_name]
    have at_end : on_the_way 1 = other_score := by
      funext j; simp [on_the_way_name, step_name]
    rw [signed_is_the_signed_weights, signed_is_the_signed_weights, at_start, at_end,
      ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [← mul_sub]
    show |change j| = sign j * change j
    simp only [sign_name]
    split_ifs with positive
    · rw [abs_of_nonneg positive, one_mul]
    · rw [abs_of_neg (not_le.mp positive), neg_one_mul]
  -- The derivative along the way is a weighted covariance.
  have derivative : ∀ u : ℝ, HasDerivAt signed
      (∑ j, GET_SOFTMAX_WEIGHT (on_the_way u) j * step j
        * (sign j - ∑ k, sign k * GET_SOFTMAX_WEIGHT (on_the_way u) k)) u := by
    intro u
    have each : ∀ j, HasDerivAt (fun v => Real.exp (on_the_way v j))
        (Real.exp (on_the_way u j) * step j) u := by
      intro j
      have line : HasDerivAt (fun v => on_the_way v j) (step j) u := by
        simpa [on_the_way_name] using
          ((hasDerivAt_id u).mul_const (step j)).const_add (score j)
      exact line.exp
    have top : HasDerivAt (fun v => ∑ j, sign j * Real.exp (on_the_way v j))
        (∑ j, sign j * (Real.exp (on_the_way u j) * step j)) u :=
      HasDerivAt.fun_sum fun j _ => (each j).const_mul (sign j)
    have bottom : HasDerivAt (fun v => ∑ k, Real.exp (on_the_way v k))
        (∑ k, Real.exp (on_the_way u k) * step k) u :=
      HasDerivAt.fun_sum fun k _ => each k
    have quotient := top.div bottom (total_is_positive u).ne'
    refine quotient.congr_deriv ?_
    set total := ∑ k, Real.exp (on_the_way u k) with total_name
    have total_ne : total ≠ 0 := (total_is_positive u).ne'
    set mean := ∑ k, sign k * GET_SOFTMAX_WEIGHT (on_the_way u) k with mean_name
    have mean_is : mean = (∑ k, sign k * Real.exp (on_the_way u k)) / total := by
      simp only [mean_name, GET_SOFTMAX_WEIGHT, ← total_name, mul_div_assoc', Finset.sum_div]
    have split : ∑ j, GET_SOFTMAX_WEIGHT (on_the_way u) j * step j * (sign j - mean)
        = (∑ j, sign j * (Real.exp (on_the_way u j) * step j)) / total
          - mean * ((∑ k, Real.exp (on_the_way u k) * step k) / total) := by
      rw [Finset.sum_div, Finset.sum_div, Finset.mul_sum, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      simp only [GET_SOFTMAX_WEIGHT, ← total_name]
      ring
    rw [split, mean_is]
    field_simp
  have derivative_is_small : ∀ u : ℝ,
      ‖∑ j, GET_SOFTMAX_WEIGHT (on_the_way u) j * step j
        * (sign j - ∑ k, sign k * GET_SOFTMAX_WEIGHT (on_the_way u) k)‖ ≤ score_gap := by
    intro u
    obtain ⟨not_negative, add_to_one⟩ :=
      softmax_weights_are_not_negative_and_add_to_one (on_the_way u)
    set weight := GET_SOFTMAX_WEIGHT (on_the_way u) with weight_name
    set mean := ∑ k, sign k * weight k with mean_name
    have square_of_sign : ∀ j, sign j ^ 2 = 1 := fun j => by
      simp only [sign_name]; split_ifs <;> norm_num
    have spread_of_signs : ∑ j, weight j * |sign j - mean| ≤ 1 := by
      have variance : ∑ j, weight j * (sign j - mean) ^ 2 = 1 - mean ^ 2 := by
        have expanded : ∀ j, weight j * (sign j - mean) ^ 2
            = weight j - 2 * mean * (sign j * weight j) + mean ^ 2 * weight j := by
          intro j
          have := square_of_sign j
          linear_combination (weight j) * this
        simp only [expanded, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
          add_to_one, ← mean_name]
        ring
      have cauchy_schwarz := Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul Finset.univ
        (r := fun j => weight j * |sign j - mean|) (f := weight)
        (g := fun j => weight j * (sign j - mean) ^ 2)
        (fun j _ => not_negative j) (fun j _ => mul_nonneg (not_negative j) (sq_nonneg _))
        (fun j _ => le_of_eq (by rw [mul_pow, sq_abs]; ring))
      rw [add_to_one, one_mul, variance] at cauchy_schwarz
      have left_is_not_negative : 0 ≤ ∑ j, weight j * |sign j - mean| :=
        Finset.sum_nonneg fun j _ => mul_nonneg (not_negative j) (abs_nonneg _)
      nlinarith [sq_nonneg mean]
    calc ‖∑ j, weight j * step j * (sign j - mean)‖
        ≤ ∑ j, ‖weight j * step j * (sign j - mean)‖ := norm_sum_le _ _
      _ ≤ ∑ j, score_gap * (weight j * |sign j - mean|) := by
          refine Finset.sum_le_sum fun j _ => ?_
          rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_nonneg (not_negative j)]
          have step_is_small : |step j| ≤ score_gap := scores_are_close j
          calc weight j * |step j| * |sign j - mean|
              ≤ weight j * score_gap * |sign j - mean| :=
                mul_le_mul_of_nonneg_right
                  (mul_le_mul_of_nonneg_left step_is_small (not_negative j)) (abs_nonneg _)
            _ = score_gap * (weight j * |sign j - mean|) := by ring
      _ = score_gap * ∑ j, weight j * |sign j - mean| := by rw [Finset.mul_sum]
      _ ≤ score_gap * 1 := mul_le_mul_of_nonneg_left spread_of_signs gap_is_not_negative
      _ = score_gap := mul_one _
  have along_the_way := norm_image_sub_le_of_norm_deriv_le_segment_01'
    (f := signed) (C := score_gap)
    (fun u _ => (derivative u).hasDerivWithinAt) (fun u _ => derivative_is_small u)
  rw [summed_size_is_a_difference]
  exact (le_abs_self _).trans along_the_way

/-- One layer of attention on number tokens, scored by the tokens themselves. -/
noncomputable def ATTEND_BY_THE_TOKENS
    (sharpness : ℝ) (tokens : Tokens → ℝ) (i : Tokens) : ℝ :=
  ∑ j, GET_SOFTMAX_WEIGHT (fun k => sharpness * tokens i * tokens k) j * tokens j

/-- **With the input mixed back in, looped attention with token-dependent scores
shrinks while `mix × (1 + 2 sharpness size²) < 1`.** Tokens are no larger than
`size`; `gap` bounds the change of every token. -/
theorem mixed_attention_with_token_scores_moves_states_at_most_the_factor_times_apart
    {sharpness size mix gap : ℝ}
    (sharpness_is_not_negative : 0 ≤ sharpness)
    (mix_is_not_negative : 0 ≤ mix)
    (input tokens other : Tokens → ℝ)
    (tokens_are_small : ∀ j, |tokens j| ≤ size)
    (others_are_small : ∀ j, |other j| ≤ size)
    (tokens_are_close : ∀ j, |tokens j - other j| ≤ gap)
    (i : Tokens) :
    let layer := fun (state : Tokens → ℝ) (i : Tokens) =>
      (1 - mix) * input i + mix * ATTEND_BY_THE_TOKENS sharpness state i
    let factor := mix * (1 + 2 * sharpness * size ^ 2)
    |layer tokens i - layer other i| ≤ factor * gap := by
  intro layer factor
  have size_is_not_negative : 0 ≤ size := (abs_nonneg _).trans (tokens_are_small i)
  have gap_is_not_negative : 0 ≤ gap := (abs_nonneg _).trans (tokens_are_close i)
  set scores := fun k => sharpness * tokens i * tokens k with scores_name
  set other_scores := fun k => sharpness * other i * other k with other_scores_name
  have scores_are_close : ∀ j, |scores j - other_scores j| ≤ 2 * sharpness * size * gap := by
    intro j
    have split : scores j - other_scores j
        = sharpness * (tokens i * (tokens j - other j) + other j * (tokens i - other i)) := by
      simp only [scores_name, other_scores_name]; ring
    have first : |tokens i * (tokens j - other j)| ≤ size * gap := by
      rw [abs_mul]
      exact mul_le_mul (tokens_are_small i) (tokens_are_close j) (abs_nonneg _)
        size_is_not_negative
    have second : |other j * (tokens i - other i)| ≤ size * gap := by
      rw [abs_mul]
      exact mul_le_mul (others_are_small j) (tokens_are_close i) (abs_nonneg _)
        size_is_not_negative
    rw [split, abs_mul, abs_of_nonneg sharpness_is_not_negative]
    calc sharpness * |tokens i * (tokens j - other j) + other j * (tokens i - other i)|
        ≤ sharpness * (size * gap + size * gap) :=
          mul_le_mul_of_nonneg_left ((abs_add_le _ _).trans (add_le_add first second))
            sharpness_is_not_negative
      _ = 2 * sharpness * size * gap := by ring
  have weights_change := softmax_weights_change_by_at_most_the_largest_change_of_a_score
    other_scores scores scores_are_close
  simp only at weights_change
  obtain ⟨not_negative, add_to_one⟩ := softmax_weights_are_not_negative_and_add_to_one scores
  set weight := GET_SOFTMAX_WEIGHT scores with weight_name
  set other_weight := GET_SOFTMAX_WEIGHT other_scores with other_weight_name
  have split : ∑ j, weight j * tokens j - ∑ j, other_weight j * other j
      = ∑ j, weight j * (tokens j - other j) + ∑ j, (weight j - other_weight j) * other j := by
    rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun j _ => by ring
  have old_weights_part : |∑ j, weight j * (tokens j - other j)| ≤ gap := by
    calc |∑ j, weight j * (tokens j - other j)|
        ≤ ∑ j, |weight j * (tokens j - other j)| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ j, weight j * gap := Finset.sum_le_sum fun j _ => by
          rw [abs_mul, abs_of_nonneg (not_negative j)]
          exact mul_le_mul_of_nonneg_left (tokens_are_close j) (not_negative j)
      _ = gap := by rw [← Finset.sum_mul, add_to_one, one_mul]
  have new_weights_part : |∑ j, (weight j - other_weight j) * other j|
      ≤ 2 * sharpness * size * gap * size := by
    calc |∑ j, (weight j - other_weight j) * other j|
        ≤ ∑ j, |(weight j - other_weight j) * other j| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ j, |weight j - other_weight j| * size := Finset.sum_le_sum fun j _ => by
          rw [abs_mul]
          exact mul_le_mul_of_nonneg_left (others_are_small j) (abs_nonneg _)
      _ = (∑ j, |weight j - other_weight j|) * size := by rw [Finset.sum_mul]
      _ ≤ 2 * sharpness * size * gap * size :=
          mul_le_mul_of_nonneg_right weights_change size_is_not_negative
  have difference : layer tokens i - layer other i
      = mix * (∑ j, weight j * tokens j - ∑ j, other_weight j * other j) := by
    simp only [layer, ATTEND_BY_THE_TOKENS, weight_name, other_weight_name, scores_name,
      other_scores_name]
    ring
  rw [difference, abs_mul, abs_of_nonneg mix_is_not_negative, split]
  have both := (abs_add_le _ _).trans (add_le_add old_weights_part new_weights_part)
  calc mix * |∑ j, weight j * (tokens j - other j) + ∑ j, (weight j - other_weight j) * other j|
      ≤ mix * (gap + 2 * sharpness * size * gap * size) :=
        mul_le_mul_of_nonneg_left both mix_is_not_negative
    _ = factor * gap := by simp only [factor]; ring

end LoopedAttention

/-- **Past that bound the layer can spread two states.** Tokens `(-1, 1)` and
`(-2, 2)` differ by 1 at each place; with sharpness `log 2` and three quarters of
the average kept, the layer's outputs differ by more than 1. -/
theorem mixed_attention_with_token_scores_can_spread_two_states
    (input : Fin 2 → ℝ) :
    let tokens : Fin 2 → ℝ := ![-1, 1]
    let other  : Fin 2 → ℝ := ![-2, 2]
    let layer  := fun (state : Fin 2 → ℝ) (i : Fin 2) =>
      (1 - 3 / 4) * input i + 3 / 4 * ATTEND_BY_THE_TOKENS (Real.log 2) state i
    (∀ j, |tokens j - other j| = 1) ∧ 1 < |layer tokens 1 - layer other 1| := by
  intro tokens other layer
  have two : Real.exp (Real.log 2) = 2 := Real.exp_log two_pos
  have half : Real.exp (-Real.log 2) = 1 / 2 := by
    rw [Real.exp_neg, two, one_div]
  have sixteen : Real.exp (Real.log 2 * 2 * 2) = 16 := by
    rw [show Real.log 2 * 2 * 2 = Real.log 2 + Real.log 2 + Real.log 2 + Real.log 2 by ring]
    simp only [Real.exp_add, two]; norm_num
  have sixteenth : Real.exp (Real.log 2 * 2 * -2) = 1 / 16 := by
    rw [show Real.log 2 * 2 * -2 = -(Real.log 2 * 2 * 2) by ring, Real.exp_neg, sixteen, one_div]
  have before : ATTEND_BY_THE_TOKENS (Real.log 2) tokens 1 = 3 / 5 := by
    simp only [ATTEND_BY_THE_TOKENS, GET_SOFTMAX_WEIGHT, tokens, Fin.sum_univ_two,
      Matrix.cons_val_zero, Matrix.cons_val_one, mul_one, mul_neg, two, half]
    norm_num
  have after : ATTEND_BY_THE_TOKENS (Real.log 2) other 1 = 510 / 257 := by
    simp only [ATTEND_BY_THE_TOKENS, GET_SOFTMAX_WEIGHT, other, Fin.sum_univ_two,
      Matrix.cons_val_zero, Matrix.cons_val_one, sixteen, sixteenth]
    norm_num
  refine ⟨fun j => ?_, ?_⟩
  · fin_cases j <;> norm_num [tokens, other]
  · simp only [layer, before, after]
    rw [show (1 - 3 / 4) * input 1 + 3 / 4 * (3 / 5) - ((1 - 3 / 4) * input 1 + 3 / 4 * (510 / 257))
      = -(5337 / 5140) by ring, abs_neg, abs_of_pos (by norm_num)]
    norm_num

end SquigglyLine
