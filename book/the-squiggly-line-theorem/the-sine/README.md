# The theorem for sines

**In the repository:**
[`SquigglyLineTheorem.lean`](SquigglyLineTheorem.lean),
[`RandomPhase.lean`](RandomPhase.lean),
[`SineCloser.lean`](SineCloser.lean),
[`Verdict.lean`](Verdict.lean),
[`SineInstance.lean`](SineInstance.lean),
[`CostOfCloseness.lean`](CostOfCloseness.lean).
**You need:** nothing. The details are in the chapters after this one, and you can skip them. The words
nearest distance, slope and residual (the vertical error with its sign) are drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** This is the main result of the book, for the simplest curves there are. Turn the squiggliness of a sine up and the curve gets closer to its data, steeper by the same factor, and no better in loss at the start. That settles two of the three claims of the squiggly line conjecture, and it shows why the third one fails.
>
> **Where it fits.** The first chapter, and the only one you must read. Everything else in this part is a detail of this page: the chapter [A model that learns](../a-model-that-learns/README.md) trains a model with parameters and checks the four claims for it, the chapter [Two distances](../two-distances/README.md) draws the two distances and states the conjecture, the chapter [Slope](../slope/README.md) proves the slope bound, the chapter [Nearness](../nearness/README.md) the reach, the chapter [What the loss cannot see](../the-blind-loss/README.md) the blind loss, and the chapter [The theorem for any function](../any-function/README.md) shows that sines are not special. Take our word for the claims, and follow a link when you want to see why.

## The statement

Take one family of curves:

```
curve(input) = amplitude × sin(frequency × input + phase)
```

The `frequency` is the squiggliness dial. The `phase` is drawn at random,
which makes the curve a random model. The data's labels lie in the band
the sine sweeps, from `−amplitude` to `amplitude`.

A data point can be close to a curve in two ways. The **vertical error** is
the distance straight up or down to the curve, and it is what the loss
measures. The **nearest distance** is the distance to the nearest point of
the curve in any direction, and it is what the eye sees
(the chapter [Two distances](../two-distances/README.md) draws both).

The theorem is one statement with four claims. Turn the dial up and all four
are true. The chapter that proves each one is in brackets, and none of them
is needed to follow this page.

1. **The distance is squeezed between two bounds.** A sine passes every
   height of its band within half a wave, so the nearest distance is at
   most `PI / frequency` (the chapter [Nearness](../nearness/README.md)). The
   steepest slope of this sine is `amplitude × frequency`, so the nearest
   distance is at least `vertical_error / √(1 + (amplitude × frequency)²)`
   (the chapter [Slope](../slope/README.md)).
2. **The average nearest distance goes to zero.** The nearest distance is the one to the nearest point of the curve, in any direction, not the vertical error. Averaged over the data and the random phase it is at most `PI / frequency`.
3. **The average loss is the same at every frequency.** A random phase
   makes the output at any one input have the same distribution, whatever
   the frequency (the chapter [What the loss cannot see](../the-blind-loss/README.md)).
4. **A small shift fits any target.** Moving each input by at most
   `PI / frequency` makes the sine equal any target in the band
   (the chapter [Nearness](../nearness/README.md)).

That is the squiggly line theorem for sines. Closer, steeper, no better
at the start, and the closeness is a distance to move. It asks nothing of
training.

These four are the claims of the theorem, not the three claims of the
conjecture in the chapter [Two distances](../two-distances/README.md)
(Geometry, Parameters, Learning). The table says which is which.

| Claim of the theorem | Claim of the conjecture |
|---|---|
| 1, the distance is squeezed | Geometry |
| 2, the nearest distance vanishes | Geometry |
| 3, the loss is flat | Learning: this is why it fails |
| 4, a small shift fits any target | none: it is what the nearness does buy, the chapter [Nearness](../nearness/README.md) |

**A note on claim 3.** It is stated for losses that read one input at a time (squared error, absolute
error, any sum of one term per point). A loss that couples the points, the travel loss, is not covered by it;
see [A loss that can see the squiggle](../the-blind-loss/README.md#a-loss-that-can-see-the-squiggle) in the
chapter [What the loss cannot see](../the-blind-loss/README.md). There, too, a squigglier start did not have a
smaller loss (**measured**). What stands in the way of a proof for such losses: the random phase fixes the
distribution of the output at one input, and the joint distribution of the outputs at two inputs still changes
with the frequency, because their phases differ by frequency times the gap. So the step behind claim 3 is not
true of a loss that reads two inputs, and each such loss needs an argument of its own (**argued**).

### Questions the theorem does not ask

The theorem trains nothing: its model is one sine with a random phase and a frequency dial. So a question about
training cannot be asked of it. In the tables below such a cell is ⬜ **n/a**, and the question is asked of the
trained sine model instead:

- **Learns faster**: on [A model that learns](../a-model-that-learns/README.md#does-it-learn-faster), where it is
  **measured**.
- **Double descent**: **open** on
  [A model that learns](../a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent). The chapter
  [Double descent](../../connection-to-double-descent/double-descent/README.md) measures it for a sum of waves fitted
  by least squares. What stands in the way for the trained sine model: its notebook reports the loss on the
  training points only, so there is no test error yet, and because its phases train it is not linear in its
  weights, so the theorems for a fixed set of features do not apply (**argued**).
- **Spectral bias**: **open** on
  [A model that learns](../a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent).
  [Spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) proves that strong directions
  come first for a fixed kernel. What stands in the way: training the phases moves the kernel, so that theorem
  does not cover the model, and which frequencies it fits first has not been measured.

Robustness is **proved** as a slope limit: a small change of the input moves the output of the sine by at most
`amplitude × frequency` times the change (`a_sum_of_waves_moves_at_most_amplitude_times_frequency_per_unit`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). The limit grows with the frequency, and claim 1
says that a sine nearer to a label is steeper.

The Parameters claim is not in this theorem. Here the frequency is a dial,
not a count of parameters: the theorem says what turning the dial does, and the pages after this one say what
turns it.

- **More parameters, the same dial?** The chapter [A model that learns](../a-model-that-learns/README.md) takes a model whose
  parameters are amplitudes and phases, with the frequencies fixed, and checks all four claims as the number
  of parameters grows. Claim 3 holds for it: the loss at the start does not change with the number of
  parameters, as long as the output weights are scaled the standard way
  (the chapter [What the loss cannot see](../the-blind-loss/README.md) proves it for squared error and one hidden layer).
- **Depth.** The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) shows that in ReLU networks it
  is depth, not width, that turns the dial.
- **Parameters against test error.** The calculation that plots the number of parameters against the test
  error is [double descent](../../connection-to-double-descent/double-descent/README.md) (the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md)), and
  the chapter [Travel](../../why-networks-obey-it/travel/README.md) says how far the weights must travel to a fit.
  Both come later, in the parts that are about networks.

Each claim is a named statement in
[`SquigglyLineTheorem.lean`](SquigglyLineTheorem.lean), written out in full, with a lemma that proves it,
and the theorem is the four lemmas side by side. Here they are, each with a
diagram of what it says.

### Claim 1: the distance is squeezed between two bounds

<div id="squeeze-widget"><p><em>On the website this is an interactive figure: drag the point, turn the amplitude and the frequency.
The diagram below is the same picture drawn once.</em></p></div>
<script src="squeeze-widget.js"></script>

![Left: a sine, a black data point, an orange line straight down to the curve (the vertical error), a blue line to the nearest point of the curve (the nearest distance), and a green window of half a wave, PI over frequency, on each side of the point. Right: a number line with the nearest distance as a blue dot between a green lower bound, the vertical error divided by the stretch, and a green upper bound, PI over frequency.](claim-1-squeeze.png)

*Diagram of claim 1, drawn by `sine_theorem.ipynb`, with amplitude 1, frequency 3 and one data point chosen to be readable.
Left: the window of half a wave on each side of the point holds every height of the band, so the nearest point is inside it. Right:
the slope sets the lower bound, and the window sets the upper bound.*

```lean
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

theorem the_distance_of_a_sine_is_squeezed_between_two_bounds
    (amplitude : ℝ) :
    DISTANCE_IS_SQUEEZED amplitude := by
  intro frequency frequency_pos phase data_point
  exact nearest_distance_of_sine_is_between_two_bounds amplitude frequency_pos phase
    data_point
```

`HOLDS_FOR_EVERY_SINE amplitude fun frequency phase => ...` reads "for
every frequency above zero and every phase, the following holds".

### Claim 2: the average nearest distance goes to zero

![Left: four sines of frequency 1, 2, 4 and 8 on the same stretch of input, each with a green bar of length PI over its frequency; the bars shorten. Right: the curve PI over frequency against frequency, falling to zero, with the region below it shaded.](claim-2-vanishes.png)

*Diagram of claim 2, drawn by `sine_theorem.ipynb`. The distance is the nearest distance, not the vertical error, which stays where it is (claim 3 is about the loss that reads it). It is the upper bound of claim 1 alone, so the average nearest distance, which is at most that
bound and at least zero, goes to zero with it.*

```lean
abbrev DISTANCE_VANISHES
    (amplitude : ℝ)
    (data_distribution : DataDistribution) : Prop :=
    GOES_TO_ZERO_AS_INPUT_GROWS fun frequency =>  -- it is at most PI / frequency, by claim 1
      GET_AVERAGE_DISTANCE amplitude data_distribution frequency

theorem the_average_distance_of_a_sine_goes_to_zero
    (amplitude : ℝ)
    {data_distribution : DataDistribution}
    [IsProbabilityMeasure data_distribution]   -- the probabilities add up to 1
    (labels_in_band :
      ARE_LABELS_ALMOST_SURELY_IN_BAND amplitude data_distribution) :
    DISTANCE_VANISHES amplitude data_distribution :=
  expected_nearest_distance_of_sine_goes_to_zero amplitude labels_in_band
```

### Claim 3: the average loss is the same at every frequency

This is the claim that decides the conjecture: whatever the frequency, the loss at the start is the same, so a
squigglier curve has no head start in the loss.

The step is this. The output at an input is
`amplitude × sin(frequency × input + phase)`. The phase is uniform round
the circle. Adding `frequency × input` to a uniform angle gives a uniform
angle. So the output has the same distribution at every input and at
every frequency.

![Diagram of claim 3, a schematic. Left: a ring of evenly spaced phases round a circle, one marked, with its height as the output. Middle: the same ring after every phase is turned by frequency times input, 4 times 0.5, which is 2; the ring is the same set of positions. Right: histograms of the output amplitude times sin(angle) before and after the turn, which coincide, with their mean square, amplitude squared over 2, equal to 0.5.](../two-distances/diagram-phase-circle.png)

*Diagram of the step, with amplitude 1, frequency 4 and input 0.5, drawn by
`book/the-squiggly-line-theorem/two-distances/diagrams.ipynb`; it is a schematic, and its 36 dots are evenly spaced phases that stand in for a
uniform draw. Look at the two circles: the shift turns every phase by the same
angle, so the ring of phases is the same ring. Look at the right panel: the two histograms of the
output lie on top of each other.*

```lean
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
```

### Claim 4: a small shift of the input fits any target in the band

![A sine, a grey dashed target, five black points on the target, and a blue arrow from each to the nearest input where the sine is at the same height; a green bar marks half a wave on each side of one point; no arrow is longer than half a wave.](claim-4-warp.png)

*Diagram of claim 4, drawn by `sine_theorem.ipynb`, with amplitude 1, frequency 3 and an arbitrary target. Each arrow is the shift of one
input; the sine at the end of the arrow has the target's height at the start of it. Every arrow is shorter than half a wave.*

```lean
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

theorem a_small_warp_fits_any_target_in_the_band
    (amplitude : ℝ) :
    WARP_FITS_ANY_TARGET amplitude := by
  intro frequency frequency_pos phase target
  exact sine_fits_any_target_in_its_band_after_a_small_warp amplitude frequency_pos phase target
```

### The theorem

The theorem says that the four claims hold, and its proof is the four lemmas side by side:

```lean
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
```

## What being closer costs

Turn claim 1 round. Instead of asking how near a curve of a given slope can come, ask what slope it takes
to come within a target distance of a data point.

**It takes a steep curve.** Whatever the curve, if it passes within `target_distance` of a data point whose
vertical error is larger than that, its slope limit is at least
`√((vertical_error / target_distance)² − 1)` (**proved**). The reason is the slope bound of claim 1, solved
for the slope.

```lean
/-- **To pass near, a curve has to be steep.** A model with a slope limit whose
nearest distance to a data point is at most `target_distance` has a slope limit
of at least `√((vertical_error / target_distance)² − 1)`. -/
theorem coming_within_a_target_distance_needs_a_slope_of_at_least_the_root_of_the_squared_error_ratio_minus_one
    {Inputs : Type*} [SeminormedAddCommGroup Inputs] {model : Model Inputs}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (data_point : DataPoint Inputs)
    {target_distance : ℝ}
    (target_pos : 0 < target_distance)
    (nearest_is_within_target :
      GET_NEAREST_DISTANCE model data_point ≤ target_distance) :
    let vertical_error := GET_VERTICAL_ERROR model data_point
    let error_in_targets := vertical_error / target_distance  -- how many targets tall the miss is
    √(error_in_targets ^ 2 - 1) ≤ (slope_limit : ℝ) := by
```

*Read aloud:* for a small target, the slope has to be about the number of targets that fit into the miss.

**For the sine that is also enough, up to a factor.** At the frequency `π / target_distance` half a wave is
the target distance, so every draw of the sine passes within it of every data point whose label is in the
band, with a slope of at most `|amplitude| × π / target_distance` (**proved**).

```lean
/-- **For the sine, a slope of `|amplitude| × π / target_distance` is enough.**
At the frequency `π / target_distance` every draw of the random-phase sine
passes within the target distance of every data point whose label is in its
band. -/
theorem a_sine_of_frequency_pi_over_the_target_distance_comes_within_it_at_a_slope_of_amplitude_times_pi_over_it
    (amplitude : ℝ)
    {target_distance : ℝ}
    (target_pos : 0 < target_distance)
    (phase : SinePhase amplitude (π / target_distance))
    (data_point : DataPoint ℝ)
    (label_in_band : IS_IN_SINE_BAND amplitude (GET_LABEL data_point)) :
    let frequency := π / target_distance  -- half a wave is then the target distance
    let sine := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let nearest_distance := GET_NEAREST_DISTANCE sine data_point
    let slope_limit : SlopeLimit := ‖amplitude‖₊ * ‖frequency‖₊
    nearest_distance ≤ target_distance ∧ LipschitzWith slope_limit sine := by
```

*Read aloud:* to halve the distance, double the slope.

An example by hand. A data point misses the curve by a height of 2 and the target distance is 0.1. Any
curve that comes that near has a slope of at least `√(20² − 1)`, about 19.97 output per unit of input. The
sine of amplitude 1 does it at the frequency `10π`, with a slope of about 31.4.

![Slope against target distance on log axes. The green line, pi over the target, is what is enough for the sine. The grey line, the slope needed by a vertical error of 2, runs parallel below it, and the dashed grey line for a vertical error of 0.5 lies lower and falls to zero at a target of 0.5. Blue dots, the largest slope asked for by 200 sampled data points, sit on the grey line for the error of 2.](cost-of-closeness.png)

*Graph of the two bounds, drawn by the section "What being closer costs" of
[`sine_theorem.ipynb`](sine_theorem.ipynb). The lines are the two formulas. A dot is the lower formula at the
largest vertical error among 200 sampled data points, so it cannot lie above the grey line for the error of 2.
**Measured**: at five targets, 200 data points each with its own random phase (one seed) all had a nearest
distance of at most 0.90 of the target.
Compare the slopes of the lines: both ends grow like one over the target.*

The two ends are not the same number. The lower one depends on how far the point is missed and is for one
point; the upper one is for every phase and every label in the band. Neither statement says which curve
does the second job with the least slope. Closeness bought this way does not lower the loss at the start,
which claim 3 keeps fixed.

## Why it is true

This section is for the reader who wants to drill down; skip it otherwise. The file's proof is four
short lemmas, one per claim, and each calls a lemma proved in the chapter named in the table. Each lemma
name links to its file.

| Claim | Lemma | From |
|---|---|---|
| 1, upper bound | [`sine_covers_its_band_within_half_a_wave`](SineCloser.lean): a sine reaches every height within half a wave; [`nearest_distance_is_at_most_reach`](../nearness/Oscillation.lean) turns that into a distance | the chapter [Nearness](../nearness/README.md) |
| 1, lower bound | [`sine_slope_is_at_most_amplitude_times_frequency`](SineCloser.lean): its slope is at most `amplitude × frequency`; [`vertical_error_is_at_most_stretch_times_nearest_distance`](../slope/Sandwich.lean) turns that into a distance | the chapter [Slope](../slope/README.md) |
| 2 | [`expected_nearest_distance_of_sine_goes_to_zero`](SineCloser.lean) | claim 1, averaged |
| 3 | [`frequency_does_not_change_the_marginals_of_a_random_phase_sine`](RandomPhase.lean): the marginal does not depend on the frequency; [`equal_marginals_give_equal_expected_loss`](../the-blind-loss/Marginal.lean) turns that into a loss | the chapter [What the loss cannot see](../the-blind-loss/README.md) |
| 4 | [`sine_fits_any_target_in_its_band_after_a_small_warp`](SineCloser.lean) | the chapter [Nearness](../nearness/README.md) |

Claim 3 is the only step that needs a sentence, and it is explained, with a diagram, under claim 3 above.

## The verdict on the conjecture

[`Verdict.lean`](Verdict.lean) writes the
"learning" claim of the chapter [Two distances](../two-distances/README.md) as a statement and proves it false for this
family (`learning_claim_fails_for_random_phase_sines`). `closer_but_no_better` in
[`SineCloser.lean`](SineCloser.lean) puts
the two halves side by side: the nearest distance goes to zero while
every regression loss stays exactly where it was, on average over the
random start. This holds for any loss that reads one input at a time. A
loss that reads two inputs at once, such as a smoothness penalty, is not
covered.

## What the experiment shows

Sines of one amplitude with a random phase. Only the frequency changes. Inputs and labels are uniform in
`[−1, 1]`, plain numbers with no physical unit. The `frequency` in the table and on the graphs counts
multiples of π: the curve is `amplitude × sin(frequency × π × input + phase)`. The nearest distance is a
length in the plane of input and output, and the vertical error is a height on the output axis, both
averaged over the data and the phase.

| frequency (multiples of π) | nearest distance | vertical error |
|---|---|---|
| 0.25 | 0.6129 | 0.6672 |
| 1 | 0.3095 | 0.6649 |
| 4 | 0.0928 | 0.6663 |
| 16 | 0.0338 | 0.6665 |
| 64 | 0.0207 | 0.6688 |

![Nearest distance and vertical error against frequency. The first falls thirty times. The second is flat.](readme_frequency.png)

The nearest distance falls thirty times. The vertical error does not
move. The theorem says this is no accident of the experiment.

![Fourteen data points on sines of frequency 1, 4 and 16 times pi. Blue lines run to the nearest point of the curve and orange lines straight up or down. The blue lines shrink as the frequency rises and the orange lines stay as long.](frequency-strip.png)

The average loss at the start is the third thing the theorem says. It is
`label² + amplitude² / 2` at every frequency, because a random phase gives
the output the same distribution everywhere.

![Left: nearest distance and vertical error against frequency. Right: the average loss at the start against frequency, a flat line.](closer-but-no-better.png)

Put the two ends side by side. Without the squiggle, at frequency 0.25
times pi, the nearest distance is 0.61. With it, at 64 times pi, it is
0.02. The vertical error and the average loss do not change.

![Bars for a smooth curve and a squiggly curve. The nearest distance falls from 0.613 to 0.022. The vertical error stays at 0.665 and 0.667, and the average squared loss at 0.665 and 0.666.](with-and-without-squiggle.png)

## Variants

The theorem above is for one family: a sine with a random phase and one input. The same three facts, closer,
steeper by the same factor and no better at the start, hold for other families, and each has a page that says
which of the four claims survive in its setting and which are open.

The sine itself is one instance of [the theorem for any function](../any-function/README.md), and Lean says so. It meets the
three conditions with reach half a wave, slope limit amplitude times frequency, and the band of the sine as the
range of the labels. Squeezing the sine multiplies its frequency
(`squeezing_a_random_phase_sine_multiplies_its_frequency`), so the squeeze factor of the general theorem is the
frequency of this one.

```lean
/-- **The sine with a random phase meets the three conditions of the theorem
for any function**, with reach half a wave, slope limit the amplitude times
the frequency, and the band of the sine as the range of the labels. -/
theorem the_random_phase_sine_meets_the_conditions_of_the_theorem
    (amplitude : ℝ)
    {frequency : ℝ}
    (frequency_pos : 0 < frequency) :
    let random_sine := MAKE_RANDOM_PHASE_SINE amplitude frequency
    let half_wave := π / frequency                                  -- a full wave is 2 * π / frequency wide
    let slope_limit : SlopeLimit := ‖amplitude‖₊ * ‖frequency‖₊     -- the steepest a sine of this size climbs
    let band := GET_SINE_BAND amplitude                             -- the labels the sine can take
    MEETS_THE_CONDITIONS_OF_THE_THEOREM random_sine half_wave slope_limit band := by
```

**Which pages test which model.** Yes or no for what the model of the page has. The last column, Lean instance, says whether a Lean theorem shows that the model meets the three conditions of [the theorem for any function](../any-function/README.md), or is a draw of a model that does.

<!-- variants:begin features -->
| Page | [Learnable](../a-model-that-learns/README.md) | [2 inputs](../../connection-to-egg-cartons/the-egg-carton/README.md) | [More than 2 inputs](../../connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [Multiple layers](../../connection-to-the-wind-tunnel/folds/README.md#depth-is-the-logarithm-of-frequency) | [Uses ReLU](../../connection-to-the-wind-tunnel/folds/README.md) | [Whole-number inputs](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | [Lean instance](../any-function/README.md) |
|---|---|---|---|---|---|---|---|
| [The theorem for sines](README.md) | [🟥 no](README.md#the-statement) | [🟥 no](README.md#the-statement) | [🟥 no](README.md#the-statement) | [🟥 no](README.md#the-statement) | [🟥 no](README.md#the-statement) | [🟥 no](README.md#the-statement) | [🟩 yes](README.md#the-statement) |
| [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) | [🟥 no](../../connection-to-surfaces-and-waves/the-wave-series/README.md#what-is-not-shown) | [🟥 no](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) |
| [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) | [🟥 no](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-idea) | [🟥 no](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) |
| [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md) | [🟥 no](../../connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](../../connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](../../connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](../../connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](../../connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](../../connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) |
| [A model that learns](../a-model-that-learns/README.md) | [🟩 yes](../a-model-that-learns/README.md#what-carries-over) | [🟥 no](../a-model-that-learns/README.md#what-carries-over) | [🟥 no](../a-model-that-learns/README.md#what-carries-over) | [🟥 no](../a-model-that-learns/README.md#what-carries-over) | [🟥 no](../a-model-that-learns/README.md#what-carries-over) | [🟥 no](../a-model-that-learns/README.md#what-carries-over) | [🟥 no](../a-model-that-learns/README.md#what-carries-over) |
| [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#inside-a-transformer) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) |
| [Travel](../../why-networks-obey-it/travel/README.md) | [🟩 yes](../../why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](../../why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](../../why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](../../why-networks-obey-it/travel/README.md#the-setting) | [🟥 no](../../why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](../../why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) |
| [The kernel](../../why-networks-obey-it/the-kernel/README.md) | [🟩 yes](../../why-networks-obey-it/the-kernel/README.md#the-statement) | [🟥 no](../../why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](../../why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](../../why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](../../why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](../../why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) |
| [Double descent](../../connection-to-double-descent/double-descent/README.md) | [🟩 yes](../../connection-to-double-descent/double-descent/README.md#2-setting-and-notation) | [🟥 no](../../connection-to-double-descent/double-descent/README.md#1-the-curve) | [🟥 no](../../connection-to-double-descent/double-descent/README.md#1-the-curve) | [🟥 no](../../connection-to-double-descent/double-descent/README.md#2-setting-and-notation) | [🟥 no](../../connection-to-double-descent/double-descent/README.md#1-the-curve) | [🟥 no](../../connection-to-double-descent/double-descent/README.md#1-the-curve) | [🟥 no](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) |
| [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) | [🟩 yes](../../connection-to-the-shape-of-a-network/the-lift/README.md#run-it-yourself) | [🟥 no](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) | [🟥 no](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) | [🟥 no](../../connection-to-the-shape-of-a-network/the-lift/README.md#what-is-not-shown) | [🟥 no](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) | [🟥 no](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) | [🟥 no](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) |
| [A trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md) | [🟩 yes](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) |
| [Waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md) | [🟩 yes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) |
| [Folds](../../connection-to-the-wind-tunnel/folds/README.md) | [🟥 no](../../connection-to-the-wind-tunnel/folds/README.md#the-idea) | [🟥 no](../../connection-to-the-wind-tunnel/folds/README.md#the-idea) | [🟥 no](../../connection-to-the-wind-tunnel/folds/README.md#the-idea) | [🟩 yes](../../connection-to-the-wind-tunnel/folds/README.md#depth-is-the-logarithm-of-frequency) | [🟩 yes](../../connection-to-the-wind-tunnel/folds/README.md#folding-is-squeezing) | [🟥 no](../../connection-to-the-wind-tunnel/folds/README.md#the-idea) | [🟩 yes](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) |
| [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) | [🟩 yes](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟩 yes](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) |
| [The hyper egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) |
| [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) | [🟥 no](../../fundamentals-depth-against-width/depth-against-width/README.md#what-is-not-shown) | [🟥 no](../../fundamentals-depth-against-width/depth-against-width/README.md#what-is-not-shown) | [🟥 no](../../fundamentals-depth-against-width/depth-against-width/README.md#what-is-not-shown) | [🟩 yes](../../fundamentals-depth-against-width/depth-against-width/README.md#2-an-example-you-can-do-by-hand) | [🟩 yes](../../fundamentals-depth-against-width/depth-against-width/README.md#4-depth-separation) | [🟥 no](../../fundamentals-depth-against-width/depth-against-width/README.md#4-depth-separation) | [🟥 no](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) |
| [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | [🟥 no](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#what-is-not-shown) | [🟩 yes](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟩 yes](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟥 no](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟥 no](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟥 no](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟥 no](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) |
| [Convolution](../../fundamentals-convolution/convolution/README.md) | [🟥 no](../../fundamentals-convolution/convolution/README.md#the-statement) | [🟥 no](../../fundamentals-convolution/convolution/README.md#what-is-not-shown) | [🟥 no](../../fundamentals-convolution/convolution/README.md#what-is-not-shown) | [🟩 yes](../../fundamentals-convolution/convolution/README.md#the-statement) | [🟥 no](../../fundamentals-convolution/convolution/README.md#the-statement) | [🟩 yes](../../fundamentals-convolution/convolution/README.md#the-statement) | [🟥 no](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) |
| [A stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md) | [🟩 yes](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟩 yes](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) |
| [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟥 no](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#9-what-was-measured) | [🟩 yes](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) |
| [Looped transformers](../../connection-to-transformers/looped-transformers/README.md) | [🟩 yes](../../connection-to-transformers/looped-transformers/README.md#8-measured) | [🟥 no](../../connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) | [🟥 no](../../connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) | [🟩 yes](../../connection-to-transformers/looped-transformers/README.md#theorem-1-a-loop-is-a-stack-with-tied-weights) | [🟩 yes](../../connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) | [🟥 no](../../connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) | [🟩 yes](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) |
| [Gated layers](../../connection-to-gated-layers/gated-layers/README.md) | [🟩 yes](../../connection-to-gated-layers/gated-layers/README.md#run-it-yourself) | [🟩 yes](../../connection-to-gated-layers/gated-layers/README.md#an-example-you-can-do-by-hand) | [🟩 yes](../../connection-to-gated-layers/gated-layers/README.md#the-statement) | [🟥 no](../../connection-to-gated-layers/gated-layers/README.md#what-is-not-shown) | [🟥 no](../../connection-to-gated-layers/gated-layers/README.md#the-statement) | [🟥 no](../../connection-to-gated-layers/gated-layers/README.md#the-statement) | [🟥 no](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) |
| [A deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) | [🟩 yes](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟥 no](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟥 no](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟩 yes](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟩 yes](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟥 no](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟥 no](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) |
| [A network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md) | [🟩 yes](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#2-training-by-one-solve-per-block) | [🟩 yes](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#2-training-by-one-solve-per-block) | [🟩 yes](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#2-training-by-one-solve-per-block) | [🟩 yes](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#2-training-by-one-solve-per-block) | [🟥 no](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#8-the-pieces-a-block-may-hold) | [🟥 no](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#2-training-by-one-solve-per-block) | [🟥 no](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) |
| [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) | [🟩 yes](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#run-it-yourself) | [🟥 no](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#what-is-not-shown) | [🟥 no](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#what-is-not-shown) | [🟩 yes](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-statement) | [🟩 yes](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#an-example-you-can-do-by-hand) | [🟩 yes](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#an-example-you-can-do-by-hand) | [🟥 no](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) |
| [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md) | [🟩 yes](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟩 yes](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟥 no](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟩 yes](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟥 no](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟩 yes](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟥 no](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) |
| [The theorem for any function](../any-function/README.md) | [🟩 yes](../any-function/README.md#2-setting-and-notation) | [🟩 yes](../any-function/README.md#2-setting-and-notation) | [🟩 yes](../any-function/README.md#2-setting-and-notation) | [🟩 yes](../any-function/README.md#2-setting-and-notation) | [🟩 yes](../any-function/README.md#2-setting-and-notation) | [🟥 no](../any-function/README.md#2-setting-and-notation) | [🟩 yes](../any-function/README.md#the-four-claims-on-this-page) |
| [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md) | [🟩 yes](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟥 no](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟥 no](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) |
| [A tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md) | [🟩 yes](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟥 no](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) |
<!-- variants:end -->

**What each page shows about the four claims.** The four claims of the theorem for sines are named for what they say: the distance is squeezed, the average
nearest distance vanishes, the loss is flat, and a small warp fits any target. Each cell is the strongest thing
the page does: ✅ **proved** in Lean to hold, ❌ **proved false** in Lean (the claim is proved not to hold), 🟨 **measured** by its notebook, 🟧 **argued** in words (or a theorem for a wider class
of models, applied in words), 🟦 **open**, 🟥 **refuted** (measured, and the prediction failed),
A cell with two marks, as "✅ proved, ❌ proved false", is about a page whose model has variants: the claim holds for one and fails for another, and
the page says which (on the page on smoothing it fails for a fixed amount of smoothing and holds when the amount is in proportion to the wavelength squared).
⬜ **n/a**: the question cannot be asked of the model of the page. The cell then names the row where it is asked;
where the book had no such model, a placeholder row was added on 22 Dec 2026, with every cell open. In the first table 🟩 is yes and 🟥 is no. The pages are sorted from the fewest yes to the most.
"Learns faster" asks whether a model that starts nearer trains in fewer steps.

<!-- variants:begin claims -->
| Page | [Squeezed](README.md#claim-1-the-distance-is-squeezed-between-two-bounds) | [Vanishes](README.md#claim-2-the-average-nearest-distance-goes-to-zero) | [Flat](README.md#claim-3-the-average-loss-is-the-same-at-every-frequency) | [Warp](README.md#claim-4-a-small-shift-of-the-input-fits-any-target-in-the-band) | [Learns faster](../a-model-that-learns/README.md#does-it-learn-faster) | [Double descent](../../connection-to-double-descent/double-descent/README.md) | [Robustness](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | [Spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) | [Benign overfitting](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | [Depth separation](../../fundamentals-depth-against-width/depth-against-width/README.md) | [Skip and norm](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | [Weight decay](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) | [Flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) | [Pruning](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) | [Forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | [Edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) | [Same kernel](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [The theorem for sines](README.md) | [✅ proved](README.md#claim-1-the-distance-is-squeezed-between-two-bounds) | [✅ proved](README.md#claim-2-the-average-nearest-distance-goes-to-zero) | [✅ proved](README.md#claim-3-the-average-loss-is-the-same-at-every-frequency) | [✅ proved](README.md#claim-4-a-small-shift-of-the-input-fits-any-target-in-the-band) | [⬜ n/a](README.md#questions-the-theorem-does-not-ask) | [⬜ n/a](README.md#questions-the-theorem-does-not-ask) | [✅ proved](README.md#questions-the-theorem-does-not-ask) | [⬜ n/a](README.md#questions-the-theorem-does-not-ask) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) | [⬜ n/a](README.md#habits-of-training) |
| [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) | [🟨 measured](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) |
| [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) | [✅ proved](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [❌ proved false](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) |
| [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md) | [✅ proved](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) |
| [A model that learns](../a-model-that-learns/README.md) | [✅ proved](../a-model-that-learns/README.md#claim-1-the-distance-is-squeezed) | [🟨 measured](../a-model-that-learns/README.md#claim-2-the-average-nearest-distance-goes-to-zero) | [✅ proved](../a-model-that-learns/README.md#claim-3-the-average-loss-at-the-start-is-flat) | [🟨 measured](../a-model-that-learns/README.md#claim-4-a-small-shift-fits-any-target) | [🟨 measured](../a-model-that-learns/README.md#does-it-learn-faster) | [🟦 open](../a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent) | [✅ proved](../a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent) | [🟦 open](../a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent) | [🟦 open](../a-model-that-learns/README.md#habits-of-training) | [⬜ n/a](../a-model-that-learns/README.md#habits-of-training) | [⬜ n/a](../a-model-that-learns/README.md#habits-of-training) | [✅ proved](../a-model-that-learns/README.md#habits-of-training) | [🟦 open](../a-model-that-learns/README.md#habits-of-training) | [✅ proved](../a-model-that-learns/README.md#habits-of-training) | [✅ proved](../a-model-that-learns/README.md#habits-of-training) | [🟦 open](../a-model-that-learns/README.md#habits-of-training) | [🟦 open](../a-model-that-learns/README.md#habits-of-training) |
| [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) |
| [Travel](../../why-networks-obey-it/travel/README.md) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟨 measured](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟨 measured](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) |
| [The kernel](../../why-networks-obey-it/the-kernel/README.md) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟧 argued](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟨 measured](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) |
| [Double descent](../../connection-to-double-descent/double-descent/README.md) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟧 argued](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) |
| [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) | [✅ proved, ❌ proved false](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟧 argued, ❌ proved false](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) |
| [A trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md) | [✅ proved](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) |
| [Waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#what-the-fit-finds) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) |
| [Folds](../../connection-to-the-wind-tunnel/folds/README.md) | [✅ proved](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) |
| [Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) |
| [The hyper egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) |
| [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) | [✅ proved](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) |
| [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | [✅ proved](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) |
| [Convolution](../../fundamentals-convolution/convolution/README.md) | [✅ proved](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [✅ proved](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](../../fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) |
| [A stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md) | [✅ proved](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) |
| [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [✅ proved, 🟥 refuted](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟥 refuted](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟧 argued](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) |
| [Looped transformers](../../connection-to-transformers/looped-transformers/README.md) | [✅ proved](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟥 refuted](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) |
| [Gated layers](../../connection-to-gated-layers/gated-layers/README.md) | [✅ proved](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟧 argued](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [⬜ n/a](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) |
| [A deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟨 measured](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟨 measured](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟧 argued](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟧 argued](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟧 argued](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟧 argued](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟧 argued](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟧 argued](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) |
| [A network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [✅ proved](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#1-the-certificate) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [✅ proved](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#7-the-gradient-through-the-stack) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) | [⬜ not stated](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md#what-the-promises-do-not-say) |
| [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) | [✅ proved](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) |
| [The position-score transformer](../../connection-to-transformers/position-score-transformer/README.md) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) |
| [The theorem for any function](../any-function/README.md) | [✅ proved](../any-function/README.md#the-four-claims-on-this-page) | [✅ proved](../any-function/README.md#the-four-claims-on-this-page) | [✅ proved](../any-function/README.md#the-four-claims-on-this-page) | [✅ proved](../any-function/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../any-function/README.md#the-four-claims-on-this-page) | [🟨 measured](../any-function/README.md#the-four-claims-on-this-page) | [✅ proved](../any-function/README.md#the-four-claims-on-this-page) | [✅ proved](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](../any-function/README.md#the-four-claims-on-this-page) |
| [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [🟨 measured, ❌ proved false](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [🟨 measured](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [❌ proved false](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved, 🟥 refuted](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) |
| [A tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) |
<!-- variants:end -->

The tables are made from `scripts/variants.tsv` by `scripts/make_variant_tables.py`, and CI checks them.

## Habits of training

The table "If you train models" in the [README](../../../README.md#if-you-train-models) lists habits of practitioners.
Each has a page of the book and is a column of the second table above: benign overfitting, depth separation, skip and
norm, weight decay, flat minima, pruning, forgetting, the edge of stability and same kernel.

For the theorem of this page all nine are ⬜ **n/a**. One sine with a random phase has nothing to train and one
layer: there is no fit to noisy labels, no weight to decay or to drop, no step size and no depth. The rows of the table
ask each habit of a model that has weights. Start with
[A model that learns](../a-model-that-learns/README.md#habits-of-training), where the weights are the amplitudes and
phases of sines, and [The kernel](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page), where
the model is linear in its weights and most of the habits are theorems. The two questions about depth are asked of
[a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), a placeholder row where they are open.

## Run it yourself

[`sine_theorem.ipynb`](sine_theorem.ipynb)
checks the four claims and reproduces the table above. The sine model that learns has its own notebook,
[`a_model_that_learns.ipynb`](../a-model-that-learns/a_model_that_learns.ipynb). Claim 1 held in all 12 settings of amplitude and
frequency, with 40 points each. Claim 3 held to `1e-15`. In claim 4 the
shift was never more than `π` over the frequency. The table above is
reproduced, in PyTorch with new random draws, to within 0.006 for the
nearest distance and 0.002 for the vertical error. In the notebook's own
draw the nearest distance falls 28 times, from 0.613 to 0.022. Every one of these is a
measurement of the sine case. The theorem is the proof.

## Check yourself

1. At frequency 10 (radians per unit of input), what is the upper bound on the nearest distance?
2. The amplitude is 1 (a height on the output axis) and the frequency is 100. A data point has
   vertical error 0.5 (a height). What is the lower bound on its nearest distance?
3. Why does the theorem ask for the labels to be in the band?

**Answers.** (1) `PI / 10`, about 0.31, a distance on the input axis. (2) `0.5 / √(1 + 100²)`, about
0.005, a distance: the 100 is the steepest slope, in output per unit of input. (3) A sine never leaves its band, so it cannot come near a label
far outside it, however fast it wiggles. In the experiment this shows up
as a floor under the distance.

**Where it comes from** (recollected): a random phase that makes the distribution of a sine the same at every input is the device behind random Fourier features [@rahimi2007random].

## Our contributions

No new theorem: the parts are known, and what this page adds is putting them together as one
statement with a Lean proof.

- **New link.** A high frequency brings a sine within half a wave of every height in its band,
  and a uniform random phase keeps the distribution of its output at each input the same. Put
  together: the curve gets nearer to the data and steeper, with no lower expected loss at the
  start. **proved**.
- **New proof in Lean.** The covering bound, the Lipschitz bound and the stationarity of a
  random-phase sine; the proof checked by Lean (`squiggly_line_theorem`) that joins the four
  claims was written for this book. **proved**.
- **Known.** A sine with a uniform random phase has the same one-point distribution at every
  input and every frequency, a textbook fact about stationary random processes.
- **Known.** A function that comes within a distance of a value it misses needs a Lipschitz constant
  of about the miss over that distance, and a sine of frequency π over the distance has one of that
  order. **proved**.

## Bibliography

- [@rahimi2007random]

Previous: [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md) · Next: [Two distances](../two-distances/README.md)
