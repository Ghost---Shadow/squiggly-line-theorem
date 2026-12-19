/-
The squiggly line theorem, for sines.

One statement that collects what this project proves about the original
picture. Take the sine `amplitude * sin(frequency * x + phase)` with a random
phase, and data whose labels lie in the band the sine sweeps.

1. *Squigglier is closer, at a known rate.* At every data point and every
   phase the distance to the nearest point of the curve lies between
   `vertical_error / sqrt(1 + (amplitude * frequency)^2)` and
   `PI / frequency`.
2. *All the way.* The average nearest distance (not the vertical error) goes to zero as the
   frequency grows.
3. *The loss does not see it.* The average loss, for every regression loss,
   is the same at every frequency.
4. *A small shift cashes it in.* Any target with values in the band is fitted
   exactly after moving each input by at most `PI / frequency`.

So the nearness is real and usable, but it is not a lower loss at the start:
it is a short distance to move. The statement is about sines. For neural
networks the corresponding claim is still a conjecture: see
`book/what-is-not-here/wishlist/README.md`.

## How to read this file

The file is written as a short script. Read it top to bottom:

* three helper functions come first, each with its Python reading;
* the theorem's header says what is given (an amplitude, a loss, the data);
* each `let` names one piece;
* a comment at the end of a line says why that line is what it is. Lines
  that explain themselves have none;
* each claim is a named statement (`DISTANCE_IS_SQUEEZED`, `DISTANCE_VANISHES`, `LOSS_IS_FLAT`,
  `WARP_FITS_ANY_TARGET`) written out in full, and each has a lemma that proves it;
* the theorem says that all four claims hold. Its proof is the four lemmas side by side.

The names are explained where they are defined: `../two-distances/Defs.lean`,
`../../reading-the-proofs/reading-a-proof/Vocabulary.lean` and the end of `RandomPhase.lean`. Each of the four lemmas is a call to a lemma proved in `SineCloser.lean`.

## The same statement in Python

    # Given
    amplitude: float
    loss_fn: Callable[[float], float]         # e.g. lambda r: r ** 2
    data_distribution: Sampler[(x, y)]        # labels inside the band

    # Claim 1, for every frequency > 0, phase and data point
    curve = DRAW_SINE_CURVE(amplitude, frequency, phase)
    vertical_error = GET_VERTICAL_ERROR(curve, data_point)
    nearest_distance = GET_NEAREST_DISTANCE(curve, data_point)
    slope_bound = sqrt(1 + (amplitude * frequency) ** 2)
    lower_bound = vertical_error / slope_bound
    upper_bound = PI / frequency
    if IS_IN_SINE_BAND(amplitude, GET_LABEL(data_point)):
        assert lower_bound <= nearest_distance <= upper_bound

    # Claim 2, the nearest distance and not the vertical error
    assert GET_AVERAGE_DISTANCE(amplitude, data_distribution, frequency) \
        -> 0 as frequency -> infinity

    # Claim 3, for every two frequencies
    loss_here = GET_AVERAGE_LOSS(
        amplitude, loss_fn, data_distribution, frequency)
    loss_there = GET_AVERAGE_LOSS(
        amplitude, loss_fn, data_distribution, other_frequency)
    assert loss_here == loss_there

    # Claim 4, for every frequency > 0, phase and target in the band
    curve = DRAW_SINE_CURVE(amplitude, frequency, phase)
    max_shift = PI / frequency
    warp = ...  # exists
    assert all(abs(x - warp(x)) <= max_shift for x in all_reals)
    assert all(curve(warp(x)) == target(x) for x in all_reals)
-/
import «the-squiggly-line-theorem».«the-sine».SineCloser
import «reading-the-proofs».«reading-a-proof».Vocabulary

namespace SquigglyLine

open MeasureTheory Real

/-! ## Helper functions -/

/-- The curve drawn by one frequency and one phase.

    def DRAW_SINE_CURVE(amplitude, frequency, phase):
        return lambda x: amplitude * sin(frequency * x + phase)
-/
noncomputable abbrev DRAW_SINE_CURVE
    (amplitude frequency : ℝ)
    (phase : SinePhase amplitude frequency) : RealFunction :=
  (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase

/-- The nearest distance, averaged over the data and the random phase.

    def GET_AVERAGE_DISTANCE(amplitude, data_distribution, frequency):
        return mean(
            GET_NEAREST_DISTANCE(
                DRAW_SINE_CURVE(amplitude, frequency, phase), data_point)
            for data_point in data_distribution
            for phase in uniform(0, 2 * PI))
-/
noncomputable abbrev GET_AVERAGE_DISTANCE
    (amplitude : ℝ)
    (data_distribution : DataDistribution)
    (frequency : ℝ) : ℝ :=
  (MAKE_RANDOM_PHASE_SINE amplitude frequency).expected
    GET_NEAREST_DISTANCE data_distribution

/-- The loss, averaged over the data and the random phase.

    def GET_AVERAGE_LOSS(amplitude, loss_fn, data_distribution, frequency):
        return mean(
            GET_RESIDUAL_LOSS(loss_fn)(
                DRAW_SINE_CURVE(amplitude, frequency, phase), data_point)
            for data_point in data_distribution
            for phase in uniform(0, 2 * PI))
-/
noncomputable abbrev GET_AVERAGE_LOSS
    (amplitude : ℝ)
    (loss_fn : RealFunction)
    (data_distribution : DataDistribution)
    (frequency : ℝ) : ℝ :=
  (MAKE_RANDOM_PHASE_SINE amplitude frequency).expected
    (GET_RESIDUAL_LOSS loss_fn) data_distribution

/-! ## The four claims -/

/-- **Claim 1: the distance is squeezed between two bounds.** At every data
point whose label is in the band, the nearest distance of a sine is at least
the vertical error divided by the stretch of its steepest slope, and at most
half a wave. -/
abbrev DISTANCE_IS_SQUEEZED (amplitude : ℝ) : Prop :=
    HOLDS_FOR_EVERY_SINE amplitude fun frequency phase =>
      ∀ data_point : DataPoint ℝ,
        let curve            := DRAW_SINE_CURVE amplitude frequency phase
        let vertical_error   := GET_VERTICAL_ERROR curve data_point    -- orange line in the graph: what training sees
        let nearest_distance := GET_NEAREST_DISTANCE curve data_point  -- blue line in the graph: what the eye sees
        let slope_bound      := √(1 + (amplitude * frequency) ^ 2)     -- Pythagoras: 1 across, amplitude * frequency up (steepest slope)
        let lower_bound      := vertical_error / slope_bound           -- a curve no steeper than that cannot pass any closer
        let upper_bound      := PI / frequency                         -- half a wave: within it the sine passes every height
        let label_is_in_band :=
          IS_IN_SINE_BAND amplitude (GET_LABEL data_point)             -- a sine never leaves its band
        let is_above_lower_bound := lower_bound ≤ nearest_distance
        let is_below_upper_bound := nearest_distance ≤ upper_bound
        label_is_in_band →
          is_above_lower_bound ∧ is_below_upper_bound

/-- **Claim 2: the average nearest distance goes to zero.** Averaged over the
data and the random phase, the nearest distance, to the nearest point of the
curve in any direction and not the vertical error, goes to zero as the
frequency grows. -/
abbrev DISTANCE_VANISHES
    (amplitude : ℝ)
    (data_distribution : DataDistribution) : Prop :=
    GOES_TO_ZERO_AS_INPUT_GROWS fun frequency =>  -- it is at most PI / frequency, by claim 1
      GET_AVERAGE_DISTANCE amplitude data_distribution frequency

/-- **Claim 3: the average loss is the same at every frequency.** -/
abbrev LOSS_IS_FLAT
    (amplitude : ℝ)
    (loss_fn : RealFunction)
    (data_distribution : DataDistribution) : Prop :=
    ∀ frequency other_frequency : ℝ,
      let loss_here :=
        GET_AVERAGE_LOSS amplitude loss_fn data_distribution
          frequency
      let loss_there :=
        GET_AVERAGE_LOSS amplitude loss_fn data_distribution
          other_frequency
      loss_here = loss_there  -- a new frequency only shifts the phase, and a random phase stays random

/-- **Claim 4: a small shift of the input fits any target in the band.** -/
abbrev WARP_FITS_ANY_TARGET (amplitude : ℝ) : Prop :=
    HOLDS_FOR_EVERY_SINE amplitude fun frequency phase =>
      ∀ target : RealFunction,
        let curve     := DRAW_SINE_CURVE amplitude frequency phase
        let max_shift := PI / frequency  -- the same half wave as in claim 1
        let target_stays_in_band :=
          ∀ input, IS_IN_SINE_BAND amplitude (target input)
        target_stays_in_band → ∃ warp : Warp,  -- each input goes to a nearby one where the sine is at the target's height
          let moves_each_input_a_little :=
            ∀ input, dist input (warp input) ≤ max_shift
          let hits_the_target :=
            ∀ input, curve (warp input) = target input
          moves_each_input_a_little ∧ hits_the_target

/-! ## One lemma for each claim -/

/-- **Lemma for claim 1.** A sine is never closer to a data point than its
slope allows, and never further than half a wave. -/
theorem the_distance_of_a_sine_is_squeezed_between_two_bounds
    (amplitude : ℝ) :
    DISTANCE_IS_SQUEEZED amplitude := by
  intro frequency frequency_pos phase data_point
  exact nearest_distance_of_sine_is_between_two_bounds amplitude frequency_pos phase
    data_point

/-- **Lemma for claim 2.** The average nearest distance is at most half a wave, and
half a wave goes to zero. -/
theorem the_average_distance_of_a_sine_goes_to_zero
    (amplitude : ℝ)
    {data_distribution : DataDistribution}
    [IsProbabilityMeasure data_distribution]   -- the probabilities add up to 1
    (labels_in_band :
      ARE_LABELS_ALMOST_SURELY_IN_BAND amplitude data_distribution) :
    DISTANCE_VANISHES amplitude data_distribution :=
  expected_nearest_distance_of_sine_goes_to_zero amplitude labels_in_band

/-- **Lemma for claim 3.** A new frequency only shifts a random phase, so the
output at any input has the same distribution at every frequency, and so has
the loss. -/
theorem the_average_loss_of_a_sine_does_not_change_with_frequency
    (amplitude : ℝ)
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)  -- so its average exists; every loss in common use passes
    (data_distribution : DataDistribution) :
    LOSS_IS_FLAT amplitude loss_fn data_distribution :=
  fun frequency other_frequency =>
    equal_marginals_give_equal_expected_loss loss_is_measurable
      (frequency_does_not_change_the_marginals_of_a_random_phase_sine amplitude frequency other_frequency)
      data_distribution

/-- **Lemma for claim 4.** A sine that covers its band within half a wave can
be warped by at most half a wave to equal any target in the band. -/
theorem a_small_warp_fits_any_target_in_the_band
    (amplitude : ℝ) :
    WARP_FITS_ANY_TARGET amplitude := by
  intro frequency frequency_pos phase target
  exact sine_fits_any_target_in_its_band_after_a_small_warp amplitude frequency_pos phase target

/-! ## The theorem -/

/-- **The squiggly line theorem (for sines).** A squigglier curve is closer
to the data, at rate `1 / frequency` and all the way to zero. No regression
loss sees this at the start, and a shift of the input no larger than that
distance turns it into an exact fit. -/
theorem squiggly_line_theorem
    -- Given: the height of the sine.
    (amplitude : ℝ)
    -- Given: a loss on the residual, such as `r ^ 2` or `|r|`.
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)  -- so its average exists; every loss in common use passes
    -- Given: the data, as a distribution over `(x, y)` pairs.
    {data_distribution : DataDistribution}
    [IsProbabilityMeasure data_distribution]   -- the probabilities add up to 1
    -- Given: the labels lie in the band the sine sweeps.
    (labels_in_band :
      ARE_LABELS_ALMOST_SURELY_IN_BAND amplitude data_distribution) :

    -- The theorem: all four claims hold.
    DISTANCE_IS_SQUEEZED amplitude ∧
    DISTANCE_VANISHES amplitude data_distribution ∧
    LOSS_IS_FLAT amplitude loss_fn data_distribution ∧
    WARP_FITS_ANY_TARGET amplitude :=
  -- The four lemmas side by side.
  ⟨the_distance_of_a_sine_is_squeezed_between_two_bounds amplitude,
    the_average_distance_of_a_sine_goes_to_zero amplitude labels_in_band,
    the_average_loss_of_a_sine_does_not_change_with_frequency amplitude loss_is_measurable
      data_distribution,
    a_small_warp_fits_any_target_in_the_band amplitude⟩

end SquigglyLine
