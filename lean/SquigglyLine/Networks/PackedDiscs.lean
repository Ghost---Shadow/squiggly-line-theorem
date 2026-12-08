/-
Rubber discs packed in a frame and pressed from the walls.

`book/notes/networks/packed-discs.md` has the plain English of every proof
here. One disc on its own is `RubberDisc.lean`. In a plate the discs touch,
and only the walls can be pushed (the author's correction, 3 Dec 2026). The
push travels from the wall through the contacts. This file says what that
leaves free, for the packing where it can be worked out by hand: discs in
straight rows and columns with smooth (frictionless) contacts.

**Recalled** physics, not proved here: a smooth contact pushes along the line
between the two centres; the average stress in a disc is the sum over its
contacts of `push × direction ⊗ direction` divided by the area (the
Love-Weber formula); and the delay of the light is in proportion to the
difference of the two principal stresses (the stress-optic law). With those,
the squeeze of a disc is the two numbers `SQUEEZE_ALONG_THE_ROWS` and
`SQUEEZE_ALONG_THE_DIAGONAL` below.

* `every_contact_in_a_pushed_row_carries_the_push`: in a straight row of
  smooth discs every contact carries the push of the wall. The force chain is
  the row.
* `disc_in_a_square_packing_is_squeezed_by_row_push_minus_column_push`: a disc
  in rows and columns is squeezed by twice (row push − column push), and its
  axis lies along the rows or along the columns, never in between.
* `disc_pushed_equally_from_six_sides_is_not_squeezed`: in a honeycomb
  packing under the same push from all six neighbours, a disc is not squeezed
  at all, whatever way the packing is turned. Even pressure shows no light.
* `square_packing_delay_is_a_row_part_minus_a_column_part`: so the delays of
  a square packing have no mixed difference: any four discs at the corners of
  a rectangle obey `d(r,c) − d(r,c') − d(r',c) + d(r',c') = 0`.
* `square_packing_cannot_show_a_checkerboard`: and so no wall pressures make
  a checkerboard of delays, even on four discs.
* `square_packing_along_the_polarizers_is_dark`: with its rows along the
  first polarizer, a square packing passes no light at all.
* `square_packing_on_the_diagonal_is_a_row_wave_times_a_column_wave`: turned
  an eighth of a turn, it passes half of `1 − (row wave) × (column wave)`.

| Name                         | Meaning                                               |
|------------------------------|-------------------------------------------------------|
| `SQUEEZE_ALONG_THE_ROWS`     | how much harder a disc is pressed along the rows than along the columns |
| `SQUEEZE_ALONG_THE_DIAGONAL` | the same, for the two diagonals                        |

How to read the notation: `direction c` is the angle of contact `c` seen from
the centre of the disc, in radians from the row direction. The doubled angle
is there because a push from the left and a push from the right squeeze the
disc the same way.
-/
import SquigglyLine.Networks.RubberDisc

namespace SquigglyLine

open Real

/-- How much harder a disc is pressed along the rows than along the columns.

    def SQUEEZE_ALONG_THE_ROWS(contacts, push, direction):
        return sum(push[c] * cos(2 * direction[c]) for c in contacts)
-/
noncomputable def SQUEEZE_ALONG_THE_ROWS {Contact : Type*}
    (contacts : Finset Contact)
    (push : Contact → ℝ)
    (direction : Contact → ℝ) : ℝ :=
  ∑ c ∈ contacts, push c * cos (2 * direction c)

/-- How much harder a disc is pressed along one diagonal than along the other.

    def SQUEEZE_ALONG_THE_DIAGONAL(contacts, push, direction):
        return sum(push[c] * sin(2 * direction[c]) for c in contacts)
-/
noncomputable def SQUEEZE_ALONG_THE_DIAGONAL {Contact : Type*}
    (contacts : Finset Contact)
    (push : Contact → ℝ)
    (direction : Contact → ℝ) : ℝ :=
  ∑ c ∈ contacts, push c * sin (2 * direction c)

/-! ## The force chain of a straight row -/

/-- **Every contact in a pushed row carries the push.** Contact `0` is the
wall. Each disc is still, so the push on its one side equals the push on its
other side. Then every contact of the row carries the push of the wall. -/
theorem every_contact_in_a_pushed_row_carries_the_push
    (push : ℕ → ℝ)
    (wall_push : ℝ)
    (number_of_discs : ℕ)
    (wall_is_first : push 0 = wall_push)
    (each_disc_is_still : ∀ disc < number_of_discs, push (disc + 1) = push disc) :
    ∀ contact ≤ number_of_discs, push contact = wall_push := by
  intro contact
  induction contact with
  | zero => intro _; exact wall_is_first
  | succ before carries =>
    intro in_row
    rw [each_disc_is_still before (by omega)]
    exact carries (by omega)

/-! ## The squeeze of one disc in a packing -/

/-- **A disc in a square packing is squeezed by row push minus column push.**
Four contacts: left and right carry the row push, below and above carry the
column push. The squeeze along the rows is twice the difference, and there is
no squeeze along a diagonal: the axis lies along the rows or the columns. -/
theorem disc_in_a_square_packing_is_squeezed_by_row_push_minus_column_push
    (row_push column_push : ℝ) :
    SQUEEZE_ALONG_THE_ROWS Finset.univ
        ![row_push, row_push, column_push, column_push]
        ![0, π, π / 2, π / 2 + π]
      = 2 * (row_push - column_push)
    ∧ SQUEEZE_ALONG_THE_DIAGONAL Finset.univ
        ![row_push, row_push, column_push, column_push]
        ![0, π, π / 2, π / 2 + π]
      = 0 := by
  have right_angle_doubled : (2 : ℝ) * (π / 2) = π := by ring
  have above_doubled : (2 : ℝ) * (π / 2 + π) = π + 2 * π := by ring
  constructor
  · simp [SQUEEZE_ALONG_THE_ROWS, Fin.sum_univ_four, right_angle_doubled, above_doubled]
    ring
  · simp [SQUEEZE_ALONG_THE_DIAGONAL, Fin.sum_univ_four, right_angle_doubled, above_doubled]

/-- Three waves a third of a turn apart add to zero (cosines). -/
theorem three_cosines_a_third_of_a_turn_apart_add_to_zero (angle : ℝ) :
    cos angle + cos (angle + 2 * π / 3) + cos (angle + 4 * π / 3) = 0 := by
  have third : (2 : ℝ) * π / 3 = π - π / 3 := by ring
  have two_thirds : (4 : ℝ) * π / 3 = π / 3 + π := by ring
  rw [cos_add, cos_add, third, two_thirds, cos_pi_sub, sin_pi_sub, cos_add_pi, sin_add_pi,
    cos_pi_div_three, sin_pi_div_three]
  ring

/-- Three waves a third of a turn apart add to zero (sines). -/
theorem three_sines_a_third_of_a_turn_apart_add_to_zero (angle : ℝ) :
    sin angle + sin (angle + 2 * π / 3) + sin (angle + 4 * π / 3) = 0 := by
  have third : (2 : ℝ) * π / 3 = π - π / 3 := by ring
  have two_thirds : (4 : ℝ) * π / 3 = π / 3 + π := by ring
  rw [sin_add, sin_add, third, two_thirds, cos_pi_sub, sin_pi_sub, cos_add_pi, sin_add_pi,
    cos_pi_div_three, sin_pi_div_three]
  ring

/-- **A disc pushed equally from six sides is not squeezed.** In a honeycomb
packing a disc has six neighbours, a sixth of a turn apart. With the same push
from all six, both squeeze numbers are zero, whichever way the packing is
turned (`first_direction`). An evenly pressed honeycomb shows no light between
crossed polarizers. -/
theorem disc_pushed_equally_from_six_sides_is_not_squeezed
    (same_push first_direction : ℝ) :
    SQUEEZE_ALONG_THE_ROWS (Finset.range 6)
        (fun _ => same_push) (fun neighbour => first_direction + neighbour * (π / 3)) = 0
    ∧ SQUEEZE_ALONG_THE_DIAGONAL (Finset.range 6)
        (fun _ => same_push) (fun neighbour => first_direction + neighbour * (π / 3)) = 0 := by
  have doubled_0 : 2 * (first_direction + ((0 : ℕ) : ℝ) * (π / 3)) = 2 * first_direction := by
    push_cast; ring
  have doubled_1 : 2 * (first_direction + ((1 : ℕ) : ℝ) * (π / 3))
      = 2 * first_direction + 2 * π / 3 := by push_cast; ring
  have doubled_2 : 2 * (first_direction + ((2 : ℕ) : ℝ) * (π / 3))
      = 2 * first_direction + 4 * π / 3 := by push_cast; ring
  have doubled_3 : 2 * (first_direction + ((3 : ℕ) : ℝ) * (π / 3))
      = 2 * first_direction + 2 * π := by push_cast; ring
  have doubled_4 : 2 * (first_direction + ((4 : ℕ) : ℝ) * (π / 3))
      = 2 * first_direction + 2 * π / 3 + 2 * π := by push_cast; ring
  have doubled_5 : 2 * (first_direction + ((5 : ℕ) : ℝ) * (π / 3))
      = 2 * first_direction + 4 * π / 3 + 2 * π := by push_cast; ring
  have cosines := three_cosines_a_third_of_a_turn_apart_add_to_zero (2 * first_direction)
  have sines := three_sines_a_third_of_a_turn_apart_add_to_zero (2 * first_direction)
  constructor
  · simp only [SQUEEZE_ALONG_THE_ROWS, Finset.sum_range_succ, Finset.sum_range_zero,
      doubled_0, doubled_1, doubled_2, doubled_3, doubled_4, doubled_5, cos_add_two_pi]
    linear_combination 2 * same_push * cosines
  · simp only [SQUEEZE_ALONG_THE_DIAGONAL, Finset.sum_range_succ, Finset.sum_range_zero,
      doubled_0, doubled_1, doubled_2, doubled_3, doubled_4, doubled_5, sin_add_two_pi]
    linear_combination 2 * same_push * sines

/-! ## What the walls of a square packing can and cannot set -/

/-- **The delays of a square packing are a row part minus a column part.**
With the delay in proportion to the squeeze (`gain`), the four discs at the
corners of any rectangle have delays whose mixed difference is zero. -/
theorem square_packing_delay_is_a_row_part_minus_a_column_part
    {Row Column : Type*}
    (gain : ℝ)
    (row_push : Row → ℝ)
    (column_push : Column → ℝ)
    (delay : Row → Column → ℝ)
    (delay_follows_the_squeeze :
      ∀ row column, delay row column = gain * (2 * (row_push row - column_push column)))
    (row other_row : Row) (column other_column : Column) :
    delay row column - delay row other_column
      - delay other_row column + delay other_row other_column = 0 := by
  simp only [delay_follows_the_squeeze]
  ring

/-- **A square packing cannot show a checkerboard.** No pushes on the walls
give four discs the delays `1, -1` over `-1, 1`. -/
theorem square_packing_cannot_show_a_checkerboard
    (gain : ℝ)
    (row_push column_push : Fin 2 → ℝ) :
    ¬ (gain * (2 * (row_push 0 - column_push 0)) = 1
      ∧ gain * (2 * (row_push 0 - column_push 1)) = -1
      ∧ gain * (2 * (row_push 1 - column_push 0)) = -1
      ∧ gain * (2 * (row_push 1 - column_push 1)) = 1) := by
  rintro ⟨top_left, top_right, bottom_left, bottom_right⟩
  linarith

/-! ## What the light sees of a square packing -/

/-- **A square packing along the polarizers is dark.** Every disc of a square
packing is squeezed along the rows or along the columns. If the rows lie
along the first polarizer, no light passes the second one, whatever the walls
do. -/
theorem square_packing_along_the_polarizers_is_dark
    (axis_angle : ℝ)
    (delay : ℝ)
    (axis_is_along_rows_or_columns : axis_angle = 0 ∨ axis_angle = π / 2) :
    let passed_light := (PASS_THROUGH_WAVE_PLATE axis_angle delay ((1, 0) : ComplexLight)).2
    Complex.normSq passed_light = 0 := by
  unfold_named_pieces
  rw [disc_between_crossed_polarizers]
  rcases axis_is_along_rows_or_columns with along_rows | along_columns
  · simp [along_rows]
  · have doubled : 2 * (π / 2) = π := by ring
    simp [along_columns, doubled]

/-- **A square packing on the diagonal is one row wave times one column
wave.** Turn the packing an eighth of a turn against the polarizers. Then the
light that passes disc `(row, column)` is half of
`1 − exp(row_delay · i) × exp(−column_delay · i)`: the plate is a clear copy
of the light minus a mask that is a product of one wave down the rows and one
wave along the columns. -/
theorem square_packing_on_the_diagonal_is_a_row_wave_times_a_column_wave
    (row_delay column_delay : ℝ) :
    let passed_light :=
      (PASS_THROUGH_WAVE_PLATE (π / 4) (row_delay - column_delay) ((1, 0) : ComplexLight)).2
    passed_light = (1 / 2 : ℂ) *
      (1 - Complex.exp (row_delay * Complex.I) * Complex.exp (-(column_delay * Complex.I))) := by
  unfold_named_pieces
  rw [disc_on_horizontal_light, ← Complex.exp_add]
  have doubled : 2 * (π / 4) = π / 2 := by ring
  rw [doubled, sin_pi_div_two]
  push_cast
  ring_nf

end SquigglyLine
