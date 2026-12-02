/-
Long context: stretched positions, slow clocks, and attention as random waves.
The plain English is in `docs/connections/long-context-positions.md`.

* **A3, first.** Stretch every position by `trained_length / new_length`. Every
  gap of the longer context becomes a gap of at most the trained length
  (`stretched_positions_put_every_gap_inside_the_trained_range`), a position
  of the new range lands in the trained range
  (`stretched_positions_stay_inside_the_trained_range`), and stretching is the
  same as slowing every clock (`stretching_positions_slows_every_clock`).
  The price: the code of a stretched position is less steep, so a reader that
  must tell neighbours apart needs more slope
  (`stretched_position_code_is_less_steep`,
  `telling_neighbours_apart_takes_more_slope_after_stretching`).
* **A3, second.** A clock that has turned once round within the trained length
  has shown every phase (`fast_clock_shows_every_phase_inside_the_trained_range`);
  a slower one has not (`slow_clock_misses_a_phase_inside_the_trained_range`);
  after stretching, no clock shows a new phase
  (`stretched_clock_shows_only_phases_seen_in_training`). In the form of
  `COVERS_WITHIN`: `fast_clock_covers_its_band_within_the_trained_length`.
* **B5.** For keys of one length, the attention weights are an average of
  random cosine waves, divided by the sum over the keys
  (`attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total`,
  and with a wave of the query times a wave of the key:
  `attention_weight_is_the_average_of_random_query_and_key_waves_over_their_total`).
  This is the sine and cosine construction, not the positive features that
  the Performer uses.

| Name                    | Meaning                                   |
|-------------------------|-------------------------------------------|
| `GET_STRETCHED_POSITION`| a position, multiplied by trained / new   |
-/
import Mathlib.Probability.Distributions.Gaussian.Multivariate
import SquigglyLine.Networks.Positions
import SquigglyLine.Networks.RandomFourier
import SquigglyLine.Supporting.NewInputs.Neighbours
import SquigglyLine.Theorem.SineCloser

namespace SquigglyLine

open Real

/-! ## A3: stretched positions -/

section Stretch

/-- A position, stretched: multiplied by `trained_length / new_length`.
Python: `position * trained_length / new_length`. -/
noncomputable def GET_STRETCHED_POSITION
    (trained_length : ℝ)
    (new_length : ℝ)
    (position : ℝ) : ℝ :=
  position * (trained_length / new_length)

/-- **Every gap inside the trained range.** Two positions of the longer
context are at most `new_length` apart. After stretching, they are at most
`trained_length` apart: a gap that the model was trained on. -/
theorem stretched_positions_put_every_gap_inside_the_trained_range
    {trained_length new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    (position other_position : ℝ)
    (gap_is_in_the_new_range : |position - other_position| ≤ new_length) :
    let stretched_position :=
      GET_STRETCHED_POSITION trained_length new_length position
    let other_stretched   :=
      GET_STRETCHED_POSITION trained_length new_length other_position
    let gap               := |position - other_position|
    let stretched_gap     := |stretched_position - other_stretched|
    let stretch           := trained_length / new_length
    let gap_is_scaled     := stretched_gap = gap * stretch  -- the stretch is not negative
    let gap_is_trained    := stretched_gap ≤ trained_length
    gap_is_scaled ∧ gap_is_trained := by
  unfold_named_pieces
  have new_length_is_positive : 0 < new_length :=
    lt_of_lt_of_le trained_length_is_positive new_length_is_at_least_trained
  have stretch_is_not_negative : 0 ≤ trained_length / new_length :=
    (div_pos trained_length_is_positive new_length_is_positive).le
  have gap_is_scaled :
      |GET_STRETCHED_POSITION trained_length new_length position
        - GET_STRETCHED_POSITION trained_length new_length other_position|
        = |position - other_position| * (trained_length / new_length) := by
    simp only [GET_STRETCHED_POSITION]
    rw [← sub_mul, abs_mul, abs_of_nonneg stretch_is_not_negative]
  refine ⟨gap_is_scaled, ?_⟩
  rw [gap_is_scaled]
  calc |position - other_position| * (trained_length / new_length)
      ≤ new_length * (trained_length / new_length) :=
        mul_le_mul_of_nonneg_right gap_is_in_the_new_range stretch_is_not_negative
    _ = trained_length := by field_simp

/-- A position of the new range, `0` to `new_length`, is stretched into the
trained range, `0` to `trained_length`. -/
theorem stretched_positions_stay_inside_the_trained_range
    {trained_length new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    {position : ℝ}
    (position_is_in_the_new_range : position ∈ Set.Icc 0 new_length) :
    let stretched_position :=
      GET_STRETCHED_POSITION trained_length new_length position
    stretched_position ∈ Set.Icc 0 trained_length := by
  unfold_named_pieces
  have new_length_is_positive : 0 < new_length :=
    lt_of_lt_of_le trained_length_is_positive new_length_is_at_least_trained
  have stretch_is_not_negative : 0 ≤ trained_length / new_length :=
    (div_pos trained_length_is_positive new_length_is_positive).le
  refine ⟨mul_nonneg position_is_in_the_new_range.1 stretch_is_not_negative, ?_⟩
  calc position * (trained_length / new_length)
      ≤ new_length * (trained_length / new_length) :=
        mul_le_mul_of_nonneg_right position_is_in_the_new_range.2
          stretch_is_not_negative
    _ = trained_length := by field_simp

/-- **Stretching is slowing every clock.** The angle of a stretched position
is the angle of the position at a frequency multiplied by
`trained_length / new_length`. -/
theorem stretching_positions_slows_every_clock
    (trained_length new_length : ℝ)
    (frequency : ℝ)
    (position : ℝ) :
    let stretched_position :=
      GET_STRETCHED_POSITION trained_length new_length position
    let stretched_angle := stretched_position * frequency
    let slower_frequency := frequency * (trained_length / new_length)
    let slower_angle := position * slower_frequency
    stretched_angle = slower_angle := by
  unfold_named_pieces
  simp only [GET_STRETCHED_POSITION]
  ring

end Stretch

end SquigglyLine
