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

**ETA 2027-01-08.** 167.0 items are left. The pace so far is 79 items per working day (707 items ticked on 9 working days), and the project is worked on 1 day a week, so that is 2.1 more working days. That is a short history, and the items are not of equal size, so treat it as a guess, not a promise. 6 more items were ticked in overtime, outside the working day. They lower the items left and are not counted in the pace. As of 2026-12-24. The blue line is read from git (every commit that changed this list); the dashed line is the straight line to zero at that pace. When items are added to the list the blue line goes up; such a step is not counted in the pace.
<!-- burndown:end -->

## Done

This file lists what is left to do. An item that is done is ticked here and then moved, by
[`scripts/shard_progress.py`](../scripts/shard_progress.py), to the file of the week in which it was ticked, under
the heading it had here. A week starts on a Tuesday, the day of the weekly proposals. The items that are done
still count for the progress bar and the burn-down chart.

<!-- done:start -->
| Week of | Items done |
|---|---|
| [22 Dec 2026](progress-20261222.md) | 595 |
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

- [ ] A model that removes guesswork (the author, 23 Dec 2026: "Building a model is easy ... We want a model which removes guesswork"): the network with a slope budget trained one block at a time by a closed-form solve, measured on a real task, with the table of practitioners' questions it answers *Left open on 24 Dec 2026: the network with a slope budget runs on a real task with one solve per block, but its width, depth and budget are still choices, and as a language model it is far behind a trained one.*
- [ ] A network with a slope budget: why the cap on the solved matrix keeps about one percent of each block's fit on characters (2.61 nats against 1.34 with Adam), and a rule for the budget or the depth that closes the gap with nothing to tune *Left open on 24 Dec 2026: measured only: the cap costs the fit in `cap_on_characters.ipynb`, no rule for the budget or the depth closes the gap to Adam, and the cause is argued.*
- [ ] A network with a slope budget: the largest singular value of a convolution computed exactly, and the model on images larger than MNIST *Left open on 24 Dec 2026: the exact value is proved for a circular convolution only; a zero-padded or causal one has no closed form here, and no images larger than MNIST are on disk.*
- [ ] A network with a slope budget: the width, the budget and the stopping depth by a rule (one width was run, digits force no least budget, and the stopping rule did not fire in 8 blocks) *Left open on 24 Dec 2026: the three rules were run with one seed; the width rule never stopped up to width 4096, and the depth rule and the budget rule choose different budgets.*
- [ ] A network with a slope budget: that the hypotheses of the theorems hold for the weights as stored (the norms are checked in floating point, outside Lean) *Left open on 24 Dec 2026: the whole-number check is proved and all 16 stored matrices pass it, but the notebook runs the check, not Lean's kernel, and the networks trained with Adam were not checked.*
- [ ] Scaling laws: an exponent for the width of a trained network *Left open on 24 Dec 2026: proved only for a solved readout over random features and for the training error; no exponent for the test error or for a network with every layer trained.*
- [ ] Scaling laws: the law for the data with slope limits on the cube only (the theorem asks for them on the whole space), and why the measured exponent on digits (about a third) is far above one over the measured dimension (about fifteen) *Left open on 24 Dec 2026: the limits on the cube alone are proved; why the share of wrong labels falls with exponent 0.32 on the digits is not derived.*

### Proofs the pages of "What it connects to" leave open (found 23 Dec 2026)

Each rebuilt page sent back a list of claims that could have a Lean theorem. The ones proved on 23 Dec are on the pages. These are left, one item per page.

- [ ] Dropout: the minimiser with many features `(AᵀA + v diag c) w = Aᵀ y`; the gradient is the plain gradient plus `2 v m w`; the keep mask as a probability measure with mean one and variance `(1 - p) / p`; the best drop rate; the length of the minimiser falls as the variance grows *Left open on 24 Dec 2026: the normal equations, the gradient and the mask law are proved; the best keep share only for one feature or for orthogonal features of one size; no new graph.*
- [ ] Ensembles and diffusion: Jensen for the log loss of an average; a blend of differing predictions is strictly better than the average member; the ideal denoiser tends to the mean of the examples at high noise, and to the mean of the nearest ones at low noise; a sampler with the ideal denoiser ends at a training example *Left open on 24 Dec 2026: Jensen, the strict blend and both noise limits are proved, and "the sampler ends at a training example" is proved false for a start half way; convergence from a typical start with more than two examples is open.*

### Top priority (21 Dec): Fable reviews the variants tables

- [ ] A trained ReLU network as a row of the tables (the habit cells of Folds wait for it) *Left open on 24 Dec 2026: needs a page with training runs and predictions for every habit column; none was made.*

Placeholder rows (the author, 22 Dec 2026: "create placeholder models/pages for which the n/a becomes open and put that in todo"). Every n/a cell of the tables now names the row where its question is asked. Where the book had no such model, a placeholder page was made, with every cell open. Each is to be worked in the five steps, and its cells filled:

- [ ] Placeholder: a stack of sine layers (`book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md`), for depth separation and skip and norm of the sine, a model that learns, the wave series and the two placeholders with one layer *Left open on 24 Dec 2026: depth separation is proved for bounded weights; the other cells of the page are open.*
- [ ] Placeholder: a trained wave series (`book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md`), for the training cells of the wave series *Left open on 24 Dec 2026: weight decay, pruning and forgetting are proved; the other training cells and the planned notebook are open.*
- [ ] Placeholder: a deep network in its kernel regime (`book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md`), for depth separation and skip and norm of travel, the kernel, double descent and double descent for the egg carton *Left open on 24 Dec 2026: two cells are measured with one seed; the other 17 cells, the Lean file and normalisation are open.*
- [ ] Placeholder: waves fitted to the primes (`book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md`), for the training cells of the waves of the primes; check the source first *Left open on 24 Dec 2026: one cell is measured, after the first predictions failed and a declared follow-up held; the source was read only through search results; the other cells and the Lean file are open.*
- [ ] A denoiser that runs heat backwards: a network trained until it copies its training set, and the order in which the gentle and the steep parts are learned (the rows Benign overfitting and Spectral bias, now one network and one seed) *Left open on 24 Dec 2026: measured, and the predictions failed: no network copied its training set reliably, and the measure of the order was too noisy.*
- [ ] A tent stack on a clock: the same row for cross-entropy, and for a stack whose layers are trained too (the page [A deep network in its kernel regime](../book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) holds that case) *Left open on 24 Dec 2026: flatness over all shifts and the rescaled step are proved for any loss; the other cells for cross-entropy, and the stack whose layers are trained, are open.*
- [ ] The position-score transformer as a row: its 17 cells are open; a run that varies the squeeze, the depth, and the skips *Left open on 24 Dec 2026: not run: the run on the graphics card waited behind other helpers and was stopped; the predictions file and the notebook are ready in `position-score-transformer/`.*

The cells of the second table that are still open or only argued, one item per column (made from `scripts/variants.tsv` on 22 Dec 2026, with the placeholder rows; a cell is settled by a proof, a measurement with the prediction written first, or a reason why the question cannot be asked):

- [ ] Variants tables, column **Squeezed (claim 1)**: open for Travel, The kernel, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Depth against width, Double descent, Convolution, Looped transformers, The lift *Left open on 24 Dec 2026: proved on ten more pages; open for waves fitted to the primes, a deep network in its kernel regime and the position-score transformer.*
- [ ] Variants tables, column **Vanishes (claim 2)**: open for Sums of waves and fractal curves, Double descent for the egg carton, Travel, The kernel, Depth against width, Double descent, Gated layers, Parity is a zigzag, The waves of the primes, Heat, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Convolution, Looped transformers, The lift *Left open on 24 Dec 2026: at least four cells settled; open for the egg carton with double descent, Travel, The kernel, Double descent, Gated layers, the position-score transformer and the placeholder pages.*
- [ ] Variants tables, column **Flat (claim 3)**: open for Double descent for the egg carton, The kernel, Depth against width, Double descent, Looped transformers, The lift, Gated layers, Parity is a zigzag, The waves of the primes, Heat, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Sums of waves and fractal curves, Convolution *Left open on 24 Dec 2026: seven cells settled; open for the egg carton with double descent and the pages that have no bound or run yet.*
- [ ] Variants tables, column **Warp (claim 4)**: open for Sums of waves and fractal curves, Double descent for the egg carton, Travel, The kernel, Depth against width, Double descent, The lift, Gated layers, Parity is a zigzag, Heat, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Convolution, Looped transformers *Left open on 24 Dec 2026: four cells settled; open for the egg carton with double descent, Travel, The kernel, Double descent, The lift, Gated layers, the position-score transformer and the placeholder pages.*
- [ ] Variants tables, column **Learns faster**: open for Folds, Double descent for the egg carton, The hyper egg carton, Depth against width, Double descent, The dimpled manifold, Convolution, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for The kernel *Left open on 24 Dec 2026: needs a training sweep with predictions for each of about 16 models; none was run.*
- [ ] Variants tables, column **Double descent**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer *Left open on 24 Dec 2026: needs a sweep over the size with noisy labels for each model; none was run.*
- [ ] Variants tables, column **Robustness**: open for Travel, The kernel, Depth against width, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for The theorem for sines, A model that learns, The egg carton, The egg carton transformer, Folds, Sums of waves and fractal curves, Double descent for the egg carton, The hyper egg carton, Double descent, The lift, Gated layers, The waves of the primes *Left open on 24 Dec 2026: read as a proved slope limit, and proved on at least twelve pages; open for the egg carton transformer, Gated layers, the position-score transformer and the placeholder pages.*
- [ ] Variants tables, column **Spectral bias**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Double descent *Left open on 24 Dec 2026: needs a measurement per frequency or a proof of the kernel's eigenvalues for each model; none was done.*
- [ ] Variants tables, column **Benign overfitting**: open for A model that learns, The egg carton transformer, Folds, Double descent for the egg carton, The hyper egg carton, Travel, The kernel, Depth against width, The dimpled manifold, Convolution, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer *Left open on 24 Dec 2026: needs fits of noisy labels past interpolation for each model; none was run.*
- [ ] Variants tables, column **Depth separation**: open for Convolution, A stack of sine layers, A deep network in its kernel regime, The position-score transformer *Left open on 24 Dec 2026: proved for Convolution at a fixed kernel width and for a stack of sine layers with bounded weights; open for a deep network in its kernel regime and the position-score transformer.*
- [ ] Variants tables, column **Skip and norm**: open for Folds, Depth against width, Convolution, Parity is a zigzag, A stack of sine layers, A deep network in its kernel regime, The position-score transformer *Left open on 24 Dec 2026: none of these models has a skip or a norm as stated, so each needs a choice of where to put one and then a theorem or a run for the changed model.*
- [ ] Variants tables, column **Weight decay**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Travel, The kernel, Double descent *Left open on 24 Dec 2026: proved for every model that is linear in its weights; open or only argued for eleven pages, from the egg carton transformer to the position-score transformer.*
- [ ] Variants tables, column **Flat minima**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Travel, The kernel, Double descent *Left open on 24 Dec 2026: proved for every model that is linear in its weights; open or only argued for fourteen pages.*
- [ ] Variants tables, column **Pruning**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Travel, The kernel, Double descent *Left open on 24 Dec 2026: proved for every model that is linear in its weights; open or only argued for twelve pages.*
- [ ] Variants tables, column **Forgetting**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Travel, The kernel *Left open on 24 Dec 2026: proved for every model that is linear in its weights; open or only argued for twelve pages.*
- [ ] Variants tables, column **Edge of stability**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, Double descent, The dimpled manifold, Convolution, Looped transformers, The lift, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton *Left open on 24 Dec 2026: proved for every model that is linear in its weights; open or only argued for fourteen pages.*
- [ ] Variants tables, column **Same kernel**: open for A model that learns, The egg carton transformer, Folds, The hyper egg carton, Depth against width, The dimpled manifold, Convolution, Looped transformers, Gated layers, Parity is a zigzag, A stack of sine layers, A trained wave series, A deep network in its kernel regime, Waves fitted to the primes, The position-score transformer; argued, to be proved or measured, for Double descent for the egg carton, Double descent *Left open on 24 Dec 2026: proved for every model that is linear in its weights; open or only argued for fourteen pages.*

### Training on paradoxical data (asked 19 Dec 2026)

The same `x` with two different `y`. In the five steps of `CLAUDE.md`. Done on 22 Dec 2026 as the page "Two labels, one input" (`book/connection-to-double-descent/contradicting-labels/`); the author agreed to the name "contradicting labels" in place of "paradoxical data".

- [ ] Contradicting labels: inputs of more than one dimension, and more than two classes *Left open on 24 Dec 2026: both claims are proved for labels that are numbers; the split of the squared loss for vector labels is argued, and two sections were not redone for many classes.*

### The open problems of the page on smoothing (asked 22 Dec 2026)

The author, 22 Dec 2026: "try to do the open problems in 'Heat: smoothing as a way to be less steep', then match the format similar to the double descent page", and "think of a more clearer name than 'Heat' it sounds like the physics term". The page is now "Smoothing: what blurring a curve buys and what it costs" (same folder, `book/connection-to-heat-and-smoothing/heat/`; the Lean names keep the word heat).

- [ ] The theorem for any function: why the peak of double descent gets lower as the squeeze folds a grid onto itself (measured, argued; and the failed prediction P2b about which squeeze is worst at a fixed number of weights) *Left open on 24 Dec 2026: measured only: even spacing of the stretched inputs lowers the peak; a proof needs a bound on the smallest singular value of a partial grid.*
- [ ] Smoothing: the claims "vanishes", "flat" and "warp" for a curve after heat that is not a sine (a sum of waves fades wave by wave, so the band is not one number) *Left open on 24 Dec 2026: proved for every finite sum of waves; open for a general curve and an infinite series, and the window has no formula.*
- [ ] Smoothing: the true worst error of a sum of waves within a tolerance (measured best time 0.093 for the two waves of the page, against 0.2701 for the bound) *Left open on 24 Dec 2026: the worst error over all phases is proved as a maximum over one shift; open for fixed phases, and the best time is found by numbers.*
- [ ] Smoothing: inputs of more than one dimension *Left open on 24 Dec 2026: slope and cost limits, one plane wave and the noise charge are proved; flat and vanishes for plane waves, sums of waves and whether the root of the dimension is sharp are open.*

### Polish, added on 19 Dec 2026

- [ ] The book written top down for the parts after Part I: the first page of each part is the main claim in full, with its diagram and its Lean statement, and points forward to the details *Left open on 24 Dec 2026: the first page of each of Parts II to XXX opens with the main claim; the diagram and the Lean block are linked and not moved up, and the last parts were not done.*

### Rules of thumb

- [ ] The directory `book/rules-of-thumb/` in the web site and the PDF (its pages use MathJax, which the site and the PDF do not load) *Left open on 24 Dec 2026: the pages are in the web site with MathJax; the PDF was never compiled with them, since the local LaTeX lacks a package.*
- [ ] The widget tried with a real mouse and in a wide window *Left open on 24 Dec 2026: tried in the browser pane with pointer events at 1600 by 900, and one link fixed; a person with a real mouse has not tried it.*

### Ideas, not priority (the author, 19 and 20 Dec 2026)

- [ ] Cycloidal looped transformers: the inner layers looped more often than the layers near the input and the output *Left open on 24 Dec 2026: run once on the processor: all four loop profiles reach 1.000, so the task is too easy to tell them apart; a harder task is open.*
- [ ] A `Float` version and a quantised version of `book/the-squiggly-line-theorem/slope/Sandwich.lean` *Left open on 24 Dec 2026: the quantised version is proved; for `Float` only the rounding of the mantissa is proved, and the measured sandwich fails by up to 22 units of rounding in 32 bits.*

### Found while reading every page (22 Dec 2026), not fixed

- [ ] An audit of the connections, a map of insights, the Lean axioms page: counts from older dates; the wishlist points at itself; the literature survey has entries with no authors or year *Left open on 24 Dec 2026: the self-pointer, the authors and the dates are fixed; the counts of the audit, of the insights and of the axioms page were not counted again.*
- [ ] Two folders `dimpled-manifold/` (the note) and `the-dimpled-manifold/` (the chapter) under one part: the names are easy to confuse *Left open on 24 Dec 2026: not renamed: the rename changes module paths, imports and web addresses while other work was writing in the folder.*

## The proposal of 15 Dec 2026

Added on 18 Dec 2026 from `book/proposals/proposal-20261215.md` (the author's asks of 11, 12 and 16 Dec
2026; "the details are Fable's to work out"). Each ask is worked in the usual five steps. An ask whose
claim turns out false in general ends as a conditional statement with a counterexample, and says so.

### Noise and the double descent curve

- [ ] Noise, still open: the amplification written pattern by pattern in Lean (the sum of use squared over strength); an estimate of the noise from one data set that removes the cross term; the same numbers over many draws of the inputs; a section in chapter 10 (step 5). The Lean was restyled on 18 Dec 2026 (step 4) *Left open on 24 Dec 2026: proved pattern by pattern and measured over 200 draws; the estimate of the residual has no cross term only when the features can express the clean labels.*

### Stubbornness and steadfastness

- [ ] Steadfastness, opened up: when the points learned last also resist longest (a point's learning speed uses its whole row of the kernel); the order under training, where the features move; pruning by steadfastness (chapter 45); `K[i, i]` against the influence of a point's own label; the chance that the set stays as a formula for independent points; the limits `(x² + 1/3)/2` and `1/2` in Lean; the Lean restyled (step 4) and a section in chapter 45 (step 5) *Left open on 24 Dec 2026: the average square and the influence bound are proved, the order under training is measured, one prediction failed; the chance that a set stays is argued and simulated.*

### When to stop training

- [ ] When to stop, still open: a factor for the discrepancy principle with one threshold for the whole residual (the theorems are pattern by pattern); the size of the held-out estimate's error in Lean (Hoeffding and a union bound; recalled so far); the test error at new inputs, which does not split along the patterns; curves that dip twice over the steps; the Lean restyled (step 4) *Left open on 24 Dec 2026: one threshold is proved to be within a factor of two of any earlier step; at new inputs only the split of the error is proved, no guarantee for a stopping rule.*

### Looped transformers and test-time compute

- [ ] Test-time compute, still open: the vote of more than three and its rate in Lean (recalled so far); the noisy checker in Lean (argued for bell-curve numbers and measured); how to split one budget between loops, steps and samples; samples from a model that is not a linear fit with dropout; a section in a chapter (step 5). The Lean was restyled on 18 Dec 2026 (step 4) *Left open on 24 Dec 2026: the vote of any number, the noisy checker and loops against samples are proved, one of four predictions failed; a budget that also pays for steps is open.*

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

- [ ] Lottery tickets: why the start matters where the features move, and why the ticket is free there and not with fixed random features (one seed so far) *Left open on 24 Dec 2026: measured with 3 seeds: the start matters through its signs; why a sign is not learned away is open.*
- [ ] Benign overfitting in a network whose features move (the kernel is fixed on the page) *Left open on 24 Dec 2026: measured with 5 seeds, and two of three predictions failed; the theorem of Frei, Chatterji and Bartlett is cited after reading; no theorem here.*
- [ ] Edge of stability: the way back from past the edge for a network (proved only for a product of two weights; argued for the measured network) *Left open on 24 Dec 2026: proved for two linear layers of any width with one label, and measured on a tanh network, where one of two predictions failed; no theorem for a network with an activation.*
- [ ] Edge of stability: why the sharpness of a network rises before it meets the edge (proved only that the strength of the product model grows while the output is short of the label) *Left open on 24 Dec 2026: the criterion is proved for any smooth model with one output, the climb for a linear network with one hidden layer, and it is proved false for a saturating unit; open for a network with an activation.*
- [ ] Forgetting remedies: why a trained wide network forgets less when a wider random layer leaves the similarity ratio where it is (forgetting at width 2 048 was 0.42 of that at width 32, one seed) *Left open on 24 Dec 2026: measured: the linearised network also forgets less when wide, so the cause is in the kernel at the start of the second task; why that kernel changes with width is open.*

## The proposal of 8 Dec 2026

Added on 8 Dec 2026 at the author's word. Each item points to a section of
[the proposal](../book/proposals/proposal-20261208.md), which gives the order of the week, the
predictions and the stop rules. A proof item is done when it is in `book/` and CI
checks it. A notebook item is done when it runs and its prediction has a verdict.

### Egg carton transformers (Priority 1)

- [ ] The older graphs of the book given "(lower is better)" or "(higher is better)" (rule of 8 Dec 2026 in `book/utils/WRITING.md`) *Left open on 24 Dec 2026: only two axes were labelled; 138 notebooks have an axis with no direction, and redrawing them needs reruns beyond the caps of this run.*
- [ ] Frequency domain: the softmax for a score that does not read the gap (open); a context with ends and a causal mask *Left open on 24 Dec 2026: ends and the causal mask were done, and a score of a gap part plus a key number plus a query number is proved; a score where query and key interact otherwise is open.*

### The ReLU case of double descent

- [ ] R5 (stretch, needs the graphics card): both layers trained *Left open on 24 Dec 2026: run on the processor: neither Adam nor Levenberg-Marquardt fitted the noisy labels at any width up to 256, so the prediction failed and the peak is untested.*

### One tutorial layout for every page

- [ ] Tutorial layout: the chapters of parts I to III *Left open on 24 Dec 2026: of the 16 pages only The kernel is laid out; each of the others needs numbered statements with a diagram and a key takeaway.*
- [ ] Tutorial layout: the remaining chapters *Left open on 24 Dec 2026: not converted: each chapter needs numbered statements and a new diagram notebook, a session for every few pages.*
- [ ] Tutorial layout: the note pages with Lean theorems, oldest first *Left open on 24 Dec 2026: not converted: about 100 pages with Lean, none checked against the full layout.*
- [ ] Tutorial layout: the remaining note pages *Left open on 24 Dec 2026: not converted: about 35 pages without Lean, for the same reason of size.*

## The notes in the book (asked 10 Dec 2026)

Added on 10 Dec 2026 at the author's word ("Why cant we release all the notes into the book and
iterate on it there? Its Early Access anyway", then "put it where it flows naturally as a book
would, assuming we make it into a polished page soon"). Every note of `book/notes/` is a page of
the book, at its place in the reading order, marked "Early access". The order is in
`book/tools/list_notes.py`.

- [ ] Polish the early access pages into full pages of the book, one at a time, in reading order (start with the pages after chapters 6 to 12) *Left open on 24 Dec 2026: 102 pages of the reading order are still early access, and each needs the full chapter standard; the item needs to be split into one per page.*
- [ ] PDF: the remaining lines that run past the margin (73 at the 10 Dec 2026 build, the worst a DOI string) *Left open on 24 Dec 2026: lines past the margin fell from 866 to 16 in a local build; the headers of the 18-column table and one paragraph line are left, and it was not checked with the toolchain of CI.*

## Book

- [ ] Chapter 26: every "recalled" claim checked against its paper *Left open on 24 Dec 2026: Rosenblatt and the margin bound were read and the page corrected; Novikoff 1962, Minsky and Papert 1969 and Wolpert 1996 could not be read.*
- [ ] Chapter 45: every "recalled" claim checked against its paper *Left open on 24 Dec 2026: eight sources were read and relabelled; McCloskey and Cohen 1989 and Robins 1995 could not be fetched.*
- [ ] Chapter 48: every "recalled" and "cited" claim checked against its paper *Left open on 24 Dec 2026: Kronecker, Voronin, Bagchi and Matsumoto were read and the page corrected; the bound of Garunkstis was not found in its source.*
- [ ] BibTeX: every citation of the book gathered in one shared file *Left open on 24 Dec 2026: `references.bib` is the one file, with 60 entries added; about 20 works named by author and year have no entry, and many claims have no key.*
