/-
# The Hessian under rescaling, and the least sharpness of a chain of weights

**The Hessian scaled by the weights does not move.** Multiply each weight `i` by
its own positive number `s i`, and suppose the loss is the same there, for all
weights. That is, `loss = loss ∘ S` for the linear map `S`. Differentiating twice
on both sides, the second derivative at `w` along `(u, v)` is the second
derivative at `S w` along `(S u, S v)`. With `u` and `v` the directions of the
weights `i` and `j` this reads `H_ij(w) = s_i s_j H_ij(S w)`. Since
`(S w)_i = s_i w_i`, the product `w_i H_ij w_j` is the same at both points.

**A chain of `L` weights.** The model is `(w_1 ⋯ w_L) × input`. Along the line
`w + t u` the loss is `(p(t) - y)² / 2`, and where `p(0) = y` its second
derivative at zero is `p'(0)²`, with `p'(0) = Σ g_i u_i` and `g_i` the input
times the product of the other weights. So the largest second derivative over
unit directions, the sharpness, is `|g|² = Σ g_i²`. At a fit with `y ≠ 0` every
weight is not zero and `g_i = y / w_i`. The product of the `g_i²` is
`y^(2 (L - 1)) × input²`, the same at every fit, so by the inequality of the
arithmetic and geometric means `Σ g_i²` is at least `L` times its `L`-th root,
with equality when the `g_i`, and so the weights, are equal in size.

Definitions: `GET_CHAIN_SLOPE`.
-/
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.MeanInequalities
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace HessianScale

/-- **A positive rescaling of each weight keeps the Hessian scaled by the
weights.** `w i × w j × H i j` is the same before and after. -/
theorem a_positive_rescaling_of_each_weight_keeps_the_hessian_scaled_by_the_weights
    {Index : Type*} [Fintype Index] [DecidableEq Index]
    (loss : (Index → ℝ) → ℝ) (scale : Index → ℝ)
    (scale_is_positive : ∀ i, 0 < scale i)
    (the_loss_does_not_see_the_scale : ∀ w, loss (fun i => scale i * w i) = loss w)
    (weights : Index → ℝ) (i j : Index) :
    let rescaled := fun k => scale k * weights k
    let get_hessian_entry := fun (at_weights : Index → ℝ) =>
      iteratedFDeriv ℝ 2 loss at_weights ![Pi.single i 1, Pi.single j 1]
    rescaled i * rescaled j * get_hessian_entry rescaled
      = weights i * weights j * get_hessian_entry weights := by
  intro rescaled get_hessian_entry
  let rescale : (Index → ℝ) ≃L[ℝ] (Index → ℝ) :=
    ContinuousLinearEquiv.piCongrRight fun k =>
      ContinuousLinearEquiv.smulLeft (Units.mk0 (scale k) (scale_is_positive k).ne')
  have same_loss : loss ∘ rescale = loss :=
    funext fun w => the_loss_does_not_see_the_scale w
  have chain := rescale.iteratedFDerivWithin_comp_right loss
    (s := Set.univ) uniqueDiffOn_univ (x := weights) (Set.mem_univ _) 2
  rw [Set.preimage_univ, iteratedFDerivWithin_univ, iteratedFDerivWithin_univ,
    same_loss] at chain
  have along_one : ∀ k, rescale (Pi.single k 1) = scale k • Pi.single k (1 : ℝ) := by
    intro k
    funext m
    show scale m * Pi.single (M := fun _ => ℝ) k 1 m = scale k * Pi.single (M := fun _ => ℝ) k 1 m
    by_cases h : m = k
    · rw [h]
    · rw [Pi.single_eq_of_ne h, mul_zero, mul_zero]
  have entry : get_hessian_entry weights
      = scale i * scale j * get_hessian_entry rescaled := by
    have directions : (fun k => rescale (![Pi.single i 1, Pi.single j 1] k))
        = fun k => (![scale i, scale j] k) • (![Pi.single i 1, Pi.single j (1 : ℝ)] k) := by
      funext k
      fin_cases k <;> simp [along_one]
    have both := congrArg (fun form => form ![Pi.single i 1, Pi.single j (1 : ℝ)]) chain
    simp only [ContinuousMultilinearMap.compContinuousLinearMap_apply,
      ContinuousLinearEquiv.coe_coe] at both
    rw [directions, ContinuousMultilinearMap.map_smul_univ, Fin.prod_univ_two,
      show rescale weights = rescaled from rfl] at both
    simpa [get_hessian_entry, rescaled, rescale, smul_eq_mul] using both
  rw [entry]
  simp only [rescaled]
  ring

/-! ### A chain of weights -/

variable {L : ℕ}

/-- The slope of the output of the chain in weight `i`: the input times the
product of the other weights. -/
def GET_CHAIN_SLOPE (input : ℝ) (weights : Fin L → ℝ) (i : Fin L) : ℝ :=
  input * ∏ j ∈ Finset.univ.erase i, weights j

/-- **The second derivative of the loss of a chain along a line, at a fit, is the
square of the slope of the output.** -/
theorem at_a_fit_the_curvature_of_the_loss_along_a_direction_is_the_squared_output_slope
    (input target : ℝ) (weights direction : Fin L → ℝ)
    (the_chain_fits : (∏ i, weights i) * input = target) :
    let get_loss := fun t : ℝ =>
      ((∏ i, (weights i + t * direction i)) * input - target) ^ 2 / 2
    deriv (deriv get_loss) 0
      = (∑ i, GET_CHAIN_SLOPE input weights i * direction i) ^ 2 := by
  intro get_loss
  set miss := fun t : ℝ => (∏ i, (weights i + t * direction i)) * input - target
    with miss_def
  set slope := fun t : ℝ =>
    (∑ i, (∏ j ∈ Finset.univ.erase i, (weights j + t * direction j)) * direction i) * input
    with slope_def
  have each_factor : ∀ (t : ℝ) (i : Fin L),
      HasDerivAt (fun s => weights i + s * direction i) (direction i) t := by
    intro t i
    have line := ((hasDerivAt_id t).mul_const (direction i)).const_add (weights i)
    rw [one_mul] at line
    exact line
  have miss_slope : ∀ t, HasDerivAt miss (slope t) t := by
    intro t
    have product := HasDerivAt.fun_finsetProd (u := Finset.univ)
      fun i (_ : i ∈ Finset.univ) => each_factor t i
    exact (product.mul_const input).sub_const target
  have loss_slope : deriv get_loss = fun t => miss t * slope t := by
    funext t
    have squared := ((miss_slope t).pow 2).div_const 2
    have : HasDerivAt get_loss (miss t * slope t) t := by
      refine squared.congr_deriv ?_
      push_cast; ring
    exact this.deriv
  have slope_is_smooth : DifferentiableAt ℝ slope 0 := by
    refine (DifferentiableAt.fun_sum fun i _ => ?_).mul_const _
    refine (HasDerivAt.fun_finsetProd fun j _ => each_factor 0 j).differentiableAt.mul_const _
  have miss_at_start : miss 0 = 0 := by
    simp only [miss_def, zero_mul, add_zero, the_chain_fits, sub_self]
  have slope_at_start : slope 0 = ∑ i, GET_CHAIN_SLOPE input weights i * direction i := by
    simp only [slope_def, zero_mul, add_zero, GET_CHAIN_SLOPE]
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun i _ => by ring
  have second := (miss_slope 0).mul slope_is_smooth.hasDerivAt
  have second' : deriv (fun t => miss t * slope t) 0
      = slope 0 * slope 0 + miss 0 * deriv slope 0 := second.deriv
  rw [loss_slope, second', miss_at_start, slope_at_start]
  ring

/-- **The sharpness of a fit of a chain** is the sum of the squared slopes: it is
the largest curvature of the loss over directions of length one. -/
theorem the_sharpness_of_a_fit_of_a_chain_is_the_sum_of_the_squared_slopes
    (input target : ℝ) (weights : Fin L → ℝ)
    (the_chain_fits : (∏ i, weights i) * input = target)
    (some_slope : ∑ i, GET_CHAIN_SLOPE input weights i ^ 2 ≠ 0) :
    let sharpness := ∑ i, GET_CHAIN_SLOPE input weights i ^ 2
    let get_curvature := fun direction : Fin L → ℝ =>
      deriv (deriv fun t : ℝ =>
        ((∏ i, (weights i + t * direction i)) * input - target) ^ 2 / 2) 0
    IsGreatest (get_curvature '' {direction | ∑ i, direction i ^ 2 = 1}) sharpness := by
  intro sharpness get_curvature
  have curvature : ∀ direction, get_curvature direction
      = (∑ i, GET_CHAIN_SLOPE input weights i * direction i) ^ 2 := fun direction =>
    at_a_fit_the_curvature_of_the_loss_along_a_direction_is_the_squared_output_slope
      input target weights direction the_chain_fits
  have positive : 0 < sharpness :=
    lt_of_le_of_ne (Finset.sum_nonneg fun _ _ => sq_nonneg _) (Ne.symm some_slope)
  have root_pos : 0 < Real.sqrt sharpness := Real.sqrt_pos.mpr positive
  refine ⟨⟨fun i => GET_CHAIN_SLOPE input weights i / Real.sqrt sharpness, ?_, ?_⟩, ?_⟩
  · show ∑ i, (GET_CHAIN_SLOPE input weights i / Real.sqrt sharpness) ^ 2 = 1
    simp_rw [div_pow, Real.sq_sqrt positive.le, ← Finset.sum_div]
    exact div_self some_slope
  · rw [curvature]
    have along : ∑ i, GET_CHAIN_SLOPE input weights i
        * (GET_CHAIN_SLOPE input weights i / Real.sqrt sharpness)
        = sharpness / Real.sqrt sharpness := by
      simp_rw [← mul_div_assoc, ← sq, ← Finset.sum_div]
      rfl
    rw [along, Real.div_sqrt, Real.sq_sqrt positive.le]
  · rintro _ ⟨direction, unit_length, rfl⟩
    rw [curvature]
    have cauchy := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (GET_CHAIN_SLOPE input weights) direction
    rw [show ∑ i, direction i ^ 2 = 1 from unit_length, mul_one] at cauchy
    exact cauchy

/-- **The least sharpness of a fit of `L` weights in a row**, reached when the
weights are equal in size. -/
theorem the_least_sharpness_of_a_fit_of_weights_in_a_row_is_reached_when_they_are_equal_in_size
    (L_is_positive : 0 < L) (input target : ℝ) (input_ne_zero : input ≠ 0)
    (target_ne_zero : target ≠ 0) :
    let get_sharpness := fun weights : Fin L → ℝ =>
      ∑ i, GET_CHAIN_SLOPE input weights i ^ 2
    let fits := fun weights : Fin L → ℝ => (∏ i, weights i) * input = target
    let least := L * (target ^ (2 * (L - 1)) * input ^ 2) ^ ((L : ℝ)⁻¹)
    (∀ weights, fits weights → least ≤ get_sharpness weights)
      ∧ (∀ weights, fits weights → (∀ i j, |weights i| = |weights j|) →
          get_sharpness weights = least)
      ∧ ∃ weights, fits weights ∧ ∀ i j, |weights i| = |weights j| := by
  intro get_sharpness fits least
  have count_ne : (L : ℝ) ≠ 0 := by exact_mod_cast L_is_positive.ne'
  have each_slope : ∀ weights, fits weights → ∀ i,
      weights i ≠ 0 ∧ GET_CHAIN_SLOPE input weights i = target / weights i := by
    intro weights it_fits i
    have split := Finset.mul_prod_erase Finset.univ weights (Finset.mem_univ i)
    have whole : weights i * GET_CHAIN_SLOPE input weights i = target := by
      rw [GET_CHAIN_SLOPE, ← it_fits, ← split]; ring
    have nonzero : weights i ≠ 0 := fun zero => target_ne_zero (by rw [← whole, zero, zero_mul])
    exact ⟨nonzero, by rw [eq_div_iff nonzero, mul_comm, whole]⟩
  have product_of_squares : ∀ weights, fits weights →
      ∏ i, GET_CHAIN_SLOPE input weights i ^ 2 = target ^ (2 * (L - 1)) * input ^ 2 := by
    intro weights it_fits
    have product_ne : (∏ i, weights i) ≠ 0 :=
      Finset.prod_ne_zero_iff.mpr fun i _ => (each_slope weights it_fits i).1
    simp_rw [(each_slope weights it_fits _).2, div_pow]
    rw [Finset.prod_div_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin,
      Finset.prod_pow, div_eq_iff (pow_ne_zero _ product_ne), ← pow_mul]
    have exponent : 2 * L = 2 * (L - 1) + 2 := by omega
    rw [exponent, pow_add, ← it_fits]
    ring
  have lower : ∀ weights, fits weights → least ≤ get_sharpness weights := by
    intro weights it_fits
    have means := Real.geom_mean_le_arith_mean_weighted Finset.univ
      (fun _ : Fin L => (L : ℝ)⁻¹) (fun i => GET_CHAIN_SLOPE input weights i ^ 2)
      (fun _ _ => by positivity) (by simp [count_ne]) (fun _ _ => sq_nonneg _)
    rw [Real.finsetProd_rpow _ _ (fun _ _ => sq_nonneg _), product_of_squares weights it_fits,
      ← Finset.mul_sum] at means
    have scaled := mul_le_mul_of_nonneg_left means (Nat.cast_nonneg (α := ℝ) L)
    rwa [mul_inv_cancel_left₀ count_ne] at scaled
  have equal_sizes : ∀ weights, fits weights → (∀ i j, |weights i| = |weights j|) →
      get_sharpness weights = least := by
    intro weights it_fits same_size
    let first : Fin L := ⟨0, L_is_positive⟩
    set common := GET_CHAIN_SLOPE input weights first ^ 2 with common_def
    have all_common : ∀ i, GET_CHAIN_SLOPE input weights i ^ 2 = common := by
      intro i
      rw [common_def, (each_slope weights it_fits i).2, (each_slope weights it_fits first).2,
        div_pow, div_pow, ← sq_abs (weights i), ← sq_abs (weights first), same_size i first]
    have root : (target ^ (2 * (L - 1)) * input ^ 2) ^ ((L : ℝ)⁻¹) = common := by
      rw [← product_of_squares weights it_fits]
      simp_rw [all_common]
      rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin]
      exact Real.pow_rpow_inv_natCast (sq_nonneg _) L_is_positive.ne'
    simp only [get_sharpness, least, root, all_common]
    simp
  refine ⟨lower, equal_sizes, ?_⟩
  set ratio := target / input with ratio_def
  have ratio_ne : ratio ≠ 0 := div_ne_zero target_ne_zero input_ne_zero
  set size := |ratio| ^ ((L : ℝ)⁻¹) with size_def
  have size_pow : size ^ L = |ratio| :=
    Real.rpow_inv_natCast_pow (abs_nonneg _) L_is_positive.ne'
  have size_nonneg : 0 ≤ size := Real.rpow_nonneg (abs_nonneg _) _
  let first : Fin L := ⟨0, L_is_positive⟩
  set sign : ℝ := if 0 ≤ ratio then 1 else -1 with sign_def
  have sign_size : |sign| = 1 := by rw [sign_def]; split_ifs <;> simp
  have signed : sign * |ratio| = ratio := by
    rw [sign_def]; split_ifs with h
    · rw [one_mul, abs_of_nonneg h]
    · rw [abs_of_neg (not_le.mp h)]; ring
  refine ⟨fun i => (if i = first then sign else 1) * size, ?_, ?_⟩
  · show (∏ i, (if i = first then sign else 1) * size) * input = target
    rw [Finset.prod_mul_distrib, Finset.prod_ite_eq' Finset.univ first (fun _ => sign),
      ite_eq_left (Finset.mem_univ _), Finset.prod_const, Finset.card_univ, Fintype.card_fin,
      size_pow, signed, ratio_def, div_mul_cancel₀ _ input_ne_zero]
  · have each : ∀ i : Fin L, |(if i = first then sign else 1) * size| = size := by
      intro i
      rw [abs_mul, abs_of_nonneg size_nonneg]
      split_ifs <;> simp [sign_size]
    intro i j
    simp only [each]

end HessianScale

end SquigglyLine
