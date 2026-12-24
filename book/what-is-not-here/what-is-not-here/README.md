# What is not here

**In the repository:**
[`book/what-is-not-here/wishlist/README.md`](../wishlist/README.md),
[`book/a-map/insights/README.md`](../../a-map/insights/README.md),
[`book/what-is-not-here/supporting-proofs/README.md`](../supporting-proofs/README.md).
**You need:** nothing, but it will mean more after the rest.

> **Why it matters.** A book of proofs should say where the proofs stop.
>
> **Where it fits.** The page that closes the argument by listing what it does not cover.

A book of proofs should end by saying where the proofs stop.

This map is **counted from the text**: for each chapter from [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) to [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) in the reading order it counts how often the labels **proved**, **measured**, **argued**, **open** and **recollected** appear. The counts are of labels in the text, not of theorems, and nothing was run or measured to get them.

![Stacked bars, one per chapter from “The theorem for sines” to “The dimpled manifold”, of how many times each of the five labels appears in that chapter's text; counts of labels, not of theorems](labels-by-chapter.png)

## The one missing piece

Nearly every proof about networks and training rests on the same assumption: a
model that is linear in its weights, which is the same as a fixed
kernel. The features do not change while the model trains.

Real networks are useful because their features **do** change. So what
is here is the bookkeeping of deep learning with one piece missing. The
bookkeeping is worth having. It says which effects need nothing more
than a fixed kernel to appear, and that list turned out to be long. But
it does not explain what a network gains by learning its features.

![Diagram of the map of the book, a schematic drawn by a notebook from the chapter's own lists, with illustrative box sizes and no counts: the seven parts covering the chapters “The theorem for sines” to “The dimpled manifold” above a dashed box for the one missing piece, features that change during training, and below it the three open questions and the four items measured, not proved.](../../fundamentals-bias-and-variance/bias-and-variance/diagram-map-of-what-is-not-here.png)

*Diagram of what the book covers and what it does not, drawn by the notebook [`diagrams.ipynb`](../../fundamentals-bias-and-variance/bias-and-variance/diagrams.ipynb) from the lists of this chapter; it is a schematic, and the sizes of the boxes are illustrative, not counts. The green boxes are what the book proves, the dashed red box is the piece that is missing, and the two lists below it are what the chapter names as open or only measured.*

## Three open questions about the theorem itself

1. **How squiggly is a random network?** The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) built a network with
   chosen weights whose reach halves with every layer. For random
   weights, how the reach depends on width, depth and the scale of the
   weights is not known here. This is all that is left of the
   "parameters" claim of the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md).
2. **Does training find the shift?** The chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md) proved that a small move
   of each input makes the fit exact. Whether gradient descent finds
   that move is open.
3. **What survives a moving kernel?** Each note in the repository says,
   for its own result, what is expected to carry over. None of that is
   proved.

## Measured, not proved

- The constant in "nearest distance is about `0.2974 / frequency`" for
  sines.
- The rate at which travel falls as parameters are added.
- That the test error peaks where the travel peaks.
- Every number about networks with random weights.

## How to keep reading

You have now seen every tool the repository uses: slope, nearness,
travel, the kernel and the lift, folds, and averages. The rest is those
six, applied.

- **Every result, by topic and by paper:**
  [`book/what-is-not-here/supporting-proofs/README.md`](../supporting-proofs/README.md). Pick a
  topic you know, read its note, then open its Lean file and read the
  statements.
- **What the proofs have in common:**
  [`book/a-map/insights/README.md`](../../a-map/insights/README.md).
- **What is not proved yet, and what is in the way:**
  [`book/what-is-not-here/wishlist/README.md`](../wishlist/README.md).
- **The full account of the experiments:**
  [`book/details-folds/RESOLUTION/README.md`](../../details-folds/RESOLUTION/README.md).

Good first files to read on your own, all short:
[`Counting.lean`](../../connection-to-similarity-and-counting/counting/Counting.lean),
[`SameKernel.lean`](../../connection-to-similarity-and-counting/same-kernel/SameKernel.lean),
[`Capacity.lean`](../../connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean)
and
[`SmallSteps.lean`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/SmallSteps.lean).

## If you find a mistake

A statement in Lean cannot be wrong in the sense of not following from
its givens. It can still say less than its plain-words summary claims,
or assume more than is reasonable. That is the kind of mistake to look
for, and reading statements closely is how to find it. If you find one,
open an issue on the repository.

## Run it yourself

The notebook counts the five labels in each chapter two ways, per line and with one regular expression over all the text, and checks that the totals agree. The totals over the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) to [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) were 220 proved, 188 measured, 80 argued, 79 open and 103 recollected on 24 Dec 2026. The check can catch a bug in one of the two counting methods. It cannot catch a wrong idea of what to count, or a label used loosely in the text, because both methods read the same files for the same string.

```
jupyter nbconvert --to notebook --execute --inplace book/what-is-not-here/what-is-not-here/what_is_not_here.ipynb
```

## Our contributions

Nothing new: this page is a map of where the proofs of the book stop.

## Bibliography

This page cites no outside source: what it counts is the text of this book.

Previous: [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md) · Next: [Glossary](../../front-and-back-matter/glossary/README.md)
