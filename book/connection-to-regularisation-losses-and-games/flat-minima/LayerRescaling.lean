/-
Flat minima when one layer is scaled up and the next is scaled down.

`Reparam.lean` (in the folder `symmetry`) rescales all the parameters of a
model at once: the loss gets flatter by `c²` and every fit moves `|c|` times
farther away. A deep network has a second kind of rescaling, of part of the
parameters: multiply the weights of one layer by `c` and divide the weights of
the next layer by `c`. With a ReLU between them the function does not change.
This file does that for the smallest models that have it.

The plain English of the proofs.

* A ReLU passes a positive scale through: `relu (c × x) = c × relu x` for
  `c ≥ 0` (`a_relu_passes_a_positive_scale_through`). The larger of `c × x`
  and zero is `c` times the larger of `x` and zero, because multiplying by a
  number that is not negative keeps the order.
* So a hidden unit `outer × relu (inner × input)` gives the same output when
  `inner` is multiplied by `c > 0` and `outer` is divided by `c`
  (`scaling_one_layer_up_and_the_next_down_keeps_the_output`): the `c` comes
  out of the ReLU and cancels.
* The product model, `outer × inner`, is the same without the ReLU. Its
  strength, the squared length of the gradient of the output, is
  `outer² + inner²` (`ProductModel.GET_STRENGTH`), and at a fit that is the
  sharpness of the loss. After the rescaling it is
  `outer² / c² + c² × inner²`
  (`the_strength_after_scaling_the_layers`).
* That number can be made larger than any bound
  (`a_fit_can_be_made_as_sharp_as_you_like`): if `inner` is not zero, take
  `c² = (bound + 1) / inner²`. Then the second term alone is `bound + 1`. So a
  sharp valley says nothing about the function.
* It cannot be made smaller than twice the size of the output
  (`no_scaling_of_the_layers_is_flatter_than_twice_the_output`):
  `(outer / c − c × inner)²` is not negative, and multiplied out that is
  `outer² / c² + c² × inner² − 2 × outer × inner`; the same with a plus sign
  gives the other sign of the output. So flatness has a floor that belongs to
  the function, and the balanced way of writing the model reaches it
  (`ProductModel.the_flattest_fit_is_the_balanced_one`).
* What a flat place buys, with the units fixed: for a loss that is
  `strength / 2 × weight²` along one direction, moving the weight by `shift`
  up and by `shift` down costs `strength / 2 × shift²` on average
  (`the_mean_cost_of_a_shift_of_the_weight_is_half_the_strength_times_the_shift_squared`).
  A flat place is one where an error in the weights is cheap.
* If the shift is a fixed share of the weight, the cost does not change when
  the weight is multiplied by `c` and the strength divided by `c²`
  (`the_cost_of_a_relative_shift_does_not_change_under_rescaling`). So for
  one weight, sharpness times the square of that weight is a flatness that
  rescaling cannot fake. For two layers the sharpness of the whole fit times
  the squared size of all the weights is not such a number: scaling one layer
  up and the next down changes it (measured on the page). What is kept there
  is the cost of shifting each layer by a share of itself
  (`the_cost_of_shifting_each_layer_by_a_share_of_itself_does_not_change_under_scaling_the_layers`).
* At a fit the sharpness, the largest curvature of the loss, is
  `outer² + inner²`
  (`the_sharpness_of_a_fit_of_two_weights_in_a_row_is_the_sum_of_their_squares`).

Definitions: `APPLY_RELU`, `GET_HIDDEN_UNIT_OUTPUT`, `GET_LOSS_ALONG_A_DIRECTION`.
-/
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-how-training-works».«edge-of-stability».ProductModel

namespace SquigglyLine

namespace LayerRescaling

open ProductModel

/-- The ReLU of a number.

PyTorch: `torch.relu(x)` -/
def APPLY_RELU (x : ℝ) : ℝ :=
  max x 0

/-- The output of one hidden unit with a ReLU.

PyTorch: `outer * torch.relu(inner * input)` -/
def GET_HIDDEN_UNIT_OUTPUT (outer inner input : ℝ) : ℝ :=
  outer * APPLY_RELU (inner * input)

/-- The loss along one direction of the weights, with the lowest point at zero.

PyTorch: `strength / 2 * weight ** 2` -/
noncomputable def GET_LOSS_ALONG_A_DIRECTION (strength weight : ℝ) : ℝ :=
  strength / 2 * weight ^ 2

/-- **A ReLU passes a positive scale through.** -/
theorem a_relu_passes_a_positive_scale_through
    {scale : ℝ}
    (scale_nonneg : 0 ≤ scale)
    (x : ℝ) :
    APPLY_RELU (scale * x) = scale * APPLY_RELU x := by
  unfold APPLY_RELU
  rw [mul_max_of_nonneg _ _ scale_nonneg, mul_zero]

/-- **Scaling one layer up and the next down keeps the output.** -/
theorem scaling_one_layer_up_and_the_next_down_keeps_the_output
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (outer inner input : ℝ) :
    let scaled_outer := outer / scale
    let scaled_inner := scale * inner
    GET_HIDDEN_UNIT_OUTPUT scaled_outer scaled_inner input
      = GET_HIDDEN_UNIT_OUTPUT outer inner input := by
  unfold_named_pieces
  unfold GET_HIDDEN_UNIT_OUTPUT
  rw [mul_assoc, a_relu_passes_a_positive_scale_through scale_pos.le]
  field_simp

/-- **The strength after scaling the layers.** -/
theorem the_strength_after_scaling_the_layers
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (outer inner : ℝ) :
    let scaled_outer := outer / scale
    let scaled_inner := scale * inner
    GET_STRENGTH scaled_outer scaled_inner
      = outer ^ 2 / scale ^ 2 + scale ^ 2 * inner ^ 2
      ∧ scaled_outer * scaled_inner = outer * inner := by
  unfold_named_pieces
  unfold GET_STRENGTH
  have scale_ne_zero : scale ≠ 0 := scale_pos.ne'
  constructor
  · field_simp
  · field_simp

/-- **A fit can be made as sharp as you like.** For every bound there is a
scaling of the layers that keeps the output and has a strength above the
bound. -/
theorem a_fit_can_be_made_as_sharp_as_you_like
    (outer : ℝ)
    {inner : ℝ}
    (inner_ne_zero : inner ≠ 0)
    (bound : ℝ) :
    ∃ scale : ℝ, 0 < scale ∧
      (outer / scale) * (scale * inner) = outer * inner ∧
      bound < GET_STRENGTH (outer / scale) (scale * inner) := by
  -- Take `scale² = (|bound| + 1) / inner²`.
  have inner_squared_pos : 0 < inner ^ 2 := by positivity
  have target_pos : 0 < (|bound| + 1) / inner ^ 2 := by positivity
  refine ⟨Real.sqrt ((|bound| + 1) / inner ^ 2), Real.sqrt_pos.mpr target_pos, ?_, ?_⟩
  · have scale_ne_zero : Real.sqrt ((|bound| + 1) / inner ^ 2) ≠ 0 :=
      (Real.sqrt_pos.mpr target_pos).ne'
    field_simp
  · unfold GET_STRENGTH
    have scale_squared :
        Real.sqrt ((|bound| + 1) / inner ^ 2) ^ 2 = (|bound| + 1) / inner ^ 2 :=
      Real.sq_sqrt target_pos.le
    have second_term :
        (Real.sqrt ((|bound| + 1) / inner ^ 2) * inner) ^ 2 = |bound| + 1 := by
      rw [mul_pow, scale_squared]
      field_simp
    have first_term_nonneg :
        0 ≤ (outer / Real.sqrt ((|bound| + 1) / inner ^ 2)) ^ 2 := sq_nonneg _
    have bound_le : bound ≤ |bound| := le_abs_self bound
    linarith

/-- **No scaling of the layers is flatter than twice the output.** -/
theorem no_scaling_of_the_layers_is_flatter_than_twice_the_output
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (outer inner : ℝ) :
    2 * |outer * inner| ≤ GET_STRENGTH (outer / scale) (scale * inner) := by
  unfold GET_STRENGTH
  have scale_ne_zero : scale ≠ 0 := scale_pos.ne'
  have product_is_kept : (outer / scale) * (scale * inner) = outer * inner := by
    field_simp
  have minus_square := sq_nonneg (outer / scale - scale * inner)
  have plus_square := sq_nonneg (outer / scale + scale * inner)
  have product_is_at_most_half_the_strength :
      |(outer / scale) * (scale * inner)|
        ≤ ((outer / scale) ^ 2 + (scale * inner) ^ 2) / 2 := by
    rw [abs_le]
    constructor <;> nlinarith [minus_square, plus_square]
  rw [product_is_kept] at product_is_at_most_half_the_strength
  linarith

/-- **The mean cost of a shift of the weight is half the strength times the
shift squared.** -/
theorem the_mean_cost_of_a_shift_of_the_weight_is_half_the_strength_times_the_shift_squared
    (strength weight shift : ℝ) :
    let loss_here := GET_LOSS_ALONG_A_DIRECTION strength weight
    let loss_shifted_up := GET_LOSS_ALONG_A_DIRECTION strength (weight + shift)
    let loss_shifted_down := GET_LOSS_ALONG_A_DIRECTION strength (weight - shift)
    (loss_shifted_up + loss_shifted_down) / 2 - loss_here = strength / 2 * shift ^ 2 := by
  unfold_named_pieces
  unfold GET_LOSS_ALONG_A_DIRECTION
  ring

/-- **The cost of a relative shift does not change under rescaling.** Multiply
the weight by `scale` and divide the strength by `scale²` (the rescaling of
`Reparam.lean`). A shift that is the same share of the weight costs the same. -/
theorem the_cost_of_a_relative_shift_does_not_change_under_rescaling
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (strength weight share : ℝ) :
    let cost := strength / 2 * (share * weight) ^ 2
    let rescaled_strength := strength / scale ^ 2
    let rescaled_weight := scale * weight
    let rescaled_cost := rescaled_strength / 2 * (share * rescaled_weight) ^ 2
    rescaled_cost = cost := by
  unfold_named_pieces
  field_simp

/-! ### A flatness that no scaling of the layers changes

In plain English. A model with two weights in a row has the output
`outer * inner`. Shift each weight by a share of itself: `outer` to
`outer * (1 + outer_share)` and `inner` to `inner * (1 + inner_share)`. The
output becomes `outer * inner * (1 + outer_share) * (1 + inner_share)`, so the
cost of the two shifts depends on the weights only through the output. Scaling
one layer up and the next down keeps the output, so it keeps that cost. For a
model at a fit the cost is half of
`target² * (outer_share + inner_share + outer_share * inner_share)²`. -/

/-- **The cost of shifting each layer by a share of itself does not change when
one layer is scaled up and the next down.** At a fit it is half of the target
squared times the square of the two shares added, with their product. -/
theorem the_cost_of_shifting_each_layer_by_a_share_of_itself_does_not_change_under_scaling_the_layers
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0)
    (outer inner target outer_share inner_share : ℝ) :
    let get_cost := fun (an_outer an_inner : ℝ) =>
      (an_outer * (1 + outer_share) * (an_inner * (1 + inner_share)) - target) ^ 2 / 2
    get_cost (outer / scale) (scale * inner) = get_cost outer inner
      ∧ (outer * inner = target →
          get_cost outer inner
            = target ^ 2
                * (outer_share + inner_share + outer_share * inner_share) ^ 2 / 2) := by
  intro get_cost
  constructor
  · simp only [get_cost]
    have the_output_is_kept :
        outer / scale * (1 + outer_share) * (scale * inner * (1 + inner_share))
          = outer * (1 + outer_share) * (inner * (1 + inner_share)) := by
      field_simp
    rw [the_output_is_kept]
  · intro the_model_fits
    simp only [get_cost]
    rw [← the_model_fits]
    ring

/-! ### The sharpness of a fit of two weights in a row

In plain English. At a fit, `outer * inner = target`. Shift the weights by
`outer_shift` and `inner_shift`. The output moves by
`inner * outer_shift + outer * inner_shift`, plus the product of the two shifts,
and the cost is half the square of that. For small shifts the product of the
shifts does not count, and the square of the rest is at most
`(outer² + inner²)` times the squared length of the shift (the Cauchy-Schwarz
inequality, here an identity with a square left over). A shift along
`(inner, outer)` reaches it. So the sharpness of the fit, the largest curvature
of the loss (the largest eigenvalue of its Hessian), is `outer² + inner²`. -/

/-- **The sharpness of a fit of two weights in a row is the sum of their
squares.** The first part is the cost of any shift. The second bounds its
second-order part. The third says a shift along `(inner, outer)` reaches the
bound. -/
theorem the_sharpness_of_a_fit_of_two_weights_in_a_row_is_the_sum_of_their_squares
    (outer inner target : ℝ)
    (the_model_fits : outer * inner = target)
    (outer_shift inner_shift size : ℝ) :
    let get_cost := fun (an_outer an_inner : ℝ) => (an_outer * an_inner - target) ^ 2 / 2
    let get_output_change := fun (an_outer_shift an_inner_shift : ℝ) =>
      inner * an_outer_shift + outer * an_inner_shift
    let sharpness := outer ^ 2 + inner ^ 2
    get_cost (outer + outer_shift) (inner + inner_shift)
        = (get_output_change outer_shift inner_shift + outer_shift * inner_shift) ^ 2 / 2
      ∧ get_output_change outer_shift inner_shift ^ 2
          ≤ sharpness * (outer_shift ^ 2 + inner_shift ^ 2)
      ∧ get_output_change (size * inner) (size * outer) ^ 2
          = sharpness * ((size * inner) ^ 2 + (size * outer) ^ 2) := by
  intro get_cost get_output_change sharpness
  refine ⟨?_, ?_, ?_⟩
  · simp only [get_cost, get_output_change]
    rw [← the_model_fits]
    ring
  · simp only [get_output_change, sharpness]
    nlinarith [sq_nonneg (outer * outer_shift - inner * inner_shift)]
  · simp only [get_output_change, sharpness]
    ring

end LayerRescaling

end SquigglyLine
