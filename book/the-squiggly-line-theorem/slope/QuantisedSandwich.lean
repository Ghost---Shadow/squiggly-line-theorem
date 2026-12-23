/-
The slope sandwich on numbers of finite precision, with no axiom of choice.

The sandwich of `Sandwich.lean` speaks of real numbers: the nearest distance is an
infimum, the stretch is a square root, and Lean's proof uses `Classical.choice`.
This file states it again for a quantised model. Every number is a whole number of
grid steps: an input or an output written as `number / 2 ^ bits` is stored as
`number`, with one scale for both, so the slope is the same as for the reals.

In plain English.

* The nearest point of the grid curve is found by looking at finitely many
  inputs. An input further from `input` than the vertical error is already
  further from the data point than the point straight above it, so it is never
  needed. No infimum is taken.
* Distances are compared by their squares, so no square root is taken. The left
  side is the point straight above. The right side is `(across × slope + up)² ≤
  (1 + slope²)(across² + up²)`, which is `2 × a × b ≤ a² + b²`.
* If the computed model is within `rounding` steps of a model that has the slope
  limit, the vertical error is reduced by twice the rounding before it is
  compared. Rounding costs exactly that.
* A curve on a grid does not take every value between two of its values, as a
  continuous curve does. It comes within half a step's climb of each.
* The last two theorems are about Lean's own model of `Float`
  (`Init.Data.Float.Model`, IEEE binary64): the mantissa it keeps after dropping
  `shift + 1` bits, rounded to nearest with ties to even, is within half a unit
  of the exact one. This is the rounding step inside its `add` and `mul`. The
  error of a whole `Float` operation, with the exponent and the packing into 64
  bits, is not proved here.

`#print axioms` of each theorem lists no `Classical.choice`.
-/

namespace SquigglyLine.Quantised

/-- The distance between two whole numbers of grid steps. -/
def GET_STEPS_APART (first second : Int) : Nat := (first - second).natAbs

/-- The model climbs at most `slope_limit` steps for each step of the input. -/
def HAS_GRID_SLOPE (model : Int → Int) (slope_limit : Nat) : Prop :=
  ∀ first second, GET_STEPS_APART (model first) (model second)
    ≤ slope_limit * GET_STEPS_APART first second

/-- The squared distance from the data point to the point of the model at `other_input`. -/
def GET_SQUARED_DISTANCE (model : Int → Int) (input label other_input : Int) : Nat :=
  GET_STEPS_APART input other_input ^ 2 + GET_STEPS_APART label (model other_input) ^ 2

/-- The smallest of `value 0`, ..., `value count`. -/
def GET_SMALLEST (value : Nat → Nat) : Nat → Nat
  | 0 => value 0
  | count + 1 => Nat.min (GET_SMALLEST value count) (value (count + 1))

/-- The nearest squared distance, found by looking only at the inputs within the
vertical error of `input`. -/
def GET_NEAREST_SQUARED (model : Int → Int) (input label : Int) : Nat :=
  let vertical_error := GET_STEPS_APART label (model input)
  GET_SMALLEST
    (fun index => GET_SQUARED_DISTANCE model input label (input - vertical_error + index))
    (2 * vertical_error)

theorem the_smallest_is_at_most_every_value
    (value : Nat → Nat) :
    ∀ (count index : Nat), index ≤ count → GET_SMALLEST value count ≤ value index := by
  intro count
  induction count with
  | zero =>
    intro index index_le
    have index_is_zero : index = 0 := by omega
    subst index_is_zero
    exact Nat.le_refl _
  | succ count smaller =>
    intro index index_le
    by_cases is_last : index = count + 1
    · subst is_last
      exact Nat.min_le_right _ _
    · exact Nat.le_trans (Nat.min_le_left _ _) (smaller index (by omega))

theorem the_smallest_is_one_of_the_values
    (value : Nat → Nat) :
    ∀ count, ∃ index, index ≤ count ∧ GET_SMALLEST value count = value index := by
  intro count
  induction count with
  | zero => exact ⟨0, Nat.le_refl _, rfl⟩
  | succ count smaller =>
    obtain ⟨index, index_le, is_value⟩ := smaller
    rcases Nat.le_total (GET_SMALLEST value count) (value (count + 1)) with old | new
    · exact ⟨index, by omega, (Nat.min_eq_left old).trans is_value⟩
    · exact ⟨count + 1, Nat.le_refl _, Nat.min_eq_right new⟩

/-- The nearest squared distance is at most the squared distance to every point
of the curve, also to those outside the window that was searched. -/
theorem on_a_grid_no_point_of_the_curve_is_nearer_than_the_nearest_found_in_the_window
    (model : Int → Int)
    (input label other_input : Int) :
    GET_NEAREST_SQUARED model input label
      ≤ GET_SQUARED_DISTANCE model input label other_input := by
  let vertical_error := GET_STEPS_APART label (model input)
  let value := fun index : Nat =>
    GET_SQUARED_DISTANCE model input label (input - vertical_error + index)
  show GET_SMALLEST value (2 * vertical_error)
      ≤ GET_SQUARED_DISTANCE model input label other_input
  by_cases is_in_the_window : GET_STEPS_APART input other_input ≤ vertical_error
  · let index := (other_input - input + vertical_error).toNat
    have index_le : index ≤ 2 * vertical_error := by
      simp only [index, GET_STEPS_APART] at is_in_the_window ⊢
      omega
    have index_is_that_input : input - vertical_error + (index : Int) = other_input := by
      simp only [index, GET_STEPS_APART] at is_in_the_window ⊢
      omega
    have found := the_smallest_is_at_most_every_value value _ _ index_le
    simpa only [value, index_is_that_input] using found
  · have straight_above : GET_SMALLEST value (2 * vertical_error) ≤ vertical_error ^ 2 := by
      have middle :=
        the_smallest_is_at_most_every_value value (2 * vertical_error) vertical_error (by omega)
      have middle_is_the_input :
          input - (vertical_error : Int) + (vertical_error : Int) = input := by omega
      have no_step_across : GET_STEPS_APART input input = 0 := by
        simp [GET_STEPS_APART]
      simpa [value, middle_is_the_input, GET_SQUARED_DISTANCE, no_step_across,
        vertical_error] using middle
    have far_across : vertical_error ^ 2 ≤ GET_STEPS_APART input other_input ^ 2 :=
      Nat.pow_le_pow_left (by omega) 2
    exact Nat.le_trans straight_above (Nat.le_trans far_across (Nat.le_add_right _ _))

/-- The left side of the sandwich: the curve is never further than straight up or down. -/
theorem on_a_grid_the_nearest_squared_distance_is_at_most_the_squared_vertical_error
    (model : Int → Int)
    (input label : Int) :
    let vertical_error := GET_STEPS_APART label (model input)
    GET_NEAREST_SQUARED model input label ≤ vertical_error ^ 2 := by
  intro vertical_error
  have straight_above :=
    on_a_grid_no_point_of_the_curve_is_nearer_than_the_nearest_found_in_the_window
      model input label input
  have no_step_across : GET_STEPS_APART input input = 0 := by simp [GET_STEPS_APART]
  simpa [GET_SQUARED_DISTANCE, no_step_across, vertical_error] using straight_above

theorem twice_a_product_is_at_most_the_sum_of_the_squares
    (first second : Nat) :
    2 * (first * second) ≤ first * first + second * second := by
  have ordered : ∀ small extra : Nat,
      2 * (small * (small + extra)) ≤ small * small + (small + extra) * (small + extra) := by
    intro small extra
    simp only [Nat.mul_add, Nat.add_mul]
    have swap : extra * small = small * extra := Nat.mul_comm _ _
    omega
  rcases Nat.le_total first second with up | down
  · have bound := ordered first (second - first)
    have split : first + (second - first) = second := by omega
    rwa [split] at bound
  · have bound := ordered second (first - second)
    have split : second + (first - second) = first := by omega
    rw [split] at bound
    rw [Nat.mul_comm first second, Nat.add_comm (first * first)]
    exact bound

/-- Cauchy and Schwarz in the plane, on whole numbers. -/
theorem a_step_climbed_and_dropped_is_at_most_the_stretch_times_the_step
    (across up slope : Nat) :
    (up + slope * across) ^ 2 ≤ (1 + slope ^ 2) * (across ^ 2 + up ^ 2) := by
  have middle := twice_a_product_is_at_most_the_sum_of_the_squares up (slope * across) |> fun _ =>
    twice_a_product_is_at_most_the_sum_of_the_squares (slope * up) across
  have left : (up + slope * across) ^ 2
      = up * up + 2 * (slope * up * across) + slope * across * (slope * across) := by
    simp only [Nat.pow_two, Nat.mul_add, Nat.add_mul, Nat.two_mul]
    have first_cross : up * (slope * across) = slope * up * across := by
      rw [← Nat.mul_assoc, Nat.mul_comm up slope]
    have second_cross : slope * across * up = slope * up * across := by
      rw [Nat.mul_right_comm]
    omega
  have right : (1 + slope ^ 2) * (across ^ 2 + up ^ 2)
      = across * across + up * up + slope * across * (slope * across)
        + slope * up * (slope * up) := by
    simp only [Nat.pow_two, Nat.add_mul, Nat.mul_add, Nat.one_mul]
    have first_square : slope * slope * (across * across)
        = slope * across * (slope * across) := by
      simp only [Nat.mul_assoc, Nat.mul_left_comm across slope]
    have second_square : slope * slope * (up * up) = slope * up * (slope * up) := by
      simp only [Nat.mul_assoc, Nat.mul_left_comm up slope]
    omega
  rw [left, right]
  omega

/-- The right side of the sandwich when the computed model is within `rounding`
steps of a model that has the slope limit. -/
theorem on_a_grid_rounding_the_model_costs_twice_the_rounding_in_the_sandwich
    {model computed_model : Int → Int}
    {slope_limit rounding : Nat}
    (slope_is_bounded : HAS_GRID_SLOPE model slope_limit)
    (is_close : ∀ input, GET_STEPS_APART (computed_model input) (model input) ≤ rounding)
    (input label : Int) :
    let vertical_error := GET_STEPS_APART label (computed_model input)
    let nearest_squared := GET_NEAREST_SQUARED computed_model input label
    (vertical_error - 2 * rounding) ^ 2 ≤ (1 + slope_limit ^ 2) * nearest_squared := by
  intro vertical_error nearest_squared
  obtain ⟨index, _, is_value⟩ := the_smallest_is_one_of_the_values
    (fun index => GET_SQUARED_DISTANCE computed_model input label
      (input - GET_STEPS_APART label (computed_model input) + index))
    (2 * GET_STEPS_APART label (computed_model input))
  let other_input := input - (GET_STEPS_APART label (computed_model input) : Int) + index
  have nearest_is : nearest_squared
      = GET_SQUARED_DISTANCE computed_model input label other_input := is_value
  let across := GET_STEPS_APART input other_input
  let up := GET_STEPS_APART label (computed_model other_input)
  have four_hops : vertical_error - 2 * rounding ≤ up + slope_limit * across := by
    have climb : GET_STEPS_APART (model other_input) (model input) ≤ slope_limit * across := by
      have bounded := slope_is_bounded other_input input
      have same_way_round : GET_STEPS_APART other_input input = across := by
        simp only [across, GET_STEPS_APART]
        omega
      rwa [same_way_round] at bounded
    have at_the_other := is_close other_input
    have at_the_input := is_close input
    simp only [vertical_error, up, GET_STEPS_APART] at climb at_the_other at_the_input ⊢
    omega
  rw [nearest_is]
  exact Nat.le_trans (Nat.pow_le_pow_left four_hops 2)
    (a_step_climbed_and_dropped_is_at_most_the_stretch_times_the_step across up slope_limit)

/-- The right side of the sandwich for a quantised model with no rounding left
over: the same constant as for the reals, with no slack. -/
theorem on_a_grid_the_squared_vertical_error_is_at_most_the_squared_stretch_times_the_nearest
    {model : Int → Int}
    {slope_limit : Nat}
    (slope_is_bounded : HAS_GRID_SLOPE model slope_limit)
    (input label : Int) :
    let vertical_error := GET_STEPS_APART label (model input)
    let nearest_squared := GET_NEAREST_SQUARED model input label
    vertical_error ^ 2 ≤ (1 + slope_limit ^ 2) * nearest_squared := by
  intro vertical_error nearest_squared
  have no_rounding : ∀ input, GET_STEPS_APART (model input) (model input) ≤ 0 := by
    intro point
    simp [GET_STEPS_APART]
  exact on_a_grid_rounding_the_model_costs_twice_the_rounding_in_the_sandwich
    slope_is_bounded no_rounding input label

/-- Stacked quantised layers multiply their slope limits. -/
theorem on_a_grid_stacking_two_layers_multiplies_their_slope_limits
    {outer inner : Int → Int}
    {outer_limit inner_limit : Nat}
    (outer_is_bounded : HAS_GRID_SLOPE outer outer_limit)
    (inner_is_bounded : HAS_GRID_SLOPE inner inner_limit) :
    HAS_GRID_SLOPE (fun input => outer (inner input)) (outer_limit * inner_limit) := by
  intro first second
  rw [Nat.mul_assoc]
  exact Nat.le_trans (outer_is_bounded _ _)
    (Nat.mul_le_mul_left _ (inner_is_bounded _ _))

/-- A weighted sum of features with quantised weights climbs at most the sum of
the size of each weight times the slope limit of its feature. -/
theorem on_a_grid_quantised_weights_give_a_slope_limit_of_the_weighted_sum
    (terms : List (Int × (Int → Int) × Nat))
    (features_are_bounded : ∀ term ∈ terms, HAS_GRID_SLOPE term.2.1 term.2.2) :
    let model := fun input => (terms.map fun term => term.1 * term.2.1 input).foldr (· + ·) 0
    let slope_limit := (terms.map fun term => term.1.natAbs * term.2.2).foldr (· + ·) 0
    HAS_GRID_SLOPE model slope_limit := by
  intro model slope_limit first second
  simp only [model, slope_limit]
  induction terms with
  | nil => simp [GET_STEPS_APART]
  | cons term rest smaller =>
    have rest_is_bounded :=
      smaller (fun other member => features_are_bounded other (List.mem_cons_of_mem _ member))
    have head := features_are_bounded term (List.mem_cons_self ..) first second
    have weighted :
        (term.1 * term.2.1 first - term.1 * term.2.1 second).natAbs
          ≤ term.1.natAbs * term.2.2 * GET_STEPS_APART first second := by
      rw [← Int.mul_sub, Int.natAbs_mul, Nat.mul_assoc]
      exact Nat.mul_le_mul_left _ head
    simp only [List.map_cons, List.foldr_cons, Nat.add_mul]
    simp only [GET_STEPS_APART] at rest_is_bounded weighted ⊢
    omega

/-- On a grid a curve does not take every value in between, but it comes within
half a step's climb of each. -/
theorem on_a_grid_a_curve_comes_within_half_a_step_of_every_value_in_between
    {model : Int → Int}
    {slope_limit : Nat}
    (slope_is_bounded : HAS_GRID_SLOPE model slope_limit)
    (start label : Int)
    (starts_below : model start ≤ label) :
    ∀ step_count : Nat, label ≤ model (start + step_count) →
      ∃ input, start ≤ input ∧ input ≤ start + step_count
        ∧ 2 * GET_STEPS_APART label (model input) ≤ slope_limit := by
  intro step_count
  induction step_count with
  | zero =>
    intro ends_above
    have same : start + ((0 : Nat) : Int) = start := by omega
    rw [same] at ends_above
    refine ⟨start, Int.le_refl _, by omega, ?_⟩
    simp only [GET_STEPS_APART]
    omega
  | succ step_count smaller =>
    intro ends_above
    by_cases earlier : label ≤ model (start + step_count)
    · obtain ⟨input, after_start, before_end, close⟩ := smaller earlier
      exact ⟨input, after_start, by omega, close⟩
    · have one_step := slope_is_bounded (start + ((step_count + 1 : Nat) : Int))
        (start + step_count)
      have the_step_is_one :
          GET_STEPS_APART (start + ((step_count + 1 : Nat) : Int)) (start + step_count) = 1 := by
        simp only [GET_STEPS_APART]
        omega
      rw [the_step_is_one, Nat.mul_one] at one_step
      simp only [GET_STEPS_APART] at one_step ⊢
      by_cases lower_is_nearer :
          label - model (start + step_count) ≤ model (start + ((step_count + 1 : Nat) : Int)) - label
      · exact ⟨start + step_count, by omega, by omega, by omega⟩
      · exact ⟨start + ((step_count + 1 : Nat) : Int), by omega, Int.le_refl _, by omega⟩

/-! ### The rounding step of Lean's `Float` -/

open Float.Model.UnpackedFloat

/-- What the two extra bits of the mantissa remember after `shift + 1` bits are dropped. -/
theorem the_two_extra_bits_say_where_the_dropped_bits_lie
    (mantissa : Nat) :
    ∀ shift : Nat,
      let dropped := Nat.repeat ExtendedMantissa.shiftRightOne (shift + 1)
        (ExtendedMantissa.mk mantissa false false)
      let half := 2 ^ shift
      ∃ rest, rest < 2 * half
        ∧ mantissa = 2 * half * dropped.mantissa + rest
        ∧ (dropped.roundBit = true ↔ half ≤ rest)
        ∧ (dropped.stickyBit = true ↔ (rest ≠ 0 ∧ rest ≠ half)) := by
  intro shift
  have is_not_zero : ∀ n : Nat, (n != 0) = true ↔ n ≠ 0 := fun n => by
    cases n with
    | zero => exact ⟨fun impossible => Bool.noConfusion impossible, fun h => absurd rfl h⟩
    | succ k => exact ⟨fun _ => Nat.succ_ne_zero k, fun _ => rfl⟩
  induction shift with
  | zero =>
    refine ⟨mantissa % 2, by omega, ?_, ?_, ?_⟩
    · show mantissa = 2 * 2 ^ 0 * (mantissa / 2) + mantissa % 2
      omega
    · show (mantissa % 2 != 0) = true ↔ 2 ^ 0 ≤ mantissa % 2
      rw [is_not_zero, Nat.pow_zero]
      exact ⟨fun _ => by omega, fun _ _ => by omega⟩
    · show (false || false) = true ↔ (mantissa % 2 ≠ 0 ∧ mantissa % 2 ≠ 2 ^ 0)
      simp only [Bool.or_self, Bool.false_eq_true, false_iff, Nat.pow_zero]
      intro ⟨_, _⟩
      omega
  | succ shift smaller =>
    intro dropped half
    obtain ⟨rest, rest_lt, split, round_says, sticky_says⟩ := smaller
    let before := Nat.repeat ExtendedMantissa.shiftRightOne (shift + 1)
      (ExtendedMantissa.mk mantissa false false)
    have half_is_doubled : half = 2 * 2 ^ shift := by
      simp only [half, Nat.pow_succ, Nat.mul_comm]
    have half_pos : 0 < 2 ^ shift := Nat.two_pow_pos shift
    have next_mantissa : dropped.mantissa = before.mantissa / 2 := rfl
    have next_round : dropped.roundBit = (before.mantissa % 2 != 0) := rfl
    have next_sticky : dropped.stickyBit = (before.roundBit || before.stickyBit) := rfl
    have parity : before.mantissa % 2 = 0 ∨ before.mantissa % 2 = 1 :=
      Nat.mod_two_eq_zero_or_one _
    have halved : before.mantissa = 2 * (before.mantissa / 2) + before.mantissa % 2 := by omega
    refine ⟨rest + 2 * 2 ^ shift * (before.mantissa % 2), ?_, ?_, ?_, ?_⟩
    · rcases parity with even | odd
      · rw [even, Nat.mul_zero]
        omega
      · rw [odd, Nat.mul_one]
        omega
    · have regroup : 2 * 2 ^ shift * before.mantissa
          = 2 * half * (before.mantissa / 2) + 2 * 2 ^ shift * (before.mantissa % 2) := by
        conv => lhs; rw [halved]
        rw [Nat.mul_add, half_is_doubled, ← Nat.mul_assoc, Nat.mul_comm (2 * 2 ^ shift) 2]
      have old : mantissa = 2 * 2 ^ shift * before.mantissa + rest := split
      rw [next_mantissa]
      omega
    · rw [next_round, half_is_doubled]
      rw [is_not_zero]
      rcases parity with even | odd
      · rw [even, Nat.mul_zero]
        exact ⟨fun _ => by omega, fun _ _ => by omega⟩
      · rw [odd, Nat.mul_one]
        exact ⟨fun _ => by omega, fun _ _ => by omega⟩
    · rw [next_sticky, half_is_doubled, Bool.or_eq_true]
      have round_old : before.roundBit = true ↔ 2 ^ shift ≤ rest := round_says
      have sticky_old : before.stickyBit = true ↔ (rest ≠ 0 ∧ rest ≠ 2 ^ shift) := sticky_says
      rw [round_old, sticky_old]
      rcases parity with even | odd
      · rw [even, Nat.mul_zero]
        refine ⟨fun _ => ⟨fun _ => by omega, fun _ => by omega⟩, fun ⟨_, _⟩ => ?_⟩
        rcases Nat.lt_or_ge rest (2 ^ shift) with below | above
        · exact Or.inr ⟨fun _ => by omega, fun _ => by omega⟩
        · exact Or.inl above
      · rw [odd, Nat.mul_one]
        refine ⟨fun _ => ⟨fun _ => by omega, fun _ => by omega⟩, fun ⟨_, _⟩ => ?_⟩
        rcases Nat.lt_or_ge rest (2 ^ shift) with below | above
        · exact Or.inr ⟨fun _ => by omega, fun _ => by omega⟩
        · exact Or.inl above

/-- **Lean's `Float` rounds a mantissa to within half a unit.** Dropping
`shift + 1` bits and rounding to nearest, ties to even, gives a mantissa whose
value `rounded × 2 ^ (shift + 1)` is at most `2 ^ shift` from the exact one. -/
theorem the_rounding_of_a_float_mantissa_is_within_half_a_unit
    (mantissa shift : Nat) :
    let dropped := Nat.repeat ExtendedMantissa.shiftRightOne (shift + 1)
      (ExtendedMantissa.mk mantissa false false)
    let rounded_value := 2 ^ (shift + 1) * dropped.roundedMantissa
    let half_a_unit := 2 ^ shift
    rounded_value ≤ mantissa + half_a_unit ∧ mantissa ≤ rounded_value + half_a_unit := by
  intro dropped rounded_value half_a_unit
  obtain ⟨rest, rest_lt, split, round_says, sticky_says⟩ :=
    the_two_extra_bits_say_where_the_dropped_bits_lie mantissa shift
  have half_pos : 0 < 2 ^ shift := Nat.two_pow_pos shift
  have unit_is : 2 ^ (shift + 1) = 2 * 2 ^ shift := by rw [Nat.pow_succ, Nat.mul_comm]
  have kept_or_one_more :
      (dropped.roundedMantissa = dropped.mantissa ∧ rest ≤ 2 ^ shift)
        ∨ (dropped.roundedMantissa = dropped.mantissa + 1 ∧ 2 ^ shift ≤ rest) := by
    change (dropped.roundBit = true ↔ 2 ^ shift ≤ rest) at round_says
    change (dropped.stickyBit = true ↔ (rest ≠ 0 ∧ rest ≠ 2 ^ shift)) at sticky_says
    unfold ExtendedMantissa.roundedMantissa ExtendedMantissa.accuracy
    rcases dropped with ⟨kept, round_bit, sticky_bit⟩
    cases round_bit <;> cases sticky_bit <;>
      simp only [Accuracy.roundToNearestEven, Bool.false_eq_true, false_iff, true_iff] at *
    · clear sticky_says
      exact Or.inl ⟨by simp, by omega⟩
    · exact Or.inl ⟨by simp, by omega⟩
    · have tie : rest = 2 ^ shift := by
        rcases Nat.lt_or_ge (2 ^ shift) rest with more | less
        · exact absurd ⟨fun _ => by omega, fun _ => by omega⟩ sticky_says
        · exact Nat.le_antisymm less round_says
      clear sticky_says
      rcases Nat.mod_two_eq_zero_or_one kept with even | odd
      · exact Or.inl ⟨by simp [even], Nat.le_of_eq tie⟩
      · exact Or.inr ⟨by simp [odd], Nat.le_of_eq tie.symm⟩
    · exact Or.inr ⟨by simp, by omega⟩
  have old : mantissa = 2 * 2 ^ shift * dropped.mantissa + rest := split
  have value_is : rounded_value = 2 * 2 ^ shift * dropped.roundedMantissa := by
    simp only [rounded_value, unit_is]
  rcases kept_or_one_more with ⟨kept, short⟩ | ⟨more, long⟩
  · rw [kept] at value_is
    simp only [half_a_unit]
    exact ⟨by omega, by omega⟩
  · rw [more, Nat.mul_add, Nat.mul_one] at value_is
    simp only [half_a_unit]
    exact ⟨by omega, by omega⟩

end SquigglyLine.Quantised
