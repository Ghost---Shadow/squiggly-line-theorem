/-
When do trained layers turn evenly?

The observation that trained layers turn evenly cannot be proved as it stands:
it is about trained networks. Two statements about turning layers can.

**Plates.** The angles of a stack of plates are trained to keep as much light as
possible. Move one plate between its neighbours: the light kept, as a function
of its angle, has slope zero only where the turn before it equals the turn after
it, as long as every turn is under a quarter turn. So wherever training can
come to rest, all the turns are equal.

**Turning layers.** If each layer turns by its own angle and the output depends
only on the total turn, the slope of the loss is the same for every layer. So
gradient descent adds the same amount to every turn. Turns that start equal stay
equal; turns that start unequal stay exactly as unequal. So evenness comes from
the start, not from the training.

* `where_training_the_plates_rests_every_turn_is_the_same`
* `the_slope_in_every_turning_layer_is_the_slope_in_the_total_turn`
* `gradient_descent_on_the_total_turn_keeps_the_differences_between_turns`
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open Real Finset

/-- The light amplitude kept by plates at the angles `angles 0, …,
angles plate_count`: the product of the cosines of the turns. -/
noncomputable def GET_LIGHT_KEPT_BY_ANGLES
    (plate_count : ℕ) (angles : ℕ → ℝ) : ℝ :=
  ∏ plate ∈ range plate_count, cos (angles (plate + 1) - angles plate)

/-- **Where training the plates rests, every turn is the same.** Suppose every
turn is under a quarter turn either way, and no plate between the first and the
last can be moved to first order. Then all the turns are equal. -/
theorem where_training_the_plates_rests_every_turn_is_the_same
    (plate_count : ℕ) (angles : ℕ → ℝ)
    (turns_within_quarter :
      ∀ plate < plate_count,
        angles (plate + 1) - angles plate ∈ Set.Ioo (-(PI / 2)) (PI / 2))
    (no_plate_can_be_moved :
      ∀ plate, 0 < plate → plate < plate_count →
        HasDerivAt
          (fun angle =>
            GET_LIGHT_KEPT_BY_ANGLES plate_count
              (Function.update angles plate angle))
          0 (angles plate)) :
    ∀ plate < plate_count,
      angles (plate + 1) - angles plate = angles 1 - angles 0 := by
  -- Two neighbouring turns are equal.
  have neighbours : ∀ before : ℕ, before + 1 < plate_count →
      angles (before + 1 + 1) - angles (before + 1)
        = angles (before + 1) - angles before := by
    intro before inside
    set plate := before + 1 with plate_is
    set others := range plate_count \ {before, plate} with others_is
    set rest :=
      ∏ i ∈ others, cos (angles (i + 1) - angles i) with rest_is
    have both_inside : ({before, plate} : Finset ℕ) ⊆ range plate_count := by
      intro i member
      rw [mem_insert, mem_singleton] at member
      rw [mem_range]
      omega
    have different : before ≠ plate := by omega
    have kept_is : ∀ angle : ℝ,
        GET_LIGHT_KEPT_BY_ANGLES plate_count
            (Function.update angles plate angle)
          = rest * (cos (angle - angles before)
              * cos (angles (plate + 1) - angle)) := by
      intro angle
      rw [GET_LIGHT_KEPT_BY_ANGLES, ← prod_sdiff both_inside, ← others_is,
        prod_pair different]
      congr 1
      · rw [rest_is]
        refine prod_congr rfl fun i member => ?_
        rw [others_is, mem_sdiff, mem_insert, mem_singleton] at member
        have not_this : i ≠ plate := fun h => member.2 (Or.inr h)
        have not_next : i + 1 ≠ plate := fun h =>
          member.2 (Or.inl (by omega))
        rw [Function.update_of_ne not_this, Function.update_of_ne not_next]
      · rw [← plate_is, Function.update_self,
          Function.update_of_ne different,
          Function.update_of_ne (by omega : plate + 1 ≠ plate)]
    set turn_before := angles plate - angles before with turn_before_is
    set turn_after := angles (plate + 1) - angles plate with turn_after_is
    have before_within : turn_before ∈ Set.Ioo (-(PI / 2)) (PI / 2) :=
      turns_within_quarter before (by omega)
    have after_within : turn_after ∈ Set.Ioo (-(PI / 2)) (PI / 2) :=
      turns_within_quarter plate inside
    have rest_positive : 0 < rest := by
      rw [rest_is]
      refine prod_pos fun i member => ?_
      rw [others_is, mem_sdiff, mem_range] at member
      exact cos_pos_of_mem_Ioo (turns_within_quarter i member.1)
    have first_slope :
        HasDerivAt (fun angle => cos (angle - angles before))
          (-sin turn_before) (angles plate) := by
      have := ((hasDerivAt_id (angles plate)).sub_const (angles before)).cos
      simpa [turn_before_is] using this
    have second_slope :
        HasDerivAt (fun angle => cos (angles (plate + 1) - angle))
          (sin turn_after) (angles plate) := by
      have := ((hasDerivAt_id (angles plate)).const_sub (angles (plate + 1))).cos
      simpa [turn_after_is] using this
    have slope_of_kept :
        HasDerivAt
          (fun angle =>
            GET_LIGHT_KEPT_BY_ANGLES plate_count
              (Function.update angles plate angle))
          (rest * (-sin turn_before * cos turn_after
            + cos turn_before * sin turn_after))
          (angles plate) := by
      rw [funext kept_is]
      exact (first_slope.mul second_slope).const_mul rest
    have slope_is_zero :=
      (no_plate_can_be_moved plate (by omega) inside).unique slope_of_kept
    have sine_of_difference : sin (turn_after - turn_before) = 0 := by
      have bracket_is_zero :
          -sin turn_before * cos turn_after
            + cos turn_before * sin turn_after = 0 :=
        (mul_eq_zero.mp slope_is_zero.symm).resolve_left rest_positive.ne'
      rw [sin_sub]
      linear_combination bracket_is_zero
    have difference_is_zero : turn_after - turn_before = 0 :=
      (sin_eq_zero_iff_of_lt_of_lt
        (by linarith [after_within.1, before_within.2])
        (by linarith [after_within.2, before_within.1])).mp sine_of_difference
    linarith
  intro plate
  induction plate with
  | zero => intro _; rfl
  | succ plate ih =>
    intro inside
    rw [neighbours plate inside]
    exact ih (by omega)

/-! ### Turning layers, where only the total turn matters -/

variable {Layers : Type*} [Fintype Layers] [DecidableEq Layers]

/-- One step of gradient descent on the turns, when the loss is a function of
the total turn. -/
noncomputable def TAKE_TURN_STEP
    (learning_rate : ℝ) (loss : ℝ → ℝ) (turns : Layers → ℝ) : Layers → ℝ :=
  fun layer => turns layer - learning_rate * deriv loss (∑ other, turns other)

/-- **Every layer has the same slope.** This is why `TAKE_TURN_STEP` is gradient
descent: the slope of the loss in the turn of any one layer is the slope of the
loss at the total turn. -/
theorem the_slope_in_every_turning_layer_is_the_slope_in_the_total_turn
    (loss : ℝ → ℝ) (turns : Layers → ℝ) (layer : Layers)
    (the_loss_has_a_slope : DifferentiableAt ℝ loss (∑ other, turns other)) :
    let loss_as_this_turn_moves := fun angle : ℝ =>
      loss (∑ other, Function.update turns layer angle other)
    HasDerivAt loss_as_this_turn_moves
      (deriv loss (∑ other, turns other)) (turns layer) := by
  intro loss_as_this_turn_moves
  set rest := ∑ other ∈ univ \ {layer}, turns other with rest_is
  have total_is : ∀ angle : ℝ,
      ∑ other, Function.update turns layer angle other = angle + rest := by
    intro angle
    rw [sum_update_of_mem (mem_univ layer), rest_is]
  have total_now : turns layer + rest = ∑ other, turns other := by
    rw [← total_is, Function.update_eq_self]
  have as_shift : loss_as_this_turn_moves
      = fun angle => loss (angle + rest) := by
    funext angle
    simp only [loss_as_this_turn_moves, total_is]
  rw [as_shift]
  refine HasDerivAt.comp_add_const (turns layer) rest ?_
  rw [total_now]
  exact the_loss_has_a_slope.hasDerivAt

omit [DecidableEq Layers] in
/-- **Training keeps the differences.** After any number of steps, two layers
differ in their turns by exactly what they differed by at the start. Equal turns
stay equal, and unequal turns never even out. -/
theorem gradient_descent_on_the_total_turn_keeps_the_differences_between_turns
    (learning_rate : ℝ) (loss : ℝ → ℝ) (start_turns : Layers → ℝ)
    (first_layer second_layer : Layers) (step_count : ℕ) :
    let trained_turns :=
      (TAKE_TURN_STEP learning_rate loss)^[step_count] start_turns
    trained_turns first_layer - trained_turns second_layer
      = start_turns first_layer - start_turns second_layer := by
  intro trained_turns
  simp only [trained_turns]
  induction step_count with
  | zero => rfl
  | succ steps ih =>
    rw [Function.iterate_succ_apply', TAKE_TURN_STEP, TAKE_TURN_STEP]
    linear_combination ih

end SquigglyLine
