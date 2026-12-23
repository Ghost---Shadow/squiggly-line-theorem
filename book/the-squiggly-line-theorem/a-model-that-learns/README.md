# A model that learns

**In the repository:**
[`SineModel.lean`](SineModel.lean),
[`Initialisation.lean`](../the-blind-loss/Initialisation.lean),
notebook [`a_model_that_learns.ipynb`](a_model_that_learns.ipynb).
**You need:** the chapter [The theorem for sines](../the-sine/README.md). The details are in the chapters after it, and you can skip them.

> **Why it matters.** The chapter [The theorem for sines](../the-sine/README.md) proves the theorem for one sine with a random phase, which has no parameters to learn. This chapter gives the sine parameters and lets it train, and asks the four claims again for a model that has them. The answer is the same: more terms give a curve that starts closer to the data and steeper, and no lower in loss. The one new thing is how fast it trains, and that is measured, not proved.
>
> **Where it fits.** The second chapter, and the first that is about a model with parameters. It is a detail of the chapter [The theorem for sines](../the-sine/README.md): take our word for the four claims there and come here for the checks. The depth of a network is not tested here; the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) does that for ReLU networks.

## The idea

The **sine model** is a sum of `num_terms` sines. Term number `k` has the fixed frequency `k`, and its amplitude
`a_k` and its phase `φ_k` are the parameters. With squared error, the loss over `m` data points is:

$$f(x) = \sum_{k=1}^{n} a_k \sin(k x + \varphi_k), \qquad
L = \frac{1}{m} \sum_{i=1}^{m} \bigl(y_i - f(x_i)\bigr)^2$$

Here `n` is `num_terms`. The model has `2n` parameters and trains by plain gradient descent on `L`.

- **Width** is `n`: the number of terms, which are the hidden units. Adding a term adds a higher frequency, so a
  wider sine model is squigglier by construction.
- **Depth** is one hidden layer: each term turns the input into a sine of its own phase, and the amplitudes add
  the terms up. Depth is not varied here. The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) shows that for ReLU networks it is depth, not width, that
  buys the squiggle, so the result of this chapter says nothing about depth.

![Diagram in three panels, drawn by a script from the model's own numbers. Left: three of six terms, each a sine of its own frequency, amplitude and phase. Middle: the sum of the first one, two, up to six terms; each higher term adds finer wiggles. Right: the model, the sum of all six, with its steepest slope.](diagram-sine-model.png)

*Diagram of a sine model with six terms, drawn by `a_model_that_learns.ipynb` for one random draw of the parameters.
Look at the left panel: the term of frequency 6 wiggles six times as fast as the term of frequency 1. Look at the
middle panel: the high terms are what makes the sum squiggly. The slope limit of the model, 9.4 here, is the sum over
the terms of `k × |a_k|`.*

The start is random, as in the chapter [The theorem for sines](../the-sine/README.md): the amplitudes are drawn from `N(0, 1/n)` and the phases are uniform on the
circle. The `1/n` is the usual scaling of the output weights of a layer, so that the output does not grow with the
width.

## What carries over

Here are the four claims of the theorem of the chapter [The theorem for sines](../the-sine/README.md), with what each becomes for the sine model, and how sure
each is. The label is **proved** (Lean), **measured** (the notebook's output) or **argued** (a reason in
words).

| Claim of the chapter [The theorem for sines](../the-sine/README.md) | For the sine model | Status |
|---|---|---|
| 1, lower bound | `nearest_distance ≥ vertical_error / √(1 + slope_limit²)`, with `slope_limit = Σ k × abs(a_k)` | **proved**, `SineModel.lean`, for every parameter value |
| 1, upper bound | `nearest_distance ≤ shift`, where `shift` is how far the model must be read to reach the label | **proved** for the inequality (the chapter [Nearness](../nearness/README.md)); how big the shift is, **measured** |
| 2, the average nearest distance goes to zero | it falls with the number of terms, roughly like `1/n` | **measured** |
| 3, the loss at the start is flat | the same at every `n` when the amplitudes have variance `1/n`; growing like `n` when they do not | **proved** for the scaled start (the chapter [What the loss cannot see](../the-blind-loss/README.md), `Initialisation.lean`), **measured** |
| 4, a small shift fits any target | a shift of about `0.6 × π / n` fits the median label; the worst 5% need up to `4 × π / n` | **measured**; the bound of the chapter [The theorem for sines](../the-sine/README.md) does not carry |

Then the question of the chapter [Two distances](../two-distances/README.md) that is about learning: does the model that starts closer train faster? That is
**measured** in the last section, and the answer depends on the size.

![Four panels, one for each claim, for sine models of 1 to 128 terms. Claim 1: the lower bound, the nearest distance and the shift against the number of terms, on log scales; the nearest distance stays between the other two. Claim 2: the mean nearest distance falls with a log-log slope of minus 0.77, close to pi over n for large n. Claim 3: the average loss at the start is flat for variance 1 over n and grows for variance 1. Claim 4: the median and the 95th percentile of the shift against pi over n.](four-claims-for-the-model.png)

*Graph of the four claims for 60 random sine models of each size (8 sizes, 40 data points each: 19200 pairs of a model
and a point), drawn by `a_model_that_learns.ipynb`. Look at the top left: the nearest distance stays between the
lower bound and the shift at every size. Look at the bottom left: only the variance of the amplitudes differs
between the two lines.*

## Claim 1: the distance is squeezed

The slope of a sum is at most the sum of the slopes. Term `k` climbs at most `k × abs(a_k)` per unit of input, by
the chapter [The theorem for sines](../the-sine/README.md). So the model climbs at most `slope_limit = Σ k × abs(a_k)`, and the slope sandwich of the chapter [Slope](../slope/README.md) turns that
into a lower bound on the nearest distance.

```lean
noncomputable abbrev GET_SINE_MODEL_SLOPE_LIMIT
    {num_terms : ℕ}
    (amplitudes : Fin num_terms → ℝ) : SlopeLimit :=
  ∑ term, ‖amplitudes term‖₊ * ((term : ℕ) + 1)

theorem nearest_distance_of_a_sine_model_is_at_least_the_slope_bound
    {num_terms : ℕ}
    (amplitudes phases : Fin num_terms → ℝ)
    (data_point : DataPoint ℝ) :
    let model := DRAW_SINE_MODEL amplitudes phases
    let slope_limit := GET_SINE_MODEL_SLOPE_LIMIT amplitudes
    let vertical_error   := GET_VERTICAL_ERROR model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let slope_bound      := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    let lower_bound      := vertical_error / slope_bound   -- a curve no steeper than that cannot pass any closer
    lower_bound ≤ nearest_distance := by
  intro model slope_limit vertical_error nearest_distance slope_bound lower_bound
  have sandwich := vertical_error_is_at_most_stretch_times_nearest_distance
    (sine_model_slope_is_at_most_the_sum_of_frequency_times_amplitude amplitudes phases) data_point
  have slope_bound_pos : 0 < slope_bound := by positivity
  exact (div_le_iff₀' slope_bound_pos).2 sandwich
```

It holds at every value of the parameters, so it also holds after every step of training. The notebook checks it at
the start, at step 2000 and at step 4000 of every run, with the slope limit worked out again each time, and the
smallest slacks were `1e-7` and `-9e-9`, which is rounding.

The upper bound of the chapter [The theorem for sines](../the-sine/README.md) was `PI / frequency`: half a wave of the one sine. A sum of sines has no one wave. The
bound that carries over is the model's own **reach**: the smallest shift of the input that lands on the label, which is
at least the nearest distance because a shift is one way to the label (the chapter [Nearness](../nearness/README.md)). In the notebook the reach at the
median point is about `0.6 × π / n`, at every size from 8 to 128 terms. At 128 terms the mean nearest distance is
0.025 and the mean shift is 0.028: the upper bound is tight where the lower bound is not. The lower bound is
0.001 there, because the slope limit grows faster than `n`: it is 586 at 128 terms.

## Claim 2: the average nearest distance goes to zero

*Prediction, written before the run:* the mean nearest distance falls with the number of terms like `1/n`, with a
log-log slope of the mean between −1.3 and −0.7.

*Result:* **measured**, the slope is −0.77. The mean nearest distance is 0.51 with one term, 0.34 with four, 0.085 with 32
and 0.025 with 128, and it falls at every step up in size. It is a little slower than `1/n` at small `n`: the
one-term model is a single sine, and the fall only starts to look like `π / n` from 16 terms on (top right panel).

## Claim 3: the average loss at the start is flat

This claim has two parts, and the second one is the one that is easy to forget.

With the amplitudes drawn from `N(0, 1/n)`, the output at any input has mean zero and mean square `1/2`: the mean
square of one term is `(1/n) × (1/2)`, and there are `n` terms. Squared error reads only these two numbers, so the
average loss at the start is `mean(y²) + 1/2` at every size. The Lean theorem
[`expected_squared_error_at_start_has_no_width`](../the-blind-loss/Initialisation.lean) (the chapter [What the loss cannot see](../the-blind-loss/README.md)) proves it for any
one-hidden-layer model whose output weights have mean square `outer_scale / width`; the step that each term has mean
square `1/2` is **argued** here, because the average of `sin²` over a uniform phase is `1/2`. Measured: with 300 draws
at each size, the means are 0.710, 0.700, 0.679, 0.714, 0.695, 0.693, 0.688 and 0.702 for 1, 2, 4, ..., 128 terms,
against the exact `0.705`, every one within four standard errors.

The second part is what happens without the `1/n`. With the amplitudes drawn from `N(0, 1)` the mean square of the
output is `n/2`, so the loss at the start grows with `n`: 0.71 at one term and 64 at 128 terms. The claim is
about a model whose output weights are scaled the standard way. A model that is not scaled does start with a higher
loss as it grows, and then "closer but no better" is false: closer and worse.

## Claim 4: a small shift fits any target

*Prediction, written before the run:* the share of labels the model cannot reach at all is under 10% for `n ≥ 8`, and
for the reachable labels the 95th percentile of the shift stays below `3 × π / n`.

*Result:* the first part held and the second did not, and that is a finding. A random sum of sines does not reach every
label: at one term, 33% of the labels are outside its range, at two 8%, at four 6%, at eight 1%, and from 32 terms on
none. For the labels it can reach, the median shift is `0.6 × π / n`, but the tail is longer: the 95th percentile is
between `3.4 × π / n` and `4.3 × π / n` for sizes 8 to 128. The reason is the top and bottom of the model's range: the
extreme heights of a sum of sines are reached at few places, so a label near an extreme can be a long way from the
nearest input that hits it. The `π / frequency` of the chapter [The theorem for sines](../the-sine/README.md) holds because a single sine passes every height in its band
twice a wave. A sum has no such guarantee. The shift still falls like `1/n`, so the nearness is real, but the constant is
about four times that of the single sine in the worst 5% of points.

## Does it learn faster?

This is the question of the chapter [Two distances](../two-distances/README.md) about learning, and the only part of the chapter that is neither a bound nor a
statement about the start: does a model that starts nearer reach a low loss in fewer steps? The test is plain
full-batch gradient descent on squared error at one learning rate (0.05), five runs of each size, 4000 steps, 40 data
points from `0.6 sin(x) + 0.3 sin(3x + 1)` plus noise. A run counts as done at a loss of 0.05.

![Left: for sine models of 1 to 64 terms, the nearest distance at the start falls from 0.61 to 0.04, while the average loss at the start stays near 0.7. Right: the number of training steps to reach loss 0.05, one dot per run and the median, falls at 32 and 64 terms.](trained-sine-model.png)

*Graph drawn by `a_model_that_learns.ipynb`: 300 random draws of each size for the loss at the start (bars of four
standard errors) and five training runs of each size. A run that did not reach the loss is plotted at 4000.*

The left side is the theorem at work: a bigger model starts nearer to the data and no lower in loss. The right side is
**measured**, not proved. The median number of steps was 186 with one term, 133 with two, 111 with four, 155 with eight,
133 with sixteen, 57 with thirty-two and 19 with sixty-four. The target has a third frequency that the one-term and the
two-term model cannot fit, so their best loss is about 0.045, close to the 0.05 threshold: they measure that floor, and
not the speed of a small model (one two-term run did not reach 0.05 in 4000 steps). From four terms on, the steps do
not fall steadily: the model with 8 terms is slower than the one with 4. The fall comes only from 32 terms, where the
number of steps drops from over a hundred to under sixty. So the answer is: yes for a large model, and not in a steady
way for a small one.

![Bars of the nearest distance and the average loss before training and after 4000 steps, for models of 1 to 64 terms. Log scales.](before-and-after-training.png)

*Graph drawn by `a_model_that_learns.ipynb`: mean of five runs for the values after training, 300 draws for the
loss before it.*

After 4000 steps the mean loss is 0.044 with one term, 0.002 with four and 0.0001 with 64. Training also changes
the slope limit: from 2 to 16 terms it falls (28.5 to 3.3 at 16 terms), and at 32 and 64 terms it stays high (73 to
59 and 217 to 169). So the steepness the model starts with is not always the steepness it ends with. This is
five runs of full-batch gradient descent at one learning rate on one kind of data. It shows the shape of the effect. It
does not say how fast any real network trains.

## Robustness, spectral bias and double descent

**Robustness** is **proved** as a slope limit: a small change of the input moves the output by at most the sum of amplitude times frequency, times the change (`a_sum_of_waves_moves_at_most_amplitude_times_frequency_per_unit`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). **Spectral bias** is **open**: the model has fixed frequencies 1 to `n`, and the notebook does not look at which of them gradient descent fits first, and [spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) does not settle it: it proves that strong directions come first for a fixed kernel, and these are the low frequencies only where their features are the larger ones. This model also trains its phases, so its kernel is not fixed.

**Double descent**

Double descent is **open** for the sine model. The notebook trains models of 1 to 64 terms on 40 points and reports the loss on the training points only, so it shows no test error. A model of 20 terms has 40 parameters, as many as there are points, and that is where a peak would be. The test is to fit noisy points with sizes around 20 terms and score fresh ones, as the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md) does for its models. With the phases held fixed and only the sine and cosine weights trained, the same family is linear in its weights, and for that model the peak is measured in the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md#double-descent).

## What is not shown

- **The squiggle is built in.** The sine model is squigglier with more terms because we gave the extra terms higher
  frequencies. That is no evidence about networks with random weights, where whether more parameters give a
  squigglier curve is the open half of the Parameters claim of the chapter [Two distances](../two-distances/README.md).
- **Width, not depth.** Nothing here varies the number of layers. The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) does, for ReLU networks.
- **One start, one data set, one learning rate.** The amplitudes are Gaussian and the data are one smooth target
  with a little noise.
- **A loss that reads one input at a time.** Squared error does; claim 3 does not cover a loss that reads two inputs
  at once.

## Habits of training

The table "If you train models" in the [README](../../../README.md#if-you-train-models) lists habits of practitioners,
and each is a column of [the variants table](../the-sine/README.md#variants). Most of their theorems are for a model
that is linear in its weights with a fixed kernel. The sine model trains its phases as well as its amplitudes, so it is
not such a model, and those theorems do not cover it as they stand. With the phases held fixed it is the model of the
chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page), where the same
questions have answers. **n/a** means the question cannot be asked of this model.

| Habit | Status | Why |
|---|---|---|
| Benign overfitting | open | The notebook reports the loss on the training points only, so it does not show what fitting the noise costs on new inputs ([fitting the noise without paying](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)). |
| Depth separation | n/a | The model has one hidden layer, so there is no depth to compare with width. The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) has the stack of ReLU layers, and the question is open for [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page). |
| Skip and norm | n/a | The model has no stack of layers to skip or to normalise. The question is open for [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page). |
| Weight decay | proved | The best amplitudes under less decay are at least as large, counted as the sum of squares (`less_decay_on_the_amplitudes_gives_amplitudes_at_least_as_large`, [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#weight-decay-pruning-and-forgetting)). No run with decay. |
| Flat minima | open | The curvature at the fits is not measured ([flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)). |
| Pruning | proved | Setting one amplitude of the best model to zero raises the summed squared error with decay by its square times the cost of a unit wave at that phase (`pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave`, [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#weight-decay-pruning-and-forgetting)). |
| Forgetting | proved | Moving the best amplitudes and phases costs exactly the squared change of the curve on the data plus the decay times the squared change of the sine and cosine weights (`moving_the_best_waves_costs_the_move_cost_of_their_change`, [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md#weight-decay-pruning-and-forgetting)). |
| Edge of stability | open | Every run uses one learning rate, 0.05. The largest stable one is not looked for ([the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)). |
| Same kernel | open | The kernel of this model moves as the phases train, so "the same kernel" is a statement about the start only, and it is not tested ([same kernel](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md)). |

## Run it yourself

[`a_model_that_learns.ipynb`](a_model_that_learns.ipynb) runs every check above, from the folder of this page:

```
PYTHONPATH=../../utils jupyter nbconvert --to notebook --execute --inplace a_model_that_learns.ipynb
```

It takes a few minutes on a CPU. Claim 1 held at all 19200 pairs of a model and a data point, with a smallest slack of
`5.7e-12` for the lower bound and `2.2e-10` for the shift. The slope sandwich held at the start, at step 2000 and the end
of all 35 training runs, up to rounding. Claim 3 held within four standard errors at every size. The predictions for claim 4 are the one
that failed: the 95th percentile was above `3 × π / n`.

## Check yourself

1. A sine model has two terms, with amplitudes 1 and 0.5. What is its slope limit?
2. A data point has vertical error 2 to this model. What is the lower bound on its nearest distance?
3. Why does the loss at the start grow with the number of terms when the amplitudes are drawn from `N(0, 1)`?

**Answers.** (1) `1 × 1 + 2 × 0.5 = 2`. (2) `2 / √(1 + 2²)`, about 0.89. (3) Each term has mean square `1/2` at any
input, and the terms are independent with mean zero, so the mean square of the sum is `n/2`. With variance `1/n` the
`n` cancels.

## Our contributions

No new theorem: the page checks the four claims on a trainable sum of sines, with one failed
prediction and some measurements.

- **Negative result.** The prediction, written before the run, that the 95th percentile of the
  shift needed to hit a label stays below `3 × π / n` for sums of `n` sines: it lay between
  `3.4 × π / n` and `4.3 × π / n` for 8 to 128 terms. **failed**.
- **New measurement.** The mean nearest distance of random sine models to the data falls with
  the number of terms with a log-log slope of −0.77, from 0.51 at one term to 0.025 at 128
  (60 random models of each size). **measured**.
- **New measurement.** The median number of gradient descent steps to a loss of 0.05 was 186
  with one term and 19 with 64, and did not fall steadily in between (five runs of each size,
  one learning rate). **measured**.
- **New proof in Lean.** The Lipschitz bound of a sum of sines and the distance bound that
  follows; the proof checked by Lean
  (`nearest_distance_of_a_sine_model_is_at_least_the_slope_bound`) was written for this book.
  **proved**.
- **Known.** A trainable truncated Fourier series, which is a network with one hidden layer of
  sine units. Output weights of variance one over the width keep the size of the output level.

Previous: [The theorem for sines](../the-sine/README.md) · Next: [Two distances](../two-distances/README.md)
