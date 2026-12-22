/-
What it takes to be an instance of the squiggly line theorem.

`squiggly_line_theorem_general` of `Compression.lean` asks three things of a
random model and gives four claims back. This file gives each side one name,
so that "this model is an instance of the theorem" is a statement of one
line: the model meets the three conditions.

| Name                                   | Meaning                                         |
|----------------------------------------|-------------------------------------------------|
| `MEETS_THE_CONDITIONS_OF_THE_THEOREM`  | every draw covers, no draw is too steep, and the output has the same distribution at every input |
| `OBEYS_THE_FOUR_CLAIMS`                | squeezed, vanishes, flat, warp: the four claims |

Theorem: `a_model_that_meets_the_conditions_obeys_the_four_claims`. Its proof is
one call to `squiggly_line_theorem_general`, so the four claims written here
are the claims of that theorem, checked by Lean.

The instances are next to their models:
`the_egg_carton_meets_the_conditions_of_the_theorem` (`EggCartonTheorem.lean`),
`the_sinusoidal_score_meets_the_conditions_of_the_theorem`
(`EggCartonTransformer.lean`) and
`the_tent_wave_meets_the_conditions_of_the_theorem` (`TentWave.lean`).
-/
import «the-squiggly-line-theorem».«any-function».Compression

namespace SquigglyLine

open MeasureTheory Filter Topology NNReal

variable {Inputs : Type*} [SeminormedAddCommGroup Inputs] [NormedSpace ℝ Inputs]
  [MeasurableSpace Inputs]

/-- **The three conditions of the theorem.** What
`squiggly_line_theorem_general` asks of a random model. -/
structure MEETS_THE_CONDITIONS_OF_THE_THEOREM
    (random_model : RandomFunction Inputs)
    (reach : ℝ)
    (slope_limit : SlopeLimit)
    (label_range : Set ℝ) : Prop where
  /-- Every draw reaches every label within `reach`. -/
  every_draw_covers :
    ∀ parameters,
      COVERS_WITHIN (random_model.eval parameters) reach label_range
  /-- No draw is steeper than `slope_limit`. -/
  every_slope_is_bounded :
    ∀ parameters,
      LipschitzWith slope_limit (random_model.eval parameters)
  /-- The output has the same distribution at every input. -/
  marginals_are_homogeneous : HAS_HOMOGENEOUS_MARGINALS random_model

/-- **The four claims of the theorem**, for a random model squeezed by a
factor: the conclusion of `squiggly_line_theorem_general`, word for word. -/
def OBEYS_THE_FOUR_CLAIMS
    (random_model : RandomFunction Inputs)
    (reach : ℝ)
    (slope_limit : SlopeLimit)
    (label_range : Set ℝ)
    (loss_fn : RealFunction)
    (data_distribution : DataDistributionOver Inputs) : Prop :=

  -- Claim 1: the distance is squeezed between two bounds.
  let claim_1_distance_is_squeezed : Prop :=
    ∀ {squeeze_factor : ℝ}, 0 < squeeze_factor →
      ∀ (parameters : random_model.Param) (data_point : DataPoint Inputs),
        let squeezed_model :=
          (random_model.compress squeeze_factor).eval parameters
        let vertical_error   := GET_VERTICAL_ERROR squeezed_model data_point
        let nearest_distance := GET_NEAREST_DISTANCE squeezed_model data_point
        let slope_bound      := √(1 + (squeeze_factor * slope_limit) ^ 2)  -- Pythagoras: 1 across, squeeze_factor * slope_limit up
        let lower_bound      := vertical_error / slope_bound               -- a curve no steeper than that cannot pass any closer
        let upper_bound      := reach / squeeze_factor                     -- the covering distance, squeezed
        let label_is_in_range :=
          GET_LABEL data_point ∈ label_range
        let is_above_lower_bound := lower_bound ≤ nearest_distance
        let is_below_upper_bound := nearest_distance ≤ upper_bound
        label_is_in_range →
          is_above_lower_bound ∧ is_below_upper_bound

  -- Claim 2: the average distance goes to zero.
  let claim_2_distance_vanishes : Prop :=
    GOES_TO_ZERO_AS_INPUT_GROWS fun squeeze_factor =>  -- it is at most reach / squeeze_factor
      (random_model.compress squeeze_factor).expected
        GET_NEAREST_DISTANCE data_distribution

  -- Claim 3: the average loss is the same at every squeeze factor.
  let claim_3_loss_is_flat : Prop :=
    ∀ squeeze_factor other_factor : ℝ,
      let loss_here :=
        (random_model.compress squeeze_factor).expected
          (GET_RESIDUAL_LOSS loss_fn) data_distribution
      let loss_there :=
        (random_model.compress other_factor).expected
          (GET_RESIDUAL_LOSS loss_fn) data_distribution
      loss_here = loss_there  -- squeezing only changes which input is read

  -- Claim 4: a small shift of the input fits any target in range.
  let claim_4_warp_fits_any_target : Prop :=
    ∀ {squeeze_factor : ℝ}, 0 < squeeze_factor →
      ∀ (parameters : random_model.Param) (target : Model Inputs),
        let squeezed_model :=
          (random_model.compress squeeze_factor).eval parameters
        let max_shift := reach / squeeze_factor
        let target_stays_in_range :=
          ∀ input, target input ∈ label_range
        target_stays_in_range → ∃ warp : WarpOver Inputs,
          let moves_each_input_a_little :=
            ∀ input, dist input (warp input) ≤ max_shift
          let hits_the_target :=
            ∀ input, squeezed_model (warp input) = target input
          moves_each_input_a_little ∧ hits_the_target

  claim_1_distance_is_squeezed ∧
  claim_2_distance_vanishes ∧
  claim_3_loss_is_flat ∧
  claim_4_warp_fits_any_target

/-- **A model that meets the three conditions obeys the four claims.** This
is `squiggly_line_theorem_general` with each side under one name. -/
theorem a_model_that_meets_the_conditions_obeys_the_four_claims
    -- Given: a random model that meets the three conditions.
    {random_model : RandomFunction Inputs}
    {reach : ℝ}
    {slope_limit : SlopeLimit}
    {label_range : Set ℝ}
    (meets_the_conditions :
      MEETS_THE_CONDITIONS_OF_THE_THEOREM random_model reach slope_limit
        label_range)
    -- Given: a loss on the residual, such as `r ^ 2` or `|r|`.
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)  -- so its average exists; every loss in common use passes
    -- Given: the data, with labels in the range the model covers.
    (data_distribution : DataDistributionOver Inputs)
    [IsProbabilityMeasure data_distribution]   -- the probabilities add up to 1
    (labels_in_range :
      ∀ᵐ data_point ∂data_distribution,
        GET_LABEL data_point ∈ label_range) :
    OBEYS_THE_FOUR_CLAIMS random_model reach slope_limit label_range loss_fn
      data_distribution :=
  squiggly_line_theorem_general random_model
    meets_the_conditions.every_draw_covers
    meets_the_conditions.every_slope_is_bounded
    meets_the_conditions.marginals_are_homogeneous
    loss_is_measurable data_distribution labels_in_range

end SquigglyLine
