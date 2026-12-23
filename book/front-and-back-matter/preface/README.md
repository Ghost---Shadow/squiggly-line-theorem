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

- **Part I, the theorem (the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) to [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)).** The chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) states the theorem and
  is the one to read: a squigglier curve is closer to the data, steeper by the
  same factor, and no better at the start of training. The other chapters of
  Part I are its details, in the order they are needed (the two distances, the
  proofs of its three pieces, and the general case), and you can skip them.
- **Part II, networks (the chapters [Folds](../../connection-to-the-wind-tunnel/folds/README.md) to [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md)).** What the theorem means for
  neural networks: depth and folds, the distance the weights travel, the
  kernel, the lift, and layers seen as polarizers.
- **Part III, a map (the chapters [One factor, again and again](../../a-map/one-factor/README.md) to [New inputs](../../a-map/new-inputs/README.md)).** The handful of tools from
  parts I and II, pointed at well-known results of deep learning. Four
  short chapters, each the map of one of the parts that follow.
- **Parts IV to VII, proof by proof (the chapters [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md) to [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md)).** The same
  ground again, slowly, one topic per chapter: training, architecture,
  averages, and what a fitted model does on new inputs. This is where
  the book meets the rest of deep-learning research.
- **The chapter [What is not here](../../what-is-not-here/what-is-not-here/README.md)** says where the proofs stop.
- **Part VIII, connections (the chapters [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) to [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)).** The same tools beside
  other subjects: the Riemann zeta function and P versus NP (neither
  chapter is a step towards solving its problem), the egg carton, sums of
  waves, heat, gated layers, long context and the egg carton transformer.
  They can be read after part II.
- **Early access pages.** Between the chapters are the working notes
  behind them, each at its place in the reading order and marked "Early
  access" under its title. They are longer and less edited than the
  chapters, and they will be rewritten as full pages. Skip them on a first
  reading.

## Four ways through

- **The short way.** The chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) to [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md). This is the theorem, start to finish.
- **If you train models.** The chapters [Two distances](../../the-squiggly-line-theorem/two-distances/README.md), [Slope](../../the-squiggly-line-theorem/slope/README.md), [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [One factor, again and again](../../a-map/one-factor/README.md), then pick from
  part IV. Slope, travel and the one factor behind most training rules.
- **If you came for one topic.** Read the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) to [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) once. After that,
  every chapter from 17 on stands on its own and says which earlier
  chapters it needs.
- **If you want everything.** Straight through.

## Our contributions

Nothing new: this page says who the book is for and how to read it. It states no result.

Next: [Preliminaries: the words, with pictures](../preliminaries/README.md)
