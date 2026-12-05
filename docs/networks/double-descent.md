# Double descent, as the travel peak

**Proofs:** [`DoubleDescent.lean`](../../lean/SquigglyLine/Networks/DoubleDescent.lean), [`DoubleDescentShape.lean`](../../lean/SquigglyLine/Networks/DoubleDescentShape.lean), [`LinearModel.lean`](../../lean/SquigglyLine/Networks/LinearModel.lean).
**Experiments:** [`double_descent.ipynb`](../../experiments/scripts_moved/double_descent.ipynb).

> When a model has exactly as many parameters as training points, some
> pattern in the labels becomes possible to fit but very expensive. The fit
> pays for it with huge weights, and the curve goes wild between the points.
> With fewer parameters the pattern is out of reach; with more it is cheap.

Each claim is marked **proved** (in Lean; the names are in the table at the
end), **measured** (in the notebook), **recalled** (from the literature, not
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

![Test error and travel against the number of parameters. Both peak where the model has as many parameters as training points.](../../graphs/double_descent.png)

## What the three regions look like

One data set, fitted with 9, 21 and 513 parameters (**measured**):

![One data set of 20 noisy points and three fits: with 9 parameters a smooth curve that misses some points; with 21 a curve through every point that swings far out of the frame between them; with 513 a curve through every point that is a narrow spike at each point and zero in between.](../../graphs/double_descent_three_fits.png)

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

Strength sets the **price** of a pattern. To move the outputs by `r` along a
pattern of strength `s`, the nearest fit moves the weights by

```
travel = r / √s
```

(**proved**). It works like a lever. At strength 100 a change of 1 costs a
travel of 0.1. At strength `10⁻¹⁰` it costs 100,000: huge weights that cancel
at the training points and not between them.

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

![The weakest strength against the number of features, on a log scale, for 30 data sets of 20 points and their median. Every curve falls to a sharp dip at 20 features and rises after it.](../../graphs/double_descent_weakest_strength.png)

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

## The Lean theorems

| Claim | Theorem | File |
|---|---|---|
| The price of a pattern is `r / √s` | `travel_along_a_direction_equals_residual_over_root_of_strength` | `DoubleDescent.lean` |
| A weaker pattern costs at least as much | `weaker_direction_needs_at_least_as_much_travel` | `DoubleDescent.lean` |
| Strength zero: out of reach | `no_fit_along_a_direction_of_zero_strength` | `DoubleDescent.lean` |
| One point: travel is error over feature length | `travel_for_one_point_equals_error_over_feature_length` | `DoubleDescent.lean` |
| The weakest strength dips at the threshold | `weakest_strength_falls_until_the_threshold_and_rises_after` | `DoubleDescentShape.lean` |
| Below the threshold it falls | `weakest_weight_strength_falls_as_features_are_added` | `DoubleDescentShape.lean` |
| Above the threshold it rises | `weakest_output_strength_rises_as_features_are_added` | `DoubleDescentShape.lean` |
| At the threshold the two measures agree | `weakest_strength_of_a_square_map_equals_that_of_its_adjoint` | `DoubleDescentShape.lean` |
| A short trip keeps the curve tame | `fit_near_the_start_is_tame_everywhere` | `DoubleDescent.lean` |
| A long trip needs a weak pattern | `travel_is_at_most_residual_over_root_of_kernel_floor` | `DoubleDescent.lean` |
| More features never move the fit away | `more_weights_never_move_the_fit_away` | `LinearModel.lean` |
| Strong patterns are learned first | `strong_directions_first` | `SpectralBias.lean` |
| Early stopping cuts at least as hard as weight decay | `early_stopping_leaves_at_most_what_weight_decay_leaves` | `WeightDecay.lean` |
