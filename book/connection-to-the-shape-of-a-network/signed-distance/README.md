# Signed distance functions

**Proofs:** [`SignedDistance.lean`](../network-slope/SignedDistance.lean), [`Eikonal.lean`](../the-distance-field/Eikonal.lean), [`Sandwich.lean`](../../the-squiggly-line-theorem/slope/Sandwich.lean), [`SafeSteps.lean`](SafeSteps.lean).
**Experiments:** [`signed_distance.ipynb`](signed_distance.ipynb), with its [predictions](PREDICTIONS-signed-distance.md) and [follow-up predictions](PREDICTIONS-signed-distance-followup.md), and the [predictions for Theorems 7 and 8](PREDICTIONS-signed-distance-proved-theorems.md).
**In the repository:** the longer chapter [The distance field](../the-distance-field/README.md).

> **Why it matters.** A field with a known slope limit lets a ray step forward without passing through
> the surface.
>
> **Where it fits.** The full page behind [The distance field](../the-distance-field/README.md).
> [Capacity and compression](../capacity-and-compression/README.md) is next.

> A shape can be stored as a field: at every point of space, how far away the
> shape is, with a sign for the side. However squiggly the shape, this field
> never changes faster than you move. So a ray can safely step forward by the
> value of the field. A network that has only learned the field roughly must take
> its error off each step first.

**How to read this page.** Section 1 says what a signed distance function is and Section 2
works one out by hand. Sections 3 to 10 give the theorems, each with its plain words, its Lean
statement, the idea of the proof and a picture drawn with numbers. Section 11 trains a small
network. Section 12 says what to do with it, Section 13 how it meets the squiggly line, and
Section 14 proves the statements about the sign, the gradient and a whole trace. If you train an implicit shape model, read
Sections 2, 10 and 12 first.

**Prerequisites.** A **slope limit** `K` means the value changes by at most `K` times the
distance moved (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)). The
**nearest distance** and the **vertical error** are in
[Two distances](../../the-squiggly-line-theorem/two-distances/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (in the
notebook, one seed), **argued**, **recollected** (from the literature, not checked here) or
**open**.

## 1. Two ways to store a line

- **As a height.** For each input `x`, the value `f(x)`. A regression network learns this.
- **As a field.** For each point of the plane, the distance to the nearest point of the line,
  with a plus sign above and a minus sign below. This is a **signed distance function**.
  Networks that learn shapes this way are used in graphics and 3D vision (**recollected**:
  DeepSDF [@park2019deepsdf]).

The word **field** on this page means the distance without the sign. The **height** of a point
`(x, y)` is how far it is straight up or down from the line, `y - f(x)`. Its size is the
vertical error.

In the experiments the line is `y = sin(kx)`: always of height 1, with slope limit `k`.
A larger `k` is a squigglier line.

## 2. An example by hand

Take the line `y = 3x`, so `K = 3`, and the point `(0, 1)`.

- **Height.** The line is 1 below the point. The height is 1.
- **Field.** The nearest point of the line is `(0.3, 0.9)`. The distance is
  `√(0.3² + 0.1²) = √0.1 = 1/√10`, about 0.316. The point is above the line, so the signed
  distance is +0.316.
- **Gradients.** The signed distance is `(y - 3x)/√10`. Its gradient is `(-3, 1)/√10`, of
  length 1. The height `y - 3x` has gradient `(-3, 1)`, of length `√10`, about 3.16.
- **A safe step.** A step of 0.316 from `(0, 1)`, in any direction, cannot cross the line. A
  step of 1 (the height) toward `(0.3, 0.9)` ends at about `(0.95, 0.68)`, below the line.
- **A safe step from the height alone.** `1/√(1 + 3²) = 1/√10`. Here that is the field itself.
- **Sphere tracing straight down.** Step by the field, read it again, step again. From height
  `h` the field is `h/√10`, so the height left is multiplied by `1 - 1/√10`, about 0.684, at each
  step: 1, 0.684, 0.468, 0.320 and so on. It first falls below 0.001 after 19 steps.

![Two panels of the line y = 3x and the point (0, 1). Left: a small circle of radius 0.316, the field, just touches the line, and a dashed circle of radius 1, the height, reaches far across it; an arrow of length 1 toward the nearest point ends at (0.95, 0.68), below the line. Right: steps straight down, each as long as the field, with shrinking circles, the heights left being 0.684 and 0.468.](one-step-and-a-trace-by-hand.png)

The notebook reproduces the field 0.3162 and the 19 steps (**measured**, a check of the
arithmetic).

## 3. Theorem 1: the height overstates the distance, by at most the stretch

**In plain words.** The height `y - f(x)` has the right sign and is zero on the line, so it is
tempting to use it as a signed distance. It is never too small. It is too large by a factor of
at most `√(1 + K²)`, the **stretch**, when the line has slope limit `K`.

```
field  <=  |height|  <=  √(1 + K²) × field
```

This theorem rests on the most others on the page: the sandwich of the chapter
[Slope](../../the-squiggly-line-theorem/slope/README.md) and the fact that the signed distance
has the size of the nearest distance.

```lean
theorem height_overstates_by_at_most_the_stretch
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (data_point : DataPoint Inputs) :
    let vertical_error  := GET_VERTICAL_ERROR model data_point
    let signed_distance := GET_SIGNED_DISTANCE model data_point
    let stretch         := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * |signed_distance| := by
```

*Read aloud:* for a model with a slope limit, the vertical error is at most the root of one
plus the limit squared, times the size of the signed distance.

*Why it is true.* Suppose the line passes close to the point, at some other input. Go back to
the point's own input along the line. Along the way the line climbs or falls at most `K` for
each unit across. So the height is at most the drop plus `K` times the distance across, and
Cauchy–Schwarz turns that into `√(1 + K²)` times the straight distance.

The other side of the sandwich, and the sign:

```lean
theorem height_overstates_the_distance
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let signed_distance := GET_SIGNED_DISTANCE model data_point
    let vertical_error  := GET_VERTICAL_ERROR model data_point
    |signed_distance| ≤ vertical_error := by
```

*Read aloud:* the size of the signed distance is at most the vertical error.

```lean
theorem signed_distance_has_the_size_of_nearest_distance
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let signed_distance  := GET_SIGNED_DISTANCE model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    |signed_distance| = nearest_distance := by
```

*Read aloud:* the signed distance is the nearest distance with a sign.

![Height over field against the slope limit k of sin(kx). The largest ratio measured sits on the bound, the root of one plus k squared, at every k; the median ratio is below it and also grows; the dotted bound for a slope of k over 2 lies below even the median.](height-over-field.png)

**Measured** on 20 000 random points per `k`, `k` = 1, 2, 4, 8. The largest `height / field`
was 1.414, 2.236, 4.123 and 8.062, the bound itself to three decimals. The median was 1.27,
1.86, 2.98 and 4.99. The control, the bound with slope limit `k/2`, was broken by 11 622 to
16 151 of the 20 000 points.

> **Key takeaway.** On a steep shape the height is a bad distance: at slope 8 it can say eight times too much.

## 4. Theorem 2: a safe step from the height alone

**In plain words.** If all you have is the height and a slope limit, step by the height
divided by the stretch. You cannot cross the line.

```lean
theorem safe_step_from_the_height_alone
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {data_point : DataPoint Inputs}
    {other_point : Ambient Inputs}
    (step_is_short :
      dist (EMBED_DATA_POINT data_point) other_point
        < GET_VERTICAL_ERROR model data_point
          / √(1 + (slope_limit : ℝ) ^ 2)) :  -- the sandwich's lower bound
    let line := GET_GRAPH model
    other_point ∉ line := by
```

*Read aloud:* a point closer than the vertical error over the stretch is not on the line.

*Why it is true.* By Theorem 1 the height over the stretch is at most the field, and by
Theorem 4 a step shorter than the field cannot reach the line. Dividing by a bound on the slope
is the usual fix in sphere tracing (**recollected**: Hart 1996 [@hart1996sphere]).

![Share of points from which one step can cross sin(kx), against k. A step as long as the height can cross from 96 to 98 per cent of the points; the height divided by the stretch from none.](one-step-crossing.png)

**Measured** on 3 000 points per `k`, trying 64 directions from each. With the step
`height / √(1 + k²)` (times 0.999) no endpoint was across the line. With the step as long as
the height (the control), 98, 98, 98 and 96 per cent of points had a direction that crossed.

> **Key takeaway.** Divide by the stretch and the height becomes a safe step.

## 5. Theorem 3: the field is never steep

**In plain words.** Move a little, and the distance to the line changes by at most that
little. However squiggly the line, the field has slope limit one.

```lean
theorem distance_field_slope_is_at_most_one
    (model : Model Inputs) :
    let field := GET_DISTANCE_FIELD model
    LipschitzWith 1 field := by  -- one unit of field per unit moved
```

*Read aloud:* the distance field of any model has slope limit one.

*Why it is true.* To reach the line from the second point, go first to the first point and
then to the line from there. So the second distance is at most the first plus the gap. The
argument never looks at the line, only at distances.

The same in two points:

```lean
theorem distance_field_changes_at_most_by_the_distance_moved
    (model : Model Inputs)
    (ambient_point : Ambient Inputs)
    (other_point : Ambient Inputs) :
    let field_value       := GET_DISTANCE_FIELD model ambient_point
    let other_field_value := GET_DISTANCE_FIELD model other_point
    let change_in_field   := |field_value - other_field_value|
    let distance_moved    := dist ambient_point other_point
    change_in_field ≤ distance_moved := by
```

*Read aloud:* the field changes by at most the distance between the two points.

![Largest change per unit moved against k. The height y minus sin(kx) rises from 1.4 to 8.1; the field and the signed distance stay at one.](change-per-unit-moved.png)

**Measured** on 20 000 random pairs per `k`, gaps from 0.001 to 0.5. The largest change of the
field per unit moved was at most 1.00000000 and at least 0.999999 (to the printed figures) at
`k` = 1, 2, 4, 8. The height reached 1.41, 2.24, 4.12 and 8.06. The **signed** distance, with
half the pairs on opposite sides of the line, also stayed at one. That the signed distance of a
continuous line has slope limit one is **proved** in Section 14. The control, a field with a
jump of 0.2 across the line, reached 101. For the field itself this is true by construction:
the computed field is a distance to a sampled line, and any such distance has slope limit one,
so the run checks only the arithmetic.

> **Key takeaway.** The squiggle cannot make the field steep. It goes into where the field is zero and where it creases.

## 6. Theorem 4: sphere tracing is safe

**In plain words.** A step shorter than the field's value cannot reach the line. A program that
looks for where a ray meets a shape can step by the field, read it again, and step again. This
is **sphere tracing** (**recollected**: Hart 1996).

```lean
theorem step_shorter_than_the_field_cannot_reach_the_line
    {ambient_point : Ambient Inputs}
    {other_point : Ambient Inputs}
    (step_is_short :
      dist ambient_point other_point
        < GET_DISTANCE_FIELD model ambient_point) :
    let line := GET_GRAPH model
    other_point ∉ line := by
```

*Read aloud:* a point closer than the field's value is not on the line.

*Why it is true.* If it were on the line, it would be a point of the line nearer than the
nearest one. There is none.

![Left: share of rays that pass through sin(kx) against k; near zero for steps as long as the field and for the height over the stretch, 50 to 97 per cent for steps as long as the height. Right: mean steps per ray; the height over the stretch needs the most, up to 21.](sphere-tracing-rays.png)

**Measured** on 2 000 rays of length 6 per `k`, counting the rays that cross the line (709 to
1 259 of them). Steps of 0.999 times the field passed through on none, and so did the height
over the stretch. Steps as long as the height (the control) passed through on 50, 81, 92 and 97
per cent. The safe steps cost more: at `k` = 8, 11.5 steps per ray with the field and 20.8 with
the height over the stretch.

**The first run of this check failed.** Field steps passed through on 0.08 and 0.16 per cent
of rays at `k` = 4 and 8. All three rays crossed past `x = 8`, where the sampled line that the
field was computed from had ended, while the rays reach `x = 9`. With the line sampled on
`[-12, 12]` the check passed, and the figure and the numbers above are from that second run.
The theorem needs the field of the whole shape.

> **Key takeaway.** With the true field, stepping by it never passes through. With the field of only part of the shape, it can.

## 7. Theorem 5: toward the nearest point the field falls at rate exactly one

**In plain words.** Walk straight toward a nearest point of the line. The field falls by exactly
what you walk. So "slope at most one" cannot be improved, and a longer safe step does not exist:
a full step toward the nearest point lands on the line.

```lean
theorem distance_falls_at_rate_one_toward_the_nearest_point
    (nearest_is_in_set : nearest_point ∈ target_set)
    (nearest_is_closest :
      Metric.infDist start_point target_set = dist start_point nearest_point)
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let walked_point    :=
      start_point + fraction • (nearest_point - start_point)
    let distance_now    := Metric.infDist walked_point target_set
    let distance_before := Metric.infDist start_point target_set
    let fraction_ahead  := 1 - fraction  -- the part of the path still to walk
    distance_now = fraction_ahead * distance_before := by
```

*Read aloud:* a fraction of the way to a nearest point, the distance left is the fraction still
ahead times the distance at the start.

*Why it is true.* The nearest point is still there, so the new distance is at most the part of
the way still ahead. By Theorem 3 the field cannot fall faster than one per unit walked, so it
is at least that. The two bounds meet.

For the squiggly line, and as a statement about the fall:

```lean
theorem distance_field_falls_at_rate_one_toward_the_line
    {start_point nearest_point : Ambient Inputs}
    (nearest_is_on_line : nearest_point ∈ GET_GRAPH model)
    (nearest_is_closest :
      GET_DISTANCE_FIELD model start_point = dist start_point nearest_point)
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let walked_point   :=
      start_point + fraction • (nearest_point - start_point)
    let field_now      := GET_DISTANCE_FIELD model walked_point
    let field_before   := GET_DISTANCE_FIELD model start_point
    let fraction_ahead := 1 - fraction  -- the part of the path still to walk
    field_now = fraction_ahead * field_before := by
```

```lean
theorem fall_in_distance_equals_length_walked
    (nearest_is_in_set : nearest_point ∈ target_set)
    (nearest_is_closest :
      Metric.infDist start_point target_set = dist start_point nearest_point)
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let walked_point    :=
      start_point + fraction • (nearest_point - start_point)
    let distance_before := Metric.infDist start_point target_set
    let distance_now    := Metric.infDist walked_point target_set
    let fall            := distance_before - distance_now
    let length_walked   := dist start_point walked_point
    fall = length_walked := by
```

No slope limit below one holds, and in the plane a nearest point always exists for a closed set:

```lean
theorem slope_of_distance_cannot_be_less_than_one
    (nearest_is_in_set : nearest_point ∈ target_set)
    (nearest_is_closest :
      Metric.infDist start_point target_set = dist start_point nearest_point)
    (start_is_off_set : 0 < dist start_point nearest_point)
    {slope_limit : SlopeLimit}
    (slope_limit_lt_one : slope_limit < 1) :
    let is_lipschitz := LipschitzWith slope_limit
      (fun point => Metric.infDist point target_set)
    ¬ is_lipschitz := by
```

```lean
theorem every_point_has_a_nearest_point_with_rate_one [ProperSpace Space]
    (set_is_closed : IsClosed target_set)
    (set_is_nonempty : target_set.Nonempty)
    (start_point : Space) :
    let falls_at_unit_rate := fun (nearest_point : Space) (fraction : ℝ) =>
      Metric.infDist (start_point + fraction • (nearest_point - start_point))
          target_set
        = (1 - fraction) * Metric.infDist start_point target_set
    ∃ nearest_point ∈ target_set, ∀ fraction : ℝ, 0 ≤ fraction →
      fraction ≤ 1 → falls_at_unit_rate nearest_point fraction := by
```

*Read aloud:* in such a space every point has a nearest point, and on the way to it the distance
falls at rate one.

![Two scatter plots of the field after walking against (1 minus t) times the field at the start, for sin(4x). Walking toward the nearest point every dot is on the diagonal. Walking toward the point straight above or below, most dots are below it.](walk-toward-the-nearest-point.png)

**Measured** on 3 000 walks per `k`: toward the nearest point the field matched the rule to
`4.4e-16`. Toward the point straight above or below (the control) it was off by more than 0.001
in 70 to 82 per cent of walks. The first of these is true by construction (the walk heads for
the very point the field was computed from), so it checks only the arithmetic.

> **Key takeaway.** The field changes at rate exactly one along the way in, however steep the line is.

## 8. Theorem 6: the field is zero exactly on the line

**In plain words.** For a continuous line, the field is zero on the line and nowhere else. So
the field stores the whole line and loses nothing.

```lean
theorem distance_field_is_zero_exactly_on_the_line
    (model_is_continuous : Continuous model)
    (ambient_point : Ambient Inputs) :
    let field_value     := GET_DISTANCE_FIELD model ambient_point
    let line            := GET_GRAPH model
    let field_is_zero   := field_value = 0
    let is_on_the_line  := ambient_point ∈ line
    field_is_zero ↔ is_on_the_line := by
```

*Read aloud:* the field is zero if and only if the point is on the line.

*Why it is true.* The graph of a continuous function is closed. For a closed set, the points at
distance zero are exactly its own points.

![The field against the height above the line at x = 0.2 for k = 1, 4 and 8. Each curve touches zero only at height 0; the k = 8 curve is bent below the line.](field-across-the-line.png)

**Measured** on 5 000 points of `sin(kx)` per `k`: the computed field was at most `1.3e-8`.
The control, the same points moved up by 0.01, had a field of at least 0.0012.

> **Key takeaway.** Nothing is lost by storing the field: its zeros are the line.

## 9. Theorem 7: any score with a slope limit gives a safe step

**In plain words.** Take any score that is zero on the surface and changes by at most `L` per
unit moved (its **Lipschitz constant**, the slope limit). Then the surface is at least
`|score| / L` away, so a shorter step cannot land on it. The score need not be a distance.

```lean
theorem surface_is_at_least_score_over_slope_away
    {score : Points → ℝ}
    {slope : ℝ}
    (slope_pos : 0 < slope)
    (score_has_slope :
      ∀ point other_point,
        |score point - score other_point| ≤ slope * dist point other_point)
    {surface : Set Points}
    (score_is_zero_on_the_surface : ∀ surface_point ∈ surface, score surface_point = 0)
    (point : Points)
    {surface_point : Points}
    (surface_point_on_surface : surface_point ∈ surface) :
    let safe_step := |score point| / slope
    safe_step ≤ dist point surface_point := by
```

*Read aloud:* every point of the surface is at least the size of the score, divided by the
slope limit, from the point.

```lean
theorem a_step_shorter_than_score_over_slope_misses_the_surface
    {score : Points → ℝ}
    {slope : ℝ}
    (slope_pos : 0 < slope)
    (score_has_slope :
      ∀ point other_point,
        |score point - score other_point| ≤ slope * dist point other_point)
    {surface : Set Points}
    (score_is_zero_on_the_surface : ∀ surface_point ∈ surface, score surface_point = 0)
    {point landing_point : Points}
    (step_is_short : dist point landing_point < |score point| / slope) :
    landing_point ∉ surface := by
```

*Read aloud:* a point closer than the size of the score over the slope limit is not on the
surface.

*Why it is true.* Going from the point to a point of the surface changes the score from its
value to zero. A score that changes by at most `L` per unit needs at least `|score| / L`
units for that. The second statement is the first read the other way round.

![Share of points from which one step can cross the surface, against the claimed slope limit as a multiple of the true one, for an ellipse score and the height y minus sin(4x). Both curves are at zero from 1 upwards and rise as the claimed limit falls below 1.](score-over-slope.png)

**Measured** on 3 000 points for each of two scores that are not distances:
`tanh(3 (√(x²/4 + y²) - 1))`, zero on an ellipse, with `L = 3`, and `y - sin(4x)` with
`L = √17`. The distance to the surface was never below `|score| / L` (within `1e-6`), and no
step that long crossed. With `L/2` claimed instead (the control), 42 per cent (ellipse) and 76 per cent (height) of points could
cross.

> **Key takeaway.** A slope limit turns any zero-on-the-surface score into a safe step: divide by it.

## 10. Theorem 8: a learned distance is safe with its error taken off

**In plain words.** A network gives a distance that is slightly wrong. If it is within `error`
of the true distance at a point, a step shorter than the learned value minus `error` misses the
surface.

```lean
theorem a_step_shorter_than_the_learned_distance_less_its_error_misses_the_surface
    {surface : Set Points}
    {learned_distance error : ℝ}
    {point landing_point : Points}
    (learned_distance_is_close :
      |learned_distance - Metric.infDist point surface| ≤ error)
    (step_is_short : dist point landing_point < learned_distance - error) :
    landing_point ∉ surface := by
```

*Read aloud:* a point closer than the learned distance less the error bound is not on the
surface.

*Why it is true.* The true distance is at least the learned value less the error. So the step
is shorter than the true distance, and no point of the surface is that close.

The theorem needs the bound to hold at the point. A bound measured on samples is not a proof
that it holds everywhere, and a bound measured in one region says nothing outside it.

![Share of points from which one step can cross sin(4x), against the margin taken off the learned distance. It is high with no margin, falls as the margin grows and reaches zero by the largest error e; vertical lines mark the median error and e.](margin-against-crossing.png)

**Measured** on the network of Section 11 fitted to distances at `k` = 4. The bound `e` =
0.046 is the largest error on 400 000 points of the box. None of 3 000 fresh points had a
larger error, and none of them could cross with steps `|g| - e`. On 1 015 rays that end at the
box edge, none passed through. The controls: with no margin 47 per cent of points could
cross, and with the median error (0.0035) as margin 20 per cent still could.

> **Key takeaway.** Trace a learned field with its error as a margin, not with full steps.

## 11. A network that learns the field

A signed distance has a gradient of length 1 wherever it has a gradient (the **eikonal
equation**, `|∇s| = 1`). That the distance to a closed set has a gradient of length 1 where it
has one, off the set, is **proved** in Section 14. **Measured** by central
differences on 20 000 points per `k`: the gradient of the signed distance had length within
0.01 of 1 at 99.99 per cent of points or more. For the height (the control) that share was 9,
5, 2 and 1 per cent. The share for the signed distance is expected of any computed distance to
a sampled line, so it tests the arithmetic more than the equation.

![Histograms of the length of the gradient for k = 4. The signed distance puts all but a few of 20 000 points at length 1; the height spreads them from 1 to 4.1.](gradient-length.png)

Training uses this as a penalty, `(|∇g| - 1)²` averaged over random points, the **eikonal
loss**. With it a network can learn from points on the surface and their normals, without any
distances (**recollected**: sine networks are trained this way in [@sitzmann2020implicit]).

The networks below have three layers of 64 softplus units, trained for 4 000 steps on a CPU,
one seed. All numbers are **measured**.

### Is a field easier to learn than a height?

The first draft of this page argued that it might be, since the height of a squiggly line is
steep and its field is not. **The prediction failed.**

![Left: relative error of a network fitting the height and fitting the signed distance, against k. The field's error is larger at k = 1, 2 and 4 and slightly smaller at k = 8. Right: vertical and nearest errors of the fitted zero set; the field's are larger at every k.](learning-a-height-or-a-field.png)

| `k` | height: error | field: error | height: vertical / nearest | field: vertical / nearest |
|---|---|---|---|---|
| 1 | 0.0015 | 0.0028 | 0.0015 / 0.0013 | 0.0017 / 0.0014 |
| 2 | 0.0026 | 0.0060 | 0.0029 / 0.0020 | 0.0034 / 0.0023 |
| 4 | 0.0058 | 0.0121 | 0.0062 / 0.0029 | 0.0105 / 0.0047 |
| 8 | 0.0298 | 0.0257 | 0.0247 / 0.0081 | 0.0363 / 0.0087 |

*Error* is the root mean square error divided by the spread of the target. *Vertical* and
*nearest* are how far the network's zero set is from the line, straight up or down and by the
shortest way. Lower is better in every column.

The prediction was that the field's error would be at most 0.8 times the height's at `k` = 4
and 8. It was 2.1 times and 0.86 times. The field is gentle, but it has creases, and a guess
(**argued**, not tested) is that at these sizes the creases cost more than the steepness. Other networks, sizes or losses were not
tried (**open**).

### What the eikonal term did

![Left: mean distance of the gradient length from 1, for four training runs at k = 4: distances 0.077, distances plus eikonal 0.051, line and normals plus eikonal 0.098, line and normals only 0.54. Right: vertical and nearest errors of the zero set on a log scale: about 0.01 with distances, 0.025 with distances plus eikonal, about 0.0001 with line and normals.](eikonal-term.png)

| run, `k` = 4 | mean `||∇g| - 1|` | field error | zero set: vertical / nearest |
|---|---|---|---|
| distances | 0.077 | 0.012 | 0.0105 / 0.0047 |
| distances + eikonal (weight 0.1) | 0.051 | 0.052 | 0.0245 / 0.0097 |
| line and normals + eikonal | 0.098 | 0.12 | 0.00012 / 0.00005 |
| line and normals only | 0.54 | 0.58 | 0.00013 / 0.00005 |

- **With distances, the term did not pay.** The prediction that it would halve the gradient
  error **failed**: 0.077 to 0.051. The field error rose four times and the zero set moved
  about twice as far off.
- **Without distances, the term is what makes a field.** Points and normals alone fix the zero
  set very well, but the values away from it are not distances: the gradient error was 0.54
  without the term and 0.098 with it (prediction: at least 3 times, held).

## 12. What to do with it

For someone who trains an implicit shape model or renders one.

- **With an exact distance, step by all of it.** (Theorems 4 and 5.) No shorter
  step is needed (**proved**). That no longer one is safe in general is **argued** from Theorem 5.
- **With a height or other residual and a slope limit `K`, step by the value over
  `√(1 + K²)`.** (**proved** for the height above a graph, Theorem 2.) For any score `g`
  with slope limit `L` that is zero on the surface, step by less than `|g|/L`
  (**proved**, Theorem 7).
- **Do not step a learned field by its full value.** (**measured**, `k` = 4.) The network
  fitted to distances had a median error of 0.0035, and full steps still passed through on
  40 per cent of the rays that cross inside the training box, and on 47 per cent when rays
  could leave it.
- **Subtract an error margin, and keep rays inside the region where you measured it.**
  (**proved** that this is safe where the error bound holds, Theorem 8; that the bound holds is
  **measured**.) With the margin 0.035, the 99.9th percentile of the error in the box, rays
  allowed to leave the box passed through on 6.0 per cent: the prediction of at most 0.1 per
  cent **failed**. A second run, with its
  prediction written first, ended each ray where it left the box: full steps passed through on
  40 per cent of 1 015 rays and steps minus the margin on none (held). The price is that a ray stops short, about one margin from the
  surface; finish it with another method if you need the exact hit.
- **Use the eikonal term when you have no distances. Test it when you do.** (**measured**, one
  seed, one weight.)
- **Do not switch from heights to distances expecting an easier fit.** (**measured**, the
  table above.)
- **Compute your distance labels from the whole shape.** (**measured**.) A field built from a
  shape that was cut off is too large beyond the cut, and tracing it passes through.
- **Report the vertical error beside the distance** if your loss is a height, since the loss
  sees only the vertical one.

![Two bar charts of sphere tracing a network's field at k = 4, inside its training box. Left: share of rays passing through, 0.40 for full steps and 0 for steps minus the margin. Right: median true distance left where the ray stopped, 0.0036 with full steps and 0.035 with the margin.](tracing-a-learned-field.png)

## 13. How this meets the squiggly line

**The theorem's distance is the field, read at the data.**

```lean
theorem nearest_distance_equals_distance_field_at_the_data
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let field_value      :=
      GET_DISTANCE_FIELD model (EMBED_DATA_POINT data_point)
    nearest_distance = field_value :=
  rfl
```

So the conjecture's loss is the mean size of the field at the data. This project has been about
signed distance functions from the start, without the sign.

**The tube is a level set.** The tube of radius `r` round the line, used in
[`Coverage.lean`](../../the-squiggly-line-theorem/nearness/Coverage.lean), is where the field is
below `r`:

```lean
theorem tube_is_where_the_field_is_less_than_radius
    (model : Model Inputs)
    (ambient_point : Ambient Inputs)
    (radius : ℝ) :
    let field_value      := GET_DISTANCE_FIELD model ambient_point
    let tube             := Metric.thickening radius (GET_GRAPH model)
    let field_is_below   := field_value < radius
    let is_in_the_tube   := ambient_point ∈ tube
    field_is_below ↔ is_in_the_tube := by
```

**A squigglier line has a field that is small in more of space.** For sines, that the average
nearest distance goes to zero as the frequency grows is part of the theorem in the chapter
[The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) (**proved** there,
for labels inside the band of the sine). Here it is **measured** over a box:

![Share of the box within 0.1 of sin(kx), against k from 1 to 16. The share by field rises from 0.06 to 0.44; the share by height stays at 0.05.](space-near-the-line.png)

On 200 000 random points the share with field below 0.1 was 0.061, 0.082, 0.137, 0.254 and
0.437 at `k` = 1, 2, 4, 8, 16. The share with height below 0.1 stayed at 0.050 to 0.051: a
loss on the height does not see the squiggle.

## 14. The sign, the gradient and the whole trace

The theorems of this section are in [`SignedField.lean`](SignedField.lean). All are **proved**.

**The signed distance has slope limit one**, for a continuous model. The signed field is the distance with the
sign of the height `y - model(x)`.

```lean
theorem the_signed_field_slope_is_at_most_one
    {model : Model Inputs}
    (model_is_continuous : Continuous model) :
    let signed_field := GET_SIGNED_FIELD model
    LipschitzWith 1 signed_field := by
```

It is true because two points on the same side differ as their distances do, and between two points on
opposite sides the segment crosses the line, where both distances can be measured from the crossing. Toward a
nearest point the rate is exactly one (the picture under Theorem 3 has the signed distance staying at one):

```lean
theorem the_signed_field_slope_is_exactly_one_toward_a_nearest_point
    (model : Model Inputs)
    (point nearest : Ambient Inputs)
    (nearest_is_on_the_line : nearest ∈ GET_GRAPH model)
    (nearest_is_nearest : GET_DISTANCE_FIELD model point = dist point nearest)
    (point_is_off_the_line :
      (WithLp.ofLp point).2 - model (WithLp.ofLp point).1 ≠ 0) :
    let change := |GET_SIGNED_FIELD model point - GET_SIGNED_FIELD model nearest|
    change = dist point nearest := by
```

**Where the distance to a closed set has a gradient off the set, the gradient has length one.** On the set the
gradient, where it exists, is zero, so "length one everywhere it exists" would be false. The
histogram of Section 11 shows the lengths measured on a sine.

```lean
theorem the_gradient_of_a_distance_field_has_length_one_off_the_set
    [ProperSpace Space]
    {surface : Set Space}
    (surface_is_closed : IsClosed surface)
    (surface_is_not_empty : surface.Nonempty)
    {point : Space}
    (point_is_off_the_surface : point ∉ surface)
    (field_is_differentiable :
      DifferentiableAt ℝ (fun x => Metric.infDist x surface) point) :
    let steepness := ‖∇ (fun x => Metric.infDist x surface) point‖
    steepness = 1 := by
```

```lean
theorem the_gradient_of_a_distance_field_is_zero_on_the_set
    {surface : Set Space}
    {point : Space}
    (point_is_on_the_surface : point ∈ surface) :
    let derivative := fderiv ℝ (fun x => Metric.infDist x surface) point
    derivative = 0 := by
```

It is true because the field changes by at most the distance moved, and toward a nearest point by exactly that
much; on the set the field is at its smallest.

**A full step against the gradient lands on the nearest point.**

```lean
theorem a_full_step_against_the_gradient_lands_on_the_nearest_point
    {surface : Set Space}
    {point nearest : Space}
    (nearest_is_on_the_surface : nearest ∈ surface)
    (nearest_is_nearest : Metric.infDist point surface = dist point nearest)
    (point_is_not_the_nearest : point ≠ nearest)
    (field_is_differentiable :
      DifferentiableAt ℝ (fun x => Metric.infDist x surface) point) :
    let gradient_at_point := ∇ (fun x => Metric.infDist x surface) point
    let landing_point := point - Metric.infDist point surface • gradient_at_point
    landing_point = nearest := by
```

It is true because a unit gradient that loses distance at rate one along a direction must point exactly against it.
The left panel of the figure in Section 2 draws such a step for the line `y = 3x`.

**A traced ray never passes a hit, and if the ray does hit, the trace converges to the first hit.**

```lean
theorem a_sphere_traced_ray_never_passes_a_hit
    {surface : Set Points}
    {ray : ℝ → Points}
    (ray_has_unit_speed : LipschitzWith 1 ray)
    {travelled : ℕ → ℝ}
    (starts_at_zero : travelled 0 = 0)
    (steps_by_the_field : ∀ n,
      travelled (n + 1) = travelled n + Metric.infDist (ray (travelled n)) surface)
    {hit : ℝ}
    (hit_is_ahead : 0 ≤ hit)
    (ray_hits : ray hit ∈ surface) :
    ∀ n, travelled n ≤ hit := by
```

```lean
theorem a_sphere_traced_ray_ends_on_the_first_hit
    {surface : Set Points}
    (surface_is_closed : IsClosed surface)
    {ray : ℝ → Points}
    (ray_has_unit_speed : LipschitzWith 1 ray)
    {travelled : ℕ → ℝ}
    (starts_at_zero : travelled 0 = 0)
    (steps_by_the_field : ∀ n,
      travelled (n + 1) = travelled n + Metric.infDist (ray (travelled n)) surface)
    {some_hit : ℝ}
    (hit_is_ahead : 0 ≤ some_hit)
    (ray_hits : ray some_hit ∈ surface) :
    ∃ first_hit,
      Filter.Tendsto travelled Filter.atTop (nhds first_hit)
        ∧ ray first_hit ∈ surface
        ∧ ∀ hit, 0 ≤ hit → ray hit ∈ surface → first_hit ≤ hit := by
```

It is true because each step is at most the distance to the line, so it cannot jump over a point of the line,
and a limit short of the line would still leave a step of positive size.

![Log plot of the distance along the ray still to go to the first hit, against the step number, for four rays. Each curve falls, then levels off between a millionth and a hundred thousandth, the spacing of the search that located the hit, and none crosses zero.](a-trace-closes-on-the-first-hit.png)

**Measured** (the section on the signed field in [`signed_distance.ipynb`](signed_distance.ipynb), one seed): over
4,000 pairs the signed field changed by at most 0.999999 per unit moved, none of 40 traces passed its first hit,
and after 200 steps each was within `1.0 × 10⁻⁵` of it. Predictions in
[`PREDICTIONS-signed-distance-signed-field.md`](PREDICTIONS-signed-distance-signed-field.md), all held, after one
change of procedure recorded there. They are checks that the code matches the theorems, not evidence for them.

> **Key takeaway.** The sign costs nothing: the signed field is as gentle as the distance, and tracing it cannot jump past the surface.

## What is not shown

- **Where the field has a gradient at all.** The length of the gradient is **proved** where it exists. How
  large the set of points without one is, is not stated in Lean.
- **Closed shapes.** The line here is the graph of a function. A closed surface needs another
  rule for the sign. The statements without a sign that are about any set (Theorem 5) do not
  care.
- **Bounding a network's error or slope limit.** Theorems 7 and 8 take the bound as given. Here
  the error bound of a network is only **measured** on samples, so the safety of a trace with it
  is as good as the samples. A network's score that is not zero exactly on the surface is not
  covered by Theorem 7.
- **The slope limit of the height.** That `y - model(x)` has slope limit `√(1 + K²)` as a score
  in the plane is not stated in Lean. Theorem 2 gives the safe step for it directly.
- **No rule can safely step further than the field.** Not stated in Lean.
- **A ray that never hits.** The trace theorem assumes the ray meets the surface somewhere ahead.
- **That networks learn fields more easily.** The one test made here went against it for
  `k` ≤ 4.
- **Three dimensions, and any real shape data.** Everything measured is a curve in the plane,
  one seed.

## Run it yourself

From the repository root, on a CPU (about ten minutes on a shared machine):

```bash
python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/signed-distance/signed_distance.ipynb
```

The notebook needs PyTorch. Its results are saved in
[`signed_distance_results.json`](signed_distance_results.json).

## Check yourself

1. A line has slope at most 5 and a point is 2 above it. What step is safe?
2. The field at a point is 0.8. You walk a quarter of the way to the nearest point. What is the
   field now?
3. Your network's field is wrong by at most 0.02 everywhere a ray goes, and it reads 0.3. What
   step is safe?
4. Can the distance field of a curve have a slope limit of 0.5?
5. A score is zero on a surface, has Lipschitz constant 4 and reads 0.6 at a point. How long may
   a step be?

**Answers.** (1) `2/√(1 + 25) = 2/√26`, about 0.39 (Theorem 2). (2) `0.75 × 0.8 = 0.6`, having
walked 0.2 (Theorem 5). (3) The true field is at least `0.3 - 0.02 = 0.28`, so any step shorter
than 0.28 is safe (**proved**, Theorem 8; the bound on the error must hold, not just on
average). (4) No, if some point off the curve has a nearest point on it (Theorem 5's
companion).
(5) Any step shorter than `0.6 / 4 = 0.15` (Theorem 7).

## Key takeaways

- **Theorem 1.** The height is at least the distance and at most `√(1 + K²)` times it.
- **Theorem 2.** The height divided by that stretch is a safe step.
- **Theorem 3.** The field of any line has slope limit one.
- **Theorem 4.** A step shorter than the field cannot reach the line.
- **Theorem 5.** Toward the nearest point the field falls by exactly what you walk.
- **Theorem 6.** The field of a continuous line is zero exactly on the line.
- **Theorem 7.** A score with slope limit `L`, zero on the surface, allows a step of less than `|score| / L`.
- **Theorem 8.** A learned distance within `error` allows a step of less than the value minus `error`.
- **Section 14.** The signed field has slope limit one, its gradient has length one where it
  exists off the set, and a traced ray that has a hit ahead converges to the first one.
- **In practice.** A learned field is not a field. Take a margin off each step, and measure the
  margin where the rays go.

## Our contributions

Three failed predictions on this page are original findings of its own runs; the theorems
are known.

- **Negative result.** A network fitting the signed distance was predicted to have at most 0.8
  times the error of one fitting the height, for `sin(kx)` at `k` = 4 and 8. It had 2.1 times
  and 0.86 times (one seed). **failed**.
- **Negative result.** With distance labels, the eikonal term was predicted to halve the
  error in the gradient length. It went from 0.077 to 0.051, and the field error rose four
  times (one seed). **failed**.
- **Negative result.** Tracing a learned field with the 99.9th percentile of its error as a
  margin was predicted to pass through on at most 0.1 per cent of rays. With rays allowed to
  leave the training box it was 6.0 per cent (one seed). **failed**.
- **New proof in Lean.** The distance to a set falls at rate one towards a nearest point, and
  a score with a Lipschitz constant gives a safe step; the proofs checked by Lean
  (`distance_falls_at_rate_one_toward_the_nearest_point`,
  `a_step_shorter_than_score_over_slope_misses_the_surface`) were written for this book.
  **proved**.
- **New proof in Lean.** The signed distance has slope limit one, the gradient of a distance field has length
  one where it exists off the set and is zero on it, and a sphere-traced ray never passes the first hit; the
  proofs checked by Lean (`the_signed_field_slope_is_at_most_one`,
  `the_gradient_of_a_distance_field_has_length_one_off_the_set`, `a_sphere_traced_ray_never_passes_a_hit`) were
  written for this book. **proved**.
- **Known.** Signed distance functions and their learning by networks (Park and others 2019,
  DeepSDF), with the eikonal loss [@sitzmann2020implicit].
- **Known.** Sphere tracing and the Lipschitz bound on a safe step (Hart 1996).

## Bibliography

- [@park2019deepsdf]
- [@sitzmann2020implicit]
- [@hart1996sphere]
