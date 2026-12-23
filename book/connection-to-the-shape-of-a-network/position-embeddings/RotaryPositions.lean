/-
Rotary positions with many frequencies, the gap one frequency cannot tell
apart, and rows of a learned table that training never reads. For the page
"Position embeddings".

In plain English.

* **Many pairs.** A rotary score is a sum over pairs of coordinates, each pair
  turned by its own frequency times the position. Each term depends on the
  two positions only through their gap (`rotary_score_depends_on_position_gap`),
  so the sum does too.
* **One frequency cannot tell a gap from the gap plus its period.** Moving
  the query by `2π / frequency` turns its pair through a full circle, which
  changes nothing. This is why rotary and sinusoidal schemes use many
  frequencies: each one alone repeats.
* **Rows that are never read stay where they started.** In a learned table of
  positions, the gradient of a row that the loss never reads is zero, so no
  number of gradient steps moves that row. Positions beyond the trained
  length keep their starting values, which is why a learned table does not
  carry over to longer inputs.

Theorems:
* `rotary_score_with_many_frequencies_depends_on_position_gap`
* `one_rotary_frequency_repeats_after_its_period`
* `rows_never_read_stay_where_they_started`
-/
import «connection-to-the-shape-of-a-network».«the-lift».Positions

namespace SquigglyLine

open Real

section ManyFrequencies

variable {Pairs : Type*} [Fintype Pairs]

/-- **Rotary positions with many frequencies see only the gap.** The score is
a sum over pairs of coordinates, pair `pair` turned by `frequencies pair`
times the position. Shifting both positions by the same amount does not
change it. -/
theorem rotary_score_with_many_frequencies_depends_on_position_gap
    (frequencies : Pairs → ℝ)
    (position other_position shift : ℝ)
    (query key : Pairs → PlanePoint) :
    let shifted_score := ∑ pair,
      GET_PLANE_DOT
        (ROTATE ((position + shift) * frequencies pair) (query pair))
        (ROTATE ((other_position + shift) * frequencies pair) (key pair))
    let plain_score := ∑ pair,
      GET_PLANE_DOT
        (ROTATE (position * frequencies pair) (query pair))
        (ROTATE (other_position * frequencies pair) (key pair))
    shifted_score = plain_score := by
  intro shifted_score plain_score
  exact Finset.sum_congr rfl fun pair _ =>
    rotary_score_depends_on_position_gap (frequencies pair) position
      other_position shift (query pair) (key pair)

end ManyFrequencies

/-- **One frequency repeats after its period.** Moving the query by
`2π / frequency` leaves the rotary score of one pair as it was: that pair
cannot tell a gap from the gap plus `2π / frequency`. -/
theorem one_rotary_frequency_repeats_after_its_period
    {frequency : ℝ}
    (frequency_ne_zero : frequency ≠ 0)
    (position other_position : ℝ)
    (query key : PlanePoint) :
    let period        := 2 * π / frequency
    let moved_score   :=
      GET_PLANE_DOT (ROTATE ((position + period) * frequency) query)
        (ROTATE (other_position * frequency) key)
    let plain_score   :=
      GET_PLANE_DOT (ROTATE (position * frequency) query)
        (ROTATE (other_position * frequency) key)
    moved_score = plain_score := by
  intro period moved_score plain_score
  show GET_PLANE_DOT (ROTATE ((position + 2 * π / frequency) * frequency) query)
      (ROTATE (other_position * frequency) key)
    = GET_PLANE_DOT (ROTATE (position * frequency) query)
      (ROTATE (other_position * frequency) key)
  have full_turn :
      (position + 2 * π / frequency) * frequency
        = position * frequency + 2 * π := by
    field_simp
  rw [full_turn]
  simp only [ROTATE, cos_add_two_pi, sin_add_two_pi]

section LearnedTable

variable {Positions Row : Type*} [AddCommGroup Row] [Module ℝ Row]

/-- **Rows that are never read stay where they started.** Let the gradient of
the loss be zero on every row outside `rows_read`, whatever the table. Then
after any number of gradient steps, a row outside `rows_read` is as it was at
the start. -/
theorem rows_never_read_stay_where_they_started
    (gradient : (Positions → Row) → Positions → Row)
    (rows_read : Set Positions)
    (unread_rows_get_no_gradient :
      ∀ table position, position ∉ rows_read → gradient table position = 0)
    (learning_rate : ℝ)
    (start_table : Positions → Row)
    (step_count : ℕ)
    {position : Positions}
    (position_is_never_read : position ∉ rows_read) :
    let take_step := fun table : Positions → Row =>
      fun any_position => table any_position
        - learning_rate • gradient table any_position
    let trained_table := take_step^[step_count] start_table
    trained_table position = start_table position := by
  intro take_step trained_table
  show take_step^[step_count] start_table position = start_table position
  induction step_count with
  | zero => rfl
  | succ previous_steps row_so_far =>
    rw [Function.iterate_succ_apply']
    show take_step^[previous_steps] start_table position
        - learning_rate • gradient (take_step^[previous_steps] start_table) position
      = start_table position
    rw [unread_rows_get_no_gradient _ _ position_is_never_read, smul_zero,
      sub_zero, row_so_far]

end LearnedTable

end SquigglyLine
