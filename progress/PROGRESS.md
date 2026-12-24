# Progress to the first full edition

This is the list behind the progress bar under the title of the
[README](../README.md).

The bar is the share of the items that are done: the open items below, and the ones moved to [the weekly files](#done). Each item counts the
same, so the number is rough. Long jobs are split per chapter or per Lean file, so a tick is a small step. An item with a count, such as (1 of 2), counts
for that fraction. The list is what the first full edition needs: what stands
today, and the work planned for the existing book in
[the current plan](../book/proposals/proposal-20261117.md). New projects in that
plan are not counted, except the egg carton model, which the author made a
priority on 24 Nov 2026, and the search tool, which the author made the first
priority on 25 Nov 2026. The
[proposal of 1 Dec 2026](../book/proposals/proposal-20261201.md) is counted since
2 Dec 2026, when the author asked for its items here. To change the bar, tick an item here and run
[`scripts/shard_progress.py --write`](../scripts/shard_progress.py), which moves it to [the file of its week](#done), and then
[`scripts/readme_progress.py`](../scripts/readme_progress.py).

## What every chapter has

Set by the author on 2 Dec 2026. Every chapter of the book (chapters 1 to 53 and each one added later)
must have at least:

1. **A Lean proof**: a theorem in `book/` that the chapter quotes or names, built by CI with
   only the three standard axioms.
2. **An experimental verification with Python code**: a notebook or script under `experiments/` that
   checks the chapter's claims with numbers, predictions written before the run, `[PASS]` lines.
3. **A diagram that explains the concept**: a schematic of the mechanism or the proof step, drawn by a
   script from the chapter's own numbers, labelled as a schematic (`book/WRITING.md`, "Diagrams and graphs").
4. **Experimental results and graphs**: the measured numbers in "Run it yourself", and a graph of them
   from the notebook, with the bound on the same axes.

Chapter 2 ("How to read a proof here") has nothing to measure, so it is exempt from 2 and 4 and needs 1
and 3. The preface is exempt from all four.

**Audit of 2 Dec 2026** (a script over `book/`; the diagram test reads image alt texts and file names, so it
can miss a diagram that is not labelled): points 1, 2 and 4 hold for every chapter except chapter 2.
**Point 3 holds only for chapters 50 to 53**: chapters 1 to 49 have graphs from their notebooks and no
explanatory diagram. The items under "Diagrams in the chapters" below track that. A check that fails when a
chapter lacks any of the four is also an item.

## Burn-down

<!-- burndown:start -->
![Burn-down chart: items still to do against the date, with the straight line to zero](../book/notes/burndown.svg)

**ETA 2027-01-29.** 321.0 items are left. The pace so far is 61 items per working day (553 items ticked on 9 working days), and the project is worked on 1 day a week, so that is 5.2 more working days. That is a short history, and the items are not of equal size, so treat it as a guess, not a promise. 6 more items were ticked in overtime, outside the working day. They lower the items left and are not counted in the pace. As of 2026-12-24. The blue line is read from git (every commit that changed this list); the dashed line is the straight line to zero at that pace. When items are added to the list the blue line goes up; such a step is not counted in the pace.
<!-- burndown:end -->

## Done

This file lists what is left to do. An item that is done is ticked here and then moved, by
[`scripts/shard_progress.py`](../scripts/shard_progress.py), to the file of the week in which it was ticked, under
the heading it had here. A week starts on a Tuesday, the day of the weekly proposals. The items that are done
still count for the progress bar and the burn-down chart.

<!-- done:start -->
| Week of | Items done |
|---|---|
| [22 Dec 2026](progress-20261222.md) | 342 |
| [15 Dec 2026](progress-20261215.md) | 83 |
| [8 Dec 2026](progress-20261208.md) | 34 |
| [1 Dec 2026](progress-20261201.md) | 130 |
| [24 Nov 2026](progress-20261124.md) | 237 |
| [17 Nov 2026](progress-20261117.md) | 4 |
<!-- done:end -->

## The proposal of 22 Dec 2026

`book/proposals/proposal-20261222.md` was collected on 18 Dec 2026 from the hand-offs of 2 Dec and 18 Dec, and the author added to it until 21 Dec. On 22 Dec 2026 the author said: "Do 1 and 2 right now, put the rest to progress.md then I will review". 1 and 2 are the first two sections below. The rest of the proposal is the sections after them: an item there states the ask only. An ask of the proposal that was an item of this file already (the open questions carried over from 15 Dec, most of the housekeeping of 2 Dec) is not repeated.

### Real architectures and the skill (the author, 23 Dec 2026: "Thats the main sell")

The author, 23 Dec 2026: "focus on the real architecture and the claude skill including the hyperparameter script. Thats the main sell." The page is `book/connection-to-the-shape-of-a-network/real-architectures/`; the skill is `book/rules-of-thumb/`. The items on fixing a repository under "First priority (18 Dec)" below belong here too.

- [ ] A model that removes guesswork (the author, 23 Dec 2026: "Building a model is easy ... We want a model which removes guesswork"): the network with a slope budget trained one block at a time by a closed-form solve, measured on a real task, with the table of practitioners' questions it answers
- [ ] A network with a slope budget: why the cap on the solved matrix keeps about one percent of each block's fit on characters (2.61 nats against 1.34 with Adam), and a rule for the budget or the depth that closes the gap with nothing to tune
- [ ] A network with a slope budget: the largest singular value of a convolution computed exactly, and the model on images larger than MNIST
- [ ] A network with a slope budget: the width, the budget and the stopping depth by a rule (one width was run, digits force no least budget, and the stopping rule did not fire in 8 blocks)
- [ ] A network with a slope budget: that the hypotheses of the theorems hold for the weights as stored (the norms are checked in floating point, outside Lean)
- [ ] Scaling laws: an exponent for the width of a trained network
- [ ] Scaling laws: the law for the data with slope limits on the cube only (the theorem asks for them on the whole space), and why the measured exponent on digits (about a third) is far above one over the measured dimension (about fifteen)

### Proofs the pages of "What it connects to" leave open (found 23 Dec 2026)

Each rebuilt page sent back a list of claims that could have a Lean theorem. The ones proved on 23 Dec are on the pages. These are left, one item per page.

- [ ] Dropout: the minimiser with many features `(AᵀA + v diag c) w = Aᵀ y`; the gradient is the plain gradient plus `2 v m w`; the keep mask as a probability measure with mean one and variance `(1 - p) / p`; the best drop rate; the length of the minimiser falls as the variance grows
- [ ] Ensembles and diffusion: Jensen for the log loss of an average; a blend of differing predictions is strictly better than the average member; the ideal denoiser tends to the mean of the examples at high noise, and to the mean of the nearest ones at low noise; a sampler with the ideal denoiser ends at a training example

### Top priority (21 Dec): Fable reviews the variants tables

- [ ] A trained ReLU network as a row of the tables (the habit cells of Folds wait for it)

Placeholder rows (the author, 22 Dec 2026: "create placeholder models/pages for which the n/a becomes open and put that in todo"). Every n/a cell of the tables now names the row where its question is asked. Where the book had no such model, a placeholder page was made, with every cell open. Each is to be worked in the five steps, and its cells filled:

- [ ] Placeholder: a stack of sine layers (`book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md`), for depth separation and skip and norm of the sine, a model that learns, the wave series and the two placeholders with one layer
- [ ] Placeholder: a trained wave series (`book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md`), for the training cells of the wave series
- [ ] Placeholder: a deep network in its kernel regime (`book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md`), for depth separation and skip and norm of travel, the kernel, double descent and double descent for the egg carton
- [ ] Placeholder: waves fitted to the primes (`book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md`), for the training cells of the waves of the primes; check the source first
- [ ] A denoiser that runs heat backwards: a network trained until it copies its training set, and the order in which the gentle and the steep parts are learned (the rows Benign overfitting and Spectral bias, now one network and one seed)
- [ ] A tent stack on a clock: `TentClock.lean` in the style of `book/notes/lean/STYLE.md`, by a helper (step 4)
- [ ] A tent stack on a clock: the same row for cross-entropy, and for a stack whose layers are trained too (the page [A deep network in its kernel regime](../book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) holds that case)
- [ ] The position-score transformer as a row: its 17 cells are open; a run that varies the squeeze, the depth, and the skips

The cells of the second table that are still open or only argued, one item per column (made from `scripts/variants.tsv` on 22 Dec 2026, with the placeholder rows; a cell is settled by a proof, a measurement with the prediction written first, or a reason why the question cannot be asked):

- [ ] Variants tables, column **Squeezed (claim 1)**: open for Travel, The kernel, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Depth against width, Double descent, Convolution, Looped transformers, The lift
- [ ] Variants tables, column **Vanishes (claim 2)**: open for Sums of waves and fractal curves, Double descent for the egg carton, Travel, The kernel, Depth against width, Double descent, Gated layers, Parity is a zigzag, The waves of the primes, Heat, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Convolution, Looped transformers, The lift
- [ ] Variants tables, column **Flat (claim 3)**: open for Double descent for the egg carton, The kernel, Depth against width, Double descent, Looped transformers, The lift, Gated layers, Parity is a zigzag, The waves of the primes, Heat, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Sums of waves and fractal curves, Convolution
- [ ] Variants tables, column **Warp (claim 4)**: open for Sums of waves and fractal curves, Double descent for the egg carton, Travel, The kernel, Depth against width, Double descent, The lift, Gated layers, Parity is a zigzag, Heat, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Convolution, Looped transformers
- [ ] Variants tables, column **Learns faster**: open for Folds, Double descent for the egg carton, The hyper egg carton, Depth against width, Double descent, The dimpled manifold, Convolution, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for The kernel
- [ ] Variants tables, column **Double descent**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer
- [ ] Variants tables, column **Robustness**: open for Travel, The kernel, Depth against width, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for The theorem for sines, A model that learns, The egg carton, The egg carton transformer, Folds, Sums of waves and fractal curves, Double descent for the egg carton, The hyper egg carton, Double descent, The lift, Gated layers, The waves of the primes
- [ ] Variants tables, column **Spectral bias**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Double descent
- [ ] Variants tables, column **Benign overfitting**: open for A model that learns, The egg carton transformer, Folds, Double descent for the egg carton, The hyper egg carton, Travel, The kernel, Depth against width, The dimpled manifold, Convolution, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer
- [ ] Variants tables, column **Depth separation**: open for Convolution, A stack of sine layers, A deep network in its kernel regime, The position-score transformer
- [ ] Variants tables, column **Skip and norm**: open for Folds, Depth against width, Convolution, Parity is a zigzag, A stack of sine layers, A deep network in its kernel regime, The position-score transformer
- [ ] Variants tables, column **Weight decay**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Travel, The kernel, Double descent
- [ ] Variants tables, column **Flat minima**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Travel, The kernel, Double descent
- [ ] Variants tables, column **Pruning**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Travel, The kernel, Double descent
- [ ] Variants tables, column **Forgetting**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Travel, The kernel
- [ ] Variants tables, column **Edge of stability**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, Double descent, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton
- [ ] Variants tables, column **Same kernel**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Double descent

### Training on paradoxical data (asked 19 Dec 2026)

The same `x` with two different `y`. In the five steps of `CLAUDE.md`. Done on 22 Dec 2026 as the page "Two labels, one input" (`book/connection-to-double-descent/contradicting-labels/`); the author agreed to the name "contradicting labels" in place of "paradoxical data".

- [ ] Contradicting labels: inputs of more than one dimension, and more than two classes

### The open problems of the page on smoothing (asked 22 Dec 2026)

The author, 22 Dec 2026: "try to do the open problems in 'Heat: smoothing as a way to be less steep', then match the format similar to the double descent page", and "think of a more clearer name than 'Heat' it sounds like the physics term". The page is now "Smoothing: what blurring a curve buys and what it costs" (same folder, `book/connection-to-heat-and-smoothing/heat/`; the Lean names keep the word heat).

- [ ] The theorem for any function: why the peak of double descent gets lower as the squeeze folds a grid onto itself (measured, argued; and the failed prediction P2b about which squeeze is worst at a fixed number of weights)
- [ ] Smoothing: the claims "vanishes", "flat" and "warp" for a curve after heat that is not a sine (a sum of waves fades wave by wave, so the band is not one number)
- [ ] Smoothing: the true worst error of a sum of waves within a tolerance (measured best time 0.093 for the two waves of the page, against 0.2701 for the bound)
- [ ] Smoothing: inputs of more than one dimension

### A Sonnet pass over this file, then a Fable check (planned 18 Dec 2026)

- [ ] A Sonnet model at high effort goes through every item of this file: it does the item, or skips it and leaves a line that says why
- [ ] Fable checks every new theorem of the Sonnet pass: that the Lean statement says what the plain-English claim says, that the proof is not a trick, and that the page and the glossary use it as it is; a rejected theorem goes back to unticked with the reason

### Polish, added on 19 Dec 2026

- [ ] The book written top down for the parts after Part I: the first page of each part is the main claim in full, with its diagram and its Lean statement, and points forward to the details

### Rules of thumb

- [ ] The directory `book/rules-of-thumb/` in the web site and the PDF (its pages use MathJax, which the site and the PDF do not load)
- [ ] The widget tried with a real mouse and in a wide window

### Ideas, not priority (the author, 19 and 20 Dec 2026)

- [ ] Cycloidal looped transformers: the inner layers looped more often than the layers near the input and the output
- [ ] A `Float` version and a quantised version of `book/the-squiggly-line-theorem/slope/Sandwich.lean`

### Found while reading every page (22 Dec 2026), not fixed

- [ ] Depth against width: the by-hand example, the diagram and the answer to "Check yourself" use the weaker bound of `depth_separation` where the page's own `depth_separation_one_unit_per_inner_grid_point` gives more; rule S9 of the rules of thumb says `2^L` units, which is not what is proved
- [ ] The kernel: the table of "Double descent" and "Run it yourself" give different numbers for the same run; Travel: "the four claims" means two things on one page
- [ ] An audit of the connections, a map of insights, the Lean axioms page: counts from older dates; the wishlist points at itself; the literature survey has entries with no authors or year
- [ ] Two folders `dimpled-manifold/` (the note) and `the-dimpled-manifold/` (the chapter) under one part: the names are easy to confuse

## The proposal of 15 Dec 2026

Added on 18 Dec 2026 from `book/proposals/proposal-20261215.md` (the author's asks of 11, 12 and 16 Dec
2026; "the details are Fable's to work out"). Each ask is worked in the usual five steps. An ask whose
claim turns out false in general ends as a conditional statement with a counterexample, and says so.

### Noise and the double descent curve

- [ ] Noise, still open: the amplification written pattern by pattern in Lean (the sum of use squared over strength); an estimate of the noise from one data set that removes the cross term; the same numbers over many draws of the inputs; a section in chapter 10 (step 5). The Lean was restyled on 18 Dec 2026 (step 4)

### Stubbornness and steadfastness

- [ ] Steadfastness, opened up: when the points learned last also resist longest (a point's learning speed uses its whole row of the kernel); the order under training, where the features move; pruning by steadfastness (chapter 45); `K[i, i]` against the influence of a point's own label; the chance that the set stays as a formula for independent points; the limits `(x² + 1/3)/2` and `1/2` in Lean; the Lean restyled (step 4) and a section in chapter 45 (step 5)

### When to stop training

- [ ] When to stop, still open: a factor for the discrepancy principle with one threshold for the whole residual (the theorems are pattern by pattern); the size of the held-out estimate's error in Lean (Hoeffding and a union bound; recalled so far); the test error at new inputs, which does not split along the patterns; curves that dip twice over the steps; the Lean restyled (step 4)

### Looped transformers and test-time compute

- [ ] Test-time compute, still open: the vote of more than three and its rate in Lean (recalled so far); the noisy checker in Lean (argued for bell-curve numbers and measured); how to split one budget between loops, steps and samples; samples from a model that is not a linear fit with dropout; a section in a chapter (step 5). The Lean was restyled on 18 Dec 2026 (step 4)

## Polish the pages the README links (asked 18 Dec 2026)

Added on 18 Dec 2026 at the author's word ("This week, after the immediate ask of
book/proposals/proposal-20261215.md is done, dont continue with the progress.md rather lets get these
documents polished instead in the same quality as book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md"). "These
documents" are the pages linked from the paragraph "What it connects to" of `README.md`. **Until the
author says otherwise, the sections below this one wait.** A page is done when it has the layout of
the double-descent note (how to read the page, prerequisites, markers, numbered sections, each
theorem with its statement in plain words and in Lean, the idea of the proof, a picture and a key
takeaway, then "Key takeaways" and "What is not shown"), its claims are still checked by
`scripts/check_docs_lean.py`, and a second reader has compared it with the Lean sources.

- [ ] Lottery tickets: `LotteryTicket.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Lottery tickets: why the start matters where the features move, and why the ticket is free there and not with fixed random features (one seed so far)
- [ ] Dimpled manifold: `DimpleTraining.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Benign overfitting: `JunkFeatures.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Benign overfitting in a network whose features move (the kernel is fixed on the page)
- [ ] Spectral bias: `StoppingTime.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Edge of stability: `ProductModel.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Edge of stability: the way back from past the edge for a network (proved only for a product of two weights; argued for the measured network)
- [ ] Edge of stability: why the sharpness of a network rises before it meets the edge (proved only that the strength of the product model grows while the output is short of the label)
- [ ] Flat minima: `LayerRescaling.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Forgetting remedies: `ForgettingRemedies.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Forgetting remedies: why a trained wide network forgets less when a wider random layer leaves the similarity ratio where it is (forgetting at width 2 048 was 0.42 of that at width 32, one seed)
- [ ] Mode connectivity: `ShuffledUnits.lean` in the style of `book/notes/lean/STYLE.md`, by a helper

## The proposal of 8 Dec 2026

Added on 8 Dec 2026 at the author's word. Each item points to a section of
[the proposal](../book/proposals/proposal-20261208.md), which gives the order of the week, the
predictions and the stop rules. A proof item is done when it is in `book/` and CI
checks it. A notebook item is done when it runs and its prediction has a verdict.

### Egg carton transformers (Priority 1)

- [ ] The older graphs of the book given "(lower is better)" or "(higher is better)" (rule of 8 Dec 2026 in `book/utils/WRITING.md`)
- [ ] Frequency domain: the softmax for a score that does not read the gap (open); a context with ends and a causal mask

### The ReLU case of double descent

- [ ] R5 (stretch, needs the graphics card): both layers trained

### One tutorial layout for every page

- [ ] Tutorial layout: the chapters of parts I to III
- [ ] Tutorial layout: the remaining chapters
- [ ] Tutorial layout: the note pages with Lean theorems, oldest first
- [ ] Tutorial layout: the remaining note pages

## The notes in the book (asked 10 Dec 2026)

Added on 10 Dec 2026 at the author's word ("Why cant we release all the notes into the book and
iterate on it there? Its Early Access anyway", then "put it where it flows naturally as a book
would, assuming we make it into a polished page soon"). Every note of `book/notes/` is a page of
the book, at its place in the reading order, marked "Early access". The order is in
`book/tools/list_notes.py`.

- [ ] Polish the early access pages into full pages of the book, one at a time, in reading order (start with the pages after chapters 6 to 12)
- [ ] PDF: the remaining lines that run past the margin (73 at the 10 Dec 2026 build, the worst a DOI string)

## Proofs

- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Bridge.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Depth.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/ExchangeRate.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/FourierLift.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Connections/ParityZigzag.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Connections/PrimeWaves.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Initialisation.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Kernel.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Lift.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/LinearModel.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/MarkovChains.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/NarrowChain.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Polarizer.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Positions.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/RadialBasis.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/RandomFourier.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/TentCloser.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/ThreePolarizers.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/TrainedPlate.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/TravellingLight.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Activations.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Attention.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/AttentionRate.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Bottleneck.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Capacity.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/CodeLength.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Convolution.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/DepthSeparation.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Eikonal.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Gain.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/HardChoices.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/KolmogorovArnold.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Mixtures.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/ModeConnectivity.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/NetworkSlope.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/NeuralCollapse.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Residual.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/RmsNorm.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/SignedDistance.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/SkipAndNorm.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/Temperature.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/UniversalApproximation.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NetworkShape/VanishingGradients.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/Averaging.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/BenignOverfitting.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/BiasVariance.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/Counting.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/Dimple.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/Forgetting.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/Mixing.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/Neighbours.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/OnAverage.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/Pruning.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/NewInputs/SameKernel.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/AdamW.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/BatchSize.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/ComputeBudget.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/CrossEntropy.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/Dropout.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/EdgeOfStability.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/GanGame.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/KernelSpectrum.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/LeastAction.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/Optimisers.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/Perceptron.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/PolicyGradient.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/Regularisers.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/Reparam.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/SmallSteps.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/SpectralBias.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/StepRules.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/Symmetry.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Supporting/Training/WeightDecay.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Compression.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Conjecture.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Coverage.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Defs.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Marginal.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Oscillation.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/RandomFunction.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/RandomPhase.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Sandwich.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/SineCloser.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/SquigglyLineTheorem.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Verdict.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Theorem/Vocabulary.lean`

## Book

- [ ] Chapter 17: every "recalled" claim checked against its paper
- [ ] Chapter 18: every "recalled" claim checked against its paper
- [ ] Chapter 19: every "recalled" claim checked against its paper
- [ ] Chapter 20: every "recalled" claim checked against its paper
- [ ] Chapter 21: every "recalled" claim checked against its paper
- [ ] Chapter 22: every "recalled" claim checked against its paper
- [ ] Chapter 23: every "recalled" claim checked against its paper
- [ ] Chapter 24: every "recalled" claim checked against its paper
- [ ] Chapter 25: every "recalled" claim checked against its paper
- [ ] Chapter 26: every "recalled" claim checked against its paper
- [ ] Chapter 27: every "recalled" claim checked against its paper
- [ ] Chapter 28: every "recalled" claim checked against its paper
- [ ] Chapter 29: every "recalled" claim checked against its paper
- [ ] Chapter 30: every "recalled" claim checked against its paper
- [ ] Chapter 31: every "recalled" claim checked against its paper
- [ ] Chapter 32: every "recalled" claim checked against its paper
- [ ] Chapter 34: every "recalled" claim checked against its paper
- [ ] Chapter 35: every "recalled" claim checked against its paper
- [ ] Chapter 36: every "recalled" claim checked against its paper
- [ ] Chapter 37: every "recalled" claim checked against its paper
- [ ] Chapter 39: every "recalled" claim checked against its paper
- [ ] Chapter 40: every "recalled" claim checked against its paper
- [ ] Chapter 41: every "recalled" claim checked against its paper
- [ ] Chapter 42: every "recalled" claim checked against its paper
- [ ] Chapter 43: every "recalled" claim checked against its paper
- [ ] Chapter 44: every "recalled" claim checked against its paper
- [ ] Chapter 45: every "recalled" claim checked against its paper
- [ ] Chapter 46: every "recalled" claim checked against its paper
- [ ] Chapter 47: every "recalled" claim checked against its paper
- [ ] Chapter 48: every "recalled" and "cited" claim checked against its paper
- [ ] Chapter 49: every "recalled" and "cited" claim checked against its paper
- [ ] Chapter 0: a "Preliminaries" section at the start
- [ ] Chapter 1: a "Preliminaries" section at the start
- [ ] Chapter 2: a "Preliminaries" section at the start
- [ ] Chapter 3: a "Preliminaries" section at the start
- [ ] Chapter 4: a "Preliminaries" section at the start
- [ ] Chapter 5: a "Preliminaries" section at the start
- [ ] Chapter 6: a "Preliminaries" section at the start
- [ ] Chapter 7: a "Preliminaries" section at the start
- [ ] Chapter 8: a "Preliminaries" section at the start
- [ ] Chapter 9: a "Preliminaries" section at the start
- [ ] Chapter 10: a "Preliminaries" section at the start
- [ ] Chapter 11: a "Preliminaries" section at the start
- [ ] Chapter 12: a "Preliminaries" section at the start
- [ ] Chapter 13: a "Preliminaries" section at the start
- [ ] Chapter 14: a "Preliminaries" section at the start
- [ ] Chapter 15: a "Preliminaries" section at the start
- [ ] Chapter 16: a "Preliminaries" section at the start
- [ ] Chapter 17: a "Preliminaries" section at the start
- [ ] Chapter 18: a "Preliminaries" section at the start
- [ ] Chapter 19: a "Preliminaries" section at the start
- [ ] Chapter 20: a "Preliminaries" section at the start
- [ ] Chapter 21: a "Preliminaries" section at the start
- [ ] Chapter 22: a "Preliminaries" section at the start
- [ ] Chapter 23: a "Preliminaries" section at the start
- [ ] Chapter 24: a "Preliminaries" section at the start
- [ ] Chapter 25: a "Preliminaries" section at the start
- [ ] Chapter 26: a "Preliminaries" section at the start
- [ ] Chapter 27: a "Preliminaries" section at the start
- [ ] Chapter 28: a "Preliminaries" section at the start
- [ ] Chapter 29: a "Preliminaries" section at the start
- [ ] Chapter 30: a "Preliminaries" section at the start
- [ ] Chapter 31: a "Preliminaries" section at the start
- [ ] Chapter 32: a "Preliminaries" section at the start
- [ ] Chapter 33: a "Preliminaries" section at the start
- [ ] Chapter 34: a "Preliminaries" section at the start
- [ ] Chapter 35: a "Preliminaries" section at the start
- [ ] Chapter 36: a "Preliminaries" section at the start
- [ ] Chapter 37: a "Preliminaries" section at the start
- [ ] Chapter 38: a "Preliminaries" section at the start
- [ ] Chapter 39: a "Preliminaries" section at the start
- [ ] Chapter 40: a "Preliminaries" section at the start
- [ ] Chapter 41: a "Preliminaries" section at the start
- [ ] Chapter 42: a "Preliminaries" section at the start
- [ ] Chapter 43: a "Preliminaries" section at the start
- [ ] Chapter 44: a "Preliminaries" section at the start
- [ ] Chapter 45: a "Preliminaries" section at the start
- [ ] Chapter 46: a "Preliminaries" section at the start
- [ ] Chapter 47: a "Preliminaries" section at the start
- [ ] Chapter 48: a "Preliminaries" section at the start
- [ ] Chapter 49: a "Preliminaries" section at the start
- [ ] Chapter 1: units for the numbers in the worked examples
- [ ] Chapter 2: units for the numbers in the worked examples
- [ ] Chapter 3: units for the numbers in the worked examples
- [ ] Chapter 4: units for the numbers in the worked examples
- [ ] Chapter 5: units for the numbers in the worked examples
- [ ] Chapter 6: units for the numbers in the worked examples
- [ ] Chapter 7: units for the numbers in the worked examples
- [ ] Chapter 8: units for the numbers in the worked examples
- [ ] Chapter 9: units for the numbers in the worked examples
- [ ] Chapter 10: units for the numbers in the worked examples
- [ ] Chapter 11: units for the numbers in the worked examples
- [ ] Chapter 12: units for the numbers in the worked examples
- [ ] Chapter 13: units for the numbers in the worked examples
- [ ] Chapter 14: units for the numbers in the worked examples
- [ ] Chapter 15: units for the numbers in the worked examples
- [ ] Chapter 16: units for the numbers in the worked examples
- [ ] Chapter 17: units for the numbers in the worked examples
- [ ] Chapter 18: units for the numbers in the worked examples
- [ ] Chapter 19: units for the numbers in the worked examples
- [ ] Chapter 20: units for the numbers in the worked examples
- [ ] Chapter 21: units for the numbers in the worked examples
- [ ] Chapter 22: units for the numbers in the worked examples
- [ ] Chapter 23: units for the numbers in the worked examples
- [ ] Chapter 24: units for the numbers in the worked examples
- [ ] Chapter 25: units for the numbers in the worked examples
- [ ] Chapter 26: units for the numbers in the worked examples
- [ ] Chapter 27: units for the numbers in the worked examples
- [ ] Chapter 28: units for the numbers in the worked examples
- [ ] Chapter 29: units for the numbers in the worked examples
- [ ] Chapter 30: units for the numbers in the worked examples
- [ ] Chapter 31: units for the numbers in the worked examples
- [ ] Chapter 32: units for the numbers in the worked examples
- [ ] Chapter 33: units for the numbers in the worked examples
- [ ] Chapter 34: units for the numbers in the worked examples
- [ ] Chapter 35: units for the numbers in the worked examples
- [ ] Chapter 36: units for the numbers in the worked examples
- [ ] Chapter 37: units for the numbers in the worked examples
- [ ] Chapter 38: units for the numbers in the worked examples
- [ ] Chapter 39: units for the numbers in the worked examples
- [ ] Chapter 40: units for the numbers in the worked examples
- [ ] Chapter 41: units for the numbers in the worked examples
- [ ] Chapter 42: units for the numbers in the worked examples
- [ ] Chapter 43: units for the numbers in the worked examples
- [ ] Chapter 44: units for the numbers in the worked examples
- [ ] Chapter 45: units for the numbers in the worked examples
- [ ] Chapter 46: units for the numbers in the worked examples
- [ ] Chapter 47: units for the numbers in the worked examples
- [ ] Chapter 2: under each open item, what stood in the way of a proof
- [ ] Chapter 4: under each open item, what stood in the way of a proof
- [ ] Chapter 5: under each open item, what stood in the way of a proof
- [ ] Chapter 6: under each open item, what stood in the way of a proof
- [ ] Chapter 9: under each open item, what stood in the way of a proof
- [ ] Chapter 10: under each open item, what stood in the way of a proof
- [ ] Chapter 12: under each open item, what stood in the way of a proof
- [ ] Chapter 14: under each open item, what stood in the way of a proof
- [ ] Chapter 19: under each open item, what stood in the way of a proof
- [ ] Chapter 21: under each open item, what stood in the way of a proof
- [ ] Chapter 22: under each open item, what stood in the way of a proof
- [ ] Chapter 24: under each open item, what stood in the way of a proof
- [ ] Chapter 27: under each open item, what stood in the way of a proof
- [ ] Chapter 28: under each open item, what stood in the way of a proof
- [ ] Chapter 29: under each open item, what stood in the way of a proof
- [ ] Chapter 32: under each open item, what stood in the way of a proof
- [ ] Chapter 36: under each open item, what stood in the way of a proof
- [ ] Chapter 37: under each open item, what stood in the way of a proof
- [ ] Chapter 42: under each open item, what stood in the way of a proof
- [ ] Chapter 43: under each open item, what stood in the way of a proof
- [ ] Chapter 44: under each open item, what stood in the way of a proof
- [ ] Chapter 47: under each open item, what stood in the way of a proof
- [ ] BibTeX: every citation of the book gathered in one shared file
- [ ] Chapter 6: the planned edits
- [ ] Chapter 7: the planned edits
- [ ] Chapter 8: the planned edits
- [ ] Chapter 17: the planned edits
- [ ] Chapter 18: the planned edits
- [ ] Chapter 19: the planned edits
- [ ] Chapter 10: a section on the double-descent shape theorem (statement, the dip graph from the notebook, a diagram of the weakest pattern), linking the note and the notebook
