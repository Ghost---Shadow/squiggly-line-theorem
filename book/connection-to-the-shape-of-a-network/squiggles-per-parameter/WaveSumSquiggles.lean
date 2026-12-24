/-
Squiggles per parameter: a sum of waves.

How often can a sum of `wave_count` sines cross its middle line? Not more often
than the largest frequency and the number of waves allow together.

The tool is Rolle's theorem, used twice. Take `W` above zero with every
frequency in `[0, W]`, and a stretch shorter than `π / W`. For one of the
frequencies, `w`, look at `f'' + w ^ 2 * f`. It removes the wave of frequency
`w` from the sum and keeps the others as waves. And it loses at most two of
the sign changes of `f`: on a stretch shorter than `π / w` there is a sine `s`
of frequency `w` that stays positive, and

    (s ^ 2 * (f / s)')' = s * (f'' + w ^ 2 * f).

So each wave accounts for at most two sign changes. A sum of `wave_count`
waves alternates sign at most `2 * wave_count` times in a row on such a
stretch, and cutting a long stretch into short ones gives the bound.

* `rolle_twice_loses_at_most_two_sign_changes`
* `a_sum_of_waves_changes_sign_at_most_twice_per_wave_on_a_short_stretch`
* `a_sum_of_waves_makes_fewer_squiggles_than_twice_the_waves_per_half_turn`

The sharper bound, where the two terms add and do not multiply (Pólya's bound
on the zeros of an exponential sum), is not proved here.

| Name            | Meaning                                                  |
|-----------------|----------------------------------------------------------|
| `GET_SINE_SUM`  | `∑ amplitude j * sin (frequency j * input + phase j)`    |
| `ALTERNATES`    | positive at even checkpoints, negative at odd ones       |
-/
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».SquigglesPerParameter
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

namespace SquigglyLine

open Real

/-- A sum of `wave_count` sine waves.
Python: `sum(a[j] * sin(w[j] * x + p[j]) for j in range(wave_count))`. -/
noncomputable def GET_SINE_SUM
    {wave_count : ℕ}
    (amplitudes : Fin wave_count → ℝ)
    (frequencies : Fin wave_count → ℝ)
    (phases : Fin wave_count → ℝ) : RealFunction :=
  fun input =>
    ∑ wave, amplitudes wave * sin (frequencies wave * input + phases wave)

/-- A function alternates along the checkpoints `0, ..., step_count` if the
checkpoints increase and the function is positive at the even ones and
negative at the odd ones.
Python: `all((-1) ** i * f(c[i]) > 0 for i in range(k + 1))`. -/
def ALTERNATES
    (model : RealFunction)
    (checkpoints : ℕ → ℝ)
    (step_count : ℕ) : Prop :=
  (∀ i < step_count, checkpoints i < checkpoints (i + 1))
  ∧ ∀ i ≤ step_count, 0 < (-1 : ℝ) ^ i * model (checkpoints i)

/-- Checkpoints that increase step by step increase from any one to any
later one. -/
theorem later_checkpoints_are_larger
    {checkpoints : ℕ → ℝ}
    {step_count : ℕ}
    (increases : ∀ i < step_count, checkpoints i < checkpoints (i + 1))
    {first second : ℕ}
    (first_le_second : first ≤ second)
    (second_le : second ≤ step_count) :
    let first_input := checkpoints first
    let second_input := checkpoints second
    first_input ≤ second_input := by
  unfold_named_pieces
  induction second, first_le_second using Nat.le_induction with
  | base => exact le_refl _
  | succ second _ so_far =>
    exact (so_far (by omega)).trans (increases second (by omega)).le

/-- **The mean value step.** If a function alternates, then its derivative
alternates too, starting negative, with one sign change fewer, at points
between the old checkpoints. -/
theorem the_derivative_of_an_alternating_function_alternates
    {model slope : RealFunction}
    (has_slope : ∀ input, HasDerivAt model (slope input) input)
    {checkpoints : ℕ → ℝ}
    {step_count : ℕ}
    (alternates : ALTERNATES model checkpoints (step_count + 1)) :
    let negated_slope : RealFunction := fun input => -slope input
    ∃ points : ℕ → ℝ,
      ALTERNATES negated_slope points step_count
        ∧ ∀ i ≤ step_count,
          checkpoints i < points i ∧ points i < checkpoints (i + 1) := by
  unfold_named_pieces
  obtain ⟨increases, has_signs⟩ := alternates
  have mean_value : ∀ i, i ≤ step_count →
      ∃ point, (checkpoints i < point ∧ point < checkpoints (i + 1))
        ∧ 0 < (-1 : ℝ) ^ i * -slope point := by
    intro i i_le
    have ordered := increases i (by omega)
    obtain ⟨point, inside, slope_at_point⟩ :=
      exists_hasDerivAt_eq_slope model slope ordered
        (fun input _ => (has_slope input).continuousAt.continuousWithinAt)
        (fun input _ => has_slope input)
    refine ⟨point, inside, ?_⟩
    have here := has_signs i (by omega)
    have next := has_signs (i + 1) (by omega)
    rw [pow_succ] at next
    have difference : 0 < (-1 : ℝ) ^ i
        * (model (checkpoints i) - model (checkpoints (i + 1))) := by
      nlinarith
    rw [slope_at_point]
    have width : 0 < checkpoints (i + 1) - checkpoints i := by linarith
    have regrouped : (-1 : ℝ) ^ i
          * -((model (checkpoints (i + 1)) - model (checkpoints i))
              / (checkpoints (i + 1) - checkpoints i))
        = (-1 : ℝ) ^ i
            * (model (checkpoints i) - model (checkpoints (i + 1)))
          / (checkpoints (i + 1) - checkpoints i) := by ring
    rw [regrouped]
    exact div_pos difference width
  choose! points points_spec using mean_value
  refine ⟨points, ⟨fun i i_lt => ?_, fun i i_le => (points_spec i i_le).2⟩,
    fun i i_le => (points_spec i i_le).1⟩
  exact (points_spec i i_lt.le).1.2.trans (points_spec (i + 1) i_lt).1.1

/-- **Rolle twice loses at most two sign changes.** Let `f` alternate
`step_count + 2` times along checkpoints that span less than `π / W`, and let
`0 ≤ w ≤ W`. Then `f'' + w ^ 2 * f` still alternates `step_count` times along
checkpoints inside the same stretch. -/
theorem rolle_twice_loses_at_most_two_sign_changes
    {model slope bend : RealFunction}
    (has_slope : ∀ input, HasDerivAt model (slope input) input)
    (has_bend : ∀ input, HasDerivAt slope (bend input) input)
    {frequency largest_frequency : ℝ}
    (frequency_nonneg : 0 ≤ frequency)
    (frequency_le : frequency ≤ largest_frequency)
    {checkpoints : ℕ → ℝ}
    {step_count : ℕ}
    (is_short : largest_frequency
      * (checkpoints (step_count + 2) - checkpoints 0) < π)
    (alternates : ALTERNATES model checkpoints (step_count + 2)) :
    let result : RealFunction :=
      fun input => bend input + frequency ^ 2 * model input
    ∃ points : ℕ → ℝ,
      ALTERNATES result points step_count
        ∧ checkpoints 0 ≤ points 0
        ∧ points step_count ≤ checkpoints (step_count + 2) := by
  unfold_named_pieces
  obtain ⟨increases, has_signs⟩ := alternates
  set first := checkpoints 0 with first_def
  set last := checkpoints (step_count + 2) with last_def
  have in_stretch : ∀ i ≤ step_count + 2,
      first ≤ checkpoints i ∧ checkpoints i ≤ last := fun i i_le =>
    ⟨later_checkpoints_are_larger increases (Nat.zero_le i) i_le,
      later_checkpoints_are_larger increases i_le le_rfl⟩
  -- A sine of the same frequency that stays positive on the stretch.
  set margin := (π - frequency * (last - first)) / 2 with margin_def
  have stretch_nonneg : 0 ≤ last - first := by
    have := (in_stretch 0 (by omega)).2
    linarith
  have short : frequency * (last - first) < π :=
    lt_of_le_of_lt (mul_le_mul_of_nonneg_right frequency_le stretch_nonneg)
      is_short
  have margin_pos : 0 < margin := by
    rw [margin_def]
    linarith
  let angle := fun input : ℝ => frequency * (input - first) + margin
  let guide := fun input : ℝ => sin (angle input)
  let guide_slope := fun input : ℝ => cos (angle input) * frequency
  have guide_pos : ∀ input, first ≤ input → input ≤ last →
      0 < guide input := by
    intro input after before
    have low := mul_nonneg frequency_nonneg (sub_nonneg.mpr after)
    have high := mul_le_mul_of_nonneg_left
      (show input - first ≤ last - first by linarith) frequency_nonneg
    refine sin_pos_of_pos_of_lt_pi ?_ ?_
    · show 0 < frequency * (input - first) + margin
      linarith
    · show frequency * (input - first) + margin < π
      rw [margin_def]
      linarith
  have angle_has_slope : ∀ input, HasDerivAt angle frequency input := by
    intro input
    exact ((((hasDerivAt_id input).sub_const first).const_mul
      frequency).add_const margin).congr_deriv (mul_one _)
  have guide_has_slope : ∀ input, HasDerivAt guide (guide_slope input) input :=
    fun input => HasDerivAt.sin (angle_has_slope input)
  have guide_slope_has_slope : ∀ input,
      HasDerivAt guide_slope (-(frequency ^ 2) * guide input) input := by
    intro input
    have := (HasDerivAt.cos (angle_has_slope input)).mul_const frequency
    refine this.congr_deriv ?_
    show -sin (angle input) * frequency * frequency
      = -(frequency ^ 2) * sin (angle input)
    ring
  -- First Rolle: the quotient `f / s` alternates, so its slope does.
  let wronskian := fun input =>
    slope input * guide input - model input * guide_slope input
  have wronskian_has_slope : ∀ input, HasDerivAt wronskian
      (guide input * (bend input + frequency ^ 2 * model input)) input := by
    intro input
    have := ((has_bend input).mul (guide_has_slope input)).sub
      ((has_slope input).mul (guide_slope_has_slope input))
    refine this.congr_deriv ?_
    ring
  have first_step : ∃ points : ℕ → ℝ,
      (∀ i ≤ step_count + 1,
        0 < (-1 : ℝ) ^ i * -wronskian (points i))
      ∧ ∀ i ≤ step_count + 1,
        checkpoints i < points i ∧ points i < checkpoints (i + 1) := by
    have quotient_step : ∀ i, i ≤ step_count + 1 →
        ∃ point, (checkpoints i < point ∧ point < checkpoints (i + 1))
          ∧ 0 < (-1 : ℝ) ^ i * -wronskian point := by
      intro i i_le
      have ordered := increases i (by omega)
      have positive : ∀ input ∈ Set.Icc (checkpoints i) (checkpoints (i + 1)),
          0 < guide input := fun input input_in =>
        guide_pos input
          ((in_stretch i (by omega)).1.trans input_in.1)
          (input_in.2.trans (in_stretch (i + 1) (by omega)).2)
      have quotient_has_slope :
          ∀ input ∈ Set.Icc (checkpoints i) (checkpoints (i + 1)),
          HasDerivAt (fun x => model x / guide x)
            (wronskian input / guide input ^ 2) input :=
        fun input input_in => (has_slope input).div (guide_has_slope input)
          (positive input input_in).ne'
      obtain ⟨point, inside, slope_at_point⟩ :=
        exists_hasDerivAt_eq_slope (fun x => model x / guide x)
          (fun x => wronskian x / guide x ^ 2) ordered
          (fun input input_in =>
            (quotient_has_slope input input_in).continuousAt.continuousWithinAt)
          (fun input input_in =>
            quotient_has_slope input (Set.Ioo_subset_Icc_self input_in))
      refine ⟨point, inside, ?_⟩
      have here := has_signs i (by omega)
      have next := has_signs (i + 1) (by omega)
      rw [pow_succ] at next
      have here_quotient : 0 < (-1 : ℝ) ^ i
          * (model (checkpoints i) / guide (checkpoints i)) := by
        rw [← mul_div_assoc]
        exact div_pos here (positive _ ⟨le_refl _, ordered.le⟩)
      have next_quotient : (-1 : ℝ) ^ i
          * (model (checkpoints (i + 1)) / guide (checkpoints (i + 1))) < 0 := by
        rw [← mul_div_assoc]
        exact div_neg_of_neg_of_pos (by linarith)
          (positive _ ⟨ordered.le, le_refl _⟩)
      have falls : (-1 : ℝ) ^ i * (wronskian point / guide point ^ 2) < 0 := by
        rw [slope_at_point, ← mul_div_assoc]
        refine div_neg_of_neg_of_pos ?_ (by linarith)
        rw [mul_sub]
        linarith
      have square_pos : 0 < guide point ^ 2 :=
        pow_pos (positive point ⟨inside.1.le, inside.2.le⟩) 2
      have := mul_neg_of_neg_of_pos falls square_pos
      rw [mul_assoc, div_mul_cancel₀ _ square_pos.ne'] at this
      linarith
    choose! points points_spec using quotient_step
    exact ⟨points, fun i i_le => (points_spec i i_le).2,
      fun i i_le => (points_spec i i_le).1⟩
  obtain ⟨middle_points, middle_signs, middle_between⟩ := first_step
  -- Second Rolle: the slope of `s ^ 2 * (f / s)'` alternates.
  have middle_alternates :
      ALTERNATES (fun input => -wronskian input) middle_points
        (step_count + 1) :=
    ⟨fun i i_lt => (middle_between i i_lt.le).2.trans
      (middle_between (i + 1) i_lt).1, middle_signs⟩
  obtain ⟨points, ⟨points_increase, points_signs⟩, points_between⟩ :=
    the_derivative_of_an_alternating_function_alternates
      (fun input => (wronskian_has_slope input).neg) middle_alternates
  have inside : ∀ i ≤ step_count, first ≤ points i ∧ points i ≤ last := by
    intro i i_le
    have left := (middle_between i (by omega)).1
    have right := (middle_between (i + 1) (by omega)).2
    have between := points_between i i_le
    exact ⟨((in_stretch i (by omega)).1.trans left.le).trans between.1.le,
      between.2.le.trans (right.le.trans (in_stretch (i + 2) (by omega)).2)⟩
  refine ⟨points, ⟨points_increase, fun i i_le => ?_⟩,
    (inside 0 (Nat.zero_le _)).1, (inside step_count le_rfl).2⟩
  have positive := guide_pos (points i) (inside i i_le).1 (inside i i_le).2
  have signed := points_signs i i_le
  simp only [neg_neg] at signed
  refine pos_of_mul_pos_right (a := guide (points i)) ?_ positive.le
  calc (0 : ℝ) < (-1 : ℝ) ^ i * (guide (points i)
          * (bend (points i) + frequency ^ 2 * model (points i))) := signed
    _ = guide (points i) * ((-1 : ℝ) ^ i
          * (bend (points i) + frequency ^ 2 * model (points i))) := by ring

/-- **Two sign changes per wave on a short stretch.** If a sum of `wave_count`
waves with frequencies in `[0, W]` alternates `step_count` times along
checkpoints that span less than `π / W`, then
`step_count < 2 * wave_count`. -/
theorem a_sum_of_waves_changes_sign_at_most_twice_per_wave_on_a_short_stretch
    {wave_count : ℕ}
    (amplitudes : Fin wave_count → ℝ)
    (frequencies : Fin wave_count → ℝ)
    (phases : Fin wave_count → ℝ)
    {largest_frequency : ℝ}
    (frequencies_nonneg : ∀ wave, 0 ≤ frequencies wave)
    (frequencies_le : ∀ wave, frequencies wave ≤ largest_frequency)
    {checkpoints : ℕ → ℝ}
    {step_count : ℕ}
    (is_short : largest_frequency
      * (checkpoints step_count - checkpoints 0) < π)
    (alternates : ALTERNATES (GET_SINE_SUM amplitudes frequencies phases)
      checkpoints step_count) :
    let sign_change_limit := 2 * wave_count
    step_count < sign_change_limit := by
  unfold_named_pieces
  induction wave_count generalizing checkpoints step_count with
  | zero =>
    have := alternates.2 0 (Nat.zero_le _)
    simp [GET_SINE_SUM] at this
  | succ wave_count fewer_waves =>
    by_contra too_many
    obtain ⟨rest, rfl⟩ : ∃ rest, step_count = rest + 2 :=
      ⟨step_count - 2, by omega⟩
    set sum := GET_SINE_SUM amplitudes frequencies phases with sum_def
    let angle := fun (wave : Fin (wave_count + 1)) (input : ℝ) =>
      frequencies wave * input + phases wave
    let slope : RealFunction := fun input =>
      ∑ wave, amplitudes wave * (cos (angle wave input) * frequencies wave)
    let bend : RealFunction := fun input =>
      ∑ wave, amplitudes wave
        * (-sin (angle wave input) * frequencies wave * frequencies wave)
    have angle_has_slope : ∀ wave input,
        HasDerivAt (angle wave) (frequencies wave) input := by
      intro wave input
      exact (((hasDerivAt_id input).const_mul
        (frequencies wave)).add_const (phases wave)).congr_deriv (mul_one _)
    have has_slope : ∀ input, HasDerivAt sum (slope input) input := by
      intro input
      exact HasDerivAt.fun_sum fun wave _ =>
        (HasDerivAt.sin (angle_has_slope wave input)).const_mul (amplitudes wave)
    have has_bend : ∀ input, HasDerivAt slope (bend input) input := by
      intro input
      exact HasDerivAt.fun_sum fun wave _ =>
        ((HasDerivAt.cos (angle_has_slope wave input)).mul_const
          (frequencies wave)).const_mul (amplitudes wave)
    set removed := frequencies (Fin.last wave_count) with removed_def
    obtain ⟨points, points_alternate, after, before⟩ :=
      rolle_twice_loses_at_most_two_sign_changes has_slope has_bend
        (frequencies_nonneg (Fin.last wave_count))
        (frequencies_le (Fin.last wave_count)) is_short alternates
    -- The new function is a sum of one wave fewer.
    let new_amplitudes := fun wave : Fin wave_count =>
      amplitudes wave.castSucc
        * (removed ^ 2 - frequencies wave.castSucc ^ 2)
    have one_wave_fewer :
        (fun input => bend input + removed ^ 2 * sum input)
          = GET_SINE_SUM new_amplitudes
              (fun wave => frequencies wave.castSucc)
              (fun wave => phases wave.castSucc) := by
      funext input
      have combined : bend input + removed ^ 2 * sum input
          = ∑ wave, amplitudes wave * (removed ^ 2 - frequencies wave ^ 2)
              * sin (angle wave input) := by
        rw [sum_def]
        unfold GET_SINE_SUM
        show (∑ wave, _) + _ = _
        rw [Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun wave _ => ?_
        show _ = amplitudes wave * (removed ^ 2 - frequencies wave ^ 2)
          * sin (frequencies wave * input + phases wave)
        ring
      rw [combined, Fin.sum_univ_castSucc, ← removed_def]
      simp [GET_SINE_SUM, new_amplitudes, angle]
    rw [one_wave_fewer] at points_alternate
    have new_is_short : largest_frequency
        * (points rest - points 0) < π := by
      have largest_nonneg : 0 ≤ largest_frequency :=
        (frequencies_nonneg (Fin.last wave_count)).trans
          (frequencies_le (Fin.last wave_count))
      exact lt_of_le_of_lt
        (mul_le_mul_of_nonneg_left (by linarith) largest_nonneg) is_short
    have count := fewer_waves new_amplitudes
      (fun wave => frequencies wave.castSucc)
      (fun wave => phases wave.castSucc)
      (fun wave => frequencies_nonneg _) (fun wave => frequencies_le _)
      new_is_short points_alternate
    omega

/-- **A sum of waves makes fewer than `2 * wave_count` squiggles per half turn
of the fastest wave.** With frequencies in `[0, W]`, `squiggle_count`
squiggles around zero along checkpoints that span a length `L` need
`squiggle_count < 2 * wave_count * (⌊W * L / π⌋ + 1)`. -/
theorem a_sum_of_waves_makes_fewer_squiggles_than_twice_the_waves_per_half_turn
    {wave_count : ℕ}
    (amplitudes : Fin wave_count → ℝ)
    (frequencies : Fin wave_count → ℝ)
    (phases : Fin wave_count → ℝ)
    {largest_frequency : ℝ}
    (frequencies_nonneg : ∀ wave, 0 ≤ frequencies wave)
    (frequencies_le : ∀ wave, frequencies wave ≤ largest_frequency)
    (largest_nonneg : 0 ≤ largest_frequency)
    {checkpoints : ℕ → ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_SINE_SUM amplitudes frequencies phases)
      checkpoints 0 squiggle_count) :
    let length := checkpoints squiggle_count - checkpoints 0
    let half_turn_count := ⌊largest_frequency * length / π⌋₊ + 1
    let squiggle_limit := 2 * wave_count * half_turn_count
    squiggle_count < squiggle_limit := by
  unfold_named_pieces
  obtain ⟨checkpoints_increase, is_low_at_even, is_high_at_odd⟩ :=
    makes_squiggles
  -- Which short window a checkpoint falls in.
  let window := fun i : ℕ =>
    ⌊largest_frequency * (checkpoints i - checkpoints 0) / π⌋₊
  have window_is_monotone : Monotone window := by
    intro first second first_le_second
    refine Nat.floor_le_floor (div_le_div_of_nonneg_right ?_ pi_pos.le)
    exact mul_le_mul_of_nonneg_left (by
      linarith [checkpoints_increase.monotone first_le_second]) largest_nonneg
  -- No window holds more than `2 * wave_count` checkpoints.
  have window_is_small : ∀ number,
      ((Finset.range (squiggle_count + 1)).filter
        fun i => window i = number).card ≤ 2 * wave_count := by
    intro number
    set held := (Finset.range (squiggle_count + 1)).filter
      fun i => window i = number with held_def
    rcases held.eq_empty_or_nonempty with empty | nonempty
    · simp [empty]
    set low := held.min' nonempty with low_def
    set high := held.max' nonempty with high_def
    have low_in := Finset.mem_filter.mp (held.min'_mem nonempty)
    have high_in := Finset.mem_filter.mp (held.max'_mem nonempty)
    rw [← low_def] at low_in
    rw [← high_def] at high_in
    have low_le_high : low ≤ high :=
      held.min'_le _ (held.max'_mem nonempty)
    have high_le : high ≤ squiggle_count :=
      Nat.lt_succ_iff.mp (Finset.mem_range.mp high_in.1)
    have held_is_within : held ⊆ Finset.Icc low high := fun i i_in =>
      Finset.mem_Icc.mpr ⟨held.min'_le _ i_in, held.le_max' _ i_in⟩
    have size := Finset.card_le_card held_is_within
    rw [Nat.card_Icc] at size
    -- The block from `low` to `high` alternates on a short stretch.
    have short : largest_frequency
        * (checkpoints (low + (high - low)) - checkpoints (low + 0)) < π := by
      rw [Nat.add_sub_cancel' low_le_high, Nat.add_zero]
      have argument_nonneg : ∀ i, 0 ≤ largest_frequency
          * (checkpoints i - checkpoints 0) / π := fun i =>
        div_nonneg (mul_nonneg largest_nonneg (by
          linarith [checkpoints_increase.monotone (Nat.zero_le i)])) pi_pos.le
      have at_least := Nat.floor_le (argument_nonneg low)
      have below := Nat.lt_floor_add_one
        (largest_frequency * (checkpoints high - checkpoints 0) / π)
      have low_window : window low = number := low_in.2
      have high_window : window high = number := high_in.2
      change (window low : ℝ) ≤ _ at at_least
      change _ < (window high : ℝ) + 1 at below
      rw [low_window] at at_least
      rw [high_window] at below
      rw [le_div_iff₀ pi_pos] at at_least
      rw [div_lt_iff₀ pi_pos] at below
      nlinarith
    have block_count : ∀ sign : ℝ, ∀ flipped : Fin wave_count → ℝ,
        (∀ i ≤ high - low, 0 < (-1 : ℝ) ^ i
          * GET_SINE_SUM flipped frequencies phases (checkpoints (low + i))) →
        high - low < 2 * wave_count := by
      intro _ flipped signs
      exact
        a_sum_of_waves_changes_sign_at_most_twice_per_wave_on_a_short_stretch
          flipped frequencies phases frequencies_nonneg frequencies_le
          (checkpoints := fun i => checkpoints (low + i)) short
          ⟨fun i _ => checkpoints_increase (by omega), signs⟩
    have signs_at_block : ∀ i ≤ high - low,
        0 < (-1 : ℝ) ^ (low + i + 1)
          * GET_SINE_SUM amplitudes frequencies phases
              (checkpoints (low + i)) := by
      intro i i_le
      have on_grid : low + i ≤ squiggle_count := by omega
      rcases Nat.even_or_odd (low + i) with even | odd
      · have low_value := is_low_at_even _ on_grid even
        rw [(even.add_one).neg_one_pow]
        linarith
      · have high_value :=
          is_high_at_odd _ on_grid (Nat.not_even_iff_odd.mpr odd)
        rw [(odd.add_one).neg_one_pow]
        linarith
    have negated : ∀ flipped_sign : ℝ, ∀ input,
        GET_SINE_SUM (fun wave => flipped_sign * amplitudes wave)
            frequencies phases input
          = flipped_sign
            * GET_SINE_SUM amplitudes frequencies phases input := by
      intro flipped_sign input
      unfold GET_SINE_SUM
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun wave _ => by ring
    have count := block_count ((-1 : ℝ) ^ (low + 1))
      (fun wave => (-1 : ℝ) ^ (low + 1) * amplitudes wave) (by
        intro i i_le
        rw [negated, ← mul_assoc, ← pow_add]
        have := signs_at_block i i_le
        rwa [show i + (low + 1) = low + i + 1 by omega])
    omega
  have windows_used : ∀ i ∈ Finset.range (squiggle_count + 1),
      window i ∈ Finset.range (window squiggle_count + 1) := by
    intro i i_in
    exact Finset.mem_range.mpr (Nat.lt_succ_of_le (window_is_monotone
      (Nat.lt_succ_iff.mp (Finset.mem_range.mp i_in))))
  have total := Finset.card_le_mul_card_image_of_maps_to windows_used
    (2 * wave_count) fun number _ => window_is_small number
  rw [Finset.card_range, Finset.card_range] at total
  show squiggle_count < 2 * wave_count * (window squiggle_count + 1)
  omega

end SquigglyLine
