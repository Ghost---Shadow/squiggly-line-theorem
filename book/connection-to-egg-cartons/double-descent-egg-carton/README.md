# Double descent for the egg carton

**The model on this page** is the egg carton: see
[the chapter “The egg carton”, the egg carton](../the-egg-carton/README.md) and its page,
[the squiggly line theorem for a surface](../the-egg-carton/README.md). The one-input version of this experiment is
[`connection-to-double-descent/double-descent/README.md`](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md).

**In the repository:** the pictures and numbers come from
[`double_descent_egg_carton.ipynb`](double_descent_egg_carton.ipynb).

> With two inputs the peak is still where the model has as many parameters as training points. In these runs
> the best model is a small one, below the peak. Sine waves and tent waves behave alike.

## The model

A feature is a wave across times a wave up, `wave_j(x) × wave_k(y)`, where `wave_0` is the constant 1. The
other waves are either **sines** (`cos(jπx)` and `sin(jπx)`) or **tents**, triangle waves with the same zeros,
peaks and troughs, which are sums of ReLUs. With `j` and `k` up to `K` there are `(2K+1)²` features. For sine
waves the four cos and sin products of one pair `(j, k)` can make an egg-carton term at any two phases, so
training their weights trains the phases. The output is linear in the weights.

The target is the egg carton `0.8 sin(1.5πx) sin(1.5πy)`. There are 121 training points with noise 0.2.

**What the Lean covers.** The theorems of
[`DoubleDescentShape.lean`](DoubleDescentShape.lean) are stated for any
features, so the shape of the weakest strength (**proved**: it falls until the model has as many features as
points and rises after) holds for sines and tents alike. Nothing new was written in Lean, and no theorem
there is about test error.

## Test error and travel

Three ways to scale the term `(j, k)`: height 1; `1/(j+k)`, which gives every term about the same slope; and
`1/j × 1/k`, the one-input rule applied once across and once up.

![Sine waves: test error and travel against the number of parameters, from 9 to 4225, for the three scalings. All rise to a sharp peak at 121 parameters, as many as the training points, and then fall.](double-descent-egg-carton.png)

![Tent waves: the same two graphs. All three scalings again peak at 121 parameters and then fall.](double-descent-egg-carton-tents.png)

Test error (**measured**, medians of 50 data sets, one seed). Predicting zero everywhere gives 0.16.

| parameters | sines, height 1 | sines, `1/(j+k)` | sines, `1/j × 1/k` | tents, height 1 | tents, `1/(j+k)` | tents, `1/j × 1/k` |
|---|---|---|---|---|---|---|
| 25 | **0.087** | **0.087** | **0.087** | **0.087** | **0.087** | **0.087** |
| 81 | 0.39 | 0.39 | 0.39 | 0.44 | 0.44 | 0.44 |
| 121 | 10800 | 10800 | 10800 | 2060 | 2060 | 2060 |
| 441 | 0.17 | 0.15 | 0.28 | 0.18 | 0.16 | 0.30 |
| 4225 | 0.16 | 0.10 | 0.11 | 0.16 | 0.11 | 0.12 |

Below the peak the three scalings agree, because scaling a feature does not change a least-squares fit.

**Is it worth going past the peak? Not here.** The 25-parameter model has error 0.087, and no model past the
peak gets below 0.099. A later run with up to a million parameters (below) did not get below
0.087 either: its best is 0.095, a median over 10 data sets.

## The code

Illustrative, shortened to frequencies 1 and 2 and to the cosine of each pair. The pictures use frequencies up
to 32 and both phases.

**Shared:** only the output layer is trained.

```python
import math, torch
from torch.nn.functional import relu

w = torch.linalg.pinv(hidden(x_train, y_train)) @ z_train   # train the output layer only
z = hidden(x, y) @ w                                        # x, y: (N, 1)
```

**The waves, as sines:**

```python
def waves(t):
    # frequency: the number in front of pi
    # phase: none here, a sine of the same frequency would be the shifted copy
    w1 = torch.cos(1 * math.pi * t)
    w2 = torch.cos(2 * math.pi * t)
    return w1, w2
```

**The waves, as tents:**

```python
def waves(t):
    # phase: the shift inside each ReLU says where it turns
    h1 = relu(t + 1)       # turns at -1
    h2 = relu(t)           # turns at  0
    h3 = relu(t + 0.5)     # turns at -0.5
    h4 = relu(t - 0.5)     # turns at  0.5

    # frequency: more turns, closer together, make more wiggles
    w1 = -1 + 2*h1 - 4*h2                   # frequency 1
    w2 =  1 - 4*h1 + 8*h3 - 8*h2 + 8*h4     # frequency 2
    return w1, w2
```

Each `hidden` below works with either `waves`. They differ only in the **amplitude** of each term.

## Every term at height 1

![Three surfaces in 3D with the training points as dots: the true egg carton, and the fits with sine waves and tent waves at height 1, both flat sheets with a thin spike at each training point.](double-descent-egg-carton-flat.png)

```python
def hidden(x, y):
    a1, a2 = waves(x)                       # across
    b1, b2 = waves(y)                       # up

    # amplitude: every term has height 1
    return torch.cat([torch.ones_like(x),
                      a1, a2, b1, b2,                   # one wave only
                      a1*b1, a1*b2, a2*b1, a2*b2],      # a wave across times a wave up
                     dim=1)
```

The fit is a spike at each point and nearly zero between them.

## Every term the same slope

![Three surfaces in 3D: the true egg carton, and the fits with sine waves and tent waves scaled by 1/(j+k), both low, soft versions of its bumps and dips with small peaks at the training points.](double-descent-egg-carton-slope.png)

```python
def hidden(x, y):
    a1, a2 = waves(x)
    b1, b2 = waves(y)

    # amplitude: term (j, k) has height 1/(j+k)
    return torch.cat([torch.ones_like(x),
                      a1, a2/2, b1, b2/2,
                      a1*b1/2, a1*b2/3, a2*b1/3, a2*b2/4],
                     dim=1)
```

Both draw a faint copy of the checkerboard, with a thin peak at each point.

## Each wave scaled on its own

![Three surfaces in 3D: the true egg carton, and the fits with sine waves and tent waves scaled by 1/j times 1/k, both with taller bumps and dips, creased along the two axes.](double-descent-egg-carton-product.png)

```python
def hidden(x, y):
    a1, a2 = waves(x)
    b1, b2 = waves(y)

    # amplitude: wave j has height 1/j, across and up separately
    a2, b2 = a2/2, b2/2
    return torch.cat([torch.ones_like(x),
                      a1, a2, b1, b2,
                      a1*b1, a1*b2, a2*b1, a2*b2],
                     dim=1)
```

Both draw taller bumps and dips than that, and a rougher surface, with ridges along the two axes.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, and about two questions
the theorem does not ask: does the model learn faster, and does it show double descent. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the page trains nothing.

| Claim | Status | Why |
|---|---|---|
| Squeezed | argued | a sum of cos and sin products is an egg carton with some amplitudes and phases, so `every_egg_carton_has_bounded_slope` gives its slope limit; the page does not instantiate it. |
| Vanishes | open | the page does not measure the nearest distance. |
| Flat | open | the loss at the start is not measured here. |
| Warp | open | not studied here. |
| Learns faster | open | the page measures the distance the weights travel to a fit, not the number of steps. |
| Double descent | measured | test error and travel both peak where the number of parameters equals the number of training points (121), for sine waves and tent waves, medians of 50 data sets on one seed. `DoubleDescentShape.lean` proves the shape of the weakest strength, not the test error. |
| Robustness | argued | the slope tax: a squeezed model is nearer to a label only by being steeper, so a small change of the input can move its output by the slope limit times the change. Read this way the sandwich is the robustness cost of squeezing; [the dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) says it for networks. |
| Spectral bias | open | not studied on this page: whether the model learns its low frequencies before its high ones ([spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) does it for a fixed kernel). |

## Habits of training (TODO)

The table "If you train models" in the [README](../../../README.md#if-you-train-models) lists habits of practitioners, and each has a page of the book. Each is a column of the variants table, and for this page it is **open** unless the row says otherwise. TODO: for each, state whether it holds for the model of this page, with a result or a reason:

- TODO: **Benign overfitting**: a fit to noisy labels does no harm to new inputs, for this model? ([page](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md))
- TODO: **Depth separation**: depth gives turns that width cannot match, for this model? ([page](../../fundamentals-depth-against-width/depth-against-width/README.md))
- TODO: **Skip and norm**: skips and normalisation keep the signal alive in a deep model, for this model? ([page](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md))
- TODO: **Weight decay**: weight decay and early stopping raise a floor under every direction, for this model? ([page](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md))
- TODO: **Flat minima**: what flatness means for this model, for this model? ([page](../../connection-to-regularisation-losses-and-games/flat-minima/README.md))
- TODO: **Pruning**: how many weights can be dropped, for this model? ([page](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md))
- TODO: **Forgetting**: how far fine-tuning moves what was learned, for this model? ([page](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md))
- TODO: **Edge of stability**: the largest stable step size, for this model? ([page](../../connection-to-how-training-works/edge-of-stability/README.md))
- TODO: **Same kernel**: models with the same kernel predict alike, for this model? ([page](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md))

## The predictions

Written in the notebook before each run. The tent run came after the sine results were seen.

| prediction | result |
|---|---|
| sines: all three scalings peak at 121 parameters | held |
| sines: height 1 ends at 0.144 or more | held: 0.157 |
| sines: `1/j × 1/k` ends at 0.05 or less | **failed**: 0.109 |
| sines: `1/(j+k)` ends worse than `1/j × 1/k`, and rises again | **failed**: 0.100, with its best 0.099 |
| tents: all three peak at 121 | held |
| tents: height 1 ends at 0.144 or more | held: 0.158 |
| tents: the other two end within 25% of the sine values | held: 0.107 and 0.121 |
| tents: the best model below the peak beats the best past it, for all three | held |

### Why the two sine predictions failed

**`1/(j+k)` did not rise again because the run stopped too early.** The guess was that the sum of the squared
heights, `1/(j+k)²` over all pairs, grows without end, so each point's own bump keeps getting thinner. It does
grow, but only like the logarithm of the largest frequency. A further run went to a million parameters, with
its predictions written first (**measured**, medians of the first 10 data sets):

| parameters | `1/(j+k)`: sum of squared heights | test error | `1/j × 1/k`: sum of squared heights | test error |
|---|---|---|---|---|
| 4225 | 6.98 | 0.096 | 6.83 | 0.105 |
| 16641 | 7.68 | 0.099 | 6.91 | 0.097 |
| 66049 | 8.38 | 0.103 | 6.95 | 0.096 |
| 263169 | 9.07 | 0.107 | 6.98 | 0.095 |
| 1050625 | 9.77 | 0.111 | 6.99 | 0.095 |

So `1/(j+k)` does turn back up, and ends worse than `1/j × 1/k`, as guessed, but only beyond the sizes of the
first run.

**`1/j × 1/k` will not reach 0.05.** Its sum of squared heights converges, so past a few thousand parameters
the fit hardly changes, and it levels off near 0.095. The guess of 0.05 was carried over from one input and was
wrong. That 121 points cover a square much more thinly than 20 cover a line is a likely reason, **not
tested**.
