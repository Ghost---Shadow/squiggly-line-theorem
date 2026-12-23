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
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model, or is asked of its trained form in another row.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | For the sine waves, at any fitted weights: the surface repeats with period 2 in each input, so for a data point whose label is one of its values, the nearest distance is at least the vertical error over `√(1 + (squeeze × slope limit)²)` and at most the period over the squeeze (`a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` and `a_surface_that_repeats_in_both_inputs_takes_each_of_its_values_within_one_period`, [`SqueezedColumn.lean`](../../the-squiggly-line-theorem/any-function/SqueezedColumn.lean)). The squeeze multiplies both inputs. For a label that the surface does not take, only the lower bound holds. |
| Vanishes | open | the page does not measure the nearest distance. |
| Flat | open | the loss at the start is not measured here. |
| Warp | open | not studied here. |
| Learns faster | open | the page measures the distance the weights travel to a fit, not the number of steps. |
| Double descent | measured | test error and travel both peak where the number of parameters equals the number of training points (121), for sine waves and tent waves, medians of 50 data sets on one seed. `DoubleDescentShape.lean` proves the shape of the weakest strength, not the test error. |
| Robustness | proved | a slope limit for any fit: a model linear in features moves by at most the sum of weight size times feature slope (`a_model_linear_in_features_with_slope_limits_moves_at_most_the_weighted_slopes`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)), and the features here are products of waves (`a_product_of_sines_moves_at_most_the_frequency_times_the_total_change`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). The limit grows with the weights, which are largest at the wall. |
| Spectral bias | argued | the read-out is linear in its weights, so strong directions are learned first: a stronger direction has a smaller share of its error left after any number of steps (`strong_directions_first`, [spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md)). Whether the strong directions of this model are its low frequencies depends on the sizes of its features and on where the points are, and is not shown here. |
| Benign overfitting | open | whether a fit to the noisy labels far past the threshold costs nothing is not settled for this model. [Fitting the noise without paying](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) proves it when the spare features have the same strength in every direction, which is not shown for these features. |
| Depth separation | n/a | The model has one layer, so there is no depth to compare with width. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has no stack of layers to skip or to normalise. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | proved | The read-out is linear in its weights over fixed features, so with a decay on the weights less decay gives a longer fit and a loss at least as flat (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). No run with weight decay is measured here. |
| Flat minima | proved | The read-out is linear in its weights, and the curvature of its loss along a move is `‖predict move‖² + decay × ‖move‖²`. Less decay is flatter and farther (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). A rescaling of the weights changes the curvature and no output, so the units of the weights have to be fixed first (`flatter_is_farther`). |
| Pruning | proved | At a fit, deleting one weight raises the training loss by its square times what one unit of it costs (`deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). The cost on new inputs is not part of the statement. |
| Forgetting | proved | for the sine features: the four cos and sin products of a pair of frequencies give every point the same total feature size, so later training can move the output at every point equally far: every point is equally steadfast (`egg_carton_sine_and_cosine_products_make_every_point_equally_steadfast`, [stubborn and steadfast](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md)). That page also shows that products of tent waves do not tie. No second task is trained on this page. |
| Edge of stability | proved | With weight decay above zero, gradient descent converges to the fit from every start exactly when the learning rate times the sharpness is under 2 along every eigendirection (`gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). Without decay, the same threshold holds pattern by pattern (`stable_exactly_below_two_over_strength`). The fits of this page are computed without steps. |
| Same kernel | proved | The model is linear in its weights, and `same_kernel_gives_same_training_path` holds for every such model: two of them with the same kernel and the same start error have the same errors at every step. Which other features give this kernel is not worked out on this page. |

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

## Our contributions

Two failed predictions on this page are original; double descent itself is known.

- **Negative result.** With two inputs, the prediction that sine waves scaled by 1/j times 1/k end at a test error of 0.05 or less failed: it was 0.109, and a later run to a million parameters levelled off near 0.095. **failed**.
- **Negative result.** The prediction that sine waves scaled by 1/(j+k) end worse than the product scaling and rise again failed in the first run (0.100, with a best of 0.099). A run to a million parameters, predicted before it ran, then showed the rise. **failed**.
- **New measurement.** With 121 noisy points on the egg carton, test error and travel peak at 121 parameters for sine and tent waves, and the best model is below the peak (0.087 at 25 parameters). Medians of 50 data sets, one seed. **measured**.
- **Known.** Double descent of least squares at the interpolation threshold (Belkin and others, 2019).
