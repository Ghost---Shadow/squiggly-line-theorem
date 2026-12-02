/-
SwiGLU against ReLU: what a product costs, and where the trade turns.

`docs/connections/swiglu-trade.md` has the plain English of every proof here.
-/
import SquigglyLine.Connections.SwiGLU
import SquigglyLine.Supporting.NetworkShape.DepthSeparation
import SquigglyLine.Networks.Depth

namespace SquigglyLine

open Real

/-! ## The definitions -/

/-- The point of the input space at fraction `fraction` along a line.
Python: `start + fraction * direction`. -/
def GET_POINT_ON_LINE
    {input_count : ℕ}
    (start direction : Fin input_count → ℝ)
    (fraction : ℝ) : Fin input_count → ℝ :=
  fun position => start position + fraction * direction position

/-- A ReLU layer with one hidden layer of `unit_count` units, one output.
Python: `output_bias + sum(gains[j] * max(weights[j] @ input + biases[j], 0))`. -/
noncomputable def GET_RELU_LAYER
    {input_count unit_count : ℕ}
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
Python: `output_bias + sum(gains[j] * gate_function(gate_weights[j] @ input +
gate_biases[j]) * (value_weights[j] @ input + value_biases[j]))`. -/
noncomputable def GET_GATED_LAYER
    {input_count unit_count : ℕ}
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
def GET_RELU_PARAMETER_COUNT (input_count unit_count : ℕ) : ℕ :=
  unit_count * (input_count + 2) + 1

/-- The number of parameters of a gated layer: per unit two readouts of
`input_count` weights and a bias each, and a gain, and one output bias. -/
def GET_GATED_PARAMETER_COUNT (input_count unit_count : ℕ) : ℕ :=
  unit_count * (2 * input_count + 3) + 1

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
    (weights start direction : Fin input_count → ℝ)
    (fraction : ℝ) :
    let along := GET_READOUT weights (GET_POINT_ON_LINE start direction fraction)
    let line := GET_READOUT weights start + fraction * GET_READOUT weights direction
    along = line := by
  unfold_named_pieces
  simp only [GET_READOUT, GET_POINT_ON_LINE, mul_add, Finset.sum_add_distrib,
    Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun position _ => by ring

/-- A ReLU layer along a line is a network of one variable with the same
units, and a constant. -/
theorem relu_layer_along_a_line_is_a_shallow_network
    {input_count unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start direction : Fin input_count → ℝ)
    (fraction : ℝ) :
    let unit_slope := fun unit => GET_READOUT (weights unit) direction
    let unit_bias := fun unit => GET_READOUT (weights unit) start + biases unit
    let layer_output := GET_RELU_LAYER gains weights biases output_bias
      (GET_POINT_ON_LINE start direction fraction)
    let network_output := EVALUATE_SHALLOW_NETWORK Finset.univ gains unit_slope
      unit_bias fraction
    layer_output = output_bias + network_output := by
  unfold_named_pieces
  simp only [GET_RELU_LAYER, EVALUATE_SHALLOW_NETWORK,
    readout_along_a_line_is_a_straight_line]
  congr 1
  refine Finset.sum_congr rfl fun unit _ => ?_
  congr 2
  ring


/-! ## Part 1: the units that `x * y` needs -/

section Stretches

variable {Index : Type*}

/-- **A network with no kink inside a stretch is a straight line on it.** The
units whose slope is not zero have no kink strictly inside, and a constant
changes nothing. -/
theorem network_with_no_kink_inside_is_a_straight_line
    (units : Finset Index)
    (unit_gain unit_slope unit_bias : Index → ℝ)
    (output_bias : ℝ)
    {left right : ℝ}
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
      (fun input => ∑ j ∈ units,
        unit_gain j * max (unit_slope j * input + unit_bias j) 0)
      (Set.Icc left right) := by
    refine sum_of_straight_lines_is_a_straight_line units
      (fun j input => unit_gain j * max (unit_slope j * input + unit_bias j) 0)
      (fun j j_in_units => ?_)
    refine IS_AFFINE_ON.const_mul
      (model := fun input => max (unit_slope j * input + unit_bias j) 0)
      (unit_gain j) ?_
    by_cases slope_is_zero : unit_slope j = 0
    · exact ⟨0, max (unit_bias j) 0, fun input _ => by simp [slope_is_zero]⟩
    · exact relu_unit_is_straight_away_from_its_kink left_lt_right
        (no_kink_inside j j_in_units slope_is_zero)
  obtain ⟨slope, intercept, line_formula⟩ := sum_is_line
  refine ⟨slope, output_bias + intercept, fun input input_in_stretch => ?_⟩
  show output_bias + ∑ j ∈ units,
      unit_gain j * max (unit_slope j * input + unit_bias j) 0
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
    (unit_slope unit_bias : Index → ℝ)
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
    (first second : Fin input_count) : Fin input_count → ℝ :=
  Pi.single first 1 + Pi.single second 1

/-- Along the diagonal from zero, the two inputs both equal the fraction, and
every input is between 0 and the fraction. -/
theorem diagonal_point_has_both_inputs_equal_to_the_fraction
    {input_count : ℕ}
    {first second : Fin input_count}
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
      simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, is_first, positions_differ]
    · by_cases is_second : position = second
      · right
        simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, is_second, positions_differ.symm]
      · left
        simp [GET_POINT_ON_LINE, GET_DIAGONAL_DIRECTION, is_first, is_second]

/-- **A ReLU layer needs more units as the error falls.** Take a layer with
one hidden layer of `unit_count` ReLU units, any real weights, biases and
gains, and an output bias. If on the box where every input is within
`box_size` of zero it is within `tolerance` of `input first * input second`
(two different inputs), then `box_size ^ 2 <= 8 * tolerance * (unit_count +
1) ^ 2`. -/
theorem relu_layer_needs_more_units_as_the_error_falls
    {input_count unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {first second : Fin input_count}
    (positions_differ : first ≠ second)
    {box_size tolerance : ℝ}
    (box_size_pos : 0 < box_size)
    (is_within_on_the_box : ∀ input : Fin input_count → ℝ,
      (∀ position, |input position| ≤ box_size) →
        |GET_RELU_LAYER gains weights biases output_bias input
          - input first * input second| ≤ tolerance) :
    let box_area := box_size ^ 2
    let error_room := 8 * tolerance * ((unit_count : ℝ) + 1) ^ 2  -- see the plain-English page, Part 1, steps 2 to 4
    box_area ≤ error_room := by
  unfold_named_pieces
  have stretch_count_pos : (0 : ℝ) < (unit_count : ℝ) + 1 := by positivity
  set stretch_length : ℝ := box_size / ((unit_count : ℝ) + 1) with stretch_length_def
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
  have close_to_square : ∀ fraction : ℝ, 0 ≤ fraction → fraction ≤ box_size →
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
    {input_count unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {first second : Fin input_count}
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
fewer, cannot be within that error of `input first * input second` on the box. -/
theorem units_needed_are_unbounded_as_the_error_falls
    {input_count : ℕ}
    {first second : Fin input_count}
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
      (∀ input : Fin input_count → ℝ, (∀ position, |input position| ≤ box_size) →
        |GET_RELU_LAYER gains weights biases output_bias input
          - input first * input second| ≤ tolerance) →
      unit_bound < unit_count := by
  refine ⟨box_size ^ 2 / (16 * ((unit_bound : ℝ) + 1) ^ 2), by positivity, ?_⟩
  intro unit_count gains weights biases output_bias is_within
  have room := relu_layer_needs_more_units_as_the_error_falls gains weights
    biases output_bias positions_differ box_size_pos is_within
  by_contra not_more
  push Not at not_more
  have count_le : (unit_count : ℝ) + 1 ≤ (unit_bound : ℝ) + 1 := by
    exact_mod_cast Nat.succ_le_succ not_more
  have count_pos : (0 : ℝ) < (unit_count : ℝ) + 1 := by positivity
  have bound_pos : (0 : ℝ) < (unit_bound : ℝ) + 1 := by positivity
  have squares_le : ((unit_count : ℝ) + 1) ^ 2 ≤ ((unit_bound : ℝ) + 1) ^ 2 :=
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

end SquigglyLine
