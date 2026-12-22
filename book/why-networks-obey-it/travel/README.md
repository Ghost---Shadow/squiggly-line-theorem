# Travel

**In the repository:**
[`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean),
[`ExchangeRate.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/ExchangeRate.lean),
note [`fourier-parameters.md`](../../details-travel/fourier-parameters/README.md).
**You need:** the chapters [Two distances](../../the-squiggly-line-theorem/two-distances/README.md) and [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md).

## The idea

The chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) said a bigger model does not start with a lower loss. The chapters [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) said nearness is a distance to move. This chapter moves to the
place where that distance can be measured: the space of the weights.

Training moves the weights from where they start to somewhere that fits
the data. Call the distance from the start to the nearest weights that
fit every data point the **travel**. The claim of this chapter:

> A bigger model does not start lower. It starts **nearer to a fit**.

## The setting

The proofs are for a model that is **linear in its weights**: the vector
of its outputs on the data is a matrix times the weights. A Fourier
series is like this in its coefficients. A network is like this in its
last layer. In statistics this is plain linear regression on fixed
features.

| Name | Meaning | In Python |
|---|---|---|
| `predict weights` | the model's outputs on the data | `matrix @ weights` |
| `GET_RESIDUAL` | `labels - predict(weights)`: what is left to fit | |
| `GET_TRAVEL` | distance from the start to the nearest fit | |

## Three facts

**1. On the straight path to a fit, the error shrinks in proportion.**

```lean
theorem residual_along_the_path_is_a_share_of_the_start
    (end_weights_fit : predict end_weights = labels)
    (fraction : ℝ) :
    let weights_on_path    := MOVE_ALONG start_weights end_weights fraction
    let residual_on_path   := GET_RESIDUAL predict labels weights_on_path
    let residual_at_start  := GET_RESIDUAL predict labels start_weights
    let remaining_fraction := 1 - fraction  -- the part of the path still ahead
    residual_on_path = remaining_fraction • residual_at_start := by
```

![The residual along the straight path](straight-path.png)

Half way along the path, half the error is gone. So the nearer the fit,
the more error a fixed amount of movement removes
(`budget_of_travel_buys_its_share_of_the_loss`).

**2. More weights never move the nearest fit further away**
(`more_weights_never_move_the_fit_away`). A bigger model can always leave its new weights
alone and do what the smaller one did.

**3. The exchange rate.** Suppose that, seen from the data side, the
features are at right angles to each other and each has squared length
`squared_length`. The repository calls that `HAS_TIGHT_FEATURES`. Then
the travel is known exactly.

```lean
theorem travel_equals_residual_over_root_of_squared_length
    (features_are_tight : HAS_TIGHT_FEATURES predict squared_length)
    (squared_length_pos : 0 < squared_length)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let exchange_rate := √squared_length  -- parameter distance per unit of residual, inverted
    travel = residual_size / exchange_rate := by
```

The error and the travel are one quantity in two units. Adding
parameters changes the rate between them.

## An example you can do by hand

One data point. The model has `m` features, and each equals 1 at that
point, so the prediction is the sum of the weights. The prediction is
off by 1.

The cheapest fix is to add `1 / m` to every weight. The length of that
move is `√(m × (1/m)²)`, which is `1 / √m`. Here `squared_length` is `m`,
and the theorem says the same: travel is `1 / √m`.

With 4 features the travel is 0.5. With 100 it is 0.1. The error at the
start was 1 both times.

![Diagram of the example, a schematic drawn by a script from the chapter's numbers: one data point and 4 or 100 features that each equal 1. Every weight moves from 0 to 1/4 or to 1/100, the prediction (the sum of the weights) goes from 0 to 1, and the length of the move is 0.5 for 4 features and 0.1 for 100.](../../connection-to-the-shape-of-a-network/the-lift/diagram-travel-by-hand.png)

*Diagram of the example above, drawn from its numbers by
`book/connection-to-the-shape-of-a-network/the-lift/diagrams.ipynb`; it is a schematic, not a measurement. Look at the blue bars: the same error of 1 is
fixed by four moves of 0.25 or by a hundred moves of 0.01, and the orange
bar under each, the travel, is five times shorter for the larger model.*

## What the experiment shows

A Fourier series with random coefficients, scaled so the output has the
same spread at every size, fitted to 20 points with random labels.

| parameters | loss at start | travel to a fit | gradient-descent steps |
|---|---|---|---|
| 9 | 0.65 | no fit | never |
| 21 | 0.65 | 448 | 188 000 000 |
| 25 | 0.64 | 35.5 | 79 300 |
| 65 | 0.71 | 1.61 | 166 |
| 129 | 0.66 | 0.48 | 13 |
| 513 | 0.63 | 0.23 | 3 |

The loss at the start is flat, as the chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) says it must be. The travel
falls, and training time falls with it. For this model `squared_length`
is about the number of parameters, so the exchange rate predicts 0.45
and 0.22 for 129 and 513 parameters. Measured: 0.48 and 0.23.

The row with 21 parameters, just enough to fit 20 points, is the worst.
The chapter [The kernel](../the-kernel/README.md) comes back to it.

![Start loss, travel and steps against the number of weights](travel-sweep.png)

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model and its
own dial: a model that is linear in its weights (a Fourier series whose coefficients are trained), made bigger by adding
weights. The rows after the first four are questions the theorem does not ask. The strongest status is **proved** (in
Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted** (measured,
and the prediction failed). **n/a** means the question cannot be asked of this model.

| Claim | Status | Why |
|---|---|---|
| Squeezed | open | This page measures a distance in the space of the weights. It gives no two bounds on the nearest distance from the curve to a data point. |
| Vanishes | open | Not on this page. The note [Fourier parameters](../../details-travel/fourier-parameters/README.md#what-happens-as-parameters-are-added) measures it for the same model: the nearest distance falls from 0.229 at 9 parameters to 0.027 at 129. |
| Flat | measured | The loss at the start is 0.65, 0.65, 0.64, 0.71, 0.66 and 0.63 for 9 to 513 parameters ([what the experiment shows](#what-the-experiment-shows)). The median of 40 seeds stays between 0.89 and 1.02 ([run it yourself](#run-it-yourself)). The page gives the reason by pointing at the chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md). |
| Warp | open | This page moves the weights, not the input. It does not ask whether a small shift of the input fits any target. |
| Learns faster | measured | Gradient descent takes 188 000 000 steps at 21 parameters and 3 at 513, and the travel falls from 448 to 0.23 ([what the experiment shows](#what-the-experiment-shows)). Three parts are proved for any model that is linear in its weights ([three facts](#three-facts)): a move toward a fit removes its share of the error (`budget_of_travel_buys_its_share_of_the_loss`), new weights that start at zero never move the fit away (`more_weights_never_move_the_fit_away`), and with tight features the travel is the residual over `√squared_length` (`travel_equals_residual_over_root_of_squared_length`). The count of steps is measured. |
| Double descent | measured | Only the travel side. The row with 21 parameters for 20 points is the worst: a travel of 448 and 188 000 000 steps, against 35.5 and 79 300 at 25 parameters ([what the experiment shows](#what-the-experiment-shows)). No error on new inputs is computed here. The chapter [The kernel](../the-kernel/README.md#double-descent) has it. |
| Robustness | open | The page does not compute the slope of the fitted curve, so it does not say what a small change of the input does. |
| Spectral bias | proved | Not on this page, which only counts the steps to a loss of 0.001. For the same model the chapter [The kernel](../the-kernel/README.md#one-direction-at-a-time) proves that one step multiplies the error along a pattern by `1 − learning_rate × strength` (`one_step_shrinks_one_direction`), so strong patterns go first. |
| Benign overfitting | open | The labels are random and the model fits them exactly. The error on new inputs is not measured on this page. |
| Depth separation | n/a | The model is one layer of fixed features, so there is no depth to compare with width. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has no stack of layers to skip or to normalise. The question is asked of [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | argued | No penalty on the weights is used on this page. The model is linear in its weights, and for such a model weight decay and early stopping both put a floor under the strength of every pattern: after `t` steps the share of the error left along a pattern is at most what weight decay of strength `1 / (learning_rate × t)` leaves (`early_stopping_leaves_at_most_what_weight_decay_leaves`, [weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)). |
| Flat minima | argued | Not compared on this page. For a model linear in its weights, rescaling the weights by `c` keeps every output, divides the curvature of the loss by `c²` and multiplies the distance to the fit by the size of `c` (`flatter_is_farther`, [flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)). So flatness says nothing about this model until the units of its weights are fixed. |
| Pruning | argued | Dropping weights is adding them, read backwards: more weights never move the nearest fit farther away (`more_weights_never_move_the_fit_away`), so fewer never bring it nearer ([lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)). How many weights can go, and at what cost on new inputs, is not measured. |
| Forgetting | argued | One set of labels is fitted on this page. For a model linear in its weights, training on a second set of points moves the outputs on the first only through the kernel between the two sets (`forgetting_goes_through_the_cross_kernel`, [pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)). Not measured here. |
| Edge of stability | proved | The threshold only, and not on this page. For the same model the error along a pattern shrinks exactly when the learning rate is below `2 / strength` (`stable_exactly_below_two_over_strength`; [The kernel](../the-kernel/README.md#one-direction-at-a-time)). Every run here uses one step size, one over the largest curvature, which is below it. |
| Same kernel | proved | Two models with the same kernel are equally far from their nearest fits (`same_kernel_gives_same_travel`) and go through the same errors at every step (`same_kernel_gives_same_training_path`). The chapter [The kernel](../the-kernel/README.md#same-kernel-same-learner) states both for this model. |

## Run it yourself

[`travel.ipynb`](travel.ipynb) checks the four
claims on a model that is linear in its weights (a Fourier series whose sine and
cosine coefficients are trained). All numbers below are **measured**. An
experiment is evidence, not a proof.

- **Straight path.** On a random 20 by 25 problem the residual at 31 fractions
  of the path equals `(1 - fraction)` times the residual at the start, entry by
  entry, to `1e-13`. A point off the path breaks it, so the check can fail.
- **More weights.** Adding 1, 5, 20 or 100 weights that start at zero never
  raised the travel: 0 violations in 800 trials, and it fell in all 800. New
  random models of the bigger size, which do not contain the old one, travelled
  further than the old one in 301 of 800 trials. The nesting matters. The new
  weights must start at zero, as in the Lean statement.
- **Tight features.** The hand example gives 0.5000 for 4 features and 0.1000
  for 100. Three random tight examples match `residual_size / √squared_length`
  to `1e-10`. Features that are not tight miss it (4.66 against 3.66).
- **The sweep** (loss `0.5 × mean(residual²)`, steps to loss 0.001 at step size
  one over the largest curvature, counted exactly from the singular values and
  equal to real gradient descent where that is short). The median of 40 seeds:

| parameters | loss at start | travel | steps |
|---|---|---|---|
| 9 | 0.91 | no fit | never |
| 21 | 1.01 | 1290 | 245 000 000 |
| 25 | 1.02 | 86 | 720 000 |
| 65 | 0.89 | 1.54 | 387 |
| 129 | 0.89 | 0.70 | 42 |
| 513 | 0.92 | 0.27 | 4 |

The loss stays level and the travel and the steps fall, as in the table above.
The size of the numbers differs from the table above. The loss here is about 0.9
rather than 0.65, and the travel at 129 is 0.70 rather than 0.48. The kind is the
same. The 21-parameter row is by far the worst, and the individual draws vary a
lot: the 513-parameter travel agrees with `residual_size / √squared_length` to
within 1% (median ratio 1.00), but at 129 parameters the median ratio is 1.16 and
single draws go up to 34 times the prediction. The exchange rate is a good guide
only when the features are nearly tight. The experiment did not test why some
draws are far from it.

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/why-networks-obey-it/travel/travel.ipynb
```

## What is not shown

- **The rate for real features.** The exact formula needs tight features.
  That the Fourier model is nearly tight is measured, not proved.
- **Models that are not linear in their weights.** A deep network's
  features move during training. Then the travel is not a straight line
  and none of this applies as stated.

## Check yourself

1. You are 30% of the way along the straight path to a fit. How much of
   the error is left?
2. The features are tight with `squared_length = 25` and the error at the
   start has size 2. What is the travel?
3. A colleague says: "The bigger model trains faster because it starts
   with a lower loss." What do you answer?

**Answers.** (1) 70%. (2) `2 / √25`, which is 0.4. (3) It starts with the
same loss. It trains faster because a fit is nearer in weight space.

Previous: [New inputs](../../a-map/new-inputs/README.md) · Next: [The kernel](../the-kernel/README.md)
