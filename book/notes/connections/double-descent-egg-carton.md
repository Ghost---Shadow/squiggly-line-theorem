# Double descent for the egg carton

**In the repository:** the pictures and numbers come from
[`double_descent_egg_carton.ipynb`](../../../experiments/connections/double_descent_egg_carton.ipynb). The
model is the one of [chapter 50](../../50-the-egg-carton.md) with its phases trained. The one-input version is
[`double-descent.md`](../networks/double-descent.md).

> With two inputs the peak is still where the model has as many parameters as training points. In this run
> the best model is a small one, below the peak.

## The model

A feature is a wave across times a wave up, `wave_j(x) × wave_k(y)`, where `wave_0` is the constant 1 and
`wave_j` is `cos(jπx)` or `sin(jπx)`. With `j` and `k` up to `K` there are `(2K+1)²` features. The four
cos and sin products of one pair `(j, k)` can make an egg-carton term at any two phases, so training their
weights trains the phases. The output is linear in the weights.

The target is the egg carton `0.8 sin(1.5πx) sin(1.5πy)`. There are 121 training points with noise 0.2.

**What the Lean covers.** The theorems of
[`DoubleDescentShape.lean`](../../../lean/SquigglyLine/Networks/DoubleDescentShape.lean) are stated for any
features, so the shape of the weakest strength (**proved**: it falls until the model has as many features as
points and rises after) holds for these. Nothing new was written in Lean, and no theorem there is about test
error.

## Three ways to scale the terms

| family | height of the term `(j, k)` | the idea |
|---|---|---|
| height 1 | 1 | the blue waves of the one-input page |
| same slope | `1/(j+k)` | the slope of a term grows like `j + k` |
| each wave on its own | `1/j × 1/k` | the one-input rule, once across and once up |

## Test error and travel

![Test error and travel against the number of parameters, from 9 to 4225, for the three families. All three rise to a sharp peak at 121 parameters, as many as the training points, and then fall.](../../figures/double-descent-egg-carton.png)

**Measured** (medians of 50 data sets, one seed):

| parameters | height 1 | same slope | each wave on its own |
|---|---|---|---|
| 25 | **0.087** | **0.087** | **0.087** |
| 81 | 0.39 | 0.39 | 0.39 |
| 121 | 10800 | 10800 | 10800 |
| 441 | 0.17 | 0.15 | 0.28 |
| 1089 | 0.15 | 0.11 | 0.15 |
| 4225 | 0.16 | 0.10 | 0.11 |

Predicting zero everywhere gives 0.16. Below the peak the three columns agree, because scaling a feature does
not change a least-squares fit.

**Is it worth going past the peak? Not here.** The model with 25 parameters has error 0.087, and no model past
the peak gets below 0.099. The best of the large ones is still falling or level at 4225 parameters, so this
says nothing about larger ones.

## What the surfaces look like

![Four heat maps. The true surface is a checkerboard of smooth bumps and dips. The height-1 model with 4225 parameters is blank except for a dot at each training point. The same-slope model shows a faint, soft version of the checkerboard. The model with each wave scaled on its own shows a stronger checkerboard streaked with horizontal and vertical bands.](../../figures/double-descent-egg-carton-surfaces.png)

One data set at 4225 parameters (**measured**).

- **Height 1** is zero almost everywhere, with a spike at each point.
- **Same slope** draws a faint copy of the checkerboard, with a soft blob around each point.
- **Each wave on its own** draws a stronger copy, streaked along the two axes.

## The predictions

Written in the notebook before the run.

| prediction | result |
|---|---|
| all three peak at 121 parameters | held |
| height 1 ends at 0.144 or more | held: 0.157 |
| each wave on its own ends at 0.05 or less | **failed**: 0.109 |
| same slope ends worse than each wave on its own, and rises again | **failed**: 0.100, with its best 0.099 |

The last two were guesses carried over from one input and from what is known about smoothness in two
dimensions. Why they failed is **open**. One thing to try first: the error of the third family was still
falling at 4225 parameters.
