/-
SwiGLU: a gate that multiplies, and a smooth ReLU as the gate.

`book/connection-to-gated-layers/gated-layers/README.md` has the plain English of every proof here.

A SwiGLU feed-forward layer maps an input to a sum of units, and each unit is

    swish(gate_weights . input) * (value_weights . input)

with `swish(z) = z * sigmoid(z)`. Two readouts of the input are multiplied,
and one of them first goes through the swish, a ReLU with the corner rounded.
The plain gate (no swish) is the "bilinear" layer. This file proves four
things about it, and nothing about training or about why it works better.

* **One gated unit multiplies.** With the plain gate, one unit computes
  `input[i] * input[j]`. For bits written as `+1` and `-1` that is the
  parity of two bits.
* **Close to zero the swish is a bilinear gate.** For every `input`,
  `swish(input)` is within `input ^ 4 / 48` of `input / 2 + input ^ 2 / 4`.
  So a SwiGLU unit is a bilinear unit plus a small term.
* **A product is steep where its factors are large.** On the box
  `|first_factor|, |second_factor| <= box_size` the product has slope at most
  `box_size` in each factor, and at most `2 * box_size` in the larger of the
  two changes. A SwiGLU unit on the same box has slope at most
  `1.1 * box_size` in the gate and `box_size` in the value.
* **The swish is no steeper than 1.1 and never falls faster than 0.1.**
  `-1/10 <= swish_slope(input) <= 11/10` for every `input`.

Definitions:

| Name              | Meaning                                       |
|-------------------|-----------------------------------------------|
| `GET_SWISH`       | `input * sigmoid(input)`                      |
| `GET_SWISH_SLOPE` | the slope of the swish, as a formula          |
| `GET_READOUT`     | one linear readout of the inputs              |
| `GET_GATED_UNIT`  | the product of two readouts (the plain gate)  |
| `GET_BIT_SIGN`    | a bit as `+1` (off) or `-1` (on)              |
| `GET_SQUARE_BOX`  | the points with both entries within a size    |

Theorems, by part:

* One gated unit multiplies: `readout_of_a_single_weight_is_that_input`,
  `one_gated_unit_computes_the_product_of_two_inputs`,
  `one_gated_unit_computes_the_parity_of_two_bits`.
* Close to zero: `sigmoid_is_a_quarter_line_up_to_a_cube`,
  `swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power`,
  `swish_error_near_zero_is_below_three_millionths`,
  `swiglu_unit_is_a_bilinear_unit_plus_small_terms`.
* Slope of a product: `product_slope_in_one_factor_is_at_most_the_box_size`,
  `product_slope_in_one_factor_can_reach_the_box_size`,
  `product_changes_by_at_most_the_box_size_times_both_changes`,
  `product_is_no_steeper_than_twice_the_box_size_on_a_box`,
  `swish_is_at_most_its_input_in_size`,
  `swiglu_unit_changes_by_at_most_its_slope_in_each_factor`.
* Slope of the swish: `swish_has_the_slope_it_is_given`,
  `swish_slope_is_at_most_one_point_one`,
  `swish_slope_is_at_least_minus_one_tenth`,
  `swish_slope_and_its_mirror_add_to_one`,
  `swish_is_no_steeper_than_one_point_one`,
  `swish_change_is_within_the_slope_bounds_times_the_input_change`.

Not here: that the extremes of the slope sit at `z = +-2.4` (they sit at about
`+-2.3994`, a root of the second derivative, which has no closed form); the
number of ReLU units that `x * y` needs; any claim about training.
-/
import Mathlib.Analysis.SpecialFunctions.Sigmoid
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.MeanValue
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-famous-problems».«parity-is-a-zigzag».ParityZigzag
import «fundamentals-signals-through-depth».«signals-through-depth».Activations

namespace SquigglyLine

open Real NNReal

/-! ## The definitions -/

/-- The swish: the input times its sigmoid. A ReLU with the corner rounded.
Python: `input * sigmoid(input)`. -/
noncomputable def GET_SWISH (input : ℝ) : ℝ :=
  input * sigmoid input

/-- The slope of the swish, written as a formula: `sigmoid + input *
sigmoid * (1 - sigmoid)`.
Python: `s + input * s * (1 - s)` with `s = sigmoid(input)`. -/
noncomputable def GET_SWISH_SLOPE (input : ℝ) : ℝ :=
  sigmoid input + input * (sigmoid input * (1 - sigmoid input))

/-- One linear readout of the inputs: each input times its weight, added up.
Python: `weights @ input`. -/
def GET_READOUT
    {input_count : ℕ}
    (weights : Fin input_count → ℝ)
    (input : Fin input_count → ℝ) : ℝ :=
  ∑ position, weights position * input position

/-- One gated unit with the plain gate: the product of two readouts of the
same input. This is the "bilinear" layer; the SwiGLU unit puts a swish on
the first.
Python: `(gate_weights @ input) * (value_weights @ input)`. -/
def GET_GATED_UNIT
    {input_count : ℕ}
    (gate_weights : Fin input_count → ℝ)
    (value_weights : Fin input_count → ℝ)
    (input : Fin input_count → ℝ) : ℝ :=
  GET_READOUT gate_weights input * GET_READOUT value_weights input

/-- A bit as a sign: `+1` for an off bit and `-1` for an on bit.
Python: `-1.0 if bit else 1.0`. -/
def GET_BIT_SIGN (bit : Bool) : ℝ :=
  if bit then -1 else 1

/-- The points of the plane whose two entries are both within `box_size` of
zero.
Python: `{(first, second) : abs(first) <= box_size
and abs(second) <= box_size}`. -/
def GET_SQUARE_BOX (box_size : ℝ) : Set (ℝ × ℝ) :=
  Set.Icc (-box_size) box_size ×ˢ Set.Icc (-box_size) box_size

/-! ## One gated unit multiplies -/

/-- A readout whose only weight is a `1` at one position reads that input. -/
theorem readout_of_a_single_weight_is_that_input
    {input_count : ℕ}
    (position : Fin input_count)
    (input : Fin input_count → ℝ) :
    let weights : Fin input_count → ℝ := Pi.single position 1
    let readout := GET_READOUT weights input
    readout = input position := by
  unfold_named_pieces
  simp [GET_READOUT, Pi.single_apply]

/-- **One gated unit computes the product of two inputs.** With a `1` at
position `first` in the gate and a `1` at position `second` in the value, the
plain gated unit outputs `input first * input second`. -/
theorem one_gated_unit_computes_the_product_of_two_inputs
    {input_count : ℕ}
    (first : Fin input_count)
    (second : Fin input_count)
    (input : Fin input_count → ℝ) :
    let gate_weights : Fin input_count → ℝ := Pi.single first 1  -- a 1 at `first`
    let value_weights : Fin input_count → ℝ := Pi.single second 1  -- a 1 at `second`
    let unit_output := GET_GATED_UNIT gate_weights value_weights input
    let product := input first * input second
    unit_output = product := by
  unfold_named_pieces
  simp [GET_GATED_UNIT, GET_READOUT, Pi.single_apply]

/-- **One gated unit computes the parity of two bits.** Write each bit as
`+1` (off) or `-1` (on). The unit that multiplies the two signs outputs `+1`
when the parity is 0 and `-1` when it is 1, so the parity is
`(1 - unit_output) / 2`. -/
theorem one_gated_unit_computes_the_parity_of_two_bits
    (bits : BitString 2) :
    let signs : Fin 2 → ℝ := fun position => GET_BIT_SIGN (bits position)
    let gate_weights : Fin 2 → ℝ := Pi.single 0 1  -- reads the first sign
    let value_weights : Fin 2 → ℝ := Pi.single 1 1  -- reads the second sign
    let unit_output := GET_GATED_UNIT gate_weights value_weights signs
    let parity := GET_PARITY bits
    let parity_from_unit := (1 - unit_output) / 2  -- +1 maps to 0 and -1 maps to 1
    parity = parity_from_unit := by
  unfold_named_pieces
  simp only [GET_GATED_UNIT, GET_READOUT, GET_PARITY, COUNT_ONES,
    Fin.sum_univ_two]
  rcases first_bit : bits 0 <;> rcases second_bit : bits 1 <;>
    simp [GET_BIT_SIGN]

/-! ## Close to zero, the swish is half the input plus a small square -/

/-- The sigmoid minus the line `1/2 + input/4` never rises as the input
rises. -/
lemma sigmoid_above_its_quarter_line_never_rises :
    let sigmoid_gap := fun input : ℝ => sigmoid input - 1 / 2 - input / 4
    Antitone sigmoid_gap := by
  unfold_named_pieces
  have has_slope : ∀ input : ℝ, HasDerivAt
      (fun input : ℝ => sigmoid input - 1 / 2 - input / 4)
      (sigmoid input * (1 - sigmoid input) - 1 / 4) input := by
    intro input
    have slope_of_parts := ((hasDerivAt_sigmoid input).sub_const (1 / 2)).sub
      ((hasDerivAt_id input).div_const 4)
    convert slope_of_parts using 1
    funext point
    simp
  refine antitone_of_deriv_nonpos
    (fun input => (has_slope input).differentiableAt) fun input => ?_
  rw [(has_slope input).deriv]
  nlinarith [sq_nonneg (sigmoid input - 1 / 2)]

/-- The sigmoid is within a quarter of the input from one half:
`|sigmoid input - 1/2| <= |input| / 4`. -/
lemma sigmoid_is_within_a_quarter_of_the_input_of_one_half
    (input : ℝ) :
    let distance_from_half := |sigmoid input - 1 / 2|
    let quarter_of_input := |input| / 4  -- the slope of the sigmoid at 0 is 1/4
    distance_from_half ≤ quarter_of_input := by
  unfold_named_pieces
  have never_rises := sigmoid_above_its_quarter_line_never_rises
  have at_zero : sigmoid 0 - 1 / 2 - 0 / 4 = 0 := by simp
  rcases le_total 0 input with input_nonneg | input_nonpos
  · have below_line : sigmoid input - 1 / 2 - input / 4 ≤ 0 := by
      have := never_rises input_nonneg
      simpa [at_zero] using this
    have above_half : 1 / 2 ≤ sigmoid input := by
      have := sigmoid_monotone input_nonneg
      simpa using this
    rw [abs_of_nonneg input_nonneg, abs_of_nonneg (by linarith)]
    linarith
  · have above_line : 0 ≤ sigmoid input - 1 / 2 - input / 4 := by
      have := never_rises input_nonpos
      simpa [at_zero] using this
    have below_half : sigmoid input ≤ 1 / 2 := by
      have := sigmoid_monotone input_nonpos
      simpa using this
    rw [abs_of_nonpos input_nonpos, abs_of_nonpos (by linarith)]
    linarith

/-- The sigmoid minus the line `1/2 + input/4` plus `input ^ 3 / 48` never
falls as the input rises. -/
lemma sigmoid_gap_with_a_cube_never_falls :
    let sigmoid_gap_with_cube := fun input : ℝ =>
      sigmoid input - 1 / 2 - input / 4 + input ^ 3 / 48
    Monotone sigmoid_gap_with_cube := by
  unfold_named_pieces
  have has_slope : ∀ input : ℝ, HasDerivAt
      (fun input : ℝ => sigmoid input - 1 / 2 - input / 4 + input ^ 3 / 48)
      (sigmoid input * (1 - sigmoid input) - 1 / 4 + input ^ 2 / 16)
      input := by
    intro input
    have slope_of_parts := (((hasDerivAt_sigmoid input).sub_const (1 / 2)).sub
      ((hasDerivAt_id input).div_const 4)).add
      ((hasDerivAt_pow 3 input).div_const 48)
    convert slope_of_parts using 1
    · funext point
      simp
    · simp
      ring
  refine monotone_of_deriv_nonneg
    (fun input => (has_slope input).differentiableAt) fun input => ?_
  rw [(has_slope input).deriv]
  have within := abs_le.mp
    (sigmoid_is_within_a_quarter_of_the_input_of_one_half input)
  have square_bound : (sigmoid input - 1 / 2) ^ 2 ≤ (|input| / 4) ^ 2 :=
    sq_le_sq' within.1 within.2
  have abs_square : |input| ^ 2 = input ^ 2 := sq_abs input
  nlinarith [square_bound, abs_square]

/-- **The sigmoid is a quarter line up to a cube.** For every `input`,
`|sigmoid input - (1/2 + input/4)| <= |input| ^ 3 / 48`. -/
theorem sigmoid_is_a_quarter_line_up_to_a_cube
    (input : ℝ) :
    let quarter_line := 1 / 2 + input / 4  -- the sigmoid at 0 and its slope there
    let error := |sigmoid input - quarter_line|
    let cube_bound := |input| ^ 3 / 48  -- the first term the line leaves out
    error ≤ cube_bound := by
  unfold_named_pieces
  have never_rises := sigmoid_above_its_quarter_line_never_rises
  have never_falls := sigmoid_gap_with_a_cube_never_falls
  have at_zero : sigmoid 0 - 1 / 2 - 0 / 4 = 0 := by simp
  have at_zero_with_cube : sigmoid 0 - 1 / 2 - 0 / 4 + 0 ^ 3 / 48 = 0 := by
    simp
  rcases le_total 0 input with input_nonneg | input_nonpos
  · have below_line : sigmoid input - 1 / 2 - input / 4 ≤ 0 := by
      have := never_rises input_nonneg
      simpa [at_zero] using this
    have above_cube : 0 ≤ sigmoid input - 1 / 2 - input / 4 + input ^ 3 / 48 :=
      by
        have := never_falls input_nonneg
        simpa [at_zero_with_cube] using this
    rw [abs_of_nonneg input_nonneg, abs_le]
    constructor <;> linarith
  · have above_line : 0 ≤ sigmoid input - 1 / 2 - input / 4 := by
      have := never_rises input_nonpos
      simpa [at_zero] using this
    have below_cube : sigmoid input - 1 / 2 - input / 4 + input ^ 3 / 48 ≤ 0 :=
      by
        have := never_falls input_nonpos
        simpa [at_zero_with_cube] using this
    rw [abs_of_nonpos input_nonpos, abs_le]
    constructor <;> nlinarith [pow_two_nonneg input]

/-- **Close to zero the swish is half its input plus a quarter of its
square.** For every `input`,
`|swish input - (input / 2 + input ^ 2 / 4)| <= input ^ 4 / 48`. -/
theorem swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power
    (input : ℝ) :
    let swish_value := GET_SWISH input
    let bilinear_part := input / 2 + input ^ 2 / 4
    let error := |swish_value - bilinear_part|
    let fourth_power_bound := input ^ 4 / 48  -- input times the cube bound
    error ≤ fourth_power_bound := by
  unfold_named_pieces
  have sigmoid_error := sigmoid_is_a_quarter_line_up_to_a_cube input
  simp only at sigmoid_error
  have swish_error_is_input_times_sigmoid_error :
      GET_SWISH input - (input / 2 + input ^ 2 / 4)
        = input * (sigmoid input - (1 / 2 + input / 4)) := by
    unfold GET_SWISH
    ring
  rw [swish_error_is_input_times_sigmoid_error, abs_mul]
  have fourth_power : |input| ^ 4 = input ^ 4 := by
    rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, pow_mul, sq_abs]
  calc |input| * |sigmoid input - (1 / 2 + input / 4)|
      ≤ |input| * (|input| ^ 3 / 48) :=
        mul_le_mul_of_nonneg_left sigmoid_error (abs_nonneg input)
    _ = input ^ 4 / 48 := by rw [← fourth_power]; ring

/-- At `|input| <= 1/10` the swish differs from `input / 2 + input ^ 2 / 4` by
less than `3e-6`. -/
theorem swish_error_near_zero_is_below_three_millionths
    (input : ℝ)
    (input_is_small : |input| ≤ 1 / 10) :
    let swish_value := GET_SWISH input
    let bilinear_part := input / 2 + input ^ 2 / 4
    let error := |swish_value - bilinear_part|
    let three_millionths : ℝ := 3 / 1000000  -- (1/10) ^ 4 / 48 is about 2.1e-6
    error < three_millionths := by
  unfold_named_pieces
  have fourth_power_bound :=
    swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power input
  simp only at fourth_power_bound
  have square_is_small : input ^ 2 ≤ 1 / 100 := by
    have := sq_le_sq' (abs_le.mp input_is_small).1 (abs_le.mp input_is_small).2
    nlinarith [sq_abs input]
  have fourth_power_is_small : input ^ 4 ≤ 1 / 10000 := by
    have : input ^ 4 = (input ^ 2) ^ 2 := by ring
    rw [this]
    nlinarith [sq_nonneg input]
  linarith

/-- **A SwiGLU unit is a bilinear unit plus a small term.** With gate
`gate` and value `value`, `swish(gate) * value` is within `gate ^ 4 *
|value| / 48` of the bilinear unit `(gate / 2 + gate ^ 2 / 4) * value`. -/
theorem swiglu_unit_is_a_bilinear_unit_plus_small_terms
    (gate : ℝ)
    (value : ℝ) :
    let swiglu_output := GET_SWISH gate * value
    let bilinear_output := (gate / 2 + gate ^ 2 / 4) * value
    let error := |swiglu_output - bilinear_output|
    let error_bound := gate ^ 4 * |value| / 48
    error ≤ error_bound := by
  unfold_named_pieces
  have swish_error :=
    swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power gate
  simp only at swish_error
  rw [← sub_mul, abs_mul]
  calc |GET_SWISH gate - (gate / 2 + gate ^ 2 / 4)| * |value|
      ≤ (gate ^ 4 / 48) * |value| :=
        mul_le_mul_of_nonneg_right swish_error (abs_nonneg value)
    _ = gate ^ 4 * |value| / 48 := by ring

/-! ## The slope of the swish -/

/-- The slope formula `GET_SWISH_SLOPE` is the slope of the swish. -/
theorem swish_has_the_slope_it_is_given
    (input : ℝ) :
    let swish_slope := GET_SWISH_SLOPE input
    HasDerivAt GET_SWISH swish_slope input := by
  unfold_named_pieces
  have product_slope := (hasDerivAt_id input).mul (hasDerivAt_sigmoid input)
  convert product_slope using 1
  · funext point
    simp [GET_SWISH]
  · simp [GET_SWISH_SLOPE]

/-- The swish slope at `input` and at `-input` add to one: the swish minus
half its input is even. -/
theorem swish_slope_and_its_mirror_add_to_one
    (input : ℝ) :
    let slope := GET_SWISH_SLOPE input
    let mirror_slope := GET_SWISH_SLOPE (-input)
    slope + mirror_slope = 1 := by
  unfold_named_pieces
  unfold GET_SWISH_SLOPE
  rw [sigmoid_neg]
  ring

/-- A bound for the input: `input <= e^input / 10 + 11 e^(-input) / 10 + 6/5`.
The constants are those for which `e^input = 11` is the point of nearest
approach, and `log 11 < 12/5` closes the gap. -/
lemma input_is_at_most_exponential_sum_bound
    (input : ℝ) :
    let exponential_sum_bound :=
      exp input / 10 + 11 * exp (-input) / 10 + 6 / 5  -- touches the input where exp input = 11
    input ≤ exponential_sum_bound := by
  unfold_named_pieces
  have eleven_below_exp : (11 : ℝ) < exp (12 / 5) := by
    have partial_sum := Real.sum_le_exp_of_nonneg
      (show (0 : ℝ) ≤ 12 / 5 by norm_num) 9
    refine lt_of_lt_of_le ?_ partial_sum
    norm_num [Finset.sum_range_succ, Nat.factorial]
  have log_eleven_below : log 11 < 12 / 5 :=
    (Real.log_lt_iff_lt_exp (by norm_num)).mpr eleven_below_exp
  have exp_pos_value : 0 < exp input := exp_pos input
  have log_bound := Real.log_le_sub_one_of_pos
    (show 0 < exp input / 11 by positivity)
  rw [Real.log_div exp_pos_value.ne' (by norm_num), Real.log_exp] at log_bound
  have gap : exp input / 10 + 11 * exp (-input) / 10 + 6 / 5
      - (7 / 5 + exp input / 11)
        = (exp input - 11) ^ 2 / (110 * exp input) := by
    rw [Real.exp_neg]
    field_simp
    ring
  have gap_nonneg : 0 ≤ (exp input - 11) ^ 2 / (110 * exp input) := by
    positivity
  linarith

/-- **The swish slope is at most 11/10.** -/
theorem swish_slope_is_at_most_one_point_one
    (input : ℝ) :
    let slope := GET_SWISH_SLOPE input
    let upper_limit : ℝ := 11 / 10  -- the largest slope is 1.0998..., near input = 2.4
    slope ≤ upper_limit := by
  unfold_named_pieces
  unfold GET_SWISH_SLOPE
  have exp_neg_pos : 0 < exp (-input) := exp_pos _
  set sigmoid_value := sigmoid input with sigmoid_value_def
  set exp_neg_value := exp (-input) with exp_neg_value_def
  have sigmoid_times_one_plus : sigmoid_value * (1 + exp_neg_value) = 1 := by
    rw [sigmoid_value_def, sigmoid_def]
    field_simp
    rfl
  have one_minus_sigmoid : 1 - sigmoid_value = sigmoid_value * exp_neg_value :=
    by linarith
  -- the bound on the input, multiplied through by `exp (-input)`
  have input_bound := input_is_at_most_exponential_sum_bound input
  simp only at input_bound
  have exp_times_exp_neg : exp input * exp_neg_value = 1 := by
    rw [exp_neg_value_def, ← Real.exp_add]
    simp
  have scaled_bound :
      input * exp_neg_value ≤ 1 / 10 + 6 / 5 * exp_neg_value
        + 11 / 10 * exp_neg_value ^ 2 := by
    have := mul_le_mul_of_nonneg_right input_bound exp_neg_pos.le
    nlinarith [exp_times_exp_neg]
  have square_of_sigmoid_bound :
      sigmoid_value ^ 2 * (input * exp_neg_value)
        ≤ sigmoid_value * (1 / 10 + 11 / 10 * exp_neg_value) := by
    calc sigmoid_value ^ 2 * (input * exp_neg_value)
        ≤ sigmoid_value ^ 2 * (1 / 10 + 6 / 5 * exp_neg_value
          + 11 / 10 * exp_neg_value ^ 2) :=
          mul_le_mul_of_nonneg_left scaled_bound (sq_nonneg _)
      _ = sigmoid_value * (1 / 10 + 11 / 10 * exp_neg_value)
          * (sigmoid_value * (1 + exp_neg_value)) := by ring
      _ = sigmoid_value * (1 / 10 + 11 / 10 * exp_neg_value) := by
          rw [sigmoid_times_one_plus, mul_one]
  rw [one_minus_sigmoid]
  nlinarith [square_of_sigmoid_bound, sigmoid_times_one_plus]

/-- **The swish slope is at least -1/10.** -/
theorem swish_slope_is_at_least_minus_one_tenth
    (input : ℝ) :
    let slope := GET_SWISH_SLOPE input
    let lower_limit : ℝ := -1 / 10  -- the smallest slope is -0.0998..., near input = -2.4
    lower_limit ≤ slope := by
  unfold_named_pieces
  have mirror_adds_to_one := swish_slope_and_its_mirror_add_to_one input
  have mirror_at_most := swish_slope_is_at_most_one_point_one (-input)
  simp only at mirror_adds_to_one mirror_at_most
  linarith

/-- **The swish is no steeper than 11/10.** -/
theorem swish_is_no_steeper_than_one_point_one :
    let slope_limit : SlopeLimit := 11 / 10  -- the swish slope is at most 1.0998...
    LipschitzWith slope_limit GET_SWISH := by
  unfold_named_pieces
  refine lipschitzWith_of_nnnorm_deriv_le
    (fun input => (swish_has_the_slope_it_is_given input).differentiableAt)
    fun input => ?_
  rw [(swish_has_the_slope_it_is_given input).deriv, ← NNReal.coe_le_coe,
    coe_nnnorm, Real.norm_eq_abs]
  have upper := swish_slope_is_at_most_one_point_one input
  have lower := swish_slope_is_at_least_minus_one_tenth input
  simp only at upper lower
  rw [abs_le]
  push_cast
  constructor <;> linarith

/-- **The swish changes by between -1/10 and 11/10 of the input change.** For
`first_input <= second_input`, the swish rises by at most `11/10` times the
move and falls by at most `1/10` times the move. -/
theorem swish_change_is_within_the_slope_bounds_times_the_input_change
    (first_input second_input : ℝ)
    (inputs_in_order : first_input ≤ second_input) :
    let change_of_swish := GET_SWISH second_input - GET_SWISH first_input
    let change_of_input := second_input - first_input
    let lowest_change := -1 / 10 * change_of_input  -- the swish falls at most 1/10 per unit
    let highest_change := 11 / 10 * change_of_input  -- the swish rises at most 11/10 per unit
    let change_is_above_lowest := lowest_change ≤ change_of_swish
    let change_is_below_highest := change_of_swish ≤ highest_change
    change_is_above_lowest ∧ change_is_below_highest := by
  unfold_named_pieces
  -- Add `1/10` per unit and the swish never falls; take away `11/10` per unit
  -- and it never rises.
  have has_slope_plus : ∀ input : ℝ, HasDerivAt
      (fun input : ℝ => GET_SWISH input + 1 / 10 * input)
      (GET_SWISH_SLOPE input + 1 / 10) input := by
    intro input
    have := (swish_has_the_slope_it_is_given input).add
      ((hasDerivAt_id input).const_mul (1 / 10))
    convert this using 1
    · funext point
      simp
    · simp
  have has_slope_minus : ∀ input : ℝ, HasDerivAt
      (fun input : ℝ => GET_SWISH input - 11 / 10 * input)
      (GET_SWISH_SLOPE input - 11 / 10) input := by
    intro input
    have := (swish_has_the_slope_it_is_given input).sub
      ((hasDerivAt_id input).const_mul (11 / 10))
    convert this using 1
    · funext point
      simp
    · simp
  have never_falls_faster : Monotone fun input : ℝ =>
      GET_SWISH input + 1 / 10 * input := by
    refine monotone_of_deriv_nonneg
      (fun input => (has_slope_plus input).differentiableAt) fun input => ?_
    rw [(has_slope_plus input).deriv]
    have := swish_slope_is_at_least_minus_one_tenth input
    simp only at this
    linarith
  have never_rises_faster : Antitone fun input : ℝ =>
      GET_SWISH input - 11 / 10 * input := by
    refine antitone_of_deriv_nonpos
      (fun input => (has_slope_minus input).differentiableAt) fun input => ?_
    rw [(has_slope_minus input).deriv]
    have := swish_slope_is_at_most_one_point_one input
    simp only at this
    linarith
  have lower := never_falls_faster inputs_in_order
  have upper := never_rises_faster inputs_in_order
  simp only at lower upper
  constructor <;> linarith

/-! ## The slope of a product on a box -/

/-- **A product has slope at most the box size in one factor.** If the other
factor has size at most `box_size`, moving one factor changes the product by
at most `box_size` times the move. -/
theorem product_slope_in_one_factor_is_at_most_the_box_size
    (box_size : ℝ)
    (factor : ℝ)
    (other_factor : ℝ)
    (fixed_factor : ℝ)
    (fixed_factor_in_box : |fixed_factor| ≤ box_size) :
    let change_of_product :=
      |factor * fixed_factor - other_factor * fixed_factor|
    let change_of_factor := |factor - other_factor|
    change_of_product ≤ box_size * change_of_factor := by
  unfold_named_pieces
  rw [← sub_mul, abs_mul, mul_comm]
  exact mul_le_mul_of_nonneg_right fixed_factor_in_box (abs_nonneg _)

/-- The bound `box_size` for the slope of a product in one factor cannot be
lowered: with the other factor at `box_size`, the change is exactly
`box_size` times the move. -/
theorem product_slope_in_one_factor_can_reach_the_box_size
    (box_size : ℝ)
    (box_size_nonneg : 0 ≤ box_size)
    (factor other_factor : ℝ) :
    let change_of_product := |factor * box_size - other_factor * box_size|
    let change_of_factor := |factor - other_factor|
    change_of_product = box_size * change_of_factor := by
  unfold_named_pieces
  rw [← sub_mul, abs_mul, abs_of_nonneg box_size_nonneg, mul_comm]

/-- **A product on a box has slope at most the box size in each factor.**
For `|first_factor| <= box_size` and `|other_second_factor| <= box_size`,
`|first_factor * second_factor - other_first_factor * other_second_factor|`
is at most `box_size * (|first change| + |second change|)`. -/
theorem product_changes_by_at_most_the_box_size_times_both_changes
    (box_size : ℝ)
    (first_factor : ℝ)
    (second_factor : ℝ)
    (other_first_factor : ℝ)
    (other_second_factor : ℝ)
    (first_factor_in_box : |first_factor| ≤ box_size)
    (other_second_factor_in_box : |other_second_factor| ≤ box_size) :
    let change_of_product :=
      |first_factor * second_factor
        - other_first_factor * other_second_factor|
    let change_of_first := |first_factor - other_first_factor|
    let change_of_second := |second_factor - other_second_factor|
    let change_bound := box_size * (change_of_first + change_of_second)
    change_of_product ≤ change_bound := by
  unfold_named_pieces
  -- move the second factor first, then the first factor
  have split_the_change :
      first_factor * second_factor - other_first_factor * other_second_factor
        = first_factor * (second_factor - other_second_factor)
          + (first_factor - other_first_factor) * other_second_factor := by
    ring
  rw [split_the_change]
  calc |first_factor * (second_factor - other_second_factor)
        + (first_factor - other_first_factor) * other_second_factor|
      ≤ |first_factor * (second_factor - other_second_factor)|
        + |(first_factor - other_first_factor) * other_second_factor| :=
        abs_add_le _ _
    _ = |first_factor| * |second_factor - other_second_factor|
        + |first_factor - other_first_factor| * |other_second_factor| := by
        rw [abs_mul, abs_mul]
    _ ≤ box_size * |second_factor - other_second_factor|
        + |first_factor - other_first_factor| * box_size := by
        gcongr
    _ = box_size * (|first_factor - other_first_factor|
        + |second_factor - other_second_factor|) := by ring

/-- **A product is no steeper than twice the box size on a box.** On the
points with both entries of size at most `box_size` the product has slope at
most `2 * box_size`, when the distance between points is the larger of the two
changes. -/
theorem product_is_no_steeper_than_twice_the_box_size_on_a_box
    (box_size : ℝ≥0) :
    let box := GET_SQUARE_BOX box_size
    let product := fun pair : ℝ × ℝ => pair.1 * pair.2
    let slope_limit : SlopeLimit := 2 * box_size  -- one box size per factor
    LipschitzOnWith slope_limit product box := by
  unfold_named_pieces
  refine LipschitzOnWith.of_dist_le_mul fun pair pair_in_box other_pair
    other_pair_in_box => ?_
  obtain ⟨first_in_box, second_in_box⟩ := pair_in_box
  obtain ⟨other_first_in_box, other_second_in_box⟩ := other_pair_in_box
  have first_size : |pair.1| ≤ box_size := abs_le.mpr first_in_box
  have other_second_size : |other_pair.2| ≤ box_size :=
    abs_le.mpr other_second_in_box
  have both_changes :=
    product_changes_by_at_most_the_box_size_times_both_changes box_size
      pair.1 pair.2 other_pair.1 other_pair.2 first_size other_second_size
  simp only at both_changes
  have first_change_is_at_most_distance :
      |pair.1 - other_pair.1| ≤ dist pair other_pair := by
    rw [← Real.dist_eq]
    exact le_trans (le_max_left _ _) (le_of_eq (Prod.dist_eq).symm)
  have second_change_is_at_most_distance :
      |pair.2 - other_pair.2| ≤ dist pair other_pair := by
    rw [← Real.dist_eq]
    exact le_trans (le_max_right _ _) (le_of_eq (Prod.dist_eq).symm)
  rw [Real.dist_eq]
  push_cast
  have box_size_nonneg : (0 : ℝ) ≤ box_size := box_size.coe_nonneg
  nlinarith [mul_le_mul_of_nonneg_left
    (add_le_add first_change_is_at_most_distance
      second_change_is_at_most_distance) box_size_nonneg]

/-- The swish is no larger in size than its input:
`|swish input| <= |input|`. -/
theorem swish_is_at_most_its_input_in_size
    (input : ℝ) :
    let swish_size := |GET_SWISH input|
    let input_size := |input|
    swish_size ≤ input_size := by
  unfold_named_pieces
  unfold GET_SWISH
  rw [abs_mul, abs_of_pos (sigmoid_pos input)]
  calc |input| * sigmoid input ≤ |input| * 1 :=
        mul_le_mul_of_nonneg_left (sigmoid_le_one input) (abs_nonneg input)
    _ = |input| := mul_one _

/-- **A SwiGLU unit on a box.** For gates of size at most `box_size`, and
`|value|, |other_value| <= box_size`, the unit `swish(gate) * value` changes by
at most `box_size * (11/10 * |gate change| + |value change|)`: the slope is
`1.1 * box_size` in the gate and `box_size` in the value. -/
theorem swiglu_unit_changes_by_at_most_its_slope_in_each_factor
    (box_size : ℝ)
    (gate : ℝ)
    (other_gate : ℝ)
    (value : ℝ)
    (other_value : ℝ)
    (gate_in_box : |gate| ≤ box_size)
    (other_value_in_box : |other_value| ≤ box_size) :
    let unit_output := GET_SWISH gate * value
    let other_unit_output := GET_SWISH other_gate * other_value
    let change_of_unit := |unit_output - other_unit_output|
    let change_of_gate := |gate - other_gate|
    let change_of_value := |value - other_value|
    let slope_of_swish : ℝ := 11 / 10  -- from the bound on the swish slope
    let change_bound :=
      box_size * (slope_of_swish * change_of_gate + change_of_value)
    change_of_unit ≤ change_bound := by
  unfold_named_pieces
  have swish_in_box : |GET_SWISH gate| ≤ box_size :=
    le_trans (swish_is_at_most_its_input_in_size gate) gate_in_box
  have both_changes :=
    product_changes_by_at_most_the_box_size_times_both_changes box_size
      (GET_SWISH gate) value (GET_SWISH other_gate) other_value swish_in_box
      other_value_in_box
  simp only at both_changes
  have swish_change :
      |GET_SWISH gate - GET_SWISH other_gate|
        ≤ 11 / 10 * |gate - other_gate| := by
    have := swish_is_no_steeper_than_one_point_one.dist_le_mul gate other_gate
    simpa [Real.dist_eq] using this
  have box_size_nonneg : 0 ≤ box_size := le_trans (abs_nonneg _) gate_in_box
  nlinarith [mul_le_mul_of_nonneg_left swish_change box_size_nonneg]

end SquigglyLine
