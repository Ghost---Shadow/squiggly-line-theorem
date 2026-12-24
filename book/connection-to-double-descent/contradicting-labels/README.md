# Two labels, one input

**Proofs:** [`ContradictingLabels.lean`](ContradictingLabels.lean).
**Experiments:** [`contradicting_labels.ipynb`](contradicting_labels.ipynb), with the predictions written before the runs in [`PREDICTIONS-contradicting-labels.md`](PREDICTIONS-contradicting-labels.md);
the follow-up runs are in [`contradicting_labels_followup.ipynb`](contradicting_labels_followup.ipynb), with
[their predictions](PREDICTIONS-contradicting-labels-followup.md).
**In the repository:** the pages this one leans on are [Double descent](../double-descent/README.md), [noise on the curve](../noise-on-double-descent/README.md) and [finding wrong labels](../denoising-with-double-descent/README.md).

> **Why it matters.** Data sets do contain the same input with two answers. This page shows what any
> model must then pay, and what it does instead.
>
> **Where it fits.** A limit on fitting, on the side of the Learning claim. It follows [Denoising a
> dataset with double descent](../denoising-with-double-descent/README.md).

> Give a model the same input twice with two different labels. It can give one answer, so
> it cannot fit both. With a squared loss it goes to the mean of the two labels, and the
> loss stops at a floor that no model of any size gets under. With cross-entropy it goes
> to the share of each label. Move the two copies a little apart and the contradiction is
> gone, but the price is a slope of the difference of the labels over the gap, and that
> price has no limit as the gap closes.
>
> The data set cannot settle the contradiction by itself: outside information is needed.
> If you hold two answers to one question, give the model one more input that tells the two
> apart. The metadata of the page each answer came from can be enough.

The question was asked under the name "paradoxical data". The page says **contradicting
labels**, because nothing here is a paradox: the data disagrees with itself, and the model
does the plain thing.

**How to read this page.** Section 1 shows the contradiction with numbers. Section 2 fixes
the notation, with the standard names beside the book's words, and the loss as PyTorch
pseudocode. Section 3 is an example you can do by hand. Sections 4 to 6 are the three
theorems, the one that the most other results rest on first: what the model fits, what
cross-entropy does, and what the two copies cost when they are moved apart. Section 7 is
which of the two labels is the wrong one. Section 8 is where the peak of double descent
goes. Section 9 is what to do: how to find contradicting labels, what to add to the input
so that the model can tell them apart, whether to merge, drop or keep them, and how to make
a model that they do not hurt. Read a theorem's plain words
first and its Lean statement only if you want the exact hypotheses.

**Prerequisites.** **You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [Travel](../../why-networks-obey-it/travel/README.md) and
[Double descent](../double-descent/README.md). Section 5 uses the chapter
[Cross-entropy: classification in the same picture](../../fundamentals-classification/cross-entropy/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the file above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

## 1. One answer for two labels

Take 12 points on the curve `sin(3x)` and train a ReLU network with two hidden layers of 64
units on them, with a squared loss. Then add a thirteenth point: the input 0.29 again, with
its label moved up by 1. Train the same network again.

| | 12 clean points | the same, and one contradicting label |
|---|---|---|
| summed squared loss at the end | 0.00000000 (9 × 10⁻³²) | 0.50000000 |
| the network's answer at `x = 0.29` | 0.773, the label | 1.273, the mean of 0.773 and 1.773 |
| its misses there | 0 | +0.5 and −0.5 |

(**measured**, one seed, 20 000 steps of Adam. After 5 000 steps the answer was 1.251 and
the loss 0.514: the floor was not yet reached, and the run was repeated once with more
steps.)

![Training loss against steps for the clean set and the set with one contradicting pair, with a squared loss (left) and cross-entropy (right). The clean runs fall without limit. The runs with the pair stop at the dashed floors, 0.5 and 2 log 2. One seed. The clean run on the left goes below the axis, to 9 × 10⁻³².](two-labels-loss-floor.png)

The network has 4 353 weights for 13 points. It fits the 12 clean points as exactly as
before, and at the thirteenth it stops at a loss of one half. One half is half the square of
the difference of the two labels. No larger network does better, and Section 4 proves it.

## 2. Setting and notation

| The book's word | Standard name | What it is |
|---|---|---|
| contradicting labels | conflicting or inconsistent labels, label noise at a repeated input | two or more data points with the same input and different labels |
| mean label | conditional mean (the expected `y` given `x`), the regression function, on the sample | the average of the labels that the data set gives at one input |
| spread inside the inputs | within-group sum of squares; irreducible error, aleatoric noise | how far each label is from the mean label of its own input, squared and added up |
| floor | the least value of the training loss, the Bayes error of the sample | what is left of the loss when the model has done all it can |
| share | empirical conditional probability | the fraction of the labels at one input that say yes |
| gap | distance between two inputs | how far apart the two copies are |
| slope limit | Lipschitz constant | the largest slope of the model (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) |
| shortfall | (no standard name) | the part of the difference of two labels that the slope limit times the gap does not cover |
| travel | norm of the weights of the fit | how far the weights move from zero to the fit (the chapter [Travel](../../why-networks-obey-it/travel/README.md)) |

The loss, and the two parts it splits into:

```python
def squared_loss(model, inputs, labels):          # inputs: [n], labels: [n]; inputs may repeat
    return ((model(inputs) - labels) ** 2).sum()

def mean_labels(inputs, labels):                  # the mean label of each point's own input
    same_input = inputs[:, None] == inputs[None, :]             # [n, n]
    return (same_input * labels[None, :]).sum(1) / same_input.sum(1)

def loss_against_mean_labels(model, inputs, labels):   # the part the model can change
    return ((model(inputs) - mean_labels(inputs, labels)) ** 2).sum()

def spread_inside_inputs(inputs, labels):              # the part no model changes
    return ((labels - mean_labels(inputs, labels)) ** 2).sum()

# Theorem 1:  squared_loss == loss_against_mean_labels + spread_inside_inputs, for every model
```

Sections 4, 5 and 7 hold for **any** model, of any size and any kind: the only thing used
is that the model gives one output for one input. Section 6 needs a slope limit, and its
last result is for a model that is linear in its weights. Section 8 is for the sum of waves
of the chapter [Double descent](../double-descent/README.md), fitted by least squares.

## 3. An example you can do by hand

One input, `x = 0.3`, with two labels, 1 and 3. Their mean is 2 and their gap is 2.

| the model answers | loss `(answer − 1)² + (answer − 3)²` | twice the miss of the mean, plus half the squared gap |
|---|---|---|
| 2 | `1 + 1` = 2 | `2 × 0² + 2²/2` = 2 |
| 2.5 | `2.25 + 0.25` = 2.5 | `2 × 0.5² + 2` = 2.5 |
| 1 (one label fitted exactly) | `0 + 4` = 4 | `2 × 1² + 2` = 4 |

The loss is never below 2, and fitting one label exactly is the worst of the three. At the
answer 2 the two samples pull with gradients `2 × (2 − 1) = +2` and `2 × (2 − 3) = −2`:
they add up to zero, and neither is zero.

**The same with cross-entropy.** Three labels say yes and one says no. The loss of a
probability `p` of yes is `−3 log p − log(1 − p)`. At `p = 0.75`, the share of yes, it is
`3 × 0.288 + 1.386` = 2.249. At `p = 0.5` it is `4 × 0.693` = 2.773, and at `p = 0.9` it is
`3 × 0.105 + 2.303` = 2.619. The share is the best.

**The two copies moved apart.** Put the label 1 at `x = 0.30` and the label 3 at
`x = 0.31`. A model that fits both climbs 2 over a gap of 0.01: a slope of 200. A model
whose slope is at most 50 covers `50 × 0.01` = 0.5 of the 2. The shortfall is 1.5, and its
loss on the two points is at least `1.5² / 2` = 1.125.

## 4. What the model fits

### Theorem 1 (the loss is the loss against the mean labels, plus the spread)

> Take any data set in which inputs may repeat, and any model. Its squared loss is its
> squared loss against the mean label of each input, plus the spread of the labels inside
> the inputs. The model is in the first part only (**proved**).

```lean
theorem loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread
    [Fintype Inputs]
    (input_of : Points → Inputs)
    (labels : Points → ℝ)
    (model : Model Inputs) :
    let loss              := GET_SQUARED_LOSS input_of labels model
    let loss_against_mean := GET_LOSS_AGAINST_MEAN_LABELS input_of labels model
    let spread            := GET_SPREAD_INSIDE_INPUTS input_of labels
    loss = loss_against_mean + spread := by
```

*Read aloud:* the loss on the raw labels is the loss on the averaged labels plus a number
that depends on the data alone.

`input_of point` is the input of a data point, so two points with the same `input_of` are
the contradiction. `model` is any function from inputs to numbers: nothing is assumed about its
size, its layers or how it was trained.

**Idea of the proof.** Write each miss as two steps: from the model's output to the mean
label of that input, and from the mean label to the label itself. The square of the miss is
the square of each step plus twice their product. Add the products up one input at a time.
Inside one input the first step is the same for every point, and the second steps add up
to zero, because that is what a mean is. So the products vanish and the two squares remain.

![One input with two labels. The model's output is at their mean. The two misses are vertical bars of equal length, half the gap each, and the two samples pull with equal force in opposite directions.](two-labels-mean-and-spread.png)

![Left: summed squared loss against the number of weights of a fit, from 1 to 12, falling from 11.3 to a green floor at 1.71 and staying on it; open circles for the loss against the mean labels plus the spread lie on the same points. Right: 200 random models, loss on the raw labels against loss against the mean labels plus the spread, all on the line y equals x and to the right of the floor.](two-labels-theorem-1-split.png)

*Graph of Theorem 1, **measured** by the section "Graphs for the theorems" of
`contradicting_labels.ipynb`: 12 inputs on `sin(3x)`, four of them with a second label
moved up by 0.5 to 1.5, so 16 points. Left: least-squares fits with 1 to 12 weights. The
orange dots are the loss on the 16 raw labels, and the open circles are the loss against
the 12 mean labels plus the spread, computed separately; they agree to 1.4e-14. Look at the
green line, the spread, 1.706: the loss comes down to it and stops. The fit with 12 weights
can give any value at each of the 12 inputs, it gives the mean label at every repeated
input, and its loss is the spread. Right: the same two numbers for 200 random models that
were not fitted. Every dot is on the line, and none is left of the floor.*

Four things follow, each **proved**:

- **A floor.** No model has a loss below the spread
  (`no_model_has_a_loss_below_the_spread_inside_the_inputs`). For one input with two labels
  the spread is half their squared gap
  (`two_labels_at_one_input_cost_twice_the_miss_of_the_mean_plus_half_their_squared_gap`).
- **Who reaches it.** The loss is exactly the spread when the model gives the mean label at
  every input of the data set, and only then
  (`loss_equals_the_spread_exactly_when_the_model_gives_the_mean_label`).
- **The same order of models.** Two models differ in loss by exactly what they differ
  against the mean labels (`models_are_ordered_by_their_loss_against_the_mean_labels`). So
  training on the raw labels and training on the mean labels, with each mean counted as many
  times as its input occurs, have the same best model and the same gradient.
- **No model fits.** When one input has two different labels the loss of every model is
  above zero (`no_model_fits_every_label_when_one_input_has_two_labels`).

**What the gradient does at the floor.** At the mean label the gradients of the two samples
add up to zero, and each has the size of the gap between the labels
(`at_the_mean_label_the_gradients_of_the_samples_cancel_and_do_not_vanish`, **proved**).
With the whole data set in every step the model stands still. With one sample in a step it
is pushed one way and then the other, and never settles.

What was **measured** (one seed each):

- **The split.** For the sum of waves with 9 features and 200 random weight vectors, the
  loss minus the loss against the mean labels was 0.5 to within 3 × 10⁻¹⁴.
- **The gradients at the floor.** For the trained network of Section 1, the gradient of the
  whole loss by the weights had a size of 10⁻¹⁵. The gradient of each of the two
  contradicting samples alone had a size of 3.20, and the two pointed in opposite directions
  (cosine −1.000).
- **One sample in a step.** Starting from the trained network, 4 000 steps of stochastic
  gradient descent with one sample in each step, at a constant learning rate. The answer at
  the doubled input kept moving: its standard deviation over the last 2 000 steps was 0.045
  at a rate of 0.002 and 0.028 at a rate of 0.001, a ratio of 0.63. At a clean input far
  away it was a sixth of that (0.16). The prediction (a ratio between 0.35 and 0.75, and
  less than a third at the far input) **held**. The answer also sat a little low, at a mean
  of 1.255 against the mean label of 1.273; that was not predicted and is not explained.

So the jitter of a training loss that will not settle can come from the data and not from
the learning rate: halving the rate cut it by a third, and did not remove it.

**A common misunderstanding.** "A model with enough parameters fits any training set, so
it will fit this one." A model with enough parameters fits any labels at *distinct* inputs.
Here the floor is set by the data, before any model is chosen, and a larger model reaches
the same floor and no lower one (**proved**, by the theorem above). A training loss that
stops above zero on a model that should be large enough is a sign of repeated inputs with
different labels, not of a model that is too small.

## 5. What cross-entropy does

### Theorem 2 (the best probability is the share of each label)

> At one input, some labels say yes and some say no. Of all the probabilities the model
> could give, the cross-entropy is least at the share of the labels that say yes
> (**proved**).

```lean
theorem cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label
    {yes_count no_count probability : ℝ}
    (some_say_yes : 0 < yes_count)
    (some_say_no : 0 < no_count)
    (probability_pos : 0 < probability)
    (probability_below_one : probability < 1) :
    let share               := yes_count / (yes_count + no_count)
    let loss_at_the_share   := GET_CROSS_ENTROPY yes_count no_count share
    let loss_of_the_model   := GET_CROSS_ENTROPY yes_count no_count probability
    loss_at_the_share ≤ loss_of_the_model := by
```

*Read aloud:* with three yes and one no, the best the model can say is "yes, with
probability three quarters".

`GET_CROSS_ENTROPY yes_count no_count probability` is
`−yes_count × log(probability) − no_count × log(1 − probability)`.

**Idea of the proof.** The logarithm of a number is at most the number minus one. Use it on
the ratio of the model's probability to the share, once for yes and once for no, each
weighted by its count. The two right-hand sides add up to zero, because the model's two
probabilities add up to one just as the two shares do.

![Left: cross-entropy against the probability given to yes, for one yes and one no, three yes and one no, nine yes and one no: three bowls with their lowest points at 0.5, 0.75 and 0.9, and a grey curve for a clean label that falls all the way to probability 1. Right: the probability of a model with one score against the step of gradient descent on a log axis: the three contradicted cases level off at 0.5, 0.75 and 0.9, and the clean label keeps rising towards 1.](two-labels-theorem-2-share.png)

*Graph of Theorem 2, drawn by the same section. Left: the curves are from the formula and
the dots are the lowest points found by a search over 100,001 probabilities: 0.5000, 0.7500
and 0.9000, the shares (dashed lines). The grey curve is a label that is never
contradicted: it has no lowest point inside the picture. Right, **measured**: one score
trained by gradient descent on each of those cross-entropies. Look at where each curve
levels off: at its share, 0.7500 and 0.9000 after 2,000 steps (the run with one yes and one
no starts at its share, so it shows nothing). The clean label is at 0.9990 after 2,000
steps and still rising.*

**Any number of classes.** The same holds when the model gives one probability to each of
many classes: at one input the cross-entropy is least when each class gets the share of the
labels that name it (**proved**). The standard name is Gibbs' inequality.

```lean
theorem cross_entropy_of_many_classes_is_least_at_the_share_of_each_class
    {Classes : Type*}
    [Fintype Classes]
    (counts : Classes → ℝ)
    (probabilities : Classes → ℝ)
    (counts_are_not_negative : ∀ a_class, 0 ≤ counts a_class)
    (there_is_a_label : 0 < ∑ a_class, counts a_class)
    (probabilities_are_positive : ∀ a_class, 0 < probabilities a_class)
    (probabilities_add_up_to_one : ∑ a_class, probabilities a_class = 1) :
    let total             := ∑ a_class, counts a_class
    let share             := fun a_class => counts a_class / total
    let loss_at_the_share := GET_CLASS_CROSS_ENTROPY counts share
    let loss_of_the_model := GET_CLASS_CROSS_ENTROPY counts probabilities
    loss_at_the_share ≤ loss_of_the_model := by
```

It is true because no vector of probabilities has a smaller log-loss against the shares than
the shares themselves (`gibbs`, on the page
[Compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)),
and the loss at this input is the number of labels times that log-loss. A softmax over three
scores, trained on one input with 3, 2 and 1 labels of the three classes, gave 0.5000, 0.3333
and 0.1667 (**measured**, the prediction **held**).

With one yes and one no the floor is `2 log 2` = 1.386, whatever the model
(`one_yes_and_one_no_cost_at_least_two_log_two`, **proved**).

**The floor is reached here, and not for a clean label.** A label that is never
contradicted has no best probability: whatever the model gives, a probability nearer to one
costs less (`a_label_that_is_never_contradicted_has_no_best_probability`, **proved**). That
is why, on data that a model can separate, the scores before the last squashing step (the
logits) keep growing for as long as training runs (**recollected**: Soudry and others,
2018 [@soudry2018implicit]). At a contradicted input the best score is finite: the
logarithm of yes over no.

**Label smoothing is a small contradiction added on purpose.** Replace each label "yes" by
"yes with weight `1 − s`, no with weight `s`". By Theorem 2 with those two weights as the
counts, the best probability is `1 − s`
(`a_smoothed_label_has_a_best_probability_of_one_minus_the_smoothing`, **proved**), so every
label gets a floor that is reached and a finite best score. That label smoothing is used
for this is **recollected** (Szegedy and others, 2016 [@szegedy2016rethinking]).

What was **measured** (one seed, plain gradient descent, 20 000 steps):

- **The share.** On a grid of 999 probabilities the cross-entropy of three yes and one no
  was least at 0.750, and a logistic model trained on those four labels ended at 0.750000.
  With one yes and one no the least value was 1.3863.
- **A prediction that failed.** It said that the network's score at the doubled input
  would stay within 0.05 of zero from step 2 000 on. It did not. The score was +1.14 at
  step 2 000, and over the last 2 000 steps it swung between −0.30 and +0.30. The loss ended
  at 1.392, above the floor of 1.386 and not on it. The cause was tested afterwards, below.
- **The contradiction did not stop the growth elsewhere** (no prediction was made). The
  table has the largest score over the other inputs and the size of all the weights.

| step | network, clean set | network, with the pair | logistic model, clean set | logistic model, with the pair |
|---|---|---|---|---|
| 2 000 | 29.9 and 9.9 | 16.4 and 8.9 | 8.7 and 8.3 | 7.9 and 6.9 |
| 20 000 | 45.6 and 10.7 | 69.1 and 13.4 | 19.9 and 19.0 | 10.3 and 8.9 |

(In each cell: the largest score over the other inputs, and the norm of the weights.)

The network can bend: it holds the doubled input near zero and lets the scores of the
other inputs grow, faster than on the clean set. The logistic model has one weight and one
bias and cannot bend. For it the pair makes the whole set impossible to separate, and its
weights level off (8.8 at step 10 000, 8.9 at step 20 000) where on the clean set they were
still growing (14.8, then 19.0). So "a contradiction stops the weights from growing" is
true of a model too small to work around it, and false of one that can (**measured**).

### Why the score swings: the step is too large for the curvature

The reading tested is the one called the edge of stability (**recollected**: Cohen and others,
2021; the page [Edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)
proves the one-direction case). Gradient descent on a bowl of curvature `sharpness` overshoots
more each step once `rate × sharpness` passes 2. The run was repeated with the same network and
seed, and the largest curvature of the loss was measured every 500 steps.

| rate | swing of the score, last 2 000 steps | rate × sharpness, median of steps 10 000 to 20 000 | loss of the two contradicting points, last 2 000 steps |
|---|---|---|---|
| 0.01 | 0.59 | 1.97 | 1.3906 |
| 0.005 | 0.007 | 1.07 | 1.38632 |
| 0.0025 | 0.040 | 0.36 | 1.3876 |
| 0.00125 | 0.105 | 0.10 | 1.645 |

(**measured**, one seed; the floor of the two points is `2 log 2` = 1.38629.)

![Left: the score at the doubled input against the step, for rates 0.01 and 0.00125. At 0.01 it falls to zero and then, from about step 7 000, swings between about −0.5 and +0.5; at 0.00125 it is still near 1. Right: rate times sharpness against the step: at 0.01 it rises to 2 and stays there, at 0.00125 it stays near 0.1.](two-labels-swing.png)

- At rate 0.01 the curvature rose until `rate × sharpness` was 2 and then stayed there, and the
  score swung from that time on (the prediction of a median between 1.4 and 2.6 **held**).
- **Training reaches the floor, at half the rate.** At 0.005 the loss of the two points was
  within 0.00003 of `2 log 2` and the swing was 0.007. At 0.01 it stayed 0.004 above the floor
  on average (**held** as predicted).
- At an eighth of the rate the run had not arrived after the same 20 000 steps: the score ended
  at +0.98. So the predictions that this rate would swing less than a tenth as much (0.105
  against 0.59) and end on the floor (0.23 above it) both **failed**. A smaller rate needs more
  steps.

So the swing is an effect of the step size, not of the contradiction alone (**measured** here;
**argued** that it is the same edge as on clean data). No theorem on this page covers the
network.

## 6. The two copies moved apart

A function cannot take two values at one input. Move the two copies a gap apart and it
can, and the squiggly line returns, at a price.

### Theorem 3 (half the square of what the slope cannot cover)

> Two labels at inputs a gap apart, and a model whose outputs at the two inputs differ by
> at most its slope limit times the gap. The model's loss on the two points is at least
> half the square of the shortfall: the difference of the labels, less the slope limit
> times the gap (**proved**).

```lean
theorem two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover
    {output other_output label other_label slope_limit gap : ℝ}
    (outputs_obey_the_slope_limit : |output - other_output| ≤ slope_limit * gap) :
    let shortfall := |label - other_label| - slope_limit * gap
    0 ≤ shortfall →
      shortfall ^ 2 / 2 ≤ (output - label) ^ 2 + (other_output - other_label) ^ 2 := by
```

*Read aloud:* what the slope cannot cover, the two points share between them as misses.

**Idea of the proof.** Go from one label to the other through the two outputs. The
difference of the labels is at most the first miss, plus the difference of the outputs,
plus the second miss. The middle part is at most the slope limit times the gap, so the two
misses add up to at least the shortfall. Two numbers with a given sum have the smallest
sum of squares when they are equal, and then it is half the square of the sum.

The bound is reached by moving each output half the shortfall towards the other label
(`splitting_the_shortfall_reaches_that_cost`, **proved**). At a gap of zero the shortfall is
the whole difference of the labels, and the bound is the floor of Section 4.

![The two labels a gap apart, for three gaps, with the line through them. Its slope is the difference of the labels over the gap: 1, 3 and 33.](two-labels-gap-and-slope.png)

**Inputs in many dimensions, and outputs that are vectors.** Nothing in the argument needs one
input dimension or one output. Read the gap as the distance between the two inputs, in the
distance in which the slope limit of the model is measured, and the misses as lengths of vectors,
such as one score per class (**proved**):

```lean
theorem two_labels_a_distance_apart_cost_half_the_square_of_the_shortfall_in_any_dimension
    {Inputs Outputs : Type*}
    [PseudoMetricSpace Inputs]
    [SeminormedAddCommGroup Outputs]
    (model : Inputs → Outputs)
    (slope_limit : NNReal)
    (slope_is_bounded : LipschitzWith slope_limit model)
    (input other_input : Inputs)
    (label other_label : Outputs) :
    let shortfall  := ‖label - other_label‖ - slope_limit * dist input other_input
    let miss       := ‖model input - label‖
    let other_miss := ‖model other_input - other_label‖
    let there_is_a_shortfall := 0 ≤ shortfall
    let cost_is_at_least_half_its_square := shortfall ^ 2 / 2 ≤ miss ^ 2 + other_miss ^ 2
    there_is_a_shortfall → cost_is_at_least_half_its_square := by
```

It is the same path from one label to the other through the two outputs, with lengths of vectors
for absolute values. `LipschitzWith slope_limit model` says that the outputs at two inputs differ
by at most `slope_limit` times their distance. Which distance that is (the straight-line one, the
largest coordinate) is a choice about the model, and the theorem holds in each with its own slope
limit.

Read the other way, the theorem prices the fit. A model that fits both labels needs a
slope of at least their difference over the gap
(`fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap`, **proved**). And a
model that is linear in its weights needs long weights:

> If `weights · features(x)` fits two labels, the weights are at least as long as the
> difference of the labels over the distance between the two feature vectors (**proved**,
> `fitting_two_labels_needs_travel_of_their_difference_over_the_feature_distance`).

As the gap closes the two feature vectors come together, and the travel of any fit grows
without limit. Two labels at one input are the end of that road: at a gap of zero no weights fit.

What was **measured**: two labels that differ by 1, a gap apart, among the clean points of
Section 1. The first model is a sum of 33 waves with the smallest weights that fit every
label. The second is the ReLU network of Section 1 trained with weight decay 0.001 (one
seed, 5 000 steps).

| gap | slope needed | waves: largest slope | waves: weight norm | least norm by the theorem | network: its two answers differ by | network: its two misses |
|---|---|---|---|---|---|---|
| 0.1 | 10 | 34 | 0.79 | 0.16 | 0.990 | +0.003, −0.006 |
| 0.03 | 33 | 47 | 0.72 | 0.29 | 0.978 | +0.010, −0.011 |
| 0.01 | 100 | 105 | 1.06 | 0.83 | 0.944 | +0.028, −0.029 |
| 0.003 | 333 | 335 | 2.88 | 2.74 | 0.081 | +0.459, −0.460 |
| 0.001 | 1 000 | 1 001 | 8.47 | 8.23 | 0.005 | +0.498, −0.497 |

![Left: the largest slope against the gap, on log axes, for the waves that fit both labels and for the network with weight decay, with the line of the difference over the gap. Right: the weight norm of the waves against the gap, with the least norm the theorem allows.](two-labels-slope-against-gap.png)

- **The waves pay.** At every gap the fit's largest slope is at least the slope needed, and
  its weight norm is at least the theorem's least norm. Both are checks of a proved
  statement, and once the fit is exact they cannot fail. What the numbers add is how close
  the price is to the least possible: at gaps of 0.003 and 0.001 the weight norm is within
  5% of it.
- **A prediction that failed.** It said the weight norm would grow by a factor of 5 to 20
  for each tenfold shrink of the gap, from 0.1 down to 0.001. It grew by 1.34 from 0.1 to
  0.01, and by 8.0 from 0.01 to 0.001. At the larger gaps the weights are set by the other
  eleven labels, and the pair only begins to matter once the slope it needs passes what the
  rest of the curve already has (**argued**, from the table: the largest slope is 34 to 47
  until the needed slope reaches 100).
- **The network gives up, later than predicted.** With weight decay it fits both labels
  down to a gap of 0.01, with a slope of 94. At 0.003 and 0.001 it answers near the mean and
  its two misses are equal and opposite, as `splitting_the_shortfall_reaches_that_cost`
  says the cheapest way is. The prediction that it would already give up at 0.01 **failed**.
  A follow-up, below, found that at 0.003 the giving up came from the step budget.

In the first run two of the larger gaps, 1 and 0.3, had a clean point within 0.01 of a
copy, which made the slopes there about something else. Clean points within 0.1 of either
copy are now dropped. Both failed verdicts are the same before and after that change.

### The two readings of the failed predictions, tested

**The weights of the waves** (**held**). The reading was that the weight norm starts to grow only
once the slope the pair needs, one over the gap, passes the slope the rest of the curve already
has. With the background labels `sin(x)`, `sin(3x)` and `sin(6x)`, the gap at which the pair
first makes the norm 1.5 times that of the fit without the second copy gave `1 / gap` of 50, 74
and 67. The largest slope of the fit without the second copy was 21, 26 and 26. The ratios, 2.35,
2.80 and 2.60, are within the predicted factor of 3 (**measured**). The match is an order of
magnitude, not an equality.

**The gap at which weight decay gives up** (**failed**). The reading was that the network gives up
when fitting costs more decay than it saves, so that a stronger decay gives up at a larger gap.
With decays 0.0001, 0.001 and 0.01, the largest gap given up (outputs less than 0.5 apart) was
0.006, 0.003 and 0.006: no order. And with 20 000 steps in place of 5 000, the network at decay
0.001 and gap 0.003 fitted both labels (outputs 0.93 apart). So at that gap, giving up was the
optimiser not arriving, not the price of the slope (**measured**, one seed each).

## 7. Which of the two labels is the wrong one

Two labels at one input that differ by more than twice a tolerance cannot both be within
the tolerance of the truth
(`two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`, with a gap of
zero; **proved** on the page [finding wrong labels](../denoising-with-double-descent/README.md)).
So two contradicting labels prove that at least one of them is wrong. They do not say which:

- **At the floor, the loss cannot say.** The two points are told apart by nothing but their
  labels: swap the labels of two points at the same input, and the loss of every model
  stays the same (`swapping_the_labels_of_two_points_at_one_input_changes_no_models_loss`,
  **proved**). And a model at the floor misses both labels by the same amount, half the gap,
  with opposite signs (Section 4). So the size of the miss, the usual flag for a wrong
  label, is a tie.
- **A model held by its neighbours can, if the truth is gentle.** A model too small to go
  to the mean at that one input answers what the points around it suggest, and the label
  farther from its answer has the larger miss. A fit with 5 features named the wrong label
  in all 1 000 planted pairs (**measured**, Section 9). That is the assumed slope limit of
  the page [finding wrong labels](../denoising-with-double-descent/README.md), and it is
  right only as far as the true curve is gentle there.
- **A count can.** With several copies, each label is as far from the mean label as the
  share of the *other* label, times the gap
  (`the_label_with_fewer_copies_is_farther_from_the_mean_label`, **proved**). So the label
  with fewer copies has the larger miss, and the larger loss. With one copy of each, the two
  misses are equal and the split into signal and noise means nothing.
- **Something from outside can.** If one of the two labels is known to be nearly right, the
  other was wrong (`label_that_does_not_come_back_was_wrong`, **proved** on the same page).

![Left: at one input with ten labels, the vertical miss of the label yes and of the label no against the share of yes: two straight lines that cross at a share of one half, with measured markers on them. Right: loss after swapping the two labels at one input against loss before, for 200 random models and 12 fits, all on the line y equals x.](two-labels-count-and-swap.png)

*Graph of the two proved statements above, **measured** by the section "Graphs for the
theorems" of `contradicting_labels.ipynb`. Left: one input holds ten labels, `k` of them 1
and the rest 0, next to eight clean inputs, and a fit that can reach the mean. The markers
are the misses of the two labels read from the fit, and the lines are the theorem: the
share of the other label times the gap. Look at the crossing at one half: with fewer copies
a label is farther from the fit, and with five of each the misses tie at 0.5. Right: the
labels of the two points at one input are swapped, for each of four inputs, and the loss of
212 models is the same before and after (to 1.4e-14). The right panel holds by
construction, since a swap leaves the set of pairs of input and label unchanged. It is here
to show what the theorem says, not as evidence.*

**Outside information is needed.** Put the first and the last bullet together. From the
pairs of input and label alone no model fits both labels, and no loss tells them apart
(both **proved**). So a data set with one copy of each label holds nothing that settles
the contradiction. What settles it has to be brought in: more labels for the same input,
one label known to be right, an assumed slope limit, or one more input that differs
between the two points, such as the source of each answer. Section 9 has the last of these
as a theorem ("Give the model what tells them apart").

So "one answer is the model and the other is the noise" is a statement about counts or
about outside knowledge. From one pair of labels alone, the mean is the signal and each
label is the mean plus or minus half the gap. That is label noise of variance a quarter of
the squared gap at that input, and the fit sees it averaged: the mean of `k` labels carries
one `k`-th of the variance of one label (**recollected**, the variance of an average).

**How this differs from a wrong label on a sharp curve.** The page
[finding wrong labels](../denoising-with-double-descent/README.md) shows that a wrong label
on a smooth curve and a correct label on a curve with a sharp bump give the same training
labels. There the two stories differ in the truth between the points. With contradicting labels they
do not even differ in the inputs: no curve, however sharp, passes through both labels.
Section 6 is the bridge. At a small gap the two labels are a hard sample for a model that
can afford the slope, and a contradiction for one that cannot.

## 8. Where the peak of double descent goes

The peak of the chapter [Double descent](../double-descent/README.md) is where the model
has as many parameters as training points. With repeated inputs, count the inputs, not the
points.

The model is the sum of waves of that chapter with `p` features, fitted by least squares
(the smallest weights that fit, when there are many). Three kinds of data set, each with 20
points and label noise of standard deviation 0.3: 20 different inputs; 10 inputs, each
twice; and 10 inputs each with a second copy a small gap away.

| features `p` | 20 different inputs | 10 inputs, each twice | copies 0.03 apart | copies 0.003 apart | copies 0.0003 apart |
|---|---|---|---|---|---|
| 8 | 0.056 | 0.049 | 0.050 | 0.049 | 0.049 |
| 10 | 0.112 | 0.562 | 0.231 | 0.539 | 0.559 |
| 12 | 0.336 | 0.124 | 0.439 | 44.8 | 4 580 |
| 20 | 6 570 000 | 0.221 | 12 300 | 70 100 | 5 740 000 |
| 60 | 0.470 | 0.439 | 0.389 | 1.58 | 115 |

(**measured**: test error against clean labels, medians of 200 draws of the noise, one draw
of the inputs.)

![Median test error against the number of features, on a log scale, for the five data sets, with dotted lines at 10 and 20 features. Exact copies peak at 10 and are flat after it. Near copies peak at 20, and between 10 and 20 they climb higher the smaller the gap.](two-labels-double-descent.png)

- **Exact copies: the wall is at the number of different inputs.** With each input twice,
  the error peaks at 10 features and not at 20. On the draw of the table the peak is low
  (0.562), so the same was done for 30 draws of the inputs: the largest error among 5 to 60
  features was at 10 in all 30, and the median over the draws was 129 at 10 features against
  0.84 at 8, 2.5 at 12 and 0.41 at 20. Both predictions **held**.
- **Exact copies are fitted as their means.** At every number of features, the weights
  fitted to the 20 points and the weights fitted to the 10 mean labels agree to 10⁻¹⁴
  (**measured**; it follows from `models_are_ordered_by_their_loss_against_the_mean_labels`).
  From 10 features on, the training loss is the spread inside the inputs, 0.84 at the
  median, and stays there at 20 and at 60 features. It never reaches zero.
- **Near copies: the wall is back at the number of points, and it is higher.** For every
  gap the peak is at 20 features, and it grows as the gap shrinks: 12 300, 70 100 and
  5 740 000. That **held**.
- **A prediction that failed.** It said that near copies would show no second peak at 10
  features. The error at 10 features was 4.6, 10.9 and 11.4 times the error at 8. What the
  curve shows there is not a peak but the start of a climb. From 10 features on, the model
  has enough features to tell the copies apart, and it spends each new one on fitting the
  differences of their labels, at the price of Section 6. At 12 features the error is 0.44,
  44.8 and 4 580 for the three gaps: a hundred times more for a gap ten times smaller
  (**measured**), as a travel that grows like one over the gap would give (**argued**).

So an exact copy is harmless and a near copy is not. Past the wall the error with near
copies stays high: at 60 features it is 1.58 and 115 for the two smaller gaps, against 0.44
for exact copies.

**How much of the test error is unavoidable.** For a new label at an input where labels
disagree, the expected squared error of any answer is the squared miss of the mean label
plus the variance of the label there
(`average_squared_error_is_squared_error_of_the_average_plus_variance`, **proved** in the
chapter [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md), read with the label as the thing that varies). The variance is
the unavoidable part, known as the irreducible error. Scored against test labels with the
same noise, the median error of the data set with exact copies was higher than against
clean labels by 0.087 to 0.093 at every number of features (**measured**); the variance of
the noise is 0.09. Scored against clean labels, nothing is unavoidable: a contradiction in
the training set then costs only what the noise of the mean labels costs, and the mean of
two labels has half the variance of one.

**In five input dimensions** (**measured**, the prediction **held**). Random ReLU features of
inputs in five dimensions, 20 inputs and 40 points, 30 draws, noise 0.3. With every input twice
the median test error peaks at 20 features, the number of different inputs. With each second
copy moved 0.001 away it peaks at 41 features, next to the number of points, at 1.7 million
against 9.0. So the wall moves with the count of different inputs here too. Whether this holds
for trained networks was not tried.

## 9. What to do about contradicting labels

### Where they come from

These are **recollected** from practice, and not measured here.

- **Two people labelled the same thing differently**, or one person did on two days.
- **An input is missing.** Two cases that differ in something the model is not shown look
  like one input with two labels. The cure is to add the missing input: in the larger space
  the two copies are a gap apart again (**argued**; it is the move of the chapter
  [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)).
- **The inputs were rounded, bucketed or cut short**, so that different cases fell together.
- **The answer changed over time**, and the date is not an input.
- **Two data sets were joined** that used different rules for the label.

### Find them

- **Exact copies: group the data by input.** Any group with more than one label is a
  contradiction, and the spread inside the groups is the floor of the squared loss, to the
  last digit (Section 4, **proved**). Compute it before training. A loss that stops above
  zero on a model that should be large enough, or one that jitters however small the
  learning rate, is the symptom (Sections 1 and 4, **measured**).
- **Near copies: look for pairs whose labels differ by more than the slope can explain.**
  Flag two points when their labels differ by more than an assumed slope limit times their
  distance, plus twice a tolerance for the noise. Then at least one of the two labels is off
  by more than the tolerance
  (`two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`, **proved**).
- **What the rule flags, measured.** Forty points on `sin(3x)` with noise 0.05, five of
  them given a near copy 0.002 away with a label wrong by 1, in 200 draws. The rule flagged
  all 1 000 planted pairs, and never a pair of two right labels. The prediction that it
  would flag those five pairs and nothing else **failed** in every draw: it also flagged
  about 61 other pairs a draw, each of them a wrong label against one of its right
  neighbours. A label that is wrong by 1 contradicts every right label within about 0.23 of
  it, not only its copy. So a flagged pair says that one of two labels is wrong, and a label
  that is flagged against many others is the wrong one.
- **Counting the flags names it** (**measured**, the prediction of at least 90% **held**).
  Calling wrong the label of the planted pair that is in more flagged pairs named it in 992 of
  1 000 pairs; a tie counted as not named.
- **Choosing the slope limit and the tolerance without the truth.** The noise was estimated from
  the labels of neighbouring inputs (the median absolute difference over `0.6745 × √2`, a
  difference-based estimator), the tolerance was set to three times it, and the slope limit was
  the largest slope of a wave fit whose size was chosen by five-fold cross-validation. The median
  slope limit was 3.27 (truth 3, **held**). The median noise estimate was 0.112 (truth 0.05), so
  the prediction of 0.035 to 0.1 **failed**: the differences also contain the slope of the curve
  and the wrong labels. With these choices the count still named 966 of 1 000 (**held**;
  **measured**, one dimension, one kind of error). An estimate that is too large flags fewer
  pairs, 34.8 per draw.

### Decide which one is wrong

Section 7 has the theory. What to do:

- **Ask again.** A third label makes a majority, and the label with fewer copies is the
  one farther from the mean (**proved**).
- **Ask a small model.** Fit a model with far fewer features than points to all the data,
  and call wrong the label of the pair that is farther from its answer. With 5 features this
  named the wrong label in 100.0% of the 1 000 planted pairs, and with 9 features in 99.7%.
  The prediction of at least 90% **held**.
- **Do not ask a model that fits everything.** With 60 features the fit passes through both
  labels, both misses are zero, and the choice was right in 49.2% of the pairs: a coin
  (**measured**). It is the model at the wall of the chapter
  [Double descent](../double-descent/README.md), which has no miss to score.

The small model is right here because the true curve is gentle and the model is gentle
too. Where the true curve has a sharp bump, a small model calls the correct label wrong, and
nothing computed from the training labels can tell the two cases apart (**proved** on the
page [finding wrong labels](../denoising-with-double-descent/README.md)).

### Give the model what tells them apart

Sections 4 and 7 together say what the data set lacks. No model fits both labels, because
they sit at one input (**proved**). Swapping the two labels changes no model's loss, so
nothing computed from the inputs and labels says which one is wrong (**proved**). So
outside information is needed: whatever settles the matter comes from outside the pair,
as another label or as another input.

Another input is often there and was left out. Two answers to one question usually came
from two places: two pages, two dates, two annotators, two units. Give each point one more
number that says where it came from, and the two points are no longer one input:

```lean
theorem an_extra_input_that_differs_lets_a_model_fit_both_labels
    {Inputs : Type*}
    (input : Inputs)
    {extra other_extra label other_label : ℝ}
    (extras_differ : extra ≠ other_extra) :
    let slope := (other_label - label) / (other_extra - extra)   -- the difference of the labels over the gap
    let model : Inputs × ℝ → ℝ :=
      fun point => label + slope * (point.2 - extra)              -- it reads only the extra input
    let fits_label       := model (input, extra) = label
    let fits_other_label := model (input, other_extra) = other_label
    fits_label ∧ fits_other_label := by
```

*Read aloud:* if the extra inputs of the two points differ, the line through them fits both
labels, and its slope along the extra input is the difference of the labels over the gap
between the extra inputs.

So for the researcher who holds two answers to one question: before merging or dropping,
look for what differed when the answers were written down, and put it in the input. The
metadata of the page is the cheapest such thing.

**Measured** on planted contradictions
([`contradicting_labels_source.ipynb`](contradicting_labels_source.ipynb), with its
[predictions](PREDICTIONS-contradicting-labels-source.md), all four of which held). Forty inputs are
labelled by source 0 with `sin(3x)` plus noise 0.05, and 20 of them a second time by source 1. A
network reads the input, and either nothing else or the source as a second input, and is asked at
source 0. The error is the mean squared vertical error against `sin(3x)`, median of 10 draws of the
data:

| how source 1 answers | without the source | with the source |
|---|---|---|
| by another rule, `sin(3x) + 1` | 0.115 | 0.0016 |
| wrong by `± 1`, a random sign at each input | 0.127 | 0.0095 |
| the same errors, the source tag decided by a coin (control) | 0.127 | 0.170 |

In the first case the same network, asked at source 1, was also right about the other rule (error
0.0021). The control shows that the gain is from what the input says: a tag that says nothing made
the model worse, not better. So the advice holds in this setting (one dimension, one network of two
layers of 64, one seed per draw). The numbers are medians: with random errors, the model with the source was worse than the model without it in 2 of the 10 draws (2.4 and 2.6 times the error). It was not tried on a source that is only partly the reason.

![Three panels with data points, the true curve and two fits. Where source 1 follows another rule or makes random errors, the fit with the source tag follows the true curve and the fit without it runs halfway to the second labels. Where the tag is decided by a coin, the tagged fit is as far from the curve as the other.](two-labels-source-as-input.png)

Two limits come from the same theorems.

- **The extra input must set the two points well apart.** The slope the model needs is the
  difference of the labels over the gap (Theorem 3). A source written as 0 or 1 gives a gap
  of 1 and a gentle slope. An extra input that barely differs makes a near copy, which is
  the harmful case of the next part.
- **It makes the model able to fit both answers. It does not say which is right.** The
  model now gives one answer for each source, and it needs the source when it is used. If
  the extra input has nothing to do with why the answers differ, the model has spent a
  feature on memorising noise: the wall of Section 8 moves back from the number of
  different inputs to the number of points.

### Merge, drop or keep

Ten inputs, each with a second copy a gap away, labels with noise 0.3, and the sum of waves
fitted four ways: **keep** the 20 points as they are; **merge** each pair into one point at
the mean input with the mean label; **drop** one of each pair; and keep the 20 points but
fit with a little **weight decay** (ridge, strength 0.001).

| features | gap | keep | merge | drop | weight decay |
|---|---|---|---|---|---|
| 5 | 0 (exact copies) | 0.0329 | 0.0329 | 0.0621 | 0.0329 |
| 5 | 0.003 | 0.0329 | 0.0329 | 0.0621 | 0.0329 |
| 5 | 0.0003 | 0.0329 | 0.0329 | 0.0621 | 0.0328 |
| 60 | 0 (exact copies) | 0.446 | 0.446 | 0.456 | 0.446 |
| 60 | 0.003 | 13.9 | 0.446 | 0.456 | 5.82 |
| 60 | 0.0003 | 1 430 | 0.446 | 0.456 | 66.1 |

(**measured**: clean test error, the median over 30 draws of the inputs of the median over
200 draws of the noise.)

![Left: median test error with 60 features against the gap between the copies, for keep, merge, drop and weight decay, on a log scale. Keep and weight decay climb as the gap shrinks; merge and drop stay flat. Right: the share of planted pairs in which the wrong label is named, for fits with 5, 9 and 60 features. 30 draws of the inputs on the left, 200 draws on the right.](two-labels-what-to-do.png)

- **Exact copies: do nothing, or merge.** Keeping them and merging them is the same fit
  (**proved**, Section 4; the two columns agree). If you merge, count each mean as many
  times as its input occurred. With cross-entropy the merged label is the share of yes, a
  soft label, and the loss is the same number by its definition.
- **Near copies: merge them.** With a large model, keeping them cost 13.9 and 1 430 where
  merging cost 0.446. The prediction that merging would at least halve the error **held**.
- **Do not drop one of the pair.** Dropping throws away half the labels. With a small
  model, where the noise is what matters, its error was nearly twice that of merging (0.062
  against 0.033). With a large model the two were within 2%. The prediction that merging is
  never worse than dropping **held**, by that thin margin at 60 features.
- **Do not count on a little weight decay.** It helped (5.82 against 13.9, and 66 against
  1 430) and was still 13 and 148 times worse than merging. The prediction that it would
  come within a factor of two **failed**.
- **A strong weight decay or an early stop can match merging** (**measured**, both predictions
  **held**). In a later run on fresh draws, ridge of strength 10 gave 0.450 at both gaps and 10
  steps of gradient descent from zero gave 0.452 and 0.451, against 0.453 for merging (and 54.9
  and 4 911 for keeping). The strength and the step count were chosen with hindsight on the test
  error, out of five each, so this says what is reachable, not how to find it. Ridge 0.1 gave 1.09
  and 0.57, and 100 000 steps gave 7.8 and 94. A model that answers 0 at every input would score about 0.52 on
  this target (computed from the curve, not run), so merging, the best ridge and the best early stop all do only a
  little better than no fit: the run shows that they avoid the blow-up, not that they fit the curve.

![Left: difference of the two outputs of the network against the gap, for three strengths of weight decay: all fall to zero at small gaps, with no order between the strengths. Right: median test error on a log scale for keep, merge, best ridge and best early stop at two gaps: keep is large, the other three are equal near 0.45.](two-labels-follow-up.png)
- **Do not delete both.** A pair of contradicting labels is the one place where the data
  shows its own noise. The spread divided by the number of points beyond the number of
  different inputs estimates the variance of the label noise (**recollected**: the "pure
  error" of regression textbooks). In Section 8 the median spread was 0.84 over 10 extra
  points, so 0.084, and the variance of the noise was 0.09 (**measured**).

### Make the model robust to them

- **Give the model a slope limit, and it averages by itself.** Theorem 3 says a model
  with a slope limit pays half the square of what the slope cannot cover, and the cheapest
  way to pay is to answer near the mean. The network with weight decay did that at gaps of
  0.003 and 0.001 (Section 6, **measured**, one setting). Early stopping limits the travel
  in the same way (the chapter
  [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md); measured above for the sum of waves, not for a network).
- **Use the absolute loss if a few labels are wrong and most are right.** With the squared
  loss, each wrong label pulls the answer by its share. With the absolute loss the label
  with more copies is a best answer, and the label with fewer copies does not pull at all
  (`with_the_absolute_loss_the_label_with_more_copies_is_a_best_answer`, **proved**). With
  two clean labels and one label wrong by 1 at the same input, the network trained with
  the squared loss answered the clean label plus 0.333, and with the absolute loss the clean
  label plus 0.000 (**measured**, one seed; the prediction **held**). With one label of
  each kind the absolute loss has no preference: every answer between the two costs the
  same, their gap (`absolute_loss_of_two_labels_is_at_least_their_gap`, **proved**). The
  standard name is median regression, and losses between the two, such as Huber's, are
  **recollected** and not treated here.
- **With cross-entropy, read the answer as a share.** At a contradicted input the best
  probability is the share of each label (Theorem 2), which is the honest answer. Label
  smoothing gives every label a floor (Section 5).
- **Choose the size of the model by the number of different inputs.** With exact copies the
  wall is there (Section 8). With near copies that are not merged, the whole stretch from
  the number of different inputs to the number of points is bad, and far past it the error
  stays high. Merge first, then count.

## How this meets the squiggly line

The chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md) tells
apart the nearest distance from a point to a curve and the vertical distance, which is what
the loss measures. Contradicting labels are where the two part company completely. A curve
that passes through one label and climbs steeply right beside it comes as near as you like
to the other label, in the nearest distance: a curve that climbs the gap of the labels over
a width of 0.001 passes within 0.001 of it (**argued**; it is the construction of Section
6). So a squiggly enough line is near both labels. But the vertical distances cannot both
be small: their squares add up to at least half the squared gap (**proved**, Section 4).
The loss sees only the vertical one, so the loss does not reward the squiggle.

Move the copies apart and the squiggle is rewarded again, and the chapter
[Slope](../../the-squiggly-line-theorem/slope/README.md) names its price: nearness is paid
for with slope, here the difference of the labels over the gap, and the chapter
[Travel](../../why-networks-obey-it/travel/README.md) prices the slope in travel. At a gap
of zero the data asks for a vertical line, and a function is not allowed one.

## What is not shown

- Sections 4, 5 and 7 are for any model. Theorem 3 needs a slope limit. The travel bound
  of Section 6 and the theory of Section 8 are for a model that is linear in its weights.
- **That training reaches the floor** is not proved for any model here. In the way: a
  convergence proof for gradient descent on a network that is not convex in its weights, and
  which this page does not have; for one free score it would need the step below the edge,
  and the edge itself moves as a network trains.
- **The swing** is explained by measurement only. In the way of a proof: no formula for the
  curvature of a trained network, and why it rises to `2 / rate` and stays there is not known.
- **The two readings.** The weight norm of the waves starts to grow where the needed slope is
  2.4 to 2.8 times the slope of the other points; no theorem gives that factor, because the
  slope of a smallest-weights fit at one place depends on all the points. The reading for
  weight decay failed, and what sets the giving-up gap of the network is **open**: the
  optimiser's budget was part of it.
- Every trained network is one network, one seed, and one setting of the learning rate and
  of weight decay per cell. The double descent numbers are for one target, one noise level and
  20 points, with 30 draws of the inputs only for the place of the peak and for five dimensions.
- **Many dimensions and many classes** are proved for Sections 5 and 6 only. Theorem 1 holds
  coordinate by coordinate for labels that are vectors (**argued**, not written in Lean).
  Section 8 in five dimensions is measured with random features, not proved: the place of the
  peak in any dimension would need the weakest strength of random feature matrices.
- Adding an input that tells two copies apart (Section 9) is proved to make both labels
  fittable. It is not measured: no model here was trained with a source as an input, and
  how often the metadata of real data explains a contradiction is not known to this page.
- Where contradicting labels come from in a real data set (a missing input, two annotators,
  a target that changed over time) is **recollected** in Section 9 and not measured.
- Section 9 is measured on planted contradictions: wrong labels that are wrong by 1, one noise
  level and one input dimension. The choice of the slope limit and tolerance was tried once, on
  that data, and no theorem says it works: it needs a model of the noise and of the true curve.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for any model on data with two labels at one input or at two inputs a gap apart, with the gap as the dial,
and about the other columns of the [table of variants](../../the-squiggly-line-theorem/the-sine/README.md#variants). The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). The page is about a kind of data, not a kind of model, so it has no row in that table.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | the lower side only. A model whose slope is too small for the gap pays at least half the square of the shortfall (`two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover`, [Section 6](#6-the-two-copies-moved-apart)), and that is reached. No reach in the nearest distance is stated. |
| Vanishes | argued | the vertical distances to two labels at one input cannot both vanish (**proved**, [Section 4](#4-what-the-model-fits)). The nearest distances can, with a steep enough curve ([How this meets the squiggly line](#how-this-meets-the-squiggly-line)); that half is a construction in words. |
| Flat | open | not studied here. |
| Warp | open | not studied here. A warp of the input cannot fit two labels at one input, by `no_model_fits_every_label_when_one_input_has_two_labels`. |
| Learns faster | open | no squeeze was varied. One run needed 20 000 steps to reach the floor where 5 000 left the loss at 0.514 ([Section 1](#1-one-answer-for-two-labels)). |
| Double descent | measured | with every input twice the peak is at the number of different inputs, in 30 of 30 draws; with near copies it is at the number of points and grows as the gap shrinks ([Section 8](#8-where-the-peak-of-double-descent-goes)). One prediction about a second peak failed. |
| Robustness | argued | a model that fits two labels a gap apart has a slope of their difference over the gap (`fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap`, **proved**). So a move of the input by the gap changes the answer by the whole difference: a near copy with another label is an adversarial example that the data already holds. Not measured as robustness. |
| Spectral bias | open | not studied here. |
| Benign overfitting | measured | exact copies are benign: at 60 features the error is 0.44, as for 20 different inputs (0.47). Near copies are not: 1.58 and 115 at gaps of 0.003 and 0.0003 ([Section 8](#8-where-the-peak-of-double-descent-goes), one draw of the inputs). |
| Depth separation | open | every network here has two hidden layers. |
| Skip and norm | open | no network here has a skip connection or a normalisation. |
| Weight decay | measured | with weight decay 0.001 the network fitted both labels down to a gap of 0.01 and answered near the mean at 0.003 and 0.001 ([Section 6](#6-the-two-copies-moved-apart), one seed, one setting). The predicted gap was wrong. For the sum of waves with near copies, ridge of strength 0.001 cut the error (5.82 against 13.9) and stayed 13 times above merging; the prediction of a factor of two failed ([Section 9](#9-what-to-do-about-contradicting-labels)). |
| Flat minima | open | not studied here. |
| Pruning | open | not studied here. |
| Forgetting | open | not studied here. |
| Edge of stability | measured | under plain gradient descent at rate 0.01 the score at the contradicted input swung while rate × sharpness sat at 2, and at rate 0.005 it did not ([Section 5](#5-what-cross-entropy-does), one seed). |
| Same kernel | open | not studied here. For a model that is linear in its weights, two equal inputs give two equal rows of the kernel, so its weakest strength is zero at any size. |

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-double-descent/contradicting-labels/contradicting_labels.ipynb
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=300 book/connection-to-double-descent/contradicting-labels/contradicting_labels_followup.ipynb
```

The notebook runs in about two minutes on a laptop processor, with no graphics
card. It checks the proved statements with `assert` and prints `[PASS]` for each. For each
hypothesis it prints `prediction held` or `prediction failed` against the text in
[`PREDICTIONS-contradicting-labels.md`](PREDICTIONS-contradicting-labels.md), which was written before the runs (two addenda
are marked as written after the first run, and say why). Every number on this page is in
its stored output and in [`contradicting_labels_results.json`](contradicting_labels_results.json). The notebook also says
which of its checks cannot fail. The follow-up notebook takes about four minutes; its numbers are in
`contradicting_labels_followup_results.json`.

## Check yourself

1. One input has the labels 0, 0, 0 and 4. What does a model trained with a squared loss
   answer there, what is the loss at the floor, and which label has the largest miss?
2. Two labels differ by 1 and their inputs are 0.001 apart. What slope does a model need to
   fit both? A model with a slope limit of 200 is trained on them: what is the least loss it
   can have on the two points?
3. A training loss with cross-entropy stops at 1.386 on a data set where one input occurs
   twice, once with yes and once with no, and every other point is fitted. Is the model too
   small?

**Answers.** (1) The mean, 1. By
`loss_equals_the_spread_exactly_when_the_model_gives_the_mean_label` the loss is the
spread, `1 + 1 + 1 + 9` = 12. By `the_label_with_fewer_copies_is_farther_from_the_mean_label`
the label 4, which has one copy against three, is the farthest: 3 against 1. (2) By
`fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap`, `1 / 0.001` = 1000.
With a slope limit of 200 the slope covers `200 × 0.001` = 0.2, the shortfall is 0.8, and by
`two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover` the
loss is at least `0.8² / 2` = 0.32. (3) No. By `one_yes_and_one_no_cost_at_least_two_log_two`
no model gets below `2 log 2` = 1.386 on that pair.

## Key takeaways

**The big picture.** A contradiction in the data is not a problem for the model to solve.
It splits the loss into a part the model can change and a part it cannot, and the model's
answer is the average.

**One line per result.**

- **Theorem 1.** Squared loss = loss against the mean labels + spread inside the inputs.
  The floor is the spread, a model reaches it only at the mean labels, and no size of model
  gets under it.
- **The gradient at the floor.** The samples' gradients cancel and do not vanish.
- **Theorem 2.** With cross-entropy the best probability is the share of each label, the
  floor is finite and is reached, and a clean label has no floor that is reached.
- **Theorem 3.** Two labels a gap apart cost at least half the square of what the slope
  limit times the gap does not cover. Fitting both needs a slope of the difference over the
  gap, and weights as long as the difference over the distance of the features.
- **Which label is wrong.** A model at the floor cannot say: both misses are half the gap.
  A count can, and so can a label from outside or an assumed slope limit.
- **What tells them apart.** One more input that differs between the two points lets a model
  fit both, with a slope of the difference of the labels over the gap. Where two answers to
  one question came from two sources, the source is such an input.

- **Double descent.** Exact copies move the wall to the number of different inputs and
  are fitted as their means. Near copies leave the wall at the number of points, raise it,
  and fill the stretch between the two counts with error that grows a hundredfold for a gap
  ten times smaller.
- **What to do.** Group by input and compute the spread before training. Merge copies and
  near copies into their means; do not drop one, and do not count on a little weight decay.
  Name the wrong label with a count or with a small model, never with a model that fits
  everything. If most labels are right, the absolute loss ignores the few that are not.
- **The two distances.** A squiggly line can come near both labels. The loss measures the
  vertical distance, and that has a floor.

## Our contributions

No new result: the theorems are known facts about squared loss and cross-entropy; several failed predictions and some numbers measured here belong to this book.

- **Negative result.** Predictions written before the runs said that the network's score at a doubled input would stay within 0.05 of zero (it was +1.14 at step 2 000), that the weight norm of the wave fit would grow 5 to 20 times for each tenfold shrink of the gap (it grew 1.34 times from 0.1 to 0.01), and that the network with weight decay would already give up at a gap of 0.01 (it fitted both labels there, with a slope of 94). **failed**.
- **Negative result.** Three more predictions were wrong: near copies would show no second peak at 10 features (the error there was 4.6 to 11.4 times the error at 8), the slope rule would flag only the five planted pairs (it also flagged about 61 others a draw), and ridge of strength 0.001 would come within a factor of two of merging (it was 13 and 148 times worse). **failed**.
- **New measurement.** With each of 10 inputs given twice, the test error of least squares on waves peaks at 10 features, the number of different inputs, in 30 of 30 draws of the inputs. With 60 features and copies 0.003 apart, keeping the pairs gave a median error of 13.9 and merging them 0.446 (30 draws of the inputs, 200 of the noise). **measured**.
- **New proof in Lean.** The split of squared loss into the loss against the mean label and the spread within inputs, and the lower bound for two labels a gap apart; the proofs checked by Lean (`loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread`, `two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover`) were written for this book. **proved**.
- **Negative result.** Follow-up predictions that failed: an eighth of the rate would swing less than a tenth as much and reach the floor in 20 000 steps (it had not arrived), a stronger weight decay would give up at a larger gap (the largest gaps were 0.006, 0.003 and 0.006), 5 000 steps were enough for the giving up at 0.003 (with 20 000 the network fitted both labels), and the difference-based noise estimate would be 0.035 to 0.1 (it was 0.112). **failed**.
- **New measurement.** At rate 0.01 the swing of the score at a contradicted input sits at rate × sharpness 1.97, and at half the rate the two points reach `2 log 2` to 0.00003. **measured**.
- **New measurement.** A network told the source of each answer, on 20 planted contradictions among 40 inputs: error 0.0016 against 0.115 when the second source follows another rule, 0.0095 against 0.127 when it makes random errors, and no gain from a tag decided by a coin (0.170; median of 10 draws). **measured**.
- **Known.** The conditional mean minimises squared loss and what is left is the pure error of regression textbooks; cross-entropy is least at the empirical frequency of each label, and label smoothing is from Szegedy and others (2016) [@szegedy2016rethinking].

## Bibliography

- [@soudry2018implicit]
- [@szegedy2016rethinking]
