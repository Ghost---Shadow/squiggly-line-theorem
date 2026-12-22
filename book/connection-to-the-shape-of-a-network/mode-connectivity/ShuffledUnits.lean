/-
Mode connectivity: shuffled hidden units, the hill between two wide fits, and a
curved path with no hill.

`ModeConnectivity.lean` (in the folder of the chapter on averages) proves that
a model linear in its weights has no hill between two fits, and that the model
`outer × inner` has one between a fit and its mirror image. This file answers
two of the open items of the page: what shuffling the hidden units does, and
whether two fits can be joined by a curved path.

The plain English of the proofs.

* **Shuffling the hidden units keeps the function**
  (`shuffling_the_hidden_units_keeps_the_function`). A network with one hidden
  layer adds up one term per hidden unit. Give every unit's two weights to
  another unit, by any shuffle. The sum has the same terms in another order.
  This holds for every activation.
* **The hill between two wide fits**
  (`the_hill_between_two_wide_fits_is_an_inner_product`). Take the model with
  many hidden units and no activation: its output is the inner product of the
  outer weights with the inner weights. On the straight line between two fits
  the output is off by `fraction × (1 − fraction)` times the inner product of
  the two differences, `first_outer − second_outer` with
  `first_inner − second_inner`. Multiply out; the fits remove everything else.
  With one unit this is `two_layer_hill_exactly`.
* **A shuffled copy of a balanced fit**
  (`halfway_to_a_shuffled_copy_the_output_falls_by_a_quarter_of_the_squared_distance`).
  Let both layers hold the same weights (a balanced fit), and let the second
  network be the first with its units shuffled. Halfway along the straight line
  the output is the target minus a quarter of the squared distance between the
  weights and their shuffled copy. The proof completes the square unit by unit
  and uses that a shuffle does not change a sum over all units. So the hill is
  never negative, and it is zero only when the shuffle moved no weight.
* **Lining the units up removes the hill**
  (`lining_the_units_up_gives_back_the_same_weights`). Undo the shuffle and the
  second network has the weights of the first. There is no line left to walk.
* **A curved path with no hill, with two hidden units**
  (`turning_both_layers_keeps_the_output`). With two hidden units and no
  activation, turn the pair of outer weights and the pair of inner weights by
  the same angle. The output does not change, because a turn keeps inner
  products (`cos² + sin² = 1`). A half turn takes every weight to its negative
  (`a_half_turn_is_the_mirror_image`). So a fit and its mirror image, which the
  straight line joins only through the point where everything is lost, are
  joined by an arc on which every point fits.
* **With one hidden unit there is no such path**
  (`with_one_hidden_unit_every_path_to_the_mirror_image_loses_the_target`). On
  any continuous path from a positive outer weight to a negative one the outer
  weight is zero somewhere, by the intermediate value theorem, and there the
  output is zero. Width is what opened the way round.
-/
import Mathlib.Tactic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Topology.Order.IntermediateValue
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace ShuffledUnits

/-- The output of a network with one hidden layer: one term per hidden unit.

    PyTorch: `(outer * activation(inner * input)).sum()` -/
def GET_NETWORK_OUTPUT {Units : Type*} [Fintype Units]
    (activation : ℝ → ℝ) (outer inner : Units → ℝ) (input : ℝ) : ℝ :=
  ∑ unit, outer unit * activation (inner unit * input)

/-- **Shuffling the hidden units keeps the function.** For every activation and
every shuffle of the units. -/
theorem shuffling_the_hidden_units_keeps_the_function
    {Units : Type*} [Fintype Units]
    (activation : ℝ → ℝ)
    (outer inner : Units → ℝ)
    (shuffle : Equiv.Perm Units)
    (input : ℝ) :
    let shuffled_outer := fun unit => outer (shuffle unit)
    let shuffled_inner := fun unit => inner (shuffle unit)
    GET_NETWORK_OUTPUT activation shuffled_outer shuffled_inner input
      = GET_NETWORK_OUTPUT activation outer inner input := by
  unfold_named_pieces
  unfold GET_NETWORK_OUTPUT
  exact Equiv.sum_comp shuffle (fun unit => outer unit * activation (inner unit * input))

/-- **The hill between two wide fits is an inner product.** The model is the
inner product of the outer weights with the inner weights (many hidden units,
no activation). On the straight line between two fits the output is off by
`fraction * (1 - fraction)` times the inner product of the two differences. -/
theorem the_hill_between_two_wide_fits_is_an_inner_product
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    {first_outer first_inner second_outer second_inner : Weights}
    {target : ℝ}
    (first_fits : inner ℝ first_outer first_inner = target)
    (second_fits : inner ℝ second_outer second_inner = target)
    (fraction : ℝ) :
    let blended_outer := (1 - fraction) • first_outer + fraction • second_outer
    let blended_inner := (1 - fraction) • first_inner + fraction • second_inner
    let output := inner ℝ blended_outer blended_inner
    let hill :=
      fraction * (1 - fraction)
        * inner ℝ (first_outer - second_outer) (first_inner - second_inner)  -- largest halfway along, zero at both fits
    output = target - hill := by
  unfold_named_pieces
  simp only [inner_add_left, inner_add_right, real_inner_smul_left, real_inner_smul_right,
    inner_sub_left, inner_sub_right]
  linear_combination (1 - fraction) * first_fits + fraction * second_fits

/-- **Halfway to a shuffled copy, the output falls by a quarter of the squared
distance.** Both layers hold the same weights, and the second network is the
first with its units shuffled. -/
theorem halfway_to_a_shuffled_copy_the_output_falls_by_a_quarter_of_the_squared_distance
    {Units : Type*} [Fintype Units]
    (weights : Units → ℝ)
    (shuffle : Equiv.Perm Units) :
    let target := ∑ unit, weights unit * weights unit
    let output_halfway :=
      ∑ unit, ((weights unit + weights (shuffle unit)) / 2)
        * ((weights unit + weights (shuffle unit)) / 2)       -- both layers, halfway between the two networks
    let squared_distance := ∑ unit, (weights unit - weights (shuffle unit)) ^ 2
    output_halfway = target - squared_distance / 4 := by
  unfold_named_pieces
  have a_shuffle_keeps_the_sum :
      ∑ unit, weights (shuffle unit) * weights (shuffle unit)
        = ∑ unit, weights unit * weights unit :=
    Equiv.sum_comp shuffle (fun unit => weights unit * weights unit)
  have one_unit :
      ∀ unit,
        ((weights unit + weights (shuffle unit)) / 2)
            * ((weights unit + weights (shuffle unit)) / 2)
          = weights unit * weights unit
            - (weights unit - weights (shuffle unit)) ^ 2 / 4
            + (weights (shuffle unit) * weights (shuffle unit)
                - weights unit * weights unit) / 2 := by
    intro unit
    ring
  simp only [one_unit, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_div,
    a_shuffle_keeps_the_sum]
  ring

/-- **Lining the units up gives back the same weights.** Undo the shuffle and
the two networks are one point: there is no line left to walk. -/
theorem lining_the_units_up_gives_back_the_same_weights
    {Units : Type*}
    (weights : Units → ℝ)
    (shuffle : Equiv.Perm Units) :
    let shuffled_weights := fun unit => weights (shuffle unit)
    let lined_up_weights := fun unit => shuffled_weights (shuffle.symm unit)
    lined_up_weights = weights := by
  unfold_named_pieces
  funext unit
  simp

/-- **Turning both layers keeps the output.** Two hidden units, no activation.
Turn the pair of outer weights and the pair of inner weights by the same
angle. -/
theorem turning_both_layers_keeps_the_output
    (first_outer second_outer first_inner second_inner angle : ℝ) :
    let turned_first_outer := Real.cos angle * first_outer - Real.sin angle * second_outer
    let turned_second_outer := Real.sin angle * first_outer + Real.cos angle * second_outer
    let turned_first_inner := Real.cos angle * first_inner - Real.sin angle * second_inner
    let turned_second_inner := Real.sin angle * first_inner + Real.cos angle * second_inner
    let turned_output :=
      turned_first_outer * turned_first_inner + turned_second_outer * turned_second_inner
    let output := first_outer * first_inner + second_outer * second_inner
    turned_output = output := by
  unfold_named_pieces
  linear_combination
    (first_outer * first_inner + second_outer * second_inner) * Real.cos_sq_add_sin_sq angle

/-- **A half turn is the mirror image.** Every weight goes to its negative. -/
theorem a_half_turn_is_the_mirror_image
    (first_weight second_weight : ℝ) :
    let turned_first := Real.cos Real.pi * first_weight - Real.sin Real.pi * second_weight
    let turned_second := Real.sin Real.pi * first_weight + Real.cos Real.pi * second_weight
    turned_first = -first_weight ∧ turned_second = -second_weight := by
  unfold_named_pieces
  simp [Real.cos_pi, Real.sin_pi]

/-- **With one hidden unit every path to the mirror image loses the target.**
On a continuous path from a positive outer weight to a negative one the output
`outer * inner` is zero somewhere. -/
theorem with_one_hidden_unit_every_path_to_the_mirror_image_loses_the_target
    (outer_path inner_path : ℝ → ℝ)
    (outer_path_is_continuous : Continuous outer_path)
    (starts_positive : 0 < outer_path 0)
    (ends_negative : outer_path 1 < 0) :
    ∃ fraction ∈ Set.Icc (0 : ℝ) 1, outer_path fraction * inner_path fraction = 0 := by
  have the_outer_weight_passes_zero :
      (0 : ℝ) ∈ outer_path '' Set.Icc (0 : ℝ) 1 :=
    intermediate_value_Icc' (zero_le_one) outer_path_is_continuous.continuousOn
      ⟨ends_negative.le, starts_positive.le⟩
  obtain ⟨fraction, fraction_in_range, outer_is_zero⟩ := the_outer_weight_passes_zero
  exact ⟨fraction, fraction_in_range, by rw [outer_is_zero, zero_mul]⟩

end ShuffledUnits

end SquigglyLine
