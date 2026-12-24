/-
The squiggly line theorem, for a hyper egg carton with one dominant term.

`EggCartonTheorem.lean` for any finite set of inputs (axes) in place of two.
Squeeze a hyper egg carton by a factor: every frequency is multiplied by the
factor. Pick one term, the `main` term, and let `reach` be any number at least
the half wave of the main term along every axis. The labels of the data lie in
the band `[-(main - others), main - others]`.

1. *Squeezing is closer, at a known rate.* At every data point and every draw
   the distance to the nearest point of the surface lies between
   `vertical_error / sqrt(1 + (squeeze * slope_limit)^2)` and
   `reach / squeeze`.
2. *All the way.* The average distance goes to zero as the squeeze grows.
3. *The loss does not see it.* The average loss, for every regression loss, is
   the same at every squeeze.
4. *A small shift cashes it in.* Any target with values in the band is fitted
   exactly after moving each input by at most `reach / squeeze`.

The proof is four calls, one per claim, to lemmas of `HyperEggCarton.lean`,
`../../the-squiggly-line-theorem/nearness/Oscillation.lean` and `../../the-squiggly-line-theorem/the-blind-loss/Marginal.lean`.

| Name                                | Meaning                                  |
|-------------------------------------|------------------------------------------|
| `MAKE_SQUEEZED_HYPER_EGG_CARTON`    | the hyper egg carton with every frequency scaled |
-/
import «connection-to-egg-cartons».«the-egg-carton».HyperEggCarton

namespace SquigglyLine

open MeasureTheory Filter Topology Real

variable {Term Axis : Type} [Fintype Term] [Fintype Axis]
  [DecidableEq Term] [DecidableEq Axis]

/-- The hyper egg carton with every frequency multiplied by the squeeze factor. -/
noncomputable abbrev MAKE_SQUEEZED_HYPER_EGG_CARTON
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (squeeze_factor : ℝ) : RandomFunction (Axis → ℝ) :=
  MAKE_RANDOM_HYPER_EGG_CARTON amplitude
    (fun term axis => squeeze_factor * frequency term axis)

/-- Every draw of the squeezed hyper egg carton covers the dominant band within
the reach divided by the squeeze. -/
theorem squeezed_dominant_hyper_egg_carton_covers_its_band
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (frequency_pos : ∀ term axis, 0 < frequency term axis)
    (main : Term)
    (walk_axis : Axis)
    {reach : ℝ}
    (reach_is_a_half_wave : ∀ axis, PI / frequency main axis ≤ reach)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor)
    (phases : HyperPhases Term Axis) :
    let squeezed_surface :=
      (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
        squeeze_factor).eval phases
    let shorter_reach := reach / squeeze_factor  -- every distance is divided
    let dominant_band := GET_DOMINANT_BAND amplitude main
    COVERS_WITHIN squeezed_surface shorter_reach dominant_band :=
  squeezed_hyper_egg_carton_covers_its_band_within_a_shorter_reach amplitude
    frequency phases
    (dominant_term_hyper_egg_carton_covers_its_band amplitude frequency
      frequency_pos phases main walk_axis reach_is_a_half_wave)
    squeeze_pos

/-- **The squiggly line theorem (for a hyper egg carton with one dominant
term).** A squeezed surface is closer to the data, at rate `1 / squeeze` and
all the way to zero. No regression loss sees this at the start, and a shift of
the input no larger than that distance turns it into an exact fit. -/
theorem squiggly_line_theorem_for_the_hyper_egg_carton
    -- Given: the heights, and the frequency of every term along every axis, all positive.
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (frequency_pos : ∀ term axis, 0 < frequency term axis)
    -- Given: the term that is larger than all the others together, an axis to walk along, and a reach.
    (main : Term)
    (walk_axis : Axis)
    {reach : ℝ}
    (reach_is_a_half_wave : ∀ axis, PI / frequency main axis ≤ reach)
    -- Given: a loss on the residual, such as `r ^ 2` or `|r|`.
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)  -- so its average exists; every loss in common use passes
    -- Given: the data, as a distribution over `(point, label)` pairs.
    {data_distribution : DataDistributionOver (Axis → ℝ)}
    [IsProbabilityMeasure data_distribution]   -- the probabilities add up to 1
    -- Given: the labels lie in the band the dominant term guarantees.
    (labels_in_band :
      ∀ᵐ data_point ∂data_distribution,
        GET_LABEL data_point ∈ GET_DOMINANT_BAND amplitude main) :

    let slope_limit := ∑ term,
      |amplitude term| * ∑ axis, |frequency term axis|  -- of the unsqueezed surface

    -- Claim 1: the distance is squeezed between two bounds.
    let claim_1_distance_is_squeezed : Prop :=
      ∀ squeeze_factor : ℝ, 0 < squeeze_factor →
        ∀ phases : HyperPhases Term Axis,
        ∀ data_point : DataPoint (Axis → ℝ),
          let surface :=
            (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
              squeeze_factor).eval phases
          let vertical_error   := GET_VERTICAL_ERROR surface data_point
          let nearest_distance := GET_NEAREST_DISTANCE surface data_point
          let slope_bound      := √(1 + (squeeze_factor * slope_limit) ^ 2)  -- Pythagoras: 1 across, the squeezed slope limit up
          let lower_bound      := vertical_error / slope_bound               -- a surface no steeper than that cannot pass any closer
          let upper_bound      := reach / squeeze_factor                 -- within it the surface passes every height of the band
          let label_is_in_band :=
            GET_LABEL data_point ∈ GET_DOMINANT_BAND amplitude main
          let is_above_lower_bound := lower_bound ≤ nearest_distance
          let is_below_upper_bound := nearest_distance ≤ upper_bound
          label_is_in_band →
            is_above_lower_bound ∧ is_below_upper_bound

    -- Claim 2: the average distance goes to zero.
    let claim_2_distance_vanishes : Prop :=
      GOES_TO_ZERO_AS_INPUT_GROWS fun squeeze_factor =>  -- it is at most reach / squeeze, by claim 1
        (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
          squeeze_factor).expected GET_NEAREST_DISTANCE data_distribution

    -- Claim 3: the average loss is the same at every squeeze.
    let claim_3_loss_is_flat : Prop :=
      ∀ squeeze_factor other_squeeze_factor : ℝ,
        let loss_here :=
          (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
            squeeze_factor).expected (GET_RESIDUAL_LOSS loss_fn)
            data_distribution
        let loss_there :=
          (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
            other_squeeze_factor).expected (GET_RESIDUAL_LOSS loss_fn)
            data_distribution
        loss_here = loss_there  -- a squeeze only shifts the phases, and random phases stay random

    -- Claim 4: a small shift of the input fits any target in the band.
    let claim_4_warp_fits_any_target : Prop :=
      ∀ squeeze_factor : ℝ, 0 < squeeze_factor →
        ∀ phases : HyperPhases Term Axis,
        ∀ target : Model (Axis → ℝ),
          let surface :=
            (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
              squeeze_factor).eval phases
          let max_shift := reach / squeeze_factor  -- the same reach as in claim 1
          let target_stays_in_band :=
            ∀ input, target input ∈ GET_DOMINANT_BAND amplitude main
          target_stays_in_band → ∃ warp : WarpOver (Axis → ℝ),  -- each input goes to a nearby one where the surface is at the target's height
            let moves_each_input_a_little :=
              ∀ input, dist input (warp input) ≤ max_shift
            let hits_the_target :=
              ∀ input, surface (warp input) = target input
            moves_each_input_a_little ∧ hits_the_target

    -- The theorem: all four claims hold.
    claim_1_distance_is_squeezed ∧
    claim_2_distance_vanishes ∧
    claim_3_loss_is_flat ∧
    claim_4_warp_fits_any_target := by

  -- Bring the pieces and the four claims into scope.
  intro slope_limit claim_1_distance_is_squeezed
    claim_2_distance_vanishes claim_3_loss_is_flat
    claim_4_warp_fits_any_target

  -- Proof of claim 1: the upper bound is the covering bound, the lower bound is the slope sandwich.
  have proof_of_claim_1 : claim_1_distance_is_squeezed := by
    intro squeeze_factor squeeze_pos phases data_point
    unfold_named_pieces
    intro label_is_in_band
    refine ⟨?_, nearest_distance_is_at_most_reach
      (squeezed_dominant_hyper_egg_carton_covers_its_band amplitude frequency
        frequency_pos main walk_axis reach_is_a_half_wave squeeze_pos phases)
      data_point label_is_in_band⟩
    rw [div_le_iff₀' (by positivity)]
    have sandwich := hyper_egg_carton_pays_the_slope_tax amplitude
      (fun term axis => squeeze_factor * frequency term axis) phases data_point
    simp only at sandwich
    have slope_limit_squeezed :
        ((∑ term, ‖amplitude term‖₊
            * ∑ axis, ‖squeeze_factor * frequency term axis‖₊ : SlopeLimit) : ℝ)
          = squeeze_factor * slope_limit := by
      simp only [slope_limit, NNReal.coe_sum, NNReal.coe_mul, NNReal.coe_add,
        coe_nnnorm, Real.norm_eq_abs, abs_mul, abs_of_pos squeeze_pos,
        Finset.mul_sum]
      exact Finset.sum_congr rfl fun term _ => by ring
    rwa [slope_limit_squeezed] at sandwich

  -- Proof of claim 2: squeezed between zero and `reach / squeeze`, which goes to zero.
  have proof_of_claim_2 : claim_2_distance_vanishes :=
    squeeze_zero'
      (Eventually.of_forall fun _ =>
        expected_nearest_distance_is_at_least_zero _ data_distribution)
      ((eventually_gt_atTop 0).mono fun _ squeeze_pos =>
        expected_nearest_distance_is_at_most_reach _
          (squeezed_dominant_hyper_egg_carton_covers_its_band amplitude frequency
            frequency_pos main walk_axis reach_is_a_half_wave squeeze_pos)
          data_distribution labels_in_band)
      (tendsto_const_nhds.div_atTop tendsto_id)

  -- Proof of claim 3: a squeeze does not change any one-point distribution.
  have proof_of_claim_3 : claim_3_loss_is_flat := by
    intro squeeze_factor other_squeeze_factor
    refine equal_marginals_give_equal_expected_loss loss_is_measurable ?_
      data_distribution
    funext point
    show (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
        squeeze_factor).marginal point
      = (MAKE_SQUEEZED_HYPER_EGG_CARTON amplitude frequency
        other_squeeze_factor).marginal point
    rw [hyper_egg_carton_output_is_the_base_at_uniform_phases,
      hyper_egg_carton_output_is_the_base_at_uniform_phases]
    rfl

  -- Proof of claim 4: a surface that covers its band can be warped to fit.
  have proof_of_claim_4 : claim_4_warp_fits_any_target := by
    intro squeeze_factor squeeze_pos phases target
    unfold_named_pieces
    intro target_stays_in_band
    exact covering_model_fits_any_target_after_a_small_warp
      (squeezed_dominant_hyper_egg_carton_covers_its_band amplitude frequency
        frequency_pos main walk_axis reach_is_a_half_wave squeeze_pos phases)
      target target_stays_in_band

  -- All four together.
  exact ⟨proof_of_claim_1, proof_of_claim_2, proof_of_claim_3,
    proof_of_claim_4⟩

end SquigglyLine
