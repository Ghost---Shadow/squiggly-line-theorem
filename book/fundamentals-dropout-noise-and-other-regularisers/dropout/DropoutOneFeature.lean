/-
Dropout with one feature, and what dropout does not see. For the page
"Dropout is weight decay".

In plain English. `dropout_adds_a_penalty_over_a_dataset` says that the
expected loss under dropout is the plain loss plus `mask_variance` times the
sum over the features of (total squared size of the feature) times (its
weight squared).

* **One feature: dropout shrinks the least-squares weight by the keep
  share.** With one feature the plain loss is
  `Σ (label - value * weight)²` and the penalty is
  `mask_variance * feature_size * weight²`, where `feature_size` is the sum
  of the squared values. Both are parabolas in the weight, and so is their
  sum. Its lowest point is the least-squares weight divided by
  `1 + mask_variance`. For the usual mask with keep share `keep_share` the
  variance is `(1 - keep_share) / keep_share`, so `1 + mask_variance` is
  `1 / keep_share`: the best weight under dropout is `keep_share` times the
  least-squares weight.
* **Dropout does not see a rescaling of a feature.** Multiply the values of
  a feature by a number and divide its weight by the same number. Every
  product "value times weight" is as before, and the loss under dropout
  reads only those products, so it does not change. Plain weight decay reads
  the weights alone, so it changes unless every factor is one or minus one
  (that half is not proved here). So dropout is weight decay only once
  the features have equal sizes.

Theorems:
* `loss_plus_dropout_penalty_is_a_parabola_around_the_shrunk_weight`
* `dropout_with_one_feature_is_least_at_the_shrunk_weight`
* `usual_mask_shrinks_the_least_squares_weight_by_the_keep_share`
* `dropout_loss_does_not_see_a_rescaling_of_a_feature`
-/
import «fundamentals-dropout-noise-and-other-regularisers».«dropout-and-noise».Dropout

namespace SquigglyLine

section OneFeature

variable {Examples : Type*} [Fintype Examples]

/-- **The loss under dropout is a parabola around the shrunk weight.** With
one feature of total squared size `feature_size`, the plain loss plus the
dropout penalty at `weight` is its value at the shrunk weight plus
`feature_size * (1 + mask_variance)` times the squared distance to it. -/
theorem loss_plus_dropout_penalty_is_a_parabola_around_the_shrunk_weight
    (labels feature_values : Examples → ℝ)
    {mask_variance : ℝ}
    (one_plus_variance_ne_zero : 1 + mask_variance ≠ 0)
    (feature_is_not_zero : ∑ i, feature_values i ^ 2 ≠ 0)
    (weight : ℝ) :
    let feature_size  := ∑ i, feature_values i ^ 2
    let dropout_loss  := fun any_weight : ℝ =>
      ∑ i, (labels i - feature_values i * any_weight) ^ 2
        + mask_variance * (feature_size * any_weight ^ 2)
    let least_squares_weight := (∑ i, feature_values i * labels i) / feature_size
    let shrunk_weight := least_squares_weight / (1 + mask_variance)
    dropout_loss weight
      = dropout_loss shrunk_weight
        + feature_size * (1 + mask_variance) * (weight - shrunk_weight) ^ 2 := by
  intro feature_size dropout_loss least_squares_weight shrunk_weight
  have expand : ∀ any_weight : ℝ,
      ∑ i, (labels i - feature_values i * any_weight) ^ 2
        = ∑ i, labels i ^ 2
          - 2 * any_weight * ∑ i, feature_values i * labels i
          + any_weight ^ 2 * feature_size := by
    intro any_weight
    simp only [feature_size, Finset.mul_sum, ← Finset.sum_sub_distrib,
      ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  show ∑ i, (labels i - feature_values i * weight) ^ 2
        + mask_variance * (feature_size * weight ^ 2)
    = ∑ i, (labels i - feature_values i * shrunk_weight) ^ 2
        + mask_variance * (feature_size * shrunk_weight ^ 2)
      + feature_size * (1 + mask_variance) * (weight - shrunk_weight) ^ 2
  rw [expand weight, expand shrunk_weight]
  have overlap_is :
      ∑ i, feature_values i * labels i
        = feature_size * (1 + mask_variance) * shrunk_weight := by
    show _ = feature_size * (1 + mask_variance)
      * ((∑ i, feature_values i * labels i) / feature_size / (1 + mask_variance))
    have feature_size_ne_zero : feature_size ≠ 0 := feature_is_not_zero
    field_simp
  rw [overlap_is]
  ring

/-- **Dropout with one feature is least at the shrunk weight.** For a mask
variance that is at least zero, no weight has a lower plain loss plus dropout
penalty than the least-squares weight divided by `1 + mask_variance`. -/
theorem dropout_with_one_feature_is_least_at_the_shrunk_weight
    (labels feature_values : Examples → ℝ)
    {mask_variance : ℝ}
    (mask_variance_nonneg : 0 ≤ mask_variance)
    (feature_is_not_zero : ∑ i, feature_values i ^ 2 ≠ 0)
    (weight : ℝ) :
    let feature_size  := ∑ i, feature_values i ^ 2
    let dropout_loss  := fun any_weight : ℝ =>
      ∑ i, (labels i - feature_values i * any_weight) ^ 2
        + mask_variance * (feature_size * any_weight ^ 2)
    let least_squares_weight := (∑ i, feature_values i * labels i) / feature_size
    let shrunk_weight := least_squares_weight / (1 + mask_variance)
    dropout_loss shrunk_weight ≤ dropout_loss weight := by
  intro feature_size dropout_loss least_squares_weight shrunk_weight
  have parabola :=
    loss_plus_dropout_penalty_is_a_parabola_around_the_shrunk_weight
      labels feature_values (mask_variance := mask_variance)
      (by linarith) feature_is_not_zero weight
  simp only at parabola
  have feature_size_nonneg : 0 ≤ feature_size :=
    Finset.sum_nonneg fun i _ => sq_nonneg _
  have extra_nonneg :
      0 ≤ feature_size * (1 + mask_variance) * (weight - shrunk_weight) ^ 2 :=
    mul_nonneg (mul_nonneg feature_size_nonneg (by linarith)) (sq_nonneg _)
  show dropout_loss shrunk_weight ≤ dropout_loss weight
  have parabola' : dropout_loss weight
      = dropout_loss shrunk_weight
        + feature_size * (1 + mask_variance) * (weight - shrunk_weight) ^ 2 :=
    parabola
  linarith

end OneFeature

/-- **The usual mask shrinks by the keep share.** The usual dropout mask with
keep share `keep_share` has variance `(1 - keep_share) / keep_share`, and
dividing by one plus that variance is multiplying by the keep share. -/
theorem usual_mask_shrinks_the_least_squares_weight_by_the_keep_share
    {keep_share : ℝ}
    (keep_share_pos : 0 < keep_share)
    (least_squares_weight : ℝ) :
    let mask_variance := (1 - keep_share) / keep_share
    let shrunk_weight := least_squares_weight / (1 + mask_variance)
    shrunk_weight = keep_share * least_squares_weight := by
  intro mask_variance shrunk_weight
  show least_squares_weight / (1 + (1 - keep_share) / keep_share)
    = keep_share * least_squares_weight
  have one_plus_variance : 1 + (1 - keep_share) / keep_share = 1 / keep_share := by
    field_simp
    ring
  rw [one_plus_variance]
  field_simp

section Rescaling

variable {Examples Features : Type*} [Fintype Examples] [Fintype Features]

/-- **Dropout does not see a rescaling of a feature.** Multiply the values of
each feature `j` by `factors j`, which is not zero, and divide its weight by
`factors j`. The plain loss and the dropout penalty are both as before. The
squared length of the weights, which weight decay reads, changes unless every
factor is one or minus one; that half is not proved here. -/
theorem dropout_loss_does_not_see_a_rescaling_of_a_feature
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (weights factors : Features → ℝ)
    (factors_are_not_zero : ∀ j, factors j ≠ 0)
    (mask_variance : ℝ) :
    let dropout_loss := fun (values : FeatureTable Examples Features)
        (any_weights : Features → ℝ) =>
      ∑ i, (labels i - ∑ j, values i j * any_weights j) ^ 2
        + mask_variance * ∑ j, (∑ i, values i j ^ 2) * any_weights j ^ 2
    let rescaled_values  : FeatureTable Examples Features :=
      fun i j => feature_values i j * factors j
    let rescaled_weights : Features → ℝ := fun j => weights j / factors j
    dropout_loss rescaled_values rescaled_weights
      = dropout_loss feature_values weights := by
  intro dropout_loss rescaled_values rescaled_weights
  show ∑ i, (labels i
        - ∑ j, feature_values i j * factors j * (weights j / factors j)) ^ 2
      + mask_variance
        * ∑ j, (∑ i, (feature_values i j * factors j) ^ 2)
          * (weights j / factors j) ^ 2
    = ∑ i, (labels i - ∑ j, feature_values i j * weights j) ^ 2
      + mask_variance * ∑ j, (∑ i, feature_values i j ^ 2) * weights j ^ 2
  have products_are_kept : ∀ i j,
      feature_values i j * factors j * (weights j / factors j)
        = feature_values i j * weights j := by
    intro i j
    have := factors_are_not_zero j
    field_simp
  have sizes_are_kept : ∀ j,
      (∑ i, (feature_values i j * factors j) ^ 2) * (weights j / factors j) ^ 2
        = (∑ i, feature_values i j ^ 2) * weights j ^ 2 := by
    intro j
    have := factors_are_not_zero j
    simp only [mul_pow, ← Finset.sum_mul]
    field_simp
  simp only [products_are_kept, sizes_are_kept]

end Rescaling

end SquigglyLine
