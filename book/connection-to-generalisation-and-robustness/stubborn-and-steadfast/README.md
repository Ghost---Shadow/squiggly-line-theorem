# Stubbornness and steadfastness: two orders, one ellipse

**Proofs:** [`Steadfastness.lean`](Steadfastness.lean) and [`SteadfastOpened.lean`](SteadfastOpened.lean).
**Experiments:** [`steadfast_points.ipynb`](steadfast_points.ipynb), [`steadfast_points_egg_carton.ipynb`](steadfast_points_egg_carton.ipynb), [`steadfast_opened.ipynb`](steadfast_opened.ipynb).

> **Why it matters.** A change of weights of a given size moves some outputs far and others hardly at
> all. Knowing which is which says what a model holds on to.
>
> **Where it fits.** A geometric page on the travel of the weights, after [Pruning and
> forgetting](../pruning-and-forgetting/README.md).

> A weight change of length 1 can move the outputs anywhere inside one ellipse. The
> patterns are ordered by the ellipse's axes: that is the stubbornness order, and for
> patterns it is also the steadfastness order. The points are ordered by the box around the
> ellipse: that is the steadfastness order of points. As the model grows, the set of the
> most steadfast points settles when the points' average squared features have different
> limits, and keeps changing when they all have the same limit. With two inputs and product
> features, the egg carton, both orders multiply: a point's number is the product of its
> two coordinates' numbers, and the strengths are the products of the strengths.

**How to read this page.** Section 1 is the picture and one example by hand. Sections 2
and 3 turn the two orders of the
[preliminaries](../../front-and-back-matter/preliminaries/README.md#stubbornness-order-and-steadfastness-order) into
definitions and theorems. Section 4 answers the question about growth. Section 5 is about
the "19%". Section 6 has the measured numbers. Section 7 does it all again for two inputs,
the egg carton, where both orders multiply. Section 8 takes up five questions the two orders leave.

**Prerequisites.** *Pattern*, *strength* and *kernel* each have a picture in the
[preliminaries](../../front-and-back-matter/preliminaries/README.md). Standard names are given beside the book's
words: the stubbornness order is the **spectrum** of the kernel, and the steadfastness
number of a point is the **diagonal of the kernel**, `K[i, i]`.

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. The picture

The model is linear in its weights: the outputs at the `n` training points are `A @ w`, with
one row of `A` per point and one column per feature. Move the weights by `d`. The outputs
move by `A @ d`.

**Example (by hand).** Two points, two features:

```python
A = np.array([[1.0, 0.0],
              [1.2, 0.5]])
K = A @ A.T          # [[1.0, 1.2], [1.2, 1.69]], the kernel
```

All the output changes `A @ d` that a weight change of length 1 can reach form an ellipse
in the plane of the two outputs.

![An ellipse in the plane of the two outputs, long and thin, tilted. Its two half-axes are drawn as arrows, the long one of length 1.61 and the short one of length 0.31, the short one labelled as the most stubborn pattern. A box just holds the ellipse: its half-width is 1.00, the most point 1 can move, and its half-height 1.30, the most point 2 can move. Point 1 is the steadier point.](steadfast-two-orders-diagram.png)

- **The axes of the ellipse are the eigen-patterns.** Their half-lengths are the roots of the
  eigenvalues of `K`: `√2.59 = 1.61` and `√0.096 = 0.31`. The short axis is the pattern
  "point 1 up, point 2 down by three quarters as much" (`u = (0.80, −0.60)`). No weight
  change of length 1 moves the outputs along it by more than 0.31. It is the most
  **stubborn** pattern.
- **The box around the ellipse is the points.** Point 1 moves by at most `√K[0, 0] = 1`,
  point 2 by at most `√K[1, 1] = 1.3`. Point 1 is the more **steadfast** point.

So there is one object and two questions about it: how far it reaches along a pattern, and
how far it reaches at a point. The rest of the page says this in general.

## 2. Patterns: one order, by strength

**Definition (strength of a pattern).** For an output pattern `u`, its strength is
`u @ K @ u`, the squared length of `A.T @ u`.

```lean
noncomputable def GET_PATTERN_STRENGTH
    (predict : Weights →L[ℝ] Outputs) (pattern : Outputs) : ℝ :=
  ‖adjoint predict pattern‖ ^ 2
```

**Definition (stubbornness order).** One pattern is at least as stubborn as another when
its strength is no larger.

```lean
def IS_AT_LEAST_AS_STUBBORN
    (predict : Weights →L[ℝ] Outputs) (first second : Outputs) : Prop :=
  GET_PATTERN_STRENGTH predict first ≤ GET_PATTERN_STRENGTH predict second
```

### Theorem 1 (how far a pattern can be moved)

> However the weights move, the outputs along a pattern change by at most the root of its
> strength times the length of the weight change (**proved**).

```lean
theorem outputs_along_a_pattern_move_at_most_root_strength_times_distance
    (predict : Weights →L[ℝ] Outputs)
    (pattern : Outputs)
    (weights start_weights : Weights) :
    let move_along_pattern :=
      |inner ℝ pattern (predict weights - predict start_weights)|
    let strength       := GET_PATTERN_STRENGTH predict pattern
    let distance_moved := ‖weights - start_weights‖
    move_along_pattern ≤ √strength * distance_moved := by
  unfold_named_pieces
  unfold GET_PATTERN_STRENGTH
  rw [← map_sub, ← adjoint_inner_left, Real.sqrt_sq (norm_nonneg _)]
  exact abs_real_inner_le_norm _ _
```

**Idea of the proof.** The change along `u` is `u @ A @ d`, which is `(A.T @ u) @ d`. A dot
product is at most the product of the two lengths (Cauchy-Schwarz).

### Theorem 2 (the bound is reached)

> The weight change `A.T @ u` moves the outputs along `u` by exactly root strength times its
> own length (**proved**).

```lean
theorem some_weight_change_moves_a_pattern_by_root_strength_times_its_length
    (predict : Weights →L[ℝ] Outputs)
    (pattern : Outputs) :
    let weight_change      := adjoint predict pattern
    let move_along_pattern := inner ℝ pattern (predict weight_change)
    let strength           := GET_PATTERN_STRENGTH predict pattern
    move_along_pattern = √strength * ‖weight_change‖ := by
```

The preliminaries said this bound was "not stated in that form in the Lean". Theorems 1 and
2 are that statement.

### Theorem 3 (on the eigen-patterns the order is the spectrum)

> If the kernel sends a pattern to `λ` times itself, the pattern's strength is `λ` times its
> squared length (**proved**).

```lean
theorem strength_of_an_eigen_pattern_is_its_eigenvalue
    (predict : Weights →L[ℝ] Outputs)
    (pattern : Outputs)
    (eigenvalue : ℝ)
    (is_an_eigen_pattern : predict (adjoint predict pattern)
        = eigenvalue • pattern) :
    GET_PATTERN_STRENGTH predict pattern = eigenvalue * ‖pattern‖ ^ 2 := by
```

So listing the eigen-patterns from the most stubborn is listing the eigenvalues of the
kernel from the smallest: the spectrum.

### Theorem 4 (for patterns, steadfast and stubborn are the same order)

> A pattern that is at least as stubborn can be moved no further, for every budget of
> weight change (**proved**).

```lean
theorem more_stubborn_pattern_is_moved_less_by_every_weight_change_budget
    (predict : Weights →L[ℝ] Outputs)
    (first second : Outputs)
    (first_is_at_least_as_stubborn :
        IS_AT_LEAST_AS_STUBBORN predict first second)
    (weight_change_budget : ℝ)
    (budget_is_not_negative : 0 ≤ weight_change_budget) :
    let largest_move_of_first :=
      √(GET_PATTERN_STRENGTH predict first) * weight_change_budget
    let largest_move_of_second :=
      √(GET_PATTERN_STRENGTH predict second) * weight_change_budget
    largest_move_of_first ≤ largest_move_of_second := by
```

**Why one word is about learning and the other about forgetting.** Both are read off the
same number.

- *Stubborn, slow to learn:* one gradient step multiplies the error along an eigen-pattern
  of strength `s` by `1 − (learning rate) × s` (**proved** elsewhere in the repository:
  `one_step_shrinks_one_direction`, `each_direction_runs_on_its_own_clock`). Low strength,
  slow learning.
- *Steadfast, hard to disturb:* Theorems 1 and 2. Low strength, little movement when the
  weights move for another reason, such as a new task
  ([Catastrophic forgetting](../pruning-and-forgetting/README.md)).

> **Key takeaway.** For patterns there is one order. What is slowest to learn is hardest to
> disturb, because both are the pattern's strength.

## 3. Points: the diagonal of the kernel

**Definition (steadfastness number of a point).** `K[i, i]`, the sum of the point's squared
features. Smaller is steadier.

```lean
def GET_POINT_STEADFASTNESS
    (feature_matrix : Matrix Points Features ℝ) (point : Points) : ℝ :=
  ∑ feature, feature_matrix point feature ^ 2
```

### Theorem 5 (how far the output at a point can be moved)

> The squared change of the output at a point is at most `K[i, i]` times the squared length
> of the weight change (**proved**).

```lean
theorem output_at_a_point_moves_at_most_root_steadfastness_times_distance
    (feature_matrix : Matrix Points Features ℝ)
    (point : Points)
    (weight_change : Features → ℝ) :
    let output_change :=
        ∑ feature, feature_matrix point feature * weight_change feature
    let squared_distance_moved := ∑ feature, weight_change feature ^ 2
    output_change ^ 2
      ≤ GET_POINT_STEADFASTNESS feature_matrix point
          * squared_distance_moved := by
```

### Theorem 6 (a point is a pattern)

> `K[i, i]` is the strength of the pattern that is 1 at point `i` and 0 elsewhere
> (**proved**).

```lean
theorem point_steadfastness_is_the_strength_of_the_points_own_pattern
    [Fintype Points] [DecidableEq Points]
    (feature_matrix : Matrix Points Features ℝ)
    (point : Points) :
    let own_pattern : Points → ℝ := Pi.single point 1
    let pulled_back : Features → ℝ := Matrix.vecMul own_pattern feature_matrix
    ∑ feature, pulled_back feature ^ 2
        = GET_POINT_STEADFASTNESS feature_matrix point := by
```

**This is where the two orders agree, and where they do not.** A point is one particular
pattern, and its number is that pattern's strength (Theorem 6). But a point is usually not
an eigen-pattern. In the example the most stubborn pattern has strength 0.096, and the
steadier point has `K[0, 0] = 1`: no single point is as hard to move as the most stubborn
pattern, because that pattern uses both points at once. The box is never inside the
ellipse.

> **Key takeaway.** The steadfastness order of points is the stubbornness order restricted
> to the `n` patterns that are single points.

## 4. As the model grows

Now add features and keep the old ones.

### Theorem 7 (no point gets more steadfast)

> With the old features kept, the new `K[i, i]` is the old one plus the squares of the
> added features. So it never falls (**proved**).

```lean
theorem adding_features_never_makes_a_point_more_steadfast
    (old_features : Matrix Points Features ℝ)
    (added_features : Matrix Points Extra ℝ)
    (point : Points) :
    let grown_features : Matrix Points (Features ⊕ Extra) ℝ :=
      Matrix.of (fun point => Sum.elim (old_features point) (added_features point))
    GET_POINT_STEADFASTNESS grown_features point
        = GET_POINT_STEADFASTNESS old_features point
          + GET_POINT_STEADFASTNESS added_features point
      ∧ GET_POINT_STEADFASTNESS old_features point
        ≤ GET_POINT_STEADFASTNESS grown_features point := by
```

### Theorem 8 (when two points keep their order)

> If one point is steadier than another, it stays steadier after the model grows, unless
> the added features give it more than the gap in excess (**proved**).

```lean
theorem order_of_two_points_is_kept_while_the_added_features_differ_by_less_than_the_gap
    (old_features : Matrix Points Features ℝ)
    (added_features : Matrix Points Extra ℝ)
    (steadier other : Points)
    (excess_is_below_the_gap :
      GET_POINT_STEADFASTNESS added_features steadier
          - GET_POINT_STEADFASTNESS added_features other
        < GET_POINT_STEADFASTNESS old_features other
          - GET_POINT_STEADFASTNESS old_features steadier) :
    let grown_features : Matrix Points (Features ⊕ Extra) ℝ :=
      Matrix.of (fun point => Sum.elim (old_features point) (added_features point))
    GET_POINT_STEADFASTNESS grown_features steadier
      < GET_POINT_STEADFASTNESS grown_features other := by
```

**Example (by hand).** In the example `K[0, 0] = 1` and `K[1, 1] = 1.69`, a gap of 0.69.
Add one feature with values 0.9 at point 1 and 0.2 at point 2: the excess is
`0.81 − 0.04 = 0.77`, more than the gap. The new numbers are 1.81 and 1.73, and the order
has flipped. With 0.8 and 0.2 the excess is 0.60 and the order holds.

Every `K[i, i]` grows with the number of features `p`, so compare `K[i, i] / p`, the
point's **average squared feature**.

### Theorem 9 (different limits fix the order)

> If `K[i, i] / p` has a limit at every point as the model grows, then from some size on
> every two points whose limits differ are ordered as their limits are (**proved**).

```lean
theorem points_with_different_limits_keep_their_order_from_some_size_on
    [Finite Points]
    (mean_square_feature : ℕ → Points → ℝ)
    (limit : Points → ℝ)
    (has_a_limit : ∀ point,
      Tendsto (fun size => mean_square_feature size point)
          atTop (𝓝 (limit point))) :
    ∀ᶠ size in atTop, ∀ steadier other,
      limit steadier < limit other →
        mean_square_feature size steadier < mean_square_feature size other := by
```

### Theorem 10 (the set of the most steadfast points settles)

> If every point of a set has a smaller limit than every point outside it, then from some
> size on that set is the set of the most steadfast points, and stays so (**proved**).

```lean
theorem set_of_most_steadfast_points_settles_when_the_limits_separate_it
    [Finite Points]
    (mean_square_feature : ℕ → Points → ℝ)
    (limit : Points → ℝ)
    (has_a_limit : ∀ point,
      Tendsto (fun size => mean_square_feature size point)
          atTop (𝓝 (limit point)))
    (most_steadfast : Set Points)
    (limits_separate_the_set :
      ∀ inside ∈ most_steadfast, ∀ outside ∉ most_steadfast, limit inside
          < limit outside) :
    ∀ᶠ size in atTop, ∀ inside ∈ most_steadfast, ∀ outside ∉ most_steadfast,
      mean_square_feature size inside < mean_square_feature size outside := by
```

**Idea of both proofs.** Two sequences with different limits are eventually apart. There
are finitely many pairs of points, so one size works for all of them.

**So the answer to "does the set stay the same" is a question about the limit.**

- **Random ReLU features** `max(w x + b, 0)`, with `w` standard normal and `b` uniform on
  `[−1, 1]`: the limit is `(x² + 1/3) / 2` (**argued**: `w x + b` is as often negative as
  positive, so the average of the squared ReLU is half the average of `(w x + b)²`;
  checked by simulation in the notebook). It is smallest at `x = 0` and different for
  points at different distances from 0. By Theorem 10 the set settles on the points
  nearest 0.
- **Waves with a random phase** `cos(3 w x + π b)`: the limit is `1/2` at every point
  (**argued**: a cosine squared averages to a half over a uniform phase). No set is
  separated by the limits, and Theorem 10 says nothing. Section 5 is about this case.
- **Sine and cosine pairs:** every point ties exactly, at every size.

### Theorem 11 (sine and cosine pairs tie at every point)

> With `m` pairs `sin(k x), cos(k x)`, the sum of the squared features is `m` at every input
> (**proved**).

```lean
theorem sine_and_cosine_pairs_make_every_point_equally_steadfast
    (pair_count : ℕ) (input : ℝ) :
    ∑ wave ∈ Finset.range pair_count,
        (Real.sin ((wave + 1) * input) ^ 2 + Real.cos ((wave + 1) * input) ^ 2)
      = pair_count := by
```

> **Key takeaway.** The set of the most steadfast points is a property of the feature
> family's limit, when the limit tells the points apart. ReLU features prefer the points
> near their hinges' centre. Waves prefer no point.

## 5. When the limits tie: the 19%

With random-phase waves every point has the same limit, so the order is decided by the
random leftovers: `K[i, i] − p/2` is a sum of `p` independent terms with average zero.
Doubling the model adds `p` more such terms, independent of the first `p`.

### Theorem 12 (after a doubling, half of the leftover is new)

> Take the gap between two points' `K[i, i]` from the first half of the features, and the
> gap from the features added by a doubling: uncorrelated and of the same size. Then the gap
> before the doubling and the gap after have correlation `1/√2`, about 0.71 (**proved**;
> random numbers of mean zero are treated as vectors, covariance as the inner product).

```lean
theorem doubling_the_features_leaves_a_correlation_of_one_over_root_two
    (first_half second_half : Variables)
    (uncorrelated : inner ℝ first_half second_half = 0)
    (same_size : ‖first_half‖ = ‖second_half‖)
    (first_half_is_not_zero : first_half ≠ 0) :
    let after_doubling := first_half + second_half
    let correlation :=
      inner ℝ first_half after_doubling / (‖first_half‖ * ‖after_doubling‖)
    correlation = 1 / √2 := by
```

**What follows** (**argued**, with the central limit theorem, **recollected**). For large `p`
the leftovers of the `n` points are close to a Gaussian vector `g` times `√p`. After the
doubling they are `g + g'` with `g'` an independent copy. The chance that the `N` smallest
entries are the same set before and after is then a fixed number: it depends on `N`, on
`n`, and on how alike neighbouring points' features are, and on nothing else. In
particular it does not depend on `p`: the set never settles, at any size.

For these waves the covariance of the leftovers of two points is
`(1/8) × exp(−18 (x_i − x_j)²)` (**argued**; checked by simulation in the notebook). With
it the model has no free number, and its share can be compared with the measured one for
every `N` and `n` (Section 6).

**Is the 19% an 80-20 rule?** No. An 80-20 rule (**recollected**: the Pareto principle) is
about a few causes carrying most of an effect, and it comes from long-tailed distributions.
Here nothing is long-tailed: the share is the chance that a Gaussian vector and a
half-renewed copy of it agree on their `N` smallest entries. It moves with `N` and `n`
(Section 6), and 19% was the value for 3 of 12 points with 100 seeds.

## 6. Measured

The [notebook](steadfast_points.ipynb) has 12 points
between −0.9 and 1, features that are nested (the model with `2p` features keeps the `p` it
had), and seeds that redraw the features. Its first half was run on 11 Dec 2026, with
predictions that were not blind (a one-seed trial had been seen, and the notebook says so).
The second half was added on 18 Dec 2026 with six predictions written before the run, when
the measured shares of the first half were already known. All six held. I recomputed the
model's share for two settings with my own code and another seed: 0.153 and 0.093, the
same.

### The set settles for ReLU and not for the waves

![Two panels, K[i,i] divided by the number of features against the number of features for 12 points and one seed. For random ReLU features the 12 lines separate and flatten at 12 different levels, the three points nearest 0 lowest. For random-frequency waves all 12 lines come together at one half and keep crossing.](steadfast-order-settles.png)

Share of 100 seeds in which the 3 most steadfast points are the same set at one size and
at the next (**measured**):

| features | random ReLU | random-frequency waves |
|---|---|---|
| 8 → 32 | 0.21 | 0.06 |
| 32 → 128 | 0.39 | 0.07 |
| 128 → 500 | 0.74 | 0.07 |
| 500 → 1000 | 0.94 | 0.12 |
| 1000 → 2000 | 0.98 | 0.18 |
| 2000 → 4000 | 1.00 | 0.19 |

- **ReLU: the set settles,** and at 4,000 features it is the 3 points nearest 0 in every
  seed, as Theorem 10 with the limit `(x² + 1/3) / 2` says. The limit itself agrees with a
  simulation of a million features within 0.6% at every point.
- **Waves: the set does not settle.** After a doubling it is the same in about one seed in
  six, at 500 features as at 2,000.
- **Sine and cosine pairs** tie exactly at every point (Theorem 11; a check that cannot
  fail).

### The share is predicted with no free number

![For five settings, the measured share of seeds in which the set is the same at 2000 and 4000 features, with a bar of two standard errors, beside the share from the Gaussian model with the covariance of the waves and from the same model with independent points. The first model sits inside every bar. The independent-points model is too low, by a lot for 24 and 50 points. A dotted line at 0.20 marks where an 80-20 rule would sit: only the first setting's bar reaches near it.](steadfast-share-predicted.png)

The model of Section 5: a Gaussian vector with covariance `(1/8) exp(−18 (x_i − x_j)²)`,
and the same vector plus an independent copy. Its share against the measured one, 2,000
against 4,000 features (**measured**; 400 seeds, 200,000 draws of the model):

| the N most steadfast of n points | measured | model | model with independent points |
|---|---|---|---|
| 3 of 12 | 0.158 | 0.153 | 0.129 |
| 6 of 12 | 0.102 | 0.091 | 0.071 |
| 3 of 24 | 0.147 | 0.146 | 0.061 |
| 5 of 50 | 0.102 | 0.093 | 0.005 |
| 10 of 50 | 0.030 | 0.025 | 0.000 |

- **The model is within 0.011 of the measured share in all five settings** (prediction G1,
  **held**: within 0.05). The measured shares have a standard error of about 0.02.
- **The covariance formula holds:** largest gap to a simulation 0.0003 (G0).
- **It also gives the larger steps:** for 8 → 32, 32 → 128 and 128 → 500 features the model
  says 0.070, 0.071, 0.072 and the notebook measured 0.06, 0.07, 0.07 (G3, **held**). For
  the three doublings it says 0.153 and the notebook measured 0.12, 0.18, 0.19 with 100
  seeds (G2, **held**).
- **Neighbouring points matter.** With independent points the model is far too low for 24
  and 50 points. Nearby points have alike features, so they swap places with each other and
  the set changes less often.
- **The share depends on how much the model grows** (model, 3 of 12): 0.51 for 10% more
  features, 0.35 for 25% more, 0.15 for a doubling, 0.07 for four times, 0.03 for sixteen
  times.

### Not an 80-20 rule

The model's share goes from 0.153 down to 0.025 over the five settings, a factor of 6
(G4, **held**: more than 2). The measured shares follow it. One setting of five is between
0.15 and 0.25. The 19% of the first run was the 3-of-12 setting with 100 seeds; with 400
seeds it is 15.8%, and the model says 15.3%.

## 7. Two inputs: the egg carton

The author's ask of 18 Dec 2026: extend this page to the egg carton model. The
[egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) has two inputs, `x` across and `y` up, and its
features are products: a feature across times a feature up.

```python
E = np.kron(A, B)      # A: [positions across, features across], B: [positions up, features up]
# row (i, j) of E is the point (x_i, y_j); column (a, b) is feature a across times feature b up
K = E @ E.T            # the kernel of the egg carton on the grid of all pairs of positions
```

**Example (by hand).** Across, the two positions and two features of Section 1. Up, two
more:

```python
A = np.array([[1.0, 0.0],
              [1.2, 0.5]])      # K across: diagonal 1.00, 1.69; eigenvalues 2.59, 0.096
B = np.array([[2.0, 0.0],
              [1.0, 1.0]])      # K up:     diagonal 4, 2;       eigenvalues 5.24, 0.76
```

Both orders of the egg carton are multiplication tables.

| `K[i, i]` of the point | up position 1 (4) | up position 2 (2) |
|---|---|---|
| across position 1 (1.00) | 4.00 | **2.00** |
| across position 2 (1.69) | 6.76 | 3.38 |

| strength of the pattern | strong pattern up (5.24) | weak pattern up (0.76) |
|---|---|---|
| strong pattern across (2.59) | 13.58 | 1.98 |
| weak pattern across (0.096) | 0.50 | **0.074** |

The steadiest of the four points is the one that is steadiest across and steadiest up. The
most stubborn of the four eigen-patterns is the weak pattern across times the weak pattern
up, and it is more than six times weaker than the next one.

![A diagram drawn by the notebook steadfast_points_egg_carton.ipynb from its numbers: two multiplication tables. Left: the K[i,i] of the two positions across (1.00, 1.69) down the side, of the two positions up (4, 2) along the top, and the four products in the cells; the cell 2.00 is marked as the steadiest point. Right: the strengths across (2.594, 0.096) and up (5.236, 0.764) and their four products; the cell 0.074 is marked as the most stubborn pattern.](steadfast-egg-carton-product-diagram.png)

In the picture of Section 1: the egg carton's ellipse has one axis for every pair of an
axis across and an axis up, and its half-length is the product of the two half-lengths. The
box around it has, at every point, the product of the two half-widths.

### Theorem 13 (the product of two eigen-patterns is an eigen-pattern, and the strengths multiply)

> Take an eigen-pattern of the kernel across, with its strength (eigenvalue), and one of
> the kernel up. On the grid of all pairs of positions, the pattern "one times the other"
> is an eigen-pattern of the egg carton's kernel, and its strength is the product of the two
> strengths (**proved**).

```lean
theorem product_of_two_eigen_patterns_is_an_eigen_pattern_of_the_egg_carton
    [Fintype PointsAcross] [Fintype PointsUp]
    (across : Matrix PointsAcross FeaturesAcross ℝ)
    (up : Matrix PointsUp FeaturesUp ℝ)
    (pattern_across : PointsAcross → ℝ)
    (pattern_up : PointsUp → ℝ)
    (strength_across strength_up : ℝ)
    (is_an_eigen_pattern_across : ∀ point,
      ∑ other, GET_KERNEL_ENTRY across point other * pattern_across other
        = strength_across * pattern_across point)
    (is_an_eigen_pattern_up : ∀ point,
      ∑ other, GET_KERNEL_ENTRY up point other * pattern_up other
        = strength_up * pattern_up point) :
    let product_pattern : PointsAcross × PointsUp → ℝ :=
      fun point => pattern_across point.1 * pattern_up point.2
    let egg_carton := MAKE_EGG_CARTON_FEATURES across up
    ∀ point,
      ∑ other, GET_KERNEL_ENTRY egg_carton point other * product_pattern other
        = strength_across * strength_up * product_pattern point := by
```

**Idea of the proof.** By Theorem 14 the kernel is a product, so the sum over all points of
the grid splits into a sum across times a sum up. Each is the eigen-pattern's own equation.

With `m` positions across and `n` up this gives `m × n` eigen-patterns, which are all of
them (**recollected**: the eigenvalues of a Kronecker product; checked in the notebook). So
the **stubbornness order of the egg carton is the order of the products**, and:

- **The most stubborn pattern is the product of the two most stubborn ones.**
- **The spread of the strengths multiplies.** Across, the weakest strength is 27 times
  below the strongest; up, 6.9 times; in the egg carton, 184 times. A model that is
  moderately hard to fit along each input is very hard to fit along both. This is why the
  wall of the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md) is no lower with two inputs
  (**argued**: the travel along a pattern is the residual over the root of its strength).

The same holds for the strength of any product pattern, eigen-pattern or not
(`strength_of_a_product_pattern_on_the_egg_carton_is_the_product_of_the_two_strengths`,
**proved**).

### Theorem 14 (the kernel of the egg carton is the product of the two kernels)

> How alike two points of the plane look to the egg carton is how alike their positions
> across look, times how alike their positions up look (**proved**; **recollected** as the
> product kernel, or tensor product kernel).

```lean
theorem kernel_of_the_egg_carton_is_the_product_of_the_two_kernels
    (across : Matrix PointsAcross FeaturesAcross ℝ)
    (up : Matrix PointsUp FeaturesUp ℝ)
    (first second : PointsAcross × PointsUp) :
    GET_KERNEL_ENTRY (MAKE_EGG_CARTON_FEATURES across up) first second
      = GET_KERNEL_ENTRY across first.1 second.1
          * GET_KERNEL_ENTRY up first.2 second.2 := by
```

**Idea of the proof.** A sum over pairs of features of a product of two terms, one that
depends only on the feature across and one only on the feature up, is the product of the
two sums.

The theorem is for any two points, on a grid or not: only their own rows of features enter.

### Theorem 15 (a point's number is the product of its two coordinates' numbers)

> `K[i, i]` of the point `(x, y)` is `K[i, i]` of `x` across times `K[i, i]` of `y` up. So
> a point that is at least as steadfast in both coordinates is at least as steadfast
> (**proved**).

```lean
theorem steadfastness_of_an_egg_carton_point_is_the_product_of_its_two_coordinates
    (across : Matrix PointsAcross FeaturesAcross ℝ)
    (up : Matrix PointsUp FeaturesUp ℝ)
    (point : PointsAcross × PointsUp) :
    GET_POINT_STEADFASTNESS (MAKE_EGG_CARTON_FEATURES across up) point
      = GET_POINT_STEADFASTNESS across point.1
          * GET_POINT_STEADFASTNESS up point.2 := by
```

```lean
theorem egg_carton_point_steadier_in_both_coordinates_is_steadier
    (across : Matrix PointsAcross FeaturesAcross ℝ)
    (up : Matrix PointsUp FeaturesUp ℝ)
    (first second : PointsAcross × PointsUp)
    (steadier_across :
      GET_POINT_STEADFASTNESS across first.1
          ≤ GET_POINT_STEADFASTNESS across second.1)
    (steadier_up :
      GET_POINT_STEADFASTNESS up first.2
          ≤ GET_POINT_STEADFASTNESS up second.2) :
    GET_POINT_STEADFASTNESS (MAKE_EGG_CARTON_FEATURES across up) first
      ≤ GET_POINT_STEADFASTNESS
          (MAKE_EGG_CARTON_FEATURES across up) second := by
```

**What it says about the order.** Inside one row, the order of the points is the order of
their positions across, and inside one column the order of their positions up. Between a
point that is steadier across and one that is steadier up, the products decide (in the
example, 2.00 against 6.76 on one diagonal, 4.00 against 3.38 on the other).

**As the model grows.** Where a one-input family has a limit `L(x)` for `K[i, i] / p`
(Section 4), the egg carton with every pair of features has the limit `L(x) L(y)`
(**proved** by Theorem 15 at every size). For random ReLU products
`max(w1 x + b1, 0) × max(w2 y + b2, 0)` the limit is `(x² + 1/3)(y² + 1/3) / 4`
(**argued**; checked by simulation). By Theorem 10 the set of the most steadfast points
settles, on the points nearest the centre in the sense of this product. Its level curves
are not circles: a point on an axis is steadier than a point on the diagonal at the same
distance.

### Theorem 16 (sine and cosine products tie every point)

> Keep any set of frequency pairs, and for each pair the four products of a cosine or sine
> across with a cosine or sine up. The sum of the squared features is the number of pairs,
> at every point of the plane (**proved**).

```lean
theorem egg_carton_sine_and_cosine_products_make_every_point_equally_steadfast
    (frequency_pairs : Finset (ℝ × ℝ))
    (across up : ℝ) :
    ∑ pair ∈ frequency_pairs,
        ((Real.cos (pair.1 * across) * Real.cos (pair.2 * up)) ^ 2
          + (Real.cos (pair.1 * across) * Real.sin (pair.2 * up)) ^ 2
          + (Real.sin (pair.1 * across) * Real.cos (pair.2 * up)) ^ 2
          + (Real.sin (pair.1 * across) * Real.sin (pair.2 * up)) ^ 2)
      = frequency_pairs.card := by
```

This is Theorem 11 for two inputs, and it holds for any shape of the kept set: a square of
frequency pairs, a quarter circle, or one pair. For the egg carton made of sines the box
around the ellipse is a cube. Every point is as steadfast as every other, and all the
difference is between patterns.

### Theorem 17 (tent-wave products do not tie)

> A triangle wave with the zeros and peaks of the cosine, and the same wave moved a quarter
> period, have heights that add to one. Their squares add to between a half and one: to one
> exactly at a zero of one of them, and to a half where the two are equally high. The four
> products of one frequency pair add to between a quarter and one (**proved**).

```lean
theorem tent_wave_pair_adds_to_between_a_half_and_one
    (cosine_like sine_like : ℝ)
    (heights_add_to_one : |cosine_like| + |sine_like| = 1) :
    let sum_of_squares := cosine_like ^ 2 + sine_like ^ 2
    let is_between_a_half_and_one := 1 / 2 ≤ sum_of_squares ∧ sum_of_squares ≤ 1
    let is_one_exactly_at_a_zero_of_one_wave :=
      sum_of_squares = 1 ↔ cosine_like = 0 ∨ sine_like = 0
    is_between_a_half_and_one ∧ is_one_exactly_at_a_zero_of_one_wave := by
```

```lean
theorem tent_wave_egg_carton_products_add_to_between_a_quarter_and_one
    (cosine_like_across sine_like_across cosine_like_up sine_like_up : ℝ)
    (heights_across_add_to_one : |cosine_like_across| + |sine_like_across| = 1)
    (heights_up_add_to_one : |cosine_like_up| + |sine_like_up| = 1) :
    let sum_of_squares :=
      (cosine_like_across * cosine_like_up) ^ 2 + (cosine_like_across * sine_like_up) ^ 2
        + (sine_like_across * cosine_like_up) ^ 2 + (sine_like_across * sine_like_up) ^ 2
    1 / 4 ≤ sum_of_squares ∧ sum_of_squares ≤ 1 := by
```

**Which points the tents prefer.** At a position `x`, the pair of frequency `j` adds to
`1 − 2 q (1 − q)`, with `q` the part of `2 j x` after the point. Averaged over the
frequencies `1 … K` this tends to

    2/3 + 1 / (3 b²)     when 2x = a / b in lowest terms,     and to 2/3 when x is irrational

(**argued**: for `2x = a/b` the values of `q` run evenly through the multiples of `1/b`;
checked in the notebook). So with tent waves the least steadfast positions are the simple
fractions: `x = 0` and `x = 1/2` carry the full 1, `x = 1/4` carries 0.75, `x = 1/3`
carries 0.70. The most steadfast positions are those far from every simple fraction. For
the egg carton the two coordinates multiply (Theorem 15): the least steadfast points are
the corners of the coarse lattice, where every tent wave has a peak or a zero in both
directions.

> **Key takeaway.** In the egg carton both orders are multiplication tables. Sines tie
> every point, as they do for one input. Tents single out the simple fractions, and ReLU
> products the centre.

### When the limits tie, in two inputs

Random product waves `cos(3 w1 x + π b1) × cos(3 w2 y + π b2)` have the same mean square,
`1/4`, at every point. As in Section 5 the order is then decided by the leftovers, and half
of every leftover is new after a doubling (Theorem 12 does not care how many inputs there
are). What changes is the covariance of the leftovers of two points:

    (e1 + e2) / 32 + e1 e2 / 64,    e1 = exp(−18 (x − x')²),    e2 = exp(−18 (y − y')²)

(**argued**: the one-input average `1/4 + e/8`, multiplied for the two independent
coordinates, minus `1/16`; checked by simulation). Two far points in the same row have
`e2 = 1`, so their leftovers have correlation `(1/32) / (5/64) = 0.4`. **A row and a
column tie their points together**, however far apart the points are. With one input, only
neighbours were alike.

### Measured, for the egg carton

From [`steadfast_points_egg_carton.ipynb`](steadfast_points_egg_carton.ipynb).
The predictions were written and committed on 18 Dec 2026 before the notebook existed
([the prediction file](PREDICTIONS-steadfast-egg-carton.md)).
**All 16 items held**: 7 predictions, 4 checks of formulas derived by hand, and 5 checks of
proved or recollected statements. A second reader recomputed the three derived formulas and
the weakest of the shares with a separate script and seed (below).

**The proved statements** hold to 13 digits on random matrices, and the strengths of the
egg carton's kernel are the products of the two lists of strengths (the **recollected** fact;
largest difference `2e-13`).

**ReLU products: the set settles, on the product limit.** 25 points on a 5 × 5 grid, the 3
most steadfast, 100 seeds (**measured**):

| features | same set at this size and the next: ReLU products | random product waves |
|---|---|---|
| 32 → 128 | 0.12 | 0.03 |
| 128 → 500 | 0.36 | 0.03 |
| 500 → 2000 | 0.56 | 0.01 |
| 2000 → 4000 | 0.87 | 0.05 |
| 4000 → 8000 | 0.96 | 0.05 |
| 8000 → 16000 | 1.00 | 0.04 |

![The share of 100 seeds with the same 3 steadiest points at one size and the next, against the number of features. ReLU products rise from 0.12 to 1.00. Random product waves stay below 0.06.](steadfast-egg-carton-relu-settles.png)

- **The limit formula holds:** with two million features `K[i, i] / p` is within 0.7% of
  `(x² + 1/3)(y² + 1/3) / 4` at all 25 points (a check of a derived formula).
- **The set settles on the limit's set** in every one of 100 seeds at 16,000 features
  (predicted: at least 90%; **held**). It needs more features than with one input, where
  4,000 were enough: a product of two features varies more.
- **The egg carton's order is not the round one.** Of the points `A = (1, 0)` and
  `B = (0.6, 0.6)`, the ReLU products make `A` the steadier in 99% of the seeds, and ridge
  features `max(w1 x + w2 y + b, 0)`, which are not an egg carton, make `B` the steadier in
  100% (both predicted; **held**). `A` is further from the centre and still steadier,
  because it is on an axis.

![Two panels over the square of inputs. Left, ReLU products: filled contours of the limit of K[i,i] over p, shaped like rounded diamonds, with the 25 grid points, the three steadiest marked by stars, and the points A on the axis and B on the diagonal. Right, ridge features: the contours are circles.](steadfast-egg-carton-relu-limit.png)

**Tent waves: the simple fractions are the least steadfast** (no randomness; 4096
frequencies; **measured**).

| position `x` | `2x = a / b` | `K1(x) / K` | `2/3 + 1 / (3 b²)` |
|---|---|---|---|
| 0 and 1/2 | `b = 1` | 1.0000 | 1.0000 |
| 1/4 | `b = 2` | 0.7500 | 0.7500 |
| 1/3 | `b = 3` | 0.7037 | 0.7037 |
| 1/8 | `b = 4` | 0.6875 | 0.6875 |
| 0.3 | `b = 5` | 0.6800 | 0.6800 |
| 1/√7 | irrational | 0.6666 | 0.6667 |

![Left: K1(x) over K at 4096 frequencies against the position x from 0 to 1. A flat floor at two thirds with thin spikes at the simple fractions: up to 1 at 0, 1/2 and 1, to 0.75 at 1/4 and 3/4, lower at 1/3, 1/8 and others. Right: a heat map of the product K1(x) K1(y) over K squared on 49 points; the four corners where both positions are 0 or 1/2 are 1.000, and the three steadiest cells, around (1/√7, 1/√7), are framed.](steadfast-egg-carton-tent-fractions.png)

- **The formula holds** within 0.00006 at the seven positions (a check of a derived
  formula).
- **The order of the positions is the order of the formula** at 1024 and at 4096
  frequencies, and `0` and `1/2` tie (predicted; **held**).
- **For the egg carton the three steadiest of the 49 points** are `(1/√7, 1/√7)`,
  `(1/√7, 0.3)` and `(0.3, 1/√7)` at 1024, 2048 and 4096 frequencies (predicted; **held**).
  The four corners of the coarse lattice carry 1.000, the steadiest point 0.444.

**Random product waves: the limits tie, and the set does not settle.**

![For five settings, the measured share of 400 seeds with the same set at 2000 and 4000 features, with a bar of two standard errors, beside the share from the Gaussian model with the covariance of the product waves and from the same model with independent points.](steadfast-egg-carton-tie-shares.png)

| the N most steadfast of n points | measured (400 seeds) | model | model with independent points |
|---|---|---|---|
| 3 of 16 | 0.110 | 0.111 | 0.094 |
| 3 of 25 | 0.035 | 0.072 | 0.058 |
| 5 of 25 | 0.028 | 0.027 | 0.016 |
| 5 of 49 | 0.007 | 0.010 | 0.005 |
| 10 of 49 | 0.000 | 0.001 | 0.000 |

- **The covariance formula holds:** largest gap to a simulation 0.0004, and the measured
  correlation of two far points in the same row or column is 0.401 against the 0.4 of the
  formula (a check of a derived formula).
- **The model with no free number is within 0.037 of the measured share** in all five
  settings (predicted: within 0.05; **held**). The largest gap is at 3 of 25. The second
  reader measured that setting again with 600 other seeds: 0.082, with a standard error of
  0.011, against the model's 0.071. So the 0.035 was a low draw.
- **The set does not settle:** every measured share is below 0.12 (predicted: below 0.5;
  **held**).
- **The shares are lower than with one input** (0.158 for 3 of 12 points there). On these
  grids the points are far apart, 0.3 to 0.6, so only the rows and columns tie them
  together, and the independent-points model is not far off. With one input and 50 points
  it was off by a factor of 20.

## 8. Five questions the two orders leave

### Do the points learned last also resist longest?

Gradient descent takes `learning rate × K r` off the error `r` at each step, so the error at a
point uses the point's whole **row** of the kernel. If the row is zero away from the point, the
point is on its own clock (**proved**):

```lean
theorem error_at_a_point_unlike_all_others_is_multiplied_by_one_minus_rate_times_steadfastness
    {Points : Type*} [Fintype Points] [DecidableEq Points]
    (kernel : Points → Points → ℝ)
    (learning_rate : ℝ)
    (start : Points → ℝ)
    (point : Points)
    (unlike_all_others : ∀ other, other ≠ point → kernel point other = 0)
    (steps : ℕ) :
    let factor := 1 - learning_rate * kernel point point
    GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps point
      = factor ^ steps * start point := by
```

Among such points the two orders agree: the steadier point is learned no sooner (**proved**):

```lean
theorem among_points_unlike_all_others_the_steadier_point_is_learned_no_sooner
    {Points : Type*} [Fintype Points] [DecidableEq Points]
    (kernel : Points → Points → ℝ)
    (learning_rate : ℝ)
    (start : Points → ℝ)
    (steadier other_point : Points)
    (steadier_is_unlike_all : ∀ other, other ≠ steadier → kernel steadier other = 0)
    (other_is_unlike_all : ∀ other, other ≠ other_point → kernel other_point other = 0)
    (is_steadier : kernel steadier steadier ≤ kernel other_point other_point)
    (rate_is_not_negative : 0 ≤ learning_rate)
    (step_is_small : learning_rate * kernel other_point other_point ≤ 1)
    (both_start_at_one : start steadier = 1 ∧ start other_point = 1)
    (steps : ℕ) :
    let left_at := GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps
    left_at other_point ≤ left_at steadier := by
```

In general they do not. Take two copies of one point and a lone point with a longer row,
`A = [[1, 0], [1, 0], [0, 1.2]]`, and errors of 1 everywhere. The copies have `K[i, i] = 1`
and the lone point 1.44. Each copy is pushed by both, so its error after one step is
`1 − 2η`, against `1 − 1.44η`: the steadier point is learned **faster** (**proved**):

```lean
theorem a_steadier_point_with_a_twin_is_learned_faster_than_a_lone_point
    (learning_rate : ℝ)
    (rate_is_positive : 0 < learning_rate)
    (step_is_small : learning_rate < 1 / 2) :
    let kernel := GET_KERNEL_ENTRY TWINS_AND_A_LONE_POINT
    let left_after_one_step :=
      GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate (fun _ => 1) 1
    GET_POINT_STEADFASTNESS TWINS_AND_A_LONE_POINT 0
        < GET_POINT_STEADFASTNESS TWINS_AND_A_LONE_POINT 2
      ∧ left_after_one_step 0 < left_after_one_step 2 := by
```

So a point is learned quickly when it has many alike points, and resists change when its own
row is short. Those are two different numbers.

### The order under training

A network `(1/√m) Σ a max(w x + b, 0)` trained on 12 noisy points until the loss fell a
hundredfold (or for 20 000 steps; at width 10 the median run got down only to a fiftieth), with `K[i, i]` the squared length of the gradient of the output at point `i`, before
and after (20 seeds; [predictions](PREDICTIONS-steadfast-opened.md) written before the run;
**measured**):

| width `m` | median rank correlation, before against after | share of seeds with the same 3 steadiest points |
|---|---|---|
| 10 | 0.77 | 0.20 |
| 100 | 0.97 | 0.70 |
| 1000 | 1.00 | 0.95 |

![Left, the rank correlation of K[i,i] before and after training and the share of seeds with the same three steadiest points, against the width of the network: both rise to near one. Right, the chance that the set of the three steadiest of twelve independent points stays, against how many times the model grows: it falls from 0.5 to 0.016.](steadfast-opened.png)

In a wide network the order is set at the start and training keeps it (T1, **held**). In a narrow
one it does not (T2, **held**). This is one network shape and one target.

### Pruning

Set the smallest tenth or half of the weights of a shortest fit on 200 random ReLU features to
zero. The output at a point moves by at most `√K[i, i]` times the length of the removed weights
(**proved**, Theorem 5 with those weights as the change; a check on 400 cases found the change at
most 0.64 of the ceiling). Does the ceiling also order the damage? Barely: the median rank
correlation across the 12 points between `√K[i, i]` and the size of the change was 0.13 and 0.12
(200 seeds, **measured**). The prediction of more than 0.3 **failed**. The ceiling is the worst
direction of the removed weights, and pruning by size does not pick that direction.

### A point's own label

With a ridge penalty the fit is `K (K + μ)⁻¹ y`, and the number on its diagonal says how far the
fit at point `i` moves per unit of the point's own label. The steadier the point, the lower its
ceiling (**proved**):

```lean
theorem influence_of_a_points_own_label_is_at_most_steadfastness_over_itself_plus_penalty
    {Outputs : Type*} [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
    (kernel : Outputs →ₗ[ℝ] Outputs)
    (kernel_is_symmetric : ∀ u v, inner ℝ (kernel u) v = inner ℝ u (kernel v))
    (kernel_is_never_negative : ∀ u, 0 ≤ inner ℝ u (kernel u))
    (own solved : Outputs)
    (own_has_length_one : ‖own‖ = 1)
    {penalty : ℝ}
    (penalty_is_positive : 0 < penalty)
    (solves : kernel solved + penalty • solved = own) :
    let steadfastness := inner ℝ own (kernel own)
    let influence     := inner ℝ own (kernel solved)
    influence ≤ steadfastness / (steadfastness + penalty) := by
```

So a wrong label at a point with a small `K[i, i]` can move the fit there by little. It is a
ceiling and not an order: a point with a large `K[i, i]` and many alike points can also have a
small influence. Without a penalty, past the point where the model can fit everything, every
influence is 1 and `K[i, i]` says nothing about it (**argued**).

### The limits, in Lean

Both limits of Section 4 are now theorems. The average square of a random ReLU feature is
`(x² + 1/3) / 2`, and by the strong law of large numbers that is where `K[i, i] / p` goes
(**proved**):

```lean
theorem average_squared_relu_feature_tends_to_input_squared_plus_a_third_over_two
    {Outcomes : Type*} [MeasurableSpace Outcomes] (chance : Measure Outcomes)
    (draw : ℕ → Outcomes → ℝ × ℝ)
    (draws_are_measurable : ∀ k, Measurable (draw k))
    (each_draw_has_the_law : ∀ k, MeasurePreserving (draw k) chance RELU_FEATURE_LAW)
    (draws_are_apart : Pairwise fun j k => IndepFun (draw j) (draw k) chance)
    (input : ℝ) :
    let relu_feature := fun feature : ℝ × ℝ => max (feature.1 * input + feature.2) 0
    let average_square := fun outcome (size : ℕ) =>
      (∑ k ∈ Finset.range size, relu_feature (draw k outcome) ^ 2) / size
    ∀ᵐ outcome ∂chance,
      Tendsto (average_square outcome) atTop (𝓝 ((input ^ 2 + 1 / 3) / 2)) := by
```

The average square of a wave with a uniform phase is one half at every point (**proved**; the
step to the limit of the average is the same law of large numbers and is not restated):

```lean
theorem average_square_of_a_wave_with_a_uniform_phase_is_one_half (argument : ℝ) :
    ∫ phase, Real.cos (argument + Real.pi * phase) ^ 2 ∂UNIFORM_FROM_MINUS_ONE_TO_ONE
      = 1 / 2 := by
```

### The chance that the set stays, for independent points

For `n` points whose leftovers are independent, and a model grown `g` times, each point has a
pair of standard bell-curve numbers with correlation `1/√g`. With `F(a, b)` the chance that a
pair is below `(a, b)` in both entries and `G(a, b)` that it is above in both, the chance that
the `N` smallest are the same set is

    C(n, N) × ∫∫ ∂²/∂a∂b [F(a, b)^N] × G(a, b)^(n − N) da db

(**argued**: one set of `N` is chosen, `(a, b)` are the largest first and second entries inside
it, and every other pair lies above both). It agrees with 200 000 simulated draws within 0.0011
for five settings of `N`, `n` and `g` (**measured**; V1, **held**). For 3 of 12 points it is
0.50 for a model grown 1.1 times, 0.13 for a doubling and 0.016 for sixteen times.

## Key takeaways

- **One ellipse:** the output changes a weight change of length 1 can reach. Patterns are
  ordered by its axes, points by its box.
- **For patterns, stubborn and steadfast are the same order,** by strength; on the
  eigen-patterns it is the spectrum.
- **For points the number is `K[i, i]`,** the strength of the point's own pattern.
- **The set of the most steadfast points settles** when the limits of `K[i, i] / p` separate
  it (ReLU), and never settles when all the limits are equal (random-phase waves).
- **The 19% is not an 80-20 rule.** It is the agreement between a Gaussian vector and a
  half-renewed copy of it, and it changes with `N` and `n`.
- **For the egg carton both orders multiply.** A point's `K[i, i]` is the product of its two
  coordinates' numbers, and the strengths are the products of the strengths, so the spread
  between the strongest and the weakest pattern multiplies too.
- **Sines tie every point of the egg carton, tents do not:** with tent waves the simple
  fractions are the least steadfast positions.

## What is not shown

- The Gaussian model of Section 5 is **argued**. Only the correlation `1/√2` is in Lean.
- For the egg carton, that the products of eigen-patterns are *all* the eigen-patterns is
  **recollected**, and the three limits of Section 7 (ReLU products, tent waves, the covariance
  of product waves) are **argued** and checked by simulation, not in Lean.
- Section 7 is for product features with every pair kept, or for random products. A set of
  pairs cut by total frequency (a quarter circle) is not a Kronecker product: Theorems 14 to
  17 still hold point by point, Theorem 13 does not apply.
- That the triangle waves of the notebook have heights that add to one is a hypothesis of
  Theorem 17, checked with numbers, not proved.
- Except for the measurement of Section 8 on a small network, everything is for features that do
  not move during training. A theorem on how `K[i, i]` moves needs a bound on the motion of the
  features through training, which the repository has only for the kernel regime.
- That the chance for independent points is the integral of Section 8 is **argued**; a proof needs
  order statistics of pairs, which are not set up here.
- When the two orders of points agree for a general kernel is not settled: Section 8 has a
  sufficient condition (a diagonal row) and a counterexample.
- The steadfastness of a point bounds how far it *can* be moved. How far a given new task
  *does* move it is the cross kernel of [Catastrophic forgetting](../pruning-and-forgetting/README.md).

## Run it yourself

```bash
cd book && lake build «connection-to-generalisation-and-robustness».«stubborn-and-steadfast».Steadfastness
jupyter nbconvert --to notebook --execute --inplace book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_points.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_points_egg_carton.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_opened.ipynb
```

## Our contributions

The orders are the eigenvalues and the diagonal of a kernel, which are known; the page adds a measurement about random features and proofs in Lean.

- **New measurement.** With random waves, the share of seeds in which the 3 most steadfast of 12
  points are the same set at 2 000 and 4 000 features was 0.158, against 0.153 from a Gaussian
  model with no free number (400 seeds). **measured**.
- **New proof in Lean.** A steadier point with a twin is learned faster than a lone point; the influence of a point's own label on a ridge fit is at most `K[i, i] / (K[i, i] + penalty)`; the proofs checked by Lean (`a_steadier_point_with_a_twin_is_learned_faster_than_a_lone_point`, `influence_of_a_points_own_label_is_at_most_steadfastness_over_itself_plus_penalty`) were written for this book. **proved**.
- **Negative result.** The prediction that `√K[i, i]` orders the damage of magnitude pruning across points (rank correlation above 0.3) failed: 0.13 and 0.12 (200 seeds). **failed**.
- **New proof in Lean.** Facts about the eigenvalues and the diagonal of the kernel of a model
  linear in its weights; the proofs checked by Lean
  (`more_stubborn_pattern_is_moved_less_by_every_weight_change_budget`,
  `set_of_most_steadfast_points_settles_when_the_limits_separate_it`) were written for this book.
  **proved**.
- **Known.** The spectrum of the kernel (Gram) matrix and its diagonal `K[i, i]`, which bound how
  far a weight change of length 1 can move a pattern or the output at a point.
- **Known.** The eigenvalues and eigenvectors of a Kronecker product, which give both orders for
  product features.
