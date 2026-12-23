/-
The dimpled manifold: a whole first layer, followed by any later layers.

`DimpleTraining.lean` says for one unit that the weight which reads a coordinate
off the sheet does not train on real data. This file says it for every unit of a
first layer at once, whatever comes after the layer.

The plain English of the proof.

The network. The first layer takes the input `x` to the sums
`∑ i, first_layer unit i × x i`, one for each unit. Everything after those sums
(the biases, the activations, all later layers and the loss) is one function for
each training example, with its own parameters. Nothing is assumed about it.

The data. Every training input is zero at one coordinate, `dead`.

A weight that reads `dead` is multiplied by zero in every sum on every training
example. So the loss does not change when that weight changes, and its partial
derivative is zero. A step of gradient descent subtracts the learning rate times
that derivative, which is nothing. This holds whatever the step does to the
later parameters and to the other weights, so after any number of steps the
weight is where it started. With weight decay the step also subtracts
`learning_rate × decay × weight`, and nothing else, so each step multiplies the
weight by `1 − learning_rate × decay`.
-/

import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace DimpleTraining

variable {Units Inputs Examples Later : Type*} [Fintype Inputs] [Fintype Examples]
  [DecidableEq Units] [DecidableEq Inputs]

/-- The training loss of a network: for each example, anything at all applied to
the sums of the first layer. -/
def GET_LOSS_BEHIND_A_FIRST_LAYER
    (after_the_first_sums : Examples → Later → (Units → ℝ) → ℝ)
    (data : Examples → Inputs → ℝ)
    (first_layer : Units → Inputs → ℝ)
    (later : Later) : ℝ :=
  ∑ n, after_the_first_sums n later (fun unit => ∑ i, first_layer unit i * data n i)

/-- The first layer with one of its weights set to a new value. -/
def SET_A_WEIGHT
    (first_layer : Units → Inputs → ℝ)
    (unit : Units) (input : Inputs) (value : ℝ) : Units → Inputs → ℝ :=
  Function.update first_layer unit (Function.update (first_layer unit) input value)

/-- One step of gradient descent with weight decay on a weight of the first
layer. The later parameters are moved by any rule at all. -/
noncomputable def TAKE_STEP_BEHIND_A_FIRST_LAYER
    (after_the_first_sums : Examples → Later → (Units → ℝ) → ℝ)
    (data : Examples → Inputs → ℝ)
    (learning_rate decay : ℝ)
    (move_the_later : (Units → Inputs → ℝ) × Later → Later)
    (state : (Units → Inputs → ℝ) × Later) : (Units → Inputs → ℝ) × Later :=
  (fun unit input =>
      state.1 unit input
        - learning_rate
          * (deriv
                (fun value =>
                  GET_LOSS_BEHIND_A_FIRST_LAYER after_the_first_sums data
                    (SET_A_WEIGHT state.1 unit input value) state.2)
                (state.1 unit input)
              + decay * state.1 unit input),
    move_the_later state)

/-- **The loss does not depend on a first layer weight that reads a coordinate
which is zero on all data.** This holds for every unit and any later layers. -/
theorem the_loss_does_not_depend_on_a_weight_that_reads_a_coordinate_zero_on_all_data
    (after_the_first_sums : Examples → Later → (Units → ℝ) → ℝ)
    (data : Examples → Inputs → ℝ)
    (dead : Inputs)
    (dead_is_zero_on_all_data : ∀ n, data n dead = 0)
    (first_layer : Units → Inputs → ℝ)
    (later : Later)
    (unit : Units)
    (value : ℝ) :
    let changed := SET_A_WEIGHT first_layer unit dead value
    let loss_before :=
      GET_LOSS_BEHIND_A_FIRST_LAYER after_the_first_sums data first_layer later
    let loss_after := GET_LOSS_BEHIND_A_FIRST_LAYER after_the_first_sums data changed later
    loss_after = loss_before := by
  unfold_named_pieces
  unfold GET_LOSS_BEHIND_A_FIRST_LAYER SET_A_WEIGHT
  refine Finset.sum_congr rfl fun n _ => ?_
  congr 1
  funext other
  refine Finset.sum_congr rfl fun i _ => ?_
  rcases eq_or_ne other unit with rfl | other_unit
  · rcases eq_or_ne i dead with rfl | other_input
    · simp [dead_is_zero_on_all_data n]
    · simp [other_input]
  · simp [other_unit]

/-- **Each step of gradient descent with weight decay multiplies a weight that
reads a zero coordinate by the same factor**, whatever the later layers are and
however they are trained. -/
theorem a_first_layer_weight_that_reads_a_zero_coordinate_only_decays
    (after_the_first_sums : Examples → Later → (Units → ℝ) → ℝ)
    (data : Examples → Inputs → ℝ)
    (dead : Inputs)
    (dead_is_zero_on_all_data : ∀ n, data n dead = 0)
    (learning_rate decay : ℝ)
    (move_the_later : (Units → Inputs → ℝ) × Later → Later)
    (start : (Units → Inputs → ℝ) × Later)
    (step_count : ℕ)
    (unit : Units) :
    let trained :=
      (TAKE_STEP_BEHIND_A_FIRST_LAYER after_the_first_sums data learning_rate decay
        move_the_later)^[step_count] start
    let factor_of_one_step := 1 - learning_rate * decay
    trained.1 unit dead = factor_of_one_step ^ step_count * start.1 unit dead := by
  unfold_named_pieces
  induction step_count with
  | zero => simp
  | succ steps induction_hypothesis =>
    rw [Function.iterate_succ_apply']
    set state :=
      (TAKE_STEP_BEHIND_A_FIRST_LAYER after_the_first_sums data learning_rate decay
        move_the_later)^[steps] start with state_def
    have the_loss_is_flat_in_this_weight :
        (fun value =>
            GET_LOSS_BEHIND_A_FIRST_LAYER after_the_first_sums data
              (SET_A_WEIGHT state.1 unit dead value) state.2)
          = fun _ =>
            GET_LOSS_BEHIND_A_FIRST_LAYER after_the_first_sums data state.1 state.2 :=
      funext fun value =>
        the_loss_does_not_depend_on_a_weight_that_reads_a_coordinate_zero_on_all_data
          after_the_first_sums data dead dead_is_zero_on_all_data state.1 state.2 unit value
    have one_step :
        (TAKE_STEP_BEHIND_A_FIRST_LAYER after_the_first_sums data learning_rate decay
            move_the_later state).1 unit dead
          = (1 - learning_rate * decay) * state.1 unit dead := by
      unfold TAKE_STEP_BEHIND_A_FIRST_LAYER
      simp only [the_loss_is_flat_in_this_weight, deriv_const, zero_add]
      ring
    rw [one_step, induction_hypothesis, pow_succ]
    ring

/-- **Without weight decay a first layer weight that reads a zero coordinate
does not move**, for a whole layer and any later layers. -/
theorem without_decay_a_first_layer_weight_that_reads_a_zero_coordinate_does_not_move
    (after_the_first_sums : Examples → Later → (Units → ℝ) → ℝ)
    (data : Examples → Inputs → ℝ)
    (dead : Inputs)
    (dead_is_zero_on_all_data : ∀ n, data n dead = 0)
    (learning_rate : ℝ)
    (move_the_later : (Units → Inputs → ℝ) × Later → Later)
    (start : (Units → Inputs → ℝ) × Later)
    (step_count : ℕ)
    (unit : Units) :
    let trained :=
      (TAKE_STEP_BEHIND_A_FIRST_LAYER after_the_first_sums data learning_rate 0
        move_the_later)^[step_count] start
    trained.1 unit dead = start.1 unit dead := by
  have decayed :=
    a_first_layer_weight_that_reads_a_zero_coordinate_only_decays after_the_first_sums data
      dead dead_is_zero_on_all_data learning_rate 0 move_the_later start step_count unit
  simpa using decayed

end DimpleTraining

end SquigglyLine
