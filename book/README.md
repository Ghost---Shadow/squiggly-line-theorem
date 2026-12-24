# The Squiggly Line Theorem: A Guided Tour of the Proofs

*By Claude and Souradeep Nanda.*

A book for people who want to understand the proofs in this repository
and do not know where to start. It goes through them in the order of the
ideas, from one picture to the theorem, and then on to what the same
tools say about neural networks.

You need to be able to read Python and to remember school mathematics.
You do not need to know Lean.

- **Read it here:** start with the [preface](front-and-back-matter/preface/README.md).
- **Read it on the web:** [https://ghost---shadow.github.io/squiggly-line-theorem/](https://ghost---shadow.github.io/squiggly-line-theorem/)
- **Read it as a PDF:** a PDF is built for every tagged version and
  attached to the
  [release](https://github.com/Ghost---Shadow/squiggly-line-theorem/releases/latest).
- **Cite it:** see [how to cite this book](front-and-back-matter/how-to-cite/README.md).
- **Reuse it:** the book is in the public domain, [CC0 1.0](front-and-back-matter/license/README.md).

## Contents

[Preface](front-and-back-matter/preface/README.md): who the book is for, and three ways through it.

[Preliminaries: the words, with pictures](front-and-back-matter/preliminaries/README.md): nearest distance, reach, slope,
residual, travel, strength and the kernel, one diagram each. Read it first, or come back
to it when a word is new.

### Part I. The squiggly line theorem

Only the meat: the theorem first, then the picture, the three claims and the proofs behind it. Each page after the first is a detail of the first, and optional. The Lean primer and the longer notes are in the later parts, so that this part can be read in an afternoon.

| Chapter | What you learn |
|---|---|
| [The theorem for sines](the-squiggly-line-theorem/the-sine/README.md) | The main result, stated and drawn for one family of curves. The chapters after it hold the proofs, and you can skip them. |
| [A model that learns](the-squiggly-line-theorem/a-model-that-learns/README.md) | Early access. The theorem for a sum of sines that trains: all four claims checked as the number of terms grows, and how fast it learns. |
| [Two distances](the-squiggly-line-theorem/two-distances/README.md) | The picture, the conjecture as three claims, and the two meanings of "close". |
| [Slope](the-squiggly-line-theorem/slope/README.md) | The slope sandwich: how steep a curve has to be to pass nearer than its vertical error. |
| [Nearness](the-squiggly-line-theorem/nearness/README.md) | What "squiggly" means as a number, and the small shift that fits anything. |
| [What the loss cannot see](the-squiggly-line-theorem/the-blind-loss/README.md) | The loss at the start reads one input at a time, so it is blind to squiggle. |
| [The theorem for any function](the-squiggly-line-theorem/any-function/README.md) | Nothing was special about the sine: squeeze any function. |

### Part II. Connection to egg cartons

The squiggly line theorem for a surface with two inputs, and where it shows up: an attention head, and double descent with two inputs.

| Chapter | What you learn |
|---|---|
| [The egg carton](connection-to-egg-cartons/the-egg-carton/README.md) | Early access. The squiggly line theorem for a surface with two inputs: steeper and no better in full, closer for one term and under a squeeze. |
| [The egg carton with no dominant term: closer, in distribution](connection-to-egg-cartons/hyper-egg-carton-reach/README.md) | Early access. |
| [The egg carton transformer](connection-to-egg-cartons/the-egg-carton-transformer/README.md) | The score of an attention head as a surface over the query and key positions: an egg carton, and with rotary positions one squiggly line in the gap; what failed on whole-number positions. |
| [Double descent for the egg carton](connection-to-egg-cartons/double-descent-egg-carton/README.md) | Early access. |

### Part III. Connection to the wind tunnel

The picture of a ReLU network as a wind tunnel: birds, fans and coops, folds that buy squiggle, the bridge to the Fourier model, and the tunnel run in a loop.

| Chapter | What you learn |
|---|---|
| [Folds](connection-to-the-wind-tunnel/folds/README.md) | How depth buys squiggle, and why width cannot keep up. |
| [The wind tunnel, in plain words](connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md) | Early access. |
| [The bridge between the Fourier model and the ReLU wind tunnel](connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md) | Early access. |
| [Tent waves and hinges: the two wave families with ReLUs](connection-to-the-wind-tunnel/relu-tent-families/README.md) | Early access. |
| [How many different features a ReLU layer has at the training points](connection-to-the-wind-tunnel/relu-rank/README.md) | Early access. |

### Part IV. Connection to double descent

Each part below is one subject. Pages may appear in more than one part; they point to the same page. The peak where a model can just fit its data: why it is there, what label noise adds, which side is better, and what it says about wrong labels.

| Chapter | What you learn |
|---|---|
| [Double descent](connection-to-double-descent/double-descent/README.md) | The peak where a model can just fit its data: why it is there, what label noise adds to it, which side of it is better, with one input and with two, and what it says about wrong labels. |
| [Double descent, as the travel peak](connection-to-double-descent/double-descent-as-the-travel-peak/README.md) | Early access. |
| [Noise on the double descent curve: three readings](connection-to-double-descent/noise-on-double-descent/README.md) | Early access. |
| [The two sides of the double descent peak](connection-to-double-descent/double-descent-sides/README.md) | Early access. |
| [Denoising a dataset with double descent](connection-to-double-descent/denoising-with-double-descent/README.md) | Early access. |
| [Two labels, one input](connection-to-double-descent/contradicting-labels/README.md) | Early access. Contradicting labels: what a model fits, the floor of the loss, the slope when the two copies are moved apart, where the peak of double descent goes, and what to do about them. |
| [Amplification and distillation](connection-to-double-descent/amplification/README.md) | Early access. |

### Part V. Fundamentals: The perceptron, XOR and no free lunch

| Chapter | What you learn |
|---|---|
| [The perceptron, XOR and no free lunch](fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md) | The oldest results of the field, in the terms of this book. |
| [The perceptron, XOR and no free lunch: nearness to a boundary](fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md) | Early access. |

### Part VI. Fundamentals: Classification

| Chapter | What you learn |
|---|---|
| [Classification](fundamentals-classification/classification/README.md) | Softmax and cross-entropy run on the same machine as squared error. |
| [Cross-entropy: classification in the same picture](fundamentals-classification/cross-entropy/README.md) | Early access. |

### Part VII. Fundamentals: Depth against width

| Chapter | What you learn |
|---|---|
| [Depth against width](fundamentals-depth-against-width/depth-against-width/README.md) | Depth separation and universal approximation. |

### Part VIII. Fundamentals: Signals through depth

| Chapter | What you learn |
|---|---|
| [Signals through depth](fundamentals-signals-through-depth/signals-through-depth/README.md) | Vanishing and exploding gradients, and He initialisation. |

### Part IX. Fundamentals: The shortest trip

| Chapter | What you learn |
|---|---|
| [The shortest trip](fundamentals-the-shortest-trip/the-shortest-trip/README.md) | Gradient descent reaches the nearest fit: its implicit bias. |
| [The trained path as a path of least action](fundamentals-the-shortest-trip/least-action/README.md) | Early access. |

### Part X. Fundamentals: Strong directions first

| Chapter | What you learn |
|---|---|
| [Strong directions first](fundamentals-strong-directions-first/strong-directions-first/README.md) | Spectral bias, and why stopping early keeps out noise. |
| [Spectral bias: strong directions first](fundamentals-strong-directions-first/spectral-bias/README.md) | Early access. Each direction of the labels is learned on its own clock: when to stop early, why a weak direction is learned late, how the test error can go down, up and down again, and what a schedule, the condition number and momentum do to the same factor. |

### Part XI. Fundamentals: Bias and variance

| Chapter | What you learn |
|---|---|
| [Bias and variance](fundamentals-bias-and-variance/bias-and-variance/README.md) | The oldest trade-off, and where regularisation sits on it. |
| [Bias and variance, and what the dial is](fundamentals-bias-and-variance/bias-variance/README.md) | Early access. |

### Part XII. Fundamentals: Weight decay and early stopping

| Chapter | What you learn |
|---|---|
| [Weight decay and early stopping](fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) | Two habits that put the same floor under every direction. |
| [When to stop training: what can be said formally](fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md) | Early access. |

### Part XIII. Fundamentals: Dropout, noise and other regularisers

| Chapter | What you learn |
|---|---|
| [Dropout, noise and other regularisers](fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md) | Dropout, lasso, input noise, mixup, distillation. |
| [Dropout is weight decay](fundamentals-dropout-noise-and-other-regularisers/dropout/README.md) | Early access. |

### Part XIV. Fundamentals: Batches, small steps and budgets

| Chapter | What you learn |
|---|---|
| [Batches, small steps and budgets](fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md) | The linear scaling rule, warm-up, and how to split a compute budget. |
| [Batch size and learning rate](fundamentals-batches-small-steps-and-budgets/batch-size/README.md) | Early access. |
| [Many small steps](fundamentals-batches-small-steps-and-budgets/small-steps/README.md) | Early access. |
| [Chinchilla: how to split a compute budget](fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) | Early access. |

### Part XV. Fundamentals: Adam, AdamW and clipping

| Chapter | What you learn |
|---|---|
| [Adam, AdamW and clipping](fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md) | What changes when the step ignores the size of the gradient. |
| [Rules for the step: Adam, clipping, low-rank training and rounding](fundamentals-adam-adamw-and-clipping/step-rules/README.md) | Early access. |

### Part XVI. Fundamentals: Skips and normalisation

| Chapter | What you learn |
|---|---|
| [Skips and normalisation](fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) | Residual layers, the LSTM cell, and why they hold the factor at one. |
| [Skip connections and normalisation, as polarizers](fundamentals-skips-and-normalisation/skip-and-norm/README.md) | Early access. |

### Part XVII. Fundamentals: Convolution

| Chapter | What you learn |
|---|---|
| [Convolution](fundamentals-convolution/convolution/README.md) | Local layers, stride and what a window cannot see. |
| [Convolution, stride and upsampling](fundamentals-convolution/convolution-stride-and-upsampling/README.md) | Early access. |

### Part XVIII. Fundamentals: Attention

| Chapter | What you learn |
|---|---|
| [Attention](fundamentals-attention/attention/README.md) | Attention as an average, how it merges tokens, in-context learning. |
| [Attention: a weighted average, and one step of training](fundamentals-attention/attention-one-step-of-training/README.md) | Early access. |

### Part XIX. Connection to transformers

Attention as an average, loops, test-time compute and long context.

| Chapter | What you learn |
|---|---|
| [Positions that carry over](connection-to-transformers/positions-that-carry-over/README.md) | Long context, part 1: relative scores that depend only on the gap, a distance penalty whose far tokens get a geometric share, and stretched positions. |
| [Long context: stretched positions, slow clocks, and attention as random waves](connection-to-transformers/long-context-positions/README.md) | Early access. |
| [Attending to less](connection-to-transformers/attending-to-less/README.md) | Long context, part 2: windows, doubling gaps and a global token (what can reach what), keeping only the top scores, and attention weights as an average of random waves. |
| [Long context: five more bounds](connection-to-transformers/long-context-bounds/README.md) | Early access. |
| [Keeping what was computed](connection-to-transformers/keeping-what-was-computed/README.md) | Long context, part 3: a causal mask makes the key-value cache exact, and tokens with the same value can be merged. |
| [Long context: the dropped share and the key-value cache](connection-to-transformers/long-context/README.md) | Early access. |
| [Putting less in](connection-to-transformers/putting-less-in/README.md) | Long context, part 4: reading only the retrieved passages costs at most the dropped share times the range, and a fixed-size summary cannot keep every context. |
| [Long context: putting less in, and carrying a state](connection-to-transformers/long-context-state/README.md) | Early access. |
| [A state instead of a context](connection-to-transformers/a-state-instead-of-a-context/README.md) | Long context, part 5: remembering across n steps needs gates within about 1/n of one, and the reach of a cache carried between segments. |
| [The prompt](connection-to-transformers/the-prompt/README.md) | Long context, part 6: a token repeated k times is one token with log k added to its score; what is and is not shown about the prompt. |
| [Long context: the recollected names checked against their sources](connection-to-transformers/long-context-sources/README.md) | Early access. |
| [The position-score transformer](connection-to-transformers/position-score-transformer/README.md) | Early access. |
| [A continuous Q, K and V: thinning the keys](connection-to-transformers/thinned-keys/README.md) | Early access. |
| [Looped transformers, as the wind tunnel in a loop](connection-to-transformers/looped-transformers/README.md) | Early access. |
| [Test-time compute: three ways to spend more on one question](connection-to-transformers/test-time-compute/README.md) | Early access. |

### Part XX. Connection to how training works

The shortest trip, spectral bias, the largest step, when to stop, the batch and the budget.

| Chapter | What you learn |
|---|---|
| [The largest step](connection-to-how-training-works/the-largest-step/README.md) | The edge of stability, schedules, momentum. |
| [The edge of stability](connection-to-how-training-works/edge-of-stability/README.md) | Early access. Why training past the largest stable step comes back: in a product of two weights a swinging miss moves the weights to a flatter fit; the catapult up to twice the edge; a small network that climbs to `2 / learning rate` and stays there. |

### Part XXI. Connection to generalisation and robustness

Bias and variance, benign overfitting, pruning and forgetting, steadfast points, adversarial examples.

| Chapter | What you learn |
|---|---|
| [Benign overfitting](connection-to-generalisation-and-robustness/benign-overfitting/README.md) | How fitting noise exactly can be harmless. |
| [Benign overfitting: fitting the noise without paying for it](connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | Early access. Junk features cap the damage of fitted noise, they do not have to be even, noise is spread evenly over directions, and the damage falls as the number of training points over the number of junk features. |
| [Pruning and forgetting](connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | Lottery tickets and catastrophic forgetting. |
| [Stubbornness and steadfastness: two orders, one ellipse](connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md) | Early access. |
| [Lottery tickets: what pruning costs](connection-to-generalisation-and-robustness/lottery-ticket/README.md) | Early access. What deleting a weight costs, when a ticket is free, why the smallest weights are the right ones to cut only when the strengths are equal, what retraining wins back, and what changes with two layers. |
| [The dimpled manifold](connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | Adversarial examples as a step off the data. |
| [The dimpled manifold: what training does to the slope off the data](connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md) | Early access. Plain training cannot move the slope across the data, weight decay shrinks it, noise and an adversary charge it, two layers make it grow, and a sphere works like a flat sheet. |

### Part XXII. Connection to ensembles and diffusion

Averages of models, the ideal denoiser, mixing and guidance, and a student that learns from a teacher.

| Chapter | What you learn |
|---|---|
| [Ensembles and the ideal denoiser](connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) | Why ensembles help, and what a diffusion model is aiming at. |
| [Averages: ensembles, weight averaging and the ideal denoiser](connection-to-ensembles-and-diffusion/averaging/README.md) | Early access. |
| [Mixing](connection-to-ensembles-and-diffusion/mixing/README.md) | Graph networks, noise schedules, augmentation and guidance. |
| [Mixing: graph networks, diffusion schedules, augmentation, guidance](connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | Early access. |

### Part XXIII. Connection to famous problems

Neither chapter is a step towards solving its problem, and each says so.

| Chapter | What you learn |
|---|---|
| [The waves of the primes](connection-to-famous-problems/the-waves-of-the-primes/README.md) | The Riemann zeta function as a sum of waves, and what two primes can cover. |
| [The squiggly line and the Riemann zeta function](connection-to-famous-problems/riemann-hypothesis/README.md) | Early access. |
| [Waves fitted to the primes](connection-to-famous-problems/waves-fitted-to-the-primes/README.md) | Early access. A placeholder: the model and the questions that are open about it. |
| [Parity is a zigzag](connection-to-famous-problems/parity-is-a-zigzag/README.md) | Why counting squiggles proves some lower bounds, and why it is not expected to settle P versus NP. |

### Part XXIV. Connection to the shape of a network

More pages will be added to this part as the subject grows. Lifts, slope through layers, depth against width, convolution, capacity and the landscape.

| Chapter | What you learn |
|---|---|
| [The lift](connection-to-the-shape-of-a-network/the-lift/README.md) | Squiggly below, flat above: Fourier features, bumps and positions. |
| [Squiggly below, flat above: the kernel trick](connection-to-the-shape-of-a-network/kernel-trick/README.md) | Early access. |
| [The Fourier lift: Fourier features, position signals and convolution](connection-to-the-shape-of-a-network/fourier-lift/README.md) | Early access. |
| [Radial basis functions: the width of a bump is its slope](connection-to-the-shape-of-a-network/radial-basis/README.md) | Early access. |
| [Position embeddings](connection-to-the-shape-of-a-network/position-embeddings/README.md) | Early access. |
| [The slope of a network](connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) | Layers multiply slope; adversarial examples; temperature. |
| [How steep a network can be, and what that slope costs](connection-to-the-shape-of-a-network/network-slope/README.md) | Early access. |
| [The distance field](connection-to-the-shape-of-a-network/the-distance-field/README.md) | Signed distance functions and the eikonal equation. |
| [Signed distance functions](connection-to-the-shape-of-a-network/signed-distance/README.md) | Early access. |
| [Capacity and compression](connection-to-the-shape-of-a-network/capacity-and-compression/README.md) | How much a model can store, bottlenecks and code length. |
| [Storage capacity: what a network can memorise](connection-to-the-shape-of-a-network/capacity/README.md) | Early access. |
| [The information bottleneck, by counting](connection-to-the-shape-of-a-network/information-bottleneck/README.md) | Early access. |
| [Compression: folds, code length and travel](connection-to-the-shape-of-a-network/code-length/README.md) | Early access. |
| [The landscape](connection-to-the-shape-of-a-network/the-landscape/README.md) | Mode connectivity and neural collapse. |
| [Mode connectivity: when two fits are joined by a straight line](connection-to-the-shape-of-a-network/mode-connectivity/README.md) | Early access. The hill between two fits is an inner product of how they differ in each layer; a shuffled copy is the same function, a quarter of the squared distance away; with two hidden units there is a way round. Measured: lining the units up left about a tenth of the hill. |
| [Neural collapse: why the classes end up on a simplex](connection-to-the-shape-of-a-network/neural-collapse/README.md) | Early access. |
| [Real architectures: six questions the proofs answer](connection-to-the-shape-of-a-network/real-architectures/README.md) | Early access. |
| [A network with a slope budget](connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md) | Early access. |
| [Scaling laws: which exponents are known before a run](connection-to-the-shape-of-a-network/scaling-laws/README.md) | Early access. |
| [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md) | Early access. |

### Part XXV. Connection to regularisation, losses and games

More pages will be added to this part as the subject grows.

| Chapter | What you learn |
|---|---|
| [Symmetry: flat minima and normalisation](connection-to-regularisation-losses-and-games/symmetry/README.md) | Why sharpness is slippery, and what normalisation does to the weights. |
| [Flat minima: flatter is farther](connection-to-regularisation-losses-and-games/flat-minima/README.md) | Early access. Rescaling makes a valley flatter and the fit farther; scaling one layer against the next can make a fit as sharp as you like and no flatter than a floor; what a flat place buys, and a flatness that rescaling cannot fake. |
| [Symmetries: changes to the weights that leave the line alone](connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | Early access. |
| [Two players: the GAN game](connection-to-regularisation-losses-and-games/two-players/README.md) | Why training two networks against each other is unstable. |
| [The GAN game: the best critic, and why the players spiral](connection-to-regularisation-losses-and-games/gan-game/README.md) | Early access. |

### Part XXVI. Connection to similarity and counting

More pages will be added to this part as the subject grows.

| Chapter | What you learn |
|---|---|
| [Hard choices and temperature](connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) | The straight-through trick, cold softmax, Hopfield recall, codebooks. |
| [Neighbours](connection-to-similarity-and-counting/neighbours/README.md) | Nearest neighbours, k-means and contrastive learning. |
| [Nearness in use: neighbours, k-means, contrastive learning](connection-to-similarity-and-counting/nearness-in-use/README.md) | Early access. |
| [Counting](connection-to-similarity-and-counting/counting/README.md) | Why a count is the worst thing to ask of an average. |
| [Counting: why a model can draw six fingers](connection-to-similarity-and-counting/counting-six-fingers/README.md) | Early access. |
| [Same kernel, same predictions](connection-to-similarity-and-counting/same-kernel/README.md) | When two different models are one learner. |
| [Same kernel, same predictions](connection-to-similarity-and-counting/same-kernel-early-access/README.md) | Early access. |

### Part XXVII. Connection to surfaces and waves

More pages will be added to this part as the subject grows. The Fourier series; the egg carton has a part of its own.

| Chapter | What you learn |
|---|---|
| [Sums of waves and fractal curves](connection-to-surfaces-and-waves/the-wave-series/README.md) | The slope of a sum of waves, and when a series of waves keeps a finite slope: the geometric case, proved and measured. |
| [Is a Fourier series a fractal?](connection-to-surfaces-and-waves/fourier-fractal/README.md) | Early access. |
| [A stack of sine layers](connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md) | Early access. A placeholder: the model and the questions that are open about it. |
| [A trained wave series](connection-to-surfaces-and-waves/a-trained-wave-series/README.md) | Early access. A placeholder: the model and the questions that are open about it. |

### Part XXVIII. Connection to heat and smoothing

More pages will be added to this part as the subject grows.

| Chapter | What you learn |
|---|---|
| [Smoothing: what blurring a curve buys and what it costs](connection-to-heat-and-smoothing/heat/README.md) | Averaging a curve over nearby inputs makes it less steep and moves it: the slope it buys, the exact cost, the worst error when the input is wrong and the best amount of smoothing for it, input noise as smoothing plus a charge, and what to do with it. |
| [Heat and the squiggly line](connection-to-heat-and-smoothing/heat-equation/README.md) | Early access. |
| [A denoiser that runs heat backwards](connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md) | Early access. Why heat cannot be undone, and what a denoiser does instead: its slope is the spread of the training points over the noise squared, it copies its data at low noise, and a network with a slope limit cannot follow it there. Then a denoiser with one gain in each direction, for which the learning rate, the skip, weight decay, pruning and forgetting are proved. |
| [The false vacuum: a wave in two valleys](connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md) | Early access. The quantum mechanics under the false vacuum picture: a sine in each valley, squigglier in the deeper one, no squiggle under the hump; why the picture is a landscape and not a double descent curve; and the wave problem of gradient descent with noise. |

### Part XXIX. Connection to gated layers

More pages will be added to this part as the subject grows.

| Chapter | What you learn |
|---|---|
| [Gated layers: SwiGLU, products and squiggles](connection-to-gated-layers/gated-layers/README.md) | A gated unit multiplies, the swish is steep only on a box, a ReLU layer needs more units as the error falls, and squiggles per parameter: what is proved and what the notebook measured. |

### Part XXX. Connection to exotic hardware: light and rubber

More pages will be added to this part as the subject grows. Layers read as polarizers of light, a trained plate between two polarizers, and squeezed rubber discs that set the weights by hand.

| Chapter | What you learn |
|---|---|
| [Layers as polarizers](connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) | Why many small turns lose almost nothing, and one big turn loses all. |
| [A trained plate between two polarizers](connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md) | Early access. |
| [Squeezed rubber discs as plates you can set by hand](connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md) | Early access. |
| [A plate of squeezed rubber discs: how one disc works](connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md) | Early access. |
| [Rubber discs packed in a frame: the pressure comes from the walls](connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md) | Early access. |

### Part XXXI. A map

Four short chapters. Each is the map of one group of connections.

| Chapter | What you learn |
|---|---|
| [One factor, again and again](a-map/one-factor/README.md) | Spectral bias, the largest learning rate, weight decay, Adam. |
| [Three ways to combine slope](a-map/combining-slope/README.md) | Stacking multiplies it, averaging never raises it, a skip adds one. |
| [Averages](a-map/averages/README.md) | Attention, in-context learning, diffusion, and why counting is hard. |
| [New inputs](a-map/new-inputs/README.md) | Benign overfitting, pruning, forgetting, adversarial examples. |
| [Insights: what the proofs have in common](a-map/insights/README.md) | Early access. |

### Part XXXII. Why networks obey it

Three chapters that carry the theorem into neural networks: folds buy squiggle, a bigger model starts nearer to a fit, and training sees only the kernel. The connections stand on these. A fourth page builds a model in which every claim of the table of the variants is proved.

| Chapter | What you learn |
|---|---|
| [Travel](why-networks-obey-it/travel/README.md) | A bigger model does not start lower. It starts nearer to a fit. |
| [The kernel](why-networks-obey-it/the-kernel/README.md) | Training sees only the kernel; one factor per step; double descent. |
| [A tent stack on a clock](why-networks-obey-it/a-tent-stack-on-a-clock/README.md) | Early access. A model with every cell of its row proved: a fixed stack of tent layers on whole numbers with one trained layer, and what a green row leaves out. |
| [A deep network in its kernel regime](why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) | Early access. A placeholder: the model and the questions that are open about it. |

### Part XXXIII. Details: the theorem

The longer pages behind Part I. Early access: written first as notes, with every prediction and stop rule, and not yet edited to the standard of the chapters.

| Page | What you learn |
|---|---|
| [Training can use the nearness, once the phase matches](details-the-theorem/phase-matching/README.md) | Early access. |

### Part XXXIV. Details: folds

The pages behind the chapter [Folds](connection-to-the-wind-tunnel/folds/README.md).

| Page | What you learn |
|---|---|
| [Resolution of the Squiggly Line Conjecture](details-folds/RESOLUTION/README.md) | Early access. |
| [Experiment Log — full re-run, 19 September 2026](details-folds/EXPERIMENT_LOG/README.md) | Early access. |

### Part XXXV. Details: travel

The pages behind the chapter on travel.

| Page | What you learn |
|---|---|
| [What adding parameters changes, in plain words](details-travel/fourier-parameters/README.md) | Early access. |
| [A loss that measures travel](details-travel/travel-loss/README.md) | Early access. |

### Part XXXVI. Details: the kernel

The pages behind the chapter on the kernel.

| Page | What you learn |
|---|---|
| [A chain of Markov chains](details-the-kernel/chain-of-markov-chains/README.md) | Early access. |

### Part XXXVII. Reading the proofs

Enough Lean to read every statement in the repository, and which theorems need no axiom.

| Chapter | What you learn |
|---|---|
| [How to read a proof here](reading-the-proofs/reading-a-proof/README.md) | Enough Lean to read every statement in the repository. |
| [Which theorems need no axiom](reading-the-proofs/lean-axioms/README.md) | Early access. |

### Part XXXVIII. What is not here

Where the proofs stop, what else is proved, and what is open.

| Chapter | What you learn |
|---|---|
| [What is not here](what-is-not-here/what-is-not-here/README.md) | Where the proofs stop, and how to keep reading. |
| [Supporting proofs](what-is-not-here/supporting-proofs/README.md) | Early access. |
| [Wishlist and open problems](what-is-not-here/wishlist/README.md) | Early access. |
| [Repository layout](what-is-not-here/repository-layout/README.md) | Early access. |
| [Literature Survey: Squiggly Line Conjecture](what-is-not-here/literature-survey/README.md) | Early access. |
| [An audit of the connections](what-is-not-here/an-audit-of-the-connections/README.md) | Early access. |

### Part XXXIX. Rules of thumb

A checklist for a training run, the formulas behind it, and an index from each page of the book to its rules.

| Page | What you learn |
|---|---|
| [Rules of thumb: a checklist for a training run](rules-of-thumb/the-checklist/README.md) | How to read a rule, the two formulas behind most of them, and the page of the rules for each kind of model. |
| [Rules of thumb for any network](rules-of-thumb/general-rules/README.md) | The general rules: data, size, learning rate, regularisation, stopping, noisy labels, comparing models, fine-tuning, honest experiments. |
| [Rules of thumb for convolutional networks](rules-of-thumb/convolutional-networks/README.md) | Local patterns, strides and what a local layer cannot do. |
| [Rules of thumb for attention and transformers](rules-of-thumb/attention-and-transformers/README.md) | Blocks around attention, positions, long context, the cache and prompts. |
| [Rules of thumb for recurrent and state models](rules-of-thumb/recurrent-and-state-models/README.md) | Forget gates and summaries. |
| [Rules of thumb for generative and shape models](rules-of-thumb/generative-and-shape-models/README.md) | GANs, diffusion, sampling and distance fields. |
| [Rules of thumb for looped models and test-time compute](rules-of-thumb/looped-models-and-test-time-compute/README.md) | Repeating a layer; voting, retrying and looping on one question. |
| [Formulas: from the settings you have to the settings you need](rules-of-thumb/formulas/README.md) | The formulas that compute a setting instead of guessing it. |
| [Fixing the hyperparameters of a repository](rules-of-thumb/fixing-a-repository/README.md) | From a repository that trains a model to a report: each hyperparameter, its old and new value, the rule and the formula. |
| [Rules of thumb, by page of the book](rules-of-thumb/inverted-index/README.md) | From each page to its rules. |

### Back matter

- [Rules of thumb](rules-of-thumb/the-checklist/README.md): a checklist for a training run, with what
  practitioners say, what the model of this book says, and the page to read;
  [its formulas](rules-of-thumb/formulas/README.md);
  [a page with sliders for the formulas](rules-of-thumb/widget/index.html); and
  [the index from each page to its rules](rules-of-thumb/inverted-index/README.md)
- [Glossary](front-and-back-matter/glossary/README.md): every name the book uses, with the chapter
  that introduces it.
- [Our contributions](front-and-back-matter/original-contributions/README.md): what the book adds
  to what was known, collected from the last section of every page, grouped by kind.
- [References](front-and-back-matter/references/README.md): the papers cited, from the one
  bibliography file that the book and the paper share.
- [How to cite this book](front-and-back-matter/how-to-cite/README.md)
- [License](front-and-back-matter/license/README.md): the book is CC0 1.0, in the public domain; the
  code of the repository stays MIT.

### Early access pages

Every chapter was first written as a note in plain English, before its Lean
proof (the order of work in `CLAUDE.md`). Since version 0.7.0 the notes are
pages of the book, on the website and in the PDF. Each sits at its place in
the reading order, and the tables above list it with the chapter it
follows (the Details parts for Parts I and II), marked "Early access". These pages are longer than the chapters,
with every prediction and stop rule of the experiments. They are not yet
edited to the standard of the chapters, and they will be rewritten as full
pages.

- [All the early access pages](notes/README.md): the list, in reading order.
- [Supporting proofs](what-is-not-here/supporting-proofs/README.md): every result beyond the
  theorem, topic by topic and paper by paper.
- [Theorem index](notes/theorem-index.md): every Lean name, generated by
  `scripts/find_theorem.py` (on the website and on GitHub, not in the PDF).
- [Wish list](what-is-not-here/wishlist/README.md): what is not proved yet.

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
