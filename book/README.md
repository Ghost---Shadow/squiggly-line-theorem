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
| [3. Slope](03-slope.md) | The slope sandwich: a curve buys nearness with slope and nothing else. |
| [4. Nearness](04-nearness.md) | What "squiggly" means as a number, and the small shift that fits anything. |
| [5. What the loss cannot see](05-the-blind-loss.md) | The loss at the start reads one input at a time, so it is blind to squiggle. |
| [6. The theorem for sines](06-the-sine.md) | The three results put together on one family of curves. |
| [7. The theorem for any function](07-any-function.md) | Nothing was special about the sine: squeeze any function. |

### Part II. Networks

| Chapter | What you learn |
|---|---|
| [8. Folds](08-folds.md) | How depth buys squiggle, and why width cannot keep up. |
| [9. Travel](09-travel.md) | A bigger model does not start lower. It starts nearer to a fit. |
| [10. The kernel](10-the-kernel.md) | Training sees only the kernel; one factor per step; double descent. |
| [11. The lift](11-the-lift.md) | Squiggly below, flat above: Fourier features, bumps and positions. |
| [12. Layers as polarizers](12-polarizers.md) | Why many small turns lose almost nothing, and one big turn loses all. |

### Part III. The same tools elsewhere: a map

Four short chapters. Each is the map of one of the parts that follow.

| Chapter | What you learn |
|---|---|
| [13. One factor, again and again](13-one-factor.md) | Spectral bias, the largest learning rate, weight decay, Adam. |
| [14. Three ways to combine slope](14-combining-slope.md) | Stacking multiplies it, averaging never raises it, a skip adds one. |
| [15. Averages](15-averages.md) | Attention, in-context learning, diffusion, and why counting is hard. |
| [16. New inputs](16-new-inputs.md) | Benign overfitting, pruning, forgetting, adversarial examples. |

### Part IV. Training, proof by proof

How the tools connect to what is known about training. One topic per
chapter, in the order to read them.

| Chapter | What you learn |
|---|---|
| [17. The shortest trip](17-the-shortest-trip.md) | Gradient descent reaches the nearest fit: its implicit bias. |
| [18. Strong directions first](18-strong-directions-first.md) | Spectral bias, and why stopping early keeps out noise. |
| [19. The largest step](19-the-largest-step.md) | The edge of stability, schedules, momentum. |
| [20. Weight decay and early stopping](20-weight-decay-and-early-stopping.md) | Two habits that put the same floor under every direction. |
| [21. Dropout, noise and other regularisers](21-dropout-and-noise.md) | Dropout, lasso, input noise, mixup, distillation. |
| [22. Batches, small steps and budgets](22-batches-steps-and-budgets.md) | The linear scaling rule, warm-up, and how to split a compute budget. |
| [23. Adam, AdamW and clipping](23-adam-and-clipping.md) | What changes when the step ignores the size of the gradient. |
| [24. Symmetry: flat minima and normalisation](24-symmetry.md) | Why sharpness is slippery, and what normalisation does to the weights. |
| [25. Classification](25-classification.md) | Softmax and cross-entropy run on the same machine as squared error. |
| [26. The perceptron, XOR and no free lunch](26-the-perceptron.md) | The oldest results of the field, in the terms of this book. |
| [27. Two players: the GAN game](27-two-players.md) | Why training two networks against each other is unstable. |

### Part V. Architecture, proof by proof

| Chapter | What you learn |
|---|---|
| [28. The slope of a network](28-the-slope-of-a-network.md) | Layers multiply slope; adversarial examples; temperature. |
| [29. The distance field](29-the-distance-field.md) | Signed distance functions and the eikonal equation. |
| [30. Signals through depth](30-signals-through-depth.md) | Vanishing and exploding gradients, and He initialisation. |
| [31. Skips and normalisation](31-skips-and-normalisation.md) | Residual layers, the LSTM cell, and why they hold the factor at one. |
| [32. Depth against width](32-depth-against-width.md) | Depth separation and universal approximation. |
| [33. Convolution](33-convolution.md) | Local layers, stride and what a window cannot see. |
| [34. Capacity and compression](34-capacity-and-compression.md) | How much a model can store, bottlenecks and code length. |
| [35. The landscape](35-the-landscape.md) | Mode connectivity and neural collapse. |

### Part VI. Averages, proof by proof

| Chapter | What you learn |
|---|---|
| [36. Attention](36-attention.md) | Attention as an average, how it merges tokens, in-context learning. |
| [37. Ensembles and the ideal denoiser](37-ensembles-and-the-denoiser.md) | Why ensembles help, and what a diffusion model is aiming at. |
| [38. Mixing](38-mixing.md) | Graph networks, noise schedules, augmentation and guidance. |
| [39. Hard choices and temperature](39-hard-choices-and-temperature.md) | The straight-through trick, cold softmax, Hopfield recall, codebooks. |
| [40. Neighbours](40-neighbours.md) | Nearest neighbours, k-means and contrastive learning. |
| [41. Counting](41-counting.md) | Why a count is the worst thing to ask of an average. |

### Part VII. New inputs, proof by proof

| Chapter | What you learn |
|---|---|
| [42. Same kernel, same predictions](42-same-kernel.md) | When two different models are one learner. |
| [43. Bias and variance](43-bias-and-variance.md) | The oldest trade-off, and where regularisation sits on it. |
| [44. Benign overfitting](44-benign-overfitting.md) | How fitting noise exactly can be harmless. |
| [45. Pruning and forgetting](45-pruning-and-forgetting.md) | Lottery tickets and catastrophic forgetting. |
| [46. The dimpled manifold](46-the-dimpled-manifold.md) | Adversarial examples as a step off the data. |

### Closing

| Chapter | What you learn |
|---|---|
| [47. What is not here](47-what-is-not-here.md) | Where the proofs stop, and how to keep reading. |

### Part VIII. Two famous open problems

Two connections to problems outside deep learning. Neither chapter is a
step towards solving its problem, and each says so.

| Chapter | What you learn |
|---|---|
| [48. The waves of the primes](48-the-waves-of-the-primes.md) | The Riemann zeta function as a sum of waves, and what two primes can cover. |
| [49. Parity is a zigzag](49-parity-is-a-zigzag.md) | Why counting squiggles proves some lower bounds, and why it is not expected to settle P versus NP. |
| [50. The egg carton](50-the-egg-carton.md) | The squiggly line theorem for a surface with two inputs: steeper and no better in full, closer for one term and under a squeeze. |
| [51. Sums of waves and fractal curves](51-the-wave-series.md) | The slope of a sum of waves, and when a series of waves keeps a finite slope: the geometric case, proved and measured. |
| [52. Heat: smoothing as a way to be less steep](52-heat.md) | Averaging a curve against a bell makes it less steep: the slope bound M over root pi t, how far heat moves a curve, the sandwich, and input noise as heat. |
| [53. Gated layers: SwiGLU, products and squiggles](53-gated-layers.md) | A gated unit multiplies, the swish is steep only on a box, a ReLU layer needs more units as the error falls, and squiggles per parameter: what is proved and what the notebook measured. |
| [54. Positions that carry over](54-positions-that-carry-over.md) | Long context, part 1: relative scores that depend only on the gap, a distance penalty whose far tokens get a geometric share, and stretched positions. |
| [55. Attending to less](55-attending-to-less.md) | Long context, part 2: windows, doubling gaps and a global token (what can reach what), keeping only the top scores, and attention weights as an average of random waves. |
| [56. Keeping what was computed](56-keeping-what-was-computed.md) | Long context, part 3: a causal mask makes the key-value cache exact, and tokens with the same value can be merged. |
| [57. Putting less in](57-putting-less-in.md) | Long context, part 4: reading only the retrieved passages costs at most the dropped share times the range, and a fixed-size summary cannot keep every context. |
| [58. A state instead of a context](58-a-state-instead-of-a-context.md) | Long context, part 5: remembering across n steps needs gates within about 1/n of one, and the reach of a cache carried between segments. |
| [59. The prompt](59-the-prompt.md) | Long context, part 6: a token repeated k times is one token with log k added to its score; what is and is not shown about the prompt. |
| [60. The egg carton transformer](60-the-egg-carton-transformer.md) | The score of an attention head as a surface over the query and key positions: an egg carton, and with rotary positions one squiggly line in the gap; what failed on whole-number positions. |

### Back matter

- [Glossary](glossary.md): every name the book uses, with the chapter
  that introduces it.
- [References](references.md): the papers cited, from the one
  bibliography file that the book and the paper share.
- [How to cite this book](how-to-cite.md)
- [License](license.md): the book is CC0 1.0, in the public domain; the
  code of the repository stays MIT.

### Notes behind the chapters

Every chapter was first written as a note in plain English, before its Lean
proof (the order of work in `CLAUDE.md`). The notes are in [`notes/`](notes/):
longer than the chapters, with every prediction and stop rule of the
experiments. The website links to them on GitHub.

- [Supporting proofs](notes/supporting-proofs.md): every result beyond the
  theorem, topic by topic and paper by paper.
- [Theorem index](notes/theorem-index.md): every Lean name, generated by
  `scripts/find_theorem.py`.
- [The theorem](notes/theorem/general-theorem.md), [networks](notes/networks/),
  [training, network shape and new inputs](notes/supporting/) and
  [connections](notes/connections/).
- [Wish list](notes/wishlist.md): what is not proved yet.

## Building the PDF yourself

The PDF is made by [`pdf/build.sh`](pdf/build.sh) with pandoc and
XeLaTeX. The workflow in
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
