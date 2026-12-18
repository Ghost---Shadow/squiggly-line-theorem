/-
Thinning the keys of a continuous score.

The score of an attention head with sinusoidal positions is a continuous
surface over the query position and the key position
(`EggCartonTransformer.lean`). So the keys need not sit at every whole
number: they can be moved to fewer kept positions, and the keys that land on
one kept position merged into one. This file says what that costs.

* `nearby_scores_give_nearby_shares`: scores within `error` give softmax
  shares within a factor `exp (2 * error)`.
* `nearby_scores_move_the_average_by_at_most`: so the head's output moves by
  at most `(exp (2 * error) - 1)` times the range of the values.
* `moving_the_keys_moves_the_output_by_at_most`: moving every key by at most
  `spacing` moves the output by at most
  `(exp (2 * slope_limit * spacing) - 1)` times the range.
* `keys_at_one_position_merge_into_one`: keys with one score are one key with
  `log count` added to its score and their mean value. This step is exact.

The plain English is in `book/connection-to-transformers/thinned-keys/README.md`.
-/
import «connection-to-egg-cartons».«the-egg-carton».EggCartonTransformer
import «fundamentals-attention».attention.Attention

namespace SquigglyLine

open Real
open scoped NNReal

section NearbyScores

variable {Tokens : Type*} [Fintype Tokens] [Nonempty Tokens]

/-- **Nearby scores, nearby shares.** If every score moves by at most
`error`, every softmax share changes by at most a factor `exp (2 * error)`,
up or down. -/
theorem nearby_scores_give_nearby_shares
    (scores other_scores : Tokens → ℝ)
    {error : ℝ}
    (scores_are_near : ∀ token, |scores token - other_scores token| ≤ error)
    (token : Tokens) :
    let share       := APPLY_SOFTMAX scores token
    let other_share := APPLY_SOFTMAX other_scores token
    other_share ≤ exp (2 * error) * share
      ∧ share ≤ exp (2 * error) * other_share := by
  intro share other_share
  have total_pos : 0 < ∑ j, exp (scores j) :=
    Finset.sum_pos (fun j _ => exp_pos _) Finset.univ_nonempty
  have other_total_pos : 0 < ∑ j, exp (other_scores j) :=
    Finset.sum_pos (fun j _ => exp_pos _) Finset.univ_nonempty
  have weight_le : ∀ j, exp (other_scores j) ≤ exp error * exp (scores j) := by
    intro j
    rw [← exp_add]
    apply exp_le_exp.mpr
    have := (abs_le.mp (scores_are_near j)).1
    linarith
  have other_weight_le :
      ∀ j, exp (scores j) ≤ exp error * exp (other_scores j) := by
    intro j
    rw [← exp_add]
    apply exp_le_exp.mpr
    have := (abs_le.mp (scores_are_near j)).2
    linarith
  have total_le :
      ∑ j, exp (other_scores j) ≤ exp error * ∑ j, exp (scores j) := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum (fun j _ => weight_le j)
  have other_total_le :
      ∑ j, exp (scores j) ≤ exp error * ∑ j, exp (other_scores j) := by
    rw [Finset.mul_sum]
    exact Finset.sum_le_sum (fun j _ => other_weight_le j)
  have two_errors : exp (2 * error) = exp error * exp error := by
    rw [← exp_add]
    ring_nf
  constructor
  · show exp (other_scores token) / ∑ j, exp (other_scores j)
      ≤ exp (2 * error) * (exp (scores token) / ∑ j, exp (scores j))
    rw [div_le_iff₀ other_total_pos, two_errors]
    calc exp (other_scores token)
        ≤ exp error * exp (scores token) := weight_le token
      _ = exp error * (exp (scores token) / ∑ j, exp (scores j))
            * ∑ j, exp (scores j) := by
          field_simp
      _ ≤ exp error * (exp (scores token) / ∑ j, exp (scores j))
            * (exp error * ∑ j, exp (other_scores j)) := by
          apply mul_le_mul_of_nonneg_left other_total_le
          positivity
      _ = exp error * exp error
            * (exp (scores token) / ∑ j, exp (scores j))
            * ∑ j, exp (other_scores j) := by ring
  · show exp (scores token) / ∑ j, exp (scores j)
      ≤ exp (2 * error) * (exp (other_scores token) / ∑ j, exp (other_scores j))
    rw [div_le_iff₀ total_pos, two_errors]
    calc exp (scores token)
        ≤ exp error * exp (other_scores token) := other_weight_le token
      _ = exp error
            * (exp (other_scores token) / ∑ j, exp (other_scores j))
            * ∑ j, exp (other_scores j) := by
          field_simp
      _ ≤ exp error
            * (exp (other_scores token) / ∑ j, exp (other_scores j))
            * (exp error * ∑ j, exp (scores j)) := by
          apply mul_le_mul_of_nonneg_left total_le
          positivity
      _ = exp error * exp error
            * (exp (other_scores token) / ∑ j, exp (other_scores j))
            * ∑ j, exp (scores j) := by ring

/-- **Nearby scores move the output a little.** If every score moves by at
most `error` and the values lie in `[lower_bound, upper_bound]`, the head's
output (the softmax average of the values) moves by at most
`(exp (2 * error) - 1)` times the range of the values. -/
theorem nearby_scores_move_the_average_by_at_most
    (scores other_scores : Tokens → ℝ)
    (values : Tokens → ℝ)
    {error lower_bound upper_bound : ℝ}
    (error_nonneg : 0 ≤ error)
    (scores_are_near : ∀ token, |scores token - other_scores token| ≤ error)
    (values_above_lower : ∀ token, lower_bound ≤ values token)
    (values_below_upper : ∀ token, values token ≤ upper_bound) :
    let output       := ∑ token, APPLY_SOFTMAX scores token * values token
    let other_output :=
      ∑ token, APPLY_SOFTMAX other_scores token * values token
    let value_range  := upper_bound - lower_bound
    |output - other_output| ≤ (exp (2 * error) - 1) * value_range := by
  intro output other_output value_range
  have share_nonneg : ∀ token, 0 ≤ APPLY_SOFTMAX scores token := by
    intro token
    unfold APPLY_SOFTMAX
    positivity
  have other_share_nonneg : ∀ token, 0 ≤ APPLY_SOFTMAX other_scores token := by
    intro token
    unfold APPLY_SOFTMAX
    positivity
  have factor_ge_one : 1 ≤ exp (2 * error) := by
    rw [← exp_zero]
    exact exp_le_exp.mpr (by linarith)
  -- Each share moves by at most `(exp (2 * error) - 1)` times itself.
  have share_moves_little : ∀ token,
      |APPLY_SOFTMAX scores token - APPLY_SOFTMAX other_scores token|
        ≤ (exp (2 * error) - 1) * APPLY_SOFTMAX scores token := by
    intro token
    obtain ⟨other_le, share_le⟩ :=
      nearby_scores_give_nearby_shares scores other_scores scores_are_near
        token
    have share_nonneg' := share_nonneg token
    have other_nonneg' := other_share_nonneg token
    rw [abs_le]
    constructor
    · linarith
    · -- `other ≥ share / factor ≥ (2 - factor) * share`, as `(factor - 1)² ≥ 0`.
      have factor_pos := exp_pos (2 * error)
      have squared :
          (2 - exp (2 * error)) * exp (2 * error) * APPLY_SOFTMAX scores token
            ≤ APPLY_SOFTMAX scores token := by
        nlinarith [mul_nonneg share_nonneg' (sq_nonneg (exp (2 * error) - 1))]
      have scaled :
          exp (2 * error) * ((2 - exp (2 * error)) * APPLY_SOFTMAX scores token)
            ≤ exp (2 * error) * APPLY_SOFTMAX other_scores token := by
        nlinarith
      have := le_of_mul_le_mul_left scaled factor_pos
      linarith
  have shares_sum : ∑ token, APPLY_SOFTMAX scores token = 1 :=
    softmax_shares_add_to_one scores
  have other_shares_sum : ∑ token, APPLY_SOFTMAX other_scores token = 1 :=
    softmax_shares_add_to_one other_scores
  have difference_from_the_lower_bound :
      output - other_output
        = ∑ token,
            (APPLY_SOFTMAX scores token - APPLY_SOFTMAX other_scores token)
              * (values token - lower_bound) := by
    simp only [output, other_output, sub_mul, mul_sub, Finset.sum_sub_distrib,
      ← Finset.sum_mul, shares_sum, other_shares_sum]
    ring
  rw [difference_from_the_lower_bound]
  calc |∑ token,
          (APPLY_SOFTMAX scores token - APPLY_SOFTMAX other_scores token)
            * (values token - lower_bound)|
      ≤ ∑ token,
          |(APPLY_SOFTMAX scores token - APPLY_SOFTMAX other_scores token)
            * (values token - lower_bound)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ token,
          (exp (2 * error) - 1) * APPLY_SOFTMAX scores token * value_range := by
        apply Finset.sum_le_sum
        intro token _
        rw [abs_mul]
        have value_gap_nonneg : 0 ≤ values token - lower_bound := by
          linarith [values_above_lower token]
        have value_gap_le : values token - lower_bound ≤ value_range := by
          show values token - lower_bound ≤ upper_bound - lower_bound
          linarith [values_below_upper token]
        rw [abs_of_nonneg value_gap_nonneg]
        exact mul_le_mul (share_moves_little token) value_gap_le
          value_gap_nonneg
          (mul_nonneg (by linarith) (share_nonneg token))
    _ = (exp (2 * error) - 1) * value_range := by
        rw [← Finset.sum_mul, ← Finset.mul_sum, shares_sum]
        ring

/-- **Moving the keys.** A score surface with slope limit `slope_limit`. Move
every key by at most `spacing` (to the nearest kept position, say) and leave
the query where it is. The head's output moves by at most
`(exp (2 * slope_limit * spacing) - 1)` times the range of the values. -/
theorem moving_the_keys_moves_the_output_by_at_most
    (score : Model SurfaceInput)
    {slope_limit : ℝ≥0}
    (score_has_slope_limit : LipschitzWith slope_limit score)
    (query_position : ℝ)
    (key_position moved_position : Tokens → ℝ)
    (values : Tokens → ℝ)
    {spacing lower_bound upper_bound : ℝ}
    (keys_move_little : ∀ token,
      |key_position token - moved_position token| ≤ spacing)
    (values_above_lower : ∀ token, lower_bound ≤ values token)
    (values_below_upper : ∀ token, values token ≤ upper_bound) :
    let scores : Tokens → ℝ := fun token =>
      score (query_position, key_position token)
    let moved_scores : Tokens → ℝ := fun token =>
      score (query_position, moved_position token)
    let output       := ∑ token, APPLY_SOFTMAX scores token * values token
    let moved_output :=
      ∑ token, APPLY_SOFTMAX moved_scores token * values token
    let value_range  := upper_bound - lower_bound
    |output - moved_output|
      ≤ (exp (2 * (slope_limit * spacing)) - 1) * value_range := by
  intro scores moved_scores output moved_output value_range
  have spacing_nonneg : 0 ≤ spacing :=
    (abs_nonneg _).trans (keys_move_little (Classical.arbitrary Tokens))
  have scores_are_near : ∀ token,
      |scores token - moved_scores token| ≤ slope_limit * spacing := by
    intro token
    have moved_by :
        dist (query_position, key_position token)
            (query_position, moved_position token)
          ≤ spacing := by
      rw [Prod.dist_eq, dist_self, Real.dist_eq]
      exact max_le spacing_nonneg (keys_move_little token)
    calc |scores token - moved_scores token|
        = dist (score (query_position, key_position token))
            (score (query_position, moved_position token)) :=
          (Real.dist_eq _ _).symm
      _ ≤ slope_limit * dist (query_position, key_position token)
            (query_position, moved_position token) :=
          score_has_slope_limit.dist_le_mul _ _
      _ ≤ slope_limit * spacing :=
          mul_le_mul_of_nonneg_left moved_by slope_limit.coe_nonneg
  exact nearby_scores_move_the_average_by_at_most scores moved_scores values
    (mul_nonneg slope_limit.coe_nonneg spacing_nonneg) scores_are_near
    values_above_lower values_below_upper

end NearbyScores

section Merging

variable {Tokens Buckets : Type*} [Fintype Tokens] [Fintype Buckets]
  [DecidableEq Buckets]

/-- **Keys at one position merge into one.** Sort the keys into buckets, and
let every key of a bucket have the bucket's score (as keys moved to one kept
position do, when the score reads positions only). Then the head's output is
the same as that of one key for each bucket, with `log count` added to its
score and the mean of the bucket's values as its value. Nothing is lost in
this step. -/
theorem keys_at_one_position_merge_into_one
    (bucket_of : Tokens → Buckets)
    (bucket_score : Buckets → ℝ)
    (values : Tokens → ℝ)
    (every_bucket_has_a_key : ∀ bucket,
      0 < (Finset.univ.filter (fun token => bucket_of token = bucket)).card) :
    let count : Buckets → ℝ := fun bucket =>
      (Finset.univ.filter (fun token => bucket_of token = bucket)).card
    let mean_value : Buckets → ℝ := fun bucket =>
      (∑ token ∈ Finset.univ.filter (fun token => bucket_of token = bucket),
        values token) / count bucket
    let key_scores : Tokens → ℝ := fun token => bucket_score (bucket_of token)
    let merged_scores : Buckets → ℝ := fun bucket =>
      bucket_score bucket + log (count bucket)
    ∑ token, APPLY_SOFTMAX key_scores token * values token
      = ∑ bucket, APPLY_SOFTMAX merged_scores bucket * mean_value bucket := by
  intro count mean_value key_scores merged_scores
  have count_pos : ∀ bucket, 0 < count bucket := by
    intro bucket
    show (0 : ℝ)
      < ((Finset.univ.filter (fun token => bucket_of token = bucket)).card : ℝ)
    exact_mod_cast every_bucket_has_a_key bucket
  have merged_weight : ∀ bucket,
      exp (merged_scores bucket) = count bucket * exp (bucket_score bucket) := by
    intro bucket
    show exp (bucket_score bucket + log (count bucket)) = _
    rw [exp_add, exp_log (count_pos bucket)]
    ring
  have same_total :
      ∑ token, exp (key_scores token) = ∑ bucket, exp (merged_scores bucket) := by
    rw [← Finset.sum_fiberwise Finset.univ bucket_of]
    apply Finset.sum_congr rfl
    intro bucket _
    rw [merged_weight bucket]
    rw [Finset.sum_congr rfl (fun token token_in => by
      rw [show key_scores token = bucket_score bucket from by
        show bucket_score (bucket_of token) = _
        rw [(Finset.mem_filter.mp token_in).2]])]
    rw [Finset.sum_const, nsmul_eq_mul]
  have same_weighted_sum :
      ∑ token, exp (key_scores token) * values token
        = ∑ bucket, exp (merged_scores bucket) * mean_value bucket := by
    rw [← Finset.sum_fiberwise Finset.univ bucket_of]
    apply Finset.sum_congr rfl
    intro bucket _
    rw [merged_weight bucket]
    rw [Finset.sum_congr rfl (fun token token_in => by
      rw [show key_scores token = bucket_score bucket from by
        show bucket_score (bucket_of token) = _
        rw [(Finset.mem_filter.mp token_in).2]])]
    rw [← Finset.mul_sum]
    show _ = count bucket * exp (bucket_score bucket)
      * ((∑ token ∈ Finset.univ.filter (fun token => bucket_of token = bucket),
          values token) / count bucket)
    field_simp [(count_pos bucket).ne']
  simp only [APPLY_SOFTMAX, div_mul_eq_mul_div, ← Finset.sum_div]
  rw [same_total, same_weighted_sum]

end Merging

end SquigglyLine
