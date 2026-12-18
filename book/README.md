# The Squiggly Line Theorem: A Guided Tour of the Proofs

*By Claude and Souradeep Nanda.*

A book for people who want to understand the proofs in this repository
and do not know where to start. It goes through them in the order of the
ideas, from one picture to the theorem, and then on to what the same
tools say about neural networks.

You need to be able to read Python and to remember school mathematics.
You do not need to know Lean.

- **Read it here:** start with the [preface](00-preface.md).
- **Read it on the web:** [https://ghost---shadow.github.io/squiggly-line-theorem/](https://ghost---shadow.github.io/squiggly-line-theorem/)
- **Read it as a PDF:** a PDF is built for every tagged version and
  attached to the
  [release](https://github.com/Ghost---Shadow/squiggly-line-theorem/releases/latest).
- **Cite it:** see [how to cite this book](how-to-cite.md).
- **Reuse it:** the book is in the public domain, [CC0 1.0](license.md).

## Contents

[Preface](00-preface.md): who the book is for, and three ways through it.

[Preliminaries: the words, with pictures](preliminaries.md): nearest distance, reach, slope,
residual, travel, strength and the kernel, one diagram each. Read it first, or come back
to it when a word is new.

### Part I. The theorem

| Chapter | What you learn |
|---|---|
| [1. Two distances](01-two-distances.md) | The picture, the conjecture as three claims, and the two meanings of "close". |
| [2. How to read a proof here](02-reading-a-proof.md) | Enough Lean to read every statement in the repository. |
| [Which theorems need no axiom](notes/lean-axioms.md) | Early access. |
| [3. Slope](03-slope.md) | The slope sandwich: a curve buys nearness with slope and nothing else. |
| [4. Nearness](04-nearness.md) | What "squiggly" means as a number, and the small shift that fits anything. |
| [5. What the loss cannot see](05-the-blind-loss.md) | The loss at the start reads one input at a time, so it is blind to squiggle. |
| [6. The theorem for sines](06-the-sine.md) | The three results put together on one family of curves. |
| [Training can use the nearness, once the phase matches](notes/theorem/phase-matching.md) | Early access. |
| [7. The theorem for any function](07-any-function.md) | Nothing was special about the sine: squeeze any function. |
| [The squiggly line theorem, without the sines](notes/theorem/general-theorem.md) | Early access. |

### Part II. Networks

| Chapter | What you learn |
|---|---|
| [8. Folds](08-folds.md) | How depth buys squiggle, and why width cannot keep up. |
| [Resolution of the Squiggly Line Conjecture](notes/RESOLUTION.md) | Early access. |
| [Experiment Log — full re-run, 19 September 2026](notes/EXPERIMENT_LOG.md) | Early access. |
| [9. Travel](09-travel.md) | A bigger model does not start lower. It starts nearer to a fit. |
| [What adding parameters changes, in plain words](notes/networks/fourier-parameters.md) | Early access. |
| [A loss that measures travel](notes/networks/travel-loss.md) | Early access. |
| [10. The kernel](10-the-kernel.md) | Training sees only the kernel; one factor per step; double descent. |
| [A chain of Markov chains](notes/networks/chain-of-markov-chains.md) | Early access. |
| [The bridge between the Fourier model and the ReLU wind tunnel](notes/networks/fourier-and-relu-bridge.md) | Early access. |
| [Tent waves and hinges: the two wave families with ReLUs](notes/networks/relu-tent-families.md) | Early access. |
| [How many different features a ReLU layer has at the training points](notes/networks/relu-rank.md) | Early access. |
| [11. The lift](11-the-lift.md) | Squiggly below, flat above: Fourier features, bumps and positions. |
| [Squiggly below, flat above: the kernel trick](notes/networks/kernel-trick.md) | Early access. |
| [The Fourier lift: Fourier features, position signals and convolution](notes/networks/fourier-lift.md) | Early access. |
| [Radial basis functions: the width of a bump is its slope](notes/networks/radial-basis.md) | Early access. |
| [Position embeddings](notes/networks/position-embeddings.md) | Early access. |
| [12. Layers as polarizers](12-polarizers.md) | Why many small turns lose almost nothing, and one big turn loses all. |
| [Three polarizers, and the photon's squiggly line](notes/networks/three-polarizers.md) | Early access. |
| [The wind tunnel, in plain words](notes/networks/wind-tunnel-and-polarizers.md) | Early access. |
| [A trained plate between two polarizers](notes/networks/polarizer-classifier.md) | Early access. |
| [Squeezed rubber discs as plates you can set by hand](notes/networks/rubber-discs.md) | Early access. |
| [A plate of squeezed rubber discs: how one disc works](notes/networks/rubber-disc-plate.md) | Early access. |
| [Rubber discs packed in a frame: the pressure comes from the walls](notes/networks/packed-discs.md) | Early access. |

### Part III. The same tools elsewhere: a map

Four short chapters. Each is the map of one of the parts that follow.

| Chapter | What you learn |
|---|---|
| [13. One factor, again and again](13-one-factor.md) | Spectral bias, the largest learning rate, weight decay, Adam. |
| [14. Three ways to combine slope](14-combining-slope.md) | Stacking multiplies it, averaging never raises it, a skip adds one. |
| [15. Averages](15-averages.md) | Attention, in-context learning, diffusion, and why counting is hard. |
| [16. New inputs](16-new-inputs.md) | Benign overfitting, pruning, forgetting, adversarial examples. |
| [Insights: what the proofs have in common](notes/insights.md) | Early access. |

### Part IV. Training, proof by proof

How the tools connect to what is known about training. One topic per
chapter, in the order to read them.

| Chapter | What you learn |
|---|---|
| [17. The shortest trip](17-the-shortest-trip.md) | Gradient descent reaches the nearest fit: its implicit bias. |
| [The trained path as a path of least action](notes/supporting/training/least-action.md) | Early access. |
| [18. Strong directions first](18-strong-directions-first.md) | Spectral bias, and why stopping early keeps out noise. |
| [Spectral bias: strong directions first](notes/supporting/training/spectral-bias.md) | Early access. |
| [19. The largest step](19-the-largest-step.md) | The edge of stability, schedules, momentum. |
| [The edge of stability](notes/supporting/training/edge-of-stability.md) | Early access. |
| [20. Weight decay and early stopping](20-weight-decay-and-early-stopping.md) | Two habits that put the same floor under every direction. |
| [Weight decay, early stopping and spare parameters are one thing](notes/supporting/training/weight-decay.md) | Early access. |
| [When to stop training: what can be said formally](notes/supporting/training/when-to-stop.md) | Early access. |
| [21. Dropout, noise and other regularisers](21-dropout-and-noise.md) | Dropout, lasso, input noise, mixup, distillation. |
| [Dropout is weight decay](notes/supporting/training/dropout.md) | Early access. |
| [22. Batches, small steps and budgets](22-batches-steps-and-budgets.md) | The linear scaling rule, warm-up, and how to split a compute budget. |
| [Batch size and learning rate](notes/supporting/training/batch-size.md) | Early access. |
| [Many small steps](notes/supporting/training/small-steps.md) | Early access. |
| [Chinchilla: how to split a compute budget](notes/supporting/training/compute-budget.md) | Early access. |
| [23. Adam, AdamW and clipping](23-adam-and-clipping.md) | What changes when the step ignores the size of the gradient. |
| [Rules for the step: Adam, clipping, low-rank training and rounding](notes/supporting/training/step-rules.md) | Early access. |
| [24. Symmetry: flat minima and normalisation](24-symmetry.md) | Why sharpness is slippery, and what normalisation does to the weights. |
| [Flat minima: flatter is farther](notes/supporting/training/flat-minima.md) | Early access. |
| [Symmetries: changes to the weights that leave the line alone](notes/supporting/training/symmetry.md) | Early access. |
| [25. Classification](25-classification.md) | Softmax and cross-entropy run on the same machine as squared error. |
| [Cross-entropy: classification in the same picture](notes/supporting/training/cross-entropy.md) | Early access. |
| [26. The perceptron, XOR and no free lunch](26-the-perceptron.md) | The oldest results of the field, in the terms of this book. |
| [The perceptron, XOR and no free lunch: nearness to a boundary](notes/supporting/training/perceptron.md) | Early access. |
| [27. Two players: the GAN game](27-two-players.md) | Why training two networks against each other is unstable. |
| [The GAN game: the best critic, and why the players spiral](notes/supporting/training/gan-game.md) | Early access. |

### Part V. Architecture, proof by proof

| Chapter | What you learn |
|---|---|
| [28. The slope of a network](28-the-slope-of-a-network.md) | Layers multiply slope; adversarial examples; temperature. |
| [How steep a network can be, and what that slope costs](notes/supporting/network-shape/network-slope.md) | Early access. |
| [29. The distance field](29-the-distance-field.md) | Signed distance functions and the eikonal equation. |
| [Signed distance functions](notes/supporting/network-shape/signed-distance.md) | Early access. |
| [30. Signals through depth](30-signals-through-depth.md) | Vanishing and exploding gradients, and He initialisation. |
| [Vanishing and exploding signals](notes/supporting/network-shape/vanishing-gradients.md) | Early access. |
| [A gain per step: He initialisation and the Bellman update](notes/supporting/network-shape/gain.md) | Early access. |
| [31. Skips and normalisation](31-skips-and-normalisation.md) | Residual layers, the LSTM cell, and why they hold the factor at one. |
| [Skip connections and normalisation, as polarizers](notes/supporting/network-shape/skip-and-norm.md) | Early access. |
| [32. Depth against width](32-depth-against-width.md) | Depth separation and universal approximation. |
| [Depth separation: what a wide, shallow network cannot do cheaply](notes/supporting/network-shape/depth-separation.md) | Early access. |
| [Universal approximation, and what it costs](notes/supporting/network-shape/universal-approximation.md) | Early access. |
| [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](notes/connections/squiggles-per-parameter.md) | Early access. |
| [33. Convolution](33-convolution.md) | Local layers, stride and what a window cannot see. |
| [Convolution, stride and upsampling](notes/supporting/network-shape/convolution.md) | Early access. |
| [34. Capacity and compression](34-capacity-and-compression.md) | How much a model can store, bottlenecks and code length. |
| [Storage capacity: what a network can memorise](notes/supporting/network-shape/capacity.md) | Early access. |
| [The information bottleneck, by counting](notes/supporting/network-shape/information-bottleneck.md) | Early access. |
| [Compression: folds, code length and travel](notes/supporting/network-shape/code-length.md) | Early access. |
| [35. The landscape](35-the-landscape.md) | Mode connectivity and neural collapse. |
| [Mode connectivity: when two fits are joined by a straight line](notes/supporting/network-shape/mode-connectivity.md) | Early access. |
| [Neural collapse: why the classes end up on a simplex](notes/supporting/network-shape/neural-collapse.md) | Early access. |

### Part VI. Averages, proof by proof

| Chapter | What you learn |
|---|---|
| [36. Attention](36-attention.md) | Attention as an average, how it merges tokens, in-context learning. |
| [Attention: a weighted average, and one step of training](notes/supporting/network-shape/attention.md) | Early access. |
| [37. Ensembles and the ideal denoiser](37-ensembles-and-the-denoiser.md) | Why ensembles help, and what a diffusion model is aiming at. |
| [Averages: ensembles, weight averaging and the ideal denoiser](notes/supporting/new-inputs/averaging.md) | Early access. |
| [38. Mixing](38-mixing.md) | Graph networks, noise schedules, augmentation and guidance. |
| [Mixing: graph networks, diffusion schedules, augmentation, guidance](notes/supporting/new-inputs/mixing.md) | Early access. |
| [39. Hard choices and temperature](39-hard-choices-and-temperature.md) | The straight-through trick, cold softmax, Hopfield recall, codebooks. |
| [40. Neighbours](40-neighbours.md) | Nearest neighbours, k-means and contrastive learning. |
| [Nearness in use: neighbours, k-means, contrastive learning](notes/supporting/new-inputs/neighbours.md) | Early access. |
| [41. Counting](41-counting.md) | Why a count is the worst thing to ask of an average. |
| [Counting: why a model can draw six fingers](notes/supporting/new-inputs/counting.md) | Early access. |

### Part VII. New inputs, proof by proof

| Chapter | What you learn |
|---|---|
| [42. Same kernel, same predictions](42-same-kernel.md) | When two different models are one learner. |
| [Same kernel, same predictions](notes/supporting/new-inputs/same-kernel.md) | Early access. |
| [43. Bias and variance](43-bias-and-variance.md) | The oldest trade-off, and where regularisation sits on it. |
| [Bias and variance, and what the dial is](notes/supporting/new-inputs/bias-variance.md) | Early access. |
| [44. Benign overfitting](44-benign-overfitting.md) | How fitting noise exactly can be harmless. |
| [Benign overfitting: fitting the noise without paying for it](notes/supporting/new-inputs/benign-overfitting.md) | Early access. |
| [45. Pruning and forgetting](45-pruning-and-forgetting.md) | Lottery tickets and catastrophic forgetting. |
| [Catastrophic forgetting: what a new task costs an old one](notes/supporting/new-inputs/forgetting.md) | Early access. |
| [Stubbornness and steadfastness: two orders, one ellipse](notes/supporting/new-inputs/stubborn-and-steadfast.md) | Early access. |
| [Lottery tickets: what pruning costs](notes/supporting/new-inputs/lottery-ticket.md) | Early access. |
| [46. The dimpled manifold](46-the-dimpled-manifold.md) | Adversarial examples as a step off the data. |
| [The dimpled manifold, in the squiggly line picture](notes/supporting/new-inputs/dimpled-manifold.md) | Early access. |

### Closing

| Chapter | What you learn |
|---|---|
| [47. What is not here](47-what-is-not-here.md) | Where the proofs stop, and how to keep reading. |
| [Supporting proofs](notes/supporting-proofs.md) | Early access. |
| [Wishlist and open problems](notes/wishlist.md) | Early access. |
| [Literature Survey: Squiggly Line Conjecture](notes/literature-survey.md) | Early access. |

### Part VIII. Connections

The same tools beside other subjects. Chapters 48 and 49 connect to two
famous open problems; neither is a step towards solving its problem, and
each says so.

| Chapter | What you learn |
|---|---|
| [48. The waves of the primes](48-the-waves-of-the-primes.md) | The Riemann zeta function as a sum of waves, and what two primes can cover. |
| [The squiggly line and the Riemann zeta function](notes/connections/riemann-hypothesis.md) | Early access. |
| [49. Parity is a zigzag](49-parity-is-a-zigzag.md) | Why counting squiggles proves some lower bounds, and why it is not expected to settle P versus NP. |
| [The squiggly line and P versus NP](notes/connections/p-versus-np.md) | Early access. |
| [Amplification and distillation](notes/connections/amplification.md) | Early access. |
| [Looped transformers, as the wind tunnel in a loop](notes/connections/looped-transformers.md) | Early access. |
| [Test-time compute: three ways to spend more on one question](notes/connections/test-time-compute.md) | Early access. |
| [50. The egg carton](50-the-egg-carton.md) | The squiggly line theorem for a surface with two inputs: steeper and no better in full, closer for one term and under a squeeze. |
| [The egg carton: the squiggly line theorem for a surface](notes/connections/egg-carton.md) | Early access. |
| [The egg carton with no dominant term: closer, in distribution](notes/connections/hyper-egg-carton-reach.md) | Early access. |
| [51. Sums of waves and fractal curves](51-the-wave-series.md) | The slope of a sum of waves, and when a series of waves keeps a finite slope: the geometric case, proved and measured. |
| [How steep is a sum of waves? Fourier series and fractals, step 1 and 2](notes/connections/fourier-series.md) | Early access. |
| [Is a Fourier series a fractal?](notes/connections/fourier-fractal.md) | Early access. |
| [52. Heat: smoothing as a way to be less steep](52-heat.md) | Averaging a curve against a bell makes it less steep: the slope bound M over root pi t, how far heat moves a curve, the sandwich, and input noise as heat. |
| [Heat and the squiggly line](notes/connections/heat-equation.md) | Early access. |
| [53. Gated layers: SwiGLU, products and squiggles](53-gated-layers.md) | A gated unit multiplies, the swish is steep only on a box, a ReLU layer needs more units as the error falls, and squiggles per parameter: what is proved and what the notebook measured. |
| [SwiGLU: a gate that multiplies, and a smooth ReLU as the gate](notes/connections/swiglu.md) | Early access. |
| [SwiGLU against ReLU: what a product costs, and where the trade turns](notes/connections/swiglu-trade.md) | Early access. |
| [54. Positions that carry over](54-positions-that-carry-over.md) | Long context, part 1: relative scores that depend only on the gap, a distance penalty whose far tokens get a geometric share, and stretched positions. |
| [Long context: stretched positions, slow clocks, and attention as random waves](notes/connections/long-context-positions.md) | Early access. |
| [55. Attending to less](55-attending-to-less.md) | Long context, part 2: windows, doubling gaps and a global token (what can reach what), keeping only the top scores, and attention weights as an average of random waves. |
| [Long context: five more bounds](notes/connections/long-context-bounds.md) | Early access. |
| [56. Keeping what was computed](56-keeping-what-was-computed.md) | Long context, part 3: a causal mask makes the key-value cache exact, and tokens with the same value can be merged. |
| [Long context: the dropped share and the key-value cache](notes/connections/long-context.md) | Early access. |
| [57. Putting less in](57-putting-less-in.md) | Long context, part 4: reading only the retrieved passages costs at most the dropped share times the range, and a fixed-size summary cannot keep every context. |
| [Long context: putting less in, and carrying a state](notes/connections/long-context-state.md) | Early access. |
| [58. A state instead of a context](58-a-state-instead-of-a-context.md) | Long context, part 5: remembering across n steps needs gates within about 1/n of one, and the reach of a cache carried between segments. |
| [59. The prompt](59-the-prompt.md) | Long context, part 6: a token repeated k times is one token with log k added to its score; what is and is not shown about the prompt. |
| [Long context: the recalled names checked against their sources](notes/connections/long-context-sources.md) | Early access. |
| [60. The egg carton transformer](60-the-egg-carton-transformer.md) | The score of an attention head as a surface over the query and key positions: an egg carton, and with rotary positions one squiggly line in the gap; what failed on whole-number positions. |
| [The egg carton transformer](notes/connections/egg-carton-transformer.md) | Early access. |
| [The position-score transformer](notes/connections/position-score-transformer.md) | Early access. |
| [A continuous Q, K and V: thinning the keys](notes/connections/thinned-keys.md) | Early access. |
| [An audit of the connections](notes/connections/README.md) | Early access. |
| [61. Double descent](61-double-descent.md) | The peak where a model can just fit its data: why it is there, what label noise adds to it, which side of it is better, with one input and with two, and what it says about wrong labels. |
| [Double descent, as the travel peak](notes/networks/double-descent.md) | Early access. |
| [Noise on the double descent curve: three readings](notes/networks/noise-on-double-descent.md) | Early access. |
| [The two sides of the double descent peak](notes/networks/double-descent-sides.md) | Early access. |
| [Double descent for the egg carton](notes/connections/double-descent-egg-carton.md) | Early access. |
| [Denoising a dataset with double descent](notes/networks/denoising-with-double-descent.md) | Early access. |

### Back matter

- [Rules of thumb](rules-of-thumb/README.md): a checklist for a training run, with what
  practitioners say, what the model of this book says, and the page to read;
  [its formulas](rules-of-thumb/formulas.md);
  [a page with sliders for the formulas](rules-of-thumb/widget/index.html); and
  [the index from each page to its rules](rules-of-thumb/inverted-index.md)
- [Glossary](glossary.md): every name the book uses, with the chapter
  that introduces it.
- [References](references.md): the papers cited, from the one
  bibliography file that the book and the paper share.
- [How to cite this book](how-to-cite.md)
- [License](license.md): the book is CC0 1.0, in the public domain; the
  code of the repository stays MIT.

### Early access pages

Every chapter was first written as a note in plain English, before its Lean
proof (the order of work in `CLAUDE.md`). Since version 0.7.0 the notes are
pages of the book, on the website and in the PDF. Each sits at its place in
the reading order, and the tables above list it under the chapter it
follows, marked "Early access". These pages are longer than the chapters,
with every prediction and stop rule of the experiments. They are not yet
edited to the standard of the chapters, and they will be rewritten as full
pages.

- [All the early access pages](notes/README.md): the list, in reading order.
- [Supporting proofs](notes/supporting-proofs.md): every result beyond the
  theorem, topic by topic and paper by paper.
- [Theorem index](notes/theorem-index.md): every Lean name, generated by
  `scripts/find_theorem.py` (on the website and on GitHub, not in the PDF).
- [Wish list](notes/wishlist.md): what is not proved yet.

## Building the PDF yourself

The PDF is made by [`pdf/build.sh`](pdf/build.sh) with pandoc and
XeLaTeX. Which notes go in, and in what order, is decided by
[`tools/list_notes.py`](tools/list_notes.py). The workflow in
[`.github/workflows/book.yml`](../.github/workflows/book.yml) runs it on
every change to the book and attaches the result to a release whenever a
tag starting with `v` is pushed.

```bash
bash book/pdf/build.sh
```

## Building the web version

The web version is made by [`html/build.sh`](html/build.sh) with pandoc and
the filter [`html/site.lua`](html/site.lua). It writes a static site to
`book/build/site/`. The `pages` job in
[`.github/workflows/book.yml`](../.github/workflows/book.yml) builds it and
publishes it on GitHub Pages whenever a tag starting with `v` is pushed.

```bash
bash book/html/build.sh
```
