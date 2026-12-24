<!-- This page is written by `python3 book/tools/list_notes.py index --write`. Do not edit it by
hand. `python3 book/tools/list_notes.py index --check` fails when it is out of date. -->

# Early access pages

These are the working notes behind the chapters of the book. They are longer and less edited than the
chapters, and each one gives the predictions and the stop rules of its experiments before the numbers.
They are not held to the standard of the chapters, which is why they are marked early access. The
names of theorems in them are checked against the Lean sources by CI. Each note sits at its place in
the reading order of the book, on the web and in the PDF, after the chapter it follows; this page
lists them in that order.

## The squiggly line theorem

- [A model that learns](../the-squiggly-line-theorem/a-model-that-learns/README.md)

## Connection to egg cartons

- [The egg carton](../connection-to-egg-cartons/the-egg-carton/README.md)
- [The egg carton with no dominant term: closer, in distribution](../connection-to-egg-cartons/hyper-egg-carton-reach/README.md)
- [Double descent for the egg carton](../connection-to-egg-cartons/double-descent-egg-carton/README.md)

## Connection to the wind tunnel

- [The wind tunnel, in plain words](../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md)
- [The bridge between the Fourier model and the ReLU wind tunnel](../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md)
- [Tent waves and hinges: the two wave families with ReLUs](../connection-to-the-wind-tunnel/relu-tent-families/README.md)
- [How many different features a ReLU layer has at the training points](../connection-to-the-wind-tunnel/relu-rank/README.md)

## Connection to double descent

- [Double descent, as the travel peak](../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
- [Noise on the double descent curve: three readings](../connection-to-double-descent/noise-on-double-descent/README.md)
- [The two sides of the double descent peak](../connection-to-double-descent/double-descent-sides/README.md)
- [Denoising a dataset with double descent](../connection-to-double-descent/denoising-with-double-descent/README.md)
- [Two labels, one input](../connection-to-double-descent/contradicting-labels/README.md)
- [Amplification and distillation](../connection-to-double-descent/amplification/README.md)

## Fundamentals: The perceptron, XOR and no free lunch

- [The perceptron, XOR and no free lunch: nearness to a boundary](../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)

## Fundamentals: Classification

- [Cross-entropy: classification in the same picture](../fundamentals-classification/cross-entropy/README.md)

## Fundamentals: The shortest trip

- [The trained path as a path of least action](../fundamentals-the-shortest-trip/least-action/README.md)

## Fundamentals: Strong directions first

- [Spectral bias: strong directions first](../fundamentals-strong-directions-first/spectral-bias/README.md)

## Fundamentals: Bias and variance

- [Bias and variance, and what the dial is](../fundamentals-bias-and-variance/bias-variance/README.md)

## Fundamentals: Weight decay and early stopping

- [When to stop training: what can be said formally](../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md)

## Fundamentals: Dropout, noise and other regularisers

- [Dropout is weight decay](../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md)

## Fundamentals: Batches, small steps and budgets

- [Batch size and learning rate](../fundamentals-batches-small-steps-and-budgets/batch-size/README.md)
- [Many small steps](../fundamentals-batches-small-steps-and-budgets/small-steps/README.md)
- [Chinchilla: how to split a compute budget](../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)

## Fundamentals: Adam, AdamW and clipping

- [Rules for the step: Adam, clipping, low-rank training and rounding](../fundamentals-adam-adamw-and-clipping/step-rules/README.md)

## Fundamentals: Skips and normalisation

- [Skip connections and normalisation, as polarizers](../fundamentals-skips-and-normalisation/skip-and-norm/README.md)

## Fundamentals: Convolution

- [Convolution, stride and upsampling](../fundamentals-convolution/convolution-stride-and-upsampling/README.md)

## Fundamentals: Attention

- [Attention: a weighted average, and one step of training](../fundamentals-attention/attention-one-step-of-training/README.md)

## Connection to transformers

- [Long context: stretched positions, slow clocks, and attention as random waves](../connection-to-transformers/long-context-positions/README.md)
- [Long context: five more bounds](../connection-to-transformers/long-context-bounds/README.md)
- [Long context: the dropped share and the key-value cache](../connection-to-transformers/long-context/README.md)
- [Long context: putting less in, and carrying a state](../connection-to-transformers/long-context-state/README.md)
- [Long context: the recollected names checked against their sources](../connection-to-transformers/long-context-sources/README.md)
- [The position-score transformer](../connection-to-transformers/position-score-transformer/README.md)
- [A continuous Q, K and V: thinning the keys](../connection-to-transformers/thinned-keys/README.md)
- [Looped transformers, as the wind tunnel in a loop](../connection-to-transformers/looped-transformers/README.md)
- [Test-time compute: three ways to spend more on one question](../connection-to-transformers/test-time-compute/README.md)

## Connection to how training works

- [The edge of stability](../connection-to-how-training-works/edge-of-stability/README.md)

## Connection to generalisation and robustness

- [Benign overfitting: fitting the noise without paying for it](../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)
- [Stubbornness and steadfastness: two orders, one ellipse](../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md)
- [Lottery tickets: what pruning costs](../connection-to-generalisation-and-robustness/lottery-ticket/README.md)
- [The dimpled manifold: what training does to the slope off the data](../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md)

## Connection to ensembles and diffusion

- [Averages: ensembles, weight averaging and the ideal denoiser](../connection-to-ensembles-and-diffusion/averaging/README.md)
- [Mixing: graph networks, diffusion schedules, augmentation, guidance](../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)

## Connection to famous problems

- [The squiggly line and the Riemann zeta function](../connection-to-famous-problems/riemann-hypothesis/README.md)
- [Waves fitted to the primes](../connection-to-famous-problems/waves-fitted-to-the-primes/README.md)

## Connection to the shape of a network

- [Squiggly below, flat above: the kernel trick](../connection-to-the-shape-of-a-network/kernel-trick/README.md)
- [The Fourier lift: Fourier features, position signals and convolution](../connection-to-the-shape-of-a-network/fourier-lift/README.md)
- [Radial basis functions: the width of a bump is its slope](../connection-to-the-shape-of-a-network/radial-basis/README.md)
- [Position embeddings](../connection-to-the-shape-of-a-network/position-embeddings/README.md)
- [How steep a network can be, and what that slope costs](../connection-to-the-shape-of-a-network/network-slope/README.md)
- [Signed distance functions](../connection-to-the-shape-of-a-network/signed-distance/README.md)
- [Storage capacity: what a network can memorise](../connection-to-the-shape-of-a-network/capacity/README.md)
- [The information bottleneck, by counting](../connection-to-the-shape-of-a-network/information-bottleneck/README.md)
- [Compression: folds, code length and travel](../connection-to-the-shape-of-a-network/code-length/README.md)
- [Mode connectivity: when two fits are joined by a straight line](../connection-to-the-shape-of-a-network/mode-connectivity/README.md)
- [Neural collapse: why the classes end up on a simplex](../connection-to-the-shape-of-a-network/neural-collapse/README.md)
- [Real architectures: questions the proofs answer](../connection-to-the-shape-of-a-network/real-architectures/README.md)
- [A network with a slope budget](../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)
- [Scaling laws: which exponents are known before a run](../connection-to-the-shape-of-a-network/scaling-laws/README.md)
- [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md)

## Connection to regularisation, losses and games

- [Flat minima: flatter is farther](../connection-to-regularisation-losses-and-games/flat-minima/README.md)
- [Symmetries: changes to the weights that leave the line alone](../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
- [The GAN game: the best critic, and why the players spiral](../connection-to-regularisation-losses-and-games/gan-game/README.md)

## Connection to similarity and counting

- [Nearness in use: neighbours, k-means, contrastive learning](../connection-to-similarity-and-counting/nearness-in-use/README.md)
- [Counting: why a model can draw six fingers](../connection-to-similarity-and-counting/counting-six-fingers/README.md)
- [Same kernel, same predictions (early access)](../connection-to-similarity-and-counting/same-kernel-early-access/README.md)

## Connection to surfaces and waves

- [Is a Fourier series a fractal?](../connection-to-surfaces-and-waves/fourier-fractal/README.md)
- [A stack of sine layers](../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md)
- [A trained wave series](../connection-to-surfaces-and-waves/a-trained-wave-series/README.md)

## Connection to heat and smoothing

- [Heat and the squiggly line](../connection-to-heat-and-smoothing/heat-equation/README.md)
- [A denoiser that runs heat backwards](../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
- [The false vacuum: a wave in two valleys](../connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md)

## Connection to exotic hardware: light and rubber

- [A trained plate between two polarizers](../connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md)
- [Squeezed rubber discs as plates you can set by hand](../connection-to-exotic-hardware-light-and-rubber/rubber-discs/README.md)
- [A plate of squeezed rubber discs: how one disc works](../connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md)
- [Rubber discs packed in a frame: the pressure comes from the walls](../connection-to-exotic-hardware-light-and-rubber/packed-discs/README.md)

## A map

- [Insights: what the proofs have in common](../a-map/insights/README.md)

## Why networks obey it

- [A tent stack on a clock](../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [A deep network in its kernel regime](../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md)

## Details: the theorem

- [Training can use the nearness, once the phase matches](../details-the-theorem/phase-matching/README.md)

## Details: folds

- [Resolution of the Squiggly Line Conjecture](../details-folds/RESOLUTION/README.md)
- [Experiment Log — full re-run, 19 September 2026](../details-folds/EXPERIMENT_LOG/README.md)

## Details: travel

- [What adding parameters changes, in plain words](../details-travel/fourier-parameters/README.md)
- [A loss that measures travel](../details-travel/travel-loss/README.md)

## Details: the kernel

- [A chain of Markov chains](../details-the-kernel/chain-of-markov-chains/README.md)

## Reading the proofs

- [Which theorems need no axiom](../reading-the-proofs/lean-axioms/README.md)

## What is not here

- [Supporting proofs](../what-is-not-here/supporting-proofs/README.md)
- [Wishlist and open problems](../what-is-not-here/wishlist/README.md)
- [Repository layout](../what-is-not-here/repository-layout/README.md)
- [Literature Survey: Squiggly Line Conjecture](../what-is-not-here/literature-survey/README.md)
- [An audit of the connections](../what-is-not-here/an-audit-of-the-connections/README.md)

## Rules of thumb

- [Rules of thumb: a checklist for a training run](../rules-of-thumb/the-checklist/README.md)
- [Rules of thumb for any network](../rules-of-thumb/general-rules/README.md)
- [Rules of thumb for convolutional networks](../rules-of-thumb/convolutional-networks/README.md)
- [Rules of thumb for attention and transformers](../rules-of-thumb/attention-and-transformers/README.md)
- [Rules of thumb for recurrent and state models](../rules-of-thumb/recurrent-and-state-models/README.md)
- [Rules of thumb for generative and shape models](../rules-of-thumb/generative-and-shape-models/README.md)
- [Rules of thumb for looped models and test-time compute](../rules-of-thumb/looped-models-and-test-time-compute/README.md)
- [Formulas: from the settings you have to the settings you need](../rules-of-thumb/formulas/README.md)
- [Fixing the hyperparameters of a repository](../rules-of-thumb/fixing-a-repository/README.md)
- [Inverted index: from each page of the book to its rules of thumb](../rules-of-thumb/inverted-index/README.md)

## Back matter

- [Theorem index](theorem-index.md)
