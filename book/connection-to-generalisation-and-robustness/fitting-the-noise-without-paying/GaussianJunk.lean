/-
Fitting noise with Gaussian features: the damage is `n / (D − n − 1)`.

`JunkFeatures.lean` caps the damage of one noise direction. This file gives the
exact average for features drawn at random: `n` training inputs, `D` features
each, every entry an independent standard Gaussian, and `D ≥ n + 2`. The
nearest fit of pure noise labels has, on a new input of the same kind, a mean
squared output of `noise_size² × n / (D − n − 1)`. The formula is in Belkin,
Hsu and Xu (2020).

The plain English of the proof.

The rows of the data are `x 1, …, x n`, and `G` is their table of dot products
(the Gram matrix). The nearest fit of the labels `noise` has the weights
`∑ j, (G⁻¹ noise) j × x j`.

1. A new input `z` is standard Gaussian, so the mean of `(z · weights)²` is the
   squared length of the weights.
2. The noise is standard Gaussian times `noise_size`, so the mean of that
   squared length is `noise_size²` times the sum of the diagonal of `G⁻¹`.
3. One diagonal entry of `G⁻¹` is one over the squared distance of `x i` from
   the span of the other rows. The combination of the rows that column `i` of
   `G⁻¹` describes has dot product one with `x i` and zero with the others, so
   it lies along the part of `x i` that the others do not reach.
4. Hold the other rows fixed. They are linearly independent except on a set of
   probability zero. The part of `x i` off their span is a standard Gaussian
   vector with `k = D − n + 1` coordinates.
5. For a standard Gaussian vector `g` with `k ≥ 3` coordinates, the mean of
   `1 / ‖g‖²` is `1 / (k − 2)`. Write `1 / r` as half the integral of
   `exp (−s × r / 2)` over `s > 0`, swap the two integrals, and use that the
   mean of `exp (−s ‖g‖² / 2)` is `(1 + s) ^ (−k / 2)`.
6. So each diagonal entry has the mean `1 / (D − n − 1)`, and there are `n`.
-/

import Mathlib.Analysis.InnerProductSpace.GramMatrix
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Probability.Distributions.Gaussian.Multivariate
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace GaussianJunk

open MeasureTheory ProbabilityTheory Matrix Set
open scoped RealInnerProductSpace ENNReal

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- A linear map whose adjoint is a right inverse of it sends a standard
Gaussian to a standard Gaussian. -/
theorem a_map_with_orthonormal_rows_keeps_the_gaussian_standard
    {F : Type*} [NormedAddCommGroup F] [InnerProductSpace ℝ F] [FiniteDimensional ℝ F]
    [MeasurableSpace F] [BorelSpace F]
    (read : E →L[ℝ] F)
    (rows_are_orthonormal : ∀ t : F, read (ContinuousLinearMap.adjoint read t) = t) :
    (stdGaussian E).map read = stdGaussian F := by
  refine Measure.ext_of_charFun (funext fun t => ?_)
  have the_adjoint_keeps_the_length : ‖ContinuousLinearMap.adjoint read t‖ = ‖t‖ := by
    have squares : ‖ContinuousLinearMap.adjoint read t‖ ^ 2 = ‖t‖ ^ 2 := by
      rw [← real_inner_self_eq_norm_sq, ← real_inner_self_eq_norm_sq,
        ContinuousLinearMap.adjoint_inner_left, rows_are_orthonormal]
    exact (pow_left_inj₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).mp squares
  have moved_to_the_start :
      charFun ((stdGaussian E).map read) t
        = charFun (stdGaussian E) (ContinuousLinearMap.adjoint read t) := by
    rw [charFun_apply, charFun_apply, integral_map read.continuous.aemeasurable
      (by fun_prop)]
    simp_rw [ContinuousLinearMap.adjoint_inner_right]
  rw [moved_to_the_start, charFun_stdGaussian, charFun_stdGaussian,
    the_adjoint_keeps_the_length]

/-- The mean of `exp (−s x² / 2)` over a standard Gaussian number. -/
theorem the_mean_of_the_bell_of_a_gaussian_number
    {s : ℝ} (s_nonneg : 0 ≤ s) :
    ∫ x, Real.exp (-(s * x ^ 2 / 2)) ∂(gaussianReal 0 1) = (Real.sqrt (1 + s))⁻¹ := by
  have one_add_pos : 0 < 1 + s := by linarith
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero]
  have the_two_bells_merge : ∀ x : ℝ,
      gaussianPDFReal 0 1 x • Real.exp (-(s * x ^ 2 / 2))
        = (Real.sqrt (2 * Real.pi))⁻¹ * Real.exp (-((1 + s) / 2) * x ^ 2) := by
    intro x
    simp only [gaussianPDFReal, NNReal.coe_one, mul_one, sub_zero, smul_eq_mul]
    rw [mul_assoc, ← Real.exp_add]
    congr 2
    ring
  simp_rw [the_two_bells_merge]
  rw [integral_const_mul, integral_gaussian]
  have : Real.pi / ((1 + s) / 2) = (2 * Real.pi) / (1 + s) := by
    field_simp
  rw [this, Real.sqrt_div (by positivity)]
  have : Real.sqrt (2 * Real.pi) ≠ 0 := by positivity
  field_simp

/-- The mean of `exp (−s ‖g‖² / 2)` over a standard Gaussian vector with `k`
coordinates is `(1 + s)` to the power `−k / 2`. -/
theorem the_mean_of_the_bell_of_a_gaussian_vector
    {s : ℝ} (s_nonneg : 0 ≤ s) :
    ∫⁻ g, ENNReal.ofReal (Real.exp (-(s * ‖g‖ ^ 2 / 2))) ∂(stdGaussian E)
      = ENNReal.ofReal ((1 + s) ^ (-(Module.finrank ℝ E : ℝ) / 2)) := by
  have one_add_pos : 0 < 1 + s := by linarith
  have integrable_bell :
      Integrable (fun g : E => Real.exp (-(s * ‖g‖ ^ 2 / 2))) (stdGaussian E) := by
    refine (integrable_const (1 : ℝ)).mono' (by fun_prop) (ae_of_all _ fun g => ?_)
    rw [Real.norm_eq_abs, Real.abs_exp, Real.exp_le_one_iff, neg_nonpos]
    positivity
  rw [← ofReal_integral_eq_lintegral_ofReal integrable_bell
    (ae_of_all _ fun g => (Real.exp_pos _).le)]
  congr 1
  set basis := stdOrthonormalBasis ℝ E with basis_def
  have the_sum_is_measurable :
      Measurable fun coordinates : Fin (Module.finrank ℝ E) → ℝ =>
        ∑ i, coordinates i • basis i := by
    fun_prop
  rw [stdGaussian_eq_map_pi_orthonormalBasis basis,
    integral_map the_sum_is_measurable.aemeasurable (by fun_prop)]
  have the_bell_is_a_product : ∀ coordinates : Fin (Module.finrank ℝ E) → ℝ,
      Real.exp (-(s * ‖∑ i, coordinates i • basis i‖ ^ 2 / 2))
        = ∏ i, Real.exp (-(s * coordinates i ^ 2 / 2)) := by
    intro coordinates
    have the_length : ‖∑ i, coordinates i • basis i‖ ^ 2 = ∑ i, coordinates i ^ 2 := by
      rw [← real_inner_self_eq_norm_sq, basis.orthonormal.inner_sum]
      simp [pow_two]
    rw [the_length, ← Real.exp_sum, Finset.mul_sum, Finset.sum_div, Finset.sum_neg_distrib]
  simp_rw [the_bell_is_a_product]
  rw [integral_fintype_prod_eq_prod (𝕜 := ℝ) (fun _ x => Real.exp (-(s * x ^ 2 / 2)))]
  rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin,
    the_mean_of_the_bell_of_a_gaussian_number s_nonneg]
  rw [Real.sqrt_eq_rpow, ← Real.rpow_neg one_add_pos.le, ← Real.rpow_natCast,
    ← Real.rpow_mul one_add_pos.le]
  congr 1
  ring

/-- A standard Gaussian vector with at least one coordinate is zero with
probability zero. -/
theorem a_gaussian_vector_is_almost_never_zero
    (there_is_a_coordinate : 0 < Module.finrank ℝ E) :
    ∀ᵐ g ∂(stdGaussian E), g ≠ 0 := by
  set basis := stdOrthonormalBasis ℝ E with basis_def
  rw [ae_iff]
  have the_set : {g : E | ¬g ≠ 0} = {0} := by
    ext g
    simp
  rw [the_set, stdGaussian_eq_map_pi_orthonormalBasis basis,
    Measure.map_apply (by fun_prop) (measurableSet_singleton 0)]
  set first : Fin (Module.finrank ℝ E) := ⟨0, there_is_a_coordinate⟩ with first_def
  have : NullSingletonClass (gaussianReal 0 1) := nullSingletonClass_gaussianReal one_ne_zero
  refine measure_mono_null (t := Function.eval first ⁻¹' {0}) (fun coordinates is_zero => ?_)
    (Measure.pi_eval_preimage_null _ (measure_singleton 0))
  have sum_is_zero : ∑ i, coordinates i • basis i = 0 := is_zero
  exact Fintype.linearIndependent_iff.mp basis.orthonormal.linearIndependent coordinates
    sum_is_zero first

/-- **The mean of one over the squared length of a standard Gaussian vector with
`k ≥ 3` coordinates is `1 / (k − 2)`.** -/
theorem the_mean_of_one_over_the_squared_length_of_a_gaussian_vector
    (at_least_three_coordinates : 3 ≤ Module.finrank ℝ E) :
    ∫⁻ g, ENNReal.ofReal (1 / ‖g‖ ^ 2) ∂(stdGaussian E)
      = ENNReal.ofReal (1 / ((Module.finrank ℝ E : ℝ) - 2)) := by
  set k : ℝ := (Module.finrank ℝ E : ℝ) with k_def
  have k_large : 3 ≤ k := by
    rw [k_def]
    exact_mod_cast at_least_three_coordinates
  have one_over_as_an_integral : ∀ᵐ g ∂(stdGaussian E),
      ENNReal.ofReal (1 / ‖g‖ ^ 2)
        = ∫⁻ s in Ioi (0 : ℝ), ENNReal.ofReal (Real.exp (-(s * ‖g‖ ^ 2 / 2)) / 2) := by
    filter_upwards [a_gaussian_vector_is_almost_never_zero (E := E) (by omega)] with g g_ne_zero
    have length_pos : 0 < ‖g‖ ^ 2 := by
      have := norm_pos_iff.mpr g_ne_zero
      positivity
    have rate_neg : -(‖g‖ ^ 2 / 2) < 0 := by linarith
    have rewrite_the_bell : ∀ s : ℝ,
        Real.exp (-(s * ‖g‖ ^ 2 / 2)) / 2 = Real.exp (-(‖g‖ ^ 2 / 2) * s) / 2 := by
      intro s
      ring_nf
    simp_rw [rewrite_the_bell]
    rw [← ofReal_integral_eq_lintegral_ofReal
      (Integrable.div_const (integrableOn_exp_mul_Ioi rate_neg 0) 2)
      (ae_of_all _ fun s => by positivity)]
    congr 1
    rw [integral_div, integral_exp_mul_Ioi rate_neg, mul_zero, Real.exp_zero]
    field_simp
  rw [lintegral_congr_ae one_over_as_an_integral,
    lintegral_lintegral_swap (by fun_prop)]
  have the_inner_mean : ∀ s ∈ Ioi (0 : ℝ),
      ∫⁻ g, ENNReal.ofReal (Real.exp (-(s * ‖g‖ ^ 2 / 2)) / 2) ∂(stdGaussian E)
        = ENNReal.ofReal ((1 + s) ^ (-k / 2) / 2) := by
    intro s s_pos
    have halves : ∀ g : E,
        ENNReal.ofReal (Real.exp (-(s * ‖g‖ ^ 2 / 2)) / 2)
          = ENNReal.ofReal (1 / 2) * ENNReal.ofReal (Real.exp (-(s * ‖g‖ ^ 2 / 2))) := by
      intro g
      rw [← ENNReal.ofReal_mul (by norm_num)]
      ring_nf
    simp_rw [halves]
    rw [lintegral_const_mul _ (by fun_prop),
      the_mean_of_the_bell_of_a_gaussian_vector (le_of_lt s_pos),
      ← ENNReal.ofReal_mul (by norm_num), ← k_def]
    ring_nf
  rw [setLIntegral_congr_fun measurableSet_Ioi the_inner_mean]
  have exponent_small : -k / 2 < -1 := by linarith
  have integrable_power : IntegrableOn (fun s : ℝ => (1 + s) ^ (-k / 2)) (Ioi 0) := by
    have the_set : (fun x : ℝ => x + 1) ⁻¹' Ioi 1 = Ioi 0 := by
      ext x
      simp
    rw [← the_set]
    have the_function : (fun s : ℝ => (1 + s) ^ (-k / 2))
        = fun s : ℝ => (s + 1) ^ (-k / 2) := by
      funext s
      rw [add_comm]
    rw [the_function]
    exact ((measurePreserving_add_right volume (1 : ℝ)).integrableOn_comp_preimage
      (measurableEmbedding_addRight 1)).mpr
      (integrableOn_Ioi_rpow_of_lt exponent_small one_pos)
  rw [← ofReal_integral_eq_lintegral_ofReal (Integrable.div_const integrable_power 2)]
  swap
  · refine (ae_restrict_iff' measurableSet_Ioi).mpr (ae_of_all _ fun s s_pos => ?_)
    have : 0 < 1 + s := by
      have : (0 : ℝ) < s := s_pos
      linarith
    positivity
  congr 1
  have shift_the_variable :
      ∫ s in Ioi (0 : ℝ), (1 + s) ^ (-k / 2) = ∫ t in Ioi (1 : ℝ), t ^ (-k / 2) := by
    have moved := (measurePreserving_add_right volume (1 : ℝ)).setIntegral_preimage_emb
      (measurableEmbedding_addRight 1) (fun t : ℝ => t ^ (-k / 2)) (Ioi 1)
    have the_set : (fun x : ℝ => x + 1) ⁻¹' Ioi 1 = Ioi 0 := by
      ext x
      simp
    rw [the_set] at moved
    rw [← moved]
    simp_rw [add_comm (1 : ℝ)]
  rw [integral_div, shift_the_variable, integral_Ioi_rpow_of_lt exponent_small one_pos,
    Real.one_rpow]
  rw [show -k / 2 + 1 = -((k - 2) / 2) by ring, neg_div_neg_eq, one_div_div]
  ring

/-! ### One diagonal entry of the inverse Gram matrix -/

variable {Rows : Type*} [Fintype Rows] [DecidableEq Rows]

/-- For linearly independent rows, the combination of them that column `i` of
the inverse Gram matrix describes has dot product one with row `i`, zero with
the others, and squared length equal to the diagonal entry. -/
theorem the_column_of_the_inverse_gram_matrix_picks_out_one_row
    (x : Rows → E)
    (rows_are_independent : LinearIndependent ℝ x)
    (i : Rows) :
    let picker := ∑ j, (gram ℝ x)⁻¹ j i • x j
    (∀ k, ⟪x k, picker⟫ = if k = i then 1 else 0)
      ∧ ‖picker‖ ^ 2 = (gram ℝ x)⁻¹ i i := by
  unfold_named_pieces
  set picker := ∑ j, (gram ℝ x)⁻¹ j i • x j with picker_def
  have determinant_is_a_unit : IsUnit (gram ℝ x).det :=
    (Matrix.isUnit_iff_isUnit_det _).mp
      (posDef_gram_of_linearIndependent rows_are_independent).isUnit
  have against_the_rows : ∀ k, ⟪x k, picker⟫ = if k = i then 1 else 0 := by
    intro k
    have the_product : ⟪x k, picker⟫ = (gram ℝ x * (gram ℝ x)⁻¹) k i := by
      rw [picker_def, inner_sum, Matrix.mul_apply]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [real_inner_smul_right, gram_apply, mul_comm]
    rw [the_product, mul_nonsing_inv _ determinant_is_a_unit, Matrix.one_apply]
  refine ⟨against_the_rows, ?_⟩
  rw [← real_inner_self_eq_norm_sq]
  nth_rewrite 1 [picker_def]
  rw [sum_inner]
  simp_rw [real_inner_smul_left, against_the_rows]
  simp

/-- **One diagonal entry of the inverse Gram matrix is one over the squared
distance of that row from the span of the others.** -/
theorem the_diagonal_of_the_inverse_gram_matrix_is_one_over_the_squared_distance_from_the_other_rows
    {m : ℕ}
    (x : Fin (m + 1) → E)
    (rows_are_independent : LinearIndependent ℝ x)
    (i : Fin (m + 1)) :
    let span_of_the_others := Submodule.span ℝ (range (i.removeNth x))
    let part_off_the_others := span_of_the_othersᗮ.orthogonalProjectionOnto (x i)
    (gram ℝ x)⁻¹ i i = 1 / ‖part_off_the_others‖ ^ 2 := by
  unfold_named_pieces
  set others := Submodule.span ℝ (range (i.removeNth x)) with others_def
  set r : E := (othersᗮ.orthogonalProjectionOnto (x i) : E) with r_def
  set entry : ℝ := (gram ℝ x)⁻¹ i i with entry_def
  obtain ⟨against_the_rows, length_of_the_picker⟩ :=
    the_column_of_the_inverse_gram_matrix_picks_out_one_row x rows_are_independent i
  set picker := ∑ j, (gram ℝ x)⁻¹ j i • x j with picker_def
  have row_is_in_the_others : ∀ j : Fin m, x (i.succAbove j) ∈ others := fun j =>
    Submodule.subset_span ⟨j, rfl⟩
  have picker_is_off_the_others : picker ∈ othersᗮ := by
    rw [Submodule.mem_orthogonal]
    intro u u_mem
    rw [others_def] at u_mem
    induction u_mem using Submodule.span_induction with
    | mem v v_mem =>
      obtain ⟨j, rfl⟩ := v_mem
      simp only [Fin.removeNth]
      rw [against_the_rows, if_neg (Fin.succAbove_ne i j)]
    | zero => simp
    | add a b _ _ ha hb => rw [inner_add_left, ha, hb, add_zero]
    | smul c a _ ha => rw [real_inner_smul_left, ha, mul_zero]
  have the_row_splits : x i - r ∈ others := by
    have : r = x i - others.starProjection (x i) := by
      rw [r_def, ← Submodule.starProjection_apply, Submodule.starProjection_orthogonal_val]
    rw [this, sub_sub_cancel]
    exact Submodule.starProjection_apply_mem _ _
  have r_is_off_the_others : r ∈ othersᗮ := by
    rw [r_def]
    exact Submodule.coe_mem _
  have picker_lies_along_r : picker = entry • r := by
    have in_the_others : picker - entry • r ∈ others := by
      have split_the_sum :
          picker - entry • r
            = entry • (x i - r)
              + ∑ j : Fin m, (gram ℝ x)⁻¹ (i.succAbove j) i • x (i.succAbove j) := by
        rw [picker_def, Fin.sum_univ_succAbove _ i, ← entry_def, smul_sub]
        abel
      rw [split_the_sum]
      exact others.add_mem (others.smul_mem _ the_row_splits)
        (others.sum_mem fun j _ => others.smul_mem _ (row_is_in_the_others j))
    have off_the_others : picker - entry • r ∈ othersᗮ :=
      (othersᗮ).sub_mem picker_is_off_the_others ((othersᗮ).smul_mem _ r_is_off_the_others)
    have itself := Submodule.inner_right_of_mem_orthogonal in_the_others off_the_others
    rw [inner_self_eq_zero] at itself
    exact sub_eq_zero.mp itself
  have one : ⟪r, picker⟫ = 1 := by
    have nothing_from_the_others : ⟪x i - r, picker⟫ = 0 :=
      Submodule.inner_right_of_mem_orthogonal the_row_splits picker_is_off_the_others
    rw [inner_sub_left, against_the_rows, if_pos rfl] at nothing_from_the_others
    linarith
  have entry_times_length : entry * ‖r‖ ^ 2 = 1 := by
    rw [picker_lies_along_r, real_inner_smul_right, real_inner_self_eq_norm_sq] at one
    exact one
  have length_ne_zero : ‖r‖ ^ 2 ≠ 0 := by
    intro h
    rw [h, mul_zero] at entry_times_length
    exact zero_ne_one entry_times_length
  have the_coerced_length : ‖othersᗮ.orthogonalProjectionOnto (x i)‖ = ‖r‖ := rfl
  rw [the_coerced_length, eq_div_iff length_ne_zero]
  exact entry_times_length

/-! ### Random rows -/

omit [BorelSpace E] in
/-- The rows are independent exactly when their Gram determinant is not zero, so
the set of independent tables is measurable. -/
theorem the_tables_with_independent_rows_are_measurable
    [BorelSpace E] :
    MeasurableSet {x : Rows → E | LinearIndependent ℝ x} := by
  have by_the_determinant :
      {x : Rows → E | LinearIndependent ℝ x} = {x : Rows → E | (gram ℝ x).det ≠ 0} := by
    ext x
    refine ⟨fun independent => ?_, fun det_ne_zero => ?_⟩
    · exact (posDef_gram_of_linearIndependent independent).det_pos.ne'
    · refine linearIndependent_of_posDef_gram (𝕜 := ℝ) ?_
      exact (posSemidef_gram ℝ x).posDef_iff_det_ne_zero.mpr det_ne_zero
  rw [by_the_determinant]
  have determinant_is_continuous : Continuous fun x : Rows → E => (gram ℝ x).det := by
    refine Continuous.matrix_det (continuous_matrix fun i j => ?_)
    simp only [gram_apply]
    fun_prop
  exact (isOpen_ne_fun determinant_is_continuous continuous_const).measurableSet

/-- A standard Gaussian vector falls in a proper subspace with probability zero. -/
theorem a_gaussian_vector_almost_never_falls_in_a_proper_subspace
    (subspace : Submodule ℝ E)
    (subspace_is_proper : Module.finrank ℝ subspace < Module.finrank ℝ E) :
    ∀ᵐ z ∂(stdGaussian E), z ∉ subspace := by
  have there_is_room : 0 < Module.finrank ℝ subspaceᗮ := by
    have := subspace.finrank_add_finrank_orthogonal
    omega
  have keeps_gaussian :
      (stdGaussian E).map subspaceᗮ.orthogonalProjectionOnto = stdGaussian subspaceᗮ := by
    refine a_map_with_orthonormal_rows_keeps_the_gaussian_standard _ fun t => ?_
    rw [Submodule.adjoint_orthogonalProjectionOnto]
    exact Submodule.orthogonalProjectionOnto_mem_subspace_eq_self t
  have off_part_is_not_zero : ∀ᵐ g ∂((stdGaussian E).map subspaceᗮ.orthogonalProjectionOnto), g ≠ 0 := by
    rw [keeps_gaussian]
    exact a_gaussian_vector_is_almost_never_zero there_is_room
  have pulled_back := ae_of_ae_map
    (subspaceᗮ.orthogonalProjectionOnto.continuous.aemeasurable) off_part_is_not_zero
  filter_upwards [pulled_back] with z off_part_ne_zero z_mem
  refine off_part_ne_zero (Submodule.orthogonalProjectionOnto_apply_of_mem_orthogonal ?_)
  rwa [Submodule.orthogonal_orthogonal]

/-- No more random rows than coordinates are linearly independent, except with
probability zero. -/
theorem random_rows_are_almost_always_independent
    (row_count : ℕ)
    (no_more_rows_than_coordinates : row_count ≤ Module.finrank ℝ E) :
    ∀ᵐ x ∂(Measure.pi fun _ : Fin row_count => stdGaussian E), LinearIndependent ℝ x := by
  induction row_count with
  | zero => exact ae_of_all _ fun x => linearIndependent_empty_type
  | succ m induction_hypothesis =>
    have split :=
      (measurePreserving_piFinSuccAbove (fun _ : Fin (m + 1) => stdGaussian E) 0).symm
    rw [← split.map_eq, ae_map_iff split.measurable.aemeasurable
      the_tables_with_independent_rows_are_measurable]
    rw [Measure.ae_prod_iff_ae_ae, Measure.ae_ae_comm]
    · filter_upwards [induction_hypothesis (by omega)] with rest rest_independent
      have span_is_proper :
          Module.finrank ℝ (Submodule.span ℝ (range rest)) < Module.finrank ℝ E := by
        rw [finrank_span_eq_card rest_independent, Fintype.card_fin]
        omega
      filter_upwards [a_gaussian_vector_almost_never_falls_in_a_proper_subspace _
        span_is_proper] with z z_outside
      have the_table :
          (MeasurableEquiv.piFinSuccAbove (fun _ : Fin (m + 1) => E) 0).symm (z, rest)
            = Fin.cons z rest := by
        simp [MeasurableEquiv.piFinSuccAbove_symm_apply, Fin.insertNthEquiv,
          Fin.insertNth_zero']
      rw [the_table, linearIndependent_finCons]
      exact ⟨rest_independent, z_outside⟩
    · exact split.measurable the_tables_with_independent_rows_are_measurable
    · exact split.measurable the_tables_with_independent_rows_are_measurable

omit [BorelSpace E] in
/-- A diagonal entry of the inverse Gram matrix is a measurable function of the
rows. -/
theorem the_diagonal_of_the_inverse_gram_matrix_is_measurable
    [BorelSpace E] (i : Rows) :
    Measurable fun x : Rows → E => (gram ℝ x)⁻¹ i i := by
  have gram_is_continuous : Continuous fun x : Rows → E => gram ℝ x := by
    refine continuous_matrix fun a b => ?_
    simp only [gram_apply]
    fun_prop
  have formula : ∀ x : Rows → E,
      (gram ℝ x)⁻¹ i i = ((gram ℝ x).det)⁻¹ * (gram ℝ x).adjugate i i := by
    intro x
    rw [Matrix.inv_def, Ring.inverse_eq_inv', Matrix.smul_apply, smul_eq_mul]
  simp_rw [formula]
  exact (gram_is_continuous.matrix_det.measurable.inv).mul
    (gram_is_continuous.matrix_adjugate.matrix_elem i i).measurable

/-- **The mean of one diagonal entry of the inverse Gram matrix of `n` standard
Gaussian rows with `D ≥ n + 2` coordinates is `1 / (D − n − 1)`.** -/
theorem the_mean_of_one_diagonal_entry_of_the_inverse_gram_matrix
    (m : ℕ)
    (two_spare_coordinates : m + 1 + 2 ≤ Module.finrank ℝ E)
    (i : Fin (m + 1)) :
    ∫⁻ x, ENNReal.ofReal ((gram ℝ x)⁻¹ i i)
        ∂(Measure.pi fun _ : Fin (m + 1) => stdGaussian E)
      = ENNReal.ofReal (1 / ((Module.finrank ℝ E : ℝ) - (m + 1) - 1)) := by
  have split :=
    (measurePreserving_piFinSuccAbove (fun _ : Fin (m + 1) => stdGaussian E) i).symm
  have entry_measurable :
      Measurable fun x : Fin (m + 1) → E => ENNReal.ofReal ((gram ℝ x)⁻¹ i i) :=
    (the_diagonal_of_the_inverse_gram_matrix_is_measurable i).ennreal_ofReal
  rw [← split.lintegral_comp entry_measurable,
    lintegral_prod_symm (μ := stdGaussian E) (ν := Measure.pi fun _ : Fin m => stdGaussian E)
      (fun pair => ENNReal.ofReal
        ((gram ℝ ((MeasurableEquiv.piFinSuccAbove (fun _ : Fin (m + 1) => E) i).symm pair))⁻¹
          i i))
      (entry_measurable.comp split.measurable).aemeasurable]
  have the_mean_over_one_row : ∀ᵐ rest ∂(Measure.pi fun _ : Fin m => stdGaussian E),
      ∫⁻ z, ENNReal.ofReal
          ((gram ℝ ((MeasurableEquiv.piFinSuccAbove (fun _ : Fin (m + 1) => E) i).symm
            (z, rest)))⁻¹ i i) ∂(stdGaussian E)
        = ENNReal.ofReal (1 / ((Module.finrank ℝ E : ℝ) - (m + 1) - 1)) := by
    filter_upwards [random_rows_are_almost_always_independent (E := E) m (by omega)]
      with rest rest_independent
    set others := Submodule.span ℝ (range rest) with others_def
    have dimension_of_the_others : Module.finrank ℝ others = m := by
      rw [others_def, finrank_span_eq_card rest_independent, Fintype.card_fin]
    have dimension_off_the_others :
        Module.finrank ℝ othersᗮ + m = Module.finrank ℝ E := by
      have := others.finrank_add_finrank_orthogonal
      omega
    have the_entry : ∀ᵐ z ∂(stdGaussian E),
        ENNReal.ofReal
            ((gram ℝ ((MeasurableEquiv.piFinSuccAbove (fun _ : Fin (m + 1) => E) i).symm
              (z, rest)))⁻¹ i i)
          = ENNReal.ofReal (1 / ‖othersᗮ.orthogonalProjectionOnto z‖ ^ 2) := by
      filter_upwards [a_gaussian_vector_almost_never_falls_in_a_proper_subspace others
        (by omega)] with z z_outside
      have the_table :
          (MeasurableEquiv.piFinSuccAbove (fun _ : Fin (m + 1) => E) i).symm (z, rest)
            = i.insertNth z rest := rfl
      rw [the_table]
      have independent : LinearIndependent ℝ (i.insertNth z rest : Fin (m + 1) → E) := by
        have moved : LinearIndependent ℝ (Fin.cons z rest : Fin (m + 1) → E) :=
          linearIndependent_finCons.mpr ⟨rest_independent, z_outside⟩
        rw [← linearIndependent_equiv (finSuccEquiv' i).symm]
        rw [← linearIndependent_equiv (finSuccEquiv m).symm] at moved
        have same : (i.insertNth z rest : Fin (m + 1) → E) ∘ (finSuccEquiv' i).symm
            = (Fin.cons z rest : Fin (m + 1) → E) ∘ (finSuccEquiv m).symm := by
          funext o
          cases o <;> simp
        rw [same]
        exact moved
      rw [the_diagonal_of_the_inverse_gram_matrix_is_one_over_the_squared_distance_from_the_other_rows
        _ independent i]
      have removed : i.removeNth (i.insertNth z rest : Fin (m + 1) → E) = rest :=
        Fin.removeNth_insertNth (α := fun _ => E) i z rest
      rw [Fin.insertNth_apply_same, removed]
    have keeps_gaussian :
        (stdGaussian E).map othersᗮ.orthogonalProjectionOnto = stdGaussian othersᗮ := by
      refine a_map_with_orthonormal_rows_keeps_the_gaussian_standard _ fun t => ?_
      rw [Submodule.adjoint_orthogonalProjectionOnto]
      exact Submodule.orthogonalProjectionOnto_mem_subspace_eq_self t
    have moved_to_the_subspace :
        ∫⁻ z, ENNReal.ofReal (1 / ‖othersᗮ.orthogonalProjectionOnto z‖ ^ 2) ∂(stdGaussian E)
          = ∫⁻ g, ENNReal.ofReal (1 / ‖g‖ ^ 2) ∂(stdGaussian othersᗮ) := by
      rw [← keeps_gaussian]
      exact (lintegral_map (f := fun g : othersᗮ => ENNReal.ofReal (1 / ‖g‖ ^ 2))
        (by fun_prop) othersᗮ.orthogonalProjectionOnto.continuous.measurable).symm
    rw [lintegral_congr_ae the_entry, moved_to_the_subspace,
      the_mean_of_one_over_the_squared_length_of_a_gaussian_vector (by omega)]
    have : (Module.finrank ℝ othersᗮ : ℝ) = (Module.finrank ℝ E : ℝ) - m := by
      rw [eq_sub_iff_add_eq]
      exact_mod_cast dimension_off_the_others
    rw [this]
    ring_nf
  rw [lintegral_congr_ae the_mean_over_one_row, lintegral_const, measure_univ, mul_one]

/-! ### The damage -/

/-- The weights of the nearest fit of the labels `labels` on the rows `x`. -/
noncomputable def GET_NEAREST_FIT_WEIGHTS
    {n : ℕ} (x : Fin n → E) (labels : EuclideanSpace ℝ (Fin n)) : E :=
  ∑ k, ((gram ℝ x)⁻¹ *ᵥ (WithLp.ofLp labels)) k • x k

/-- The mean of the squared dot product of a standard Gaussian vector with a
fixed vector is the squared length of the fixed vector. -/
theorem the_mean_square_of_a_gaussian_dot_product_is_the_squared_length
    (v : E) :
    ∫⁻ z, ENNReal.ofReal (⟪v, z⟫ ^ 2) ∂(stdGaussian E) = ENNReal.ofReal (‖v‖ ^ 2) := by
  have square_is_integrable : MemLp (fun z => ⟪v, z⟫) 2 (stdGaussian E) :=
    IsGaussian.memLp_dual (stdGaussian E) (innerSL ℝ v) 2 (by norm_num)
  have mean_is_zero : ∫ z, ⟪v, z⟫ ∂(stdGaussian E) = 0 :=
    integral_strongDual_stdGaussian (innerSL ℝ v)
  have the_mean_square : ∫ z, ⟪v, z⟫ ^ 2 ∂(stdGaussian E) = ‖v‖ ^ 2 := by
    have spread : Var[fun z => ⟪v, z⟫; stdGaussian E] = ‖innerSL ℝ v‖ ^ 2 :=
      variance_dual_stdGaussian (innerSL ℝ v)
    rw [variance_of_integral_eq_zero square_is_integrable.aemeasurable mean_is_zero,
      innerSL_apply_norm] at spread
    exact spread
  rw [← ofReal_integral_eq_lintegral_ofReal square_is_integrable.integrable_sq
    (ae_of_all _ fun z => sq_nonneg _), the_mean_square]

/-- For independent rows, the mean over the noise and a new input of the squared
output of the nearest fit of the noise is the trace of the inverse Gram
matrix. -/
theorem the_mean_squared_output_of_a_fit_of_noise_is_the_trace_of_the_inverse_gram_matrix
    {n : ℕ}
    (x : Fin n → E)
    (rows_are_independent : LinearIndependent ℝ x)
    (noise_size : ℝ) :
    ∫⁻ noise, ∫⁻ z, ENNReal.ofReal
          (⟪GET_NEAREST_FIT_WEIGHTS x (noise_size • noise), z⟫ ^ 2)
          ∂(stdGaussian E) ∂(stdGaussian (EuclideanSpace ℝ (Fin n)))
      = ENNReal.ofReal (noise_size ^ 2 * ∑ i, (gram ℝ x)⁻¹ i i) := by
  simp_rw [the_mean_square_of_a_gaussian_dot_product_is_the_squared_length]
  set fit : EuclideanSpace ℝ (Fin n) →ₗ[ℝ] E :=
    ∑ k, (((LinearMap.proj k).comp ((gram ℝ x)⁻¹).mulVecLin).comp
      (WithLp.linearEquiv 2 ℝ (Fin n → ℝ)).toLinearMap).smulRight (x k) with fit_def
  have fit_is_the_weights : ∀ labels, GET_NEAREST_FIT_WEIGHTS x labels = fit labels := by
    intro labels
    simp [fit_def, GET_NEAREST_FIT_WEIGHTS]
  set read : EuclideanSpace ℝ (Fin n) →L[ℝ] E := LinearMap.toContinuousLinearMap fit
    with read_def
  have read_is_the_fit : ∀ labels, GET_NEAREST_FIT_WEIGHTS x labels = read labels :=
    fun labels => fit_is_the_weights labels
  simp_rw [read_is_the_fit, map_smul, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs,
    ENNReal.ofReal_mul (sq_nonneg noise_size)]
  rw [lintegral_const_mul _ (by fun_prop)]
  congr 1
  set basis := stdOrthonormalBasis ℝ E with basis_def
  set unit_labels := EuclideanSpace.basisFun (Fin n) ℝ with unit_labels_def
  have by_coordinates : ∀ noise : EuclideanSpace ℝ (Fin n),
      ENNReal.ofReal (‖read noise‖ ^ 2)
        = ∑ l, ENNReal.ofReal (⟪ContinuousLinearMap.adjoint read (basis l), noise⟫ ^ 2) := by
    intro noise
    rw [← ENNReal.ofReal_sum_of_nonneg fun l _ => sq_nonneg _,
      ← basis.sum_sq_inner_right (read noise)]
    simp_rw [ContinuousLinearMap.adjoint_inner_left]
  simp_rw [by_coordinates]
  rw [lintegral_finsetSum _ fun l _ => by fun_prop]
  simp_rw [the_mean_square_of_a_gaussian_dot_product_is_the_squared_length]
  rw [← ENNReal.ofReal_sum_of_nonneg fun l _ => sq_nonneg _]
  congr 1
  have the_column : ∀ i, ‖read (unit_labels i)‖ ^ 2 = (gram ℝ x)⁻¹ i i := by
    intro i
    have the_image : read (unit_labels i) = ∑ j, (gram ℝ x)⁻¹ j i • x j := by
      rw [← read_is_the_fit]
      unfold GET_NEAREST_FIT_WEIGHTS
      refine Finset.sum_congr rfl fun k _ => ?_
      rw [unit_labels_def, EuclideanSpace.basisFun_apply, PiLp.ofLp_single,
        mulVec_single_one]
      rfl
    rw [the_image]
    exact (the_column_of_the_inverse_gram_matrix_picks_out_one_row x rows_are_independent i).2
  calc ∑ l, ‖ContinuousLinearMap.adjoint read (basis l)‖ ^ 2
      = ∑ l, ∑ i, ⟪unit_labels i, ContinuousLinearMap.adjoint read (basis l)⟫ ^ 2 := by
        exact Finset.sum_congr rfl fun l _ => (unit_labels.sum_sq_inner_right _).symm
    _ = ∑ i, ∑ l, ⟪basis l, read (unit_labels i)⟫ ^ 2 := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun l _ => ?_
        rw [ContinuousLinearMap.adjoint_inner_right, real_inner_comm]
    _ = ∑ i, (gram ℝ x)⁻¹ i i := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [basis.sum_sq_inner_right, the_column]

/-- **The damage of fitting noise with Gaussian features is
`noise_size² × n / (D − n − 1)`.** Take `n` training inputs and `D ≥ n + 2`
features, every entry standard Gaussian, and labels that are pure noise of size
`noise_size`. The mean over the training inputs, the noise and a new input of
the squared output of the nearest fit at the new input is that number. -/
theorem the_damage_of_fitting_noise_with_gaussian_features_is_n_over_d_minus_n_minus_one
    (n : ℕ)
    (two_spare_features : n + 2 ≤ Module.finrank ℝ E)
    (noise_size : ℝ) :
    let random_inputs := Measure.pi fun _ : Fin n => stdGaussian E
    let random_noise := stdGaussian (EuclideanSpace ℝ (Fin n))
    let new_input := stdGaussian E
    let damage :=
      ∫⁻ x, ∫⁻ noise, ∫⁻ z, ENNReal.ofReal
          (⟪GET_NEAREST_FIT_WEIGHTS x (noise_size • noise), z⟫ ^ 2)
          ∂new_input ∂random_noise ∂random_inputs
    let feature_count := (Module.finrank ℝ E : ℝ)
    damage = ENNReal.ofReal (noise_size ^ 2 * (n / (feature_count - n - 1))) := by
  unfold_named_pieces
  have for_fixed_inputs : ∀ᵐ x ∂(Measure.pi fun _ : Fin n => stdGaussian E),
      (∫⁻ noise, ∫⁻ z, ENNReal.ofReal
            (⟪GET_NEAREST_FIT_WEIGHTS x (noise_size • noise), z⟫ ^ 2)
            ∂(stdGaussian E) ∂(stdGaussian (EuclideanSpace ℝ (Fin n))))
        = ENNReal.ofReal (noise_size ^ 2) * ∑ i, ENNReal.ofReal ((gram ℝ x)⁻¹ i i) := by
    filter_upwards [random_rows_are_almost_always_independent (E := E) n (by omega)]
      with x independent
    have diagonal_is_not_negative : ∀ i, 0 ≤ (gram ℝ x)⁻¹ i i := fun i =>
      (posDef_gram_of_linearIndependent (𝕜 := ℝ) independent).inv.diag_pos.le
    rw [the_mean_squared_output_of_a_fit_of_noise_is_the_trace_of_the_inverse_gram_matrix x
      independent noise_size, ENNReal.ofReal_mul (sq_nonneg _),
      ENNReal.ofReal_sum_of_nonneg fun i _ => diagonal_is_not_negative i]
  rw [lintegral_congr_ae for_fixed_inputs,
    lintegral_const_mul _ (Finset.measurable_sum _ fun i _ =>
      (the_diagonal_of_the_inverse_gram_matrix_is_measurable i).ennreal_ofReal),
    lintegral_finsetSum _ fun i _ =>
      (the_diagonal_of_the_inverse_gram_matrix_is_measurable i).ennreal_ofReal]
  have each_entry : ∀ i : Fin n,
      ∫⁻ x, ENNReal.ofReal ((gram ℝ x)⁻¹ i i) ∂(Measure.pi fun _ : Fin n => stdGaussian E)
        = ENNReal.ofReal (1 / ((Module.finrank ℝ E : ℝ) - n - 1)) := by
    intro i
    obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by have := i.pos; omega⟩
    rw [the_mean_of_one_diagonal_entry_of_the_inverse_gram_matrix m two_spare_features i]
    push_cast
    rfl
  simp_rw [each_entry]
  rw [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    ← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul (Nat.cast_nonneg n),
    ← ENNReal.ofReal_mul (sq_nonneg _)]
  congr 1
  ring

end GaussianJunk

end SquigglyLine
