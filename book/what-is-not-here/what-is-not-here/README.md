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

## Preliminaries

You need these words first:

- **proved**, **measured**, **argued**, **recollected** and **open**, the five labels, from
  [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md);
- [the kernel](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength) and the features it is made from;
- [nearest distance](../../front-and-back-matter/preliminaries/README.md#nearest-distance-and-vertical-error) and [travel](../../front-and-back-matter/preliminaries/README.md#travel);
- double descent, the second fall of the test error as a model grows, from
  [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md).

## The one missing piece

Nearly every proof about networks and training rests on the same assumption: a
model that is linear in its weights, which is the same as a fixed
kernel. The features do not change while the model trains.

Real networks are useful because their features **do** change. So what
is here is the bookkeeping of deep learning with one piece missing. The
bookkeeping is worth having. It says which effects need nothing more
than a fixed kernel to appear, and that list turned out to be long. But
it does not explain what a network gains by learning its features.

What stands in the way: there is no general theory of feature learning to
formalise, only theories of special cases
([the wishlist](../wishlist/README.md)).

![Diagram of the map of the book, a schematic drawn by a notebook from the chapter's own lists, with illustrative box sizes and no counts: the seven parts covering the chapters “The theorem for sines” to “The dimpled manifold” above a dashed box for the one missing piece, features that change during training, and below it the three open questions and the four items measured, not proved.](../../fundamentals-bias-and-variance/bias-and-variance/diagram-map-of-what-is-not-here.png)

*Diagram of what the book covers and what it does not, drawn by the notebook [`diagrams.ipynb`](../../fundamentals-bias-and-variance/bias-and-variance/diagrams.ipynb) from the lists of this chapter; it is a schematic, and the sizes of the boxes are illustrative, not counts. The green boxes are what the book proves, the dashed red box is the piece that is missing, and the two lists below it are what the chapter names as open or only measured.*

## Three open questions about the theorem itself

1. **How squiggly is a random network?** The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) built a network with
   chosen weights whose reach halves with every layer. For random
   weights, how the reach depends on width, depth and the scale of the
   weights is not known here. This is all that is left of the
   "parameters" claim of the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md).
   What stands in the way: no formula is known for how often a random
   network turns. A statement has to name a law for the weights and speak of
   the chance of each set of kinks, and no theorem here does that for a deep
   network.
2. **Does training find the shift?** The chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md) proved that a small move
   of each input makes the fit exact. Whether gradient descent finds
   that move is open. What stands in the way: the theorem moves inputs, and
   gradient descent moves weights. Until a family of moves with parameters is
   chosen there is nothing to descend on, and the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md) gives a
   reason that a family continuous in the input cannot always be exact
   (**argued** there).
3. **What survives a moving kernel?** Each note in the repository says,
   for its own result, what is expected to carry over. None of that is
   proved. What stands in the way: the fixed-kernel proofs use the same
   features at every step, so with moving features their statements are not
   even the right ones. Each needs a new statement and a bound on how far the
   kernel moves, and there is no general theory of that.

## Measured, not proved

- The constant in "nearest distance is about `0.2974 / frequency`" for
  sines. What stands in the way: it was worked out by hand as a limit at high
  frequency
  ([the derivation](../../details-folds/RESOLUTION/README.md)). The Lean
  theorems for sines give upper and lower bounds, not this limit of an
  average.
- The rate at which travel falls as parameters are added. What stands in the
  way: it needs a concentration bound for random matrices (the random features
  have to be shown to be nearly at right angles), which the proofs here do not
  have.
- That the test error peaks where the travel peaks. What stands in the way: the
  height of the peak needs the spectrum of a large random matrix. Only the
  travel is proved.
- Every number about networks with random weights. What stands in the way:
  limits of wide random layers, and for the number of turns no formula to
  prove.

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
