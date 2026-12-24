/-
Squiggles per parameter: the ceiling for a ReLU stack, and two tight counts.

A line made of straight pieces can cross a level at most once per piece. So
to bound the squiggles of a network it is enough to count its bends: the
inputs where it may stop being straight. The page is
`book/connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md`.

Part 1, counting bends.
* `a_line_makes_at_most_one_more_squiggle_than_it_has_bends` : a continuous
  line with `bend_count` bends makes at most `bend_count + 1` squiggles.

Part 2, the ReLU stack on one input. Put a ReLU on a layer whose outputs are
straight between the same `bend_count` bends. Each unit adds at most one bend
in each of the `bend_count + 1` pieces, so the number of pieces is multiplied
by at most `width + 1`. After `layer_count` layers there are at most
`(width + 1) ^ layer_count` pieces, which is at most
`(2 * width) ^ layer_count` once `width` is at least 1.
* `one_relu_unit_adds_at_most_one_bend_to_every_piece`
* `the_outputs_of_a_relu_stack_have_few_bends`
* `relu_stack_makes_at_most_width_plus_one_to_the_layers_squiggles`
* `relu_stack_makes_at_most_twice_width_to_the_layers_squiggles`

Part 3, two tight counts.
* `steps_reach_one_squiggle_per_unit` : `unit_count` steps do make
  `unit_count` squiggles.
* `leaky_layer_makes_at_most_unit_count_plus_one_squiggles` : a leaky ReLU
  layer has one bend per unit, so it makes at most `unit_count + 1`
  squiggles, as a ReLU layer does.

| Name                  | Meaning                                              |
|-----------------------|------------------------------------------------------|
| `HAS_ITS_BENDS_AT`    | straight on every stretch with no bend strictly inside |
| `GET_STACK_OUTPUTS`   | the outputs of a stack of ReLU layers on one input   |
| `GET_RELU_STACK`      | that stack followed by a weighted sum                |

Not here: more than one input; skip connections; any claim about training.
-/
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».SquigglesPerParameter
import «connection-to-the-wind-tunnel».folds.DepthSeparation

namespace SquigglyLine

/-! ## Part 1: counting bends -/

/-- A model has its bends at `bends` if it is a straight line on every stretch
that has none of them strictly inside.
Python: `all(is_straight(model, a, b) for a, b if not any(a < x < b for x in bends))`. -/
def HAS_ITS_BENDS_AT
    (model : RealFunction)
    (bends : Finset ℝ) : Prop :=
  ∀ left right : ℝ, (∀ bend ∈ bends, bend ∉ Set.Ioo left right) →
    IS_AFFINE_ON model (Set.Icc left right)

/-- A model with bends at a set also has its bends at any larger set. -/
theorem more_bends_may_always_be_allowed
    {model : RealFunction}
    {bends more_bends : Finset ℝ}
    (has_bends : HAS_ITS_BENDS_AT model bends)
    (bends_are_among_them : bends ⊆ more_bends) :
    let has_more_bends := HAS_ITS_BENDS_AT model more_bends
    has_more_bends := by
  unfold_named_pieces
  intro left right no_bend_inside
  exact has_bends left right
    fun bend bend_in => no_bend_inside bend (bends_are_among_them bend_in)

/-- A weighted sum of models with bends at a set, plus a constant, has its
bends at that set. -/
theorem weighted_sum_adds_no_bend
    {Index : Type*}
    (indices : Finset Index)
    (gains : Index → ℝ)
    (constant : ℝ)
    (models : Index → RealFunction)
    (bends : Finset ℝ)
    (each_has_bends : ∀ i ∈ indices, HAS_ITS_BENDS_AT (models i) bends) :
    let weighted_sum : RealFunction :=
      fun input => (∑ i ∈ indices, gains i * models i input) + constant
    let sum_has_bends := HAS_ITS_BENDS_AT weighted_sum bends
    sum_has_bends := by
  unfold_named_pieces
  intro left right no_bend_inside
  obtain ⟨slope, intercept, sum_is_straight⟩ :=
    sum_of_straight_lines_is_a_straight_line indices
      (fun i input => gains i * models i input)
      (stretch := Set.Icc left right)
      (fun i i_in => IS_AFFINE_ON.const_mul (model := models i) (gains i)
        (each_has_bends i i_in left right no_bend_inside))
  refine ⟨slope, intercept + constant, fun input input_in => ?_⟩
  have value := sum_is_straight input input_in
  beta_reduce at value ⊢
  rw [value]
  ring

/-- **A line makes at most one squiggle more than it has bends.** Between two
neighbouring crossings of a level the line leaves the level and comes back, so
it bends there. -/
theorem a_line_makes_at_most_one_more_squiggle_than_it_has_bends
    {model : RealFunction}
    {bends : Finset ℝ}
    (model_is_continuous : Continuous model)
    (has_bends : HAS_ITS_BENDS_AT model bends)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles :
      MAKES_SQUIGGLES model checkpoints level squiggle_count) :
    let squiggle_limit := bends.card + 1
    squiggle_count ≤ squiggle_limit := by
  unfold_named_pieces
  obtain ⟨checkpoints_increase, is_low_at_even, is_high_at_odd⟩ := makes_squiggles
  have checkpoint_is_off_level : ∀ i ≤ squiggle_count,
      model (checkpoints i) ≠ level := by
    intro i i_le
    by_cases i_is_even : Even i
    · exact (is_low_at_even i i_le i_is_even).ne
    · exact (is_high_at_odd i i_le i_is_even).ne'
  -- In every step the line crosses the level, strictly inside the step.
  have every_step_has_crossing : ∀ i, i < squiggle_count →
      ∃ crossing, checkpoints i < crossing ∧ crossing < checkpoints (i + 1)
        ∧ model crossing = level := by
    intro i i_lt
    have step_is_ordered : checkpoints i ≤ checkpoints (i + 1) :=
      (checkpoints_increase (Nat.lt_succ_self i)).le
    have level_is_taken :
        ∃ crossing ∈ Set.Icc (checkpoints i) (checkpoints (i + 1)),
          model crossing = level := by
      by_cases i_is_even : Even i
      · have low_at_start := is_low_at_even i i_lt.le i_is_even
        have high_at_end := is_high_at_odd (i + 1) i_lt
          (by rw [Nat.even_add_one]; exact not_not.mpr i_is_even)
        exact intermediate_value_Icc step_is_ordered
          model_is_continuous.continuousOn ⟨low_at_start.le, high_at_end.le⟩
      · have high_at_start := is_high_at_odd i i_lt.le i_is_even
        have low_at_end := is_low_at_even (i + 1) i_lt
          (by rw [Nat.even_add_one]; exact i_is_even)
        exact intermediate_value_Icc' step_is_ordered
          model_is_continuous.continuousOn ⟨low_at_end.le, high_at_start.le⟩
    obtain ⟨crossing, ⟨after_start, before_end⟩, is_at_level⟩ := level_is_taken
    have crossing_ne_start : crossing ≠ checkpoints i := by
      intro is_start
      rw [is_start] at is_at_level
      exact checkpoint_is_off_level i i_lt.le is_at_level
    have crossing_ne_end : crossing ≠ checkpoints (i + 1) := by
      intro is_end
      rw [is_end] at is_at_level
      exact checkpoint_is_off_level (i + 1) i_lt is_at_level
    exact ⟨crossing, lt_of_le_of_ne after_start (Ne.symm crossing_ne_start),
      lt_of_le_of_ne before_end crossing_ne_end, is_at_level⟩
  choose! crossing_of_step crossing_of_step_spec using every_step_has_crossing
  -- Between two neighbouring crossings the line is not one straight piece.
  have every_gap_has_bend : ∀ i ∈ Finset.range (squiggle_count - 1),
      ∃ bend ∈ bends,
        crossing_of_step i < bend ∧ bend < crossing_of_step (i + 1) := by
    intro i i_in_range
    have i_lt : i + 1 < squiggle_count := by
      have := Finset.mem_range.mp i_in_range
      omega
    obtain ⟨-, before_checkpoint, first_at_level⟩ :=
      crossing_of_step_spec i (by omega)
    obtain ⟨after_checkpoint, -, second_at_level⟩ :=
      crossing_of_step_spec (i + 1) i_lt
    by_contra no_bend
    obtain ⟨slope, intercept, is_straight⟩ :=
      has_bends (crossing_of_step i) (crossing_of_step (i + 1))
        fun bend bend_in inside => no_bend ⟨bend, bend_in, inside.1, inside.2⟩
    have ordered := before_checkpoint.trans after_checkpoint
    have first_value := is_straight _ ⟨le_refl _, ordered.le⟩
    have second_value := is_straight _ ⟨ordered.le, le_refl _⟩
    have middle_value := is_straight (checkpoints (i + 1))
      ⟨before_checkpoint.le, after_checkpoint.le⟩
    -- A straight line with the same value at both ends is flat.
    have slope_is_zero : slope = 0 := by
      have flat : slope
          * (crossing_of_step (i + 1) - crossing_of_step i) = 0 := by
        linarith
      rcases mul_eq_zero.mp flat with zero_slope | same_point
      · exact zero_slope
      · linarith
    rw [slope_is_zero, zero_mul, zero_add] at first_value middle_value
    exact checkpoint_is_off_level (i + 1) i_lt.le (by linarith)
  choose! bend_of_gap bend_of_gap_spec using every_gap_has_bend
  have later_crossing_is_not_earlier : ∀ i k, i + 1 ≤ k → k < squiggle_count →
      crossing_of_step (i + 1) ≤ crossing_of_step k := by
    intro i k i_succ_le_k k_lt
    rcases Nat.eq_or_lt_of_le i_succ_le_k with same_step | earlier_step
    · rw [same_step]
    · obtain ⟨-, before_next, -⟩ := crossing_of_step_spec (i + 1) (by omega)
      obtain ⟨after_own, -, -⟩ := crossing_of_step_spec k k_lt
      have ordered :=
        checkpoints_increase.monotone (show i + 1 + 1 ≤ k by omega)
      linarith
  -- The gaps do not overlap, so no bend is counted twice.
  have bend_of_gap_injective :
      Set.InjOn bend_of_gap (Finset.range (squiggle_count - 1) : Set ℕ) := by
    intro gap gap_in other_gap other_in same_bend
    have gap_lt := Finset.mem_range.mp (Finset.mem_coe.mp gap_in)
    have other_lt := Finset.mem_range.mp (Finset.mem_coe.mp other_in)
    obtain ⟨-, after_left, before_right⟩ :=
      bend_of_gap_spec gap (Finset.mem_coe.mp gap_in)
    obtain ⟨-, other_after_left, other_before_right⟩ :=
      bend_of_gap_spec other_gap (Finset.mem_coe.mp other_in)
    by_contra gaps_differ
    rcases Nat.lt_or_gt_of_ne gaps_differ with gap_first | other_first
    · have := later_crossing_is_not_earlier gap other_gap (by omega) (by omega)
      linarith
    · have := later_crossing_is_not_earlier other_gap gap (by omega) (by omega)
      linarith
  have gaps_are_at_most_bends :=
    Finset.card_le_card_of_injOn bend_of_gap
      (fun gap gap_in => (bend_of_gap_spec gap gap_in).1) bend_of_gap_injective
  rw [Finset.card_range] at gaps_are_at_most_bends
  omega

/-! ## Part 2: the ReLU stack -/

/-- **One ReLU unit adds at most one bend to every piece.** If `reading` has
its bends at `bends`, then `max reading 0` has its bends at `bends` and at most
`bends.card + 1` further inputs: one zero of the reading in each piece. -/
theorem one_relu_unit_adds_at_most_one_bend_to_every_piece
    {reading : RealFunction}
    {bends : Finset ℝ}
    (has_bends : HAS_ITS_BENDS_AT reading bends) :
    let unit_output : RealFunction := fun input => max (reading input) 0
    ∃ zeros : Finset ℝ,
      zeros.card ≤ bends.card + 1
        ∧ HAS_ITS_BENDS_AT unit_output (bends ∪ zeros) := by
  unfold_named_pieces
  classical
  -- A piece is the set of inputs with a given number of bends at or below.
  let bends_below := fun input : ℝ => bends.filter (· ≤ input)
  let is_zero_of_piece := fun (piece : ℕ) (input : ℝ) =>
    reading input = 0 ∧ (bends_below input).card = piece
  let chosen_zero := fun piece : ℕ =>
    if has_zero : ∃ input, is_zero_of_piece piece input
    then has_zero.choose else 0
  refine ⟨(Finset.range (bends.card + 1)).image chosen_zero, ?_, ?_⟩
  · exact Finset.card_image_le.trans (Finset.card_range _).le
  intro left right no_bend_inside
  rcases lt_or_ge left right with left_lt_right | right_le_left
  swap
  · -- A stretch of at most one point is straight.
    refine ⟨0, max (reading left) 0, fun input input_in => ?_⟩
    have : input = left :=
      le_antisymm (input_in.2.trans right_le_left) input_in.1
    simp [this]
  have no_old_bend : ∀ bend ∈ bends, bend ∉ Set.Ioo left right :=
    fun bend bend_in =>
      no_bend_inside bend (Finset.mem_union_left _ bend_in)
  obtain ⟨slope, intercept, is_straight⟩ :=
    has_bends left right no_old_bend
  have left_value := is_straight left ⟨le_refl _, left_lt_right.le⟩
  have right_value := is_straight right ⟨left_lt_right.le, le_refl _⟩
  -- If the reading does not change sign strictly, the unit is straight.
  by_cases never_negative : 0 ≤ reading left ∧ 0 ≤ reading right
  · refine ⟨slope, intercept, fun input input_in => ?_⟩
    have value := is_straight input input_in
    have nonneg : 0 ≤ reading input := by
      rcases le_total 0 slope with up | down
      · have := mul_le_mul_of_nonneg_left input_in.1 up
        linarith [never_negative.1]
      · have := mul_le_mul_of_nonpos_left input_in.2 down
        linarith [never_negative.2]
    beta_reduce
    rw [max_eq_left nonneg, value]
  by_cases never_positive : reading left ≤ 0 ∧ reading right ≤ 0
  · refine ⟨0, 0, fun input input_in => ?_⟩
    have value := is_straight input input_in
    have nonpos : reading input ≤ 0 := by
      rcases le_total 0 slope with up | down
      · have := mul_le_mul_of_nonneg_left input_in.2 up
        linarith [never_positive.2]
      · have := mul_le_mul_of_nonpos_left input_in.1 down
        linarith [never_positive.1]
    simp [max_eq_right nonpos]
  -- Otherwise it has a zero strictly inside, which is the chosen one.
  exfalso
  have opposite_signs :
      (reading left < 0 ∧ 0 < reading right)
        ∨ (0 < reading left ∧ reading right < 0) := by
    rcases lt_trichotomy (reading left) 0 with low | zero | high
    · refine Or.inl ⟨low, ?_⟩
      by_contra not_high
      exact never_positive ⟨low.le, not_lt.mp not_high⟩
    · exfalso
      rcases le_total 0 (reading right) with up | down
      · exact never_negative ⟨zero.ge, up⟩
      · exact never_positive ⟨zero.le, down⟩
    · refine Or.inr ⟨high, ?_⟩
      by_contra not_low
      exact never_negative ⟨high.le, not_lt.mp not_low⟩
  have slope_ne_zero : slope ≠ 0 := by
    intro flat
    rw [flat, zero_mul, zero_add] at left_value right_value
    rcases opposite_signs with ⟨_, _⟩ | ⟨_, _⟩ <;> linarith
  set crossing := -intercept / slope with crossing_def
  have crossing_is_zero : slope * crossing + intercept = 0 := by
    rw [crossing_def]
    field_simp
    ring
  have crossing_inside : left < crossing ∧ crossing < right := by
    rcases opposite_signs with ⟨low, high⟩ | ⟨high, low⟩
    · have slope_pos : 0 < slope := by
        by_contra not_pos
        have := mul_le_mul_of_nonpos_left left_lt_right.le (not_lt.mp not_pos)
        linarith
      exact ⟨lt_of_mul_lt_mul_left (by linarith) slope_pos.le,
        lt_of_mul_lt_mul_left (by linarith) slope_pos.le⟩
    · have slope_neg : slope < 0 := by
        by_contra not_neg
        have := mul_le_mul_of_nonneg_left left_lt_right.le (not_lt.mp not_neg)
        linarith
      constructor
      · by_contra not_after
        have := mul_le_mul_of_nonpos_left (not_lt.mp not_after) slope_neg.le
        linarith
      · by_contra not_before
        have := mul_le_mul_of_nonpos_left (not_lt.mp not_before) slope_neg.le
        linarith
  have reading_at_crossing : reading crossing = 0 := by
    rw [is_straight crossing
      ⟨crossing_inside.1.le, crossing_inside.2.le⟩]
    exact crossing_is_zero
  set piece := (bends_below crossing).card with piece_def
  have has_zero : ∃ input, is_zero_of_piece piece input :=
    ⟨crossing, reading_at_crossing, rfl⟩
  set zero := chosen_zero piece with zero_def
  have zero_spec : is_zero_of_piece piece zero := by
    rw [zero_def]
    simp only [chosen_zero, dite_eq_left has_zero]
    exact has_zero.choose_spec
  have zero_is_listed :
      zero ∈ (Finset.range (bends.card + 1)).image chosen_zero := by
    refine Finset.mem_image_of_mem _ (Finset.mem_range.mpr ?_)
    exact Nat.lt_succ_of_le (Finset.card_filter_le _ _)
  -- Same number of bends below: the two zeros are in one straight piece.
  have no_bend_between : ∀ first second : ℝ, first ≤ second →
      (bends_below first).card = (bends_below second).card →
      ∀ bend ∈ bends, bend ≤ second → bend ≤ first := by
    intro first second first_le_second same_count bend bend_in bend_le
    have subset : bends_below first ⊆ bends_below second := by
      intro b b_in
      obtain ⟨b_mem, b_le⟩ := Finset.mem_filter.mp b_in
      exact Finset.mem_filter.mpr ⟨b_mem, b_le.trans first_le_second⟩
    have equal := Finset.eq_of_subset_of_card_le subset same_count.ge
    have in_second : bend ∈ bends_below second :=
      Finset.mem_filter.mpr ⟨bend_in, bend_le⟩
    rw [← equal] at in_second
    exact (Finset.mem_filter.mp in_second).2
  have zero_is_crossing : zero = crossing := by
    have joint_is_free : ∀ bend ∈ bends,
        bend ∉ Set.Ioo (min zero left) (max zero right) := by
      intro bend bend_in inside
      have not_in_stretch := no_old_bend bend bend_in
      rcases le_or_gt bend left with before | after
      · -- A bend between `zero` and `left`.
        have zero_lt_bend : zero < bend := by
          rcases min_lt_iff.mp inside.1 with h | h
          · exact h
          · exact absurd before (not_le.mpr h)
        have zero_lt_crossing : zero ≤ crossing :=
          (zero_lt_bend.le.trans before).trans crossing_inside.1.le
        have := no_bend_between zero crossing zero_lt_crossing
          zero_spec.2 bend bend_in (before.trans crossing_inside.1.le)
        linarith
      · have right_le_bend : right ≤ bend := by
          by_contra lt
          exact not_in_stretch ⟨after, not_le.mp lt⟩
        have bend_lt_zero : bend < zero := by
          rcases lt_max_iff.mp inside.2 with h | h
          · exact h
          · exact absurd right_le_bend (not_le.mpr h)
        have crossing_le_zero : crossing ≤ zero :=
          (crossing_inside.2.le.trans right_le_bend).trans bend_lt_zero.le
        have := no_bend_between crossing zero crossing_le_zero
          zero_spec.2.symm bend bend_in bend_lt_zero.le
        linarith [crossing_inside.2]
    obtain ⟨joint_slope, joint_intercept, joint_straight⟩ :=
      has_bends _ _ joint_is_free
    have at_left := joint_straight left
      ⟨min_le_right _ _, left_lt_right.le.trans (le_max_right _ _)⟩
    have at_right := joint_straight right
      ⟨(min_le_right _ _).trans left_lt_right.le, le_max_right _ _⟩
    have at_zero := joint_straight zero
      ⟨min_le_left _ _, le_max_left _ _⟩
    have at_crossing := joint_straight crossing
      ⟨(min_le_right _ _).trans crossing_inside.1.le,
        crossing_inside.2.le.trans (le_max_right _ _)⟩
    have joint_slope_ne_zero : joint_slope ≠ 0 := by
      intro flat
      rw [flat, zero_mul, zero_add] at at_left at_right
      rcases opposite_signs with ⟨_, _⟩ | ⟨_, _⟩ <;> linarith
    have same : joint_slope * zero = joint_slope * crossing := by
      linarith [zero_spec.1]
    exact mul_left_cancel₀ joint_slope_ne_zero same
  exact no_bend_inside zero (Finset.mem_union_right _ zero_is_listed)
    (zero_is_crossing ▸ ⟨crossing_inside.1, crossing_inside.2⟩)

/-- The outputs of a stack of `layer_count` ReLU layers, `width` units wide, on
one input. Before the first layer every one of the `width` slots holds the
input itself.
Python: `h = [x] * width; for l in range(n): h = relu(W[l] @ h + b[l])`. -/
noncomputable def GET_STACK_OUTPUTS
    {width : ℕ}
    (weights : ℕ → Fin width → Fin width → ℝ)
    (biases : ℕ → Fin width → ℝ) : ℕ → Fin width → RealFunction
  | 0, _ => fun input => input
  | layer_count + 1, unit => fun input =>
      max ((∑ from_unit, weights layer_count unit from_unit
        * GET_STACK_OUTPUTS weights biases layer_count from_unit input)
        + biases layer_count unit) 0

/-- A stack of ReLU layers followed by a weighted sum of its last layer.
Python: `output_bias + sum(gains[u] * h[u] for u in units)`. -/
noncomputable def GET_RELU_STACK
    {width : ℕ}
    (weights : ℕ → Fin width → Fin width → ℝ)
    (biases : ℕ → Fin width → ℝ)
    (gains : Fin width → ℝ)
    (output_bias : ℝ)
    (layer_count : ℕ) : RealFunction :=
  fun input => (∑ unit, gains unit
    * GET_STACK_OUTPUTS weights biases layer_count unit input) + output_bias

/-- Every output of a ReLU stack is continuous. -/
theorem every_output_of_a_relu_stack_is_continuous
    {width : ℕ}
    (weights : ℕ → Fin width → Fin width → ℝ)
    (biases : ℕ → Fin width → ℝ)
    (layer_count : ℕ)
    (unit : Fin width) :
    let output := GET_STACK_OUTPUTS weights biases layer_count unit
    let is_continuous := Continuous output
    is_continuous := by
  unfold_named_pieces
  induction layer_count generalizing unit with
  | zero => exact continuous_id
  | succ layer_count so_far =>
    exact ((continuous_finsetSum _ fun from_unit _ =>
      continuous_const.mul (so_far from_unit)).add continuous_const).max
      continuous_const

/-- **The outputs of a ReLU stack have few bends.** All the outputs of layer
`layer_count` share a set of bends that cuts the line into at most
`(width + 1) ^ layer_count` pieces. -/
theorem the_outputs_of_a_relu_stack_have_few_bends
    {width : ℕ}
    (weights : ℕ → Fin width → Fin width → ℝ)
    (biases : ℕ → Fin width → ℝ)
    (layer_count : ℕ) :
    let piece_limit := (width + 1) ^ layer_count
    let outputs := GET_STACK_OUTPUTS weights biases layer_count
    ∃ bends : Finset ℝ,
      bends.card + 1 ≤ piece_limit
        ∧ ∀ unit, HAS_ITS_BENDS_AT (outputs unit) bends := by
  unfold_named_pieces
  induction layer_count with
  | zero =>
    refine ⟨∅, by simp, fun unit left right _ => ?_⟩
    exact ⟨1, 0, fun input _ => by simp [GET_STACK_OUTPUTS]⟩
  | succ layer_count so_far =>
    obtain ⟨bends, few_bends, have_bends⟩ := so_far
    classical
    let reading := fun (unit : Fin width) (input : ℝ) =>
      (∑ from_unit, weights layer_count unit from_unit
        * GET_STACK_OUTPUTS weights biases layer_count from_unit input)
        + biases layer_count unit
    have reading_has_bends : ∀ unit, HAS_ITS_BENDS_AT (reading unit) bends :=
      fun unit => weighted_sum_adds_no_bend Finset.univ
        (weights layer_count unit) (biases layer_count unit)
        (GET_STACK_OUTPUTS weights biases layer_count) bends
        fun from_unit _ => have_bends from_unit
    have added := fun unit =>
      one_relu_unit_adds_at_most_one_bend_to_every_piece
        (reading_has_bends unit)
    choose zeros few_zeros has_new_bends using added
    refine ⟨bends ∪ Finset.univ.biUnion zeros, ?_, fun unit => ?_⟩
    · have union_le := Finset.card_union_le bends (Finset.univ.biUnion zeros)
      have zeros_le :
          (Finset.univ.biUnion zeros).card ≤ width * (bends.card + 1) := by
        have := Finset.card_biUnion_le_card_mul Finset.univ zeros
          (bends.card + 1) fun unit _ => few_zeros unit
        simpa using this
      calc (bends ∪ Finset.univ.biUnion zeros).card + 1
          ≤ (bends.card + 1) * (width + 1) := by nlinarith
        _ ≤ (width + 1) ^ layer_count * (width + 1) :=
            Nat.mul_le_mul_right _ few_bends
        _ = (width + 1) ^ (layer_count + 1) := (pow_succ _ _).symm
    · refine more_bends_may_always_be_allowed (has_new_bends unit) ?_
      exact Finset.union_subset_union_right
        (Finset.subset_biUnion_of_mem zeros (Finset.mem_univ unit))

/-- **A ReLU stack makes at most `(width + 1) ^ layer_count` squiggles.** -/
theorem relu_stack_makes_at_most_width_plus_one_to_the_layers_squiggles
    {width : ℕ}
    (weights : ℕ → Fin width → Fin width → ℝ)
    (biases : ℕ → Fin width → ℝ)
    (gains : Fin width → ℝ)
    (output_bias : ℝ)
    (layer_count : ℕ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_RELU_STACK weights biases gains output_bias layer_count)
      checkpoints level squiggle_count) :
    let squiggle_limit := (width + 1) ^ layer_count
    squiggle_count ≤ squiggle_limit := by
  unfold_named_pieces
  obtain ⟨bends, few_bends, have_bends⟩ :=
    the_outputs_of_a_relu_stack_have_few_bends weights biases layer_count
  have stack_has_bends : HAS_ITS_BENDS_AT
      (GET_RELU_STACK weights biases gains output_bias layer_count) bends :=
    weighted_sum_adds_no_bend Finset.univ gains output_bias
      (GET_STACK_OUTPUTS weights biases layer_count) bends
      fun unit _ => have_bends unit
  have stack_is_continuous : Continuous
      (GET_RELU_STACK weights biases gains output_bias layer_count) :=
    (continuous_finsetSum _ fun unit _ => continuous_const.mul
      (every_output_of_a_relu_stack_is_continuous weights biases
        layer_count unit)).add continuous_const
  have count := a_line_makes_at_most_one_more_squiggle_than_it_has_bends
    stack_is_continuous stack_has_bends makes_squiggles
  exact le_trans count few_bends

/-- **The ceiling `(2 * width) ^ layer_count`.** With at least one unit per
layer, a ReLU stack on one input makes at most `(2 * width) ^ layer_count`
squiggles (the count of Telgarsky, 2016). -/
theorem relu_stack_makes_at_most_twice_width_to_the_layers_squiggles
    {width : ℕ}
    (width_pos : 0 < width)
    (weights : ℕ → Fin width → Fin width → ℝ)
    (biases : ℕ → Fin width → ℝ)
    (gains : Fin width → ℝ)
    (output_bias : ℝ)
    (layer_count : ℕ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_RELU_STACK weights biases gains output_bias layer_count)
      checkpoints level squiggle_count) :
    let squiggle_limit := (2 * width) ^ layer_count
    squiggle_count ≤ squiggle_limit := by
  unfold_named_pieces
  have count : squiggle_count ≤ (width + 1) ^ layer_count :=
    relu_stack_makes_at_most_width_plus_one_to_the_layers_squiggles
      weights biases gains output_bias layer_count makes_squiggles
  exact count.trans (Nat.pow_le_pow_left (by omega) _)

/-! ## Part 3: two tight counts -/

/-- Alternating ones: the sum of the first `term_count` terms `1, -1, 1, ...`
is 0 for an even count and 1 for an odd one. -/
theorem alternating_ones_add_up_to_the_parity
    (term_count : ℕ) :
    let alternating_sum := ∑ j ∈ Finset.range term_count, (-1 : ℝ) ^ j
    let parity : ℝ := if Even term_count then 0 else 1
    alternating_sum = parity := by
  unfold_named_pieces
  induction term_count with
  | zero => simp
  | succ term_count so_far =>
    rw [Finset.sum_range_succ, so_far]
    rcases Nat.even_or_odd term_count with even | odd
    · simp [even, Nat.even_add_one, even.neg_one_pow]
    · simp [Nat.not_even_iff_odd.mpr odd, Nat.even_add_one, odd.neg_one_pow]

/-- **`unit_count` steps reach `unit_count` squiggles.** The network
`-1/2 + sum over j of (-1) ^ j * step (input - j)` is `-1/2` at `-1/2`,
`1/2` at `1/2`, `-1/2` at `3/2`, and so on. -/
theorem steps_reach_one_squiggle_per_unit
    (unit_count : ℕ) :
    let later_layers := fun outputs : Fin unit_count → ℝ =>
      -(1 / 2) + ∑ unit : Fin unit_count, (-1 : ℝ) ^ (unit : ℕ) * outputs unit
    let weights := fun _ : Fin unit_count => (1 : ℝ)
    let biases := fun unit : Fin unit_count => -((unit : ℕ) : ℝ)
    let network := GET_STEP_NETWORK later_layers weights biases
    let checkpoints := fun i : ℕ => (i : ℝ) - 1 / 2
    MAKES_SQUIGGLES network checkpoints 0 unit_count := by
  unfold_named_pieces
  have value : ∀ i ≤ unit_count,
      GET_STEP_NETWORK
        (fun outputs : Fin unit_count → ℝ =>
          -(1 / 2) + ∑ unit : Fin unit_count,
            (-1 : ℝ) ^ (unit : ℕ) * outputs unit)
        (fun _ => (1 : ℝ)) (fun unit => -((unit : ℕ) : ℝ))
        ((i : ℝ) - 1 / 2)
      = -(1 / 2) + (if Even i then 0 else 1) := by
    intro i i_le
    unfold GET_STEP_NETWORK APPLY_STEP
    beta_reduce
    congr 1
    rw [Fin.sum_univ_eq_sum_range (fun j : ℕ => (-1 : ℝ) ^ j
      * if (0 : ℝ) ≤ 1 * ((i : ℝ) - 1 / 2) + -(j : ℝ) then 1 else 0)]
    have only_the_first : ∀ j ∈ Finset.range unit_count,
        ((-1 : ℝ) ^ j
          * if (0 : ℝ) ≤ 1 * ((i : ℝ) - 1 / 2) + -(j : ℝ) then 1 else 0)
        = if j < i then (-1 : ℝ) ^ j else 0 := by
      intro j _
      by_cases j_lt : j < i
      · have : (j : ℝ) + 1 ≤ i := by exact_mod_cast j_lt
        rw [ite_eq_left (by linarith), ite_eq_left j_lt, mul_one]
      · have : (i : ℝ) ≤ j := by exact_mod_cast not_lt.mp j_lt
        rw [ite_eq_right (by linarith), ite_eq_right j_lt, mul_zero]
    rw [Finset.sum_congr rfl only_the_first, ← Finset.sum_filter]
    have first_terms :
        (Finset.range unit_count).filter (· < i) = Finset.range i := by
      ext j
      simp only [Finset.mem_filter, Finset.mem_range]
      omega
    rw [first_terms]
    exact alternating_ones_add_up_to_the_parity i
  refine ⟨?_, fun i i_le i_even => ?_, fun i i_le i_odd => ?_⟩
  · intro first second first_lt_second
    have : (first : ℝ) < second := by exact_mod_cast first_lt_second
    dsimp only
    linarith
  · rw [value i i_le, ite_eq_left i_even]
    norm_num
  · rw [value i i_le, ite_eq_right i_odd]
    norm_num

/-- **A leaky layer makes at most `unit_count + 1` squiggles.** Each leaky unit
bends at one input at most, where its reading is zero, and the sum bends
nowhere else. -/
theorem leaky_layer_makes_at_most_unit_count_plus_one_squiggles
    {unit_count : ℕ}
    {leak : ℝ}
    (leak_le_one : leak ≤ 1)
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_LEAKY_LAYER leak gains weights biases output_bias)
      checkpoints level squiggle_count) :
    let squiggle_limit := unit_count + 1
    squiggle_count ≤ squiggle_limit := by
  unfold_named_pieces
  classical
  let kinks : Finset ℝ :=
    Finset.univ.image fun unit => -biases unit / weights unit
  have unit_has_bends : ∀ unit, HAS_ITS_BENDS_AT
      (fun input =>
        APPLY_LEAKY_RELU leak (weights unit * input + biases unit)) kinks := by
    intro unit left right no_kink_inside
    by_cases flat : weights unit = 0
    · exact ⟨0, APPLY_LEAKY_RELU leak (biases unit),
        fun input _ => by simp [flat]⟩
    have kink_is_listed : -biases unit / weights unit ∈ kinks :=
      Finset.mem_image_of_mem _ (Finset.mem_univ unit)
    have outside := no_kink_inside _ kink_is_listed
    have reading_is : ∀ input, weights unit * input + biases unit
        = weights unit * (input - -biases unit / weights unit) := by
      intro input
      field_simp
      ring
    -- The kink is on one side of the stretch: the reading keeps one sign.
    have one_sign :
        (∀ input ∈ Set.Icc left right,
          0 ≤ weights unit * input + biases unit)
        ∨ (∀ input ∈ Set.Icc left right,
          weights unit * input + biases unit ≤ 0) := by
      have side : -biases unit / weights unit ≤ left
          ∨ right ≤ -biases unit / weights unit := by
        by_contra both
        push Not at both
        exact outside ⟨both.1, both.2⟩
      rcases side with kink_left | kink_right
      · rcases le_total 0 (weights unit) with up | down
        · refine Or.inl fun input input_in => ?_
          rw [reading_is]
          exact mul_nonneg up (by linarith [input_in.1])
        · refine Or.inr fun input input_in => ?_
          rw [reading_is]
          exact mul_nonpos_of_nonpos_of_nonneg down (by linarith [input_in.1])
      · rcases le_total 0 (weights unit) with up | down
        · refine Or.inr fun input input_in => ?_
          rw [reading_is]
          exact mul_nonpos_of_nonneg_of_nonpos up (by linarith [input_in.2])
        · refine Or.inl fun input input_in => ?_
          rw [reading_is]
          exact mul_nonneg_of_nonpos_of_nonpos down (by linarith [input_in.2])
    have formula : ∀ input, APPLY_LEAKY_RELU leak
        (weights unit * input + biases unit)
        = leak * (weights unit * input + biases unit)
          + (1 - leak) * max (weights unit * input + biases unit) 0 :=
      fun input => leaky_relu_is_a_relu_plus_a_straight_line leak_le_one _
    rcases one_sign with nonneg | nonpos
    · refine ⟨weights unit, biases unit, fun input input_in => ?_⟩
      beta_reduce
      rw [formula, max_eq_left (nonneg input input_in)]
      ring
    · refine ⟨leak * weights unit, leak * biases unit,
        fun input input_in => ?_⟩
      beta_reduce
      rw [formula, max_eq_right (nonpos input input_in)]
      ring
  have layer_is : GET_LEAKY_LAYER leak gains weights biases output_bias
      = fun input => (∑ unit, gains unit
          * APPLY_LEAKY_RELU leak (weights unit * input + biases unit))
        + output_bias := by
    funext input
    unfold GET_LEAKY_LAYER
    ring
  have layer_has_bends : HAS_ITS_BENDS_AT
      (GET_LEAKY_LAYER leak gains weights biases output_bias) kinks := by
    rw [layer_is]
    exact weighted_sum_adds_no_bend Finset.univ gains output_bias
      (fun unit input =>
        APPLY_LEAKY_RELU leak (weights unit * input + biases unit))
      kinks fun unit _ => unit_has_bends unit
  have layer_is_continuous : Continuous
      (GET_LEAKY_LAYER leak gains weights biases output_bias) := by
    rw [layer_is]
    refine (continuous_finsetSum _ fun unit _ => continuous_const.mul ?_).add
      continuous_const
    unfold APPLY_LEAKY_RELU
    fun_prop
  have count := a_line_makes_at_most_one_more_squiggle_than_it_has_bends
    layer_is_continuous layer_has_bends makes_squiggles
  have few_kinks : kinks.card ≤ unit_count :=
    Finset.card_image_le.trans (by simp)
  exact le_trans count (Nat.add_le_add_right few_kinks 1)

end SquigglyLine
