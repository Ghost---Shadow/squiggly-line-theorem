/-
The zigzags of a lacunary sum of waves, and the units a ReLU layer needs to
follow them.

The sum is `∑ n ≤ top, r ^ n * sin (s ^ n * x + phase n)`: each wave is `s`
times faster and `r` times as tall as the one before. Step along the inputs by
half a period of the fastest wave kept, `π / s ^ top`, starting at one of its
crests. The fastest wave then goes from `+r ^ top` to `-r ^ top` and back.
All the slower waves together move, in one such step, by at most
`π * r ^ top / (r * s - 1)`. So once `r * s > 1 + π / 2` the fastest wave
wins every step: the whole sum goes down, up, down, up, by at least

    r ^ top * (2 - π / (r * s - 1)).

That is one zigzag per period of the fastest wave: the count grows like
`s ^ top`.

What follows:
* `every_step_of_the_lacunary_sum_is_won_by_the_fastest_wave`
* `a_layer_that_follows_a_lacunary_sum_needs_a_unit_per_zigzag`
* `a_zigzag_crosses_some_level_often` : a zigzag of `step_count` steps of
  size at least `gap`, inside `[-height, height]`, crosses some level in at
  least `step_count * gap / (2 * height)` of its steps.
* `a_lacunary_sum_crosses_some_level_often`

Not here: that one named level, such as the middle line, is crossed often;
ratios with `r * s ≤ 1 + π / 2`; deep networks.
-/
import «connection-to-surfaces-and-waves».«the-wave-series».FourierSeries
import «connection-to-the-wind-tunnel».folds.DepthSeparation

namespace SquigglyLine

open Real

/-- The `i`-th checkpoint: the fastest wave has a crest at even `i` and a
trough at odd `i`.
Python: `(pi / 2 - phase[top] + i * pi) / s ** top`. -/
noncomputable def GET_LACUNARY_CHECKPOINT
    (frequency_ratio : ℝ)
    (phase : ℕ → ℝ)
    (top : ℕ)
    (i : ℕ) : ℝ :=
  (π / 2 - phase top + i * π) / frequency_ratio ^ top

/-- The least distance the sum moves in one step: the fastest wave moves it by
`2 r ^ top`, the slower ones take back at most `π r ^ top / (r s - 1)`. -/
noncomputable def GET_LACUNARY_GAP
    (amplitude_ratio : ℝ)
    (frequency_ratio : ℝ)
    (top : ℕ) : ℝ :=
  amplitude_ratio ^ top
    * (2 - π / (amplitude_ratio * frequency_ratio - 1))

/-- The terms of a geometric sum with ratio above 1 add up to less than the
next term divided by `ratio - 1`. -/
theorem a_geometric_sum_is_below_the_next_term
    {ratio : ℝ}
    (ratio_above_one : 1 < ratio)
    (term_count : ℕ) :
    let geometric_sum := ∑ n ∈ Finset.range term_count, ratio ^ n
    let limit := ratio ^ term_count / (ratio - 1)
    geometric_sum ≤ limit := by
  unfold_named_pieces
  have room : 0 < ratio - 1 := by linarith
  rw [geom_sum_eq ratio_above_one.ne']
  exact div_le_div_of_nonneg_right (by linarith) room.le

/-- **The fastest wave wins every step.** At even checkpoints the next value of
the sum is lower, at odd ones higher, by at least the gap. -/
theorem every_step_of_the_lacunary_sum_is_won_by_the_fastest_wave
    {amplitude_ratio frequency_ratio : ℝ}
    (amplitude_ratio_pos : 0 < amplitude_ratio)
    (frequency_ratio_pos : 0 < frequency_ratio)
    (growth_above_one : 1 < amplitude_ratio * frequency_ratio)
    (phase : ℕ → ℝ)
    (top : ℕ)
    (i : ℕ) :
    let series := GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
      (top + 1)
    let here := series (GET_LACUNARY_CHECKPOINT frequency_ratio phase top i)
    let next :=
      series (GET_LACUNARY_CHECKPOINT frequency_ratio phase top (i + 1))
    let signed_drop := (-1 : ℝ) ^ i * (here - next)
    let gap := GET_LACUNARY_GAP amplitude_ratio frequency_ratio top
    gap ≤ signed_drop := by
  unfold_named_pieces
  set here := GET_LACUNARY_CHECKPOINT frequency_ratio phase top i with here_def
  set next := GET_LACUNARY_CHECKPOINT frequency_ratio phase top (i + 1)
    with next_def
  have power_pos : 0 < frequency_ratio ^ top := pow_pos frequency_ratio_pos _
  -- The fastest wave: a crest or a trough at each checkpoint.
  have angle_here : frequency_ratio ^ top * here + phase top
      = π / 2 + i * π := by
    rw [here_def]
    unfold GET_LACUNARY_CHECKPOINT
    rw [mul_div_cancel₀ _ power_pos.ne']
    ring
  have angle_next : frequency_ratio ^ top * next + phase top
      = π / 2 + (i + 1 : ℕ) * π := by
    rw [next_def]
    unfold GET_LACUNARY_CHECKPOINT
    rw [mul_div_cancel₀ _ power_pos.ne']
    ring
  have crest : ∀ k : ℕ, sin (π / 2 + k * π) = (-1 : ℝ) ^ k := by
    intro k
    rw [sin_add_nat_mul_pi, sin_pi_div_two, mul_one]
  have step_length : next - here = π / frequency_ratio ^ top := by
    rw [here_def, next_def]
    unfold GET_LACUNARY_CHECKPOINT
    push_cast
    ring
  -- Each slower wave moves by at most its slope times the step.
  have sine_moves_little : ∀ first second : ℝ,
      |sin first - sin second| ≤ |first - second| := by
    intro first second
    have := lipschitzWith_sin.dist_le_mul first second
    simpa [Real.dist_eq] using this
  set slower := ∑ n ∈ Finset.range top, amplitude_ratio ^ n
    * (sin (frequency_ratio ^ n * here + phase n)
      - sin (frequency_ratio ^ n * next + phase n)) with slower_def
  have slower_is_small : |slower|
      ≤ π * amplitude_ratio ^ top
          / (amplitude_ratio * frequency_ratio - 1) := by
    have each : ∀ n ∈ Finset.range top,
        |amplitude_ratio ^ n * (sin (frequency_ratio ^ n * here + phase n)
          - sin (frequency_ratio ^ n * next + phase n))|
          ≤ (amplitude_ratio * frequency_ratio) ^ n
              * (π / frequency_ratio ^ top) := by
      intro n _
      rw [abs_mul, abs_of_pos (pow_pos amplitude_ratio_pos n), mul_pow,
        mul_assoc]
      refine mul_le_mul_of_nonneg_left ?_
        (pow_pos amplitude_ratio_pos n).le
      refine (sine_moves_little _ _).trans (le_of_eq ?_)
      have rearranged : frequency_ratio ^ n * here + phase n
          - (frequency_ratio ^ n * next + phase n)
          = -(frequency_ratio ^ n * (next - here)) := by ring
      rw [rearranged, abs_neg, step_length, abs_of_pos]
      exact mul_pos (pow_pos frequency_ratio_pos n)
        (div_pos pi_pos power_pos)
    have summed := (Finset.abs_sum_le_sum_abs _ _).trans
      (Finset.sum_le_sum each)
    rw [← Finset.sum_mul] at summed
    have geometric := a_geometric_sum_is_below_the_next_term
      growth_above_one top
    have scaled := mul_le_mul_of_nonneg_right geometric
      (div_pos pi_pos power_pos).le
    refine (summed.trans scaled).trans (le_of_eq ?_)
    rw [mul_pow]
    field_simp
  have split : GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
        (top + 1) here
      - GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
        (top + 1) next
      = slower + amplitude_ratio ^ top * (2 * (-1 : ℝ) ^ i) := by
    unfold GET_GEOMETRIC_WAVE_SUM GET_WAVE_SUM
    rw [← Finset.sum_sub_distrib, Finset.sum_range_succ, slower_def]
    congr 1
    · exact Finset.sum_congr rfl fun n _ => by ring
    · rw [angle_here, angle_next, crest, crest, pow_succ]
      ring
  rw [split]
  have sign_square : (-1 : ℝ) ^ i * (-1 : ℝ) ^ i = 1 := by
    rw [← mul_pow]
    norm_num
  have sign_size : |(-1 : ℝ) ^ i * slower| = |slower| := by
    rw [abs_mul, abs_neg_one_pow, one_mul]
  have lowest := neg_abs_le ((-1 : ℝ) ^ i * slower)
  rw [sign_size] at lowest
  have expanded : (-1 : ℝ) ^ i
        * (slower + amplitude_ratio ^ top * (2 * (-1 : ℝ) ^ i))
      = (-1 : ℝ) ^ i * slower + 2 * amplitude_ratio ^ top := by
    linear_combination (2 * amplitude_ratio ^ top) * sign_square
  have gap_is : GET_LACUNARY_GAP amplitude_ratio frequency_ratio top
      = 2 * amplitude_ratio ^ top
        - π * amplitude_ratio ^ top
          / (amplitude_ratio * frequency_ratio - 1) := by
    unfold GET_LACUNARY_GAP
    ring
  rw [expanded, gap_is]
  linarith

/-- **A layer that follows a lacunary sum needs a unit per zigzag.** A layer of
ReLU units that stays within half the gap of the sum at `2 * turn_count + 1`
checkpoints has at least `turn_count` units. -/
theorem a_layer_that_follows_a_lacunary_sum_needs_a_unit_per_zigzag
    {Index : Type*}
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {amplitude_ratio frequency_ratio : ℝ}
    (amplitude_ratio_pos : 0 < amplitude_ratio)
    (frequency_ratio_pos : 0 < frequency_ratio)
    (growth_above_one : 1 < amplitude_ratio * frequency_ratio)
    (phase : ℕ → ℝ)
    (top : ℕ)
    (turn_count : ℕ)
    (follows : ∀ i, 1 ≤ i → i ≤ 2 * turn_count + 1 →
      let input := GET_LACUNARY_CHECKPOINT frequency_ratio phase top i
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias input
        - GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
            (top + 1) input|
        < GET_LACUNARY_GAP amplitude_ratio frequency_ratio top / 2) :
    let unit_count := units.card
    turn_count ≤ unit_count := by
  unfold_named_pieces
  set series := GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
    (top + 1) with series_def
  set point := GET_LACUNARY_CHECKPOINT frequency_ratio phase top
    with point_def
  have increases : StrictMono fun step : ℕ => point (step + 1) := by
    intro first second first_lt_second
    rw [point_def]
    unfold GET_LACUNARY_CHECKPOINT
    have cast_lt : (first : ℝ) < second := by exact_mod_cast first_lt_second
    have := mul_lt_mul_of_pos_right cast_lt pi_pos
    refine div_lt_div_of_pos_right ?_ (pow_pos frequency_ratio_pos _)
    push_cast
    linarith
  have won : ∀ i : ℕ,
      GET_LACUNARY_GAP amplitude_ratio frequency_ratio top
        ≤ (-1 : ℝ) ^ i * (series (point i) - series (point (i + 1))) :=
    fun i => every_step_of_the_lacunary_sum_is_won_by_the_fastest_wave
      amplitude_ratio_pos frequency_ratio_pos growth_above_one phase top i
  refine one_unit_per_turn units unit_gain unit_slope unit_bias
    (checkpoints := fun step => point (step + 1)) increases fun i i_lt => ?_
  -- The step from checkpoint `2 i + 1` goes up, the next one goes down.
  have up := won (2 * i + 1)
  have down := won (2 * i + 2)
  rw [(odd_two_mul_add_one i).neg_one_pow] at up
  rw [(show Even (2 * i + 2) from ⟨i + 1, by ring⟩).neg_one_pow] at down
  have first_close := follows (2 * i + 1) (by omega) (by omega)
  have middle_close := follows (2 * i + 2) (by omega) (by omega)
  have last_close := follows (2 * i + 3) (by omega) (by omega)
  simp only [← series_def, ← point_def] at first_close middle_close last_close
  have a := abs_lt.mp first_close
  have b := abs_lt.mp middle_close
  have c := abs_lt.mp last_close
  rw [show 2 * i + 1 + 1 = 2 * i + 2 from rfl] at up
  rw [show 2 * i + 2 + 1 = 2 * i + 3 from rfl] at down
  refine ⟨?_, ?_⟩
  · show EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
        (point (2 * i + 1))
      < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
        (point (2 * i + 1 + 1))
    rw [show 2 * i + 1 + 1 = 2 * i + 2 from rfl]
    linarith [a.1, a.2, b.1, b.2]
  · show EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
        (point (2 * i + 2 + 1))
      < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
        (point (2 * i + 1 + 1))
    rw [show 2 * i + 1 + 1 = 2 * i + 2 from rfl,
      show 2 * i + 2 + 1 = 2 * i + 3 from rfl]
    linarith [b.1, b.2, c.1, c.2]

/-- **A zigzag crosses some level often.** Take `step_count` steps of a line,
each of size at least `gap`, with all values in `[-height, height]`. Then some
level lies inside at least `step_count * gap / (2 * height)` of the steps. -/
theorem a_zigzag_crosses_some_level_often
    (values : ℕ → ℝ)
    (step_count : ℕ)
    {gap height : ℝ}
    (height_pos : 0 < height)
    (values_are_bounded : ∀ i ≤ step_count, |values i| ≤ height)
    (every_step_is_large : ∀ i < step_count,
      gap ≤ |values (i + 1) - values i|) :
    let step_range := fun i =>
      Set.uIoc (values i) (values (i + 1))  -- the levels this step passes
    let least_count := (step_count : ℝ) * gap / (2 * height)
    ∃ (level : ℝ) (steps : Finset ℕ),
      (∀ i ∈ steps, i < step_count ∧ level ∈ step_range i)
        ∧ least_count ≤ steps.card := by
  unfold_named_pieces
  classical
  set steps_at := fun level : ℝ => (Finset.range step_count).filter
    fun i => level ∈ Set.uIoc (values i) (values (i + 1)) with steps_at_def
  have answer : ∀ level, (step_count : ℝ) * gap / (2 * height)
        ≤ (steps_at level).card →
      ∃ (level : ℝ) (steps : Finset ℕ),
        (∀ i ∈ steps, i < step_count
            ∧ level ∈ Set.uIoc (values i) (values (i + 1)))
          ∧ (step_count : ℝ) * gap / (2 * height) ≤ steps.card := by
    intro level enough
    refine ⟨level, steps_at level, fun i i_in => ?_, enough⟩
    obtain ⟨in_range, passes⟩ := Finset.mem_filter.mp i_in
    exact ⟨Finset.mem_range.mp in_range, passes⟩
  -- Average the number of steps over all levels in the box.
  by_contra none
  have every_level_is_low : ∀ level,
      ((steps_at level).card : ℝ) < step_count * gap / (2 * height) :=
    fun level => not_le.mp fun enough => none (answer level enough)
  obtain ⟨best, best_is_largest⟩ : ∃ best : ℝ, ∀ level,
      (steps_at level).card ≤ (steps_at best).card := by
    have bounded : BddAbove (Set.range fun level => (steps_at level).card) := by
      refine ⟨step_count, ?_⟩
      rintro _ ⟨level, rfl⟩
      exact (Finset.card_filter_le _ _).trans (Finset.card_range _).le
    obtain ⟨best, best_is⟩ :=
      Nat.sSup_mem (Set.range_nonempty _) bounded
    exact ⟨best, fun level =>
      (le_csSup bounded ⟨level, rfl⟩).trans_eq best_is.symm⟩
  set box := Set.Ioc (-height) height with box_def
  have indicator_integrable : ∀ i, MeasureTheory.IntegrableOn
      ((Set.uIoc (values i) (values (i + 1))).indicator fun _ => (1 : ℝ))
      box := by
    intro i
    exact (MeasureTheory.integrableOn_const (by simp [box_def])).indicator
      measurableSet_uIoc
  have count_is_sum : ∀ level, ((steps_at level).card : ℝ)
      = ∑ i ∈ Finset.range step_count,
          (Set.uIoc (values i) (values (i + 1))).indicator
            (fun _ => (1 : ℝ)) level := by
    intro level
    simp only [steps_at_def, Set.indicator_apply]
    rw [Finset.sum_boole]
  have integral_of_one : ∀ i ∈ Finset.range step_count,
      gap ≤ ∫ level in box,
        (Set.uIoc (values i) (values (i + 1))).indicator
          (fun _ => (1 : ℝ)) level := by
    intro i i_in
    have i_lt := Finset.mem_range.mp i_in
    have here := abs_le.mp (values_are_bounded i i_lt.le)
    have next := abs_le.mp (values_are_bounded (i + 1) i_lt)
    have inside : Set.uIoc (values i) (values (i + 1)) ⊆ box := by
      intro level level_in
      rw [Set.uIoc] at level_in
      exact ⟨(le_min here.1 next.1).trans_lt level_in.1,
        level_in.2.trans (max_le here.2 next.2)⟩
    rw [MeasureTheory.setIntegral_indicator measurableSet_uIoc,
      Set.inter_eq_self_of_subset_right inside,
      MeasureTheory.setIntegral_const, smul_eq_mul, mul_one]
    refine (every_step_is_large i i_lt).trans (le_of_eq ?_)
    rw [Set.uIoc, Real.volume_real_Ioc_of_le min_le_max, max_sub_min_eq_abs]
  have total_is_large : (step_count : ℝ) * gap
      ≤ ∫ level in box, ((steps_at level).card : ℝ) := by
    simp only [count_is_sum]
    rw [MeasureTheory.integral_finsetSum _ fun i _ => indicator_integrable i]
    have := Finset.sum_le_sum integral_of_one
    simpa using this
  have total_is_small : ∫ level in box, ((steps_at level).card : ℝ)
      ≤ (steps_at best).card * (2 * height) := by
    have below : ∫ level in box, ((steps_at level).card : ℝ)
        ≤ ∫ _ in box, ((steps_at best).card : ℝ) := by
      refine MeasureTheory.integral_mono ?_
        (MeasureTheory.integrableOn_const (by simp [box_def]))
        fun level => by exact_mod_cast best_is_largest level
      simp only [count_is_sum]
      exact MeasureTheory.integrable_finsetSum _ fun i _ =>
        indicator_integrable i
    refine below.trans (le_of_eq ?_)
    rw [MeasureTheory.setIntegral_const, box_def,
      Real.volume_real_Ioc_of_le (by linarith), smul_eq_mul]
    ring
  have best_is_low := every_level_is_low best
  rw [lt_div_iff₀ (by linarith)] at best_is_low
  linarith

/-- **A lacunary sum crosses some level often.** In `step_count` half periods of
its fastest wave, the sum of the waves up to number `top` passes some level at
least `step_count * gap * (1 - r) / 2` times, with `r < 1`. With `step_count`
about `s ^ top` this grows like `(r * s) ^ top`. -/
theorem a_lacunary_sum_crosses_some_level_often
    {amplitude_ratio frequency_ratio : ℝ}
    (amplitude_ratio_pos : 0 < amplitude_ratio)
    (amplitude_ratio_lt_one : amplitude_ratio < 1)
    (frequency_ratio_pos : 0 < frequency_ratio)
    (growth_is_large : 1 + π / 2 < amplitude_ratio * frequency_ratio)
    (phase : ℕ → ℝ)
    (top : ℕ)
    (step_count : ℕ) :
    let series := GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
      (top + 1)
    let point := GET_LACUNARY_CHECKPOINT frequency_ratio phase top
    let step_range := fun i =>
      Set.uIoc (series (point i)) (series (point (i + 1)))
    let gap := GET_LACUNARY_GAP amplitude_ratio frequency_ratio top
    let least_count := (step_count : ℝ) * gap * (1 - amplitude_ratio) / 2
    ∃ (level : ℝ) (steps : Finset ℕ),
      (∀ i ∈ steps, i < step_count ∧ level ∈ step_range i)
        ∧ least_count ≤ steps.card := by
  unfold_named_pieces
  have growth_above_one : 1 < amplitude_ratio * frequency_ratio := by
    have := pi_pos
    linarith
  have room : 0 < 1 - amplitude_ratio := by linarith
  have bounded : ∀ input, |GET_GEOMETRIC_WAVE_SUM amplitude_ratio
      frequency_ratio phase (top + 1) input| ≤ 1 / (1 - amplitude_ratio) := by
    intro input
    unfold GET_GEOMETRIC_WAVE_SUM GET_WAVE_SUM
    have each : ∀ n ∈ Finset.range (top + 1),
        |amplitude_ratio ^ n * sin (frequency_ratio ^ n * input + phase n)|
          ≤ amplitude_ratio ^ n := by
      intro n _
      rw [abs_mul, abs_of_pos (pow_pos amplitude_ratio_pos n)]
      exact mul_le_of_le_one_right (pow_pos amplitude_ratio_pos n).le
        (abs_sin_le_one _)
    refine ((Finset.abs_sum_le_sum_abs _ _).trans
      (Finset.sum_le_sum each)).trans ?_
    rw [geom_sum_eq amplitude_ratio_lt_one.ne, ← neg_div_neg_eq, neg_sub,
      neg_sub]
    exact div_le_div_of_nonneg_right
      (by linarith [pow_pos amplitude_ratio_pos (top + 1)]) room.le
  have large : ∀ i : ℕ,
      GET_LACUNARY_GAP amplitude_ratio frequency_ratio top
        ≤ |GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
              (top + 1)
              (GET_LACUNARY_CHECKPOINT frequency_ratio phase top (i + 1))
            - GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
              (top + 1)
              (GET_LACUNARY_CHECKPOINT frequency_ratio phase top i)| := by
    intro i
    have won : GET_LACUNARY_GAP amplitude_ratio frequency_ratio top
        ≤ (-1 : ℝ) ^ i * _ :=
      every_step_of_the_lacunary_sum_is_won_by_the_fastest_wave
        amplitude_ratio_pos frequency_ratio_pos growth_above_one phase top i
    refine won.trans ((le_abs_self _).trans (le_of_eq ?_))
    rw [abs_mul, abs_neg_one_pow, one_mul, abs_sub_comm]
  obtain ⟨level, steps, passes, many⟩ :=
    a_zigzag_crosses_some_level_often
      (fun i => GET_GEOMETRIC_WAVE_SUM amplitude_ratio frequency_ratio phase
        (top + 1) (GET_LACUNARY_CHECKPOINT frequency_ratio phase top i))
      step_count (div_pos one_pos room) (fun i _ => bounded _)
      (fun i _ => large i)
  refine ⟨level, steps, passes, le_trans (le_of_eq ?_) many⟩
  field_simp

end SquigglyLine
