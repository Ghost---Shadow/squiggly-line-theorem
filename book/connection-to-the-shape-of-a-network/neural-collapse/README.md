# Neural collapse: why the classes end up on a simplex

**Proofs:** [`NeuralCollapse.lean`](../the-landscape/NeuralCollapse.lean), [`Bottleneck.lean`](../capacity-and-compression/Bottleneck.lean), [`NearestMean.lean`](NearestMean.lean), [`Simplex.lean`](Simplex.lean).
**Experiments:** [`neural_collapse.ipynb`](neural_collapse.ipynb), with its [predictions](PREDICTIONS-neural-collapse.md), the [follow-up](PREDICTIONS-neural-collapse-followup.md) and the [predictions for the last two theorems](PREDICTIONS-neural-collapse-proved-theorems.md); the diagrams of sections 10 to 12 are in [`simplex_pictures.ipynb`](simplex_pictures.ipynb).
**In the repository:** the notebook, its [results](neural_collapse_results.json) ([last two theorems](neural_collapse_proved_results.json)) and the figures, in the folder of this page.

> **Why it matters.** Late in training the classes are reported to arrange themselves symmetrically.
> Geometry explains why that arrangement is the best one.
>
> **Where it fits.** A result about the last layer, after [Mode connectivity: when two fits are joined
> by a straight line](../mode-connectivity/README.md). [Real architectures: questions the proofs
> answer](../real-architectures/README.md) follows.

> Late in training, the last layer of a classifier is reported to put all the
> inputs of one class on one point, and the points of the classes as far apart
> as they can be. The geometry of "as far apart as they can be" is proved here.
> That training goes there is not, and in our own small networks it did not.

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done.

**How to read this page.** Section 1 says what is reported. Section 2 does three
classes by hand. Sections 3 to 14 are twelve theorems, each with a plain statement,
the Lean, the idea of the proof and a picture. Sections 15 and 16 train
a small network and report what held and what failed. Section 17 says what to do
with it. If you train models, read sections 1, 2 and 17.

**Prerequisites.** Vectors and their dot product (the *overlap* below). For the
words *nearest distance* and *vertical error*, see
[Preliminaries](../../front-and-back-matter/preliminaries/README.md).

**Markers.** **proved** (a Lean theorem, named), **measured** (the notebook),
**argued** (reasoning written here, not in Lean), **recollected** (from the
literature, not checked here), **open**.

## 1. What is reported

Keep training a classifier long after it gets every training label right. Its
last layer is reported to settle into a very tidy shape (**recollected**:
Papyan, Han and Donoho 2020 [@papyan2020prevalence]):

1. **One point per class.** All the inputs of one class land on one point, their
   **class mean**.
2. **A simplex.** The class means, measured from their common centre, are equally
   long and equally far apart, as far apart as they can be. For three classes it
   is a triangle seen from its centre. This shape is a **simplex** (its standard
   name in this setting is the simplex equiangular tight frame).
3. **The classifier lines up.** The weights of the last layer point the same way
   as the class means.

One consequence is that the network then answers like a **nearest class mean**
classifier (**proved** when the last layer's rows are the class means and the
means have equal length: Section 8).

## 2. Three classes by hand

Three classes, features in a plane. Put each class mean at length one, measured
from the centre:

```
A = ( 1,    0    )
B = (-0.5,  0.866)
C = (-0.5, -0.866)
```

The **overlap** of two arrows is their dot product: 1 if they point the same way,
0 at a right angle, -1 if opposite. Here

```
A·B = -0.5      A·C = -0.5      B·C = -0.5
A + B + C = (0, 0)
```

Now try to do better, with every pair below -0.5. Put A and C opposite, and B at
right angles: A = (1, 0), B = (0, 1), C = (-1, 0). One pair is very unlike
(A·C = -1) but the others are only at 0. The largest overlap went up, from -0.5
to 0. The sum is (0, 1), with squared length 1, and indeed
3 (each arrow with itself) + 2 × (0 - 1 + 0) = 1.

Why can no choice do better than -0.5? Suppose every pair had overlap at most
`c`. The squared length of the sum is at most 3 + 6c. A squared length is not
negative. So `c ≥ -0.5`.

![Two pictures of three unit arrows. Left: at 120 degrees, every overlap is -0.5 and the sum is zero. Right: two arrows opposite and one at a right angle, overlaps 0, -1 and 0, and the sum has squared length 1. A schematic with the numbers of this section.](three-classes-by-hand.png)

The rule for the nearest class mean, on the same example: a feature is labelled
by the closest of A, B, C, which for arrows of equal length is the one it
overlaps most (**proved**, Section 8). The border between A and B lies halfway
(**argued**, plain geometry), at distance √3 / 2 = 0.866 from A. In the right-angle
arrangement the closest pair (A and B) is √2 apart and the border is at 0.707.

## 3. Theorem 1: no arrangement beats the simplex

**In plain words.** For `K` arrows of length one, if every pair has overlap at
most `c`, then `c` is at least `-1 / (K - 1)`: -1 for two classes, -1/2 for
three, -1/9 for ten (**proved**: `simplex_is_as_far_apart_as_arrows_get`).

```lean
theorem simplex_is_as_far_apart_as_arrows_get
    [Nonempty Classes]
    {arrows : ClassArrows Classes Space}
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1)
    {overlap_limit : ℝ}
    (overlaps_at_most_limit :
      ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class) ≤ overlap_limit) :
    let class_count : ℝ   := Fintype.card Classes
    let other_class_count := class_count - 1
    let lowest_possible : ℝ := -1                                  -- the simplex: every overlap is `-1 / other_class_count`
    lowest_possible ≤ other_class_count * overlap_limit := by      -- a squared length is never negative
```

*Read aloud:* if every pair of class arrows overlaps by at most `overlap_limit`,
then the number of other classes times `overlap_limit` is at least minus one.

`ClassArrows` is one arrow for each class, `inner ℝ` is the overlap, and
`Fintype.card Classes` is `K`.

**Why it is true.** Add up all the arrows. The squared length of the sum is made
of overlaps (Theorem 4). Each arrow overlaps itself by 1 and each of the other
`K - 1` by at most `c`, so the squared length is at most `K (1 + (K - 1) c)`. It
cannot be negative.

**What it does not say.** It says no arrangement goes below the limit. It does
not say the limit is reached. That needs room: `K - 1` dimensions or more (**proved**,
Theorems 9 and 10 below). Three arrows at 120 degrees need a
plane; four need ordinary space.

![The largest overlap of a pair against the number of classes. The searched unit arrows lie on the limit -1/(K-1) for 2 to 10 classes. With two dimensions fewer than classes the best found is 0, far above the limit. Arrows of length 1.5 lie below the limit.](lowest-largest-overlap.png)

**Measured** (a search with 20 starts for each `K`): the lowest largest overlap
of unit arrows in `K` dimensions is the limit to within 8e-16 for `K` = 2 to 10,
never below it by more than 2e-16. In `K - 1` dimensions it still reaches the
limit (`K` = 4, 6, 10); in `K - 2` dimensions the best found is 0. The control,
arrows of length 1.5, goes below the limit by at least 0.14; that control is true
by construction (the arrows are a simplex stretched by 1.5) and is no evidence.

> **Key takeaway.** `-1/(K-1)` is the floor for the largest overlap, and a feature layer narrower than `K - 1` cannot stand on it.

## 4. Theorem 2: among even arrangements, the best one is centred

**In plain words.** Suppose every pair of arrows has the same overlap. Then they
reach the limit `-1 / (K - 1)` exactly when they add up to zero (**proved**:
`farthest_apart_arrangement_is_the_centred_one`).

```lean
theorem farthest_apart_arrangement_is_the_centred_one
    [Nonempty Classes]
    {arrows : ClassArrows Classes Space}
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1)
    {overlap : ℝ}
    (overlaps_all_equal :
      ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class) = overlap) :
    let class_count : ℝ          := Fintype.card Classes
    let arrows_add_up_to_zero    := ∑ i, arrows i = 0              -- the arrows are centred: they balance around the origin
    let overlap_is_at_the_limit  := (class_count - 1) * overlap = -1  -- the simplex: `overlap = -1 / (class_count - 1)`
    arrows_add_up_to_zero ↔ overlap_is_at_the_limit := by
```

*Read aloud:* for unit arrows that all overlap by the same amount, adding up to
zero is the same as sitting at the limit.

**Why it is true.** By Theorem 3 the squared length of the sum is
`K (1 + (K - 1) c)`, and `K` is not zero. So the sum is zero exactly when
`1 + (K - 1) c` is zero.

**A common misunderstanding.** "Equal lengths and a sum of zero make a simplex."
They do not, for four classes or more. The four arrows (1, 0), (0, 1), (-1, 0),
(0, -1) add to zero, and two of their pairs have overlap 0, well above -1/3. The
theorem needs every overlap equal. For three classes the shortcut does work
(**proved**, Theorem 12 below: three unit arrows adding to zero are at 120 degrees). Note also that
class means measured from the mean of the class means add to zero **by
construction** (**proved**, Section 9), so their zero sum is not evidence of
anything.

![The length of the sum of evenly spread unit arrows against their common overlap, for 3, 4 and 10 classes. Each curve is zero only at its own limit, marked by a dotted line.](sum-is-zero-only-at-the-limit.png)

**Measured:** for `K` = 3, 4, 10 and 21 overlaps each, the length of the sum is
2e-15 at the limit and at least 0.65 everywhere else. The control, the four
arrows above, has sum 0 and largest overlap 0. Both are true by construction (the
arrows are built from their table of overlaps, and the four are fixed by hand), so
they illustrate the theorem and do not test it.

> **Key takeaway.** Check every pair's angle; a sum of zero is not enough.

## 5. Theorem 3: the sum of evenly spread arrows

**In plain words.** If every pair has overlap exactly `c`, the squared length of
the sum is `K (1 + (K - 1) c)` (**proved**:
`squared_length_of_sum_of_evenly_spread_arrows`).

```lean
theorem squared_length_of_sum_of_evenly_spread_arrows
    {arrows : ClassArrows Classes Space}
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1)
    {overlap : ℝ}
    (overlaps_all_equal :
      ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class) = overlap) :
    let class_count : ℝ       := Fintype.card Classes
    let squared_length_of_sum := ‖∑ i, arrows i‖ ^ 2
    let overlaps_of_one_arrow :=
      1 + (class_count - 1) * overlap                              -- 1 with itself, `overlap` with each of the others
    squared_length_of_sum = class_count * overlaps_of_one_arrow := by
```

*Read aloud:* each of the `K` arrows contributes 1 for itself and `c` for each of
the others.

**Why it is true.** Theorem 4, then count: in each row of the table of overlaps
there is one 1 and `K - 1` copies of `c`.

![Left: the measured squared length of the sum of evenly spread arrows lies on the formula for 3, 4 and 10 classes. Right: for uneven arrows, the formula with the largest overlap put in place of c lies well above the measured squared length.](squared-length-of-even-arrows.png)

**Measured:** the largest gap between measurement and formula is 1e-13. The
control, uneven arrows with the largest overlap put in place of `c`, misses by at
least 0.96 (median 17). The agreement is true by construction: the arrows are
built to have the table of overlaps that the formula adds up.

> **Key takeaway.** One number, the common overlap, fixes how far from balanced the arrows are.

## 6. Theorem 4: a squared length is a sum of overlaps

**In plain words.** The squared length of the sum of any arrows is the sum of all
their overlaps, each arrow with itself included (**proved**:
`squared_length_of_a_sum_is_the_sum_of_overlaps`).

```lean
theorem squared_length_of_a_sum_is_the_sum_of_overlaps
    (arrows : ClassArrows Classes Space) :
    let sum_of_arrows         := ∑ i, arrows i
    let squared_length_of_sum := ‖sum_of_arrows‖ ^ 2
    let sum_of_all_overlaps   :=
      ∑ i, ∑ j, inner ℝ (arrows i) (arrows j)                      -- every pair `(i, j)`, an arrow with itself included
    squared_length_of_sum = sum_of_all_overlaps := by              -- `(a + b) · (a + b)` multiplied out, for any number of arrows
```

*Read aloud:* multiply `(a + b + ...)` by itself and collect every pair.

**Why it is true.** A squared length is an arrow's overlap with itself, and the
overlap splits over sums on both sides.

![For 1000 random sets of arrows, the relative gap between the squared length of the sum and the sum of all overlaps is at rounding error, and points at 1e-18 are exact. With each arrow's own overlap left out the gap is of order one.](sum-of-overlaps.png)

**Measured:** 1000 random sets of arrows of any length, largest relative gap
7e-15. The control, leaving out each arrow's overlap with itself, misses by 110
percent in the median. Both are true by construction, an identity and the same
identity with terms removed: the figure shows rounding error, not a test.

> **Key takeaway.** This one line is the reason overlaps cannot all be very negative.

## 7. Theorem 5: one place per class

This is the first point of Section 1 in counting form. It comes from
[the information bottleneck](../information-bottleneck/README.md).

**In plain words.** Take a network that gets every label right on a finite set of
inputs. If some layer has exactly as many different places as there are labels,
then two inputs share a place exactly when they share a label (**proved**:
`full_compression_merges_exactly_equal_labels`).

```lean
theorem full_compression_merges_exactly_equal_labels
    [DecidableEq State]
    [DecidableEq Label]
    (early_layers : LayerStack State)
    (late_layers : LayerStack State)
    (readout : State → Label)
    (label : State → Label)
    (flock : Finset State)
    (network_is_right : ∀ input ∈ flock,
      readout (RUN_LAYERS (early_layers ++ late_layers) input)
        = label input)
    (as_many_places_as_labels :
      (flock.image (RUN_LAYERS early_layers)).card = (flock.image label).card)
    {input : State}
    {other_input : State}
    (input_in_flock : input ∈ flock)
    (other_input_in_flock : other_input ∈ flock) :
    let merged     := RUN_LAYERS early_layers input
                        = RUN_LAYERS early_layers other_input
    let same_label := label input = label other_input
    merged ↔ same_label := by
```

*Read aloud:* at full compression, "same place" and "same label" mean the same.

**Why it is true.** Different labels cannot share a place, or the later layers
could not tell them apart. Each label then has at least one place of its own, and
there are only as many places as labels.

![Left: for random layers that are right on their inputs, "merged exactly when same label" holds in every draw with as many places as labels and in none with more. Right: in the trained network, the number of separate groups of features falls towards the 4 labels during training, for three seeds.](places-per-class.png)

**Measured:** 2406 random draws with places equal to labels all agree. With more
places none agrees (4621 draws with one extra), which is by construction: two
places then share a label. The agreement is also true by construction (the
label is what the network answers, so the count alone forces it). In the trained network of Section 15, grouping features
closer than a fifth of the smallest distance between class means leaves 4 groups
at the end in all three seeds, from 17, 13 and 6 when training error first
reached zero. The grouping rule is our choice.

> **Key takeaway.** Counting says what full compression looks like, not that training gets there.

## 8. Theorem 6: the nearest mean is the one with the larger overlap

**In plain words.** Take two class means of equal length. A feature is at least as
near to the first as to the second exactly when its overlap with the first is at
least as large (**proved**: `nearer_mean_is_the_one_with_the_larger_overlap`). So
a linear last layer whose rows are the class means is a nearest-class-mean
classifier.

```lean
theorem nearer_mean_is_the_one_with_the_larger_overlap
    (feature mean other_mean : Features)
    (means_have_equal_length : ‖mean‖ = ‖other_mean‖) :
    ‖feature - mean‖ ≤ ‖feature - other_mean‖
      ↔ inner ℝ other_mean feature ≤ inner ℝ mean feature := by
```

*Read aloud:* for means of equal length, nearer and larger overlap are the same
question.

**Why it is true.** The squared distance from the feature to a mean is the squared
length of the feature, minus twice the overlap, plus the squared length of the
mean. The first term is the same for both classes, and with equal lengths so is
the last. What is left is the overlap, with a minus sign.

**What it does not say.** It asks for rows that *are* the means, with no bias, and
for equal lengths. Multiplying every row by one positive number keeps the order of
the overlaps (**argued**). If the means are measured from a centre, the feature
must be measured from the same centre (**argued**: distances do not move, and in
the last layer this is a bias for each class). It does not say training gives such
rows. In our network it did not (H3 failed), so the agreement of 99.0 to 99.6
percent in Section 15 is **measured**, not explained by this theorem.

![Left: for random pairs of means of equal length, the difference of the squared distances plotted against the difference of the overlaps lies on one falling line through zero, so the two signs always agree. Right: for unequal lengths the points form a cloud around the line, with points in the quadrants where the two answers differ.](nearer-mean-is-larger-overlap.png)

**Measured** (one seed): 0 disagreements in 100000 random draws with equal
lengths, 2 to 20 dimensions. The control, lengths drawn separately from 0.5 to
1.5, disagrees in 9.3 percent of the draws. With equal lengths the two differences
are multiples of each other, so the 0 is true by construction; only the control
could have come out otherwise.

> **Key takeaway.** With equal-length means as its rows, the last layer is a nearest-class-mean classifier.

## 9. Theorem 7: centred class means add to zero

**In plain words.** Take the class means. Subtract the mean of the class means
from each. The differences add to zero (**proved**:
`class_means_measured_from_their_centre_add_to_zero`).

```lean
theorem class_means_measured_from_their_centre_add_to_zero
    {Classes : Type*} [Fintype Classes] [Nonempty Classes]
    (class_mean : Classes → Features) :
    let centre := (Fintype.card Classes : ℝ)⁻¹ • ∑ c, class_mean c
    ∑ c, (class_mean c - centre) = 0 := by
```

*Read aloud:* what is left after removing the common centre balances around zero.

**Why it is true.** The `K` differences add up to the sum of the means minus `K`
copies of the centre, and `K` copies of the centre are that same sum.

**What it does not say.** The centre is the mean of the `K` class means, each
class counted once. With classes of different sizes, the mean of all the samples
is another point, and measured from it the means need not add to zero.

![A histogram, on a log scale, of the length of the sum of the centred class means over 2000 random sets. With the centre at the mean of the class means the lengths are at rounding error, near 1e-15. With the centre at the mean of all samples of unbalanced classes they are mostly between 1 and 30.](centred-means-add-to-zero.png)

**Measured** (one seed): 2000 random sets of 2 to 20 means in 1 to 50 dimensions,
largest length of the sum 9e-15. The control, the centre taken over samples with
class sizes from 1 to 100, gives a length above 0.01 in 99.9 percent of the sets
(median 7.8). The zero with the right centre is true by construction.

> **Key takeaway.** A zero sum of centred means is bookkeeping; look at the angles.

## 10. Theorem 8: only the simplex reaches the limit

The five theorems of sections 10 to 14 are in [`Simplex.lean`](Simplex.lean). They say that the limit of
Theorem 1 is reached, and by what.

**In plain words.** Unit arrows whose every pair overlaps by at most `-1/(K-1)` add to zero, and every pair then
overlaps by exactly that (**proved**: `arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit`).

```lean
theorem arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit
    {arrows : ClassArrows Classes Space}
    (at_least_two_classes : 2 ≤ Fintype.card Classes)
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1)
    (overlaps_at_most_limit :
      ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class)
          ≤ -1 / ((Fintype.card Classes : ℝ) - 1)) :
    let limit : ℝ := -1 / ((Fintype.card Classes : ℝ) - 1)
    ∑ i, arrows i = 0
      ∧ ∀ this_class other_class, this_class ≠ other_class →
          inner ℝ (arrows this_class) (arrows other_class) = limit := by
```

*Read aloud:* if no pair is above the limit, the arrows balance and no pair is below it either.

**Why it is true.** At the limit the squared length of the sum is at most zero, so the sum is zero. The overlaps of
one arrow with all of them then add to zero: 1 with itself and `K - 1` others that are each at most the limit. That
leaves no room for any one of them to be lower.

![Squared length of the sum of 4 random unit arrows near a simplex against how far the largest overlap is above the limit, on log axes. Every point lies on or below the dashed ceiling, so as the excess goes to zero the sum does too.](simplex-sum-against-excess.png)

A diagram of the step, drawn by [`simplex_pictures.ipynb`](simplex_pictures.ipynb) on 3000 random sets (**measured**,
one seed): the squared length of the sum is at most `K (K - 1)` times the excess over the limit.

> **Key takeaway.** There is one best arrangement, and no other shape ties with it.

## 11. Theorem 9: the simplex exists in `K - 1` dimensions

**In plain words.** For every number of classes from two there are `K` unit arrows in `K - 1` dimensions whose every
pair overlaps by `-1/(K-1)` (**proved**: `a_simplex_exists_in_one_fewer_directions_than_classes`).

```lean
theorem a_simplex_exists_in_one_fewer_directions_than_classes
    (class_count : ℕ)
    (at_least_two_classes : 2 ≤ class_count) :
    ∃ arrows : ClassArrows (Fin class_count) (EuclideanSpace ℝ (Fin (class_count - 1))),
      (∀ this_class, ‖arrows this_class‖ = 1)
        ∧ ∀ this_class other_class, this_class ≠ other_class →
            inner ℝ (arrows this_class) (arrows other_class)
              = -1 / ((class_count : ℝ) - 1) := by
```

*Read aloud:* the floor of Theorem 1 is not only a floor: something stands on it.

**Why it is true.** Take the `K` corners of the standard frame and subtract their centre. The results lie in a flat
space of `K - 1` dimensions, are equally long and are equally far apart.

![Left: three arrows at 120 degrees in a plane. Right: four arrows from the centre of a tetrahedron to its corners in three dimensions.](simplex-built.png)

A diagram drawn by [`simplex_pictures.ipynb`](simplex_pictures.ipynb) from the built simplex: every overlap is -0.5
for 3 classes and -1/3 for 4.

> **Key takeaway.** A triangle for three classes, a tetrahedron for four.

## 12. Theorem 10: it does not fit in fewer

**In plain words.** Arrows at the limit need at least `K - 1` dimensions (**proved**:
`a_simplex_needs_at_least_one_fewer_directions_than_classes`).

```lean
theorem a_simplex_needs_at_least_one_fewer_directions_than_classes
    [FiniteDimensional ℝ Space]
    {arrows : ClassArrows Classes Space}
    (at_least_two_classes : 2 ≤ Fintype.card Classes)
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1)
    (overlaps_at_the_limit :
      ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class)
          = -1 / ((Fintype.card Classes : ℝ) - 1)) :
    let directions := Module.finrank ℝ Space
    Fintype.card Classes - 1 ≤ directions := by
```

*Read aloud:* if unit arrows overlap by `-1/(K-1)` in every pair, the space has `K - 1` directions or more.

**Why it is true.** Any `K - 1` of the arrows are linearly independent.

![The strengths of the table of overlaps of a simplex for 3, 6 and 10 classes. All but the last are equal and above one, and the last is zero.](simplex-strengths.png)

A graph drawn by [`simplex_pictures.ipynb`](simplex_pictures.ipynb): the table of overlaps of a simplex has `K - 1`
strengths (eigenvalues) that are not zero.

> **Key takeaway.** A feature layer of width `K - 2` cannot hold a simplex of `K` classes.

## 13. Theorem 11: some pair is always close

**In plain words.** Some pair of unit class means is always within squared distance `2K/(K-1)`, the margin
(**proved**: `some_pair_of_unit_arrows_is_close`).

```lean
theorem some_pair_of_unit_arrows_is_close
    {arrows : ClassArrows Classes Space}
    (at_least_two_classes : 2 ≤ Fintype.card Classes)
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1) :
    let class_count : ℝ := Fintype.card Classes
    let margin := √(2 * class_count / (class_count - 1))
    ∃ this_class other_class, this_class ≠ other_class
      ∧ ‖arrows this_class - arrows other_class‖ ≤ margin := by
```

*Read aloud:* however you place the classes, two of them are no farther apart than two corners of the simplex.

**Why it is true.** By Theorem 1 some pair overlaps by at least `-1/(K-1)`, and the squared distance of two unit
arrows is `2 - 2 × overlap`.

![Line plot of the distance of the closest pair against the number of classes. The largest value over 2,000 random sets of unit arrows lies on or below the dashed bound of the simplex, meets it at two classes and falls further below it as the classes grow.](closest-pair-is-at-most-the-simplex-margin.png)

**Measured** (the section on the simplex in [`neural_collapse.ipynb`](neural_collapse.ipynb), one seed): the built
simplex had every overlap right to `2 × 10⁻¹⁶` and rank `K - 1` for `K` from 2 to 12, and no random set of unit
arrows beat the margin. Predictions in
[`PREDICTIONS-neural-collapse-simplex.md`](PREDICTIONS-neural-collapse-simplex.md), both held. Both are checks that
the code matches the theorems, not evidence for them.

> **Key takeaway.** The margin between classes of unit length has a ceiling, and it shrinks towards `√2` as classes are added.

## 14. Theorem 12: three unit arrows that add to zero

**In plain words.** Three unit arrows that add to zero all overlap by -1/2 (**proved**:
`three_unit_arrows_that_add_to_zero_all_overlap_by_minus_one_half`).

```lean
theorem three_unit_arrows_that_add_to_zero_all_overlap_by_minus_one_half
    {first second third : Space}
    (first_has_length_one : ‖first‖ = 1)
    (second_has_length_one : ‖second‖ = 1)
    (third_has_length_one : ‖third‖ = 1)
    (they_add_to_zero : first + second + third = 0) :
    inner ℝ first second = -(1 / 2 : ℝ)
      ∧ inner ℝ second third = -(1 / 2 : ℝ)
      ∧ inner ℝ third first = -(1 / 2 : ℝ) := by
```

*Read aloud:* for three classes, balance alone forces the triangle.

**Why it is true.** Each arrow is minus the sum of the other two, and its squared length is one.

This is the left picture of Section 2: three arrows at 120 degrees. It is the case where the shortcut of the
misunderstanding in Section 4 works.

> **Key takeaway.** For three classes, check the sum; for four or more, check every angle.

## 15. A small network: what was predicted and what happened

The data have 4 classes in 6 dimensions, two of them (0 and 1) close together.
The network is 6-16-8-4 with 284 weights (ReLU, then tanh features), trained by
full-batch SGD with momentum. Three seeds for every number. Run A has weight
decay, run B has none, run C has a feature layer of width 2.

**First run** (40 training points per class, weight decay 5e-3, 30000 steps):
run A did not fit its training set in two of three seeds. H1 to H6 and H8
**failed** (the largest gap of a cosine from -1/3 was 0.74 to 1.01). So a second
run was predicted first and then run: 10 points per class, weight decay 1e-3,
50000 steps, the same thresholds. These are the second run's numbers.

| hypothesis | verdict | measured, seeds 0, 1, 2 |
|---|---|---|
| H1: spread within a class at most 0.05 and a tenth of its value at zero error | **failed** | end 0.011, 0.015, 0.019; shrank only 6.9, 5.8, 2.2 times |
| H2: equal lengths, all cosines within 0.1 of -1/3 | **failed** | worst gap 0.56, 0.56, 0.53; length std/mean 0.10, 0.13, 0.05 |
| H3: classifier weights line up with the means (distance at most 0.3) | **failed** | 0.28, 0.41, 0.37 |
| H4: nearest class mean agrees with the network on 99 percent of test points | held | 99.0, 99.6, 99.4 percent |
| H5: test spread at least 5 times training spread | held | 20, 9.1, 11 times |
| H6: without weight decay the spread is at least 3 times larger | **failed** | 7.1, 2.9, 0.18 times |
| H7: in width 2 the largest cosine is at least -0.01 | held, but could not fail | 0.12, 0.11, 0.096 |
| H8: the close pair's cosine falls to -1/3 while it keeps most test errors | **failed** | cosine 0.21, 0.23, 0.20; share of errors 90, 93, 89 percent |

H7 could not fail: any four arrows in a plane have some pair at a right angle or
less (**argued**).

The training error was zero from step 90 to 130 on, and the loss was about 0.004
at the end. The test error was 0.16, 0.11 and 0.13 (lower is better). Zero
training error, and then tens of thousands of steps, did not give a simplex.

![Four panels over training steps on a log scale, median and range of three seeds. Error rates: training reaches zero early, test stays near 0.13. Spread within a class: falls on the training set and stays high on the test set. Distance from the simplex: the worst cosine gap stays above 0.5. Classifier weights against class means: stays near 0.4.](collapse-during-training.png)

Why no simplex here is **open**. One guess (**argued**, not tested): the tanh
keeps each feature inside a box, which is not the free setting in which the
simplex is reported.

## 16. The close pair

![Left and middle: the table of cosines between class means when training error first reached zero and at the end of training, seed 0. Classes 0 and 1 stay the only pair with a positive cosine. Right: that cosine falls and then levels off near 0.2, well above -1/3, while about nine in ten test errors are between classes 0 and 1.](close-classes-after-collapse.png)

The data put classes 0 and 1 close together. When training error first reached
zero, their cosine was the largest of the six in all three seeds (0.52, 0.39,
0.48), and at the end it was still positive (0.21, 0.23, 0.20), with 89 to 93
percent of the test errors between those two classes (**measured**, 3 seeds, one
data set). The table of overlaps told which classes the network confuses. If the
features had collapsed fully onto a simplex, every entry would be -1/3 and the
table would say nothing about that (**argued**).

## 17. What to do with it

- **Measure it; do not assume it.** Zero training error and a small loss are not
  collapse (**measured**: Section 15). Compute these on the last-layer features
  `h` with labels `y`:

```python
means   = np.stack([h[y == c].mean(0) for c in range(K)])   # class means
M       = means - means.mean(0)                             # measured from the centre
spread  = ((h - means[y]) ** 2).sum(1).mean() / (M ** 2).sum(1).mean()
lengths = np.linalg.norm(M, axis=1)
U       = M / lengths[:, None]
table   = U @ U.T                 # off the diagonal, a simplex has -1/(K-1)
W       = last_weights - last_weights.mean(0)              # one row per class
aligned = np.linalg.norm(W / np.linalg.norm(W) - M / np.linalg.norm(M))  # 0 = lined up
agree   = (((test_h[:, None] - means) ** 2).sum(2).argmin(1) == test_answer).mean()
```

- **Read the largest entry of the table.** It names the two classes whose means
  are most alike. Look at their mistakes and their labels first. This rests on
  the half of prediction H8 that held: in one small setting the closest pair
  kept 89 to 93 percent of the test errors (**measured**, 3 seeds). The
  prediction as a whole **failed**, because the pair's cosine did not fall to
  the simplex value. Elsewhere the advice is **argued**. The more collapsed the
  features, the less this table can tell you (**argued**).
- **Give the feature layer a width of at least `K - 1`** if you want the classes
  as far apart as they can be. The floor is **proved**; that width `K - 1` reaches
  it and width `K - 2` does not is **measured** by search on arrows. With 1000
  classes and 512 features a full simplex is impossible (**argued**).
- **Know when the last layer already is that readout.** If its rows are the class
  means (times one positive number, no bias) and the means have equal length, it
  answers by the nearest mean (**proved**, Section 8). Check the lengths and the
  alignment before you lean on this.
- **Centre with the mean of the class means, each class once.** Then the centred
  means add to zero whatever the network learned (**proved**, Section 9), so do
  not report that sum as evidence. With unbalanced classes the mean of all
  samples is a different centre.
- **Keep a nearest-class-mean readout as a check.** It costs one pass over the
  training set. It agreed with the network on 99.0 percent of test points or more
  (**measured**, second run; 98.5 to 99.5 percent in the first). A large
  disagreement is worth a look (**argued**).
- **Do not judge generalisation from tidy training features.** Within-class
  spread on the test set was 9 to 20 times the training spread (**measured**,
  second run; 2.2 to 2.6 times in the first).
- **Do not count on weight decay to do it.** In two seeds it made the spread
  smaller than without it, in the third larger (**measured**: H6 failed).

## How this meets the squiggly line

In the wind tunnel the last layers are pigeon coops: one for each colour of
bird. This page says where the coops go when there is room to choose. They go as
far from each other as they can, and that is a simplex.

It also joins [the dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md).
How far a feature must be pushed to change its label depends on how far apart
the class points are. For unit class points the squared distance of two is
`2 - 2 × overlap`, so Theorem 1 says the simplex makes the closest pair as far
apart as any arrangement can (**proved**, Theorem 11, Section 13). That is a distance between features, not the nearest distance of an input
to the decision boundary, and nothing here carries it back to the input.

**Audit of the connection (8 Dec 2026).** **Tools only.** The Lean statements of
this page are about the other idea in a simplified model, and none of them has a
slope limit, a nearest distance, a squeeze or the travel in it. The page shares
methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## What is not shown

- **That training goes there.** This is the real claim. It is reported proved for
  simplified models where the last-layer features are free to move
  (**recollected**, not checked here). For real networks it is an observation, and
  our small networks did not show it. **open**
- **Why each class collapses to one point.** The counting result says what full
  compression looks like, not that training reaches it. **open**
- **The classifier's weights.** The reports say the last layer's weights line up
  with the class means. No theorem here addresses it, and H3 failed. **open**
- **Larger networks and real data.** Nothing here was run beyond 284 weights and
  four classes. **open**

## Run it yourself

```bash
python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/neural-collapse/neural_collapse.ipynb
```

CPU only; about a quarter of an hour, nearly all of it the two network runs. The pictures of sections 10 to 12 take seconds:

```bash
python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/neural-collapse/simplex_pictures.ipynb
```

## Check yourself

1. Ten classes. What is the lowest largest overlap unit class arrows can have?
2. Four unit arrows have sum zero. Must they be a simplex?
3. Your network has zero training error. Do its class means form a simplex?
4. Two class means have lengths 1 and 2. Is the one with the larger overlap with
   a feature always the nearer one?
5. Your centred class means add to zero. What does that tell you about training?

**Answers.** 1. `-1/9`, by `simplex_is_as_far_apart_as_arrows_get`; reaching it
needs at least nine dimensions (argued). 2. No: the square (1, 0), (0, 1),
(-1, 0), (0, -1) sums to zero with two overlaps of 0.
`farthest_apart_arrangement_is_the_centred_one` needs all overlaps equal.
3. Not necessarily. No theorem here says so, and in our runs they did not.
Measure the table of cosines. 4. No:
`nearer_mean_is_the_one_with_the_larger_overlap` needs equal lengths. For the
feature (1, 0) and means (1, 0) and (2, 0), the second has the larger overlap and
the first is nearer. 5. Nothing, if the centre was the mean of the class means:
`class_means_measured_from_their_centre_add_to_zero` holds for any means.

## Key takeaways

- Unit class arrows cannot all overlap by less than `-1/(K-1)` (**proved**).
- Among evenly spread arrows, the limit is the arrangement that adds to zero
  (**proved**).
- With equal-length class means as its rows, the last layer is a
  nearest-class-mean classifier (**proved**).
- Class means measured from the mean of the class means add to zero, always
  (**proved**).
- Zero training error did not bring a simplex in small networks (**measured**).
- The table of cosines between class means is cheap, and showed which pair was
  confused (**measured**, one setting).

## Our contributions

The failed predictions of this page's small networks are original findings of its own
runs; the theorems are known.

- **Negative result.** A network with 284 weights was predicted to collapse to a simplex after
  reaching zero training error, with all cosines within 0.1 of -1/3. The worst gaps were 0.56,
  0.56 and 0.53 (3 seeds), and the predictions on the spread within a class and on the
  alignment of the classifier weights also failed. **failed**.
- **Negative result.** Without weight decay the spread within a class was predicted to be at
  least 3 times larger. The ratios were 7.1, 2.9 and 0.18 (3 seeds). **failed**.
- **Negative result.** The cosine of the two close classes was predicted to fall to -1/3 while
  that pair kept most test errors. It ended at 0.21, 0.23 and 0.20, with 89 to 93 per cent of
  the errors (3 seeds). **failed**.
- **New proof in Lean.** Unit class arrows cannot all overlap by less than `-1/(K-1)`, and
  with equal-length class means the nearest mean is the one with the larger overlap; the
  proofs checked by Lean (`simplex_is_as_far_apart_as_arrows_get`,
  `nearer_mean_is_the_one_with_the_larger_overlap`) were written for this book. **proved**.
- **New proof in Lean.** A simplex of `K` unit arrows exists in `K - 1` dimensions and not in fewer, and only
  arrows that add to zero reach the limit; the proofs checked by Lean
  (`a_simplex_exists_in_one_fewer_directions_than_classes`,
  `arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit`) were written for this book. **proved**.
- **Known.** Neural collapse and the simplex equiangular tight frame (Papyan, Han and Donoho
  2020), including its reading as a nearest class mean classifier.

## Bibliography

- [@papyan2020prevalence]
