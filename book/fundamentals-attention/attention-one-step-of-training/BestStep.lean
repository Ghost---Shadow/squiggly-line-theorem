/-
# The best rate of one linear head on in-context regression is `1 / (n + d + 1)`

## The setting

A prompt holds `examples` pairs `(input i, label i)` with `width` input
numbers, and `label i = weights · input i`. A query `q` follows. One linear
head answers `rate × Σ (input i · q) × label i`: one gradient step from zero
of size `rate`. All numbers in the inputs are drawn independently with mean 0,
variance 1 and fourth moment 3 (the standard bell curve has these), and the
query and the weights are drawn independently with mean 0 and variance 1.

## The argument, in plain English

1. **The error is a matrix.** The answer minus the truth is
   `q · (rate × S - 1) w`, with `S` the sum of `input × input` over the
   examples (`the_error_of_a_linear_head_is_the_query_times_a_matrix_times_the_weights`).
2. **Average over the query and the weights.** The mean square of
   `q · M w` is the sum of the squares of the entries of `M`
   (`the_mean_square_of_query_times_matrix_times_weights_is_the_sum_of_squared_entries`).
3. **Average over the prompt.** An entry of `S` off the diagonal is a sum of
   `examples` independent numbers with mean 0 and variance 1. A diagonal
   entry is a sum of independent squares with mean 1 and variance 2. So the
   mean squared entries add to
   `examples × width × (examples + width + 1)`, and the diagonal means to
   `examples × width`.
4. **A parabola.** The mean error is
   `rate² × n d (n + d + 1) - 2 × rate × n d + d`, lowest at
   `rate = 1 / (n + d + 1)`, where it is `d (d + 1) / (n + d + 1)`
   (`no_rate_of_a_linear_head_beats_one_over_examples_plus_width_plus_one`).
-/
import Mathlib.Probability.Moments.Variance
import Mathlib.Probability.Moments.MGFAnalytic
import Mathlib.Probability.Distributions.Gaussian.Real
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open MeasureTheory ProbabilityTheory

/-- A law for one drawn number: mean 0, variance 1, fourth moment 3. -/
structure IS_STANDARD_DRAW (law : Measure ℝ) : Prop where
  has_fourth_power : MemLp (fun x : ℝ => x) 4 law
  mean_zero : ∫ x, x ∂law = 0
  variance_one : ∫ x, x ^ 2 ∂law = 1
  fourth_three : ∫ x, x ^ 4 ∂law = 3

section Draws

variable {law : Measure ℝ} [IsProbabilityMeasure law]

/-- A vector of independent drawn numbers. -/
noncomputable abbrev DRAW_VECTOR (law : Measure ℝ) (Index : Type*) [Fintype Index] :
    Measure (Index → ℝ) := Measure.pi fun _ => law

theorem a_coordinate_of_a_drawn_vector_has_fourth_power
    (standard : IS_STANDARD_DRAW law) {Index : Type*} [Fintype Index] (a : Index) :
    MemLp (fun row : Index → ℝ => row a) 4 (DRAW_VECTOR law Index) :=
  standard.has_fourth_power.comp_measurePreserving (measurePreserving_eval _ a)

theorem the_mean_of_a_function_of_one_coordinate
    {Index : Type*} [Fintype Index] (a : Index) (f : ℝ → ℝ) (f_measurable : Measurable f) :
    ∫ row, f (row a) ∂DRAW_VECTOR law Index = ∫ x, f x ∂law := by
  have preserved := measurePreserving_eval (fun _ : Index => law) a
  have := integral_map (μ := DRAW_VECTOR law Index) preserved.measurable.aemeasurable
    (f := f) f_measurable.aestronglyMeasurable
  rw [preserved.map_eq] at this
  exact this.symm

/-- The mean of a product of powers of two different coordinates splits. -/
theorem the_mean_of_a_product_of_two_coordinates_splits
    {Index : Type*} [Fintype Index] [DecidableEq Index] {a b : Index} (differ : a ≠ b)
    (power : ℕ) :
    ∫ row, row a ^ power * row b ^ power ∂DRAW_VECTOR law Index
      = (∫ x, x ^ power ∂law) * ∫ x, x ^ power ∂law := by
  have independent : iIndepFun (fun (i : Index) (row : Index → ℝ) => row i)
      (DRAW_VECTOR law Index) :=
    iIndepFun_pi (μ := fun _ : Index => law) (X := fun _ x => x) fun _ => aemeasurable_id
  have two := (independent.indepFun differ).comp
    (φ := fun x : ℝ => x ^ power) (ψ := fun x : ℝ => x ^ power)
    (measurable_id.pow_const power) (measurable_id.pow_const power)
  have split := two.integral_fun_mul_eq_mul_integral
    ((measurable_pi_apply a).pow_const power).aestronglyMeasurable
    ((measurable_pi_apply b).pow_const power).aestronglyMeasurable
  simp only [Function.comp_def] at split
  rw [split, the_mean_of_a_function_of_one_coordinate a (· ^ power) (measurable_id.pow_const _),
    the_mean_of_a_function_of_one_coordinate b (· ^ power) (measurable_id.pow_const _)]

/-- **The mean square of a weighted sum of drawn numbers is the sum of the
squared weights.** -/
theorem the_mean_square_of_a_weighted_sum_of_drawn_numbers_is_the_sum_of_the_squared_weights
    (standard : IS_STANDARD_DRAW law) {Index : Type*} [Fintype Index] (weight : Index → ℝ) :
    ∫ row, (∑ a, row a * weight a) ^ 2 ∂DRAW_VECTOR law Index = ∑ a, weight a ^ 2 := by
  have square_part : MemLp (fun x : ℝ => x) 2 law :=
    standard.has_fourth_power.mono_exponent (by norm_num)
  have each : ∀ a : Index, MemLp (fun x : ℝ => x * weight a) 2 law :=
    fun a => square_part.mul_const _
  have spread := variance_sum_pi (μ := fun _ : Index => law)
    (X := fun a x => x * weight a) each
  have total_mean : ∫ row, (∑ a, row a * weight a) ∂DRAW_VECTOR law Index = 0 := by
    have integrable : ∀ a ∈ Finset.univ,
        Integrable (fun row : Index → ℝ => row a * weight a) (DRAW_VECTOR law Index) := by
      intro a _
      exact (((a_coordinate_of_a_drawn_vector_has_fourth_power standard a).mono_exponent
        (by norm_num : (1 : ENNReal) ≤ 4)).integrable le_rfl).mul_const _
    rw [integral_finsetSum _ integrable]
    refine Finset.sum_eq_zero fun a _ => ?_
    rw [integral_mul_const,
      the_mean_of_a_function_of_one_coordinate a (fun x => x) measurable_id,
      standard.mean_zero, zero_mul]
  have each_spread : ∀ a : Index, Var[fun x : ℝ => x * weight a; law] = weight a ^ 2 := by
    intro a
    rw [variance_of_integral_eq_zero (by fun_prop)
      (by rw [integral_mul_const, standard.mean_zero, zero_mul])]
    simp only [mul_pow]
    rw [integral_mul_const, standard.variance_one, one_mul]
  have sum_as_function :
      (∑ a : Index, fun row : Index → ℝ => row a * weight a)
        = fun row => ∑ a, row a * weight a := by
    funext row; simp
  rw [sum_as_function, variance_of_integral_eq_zero (Finset.measurable_sum _ fun a _ =>
      (measurable_pi_apply a).mul_const _).aemeasurable total_mean] at spread
  rw [spread]
  exact Finset.sum_congr rfl fun a _ => each_spread a

/-- **The mean square of `query · M weights` is the sum of the squared entries
of `M`.** -/
theorem the_mean_square_of_query_times_matrix_times_weights_is_the_sum_of_squared_entries
    (standard : IS_STANDARD_DRAW law) {Index : Type*} [Fintype Index]
    (matrix : Index → Index → ℝ) :
    ∫ weights, ∫ query, (∑ a, query a * ∑ b, weights b * matrix a b) ^ 2
        ∂DRAW_VECTOR law Index ∂DRAW_VECTOR law Index
      = ∑ a, ∑ b, matrix a b ^ 2 := by
  have inner : ∀ weights : Index → ℝ,
      ∫ query, (∑ a, query a * ∑ b, weights b * matrix a b) ^ 2 ∂DRAW_VECTOR law Index
        = ∑ a, (∑ b, weights b * matrix a b) ^ 2 := fun weights =>
    the_mean_square_of_a_weighted_sum_of_drawn_numbers_is_the_sum_of_the_squared_weights
      standard _
  simp only [inner]
  rw [integral_finsetSum]
  · exact Finset.sum_congr rfl fun a _ =>
      the_mean_square_of_a_weighted_sum_of_drawn_numbers_is_the_sum_of_the_squared_weights
        standard (matrix a)
  · intro a _
    have each : ∀ b ∈ Finset.univ,
        MemLp (fun weights : Index → ℝ => weights b * matrix a b) 2 (DRAW_VECTOR law Index) :=
      fun b _ => ((a_coordinate_of_a_drawn_vector_has_fourth_power standard b).mono_exponent
        (by norm_num : (2 : ENNReal) ≤ 4)).mul_const _
    exact (memLp_finsetSum _ each).integrable_sq

/-- The sum of `input a × input b` over the examples of a prompt. -/
def GET_PROMPT_GRAM {examples width : ℕ} (inputs : Fin examples → Fin width → ℝ)
    (a b : Fin width) : ℝ :=
  ∑ i, inputs i a * inputs i b

/-- **The error of a linear head is the query times a matrix times the
weights.** -/
theorem the_error_of_a_linear_head_is_the_query_times_a_matrix_times_the_weights
    {examples width : ℕ} (inputs : Fin examples → Fin width → ℝ)
    (rate : ℝ) (query weights : Fin width → ℝ) :
    let label  := fun i => ∑ b, weights b * inputs i b
    let answer := rate * ∑ i, (∑ a, inputs i a * query a) * label i
    let truth  := ∑ a, query a * weights a
    let matrix := fun a b => rate * GET_PROMPT_GRAM inputs a b - (if a = b then 1 else 0)
    answer - truth = ∑ a, query a * ∑ b, weights b * matrix a b := by
  intro label answer truth matrix
  have expand : ∀ a, ∑ b, weights b * matrix a b
      = rate * (∑ i, inputs i a * label i) - weights a := by
    intro a
    have first : ∑ b, weights b * (rate * GET_PROMPT_GRAM inputs a b)
        = rate * ∑ i, inputs i a * label i := by
      simp only [GET_PROMPT_GRAM, label, Finset.mul_sum]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun b _ => by ring
    have second : ∑ b, weights b * (if a = b then (1 : ℝ) else 0) = weights a := by simp
    simp only [matrix, mul_sub, Finset.sum_sub_distrib, first, second]
  have answer_by_coordinate : answer = ∑ a, query a * (rate * ∑ i, inputs i a * label i) := by
    simp only [answer, Finset.mul_sum, Finset.sum_mul]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun i _ => by ring
  simp only [expand, mul_sub, Finset.sum_sub_distrib]
  rw [answer_by_coordinate]

/-- The draws of a prompt: every number independent. -/
noncomputable abbrev DRAW_PROMPT (law : Measure ℝ) (examples width : ℕ) :
    Measure (Fin examples → Fin width → ℝ) :=
  Measure.pi fun _ => DRAW_VECTOR law (Fin width)

/-- A product of two drawn numbers of one example has a square that can be
averaged. -/
theorem a_product_of_two_drawn_numbers_has_second_power
    (standard : IS_STANDARD_DRAW law) {width : ℕ} (a b : Fin width) :
    MemLp (fun row : Fin width → ℝ => row a * row b) 2 (DRAW_VECTOR law (Fin width)) := by
  have : ENNReal.HolderTriple 4 4 2 := ⟨by
    have four : (4 : ENNReal) = 2 * 2 := by norm_num
    rw [← two_mul, four, ENNReal.mul_inv (Or.inl two_ne_zero) (Or.inl ENNReal.ofNat_ne_top),
      ← mul_assoc, ENNReal.mul_inv_cancel two_ne_zero ENNReal.ofNat_ne_top, one_mul]⟩
  exact MemLp.fun_mul (r := 2) (a_coordinate_of_a_drawn_vector_has_fourth_power standard a)
    (a_coordinate_of_a_drawn_vector_has_fourth_power standard b)

/-- **The mean and the mean square of an entry of the prompt's Gram matrix.** -/
theorem the_mean_square_of_an_entry_of_the_prompt_gram_matrix
    (standard : IS_STANDARD_DRAW law) {examples width : ℕ} (a b : Fin width) :
    MemLp (fun inputs => GET_PROMPT_GRAM inputs a b) 2 (DRAW_PROMPT law examples width)
      ∧ ∫ inputs, GET_PROMPT_GRAM inputs a b ∂DRAW_PROMPT law examples width
          = (if a = b then (examples : ℝ) else 0)
      ∧ ∫ inputs, GET_PROMPT_GRAM inputs a b ^ 2 ∂DRAW_PROMPT law examples width
          = (if a = b then (examples : ℝ) ^ 2 + 2 * examples else (examples : ℝ)) := by
  set one : (Fin width → ℝ) → ℝ := fun row => row a * row b with one_def
  have one_square : MemLp one 2 (DRAW_VECTOR law (Fin width)) :=
    a_product_of_two_drawn_numbers_has_second_power standard a b
  have one_mean : ∫ row, one row ∂DRAW_VECTOR law (Fin width) = if a = b then 1 else 0 := by
    by_cases same : a = b
    · subst same
      rw [if_pos rfl]
      simp only [one_def, ← sq]
      rw [the_mean_of_a_function_of_one_coordinate a (· ^ 2) (measurable_id.pow_const _),
        standard.variance_one]
    · have := the_mean_of_a_product_of_two_coordinates_splits (law := law) same 1
      simp only [pow_one] at this
      rw [if_neg same, one_def]
      simp only
      rw [this, standard.mean_zero, mul_zero]
  have one_second : ∫ row, one row ^ 2 ∂DRAW_VECTOR law (Fin width)
      = if a = b then 3 else 1 := by
    by_cases same : a = b
    · subst same
      rw [if_pos rfl]
      have fourth : ∀ row : Fin width → ℝ, one row ^ 2 = row a ^ 4 := fun row => by
        simp only [one_def]; ring
      simp only [fourth]
      rw [the_mean_of_a_function_of_one_coordinate a (· ^ 4) (measurable_id.pow_const _),
        standard.fourth_three]
    · rw [if_neg same]
      simp only [one_def, mul_pow]
      rw [the_mean_of_a_product_of_two_coordinates_splits same 2, standard.variance_one, mul_one]
  have each_part : ∀ i : Fin examples,
      MemLp (fun inputs : Fin examples → Fin width → ℝ => one (inputs i)) 2
        (DRAW_PROMPT law examples width) := fun i =>
    one_square.comp_measurePreserving (measurePreserving_eval _ i)
  have total_square :
      MemLp (fun inputs => GET_PROMPT_GRAM inputs a b) 2 (DRAW_PROMPT law examples width) :=
    memLp_finsetSum _ fun i _ => each_part i
  have total_mean :
      ∫ inputs, GET_PROMPT_GRAM inputs a b ∂DRAW_PROMPT law examples width
        = (if a = b then (examples : ℝ) else 0) := by
    have integrable : ∀ i ∈ Finset.univ,
        Integrable (fun inputs : Fin examples → Fin width → ℝ => one (inputs i))
          (DRAW_PROMPT law examples width) :=
      fun i _ => (each_part i).integrable (by norm_num)
    change ∫ inputs, ∑ i, one (inputs i) ∂DRAW_PROMPT law examples width = _
    rw [integral_finsetSum _ integrable]
    have each : ∀ i : Fin examples,
        ∫ inputs, one (inputs i) ∂DRAW_PROMPT law examples width = if a = b then 1 else 0 := by
      intro i
      have preserved := measurePreserving_eval
        (fun _ : Fin examples => DRAW_VECTOR law (Fin width)) i
      have mapped := integral_map (μ := DRAW_PROMPT law examples width)
        preserved.measurable.aemeasurable (f := one)
        (by rw [preserved.map_eq]; exact one_square.aestronglyMeasurable)
      rw [preserved.map_eq] at mapped
      rw [← one_mean]
      exact mapped.symm
    simp only [each, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    split_ifs <;> simp
  refine ⟨total_square, total_mean, ?_⟩
  have spread := variance_sum_pi (μ := fun _ : Fin examples => DRAW_VECTOR law (Fin width))
    (X := fun _ => one) (fun _ => one_square)
  have as_function :
      (∑ i : Fin examples, fun inputs : Fin examples → Fin width → ℝ => one (inputs i))
        = fun inputs => GET_PROMPT_GRAM inputs a b := by
    funext inputs; simp [GET_PROMPT_GRAM, one_def]
  rw [as_function, variance_eq_sub total_square,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, variance_eq_sub one_square] at spread
  simp only [Pi.pow_apply] at spread
  rw [total_mean, one_mean, one_second, nsmul_eq_mul] at spread
  split_ifs at spread ⊢ <;> nlinarith [spread]

/-- The mean error of the head with a given rate, over the prompt, the query
and the weights. -/
noncomputable def GET_HEAD_ERROR (law : Measure ℝ) (examples width : ℕ) (rate : ℝ) : ℝ :=
  ∫ inputs, ∫ weights, ∫ query,
    ((rate * ∑ i, (∑ a, inputs i a * query a) * (∑ b, weights b * inputs i b))
        - ∑ a, query a * weights a) ^ 2
      ∂DRAW_VECTOR law (Fin width) ∂DRAW_VECTOR law (Fin width)
    ∂DRAW_PROMPT law examples width

/-- **The mean error of one linear head is a parabola in its rate.** -/
theorem the_mean_error_of_a_linear_head_is_a_parabola_in_its_rate
    (standard : IS_STANDARD_DRAW law) (examples width : ℕ) (rate : ℝ) :
    GET_HEAD_ERROR law examples width rate
      = rate ^ 2 * (examples * width * (examples + width + 1))
        - 2 * rate * (examples * width) + width := by
  have inner : ∀ inputs : Fin examples → Fin width → ℝ,
      (∫ weights, ∫ query,
        ((rate * ∑ i, (∑ a, inputs i a * query a) * (∑ b, weights b * inputs i b))
            - ∑ a, query a * weights a) ^ 2
          ∂DRAW_VECTOR law (Fin width) ∂DRAW_VECTOR law (Fin width))
        = ∑ a, ∑ b, (rate * GET_PROMPT_GRAM inputs a b - (if a = b then 1 else 0)) ^ 2 := by
    intro inputs
    have rewrite : ∀ weights query : Fin width → ℝ,
        (rate * ∑ i, (∑ a, inputs i a * query a) * (∑ b, weights b * inputs i b))
            - ∑ a, query a * weights a
          = ∑ a, query a * ∑ b, weights b
              * (rate * GET_PROMPT_GRAM inputs a b - (if a = b then 1 else 0)) :=
      fun weights query =>
        the_error_of_a_linear_head_is_the_query_times_a_matrix_times_the_weights
          inputs rate query weights
    simp only [rewrite]
    exact the_mean_square_of_query_times_matrix_times_weights_is_the_sum_of_squared_entries
      standard _
  unfold GET_HEAD_ERROR
  simp only [inner]
  have entry : ∀ a b : Fin width,
      Integrable (fun inputs : Fin examples → Fin width → ℝ =>
          (rate * GET_PROMPT_GRAM inputs a b - (if a = b then 1 else 0)) ^ 2)
          (DRAW_PROMPT law examples width)
        ∧ ∫ inputs, (rate * GET_PROMPT_GRAM inputs a b - (if a = b then 1 else 0)) ^ 2
            ∂DRAW_PROMPT law examples width
          = rate ^ 2 * (if a = b then (examples : ℝ) ^ 2 + 2 * examples else (examples : ℝ))
            - (if a = b then 2 * rate * examples else 0) + (if a = b then 1 else 0) := by
    intro a b
    obtain ⟨square, mean, second⟩ :=
      the_mean_square_of_an_entry_of_the_prompt_gram_matrix standard (examples := examples) a b
    set delta : ℝ := if a = b then 1 else 0 with delta_def
    have expand : ∀ inputs : Fin examples → Fin width → ℝ,
        (rate * GET_PROMPT_GRAM inputs a b - delta) ^ 2
          = rate ^ 2 * GET_PROMPT_GRAM inputs a b ^ 2
            - 2 * rate * delta * GET_PROMPT_GRAM inputs a b + delta ^ 2 := fun _ => by ring
    have first_integrable := square.integrable_sq.const_mul (rate ^ 2)
    have second_integrable := (square.integrable (by norm_num)).const_mul (2 * rate * delta)
    simp only [expand]
    refine ⟨(first_integrable.sub second_integrable).add (integrable_const _), ?_⟩
    have difference_integrable : Integrable
        (fun inputs : Fin examples → Fin width → ℝ => rate ^ 2 * GET_PROMPT_GRAM inputs a b ^ 2
          - 2 * rate * delta * GET_PROMPT_GRAM inputs a b) (DRAW_PROMPT law examples width) :=
      first_integrable.sub second_integrable
    rw [integral_add difference_integrable (integrable_const _),
      integral_sub first_integrable second_integrable, integral_const_mul, integral_const_mul,
      mean, second, integral_const]
    simp only [probReal_univ, one_smul, delta_def]
    split_ifs <;> ring
  rw [integral_finsetSum _ fun a _ => integrable_finsetSum _ fun b _ => (entry a b).1]
  have row : ∀ a : Fin width,
      ∫ inputs, ∑ b, (rate * GET_PROMPT_GRAM inputs a b - (if a = b then 1 else 0)) ^ 2
          ∂DRAW_PROMPT law examples width
        = rate ^ 2 * (examples * (examples + width + 1)) - 2 * rate * examples + 1 := by
    intro a
    rw [integral_finsetSum _ fun b _ => (entry a b).1]
    simp only [(entry a _).2, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
    have diagonal :
        ∑ b : Fin width, (if a = b then (examples : ℝ) ^ 2 + 2 * examples else (examples : ℝ))
          = examples * (examples + width + 1) := by
      have split : ∀ b : Fin width,
          (if a = b then (examples : ℝ) ^ 2 + 2 * examples else (examples : ℝ))
            = examples + (if a = b then (examples : ℝ) ^ 2 + examples else 0) := by
        intro b; split_ifs <;> ring
      simp only [split, Finset.sum_add_distrib, Finset.sum_ite_eq, Finset.mem_univ, if_true,
        Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
      ring
    rw [diagonal]
    simp
  simp only [row, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring

/-- **No rate of a linear head beats `1 / (examples + width + 1)`**, and the
error there is `width × (width + 1) / (examples + width + 1)`. -/
theorem no_rate_of_a_linear_head_beats_one_over_examples_plus_width_plus_one
    (standard : IS_STANDARD_DRAW law) (examples width : ℕ) (rate : ℝ) :
    let best_rate : ℝ := 1 / (examples + width + 1)
    GET_HEAD_ERROR law examples width best_rate
        = width * (width + 1) / (examples + width + 1)
      ∧ GET_HEAD_ERROR law examples width best_rate
        ≤ GET_HEAD_ERROR law examples width rate := by
  intro best_rate
  have size_pos : (0 : ℝ) < examples + width + 1 := by positivity
  have at_best : GET_HEAD_ERROR law examples width best_rate
      = width * (width + 1) / (examples + width + 1) := by
    rw [the_mean_error_of_a_linear_head_is_a_parabola_in_its_rate standard]
    simp only [best_rate]
    field_simp
    ring
  refine ⟨at_best, ?_⟩
  have gap :
      GET_HEAD_ERROR law examples width rate - GET_HEAD_ERROR law examples width best_rate
        = examples * width * (examples + width + 1) * (rate - best_rate) ^ 2 := by
    rw [the_mean_error_of_a_linear_head_is_a_parabola_in_its_rate standard,
      the_mean_error_of_a_linear_head_is_a_parabola_in_its_rate standard]
    simp only [best_rate]
    field_simp
    ring
  have nonneg : (0 : ℝ) ≤ examples * width * (examples + width + 1) * (rate - best_rate) ^ 2 := by
    positivity
  linarith

end Draws

/-- **The standard bell curve is such a law**: mean 0, variance 1, fourth
moment 3. -/
theorem the_standard_bell_curve_has_mean_zero_variance_one_and_fourth_moment_three :
    IS_STANDARD_DRAW (gaussianReal 0 1) := by
  have fourth_power : MemLp (fun x : ℝ => x) 4 (gaussianReal 0 1) := by
    exact_mod_cast memLp_id_gaussianReal (μ := 0) (v := 1) 4
  have mean : ∫ x, x ∂gaussianReal 0 1 = 0 := integral_id_gaussianReal
  have square : ∫ x, x ^ 2 ∂gaussianReal 0 1 = 1 := by
    have spread := variance_id_gaussianReal (μ := 0) (v := 1)
    rw [variance_of_integral_eq_zero (by fun_prop) (by simpa using mean)] at spread
    simpa using spread
  refine ⟨fourth_power, mean, square, ?_⟩
  have moment_generating : mgf id (gaussianReal 0 1) = fun t : ℝ => Real.exp (t ^ 2 / 2) := by
    rw [mgf_id_gaussianReal]
    funext t
    simp
  have inside : (0 : ℝ) ∈ interior (integrableExpSet id (gaussianReal 0 1)) := by
    have everywhere : integrableExpSet id (gaussianReal 0 1) = Set.univ := by
      ext t
      simp only [integrableExpSet, Set.mem_setOf_eq, Set.mem_univ, iff_true, id_eq]
      exact integrable_exp_mul_gaussianReal t
    simp [everywhere]
  have derivative_of_moments := iteratedDeriv_mgf_zero inside 4
  simp only [Pi.pow_apply, id_eq] at derivative_of_moments
  rw [← derivative_of_moments, moment_generating]
  set bell : ℝ → ℝ := fun t => Real.exp (t ^ 2 / 2) with bell_def
  have bell_slope : ∀ t : ℝ, HasDerivAt bell (bell t * t) t := by
    intro t
    have inner : HasDerivAt (fun s : ℝ => s ^ 2 / 2) t t := by
      have := (hasDerivAt_pow 2 t).div_const 2
      simpa using this
    exact inner.exp
  have times_bell : ∀ (poly poly_slope : ℝ → ℝ),
      (∀ t, HasDerivAt poly (poly_slope t) t) →
      deriv (fun t => bell t * poly t) = fun t => bell t * (t * poly t + poly_slope t) := by
    intro poly poly_slope slope
    funext t
    have both : HasDerivAt (fun s => bell s * poly s) (bell t * t * poly t + bell t * poly_slope t)
        t := (bell_slope t).mul (slope t)
    rw [both.deriv]
    ring
  have first : deriv bell = fun t => bell t * t := funext fun t => (bell_slope t).deriv
  have second : deriv (fun t => bell t * t) = fun t => bell t * (t ^ 2 + 1) := by
    rw [times_bell (fun t => t) (fun _ => 1) fun t => hasDerivAt_id t]
    funext t; ring
  have third : deriv (fun t => bell t * (t ^ 2 + 1)) = fun t => bell t * (t ^ 3 + 3 * t) := by
    rw [times_bell (fun t => t ^ 2 + 1) (fun t => 2 * t) fun t => by
      simpa using (hasDerivAt_pow 2 t).add_const 1]
    funext t; ring
  have last : deriv (fun t => bell t * (t ^ 3 + 3 * t))
      = fun t => bell t * (t ^ 4 + 6 * t ^ 2 + 3) := by
    rw [times_bell (fun t => t ^ 3 + 3 * t) (fun t => 3 * t ^ 2 + 3) fun t => by
      exact ((hasDerivAt_pow 3 t).fun_add ((hasDerivAt_id t).const_mul 3)).congr_deriv
        (by norm_num)]
    funext t; ring
  rw [iteratedDeriv_succ', iteratedDeriv_succ', iteratedDeriv_succ', iteratedDeriv_succ',
    iteratedDeriv_zero, first, second, third, last]
  simp [bell_def]

end SquigglyLine
