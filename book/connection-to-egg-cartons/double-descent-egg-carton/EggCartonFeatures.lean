/-
The egg carton's features: what can be proved about double descent on them.

The experiment on this page fits the output weights of a model whose features
are a wave across times a wave up, `sin(jπx + phase) × sin(kπy + phase)`,
scaled by a height for the pair `(j, k)`. Its test error is measured. These
are the statements around it that need no data.

* **One term is four features.** `height × sin(a + φ) × sin(b + ψ)` is a
  weighted sum of the four products of `sin` and `cos` of `a` and of `b`, by
  the addition formula twice. So fitting the four weights can reach every
  phase. The converse fails: four weights are one term exactly when
  `w_ss × w_cc = w_sc × w_cs`, and otherwise they are two or more.
* **Scaling a feature does not change a least-squares fit.** A fit with the
  scaled features and weights `v` is the fit with the plain features and
  weights `scale × v`. When only one set of weights fits best (the features
  are independent on the training points, below the threshold), the two
  fitted surfaces are the same everywhere.
* **Past the threshold the travel never rises.** A fit with fewer features is
  a fit with more, with zeros for the new weights. So the shortest fit can
  only get shorter as features are added. Below the threshold there is no
  such rule: a second feature can shorten a least-squares fit.
* **The slope of one term.** `sin a sin b` is half of
  `cos(a − b) − cos(a + b)`, so it changes by at most the larger of the two
  angle changes. With heights `1/(j+k)` the steepest slope of the term
  `(j, k)` is `π × max(j,k) / (j+k)`, always between `π/2` and `π`.
* **The squared heights.** Over all pairs, the squares of `1/(j k)` have a
  finite sum and the squares of `1/(j+k)` do not.

Definitions:

| Name                  | Meaning                                          |
|-----------------------|--------------------------------------------------|
| `FIT_LOSS`            | squared error of output weights on the data      |
| `IS_LEAST_SQUARES_FIT`| no other weights have less squared error         |
| `GET_SHORTEST_FIT`    | least length of weights that fit the targets     |
| `GET_EGG_TERM`        | one product of two sine waves, times a height    |

Theorems:

* `one_egg_carton_term_is_a_weighted_sum_of_four_products_of_waves`
* `four_weights_make_one_egg_carton_term_exactly_when_the_cross_products_agree`
* `fitting_scaled_features_is_fitting_plain_features_with_scaled_weights`
* `scaling_the_features_does_not_change_a_fit_that_is_the_only_best_one`
* `the_shortest_fit_never_gets_longer_as_features_are_added`
* `below_the_threshold_a_new_feature_can_shorten_the_least_squares_fit`
* `a_product_of_two_sines_changes_by_at_most_the_larger_angle_change`
* `the_steepest_slope_of_an_egg_term_is_its_height_times_the_larger_frequency`
* `with_heights_one_over_j_plus_k_every_term_has_nearly_the_same_slope`
* `squared_heights_one_over_j_times_k_have_a_finite_sum`
* `squared_heights_one_over_j_plus_k_have_no_finite_sum`
-/
import «connection-to-egg-cartons».«double-descent-egg-carton».DoubleDescentShape
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.PSeries
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

namespace SquigglyLine

open Real

section FourProducts

/-- **One egg-carton term is a weighted sum of four features.** At any height
and any two phases, the term is the four products of `sin` and `cos`, with
weights made from the height and the phases. -/
theorem one_egg_carton_term_is_a_weighted_sum_of_four_products_of_waves
    (height phase_across phase_up across up : ℝ) :
    let weight_sin_sin := height * cos phase_across * cos phase_up
    let weight_sin_cos := height * cos phase_across * sin phase_up
    let weight_cos_sin := height * sin phase_across * cos phase_up
    let weight_cos_cos := height * sin phase_across * sin phase_up
    height * sin (across + phase_across) * sin (up + phase_up)
      = weight_sin_sin * (sin across * sin up)
        + weight_sin_cos * (sin across * cos up)
        + weight_cos_sin * (cos across * sin up)
        + weight_cos_cos * (cos across * cos up) := by
  unfold_named_pieces
  rw [sin_add, sin_add]
  ring

/-- Every pair of numbers is a length times a point on the circle. -/
private theorem every_pair_is_a_length_and_an_angle (x y : ℝ) :
    ∃ length angle : ℝ, x = length * cos angle ∧ y = length * sin angle := by
  refine ⟨‖(⟨x, y⟩ : ℂ)‖, Complex.arg ⟨x, y⟩, ?_, ?_⟩
  · rw [Complex.norm_mul_cos_arg]
  · rw [Complex.norm_mul_sin_arg]

/-- **Four weights are one egg-carton term exactly when their cross products
agree.** So fitting the four weights reaches every phase of one term, and
also sums that no single term gives. -/
theorem four_weights_make_one_egg_carton_term_exactly_when_the_cross_products_agree
    (weight_sin_sin weight_sin_cos weight_cos_sin weight_cos_cos : ℝ) :
    let is_one_term :=
      ∃ height phase_across phase_up : ℝ,
        weight_sin_sin = height * cos phase_across * cos phase_up ∧
        weight_sin_cos = height * cos phase_across * sin phase_up ∧
        weight_cos_sin = height * sin phase_across * cos phase_up ∧
        weight_cos_cos = height * sin phase_across * sin phase_up
    let cross_products_agree :=
      weight_sin_sin * weight_cos_cos = weight_sin_cos * weight_cos_sin
    is_one_term ↔ cross_products_agree := by
  unfold_named_pieces
  constructor
  · rintro ⟨height, phase_across, phase_up, rfl, rfl, rfl, rfl⟩
    ring
  intro agree
  by_cases first_row_zero : weight_sin_sin = 0 ∧ weight_sin_cos = 0
  · -- Only the cosine across is used: its phase is a quarter turn.
    obtain ⟨length, angle, across_eq, up_eq⟩ :=
      every_pair_is_a_length_and_an_angle weight_cos_sin weight_cos_cos
    refine ⟨length, π / 2, angle, ?_, ?_, ?_, ?_⟩
    all_goals
      simp [first_row_zero.1, first_row_zero.2, ← across_eq, ← up_eq]
  -- The second row is a multiple of the first.
  have squares_ne : weight_sin_sin ^ 2 + weight_sin_cos ^ 2 ≠ 0 := by
    intro zero
    apply first_row_zero
    constructor <;> nlinarith [sq_nonneg weight_sin_sin,
      sq_nonneg weight_sin_cos]
  let multiple :=
    (weight_cos_sin * weight_sin_sin + weight_cos_cos * weight_sin_cos)
      / (weight_sin_sin ^ 2 + weight_sin_cos ^ 2)
  have second_from_sin : weight_cos_sin = multiple * weight_sin_sin := by
    simp only [multiple]
    rw [div_mul_eq_mul_div, eq_div_iff squares_ne]
    linear_combination -weight_sin_cos * agree
  have second_from_cos : weight_cos_cos = multiple * weight_sin_cos := by
    simp only [multiple]
    rw [div_mul_eq_mul_div, eq_div_iff squares_ne]
    linear_combination weight_sin_sin * agree
  obtain ⟨length_up, phase_up, sin_eq, cos_eq⟩ :=
    every_pair_is_a_length_and_an_angle weight_sin_sin weight_sin_cos
  obtain ⟨length_across, phase_across, one_eq, multiple_eq⟩ :=
    every_pair_is_a_length_and_an_angle 1 multiple
  refine ⟨length_across * length_up, phase_across, phase_up, ?_, ?_, ?_, ?_⟩
  · linear_combination sin_eq + length_up * cos phase_up * one_eq
  · linear_combination cos_eq + length_up * sin phase_up * one_eq
  · rw [second_from_sin, multiple_eq, sin_eq]; ring
  · rw [second_from_cos, multiple_eq, cos_eq]; ring

end FourProducts

section Scaling

variable {Input Feature Point : Type*} [Fintype Feature] [Fintype Point]

/-- The squared error of output weights on the training points. -/
noncomputable abbrev FIT_LOSS
    (features : Input → Feature → ℝ)
    (inputs : Point → Input)
    (targets : Point → ℝ)
    (weights : Feature → ℝ) : ℝ :=
  ∑ point, (∑ j, weights j * features (inputs point) j - targets point) ^ 2

/-- No other output weights have less squared error. -/
abbrev IS_LEAST_SQUARES_FIT
    (features : Input → Feature → ℝ)
    (inputs : Point → Input)
    (targets : Point → ℝ)
    (weights : Feature → ℝ) : Prop :=
  ∀ other, FIT_LOSS features inputs targets weights
    ≤ FIT_LOSS features inputs targets other

/-- **Fitting scaled features is fitting the plain ones with scaled weights.**
If no feature is scaled by zero, `weights` fit the scaled features best
exactly when `scale × weights` fit the plain features best, and the two
models predict the same at every input. -/
theorem fitting_scaled_features_is_fitting_plain_features_with_scaled_weights
    (features : Input → Feature → ℝ)
    (scale : Feature → ℝ)
    (scale_ne_zero : ∀ j, scale j ≠ 0)
    (inputs : Point → Input)
    (targets : Point → ℝ)
    (weights : Feature → ℝ) :
    let scaled_features := fun input j => scale j * features input j
    let scaled_weights  := fun j => scale j * weights j
    (IS_LEAST_SQUARES_FIT scaled_features inputs targets weights
        ↔ IS_LEAST_SQUARES_FIT features inputs targets scaled_weights)
      ∧ ∀ input, ∑ j, weights j * scaled_features input j
          = ∑ j, scaled_weights j * features input j := by
  unfold_named_pieces
  have same_prediction (w : Feature → ℝ) (input : Input) :
      ∑ j, w j * (scale j * features input j)
        = ∑ j, scale j * w j * features input j :=
    Finset.sum_congr rfl (fun _ _ => by ring)
  have same_loss (w : Feature → ℝ) :
      FIT_LOSS (fun input j => scale j * features input j) inputs targets w
        = FIT_LOSS features inputs targets (fun j => scale j * w j) := by
    unfold FIT_LOSS
    simp only [same_prediction]
  refine ⟨⟨fun best other => ?_, fun best other => ?_⟩,
    same_prediction weights⟩
  · have at_divided := best (fun j => other j / scale j)
    rw [same_loss, same_loss] at at_divided
    simpa only [mul_div_cancel₀ _ (scale_ne_zero _)] using at_divided
  · rw [same_loss, same_loss]
    exact best _

/-- **A fit that is the only best one is not changed by scaling.** Suppose no
two different weight vectors give the same outputs on the training points (the
features are independent there). Then the best fit with the plain features and
the best fit with the scaled ones are the same function, at every input. -/
theorem scaling_the_features_does_not_change_a_fit_that_is_the_only_best_one
    (features : Input → Feature → ℝ)
    (scale : Feature → ℝ)
    (scale_ne_zero : ∀ j, scale j ≠ 0)
    (inputs : Point → Input)
    (targets : Point → ℝ)
    (independent : ∀ weights : Feature → ℝ,
      (∀ point, ∑ j, weights j * features (inputs point) j = 0) →
      weights = 0)
    (plain_fit scaled_fit : Feature → ℝ) :
    let scaled_features := fun input j => scale j * features input j
    IS_LEAST_SQUARES_FIT features inputs targets plain_fit →
    IS_LEAST_SQUARES_FIT scaled_features inputs targets scaled_fit →
    ∀ input, ∑ j, scaled_fit j * scaled_features input j
      = ∑ j, plain_fit j * features input j := by
  unfold_named_pieces
  intro plain_best scaled_best input
  have carried :=
    fitting_scaled_features_is_fitting_plain_features_with_scaled_weights
      features scale scale_ne_zero inputs targets scaled_fit
  have other_best := carried.1.mp scaled_best
  set other_fit := fun j => scale j * scaled_fit j
  -- Halfway between two best fits the loss is lower by a quarter of the
  -- squared gap between their outputs.
  let middle := fun j => (plain_fit j + other_fit j) / 2
  let gap := fun point =>
    ∑ j, (plain_fit j - other_fit j) * features (inputs point) j
  have middle_loss :
      FIT_LOSS features inputs targets middle
        = (FIT_LOSS features inputs targets plain_fit
            + FIT_LOSS features inputs targets other_fit) / 2
          - (∑ point, gap point ^ 2) / 4 := by
    unfold FIT_LOSS
    rw [← Finset.sum_add_distrib, Finset.sum_div, Finset.sum_div,
      ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl (fun point _ => ?_)
    have middle_output :
        ∑ j, middle j * features (inputs point) j
          = (∑ j, plain_fit j * features (inputs point) j
              + ∑ j, other_fit j * features (inputs point) j) / 2 := by
      rw [← Finset.sum_add_distrib, Finset.sum_div]
      exact Finset.sum_congr rfl (fun _ _ => by simp only [middle]; ring)
    have gap_output :
        gap point
          = ∑ j, plain_fit j * features (inputs point) j
              - ∑ j, other_fit j * features (inputs point) j := by
      rw [← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl (fun _ _ => by ring)
    rw [middle_output, gap_output]
    ring
  have gap_zero : ∑ point, gap point ^ 2 = 0 := by
    have nonneg : 0 ≤ ∑ point, gap point ^ 2 :=
      Finset.sum_nonneg (fun _ _ => sq_nonneg _)
    have := plain_best middle
    have := plain_best other_fit
    have := other_best plain_fit
    linarith
  have same_weights : (fun j => plain_fit j - other_fit j) = 0 := by
    apply independent
    intro point
    have := (Finset.sum_eq_zero_iff_of_nonneg
      (fun _ _ => sq_nonneg _)).mp gap_zero point (Finset.mem_univ _)
    exact pow_eq_zero_iff two_ne_zero |>.mp this
  have other_is_plain : other_fit = plain_fit := by
    funext j
    have := congrFun same_weights j
    simp only [Pi.zero_apply] at this
    linarith
  rw [carried.2 input]
  exact Finset.sum_congr rfl (fun j _ => by rw [other_is_plain])

end Scaling

section ShortestFit

variable {Outputs : Type*}
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]

/-- The least length of output weights on the first `parameter_count`
features that give exactly the targets. -/
noncomputable abbrev GET_SHORTEST_FIT
    (columns : ℕ → Outputs)
    (targets : Outputs)
    (parameter_count : ℕ) : ℝ :=
  sInf (norm ''
    {weights | MAKE_FEATURE_PREDICT columns parameter_count weights = targets})

/-- **Once the targets can be fitted, more features never lengthen the
shortest fit.** A fit with fewer features is a fit with more, with zeros for
the new weights. -/
theorem the_shortest_fit_never_gets_longer_as_features_are_added
    (columns : ℕ → Outputs)
    (targets : Outputs)
    (parameter_count later_count : ℕ)
    (count_grows : parameter_count ≤ later_count)
    (can_fit : ∃ weights,
      MAKE_FEATURE_PREDICT columns parameter_count weights = targets) :
    let shortest := GET_SHORTEST_FIT columns targets
    shortest later_count ≤ shortest parameter_count := by
  unfold_named_pieces
  obtain ⟨extra_count, rfl⟩ := Nat.exists_eq_add_of_le count_grows
  obtain ⟨some_fit, some_fits⟩ := can_fit
  apply le_csInf ⟨_, Set.mem_image_of_mem norm
    (show some_fit ∈ {w | MAKE_FEATURE_PREDICT columns parameter_count w
      = targets} from some_fits)⟩
  rintro _ ⟨weights, fits, rfl⟩
  let padded : EuclideanSpace ℝ (Fin (parameter_count + extra_count)) :=
    WithLp.toLp 2
      (Fin.append (fun j => weights j) (0 : Fin extra_count → ℝ))
  have same_length : ‖padded‖ = ‖weights‖ := by
    have : ‖padded‖ ^ 2 = ‖weights‖ ^ 2 := by
      simp [padded, EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_add]
    exact (pow_left_inj₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).mp this
  have still_fits :
      MAKE_FEATURE_PREDICT columns (parameter_count + extra_count) padded
        = targets := by
    rw [← show MAKE_FEATURE_PREDICT columns parameter_count weights = targets
      from fits]
    simp only [feature_predict_equals_weighted_sum_of_columns]
    simp [padded, Fin.sum_univ_add]
  rw [← same_length]
  exact csInf_le ⟨0, by rintro _ ⟨w, -, rfl⟩; positivity⟩
    ⟨padded, still_fits, rfl⟩

/-- **Below the threshold there is no such rule.** Three training points, a
weak first feature and a second one that is the targets: the only best fit
with one feature has weight 10, and with two features a fit of length 1 has
no error at all. -/
theorem below_the_threshold_a_new_feature_can_shorten_the_least_squares_fit :
    let features : Fin 3 → Fin 2 → ℝ := ![![1 / 10, 1], ![0, 1], ![0, 0]]
    let targets : Fin 3 → ℝ := ![1, 1, 0]
    let one_feature := fun point (_ : Fin 1) => features point 0
    (∀ weights, IS_LEAST_SQUARES_FIT one_feature id targets weights →
        weights 0 = 10)
      ∧ FIT_LOSS features id targets ![0, 1] = 0 := by
  unfold_named_pieces
  constructor
  · intro weights best
    have at_ten := best (fun _ => 10)
    simp [FIT_LOSS, Fin.sum_univ_three] at at_ten
    have : (weights 0 - 10) ^ 2 ≤ 0 := by nlinarith
    have := pow_eq_zero_iff two_ne_zero |>.mp
      (le_antisymm this (sq_nonneg _))
    linarith
  · simp [FIT_LOSS, Fin.sum_univ_three]

end ShortestFit

section Slopes

/-- **A product of two sines changes by at most the larger angle change.**
It is half of `cos(a − b) − cos(a + b)`, and half the sum of `|Δa − Δb|` and
`|Δa + Δb|` is the larger of `|Δa|` and `|Δb|`. -/
theorem a_product_of_two_sines_changes_by_at_most_the_larger_angle_change
    (a b a' b' : ℝ) :
    |sin a * sin b - sin a' * sin b'| ≤ max |a - a'| |b - b'| := by
  have as_cosines (p q : ℝ) :
      sin p * sin q = (cos (p - q) - cos (p + q)) / 2 := by
    rw [cos_sub, cos_add]; ring
  have cos_close (p q : ℝ) : |cos p - cos q| ≤ |p - q| := by
    exact Real.abs_cos_sub_cos_le p q
  have difference := cos_close (a - b) (a' - b')
  have total := cos_close (a + b) (a' + b')
  rw [show a - b - (a' - b') = (a - a') - (b - b') by ring] at difference
  rw [show a + b - (a' + b') = (a - a') + (b - b') by ring] at total
  have half_sum :
      |(a - a') - (b - b')| + |(a - a') + (b - b')|
        ≤ 2 * max |a - a'| |b - b'| := by
    have := le_max_left |a - a'| |b - b'|
    have := le_max_right |a - a'| |b - b'|
    rcases abs_cases ((a - a') - (b - b')) with ⟨h, _⟩ | ⟨h, _⟩ <;>
    rcases abs_cases ((a - a') + (b - b')) with ⟨k, _⟩ | ⟨k, _⟩ <;>
    rw [h, k] <;>
    linarith [le_abs_self (a - a'), neg_le_abs (a - a'),
      le_abs_self (b - b'), neg_le_abs (b - b')]
  rw [as_cosines, as_cosines, abs_le]
  have := abs_le.mp difference
  have := abs_le.mp total
  constructor <;> linarith

/-- One product feature: a height, a wave of frequency `across` in `x` and a
wave of frequency `up` in `y`, the frequencies counted in units of `π`. -/
noncomputable abbrev GET_EGG_TERM
    (height : ℝ)
    (across up : ℕ)
    (phase_across phase_up : ℝ) : ℝ × ℝ → ℝ :=
  fun point =>
    height * (sin (across * π * point.1 + phase_across)
      * sin (up * π * point.2 + phase_up))

/-- **The steepest slope of one term is its height times `π` times the larger
frequency.** It is a slope limit at every pair of phases, and at zero phases
no smaller number is one, when the frequency across is the larger. -/
theorem the_steepest_slope_of_an_egg_term_is_its_height_times_the_larger_frequency
    (height : ℝ)
    (across up : ℕ) :
    let steepest : NNReal := ‖height‖₊ * Real.toNNReal π * (max across up : ℕ)
    (∀ phase_across phase_up,
        LipschitzWith steepest
          (GET_EGG_TERM height across up phase_across phase_up))
      ∧ (up ≤ across → 1 ≤ up → ∀ limit : NNReal,
          LipschitzWith limit (GET_EGG_TERM height across up 0 0) →
          steepest ≤ limit) := by
  unfold_named_pieces
  have steepest_value :
      ((‖height‖₊ * Real.toNNReal π * (max across up : ℕ) : NNReal) : ℝ)
        = |height| * π * (max across up : ℕ) := by
    rw [NNReal.coe_mul, NNReal.coe_mul, coe_nnnorm, Real.norm_eq_abs,
      Real.coe_toNNReal _ pi_pos.le, NNReal.coe_natCast]
  constructor
  · intro phase_across phase_up
    refine LipschitzWith.of_dist_le_mul (fun p q => ?_)
    rw [steepest_value, Real.dist_eq, GET_EGG_TERM, GET_EGG_TERM,
      ← mul_sub, abs_mul]
    have angle_change (frequency : ℕ) (phase x y : ℝ)
        (at_most : frequency ≤ max across up) (close : |x - y| ≤ dist p q) :
        |frequency * π * x + phase - (frequency * π * y + phase)|
          ≤ π * (max across up : ℕ) * dist p q := by
      rw [show frequency * π * x + phase - (frequency * π * y + phase)
          = (frequency * π) * (x - y) by ring,
        abs_mul, abs_of_nonneg (by positivity : (0 : ℝ) ≤ frequency * π),
        mul_comm π]
      gcongr
    have across_close : |p.1 - q.1| ≤ dist p q := by
      rw [← Real.dist_eq, Prod.dist_eq]; exact le_max_left _ _
    have up_close : |p.2 - q.2| ≤ dist p q := by
      rw [← Real.dist_eq, Prod.dist_eq]; exact le_max_right _ _
    have product :=
      (a_product_of_two_sines_changes_by_at_most_the_larger_angle_change
        (across * π * p.1 + phase_across) (up * π * p.2 + phase_up)
        (across * π * q.1 + phase_across) (up * π * q.2 + phase_up)).trans
      (max_le
        (angle_change across phase_across _ _ (le_max_left _ _) across_close)
        (angle_change up phase_up _ _ (le_max_right _ _) up_close))
    calc _ ≤ |height| * (π * (max across up : ℕ) * dist p q) := by gcongr
      _ = |height| * π * (max across up : ℕ) * dist p q := by ring
  · intro up_smaller up_pos limit limited
    -- Walk across at the height where the wave up is at its top.
    let top : ℝ := 1 / (2 * up)
    have at_top : sin (up * π * top) = 1 := by
      have up_ne : (up : ℝ) ≠ 0 := by
        have : (1 : ℝ) ≤ up := by exact_mod_cast up_pos
        positivity
      rw [show (up : ℝ) * π * top = π / 2 by
        simp only [top]; field_simp]
      exact sin_pi_div_two
    have walk :
        LipschitzWith limit
          (fun x : ℝ => GET_EGG_TERM height across up 0 0 (x, top)) := by
      have := limited.comp (LipschitzWith.prodMk_right (α := ℝ) top)
      simpa only [mul_one, Function.comp_def] using this
    have slope_at_zero :
        HasDerivAt (fun x : ℝ => GET_EGG_TERM height across up 0 0 (x, top))
          (height * (across * π)) 0 := by
      have inner : HasDerivAt (fun x : ℝ => across * π * x + 0)
          (across * π) 0 := by
        simpa using
          ((hasDerivAt_id (0 : ℝ)).const_mul (across * π)).add_const 0
      have wave := inner.sin
      simp only [mul_zero, add_zero, cos_zero, one_mul] at wave
      simp only [GET_EGG_TERM, at_top, mul_one, add_zero]
      exact wave.const_mul height
    have bound := slope_at_zero.le_of_lipschitz walk
    rw [← NNReal.coe_le_coe, steepest_value, max_eq_left up_smaller]
    rw [Real.norm_eq_abs, abs_mul,
      abs_of_nonneg (by positivity : (0 : ℝ) ≤ across * π)] at bound
    linarith [show |height| * π * across = |height| * (across * π) by ring]

/-- **With heights `1/(j+k)` every term has nearly the same slope.** The
steepest slope `π × max(j,k) / (j+k)` lies between `π/2` and `π`, whatever
the two frequencies. -/
theorem with_heights_one_over_j_plus_k_every_term_has_nearly_the_same_slope
    (across up : ℕ)
    (across_pos : 1 ≤ across)
    (up_pos : 1 ≤ up) :
    let height   : ℝ := 1 / (across + up)
    let steepest : ℝ := |height| * π * (max across up : ℕ)
    π / 2 ≤ steepest ∧ steepest ≤ π := by
  unfold_named_pieces
  have total_pos : (0 : ℝ) < across + up := by
    have : (1 : ℝ) ≤ across := by exact_mod_cast across_pos
    have : (1 : ℝ) ≤ up := by exact_mod_cast up_pos
    linarith
  have larger_at_least_half :
      (across : ℝ) + up ≤ 2 * (max across up : ℕ) := by
    exact_mod_cast (by omega : across + up ≤ 2 * max across up)
  have larger_at_most_total : ((max across up : ℕ) : ℝ) ≤ across + up := by
    exact_mod_cast (by omega : max across up ≤ across + up)
  rw [abs_of_pos (by positivity), one_div_mul_eq_div, div_mul_eq_mul_div,
    le_div_iff₀ total_pos, div_le_iff₀ total_pos]
  constructor
  · nlinarith [pi_pos]
  · nlinarith [pi_pos]

end Slopes

section SquaredHeights

/-- **With heights `1/(j k)` the squared heights have a finite sum** over all
pairs of frequencies: it is the square of the one-input sum. -/
theorem squared_heights_one_over_j_times_k_have_a_finite_sum :
    Summable (fun pair : ℕ × ℕ =>
      (1 / (((pair.1 : ℝ) + 1) * ((pair.2 : ℝ) + 1))) ^ 2) := by
  have one_input : Summable (fun n : ℕ => (1 / ((n : ℝ) + 1)) ^ 2) := by
    have := (summable_nat_add_iff 1).mpr
      (Real.summable_one_div_nat_pow.mpr one_lt_two)
    simpa [div_pow] using this
  have both := Summable.mul_of_nonneg one_input one_input
    (fun _ => sq_nonneg _) (fun _ => sq_nonneg _)
  refine both.congr (fun pair => ?_)
  rw [← mul_pow, one_div_mul_one_div]

/-- **With heights `1/(j+k)` they do not.** The pairs with one frequency
fixed at `n` already add at least `1/(4n)`, and those do not have a finite
sum. -/
theorem squared_heights_one_over_j_plus_k_have_no_finite_sum :
    ¬ Summable (fun pair : ℕ × ℕ =>
      (1 / (((pair.1 : ℝ) + 1) + ((pair.2 : ℝ) + 1))) ^ 2) := by
  intro summable
  have rows := summable.prod
  have each_row (n : ℕ) :
      (1 / 4) * (1 / (((n + 2 : ℕ)) : ℝ))
        ≤ ∑' k : ℕ, (1 / (((n : ℝ) + 1) + ((k : ℝ) + 1))) ^ 2 := by
    refine le_trans ?_ (Summable.sum_le_tsum (Finset.range (n + 2))
      (fun _ _ => sq_nonneg _) (summable.prod_factor n))
    have each_term (k : ℕ) (k_small : k ∈ Finset.range (n + 2)) :
        (1 / (2 * ((n : ℝ) + 2))) ^ 2
          ≤ (1 / (((n : ℝ) + 1) + ((k : ℝ) + 1))) ^ 2 := by
      have : (k : ℝ) + 1 ≤ n + 2 := by
        exact_mod_cast Finset.mem_range.mp k_small
      gcongr
      linarith
    refine le_trans (le_of_eq ?_) (Finset.sum_le_sum each_term)
    rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    push_cast
    field_simp
    ring
  have quarter_harmonic :
      Summable (fun n : ℕ => (1 / 4) * (1 / (((n + 2 : ℕ)) : ℝ))) :=
    Summable.of_nonneg_of_le (fun _ => by positivity) each_row rows
  have harmonic : Summable (fun n : ℕ => 1 / (n : ℝ)) :=
    (summable_nat_add_iff 2).mp
      ((summable_mul_left_iff (by norm_num : (1 / 4 : ℝ) ≠ 0)).mp
        quarter_harmonic)
  exact Real.not_summable_one_div_natCast harmonic

end SquaredHeights

end SquigglyLine
