/-
# A network with a slope budget: a model whose promises hold for every weight

A trained network is hard to reason about because its weights are data. This
file goes the other way round. It fixes a way of building a network such that
a list of promises holds for *every* setting of the weights, and proves each
promise. Training then only chooses among networks that keep them.

The standard names: a Lipschitz network, an invertible residual network, the
certified radius of Lipschitz-margin training.

## The model

    lifted   = input                      (padded with zeros to the width)
    for each of `layer_count` blocks:
        lifted = lifted + scale * second((first(lifted) + bias).abs())
    scores   = readout(lifted)

* `first` and `second` are weight matrices whose largest singular value
  (operator norm, spectral norm) is at most one. They need not be square:
  `first` goes from the stream to a hidden width and `second` comes back. `bias` is any vector: it
  moves the place of the fold and changes no slope.
* `.abs()` is the fold of the chapter Folds: the tent, the low-poly squiggle.
* `scale = budget / layer_count`: the stack spends a fixed budget of slope.
* `readout` is one linear layer.

## The promises, in plain English

1. **The fold is no steeper than one** (`the_fold_is_no_steeper_than_one`).
   `||a| - |b|| ≤ |a - b|` in every coordinate, so the fold never moves two
   points apart.

2. **A branch has the slope of its scale**
   (`a_fold_branch_with_unit_weights_has_the_slope_of_its_scale`). Two
   matrices of norm at most one and a fold in between do not stretch, and
   the scale multiplies what is left.

   Three more pieces can go into a block without spending slope. **Two
   folds make a gate** (`two_folds_make_a_gate`): for numbers that are not
   negative, `|a + b| - |a - b|` is twice the smaller, so one channel (a
   query) can limit how much of another (a value) passes; this stands in for
   the product of a query and a key in attention. **Sorting a pair keeps its
   length** (`sorting_a_pair_keeps_its_length`). **The nearest point of a
   convex set moves no more than the point does**
   (`the_nearest_point_of_a_convex_set_moves_no_more_than_the_point`): the
   nearest point of a ball is a norm with a floor, and the nearest point of
   the simplex of weights is sparsemax, a normalisation over the positions
   of a window in which the positions compete, as under a softmax.

3. **The certificate**
   (`a_stack_with_a_slope_budget_keeps_its_answer_within_margin_over_slope`).
   Call the *gap* the score of the winning class minus the score of another
   class. The stack is at most `e ^ budget` steep (the page Real
   architectures), so the gap is at most `readout slope × e ^ budget` steep.
   A nudge of the input by a distance `d` can lower the gap by at most that
   slope times `d`. While this is less than the gap, the winner still wins.
   So the answer cannot change within the radius
   `gap / (readout slope × e ^ budget)`. This is the picture of the book: the
   vertical distance (the gap) over the slope is a lower limit on the
   horizontal distance to the boundary.

4. **Rounding** (`a_stack_with_rounded_branches_stays_within_depth_times_the_rounding_error`
   and `..._with_a_slope_budget_...`). Lean reasons about real numbers and a
   computer rounds. If every branch as computed is within `rounding_error` of
   the ideal branch, then after each block the two streams are apart by at
   most `(1 + slope)` times what they were, plus one more `rounding_error`.
   After `layer_count` blocks that is at most
   `layer_count × e ^ budget × rounding_error`. Subtract it from the gap and
   the certificate holds for the computed network too.

5. **A block can be run backwards**
   (`the_input_of_a_residual_layer_is_found_by_repeated_subtraction`). To
   solve `input + branch(input) = output`, start anywhere and repeat
   `guess = output - branch(guess)`. The branch is a squeeze by its slope,
   so every round multiplies the error by that slope (the fixed point theorem
   of Banach). Every output has exactly one input, and the loop finds it.

6. **The gradient neither explodes nor vanishes**
   (`the_gradient_through_a_stack_with_a_slope_budget_neither_explodes_nor_vanishes`).
   Backpropagation multiplies the gradient by one matrix per block, the
   identity plus a matrix of norm at most `budget / layer_count`. That is
   the same stack with linear branches, so promises 3 and the kept share
   apply: the gradient that arrives is between `1 - budget` and `e ^ budget`
   times the gradient that was sent.

7. **Log-probabilities**
   (`a_nudge_of_the_scores_moves_every_log_probability_by_at_most_twice_the_nudge`,
   `changing_the_input_moves_every_log_probability_by_at_most_twice_slope_times_distance`).
   For a language model the scores go through a softmax. If every score
   moves by at most `nudge`, the sum of the exponentials is multiplied by at
   most `e ^ nudge`, so its logarithm moves by at most `nudge`; the
   log-probability is a score minus that logarithm, so it moves by at most
   twice the nudge.
   Sharper: a shift common to all scores changes no probability, so the
   log-probability moves by at most the spread of the nudges, the highest
   minus the lowest
   (`a_log_probability_moves_by_at_most_the_spread_of_the_nudges`).

8. **Why plain gradient descent is slow on a scaled branch**
   (`a_step_of_plain_gradient_descent_moves_a_scaled_branch_by_the_square_of_its_scale`,
   `the_first_adam_step_moves_a_scaled_branch_by_its_scale`). The scale
   enters twice under plain gradient descent, once in the gradient and once
   in the effect of the weight, and once under Adam, whose first step has
   the size of the learning rate whatever the gradient.
-/
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.Minimal
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Topology.MetricSpace.Contracting
import «reading-the-proofs».«reading-a-proof».Style
import «fundamentals-skips-and-normalisation».«skips-and-normalisation».Residual
import «connection-to-the-shape-of-a-network».«real-architectures».RealArchitectures

namespace SquigglyLine

open NNReal

/-! ## 1. The block: two weight matrices and a fold -/

/-- The fold: the size of every coordinate. It is the tent of the chapter
Folds. Python: `point.abs()`. -/
noncomputable def FOLD {width : ℕ}
    (point : EuclideanSpace ℝ (Fin width)) : EuclideanSpace ℝ (Fin width) :=
  WithLp.toLp 2 (fun coordinate => |point coordinate|)

/-- **The fold is no steeper than one.** Folding two points never moves them
apart: in every coordinate `||a| - |b|| ≤ |a - b|`.
Python: `(a.abs() - b.abs()).norm() <= (a - b).norm()`. -/
theorem the_fold_is_no_steeper_than_one {width : ℕ} :
    LipschitzWith 1 (FOLD (width := width)) := by
  refine LipschitzWith.of_dist_le_mul fun point other_point => ?_
  rw [NNReal.coe_one, one_mul, EuclideanSpace.dist_eq, EuclideanSpace.dist_eq]
  refine Real.sqrt_le_sqrt (Finset.sum_le_sum fun coordinate _ => ?_)
  refine pow_le_pow_left₀ dist_nonneg ?_ 2
  show dist |point coordinate| |other_point coordinate|
    ≤ dist (point coordinate) (other_point coordinate)
  rw [Real.dist_eq, Real.dist_eq]
  exact abs_abs_sub_abs_le_abs_sub _ _

/-- One branch of the model: a weight matrix and a bias, the fold, a second
weight matrix, and a scale.
Python: `scale * second((first(point) + bias).abs())`. -/
noncomputable def FOLD_BRANCH {width hidden_width : ℕ}
    (scale : ℝ≥0)
    (first : EuclideanSpace ℝ (Fin width) →L[ℝ] EuclideanSpace ℝ (Fin hidden_width))
    (second : EuclideanSpace ℝ (Fin hidden_width) →L[ℝ] EuclideanSpace ℝ (Fin width))
    (bias : EuclideanSpace ℝ (Fin hidden_width))
    (point : EuclideanSpace ℝ (Fin width)) : EuclideanSpace ℝ (Fin width) :=
  (scale : ℝ) • second (FOLD (first point + bias))

/-- **A branch has the slope of its scale.** If both weight matrices have a
largest singular value (operator norm) of at most one, the branch is at most
`scale` steep, whatever else the weights and the bias are. -/
theorem a_fold_branch_with_unit_weights_has_the_slope_of_its_scale
    {width hidden_width : ℕ}
    (scale : ℝ≥0)
    {first : EuclideanSpace ℝ (Fin width) →L[ℝ] EuclideanSpace ℝ (Fin hidden_width)}
    {second : EuclideanSpace ℝ (Fin hidden_width) →L[ℝ] EuclideanSpace ℝ (Fin width)}
    (first_does_not_stretch : ‖first‖ ≤ 1)
    (second_does_not_stretch : ‖second‖ ≤ 1)
    (bias : EuclideanSpace ℝ (Fin hidden_width)) :
    LipschitzWith scale (FOLD_BRANCH scale first second bias) := by
  refine LipschitzWith.of_dist_le_mul fun point other_point => ?_
  have first_step :
      dist (first point + bias) (first other_point + bias) ≤ dist point other_point := by
    have by_its_norm := first.lipschitzWith.dist_le_mul point other_point
    rw [coe_nnnorm] at by_its_norm
    rw [dist_add_right]
    exact by_its_norm.trans (mul_le_of_le_one_left dist_nonneg first_does_not_stretch)
  have fold_step :
      dist (FOLD (first point + bias)) (FOLD (first other_point + bias))
        ≤ dist (first point + bias) (first other_point + bias) := by
    have by_the_fold :=
      the_fold_is_no_steeper_than_one.dist_le_mul (first point + bias) (first other_point + bias)
    rwa [NNReal.coe_one, one_mul] at by_the_fold
  have second_step :
      dist (second (FOLD (first point + bias))) (second (FOLD (first other_point + bias)))
        ≤ dist (FOLD (first point + bias)) (FOLD (first other_point + bias)) := by
    have by_its_norm :=
      second.lipschitzWith.dist_le_mul (FOLD (first point + bias))
        (FOLD (first other_point + bias))
    rw [coe_nnnorm] at by_its_norm
    exact by_its_norm.trans (mul_le_of_le_one_left dist_nonneg second_does_not_stretch)
  show dist ((scale : ℝ) • second (FOLD (first point + bias)))
      ((scale : ℝ) • second (FOLD (first other_point + bias)))
    ≤ scale * dist point other_point
  rw [dist_smul₀, Real.norm_of_nonneg scale.coe_nonneg]
  exact mul_le_mul_of_nonneg_left
    (second_step.trans (fold_step.trans first_step)) scale.coe_nonneg

/-- **Two folds make a gate.** For two numbers that are not negative,
`|a + b| - |a - b|` is twice the smaller one. So a block can let one channel
(a value) pass only as far as another channel (a query) allows: the fold of
their sum minus the fold of their difference. This is the slope-limited
stand-in for the product of a query and a key in attention.
Standard names: MaxMin, GroupSort.
Python: `(a + b).abs() - (a - b).abs() == 2 * torch.minimum(a, b)`. -/
theorem two_folds_make_a_gate
    (query value : ℝ)
    (query_nonneg : 0 ≤ query)
    (value_nonneg : 0 ≤ value) :
    |query + value| - |query - value| = 2 * min query value := by
  rcases le_total query value with query_is_smaller | value_is_smaller
  · rw [abs_of_nonneg (by linarith), abs_of_nonpos (by linarith), min_eq_left query_is_smaller]
    ring
  · rw [abs_of_nonneg (by linarith), abs_of_nonneg (by linarith), min_eq_right value_is_smaller]
    ring

/-- **The gate is no steeper than a fold.** The larger of two numbers is half
their sum plus half the fold of their difference, and the smaller is half the
sum minus it. Sorting a pair this way keeps its length: the squares of the
larger and the smaller add up to the squares of the pair. So a block that
sorts pairs of channels spends none of the slope budget. -/
theorem sorting_a_pair_keeps_its_length
    (first second : ℝ) :
    let larger  := (first + second) / 2 + |first - second| / 2
    let smaller := (first + second) / 2 - |first - second| / 2
    larger = max first second ∧ smaller = min first second
      ∧ larger ^ 2 + smaller ^ 2 = first ^ 2 + second ^ 2 := by
  intro larger smaller
  show (first + second) / 2 + |first - second| / 2 = max first second
    ∧ (first + second) / 2 - |first - second| / 2 = min first second
    ∧ ((first + second) / 2 + |first - second| / 2) ^ 2
        + ((first + second) / 2 - |first - second| / 2) ^ 2 = first ^ 2 + second ^ 2
  rcases le_total first second with first_is_smaller | second_is_smaller
  · rw [abs_of_nonpos (by linarith), max_eq_right first_is_smaller,
      min_eq_left first_is_smaller]
    refine ⟨by ring, by ring, by ring⟩
  · rw [abs_of_nonneg (by linarith), max_eq_left second_is_smaller,
      min_eq_right second_is_smaller]
    refine ⟨by ring, by ring, by ring⟩

/-- **The nearest point of a convex set moves no more than the point does.**
Send every point to the nearest point of a convex set. Two points never end
up further apart than they started. Two uses: the nearest point of a ball is
a norm with a floor (clipping the size), and the nearest point of the simplex
of weights that sum to one is sparsemax, a normalisation in which the
positions compete, as under a softmax.
In plain English: the line from a point to its nearest point makes no sharp
angle with any line inside the set. Write that for both points and add.
Standard name: the projection onto a convex set is non-expansive. -/
theorem the_nearest_point_of_a_convex_set_moves_no_more_than_the_point
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    {allowed : Set Space}
    (allowed_is_convex : Convex ℝ allowed)
    {point other_point nearest other_nearest : Space}
    (nearest_is_allowed : nearest ∈ allowed)
    (other_nearest_is_allowed : other_nearest ∈ allowed)
    (nearest_is_nearest :
      ‖point - nearest‖ = ⨅ candidate : allowed, ‖point - candidate‖)
    (other_nearest_is_nearest :
      ‖other_point - other_nearest‖ = ⨅ candidate : allowed, ‖other_point - candidate‖) :
    dist nearest other_nearest ≤ dist point other_point := by
  have no_sharp_angle :=
    (norm_eq_iInf_iff_real_inner_le_zero allowed_is_convex nearest_is_allowed).mp
      nearest_is_nearest other_nearest other_nearest_is_allowed
  have other_no_sharp_angle :=
    (norm_eq_iInf_iff_real_inner_le_zero allowed_is_convex other_nearest_is_allowed).mp
      other_nearest_is_nearest nearest nearest_is_allowed
  have moved_square_is_at_most_the_overlap :
      inner ℝ (nearest - other_nearest) (nearest - other_nearest)
        ≤ inner ℝ (point - other_point) (nearest - other_nearest) := by
    have split :
        inner ℝ (point - other_point) (nearest - other_nearest)
            - inner ℝ (nearest - other_nearest) (nearest - other_nearest)
          = -(inner ℝ (point - nearest) (other_nearest - nearest))
            - inner ℝ (other_point - other_nearest) (nearest - other_nearest) := by
      simp only [inner_sub_left, inner_sub_right]
      ring
    linarith
  have overlap_is_at_most_the_sizes :=
    real_inner_le_norm (point - other_point) (nearest - other_nearest)
  rw [real_inner_self_eq_norm_sq] at moved_square_is_at_most_the_overlap
  rw [dist_eq_norm, dist_eq_norm]
  by_contra moved_further
  rw [not_le] at moved_further
  have moved_pos : 0 < ‖nearest - other_nearest‖ :=
    lt_of_le_of_lt (norm_nonneg _) moved_further
  have overlap_is_below_the_moved_square :
      ‖point - other_point‖ * ‖nearest - other_nearest‖
        < ‖nearest - other_nearest‖ * ‖nearest - other_nearest‖ :=
    mul_lt_mul_of_pos_right moved_further moved_pos
  rw [sq] at moved_square_is_at_most_the_overlap
  linarith

/-! ## 2. The certificate -/

/-- **A nudge within the certified radius does not change the winner.** Let
`gap` be the score of the winning class minus the score of another class, as
a function of the input. If the gap is at most `gap_slope` steep, and the
nudge times that slope is less than the gap, the gap stays positive. -/
theorem a_nudge_within_the_certified_radius_does_not_change_the_winner
    {Space : Type*} [PseudoMetricSpace Space]
    {gap : Space → ℝ}
    {gap_slope : ℝ≥0}
    (gap_is_no_steeper : LipschitzWith gap_slope gap)
    (input nudged_input : Space)
    (nudge_is_within_the_radius : gap_slope * dist input nudged_input < gap input) :
    0 < gap nudged_input := by
  have gap_moves_little := gap_is_no_steeper.dist_le_mul input nudged_input
  rw [Real.dist_eq] at gap_moves_little
  have := (abs_le.mp gap_moves_little).2
  linarith

/-- **The certificate of the model.** Take a residual stack with a slope
budget and any readout. Let the margin be the score of the winner minus the
score of another class at an input. No input closer than
`margin / (readout slope × e ^ budget)` gives the other class the higher
score, whatever the weights are.
Standard name: the certified radius of a Lipschitz network. -/
theorem a_stack_with_a_slope_budget_keeps_its_answer_within_margin_over_slope
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {Class : Type*}
    (readout : Space → Class → ℝ)
    (winner other : Class)
    {readout_gap_slope : ℝ≥0}
    (readout_gap_is_no_steeper :
      LipschitzWith readout_gap_slope
        (fun features => readout features winner - readout features other))
    (input nudged_input : Space) :
    let stack  := RUN_RESIDUAL_LAYERS branches layer_count
    let margin := readout (stack input) winner - readout (stack input) other
    let slope  := readout_gap_slope * Real.exp budget
    slope * dist input nudged_input < margin →
      readout (stack nudged_input) other < readout (stack nudged_input) winner := by
  intro stack margin slope nudge_is_within_the_radius
  have stack_is_no_steeper :
      LipschitzWith (Real.toNNReal (Real.exp budget))
        (RUN_RESIDUAL_LAYERS branches layer_count) :=
    a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget
      layer_count layer_count_pos each_branch_has_its_share
  have gap_is_no_steeper :
      LipschitzWith (readout_gap_slope * Real.toNNReal (Real.exp budget))
        ((fun features => readout features winner - readout features other)
          ∘ RUN_RESIDUAL_LAYERS branches layer_count) :=
    readout_gap_is_no_steeper.comp stack_is_no_steeper
  have gap_stays_positive :=
    a_nudge_within_the_certified_radius_does_not_change_the_winner
      gap_is_no_steeper input nudged_input
      (by
        rw [NNReal.coe_mul, Real.coe_toNNReal _ (Real.exp_pos _).le]
        exact nudge_is_within_the_radius)
  have : 0 < readout (stack nudged_input) winner - readout (stack nudged_input) other :=
    gap_stays_positive
  linarith

/-! ## 3. Rounding: the computed network against the ideal one -/

/-- **A stack with rounded branches.** If every branch as computed is within
`rounding_error` of the ideal branch at every point, the two stacks are
apart by at most `layer_count × (1 + slope) ^ layer_count × rounding_error`.
In plain English: one block multiplies the gap between the two streams by at
most `1 + slope` and adds one more rounding error. -/
theorem a_stack_with_rounded_branches_stays_within_depth_times_the_rounding_error
    {Space : Type*} [NormedAddCommGroup Space]
    {branches rounded_branches : ℕ → Space → Space}
    {slope_limit : ℝ≥0}
    (slopes_are_bounded :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    {rounding_error : ℝ}
    (each_branch_is_rounded_by_at_most :
      ∀ layer_index point,
        dist (branches layer_index point) (rounded_branches layer_index point)
          ≤ rounding_error)
    (layer_count : ℕ)
    (input : Space) :
    dist (RUN_RESIDUAL_LAYERS branches layer_count input)
        (RUN_RESIDUAL_LAYERS rounded_branches layer_count input)
      ≤ layer_count * (1 + (slope_limit : ℝ)) ^ layer_count * rounding_error := by
  have rounding_error_nonneg : 0 ≤ rounding_error :=
    dist_nonneg.trans (each_branch_is_rounded_by_at_most 0 input)
  have growth_ge_one : ∀ count : ℕ, 1 ≤ (1 + (slope_limit : ℝ)) ^ count := fun count =>
    one_le_pow₀ (by linarith [slope_limit.coe_nonneg])
  induction layer_count with
  | zero => simp [RUN_RESIDUAL_LAYERS]
  | succ layer_count earlier_layers =>
    set ideal := RUN_RESIDUAL_LAYERS branches layer_count input with ideal_def
    set computed := RUN_RESIDUAL_LAYERS rounded_branches layer_count input with computed_def
    have one_block :
        dist (ideal + branches layer_count ideal)
            (computed + rounded_branches layer_count computed)
          ≤ (1 + (slope_limit : ℝ)) * dist ideal computed + rounding_error := by
      have streams := dist_add_add_le ideal (branches layer_count ideal)
        computed (rounded_branches layer_count computed)
      have through_the_ideal_branch :=
        dist_triangle (branches layer_count ideal) (branches layer_count computed)
          (rounded_branches layer_count computed)
      have ideal_branch := (slopes_are_bounded layer_count).dist_le_mul ideal computed
      have rounded := each_branch_is_rounded_by_at_most layer_count computed
      linarith
    show dist (ideal + branches layer_count ideal)
        (computed + rounded_branches layer_count computed) ≤ _
    have growth_pos : 0 ≤ 1 + (slope_limit : ℝ) := by linarith [slope_limit.coe_nonneg]
    have carried :
        (1 + (slope_limit : ℝ)) * dist ideal computed
          ≤ (1 + (slope_limit : ℝ))
            * (layer_count * (1 + (slope_limit : ℝ)) ^ layer_count * rounding_error) :=
      mul_le_mul_of_nonneg_left earlier_layers growth_pos
    have one_more :
        rounding_error ≤ (1 + (slope_limit : ℝ)) ^ (layer_count + 1) * rounding_error :=
      le_mul_of_one_le_left rounding_error_nonneg (growth_ge_one _)
    calc dist (ideal + branches layer_count ideal)
          (computed + rounded_branches layer_count computed)
        ≤ (1 + (slope_limit : ℝ)) * dist ideal computed + rounding_error := one_block
      _ ≤ (1 + (slope_limit : ℝ))
            * (layer_count * (1 + (slope_limit : ℝ)) ^ layer_count * rounding_error)
          + (1 + (slope_limit : ℝ)) ^ (layer_count + 1) * rounding_error := by linarith
      _ = ((layer_count + 1 : ℕ) : ℝ) * (1 + (slope_limit : ℝ)) ^ (layer_count + 1)
            * rounding_error := by
          push_cast
          ring

/-- **Rounding under a slope budget.** With branches of slope
`budget / layer_count`, the computed stack is within
`layer_count × e ^ budget × rounding_error` of the ideal one: the error grows
with the depth and not with a power of it. -/
theorem a_stack_with_a_slope_budget_and_rounded_branches_stays_within_depth_times_e_to_the_budget_times_the_rounding_error
    {Space : Type*} [NormedAddCommGroup Space]
    {branches rounded_branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {rounding_error : ℝ}
    (each_branch_is_rounded_by_at_most :
      ∀ layer_index point,
        dist (branches layer_index point) (rounded_branches layer_index point)
          ≤ rounding_error)
    (input : Space) :
    dist (RUN_RESIDUAL_LAYERS branches layer_count input)
        (RUN_RESIDUAL_LAYERS rounded_branches layer_count input)
      ≤ layer_count * Real.exp budget * rounding_error := by
  have rounding_error_nonneg : 0 ≤ rounding_error :=
    dist_nonneg.trans (each_branch_is_rounded_by_at_most 0 input)
  have general :=
    a_stack_with_rounded_branches_stays_within_depth_times_the_rounding_error
      each_branch_has_its_share each_branch_is_rounded_by_at_most layer_count input
  have count_pos : (0 : ℝ) < layer_count := by exact_mod_cast layer_count_pos
  have share_nonneg : 0 ≤ (budget : ℝ) / layer_count :=
    div_nonneg budget.coe_nonneg count_pos.le
  have compound_growth_is_below_e_to_the_budget :
      (1 + (budget : ℝ) / layer_count) ^ layer_count ≤ Real.exp budget := by
    have one_layer :
        1 + (budget : ℝ) / layer_count ≤ Real.exp ((budget : ℝ) / layer_count) := by
      have exp_is_above_its_tangent := Real.add_one_le_exp ((budget : ℝ) / layer_count)
      linarith
    calc (1 + (budget : ℝ) / layer_count) ^ layer_count
        ≤ Real.exp ((budget : ℝ) / layer_count) ^ layer_count :=
          pow_le_pow_left₀ (by linarith) one_layer layer_count
      _ = Real.exp budget := by
          rw [← Real.exp_nat_mul]
          congr 1
          field_simp
  push_cast at general
  calc dist (RUN_RESIDUAL_LAYERS branches layer_count input)
        (RUN_RESIDUAL_LAYERS rounded_branches layer_count input)
      ≤ layer_count * (1 + (budget : ℝ) / layer_count) ^ layer_count * rounding_error :=
        general
    _ ≤ layer_count * Real.exp budget * rounding_error :=
        mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left compound_growth_is_below_e_to_the_budget count_pos.le)
          rounding_error_nonneg

/-! ## 4. A block can be run backwards -/

/-- **The input of a residual layer is found by repeated subtraction.** If the
branch has a slope below one, every output has an input, and the loop
`guess = output - branch(guess)` reaches it from any first guess, with an
error that shrinks by the slope at every round.
Standard names: the fixed point theorem of Banach; an invertible residual
network. That the input is the only one is
`a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance`.
Python: `for _ in range(steps): guess = output - branch(guess)`. -/
theorem the_input_of_a_residual_layer_is_found_by_repeated_subtraction
    {Space : Type*} [NormedAddCommGroup Space] [CompleteSpace Space]
    {branch : Space → Space}
    {slope_limit : ℝ≥0}
    (slope_is_below_one : slope_limit < 1)
    (branch_is_no_steeper : LipschitzWith slope_limit branch)
    (output : Space) :
    ∃ input, input + branch input = output ∧
      ∀ (first_guess : Space) (round_count : ℕ),
        dist ((fun guess => output - branch guess)^[round_count] first_guess) input
          ≤ dist first_guess (output - branch first_guess)
            * (slope_limit : ℝ) ^ round_count / (1 - slope_limit) := by
  have one_round_is_a_squeeze :
      ContractingWith slope_limit (fun guess => output - branch guess) :=
    ⟨slope_is_below_one, LipschitzWith.of_dist_le_mul fun guess other_guess => by
      rw [dist_sub_left]
      exact branch_is_no_steeper.dist_le_mul guess other_guess⟩
  refine ⟨ContractingWith.fixedPoint _ one_round_is_a_squeeze, ?_, ?_⟩
  · have the_loop_rests_there :
        output - branch (ContractingWith.fixedPoint _ one_round_is_a_squeeze)
          = ContractingWith.fixedPoint _ one_round_is_a_squeeze :=
      one_round_is_a_squeeze.fixedPoint_isFixedPt
    exact (sub_eq_iff_eq_add.mp the_loop_rests_there).symm
  · intro first_guess round_count
    exact one_round_is_a_squeeze.apriori_dist_iterate_fixedPoint_le first_guess round_count

/-! ## 5. The gradient through the stack -/

/-- A stack whose branches are linear sends zero to zero. -/
theorem a_stack_of_linear_branches_sends_zero_to_zero
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    (branch_matrices : ℕ → Space →L[ℝ] Space)
    (layer_count : ℕ) :
    RUN_RESIDUAL_LAYERS (fun layer_index => ⇑(branch_matrices layer_index)) layer_count 0
      = 0 := by
  induction layer_count with
  | zero => rfl
  | succ layer_count earlier_layers =>
    show RUN_RESIDUAL_LAYERS (fun layer_index => ⇑(branch_matrices layer_index)) layer_count 0
        + branch_matrices layer_count
          (RUN_RESIDUAL_LAYERS (fun layer_index => ⇑(branch_matrices layer_index))
            layer_count 0) = 0
    rw [earlier_layers, map_zero, add_zero]

/-- **The gradient neither explodes nor vanishes.** Backpropagation multiplies
the gradient by one matrix per block: the identity plus `branch_matrices`,
the matrix of slopes (Jacobian) of the branch, transposed. If each has a norm
of at most `budget / layer_count` and the budget is at most one, the gradient
that arrives is between `1 - budget` and `e ^ budget` times the gradient that
was sent, whatever the depth. -/
theorem the_gradient_through_a_stack_with_a_slope_budget_neither_explodes_nor_vanishes
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    {branch_matrices : ℕ → Space →L[ℝ] Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (budget_le_one : budget ≤ 1)
    (each_matrix_has_its_share :
      ∀ layer_index, ‖branch_matrices layer_index‖ ≤ budget / layer_count)
    (gradient : Space) :
    let arrived :=
      RUN_RESIDUAL_LAYERS (fun layer_index => ⇑(branch_matrices layer_index))
        layer_count gradient
    (1 - (budget : ℝ)) * ‖gradient‖ ≤ ‖arrived‖
      ∧ ‖arrived‖ ≤ Real.exp budget * ‖gradient‖ := by
  intro arrived
  have each_branch_has_its_share :
      ∀ layer_index,
        LipschitzWith (budget / layer_count) (⇑(branch_matrices layer_index)) := by
    intro layer_index
    refine (branch_matrices layer_index).lipschitzWith.weaken ?_
    rw [← NNReal.coe_le_coe]
    push_cast
    exact each_matrix_has_its_share layer_index
  have zero_stays :=
    a_stack_of_linear_branches_sends_zero_to_zero branch_matrices layer_count
  constructor
  · have kept :=
      a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance
        layer_count layer_count_pos budget_le_one each_branch_has_its_share gradient 0
    rw [zero_stays, dist_zero_right, dist_zero_right] at kept
    exact kept
  · have no_steeper :=
      (a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget
        layer_count layer_count_pos each_branch_has_its_share).dist_le_mul gradient 0
    rw [zero_stays, dist_zero_right, dist_zero_right,
      Real.coe_toNNReal _ (Real.exp_pos _).le] at no_steeper
    exact no_steeper

/-! ## 6. Log-probabilities: the model as a language model -/

/-- The log-probability the softmax gives to a class.
Python: `torch.log_softmax(scores, dim=-1)[chosen]`. -/
noncomputable def GET_LOG_PROBABILITY {Class : Type*} [Fintype Class]
    (scores : Class → ℝ) (chosen : Class) : ℝ :=
  scores chosen - Real.log (∑ other, Real.exp (scores other))

/-- If no score rises by more than `nudge`, the logarithm of the summed
exponentials rises by at most `nudge`: the sum is multiplied by at most
`e ^ nudge`. Python: `torch.logsumexp(scores, dim=-1)`. -/
theorem the_log_of_the_summed_exponentials_rises_by_at_most_the_nudge
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (scores nudged_scores : Class → ℝ)
    (nudge : ℝ)
    (no_score_rises_more : ∀ label, nudged_scores label ≤ scores label + nudge) :
    Real.log (∑ label, Real.exp (nudged_scores label))
      ≤ Real.log (∑ label, Real.exp (scores label)) + nudge := by
  have nudged_sum_pos : 0 < ∑ label, Real.exp (nudged_scores label) :=
    Finset.sum_pos (fun label _ => Real.exp_pos _) Finset.univ_nonempty
  have sum_pos : 0 < ∑ label, Real.exp (scores label) :=
    Finset.sum_pos (fun label _ => Real.exp_pos _) Finset.univ_nonempty
  have the_sum_is_multiplied_by_at_most :
      ∑ label, Real.exp (nudged_scores label)
        ≤ Real.exp nudge * ∑ label, Real.exp (scores label) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun label _ => ?_
    rw [← Real.exp_add, add_comm]
    exact Real.exp_le_exp.mpr (no_score_rises_more label)
  calc Real.log (∑ label, Real.exp (nudged_scores label))
      ≤ Real.log (Real.exp nudge * ∑ label, Real.exp (scores label)) :=
        Real.log_le_log nudged_sum_pos the_sum_is_multiplied_by_at_most
    _ = Real.log (∑ label, Real.exp (scores label)) + nudge := by
        rw [Real.log_mul (Real.exp_pos _).ne' sum_pos.ne', Real.log_exp, add_comm]

/-- **A nudge of the scores moves every log-probability by at most twice the
nudge.** The score of the class moves by at most `nudge`, and so does the
logarithm of the summed exponentials. -/
theorem a_nudge_of_the_scores_moves_every_log_probability_by_at_most_twice_the_nudge
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (scores nudged_scores : Class → ℝ)
    (nudge : ℝ)
    (every_score_moves_by_at_most :
      ∀ label, |nudged_scores label - scores label| ≤ nudge)
    (chosen : Class) :
    |GET_LOG_PROBABILITY nudged_scores chosen - GET_LOG_PROBABILITY scores chosen|
      ≤ 2 * nudge := by
  have rises :=
    the_log_of_the_summed_exponentials_rises_by_at_most_the_nudge scores nudged_scores nudge
      (fun label => by linarith [(abs_le.mp (every_score_moves_by_at_most label)).2])
  have falls :=
    the_log_of_the_summed_exponentials_rises_by_at_most_the_nudge nudged_scores scores nudge
      (fun label => by linarith [(abs_le.mp (every_score_moves_by_at_most label)).1])
  have chosen_score := abs_le.mp (every_score_moves_by_at_most chosen)
  unfold GET_LOG_PROBABILITY
  rw [abs_le]
  constructor <;> linarith [chosen_score.1, chosen_score.2]

/-- **A log-probability moves by at most the spread of the nudges.** If every
score moves by an amount between `lowest_nudge` and `highest_nudge`, every
log-probability moves by at most `highest_nudge - lowest_nudge`. A shift that
is common to all scores changes no probability, so only the spread counts.
This is the sharper form of the theorem above (take `-nudge` and `nudge`). -/
theorem a_log_probability_moves_by_at_most_the_spread_of_the_nudges
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (scores nudged_scores : Class → ℝ)
    (lowest_nudge highest_nudge : ℝ)
    (every_nudge_is_at_least :
      ∀ label, lowest_nudge ≤ nudged_scores label - scores label)
    (every_nudge_is_at_most :
      ∀ label, nudged_scores label - scores label ≤ highest_nudge)
    (chosen : Class) :
    |GET_LOG_PROBABILITY nudged_scores chosen - GET_LOG_PROBABILITY scores chosen|
      ≤ highest_nudge - lowest_nudge := by
  have rises :=
    the_log_of_the_summed_exponentials_rises_by_at_most_the_nudge scores nudged_scores
      highest_nudge (fun label => by linarith [every_nudge_is_at_most label])
  have falls :=
    the_log_of_the_summed_exponentials_rises_by_at_most_the_nudge nudged_scores scores
      (-lowest_nudge) (fun label => by linarith [every_nudge_is_at_least label])
  have chosen_low := every_nudge_is_at_least chosen
  have chosen_high := every_nudge_is_at_most chosen
  unfold GET_LOG_PROBABILITY
  rw [abs_le]
  constructor <;> linarith

/-- **Changing the input moves every log-probability by at most twice the
slope times the distance.** For a model whose every score is at most
`score_slope` steep in the input, two inputs at a distance `d` give
log-probabilities that differ by at most `2 × score_slope × d`. For a
language model: swapping one token of the context for another moves the
log-probability of every next token by at most twice the slope times the
distance between the two contexts. -/
theorem changing_the_input_moves_every_log_probability_by_at_most_twice_slope_times_distance
    {Space : Type*} [PseudoMetricSpace Space]
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (scores : Space → Class → ℝ)
    {score_slope : ℝ≥0}
    (each_score_is_no_steeper :
      ∀ label, LipschitzWith score_slope (fun input => scores input label))
    (input other_input : Space)
    (chosen : Class) :
    |GET_LOG_PROBABILITY (scores other_input) chosen
        - GET_LOG_PROBABILITY (scores input) chosen|
      ≤ 2 * (score_slope * dist input other_input) := by
  refine a_nudge_of_the_scores_moves_every_log_probability_by_at_most_twice_the_nudge
    (scores input) (scores other_input) (score_slope * dist input other_input)
    (fun label => ?_) chosen
  have by_the_slope := (each_score_is_no_steeper label).dist_le_mul other_input input
  rw [Real.dist_eq, dist_comm other_input input] at by_the_slope
  exact by_the_slope

/-! ## 7. The links to a convolution, a readout and a window of positions -/

/-- **A sum of taps is no steeper than the sum of their slopes.** A
convolution is a sum over its taps; each tap is a shift, which does not
stretch, after a linear map. So the slope of a convolution is at most the sum
of the largest singular values of its taps.
Python: `sum(torch.linalg.matrix_norm(kernel[:, :, tap], ord=2) for tap in range(k))`. -/
theorem a_sum_of_taps_is_no_steeper_than_the_sum_of_their_slopes
    {Space Output : Type*} [PseudoMetricSpace Space] [SeminormedAddCommGroup Output]
    {tap_count : ℕ}
    (taps : Fin tap_count → Space → Output)
    (tap_slopes : Fin tap_count → ℝ≥0)
    (each_tap_is_no_steeper : ∀ tap, LipschitzWith (tap_slopes tap) (taps tap)) :
    LipschitzWith (∑ tap, tap_slopes tap) (fun sequence => ∑ tap, taps tap sequence) := by
  refine LipschitzWith.of_dist_le_mul fun sequence other_sequence => ?_
  calc dist (∑ tap, taps tap sequence) (∑ tap, taps tap other_sequence)
      ≤ ∑ tap, dist (taps tap sequence) (taps tap other_sequence) :=
        dist_sum_sum_le _ _ _
    _ ≤ ∑ tap, (tap_slopes tap : ℝ) * dist sequence other_sequence :=
        Finset.sum_le_sum fun tap _ =>
          (each_tap_is_no_steeper tap).dist_le_mul sequence other_sequence
    _ = ((∑ tap, tap_slopes tap : ℝ≥0) : ℝ) * dist sequence other_sequence := by
        rw [← Finset.sum_mul]
        push_cast
        rfl

/-- **A score is no steeper than its readout row.** The score of a class is
the inner product of its row of the readout with the features, plus an
offset. For the gap between two classes take the difference of their rows.
Python: `readout.weight[label].norm()`. -/
theorem a_score_is_no_steeper_than_its_readout_row
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (readout_row : Space)
    (offset : ℝ) :
    LipschitzWith ‖readout_row‖₊ (fun features => inner ℝ readout_row features + offset) := by
  refine LipschitzWith.of_dist_le_mul fun features other_features => ?_
  rw [Real.dist_eq, coe_nnnorm, dist_eq_norm]
  have same_offset :
      inner ℝ readout_row features + offset - (inner ℝ readout_row other_features + offset)
        = inner ℝ readout_row (features - other_features) := by
    rw [inner_sub_right]
    ring
  rw [same_offset]
  exact abs_real_inner_le_norm _ _

/-- **A weighted average of bounded values.** Take weights that are not
negative and sum to one, over the positions of a window. If every value moves
by at most `value_move` and the values have a size of at most
`value_size_limit`, the weighted average moves by at most `value_move` plus
`value_size_limit` times the total change of the weights. This is the last
step of an attention block: with the values clipped to a fixed size, the
block is only as steep as its values and its weights. -/
theorem a_weighted_average_of_bounded_values_moves_by_at_most_the_values_plus_the_weights
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    {position_count : ℕ}
    (weights other_weights : Fin position_count → ℝ)
    (values other_values : Fin position_count → Space)
    (value_size_limit value_move : ℝ)
    (weights_nonneg : ∀ position, 0 ≤ weights position)
    (weights_sum_to_one : ∑ position, weights position = 1)
    (other_values_are_bounded : ∀ position, ‖other_values position‖ ≤ value_size_limit)
    (values_move_by_at_most :
      ∀ position, ‖values position - other_values position‖ ≤ value_move) :
    ‖∑ position, weights position • values position
        - ∑ position, other_weights position • other_values position‖
      ≤ value_move
        + value_size_limit * ∑ position, |weights position - other_weights position| := by
  have split :
      ∑ position, weights position • values position
          - ∑ position, other_weights position • other_values position
        = ∑ position,
            (weights position • (values position - other_values position)
              + (weights position - other_weights position) • other_values position) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun position _ => ?_
    rw [smul_sub, sub_smul]
    abel
  rw [split]
  have each_position :
      ∀ position ∈ (Finset.univ : Finset (Fin position_count)),
        ‖weights position • (values position - other_values position)
            + (weights position - other_weights position) • other_values position‖
          ≤ weights position * value_move
            + |weights position - other_weights position| * value_size_limit := by
    intro position _
    have moved_value :
        ‖weights position • (values position - other_values position)‖
          ≤ weights position * value_move := by
      rw [norm_smul, Real.norm_of_nonneg (weights_nonneg position)]
      exact mul_le_mul_of_nonneg_left (values_move_by_at_most position)
        (weights_nonneg position)
    have moved_weight :
        ‖(weights position - other_weights position) • other_values position‖
          ≤ |weights position - other_weights position| * value_size_limit := by
      rw [norm_smul, Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_left (other_values_are_bounded position) (abs_nonneg _)
    exact (norm_add_le _ _).trans (add_le_add moved_value moved_weight)
  calc ‖∑ position,
          (weights position • (values position - other_values position)
            + (weights position - other_weights position) • other_values position)‖
      ≤ ∑ position,
          ‖weights position • (values position - other_values position)
            + (weights position - other_weights position) • other_values position‖ :=
        norm_sum_le _ _
    _ ≤ ∑ position,
          (weights position * value_move
            + |weights position - other_weights position| * value_size_limit) :=
        Finset.sum_le_sum each_position
    _ = value_move
          + value_size_limit * ∑ position, |weights position - other_weights position| := by
        rw [Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.sum_mul, weights_sum_to_one]
        ring

/-- **The first layers of a stack do not depend on the later ones.** Two
stacks whose branches agree below `layer_count` are the same up to that
depth. So a stack built one block at a time gives, in one run, the model of
every depth: adding a block never changes what the earlier blocks compute. -/
theorem the_first_layers_of_a_stack_do_not_depend_on_the_later_ones
    {Space : Type*} [NormedAddCommGroup Space]
    {branches other_branches : ℕ → Space → Space}
    (layer_count : ℕ)
    (the_branches_agree_below :
      ∀ layer_index, layer_index < layer_count →
        branches layer_index = other_branches layer_index) :
    RUN_RESIDUAL_LAYERS branches layer_count
      = RUN_RESIDUAL_LAYERS other_branches layer_count := by
  induction layer_count with
  | zero => rfl
  | succ layer_count earlier_layers =>
    show ADD_SKIP (branches layer_count) ∘ RUN_RESIDUAL_LAYERS branches layer_count
      = ADD_SKIP (other_branches layer_count) ∘ RUN_RESIDUAL_LAYERS other_branches layer_count
    rw [earlier_layers fun layer_index below =>
        the_branches_agree_below layer_index (Nat.lt_succ_of_lt below),
      the_branches_agree_below layer_count (Nat.lt_succ_self layer_count)]

/-- **Fitting two examples needs a slope of their rise over their distance.**
A model that is at most `slope_limit` steep and gives two inputs their two
labels has `slope_limit × distance of the inputs` at least the distance of
the labels. Read on the data before any training: the largest
`label distance / input distance` over the pairs of examples is the least
slope any model needs to fit them all. -/
theorem fitting_two_examples_needs_a_slope_of_their_rise_over_their_distance
    {Space Label : Type*} [PseudoMetricSpace Space] [PseudoMetricSpace Label]
    {model : Space → Label}
    {slope_limit : ℝ≥0}
    (model_is_no_steeper : LipschitzWith slope_limit model)
    {input other_input : Space} {label other_label : Label}
    (the_model_fits_the_first : model input = label)
    (the_model_fits_the_second : model other_input = other_label) :
    dist label other_label ≤ slope_limit * dist input other_input := by
  rw [← the_model_fits_the_first, ← the_model_fits_the_second]
  exact model_is_no_steeper.dist_le_mul input other_input

/-! ## 8. How fast a scaled branch learns -/

/-- **A step of plain gradient descent moves a scaled branch by the square of
its scale.** Take one weight behind a scale: `output = scale * weight *
feature`, with half the squared error as the loss. The gradient of the loss
in the weight carries the scale once, and the effect of the weight on the
output carries it again.
Python: `torch.optim.SGD`. -/
theorem a_step_of_plain_gradient_descent_moves_a_scaled_branch_by_the_square_of_its_scale
    (scale feature weight target learning_rate : ℝ) :
    let output   := fun any_weight : ℝ => scale * any_weight * feature
    let error    := output weight - target
    let gradient := scale * feature * error  -- of `(output - target) ^ 2 / 2` in the weight
    let stepped  := weight - learning_rate * gradient
    output stepped - output weight
      = -(learning_rate * scale ^ 2 * feature ^ 2 * error) := by
  intro output error gradient stepped
  show scale * (weight - learning_rate * (scale * feature * (scale * weight * feature - target)))
      * feature - scale * weight * feature
    = -(learning_rate * scale ^ 2 * feature ^ 2 * (scale * weight * feature - target))
  ring

/-- The gradient used above is the derivative of half the squared error in
the weight. -/
theorem the_gradient_of_half_the_squared_error_of_a_scaled_branch
    (scale feature weight target : ℝ) :
    HasDerivAt
      (fun any_weight : ℝ => (scale * any_weight * feature - target) ^ 2 / 2)
      (scale * feature * (scale * weight * feature - target)) weight := by
  have inner_slope :
      HasDerivAt (fun any_weight : ℝ => scale * any_weight * feature - target)
        (scale * feature) weight := by
    have := (((hasDerivAt_id weight).const_mul scale).mul_const feature).sub_const target
    simpa using this
  have := (inner_slope.pow 2).div_const 2
  convert this using 1
  ring

/-- **The first Adam step moves a scaled branch by its scale.** Adam's first
step changes the weight by the learning rate, whatever the gradient
(`first_adam_step_has_the_size_of_the_learning_rate`), so the output moves by
the learning rate times the scale times the feature: the scale enters once.
Python: `torch.optim.Adam`. -/
theorem the_first_adam_step_moves_a_scaled_branch_by_its_scale
    (scale feature weight stepped learning_rate : ℝ)
    (the_step_has_the_size_of_the_learning_rate : |stepped - weight| = |learning_rate|) :
    let output := fun any_weight : ℝ => scale * any_weight * feature
    |output stepped - output weight| = |learning_rate| * |scale| * |feature| := by
  intro output
  show |scale * stepped * feature - scale * weight * feature|
    = |learning_rate| * |scale| * |feature|
  have : scale * stepped * feature - scale * weight * feature
      = scale * (stepped - weight) * feature := by ring
  rw [this, abs_mul, abs_mul, the_step_has_the_size_of_the_learning_rate]
  ring

end SquigglyLine
