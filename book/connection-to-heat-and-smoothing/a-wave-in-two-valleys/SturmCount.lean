/-
The wave in a smooth landscape: how many zeros it has, and how far apart they are.

The wave solves `-wave'' / 2 + potential × wave = energy × wave`, which is
`wave'' = -q × wave` with `q = 2 × (energy - potential)`, and it is zero at two walls.
The potential is any continuous function. These are Sturm's two classical theorems.

The plain English of the proofs.

* **The angle.** Look at the point `(slope, wave)` in the plane and follow its angle
  `θ` (the Prüfer angle). It obeys `θ' = cos² θ + q × sin² θ`, an equation of its own.
  The wave is zero exactly where the angle is a multiple of `π`.
* **The angle crosses a multiple of `π` only upwards.** There `sin θ = 0`, so `θ' = 1`.
  So the number of zeros between the walls is the number of multiples of `π` that the
  angle passes.
* **A higher energy turns the angle further.** `θ'` grows with `q`, so the angle at the
  far wall grows with the energy, strictly, and continuously.
* **So the zeros count the energies below.** An energy at which the wave fits between
  the walls is one where the angle arrives at a multiple of `π`. Below a very low
  energy the angle never reaches `π / 2`. As the energy rises the angle at the far wall
  passes `π, 2π, 3π, ...` once each, in order. So a wave with `n` zeros has exactly `n`
  energies below its own: the `n`-th wave, counted from 0, has `n` zeros.
* **How far apart two zeros are.** Stretch the line by the frequency `k`. If
  `k² ≤ q` then the angle turns at least as fast as 1, so the half turn from one zero
  to the next takes at most `π / k`. If `q ≤ k²` it takes at least `π / k`.
-/
import Mathlib.Tactic
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Analysis.ODE.Gronwall
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

namespace SquigglyLine

namespace FalseVacuum

open Set Real

/-- `wave` and its `slope` solve `wave'' = -bending × wave` between the two walls. -/
def SOLVES_BETWEEN (bending : ℝ → ℝ) (a b : ℝ) (wave slope : ℝ → ℝ) : Prop :=
  ∀ x ∈ Icc a b, HasDerivWithinAt wave (slope x) (Icc a b) x
    ∧ HasDerivWithinAt slope (-(bending x) * wave x) (Icc a b) x

/-- The angle of the point `(slope, wave)`, started at 0 on the left wall (Prüfer). -/
def IS_THE_ANGLE (bending : ℝ → ℝ) (a b : ℝ) (angle : ℝ → ℝ) : Prop :=
  angle a = 0 ∧ ∀ x ∈ Icc a b,
    HasDerivWithinAt angle (cos (angle x) ^ 2 + bending x * sin (angle x) ^ 2) (Icc a b) x

/-- The wave with this energy fits between the two walls (an eigenvalue). -/
def IS_AN_ENERGY_OF (potential : ℝ → ℝ) (a b energy : ℝ) : Prop :=
  ∃ wave slope : ℝ → ℝ, SOLVES_BETWEEN (fun x => 2 * (energy - potential x)) a b wave slope
    ∧ wave a = 0 ∧ wave b = 0 ∧ slope a ≠ 0

section Angle

variable {a b : ℝ}

lemma right_derivative_of_wall_derivative {f : ℝ → ℝ} {f' x : ℝ}
    (h : HasDerivWithinAt f f' (Icc a b) x) (hx : x ∈ Ico a b) :
    HasDerivWithinAt f f' (Ici x) x :=
  h.mono_of_mem_nhdsWithin (Icc_mem_nhdsGE_of_mem hx)

lemma sin_sq_moves_slower_than_its_argument (x y : ℝ) :
    |sin x ^ 2 - sin y ^ 2| ≤ |x - y| := by
  have h : sin x ^ 2 - sin y ^ 2 = sin (x + y) * sin (x - y) := by
    rw [sin_add, sin_sub]
    linear_combination (-(sin x ^ 2)) * (sin_sq_add_cos_sq y) + (sin y ^ 2) * (sin_sq_add_cos_sq x)
  rw [h, abs_mul]
  calc |sin (x + y)| * |sin (x - y)| ≤ 1 * |x - y| :=
        mul_le_mul (abs_sin_le_one _) abs_sin_le_abs (abs_nonneg _) zero_le_one
    _ = |x - y| := one_mul _

lemma angle_is_continuous {q θ : ℝ → ℝ} (h : IS_THE_ANGLE q a b θ) : ContinuousOn θ (Icc a b) :=
  fun x hx => (h.2 x hx).continuousWithinAt

/-- If one bending is at most the other plus `δ`, its angle stays at most a little ahead. -/
lemma angle_comparison {q₁ q₂ θ₁ θ₂ : ℝ → ℝ} {δ K : ℝ} (δ_nonneg : 0 ≤ δ)
    (hK : ∀ x ∈ Icc a b, |q₁ x - 1| ≤ K)
    (start : θ₁ a ≤ θ₂ a)
    (h₁ : ∀ x ∈ Icc a b,
      HasDerivWithinAt θ₁ (cos (θ₁ x) ^ 2 + q₁ x * sin (θ₁ x) ^ 2) (Icc a b) x)
    (h₂ : ∀ x ∈ Icc a b,
      HasDerivWithinAt θ₂ (cos (θ₂ x) ^ 2 + q₂ x * sin (θ₂ x) ^ 2) (Icc a b) x)
    (close : ∀ x ∈ Icc a b, q₁ x ≤ q₂ x + δ) :
    ∀ x ∈ Icc a b, θ₁ x ≤ θ₂ x + δ * exp ((K + 1) * (x - a)) := by
  intro x hx
  have hab : a ≤ b := hx.1.trans hx.2
  have K_nonneg : 0 ≤ K := (abs_nonneg _).trans (hK a ⟨le_rfl, hab⟩)
  have with_room : ∀ ε : ℝ, 0 < ε → θ₁ x ≤ θ₂ x + (δ + ε) * exp ((K + 1) * (x - a)) := by
    intro ε ε_pos
    have room : ∀ y, HasDerivAt (fun z => (δ + ε) * exp ((K + 1) * (z - a)))
        ((δ + ε) * (exp ((K + 1) * (y - a)) * (K + 1))) y := by
      intro y
      have inner : HasDerivAt (fun z => (K + 1) * (z - a)) (K + 1) y := by
        simpa using ((hasDerivAt_id y).sub_const a).const_mul (K + 1)
      exact inner.exp.const_mul (δ + ε)
    refine image_le_of_deriv_right_lt_deriv_boundary'
      (f := θ₁) (f' := fun y => cos (θ₁ y) ^ 2 + q₁ y * sin (θ₁ y) ^ 2)
      (B := fun y => θ₂ y + (δ + ε) * exp ((K + 1) * (y - a)))
      (B' := fun y => (cos (θ₂ y) ^ 2 + q₂ y * sin (θ₂ y) ^ 2)
        + (δ + ε) * (exp ((K + 1) * (y - a)) * (K + 1)))
      (fun y hy => (h₁ y hy).continuousWithinAt)
      (fun y hy => right_derivative_of_wall_derivative (h₁ y (Ico_subset_Icc_self hy)) hy)
      ?_ ?_ ?_ ?_ hx
    · have : 0 ≤ (δ + ε) * exp ((K + 1) * (a - a)) := by positivity
      linarith
    · exact ContinuousOn.add (fun y hy => (h₂ y hy).continuousWithinAt)
        (fun y _ => (room y).continuousAt.continuousWithinAt)
    · exact fun y hy => (right_derivative_of_wall_derivative (h₂ y (Ico_subset_Icc_self hy)) hy).add
        (room y).hasDerivWithinAt
    · intro y hy contact
      have yI := Ico_subset_Icc_self hy
      have lead : θ₁ y - θ₂ y = (δ + ε) * exp ((K + 1) * (y - a)) := by linarith
      have e_one : 1 ≤ exp ((K + 1) * (y - a)) :=
        one_le_exp (mul_nonneg (by linarith) (by linarith [hy.1]))
      have lead_pos : 0 ≤ θ₁ y - θ₂ y := by rw [lead]; positivity
      have same_bend : (q₁ y - 1) * (sin (θ₁ y) ^ 2 - sin (θ₂ y) ^ 2) ≤ K * (θ₁ y - θ₂ y) := by
        refine (le_abs_self _).trans ?_
        rw [abs_mul]
        have := sin_sq_moves_slower_than_its_argument (θ₁ y) (θ₂ y)
        rw [abs_of_nonneg lead_pos] at this
        exact mul_le_mul (hK y yI) this (abs_nonneg _) K_nonneg
      have other_bend : (q₁ y - q₂ y) * sin (θ₂ y) ^ 2 ≤ δ := by
        have s := sin_sq_le_one (θ₂ y)
        nlinarith [close y yI, sq_nonneg (sin (θ₂ y))]
      have split : cos (θ₁ y) ^ 2 + q₁ y * sin (θ₁ y) ^ 2
          - (cos (θ₂ y) ^ 2 + q₂ y * sin (θ₂ y) ^ 2)
          = (q₁ y - 1) * (sin (θ₁ y) ^ 2 - sin (θ₂ y) ^ 2) + (q₁ y - q₂ y) * sin (θ₂ y) ^ 2 := by
        rw [cos_sq', cos_sq']; ring
      have room_enough : K * (θ₁ y - θ₂ y) + δ < (δ + ε) * (exp ((K + 1) * (y - a)) * (K + 1)) := by
        rw [lead]
        nlinarith [mul_le_mul_of_nonneg_left e_one (by linarith : (0 : ℝ) ≤ δ + ε)]
      linarith
  by_contra h
  push Not at h
  have e_pos := exp_pos ((K + 1) * (x - a))
  have := with_room ((θ₁ x - θ₂ x - δ * exp ((K + 1) * (x - a))) / (2 * exp ((K + 1) * (x - a))))
    (div_pos (by linarith) (by positivity))
  rw [add_mul, div_mul_eq_mul_div, mul_div_mul_right _ _ e_pos.ne'] at this
  linarith

/-- The angle reaches a multiple of `π` once: before it is below, after it is above. -/
lemma angle_crosses_a_multiple_of_pi_only_upwards {q θ : ℝ → ℝ} (h : IS_THE_ANGLE q a b θ)
    {x₀ : ℝ} (hx₀ : x₀ ∈ Icc a b) (zero : sin (θ x₀) = 0) :
    ∀ x ∈ Ioc x₀ b, θ x₀ < θ x := by
  have stays : ∀ x₁ ∈ Icc a b, sin (θ x₁) = 0 → ∀ x ∈ Icc x₁ b, θ x₁ ≤ θ x := by
    intro x₁ h₁ z₁ x hx
    have sub : Icc x₁ b ⊆ Icc a b := Icc_subset_Icc_left h₁.1
    refine image_le_of_deriv_right_lt_deriv_boundary' (f := fun _ => θ x₁) (f' := fun _ => 0)
      (B := θ) (B' := fun y => cos (θ y) ^ 2 + q y * sin (θ y) ^ 2)
      continuousOn_const (fun y _ => hasDerivWithinAt_const _ _ _) le_rfl
      ((angle_is_continuous h).mono sub)
      (fun y hy => right_derivative_of_wall_derivative
        (h.2 y (sub (Ico_subset_Icc_self hy))) ⟨h₁.1.trans hy.1, hy.2⟩) ?_ hx
    intro y _ contact
    have s : sin (θ y) = 0 := by rw [← contact]; exact z₁
    rw [s, cos_sq', s]; norm_num
  intro x hx
  have xI : x ∈ Icc a b := ⟨hx₀.1.trans hx.1.le, hx.2⟩
  refine lt_of_le_of_ne (stays x₀ hx₀ zero x ⟨hx.1.le, hx.2⟩) fun same => ?_
  have flat : ∀ y ∈ Ioo x₀ x, θ y = θ x₀ := by
    intro y hy
    have yI : y ∈ Icc a b := ⟨hx₀.1.trans hy.1.le, hy.2.le.trans hx.2⟩
    have low := stays x₀ hx₀ zero y ⟨hy.1.le, yI.2⟩
    refine le_antisymm ?_ low
    by_contra high
    push Not at high
    -- between `y` and `x` the angle comes down through `θ x₀` again, which it cannot
    have sub : Icc y x ⊆ Icc a b := Icc_subset_Icc yI.1 hx.2
    have := image_le_of_deriv_right_lt_deriv_boundary' (f := fun _ => θ x₀) (f' := fun _ => 0)
      (B := θ) (B' := fun t => cos (θ t) ^ 2 + q t * sin (θ t) ^ 2) (a := y) (b := x)
      continuousOn_const (fun t _ => hasDerivWithinAt_const _ _ _) high.le
      ((angle_is_continuous h).mono sub)
      (fun t ht => right_derivative_of_wall_derivative
        (h.2 t (sub (Ico_subset_Icc_self ht))) ⟨yI.1.trans ht.1, ht.2.trans_le hx.2⟩)
      (fun t _ contact => by
        have s : sin (θ t) = 0 := by rw [← contact]; exact zero
        rw [s, cos_sq', s]; norm_num)
    -- strictness: the fence argument with the boundary moved down by half the excess
    have gap : 0 < θ y - θ x₀ := sub_pos.2 high
    have lift : θ x₀ < θ x := by
      obtain ⟨c, hc, hcθ⟩ : ∃ c ∈ Icc y x, IsMinOn θ (Icc y x) c :=
        (isCompact_Icc.exists_isMinOn (nonempty_Icc.2 hy.2.le)
          ((angle_is_continuous h).mono sub))
      have cI := sub hc
      have c_low : θ x₀ ≤ θ c := this hc
      rcases c_low.lt_or_eq with lt | eq
      · exact lt.trans_le (hcθ ⟨hy.2.le, le_rfl⟩)
      · exfalso
        have c_gt : y < c := lt_of_le_of_ne hc.1 fun e => by rw [← e] at eq; exact high.ne eq
        have s : sin (θ c) = 0 := by rw [← eq]; exact zero
        have d : HasDerivWithinAt θ 1 (Icc y c) c := by
          have := (h.2 c cI).mono (Icc_subset_Icc yI.1 cI.2)
          rwa [s, cos_sq', s, show (1 : ℝ) - 0 ^ 2 + q c * 0 ^ 2 = 1 by ring] at this
        have m : IsLocalMinOn θ (Icc y c) c :=
          (hcθ.of_subset (Icc_subset_Icc_right hc.2)).isLocalMinOn
        have dir : (y - c) ∈ posTangentConeAt (Icc y c) c :=
          sub_mem_posTangentConeAt_of_segment_subset
            (by rw [segment_symm, segment_eq_Icc c_gt.le])
        have := m.hasFDerivWithinAt_nonneg d.hasFDerivWithinAt dir
        simp at this
        linarith
    exact lift.ne same
  -- the angle cannot be level: its slope there is 1
  set y := (x₀ + x) / 2 with hy
  have y_in : y ∈ Ioo x₀ x := ⟨by rw [hy]; linarith [hx.1], by rw [hy]; linarith [hx.1]⟩
  have nhd : Ioo x₀ x ∈ nhds y := Ioo_mem_nhds y_in.1 y_in.2
  have inside : Icc a b ∈ nhds y :=
    Filter.mem_of_superset nhd fun t ht => ⟨hx₀.1.trans ht.1.le, ht.2.le.trans hx.2⟩
  have yI : y ∈ Icc a b := mem_of_mem_nhds inside
  have d1 := (h.2 y yI).hasDerivAt inside
  have s : sin (θ y) = 0 := by rw [flat y y_in]; exact zero
  have d0 : HasDerivAt θ 0 y :=
    (hasDerivAt_const y (θ x₀)).congr_of_eventuallyEq (Filter.eventually_of_mem nhd flat)
  have := d1.unique d0
  rw [s, cos_sq', s] at this
  norm_num at this

/-- The zeros of the angle's sine between the walls are counted by the angle at the far wall. -/
lemma angle_counts_the_zeros {q θ : ℝ → ℝ} (hab : a < b) (h : IS_THE_ANGLE q a b θ) {k : ℕ}
    (low : k * π < θ b) (high : θ b ≤ (k + 1) * π) :
    {x ∈ Ioo a b | sin (θ x) = 0}.Finite ∧ {x ∈ Ioo a b | sin (θ x) = 0}.ncard = k := by
  have cont := angle_is_continuous h
  have aI : a ∈ Icc a b := ⟨le_rfl, hab.le⟩
  have start : sin (θ a) = 0 := by rw [h.1, sin_zero]
  have positive : ∀ x ∈ Ioc a b, 0 < θ x := by
    intro x hx
    have := angle_crosses_a_multiple_of_pi_only_upwards h aI start x hx
    rwa [h.1] at this
  have rising : StrictMonoOn θ {x ∈ Ioo a b | sin (θ x) = 0} := by
    intro x hx y hy xy
    exact angle_crosses_a_multiple_of_pi_only_upwards h (Ioo_subset_Icc_self hx.1) hx.2 y
      ⟨xy, hy.1.2.le⟩
  have image : θ '' {x ∈ Ioo a b | sin (θ x) = 0}
      = (fun j : ℕ => (j : ℝ) * π) '' Ioc 0 k := by
    apply Set.Subset.antisymm
    · rintro _ ⟨x, ⟨hx, sx⟩, rfl⟩
      obtain ⟨n, hn⟩ := sin_eq_zero_iff.1 sx
      have pos := positive x ⟨hx.1, hx.2.le⟩
      have below : θ x < θ b :=
        angle_crosses_a_multiple_of_pi_only_upwards h (Ioo_subset_Icc_self hx) sx b ⟨hx.2, le_rfl⟩
      have n_pos : (0 : ℤ) < n := by
        have : (0 : ℝ) < n := pos_of_mul_pos_left (hn ▸ pos) pi_pos.le
        exact_mod_cast this
      have n_le : n < (k : ℤ) + 1 := by
        have : (n : ℝ) < (k : ℝ) + 1 :=
          lt_of_mul_lt_mul_right (hn ▸ below.trans_le high) pi_pos.le
        exact_mod_cast this
      refine ⟨n.toNat, ⟨by omega, by omega⟩, ?_⟩
      have : ((n.toNat : ℕ) : ℝ) = (n : ℝ) := by
        exact_mod_cast Int.toNat_of_nonneg n_pos.le
      simp only [this, hn]
    · rintro _ ⟨j, ⟨j_pos, j_le⟩, rfl⟩
      have j_one : (1 : ℝ) ≤ j := by exact_mod_cast j_pos
      have j_k : (j : ℝ) ≤ k := by exact_mod_cast j_le
      have below : (j : ℝ) * π < θ b := (mul_le_mul_of_nonneg_right j_k pi_pos.le).trans_lt low
      have above : θ a < (j : ℝ) * π := by rw [h.1]; exact mul_pos (by linarith) pi_pos
      obtain ⟨x, hx, value⟩ := intermediate_value_Ioo hab.le cont ⟨above, below⟩
      exact ⟨x, ⟨hx, by rw [value]; exact sin_nat_mul_pi j⟩, value⟩
  have finite : {x ∈ Ioo a b | sin (θ x) = 0}.Finite :=
    Set.Finite.of_finite_image (image ▸ (finite_Ioc 0 k).image _) rising.injOn
  refine ⟨finite, ?_⟩
  rw [← rising.injOn.ncard_image, image,
    Set.ncard_image_of_injective _ (fun x y e => by
      exact_mod_cast mul_right_cancel₀ pi_pos.ne' e),
    ← Finset.coe_Ioc, Set.ncard_coe_finset, Nat.card_Ioc, Nat.sub_zero]

/-- The wave and the angle belong together: they are zero at the same places. -/
lemma wave_is_zero_where_the_angle_says {q θ wave slope : ℝ → ℝ} (hab : a < b)
    (q_cont : ContinuousOn q (Icc a b)) (h : IS_THE_ANGLE q a b θ)
    (s : SOLVES_BETWEEN q a b wave slope) (start : wave a = 0) (kick : slope a ≠ 0) :
    ∀ x ∈ Icc a b, wave x = 0 ↔ sin (θ x) = 0 := by
  have cont := angle_is_continuous h
  obtain ⟨K, hK⟩ : ∃ K, ∀ x ∈ Icc a b, ‖1 - q x‖ ≤ K :=
    isCompact_Icc.exists_bound_of_continuousOn (continuousOn_const.sub q_cont)
  have K_nonneg : 0 ≤ K := (norm_nonneg _).trans (hK a ⟨le_rfl, hab.le⟩)
  -- `across` is the part of `(slope, wave)` at right angles to the angle. It stays 0.
  set across : ℝ → ℝ := fun x => wave x * cos (θ x) - slope x * sin (θ x) with across_def
  have across_slope : ∀ x ∈ Icc a b, HasDerivWithinAt across
      (-((1 - q x) * (sin (θ x) * cos (θ x))) * across x) (Icc a b) x := by
    intro x hx
    have d := ((s x hx).1.mul (h.2 x hx).cos).sub ((s x hx).2.mul (h.2 x hx).sin)
    refine d.congr_deriv ?_
    have one := sin_sq_add_cos_sq (θ x)
    simp only [across_def]
    linear_combination
      (-(slope x * cos (θ x)) - q x * wave x * sin (θ x)) * one
  have across_zero : ∀ x ∈ Icc a b, across x = 0 := by
    refine eq_zero_of_abs_deriv_le_mul_abs_self_of_eq_zero_right
      (f' := fun x => -((1 - q x) * (sin (θ x) * cos (θ x))) * across x) (K := K)
      (fun x hx => (across_slope x hx).continuousWithinAt)
      (fun x hx => right_derivative_of_wall_derivative
        (across_slope x (Ico_subset_Icc_self hx)) hx)
      (by simp [across_def, start, h.1]) fun x hx => ?_
    rw [norm_mul, norm_neg, norm_mul]
    refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
    calc ‖1 - q x‖ * ‖sin (θ x) * cos (θ x)‖ ≤ K * 1 := by
          refine mul_le_mul (hK x (Ico_subset_Icc_self hx)) ?_ (norm_nonneg _) K_nonneg
          rw [norm_mul]
          exact mul_le_one₀ (abs_sin_le_one _) (norm_nonneg _) (abs_cos_le_one _)
      _ = K := mul_one K
  -- the wave and its slope are never zero together
  set size : ℝ → ℝ := fun x => (wave x ^ 2 + slope x ^ 2) * exp ((K + 1) * x) with size_def
  have size_slope : ∀ x ∈ Icc a b, HasDerivWithinAt size
      ((2 * wave x * slope x * (1 - q x) + (K + 1) * (wave x ^ 2 + slope x ^ 2))
        * exp ((K + 1) * x)) (Icc a b) x := by
    intro x hx
    have e : HasDerivWithinAt (fun y => exp ((K + 1) * y)) (exp ((K + 1) * x) * (K + 1))
        (Icc a b) x := by
      simpa using ((hasDerivWithinAt_id x (Icc a b)).const_mul (K + 1)).exp
    refine ((((s x hx).1.pow 2).add ((s x hx).2.pow 2)).mul e).congr_deriv ?_
    simp only [Pi.add_apply, Pi.pow_apply]
    push_cast
    ring
  have size_grows : MonotoneOn size (Icc a b) := by
    refine monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc a b)
      (f' := fun x => (2 * wave x * slope x * (1 - q x) + (K + 1) * (wave x ^ 2 + slope x ^ 2))
        * exp ((K + 1) * x))
      (fun x hx => (size_slope x hx).continuousWithinAt)
      (fun x hx => (size_slope x (interior_subset hx)).mono interior_subset) fun x hx => ?_
    refine mul_nonneg ?_ (exp_pos _).le
    have bound := abs_le.1 (hK x (interior_subset hx))
    have p := sq_nonneg (wave x + slope x)
    have m := sq_nonneg (wave x - slope x)
    nlinarith [mul_nonneg (sub_nonneg.2 bound.2) p, mul_nonneg (by linarith [bound.1] : 0 ≤ K + (1 - q x)) m]
  have alive : ∀ x ∈ Icc a b, wave x = 0 → slope x ≠ 0 := by
    intro x hx w0 s0
    have at_wall : 0 < size a := by
      simp only [size_def, start]
      have : 0 < slope a ^ 2 := lt_of_le_of_ne (sq_nonneg _) (Ne.symm (pow_ne_zero 2 kick))
      exact mul_pos (by linarith [sq_nonneg (0 : ℝ)]) (exp_pos _)
    have := size_grows ⟨le_rfl, hab.le⟩ hx hx.1
    have zero : size x = 0 := by simp [size_def, w0, s0]
    linarith
  intro x hx
  have a0 := across_zero x hx
  simp only [across_def] at a0
  constructor
  · intro w0
    rw [w0, zero_mul, zero_sub, neg_eq_zero, mul_eq_zero] at a0
    exact a0.resolve_left (alive x hx w0)
  · intro s0
    rw [s0, mul_zero, sub_zero, mul_eq_zero] at a0
    refine a0.resolve_right fun c0 => ?_
    have := sin_sq_add_cos_sq (θ x)
    rw [s0, c0] at this
    norm_num at this

/-- Every continuous bending has an angle between the walls. -/
lemma there_is_an_angle {q : ℝ → ℝ} (hab : a < b) (q_cont : ContinuousOn q (Icc a b)) :
    ∃ θ, IS_THE_ANGLE q a b θ := by
  obtain ⟨M, hM⟩ : ∃ M, ∀ x ∈ Icc a b, ‖q x‖ ≤ M :=
    isCompact_Icc.exists_bound_of_continuousOn q_cont
  have M_nonneg : 0 ≤ M := (norm_nonneg _).trans (hM a ⟨le_rfl, hab.le⟩)
  set field : ℝ → ℝ → ℝ := fun x θ => cos θ ^ 2 + q x * sin θ ^ 2 with field_def
  set L : NNReal := ⟨1 + M, by linarith⟩ with L_def
  set R : NNReal := ⟨(1 + M) * (b - a), mul_nonneg (by linarith) (by linarith)⟩ with R_def
  have picard : IsPicardLindelof field (tmin := a) (tmax := b) ⟨a, le_rfl, hab.le⟩ (0 : ℝ)
      R 0 L L := by
    constructor
    · intro x hx
      refine LipschitzOnWith.of_dist_le_mul fun y _ z _ => ?_
      rw [Real.dist_eq, Real.dist_eq]
      have split : field x y - field x z = (q x - 1) * (sin y ^ 2 - sin z ^ 2) := by
        simp only [field_def]; rw [cos_sq', cos_sq']; ring
      rw [split, abs_mul]
      refine mul_le_mul ?_ (sin_sq_moves_slower_than_its_argument y z) (abs_nonneg _) L.2
      have := hM x hx
      rw [Real.norm_eq_abs] at this
      calc |q x - 1| ≤ |q x| + |(1 : ℝ)| := abs_sub _ _
        _ ≤ 1 + M := by rw [abs_one]; linarith
    · exact fun θ _ => continuousOn_const.add (q_cont.mul continuousOn_const)
    · intro x hx θ _
      have c := cos_sq_add_sin_sq θ
      have := hM x hx
      rw [Real.norm_eq_abs] at this ⊢
      calc |field x θ| ≤ |cos θ ^ 2| + |q x * sin θ ^ 2| := abs_add_le _ _
        _ ≤ 1 + M := by
          rw [abs_mul, abs_of_nonneg (sq_nonneg (cos θ)), abs_of_nonneg (sq_nonneg (sin θ))]
          exact add_le_add (cos_sq_le_one θ)
            (le_trans (mul_le_of_le_one_right (abs_nonneg _) (sin_sq_le_one θ)) this)
    · change (1 + M) * max (b - a) (a - a) ≤ (1 + M) * (b - a) - 0
      rw [sub_self, max_eq_left (by linarith : (0 : ℝ) ≤ b - a), sub_zero]
  obtain ⟨θ, θ_start, θ_slope⟩ := picard.exists_eq_forall_mem_Icc_hasDerivWithinAt₀
  exact ⟨θ, θ_start, θ_slope⟩

/-- A wave built from the angle, so that an angle that arrives at a multiple of `π` is an energy. -/
lemma there_is_a_wave_with_this_angle {q θ : ℝ → ℝ} (hab : a < b)
    (q_cont : ContinuousOn q (Icc a b)) (h : IS_THE_ANGLE q a b θ) :
    ∃ wave slope : ℝ → ℝ, SOLVES_BETWEEN q a b wave slope ∧ wave a = 0 ∧ slope a ≠ 0
      ∧ ∀ x, sin (θ x) = 0 → wave x = 0 := by
  have cont := angle_is_continuous h
  set c : ℝ → ℝ := fun x => (1 - q x) * (sin (θ x) * cos (θ x)) with c_def
  have c_cont : ContinuousOn c (Icc a b) :=
    (continuousOn_const.sub q_cont).mul
      ((continuous_sin.comp_continuousOn cont).mul (continuous_cos.comp_continuousOn cont))
  set everywhere : ℝ → ℝ := IccExtend hab.le ((Icc a b).domRestrict c) with everywhere_def
  have everywhere_cont : Continuous everywhere := c_cont.domRestrict.Icc_extend'
  set G : ℝ → ℝ := fun x => ∫ t in a..x, everywhere t with G_def
  have G_slope : ∀ x ∈ Icc a b, HasDerivWithinAt G (c x) (Icc a b) x := by
    intro x hx
    have d := (everywhere_cont.integral_hasStrictDerivAt a x).hasDerivAt
    have same : everywhere x = c x := by
      rw [everywhere_def, IccExtend_of_mem hab.le _ hx]; rfl
    rw [same] at d
    exact d.hasDerivWithinAt
  refine ⟨fun x => sin (θ x) * exp (G x), fun x => cos (θ x) * exp (G x), fun x hx => ⟨?_, ?_⟩,
    ?_, ?_, fun x s0 => by simp [s0]⟩
  · refine ((h.2 x hx).sin.mul (G_slope x hx).exp).congr_deriv ?_
    have one := sin_sq_add_cos_sq (θ x)
    simp only [c_def]
    linear_combination (cos (θ x) * exp (G x)) * one
  · refine ((h.2 x hx).cos.mul (G_slope x hx).exp).congr_deriv ?_
    have one := sin_sq_add_cos_sq (θ x)
    simp only [c_def]
    linear_combination (-(q x) * sin (θ x) * exp (G x)) * one
  · simp [h.1]
  · simp [h.1, exp_ne_zero]

end Angle

/-- **The oscillation theorem of Sturm.** A wave between two walls in any continuous
landscape has as many zeros as there are energies below its own. -/
theorem a_wave_between_two_walls_has_as_many_zeros_as_there_are_energies_below_it
    (potential : ℝ → ℝ) (potential_is_continuous : Continuous potential)
    (left_wall right_wall energy : ℝ) (the_walls_are_apart : left_wall < right_wall)
    (wave slope : ℝ → ℝ)
    (wave_solves : SOLVES_BETWEEN (fun x => 2 * (energy - potential x))
      left_wall right_wall wave slope)
    (zero_at_the_left_wall : wave left_wall = 0)
    (zero_at_the_right_wall : wave right_wall = 0)
    (the_wave_is_not_nothing : slope left_wall ≠ 0) :
    let zeros := {x ∈ Ioo left_wall right_wall | wave x = 0}
    let energies_below := {lower | lower < energy
      ∧ IS_AN_ENERGY_OF potential left_wall right_wall lower}
    zeros.Finite ∧ energies_below.Finite ∧ zeros.ncard = energies_below.ncard := by
  intro zeros energies_below
  set a := left_wall with a_def
  set b := right_wall with b_def
  have hab := the_walls_are_apart
  have aI : a ∈ Icc a b := ⟨le_rfl, hab.le⟩
  have bI : b ∈ Icc a b := ⟨hab.le, le_rfl⟩
  have q_cont : ∀ E : ℝ, ContinuousOn (fun x => 2 * (E - potential x)) (Icc a b) :=
    fun E => (continuous_const.mul
      (continuous_const.sub potential_is_continuous)).continuousOn
  choose θ hθ using fun E : ℝ => there_is_an_angle (a := a) (b := b) hab (q_cont E)
  have end_positive : ∀ E, 0 < θ E b := by
    intro E
    have start : sin (θ E a) = 0 := by rw [(hθ E).1, sin_zero]
    have := angle_crosses_a_multiple_of_pi_only_upwards (hθ E) aI start b ⟨hab, le_rfl⟩
    rwa [(hθ E).1] at this
  obtain ⟨M, hM⟩ : ∃ M, ∀ x ∈ Icc a b, ‖potential x‖ ≤ M :=
    isCompact_Icc.exists_bound_of_continuousOn potential_is_continuous.continuousOn
  have M_bound : ∀ x ∈ Icc a b, |potential x| ≤ M := fun x hx => by
    rw [← Real.norm_eq_abs]; exact hM x hx
  have M_nonneg : 0 ≤ M := (abs_nonneg _).trans (M_bound a aI)
  -- a higher energy turns the angle further, never less
  have bound_K : ∀ E B : ℝ, |E| ≤ B → ∀ x ∈ Icc a b,
      |2 * (E - potential x) - 1| ≤ 2 * (B + M) + 1 := by
    intro E B hE x hx
    have p := abs_le.1 (M_bound x hx)
    have e := abs_le.1 hE
    rw [abs_le]; constructor <;> linarith
  have ahead : ∀ E₁ E₂ : ℝ, E₁ ≤ E₂ → ∀ x ∈ Icc a b, θ E₁ x ≤ θ E₂ x := by
    intro E₁ E₂ le x hx
    have := angle_comparison (a := a) (b := b) (q₁ := fun x => 2 * (E₁ - potential x))
      (q₂ := fun x => 2 * (E₂ - potential x)) (θ₁ := θ E₁) (θ₂ := θ E₂) (δ := 0)
      le_rfl (bound_K E₁ |E₁| le_rfl) (by rw [(hθ E₁).1, (hθ E₂).1]) (hθ E₁).2 (hθ E₂).2
      (fun y _ => by linarith) x hx
    simpa using this
  -- and strictly more, at a far wall where the lower one arrives at a multiple of π
  have strictly : ∀ E₁ E₂ : ℝ, E₁ < E₂ → sin (θ E₁ b) = 0 ∨ sin (θ E₂ b) = 0 →
      θ E₁ b < θ E₂ b := by
    intro E₁ E₂ lt zero_somewhere
    refine lt_of_le_of_ne (ahead E₁ E₂ lt.le b bI) fun same => ?_
    have s1 : sin (θ E₁ b) = 0 := by
      rcases zero_somewhere with s | s
      · exact s
      · rw [same]; exact s
    set d : ℝ → ℝ := fun x => θ E₁ x - θ E₂ x with d_def
    set K : ℝ := 2 * (|E₁| + M) + 1 with K_def
    have K_nonneg : 0 ≤ K := by
      have := abs_nonneg E₁; rw [K_def]; linarith
    have d_slope : ∀ x ∈ Icc a b, HasDerivWithinAt (fun y => d y * exp (K * y))
        (((cos (θ E₁ x) ^ 2 + 2 * (E₁ - potential x) * sin (θ E₁ x) ^ 2)
          - (cos (θ E₂ x) ^ 2 + 2 * (E₂ - potential x) * sin (θ E₂ x) ^ 2)
          + K * d x) * exp (K * x)) (Icc a b) x := by
      intro x hx
      have e : HasDerivWithinAt (fun y => exp (K * y)) (exp (K * x) * K) (Icc a b) x := by
        simpa using ((hasDerivWithinAt_id x (Icc a b)).const_mul K).exp
      refine ((((hθ E₁).2 x hx).sub ((hθ E₂).2 x hx)).mul e).congr_deriv ?_
      simp only [d_def, Pi.sub_apply]
      ring
    have falling : AntitoneOn (fun y => d y * exp (K * y)) (Icc a b) := by
      refine antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc a b)
        (f' := fun x => ((cos (θ E₁ x) ^ 2 + 2 * (E₁ - potential x) * sin (θ E₁ x) ^ 2)
          - (cos (θ E₂ x) ^ 2 + 2 * (E₂ - potential x) * sin (θ E₂ x) ^ 2)
          + K * d x) * exp (K * x))
        (fun x hx => (d_slope x hx).continuousWithinAt)
        (fun x hx => (d_slope x (interior_subset hx)).mono interior_subset) fun x hx => ?_
      refine mul_nonpos_of_nonpos_of_nonneg ?_ (exp_pos _).le
      have xI := interior_subset hx
      have dx : d x ≤ 0 := sub_nonpos.2 (ahead E₁ E₂ lt.le x xI)
      have bend : (2 * (E₁ - potential x) - 1) * (sin (θ E₁ x) ^ 2 - sin (θ E₂ x) ^ 2)
          ≤ K * (-d x) := by
        refine (le_abs_self _).trans ?_
        rw [abs_mul]
        refine mul_le_mul (bound_K E₁ |E₁| le_rfl x xI) ?_ (abs_nonneg _) K_nonneg
        refine (sin_sq_moves_slower_than_its_argument _ _).trans_eq ?_
        exact abs_of_nonpos dx
      have other : 0 ≤ (E₂ - E₁) * sin (θ E₂ x) ^ 2 :=
        mul_nonneg (by linarith) (sq_nonneg _)
      rw [cos_sq', cos_sq']
      nlinarith [bend, other]
    have level : ∀ x ∈ Icc a b, d x = 0 := by
      intro x hx
      have up := falling hx bI hx.2
      have db : d b = 0 := sub_eq_zero.2 same
      simp only [db, zero_mul] at up
      have dx : d x ≤ 0 := sub_nonpos.2 (ahead E₁ E₂ lt.le x hx)
      have := nonneg_of_mul_nonneg_left up (exp_pos _)
      exact le_antisymm dx this
    -- so the two angles are equal, and then `sin θ` is 0 everywhere, which it is not
    have silent : ∀ x ∈ Ioo a b, sin (θ E₂ x) = 0 := by
      intro x hx
      have inside : Icc a b ∈ nhds x := Icc_mem_nhds hx.1 hx.2
      have xI := Ioo_subset_Icc_self hx
      have d1 := (((hθ E₁).2 x xI).sub ((hθ E₂).2 x xI)).hasDerivAt inside
      have d0 : HasDerivAt (θ E₁ - θ E₂) 0 x :=
        (hasDerivAt_const x (0 : ℝ)).congr_of_eventuallyEq
          (Filter.eventually_of_mem inside level)
      have eq := d1.unique d0
      have angles : θ E₁ x = θ E₂ x := sub_eq_zero.1 (level x xI)
      rw [angles] at eq
      have : (E₂ - E₁) * sin (θ E₂ x) ^ 2 = 0 := by linear_combination (-1 / 2 : ℝ) * eq
      rcases mul_eq_zero.1 this with h | h
      · linarith
      · exact pow_eq_zero_iff (two_ne_zero) |>.1 h
    have half : θ E₂ b = 0 := by
      have flat : ∀ x ∈ Ico a b, θ E₂ x = 0 := by
        intro x hx
        rcases hx.1.eq_or_lt with e | lt'
        · rw [← e]; exact (hθ E₂).1
        · have pos : 0 < θ E₂ x := by
            have start : sin (θ E₂ a) = 0 := by rw [(hθ E₂).1, sin_zero]
            have := angle_crosses_a_multiple_of_pi_only_upwards (hθ E₂) aI start x ⟨lt', hx.2.le⟩
            rwa [(hθ E₂).1] at this
          -- a later zero of the sine has a larger angle, so two of them cannot fill an interval
          exfalso
          set y := (a + x) / 2 with y_def
          have y1 : a < y := by rw [y_def]; linarith
          have y2 : y < x := by rw [y_def]; linarith
          have sx := silent x ⟨lt', hx.2⟩
          have sy := silent y ⟨y1, y2.trans hx.2⟩
          have yI : y ∈ Icc a b := ⟨y1.le, (y2.trans hx.2).le⟩
          have gap : θ E₂ y < θ E₂ x :=
            angle_crosses_a_multiple_of_pi_only_upwards (hθ E₂) yI sy x ⟨y2, hx.2.le⟩
          have start : sin (θ E₂ a) = 0 := by rw [(hθ E₂).1, sin_zero]
          have ypos : 0 < θ E₂ y := by
            have := angle_crosses_a_multiple_of_pi_only_upwards (hθ E₂) aI start y ⟨y1, yI.2⟩
            rwa [(hθ E₂).1] at this
          obtain ⟨n, hn⟩ := sin_eq_zero_iff.1 sy
          obtain ⟨m, hm⟩ := sin_eq_zero_iff.1 sx
          have n_pos : (0 : ℝ) < n := pos_of_mul_pos_left (hn ▸ ypos) pi_pos.le
          have n_lt : (n : ℝ) < m := lt_of_mul_lt_mul_right (by rw [hn, hm]; exact gap) pi_pos.le
          have n1 : (1 : ℤ) ≤ n := by exact_mod_cast n_pos
          have nm : n + 1 ≤ m := by exact_mod_cast n_lt
          have half_pi : π / 2 ∈ Ioo (θ E₂ a) (θ E₂ y) := by
            rw [(hθ E₂).1]
            refine ⟨by positivity, ?_⟩
            have : (1 : ℝ) ≤ n := by exact_mod_cast n1
            have := mul_le_mul_of_nonneg_right this pi_pos.le
            linarith [pi_pos]
          obtain ⟨t, ht, value⟩ := intermediate_value_Ioo y1.le
            ((angle_is_continuous (hθ E₂)).mono (Icc_subset_Icc_right yI.2)) half_pi
          have := silent t ⟨ht.1, ht.2.trans (y2.trans hx.2)⟩
          rw [value, sin_pi_div_two] at this
          exact one_ne_zero this
      have closure_eq : EqOn (θ E₂) 0 (Icc a b) := by
        have : EqOn (θ E₂) 0 (Ico a b) := flat
        exact this.of_subset_closure (angle_is_continuous (hθ E₂)) continuousOn_const
          Ico_subset_Icc_self (by rw [closure_Ico hab.ne])
      exact closure_eq bI
    exact (end_positive E₂).ne' half
  -- the angle at the far wall moves continuously with the energy
  have continuous_end : ∀ E₀ E₁ : ℝ, ContinuousOn (fun E => θ E b) (Icc E₀ E₁) := by
    intro E₀ E₁
    set B := max |E₀| |E₁| with B_def
    set C := exp ((2 * (B + M) + 1 + 1) * (b - a)) with C_def
    have B_bound : ∀ E ∈ Icc E₀ E₁, |E| ≤ B := by
      intro E hE
      rw [abs_le]
      exact ⟨by linarith [neg_abs_le E₀, le_max_left |E₀| |E₁|, hE.1],
        by linarith [le_abs_self E₁, le_max_right |E₀| |E₁|, hE.2]⟩
    have one_side : ∀ E ∈ Icc E₀ E₁, ∀ F ∈ Icc E₀ E₁, θ E b - θ F b ≤ 2 * C * |E - F| := by
      intro E hE F _
      have := angle_comparison (a := a) (b := b) (q₁ := fun x => 2 * (E - potential x))
        (q₂ := fun x => 2 * (F - potential x)) (θ₁ := θ E) (θ₂ := θ F) (δ := 2 * |E - F|)
        (by positivity) (bound_K E B (B_bound E hE)) (by rw [(hθ E).1, (hθ F).1])
        (hθ E).2 (hθ F).2 (fun y _ => by linarith [le_abs_self (E - F)]) b bI
      rw [← C_def] at this
      linarith
    refine (LipschitzOnWith.of_dist_le_mul (K := ⟨2 * C, by positivity⟩)
      (f := fun E => θ E b) fun E hE F hF => ?_).continuousOn
    rw [Real.dist_eq, Real.dist_eq, abs_le]
    change -(2 * C * |E - F|) ≤ _ ∧ _ ≤ 2 * C * |E - F|
    have h1 := one_side E hE F hF
    have h2 := one_side F hF E hE
    rw [abs_sub_comm F E] at h2
    exact ⟨by linarith, h1⟩
  -- an energy is one whose angle arrives at a multiple of π
  have energy_iff : ∀ E, IS_AN_ENERGY_OF potential a b E ↔ sin (θ E b) = 0 := by
    intro E
    constructor
    · rintro ⟨w, s, solves, wa, wb, kick⟩
      exact (wave_is_zero_where_the_angle_says hab (q_cont E) (hθ E) solves wa kick b bI).1 wb
    · intro sb
      obtain ⟨w, s, solves, wa, kick, zero⟩ :=
        there_is_a_wave_with_this_angle hab (q_cont E) (hθ E)
      exact ⟨w, s, solves, wa, zero b sb, kick⟩
  have same_zeros : zeros = {x ∈ Ioo a b | sin (θ energy x) = 0} := by
    ext x
    refine and_congr_right fun hx => ?_
    exact wave_is_zero_where_the_angle_says hab (q_cont energy) (hθ energy) wave_solves
      zero_at_the_left_wall the_wave_is_not_nothing x (Ioo_subset_Icc_self hx)
  have arrives : sin (θ energy b) = 0 :=
    (energy_iff energy).1 ⟨wave, slope, wave_solves, zero_at_the_left_wall,
      zero_at_the_right_wall, the_wave_is_not_nothing⟩
  -- the angle of the wave at the far wall is `(n + 1) × π`
  have turns : ∀ E, sin (θ E b) = 0 → ∃ n : ℕ, θ E b = ((n : ℝ) + 1) * π := by
    intro E s
    obtain ⟨m, hm⟩ := sin_eq_zero_iff.1 s
    have m_pos : (0 : ℝ) < m := pos_of_mul_pos_left (hm ▸ end_positive E) pi_pos.le
    have m1 : (1 : ℤ) ≤ m := by exact_mod_cast m_pos
    refine ⟨(m - 1).toNat, ?_⟩
    have : (((m - 1).toNat : ℕ) : ℝ) = (m : ℝ) - 1 := by
      have := Int.toNat_of_nonneg (show 0 ≤ m - 1 by omega)
      exact_mod_cast this
    rw [this, ← hm]; ring
  obtain ⟨n, hn⟩ := turns energy arrives
  have count := angle_counts_the_zeros hab (hθ energy) (k := n)
    (by rw [hn]; linarith [pi_pos]) hn.le
  -- a very low energy does not reach π
  have low_start : θ (-M) b ≤ π / 2 := by
    have := angle_comparison (a := a) (b := b) (q₁ := fun x => 2 * (-M - potential x))
      (q₂ := fun _ => (0 : ℝ)) (θ₁ := θ (-M)) (θ₂ := fun _ => π / 2) (δ := 0)
      le_rfl (bound_K (-M) M (by rw [abs_neg, abs_of_nonneg M_nonneg]))
      (by rw [(hθ (-M)).1]; positivity) (hθ (-M)).2
      (fun x _ => (hasDerivWithinAt_const x (Icc a b) (π / 2)).congr_deriv
        (by rw [cos_pi_div_two]; ring))
      (fun x hx => by have := abs_le.1 (M_bound x hx); linarith) b bI
    simpa using this
  -- for every smaller number of zeros there is one energy below
  have found : ∀ k ∈ Iio n, ∃ E, E < energy ∧ θ E b = ((k : ℝ) + 1) * π := by
    intro k hk
    have k1 : (k : ℝ) + 1 ≤ n := by exact_mod_cast Nat.succ_le_of_lt hk
    have target_high : ((k : ℝ) + 1) * π < θ energy b := by
      rw [hn]
      exact mul_lt_mul_of_pos_right (by linarith) pi_pos
    have target_low : θ (-M) b < ((k : ℝ) + 1) * π := by
      have := mul_le_mul_of_nonneg_right (show (1 : ℝ) ≤ k + 1 by
        linarith [(Nat.cast_nonneg k : (0 : ℝ) ≤ k)]) pi_pos.le
      linarith [pi_pos]
    have order : -M < energy := by
      by_contra h
      push Not at h
      have := ahead energy (-M) h b bI
      linarith
    obtain ⟨E, hE, value⟩ := intermediate_value_Ioo order.le (continuous_end (-M) energy)
      ⟨target_low, target_high⟩
    exact ⟨E, hE.2, value⟩
  choose! Ek Ek_below Ek_value using found
  have the_energies : energies_below = Ek '' Iio n := by
    apply Set.Subset.antisymm
    · rintro E ⟨below, is_energy⟩
      have s := (energy_iff E).1 is_energy
      obtain ⟨k, hk⟩ := turns E s
      have less := strictly E energy below (Or.inl s)
      rw [hk, hn] at less
      have kn : k < n := by
        have := lt_of_mul_lt_mul_right less pi_pos.le
        have : (k : ℝ) < n := by linarith
        exact_mod_cast this
      refine ⟨k, kn, ?_⟩
      have same : θ (Ek k) b = θ E b := by rw [Ek_value k kn, hk]
      have sk : sin (θ (Ek k) b) = 0 := by rw [same]; exact s
      rcases lt_trichotomy (Ek k) E with lt | eq | gt
      · exact absurd same (strictly _ _ lt (Or.inl sk)).ne
      · exact eq
      · exact absurd same.symm (strictly _ _ gt (Or.inl s)).ne
    · rintro _ ⟨k, hk, rfl⟩
      refine ⟨Ek_below k hk, (energy_iff _).2 ?_⟩
      rw [Ek_value k hk]
      exact_mod_cast sin_nat_mul_pi (k + 1)
  have different : InjOn Ek (Iio n) := by
    intro i hi j hj e
    have := Ek_value i hi
    rw [e, Ek_value j hj] at this
    have := mul_right_cancel₀ pi_pos.ne' this
    exact_mod_cast (add_right_cancel this).symm
  refine ⟨same_zeros ▸ count.1, the_energies ▸ (finite_Iio n).image _, ?_⟩
  rw [same_zeros, count.2, the_energies, different.ncard_image, ← Finset.coe_Iio,
    Set.ncard_coe_finset, Nat.card_Iio]

/-- **The `n`-th wave, counted from 0, has `n` zeros.** -/
theorem the_wave_number_n_between_two_walls_has_n_zeros
    (potential : ℝ → ℝ) (potential_is_continuous : Continuous potential)
    (left_wall right_wall : ℝ) (the_walls_are_apart : left_wall < right_wall)
    (energy_number : ℕ → ℝ) (listed_from_the_lowest : StrictMono energy_number)
    (these_are_all_the_energies : ∀ energy,
      IS_AN_ENERGY_OF potential left_wall right_wall energy ↔ ∃ m, energy_number m = energy)
    (n : ℕ) (wave slope : ℝ → ℝ)
    (wave_solves : SOLVES_BETWEEN (fun x => 2 * (energy_number n - potential x))
      left_wall right_wall wave slope)
    (zero_at_the_left_wall : wave left_wall = 0)
    (zero_at_the_right_wall : wave right_wall = 0)
    (the_wave_is_not_nothing : slope left_wall ≠ 0) :
    let zeros := {x ∈ Ioo left_wall right_wall | wave x = 0}
    zeros.ncard = n := by
  intro zeros
  have count := a_wave_between_two_walls_has_as_many_zeros_as_there_are_energies_below_it
    potential potential_is_continuous left_wall right_wall (energy_number n) the_walls_are_apart
    wave slope wave_solves zero_at_the_left_wall zero_at_the_right_wall the_wave_is_not_nothing
  have below : {lower | lower < energy_number n
      ∧ IS_AN_ENERGY_OF potential left_wall right_wall lower} = energy_number '' Iio n := by
    ext E
    constructor
    · rintro ⟨lt, is_energy⟩
      obtain ⟨m, rfl⟩ := (these_are_all_the_energies E).1 is_energy
      exact ⟨m, listed_from_the_lowest.lt_iff_lt.1 lt, rfl⟩
    · rintro ⟨m, hm, rfl⟩
      exact ⟨listed_from_the_lowest hm, (these_are_all_the_energies _).2 ⟨m, rfl⟩⟩
  have := count.2.2
  rw [this, below, listed_from_the_lowest.injective.injOn.ncard_image, ← Finset.coe_Iio,
    Set.ncard_coe_finset, Nat.card_Iio]

/-- **In a smooth landscape two neighbouring zeros are half a wave apart**, with the
frequency somewhere between the slowest and the fastest of `√(2 × (energy - potential))`
on the stretch. -/
theorem neighbouring_zeros_are_half_a_wave_apart_in_a_smooth_landscape
    (potential : ℝ → ℝ) (potential_is_continuous : Continuous potential)
    (energy first_zero next_zero slowest fastest : ℝ) (they_are_apart : first_zero < next_zero)
    (slowest_is_positive : 0 < slowest) (fastest_is_positive : 0 < fastest)
    (wave slope : ℝ → ℝ)
    (wave_solves : SOLVES_BETWEEN (fun x => 2 * (energy - potential x))
      first_zero next_zero wave slope)
    (zero_first : wave first_zero = 0) (zero_next : wave next_zero = 0)
    (the_wave_is_not_nothing : slope first_zero ≠ 0)
    (no_zero_between : ∀ x ∈ Ioo first_zero next_zero, wave x ≠ 0)
    (frequency_is_between : ∀ x ∈ Icc first_zero next_zero,
      slowest ^ 2 ≤ 2 * (energy - potential x) ∧ 2 * (energy - potential x) ≤ fastest ^ 2) :
    let gap := next_zero - first_zero
    let shortest_half_wave := π / fastest
    let longest_half_wave := π / slowest
    shortest_half_wave ≤ gap ∧ gap ≤ longest_half_wave := by
  intro gap shortest_half_wave longest_half_wave
  -- stretch the line by `k`; the angle of the stretched wave makes half a turn
  have half_turn : ∀ k : ℝ, 0 < k → ∃ θ : ℝ → ℝ,
      IS_THE_ANGLE (fun y => 2 * (energy - potential (first_zero + y / k)) / k ^ 2) 0 (k * gap) θ
        ∧ θ (k * gap) = π := by
    intro k k_pos
    set L := k * gap with L_def
    have L_pos : 0 < L := mul_pos k_pos (sub_pos.2 they_are_apart)
    set place : ℝ → ℝ := fun y => first_zero + y / k with place_def
    have inside : MapsTo place (Icc 0 L) (Icc first_zero next_zero) := by
      intro y hy
      have : y / k ≤ gap := by
        rw [div_le_iff₀ k_pos, mul_comm]; exact hy.2
      have : 0 ≤ y / k := div_nonneg hy.1 k_pos.le
      simp only [place_def, gap] at *
      exact ⟨by linarith, by linarith⟩
    have place_slope : ∀ y, HasDerivWithinAt place (1 / k) (Icc 0 L) y := fun y =>
      ((hasDerivWithinAt_id y (Icc 0 L)).div_const k).const_add first_zero
    set q : ℝ → ℝ := fun y => 2 * (energy - potential (first_zero + y / k)) / k ^ 2 with q_def
    have q_cont : ContinuousOn q (Icc 0 L) := by
      have : Continuous q := by
        rw [q_def]
        exact (continuous_const.mul (continuous_const.sub (potential_is_continuous.comp
          (continuous_const.add (continuous_id.div_const k))))).div_const _
      exact this.continuousOn
    set w : ℝ → ℝ := fun y => wave (place y) with w_def
    set s : ℝ → ℝ := fun y => slope (place y) / k with s_def
    have solves : SOLVES_BETWEEN q 0 L w s := by
      intro y hy
      constructor
      · exact ((wave_solves _ (inside hy)).1.comp y (place_slope y) inside).congr_deriv
          (by simp only [s_def]; ring)
      · refine (((wave_solves _ (inside hy)).2.comp y (place_slope y) inside).div_const
          k).congr_deriv ?_
        simp only [q_def, w_def, place_def]
        field_simp
    have w0 : w 0 = 0 := by simp [w_def, place_def, zero_first]
    have kick : s 0 ≠ 0 := by
      simp only [s_def, place_def, zero_div, add_zero]
      exact div_ne_zero the_wave_is_not_nothing k_pos.ne'
    have end_place : place L = next_zero := by
      simp only [place_def, L_def, gap]
      field_simp
      ring
    obtain ⟨θ, hθ⟩ := there_is_an_angle L_pos q_cont
    refine ⟨θ, hθ, ?_⟩
    have same := wave_is_zero_where_the_angle_says L_pos q_cont hθ solves w0 kick
    have at_end : sin (θ L) = 0 :=
      (same L ⟨L_pos.le, le_rfl⟩).1 (by simp only [w_def, end_place, zero_next])
    have start : sin (θ 0) = 0 := by rw [hθ.1, sin_zero]
    have positive : 0 < θ L := by
      have := angle_crosses_a_multiple_of_pi_only_upwards hθ ⟨le_rfl, L_pos.le⟩ start L
        ⟨L_pos, le_rfl⟩
      rwa [hθ.1] at this
    have not_past : θ L ≤ π := by
      by_contra h
      push Not at h
      obtain ⟨y, hy, value⟩ := intermediate_value_Ioo L_pos.le (angle_is_continuous hθ)
        ⟨by rw [hθ.1]; exact pi_pos, h⟩
      have zero : w y = 0 := (same y (Ioo_subset_Icc_self hy)).2 (by rw [value, sin_pi])
      refine no_zero_between (place y) ?_ zero
      have y1 : 0 < y / k := div_pos hy.1 k_pos
      have y2 : y / k < gap := by
        rw [div_lt_iff₀ k_pos, mul_comm]; exact hy.2
      simp only [place_def, gap] at *
      exact ⟨by linarith, by linarith⟩
    obtain ⟨m, hm⟩ := sin_eq_zero_iff.1 at_end
    have m_pos : (0 : ℝ) < m := pos_of_mul_pos_left (hm ▸ positive) pi_pos.le
    have m_le : (m : ℝ) ≤ 1 := le_of_mul_le_mul_right (by rw [hm, one_mul]; exact not_past) pi_pos
    have m1 : (1 : ℤ) ≤ m := by exact_mod_cast m_pos
    have m2 : m ≤ 1 := by exact_mod_cast m_le
    have : m = 1 := le_antisymm m2 m1
    rw [← hm, this, Int.cast_one, one_mul]
  -- the angle turns at least as fast as 1 when the bending is at least 1, else at most
  have pace : ∀ k : ℝ, 0 < k → ∀ (θ : ℝ → ℝ),
      IS_THE_ANGLE (fun y => 2 * (energy - potential (first_zero + y / k)) / k ^ 2) 0 (k * gap) θ →
      θ (k * gap) = π →
      ((∀ x ∈ Icc first_zero next_zero, k ^ 2 ≤ 2 * (energy - potential x)) → k * gap ≤ π)
      ∧ ((∀ x ∈ Icc first_zero next_zero, 2 * (energy - potential x) ≤ k ^ 2) → π ≤ k * gap) := by
    intro k k_pos θ hθ turn
    set L := k * gap with L_def
    have L_pos : 0 < L := mul_pos k_pos (sub_pos.2 they_are_apart)
    have inside : ∀ y ∈ Icc 0 L, first_zero + y / k ∈ Icc first_zero next_zero := by
      intro y hy
      have : y / k ≤ gap := by
        rw [div_le_iff₀ k_pos, mul_comm]; exact hy.2
      have : 0 ≤ y / k := div_nonneg hy.1 k_pos.le
      simp only [gap] at *
      exact ⟨by linarith, by linarith⟩
    have lead : ∀ y ∈ Icc (0 : ℝ) L, HasDerivWithinAt (fun t => θ t - t)
        ((2 * (energy - potential (first_zero + y / k)) / k ^ 2 - 1) * sin (θ y) ^ 2)
        (Icc 0 L) y := by
      intro y hy
      refine ((hθ.2 y hy).sub (hasDerivWithinAt_id y _)).congr_deriv ?_
      rw [cos_sq']; ring
    have k2 : (0 : ℝ) < k ^ 2 := by positivity
    have ends : θ L - L - (θ 0 - 0) = π - L := by rw [turn, hθ.1]; ring
    have zero_in : (0 : ℝ) ∈ Icc (0 : ℝ) L := ⟨le_rfl, L_pos.le⟩
    have L_in : L ∈ Icc (0 : ℝ) L := ⟨L_pos.le, le_rfl⟩
    constructor
    · intro fast
      have rises : MonotoneOn (fun t => θ t - t) (Icc 0 L) :=
        monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc _ _)
          (f' := fun y => (2 * (energy - potential (first_zero + y / k)) / k ^ 2 - 1) * sin (θ y) ^ 2)
          (fun y hy => (lead y hy).continuousWithinAt)
          (fun y hy => (lead y (interior_subset hy)).mono interior_subset) fun y hy =>
          mul_nonneg (sub_nonneg.2 ((le_div_iff₀ k2).2
            (by rw [one_mul]; exact fast _ (inside y (interior_subset hy))))) (sq_nonneg _)
      have := rises zero_in L_in L_pos.le
      simp only at this
      linarith
    · intro slow
      have falls : AntitoneOn (fun t => θ t - t) (Icc 0 L) :=
        antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc _ _)
          (f' := fun y => (2 * (energy - potential (first_zero + y / k)) / k ^ 2 - 1) * sin (θ y) ^ 2)
          (fun y hy => (lead y hy).continuousWithinAt)
          (fun y hy => (lead y (interior_subset hy)).mono interior_subset) fun y hy =>
          mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.2 ((div_le_one k2).2
            (slow _ (inside y (interior_subset hy))))) (sq_nonneg _)
      have := falls zero_in L_in L_pos.le
      simp only at this
      linarith
  constructor
  · obtain ⟨θ, hθ, turn⟩ := half_turn fastest fastest_is_positive
    have := (pace fastest fastest_is_positive θ hθ turn).2 fun x hx => (frequency_is_between x hx).2
    simp only [shortest_half_wave]
    rw [div_le_iff₀ fastest_is_positive, mul_comm]; exact this
  · obtain ⟨θ, hθ, turn⟩ := half_turn slowest slowest_is_positive
    have := (pace slowest slowest_is_positive θ hθ turn).1 fun x hx => (frequency_is_between x hx).1
    simp only [longest_half_wave]
    rw [le_div_iff₀ slowest_is_positive, mul_comm]; exact this

end FalseVacuum

end SquigglyLine
