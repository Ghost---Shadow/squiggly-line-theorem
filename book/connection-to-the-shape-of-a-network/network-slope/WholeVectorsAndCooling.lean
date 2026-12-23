/-
Slopes of whole vectors and of softmax. For the page "The slope of a
network".

In plain English.

* **ReLU on a vector.** Each coordinate of the output moves by at most as much
  as that coordinate of the input, so the sum of the squares does too. Along
  one axis it moves by exactly as much, so no smaller number works.
* **The minimum over answers.** For each other class the gap between the
  chosen score and that score cannot close before the move reaches gap over
  slope. So inside the smallest of those radii the chosen class stays on top.
* **Scaling a layer.** If everything after a layer passes a positive factor
  through (ReLU layers without biases do), scaling that layer by `c` scales
  every output by `c`. The lead is multiplied by `c` and so is the size of the
  scaled layer, so lead over product is unchanged.
* **Cooling.** The entropy of the shares at inverse temperature `b` is
  `log Z(b) - b E(b)`. Its slope in `b` is `-b` times the variance of the
  score, which is never positive for `b` at least zero.
* **The distance to a set.** It moves at most as much as the point does. Minus
  the distance to the real samples gives every real sample zero and every made
  sample minus its distance, so it reports the whole distance to the set.

Theorems:
* `relu_on_a_whole_vector_has_slope_limit_one`
* `no_smaller_slope_limit_holds_for_relu_on_a_vector`
* `lead_over_every_other_class_certifies_the_answer`
* `scaling_an_inner_layer_leaves_lead_over_product_alone`
* `entropy_of_a_softmax_does_not_rise_as_it_is_cooled`
* `distance_to_a_set_is_a_critic_of_slope_one`
-/
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Normed.Operator.Basic
import «fundamentals-the-perceptron-xor-and-no-free-lunch».perceptron.CrossEntropy
import «the-squiggly-line-theorem».slope.Sandwich

namespace SquigglyLine

open Real NNReal

/-! ### A ReLU on a whole vector -/

/-- ReLU applied to every coordinate.
Python: `np.maximum(vector, 0)`. -/
noncomputable def APPLY_RELU_TO_EVERY_COORDINATE {Index : Type*}
    (vector : EuclideanSpace ℝ Index) : EuclideanSpace ℝ Index :=
  WithLp.toLp 2 fun i => max (vector i) 0

/-- **A ReLU on a whole vector has slope limit one.** -/
theorem relu_on_a_whole_vector_has_slope_limit_one
    {Index : Type*} [Fintype Index] :
    LipschitzWith 1 (APPLY_RELU_TO_EVERY_COORDINATE (Index := Index)) := by
  refine LipschitzWith.of_dist_le_mul fun first second => ?_
  rw [NNReal.coe_one, one_mul, EuclideanSpace.dist_eq, EuclideanSpace.dist_eq]
  refine Real.sqrt_le_sqrt (Finset.sum_le_sum fun i _ => ?_)
  refine pow_le_pow_left₀ dist_nonneg ?_ 2
  rw [Real.dist_eq, Real.dist_eq]
  exact abs_max_sub_max_le_abs _ _ _

/-- **No smaller number than one works**, with at least one coordinate. -/
theorem no_smaller_slope_limit_holds_for_relu_on_a_vector
    {Index : Type*} [Fintype Index] [DecidableEq Index] [Nonempty Index]
    (slope_limit : SlopeLimit)
    (holds : LipschitzWith slope_limit
      (APPLY_RELU_TO_EVERY_COORDINATE (Index := Index))) :
    1 ≤ slope_limit := by
  obtain ⟨axis⟩ := ‹Nonempty Index›
  have step := holds.dist_le_mul (EuclideanSpace.single axis 1) 0
  have at_one : APPLY_RELU_TO_EVERY_COORDINATE (EuclideanSpace.single axis (1 : ℝ))
      = EuclideanSpace.single axis 1 := by
    ext i
    simp only [APPLY_RELU_TO_EVERY_COORDINATE, PiLp.single_apply]
    split <;> simp
  have at_zero : APPLY_RELU_TO_EVERY_COORDINATE (0 : EuclideanSpace ℝ Index) = 0 := by
    ext i
    simp [APPLY_RELU_TO_EVERY_COORDINATE]
  rw [at_one, at_zero, dist_zero_right, PiLp.norm_single, norm_one,
    mul_one] at step
  exact_mod_cast step

/-! ### The minimum over answers -/

/-- **The lead over every other class certifies the answer.** If for each other
class the gap between the two scores has a slope limit, and the move is shorter
than the gap over that limit for every one of them, the answer does not change. -/
theorem lead_over_every_other_class_certifies_the_answer
    {Inputs Classes : Type*} [PseudoMetricSpace Inputs]
    (scores : Inputs → Classes → ℝ)
    (answer : Classes)
    (slope_limits : Classes → SlopeLimit)
    (gaps_have_slope_limits : ∀ other, other ≠ answer →
      LipschitzWith (slope_limits other)
        fun input => scores input answer - scores input other)
    (input moved : Inputs)
    (move_is_short : ∀ other, other ≠ answer →
      slope_limits other * dist input moved
        < scores input answer - scores input other) :
    ∀ other, other ≠ answer → scores moved other < scores moved answer := by
  intro other differs
  have change := (gaps_have_slope_limits other differs).dist_le_mul input moved
  rw [Real.dist_eq] at change
  linarith [(abs_le.mp change).2, move_is_short other differs]

/-! ### Scaling a layer inside the network -/

/-- **Scaling a layer inside a network leaves lead over product alone**, when
everything after the layer passes a positive factor through. -/
theorem scaling_an_inner_layer_leaves_lead_over_product_alone
    {Inputs Hidden Middle Classes : Type*}
    [NormedAddCommGroup Hidden] [NormedSpace ℝ Hidden]
    [NormedAddCommGroup Middle] [NormedSpace ℝ Middle]
    (before : Inputs → Hidden)
    (layer : Hidden →L[ℝ] Middle)
    (after : Middle → Classes → ℝ)
    (after_passes_factors : ∀ factor : ℝ, 0 < factor →
      ∀ middle, after (factor • middle) = factor • after middle)
    {factor : ℝ}
    (factor_pos : 0 < factor)
    (input : Inputs)
    (answer other : Classes)
    (rest_of_product : ℝ) :
    let network := after (layer (before input))
    let scaled_network := after ((factor • layer) (before input))
    let lead := network answer - network other
    let scaled_lead := scaled_network answer - scaled_network other
    let product := rest_of_product * ‖layer‖
    let scaled_product := rest_of_product * ‖factor • layer‖
    scaled_lead / scaled_product = lead / product := by
  unfold_named_pieces
  rw [smul_apply, after_passes_factors factor factor_pos,
    norm_smul, Real.norm_of_nonneg factor_pos.le]
  simp only [Pi.smul_apply, smul_eq_mul]
  rw [← mul_sub, mul_left_comm rest_of_product,
    mul_div_mul_left _ _ factor_pos.ne']

/-! ### Cooling a softmax -/

/-- The entropy of the softmax shares of `scores` at `inverse_temperature`.
Python: `p = softmax(b * scores); -(p * np.log(p)).sum()`. -/
noncomputable def GET_SOFTMAX_ENTROPY
    {Answers : Type*} [Fintype Answers]
    (scores : Answers → ℝ)
    (inverse_temperature : ℝ) : ℝ :=
  let shares := APPLY_SOFTMAX fun i => inverse_temperature * scores i
  ∑ i, -(shares i * log (shares i))

/-- **A colder softmax has no more entropy.** -/
theorem entropy_of_a_softmax_does_not_rise_as_it_is_cooled
    {Answers : Type*} [Fintype Answers] [Nonempty Answers]
    (scores : Answers → ℝ) :
    AntitoneOn (GET_SOFTMAX_ENTROPY scores) (Set.Ici 0) := by
  set total := fun b : ℝ => ∑ i, exp (b * scores i) with total_def
  set weighted := fun b : ℝ => ∑ i, scores i * exp (b * scores i) with weighted_def
  set squared := fun b : ℝ => ∑ i, scores i ^ 2 * exp (b * scores i) with squared_def
  have total_pos : ∀ b, 0 < total b := fun b =>
    Finset.sum_pos (fun _ _ => exp_pos _) Finset.univ_nonempty
  -- The entropy is `log Z - b E`.
  have written : GET_SOFTMAX_ENTROPY scores
      = fun b => log (total b) - b * (weighted b / total b) := by
    funext b
    have share : ∀ i, APPLY_SOFTMAX (fun j => b * scores j) i
        = exp (b * scores i) / total b := fun i => rfl
    have term : ∀ i, exp (b * scores i) / total b
          * log (exp (b * scores i) / total b)
        = b * (scores i * exp (b * scores i)) / total b
          - exp (b * scores i) * log (total b) / total b := by
      intro i
      rw [log_div (exp_pos _).ne' (total_pos b).ne', log_exp]
      ring
    simp only [GET_SOFTMAX_ENTROPY, share, term, Finset.sum_neg_distrib,
      Finset.sum_sub_distrib,
      ← Finset.sum_div, ← Finset.mul_sum, ← Finset.sum_mul]
    change -(b * weighted b / total b - total b * log (total b) / total b) = _
    rw [mul_div_cancel_left₀ _ (total_pos b).ne', mul_div_assoc]
    ring
  have total_rate : ∀ b, HasDerivAt total (weighted b) b := by
    intro b
    refine HasDerivAt.fun_sum fun i _ => ?_
    exact ((hasDerivAt_mul_const (scores i)).exp).congr_deriv (mul_comm _ _)
  have weighted_rate : ∀ b, HasDerivAt weighted (squared b) b := by
    intro b
    refine HasDerivAt.fun_sum fun i _ => ?_
    have := ((hasDerivAt_mul_const (x := b) (scores i)).exp).const_mul (scores i)
    refine this.congr_deriv ?_
    ring
  have entropy_rate : ∀ b, HasDerivAt
      (fun b => log (total b) - b * (weighted b / total b))
      (-(b * ((squared b * total b - weighted b * weighted b) / total b ^ 2))) b := by
    intro b
    have := ((total_rate b).log (total_pos b).ne').fun_sub
      ((hasDerivAt_id b).fun_mul ((weighted_rate b).fun_div (total_rate b) (total_pos b).ne'))
    refine this.congr_deriv ?_
    simp only [id]
    ring
  -- The variance is not negative: Cauchy and Schwarz.
  have variance_nonneg : ∀ b, 0 ≤ squared b * total b - weighted b * weighted b := by
    intro b
    have split : ∀ i, exp (b * scores i)
        = exp (b * scores i / 2) * exp (b * scores i / 2) := by
      intro i
      rw [← exp_add, add_halves]
    have schwarz := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun i => scores i * exp (b * scores i / 2))
      (fun i => exp (b * scores i / 2))
    have cross : ∑ i, scores i * exp (b * scores i / 2) * exp (b * scores i / 2)
        = weighted b :=
      Finset.sum_congr rfl fun i _ => by rw [mul_assoc, ← split]
    have first : ∑ i, (scores i * exp (b * scores i / 2)) ^ 2 = squared b :=
      Finset.sum_congr rfl fun i _ => by rw [mul_pow, sq (exp _), ← split]
    have second : ∑ i, exp (b * scores i / 2) ^ 2 = total b :=
      Finset.sum_congr rfl fun i _ => by rw [sq, ← split]
    rw [cross, first, second, sq] at schwarz
    linarith
  rw [written]
  refine antitoneOn_of_deriv_nonpos (convex_Ici 0)
    (fun b _ => (entropy_rate b).continuousAt.continuousWithinAt)
    (fun b _ => (entropy_rate b).differentiableAt.differentiableWithinAt)
    fun b inside => ?_
  rw [interior_Ici] at inside
  rw [(entropy_rate b).deriv, neg_nonpos]
  exact mul_nonneg (le_of_lt inside)
    (div_nonneg (variance_nonneg b) (sq_nonneg _))

/-! ### The distance to a set -/

/-- **The distance to the real samples is a critic of slope one**, and with a
minus sign it reports the whole distance of the made samples to that set. -/
theorem distance_to_a_set_is_a_critic_of_slope_one
    {Inputs Pairs : Type*} [PseudoMetricSpace Inputs]
    (real_set : Set Inputs)
    (pairs : Finset Pairs)
    (real_samples made_samples : Pairs → Inputs)
    (real_are_real : ∀ i ∈ pairs, real_samples i ∈ real_set) :
    let critic := fun input => -Metric.infDist input real_set
    let total_gap :=
      ∑ i ∈ pairs, (critic (real_samples i) - critic (made_samples i))
    let total_distance_to_the_set :=
      ∑ i ∈ pairs, Metric.infDist (made_samples i) real_set
    LipschitzWith 1 critic ∧ total_gap = total_distance_to_the_set := by
  refine ⟨(Metric.lipschitz_infDist_pt real_set).neg, ?_⟩
  refine Finset.sum_congr rfl fun i member => ?_
  beta_reduce
  rw [Metric.infDist_zero_of_mem (real_are_real i member)]
  ring

end SquigglyLine
