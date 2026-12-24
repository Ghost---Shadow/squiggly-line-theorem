# Neighbours

**In the repository:**
[`Neighbours.lean`](Neighbours.lean),
note [`README.md`](../nearness-in-use/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md), [Averages](../../a-map/averages/README.md) and [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).

> **Why it matters.** Copying the nearest label, grouping points and contrastive learning all rest on
> distance, the book's own measure.
>
> **Where it fits.** A fundamental on nearness, using the chapter on
> [Nearness](../../the-squiggly-line-theorem/nearness/README.md). [Nearness in use: neighbours, k-means,
> contrastive learning](../nearness-in-use/README.md) has it in full.

## Preliminaries

You need these words first:

- label: the true value attached to a training input;
- distance to the [nearest](../../front-and-back-matter/preliminaries/README.md#nearest-distance-and-vertical-error) training input;
- [slope](../../front-and-back-matter/preliminaries/README.md#slope) and slope limit: how much the output changes for each unit the input moves,
  and a number that change never passes. See the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md) for the bound it gives;
- softmax: scores turned into shares that add to one. See the chapter
  [Attention](../../fundamentals-attention/attention/README.md).

## The idea

Three common methods use nothing but the distance between points.

- To label a new input, **copy the label of the nearest training
  input**. This is nearest neighbours.
- To group points, **put each point with its nearest centre**, then move
  each centre to the middle of its points, and repeat. This is k-means.
- To teach a model which pairs belong together, **score each pair by how
  close it is**. This is contrastive learning.

The theorem of this project is about the distance from the data to a
line. These methods use that distance directly. So they are the place
where the squiggly line meets everyday machine learning most plainly.

> Copying the nearest label is wrong by at most slope times distance.
> A k-means step never raises its cost. A contrastive score is a score by
> distance.

## An example you can do by hand

**Nearest neighbours.** The truth is `model(x) = 2x`, which has slope 2, two units of output per
unit of input. The training inputs are 1, 4 and 6, and the query is 3, all positions on the input
axis. The nearest
training input is 4, at distance 1 on that axis. Copying its label says
`model(4) = 8`, but the truth at 3 is 6, both heights on the output axis. The error is a height of 2,
and the bound is `slope × distance = 2 × 1 = 2`. A line meets the bound exactly.

**k-means.** The points are at 0, 2, 7 and 9 on a line, with two centres at 0 and 10. A cost is a sum
of squared distances on that line.
Suppose the points 7 and 9 were both given the centre 0. The cost, the
sum of squared distances, is `0 + 4 + 49 + 81 = 134`. Give every point its
nearest centre: 7 and 9 move to the centre 10. The cost is
`0 + 4 + 9 + 1 = 14`. Now move each centre to the mean of its points. The
points 0 and 2 have mean 1, and the points 7 and 9 have mean 8. The cost
is `1 + 1 + 1 + 1 = 4`. The cost went 134, 14, 4. It did not rise.

![Diagram of the nearest-neighbour and k-means examples, a schematic drawn by a script from the chapter's numbers. Top: the truth 2 times input with training inputs 1, 4 and 6 and the query 3, whose nearest neighbour 4 gives the label 8 against the truth 6, an error of 2 equal to slope 2 times distance 1. Below: the points 0, 2, 7 and 9 with centres at 0 and 10, whose cost goes 134, then 14 after each point takes its nearest centre, then 4 after each centre moves to the mean of its points.](../../fundamentals-convolution/convolution/diagram-nearest-and-kmeans.png)

*Diagram of the examples above, drawn from their numbers by `book/fundamentals-convolution/convolution/diagrams.ipynb`; it is a schematic, not a measurement. At the top, the red ring (the copied label) is 2 above the orange dot (the truth), exactly slope times distance. Below, the arcs join each point to its centre and shorten at each step: the cost does not rise.*

**Contrastive scores.** Take two vectors of length one in the plane: the
query `(1, 0)` and the keys `(1, 0)` and `(0, 1)`. The coordinates, the dot products, the
temperature and the shares have no unit. The dot products are
1 and 0. The squared distances are 0 and 2. Check the rule
`dot product = 1 − squared distance / 2`: `1 − 0 = 1`, and `1 − 1 = 0`.
At temperature 1, the softmax over dot products gives the first key
`e / (e + 1)`, about 0.731. The softmax over minus half the squared
distance has scores 0 and −1, and gives it `1 / (1 + e⁻¹)`, also about
0.731.

## The statement

```lean
/-- **Nearest neighbours.** If the truth `model` has slope at most
`slope_limit`, then copying the label of the nearest training input
`inputs nearest` is wrong by at most `slope_limit` times the distance from the
query to any training input, and so to the nearest. -/
theorem nearest_neighbour_error_is_at_most_slope_times_distance
    {model : Model Space}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (query : Space)
    (inputs : Examples → Space)
    {nearest : Examples}
    (nearest_is_nearest :
      ∀ other, dist query (inputs nearest) ≤ dist query (inputs other))
    (other : Examples) :
    let copy_error := |model query - model (inputs nearest)|
    let bound      := slope_limit * dist query (inputs other)
    copy_error ≤ bound := by
```

*Read aloud:* if the truth has slope at most `slope_limit`, then the
error of copying the nearest training label is at most `slope_limit`
times the distance from the query to any training input.

`LipschitzWith slope_limit model` is the slope condition of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md).
Taking `other` to be the nearest itself gives the tightest bound.

```lean
/-- **k-means, second half.** For the points of one cluster, no centre has a
lower cost than their mean. -/
theorem mean_is_the_best_centre_of_a_cluster [Nonempty Examples]
    (points : Examples → Space)
    (other_centre : Space) :
    let mean :=
      GET_WEIGHTED_MEAN (fun _ => (Fintype.card Examples : ℝ)⁻¹) points  -- equal shares: 1 / count
    let mean_cost  := ∑ i, ‖points i - mean‖ ^ 2
    let other_cost := ∑ i, ‖points i - other_centre‖ ^ 2
    mean_cost ≤ other_cost := by
```

*Read aloud:* for the points of one cluster, the mean has a cost no
higher than any other centre.

`GET_WEIGHTED_MEAN` is the weighted average of the chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md), here with
equal shares of one over the count. The double bars `‖ ‖` are length.

```lean
/-- **Contrastive learning scores by nearness.** For vectors of length one, the
softmax over cosine similarity at temperature `temperature` is the softmax over
minus the squared distance, divided by `2 * temperature`. -/
theorem softmax_of_cosine_equals_softmax_of_distance_for_unit_vectors
    {query : Space}
    {keys : Examples → Space}
    (query_is_unit : ‖query‖ = 1)
    (keys_are_unit : ∀ i, ‖keys i‖ = 1)
    (temperature : ℝ) :
    let cosine_shares :=
      APPLY_SOFTMAX (fun i => inner ℝ query (keys i) / temperature)
    let distance_shares :=
      APPLY_SOFTMAX fun i => -‖query - keys i‖ ^ 2 / (2 * temperature)
    cosine_shares = distance_shares := by
```

*Read aloud:* for vectors of length one, the shares from a softmax over
dot products equal the shares from a softmax over minus squared distance
divided by twice the temperature.

`inner ℝ query (keys i)` is the dot product. For vectors of length one it
is the cosine similarity.

The other results of the file are named here. `reassigning_points_does_not_raise_the_cost` is the
first half of a k-means step: moving every point to a no-further centre
does not raise the cost. `softmax_ignores_a_constant_added_to_every_score` says adding the same number
to every score changes no share. `overlap_of_unit_vectors_equals_one_minus_half_squared_distance` says that for
vectors of length one the dot product is one minus half the squared
distance.

## Why it is true

**Nearest neighbours.** The truth moves by at most slope times distance
between the query and the nearest input. That is the slope condition
used once. The nearest input is no further away than any other, so the
distance can be swapped for the distance to any training input.

The next figure is **measured** on random truths of known slope limit, with
the **proved** bound drawn as a line. On the left, the regions are the sets of
points that share a nearest training input. On the right, every point lies under
the green line. The dashed grey line is a control with half the slope limit,
and some points cross it.

![Left, nearest-neighbour regions of 8 training inputs in the plane with a query and its nearest input. Right, copy error against distance to the nearest input, under the line slope limit times distance, with a half-slope control line that some points cross](nearest-neighbour-bound.png)

**k-means.** The first half is a sum of squares. Each point's new
distance is no larger than its old one, so each square is no larger, and
so the sum is no larger (`reassigning_points_does_not_raise_the_cost`). The second half is the
best-guess fact of the chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md). The weighted mean is the best single
guess for a set of points under squared distance
(`weighted_mean_is_the_best_single_guess`). With equal shares the weights are one over the
count, a common factor on both sides, and the factor cancels.

The next figure is **measured**: the mean k-means cost over 200 random point
sets, half step by half step. The purple curve (assign, then move to the mean)
never rises. The grey curve moves each centre off the mean by 1 and keeps
rising and falling.

![Mean k-means cost against half steps for assign-then-move-to-the-mean, which never rises, and for a control that moves each centre off the mean, which zigzags and stays higher](kmeans-cost-against-rounds.png)

**Contrastive.** Expand the squared distance between two vectors of
length one. It is `1 + 1` minus twice their dot product. Solve for the
dot product and you get `overlap_of_unit_vectors_equals_one_minus_half_squared_distance`. So the dot product
and minus half the squared distance differ by the same constant for
every key. A softmax does not change when every score is shifted by one
constant (`softmax_ignores_a_constant_added_to_every_score`). Dividing by the temperature then gives
the statement above.

## What it explains

**Nearest neighbours.** This is the theorem of the project read the other
way. Before, the nearness of a line to the data was bounded by the slope.
Here the error of a method is bounded by the distance to the data, times
the slope. It says how many training points you need: to halve the
bound, halve the distance to the nearest example.

**k-means and vector quantisation.** The cost never rises, so the method
cannot undo its own progress. Vector quantisation, the codebook layer of
the chapter [Hard choices and temperature](../hard-choices-and-temperature/README.md), is the first half of a k-means step used as a layer.

**Contrastive learning.** A contrastive loss scores pairs by nearness,
and its temperature is a width. The shares are those of the ideal
denoiser of the chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md), with noise level the square root of the
temperature. So a contrastive loss at a low temperature is a hard
nearest-neighbour choice, and at a high temperature it is a broad
average.

## How this meets the squiggly line

Through **nearness** (the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md)) and **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)). The
nearest-neighbour bound is the slope sandwich used as a method: distance
to the data, times slope, is the error. The contrastive result adds
**averages** (the chapter [Averages](../../a-map/averages/README.md)): a softmax over similarity is a softmax over
distance, so it is the same average as in the chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).

## Run it yourself

[`neighbours.ipynb`](neighbours.ipynb) checks the
chapter's claims on small exact models: random sums of sines on the plane with a
known slope limit, Lloyd's k-means on random points, and random vectors of length
one, with fixed seeds (one run of each). Costs, copy errors and shares below are **measured** on sampled or run models. Bounds and the worked examples are **from the formula**. An experiment is evidence, not a proof.

- **The worked examples (from the formula, not evidence).** The nearest-neighbour
  error 2 meets the bound 2, the k-means costs are 134, 14, 4, and both softmax
  shares are 0.731059.
- **Nearest neighbours.** For 30 random truths, 12 training inputs each, and 12000 queries, the copy error
  was at most the slope limit times the nearest distance every time (the largest
  error against bound was 0.9456), and at most the slope limit times the distance
  to every other training input. Control: with half the slope limit, 1020 of
  12000 queries (8.5%) broke the bound, by up to 1.89 times the halved bound.
- **More inputs, a smaller bound.** With 10, 40, 160 and 640 training inputs the
  mean nearest distance was 0.9903, 0.4298, 0.2399 and 0.1202, so each fourfold
  increase scaled it by 0.434, 0.558 and 0.501. The mean copy error was 1.0421,
  0.4371, 0.2512 and 0.1300, under the mean bound 4.5500, 1.9746, 1.1022 and
  0.5522 each time (the bound is from the formula, slope limit times the measured
  distance). Mean bound over mean error was 4.37, 4.52, 4.39 and 4.25.
- **k-means.** Over 5000 random clusters, the mean never cost more than a rival
  centre (0 violations; smallest gap `2.76e-05`). Over 200 point sets of 60 points and 5
  clusters, 24 half steps each, the cost never rose (largest rise 0), and the mean
  cost went from 525.96 to 42.08. Control: with the centre moved off the mean by
  1, the cost rose at some half step in 200 of 200 runs, by up to 55.01, and the
  mean cost only reached 106.28.
- **Contrastive.** For 500 random queries and 8 random keys of length one, the
  dot product matched `1 − squared distance / 2` to `6.7e-16`, and the cosine
  shares matched the distance shares to `1.8e-15` at temperatures from 0.05 to 20.
  The nearest key had the top share in 100.0% of queries at every temperature; that
  follows from the equality above, since a temperature keeps the order of the scores, so
  it is not evidence. What the temperature changes is the size of that share: its mean
  was 0.868 at temperature 0.05. At temperature 20 the mean top share was 0.130 against
  `1 / 8 = 0.125`. Control: with key lengths drawn from 0.5 to 2 the shares
  differed by up to 0.292.

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-similarity-and-counting/neighbours/neighbours.ipynb
```

## What is not shown

- **That k-means stops.** Only that its cost never rises. That it
  settles on a final grouping is not shown.
- **What the contrastive loss does to the lift as it trains.** **open**
- **Nearest neighbours with noisy labels,** where the classical result
  compares its error with the best possible: with ever more training points it is at most twice
  the best possible error of a classifier (Cover and Hart 1967 [@cover1967nearest], read in the
  paper; not proved here).
- **Any model but the one the proofs use.** The truth has a known slope
  limit, the vectors have length one, and the cluster is fixed while its
  centre moves.

## Check yourself

1. The truth has slope at most 3. The nearest training input to a query
   is at distance 0.1. How wrong can the copied label be?
2. The points 1, 2 and 6 form one cluster. What is the mean, and is the
   cost at the centre 4 higher or lower?
3. Two keys are at squared distance 2 and 0.5 from a query, all of length
   one. By how much do their dot products with the query differ?

**Answers.** (1) At most `3 × 0.1 = 0.3` (`nearest_neighbour_error_is_at_most_slope_times_distance`). (2) The
mean is 3. The cost at 3 is `4 + 1 + 9 = 14`. At 4 it is `9 + 4 + 4 = 17`,
which is higher, as `mean_is_the_best_centre_of_a_cluster` says. (3) The dot products are
`1 − 2 / 2 = 0` and `1 − 0.5 / 2 = 0.75`, so they differ by 0.75
(`overlap_of_unit_vectors_equals_one_minus_half_squared_distance`).

## Our contributions

The results are textbook ones; the Lean proofs of them were written for this book.

- **New proof in Lean.** Copying the nearest label is wrong by at most slope times distance, and for unit vectors a softmax over cosine similarity is a softmax over squared distance; the proofs checked by Lean (`nearest_neighbour_error_is_at_most_slope_times_distance`, `softmax_of_cosine_equals_softmax_of_distance_for_unit_vectors`) were written for this book. **proved**.
- **Known.** The nearest neighbour rule and its comparison with the best possible error (Cover and Hart,
  1967 [@cover1967nearest], read in the paper).
- **Known.** The error bound of the nearest neighbour rule for a Lipschitz truth, which follows in one
  line from the definition of the slope limit.
- **Known.** The k-means method, whose cost never rises, and contrastive scoring by similarity.

## Bibliography

- [@cover1967nearest]

Previous: [Hard choices and temperature](../hard-choices-and-temperature/README.md) · Next: [Counting](../counting/README.md)
