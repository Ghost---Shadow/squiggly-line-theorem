/-
Hard choices: the straight-through trick, a cold softmax, and Hopfield recall.

* **Straight-through.** A hard step, such as rounding, has slope zero where
  it is not jumping, so no gradient comes back through it. The trick
  `(hard - soft).detach() + soft` has the value of the hard step and the
  slope of the gentle stand-in.
* **A cold softmax picks.** At temperature `temperature` the share of the top
  score is within `(choice_count - 1) * exp (-gap / temperature)` of one,
  where `gap` is its lead over the rest. This is the gentle stand-in of
  Gumbel-softmax, and it tends to the pick itself as the temperature falls.
* **Hopfield recall.** The update of a modern Hopfield network is an
  attention head over the stored patterns. For patterns and a query of
  length one it is the ideal denoiser of `Averaging.lean`.

Definitions: `APPLY_STRAIGHT_THROUGH`.

Theorems:
* `hard_step_sends_no_gradient_back`        a hard step has slope zero away from its
                                  jump;
* `straight_through_forward_is_the_hard_step`          forward, the trick is the hard step;
* `straight_through_backward_has_the_stand_in_slope`    backward, it has the slope of the stand-in;
* `cold_softmax_picks_the_top_score`        a cold softmax gives the top score nearly
                                  all the share;
* `hopfield_recall_equals_ideal_denoiser`          Hopfield recall is the ideal denoiser.
* `hopfield_recall_equals_ideal_denoiser_for_any_state`  the same for a
                                  state of any length and patterns of one
                                  common length.
-/
import «connection-to-similarity-and-counting».neighbours.Neighbours

namespace SquigglyLine

open Real

/-- **A hard step sends no gradient back.** Away from its jump, the step
function has slope zero. -/
theorem hard_step_sends_no_gradient_back
    {point : ℝ}
    (point_pos : 0 < point) :
    let step : RealFunction := fun input => if 0 ≤ input then 1 else 0  -- jumps from 0 to 1 at the origin
    let slope : ℝ := 0
    HasDerivAt step slope point := by
  unfold_named_pieces
  -- Right of the jump the step is the constant 1.
  have step_is_one_nearby :
      (fun input : ℝ => if 0 ≤ input then (1 : ℝ) else 0)
        =ᶠ[nhds point] fun _ => 1 := by
    filter_upwards [eventually_gt_nhds point_pos] with input input_pos
    simp [input_pos.le]
  exact (hasDerivAt_const point (1 : ℝ)).congr_of_eventuallyEq
    step_is_one_nearby

/-- The straight-through trick at the point `anchor`: the hard value there,
with the gentle stand-in carrying the dependence on the input.
Python: `(hard(anchor) - soft(anchor)).detach() + soft(input)`. -/
def APPLY_STRAIGHT_THROUGH
    (hard soft : RealFunction)
    (anchor : ℝ) : RealFunction :=
  fun input => hard anchor - soft anchor + soft input

/-- **Forward, it is the hard step.** -/
theorem straight_through_forward_is_the_hard_step
    (hard soft : RealFunction)
    (anchor : ℝ) :
    let forward    := APPLY_STRAIGHT_THROUGH hard soft anchor anchor
    let hard_value := hard anchor
    forward = hard_value := by
  unfold_named_pieces
  simp [APPLY_STRAIGHT_THROUGH]

/-- **Backward, it has the slope of the stand-in.** -/
theorem straight_through_backward_has_the_stand_in_slope
    (hard : RealFunction)
    {soft : RealFunction}
    {slope anchor : ℝ}
    (soft_has_slope : HasDerivAt soft slope anchor) :
    let through := APPLY_STRAIGHT_THROUGH hard soft anchor
    HasDerivAt through slope anchor := by
  unfold_named_pieces
  exact soft_has_slope.const_add (hard anchor - soft anchor)

variable {Choices : Type*} [Fintype Choices]

/-- What one share of a softmax misses of the whole is what the others
hold. -/
theorem what_one_share_misses_is_what_the_others_hold
    [DecidableEq Choices] [Nonempty Choices]
    (scores : Choices → ℝ)
    (top : Choices) :
    let top_miss     := 1 - APPLY_SOFTMAX scores top
    let others_share :=
      ∑ j ∈ Finset.univ.erase top, APPLY_SOFTMAX scores j
    top_miss = others_share := by
  unfold_named_pieces
  have shares_sum_to_one : ∑ j, APPLY_SOFTMAX scores j = 1 :=
    softmax_shares_add_to_one _
  rw [← shares_sum_to_one, ← Finset.add_sum_erase _ _ (Finset.mem_univ top)]
  ring

/-- A score that is `gap` behind the top score has a share of at most
`exp (-gap / temperature)`. -/
theorem a_score_far_behind_the_top_has_a_small_share
    (scores : Choices → ℝ)
    {top behind : Choices}
    {gap temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (behind_by_gap : scores behind + gap ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let share       := APPLY_SOFTMAX cold_scores behind
    let share_bound := exp (-gap / temperature)
    share ≤ share_bound := by
  unfold_named_pieces
  -- The sum of all the exponentials is at least the one of the top score.
  have top_exp_le_total :
      exp (scores top / temperature)
        ≤ ∑ k, exp (scores k / temperature) :=
    Finset.single_le_sum (f := fun k => exp (scores k / temperature))
      (fun k _ => (exp_pos _).le) (Finset.mem_univ top)
  calc APPLY_SOFTMAX (fun j => scores j / temperature) behind
      = exp (scores behind / temperature)
          / ∑ k, exp (scores k / temperature) := rfl
    _ ≤ exp (scores behind / temperature) / exp (scores top / temperature) :=
        div_le_div_of_nonneg_left (exp_pos _).le (exp_pos _)
          top_exp_le_total
    _ = exp (scores behind / temperature - scores top / temperature) := by
        rw [exp_sub]
    _ ≤ exp (-gap / temperature) := by
        refine exp_le_exp.mpr ?_
        rw [← sub_div]
        exact div_le_div_of_nonneg_right
          (by linarith) temperature_pos.le

/-- **A cold softmax picks the top score.** If score `top` leads every other
by at least `gap`, then at temperature `temperature` its share is within
`(choice_count - 1) * exp (-gap / temperature)` of one. -/
theorem cold_softmax_picks_the_top_score
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_miss    := 1 - APPLY_SOFTMAX cold_scores top
    let bound       :=
      (Fintype.card Choices - 1) * exp (-gap / temperature)  -- each of the other choices has share at most exp (-gap / temperature)
    top_miss ≤ bound := by
  unfold_named_pieces
  -- What the top score misses is what the others hold.
  have miss_is_others_share :
      1 - APPLY_SOFTMAX (fun j => scores j / temperature) top
        = ∑ j ∈ Finset.univ.erase top,
            APPLY_SOFTMAX (fun j => scores j / temperature) j :=
    what_one_share_misses_is_what_the_others_hold _ top
  have other_share_le :
      ∀ j ∈ Finset.univ.erase top,
        APPLY_SOFTMAX (fun j => scores j / temperature) j
          ≤ exp (-gap / temperature) :=
    fun j j_in_erase =>
      a_score_far_behind_the_top_has_a_small_share scores temperature_pos
        (top_leads j (Finset.ne_of_mem_erase j_in_erase))
  have others_count :
      ((Finset.univ.erase top).card : ℝ) = Fintype.card Choices - 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ top), Finset.card_univ,
      Nat.cast_sub Fintype.card_pos]
    simp
  calc 1 - APPLY_SOFTMAX (fun j => scores j / temperature) top
      = ∑ j ∈ Finset.univ.erase top,
          APPLY_SOFTMAX (fun j => scores j / temperature) j :=
        miss_is_others_share
    _ ≤ ∑ _j ∈ Finset.univ.erase top, exp (-gap / temperature) :=
        Finset.sum_le_sum other_share_le
    _ = (Fintype.card Choices - 1) * exp (-gap / temperature) := by
        rw [Finset.sum_const, nsmul_eq_mul, others_count]

variable {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
  [Nonempty Choices]

omit [Nonempty Choices] in
/-- If overlap scores and squared-distance scores give the same shares, the
recall is the ideal denoiser: both then average the stored patterns with the
same weights. -/
theorem recall_is_the_ideal_denoiser_when_the_shares_are_the_same
    {query : Space}
    {keys : Choices → Space}
    {temperature : ℝ}
    (temperature_nonneg : 0 ≤ temperature)
    (same_shares :
      APPLY_SOFTMAX (fun i => inner ℝ query (keys i) / temperature)
        = APPLY_SOFTMAX
            fun i => -‖query - keys i‖ ^ 2 / (2 * temperature)) :
    let recollected :=
      ATTEND (fun i => inner ℝ query (keys i) / temperature) keys
    let denoised := DENOISE_IDEALLY (√temperature) keys query
    recollected = denoised := by
  unfold_named_pieces
  rw [DENOISE_IDEALLY, ATTEND, ATTEND, Real.sq_sqrt temperature_nonneg,
    same_shares]

omit [Nonempty Choices] in
/-- **Hopfield recall is the ideal denoiser.** A modern Hopfield network
updates its state to an attention-weighted average of the stored patterns,
scored by overlap with the state. For patterns and a state of length one, that
is the ideal denoiser at noise level `√temperature`. -/
theorem hopfield_recall_equals_ideal_denoiser
    {query : Space}
    {keys : Choices → Space}
    (query_is_unit : ‖query‖ = 1)
    (keys_are_unit : ∀ i, ‖keys i‖ = 1)
    {temperature : ℝ}
    (temperature_nonneg : 0 ≤ temperature) :
    let recollected :=
      ATTEND (fun i => inner ℝ query (keys i) / temperature) keys
    let denoised := DENOISE_IDEALLY (√temperature) keys query
    recollected = denoised := by
  unfold_named_pieces
  -- Cosine scores and squared-distance scores give the same shares.
  have same_shares :
      APPLY_SOFTMAX (fun i => inner ℝ query (keys i) / temperature)
        = APPLY_SOFTMAX
            fun i => -‖query - keys i‖ ^ 2 / (2 * temperature) :=
    softmax_of_cosine_equals_softmax_of_distance_for_unit_vectors query_is_unit keys_are_unit
      temperature
  exact recall_is_the_ideal_denoiser_when_the_shares_are_the_same
    temperature_nonneg same_shares

omit [Nonempty Choices] in
/-- **Hopfield recall is the ideal denoiser, for a state of any length.**
The state does not need length one. It is enough that the stored patterns
all have the same length, whatever it is. (The notebook of the chapter “Hard choices and temperature” found
that the equality still held for a state of length 1.5. This is why.) -/
theorem hopfield_recall_equals_ideal_denoiser_for_any_state
    {query : Space}
    {keys : Choices → Space}
    {key_length : ℝ}
    (keys_have_same_length : ∀ i, ‖keys i‖ = key_length)
    {temperature : ℝ}
    (temperature_nonneg : 0 ≤ temperature) :
    let recollected :=
      ATTEND (fun i => inner ℝ query (keys i) / temperature) keys
    let denoised := DENOISE_IDEALLY (√temperature) keys query
    recollected = denoised := by
  unfold_named_pieces
  -- Overlap scores and squared-distance scores give the same shares.
  have same_shares :
      APPLY_SOFTMAX (fun i => inner ℝ query (keys i) / temperature)
        = APPLY_SOFTMAX
            fun i => -‖query - keys i‖ ^ 2 / (2 * temperature) :=
    softmax_of_overlap_equals_softmax_of_distance keys_have_same_length
      temperature
  exact recall_is_the_ideal_denoiser_when_the_shares_are_the_same
    temperature_nonneg same_shares

end SquigglyLine
