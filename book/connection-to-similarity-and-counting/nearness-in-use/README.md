# Nearness in use: neighbours, k-means, contrastive learning

**Proofs:** [`Neighbours.lean`](../neighbours/Neighbours.lean), [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean), [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean), [`NearnessFacts.lean`](NearnessFacts.lean), [`StopsAndGaps.lean`](StopsAndGaps.lean).
**Experiments:** [`nearness_in_use.ipynb`](nearness_in_use.ipynb), with the predictions written before the first run in [`PREDICTIONS-nearness-in-use.md`](PREDICTIONS-nearness-in-use.md) and before the later runs in [`PREDICTIONS-nearness-in-use-followup.md`](PREDICTIONS-nearness-in-use-followup.md) and [`PREDICTIONS-nearness-in-use-followup-2.md`](PREDICTIONS-nearness-in-use-followup-2.md); for Theorems 3, 11 and 12, [`PREDICTIONS-nearness-in-use-proved-theorems.md`](PREDICTIONS-nearness-in-use-proved-theorems.md).
**In the repository:** the fuller chapter beside this page is [Neighbours](../neighbours/README.md).

> **Why it matters.** The distance you choose decides which neighbour is near, and so what the method
> answers.
>
> **Where it fits.** The full page behind [Neighbours](../neighbours/README.md).
> [Counting](../counting/README.md) follows.

> Three common methods use nothing but the distance between points: copy the
> label of the nearest example (nearest neighbours), group points round their
> nearest centre (k-means), and score pairs by how near they are (contrastive
> learning). Twelve theorems say what each one minimises, bounds or pushes.
> The measurements say where each one fails: on noisy labels a single neighbour
> stays well short of the best possible error, k-means depends on its start, and in many dimensions
> every point is nearly as far as every other.

**How to read this page.** Section 1 is the three methods in one picture each and Section 2
fixes the words. Section 3 is one example for each method that you can do by hand.
Sections 4 and 5 are k-means, Section 6 is the contrastive loss, Sections 7 and 8 are
nearest neighbours, and Section 9 is what happens to distance in many dimensions.
Section 10 says what to do with it. Read a theorem's plain words first and its Lean
statement only if you want the exact hypotheses.

**Prerequisites.** **You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md),
[Nearness](../../the-squiggly-line-theorem/nearness/README.md) and
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (in the
notebook, one seed), **argued** (a reason in words, not in Lean), **recollected** (from the
literature, not checked here) or **open**.

## 1. Three methods

The theorem of this project is about the distance from the data to a line. These
methods work with distance directly.

- **Nearest neighbours.** To label a new input, copy the label of the nearest
  training input. With `k` neighbours, take a vote of the `k` nearest.
- **k-means.** To group points, give every point its nearest centre, move every centre
  to the mean of its points, and repeat.
- **Contrastive learning.** Each query has one true key (its partner) and many other
  keys. The loss is a softmax over the similarity of the query with each key, divided by
  a **temperature** `τ`, and then the cross-entropy against the true key. The usual name
  of this loss is InfoNCE (**recollected**: van den Oord and others, 2018 [@oord2018representation]).

## 2. Setting and notation

| Word | What it is |
|---|---|
| nearest neighbour | the training input at the smallest distance from the query |
| `kNN` | the vote of the `k` nearest training inputs |
| centre, cluster | k-means: a point that stands for the points given to it |
| cost | k-means: the sum, over all points, of the squared distance to its centre |
| score | a number for each choice; larger means more likely |
| share | softmax: `exp(score) / sum of exp(all scores)` |
| temperature `τ` | the scores are divided by it before the softmax |
| true key, negative key | the partner of the query, and every other key |
| slope limit | Lipschitz constant: how fast the truth can change |
| best possible error | the Bayes error: what the best rule that knows the truth gets |

```python
def nearest_label(query, inputs, labels):
    return labels[np.argmin(((inputs - query) ** 2).sum(1))]

def k_means_step(points, centres):
    owner = ((points[:, None] - centres[None]) ** 2).sum(-1).argmin(1)   # nearest centre
    return np.array([points[owner == c].mean(0) for c in range(len(centres))]), owner

def contrastive_loss(query, keys, true_index, temperature):
    scores = keys @ query / temperature
    return logsumexp(scores) - scores[true_index]
```

## 3. Examples you can do by hand

![Three panels drawn from the numbers of the text. Top: the truth 2 times input, training inputs 1, 4 and 6, the query 3; the copied label 8 is 2 above the truth 6, at distance 1 from the neighbour. Middle: the points 0, 2, 7 and 9 and two centres in four rows, with costs 74, 26, 14 and 4. Bottom: a query on the unit circle with a true key of share 0.745 pulled with 0.255, a near other key of share 0.224 pushed with 0.224, and a far other key of share 0.030 pushed with 0.030.](nearness-by-hand.png)

*A schematic drawn from the three examples below, by the "Diagrams" section of
[`nearness_in_use.ipynb`](nearness_in_use.ipynb). It is not a measurement.*

**Nearest neighbour.** The truth is `2x`, so its slope limit is 2. The training inputs are
1, 4 and 6 and the query is 3. The nearest input is 4, at distance 1. Copying its label
says 8; the truth is 6. The error is 2, which is `slope × distance = 2 × 1`.

**k-means.** The points are 0, 2, 7, 9 and the two centres start at 0 and 2.

| Step | Centres | Groups | Cost |
|---|---|---|---|
| start, nearest centre | 0, 2 | {0}, {2, 7, 9} | `0 + 0 + 25 + 49 = 74` |
| move to the means | 0, 6 | the same | `0 + 16 + 1 + 9 = 26` |
| nearest centre | 0, 6 | {0, 2}, {7, 9} | `0 + 4 + 1 + 9 = 14` |
| move to the means | 1, 8 | the same | `1 + 1 + 1 + 1 = 4` |

No point wants to change now, so it stops. The cost went 74, 26, 14, 4.

**A start that gets stuck.** Take the four corners `(0,0), (0,1), (4,0), (4,1)` and two
centres at `(2,0)` and `(2,1)`. Each corner is nearest to the centre at its own height,
and each centre is already the mean of its two corners. So nothing moves, and the cost is
`4 × 2² = 16`. Centres at `(0, ½)` and `(4, ½)` cost `4 × (½)² = 1`.

![Left: the four corners of a wide rectangle, each joined to a centre in the middle of its long side, cost 16. Right: the same corners joined to a centre in the middle of each short side, cost 1.](two-places-where-k-means-stops.png)

*The two places where k-means stays on the rectangle (**proved**, Theorem 3).*

**Contrastive loss.** The query is `(1, 0)`. The true key is `(0.6, 0.8)` and the other
keys are `(0, 1)` and `(−1, 0)`. The temperature is 0.5. The dot products are 0.6, 0, −1,
so the scores are 1.2, 0, −2. The shares are 0.745, 0.224 and 0.030, and the loss is
`−log 0.745 = 0.294`. The slope of the loss in each score is share minus label:
`−0.255, +0.224, +0.030`. So a gradient step raises the true score and lowers the others,
the near one about seven times as hard as the far one.

## 4. k-means: what it minimises

k-means lowers one number, the cost. A step has two halves. Each half is a theorem.

### Theorem 1 (the mean is the best centre of a cluster)

*In plain words:* for the points of one group, no centre has a lower summed squared
distance than their mean.

**Rests on 3 theorems of the repository:** `weighted_mean_is_the_best_single_guess`, `weighted_squared_distance_splits_at_the_mean`, `offsets_from_the_weighted_mean_cancel`.

```lean
theorem mean_is_the_best_centre_of_a_cluster [Nonempty Examples]
    (points : Examples → Space)
    (other_centre : Space) :
    let mean :=
      GET_WEIGHTED_MEAN (fun _ => (Fintype.card Examples : ℝ)⁻¹) points  -- equal shares: 1 / count
    let mean_cost  := ∑ i, ‖points i - mean‖ ^ 2
    let other_cost := ∑ i, ‖points i - other_centre‖ ^ 2
    mean_cost ≤ other_cost := by
```

*Read aloud:* the summed squared distance to the mean is at most that to any other place.

*Why it is true.* Write each point's offset from the rival centre as its offset from the
mean plus the mean's offset from the rival. Square and add up. The cross terms cancel,
because the offsets from the mean add to zero. What is left is the cost at the mean plus
`count × (rival − mean)²`, which is never negative.

![Two panels for the points 0, 2, 7, 9, 30. Left: summed squared distance against the place of the centre, a parabola whose lowest point, 9.6, is the mean. Right: the control, summed distance without squaring, whose lowest point is 7, not the mean 9.6.](mean-is-the-cheapest-centre.png)

*Cost against the place of one centre (lower is better). Over 2000 random clusters the
rival never cost less than the mean, and the excess matched `count × (rival − mean)²` to a
relative `3e-12` (**measured**). The control, distance without the square, was beaten by
some rival in 99 per cent of clusters. The squared cost is why the centre is a mean, and
why one far point drags it.*

> **Key takeaway.** k-means uses the mean because it minimises squared distance, and only squared distance.

### Theorem 2 (giving every point a nearer centre does not raise the cost)

*In plain words:* if no point ends up further from its centre than before, the cost does not rise.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem reassigning_points_does_not_raise_the_cost
    (points : Examples → Space)
    (centres : Centres → Space)
    (old_centre_of new_centre_of : Examples → Centres)
    (new_is_no_further :
      ∀ i, ‖points i - centres (new_centre_of i)‖
        ≤ ‖points i - centres (old_centre_of i)‖) :
    let new_cost := ∑ i, ‖points i - centres (new_centre_of i)‖ ^ 2
    let old_cost := ∑ i, ‖points i - centres (old_centre_of i)‖ ^ 2
    new_cost ≤ old_cost := by
```

*Read aloud:* if each point's new centre is no further than its old one, the new cost is at most the old cost.

*Why it is true.* A sum of squares in which no term grew cannot grow. Giving each point its
nearest centre is one way to meet the condition.

![Mean cost over 200 runs against half steps, on a log scale. The purple curve, nearest centre then mean, falls from about 2200 and then stays level near 275. The grey control, with centres moved off the mean by 1, zigzags and ends near 330.](cost-never-rises.png)

*Cost half step by half step (lower is better). Over 200 point sets the cost never rose at
any half step (largest rise 0); the mean cost went from 2185 to 275. The control, centres
moved off the mean by 1, rose in every run and ended at 333. Giving points a random centre
raised the cost in all 200 sets (**measured**).*

> **Key takeaway.** Neither half of a k-means step can raise the cost, so the cost only falls.

## 5. k-means: stopping, starting, and how many groups

Theorems 1 and 2 say the cost never rises. They do not say that the method stops, or where.

### Theorem 3 (k-means can stop short of the best)

*In plain words:* on the rectangle of Section 3 there is a pair of centres that neither half
of a k-means step changes, at cost 16, while another pair costs 1.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem k_means_can_stop_short_of_the_best :
    let lower_left  : ℝ × ℝ := (0, 0)
    let upper_left  : ℝ × ℝ := (0, 1)
    let lower_right : ℝ × ℝ := (4, 0)
    let upper_right : ℝ × ℝ := (4, 1)
    let lower_centre : ℝ × ℝ := (2, 0)
    let upper_centre : ℝ × ℝ := (2, 1)
    let left_centre  : ℝ × ℝ := (0, 1 / 2)
    let right_centre : ℝ × ℝ := (4, 1 / 2)
    let every_point_is_nearer_to_its_own_centre :=
      GET_SQUARED_PLANE_DISTANCE lower_left lower_centre
          < GET_SQUARED_PLANE_DISTANCE lower_left upper_centre
        ∧ GET_SQUARED_PLANE_DISTANCE lower_right lower_centre
          < GET_SQUARED_PLANE_DISTANCE lower_right upper_centre
        ∧ GET_SQUARED_PLANE_DISTANCE upper_left upper_centre
          < GET_SQUARED_PLANE_DISTANCE upper_left lower_centre
        ∧ GET_SQUARED_PLANE_DISTANCE upper_right upper_centre
          < GET_SQUARED_PLANE_DISTANCE upper_right lower_centre
    let every_centre_is_the_mean_of_its_points :=
      lower_centre
          = ((lower_left.1 + lower_right.1) / 2, (lower_left.2 + lower_right.2) / 2)
        ∧ upper_centre
          = ((upper_left.1 + upper_right.1) / 2, (upper_left.2 + upper_right.2) / 2)
    let cost_where_it_stopped :=
      GET_SQUARED_PLANE_DISTANCE lower_left lower_centre
        + GET_SQUARED_PLANE_DISTANCE lower_right lower_centre
        + GET_SQUARED_PLANE_DISTANCE upper_left upper_centre
        + GET_SQUARED_PLANE_DISTANCE upper_right upper_centre
    let cost_of_the_other_pair :=
      GET_SQUARED_PLANE_DISTANCE lower_left left_centre
        + GET_SQUARED_PLANE_DISTANCE upper_left left_centre
        + GET_SQUARED_PLANE_DISTANCE lower_right right_centre
        + GET_SQUARED_PLANE_DISTANCE upper_right right_centre
    every_point_is_nearer_to_its_own_centre
      ∧ every_centre_is_the_mean_of_its_points
      ∧ cost_where_it_stopped = 16
      ∧ cost_of_the_other_pair = 1 := by
```

*Read aloud:* each corner is strictly nearer to the centre on its own side, each centre is the mean of its two corners, the cost there is 16, and the other pair of centres costs 1.

*Why it is true.* It is arithmetic on four points. Each corner is at distance 2 from its own
centre and `√5` from the other, so no corner changes group. The groups do not change, so the
means do not either.

*Check.* For a rectangle `w` wide and 1 high the two places cost `w²` and 1 (**measured**,
exact for 76 widths from 0.25 to 4). The control is a rectangle narrower than it is high:
there the first place is the better one, so "stopping short" is not true of every
rectangle. Of 2000 random starts in the rectangle of width 4, 2.65 per cent ended at cost 16.

![Cost of two arrangements of centres against the width of a rectangle of height 1. Centres on the long sides cost the width squared, rising to 16 at width 4; centres on the short sides cost 1 at every width. The two lines cross at width 1, the square.](stopping-short-against-width.png)

*Cost (lower is better) of the two places where k-means stays.*

> **Key takeaway.** A k-means run that has stopped need not have found the best grouping.

**That it stops** (**proved**). Let `group t` say which group each point is in after `t` rounds.
If every round moves a point only to a strictly nearer centre, ties keeping the old group, then
only finitely many rounds move anything.

```lean
theorem k_means_moves_points_only_finitely_often
    (points : Examples → Space)
    (group : ℕ → Examples → Clusters)
    (centre : ℕ → Clusters → Space)
    (centres_are_means : ∀ t cluster,
      (Finset.univ.filter fun i => group t i = cluster).Nonempty →
      centre t cluster
        = ((Finset.univ.filter fun i => group t i = cluster).card : ℝ)⁻¹
          • ∑ i ∈ Finset.univ.filter (fun i => group t i = cluster), points i)
    (moves_go_strictly_nearer : ∀ t i, group (t + 1) i ≠ group t i →
      ‖points i - centre t (group (t + 1) i)‖
        < ‖points i - centre t (group t i)‖) :
    ∃ last_round, ∀ t, last_round ≤ t → group (t + 1) = group t := by
```

*Read aloud:* from some round on, no point changes group.

*Why it is true.* The cost of a grouping, each point to the mean of its own group, depends only on
the grouping. A round that moves a point lowers it strictly, so no grouping comes back, and there
are finitely many.

The purple curve in the figure under Theorem 2 is this: it falls and then stays level.

> **Key takeaway.** k-means with strict moves cannot cycle; it always stops.

**Measured:** all 200 runs (60 points, 5 centres) stopped, in a median of 5 rounds and at
most 18.

**Where it stops depends on the start** (**proved** that it can, by Theorem 3; how often is
**measured**). Over 100 data sets of 5 blobs with 10 random starts each, the worst final cost was
at least 1.2 times the best in 96 per cent of data sets, and the median of worst over best
was 3.4. Starting with centres spread apart, known as k-means++ (**recollected**: Arthur
and Vassilvitskii, 2007 [@arthur2007kmeans]), lowered the median final cost from 105.8 to 96.9, and the share
of runs within 1 per cent of the best found rose from 40 to 56 per cent. So it helps and
does not settle the matter.

**The cost cannot choose the number of groups** (**measured**). On one data set of 5 blobs
the best cost over 20 starts fell at every step: 3526 with one centre, 86 with five, 39
with twelve. More centres always look better to the cost. Look for where the fall slows,
or judge by the use the groups are put to (**argued**).

![Left: histograms of final cost over best cost for 1000 runs with random starts and 1000 with k-means++ starts; k-means++ has more runs near 1 and fewer in the long tail. Right: best cost against number of centres on a log scale, falling at every step from 1 to 12, with a dashed line at the 5 blobs where the fall slows.](starts-give-different-answers.png)

*Left, final cost divided by the best cost found on the same data (lower is better; the bar at 6 holds every run at 6 or
more). Right,
best cost against the number of centres (lower is better, and not a way to choose it).*

Vector quantisation, the codebook layer of the chapter
[Hard choices and temperature](../hard-choices-and-temperature/README.md), is the first half
of a k-means step used as a layer.

## 6. The contrastive loss: nearness, pull and push

### Theorem 4 (scoring by cosine is scoring by distance)

*In plain words:* if the query and all keys have length one, the shares from the dot
products are the shares from minus the squared distance over twice the temperature.

**Rests on 2 theorems of the repository:** `softmax_ignores_a_constant_added_to_every_score`, `overlap_of_unit_vectors_equals_one_minus_half_squared_distance`.

```lean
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

*Read aloud:* for vectors of length one, a softmax of dot product over temperature equals a softmax of minus squared distance over twice the temperature.

*Why it is true.* The two scores differ by `1 / τ` for every key (Theorem 7), and a softmax
does not see a constant (Theorem 6). These are the shares of the ideal denoiser at noise
level `√τ` (chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)): the temperature is a **width**.

![Share from distance against share from cosine for 500 random queries with 8 keys each. Purple dots, all vectors of length one, lie on the diagonal. Grey control dots, key lengths from 0.5 to 2, are scattered over the whole square.](cosine-shares-are-distance-shares.png)

*Largest difference `1e-15` over 500 queries. With key lengths from 0.5 to 2 the two shares
differed by as much as 1.00 (**measured**).*

> **Key takeaway.** With normalised vectors, a contrastive loss is a loss on distances.

### Theorem 5 (it is enough that the keys share one length)

*In plain words:* the query may have any length, as long as all keys have the same length.

**Rests on 1 theorem of the repository:** `softmax_ignores_a_constant_added_to_every_score`.

```lean
theorem softmax_of_overlap_equals_softmax_of_distance
    {query : Space}
    {keys : Examples → Space}
    {key_length : ℝ}
    (keys_have_same_length : ∀ i, ‖keys i‖ = key_length)
    (temperature : ℝ) :
    let overlap_shares :=
      APPLY_SOFTMAX (fun i => inner ℝ query (keys i) / temperature)
    let distance_shares :=
      APPLY_SOFTMAX fun i => -‖query - keys i‖ ^ 2 / (2 * temperature)
    overlap_shares = distance_shares := by
```

*Read aloud:* if all keys have one length, the shares by dot product equal the shares by distance.

*Why it is true.* The squared distance is `‖q‖² + ‖k‖² − 2 q·k`. The first two terms are
the same for every key, so they are a constant added to every score.

![Two bar charts of shares over 12 keys. Left, keys all of length 3 and one long query: the dot-product and distance bars are equal. Right, control with uneven key lengths: the bars differ, most at the longest key, which the dot product favours.](one-key-length-is-enough.png)

*Keys of length 3, queries of length 0.2 to 5: largest difference `1e-14`. Unequal key
lengths: 1.00 (**measured**). With uneven lengths the dot product favours long keys.*

> **Key takeaway.** It is the keys that must be normalised; the query need not be.

### Theorem 6 (a softmax does not see an added constant)

*In plain words:* add the same number to every score and no share changes.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem softmax_ignores_a_constant_added_to_every_score
    (scores : Examples → ℝ)
    (shift : ℝ) :
    let shifted_shares := APPLY_SOFTMAX (fun i => scores i + shift)
    let shares         := APPLY_SOFTMAX scores
    shifted_shares = shares := by
```

*Read aloud:* the shares of scores plus a shift equal the shares of the scores.

*Why it is true.* `exp(score + c) = exp(score) × exp(c)`, and `exp(c)` cancels between the
top and the bottom of the share.

![Bars of the shares of the scores 2, 1, 0, −1, of the same scores plus 7, and of the control scores times 2. The first two bars are equal at every choice; the control puts much more on the first choice.](adding-a-constant-changes-no-share.png)

*Largest change `2e-15` over 500 draws. Doubling the scores, which is halving the
temperature, changed a share by up to 0.30 (**measured**).*

> **Key takeaway.** Only differences between scores matter; their spread is what the temperature sets.

### Theorem 7 (for length one, dot product is distance)

*In plain words:* the dot product of two vectors of length one is one minus half their squared distance.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem overlap_of_unit_vectors_equals_one_minus_half_squared_distance
    {vector other_vector : Space}
    (vector_is_unit : ‖vector‖ = 1)
    (other_vector_is_unit : ‖other_vector‖ = 1) :
    let dot_product := inner ℝ vector other_vector
    let from_distance := 1 - ‖vector - other_vector‖ ^ 2 / 2  -- ‖a - b‖² = 2 - 2 a·b for unit a, b
    dot_product = from_distance := by
```

*Read aloud:* the dot product equals one minus the squared distance over two.

*Why it is true.* Expand `‖a − b‖² = ‖a‖² + ‖b‖² − 2 a·b` with both lengths one.

![Dot product against squared distance for a key turning round the query. The key of length one falls on the straight line one minus half the squared distance; the control key of length 1.5 lies on a different line above it.](dot-product-is-distance.png)

*Largest gap `6e-16`; for vectors not of length one, up to 1.50 (**measured**).*

> **Key takeaway.** Cosine similarity and squared distance carry the same information once lengths are one.

### Theorem 8 (what the loss pulls and pushes: share minus label)

*In plain words:* if the scores move a little in any direction, the loss changes by the sum
of `(share − label)` times that move.

**Rests on 1 theorem of the repository:** `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem cross_entropy_slope_is_prediction_minus_label [Nonempty Classes]
    (labels scores direction : Classes → ℝ) :
    let rate := ∑ i, (APPLY_SOFTMAX scores i - labels i) * direction i
    HasDerivAt
      (fun fraction : ℝ =>
        GET_CROSS_ENTROPY labels fun i => scores i + fraction * direction i)
      rate 0 := by
```

*Read aloud:* the rate of change of the cross-entropy along a direction of scores is share minus label, summed against that direction.

*Why it is true.* The loss is `log(sum of exp(scores))` minus the true key's score. The
slope of the first part in score `j` is the share of `j`; the slope of the second is the label.

*What it says for a contrastive loss.* The true key has label 1, so its slope is
`share − 1`, below zero: its score is pushed **up** (pulled nearer, by Theorem 4). Every
other key has label 0, so its slope is its share, above zero: its score is pushed **down**,
and the keys that already score high are pushed hardest. The shares add to one
(`softmax_shares_add_to_one`), so the total push equals the pull. When the true key already
has nearly all the share, almost nothing moves. The gradient in the query's own coordinates is
the theorem below; it takes the query as it is, not normalised inside the model.

![Three bars for the by-hand example: the true key has slope minus 0.255, the near other key plus 0.224, the far other key plus 0.030; black dots of finite differences sit on top of each bar.](share-minus-label.png)

*The by-hand example. Over 500 random draws the formula matched a finite difference to
`1e-10`; leaving out the label was wrong by up to 2.5 (**measured**).*

> **Key takeaway.** A contrastive step pulls the true key with one minus its share and pushes each other key with its share.

**The gradient in the query** (**proved**). The loss of a query is the log of the summed
exponentials of its scores with all keys, minus its score with the true key, the score being
`dot(key, query) / τ`. It is `−log` of the true key's share
(`contrastive_loss_is_minus_the_log_of_the_share_of_the_right_key`), and its gradient in the query
is `(Σ share × key − true key) / τ`.

```lean
theorem gradient_of_the_contrastive_loss_in_the_query
    (keys : Keys → Space)
    (right_key : Keys)
    (temperature : ℝ)
    (query : Space) :
    let scores := fun j => inner ℝ (keys j) query / temperature
    let share_weighted_keys := ∑ j, APPLY_SOFTMAX scores j • keys j
    let gradient := temperature⁻¹ • (share_weighted_keys - keys right_key)
    HasGradientAt (GET_CONTRASTIVE_LOSS keys right_key temperature) gradient query := by
```

*Read aloud:* the gradient is the share-weighted mean of the keys minus the true key, over the
temperature.

*Why it is true.* It is Theorem 8, share minus label, carried through the scores, each of which is
linear in the query. The bars of the figure under Theorem 8 are these coefficients of the keys.

> **Key takeaway.** The query is pushed away from the share-weighted mean of the keys and towards its true key.

### Theorem 9 (a cold softmax picks the top score)

*In plain words:* if the top score leads every other by at least `gap`, the share not on it
is at most `(count − 1) × exp(−gap / temperature)`.

**Rests on 2 theorems of the repository:** `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem cold_softmax_picks_the_top_score
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_miss    := 1 - APPLY_SOFTMAX cold_scores top
    let bound       :=
      (Fintype.card Choices - 1) * exp (-gap / temperature)  -- each of the other choices has share at most exp (-gap / temperature)
    top_miss ≤ bound := by
```

*Read aloud:* one minus the top share is at most the number of other choices times the exponential of minus gap over temperature.

*Why it is true.* Each other share is at most `exp(−gap / τ)` of the top share, which is at most one.

With Theorem 4, the top score is the **nearest** key. So a low temperature makes a softmax
over similarity into the nearest neighbour, and a high one makes it a broad average. The
same for the denoiser is `ideal_denoiser_at_low_noise_returns_the_nearest_example`.

![The share missed by the top score against temperature on log scales, for five scores with a lead of 0.2. The measured curve lies below the dashed bound and both fall steeply at low temperature.](cold-softmax-copies-the-nearest.png)

*Share not on the top score (lower means nearer to copying). Over 3000 random score lists
the bound was never broken; with the gap doubled in the bound it was broken 1046 times
(**measured**).*

> **Key takeaway.** Temperature is the dial between copying the nearest and averaging everything.

### Who gets the push

Theorem 8 says each negative is pushed with its share. Temperature decides how those shares
are spread. With 64 random negatives in 16 dimensions, the most similar one took 83 per
cent of the whole push at `τ = 0.02`, 60 per cent at 0.05, 33 per cent at 0.1 and 2.6 per
cent at 1, where an equal split is 1.6 per cent (**measured**, 500 draws).

![The share of the push on the most similar negative against temperature, falling from 0.83 at 0.02 to near one in sixty-four above 0.5.](colder-pushes-the-nearest.png)

*A low temperature spends the step on the hardest negatives. If some of those are not really
different (a second copy of the same thing), a low temperature pushes hardest on exactly
those (**argued**).*

### Training it

We moved 64 pairs of unit vectors in 3 dimensions by gradient descent on the loss at
`τ = 0.2`, with no network. The mean squared distance within a pair fell from 1.95 to
nearly zero and each member found its partner among 64 (from 3 per cent to 100 per cent).
The distance between different pairs stayed at 2.03, as spread as random points on a sphere
(**measured**).

![Two spheres with 64 pairs, joined by lines: long lines at the start, and after 3000 steps each pair sits on one spot and the spots cover the sphere. A third panel shows the distance within pairs falling to zero and between pairs staying near 2.](contrastive-pulls-pairs-together.png)

A start that is already spread cannot show that anything is pushed apart. So a second run
started all 128 vectors crowded round one point. The loss spread the pairs from a mean
squared distance of 0.04 to 2.03. The control, which only pulls partners together, stayed at
0.02: everything remained in one heap (**measured**).

![Mean squared distance against step, crowded start. The contrastive loss raises the distance between pairs from 0.04 to 2 while the distance within a pair falls to zero; the control that only pulls stays near 0.](pushing-keeps-pairs-apart.png)

*The pull brings partners together; the push keeps everything else from landing in one
place. That the two names for these are alignment and uniformity is **recollected** (Wang
and Isola, 2020 [@wang2020alignment]). Free vectors can reach a perfect pairing; a network with noisy views of
each thing cannot, and nothing here says how good its vectors then are (**open**).*

## 7. Nearest neighbours: the error is slope times distance

### Theorem 10 (copying the nearest label)

*In plain words:* if the truth has slope at most `K`, copying the label of the nearest
training input is wrong by at most `K` times the distance to it.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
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

*Read aloud:* the copy error is at most the slope limit times the distance from the query to any training input, and so to the nearest.

*Why it is true.* The truth moves by at most `K` times the distance between the query and
the neighbour, and that is the whole error.

![Vertical error divided by the slope limit against distance to the nearest training input, 12000 queries on 30 random truths. Every point is under the line bound equals distance. Some points cross the dashed control line with half the slope limit.](copy-error-under-slope-times-distance.png)

*Vertical error over slope limit (lower is better) against the Euclidean distance to the
nearest training input. Never above the line. With half the slope limit, 4.6 per cent of
queries broke it (**measured**).*

This bound is for labels without noise. It says nothing about noisy labels.

> **Key takeaway.** To halve the bound, halve the distance to the nearest example.

## 8. Nearest neighbours with noisy labels, and units

Real labels are noisy, and then there is a best possible error that no method beats. Take
two classes drawn as two round clouds, where the best rule gets 15.9 per cent wrong.

With 20,000 training points one neighbour got 22.4 per cent wrong, and adding data did not
help: in a second series of draws it stayed between 21.7 and 23.2 per cent from 100 to
20,000 points. 141 neighbours got 16.0 per cent (**measured**). Why one neighbour stays
short of the best, and how short it can fall, is Theorem 11. That `k` neighbours reach the
best possible error if `k` grows with the data but more slowly is **recollected** (Cover and
Hart 1967 [@cover1967nearest], and later work; not in Lean).

![Left: test error against number of training points; one neighbour stays near 0.22 to 0.23, the square root of n neighbours falls towards the best possible 0.159. Right: with 20000 points, error against k falls from 0.21 at one neighbour to the best rule's level near k 11 and stays there.](neighbours-against-the-best-possible.png)

*Test error (lower is better). In the right panel the reference is what the best rule gets on
the same 5000 test points, 15.0 per cent. A very large `k` also works here only because the
two clouds are mirror images of each other (**argued**).*

### Theorem 11 (one neighbour is at most twice as wrong as the best rule)

*In plain words:* split the inputs into finitely many regions. If the neighbour's label in a
region is drawn the same way as the query's, the error of one neighbour is at most
`2R(1 − R)`, where `R` is the best possible error.

**Rests on 1 theorem of the repository:** `average_of_squares_is_at_least_the_square_of_the_average`.

```lean
theorem nearest_neighbour_error_is_at_most_twice_the_best_error
    {shares minority : Regions → ℝ}
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_add_to_one : ∑ i, shares i = 1) :
    let best_error := ∑ i, shares i * minority i
    let nearest_neighbour_error :=
      ∑ i, shares i * (2 * minority i * (1 - minority i))
    nearest_neighbour_error ≤ 2 * best_error * (1 - best_error) := by
```

*Read aloud:* with shares that are at least zero and add to one, the average of `2m(1 − m)` over the regions is at most twice the average of `m` times one minus the average of `m`.

Here `shares i` is the share of the inputs in region `i`, and `minority i` is the chance of
the less likely of two labels there.

*Why it is true.* The best rule is wrong in a region with chance `m`, so `R` is the average
of `m`. Two labels drawn independently with minority chance `m` differ with chance
`2m(1 − m)`. Its average is `2R − 2 × (average of m²)`, and
`average_of_squares_is_at_least_the_square_of_the_average` says the average of `m²` is at
least `R²`.

**What it does not prove.** That the nearest neighbour's label comes to be drawn like the
query's as the data grow. The theorem takes that limit as its starting point. It is the
classical result of Cover and Hart (**recollected**).

*Check.* Over 100,000 random problems of 2 to 20 regions the bound was never exceeded, and
with the same `m` in every region the two sides agreed to `4e-16`. The control, "one
neighbour is as good as the best rule", was broken in every problem. For the limit the
theorem assumes: on 5 regions with 200,000 training points, one neighbour got 30.0 per cent
wrong, against 30.2 from `2m(1 − m)`, a best possible 22.0 and a bound of 34.3
(**measured**).

![Error of one neighbour against the best possible error. 3000 random problems lie between the dashed line, error equal to the best, and the curve 2R times one minus R. A star for a simulation with 200000 points sits inside the band at 0.22 and 0.30.](one-neighbour-at-most-twice-the-best.png)

*Error of one neighbour (lower is better) against the best possible. The curve is reached
when every region is equally noisy.*

> **Key takeaway.** With noisy labels and much data, one neighbour can be up to twice as wrong as the best rule, and no more.

**Units decide who the neighbours are.** Add a second feature that is pure noise. The first
prediction, that a noise spread of 100 would push the error of 15 neighbours above 0.4,
**failed**: the error was 0.187, because 5000 points are dense enough that the neighbours
still agree on the signal. With louder noise the prediction for the follow-up held: 0.42 at
a spread of 1000 and 0.50 (guessing) at 10,000. Dividing each feature by its standard
deviation kept the error at 0.165 at every level, against 0.160 for the signal alone
(**measured**).

![Test error against the spread of a noise feature, log scale. Raw features rise from 0.17 to 0.5; features divided by their spread stay flat at 0.165, just above the signal-only line at 0.16.](units-change-the-neighbours.png)

*Test error (lower is better) of 15 neighbours. Dividing by the spread does not remove a
noise feature; it only stops it from being loud. With many noise features it would still
drown the signal (**argued**, Section 9).*

### Theorem 12 (a change of units changes the nearest neighbour)

*In plain words:* measure one coordinate in another unit and a different point can become
the nearest.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem a_change_of_units_changes_the_nearest_neighbour :
    let query        : ℝ × ℝ := (0, 0)
    let first_point  : ℝ × ℝ := (0, 1)
    let second_point : ℝ × ℝ := (2, 0)
    let rescale := fun point : ℝ × ℝ => (point.1 / 4, point.2)
    let first_is_nearer_before :=
      GET_SQUARED_PLANE_DISTANCE query first_point
        < GET_SQUARED_PLANE_DISTANCE query second_point
    let second_is_nearer_after :=
      GET_SQUARED_PLANE_DISTANCE (rescale query) (rescale second_point)
        < GET_SQUARED_PLANE_DISTANCE (rescale query) (rescale first_point)
    first_is_nearer_before ∧ second_is_nearer_after := by
```

*Read aloud:* from the origin, (0, 1) is nearer than (2, 0); after dividing the first coordinate by four, (2, 0) is nearer than (0, 1).

*Why it is true.* The distances are 1 and 2 before, and 1 and ½ after.

The theorem is one example. It says that the choice of units can matter, not which choice is
right.

*Check.* With the first coordinate multiplied by `c`, the nearest point changed exactly for
`c` below 0.5, at all 200 values tried. The control, the same factor on both coordinates,
changed the nearest point in none of 10,000 random queries; the factor ¼ on the first alone
changed it in 21 per cent (**measured**). The agreement at 200 values and the control with both
coordinates scaled are true by construction (arithmetic on the same two numbers, and a common
factor keeps the order of distances), so they are not evidence; only the 21 per cent is a
measurement.

![Distance from the origin to two points against the factor on the first coordinate. The distance to (0, 1) stays 1; the distance to (2, 0) is twice the factor. They cross at 0.5.](a-unit-changes-the-nearest.png)

*Which of the two distances is smaller decides the neighbour.*

> **Key takeaway.** The units of the features are part of the method.

## 9. The curse of dimension

"Near" loses its meaning when there are many directions. We drew 1000 uniform points in a
cube and asked how much nearer the nearest one is than the average one (**measured**):

| dimensions | 2 | 10 | 100 | 500 |
|---|---|---|---|---|
| nearest distance / mean distance | 0.03 | 0.40 | 0.82 | 0.92 |

Buying 100 times the data (100 to 10,000 points) multiplied the nearest distance by 0.096 in
2 dimensions, 0.36 in 5 and 0.73 in 20 (**measured**). By Theorem 10, that is the factor by
which the error bound shrinks. To cover a cube with points 0.1 apart takes about `10^d`
points in `d` dimensions (**argued**: a count of cells).

**What matters is the dimension of the data, not of the space.** Points on a flat
2-dimensional sheet placed in 100 dimensions kept the ratio 0.028, the same as in the plane
(**measured**). That is why nearest neighbours on learned features can work where they fail
on raw pixels (**argued**; not measured here).

![Left: nearest over mean distance against dimension, rising from 0 to 0.9 for points that fill the cube and staying near 0.03 for points on a flat sheet. Right: relative nearest distance against training points on log scales; it falls fast in 2 dimensions, slower in 5 and hardly at all in 20.](distances-crowd-together.png)

*Ratios of distances. Right: lower is better, since the bound of Theorem 10 is proportional
to the nearest distance. One seed; 200 queries per point.*

**A lower bound on the nearest distance** (**proved**). Take `n` points and a radius `r` with
`n × (2r)^d < 1`. Then some point of the unit cube is farther than `r` from all of them.

```lean
theorem some_point_of_the_cube_is_far_from_all_of_a_few_points
    {point_count dimension : ℕ}
    (points : Fin point_count → EuclideanSpace ℝ (Fin dimension))
    {reach : ℝ}
    (reach_nonneg : 0 ≤ reach)
    (too_little_volume : (point_count : ℝ) * (2 * reach) ^ dimension < 1) :
    ∃ spot : EuclideanSpace ℝ (Fin dimension),
      (∀ axis, spot axis ∈ Set.Icc (0 : ℝ) 1)
        ∧ ∀ i, reach < ‖spot - points i‖ := by
```

*Read aloud:* if the `n` boxes of side `2r` have less than the cube's volume, some spot of the cube
is more than `r` from every point.

*Why it is true.* A point within `r` in straight line is within `r` in every coordinate, so inside
the box of side `2r`. The boxes do not fill the cube. This says that a far spot exists, not how
far a typical query is; the figure above is that measurement.

> **Key takeaway.** With fewer boxes than it takes to fill the cube, some query is far from every example.

## 10. What to do with it

**Nearest neighbours**

1. **Scale your features before you measure distance**, at least by their spread. That units
   can change the neighbour is **proved** (Theorem 12); that dividing by the spread helps is
   **measured** (error 0.50 raw against 0.165 scaled, at the loudest noise).
2. **Do not use one neighbour on noisy labels.** Choose `k` on held-out data.
   One neighbour's limit is at most `2R(1 − R)`, **proved** (Theorem 11, under the assumed
   limit); that a chosen `k` does better is **measured** (22.4 per cent against 16.0; best
   possible 15.9).
3. **Check the dimension of your data before trusting distance.** Compare the nearest
   distance with the mean distance on a sample. Near 1 means the neighbours are not
   near. **measured** (0.92 in 500 dimensions of uniform noise).
4. **Use it as a baseline and as a probe of an embedding.** Its error is bounded by slope
   times distance. **proved** (Theorem 10, for labels without noise).

**k-means**

5. **Run it several times and keep the lowest cost.** **measured** (worst at least 1.2 times
   best in 96 per cent of data sets). A run can stop short of the best: **proved** (Theorem 3).
6. **Start the centres spread apart** (k-means++). **measured** (median cost 96.9 against 105.8).
7. **Do not pick the number of groups by the lowest cost.** **measured** (it falls at every step).
8. **Think about what squared distance means for your data.** One far point moves a mean a
   long way (Theorem 1 is about squared distance, **proved**; the advice is **argued**).

**Contrastive learning**

9. **Normalise the keys** if you want the loss to be about distance. **proved** (Theorems 4 and 5).
10. **Treat temperature as a width**, and tune it. Low: the step goes to the hardest
    negatives. High: it is spread over all of them. **proved** that a low temperature picks
    the nearest (Theorem 9); **measured** for where the push goes.
11. **Watch for false negatives** at low temperature. **argued**.
12. **Read the true key's share during training.** One minus it is the size of the pull.
    **proved** (Theorem 8).

## How this meets the squiggly line

Through **nearness** and **slope**. The nearest-neighbour bound is the slope sandwich used
as a method: distance to the data, times slope, is the error. The contrastive loss shows
that a softmax over similarity is a softmax over distance, so its temperature is a width, as
in [the page on radial basis functions](../../connection-to-the-shape-of-a-network/radial-basis/README.md).

## What is not shown

- **How far from the best k-means can stop.** That it can stop short is **proved** (Theorem 3).
- **That the contrastive loss pulls pairs together over a whole training run.** Theorem 8
  is one step's slope in the scores. The training runs are **measured**, on free vectors.
- **What the contrastive loss does to the lift as it trains.** **open**.
- **A normalising layer inside the model**, in the gradient of the contrastive loss: not in Lean.
  The obstacle is only the chain rule through the division by the length, which was not written.
- **That the nearest neighbour's label comes to be drawn like the query's** as the data grow:
  **recollected**. Theorem 11 starts from it, and covers finitely many regions and two labels.
- **That `k` neighbours reach the best possible error:** **recollected** and **measured**.
- **The curse of dimension** for a typical query: **measured** on uniform points and **argued**. Proved
  is only that some spot of the cube is far from all the points. A typical query needs the volume of
  round balls in the cube and an average over queries.
- **Real data or trained networks.** None were used here.

## Run it yourself

[`nearness_in_use.ipynb`](nearness_in_use.ipynb) runs in about a minute on a CPU. It uses one
seed. All twelve theorem checks passed, and each control failed as it should,
except that the Theorem 12 check and its both-coordinates control are true by construction
(Section 8). Of the
hypotheses with no theorem, H1 and H3 to H11 held, H2 **failed** (Section 8), and the two
follow-ups H2b and H11b held. An experiment is evidence, not a proof. The numbers are in
[`nearness_in_use_results.json`](nearness_in_use_results.json).

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-similarity-and-counting/nearness-in-use/nearness_in_use.ipynb
```

## Check yourself

1. The truth has slope at most 3 and the nearest training input is at distance 0.1. How
   wrong can the copied label be?
2. The points 1, 2 and 6 form one group. What is the cost at the mean, and at the centre 4?
3. A query's true key has share 0.9. How hard is it pulled, and how hard are all the others
   pushed together?
4. Two keys are at squared distance 2 and 0.5 from a query, all of length one. By how much
   do their dot products with the query differ?
5. Your 1-neighbour error is 20 per cent. Should you collect ten times the data?
6. A k-means run has stopped. Is its grouping the best one?
7. The best possible error is 10 per cent. How wrong can one neighbour be in the limit of
   much data?
8. From the origin, which of (0, 1) and (2, 0) is nearer if the first coordinate is divided
   by four?

**Answers.** (1) At most `3 × 0.1 = 0.3` (Theorem 10). (2) The mean is 3, with cost
`4 + 1 + 9 = 14`. At 4 the cost is `9 + 4 + 4 = 17 = 14 + 3 × 1²` (Theorem 1). (3) Pulled
with `1 − 0.9 = 0.1`; pushed with 0.1 in total (Theorem 8). (4) The dot products are
`1 − 2/2 = 0` and `1 − 0.5/2 = 0.75`, so 0.75 (Theorem 7). (5) Not before trying a larger
`k`: with noisy labels one neighbour keeps a gap to the best possible however much data
there is (**measured**; the size of the gap is bounded by Theorem 11). (6) Not
necessarily: on the rectangle it can stop at cost 16 when 1 is possible (Theorem 3).
(7) At most `2 × 0.1 × 0.9 = 0.18` (Theorem 11). (8) (2, 0), now at (½, 0) (Theorem 12).

## Key takeaways

**The big picture.** All three methods are distance, read in three ways: the nearest point
(neighbours), the summed squared distance (k-means), and a softmax of minus squared distance
(contrastive learning). Distance helps only as long as near points are really nearer than
far ones.

- **Theorem 1.** The mean is the cheapest centre under squared distance.
- **Theorem 2.** A nearer centre for every point cannot raise the cost.
- **Theorem 3.** k-means can stop at a cost 16 times the best on a rectangle.
- **Theorem 4.** With unit vectors, cosine scores and distance scores give the same shares.
- **Theorem 5.** It is enough that the keys share one length.
- **Theorem 6.** Only differences between scores matter.
- **Theorem 7.** For unit vectors, the dot product is one minus half the squared distance.
- **Theorem 8.** The loss pulls the true key with one minus its share and pushes each other key with its share.
- **Theorem 9.** A cold softmax copies the top score.
- **Theorem 10.** Copying the nearest label is wrong by at most slope times distance.
- **Theorem 11.** In the limit, one neighbour's error is at most `2R(1 − R)`.
- **Theorem 12.** Changing the unit of one coordinate can change the nearest neighbour.

## Our contributions

The methods and theorems here are textbook results; the Lean proofs were written for this book, and one prediction failed.

- **Negative result.** The prediction, written before the run, that a noise spread of 100 would push the error of 15 nearest neighbours above 0.4 did not hold: the error was 0.187, one seed. **failed**.
- **New proof in Lean.** The bound of Cover and Hart, that one nearest neighbour is at most twice as wrong as the best rule, in a limit form over finitely many regions and two labels; the proof checked by Lean (`nearest_neighbour_error_is_at_most_twice_the_best_error`) was written for this book. **proved**.
- **New proof in Lean.** That k-means with ties kept moves points only finitely often, the gradient
  of the contrastive loss in the query, and a spot of the cube far from all of a few points; the
  proofs checked by Lean (`k_means_moves_points_only_finitely_often`,
  `gradient_of_the_contrastive_loss_in_the_query`) were written for this book. **proved**.
- **Known.** k-means (Lloyd's method), with the cost that never rises and local minima it can stop in, and the k-means++ start of Arthur and Vassilvitskii.
- **Known.** The InfoNCE contrastive loss (van den Oord and others, 2018 [@oord2018representation]), and its reading as alignment and uniformity (Wang and Isola, 2020).
- **Known.** Nearest neighbour classification (Cover and Hart) and the curse of dimension.

## Bibliography

- [@oord2018representation]
- [@arthur2007kmeans]
- [@wang2020alignment]
- [@cover1967nearest]
