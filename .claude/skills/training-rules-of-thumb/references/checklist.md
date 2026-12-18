# Rules of thumb: a checklist for a training run

> Each rule has three parts: what practitioners say, what the model of this book says about
> it, and the page to read. Tick a rule when your run follows it, or when you have a reason
> not to.

**Work in progress.** The book these rules come from is still being written (early access).
Rules will be added, reworded and withdrawn as pages change, as predictions fail and as
statements labelled argued are proved or refuted. This copy is of 18 Dec 2026. Check the
label of a rule (proved, measured, argued, recalled) before relying on it.

**For whom.** A practitioner, or an AI agent, who is about to start a training run or is
looking at one that went wrong. No proof has to be read to use the list.

**Formulas.** The settings that can be computed from other settings are on
[the formulas page](formulas.md): one factor that most of the checklist's formulas come
from, and one function that takes every setting and returns the derived ones.

**In the repository:** the page that goes the other way, from each page of the book to its
rules, is [the inverted index](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/rules-of-thumb/inverted-index/README.md). It is made by
[`scripts/rules_of_thumb.py`](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/scripts/rules_of_thumb.py), which also checks that every
page of the book has been read for rules.

## How to read a rule

- **Practice** is the tribal knowledge: what people do, and the reason usually given.
- **Model** is what this book's model says. The model is small: mostly a model that is
  linear in its weights, trained by gradient descent on squared error, and a few simple
  layers. Each statement carries its label:
  - **proved**: checked by the Lean proof checker, for the model named;
  - **measured**: a number from a notebook in this repository, often one run;
  - **argued**: reasoning from proved facts, not itself proved;
  - **recalled**: from the literature, not checked here.
- **Verdict** compares the two:
  - *agrees*: the model gives the same advice;
  - *sharpens*: the same advice, with a number or a condition;
  - *limits*: the advice holds only in some cases, and the model says which;
  - *disagrees*: the model says otherwise;
  - *new*: the model says something that has no common saying.
- **Read** is the page to go back to.

A rule that is **proved** is proved for the book's model, not for your network. Treat
it as a strong hint about a real network, and treat **argued** and **measured** as weaker
hints.

**For an agent.** Go through the groups that apply to the run in order. For each rule, tick
it, or write one line on why the run departs from it. Do not quote a rule as "proved"
without the words "for a model linear in its weights" or whatever model the rule names.

## Formulas

Most formulas in the rules below are one formula, solved for different unknowns. Something
is multiplied by a factor at every repeat, so what is left after $n$ repeats is

$$\text{left} \;=\; \rho^{\,n}, \qquad \rho_k \;=\; 1-\eta\,(s_k+\mu) \ \text{ for training}$$

with $\eta$ the learning rate, $\mu$ the weight decay and $s_k$ the strength of pattern $k$.
Ask for $\lvert\rho\rvert < 1$ and you get the largest learning rate (rule O1). Ask how many
repeats until little is left and you get the clock of a pattern, $1/(\eta s)$ (rule O10).
With a gate or a gain in place of $\rho$ you get the rules on memory and depth.

The share of a pattern that training has learned is $f_k = \frac{s_k}{s_k+\mu}(1-\rho_k^{\,t})$,
and the expected error is the signal still missing plus the noise let in:

$$\text{expected error} \;=\; \sum_k \Bigl[(1-f_k)^2\,a_k^2 \;+\; f_k^2\,\sigma^2\Bigr]$$

Every formula, the table that turns one setting into another, and the Python for a
calculator are on their own page: **[Formulas](formulas.md)**.

## 1. Data and labels

- [ ] **D1. Where the target is steep, plan for more data.**
  - **Practice:** more data is better.
  - **Model:** the error of a nearest-neighbour prediction is at most the slope of the truth
    times the distance to the nearest example. To halve the bound, halve that distance.
    **Proved.**
  - **Verdict:** sharpens. The amount of data needed is set by slope times spacing.
  - **Read:** [40. Neighbours](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/neighbours/README.md), [nearness in use](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/nearness-in-use/README.md), [3. Slope](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/slope/README.md)
- [ ] **D2. Write down the assumption that makes new inputs predictable.**
  - **Practice:** there is no free lunch.
  - **Model:** over all possible labellings, every guess at an unseen input is right half the
    time. A squigglier model helps only when nearby inputs have nearby labels. **Proved.**
  - **Verdict:** agrees, and names the assumption: the truth has a bounded slope.
  - **Read:** [26. The perceptron, XOR and no free lunch](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md), [the perceptron note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
- [ ] **D3. Expect the examples near the boundary to be the slow ones.**
  - **Practice:** hard examples take longest.
  - **Model:** a perceptron makes at most `(radius / margin)²` mistakes. The number of
    parameters does not appear. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [26. The perceptron, XOR and no free lunch](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md)
- [ ] **D4. With a few wild labels, use absolute error.**
  - **Practice:** robust losses for outliers.
  - **Model:** squared error is least at the mean of the labels, absolute error at their
    median, and a few wild labels do not move a median. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [38. Mixing](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/mixing/README.md), [the mixing note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [ ] **D5. Lift the input when the target is squiggly, and choose the top frequency on purpose.**
  - **Practice:** Fourier features, position encodings and radial basis functions help a
    network fit detail.
  - **Model:** a point is on the squiggly line exactly when its lift is on a flat plane, so a
    flat model above does the work. The Fourier lift stretches distances by at most its
    frequency, and a bump network is no steeper than its heights over its width. So the top
    frequency, or the narrowest bump, sets the slope you allow. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [11. The lift](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/the-lift/README.md), [the kernel trick](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/kernel-trick/README.md), [the Fourier lift](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/fourier-lift/README.md), [radial basis functions](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/radial-basis/README.md)
- [ ] **D6. When a flat boundary fails, add one lifted feature or one fold.**
  - **Practice:** XOR needs a hidden layer.
  - **Model:** no flat boundary splits XOR. One product feature or one fold does. An encoding
    that seems to avoid the hidden layer hides a lift. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [26. The perceptron, XOR and no free lunch](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md), [the perceptron note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)

## 2. How big a model

- [ ] **S1. Keep away from "as many parameters as training points".**
  - **Practice:** test error peaks at the interpolation threshold (double descent).
  - **Model:** whatever the features and the points, the hardest pattern in the labels is
    hardest exactly at the threshold. The peak is set by the inputs and the features before a
    label is seen. **Proved** for a model linear in its weights.
  - **Verdict:** sharpens. The place of the peak needs no labels. The labels decide how much
    it hurts.
  - **Read:** [61. Double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent/README.md), [10. The kernel](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/why-networks-obey-it/the-kernel/README.md), [double descent as the travel peak](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
- [ ] **S2. With fixed data, go well past the threshold or stay well under it.**
  - **Practice:** make the model much larger than the data set.
  - **Model:** past the threshold, more features never move the fit further away
    (**proved**). The supporting page's own rule of thumb is about three parameters for each
    number to fit; it is a rule of thumb, not a theorem.
  - **Verdict:** agrees.
  - **Read:** [how to split a compute budget](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-batches-small-steps-and-budgets/compute-budget/README.md), [double descent as the travel peak](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md), [34. Capacity and compression](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/capacity-and-compression/README.md)
- [ ] **S3. With data to spare, grow the model and the data together.**
  - **Practice:** the Chinchilla rule.
  - **Model:** for a loss with a model term and a data term, both with power one, the loss
    under a fixed budget is smallest when the two terms are equal: for four times the
    compute, double each (**proved** for that loss). The fitted powers 0.34 and 0.28 are
    **recalled**.
  - **Verdict:** agrees. It does not conflict with S2: both keep away from the peak, one from
    above and one from below.
  - **Read:** [22. Batches, small steps and budgets](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md), [how to split a compute budget](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)
- [ ] **S4. Choose the side of the peak by how noisy the labels are.**
  - **Practice:** older advice says a small model generalises; newer advice says bigger is
    always better.
  - **Model:** on each side the expected test error is a straight line in the noise variance.
    The model with the smaller clean error wins at low noise, the one that amplifies noise
    less wins at high noise, and the lines cross at one noise level (**proved**). Both orders
    occur in the repository's runs (**measured**). In the Gaussian-features model it also
    depends on where the signal sits: a target that fits in half as many features as there
    are points is learned better by the small model than by any large one, and a signal
    spread over more features than points is worth a large model exactly when the signal per
    feature is above the noise per spare feature (**proved** from a recalled formula that
    held in 4000 simulated draws).
  - **Verdict:** limits both sayings. Neither side wins always.
  - **Read:** [the two sides of the peak](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent-sides/README.md), [61. Double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent/README.md)
- [ ] **S5. Under the peak, the best model is well short of the peak.**
  - **Practice:** pick the size at the bottom of the validation curve.
  - **Model:** the best small model is where the next feature removes as much clean error as
    the noise it lets in. When the unexplained part falls like `1 / p^b`, that is about
    `b / (b + 1)` of the number of training points: half for a target with a jump and one
    input (**proved** in a stated model), about a third for the repository's waves
    (**measured**). Noise moves it lower.
  - **Verdict:** sharpens.
  - **Read:** [the two sides of the peak](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent-sides/README.md), [61. Double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent/README.md)
- [ ] **S6. Make the fast features small.**
  - **Practice:** scale or initialise so that high frequencies start small.
  - **Model:** a sum of waves is no steeper than the sum of amplitude times frequency, so the
    slope stays bounded only when the amplitudes fall faster than the frequencies rise
    (**proved**). Past the peak, waves of height 1 ended at a higher test error than waves
    scaled by `1/k`, for sines and for tent waves, with one input and with two
    (**measured**; two of the predictions about the two-input scalings failed and are
    reported on the page). Plain ReLU hinges did worst (**measured**).
  - **Verdict:** sharpens.
  - **Read:** [51. Sums of waves and fractal curves](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-surfaces-and-waves/the-wave-series/README.md), [is a Fourier series a fractal](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-surfaces-and-waves/fourier-fractal/README.md), [tent waves and hinges](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-wind-tunnel/relu-tent-families/README.md), [double descent for the egg carton](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-egg-cartons/double-descent-egg-carton/README.md), [double descent as the travel peak](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
- [ ] **S7. Do not expect a bigger model to start with a lower loss.**
  - **Practice:** bigger models train more easily, so they must start closer.
  - **Model:** a squigglier random curve is nearer to the data, and its loss is no better:
    the loss reads one input at a time and cannot see nearness (**proved**). With standard
    initialisation the expected squared error at the start has no width in it (**proved**
    for one hidden layer). What grows with size is how short the trip to a fit is: far past
    the threshold the travel falls like one over the square root of the parameter count
    (**measured**).
  - **Verdict:** disagrees with "starts closer in loss"; agrees with "trains more easily".
  - **Read:** [1. Two distances](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/two-distances/README.md), [5. What the loss cannot see](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/the-blind-loss/README.md), [6. The theorem for sines](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/the-sine/README.md), [7. The theorem for any function](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/any-function/README.md), [9. Travel](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/why-networks-obey-it/travel/README.md), [what adding parameters changes](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-travel/fourier-parameters/README.md), [the theorem without the sines](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-the-theorem/general-theorem/README.md), [once the phase matches](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-the-theorem/phase-matching/README.md), [a loss that measures travel](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-travel/travel-loss/README.md), [50. The egg carton](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-egg-cartons/the-egg-carton/README.md), [the egg carton with no dominant term](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-egg-cartons/hyper-egg-carton-reach/README.md), [the resolution](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-folds/RESOLUTION/README.md)
- [ ] **S8. Count one parameter for each arbitrary label you must store.**
  - **Practice:** a model with `m` weights memorises about `m` things.
  - **Model:** a model linear in `m` weights fits arbitrary labels on at most `m` points.
    Depth buys pattern, not storage. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [34. Capacity and compression](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [storage capacity](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/capacity/README.md)
- [ ] **S9. Count the squiggles the target needs before choosing depth or width.**
  - **Practice:** deep networks are more expressive than wide ones.
  - **Model:** one ReLU layer of `K` units makes at most `K + 1` squiggles, one unit each. A
    stack doubles them with each layer. A one-layer network needs about
    `slope_limit / tolerance` units, and at least `2^L` units to follow `L` stacked folds.
    One sine makes any number of squiggles and pays in the size of its frequency.
    **Proved**; that real data needs depth is open.
  - **Verdict:** sharpens.
  - **Read:** [8. Folds](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-wind-tunnel/folds/README.md), [32. Depth against width](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-depth-against-width/depth-against-width/README.md), [squiggles per parameter](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md), [the Fourier and ReLU bridge](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md), [49. Parity is a zigzag](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-famous-problems/parity-is-a-zigzag/README.md), [features of a ReLU layer](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-wind-tunnel/relu-rank/README.md)
- [ ] **S10. If you fit noisy labels exactly, have many spare features.**
  - **Practice:** interpolating noise is often harmless in a very large model.
  - **Model:** spare features take over the noise, and the damage at a new input is at most
    `1 / junk_strength` (**proved**). It needs the spare features of a new input to be
    unrelated to those of the training inputs (**recalled**). Spare features act like weight
    decay (**proved**).
  - **Verdict:** limits. Harmless only with enough unrelated spare features.
  - **Read:** [44. Benign overfitting](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/benign-overfitting/README.md), [the benign overfitting note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md), [16. New inputs](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/new-inputs/README.md)

## 3. Architecture and initialisation

- [ ] **A1. Initialise for a gain of one per layer.**
  - **Practice:** He or Glorot initialisation.
  - **Model:** below a gain of one the signal dies exponentially with depth, above one it
    grows without limit, and the gradient comes back through the same product
    (**proved**). He initialisation is that choice for ReLU layers (**recalled**).
  - **Verdict:** agrees.
  - **Read:** [30. Signals through depth](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-signals-through-depth/signals-through-depth/README.md), [28. The slope of a network](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md)
- [ ] **A2. Set the last bias to zero before comparing the starting loss across widths.**
  - **Practice:** none common.
  - **Model:** PyTorch's default last-layer bias adds `1 / (3 × width)` to the starting
    error: 0.50 at width 4 against 0.41 at width 1024. With that bias at zero the five
    widths agree. **Measured.**
  - **Verdict:** new.
  - **Read:** [5. What the loss cannot see](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/the-blind-loss/README.md)
- [ ] **A3. For depth, use skip connections and normalisation together.**
  - **Practice:** residual blocks with a norm layer.
  - **Model:** a layer with a bypass never loses the signal but lets it grow. A layer with an
    amplifier keeps the size but cannot recover what a crossed layer killed. Together they
    keep the signal alive at a fixed size. A stack of gentle residual layers stays gentle
    however deep, and many small turns lose less than one big turn (**proved**). That this
    is why designers chose both is a reading (**argued**).
  - **Verdict:** agrees.
  - **Read:** [31. Skips and normalisation](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-skips-and-normalisation/skips-and-normalisation/README.md), [skips and norms as polarizers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-skips-and-normalisation/skip-and-norm/README.md), [12. Layers as polarizers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-exotic-hardware-light-and-rubber/polarizers/README.md), [the wind tunnel](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md), [14. Three ways to combine slope](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/combining-slope/README.md)
- [ ] **A4. At depth, prefer pre-norm.**
  - **Practice:** pre-norm transformers train more easily.
  - **Model:** a pre-norm branch adds what it always added and the skip path carries the
    scale through; post-norm resets the size at every block (**proved**). That this is the
    reason for the easier training is **recalled**.
  - **Verdict:** agrees.
  - **Read:** [24. Symmetry](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/symmetry/README.md), [symmetries](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
- [ ] **A5. Where units die, use a leaky ReLU.**
  - **Practice:** leaky ReLU against the dying-ReLU problem.
  - **Model:** a layer has no memory: two inputs merged by a layer stay merged, and a dead
    state stays dead. A leaky ReLU with a positive leak merges no two inputs. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [12. Layers as polarizers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-exotic-hardware-light-and-rubber/polarizers/README.md), [30. Signals through depth](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-signals-through-depth/signals-through-depth/README.md)
- [ ] **A6. Where the target needs products, use a gated layer.**
  - **Practice:** SwiGLU in transformer blocks.
  - **Model:** one gated unit multiplies two readings, which a one-layer ReLU network needs
    more and more units for. The price is slope: a product is steeper where its inputs are
    large, so the slope bound grows with the size of the input box (**proved**). The
    reported advantage of SwiGLU at equal parameters is **recalled** and is not explained
    here.
  - **Verdict:** agrees, and adds the price.
  - **Read:** [53. Gated layers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-gated-layers/gated-layers/README.md)
- [ ] **A7. Use convolution for local patterns, and count what each stride costs.**
  - **Practice:** convolutional networks; downsample, then upsample.
  - **Model:** the slope a convolution can add is bounded by a few numbers that do not grow
    with the length of the signal, and a pattern is made from a window of the input. Each
    stride doubles the slope, and so the frequency, that later layers see (**proved**).
  - **Verdict:** sharpens.
  - **Read:** [33. Convolution](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-convolution/convolution/README.md), [convolution, stride and upsampling](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-convolution/convolution-stride-and-upsampling/README.md)
- [ ] **A8. Do not make the layer before the scores narrower than the table you want.**
  - **Practice:** the softmax bottleneck.
  - **Model:** the table of scores of a last layer with `hidden_count` hidden numbers has
    rank at most `hidden_count`. A layer squeezed to `k` places keeps at most `k` things
    apart. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [34. Capacity and compression](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [the information bottleneck by counting](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/information-bottleneck/README.md)
- [ ] **A9. Do not expect an averaging layer to add detail.**
  - **Practice:** attention-only and deep graph networks over-smooth.
  - **Model:** stacking multiplies slope, averaging never raises it, and a skip adds one. An
    average never leaves the region its inputs span. Squiggle comes only from pieces that are
    steep or that fold. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [14. Three ways to combine slope](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/combining-slope/README.md), [15. Averages](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/averages/README.md), [38. Mixing](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/mixing/README.md), [a chain of Markov chains](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-the-kernel/chain-of-markov-chains/README.md), [insights](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/insights/README.md)
- [ ] **A10. Do not ask an average to count.**
  - **Practice:** image models draw six fingers.
  - **Model:** between two counts an average gives a value that is neither; telling two close
    images apart sharply takes a large slope; a local layer does not see the whole picture.
    Three separate reasons. **Proved** for the model.
  - **Verdict:** agrees, and says why.
  - **Read:** [41. Counting](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/counting/README.md), [the counting note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/counting-six-fingers/README.md)
- [ ] **A11. Hold the slope down where robustness matters.**
  - **Practice:** spectral normalisation, weight decay, adversarial training.
  - **Model:** a network is no steeper than the product of its layers' slopes. A function can
    be gentle where the data lives and steep off it, and the distance to the nearest
    adversarial example is about the vertical error divided by the slope across the data
    (**proved**). Two models with the same loss on every data set can differ without limit in
    how fragile they are.
  - **Verdict:** sharpens. The loss cannot see fragility; measure it apart.
  - **Read:** [28. The slope of a network](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md), [how steep a network can be](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/network-slope/README.md), [46. The dimpled manifold](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md), [the dimpled manifold note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/dimpled-manifold/README.md)
- [ ] **A12. For a shape, learn the distance field and step by its value.**
  - **Practice:** signed distance functions and sphere tracing.
  - **Model:** the distance field of any curve has slope at most one, however squiggly the
    curve. The safe step is as long as the field. When only the height above the curve is
    known, dividing it by `√(1 + slope_limit²)` is safe. **Proved.**
  - **Verdict:** agrees, with the factor.
  - **Read:** [29. The distance field](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/the-distance-field/README.md), [signed distance functions](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/signed-distance/README.md), [4. Nearness](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/nearness/README.md)
- [ ] **A13. Loop a layer only when the work is one step repeated.**
  - **Practice:** weight-tied and looped networks save parameters.
  - **Model:** a loop is a stack with tied weights. A loop that folds doubles the squiggles
    and the slope with each pass. A loop that shrinks takes a fixed factor off the distance
    to its answer with each pass. A loop of attention alone merges the tokens, and mixing the
    input back in keeps them apart. **Proved**, with numbers **measured**.
  - **Verdict:** sharpens.
  - **Read:** [looped transformers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/looped-transformers/README.md)
- [ ] **A14. Treat frequency, bump width, stride and temperature as one dial.**
  - **Practice:** each is tuned as its own setting.
  - **Model:** squeezing a function by a factor multiplies its slope by that factor and
    divides its distance to the data by it. A higher frequency, a narrower bump, a larger
    stride and a lower temperature are all that squeeze. **Proved.**
  - **Verdict:** new.
  - **Read:** [7. The theorem for any function](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/any-function/README.md), [insights](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/insights/README.md), [radial basis functions](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/radial-basis/README.md)

## 4. Learning rate, batch and optimiser

- [ ] **O1. Keep the learning rate times the sharpness below 2.**
  - **Practice:** there is a largest stable learning rate.
  - **Model:** a direction of strength `s` shrinks when `learning_rate × s` is below 2, holds
    at 2 and grows past it. With momentum `m` the edge is at `2 × (1 + m)`. **Proved** for a
    model linear in its weights. Why real training survives at the edge is not explained.
  - **Verdict:** sharpens.
  - **Read:** [19. The largest step](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-how-training-works/the-largest-step/README.md), [the edge of stability](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-how-training-works/edge-of-stability/README.md), [13. One factor, again and again](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/one-factor/README.md)
- [ ] **O2. If training is slow, look at how uneven the strengths are.**
  - **Practice:** badly conditioned problems train slowly; normalise the inputs.
  - **Model:** the best single step is `2 / (weakest + strongest)`, and it shrinks the slowest
    direction by `(strongest − weakest) / (strongest + weakest)` per step. No step size does
    better. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [19. The largest step](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-how-training-works/the-largest-step/README.md)
- [ ] **O3. Warm up, and change things in small steps.**
  - **Practice:** learning-rate warm-up; curricula.
  - **Model:** under a schedule the error left is the product of the step factors, and a step
    too large for a direction makes it grow (**proved**). When the cost of a step grows as
    the square of its size, `N` small steps cost `1 / N` of one big one (**proved**). That
    this is why warm-up works is **argued**.
  - **Verdict:** agrees.
  - **Read:** [19. The largest step](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-how-training-works/the-largest-step/README.md), [many small steps](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-batches-small-steps-and-budgets/small-steps/README.md), [22. Batches, small steps and budgets](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md)
- [ ] **O4. Double the batch and the learning rate together only while the rate is small.**
  - **Practice:** the linear scaling rule.
  - **Model:** two small steps on two batches equal one big step on both, minus a term of
    size `learning_rate²`. So the rule holds while that term is small, and it stops at the
    edge of O1. **Proved.**
  - **Verdict:** limits.
  - **Read:** [22. Batches, small steps and budgets](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md), [batch size and learning rate](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-batches-small-steps-and-budgets/batch-size/README.md)
- [ ] **O5. With Adam, use AdamW, not an L2 penalty in the loss.**
  - **Practice:** AdamW replaced Adam with L2.
  - **Model:** a decay put inside Adam's rescaling is divided away with everything else. Only
    decay applied outside keeps a fixed strength. **Proved** for Adam with no memory.
  - **Verdict:** agrees.
  - **Read:** [23. Adam, AdamW and clipping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/step-rules/README.md)
- [ ] **O6. Expect Adam to fit the weak directions, and the noise in them, sooner.**
  - **Practice:** Adam trains fast and sometimes generalises worse than SGD.
  - **Model:** with no memory an Adam step is the sign of the gradient, so a gap closes by
    `learning_rate` per step whatever the strength (**proved**). Gradient descent makes weak
    directions wait. That Adam removes the wait, and so the protection of early stopping, is
    **argued**.
  - **Verdict:** agrees.
  - **Read:** [23. Adam, AdamW and clipping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md)
- [ ] **O7. Clip the gradient where one bad step is costly, and count the cost in steps.**
  - **Practice:** gradient clipping for recurrent and unstable models.
  - **Model:** with clipping, a fit at distance `gap` cannot be reached in fewer than
    `gap / (learning_rate × limit)` steps. **Proved.**
  - **Verdict:** agrees, with the cost.
  - **Read:** [23. Adam, AdamW and clipping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/step-rules/README.md)
- [ ] **O8. Do not compare models by sharpness alone.**
  - **Practice:** flat minima generalise better.
  - **Model:** rescaling the weights by `c` keeps every output, makes the loss flatter by
    `c²` and the fit farther by `c`. Flatness means nothing until the units of the weights
    are fixed. **Proved.**
  - **Verdict:** limits.
  - **Read:** [24. Symmetry](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/symmetry/README.md), [flat minima](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/flat-minima/README.md)
- [ ] **O9. On weights that feed a normalisation, read weight decay as a step-size control.**
  - **Practice:** weight decay on normalised layers still matters.
  - **Model:** for a loss that ignores the scale of the weights, the gradient is at right
    angles to the weights, so a step only makes them longer (**proved**). Their size is then
    not slope. That decay there sets the effective step is **argued**.
  - **Verdict:** sharpens.
  - **Read:** [24. Symmetry](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/symmetry/README.md), [symmetries](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
- [ ] **O10. Expect the coarse pattern first, and do not read a plateau as the end.**
  - **Practice:** networks learn simple things first; some generalise long after they fit
    (grokking).
  - **Model:** each direction of the error has its own clock, about
    `1 / (learning_rate × strength)` steps. A strong direction is learned first, none can be
    hurried, and every direction with some strength is learned in the end (**proved**). That
    grokking is a weak direction's long clock is **argued**.
  - **Verdict:** sharpens.
  - **Read:** [18. Strong directions first](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-strong-directions-first/strong-directions-first/README.md), [spectral bias](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-strong-directions-first/spectral-bias/README.md), [13. One factor, again and again](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/one-factor/README.md)
- [ ] **O11. Choose the starting weights knowing that training ends at the fit nearest to them.**
  - **Practice:** gradient descent has an implicit bias.
  - **Model:** if gradient descent arrives at a fit, no other fit is nearer to where it
    started, and the function it ends with stays as close as possible to the starting one.
    **Proved** for a model linear in its weights.
  - **Verdict:** sharpens. The bias is exact here: least travel from the start.
  - **Read:** [17. The shortest trip](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-the-shortest-trip/the-shortest-trip/README.md), [the path of least action](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-the-shortest-trip/least-action/README.md)
- [ ] **O12. When training inside a subspace, expect a longer trip.**
  - **Practice:** low-rank adapters train a small part of the weights.
  - **Model:** confining the weights to a subspace never shortens the distance to a fit.
    **Proved.**
  - **Verdict:** agrees, with the direction of the cost.
  - **Read:** [23. Adam, AdamW and clipping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/step-rules/README.md)

## 5. Regularisation

- [ ] **R1. Use weight decay or early stopping as one tool with two handles.**
  - **Practice:** both are used, often together, as if they were separate.
  - **Model:** both put a floor under the strength of every pattern. Stopping after `t` steps
    leaves no more of the error, in every direction, than weight decay of strength
    `1 / (learning_rate × t)` (**proved**). At the matched setting early stopping left less
    in 26 of 30 directions (**measured**).
  - **Verdict:** sharpens. Alike, and not equal.
  - **Read:** [20. Weight decay and early stopping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
- [ ] **R2. Set the regulariser between the strength of the signal and of the noise.**
  - **Practice:** regularise more and you underfit, less and you overfit.
  - **Model:** the expected squared error at a new input is bias squared plus variance. A
    floor under every strength raises the first and lowers the second: a pattern weaker than
    the floor is not learned, a stronger one almost as before. **Proved.**
  - **Verdict:** sharpens. The dial is the floor.
  - **Read:** [43. Bias and variance](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-bias-and-variance/bias-and-variance/README.md), [bias and variance, and what the dial is](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-bias-and-variance/bias-variance/README.md), [20. Weight decay and early stopping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
- [ ] **R3. Count dropout as weight decay.**
  - **Practice:** dropout is its own regulariser.
  - **Model:** under dropout the expected squared error is the plain squared error plus the
    variance of the mask times the sum of the squared shares of the features. That is a
    weight decay whose rate is set by the dropout rate and the size of the features.
    **Proved** for squared error.
  - **Verdict:** sharpens. Tune the two together, not as two unrelated settings.
  - **Read:** [21. Dropout, noise and other regularisers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md), [dropout is weight decay](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-dropout-noise-and-other-regularisers/dropout/README.md)
- [ ] **R4. With hard labels, give the loss a floor.**
  - **Practice:** label smoothing; classifiers get overconfident when trained long.
  - **Model:** for a sure label no finite score is best, so the loss asks for more slope for
    ever. For a label strictly between zero and one a finite best score exists (**proved**).
    That early stopping and weight decay do the same job here is **argued**.
  - **Verdict:** agrees.
  - **Read:** [25. Classification](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-classification/classification/README.md), [cross-entropy](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-classification/cross-entropy/README.md), [insights](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/insights/README.md)
- [ ] **R5. Read input noise as smoothing, and know its charge.**
  - **Practice:** adding noise to the input gives a smoother model.
  - **Model:** for squared error and a curve with a slope limit, noise of spread `σ` is the
    loss of the curve smoothed by heat for time `σ² / 2`, plus at most `slope_limit² × σ²`.
    Heat removes fast waves first. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [52. Heat](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-heat-and-smoothing/heat/README.md), [heat and the squiggly line](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-heat-and-smoothing/heat-equation/README.md), [21. Dropout, noise and other regularisers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md)
- [ ] **R6. Read mixup, adversarial training and stochastic depth as charges on slope.**
  - **Practice:** three separate tricks.
  - **Model:** a model that fits every blend of two examples is straight between them. The
    worst nudge of size `ε` on each input lowers a linear score by exactly `ε` times the
    summed sizes of the weights. A residual branch kept with chance `q` is, on average, the
    input plus `q` times the branch. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [21. Dropout, noise and other regularisers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md)

## 6. When to stop

- [ ] **T1. Ask two questions apart: has training finished, and should it stop early?**
  - **Practice:** "stop when the loss is flat" is used for both.
  - **Model:** a small gradient says the weights are close to the fully trained ones
    (**proved**, given a floor on the kernel). It does not say the finished model is the one
    to want. Stopping early is about noise.
  - **Verdict:** sharpens.
  - **Read:** [when to stop training](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [20. Weight decay and early stopping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
- [ ] **T2. If the noise level is known, stop when the training residual reaches it.**
  - **Practice:** not widely used in deep learning.
  - **Model:** pattern by pattern this stops at half the best number of steps and costs at
    most twice the best error (**proved**). In the repository's run it cost 1.33 times the
    best (**measured**, one run). The rule is Morozov's discrepancy principle
    (**recalled**).
  - **Verdict:** new to most practitioners; established in inverse problems.
  - **Read:** [when to stop training](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md)
- [ ] **T3. Otherwise set data aside and stop at its lowest error.**
  - **Practice:** early stopping on a validation set.
  - **Model:** the step chosen on held-out data has a true error within twice the estimate's
    error of the best step (**proved**). With 10 of 40 points set aside it was within 1.10
    of the best step of its own run (**measured**).
  - **Verdict:** agrees, with a guarantee.
  - **Read:** [when to stop training](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md)
- [ ] **T4. With noisy labels, do not train to the end unless far past the threshold.**
  - **Practice:** train until the training loss is zero.
  - **Model:** along one pattern the error is the signal still missing plus the noise let in,
    and the best share to learn is signal over signal plus noise (**proved**). Never
    stopping cost 2.44 times the best in the repository's run (**measured**, noise 0.2).
  - **Verdict:** limits.
  - **Read:** [when to stop training](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [20. Weight decay and early stopping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
- [ ] **T5. Trust one stopping step only when the strong patterns carry the signal.**
  - **Practice:** one stopping step for the whole model.
  - **Model:** each pattern reaches its best share at its own step, so one step count is a
    compromise. Its cost is at most the signal not yet learned, plus the noise of the strong
    patterns, plus a small leak from the weak ones (**proved**).
  - **Verdict:** limits.
  - **Read:** [when to stop training](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [18. Strong directions first](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-strong-directions-first/strong-directions-first/README.md)

## 7. Noisy labels and cleaning a data set

- [ ] **N1. Read a high peak as noise times an amplification, not as a broken model.**
  - **Practice:** the peak of double descent is a nuisance to avoid.
  - **Model:** expected test error is the clean error plus the noise variance times one
    number that the inputs fix, the amplification (**proved** for a fit linear in the
    labels). From one data set the height gives the noise variance only within a factor of
    about 30 (**measured**).
  - **Verdict:** new.
  - **Read:** [noise on the double descent curve](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/noise-on-double-descent/README.md), [61. Double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/double-descent/README.md)
- [ ] **N2. Look for wrong labels with a small model and a large one, never one at the threshold.**
  - **Practice:** flag the examples with the largest loss.
  - **Model:** the models on either side of the peak point at suspicious labels. The one at
    the threshold fits everything and points at nothing. **Measured.**
  - **Verdict:** limits. The loss is a useful flag only away from the threshold.
  - **Read:** [denoising a data set with double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/denoising-with-double-descent/README.md)
- [ ] **N3. Recheck a flagged label. Do not delete the point.**
  - **Practice:** drop the high-loss examples.
  - **Model:** a wrong label and a correct label on a sharp part of the curve give the same
    training labels, so no score of the training labels can tell them apart (**proved**). A
    held-out label near the point, a second label of the same input, or an assumed slope
    limit can. The nearest held-out label called a wrong label right in 94% of the data sets
    and a hard sample in 73%, and five nearest labels did worse than one (**measured**, one
    seed). Rechecking 2 flagged labels cut the median test error from 0.113 to 0.074;
    rechecking 2 random ones gave 0.105 (**measured**).
  - **Verdict:** disagrees with deleting.
  - **Read:** [denoising a data set with double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/denoising-with-double-descent/README.md)
- [ ] **N4. Judge a sample by where its pull lands.**
  - **Practice:** influence scores.
  - **Model:** adding a sample helps the other labelled points exactly when more than half
    of the move it causes lands on what was missing there. A wrong label where nothing was
    missing only harms. **Proved.** With a large model a wrong label counted as harmful in 96%
    of the data sets and a correct sample on a sharp part in 19%. The model at the threshold
    counted nearly every sample as harmful, so do not measure harm with it. **Measured**, one seed.
  - **Verdict:** sharpens.
  - **Read:** [denoising a data set with double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/denoising-with-double-descent/README.md)
- [ ] **N5. Do not expect distillation to clean the labels.**
  - **Practice:** a distilled student is sometimes said to denoise its teacher.
  - **Model:** a student is as clean as its teacher, not cleaner, apart from what it is too
    small to copy. That part was small: test error 0.066 for a small student taught at fresh
    inputs, 0.069 for its teacher, 0.092 for the small model trained on the noisy labels.
    Taught at the training inputs, the student is the small model. **Measured**, one model.
  - **Verdict:** limits.
  - **Read:** [denoising a data set with double descent](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/denoising-with-double-descent/README.md)

## 8. Reading results and comparing models

- [ ] **E1. Compare two learners by their kernels before their architectures.**
  - **Practice:** models of different designs end up alike.
  - **Model:** two models with the same kernel and the same start give the same answer at a
    test point after every step, whatever their weights and for any loss. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [42. Same kernel, same predictions](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/same-kernel/README.md), [the same-kernel note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/same-kernel-early-access/README.md), [10. The kernel](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/why-networks-obey-it/the-kernel/README.md)
- [ ] **E2. Ensemble when the members disagree, and expect only the noise to fall.**
  - **Practice:** ensembles help.
  - **Model:** the gain of an average over its members is exactly their disagreement
    (**proved**). Averaging `k` samples divides the noise by `k` and leaves the bias and any
    noise the samples share.
  - **Verdict:** sharpens.
  - **Read:** [37. Ensembles and the ideal denoiser](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md), [averages](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/averaging/README.md), [test-time compute](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/test-time-compute/README.md)
- [ ] **E3. Line the units up before averaging the weights of two networks.**
  - **Practice:** weight averaging and model merging need alignment.
  - **Model:** a model linear in its weights has no hill between two fits. With two weights
    multiplied there is a hill between a fit and its sign-flipped twin, and relabelling units
    plays that part in a real network (**proved** for the small models). That aligned wide
    networks are always joined is open.
  - **Verdict:** agrees.
  - **Read:** [35. The landscape](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/the-landscape/README.md), [mode connectivity](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/mode-connectivity/README.md)
- [ ] **E4. Treat a log-loss below the entropy of the data as a bug.**
  - **Practice:** a result that is too good is a leak.
  - **Model:** no model has an average log-loss below the entropy of the data. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [34. Capacity and compression](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [code length](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/code-length/README.md)
- [ ] **E5. Calibrate with a temperature after training.**
  - **Practice:** temperature scaling.
  - **Model:** dividing the scores by a temperature changes their slope by that factor and
    never changes their order (**proved**). Its use for calibration is **recalled**.
  - **Verdict:** agrees.
  - **Read:** [39. Hard choices and temperature](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/hard-choices-and-temperature/README.md), [how steep a network can be](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/network-slope/README.md)

## 9. Fine-tuning, pruning and distillation

- [ ] **F1. Fine-tune gently.**
  - **Practice:** a small learning rate and few steps, or the model forgets.
  - **Model:** a step on a new task changes the old answers only through the kernel between
    the two tasks. The amount forgotten is at most the size of the old task's features times
    the distance to the nearest fit of the new task. With separate features nothing is
    forgotten. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [45. Pruning and forgetting](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
- [ ] **F2. To see what later training can disturb least, sort by strength.**
  - **Practice:** none common.
  - **Model:** a weight change of length `d` moves the output along a pattern of strength `s`
    by at most `√s × d`, and at a point `i` by at most `√K[i, i] × d` (**proved**). So the
    patterns slowest to learn are the hardest to disturb. As the model grows the set of the
    steadiest points settles when their limits differ (ReLU features) and never settles when
    they tie (random-phase waves) (**proved** and **measured**).
  - **Verdict:** new.
  - **Read:** [stubbornness and steadfastness](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md), [45. Pruning and forgetting](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
- [ ] **F3. Prune the weights that carry no strength in the directions the labels use.**
  - **Practice:** most weights can be pruned (lottery tickets).
  - **Model:** pruning subtracts a kernel, which makes training slower and the fit farther.
    It costs nothing along a direction where the dropped weights had no strength.
    **Proved.**
  - **Verdict:** limits. Pruning has a cost in general; a winning ticket is where the cost is
    zero.
  - **Read:** [45. Pruning and forgetting](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md), [lottery tickets](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-generalisation-and-robustness/lottery-ticket/README.md)
- [ ] **F4. Distil from soft labels.**
  - **Practice:** train a student on the teacher's probabilities.
  - **Model:** against a teacher's soft label the teacher's own score is a best score, so the
    target is finite. A hard label has none. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [21. Dropout, noise and other regularisers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md), [25. Classification](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-classification/classification/README.md)
- [ ] **F5. Distil many steps into one only when each step shrinks distances.**
  - **Practice:** distil a slow multi-step procedure into a fast model.
  - **Model:** the slope limits of the steps multiply. If each step has slope limit `L` below
    one, the error of the distilled step used many times is at most `ε / (1 − L)`. If `L` is
    above one, the curve to learn is `L^k` times as steep and turns more each round, and a
    student of fixed size runs out. **Proved.**
  - **Verdict:** limits.
  - **Read:** [amplification and distillation](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-double-descent/amplification/README.md)
- [ ] **F6. Bound the effect of rounding the weights before you quantise.**
  - **Practice:** quantisation costs a little accuracy.
  - **Model:** rounding the weights by `Δ` moves each output by at most the length of `Δ`
    times the size of the features. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [23. Adam, AdamW and clipping](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-adam-adamw-and-clipping/step-rules/README.md)

## 10. Transformers, long context and prompts

- [ ] **X1. Keep skips and feed-forward layers around attention.**
  - **Practice:** attention alone collapses to rank one.
  - **Model:** attention is a weighted average, so its output lies among its values, and a
    stack of attention alone merges the tokens at a geometric rate that depends only on how
    large the scores may be. **Proved** for a simple case.
  - **Verdict:** agrees, with a rate.
  - **Read:** [36. Attention](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-attention/attention/README.md), [attention: a weighted average](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/fundamentals-attention/attention-one-step-of-training/README.md), [15. Averages](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/averages/README.md)
- [ ] **X2. For a pattern that should hold at any place, score the gap between positions.**
  - **Practice:** relative and rotary position encodings carry over better than absolute
    ones.
  - **Model:** a score that reads only the gap is unchanged by a shift of the whole context
    (**proved**). With sinusoidal positions the score is an egg carton over the two
    positions; with rotary positions it is one wave in the gap (**proved**).
  - **Verdict:** agrees.
  - **Read:** [54. Positions that carry over](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/positions-that-carry-over/README.md), [position embeddings](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-the-shape-of-a-network/position-embeddings/README.md), [60. The egg carton transformer](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-egg-cartons/the-egg-carton-transformer/README.md), [the position-score transformer](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/position-score-transformer/README.md), [five more bounds](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-bounds/README.md)
- [ ] **X3. To go past the trained length, stretch only the slow position clocks.**
  - **Practice:** position interpolation and YaRN.
  - **Model:** stretching the positions puts every gap back inside the trained range. A
    clock that has already turned once within the trained length shows no new phase beyond
    it, so only the slow clocks need the squeeze (**proved**). That leaving the fast ones
    alone works in a trained model is **argued**.
  - **Verdict:** agrees.
  - **Read:** [54. Positions that carry over](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/positions-that-carry-over/README.md), [stretched positions and slow clocks](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-positions/README.md)
- [ ] **X4. Before using sparse attention, count its reach in layers.**
  - **Practice:** windows, dilation and global tokens for long inputs.
  - **Model:** a stack of plain windows reads a fixed number of positions further back per
    layer; doubling gaps double the reach with each layer; a global token puts any two
    positions two layers apart (**proved**). Say which window convention you mean, as the
    numbers differ by one.
  - **Verdict:** sharpens.
  - **Read:** [55. Attending to less](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/attending-to-less/README.md), [five more bounds](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-bounds/README.md)
- [ ] **X5. Before dropping tokens or passages, read off what it costs.**
  - **Practice:** top-k attention, retrieval, reading only the best passages.
  - **Model:** the answer of an average changes by at most the weight of what was left out
    times how far apart the values can be. With bounded scores every token keeps at least
    `exp(−2 × bound) / token_count` of the weight, so with many tokens the dropped share is
    not small unless the scores are spread out. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [57. Putting less in](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/putting-less-in/README.md), [the dropped share and the cache](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context/README.md), [55. Attending to less](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/attending-to-less/README.md)
- [ ] **X6. Use the key-value cache freely; its price is memory.**
  - **Practice:** caching keys and values during generation.
  - **Model:** a token is never read by the tokens before it, so the cache is exact
    (**proved** in the model). It holds one key and one value per token per layer.
  - **Verdict:** agrees.
  - **Read:** [56. Keeping what was computed](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/keeping-what-was-computed/README.md), [the dropped share and the cache](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context/README.md)
- [ ] **X7. Merge stored tokens that have the same value, and add the log of the count.**
  - **Practice:** token merging.
  - **Model:** keys with one score are one key with `log(count)` added to the score and the
    mean value; nothing is lost (**proved**). Moving keys to fewer kept positions costs at
    most a known amount that is small only for the slow position waves (**proved**; the
    measured change was far below the bound).
  - **Verdict:** sharpens.
  - **Read:** [putting less in, and carrying a state](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-state/README.md), [thinning the keys](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/thinned-keys/README.md), [56. Keeping what was computed](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/keeping-what-was-computed/README.md)
- [ ] **X8. Repeat an instruction once or twice, not ten times.**
  - **Practice:** say the important thing again in the prompt.
  - **Model:** a token written `k` times with the same score acts as one token with `log k`
    added to its score, so each further copy adds less. **Proved** in a simplified model.
  - **Verdict:** limits.
  - **Read:** [59. The prompt](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/the-prompt/README.md), [five more bounds](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-bounds/README.md)
- [ ] **X9. To remember over `n` steps in a state, keep the forget gate within about `1 / n` of one.**
  - **Practice:** chrono initialisation; forget-gate bias set high.
  - **Model:** a gate that keeps a share per step leaves that share to the power `n` after
    `n` steps, so to keep 0.37 of a memory the gate must be within about `1 / n` of one
    (**proved** for one gate). That chrono initialisation matches this scale is **argued**.
  - **Verdict:** agrees.
  - **Read:** [58. A state instead of a context](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/a-state-instead-of-a-context/README.md), [putting less in, and carrying a state](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-state/README.md)
- [ ] **X10. A summary is safe only for the questions it keeps the answer to.**
  - **Practice:** summarise or compact a long context.
  - **Model:** nothing is lost for questions that depend only on what the summary keeps.
    For the others the loss is a count of contexts that can no longer be told apart, not a
    small error (**proved**, by counting).
  - **Verdict:** limits.
  - **Read:** [57. Putting less in](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/putting-less-in/README.md), [putting less in, and carrying a state](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-state/README.md)

## 11. Generative models and sampling

- [ ] **G1. In a GAN, hold the critic to slope one.**
  - **Practice:** Wasserstein critics, gradient penalties, spectral normalisation.
  - **Model:** where real and made data do not overlap, the critic's loss asks it to be
    steeper for ever. A critic of slope one reports at most the distance between a real
    sample and a made one. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [27. Two players](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/two-players/README.md), [the GAN game](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/gan-game/README.md)
- [ ] **G2. Expect two players that step together to spiral.**
  - **Practice:** GAN training oscillates.
  - **Model:** in the simplest game, two players stepping together move away from rest by
    the factor `1 + learning_rate²` per step. A smaller rate slows it and does not stop it.
    **Proved.**
  - **Verdict:** agrees.
  - **Read:** [27. Two players](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/two-players/README.md), [the GAN game](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-regularisation-losses-and-games/gan-game/README.md)
- [ ] **G3. Check a diffusion model for copies of its training set.**
  - **Practice:** memorisation in diffusion models.
  - **Model:** the ideal denoiser is a weighted average of the training examples, and at low
    noise it returns copies (**proved**, given Bayes' rule). A model that reached its target
    would only blend what it saw. Why real models do not is open.
  - **Verdict:** agrees.
  - **Read:** [37. Ensembles and the ideal denoiser](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md), [15. Averages](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/a-map/averages/README.md), [averages](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/averaging/README.md)
- [ ] **G4. Use guidance knowing it is the one step that leaves the examples' span.**
  - **Practice:** classifier-free guidance with a scale above one.
  - **Model:** every averaging step stays among its inputs. Guidance extrapolates, so it can
    push past them. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [38. Mixing](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/mixing/README.md), [the mixing note](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [ ] **G5. Use temperature as the one dial between quality and variety.**
  - **Practice:** lower the temperature for safer samples.
  - **Model:** the colder the sampler, the steeper its scores and the closer to a hard
    choice; the order of the choices never changes. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [39. Hard choices and temperature](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
- [ ] **G6. Do not trust a straight-through gradient to point the right way.**
  - **Practice:** straight-through estimators and Gumbel-softmax for discrete choices.
  - **Model:** the trick keeps the value of a step and borrows the slope of a line. The
    proofs say that and no more. A cold softmax is within a stated bound of the hard choice.
    **Proved.**
  - **Verdict:** limits.
  - **Read:** [39. Hard choices and temperature](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)

## 12. Spending more compute on one question

- [ ] **Q1. Vote only when one sample is right more than half the time.**
  - **Practice:** self-consistency; majority vote over samples.
  - **Model:** voting helps exactly when one sample beats a coin. Below that it makes the
    answer worse. **Proved.**
  - **Verdict:** limits.
  - **Read:** [test-time compute](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/test-time-compute/README.md)
- [ ] **Q2. With an exact checker, retry.**
  - **Practice:** generate and verify.
  - **Model:** the chance that all `k` tries fail is `(1 − p)^k`. Questions of mixed
    difficulty fall more slowly than the average chance says. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [test-time compute](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/test-time-compute/README.md)
- [ ] **Q3. For a harder question, add loops or steps, not samples.**
  - **Practice:** think longer.
  - **Model:** samples that are averaged lose noise and keep bias. Loops and steps are the
    only forms that can add squiggles, and a folding loop pays for them in slope, so input
    errors double too. **Proved**; the comparison is **argued**.
  - **Verdict:** sharpens.
  - **Read:** [test-time compute](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/test-time-compute/README.md), [looped transformers](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/looped-transformers/README.md)

## 13. Running the experiment honestly

These come from the mistakes this project made and found.

- [ ] **H1. Write the prediction and the stop rule before the run, and report a failed one as failed.**
  - **Practice:** preregistration, rarely done.
  - **Model:** the first scripts of this project printed conclusions that were written
    before the data. Predictions written first have failed here and are reported on their
    pages.
  - **Verdict:** agrees.
  - **Read:** [the experiment log](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-folds/EXPERIMENT_LOG/README.md), [double descent for the egg carton](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-egg-cartons/double-descent-egg-carton/README.md)
- [ ] **H2. Check that a metric measures what its name says.**
  - **Practice:** sanity-check the metric.
  - **Model:** the project's first "distance" was a count of active neurons, and its power
    law was the fading of the signal through the layers. **Measured**, in the audit.
  - **Verdict:** agrees.
  - **Read:** [the resolution](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-folds/RESOLUTION/README.md)
- [ ] **H3. Size the sampling grid for the steepest curve, and report the vertical error beside any distance.**
  - **Practice:** none common.
  - **Model:** a fixed grid overestimates the distance to a steep curve; a plateau in the
    first results was that artifact. The loss sees only the vertical error (**proved**).
  - **Verdict:** new.
  - **Read:** [the experiment log](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/details-folds/EXPERIMENT_LOG/README.md), [1. Two distances](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/two-distances/README.md), [4. Nearness](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/the-squiggly-line-theorem/nearness/README.md)
- [ ] **H4. Check a recalled name or number against its source.**
  - **Practice:** cite from memory.
  - **Model:** the check of the long-context names against their papers found corrections.
  - **Verdict:** agrees.
  - **Read:** [the recalled names checked](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/connection-to-transformers/long-context-sources/README.md), [the literature survey](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/what-is-not-here/literature-survey/README.md)
- [ ] **H5. Say what kind of connection a claim is.**
  - **Practice:** "X is really Y".
  - **Model:** of 57 pages that connect an idea to the squiggly line, 32 have a statement
    with one of its measures in it and 18 share only the tools. A slope limit is a general
    tool, so it connects to almost anything.
  - **Verdict:** new.
  - **Read:** [an audit of the connections](https://github.com/Ghost---Shadow/squiggly-line-theorem/blob/main/book/what-is-not-here/an-audit-of-the-connections/README.md)
