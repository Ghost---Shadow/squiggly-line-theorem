# Double descent, as the travel peak

**Proofs:** [`DoubleDescent.lean`](../../../lean/SquigglyLine/Networks/DoubleDescent.lean), [`DoubleDescentShape.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentShape.lean), [`LinearModel.lean`](../../../lean/SquigglyLine/Networks/LinearModel.lean).
**Experiments:** [`double_descent.ipynb`](../../../experiments/scripts_moved/double_descent.ipynb).

> When a model has exactly as many parameters as training points, some
> pattern in the labels becomes possible to fit but very expensive. The fit
> pays for it with huge weights, and the curve goes wild between the points.
> With fewer parameters the pattern is out of reach; with more it is cheap.

New to the words *travel*, *residual*, *strength*, *price* or *kernel*? Each one
has a picture in [Preliminaries](../../preliminaries.md); the same diagrams are
used below.

Each claim is marked **proved** (in Lean; each theorem is stated and explained
at the end), **measured** (in the notebook), **recalled** (from the literature, not
checked here) or **open**.

## What double descent is

Fit a model to 20 noisy points from a smooth curve, then score it on fresh
points. Do this for models of growing size. The model here is a sum of
waves, `1, cos πx, sin πx, cos 2πx, sin 2πx, …`; the parameters are how much
of each wave to use. With fewer parameters than points, the model is fitted
as closely as it can be (least squares). With more, many fits pass through
every point, and the one nearest to the start (zero) is used. That is the one
gradient descent reaches.

| parameters | test error | travel |
|---|---|---|
| 5 | 0.094 | 0.75 |
| 13 | 0.45 | 1.2 |
| 19 | 11,400 | 149 |
| **21** | **83,800** | **409** |
| 25 | 291 | 24 |
| 33 | 4.7 | 3.0 |
| 65 | 0.31 | 0.56 |
| 513 | 0.31 | 0.17 |

(**measured**, medians of 300 data sets. The model has an odd number of
parameters, so 20 itself is skipped.)

The test error falls, rises to a peak at the threshold of 20 parameters, and
falls again. That is double descent. The last column, the *travel*, is how
far the weights move from the start to the fit. It peaks in the same place.

![Weight space with two weights. A blue line holds every weight vector that fits one training point. A green arrow goes from the start to the nearest point of the line, of length 1.52; a dashed line to another fit on the line is 1.88 long.](../../figures/prelim-travel.png)

The travel, drawn for a model with two weights and one training point: every
weight vector on the blue line fits, and the travel is the distance from the
start to the nearest of them. Gradient descent walks that green arrow.

![Test error and travel against the number of parameters. Both peak where the model has as many parameters as training points.](../../../graphs/double_descent.png)

### What the blue and the green lines are

The two lines in the graph are two versions of the same model, and they
differ in one thing: how tall each wave is.

![A diagram in two rows, drawn by the notebook double_descent.ipynb. Top left, blue: the waves cos(k pi x) for k = 1, 2, 4 and 8, all of height 1; the larger k, the more wiggles. Top right, green: the same waves with wave k shrunk to height 1/k, so the fast waves are small. Bottom left: the blue model with 513 parameters through 20 noisy points is zero almost everywhere with a thin spike at each point, test error 0.307, travel 0.18. Bottom right: the green model with 513 parameters through the same points is a nearly straight line from point to point that follows the true curve, test error 0.026, travel 3.17.](../../figures/double-descent-two-feature-families.png)

**Top row: the building blocks.** The model adds up waves. Wave `k` is
`cos(kπx)` (and its partner `sin(kπx)`); on the inputs from -1 to 1 it goes
up and down `k` times. So `k` is a wiggle count: `k = 1` is one slow swell,
`k = 8` is eight quick ripples. A model with `P` parameters has the constant
and the waves `k = 1` to `(P - 1) / 2`, two parameters per `k`.

- **Blue:** every wave has height 1. A quick ripple is as big as a slow
  swell.
- **Green:** wave `k` has height `1/k`. The ripples are small. To put a
  ripple of height `c` into the curve, its weight must be `k × c`: the
  squiggly waves are expensive.

**Bottom row: what each model draws** through the same 20 noisy points
with 513 parameters, by the nearest fit (one data set, **measured**).

- **Blue draws spikes.** Every wave costs the same, so the cheapest way to
  hit 20 points is to pile up many ripples that cancel everywhere except at
  the points: a curve that is zero almost everywhere with a needle at each
  point. Its travel is tiny (0.18), and its test error (0.307) is that of
  predicting zero.
- **Green draws nearly straight lines from point to point.** Ripples are
  expensive, so the fit uses as little wiggle as it can. Its travel is
  larger (3.17, because every wave was shrunk and the weights must make up
  for it), and its test error is 0.026: it follows the true curve.

**Why straight lines.** With green features, the squared travel of a curve
`f` is, apart from the constant term, `(1/π²) ∫ f′(x)² dx`: the total
squared slope. (A calculation from the waves being orthogonal on `[-1, 1]`;
not yet in Lean. The picture agrees with it: among the curves through a set
of points, the one with the least total squared slope is the one made of
straight pieces.) So for green, the nearest fit is the least sloped curve
through the points, and travel *is* slope. For blue, travel counts every
wave alike and does not care about slope at all.

So the two lines peak at the same place, the threshold, and differ in how
low they go after it ("How low the second descent goes" below).

## What the three regions look like

One data set, fitted with 9, 21 and 513 parameters (**measured**):

![One data set of 20 noisy points and three fits: with 9 parameters a smooth curve that misses some points; with 21 a curve through every point that swings far out of the frame between them; with 513 a curve through every point that is a narrow spike at each point and zero in between.](../../../graphs/double_descent_three_fits.png)

- **9 parameters: too few.** A smooth curve that misses some points and
  follows the target. Test error 0.044.
- **21 parameters: just enough.** The curve passes through every point and
  swings out to about 1,200 between them. Travel 554, test error 172,000.
- **513 parameters: plenty.** The curve passes through every point with a
  travel of only 0.18. But it is zero almost everywhere and reaches each
  point by a narrow spike, so its test error, 0.31, is that of predicting
  zero. When every wave is equally cheap, spikes are the cheapest way to hit
  the points.

Those spikes are steep (largest slope 382, against the target's 3.8). The
picture resembles the "dimpled manifold" account of adversarial examples
(**recalled**: Shamir and others, about 2021): a decision boundary that lies
flat along the data with dimples around the training points. Whether the
cause is the same in deep networks is **open**.

## The one idea: some patterns are expensive

Write the model's values at the 20 training points as `A @ weights`. Each
column of `A` is one wave, sampled at the 20 points.

A **pattern** is a list of 20 numbers, a way the outputs could change, such
as "all up" or "up here, down at the neighbour". A pattern's **strength** is
how well the columns of `A` line up with it: the sum, over the columns, of
the squared overlap. Python: `np.sum((A.T @ u) ** 2)` for a pattern `u` of
length one.

- "All up" is strong: the constant wave and every slow wave overlap with it.
- "Up here, down at the close neighbour" is weak: hardly any wave tells two
  near points apart.

![Left: a heat map of the kernel for twelve training points, bright on the diagonal and with one bright off-diagonal pair for two close points. Right: two patterns as bars. All up has strength 12.7; up at one point and down at its close neighbour has strength 1.50; the weakest strength of all is 0.81.](../../figures/prelim-kernel-patterns.png)

Strength sets the **price** of a pattern. To move the outputs by `r` along a
pattern of strength `s`, the nearest fit moves the weights by

```
travel = r / √s
```

(**proved**). It works like a lever. At strength 100 a change of 1 costs a
travel of 0.1. At strength `10⁻¹⁰` it costs 100,000: huge weights that cancel
at the training points and not between them.

![Two weight-space pictures with the same residual of 1. Left: a long feature vector, strength 4, and the line of fits close to the start, travel 0.50. Right: a tiny feature vector, strength 0.0625, and the line of fits far away, travel 4.00.](../../figures/prelim-strength-price.png)

**By hand.** One training point, one wave, with value `a` at that point. To
reach the label `y` the weight must be `y / a`. The strength is `a²`, and the
travel is `y / a`. If `a = 0.001`, the weight is a thousand times the label.

## The theorem: the weakest pattern is weakest at the threshold

The **weakest strength** of a model is the strength of its hardest pattern.
(In matrix terms it is the smallest squared singular value of `A`:
`np.linalg.svd(A, compute_uv=False).min() ** 2`.)

> Add waves, or any other features, one at a time. The weakest strength
> falls until there are as many features as training points, and rises after
> (**proved**, for any features and any points).

Why:

- **Fewer features than points.** A new feature adds a new way to combine
  the old ones. Every old combination is still there (give the new feature
  weight zero), so the worst combination can only get worse.
- **More features than points.** A pattern's strength is a sum of squares,
  one per feature. A new feature adds one more square, so no strength can
  fall.
- **Exactly as many.** The matrix is square, and the two ways of measuring
  agree.

The theorem holds for any features, so the experiment can only fail if the
Lean definition and the computation disagree. The prediction, written before
the run, was: no step the wrong way, and the lowest value at 20 features. It
held in all 400 data sets (**measured**):

![The weakest strength against the number of features, on a log scale, for 30 data sets of 20 points and their median. Every curve falls to a sharp dip at 20 features and rises after it.](../../../graphs/double_descent_weakest_strength.png)

| features | 5 | 10 | 15 | 19 | **20** | 21 | 25 | 40 | 80 |
|---|---|---|---|---|---|---|---|---|---|
| median weakest strength | 4.6 | 0.60 | 0.0050 | 5.5e-7 | **5.0e-10** | 2.1e-8 | 2.3e-5 | 0.019 | 0.62 |

The theorem gives the place of the dip. Only the measurement says it is nine
orders of magnitude deep.

## Why the test error follows the travel

Two more proved facts tie the weakest pattern to the wild curve.

- **A short trip keeps the curve tame.** At any new input, the fitted curve
  differs from the starting curve by at most the size of the features there
  times the travel (**proved**). A wild curve needs a long trip.
- **A long trip needs a weak pattern.** If every pattern has strength at
  least `s`, the travel is at most the size of the labels divided by `√s`
  (**proved**).

So each pattern goes through three stages as features are added:

1. **Strength zero: out of reach.** The model cannot fit that part of the
   labels and leaves it alone. Noise there does no harm (**proved**).
2. **Strength small: reachable at a huge price.** The fit takes it anyway.
   If the pattern is mostly noise, the fit pays `r / √s` to copy the noise,
   and the curve is thrown off between the points. This is the peak.
3. **Strength large: cheap.** The same price is now small. This is the
   second descent. Adding features past the threshold never moves the fit
   further away (**proved**).

Being unable to fit the noise is safe. Being barely able to is the worst
case. Being easily able to is safe again.

## How low the second descent goes

It depends on which waves are cheap (**measured**):

| features | best error before the peak | error at 513 parameters |
|---|---|---|
| every wave at the same scale | 0.094 | 0.31 |
| wave `k` scaled by `1/k` | 0.099 | 0.073 |

With every wave equally cheap, the big model is the spiky one above, no
better than predicting zero. Scaling fast waves down makes smooth patterns
cheap, and the second descent ends below the first. The model has to be
large, and its cheap patterns have to be the right ones.

## A dense ReLU layer: the peak is where the rank reaches the points

The same experiment with the waves replaced by a dense ReLU layer: `P`
hidden units `relu(a x + b)`, with `a` and `b` drawn from the standard normal
(the usual random start), and only the output weights fitted, from zero. The
model is still linear in the weights it fits, so the travel is still exact.
The prediction was written before the run (Experiment 3 of the notebook):
both peaks at the same `P`, somewhere from 20 to 33, and a drop of at least
100 times by 513 parameters.

![Test error (top) and travel (bottom) against the number of output weights, log scales, for a dense ReLU layer with a random start (orange) and, thin and grey, the flat waves for comparison. The waves have one sharp peak at 20. The ReLU layer has no sharp peak: its test error rises slowly to about 0.75 between 49 and 257 units, and its travel peaks at 65. A dashed line at 256 marks where the rank of the ReLU features reaches the number of points.](../../../graphs/double_descent_relu.png)

| ReLU units | test error | travel | rank at the 20 points | weakest strength |
|---|---|---|---|---|
| 5 | 0.28 | 10 | 4 | (below the threshold) |
| 17 | 0.085 | 61 | 9 | (below the threshold) |
| 20 | 0.098 | 62 | 10 | 0 |
| 33 | 0.24 | 118 | 13 | 0 |
| 65 | 0.72 | **209** | 17 | 0 |
| 129 | 0.75 | 143 | 19 | 0 |
| 257 | **0.77** | 139 | 20 | 2 × 10⁻⁷ |
| 513 | 0.62 | 75 | 20 | 3 × 10⁻⁶ |

(**measured**, medians of 300 data sets; "0" is zero up to float rounding.
About 27% of the units are dead on every training point.)

**The prediction failed, on all three counts.** The test error peaks at 257
units, not 20 to 33; the travel peaks at 65, not with it; and the error falls
only 1.2 times from its peak to 513 units, not 100 times. By the stop rule
written before the run, this ReLU layer does **not** show the travel peak at
20 parameters.

**Why: 20 units are not 20 different features.** On one input, a ReLU unit
is a bent line, and the bend sits at `x = -b / a`. With `a` and `b` standard
normal, that bend falls outside the data (from -1 to 1) about half the
time. A unit bent outside the data is, on the data, either zero (dead) or a
straight line, and all straight lines together are worth only two features
(`1` and `x`). Two units bent in the same gap between neighbouring points
are nearly copies. So the rank, the number of really different features at
the training points, grows slowly: 10 at 20 units, 17 at 65, 20 only at
about 257.

**What this says about the theory.** The threshold is not "as many
parameters as points". It is "as many *different* features as points": the
rank. The weakest strength is exactly zero until the rank reaches 20, so no
exact fit exists and the "travel" is to the least-squares fit; it is tiny
but not zero only from 257 units on, where the test error peaks. The waves
reach full rank at 21 parameters, so for them the two counts agree. For the
ReLU layer they are an order of magnitude apart, and the peak is smeared
over the whole range between.

### Spreading the bends over the data

The obvious repair: draw each bend `t` uniform on `[-1, 1]` (unit
`relu(a (x - t))`, slope `a` standard normal), so that no unit is wasted
outside the data. This is Experiment 4 of the notebook, again with the
prediction written before the run: the rank reaches 20 within 20 to 65 units,
one shared peak of test error and travel in that range, and a drop of at least
10 times by 513 units.

![The same two graphs with a third line, purple, for the ReLU layer with its bends spread over the data. Its travel is a wide hump with its top at 20 units and 625, falling to 63 at 513 units. Its test error stays between 0.8 and 1.4 from 20 units to 513, with no second descent. The dashed line at 97 marks where the median rank reaches 20.](../../../graphs/double_descent_relu_spread.png)

| ReLU units, bends spread | test error | travel | rank at the 20 points | weakest strength |
|---|---|---|---|---|
| 9 | 0.078 | 135 | 8 | (below the threshold) |
| 20 | 1.30 | **625** | 14 | 0 |
| 41 | **1.37** | 401 | 18 | 0 |
| 65 | 1.34 | 403 | 19 | 0 |
| 97 | 1.28 | 249 | 20 | 2 × 10⁻⁹ |
| 257 | 0.87 | 117 | 20 | 1 × 10⁻⁶ |
| 513 | 0.84 | 63 | 20 | 6 × 10⁻⁶ |

(**measured**, medians of 300 data sets; only 5% of the units are dead now.)

**The prediction failed again, on three of its four parts.** The rank
reaches 20 at 97 units, not within 65; the test-error peak (41) and the
travel peak (20) are at different places; and the error falls only 1.6 times
after its peak. (The peak does lie in 20 to 65.) By the stop rule, spreading
the bends does **not** restore the sharp peak of the waves.

What the numbers do say:

- **The rank is still slow, for the same reason in a milder form.** A unit
  adds features only in the gap of its bend, so to touch most of the 19 gaps
  between neighbouring points takes many more than 19 units, the
  coupon-collector count. 20 units give a rank of only 14.
- **The travel does peak at 20 units** (625), the number of points, though
  the hump is wide and the rank there is only 14. The test error does not
  follow it: it is about 1 from 20 units on, and above the 0.32 of predicting
  zero.
- **There is no second descent in this range.** At 513 units the weakest
  strength is `6 × 10⁻⁶`, against 0.011 for the waves scaled by `1/k` and 202
  for the flat waves (Experiment 1). Smooth ReLU sums make the fast patterns
  very weak, so fitting the noise costs a long trip (63, against 3.2 for the
  `1/k` waves), and the test error stays high. That is the page's own price
  rule applied to a new set of features; I did not check it further, so read
  it as a reading of the numbers, not a result.

What is **open** here: a ReLU layer with a bias, or with units scaled so
that the fast patterns are not so weak; and a layer whose hidden weights are
trained too, which this page does not cover. Neither is run.

## Without noise: the peak almost disappears

The same four families, with the labels exactly the target and no noise
(Experiment 5 of the notebook, predictions written before the run).

![Test error (top) and travel (bottom) against the number of parameters for four families, solid lines without noise and thin dashed lines of the same colour with noise. Dashed, the waves peak at about 10 to the 5 at 20 parameters. Solid, the flat waves have a small bump at 19 parameters of about 0.33 and then climb slowly to 0.31; the waves scaled by 1/k have a small bump and then settle near 0.04; both ReLU layers fall steadily from 0.3 to about 0.001 with no bump at all.](../../../graphs/double_descent_noiseless.png)

| parameters | flat waves | `1/k` waves | ReLU, standard start | ReLU, bends spread |
|---|---|---|---|---|
| 9 | 0.065 | 0.069 | 0.087 | 0.048 |
| 19 | **0.33** | **0.21** | 0.020 | 0.014 |
| 21 | 0.16 | 0.16 | 0.021 | 0.015 |
| 65 | 0.24 | 0.038 | 0.0032 | 0.0015 |
| 513 | 0.31 | 0.039 | 0.0009 | 0.0005 |

(test error, **measured**, medians of 300 data sets.)

**Your intuition is mostly right.** Without noise, the error falls until
the model has about as many parameters as points and then flattens:

- **Both ReLU layers** fall steadily with no bump, to 0.0009 and 0.0005 and
  almost flat from 257 units on. A sum of bent lines can approximate a
  smooth curve as closely as you like, and with nothing to fit but a smooth
  curve, more units only help.
- **The `1/k` waves** have a small bump at the threshold (0.21, against 0.069
  at 9 parameters), then settle at about 0.04. That floor is not noise: the
  target's frequency `1.5π` is between two of the waves, so no sum of waves
  matches it, and 0.04 is the best the family can do.
- **The flat waves are the exception.** Their small bump (0.33 at 19) is
  followed by a climb back to 0.31, the needles of the noisy case: the
  nearest fit through exact points is still a needle at each point, so the
  extra parameters do not help.

**The noise is what makes the peak tall.** With noise, the waves peak near
`10⁵`; without it the same waves reach 0.33, five times their value at 9
parameters. The weakest pattern is as weak as before, but nothing lies along
it except the small part of the target that the waves cannot represent. The
travel still has a small hump near 19 for the waves, 3.2 for the `1/k` waves
against 2000 with noise. So the peak is a *noise* effect amplified by the
weakest strength; the weakest strength alone, with exact labels, makes only
a small bump.

**Predictions against measurement:** the test error at 513 was predicted at
least 0.25 for the flat waves (0.31, held), at most 0.1 for both ReLU layers
(0.0009 and 0.0005, held), and at most 0.03 for the `1/k` waves (0.039,
**failed**, close: the floor of the family is 0.04). The prediction that the
peak stays, at 19 or 21 and at least 100 times the value at 9, **failed**: it
is 5 times for the flat waves, and for the `1/k` waves the largest error is
the underfit one at 3 parameters, not the bump. I had expected the
mismatch of the target to act like noise; it does, but weakly.

## What to do

1. **Do not size a model near the number of training examples.** Stay well
   below or go well above. The old advice against "too many parameters" was
   about the left half of this curve; the real danger is having *just*
   enough.
2. **Check the weakest strength before training.** One SVD of the feature
   matrix. A value far below the rest warns of a peak before any test error
   is computed.
3. **Near the threshold, cap the price.** Stop early: gradient descent learns
   strong patterns first and weak ones last (**proved**), and early stopping
   cuts at least as hard as weight decay (**proved**). Or add weight decay
   `λ`, which keeps any pattern from costing more than about `r / (2√λ)`
   (**recalled**).
4. **Choose which patterns are cheap.** Scaling the fast waves down took the
   big model's error from 0.31 to 0.073. The scale of the features matters as
   much as their number.
5. **Report the travel next to the test error.** A peak in the error without
   a peak in the travel would be a different effect.
6. **Remember that the threshold counts training points.** More data moves
   it, and can move a model onto the peak (**recalled**: "sample-wise" double
   descent, Nakkiran and others, about 2019).

## What is not shown

- That the test error must peak at the threshold, or how high it goes. That
  is **measured**, for one model on one target.
- Whether the travel itself peaks there. The theorem says the hardest pattern
  is most expensive there; how much of the labels' noise lies along it
  depends on the data.
- How the curve moves at a new input as a formula (`overlap / s`). That is a
  calculation, not yet in Lean.
- Networks trained in every layer. Their features change during training, and
  none of this applies as stated (**open**).
- Anything new about double descent itself, which is well studied. What this
  page adds is the link to the travel, the distance the rest of this project
  measures.

## The theorems

The theorems are ordered from the top of the argument down. The first rests
on the most other theorems; the last rest on none. Each one lists what it
rests on, counted through the whole chain of Lean proofs (proofs of Mathlib
facts are not counted). The main theorem comes first because it combines
the three below it; the price theorems follow, then the bridge to the curve,
then the small facts.

Each theorem below is copied from its Lean file. A few words come up in all
of them:

- `predict` is the model as a linear map from weights to outputs, the
  matrix `A` of the page. `adjoint predict` is its transpose, `A.T`, and
  `predict (adjoint predict u)` is the kernel `A @ A.T` applied to `u`.
- `GET_RESIDUAL` is what is still missing at the start, `labels - A @ start`,
  and `GET_TRAVEL` is the distance from the start to the nearest fit.
- `kernel_inverse` with `kernel_inverse_works` says that every list of
  outputs can be produced: the model is at or past the threshold. Below it
  there is no fit for most labels, and the travel is not defined.
- `IS_STRETCHED_BY predict strength u` says that `u` is a pattern of the
  kernel with that strength: `A @ A.T @ u = strength * u`.

### The weakest strength dips at the threshold

[`DoubleDescentShape.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentShape.lean)

**Rests on 10 theorems of the repository:** `weakest_strength_of_a_square_map_equals_that_of_its_adjoint`, `floor_squared_is_at_most_weakest_strength`, `weakest_strength_gives_a_floor`, `weakest_strength_is_at_most_that_of_the_adjoint`, `feature_predict_equals_weighted_sum_of_columns`, `squared_length_of_correlations_equals_sum_of_squares`, `weakest_output_strength_rises_as_features_are_added`, `floor_passes_to_the_adjoint`, `weakest_weight_strength_falls_as_features_are_added`, `weakest_strength_is_at_least_zero`.

```lean
theorem weakest_strength_falls_until_the_threshold_and_rises_after
    [FiniteDimensional ℝ Outputs]
    (columns : ℕ → Outputs)
    (some_training_point : 0 < Module.finrank ℝ Outputs) :
    let point_count := Module.finrank ℝ Outputs
    let strength    := GET_WEAKEST_STRENGTH_AT columns
    let falls_until_the_threshold :=
      ∀ parameter_count bigger_count,
        1 ≤ parameter_count → parameter_count ≤ bigger_count →
        bigger_count ≤ point_count →
        strength bigger_count ≤ strength parameter_count
    let rises_after_the_threshold :=
      ∀ parameter_count bigger_count,
        point_count ≤ parameter_count → parameter_count ≤ bigger_count →
        strength parameter_count ≤ strength bigger_count
    falls_until_the_threshold ∧ rises_after_the_threshold := by
```

*Read aloud:* adding features one at a time, the weakest strength never rises
before the threshold and never falls after it.

The main theorem of the page. `columns j` is feature `j` sampled at the
training points, and `Outputs` has one coordinate per point, so its dimension
is the number of points. `GET_WEAKEST_STRENGTH_AT columns p` is the smallest
squared singular value of the first `p` columns. Nothing is assumed about the
features or the points, beyond there being at least one point. The proof joins
three theorems further down: falling on the left, rising on the right, and the
two sides agreeing in the middle.

### A weaker pattern costs at least as much

[`DoubleDescent.lean`](../../../lean/SquigglyLine/Networks/DoubleDescent.lean)

**Rests on 5 theorems of the repository:** `travel_along_a_direction_equals_residual_over_root_of_strength`, `root_of_squared_size_over_strength_equals_size_over_root`, `kernel_is_symmetric`, `length_of_pulled_back_solution_depends_on_kernel_only`, `travel_depends_on_the_kernel_only`.

```lean
theorem weaker_direction_needs_at_least_as_much_travel
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {strength : ℝ}
    {tolerance : ℝ}
    (strength_pos : 0 < strength)
    (tolerance_pos : 0 < tolerance)
    (strength_le_square : strength ≤ tolerance ^ 2)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_is_stretched : IS_STRETCHED_BY predict strength
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights)) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    residual_size / tolerance ≤ travel := by
```

*Read aloud:* if the pattern's strength is at most `ε²`, the trip is at least
`‖residual‖ / ε`.

The blow-up, stated as a lower bound. Pick any `ε`; once the strength falls
below `ε²`, no fit is closer than `‖residual‖ / ε`. As the strength goes to
zero, the travel has no upper limit. It follows from the price of a pattern
(below),
since `√s ≤ ε`.

### At the threshold the two measures agree

[`DoubleDescentShape.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentShape.lean)

**Rests on 5 theorems of the repository:** `floor_squared_is_at_most_weakest_strength`, `weakest_strength_gives_a_floor`, `weakest_strength_is_at_most_that_of_the_adjoint`, `floor_passes_to_the_adjoint`, `weakest_strength_is_at_least_zero`.

```lean
theorem weakest_strength_of_a_square_map_equals_that_of_its_adjoint
    [FiniteDimensional ℝ Space]
    [FiniteDimensional ℝ Image]
    [CompleteSpace Space]
    [CompleteSpace Image]
    [Nontrivial Space]
    (map : Space →L[ℝ] Image)
    (dimensions_agree : Module.finrank ℝ Space = Module.finrank ℝ Image) :
    let strength_of_map     := GET_WEAKEST_STRENGTH map
    let strength_of_adjoint := GET_WEAKEST_STRENGTH (adjoint map)
    strength_of_map = strength_of_adjoint := by
```

*Read aloud:* for a square matrix, the weakest weight combination and the
weakest output pattern have the same strength.

This is what joins the two halves: at `p = n` the matrix is square, and it
does not matter which side the weakest strength is measured on. In matrix
terms, `A.T @ A` and `A @ A.T` have the same smallest eigenvalue. The proof
avoids eigenvalues. If `A` keeps every vector at least `f` times its length,
`A` is one to one, so (being square) it is onto. Then for any output `u` there
is a `v` with `A @ v = u`, and `‖u‖² = (A.T @ u) · v` gives
`‖A.T @ u‖ ≥ f ‖u‖`. The same argument run backwards gives the other
direction.

### The price of a pattern

[`DoubleDescent.lean`](../../../lean/SquigglyLine/Networks/DoubleDescent.lean)

**Rests on 4 theorems of the repository:** `root_of_squared_size_over_strength_equals_size_over_root`, `kernel_is_symmetric`, `length_of_pulled_back_solution_depends_on_kernel_only`, `travel_depends_on_the_kernel_only`.

```lean
theorem travel_along_a_direction_equals_residual_over_root_of_strength
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {strength : ℝ}
    (strength_pos : 0 < strength)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_is_stretched : IS_STRETCHED_BY predict strength
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights)) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let price         := √strength  -- travel is residual over `√strength`
    travel = residual_size / price := by
```

*Read aloud:* if everything still missing lies along one pattern of strength
`s`, the trip to the nearest fit is exactly `‖residual‖ / √s`.

This is the formula `travel = r / √s` that the page is built on. The proof
writes down the nearest fit, `start + A.T @ (residual / s)`, and measures it.
Its squared length is `residual · residual / s`, because `A.T` stretches a
pattern of strength `s` by `√s`. The theorem asks for the whole residual to lie
along one pattern; that is what makes the answer exact.

### A long trip needs a weak pattern

[`DoubleDescent.lean`](../../../lean/SquigglyLine/Networks/DoubleDescent.lean)

**Rests on 4 theorems of the repository:** `floor_times_preimage_length_is_at_most_residual_length`, `root_of_squared_size_over_strength_equals_size_over_root`, `length_of_pulled_back_solution_depends_on_kernel_only`, `travel_depends_on_the_kernel_only`.

```lean
theorem travel_is_at_most_residual_over_root_of_kernel_floor
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {kernel_floor : ℝ}
    (kernel_floor_pos : 0 < kernel_floor)
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let floor_root    := √kernel_floor  -- the exchange rate of the weakest direction
    travel ≤ residual_size / floor_root := by
```

*Read aloud:* if every pattern has strength at least `s`, the trip is at most
`‖residual‖ / √s`.

The upper bound to go with the exact price. `kernel_above_floor` says every
output pattern has strength at least `kernel_floor` (`u · A @ A.T @ u` is
`‖A.T @ u‖²`). Then no part of the residual is expensive, and the whole trip
is cheap. Read with the dip theorem: far from the threshold the floor is high,
so the travel is small whatever the labels are.

### One training point

[`DoubleDescent.lean`](../../../lean/SquigglyLine/Networks/DoubleDescent.lean)

**Rests on 4 theorems of the repository:** `pulling_back_scales_the_squared_length`, `one_training_point_has_tight_features`, `outputs_change_at_most_root_of_squared_length_times_step`, `travel_equals_residual_over_root_of_squared_length`.

```lean
theorem travel_for_one_point_equals_error_over_feature_length
    {feature_vector : Weights}
    (feature_vector_ne_zero : feature_vector ≠ 0)
    (label : ℝ)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights ℝ := innerSL ℝ feature_vector
    let travel         := GET_TRAVEL linear_predict label start_weights
    let error          := |label - inner ℝ feature_vector start_weights|
    let feature_length := ‖feature_vector‖
    travel = error / feature_length := by
```

*Read aloud:* with one training point, the trip is the error divided by the
length of the point's feature vector.

The by-hand example of the page, for any number of features. The model's
output is the inner product of the weights with `feature_vector`. There is one
pattern, its strength is `‖feature_vector‖²`, and the price formula gives
`error / ‖feature_vector‖`. More features at the point make the vector longer
and the trip shorter.

### A short trip keeps the curve tame

[`DoubleDescent.lean`](../../../lean/SquigglyLine/Networks/DoubleDescent.lean)

**Rests on 3 theorems of the repository:** `output_moves_at_most_length_times_distance`, `length_of_pulled_back_solution_depends_on_kernel_only`, `travel_depends_on_the_kernel_only`.

```lean
theorem fit_near_the_start_is_tame_everywhere
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel := GET_TRAVEL linear_predict labels start_weights
    ∃ weights : Weights,
      let fits_the_data := predict weights = labels
      let output_change := GET_OUTPUT_CHANGE weights start_weights
      let allowed       := fun features : Weights => ‖features‖ * travel
      let is_tame       := ∀ features, output_change features ≤ allowed features
      fits_the_data ∧ is_tame := by
```

*Read aloud:* there is a fit whose output at any new input moves from the
start by at most the length of that input's features times the travel.

This is the bridge from the travel to the test error. `features` is any new
input, written as its feature vector, and `GET_OUTPUT_CHANGE` is how far the
fitted output there moved from the starting output. The proof is one line of
Cauchy–Schwarz: the change is `features · (weights - start)`, at most
`‖features‖ × ‖weights - start‖`. So a curve can only go wild between the
points if the trip was long.

### Above the threshold, a new feature can only strengthen it

[`DoubleDescentShape.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentShape.lean)

**Rests on 2 theorems of the repository:** `feature_predict_equals_weighted_sum_of_columns`, `squared_length_of_correlations_equals_sum_of_squares`.

```lean
theorem weakest_output_strength_rises_as_features_are_added
    [Nontrivial Outputs]
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (bigger_count : ℕ)
    (count_grows : parameter_count ≤ bigger_count) :
    let predict        := MAKE_FEATURE_PREDICT columns parameter_count
    let bigger_predict := MAKE_FEATURE_PREDICT columns bigger_count
    GET_WEAKEST_STRENGTH (adjoint predict)
      ≤ GET_WEAKEST_STRENGTH (adjoint bigger_predict) := by
```

*Read aloud:* the weakest output pattern of a model with more features is at
least as strong as that of a model with fewer.

Now the least is taken over output patterns `u`, through `A.T`. The strength
of `u` is `‖A.T @ u‖²`, the sum over the features of the squared overlap of
each feature with `u`. A new feature adds one square and removes none, so
every pattern's strength rises or stays, and so does the least of them. This
is the right measure once there are more features than points: below the
threshold some pattern has no overlap with any feature, and this least is
zero.

### Below the threshold, a new feature can only weaken it

[`DoubleDescentShape.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentShape.lean)

**Rests on 1 theorem of the repository:** `feature_predict_equals_weighted_sum_of_columns`.

```lean
theorem weakest_weight_strength_falls_as_features_are_added
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (bigger_count : ℕ)
    (some_feature : 1 ≤ parameter_count)
    (count_grows : parameter_count ≤ bigger_count) :
    let predict        := MAKE_FEATURE_PREDICT columns parameter_count
    let bigger_predict := MAKE_FEATURE_PREDICT columns bigger_count
    GET_WEAKEST_STRENGTH bigger_predict ≤ GET_WEAKEST_STRENGTH predict := by
```

*Read aloud:* the hardest unit weight vector of a model with more features is
at least as hard as that of a model with fewer.

`GET_WEAKEST_STRENGTH map` is the least value of `‖map v‖²` over unit
vectors `v`. Here it is taken over weight vectors: the weakest way to combine
the features. A unit weight vector of the smaller model, padded with zeros
for the new features, is a unit weight vector of the bigger one with the same
prediction. So the bigger model has every option the smaller one had, and its
least value can only be lower. (The theorem holds for any counts; it is the
right measure while there are fewer features than points.)

### Strong patterns are learned first

[`SpectralBias.lean`](../../../lean/SquigglyLine/Supporting/Training/SpectralBias.lean)

**Rests on 1 theorem of the repository:** `larger_rate_leaves_a_smaller_share`.

```lean
theorem strong_directions_first
    {learning_rate : ℝ}
    {weak_strength : ℝ}
    {strong_strength : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (weak_le_strong : weak_strength ≤ strong_strength)
    (strong_rate_le_one : learning_rate * strong_strength ≤ 1)
    (step_count : ℕ) :
    let strong_rate  := learning_rate * strong_strength
    let weak_rate    := learning_rate * weak_strength
    let strong_share := (1 - strong_rate) ^ step_count
    let weak_share   := (1 - weak_rate) ^ step_count
    strong_share ≤ weak_share := by
```

*Read aloud:* after any number of steps of gradient descent, a strong pattern
has at most as much of its error left as a weak one.

Gradient descent shrinks the error along a pattern of strength `s` by the
factor `1 - learning_rate × s` at every step. A strong pattern shrinks faster.
So the expensive patterns, the ones that make the peak, are the last to be
fitted, and stopping early leaves them mostly unfitted. The condition
`learning_rate × strong_strength ≤ 1` keeps the step from overshooting.

### Early stopping cuts at least as hard as weight decay

[`WeightDecay.lean`](../../../lean/SquigglyLine/Supporting/Training/WeightDecay.lean)

**Rests on 1 theorem of the repository:** `learning_does_run_out`.

```lean
theorem early_stopping_leaves_at_most_what_weight_decay_leaves
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let stopped_share := (1 - rate) ^ step_count
    let ridge_share   := 1 / (1 + step_count * rate)
    stopped_share ≤ ridge_share := by
```

*Read aloud:* along any pattern, the share of the error left after `t` steps
is at most the share that weight decay of a matching strength leaves.

`rate` is `learning_rate × s` for one pattern. `(1 - rate) ^ t` is what `t`
steps of gradient descent leave; `1 / (1 + t × rate)` is what weight decay
with penalty `1 / (t × learning_rate)` leaves. The first is never larger. So
stopping after `t` steps refuses an expensive pattern at least as firmly as
weight decay does, which is the advice "near the threshold, cap the price".

### Strength zero: out of reach

[`DoubleDescent.lean`](../../../lean/SquigglyLine/Networks/DoubleDescent.lean)

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem no_fit_along_a_direction_of_zero_strength
    (predict : Weights →L[ℝ] Outputs)
    {residual : Outputs}
    (residual_ne_zero : residual ≠ 0)
    (kernel_kills_residual : predict (adjoint predict residual) = 0) :
    let can_be_produced := ∃ step : Weights, predict step = residual
    ¬ can_be_produced := by
```

*Read aloud:* a pattern of strength zero cannot be produced by any change of
the weights.

The other end of the scale. If `A @ A.T @ u = 0`, then `A.T @ u = 0`: no
feature overlaps with `u` at all. Every output the model can make is then
perpendicular to `u`, so `u` itself is not one of them. Noise along such a
pattern is ignored, which is why the region below the threshold is safe.

### More features never move the fit away

[`LinearModel.lean`](../../../lean/SquigglyLine/Networks/LinearModel.lean)

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem more_weights_never_move_the_fit_away
    (extra_predict : LinearPredictor ExtraWeights Outputs)
    (some_weights_fit : ∃ weights, predict weights = labels) :  -- otherwise there is no nearest fit to speak of
    let bigger_predict := predict.coprod extra_predict          -- the outputs of the old and the new weights, added
    let bigger_start   := (start_weights, (0 : ExtraWeights))   -- the new weights start at zero
    let travel_of_bigger_model :=
      GET_TRAVEL bigger_predict labels bigger_start
    let travel_of_smaller_model :=
      GET_TRAVEL predict labels start_weights
    travel_of_bigger_model ≤ travel_of_smaller_model := by
```

*Read aloud:* once a model can fit the data, adding weights that start at
zero never makes the nearest fit further away.

The second descent of the travel. `predict.coprod extra_predict` is the bigger
model: the old outputs plus those of the new weights. Every fit of the smaller
model is a fit of the bigger one, with the new weights left at zero, at the
same distance. So the nearest fit of the bigger model is at least as near.
