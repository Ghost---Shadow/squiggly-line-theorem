/-
Mode connectivity: shuffled hidden units, the hill between two wide fits, and a
curved path with no hill.

`ModeConnectivity.lean` (in the folder of the chapter on averages) proves that
a model linear in its weights has no hill between two fits, and that the model
`outer × inner` has one between a fit and its mirror image. This file answers
the open items of the page: what shuffling the hidden units does, what the
straight line does in a network with an activation, and whether two fits can be
joined by a curved path.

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
* **The hill of a network with an activation**
  (`the_hill_of_a_network_with_an_activation_is_a_product_term_minus_a_bending_term`).
  The blended outer weight times the blend of the two activations is the blend
  of the two unit outputs, less `fraction × (1 − fraction)` times the
  difference of the outer weights times the difference of the activations (the
  product term). But the network does not blend the activations: it applies the
  activation to the blended inner weight. The rest is how far the activation
  bends away from its chord, times the blended outer weight (the bending term).
  Add over units. Without an activation the bending term is zero and the product
  term is the inner product of the hill between two wide fits.
* **A slope limit of the activation bounds the hill**
  (`the_hill_of_a_network_is_at_most_the_slope_limit_times_the_inner_differences`).
  Both terms are at most the slope limit times the difference of the inner
  weights: the activation moves by at most that much between two settings, and
  it bends away from its chord by at most `2 × fraction × (1 − fraction)` of it.
  Two networks with the same inner layer have no hill
  (`two_networks_with_the_same_inner_layer_have_no_hill`, any activation).
* **A curved path for any number of hidden units from two**
  (`any_two_fits_with_two_or_more_hidden_units_are_joined_by_a_path_of_fits`).
  Write `sum = (outer + inner) / 2` and `gap = (outer − inner) / 2`. A fit is
  `‖sum‖² − ‖gap‖² = target`. For a positive target, shrink `gap` to zero and
  stretch `sum` to keep the equation. What is left is `outer = inner` on a
  sphere of radius `√target`, and a sphere in two or more dimensions is path
  connected. For a negative target, turn the sign of `inner`. For the target
  zero, shrink both layers to nothing.
-/
import Mathlib.Tactic
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Analysis.Normed.Module.Connected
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
  exact Equiv.sum_comp shuffle (fun unit =>
      outer unit * activation (inner unit * input))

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
  simp only [inner_add_left, inner_add_right, real_inner_smul_left,
      real_inner_smul_right,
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
  simp only [one_unit, Finset.sum_add_distrib, Finset.sum_sub_distrib,
      ← Finset.sum_div,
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
    (first_outer * first_inner + second_outer * second_inner) *
        Real.cos_sq_add_sin_sq angle

/-- **A half turn is the mirror image.** Every weight goes to its negative. -/
theorem a_half_turn_is_the_mirror_image
    (first_weight second_weight : ℝ) :
    let turned_first :=
        Real.cos Real.pi * first_weight - Real.sin Real.pi * second_weight
    let turned_second :=
        Real.sin Real.pi * first_weight + Real.cos Real.pi * second_weight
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
  obtain ⟨fraction, fraction_in_range, outer_is_zero⟩ :=
      the_outer_weight_passes_zero
  exact ⟨fraction, fraction_in_range, by rw [outer_is_zero, zero_mul]⟩

/-- **The hill of a network with an activation.** One hidden layer, any
activation, any two settings of the weights, one input. The output on the
straight line is the blend of the two outputs, less a product of two
differences, plus how far the activation bends away from its chord.

When both networks fit the target, the blend of the two outputs is the
target. -/
theorem the_hill_of_a_network_with_an_activation_is_a_product_term_minus_a_bending_term
    {Units : Type*} [Fintype Units]
    (activation : ℝ → ℝ)
    (first_outer first_inner second_outer second_inner : Units → ℝ)
    (input fraction : ℝ) :
    let blend := fun (first second : ℝ) => (1 - fraction) * first + fraction * second
    let blended_outer := fun unit => blend (first_outer unit) (second_outer unit)
    let blended_inner := fun unit => blend (first_inner unit) (second_inner unit)
    let output := GET_NETWORK_OUTPUT activation blended_outer blended_inner input
    let blend_of_the_two_outputs :=
      blend (GET_NETWORK_OUTPUT activation first_outer first_inner input)
        (GET_NETWORK_OUTPUT activation second_outer second_inner input)
    let product_term :=
      fraction * (1 - fraction)
        * ∑ unit, (first_outer unit - second_outer unit)
            * (activation (first_inner unit * input) - activation (second_inner unit * input))
    let bending_term :=
      ∑ unit, blended_outer unit
        * (activation (blended_inner unit * input)
            - blend (activation (first_inner unit * input))
                (activation (second_inner unit * input)))   -- zero when the activation is a straight line
    output = blend_of_the_two_outputs - product_term + bending_term := by
  unfold_named_pieces
  unfold GET_NETWORK_OUTPUT
  simp only [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl (fun unit _ => ?_)
  ring

/-- **Two networks with the same inner layer have no hill**, whatever the
activation: the output on the line is the blend of the two outputs. -/
theorem two_networks_with_the_same_inner_layer_have_no_hill
    {Units : Type*} [Fintype Units]
    (activation : ℝ → ℝ)
    (first_outer second_outer shared_inner : Units → ℝ)
    (input fraction : ℝ) :
    let blend := fun (first second : ℝ) => (1 - fraction) * first + fraction * second
    let blended_outer := fun unit => blend (first_outer unit) (second_outer unit)
    let output := GET_NETWORK_OUTPUT activation blended_outer shared_inner input
    let blend_of_the_two_outputs :=
      blend (GET_NETWORK_OUTPUT activation first_outer shared_inner input)
        (GET_NETWORK_OUTPUT activation second_outer shared_inner input)
    output = blend_of_the_two_outputs := by
  unfold_named_pieces
  unfold GET_NETWORK_OUTPUT
  simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl (fun unit _ => ?_)
  ring

/-- A function with a slope limit bends away from its chord by at most twice
`fraction × (1 − fraction)` times the slope limit times the width of the
chord. -/
lemma a_function_with_a_slope_limit_bends_from_its_chord_by_at_most
    {activation : ℝ → ℝ}
    {slope_limit : NNReal}
    (activation_has_the_slope_limit : LipschitzWith slope_limit activation)
    (first_point second_point : ℝ)
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let blended_point := (1 - fraction) * first_point + fraction * second_point
    let chord :=
      (1 - fraction) * activation first_point
        + fraction * activation second_point
    let bend := activation blended_point - chord
    let width_of_the_move := slope_limit * |first_point - second_point|
    let limit_of_the_bend :=
      2 * (fraction * (1 - fraction)) * width_of_the_move  -- once from each end
    |bend| ≤ limit_of_the_bend := by
  unfold_named_pieces
  have the_other_fraction_nonneg : 0 ≤ 1 - fraction := by linarith
  have the_activation_moves_at_most :
      ∀ first second : ℝ, |activation first - activation second|
        ≤ slope_limit * |first - second| := by
    intro first second
    have moved := activation_has_the_slope_limit.dist_le_mul first second
    rwa [Real.dist_eq, Real.dist_eq] at moved
  set blended_point :=
    (1 - fraction) * first_point + fraction * second_point
    with blended_point_is
  set width_of_the_move := (slope_limit : ℝ) * |first_point - second_point|
    with width_is
  have to_first : |activation blended_point - activation first_point|
      ≤ fraction * width_of_the_move := by
    refine (the_activation_moves_at_most _ _).trans (le_of_eq ?_)
    rw [show blended_point - first_point
        = fraction * (second_point - first_point) by
          rw [blended_point_is]; ring,
      abs_mul, abs_of_nonneg fraction_nonneg, abs_sub_comm, width_is]
    ring
  have to_second : |activation blended_point - activation second_point|
      ≤ (1 - fraction) * width_of_the_move := by
    refine (the_activation_moves_at_most _ _).trans (le_of_eq ?_)
    rw [show blended_point - second_point
        = (1 - fraction) * (first_point - second_point) by
          rw [blended_point_is]; ring,
      abs_mul, abs_of_nonneg the_other_fraction_nonneg, width_is]
    ring
  -- The bend is the blend of the two moves from the ends.
  have split : activation blended_point
        - ((1 - fraction) * activation first_point
            + fraction * activation second_point)
      = (1 - fraction) * (activation blended_point - activation first_point)
        + fraction
          * (activation blended_point - activation second_point) := by
    ring
  rw [split]
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul, abs_mul, abs_of_nonneg fraction_nonneg,
    abs_of_nonneg the_other_fraction_nonneg]
  have first_part :=
    mul_le_mul_of_nonneg_left to_first the_other_fraction_nonneg
  have second_part := mul_le_mul_of_nonneg_left to_second fraction_nonneg
  linarith

/-- What one hidden unit adds to the hill is at most the slope limit of the
activation times the difference of its two inner weights, times a factor from
its outer weights. -/
lemma one_hidden_unit_adds_at_most_the_slope_limit_times_its_inner_difference
    {activation : ℝ → ℝ}
    {slope_limit : NNReal}
    (activation_has_the_slope_limit : LipschitzWith slope_limit activation)
    (first_outer first_inner second_outer second_inner : ℝ)
    (input : ℝ)
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let blended_outer :=
      (1 - fraction) * first_outer + fraction * second_outer
    let blended_inner :=
      (1 - fraction) * first_inner + fraction * second_inner
    let first_activation := activation (first_inner * input)
    let second_activation := activation (second_inner * input)
    let bend :=
      activation (blended_inner * input)
        - ((1 - fraction) * first_activation + fraction * second_activation)
    let product_term :=
      fraction * (1 - fraction)
        * ((first_outer - second_outer)
            * (first_activation - second_activation))
    let outer_factor :=
      |first_outer - second_outer| + 2 * |blended_outer|
    let limit_of_the_unit :=
      fraction * (1 - fraction) * slope_limit * |input|
        * (outer_factor * |first_inner - second_inner|)
    |blended_outer * bend - product_term| ≤ limit_of_the_unit := by
  unfold_named_pieces
  have the_other_fraction_nonneg : 0 ≤ 1 - fraction := by linarith
  have the_points_differ :
      |first_inner * input - second_inner * input|
        = |first_inner - second_inner| * |input| := by
    rw [← sub_mul, abs_mul]
  have the_activations_differ_little :
      |activation (first_inner * input) - activation (second_inner * input)|
        ≤ slope_limit * (|first_inner - second_inner| * |input|) := by
    have moved := activation_has_the_slope_limit.dist_le_mul
      (first_inner * input) (second_inner * input)
    rwa [Real.dist_eq, Real.dist_eq, the_points_differ] at moved
  have the_bend_is_small :
      |activation (((1 - fraction) * first_inner
              + fraction * second_inner) * input)
          - ((1 - fraction) * activation (first_inner * input)
              + fraction * activation (second_inner * input))|
        ≤ 2 * (fraction * (1 - fraction))
            * (slope_limit * (|first_inner - second_inner| * |input|)) := by
    have bent :=
      a_function_with_a_slope_limit_bends_from_its_chord_by_at_most
        activation_has_the_slope_limit
        (first_inner * input) (second_inner * input)
        fraction_nonneg fraction_le_one
    rw [show ((1 - fraction) * first_inner + fraction * second_inner) * input
        = (1 - fraction) * (first_inner * input)
            + fraction * (second_inner * input) by ring,
      ← the_points_differ]
    exact bent
  set blended_outer_here :=
    (1 - fraction) * first_outer + fraction * second_outer
  set outer_difference := first_outer - second_outer
  refine (abs_sub _ _).trans ?_
  rw [abs_mul blended_outer_here, abs_mul (fraction * (1 - fraction)),
    abs_mul fraction, abs_mul outer_difference,
    abs_of_nonneg fraction_nonneg, abs_of_nonneg the_other_fraction_nonneg]
  have bending_part :=
    mul_le_mul_of_nonneg_left the_bend_is_small
      (abs_nonneg blended_outer_here)
  have product_part :=
    mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left the_activations_differ_little
        (abs_nonneg outer_difference))
      (mul_nonneg fraction_nonneg the_other_fraction_nonneg)
  refine (add_le_add bending_part product_part).trans (le_of_eq ?_)
  ring

/-- **The hill of a network is at most the slope limit of the activation times
the differences of the inner layers.** -/
theorem the_hill_of_a_network_is_at_most_the_slope_limit_times_the_inner_differences
    {Units : Type*} [Fintype Units]
    {activation : ℝ → ℝ} {slope_limit : NNReal}
    (activation_has_the_slope_limit : LipschitzWith slope_limit activation)
    (first_outer first_inner second_outer second_inner : Units → ℝ)
    (input : ℝ) {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let blend := fun (first second : ℝ) => (1 - fraction) * first + fraction * second
    let blended_outer := fun unit => blend (first_outer unit) (second_outer unit)
    let blended_inner := fun unit => blend (first_inner unit) (second_inner unit)
    let output := GET_NETWORK_OUTPUT activation blended_outer blended_inner input
    let blend_of_the_two_outputs :=
      blend (GET_NETWORK_OUTPUT activation first_outer first_inner input)
        (GET_NETWORK_OUTPUT activation second_outer second_inner input)
    let limit_of_the_hill :=
      fraction * (1 - fraction) * slope_limit * |input|
        * ∑ unit, (|first_outer unit - second_outer unit| + 2 * |blended_outer unit|)
            * |first_inner unit - second_inner unit|
    |output - blend_of_the_two_outputs| ≤ limit_of_the_hill := by
  unfold_named_pieces
  have the_hill_is_a_sum :
      GET_NETWORK_OUTPUT activation
          (fun unit => (1 - fraction) * first_outer unit +
              fraction * second_outer unit)
          (fun unit => (1 - fraction) * first_inner unit +
              fraction * second_inner unit) input
        - ((1 - fraction) * GET_NETWORK_OUTPUT activation first_outer
            first_inner input
            + fraction * GET_NETWORK_OUTPUT activation second_outer
                second_inner input)
        = ∑ unit,
            (((1 - fraction) * first_outer unit + fraction * second_outer unit)
              * (activation
                    (((1 - fraction) * first_inner unit +
                        fraction * second_inner unit) * input)
                  - ((1 - fraction) * activation (first_inner unit * input)
                      + fraction * activation (second_inner unit * input)))
            - fraction * (1 - fraction)
              * ((first_outer unit - second_outer unit)
                  * (activation (first_inner unit * input)
                      - activation (second_inner unit * input)))) := by
    unfold GET_NETWORK_OUTPUT
    simp only [Finset.mul_sum, ← Finset.sum_add_distrib,
        ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl (fun unit _ => ?_)
    ring
  rw [the_hill_is_a_sum, Finset.mul_sum]
  exact (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum (fun unit _ =>
      one_hidden_unit_adds_at_most_the_slope_limit_times_its_inner_difference
        activation_has_the_slope_limit (first_outer unit) (first_inner unit)
        (second_outer unit) (second_inner unit) input
        fraction_nonneg fraction_le_one))

/-- The fits of a wide product model: the settings of the two layers whose inner
product is the target.

    PyTorch: `(outer * inner).sum() == target` -/
def GET_FITS {Weights : Type*} [NormedAddCommGroup Weights]
    [InnerProductSpace ℝ Weights]
    (target : ℝ) : Set (Weights × Weights) :=
  {pair | inner ℝ pair.1 pair.2 = target}

/-- Stretching `sum` to the length that the fit asks for gives a vector of
length `√(target + (1 − step)² ‖gap‖²)`. -/
lemma the_stretched_sum_has_the_length_that_the_fit_asks_for
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    {sum : Weights}
    (sum_length_pos : 0 < ‖sum‖)
    (gap : Weights)
    (target step : ℝ) :
    let asked_length := Real.sqrt (target + (1 - step) ^ 2 * ‖gap‖ ^ 2)
    let stretched := (asked_length / ‖sum‖) • sum
    ‖stretched‖ = asked_length := by
  unfold_named_pieces
  rw [norm_smul, Real.norm_eq_abs,
    abs_of_nonneg (div_nonneg (Real.sqrt_nonneg _) (norm_nonneg _)),
    div_mul_cancel₀ _ sum_length_pos.ne']

/-- Shrinking `gap` by `1 − step` and stretching `sum` to match keeps the inner
product of the two layers at the target: a difference of squares. -/
lemma shrinking_the_gap_and_stretching_the_sum_keeps_the_fit
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    {sum : Weights}
    (sum_length_pos : 0 < ‖sum‖)
    (gap : Weights)
    {target : ℝ}
    (target_pos : 0 < target)
    (step : ℝ) :
    let asked_length := Real.sqrt (target + (1 - step) ^ 2 * ‖gap‖ ^ 2)
    let stretched := (asked_length / ‖sum‖) • sum
    let outer_layer := stretched + (1 - step) • gap
    let inner_layer := stretched - (1 - step) • gap
    inner ℝ outer_layer inner_layer = target := by
  unfold_named_pieces
  have the_stretched_length :=
    the_stretched_sum_has_the_length_that_the_fit_asks_for
      sum_length_pos gap target step
  beta_reduce at the_stretched_length
  set stretched :=
    (Real.sqrt (target + (1 - step) ^ 2 * ‖gap‖ ^ 2) / ‖sum‖) • sum
  have inside : 0 ≤ target + (1 - step) ^ 2 * ‖gap‖ ^ 2 := by
    have := mul_nonneg (sq_nonneg (1 - step)) (sq_nonneg ‖gap‖)
    linarith
  have the_difference_of_squares :
      inner ℝ (stretched + (1 - step) • gap) (stretched - (1 - step) • gap)
        = ‖stretched‖ ^ 2 - ‖(1 - step) • gap‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq,
      inner_add_left, inner_sub_right, inner_sub_right,
      real_inner_comm stretched ((1 - step) • gap)]
    ring
  have shrunk_gap : ‖(1 - step) • gap‖ ^ 2 = (1 - step) ^ 2 * ‖gap‖ ^ 2 := by
    rw [norm_smul (1 - step) gap, mul_pow, Real.norm_eq_abs, sq_abs]
  rw [the_difference_of_squares, the_stretched_length, Real.sq_sqrt inside,
    shrunk_gap]
  ring

/-- **Every fit of a positive target is joined, by a path of fits, to a
balanced fit** (both layers equal) on the sphere of radius `√target`. -/
lemma every_fit_is_joined_to_a_balanced_fit_on_the_sphere
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    {target : ℝ}
    (target_pos : 0 < target) :
    let sphere := Metric.sphere (0 : Weights) (Real.sqrt target)
    ∀ pair ∈ GET_FITS (Weights := Weights) target,
      ∃ weights ∈ sphere,
        JoinedIn (GET_FITS target) pair (weights, weights) := by
  unfold_named_pieces
  intro pair pair_fits
  set sum := (1 / 2 : ℝ) • (pair.1 + pair.2) with sum_is
  set gap := (1 / 2 : ℝ) • (pair.1 - pair.2) with gap_is
  have the_fit_in_sum_and_gap : ‖sum‖ ^ 2 - ‖gap‖ ^ 2 = target := by
    have fits : inner ℝ pair.1 pair.2 = target := pair_fits
    rw [sum_is, gap_is, ← real_inner_self_eq_norm_sq,
      ← real_inner_self_eq_norm_sq]
    simp only [real_inner_smul_left, real_inner_smul_right, inner_add_left,
      inner_add_right, inner_sub_left, inner_sub_right]
    rw [real_inner_comm pair.1 pair.2, ← fits]
    ring
  have sum_length_pos : 0 < ‖sum‖ := by
    rcases (norm_nonneg sum).eq_or_lt with zero | positive
    · rw [← zero] at the_fit_in_sum_and_gap
      nlinarith [sq_nonneg ‖gap‖]
    · exact positive
  let stretch := fun step : ℝ =>
    Real.sqrt (target + (1 - step) ^ 2 * ‖gap‖ ^ 2) / ‖sum‖
  let path := fun step : ℝ =>
    (stretch step • sum + (1 - step) • gap,
      stretch step • sum - (1 - step) • gap)
  have the_path_is_continuous : Continuous path := by
    simp only [path, stretch]
    fun_prop
  have the_path_stays_on_the_fits :
      ∀ step, path step ∈ GET_FITS (Weights := Weights) target :=
    fun step => shrinking_the_gap_and_stretching_the_sum_keeps_the_fit
      sum_length_pos gap target_pos step
  have it_starts_at_the_pair : path 0 = pair := by
    have at_the_start : stretch 0 = 1 := by
      have under_the_root :
          target + (1 - (0 : ℝ)) ^ 2 * ‖gap‖ ^ 2 = ‖sum‖ ^ 2 := by
        rw [← the_fit_in_sum_and_gap]; ring
      simp only [stretch, under_the_root, Real.sqrt_sq (norm_nonneg _),
        div_self sum_length_pos.ne']
    simp only [path, at_the_start, sub_zero, one_smul]
    refine Prod.ext ?_ ?_
    · show sum + gap = pair.1
      rw [sum_is, gap_is]; module
    · show sum - gap = pair.2
      rw [sum_is, gap_is]; module
  refine ⟨stretch 1 • sum, ?_, ?_⟩
  · have length : ‖stretch 1 • sum‖
        = Real.sqrt (target + (1 - 1) ^ 2 * ‖gap‖ ^ 2) :=
      the_stretched_sum_has_the_length_that_the_fit_asks_for
        sum_length_pos gap target 1
    simp only [sub_self, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
      zero_pow, zero_mul, add_zero] at length
    simpa using length
  · have it_ends_balanced :
        path 1 = (stretch 1 • sum, stretch 1 • sum) := by
      simp [path]
    refine JoinedIn.ofLine the_path_is_continuous.continuousOn
      it_starts_at_the_pair it_ends_balanced ?_
    rintro _ ⟨step, _, rfl⟩
    exact the_path_stays_on_the_fits step

/-- The case of a positive target, which the other two cases lean on. -/
theorem two_fits_of_a_positive_target_are_joined_by_a_path_of_fits
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (two_or_more_units : 1 < Module.rank ℝ Weights)
    {target : ℝ} (target_pos : 0 < target)
    {first second : Weights × Weights}
    (first_fits : first ∈ GET_FITS target)
    (second_fits : second ∈ GET_FITS target) :
    JoinedIn (GET_FITS target) first second := by
  let balanced := fun weights : Weights => (weights, weights)
  let sphere := Metric.sphere (0 : Weights) (Real.sqrt target)
  have the_sphere_is_balanced_fits :
      Set.MapsTo balanced sphere (GET_FITS target) := by
    intro weights on_sphere
    have length : ‖weights‖ = Real.sqrt target := by
      simpa [sphere] using on_sphere
    show inner ℝ weights weights = target
    rw [real_inner_self_eq_norm_sq, length, Real.sq_sqrt target_pos.le]
  obtain ⟨first_end, first_end_on_sphere, first_reaches⟩ :=
    every_fit_is_joined_to_a_balanced_fit_on_the_sphere
      target_pos first first_fits
  obtain ⟨second_end, second_end_on_sphere, second_reaches⟩ :=
    every_fit_is_joined_to_a_balanced_fit_on_the_sphere
      target_pos second second_fits
  have across_the_sphere : JoinedIn sphere first_end second_end :=
    (isPathConnected_sphere two_or_more_units 0
        (Real.sqrt_nonneg target)).joinedIn
      first_end first_end_on_sphere second_end second_end_on_sphere
  have across_the_balanced_fits :
      JoinedIn (GET_FITS target) (balanced first_end) (balanced second_end) :=
    (across_the_sphere.map (by fun_prop :
        Continuous balanced).continuousOn).mono
      the_sphere_is_balanced_fits.image_subset
  exact first_reaches.trans (across_the_balanced_fits.trans second_reaches.symm)

/-- **With two hidden units or more, any two fits are joined by a path of
fits.** No activation. Every number of hidden units from two, every target. -/
theorem any_two_fits_with_two_or_more_hidden_units_are_joined_by_a_path_of_fits
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (two_or_more_units : 1 < Module.rank ℝ Weights)
    (target : ℝ)
    {first second : Weights × Weights}
    (first_fits : first ∈ GET_FITS target)
    (second_fits : second ∈ GET_FITS target) :
    JoinedIn (GET_FITS target) first second := by
  rcases lt_trichotomy target 0 with negative | zero | positive
  · let turn_the_inner := fun pair : Weights × Weights => (pair.1, -pair.2)
    have turned_fits :
        ∀ (goal : ℝ) (pair : Weights × Weights),
          pair ∈ GET_FITS goal → turn_the_inner pair ∈ GET_FITS (-goal) := by
      intro goal pair pair_fits
      show inner ℝ pair.1 (-pair.2) = -goal
      rw [inner_neg_right]
      exact congrArg Neg.neg pair_fits
    have turned_path :
        JoinedIn (GET_FITS (-target)) (turn_the_inner first)
            (turn_the_inner second) :=
      two_fits_of_a_positive_target_are_joined_by_a_path_of_fits
          two_or_more_units
        (neg_pos.mpr negative) (turned_fits target first first_fits)
        (turned_fits target second second_fits)
    have turned_back :=
        turned_path.map (by fun_prop : Continuous turn_the_inner).continuousOn
    have twice_is_nothing : ∀ pair, turn_the_inner (turn_the_inner pair) =
        pair := by
      intro pair
      simp [turn_the_inner]
    rw [twice_is_nothing, twice_is_nothing] at turned_back
    refine turned_back.mono ?_
    rintro _ ⟨pair, pair_fits, rfl⟩
    have back := turned_fits (-target) pair pair_fits
    rwa [neg_neg] at back
  · have every_fit_reaches_nothing :
        ∀ pair ∈ GET_FITS (Weights := Weights) target,
            JoinedIn (GET_FITS target) pair 0 := by
      intro pair pair_fits
      let path := fun step : ℝ => (1 - step) • pair
      refine JoinedIn.ofLine (f := path) (by fun_prop :
          Continuous path).continuousOn
        (by simp [path]) (by simp [path]) ?_
      rintro _ ⟨step, _, rfl⟩
      show inner ℝ ((1 - step) • pair.1) ((1 - step) • pair.2) = target
      have fits : inner ℝ pair.1 pair.2 = target := pair_fits
      rw [real_inner_smul_left, real_inner_smul_right, fits, zero, mul_zero,
          mul_zero]
    exact (every_fit_reaches_nothing first first_fits).trans
      (every_fit_reaches_nothing second second_fits).symm
  · exact two_fits_of_a_positive_target_are_joined_by_a_path_of_fits
        two_or_more_units
      positive first_fits second_fits

end ShuffledUnits

end SquigglyLine
