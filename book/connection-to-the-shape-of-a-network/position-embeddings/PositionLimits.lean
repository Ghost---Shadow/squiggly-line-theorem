/-
Which 2 by 2 score matrices read only the gap, a whole rotary attention layer
under a shift, and a strict bound on the sinusoidal overlap. For the page
"Position embeddings".

In plain English.

* **A matrix between two signals.** The signal of a position is the point at
  angle `position × frequency` on the circle, and the score is
  `signal(p) · (matrix × signal(q))`. If the score keeps its value when both
  positions move, move both by a quarter turn: the point at angle 0 becomes
  the point at a quarter turn. Comparing the four entries before and after
  says that the two diagonal entries are equal and the two others are
  opposite. Such a matrix is a turn times a scale. In the other direction,
  such a matrix gives a score made of the cosine and sine of the gap.
* **A rotary layer.** The rotary score of a query at `p` and a key at `o` is
  the score of the query turned by the gap against the key left alone. So the
  layer is an attention layer whose scores read the gap, and such a layer
  moves with its tokens.
* **Strictly below the count.** The overlap is a sum of cosines, one for each
  frequency. It reaches the count only if every cosine is one. For two
  different whole positions and a frequency that is a fraction other than
  zero, that cosine is not one, since `π` is not a fraction.

Theorems:
* `matrix_score_of_one_frequency_reads_only_the_gap_exactly_when_the_matrix_is_a_turn_times_a_scale`
* `rotary_attention_layer_does_not_change_under_a_shift`
* `position_overlap_is_less_than_the_frequency_count_unless_every_cosine_of_the_gap_is_one`
* `distinct_whole_positions_overlap_by_less_than_the_frequency_count`
-/
import Mathlib.Analysis.Complex.Norm
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Analysis.Real.Pi.Irrational
import «connection-to-the-shape-of-a-network».«the-lift».Positions
import «connection-to-transformers».«positions-that-carry-over».LongContextBounds

namespace SquigglyLine

open Real

/-- The score `signal(p) · (matrix × signal(q))` of two positions, for the
signal `(cos, sin)` of `position × frequency`. -/
noncomputable def GET_MATRIX_SIGNAL_SCORE
    (matrix : Fin 2 → Fin 2 → ℝ)
    (frequency position other_position : ℝ) : ℝ :=
  cos (position * frequency)
      * (matrix 0 0 * cos (other_position * frequency)
        + matrix 0 1 * sin (other_position * frequency))
    + sin (position * frequency)
      * (matrix 1 0 * cos (other_position * frequency)
        + matrix 1 1 * sin (other_position * frequency))

/-- **The score reads only the gap exactly when the matrix is a turn times a
scale.** For one frequency other than zero and positions that are any real
numbers. -/
theorem matrix_score_of_one_frequency_reads_only_the_gap_exactly_when_the_matrix_is_a_turn_times_a_scale
    (matrix : Fin 2 → Fin 2 → ℝ)
    {frequency : ℝ}
    (frequency_ne_zero : frequency ≠ 0) :
    let reads_only_the_gap := ∀ position other_position shift : ℝ,
      GET_MATRIX_SIGNAL_SCORE matrix frequency (position + shift) (other_position + shift)
        = GET_MATRIX_SIGNAL_SCORE matrix frequency position other_position
    let is_a_turn_times_a_scale := ∃ scale angle : ℝ,
      matrix 0 0 = scale * cos angle ∧ matrix 0 1 = -(scale * sin angle)
        ∧ matrix 1 0 = scale * sin angle ∧ matrix 1 1 = scale * cos angle
    reads_only_the_gap ↔ is_a_turn_times_a_scale := by
  intro reads_only_the_gap is_a_turn_times_a_scale
  constructor
  · intro invariant
    set quarter := π / 2 / frequency with quarter_def
    have quarter_turn : quarter * frequency = π / 2 := by
      rw [quarter_def]
      field_simp
    have two_quarters : (quarter + quarter) * frequency = π := by
      rw [add_mul, quarter_turn]
      ring
    have diagonal := invariant 0 0 quarter
    have off_diagonal := invariant 0 quarter quarter
    simp only [GET_MATRIX_SIGNAL_SCORE, zero_add, quarter_turn, two_quarters, zero_mul,
      cos_zero, sin_zero, cos_pi_div_two, sin_pi_div_two, cos_pi, sin_pi] at diagonal off_diagonal
    have same_diagonal : matrix 1 1 = matrix 0 0 := by linarith
    have opposite : matrix 0 1 = -matrix 1 0 := by linarith
    set point : ℂ := ⟨matrix 0 0, matrix 1 0⟩ with point_def
    refine ⟨‖point‖, Complex.arg point, ?_, ?_, ?_, ?_⟩
    · exact (Complex.norm_mul_cos_arg point).symm
    · rw [Complex.norm_mul_sin_arg]
      exact opposite
    · exact (Complex.norm_mul_sin_arg point).symm
    · rw [Complex.norm_mul_cos_arg]
      exact same_diagonal
  · rintro ⟨scale, angle, top_left, top_right, bottom_left, bottom_right⟩
      position other_position shift
    have by_the_gap (first second : ℝ) :
        GET_MATRIX_SIGNAL_SCORE matrix frequency first second
          = scale * cos angle * cos (first * frequency - second * frequency)
            + scale * sin angle * sin (first * frequency - second * frequency) := by
      simp only [GET_MATRIX_SIGNAL_SCORE, top_left, top_right, bottom_left, bottom_right,
        cos_sub, sin_sub]
      ring
    have same_gap : (position + shift) * frequency - (other_position + shift) * frequency
        = position * frequency - other_position * frequency := by ring
    rw [by_the_gap, by_the_gap, same_gap]

section RotaryLayer

variable {Value Pairs : Type*} [AddCommGroup Value] [Module ℝ Value] [Fintype Pairs]

/-- A rotary attention layer: the query of the token at `position` is turned
by `position × frequency`, pair by pair, the key of the token at `other` by
`other × frequency`, and the score is the sum of their dot products. -/
noncomputable def APPLY_ROTARY_ATTENTION
    (frequencies : Pairs → ℝ)
    (query_of key_of : Value → Pairs → PlanePoint)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ)
    (inputs : PositionedSequence Value)
    (position : ℤ) : Value :=
  let score := fun other : ℤ => ∑ pair,
    GET_PLANE_DOT
      (ROTATE ((position : ℝ) * frequencies pair) (query_of (inputs position) pair))
      (ROTATE ((other : ℝ) * frequencies pair) (key_of (inputs other) pair))
  (∑ other ∈ reads position, exp (score other))⁻¹
    • ∑ other ∈ reads position, exp (score other) • value (inputs other)

/-- **A rotary attention layer moves with its tokens.** If the positions that
a query reads move with the shift, then on the shifted tokens the output at
the shifted position is the old output. -/
theorem rotary_attention_layer_does_not_change_under_a_shift
    (frequencies : Pairs → ℝ)
    (query_of key_of : Value → Pairs → PlanePoint)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ)
    (shift : ℤ)
    (reads_move_with_the_shift : ∀ position,
      reads (position + shift) = (reads position).image fun other => other + shift)
    (inputs : PositionedSequence Value)
    (position : ℤ) :
    let layer := APPLY_ROTARY_ATTENTION frequencies query_of key_of value reads
    let shifted_output := layer (SHIFT_TOKENS shift inputs) (position + shift)
    let plain_output := layer inputs position
    shifted_output = plain_output := by
  intro layer shifted_output plain_output
  set gap_score : Value → Value → ℤ → ℝ := fun query_token key_token gap =>
    ∑ pair, GET_PLANE_DOT
      (ROTATE ((gap : ℝ) * frequencies pair) (query_of query_token pair))
      (key_of key_token pair) with gap_score_def
  have reads_the_gap : layer = APPLY_ATTENTION_BY_GAP gap_score value reads := by
    funext any_inputs query_position
    have same_score (other : ℤ) :
        (∑ pair, GET_PLANE_DOT
          (ROTATE ((query_position : ℝ) * frequencies pair)
            (query_of (any_inputs query_position) pair))
          (ROTATE ((other : ℝ) * frequencies pair) (key_of (any_inputs other) pair)))
          = gap_score (any_inputs query_position) (any_inputs other) (query_position - other) := by
      refine Finset.sum_congr rfl fun pair _ => ?_
      have turned := dot_product_after_two_turns_depends_on_angle_gap
        ((query_position : ℝ) * frequencies pair) ((other : ℝ) * frequencies pair)
        (query_of (any_inputs query_position) pair) (key_of (any_inputs other) pair)
      simp only at turned
      rw [turned, Int.cast_sub, sub_mul]
    simp only [layer, APPLY_ROTARY_ATTENTION, APPLY_ATTENTION_BY_GAP, ATTEND_BY_GAP, same_score]
  simp only [shifted_output, plain_output, reads_the_gap]
  exact relative_attention_layer_does_not_change_under_a_shift gap_score value reads shift
    reads_move_with_the_shift inputs position

end RotaryLayer

section Overlap

variable {Frequency : Type*} [Fintype Frequency]

/-- **Below the count unless every cosine of the gap is one.** -/
theorem position_overlap_is_less_than_the_frequency_count_unless_every_cosine_of_the_gap_is_one
    (frequencies : Frequency → ℝ)
    (position other_position : ℝ) :
    let overlap := GET_POSITION_OVERLAP frequencies position other_position
    let frequency_count : ℝ := Fintype.card Frequency
    overlap < frequency_count
      ↔ ∃ k, cos (frequencies k * (position - other_position)) ≠ 1 := by
  intro overlap frequency_count
  have as_cosines : overlap
      = ∑ k, cos (frequencies k * (position - other_position)) :=
    position_overlap_equals_sum_of_cosines_of_the_gap frequencies position other_position
  have count_is_ones : frequency_count = ∑ _k : Frequency, (1 : ℝ) := by
    simp [frequency_count]
  rw [as_cosines, count_is_ones]
  constructor
  · intro below
    by_contra all_one
    push Not at all_one
    simp [all_one] at below
  · rintro ⟨k, not_one⟩
    exact Finset.sum_lt_sum (fun _ _ => cos_le_one _)
      ⟨k, Finset.mem_univ _, lt_of_le_of_ne (cos_le_one _) not_one⟩

/-- **No two whole positions tie**, if one frequency is a fraction other than
zero. The usual schedule starts with the frequency 1. -/
theorem distinct_whole_positions_overlap_by_less_than_the_frequency_count
    (frequencies : Frequency → ℝ)
    {first_frequency : Frequency}
    {fraction : ℚ}
    (is_that_fraction : frequencies first_frequency = fraction)
    (fraction_ne_zero : fraction ≠ 0)
    {position other_position : ℤ}
    (positions_differ : position ≠ other_position) :
    let overlap := GET_POSITION_OVERLAP frequencies position other_position
    let frequency_count : ℝ := Fintype.card Frequency
    overlap < frequency_count := by
  intro overlap frequency_count
  refine (position_overlap_is_less_than_the_frequency_count_unless_every_cosine_of_the_gap_is_one
    frequencies position other_position).mpr ⟨first_frequency, fun is_one => ?_⟩
  obtain ⟨turns, whole_turns⟩ := (cos_eq_one_iff _).mp is_one
  rw [is_that_fraction] at whole_turns
  have gap_ne_zero : (position : ℚ) - other_position ≠ 0 :=
    sub_ne_zero.mpr (by exact_mod_cast positions_differ)
  have turns_ne_zero : turns ≠ 0 := by
    rintro rfl
    have : ((fraction * ((position : ℚ) - other_position) : ℚ) : ℝ) = 0 := by
      push_cast
      simpa using whole_turns.symm
    exact mul_ne_zero fraction_ne_zero gap_ne_zero (by exact_mod_cast this)
  have pi_is_a_fraction :
      π = ((fraction * ((position : ℚ) - other_position) / (2 * turns) : ℚ) : ℝ) := by
    have turns_real : (turns : ℝ) ≠ 0 := by exact_mod_cast turns_ne_zero
    push_cast
    field_simp
    linear_combination whole_turns
  exact irrational_pi ⟨_, pi_is_a_fraction.symm⟩

end Overlap

end SquigglyLine
