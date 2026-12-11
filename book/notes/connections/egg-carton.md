# The egg carton: the squiggly line theorem for a surface

Written on 2 Dec 2026. Every proof below is in
[`lean/SquigglyLine/Theorem/EggCarton.lean`](../../../lean/SquigglyLine/Theorem/EggCarton.lean).
The plan is in [the proposal of 17 Nov 2026](../../proposals/proposal-20261117.md), under
"hyper-egg-cartons", and the work is tracked under "Priority 2: the egg carton model" in
[PROGRESS.md](../../../PROGRESS.md).

**Double descent** for this model, with its phases trained, is on
[its own page](double-descent-egg-carton.md).

## The model

The egg carton has two inputs and one output, so its graph is a surface over the plane. It is
a sum of terms. Each term is a wave across times a wave up:

    z(x, y) = sum over term of
        amplitude[term] * sin(frequency_x[term] * x + phase_x[term])
                        * sin(frequency_y[term] * y + phase_y[term])

The amplitudes and frequencies are chosen. The phases are drawn, each one independently and
uniformly on the circle. One term alone looks like the inside of an egg carton: rows of bumps
and dips. The sine of chapter 1 is the case of one input.

The squiggly line theorem for the sine has three parts: a squeezed sine is **closer** to every
label in its band, **steeper**, and **no better** in expected loss. Here is what carries over.

## No better

### At every input, the output has the same distribution

**Statement.** At any input `(x, y)`, the output of the random egg carton has the distribution of
the same sum with the inputs removed:

    sum over term of amplitude[term] * sin(phase_x[term]) * sin(phase_y[term])

with the phases uniform. Neither the frequencies nor the input appear in it.

**Why.** At a fixed input, each term's angle is `frequency * input + phase`. Adding a fixed
angle to a phase that is uniform on the circle gives a phase that is still uniform on the circle.
The phases are independent, so the whole list of shifted phases has the same distribution as the
list of phases. The sum is the same function of that list.

**Lean:** `egg_carton_output_is_the_base_at_uniform_phases`, and with it
`egg_carton_has_the_same_output_distribution_at_every_input`.

### Squeezing changes no one-point distribution

**Statement.** Squeezing the egg carton sideways by any factor gives the egg carton with every
frequency multiplied by that factor. Its output at any input has the same distribution as the
unsqueezed egg carton's output at any other input.

**Why.** The first part is one line: `frequency * (squeeze * x) = (squeeze * frequency) * x`. The
second is the statement above, twice: both distributions are the sum with the inputs removed,
and the amplitudes are the same.

**So:** by the library's marginal lemma (`equal_marginals_give_equal_expected_loss`), no squeeze
changes the expected loss at any data point.

**Lean:** `squeezing_an_egg_carton_scales_its_frequencies`,
`squeezing_an_egg_carton_changes_no_one_point_distribution`.

## Steeper

### Every egg carton has bounded slope

**Statement.** Measure the distance between two points of the plane as the larger of the
distance across and the distance up. Then every draw of the egg carton changes by at most

    sum over term of |amplitude| * (|frequency_x| + |frequency_y|)

times that distance.

**Why.** For one term, write the change of a product of two sines as the first sine times the
change of the second, plus the second (at the other point) times the change of the first. A sine
is at most 1 in size, and it changes by at most the change of its angle. The angle across changes
by `|frequency_x|` times the distance across, and the angle up by `|frequency_y|` times the
distance up. Add over the terms.

**So:** squeezing by a factor multiplies every frequency by it, and so multiplies the bound by it.

**Lean:** `every_egg_carton_has_bounded_slope`, from
`product_of_sines_changes_by_at_most_the_angle_changes` and `circle_sine_is_a_real_sine`.

### The slope tax

**Statement.** For every draw and every data point, the vertical error is at most
`√(1 + slope_limit²)` times the distance to the nearest point of the surface.

**Why.** It is the library's sandwich (`vertical_error_is_at_most_stretch_times_nearest_distance`)
for any model of bounded slope, applied with the bound above.

**Lean:** `egg_carton_pays_the_slope_tax`.

## Closer

For the sine, "closer" says the sine takes every value of its band within half a wave of every
input. Three parts of it carry over to the surface; the case of no dominant term does not.

### Squeezing divides the reach (proved)

**Statement.** If one draw of the egg carton takes every value of a band within some reach of
every input, the same draw squeezed by a positive factor does so within the reach divided by
the factor.

**Why.** A squeeze is a change of scale of the plane. Squeezing by `s` moves every point of the
plane `s` times closer to every other, so a hit at distance `r` becomes a hit at distance `r / s`.
It is the library's squeeze theorem for any normed input space, used on the plane (with the
larger of the two coordinate distances), together with the fact that a squeeze multiplies every
frequency.

**Lean:** `squeezed_egg_carton_covers_its_band_within_a_shorter_reach`.

### One term covers its band (proved)

**Statement.** With one term, every draw takes every value in `[-|amplitude|, |amplitude|]`
within the larger of a half wave across and a half wave up of every input.

**Why.** Move up until the wave up is at its top (value 1); that costs at most a half wave up.
Now the term is the amplitude times the wave across, so move across until the wave across gives
the label, which costs at most a half wave across. The two moves are in different coordinates,
so the distance (the larger of the two) is at most the larger of the two costs.

**Lean:** `one_term_egg_carton_covers_its_band_within_half_a_wave`.

### One dominant term (proved)

**Statement.** Pick one term, the main term. Let `main` be the size of its amplitude and `others` the sum
of the sizes of all the other amplitudes. Every draw takes every value in `[-(main - others),
main - others]` within the larger of a half wave across and a half wave up of the main term, of every
input. When `main` is not larger than `others` the band is empty and the statement says nothing.

**Why.** Find a point where the main term is at its top and one where it is at its bottom, both with the
same position across and both within a half wave of the input: take the position across from the wave
across, and the two positions up from the wave up, one for each sign. The segment between them is
vertical, so all of it is within the half-wave reach. The other terms move the surface by at most
`others`, so the surface is at least `main - others` at the top end and at most `-(main - others)` at the
bottom end. The surface is continuous (it has a slope limit), so it takes every label between, somewhere
on the segment.

**Lean:** `dominant_term_egg_carton_covers_its_band_within_half_a_wave`. It contains the one-term case in
spirit (with one term, `others` is zero) but the one-term theorem has a smaller proof and stays.

### No dominant term (open, and why a band is not enough)

Without a dominant term no band is guaranteed for every draw. Two equal terms with opposite signs
cancel completely: the surface is flat at zero (the notebook builds such a draw). The question for a
sum with no dominant term has to be about most draws, not every draw, and about a band that depends
on the amplitudes and the phases. This part is open.

## The theorem as one statement

For an egg carton with one dominant term the four claims of the squiggly line theorem hold together
(file [`EggCartonTheorem.lean`](../../../lean/SquigglyLine/Theorem/EggCartonTheorem.lean)). Squeeze the egg
carton by a factor (every frequency multiplied by it). Let `slope_limit` be the slope limit of the
unsqueezed surface and `half_wave` the larger of a half wave across and a half wave up of the main term.
Let the labels of the data lie in the band `[-(main - others), main - others]`.

1. **Distance squeezed.** For every squeeze above zero, every draw and every data point with its label in
   the band, the nearest distance is at least `vertical_error / sqrt(1 + (squeeze * slope_limit)^2)` and
   at most `half_wave / squeeze`. *Why.* The lower bound is the slope tax, with the squeezed slope limit
   `squeeze * slope_limit`. The upper bound is the covering bound, because the squeezed surface covers the
   band within `half_wave / squeeze`.
2. **All the way.** The average nearest distance goes to zero as the squeeze grows. *Why.* It is between
   zero and `half_wave / squeeze`.
3. **Flat loss.** The average loss, for every measurable regression loss, is the same at every squeeze.
   *Why.* A squeeze does not change the output distribution at any input, so the average over the data
   is the same.
4. **A small shift cashes it in.** Any target with values in the band is fitted exactly after moving each
   input by at most `half_wave / squeeze`. *Why.* A surface that covers its band within a reach has, at
   every input, a point within the reach with the target's value.

**Lean:** `squiggly_line_theorem_for_the_egg_carton`. It is the statement of
`squiggly_line_theorem`, with the sine replaced by the egg carton and the frequency by the squeeze, and
its proof is four calls to the lemmas above. Without a dominant term it says nothing, for the reason given
under "No dominant term".

## Any number of inputs

[`HyperEggCarton.lean`](../../../lean/SquigglyLine/Theorem/HyperEggCarton.lean) and
[`HyperEggCartonTheorem.lean`](../../../lean/SquigglyLine/Theorem/HyperEggCartonTheorem.lean) do the same for
any finite set of inputs, called axes. A term is a product of one wave per axis,

    z(point) = sum over term of amplitude[term] * product over axis of
               sin(frequency[term][axis] * point[axis] + phase[term][axis])

with every phase drawn independently and uniformly on the circle. The distance between two points is the
largest distance along one axis. With two axes this is the egg carton above. Every argument above carries
over; only three things change.

- **No better.** The phases are a table, one angle per term and axis, drawn from a product of products of
  the uniform measure. Adding the fixed angles `frequency * input` to every entry keeps that measure, so the
  output has the distribution of the sum with only the phases left.
  **Lean:** `hyper_egg_carton_output_is_the_base_at_uniform_phases`,
  `squeezing_a_hyper_egg_carton_changes_no_one_point_distribution`.
- **Steeper.** A product of numbers that are at most 1 in size changes by at most the sum of the changes of
  its factors (by induction on the axes, one factor at a time:
  `product_of_bounded_numbers_changes_by_at_most_the_sum_of_the_changes`). So one term changes by at most its
  amplitude times the sum over the axes of `|frequency|` times the move along that axis, and each move is at
  most the distance. The slope limit is the sum over the terms of `|amplitude|` times the sum over the axes
  of `|frequency|`.
  **Lean:** `every_hyper_egg_carton_has_bounded_slope`, `hyper_egg_carton_pays_the_slope_tax`.
- **Closer, with one dominant term.** Choose one axis to walk along. On every other axis, move to a point
  where the main term's wave is at its top. On the walk axis, find one point where its wave has the sign of
  the amplitude and one where it has the opposite sign. The segment between the two points is along the walk
  axis, so it is within any reach that is at least the half wave of the main term along every axis. The
  argument then goes on as for two inputs.
  **Lean:** `dominant_term_hyper_egg_carton_covers_its_band`,
  `squeezed_hyper_egg_carton_covers_its_band_within_a_shorter_reach`.

**The theorem as one statement:** `squiggly_line_theorem_for_the_hyper_egg_carton`, with the four claims
of the egg carton theorem. Its `reach` is any number that is at least the half wave of the main term along
every axis.

The notebook checks three inputs (experiment 6; its predictions were committed before the run). Two-sample
KS statistic between two inputs: 0.0028; between squeeze 1 and squeeze 4: 0.0035. The control, with phases
from a quarter of the circle, gives 0.090, above the line of 0.05 but with less margin than in two inputs.
No draw of 10 exceeds its slope limit, and the median slope at squeeze 4 over squeeze 1 is 4.04. With a
dominant term, the worst reach is at most 0.347 of the half-wave bound over 6 draws, the ratio of the worst
reach at squeeze 1 to squeeze 2 is 1.99 on average, and a label above main plus others is never hit. For 120
data points the vertical error is never above the stretch times the nearest distance; the smallest slack is
+0.0920. The measured reach is well below the bound; the notebook does not say why.

## Measured

[`experiments/connections/egg_carton.ipynb`](../../../experiments/connections/egg_carton.ipynb) samples the
random egg carton and searches grids of draws. Its predictions were committed before the first run
(commit `9daf4b6`). The numbers below are from its stored output.

| Claim | Measured |
|---|---|
| No better | Two-sample KS statistic between 200 000 draws at two inputs: 0.0022; between the unsqueezed carton and the 8-fold squeezed one: 0.0034. Control (phases from a quarter of the circle): 0.864. |
| Steeper | No draw of 20 at squeezes 1, 2, 4, 8 exceeds its slope limit; measured slope is 0.29 to 0.64 of the limit. Median slope at squeeze 8 over squeeze 1: 8.00. |
| Closer, three terms, no dominant term | Worst reach at squeeze 1 over worst reach at squeeze 8, mean of 5 draws: 8.09 (the theorem says 8). |
| Closer, dominant term | Amplitudes 2.0, 0.4, 0.5 (band edge 1.1), 10 draws: worst measured reach is at most 0.648 of the half-wave bound of the main term. Ratio of the worst reach at squeeze 1 to squeeze 4, mean: 3.99. A label above main plus others is never hit. Two equal terms of opposite sign give a surface whose largest value on a grid is 3.68e-15. |
| Closer, one term | Worst measured reach is 0.922 of the half-wave bound at most, over 20 draws. A label outside the band is never hit. |
| Slope tax | For 200 data points, vertical error is never above the stretch times the nearest distance; smallest slack +0.0376. |

Figure: [`book/figures/egg-carton-squeeze.png`](../../figures/egg-carton-squeeze.png).

The one-term check uses labels at 98 percent of the amplitude, because a label exactly at the edge of
the band touches the surface only at its peaks and a grid search cannot see that.

## How this meets the squiggly line

The egg carton is the squiggly line with a second input. Two of the theorem's three parts carry
over unchanged: squeezing makes it steeper by the factor and leaves every one-point distribution
as it was. The third, "closer", carries over for one term and under a squeeze; for many terms it is where a surface differs from a line.
