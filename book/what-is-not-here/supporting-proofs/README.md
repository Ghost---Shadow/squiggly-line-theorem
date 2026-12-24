# Supporting proofs

> **Why it matters.** A result proved here but not told in a chapter is easy to lose. This page lists
> them.
>
> **Where it fits.** A reference page and not a step of the argument.

This page lists everything in the repository that is proved beyond the
theorem itself. It has two parts: the results topic by topic, and the same
results paper by paper. The theorem and its proofs are in the
[theorem index](../../notes/theorem-index.md) and the [highlighted sections of the README](../../../README.md#highlighted-sections). What is not proved yet is in
[`../wishlist/README.md`](../wishlist/README.md).

For a gentle tour of these results, one topic per chapter and in the
order to read them, see parts IV to VII of [the book](../../README.md).

## By topic

Nothing in this section is needed for the theorem. It is the same handful of
tools (slope, nearness, travel and the kernel) pointed at puzzles that are
already known in deep learning. Each row is a statement about a simplified
model, most often one that is linear in its weights, with a plain-language
note and a Lean proof. Each note also says what it does **not** show. None of
them proves the phenomenon for real networks.

**How training moves.** Proofs in
the folders of the pages of the parts below.

| Topic | What is shown | Note | Proof |
|---|---|---|---|
| Least action | Gradient descent moves only along the features, so any fit it reaches is the nearest one. | [note](../../fundamentals-the-shortest-trip/least-action/README.md) | [`LeastAction`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean) |
| Spectral bias | The error along a direction of strength `λ` shrinks by `1 − ηλ` per step. Strong directions are learned first. | [note](../../fundamentals-strong-directions-first/spectral-bias/README.md) | [`SpectralBias`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean) |
| Spectral bias, all directions and the Fourier case | The squared loss is a sum of one decaying term per direction of the kernel. On evenly spaced inputs, a kernel that is a sum of cosines of the gap stretches the sampled wave of frequency `m` by `N / 2 × a_m²`. | [book, the chapter “Strong directions first”](../../fundamentals-strong-directions-first/strong-directions-first/README.md) | [`KernelSpectrum`](../../fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean) |
| Edge of stability | That error shrinks when `ηλ < 2`, holds its size at `ηλ = 2`, and grows past it. | [note](../../connection-to-how-training-works/edge-of-stability/README.md) | [`EdgeOfStability`](../../fundamentals-classification/cross-entropy/EdgeOfStability.lean) |
| Flat minima | Rescaling the parameters by `c` keeps every output, makes the loss flatter by `c²` and the fit farther by `\|c\|`. | [note](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) | [`Reparam`](../../connection-to-regularisation-losses-and-games/symmetry/Reparam.lean) |
| Many small steps | A square-law loss over `N` steps is at most `c·D² / N`. A loss in proportion to the step gains nothing. | [note](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md) | [`SmallSteps`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/SmallSteps.lean) |
| Batch size and learning rate | Two steps on two batches equal one step on both, minus `η²` times a term through the kernel between the batches. With averaged gradients that is the linear scaling rule. | [note](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md) | [`BatchSize`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/BatchSize.lean) |
| Chinchilla scaling | If the loss above its floor is `A / N + B / D` and compute fixes `N × D`, the best split has the two terms equal, so parameters and data grow together in the ratio `A / B`. The form itself is a measurement. | [note](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) | [`ComputeBudget`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/ComputeBudget.lean) |
| Softmax and cross-entropy | The loss pushes each score by prediction minus label, the same form as squared error. So a classifier moves through the same kernel, travels least, and has no hill between two settings. For a yes-or-no label no finite score is best. | [note](../../fundamentals-classification/cross-entropy/README.md) | [`CrossEntropy`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean) |
| Dropout | With independent masks of variance `v`, the expected squared error is the plain squared error plus `v` times the squared shares "feature times weight". Over the data that is weight decay with a rate per feature, and plain weight decay when the features are equally large. | [note](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md) | [`Dropout`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean) |
| Perceptron, XOR, no free lunch | The margin is the distance from the data to the boundary, and the perceptron makes at most `(R / γ)²` mistakes. No flat boundary splits XOR; one lifted feature or one fold does. With no pattern in the labels, any guess at an unseen input is right on half of all labellings, and the flat line is best. | [note](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md) | [`Perceptron`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean) |
| Normalisation, deep linear networks, relabelling units | If rescaling the weights leaves the loss alone, the gradient is at right angles to them and every step makes them longer. For two weights multiplied, a step changes `a² − b²` only at second order, so the layers share the slope. Shuffling hidden units gives the same function. | [note](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | [`Symmetry`](../../connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean) |
| Adam, clipping, low-rank training, quantisation | Adam with no memory steps by the sign of the gradient, so a gap closes by `η` per step whatever the strength of the direction. Clipping caps travel at `t·η·c`. Confining the weights to a subspace never shortens the trip to a fit. Rounding the weights by `δ` moves an output by at most `‖δ‖` times the size of the features. | [note](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md) | [`StepRules`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean) |

**What a fit does to new inputs.** Proofs in
the folders of the pages of the parts below.

| Topic | What is shown | Note | Proof |
|---|---|---|---|
| Same kernel, same predictions | Two models with the same kernel give the same answer at a test point after every step, whatever their weights. | [note](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) | [`SameKernel`](../../connection-to-similarity-and-counting/same-kernel/SameKernel.lean) |
| Benign overfitting | The nearest fit swallows the noise. With junk features of strength `c'` the damage at a new input is capped by `1 / c'`. | [note](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | [`BenignOverfitting`](../../fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean) |
| Bias and variance | With noise that is zero on average, the expected squared error at a new input is bias² plus variance. A floor `μ` on every direction raises the first and lowers the second. | [note](../../fundamentals-bias-and-variance/bias-variance/README.md) | [`BiasVariance`](../../connection-to-double-descent/noise-on-double-descent/BiasVariance.lean) |
| Lottery tickets | Pruning subtracts a kernel: slower and farther. It costs nothing where the dropped weights had no strength. | [note](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) | [`Pruning`](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Pruning.lean) |
| Dimpled manifold | A function can keep its loss on real data and still be one small step from any label, straight off the data manifold. | [note](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md) | [`Dimple`](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean) |
| Ensembles, weight averaging, diffusion | The squared error of an average is the average error minus the spread of its members, and the average is no steeper than the steepest member. For a model linear in its weights, averaging weights is averaging lines. The ideal denoiser is an attention head over the training examples, so it never leaves the region they span. | [note](../../connection-to-ensembles-and-diffusion/averaging/README.md) | [`Averaging`](../../connection-to-transformers/test-time-compute/Averaging.lean) |

**The shape of a network.** Proofs in
the folders of the pages of the parts below.

| Topic | What is shown | Note | Proof |
|---|---|---|---|
| Storage capacity | A model linear in `m` weights fits arbitrary labels on at most `m` points. A network with `b` bits of weights memorises every labelling of at most `b` inputs. Depth buys pattern, not storage. | [note](../../connection-to-the-shape-of-a-network/capacity/README.md) | [`Capacity`](../../connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean) |
| Skip connections and normalisation | As optics: a skip is a bypass that never dims or blocks; a normalisation is an amplifier that restores full strength. | [note](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | [`SkipAndNorm`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean) |
| Information bottleneck | After any layer of a network that is right on every input: labels ≤ places occupied ≤ inputs. | [note](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md) | [`Bottleneck`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Bottleneck.lean) |
| Compression | A fold throws away one bit, so `L` folds merge at most `2^L` inputs. The average log-loss of any model, and the average length of any code, is at least the entropy. With description length as squared travel, gradient descent finds the fit that is cheapest to describe. | [note](../../connection-to-the-shape-of-a-network/code-length/README.md) | [`CodeLength`](../../fundamentals-batches-small-steps-and-budgets/compute-budget/CodeLength.lean) |
| Neural collapse | `K` unit vectors cannot all be farther apart than a simplex, and the simplex is the centred arrangement. | [note](../../connection-to-the-shape-of-a-network/neural-collapse/README.md) | [`NeuralCollapse`](../../connection-to-the-shape-of-a-network/the-landscape/NeuralCollapse.lean) |
| Mode connectivity | Linear in the weights: no hill between two fits. Two weights multiplied: the hill is exactly `t(1 − t)(a₁ − a₂)(b₁ − b₂)`. | [note](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md) | [`ModeConnectivity`](../../connection-to-ensembles-and-diffusion/averaging/ModeConnectivity.lean) |
| Attention and in-context learning | An attention head is a weighted average, so any stack of them keeps every token inside the region the tokens started in. One head without the softmax, reading examples as tokens, gives the prediction of one step of gradient descent on those examples. | [note](../../fundamentals-attention/attention-one-step-of-training/README.md) | [`Attention`](../../fundamentals-attention/attention/Attention.lean) |
| Signed distance functions | The theorem's distance is the distance field of the line, read at the data. The field never changes faster than one, however steep the line. A step shorter than the field cannot reach the line. The height above the line overstates the signed distance by at most `√(1 + K²)`. | [note](../../connection-to-the-shape-of-a-network/signed-distance/README.md) | [`SignedDistance`](../../connection-to-the-shape-of-a-network/network-slope/SignedDistance.lean) |
| Slope of a network, adversarial examples, temperature | A network is no steeper than the product of its layers, and the gradient comes back through the same product. Flipping a classifier of slope `K` takes a move of at least `score / K`. Temperature changes the slope of the scores and never their order. A critic of slope one reports at most the distance. | [note](../../connection-to-the-shape-of-a-network/network-slope/README.md) | [`NetworkSlope`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean) |
| The eikonal equation | Walking straight to a nearest point of the line, the distance field falls by exactly the distance walked. So the slope limit of one cannot be improved, whatever the line. | [note](../../connection-to-the-shape-of-a-network/signed-distance/README.md) | [`Eikonal`](../../connection-to-the-shape-of-a-network/the-distance-field/Eikonal.lean) |
| The GAN game | At one input the critic's loss is a cross-entropy whose label is the share of real data there. Where real and made data overlap, the best critic predicts that share; where they do not, no score is best and the critic is asked to be steeper forever. For the payoff `x * y`, each simultaneous step multiplies the squared distance from the resting point by `1 + η²`. | [note](../../connection-to-regularisation-losses-and-games/gan-game/README.md) | [`GanGame`](../../connection-to-regularisation-losses-and-games/two-players/GanGame.lean) |
| Policy gradient | The log of a softmax policy's share is minus a cross-entropy against the label "this action was taken". So its push on the scores is "action taken minus prediction", and the expected reward changes at the rate: share of each action, times its reward, times that push. | [note](../../fundamentals-classification/cross-entropy/README.md) | [`PolicyGradient`](../../fundamentals-classification/classification/PolicyGradient.lean) |
| The median; random directions | Absolute error is least at a value with at most half the points on each side. If the coordinates of a random vector are uncorrelated with mean square `s`, its overlap with a fixed vector has mean square `s` times that vector's squared length: `1 / d` for unit vectors in `d` dimensions. | [note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | [`OnAverage`](../../connection-to-ensembles-and-diffusion/mixing/OnAverage.lean) |
| Nearest neighbours, k-means, contrastive learning | Copying the label of the nearest training input is wrong by at most the slope of the truth times the distance to it. Each half of a k-means step lowers the cost or leaves it. For vectors of length one, a softmax over cosine similarity at temperature `τ` is a softmax over squared distance, the weights of the ideal denoiser. | [note](../../connection-to-similarity-and-counting/nearness-in-use/README.md) | [`Neighbours`](../../connection-to-similarity-and-counting/neighbours/Neighbours.lean) |
| Graph networks, the noising schedule, augmentation, guidance | A message-passing layer with every weight at least `m` shrinks the spread of the nodes by `1 − n m`. The diffusion noising schedule keeps signal plus noise at one while the signal's share falls as `(1 − β)^n`. A model averaged over a group of moves that keep distances ignores the moves and is no steeper. A baseline does not change the average push on a softmax policy. Classifier-free guidance is not an average: it leaves the stretch between its two predictions. | [note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md) | [`Mixing`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean) |
| Counting | A read-out that moves smoothly from `k` to `k + 1` says `k + 1/2` on the way. The ideal denoiser, equally far from two examples, returns half of each. Telling `k` from `k + 1` takes slope at least one over the distance. | [note](../../connection-to-similarity-and-counting/counting-six-fingers/README.md) | [`Counting`](../../connection-to-similarity-and-counting/counting/Counting.lean) |
| AdamW | Weight decay put inside Adam's rescaling moves every weight by the same amount `η`, whatever the strength of the decay, and making the loss larger makes the decay weaker. Applied outside the rescaling it shrinks every weight by `1 − η μ` a step, as plain weight decay does. | [note](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md) | [`AdamW`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean) |
| Schedules, momentum, SGD | With a changing step size the error left in a direction is the product of the factors `1 − η_t λ`. The step `2 / (m + M)` shrinks every direction by at least `(M − m) / (M + m)`. With momentum `β` the oscillation that never dies sits at `η λ = 2 (1 + β)`. An average of steps on parts of the data is one step on the averaged gradient. | [note](../../fundamentals-strong-directions-first/spectral-bias/README.md) | [`Optimisers`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean) |
| RMSNorm and pre-norm | Dividing by the root mean square forgets the scale, so a loss read through it is scale invariant and its gradient is at right angles to the weights. A pre-norm branch adds the same whatever the size of the stream; a post-norm block always outputs root mean square one. | [note](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md) | [`RmsNorm`](../../connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean) |
| Residual layers and the LSTM cell | Input plus a branch of slope `K` has slope between `1 − K` and `1 + K`. With `K < 1` it merges no two inputs and, with one input, never turns. `L` layers with branches of slope `c / L` have total slope at most `e^c`. The memory cell of an LSTM has the forget gate as its slope per step, and exactly one with the gate open. | [note](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) | [`Residual`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean) |
| Convolution, stride, upsampling | A convolution layer is no steeper than the summed sizes of its kernel weights, whatever the length of the signal. After `L` layers of kernel width `n` an output depends only on the inputs within `L n` of it. Reading every second position is squeezing by two, so it doubles the slope; upsampling by two undoes it. | [note](../../fundamentals-convolution/convolution-stride-and-upsampling/README.md) | [`Convolution`](../../fundamentals-convolution/convolution/Convolution.lean) |
| Mixture of experts, the VAE penalty, the softmax bottleneck | A gate that blends experts changes the output by at most what the experts change, plus their spread times the change in the gates. The penalty on a VAE code is at least half the squared distance of its centre from the origin, and zero only for the code that ignores its input. A table of scores made from `d` hidden numbers has rank at most `d`. | [note](../../connection-to-the-shape-of-a-network/capacity/README.md) | [`Mixtures`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean) |
| The straight-through trick, a cold softmax, Hopfield recall | A hard step has slope zero where it is not jumping; the trick `(hard - soft).detach() + soft` has the hard step's value and the stand-in's slope. At temperature `τ` the top score's share of a softmax is within `(n − 1) exp(−gap / τ)` of one. The update of a modern Hopfield network, for patterns and a state of length one, is the ideal denoiser. | [note](../../fundamentals-attention/attention-one-step-of-training/README.md) | [`HardChoices`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean) |
| Temperature, and the codebook snap | The average score of a sample from a softmax never falls as the temperature falls. Snapping a code to its nearest codebook entry moves the decoder's output by at most its slope times the distance to that entry. | [note](../../connection-to-the-shape-of-a-network/network-slope/README.md) | [`Temperature`](../../connection-to-the-shape-of-a-network/network-slope/Temperature.lean) |
| Attention loses rank with depth | With scores at most `B` in size, every token gets a share of at least `exp(−2B) / n`, so one layer of attention alone shrinks the spread of the tokens by `1 − exp(−2B)` and `L` layers by that to the power `L`. | [note](../../fundamentals-attention/attention-one-step-of-training/README.md) | [`AttentionRate`](../../fundamentals-attention/attention/AttentionRate.lean) |

**Known results that are here under another name**

| Usual name | Where it is |
|---|---|
| Neural tangent kernel, lazy training | The fixed-kernel setting of most rows above. [`Kernel`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean) is the statement that training sees only the kernel. |
| Implicit bias of gradient descent | It reaches the nearest fit: `gradient_descent_fit_is_the_nearest_fit` in [`LeastAction`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean). |
| Robustness against accuracy | The slope sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md), and the [dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md). |
| Memorising random labels | The travel table of the chapter [Travel](../../why-networks-obey-it/travel/README.md) uses random labels, and [benign overfitting](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) says when that is harmless. |
| Kernel trick, support vector machines | A squiggly line or boundary is a flat plane after a lift, and prediction needs only the kernel: [`Lift`](../../connection-to-the-shape-of-a-network/the-lift/Lift.lean), [note](../../connection-to-the-shape-of-a-network/kernel-trick/README.md). |
| Random Fourier features | The model of the chapter [Travel](../../why-networks-obey-it/travel/README.md). |
| Dying ReLU | "Dead stays dead" in [`MarkovChains`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean). |
| Grokking, and double descent over training time | Argued from the clocks in [spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md). Not proved. |

Two more notes give the pictures behind these:
[`book/connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md) (why the
Fourier model and the ReLU model are the same learner) and
[`book/details-the-kernel/chain-of-markov-chains/README.md`](../../details-the-kernel/chain-of-markov-chains/README.md) (training
as a chain through the layers inside a chain through the steps).

## Paper by paper

Well-known papers and ideas, each said in the terms of the squiggly line,
with the file that proves it. Every statement is for a simplified model,
most often a fixed kernel. They are grouped by which of six things they
connect through: slope, nearness, travel, the kernel and the lift, folds,
and averages. What is not proved yet is in
[`../wishlist/README.md`](../wishlist/README.md). The papers and years are recollected
from memory and have not been checked.

### Slope

| Paper or idea | In squiggly terms | Proof |
|---|---|---|
| Robustness against accuracy (Tsipras et al. 2019 [@tsipras2019robustness]) | `vertical / √(1 + K²) ≤ nearest ≤ vertical`: a line can be near the data only by being steep. | [`Sandwich.lean`](../../the-squiggly-line-theorem/slope/Sandwich.lean) |
| Slope of a network (Szegedy et al. 2014 [@szegedy2014intriguing]; Bartlett et al. 2017 [@bartlett2017spectrally]; Miyato et al. 2018) | A network is no steeper than the product of the slopes of its layers. So its nearness to the data has to be paid for in that product. | [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean) |
| Backpropagation (Rumelhart, Hinton and Williams 1986) | The gradient comes back through the same layers in reverse, so it is bounded by the same product. | [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean), [`VanishingGradients.lean`](../../fundamentals-signals-through-depth/signals-through-depth/VanishingGradients.lean) |
| Vanishing gradients and the LSTM (Hochreiter and Schmidhuber 1997) | A slope below one per layer dies out with depth, above one blows up. | [`VanishingGradients.lean`](../../fundamentals-signals-through-depth/signals-through-depth/VanishingGradients.lean) |
| Adversarial examples (Szegedy et al. 2014 [@szegedy2014intriguing]; Goodfellow et al. 2015 [@goodfellow2015explaining]) | To flip a classifier of slope `K` you must move the input at least `score / K`. For a linear model, nudging every input by `ε` moves the score by `ε` times the sum of the sizes of the weights. | [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean) |
| Dimpled manifold (Shamir et al. 2021 [@shamir2021dimpled]) | Gentle along the data, steep straight off it. | [`Dimple.lean`](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean) |
| Generative adversarial networks, the original game (Goodfellow et al. 2014 [@goodfellow2014generative]) | The critic's loss at an input is a cross-entropy whose label is the real share there. Where real and made data overlap the best critic is finite. Where they do not, no score is best, so the critic is asked to be steeper forever. Simultaneous steps of the two players spiral away from the resting point. | one input at a time, and for the payoff `x * y`: [`GanGame.lean`](../../connection-to-regularisation-losses-and-games/two-players/GanGame.lean) |
| Wasserstein GAN (Arjovsky et al. 2017 [@arjovsky2017principled]) | The critic is held to slope one. The gap it reports between two points is then at most their distance, and a distance field is such a critic. | [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean) |
| Temperature and calibration (Guo et al. 2017 [@guo2017calibration]; Holtzman et al. 2020 [@holtzman2020degeneration]) | Dividing the scores by a temperature divides their slope and never changes their order. | [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean) |
| Softmax and cross-entropy | For a yes-or-no label no finite score is best, so the loss keeps asking for a steeper line. | [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean) |
| Label smoothing (Szegedy et al. 2016 [@szegedy2016rethinking]) | With a soft label the best score is finite, so the slope can stop growing. | [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean) |
| Reinforcement learning (Bellman 1957; Mnih et al. 2015) | One sweep of value updates is a map of slope `γ < 1`, so repeated sweeps pull every guess to one answer. | [`Gain.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Gain.lean) |
| Signed distance networks (Park et al. 2019 [@park2019deepsdf]) | The distance field of any line has slope at most one. | [`SignedDistance.lean`](../../connection-to-the-shape-of-a-network/network-slope/SignedDistance.lean) |
| Residual networks keep points apart (He et al. 2016 [@he2016deep]) | Input plus a branch of slope `K < 1` keeps any two points at least `1 − K` of their distance apart. A skip cannot merge what a fold would. | [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean) |
| Residual networks and turns (He et al. 2016 [@he2016deep]) | With one input, input plus a branch of slope below one is always rising. So a residual layer adds a turn only where its branch is steeper than one. Squiggle has to be bought in the branch. | [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean) |
| Residual networks at depth (He et al. 2016 [@he2016deep]) | `L` layers with branches of slope `c / L` have total slope at most `e^c`, however deep. A plain stack of slope `K` has `K^L`. | [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean) |
| LSTM and GRU gates (Hochreiter and Schmidhuber 1997; Cho et al. 2014) | Along the memory cell the slope per step is the forget gate, which is at most one. With the gate open it is exactly one: a skip through time. | [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean), for the memory cell |
| Sigmoid and tanh saturate (Glorot and Bengio 2010; Nair and Hinton 2010 [@nair2010rectified]) | A sigmoid's slope is never above one quarter. `L` sigmoid layers shrink the gradient by `4^L` unless the weights make up for it. A fold's slope is one where it is open. | [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean), for the sigmoid |
| Leaky ReLU (Maas et al. 2013 [@maas2013rectifier]) | A leaky fold keeps a slope of at least the leak, so it never merges two inputs and never dies. | [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean) |
| Max pooling | The highest of several lines is no steeper than the steepest of them. | [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean), for two lines |
| Spectral normalisation (Miyato et al. 2018) | A layer divided by its own size has slope at most one, so a stack of them does too. The cap on slope is put in by hand. | [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean), for one layer |
| Adversarial training (Madry et al. 2018 [@madry2018towards]) | For a linear model, training against the worst nudge of size `ε` is training with a penalty of `ε` times the summed sizes of the weights. The defence is a charge on slope. | [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean), for a linear model |
| Training with noise on the input (Bishop 1995) | For a linear model, noise of variance `σ²` on the input adds `σ²` times the squared slope to the expected loss. Noise is a charge on slope. | [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean), for a linear model |
| Mixup (Zhang et al. 2018 [@zhang2017mixup]) | A model that fits every blend of two examples is straight between them. Its slope there is the gap in labels over the distance, the least any line through both can have. | [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean) |
| Knowledge distillation (Hinton et al. 2015 [@hinton2015distilling]) | A teacher's soft label gives the student a finite best score, the teacher's own. A hard label gives none. So a student is never asked for more slope than its teacher has. | [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean) |
| Convolution, slope (LeCun et al. 1989) | A convolution layer is no steeper than the summed sizes of its kernel weights, whatever the size of the image. | [`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean) |
| Convolution, locality (LeCun et al. 1989) | After `L` layers of kernel radius `r`, an output depends only on inputs within `L × r` of it. Squiggles are made locally and shared across positions. | [`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean) |
| Stride and downsampling | Reading every second input is squeezing by two, in the sense of [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean). Each stride doubles the frequency of what the later layers see. | [`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean) |
| Upsampling (Ronneberger et al. 2015) | The mirror of stride: stretching by two halves the frequency. | [`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean) |
| Mixture of experts and gating (Jacobs et al. 1991) | A gate that blends experts adds slope only through how far apart the experts are. Where the experts agree, a gate adds none. | [`Mixtures.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean) |
| Straight-through estimator (Bengio et al. 2013 [@bengio2013straight]) | A hard step such as rounding has slope zero almost everywhere, so no gradient comes back through it. The trick keeps the value of the hard step and borrows the slope of a gentle stand-in. | [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean) |
| Gumbel-softmax (Jang et al. 2017 [@jang2017gumbel]; Maddison et al. 2017 [@maddison2016concrete]) | A softmax at temperature `τ` is a gentle stand-in for picking the top score. As `τ` falls it tends to the pick itself, and its slope grows without limit. | [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean), for the cold softmax. The Gumbel noise is not shown |
| Temperature trades quality for diversity (Ackley et al. 1985; Holtzman et al. 2020 [@holtzman2020degeneration]) | As the temperature falls, the average score of a sample rises and the samples concentrate on the top score. Temperature is the slope of the scores. | [`Temperature.lean`](../../connection-to-the-shape-of-a-network/network-slope/Temperature.lean), [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean) |
| Why image models miscount | A count is a step. A smooth read-out says `k + 1/2` between `k` and `k + 1`, the ideal denoiser blends two examples, and telling counts apart costs slope. This shows the difficulty, not the cause of real errors. | [`Counting.lean`](../../connection-to-similarity-and-counting/counting/Counting.lean) |

### Nearness

| Paper or idea | In squiggly terms | Proof |
|---|---|---|
| The original conjecture | A squigglier line is nearer to the data. | for sines and for any squeezed function: [`SquigglyLineTheorem.lean`](../../the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean), [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean) |
| No free lunch (Wolpert 1996) | Averaged over every labelling of the unseen inputs, no line is nearer than any other. Squiggle helps only when labels vary gently. | [`Perceptron.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean) |
| Perceptron (Rosenblatt 1958; Novikoff 1962) | If the data is at least `γ` from a flat boundary and inside radius `R`, the perceptron makes at most `(R / γ)²` mistakes. Nearness of the data to the boundary sets the number of steps. | [`Perceptron.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean) |
| XOR (Minsky and Papert 1969) | The smallest data that no flat boundary fits. One lift, or one fold, fixes it. | [`Perceptron.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean) |
| XOR by changing the encoding (one input per corner, or one class per corner) | A table lookup is a lift that fits anything. A flat layer with one score per class names the nearest anchor point; it does not compute XOR of it. Two classes with a softmax are still flat. | [`Perceptron.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean) |
| Sphere tracing (Hart 1996) | A step shorter than the distance field cannot reach the line. | [`SignedDistance.lean`](../../connection-to-the-shape-of-a-network/network-slope/SignedDistance.lean) |
| The eikonal equation (classical) | Walking straight to the nearest point of the line, the distance falls by exactly what is walked. So "slope at most one" cannot be improved, for a squiggly line or a flat one. | along that path: [`Eikonal.lean`](../../connection-to-the-shape-of-a-network/the-distance-field/Eikonal.lean) |
| Nearest neighbours (Cover and Hart 1967) | Copying the label of the nearest training input is wrong by at most the slope of the truth times the distance to that input. | [`Neighbours.lean`](../../connection-to-similarity-and-counting/neighbours/Neighbours.lean) |
| k-means and vector quantisation (Lloyd 1982; van den Oord et al. 2017 [@oord2017discrete]) | Each half of a step brings the data nearer to its codes: moving a point to its nearest code, and moving a code to the average of its points. The cost never rises. | [`Neighbours.lean`](../../connection-to-similarity-and-counting/neighbours/Neighbours.lean) |
| Contrastive learning (Chen et al. 2020 [@chen2020simclr]; Radford et al. 2021 [@radford2021clip]) | For vectors of length one, a softmax over cosine similarity is a softmax over squared distance. So the loss scores pairs by nearness upstairs, with the same weights as the ideal denoiser of [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean). | [`Neighbours.lean`](../../connection-to-similarity-and-counting/neighbours/Neighbours.lean) |
| Codebook autoencoders, VQ-VAE (van den Oord et al. 2017 [@oord2017discrete]) | Snapping a code to its nearest codebook entry moves the decoder's output by at most its slope times that distance. The codebook update is a k-means step, and the gradient passes the snap by the straight-through trick. | [`Temperature.lean`](../../connection-to-the-shape-of-a-network/network-slope/Temperature.lean), [`Neighbours.lean`](../../connection-to-similarity-and-counting/neighbours/Neighbours.lean), [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean) |

### Travel

| Paper or idea | In squiggly terms | Proof |
|---|---|---|
| Lazy training (Chizat and Bach 2019) | A bigger model starts no nearer in loss and much nearer in travel. | [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean), [`ExchangeRate.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/ExchangeRate.lean) |
| Double descent (Belkin et al. 2019; Nakkiran et al. 2020) | Travel peaks where the model can just fit. | for travel: [`DoubleDescent.lean`](../../connection-to-double-descent/double-descent/DoubleDescent.lean) |
| Implicit bias (Gunasekar et al. 2017; Soudry et al. 2018 [@soudry2018implicit]) | Gradient descent takes the least travel. | [`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean) |
| Gradient descent happens in a tiny subspace (Gur-Ari et al. 2018 [@gurari2018tiny]) | Training travels only along the features of the data. | [`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean) |
| Weight decay, early stopping (Krogh and Hertz 1992 [@krogh1991decay]) | A floor on travel: directions weaker than the floor are not learned. | [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean) |
| Dropout (Srivastava et al. 2014) | The same floor, set by the dropout rate. | [`Dropout.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean) |
| Loss along a line (Goodfellow et al. 2015 [@goodfellow2015explaining]) | From the start to the fit in a straight line, the loss only falls. | for linear models: [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean) |
| Mode connectivity (Garipov et al. 2018 [@garipov2018loss]; Draxler et al. 2018 [@draxler2018essentially]) | No hill on the straight path between two fits. | for linear models: [`ModeConnectivity.lean`](../../connection-to-ensembles-and-diffusion/averaging/ModeConnectivity.lean) |
| Flat minima (Keskar et al. 2017 [@keskar2017large]; Dinh et al. 2017 [@dinh2017sharp]) | Rescaling changes flatness and travel and leaves the line alone. | [`Reparam.lean`](../../connection-to-regularisation-losses-and-games/symmetry/Reparam.lean) |
| Normalisation (Ioffe and Szegedy 2015; Ba et al. 2016 [@ba2016layer]) | Weights that feed a normalisation can be rescaled freely, so the gradient is at right angles to them and each step makes them longer. Their size stops setting the slope. | [`Symmetry.lean`](../../connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean), [`SkipAndNorm.lean`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean) |
| RMSNorm and pre-norm (Zhang and Sennrich 2019 [@zhang2019rmsnorm]; Xiong et al. 2020 [@xiong2020layer]) | Dividing by the root mean square alone already makes the weights before it free to rescale, so the gradient is at right angles to them. Normalising inside the branch leaves the skip path untouched. | [`RmsNorm.lean`](../../connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean) |
| Adam (Kingma and Ba 2015 [@kingma2015adam]) | Adam travels the same distance per step along a strong direction and a weak one. It removes the "strong first" clock of spectral bias, so squiggles are fitted sooner. | with no memory: [`StepRules.lean`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean) |
| AdamW (Loshchilov and Hutter 2019 [@loshchilov2019decoupled]) | Weight decay applied outside Adam's rescaling shrinks every weight at the same rate. Applied inside it, the shrink is rescaled away with the gradient. So only the outside form is a floor on travel. | with no memory: [`AdamW.lean`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean) |
| Gradient clipping (Pascanu et al. 2013 [@pascanu2013difficulty]) | A cap on travel per step. | [`StepRules.lean`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean) |
| Low-rank adaptation, intrinsic dimension (Li et al. 2018 [@li2018intrinsic]; Hu et al. 2021) | Training only some directions never shortens the travel. | [`StepRules.lean`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean) |
| Quantisation (Courbariaux et al. 2015 and after) | Moving the weights by a rounding error moves each output by at most that error times the stretch of the lift. | [`StepRules.lean`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean) |
| Relabelling neurons (Entezari et al. 2022 [@entezari2022role]) | Shuffling the hidden units gives the same line at a different place in weight space. Travel is to the nearest copy. | [`Symmetry.lean`](../../connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean). No hill after shuffling: **out of reach** |
| Deep linear networks (Saxe et al. 2014 [@saxe2014exact]; Arora et al. 2018 [@arora2018optimization]) | For two weights multiplied, training keeps `a² − b²` almost fixed, so the slope is shared between the layers. | [`Symmetry.lean`](../../connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean) |
| Linear scaling rule (Goyal et al. 2017 [@goyal2017accurate]) | Two small steps are one big step, up to a term through the kernel. | [`BatchSize.lean`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/BatchSize.lean) |
| Scaling laws (Kaplan et al. 2020 [@kaplan2020scaling]; Hoffmann et al. 2022 [@hoffmann2022chinchilla]) | The best split of a budget balances the two terms of the loss. | [`ComputeBudget.lean`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/ComputeBudget.lean) |
| Lottery ticket (Frankle and Carbin 2019 [@frankle2019lottery]) | Pruning subtracts a kernel: slower and farther. | for a fixed kernel: [`Pruning.lean`](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Pruning.lean) |
| Fine-tuning and transfer | Gradient descent from pretrained weights reaches the fit nearest to them. | [`LeastAction.lean`](../../fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean) |
| Momentum (Polyak 1964; Sutskever et al. 2013 [@sutskever2013momentum]) | With momentum `β` a direction is stable up to strength `2 (1 + β) / η`, not `2 / η`. Momentum moves the edge of stability. | [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean), for where the edge is |
| Learning-rate schedules and warmup (Goyal et al. 2017 [@goyal2017accurate]; Loshchilov and Hutter 2017) | With a step size that changes, what is left of the error in a direction is the product of the factors `1 − η_t λ`. Warmup keeps the first factors of the sharp directions below one in size. | [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean) |
| Stochastic gradient descent (Robbins and Monro 1951) | A step on a random example is the full step on average. | [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean) |
| Federated averaging (McMahan et al. 2017 [@mcmahan2017federated]) | Averaging the weights after one local step each is one step on all the data. | [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean), for one local step |
| Lasso, the penalty on summed sizes (Tibshirani 1996) | Weight decay shrinks a weak direction. This penalty sets it to exactly zero: a direction weaker than the penalty is not travelled at all. | [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean), for one weight |
| Stochastic depth (Huang et al. 2016) | Dropping a branch at random is, on average, the branch at part strength. The same floor as dropout, on whole layers. | [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean) |
| Variational autoencoders (Kingma and Welling 2014 [@kingma2014variational]) | The penalty on the code is half its squared travel from the origin plus a term in its width. It is zero only for a code that ignores the input. | [`Mixtures.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean), from the closed form of the penalty |
| Random features are nearly at right angles, on average | Two random directions in `d` dimensions have expected squared overlap `1 / d`. This is the on-average form of the fact that makes travel fall with size. | [`OnAverage.lean`](../../connection-to-ensembles-and-diffusion/mixing/OnAverage.lean) |

### The kernel and the lift

| Paper or idea | In squiggly terms | Proof |
|---|---|---|
| Kernel trick, support vector machines (Boser, Guyon and Vapnik 1992) | Squiggly below is flat above. | [`Lift.lean`](../../connection-to-the-shape-of-a-network/the-lift/Lift.lean) |
| Radial basis functions (Broomhead and Lowe 1988 [@broomhead1988multivariable]) | A kernel that depends only on the distance between two inputs. A bump of width `σ` is the unit bump squeezed by `1 / σ`, so it has slope at most `1 / σ`: the width is the frequency of the theorem. Narrow bumps fit any labels. | [`RadialBasis.lean`](../../connection-to-the-shape-of-a-network/the-lift/RadialBasis.lean) |
| Neural tangent kernel (Jacot et al. 2018 [@jacot2018ntk]) | For training, a model is its kernel. | for a fixed kernel: [`Kernel.lean`](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean) |
| Spectral bias (Rahaman et al. 2019 [@rahaman2019spectral]) | Gentle directions of the kernel are learned first. | [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean) |
| Edge of stability (Cohen et al. 2021 [@cohen2021edge]) | A direction is stable up to strength `2 / η`. | [`EdgeOfStability.lean`](../../fundamentals-classification/cross-entropy/EdgeOfStability.lean) |
| Fourier features and NeRF (Tancik et al. 2020 [@tancik2020fourier]; Mildenhall et al. 2020 [@mildenhall2020nerf]) | A Fourier lift of frequency `w` stretches distances by exactly up to `w`. That stretch is where the fine detail comes from. | [`FourierLift.lean`](../../connection-to-the-shape-of-a-network/the-lift/FourierLift.lean) |
| Position signals (Vaswani et al. 2017 [@vaswani2017attention]; Su et al. 2021 [@su2021roformer]) | The same lift applied to position. Moving along the sequence is a fixed turn, so the kernel of two positions depends only on how far apart they are. | [`FourierLift.lean`](../../connection-to-the-shape-of-a-network/the-lift/FourierLift.lean) |
| Convolution (LeCun et al. 1989) | A kernel that depends only on how far apart two inputs are gives the same line when the data is shifted. | [`FourierLift.lean`](../../connection-to-the-shape-of-a-network/the-lift/FourierLift.lean) |
| Platonic representations (Huh et al. 2024 [@huh2024platonic]) | Same kernel, same learner. | [`SameKernel.lean`](../../connection-to-similarity-and-counting/same-kernel/SameKernel.lean) |
| Catastrophic forgetting (Kirkpatrick et al. 2017 [@kirkpatrick2017overcoming]) | A new task moves an old one through the kernel between them. | [`Forgetting.lean`](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/Forgetting.lean) |
| Benign overfitting (Bartlett et al. 2020 [@bartlett2020benign]) | Junk directions of the kernel swallow the noise. | for one junk direction: [`BenignOverfitting.lean`](../../fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean) |
| Rethinking generalisation (Zhang et al. 2017 [@zhang2017rethinking]) | A lift into `m` dimensions fits any labels on `m` points. | [`Capacity.lean`](../../connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean) |
| In-context learning (von Oswald et al. 2023 [@vonoswald2023transformers]) | One attention head scoring by the kernel is one step of travel on the prompt. | [`Attention.lean`](../../fundamentals-attention/attention/Attention.lean) |
| The condition number sets the speed of gradient descent | The best single step size is `2 / (strongest + weakest)`. With it the slowest direction shrinks by `(κ − 1) / (κ + 1)` a step, where `κ` is strongest over weakest. | [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean) |
| Sinusoidal positions, all frequencies together (Vaswani et al. 2017 [@vaswani2017attention]) | With many frequencies the overlap of two positions is a sum of cosines of the gap between them. It still depends only on the gap, and it is largest at gap zero. | [`Positions.lean`](../../connection-to-the-shape-of-a-network/the-lift/Positions.lean) |
| Rotary positions (Su et al. 2021 [@su2021roformer]) | Turn the query and the key by angles set by their positions. The score then depends on the two positions only through the gap, and no vector changes length. | [`Positions.lean`](../../connection-to-the-shape-of-a-network/the-lift/Positions.lean), for one pair of coordinates |
| Relative position bias (Shaw et al. 2018 [@shaw2018relative]; Raffel et al. 2020 [@raffel2019t5]) | Add to each score a number that depends only on the gap. Shifting the whole sequence then changes no attention weight. | [`Positions.lean`](../../connection-to-the-shape-of-a-network/the-lift/Positions.lean) |
| Learned position table (Devlin et al. 2019; Radford et al. 2019 [@radford2019language]) | One free vector per position is a lookup: a lift that can give any position anything. It ties no two positions together and says nothing about a position it has not seen. | [`Positions.lean`](../../connection-to-the-shape-of-a-network/the-lift/Positions.lean) |
| Softmax bottleneck (Yang et al. 2018 [@yang2018softmax]) | With `d` hidden numbers the table of scores over contexts and words has rank at most `d`. A lift that small cannot give every next-word distribution. | [`Mixtures.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean), for the table of scores |
| Policy gradient (Williams 1992) | The push on the scores is the action taken minus the prediction, times the reward. That is the cross-entropy push, so the same kernel carries it. | [`PolicyGradient.lean`](../../fundamentals-classification/classification/PolicyGradient.lean), for one step |
| Random Fourier features (Rahimi and Recht 2007) | Average the Fourier-lift kernel over frequencies drawn from a bell curve and the result is the Gaussian bump. The Fourier lift and the radial basis kernel are one thing. | [`RandomFourier.lean`](../../connection-to-the-shape-of-a-network/the-lift/RandomFourier.lean) |

### Folds

| Paper or idea | In squiggly terms | Proof |
|---|---|---|
| ReLU and depth (Nair and Hinton 2010 [@nair2010rectified]; Telgarsky 2016 [@telgarsky2016benefits]) | `L` folds make `2^L` pieces and pass within `1 / 2^L` of every point. | [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`TentCloser.lean`](../../connection-to-the-wind-tunnel/folds/TentCloser.lean), [`DepthSeparation.lean`](../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean) |
| Recurrent networks (Elman 1990) | A recurrent network run for `T` steps is `T` layers with the same weights. The tent layer repeated `T` times already turns `2^T − 1` times, so time buys squiggle exactly as depth does. | [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean) uses one layer repeated |
| Universal approximation (Cybenko 1989) | Units needed go as slope over error. | in one dimension: [`UniversalApproximation.lean`](../../connection-to-the-wind-tunnel/folds/UniversalApproximation.lean) |
| Initialisation (Glorot and Bengio 2010; He et al. 2015 [@he2015delving]) | A fold keeps half the squared size of a signal that is as often negative as positive. That is the factor two in He initialisation. | [`Gain.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Gain.lean) |
| Residual networks (He et al. 2016 [@he2016deep]) | A skip is a bypass: nothing is fully blocked. | for plates: [`SkipAndNorm.lean`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean) |
| Dying ReLU | Dead stays dead. | [`MarkovChains.lean`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean) |
| Information bottleneck (Shwartz-Ziv and Tishby 2017) | A fold merges inputs and merged stays merged. | [`Bottleneck.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Bottleneck.lean), [`CodeLength.lean`](../../fundamentals-batches-small-steps-and-budgets/compute-budget/CodeLength.lean) |
| Neural ODEs (Chen et al. 2018 [@chen2018neural]) | Many small turns lose almost nothing. | [`SmallSteps.lean`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/SmallSteps.lean) |
| Kolmogorov–Arnold networks (Liu et al. 2024) | A learnable curve on an edge is a few folds: a node is within `2 × total slope / n` of a ReLU layer with `n` pieces per edge. | [`KolmogorovArnold.lean`](../../fundamentals-depth-against-width/depth-against-width/KolmogorovArnold.lean) |

### Averages

| Paper or idea | In squiggly terms | Proof |
|---|---|---|
| Attention (Vaswani et al. 2017 [@vaswani2017attention]) | A weighted average. It cannot spread the tokens, so it cannot add squiggle. | [`Attention.lean`](../../fundamentals-attention/attention/Attention.lean) |
| Memory networks and neural Turing machines (Graves et al. 2014 [@graves2014turing]; Weston et al. 2015 [@weston2014memory]) | Reading memory by content is an attention head over the memory slots, so what is read is an average of what is stored. | [`Attention.lean`](../../fundamentals-attention/attention/Attention.lean) |
| Attention loses rank with depth (Dong et al. 2021 [@dong2021attention]) | With scores at most `B` in size, each layer of attention alone shrinks the spread of the tokens by `1 − exp(−2B)`. | for number-valued tokens: [`AttentionRate.lean`](../../fundamentals-attention/attention/AttentionRate.lean) |
| Ensembles (Krogh and Vedelsby 1995; Lakshminarayanan et al. 2017 [@lakshminarayanan2017ensembles]) | The average of several lines is no steeper than the steepest, and its squared error is the average error minus the spread of the lines. | [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean) |
| Model soups and weight averaging (Izmailov et al. 2018 [@izmailov2018averaging]; Wortsman et al. 2022 [@wortsman2022soups]) | For a model linear in its weights, averaging weights is averaging lines. | [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean) |
| Diffusion models (Ho et al. 2020 [@ho2020denoising]; Song et al. 2021) | The best denoiser is an attention head over the training set: a weighted average of the clean examples. So it never leaves the region the examples span. | [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean) |
| Bias and variance (Geman et al. 1992) | The noise an average removes is the variance. | [`BiasVariance.lean`](../../connection-to-double-descent/noise-on-double-descent/BiasVariance.lean) |
| Neural collapse (Papyan et al. 2020 [@papyan2020prevalence]) | Class averages can be no farther apart than a simplex. | [`NeuralCollapse.lean`](../../connection-to-the-shape-of-a-network/the-landscape/NeuralCollapse.lean) |
| Hopfield networks (Hopfield 1982; Ramsauer et al. 2021 [@ramsauer2021hopfield]) | A stored pattern is a resting point: each update lowers an energy, so the state settles and cannot wander. In the modern form the update is an attention head over the stored patterns, so it is the ideal denoiser of [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean). | [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean), for the modern update |
| Graph networks blur their nodes with depth (Kipf and Welling 2017 [@kipf2017gcn]; Li et al. 2018 [@li2018deeper]) | A message-passing layer is an average over neighbours, so the spread of the nodes shrinks at a geometric rate. | [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean), when every weight has a floor |
| The diffusion noising schedule (Ho et al. 2020 [@ho2020denoising]) | Each noising step blends the signal with fresh noise so the total variance stays fixed while the signal's share shrinks geometrically. | [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean) |
| The actor-critic baseline (Sutton and Barto 1998) | Subtracting a baseline from the reward leaves the average push unchanged. | [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean) |
| Data augmentation and invariance | Averaging a model over a set of moves that keep distances gives a model that ignores those moves and is no steeper. | [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean) |
| Classifier-free guidance (Ho and Salimans 2022) | Guidance is the one step of a diffusion sampler that is not an average: its weights are `1 + w` and `−w`. It moves `1 + w` times as far as the plain step, and can leave the region the examples span. | [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean) |
| Squared error fits the mean, absolute error the median | The loss chooses which average the line goes through. | [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean) for the mean, [`OnAverage.lean`](../../connection-to-ensembles-and-diffusion/mixing/OnAverage.lean) for the median |

## Our contributions

Nothing new: this page is an index of results proved on other pages, by topic and by paper.

## Bibliography

- [@bartlett2017spectrally]
- [@goodfellow2015explaining]
- [@shamir2021dimpled]
- [@goodfellow2014generative]
- [@arjovsky2017principled]
- [@guo2017calibration]
- [@park2019deepsdf]
- [@he2016deep]
- [@soudry2018implicit]
- [@garipov2018loss]
- [@draxler2018essentially]
- [@keskar2017large]
- [@dinh2017sharp]
- [@ba2016layer]
- [@xiong2020layer]
- [@pascanu2013difficulty]
- [@entezari2022role]
- [@saxe2014exact]
- [@arora2018optimization]
- [@goyal2017accurate]
- [@kaplan2020scaling]
- [@hoffmann2022chinchilla]
- [@frankle2019lottery]
- [@jacot2018ntk]
- [@rahaman2019spectral]
- [@cohen2021edge]
- [@tancik2020fourier]
- [@mildenhall2020nerf]
- [@vaswani2017attention]
- [@su2021roformer]
- [@huh2024platonic]
- [@kirkpatrick2017overcoming]
- [@bartlett2020benign]
- [@zhang2017rethinking]
- [@vonoswald2023transformers]
- [@shaw2018relative]
- [@telgarsky2016benefits]
- [@he2015delving]
- [@dong2021attention]
- [@lakshminarayanan2017ensembles]
- [@izmailov2018averaging]
- [@wortsman2022soups]
- [@ho2020denoising]
- [@papyan2020prevalence]
- [@tsipras2019robustness]
- [@szegedy2014intriguing]
- [@holtzman2020degeneration]
- [@szegedy2016rethinking]
- [@nair2010rectified]
- [@maas2013rectifier]
- [@madry2018towards]
- [@zhang2017mixup]
- [@hinton2015distilling]
- [@jang2017gumbel]
- [@maddison2016concrete]
- [@oord2017discrete]
- [@chen2020simclr]
- [@radford2021clip]
- [@gurari2018tiny]
- [@zhang2019rmsnorm]
- [@kingma2015adam]
- [@loshchilov2019decoupled]
- [@li2018intrinsic]
- [@sutskever2013momentum]
- [@mcmahan2017federated]
- [@kingma2014variational]
- [@broomhead1988multivariable]
- [@raffel2019t5]
- [@radford2019language]
- [@yang2018softmax]
- [@chen2018neural]
- [@graves2014turing]
- [@weston2014memory]
- [@ramsauer2021hopfield]
- [@kipf2017gcn]
- [@li2018deeper]
- [@bengio2013straight]
- [@krogh1991decay]
