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

**ETA 2027-04-12.** 578.0 items are left. The pace so far is 37 items per working day (296 items ticked on 8 working days), and the project is worked on 1 day a week, so that is 15.6 more working days. That is a short history, and the items are not of equal size, so treat it as a guess, not a promise. 6 more items were ticked in overtime, outside the working day. They lower the items left and are not counted in the pace. As of 2026-12-23. The blue line is read from git (every commit that changed this list); the dashed line is the straight line to zero at that pace. When items are added to the list the blue line goes up; such a step is not counted in the pace.
<!-- burndown:end -->

## Done

This file lists what is left to do. An item that is done is ticked here and then moved, by
[`scripts/shard_progress.py`](../scripts/shard_progress.py), to the file of the week in which it was ticked, under
the heading it had here. A week starts on a Tuesday, the day of the weekly proposals. The items that are done
still count for the progress bar and the burn-down chart.

<!-- done:start -->
| Week of | Items done |
|---|---|
| [22 Dec 2026](progress-20261222.md) | 85 |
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

- [ ] Real architectures: a second batch of pieces (batch normalisation and its dependence on the batch, the causal mask and the key-value cache, the gates of a real `nn.LSTM`, weight tying of the embedding and the last layer)
- [ ] Real architectures: why a residual stack with a slope budget did not learn under plain SGD, and what repairs it
- [ ] Real architectures: whether a pre-norm stack whose layers are copies of one layer trains worse than one initialised layer by layer, and how nearly equal the pushes of the copies stay during training
- [ ] Real architectures: strides and pooling in the window theorem
- [ ] Real architectures: the first Adam step with `eps` above zero, and the steps after the first
- [ ] Real architectures: more than one seed and real data for what was measured (the depth-64 runs, the rank a LoRA adapter uses, the heads)
- [ ] Fixing a repository: a trial of the entries A16, A17 and F11 (a residual network with no normalisation, a convolutional repository, a LoRA fine-tune)
- [ ] Fixing a repository: finish trial C on nanoGPT, halted by the author on 23 Dec 2026 (in `trial/`: predictions, settings, reports and three full runs; the head-size-one run was cut at step 750, the run with no final normalisation was not started; no notebook output and no write-up)
- [ ] A model that removes guesswork (the author, 23 Dec 2026: "Building a model is easy ... We want a model which removes guesswork"): the network with a slope budget trained one block at a time by a closed-form solve, measured on a real task, with the table of practitioners' questions it answers
- [ ] A network with a slope budget: the slope limit of the assembled window-attention block (min gate, sparsemax over the offsets, clipped values) in Lean; the pieces and the weighted-average step are proved, and the block as first built measured 9.7 times its scale, so it needs a scaling that the proof gives
- [ ] A network with a slope budget: why the cap on the solved matrix keeps about one percent of each block's fit on characters (2.61 nats against 1.34 with Adam), and a rule for the budget or the depth that closes the gap with nothing to tune
- [ ] A network with a slope budget: a look-up task that a plain convolution stack cannot solve, to test attention from key, query and value channel groups (the first task was solved by the plain stack at 99.2%)
- [ ] A network with a slope budget: a readout trained with cross-entropy with nothing to tune (the loss is convex in the readout)
- [ ] A network with a slope budget: the largest singular value of a convolution computed exactly, and the model on images larger than MNIST
- [ ] A network with a slope budget: its row in the tables of the variants
- [ ] A network with a slope budget: what the second reader left: a figure for the section on the pieces, the Lean statement quoted for every name the page calls proved, the notebook headings on the page's section numbers, two diagrams with overlapping labels, and theorems for the rounding of the readout, the certificate after rounding and the whole stack run backwards
- [ ] A network with a slope budget: the width, the budget and the stopping depth by a rule (one width was run, digits force no least budget, and the stopping rule did not fire in 8 blocks)
- [ ] A network with a slope budget: that the hypotheses of the theorems hold for the weights as stored (the norms are checked in floating point, outside Lean)
- [ ] Scaling laws (the author, 23 Dec 2026: "dig into scaling laws and create a page on that"): the page, with the law for the data proved and measured
- [ ] Scaling laws: the law for inputs drawn at random instead of on a grid, and the lower limit (no method beats one over the dimension for the worst target)
- [ ] Scaling laws: an exponent for the width of a trained network
- [ ] Scaling laws: the law for the data with slope limits on the cube only (the theorem asks for them on the whole space), and why the measured exponent on digits (about a third) is far above one over the measured dimension (about fifteen)

### Proofs the pages of "What it connects to" leave open (found 23 Dec 2026)

Each rebuilt page sent back a list of claims that could have a Lean theorem. The ones proved on 23 Dec are on the pages. These are left, one item per page.

- [ ] Attention: a one-layer head's output crosses a level at most `n - 1` times; the best rate `1 / (n + d + 1)` for a linear head on in-context regression
- [ ] Adam and clipping: Adam with memory and `eps = 0` does not see a rescaling of the loss; decay inside the gradient is scaled by Adam and decoupled decay is not; rounding through a deep stack
- [ ] Cross-entropy: many classes on a linear model; on separable data the infimum is zero and is not attained; weight decay gives one minimiser; squared error on a sigmoid has a slope that vanishes for a confident wrong answer
- [ ] Dropout: the minimiser with many features `(AᵀA + v diag c) w = Aᵀ y`; the gradient is the plain gradient plus `2 v m w`; the keep mask as a probability measure with mean one and variance `(1 - p) / p`; the best drop rate; the length of the minimiser falls as the variance grows
- [ ] Convolution: `L` layers move by at most `(Σ|k|)^L` times the change of the input, and the bound is reached; the window of a strided stack; a shift by one is not carried by a stride; `U(S s) ≠ s` for some signal; aliasing of a cosine under a stride
- [ ] Graph networks and diffusion: a sparse graph mixes in blocks; a link to the input has a fixed point with a spread; a baseline changes the noise and not the average push; overlap of random directions by Chebyshev; an averaged model does not see the moves it was averaged over
- [ ] Normalisation: batch norm, layer norm and weight norm are scale invariant in the sense of `IS_SCALE_INVARIANT`; a step from `c w` at rate `η` is `c` times a step from `w` at rate `η / c²`
- [ ] Position embeddings: a 2 by 2 score matrix is shift invariant exactly when it is a rotation times a scale; a rotary attention layer does not change under a shift of every position; a strict bound on the sinusoidal overlap off the diagonal
- [ ] Fourier features: the slope of a Fourier-series lift is `√Σ(a_k k)²`; aliasing of a sampled wave; the variance of random features is at most `1 / D`; the Gaussian kernel for vectors; a lower bound on the lift distance
- [ ] The GAN game: the payoff `x y - p y² / 2` converges exactly when `m < p` and `c (2p - m) < 4`; optimistic gradient steps; running averages of the two players; the cross-entropy game on one point
- [ ] Ensembles and diffusion: Jensen for the log loss of an average; a blend of differing predictions is strictly better than the average member; the ideal denoiser tends to the mean of the examples at high noise, and to the mean of the nearest ones at low noise; a sampler with the ideal denoiser ends at a training example
- [ ] Nearest neighbours and k-means: k-means stops after finitely many rounds; the gradient of the contrastive loss in the query; with `n (2r)^d < 1` some point of the cube is farther than `r` from all `n` points
- [ ] The slope of a network: a ReLU applied coordinate by coordinate has slope limit one; a certificate from the lead over every other class; scaling one layer of a positive-homogeneous network leaves lead over product alone; the entropy of a softmax does not rise as it is cooled; the distance to a set is a critic of slope one
- [ ] The kernel trick: the two ridge matrices are invertible for a positive decay; the leave-one-out error `c_i / (G⁻¹)_ii`; after any number of gradient steps the model is the start plus a sum of kernels at the examples; a matrix with `cᵀ K c ≥ 0` is `A Aᵀ`
- [ ] The information bottleneck: errors are at least the inputs that share a place with a commoner label; the entropy of a layer is at most `log₂` of its places and does not rise under a further layer; a one-to-one layer keeps every place apart
- [ ] The perceptron: no free lunch as a count over labellings for a learner that does not see the label at `x`; the margin of a unit direction is the distance to the boundary; scaling every example leaves the mistakes alone; a sure label has cross-entropy below any `ε` at some finite scores
- [ ] Code length: the Occam bound for prefix-free rule descriptions; the chances of a next-label predictor add to one over all strings; the length of Laplace's rule; exactly `2^L` inputs fold to a level strictly between 0 and 1 and `2^(L-1) + 1` fold to zero
- [ ] Storage capacity: Cover's count of the labellings a line through the origin can make; independent feature rows fit any labels; at most `(units + 1) / 2` sharp turns; softmax recall within `(n - 1) exp(-gap / T)` of the stored key; a table of rank `d` is at least `√(n - d)` from the identity
- [ ] Radial basis functions: the bump matrix of distinct points is positive definite; ridge heights are at most `‖y‖ / λ`; the leave-one-out error; the slope limit of the unit bump is exactly `exp(-1/2)`; the far-from-centres bound in a normed space
- [ ] Signed distance functions: `sign(y - model x)` times the distance has slope limit one; where the distance to a closed set is differentiable its gradient has length one; a full step to a nearest point lands on the set; a sphere-tracing sequence never passes the first hit
- [ ] Neural collapse: unit vectors with every pair at most `-1/(K-1)` add to zero and have every pair equal to it; such vectors exist in `K - 1` dimensions and not in fewer; some pair is at most `√(2K/(K-1))` apart; three unit vectors that add to zero have every pair at `-1/2`
- [ ] Why image models miscount: with `m` copies of one count and `n < m` of the next, the ideal denoiser at the rare count is pulled below half way exactly when the noise is above `gap / √(2 ln(m/n))`; the low-noise bound with duplicates; at an input half way the output is `a + gap n / (m + n)`; the smoothed zero-noise step has the half-way point as its only fixed point; the tighter window of a stack
- [ ] The sources these pages name without a key: add them to `references.bib` and cite them (the list is in each page's section "What is not shown here" or its last report)

### Top priority (21 Dec): Fable reviews the variants tables

- [ ] The strided layer on whole-number positions: past some number of strides the nearest distance grows again (measured, 23 Dec 2026); the bound in terms of the wavelength and the spacing of the samples, in Lean
- [ ] A row of bumps with a random shift as a Lean instance of the theorem for any function
- [ ] A trained ReLU network as a row of the tables (the habit cells of Folds wait for it)
- [ ] What the loss cannot see as a row (a network with one hidden layer, dial width): decide

Placeholder rows (the author, 22 Dec 2026: "create placeholder models/pages for which the n/a becomes open and put that in todo"). Every n/a cell of the tables now names the row where its question is asked. Where the book had no such model, a placeholder page was made, with every cell open. Each is to be worked in the five steps, and its cells filled:

- [ ] Placeholder: a stack of sine layers (`book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md`), for depth separation and skip and norm of the sine, a model that learns, the wave series and the two placeholders with one layer
- [ ] Placeholder: a trained wave series (`book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md`), for the training cells of the wave series
- [ ] Placeholder: a deep network in its kernel regime (`book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md`), for depth separation and skip and norm of travel, the kernel, double descent and double descent for the egg carton
- [ ] Placeholder: waves fitted to the primes (`book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md`), for the training cells of the waves of the primes; check the source first
- [ ] False vacuum: the frequency `√(2 × (energy − V))` for a smooth landscape, proved or bounded, and the count of zeros (Sturm) proved
- [ ] False vacuum: the three predictions that failed through their wording (the count of zeros on a grid, what gets through the hump read past its far edge, the flat-pieces residual with the grid's own frequency), written again and run
- [ ] A denoiser that runs heat backwards: the three checks that failed as written (C3, C11, C13), written again with tolerances that fit and run
- [ ] A denoiser that runs heat backwards: weight decay in a network against more noise (the failed prediction P3), with the decay on the last layer only and more seeds
- [ ] A denoiser that runs heat backwards: depth for a denoiser of points in many dimensions (open), and normalisation (not studied)
- [ ] A denoiser that runs heat backwards: the slope of the ideal denoiser in several dimensions (the weighted covariance over the noise squared), in Lean
- [ ] A denoiser that runs heat backwards: the density of noisy points is the heated density of the training points, in Lean, so that Tweedie's formula is stated for heat (22 Dec 2026: done for a bell only, `a_bell_with_noise_added_is_a_wider_bell`)
- [ ] A denoiser that runs heat backwards: the failed prediction about `sin(12x)` (ratio 2.93 against 3), with more training points and more seeds
- [ ] A denoiser that runs heat backwards: a network trained until it copies its training set, and the order in which the gentle and the steep parts are learned (the rows Benign overfitting and Spectral bias, now one network and one seed)
- [ ] A tent stack on a clock: the questions still marked "not yet" in Section 15 (batch size, delayed generalisation on the clock, Adam and cross-entropy, how the noise part falls with more training places)
- [ ] A tent stack on a clock: the wrong-label finder on a hard case (errors near the size of the noise, a target the waves do not contain)
- [ ] A tent stack on a clock: `TentClock.lean` in the style of `book/notes/lean/STYLE.md`, by a helper (step 4)
- [ ] A tent stack on a clock: the loss of the whole trained layer is the sum of the losses of its directions, in Lean (recollected; the matrix denoiser is proved, the layer written in its directions is not)
- [ ] A tent stack on a clock: the test error past the threshold with amplitudes that are not equal (proved: at most the noise in the weights; measured: it falls) and the part that comes from the clean labels
- [ ] A tent stack on a clock: the covering bound on the nearest distance on a clock, `2 / (3 × √(π × n))`, in Lean (23 Dec 2026: argued on the page, and measured at 1.12 times the bound on two new clock sizes, which is why the distance is level past the squeeze `√(n / 2)`)
- [ ] A tent stack on a clock: the checks that failed as written (the control of C2, C18, C21a), written again with tolerances and controls that fit, and run
- [ ] A tent stack on a clock: the same row for cross-entropy, and for a stack whose layers are trained too (the page [A deep network in its kernel regime](../book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) holds that case)
- [ ] The position-score transformer as a row: its 17 cells are open; a run that varies the squeeze, the depth, and the skips
- [ ] The sources of the five placeholders are recollected: check each against the paper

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

### First priority (18 Dec): with the skill and a repository, Claude fixes the hyperparameters

- [ ] Fixing a repository: which of the four changes on MNIST gives the gain (one change at a time, three seeds)
- [ ] Fixing a repository: a second feed-forward repository, trained with plain gradient descent, where O1 or O2 changes the learning rate
- [ ] Theory of training a recurrent model (the author, 22 Dec 2026: "We havent done much theory crafting with RNNs let alone LSTMs"): what the book can say about the learning rate of an RNN or an LSTM
- [ ] Fixing a repository: when O1 lowers a rate, is half the ceiling the right place (a rate 22% above the ceiling is cut by 59%)
- [ ] Fixing a repository: whether clipping is why the language model at rate 20, above the ceiling of O1, did not grow (41 of 100 gradients were clipped; the cause was not tested)
- [ ] Fixing a repository: a threshold barely passed (the size at 1.9998 against 2, the dead share at 0.116 against 0.1) decides as firmly as one passed by far
- [ ] Fixing a repository: recurrent models (no layer gains, dropout inside `nn.LSTM` not seen), and a repository that trains with Adam
- [ ] Fixing a repository: the trial notebook reads its records from the folder of the clone; make it read `trial/` and run again with the tool of today

### Training on paradoxical data (asked 19 Dec 2026)

The same `x` with two different `y`. In the five steps of `CLAUDE.md`. Done on 22 Dec 2026 as the page "Two labels, one input" (`book/connection-to-double-descent/contradicting-labels/`); the author agreed to the name "contradicting labels" in place of "paradoxical data".

- [ ] Contradicting labels: why the score at the contradicted input swings under plain gradient descent with cross-entropy, and whether training reaches the floor
- [ ] Contradicting labels: the readings given for the two failed predictions of Section 6 (when the weights start to grow, the gap at which weight decay gives up)
- [ ] Contradicting labels: naming the wrong label by counting the flagged pairs it is in; how to choose the slope limit and the tolerance of the rule on real data
- [ ] Contradicting labels: a stronger weight decay against merging, and early stopping
- [ ] Contradicting labels: inputs of more than one dimension, and more than two classes
- [ ] Contradicting labels: the Lean file was written in the house style in one pass; a second reader for the style (step 4)

### The pages of "If you train models", to the quality of the double descent page and with everything proved (asked 22 Dec 2026)

The author, 22 Dec 2026: "bring all the pages mentioned under 'If you train models' in README.md upto quality and proving everything". Three helpers read the 20 pages against the double descent page (22 Dec 2026): about 230 claims are not proved, about 160 of them were judged within reach of Lean.

- [ ] Small steps: `N × (1 − cos(distance / N)^N)` tends to `distance² / 2`; more plates never hurt for any number of plates within a right angle; the lag `speed / stiffness` of a moving quadratic well
- [ ] Bias and variance: the split for many directions with uncorrelated noise; the best floor for two directions (the root of the stated equation, and that it is the only one); the theorem of the best decay as a statement about a real fit with random noise
- [ ] Compute budget: the best parameter count in closed form, that it is the only minimiser, and the growth `budget ^ (b / (a + b))`
- [ ] Same kernel: gradient descent tends to the fit formula below the edge; a bound for every step when the kernels nearly agree; rotated features give equal answers under momentum and weight decay; the bound on the inverse from the smallest eigenvalue (now assumed); one example where Adam gives different answers
- [ ] Travel: with tight features and a kernel that grows, the bigger model's travel is strictly smaller; the number of gradient steps bounded above and below from the strengths; some move attains the slope bound
- [ ] The compute budget: a model term derived from a bound, not chosen
- [ ] Batch size: any number of batches, as one theorem
- [ ] Flat minima: the same for a layer of many units
- [ ] Skips and normalisation: a branch of slope one that merges two inputs; the angle after `n` plates with a bypass halves its tangent each time and never reaches zero; the length after `n` such plates grows without limit
- [ ] Slope: the two-labels floor on any metric space, and that some model reaches it; the smallest move when a label is attained
- [ ] What the loss cannot see: equal first two moments give equal expected squared error; a ReLU network of any depth has expected squared output `2 × |x|² / d_in`; an output bias adds its mean square
- [ ] Pruning and forgetting: the weights never move farther than the travel when a fit exists (without "must be fitted"); one new input moves the weights by exactly `(error / |features|²) × features`
- [ ] Signals through depth: weights of mean zero and variance `v` give a unit of mean square `v × |x|²`, and half of it after a ReLU; layers of norm at most `g` grow the output and the gradient by at most `g ^ depth`; a stack of sigmoid layers has slope at most `(|w| / 4) ^ depth`
- [ ] Edge of stability and spectral bias: under the momentum edge every state tends to zero; the balanced step swaps two points over the edge
- [ ] Flat minima: a positive rescaling of each weight keeps the Hessian scaled by the weights; for `L` weights in a row the least sharpness of a fit, reached when the weights are equal in size
- [ ] Fitting the noise without paying: repeated features give the same shortest fit; the share of noise an orthogonal projection of rank `D` keeps is `D / n`
- [ ] Weight decay and early stopping: descent with decay tends to the ridge fit along every direction; tight spare features of strength `decay` answer as ridge does for any labels; the kept share against `strength / decay` on both sides
- [ ] Lottery tickets: the cost of deleting one weight when features overlap, `w² / (2 × (H⁻¹)_qq)`, and `H_qq × (H⁻¹)_qq ≥ 1`; with equal strengths the order of the weights is kept through training from zero
- [ ] Double descent as the travel peak: travel squared as the sum of `residual² / strength` over the patterns, and its mean under noise; adding a training row never raises the weakest strength while rows are fewer than features; where the peak sits against the rank for features that are not independent (random ReLU features peaked at 129, not at 20)
- [ ] The dimpled manifold: weight decay, noise, the worst step and two layers on a curved sheet (proved for a flat sheet only)
- [ ] Depth against width: one hidden layer needs slope over error units, as a lower bound (the upper bound is proved)

### The open problems of the page on smoothing (asked 22 Dec 2026)

The author, 22 Dec 2026: "try to do the open problems in 'Heat: smoothing as a way to be less steep', then match the format similar to the double descent page", and "think of a more clearer name than 'Heat' it sounds like the physics term". The page is now "Smoothing: what blurring a curve buys and what it costs" (same folder, `book/connection-to-heat-and-smoothing/heat/`; the Lean names keep the word heat).

- [ ] Two labels, one input: measure a model that is given the source of each answer as an input, on planted contradictions (the advice of rule N8 is argued, not measured)
- [ ] The theorem for any function: the Lean of 22 Dec restyled by a helper (step 4): `SqueezeRobustness.lean`, `SqueezeTraining.lean`
- [ ] The theorem for any function: the clock of a squeezed Fourier series on random inputs (measured on 256 random inputs; proved only for evenly spaced inputs)
- [ ] The theorem for any function: why the peak of double descent gets lower as the squeeze folds a grid onto itself (measured, argued; and the failed prediction P2b about which squeeze is worst at a fixed number of weights)
- [ ] The theorem for any function: robustness after training against the squeeze on more than one network, data set and seed (one run: no loss at the squeezes 4 and 16)
- [ ] Smoothing: the average nearest distance of a heated sine goes to the average label size, in Lean (proved at each data point; the average needs the labels to have a finite average size and the distance to be measurable in the phase)
- [ ] Smoothing: the claims "vanishes", "flat" and "warp" for a curve after heat that is not a sine (a sum of waves fades wave by wave, so the band is not one number)
- [ ] Smoothing: prove in Lean that the ramp cut off at the bound has the largest heated slope of its class, `slope_limit × erf(bound / (slope_limit × √(4 × time)))` (argued; a linear programme agrees to 5 parts in a million)
- [ ] Smoothing: the closed form of the average capped distance, in Lean
- [ ] Smoothing: the true worst error of a sum of waves within a tolerance (measured best time 0.093 for the two waves of the page, against 0.2701 for the bound)
- [ ] Smoothing: training with noisy inputs against smoothing after training, on more seeds and on a trained network (one seed, two designs, and the order changed with the design)
- [ ] Smoothing: inputs of more than one dimension
- [ ] Smoothing: `HeatExact.lean` and `HeatFourClaims.lean` were written in the house style in one pass; a second reader for the style (step 4)

### A Sonnet pass over this file, then a Fable check (planned 18 Dec 2026)

- [ ] A Sonnet model at high effort goes through every item of this file: it does the item, or skips it and leaves a line that says why
- [ ] How the list of theorems not yet checked by Fable is made, and where the mark "not yet checked by Fable" of a theorem is kept
- [ ] Fable checks every new theorem of the Sonnet pass: that the Lean statement says what the plain-English claim says, that the proof is not a trick, and that the page and the glossary use it as it is; a rejected theorem goes back to unticked with the reason

### Polish, added on 19 Dec 2026

- [ ] The box "Why it matters / Where it fits" on every page of the reading order after Part I, part by part (`python scripts/check_big_picture.py` lists the pages without one); then `--strict` in CI
- [ ] The book written top down for the parts after Part I: the first page of each part is the main claim in full, with its diagram and its Lean statement, and points forward to the details

### Carried over from 15 Dec, and not an item yet

- [ ] Wrong label or hard sample: measure a hard sample placed exactly at the tip of the bump (the prediction about harm failed on 18 Dec for a narrow bump)

### Rules of thumb

- [ ] The directory `book/rules-of-thumb/` in the web site and the PDF (its pages use MathJax, which the site and the PDF do not load)
- [ ] The widget tried with a real mouse and in a wide window

### Experimental backing for the Fourier series sine model (asked 19 Dec 2026)

- [ ] An audit, as a table: every theorem about the Fourier series sine model, its page, and the notebook cell that tests it with numbers, or "no experiment"
- [ ] An item here for every theorem of that table with no experiment

### Ideas, not priority (the author, 19 and 20 Dec 2026)

- [ ] Weight-space editing: what changes in the function when a weight, a row or a direction of a trained network is moved, and what the book's results say about it
- [ ] Finite precision against the axiom of choice: selected theorems again with floating-point numbers and quantised weights, so that the proof needs no choice
- [ ] Cycloidal looped transformers: the inner layers looped more often than the layers near the input and the output
- [ ] Token-space test-time compute for egg carton models, beside the looped (latent-space) form
- [ ] A `Float` version and a quantised version of `book/the-squiggly-line-theorem/slope/Sandwich.lean`
- [ ] The notation `₣` for `Float`: the file that holds it, how the glyph looks on the site and in the PDF, and a sentence that it is a label only
- [ ] The price of slope, in four cases: what is forgone when a curve buys nearness with slope, on the page Slope, or drop the word "currency"

### The author's review of the site, 20 and 21 Dec 2026

- [ ] The sine page: "The idea" and "The statement" merged into one, keeping the table of the claims against the conjecture
- [ ] A model that learns: say whether its sum of sines is a Fourier series or a DFT, and link the wave series chapter
- [ ] A model that learns: into early access, and a second pass (why the frequencies are not learned; numbers shown in a graph and not read off one in a sentence; the format of `book/WRITING.md`)
- [ ] The egg carton page: back into early access (diagrams and other parts of the format are missing)
- [ ] The egg carton page: a link on "What is not shown" in the line "(**Proved**, with the limits in "What is not shown".)"
- [ ] The egg carton page: `egg_carton.marginal` explained where it first appears, before the code
- [ ] The egg carton page: why the statement has `amplitude frequency_x frequency_y` and no phases and no separate amplitudes, said before the code, or the statement changed to the form the reader expects
- [ ] The egg carton page: what belongs to the hyper egg carton and to the egg carton transformer moved to their own chapters; the page grouped by kind (the proofs together, the Python and the graphs together)
- [ ] Double descent for the egg carton: another pass in Lean (list what can be proved, and prove it)
- [ ] Folds, first paragraph: "Part I was about curves. Part II is about networks." removed, with a link to the Parameters claim of the chapter Two distances

### Housekeeping from 2 Dec, and not an item yet

- [ ] The long-context notebook (positions that carry over): one stored assertion error and one missed prediction
- [ ] Lean files ported on 18 Dec: statement lines longer than 80 columns, which book pages quote

### Found while reading every page (22 Dec 2026), not fixed

- [ ] Chapter numbers and part numbers left in prose: the prerequisites of Double descent ("10 (the kernel), 20, 43, 44"), the glossary, the preface ("every chapter from 17 on"), Heat ("part VI"), The perceptron ("Part VII"), Two players ("Part IV"), The lift ("Part I was about"), What is not here, and 110 link labels of the rules of thumb
- [ ] "In the repository" lines that link the page to itself as its note: gated layers, parity is a zigzag, layers as polarizers, depth against width, signals through depth, weight decay and early stopping, pruning and forgetting, the wave series, symmetry
- [ ] One citation key twice in a sentence, or the wrong key: the distance field and signed distance (`park2019deepsdf`), the landscape and mode connectivity (`garipov2018loss`), amplification (`anthony2017thinking`), symmetry (`vanlaarhoven2017l2`), depth against width (`telgarsky2016benefits`), batch size (`goyal2017accurate`), attention as one step of training (Zhang, Frei and Bartlett under the key of von Oswald)
- [ ] Figures stored in the folder of another page: depth against width, Adam, batches, dropout, symmetry, two players, capacity and compression, the landscape, parity is a zigzag, layers as polarizers, the first graph of Double descent
- [ ] Pages that say something is not in Lean when it is: the heat equation note (`HeatEquation.lean`, `HeatSandwich.lean`, and old paths), same kernel ("nearly the same kernel is open"), pruning and forgetting (the bound along a pattern), amplification (names none of the theorems of `Amplification.lean`; "Statement 3" has no heading; "Statement 4" should be 5)
- [ ] Depth against width: the by-hand example, the diagram and the answer to "Check yourself" use the weaker bound of `depth_separation` where the page's own `depth_separation_one_unit_per_inner_grid_point` gives more; rule S9 of the rules of thumb says `2^L` units, which is not what is proved
- [ ] The kernel: the table of "Double descent" and "Run it yourself" give different numbers for the same run; Travel: "the four claims" means two things on one page
- [ ] The position-score transformer: the introduction says the measurements "will go" in Section 3, which has them; Looped transformers: two headings "Keeping every loop's output"
- [ ] Packed discs: the trained honeycomb accuracy is 0.147, 0.179 and "0.15" in three places; the rubber disc plate page is older than packed discs
- [ ] An audit of the connections, a map of insights, the Lean axioms page: counts from older dates; the wishlist points at itself; the literature survey has entries with no authors or year
- [ ] Two folders `dimpled-manifold/` (the note) and `the-dimpled-manifold/` (the chapter) under one part: the names are easy to confuse
- [ ] Doubled words and clumsy link texts left by the conversion of chapter numbers ("the the chapter", "[the chapter “Nearness”, nearness]"): preliminaries, the slope of a network, positions that carry over, pruning and forgetting, the formulas of the rules of thumb

## The proposal of 15 Dec 2026

Added on 18 Dec 2026 from `book/proposals/proposal-20261215.md` (the author's asks of 11, 12 and 16 Dec
2026; "the details are Fable's to work out"). Each ask is worked in the usual five steps. An ask whose
claim turns out false in general ends as a conditional statement with a counterexample, and says so.

### Noise and the double descent curve

- [ ] Noise, still open: the amplification written pattern by pattern in Lean (the sum of use squared over strength); an estimate of the noise from one data set that removes the cross term; the same numbers over many draws of the inputs; a section in chapter 10 (step 5). The Lean was restyled on 18 Dec 2026 (step 4)

### Is it worth going beyond the double descent wall?

- [ ] The two sides, still open: why the waves put the best left model at a third when the Gaussian model says half (the target's energy does fall as one over the square); a section in chapter 10 (step 5). The Lean was restyled on 18 Dec 2026 (step 4)

### Stubbornness and steadfastness

- [ ] Steadfastness, opened up: when the points learned last also resist longest (a point's learning speed uses its whole row of the kernel); the order under training, where the features move; pruning by steadfastness (chapter 45); `K[i, i]` against the influence of a point's own label; the chance that the set stays as a formula for independent points; the limits `(x² + 1/3)/2` and `1/2` in Lean; the Lean restyled (step 4) and a section in chapter 45 (step 5)

### When to stop training

- [ ] When to stop, still open: a factor for the discrepancy principle with one threshold for the whole residual (the theorems are pattern by pattern); the size of the held-out estimate's error in Lean (Hoeffding and a union bound; recalled so far); the test error at new inputs, which does not split along the patterns; curves that dip twice over the steps; the Lean restyled (step 4)

### Looped transformers and test-time compute

- [ ] Test-time compute, still open: the vote of more than three and its rate in Lean (recalled so far); the noisy checker in Lean (argued for bell-curve numbers and measured); how to split one budget between loops, steps and samples; samples from a model that is not a linear fit with dropout; a section in a chapter (step 5). The Lean was restyled on 18 Dec 2026 (step 4)
- [ ] Looped networks: a section in a chapter (step 5)
- [ ] Looped attention with scores that depend on the tokens: is the mixed-in layer still a shrinking layer, and under what bound on the scores
- [ ] A trained looped model: does the trained layer shrink or fold, and do more loops than it was trained with help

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
- [ ] Lottery tickets: the loss after the best retraining for any Hessian (the weight squared over twice its entry in the inverse Hessian), in Lean; it is measured only
- [ ] Lottery tickets: the failed prediction (the cost order against the size order at 50% deleted), with the exact diagonal of the Hessian and more seeds
- [ ] Lottery tickets: why the start matters where the features move, and why the ticket is free there and not with fixed random features (one seed so far)
- [ ] Dimpled manifold: `DimpleTraining.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Dimpled manifold: a first-layer weight that reads a coordinate that is zero on all data does not train, for a whole layer and any later layers, in Lean (proved for one unit, measured for 64)
- [ ] Dimpled manifold: the two failed predictions (the local slope and the smallest step; the share of the slope off the sheet), with more seeds and a classifier
- [ ] Dimpled manifold: why the later layers grow in training, which is what makes the slope across large
- [ ] Benign overfitting: `JunkFeatures.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Benign overfitting: the damage `n / (D − n − 1)` for Gaussian junk, in Lean (recollected and measured; Theorem 3 gives the rate for one overlap only)
- [ ] Benign overfitting: junk that is related between inputs (tempered overfitting): when it is harmless, with a verified reference
- [ ] Benign overfitting in a network whose features move (the kernel is fixed on the page)
- [ ] Spectral bias: `StoppingTime.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Spectral bias: a condition on the strengths and the amounts under which the error at new inputs must turn twice (Theorem 2 is one example; the prediction P4 failed at one signal size and the shape appeared at larger ones)
- [ ] Spectral bias: a real grokking run, to tell a weak direction's long clock from a change of the features
- [ ] Spectral bias: why the smooth directions of a ReLU network are the strong ones (recollected; measured for one network, one seed)
- [ ] Edge of stability: `ProductModel.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Edge of stability: the failed prediction P1 (a start at 1.5 times the edge landed at 0.22 times it): a formula or a bound for where the product model lands as a function of the start
- [ ] Edge of stability: the failed prediction P5 (with momentum 0.9 the sharpness did not rest at `3.8 / lr`): a longer run, more seeds, and what level it rests at
- [ ] Edge of stability: the way back from past the edge for a network (proved only for a product of two weights; argued for the measured network)
- [ ] Edge of stability: why the sharpness of a network rises before it meets the edge (proved only that the strength of the product model grows while the output is short of the label)
- [ ] Flat minima: `LayerRescaling.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Flat minima: the failed prediction P2 (flatter networks had the larger gap, rank correlation −0.73, twelve networks, one seed): repeat with more seeds, training to a loss of zero and a task with a wider range of gaps
- [ ] Flat minima: the floor of the sharpness over all scalings of the layers of a deep ReLU network (proved only for two weights)
- [ ] Flat minima: why a flat place should mean a small gap (argued), with the units fixed
- [ ] Forgetting remedies: `ForgettingRemedies.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Forgetting remedies: the two predictions that were not testable (the network forgot under 5 points): a harder pair of tasks, more seeds, and the same predictions again
- [ ] Forgetting remedies: why a trained wide network forgets less when a wider random layer leaves the similarity ratio where it is (forgetting at width 2 048 was 0.42 of that at width 32, one seed)
- [ ] Forgetting remedies: how much of the curvature the diagonal penalty keeps, and when that is enough
- [ ] Mode connectivity: `ShuffledUnits.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Mode connectivity: the failed prediction (the lined-up hill at width 512 was 0.51 of that at width 32, at most 0.5 predicted; one seed): more seeds and more widths
- [ ] Mode connectivity: the hill for a network with an activation (only the shuffle is proved for one), and a curved path for more than two hidden units
- [ ] Mode connectivity: the control of the shuffle check counted shuffles that moved no unit (98.4% where 99% was written); draw only shuffles that move a unit
- [ ] `book/connection-to-the-shape-of-a-network/neural-collapse/README.md` (neural collapse)
- [ ] `book/connection-to-the-shape-of-a-network/information-bottleneck/README.md` (the information bottleneck)
- [ ] `book/connection-to-similarity-and-counting/same-kernel-early-access/README.md` (the platonic representation hypothesis)
- [ ] `book/fundamentals-depth-against-width/depth-against-width/README.md` (depth separation)
- [ ] `book/fundamentals-depth-against-width/depth-against-width/README.md` (universal approximation)
- [ ] `book/fundamentals-signals-through-depth/signals-through-depth/README.md` (vanishing and exploding gradients)
- [ ] `book/fundamentals-skips-and-normalisation/skip-and-norm/README.md` (skip connections and normalisation)
- [ ] `book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md` (weight decay)
- [ ] `book/fundamentals-bias-and-variance/bias-variance/README.md` (bias and variance)
- [ ] `book/fundamentals-batches-small-steps-and-budgets/batch-size/README.md` (the linear scaling rule for batch size)
- [ ] `book/connection-to-the-shape-of-a-network/capacity/README.md` (storage capacity)
- [ ] `book/connection-to-the-shape-of-a-network/code-length/README.md` (compression and code length)
- [ ] `book/fundamentals-batches-small-steps-and-budgets/compute-budget/README.md` (the Chinchilla scaling rule)
- [ ] `book/fundamentals-classification/cross-entropy/README.md` (softmax and cross-entropy)
- [ ] `book/connection-to-regularisation-losses-and-games/gan-game/README.md` (the GAN game)
- [ ] `book/fundamentals-dropout-noise-and-other-regularisers/dropout/README.md` (dropout)
- [ ] `book/fundamentals-attention/attention-one-step-of-training/README.md` (attention and in-context learning)
- [ ] `book/connection-to-the-shape-of-a-network/signed-distance/README.md` (signed distance functions)
- [ ] `book/connection-to-the-shape-of-a-network/kernel-trick/README.md` (the kernel trick)
- [ ] `book/connection-to-the-shape-of-a-network/fourier-lift/README.md` (Fourier features and position signals)
- [ ] `book/connection-to-the-shape-of-a-network/position-embeddings/README.md` (position embeddings)
- [ ] `book/fundamentals-convolution/convolution-stride-and-upsampling/README.md` (convolution)
- [ ] `book/connection-to-similarity-and-counting/nearness-in-use/README.md` (nearest neighbours, k-means and contrastive learning)
- [ ] `book/connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md` (graph networks, diffusion schedules and guidance)
- [ ] `book/connection-to-similarity-and-counting/counting-six-fingers/README.md` (why image models miscount)
- [ ] `book/connection-to-the-shape-of-a-network/radial-basis/README.md` (radial basis functions)
- [ ] `book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md` (the perceptron, XOR and no free lunch)
- [ ] `book/connection-to-the-shape-of-a-network/network-slope/README.md` (adversarial examples and temperature)
- [ ] `book/connection-to-ensembles-and-diffusion/averaging/README.md` (ensembles and diffusion)
- [ ] `book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md` (normalisation)
- [ ] `book/fundamentals-adam-adamw-and-clipping/step-rules/README.md` (Adam, clipping and low-rank training)
- [ ] `book/fundamentals-signals-through-depth/signals-through-depth/README.md` (He initialisation)
- [ ] `book/connection-to-transformers/looped-transformers/README.md` (looped transformers and test-time compute; written 18 Dec 2026 in the layout of the model page, and linked from that paragraph of `README.md` as the author asked; needs the second reader)

## The proposal of 8 Dec 2026

Added on 8 Dec 2026 at the author's word. Each item points to a section of
[the proposal](../book/proposals/proposal-20261208.md), which gives the order of the week, the
predictions and the stop rules. A proof item is done when it is in `book/` and CI
checks it. A notebook item is done when it runs and its prediction has a verdict.

### Egg carton transformers (Priority 1)

- [ ] The older graphs of the book given "(lower is better)" or "(higher is better)" (rule of 8 Dec 2026 in `book/utils/WRITING.md`)
- [ ] Frequency domain: the softmax for a score that does not read the gap (open); a context with ends and a causal mask
- [ ] Frequency domain: a trained head stored as waves, with the product done on the waves
- [ ] Position-score transformer: the name changed in `egg_carton_vs_regular.ipynb` after its run, and the verdicts written into its page

### The hyperdimensional egg carton (Priority 2)

- [ ] Hyper egg carton: does a folding construction fill a `d`-cube
- [ ] Hyper egg carton: the Lean restyled by a helper

### Rubber discs: the pressure comes from the walls

The two open "discs that touch" items of the second priority above are items 2 and 3 of this section of the proposal.

- [ ] The animation's middle panel shows the walls, the packing and the force chains

### The platonic representation hypothesis

- [ ] K3: a notebook, kernel agreement against curve distance through the threshold, the models matched by rank (after R2), and the prediction has a verdict
- [ ] K4: a section of chapter 42, "The same kernel draws the same squiggly line"

### A loss that measures travel

- [ ] T4: a section of chapter 5, "A loss that can see the squiggle", and a note on claim 3 in chapter 1

### The ReLU case of double descent

- [ ] R2: does the rank predict the peak, across the families and input dimensions
- [ ] R3: the whole spectrum against the test error at 513 units
- [ ] R4: column scaling and a ridge
- [ ] R5 (stretch, needs the graphics card): both layers trained
- [ ] The ReLU section of the double-descent note rewritten from R1 to R4, and a section of chapter 10 after R2

### One tutorial layout for every page

- [ ] The layout written once in `book/WRITING.md`, with the double-descent note as the golden example
- [ ] Tutorial layout: every page under `book/notes/` (asked by the author on 8 Dec 2026: the layout of the double-descent note for all pages)
- [ ] Tutorial layout: `why-networks-obey-it/the-kernel/README.md`
- [ ] Tutorial layout: `front-and-back-matter/preliminaries/README.md`
- [ ] Tutorial layout: the chapters of parts I to III
- [ ] Tutorial layout: the remaining chapters
- [ ] Tutorial layout: the note pages with Lean theorems, oldest first
- [ ] Tutorial layout: the remaining note pages

### Housekeeping

`scripts/snake_relu.py` to a notebook, the optics notebook link from chapter 12 and the Lean style pass are listed further down.

- [ ] The "Key insights" blocks of literal text removed from `rnn_snake.ipynb` and `transformer_snake.ipynb`, with the image the first lists and never writes

## Solitons (noted 8 Dec 2026)

Added on 8 Dec 2026 at the author's word ("Add to todo if any connections can be made with
squiggly line and https://en.wikipedia.org/wiki/Soliton"). A soliton is a wave that keeps its
shape as it travels, because the medium's spreading and its nonlinearity cancel. The
connections below are **recalled** physics set beside pages of this repository; none is proved
or measured here yet. Each is worked in the usual five steps, and each can end with the
verdict "only a likeness".

- [ ] The kink on a one-line egg carton: plain English. A chain of springs resting on `1 - cos(position)` (the sine-Gordon equation, and the Frenkel-Kontorova model of a crystal dislocation) has a still solution `4 arctan(exp(x))` that steps from one dimple to the next. Say what this is in the egg carton model's words, and what it is not
- [ ] The kink, Lean: `4 arctan(exp(x))` solves `curve'' = sin(curve)` and goes from 0 to a full turn (checked with numbers on 8 Dec 2026: residual 1e-6, energy 8.000)
- [ ] The kink is the cheapest step between two dimples, Lean: any curve from one dimple to the next costs at least 8 in spring energy plus carton height, and the kink costs exactly 8 (the Bogomolny bound, recalled). The link to the squiggly line is travel: the cost is bounded below by a travel measured with the weight `2 sin(curve / 2)`; compare `LeastAction.lean`
- [ ] The kink: a notebook that lets a chain settle on the egg carton and compares it with the formula, prediction first
- [ ] The slope of tanh is a soliton's shape: the travelling hump of the Korteweg-de Vries equation is `sech^2`, which is the slope of the `tanh` activation. Decide whether this says anything about a tanh layer or is only a likeness, and write the answer in `book/what-is-not-here/an-audit-of-the-connections/README.md`
- [ ] Packed discs with real contacts: a page section. The disc pages use straight-line springs. Real touching discs and balls push back as overlap to the power 3/2 (Hertz), and a row of them carries a tap as a solitary wave (Nesterenko 1983, recalled; the Newton's cradle). Say in `book/connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md` that this is about a moving tap, not the still squeeze the plate uses, and whether the 3/2 law changes Theorems 1 to 10
- [ ] Light that does not spread: a page section. In the stacked plates the gap spreads light and the plates only delay it. In a medium whose delay grows with brightness (the Kerr effect) the spreading can cancel, which is an optical soliton. Say what such a gap would do to `one_plate_cannot_steer_the_light_of_one_pixel`, which needs the gap to be linear (open)

## The notes in the book (asked 10 Dec 2026)

Added on 10 Dec 2026 at the author's word ("Why cant we release all the notes into the book and
iterate on it there? Its Early Access anyway", then "put it where it flows naturally as a book
would, assuming we make it into a polished page soon"). Every note of `book/notes/` is a page of
the book, at its place in the reading order, marked "Early access". The order is in
`book/tools/list_notes.py`.

- [ ] Polish the early access pages into full pages of the book, one at a time, in reading order (start with the pages after chapters 6 to 12)
- [ ] Render the citations written as `[@key]` in the website and the PDF (they print as typed in chapters 49, 54 to 57, 59 and 60)
- [ ] PDF: the remaining lines that run past the margin (73 at the 10 Dec 2026 build, the worst a DOI string)

## Squiggles per parameter (asked 9 Dec 2026)

Added on 9 Dec 2026 at the author's word ("Can we make some proofs with claims for parameter
efficiency for the 4 different types of model. ... all of them are squiggly lines just some are
low poly than others", and later "could you also add leaky relu to the mix"). The page is
`book/connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md`.

- [ ] Lean style: port `SquigglesPerParameter.lean` to `book/notes/lean/STYLE.md` (a Sonnet helper, brief `book/notes/lean/PORTING.md`)
- [ ] Book: a section or chapter for the table, with a diagram of the three kinds of squiggly line (flat pieces, straight pieces, smooth) and the graphs of the notebook
- [ ] Lean: the ceiling for a ReLU stack, at most `(2 × width)^depth` straight pieces on one input (recalled from Telgarsky 2016; needs a count of pieces under sums and compositions)
- [ ] Lean: `K` steps do reach `K` squiggles (argued by an example on the page), and the leaky layer's bound tightened from `K + 2` to `K + 1`
- [ ] Sums of sines: a bound on the squiggles of `K` waves by the largest frequency and `K` together (recalled; decide first whether it is within reach)

## The proposal of 1 Dec 2026

Added on 2 Dec 2026 at the author's word. Each item points to a section of
[the proposal](../book/proposals/proposal-20261201.md). A proof item is done when
it is in `book/` and CI checks it. A notebook item is done when it
runs and its prediction has a verdict.

### Fourier series and fractals (section I)

- [ ] I, Lean: a lower bound on crossings for a lacunary sum, and the kinks a ReLU network then needs

### A Bibliography in every chapter

- [ ] Bibliography: a Bibliography section in every chapter (5 of 59: chapters 54, 55, 56, 57 and 59, with 15 checked entries; the book check --strict lists the rest)

## Python outside notebooks, and notebooks without links

Added on 2 Dec 2026 with the rule "Where Python code lives" in [`CLAUDE.md`](../CLAUDE.md): code that runs an
experiment, draws a graph or draws a diagram goes in a notebook; a `.py` file is only tooling or utils.
**Scan of 2 Dec 2026** (all tracked files: 51 `.py`, 54 `.ipynb`):

- **Allowed, 20 files**: tooling (`book/tools/` 3, `book/tools/have_stats.py`, `scripts/`: `check_docs_lean`,
  `chime_when_idle`, `find_theorem`, `keep_going_hook`, `make_references_page`, `print_axioms`,
  `readme_progress`, `refresh_theorem_index`, `rename_theorems`, `usage_statusline`) and utils
  (`scripts/utils.py`, `scripts/curves.py`, `book/utils/common.py`, `book/connection-to-exotic-hardware-light-and-rubber/polarizers/optics.py`,
  `book/connection-to-exotic-hardware-light-and-rubber/polarizers/discs.py`, `book/connection-to-exotic-hardware-light-and-rubber/polarizers/test_discs.py`).
- **Violations, 31 files**: experiment, graph or diagram code in a script (items below), and 3 files that
  need a decision.
- **Notebooks**: every notebook has a title cell and, except chapter 47's, section headers; 9 lack a link
  back to a book chapter (the notebooks of chapters 1 to 49 and the optics and connections ones are listed
  below). The Lean file and plain-English page links the rule also asks for are missing from the notebooks
  of chapters 1 to 49 (they predate the rule); they are added when a notebook is touched, and not counted here.

Each script item is done when its code is in a notebook (the script is deleted, or kept only as a util that
the notebook imports, with no experiment in it) and the chapter links to the notebook.

Diagram scripts (each moves into the notebook of its chapter or chapters, in a `## Diagrams` section):

Experiment scripts in the optics pages of `book/connection-to-exotic-hardware-light-and-rubber/` (long runs, some on the graphics card: a thin notebook that imports the utils and calls the run; the graphics-card clearance rule still applies):

- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizers/make_digit_animation.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_fabrication.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_lamp.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_made_plate.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_sweep.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/tune_recipe.py`

Experiment scripts in `scripts/` (each is moved into a notebook, or deleted if a notebook already covers it; the chapters that cite it keep working):

- [ ] Script to notebook: `scripts/frequency_isolation.py`
- [ ] Script to notebook: `scripts/initial_mse.py`
- [ ] Script to notebook: `scripts/more_effects.py`
- [ ] Script to notebook: `scripts/quantum.py`
- [ ] Script to notebook: `scripts/rnn_snake.py`
- [ ] Script to notebook: `scripts/saturation_scaling.py`
- [ ] Script to notebook: `scripts/snake_relu.py`
- [ ] Script to notebook: `scripts/transformer_snake.py`
- [ ] Script to notebook: `scripts/wind_tunnel.py`

Decisions (graphing or measuring code that may count as tooling; the author decides, and the answer is written here):

- [ ] Decide: is `scripts/readme_figures.py` tooling or an experiment (draws the README figures)?
- [ ] Decide: is `scripts/readme_before_after.py` tooling or an experiment (draws the README before/after figures)?
- [ ] Decide: is `scripts/audit_legacy_metrics.py` tooling or an experiment (audits the legacy metrics that `CLAUDE.md` says not to fix)?

Notebooks that need a link back to a book chapter (and chapter 47's needs section headers):

- [ ] Notebook link to the book: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/plates_that_can_be_made.ipynb` (no chapter cites it, only `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md`; chapter 12 is the nearest, the author decides)
- [ ] Notebook link to the book: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/polarizer_classifier.ipynb` (no chapter cites it, only `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md`; chapter 12 is the nearest, the author decides)

## Proofs

- [ ] Chapter 17: open item 2 about plates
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

### Argued in the rules of thumb, to be proved one day (asked 18 Dec 2026)

Every statement that `book/rules-of-thumb/the-checklist/README.md` or its formulas page labels **argued**. Each is to be attempted as a Lean proof, or the item closed with the reason it cannot be one.

- [ ] `book/rules-of-thumb/formulas/README.md`, "One function with every setting in it": gradient descent with weight decay learns, after `t` steps, the share `s / (s + μ) × (1 − (1 − η (s + μ))^t)` of a pattern (proved apart so far: the factor per step and the share weight decay leaves, chapters 18 and 20)
- [ ] `book/rules-of-thumb/formulas/README.md`, "One function with every setting in it": with momentum and weight decay together, the edge of stability is at `η × (s_max + μ) = 2 × (1 + m)` (proved so far without the decay, chapter 19)
- [ ] Rule A3: that skip connections and normalisation are both needed for depth, each failing alone (chapter 31 proves what each piece does and calls the rest a reading)
- [ ] Rule O3: that warm-up works because a small first step keeps the sharpest directions from a factor above one (chapter 19)
- [ ] Rule O6: that Adam removes the wait of the weak directions, and so fits the noise in them sooner than gradient descent (chapter 23)
- [ ] Rule O9: that weight decay on weights that feed a normalisation sets the effective step size (chapter 24)
- [ ] Rule O10: that grokking is the long clock of a weak direction (chapter 18)
- [ ] Rule R4: that early stopping and weight decay give a classifier with hard labels the floor that label smoothing gives (chapter 25)
- [ ] Rule X3: that leaving the fast position clocks alone works when the positions are stretched past the trained length (chapter 54)
- [ ] Rule X9: that chrono initialisation agrees in scale with the bound "within `1 / n` of one" on the forget gate (chapter 58)
- [ ] Rule Q3: the comparison of the forms of test-time compute side by side, that loops and steps are the only forms that add squiggles (`book/connection-to-transformers/test-time-compute/README.md`, Section 6)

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
- [ ] Link `book/front-and-back-matter/preliminaries/README.md` from the chapters that use its words (1, 4, 9, 10); the "Chapter N: a Preliminaries section" items can point to it as well

## Experiments

- [ ] The notebook of chapter 38 read by a second reader
- [ ] The notebook of chapter 40 read by a second reader
- [ ] The notebook of chapter 41 read by a second reader
- [ ] The notebook of chapter 42 read by a second reader
- [ ] The notebook of chapter 45 read by a second reader
- [ ] The notebook of chapter 46 read by a second reader
- [ ] The notebook of chapter 47 read by a second reader
- [ ] A test of whether the theory can guess hyperparameters
