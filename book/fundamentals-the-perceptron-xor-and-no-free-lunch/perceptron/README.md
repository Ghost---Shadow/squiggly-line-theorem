# The perceptron, XOR and no free lunch: nearness to a boundary

**Proofs:** [`Perceptron.lean`](../the-perceptron/Perceptron.lean), [`NetworkSlope.lean`](../the-perceptron/NetworkSlope.lean), [`CrossEntropy.lean`](CrossEntropy.lean), [`XorWithReLUs.lean`](XorWithReLUs.lean), [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`FreeLunchAndBoundary.lean`](FreeLunchAndBoundary.lean).
**Experiments:** [`perceptron.ipynb`](perceptron.ipynb), with the [predictions](PREDICTIONS-perceptron.md) written before the first run and a [follow-up](PREDICTIONS-perceptron-followup.md) before the second, and the [predictions for the ReLU theorems](PREDICTIONS-perceptron-proved-theorems.md).
**In the repository:** the shorter chapter [The perceptron, XOR and no free lunch](../the-perceptron/README.md), with its own notebook.

> **Why it matters.** The mistake bound of the oldest learning rule, the puzzle of XOR and the lack of a
> best learner are one story about nearness to a boundary.
>
> **Where it fits.** The full page behind [The perceptron, XOR and no free
> lunch](../the-perceptron/README.md), a tool of the map.
> [Classification](../../fundamentals-classification/classification/README.md) comes after it.

> A perceptron that learns a set of examples makes at most
> `(radius / margin)²` mistakes. No flat boundary splits XOR, but one
> added feature does, and so do two ReLU units, never one. And with no assumption about the labels, a guess at
> an unseen input is right exactly half the time. Each of these says what
> to check before you train for longer.

**How to read this page.** Section 1 says what the three results are about, Section 2 fixes the words and Section 3 is an example you can do by hand. Sections 4 to 6 are the perceptron and the margin, Sections 7 to 12 XOR and what one layer changes, Section 13 the loss of a classifier, and Sections 14 and 15 no free lunch. Section 16 says what to do with all of it. Read a theorem's plain words first, and its Lean statement only if you want the exact hypotheses.

**Prerequisites.** Dot products and the Pythagorean rule. The chapters [Nearness](../../the-squiggly-line-theorem/nearness/README.md), [Folds](../../connection-to-the-wind-tunnel/folds/README.md) and [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) give the words *nearest distance*, *fold* and *lift*.

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (the notebook, with the number of seeds or draws), **argued** (a reason in words), **recollected** (from the literature, not checked here) or **open**. The notes behind this page date from 12 Nov 2026.

## 1. The idea

The theorem of this book is about the distance from the data to a line. A classifier has a line too: its **boundary**, where the score is zero. Points on one side are "yes" and points on the other are "no". The distance from the data to the boundary is called the **margin**.

Three old results belong here. The **perceptron**, the oldest learning rule, adds each example it gets wrong to its weights, with the sign of its label (**recollected**: Rosenblatt 1958). **XOR** is the puzzle that no flat boundary splits four points (**recollected**: Minsky and Papert 1969). **No free lunch** says that with no assumption about the labels, no learner beats a coin on unseen inputs (**recollected**: Wolpert 1996).

## 2. Setting and words

- An **example** is a list of numbers (its **features**) and a **label**, plus one or minus one. The **signed example** is label times features.
- A **flat score** is `dot(weights, features)`, perhaps plus a constant called the **bias**. The classifier answers by the sign. A bias can be had without a new rule by adding a feature that is always 1.
- The **margin** of a direction of length at most one is the smallest score of any signed example. It is positive when the direction gets everything right.
- The **radius** is the largest length of an example.
- The **perceptron** starts at zero. When `dot(weights, signed_example) <= 0` it has made a **mistake**, and it adds the signed example to the weights. Python:

```python
for signed_example in signed_examples:
    if weights @ signed_example <= 0:
        weights = weights + signed_example
```

## 3. An example you can do by hand

Two examples: `a = (3, 1)` with label "yes", and `(1, −2)` with label "no". The signed examples are `a = (3, 1)` and `b = (−1, 2)`.

| step | weights before | score on the example | mistake? | weights after |
|---|---|---|---|---|
| `a` | `(0, 0)` | 0 | yes | `(3, 1)` |
| `b` | `(3, 1)` | `−3 + 2 = −1` | yes | `(2, 3)` |
| `a` | `(2, 3)` | `6 + 3 = 9` | no | `(2, 3)` |
| `b` | `(2, 3)` | `−2 + 6 = 4` | no | `(2, 3)` |

Two mistakes, then nothing. Now check the bound. Take the direction `(0.6, 0.8)`, of length one. It scores `a` at 2.6 and `b` at 1.0, so the margin is 1. The squared radius is the larger of `9 + 1 = 10` and `1 + 4 = 5`. The bound is `10 / 1² = 10` mistakes, and there were 2.

The two facts behind the bound can be seen too. Along the true direction the weights moved `0.6 × 2 + 0.8 × 3 = 3.6`, at least `2 mistakes × margin 1`. Their squared size is `4 + 9 = 13`, at most `2 mistakes × 10`.

**XOR.** The corners `(0, 0)` and `(1, 1)` are "no", and `(0, 1)` and `(1, 0)` are "yes". A flat score with weights 1, 1 and bias −1 gives −1, 1, 0, 0: wrong. For any weights the first two scores add up to the same number as the last two, so one sum cannot be negative while the other is positive. The fold `|first − second| − 1/2` gives −1/2, −1/2, 1/2, 1/2: right.

![A schematic in three panels, drawn from the numbers of the example, not a measurement. Left: the weights (3, 1) after the first mistake, with their boundary, the two signed examples a and b and the true direction (0.6, 0.8). Middle: the weights (2, 3) after the second mistake; both a and b are now on the positive side. Right: the four XOR corners plotted against the fold |first - second|, split by a horizontal line at one half.](diagram-two-mistakes-and-one-fold.png)

*The by-hand examples, drawn by the section "Diagrams" of the notebook.*

## 4. Theorem 1: the perceptron's mistake bound

*In plain words:* if some boundary keeps every example at least `margin` on its correct side, the perceptron makes at most `(radius / margin)²` mistakes, however many examples you show it.

**Rests on 3 theorems of the repository:** `each_mistake_moves_weights_along_the_true_direction`, `each_mistake_adds_at_most_radius_squared`, `one_more_mistake_adds_that_example`. **Proved.**

```lean
theorem perceptron_mistake_bound
    {mistakes : ℕ → Space}
    {true_direction : Space}
    {margin radius : ℝ}
    {mistake_count : ℕ}
    (true_direction_is_short : ‖true_direction‖ ≤ 1)  -- so that `margin` is a distance, not a rescaled one
    (margin_pos : 0 < margin)
    (every_example_clears_the_margin :
      ∀ index < mistake_count,
        margin ≤ inner ℝ true_direction (mistakes index))
    (every_example_was_a_mistake :
      ∀ index < mistake_count,
        inner ℝ (GET_PERCEPTRON_WEIGHTS mistakes index) (mistakes index) ≤ 0)
    (every_example_is_within_radius :
      ∀ index < mistake_count, ‖mistakes index‖ ≤ radius) :
    let mistake_limit := (radius / margin) ^ 2  -- squared: progress grows like the count, size only like its square root
    (mistake_count : ℝ) ≤ mistake_limit := by
```

*Read aloud:* if the perceptron has made `mistake_count` mistakes, and a direction of length at most one gives each of them at least `margin`, then `mistake_count` is at most `(radius / margin)²`.

`mistakes index` is the signed example of mistake number `index`. The third and fourth hypotheses say that every one of them clears the margin and was a mistake when it came. The theorem counts mistakes. It says nothing about passes over the data or about new examples.

*Why it is true.* Each mistake moves the weights at least `margin` along the true direction, so after `k` mistakes they are at least `k × margin` long. Each mistake also adds at most `radius²` to their squared size, because the cross term `2 × dot(weights, example)` is not positive on a mistake. So their length is at most `√k × radius`. The first grows like `k` and the second like `√k`, so they meet, at `k = (radius / margin)²`. The result is Novikoff's (**recollected**: 1962).

![Perceptron mistakes against (radius / margin) squared on log axes. The 300 separable sets (blue dots) all lie below the green bound line. The control, the same sets in 100 cases with 15 per cent of the labels flipped (grey crosses), lies at about 2000 to 4000 mistakes, above the line.](mistakes-and-the-bound.png)

*Measured, 300 sets in dimensions 2, 5 and 20: the largest ratio of mistakes to bound is 0.72, the median 0.11, and the two facts of the proof held after each of the 5118 mistakes. The control: with 15 per cent of labels flipped (150 passes), all 100 sets went over the clean bound.*

> **Key takeaway.** The perceptron's work has a ceiling set by two distances, radius and margin. The number of weights is not in it.

## 5. Theorem 2: the margin is a distance to the boundary

*In plain words:* a point that scores `s` against a direction of length at most one is at least `|s|` away from the boundary. So the margin is a nearest distance, measured to a boundary.

**Rests on 1 theorem of the repository:** `score_is_at_most_distance_to_a_boundary_point`. **Proved.**

```lean
theorem margin_is_a_distance_to_the_boundary
    {direction : Space}
    (direction_is_short : ‖direction‖ ≤ 1)
    (point : Space) :
    let score := inner ℝ direction point
    let distance_to_boundary :=
      Metric.infDist point (GET_FLAT_BOUNDARY direction)  -- to the nearest point of the boundary
    |score| ≤ distance_to_boundary :=
```

*Read aloud:* the size of the score is at most the distance from the point to the nearest point of the flat boundary.

*Why it is true.* Every boundary point scores zero, so the score of a point is the score of the step from the boundary point to it. A dot product is at most the two lengths multiplied.

![Distance to the boundary against the size of the score for 200 random points. The dots lie on or just above the diagonal line distance = |score|; near zero they sit a little higher because the boundary is only sampled.](score-and-distance-to-the-boundary.png)

*Measured, 200 points, each against 2000 sampled boundary points: the smallest distance minus score is `5e-6`, and the exact distance equals `|score|` to `2e-16` (the foot of the perpendicular is computed from the score, so this one is true by construction and is not evidence). The control, a direction of length 2, broke the inequality for 189 of the 200 points.*

> **Key takeaway.** "Every example scores at least `margin`" means "no example is nearer than `margin` to the boundary".

**Exactly the score** (**proved**). For a direction of length one the distance to the flat boundary
is not only at least `|score|` but equal to it.

```lean
theorem distance_to_a_flat_boundary_is_the_size_of_the_score
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (direction : Space)
    (direction_has_length_one : ‖direction‖ = 1)
    (point : Space) :
    let score := inner ℝ direction point
    let distance_to_boundary :=
      Metric.infDist point (GET_FLAT_BOUNDARY direction)
    distance_to_boundary = |score| := by
```

*Why it is true.* Step back from the point along the direction by the score: that lands on the
boundary, `|score|` away.

In the figure above this is why no dot lies below the diagonal and why the dots sit on it
where the boundary is sampled finely enough.

> **Key takeaway.** For a unit direction, the size of the score is the distance, not only a floor for it.

**Scaling the examples** (**proved**). Multiply every example by one positive number. A perceptron
started at zero makes a mistake at exactly the same examples, and its weights are the old ones times
that number.

```lean
theorem scaling_every_example_leaves_the_perceptron_mistakes_alone
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (examples : ℕ → Space)
    (labels : ℕ → ℝ)
    {scale : ℝ}
    (scale_pos : 0 < scale)
    (count : ℕ) :
    let weights := RUN_THE_PERCEPTRON examples labels count
    let scaled_weights :=
      RUN_THE_PERCEPTRON (fun i => scale • examples i) labels count
    let mistake :=
      labels count * inner ℝ weights (examples count) ≤ 0
    let mistake_after_scaling :=
      labels count * inner ℝ scaled_weights (scale • examples count) ≤ 0
    scaled_weights = scale • weights ∧ (mistake_after_scaling ↔ mistake) := by
```

*Why it is true.* By induction the weights scale, so every score is multiplied by the square of the
number and keeps its sign.

In the figure under Theorem 1 such a rescaling moves no dot: the radius and the margin are
multiplied by the same number, so `(radius / margin)²` stays, and this theorem says the count of
mistakes stays too.

> **Key takeaway.** The perceptron does not care in which units all the features are written together. A shift of the features is another matter (Section 16).

## 6. Theorem 3: for a curved boundary, score over slope

*In plain words:* if the score cannot change faster than `slope_limit` per unit of input, then to flip a positive score you must move the input at least `score / slope_limit`.

**Rests on no other theorem of the repository**, only on Mathlib. **Proved.**

```lean
theorem flipping_a_classifier_needs_a_move_of_score_over_slope
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {model : Inputs → ℝ}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {input other_input : Inputs}
    (score_has_flipped : model other_input ≤ 0) :
    let score         := model input
    let allowed_score : ℝ := slope_limit * dist input other_input  -- the score cannot change faster than the slope
    score ≤ allowed_score := by
```

*Read aloud:* the score at the first input is at most the slope limit times the distance to any input whose score is not positive.

*Why it is true.* The score has to fall from where it is to zero or below, and it falls no faster than the slope limit (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)). This is the margin for a network: a small score with a large slope limit can be flipped by a small move, which is how adversarial examples are spoken of (**argued**).

![A bar for each of 19 models showing the largest ratio of score to slope limit times move over 100 000 random flips. The fold reaches 1; the 18 random ReLU nets stay between 0.1 and 0.4. None passes the line at 1.](flips-and-the-slope-limit.png)

*Measured, the fold score (slope limit `√2`) and 18 random ReLU nets that had a flip: the largest share of the limit was 0.999, on the fold. The nets stay far below, because the product of spectral norms is a loose slope limit. The control, a claimed slope limit of 1 for the fold, was broken by 1128 of 8328 flips.*

> **Key takeaway.** A margin in score becomes a margin in input only after you divide by the slope.

## 7. Theorem 4: no flat boundary splits XOR

*In plain words:* for XOR the margin is not small. It does not exist.

**Rests on no other theorem of the repository**, only on Mathlib. **Proved.**

```lean
theorem no_flat_boundary_splits_xor
    (first_weight second_weight bias : ℝ) :
    let flat_score : ScoreFunction := fun first second =>
      first_weight * first + second_weight * second + bias  -- zero along a straight line
    ¬SEPARATES_XOR flat_score := by
```

*Read aloud:* for any weights and any bias, a flat score is not negative on `(0, 0)` and `(1, 1)` and positive on `(0, 1)` and `(1, 0)` all at once.

*Why it is true.* The two sums of Section 3 are equal.

![Share of 200 000 random flat scores that get 0, 1, 2, 3 or 4 XOR corners right. On the two inputs as given (grey) the bar at 4 is empty. On the fold (purple) about one score in eight gets all 4.](corners-right-by-random-flat-scores.png)

*Measured, 200 000 random scores, one seed: the best flat score on the two inputs got 3 corners (12.6 per cent of them did). The control, a flat score on the fold, got all 4 in 12.5 per cent. A sample is not the proof; the theorem is.*

> **Key takeaway.** When no flat boundary fits, no amount of training on a flat layer will help.

## 8. Theorem 5: two classes with a softmax are still flat

*In plain words:* giving each class its own flat score and picking the larger one changes nothing.

**Rests on no other theorem of the repository**, only on Mathlib. **Proved.**

```lean
theorem two_flat_scores_do_not_split_xor
    (first_weight_0 second_weight_0 bias_0 : ℝ)
    (first_weight_1 second_weight_1 bias_1 : ℝ) :
    let score_difference : ScoreFunction := fun first second =>
      let score_of_class_1 :=
        first_weight_1 * first + second_weight_1 * second + bias_1
      let score_of_class_0 :=
        first_weight_0 * first + second_weight_0 * second + bias_0
      score_of_class_1 - score_of_class_0  -- softmax picks class 1 exactly when this is positive
    ¬SEPARATES_XOR score_difference := by
```

*Read aloud:* the difference of two flat scores does not split XOR.

*Why it is true.* The answer changes where the two scores are equal, and the difference of two flat scores is a flat score. So Theorem 4 applies.

![Share of 200 000 random pairs of flat scores that get 0 to 4 XOR corners right. On the two inputs the bar at 4 is empty; with the product as a third feature a small bar appears at 4.](corners-right-by-two-flat-scores.png)

*Measured, 200 000 pairs: none got all 4 (best 3). The control, the same with the product as a third feature, got 4 in 0.4 per cent of pairs.*

> **Key takeaway.** A softmax is not a hidden layer.

## 9. Theorems 6 and 7: one lift or one fold is enough

*In plain words:* add the product `first × second` as a third feature, or replace the inputs by `|first − second|`, and a flat score solves XOR.

**Rests on no other theorem of the repository**, only on Mathlib. **Proved.**

```lean
theorem one_lifted_feature_splits_xor :
    let lifted_score : ScoreFunction := fun first second =>
      let product := first * second          -- the lifted feature: 1 only at (1, 1)
      first + second - 2 * product - 1 / 2   -- 0, 1, 1, 0 at the four corners, then 1/2 taken off
    SEPARATES_XOR lifted_score := by
```

```lean
theorem one_fold_splits_xor :
    let folded_score : ScoreFunction := fun first second =>
      |first - second| - 1 / 2  -- the fold `|·|` is 0 on equal inputs and 1 on different ones
    SEPARATES_XOR folded_score := by
```

*Read aloud:* each of the two scores is negative on equal corners and positive on different ones.

*Why it is true.* Put in the four corners. The lift is the trick of the page [The kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md). The fold is what a ReLU layer can do, as in [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean): `|first − second|` is `relu(first − second) + relu(second − first)`, two ReLU units. Section 10 proves that two are enough and one is not.

The theorems say that a solution exists. That the perceptron finds it is a separate question, answered by Theorem 1, and measured here.

![Mistakes in each pass of the perceptron over the four XOR corners. On the two inputs as given (grey) it makes 4 mistakes in every pass after the first. With the product (purple) it has a clean pass by the tenth.](lift-learnt-by-the-perceptron.png)

*Measured: with the product the perceptron made 25 mistakes and then none, within the bound of 100 (margin 0.2). The control, the inputs as given, made 3999 mistakes in 1000 passes and never had a clean pass.*

![The same graph for the fold: the purple curve reaches zero mistakes at the fourth pass while the grey one stays at four.](fold-learnt-by-the-perceptron.png)

*Measured: with the fold, 5 mistakes, within the bound of 10 (margin 0.447).*

> **Key takeaway.** The right feature turns a problem with no margin into one with a margin, and then Theorem 1 applies.

## 10. Theorems 8 and 9: two ReLU units split XOR, one does not

*In plain words:* a hidden layer of two ReLU units, added up and shifted, solves XOR. A hidden layer of one ReLU unit cannot, whatever its numbers. So the smallest network of this kind that solves XOR has two hidden units.

**Rests on no other theorem of the repository**, only on Mathlib and the definition of splitting XOR. **Proved.**

```lean
theorem two_relus_split_xor :
    let score : ScoreFunction :=
      fun first second => max (first - second) 0 + max (second - first) 0 - 1 / 2
    SEPARATES_XOR score := by
```

*Read aloud:* `relu(first − second) + relu(second − first) − 1/2` is negative on the equal corners and positive on the mixed ones.

```lean
theorem one_relu_does_not_split_xor
    (first_weight second_weight bias outer_weight shift : ℝ) :
    let score : ScoreFunction := fun first second =>
      outer_weight * max (first_weight * first + second_weight * second + bias) 0
        + shift
    ¬ SEPARATES_XOR score := by
```

*Read aloud:* for any two weights, bias, output weight and shift, the score `output_weight × relu(number inside) + shift` does not split XOR.

*Why it is true.* For two units, put in the four corners: the sum of the two units is `|first − second|`, so the scores are −1/2, −1/2, 1/2, 1/2. For one unit, look at the **number inside** the ReLU. It is flat in the inputs, so its sum over the two equal corners equals its sum over the two mixed corners. Now suppose the output weight is positive. The score is negative on both equal corners and positive on both mixed ones, so the ReLU is larger at each mixed corner than at each equal corner. So it is switched on at the mixed corners, where it equals the number inside, and it is at least the number inside at the equal corners. Then the sum inside over the mixed corners is the larger one. That contradicts the equal sums. A negative output weight is the same argument with the corners swapped, and a zero one gives the same score everywhere.

![A schematic of the four XOR corners twice, drawn with chosen numbers, not a measurement. Left, one unit with number inside first + second - 1/2: inside is -0.5, +0.5, +0.5 and +1.5, and the equal corners and the mixed corners both sum to 1. Right, the two units ReLU(first - second) and ReLU(second - first), whose sum minus 1/2 is -0.5 on the grey corners and +0.5 on the purple ones.](diagram-one-relu-cannot-two-can.png)

*The step of the proof, drawn by the notebook: the two dashed diagonals have the same sum inside.*

![Share of 1 000 000 random choices that get 0 to 4 XOR corners right. One ReLU unit never gets 4. With a skip connection added, 647 choices do.](one-relu-never-gets-four.png)

*Measured, one seed: the two-unit scores are exactly −0.5, −0.5, 0.5, 0.5, and with one unit removed only 3 corners are right (both are arithmetic at four points, true by construction and not evidence). Of 1 000 000 random one-unit networks 52 941 got 3 corners and none got 4. The control, the same unit with the inputs also wired straight to the output, got all 4 in 647.*

**What the theorem does not cover.** The network of the theorem has no wire from the inputs straight to the output (a **skip connection**). With one, a single unit is enough: `first + second − 2 × relu(first + second − 1) − 1/2` splits XOR (**argued**, put in the four corners). Nor does the theorem say that training finds the two units (Section 16, item 4).

> **Key takeaway.** Without skip connections, XOR needs two hidden ReLU units, and two are enough.

## 11. Theorem 10: a table lookup fits anything

*In plain words:* give every input a feature of its own, and any labels at all are a flat function.

**Rests on no other theorem of the repository**, only on Mathlib. **Proved.**

```lean
theorem table_lookup_fits_anything
    {Inputs : Type*}
    [Fintype Inputs]
    [DecidableEq Inputs]
    (labels : Inputs → ℝ)
    (input : Inputs) :
    let one_hot_features : Inputs → ℝ := Pi.single input (1 : ℝ)  -- 1 at `input`, 0 at every other input
    let flat_output := ∑ i, labels i * one_hot_features i         -- weight `labels i` on feature `i`
    flat_output = labels input := by
```

*Read aloud:* with one feature per input and the labels as weights, the flat output at each input is its label.

*Why it is true.* Only one feature is on, so the sum has one term.

This is one of two ways sometimes offered to do XOR with no hidden layer: four inputs, one for each corner. It works, but the four new inputs are not flat functions of the old two. Making them is the lift, and it is the work a hidden layer would have done (**argued**). So any problem with finitely many inputs is flat in some lift, and choosing the lift is where the work is.

![Largest vertical error of the best least-squares fit against the number of inputs that have a feature of their own, out of 16. The error stays above 0.5 until all 16 have one, then falls to zero.](table-lookup-error.png)

*Measured, 16 inputs, random labels, 100 draws: with all 16 features the largest error was 0. The control, 15 features, left a median error of 0.69. That 16 fit exactly and 15 cannot is true by construction and is not evidence; only the size 0.69 is a measurement.*

> **Key takeaway.** A table fits only what is in it, and it says nothing about inputs that are not.

## 12. Theorem 11: one score per class names the nearest anchor

*In plain words:* the other way offered is one output per corner. A flat layer with one score per class can name which anchor point is nearest.

**Rests on 1 theorem of the repository:** `anchor_score_is_size_minus_squared_distance`. **Proved.**

```lean
theorem flat_layer_names_the_nearest_anchor
    (anchor other_anchor input : Space) :
    let anchor_scores_at_least_as_high :=
      GET_ANCHOR_SCORE other_anchor input ≤ GET_ANCHOR_SCORE anchor input
    let anchor_is_at_least_as_near :=
      ‖input - anchor‖ ≤ ‖input - other_anchor‖
    anchor_scores_at_least_as_high ↔ anchor_is_at_least_as_near := by
```

*Read aloud:* the score of one anchor is at least that of another exactly when the input is at least as near to it.

*Why it is true.* The score `2 × dot(anchor, input) − |anchor|²` is `|input|² − |input − anchor|²`, and the first term is the same for every anchor. So a flat layer can tell any distinct points apart (`anchor_scores_highest_at_itself`, **proved**). But this names the corner. It does not compute XOR of it: reading "corner 1 or corner 2" off the four outputs is a second step, and that step is the hidden layer (**argued**).

![Share of random inputs for which the highest score is the nearest of 10 anchors, in dimensions 2, 5 and 20. With the size term it is 1 in all three; without it, between 0.32 and 0.52.](flat-layer-names-the-nearest-anchor.png)

*Measured, 10 000 inputs and 10 anchors in each dimension: agreement was total, and each anchor scored highest at itself (an identity, so true by construction and not evidence). The control, the score without `− |anchor|²`, agreed for only 32, 52 and 45 per cent.*

> **Key takeaway.** A linear classifier with many classes is a nearest-anchor rule.

## 13. Theorem 12: the loss of a sure label is never zero

*In plain words:* with a label that says "this class, for certain", no finite scores bring the cross-entropy to zero.

**Rests on 3 theorems of the repository:** `sum_of_exponentials_is_greater_than_zero`, `softmax_share_is_greater_than_zero`, `cross_entropy_equals_minus_weighted_log_of_shares`. **Proved**, for two classes or more.

```lean
theorem cross_entropy_of_a_sure_label_is_greater_than_zero [Nontrivial Classes] [DecidableEq Classes]
    (scores : Classes → ℝ)
    (chosen_class : Classes) :
    let sure_label : Classes → ℝ := Pi.single chosen_class 1
    let loss := GET_CROSS_ENTROPY sure_label scores
    0 < loss := by
```

*Read aloud:* against a sure label the cross-entropy is positive for any scores.

*Why it is true.* The loss is minus the logarithm of the share of the right class, and with two or more classes that share is below one.

So a training loss that ends small and not zero is not rounding error. It stops falling when you stop training.

![Cross-entropy of a sure label against gradient steps, both on log scales: a straight falling line from about 0.7 to below 0.00001, never reaching zero.](loss-of-a-sure-label.png)

*Measured, gradient descent on 4 scores for 100 000 steps: the loss fell at every recorded step, from 0.74 to `7.5e-6`. The control, one class only, has loss exactly 0 (true by construction, not evidence).*

> **Key takeaway.** Do not wait for the loss to reach zero. It will not.

**But as near to zero as wished** (**proved**): for any `ε > 0` some finite scores give a sure label
a cross-entropy below `ε`.

```lean
theorem a_sure_label_has_cross_entropy_below_any_tolerance
    {Classes : Type*} [Fintype Classes] [DecidableEq Classes] [Nonempty Classes]
    (sure_class : Classes)
    {tolerance : ℝ}
    (tolerance_pos : 0 < tolerance) :
    ∃ scores : Classes → ℝ,
      let sure_label : Classes → ℝ := Pi.single sure_class 1
      GET_CROSS_ENTROPY sure_label scores < tolerance := by
```

*Why it is true.* A score of `m` for the sure class and zero for the other `K − 1` costs
`log(1 + (K − 1) e^(−m))`, at most `(K − 1) e^(−m)`.

The straight falling line of the figure above is this: on log scales it keeps going down and has
no floor.

> **Key takeaway.** Zero is the limit of the loss of a sure label, never a value of it.

## 14. Theorem 13: no free lunch

*In plain words:* fix an input the model has not seen and any guess at its label. Over all the ways of labelling the inputs, the guess is right exactly half the time.

**Rests on 2 theorems of the repository:** `flip_gives_the_opposite_label`, `flipping_twice_gives_the_labelling_back`. **Proved**, for yes-or-no labels and finitely many inputs.

```lean
theorem no_free_lunch
    (input : Inputs)
    (guess : Bool) :
    let labellings_that_agree :=
      Finset.univ.filter fun labels : Labelling Inputs => labels input = guess
    let labellings_that_disagree :=
      Finset.univ.filter fun labels : Labelling Inputs => labels input ≠ guess
    labellings_that_agree.card = labellings_that_disagree.card := by  -- `.card` counts: Python `len`
```

*Read aloud:* as many labellings agree with the guess at that input as disagree.

*Why it is true.* Changing the label at that one input pairs each labelling that agrees with one that disagrees.

**A learner that sees the training labels** (**proved**). The guess above is fixed before the labelling is chosen. A real learner looks at the other labels first. Let the learner be any rule that does not look at the label at the unseen input:

```lean
theorem no_free_lunch_for_a_learner_that_sees_the_other_labels
    {Inputs : Type*} [Fintype Inputs] [DecidableEq Inputs]
    (input : Inputs)
    (learner : (Inputs → Bool) → Bool)
    (does_not_see_the_label : ∀ labels other,
      learner (Function.update labels input other) = learner labels) :
    let right := Finset.univ.filter fun labels => learner labels = labels input
    let wrong := Finset.univ.filter fun labels => learner labels ≠ labels input
    right.card = wrong.card := by
```

*Read aloud:* over all labellings, such a learner is right at that input exactly as often as it is wrong.

*Why it is true.* Flipping the one label it does not see leaves its answer the same and turns right into wrong. The measurement below shows it.

![Accuracy on the one unseen input of three learners, nearest neighbour, majority vote and perceptron. Over all 256 labellings each scores exactly 0.5, the coin line. Over only the 104 labellings a flat boundary can make they score between 0.62 and 0.69.](accuracy-on-an-unseen-input.png)

*Measured, 8 inputs, train on 7: every fixed guess agreed with exactly 128 of 256 labellings, and each of the three learners scored exactly 0.5 on the unseen input. Over the 104 flat labellings they scored 0.69, 0.62 and 0.69. The 128 and the 0.5 follow from the pairing below, so they are true by construction and not evidence.*

**A prediction that failed.** The first control said that over the flat labellings some fixed guess would agree with more than half. It **failed**: the largest share was exactly 0.5, because swapping yes and no in a flat labelling gives a flat one. The follow-up control, only the 37 labellings with at most two "yes", gave 29 of 37 for the guess "no", as predicted (an exact count, so it could not have come out otherwise and is not evidence). So the learners gain over the flat labellings by looking at the other labels, not by a lucky fixed guess.

> **Key takeaway.** A learner can beat a coin on unseen inputs only if something is assumed about the labels.

## 15. Theorem 14: with no pattern, flat is best

*In plain words:* if an unseen label is `+1` or `−1` with equal chance, the best prediction is zero, and every move away from it only adds cost.

**Rests on no other theorem of the repository**, only on Mathlib. **Proved**, for squared error.

```lean
theorem flat_is_best_on_an_unseen_label
    (prediction : ℝ) :
    let error_if_label_is_plus_1  := (prediction - 1) ^ 2
    let error_if_label_is_minus_1 := (prediction + 1) ^ 2  -- prediction - (-1)
    let mean_squared_error :=
      (error_if_label_is_plus_1 + error_if_label_is_minus_1) / 2  -- each label has chance 1/2
    let cost_of_prediction := prediction ^ 2 + 1  -- smallest at prediction = 0, where it is 1
    mean_squared_error = cost_of_prediction := by
```

*Read aloud:* the mean squared error of a prediction is its square plus one.

*Why it is true.* Average `(prediction − 1)²` and `(prediction + 1)²`; the cross terms cancel.

![Mean squared error against the prediction. With fair labels the curve lies on prediction squared plus one and is lowest at zero. With 8 labels in 10 equal to +1 the lowest point moves to 0.6.](cost-of-a-bend-at-an-unseen-input.png)

*Measured, 200 000 drawn labels: the largest gap to `prediction² + 1` was 0.017 and the best prediction 0. The control, 8 labels in 10 equal to `+1`, had its best prediction at 0.6. Both follow from algebra, so they test only the sampling and are not evidence for the theorem.*

> **Key takeaway.** A squigglier line is not better in general. It helps only when the labels have a pattern that it follows.

## 16. What to do with it

1. **Before training longer, check that a boundary of the right kind exists.** Fit a linear probe to your features. If no flat boundary gets XOR-like cases right, more steps will not help: add a feature or a hidden layer (**proved** for XOR, Theorems 4 and 5). A ReLU layer needs at least two units for XOR, and two can do it (**proved**, Theorems 8 and 9, Section 10).
2. **Centre your features.** A feature far from zero makes the radius large and, with a bias feature, the margin small. Shifting both features by 10 raised the median mistakes from 6 to 60 362 (**measured**, 30 draws). Multiplying every feature, the constant too, by the same number changed no mistake count (**measured**, though in exact arithmetic it is true by construction).

![Median perceptron mistakes against the shift added to both features, log scale: 6 at no shift, about 30 at 1, 600 at 3 and 60 000 at 10.](shifted-features-are-slow.png)

3. **Look at the margin, not the parameter count.** Median mistakes rose from 2 to 113 as the margin fell from 0.5 to 0.02 (**measured**, dimension 5, 30 draws). From 10 to 1000 weights they stayed within a factor of 2 (27.5, 42, 24; dimension 2 gave 6). The theorem gives only a ceiling: a small margin does not force many mistakes, it allows them.

![Two panels. Left: median mistakes against margin on log axes, falling from 113 to 2, below the bound line. Right: median mistakes against the number of weights from 2 to 1000: 6, 27.5, 42 and 24.](margin-and-number-of-weights.png)

4. **Do not build the smallest network that could work.** Two hidden ReLU units can represent XOR (**proved**, Section 10), but full-batch gradient descent solved it from only 31 per cent of 500 starts. Eight units solved 97 per cent, sixteen 99 and one none (one unit cannot: **proved**; the shares are **measured**, one seed, squared error, step 0.1, 3000 steps).

![Share of 500 random starts that solve XOR against the number of hidden ReLU units: 0 per cent for 1, 31 for 2, 57 for 3, 72 for 4, 97 for 8, 99 for 16.](width-needed-to-train-xor.png)

5. **Use the mistake count as a test.** If you know the radius and a margin that some direction has, the perceptron cannot make more than `(radius / margin)²` mistakes (**proved**). If it does, no direction has that margin: look for wrong labels or missing features.
6. **Do not wait for a cross-entropy of zero** (**proved**, Theorem 12). Stop on held-out accuracy or loss.
7. **Say what you assume about new inputs, and check it.** The usual assumption is that nearby inputs have nearby labels. A nearest-neighbour rule on 200 points scored 0.97 on new points when the labels followed a smooth curve, and 0.50 when they were coin tosses (**measured**, 20 draws). If nearest neighbour is at chance on held-out points in your features, change the features before the model.

![Accuracy of a nearest-neighbour rule on new points: 0.97 for a smooth labelling and 0.50 for coin labels.](new-points-need-a-pattern.png)

## 17. How this meets the squiggly line

**Nearness:** the margin is a nearest distance to a boundary, and the mistake bound is built from it (Theorems 1 and 2). **Slope:** score over slope limit is the margin of a curved boundary (Theorem 3). **Folds** and **the lift:** the repairs of XOR (two ReLU units make the fold) are the two ways this repository makes a squiggly line. **The assumption:** a line through the training points helps on new points only if something ties new labels to old ones; a bounded slope of the truth is the tie the book uses (**argued**; see [New inputs](../../a-map/new-inputs/README.md)).

**Audit of the connection (8 Dec 2026).** **Tools only.** The Lean statements of this page are about the other idea in a simplified model, and none of them has a slope limit, a nearest distance, a squeeze or the travel in it, in the sense of the book's theorem. (The margin of Theorem 2 is a distance to a boundary, not to the graph of a model, and the slope limit of Theorem 3 is a general one in [`NetworkSlope.lean`](../the-perceptron/NetworkSlope.lean).) The page shares methods with the book and is not evidence for the squiggly line conjecture. See [the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## What is not shown

- **A perceptron with a moving lift.** The bound is for fixed features. A network that learns its features is not covered (**open**).
- **That a small margin makes learning slow.** The bound is a ceiling only; the growth of mistakes is **measured**.
- **That centring, width or rescaling help.** Items 2 and 4 of Section 16 are **measured** on small toys, not proved.
- **That one ReLU unit with a skip connection splits XOR:** **argued**, not in Lean.
- **That a problem with infinitely many inputs is flat in some lift.** Theorem 10 is for finitely many.
- **How large the margin of real data is** after a network's lift: **open**.
- **A bound on test error from the margin:** known (**recollected**: Vapnik [@vapnik1995nature]), not in Lean.

## Run it yourself

```bash
cd book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron
jupyter nbconvert --to notebook --execute --inplace perceptron.ipynb
```

It runs on the CPU in about two minutes and writes [the results file](perceptron_results.json). Of its 35 checks, 34 passed; the one that did not is the first control of Section 14. Several of the passing ones are true by construction, as said where they are reported, and are not evidence.

## Check yourself

1. Examples lie within 6 of the origin and the margin is 1.5. At most how many mistakes?
2. A flat score has weights 2, 2 and bias −3. At `(0, 0)` and `(1, 1)` it is −3 and 1. What are the other two scores, and what does that show?
3. A network's score at an image is 4 and its slope limit is 20. How far at least must the image move for the answer to flip?
4. There are four inputs. How many labellings agree with the guess "yes" at one chosen input?
5. What are the scores of `relu(first − second) + relu(second − first) − 1/2` at the four corners?
6. A score is `3 × relu(first + second − 1/2) − 1`. Which corner does it get wrong, and can other numbers fix it?

**Answers.** (1) `(6 / 1.5)² = 16`, by Theorem 1. (2) Both are −1. The two sums are −2 and −2. XOR needs the last two positive, and they are not (Theorem 4). (3) `4 / 20 = 0.2`, by Theorem 3. (4) There are 16 labellings and half agree: 8, by Theorem 13. (5) −1/2 at `(0, 0)` and `(1, 1)`, 1/2 at `(0, 1)` and `(1, 0)`, by Theorem 8. (6) The scores are −1, 3.5, 0.5, 0.5 at `(0, 0)`, `(1, 1)`, `(0, 1)`, `(1, 0)`: `(1, 1)` is wrong. No choice of numbers fixes a one-unit network, by Theorem 9.

## Key takeaways

1. **Theorem 1.** At most `(radius / margin)²` mistakes; the number of weights is not in it.
2. **Theorem 2.** The margin is a distance to the boundary.
3. **Theorem 3.** For a curved boundary the margin is score over slope.
4. **Theorems 4 and 5.** No flat boundary and no softmax over flat scores splits XOR.
5. **Theorems 6 and 7.** One lifted feature or one fold does.
6. **Theorems 8 and 9.** Two ReLU units split XOR; one, without a skip connection, cannot.
7. **Theorems 10 and 11.** A table or a nearest-anchor layer names inputs but does not compute about them.
8. **Theorem 12.** A sure label keeps the cross-entropy above zero.
9. **Theorems 13 and 14.** With no assumption about the labels, nothing beats a coin, and flat is best.

## Our contributions

No new result: the theorems are classical; one failed prediction and the training counts on XOR belong to this book.

- **Negative result.** The first control predicted that over the labellings a flat boundary can make, some fixed guess would agree with more than half; the largest share was exactly 0.5. **failed**.
- **New measurement.** Full-batch gradient descent solved XOR from 31 per cent of 500 starts with two hidden ReLU units, 97 per cent with eight and 99 per cent with sixteen (one seed, squared error, step 0.1, 3 000 steps). **measured**.
- **New proof in Lean.** The mistake bound, the margin as a distance to the boundary, and that two ReLU units split XOR where one cannot; the proofs checked by Lean (`perceptron_mistake_bound`, `margin_is_a_distance_to_the_boundary`) and the others on this page were written for this book. **proved**.
- **New proof in Lean.** No free lunch for a learner that sees the other labels, the exact distance
  to a flat boundary, unchanged perceptron mistakes under scaling, and a sure label with a loss as
  small as wished; the proofs checked by Lean
  (`no_free_lunch_for_a_learner_that_sees_the_other_labels`,
  `scaling_every_example_leaves_the_perceptron_mistakes_alone`) were written for this book.
  **proved**.
- **Known.** The perceptron mistake bound (Rosenblatt, 1958 [@rosenblatt1958perceptron]; Novikoff, 1962 [@novikoff1962convergence]), XOR (Minsky and Papert, 1969 [@minsky1969perceptrons]), no free lunch (Wolpert, 1996 [@wolpert1996distinctions]) and margins of linear classifiers.

## Bibliography

- [@rosenblatt1958perceptron]
- [@novikoff1962convergence]
- [@minsky1969perceptrons]
- [@wolpert1996distinctions]
- [@vapnik1995nature]
