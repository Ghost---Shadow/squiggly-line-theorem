/-
Waves with trained amplitudes and phases: the habits of training.

The model is `sum over k of amplitude_k × sin(frequency_k × x + phase_k)`,
with the amplitudes and the phases trained and the frequencies fixed. This is
the model of the trained wave series (frequencies `ratio ^ k`) and of the
sine model that learns (frequencies `1, 2, 3, ...`).

The model is not linear in its phases, but it is the same curve as a model
that is. `amplitude × sin(f × x + phase)` is
`c × sin(f × x) + d × cos(f × x)` with `c = amplitude × cos(phase)` and
`d = amplitude × sin(phase)`, and `c² + d² = amplitude²`. So the loss with a
decay on the amplitudes is the loss of a linear model with the same decay on
`c` and `d`, and every pair `c, d` comes from some amplitude and phase. The
best amplitudes and phases are therefore a fit of the linear model, and the
theorems of `LinearHabits.lean` hold for them.

What this does not cover: the path of gradient descent on the amplitudes and
phases. It is not the path on `c` and `d`, so nothing here is about the
largest stable learning rate or about the kernel.

| Name                 | Meaning                                              |
|----------------------|------------------------------------------------------|
| `GET_PHASED_WAVES`   | the curve of the model                               |
| `GET_PHASED_LOSS`    | squared error plus `decay` times squared amplitudes  |
| `GET_WAVE_PREDICT`   | the linear model in `c` and `d`                      |
| `GET_WAVE_WEIGHTS`   | `c` and `d` from the amplitudes and phases           |
-/
import «why-networks-obey-it».«the-kernel».LinearHabits
import Mathlib.Analysis.SpecialFunctions.Complex.Arg

namespace SquigglyLine.PhasedWaves

open SquigglyLine.LinearHabits

variable {WaveIndex DataIndex : Type*}
  [Fintype WaveIndex] [DecidableEq WaveIndex] [Fintype DataIndex]

/-- The curve of the model at one input.
Python: `sum(a[k] * sin(f[k] * x + p[k]) for k in waves)`. -/
noncomputable def GET_PHASED_WAVES
    (frequencies amplitudes phases : WaveIndex → ℝ)
    (input : ℝ) : ℝ :=
  ∑ wave, amplitudes wave * Real.sin (frequencies wave * input + phases wave)

/-- The training loss: squared error on the data plus weight decay on the
amplitudes. -/
noncomputable def GET_PHASED_LOSS
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (decay : ℝ)
    (amplitudes phases : WaveIndex → ℝ) : ℝ :=
  (∑ point, (GET_PHASED_WAVES frequencies amplitudes phases (inputs point)
      - labels point) ^ 2)
    + decay * ∑ wave, amplitudes wave ^ 2

/-- The linear model: the sine weights and the cosine weights to the outputs
on the data. -/
noncomputable def GET_WAVE_PREDICT
    (frequencies : WaveIndex → ℝ)
    (inputs : DataIndex → ℝ) :
    EuclideanSpace ℝ (WaveIndex ⊕ WaveIndex) →ₗ[ℝ]
      EuclideanSpace ℝ DataIndex where
  toFun weights := WithLp.toLp 2 (fun point =>
    ∑ wave, (weights (Sum.inl wave)
          * Real.sin (frequencies wave * inputs point)
        + weights (Sum.inr wave)
          * Real.cos (frequencies wave * inputs point)))
  map_add' first second := by
    ext point
    simp only [PiLp.add_apply]
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun wave _ => by ring)
  map_smul' factor weights := by
    ext point
    simp only [PiLp.smul_apply, smul_eq_mul, RingHom.id_apply]
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl (fun wave _ => by ring)

/-- The sine weight and the cosine weight of each wave. -/
noncomputable def GET_WAVE_WEIGHTS
    (amplitudes phases : WaveIndex → ℝ) :
    EuclideanSpace ℝ (WaveIndex ⊕ WaveIndex) :=
  WithLp.toLp 2 (Sum.elim
    (fun wave => amplitudes wave * Real.cos (phases wave))
    (fun wave => amplitudes wave * Real.sin (phases wave)))

/-- The linear model at these weights draws the curve of the phased waves. -/
theorem the_linear_model_in_sines_and_cosines_draws_the_phased_waves
    (frequencies amplitudes phases : WaveIndex → ℝ)
    (inputs : DataIndex → ℝ)
    (point : DataIndex) :
    GET_WAVE_PREDICT frequencies inputs
        (GET_WAVE_WEIGHTS amplitudes phases) point
      = GET_PHASED_WAVES frequencies amplitudes phases (inputs point) := by
  show ∑ wave, (amplitudes wave * Real.cos (phases wave)
        * Real.sin (frequencies wave * inputs point)
      + amplitudes wave * Real.sin (phases wave)
        * Real.cos (frequencies wave * inputs point)) = _
  refine Finset.sum_congr rfl (fun wave _ => ?_)
  rw [Real.sin_add]
  ring

/-- **The loss of the phased waves is the loss of the linear model**, and the
decay on the amplitudes is the decay on its weights. -/
theorem the_loss_of_the_phased_waves_is_the_loss_of_the_linear_model
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (decay : ℝ)
    (amplitudes phases : WaveIndex → ℝ) :
    GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
      = GET_DECAYED_LOSS (GET_WAVE_PREDICT frequencies inputs)
          (WithLp.toLp 2 labels) decay
          (GET_WAVE_WEIGHTS amplitudes phases) := by
  unfold GET_PHASED_LOSS GET_DECAYED_LOSS
  rw [EuclideanSpace.real_norm_sq_eq, EuclideanSpace.real_norm_sq_eq,
    Fintype.sum_sum_type, ← Finset.sum_add_distrib]
  congr 1
  · refine Finset.sum_congr rfl (fun point _ => ?_)
    rw [PiLp.sub_apply,
      the_linear_model_in_sines_and_cosines_draws_the_phased_waves]
  · congr 1
    refine Finset.sum_congr rfl (fun wave _ => ?_)
    simp only [GET_WAVE_WEIGHTS, Sum.elim_inl, Sum.elim_inr, mul_pow]
    rw [← mul_add, Real.cos_sq_add_sin_sq, mul_one]

/-- Every choice of sine and cosine weights comes from some amplitudes and
phases. -/
theorem every_pair_of_sine_and_cosine_weights_is_an_amplitude_and_a_phase
    (weights : EuclideanSpace ℝ (WaveIndex ⊕ WaveIndex)) :
    ∃ amplitudes phases : WaveIndex → ℝ,
      GET_WAVE_WEIGHTS amplitudes phases = weights := by
  let as_complex : WaveIndex → ℂ := fun wave =>
    ⟨weights (Sum.inl wave), weights (Sum.inr wave)⟩
  refine ⟨fun wave => ‖as_complex wave‖,
    fun wave => Complex.arg (as_complex wave), ?_⟩
  ext index
  cases index with
  | inl wave =>
    exact Complex.norm_mul_cos_arg (as_complex wave)
  | inr wave =>
    exact Complex.norm_mul_sin_arg (as_complex wave)

/-- The best amplitudes and phases are a fit of the linear model. -/
theorem the_best_amplitudes_and_phases_are_a_fit_of_the_linear_model
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (decay : ℝ)
    (amplitudes phases : WaveIndex → ℝ)
    (is_best : ∀ other_amplitudes other_phases,
      GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        ≤ GET_PHASED_LOSS frequencies inputs labels decay
            other_amplitudes other_phases) :
    IS_A_DECAYED_FIT (GET_WAVE_PREDICT frequencies inputs)
      (WithLp.toLp 2 labels) decay
      (GET_WAVE_WEIGHTS amplitudes phases) := by
  apply weights_with_the_least_decayed_loss_are_a_fit
  intro weights
  obtain ⟨other_amplitudes, other_phases, rfl⟩ :=
    every_pair_of_sine_and_cosine_weights_is_an_amplitude_and_a_phase weights
  have := is_best other_amplitudes other_phases
  rwa [the_loss_of_the_phased_waves_is_the_loss_of_the_linear_model,
    the_loss_of_the_phased_waves_is_the_loss_of_the_linear_model] at this

/-- **Forgetting.** Moving the best amplitudes and phases anywhere else costs
exactly the move cost of the change in the sine and cosine weights: the squared
change of the curve on the data, plus the decay times the squared change. -/
theorem moving_the_best_waves_costs_the_move_cost_of_their_change
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (decay : ℝ)
    (amplitudes phases : WaveIndex → ℝ)
    (is_best : ∀ other_amplitudes other_phases,
      GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        ≤ GET_PHASED_LOSS frequencies inputs labels decay
            other_amplitudes other_phases)
    (new_amplitudes new_phases : WaveIndex → ℝ) :
    let change := GET_WAVE_WEIGHTS new_amplitudes new_phases
      - GET_WAVE_WEIGHTS amplitudes phases
    GET_PHASED_LOSS frequencies inputs labels decay new_amplitudes new_phases
      = GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        + GET_MOVE_COST (GET_WAVE_PREDICT frequencies inputs) decay change := by
  intro change
  have fit := the_best_amplitudes_and_phases_are_a_fit_of_the_linear_model
    frequencies inputs labels decay amplitudes phases is_best
  have moved := the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost
    _ _ decay _ change fit
  rw [show GET_WAVE_WEIGHTS amplitudes phases + change
      = GET_WAVE_WEIGHTS new_amplitudes new_phases from by
    simp [change]] at moved
  simpa only [the_loss_of_the_phased_waves_is_the_loss_of_the_linear_model]
    using moved

/-- **Pruning one wave** of the best model, by setting its amplitude to zero,
costs its amplitude squared times what one unit of that wave costs. -/
theorem pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (decay : ℝ)
    (amplitudes phases : WaveIndex → ℝ)
    (is_best : ∀ other_amplitudes other_phases,
      GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        ≤ GET_PHASED_LOSS frequencies inputs labels decay
            other_amplitudes other_phases)
    (pruned_wave : WaveIndex) :
    let pruned_amplitudes := Function.update amplitudes pruned_wave 0
    let cost_of_the_unit_wave :=
      (∑ point, Real.sin (frequencies pruned_wave * inputs point
          + phases pruned_wave) ^ 2) + decay
    GET_PHASED_LOSS frequencies inputs labels decay pruned_amplitudes phases
      = GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        + amplitudes pruned_wave ^ 2 * cost_of_the_unit_wave := by
  intro pruned_amplitudes cost_of_the_unit_wave
  rw [moving_the_best_waves_costs_the_move_cost_of_their_change
    frequencies inputs labels decay amplitudes phases is_best]
  congr 1
  set change := GET_WAVE_WEIGHTS pruned_amplitudes phases
    - GET_WAVE_WEIGHTS amplitudes phases with change_def
  have change_at_sine : ∀ wave, change (Sum.inl wave)
      = if wave = pruned_wave
        then -(amplitudes pruned_wave * Real.cos (phases pruned_wave))
        else 0 := by
    intro wave
    by_cases same : wave = pruned_wave
    · subst same
      simp [change_def, GET_WAVE_WEIGHTS, pruned_amplitudes]
    · simp [change_def, GET_WAVE_WEIGHTS, pruned_amplitudes, same]
  have change_at_cosine : ∀ wave, change (Sum.inr wave)
      = if wave = pruned_wave
        then -(amplitudes pruned_wave * Real.sin (phases pruned_wave))
        else 0 := by
    intro wave
    by_cases same : wave = pruned_wave
    · subst same
      simp [change_def, GET_WAVE_WEIGHTS, pruned_amplitudes]
    · simp [change_def, GET_WAVE_WEIGHTS, pruned_amplitudes, same]
  have change_on_the_data : ∀ point,
      GET_WAVE_PREDICT frequencies inputs change point
        = -(amplitudes pruned_wave * Real.sin
            (frequencies pruned_wave * inputs point + phases pruned_wave)) := by
    intro point
    show ∑ wave, (change (Sum.inl wave)
          * Real.sin (frequencies wave * inputs point)
        + change (Sum.inr wave)
          * Real.cos (frequencies wave * inputs point)) = _
    rw [Finset.sum_eq_single pruned_wave
      (fun wave _ different => by
        simp [change_at_sine, change_at_cosine, different])
      (fun missing => absurd (Finset.mem_univ _) missing),
      change_at_sine, change_at_cosine, if_pos rfl, if_pos rfl, Real.sin_add]
    ring
  have change_length :
      ‖change‖ ^ 2 = amplitudes pruned_wave ^ 2 := by
    rw [EuclideanSpace.real_norm_sq_eq, Fintype.sum_sum_type]
    simp only [change_at_sine, change_at_cosine, ite_pow, neg_sq, ne_eq,
      OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, Finset.sum_ite_eq',
      Finset.mem_univ, if_true, mul_pow]
    rw [← mul_add, Real.cos_sq_add_sin_sq, mul_one]
  unfold GET_MOVE_COST
  rw [change_length, EuclideanSpace.real_norm_sq_eq]
  simp only [change_on_the_data, neg_sq, mul_pow, cost_of_the_unit_wave,
    ← Finset.mul_sum]
  ring

/-- **Weight decay.** The best waves under the smaller decay have amplitudes at
least as large, counted as the sum of their squares. -/
theorem less_decay_on_the_amplitudes_gives_amplitudes_at_least_as_large
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (small_decay large_decay : ℝ)
    (less_decay : small_decay < large_decay)
    (small_amplitudes small_phases large_amplitudes large_phases : WaveIndex → ℝ)
    (small_is_best : ∀ amplitudes phases,
      GET_PHASED_LOSS frequencies inputs labels small_decay
          small_amplitudes small_phases
        ≤ GET_PHASED_LOSS frequencies inputs labels small_decay
            amplitudes phases)
    (large_is_best : ∀ amplitudes phases,
      GET_PHASED_LOSS frequencies inputs labels large_decay
          large_amplitudes large_phases
        ≤ GET_PHASED_LOSS frequencies inputs labels large_decay
            amplitudes phases) :
    ∑ wave, large_amplitudes wave ^ 2 ≤ ∑ wave, small_amplitudes wave ^ 2 := by
  have small_wins := small_is_best large_amplitudes large_phases
  have large_wins := large_is_best small_amplitudes small_phases
  unfold GET_PHASED_LOSS at small_wins large_wins
  nlinarith [small_wins, large_wins]

end SquigglyLine.PhasedWaves
