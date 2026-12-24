# Preface

This book is a guided tour of the proofs in the
[squiggly line theorem](https://github.com/Ghost---Shadow/squiggly-line-theorem)
repository. The repository holds about eighty files of machine-checked
mathematics. Read in the order the files happen to depend on each other,
they are hard to follow. This book puts them in the order of the ideas.

## Who it is for

You can read Python, and you remember school mathematics: slopes, sines,
Pythagoras, averages. That is enough. You do not need to know Lean, the
language the proofs are written in. The chapter [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md) teaches as much of it as you
need, and that is not much, because the proofs here are written to be read.

The words the book uses over and over (nearest distance, reach, slope,
residual, travel, strength and the kernel) are each drawn once in
[Preliminaries: the words, with pictures](../preliminaries/README.md).

## How each chapter works

1. **The idea in plain words**, with a small example you can check by hand.
2. **The statement as it is in the repository.** These are copied from the
   Lean files, not rewritten.
3. **Why it is true**, as a short argument in words that follows the steps
   of the Lean proof.
4. **Check yourself.** A few questions, with answers at the end of the
   chapter.
5. **In the repository.** Where to read the full proof and the longer notes.

## What "proved" means here

Every statement the book calls **proved** has been checked line by line by
Lean, a program built to check proofs. The whole project is rebuilt from
nothing on every change, and the build fails if a single step is left
unjustified. So you do not have to trust the author, and you do not have to
trust this book. You can trust the checker, and read the statements to see
what was checked.

A proof only covers what its statement says. Most statements here are about
simplified models, and each chapter says where the proof stops. Where
something is only measured, or only argued, the book says so.

## Who wrote it

The book has two authors. Claude, an AI model made by Anthropic, wrote
the text and the Lean proofs. Souradeep Nanda had the idea, set the
style, chose what to prove and directed the work. The proofs are checked
by Lean. The prose is not: if a sentence in this book and a Lean
statement disagree, the Lean statement is right.

## The parts

The [contents](../../README.md) list every page in reading order. The groups, in that order:

- **The theorem.** The pages from [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) to
  [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md). The first states the theorem and is the one
  to read: a squigglier curve is closer to the data, steeper by the same factor, and no better
  at the start of training. The other pages of this group are its details, and you can skip them.
- **Three connections.** Surfaces with two inputs, beginning with [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md);
  the wind tunnel, the picture of a ReLU network, beginning with [Folds](../../connection-to-the-wind-tunnel/folds/README.md);
  and double descent, beginning with
  [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md).
- **The fundamentals.** One part for each topic of training and architecture, from the
  perceptron to attention: where the book meets the rest of deep-learning research.
- **More connections.** Transformers, how training works, generalisation, famous problems such
  as the Riemann zeta function (the page is not a step towards solving it), surfaces and waves,
  heat, gates, light and rubber.
- **A map**, four short pages from [One factor, again and again](../../a-map/one-factor/README.md) to
  [New inputs](../../a-map/new-inputs/README.md), then [Travel](../../why-networks-obey-it/travel/README.md).
- **The back.** The details of the theorem, the folds, the travel and the kernel; how to read a
  proof; [What is not here](../../what-is-not-here/what-is-not-here/README.md), which says where the proofs stop; and the
  rules of thumb for a training run.
- **Early access pages.** Some pages are working notes, marked "Early access" in the contents.
  They are longer and less edited than the others. Skip them on a first reading.

## Four ways through

- **The short way.** The pages from [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) to
  [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md). This is the theorem, start to finish.
- **If you train models.** [Two distances](../../the-squiggly-line-theorem/two-distances/README.md), [Slope](../../the-squiggly-line-theorem/slope/README.md),
  [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [One factor, again and again](../../a-map/one-factor/README.md),
  then pick from the fundamentals. Slope, travel and the one factor behind most training rules.
- **If you came for one topic.** Read the pages of the theorem once. After that, go to the topic:
  each page says which earlier pages it needs.
- **If you want everything.** Straight through.

## Our contributions

Nothing new: this page says who the book is for and how to read it. It states no result.

Next: [Preliminaries: the words, with pictures](../preliminaries/README.md)
