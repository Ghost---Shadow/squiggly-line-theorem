/-
The squiggly line theorem, for an egg carton with one dominant term.

The same four claims as `../../the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`, for the surface of
`EggCarton.lean`. Take an egg carton, with amplitudes and frequencies chosen
and phases drawn, and squeeze it by a factor: every frequency is multiplied
by the factor. Pick one term, the `main` term, whose amplitude is larger than
the sum of the sizes of all the others; the labels of the data lie in the
band `[-(main - others), main - others]`.

1. *Squeezing is closer, at a known rate.* At every data point and every draw
   the distance to the nearest point of the surface lies between
   `vertical_error / sqrt(1 + (squeeze * slope_limit)^2)` and
   `half_wave / squeeze`, where `slope_limit` is the slope limit of the
   unsqueezed surface and `half_wave` is the larger of a half wave across and
   a half wave up of the main term.
2. *All the way.* The average distance goes to zero as the squeeze grows.
3. *The loss does not see it.* The average loss, for every regression loss, is
   the same at every squeeze.
4. *A small shift cashes it in.* Any target with values in the band is fitted
   exactly after moving each input by at most `half_wave / squeeze`.

Without a dominant term there is no band that holds for every draw (two equal
terms of opposite sign cancel), and the theorem does not apply.

The proof is four calls, one per claim, to lemmas of `EggCarton.lean`,
`../../the-squiggly-line-theorem/nearness/Oscillation.lean` and `../../the-squiggly-line-theorem/the-blind-loss/Marginal.lean`. The plain English is in
`book/connection-to-egg-cartons/the-egg-carton/README.md`.

| Name                          | Meaning                                    |
|-------------------------------|--------------------------------------------|
| `MAKE_SQUEEZED_EGG_CARTON`    | the egg carton with every frequency scaled |
| `GET_DOMINANT_BAND`           | the band `[-(main - others), main - others]` |
| `GET_HALF_WAVE`               | the half-wave reach of the main term       |
-/
import «connection-to-egg-cartons».«the-egg-carton».EggCarton
import «the-squiggly-line-theorem».«any-function».Instances
import «the-squiggly-line-theorem».«the-blind-loss».Marginal
import «reading-the-proofs».«reading-a-proof».Vocabulary

namespace SquigglyLine

open MeasureTheory Filter Topology Real

variable {Term : Type} [Fintype Term] [DecidableEq Term]

/-- The egg carton with every frequency multiplied by the squeeze factor.
Python: `egg_carton(amplitude, squeeze * frequency_x, squeeze * frequency_y)`. -/
noncomputable abbrev MAKE_SQUEEZED_EGG_CARTON
    (amplitude frequency_x frequency_y : Model Term)
    (squeeze_factor : ℝ) : RandomFunction SurfaceInput :=
  MAKE_RANDOM_EGG_CARTON amplitude
    (fun term => squeeze_factor * frequency_x term)
    (fun term => squeeze_factor * frequency_y term)

/-- The values a dominant term sweeps, whatever the other terms do: from
`-(main - others)` to `main - others`.
Python: `[-(abs(a[main]) - others), abs(a[main]) - others]`. -/
abbrev GET_DOMINANT_BAND (amplitude : Model Term) (main : Term) : Set ℝ :=
  Set.Icc
    (-(|amplitude main| - ∑ term ∈ Finset.univ.erase main, |amplitude term|))
    (|amplitude main| - ∑ term ∈ Finset.univ.erase main, |amplitude term|)

/-- Half a wave across or up of the main term, whichever is longer.
Python: `max(PI / frequency_x[main], PI / frequency_y[main])`. -/
noncomputable abbrev GET_HALF_WAVE
    (frequency_x frequency_y : Model Term) (main : Term) : ℝ :=
  max (PI / frequency_x main) (PI / frequency_y main)

/-- Every draw of the squeezed egg carton covers the dominant band within the
half wave divided by the squeeze. -/
theorem squeezed_dominant_egg_carton_covers_its_band
    (amplitude frequency_x frequency_y : Model Term)
    (frequency_x_pos : ∀ term, 0 < frequency_x term)
    (frequency_y_pos : ∀ term, 0 < frequency_y term)
    (main : Term)
    {squeeze_factor : ℝ} (squeeze_pos : 0 < squeeze_factor)
    (phases : EggCartonPhases Term) :
    COVERS_WITHIN
      ((MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
        squeeze_factor).eval phases)
      (GET_HALF_WAVE frequency_x frequency_y main / squeeze_factor)
      (GET_DOMINANT_BAND amplitude main) :=
  squeezed_egg_carton_covers_its_band_within_a_shorter_reach amplitude
    frequency_x frequency_y phases
    (dominant_term_egg_carton_covers_its_band_within_half_a_wave amplitude
      frequency_x frequency_y frequency_x_pos frequency_y_pos phases main)
    squeeze_pos

/-- **The squiggly line theorem (for an egg carton with one dominant term).**
A squeezed surface is closer to the data, at rate `1 / squeeze` and all the
way to zero. No regression loss sees this at the start, and a shift of the
input no larger than that distance turns it into an exact fit. -/
theorem squiggly_line_theorem_for_the_egg_carton
    -- Given: the heights, and the two frequencies of every term, all positive.
    (amplitude frequency_x frequency_y : Model Term)
    (frequency_x_pos : ∀ term, 0 < frequency_x term)
    (frequency_y_pos : ∀ term, 0 < frequency_y term)
    -- Given: the term that is larger than all the others together.
    (main : Term)
    -- Given: a loss on the residual, such as `r ^ 2` or `|r|`.
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)  -- so its average exists; every loss in common use passes
    -- Given: the data, as a distribution over `((x, y), label)` pairs.
    {data_distribution : DataDistributionOver SurfaceInput}
    [IsProbabilityMeasure data_distribution]   -- the probabilities add up to 1
    -- Given: the labels lie in the band the dominant term guarantees.
    (labels_in_band :
      ∀ᵐ data_point ∂data_distribution,
        GET_LABEL data_point ∈ GET_DOMINANT_BAND amplitude main) :

    let slope_limit := ∑ term,
      |amplitude term| * (|frequency_x term| + |frequency_y term|)  -- of the unsqueezed surface
    let half_wave := GET_HALF_WAVE frequency_x frequency_y main

    -- Claim 1: the distance is squeezed between two bounds.
    let claim_1_distance_is_squeezed : Prop :=
      ∀ squeeze_factor : ℝ, 0 < squeeze_factor →
        ∀ phases : EggCartonPhases Term,
        ∀ data_point : DataPoint SurfaceInput,
          let surface :=
            (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
              squeeze_factor).eval phases
          let vertical_error   := GET_VERTICAL_ERROR surface data_point
          let nearest_distance := GET_NEAREST_DISTANCE surface data_point
          let slope_bound      := √(1 + (squeeze_factor * slope_limit) ^ 2)  -- Pythagoras: 1 across, the squeezed slope limit up
          let lower_bound      := vertical_error / slope_bound               -- a surface no steeper than that cannot pass any closer
          let upper_bound      := half_wave / squeeze_factor                 -- within it the surface passes every height of the band
          let label_is_in_band :=
            GET_LABEL data_point ∈ GET_DOMINANT_BAND amplitude main
          let is_above_lower_bound := lower_bound ≤ nearest_distance
          let is_below_upper_bound := nearest_distance ≤ upper_bound
          label_is_in_band →
            is_above_lower_bound ∧ is_below_upper_bound

    -- Claim 2: the average distance goes to zero.
    let claim_2_distance_vanishes : Prop :=
      GOES_TO_ZERO_AS_INPUT_GROWS fun squeeze_factor =>  -- it is at most half_wave / squeeze, by claim 1
        (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
          squeeze_factor).expected GET_NEAREST_DISTANCE data_distribution

    -- Claim 3: the average loss is the same at every squeeze.
    let claim_3_loss_is_flat : Prop :=
      ∀ squeeze_factor other_squeeze_factor : ℝ,
        let loss_here :=
          (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
            squeeze_factor).expected (GET_RESIDUAL_LOSS loss_fn)
            data_distribution
        let loss_there :=
          (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
            other_squeeze_factor).expected (GET_RESIDUAL_LOSS loss_fn)
            data_distribution
        loss_here = loss_there  -- a squeeze only shifts the phases, and random phases stay random

    -- Claim 4: a small shift of the input fits any target in the band.
    let claim_4_warp_fits_any_target : Prop :=
      ∀ squeeze_factor : ℝ, 0 < squeeze_factor →
        ∀ phases : EggCartonPhases Term,
        ∀ target : Model SurfaceInput,
          let surface :=
            (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
              squeeze_factor).eval phases
          let max_shift := half_wave / squeeze_factor  -- the same reach as in claim 1
          let target_stays_in_band :=
            ∀ input, target input ∈ GET_DOMINANT_BAND amplitude main
          target_stays_in_band → ∃ warp : WarpOver SurfaceInput,  -- each input goes to a nearby one where the surface is at the target's height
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
  intro slope_limit half_wave claim_1_distance_is_squeezed
    claim_2_distance_vanishes claim_3_loss_is_flat
    claim_4_warp_fits_any_target

  -- Proof of claim 1: the upper bound is the covering bound, the lower bound is the slope sandwich.
  have proof_of_claim_1 : claim_1_distance_is_squeezed := by
    intro squeeze_factor squeeze_pos phases data_point
    unfold_named_pieces
    intro label_is_in_band
    refine ⟨?_, nearest_distance_is_at_most_reach
      (squeezed_dominant_egg_carton_covers_its_band amplitude frequency_x
        frequency_y frequency_x_pos frequency_y_pos main squeeze_pos phases)
      data_point label_is_in_band⟩
    rw [div_le_iff₀' (by positivity)]
    have sandwich := egg_carton_pays_the_slope_tax amplitude
      (fun term => squeeze_factor * frequency_x term)
      (fun term => squeeze_factor * frequency_y term) phases data_point
    simp only at sandwich
    have slope_limit_squeezed :
        ((∑ term, ‖amplitude term‖₊ * (‖squeeze_factor * frequency_x term‖₊
            + ‖squeeze_factor * frequency_y term‖₊) : SlopeLimit) : ℝ)
          = squeeze_factor * slope_limit := by
      simp only [slope_limit, NNReal.coe_sum, NNReal.coe_mul, NNReal.coe_add,
        coe_nnnorm, Real.norm_eq_abs, abs_mul, abs_of_pos squeeze_pos,
        Finset.mul_sum]
      exact Finset.sum_congr rfl fun term _ => by ring
    rwa [slope_limit_squeezed] at sandwich

  -- Proof of claim 2: squeezed between zero and `half_wave / squeeze`, which goes to zero.
  have proof_of_claim_2 : claim_2_distance_vanishes :=
    squeeze_zero'
      (Eventually.of_forall fun _ =>
        expected_nearest_distance_is_at_least_zero _ data_distribution)
      ((eventually_gt_atTop 0).mono fun _ squeeze_pos =>
        expected_nearest_distance_is_at_most_reach _
          (squeezed_dominant_egg_carton_covers_its_band amplitude frequency_x
            frequency_y frequency_x_pos frequency_y_pos main squeeze_pos)
          data_distribution labels_in_band)
      (tendsto_const_nhds.div_atTop tendsto_id)

  -- Proof of claim 3: a squeeze does not change any one-point distribution.
  have proof_of_claim_3 : claim_3_loss_is_flat := by
    intro squeeze_factor other_squeeze_factor
    refine equal_marginals_give_equal_expected_loss loss_is_measurable ?_
      data_distribution
    funext point
    show (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
        squeeze_factor).marginal point
      = (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
        other_squeeze_factor).marginal point
    rw [egg_carton_output_is_the_base_at_uniform_phases,
      egg_carton_output_is_the_base_at_uniform_phases]
    rfl

  -- Proof of claim 4: a surface that covers its band can be warped to fit.
  have proof_of_claim_4 : claim_4_warp_fits_any_target := by
    intro squeeze_factor squeeze_pos phases target
    unfold_named_pieces
    intro target_stays_in_band
    exact covering_model_fits_any_target_after_a_small_warp
      (squeezed_dominant_egg_carton_covers_its_band amplitude frequency_x
        frequency_y frequency_x_pos frequency_y_pos main squeeze_pos phases)
      target target_stays_in_band

  -- All four together.
  exact ⟨proof_of_claim_1, proof_of_claim_2, proof_of_claim_3,
    proof_of_claim_4⟩

/-! ## The egg carton is an instance of the theorem for any function -/

/-- **The egg carton meets the three conditions of the theorem for any
function.** Every draw covers the dominant band within half a wave of the
main term, no draw is steeper than the sum of `|amplitude| * (both
frequencies)`, and the output has the same distribution at every input. So
`a_model_that_meets_the_conditions_obeys_the_four_claims` gives the four
claims for the egg carton squeezed by any factor, with nothing proved again. -/
theorem the_egg_carton_meets_the_conditions_of_the_theorem
    -- Given: the heights, and the two frequencies of every term, all positive.
    (amplitude frequency_x frequency_y : Model Term)
    (frequency_x_pos : ∀ term, 0 < frequency_x term)
    (frequency_y_pos : ∀ term, 0 < frequency_y term)
    -- Given: the term that is larger than all the others together.
    (main : Term) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let half_wave := GET_HALF_WAVE frequency_x frequency_y main  -- of the main term: PI / its smaller frequency
    let slope_limit : SlopeLimit :=  -- a term climbs at most amplitude * (both frequencies)
      ∑ term, ‖amplitude term‖₊ * (‖frequency_x term‖₊ + ‖frequency_y term‖₊)
    let dominant_band := GET_DOMINANT_BAND amplitude main
    MEETS_THE_CONDITIONS_OF_THE_THEOREM egg_carton half_wave slope_limit
      dominant_band := by
  unfold_named_pieces
  -- One earlier theorem for each of the three conditions.
  exact {
    -- The main term alone reaches every label of the band.
    every_draw_covers := fun phases =>
      dominant_term_egg_carton_covers_its_band_within_half_a_wave amplitude
        frequency_x frequency_y frequency_x_pos frequency_y_pos phases main
    -- A sum of waves is no steeper than the sum of their slopes.
    every_slope_is_bounded := fun phases =>
      every_egg_carton_has_bounded_slope amplitude frequency_x frequency_y
        phases
    -- A uniform phase stays uniform wherever the surface is read.
    marginals_are_homogeneous :=
      egg_carton_has_the_same_output_distribution_at_every_input amplitude
        frequency_x frequency_y }

omit [DecidableEq Term] in
/-- The squeeze of the theorem for any function is the squeeze of this file:
squeezing the inputs of an egg carton is multiplying its frequencies. So the
two theorems speak of the same surfaces. -/
theorem squeezed_egg_carton_is_the_egg_carton_with_scaled_frequencies
    (amplitude frequency_x frequency_y : Model Term)
    (squeeze_factor : ℝ)
    (phases : EggCartonPhases Term) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let squeezed_by_the_general_theorem :=
      (egg_carton.compress squeeze_factor).eval phases
    let squeezed_by_this_file :=
      (MAKE_SQUEEZED_EGG_CARTON amplitude frequency_x frequency_y
        squeeze_factor).eval phases
    squeezed_by_the_general_theorem = squeezed_by_this_file :=
  squeezing_an_egg_carton_scales_its_frequencies amplitude frequency_x
    frequency_y squeeze_factor phases

end SquigglyLine
