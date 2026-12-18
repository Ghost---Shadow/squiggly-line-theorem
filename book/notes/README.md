<!-- This page is written by `python3 book/tools/list_notes.py index --write`. Do not edit it by
hand. `python3 book/tools/list_notes.py index --check` fails when it is out of date. -->

# Notes (early access)

These are the working notes behind the chapters of the book. They are longer and less edited than the
chapters, and each one gives the predictions and the stop rules of its experiments before the numbers.
They are not held to the standard of the chapters, which is why they are marked early access. The
names of theorems in them are checked against the Lean sources by CI. Each note sits at its place in
the reading order of the book, on the web and in the PDF, after the chapter it follows; this page
lists them in that order.

## After chapter 2, How to read a proof here

- [Which theorems need no axiom](lean-axioms.md)

## After chapter 6, The theorem for sines

- [Training can use the nearness, once the phase matches](theorem/phase-matching.md)

## After chapter 7, The theorem for any function

- [The squiggly line theorem, without the sines](theorem/general-theorem.md)

## After chapter 8, Folds

- [Resolution of the Squiggly Line Conjecture](RESOLUTION.md)
- [Experiment Log — full re-run, 19 September 2026](EXPERIMENT_LOG.md)

## After chapter 9, Travel

- [What adding parameters changes, in plain words](networks/fourier-parameters.md)
- [A loss that measures travel](networks/travel-loss.md)

## After chapter 10, The kernel

- [A chain of Markov chains](networks/chain-of-markov-chains.md)
- [The bridge between the Fourier model and the ReLU wind tunnel](networks/fourier-and-relu-bridge.md)
- [Tent waves and hinges: the two wave families with ReLUs](networks/relu-tent-families.md)
- [How many different features a ReLU layer has at the training points](networks/relu-rank.md)

## After chapter 11, The lift

- [Squiggly below, flat above: the kernel trick](networks/kernel-trick.md)
- [The Fourier lift: Fourier features, position signals and convolution](networks/fourier-lift.md)
- [Radial basis functions: the width of a bump is its slope](networks/radial-basis.md)
- [Position embeddings](networks/position-embeddings.md)

## After chapter 12, Layers as polarizers

- [Three polarizers, and the photon's squiggly line](networks/three-polarizers.md)
- [The wind tunnel, in plain words](networks/wind-tunnel-and-polarizers.md)
- [A trained plate between two polarizers](networks/polarizer-classifier.md)
- [Squeezed rubber discs as plates you can set by hand](networks/rubber-discs.md)
- [A plate of squeezed rubber discs: how one disc works](networks/rubber-disc-plate.md)
- [Rubber discs packed in a frame: the pressure comes from the walls](networks/packed-discs.md)

## After chapter 16, New inputs

- [Insights: what the proofs have in common](insights.md)

## After chapter 17, The shortest trip

- [The trained path as a path of least action](supporting/training/least-action.md)

## After chapter 18, Strong directions first

- [Spectral bias: strong directions first](supporting/training/spectral-bias.md)

## After chapter 19, The largest step

- [The edge of stability](supporting/training/edge-of-stability.md)

## After chapter 20, Weight decay and early stopping

- [Weight decay, early stopping and spare parameters are one thing](supporting/training/weight-decay.md)
- [When to stop training: what can be said formally](supporting/training/when-to-stop.md)

## After chapter 21, Dropout, noise and other regularisers

- [Dropout is weight decay](supporting/training/dropout.md)

## After chapter 22, Batches, small steps and budgets

- [Batch size and learning rate](supporting/training/batch-size.md)
- [Many small steps](supporting/training/small-steps.md)
- [Chinchilla: how to split a compute budget](supporting/training/compute-budget.md)

## After chapter 23, Adam, AdamW and clipping

- [Rules for the step: Adam, clipping, low-rank training and rounding](supporting/training/step-rules.md)

## After chapter 24, Symmetry: flat minima and normalisation

- [Flat minima: flatter is farther](supporting/training/flat-minima.md)
- [Symmetries: changes to the weights that leave the line alone](supporting/training/symmetry.md)

## After chapter 25, Classification

- [Cross-entropy: classification in the same picture](supporting/training/cross-entropy.md)

## After chapter 26, The perceptron, XOR and no free lunch

- [The perceptron, XOR and no free lunch: nearness to a boundary](supporting/training/perceptron.md)

## After chapter 27, Two players: the GAN game

- [The GAN game: the best critic, and why the players spiral](supporting/training/gan-game.md)

## After chapter 28, The slope of a network

- [How steep a network can be, and what that slope costs](supporting/network-shape/network-slope.md)

## After chapter 29, The distance field

- [Signed distance functions](supporting/network-shape/signed-distance.md)

## After chapter 30, Signals through depth

- [Vanishing and exploding signals](supporting/network-shape/vanishing-gradients.md)
- [A gain per step: He initialisation and the Bellman update](supporting/network-shape/gain.md)

## After chapter 31, Skips and normalisation

- [Skip connections and normalisation, as polarizers](supporting/network-shape/skip-and-norm.md)

## After chapter 32, Depth against width

- [Depth separation: what a wide, shallow network cannot do cheaply](supporting/network-shape/depth-separation.md)
- [Universal approximation, and what it costs](supporting/network-shape/universal-approximation.md)
- [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](connections/squiggles-per-parameter.md)

## After chapter 33, Convolution

- [Convolution, stride and upsampling](supporting/network-shape/convolution.md)

## After chapter 34, Capacity and compression

- [Storage capacity: what a network can memorise](supporting/network-shape/capacity.md)
- [The information bottleneck, by counting](supporting/network-shape/information-bottleneck.md)
- [Compression: folds, code length and travel](supporting/network-shape/code-length.md)

## After chapter 35, The landscape: connected fits and collapsed classes

- [Mode connectivity: when two fits are joined by a straight line](supporting/network-shape/mode-connectivity.md)
- [Neural collapse: why the classes end up on a simplex](supporting/network-shape/neural-collapse.md)

## After chapter 36, Attention

- [Attention: a weighted average, and one step of training](supporting/network-shape/attention.md)

## After chapter 37, Ensembles and the ideal denoiser

- [Averages: ensembles, weight averaging and the ideal denoiser](supporting/new-inputs/averaging.md)

## After chapter 38, Mixing: graphs, noise schedules and guidance

- [Mixing: graph networks, diffusion schedules, augmentation, guidance](supporting/new-inputs/mixing.md)

## After chapter 40, Neighbours

- [Nearness in use: neighbours, k-means, contrastive learning](supporting/new-inputs/neighbours.md)

## After chapter 41, Counting

- [Counting: why a model can draw six fingers](supporting/new-inputs/counting.md)

## After chapter 42, Same kernel, same predictions

- [Same kernel, same predictions](supporting/new-inputs/same-kernel.md)

## After chapter 43, Bias and variance

- [Bias and variance, and what the dial is](supporting/new-inputs/bias-variance.md)

## After chapter 44, Benign overfitting

- [Benign overfitting: fitting the noise without paying for it](supporting/new-inputs/benign-overfitting.md)

## After chapter 45, Pruning and forgetting

- [Catastrophic forgetting: what a new task costs an old one](supporting/new-inputs/forgetting.md)
- [Stubbornness and steadfastness: two orders, one ellipse](supporting/new-inputs/stubborn-and-steadfast.md)
- [Lottery tickets: what pruning costs](supporting/new-inputs/lottery-ticket.md)

## After chapter 46, The dimpled manifold

- [The dimpled manifold, in the squiggly line picture](supporting/new-inputs/dimpled-manifold.md)

## After chapter 47, What is not here

- [Supporting proofs](supporting-proofs.md)
- [Wishlist and open problems](wishlist.md)
- [Literature Survey: Squiggly Line Conjecture](literature-survey.md)

## After chapter 48, The waves of the primes

- [The squiggly line and the Riemann zeta function](connections/riemann-hypothesis.md)

## After chapter 49, Parity is a zigzag

- [The squiggly line and P versus NP](connections/p-versus-np.md)
- [Amplification and distillation](connections/amplification.md)
- [Looped transformers, as the wind tunnel in a loop](connections/looped-transformers.md)
- [Test-time compute: three ways to spend more on one question](connections/test-time-compute.md)

## After chapter 50, The egg carton

- [The egg carton: the squiggly line theorem for a surface](connections/egg-carton.md)
- [The egg carton with no dominant term: closer, in distribution](connections/hyper-egg-carton-reach.md)

## After chapter 51, Sums of waves and fractal curves

- [How steep is a sum of waves? Fourier series and fractals, step 1 and 2](connections/fourier-series.md)
- [Is a Fourier series a fractal?](connections/fourier-fractal.md)

## After chapter 52, Heat: smoothing as a way to be less steep

- [Heat and the squiggly line](connections/heat-equation.md)

## After chapter 53, Gated layers: SwiGLU, products and squiggles

- [SwiGLU: a gate that multiplies, and a smooth ReLU as the gate](connections/swiglu.md)
- [SwiGLU against ReLU: what a product costs, and where the trade turns](connections/swiglu-trade.md)

## After chapter 54, Positions that carry over

- [Long context: stretched positions, slow clocks, and attention as random waves](connections/long-context-positions.md)

## After chapter 55, Attending to less: long context, part 2

- [Long context: five more bounds](connections/long-context-bounds.md)

## After chapter 56, Keeping what was computed

- [Long context: the dropped share and the key-value cache](connections/long-context.md)

## After chapter 57, Putting less in

- [Long context: putting less in, and carrying a state](connections/long-context-state.md)

## After chapter 59, The prompt: saying it again, and working in steps

- [Long context: the recalled names checked against their sources](connections/long-context-sources.md)

## After chapter 60, The egg carton transformer

- [The egg carton transformer](connections/egg-carton-transformer.md)
- [The position-score transformer](connections/position-score-transformer.md)
- [A continuous Q, K and V: thinning the keys](connections/thinned-keys.md)
- [An audit of the connections](connections/README.md)

## After chapter 61, Double descent

- [Double descent, as the travel peak](networks/double-descent.md)
- [Noise on the double descent curve: three readings](networks/noise-on-double-descent.md)
- [The two sides of the double descent peak](networks/double-descent-sides.md)
- [Double descent for the egg carton](connections/double-descent-egg-carton.md)
- [Denoising a dataset with double descent](networks/denoising-with-double-descent.md)

## Back matter

- [Theorem index](theorem-index.md)
