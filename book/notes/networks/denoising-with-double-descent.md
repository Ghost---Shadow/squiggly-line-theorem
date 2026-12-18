# Denoising a dataset with double descent

**A draft.** The ask to formalize it is in
[the proposal](../../proposals/proposal-20261215.md#noise-and-the-double-descent-curve).
**Experiments:** [`denoising_double_descent.ipynb`](../../../experiments/connections/denoising_double_descent.ipynb).

> The peak of the double descent curve says that there is noise in the labels and, when the
> amplification is known, roughly how much.
> It does not say which labels are wrong. For that, look at the models on either side of the peak.

This page builds on [double descent, as the travel peak](double-descent.md). The words *travel*,
*strength* and *pattern* are in [Preliminaries](../../preliminaries.md).

**Markers.** **Measured** means the models were fitted in the notebook. **Algebra** means a short
calculation written here and not yet in Lean. **Open** means not known to us.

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
labels plus the fit of the noise alone (**algebra**). So the noise has its own share of the curve.

If every label has independent noise of variance `σ²`, the noise adds to the test error, on average,

```
noise part of the test error  =  σ² × A
```

where the **amplification** `A` is computed from the training inputs and the features, with no labels:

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

Neither needs a model to be trained again: each point takes a few predictions. 2 of 20 labels were
shifted, 2 points were flagged, over 2000 datasets. The other 18 labels are exactly on the true curve
here, unlike in sections 1 and 2; with noise on every label as well the scores catch fewer
([review of 18 Dec 2026](../review-2026-12-18.md)). Chance is 10% (**measured**):

| score | share of wrong labels caught, shift 0.4 | shift 1.0 |
|---|---|---|
| left and right together (add the two ranks) | **49%** | **69%** |
| left: miss | **49%** | **68%** |
| right, waves at `1/k`: bump | 46% | 66% |
| right, every wave at height 1: bump | 32% | 57% |
| middle: bump | 11% | 11% |

We had predicted that the flat waves would be at least 10 points worse than the `1/k` waves. That held
for the small shift and **failed** for the large one (9 points).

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

### Hard sample or wrong label?

Separating the two is a well-known problem (**recalled**). It is to be tackled after this page is
formalized.

The scores above cannot tell. They find points whose label is **surprising**, and a label can be surprising
because it is wrong, or because it is right and the true curve really does something sharp there.

No cleverer score of the training labels alone gets round this. Take a set of labels in which one is wrong. A different true curve,
with a sharp bump at that input, would give exactly the same labels with none of them wrong. The models
see only the labels, so they behave the same in both cases. Something from outside has to decide:

- **Label the same input again.** A real feature of the curve comes back; a one-off error usually does not.
- **Get one more point close by.** If it agrees with the surprising label, the curve is sharp there.
- **Assume the curve is smooth.** Then every surprise counts as noise, which is wrong for hard samples.

### Harm to other points

Other labelled points are something from outside. A sample that makes the model **worse on other
points** is likely noise: a real sharp feature helps with the points near it, a wrong label hurts them.

```
harm of sample i  =  error on held-out points with i  -  error without i
```

This test **refits a model** for each sample it tries. The author's aim is to use only three trained
models, with no retraining; that is the next section.

For this test the true curve gets a real sharp bump. One sample sits in it with a correct label (hard),
another has a label shifted by 1. Each score flags one point, over 1000 datasets with 40 held-out
points that are noisy themselves (**measured**):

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

So flag, then test the harm, then ask.

### At-risk test samples (the author's idea, not tested)

In the author's words: test samples which the left and right models got correctly but the middle model
did not are the "harmed" or "at-risk" samples. That is why all three models are needed.

Only the three trained models are used, and nothing is retrained:

```python
@torch.no_grad()
def at_risk_samples(left, middle, right, test_x, test_y, correct):
    """correct(prediction, y) -> bool tensor, e.g. the same class, or within a tolerance."""
    left_ok = correct(left(test_x), test_y)
    middle_ok = correct(middle(test_x), test_y)
    right_ok = correct(right(test_x), test_y)
    return left_ok & right_ok & ~middle_ok
```

**TODO (Fable):** figure out how to use the at-risk samples to separate noisy labels from hard
samples.

## 4. A recipe, and whether it helps

1. Fit a small model and a large one.
2. Score every point by the small model's miss.
3. Give the worst few to someone who can check the label.
4. Correct them and fit again.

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

## Summary

- The peak says there is noise: its height is the noise times an amplification set by the inputs,
  plus a part that is there even without noise (section 2).
- The left and right models point at suspicious labels. The middle one does not.
- A suspicious label may be wrong or only hard, so it has to be checked.
- How the three models together could separate the two is open.

## What is not shown

- Nothing on this page is in Lean. That the weakest strength is smallest at the threshold is proved
  ([`DoubleDescentShape.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentShape.lean)); that
  the test error peaks there is measured. The amplification formula, the scores and the recipe are
  not in Lean (**open**).
- Only one toy curve of one input, with waves, was tried. The left model does well here partly because
  9 parameters can follow this target; on data it cannot follow, hard points would be flagged along with
  noisy ones (**open**).
- Networks that learn their features were not tried (**open**).
- How many points to flag when the number of wrong labels is unknown (**open**).
- Finding wrong labels is well studied (leave-one-out, Cook's distance, "confident learning";
  **recalled**, not compared here). What this page adds is the reading of it on the double descent
  curve.
