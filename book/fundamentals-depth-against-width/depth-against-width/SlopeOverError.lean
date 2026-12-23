/-
One hidden layer pays slope over error: the lower side.

`relu_network_close` says that one hidden layer can follow any function of
bounded slope, with a number of units that grows as slope over error. Here is
the other side: for every slope there is a function of that slope which no
one-hidden-layer network with fewer units can follow.

The plain proof. Take the zigzag that is `slope × (distance to the nearest even
multiple of 1/n)`. It has slope `slope`, it is 0 at the even multiples of `1/n`
and `slope / n` at the odd ones. If the error allowed is less than half of
`slope / n`, a network that follows the zigzag is below half that height at
every even point and above it at every odd one. So it crosses the level `n`
times, and by `one_unit_per_crossing_less_one` it has at least `n − 1` units.
The largest such `n` is just below `slope / (2 × error)`.

Theorem:

* `for_every_slope_some_function_needs_slope_over_twice_the_error_units`
-/
import Mathlib.Topology.MetricSpace.HausdorffDistance
import «connection-to-the-wind-tunnel».folds.DepthSeparation

namespace SquigglyLine

open NNReal Metric

/-- **For every slope there is a function that costs one hidden layer slope
over twice the error in units.** Take any number of steps `step_count` with
`2 × tolerance × step_count < slope`. There is a function of slope at most
`slope` such that every one-hidden-layer ReLU network, with or without a
constant added at the output, that stays within `tolerance` of it on `[0, 1]`
has at least `step_count − 1` units. -/
theorem for_every_slope_some_function_needs_slope_over_twice_the_error_units
    (slope : ℝ≥0)
    (tolerance : ℝ)
    (step_count : ℕ)
    (the_error_is_small : 2 * tolerance * step_count < slope) :
    ∃ target : ℝ → ℝ, LipschitzWith slope target ∧
      ∀ {Index : Type*} (units : Finset Index)
        (unit_gain unit_slope unit_bias : Index → ℝ) (offset : ℝ),
        (∀ input ∈ Set.Icc (0 : ℝ) 1,
          |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias input + offset
              - target input| ≤ tolerance) →
        step_count - 1 ≤ units.card := by
  -- The points where the zigzag touches zero, and the zigzag.
  let step_width : ℝ := 1 / step_count
  let zeros : Set ℝ := Set.range fun k : ℤ => 2 * step_width * k
  refine ⟨fun input => slope * infDist input zeros, ?_, ?_⟩
  · refine LipschitzWith.of_dist_le_mul fun first second => ?_
    rw [Real.dist_eq, ← mul_sub, abs_mul, abs_of_nonneg slope.coe_nonneg]
    refine mul_le_mul_of_nonneg_left ?_ slope.coe_nonneg
    rw [← Real.dist_eq]
    simpa using (lipschitz_infDist_pt zeros).dist_le_mul first second
  intro Index units unit_gain unit_slope unit_bias offset follows
  rcases Nat.eq_zero_or_pos step_count with no_steps | some_steps
  · simp [no_steps]
  have count_pos : (0 : ℝ) < step_count := Nat.cast_pos.mpr some_steps
  have width_pos : 0 < step_width := by positivity
  set height : ℝ := slope * step_width with height_def
  have error_is_under_half : tolerance < height / 2 := by
    have : 2 * tolerance < height := by
      rw [height_def, mul_one_div, lt_div_iff₀ count_pos]
      exact the_error_is_small
    linarith
  have zeros_are_there : zeros.Nonempty := Set.range_nonempty _
  -- The zigzag is zero at the even points and as high as `height` at the odd ones.
  have zero_at_even : ∀ i : ℕ, Even i → infDist ((i : ℝ) * step_width) zeros = 0 := by
    rintro i ⟨half, rfl⟩
    refine infDist_zero_of_mem ⟨(half : ℤ), ?_⟩
    push_cast
    ring
  have high_at_odd : ∀ i : ℕ, ¬ Even i → infDist ((i : ℝ) * step_width) zeros = step_width := by
    intro i i_is_odd
    obtain ⟨half, rfl⟩ := Nat.not_even_iff_odd.mp i_is_odd
    apply le_antisymm
    · have near : (2 * step_width * (half : ℤ)) ∈ zeros := ⟨(half : ℤ), rfl⟩
      refine (infDist_le_dist_of_mem near).trans_eq ?_
      have : ((2 * half + 1 : ℕ) : ℝ) * step_width - 2 * step_width * ((half : ℤ) : ℝ)
          = step_width := by
        push_cast
        ring
      rw [Real.dist_eq, this, abs_of_pos width_pos]
    · refine (le_infDist zeros_are_there).mpr ?_
      rintro _ ⟨k, rfl⟩
      have difference :
          ((2 * half + 1 : ℕ) : ℝ) * step_width - 2 * step_width * (k : ℝ)
            = ((2 * ((half : ℤ) - k) + 1 : ℤ) : ℝ) * step_width := by
        push_cast
        ring
      have odd_is_at_least_one : (1 : ℤ) ≤ |2 * ((half : ℤ) - k) + 1| :=
        Int.one_le_abs (by omega)
      have as_reals : (1 : ℝ) ≤ |((2 * ((half : ℤ) - k) + 1 : ℤ) : ℝ)| := by
        exact_mod_cast odd_is_at_least_one
      rw [Real.dist_eq, difference, abs_mul, abs_of_pos width_pos]
      exact le_mul_of_one_le_left width_pos.le as_reals
  have point_is_inside : ∀ i ≤ step_count, (i : ℝ) * step_width ∈ Set.Icc (0 : ℝ) 1 := by
    intro i i_le
    refine ⟨by positivity, ?_⟩
    rw [mul_one_div, div_le_one count_pos]
    exact_mod_cast i_le
  have points_increase : StrictMono fun i : ℕ => (i : ℝ) * step_width :=
    fun _ _ earlier => mul_lt_mul_of_pos_right (Nat.cast_lt.mpr earlier) width_pos
  refine one_unit_per_crossing_less_one units unit_gain unit_slope unit_bias
    (checkpoints := fun i : ℕ => (i : ℝ) * step_width) points_increase
    (level := height / 2 - offset) (step_count := step_count) ?_ ?_
  · intro i i_le i_is_even
    have close := (abs_le.mp (follows _ (point_is_inside i i_le))).2
    simp only [zero_at_even i i_is_even, mul_zero, sub_zero] at close
    linarith
  · intro i i_le i_is_odd
    have close := (abs_le.mp (follows _ (point_is_inside i i_le))).1
    simp only [high_at_odd i i_is_odd, ← height_def] at close
    linarith

end SquigglyLine
