/-
Double descent, the shape: the hardest direction is weakest at the threshold.

Double descent is a curve against the number of parameters: the test error
falls, rises to a peak where the model has as many parameters as training
points, and falls again. This file proves the shape of the quantity behind
the peak, for any features and any training points.

Add features one at a time. Feature `j` is a column `columns j`, its value
at each training point. With `parameter_count` features the model is a matrix
with one row per training point and `parameter_count` columns. Its weakest
strength is the squared length it gives the hardest unit vector: on the
weights while the matrix is tall, on the outputs once it is wide.

* While the matrix is tall, a new column can only lower the weakest strength
  (a unit weight vector of the smaller model, padded with zeros, is one of
  the bigger model).
* Once it is wide, a new column can only raise it (each output direction's
  strength is a sum of squares over the columns, and a new column adds one).
* At the threshold the matrix is square, and its two weakest strengths are
  equal (the smallest eigenvalue of `A.T @ A` is that of `A @ A.T`).

So the weakest strength is smallest at the threshold. A fit along a direction
of strength `strength` costs the residual over `√strength` in travel
(`../../connection-to-double-descent/double-descent/DoubleDescent.lean`), and a fit near the start is tame. How large the test
error gets at the peak is measured
(`book/connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb`), not proved.

Definitions:

| Name                      | Meaning                                       |
|---------------------------|-----------------------------------------------|
| `GET_WEAKEST_STRENGTH`    | least squared length a map gives a unit vector |
| `MAKE_FEATURE_PREDICT`    | the model with the first features             |
| `GET_WEAKEST_STRENGTH_AT` | the weakest strength, on the side that can be small |

Theorems:

* `weakest_strength_falls_until_the_threshold_and_rises_after`: the shape.
* `weakest_weight_strength_falls_as_features_are_added`: the tall side.
* `weakest_output_strength_rises_as_features_are_added`: the wide side.
* `weakest_strength_of_a_square_map_equals_that_of_its_adjoint`: the meeting
  point.
* `floor_passes_to_the_adjoint`, `weakest_strength_gives_a_floor`,
  `floor_squared_is_at_most_weakest_strength`,
  `weakest_strength_is_at_most_that_of_the_adjoint`,
  `weakest_strength_is_at_least_zero`: the steps of the meeting point.
* `feature_predict_equals_weighted_sum_of_columns`,
  `squared_length_of_correlations_equals_sum_of_squares`: the model in
  coordinates.
-/
import «connection-to-double-descent».«double-descent».DoubleDescent

namespace SquigglyLine

open ContinuousLinearMap

section WeakestStrength

variable {Space Image : Type*}
  [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
  [NormedAddCommGroup Image] [InnerProductSpace ℝ Image]

/-- The weakest strength of a linear map: the least squared length it gives
to a vector of length one. For a matrix it is the smallest eigenvalue of
`A.T @ A`. Python: `np.linalg.eigvalsh(A.T @ A).min()`. -/
noncomputable abbrev GET_WEAKEST_STRENGTH
    (map : Space →L[ℝ] Image) : ℝ :=
  sInf ((fun vector => ‖map vector‖ ^ 2) '' Metric.sphere (0 : Space) 1)

/-- The weakest strength is never negative: it is the least of squares. -/
theorem weakest_strength_is_at_least_zero
    (map : Space →L[ℝ] Image) :
    0 ≤ GET_WEAKEST_STRENGTH map :=
  Real.sInf_nonneg (by rintro _ ⟨vector, -, rfl⟩; positivity)

/-- **The weakest strength is a floor.** Every vector keeps at least the root
of the weakest strength times its length. -/
theorem weakest_strength_gives_a_floor
    (map : Space →L[ℝ] Image)
    (vector : Space) :
    let floor := √(GET_WEAKEST_STRENGTH map)
    floor * ‖vector‖ ≤ ‖map vector‖ := by
  unfold_named_pieces
  rcases eq_or_ne vector 0 with rfl | vector_ne_zero
  · simp
  have length_pos : 0 < ‖vector‖ := norm_pos_iff.mpr vector_ne_zero
  set strength := GET_WEAKEST_STRENGTH map
  -- Scale the vector to length one; the strength is at most its square.
  let unit_vector := ‖vector‖⁻¹ • vector
  have unit_vector_on_sphere : unit_vector ∈ Metric.sphere (0 : Space) 1 := by
    simp [unit_vector, norm_smul, length_pos.ne']
  have values_bounded :
      BddBelow ((fun vector => ‖map vector‖ ^ 2) ''
        Metric.sphere (0 : Space) 1) :=
    ⟨0, by rintro _ ⟨vector, -, rfl⟩; positivity⟩
  have strength_at_most : strength ≤ ‖map unit_vector‖ ^ 2 :=
    csInf_le values_bounded ⟨unit_vector, unit_vector_on_sphere, rfl⟩
  have unit_image_length :
      ‖map unit_vector‖ = ‖vector‖⁻¹ * ‖map vector‖ := by
    simp [unit_vector, norm_smul]
  have squared_floor : strength * ‖vector‖ ^ 2 ≤ ‖map vector‖ ^ 2 := by
    calc strength * ‖vector‖ ^ 2
        ≤ (‖vector‖⁻¹ * ‖map vector‖) ^ 2 * ‖vector‖ ^ 2 := by
          rw [← unit_image_length]; gcongr
      _ = ‖map vector‖ ^ 2 := by field_simp
  calc √strength * ‖vector‖
      = √(strength * ‖vector‖ ^ 2) := by
        rw [Real.sqrt_mul' _ (by positivity), Real.sqrt_sq (norm_nonneg _)]
    _ ≤ √(‖map vector‖ ^ 2) := Real.sqrt_le_sqrt squared_floor
    _ = ‖map vector‖ := Real.sqrt_sq (norm_nonneg _)

/-- A floor that holds for every vector is at most the root of the weakest
strength: its square is at most the weakest strength. -/
theorem floor_squared_is_at_most_weakest_strength
    [Nontrivial Space]
    (map : Space →L[ℝ] Image)
    (floor : ℝ)
    (floor_nonneg : 0 ≤ floor)
    (floor_holds : ∀ vector, floor * ‖vector‖ ≤ ‖map vector‖) :
    floor ^ 2 ≤ GET_WEAKEST_STRENGTH map := by
  obtain ⟨some_unit, some_unit_length⟩ := exists_norm_eq Space zero_le_one
  apply le_csInf (Set.Nonempty.image _
    ⟨some_unit, by simpa using some_unit_length⟩)
  rintro _ ⟨vector, vector_on_sphere, rfl⟩
  have length_is_one : ‖vector‖ = 1 := by simpa using vector_on_sphere
  have floor_at_most := floor_holds vector
  rw [length_is_one, mul_one] at floor_at_most
  exact pow_le_pow_left₀ floor_nonneg floor_at_most 2

/-- **A floor passes to the adjoint, between spaces of one size.** If a map
between spaces of the same dimension keeps every vector at least `floor`
times its length, so does its adjoint. -/
theorem floor_passes_to_the_adjoint
    [FiniteDimensional ℝ Space]
    [FiniteDimensional ℝ Image]
    [CompleteSpace Space]
    [CompleteSpace Image]
    (map : Space →L[ℝ] Image)
    (dimensions_agree : Module.finrank ℝ Space = Module.finrank ℝ Image)
    (floor : ℝ)
    (floor_nonneg : 0 ≤ floor)
    (floor_holds : ∀ vector, floor * ‖vector‖ ≤ ‖map vector‖)
    (target : Image) :
    floor * ‖target‖ ≤ ‖adjoint map target‖ := by
  rcases floor_nonneg.eq_or_lt with rfl | floor_pos
  · simp
  rcases eq_or_ne target 0 with rfl | target_ne_zero
  · simp
  have target_length_pos : 0 < ‖target‖ := norm_pos_iff.mpr target_ne_zero
  -- A positive floor sends no vector but zero to zero, and a map between
  -- spaces of one dimension that is one to one is also onto.
  have map_is_injective : Function.Injective (map : Space →ₗ[ℝ] Image) := by
    rw [← LinearMap.ker_eq_bot, LinearMap.ker_eq_bot']
    intro vector maps_to_zero
    have floor_at_most := floor_holds vector
    rw [show map vector = 0 from maps_to_zero, norm_zero] at floor_at_most
    have : ‖vector‖ ≤ 0 := by nlinarith [norm_nonneg vector]
    exact norm_le_zero_iff.mp this
  have map_is_surjective : Function.Surjective (map : Space →ₗ[ℝ] Image) :=
    (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
      dimensions_agree).mp map_is_injective
  obtain ⟨preimage, preimage_maps_to_target⟩ := map_is_surjective target
  change map preimage = target at preimage_maps_to_target
  -- The target's squared length is its inner product with `map preimage`,
  -- which the adjoint moves across.
  have squared_length_at_most :
      ‖target‖ ^ 2 ≤ ‖adjoint map target‖ * ‖preimage‖ := by
    calc ‖target‖ ^ 2
        = inner ℝ (adjoint map target) preimage := by
          rw [adjoint_inner_left, preimage_maps_to_target,
            real_inner_self_eq_norm_sq]
      _ ≤ ‖adjoint map target‖ * ‖preimage‖ := real_inner_le_norm _ _
  have preimage_floor : floor * ‖preimage‖ ≤ ‖target‖ := by
    simpa [preimage_maps_to_target] using floor_holds preimage
  have scaled : ‖target‖ * (floor * ‖target‖)
      ≤ ‖target‖ * ‖adjoint map target‖ := by
    nlinarith [mul_le_mul_of_nonneg_left squared_length_at_most floor_pos.le,
      mul_le_mul_of_nonneg_left preimage_floor
        (norm_nonneg (adjoint map target))]
  exact le_of_mul_le_mul_left scaled target_length_pos

/-- Between spaces of one dimension, the weakest strength of a map is at most
that of its adjoint: the map's floor passes to the adjoint, and a floor
squared is at most the weakest strength. -/
theorem weakest_strength_is_at_most_that_of_the_adjoint
    [FiniteDimensional ℝ Space]
    [FiniteDimensional ℝ Image]
    [CompleteSpace Space]
    [CompleteSpace Image]
    [Nontrivial Image]
    (map : Space →L[ℝ] Image)
    (dimensions_agree : Module.finrank ℝ Space = Module.finrank ℝ Image) :
    let strength_of_map     := GET_WEAKEST_STRENGTH map
    let strength_of_adjoint := GET_WEAKEST_STRENGTH (adjoint map)
    strength_of_map ≤ strength_of_adjoint := by
  unfold_named_pieces
  have strength_nonneg := weakest_strength_is_at_least_zero map
  have floor_squared := floor_squared_is_at_most_weakest_strength
    (adjoint map) _ (Real.sqrt_nonneg _)
    (floor_passes_to_the_adjoint map dimensions_agree _
      (Real.sqrt_nonneg _) (weakest_strength_gives_a_floor map))
  rwa [Real.sq_sqrt strength_nonneg] at floor_squared

/-- **A square map and its adjoint have one weakest strength.** Between spaces
of the same dimension, the least squared length a map gives a unit vector
equals the least its adjoint gives. For a square matrix: `A.T @ A` and
`A @ A.T` have the same smallest eigenvalue. -/
theorem weakest_strength_of_a_square_map_equals_that_of_its_adjoint
    [FiniteDimensional ℝ Space]
    [FiniteDimensional ℝ Image]
    [CompleteSpace Space]
    [CompleteSpace Image]
    [Nontrivial Space]
    (map : Space →L[ℝ] Image)
    (dimensions_agree : Module.finrank ℝ Space = Module.finrank ℝ Image) :
    let strength_of_map     := GET_WEAKEST_STRENGTH map
    let strength_of_adjoint := GET_WEAKEST_STRENGTH (adjoint map)
    strength_of_map = strength_of_adjoint := by
  unfold_named_pieces
  have : Nontrivial Image :=
    Module.nontrivial_of_finrank_pos
      (dimensions_agree ▸ Module.finrank_pos)
  apply le_antisymm
    (weakest_strength_is_at_most_that_of_the_adjoint map dimensions_agree)
  have back := weakest_strength_is_at_most_that_of_the_adjoint
    (adjoint map) dimensions_agree.symm
  rwa [adjoint_adjoint] at back

end WeakestStrength

section Threshold

variable {Outputs : Type*}
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- The model that uses the first `parameter_count` features. Feature `j`
is the column `columns j`: its value at each training point. The model sends
weights to `Σ weights j • columns j`, one output per training point.
Python: `X[:, :parameter_count] @ weights`. -/
noncomputable abbrev MAKE_FEATURE_PREDICT
    (columns : ℕ → Outputs)
    (parameter_count : ℕ) :
    EuclideanSpace ℝ (Fin parameter_count) →L[ℝ] Outputs :=
  ∑ j : Fin parameter_count, (EuclideanSpace.proj j).smulRight (columns j)

omit [CompleteSpace Outputs] in
/-- The model's prediction is the weighted sum of the columns. -/
theorem feature_predict_equals_weighted_sum_of_columns
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (weights : EuclideanSpace ℝ (Fin parameter_count)) :
    let prediction := MAKE_FEATURE_PREDICT columns parameter_count weights
    prediction = ∑ j : Fin parameter_count, weights j • columns j := by
  unfold_named_pieces
  simp

/-- The adjoint of the model sends a vector of outputs to its inner product
with each column, and its squared length is the sum of their squares.
Python: `np.sum((X[:, :parameter_count].T @ direction) ** 2)`. -/
theorem squared_length_of_correlations_equals_sum_of_squares
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (direction : Outputs) :
    let predict := MAKE_FEATURE_PREDICT columns parameter_count
    let correlations := adjoint predict direction
    ‖correlations‖ ^ 2
      = ∑ j ∈ Finset.range parameter_count,
          inner ℝ (columns j) direction ^ 2 := by
  unfold_named_pieces
  set predict := MAKE_FEATURE_PREDICT columns parameter_count
  have each_coordinate (index : Fin parameter_count) :
      (adjoint predict direction) index
        = inner ℝ (columns index) direction := by
    have column_of_single :
        predict (EuclideanSpace.single index 1) = columns index := by
      rw [feature_predict_equals_weighted_sum_of_columns]
      simp [PiLp.single_apply]
    rw [← column_of_single, ← adjoint_inner_right,
      EuclideanSpace.inner_single_left]
    simp
  rw [EuclideanSpace.real_norm_sq_eq]
  simp_rw [each_coordinate]
  exact Fin.sum_univ_eq_sum_range
    (fun j => inner ℝ (columns j) direction ^ 2) parameter_count

/-- The weakest strength of the model with `parameter_count` features, on
the side where it can be small: on the weights while there are no more
features than training points, on the outputs once there are more. This is
the strength of the direction that is hardest to fit.
Python: `np.linalg.svd(X[:, :parameter_count])[1].min() ** 2`. -/
noncomputable abbrev GET_WEAKEST_STRENGTH_AT
    (columns : ℕ → Outputs)
    (parameter_count : ℕ) : ℝ :=
  let predict     := MAKE_FEATURE_PREDICT columns parameter_count
  let point_count := Module.finrank ℝ Outputs
  if parameter_count ≤ point_count then GET_WEAKEST_STRENGTH predict
  else GET_WEAKEST_STRENGTH (adjoint predict)

omit [CompleteSpace Outputs] in
/-- **A new feature can only weaken the weakest weight direction.** Every
unit weight vector of the smaller model is one of the bigger model, padded
with zeros, with the same prediction. -/
theorem weakest_weight_strength_falls_as_features_are_added
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (later_count : ℕ)
    (some_feature : 1 ≤ parameter_count)
    (count_grows : parameter_count ≤ later_count) :
    let predict        := MAKE_FEATURE_PREDICT columns parameter_count
    let bigger_predict := MAKE_FEATURE_PREDICT columns later_count
    GET_WEAKEST_STRENGTH bigger_predict ≤ GET_WEAKEST_STRENGTH predict := by
  unfold_named_pieces
  obtain ⟨extra_count, rfl⟩ := Nat.exists_eq_add_of_le count_grows
  apply csInf_le_csInf
  · exact ⟨0, by rintro _ ⟨vector, -, rfl⟩; positivity⟩
  · refine ⟨_, EuclideanSpace.single ⟨0, some_feature⟩ 1, ?_, rfl⟩
    simp
  rintro _ ⟨weights, weights_on_sphere, rfl⟩
  -- Pad the weights with zeros for the new features.
  let padded : EuclideanSpace ℝ (Fin (parameter_count + extra_count)) :=
    WithLp.toLp 2
      (Fin.append (fun j => weights j) (0 : Fin extra_count → ℝ))
  have same_squared_length : ‖padded‖ ^ 2 = ‖weights‖ ^ 2 := by
    simp [padded, EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_add]
  have same_length : ‖padded‖ = ‖weights‖ :=
    (pow_left_inj₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).mp
      same_squared_length
  have same_prediction :
      MAKE_FEATURE_PREDICT columns (parameter_count + extra_count) padded
        = MAKE_FEATURE_PREDICT columns parameter_count weights := by
    simp only [feature_predict_equals_weighted_sum_of_columns]
    simp [padded, Fin.sum_univ_add]
  refine ⟨padded, ?_, by simp only [same_prediction]⟩
  simpa [same_length] using weights_on_sphere

/-- **A new feature can only strengthen the weakest output direction.**
Each output direction's strength is a sum of squares over the features, and a
new feature adds one more square. -/
theorem weakest_output_strength_rises_as_features_are_added
    [Nontrivial Outputs]
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (later_count : ℕ)
    (count_grows : parameter_count ≤ later_count) :
    let predict        := MAKE_FEATURE_PREDICT columns parameter_count
    let bigger_predict := MAKE_FEATURE_PREDICT columns later_count
    GET_WEAKEST_STRENGTH (adjoint predict)
      ≤ GET_WEAKEST_STRENGTH (adjoint bigger_predict) := by
  unfold_named_pieces
  obtain ⟨some_unit, some_unit_length⟩ := exists_norm_eq Outputs zero_le_one
  apply le_csInf (Set.Nonempty.image _
    ⟨some_unit, by simpa using some_unit_length⟩)
  rintro _ ⟨direction, direction_on_sphere, rfl⟩
  have values_bounded :
      BddBelow ((fun vector =>
        ‖adjoint (MAKE_FEATURE_PREDICT columns parameter_count) vector‖ ^ 2)
          '' Metric.sphere (0 : Outputs) 1) :=
    ⟨0, by rintro _ ⟨vector, -, rfl⟩; positivity⟩
  calc GET_WEAKEST_STRENGTH
          (adjoint (MAKE_FEATURE_PREDICT columns parameter_count))
      ≤ ‖adjoint (MAKE_FEATURE_PREDICT columns parameter_count)
          direction‖ ^ 2 :=
        csInf_le values_bounded ⟨direction, direction_on_sphere, rfl⟩
    _ ≤ ‖adjoint (MAKE_FEATURE_PREDICT columns later_count)
          direction‖ ^ 2 := by
        simp only [squared_length_of_correlations_equals_sum_of_squares]
        exact Finset.sum_le_sum_of_subset_of_nonneg
          (Finset.range_mono count_grows) (fun _ _ _ => sq_nonneg _)

/-- **Double descent, the shape: the weakest strength dips at the threshold.**
Take any features, added one at a time, and any training points (one output
each). The strength of the hardest direction to fit falls while features are
added up to the number of training points, and rises after. It is smallest
where the model has exactly as many parameters as training points. A fit
along a direction of strength `strength` costs the residual over
`√strength` in travel
(`travel_along_a_direction_equals_residual_over_root_of_strength`), so that
is where the travel can peak. -/
theorem weakest_strength_falls_until_the_threshold_and_rises_after
    [FiniteDimensional ℝ Outputs]
    (columns : ℕ → Outputs)
    (some_training_point : 0 < Module.finrank ℝ Outputs) :
    let point_count := Module.finrank ℝ Outputs
    let strength    := GET_WEAKEST_STRENGTH_AT columns
    let falls_until_the_threshold :=
      ∀ parameter_count later_count,
        1 ≤ parameter_count → parameter_count ≤ later_count →
        later_count ≤ point_count →
        strength later_count ≤ strength parameter_count
    let rises_after_the_threshold :=
      ∀ parameter_count later_count,
        point_count ≤ parameter_count → parameter_count ≤ later_count →
        strength parameter_count ≤ strength later_count
    falls_until_the_threshold ∧ rises_after_the_threshold := by
  unfold_named_pieces
  have : Nontrivial Outputs :=
    Module.nontrivial_of_finrank_pos some_training_point
  set point_count := Module.finrank ℝ Outputs
  -- At the threshold the model is square, and the two sides agree.
  have square_sides_agree :
      GET_WEAKEST_STRENGTH (MAKE_FEATURE_PREDICT columns point_count)
        = GET_WEAKEST_STRENGTH
            (adjoint (MAKE_FEATURE_PREDICT columns point_count)) := by
    have : Nontrivial (EuclideanSpace ℝ (Fin point_count)) :=
      Module.nontrivial_of_finrank_pos (R := ℝ)
        (by rw [finrank_euclideanSpace_fin]; exact some_training_point)
    exact weakest_strength_of_a_square_map_equals_that_of_its_adjoint _
      (by simp [point_count])
  -- Each value is the weight side up to the threshold, the output side after.
  have weight_side (count : ℕ) (at_most_points : count ≤ point_count) :
      GET_WEAKEST_STRENGTH_AT columns count
        = GET_WEAKEST_STRENGTH (MAKE_FEATURE_PREDICT columns count) := by
    simp [GET_WEAKEST_STRENGTH_AT, point_count, at_most_points]
  have output_side (count : ℕ) (past_points : ¬ count ≤ point_count) :
      GET_WEAKEST_STRENGTH_AT columns count
        = GET_WEAKEST_STRENGTH
            (adjoint (MAKE_FEATURE_PREDICT columns count)) := by
    simp [GET_WEAKEST_STRENGTH_AT, point_count, past_points]
  constructor
  · intro parameter_count later_count some_feature count_grows at_most_points
    rw [weight_side _ at_most_points,
      weight_side _ (count_grows.trans at_most_points)]
    exact weakest_weight_strength_falls_as_features_are_added columns
      parameter_count later_count some_feature count_grows
  · intro parameter_count later_count at_least_points count_grows
    rcases eq_or_ne later_count point_count with bigger_at | bigger_off
    · -- Both counts are the threshold itself.
      have parameter_at : parameter_count = later_count := by omega
      rw [parameter_at]
    have bigger_past : ¬ later_count ≤ point_count := by omega
    rw [output_side _ bigger_past]
    by_cases parameter_at_threshold : parameter_count ≤ point_count
    · have parameter_at : parameter_count = point_count := by omega
      rw [weight_side _ parameter_at_threshold, parameter_at,
        square_sides_agree]
      exact weakest_output_strength_rises_as_features_are_added columns
        point_count later_count (parameter_at ▸ count_grows)
    · rw [output_side _ parameter_at_threshold]
      exact weakest_output_strength_rises_as_features_are_added columns
        parameter_count later_count count_grows

end Threshold

end SquigglyLine
