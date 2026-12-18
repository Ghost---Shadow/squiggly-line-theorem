/-
SwiGLU against ReLU: what a product costs, and where the trade turns.

`book/connection-to-gated-layers/gated-layers/README.md` has the plain English of every proof here
and says what is not shown. It builds on `../../connection-to-gated-layers/gated-layers/SwiGLU.lean` (the gated unit, the
swish, the slope of a product on a box).

Three layers, each with biases and a scalar output:

* a ReLU layer, `output_bias + sum gain * relu(weights . input + bias)`;
* a bilinear layer, the gated layer with the plain gate `id`;
* a SwiGLU layer, the gated layer with the gate `GET_SWISH`.

One squiggle is one crossing of a level (`MAKES_SQUIGGLES`).

Part 1, G1. The units that a product of two inputs needs:
* `relu_layer_needs_more_units_as_the_error_falls` : a ReLU layer with one
  hidden layer of `unit_count` units that is within `tolerance` of
  `input first * input second` on the box of size `box_size` has
  `box_size ^ 2 <= 8 * tolerance * (unit_count + 1) ^ 2`.
* `relu_layer_is_never_exactly_a_product`,
  `units_needed_are_unbounded_as_the_error_falls` : so no number of units is
  enough for error 0, and the number needed has no upper bound as `tolerance`
  falls.

Part 2, G4 step 1. The most squiggles per parameter, along a line:
* ReLU: `relu_layer_makes_at_most_unit_count_plus_one_squiggles`,
  `relu_layer_squiggles_need_parameters`, and
  `saw_layer_makes_unit_count_squiggles` for `unit_count` squiggles with
  `unit_count` units.
* Bilinear: `bilinear_layer_along_a_line_is_a_quadratic`,
  `quadratic_makes_at_most_two_squiggles`,
  `bilinear_layer_makes_at_most_two_squiggles` : two, for every number of
  parameters.
* SwiGLU: `swiglu_layer_follows_relu_layer`,
  `swiglu_layer_makes_the_squiggles_of_a_relu_layer` : at least what a ReLU
  layer with the same units makes. An upper bound is not proved.

Part 3, G4 step 2. The fewest parameters for a target with a given number of
squiggles:
* `tent_zigzag_makes_two_to_the_layers_squiggles`,
  `following_the_tent_zigzag_makes_its_squiggles` : the target;
* ReLU: `relu_layer_following_the_tent_zigzag_needs_these_parameters` (lower),
  `relu_layer_makes_squiggles_with_one_per_unit` (upper);
* bilinear: `bilinear_layer_cannot_follow_a_tent_zigzag_of_two_layers`;
* SwiGLU: `swiglu_layer_makes_squiggles_with_one_per_unit` (upper only).

Part 4, G4 step 3. The sandwich for the two layers, side by side:
* slopes: `relu_layer_is_no_steeper_than_its_weights`,
  `swiglu_layer_is_no_steeper_than_its_box_times_its_weights`,
  `clipped_swiglu_layer_is_no_steeper_than_its_box_times_its_weights`;
* `sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer`;
* `swiglu_bound_is_smaller_exactly_below_the_turning_size` : where the trade
  turns, as a formula in the box size.
* The product at equal parameters: `one_bilinear_unit_is_exactly_a_product`,
  `relu_layer_with_the_parameters_of_one_gated_unit_misses_the_product`,
  `four_swiglu_units_make_a_product_to_any_error`.

Definitions: `GET_POINT_ON_LINE`, `GET_RELU_LAYER`, `GET_GATED_LAYER`,
`GET_RELU_PARAMETER_COUNT`, `GET_GATED_PARAMETER_COUNT`, `MAKES_SQUIGGLES`,
`GET_DIAGONAL_DIRECTION`, `GET_SAW_GAIN`, `GET_WEIGHT_SIZE`,
`GET_RELU_SLOPE_LIMIT`, `GET_SWIGLU_SLOPE_LIMIT`, `CLIP_TO_BOX`.

Not here: any bound on the squiggles of a SwiGLU layer from above; layers with
more than one hidden layer; that `box_size / sqrt(8 * tolerance)` units are
enough for a product; parity of a number of bits; any claim about training.
-/
import «connection-to-gated-layers».«gated-layers».SwiGLU
import «connection-to-the-wind-tunnel».folds.DepthSeparation
import «connection-to-the-wind-tunnel».folds.Depth

namespace SquigglyLine

open Real

/-! ## The definitions -/

/-- The point of the input space at fraction `fraction` along a line.
Python: `start + fraction * direction`. -/
def GET_POINT_ON_LINE
    {input_count : ℕ}
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    (fraction : ℝ) : Fin input_count → ℝ :=
  fun position => start position + fraction * direction position

/-- A ReLU layer with one hidden layer of `unit_count` units, one output.
Python: `output_bias + sum(gains[u] * max(weights[u] @ input + biases[u], 0)
for u in range(unit_count))`. -/
noncomputable def GET_RELU_LAYER
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (input : Fin input_count → ℝ) : ℝ :=
  output_bias + ∑ unit, gains unit
    * max (GET_READOUT (weights unit) input + biases unit) 0

/-- A gated layer with the gate function `gate_function`, one output. The
bilinear layer has `gate_function = id`, the SwiGLU layer has
`gate_function = GET_SWISH`.
Python: `output_bias + sum(gains[u] * gate_function(gate_weights[u] @ input +
gate_biases[u]) * (value_weights[u] @ input + value_biases[u]))`. -/
noncomputable def GET_GATED_LAYER
    {input_count : ℕ}
    {unit_count : ℕ}
    (gate_function : ℝ → ℝ)
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (gate_biases : Fin unit_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ)
    (value_biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (input : Fin input_count → ℝ) : ℝ :=
  output_bias + ∑ unit, gains unit
    * (gate_function (GET_READOUT (gate_weights unit) input + gate_biases unit)
      * (GET_READOUT (value_weights unit) input + value_biases unit))

/-- The number of parameters of a ReLU layer: per unit `input_count` weights,
a bias and a gain, and one output bias. -/
def GET_RELU_PARAMETER_COUNT
    (input_count : ℕ)
    (unit_count : ℕ) : ℕ :=
  unit_count * (input_count + 2) + 1  -- weights, bias and gain per unit; one output bias

/-- The number of parameters of a gated layer: per unit two readouts of
`input_count` weights and a bias each, and a gain, and one output bias. -/
def GET_GATED_PARAMETER_COUNT
    (input_count : ℕ)
    (unit_count : ℕ) : ℕ :=
  unit_count * (2 * input_count + 3) + 1  -- two readouts, two biases and a gain per unit; one output bias

/-- A model makes `squiggle_count` squiggles along the checkpoints if it is
below the level at the even checkpoints and above it at the odd ones, up to
the checkpoint number `squiggle_count`: it crosses the level between each two
neighbours.
Python: `all((model(c[i]) < level) == (i % 2 == 0) for i in range(k + 1))`. -/
def MAKES_SQUIGGLES
    (model : RealFunction)
    (checkpoints : ℕ → ℝ)
    (level : ℝ)
    (squiggle_count : ℕ) : Prop :=
  StrictMono checkpoints
  ∧ (∀ i ≤ squiggle_count, Even i → model (checkpoints i) < level)
  ∧ (∀ i ≤ squiggle_count, ¬ Even i → level < model (checkpoints i))

/-! ## A layer along a line -/

/-- A readout along a line is a straight line in the fraction. -/
theorem readout_along_a_line_is_a_straight_line
    {input_count : ℕ}
    (weights : Fin input_count → ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    (fraction : ℝ) :
    let along :=
      GET_READOUT weights (GET_POINT_ON_LINE start direction fraction)
    let line  :=
      GET_READOUT weights start + fraction * GET_READOUT weights direction
    along = line := by
  unfold_named_pieces
  simp only [GET_READOUT, GET_POINT_ON_LINE, mul_add, Finset.sum_add_distrib,
    Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun position _ => by ring

/-- A ReLU layer along a line is a network of one variable with the same
units, and a constant. -/
theorem relu_layer_along_a_line_is_a_shallow_network
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    (fraction : ℝ) :
    let unit_slope     := fun unit => GET_READOUT (weights unit) direction
    let unit_bias      :=
      fun unit => GET_READOUT (weights unit) start + biases unit
    let layer_output   := GET_RELU_LAYER gains weights biases output_bias
      (GET_POINT_ON_LINE start direction fraction)
    let network_output := EVALUATE_SHALLOW_NETWORK Finset.univ gains
      unit_slope unit_bias fraction
    layer_output = output_bias + network_output := by
  unfold_named_pieces
  simp only [GET_RELU_LAYER, EVALUATE_SHALLOW_NETWORK,
    readout_along_a_line_is_a_straight_line]
  congr 1
  refine Finset.sum_congr rfl fun unit _ => ?_
  congr 2
  ring


/-! ## Part 1: the units that a product of two inputs needs -/

section Stretches

variable {Index : Type*}

/-- **A network with no kink inside a stretch is a straight line on it.** The
units whose slope is not zero have no kink strictly inside, and a constant
changes nothing. -/
theorem network_with_no_kink_inside_is_a_straight_line
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    (output_bias : ℝ)
    {left : ℝ}
    {right : ℝ}
    (left_lt_right : left < right)
    (no_kink_inside : ∀ unit ∈ units, unit_slope unit ≠ 0 →
      ∀ crossing, left < crossing → crossing < right →
        unit_slope unit * crossing + unit_bias unit ≠ 0) :
    let network_with_bias := fun input =>
      output_bias
        + EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias input
    IS_AFFINE_ON network_with_bias (Set.Icc left right) := by
  unfold_named_pieces
  have sum_is_line : IS_AFFINE_ON
      (fun input => ∑ unit ∈ units,
        unit_gain unit * max (unit_slope unit * input + unit_bias unit) 0)
      (Set.Icc left right) := by
    refine sum_of_straight_lines_is_a_straight_line units
      (fun unit input =>
        unit_gain unit * max (unit_slope unit * input + unit_bias unit) 0)
      (fun unit unit_in_units => ?_)
    refine IS_AFFINE_ON.const_mul
      (model := fun input => max (unit_slope unit * input + unit_bias unit) 0)
      (unit_gain unit) ?_
    by_cases slope_is_zero : unit_slope unit = 0
    · exact ⟨0, max (unit_bias unit) 0, fun input _ => by
        simp [slope_is_zero]⟩
    · exact relu_unit_is_straight_away_from_its_kink left_lt_right
        (no_kink_inside unit unit_in_units slope_is_zero)
  obtain ⟨slope, intercept, line_formula⟩ := sum_is_line
  refine ⟨slope, output_bias + intercept, fun input input_in_stretch => ?_⟩
  show output_bias + ∑ unit ∈ units,
      unit_gain unit * max (unit_slope unit * input + unit_bias unit) 0
    = slope * input + (output_bias + intercept)
  have formula := line_formula input input_in_stretch
  simp only at formula
  rw [formula]
  ring

/-- **Some stretch of an even cut has no kink.** Cut `[0, stretch_count *
stretch_length]` into `stretch_count` equal stretches. If there are fewer
units than stretches, some stretch has no kink of any unit strictly inside. -/
theorem some_stretch_of_an_even_cut_has_no_kink
    (units : Finset Index)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {stretch_count : ℕ}
    {stretch_length : ℝ}
    (stretch_length_pos : 0 < stretch_length)
    (fewer_units_than_stretches : units.card < stretch_count) :
    ∃ stretch < stretch_count, ∀ unit ∈ units, unit_slope unit ≠ 0 →
      ∀ crossing, stretch * stretch_length < crossing →
        crossing < (stretch + 1) * stretch_length →
          unit_slope unit * crossing + unit_bias unit ≠ 0 := by
  by_contra every_stretch_has_a_kink
  push Not at every_stretch_has_a_kink
  obtain ⟨first_unit, -⟩ :=
    every_stretch_has_a_kink 0 (by omega)
  have : Nonempty Index := ⟨first_unit⟩
  -- Every stretch has a unit with its kink inside; the units are different.
  choose! kink_unit kink_unit_spec using every_stretch_has_a_kink
  have kink_unit_injective :
      Set.InjOn kink_unit (Finset.range stretch_count : Set ℕ) := by
    intro stretch stretch_in_range other_stretch other_in_range same_unit
    obtain ⟨-, slope_ne_zero, crossing, after_left, before_right,
        crossing_is_kink⟩ :=
      kink_unit_spec stretch (Finset.mem_range.mp stretch_in_range)
    obtain ⟨-, -, other_crossing, other_after_left, other_before_right,
        other_crossing_is_kink⟩ :=
      kink_unit_spec other_stretch (Finset.mem_range.mp other_in_range)
    rw [← same_unit] at other_crossing_is_kink
    have same_crossing : crossing = other_crossing :=
      mul_left_cancel₀ slope_ne_zero (by linarith)
    by_contra stretches_differ
    rcases Nat.lt_or_gt_of_ne stretches_differ with first | second
    · have next_stretch : ((stretch : ℝ) + 1) ≤ other_stretch := by
        exact_mod_cast first
      nlinarith
    · have next_stretch : ((other_stretch : ℝ) + 1) ≤ stretch := by
        exact_mod_cast second
      nlinarith
  have too_many : (Finset.range stretch_count).card ≤ units.card :=
    Finset.card_le_card_of_injOn kink_unit
      (fun stretch stretch_in_range =>
        (kink_unit_spec stretch (Finset.mem_range.mp stretch_in_range)).1)
      kink_unit_injective
  rw [Finset.card_range] at too_many
  omega

end Stretches

/-- The direction that moves two inputs together: a `1` at `first` and a `1`
at `second`. -/
def GET_DIAGONAL_DIRECTION
    {input_count : ℕ}
    (first : Fin input_count)
    (second : Fin input_count) : Fin input_count → ℝ :=
  Pi.single first 1 + Pi.single second 1

/-- Along the diagonal from zero, the two inputs both equal the fraction, and
every input is between 0 and the fraction. -/
theorem diagonal_point_has_both_inputs_equal_to_the_fraction
    {input_count : ℕ}
    {first : Fin input_count}
    {second : Fin input_count}
    (positions_differ : first ≠ second)
    (fraction : ℝ) :
    let zero_start : Fin input_count → ℝ := 0
    let diagonal_point := GET_POINT_ON_LINE zero_start
      (GET_DIAGONAL_DIRECTION first second) fraction
    let both_equal_fraction :=
      diagonal_point first = fraction ∧ diagonal_point second = fraction
    let every_input_is_zero_or_fraction :=
      ∀ position, diagonal_point position = 0
        ∨ diagonal_point position = fraction
    both_equal_fraction ∧ every_input_is_zero_or_fraction := by
  unfold_named_pieces
  refine ⟨⟨?_, ?_⟩, fun position => ?_⟩
  · simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, positions_differ]
  · simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, positions_differ.symm]
  · by_cases is_first : position = first
    · right
      simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, is_first,
        positions_differ]
    · by_cases is_second : position = second
      · right
        simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, is_second,
          positions_differ.symm]
      · left
        simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, is_first, is_second]

/-- **A ReLU layer needs more units as the error falls.** Take a layer with
one hidden layer of `unit_count` ReLU units, any real weights, biases and
gains, and an output bias. If on the box where every input is within
`box_size` of zero it is within `tolerance` of `input first * input second`
(two different inputs), then `box_size ^ 2 <= 8 * tolerance * (unit_count +
1) ^ 2`. -/
theorem relu_layer_needs_more_units_as_the_error_falls
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {first : Fin input_count}
    {second : Fin input_count}
    (positions_differ : first ≠ second)
    {box_size : ℝ}
    {tolerance : ℝ}
    (box_size_pos : 0 < box_size)
    (is_within_on_the_box : ∀ input : Fin input_count → ℝ,
      (∀ position, |input position| ≤ box_size) →
        |GET_RELU_LAYER gains weights biases output_bias input
          - input first * input second| ≤ tolerance) :
    let box_area := box_size ^ 2
    let error_room := 8 * tolerance * ((unit_count : ℝ) + 1) ^ 2  -- plain-English page, Part 1, steps 2 to 4
    box_area ≤ error_room := by
  unfold_named_pieces
  have stretch_count_pos : (0 : ℝ) < (unit_count : ℝ) + 1 := by positivity
  set stretch_length : ℝ := box_size / ((unit_count : ℝ) + 1)
    with stretch_length_def
  have stretch_length_pos : 0 < stretch_length := by positivity
  -- Some stretch of `[0, box_size]` has no kink inside.
  obtain ⟨stretch, stretch_lt, no_kink_inside⟩ :=
    some_stretch_of_an_even_cut_has_no_kink
      (Finset.univ : Finset (Fin unit_count))
      (fun unit => GET_READOUT (weights unit)
        (GET_DIAGONAL_DIRECTION first second))
      (fun unit => GET_READOUT (weights unit) 0 + biases unit)
      (stretch_count := unit_count + 1) stretch_length_pos
      (by simp)
  set left : ℝ := stretch * stretch_length with left_def
  set right : ℝ := (stretch + 1) * stretch_length with right_def
  have left_lt_right : left < right := by
    rw [left_def, right_def]; nlinarith
  have stretch_le : (stretch : ℝ) + 1 ≤ (unit_count : ℝ) + 1 := by
    exact_mod_cast Nat.succ_le_of_lt stretch_lt
  have right_le_box : right ≤ box_size := by
    rw [right_def, stretch_length_def]
    rw [mul_div_assoc', div_le_iff₀ stretch_count_pos]
    nlinarith
  have left_nonneg : 0 ≤ left := by positivity
  have network_is_line := network_with_no_kink_inside_is_a_straight_line
    (Finset.univ : Finset (Fin unit_count)) gains
    (fun unit => GET_READOUT (weights unit)
      (GET_DIAGONAL_DIRECTION first second))
    (fun unit => GET_READOUT (weights unit) 0 + biases unit) output_bias
    left_lt_right no_kink_inside
  obtain ⟨line_slope, line_intercept, line_formula⟩ := network_is_line
  -- The layer along the diagonal is that network.
  have layer_on_diagonal : ∀ fraction : ℝ,
      GET_RELU_LAYER gains weights biases output_bias
          (GET_POINT_ON_LINE 0 (GET_DIAGONAL_DIRECTION first second) fraction)
        = output_bias + EVALUATE_SHALLOW_NETWORK Finset.univ gains
          (fun unit => GET_READOUT (weights unit)
            (GET_DIAGONAL_DIRECTION first second))
          (fun unit => GET_READOUT (weights unit) 0 + biases unit) fraction :=
    fun fraction => relu_layer_along_a_line_is_a_shallow_network gains weights
      biases output_bias 0 (GET_DIAGONAL_DIRECTION first second) fraction
  -- At a fraction in the box, the layer is within `tolerance` of its square.
  have close_to_square : ∀ fraction : ℝ,
      0 ≤ fraction → fraction ≤ box_size →
      |output_bias + EVALUATE_SHALLOW_NETWORK Finset.univ gains
          (fun unit => GET_READOUT (weights unit)
            (GET_DIAGONAL_DIRECTION first second))
          (fun unit => GET_READOUT (weights unit) 0 + biases unit) fraction
        - fraction ^ 2| ≤ tolerance := by
    intro fraction fraction_nonneg fraction_le
    obtain ⟨⟨first_is, second_is⟩, zero_or_fraction⟩ :=
      diagonal_point_has_both_inputs_equal_to_the_fraction positions_differ
        fraction
    have inside_box : ∀ position,
        |GET_POINT_ON_LINE 0 (GET_DIAGONAL_DIRECTION first second) fraction
          position| ≤ box_size := by
      intro position
      rcases zero_or_fraction position with is_zero | is_fraction
      · rw [is_zero, abs_zero]; exact box_size_pos.le
      · rw [is_fraction, abs_of_nonneg fraction_nonneg]; exact fraction_le
    have := is_within_on_the_box _ inside_box
    rw [layer_on_diagonal, first_is, second_is] at this
    simpa [sq] using this
  -- The three points of the stretch.
  have at_left := close_to_square left left_nonneg (by linarith)
  have at_right := close_to_square right (by linarith) right_le_box
  have at_middle := close_to_square ((left + right) / 2) (by linarith)
    (by linarith)
  have formula_left := line_formula left ⟨le_rfl, left_lt_right.le⟩
  have formula_right := line_formula right ⟨left_lt_right.le, le_rfl⟩
  have formula_middle := line_formula ((left + right) / 2)
    ⟨by linarith, by linarith⟩
  simp only at formula_left formula_right formula_middle
  rw [formula_left] at at_left
  rw [formula_right] at at_right
  rw [formula_middle] at at_middle
  rw [abs_le] at at_left at_right at_middle
  have gap_squared : (right - left) ^ 2 ≤ 8 * tolerance := by
    nlinarith [at_left.1, at_left.2, at_right.1, at_right.2, at_middle.1,
      at_middle.2]
  have gap_is_length : right - left = stretch_length := by
    rw [left_def, right_def]; ring
  rw [gap_is_length, stretch_length_def, div_pow] at gap_squared
  rw [div_le_iff₀ (by positivity)] at gap_squared
  nlinarith


/-- No ReLU layer with one hidden layer is exactly `input first * input
second` on a box that has any size: some error is left, whatever the number
of units. -/
theorem relu_layer_is_never_exactly_a_product
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {first : Fin input_count}
    {second : Fin input_count}
    (positions_differ : first ≠ second)
    {box_size : ℝ}
    (box_size_pos : 0 < box_size) :
    let is_exactly_a_product := ∀ input : Fin input_count → ℝ,
      (∀ position, |input position| ≤ box_size) →
        GET_RELU_LAYER gains weights biases output_bias input
          = input first * input second
    ¬ is_exactly_a_product := by
  unfold_named_pieces
  intro is_exact
  have room := relu_layer_needs_more_units_as_the_error_falls gains weights
    biases output_bias positions_differ box_size_pos (tolerance := 0)
    (fun input inside => by rw [is_exact input inside]; simp)
  simp only [mul_zero, zero_mul] at room
  nlinarith

/-- **The units needed are unbounded.** Whatever number `unit_bound` of units
you allow, there is an error below which a ReLU layer with that many units, or
fewer, cannot be within that error of `input first * input second` on the
box. -/
theorem units_needed_are_unbounded_as_the_error_falls
    {input_count : ℕ}
    {first : Fin input_count}
    {second : Fin input_count}
    (positions_differ : first ≠ second)
    {box_size : ℝ}
    (box_size_pos : 0 < box_size)
    (unit_bound : ℕ) :
    ∃ tolerance : ℝ, 0 < tolerance ∧
      ∀ (unit_count : ℕ)
        (gains : Fin unit_count → ℝ)
        (weights : Fin unit_count → Fin input_count → ℝ)
        (biases : Fin unit_count → ℝ)
        (output_bias : ℝ),
      (∀ input : Fin input_count → ℝ,
        (∀ position, |input position| ≤ box_size) →
        |GET_RELU_LAYER gains weights biases output_bias input
          - input first * input second| ≤ tolerance) →
      unit_bound < unit_count := by
  -- Small enough that `8 * tolerance * (unit_bound + 1) ^ 2` is only half of
  -- `box_size ^ 2`.
  refine ⟨box_size ^ 2 / (16 * ((unit_bound : ℝ) + 1) ^ 2), by positivity,
    ?_⟩
  intro unit_count gains weights biases output_bias is_within
  have room := relu_layer_needs_more_units_as_the_error_falls gains weights
    biases output_bias positions_differ box_size_pos is_within
  by_contra not_more
  push Not at not_more
  have count_le : (unit_count : ℝ) + 1 ≤ (unit_bound : ℝ) + 1 := by
    exact_mod_cast Nat.succ_le_succ not_more
  have count_pos : (0 : ℝ) < (unit_count : ℝ) + 1 := by positivity
  have bound_pos : (0 : ℝ) < (unit_bound : ℝ) + 1 := by positivity
  have squares_le :
      ((unit_count : ℝ) + 1) ^ 2 ≤ ((unit_bound : ℝ) + 1) ^ 2 :=
    pow_le_pow_left₀ count_pos.le count_le 2
  have box_pos : 0 < box_size ^ 2 := by positivity
  have step : 8 * (box_size ^ 2 / (16 * ((unit_bound : ℝ) + 1) ^ 2))
      * ((unit_count : ℝ) + 1) ^ 2 ≤ box_size ^ 2 / 2 := by
    rw [show 8 * (box_size ^ 2 / (16 * ((unit_bound : ℝ) + 1) ^ 2))
        * ((unit_count : ℝ) + 1) ^ 2
      = box_size ^ 2 / 2 * (((unit_count : ℝ) + 1) ^ 2
        / ((unit_bound : ℝ) + 1) ^ 2) by field_simp; ring]
    have ratio_le : ((unit_count : ℝ) + 1) ^ 2 / ((unit_bound : ℝ) + 1) ^ 2
        ≤ 1 := (div_le_one (by positivity)).mpr squares_le
    nlinarith
  linarith


/-! ## Part 2: the most squiggles per parameter -/

/-- **A ReLU layer makes at most one squiggle more than it has units.** Along
any line, if the layer makes `squiggle_count` squiggles then
`squiggle_count <= unit_count + 1`. -/
theorem relu_layer_makes_at_most_unit_count_plus_one_squiggles
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (fun fraction => GET_RELU_LAYER gains weights biases output_bias
        (GET_POINT_ON_LINE start direction fraction))
      checkpoints level squiggle_count) :
    squiggle_count ≤ unit_count + 1 := by
  obtain ⟨checkpoints_increase, is_low_at_even, is_high_at_odd⟩ :=
    makes_squiggles
  have layer_formula := relu_layer_along_a_line_is_a_shallow_network gains
    weights biases output_bias start direction
  have units_needed := one_unit_per_crossing_less_one
    (Finset.univ : Finset (Fin unit_count)) gains
    (fun unit => GET_READOUT (weights unit) direction)
    (fun unit => GET_READOUT (weights unit) start + biases unit)
    checkpoints_increase (level := level - output_bias)
    (step_count := squiggle_count)
    (fun i i_le i_even => by
      have := is_low_at_even i i_le i_even
      simp only [layer_formula] at this
      linarith)
    (fun i i_le i_odd => by
      have := is_high_at_odd i i_le i_odd
      simp only [layer_formula] at this
      linarith)
  simp only [Finset.card_univ, Fintype.card_fin] at units_needed
  omega

/-- **Squiggles per parameter for a ReLU layer.** If a ReLU layer makes
`squiggle_count` squiggles along a line, it has at least `(squiggle_count - 1)
* (input_count + 2) + 1` parameters. -/
theorem relu_layer_squiggles_need_parameters
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (fun fraction => GET_RELU_LAYER gains weights biases output_bias
        (GET_POINT_ON_LINE start direction fraction))
      checkpoints level squiggle_count) :
    (squiggle_count - 1) * (input_count + 2) + 1
      ≤ GET_RELU_PARAMETER_COUNT input_count unit_count := by
  have count_le := relu_layer_makes_at_most_unit_count_plus_one_squiggles gains
    weights biases output_bias start direction makes_squiggles
  unfold GET_RELU_PARAMETER_COUNT
  have : squiggle_count - 1 ≤ unit_count := by omega
  have := Nat.mul_le_mul_right (input_count + 2) this
  omega

/-- A quadratic is below, above, below and above a level at four increasing
inputs only if it is not a quadratic: it makes at most two squiggles. -/
theorem quadratic_makes_at_most_two_squiggles
    (quadratic_term : ℝ)
    (linear_term : ℝ)
    (constant_term : ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (fun fraction => quadratic_term * fraction ^ 2
        + linear_term * fraction + constant_term)
      checkpoints level squiggle_count) :
    squiggle_count ≤ 2 := by
  by_contra more_than_two
  push Not at more_than_two
  obtain ⟨increasing, is_low_at_even, is_high_at_odd⟩ := makes_squiggles
  have low_0 := is_low_at_even 0 (by omega) (by decide)
  have high_1 := is_high_at_odd 1 (by omega) (by decide)
  have low_2 := is_low_at_even 2 (by omega) (by decide)
  have high_3 := is_high_at_odd 3 (by omega) (by decide)
  simp only at low_0 high_1 low_2 high_3
  have order_01 : checkpoints 0 < checkpoints 1 := increasing (by omega)
  have order_12 : checkpoints 1 < checkpoints 2 := increasing (by omega)
  have order_23 : checkpoints 2 < checkpoints 3 := increasing (by omega)
  set point_0 := checkpoints 0
  set point_1 := checkpoints 1
  set point_2 := checkpoints 2
  set point_3 := checkpoints 3
  -- The slope of a quadratic between two points `p` and `q` is
  -- `quadratic_term * (p + q) + linear_term`.
  have slope_01 : 0 < quadratic_term * (point_0 + point_1) + linear_term := by
    have : 0 < (point_1 - point_0)
        * (quadratic_term * (point_0 + point_1) + linear_term) := by
      nlinarith
    exact (mul_pos_iff_of_pos_left (by linarith)).mp this
  have slope_12 : quadratic_term * (point_1 + point_2) + linear_term < 0 := by
    have : (point_2 - point_1)
        * (quadratic_term * (point_1 + point_2) + linear_term) < 0 := by
      nlinarith
    by_contra not_neg
    push Not at not_neg
    have := mul_nonneg (sub_nonneg.mpr order_12.le) not_neg
    linarith
  have slope_23 : 0 < quadratic_term * (point_2 + point_3) + linear_term := by
    have : 0 < (point_3 - point_2)
        * (quadratic_term * (point_2 + point_3) + linear_term) := by
      nlinarith
    exact (mul_pos_iff_of_pos_left (by linarith)).mp this
  have term_neg : quadratic_term < 0 := by
    have : quadratic_term * (point_2 - point_0) < 0 := by nlinarith
    by_contra not_neg
    push Not at not_neg
    have := mul_nonneg not_neg (sub_nonneg.mpr (order_01.trans order_12).le)
    linarith
  have term_pos : 0 < quadratic_term := by
    have : 0 < quadratic_term * (point_3 - point_1) := by nlinarith
    exact (mul_pos_iff_of_pos_right (by linarith)).mp this
  linarith


/-- **A bilinear layer along a line is a quadratic.** Every readout is a
straight line in the fraction, a product of two is a quadratic, and a sum of
quadratics is one. So the number of units does not raise the degree. -/
theorem bilinear_layer_along_a_line_is_a_quadratic
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (gate_biases : Fin unit_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ)
    (value_biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ) :
    ∃ quadratic_term linear_term constant_term : ℝ,
      ∀ fraction : ℝ,
        GET_GATED_LAYER id gains gate_weights gate_biases value_weights
            value_biases output_bias
            (GET_POINT_ON_LINE start direction fraction)
          = quadratic_term * fraction ^ 2 + linear_term * fraction
            + constant_term := by
  -- The slope and offset of the gate and of the value of each unit.
  set gate_slope := fun unit => GET_READOUT (gate_weights unit) direction
  set gate_offset := fun unit =>
    GET_READOUT (gate_weights unit) start + gate_biases unit
  set value_slope := fun unit => GET_READOUT (value_weights unit) direction
  set value_offset := fun unit =>
    GET_READOUT (value_weights unit) start + value_biases unit
  refine ⟨∑ unit, gains unit * (gate_slope unit * value_slope unit),
    ∑ unit, gains unit * (gate_slope unit * value_offset unit
      + gate_offset unit * value_slope unit),
    output_bias + ∑ unit, gains unit * (gate_offset unit * value_offset unit),
    fun fraction => ?_⟩
  simp only [GET_GATED_LAYER, id, readout_along_a_line_is_a_straight_line]
  rw [Finset.sum_mul, Finset.sum_mul]
  have unit_formula : ∀ unit : Fin unit_count,
      gains unit * ((GET_READOUT (gate_weights unit) start
          + fraction * GET_READOUT (gate_weights unit) direction
          + gate_biases unit)
        * (GET_READOUT (value_weights unit) start
          + fraction * GET_READOUT (value_weights unit) direction
          + value_biases unit))
      = gains unit * (gate_slope unit * value_slope unit) * fraction ^ 2
        + gains unit * (gate_slope unit * value_offset unit
          + gate_offset unit * value_slope unit) * fraction
        + gains unit * (gate_offset unit * value_offset unit) := by
    intro unit
    simp only [gate_slope, gate_offset, value_slope, value_offset]
    ring
  simp only [unit_formula, Finset.sum_add_distrib]
  ring

/-- **A bilinear layer makes at most two squiggles**, along any line and with
any number of units and any input size. -/
theorem bilinear_layer_makes_at_most_two_squiggles
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (gate_biases : Fin unit_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ)
    (value_biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (fun fraction => GET_GATED_LAYER id gains gate_weights gate_biases
        value_weights value_biases output_bias
        (GET_POINT_ON_LINE start direction fraction))
      checkpoints level squiggle_count) :
    squiggle_count ≤ 2 := by
  obtain ⟨quadratic_term, linear_term, constant_term, is_quadratic⟩ :=
    bilinear_layer_along_a_line_is_a_quadratic gains gate_weights gate_biases
      value_weights value_biases output_bias start direction
  refine quadratic_makes_at_most_two_squiggles quadratic_term linear_term
    constant_term (checkpoints := checkpoints) (level := level) ?_
  obtain ⟨increasing, is_low_at_even, is_high_at_odd⟩ := makes_squiggles
  refine ⟨increasing, fun i i_le i_even => ?_, fun i i_le i_odd => ?_⟩
  · have := is_low_at_even i i_le i_even
    simp only [is_quadratic] at this
    exact this
  · have := is_high_at_odd i i_le i_odd
    simp only [is_quadratic] at this
    exact this


/-- The swish is within one of the ReLU, at every input: the gap is
`|input| / (1 + exp |input|)`, and `exp amount` is more than `amount`. -/
theorem swish_is_within_one_of_relu
    (input : ℝ) :
    let gap := |GET_SWISH input - max input 0|
    gap ≤ 1 := by
  unfold_named_pieces
  -- For `amount >= 0`, `amount * sigmoid (-amount)
  -- = amount / (1 + exp amount)` is at most 1.
  have small : ∀ amount : ℝ, 0 ≤ amount →
      amount * sigmoid (-amount) ≤ 1 := by
    intro amount amount_nonneg
    rw [sigmoid_def, neg_neg]
    have exp_big : amount + 1 ≤ exp amount := add_one_le_exp amount
    rw [← div_eq_mul_inv, div_le_one (by positivity)]
    linarith
  unfold GET_SWISH
  rcases le_total 0 input with nonneg | nonpos
  · rw [max_eq_left nonneg]
    have : input * sigmoid input - input = -(input * sigmoid (-input)) := by
      rw [sigmoid_neg]; ring
    rw [this, abs_neg, abs_of_nonneg (mul_nonneg nonneg (sigmoid_pos _).le)]
    exact small input nonneg
  · rw [max_eq_right nonpos]
    have : input * sigmoid input - 0 = -((-input) * sigmoid (-(-input))) := by
      rw [neg_neg]; ring
    rw [this, abs_neg,
      abs_of_nonneg (mul_nonneg (neg_nonneg.mpr nonpos) (sigmoid_pos _).le)]
    exact small (-input) (neg_nonneg.mpr nonpos)

/-- A scaled swish, `swish (scale * input) / scale`, is within `1 / scale` of
the ReLU of `input`. -/
theorem scaled_swish_is_within_one_over_scale_of_relu
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (input : ℝ) :
    let scaled_swish := GET_SWISH (scale * input) / scale
    |scaled_swish - max input 0| ≤ 1 / scale := by
  unfold_named_pieces
  have within := swish_is_within_one_of_relu (scale * input)
  simp only at within
  have scaled_max : max (scale * input) 0 = scale * max input 0 := by
    rw [mul_max_of_nonneg _ _ scale_pos.le, mul_zero]
  rw [scaled_max] at within
  have : GET_SWISH (scale * input) / scale - max input 0
      = (GET_SWISH (scale * input) - scale * max input 0) / scale := by
    field_simp
  rw [this, abs_div, abs_of_pos scale_pos]
  exact div_le_div_of_nonneg_right within scale_pos.le

/-- **A SwiGLU layer follows a ReLU layer.** For every scale there is a
SwiGLU layer with the same number of units that is within `(sum of the sizes of
the gains) / scale` of the ReLU layer at every input. -/
theorem swiglu_layer_follows_relu_layer
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (input : Fin input_count → ℝ) :
    let gate_weights := fun unit position => scale * weights unit position
    let gate_biases := fun unit => scale * biases unit
    let no_value_weights : Fin unit_count → Fin input_count → ℝ :=
      fun _ _ => 0
    let value_biases := fun _ : Fin unit_count => 1 / scale  -- the value is the constant `1 / scale`
    let swiglu_output := GET_GATED_LAYER GET_SWISH gains gate_weights
      gate_biases no_value_weights value_biases output_bias input
    let relu_output := GET_RELU_LAYER gains weights biases output_bias input
    |swiglu_output - relu_output| ≤ (∑ unit, |gains unit|) / scale := by
  unfold_named_pieces
  have readout_scales : ∀ (unit_weights : Fin input_count → ℝ),
      GET_READOUT (fun position => scale * unit_weights position) input
        = scale * GET_READOUT unit_weights input := by
    intro unit_weights
    simp only [GET_READOUT, Finset.mul_sum]
    exact Finset.sum_congr rfl fun position _ => by ring
  have zero_readout : GET_READOUT (fun (_ : Fin input_count) => (0 : ℝ))
      input = 0 := by simp [GET_READOUT]
  simp only [GET_GATED_LAYER, GET_RELU_LAYER, readout_scales, zero_readout,
    zero_add, ← mul_add]
  rw [add_sub_add_left_eq_sub, ← Finset.sum_sub_distrib, Finset.sum_div]
  refine (Finset.abs_sum_le_sum_abs _ _).trans
    (Finset.sum_le_sum fun unit _ => ?_)
  have scaled := scaled_swish_is_within_one_over_scale_of_relu scale_pos
    (GET_READOUT (weights unit) input + biases unit)
  simp only at scaled
  rw [← mul_sub, abs_mul]
  calc |gains unit| * |GET_SWISH (scale * (GET_READOUT (weights unit) input
          + biases unit)) * (1 / scale)
        - max (GET_READOUT (weights unit) input + biases unit) 0|
      ≤ |gains unit| * (1 / scale) := by
        gcongr
        simpa [div_eq_mul_inv] using scaled
    _ = |gains unit| / scale := by ring


/-- **Squiggles survive a small change.** If `model` makes `squiggle_count`
squiggles, there is a margin such that every `other_model` within the margin
of it at the checkpoints makes them too. -/
theorem squiggles_survive_a_small_change
    {model : RealFunction}
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES model checkpoints level squiggle_count) :
    ∃ margin : ℝ, 0 < margin ∧ ∀ other_model : RealFunction,
      (∀ i ≤ squiggle_count,
        |other_model (checkpoints i) - model (checkpoints i)| < margin) →
      MAKES_SQUIGGLES other_model checkpoints level squiggle_count := by
  obtain ⟨increasing, is_low_at_even, is_high_at_odd⟩ := makes_squiggles
  -- The distance of the model from the level at each checkpoint.
  let distance_from_level := fun i => |model (checkpoints i) - level|
  have nonempty_checkpoints : (Finset.range (squiggle_count + 1)).Nonempty :=
    ⟨0, Finset.mem_range.mpr (Nat.succ_pos _)⟩
  have distance_pos : ∀ i ∈ Finset.range (squiggle_count + 1),
      0 < distance_from_level i := by
    intro i i_in_range
    have i_le : i ≤ squiggle_count :=
      Nat.lt_succ_iff.mp (Finset.mem_range.mp i_in_range)
    by_cases i_even : Even i
    · have := is_low_at_even i i_le i_even
      exact abs_pos.mpr (sub_ne_zero.mpr this.ne)
    · have := is_high_at_odd i i_le i_even
      exact abs_pos.mpr (sub_ne_zero.mpr this.ne')
  refine ⟨(Finset.range (squiggle_count + 1)).inf' nonempty_checkpoints
      distance_from_level,
    (Finset.lt_inf'_iff nonempty_checkpoints).mpr distance_pos, ?_⟩
  intro other_model is_close
  have margin_le : ∀ i ≤ squiggle_count,
      (Finset.range (squiggle_count + 1)).inf' nonempty_checkpoints
        distance_from_level ≤ distance_from_level i := fun i i_le =>
    Finset.inf'_le _ (Finset.mem_range.mpr (Nat.lt_succ_of_le i_le))
  refine ⟨increasing, fun i i_le i_even => ?_, fun i i_le i_odd => ?_⟩
  · have low := is_low_at_even i i_le i_even
    have close := is_close i i_le
    have margin := margin_le i i_le
    simp only [distance_from_level] at margin
    rw [abs_of_neg (by linarith)] at margin
    rw [abs_lt] at close
    linarith
  · have high := is_high_at_odd i i_le i_odd
    have close := is_close i i_le
    have margin := margin_le i i_le
    simp only [distance_from_level] at margin
    rw [abs_of_pos (by linarith)] at margin
    rw [abs_lt] at close
    linarith

/-- **Following a target makes its squiggles.** A target that is `margin`
below the level at the even checkpoints and `margin` above it at the odd
ones, and a model within less than `margin` of it at the checkpoints: the
model makes the same squiggles. -/
theorem following_a_target_makes_its_squiggles
    {model : RealFunction}
    {target : RealFunction}
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {margin : ℝ}
    {squiggle_count : ℕ}
    (checkpoints_increase : StrictMono checkpoints)
    (target_is_low_at_even : ∀ i ≤ squiggle_count, Even i →
      target (checkpoints i) + margin ≤ level)
    (target_is_high_at_odd : ∀ i ≤ squiggle_count, ¬ Even i →
      level + margin ≤ target (checkpoints i))
    (model_follows_target : ∀ i ≤ squiggle_count,
      |model (checkpoints i) - target (checkpoints i)| < margin) :
    MAKES_SQUIGGLES model checkpoints level squiggle_count := by
  refine ⟨checkpoints_increase, fun i i_le i_even => ?_,
    fun i i_le i_odd => ?_⟩
  · have := abs_lt.mp (model_follows_target i i_le)
    have := target_is_low_at_even i i_le i_even
    linarith [(abs_lt.mp (model_follows_target i i_le)).2]
  · have := target_is_high_at_odd i i_le i_odd
    linarith [(abs_lt.mp (model_follows_target i i_le)).1]

/-- **A SwiGLU layer makes the squiggles of a ReLU layer.** If a ReLU layer
makes `squiggle_count` squiggles along a line, there is a SwiGLU layer with
the same number of units, the same gains and the same output bias that makes
them too. -/
theorem swiglu_layer_makes_the_squiggles_of_a_relu_layer
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (relu_makes_squiggles : MAKES_SQUIGGLES
      (fun fraction => GET_RELU_LAYER gains weights biases output_bias
        (GET_POINT_ON_LINE start direction fraction))
      checkpoints level squiggle_count) :
    ∃ (gate_weights : Fin unit_count → Fin input_count → ℝ)
      (gate_biases : Fin unit_count → ℝ)
      (value_weights : Fin unit_count → Fin input_count → ℝ)
      (value_biases : Fin unit_count → ℝ),
    MAKES_SQUIGGLES
      (fun fraction => GET_GATED_LAYER GET_SWISH gains gate_weights
        gate_biases value_weights value_biases output_bias
        (GET_POINT_ON_LINE start direction fraction))
      checkpoints level squiggle_count := by
  obtain ⟨margin, margin_pos, survives⟩ :=
    squiggles_survive_a_small_change relu_makes_squiggles
  -- A scale large enough that the two layers differ by less than the margin.
  set gain_size : ℝ := ∑ unit, |gains unit| with gain_size_def
  have gain_size_nonneg : 0 ≤ gain_size :=
    Finset.sum_nonneg fun unit _ => abs_nonneg _
  set scale : ℝ := 2 * (gain_size + 1) / margin with scale_def
  have scale_pos : 0 < scale := by positivity
  refine ⟨fun unit position => scale * weights unit position,
    fun unit => scale * biases unit, fun _ _ => 0, fun _ => 1 / scale,
    survives _ fun i i_le => ?_⟩
  have close := swiglu_layer_follows_relu_layer gains weights biases output_bias
    scale_pos (GET_POINT_ON_LINE start direction (checkpoints i))
  simp only at close
  refine lt_of_le_of_lt close ?_
  rw [div_lt_iff₀ scale_pos, scale_def]
  have : gain_size < margin * (2 * (gain_size + 1) / margin) := by
    rw [mul_div_cancel₀ _ margin_pos.ne']
    linarith
  exact this


/-! ## A saw: `unit_count` ReLU units make `unit_count` squiggles -/

/-- The gain of the unit number `index` of a saw: `1` for the first and
`2 * (-1) ^ index` for the others. The saw has slope `1, -1, 1, -1, ...` between
the kinks.
Python: `1 if index == 0 else 2 * (-1) ** index`. -/
def GET_SAW_GAIN
    (index : ℕ) : ℝ :=
  if index = 0 then 1 else 2 * (-1) ^ index

/-- The gains of the first `count + 1` units of a saw add up to `1` when
`count` is even and to `-1` when it is odd. -/
theorem saw_gains_add_up_to_plus_or_minus_one
    (count : ℕ) :
    let gain_total := ∑ index ∈ Finset.range (count + 1), GET_SAW_GAIN index
    gain_total = if Even count then 1 else -1 := by
  unfold_named_pieces
  induction count with
  | zero => simp [GET_SAW_GAIN]
  | succ count previous =>
    rw [Finset.sum_range_succ, previous]
    have next_gain : GET_SAW_GAIN (count + 1) = 2 * (-1) ^ (count + 1) := by
      simp [GET_SAW_GAIN]
    rw [next_gain]
    by_cases count_even : Even count
    · have next_odd : ¬ Even (count + 1) := by
        rw [Nat.even_add_one]; exact not_not.mpr count_even
      simp [count_even, next_odd, pow_succ, count_even.neg_one_pow]
      norm_num
    · have next_even : Even (count + 1) := by
        rw [Nat.even_add_one]; exact count_even
      simp [count_even, next_even, pow_succ,
        (Nat.not_even_iff_odd.mp count_even).neg_one_pow]
      norm_num

/-- **The saw takes the values 0 and 1 in turn.** At the whole number `count`
the saw `sum of GET_SAW_GAIN index * max (count - index) 0` is `0` if `count` is
even and `1` if it is odd. -/
theorem saw_alternates_between_zero_and_one
    (count : ℕ) :
    let saw_value := ∑ index ∈ Finset.range count,
      GET_SAW_GAIN index * ((count : ℝ) - index)
    saw_value = if Even count then 0 else 1 := by
  unfold_named_pieces
  induction count with
  | zero => simp
  | succ count previous =>
    have shift : ∑ index ∈ Finset.range (count + 1),
          GET_SAW_GAIN index * (((count + 1 : ℕ) : ℝ) - index)
        = ∑ index ∈ Finset.range count,
          GET_SAW_GAIN index * ((count : ℝ) - index)
          + ∑ index ∈ Finset.range (count + 1), GET_SAW_GAIN index := by
      rw [Finset.sum_range_succ (fun index =>
          GET_SAW_GAIN index * (((count + 1 : ℕ) : ℝ) - index)),
        Finset.sum_range_succ (fun index => GET_SAW_GAIN index)]
      have : ∑ index ∈ Finset.range count,
          GET_SAW_GAIN index * (((count + 1 : ℕ) : ℝ) - index)
          = ∑ index ∈ Finset.range count,
            (GET_SAW_GAIN index * ((count : ℝ) - index)
              + GET_SAW_GAIN index) :=
        Finset.sum_congr rfl fun index _ => by push_cast; ring
      rw [this, Finset.sum_add_distrib]
      push_cast
      ring
    rw [shift, previous, saw_gains_add_up_to_plus_or_minus_one]
    by_cases count_even : Even count
    · have next_odd : ¬ Even (count + 1) := by
        rw [Nat.even_add_one]; exact not_not.mpr count_even
      simp [count_even, next_odd]
    · have next_even : Even (count + 1) := by
        rw [Nat.even_add_one]; exact count_even
      simp [count_even, next_even]


/-- **A saw of `unit_count` ReLU units takes the values 0 and 1 in turn** at
the points `0, 1 / steepness, 2 / steepness, ...` of the line along one
input, and so it makes `unit_count` squiggles of the level `1 / 2`. -/
theorem saw_layer_makes_unit_count_squiggles
    {input_count : ℕ}
    (position : Fin input_count)
    {steepness : ℝ}
    (steepness_pos : 0 < steepness)
    (unit_count : ℕ) :
    let gains := fun unit : Fin unit_count => GET_SAW_GAIN unit
    let weights := fun _ : Fin unit_count =>
      (Pi.single position steepness : Fin input_count → ℝ)
    let biases := fun unit : Fin unit_count => -(unit : ℝ)
    let no_start : Fin input_count → ℝ := 0
    let direction : Fin input_count → ℝ := Pi.single position 1
    let checkpoints := fun i : ℕ => (i : ℝ) / steepness
    let saw_output := fun fraction => GET_RELU_LAYER gains weights biases 0
      (GET_POINT_ON_LINE no_start direction fraction)
    let is_zero_then_one := ∀ i ≤ unit_count,
      saw_output (checkpoints i) = if Even i then 0 else 1
    let makes_the_squiggles :=
      MAKES_SQUIGGLES saw_output checkpoints (1 / 2) unit_count
    is_zero_then_one ∧ makes_the_squiggles := by
  unfold_named_pieces
  have values : ∀ i ≤ unit_count,
      GET_RELU_LAYER (fun unit : Fin unit_count => GET_SAW_GAIN unit)
        (fun _ : Fin unit_count =>
          (Pi.single position steepness : Fin input_count → ℝ))
        (fun unit : Fin unit_count => -(unit : ℝ)) 0
        (GET_POINT_ON_LINE (0 : Fin input_count → ℝ)
          (Pi.single position 1) ((i : ℝ) / steepness))
      = if Even i then 0 else 1 := by
    intro i i_le
    have readout_value :
        GET_READOUT (Pi.single position steepness : Fin input_count → ℝ)
          (GET_POINT_ON_LINE (0 : Fin input_count → ℝ)
            (Pi.single position 1) ((i : ℝ) / steepness)) = (i : ℝ) := by
      rw [readout_along_a_line_is_a_straight_line]
      simp [GET_READOUT, Pi.single_apply]
      field_simp
    simp only [GET_RELU_LAYER, readout_value, zero_add]
    rw [Fin.sum_univ_eq_sum_range (fun index =>
      GET_SAW_GAIN index * max ((i : ℝ) + -(index : ℝ)) 0) unit_count]
    rw [← saw_alternates_between_zero_and_one i]
    rw [← Finset.sum_subset (Finset.range_subset_range.mpr i_le)]
    · refine Finset.sum_congr rfl fun index index_in_range => ?_
      have index_lt := Finset.mem_range.mp index_in_range
      have : (index : ℝ) ≤ i := by exact_mod_cast index_lt.le
      rw [max_eq_left (by linarith)]
      ring_nf
    · intro index _ index_not_in
      have : i ≤ index := by simpa using index_not_in
      have : (i : ℝ) ≤ index := by exact_mod_cast this
      rw [max_eq_right (by linarith), mul_zero]
  refine ⟨values, ?_⟩
  refine ⟨?_, fun i i_le i_even => ?_, fun i i_le i_odd => ?_⟩
  · intro i other_i i_lt
    show (i : ℝ) / steepness < (other_i : ℝ) / steepness
    gcongr
  · beta_reduce
    rw [values i i_le]; simp [i_even]
  · beta_reduce
    rw [values i i_le]; simp [i_odd]; norm_num


/-! ## Part 3: the fewest parameters for a target with `k` squiggles -/

/-- **The tent zigzag makes `2 ^ layer_count` squiggles.** At the grid points
`i / 2 ^ layer_count` it is 0 for even `i` and 1 for odd `i`: it crosses the
level `1 / 2` between every two neighbours. -/
theorem tent_zigzag_makes_two_to_the_layers_squiggles
    (layer_count : ℕ) :
    let grid_point := fun i : ℕ => (i : ℝ) / 2 ^ layer_count
    let zigzag := fun input : ℝ => APPLY_TENT^[layer_count] input
    MAKES_SQUIGGLES zigzag grid_point (1 / 2) (2 ^ layer_count) := by
  unfold_named_pieces
  refine ⟨?_, fun i i_le i_even => ?_, fun i i_le i_odd => ?_⟩
  · intro i other_i i_lt
    show (i : ℝ) / 2 ^ layer_count < (other_i : ℝ) / 2 ^ layer_count
    gcongr
  · beta_reduce
    rw [tent_layers_zigzag_on_the_grid layer_count i i_le]
    simp [i_even]
  · beta_reduce
    rw [tent_layers_zigzag_on_the_grid layer_count i i_le]
    simp [i_odd]
    norm_num

/-- **Following the tent zigzag makes its squiggles.** A model within less
than one half of the zigzag at every grid point makes the `2 ^ layer_count`
squiggles. -/
theorem following_the_tent_zigzag_makes_its_squiggles
    (layer_count : ℕ)
    {model : RealFunction}
    (follows_zigzag : ∀ i : ℕ, i ≤ 2 ^ layer_count →
      |model ((i : ℝ) / 2 ^ layer_count)
        - APPLY_TENT^[layer_count] ((i : ℝ) / 2 ^ layer_count)| < 1 / 2) :
    MAKES_SQUIGGLES model (fun i : ℕ => (i : ℝ) / 2 ^ layer_count) (1 / 2)
      (2 ^ layer_count) := by
  refine following_a_target_makes_its_squiggles (margin := 1 / 2)
    (target := fun input : ℝ => APPLY_TENT^[layer_count] input) ?_ ?_ ?_
    follows_zigzag
  · intro i other_i i_lt
    show (i : ℝ) / 2 ^ layer_count < (other_i : ℝ) / 2 ^ layer_count
    gcongr
  · intro i i_le i_even
    rw [tent_layers_zigzag_on_the_grid layer_count i i_le]
    simp [i_even]
  · intro i i_le i_odd
    rw [tent_layers_zigzag_on_the_grid layer_count i i_le]
    simp [i_odd]
    norm_num

/-- **ReLU: at least these parameters.** A ReLU layer that follows the tent
zigzag of `layer_count` layers to within one half on its grid, along any line,
has at least `(2 ^ layer_count - 1) * (input_count + 2) + 1` parameters. -/
theorem relu_layer_following_the_tent_zigzag_needs_these_parameters
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    (layer_count : ℕ)
    (follows_zigzag : ∀ i : ℕ, i ≤ 2 ^ layer_count →
      |GET_RELU_LAYER gains weights biases output_bias
          (GET_POINT_ON_LINE start direction ((i : ℝ) / 2 ^ layer_count))
        - APPLY_TENT^[layer_count] ((i : ℝ) / 2 ^ layer_count)| < 1 / 2) :
    let parameters_needed := (2 ^ layer_count - 1) * (input_count + 2) + 1
    parameters_needed ≤ GET_RELU_PARAMETER_COUNT input_count unit_count := by
  unfold_named_pieces
  exact relu_layer_squiggles_need_parameters gains weights biases output_bias
    start direction
    (following_the_tent_zigzag_makes_its_squiggles layer_count follows_zigzag)

/-- **Bilinear: no number of parameters.** No bilinear layer follows the tent
zigzag of two or more layers to within one half on its grid, along any line,
however many units it has. -/
theorem bilinear_layer_cannot_follow_a_tent_zigzag_of_two_layers
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (gate_biases : Fin unit_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ)
    (value_biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    {layer_count : ℕ}
    (at_least_two_layers : 2 ≤ layer_count) :
    let follows_zigzag := ∀ i : ℕ, i ≤ 2 ^ layer_count →
      |GET_GATED_LAYER id gains gate_weights gate_biases value_weights
          value_biases output_bias
          (GET_POINT_ON_LINE start direction ((i : ℝ) / 2 ^ layer_count))
        - APPLY_TENT^[layer_count] ((i : ℝ) / 2 ^ layer_count)| < 1 / 2
    ¬ follows_zigzag := by
  unfold_named_pieces
  intro follows_zigzag
  have makes := following_the_tent_zigzag_makes_its_squiggles layer_count
    (model := fun fraction => GET_GATED_LAYER id gains gate_weights
      gate_biases value_weights value_biases output_bias
      (GET_POINT_ON_LINE start direction fraction)) follows_zigzag
  have at_most_two := bilinear_layer_makes_at_most_two_squiggles gains
    gate_weights gate_biases value_weights value_biases output_bias start
    direction makes
  have four_le : 4 ≤ 2 ^ layer_count := by
    calc 4 = 2 ^ 2 := by norm_num
      _ ≤ 2 ^ layer_count :=
        Nat.pow_le_pow_right (by norm_num) at_least_two_layers
  omega

/-- **ReLU: this many parameters are enough.** For every number of squiggles
there is a ReLU layer with that many units that makes them along the line
through the origin in the direction of one input. -/
theorem relu_layer_makes_squiggles_with_one_per_unit
    {input_count : ℕ}
    (position : Fin input_count)
    (squiggle_count : ℕ) :
    let parameter_count := GET_RELU_PARAMETER_COUNT input_count squiggle_count
    let direction : Fin input_count → ℝ := Pi.single position 1
    let no_start : Fin input_count → ℝ := 0
    ∃ (gains : Fin squiggle_count → ℝ)
      (weights : Fin squiggle_count → Fin input_count → ℝ)
      (biases : Fin squiggle_count → ℝ)
      (output_bias : ℝ)
      (checkpoints : ℕ → ℝ)
      (level : ℝ),
    MAKES_SQUIGGLES
      (fun fraction => GET_RELU_LAYER gains weights biases output_bias
        (GET_POINT_ON_LINE no_start direction fraction))
      checkpoints level squiggle_count
    ∧ parameter_count = squiggle_count * (input_count + 2) + 1 := by
  unfold_named_pieces
  obtain ⟨-, makes⟩ := saw_layer_makes_unit_count_squiggles position
    (steepness := 1) one_pos squiggle_count
  exact ⟨_, _, _, 0, _, _, makes, rfl⟩

/-- **SwiGLU: this many parameters are enough.** For every number of squiggles
there is a SwiGLU layer with that many units, and so `squiggle_count * (2 *
input_count + 3) + 1` parameters, that makes them along a line. -/
theorem swiglu_layer_makes_squiggles_with_one_per_unit
    {input_count : ℕ}
    (position : Fin input_count)
    (squiggle_count : ℕ) :
    let parameter_count := GET_GATED_PARAMETER_COUNT input_count squiggle_count
    let direction : Fin input_count → ℝ := Pi.single position 1
    let no_start : Fin input_count → ℝ := 0
    ∃ (gains : Fin squiggle_count → ℝ)
      (gate_weights : Fin squiggle_count → Fin input_count → ℝ)
      (gate_biases : Fin squiggle_count → ℝ)
      (value_weights : Fin squiggle_count → Fin input_count → ℝ)
      (value_biases : Fin squiggle_count → ℝ)
      (output_bias : ℝ)
      (checkpoints : ℕ → ℝ)
      (level : ℝ),
    MAKES_SQUIGGLES
      (fun fraction => GET_GATED_LAYER GET_SWISH gains gate_weights
        gate_biases value_weights value_biases output_bias
        (GET_POINT_ON_LINE no_start direction fraction))
      checkpoints level squiggle_count
    ∧ parameter_count = squiggle_count * (2 * input_count + 3) + 1 := by
  unfold_named_pieces
  obtain ⟨-, makes⟩ := saw_layer_makes_unit_count_squiggles position
    (steepness := 1) one_pos squiggle_count
  obtain ⟨gate_weights, gate_biases, value_weights, value_biases,
      swiglu_makes⟩ :=
    swiglu_layer_makes_the_squiggles_of_a_relu_layer _ _ _ 0 0
      (Pi.single position 1) makes
  exact ⟨_, gate_weights, gate_biases, value_weights, value_biases, 0, _, _,
    swiglu_makes, rfl⟩


/-! ## Part 4: the sandwich for the two layers, and where the trade turns -/

/-- The size of a weight vector: the sum of the sizes of its entries.
Python: `abs(weights).sum()`. -/
def GET_WEIGHT_SIZE
    {input_count : ℕ}
    (weights : Fin input_count → ℝ) : ℝ :=
  ∑ position, |weights position|

/-- **A readout changes by at most its weight size times the move.** In the
largest-entry distance. -/
theorem readout_changes_by_at_most_weight_size_times_the_move
    {input_count : ℕ}
    (weights : Fin input_count → ℝ)
    (input : Fin input_count → ℝ)
    (other_input : Fin input_count → ℝ) :
    let change_of_readout :=
      |GET_READOUT weights input - GET_READOUT weights other_input|
    let move := dist input other_input
    change_of_readout ≤ GET_WEIGHT_SIZE weights * move := by
  unfold_named_pieces
  have difference : GET_READOUT weights input - GET_READOUT weights other_input
      = ∑ position,
          weights position * (input position - other_input position) := by
    simp only [GET_READOUT, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun position _ => by ring
  rw [difference]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  rw [GET_WEIGHT_SIZE, Finset.sum_mul]
  refine Finset.sum_le_sum fun position _ => ?_
  rw [abs_mul]
  gcongr
  have := dist_le_pi_dist input other_input position
  simpa [Real.dist_eq] using this

/-- The slope limit of a ReLU layer: the sum over the units of the size of
the gain times the size of the weights. -/
noncomputable def GET_RELU_SLOPE_LIMIT
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ) : ℝ :=
  ∑ unit, |gains unit| * GET_WEIGHT_SIZE (weights unit)

/-- **A ReLU layer is no steeper than its weights.** Whatever the size of the
input: the slope limit does not depend on a box. -/
theorem relu_layer_is_no_steeper_than_its_weights
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (input : Fin input_count → ℝ)
    (other_input : Fin input_count → ℝ) :
    let change_of_layer :=
      |GET_RELU_LAYER gains weights biases output_bias input
        - GET_RELU_LAYER gains weights biases output_bias other_input|
    let move := dist input other_input
    change_of_layer ≤ GET_RELU_SLOPE_LIMIT gains weights * move := by
  unfold_named_pieces
  simp only [GET_RELU_LAYER, add_sub_add_left_eq_sub,
    ← Finset.sum_sub_distrib, GET_RELU_SLOPE_LIMIT, Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans
    (Finset.sum_le_sum fun unit _ => ?_)
  rw [← mul_sub, abs_mul, mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
  refine (abs_max_sub_max_le_abs _ _ _).trans ?_
  have := readout_changes_by_at_most_weight_size_times_the_move (weights unit)
    input other_input
  simp only at this
  rw [add_sub_add_right_eq_sub]
  exact this

/-- The slope limit of a SwiGLU layer on a box of size `box_size`: `box_size`
times the sum over the units of the size of the gain times `11 / 10` of the
size of the gate weights plus the size of the value weights. -/
noncomputable def GET_SWIGLU_SLOPE_LIMIT
    {input_count : ℕ}
    {unit_count : ℕ}
    (box_size : ℝ)
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ) : ℝ :=
  box_size * ∑ unit, |gains unit|
    * (11 / 10 * GET_WEIGHT_SIZE (gate_weights unit)  -- 11 / 10 bounds the slope of the swish
      + GET_WEIGHT_SIZE (value_weights unit))

/-- **A SwiGLU layer on a box is as steep as the box is large.** If on the box
(every input within `box_size` of zero) every gate readout and every value
readout is within `box_size` of zero, then two inputs of the box are sent no
further apart than `GET_SWIGLU_SLOPE_LIMIT` times their distance. -/
theorem swiglu_layer_is_no_steeper_than_its_box_times_its_weights
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (gate_biases : Fin unit_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ)
    (value_biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {box_size : ℝ}
    (gates_stay_in_box :
      ∀ (input : Fin input_count → ℝ) (unit : Fin unit_count),
      (∀ position, |input position| ≤ box_size) →
        |GET_READOUT (gate_weights unit) input + gate_biases unit|
          ≤ box_size)
    (values_stay_in_box :
      ∀ (input : Fin input_count → ℝ) (unit : Fin unit_count),
      (∀ position, |input position| ≤ box_size) →
        |GET_READOUT (value_weights unit) input + value_biases unit|
          ≤ box_size)
    (input : Fin input_count → ℝ)
    (other_input : Fin input_count → ℝ)
    (input_in_box : ∀ position, |input position| ≤ box_size)
    (other_input_in_box : ∀ position, |other_input position| ≤ box_size) :
    let change_of_layer := |GET_GATED_LAYER GET_SWISH gains gate_weights
        gate_biases value_weights value_biases output_bias input
      - GET_GATED_LAYER GET_SWISH gains gate_weights gate_biases value_weights
        value_biases output_bias other_input|
    let move := dist input other_input
    let slope_limit := GET_SWIGLU_SLOPE_LIMIT box_size gains gate_weights
      value_weights
    change_of_layer ≤ slope_limit * move := by
  unfold_named_pieces
  simp only [GET_GATED_LAYER, add_sub_add_left_eq_sub,
    ← Finset.sum_sub_distrib, GET_SWIGLU_SLOPE_LIMIT, Finset.mul_sum,
    Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans
    (Finset.sum_le_sum fun unit _ => ?_)
  rw [← mul_sub, abs_mul]
  have unit_change := swiglu_unit_changes_by_at_most_its_slope_in_each_factor
    box_size (GET_READOUT (gate_weights unit) input + gate_biases unit)
    (GET_READOUT (gate_weights unit) other_input + gate_biases unit)
    (GET_READOUT (value_weights unit) input + value_biases unit)
    (GET_READOUT (value_weights unit) other_input + value_biases unit)
    (gates_stay_in_box input unit input_in_box)
    (values_stay_in_box other_input unit other_input_in_box)
  simp only at unit_change
  have gate_change := readout_changes_by_at_most_weight_size_times_the_move
    (gate_weights unit) input other_input
  have value_change := readout_changes_by_at_most_weight_size_times_the_move
    (value_weights unit) input other_input
  simp only at gate_change value_change
  rw [add_sub_add_right_eq_sub] at unit_change
  rw [add_sub_add_right_eq_sub] at unit_change
  have box_nonneg : 0 ≤ box_size :=
    le_trans (abs_nonneg _) (gates_stay_in_box input unit input_in_box)
  have inner : |GET_SWISH (GET_READOUT (gate_weights unit) input
          + gate_biases unit)
        * (GET_READOUT (value_weights unit) input + value_biases unit)
      - GET_SWISH (GET_READOUT (gate_weights unit) other_input
          + gate_biases unit)
        * (GET_READOUT (value_weights unit) other_input + value_biases unit)|
      ≤ box_size * (11 / 10 * GET_WEIGHT_SIZE (gate_weights unit)
        + GET_WEIGHT_SIZE (value_weights unit)) * dist input other_input := by
    refine unit_change.trans ?_
    nlinarith [mul_le_mul_of_nonneg_left gate_change box_nonneg,
      mul_le_mul_of_nonneg_left value_change box_nonneg]
  calc |gains unit| * |_| ≤ |gains unit| * (box_size * (11 / 10
        * GET_WEIGHT_SIZE (gate_weights unit)
        + GET_WEIGHT_SIZE (value_weights unit)) * dist input other_input) :=
      mul_le_mul_of_nonneg_left inner (abs_nonneg _)
    _ = _ := by ring


/-- Clip every input to the box: entries above `box_size` become `box_size`,
entries below `-box_size` become `-box_size`.
Python: `np.clip(input, -box_size, box_size)`. -/
def CLIP_TO_BOX
    {input_count : ℕ}
    (box_size : ℝ)
    (input : Fin input_count → ℝ) : Fin input_count → ℝ :=
  fun position => max (-box_size) (min (input position) box_size)

/-- Clipping never moves two inputs further apart. -/
theorem clipping_does_not_move_inputs_apart
    {input_count : ℕ}
    (box_size : ℝ)
    (input : Fin input_count → ℝ)
    (other_input : Fin input_count → ℝ) :
    let move_after := dist (CLIP_TO_BOX box_size input)
      (CLIP_TO_BOX box_size other_input)
    let move_before := dist input other_input
    move_after ≤ move_before := by
  unfold_named_pieces
  refine (dist_pi_le_iff dist_nonneg).mpr fun position => ?_
  have one_lipschitz : LipschitzWith 1 (fun value : ℝ =>
      max (-box_size) (min value box_size)) := by
    have := ((LipschitzWith.id (α := ℝ)).min_const box_size).const_max
      (-box_size)
    simpa using this
  have := one_lipschitz.dist_le_mul (input position) (other_input position)
  simp only [NNReal.coe_one, one_mul] at this
  exact this.trans (dist_le_pi_dist input other_input position)

/-- A clipped input is in the box. -/
theorem clipped_input_is_in_the_box
    {input_count : ℕ}
    {box_size : ℝ}
    (box_size_nonneg : 0 ≤ box_size)
    (input : Fin input_count → ℝ)
    (position : Fin input_count) :
    |CLIP_TO_BOX box_size input position| ≤ box_size := by
  unfold CLIP_TO_BOX
  rw [abs_le]
  constructor
  · exact le_max_left _ _
  · exact max_le (by linarith) (min_le_right _ _)

/-- **A clipped SwiGLU layer is steep everywhere by the same amount.** Clip the
input to the box, then run the layer. It has a slope limit on the whole input
space. -/
theorem clipped_swiglu_layer_is_no_steeper_than_its_box_times_its_weights
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (gate_biases : Fin unit_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ)
    (value_biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {box_size : ℝ}
    (box_size_nonneg : 0 ≤ box_size)
    (gates_stay_in_box :
      ∀ (input : Fin input_count → ℝ) (unit : Fin unit_count),
      (∀ position, |input position| ≤ box_size) →
        |GET_READOUT (gate_weights unit) input + gate_biases unit|
          ≤ box_size)
    (values_stay_in_box :
      ∀ (input : Fin input_count → ℝ) (unit : Fin unit_count),
      (∀ position, |input position| ≤ box_size) →
        |GET_READOUT (value_weights unit) input + value_biases unit|
          ≤ box_size) :
    let clipped_layer := fun input : Fin input_count → ℝ =>
      GET_GATED_LAYER GET_SWISH gains gate_weights gate_biases value_weights
        value_biases output_bias (CLIP_TO_BOX box_size input)
    let slope_limit := GET_SWIGLU_SLOPE_LIMIT box_size gains gate_weights
      value_weights
    LipschitzWith slope_limit.toNNReal clipped_layer := by
  unfold_named_pieces
  have slope_nonneg : 0 ≤ GET_SWIGLU_SLOPE_LIMIT box_size gains gate_weights
      value_weights := by
    unfold GET_SWIGLU_SLOPE_LIMIT GET_WEIGHT_SIZE
    refine mul_nonneg box_size_nonneg (Finset.sum_nonneg fun unit _ => ?_)
    refine mul_nonneg (abs_nonneg _) (add_nonneg (mul_nonneg (by norm_num)
      (Finset.sum_nonneg fun _ _ => abs_nonneg _))
      (Finset.sum_nonneg fun _ _ => abs_nonneg _))
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  rw [Real.coe_toNNReal _ slope_nonneg, Real.dist_eq]
  refine (swiglu_layer_is_no_steeper_than_its_box_times_its_weights gains
    gate_weights gate_biases value_weights value_biases output_bias
    gates_stay_in_box values_stay_in_box _ _
    (clipped_input_is_in_the_box box_size_nonneg input)
    (clipped_input_is_in_the_box box_size_nonneg other_input)).trans ?_
  exact mul_le_mul_of_nonneg_left
    (clipping_does_not_move_inputs_apart box_size input other_input)
    slope_nonneg

/-- A ReLU layer is a model with a slope limit on the whole input space. -/
theorem relu_layer_has_its_slope_limit
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ) :
    let slope_limit := GET_RELU_SLOPE_LIMIT gains weights
    LipschitzWith slope_limit.toNNReal
      (GET_RELU_LAYER gains weights biases output_bias) := by
  unfold_named_pieces
  have slope_nonneg : 0 ≤ GET_RELU_SLOPE_LIMIT gains weights := by
    unfold GET_RELU_SLOPE_LIMIT GET_WEIGHT_SIZE
    exact Finset.sum_nonneg fun unit _ => mul_nonneg (abs_nonneg _)
      (Finset.sum_nonneg fun _ _ => abs_nonneg _)
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  rw [Real.coe_toNNReal _ slope_nonneg, Real.dist_eq]
  exact relu_layer_is_no_steeper_than_its_weights gains weights biases
    output_bias input other_input

/-- **The sandwich for the two layers, side by side.** For every data point,
the vertical error of the ReLU layer is at most `sqrt (1 + relu_slope ^ 2)`
times its nearest distance, and the vertical error of the clipped SwiGLU layer
is at most `sqrt (1 + swiglu_slope ^ 2)` times its nearest distance. -/
theorem sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer
    {input_count : ℕ}
    {unit_count : ℕ}
    (relu_gains : Fin unit_count → ℝ)
    (relu_weights : Fin unit_count → Fin input_count → ℝ)
    (relu_biases : Fin unit_count → ℝ)
    (relu_output_bias : ℝ)
    (gains : Fin unit_count → ℝ)
    (gate_weights : Fin unit_count → Fin input_count → ℝ)
    (gate_biases : Fin unit_count → ℝ)
    (value_weights : Fin unit_count → Fin input_count → ℝ)
    (value_biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {box_size : ℝ}
    (box_size_nonneg : 0 ≤ box_size)
    (gates_stay_in_box :
      ∀ (input : Fin input_count → ℝ) (unit : Fin unit_count),
      (∀ position, |input position| ≤ box_size) →
        |GET_READOUT (gate_weights unit) input + gate_biases unit|
          ≤ box_size)
    (values_stay_in_box :
      ∀ (input : Fin input_count → ℝ) (unit : Fin unit_count),
      (∀ position, |input position| ≤ box_size) →
        |GET_READOUT (value_weights unit) input + value_biases unit|
          ≤ box_size)
    (data_point : DataPoint (Fin input_count → ℝ)) :
    let relu_model : Model (Fin input_count → ℝ) :=
      GET_RELU_LAYER relu_gains relu_weights relu_biases relu_output_bias
    let swiglu_model : Model (Fin input_count → ℝ) := fun input =>
      GET_GATED_LAYER GET_SWISH gains gate_weights gate_biases value_weights
        value_biases output_bias (CLIP_TO_BOX box_size input)
    let relu_slope := GET_RELU_SLOPE_LIMIT relu_gains relu_weights
    let swiglu_slope := GET_SWIGLU_SLOPE_LIMIT box_size gains gate_weights
      value_weights
    let relu_sandwich := GET_VERTICAL_ERROR relu_model data_point
      ≤ √(1 + relu_slope ^ 2)
        * GET_NEAREST_DISTANCE relu_model data_point
    let swiglu_sandwich := GET_VERTICAL_ERROR swiglu_model data_point
      ≤ √(1 + swiglu_slope ^ 2)
        * GET_NEAREST_DISTANCE swiglu_model data_point
    relu_sandwich ∧ swiglu_sandwich := by
  unfold_named_pieces
  have relu_has_slope := relu_layer_has_its_slope_limit relu_gains relu_weights
    relu_biases relu_output_bias
  have swiglu_has_slope :=
    clipped_swiglu_layer_is_no_steeper_than_its_box_times_its_weights gains
      gate_weights gate_biases value_weights value_biases output_bias
      box_size_nonneg gates_stay_in_box values_stay_in_box
  have relu_slope_nonneg :
      0 ≤ GET_RELU_SLOPE_LIMIT relu_gains relu_weights := by
    unfold GET_RELU_SLOPE_LIMIT GET_WEIGHT_SIZE
    exact Finset.sum_nonneg fun unit _ => mul_nonneg (abs_nonneg _)
      (Finset.sum_nonneg fun _ _ => abs_nonneg _)
  have swiglu_slope_nonneg : 0 ≤ GET_SWIGLU_SLOPE_LIMIT box_size gains
      gate_weights value_weights := by
    unfold GET_SWIGLU_SLOPE_LIMIT GET_WEIGHT_SIZE
    refine mul_nonneg box_size_nonneg (Finset.sum_nonneg fun unit _ => ?_)
    refine mul_nonneg (abs_nonneg _) (add_nonneg (mul_nonneg (by norm_num)
      (Finset.sum_nonneg fun _ _ => abs_nonneg _))
      (Finset.sum_nonneg fun _ _ => abs_nonneg _))
  refine ⟨?_, ?_⟩
  · have := vertical_error_is_at_most_stretch_times_nearest_distance
      relu_has_slope data_point
    simpa [Real.coe_toNNReal _ relu_slope_nonneg] using this
  · have := vertical_error_is_at_most_stretch_times_nearest_distance
      swiglu_has_slope data_point
    simpa [Real.coe_toNNReal _ swiglu_slope_nonneg] using this


/-- **Where the trade turns.** Say the SwiGLU layer reaches the nearest distance
`ratio * relu_distance`, and its slope limit is `slope_per_size * size` (the
box size `size` times a constant), while the ReLU layer has the slope limit
`relu_slope` and the nearest distance `relu_distance`. The sandwich bound of the
SwiGLU layer is smaller than that of the ReLU layer exactly when `size` is
below the turning size
`sqrt (max ((1 + relu_slope ^ 2) / ratio ^ 2 - 1) 0) / slope_per_size`. -/
theorem swiglu_bound_is_smaller_exactly_below_the_turning_size
    {relu_slope : ℝ}
    {slope_per_size : ℝ}
    {ratio : ℝ}
    {relu_distance : ℝ}
    {size : ℝ}
    (slope_per_size_pos : 0 < slope_per_size)
    (ratio_pos : 0 < ratio)
    (relu_distance_pos : 0 < relu_distance)
    (size_nonneg : 0 ≤ size) :
    let swiglu_distance := ratio * relu_distance
    let swiglu_bound :=
      √(1 + (slope_per_size * size) ^ 2) * swiglu_distance
    let relu_bound := √(1 + relu_slope ^ 2) * relu_distance
    let turning_size := √(max ((1 + relu_slope ^ 2) / ratio ^ 2 - 1) 0)
      / slope_per_size  -- where `ratio ^ 2 * (1 + slope ^ 2) = 1 + relu_slope ^ 2`
    let swiglu_is_better := swiglu_bound < relu_bound
    let size_is_below_the_turn := size < turning_size
    swiglu_is_better ↔ size_is_below_the_turn := by
  unfold_named_pieces
  have sqrt_form :
      √(1 + (slope_per_size * size) ^ 2) * (ratio * relu_distance)
        < √(1 + relu_slope ^ 2) * relu_distance
      ↔ (1 + (slope_per_size * size) ^ 2) * ratio ^ 2
        < 1 + relu_slope ^ 2 := by
    rw [show √(1 + (slope_per_size * size) ^ 2) * (ratio * relu_distance)
        = (√(1 + (slope_per_size * size) ^ 2) * ratio) * relu_distance
        by ring,
      mul_lt_mul_iff_of_pos_right relu_distance_pos]
    have : √(1 + (slope_per_size * size) ^ 2) * ratio
        = √((1 + (slope_per_size * size) ^ 2) * ratio ^ 2) := by
      rw [Real.sqrt_mul (by positivity), Real.sqrt_sq ratio_pos.le]
    rw [this, Real.sqrt_lt_sqrt_iff (by positivity)]
  rw [sqrt_form, lt_div_iff₀ slope_per_size_pos,
    Real.lt_sqrt (by positivity), lt_max_iff]
  have radicand :
      (1 + (slope_per_size * size) ^ 2) * ratio ^ 2 < 1 + relu_slope ^ 2
      ↔ (size * slope_per_size) ^ 2
        < (1 + relu_slope ^ 2) / ratio ^ 2 - 1 := by
    rw [lt_sub_iff_add_lt, lt_div_iff₀ (by positivity)]
    constructor <;> intro holds <;> nlinarith
  rw [radicand]
  constructor
  · intro holds; exact Or.inl holds
  · rintro (holds | holds)
    · exact holds
    · exfalso; nlinarith [sq_nonneg (size * slope_per_size)]


/-! ## The product at equal parameters -/

/-- **One bilinear unit is exactly a product.** A gated layer with the plain
gate and one unit, with a `1` at `first` in the gate and a `1` at `second` in
the value, is `input first * input second` at every input. -/
theorem one_bilinear_unit_is_exactly_a_product
    {input_count : ℕ}
    (first : Fin input_count)
    (second : Fin input_count)
    (input : Fin input_count → ℝ) :
    let gains := fun _ : Fin 1 => (1 : ℝ)
    let gate_weights :=
      fun _ : Fin 1 => (Pi.single first 1 : Fin input_count → ℝ)
    let value_weights :=
      fun _ : Fin 1 => (Pi.single second 1 : Fin input_count → ℝ)
    let no_biases := fun _ : Fin 1 => (0 : ℝ)
    let layer_output := GET_GATED_LAYER id gains gate_weights no_biases
      value_weights no_biases 0 input
    layer_output = input first * input second := by
  unfold_named_pieces
  simp [GET_GATED_LAYER, GET_READOUT, Pi.single_apply]

/-- **At the parameters of one gated unit, a ReLU layer misses the product.** A
ReLU layer with no more parameters than the one-unit gated layer
(`2 * input_count + 4`) cannot be within `tolerance` of `input first * input
second` on the box unless `box_size ^ 2 <= 32 * tolerance`. The one-unit gated
layer has error 0. -/
theorem relu_layer_with_the_parameters_of_one_gated_unit_misses_the_product
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {first : Fin input_count}
    {second : Fin input_count}
    (positions_differ : first ≠ second)
    {box_size : ℝ}
    {tolerance : ℝ}
    (box_size_pos : 0 < box_size)
    (has_no_more_parameters :
      GET_RELU_PARAMETER_COUNT input_count unit_count
        ≤ GET_GATED_PARAMETER_COUNT input_count 1)
    (is_within_on_the_box : ∀ input : Fin input_count → ℝ,
      (∀ position, |input position| ≤ box_size) →
        |GET_RELU_LAYER gains weights biases output_bias input
          - input first * input second| ≤ tolerance) :
    box_size ^ 2 ≤ 32 * tolerance := by  -- `8 * tolerance * (1 + 1) ^ 2`: at most one unit
  have room := relu_layer_needs_more_units_as_the_error_falls gains weights
    biases output_bias positions_differ box_size_pos is_within_on_the_box
  simp only at room
  -- With these parameters the layer has at most one unit.
  have at_most_one_unit : unit_count ≤ 1 := by
    unfold GET_RELU_PARAMETER_COUNT GET_GATED_PARAMETER_COUNT
      at has_no_more_parameters
    by_contra more
    push Not at more
    have : 2 * (input_count + 2) ≤ unit_count * (input_count + 2) :=
      Nat.mul_le_mul_right _ more
    omega
  have count_le : (unit_count : ℝ) ≤ 1 := by exact_mod_cast at_most_one_unit
  have tolerance_nonneg : 0 ≤ tolerance := by
    have := is_within_on_the_box 0 (fun position => by simp [box_size_pos.le])
    exact le_trans (abs_nonneg _) this
  have square_le : ((unit_count : ℝ) + 1) ^ 2 ≤ 4 := by  -- at most one unit, so at most `2 ^ 2`
    nlinarith [(Nat.cast_nonneg unit_count : (0 : ℝ) ≤ unit_count)]
  nlinarith

/-- The swish plus its mirror is half the square, up to a fourth power:
`|swish input + swish (-input) - input ^ 2 / 2| <= input ^ 4 / 24`. -/
theorem swish_and_its_mirror_make_half_a_square
    (input : ℝ) :
    let swish_pair := GET_SWISH input + GET_SWISH (-input)
    let half_square := input ^ 2 / 2
    |swish_pair - half_square| ≤ input ^ 4 / 24 := by
  unfold_named_pieces
  have at_input :=
    swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power input
  have at_minus_input :=
    swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power (-input)
  simp only at at_input at_minus_input
  rw [abs_le] at at_input at_minus_input ⊢
  have : (-input) ^ 4 = input ^ 4 := by ring
  rw [this] at at_minus_input
  have : (-input) ^ 2 = input ^ 2 := by ring
  rw [this] at at_minus_input
  constructor <;> nlinarith [at_input.1, at_input.2, at_minus_input.1,
    at_minus_input.2]


/-- **Four SwiGLU units make a product to any error.** For every `tolerance`
above zero there is a SwiGLU layer with four units (so `4 * (2 * input_count +
3) + 1` parameters, whatever the tolerance) that is within `tolerance` of
`input first * input second` on the box. The units read `a + b` and `a - b` at a
small scale `scale`; `swish amount + swish (-amount)` is `amount ^ 2 / 2` close
to zero, and `a * b = ((a + b) ^ 2 - (a - b) ^ 2) / 4`. -/
theorem four_swiglu_units_make_a_product_to_any_error
    {input_count : ℕ}
    (first : Fin input_count)
    (second : Fin input_count)
    {box_size : ℝ}
    {tolerance : ℝ}
    (box_size_nonneg : 0 ≤ box_size)
    (tolerance_pos : 0 < tolerance) :
    ∃ (gains : Fin 4 → ℝ)
      (gate_weights : Fin 4 → Fin input_count → ℝ)
      (gate_biases : Fin 4 → ℝ)
      (value_weights : Fin 4 → Fin input_count → ℝ)
      (value_biases : Fin 4 → ℝ)
      (output_bias : ℝ),
    ∀ input : Fin input_count → ℝ,
      (∀ position, |input position| ≤ box_size) →
      |GET_GATED_LAYER GET_SWISH gains gate_weights gate_biases value_weights
          value_biases output_bias input
        - input first * input second| ≤ tolerance := by
  -- The scale: small enough that the fourth-power terms are below the tolerance.
  set scale : ℝ := √(tolerance / (box_size ^ 4 + 1)) with scale_def
  have scale_pos : 0 < scale := Real.sqrt_pos.mpr (by positivity)
  have scale_sq : scale ^ 2 = tolerance / (box_size ^ 4 + 1) :=
    Real.sq_sqrt (by positivity)
  set sum_weights : Fin input_count → ℝ :=
    fun position => scale
      * ((Pi.single first 1 : Fin input_count → ℝ) position
        + (Pi.single second 1 : Fin input_count → ℝ) position)
    with sum_weights_def
  set difference_weights : Fin input_count → ℝ :=
    fun position => scale
      * ((Pi.single first 1 : Fin input_count → ℝ) position
        - (Pi.single second 1 : Fin input_count → ℝ) position)
    with difference_weights_def
  have sum_readout : ∀ input : Fin input_count → ℝ,
      GET_READOUT sum_weights input = scale * (input first + input second) := by
    intro input
    simp [GET_READOUT, sum_weights_def, mul_add, Pi.single_apply]
    simp only [add_mul, Finset.sum_add_distrib]
    simp [ite_mul]
  have difference_readout : ∀ input : Fin input_count → ℝ,
      GET_READOUT difference_weights input
        = scale * (input first - input second) := by
    intro input
    simp [GET_READOUT, difference_weights_def, mul_sub, Pi.single_apply]
    simp only [sub_mul, Finset.sum_sub_distrib]
    simp [ite_mul]
  refine ⟨![1 / (2 * scale ^ 2), 1 / (2 * scale ^ 2), -(1 / (2 * scale ^ 2)),
      -(1 / (2 * scale ^ 2))],
    ![sum_weights, fun position => -sum_weights position, difference_weights,
      fun position => -difference_weights position],
    fun _ => 0, fun _ _ => 0, fun _ => 1, 0, ?_⟩
  intro input input_in_box
  have negated_readout : ∀ weights : Fin input_count → ℝ,
      GET_READOUT (fun position => -weights position) input
        = -GET_READOUT weights input := by
    intro weights
    simp [GET_READOUT]
  have zero_readout :
      GET_READOUT (fun (_ : Fin input_count) => (0 : ℝ)) input = 0 := by
    simp [GET_READOUT]
  simp only [GET_GATED_LAYER, Fin.sum_univ_four, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val, negated_readout, sum_readout,
    difference_readout, zero_readout, zero_add, add_zero, mul_one]
  have bound_sum := swish_and_its_mirror_make_half_a_square
    (scale * (input first + input second))
  have bound_difference := swish_and_its_mirror_make_half_a_square
    (scale * (input first - input second))
  simp only at bound_sum bound_difference
  have scale_ne_zero : scale ≠ 0 := scale_pos.ne'
  set sum_error := GET_SWISH (scale * (input first + input second))
    + GET_SWISH (-(scale * (input first + input second)))
    - (scale * (input first + input second)) ^ 2 / 2 with sum_error_def
  set difference_error := GET_SWISH (scale * (input first - input second))
    + GET_SWISH (-(scale * (input first - input second)))
    - (scale * (input first - input second)) ^ 2 / 2 with difference_error_def
  have expression_is_errors :
      1 / (2 * scale ^ 2) * GET_SWISH (scale * (input first + input second))
        + 1 / (2 * scale ^ 2)
          * GET_SWISH (-(scale * (input first + input second)))
        + -(1 / (2 * scale ^ 2))
          * GET_SWISH (scale * (input first - input second))
        + -(1 / (2 * scale ^ 2))
          * GET_SWISH (-(scale * (input first - input second)))
        - input first * input second
      = 1 / (2 * scale ^ 2) * sum_error
        - 1 / (2 * scale ^ 2) * difference_error := by
    rw [sum_error_def, difference_error_def]
    field_simp
    ring
  rw [expression_is_errors]
  -- Each fourth-power term is at most `(2 * box_size) ^ 4`.
  have sum_in_range : |input first + input second| ≤ 2 * box_size := by
    have first_in := abs_le.mp (input_in_box first)
    have second_in := abs_le.mp (input_in_box second)
    rw [abs_le]
    constructor <;> linarith [first_in.1, first_in.2, second_in.1, second_in.2]
  have difference_in_range : |input first - input second| ≤ 2 * box_size := by
    have first_in := abs_le.mp (input_in_box first)
    have second_in := abs_le.mp (input_in_box second)
    rw [abs_le]
    constructor <;> linarith [first_in.1, first_in.2, second_in.1, second_in.2]
  have fourth_power_le : ∀ value : ℝ, |value| ≤ 2 * box_size →
      (scale * value) ^ 4 ≤ scale ^ 4 * (16 * box_size ^ 4) := by
    intro value value_in_range
    have : value ^ 4 ≤ (2 * box_size) ^ 4 := by
      have := pow_le_pow_left₀ (abs_nonneg value) value_in_range 4
      rwa [pow_abs, abs_of_nonneg (by positivity)] at this
    calc (scale * value) ^ 4 = scale ^ 4 * value ^ 4 := by ring
      _ ≤ scale ^ 4 * (2 * box_size) ^ 4 := by gcongr
      _ = scale ^ 4 * (16 * box_size ^ 4) := by ring
  have sum_bound := (abs_le.mp bound_sum)
  have difference_bound := (abs_le.mp bound_difference)
  have sum_fourth := fourth_power_le _ sum_in_range
  have difference_fourth := fourth_power_le _ difference_in_range
  have room : scale ^ 2 * (32 * box_size ^ 4 / 48) ≤ tolerance := by
    rw [scale_sq, div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
    nlinarith [pow_nonneg box_size_nonneg 4]
  have coefficient_pos : 0 < 1 / (2 * scale ^ 2) := by positivity
  rw [← mul_sub, abs_mul, abs_of_pos coefficient_pos]
  have errors_bound : |sum_error - difference_error|
      ≤ (scale * (input first + input second)) ^ 4 / 24
        + (scale * (input first - input second)) ^ 4 / 24 := by
    rw [abs_le]
    constructor <;> linarith [sum_bound.1, sum_bound.2, difference_bound.1,
      difference_bound.2]
  calc 1 / (2 * scale ^ 2) * |sum_error - difference_error|
      ≤ 1 / (2 * scale ^ 2) * (scale ^ 4 * (16 * box_size ^ 4) / 24
        + scale ^ 4 * (16 * box_size ^ 4) / 24) := by
        gcongr
        linarith
    _ = scale ^ 2 * (32 * box_size ^ 4 / 48) := by field_simp; ring
    _ ≤ tolerance := room

end SquigglyLine
