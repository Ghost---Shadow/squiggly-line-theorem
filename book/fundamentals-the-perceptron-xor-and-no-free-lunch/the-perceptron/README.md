# The perceptron, XOR and no free lunch

**In the repository:**
[`Perceptron.lean`](Perceptron.lean),
note [`perceptron.md`](../perceptron/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md), [Folds](../../connection-to-the-wind-tunnel/folds/README.md) and [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md).

> **Why it matters.** A classifier also has a line, its boundary, and the distance from the data to it
> decides how safe an answer is. Three old results are about that distance.
>
> **Where it fits.** The squiggly line carried over to classification. It opens the fundamentals, and
> [The perceptron, XOR and no free lunch: nearness to a boundary](../perceptron/README.md) gives the
> results in full.

## Preliminaries

You need these words first:

- [nearest distance](../../front-and-back-matter/preliminaries/README.md#nearest-distance-and-vertical-error), of [Nearness](../../the-squiggly-line-theorem/nearness/README.md);
- [slope](../../front-and-back-matter/preliminaries/README.md#slope), of [Slope](../../the-squiggly-line-theorem/slope/README.md);
- a fold, of [Folds](../../connection-to-the-wind-tunnel/folds/README.md): a turn of the line, such as `|x|`;
- the lift, of [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md): adding features so
  that a flat boundary works;
- the dot product of two lists of numbers: multiply place by place and add.

## The main claim

> A perceptron makes at most `(radius / margin)²` mistakes. A flat
> boundary cannot split XOR, but one lifted feature or one fold can.
> And over all possible labellings, every guess at an unseen input is
> right exactly half the time.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the perceptron and XOR examples, a schematic drawn by a script from the chapter's numbers: examples inside a circle of radius 10 and outside a band of margin 2 give at most 25 mistakes; one mistake adds label times example to the weights and turns the line (illustrative weights and example); and the XOR corners with scores minus 1, 1, 0 and 0, whose diagonals share a midpoint so the two sums are equal.](diagram-perceptron-and-xor.png)

In Lean, the first of the three statements, the mistake bound:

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

The pages after this one are details, and optional:

- [The perceptron, XOR and no free lunch: nearness to a boundary](../perceptron/README.md)

## The idea

The theorem is about the distance from the data to a line. A classifier
has a line too: its **boundary**, where the score is zero. Points on one
side are "yes" and points on the other are "no". The distance from the
data to that boundary is called the **margin**.

Three old results are statements about this distance. The
**perceptron** (Rosenblatt 1958 [@rosenblatt1958perceptron]) is an early
learning machine. In the form used here it adds each example it gets wrong
to its weights, with the sign of its label (the form and the attribution of
Mohri and Rostamizadeh [@mohri2013perceptron]; the 1958 paper describes
reinforcement rules and does not state this one). **XOR** is the puzzle that no flat boundary splits
four points. **No free lunch** says that with no assumption about the
labels, no learner beats a coin on unseen inputs.

> A perceptron makes at most `(radius / margin)²` mistakes. A flat
> boundary cannot split XOR, but one lifted feature or one fold can.
> And over all possible labellings, every guess at an unseen input is
> right exactly half the time.

## An example you can do by hand

`radius` and `margin` are distances among the inputs, in whatever unit the
inputs are measured; their ratio and a count of mistakes have no unit.

**Mistakes.** Suppose every example lies within `radius = 10` of the
origin, and some flat boundary keeps each one at least `margin = 2` away
on its correct side. The bound is `(10 / 2)² = 25`. However many examples
there are, the perceptron makes at most 25 mistakes.

Halve the margin to 1 and the bound is `(10 / 1)² = 100`: four times as
many.

**XOR.** Try a flat score `first_weight × first + second_weight ×
second + bias` with weights 1, 1 and bias `−1`. At the corners
`(0, 0)`, `(1, 1)`, `(0, 1)`, `(1, 0)` it gives `−1`, `1`, `0`, `0`. XOR
wants the first two negative and the last two positive. For any weights,
the first two scores add up to the same number as the last two, so one
sum cannot be negative while the other is positive. The fold
`|first − second| − 1/2` gives `−1/2`, `−1/2`, `1/2`, `1/2`: right. The inputs,
weights and scores are numbers without a unit.

![Diagram of the perceptron and XOR examples, a schematic drawn by a script from the chapter's numbers: examples inside a circle of radius 10 and outside a band of margin 2 give at most 25 mistakes; one mistake adds label times example to the weights and turns the line (illustrative weights and example); and the XOR corners with scores minus 1, 1, 0 and 0, whose diagonals share a midpoint so the two sums are equal.](diagram-perceptron-and-xor.png)

*Diagram of the examples above, drawn from their numbers by
`book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagrams.ipynb`; it is a schematic, not a measurement, and the middle panel uses round illustrative numbers. Look at the right panel: the two diagonals of the square have the same midpoint, so the scores at the ends of one add up to the scores at the ends of the other, and then one pair cannot be negative while the other is positive.*

**Measured**: of 200 000 random flat scores, the best gets 3 of the 4 corners right and none gets 4. The figure shows the best one
beside the same points after the fold.

![Left, the four XOR corners with the best flat line found, which gets one corner wrong (ringed). Right, the same corners plotted against the fold, split by a horizontal line](xor-flat-and-fold.png)

**No free lunch.** Take three inputs, each labelled yes or no: `2 × 2 ×
2 = 8` labellings. Guess "yes" at the first input. Four labellings agree
and four disagree.

## The statement

```lean
/-- **The perceptron makes at most `(radius / margin)²` mistakes.** The
examples lie within `radius` of the origin, and some direction of length at
most one scores every one of them at least `margin` on its correct side. -/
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

*Read aloud:* if the perceptron has made `mistake_count` mistakes, then
`mistake_count` is at most `(radius / margin)²`.

`mistakes i` is the `i`th example it got wrong, times its label, plus or
minus one. `GET_PERCEPTRON_WEIGHTS mistakes index` is the sum of the
first `index` of them. Being a mistake means the dot product of the
weights with the example was not positive.

The margin really is a nearest distance. A point whose score against a
direction of length at most one is `score` lies at least `|score|` from
the flat boundary (`margin_is_a_distance_to_the_boundary`).

```lean
/-- **No flat boundary splits XOR.** -/
theorem no_flat_boundary_splits_xor
    (first_weight second_weight bias : ℝ) :
    let flat_score : ScoreFunction := fun first second =>
      first_weight * first + second_weight * second + bias  -- zero along a straight line
    ¬SEPARATES_XOR flat_score := by
```

*Read aloud:* for any weights and any bias, a flat score is not negative
at `(0, 0)` and `(1, 1)` and positive at `(0, 1)` and `(1, 0)` all at
once.

The two repairs are `one_lifted_feature_splits_xor`, with the product `first ×
second` as a third feature, and `one_fold_splits_xor`, with the fold
`|first − second|`.

The no free lunch statement is `no_free_lunch`. For labels
plus or minus one with equal chance, `flat_is_best_on_an_unseen_label` says a
prediction costs `prediction² + 1` on average.

## Why it is true

**The perceptron.** Two facts about the weights are proved, one for each
mistake.

First, each mistake moves the weights at least `margin` along the true
direction (`each_mistake_moves_weights_along_the_true_direction`). The example clears the margin, and the
weights gain exactly the example. After `mistake_count` mistakes the weights have
moved at least `mistake_count × margin` along that direction.

Second, each mistake adds at most `radius²` to the squared size of the
weights (`each_mistake_adds_at_most_radius_squared`). The new squared size is the old
one, plus twice the dot product of the old weights with the example,
plus the example's own squared size. The middle term is not positive,
because the example was a mistake. So after `mistake_count` mistakes the squared size
is at most `mistake_count × radius²`, and the size is at most `√mistake_count × radius`.

The first grows like `mistake_count` and the second like `√mistake_count`. So
`mistake_count × margin ≤ √mistake_count × radius`, which gives
`mistake_count ≤ (radius / margin)²`.

**XOR.** The scores at `(0, 0)` and `(1, 1)` add to `2 × bias +
first_weight + second_weight`, and so do the other two. The lift and the
fold are checked by putting in the four corners. For no free lunch,
flipping the label at `input` pairs each agreeing labelling with a
disagreeing one (`flipping_twice_gives_the_labelling_back`).

## What it explains

**Why hard data is slow.** The work is set by a distance. Data near the
boundary is slow to learn. The number of parameters does not appear.

**Why a hidden layer was needed.** For XOR the margin does not exist:
no flat boundary has one. A hidden layer is a fold, and a fold is one
way to make a flat boundary work. The lift is the other.

Two encodings seem to avoid a hidden layer, but each hides a lift. One
input per corner fits any labels (`table_lookup_fits_anything`), but making those inputs
is the lift. One class per corner names the nearest corner
(`flat_layer_names_the_nearest_anchor`), but reading XOR off the outputs is a second step.

**Why results about new inputs need an assumption.** With no assumption
about the labels, a squigglier line is no better than a flat one. It
helps only when nearby inputs have nearby labels, that is, when the
truth has bounded slope. The pages on new inputs, mapped in
[New inputs](../../a-map/new-inputs/README.md), build on that.

## How this meets the squiggly line

Three of the six ideas. **Nearness** (the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md)): the margin is the
nearest distance to a boundary, and the mistake bound is built from it.
**Folds** (the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)): one fold splits XOR. **The lift** (the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)):
the product feature splits XOR, and so does the table lookup. The lift
and the fold are the two ways this repository makes a squiggly line.

## Run it yourself

[`the_perceptron.ipynb`](the_perceptron.ipynb)
runs the perceptron itself, in float64, and reads the margin and radius off
each data set. In 300 random separable sets (dimension 2, 5 or 20, bounds
from 32 to 53 758) the mistake count never passed `(radius / margin)²`
(**measured**). The largest ratio of mistakes to bound was 0.119 and the
median 0.0095, so the bound held but was loose on these sets. After every one
of the 6 248 mistakes the weights had moved at least `mistake_count × margin`
along the true direction and had squared size at most `mistake_count ×
radius²`. As a control, 15 percent of the labels were flipped in the 100
two-dimensional sets: no run converged in 150 passes, and 81 of the 100 passed
the bound of the clean data. (An earlier control that flipped 8 percent in all
dimensions was dropped: some of those sets stayed separable.)

**Measured**: mistakes against the bound, one point per data set.

![Perceptron mistakes against (radius over margin) squared on log axes, for 300 separable sets, all below the bound line, and for flipped-label controls, most of them above it](mistakes-against-bound.png)

For XOR, none of 200 000 sampled flat lines separated the corners, and the best
got 3 corners of 4 (25 418 of them did). A sample is not a proof: the proof is
`no_flat_boundary_splits_xor`. The lift and the fold
separating the four corners is **from the formula** (the notebook prints it as
by construction, not as evidence), and so are the hand examples (25, 100, 16)
and the factor of four for halving the margin. The perceptron on the raw
features made 7 999 mistakes in 2000 passes and never had a clean pass (**measured**).
On the lifted features it converged after 25 mistakes, within the bound of 100
(radius 2, margin 0.2; **measured**). For no free lunch, an exhaustive count
over every guess at every input for 3 and 4 inputs (88 cases) found exactly
half of the labellings agreeing. The mean squared error `prediction² + 1`
and the smooth-labelling control are by construction, and the counts for
3 and 4 inputs are cases of the exhaustive count. The chapter's argument that a
squigglier line is no better than a flat one without a slope bound is **not
tested** by the notebook.

These are measurements, not proofs. Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/the_perceptron.ipynb
```

## What is not shown

- **A perceptron with a moving lift.** The bound is for fixed features.
- **Margins for boundaries that are not flat.** For a score of bounded
  slope the matching statement is `flipping_a_classifier_needs_a_move_of_score_over_slope` in
  `NetworkSlope.lean`.
- **How large the margin of real data is** after a network's lift. This
  is **open**.
- **A bound on test error from the margin.** Known, not in Lean: for the
  widest-margin boundary through the origin, the expected share of test
  examples it gets wrong is at most `E[D² / M²]` over the number of training
  examples, where `D` is the width of the smallest ball holding the inputs
  and `M` the full width of the gap between the classes (Vapnik's theorem,
  as Burges quotes it without proof [@burges1998tutorial]). The mistake
  bound is Novikoff 1962 (**recollected**; Mohri and Rostamizadeh restate it
  [@mohri2013perceptron]).

## Check yourself

1. Examples lie within 6 of the origin and the margin is 1.5. At most how
   many mistakes?
2. A flat score has `first_weight = 2`, `second_weight = 2` and
   `bias = −3`. At `(0, 0)` and `(1, 1)` it is `−3` and `1`. What are the
   scores at the other two corners, and what does that show?
3. There are four inputs. How many labellings agree with the guess "yes"
   at one chosen input?

**Answers.** (1) `(6 / 1.5)² = 16` mistakes, a count, from `perceptron_mistake_bound`.
(2) Both scores are `2 − 3 = −1`, without a unit. The sums are `−3 + 1 = −2` and
`−1 + −1 = −2`, equal. XOR needs the last two positive, and they are
not, as `no_flat_boundary_splits_xor` says. (3) There are `2⁴ = 16`
labellings, and by `no_free_lunch` half agree: 8 labellings.

**Where it comes from:** the perceptron [@rosenblatt1958perceptron]; and, **recollected** because the sources were not read, the mistake bound [@novikoff1962convergence], the XOR problem [@minsky1969perceptrons] and no free lunch [@wolpert1996distinctions].

## Our contributions

No new result: this page restates the perceptron mistake bound, the XOR problem and no free lunch in the words of the book.

- **New proof in Lean.** The perceptron mistake bound and the failure of every flat boundary on XOR; the proofs checked by Lean (`perceptron_mistake_bound`, `no_flat_boundary_splits_xor`) were written for this book. **proved**.
- **Known.** The perceptron (Rosenblatt, 1958) and its mistake bound (Novikoff, 1962).
- **Known.** XOR is not linearly separable (Minsky and Papert, 1969), and the no free lunch theorem.

## Bibliography

- [@rosenblatt1958perceptron]
- [@mohri2013perceptron]
- [@burges1998tutorial]
- [@novikoff1962convergence]
- [@minsky1969perceptrons]
- [@wolpert1996distinctions]

Previous: [Double descent](../../connection-to-double-descent/double-descent/README.md) · Next: [Classification](../../fundamentals-classification/classification/README.md)
