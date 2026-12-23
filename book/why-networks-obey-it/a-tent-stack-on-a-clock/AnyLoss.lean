/-
Two statements about the tent stack on a clock that hold for any loss, the
cross-entropy included.

**Flat.** Fix one place and let the shift run over the clock. A squeeze that
shares no factor with the clock only reorders the places, so the squeezed model
is read at every place once, and so is the model without the squeeze. Nothing
about the loss is used.

**Same kernel.** Write a weight as a scale times an inner weight. By the chain
rule the slope in the inner weight is the scale times the slope in the weight.
With the learning rate divided by the scale squared, the weight then moves as
it did before. Nothing about the loss is used except that it has a slope.
-/
import Mathlib.Analysis.Calculus.Deriv.Mul
import «why-networks-obey-it».«a-tent-stack-on-a-clock».TentClock

namespace SquigglyLine

namespace TentClock

/-- **The loss summed over all shifts is the same at every squeeze, for any
loss.** `loss_at_a_place` reads what the model says and the label. -/
theorem any_loss_summed_over_all_shifts_is_the_same_at_every_squeeze
    {Output Label : Type*}
    (clock_size squeeze : ℕ) [NeZero clock_size]
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (model : ZMod clock_size → Output)
    (labels : ZMod clock_size → Label)
    (loss_at_a_place : Output → Label → ℝ) :
    let loss_of_the_squeezed_model :=
      ∑ shift, ∑ place,
        loss_at_a_place (model ((squeeze : ZMod clock_size) * (place + shift))) (labels place)
    let loss_of_the_model :=
      ∑ shift, ∑ place, loss_at_a_place (model (place + shift)) (labels place)
    loss_of_the_squeezed_model = loss_of_the_model := by
  intro loss_of_the_squeezed_model loss_of_the_model
  have reorders := a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places
    clock_size squeeze no_common_factor
  simp only [loss_of_the_squeezed_model, loss_of_the_model]
  rw [Finset.sum_comm]
  conv_rhs => rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun place _ => ?_
  let loss_when_read_at := fun read => loss_at_a_place (model read) (labels place)
  have the_squeezed_model_is_read_everywhere_once :
      ∑ shift, loss_when_read_at ((squeeze : ZMod clock_size) * (place + shift))
        = ∑ read, loss_when_read_at read :=
    Fintype.sum_bijective _ (reorders.comp (Equiv.addLeft place).bijective) _ _ (fun _ => rfl)
  have so_is_the_model :
      ∑ shift, loss_when_read_at (place + shift) = ∑ read, loss_when_read_at read :=
    Equiv.sum_comp (Equiv.addLeft place) loss_when_read_at
  exact the_squeezed_model_is_read_everywhere_once.trans so_is_the_model.symm

/-- **A rescaled weight with its learning rate divided by the scale squared takes
the same step, for any loss with a slope.** -/
theorem for_any_loss_a_rescaled_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_step
    (loss : ℝ → ℝ)
    (slope_at_the_weight learning_rate scale inner_weight : ℝ)
    (the_scale_is_not_zero : scale ≠ 0)
    (the_loss_has_this_slope : HasDerivAt loss slope_at_the_weight (scale * inner_weight)) :
    let loss_of_the_inner_weight := fun any_inner_weight => loss (scale * any_inner_weight)
    let weight_after := scale * inner_weight - learning_rate * slope_at_the_weight
    let inner_weight_after :=
      inner_weight - learning_rate / scale ^ 2 * deriv loss_of_the_inner_weight inner_weight
    scale * inner_weight_after = weight_after := by
  intro loss_of_the_inner_weight weight_after inner_weight_after
  have chain_rule : HasDerivAt loss_of_the_inner_weight (slope_at_the_weight * scale) inner_weight := by
    have inside : HasDerivAt (fun any => scale * any) scale inner_weight := by
      simpa using (hasDerivAt_id inner_weight).const_mul scale
    exact the_loss_has_this_slope.comp inner_weight inside
  simp only [inner_weight_after, weight_after, chain_rule.deriv]
  field_simp

end TentClock

end SquigglyLine
