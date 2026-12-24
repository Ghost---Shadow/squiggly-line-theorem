# Radial basis functions: the width of a bump is its slope

**Proofs:** [`BumpSums.lean`](BumpSums.lean), [`RadialBasis.lean`](../the-lift/RadialBasis.lean), [`RandomFourier.lean`](../the-lift/RandomFourier.lean), [`Lift.lean`](../the-lift/Lift.lean), [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean), [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean).
**Experiments:** [`radial_basis.ipynb`](radial_basis.ipynb), with its [predictions](PREDICTIONS-radial-basis.md) and a [follow-up](PREDICTIONS-radial-basis-followup.md), and the [predictions for `BumpSums.lean`](PREDICTIONS-radial-basis-proved-theorems.md).
**In the repository:** the chapter [The lift](../the-lift/README.md), which treats bumps next to the Fourier lift.

> **Why it matters.** The width of a bump sets its slope, so the familiar choice of width is a choice
> about squiggliness.
>
> **Where it fits.** The Geometry and Parameters claims for another family of features, after [The
> Fourier lift: Fourier features, position signals and convolution](../fourier-lift/README.md).

> Put a bell-shaped bump on every data point, all of one width, and choose the
> heights. Narrow bumps fit any labels, but the line drops to nothing between
> them. Wide bumps draw smooth lines, but noisy labels then need enormous
> heights. The width sets the slope. And a query far from every bump gets
> no answer at all, which is why bumps suffer when the inputs have many
> coordinates.

**How to read this page.** Section 1 does two bumps by hand. Section 2 fixes the words.
Sections 3 to 10 give the results: in plain words, in Lean, why it is true, and a
measured graph. Section 11 says how to choose the width, Section 12 where the centres
go, Section 13 what happens with many coordinates, and Section 14 what to do. If you
only want the advice, read Sections 1 and 14.

**Prerequisites.** School algebra and solving two equations in two unknowns. Sections 3
and 6 use the words *slope* and *kernel* from [Slope](../../the-squiggly-line-theorem/slope/README.md) and
[The kernel](../../why-networks-obey-it/the-kernel/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem), **measured** (in the
notebook), **argued** (a reason in words), **recollected** (from the literature, not
checked here) or **open**.

## 1. Two bumps, by hand

A *bump* of width `w` centred at `c` has the height

    bump(x - c) = exp(-((x - c) / w)² / 2)

It is 1 at its centre and falls off on both sides. A **radial basis network** (also
called radial basis functions, RBF) is a sum of bumps, each times its own height:

    network(x) = height_1 × bump(x - centre_1) + height_2 × bump(x - centre_2) + …

Take two data points, at `x = 0` and `x = 2`, and put one bump on each. At the point 0
the bump from 2 still has the value `k = exp(-2 / w²)`: the **overlap**. To hit labels
`y1` and `y2`, solve

    height_1 + k × height_2 = y1
    k × height_1 + height_2 = y2

With labels `1, 1` both heights are `1 / (1 + k)`. With labels `1, -1` they are
`± 1 / (1 - k)`.

| width | overlap `k` | heights for `1, 1` | output at `x = 1` | heights for `1, -1` |
|---|---|---|---|---|
| 0.4 | 0.0000037 | 1.000 | 0.088 | ± 1.000 |
| 1 | 0.135 | 0.881 | 1.07 | ± 1.157 |
| 10 | 0.980 | 0.505 | 1.005 | ± 50.5 |

![Diagram of the by-hand example in six panels, drawn by the notebook: two data points at 0 and 2, bumps of widths 0.4, 1 and 10. Narrow bumps give two separate hills and the line drops to 0.09 half way between equal labels. Width 1 gives a smooth line with heights near 1. Width 10 gives a nearly flat line for equal labels, and for labels 1 and -1 a nearly straight line with heights of plus and minus 50.5.](diagram-two-bumps-by-hand.png)

Three things to see, all from the two equations.

- **Narrow** (0.4): the heights are the labels, and between the points the line falls
  back towards zero. It has learned the points and nothing else.
- **Wide** (10) with labels that differ: the two bumps are almost the same function, so
  telling the points apart takes heights of 50 that cancel. This is the *weak pattern*
  of [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md).
- **Noise.** Change the first label of `1, 1` by 0.1. At width 1 the heights move by
  about 0.1. At width 10 they move by about 2.5 each, in opposite directions, because
  `1 / (1 - k²)` is 25.5.

The numbers in the table are computed by the notebook.

## 2. Notation

`GET_BUMP width offset` is the bump at a distance `offset` from its centre.
`EVALUATE_BUMP_NETWORK width centres heights input` is the network. Both are for one
real input. The bump is above zero, at most one, one at its centre and the same on both
sides (**proved**: `bump_is_greater_than_zero`, `bump_is_at_most_one`,
`bump_at_its_centre_equals_one`, `bump_is_the_same_on_both_sides`).

For `n` data points with a bump on each, the **bump table** `K` is the `n × n` matrix
with `K[i, j] = bump(x_i - x_j)`. An exact fit solves `K h = y`. A **ridge** fit solves
`(K + λ I) h = y`: it gives up hitting the labels exactly in exchange for smaller
heights. This is kernel ridge regression with the Gaussian kernel, and the width is what
the Gaussian process literature calls the length scale [@rasmussen2006gaussian]
(**recollected**).

## 3. Theorem 1: a gentle network cannot come near what it misses

**In plain words.** If the network misses a data point by a height `V`, its curve cannot
pass much closer to the point than `V`, unless it is steep: the vertical error is at most
`√(1 + L²)` times the nearest distance, where `L` is the sum of the sizes of the heights
divided by the width. So to be near a point it misses, a network needs narrow bumps or
large heights.

**Rests on 9 theorems of the repository:** `bump_network_slope_is_at_most_heights_over_width`, `vertical_error_is_at_most_stretch_times_nearest_distance`, `footpoint_is_on_the_line`, `distance_between_data_points_is_by_pythagoras`, `cauchy_schwarz_in_the_plane`, `bump_slope_is_at_most_one_over_width`, `squeezing_multiplies_the_slope_limit`, `bump_is_the_unit_bump_squeezed`, `unit_bump_slope_is_at_most_one`.

```lean
theorem vertical_error_of_bump_network_is_at_most_stretch_times_nearest_distance
    (width : ℝ≥0)
    (centres : InputPerExample Examples ℝ)
    (heights : NumberPerExample Examples)
    (data_point : DataPoint ℝ) :
    let network          := EVALUATE_BUMP_NETWORK (width : ℝ) centres heights
    let vertical_error   := GET_VERTICAL_ERROR network data_point
    let nearest_distance := GET_NEAREST_DISTANCE network data_point
    let total_height : ℝ≥0 := ∑ i, ‖heights i‖₊
    let slope_limit : SlopeLimit := total_height * width⁻¹  -- heights over width
    let stretch := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance := by
```

*Read aloud:* the vertical error is at most the stretch times the nearest distance, where
the stretch is the square root of one plus the slope limit squared.

**Why it is true.** The network has slope at most `L` (Theorem 2). A line of slope at
most `L` cannot climb from a nearby point to the label height over the data point
without using some distance, and Pythagoras gives the factor. This is the slope sandwich
of [Slope](../../the-squiggly-line-theorem/slope/README.md), applied to bumps.

![Two log-log scatter plots over 300 random bump networks and data points. Left: the vertical error never exceeds the stretch times the nearest distance, the dots lie on or below the line. Right, the control without the stretch: the dots lie on or above the line, up to 6 times above it.](vertical-error-under-stretch-times-distance.png)

**Measured** (300 random networks, one seed): the largest ratio of the vertical error to
`stretch × nearest distance` was 1.000. The control, leaving the stretch out, was broken
by up to a factor of 6.2, in 81% of the cases.

**Key takeaway:** near needs narrow or tall.

## 4. Theorem 2: no steeper than the heights over the width

**In plain words.** A bump of width `w` is the bump of width 1 squeezed sideways by
`1 / w`, so it is `1 / w` times as steep. Adding bumps adds slopes, weighted by the sizes
of their heights.

**Rests on 4 theorems of the repository:** `bump_slope_is_at_most_one_over_width`, `squeezing_multiplies_the_slope_limit`, `bump_is_the_unit_bump_squeezed`, `unit_bump_slope_is_at_most_one`.

```lean
theorem bump_network_slope_is_at_most_heights_over_width
    (width : ℝ≥0)
    (centres : InputPerExample Examples ℝ)
    (heights : NumberPerExample Examples) :
    let network := EVALUATE_BUMP_NETWORK (width : ℝ) centres heights
    let total_height : ℝ≥0 := ∑ i, ‖heights i‖₊
    let slope_limit := total_height * width⁻¹  -- each bump has slope `width⁻¹`, scaled by its height
    LipschitzWith slope_limit network := by
```

*Read aloud:* the network is Lipschitz with constant the total height times one over the
width.

It comes from three smaller statements:

```lean
theorem bump_is_the_unit_bump_squeezed
    (width : ℝ) :
    let bump          := GET_BUMP width
    let squeezed_bump :=COMPRESS (1 / width) (GET_BUMP 1)  -- the unit bump, squeezed sideways
    bump = squeezed_bump := by
```

```lean
theorem unit_bump_slope_is_at_most_one :
    let unit_bump := GET_BUMP 1
    let slope_limit : SlopeLimit := 1  -- true steepest slope is 1 / √e; one is a bound that is easy to prove
    LipschitzWith slope_limit unit_bump := by
```

```lean
theorem bump_slope_is_at_most_one_over_width
    (width : ℝ≥0) :
    let bump := GET_BUMP (width : ℝ)
    let squeeze_factor : ℝ≥0 := width⁻¹     -- the unit bump is squeezed by one over the width
    let unit_slope_limit : SlopeLimit := 1  -- the unit bump's slope bound
    let slope_limit := squeeze_factor * unit_slope_limit  -- squeezing multiplies the slope by the factor
    LipschitzWith slope_limit bump := by
```

**Why it is true.** The unit bump's slope is `-x × exp(-x² / 2)`, and `|x|` is never more
than `exp(x² / 2)`. Squeezing by `1 / w` multiplies slopes by `1 / w`
([The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)). A sum changes by at most
the sum of the changes.

![Two panels on log scales. Left: the measured steepest slope of one bump against its width lies on the dashed line 0.6065 / width, below the proved bound 1 / width. Right: for 500 random networks the steepest slope is below the sum of heights over width; about a fifth of the networks are above half that bound.](slope-is-at-most-heights-over-width.png)

**Measured** (500 random networks, one seed): the largest ratio of slope to bound was
0.6065, reached by networks of one bump, and 22% of the networks were above half the
bound, so half the bound would be false. One bump's steepest slope times its width was
0.60653, which is `1 / √e` (**proved** to be the steepest, in Section 15 below).

**Key takeaway:** the width is a dial for slope: halve it and the line may be twice as
steep.

## 5. Theorem 3: narrow enough bumps fit any labels

**In plain words.** Put a bump on every data point. If at each point the other bumps add
up to less than one, some heights hit every label exactly. Inputs at least `gap` apart
are enough if `(n - 1) × exp(-(gap / width)² / 2)` is below one.

**Rests on 4 theorems of the repository:** `bump_away_from_its_centre_is_small`, `narrow_bumps_fit_anything`, `bump_is_greater_than_zero`, `bump_at_its_centre_equals_one`.

```lean
theorem bumps_fit_when_narrower_than_the_gap
    [DecidableEq Examples]
    {width gap : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (inputs : InputPerExample Examples ℝ)
    (labels : NumberPerExample Examples)
    (inputs_are_apart :
      ∀ i j,
        let are_different := i ≠ j
        let distance      := |inputs i - inputs j|
        let is_far_enough := gap ≤ distance
        are_different → is_far_enough)
    (bumps_are_narrow :
      let other_count : ℝ := ((Fintype.card Examples - 1 : ℕ) : ℝ)  -- the other bumps at one input
      let worst_bump := exp (-(gap / width) ^ 2 / 2)  -- no other bump is higher than at distance `gap`
      other_count * worst_bump < 1) :
    ∃ heights : NumberPerExample Examples,
      ∀ i,
        let network_value :=
          EVALUATE_BUMP_NETWORK width inputs heights (inputs i)
        network_value = labels i := by
```

*Read aloud:* if the inputs are a gap apart and the other bumps together are worth less
than one, there are heights that give every label.

The step behind it holds for any layout of the inputs:

```lean
theorem narrow_bumps_fit_anything
    [DecidableEq Examples]
    (width : ℝ)
    (inputs : InputPerExample Examples ℝ)
    (labels : NumberPerExample Examples)
    (overlaps_are_small :
      ∀ i,
        let overlap_with_others :=
          ∑ j ∈ Finset.univ.erase i, GET_BUMP width (inputs i - inputs j)
        overlap_with_others < 1) :  -- the bump at its own point is worth exactly one
    ∃ heights : NumberPerExample Examples,
      ∀ i,
        let network_value :=
          EVALUATE_BUMP_NETWORK width inputs heights (inputs i)
        network_value = labels i := by
```

**Why it is true.** The bump table has ones on its diagonal, and each row's other
entries add up to less than one. Such a table (*strictly diagonally dominant*) can be
inverted.

![Two log-log panels against width over gap, for 5, 20 and 80 inputs, with a dotted line at the largest width the theorem covers. Left: the largest miss at a data point stays near rounding error up to and well past the dotted line. Right: the largest height over the largest label is near 1 below the line and climbs to thousands for wide bumps.](narrow-enough-bumps-fit-exactly.png)

**Measured** (one seed): at 0.999 of the largest width the condition allows, for 5, 20
and 80 inputs, the largest miss was `2e-16` and the largest height was at most 1.03
times the largest label. The control, two equal inputs with different labels, was missed
by 0.5 at best (two equal rows of the table force that, so this control is true by
construction). Past the dotted line the fit still worked here, up to widths of 2 or
more gaps, but the heights grew into the thousands. The theorem says nothing there; in
exact arithmetic the Gaussian bump table of distinct inputs can always be inverted
(**proved**: `the_bump_table_of_distinct_inputs_can_be_inverted_at_every_width`, Section 15), and
in floating point it eventually cannot.

**Key takeaway:** one bump per point and bumps narrow against the gaps: the fit is exact
and the heights stay the size of the labels.

## 6. Theorem 4: training the heights is kernel training

**In plain words.** The list of bump values at an input is a *lift* of the input, and the
network is a flat model on that list. So gradient descent on the heights never needs the
heights: the prediction is the starting prediction plus a sum over the data of a number
times the overlap of two lists.

**Rests on no other theorem of the repository** for the first statement.

```lean
theorem bump_network_is_a_lifted_model
    (width : ℝ)
    (centres : InputPerExample Examples ℝ)
    (heights : NumberPerExample Examples)
    (input : ℝ) :
    let network_value := EVALUATE_BUMP_NETWORK width centres heights input
    let features : FeatureMap ℝ (EuclideanSpace ℝ Examples) :=
      LIFT_BY_BUMPS width centres
    let height_vector : EuclideanSpace ℝ Examples := WithLp.toLp 2 heights
    let lifted_value := EVALUATE_LIFTED_MODEL features height_vector input
    network_value = lifted_value := by
```

*Read aloud:* the network's value equals the dot product of the height vector with the
list of bump values.

```lean
theorem kernel_trick
    (examples : Finset Examples)
    (start_weights : Weights)
    (data_inputs : InputPerExample Examples Inputs)
    (coefficients : NumberPerExample Examples)
    (input : Inputs) :
    let weight_change :=
      ∑ i ∈ examples, coefficients i • features (data_inputs i)   -- each lifted data point, scaled by its own number
    let end_weights    := start_weights + weight_change
    let new_prediction := EVALUATE_LIFTED_MODEL features end_weights input
    let old_prediction :=
      EVALUATE_LIFTED_MODEL features start_weights input
    let kernel_with_the_data :=
      ∑ i ∈ examples,
        coefficients i * GET_LIFT_KERNEL features (data_inputs i) input  -- only the kernel appears: no feature vector is left
    new_prediction = old_prediction + kernel_with_the_data := by
```

*Read aloud:* moving the weights along the lifted data points changes a prediction only
through the kernel between the input and each data point.

**Why it is true.** The dot product is linear, so it passes through the sum of lifted
points. A gradient step is exactly such a sum (**argued**: for squared error each step adds each
lifted data point times minus the step size times its residual).

![Log-log plot against gradient steps: the gap between training on the heights and training on the kernel alone stays near 1e-15, the control without the starting output stays at 1.5, and the training error falls.](gradient-descent-on-heights-is-kernel-training.png)

**Measured** (20 data points, 60 centres, 400 steps, one seed): the two runs agreed to
`5e-15`. The control, a random start with the starting output left out of the formula,
missed by 1.5 (what it leaves out is the starting output itself, so this is true by
construction).

**Key takeaway:** a bump network trains as a kernel machine, so
[The kernel](../../why-networks-obey-it/the-kernel/README.md) applies to it.

## 7. Theorem 5: far from every centre there is nothing

**In plain words.** If the input is at least `gap` from every centre, the whole network is
at most (sum of the sizes of the heights) × `exp(-(gap / width)² / 2)`. A network of
bumps says next to nothing far from its data.

**Rests on 1 theorem of the repository:** `bump_away_from_its_centre_is_small`.

```lean
theorem sum_of_bumps_far_from_every_centre_is_small
    {width gap : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (heights centres : Centres → ℝ)
    (input : ℝ)
    (input_is_far : ∀ i, gap ≤ |input - centres i|) :
    let model_value := ∑ i, heights i * GET_BUMP width (input - centres i)
    let bump_at_the_gap := exp (-(gap / width) ^ 2 / 2)
    |model_value| ≤ (∑ i, |heights i|) * bump_at_the_gap := by
```

*Read aloud:* at an input a gap or more from every centre, the size of the model's value
is at most the total height times the bump value at the gap.

**Why it is true.** The size of a sum is at most the sum of the sizes, and each bump is at
most its value at the gap. That second step is its own theorem, for one bump:

```lean
theorem bump_away_from_its_centre_is_small
    {width gap offset : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (gap_le_offset : gap ≤ |offset|) :
    let bump  := GET_BUMP width offset
    let bound := exp (-(gap / width) ^ 2 / 2)  -- the bump value at distance exactly `gap`
    bump ≤ bound := by
```

*Read aloud:* at a distance of at least the gap, the bump is at most its value at the gap.

**Why that is true.** The exponent only gets more negative as the distance grows.

![Two log-log scatter plots of the size of a network's output against a bound, for 600 networks. Left: against the sum of the heights times the bump at the gap every dot is on or below the line. Right, the control with the largest height in place of the sum: many dots are above the line.](a-sum-of-bumps-is-small-far-from-every-centre.png)

**Measured** (500 random networks and 100 with all centres at one place, one seed): the
output over the bound was never above 1. For the one-place networks it was 1, which is
true by construction and is not a test; it shows that the bound cannot be tightened in
general (**argued**). The control, the largest height in place of the
sum, was broken in 24% of cases, by up to 17.8 times.

![Log plot of the size of a fitted network's output against the distance beyond the last centre, in widths: it falls below the bound, sum of heights times the bump at that distance. A dashed curve with twice the exponent is crossed by the output.](output-fades-away-from-the-centres.png)

**Measured** (20 bumps, one seed): the output never passed the bound (largest ratio
0.026: the heights cancel, so the bound is loose). Five widths past the last centre it
was `3e-6`, with heights adding to 31. The control bound with twice the exponent was
broken by a factor of `1e20`.

The same fact bites [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md):
one bump does not reach every label from every input, and its distance to a data point
away from its centre does not vanish as it narrows (**proved**:
`one_bump_does_not_cover_the_whole_line`,
`the_distance_to_one_bump_does_not_vanish_as_the_bump_narrows`). Statements, proofs and
experiment are in [The lift](../the-lift/README.md#is-one-bump-an-instance-of-the-theorem-for-any-function).

**Key takeaway:** a bump speaks only for its neighbourhood.

## 8. Theorem 6: a shift changes nothing, and Theorem 7: random waves make a bump

**In plain words.** A bump sees only the distance between input and centre. Move the
data and the centres together and every answer stays.

**Rests on no other theorem of the repository.**

```lean
theorem bump_does_not_change_under_a_shift
    (width : ℝ)
    (input : ℝ)
    (centre : ℝ)
    (shift : ℝ) :
    let shifted_bump := GET_BUMP width ((input + shift) - (centre + shift))
    let bump         := GET_BUMP width (input - centre)
    shifted_bump = bump := by
```

*Read aloud:* shifting input and centre by the same amount leaves the bump as it was.

**Why it is true.** The shift cancels in `input - centre`.

![Log-log plot of the largest change of an output against the shift: with inputs and centres shifted together the change stays at rounding error, below 1e-11; with only the inputs shifted it is at least 0.14.](shifting-data-and-centres-changes-nothing.png)

**Measured** (15 bumps, 200 queries, one seed): shifts up to 1000 changed outputs by at
most `1.1e-12`. The control, shifting the inputs only, changed them by at least 0.14.

**Random waves.** The kernel of the Fourier lift of frequency `w` is `cos(w × gap)`
([The Fourier lift](../fourier-lift/README.md)). Draw `w` from a bell curve of variance
`v` and average. The result is the bump of width `1 / √v`.

**Rests on 2 theorems of the repository:** `fourier_kernel_is_cosine_of_the_gap`, `average_cosine_under_a_bell_curve_is_a_bump`.

```lean
theorem random_fourier_kernel_is_the_bump_kernel
    (variance : ℝ≥0)
    (input other_input : ℝ) :
    let bell_curve     := gaussianReal 0 variance
    let average_kernel :=
      ∫ frequency,
        GET_LIFT_KERNEL (LIFT_BY_FOURIER frequency) input other_input
          ∂bell_curve
    let gap            := input - other_input
    let bump           := Real.exp (-(variance * gap ^ 2) / 2)  -- the radial basis kernel at distance `gap`
    average_kernel = bump := by
```

*Read aloud:* the average Fourier kernel over bell-curve frequencies is the Gaussian bump
of the gap.

**Why it is true.** The average of a wave over a bell curve is the characteristic
function of the bell curve, which is again a bell curve.

![Left: the average of cos(frequency times gap) over 100,000 bell-curve frequencies lies on the bump of width 1; uniform frequencies of the same variance dip below zero and miss it. Right: the error of the average falls like one over the square root of the number of frequencies.](random-waves-average-to-a-bump-kernel.png)

**Measured** (variance 1, one seed): with 100,000 frequencies the largest gap to the bump
was 0.0036, and the error fell with slope -0.52 against the count (10 draws each). The
control, uniform frequencies of the same variance, missed by 0.26.

So a wide spread of frequencies is a narrow bump: frequency and one over width are the
same dial. In networks on random Fourier features the spread of the frequencies is set
like a width [@tancik2020fourier] (**recollected**). How many random features bring one
run close to the average is not proved here (**recollected**: Rahimi and Recht 2007 [@rahimi2007random]).

**Key takeaway:** only distances matter, and a bump is an average of waves.

## 9. Theorem 8: heights stay bounded when the bumps barely overlap

**In plain words.** Fit the labels exactly. If in every row of the bump table the other
entries add up to at most `r < 1`, no height is larger than the largest label divided by
`1 - r`.

**Rests on no other theorem of the repository.**

```lean
theorem heights_are_bounded_when_the_bumps_barely_overlap
    (overlap : Centres → Centres → ℝ)
    (heights labels : Centres → ℝ)
    {overlap_bound label_bound : ℝ}
    (heights_fit_the_labels :
      ∀ i, heights i + ∑ j ∈ Finset.univ.erase i, overlap i j * heights j
        = labels i)
    (rows_overlap_little :
      ∀ i, ∑ j ∈ Finset.univ.erase i, |overlap i j| ≤ overlap_bound)
    (overlap_bound_lt_one : overlap_bound < 1)
    (labels_are_bounded : ∀ i, |labels i| ≤ label_bound)
    (point : Centres) :
    |heights point| ≤ label_bound / (1 - overlap_bound) := by
```

*Read aloud:* if the heights solve the equations with ones on the diagonal, and the other
overlaps in each row add to at most a bound below one, then each height is at most the
label bound over one minus that bound.

**Why it is true.** Look at the largest height and its row. The other terms of the row can
cancel at most `r` times it, so what is left, `(1 - r)` times it, is at most the label.

The theorem takes the heights as given. That such heights exist in this case is Theorem 3.

![Largest height over largest label against r for 1000 exact fits, on a log scale: every dot is on or below the proved curve 1 / (1 - r), and most are above the dashed line at 1, the control.](heights-are-bounded-when-the-bumps-barely-overlap.png)

**Measured** (1000 fits of 5, 20 or 80 inputs, one seed): the largest ratio of height to
bound was 1.000. The control, that no height exceeds the largest label, was broken in 83%
of fits, by up to 5 times. Near `r = 1` these fits stayed far below the bound, so it is
not sharp there for bump tables like these.

**Key takeaway:** little overlap means heights the size of the labels.

## 10. Theorem 9: two close points with opposite labels

**In plain words.** Two bumps with overlap `k`, not equal to 1, and labels `y` and `-y`:
the heights `y / (1 - k)` and its negative fit exactly. This is the `1, -1` column of
Section 1.

**Rests on no other theorem of the repository.**

```lean
theorem two_close_points_with_opposite_labels_need_heights_of_label_over_one_minus_overlap
    {overlap : ℝ}
    (overlap_ne_one : overlap ≠ 1)
    (label : ℝ) :
    let height := label / (1 - overlap)
    let first_fit  := height + overlap * (-height)
    let second_fit := overlap * height + (-height)
    first_fit = label ∧ second_fit = -label := by
```

*Read aloud:* the height label over one minus overlap, on one bump, and its negative on the
other, give the label at the first point and minus the label at the second.

**Why it is true.** At the first point the output is `h - k h = h (1 - k)`, which is `y`.

That the heights grow **without bound** as the width grows is the reading, not the Lean
statement: the overlap `exp(-(d / width)² / 2)` of two points `d` apart tends to 1, so
`1 - k` tends to 0 (**argued**). Then `1 - k` is close to `d² / (2 width²)`, and the height
close to `2 y width² / d²`.

![Size of each height against width over distance, log-log: the dots from a linear solve lie on the proved curve 1 / (1 - overlap), which joins the line 2 width squared for wide bumps; the dashed control 1 / (1 + overlap) stays near one half.](two-points-with-opposite-labels-need-large-heights.png)

**Measured** (60 widths, no random numbers): a linear solve matched the formula to
`3e-13`. The control `y / (1 + k)` was wrong by up to 100%. At width 100 (distance 1) the
height was 20,000, within 0.003% of `2 width²`.

**Key takeaway:** wide bumps tell close points apart only by subtracting two huge numbers.

## 11. Choosing the width

This section is all **measured**. The setting: 30 inputs, one in each thirtieth of
`[0, 1]` (so the *spacing* is 1/30), target `sin(2πx)`, noise of size 0.2 on the labels,
one bump per input, widths from 0.1 to 3 spacings, 100 data sets, medians. The test
error is against the clean target.

| width, in spacings | error, exact fit, noisy (lower is better) | error, exact fit, clean (lower is better) | sum of heights, noisy |
|---|---|---|---|
| 0.10 | 0.35 | 0.34 | 19 |
| 0.63 | **0.058** | 0.0055 | 21 |
| 0.97 | 0.075 | 0.000053 | 99 |
| 1.96 | 0.83 | 0.00000052 | `1.1e7` |
| 3.00 | 5700 | 0.0000000002 | `1.9e14` |

![Two log-log panels against width over spacing. Left: with noisy labels and an exact fit the test error is U-shaped with its minimum near 0.6 spacings; with clean labels it falls all the way to the widest width; with a ridge of 0.3 on noisy labels it keeps falling and is lowest at 3 spacings. Right: the sum of the heights is near 20 for narrow bumps and grows to 1e14.](width-trades-fit-against-smoothness.png)

![One noisy data set fitted four ways. Width 0.2 spacings: spikes that drop to zero between points. Width 0.63: through every point, jagged. Width 3, exact: wild swings far out of the frame. Width 3 with ridge 0.3: a smooth curve close to the target.](three-widths-and-a-ridge.png)

- **Exact fit, noisy labels.** The error is U-shaped, lowest at 0.63 spacings. Too
  narrow leaves 0.35, not far below the 0.5 that predicting zero scores; too wide is 100,000 times worse.
- **Exact fit, clean labels.** Wider is better all the way to 3 spacings, the edge of
  the grid. The advice depends on the noise.
- **With a ridge.** Choosing width and ridge together gave 0.0097, a sixth of the best
  exact fit, at width 3 (again the edge of the grid) and ridge 0.3.

**Leave-one-out.** For a ridge fit the error at point `i` when it is left out needs no
refit: it is `h_i / B[i, i]`, with `h` the heights and `B` the inverse of `K + λI`
(**recollected**). Choosing width and ridge by the mean of its squares gave a test error
1.11 times the best on the grid (median over the 100 data sets; 1 in 10 was worse than
2.96 times).

```python
def leave_one_out_error(inputs, labels, width, ridge):
    table = np.exp(-((inputs[:, None] - inputs[None, :]) / width) ** 2 / 2)
    inverse = np.linalg.inv(table + ridge * np.eye(len(inputs)))
    return np.mean((inverse @ labels / np.diag(inverse)) ** 2)
```

## 12. Where to put the centres

With fewer centres than data points, the heights are fitted by least squares. All
**measured**: 400 inputs in five tight clusters in the unit square, noise 0.1, 40
centres, width chosen on held-out inputs, 30 data sets.

![Three panels of the same five clusters with 40 centres marked: k-means centres spread evenly over the clusters, random data points bunched where the data is dense, and uniform centres mostly in empty space.](where-to-put-the-centres.png)

| centres | error, smooth target (lower is better) | error, target that changes inside a cluster (lower is better) |
|---|---|---|
| k-means | 0.00068 | 0.22 |
| 40 random data points | 0.00073 | 0.19 |
| 40 uniform over the square | 0.00075 | 0.26 |

![Box plots of test error for the three ways of placing centres, for the two targets. The boxes overlap heavily on the smooth target; on the changing target random data points are lowest and uniform centres highest.](centres-on-the-data-or-anywhere.png)

Both predictions **failed**. The first said k-means would have at most 0.8 times the
error of random data points and uniform centres at least twice that of k-means. On the
smooth target the ratios were 0.93 and 1.1. A second design with a target that changes
inside a cluster, written down before it was run, also failed: the ratios were 1.17
(k-means was *worse* than random data points) and 1.18. In that second run all three
errors are close to the variance of the target (about 0.25), so 40 centres were too few
for it. In these settings k-means gained nothing reliable over taking random data points.

## 13. Why bumps need a point near every query

Theorem 5 says a query far from every centre gets nothing. With many coordinates, every
query is far from every centre, compared with how far apart the data are (**argued**:
the volume to be covered grows exponentially with the number of coordinates).

**Measured**: 500 inputs uniform in `[0, 1]^d`, target `sin(2π x1)`, width and ridge
chosen on 500 held-out inputs, 2000 test inputs, medians of 5 data sets. The *relative*
error is the test error over the variance of the target, so predicting the mean scores 1.

| coordinates `d` | nearest centre / median distance | relative error (lower is better) |
|---|---|---|
| 1 | 0.0025 | `8e-13` |
| 2 | 0.041 | `3e-10` |
| 5 | 0.23 | 0.00083 |
| 10 | 0.43 | 0.027 |
| 20 | 0.60 | 0.42 |

![Two panels against the number of coordinates. Left: the distance to the nearest centre, as a share of the typical distance, rises from near 0 to 0.6. Right: the relative test error on a log scale rises from 1e-12 to 0.42; a single marker shows inputs on a curve in 20 coordinates at 7e-13.](bumps-in-high-dimension.png)

The control for "it is the number of coordinates": inputs on a curve (one dimension)
placed in 20 coordinates gave `7e-13`. What hurts is the number of directions the data
really fill, not the number of columns. Here the target also used only one coordinate:
a bump of one width treats all 20 alike, and cannot know that 19 do not matter
(**argued**).

## 14. What to do with it

1. **Put the bumps on data.** One per point if you can (the exact fit is then possible,
   **proved** for distinct inputs and narrow enough bumps). If there are too many, take
   random data points as centres; do not expect k-means to do better (**measured**, two
   settings in two coordinates).
2. **Choose the width and a ridge together, by leave-one-out** (Section 11, about 1.1
   times the best on the grid, **measured**). Search widths on a log scale, from about
   half the spacing of the points up to several spacings, and ridges from `1e-8` to 1.
   If the best is at an edge of the grid, widen the grid.
3. **Do not fit noisy labels exactly with wide bumps** (error 5700 against 0.058,
   **measured**). Either add a ridge or keep the width below the spacing.
4. **Watch the heights.** Their total over the width caps the slope (**proved**,
   Theorem 2). When the other overlaps in each row add to at most `r < 1`, no height of
   an exact fit passes the largest label over `1 - r` (**proved**, Section 9). Two close
   points with opposite labels need `y / (1 - k)` (**proved**, Section 10). Heights far
   larger than the labels mean the width is too big for an exact fit (**measured**).
5. **The median distance between inputs is a start, not the answer.** The prediction
   that it is within 1.5 times the best at every `d` **failed**: it was 5.2 times at
   `d = 1`, 3.7 at 2 and 4.1 at 10 (1.0 at 5 and 20). At `d = 1` and 2 both errors are
   tiny; at `d = 10` it is 0.11 against 0.027 (**measured**).
6. **Before using bumps on many columns**, compute the median distance to the nearest
   centre over the median distance between points. Near zero is good; near 0.6 is the
   20-coordinate case above (**measured** on uniform inputs only). Reducing the data to
   the directions that matter helps (**argued**).
7. **Do not read an output far from the data as a prediction.** It is at most the total
   height times the bump at the distance to the nearest centre (**proved**, Section 7),
   so it is near zero whatever the truth is. The distance to the nearest centre is a
   cheap warning (**argued**).
8. **Scale the columns first.** One width serves every coordinate, so a column in large
   units decides all the distances (**argued**).

## 15. The bump table at every width

The theorems of this section are in [`BumpTable.lean`](BumpTable.lean). All are **proved**.

**Distinct points give a positive definite table, at every width and in any number of coordinates.** So an
exact fit always exists and is the only one. The sections above proved it only when the bumps barely overlap.
*In plain words:* put one bump on each data point; no choice of heights, other than all zero, makes the
quadratic form of the table vanish, so the table can be inverted.

```lean
theorem the_bump_table_of_distinct_points_is_positive_definite
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (points : Examples → EuclideanSpace ℝ Coords)
    (points_are_distinct : Function.Injective points)
    (heights : Examples → ℝ)
    (heights_are_not_all_zero : heights ≠ 0) :
    let quadratic_form :=
      ∑ i, ∑ j, heights i * heights j * GET_BUMP width ‖points i - points j‖
    0 < quadratic_form := by
```

It is true because the bump of a distance splits into one factor for each point times `exp` of their scaled
dot product. The series of `exp` then writes the quadratic form as a sum of squares of moments, and distinct
points cannot make every moment vanish.

The same as a statement about the matrix, and the exact fit that follows for real inputs:

```lean
theorem the_bump_table_of_distinct_points_is_a_positive_definite_matrix
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (points : Examples → EuclideanSpace ℝ Coords)
    (points_are_distinct : Function.Injective points) :
    let table := GET_BUMP_TABLE width points
    table.PosDef := by
```

```lean
theorem the_bump_table_of_distinct_inputs_can_be_inverted_at_every_width
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (inputs : Examples → ℝ)
    (inputs_are_distinct : Function.Injective inputs)
    (labels : Examples → ℝ) :
    ∃ heights : Examples → ℝ,
      ∀ i,
        let network_value := EVALUATE_BUMP_NETWORK width inputs heights (inputs i)
        network_value = labels i := by
```

![Left: the size of the smallest eigenvalue of the bump table of 12 inputs against the width, on log scales: 1 for narrow bumps, falling to rounding level near width 6. Right: the miss at each left-out point computed by 12 refits and by one fit, the two lying on top of each other.](bump-table-eigenvalue-and-leave-one-out.png)

*Left: the smallest eigenvalue is above zero in exact arithmetic at every width, and the computer loses it at
wide widths. Right: the leave-one-out theorem below. **measured**, one seed; a check of the code against the
theorems, not evidence for them.*

> **Key takeaway.** Distinct inputs can always be fitted exactly. What fails at wide widths is the arithmetic, not the mathematics.

**A ridge keeps the heights no larger than the labels over the ridge** (lengths of vectors), and the ridge
equations have exactly one solution.

```lean
theorem ridge_heights_are_at_most_the_length_of_the_labels_over_the_ridge
    {width ridge : ℝ}
    (ridge_pos : 0 < ridge)
    (points : Examples → EuclideanSpace ℝ Coords)
    (heights labels : Examples → ℝ)
    (heights_solve_the_ridge_equations :
      ∀ i, ∑ j, GET_BUMP width ‖points i - points j‖ * heights j + ridge * heights i
        = labels i) :
    let length_of_heights := √(∑ i, heights i ^ 2)
    let length_of_labels := √(∑ i, labels i ^ 2)
    length_of_heights ≤ length_of_labels / ridge := by
```

```lean
theorem a_ridge_fit_of_a_bump_table_has_exactly_one_solution
    [DecidableEq Examples]
    {width ridge : ℝ}
    (ridge_pos : 0 < ridge)
    (points : Examples → EuclideanSpace ℝ Coords)
    (labels : Examples → ℝ) :
    let ridge_table := GET_BUMP_TABLE width points + ridge • (1 : Matrix Examples Examples ℝ)
    ∃! heights : Examples → ℝ, ridge_table *ᵥ heights = labels := by
```

It is true because the table adds nothing negative to the quadratic form, so the ridge alone bounds it from below.

*In plain words:* a larger ridge forces smaller heights, at any width.

![Log-log plot of the length of the ridge heights against the ridge, for 20 inputs. The solid line, the length of the heights, stays below the dashed line, the length of the labels over the ridge, at every ridge, and the two meet as the ridge grows.](ridge-heights-under-the-labels-over-the-ridge.png)

> **Key takeaway.** A ridge is a limit on the heights that you set in advance.

**The leave-one-out error needs one fit, not one per point.** The miss at a left-out point is its height over
its entry on the diagonal of the inverse table, and that entry is above zero.

```lean
theorem the_miss_at_a_left_out_point_is_its_height_over_its_entry_of_the_inverse
    [DecidableEq Examples]
    (table : Matrix Examples Examples ℝ)
    (table_is_invertible : table.det ≠ 0)
    (labels others : Examples → ℝ)
    (left_out : Examples)
    (no_bump_at_the_left_out_point : others left_out = 0)
    (others_fit_the_other_points :
      ∀ k, k ≠ left_out → (table *ᵥ others) k = labels k)
    (entry_ne_zero : table⁻¹ left_out left_out ≠ 0) :
    let miss := labels left_out - (table *ᵥ others) left_out
    let height := (table⁻¹ *ᵥ labels) left_out
    let entry := table⁻¹ left_out left_out
    miss = height / entry := by
```

It is true because the column of the inverse at that point, subtracted from the full heights in the right
multiple, gives heights that solve the smaller problem. The right panel of the first figure of this section
shows the two ways agreeing.

> **Key takeaway.** One fit gives every leave-one-out miss.

**The steepest slope of the unit bump is exactly `exp(-1/2)`**, which is `1 / √e`.

```lean
theorem the_unit_bump_slope_limit_is_exactly_the_exponential_of_minus_one_half :
    let unit_bump := GET_BUMP 1
    let steepest := exp (-(1 / 2))
    LipschitzWith steepest.toNNReal unit_bump
      ∧ ∀ slope_limit : ℝ≥0, LipschitzWith slope_limit unit_bump → steepest ≤ slope_limit := by
```

It is true because the size of the slope at `t` is `|t| exp(-t²/2)`, which is largest at `|t| = 1`. The dashed
line `0.6065 / width` in the figure of Section 4 is this constant.

> **Key takeaway.** One bump of width `w` is exactly `0.607 / w` steep at most; the bound `1 / w` of Section 4 is a little generous.

**Far from every centre the network is near zero in any normed space**, not only on the line.

```lean
theorem a_sum_of_bumps_far_from_every_centre_is_small_in_any_normed_space
    {Centres Space : Type*} [Fintype Centres] [NormedAddCommGroup Space]
    {width gap : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (heights : Centres → ℝ)
    (centres : Centres → Space)
    (input : Space)
    (input_is_far : ∀ i, gap ≤ ‖input - centres i‖) :
    let model_value := ∑ i, heights i * GET_BUMP width ‖input - centres i‖
    let bump_at_the_gap := exp (-(gap / width) ^ 2 / 2)
    |model_value| ≤ (∑ i, |heights i|) * bump_at_the_gap := by
```

It is true because each bump is at most its value at the nearest allowed distance. The figures of Section 7
show the same bound on the line.

> **Key takeaway.** In any number of coordinates, a query far from every centre gets an answer near zero.

**Measured** (the section on the bump table in [`radial_basis.ipynb`](radial_basis.ipynb), one seed): over 300
ridge fits the length of the heights was at most 0.992 of the bound, the leave-one-out formula agreed with
refitting to `8 × 10⁻¹³` relative, and the steepest slope on a fine grid was 0.6065307. Predictions in
[`PREDICTIONS-radial-basis-bump-table.md`](PREDICTIONS-radial-basis-bump-table.md), all held. They are checks that
the code matches the theorems, not evidence for them.

## How this meets the squiggly line

The theorem for sines says a squigglier line is closer to the data and steeper by the
same factor. For a bump network the dial is `1 / width`: a bump of width `w` is the unit
bump squeezed by `1 / w`, in the exact sense of
[`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean). Narrow bumps reach every label at the
data and are steep. Wide bumps of modest height are gentle and cannot reach; wide bumps
that fit exactly do it with very large heights, which is slope again. Unlike a sine, a
bump does this only near its centre.

## What is not shown

- **Nothing about test error is proved.** The U-shape, the gain from a ridge, the choice
  by leave-one-out and the failure in high dimension are **measured**, on one target
  family each.
- **Nearest distances in many coordinates.** That they grow with the number of coordinates `d` is **argued**
  and **measured**. The fit theorem of Theorem 3 is stated for real inputs; the positive definite table above
  gives an exact fit for distinct points in any number of coordinates.
- **The growth of the two-point heights without bound** as the width grows is **argued**.
- **The random-wave average with finitely many frequencies.** That its mean squared error
  is at most `1 / M` for `M` frequencies is not proved here.
- **The kernel as a lift in its own right.** The Gaussian kernel is the overlap of two
  lifts into a space of infinitely many dimensions (**recollected**). Here only a network
  with finitely many centres is written as a lift.
- **Which heights gradient descent finds** when stopped early is the kernel story of
  [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean), not repeated here.
- **Learned centres and widths**, as in networks that train them by gradient, are
  **open** here.

## Run it yourself

[`radial_basis.ipynb`](radial_basis.ipynb) runs every check above on the CPU. From the root of the repository:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/radial-basis/radial_basis.ipynb
```

The numbers are saved in [`radial_basis_results.json`](radial_basis_results.json). The
bumps are linear in their heights, so every fit is a linear solve.

## Check yourself

1. Two data points are 2 apart, the bumps have width 2, and the labels are `1, -1`.
   What are the heights?
2. A network has heights adding in size to 12 and width 0.5. How steep can it be?
3. Ten inputs are at least 1 apart. Does width 0.4 satisfy the condition of Theorem 3?
4. You fit noisy data exactly, the test error is huge and the heights are in the
   millions. Name two fixes.

5. A network's heights add in size to 31. How large can its output be at a query 5 widths
   from every centre?
6. In every row the other overlaps add to at most 0.5, and no label is larger than 1.
   How large can a height be?
7. The overlap of two points is 0.98 and their labels are `1, -1`. What are the heights?

**Answers.** (1) The overlap is `k = exp(-2 / 4) = 0.607`, so the heights are
`± 1 / (1 - 0.607) = ± 2.54`. (2) At most `12 / 0.5 = 24`. (3) `exp(-(1 / 0.4)² / 2)`
is 0.044, and 9 times that is 0.40, below one: yes. (4) Narrow the bumps, or add a ridge
penalty. (5) `31 × exp(-12.5)`, about 0.00012. (6) `1 / (1 - 0.5) = 2`. (7) `± 1 / 0.02 = ± 50`.

## Key takeaways

- A radial basis network is a sum of bumps, and it is a kernel machine (**proved**).
- The width sets the slope: at most total height over width (**proved**).
- With little overlap the heights are at most the largest label over `1 - r` (**proved**);
  two close points with opposite labels need `y / (1 - k)` (**proved**).
- Far from every centre the output is near zero (**proved**).
- Narrow enough bumps on the data fit any labels (**proved**); wide exact fits of noisy
  labels explode (**measured**).
- Choose width and ridge together by leave-one-out (**measured**).
- A bump speaks only near its centre (**proved**), so bumps need data near every query
  and suffer when the data fill many directions (**measured**).

## Our contributions

No new results on this page: the facts about Gaussian radial basis networks are known, and it adds proofs in Lean and two failed predictions.

- **Negative result.** The prediction that k-means centres give at most 0.8 times the error of random
  data points as centres **failed**: the ratio was 0.93 on a smooth target and 1.17 on a second target
  in a follow-up run (30 data sets).
- **Negative result.** The prediction that the median distance between inputs, used as the width, is
  within 1.5 times the best error in every dimension tried **failed**: it was 5.2 times the best with one
  coordinate.
- **New proof in Lean.** Narrow enough Gaussian bumps fit any labels, and with little overlap the
  heights are at most the largest label over one minus the overlap; the proofs checked by Lean
  (`bumps_fit_when_narrower_than_the_gap`, `heights_are_bounded_when_the_bumps_barely_overlap`) were
  written for this book. **proved**.
- **New proof in Lean.** The table of Gaussian bumps at distinct points is positive definite at every width
  and in any number of coordinates, and the leave-one-out formula for ridge fits; the proofs checked by Lean
  (`the_bump_table_of_distinct_points_is_positive_definite`,
  `the_miss_at_a_left_out_point_is_its_height_over_its_entry_of_the_inverse`) were written for this book.
  **proved**.
- **Known.** Radial basis function networks as Gaussian kernel regression, the leave-one-out formula for
  ridge fits, the median-distance rule for the width and the curse of dimensionality (Rasmussen and
  Williams 2006).

## Bibliography

- [@rasmussen2006gaussian]
- [@tancik2020fourier]
- [@rahimi2007random]
