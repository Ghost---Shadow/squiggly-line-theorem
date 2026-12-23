/-
# Repeated features, and the share of noise a projection keeps

**Repeated features give the same shortest fit.** Copy every feature `copies`
times. A fit `v` of the repeated model gives a fit of the original one: add the
copies of each weight, `u i = Σ r, v (i, r)`. By Cauchy and Schwarz
`|u|² ≤ copies × |v|²`. Spreading the shortest original fit `w` evenly,
`w i / copies`, fits and has squared length `|w|² / copies`, so it is a shortest
fit of the repeated model. A shortest fit `v` of the repeated model then has
`|u| ≤ |w|`, so `u` is a shortest fit of the original, and there is only one: two
fits of the same length have a midpoint that fits and is shorter unless they are
equal. So `u = w`, and at a new input the two models answer alike.

**A projection of rank `D` keeps `D / n` of the noise.** Noise with no
preferred direction has mean square `variance` along every unit direction and
its coordinates are uncorrelated. The squared length of the projection is the sum
of the squared parts along `D` orthonormal directions, so its mean is
`D × variance`. The whole noise has `n × variance`.

Definitions: `IS_A_SHORTEST_FIT`.
-/
import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import «fundamentals-signals-through-depth».«signals-through-depth».Depth

namespace SquigglyLine

namespace NoiseShares

open MeasureTheory
open SquigglyLine.SignalDepth

variable {Data Feature : Type*} [Fintype Feature]

/-- `weights` fits the labels with these features, and no fit is shorter. -/
def IS_A_SHORTEST_FIT (features : Data → Feature → ℝ) (labels : Data → ℝ)
    (weights : Feature → ℝ) : Prop :=
  (∀ x, ∑ i, features x i * weights i = labels x)
    ∧ ∀ other : Feature → ℝ, (∀ x, ∑ i, features x i * other i = labels x) →
        ∑ i, weights i ^ 2 ≤ ∑ i, other i ^ 2

/-- **There is only one shortest fit.** -/
theorem two_shortest_fits_are_equal
    (features : Data → Feature → ℝ) (labels : Data → ℝ) (first second : Feature → ℝ)
    (first_is_shortest : IS_A_SHORTEST_FIT features labels first)
    (second_is_shortest : IS_A_SHORTEST_FIT features labels second) :
    first = second := by
  set middle := fun i => (first i + second i) / 2 with middle_def
  have middle_fits : ∀ x, ∑ i, features x i * middle i = labels x := by
    intro x
    have split : ∑ i, features x i * middle i
        = (∑ i, features x i * first i + ∑ i, features x i * second i) / 2 := by
      rw [← Finset.sum_add_distrib, Finset.sum_div]
      exact Finset.sum_congr rfl fun i _ => by rw [middle_def]; ring
    rw [split, first_is_shortest.1 x, second_is_shortest.1 x]; ring
  have first_le := first_is_shortest.2 middle middle_fits
  have same_length : ∑ i, first i ^ 2 = ∑ i, second i ^ 2 :=
    le_antisymm (first_is_shortest.2 second second_is_shortest.1)
      (second_is_shortest.2 first first_is_shortest.1)
  have parallelogram : ∑ i, middle i ^ 2
      = (∑ i, first i ^ 2 + ∑ i, second i ^ 2) / 2
        - (∑ i, (first i - second i) ^ 2) / 4 := by
    rw [← Finset.sum_add_distrib, Finset.sum_div, Finset.sum_div, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by rw [middle_def]; ring
  have gap_nonneg : 0 ≤ ∑ i, (first i - second i) ^ 2 :=
    Finset.sum_nonneg fun _ _ => sq_nonneg _
  have no_gap : ∑ i, (first i - second i) ^ 2 = 0 := by linarith
  funext i
  have each := (Finset.sum_eq_zero_iff_of_nonneg fun j _ => sq_nonneg (first j - second j)).mp
    no_gap i (Finset.mem_univ i)
  have := pow_eq_zero_iff (n := 2) two_ne_zero |>.mp each
  linarith

/-- **Repeated features give the same shortest fit.** With every feature copied
`copies` times, the shortest fit spreads each weight evenly over its copies, and
every shortest fit answers every input as the original one does. -/
theorem repeated_features_give_the_same_shortest_fit
    (features : Data → Feature → ℝ) (labels : Data → ℝ)
    (copies : ℕ) (at_least_one_copy : 0 < copies)
    (weights : Feature → ℝ)
    (weights_are_shortest : IS_A_SHORTEST_FIT features labels weights) :
    let repeated := fun (x : Data) (p : Feature × Fin copies) => features x p.1
    let spread := fun p : Feature × Fin copies => weights p.1 / copies
    IS_A_SHORTEST_FIT repeated labels spread
      ∧ ∀ other, IS_A_SHORTEST_FIT repeated labels other →
          ∀ new_input : Feature → ℝ,
            ∑ p : Feature × Fin copies, new_input p.1 * other p
              = ∑ i, new_input i * weights i := by
  intro repeated spread
  have copies_pos : (0 : ℝ) < copies := by exact_mod_cast at_least_one_copy
  have added_up : ∀ (row : Feature → ℝ) (v : Feature × Fin copies → ℝ),
      ∑ p : Feature × Fin copies, row p.1 * v p = ∑ i, row i * ∑ r, v (i, r) := by
    intro row v
    rw [Fintype.sum_prod_type]
    exact Finset.sum_congr rfl fun i _ => by rw [Finset.mul_sum]
  have spread_adds_back : ∀ i, ∑ r : Fin copies, spread (i, r) = weights i := by
    intro i
    simp only [spread, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp
  have spread_length : ∑ p, spread p ^ 2 = (∑ i, weights i ^ 2) / copies := by
    rw [Fintype.sum_prod_type, Finset.sum_div]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp only [spread, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp
  have cauchy : ∀ v : Feature × Fin copies → ℝ,
      ∑ i, (∑ r, v (i, r)) ^ 2 ≤ copies * ∑ p, v p ^ 2 := by
    intro v
    rw [Fintype.sum_prod_type, Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    have := sq_sum_le_card_mul_sum_sq (s := Finset.univ) (f := fun r : Fin copies => v (i, r))
    simpa using this
  have spread_fits : ∀ x, ∑ p, repeated x p * spread p = labels x := by
    intro x
    rw [added_up (features x) spread]
    simp_rw [spread_adds_back]
    exact weights_are_shortest.1 x
  have original_of : ∀ v : Feature × Fin copies → ℝ,
      (∀ x, ∑ p, repeated x p * v p = labels x) →
        ∀ x, ∑ i, features x i * ∑ r, v (i, r) = labels x := by
    intro v fits x
    rw [← added_up (features x) v]; exact fits x
  have spread_is_shortest : IS_A_SHORTEST_FIT repeated labels spread := by
    refine ⟨spread_fits, fun other fits => ?_⟩
    rw [spread_length, div_le_iff₀ copies_pos, mul_comm]
    exact (weights_are_shortest.2 _ (original_of other fits)).trans (cauchy other)
  refine ⟨spread_is_shortest, fun other other_is_shortest new_input => ?_⟩
  have other_length : ∑ p, other p ^ 2 ≤ (∑ i, weights i ^ 2) / copies :=
    spread_length ▸ other_is_shortest.2 spread spread_fits
  have added_is_short : ∑ i, (∑ r, other (i, r)) ^ 2 ≤ ∑ i, weights i ^ 2 := by
    refine (cauchy other).trans ?_
    rw [le_div_iff₀ copies_pos, mul_comm] at other_length
    exact other_length
  have added_is_shortest :
      IS_A_SHORTEST_FIT features labels (fun i => ∑ r, other (i, r)) :=
    ⟨original_of other other_is_shortest.1,
      fun third fits => added_is_short.trans (weights_are_shortest.2 third fits)⟩
  have same := two_shortest_fits_are_equal features labels _ _
    added_is_shortest weights_are_shortest
  rw [added_up new_input other]
  exact Finset.sum_congr rfl fun i _ => by rw [congrFun same i]

variable {Noise : Type*} [NormedAddCommGroup Noise] [InnerProductSpace ℝ Noise]
  [FiniteDimensional ℝ Noise]

/-- **The share of the noise that an orthogonal projection of rank `D` keeps is
`D / n`.** The noise has uncorrelated coordinates of mean square `variance` in
one orthonormal basis of the `n` dimensions, and `space` has dimension `D`. -/
theorem an_orthogonal_projection_of_rank_D_keeps_the_share_D_over_n_of_even_noise
    {Draws : Type*} [MeasurableSpace Draws] {law : Measure Draws}
    {n : ℕ} (basis : OrthonormalBasis (Fin n) ℝ Noise) (noise : Draws → Noise)
    (variance : ℝ) (variance_is_positive : 0 < variance)
    (noise_is_even : HAS_UNCORRELATED_WEIGHTS law
      (fun i draw => inner ℝ (basis i) (noise draw)) variance)
    (space : Submodule ℝ Noise) :
    let D := Module.finrank ℝ space
    let kept := ∫ draw, ‖space.orthogonalProjectionOnto (noise draw)‖ ^ 2 ∂law
    let whole := ∫ draw, ‖noise draw‖ ^ 2 ∂law
    kept = D * variance ∧ whole = n * variance ∧ kept / whole = D / n := by
  intro D kept whole
  -- Along any unit direction the noise has mean square `variance`.
  have along : ∀ direction : Noise,
      (Integrable (fun draw => inner ℝ direction (noise draw) ^ 2) law)
        ∧ ∫ draw, inner ℝ direction (noise draw) ^ 2 ∂law = variance * ‖direction‖ ^ 2 := by
    intro direction
    have as_unit : ∀ draw, inner ℝ direction (noise draw)
        = ∑ i, inner ℝ (basis i) (noise draw) * inner ℝ (basis i) direction := by
      intro draw
      rw [← basis.sum_inner_mul_inner direction (noise draw)]
      exact Finset.sum_congr rfl fun i _ => by rw [real_inner_comm direction, mul_comm]
    have square_integrable : MemLp (fun draw => inner ℝ direction (noise draw)) 2 law := by
      simp_rw [as_unit]
      exact memLp_finsetSum _ fun i _ => (noise_is_even.square_integrable i).mul_const _
    refine ⟨square_integrable.integrable_sq, ?_⟩
    simp_rw [as_unit]
    rw [a_unit_with_uncorrelated_weights_has_mean_square_variance_times_squared_input_length
      noise_is_even]
    rw [basis.sum_sq_inner_right]
  have sum_along : ∀ {m : ℕ} (direction : Fin m → Noise), (∀ j, ‖direction j‖ = 1) →
      ∫ draw, ∑ j, inner ℝ (direction j) (noise draw) ^ 2 ∂law = m * variance := by
    intro m direction unit_length
    rw [integral_finsetSum _ fun j _ => (along (direction j)).1]
    simp_rw [(along _).2, unit_length]
    simp
  have whole_is : whole = n * variance := by
    have parts : ∀ draw, ‖noise draw‖ ^ 2 = ∑ i, inner ℝ (basis i) (noise draw) ^ 2 :=
      fun draw => (basis.sum_sq_inner_right _).symm
    simp only [whole, parts]
    exact sum_along basis basis.orthonormal.1
  have kept_is : kept = D * variance := by
    set inside := stdOrthonormalBasis ℝ space with inside_def
    have parts : ∀ draw, ‖space.orthogonalProjectionOnto (noise draw)‖ ^ 2
        = ∑ j, inner ℝ ((inside j : Noise)) (noise draw) ^ 2 := by
      intro draw
      rw [← inside.sum_sq_inner_right]
      exact Finset.sum_congr rfl fun j _ => by
        rw [Submodule.inner_orthogonalProjectionOnto_eq_of_mem_left]
    simp only [kept, parts]
    exact sum_along (fun j => (inside j : Noise)) inside.orthonormal.1
  refine ⟨kept_is, whole_is, ?_⟩
  rw [kept_is, whole_is, mul_div_mul_right _ _ variance_is_positive.ne']

end NoiseShares

end SquigglyLine
