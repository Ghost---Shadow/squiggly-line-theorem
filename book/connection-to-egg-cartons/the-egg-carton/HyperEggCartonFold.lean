/-
A folding construction fills the cube.

The hyper egg carton is a sum of sines in `d` inputs. This file asks the same
of folds: put the tent layers of the folds chapter on every input. One tent
network on one input already passes within `1 / 2 ^ layer_count` of every
target (`tent_layers_fit_any_target_after_a_small_warp`). The inputs are
folded independently, so each one is moved on its own, and the largest move of
a coordinate is still `1 / 2 ^ layer_count`, whatever the number of inputs.

Two statements follow. With one output per input, every point of the cube can
be moved by at most `1 / 2 ^ layer_count` per coordinate to a place that is
sent to any chosen point of the cube. With one output, the product of the
folded waves (an egg carton with triangle waves for sines) takes every value
from `-1` to `1` within that reach of every point: move every other coordinate
to a crest, where its factor is one, and the first to where its factor is the
label.

The distance is the largest difference of a coordinate. The Euclidean distance
is at most `√d` times as large.

The plain English is in `book/connection-to-egg-cartons/hyper-egg-carton-reach/README.md`.

Definitions:

| Name                         | Meaning                                      |
|------------------------------|----------------------------------------------|
| `FOLD_EVERY_COORDINATE`      | the tent layers on every input, one output each |
| `EVALUATE_FOLDED_EGG_CARTON` | the product over the inputs of the folded waves |

Theorems:
`folding_every_coordinate_fills_the_cube_within_one_over_two_to_the_layers`,
`the_folded_egg_carton_takes_every_value_within_one_over_two_to_the_layers_of_every_point`.
-/
import «connection-to-the-wind-tunnel».folds.TentWave

namespace SquigglyLine

variable {Axis : Type*}

/-- The tent layers on every coordinate: one output for each input. -/
noncomputable def FOLD_EVERY_COORDINATE (layer_count : ℕ) (point : Axis → ℝ) : Axis → ℝ :=
  fun axis => APPLY_TENT^[layer_count] (point axis)

/-- The product over the inputs of the folded waves `2 * tent - 1`, each
between `-1` and `1`: an egg carton with triangle waves. -/
noncomputable def EVALUATE_FOLDED_EGG_CARTON [Fintype Axis] (layer_count : ℕ)
    (point : Axis → ℝ) : ℝ :=
  ∏ axis, (2 * APPLY_TENT^[layer_count] (point axis) - 1)

/-- **Folding every coordinate fills the cube.** For any point and any target
point of the unit cube, the point can be moved, staying in the cube, by at most
`1 / 2 ^ layer_count` in every coordinate to a place that the folded network
sends to the target. -/
theorem folding_every_coordinate_fills_the_cube_within_one_over_two_to_the_layers
    [Fintype Axis]
    (layer_count : ℕ)
    (point target : Axis → ℝ)
    (point_in_cube : ∀ axis, point axis ∈ Set.Icc (0 : ℝ) 1)
    (target_in_cube : ∀ axis, target axis ∈ Set.Icc (0 : ℝ) 1) :
    let max_shift : ℝ := 1 / 2 ^ layer_count  -- it does not depend on the number of inputs
    ∃ warped : Axis → ℝ,
      (∀ axis, warped axis ∈ Set.Icc (0 : ℝ) 1)
      ∧ dist point warped ≤ max_shift
      ∧ FOLD_EVERY_COORDINATE layer_count warped = target := by
  intro max_shift
  have one_coordinate : ∀ axis, ∃ moved : ℝ,
      moved ∈ Set.Icc (0 : ℝ) 1 ∧ |point axis - moved| ≤ max_shift
        ∧ APPLY_TENT^[layer_count] moved = target axis := by
    intro axis
    obtain ⟨warp, fits⟩ := tent_layers_fit_any_target_after_a_small_warp layer_count
      (fun _ => target axis) (fun _ => target_in_cube axis)
    exact ⟨warp (point axis), fits (point axis) (point_in_cube axis)⟩
  choose warped in_cube moves_a_little hits using one_coordinate
  refine ⟨warped, in_cube, ?_, funext hits⟩
  have shift_nonneg : 0 ≤ max_shift := by positivity
  refine (dist_pi_le_iff shift_nonneg).2 fun axis => ?_
  rw [Real.dist_eq]
  exact moves_a_little axis

/-- **The folded egg carton takes every value near every point.** For any point
of the unit cube and any label from `-1` to `1`, the point can be moved by at
most `1 / 2 ^ layer_count` in every coordinate to a place where the product of
the folded waves equals the label. So its graph comes within that distance of
every point of the box `[0, 1]^d × [-1, 1]`. -/
theorem the_folded_egg_carton_takes_every_value_within_one_over_two_to_the_layers_of_every_point
    [Fintype Axis] [Nonempty Axis]
    (layer_count : ℕ)
    (point : Axis → ℝ)
    (label : ℝ)
    (point_in_cube : ∀ axis, point axis ∈ Set.Icc (0 : ℝ) 1)
    (label_in_band : label ∈ Set.Icc (-1 : ℝ) 1) :
    let max_shift : ℝ := 1 / 2 ^ layer_count
    ∃ warped : Axis → ℝ,
      (∀ axis, warped axis ∈ Set.Icc (0 : ℝ) 1)
      ∧ dist point warped ≤ max_shift
      ∧ EVALUATE_FOLDED_EGG_CARTON layer_count warped = label := by
  classical
  intro max_shift
  let first_axis : Axis := Classical.arbitrary Axis
  -- the first coordinate is sent to the label, every other one to a crest
  let target : Axis → ℝ := fun axis => if axis = first_axis then (label + 1) / 2 else 1
  have target_in_cube : ∀ axis, target axis ∈ Set.Icc (0 : ℝ) 1 := by
    intro axis
    by_cases is_first : axis = first_axis
    · simp only [target, ite_eq_left is_first]
      exact ⟨by linarith [label_in_band.1], by linarith [label_in_band.2]⟩
    · simp [target, ite_eq_right is_first]
  obtain ⟨warped, in_cube, close, folded⟩ :=
    folding_every_coordinate_fills_the_cube_within_one_over_two_to_the_layers
      layer_count point target point_in_cube target_in_cube
  refine ⟨warped, in_cube, close, ?_⟩
  have factor : ∀ axis, APPLY_TENT^[layer_count] (warped axis) = target axis :=
    fun axis => congrFun folded axis
  unfold EVALUATE_FOLDED_EGG_CARTON
  simp only [factor]
  rw [Finset.prod_eq_single first_axis]
  · simp only [target, ite_eq_left]
    ring
  · intro axis _ not_first
    simp only [target, ite_eq_right not_first]
    ring
  · intro missing
    exact absurd (Finset.mem_univ _) missing

end SquigglyLine
