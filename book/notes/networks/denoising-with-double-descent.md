# Denoising a dataset with double descent

**Proofs:** [`LabelNoiseScores.lean`](../../../lean/SquigglyLine/Networks/LabelNoiseScores.lean), with [`DoubleDescentNoise.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentNoise.lean) and [`DoubleDescentSides.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentSides.lean).
**Experiments:** [`denoising_double_descent.ipynb`](../../../experiments/connections/denoising_double_descent.ipynb), with the predictions of its later sections committed first in [`PREDICTIONS-denoising-follow-ups.md`](../../../experiments/connections/PREDICTIONS-denoising-follow-ups.md).

> The peak of the double descent curve says that there is noise in the labels and, when the
> amplification is known, roughly how much. It does not say which labels are wrong. The
> models on either side of the peak point at suspicious labels. No score of the labels alone
> can tell a wrong label from a correct label on a sharp curve, because the two give the
> same labels. A few held-out labels near the point can.

**How to read this page.** Sections 1 and 2 read the peak. Section 3 finds suspicious
labels, with the scores as theorems. Section 4 is the limit: wrong label or hard sample.
Section 5 is what test samples and the three models add, and Section 6 is distillation.
Section 7 is a recipe. Each measured table says how many data sets it has.

**Where this comes from.** The author's asks in the
[proposal of 15 Dec 2026](../../proposals/proposal-20261215.md#noise-and-the-double-descent-curve):
formalize this page, separate a wrong label from a hard sample, use the at-risk test
samples, and say when a distilled student gets the clean model.

**Prerequisites.** [Double descent, as the travel peak](double-descent.md) and
[Noise on the double descent curve](noise-on-double-descent.md). The words *travel*,
*strength* and *pattern* are in [Preliminaries](../../preliminaries.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recalled** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

**Setting.** 20 training points on the curve `0.8 sin(1.5πx)`. The model is a sum of sine and cosine
waves, fitted by least squares. A **noisy** label is one with a random error added to it. We look at
three sizes:

| name | parameters | what it does with a wrong label |
|---|---|---|
| **left** | 9, fewer than the points | cannot follow it, so misses it |
| **middle** | 20, as many as the points | follows it, and swings wildly |
| **right** | 513, many more than the points | follows it with a small bump, if wave `k` has height `1/k` |

![Three fits to the same 20 labels, two of them wrong and ringed. Left, 9 parameters: a smooth curve that passes far from the wrong labels. Middle, 20 parameters: a curve through every label that swings out of the frame. Right, 513 parameters with wave k at height 1/k: nearly the true curve, with a sharp bump up to each wrong label.](../../figures/denoising-three-models.png)

## 1. What the height of the peak means

Least squares is **linear in the labels**: the fit of "clean labels plus noise" is the fit of the clean
labels plus the fit of the noise alone (**proved**,
`prediction_from_noisy_labels_is_clean_prediction_plus_recorded_noise`). So the noise has its own share of the curve.

If every label has independent noise of variance `σ²`, the noise adds to the test error, on average,

```
noise part of the test error  =  σ² × A
```

(**proved**, `expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`;
the page is [Noise on the double descent curve](noise-on-double-descent.md)). The
**amplification** `A` is computed from the training inputs and the features, with no labels:

```python
F = features(x, p)              # one row per training point
T = features(fresh_x, p)        # one row per test point
M = T @ np.linalg.pinv(F)       # labels -> predictions on the test points
A = np.mean(np.sum(M ** 2, axis=1))
```

At the threshold `A` is huge, because the weakest strength is smallest there
([Theorem 1](double-descent.md#theorem-1-the-weakest-strength-dips-at-the-threshold)).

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
([double descent, "Without noise"](double-descent.md#without-noise)).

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
      = (score_matrix *ᵥ labels) point + shift * score_matrix point wrong_point := by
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
    0 ≤ fitted_label_matrix point point ∧ fitted_label_matrix point point ≤ 1 := by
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
    fitted_label_matrix other_point wrong_point ^ 2 ≤ leverage * (1 - leverage) := by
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

<!--M6-->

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
**hard sample**). Separating the two is a well-known problem (**recalled**).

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
      sharp_curve (input_of wrong_point) = true_curve (input_of wrong_point) + shift
        ∧ (∀ input, input ≠ input_of wrong_point → sharp_curve input = true_curve input)
        ∧ (fun point => sharp_curve (input_of point))
            = SHIFT_ONE_LABEL (fun point => true_curve (input_of point)) wrong_point shift := by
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
      (∀ input, input ≠ input_of wrong_point → sharp_curve input = true_curve input)
        ∧ score (fun point => sharp_curve (input_of point))
            = score (SHIFT_ONE_LABEL (fun point => true_curve (input_of point))
                wrong_point shift) := by
```

![Two panels with the same 20 training labels, one of them ringed. Story A: the true curve is smooth and the ringed label sits far off it, so the label is wrong. Story B: the true curve has a sharp bump that passes through the ringed label, so the label is right. In each panel a few held-out labels near the ringed point lie on that story's curve: near the smooth curve in story A, up on the bump in story B.](../../figures/denoising-same-labels-diagram.png)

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
        |true_curve input - true_curve other_input| ≤ slope_limit * |input - other_input|)
    (input other_input label other_label tolerance : ℝ)
    (labels_are_too_far_apart :
      slope_limit * |input - other_input| + 2 * tolerance < |label - other_label|) :
    tolerance < |label - true_curve input|
      ∨ tolerance < |other_label - true_curve other_input| := by
```

This is "assume the curve is smooth" with its price written down. Under the assumption a
flagged pair holds a wrong label for certain. If the assumption is false, as it is for a
hard sample, the rule flags the hard sample too.

<!--M9-->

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
    {left_prediction middle_prediction right_prediction test_label tolerance : ℝ}
    (sample_is_at_risk :
      IS_AT_RISK left_prediction middle_prediction right_prediction test_label tolerance) :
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
    (left_prediction middle_prediction right_prediction truth bump tolerance : ℝ)
    (test_input_is_outside_the_bump : bump = 0) :
    IS_AT_RISK left_prediction middle_prediction right_prediction truth tolerance
      ↔ IS_AT_RISK left_prediction middle_prediction right_prediction (truth + bump)
          tolerance := by
```

```lean
theorem no_model_is_right_in_both_stories_inside_the_bump
    (prediction truth bump tolerance : ℝ)
    (bump_is_tall : 2 * tolerance < |bump|) :
    ¬ (|prediction - truth| ≤ tolerance ∧ |prediction - (truth + bump)| ≤ tolerance) := by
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

<!--M8-->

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
    (teacher_fits_every_label : ∀ point, teacher (input_of point) = noisy_labels point)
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
    (student_can_fit_what_the_teacher_fits : student_matrix * teacher_matrix = teacher_matrix)
    (labels : Points → ℝ) :
    student_matrix *ᵥ (teacher_matrix *ᵥ labels) = teacher_matrix *ᵥ labels := by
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
    (fitting_twice_is_fitting_once_here : student_matrix * student_matrix = student_matrix)
    (handed : Points → ℝ) :
    ∑ point, (student_matrix *ᵥ handed) point ^ 2 ≤ ∑ point, handed point ^ 2 := by
```

At fresh inputs the teacher's answer is its clean answer plus its response to the noise
(Section 1: the fit is linear in the labels). The student fits both. It can drop only the
part of the teacher's noise response that its own features cannot follow, such as the
narrow bumps of the right model. It cannot drop the rest, and it adds its own miss of the
teacher's clean curve.

**So the student gets the clean model only as far as the teacher has it.** Distillation
moves a model from one size to another. It is not a filter for label noise, except by the
student being too small to copy the teacher's bumps (**argued** from Theorems 15 to 17).

<!--M10-->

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
- At-risk test samples mark the middle model's swings, not the wrong labels.
- A distilled student is as clean as its teacher, not cleaner, apart from what it is too small to copy.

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
  **recalled**, not compared here). What this page adds is the reading of it on the double descent
  curve.

## Run it yourself

```bash
cd lean && lake build SquigglyLine.Networks.LabelNoiseScores
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=3600 experiments/connections/denoising_double_descent.ipynb
```
