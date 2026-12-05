# Double descent, as the travel peak

**Proofs:** [`DoubleDescent.lean`](../../lean/SquigglyLine/Networks/DoubleDescent.lean), [`DoubleDescentShape.lean`](../../lean/SquigglyLine/Networks/DoubleDescentShape.lean), [`LinearModel.lean`](../../lean/SquigglyLine/Networks/LinearModel.lean).

## Preliminaries

The words this page uses, for a model that is linear in its weights (the
Fourier model of the experiments is one). Each statement below is marked
**proved** (in `lean/`), **measured** (by
`experiments/scripts_moved/double_descent.ipynb`) or **open**. Each word has
a definition and, after *Think of it as*, a picture to hold on to.

- **Features and the feature matrix.** A feature is a fixed function of the
  input, such as `cos πx`. With `n` training points and `p` features, the
  feature matrix `A` has one row per point and one column per feature: entry
  `(i, j)` is feature `j` at point `i`. The model's outputs on the training
  points are `A @ weights`.
  *Think of it as* a set of fixed shapes, one per column, and the weights as
  the amount of each shape you mix in. The model can only draw curves that
  are mixtures of its shapes.
- **Threshold.** The number of features equal to the number of training
  points, `p = n`.
  *Think of it as* the point where the knobs just match the constraints.
  With fewer knobs than points you cannot hit every point. With exactly as
  many there is usually one way, and it may be a contorted one. With more,
  there are many ways, and you can pick a relaxed one.
- **Start and residual.** Training starts from some weights, here zero. The
  residual is what is still missing at the start: `labels - A @ start`.
  *Think of it as* the to-do list: how far each training output is from its
  label before any training.
- **Fit and travel.** A fit is a weight vector whose outputs equal the labels
  at every training point. The travel is the distance in weight space from
  the start to the nearest fit, `‖fit - start‖`. Gradient descent from the
  start ends at that nearest fit, so the travel is how far training moves the
  weights.
  *Think of it as* the effort training spends. A short trip changes the
  curve a little everywhere; a long trip can change it a lot between the
  points, where no label holds it in place.
- **Kernel.** `K = A @ A.T`, an `n × n` matrix. Entry `(i, k)` says how much
  the features at points `i` and `k` agree.
  *Think of it as* a table of who drags whom: nudge the weights to move the
  output at point `i`, and entry `(i, k)` says how much point `k` moves with
  it. Two points whose features look alike are hard to move apart.
- **Strength.** Take a pattern of outputs `u` on the training points, scaled
  to length one. Its strength is `‖A.T @ u‖²`: the sum, over the features,
  of the squared match between that feature's column and `u`. For a direction
  of the kernel (`K @ u = strength * u`) it is the eigenvalue.
  *Think of it as* how many shapes are pulling in that pattern's direction.
  "Raise every point together" is strong when many shapes are smooth. "Up at
  this point, down at its close neighbour" is weak, because almost no shape
  tells two near points apart.
- **The price of a direction.** To change the outputs by `r · u` along a
  direction of strength `s`, the nearest fit moves the weights by `r / √s`
  (**proved**:
  `travel_along_a_direction_equals_residual_over_root_of_strength`).
  *Think of it as* a lever. A strong direction is a long lever: a small push
  of the weights moves the outputs a lot. A weak one is a short lever: at
  strength `10⁻¹⁰` a residual of 1 costs a travel of 100,000, with huge
  weights that cancel at the training points and not between them.
- **Weakest strength.** The strength of the hardest pattern, the smallest
  over all unit `u`. It is the smallest squared singular value of `A`. Below
  the threshold the same number is measured on the weights as
  `min ‖A @ v‖²` over unit weight vectors `v`. Python:
  `np.linalg.svd(A, compute_uv=False).min() ** 2`.
  *Think of it as* the weakest link. If the noise in the labels has any part
  along that pattern, the fit must pay the highest price for it.

**The smallest example.** One training point whose features have the values
`f`. The only pattern is "output 1 at that point", its strength is `‖f‖²`,
and the travel is the error divided by `‖f‖` (**proved**:
`travel_for_one_point_equals_error_over_feature_length`). More features at
that point mean a longer lever and a shorter trip.

## What double descent is

Fit a model to noisy data and score it on fresh data, for models of growing
size. The test error falls, then rises to a peak, then falls again. The peak
sits where the model has just enough parameters to fit every training point.

**The theorem.** What is proved is the shape of the quantity behind the peak,
for any features and any training points
(`weakest_strength_falls_until_the_threshold_and_rises_after`, in
[`DoubleDescentShape.lean`](../../lean/SquigglyLine/Networks/DoubleDescentShape.lean)).
Add features one at a time. With `p` features and `n` training points the
model is a matrix with `n` rows and `p` columns. Its *weakest strength* is the
squared length it gives the hardest unit vector, the direction that is
hardest to fit.

- **Up to the threshold, `p ≤ n`:** each new feature can only lower the
  weakest strength. A unit weight vector of the smaller model, padded with a
  zero for the new feature, is one of the bigger model and predicts the same
  thing (`weakest_weight_strength_falls_as_features_are_added`).
- **After it, `p ≥ n`:** each new feature can only raise it. The strength of
  an output direction is a sum of squares, one per feature, and a new feature
  adds a square (`weakest_output_strength_rises_as_features_are_added`).
- **At the threshold, `p = n`:** the matrix is square and the two sides give
  the same number (`weakest_strength_of_a_square_map_equals_that_of_its_adjoint`;
  in matrix terms, the smallest eigenvalue of `A.T @ A` equals that of
  `A @ A.T`).

So the weakest strength is at its smallest at the threshold. A fit along a
direction of strength `s` costs the residual over `√s` in travel
(`travel_along_a_direction_equals_residual_over_root_of_strength`), so the
price of the hardest direction peaks at the threshold. A fit can only be wild
if its travel is large (`fit_near_the_start_is_tame_everywhere`). Whether the
travel itself peaks there depends on how much of the residual lies along the
hardest direction, which the theorem does not say. Past it, more weights never move the nearest fit further away
(`more_weights_never_move_the_fit_away`, in
[`LinearModel.lean`](../../lean/SquigglyLine/Networks/LinearModel.lean)),
which is the second descent of the travel.

What the theorem also does not say: how deep the dip is, or how large the
test error gets at the peak. Those depend on the data and the features, and they
are **measured** below.

![The weakest strength against the number of features, on a log scale, for 30 data sets of 20 points and their median. Every curve falls to a sharp dip at 20 features and rises after it.](../../graphs/double_descent_weakest_strength.png)

The graph checks the theorem with numbers (**measured**, Experiment 2 of the
notebook). Features are added one at a time, `1, cos πx, sin πx, cos 2πx, …`,
to 20 random points. Over 200 data sets, with flat and with decaying features,
no step went the wrong way, and the smallest value was at 20 features every
time. The median weakest strength:

| features | 5 | 10 | 15 | 19 | **20** | 21 | 25 | 40 | 80 |
|---|---|---|---|---|---|---|---|---|---|
| flat | 4.6 | 0.60 | 0.0050 | 5.5e-7 | **5.0e-10** | 2.1e-8 | 2.3e-5 | 0.019 | 0.62 |

The dip is deep: about nine orders of magnitude below the value at 5
features. The theorem gives only its place.

## The experiment

The same Fourier model as before, now fitted and tested: 20 noisy training
points from a smooth target, 300 data sets per model size.

- With fewer parameters than points no exact fit exists, so the model is
  fitted by least squares.
- With more, the fit is the one nearest to the start. That is the fit
  gradient descent reaches. The start is zero.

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

(**measured**; medians.) The test error falls to 0.094, climbs to 83,800 at 21
parameters, and falls back. That is double descent. The travel climbs and
falls with it and peaks at the same place.

![Test error and travel against the number of parameters. Both peak where the model has as many parameters as training points.](../../graphs/double_descent.png)

## Three fits of one data set

The table above gives medians. One data set shows what each part of the curve looks like.
Below are 20 noisy training points (seed 9) and the fits with flat features at 9, 21 and 513
parameters, by the same rules as the table (**measured**, by the section "Figure: three fits
of one data set" of the notebook).

![One data set of 20 noisy points and three fits: with 9 parameters a smooth curve that misses some points; with 21 a curve through every point that swings far out of the frame between them; with 513 a curve through every point that is a narrow spike at each point and zero in between.](../../graphs/double_descent_three_fits.png)

| parameters | features | test error | travel | largest slope | share of `[-1, 1]` within 0.05 of zero |
|---|---|---|---|---|---|
| 9 | flat | 0.044 | 0.79 | 7.7 | 0.03 |
| 21 | flat | 172,000 | 554 | 17,300 | 0.01 |
| 513 | flat | 0.31 | 0.18 | 382 | 0.81 |
| 513 | term `k` scaled by `1/k` (not drawn) | 0.026 | 3.2 | 38 | 0.06 |

(**measured**, one data set, so the numbers differ from the medians above. The target's
largest slope is 3.8.)

- **Under-parameterized (9).** No exact fit exists. Least squares gives a smooth curve that
  misses some points by up to 0.82 and follows the target.
- **At the threshold (21).** The fit passes through every point and swings out to about
  1,200 between them. This is the peak: the travel is 554, and the weak direction of the
  section "The peak itself, exactly" is paid for everywhere between the points.
- **Over-parameterized (513).** The fit passes through every point with a travel of only
  0.18, and is calm in size, but not smooth: it is zero almost everywhere (81% of the
  interval) and reaches each point by a narrow spike. This is what the section "How low the
  second descent goes" calls spiky, and why its error, 0.31, is that of predicting zero.

The spikes are steep. The largest slope of the 513-parameter fit is 382, a hundred times the
target's, so near a training point a move of about 0.002 in the input changes the output by
more than the target's whole range. In the terms of this book that is a large slope charge
(the sandwich of chapter 28, and `input_noise_is_a_charge_on_slope`). With term `k` scaled
by `1/k` the same 513 parameters give a smooth fit (largest slope 38, near zero on only 6%
of the interval): the spikes come from every frequency being equally cheap.

The picture resembles the "dimpled manifold" account of adversarial examples (**recalled**:
Shamir and others, about 2021; not checked): a trained classifier's decision boundary lies
almost flat along the data, with dimples around the training points, so a short step off the
data crosses it. Here the setting is one input and regression, and the dimples have a known
cause, the nearest fit with a flat spectrum. Whether the same cause is at work in deep
networks is **open**.

## Why the two peaks are one peak

Two short facts connect them.

**A fit that is near the start stays near it everywhere.** The fitted function
at any new input differs from the starting function by at most the size of
the features at that input, times the travel (**proved**:
`fit_near_the_start_is_tame_everywhere`). So a small travel means a tame function between the
data points. A large travel is the only way the function can go wild.

**The travel is large exactly when the kernel has a weak direction.** If the
kernel is at least `c` in every direction, the travel is at most the size of
the labels divided by `√c` (**proved**: `travel_is_at_most_residual_over_root_of_kernel_floor`). At the
threshold the model has just enough features to reach every label, and some
direction is reachable only barely. There `c` is tiny: 0.00000007 at 21
parameters, against 202 at 513 (**measured**).

Put together: at the threshold some combination of labels can only be reached
by enormous coefficients. The noise in the labels has a part in that
direction, the fit obeys it, and the function swings wildly between the
points. With more parameters every direction becomes easy, the travel
shrinks, and the function calms down.

So the second descent is the same fact as "a bigger model starts nearer to a
fit". The peak is the one place where the fit is furthest away.

## The peak itself, exactly

The two facts above are bounds. The peak can be stated exactly by following
one direction.

Think of the labels as a list of numbers, one per training point. Pick one
pattern in that list: for instance "up, down, up, down". Call it a direction.
The model's features are either able to produce that pattern or not, and if
they are, they do it with some strength. Call the strength `λ`. Formally `λ`
is how much the kernel stretches that direction.

There are three cases, and they are the three parts of the curve.

1. **Strength zero: out of reach.** No setting of the parameters produces the
   pattern. The model cannot fit that part of the labels, so it leaves it
   alone. Whatever noise lies in that direction does no harm
   (**proved**: `no_fit_along_a_direction_of_zero_strength`).

2. **Strength small: reachable, at a huge price.** Now a fit exists, and the
   model takes it. The distance to that fit is exactly

   ```
   travel = (size of the pattern in the labels) / sqrt(λ)
   ```

   and the fitted function's output at any new input moves by exactly

   ```
   shift = (overlap of the new input with the pattern) / λ
   ```

   The first formula is **proved** (`travel_along_a_direction_equals_residual_over_root_of_strength`), and so is the
   blow-up: a strength of at most `ε²` forces a travel of at least the size of
   the pattern divided by `ε` (`weaker_direction_needs_at_least_as_much_travel`). The second formula is
   a calculation, not yet in Lean. As `λ` goes to zero both grow without
   bound. This is the peak. The model has just become able to fit a pattern, the pattern is
   mostly noise, and fitting it costs coefficients so large that the function
   is thrown far off everywhere else.

3. **Strength large: cheap.** The same two formulas now give small numbers.
   This is the second descent.

Adding parameters only ever adds strength. A direction starts out of reach,
becomes barely reachable, then easily reachable. Past the threshold, adding
parameters never moves the fit further away (**proved** earlier:
`more_weights_never_move_the_fit_away`).

So double descent is one direction crossing from "cannot" through "barely
can" to "easily can". Being unable to fit noise is safe. Being barely able to
is the worst case. Being easily able to is safe again.

### The smallest example

One training point and one parameter. The model's output is `a × θ`, where `a`
is the feature. To fit the label `y` the parameter must be `y / a`.

- `a = 0`: no fit. The model ignores the label.
- `a` small: the fit is `y / a`, enormous. At a new input with feature `b` the
  output is `b × y / a`, also enormous.
- `a` large: the fit is small.

With more parameters the feature becomes a list `(a₁, a₂, …)`, the strength is
`a₁² + a₂² + …`, and it can only grow as terms are added (**proved**:
`one_training_point_has_tight_features`; the travel is then the error divided by the length of
the feature list, `travel_for_one_point_equals_error_over_feature_length`).

## How low the second descent goes

It depends on which terms are cheap.

| features | best error before the peak | error at 513 parameters |
|---|---|---|
| every term at the same scale | 0.094 | 0.31 |
| term `k` scaled by `1/k` | 0.099 | 0.073 |

(**measured**.) With every term equally cheap, the fit far past the threshold
is spiky: it hits each training point and returns to zero in between. Its
error, 0.31, is that of predicting zero everywhere, which is 0.32. With high
frequencies made expensive, the nearest fit is a smooth one, and the second
descent ends below the first. The model must be large, and its cheap
directions must be the right ones.

This is the earlier remark about flat and decaying spectra, now with test
error attached.

## What this does and does not show

- It is shown for one model, linear in its parameters, on one target.
- The proved facts say where the weakest strength dips (at the threshold, for
  any features and data), what a weak direction costs, and why a small travel
  keeps the function tame. They do not prove that the test error must peak at
  the threshold, or how high. That is **measured**.
- Nothing here is new. Double descent in models of this kind is well studied.
  What this adds is the link to the distance we had already been measuring.
- For networks trained in every layer the kernel moves during training, and
  none of this applies as stated. That is **open**.

## Takeaways

### What is vindicated

- **The travel is the right thing to watch.** The test error and the travel
  peak together (**measured**), and the place of the peak is not a quirk of
  this model: for any features and any training points the weakest strength
  is lowest at the threshold (**proved**,
  `weakest_strength_falls_until_the_threshold_and_rises_after`).
- **The old advice against fitting with just enough parameters.** The
  classical U-shaped curve was the left half of the picture. What it warned
  against is real, but the danger is not "many parameters"; it is "exactly
  enough". Every training point is then pinned by a contorted mixture of
  shapes.
- **The modern habit of going big, with a condition.** Past the threshold,
  more weights never move the nearest fit further away (**proved**,
  `more_weights_never_move_the_fit_away`). But size alone did not help here:
  with flat features, 513 parameters gave an error of 0.31, no better than
  predicting zero (**measured**). The second descent goes below the first only
  when the cheap directions are the right ones.
- **Gradient descent's own caution.** Weak directions are learned last
  (**proved**: `strong_directions_first`,
  `each_direction_runs_on_its_own_clock`). The expensive patterns are the
  ones training reaches for at the end, which is why stopping early helps.

### What to do differently

1. **Do not size a model near the number of training examples.** If you must
   choose, stay well below or go well above.
2. **Measure the weakest strength before training.** It is one SVD of the
   feature matrix: `np.linalg.svd(A, compute_uv=False).min() ** 2`. A value
   many orders of magnitude below the others warns of a peak before any test
   error is computed.
3. **Near the threshold, cap the price.** Stop early: early stopping leaves
   at most what weight decay leaves (**proved**,
   `early_stopping_leaves_at_most_what_weight_decay_leaves`). Or add weight
   decay: it raises every strength by the penalty `λ`, so no direction costs
   more than about `r / (2√λ)` (recalled, not proved here).
4. **Choose which directions are cheap.** Scaling term `k` of the Fourier
   features by `1/k` made smooth patterns cheap, and turned a spiky fit with
   error 0.31 into a smooth one with error 0.073 (**measured**). The choice of
   features, or of their scales, matters as much as their number.
5. **Report the travel and the weakest strength next to the test error.** A
   test-error peak without a travel peak would be a different effect and
   should be flagged, not explained by this page.
6. **Remember that the threshold counts training points.** Adding data moves
   it. A model that was safely over the threshold can land on it after more
   data is collected, and then get worse (recalled: "sample-wise" double
   descent, Nakkiran et al., about 2019; not checked here).

### How this page was made, and what to keep

- **Ask for the theorem that captures the definition.** The first note on
  this topic claimed a link to double descent and derived nothing. Asking
  which statement captures "what double descent is" gave a sharper and more
  general result than the two inequalities: the place of the dip, for any
  features.
- **A proof gives the place, not the size.** The dip is nine orders of
  magnitude deep in the experiment. Only the measurement says so. Keep the
  two labels apart.
- **Write the prediction and the stop rule before the run.** The shape check
  could have failed (one wrong-way step would have stopped it). It had zero
  in 400 data sets, so it counts as evidence.
- **Open:** whether any of this survives in networks trained in every layer,
  where the kernel moves during training.
