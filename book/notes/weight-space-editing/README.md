# Editing in weight space: what moves when a weight moves

**In the repository:**
[`WeightSpaceEditing.lean`](../../connection-to-the-shape-of-a-network/network-slope/WeightSpaceEditing.lean),
notebook [`weight_space_editing.ipynb`](weight_space_editing.ipynb),
predictions [`PREDICTIONS-weight-space-editing.md`](PREDICTIONS-weight-space-editing.md).
**You need:** [How steep a network can be](../../connection-to-the-shape-of-a-network/network-slope/README.md) and [The kernel](../../why-networks-obey-it/the-kernel/README.md).

Change some weights of a trained network by hand. What happens to the function it draws? Each statement
is marked **proved** (in Lean, in the file above) or **measured** (in the notebook, one network, one seed).

> **The main claim.** An edit of the last layer moves the output by an amount the features fix: it can be local in the data or small in the weights, and on the measured network not both (the bounds **proved**, the network **measured**).

## How to read this page

Section 1 has the bounds for the last layer, Section 2 the smallest edit, Section 3 rows, earlier layers and the slope, Section 4 the measurements. You need the words output, feature and slope ([Preliminaries](../../front-and-back-matter/preliminaries/README.md)). In the notation, `weights` are the weights of the last layer, `features` the values of the last hidden layer at one input, and `edit` the change made to the weights. The theorems hold for any such vectors; the network of Section 4 is one example. The diagrams are drawn by [`diagrams_weight_space_editing.ipynb`](diagrams_weight_space_editing.ipynb).

## 1. The last layer

The last layer is linear in its weights: the output is the inner product of the weights with the
**features** of the input (the values of the last hidden layer). So an edit of those weights moves the
output by the inner product of the edit with the features. **Proved:**

**Theorem 1 (the size of a change).**

```lean
theorem moving_the_weights_moves_the_output_by_at_most_the_move_times_the_features
    (weights edit features : Weights) :
    let change := ⟪weights + edit, features⟫ - ⟪weights, features⟫
    |change| ≤ ‖edit‖ * ‖features‖ := by
```

**Idea of the proof.** The change is the inner product of the edit with the features, and an inner product is at most the product of the two lengths.

![Diagram, a schematic drawn from small numbers by the diagrams notebook of this page: the change of the output for 200 random edits against the length of the edit, all under one straight line.](weight-edit-bound.png)

> **Key takeaway.** A short edit cannot move an output far.

An edit at right angles to the features of every training input changes no training output, whatever it
does elsewhere. **Proved:**

**Theorem 2 (edits the data cannot see).**

```lean
theorem a_move_at_right_angles_to_the_data_features_changes_no_output_on_the_data
    {Data : Type*}
    (weights edit : Weights)
    (features : Data → Weights)
    (at_right_angles : ∀ point, ⟪edit, features point⟫ = 0) :
    ∀ point, ⟪weights + edit, features point⟫ = ⟪weights, features point⟫ := by
```

**Idea of the proof.** The change at a training input is the inner product of the edit with its features, which is zero.

![Diagram, a schematic drawn from small numbers by the diagrams notebook of this page: the change of the output at two training inputs, zero, and at two new inputs, not zero.](weight-edit-right-angles.png)

> **Key takeaway.** What an edit does away from the data is not fixed by the data.

## 2. The smallest edit that sets one output

To make the output at one input equal a chosen target, the shortest edit is the miss divided by the
squared length of that input's features, times the features. **Proved**, and it is the rank one update of
model editing (**recollected**):

**Theorem 3 (the smallest edit).**

```lean
theorem the_smallest_edit_that_sets_one_output_is_a_multiple_of_its_features
    (weights features : Weights)
    (features_not_zero : features ≠ 0)
    (target : ℝ) :
    let miss := target - ⟪weights, features⟫
    let edit := (miss / ‖features‖ ^ 2) • features
    ⟪weights + edit, features⟫ = target
      ∧ ‖edit‖ = |miss| / ‖features‖
      ∧ ∀ other_edit : Weights, ⟪weights + other_edit, features⟫ = target →
          ‖edit‖ ≤ ‖other_edit‖ := by
```

**Idea of the proof.** Any edit that reaches the target has the same inner product with the features; the shortest vector with a given inner product points along them.

![Diagram, a schematic drawn from small numbers by the diagrams notebook of this page: in the plane of two edits, the line of all edits that reach the target and the shortest one, at right angles to the line.](weight-edit-smallest.png)

> **Key takeaway.** The cheapest way to change one output is along its own features.

It does not stay where it was put. **Proved:** the output at any other input moves by the miss times the
overlap of the two feature vectors, over the squared length of the edited ones. That overlap is the kernel
of [The kernel](../../why-networks-obey-it/the-kernel/README.md).

**Theorem 4 (what it does elsewhere).**

```lean
theorem the_smallest_edit_moves_another_output_by_the_miss_times_the_overlap
    (weights features other_features : Weights)
    (target : ℝ) :
    let miss := target - ⟪weights, features⟫
    let edit := (miss / ‖features‖ ^ 2) • features
    ⟪weights + edit, other_features⟫ - ⟪weights, other_features⟫
      = miss * ⟪features, other_features⟫ / ‖features‖ ^ 2 := by
```

**Idea of the proof.** Put the edit of Theorem 3 into the inner product with the other features.

![Diagram, a schematic drawn from small numbers by the diagrams notebook of this page: two bars, the change of the output at the edited input and the change at another input whose features overlap.](weight-edit-elsewhere.png)

> **Key takeaway.** An edit spreads to the inputs the model treats as alike.

## 3. A row, a layer and the slope

One row of a matrix moves one coordinate of that layer's output and no other
(`replacing_one_row_moves_one_coordinate_and_no_other`). An edit of an earlier layer reaches the output
only through the layers after it, so their slope limit bounds it. **Proved:**

**Theorem 5 (an edit of an earlier layer).**

```lean
theorem editing_an_earlier_layer_changes_the_output_by_at_most_slope_times_edit_times_input
    {Hidden Next Outputs : Type*}
    [NormedAddCommGroup Hidden] [NormedSpace ℝ Hidden]
    [NormedAddCommGroup Next] [NormedSpace ℝ Next]
    [PseudoMetricSpace Outputs]
    {later_layers : Next → Outputs}
    {slope_limit : ℝ≥0}
    (later_layers_are_bounded : LipschitzWith slope_limit later_layers)
    (layer edit : Hidden →L[ℝ] Next)
    (hidden : Hidden) :
    dist (later_layers ((layer + edit) hidden)) (later_layers (layer hidden))
      ≤ slope_limit * (‖edit‖ * ‖hidden‖) := by
```

**Idea of the proof.** The edit moves the next hidden value by at most its size times the input, and the later layers stretch that by at most their slope limit.

![Diagram, a schematic drawn from small numbers by the diagrams notebook of this page: the change of the output against the bound for 200 random edits of an earlier layer, all under the line of equality.](weight-edit-earlier-layer.png)

> **Key takeaway.** The layers after an edit set how far it can reach the output.

An edit can also make the curve steeper. The slope limit grows by at most the length of the edit times
the slope limit of the features
(`an_edit_raises_the_slope_limit_by_at_most_its_length_times_that_of_the_features`), and a steeper curve
may pay a larger vertical error for the same nearest distance ([Slope](../../the-squiggly-line-theorem/slope/README.md)).

## 4. Measured

A network with two hidden layers of 64 tanh units, fitted to `sin(3x) + 0.3 sin(11x)` at 40 points of
`[-2, 2]` (training mean squared error 2e-5). **Measured**, one seed.

| Prediction | Outcome |
|---|---|
| E1. No change of the output exceeds its bound | held: 0 violations over 400 random edits |
| E2. One weight, one row and one direction of length 0.5 differ by a factor 2 or more | held: median largest change 0.163 (one weight, first layer), 0.021 (one row, second layer), 0.194 (a direction, first layer): a factor 9.2. The prediction asked for all three in the first layer; a row there is a single weight, so the notebook took the row from the second layer. In the first layer alone, one weight and a direction differ by only 1.2, so the factor comes from the change of layer |
| E3. The smallest edit that raises the output at 0.013 by 1 moves the output at distance 1 by less than 0.5 | **failed**: 0.69 |
| E4. The same edit held to leave the 40 training outputs alone reaches the target and is over 10 times longer | held: training outputs move at most 2.6e-13, and the edit is 1864 times longer |
| E5. The slope stays within its bound, and is larger after the edit of E4 | held: largest slope 6.7 before, 6.7 after the smallest edit, 62 after the edit that keeps the data |

![Left: the fitted curve before and after the smallest edit that raises the output at one input by 1; the whole curve lifts. Right: the edit that keeps every training output, which passes through the data and the target by swinging far between them.](two-edits.png)

*Measured, from the Graphs section of the notebook. On the left the edit is small and spreads over the
whole range. On the right every data point stays where it was and the curve pays with swings between them.*

![Box plot of the largest change of the output over the range for 100 random edits of length 0.5 to one weight, one row or a whole direction.](where-the-edit-lands.png)

*Measured, 100 random edits of each kind.*

So an edit can be local in the data or small in the weights, and on this network not both. The features
of the edited input lie almost wholly in the span of the features of the training inputs (the part outside
has length 0.0035), and only that part is free to use.

## What is not shown

- One small network on one curve. Nothing here is about language models, where editing is done on the
  matrices of a transformer. No theorem says how far an edit of an inner layer spreads over inputs; the
  obstacle is that the output is not linear in those weights.
- The smallest edit is shown for one output. For several outputs at once it is the pseudo-inverse, which is
  not proved here.

## Key takeaways

1. The last layer is linear, so its edits have exact costs.
2. The smallest edit of one output is along its features and moves other outputs by their overlap.
3. An edit that leaves the data alone can be very long: on the measured network 1864 times longer.

- **Theorem 1.** The change is at most the edit times the features.
- **Theorem 2.** An edit at right angles to the data features changes no data output.
- **Theorem 3.** The shortest edit for one target is along the features.
- **Theorem 4.** It moves another output by the miss times the overlap.
- **Theorem 5.** An earlier edit is bounded by the slope of the later layers.

## Our contributions

The facts are elementary linear algebra; the Lean proofs were written for this book.

- **Known.** The smallest change of a linear layer that sets one output is a rank one update along its features, and it moves other outputs by the kernel.
