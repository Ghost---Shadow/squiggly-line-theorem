# Insights: what the proofs have in common

**Proofs:** [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean), [`Lift.lean`](../../connection-to-the-shape-of-a-network/the-lift/Lift.lean), [`RadialBasis.lean`](../../connection-to-the-shape-of-a-network/the-lift/RadialBasis.lean), [`RandomFourier.lean`](../../connection-to-the-shape-of-a-network/the-lift/RandomFourier.lean), [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean), [`Attention.lean`](../../fundamentals-attention/attention/Attention.lean), [`AttentionRate.lean`](../../fundamentals-attention/attention/AttentionRate.lean), [`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean), [`Gain.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Gain.lean), [`Mixtures.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean), [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean), [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean), [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean), [`AdamW.lean`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean), [`GanGame.lean`](../../connection-to-regularisation-losses-and-games/two-players/GanGame.lean), [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean), [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean), [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean), [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean).

> **Why it matters.** After many separate proofs it helps to see which ideas do the work again and
> again.
>
> **Where it fits.** An aside that looks back over the proofs. It is not a new step of the argument.

Notes from 14 Nov 2026, written after going through all 81 Lean files of
that date and counting how they use each other. The library has grown since. On
24 Dec 2026 the search tool `scripts/find_theorem.py` reads 277 Lean files with
2834 declarations (2158 theorems, 95 lemmas and 581 definitions, structures and
instances; **measured**). The counts of uses in "Two trees and a thin bridge"
were taken again that day. The other counts and the readings are those of 14
Nov. These are readings of the proofs. None is
a new theorem. Each says which files it is read from.

## 1. One factor, applied again and again

The most common statement in the repository has this shape: one step
multiplies something by a factor, so `n` steps multiply it by the factor to
the power `n`. The proof is always an induction, and there are about 40 of
them. The method is ordinary. What is worth noticing is that the same
one-line step turns up in places that are usually taught as separate
subjects.

| Where | The factor | File |
|---|---|---|
| Gradient descent, one direction | `1 − η λ` | [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean) |
| A learning-rate schedule | the product of `1 − η_t λ` | [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean) |
| Weight decay, AdamW | `1 − η μ` | [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean), [`AdamW.lean`](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean) |
| Diffusion noising | `1 − β` | [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean) |
| Value updates | `γ` | [`Gain.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Gain.lean) |
| LSTM memory | the forget gate | [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean) |
| Sigmoid layers | `1/4` | [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean) |
| Attention alone | `1 − exp(−2B)` | [`AttentionRate.lean`](../../fundamentals-attention/attention/AttentionRate.lean) |
| Graph networks | `1 − n m` | [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean) |
| Two players stepping together | `1 + η²` | [`GanGame.lean`](../../connection-to-regularisation-losses-and-games/two-players/GanGame.lean) |

Training, depth, time and noise are the same calculation. What matters each
time is whether the factor is below one (the thing fades), exactly one (it
is carried), or above one (it blows up). Skips, open gates and
normalisation are all ways to hold the factor at one.

## 2. Three ways to combine slope

- **Stacking multiplies it.** Layers, strides and squeezes
  ([`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean), [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean), [`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean)).
- **Averaging never raises it.** Ensembles, pooling, augmentation
  ([`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean), [`Mixing.lean`](../../connection-to-ensembles-and-diffusion/mixing/Mixing.lean)).
- **A skip adds one.** Residual layers and the LSTM cell ([`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean)).

Every result about architecture in the repository is one of these three. So
squiggle can only come from stacking pieces that are steep or that fold.

## 3. Frequency, width, stride and temperature are one dial

[`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean) is used for the frequency of a sine, for the width of a
bump (as `1 / width`, in [`RadialBasis.lean`](../../connection-to-the-shape-of-a-network/the-lift/RadialBasis.lean)) and for stride
([`Convolution.lean`](../../fundamentals-convolution/convolution/Convolution.lean)). Temperature divides the slope of the scores in the
same way ([`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean)). [`RandomFourier.lean`](../../connection-to-the-shape-of-a-network/the-lift/RandomFourier.lean) shows that the Fourier
lift and the bump are one kernel on average. The trade of the theorem
(closer, steeper by the same factor, no better in loss) applies to all four.

## 4. A loss either stops asking for slope or never does

A hard label has no best score. A soft label has a finite one
([`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean)). That one fact is behind label smoothing,
distillation and mixup ([`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean)), and behind the critic of a
GAN, which is finite where real and made data overlap and unbounded where
they do not ([`GanGame.lean`](../../connection-to-regularisation-losses-and-games/two-players/GanGame.lean)).

## 5. For a linear model, the two kinds of regulariser are one

Regularisers sort into charges on slope (noise on the input, adversarial
training, a slope-one critic) and floors on travel (weight decay, early
stopping, dropout, lasso). The proofs say more. Noise on the input adds
`σ² w²` to the loss ([`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean)), which is exactly weight decay.
For a model linear in both its input and its weights, the weight is the
slope, so the two families are the same. They come apart only in a deep
network. **argued**

## 6. Attention cannot spread tokens, and can still be steep

[`Attention.lean`](../../fundamentals-attention/attention/Attention.lean) proves that attention is an average, so its outputs stay
inside the region its inputs span. [`Mixtures.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean) proves that a gate adds
slope through the spread of what it blends, times how fast the gate
changes. Attention whose scores depend on the input is such a gate. So
attention cannot push tokens apart, but as a function of its input it can
be steep, and it is steepest where the tokens differ most and the scores
change fastest. An earlier line in the wishlist said attention "adds no
turn". That was too strong and has been corrected.

## 7. Two trees and a thin bridge

On 24 Dec 2026 only 334 of the 2834 declarations are used outside the file
they are in (**measured** with the index of the search tool, which finds uses
by name). On 14 Nov it was 130 of 714. Among the ones used most are:

- **Geometry:** the nearest distance and the vertical error (12 and 10
  files), and one theorem, the slope sandwich (18 files; 8 on 14 Nov).
- **Training:** the residual (20 files) and the gradient step (14 files).
- **Classification and notation:** the softmax and the book's name for pi (22
  files each).

On 14 Nov few files used both of the first two groups. [`Lift.lean`](../../connection-to-the-shape-of-a-network/the-lift/Lift.lean) is the main bridge between how squiggly the
line is and how far the weights travel. That bridge is the original
conjecture, and it is the thinnest part of the repository. The theorem for
sines is not used by any other file.

## What the proofs do not contain

Nearly every proof is algebra, with little analysis. Everything hard sits
behind the same assumption: a fixed kernel, or a model linear in its
weights. So what is here is the bookkeeping of deep learning with one piece
missing, which is what happens when the features move. The same piece is
behind most of the rows the wishlist marks as out of reach, among them how
to scale the weights and step sizes with width so that the features do
move (**recollected**: Yang and Hu 2021 [@yang2021feature]).

## Our contributions

Nothing new: this page is a reading of the proofs of the book, and it says itself that none of it is a new theorem.

- **Known.** Repeating a one-step contraction by induction, and the three ways Lipschitz constants combine.
- **Known.** For a model linear in its input and its weights, noise on the input is the same as weight decay.
