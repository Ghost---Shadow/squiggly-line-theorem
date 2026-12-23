/-
Travel squared, pattern by pattern, and what a new training row does to the
weakest pattern.

A *pattern* is a direction `u` of the outputs that the kernel only stretches,
by its *strength* `s` (an eigenvector of the kernel and its eigenvalue). When
the patterns form an orthonormal basis and every strength is positive, the
nearest fit is found pattern by pattern, and the squares add:

    travel² = Σ (residual along the pattern)² / strength.

The plain proof. Put `c_k = <u_k, residual>` and
`α = Σ (c_k / s_k) u_k`. The kernel sends `α` to `Σ c_k u_k`, which is the
residual. So `α` gives the nearest fit `start + Aᵀα`, and its squared length
is `<Aᵀα, Aᵀα> = <α, AAᵀα> = <α, residual> = Σ c_k² / s_k`.

With noise on the labels, each `c_k` is a clean part plus a noise part of mean
zero and mean square `noise_variance`, so the cross term averages to zero and
each pattern pays `(clean² + noise_variance) / strength`.

A new training row adds one more direction of outputs. Every old pattern is
still there, with weight zero on the new row, and is stretched as much as
before. So the least stretch over all patterns cannot rise. In Lean this is the
lemma that a new feature can only weaken the weakest direction, read with the
feature matrix transposed (rows in the place of columns).

Theorems:

* `the_squared_travel_is_the_sum_over_patterns_of_squared_residual_over_strength`
* `under_label_noise_the_mean_squared_travel_adds_noise_variance_over_strength_for_every_pattern`
* `a_new_training_row_never_raises_the_weakest_strength_of_the_patterns`
-/
import «connection-to-egg-cartons».«double-descent-egg-carton».DoubleDescentShape
import «connection-to-double-descent».«double-descent».DoubleDescentNoise

namespace SquigglyLine

open ContinuousLinearMap MeasureTheory

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- **The squared travel is a sum over patterns.** Let the patterns be an
orthonormal basis of the outputs, each stretched by the kernel by its own
positive strength. Then the squared distance from the start to the nearest fit
is the sum, over the patterns, of the squared residual along the pattern
divided by the strength of the pattern. -/
theorem the_squared_travel_is_the_sum_over_patterns_of_squared_residual_over_strength
    {Patterns : Type*} [Fintype Patterns]
    (predict : Weights →L[ℝ] Outputs)
    (patterns : OrthonormalBasis Patterns ℝ Outputs)
    (strength : Patterns → ℝ)
    (strengths_are_positive : ∀ k, 0 < strength k)
    (each_is_a_pattern : ∀ k, IS_STRETCHED_BY predict (strength k) (patterns k))
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel   := GET_TRAVEL linear_predict labels start_weights
    let residual := GET_RESIDUAL linear_predict labels start_weights
    let along    := fun k => inner ℝ (patterns k) residual  -- the residual along pattern k
    travel ^ 2 = ∑ k, along k ^ 2 / strength k := by
  unfold_named_pieces
  -- The preimage, pattern by pattern: divide each part by its strength.
  set kernel_inverse : Outputs → Outputs := fun vector =>
    ∑ k, (inner ℝ (patterns k) vector / strength k) • patterns k
    with kernel_inverse_def
  have kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector := by
    intro vector
    have each_term : ∀ k,
        predict (adjoint predict
            ((inner ℝ (patterns k) vector / strength k) • patterns k))
          = inner ℝ (patterns k) vector • patterns k := by
      intro k
      rw [map_smul, map_smul, each_is_a_pattern k, smul_smul,
        div_mul_cancel₀ _ (strengths_are_positive k).ne']
    simp only [kernel_inverse_def, map_sum, each_term]
    exact patterns.sum_repr' vector
  rw [travel_depends_on_the_kernel_only predict kernel_inverse
    kernel_inverse_works]
  set residual := GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
    start_weights
  rw [length_of_pulled_back_solution_depends_on_kernel_only predict
    kernel_inverse kernel_inverse_works residual]
  simp only [kernel_inverse_def, sum_inner, real_inner_smul_left]
  exact Finset.sum_congr rfl fun k _ => by ring

/-- **Under label noise every pattern pays noise variance over strength.** Let
the noise have, along every pattern, mean zero and mean square
`noise_variance` (independent noise of that variance on every label has this).
Then the mean of the squared travel is the sum, over the patterns, of the
squared clean residual plus the noise variance, divided by the strength. -/
theorem under_label_noise_the_mean_squared_travel_adds_noise_variance_over_strength_for_every_pattern
    {Patterns : Type*} [Fintype Patterns]
    {Outcomes : Type*} [MeasurableSpace Outcomes]
    (noise_distribution : Measure Outcomes)
    [IsProbabilityMeasure noise_distribution]
    (predict : Weights →L[ℝ] Outputs)
    (patterns : OrthonormalBasis Patterns ℝ Outputs)
    (strength : Patterns → ℝ)
    (strengths_are_positive : ∀ k, 0 < strength k)
    (each_is_a_pattern : ∀ k, IS_STRETCHED_BY predict (strength k) (patterns k))
    (clean_labels : Outputs)
    (noise : Outcomes → Outputs)
    (start_weights : Weights)
    {noise_variance : ℝ}
    (noise_is_integrable : ∀ k,
      Integrable (fun outcome => inner ℝ (patterns k) (noise outcome)) noise_distribution)
    (noise_square_is_integrable : ∀ k,
      Integrable (fun outcome => inner ℝ (patterns k) (noise outcome) ^ 2)
        noise_distribution)
    (noise_has_mean_zero : ∀ k,
      ∫ outcome, inner ℝ (patterns k) (noise outcome) ∂noise_distribution = 0)
    (noise_has_the_variance : ∀ k,
      ∫ outcome, inner ℝ (patterns k) (noise outcome) ^ 2 ∂noise_distribution
        = noise_variance) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let squared_travel := fun outcome =>
      GET_TRAVEL linear_predict (clean_labels + noise outcome) start_weights ^ 2
    let clean_along := fun k =>
      inner ℝ (patterns k) (GET_RESIDUAL linear_predict clean_labels start_weights)
    ∫ outcome, squared_travel outcome ∂noise_distribution
      = ∑ k, (clean_along k ^ 2 + noise_variance) / strength k := by
  unfold_named_pieces
  set clean_along : Patterns → ℝ := fun k =>
    inner ℝ (patterns k)
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) clean_labels start_weights)
    with clean_along_def
  -- Pattern by pattern: the clean part and the noise part add, then are squared.
  have split : ∀ outcome,
      GET_TRAVEL (predict : Weights →ₗ[ℝ] Outputs) (clean_labels + noise outcome)
          start_weights ^ 2
        = ∑ k, (clean_along k ^ 2
            + (2 * clean_along k) * inner ℝ (patterns k) (noise outcome)
            + inner ℝ (patterns k) (noise outcome) ^ 2) / strength k := by
    intro outcome
    rw [the_squared_travel_is_the_sum_over_patterns_of_squared_residual_over_strength
      predict patterns strength strengths_are_positive each_is_a_pattern]
    refine Finset.sum_congr rfl fun k _ => ?_
    have residual_splits :
        GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) (clean_labels + noise outcome)
            start_weights
          = GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) clean_labels start_weights
              + noise outcome := by
      simp only [GET_RESIDUAL]
      abel
    beta_reduce
    rw [residual_splits, inner_add_right]
    simp only [clean_along_def]
    ring
  simp only [split]
  have cross_is_integrable : ∀ k,
      Integrable (fun outcome => clean_along k ^ 2
        + (2 * clean_along k) * inner ℝ (patterns k) (noise outcome))
        noise_distribution :=
    fun k => (integrable_const _).add ((noise_is_integrable k).const_mul _)
  rw [integral_finsetSum (f := fun k outcome => (clean_along k ^ 2
      + (2 * clean_along k) * inner ℝ (patterns k) (noise outcome)
      + inner ℝ (patterns k) (noise outcome) ^ 2) / strength k) Finset.univ
    fun k _ => ((cross_is_integrable k).add (noise_square_is_integrable k)).div_const _]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [integral_div, integral_add (cross_is_integrable k) (noise_square_is_integrable k),
    integral_add (integrable_const _) ((noise_is_integrable k).const_mul _),
    integral_const_mul, noise_has_mean_zero k, noise_has_the_variance k]
  simp

/-- **A new training row never raises the weakest strength.** The model reads
its output on training point `i` as the inner product of `rows i` with the
weights. Its patterns live in the outputs, one number per training point, and
the strength of a pattern `u` is `‖Aᵀu‖²`. Adding training points never raises
the least strength over all patterns. -/
theorem a_new_training_row_never_raises_the_weakest_strength_of_the_patterns
    (rows : ℕ → Weights)
    (point_count : ℕ)
    (later_count : ℕ)
    (some_point : 1 ≤ point_count)
    (rows_are_added : point_count ≤ later_count) :
    let predict        := adjoint (MAKE_FEATURE_PREDICT rows point_count)
    let bigger_predict := adjoint (MAKE_FEATURE_PREDICT rows later_count)
    GET_WEAKEST_STRENGTH (adjoint bigger_predict)
      ≤ GET_WEAKEST_STRENGTH (adjoint predict) := by
  unfold_named_pieces
  rw [adjoint_adjoint, adjoint_adjoint]
  exact weakest_weight_strength_falls_as_features_are_added rows point_count
    later_count some_point rows_are_added

end SquigglyLine
