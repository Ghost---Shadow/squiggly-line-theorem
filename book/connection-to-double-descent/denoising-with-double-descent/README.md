# Denoising a dataset with double descent

**Proofs:** [`LabelNoiseScores.lean`](../double-descent/LabelNoiseScores.lean), with [`DoubleDescentNoise.lean`](../double-descent/DoubleDescentNoise.lean) and [`DoubleDescentSides.lean`](../double-descent/DoubleDescentSides.lean).
**Experiments:** [`denoising_double_descent.ipynb`](../double-descent/denoising_double_descent.ipynb), with the predictions of its later sections committed first in [`PREDICTIONS-denoising-follow-ups.md`](PREDICTIONS-denoising-follow-ups.md); [`harm_at_the_tip.ipynb`](harm_at_the_tip.ipynb), with [its predictions](PREDICTIONS-harm-at-the-tip.md).

> **Why it matters.** A wrong label is invisible in the training error of a large model. The double
> descent curve can point at the suspects, and this page says how far that goes.
>
> **Where it fits.** An application of the previous pages on the peak to data cleaning. [Two labels, one
> input](../contradicting-labels/README.md) takes the simplest wrong label of all.

> The peak of the double descent curve says that there is noise in the labels and, when the
> amplification is known, roughly how much. It does not say which labels are wrong. The
> models on either side of the peak point at suspicious labels. No score of the labels alone
> can tell a wrong label from a correct label on a sharp curve, because the two give the
> same labels. A few held-out labels near the point can.

**How to read this page.** Sections 1 and 2 read the peak. Section 3 finds suspicious
labels, with the scores as theorems. Section 4 is the limit: wrong label or hard sample.
Section 5 is what test samples and the three models add, and Section 6 is distillation.
Section 7 is a recipe. Each measured table says how many data sets it has.

**Prerequisites.** [Double descent, as the travel peak](../double-descent-as-the-travel-peak/README.md) and
[Noise on the double descent curve](../noise-on-double-descent/README.md). The words *travel*,
*strength* and *pattern* are in [Preliminaries](../../front-and-back-matter/preliminaries/README.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

**Setting.** 20 training points on the curve `0.8 sin(1.5πx)`. The model is a sum of sine and cosine
waves, fitted by least squares. A **noisy** label is one with a random error added to it. We look at
three sizes:

| name | parameters | what it does with a wrong label |
|---|---|---|
| **left** | 9, fewer than the points | cannot follow it, so misses it |
| **middle** | 20, as many as the points | follows it, and swings wildly |
| **right** | 513, many more than the points | follows it with a small bump, if wave `k` has height `1/k` |

![Three fits to the same 20 labels, two of them wrong and ringed. Left, 9 parameters: a smooth curve that passes far from the wrong labels. Middle, 20 parameters: a curve through every label that swings out of the frame. Right, 513 parameters with wave k at height 1/k: nearly the true curve, with a sharp bump up to each wrong label.](../double-descent/denoising-three-models.png)

## 1. What the height of the peak means

Least squares is **linear in the labels**: the fit of "clean labels plus noise" is the fit of the clean
labels plus the fit of the noise alone (**proved**,
`prediction_from_noisy_labels_is_clean_prediction_plus_recorded_noise`). So the noise has its own share of the curve.

If every label has independent noise of variance `σ²`, the noise adds to the test error, on average,

```
noise part of the test error  =  σ² × A
```

(**proved**, `expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`;
the page is [Noise on the double descent curve](../noise-on-double-descent/README.md)). The
**amplification** `A` is computed from the training inputs and the features, with no labels:

```python
F = features(x, p)              # one row per training point
T = features(fresh_x, p)        # one row per test point
M = T @ np.linalg.pinv(F)       # labels -> predictions on the test points
A = np.mean(np.sum(M ** 2, axis=1))
```

At the threshold `A` is huge, because the weakest strength is smallest there
([Theorem 1](../double-descent-as-the-travel-peak/README.md#theorem-1-the-weakest-strength-dips-at-the-threshold)).

So the height of the peak is **noise times amplification**, not noise alone (**measured**, for one set
of inputs):

| | |
|---|---|
| amplification `A` | 4.9 million |
| average noise error over 4000 noise draws, divided by `σ² A` | 0.98 |

Two cautions about reading the noise level off the peak (**measured**):

- **`A` depends enormously on where the inputs are.** Over 300 sets of 20 inputs, `A` was 22 thousand
  at the 10th percentile and 23 trillion at the 90th. Peaks of different datasets cannot be compared
  without their `A`.
- **One dataset gives a rough figure.** The true `σ²` was 0.040. Read from one draw as
  "noise error divided by `A`", it was 0.002 at the 10th percentile and 0.10 at the 90th. The peak is
  mostly one weak pattern, so it hears the noise along one direction only. This figure also assumes
  that the noise part of the error is known on its own, which on real data it is not.

> **Key takeaway.** The peak is a noise meter with a very large and uneven gain.

## 2. What removing all the noise would gain

Median test error over 1000 datasets, noise of size 0.2 (**measured**):

| noisy labels | left (9) | middle (20) | from the noise alone, middle |
|---|---|---|---|
| none | 0.066 | 0.82 | 0 |
| 2 of 20 | 0.069 | about 3,300 | about 1,200 |
| all 20 | 0.094 | about 2,300,000 | about 2,100,000 |

The numbers are **mean squared errors**: the square of how far the fit is from the true curve,
averaged over fresh points. So 2,300,000 means the fit is off by about 1,500 (the square root) on a
curve that only runs from -0.8 to 0.8.

Two noisy labels are already enough for a huge peak. Without noise the peak does not vanish: it is
0.82 against 0.066, because no sum of these waves is exactly the target. On the right side the gain
from removing noise depends on the waves: with height `1/k` the error at 513 parameters goes from
0.073 to 0.039, and with every wave at height 1 it stays at 0.31
([double descent, "Without noise"](../double-descent-as-the-travel-peak/README.md#without-noise)).

## 3. Which labels are wrong

The middle model shows that there is noise, but its swings are placed by where the inputs sit, so they
do not point at the wrong label. The two other models do:

- **Left:** score a point by how far the model **misses** its label.
- **Right:** score a point by how far the curve **sticks out** there: the value at the point, against
  the average of the values a little to the left and right.

Neither needs a model to be trained again: each point takes a few predictions.

### The scores as theorems

Both scores are **linear in the labels** before the absolute value is taken: the miss is
`(1 − H) @ labels`, with `H` the matrix that turns labels into fitted labels, and the bump
is a fixed combination of three predictions, each linear in the labels.

#### Theorem 1 (a wrong label moves a linear score by the shift times one weight)

> If one label is shifted by `δ`, the score `S @ labels` at a point moves by `δ` times the
> entry of `S` at (that point, the wrong point) (**proved**).

```lean
theorem shifting_one_label_moves_each_linear_score_by_the_shift_times_its_weight
    (score_matrix : Matrix Points Points ℝ)
    (labels : Points → ℝ)
    (wrong_point : Points)
    (shift : ℝ)
    (point : Points) :
    (score_matrix *ᵥ SHIFT_ONE_LABEL labels wrong_point shift) point
      = (score_matrix *ᵥ labels) point
          + shift * score_matrix point wrong_point := by
```

#### Theorem 2 (when the wrong label has the largest score)

> Let the scores of the clean labels be at most `ρ` in size. If
> `|δ| × (|S[i, i]| − |S[j, i]|) > 2ρ`, the wrong point `i` scores higher than the point
> `j` (**proved**).

```lean
theorem shifted_label_has_the_largest_score_when_the_shift_is_large_enough
    (score_matrix : Matrix Points Points ℝ)
    (clean_labels : Points → ℝ)
    (wrong_point other_point : Points)
    (shift : ℝ)
    {clean_score_size : ℝ}
    (clean_scores_are_small :
      ∀ point, |(score_matrix *ᵥ clean_labels) point| ≤ clean_score_size)
    (shift_is_large_enough :
      2 * clean_score_size
        < |shift| * (|score_matrix wrong_point wrong_point|
            - |score_matrix other_point wrong_point|)) :
    let scores := score_matrix *ᵥ SHIFT_ONE_LABEL clean_labels wrong_point shift
    |scores other_point| < |scores wrong_point| := by
```

*In words:* a wrong label is found when its shift, seen through the score, stands out
from what the clean labels already score. The clean scores are not zero: the left model
misses the true curve too.

#### Theorems 3 to 6 (the left model's miss)

The entry `H[i, i]` is the **leverage** of point `i`: the share of its own label that the
fit takes.

> The leverage is between 0 and 1. The influence of a label on the fit at another point
> has a square of at most `leverage × (1 − leverage)`. The miss at a wrong label moves by
> `δ × (1 − leverage)`. A model that fits every label has no miss at all (all **proved**).

```lean
theorem leverage_is_between_zero_and_one
    (fitted_label_matrix : Matrix Points Points ℝ)
    (matrix_is_symmetric : fitted_label_matrixᵀ = fitted_label_matrix)
    (fitting_twice_is_fitting_once_here :
      fitted_label_matrix * fitted_label_matrix = fitted_label_matrix)
    (point : Points) :
    0 ≤ fitted_label_matrix point point
        ∧ fitted_label_matrix point point ≤ 1 := by
```

```lean
theorem influence_on_another_fit_is_at_most_root_of_leverage_times_one_minus_leverage
    (fitted_label_matrix : Matrix Points Points ℝ)
    (matrix_is_symmetric : fitted_label_matrixᵀ = fitted_label_matrix)
    (fitting_twice_is_fitting_once_here :
      fitted_label_matrix * fitted_label_matrix = fitted_label_matrix)
    {wrong_point other_point : Points}
    (points_differ : other_point ≠ wrong_point) :
    let leverage := fitted_label_matrix wrong_point wrong_point
    fitted_label_matrix other_point wrong_point ^ 2
        ≤ leverage * (1 - leverage) := by
```

```lean
theorem miss_of_a_shifted_label_moves_by_the_shift_times_one_minus_leverage
    (fitted_label_matrix : Matrix Points Points ℝ)
    (labels : Points → ℝ)
    (wrong_point : Points)
    (shift : ℝ) :
    let miss_matrix := 1 - fitted_label_matrix
    let leverage := fitted_label_matrix wrong_point wrong_point
    (miss_matrix *ᵥ SHIFT_ONE_LABEL labels wrong_point shift) wrong_point
      = (miss_matrix *ᵥ labels) wrong_point + shift * (1 - leverage) := by
```

```lean
theorem model_that_fits_every_label_has_no_miss_to_score
    (fitted_label_matrix : Matrix Points Points ℝ)
    (model_fits_every_label : fitted_label_matrix = 1)
    (labels : Points → ℝ) :
    let miss_matrix := 1 - fitted_label_matrix
    miss_matrix *ᵥ labels = 0 := by
```

The leverages add up to the number of features (**proved**,
`fitted_labels_of_least_squares_add_up_to_one_share_per_feature`), so the left model's
average leverage is `9 / 20`: a wrong label shows a little over half of its shift as miss.
The middle and the right model fit every label, have leverage 1, and so need another
score: the bump.

**Example (by hand).** Fit one constant to four labels. `H` has `1/4` in every entry, so
every leverage is `1/4`. Shift one label by 1: its miss moves by `1 − 1/4 = 0.75`, and
every other miss by `−0.25` (and `0.25² = 0.0625 ≤ 0.25 × 0.75`). By Theorem 2 the wrong
label has the largest miss when the clean misses are below `(0.75 − 0.25) / 2 = 0.25`.

### Measured

2 of 20 labels were shifted, 2 points were flagged, over 2000 datasets. The other 18
labels are exactly on the true curve here. Chance is 10% (**measured**):

| score | share of wrong labels caught, shift 0.4 | shift 1.0 |
|---|---|---|
| left and right together (add the two ranks) | **49%** | **69%** |
| left: miss | **49%** | **68%** |
| right, waves at `1/k`: bump | 46% | 66% |
| right, every wave at height 1: bump | 32% | 57% |
| middle: bump | 11% | 11% |

We had predicted that the flat waves would be at least 10 points worse than the `1/k` waves. That held
for the small shift and **failed** for the large one (9 points).

**With noise on every label.** The table above has 18 labels exactly on the true curve.
With noise of size 0.2 on every label as well, the scores catch fewer (**measured**, 2000
data sets, one seed; chance is 10%):

| score | shift 0.4 | shift 1.0 |
|---|---|---|
| left and right together | 28% | 59% |
| left: miss | 27% | 59% |
| right, waves at `1/k`: bump | 26% | 54% |
| middle: bump | 10% | 10% |

A shift of 0.4 is twice the noise, and only about a quarter of such labels are caught.
The order of the scores is the same as without noise. We had predicted that the left miss
and the right bump would stay within 10 points of each other, and that the middle bump
would stay at chance; both **held**.

![Bar chart of the share of wrong labels caught by each score, for shifts 0.4 and 1.0, with noise 0.2 on every label. Left miss, right bump and the two together are between 26% and 28% for the small shift and between 54% and 59% for the large one. The middle bump is at 10%, the chance level.](../double-descent/denoising-noise-on-every-label.png)

*Wrong labels caught when every label is noisy. Measured.*

The three statements of this section were also checked on the same data (checks of proved
statements, which cannot fail if the code is right): the leverage of every point lay between
0.14 and 1, and the largest-miss rule of Theorem 6 had no exception in the 152 and 323 data
sets where its condition held.

### In torch

Pseudocode for any three trained models, written for one input and one output:

```python
import torch

@torch.no_grad()                        # predictions only: nothing is trained again
def flag_labels_to_recheck(left, middle, right, x, y, k, step=0.04):
    """x, y: shape (n,). Each model maps inputs to predictions.
    Returns k suspicious points: wrong labels and hard samples, mixed."""
    # left cannot follow a wrong label, so it misses it
    left_miss = (y - left(x)).abs()
    # right follows it, so its curve sticks out there, compared with just either side
    here = right(x)
    before = right(x - step)
    after = right(x + step)
    neighbours = (before + after) / 2
    right_bump = (here - neighbours).abs()
    # middle is not used: its swings do not point at the wrong label

    rank = lambda score: score.argsort().argsort()      # puts the two scores on one scale
    return (rank(left_miss) + rank(right_bump)).topk(k).indices
```

`step` has to be smaller than the usual gap between inputs, or the neighbours' labels get into the
comparison. With many inputs the two neighbours would be `x - offset` and `x + offset` for small random
vectors `offset`, averaged over a few of them (**open**: not tried).

Adding the right model gains at most one point over the left model alone, so with a good small model
the one line `left_miss.topk(k)` does nearly as well.

## 4. Wrong label or hard sample?

<a id="hard-sample-or-wrong-label"></a>

The scores find points whose label is **surprising**. A label can be surprising because it
is wrong, or because it is right and the true curve really does something sharp there (a
**hard sample**). Separating the two is a well-known problem (**recollected**).

### Theorems 7 and 8 (the same labels)

> Take a true curve and shift one label. There is another curve, equal to the first at
> every other input and higher by the shift at that one input, whose correct labels are
> exactly the same. So whatever is computed from the training labels alone (a fitted
> model, a score, a flag) comes out the same in both cases (**proved**).

```lean
theorem a_wrong_label_and_a_sharp_curve_give_the_same_labels
    {Inputs Points : Type*} [DecidableEq Inputs] [DecidableEq Points]
    (true_curve : Inputs → ℝ)
    (input_of : Points → Inputs)
    (inputs_are_distinct : Function.Injective input_of)
    (wrong_point : Points)
    (shift : ℝ) :
    ∃ sharp_curve : Inputs → ℝ,
      sharp_curve (input_of wrong_point)
          = true_curve (input_of wrong_point) + shift
        ∧ (∀ input, input ≠ input_of wrong_point
            → sharp_curve input = true_curve input)
        ∧ (fun point => sharp_curve (input_of point))
            = SHIFT_ONE_LABEL (fun point => true_curve
                (input_of point)) wrong_point shift := by
```

```lean
theorem no_score_of_the_labels_alone_tells_a_wrong_label_from_a_sharp_curve
    {Inputs Points Result : Type*} [DecidableEq Inputs] [DecidableEq Points]
    (true_curve : Inputs → ℝ)
    (input_of : Points → Inputs)
    (inputs_are_distinct : Function.Injective input_of)
    (wrong_point : Points)
    (shift : ℝ)
    (score : (Points → ℝ) → Result) :
    ∃ sharp_curve : Inputs → ℝ,
      (∀ input, input ≠ input_of wrong_point
          → sharp_curve input = true_curve input)
        ∧ score (fun point => sharp_curve (input_of point))
            = score (SHIFT_ONE_LABEL (fun point => true_curve (input_of point))
                wrong_point shift) := by
```

![Two panels with the same 20 training labels, one of them ringed. Story A: the true curve is smooth and the ringed label sits far off it, so the label is wrong. Story B: the true curve has a sharp bump that passes through the ringed label, so the label is right. In each panel a few held-out labels near the ringed point lie on that story's curve: near the smooth curve in story A, up on the bump in story B.](../double-descent/denoising-same-labels-diagram.png)

No cleverer score gets round this. Something from outside the training labels has to
decide. Three such things, each with what it gives:

### Label the same input again (Theorem 9)

> If a second label of the same input is within the tolerance of the truth, and the two
> labels differ by more than twice the tolerance, the first label was off by more than the
> tolerance (**proved**).

```lean
theorem label_that_does_not_come_back_was_wrong
    (truth first_label second_label tolerance : ℝ)
    (second_is_nearly_right : |second_label - truth| ≤ tolerance)
    (labels_disagree : 2 * tolerance < |first_label - second_label|) :
    tolerance < |first_label - truth| := by
```

A real feature of the curve comes back on the second try. A one-off error usually does
not.

### Assume a slope limit (Theorem 10)

> If the true curve has slope limit `L`, and two labels differ by more than
> `L × (distance between their inputs) + 2 × tolerance`, at least one of them is off by
> more than the tolerance (**proved**).

```lean
theorem two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right
    (true_curve : ℝ → ℝ)
    {slope_limit : ℝ}
    (curve_is_gentle :
      ∀ input other_input,
        |true_curve input - true_curve other_input|
            ≤ slope_limit * |input - other_input|)
    (input other_input label other_label tolerance : ℝ)
    (labels_are_too_far_apart :
      slope_limit * |input - other_input| + 2 * tolerance
          < |label - other_label|) :
    tolerance < |label - true_curve input|
      ∨ tolerance < |other_label - true_curve other_input| := by
```

This is "assume the curve is smooth" with its price written down. Under the assumption a
flagged pair holds a wrong label for certain. If the assumption is false, as it is for a
hard sample, the rule flags the hard sample too.

**Measured** (1000 data sets, one seed; the slope limit is that of the smooth target,
about 3.77). The theorem had no exception in any flagged pair. With two labels shifted by
1.0, 99% of the shifted labels were in a flagged pair; with a shift of 0.4, 90%. We had
predicted at least 70%, and between 40% and 90%: both **held**. And the price is as the
theorem says: in the story with a real bump, where the slope limit is false (the steepest
slope there has median 53), the rule flagged the correct hard sample in 99% of the data
sets (predicted at least 70%: **held**). A slope limit finds surprising labels. It does
not say which of them are wrong.

### Other labelled points: harm

A sample that makes the model **worse on other points** is likely noise: a real sharp
feature helps with the points near it, a wrong label hurts them.

```
harm of sample i  =  error on held-out points with i  -  error without i
```

This test **refits a model** for each sample it tries. For it the true curve gets a real
sharp bump. One sample sits in it with a correct label (hard), another has a label shifted
by 1. Each score flags one point, over 1000 datasets with 40 held-out points that are
noisy themselves (**measured**):

| score | flags the wrong label | flags the hard sample | flags another point |
|---|---|---|---|
| left: miss (no held-out points) | 68% | 4% | 28% |
| harm, left (9) | 47% | 10% | 43% |
| harm, middle (20) | 55% | 3% | 42% |
| harm, right (513, waves at `1/k`) | 69% | 4% | 27% |
| left miss picks 3, right harm picks 1 of them | **74%** | **3%** | 22% |

With 1000 clean held-out points, harm with the right model reaches 85% and flags the hard sample 1% of
the time.

- **Harm works, with enough held-out points.** It needs good ones to pull well ahead of the plain miss.
- **The middle model is not the best meter of harm** (55% against 69%), also when it is kept at the
  threshold by dropping a parameter along with the point (50%). Its error moves a lot whichever point is
  taken out.
- **Harm costs one refit per point tried.** Trying only the 3 points the left model misses most keeps it
  to 3 refits.
- **It is evidence, not proof.** A sample can harm other points and still be right, if no held-out point
  is near its feature.

We had predicted that the left model's miss would flag the hard sample at least 30% of the time. It
**failed**: 4%. So this bump is not very hard for these models, and harder cases are **open**.
The second prediction, that harm with the right model flags the wrong label more and the hard
sample less than the left miss does, held for the wrong label in all three settings (0.85, 0.73
and 0.69 against 0.68) and for the hard sample only with 1000 clean held-out points (0.01 against
0.04; with 40 held-out points both are 0.04). The third, that harm with the middle model separates
them worse than with the right model, held (0.58 against 0.85) (**measured**).

### Harm, taken apart (Theorems 18 to 20)

The author's ask of 18 Dec 2026: see what of harm can be proved that gives insight. Three
statements can, and they say what harm measures. It is not the label.

**Notation.** Fit the model without the sample. `missing` is what it still misses at each
held-out point: the held-out label minus the prediction. Put the sample in. `move` is how
far each held-out prediction moves. Then

```python
harm = np.sum((missing - move) ** 2) - np.sum(missing ** 2)     # below zero: the sample helps
```

For a fit that is linear in the labels the move has one more piece of structure
(**recollected**: the leave-one-out identity, for least squares and for the fit of smallest
weights; checked in the notebook):

```python
surprise = y[i] - model_without_i(x[i])      # how far the label is from what was expected
move     = weight * surprise                 # weight[t]: the sample's weight at held-out point t
reach    = np.sum(weight ** 2)               # how much of the held-out set the sample touches
asked    = np.sum(weight * missing)          # what the held-out points want from this sample
```

#### Theorem 18 (a sample helps exactly when its surprise is inside a window)

> Harm is a parabola in the surprise: `reach × surprise² − 2 × asked × surprise`. The sample
> helps exactly when its surprise is strictly between zero and twice the best surprise,
> `asked / reach` (**proved**).

```lean
theorem sample_helps_exactly_when_its_surprise_is_between_zero_and_twice_the_best_one
    (missing weight : HeldOut → ℝ)
    (surprise : ℝ)
    (some_held_out_point_is_within_reach : 0 < ∑ point, weight point ^ 2) :
    let reach := ∑ point, weight point ^ 2
    let asked := ∑ point, weight point * missing point
    let best_surprise := asked / reach
    let move : HeldOut → ℝ := fun point => surprise * weight point
    GET_HARM missing move < 0
        ↔ |surprise - best_surprise| < |best_surprise| := by
```

*Read aloud:* the held-out points ask for one particular surprise. A sample that delivers
it helps most. One that delivers up to twice as much still helps. One that delivers more
than twice as much, or any amount in the other direction, harms.

**Example (by hand).** Two held-out points. The model without the sample misses the first
by 0.6 (a real bump is there) and the second by nothing: `missing = (0.6, 0.0)`. The sample
has weight 0.5 at both: `weight = (0.5, 0.5)`. So `reach = 0.5`, `asked = 0.3`, the best
surprise is 0.6, and the window is from 0 to 1.2.

| the sample | surprise | harm `0.5 s² − 0.6 s` | |
|---|---|---|---|
| correct, in the bump | 1.0 | −0.10 | helps |
| the same, label shifted by +1 | 2.0 | +0.80 | harms |
| the same, label shifted by −1 | 0.0 | 0 | not seen |
| correct, at the tip of a narrower bump | 1.5 | +0.225 | harms |

![A parabola: harm to the held-out points against the surprise of one sample, for the by-hand example. It is below zero between surprise 0 and surprise 1.2, with its lowest point at the best surprise 0.6. Four samples are marked on it: the correct sample at surprise 1.0 (harm −0.10), the same with its label shifted by +1 at surprise 2.0 (harm +0.80), shifted by −1 at surprise 0 (harm 0), and a correct sample at the tip of a narrower bump at surprise 1.5 (harm +0.225).](harm-window-diagram.png)

*The by-hand example drawn. A sample helps when its surprise is inside the shaded window.
The label's being right or wrong does not appear in the picture: only where the surprise
lands.*

Three things can be read off the table.

- **A wrong label counts as harmful when its shift carries the surprise out of the
  window.** A shift that lands inside the window is counted as help, and one that cancels
  the surprise is not seen at all (`sample_that_is_no_surprise_does_no_harm_and_no_good`).
- **A correct label can count as harmful.** The last row is a correct sample. The model
  spreads its height over held-out points where the bump is lower, and overshoots. This
  happens when the bump is narrow next to the model's response, and it is why harm is
  evidence and not proof (**argued**; measured below, where it happened in a third of the
  data sets at most, not in most).
- **Harm depends on the model through the weights.** A model that responds over a wide
  stretch has a large reach and a small best surprise for a narrow bump. So the left model
  should count a correct hard sample as harmful more often than the right model does
  (**argued**; measured below).

#### Theorem 19 (more than half of the move must land on what was missing)

> Harm is the squared move minus twice the overlap of the move with what was missing. So a
> sample helps exactly when more than half of its move lands on what was missing, and harms
> exactly when less than half does (**proved**; no linearity is needed).

```lean
theorem sample_helps_exactly_when_more_than_half_its_move_lands_on_what_was_missing
    (missing move : HeldOut → ℝ) :
    let squared_move := ∑ point, move point ^ 2
    let overlap := ∑ point, move point * missing point
    let helps := GET_HARM missing move < 0
    let harms := 0 < GET_HARM missing move
    (helps ↔ squared_move / 2 < overlap) ∧ (harms
        ↔ overlap < squared_move / 2) := by
```

**Idea of the proof.** `(missing − move)² − missing² = move² − 2 × move × missing`, at
every held-out point. Add them up.

This is the statement behind Theorem 18, and it holds for any model, linear in its labels
or not. Neither statement mentions whether the label is right.

#### Theorem 20 (noise on the held-out labels)

> Measured against noisy held-out labels, the harm is the harm against the clean ones
> minus twice the overlap of the move with the noise (**proved**).

```lean
theorem noise_on_the_held_out_labels_changes_the_harm_by_twice_its_overlap_with_the_move
    (missing noise move : HeldOut → ℝ) :
    let noisy_missing : HeldOut → ℝ := fun point => missing point + noise point
    GET_HARM noisy_missing move
      = GET_HARM missing move - 2 * ∑ point, move point * noise point := by
```

**What follows for a wrong label on smooth ground.** Where nothing was missing, a label
shifted by `shift` harms by exactly `reach × shift²`
(`wrong_label_where_nothing_was_missing_harms_by_the_reach_times_the_shift_squared`,
**proved**). Noise of size `σ` on the held-out labels adds a random number of mean zero and
standard deviation `2σ × |shift| × √reach` (**argued** from Theorem 20 and the variance of
a weighted sum; checked in the notebook). So the wrong label stands out by

    |shift| × √reach / (2σ)     standard deviations.

The reach is a sum over the held-out points near the sample, so this grows as the root of
their number. That is the reason harm needed many good held-out points in the table above:
1000 clean ones gave 85%, 40 noisy ones 69%.

**Why the middle model is a poor meter of harm** (**argued**; measured below). The model
fitted without one sample has 19 points and 20 features. It is just past its own wall, and
its prediction at the left-out input is wild. So at the wall every sample is a surprise,
whether its label is wrong or not, and the surprise no longer tells them apart.

### Measured

300 data sets for each width of the bump, one seed. 20 training inputs; the truth is the
smooth target plus a bump of the given width. Sample 0 is a **hard sample** (a correct label
within 0.02 of the bump's centre), sample 1 has its **label shifted by 1**, and the other 18
are ordinary. Harm is measured on 1000 clean held-out points unless said otherwise. A sample
"counts as harmful" when its harm is above zero. The predictions were written before the run
([`PREDICTIONS-harm-of-a-sample.md`](PREDICTIONS-harm-of-a-sample.md)).

| | result | |
|---|---|---|
| The sign of the harm against the window of Theorem 18 (right model) | agree in 6000 of 6000 samples | check of a proved statement |
| Move = weight × surprise (the recollected identity) | gap below `1e-13` for left and right; `1.6e-5` for the middle model | check |
| Standard deviation of the harm under held-out noise, against `2σ |shift| √reach` | ratio between 0.97 and 1.04 in 20 of 20 data sets | check of the derived formula |
| Wrong label counts as harmful, right model, 1000 clean held-out points | 96% | predicted at least 90%: **held** |
| The same with 40 held-out points and noise 0.2 on them | 88% | predicted at least 85%: **held** |
| Hard sample helps, right model, bump width 0.08 | 81% | predicted at least 80%: **held** |
| Hard sample counts as harmful, left model against right, width 0.08 | 61% against 19% | predicted left above right: **held** |
| Hard sample counts as harmful, right model, width 0.01 | 32% | predicted at least 80%: **failed** |
| Median surprise of an ordinary sample: middle model against right | 0.89 against 0.038 (23 times) | predicted at least 5 times: **held** |

![Share of data sets in which the correct hard sample counts as harmful, against the width of the bump from 0.01 to 0.16, for two models. The right model goes from 0.32 at the narrowest bump down to 0.08 at the widest. The left model stays between 0.38 and 0.64.](harm-hard-sample-against-width.png)

*A correct hard sample counting as harmful, against the width of its bump. Measured, 300
data sets for each point, one seed.*

**The failed prediction.** We expected a narrow bump to make the right model count the
hard sample as harmful in most data sets. It did so in a third of them: 32%, 34%, 26%, 19%
and 8% for widths 0.01 to 0.16. The share does rise as the bump narrows, as argued above,
but it never passes one half. One reason is in the setting and was not thought of before
the run: the hard sample lies up to 0.02 from the centre of the bump, which is two widths
of the narrowest bump, so its label often carries little of the bump. Its median surprise
at width 0.01 was 0.31, against a median best surprise of 0.24, and that is inside the
window. That sample was then placed exactly at the tip.

**At the tip.** With the same seeds and data sets, and only sample 0 moved to the centre of the bump
([`harm_at_the_tip.ipynb`](harm_at_the_tip.ipynb), [predictions](PREDICTIONS-harm-at-the-tip.md) written
first), the right model counted the correct hard sample as harmful in 76%, 61%, 30%, 19% and 8% of
the data sets for widths 0.01 to 0.16 (**measured**, 300 data sets for each width, one seed). So the
placement was most of the reason: at width 0.01 the share more than doubles. The prediction of at
least 80% at width 0.01 still **failed**, at 76%. The other two, at most 20% at widths 0.08 and 0.16,
and no narrow width below its share with the jittered position, **held**.

![Share of data sets in which the correct hard sample counts as harmful against the width of the bump, for a sample at the tip of the bump and for a sample up to 0.02 from it. At width 0.01 the share is 0.76 at the tip and 0.32 off it; the two lines meet at width 0.08.](harm-hard-sample-at-the-tip.png)

*The hard sample at the tip and off it, right model. Measured, 300 data sets for each point, one seed.*

A second read with other random draws gave the same picture: 34% at width 0.01, and at
width 0.08 the hard sample counted as harmful in 15% (right model) and 59% (left model),
and the wrong label in 94%.

**So for the right model, harm separates the two cases in most data sets, but not all.**
At width 0.08 the wrong label counts as harmful in 96% and the hard sample in 19%. The
ordinary samples count as harmful in 14%, so "harm above zero" alone flags many good
samples; ranking by the size of the harm does better (the wrong label has the largest harm
of the 20 in 87% of the data sets, and in 72% with 40 noisy held-out points; one seed, and
no prediction was written for these two numbers).

![Box plots of the absolute surprise on a log scale for the left, middle and right model, each split into ordinary samples, the hard sample and the wrong label. For the left and right models the wrong label sits near 1 and the ordinary samples well below it. For the middle model the three boxes overlap, and single values reach above ten million.](harm-surprise-by-model.png)

*The surprise of each kind of sample, by model, at bump width 0.08. Measured.*

**The middle model as a meter of harm.** As argued, it cannot tell the samples apart. Its
median surprise is 0.89 for an ordinary sample, 1.03 for the hard sample and 1.01 for the
wrong label, and it counts 97% of the hard samples and 99% of the wrong labels as harmful.
The wrong label has its largest harm in 55% of the data sets, about the same as for the
left model (54%).

## 5. Test samples and the three models

<a id="at-risk-test-samples-the-authors-idea-not-tested"></a>

The author's idea: test samples which the left and right models got correctly but the
middle model did not are the "harmed" or **at-risk** samples. That is why all three models
are needed. Only the three trained models are used, and nothing is retrained:

```python
@torch.no_grad()
def at_risk_samples(left, middle, right, test_x, test_y, correct):
    """correct(prediction, y) -> bool tensor, e.g. the same class, or within a tolerance."""
    left_ok = correct(left(test_x), test_y)
    middle_ok = correct(middle(test_x), test_y)
    right_ok = correct(right(test_x), test_y)
    return left_ok & right_ok & ~middle_ok
```

The author's question was how to use these to separate noisy labels from hard samples.
What follows from the three models only:

### Theorems 11 and 12 (where at-risk samples can be)

> Two models that disagree by more than twice the tolerance cannot both be right. So an
> at-risk test sample is never where the left and the right model disagree by that much,
> and the middle model is away from both there (**proved**).

```lean
theorem models_that_disagree_by_more_than_twice_the_tolerance_cannot_both_be_right
    (left_prediction right_prediction test_label tolerance : ℝ)
    (models_disagree : 2 * tolerance < |left_prediction - right_prediction|) :
    ¬ (|left_prediction - test_label| ≤ tolerance
        ∧ |right_prediction - test_label| ≤ tolerance) := by
```

```lean
theorem at_risk_test_sample_is_never_where_left_and_right_disagree
    {left_prediction middle_prediction right_prediction test_label tolerance :
        ℝ}
    (sample_is_at_risk :
      IS_AT_RISK left_prediction middle_prediction right_prediction test_label
          tolerance) :
    |left_prediction - right_prediction| ≤ 2 * tolerance
      ∧ 0 < |middle_prediction - left_prediction|
      ∧ 0 < |middle_prediction - right_prediction| := by
```

A suspicious training label is exactly where left and right disagree: the right model
passes through the label, and the left model misses it. So **the at-risk samples and the
suspicious labels are in different places.** At-risk samples mark where the middle model
swings, which is set by where the inputs sit (Section 1).

### Theorems 13 and 14 (what a test label can decide)

Take the two stories of Theorem 7: the label is wrong on a smooth curve, or right on a
curve with a bump. The three models are the same in both.

> Away from the bump, a test sample is at risk in both stories or in neither. Inside the
> bump, where the two curves differ by more than twice the tolerance, no model is right in
> both stories (**proved**).

```lean
theorem at_risk_status_is_the_same_in_both_stories_away_from_the_bump
    (left_prediction middle_prediction right_prediction truth bump tolerance :
        ℝ)
    (test_input_is_outside_the_bump : bump = 0) :
    IS_AT_RISK left_prediction middle_prediction right_prediction truth
        tolerance
      ↔ IS_AT_RISK left_prediction middle_prediction right_prediction
          (truth + bump)
          tolerance := by
```

```lean
theorem no_model_is_right_in_both_stories_inside_the_bump
    (prediction truth bump tolerance : ℝ)
    (bump_is_tall : 2 * tolerance < |bump|) :
    ¬ (|prediction - truth| ≤ tolerance
        ∧ |prediction - (truth + bump)| ≤ tolerance) := by
```

So at-risk samples away from the point cannot separate the two stories: they are the same
samples. What can is a test label **near the suspicious point**, where left and right
disagree. There the label sides with one of them. If it sides with the left model, the
curve is smooth there and the training label was wrong. If it sides with the right model,
the curve really is sharp and the sample was hard. Call these the **deciding samples**.

```python
@torch.no_grad()
def wrong_label_or_hard_sample(left, right, near_x, near_y):
    """near_x, near_y: a few held-out points close to the flagged training input.
    Three trained models are enough; the middle one is not used and nothing is retrained."""
    sides_with_left = (left(near_x) - near_y).abs() < (right(near_x) - near_y).abs()
    return "wrong label" if sides_with_left.float().mean() > 0.5 else "hard sample"
```

**Measured** (1000 data sets, one seed; each data set in both stories: the special point
is a wrong label in story A and a hard sample in story B).

- Theorems 11 and 12 had no exception: outside the bump the at-risk status was the same in
  both stories in every data set, and no test input was at risk where left and right
  differed by more than 0.4.
- **At-risk inputs do not point at the special point, as predicted for story A and not for
  story B.** Within the bump, 0.07% of the test inputs were at risk in story A and 13.3% in
  story B. We had predicted below 5% in both: **failed** for story B. So a real bump does
  leave some at-risk inputs on itself. A wrong label leaves almost none.
- **The deciding rule works better with one nearest label than with five.** We had
  predicted at least 80% correct calls in each story from the five nearest held-out labels
  (noise 0.2 on them): it was 88% in story A and 66% in story B, **failed**. We had also
  predicted that five labels would be at least as good as one: with one label it was 94%
  and 73%, so five were worse by 6 and 7 points, **failed**. With three it was 90% and 71%.

![One data set: the left, middle and right fits over the inputs, with the true curve, and a black strip marking the test inputs that are at risk.](../double-descent/denoising-at-risk-map.png)

*One data set: the three fits, and the test inputs that are at risk. Measured.*

![Share of correct calls by the 1, 3 and 5 nearest held-out labels, for story A (wrong label) and story B (hard sample). Story A: 94%, 90%, 88%. Story B: 73%, 71%, 66%.](../double-descent/denoising-deciding-samples.png)

*Correct calls of the deciding rule, by the number of nearest held-out labels used.
Measured, 1000 data sets.*

A reason for the second failure, **argued** after the run and not tested: the bump is
narrow, so the second to fifth nearest held-out inputs are often outside it. There both
stories have the same truth, the left model is the better one, and those labels vote
"wrong label" whichever story is true. The rule is right about a hard sample in about
seven cases of ten at best here, so it is a hint and not a test.

> **Key takeaway.** At-risk samples say where the middle model is fragile. Deciding
> samples, where left and right disagree, say whether a surprising label is wrong or hard.

## 6. Distillation

A **student** is trained on a **teacher**'s answers instead of the labels. The question
from the proposal: when does the student get the clean model?

### Theorem 15 (a teacher that fits every label hands the noise back)

> If the teacher's answers at the training inputs are the noisy labels, training the
> student on them there is training it on the noisy labels (**proved**).

```lean
theorem student_of_a_teacher_that_fits_every_label_is_trained_on_the_noisy_labels
    {Inputs Points Model : Type*}
    (teacher : Inputs → ℝ)
    (input_of : Points → Inputs)
    (noisy_labels : Points → ℝ)
    (teacher_fits_every_label : ∀ point, teacher (input_of point)
        = noisy_labels point)
    (train : (Points → ℝ) → Model) :
    train (fun point => teacher (input_of point)) = train noisy_labels := by
```

The middle and the right model fit every label. So distilling from them **at the training
inputs** changes nothing. The claim needs either a teacher that does not fit every label,
or inputs the teacher was not trained on.

### Theorem 16 (a teacher that does not fit every label)

> At the training inputs, a student that can fit whatever the teacher fits returns the
> teacher's fitted labels unchanged, fitted noise included (**proved**).

```lean
theorem student_with_the_teachers_features_copies_the_teacher_at_the_training_inputs
    (teacher_matrix student_matrix : Matrix Points Points ℝ)
    (student_can_fit_what_the_teacher_fits : student_matrix * teacher_matrix
        = teacher_matrix)
    (labels : Points → ℝ) :
    student_matrix *ᵥ (teacher_matrix *ᵥ labels)
        = teacher_matrix *ᵥ labels := by
```

So with the left model as the teacher, a student at least as large is the left model
again. Whatever denoising there is was done by the teacher being small.

### Theorem 17 (fresh inputs)

> A least squares student's fitted values never have a larger sum of squares than what it
> was trained on. In particular its share of the teacher's noise is at most the teacher's
> noise at the inputs it was trained on (**proved**).

```lean
theorem student_fit_never_holds_more_than_it_was_handed
    (student_matrix : Matrix Points Points ℝ)
    (matrix_is_symmetric : student_matrixᵀ = student_matrix)
    (fitting_twice_is_fitting_once_here : student_matrix * student_matrix
        = student_matrix)
    (handed : Points → ℝ) :
    ∑ point, (student_matrix *ᵥ handed) point ^ 2
        ≤ ∑ point, handed point ^ 2 := by
```

At fresh inputs the teacher's answer is its clean answer plus its response to the noise
(Section 1: the fit is linear in the labels). The student fits both. It can drop only the
part of the teacher's noise response that its own features cannot follow, such as the
narrow bumps of the right model. It cannot drop the rest, and it adds its own miss of the
teacher's clean curve.

**So the student gets the clean model only as far as the teacher has it.** Distillation
moves a model from one size to another. It is not a filter for label noise, except by the
student being too small to copy the teacher's bumps (**argued** from Theorems 15 to 17).

**Measured** (300 data sets, noise 0.2 on every label, 400 fresh inputs, one seed; the
teacher is the right model, the small student has 9 features).

- Theorems 15 and 16 held to rounding: the small student taught at the training inputs is
  the left model trained on the noisy labels (largest gap `3e-14`).
- Theorem 17: at the fresh inputs the small student kept at most 95% of the teacher's
  response to the noise, and 64% in the median data set. It never kept more than all of it.
- Median test error: small student taught at fresh inputs 0.066, left model trained on the
  noisy labels 0.092, teacher 0.069. We had predicted that the student would beat the left
  model (**held**) and would be worse than its teacher (**failed**: it was a little
  better, 0.066 against 0.069).
- A student with the teacher's own features copied the teacher (0.0687 for both).

![Box plots of the test error of four models over 300 data sets: the left model trained on noisy labels, the right model as teacher, a small student of the teacher taught at fresh inputs, and a big student. The small student and the teacher are close, both below the left model.](../double-descent/denoising-distillation.png)

*Test error of a teacher, two students and the left model. Measured.*

So the failed prediction corrects the paragraph above in one place. A small student taught
at fresh inputs was not worse than its teacher here: it dropped about a third of the
teacher's noise response and lost less than that by missing the teacher's clean curve. The
gain is small (0.003 in the median, one seed), and it is the "too small to copy the bumps"
effect, not a filter. Taught at the training inputs, the same student gets nothing: it is
the left model.

## 7. A recipe, and whether it helps

1. Fit a small model and a large one.
2. Score every point by the small model's miss.
3. Give the worst few to someone who can check the label. If a few held-out labels near a
   flagged point are at hand, let them decide between "wrong" and "hard" first (Section 5).
4. Correct the wrong ones and fit again.

With 2 labels wrong by 1.0, median test error of the right model over 1000 datasets (**measured**; the
check is simulated by putting the true value back):

| labels rechecked | median test error |
|---|---|
| none | 0.113 |
| 2 random points | 0.105 |
| **2 flagged points** | **0.074** |
| both wrong labels (the best possible) | 0.039 |

> **Key takeaway.** A flag is a reason to look again, not proof. Recheck flagged labels; do not just
> delete the points.

## Key takeaways

- The peak says there is noise: its height is the noise times an amplification set by the inputs,
  plus a part that is there even without noise (Section 2).
- The left and right models point at suspicious labels. The middle one does not.
- A suspicious label may be wrong or only hard, and no score of the training labels can say which.
- A held-out label near the point, a second label of the same input, or an assumed slope limit can.
  The nearest held-out label called a wrong label right in 94% and a hard sample in 73%: a hint, not a test.
- Harm reads where a sample's pull lands, not whether its label is right (Theorems 18 to 20). With the
  right model a wrong label counted as harmful in 96% of the data sets and a correct hard sample in 19%.
  The middle model counts nearly every sample as harmful.
- At-risk test samples mark the middle model's swings, not the wrong labels. A real bump leaves some
  at-risk inputs on itself (13%), a wrong label almost none.
- A distilled student is as clean as its teacher, not cleaner, apart from what it is too small to copy.
  That part was small here: test error 0.066 against the teacher's 0.069.

## What is not shown

- The theorems are for least squares, where every fit is linear in the labels. For a trained
  network the scores are not linear in the labels (**open**).
- Theorem 2 is a sufficient condition. It says nothing about how often it holds; the notebook
  counts that.
- Only one toy curve of one input, with waves, was tried. The left model does well here partly because
  9 parameters can follow this target; on data it cannot follow, hard points would be flagged along with
  noisy ones (**open**).
- The deciding rule needs held-out labels close to the flagged input. In many dimensions "close" is
  rare (**open**).
- Networks that learn their features were not tried (**open**).
- How many points to flag when the number of wrong labels is unknown (**open**).
- Finding wrong labels is well studied (leave-one-out, Cook's distance, "confident learning";
  **recollected**, not compared here). What this page adds is the reading of it on the double descent
  curve.

## Run it yourself

```bash
cd book && lake build «connection-to-double-descent».«double-descent».LabelNoiseScores
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=3600 book/connection-to-double-descent/double-descent/denoising_double_descent.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/denoising-with-double-descent/harm_of_a_sample.ipynb   # the harm section, about a minute
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/denoising-with-double-descent/harm_at_the_tip.ipynb    # the hard sample at the tip, about two minutes
```

## Our contributions

The failed predictions and the measurements on this page are original; finding wrong labels is well studied.

- **Negative result.** The prediction that the large model counts a correct hard sample on a narrow bump as harmful in at least 80% of data sets failed: it was 32%. **failed**.
- **Negative result.** With the correct sample exactly at the tip of a bump of width 0.01, the large model counted it as harmful in 76% of 300 data sets (one seed), still short of the 80% predicted. **failed**.
- **Negative result.** The prediction that five held-out labels decide between a wrong label and a hard sample at least as well as one failed: five were worse by 6 and 7 points. **failed**.
- **Negative result.** The prediction that a small student distilled from the large model would be worse than its teacher failed: its median test error was 0.066 against 0.069 (one seed). **failed**.
- **New measurement.** With 2 labels of 20 wrong by 1.0, rechecking the 2 points that the small model misses most lowers the median test error of the large model from 0.113 to 0.074; 2 random points give 0.105 (1000 data sets). **measured**.
- **New proof in Lean.** A wrong label and a correct label on a sharp curve give the same data; the proofs checked by Lean (`no_score_of_the_labels_alone_tells_a_wrong_label_from_a_sharp_curve`, `two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`) were written for this book. **proved**.
- **Known.** Leave-one-out residuals, Cook's distance, confident learning, influence of a sample on held-out loss, and distillation.
