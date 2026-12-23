# Progress to the first full edition

This is the list behind the progress bar under the title of the
[README](README.md).

The bar is the share of the items below that are done. Each item counts the
same, so the number is rough. Long jobs are split per chapter or per Lean file, so a tick is a small step. An item with a count, such as (1 of 2), counts
for that fraction. The list is what the first full edition needs: what stands
today, and the work planned for the existing book in
[the current plan](book/proposals/proposal-20261117.md). New projects in that
plan are not counted, except the egg carton model, which the author made a
priority on 24 Nov 2026, and the search tool, which the author made the first
priority on 25 Nov 2026. The
[proposal of 1 Dec 2026](book/proposals/proposal-20261201.md) is counted since
2 Dec 2026, when the author asked for its items here. To change the bar, tick an item here and run
[`scripts/readme_progress.py`](scripts/readme_progress.py).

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
![Burn-down chart: items still to do against the date, with the straight line to zero](book/notes/burndown.svg)

**ETA 2027-04-03.** 533.0 items are left. The pace so far is 37 items per working day (296 items ticked on 8 working days), and the project is worked on 1 day a week, so that is 14.4 more working days. That is a short history, and the items are not of equal size, so treat it as a guess, not a promise. 6 more items were ticked in overtime, outside the working day. They lower the items left and are not counted in the pace. As of 2026-12-23. The blue line is read from git (every commit that changed this list); the dashed line is the straight line to zero at that pace. When items are added to the list the blue line goes up; such a step is not counted in the pace.
<!-- burndown:end -->

## First priority since 2 Dec 2026: the egg carton model

Marked a priority by the author on 24 Nov 2026, and put at the top of the list on 2 Dec 2026. Work it in the order of
"How a new result is made" in [`CLAUDE.md`](CLAUDE.md). The model has two inputs:
`z(x, y)` is a sum of terms `amplitude × sin(frequency_x × x + phase_x) ×
sin(frequency_y × y + phase_y)` with random phases. The Lean file is `book/connection-to-egg-cartons/the-egg-carton/EggCarton.lean` and the plain-English page is
[`book/notes/connections/egg-carton.md`](book/connection-to-egg-cartons/the-egg-carton/README.md); both were written on 2 Dec 2026, and the Lean compiles with only the three standard axioms (checked 2 Dec 2026).
The plan is in
[the proposal](book/proposals/proposal-20261117.md), under "hyper-egg-cartons".

- [x] Egg carton: the draft moved into `book/`, so CI checks it
- [x] Egg carton: theorem names as sentences, and the readable-style pass
- [x] Egg carton, no better: squeezing changes no one-point marginal
- [x] Egg carton, closer: it covers its band within a reach (a squeeze divides the reach; one term; one dominant term; with no dominant term a draw can cancel, so no band holds for every draw)
- [x] Egg carton, steeper: its slope limit, and with it the sandwich
- [x] Egg carton: the squiggly line theorem for it, as one statement (for one dominant term)
- [x] Egg carton: a notebook, with predictions written before the run
- [x] Egg carton: a figure
- [x] Egg carton: a place in the book, with what is not shown (chapter 50)
- [x] Hyper egg carton: the same for any number of inputs (Lean, notebook with three inputs, page and chapter; the Lean is not yet restyled by a helper)

## Second priority since 2 Dec 2026: rubber discs as a trainable plate

Set by the author on 2 Dec 2026, ahead of everything else except the egg carton. A squeezed rubber
disc between polarizers is a wave plate whose setting is a pressure. The plan
is in [the proposal of 1 Dec 2026](book/proposals/proposal-20261201.md), under
"Priority: rubber discs". A run on the graphics card waits for the author's
clearance.

- [x] Rubber disc: a page on how one disc works, with the proofs in plain English
- [x] Rubber disc, Lean: a disc keeps all the light, and a relaxed disc changes nothing
- [x] Rubber disc, Lean: the light a disc passes between crossed polarizers
- [x] Rubber disc, Lean: a half-wave disc copies any polarizer plate with twice the amplitude, four times the light
- [x] Rubber disc, Lean: the fringes wrap, and a squeeze across is a negative squeeze
- [x] Rubber disc: a disc layer (`book/connection-to-exotic-hardware-light-and-rubber/polarizers/discs.py`), with a test against the Lean formulas
- [x] Rubber disc: discs that do not touch trained on MNIST, and the prediction has a verdict (R1, R2, R3 hold; `book/connection-to-exotic-hardware-light-and-rubber/polarizers/rubber_discs.ipynb`)
- [x] Rubber disc: discs that touch (force chains) in the simulation (`PackedDiscs.lean`, `book/connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md`, `book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs.ipynb`; D1 to D4 hold)
- [x] Rubber disc: discs that touch trained on MNIST, and the prediction has a verdict (W1, W2, W4 hold; W3 fails; `book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs_trained.ipynb`)
- [x] Rubber disc: a figure, and the comparison with the printed plate written up
- [x] Rubber disc: a place in the book (a section of chapter 12, the author chose on 3 Dec 2026)

## The proposal of 22 Dec 2026

`book/proposals/proposal-20261222.md` was collected on 18 Dec 2026 from the hand-offs of 2 Dec and 18 Dec, and the author added to it until 21 Dec. On 22 Dec 2026 the author said: "Do 1 and 2 right now, put the rest to progress.md then I will review". 1 and 2 are the first two sections below. The rest of the proposal is the sections after them: an item there states the ask only. An ask of the proposal that was an item of this file already (the open questions carried over from 15 Dec, most of the housekeeping of 2 Dec) is not repeated.

### Top priority (21 Dec): Fable reviews the variants tables

- [x] Every page of the book read for the model it is about and for its part in the four claims (22 Dec 2026, five readers, one part of the book each, then decided by Fable). The tables go from 8 rows to 21 (27 with the placeholder rows below): travel, the kernel (one model on two pages, so two rows), depth against width, double descent, the dimpled manifold, convolution, looped transformers, the lift, gated layers, parity is a zigzag, the waves of the primes, heat, and the hyper egg carton (a second row of the egg carton page). Read and not made rows, because the page states no claim for a model of its own with a dial: what the loss cannot see, Fourier parameters, amplification, ensembles and the denoiser, hard choices and temperature, attention, the position-score transformer (it is the trained half of the egg carton transformer row and is cited there), skips and normalisation, layers as polarizers, squiggles per parameter
- [x] Each cell of a new row filled from what its page proves, measures or argues, with a section "The four claims on this page" on the page (17 rows: the four claims, four questions about learning, nine habits of training); the cells of the 8 old rows read again and corrected: the egg carton's Vanishes and Warp are proved; the wave series' Squeezed is measured (only the lower bound is proved); Folds' Flat and Warp are proved; the two **refuted** cells of the egg carton transformer were checked against the notebook's stored output and stand (Vanishes fails on whole-number positions, where the alias theorem says why; Learns faster fails by its stop rule on 5 seeds)
- [x] The Lean instances that were only argued: `MEETS_THE_CONDITIONS_OF_THE_THEOREM` and `a_model_that_meets_the_conditions_obeys_the_four_claims` (`any-function/Instances.lean`); the egg carton (`the_egg_carton_meets_the_conditions_of_the_theorem`); the sinusoidal score of a head, for real positions (`the_sinusoidal_score_meets_the_conditions_of_the_theorem`); the tent stack as a squeezed draw of a random tent wave (`folds/TentWave.lean`: `the_tent_wave_meets_the_conditions_of_the_theorem`, `tent_layers_are_the_tent_wave_squeezed`, `tent_layers_fit_any_target_after_a_small_warp`). No `sorry`, the three standard axioms
- [x] Every TODO placeholder replaced by a result or a reason: `n/a` now means that the question cannot be asked of the model of the page, or is asked of its trained form in another row (the sine, the egg carton surface, the wave series, the primes, heat; a one-layer model for depth separation and for skips). A model that could be trained and has no trained row stays **open**
- [x] The new Lean of 22 Dec restyled by a helper (step 4): `any-function/Instances.lean`, `folds/TentWave.lean` and the two instance theorems of the egg carton files (23 Dec 2026)
- [x] A notebook check of the tent wave instance (step 3): the tent stack against the tent wave at a scaled input, and the warp of at most `1 / 2^L` (23 Dec 2026: 13 checks and 13 controls as predicted; one extra guess failed and is reported)
- [x] Lean instances of the theorem for any function for the three rows whose four claims are still only argued: the strided layer (Convolution), the looped tent (Looped transformers), the bump network (The lift) (23 Dec 2026: the strided signal and the looped tent proved; for the bump the answer is no: one bump does not cover the whole line, proved)
- [ ] The strided layer on whole-number positions: past some number of strides the nearest distance grows again (measured, 23 Dec 2026); the bound in terms of the wavelength and the spacing of the samples, in Lean
- [x] One bump: the nearest distance to a data point away from the centre does not go to zero with the width, in Lean (23 Dec 2026: at least the smaller of half the distance and `1 - exp (-2)`; the measured limit, the smaller of the distance and 1, is not proved)
- [ ] A row of bumps with a random shift as a Lean instance of the theorem for any function
- [ ] A trained ReLU network as a row of the tables (the habit cells of Folds wait for it)
- [x] A column of the first table: is the model a Lean instance of the theorem for any function (23 Dec 2026: the column Lean instance; the sine is one too, `SineInstance.lean`)
- [ ] What the loss cannot see as a row (a network with one hidden layer, dial width): decide

Placeholder rows (the author, 22 Dec 2026: "create placeholder models/pages for which the n/a becomes open and put that in todo"). Every n/a cell of the tables now names the row where its question is asked. Where the book had no such model, a placeholder page was made, with every cell open. Each is to be worked in the five steps, and its cells filled:

- [x] The placeholder pages and their rows, and a pointer from every n/a cell (22 Dec 2026). The position-score transformer, an existing trained stack, is the row for depth in the egg carton family; Folds is the row for depth of the dimpled manifold, the lift and gated layers
- [ ] Placeholder: a stack of sine layers (`book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md`), for depth separation and skip and norm of the sine, a model that learns, the wave series and the two placeholders with one layer
- [ ] Placeholder: a trained wave series (`book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md`), for the training cells of the wave series
- [ ] Placeholder: a deep network in its kernel regime (`book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md`), for depth separation and skip and norm of travel, the kernel, double descent and double descent for the egg carton
- [ ] Placeholder: waves fitted to the primes (`book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md`), for the training cells of the waves of the primes; check the source first
- [x] Placeholder: a denoiser that runs heat backwards (`book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md`), for the training cells and the depth cells of heat (22 Dec 2026: `HeatBackwards.lean` with 25 theorems, the notebook `heat_backwards.ipynb` with the predictions written first, the page in the double descent format, rules G7 to G9; seven of its cells are settled and ten are open)
- [x] The false vacuum picture (`book/connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md`) (22 Dec 2026: `FalseVacuum.lean` with 10 theorems, the notebook `false_vacuum.ipynb` with the predictions written first, ten figures, the page with the judgement call, rule O10 extended; three predictions held, four failed, one follow-up held; judged not dangerous and released to the public repository the same day)
- [x] False vacuum: `FalseVacuum.lean` in the style of `book/notes/lean/STYLE.md`, by a helper (23 Dec 2026)
- [ ] False vacuum: the frequency `√(2 × (energy − V))` for a smooth landscape, proved or bounded, and the count of zeros (Sturm) proved
- [ ] False vacuum: the three predictions that failed through their wording (the count of zeros on a grid, what gets through the hump read past its far edge, the flat-pieces residual with the grid's own frequency), written again and run
- [x] A denoiser that runs heat backwards: its open rows (22 Dec 2026: `LinearDenoiser.lean` with 21 theorems for a denoiser with one gain in each direction, a warp theorem for two points in `HeatBackwards.lean`, the notebook `linear_denoiser.ipynb` with two predictions files written first, twelve figures, Section 12 of the page, rules G10 to G12; no row of its table is open; two of four predictions about networks failed and three checks failed as written)
- [x] A denoiser that runs heat backwards: `HeatBackwards.lean` and `LinearDenoiser.lean` in the style of `book/notes/lean/STYLE.md`, by a helper (23 Dec 2026)
- [x] A denoiser that runs heat backwards: the loss of a matrix denoiser is the sum of the losses of its directions, in Lean (now recollected) (23 Dec 2026: `MatrixDenoiser.lean`, for uncorrelated coordinates; entries off the diagonal only add loss)
- [ ] A denoiser that runs heat backwards: the three checks that failed as written (C3, C11, C13), written again with tolerances that fit and run
- [ ] A denoiser that runs heat backwards: weight decay in a network against more noise (the failed prediction P3), with the decay on the last layer only and more seeds
- [ ] A denoiser that runs heat backwards: depth for a denoiser of points in many dimensions (open), and normalisation (not studied)
- [ ] A denoiser that runs heat backwards: the slope of the ideal denoiser in several dimensions (the weighted covariance over the noise squared), in Lean
- [ ] A denoiser that runs heat backwards: the density of noisy points is the heated density of the training points, in Lean, so that Tweedie's formula is stated for heat (22 Dec 2026: done for a bell only, `a_bell_with_noise_added_is_a_wider_bell`)
- [ ] A denoiser that runs heat backwards: the failed prediction about `sin(12x)` (ratio 2.93 against 3), with more training points and more seeds
- [ ] A denoiser that runs heat backwards: a network trained until it copies its training set, and the order in which the gentle and the steep parts are learned (the rows Benign overfitting and Spectral bias, now one network and one seed)
- [x] A model with every cell of its row proved (asked 22 Dec 2026: "can you think of a variant which would have all green ticks everywhere", then "go for it"): `book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md`. A fixed stack of tent layers in two phases on a clock of whole numbers, skips, a whitening norm, amplitudes `1 / f` and one trained layer. `TentClock.lean` with 29 theorems, the notebook `tent_clock.ipynb` (two runs, each with its own predictions file), 13 figures, a row of 17 proved cells, rules D8 and F10. Three cells are proved in a narrower form (Vanishes as the clock grows, Warp to within rounding, Double descent for the noise in the weights), and the page has a section on what the green row does not mean. Failed and reported: the first run (waves in one phase cannot tell a place from its mirror place), P1 parts a and c, two controls of C2, and C18 and C21a by rounding
- [x] A tent stack on a clock: the questions people ask about a training run, as a section of the page (asked 22 Dec 2026): 22 questions with what each means in the model, the answer and its status. Three were worked out for it, with their own predictions file and notebook (`tent_clock_questions.ipynb`): the spare weights find the wrong labels (one theorem; precision 1.00 in an easy case), the noise level from the training error (recollected, measured), and the best weight decay `noise² / target²` (one theorem, measured). Rules N9, R2, T2, S2, S6, S10, A3, O2, O13 and H6, and six formulas
- [ ] A tent stack on a clock: the questions still marked "not yet" in Section 15 (batch size, delayed generalisation on the clock, Adam and cross-entropy, how the noise part falls with more training places)
- [ ] A tent stack on a clock: the wrong-label finder on a hard case (errors near the size of the noise, a target the waves do not contain)
- [ ] A tent stack on a clock: `TentClock.lean` in the style of `book/notes/lean/STYLE.md`, by a helper (step 4)
- [ ] A tent stack on a clock: the loss of the whole trained layer is the sum of the losses of its directions, in Lean (recollected; the matrix denoiser is proved, the layer written in its directions is not)
- [x] A tent stack on a clock: gradient descent from zero ends at the shortest weights that fit, in Lean (recollected) (23 Dec 2026: `ShortestFit.lean`; convergence and a fit are assumed)
- [x] A tent stack on a clock: a squeeze commutes with the symmetric whitening over the clock, in Lean (measured to 8.9e-16) (23 Dec 2026: for any whitening computed from the Gram matrix)
- [ ] A tent stack on a clock: the test error past the threshold with amplitudes that are not equal (proved: at most the noise in the weights; measured: it falls) and the part that comes from the clean labels
- [ ] A tent stack on a clock: the covering bound on the nearest distance on a clock, `2 / (3 × √(π × n))`, in Lean (23 Dec 2026: argued on the page, and measured at 1.12 times the bound on two new clock sizes, which is why the distance is level past the squeeze `√(n / 2)`)
- [ ] A tent stack on a clock: the checks that failed as written (the control of C2, C18, C21a), written again with tolerances and controls that fit, and run
- [ ] A tent stack on a clock: the same row for cross-entropy, and for a stack whose layers are trained too (the page [A deep network in its kernel regime](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) holds that case)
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

- [x] The calculator of the rules-of-thumb skill (now `book/rules-of-thumb/scripts/calculate.py`) asks for what a working training repository already knows (train steps, batch size and the like), not for strengths and other numbers no codebase computes; or a guide for Claude or a downstream agent on how to take the hyperparameters already in a working repository and fix them (the author, 18 Dec 2026). Refined the same day: the flow is that Claude, given the skill and a repository, fixes all the hyperparameters according to the theory and the formulas (`book/proposals/proposal-20261222.md`, first section, with what done looks like). Done 22 Dec 2026, both ways the author allowed: the command `calculate.py repository settings.json` takes only what a repository holds, `scripts/probe.py` measures the rest with the repository's own model (sharpness, gains, dead units, feature size, share of clipped steps), and `book/rules-of-thumb/fixing-a-repository/README.md` is the guide (the flow, the keys, what each rule decides, what the rules do not decide). Tried by a helper on two scripts of `pytorch/examples`, one seed each, predictions written first (`trial_on_a_repository.ipynb`, records in `trial/`): on MNIST 6 of 6 predictions held, and on three seeds the changed script has a lower test loss on each (mean 0.0253 against 0.0274, the criterion written before seeds 2 and 3 were read); on the LSTM language model the lower learning rate that O1 asked for made the run slower at every epoch but the last and no better at the end, so 1 of 4 predictions **failed**. The tool was then changed (a recurrent model is not decided by O1 to O3, after the author's word of 22 Dec that the book has little theory of RNNs and LSTMs; a clipped run is not decided by O1; the size near the threshold is not decided; Adadelta has no rule; a seventh step, the report run again). No formula changed, so the formulas page and the widget are as they were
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

- [x] Paradoxical data: what the model fits at such an `x`, and what each loss (squared, cross-entropy) leaves at the floor (16 theorems in `ContradictingLabels.lean`; the gradients cancel and do not vanish)
- [x] Paradoxical data: which of the two `y` values counts as the signal and which as the noise, and when that split means anything; the connection to label noise and to a wrong label against a hard sample (Section 7 of the page)
- [x] Paradoxical data: what happens to the squiggly line, and how the slope grows as the two copies are moved apart (Section 6; two predictions failed and are reported)
- [x] Paradoxical data: where the peak of double descent is when part of the data is contradictory, and how much of the test error is the unavoidable part (Section 8; one prediction failed)
- [x] Paradoxical data: the page, with a diagram and a graph
- [x] What to do about contradicting labels (the author, 22 Dec 2026: "how to tackle contradicting labels and what to do about it? make model robust, how to identify and filter them out?"): Section 9 of the page, rules N6 and N7 (two predictions failed)
- [ ] Contradicting labels: why the score at the contradicted input swings under plain gradient descent with cross-entropy, and whether training reaches the floor
- [ ] Contradicting labels: the readings given for the two failed predictions of Section 6 (when the weights start to grow, the gap at which weight decay gives up)
- [ ] Contradicting labels: naming the wrong label by counting the flagged pairs it is in; how to choose the slope limit and the tolerance of the rule on real data
- [ ] Contradicting labels: a stronger weight decay against merging, and early stopping
- [ ] Contradicting labels: inputs of more than one dimension, and more than two classes
- [ ] Contradicting labels: the Lean file was written in the house style in one pass; a second reader for the style (step 4)

### The pages of "If you train models", to the quality of the double descent page and with everything proved (asked 22 Dec 2026)

The author, 22 Dec 2026: "bring all the pages mentioned under 'If you train models' in README.md upto quality and proving everything". Three helpers read the 20 pages against the double descent page (22 Dec 2026): about 230 claims are not proved, about 160 of them were judged within reach of Lean.

- [x] The claims the audit found wrong or stronger than their theorem, corrected on 14 pages and in rules A15, O1, F3 and F7 (22 Dec 2026): flat minima (two), edge of stability (two), spectral bias (two), depth against width, the dimpled manifold (the headline), lottery tickets (two), same kernel, batch size, the compute budget, travel, pruning and forgetting, double descent (two), a self-link on signals through depth, and a robustness section on Slope
- [x] Five of the six short pages the table links, each rebuilt in the layout of the double descent page with its own predictions file, notebook, figures and Lean statements (22 Dec 2026; the author: "these ones", so the links stay on these pages): `small-steps`, `bias-variance`, `compute-budget`, `batch-size`, `same-kernel-early-access`
- [x] The sixth short page, `skip-and-norm`, in the same layout (22 Dec 2026)
- [x] Travel, rebuilt in that layout with one experiment in place of two tables (22 Dec 2026)
- [x] Proved for those pages (22 Dec 2026): equal steps are the cheapest split; a best number of steps when each has a price; any loss of one step; a small enough floor beats no floor; no split of a budget beats the one in the ratio of the powers; two steps are within `rate² × ‖features‖² × ‖push‖` of one; three separate batches; early stopping and its weight decay differ by at most a half; training changes the slope by at most the travel times the slope of the features
- [ ] Small steps: `N × (1 − cos(distance / N)^N)` tends to `distance² / 2`; more plates never hurt for any number of plates within a right angle; the lag `speed / stiffness` of a moving quadratic well
- [ ] Bias and variance: the split for many directions with uncorrelated noise; the best floor for two directions (the root of the stated equation, and that it is the only one); the theorem of the best decay as a statement about a real fit with random noise
- [ ] Compute budget: the best parameter count in closed form, that it is the only minimiser, and the growth `budget ^ (b / (a + b))`
- [ ] Same kernel: gradient descent tends to the fit formula below the edge; a bound for every step when the kernels nearly agree; rotated features give equal answers under momentum and weight decay; the bound on the inverse from the smallest eigenvalue (now assumed); one example where Adam gives different answers
- [ ] Travel: with tight features and a kernel that grows, the bigger model's travel is strictly smaller; the number of gradient steps bounded above and below from the strengths; some move attains the slope bound
- [x] Momentum away from the edge, in Lean (22 Dec 2026, three theorems in `Optimisers.lean`): over the edge a flipping state grows by one factor below −1; under it every real growth factor is inside −1 to 1; a step multiplies the energy by the momentum. Not done: that every state shrinks when the error does not swing, as one theorem (argued from the two real factors)
- [x] The compute budget with unequal powers, in Lean (22 Dec 2026, two theorems in `ComputeBudget.lean`): the sum of the two terms is never under a number the budget fixes, and equals it when `param_power × model term = data_power × data term`
- [ ] The compute budget: a model term derived from a bound, not chosen
- [x] Batch size: three batches, with the term of order `step size³` exactly, in Lean (22 Dec 2026, `three_small_steps_against_one_big_step_have_a_term_of_order_the_step_size_cubed`)
- [ ] Batch size: any number of batches, as one theorem
- [x] Flat minima: a flatness that no scaling of the layers changes, in Lean for two weights in a row (22 Dec 2026, in `LayerRescaling.lean`)
- [ ] Flat minima: the same for a layer of many units
- [x] Skips: the size of the signal stays within the slope of the branch; without a skip the gap between two inputs dies as `slope ^ depth`; with a skip it keeps at least `(1 − slope) ^ depth`, in Lean (22 Dec 2026, three theorems in `Residual.lean`)
- [x] The sharpness of a fit of two weights in a row is `outer² + inner²`, in Lean (23 Dec 2026, `the_sharpness_of_a_fit_of_two_weights_in_a_row_is_the_sum_of_their_squares`)
- [x] Training changes the slope of the model by at most the travel times the slope of the features, and the best split of a budget in closed form, in Lean (22 Dec 2026)
- [ ] Skips and normalisation: a branch of slope one that merges two inputs; the angle after `n` plates with a bypass halves its tangent each time and never reaches zero; the length after `n` such plates grows without limit
- [ ] Slope: the two-labels floor on any metric space, and that some model reaches it; the smallest move when a label is attained
- [ ] What the loss cannot see: equal first two moments give equal expected squared error; a ReLU network of any depth has expected squared output `2 × |x|² / d_in`; an output bias adds its mean square
- [ ] Pruning and forgetting: the weights never move farther than the travel when a fit exists (without "must be fitted"); one new input moves the weights by exactly `(error / |features|²) × features`
- [ ] Signals through depth: weights of mean zero and variance `v` give a unit of mean square `v × |x|²`, and half of it after a ReLU; layers of norm at most `g` grow the output and the gradient by at most `g ^ depth`; a stack of sigmoid layers has slope at most `(|w| / 4) ^ depth`
- [ ] Edge of stability and spectral bias: under the momentum edge every state tends to zero; the balanced step swaps two points over the edge
- [ ] Flat minima: a positive rescaling of each weight keeps the Hessian scaled by the weights; for `L` weights in a row the least sharpness of a fit, reached when the weights are equal in size
- [ ] Fitting the noise without paying: repeated features give the same shortest fit; the share of noise an orthogonal projection of rank `D` keeps is `D / n`
- [x] Seven more for those pages, in Lean (23 Dec 2026): early stopping learns at most twice what its matching weight decay learns; weight decay caps the travel one pattern can cause at `|r| / (2 × √decay)`; no learning rate beats `(M − m) / (M + m)`; the cheapest weights make the cheapest ticket of their size; steps projected off the old features forget nothing; a stack of different residual layers keeps `(1 − slope) ^ depth` of every gap; for a straight line the nearest distance is the vertical error over `√(1 + slope²)`
- [ ] Weight decay and early stopping: descent with decay tends to the ridge fit along every direction; tight spare features of strength `decay` answer as ridge does for any labels; the kept share against `strength / decay` on both sides
- [ ] Lottery tickets: the cost of deleting one weight when features overlap, `w² / (2 × (H⁻¹)_qq)`, and `H_qq × (H⁻¹)_qq ≥ 1`; with equal strengths the order of the weights is kept through training from zero
- [ ] Double descent as the travel peak: travel squared as the sum of `residual² / strength` over the patterns, and its mean under noise; adding a training row never raises the weakest strength while rows are fewer than features; where the peak sits against the rank for features that are not independent (random ReLU features peaked at 129, not at 20)
- [ ] The dimpled manifold: weight decay, noise, the worst step and two layers on a curved sheet (proved for a flat sheet only)
- [ ] Depth against width: one hidden layer needs slope over error units, as a lower bound (the upper bound is proved)
- [x] Each page of the table in the layout of the double descent page, with its remaining argued and recollected claims proved or measured: What the loss cannot see, Travel, Slope, signals through depth, weight decay and early stopping, pruning and forgetting, depth against width, skips and normalisation, batches, steps and budgets, bias and variance, same kernel (23 Dec 2026: all twenty pages have had their pass; the claims still not proved are the items of this section)
- [x] The same for the pages that are near the layout: fitting the noise without paying, the dimpled manifold, edge of stability, spectral bias, flat minima, lottery tickets, and the double descent page itself (15 claims not proved) (23 Dec 2026: all twenty pages have had their pass; the claims still not proved are the items of this section)

### The open problems of the page on smoothing (asked 22 Dec 2026)

The author, 22 Dec 2026: "try to do the open problems in 'Heat: smoothing as a way to be less steep', then match the format similar to the double descent page", and "think of a more clearer name than 'Heat' it sounds like the physics term". The page is now "Smoothing: what blurring a curve buys and what it costs" (same folder, `book/connection-to-heat-and-smoothing/heat/`; the Lean names keep the word heat).

- [x] Smoothing: the true worst error of one heated wave within a tolerance, its best time and the gain of the best heat (was argued; 9 theorems of `HeatExact.lean`)
- [x] Smoothing: the best time of the two-part bound of two waves, as a formula (was: a best time exists, with no value)
- [x] Smoothing: the exact cost for a curve with a bound and a slope limit, reached by the cut-off cone; no curve reaches the product ceiling (was open; a ramp and a dip far apart reach 0.85 of it, measured)
- [x] Smoothing: a series of waves without end is heated wave by wave and gets a slope limit (was: finite sums only)
- [x] Smoothing: the charge of noise at the tip of a cone is `1 - 2/π` of the ceiling (was measured)
- [x] Smoothing: the page in the form of the double descent page, with a section on what to do, rule R7 and a clearer name
- [x] Smoothing: the claims "vanishes", "flat" and "warp" for a sine after heat (asked 22 Dec 2026: "even measured and argued are better than open"): a heated sine is a sine of a faded amplitude, so each holds in the faded band and with heat in proportion to the wavelength squared, and the first two fail at a fixed heat time (14 theorems of `HeatFourClaims.lean`, `heat_four_claims.ipynb`)
- [x] Smoothing, and Two labels, one input: a graph of measured numbers next to every theorem (asked 22 Dec 2026)
- [x] Two labels, one input: outside information is needed, written out, with the source of an answer as an extra input (`an_extra_input_that_differs_lets_a_model_fit_both_labels`, rule N8; asked 22 Dec 2026)
- [ ] Two labels, one input: measure a model that is given the source of each answer as an input, on planted contradictions (the advice of rule N8 is argued, not measured)
- [x] The theorem for any function: the four open rows answered and the page brought to the format of the double descent page (asked 22 Dec 2026). Lean: `SqueezeRobustness.lean` (the smallest move to a label is divided by the squeeze) and `SqueezeTraining.lean` (training a squeezed model is training on stretched data; collisions and their floor; a squeezed Fourier series learns the frequency `squeeze × k` on the clock of `k`). Notebook `squeeze_training.ipynb` with predictions written first: 7 checks pass, 9 of 10 hypotheses held, P2b failed. Rule D7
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
- [x] More rows for the variants tables (done 22 Dec 2026, the first item of this section; layers as polarizers and attention were read and are not rows)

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

### Lean axioms (quick)

- [x] List which theorems build without the three standard axioms and say why the rest cannot: 10 of 915 use none, and the statement of 901 already names all three (`book/reading-the-proofs/lean-axioms/README.md`, `scripts/print_axioms.py --statements`; five proofs rewritten, six theorems use fewer, 18 Dec 2026)
- [x] Restate a few more counting results over the whole numbers (tent folds, parity, pigeonhole) and prove them with no axiom: six theorems in `book/reading-the-proofs/lean-axioms/CountingWithoutAxioms.lean` (a file that imports nothing), 17 of 1005 theorems now use none (`book/reading-the-proofs/lean-axioms/README.md`, section "Counting, restated"). The pigeonhole is the smallest case (three inputs, two labels); stating it with "two different numbers of `Fin 3`" cost `propext`, so it takes three inputs by name. Not done: the general pigeonhole. The fractions are no help: `Rat.add` already carries all three.

### A post-merge review

- [x] Check everything committed after `bc03092` up to the next Fable commit for factual mistakes (46 commits, 71 files, about 2,950 lines on 18 Dec 2026): the notes, the three new notebooks rerun, the numbers in the text against the notebook outputs. No false theorem and no wrong number; nine corrections, five things noted (`book/notes/review-2026-12-18.md`)
- [x] From the review: put the catch rates with noise on every label into `denoising_double_descent.ipynb` (a scratch check gave about 26% and 59% against the page's 49% and 68%), and commit a prediction file before the run from now on. Done 18 Dec 2026: 27% and 59% for the left miss (2000 data sets, one seed), on the page with a figure; `PREDICTIONS-denoising-follow-ups.md` was committed before the run

### Noise and the double descent curve

- [x] Plain English: the expected test error is a part without noise plus the noise variance times a number that depends on the inputs only (the amplification); the author's three readings as consequences, with what each needs (`book/connection-to-double-descent/noise-on-double-descent/README.md`, 18 Dec)
- [x] Lean: that split for any fit that is linear in the labels, readings 1 and 2, and the amplification bounded below by use squared over strength for every weight direction (`DoubleDescentNoise.lean`, 8 theorems)
- [x] Lean: past the threshold the noise part is at most the noise variance times the feature length squared over the weakest strength, a ceiling that falls as the weakest strength rises (reading 3). That the noise part itself never grows with a feature is not proved
- [x] Notebook: the split, the three readings and the noise estimated from the height (`noise_on_double_descent.ipynb`; of 6 predictions 5 held; the one that failed: the estimate is not steadier away from the threshold, 622 of 2,000 estimates negative at 10 features)
- [ ] Noise, still open: the amplification written pattern by pattern in Lean (the sum of use squared over strength); an estimate of the noise from one data set that removes the cross term; the same numbers over many draws of the inputs; a section in chapter 10 (step 5). The Lean was restyled on 18 Dec 2026 (step 4)
- [x] The denoising draft (`book/connection-to-double-descent/denoising-with-double-descent/README.md`): formalize the scores and bring the page to the five steps. Done 18 Dec 2026: 20 theorems in `LabelNoiseScores.lean`, predictions before the run, measured paragraphs and figures on the page. Not done: the Lean style port (step 4)
- [x] Wrong label or hard sample: what the three fitted models can and cannot tell apart (an example where they cannot, then the extra assumption under which they can). Done: Theorems 7 to 10 and 18 to 20 (the same labels; a second label; a slope limit; harm taken apart, asked 18 Dec 2026), `harm_of_a_sample.ipynb` (11 items, 2 failed: a narrow bump did not make the right model count the hard sample as harmful in most data sets, 32% against a predicted 80%)
- [x] At-risk test samples (right on the left and the right model, wrong in the middle): what follows from the three models only, no retraining. Done: Theorems 11 to 14; measured, 3 predictions failed (at-risk inputs do sit on a real bump, 13%; the deciding rule is right about a hard sample in 73% at best; five nearest labels are worse than one)
- [x] Distillation: when the student gets the clean model. A teacher that fits every training label hands back the noisy labels at the training inputs, so the claim needs fresh inputs or a teacher that does not interpolate; state and check which. Done: Theorems 15 to 17; measured, 1 prediction failed (a small student taught at fresh inputs was a little better than its teacher, 0.066 against 0.069)

### Is it worth going beyond the double descent wall?

- [x] Plain English: the two sides of the peak as two straight lines in the noise variance, and where the best model on the left is (`book/connection-to-double-descent/double-descent-sides/README.md`, 18 Dec; the stated model is Gaussian features with the classical formula, recalled, which Belkin, Hsu and Xu 2019 use)
- [x] Lean: the left model is better exactly when the noise variance is past one crossing level, both directions, and the case with no crossing (`DoubleDescentSides.lean`); the examples on each side are by hand on the page, with measured numbers
- [x] Lean: the best left model balances clean gain against noise let in; one share of the noise per feature at the training inputs (the trace of the fitted-label matrix); in the Gaussian model one more feature helps exactly while `2p + 3 < n` when the energy falls as one over the square, and noise moves the best model left
- [x] Notebook: `double_descent_sides.ipynb` (of 8 predictions 7 held). For the waves the best left model is at about a third of the way, not half (7, 13, 25 features for 20, 40, 80 points). Failed: for the `1/k` waves the right side wins in 55% of 300 draws at noise 0.2, not over 60%
- [x] The two sides: the right side of the peak in the Gaussian model (Lean in `1db565e`; on 18 Dec 2026 the recalled formula checked against 4000 draws in `double_descent_sides_right.ipynb`, 6 of 6 items held, and Section 8 of the page with Theorems 13 to 17)
- [ ] The two sides, still open: why the waves put the best left model at a third when the Gaussian model says half (the target's energy does fall as one over the square); a section in chapter 10 (step 5). The Lean was restyled on 18 Dec 2026 (step 4)
- [x] The same for the egg carton (two inputs): with two inputs the unexplained part falls as about one over the root of the feature count (slope -0.50 against -0.92), which puts the best left model at about a third of the points, and the right side wins in 86.5% of draws against 26.5% (`book/connection-to-double-descent/double-descent-sides/README.md` section 7, three theorems in `DoubleDescentSides.lean`, `book/connection-to-double-descent/double-descent/double_descent_sides_egg_carton.ipynb`; 8 of 10 items held, P2b and P3a failed; second read done). Not done: the Lean restyled, three and more inputs
- [x] A chapter of its own from the five double descent pages: `book/connection-to-double-descent/double-descent/README.md` (asked for by the author on 18 Dec 2026; appended as chapter 61 so that no chapter is renumbered; the five pages now follow it in the contents)

### Stubbornness and steadfastness

- [x] Lean: the two orders as definitions (`GET_PATTERN_STRENGTH`, `IS_AT_LEAST_AS_STUBBORN`, `GET_POINT_STEADFASTNESS`), the bound along a pattern and that it is reached, and where the orders agree: a point's number is the strength of the point's own pattern (`Steadfastness.lean`, 12 theorems; page `book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md`)
- [x] Does the set of the N most steadfast points stay the same as the model grows? Lean: yes from some size on when the limits of `K[i, i] / p` separate the set (ReLU: the points nearest 0); the limit says nothing when every point has the same limit (random-phase waves), and sine and cosine pairs tie exactly
- [x] The 19%: predicted from nested features alone with no free number (a Gaussian vector and a half-renewed copy; Lean: the correlation is one over root two). The model is within 0.011 of the measured share in all five settings (6 predictions, all held). Not an 80-20 rule: the share runs from 0.15 to 0.03 with N and the point count
- [x] What opens up once both are in Lean: the list is Section 7 of the page; the items are the next line
- [x] The two orders for the egg carton (asked by the author on 18 Dec 2026): with product features the kernel is the product of the two kernels, a point's `K[i, i]` is the product of its coordinates' numbers and the strengths multiply; sines tie every point, tent waves single out the simple fractions (`2/3 + 1/(3 b²)`), ReLU products the centre, and random product waves tie in the limit with rows and columns correlated at 0.4 (`Steadfastness.lean`, section `EggCarton`, 8 theorems; `book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_points_egg_carton.ipynb`, 16 of 16 items held, second read done; `book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md`, Section 7). Not done: the Lean restyled; the three limits in Lean
- [ ] Steadfastness, opened up: when the points learned last also resist longest (a point's learning speed uses its whole row of the kernel); the order under training, where the features move; pruning by steadfastness (chapter 45); `K[i, i]` against the influence of a point's own label; the chance that the set stays as a formula for independent points; the limits `(x² + 1/3)/2` and `1/2` in Lean; the Lean restyled (step 4) and a section in chapter 45 (step 5)

### When to stop training

- [x] Plain English: what is known. Along one pattern the error is a signal part that shrinks and a noise part that grows; the best step count per pattern; the discrepancy principle (stop when the residual reaches the noise level; recalled, Morozov); stopping on held-out error
- [x] Lean: the best step count for one pattern, and that one step count for all patterns is at most a stated factor worse
- [x] Notebook: the stop rules against the best step count in hindsight, prediction first
- [x] Book: a section in chapter 20
- [ ] When to stop, still open: a factor for the discrepancy principle with one threshold for the whole residual (the theorems are pattern by pattern); the size of the held-out estimate's error in Lean (Hoeffding and a union bound; recalled so far); the test error at new inputs, which does not split along the patterns; curves that dip twice over the steps; the Lean restyled (step 4)

### Looped transformers and test-time compute

- [x] Plain English: the ReLU wind tunnel run in a loop is one fold layer repeated (`Depth.lean`): the squiggles double per loop and the parameter count stays. More loops at test time buy squiggles with time instead of parameters (`book/connection-to-transformers/looped-transformers/README.md`, 18 Dec 2026)
- [x] Lean: a looped layer as a definition, the tent loop's `2^loops` squiggles at a fixed parameter count, and the slope it costs (`LoopedNetworks.lean`: a loop is a stack of copies, a stack is a loop with a step counter, no fixed rate of squiggles per parameter holds a loop)
- [x] The shrinking loop: a factor per loop off the distance to the answer, a stopping rule from the last step, and a slope limit for the answer that the loop count does not enter (three theorems, not asked for, found on the way)
- [x] Wind tunnel attention: attention as the averaging stage of the tunnel, plain English; the Lean was already there (`Attention.lean`, `AttentionRate.lean`)
- [x] Looped attention: the existing theorems use one scorer for every layer, so they are about the loop; mixing the input back in makes a shrinking loop (proved). The first wording of this item said a fold pushes the tokens apart again: measured, it did not (prediction failed at two sharpness values)
- [x] The sources checked against the arXiv pages: Dehghani et al. 2018, Bai et al. 2019, Dong et al. 2021, von Oswald et al. 2023, Giannou et al. 2023, Yang et al. 2024 (titles, authors, years; the results are recalled, not rederived)
- [x] Notebook: a looped tent layer, a shrinking loop, a looped attention layer and a looped gradient-step head, against loops at test time, prediction first (`looped_networks.ipynb`: 8 of 10 predictions held, P4c and P4e failed)
- [x] A link to the page in the README paragraph "What it connects to"
- [x] Test-time compute: one page on its three forms here (more loops, more samples averaged, more steps before an answer as in the amplification page), each with what is proved. The loops are section 7 of the looped page; the other two are not written
- [ ] Test-time compute, still open: the vote of more than three and its rate in Lean (recalled so far); the noisy checker in Lean (argued for bell-curve numbers and measured); how to split one budget between loops, steps and samples; samples from a model that is not a linear fit with dropout; a section in a chapter (step 5). The Lean was restyled on 18 Dec 2026 (step 4)
- [x] Keeping every loop's output (asked by the author on 18 Dec 2026): the retained tent loops draw the parabola with weights `1/4^t` within `1/4^(T+1)`, are the same at `x` and `1 - x` (so not a full Fourier series), and a scale does not change what a free readout reaches (`LoopedNetworks.lean`, section `RetainedLoops`); double descent against the loop count measured: none for the last output alone, a peak at loops + 2 = points for a readout of all outputs, the scale one over the loop number helps past it and one over the frequency hurts (`book/connection-to-transformers/looped-transformers/looped_retained_outputs.ipynb`, 12 of 12 predictions held, second read done; `book/connection-to-transformers/looped-transformers/README.md`, Sections 4 and 8)
- [x] Looped networks: the Lean restyled by a helper (step 4; 18 Dec 2026, proofs and comments only, no statement changed)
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

- [x] `book/connection-to-generalisation-and-robustness/lottery-ticket/README.md` (lottery tickets) (22 Dec 2026: `LotteryTicket.lean` with 16 theorems answers two of the open items (why small weights mark the weights to cut, and kernels of two layers) and the run on MNIST measures a third (that tickets exist), the notebook `lottery_ticket.ipynb` with the predictions written first, nine figures, rules F7 and F8)
- [ ] Lottery tickets: `LotteryTicket.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Lottery tickets: the loss after the best retraining for any Hessian (the weight squared over twice its entry in the inverse Hessian), in Lean; it is measured only
- [ ] Lottery tickets: the failed prediction (the cost order against the size order at 50% deleted), with the exact diagonal of the Hessian and more seeds
- [ ] Lottery tickets: why the start matters where the features move, and why the ticket is free there and not with fixed random features (one seed so far)
- [x] `book/connection-to-generalisation-and-robustness/dimpled-manifold/README.md` (adversarial examples and the dimpled manifold) (22 Dec 2026: `DimpleTraining.lean` with 14 theorems answers what training does to the slope across the sheet and curved sheets, the notebook `dimple_training.ipynb` with the predictions written first, eight figures, rule A15)
- [ ] Dimpled manifold: `DimpleTraining.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Dimpled manifold: a first-layer weight that reads a coordinate that is zero on all data does not train, for a whole layer and any later layers, in Lean (proved for one unit, measured for 64)
- [ ] Dimpled manifold: the two failed predictions (the local slope and the smallest step; the share of the slope off the sheet), with more seeds and a classifier
- [ ] Dimpled manifold: why the later layers grow in training, which is what makes the slope across large
- [x] `book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md` (benign overfitting) (22 Dec 2026: `JunkFeatures.lean` with 5 theorems answers two of the three open items (uneven junk, where the noise lies) and proves the assumption about the junk of a new input for the second moments; the notebook `junk_features.ipynb` with the predictions written first, six figures, rule S10 updated)
- [ ] Benign overfitting: `JunkFeatures.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Benign overfitting: the damage `n / (D − n − 1)` for Gaussian junk, in Lean (recollected and measured; Theorem 3 gives the rate for one overlap only)
- [ ] Benign overfitting: junk that is related between inputs (tempered overfitting): when it is harmless, with a verified reference
- [ ] Benign overfitting in a network whose features move (the kernel is fixed on the page)
- [x] `book/fundamentals-strong-directions-first/spectral-bias/README.md` (spectral bias, early stopping and grokking) (22 Dec 2026: `StoppingTime.lean` with 6 theorems proves the three statements the note only argued (early stopping, the late direction, down-up-down), the notebook `spectral_bias.ipynb` with the predictions written first, ten figures, rules O10 and T4 updated)
- [ ] Spectral bias: `StoppingTime.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Spectral bias: a condition on the strengths and the amounts under which the error at new inputs must turn twice (Theorem 2 is one example; the prediction P4 failed at one signal size and the shape appeared at larger ones)
- [ ] Spectral bias: a real grokking run, to tell a weak direction's long clock from a change of the features
- [ ] Spectral bias: why the smooth directions of a ReLU network are the strong ones (recollected; measured for one network, one seed)
- [x] `book/connection-to-how-training-works/edge-of-stability/README.md` (the edge of stability) (22 Dec 2026: `ProductModel.lean` with 9 theorems proves the way back from past the edge for a product of two weights, the catapult threshold and the flattest fit; the notebook `edge_of_stability.ipynb` with the predictions written first, eleven figures, rule O1 updated; two of five predictions failed)
- [ ] Edge of stability: `ProductModel.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Edge of stability: the failed prediction P1 (a start at 1.5 times the edge landed at 0.22 times it): a formula or a bound for where the product model lands as a function of the start
- [ ] Edge of stability: the failed prediction P5 (with momentum 0.9 the sharpness did not rest at `3.8 / lr`): a longer run, more seeds, and what level it rests at
- [ ] Edge of stability: the way back from past the edge for a network (proved only for a product of two weights; argued for the measured network)
- [ ] Edge of stability: why the sharpness of a network rises before it meets the edge (proved only that the strength of the product model grows while the output is short of the label)
- [x] `book/connection-to-regularisation-losses-and-games/flat-minima/README.md` (flat minima) (22 Dec 2026: `LayerRescaling.lean` with 7 theorems answers the open item on scaling one layer against the next and proves what a flat place buys; the notebook `flat_minima.ipynb` with the predictions written first, nine figures, rule O8 updated; the open item on whether flat valleys generalise got one small test, whose prediction failed)
- [ ] Flat minima: `LayerRescaling.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Flat minima: the failed prediction P2 (flatter networks had the larger gap, rank correlation −0.73, twelve networks, one seed): repeat with more seeds, training to a loss of zero and a task with a wider range of gaps
- [ ] Flat minima: the floor of the sharpness over all scalings of the layers of a deep ReLU network (proved only for two weights)
- [ ] Flat minima: why a flat place should mean a small gap (argued), with the units fixed
- [x] `book/connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md` (catastrophic forgetting) (22 Dec 2026: `ForgettingRemedies.lean` with 7 theorems answers the two open items on the remedies and on more parameters; the notebook `forgetting_remedies.ipynb` with the predictions written first, eight figures, three new sections in the chapter, rule F9; one prediction held and two were not testable by their own rule)
- [ ] Forgetting remedies: `ForgettingRemedies.lean` in the style of `book/notes/lean/STYLE.md`, by a helper
- [ ] Forgetting remedies: the two predictions that were not testable (the network forgot under 5 points): a harder pair of tasks, more seeds, and the same predictions again
- [ ] Forgetting remedies: why a trained wide network forgets less when a wider random layer leaves the similarity ratio where it is (forgetting at width 2 048 was 0.42 of that at width 32, one seed)
- [ ] Forgetting remedies: how much of the curvature the diagonal penalty keeps, and when that is enough
- [x] `book/connection-to-the-shape-of-a-network/mode-connectivity/README.md` (mode connectivity) (22 Dec 2026: `ShuffledUnits.lean` with 7 theorems answers the open items on shuffled units and on curved paths; the notebook `mode_connectivity.ipynb` with the predictions written first, seven figures, the page rebuilt in the format of the double descent page, rule E3 extended; two predictions held and one failed)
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

## Rules of thumb (asked 18 Dec 2026)

- [x] `book/rules-of-thumb/the-checklist/README.md`: the checklist of best practices, what the model says against what practitioners say, with the page to read (written 18 Dec 2026, 93 rules; the author read it and said "seems good"; the formulas are on `formulas.md`)
- [x] `book/rules-of-thumb/inverted-index/README.md`: from each page of the book to its rules, made by `scripts/rules_of_thumb.py`, with a check that fails when a page was not read or changed after it was read
- [x] The rules of thumb as a Claude skill (asked 18 Dec 2026): `.claude/skills/training-rules-of-thumb/` (`SKILL.md`, a calculator `scripts/calculate.py`, and copies of the checklist and the formulas made and checked by `scripts/make_rules_skill.py`; a Sonnet helper wrote it, second read done). Not done: tried on a real training run; the links are built from the `origin` remote, so the check fails in a fork until `--write` is run there
- [x] The formulas of the checklist as a widget: `book/rules-of-thumb/widget/` (three.js, kept in the repository, no request to another host; sliders for every setting, bars for the share of each pattern learned, a surface of the expected error over step count and weight decay, the read-out of `get_training_report` with the rule beside each line; a Sonnet helper wrote it, second read done). Not done: it is not in the site build, and orbiting with a real mouse was not tested

## The proposal of 8 Dec 2026

Added on 8 Dec 2026 at the author's word. Each item points to a section of
[the proposal](book/proposals/proposal-20261208.md), which gives the order of the week, the
predictions and the stop rules. A proof item is done when it is in `book/` and CI
checks it. A notebook item is done when it runs and its prediction has a verdict.

### Egg carton transformers (Priority 1)

- [x] E1: a page on the attention score as an egg carton over the query's and the key's position, with a by-hand example
- [x] E2, Lean: sinusoidal attention scores are an egg carton sum, and rotary scores are its difference half
- [x] E2, Lean: steeper, no better and closer for the score surface, under the hypotheses it meets
- [x] E2, Lean: tied (rotary) phases, the statement that survives or a counterexample (all three survive, through the one-input theorem in the gap; the rotary score reaches its band within a quarter wave)
- [x] E3: a notebook, "look g positions back" with squeezed position frequencies, and the prediction has a verdict (P1 to P5 and P7a hold; P6 and P7b fail)
- [x] E4: a place in the book (two sections of chapter 50)
- [x] A chapter of its own, with four diagrams: `book/connection-to-egg-cartons/the-egg-carton-transformer/README.md` (asked for by the author on 8 Dec 2026)
- [x] Thinned keys (the author's idea of 8 Dec 2026: `Q`, `K`, `V` continuous in the position, keys sampled less densely): Lean and page (`ThinnedKeys.lean`, `book/connection-to-transformers/thinned-keys/README.md`)
- [x] Thinned keys: the notebook, with its verdicts written into the page
- [x] `Q`, `K`, `V` in the frequency domain (the author's idea of 8 Dec 2026): Lean (`FrequencyDomainHead.lean`), notebook, and section 4 of chapter 60 with two diagrams and code
- [x] Chapter 60: how it differs from a normal transformer (table, two diagrams, code)
- [x] Frequency domain: keeping only the low frequencies of both matrices (the author's question of 8 Dec 2026): notebook and a part of chapter 60, section 4
- [ ] The older graphs of the book given "(lower is better)" or "(higher is better)" (rule of 8 Dec 2026 in `book/utils/WRITING.md`)
- [ ] Frequency domain: the softmax for a score that does not read the gap (open); a context with ends and a causal mask
- [ ] Frequency domain: a trained head stored as waves, with the product done on the waves
- [x] The two models of chapter 60 separated (asked by the author on 8 Dec 2026): the wave-stored one keeps the name egg carton transformer; the other is the position-score transformer, on `book/connection-to-transformers/position-score-transformer/README.md`
- [ ] Position-score transformer: the name changed in `egg_carton_vs_regular.ipynb` after its run, and the verdicts written into its page
- [x] Position-score transformer (called egg carton until 8 Dec 2026) against regular transformers, trained: the notebook and its verdicts (V1 holds; V2, V3, V4 fail)

### The hyperdimensional egg carton (Priority 2)

- [x] Hyper egg carton: does the closeness claim hold for `d` inputs beyond one dominant term (yes, in distribution: `HyperEggCartonReach.lean`, `book/connection-to-egg-cartons/hyper-egg-carton-reach/README.md`)
- [x] Hyper egg carton: does the number of terms needed depend on `d` (no term count is needed for the statement in distribution)
- [ ] Hyper egg carton: does a folding construction fill a `d`-cube
- [ ] Hyper egg carton: the Lean restyled by a helper

### Amplification and distillation (Priority 3)

- [x] A1: a page on the loop, the two regimes (shrinking steps, folding steps) and the error recursion, with by-hand examples
- [x] A2, Lean: a function applied `k` times has slope limit at most `L ^ k`
- [x] A2, Lean: the error recursion of a distilled step applied `k` times
- [x] A2, Lean: the kinks a one-step ReLU model needs to copy `k` steps of the tent map
- [x] A3: a notebook, four rounds of amplify then distill with a dial for the slope limit, and the prediction has a verdict (Q1 and Q2 hold; Q3 and Q4 fail)
- [x] A4: a place in the book
- [x] The sources checked (Christiano, Shlegeris and Amodei; Anthony, Tian and Barber; Silver and others) before they go into `references.bib`

### Rubber discs: the pressure comes from the walls

The two open "discs that touch" items of the second priority above are items 2 and 3 of this section of the proposal.

- [x] Chapter 12 and `book/connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md` say that the trained plates have one clamp per disc, cannot be built, and that their numbers are a bound
- [ ] The animation's middle panel shows the walls, the packing and the force chains

### The platonic representation hypothesis

- [x] K1, Lean: the same kernel and test rows give the same fitted curve, so the same slope, nearest distance and slope charge
- [x] K2: plain English, then Lean: nearly the same kernel gives nearly the same curve at new inputs (the two-term bound)
- [ ] K3: a notebook, kernel agreement against curve distance through the threshold, the models matched by rank (after R2), and the prediction has a verdict
- [ ] K4: a section of chapter 42, "The same kernel draws the same squiggly line"
- [x] K5: the connections audit (proved, measured or analogy) in `book/what-is-not-here/an-audit-of-the-connections/README.md`, and each analogy marked on its page
- [x] "Cheng" corrected to "Cheung" in `connection-to-similarity-and-counting/same-kernel/README.md` and chapter 42

### A loss that measures travel

- [x] T1: a page `book/details-travel/travel-loss/README.md`, with the two dials and the limits
- [x] T2, Lean: `travel_loss_equals_travel_squared`
- [x] T2, Lean: `travel_loss_does_not_read_one_input_at_a_time`
- [x] T2, Lean: `more_features_never_lengthen_the_trip` (the control)
- [x] T2, Lean (stretch): the travel loss at the start falls for squigglier starting sines, or a counterexample
- [x] T3: a notebook with the features fixed and the starting curve varied, the control beside it, and the prediction has a verdict
- [ ] T4: a section of chapter 5, "A loss that can see the squiggle", and a note on claim 3 in chapter 1

### The ReLU case of double descent

- [x] R1: the rank as a capped coupon count, compared with the measured rank
- [ ] R2: does the rank predict the peak, across the families and input dimensions
- [ ] R3: the whole spectrum against the test error at 513 units
- [ ] R4: column scaling and a ridge
- [ ] R5 (stretch, needs the graphics card): both layers trained
- [ ] The ReLU section of the double-descent note rewritten from R1 to R4, and a section of chapter 10 after R2

### One tutorial layout for every page

- [ ] The layout written once in `book/WRITING.md`, with the double-descent note as the golden example
- [x] Tutorial layout: `connection-to-egg-cartons/the-egg-carton-transformer/README.md`, with the names `Q`, `K`, `V` and a PyTorch sketch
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

- [x] Every note in the website and the PDF, each after the chapter it follows, with Previous and Next walking the whole order and a row in the contents (10 Dec 2026)
- [x] A check that fails when a note has no place in the book or when the lists are out of date (`book/tools/list_notes.py index --check`), and a link check on the built site (10 Dec 2026)
- [ ] Polish the early access pages into full pages of the book, one at a time, in reading order (start with the pages after chapters 6 to 12)
- [ ] Render the citations written as `[@key]` in the website and the PDF (they print as typed in chapters 49, 54 to 57, 59 and 60)
- [ ] PDF: the remaining lines that run past the margin (73 at the 10 Dec 2026 build, the worst a DOI string)

## Squiggles per parameter (asked 9 Dec 2026)

Added on 9 Dec 2026 at the author's word ("Can we make some proofs with claims for parameter
efficiency for the 4 different types of model. ... all of them are squiggly lines just some are
low poly than others", and later "could you also add leaky relu to the mix"). The page is
`book/connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md`.

- [x] Plain English: one table for steps, a ReLU layer, a leaky ReLU layer, the two stacks and one sine, with what pays for a squiggle in each (9 Dec 2026)
- [x] Lean, steps: a network whose first layer is `K` Heaviside steps makes at most `K` squiggles at any depth (`step_network_makes_at_most_one_squiggle_per_unit`, 9 Dec 2026)
- [x] Lean, one sine: `k` squiggles need frequency above `(k - 1) × π / length`, and `(k + 3/2) × π` is enough on the unit stretch (`wave_squiggles_are_paid_for_by_the_frequency`, `wave_makes_squiggles_inside_the_unit_stretch`, 9 Dec 2026)
- [x] Lean, leaky ReLU: a ReLU plus a straight line; one layer of `K` units makes at most `K + 2` squiggles; two leaky units fold like the tent, so a stack makes `2^d` (`leaky_layer_makes_at_most_unit_count_plus_two_squiggles`, `leaky_tent_stack_makes_two_to_the_layers_squiggles`, 9 Dec 2026)
- [x] Experiment: `book/connection-to-the-shape-of-a-network/squiggles-per-parameter/sine_against_relu_and_steps.ipynb`, predictions first, one seed: 13 of 17 held (9 Dec 2026)
- [x] Experiment: leaky ReLU (leak 0.01) added to the same notebook, predictions L1 to L6 written first: 6 of 6 held, and the first run's numbers came out unchanged (9 Dec 2026)
- [ ] Lean style: port `SquigglesPerParameter.lean` to `book/notes/lean/STYLE.md` (a Sonnet helper, brief `book/notes/lean/PORTING.md`)
- [ ] Book: a section or chapter for the table, with a diagram of the three kinds of squiggly line (flat pieces, straight pieces, smooth) and the graphs of the notebook
- [ ] Lean: the ceiling for a ReLU stack, at most `(2 × width)^depth` straight pieces on one input (recalled from Telgarsky 2016; needs a count of pieces under sums and compositions)
- [ ] Lean: `K` steps do reach `K` squiggles (argued by an example on the page), and the leaky layer's bound tightened from `K + 2` to `K + 1`
- [ ] Sums of sines: a bound on the squiggles of `K` waves by the largest frequency and `K` together (recalled; decide first whether it is within reach)

## The proposal of 1 Dec 2026

Added on 2 Dec 2026 at the author's word. Each item points to a section of
[the proposal](book/proposals/proposal-20261201.md). A proof item is done when
it is in `book/` and CI checks it. A notebook item is done when it
runs and its prediction has a verdict.

### Long context (sections A to F)

- [x] Long context: every recalled name of a method or paper checked against its source (27 of 33 confirmed, 5 corrected, 1 not found; the corrections are listed in book/connection-to-transformers/long-context-sources/README.md and not yet applied to the proposal)
- [x] A1, Lean: an attention layer with relative scores gives the same outputs when every position is shifted
- [x] A2, Lean: with a penalty on distance, the far tokens together get a share that falls geometrically
- [x] A3, Lean: stretched positions put every gap inside the trained range, and the price in slope for position codes
- [x] A3, Lean: only a slow clock needs the squeeze (a coverage statement)
- [x] B2, Lean: the reach of a stack of windows with doubling gaps
- [x] B3, Lean: with a global token, any two tokens are two layers apart
- [x] B4, Lean: dropping tokens with total share `p` moves the output by at most `p` times the range
- [x] B5, Lean: attention weights for keys of one length are an average of random waves
- [x] C1, Lean: with a causal mask, tokens added later change no earlier output (the key-value cache)
- [x] D1, Lean: reading only the retrieved passages differs by at most the dropped share times the range
- [x] D2, Lean: a summary loses nothing when the answer depends only on what it keeps
- [x] D2, Lean: a summary of fixed size gives two contexts the same summary once there are too many contexts
- [x] D3, Lean: two stored tokens with the same value can be merged into one that carries both weights
- [x] E1, Lean: remembering across `n` steps needs gates within about `1 / n` of one
- [x] E2, Lean: the reach of a cache carried between segments
- [x] F1, Lean: a token repeated `k` times gets the share of one copy with `log k` added to its score
- [x] Long context, chapter: positions that carry over (A1, A2, A3)
- [x] Long context, chapter: attending to less (B1 to B5)
- [x] Long context, chapter: keeping what was computed (C1, D3)
- [x] Long context, chapter: putting less in (D1, D2)
- [x] Long context, chapter: a state instead of a context (E1, E2)
- [x] Long context, chapter: the prompt (F1, F2) (chapter 59; F2 has no Lean statement and is marked open there)

### SwiGLU (section G)

- [x] G1, Lean: one gated unit computes `x_i * x_j`, the parity of two bits
- [x] G1, Lean: the number of ReLU units that `x * y` needs grows as the allowed error falls
- [x] G1, Lean: close to zero the swish is half its input plus a small square term
- [x] G1, Lean: the slope of a product on a box (R per factor; 2R when both move)
- [x] G2, Lean: the slope of the swish lies between about -0.1 and 1.1
- [x] G4 step 1, Lean: the most squiggles per parameter for a ReLU, a bilinear and a SwiGLU layer
- [x] G4 step 2, Lean: the fewest parameters each layer needs for a target with `k` squiggles
- [x] G4 step 3, Lean: the sandwich for the two layers side by side, and where the trade turns
- [x] G4: a notebook, with the prediction written before the run (51 checks pass, 2 predictions missed; pilots were run before the predictions, as the notebook says)
- [x] SwiGLU: a place in the book (chapter 53)

### Fourier series and fractals (section I)

- [x] I, Lean: the slope of a sum of `N` waves is at most the sum of amplitude times frequency
- [x] I, Lean: the series has finite slope when `r * s < 1`, and a bound that grows as `(r * s)^N` otherwise
- [ ] I, Lean: a lower bound on crossings for a lacunary sum, and the kinks a ReLU network then needs
- [x] I: a notebook, with the prediction written before the run
- [x] I: a place in the book (chapter 51)

### The heat equation (section J)

- [x] J, Lean: a wave under heat has slope at most `1 / sqrt(2 e t)` times its amplitude
- [x] J, Lean: after time `t` a curve bounded by `M` has slope at most `M / sqrt(pi t)`
- [x] J, Lean: heat moves a curve of slope `L` by at most `L sqrt(4 t / pi)`
- [x] J, Lean: the sandwich after heat as a function of `t`, and the best `t`
- [x] J, Lean: noise on the input is heat, beyond lines
- [x] J: a notebook, with the prediction written before the run
- [x] J: a place in the book (chapter 52)

### A Bibliography in every chapter

- [x] Bibliography: `book/WRITING.md` says to cite from `references.bib`, and to add an entry only after checking it
- [x] Bibliography: a check script, run with the book check on each push
- [ ] Bibliography: a Bibliography section in every chapter (5 of 59: chapters 54, 55, 56, 57 and 59, with 15 checked entries; the book check --strict lists the rest)

## Diagrams in the chapters

Added on 2 Dec 2026 with the standard above. Each item is done when the chapter has an explanatory diagram (a schematic drawn by a script from the chapter's numbers, with alt text saying it is a schematic), placed next to the claim it explains.

- [x] A check that fails when a chapter lacks a Lean proof, an experiment, a diagram or a graph (in `book/tools/check_book.py`)
- [x] A diagram in chapter 1
- [x] A diagram in chapter 2
- [x] A diagram in chapter 3
- [x] A diagram in chapter 4
- [x] A diagram in chapter 5
- [x] A diagram in chapter 6
- [x] A diagram in chapter 7
- [x] A diagram in chapter 8
- [x] A diagram in chapter 9
- [x] A diagram in chapter 10
- [x] A diagram in chapter 11
- [x] A diagram in chapter 12
- [x] A diagram in chapter 13
- [x] A diagram in chapter 14
- [x] A diagram in chapter 15
- [x] A diagram in chapter 16
- [x] A diagram in chapter 17
- [x] A diagram in chapter 18
- [x] A diagram in chapter 19
- [x] A diagram in chapter 20
- [x] A diagram in chapter 21
- [x] A diagram in chapter 22
- [x] A diagram in chapter 23
- [x] A diagram in chapter 24
- [x] A diagram in chapter 25
- [x] A diagram in chapter 26
- [x] A diagram in chapter 27
- [x] A diagram in chapter 28
- [x] A diagram in chapter 29
- [x] A diagram in chapter 30
- [x] A diagram in chapter 31
- [x] A diagram in chapter 32
- [x] A diagram in chapter 33
- [x] A diagram in chapter 34
- [x] A diagram in chapter 35
- [x] A diagram in chapter 36
- [x] A diagram in chapter 37
- [x] A diagram in chapter 38
- [x] A diagram in chapter 39
- [x] A diagram in chapter 40
- [x] A diagram in chapter 41
- [x] A diagram in chapter 42
- [x] A diagram in chapter 43
- [x] A diagram in chapter 44
- [x] A diagram in chapter 45
- [x] A diagram in chapter 46
- [x] A diagram in chapter 47
- [x] A diagram in chapter 48
- [x] A diagram in chapter 49

## Python outside notebooks, and notebooks without links

Added on 2 Dec 2026 with the rule "Where Python code lives" in [`CLAUDE.md`](CLAUDE.md): code that runs an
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

- [x] Script to notebook: `experiments/connections/draw_egg_carton_diagrams.py` (chapter 50)
- [x] Script to notebook: `experiments/connections/draw_fourier_series_diagrams.py` (chapter 51)
- [x] Script to notebook: `experiments/connections/draw_heat_equation_diagrams.py` (chapter 52)
- [x] Script to notebook: `experiments/connections/draw_gated_layers_diagrams.py` (chapter 53)
- [x] Script to notebook: `experiments/diagrams/draw_ch01_to_08.py` (chapters 1 to 8)
- [x] Script to notebook: `experiments/diagrams/draw_ch09_to_16.py` (chapters 9 to 16)
- [x] Script to notebook: `experiments/diagrams/draw_ch17_to_24.py` (chapters 17 to 24; being written, 2 Dec 2026)
- [x] Script to notebook: `experiments/diagrams/draw_ch25_to_32.py` (chapters 25 to 32; being written, 2 Dec 2026)
- [x] Script to notebook: `experiments/diagrams/draw_ch33_to_40.py` (chapters 33 to 40; being written, 2 Dec 2026)

Experiment scripts in the optics pages of `book/connection-to-exotic-hardware-light-and-rubber/` (long runs, some on the graphics card: a thin notebook that imports the utils and calls the run; the graphics-card clearance rule still applies):

- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizers/make_digit_animation.py`
- [x] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizers/run_discs.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_fabrication.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_lamp.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_made_plate.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/run_sweep.py`
- [ ] Script to notebook: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/tune_recipe.py`

Experiment scripts in `scripts/` (each is moved into a notebook, or deleted if a notebook already covers it; the chapters that cite it keep working):

- [x] Script to notebook: `scripts/coverage_measure.py`
- [x] Script to notebook: `scripts/double_descent.py`
- [x] Script to notebook: `scripts/fourier_params.py`
- [ ] Script to notebook: `scripts/frequency_isolation.py`
- [x] Script to notebook: `scripts/hilbert.py`
- [ ] Script to notebook: `scripts/initial_mse.py`
- [ ] Script to notebook: `scripts/more_effects.py`
- [ ] Script to notebook: `scripts/quantum.py`
- [x] Script to notebook: `scripts/random_relu_length.py`
- [x] Script to notebook: `scripts/relu_chain.py`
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

- [x] Notebook link to the book: `book/connection-to-egg-cartons/the-egg-carton/egg_carton.ipynb` (chapter 50)
- [x] Notebook link to the book: `book/connection-to-surfaces-and-waves/the-wave-series/fourier_series.ipynb` (chapter 51)
- [x] Notebook link to the book: `book/connection-to-heat-and-smoothing/heat/heat_equation.ipynb` (chapter 52)
- [x] Notebook link to the book: `book/connection-to-gated-layers/gated-layers/swiglu_trade.ipynb` (chapter 53)
- [x] Notebook link to the book: `book/connection-to-famous-problems/parity-is-a-zigzag/parity_zigzag.ipynb` (chapter 49)
- [x] Notebook link to the book: `book/connection-to-famous-problems/the-waves-of-the-primes/prime_clocks.ipynb` (chapter 48)
- [ ] Notebook link to the book: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/plates_that_can_be_made.ipynb` (no chapter cites it, only `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md`; chapter 12 is the nearest, the author decides)
- [ ] Notebook link to the book: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/polarizer_classifier.ipynb` (no chapter cites it, only `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md`; chapter 12 is the nearest, the author decides)
- [x] Notebook section headers: `book/what-is-not-here/what-is-not-here/ch47_what_is_not_here.ipynb` (1 section header; add one per experiment)

## Priority 1: a search tool over the theorems

Made the first priority by the author on 25 Nov 2026: "an index/glossary and a
python CLI to search over theorems and proofs would be helpful for agents
using the codebase." It comes before the egg carton.

- [x] Search tool: `scripts/find_theorem.py` finds a theorem or a definition by words, by name or by an old name
- [x] Search tool: it shows what a proof uses, what uses it, and where the book quotes it
- [x] Search tool: a generated index and glossary page, `book/notes/theorem-index.md`
- [x] Search tool: CI fails when the index page is out of date
- [x] Search tool: its own test passes, and a second reader has tried it on real questions
- [x] Search tool: `CLAUDE.md` tells agents to use it

## Proofs

- [x] The squiggly line theorem, checked by Lean and rebuilt on every push
- [x] Every Lean statement quoted in the book matches the sources
- [x] Chapter 18: strong directions first for any kernel
- [x] Chapter 18: the Fourier version
- [x] Chapter 17: open item 1 about plates
- [ ] Chapter 17: open item 2 about plates
- [x] Chapter 5: a proof that standard initialisation gives the same loss at every width
- [x] Theorem names in the style of the rest of the code: `Networks/Bridge.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/Depth.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/DoubleDescent.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/ExchangeRate.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/FourierLift.lean`
- [x] Theorem names in the style of the rest of the code: `Connections/ParityZigzag.lean`
- [x] Theorem names in the style of the rest of the code: `Connections/PrimeWaves.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/Initialisation.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/Kernel.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/Lift.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/LinearModel.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/MarkovChains.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/NarrowChain.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/Polarizer.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/Positions.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/RadialBasis.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/RandomFourier.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/TentCloser.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/ThreePolarizers.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/TrainedPlate.lean`
- [x] Theorem names in the style of the rest of the code: `Networks/TravellingLight.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Activations.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Attention.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/AttentionRate.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Bottleneck.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Capacity.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/CodeLength.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Convolution.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/DepthSeparation.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Eikonal.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Gain.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/HardChoices.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/KolmogorovArnold.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Mixtures.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/ModeConnectivity.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/NetworkSlope.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/NeuralCollapse.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Residual.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/RmsNorm.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/SignedDistance.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/SkipAndNorm.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/Temperature.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/UniversalApproximation.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NetworkShape/VanishingGradients.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/Averaging.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/BenignOverfitting.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/BiasVariance.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/Counting.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/Dimple.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/Forgetting.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/Mixing.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/Neighbours.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/OnAverage.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/Pruning.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/NewInputs/SameKernel.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/AdamW.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/BatchSize.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/ComputeBudget.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/CrossEntropy.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/Dropout.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/EdgeOfStability.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/GanGame.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/KernelSpectrum.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/LeastAction.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/Optimisers.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/Perceptron.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/PolicyGradient.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/Regularisers.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/Reparam.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/SmallSteps.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/SpectralBias.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/StepRules.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/Symmetry.lean`
- [x] Theorem names in the style of the rest of the code: `Supporting/Training/WeightDecay.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Compression.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Conjecture.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Coverage.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Defs.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Marginal.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Oscillation.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/RandomFunction.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/RandomPhase.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Sandwich.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/SineCloser.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/SquigglyLineTheorem.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Verdict.lean`
- [x] Theorem names in the style of the rest of the code: `Theorem/Vocabulary.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Bridge.lean`
- [ ] Long proof steps split into named lines, repeated steps made lemmas: `Networks/Depth.lean`
- [x] Long proof steps split into named lines, repeated steps made lemmas: `Networks/DoubleDescent.lean`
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
- [x] Double descent, the shape: the weakest strength falls until the threshold and rises after (`Networks/DoubleDescentShape.lean`, `weakest_strength_falls_until_the_threshold_and_rises_after`)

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

- [x] All 49 chapters written
- [x] A figure in chapter 1
- [x] A figure in chapter 3
- [x] A figure in chapter 4
- [x] A figure in chapter 5
- [x] A figure in chapter 6
- [x] A figure in chapter 7
- [x] A figure in chapter 8
- [x] A figure in chapter 9
- [x] A figure in chapter 10
- [x] A figure in chapter 11
- [x] A figure in chapter 12
- [x] A figure in chapter 13
- [x] A figure in chapter 14
- [x] A figure in chapter 15
- [x] A figure in chapter 16
- [x] A figure in chapter 17
- [x] A figure in chapter 18
- [x] A figure in chapter 19
- [x] A figure in chapter 20
- [x] A figure in chapter 21
- [x] A figure in chapter 22
- [x] A figure in chapter 23
- [x] A figure in chapter 24
- [x] A figure in chapter 25
- [x] A figure in chapter 26
- [x] A figure in chapter 27
- [x] A figure in chapter 28
- [x] A figure in chapter 29
- [x] A figure in chapter 30
- [x] A figure in chapter 31
- [x] A figure in chapter 32
- [x] A figure in chapter 33
- [x] A figure in chapter 34
- [x] A figure in chapter 35
- [x] A figure in chapter 36
- [x] A figure in chapter 37
- [x] A figure in chapter 38
- [x] A figure in chapter 39
- [x] A figure in chapter 40
- [x] A figure in chapter 41
- [x] A figure in chapter 42
- [x] A figure in chapter 43
- [x] A figure in chapter 44
- [x] A figure in chapter 45
- [x] A figure in chapter 46
- [x] A figure in chapter 47
- [x] A figure in chapter 48
- [x] A figure in chapter 49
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
- [x] BibTeX: the book builds from the shared file
- [x] BibTeX: the paper builds from the shared file
- [x] Chapter 2: the planned edits
- [ ] Chapter 6: the planned edits
- [ ] Chapter 7: the planned edits
- [ ] Chapter 8: the planned edits
- [ ] Chapter 17: the planned edits
- [ ] Chapter 18: the planned edits
- [ ] Chapter 19: the planned edits
- [x] Chapter 17: the notebook check of the quarter turn matches the Lean statement
- [x] Chapters 16 and 44: the damage law, read against the chapter and settled
- [x] Chapter 20: weight decay against early stopping, read against the chapter and settled
- [x] Chapter 28: the gap to the product bound, read against the chapter and settled
- [x] Chapter 30: the signal after 50 layers, read against the chapter and settled
- [x] Chapter 31: the stretch of a random skip stack, read against the chapter and settled
- [x] Chapter 32: the loose depth-separation bound, read against the chapter and settled
- [x] Chapter 33: the reach of a convolution stack, read against the chapter and settled
- [x] Chapter 39: the hypothesis on the Hopfield state, read against the chapter and settled
- [x] Chapter 46: which distance on inputs the chapter uses, stated
- [x] Double descent note rewritten: preliminaries, takeaways, one subsection per theorem, ordered by dependency (`book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md`)
- [x] Preliminaries page with diagrams (`book/front-and-back-matter/preliminaries/README.md`, drawn by `book/front-and-back-matter/preliminaries/diagrams_preliminaries.ipynb`). It sits between the preface and chapter 1 in the site and PDF builds
- [ ] Chapter 10: a section on the double-descent shape theorem (statement, the dip graph from the notebook, a diagram of the weakest pattern), linking the note and the notebook
- [ ] Link `book/front-and-back-matter/preliminaries/README.md` from the chapters that use its words (1, 4, 9, 10); the "Chapter N: a Preliminaries section" items can point to it as well

## Experiments

- [x] A notebook for chapter 1
- [x] A notebook for chapter 3
- [x] A notebook for chapter 4
- [x] A notebook for chapter 5
- [x] A notebook for chapter 6
- [x] A notebook for chapter 7
- [x] A notebook for chapter 8
- [x] A notebook for chapter 9
- [x] A notebook for chapter 10
- [x] A notebook for chapter 11
- [x] A notebook for chapter 12
- [x] A notebook for chapter 13
- [x] A notebook for chapter 14
- [x] A notebook for chapter 15
- [x] A notebook for chapter 16
- [x] A notebook for chapter 17
- [x] A notebook for chapter 18
- [x] A notebook for chapter 19
- [x] A notebook for chapter 20
- [x] A notebook for chapter 21
- [x] A notebook for chapter 22
- [x] A notebook for chapter 23
- [x] A notebook for chapter 24
- [x] A notebook for chapter 25
- [x] A notebook for chapter 26
- [x] A notebook for chapter 27
- [x] A notebook for chapter 28
- [x] A notebook for chapter 29
- [x] A notebook for chapter 30
- [x] A notebook for chapter 31
- [x] A notebook for chapter 32
- [x] A notebook for chapter 33
- [x] A notebook for chapter 34
- [x] A notebook for chapter 35
- [x] A notebook for chapter 36
- [x] A notebook for chapter 37
- [x] A notebook for chapter 38
- [x] A notebook for chapter 39
- [x] A notebook for chapter 40
- [x] A notebook for chapter 41
- [x] A notebook for chapter 42
- [x] A notebook for chapter 43
- [x] A notebook for chapter 44
- [x] A notebook for chapter 45
- [x] A notebook for chapter 46
- [x] A notebook for chapter 47
- [x] A notebook for chapter 48
- [x] A notebook for chapter 49
- [x] The notebook of chapter 14 read by a second reader
- [x] The notebook of chapter 15 read by a second reader
- [x] The notebook of chapter 16 read by a second reader
- [x] The notebook of chapter 17 read by a second reader
- [x] The notebook of chapter 18 read by a second reader
- [x] The notebook of chapter 19 read by a second reader
- [x] The notebook of chapter 20 read by a second reader
- [x] The notebook of chapter 21 read by a second reader
- [x] The notebook of chapter 22 read by a second reader
- [x] The notebook of chapter 23 read by a second reader
- [x] The notebook of chapter 24 read by a second reader
- [x] The notebook of chapter 25 read by a second reader
- [x] The notebook of chapter 26 read by a second reader
- [x] The notebook of chapter 27 read by a second reader
- [x] The notebook of chapter 28 read by a second reader
- [x] The notebook of chapter 29 read by a second reader
- [x] The notebook of chapter 30 read by a second reader
- [x] The notebook of chapter 31 read by a second reader
- [x] The notebook of chapter 32 read by a second reader
- [x] The notebook of chapter 33 read by a second reader
- [x] The notebook of chapter 34 read by a second reader
- [x] The notebook of chapter 35 read by a second reader
- [x] The notebook of chapter 36 read by a second reader
- [x] The notebook of chapter 37 read by a second reader
- [ ] The notebook of chapter 38 read by a second reader
- [x] The notebook of chapter 39 read by a second reader
- [ ] The notebook of chapter 40 read by a second reader
- [ ] The notebook of chapter 41 read by a second reader
- [ ] The notebook of chapter 42 read by a second reader
- [x] The notebook of chapter 43 read by a second reader
- [x] The notebook of chapter 44 read by a second reader
- [ ] The notebook of chapter 45 read by a second reader
- [ ] The notebook of chapter 46 read by a second reader
- [ ] The notebook of chapter 47 read by a second reader
- [x] The notebook of chapter 48 read by a second reader
- [x] The notebook of chapter 49 read by a second reader
- [ ] A test of whether the theory can guess hyperparameters
- [x] Double descent: the weakest-strength dip at the threshold measured (Experiment 2 of `book/connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb`)

## Publishing

- [x] A PDF built on every push
- [x] A web edition built on every push
- [x] A draft of the paper
- [x] Lean highlighting on the website, built and looked at
- [x] The book and `book/notes/` checked against the Lean sources on every push
- [x] Lean names, links and code blocks checked against the sources: `book/details-the-theorem/general-theorem/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/details-the-theorem/phase-matching/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/details-the-kernel/chain-of-markov-chains/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-the-shape-of-a-network/fourier-lift/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/details-travel/fourier-parameters/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-the-shape-of-a-network/kernel-trick/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-the-shape-of-a-network/position-embeddings/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-the-shape-of-a-network/radial-basis/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-exotic-hardware-light-and-rubber/polarizers/README.md`
- [x] Lean names, links and code blocks checked against the sources: `book/connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md`
