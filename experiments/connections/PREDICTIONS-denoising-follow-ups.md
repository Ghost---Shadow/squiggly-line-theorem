# Predictions: the follow-ups to "Denoising a dataset with double descent"

Written on 18 Dec 2026 by the manager session, **before** the new sections 6 to 10 of the notebook
[`../../book/connection-to-double-descent/double-descent/denoising_double_descent.ipynb`](../../book/connection-to-double-descent/double-descent/denoising_double_descent.ipynb) exist, and committed before
they are run (the review of 18 Dec 2026 asked for this). The page is
[`denoising-with-double-descent.md`](../../book/connection-to-double-descent/denoising-with-double-descent/README.md)
and the Lean file is
[`LabelNoiseScores.lean`](../../book/connection-to-double-descent/double-descent/LabelNoiseScores.lean).

Each item is a **prediction** (it can fail), a **check of a proved statement** (it can fail only on
a bug or a broken hypothesis), or a **re-measurement** (a number of which a scratch value was seen
before; said so). A failed prediction is reported as failed and is not edited.

## The setting (as in the notebook's first cells)

`N = 20` training inputs uniform on `[-1, 1]`, target `0.8 sin(1.5 pi x)`. Three models by least
squares on wave features: **left** (9 features, every wave at height 1), **middle** (20, height 1),
**right** (513, wave `k` at height `1/k`). The left score is the **miss** `|y - left(x)|`. The right
score is the **bump** `|right(x) - (right(x - 0.04) + right(x + 0.04)) / 2|`. The 2001-point grid
`XT` is the test set. A model is **right** at a test input when it is within the tolerance `0.2`
of the test label.

**Two stories with the same labels** (sections 7 and 8). Training point 0 is the special point, at
an input `c` uniform in `[-0.8, 0.8]`. *Story A (wrong label):* the truth is the target and the
label of point 0 is shifted by `+1` or `-1`. *Story B (hard sample):* the truth is the target plus
a bump of the same sign and height 1 at `c`, `sign * cos^2(pi (t - c) / (2 w))` for
`|t - c| < w` and zero outside, with `w = min(0.08, 0.9 * (distance from c to the nearest other
training input))`; every label is correct. All other labels are noise-free in both stories.

## Section 6. Noise on every label (page section 3; the review follow-up)

As the notebook's section 3 (2 of 20 labels shifted, 2 points flagged, 2000 data sets), but every
label also gets noise `N(0, 0.2^2)`.

- **D6a (re-measurement).** A scratch check during the review gave about 26% and 59% for the left
  miss at shifts 0.4 and 1.0. The share of wrong labels the left miss catches is between 0.20 and
  0.35 at shift 0.4, and between 0.50 and 0.68 at shift 1.0.
- **D6b (prediction).** With noise on every label, the left miss and the right (`1/k`) bump catch
  shares within 10 points of each other, at both shifts.
- **D6c (prediction).** The middle model's bump stays within 5 points of chance (10%) at both
  shifts.

Checks of proved statements, on the noise-free setting with **one** shifted label (1000 data sets
per shift, shifts 0.4 and 1.0), with `H` the fitted-label matrix of the left model:

- **C6d.** `0 <= H[i, i] <= 1` for every point; `H[j, i]^2 <= H[i, i] (1 - H[i, i])` for every pair
  `j != i`; the leverages add up to 9 (all within `1e-9`).
- **C6e.** The miss vector moves by `shift * (1 - H[i, i])` at the shifted point and by
  `-shift * H[j, i]` elsewhere, before the absolute value (within `1e-9`).
- **C6f.** With `rho` the largest clean miss: whenever
  `2 rho < |shift| ((1 - H[i, i]) - |H[j, i]|)` for every `j != i`, the shifted point has the
  largest miss. Zero exceptions. Print in how many data sets the condition holds (no prediction).

## Section 7. The same labels (page, "Hard sample or wrong label?")

- **C7a (check of a proved statement).** In 200 data sets, the training labels of story A and of
  story B are equal exactly, and the three fitted models agree on `XT` to within `1e-9` (the
  right and left) and exactly in their inputs (the same arrays go into `fit`).

## Section 8. Test samples and the three models (page, "At-risk test samples")

1000 data sets; in each, both stories; test labels are the truth of the story on `XT`, no noise.

- **C8a (check of a proved statement).** At every test input outside the bump (`|t - c| >= w`),
  the at-risk status (left right, right right, middle not) is the same in both stories.
- **C8b (check of a proved statement).** No test input is at risk where
  `|left - right| > 0.4`; and at every such input at most one of left and right is right. Both
  stories.
- **P8c (prediction).** At-risk test inputs do not point at the special point, in either story:
  the share of test inputs within the bump (`|t - c| < w`) that are at risk is below 5% in story A
  and below 5% in story B (pooled over the data sets).
- **P8d (prediction, the deciding rule).** A pool of 200 held-out inputs uniform on `[-1, 1]`,
  labelled with the truth of the story plus noise `N(0, 0.2^2)`. Take the `m` held-out inputs
  nearest to `c`. Each one *sides with the left model* if `|left - label| < |right - label|`, else
  with the right. Call the special point a **wrong label** if most side with the left, a **hard
  sample** otherwise (`m` odd). With `m = 5` the call is correct in at least 80% of the data sets
  in story A and in at least 80% in story B.
- **P8e (prediction).** With `m = 1` the call is correct in at least 65% in each story, and `m = 5`
  is at least as good as `m = 1` in each story.

## Section 9. A slope limit as the thing from outside (page, "Hard sample or wrong label?")

The target has slope limit `L = 0.8 * 1.5 * pi` (about 3.77). The rule flags a pair of training
points when `|y_i - y_j| > L |x_i - x_j| + 2 * 0.05`. 1000 data sets per setting.

- **C9a (check of a proved statement).** In story A (also with two shifted labels as in
  `damaged`), every flagged pair contains a shifted label. Zero exceptions.
- **P9b (prediction).** With two labels shifted by 1.0, at least 70% of the shifted labels are in
  some flagged pair. With a shift of 0.4, between 40% and 90%.
- **P9c (prediction).** In story B the rule flags the hard sample (some flagged pair contains
  point 0) in at least 70% of the data sets, although its label is correct: the assumption of a
  slope limit is what does the work, and it is false there.

## Section 10. Distillation (the proposal, "Noise and the double descent curve")

Noise `N(0, 0.2^2)` on every label, 300 data sets, 400 fresh inputs evenly spaced on `[-1, 1]`.
The teacher is the right model. A **small student** is a 9-feature least squares fit (height 1); a
**big student** has the right model's 513 features.

- **C10a (check of a proved statement).** The small student trained on the teacher's answers at
  the 20 training inputs equals the left model trained on the noisy labels (within `1e-6` on `XT`).
- **C10b (check of a proved statement).** With the left model as the teacher, the small student
  trained on its answers at the training inputs equals the left model (within `1e-6`).
- **C10c (check of a proved statement).** At the fresh inputs, the sum of squares of the small
  student's fitted values of the teacher's noise response is at most the sum of squares of that
  noise response, in every data set. (The noise response is the teacher fitted to the noisy labels
  minus the teacher fitted to the clean labels.)
- **P10d (prediction).** The small student trained on the teacher's answers at the 400 fresh
  inputs has a lower median test error than the left model trained on the noisy labels.
- **P10e (prediction).** That small student has a higher median test error than its teacher.
- **P10f (prediction).** The big student trained on the teacher's answers at the 400 fresh inputs
  has a median test error within 10% of the teacher's: it copies the teacher, noise included.

Printed with no prediction: the median test error of each of the five models; the median share of
the teacher's noise response (sum of squares at the fresh inputs) that the small student keeps.
