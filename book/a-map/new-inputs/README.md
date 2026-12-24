# New inputs

**In the repository:** the proofs and the notes of the parts that this page maps sit in the folders of the parts named in the contents.
**You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md) and [The kernel](../../why-networks-obey-it/the-kernel/README.md).
**The proofs, one by one:** the chapters [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md) to [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md).

The words fit, travel and kernel are drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** The question that matters in practice is what a fitted model does at an input it
> has never seen.
>
> **Where it fits.** The last map page, about test behaviour. [Insights: what the proofs have in
> common](../insights/README.md) draws the threads together.

## The idea

So far the book has asked how a model comes to fit its training data.
The question that matters in practice is what the fitted model does at
an input it has never seen.

For a model with a fixed kernel, the tools built for networks answer a good deal
of it. Three ideas do the work.

- Gradient descent reaches the **nearest** fit (the chapter [One factor, again and again](../one-factor/README.md)).
- A fit near the start is **tame** everywhere (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)).
- What happens at a new input goes through the **kernel** between that
  input and the data.

## What follows

| Known puzzle | In the terms of this book | Proof |
|---|---|---|
| Models of different designs end up alike. | Two models with the same kernel give the same answer at a test point after every step, whatever their weights. | [`SameKernel`](../../connection-to-similarity-and-counting/same-kernel/SameKernel.lean) |
| Regularise more and you underfit, less and you overfit. | The expected squared error at a new input is bias squared plus variance. A floor under every strength raises the first and lowers the second. | [`BiasVariance`](../../connection-to-double-descent/noise-on-double-descent/BiasVariance.lean) |
| Fitting noisy labels exactly is often harmless in a big model. | Spare features take over the noise. With junk features of strength `junk_strength`, the damage at a new input is capped by `1 / junk_strength`. | [`BenignOverfitting`](../../fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean) |
| Most weights can be pruned. | Pruning subtracts a kernel, which makes training slower and the fit farther. It costs nothing along directions where the dropped weights had no strength. | [`Pruning`](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Pruning.lean) |
| Fine-tune gently, or the model forgets. | A step on a new task changes the old errors only through the kernel between the two tasks, and by at most the new task's travel. | [`Forgetting`](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/Forgetting.lean) |
| A tiny change to an input can fool a model. | A function can keep its loss on the real data and still be one small step from any label, straight off the surface the data lies on. | [`Dimple`](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean) |
| A model with `m` weights memorises about `m` things. | A model linear in `m` weights fits arbitrary labels on at most `m` points. | [`Capacity`](../../connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean) |
| No learner is best on every problem. | With no pattern in the labels, any guess at an unseen input is right on half of all labellings. | [`Perceptron`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean) |

## Two of them, a little slower

**Benign overfitting.** A model with far more features than data points
fits its noisy labels exactly, and still predicts well. How? The nearest
fit spreads the noise over many spare features, each of which matters
very little at a new input. The more spare strength there is, the
smaller the damage. This is the right-hand side of the double descent
curve of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), where the test error comes back down.

**Measured**: the damage the noise does at a new input, against the strength
of the junk features. With junk in every direction it falls and stays under the
cap. With the junk taken out of the noise's own direction it stays flat, and
the cap is passed.

![Damage the noise does at a new input against junk strength, on log axes: measured with junk in every direction, the cap, and a control with no junk along the noise direction that stays flat and rises above the cap](noise-damage-and-junk.png)

**The dimple.** Picture the real data lying on a thin sheet inside a big
space. A model can be correct on the whole sheet and still have a small
dent just off it, where its answer is anything you like. The training
loss never visits the dent, so by the chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) the loss cannot see it. An
adversarial example is a step off the sheet into a dent. This is the
two distances of the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md) again: near in space, and not counted in the
loss.

![Diagram of the dimple, a schematic drawn by a script from the chapter's numbers: on the left a data point 0.990 above the model on the sheet, on the right a cross-section through it where a model of slope 8 off the sheet reaches the label after a step of 0.124, with the nearest distance 0.123 and a circle of the lower bound 0.109.](../../connection-to-the-shape-of-a-network/the-lift/diagram-dimple-step.png)

*Diagram of the dimple with slope 8 and vertical error 0.990, drawn from
those numbers by `book/connection-to-the-shape-of-a-network/the-lift/diagrams.ipynb`; it is a schematic, not a
measurement, and the position of the data point is chosen for the picture.
Look at the two sizes: the loss sees the long red arrow on the left, while on
the right the label is only 0.124 away, straight off the sheet.*

## The honest limit

Why do real networks do well on new inputs? The repository's wishlist
lists that under "nobody knows yet". What is proved here is what a fit
does **given** a fixed kernel. Which kernel a real network ends up with,
after its features have moved, is the part that would explain
generalisation, and it is not here.

## Run it yourself

[`new_inputs.ipynb`](new_inputs.ipynb) runs one
experiment for each row of the table, on models that are linear in their
weights. Run it with
`jupyter nbconvert --to notebook --execute --inplace book/a-map/new-inputs/new_inputs.ipynb`.
It is evidence, not a proof. A number is called **measured** only if it came
from running a model. Seven checks restate an identity or a definition (listed
at the end); the notebook prints them as `[by construction, cannot fail]`, and
they are no evidence. The notebook prints 27 `[PASS]` lines.

- **Same kernel.** A model with 15 weights and one with 150, equal kernel and
  test row: their answers at a new input differ by at most `6e-16` over 400
  steps, and a model with a different kernel parts from them by 0.71.
- **Bias and variance.** From 200 000 real fits to redrawn noise, at 16 floors,
  the measured mean squared error matches the formula's bias squared plus
  variance to 0.7 percent. From floor 0 to the largest floor the measured bias
  squared rises from 0 to `1.0e-2` and the measured variance falls from
  `2.4e-2` to `1.3e-9`, with no step of the wrong sign. The formula gives
  `1.0e-2` and `1.3e-9` at the largest floor. The lowest measured error is at
  an in-between floor, `3.7e-4`.
- **Benign overfitting.** The nearest fit is exact, and the damage equals
  overlap over `noise_strength + junk_strength`. It stays under the cap, at
  most 0.013 of it. Over the last four junk strengths it falls with log-log
  slope `-0.53`, not `-1`, because the new input's own junk features grow with
  the junk, and so does the cap. With no junk features at the new input the
  slope is `-1.00`. With no junk along the noise direction the damage stays at
  `5.2e-2` and passes the cap by a factor of 4.6.
- **Pruning.** The real runs follow `(1 - rate * strength) ** steps`. The whole
  model's share is never above the pruned model's (by construction, from the
  formula, not evidence). The fit is farther by
  1.118, 1.265 and 1.732 along three directions, equal to
  `sqrt((kept + dropped) / kept)`. With `rate * whole_strength = 1.9` the
  order flips in size: `-0.90` against `-0.52`.
- **Forgetting.** One step on the new task changes the old errors by the cross
  kernel formula to `4e-16`. With a zero cross kernel the old errors moved by
  at most `9e-15`. In the general case they moved 2.98, under the ceiling 6.44.
- **Dimple.** The nearest distance, found by numerical search, lies between the
  two bounds at all 24 pairs of data point and slope. At slope 8 the vertical
  error is 0.990 and the nearest distance 0.122, between the bounds 0.109 and
  0.124.
- **Capacity.** With 50 weights, random labels are fitted to `2e-12` or better
  at up to 50 points, and missed by at least `7.7e-3` at 51 points and `4.8` at
  80, in 20 seeds. With 50 weights of rank 30, 40 points are missed by at
  least 2.3.
- **No free lunch.** On the nine step labellings, which have a pattern, the
  nearest-input learner is right on 0.889 of the unseen inputs.

By construction, so not evidence: the whole model's share is at most the pruned
model's, and equal where the dropped weights have no strength; at height 0 the
dimpled model is the profile, so the loss is the same for every slope; the step
off the manifold reaches the label; with slope 0 no height changes the answer;
and over all 256 labellings each learner is right on exactly half of the unseen
inputs, and the mean squared error is `p ** 2 + 1`.

The cap in the benign overfitting row is loose here: the damage is a small
fraction of it. The experiment does not show the cap is tight.

## Check yourself

1. Two teams train different models that happen to have the same
   kernel, on the same data, with the same learning rate. Team A's
   model has ten times as many weights. Whose test predictions are
   better?
2. You fine-tune on a new task whose inputs have no overlap at all,
   through the kernel, with the old task's inputs. What happens to the
   old task?
3. A model linear in 50 weights is asked to fit random labels on 80
   points. Can it?

**Answers.** (1) Neither. They are the same at every step. (2) Nothing.
The old errors change only through the kernel between the two tasks,
and that is zero. (3) Not in general. It can fit arbitrary labels on at
most 50 points.

**Where it comes from** (recollected): benign overfitting [@bartlett2020benign], the number of points a linear model can fit [@cover1965geometrical], the dimpled manifold [@shamir2021dimpled] and no free lunch [@wolpert1996distinctions].

## Our contributions

Nothing new: this page is a map of known results on generalisation, stated for fixed kernels and linear models.

- **Known.** The bias and variance trade, benign overfitting and the limit on how many points a linear model can fit.
- **Known.** Pruning, forgetting and equal predictions read through the kernel, the dimple account of adversarial examples and the no free lunch theorem.

## Bibliography

- [@bartlett2020benign]
- [@cover1965geometrical]
- [@shamir2021dimpled]
- [@wolpert1996distinctions]

Previous: [Averages](../averages/README.md) · Next: [Travel](../../why-networks-obey-it/travel/README.md)
