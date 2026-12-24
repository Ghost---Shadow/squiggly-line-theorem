# Double descent, as the travel peak

**Proofs:** [`DoubleDescent.lean`](../double-descent/DoubleDescent.lean), [`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean), [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean).
**Experiments:** [`double_descent.ipynb`](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb), and the checks of single claims in [`double_descent_travel_peak.ipynb`](double_descent_travel_peak.ipynb), with its [predictions](PREDICTIONS-double-descent-followup.md).

> **Why it matters.** The peak of the curve stops being a mystery once it is read as the cost of moving
> the weights a long way.
>
> **Where it fits.** The Learning claim, through the travel of the weights. It follows [Double
> descent](../double-descent/README.md) and is followed by [Noise on the double descent curve: three
> readings](../noise-on-double-descent/README.md).

> When a model has exactly as many parameters as training points, some
> pattern in the labels becomes possible to fit but very expensive. The fit
> pays for it with huge weights, and the curve goes wild between the points.
> With fewer parameters the pattern is out of reach; with more it is cheap.

**How to read this page.** It is a short course in ten sections. Section 1 shows the
phenomenon. Section 2 fixes the notation and Section 3 defines patterns and strength.
Section 4 states and proves the main theorem. Sections 5 to 9 build the explanation, one
numbered theorem at a time: the statement in plain words and in Lean, the idea of the
proof, a picture drawn with numbers, and where it is used. Section 10 says what to do
with it. Read a theorem's plain words first and its Lean statement only if you want
the exact hypotheses.

**Two inputs instead of one?** The same experiment on a surface is
[Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md).

**Noise.** What the height of the peak, the gap to the noise-free curve and the second descent say
about label noise is [Noise on the double descent curve: three readings](../noise-on-double-descent/README.md).
Which side of the peak is the better one, and where the best model on the left is, is
[The two sides of the double descent peak](../double-descent-sides/README.md).

**Cleaning data.** What the peak says about noisy labels, and how to find them, is in the draft
[Denoising a dataset with double descent](../denoising-with-double-descent/README.md).

**Prerequisites.** The words *travel*, *residual*, *strength*, *price* and *kernel*
each have a picture in [Preliminaries](../../front-and-back-matter/preliminaries/README.md); the same diagrams are
used below. Linear algebra at the level of matrices, transposes and eigenvalues is
enough.

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here) or **open**.

## 1. The phenomenon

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

![Weight space with two weights. A blue line holds every weight vector that fits one training point. A green arrow goes from the start to the nearest point of the line, of length 1.52; a dashed line to another fit on the line is 1.88 long.](../../front-and-back-matter/preliminaries/prelim-travel.png)

The travel, drawn for a model with two weights and one training point: every
weight vector on the blue line fits, and the travel is the distance from the
start to the nearest of them. Gradient descent walks that green arrow.

![Test error and travel against the number of parameters. Both peak where the model has as many parameters as training points.](../../connection-to-double-descent/double-descent/double_descent.png)

### Which waves are cheap

The two lines in the graph above are two versions of the same model that differ in one thing: how tall each wave is. The theorems below hold for both; what differs is the strengths.

![A diagram in two rows, drawn by the notebook double_descent.ipynb. Top left, blue: the waves cos(k pi x) for k = 1, 2, 4 and 8, all of height 1; the larger k, the more wiggles. Top right, green: the same waves with wave k shrunk to height 1/k, so the fast waves are small. Bottom left: the blue model with 513 parameters through 20 noisy points is zero almost everywhere with a thin spike at each point, test error 0.307, travel 0.18. Bottom right: the green model with 513 parameters through the same points is a nearly straight line from point to point that follows the true curve, test error 0.026, travel 3.17.](../../connection-to-the-wind-tunnel/relu-tent-families/double-descent-two-feature-families.png)

**Looking for a ReLU equivalent?** See [Tent waves and hinges](../../connection-to-the-wind-tunnel/relu-tent-families/README.md):
the same picture with ReLU tent waves of height 1 and `1/k`, and with plain ReLU hinges.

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
squared slope (**argued** from the waves being orthogonal on `[-1, 1]`, not
in Lean; **measured** on 100 random weight vectors, equal to within `1e-15`,
while the flat waves miss by a factor of 89 or more). So for green, the
nearest fit is very nearly the least sloped curve through the points, which
is made of straight pieces. The waves repeat every 2 units, so the last point
is also joined to the first, around the end. For blue, travel counts every
wave alike and does not care about slope at all.

![The fit with 513 slow waves through 20 noisy points lies almost on the dashed straight lines from point to point, including a line that leaves at the right end and comes back at the left. Straight lines with the ends held flat miss it at both ends.](slow-wave-fit-is-nearly-straight-lines.png)

Over 100 data sets the largest gap between the fit and the straight lines
joined around the end has median 0.047; against lines held flat at the ends
it is 1.02 (**measured**). The pieces are not exactly straight: the constant
term is charged too, which bends them a little.

So the two lines peak at the same place, the threshold, and differ in how
low they go after it ("How low the second descent goes" in Section 9).

### The three regions

One data set, fitted with 9, 21 and 513 parameters (**measured**):

![One data set of 20 noisy points and three fits: with 9 parameters a smooth curve that misses some points; with 21 a curve through every point that swings far out of the frame between them; with 513 a curve through every point that is a narrow spike at each point and zero in between.](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent_three_fits.png)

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
(**recollected**: Shamir and others, about 2021): a decision boundary that lies
flat along the data with dimples around the training points. Whether the
cause is the same in deep networks is **open**.

The rest of the page explains these pictures. The plan: the fit that gradient descent
reaches is the *nearest* fit, so its distance from the start (the travel) can be
computed from the features alone (Sections 2, 3 and 5). The travel is largest where the
weakest pattern is weakest, which happens at the threshold (the main theorem, Section 4).
A weak pattern makes a long travel (Sections 5 and 6), and a curve can only go wild after a
long travel (Section 7). Training speed and the second descent follow (Sections 8 and 9).

## 2. Setting and notation

**The model.** There are `n` training points and `p` parameters (weights). Feature
`j` is a function of the input, and `A` is the `n × p` matrix whose column `j` is
feature `j` sampled at the training points. With weights `w` the model's outputs at
the training points are `A @ w`. In the example of Section 1 the features are the
waves, and `p` is the number of parameters of the table.

**What the Lean assumes, and what it does not.** The theorems below are about any
feature matrix: any features, any training points, any number of inputs. They do not
assume sine waves, one input, or a smooth target. The sum of waves in the experiments
is only a choice of example: it makes the graphs clean and legible and keeps the
experiments fast (a few seconds on a CPU). Any other features (polynomials, random
features, the first layer of a network held fixed) obey the theorems. Where their
peak falls is another matter (**measured**, 300 data sets). Legendre polynomials peak
at 20 features in both test error and travel, as the waves do. Random ReLU features
`max(0, a x + b)` do **not** ([the ReLU layer, which does not peak at 20](#the-relu-layer-which-does-not-peak-at-20),
at the end of this section).

**The fit.** Given labels `y` and a start `w0` (here zero), the **residual** is
`r = y - A @ w0`, what is still missing. When `p >= n` and the features are
independent at the points, many weight vectors fit exactly; the **nearest fit** is
the one closest to `w0`, and the **travel** is its distance from `w0`. Gradient
descent from `w0` ends there (the chapter [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md)). In matrix form, travel =
`‖pinv(A) @ r‖`.

**The kernel.** `K = A @ A.T` is an `n × n` matrix. Its eigenvectors are the
*patterns* of the next section and its eigenvalues are their *strengths*.

**Reading the Lean statements.** Each theorem below is copied from its Lean file.
A few words come up in all of them:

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

### The ReLU layer, which does not peak at 20

A dense layer of random ReLU units `max(0, a x + b)` with only the output weights fitted obeys every
theorem of this page, and yet has no peak at 20 units for 20 points. The prediction of a peak at 19 to
21 units **failed**: the test error was largest at 129 units and the travel at 65, of the sizes tried up
to 129 (**measured**, 300 data sets). The control, the weakest strength lowest at 20, failed too. What
follows is the account.

**How many different features there are.** A unit is a straight line that is switched on at its bend, so
at the training points units that bend in the same gap between neighbouring points repeat one another up
to a straight line. The rank is therefore a count of covered gaps plus at most two (**argued**, on the
page [How many different features a ReLU layer has](../../connection-to-the-wind-tunnel/relu-rank/README.md)), and the
count matched the measured median rank at every size for both starts (**measured**). With 20 points, 20
units have a median rank of 14 (spread bends) or 10 (standard start), and the median rank reaches 20 only
at 97 or 257 units. So "as many features as points" is not "as many units as points".

**Does the rank say where the peak is?** In two or more input dimensions, yes: the peak is within one
grid step of the first size of median rank 20, and at 10 and 20 dimensions both are at 20 units, with the
sharp peak back. On one input, only roughly: the peak size was 0.53 to 0.64 of that size, so the
prediction of a factor of 1.5 **failed** there, and no family was outside a factor of 2 (**measured**,
300 data sets, one seed, the table of [that page](../../connection-to-the-wind-tunnel/relu-rank/README.md#does-the-rank-predict-the-peak)). In the run of
this page, sorted by rank instead of by the number of units, the median test error was largest at rank 19
(1.04, against 0.64 at rank 20 and 0.07 at rank 8), and within one draw the peak lay within a factor of 2
of the first size of rank 20 in only 42 per cent of the draws, so that second prediction **failed** (the
median peak was at 68 units, the median first size of rank 20 at 160;
[`double_descent_peak_and_rank.ipynb`](double_descent_peak_and_rank.ipynb), with its
[predictions](PREDICTIONS-double-descent-followup-3.md)).

![Left: median test error against the rank of the feature matrix, for random ReLU features a low level up to rank 12 and a hump with its top at rank 19, for Legendre polynomials a climb of ten orders of magnitude to rank 19. Right: the median rank of random ReLU features against their number, which reaches 20 only beyond a hundred features.](relu-peak-against-rank.png)

![Test error and travel against the number of features. Legendre polynomials have a tall sharp peak at 20; random ReLU features stay low and level with no peak there.](other-features-peak-too.png)

**Why the curve stays high after the peak.** The first reading was that ReLU sums make the fast patterns
very weak. As a rule that the fall-off of the strengths orders the test error at 513 columns, it
**failed** (two places of four, four families). What did hold is the repair: a ridge of `10^-3` times
the largest strength takes the test error at 513 units from 0.55 to 0.036, while scaling every column to
one length takes it to 2.2 (**measured**, both predictions held;
[the two repairs](../../connection-to-the-wind-tunnel/relu-rank/README.md#two-repairs)). The cap that weight decay puts on one pattern is Section 8.

**With every weight trained.** The theorems above need fixed features. With all three weights of each
unit trained, on the same data, the claim to test was that the test error peaks near the first width that
can fit the 20 labels (widths 2 to 256, 50 data sets, one seed;
[`relu_both_layers.ipynb`](relu_both_layers.ipynb), [predictions](PREDICTIONS-relu-both-layers.md)). With
zero output weights at the start, the linearised network has rank at most `min(20, 2 × width)`
(**argued**). The claim could not be tested, because training did not reach the labels. With Adam 2 of
the 50 data sets came within a root mean square of 0.02 at any width, and with Levenberg-Marquardt, the
follow-up, none did. So the prediction of a peak near the first fitting width **failed** in both runs,
and no interpolation peak was seen: with Levenberg-Marquardt the median test error stayed between 0.021
and 0.027 from width 8 to width 256 (**measured**). Where a trained layer's threshold lies, if a trainer
that does reach the labels is used, is **open**.

![Median test error against the number of ReLU units with both layers trained. Both optimisers fall from about 0.3 at width 2 to a low level by width 8; Levenberg-Marquardt then stays level and Adam rises slowly; neither has a sharp peak.](relu-both-layers-two-optimisers.png)

## 3. Patterns and strength

### Definitions

In the example, `A @ weights` is the model's values at the 20 training points, and each
column of `A` is one wave, sampled at the 20 points.

**Definition (pattern).** A **pattern** is a list of 20 numbers, a way the outputs could change, such
as "all up" or "up here, down at the neighbour".

**Definition (strength).** A pattern `u` of length one has **strength**
`s(u) = ‖A.T @ u‖²`, how well the columns of `A` line up with it: the sum, over the columns, of
the squared overlap. Python: `np.sum((A.T @ u) ** 2)` for a pattern `u` of
length one.

- "All up" is strong: the constant wave and every slow wave overlap with it.
- "Up here, down at the close neighbour" is weak: hardly any wave tells two
  near points apart.

![Left: a heat map of the kernel for twelve training points, bright on the diagonal and with one bright off-diagonal pair for two close points. Right: two patterns as bars. All up has strength 12.7; up at one point and down at its close neighbour has strength 1.50; the weakest strength of all is 0.81.](../../front-and-back-matter/preliminaries/prelim-kernel-patterns.png)

## 4. The double-descent theorem: the weakest pattern is weakest at the threshold

This is the main theorem of the page. It needs only the definitions of Section 3; the price of a pattern, which
shows why a weak pattern matters, follows in Section 5.

**The words, one line each.** In the formulas `u` is a direction of output change and `v` a weight change,
both of length one.

- **Strength:** `s = ‖A.T @ u‖²`, how far a weight step of length one can push the outputs along `u`, squared
  ([preliminaries](../../front-and-back-matter/preliminaries/README.md#strength)).
- **Strength weakness:** a strength is a number, so the weaker one is the smaller one. It costs more: the
  weights must move `1 / sqrt(s)` or more for each unit of output change along `u`.
- **Pattern:** a direction `u` in which the outputs can change, one number per training point, of length one
  ([preliminaries](../../front-and-back-matter/preliminaries/README.md#pattern)).
- **Pattern weakness:** `u1` is weaker, or more **stubborn**, than `u2` when its strength is smaller.
- **Stubbornness order:** the patterns listed most stubborn first: the weakest, then the weakest of those at
  right angles to it, and so on. Its standard name is the **spectrum** of the kernel
  ([preliminaries](../../front-and-back-matter/preliminaries/README.md#stubbornness-order-and-steadfastness-order)).
- **Weakest pattern:** the most stubborn pattern the weights can move at all, that is, the combination of
  output changes that moves the least when the weights shift. It is the `u` that gives the least `‖A.T @ u‖²`,
  once there are at least as many features as points. With fewer features, take the `v` that gives the least
  `‖A @ v‖²`; the pattern is `A @ v`, scaled to length one.
- **Weakest strength:** the strength of that most stubborn pattern: the least `‖A @ v‖²` over all `v` (no more
  features than points), or the least `‖A.T @ u‖²` over all `u` (at least as many). Both are
  `np.linalg.svd(A, compute_uv=False).min() ** 2`
  ([preliminaries](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength)).
- **The weakest pattern is weakest at the threshold** takes a minimum along two dimensions: first over the
  patterns of one model size, which gives that size's weakest strength, then over all model sizes. In short,
  `min over sizes ( min over patterns ( strength ) )`. Theorem 1 says the outer minimum is reached where
  there are as many features as points.

Each minimum is taken only on its own side, because on the other side it is always zero: with more features
than points some weight change moves no output at all, and with fewer features than points some pattern gets
nothing from any feature (**argued**: a count of dimensions, not stated in Lean). When the two counts are equal the minima agree (Lemma 4).

### Theorem 1 (the weakest strength dips at the threshold)

> Add waves, or any other features, one at a time. The weakest strength
> falls until there are as many features as training points, and rises after
> (**proved**, for any features and any points).

**Idea of the proof.** Three cases.

- **Fewer features than points.** A new feature adds a new way to combine
  the old ones. Every old combination is still there (give the new feature
  weight zero), so the worst combination can only get worse.
- **More features than points.** A pattern's strength is a sum of squares,
  one per feature. A new feature adds one more square, so no strength can
  fall.
- **Exactly as many.** The matrix is square, and the two ways of measuring
  agree.

[`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean)

**Rests on 10 theorems of the repository:** `weakest_strength_of_a_square_map_equals_that_of_its_adjoint`, `floor_squared_is_at_most_weakest_strength`, `weakest_strength_gives_a_floor`, `weakest_strength_is_at_most_that_of_the_adjoint`, `feature_predict_equals_weighted_sum_of_columns`, `squared_length_of_correlations_equals_sum_of_squares`, `weakest_output_strength_rises_as_features_are_added`, `floor_passes_to_the_adjoint`, `weakest_weight_strength_falls_as_features_are_added`, `weakest_strength_is_at_least_zero`.

```lean
theorem weakest_strength_falls_until_the_threshold_and_rises_after
    [FiniteDimensional ℝ Outputs]
    (columns : ℕ → Outputs)
    (some_training_point : 0 < Module.finrank ℝ Outputs) :
    let point_count := Module.finrank ℝ Outputs
    let strength    := GET_WEAKEST_STRENGTH_AT columns
    let falls_until_the_threshold :=
      ∀ parameter_count later_count,
        1 ≤ parameter_count → parameter_count ≤ later_count →
        later_count ≤ point_count →
        strength later_count ≤ strength parameter_count
    let rises_after_the_threshold :=
      ∀ parameter_count later_count,
        point_count ≤ parameter_count → parameter_count ≤ later_count →
        strength parameter_count ≤ strength later_count
    falls_until_the_threshold ∧ rises_after_the_threshold := by
```

*In words:* adding features one at a time, the weakest strength never rises
before the threshold and never falls after it.

In the Lean statement, `columns j` is feature `j` sampled at the
training points, and `Outputs` has one coordinate per point, so its dimension
is the number of points. `GET_WEAKEST_STRENGTH_AT columns p` is the smallest
squared singular value of the first `p` columns. Nothing is assumed about the
features or the points, beyond there being at least one point. The proof joins
three lemmas below: falling on the left (Lemma 2), rising on the right (Lemma 3),
and the two sides agreeing in the middle (Lemma 4).

> **Key takeaway.** Whatever the features and the points, the hardest direction is hardest exactly at the threshold, where the number of features equals the number of points.

### Measuring the dip

The experiment can only fail if the Lean definition and the computation disagree. The prediction, written before the run, was: no step the wrong way, and the lowest value at 20 features. It held in all 400 data sets (**measured**):

![The weakest strength against the number of features, on a log scale, for 30 data sets of 20 points and their median. Every curve falls to a sharp dip at 20 features and rises after it.](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent_weakest_strength.png)

| features | 5 | 10 | 15 | 19 | **20** | 21 | 25 | 40 | 80 |
|---|---|---|---|---|---|---|---|---|---|
| median weakest strength | 4.6 | 0.60 | 0.0050 | 5.5e-7 | **5.0e-10** | 2.1e-8 | 2.3e-5 | 0.019 | 0.62 |

Theorem 1 gives the place of the dip. Only the measurement says it is nine
orders of magnitude deep.

### Lemma 2. Below the threshold, a new feature can only weaken it

[`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean)

**Rests on 1 theorem of the repository:** `feature_predict_equals_weighted_sum_of_columns`.

```lean
theorem weakest_weight_strength_falls_as_features_are_added
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (later_count : ℕ)
    (some_feature : 1 ≤ parameter_count)
    (count_grows : parameter_count ≤ later_count) :
    let predict        := MAKE_FEATURE_PREDICT columns parameter_count
    let bigger_predict := MAKE_FEATURE_PREDICT columns later_count
    GET_WEAKEST_STRENGTH bigger_predict ≤ GET_WEAKEST_STRENGTH predict := by
```

*In words:* the hardest unit weight vector of a model with more features is
at least as hard as that of a model with fewer.

`GET_WEAKEST_STRENGTH map` is the least value of `‖map v‖²` over unit
vectors `v`. Here it is taken over weight vectors: the weakest way to combine
the features. A unit weight vector of the smaller model, padded with zeros
for the new features, is a unit weight vector of the bigger one with the same
prediction. So the bigger model has every option the smaller one had, and its
least value can only be lower. (The theorem holds for any counts; it is the
right measure while there are fewer features than points.)

![The weakest weight combination against the number of features from 1 to 6, for eight random sets of features, on a log scale. Every curve falls or stays level.](dd-thm-falls-until.png)

> **Key takeaway.** Below the threshold every new feature can only make the worst combination worse.

### Lemma 3. Above the threshold, a new feature can only strengthen it

[`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean)

**Rests on 2 theorems of the repository:** `feature_predict_equals_weighted_sum_of_columns`, `squared_length_of_correlations_equals_sum_of_squares`.

```lean
theorem weakest_output_strength_rises_as_features_are_added
    [Nontrivial Outputs]
    (columns : ℕ → Outputs)
    (parameter_count : ℕ)
    (later_count : ℕ)
    (count_grows : parameter_count ≤ later_count) :
    let predict        := MAKE_FEATURE_PREDICT columns parameter_count
    let bigger_predict := MAKE_FEATURE_PREDICT columns later_count
    GET_WEAKEST_STRENGTH (adjoint predict)
      ≤ GET_WEAKEST_STRENGTH (adjoint bigger_predict) := by
```

*In words:* the weakest output pattern of a model with more features is at
least as strong as that of a model with fewer.

Now the least is taken over output patterns `u`, through `A.T`. The strength
of `u` is `‖A.T @ u‖²`, the sum over the features of the squared overlap of
each feature with `u`. A new feature adds one square and removes none, so
every pattern's strength rises or stays, and so does the least of them. This
is the right measure once there are more features than points: below the
threshold some pattern has no overlap with any feature, and this least is
zero.

![The weakest output pattern against the number of features from 6 to 40, for eight random sets of features, on a log scale. Every curve rises or stays level.](dd-thm-rises-after.png)

> **Key takeaway.** Above the threshold every new feature can only make the worst pattern better.

### Lemma 4. At the threshold the two measures agree

[`DoubleDescentShape.lean`](../../connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean)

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

*In words:* for a square matrix, the weakest weight combination and the
weakest output pattern have the same strength.

This is what joins the two halves: at `p = n` the matrix is square, and it
does not matter which side the weakest strength is measured on. In matrix
terms, `A.T @ A` and `A @ A.T` have the same smallest eigenvalue. The proof
avoids eigenvalues. If `A` keeps every vector at least `f` times its length,
`A` is one to one, so (being square) it is onto. Then for any output `u` there
is a `v` with `A @ v = u`, and `‖u‖² = (A.T @ u) · v` gives
`‖A.T @ u‖ ≥ f ‖u‖`. The same argument run backwards gives the other
direction.

![Left: 300 random square matrices as dots on the diagonal, the weakest weight combination equal to the weakest output pattern. Right: with 5 points, 3 features have a weakest output pattern of zero, 5 features have two equal bars, and 8 features have a weakest weight combination of zero.](dd-thm-square-agree.png)

> **Key takeaway.** At the threshold the two views of the weakest strength meet, so the fall and the rise join into one dip.

### A new training row never raises the weakest strength

> Add a training point. The least strength over all patterns cannot go up (**proved**, for any
> features and any number of rows).

[`TravelSum.lean`](TravelSum.lean)

```lean
theorem a_new_training_row_never_raises_the_weakest_strength_of_the_patterns
    (rows : ℕ → Weights)
    (point_count : ℕ)
    (later_count : ℕ)
    (some_point : 1 ≤ point_count)
    (rows_are_added : point_count ≤ later_count) :
    let predict        := adjoint (MAKE_FEATURE_PREDICT rows point_count)
    let bigger_predict := adjoint (MAKE_FEATURE_PREDICT rows later_count)
    GET_WEAKEST_STRENGTH (adjoint bigger_predict)
      ≤ GET_WEAKEST_STRENGTH (adjoint predict) := by
```

*Why it is true:* every old pattern is still a pattern, with weight zero on the new row, and is
stretched as much as before, so the minimum is over a larger set. In Lean it is Lemma 2 with the
feature matrix transposed. This is the interlacing of eigenvalues (Cauchy), for the smallest one.
With more rows than features the least strength over all patterns is zero, so the statement says
something while the rows are no more than the features. It is about the strength alone: whether the
test error falls or rises with more data also depends on the labels (Section 10).

## 5. The price of a pattern

### Theorem 5 (the price of a pattern)

[`DoubleDescent.lean`](../double-descent/DoubleDescent.lean)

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

*In words:* if everything still missing lies along one pattern of strength
`s`, the trip to the nearest fit is exactly `‖residual‖ / √s`.

This is the formula `travel = r / √s` that the page is built on. The proof
writes down the nearest fit, `start + A.T @ (residual / s)`, and measures it.
Its squared length is `residual · residual / s`, because `A.T` stretches a
pattern of strength `s` by `√s`. The theorem asks for the whole residual to lie
along one pattern; that is what makes the answer exact.

![Measured travel to the nearest fit against residual over the square root of strength, for 60 random models and patterns: every dot lies on the diagonal.](dd-thm-price.png)

It works like a lever. At strength 100 a change of 1 costs a travel of 0.1. At
strength `10⁻¹⁰` it costs 100,000: huge weights that cancel at the training points and
not between them.

![Two weight-space pictures with the same residual of 1. Left: a long feature vector, strength 4, and the line of fits close to the start, travel 0.50. Right: a tiny feature vector, strength 0.0625, and the line of fits far away, travel 4.00.](../../front-and-back-matter/preliminaries/prelim-strength-price.png)

**Example (by hand).** One training point, one wave, with value `a` at that point. To
reach the label `y` the weight must be `y / a`. The strength is `a²`, and the
travel is `y / a`. If `a = 0.001`, the weight is a thousand times the label.

**Exercise.** Two training inputs 0 and `ε`, features `1` and `x`. Show that the
pattern `(1, -1)/√2` has strength about `ε²/2` and `(1, 1)/√2` has strength about 2, and
that a residual of 1 along each costs travels of about `√2/ε` and `1/√2`. (This is the
example of the Preliminaries.)

At `ε = 0.01` the computed strengths and travels agree with these to 0.003 per cent
(**measured**).

> **Key takeaway.** A pattern costs its amount divided by the square root of its strength. Strong patterns are cheap, weak ones expensive.

### Theorem 5 for any residual: one price per pattern

> Let the patterns be at right angles, one per training point, each with a positive strength. The
> squared travel is the sum over the patterns of the squared residual along the pattern divided by
> its strength. With label noise of mean zero and variance `σ²` along every pattern, the mean squared
> travel is the sum of `(clean² + σ²) / strength` (both **proved**).

[`TravelSum.lean`](TravelSum.lean)

```lean
theorem the_squared_travel_is_the_sum_over_patterns_of_squared_residual_over_strength
    {Patterns : Type*} [Fintype Patterns]
    (predict : Weights →L[ℝ] Outputs)
    (patterns : OrthonormalBasis Patterns ℝ Outputs)
    (strength : Patterns → ℝ)
    (strengths_are_positive : ∀ k, 0 < strength k)
    (each_is_a_pattern : ∀ k, IS_STRETCHED_BY predict (strength k) (patterns k))
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel   := GET_TRAVEL linear_predict labels start_weights
    let residual := GET_RESIDUAL linear_predict labels start_weights
    let along    := fun k => inner ℝ (patterns k) residual  -- the residual along pattern k
    travel ^ 2 = ∑ k, along k ^ 2 / strength k := by
```

```lean
theorem under_label_noise_the_mean_squared_travel_adds_noise_variance_over_strength_for_every_pattern
    {Patterns : Type*} [Fintype Patterns]
    {Outcomes : Type*} [MeasurableSpace Outcomes]
    (noise_distribution : Measure Outcomes)
    [IsProbabilityMeasure noise_distribution]
    (predict : Weights →L[ℝ] Outputs)
    (patterns : OrthonormalBasis Patterns ℝ Outputs)
    (strength : Patterns → ℝ)
    (strengths_are_positive : ∀ k, 0 < strength k)
    (each_is_a_pattern : ∀ k, IS_STRETCHED_BY predict (strength k) (patterns k))
    (clean_labels : Outputs)
    (noise : Outcomes → Outputs)
    (start_weights : Weights)
    {noise_variance : ℝ}
    (noise_is_integrable : ∀ k,
      Integrable (fun outcome => inner ℝ (patterns k) (noise outcome)) noise_distribution)
    (noise_square_is_integrable : ∀ k,
      Integrable (fun outcome => inner ℝ (patterns k) (noise outcome) ^ 2)
        noise_distribution)
    (noise_has_mean_zero : ∀ k,
      ∫ outcome, inner ℝ (patterns k) (noise outcome) ∂noise_distribution = 0)
    (noise_has_the_variance : ∀ k,
      ∫ outcome, inner ℝ (patterns k) (noise outcome) ^ 2 ∂noise_distribution
        = noise_variance) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let squared_travel := fun outcome =>
      GET_TRAVEL linear_predict (clean_labels + noise outcome) start_weights ^ 2
    let clean_along := fun k =>
      inner ℝ (patterns k) (GET_RESIDUAL linear_predict clean_labels start_weights)
    ∫ outcome, squared_travel outcome ∂noise_distribution
      = ∑ k, (clean_along k ^ 2 + noise_variance) / strength k := by
```

*Why it is true:* divide each part of the residual by its strength and add the pieces; the kernel
gives the residual back, so this is the nearest fit, and its squared length adds pattern by pattern.
With noise the cross term averages to zero. Independent noise of one variance on every label has
that variance along every direction of length one
(`uncorrelated_label_noise_has_the_same_variance_along_every_direction`).

### Remark: hard and easy samples

This is an interpretation, not part of the Lean statements.
Strength belongs to patterns of labels, not to single samples, but it says which
samples are hard. Two training inputs that are nearly the same, with different
labels, are hard: "one up, the other down" is a weak pattern, so fitting it is a
long trip. Noisy labels, conflicting labels on close neighbours and fine
distinctions between similar inputs are all of this kind. Labels that move
together, like the overall trend, lie along strong patterns and are easy. The
same two points cost almost nothing when their labels agree. This is also why
noise hurts at the threshold: noise is spread over all patterns, and its part
along the weakest one is the part that needs the long trip.

In symbols, the squared travel is `r1²/s1 + r2²/s2 + …`, and noise of size `σ`
adds on average `σ²/s` for every pattern (**proved**, the two theorems above). **Measured**
with the inputs fixed and 4,000 draws of the noise, `σ = 0.2`: mean squared travel
3.10 against 3.10 from the formula with 9 parameters, and 2.87 million against
2.99 million with 33. Using the average strength instead of the sum of `1/s`
gives 2.2 and 3.6: the second is wrong by a factor of almost a million, because
one weak pattern carries the sum. The sum form of the squared travel agreed with
the fit in the median of 200 data sets to `2e-11`; on the worst-conditioned one
only to 0.3 per cent.

## 6. What a weak pattern costs

Theorem 5 is exact when the residual lies along one pattern. Four consequences bound the
travel in general and at the ends of the scale.

### Theorem 6. A weaker pattern costs at least as much

[`DoubleDescent.lean`](../double-descent/DoubleDescent.lean)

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

*In words:* if the pattern's strength is at most `ε²`, the trip is at least
`‖residual‖ / ε`.

The blow-up, stated as a lower bound. Pick any `ε`; once the strength falls
below `ε²`, no fit is closer than `‖residual‖ / ε`. As the strength goes to
zero, the travel has no upper limit. It follows from the price of a pattern
(below),
since `√s ≤ ε`.

![Travel against strength on log scales for a residual of size 1: a falling line, travel equal to one over the square root of strength, with measured dots on it. The region where the strength is at most epsilon squared is shaded; there every point is above the horizontal line at one over epsilon.](dd-thm-weaker-costs-more.png)

> **Key takeaway.** There is no ceiling on the price: as the strength goes to zero, the travel grows without limit.

### Theorem 7. A long trip needs a weak pattern (the upper bound)

[`DoubleDescent.lean`](../double-descent/DoubleDescent.lean)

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

*In words:* if every pattern has strength at least `s`, the trip is at most
`‖residual‖ / √s`.

The upper bound to go with the exact price. `kernel_above_floor` says every
output pattern has strength at least `kernel_floor` (`u · A @ A.T @ u` is
`‖A.T @ u‖²`). Then no part of the residual is expensive, and the whole trip
is cheap. Read with the dip theorem: moving away from the threshold the floor can
only rise (**proved**), and in the experiment it rises a long way (**measured**, the
table of Section 4), so there the travel is small whatever the labels are.

![Measured travel against the bound residual over the square root of the weakest strength, for 300 residuals of one model. Every dot is on or below the diagonal; the dots on the diagonal are dark, meaning most of their residual lies along the weakest pattern.](dd-thm-long-trip-weak.png)

> **Key takeaway.** If every pattern is reasonably strong, the travel is small whatever the labels are. A long trip needs a weak pattern.

### Proposition 8. One training point

[`DoubleDescent.lean`](../double-descent/DoubleDescent.lean)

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

*In words:* with one training point, the trip is the error divided by the
length of the point's feature vector.

The by-hand example of the page, for any number of features. The model's
output is the inner product of the weights with `feature_vector`. There is one
pattern, its strength is `‖feature_vector‖²`, and the price formula gives
`error / ‖feature_vector‖`. More features at the point make the vector longer
and the trip shorter.

![Two panels in the plane of two weights. A line of fits, the start, the feature vector and the shortest arrow from the start to the line. A short feature vector (length 0.61) gives a travel of 1.64; a long one (length 1.94) gives a travel of 0.52.](dd-thm-one-point.png)

> **Key takeaway.** With one point the whole story is the length of the feature vector: more features at the point, shorter trip.

### Proposition 9. Strength zero: out of reach

[`DoubleDescent.lean`](../double-descent/DoubleDescent.lean)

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

*In words:* a pattern of strength zero cannot be produced by any change of
the weights.

The other end of the scale. If `A @ A.T @ u = 0`, then `A.T @ u = 0`: no
feature overlaps with `u` at all. Every output the model can make is then
perpendicular to `u`, so `u` itself is not one of them. That is all the theorem
says. That noise along such a pattern leaves the fitted weights unchanged, because
least squares only sees the part of the labels it can produce, is one step further
(**argued**, and **measured** below). It is why noise out of reach does no harm.

![The plane of the outputs at two training points. The outputs the model can make are a line through the start; a residual along the perpendicular pattern, of strength zero, points away from the line, so it cannot be produced.](dd-thm-strength-zero.png)

![Two groups of bars on a log scale of the change in the fitted weights. Noise out of reach changes them by about 1e-15; noise of the same size within reach changes them by about 1.](noise-out-of-reach-moves-nothing.png)

With 9 parameters and 300 data sets, noise of length 0.5 out of reach moved the
weights by at most `1.3e-14`. The control, noise of the same length within reach,
moved them by a median of 0.59 and never less than 0.23 (**measured**).

> **Key takeaway.** A pattern the features cannot reach is not paid for at all, so noise along it is ignored.

## 7. From the travel to the test error

Theorem 7 says a long trip needs a weak pattern. Theorem 10 says a wild curve needs a long trip. Together they tie the weakest pattern to the wild curve.

### Theorem 10. A short trip keeps the curve tame

[`DoubleDescent.lean`](../double-descent/DoubleDescent.lean)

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

*In words:* there is a fit whose output at any new input moves from the
start by at most the length of that input's features times the travel.

This is the bridge from the travel to the test error. `features` is any new
input, written as its feature vector, and `GET_OUTPUT_CHANGE` is how far the
fitted output there moved from the starting output. The proof is one line of
Cauchy–Schwarz: the change is `features · (weights - start)`, at most
`‖features‖ × ‖weights - start‖`. So a curve can only go wild between the
points if the trip was long.

![Output change at 400 new inputs against the length of the new input's features times the travel: every dot is on or below the diagonal.](dd-thm-tame.png)

> **Key takeaway.** The curve can only go wild between the points if the trip was long.

The theorem goes one way only: a long trip need not give a wild curve (the `1/k`
waves of Section 1 travel further than the flat ones and stay calm). Within one
model the two do go together: at 21 flat waves, over 300 data sets, the rank
correlation between the travel and the largest `|fit|` on the interval is 0.999
(**measured**).

### The three stages

Each pattern goes through three stages as features are added:

1. **Strength zero: out of reach.** The model cannot fit that part of the
   labels and leaves it alone. That it cannot be produced is **proved**; that
   noise there does no harm is **argued** and **measured** (Proposition 9).
2. **Strength small: reachable at a huge price.** The fit takes it anyway.
   If the pattern is mostly noise, the fit pays `r / √s` to copy the noise,
   and the curve is thrown off between the points. This is the peak.
3. **Strength large: cheap.** The same price is now small. This is the
   second descent. Adding features past the threshold never moves the fit
   further away (Theorem 13, **proved**).

Being unable to fit the noise is safe. Being barely able to is the worst
case. Being easily able to is safe again.

## 8. Training: strong patterns first

The nearest fit is where gradient descent from the start ends. On the way it fits the patterns in order of strength.

### Theorem 11. Strong patterns are learned first

[`SpectralBias.lean`](SpectralBias.lean)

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

*In words:* after any number of steps of gradient descent, a strong pattern
has at most as much of its error left as a weak one.

Gradient descent shrinks the error along a pattern of strength `s` by the
factor `1 - learning_rate × s` at every step. A strong pattern shrinks faster.
So the expensive patterns, the ones that make the peak, are the last to be
fitted, and stopping early leaves them mostly unfitted. The condition
`learning_rate × strong_strength ≤ 1` keeps the step from overshooting.

![The share of the error left against the number of gradient steps for patterns of strength 2, 0.5, 0.1 and 0.01. The stronger the pattern, the faster its curve falls; the curves never cross.](dd-thm-strong-first.png)

![Measured share of error left against gradient steps for four patterns of one random model, with dots from the formula on the lines. The strongest falls at once, the weakest still has 0.7 left after 200 steps.](strong-patterns-learned-first-measured.png)

Real gradient descent on a random 20 by 30 matrix, one seed, 200 steps: a
stronger pattern never had more left than a weaker one (largest violation
`4e-14`, rounding). The control, a step 1.9 times the reciprocal of the largest
strength, broke the order by up to 0.59 (**measured**).

> **Key takeaway.** Gradient descent fits strong patterns first and weak ones last, so the expensive patterns are the last to be learned.

### Theorem 12. Early stopping cuts at least as hard as weight decay

[`WeightDecay.lean`](WeightDecay.lean)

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

*In words:* along any pattern, the share of the error left after `t` steps
is at most the share that weight decay of a matching strength leaves.

`rate` is `learning_rate × s` for one pattern. `(1 - rate) ^ t` is what `t`
steps of gradient descent leave; `1 / (1 + t × rate)` is what weight decay
with penalty `1 / (t × learning_rate)` leaves. The first is never larger. So
stopping after `t` steps refuses an expensive pattern at least as firmly as
weight decay does, which is the advice "near the threshold, cap the price".

![The share of the error left against the number of steps for three rates. For each rate the solid line, stopping after t steps, is below the dashed line, weight decay.](dd-thm-early-stop-vs-decay.png)

> **Key takeaway.** Stopping early refuses an expensive pattern at least as firmly as weight decay does.

### Theorem 12, the other side: how far apart can the two be?

[`WeightDecay.lean`](WeightDecay.lean)

*In plain words:* early stopping cuts harder than the matching weight decay, but
not by much. The share of the error it leaves is below the decay's by at most a
half.

**Rests on 1 theorem of the repository:** `learning_cannot_be_hurried`.

```lean
theorem early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let stopped_share := (1 - rate) ^ step_count
    let ridge_share   := 1 / (1 + step_count * rate)
    ridge_share - stopped_share ≤ 1 / 2 := by
```

*Read aloud:* what weight decay leaves, minus what stopping leaves, is at most one half.

*Why it is true.* If `t × rate` is at least one, weight decay leaves at most a half
itself. If it is under one, stopping leaves at least `1 - t × rate` (Bernoulli's
inequality), and the gap to `1 / (1 + t × rate)` is under a half. One step at rate
one reaches the half.

*In plain words:* seen from the other side, early stopping learns at most twice as
much of a pattern as its matching weight decay.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem early_stopping_learns_at_most_twice_what_its_matching_weight_decay_learns
    {rate_times_strength : ℝ}
    (rate_times_strength_nonneg : 0 ≤ rate_times_strength)
    (rate_times_strength_le_one : rate_times_strength ≤ 1)
    (step_count : ℕ) :
    let learned_by_stopping := 1 - (1 - rate_times_strength) ^ step_count
    let learned_by_decay    :=
      step_count * rate_times_strength / (1 + step_count * rate_times_strength)
    learned_by_stopping ≤ 2 * learned_by_decay := by
```

*Read aloud:* what stopping has learned is at most twice what weight decay has learned.

*Why it is true.* Stopping has learned at most `t × rate` (Bernoulli again) and at
most 1. The smaller of `x` and 1 is never more than `2x / (1 + x)`.

![Two panels against steps times rate times strength. Left: the gap between the two shares stays at or below one half for four rates, touching it for rate 1 at one step; a cross at rate 1.9 is far above. Right: the learned share of stopping lies between that of weight decay and twice that; the cross at rate 1.9 is above twice.](stopping-against-matching-decay-measured.png)

Shares **measured** by running gradient descent and by solving the penalised least
squares, on the random matrix above, 200 step counts: the largest gap was 0.500
and the largest ratio of learned shares 2.000, both at one step at rate 1. The
control, one step at `rate = 1.9`, outside the theorems, gave a gap of 1.24 and a
ratio of 2.9, so both bounds need the rate to be at most 1.

> **Key takeaway.** On any one pattern, early stopping and its matching weight decay are never far apart: within a half in what is left, within a factor of two in what is learned.

### The cap that weight decay puts on one pattern

[`WeightDecay.lean`](WeightDecay.lean)

*In plain words:* without weight decay a pattern costs `|r| / √s`, which has no
ceiling as the strength goes to zero: that is the peak. With decay `λ` the travel
along one pattern is at most `|r| / (2√λ)`, however weak the pattern is. The
pattern whose strength equals `λ` reaches the cap.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem weight_decay_caps_the_travel_one_pattern_can_cause
    {kernel_strength decay_strength : ℝ}
    (kernel_strength_nonneg : 0 ≤ kernel_strength)
    (decay_strength_pos : 0 < decay_strength)
    (residual : ℝ) :
    let get_travel := fun (a_strength : ℝ) =>
      |residual| * Real.sqrt a_strength / (a_strength + decay_strength)
    let cap := |residual| / (2 * Real.sqrt decay_strength)
    get_travel kernel_strength ≤ cap ∧ get_travel decay_strength = cap := by
```

*Read aloud:* the travel of any pattern under weight decay is at most the residual
over twice the root of the decay, and the pattern as strong as the decay gets there.

*Why it is true.* The travel under decay is `|r| √s / (s + λ)`. The square of
`√s - √λ` is not negative, so `2 √s √λ ≤ s + λ`, which is the bound. The two
sides are equal when `s = λ`.

![Travel along one pattern against its strength, both on log scales, residual 1. For decays 0.0001, 0.01 and 1 each curve rises, touches its dotted level line (50, 5 and 0.5) where the strength equals the decay, and falls. The dashed curve without decay climbs past all three lines to 10,000 at the weakest strength.](weight-decay-caps-the-travel-of-one-pattern.png)

**Measured** by solving the penalised least squares on one random 20 by 30
matrix, one seed, 41 strengths: the travel was never above the cap (ratio 1.000
at most) and equal to it at `s = λ`. The control, no decay, reached 10,000 at
strength `1e-8`, against a largest cap of 50.

The theorem is about one pattern. Summed over the patterns it would give
`travel² ≤ |residual|² / (4λ)`; that step uses the sum formula for the squared
travel, which is **argued**, not in Lean. The height of the test-error peak under
weight decay was not measured here.

> **Key takeaway.** With weight decay no single pattern can be expensive without limit: the peak has a ceiling.

## 9. Past the threshold

### Theorem 13. More features never move the fit away

[`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean)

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

*In words:* once a model can fit the data, adding weights that start at
zero never makes the nearest fit further away.

The second descent of the travel. `predict.coprod extra_predict` is the bigger
model: the old outputs plus those of the new weights. Every fit of the smaller
model is a fit of the bigger one, with the new weights left at zero, at the
same distance. So the nearest fit of the bigger model is at least as near.

![The travel to the nearest fit against the number of features from 6 to 60, for eight random problems. Every curve falls or stays level.](dd-thm-more-features-nearer.png)

> **Key takeaway.** Past the threshold, adding features never moves the fit further away: this is the second descent of the travel.

### How low the second descent goes

It depends on which waves are cheap (**measured**):

| features | best error before the peak | error at 513 parameters |
|---|---|---|
| every wave at the same scale | 0.094 | 0.31 |
| wave `k` scaled by `1/k` | 0.099 | 0.073 |

With every wave equally cheap, the big model is the spiky one above, no
better than predicting zero. Scaling fast waves down makes smooth patterns
cheap, and the second descent ends below the first. The model has to be
large, and its cheap patterns have to be the right ones.

### Without noise

The same two families, with the labels exactly the target and no noise
(Experiment 3 of the notebook, predictions written before the run).

![Test error (top) and travel (bottom) against the number of parameters for the two families of waves, solid lines without noise and thin dashed lines of the same colour with noise. Dashed, the waves peak at about 10 to the 5 at 20 parameters. Solid, the flat waves have a small bump at 19 parameters of about 0.33 and then climb slowly to 0.31; the waves scaled by 1/k have a small bump and then settle near 0.04.](../../connection-to-the-wind-tunnel/relu-tent-families/double_descent_noiseless.png)

| parameters | flat waves | `1/k` waves |
|---|---|---|
| 9 | 0.065 | 0.069 |
| 19 | **0.33** | **0.21** |
| 21 | 0.16 | 0.16 |
| 65 | 0.24 | 0.038 |
| 513 | 0.31 | 0.039 |

(test error, **measured**, medians of 300 data sets. A dense ReLU layer is left for another day.)

**A natural guess** is that without noise the error falls until the model has about as many
parameters as points and then stays flat. That is half right: it falls until about the
threshold, and what happens next depends on the family:

- **The `1/k` waves** have a small bump at the threshold (0.21, against 0.069
  at 9 parameters), then settle at about 0.04. That floor is not noise: the
  20 points do not pin the curve down. The target's frequency `1.5π` is between
  two of the waves, so no finite sum matches it exactly, but the same 513
  parameters fitted to 2,000 exact points reach 0.0009 (**measured**, one draw of
  the points), against 0.038 from 20 points (median of 100 data sets).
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
least 0.25 for the flat waves (0.31, held) and at most 0.03 for the `1/k` waves (0.039,
**failed**, close: the floor of the family is 0.04). The prediction that the
peak stays, at 19 or 21 and at least 100 times the value at 9, **failed**: it
is 5 times for the flat waves, and for the `1/k` waves the largest error is
the underfit one at 3 parameters, not the bump. I had expected the
mismatch of the target to act like noise; it does, but weakly.

## 10. What to do with it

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
   `λ`, which keeps any pattern from costing more than `|r| / (2√λ)`
   (**proved**, below).
4. **Choose which patterns are cheap.** Scaling the fast waves down took the
   big model's error from 0.31 to 0.073. The scale of the features matters as
   much as their number.
5. **Report the travel next to the test error.** A peak in the error without
   a peak in the travel would be a different effect.
6. **Remember that the threshold counts training points.** More data moves
   it, and can move a model onto the peak ("sample-wise" double descent:
   **recollected**, Nakkiran and others, about 2019; **measured** here).

![Test error against the number of training points for a model with 41 waves: it rises to a sharp peak at 41 points and falls after.](more-data-can-move-onto-the-peak.png)

With 41 flat waves and 300 data sets per point count, the median test error was 0.82
with 20 points, largest with 41, and 0.17 with 80 (**measured**). More data hurt all
the way from 20 to 41.

### What is not shown

- That the test error must peak at the threshold, or how high it goes. That
  is **measured**, for one model on one target.
- Whether the travel itself peaks there. The theorem says the hardest pattern
  is most expensive there; how much of the labels' noise lies along it
  depends on the data.
- How the curve moves at a new input as a formula: the sum over patterns of
  `overlap × r / s`. A calculation, not yet in Lean (**measured**: equal to the
  fit in the median of 200 data sets to `2e-11`, at worst 0.3 per cent; without
  dividing by `s` it is wrong by a median of 185 per cent).
- That any features peak where their number equals the number of points. It
  **failed** for random ReLU features (Section 2).
- The sample-wise peak: **measured**, not in Lean. The theorem that a new training row never raises
  the weakest strength is about one half of it. What stands in the way of the rest: the test error
  also depends on how much of the labels lies along the weak pattern, which no statement about the
  features alone fixes.
- The weight-decay cap is **proved** for one pattern only. The cap on the whole
  travel is **argued**, and nothing here says how high the test error then is.
- Networks trained in every layer. Their features change during training, and
  none of this applies as stated (**open**).
- Anything new about double descent itself, which is well studied. What this
  page adds is the link to the travel, the distance the rest of this project
  measures.

## Key takeaways

**The big picture.** Three facts fit together, and none of them needs the labels to state:

1. **Models learn easy to hard.** Gradient descent fits a pattern at a speed set by its strength, so strong patterns go first and weak ones last. Adding features does the same in model size: the first features give the strong patterns, and each new one makes a weaker pattern reachable, until the weakest is reached at the threshold (this reading of model size is **argued**).
2. **Patterns and strengths exist without labels.** They are fixed by the features and the training inputs alone. The labels enter only through the residual, which says how much of each pattern still has to be fitted.
3. **The labels decide whether the weak pattern hurts.** The squared travel is `r1²/s1 + r2²/s2 + …`, so a weak pattern is costly only when the residual has a part along it. Noise and conflicting labels on close neighbours do, a clean smooth target hardly does.

The dip in the weakest strength is item 2, the cost of noise is item 3, and the long trip and the wild curve between the points follow from the two together.

**One line per theorem.**

- **Theorem 1.** Whatever the features and the points, the hardest pattern is hardest exactly at the threshold, where the number of features equals the number of points.
- **Lemma 2.** Below the threshold every new feature can only make the worst combination worse.
- **Lemma 3.** Above the threshold every new feature can only make the worst pattern better.
- **Lemma 4.** At the threshold the two views of the weakest strength meet, so the fall and the rise join into one dip.
- **Theorem 5.** A pattern costs its amount divided by the square root of its strength. Strong patterns are cheap, weak ones expensive.
- **Theorem 6.** There is no ceiling on the price: as the strength goes to zero, the travel grows without limit.
- **Theorem 7.** If every pattern is reasonably strong, the travel is small whatever the labels are. A long trip needs a weak pattern.
- **Proposition 8.** With one point the whole story is the length of the feature vector: more features at the point, shorter trip.
- **Proposition 9.** A pattern the features cannot reach is not paid for at all, so noise along it is ignored.
- **Theorem 10.** The curve can only go wild between the points if the trip was long.
- **Theorem 11.** Gradient descent fits strong patterns first and weak ones last, so the expensive patterns are the last to be learned.
- **Theorem 12.** Stopping early refuses an expensive pattern at least as firmly as weight decay does, and at most by a half more of it, or a factor of two in what is learned.
- **The weight-decay cap.** With decay `λ` no pattern costs more than `|r| / (2√λ)`.
- **Theorem 13.** Past the threshold, adding features never moves the fit further away: this is the second descent of the travel.

## Our contributions

The failed predictions on this page are original; double descent and its theorems are known, and the page itself says that what it adds is the link to the travel.

- **New link.** The peak of double descent is read as a peak of the travel to the nearest fit, which is largest where the weakest pattern is weakest. **argued**.
- **Negative result.** The prediction that random ReLU features peak at 19 to 21 features, for 20 points, failed: the test error was largest at 129 and the travel at 65 (300 data sets). **failed**.
- **Negative result.** With both layers of a one-hidden-layer ReLU network trained on 20 noisy points, neither
  Adam nor Levenberg-Marquardt reached the labels at any width up to 256, and the predicted peak near
  the first fitting width was not seen (50 data sets, one seed). **failed**.
- **Negative result.** The prediction that without noise the peak stays, at least 100 times the error at 9 parameters, failed: it is 5 times for waves of one height, and for waves scaled by 1/k the largest error is at 3 parameters. **failed**.
- **New measurement.** More data can hurt: with 41 waves the median test error was 0.82 at 20 points, largest at 41 and 0.17 at 80 (300 data sets). **measured**.
- **Known.** The squared travel as a sum of squared residual over strength, its mean under label noise, and that a new training row cannot raise the smallest eigenvalue of the kernel; all three checked by Lean in `TravelSum.lean`. **proved**.
- **New measurement.** For random ReLU features and 20 points, the median test error sorted by rank was largest at rank 19 (300 data sets, one seed); the prediction that the peak of a draw lies within a factor of 2 of the first size of full rank failed (42 per cent). **measured**.
- **New proof in Lean.** The smallest eigenvalue falls up to the interpolation threshold and rises after it; the proof checked by Lean (`weakest_strength_falls_until_the_threshold_and_rises_after`) was written for this book. **proved**.
- **Known.** Model-wise and sample-wise double descent (Belkin and others; Nakkiran and others), the eigenvalue interlacing behind the dip, and the ordering of gradient descent from strong patterns to weak ones.
