# How steep a network can be, and what that slope costs

**Proofs:** [`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean), [`Temperature.lean`](Temperature.lean), [`TemperatureAndBoundary.lean`](TemperatureAndBoundary.lean), [`SignedDistance.lean`](SignedDistance.lean), [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean), [`Activations.lean`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean), [`WholeVectorsAndCooling.lean`](WholeVectorsAndCooling.lean).
**Experiments:** [`network_slope.ipynb`](network_slope.ipynb), with the [predictions](PREDICTIONS-network-slope.md) written before the first run, and [those for Theorems 20 and 21](PREDICTIONS-network-slope-proved-theorems.md), added later.
**In the repository:** the shorter chapter [The slope of a network](../the-slope-of-a-network/README.md) tells the first part of the same story.

> **Why it matters.** Knowing the steepest a network can be bounds how much its answer can change when
> its input does.
>
> **Where it fits.** The full page behind [The slope of a network](../the-slope-of-a-network/README.md).
> [The distance field](../the-distance-field/README.md) turns to shapes.

> A network is no steeper than the product of the sizes of its layers. A
> classifier with a slope limit cannot change its answer unless the input
> moves by at least its lead divided by that slope. That number can be
> computed for any input of a plain network, and it says how small an
> adversarial change can be. Temperature divides the lead and the slope
> alike: it changes how sure the model sounds and how varied its samples
> are, never which answer it ranks first.

**How to read this page.** Sections 1 and 2 say what is asked and fix the words.
Section 3 is an example you can do by hand. Sections 4 and 5 are about the slope of a
stack of layers, forward and back. Section 6 is about adversarial examples, Section 7
about temperature, Section 8 about spectral normalisation and Section 9 about two
other places where a slope limit turns up. Section 10 has two exact facts about
certificates and Section 11 says what to do. If you only want something to do, read
Section 3 and then Section 11.

**Prerequisites.** The chapter [Slope](../../the-squiggly-line-theorem/slope/README.md):
a line is near a point only by being steep. Vectors, matrices and derivatives are
enough for the rest.

**Markers.** **Proved**: a Lean theorem, named. **Measured**: a number from the
notebook, run once with one seed. **Argued**: a reason in words. **Recollected**:
from the literature, not checked here. **Open**: not known.

## 1. The question

The chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) proves
`vertical / √(1 + K²) ≤ nearest ≤ vertical`, where `K` is the slope limit of the model.
A model can be near a data point only by being steep. For a classifier the same fact
reads the other way: a steep classifier can have its boundary close to an input, so a
small change of the input can flip the answer. Such a changed input is an
**adversarial example** (**recollected**: Szegedy and others 2013 [@szegedy2014intriguing]).
The chapter [The dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md)
treats why training leaves boundaries that close. This page asks two narrower things.
How small can the change possibly be, given the weights? And what does the temperature
of a softmax do to that?

## 2. Setting and notation

| The book's word | Standard name | What it is |
|---|---|---|
| slope limit `K` | Lipschitz constant | outputs move at most `K` times as far as inputs |
| size of a layer | spectral norm, operator norm, largest singular value | the most the weight matrix stretches any vector |
| score | logit | the number before the softmax |
| lead | margin | the score of the top answer minus the score of another |
| certified radius | certificate | lead divided by the slope limit of the lead |
| temperature `T` | temperature | the scores are divided by `T` before the softmax; `β = 1 / T` |

A **ReLU** is `max(x, 0)`. Lengths are Euclidean unless said otherwise. In the Lean
statements `RUN_LAYERS` feeds a state through a list of layers in order,
`LipschitzWith K f` says `f` has slope limit `K`, `‖weights‖` is the size of a matrix,
and `APPLY_SOFTMAX scores i` is the share of answer `i`.

## 3. An example you can do by hand

Two inputs, one hidden layer and one score. The weights of the first layer are
`diag(3, 1)`, then a ReLU on each coordinate, then a readout `(0.8, −0.6)`. So

```
score(x) = 0.8 · relu(3 x1) − 0.6 · relu(x2)
```

A positive score means "yes". Take the input `(1, 1)`.

1. **Score.** `0.8 × 3 − 0.6 × 1 = 1.8`.
2. **Sizes.** The first layer stretches by at most 3. The ReLU by at most 1. The
   readout by at most `√(0.8² + 0.6²) = 1`. The product is 3.
3. **Certificate.** No move shorter than `1.8 / 3 = 0.6` can make the answer "no".
4. **Truth.** Near `(1, 1)` both units are on, so the score is `2.4 x1 − 0.6 x2`,
   with gradient length `√6.12 ≈ 2.47`. The nearest "no" is `1.8 / 2.47 ≈ 0.73` away.

The certificate is safe and a little pessimistic: 0.6 against 0.73.

Now two things that look like they should help. **Divide the first layer by 3.** The
slope falls from 3 to 1, but the score falls from 1.8 to 0.6 with it, and the
certificate is `0.6 / 1 = 0.6` again. **Use temperature 2.** The score becomes 0.9,
the slope 1.5, and the certificate is still 0.6. The share of "yes" (against a second
score of 0) falls from 0.86 at temperature 1 to 0.61 at temperature 4. So neither
moves the boundary. Only the ratio of lead to slope matters, and a robust network is
one that was *trained* to have a large ratio.

![Left: the plane of the two inputs. The region where the score is at most zero is shaded grey, bounded by a purple line. A green circle of radius 0.60 around the input (1, 1) does not touch the grey region; a blue segment of length 0.73 reaches its nearest point. Right: the four stages input, weights of size 3, ReLU of slope 1 and readout of size 1, then the slope bound 3, the certified radius 0.6, and the same radius after dividing the first layer by 3 or the score by 2.](certified-radius-by-hand.png)

*Drawn by the section "Diagrams" of the notebook. **Measured** by bisection over 200,000
directions: the nearest flip is at 0.7276, which is `1.8 / √6.12`.*

## 4. The slope of a network is a product

### Theorem 1. The sandwich for a network

*In plain words:* a network can be nearer to a data point than its vertical error only
by the factor `√(1 + P²)`, where `P` is the slope of the readout times the slopes of
all the layers.

**Uses these theorems of the repository:** `network_slope_is_at_most_product_of_layer_slopes`, `vertical_error_is_at_most_stretch_times_nearest_distance`.

```lean
theorem vertical_error_of_network_is_at_most_stretch_times_nearest_distance
    {Features : Type*} [SeminormedAddCommGroup Features]
    {layers : LayerStack Features}
    {slopes : List SlopeLimit}
    (each_layer_has_its_slope :
      List.Forall₂ (fun layer slope => LipschitzWith slope layer)
        layers slopes)
    {readout : Features → ℝ}
    {readout_slope : SlopeLimit}
    (readout_is_bounded : LipschitzWith readout_slope readout)
    (data_point : DataPoint Features) :
    let network : Model Features := readout ∘ RUN_LAYERS layers
    let vertical_error   := GET_VERTICAL_ERROR network data_point
    let nearest_distance := GET_NEAREST_DISTANCE network data_point
    let total_slope : ℝ  := ((readout_slope * slopes.prod : SlopeLimit) : ℝ)
    let stretch          := √(1 + total_slope ^ 2)  -- Pythagoras: 1 across, total_slope up
    vertical_error ≤ stretch * nearest_distance := by
```

*Read aloud:* if each layer and the readout has its own slope limit, the vertical
error is at most the stretch of their product times the nearest distance.

*Why it is true.* The layers composed have slope at most the product (Theorem 2). The
readout multiplies in its own. The sandwich of the chapter Slope then applies to the
whole network: moving sideways by `d` changes the output by at most `P d`, so the
nearest point of the graph cannot be much nearer than the point straight above.

![Vertical error against the square root of one plus P squared times the nearest distance, both on log scales, 600 points from 30 random networks. Every blue dot is on or below the green line of equality; the grey dots of the control, which leaves out the stretch, lie above it.](vertical-error-against-stretched-nearest-distance.png)

*Check 1 (**measured**): 30 random one-input ReLU networks, 600 data points, largest
violation below zero. The control, the claim without the stretch (vertical ≤ nearest),
is violated by up to 1.16.*

> **Key takeaway.** Nearness to the data is bought with slope, and the slope of a network is at most the product over its layers.

### Theorem 2. A network is no steeper than the product of its layers

*In plain words:* slopes multiply along a chain.

```lean
theorem network_slope_is_at_most_product_of_layer_slopes
    {layers : LayerStack State}
    {slopes : List SlopeLimit}
    (each_layer_has_its_slope :
      List.Forall₂ (fun layer slope => LipschitzWith slope layer)
        layers slopes) :
    let network       := RUN_LAYERS layers
    let slope_product := slopes.prod  -- slopes multiply when functions are composed
    LipschitzWith slope_product network := by
```

*Read aloud:* if every layer in the list has its slope limit, then running them one
after another has the product of the limits.

*Why it is true.* Induction on the list. No layers is the identity, of slope 1. One
more layer that stretches by at most `k`, followed by a stack that stretches by at
most `K`, stretches by at most `K k`.

This is an upper bound, and usually a loose one. **Measured**, 20 random ReLU networks
at each depth: the steepest slope found, divided by the product, had median 0.84 at one
layer, 0.14 at three and 0.0082 at six (hypothesis H6, that it is below 0.2 at depth 6,
**held**). The measured slope is itself a sample, so it is a lower estimate of the true
one. The control, identity weights with activation `2·relu` and a claimed product of 1,
measured 4.

The product is also what the best-known bounds on test error for deep networks are
written in (**recollected**: Bartlett, Foster and Telgarsky 2017 [@bartlett2017spectrally]).

![Three panels. Left: measured slope over the product against the number of layers from 1 to 6, on a log scale; every purple dot is below the green line at 1 and the black median falls with depth; one orange cross for the control is above the line. Middle: a ReLU and, dashed, twice a ReLU. Right: a histogram of the slope of one layer over the size of its weights, all at 1 for tanh and at 3 for the control of 3 tanh.](network-slope-is-at-most-the-product.png)

*Checks 2 to 4 of the notebook, for this theorem and the next two.*

> **Key takeaway.** Deep random networks are far flatter than the product says. The bound is safe, not sharp.

### Theorem 3. A ReLU has slope at most one

```lean
theorem relu_slope_is_at_most_one :
    let slope_limit : SlopeLimit := 1
    LipschitzWith slope_limit fun input : ℝ => max input 0 := by
```

*Read aloud:* one ReLU on one number has slope limit one.

*Why it is true.* `max(x, 0)` never changes by more than `x` does.

*Figure:* the middle panel above. **Measured** on 100,000 pairs: largest ratio 1.000;
the control `2·relu` gives 2.000 (twice the first number by the code, so true by
construction and not evidence). The theorem is for one number. A ReLU applied to each
coordinate of a vector is the statement below.

> **Key takeaway.** A fold costs no slope.

**On a whole vector** (**proved**). A ReLU applied to every coordinate has slope limit one, and no
smaller number works when there is a coordinate at all
(`no_smaller_slope_limit_holds_for_relu_on_a_vector`).

```lean
theorem relu_on_a_whole_vector_has_slope_limit_one
    {Index : Type*} [Fintype Index] :
    LipschitzWith 1 (APPLY_RELU_TO_EVERY_COORDINATE (Index := Index)) := by
```

*Read aloud:* the coordinate-wise ReLU moves its output by at most as far as the input moved.

*Why it is true.* Each coordinate moves by at most its input's move, so the sum of squares does too.

*Figure:* the middle panel above is one coordinate of it.

> **Key takeaway.** A whole layer of ReLUs costs no slope either, however wide it is.

### Theorem 4. A layer is no steeper than the size of its weights

```lean
theorem layer_slope_is_at_most_weight_size
    {Inputs Hidden Outputs : Type*}
    [SeminormedAddCommGroup Inputs] [NormedSpace ℝ Inputs]
    [SeminormedAddCommGroup Hidden] [NormedSpace ℝ Hidden]
    [PseudoEMetricSpace Outputs]
    (weights : Inputs →L[ℝ] Hidden)
    {activation : Hidden → Outputs}
    (activation_has_slope_one : LipschitzWith 1 activation) :
    let layer : Inputs → Outputs := activation ∘ weights
    let weights_size             := ‖weights‖₊
    LipschitzWith weights_size layer := by
```

*Read aloud:* weights followed by an activation of slope one have slope at most the
size of the weights.

*Why it is true.* The weights stretch by at most their size, and the activation does
not stretch at all.

*Figure:* the right panel above. **Measured** on 300 random matrices with `tanh`,
along the top singular direction near zero: the ratio to the size reached 1.000 and
did not pass it. The control `3·tanh` gave 3.000.

So, for a network of weight layers and ReLUs, `slope ≤ product of the sizes of the
weight matrices`. The step for a whole vector of ReLUs is **proved** above
(`relu_on_a_whole_vector_has_slope_limit_one`). Biases do not enter.

> **Key takeaway.** You can read a slope bound off the weights: one largest singular value per layer, multiplied.

## 5. The way back

Backpropagation sends the error back through the layers in reverse.

### Theorem 5. Backpropagation runs the layers in reverse

```lean
theorem backpropagation_runs_the_layers_in_reverse
    (second_map : Middle →L[ℝ] Target)
    (first_map : Source →L[ℝ] Middle) :
    let transpose_of_both    := adjoint (second_map ∘L first_map)
    let transpose_in_reverse := adjoint first_map ∘L adjoint second_map
    transpose_of_both = transpose_in_reverse := by
```

*Read aloud:* the transpose of "first one map, then another" is the two transposes in
the other order.

*Why it is true.* Both sides are what you get by moving the two maps across an inner
product one at a time, and the second map moves first.

*Figure:* the left panel of the figure under Theorem 6.

> **Key takeaway.** The way back uses the same weights, turned round and in the opposite order.

### Theorem 6. The gradient coming back is bounded by the same product

```lean
theorem gradient_coming_back_is_at_most_the_same_product
    (second_map : Middle →L[ℝ] Target)
    (first_map : Source →L[ℝ] Middle) :
    let size_of_transpose := ‖adjoint (second_map ∘L first_map)‖
    let product_of_sizes  := ‖second_map‖ * ‖first_map‖
    size_of_transpose ≤ product_of_sizes := by
```

*Read aloud:* the size of the way back is at most the product of the sizes of the two
maps.

*Why it is true.* A map and its transpose have the same size, and sizes multiply when
maps are composed.

![Left: the largest error of the transpose identity over 500 random pairs, on a log scale: zero in reverse order, about 10 in the same order. Right: histogram of the size of the way back over the claimed bound: never above 1 with the product of sizes, and often above 1 when the root mean square singular value is used instead.](gradient-coming-back-through-two-maps.png)

*Checks 5 and 6 (**measured**, 500 pairs): the reverse order was exact; the same order
was wrong by at least 3.38. The ratio to the product never passed 1. The control, the
root mean square singular value in place of the size, reached 3.02.*

Both theorems are for two linear maps. So a product of sizes well below one forces a
small gradient at the start of the chain (**argued** for a deep ReLU network, where the
maps in the chain are the weights with some units switched off). A product well above
one only *permits* a large gradient; it does not force one. The file
[`VanishingGradients.lean`](../../fundamentals-signals-through-depth/signals-through-depth/VanishingGradients.lean)
and the chapter [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md)
follow this through depth.

> **Key takeaway.** Slope forwards and gradient backwards are held down by the same product.

## 6. Adversarial examples

### Theorem 7. Flipping a classifier takes a move of at least lead over slope

```lean
theorem flipping_a_classifier_needs_a_move_of_score_over_slope
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {model : Inputs → ℝ}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {input other_input : Inputs}
    (score_has_flipped : model other_input ≤ 0) :
    let score         := model input
    let allowed_score : ℝ := slope_limit * dist input other_input  -- the score cannot change faster than the slope
    score ≤ allowed_score := by
```

*Read aloud:* if the score is zero or less at another input, then the score here was
at most the slope limit times the distance to it.

*Why it is true.* A score of slope `K` changes by at most `K` per unit of distance.
To fall from `s` to 0 it needs a distance of at least `s / K`.

With ten answers, apply it to each difference `score of the top − score of answer j`.
That difference is one score with its own readout: the difference of two rows of the
last matrix. The certified radius of an input is the smallest of the nine ratios.
(The theorem is for one score; that no other answer overtakes within the smallest of the
ratios is **proved** below, `lead_over_every_other_class_certifies_the_answer`, given a slope
limit for each gap.)

```python
import numpy as np

def certified_radius(weights, scores):
    """weights: the weight matrices of a ReLU network, first to last. scores: its logits."""
    earlier = np.prod([np.linalg.norm(W, 2) for W in weights[:-1]])   # spectral norms
    top = scores.argmax()
    return min((scores[top] - scores[j]) / (np.linalg.norm(weights[-1][top] - weights[-1][j]) * earlier)
               for j in range(len(scores)) if j != top)
```

![Three panels, one for each way of training a digit classifier. Each has the certified radius across and the flip distance found by an attack up, on log scales. Every dot lies above the green line of equality. The dots of the spectral norm network lie closest to the line and furthest to the right.](no-flip-inside-the-certified-radius.png)

*Check 7 (**measured**): three ReLU classifiers (64, 128, 128, 10) on scikit-learn's 8×8
digits, pixels in `[0, 1]`. For every test image read right (475 to 487 of 497), the
attack never found a flip inside the certified ball; the smallest excess was 0.0026.
On a linear classifier the certificate and the attack agree (median ratio 1.0007), and
the control, half the true slope claimed, put the certificate above the attack on 100%
of images. The attack is projected gradient ascent with bisection: it finds an upper
limit on the flip distance, not the exact one.*

> **Key takeaway.** Lead over slope is a guarantee: no attack of any kind gets inside it.

**With many classes: the minimum over answers** (**proved**). Give each other class the gap
between the answer's score and its score, with a slope limit for that gap. A move shorter than
gap over limit, for every other class, leaves the answer on top.

```lean
theorem lead_over_every_other_class_certifies_the_answer
    {Inputs Classes : Type*} [PseudoMetricSpace Inputs]
    (scores : Inputs → Classes → ℝ)
    (answer : Classes)
    (slope_limits : Classes → SlopeLimit)
    (gaps_have_slope_limits : ∀ other, other ≠ answer →
      LipschitzWith (slope_limits other)
        fun input => scores input answer - scores input other)
    (input moved : Inputs)
    (move_is_short : ∀ other, other ≠ answer →
      slope_limits other * dist input moved
        < scores input answer - scores input other) :
    ∀ other, other ≠ answer → scores moved other < scores moved answer := by
```

*Read aloud:* if the move times each gap's slope limit is below that gap, no other class overtakes.

*Why it is true.* No gap can fall faster than its limit allows.

### Theorem 8. The worst small nudge of a linear score

*In plain words:* move every input by `ε` in the direction of the sign of its weight.
The score moves by `ε` times the sum of the sizes of the weights.

```lean
theorem worst_small_nudge_moves_the_score_by_size_times_summed_weights
    (weights : Coordinates → ℝ)
    (input : Coordinates → ℝ)
    (nudge_size : ℝ) :
    let nudged_input : Coordinates → ℝ :=
      fun i => input i + nudge_size * SignType.sign (weights i)
    let score_before        := GET_LINEAR_SCORE weights input
    let total_weight_size   := ∑ i, |weights i|
    let score_after         := GET_LINEAR_SCORE weights nudged_input
    let predicted_score     := score_before + nudge_size * total_weight_size
    score_after = predicted_score := by
```

*Read aloud:* the score after the nudge is the score before plus the nudge size times
the sum of the absolute weights.

*Why it is true.* Each term `weight × input` gains `ε × |weight|`.

*Figure:* the green line of the figure under Theorem 9.

> **Key takeaway.** One tiny step on every input, all in the right direction, adds up.

### Theorem 9. No nudge of that size does more

```lean
theorem no_nudge_moves_the_score_by_more
    (weights : Coordinates → ℝ)
    (input : Coordinates → ℝ)
    (nudge : Coordinates → ℝ)
    {size_limit : ℝ}
    (nudge_is_small : ∀ i, |nudge i| ≤ size_limit) :
    let nudged_input : Coordinates → ℝ := fun i => input i + nudge i
    let score_change :=
      |GET_LINEAR_SCORE weights nudged_input - GET_LINEAR_SCORE weights input|
    let largest_change := size_limit * ∑ i, |weights i|
    score_change ≤ largest_change := by
```

*Read aloud:* if no input moves by more than the limit, the score moves by at most the
limit times the sum of the absolute weights.

*Why it is true.* The change is the sum of `weight × nudge`, and each term is at most
`limit × |weight|`.

![The change of the score against the number of inputs, from 1 to 4096, on log scales, for nudges of 0.01 per input. The green line of the sign nudge grows in proportion to the number of inputs, to about 3. The grey line, the best of 2,000 random nudges, grows about as the square root and ends near 0.26.](worst-nudge-grows-with-the-number-of-inputs.png)

*Checks 8 and 9 (**measured**): with weights drawn at size 0.1 and `ε = 0.01`, the
sign nudge moves the score by 0.011 with 16 inputs and 3.3 with 4096, while the best of
2,000 random nudges reaches 0.26. The formula was exact to `8e-16`; the control, all
inputs up, was off by up to 166%. Over all 4096 corners in 12 dimensions none passed
the bound. A nudge 5% too large did, which is true by construction: it is the same
number times 1.05.*

With many inputs the sum is large even when each weight is small. That is the usual
account of why images can be changed invisibly (**recollected**: Goodfellow, Shlens
and Szegedy 2015 [@goodfellow2015explaining]). The two theorems limit the nudge per
input; Theorem 7 limits the Euclidean length. They are different balls.

> **Key takeaway.** Random noise is a poor test of robustness: in high dimensions it misses the worst direction by a wide margin.

## 7. Temperature

Sampling at temperature `T` means taking the softmax of the scores divided by `T`.

### Theorem 10. A larger score has a larger share

**Uses this theorem of the repository:** `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem larger_score_has_larger_share
    (scores : Classes → ℝ)
    (first_class second_class : Classes) :
    let first_share   := APPLY_SOFTMAX scores first_class
    let second_share  := APPLY_SOFTMAX scores second_class
    let share_order   := first_share ≤ second_share
    let score_order   := scores first_class ≤ scores second_class
    share_order ↔ score_order := by
```

*Read aloud:* one share is at most another exactly when its score is.

*Why it is true.* Both shares are divided by the same total, and `exp` is increasing.

*Figure:* the left panel of the figure under Theorem 11: the three curves keep their order.

> **Key takeaway.** Softmax keeps the order of the scores.

### Theorem 11. Temperature never changes the ranking

**Uses this theorem of the repository:** `larger_score_has_larger_share`.

```lean
theorem temperature_never_changes_the_ranking
    {temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (scores : Classes → ℝ)
    (first_class second_class : Classes) :
    let cooled_scores : Classes → ℝ := fun class_index => scores class_index / temperature
    let cooled_first   := APPLY_SOFTMAX cooled_scores first_class
    let cooled_second  := APPLY_SOFTMAX cooled_scores second_class
    let first_share    := APPLY_SOFTMAX scores first_class
    let second_share   := APPLY_SOFTMAX scores second_class
    let cooled_order   := cooled_first ≤ cooled_second
    let share_order    := first_share ≤ second_share
    cooled_order ↔ share_order := by
```

*Read aloud:* for a positive temperature, the order of the shares is the same before
and after.

*Why it is true.* Dividing all scores by the same positive number keeps their order,
and Theorem 10 carries the order to the shares.

Since this holds at every input, the top answer is the same everywhere, so the boundary
between answers does not move and no flip distance changes (**argued**). The
certificate does not change either: lead and slope are both divided by `T`
(**proved**, [Theorem 20](#theorem-20-cooling-or-warming-a-model-changes-no-certificate)).
**Temperature is not a defence.**

What it does change is confidence. That is why it is used to repair overconfidence
(**recollected**: Guo and others 2017 [@guo2017calibration]). One reason for the
overconfidence is that cross-entropy keeps asking for a larger lead on a training
point it already gets right (**argued**; see the chapter
[Cross-entropy](../../fundamentals-classification/cross-entropy/README.md)).

![Left: the shares of three scores against temperature on a log scale; the top share falls from 1 towards one third and the other two rise towards it, and no two curves cross. Right: share read right against confidence on the test images; the grey curve at temperature 1 lies below the line of honest confidence, and the purple curve at the fitted temperature 2.16 lies close to it.](temperature-keeps-the-order-and-changes-the-confidence.png)

*Checks 10 and 11 (**measured**): no disagreement in 10,000 pairs; a negative
temperature disagreed in all 10,000. On 497 test images, 41 temperatures from 0.1 to 10
changed no top answer; the control, a different temperature for each answer, changed 21.
Hypothesis H4 **held**: fitted on 300 validation images the temperature was 2.16, the
test cross-entropy fell from 0.219 to 0.140 (36%), the expected calibration error from
0.039 to 0.012, and no prediction changed.*

> **Key takeaway.** Temperature changes how sure the model sounds, and nothing about what it answers first or how easily it is flipped.

### Theorem 12. The average score rises with `β`, cross-multiplied

```lean
theorem average_score_rises_as_temperature_falls_cross_multiplied
    (scores : Answers → ℝ)
    {lower higher : ℝ}
    (lower_le_higher : lower ≤ higher) :
    let lower_side :=
      (∑ i, scores i * exp (lower * scores i))
        * (∑ j, exp (higher * scores j))  -- score total at `lower`, times weight total at `higher`
    let higher_side :=
      (∑ i, scores i * exp (higher * scores i))
        * (∑ j, exp (lower * scores j))  -- score total at `higher`, times weight total at `lower`
    lower_side ≤ higher_side := by
```

*Read aloud:* the average score at the lower `β`, written without division, is at most
that at the higher.

*Why it is true.* Pair every two answers. Of the two, the better one gains more share
from a larger `β`, so every pair pushes the average up or leaves it.

*Figure:* the left panel of the figure under Theorem 14.

> **Key takeaway.** A colder softmax never has a lower average of its own score.

### Theorem 13. A colder sampler picks better answers on average

**Uses this theorem of the repository:** `average_score_rises_as_temperature_falls_cross_multiplied`.

```lean
theorem colder_sampler_picks_better_on_average [Nonempty Answers]
    (scores : Answers → ℝ)
    {lower higher : ℝ}
    (lower_le_higher : lower ≤ higher) :
    let lower_average :=
      ∑ i, APPLY_SOFTMAX (fun j => lower * scores j) i * scores i
    let higher_average :=
      ∑ i, APPLY_SOFTMAX (fun j => higher * scores j) i * scores i
    lower_average ≤ higher_average := by
```

*Read aloud:* the average score of a sample never falls as `β` rises.

*Why it is true.* Divide Theorem 12 by the two totals, which are positive.

"Better" means by the score that is sampled from. Another measure of quality, such as
whether the answer is correct, can fall (**measured** below).

**The entropy does not rise as a softmax is cooled** (**proved**). Here `β` is one over the
temperature.

```lean
theorem entropy_of_a_softmax_does_not_rise_as_it_is_cooled
    {Answers : Type*} [Fintype Answers] [Nonempty Answers]
    (scores : Answers → ℝ) :
    AntitoneOn (GET_SOFTMAX_ENTROPY scores) (Set.Ici 0) := by
```

*Read aloud:* for `β` from zero upwards the entropy of the shares never goes up.

*Why it is true.* Its slope in `β` is `−β` times the variance of the score.

*Figure:* the left panel of the figure under Theorem 14, where the dashed second quality falls while the score rises.

> **Key takeaway.** "Better" means better by the model's own score, not by a quality you measure separately.

### Theorem 14. A cold softmax puts nearly all its share on the top score

**Uses this theorem of the repository:** `softmax_shares_add_to_one`.

```lean
theorem cold_softmax_picks_the_top_score
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_miss    := 1 - APPLY_SOFTMAX cold_scores top
    let bound       :=
      (Fintype.card Choices - 1) * exp (-gap / temperature)  -- each of the other choices has share at most exp (-gap / temperature)
    top_miss ≤ bound := by
```

*Read aloud:* if the top score leads every other by at least `gap`, its share misses
one by at most `(number of answers − 1) · exp(−gap / T)`.

*Why it is true.* Each other answer has share at most `exp(−gap / T)`, and there are
that many of them.

![Three panels for the scores 3, 1 and 0. Left: the average score rises from 1.33 to 3 as beta grows, while the average of a second, different quality, dashed, falls from 0.4 to 0. Middle: the entropy falls from 1.1 to 0. Right: the share not on the top score against temperature, on a log scale, always under its green bound.](colder-sampling-picks-better-and-varies-less.png)

*Checks 12 to 14 (**measured**): over 500 score vectors of 20 answers, the average
score never fell along 161 values of `β` from 0 to 8; the control, the average of an
unrelated quality, fell by up to 0.096 in one step. The cross-multiplied form held in
2,000 draws; with its sides swapped it failed, which is true by construction (the
same difference with the sign turned). The cold bound held in 2,000 draws; the
control without the factor `n − 1` was broken by 0.42. Hypothesis H5, that the entropy
(the usual measure of diversity) never rises with `β`, **held** on all 500 vectors. It
is not a Lean theorem.*

So one dial moves quality and diversity. The quality half is proved at every step. Of
the diversity half only the cold end is proved: with a unique top score the samples
become nearly all the same. The chapter
[Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)
goes further into the cold end.

> **Key takeaway.** Turning the temperature down buys a higher score by the model's own reckoning and pays with variety.

## 8. Holding every layer at size one

### Theorem 15. Spectral normalisation gives size one

*In plain words:* divide a weight matrix by its own size and the result has size at
most one, and exactly one if the matrix is not zero.

```lean
theorem normalised_layer_size_is_at_most_one
    (weights : Inputs →L[ℝ] Outputs) :
    let size := ‖NORMALIZE_SPECTRALLY weights‖  -- kept whole: naming the layer first changes how Lean reads the norm
    let unit_size : ℝ := 1
    size ≤ unit_size := by
```

```lean
theorem normalised_layer_size_equals_one
    {weights : Inputs →L[ℝ] Outputs}
    (weights_ne_zero : weights ≠ 0) :
    let size := ‖NORMALIZE_SPECTRALLY weights‖  -- kept whole: naming the layer first changes how Lean reads the norm
    let unit_size : ℝ := 1
    size = unit_size := by
```

*Read aloud:* the normalised layer has size at most one; if the layer was not zero,
exactly one.

*Why it is true.* A norm scales with its argument, so the norm of `W / ‖W‖` is
`‖W‖ / ‖W‖`.

Doing this at every step of training is spectral normalisation (**recollected**: Miyato
and others 2018 [@miyato2018spectral]). Then the product of Theorem 2 is one by construction, and the lead
alone, over the readout difference, gives the certificate.

![The size of each of the three weight matrices after training, for the plain, weight decay and spectral norm networks. The plain sizes are about 4.9, 6.0 and 2.4, weight decay only slightly lower, and spectral norm exactly 1.](sizes-of-the-layers-after-training.png)

*Check 15 (**measured**): 200 random matrices had size 1 after division to `7e-16`;
the zero matrix, outside the second theorem, has size 0.*

![Left: median certified radius and median flip distance found by attack for three ways of training. Plain: 0.20 and 0.41. Weight decay: 0.19 and 0.40. Spectral norm: 0.45 and 0.57. Right: the share of test images read right and certified up to each radius; the spectral norm curve lies far to the right of the other two, which coincide.](certified-radius-by-way-of-training.png)

*Three hypotheses, written before the run (**measured**, one seed, one data set). The
typical test image has length 3.86 in the units of the radius.*

| training | accuracy | median certificate | median attack | certified to 0.5 |
|---|---|---|---|---|
| plain | 95.8% | 0.197 | 0.405 | 0% |
| weight decay 0.1 | 95.6% | 0.195 | 0.395 | 0% |
| spectral norm | 98.0% | 0.455 | 0.565 | 39% |

- **H1 failed.** The plain certificate was predicted to be at least 3 times below what
  an attack finds. It was 2.04 times below.
- **H2 failed.** Spectral normalisation was predicted to raise the certificate at least
  5 times at a loss of at most 5 points. It raised it 2.3 times, and accuracy rose by
  2.2 points.
- **H3 failed.** Weight decay was predicted to double the certificate. It did nothing
  (0.99 times). This decay shrank the sizes by less than a tenth.

The direction of H2 held and its size did not. The certificate of the spectral norm
network is also close to the truth: the attack found flips only 1.23 times further out.

> **Key takeaway.** Constraining the layers during training gave a certificate 2.3 times larger here; a standard dose of weight decay gave none.

## 9. Two other places where a slope limit turns up

### Theorem 16. A critic of slope one cannot report more than the distance

One kind of generative model trains a **critic** to tell real samples from made ones
and holds its slope at one (**recollected**: Arjovsky, Chintala and Bottou 2017 [@arjovsky2017wasserstein]).

```lean
theorem critic_of_slope_one_reports_at_most_the_distance
    {critic : Inputs → ℝ}
    (critic_has_slope_one : LipschitzWith 1 critic)
    (pairs : Finset Pairs)
    (real_samples made_samples : Pairs → Inputs) :
    let total_gap :=
      ∑ i ∈ pairs, (critic (real_samples i) - critic (made_samples i))
    let total_distance :=
      ∑ i ∈ pairs, dist (real_samples i) (made_samples i)
    total_gap ≤ total_distance := by
```

*Read aloud:* pair each real sample with a made one; the total gap in the critic's
scores is at most the total distance within the pairs.

*Why it is true.* Each pair's gap is at most its distance, by the slope limit. Add up.

So such a critic cannot say "infinitely wrong" about a sample that is nearly right.

*Figure:* the left panel of the figure under Theorem 17.

> **Key takeaway.** A critic held at slope one can only report a lower limit of the distance.

### Theorem 17. The distance field has slope at most one

```lean
theorem distance_field_slope_is_at_most_one
    (model : Model Inputs) :
    let field := GET_DISTANCE_FIELD model
    LipschitzWith 1 field := by  -- one unit of field per unit moved
```

*Read aloud:* the distance to the graph of the model has slope limit one.

*Why it is true.* Moving a point by `d` changes its distance to any set by at most `d`.

This theorem is about the distance to the graph of a model. The distance to a set of
real data points is a slope-one critic for the same reason, and with a minus sign it reports the
whole distance of the made samples to that set (**proved**):

```lean
theorem distance_to_a_set_is_a_critic_of_slope_one
    {Inputs Pairs : Type*} [PseudoMetricSpace Inputs]
    (real_set : Set Inputs)
    (pairs : Finset Pairs)
    (real_samples made_samples : Pairs → Inputs)
    (real_are_real : ∀ i ∈ pairs, real_samples i ∈ real_set) :
    let critic := fun input => -Metric.infDist input real_set
    let total_gap :=
      ∑ i ∈ pairs, (critic (real_samples i) - critic (made_samples i))
    let total_distance_to_the_set :=
      ∑ i ∈ pairs, Metric.infDist (made_samples i) real_set
    LipschitzWith 1 critic ∧ total_gap = total_distance_to_the_set := by
```

*Read aloud:* minus the distance to the real set has slope limit one, scores real samples zero, and
its total gap is the total distance of the made samples from the set.

See the chapter [Signed distance functions](../signed-distance/README.md).

![Left: histogram of total gap over total distance for slope-one critics, all below 1, and for a critic of slope two, often above 1. Right: histogram of the change of a field over the distance moved: the distance to a curve never passes 1, the signed height above the curve reaches 3.](slope-one-critic-and-distance-field.png)

*Checks 16 and 17 (**measured**): 500 sets of pairs, largest ratio 0.90, control 1.82.
20,000 pairs of points near `sin 3x`, largest ratio 1.000, control (signed height) 3.16.*

> **Key takeaway.** A slope limit of one turns a score into something that behaves like a distance.

### Theorem 18. Snapping to a codebook moves the output by at most slope times distance

A codebook autoencoder (VQ-VAE) replaces the encoder's output by an entry of a learned
codebook, usually the nearest.

```lean
theorem snapping_moves_output_at_most_slope_times_distance
    {decoder : Codes → Outputs}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit decoder)
    (code : Codes)
    (book : Entries → Codes)
    (entry : Entries) :
    let output_change := dist (decoder code) (decoder (book entry))
    let max_output_change := slope_limit * dist code (book entry)
    output_change ≤ max_output_change := by
```

*Read aloud:* replacing a code by an entry changes the decoder's output by at most its
slope times the distance to the entry.

*Why it is true.* It is the definition of the slope limit, at these two points.

*Figure:* the figure under Theorem 19.

> **Key takeaway.** A near entry and a gentle decoder make a snap cheap.

### Theorem 19. The nearest entry has the smallest such bound

```lean
theorem nearest_entry_is_the_gentlest_snap
    {decoder : Codes → Outputs}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit decoder)
    (code : Codes)
    (book : Entries → Codes)
    {nearest_entry : Entries}
    (entry_is_nearest : ∀ other_entry,
      dist code (book nearest_entry) ≤ dist code (book other_entry))
    (other_entry : Entries) :
    let output_change := dist (decoder code) (decoder (book nearest_entry))
    let max_output_change := slope_limit * dist code (book other_entry)
    output_change ≤ max_output_change := by
```

*Read aloud:* with the nearest entry, the change is at most the slope times the
distance to *any* entry.

*Why it is true.* Theorem 18, then the nearest distance is the smallest one.

![The change of the decoder's output against its slope bound times the distance to the entry, on log scales: every dot is below the green line of equality.](snapping-to-a-codebook-entry.png)

*Checks 18 and 19 (**measured**): 1,000 random decoders, largest ratio 0.94 and 0.82.
Half the slope claimed for a linear decoder gave 2.00 (true by construction along the
top singular direction); snapping to the farthest entry
gave 20.0.*

The other two parts of a codebook are elsewhere. Moving an entry to the mean of the
points snapped to it is the second half of a k-means step
([Nearness in use](../../connection-to-similarity-and-counting/nearness-in-use/README.md)).
The snap has slope zero, and the gradient is passed across it by the straight-through
trick ([Attention](../../fundamentals-attention/attention-one-step-of-training/README.md)).

> **Key takeaway.** What a snap can cost is nearness times slope, the product this project is about.

## 10. Two exact facts about certificates

### Theorem 20. Cooling or warming a model changes no certificate

*In plain words:* dividing the score by a temperature divides its slope limit by the
temperature too, so the lead over the slope is the number it was.

```lean
theorem dividing_by_a_temperature_divides_the_slope
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {score : Inputs → ℝ}
    {slope : ℝ}
    (score_has_slope :
      ∀ point other_point,
        |score point - score other_point| ≤ slope * dist point other_point)
    {temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (point other_point : Inputs) :
    let cooled_score := fun any_point => score any_point / temperature
    let cooled_slope := slope / temperature
    |cooled_score point - cooled_score other_point|
      ≤ cooled_slope * dist point other_point := by
```

```lean
theorem certificate_does_not_change_with_the_temperature
    (lead slope : ℝ)
    {temperature : ℝ}
    (temperature_ne_zero : temperature ≠ 0) :
    let cooled_lead  := lead / temperature
    let cooled_slope := slope / temperature
    cooled_lead / cooled_slope = lead / slope := by
```

*Read aloud:* the cooled score has slope limit `slope / temperature`; and the cooled
lead over the cooled slope is the lead over the slope.

*Why it is true.* A difference of two cooled scores is the old difference divided by
`T`. In the quotient of lead by slope the two divisions cancel.

![Left: the median lead of the top answer and the median slope bound of that lead against temperature, on log scales: two parallel falling lines. Right: the median certified radius against temperature: level at about 0.19 when lead and slope are both divided, and falling in proportion to one over the temperature in the control that divides the lead only.](temperature-leaves-the-certificate.png)

*Checks (**measured**, plain digit network, one seed): at six temperatures from 0.25 to
10 the cooled slope bound was never passed on 20,000 pairs of inputs (largest ratio
0.20; the temperature cancels in the ratio, so this is one test of the slope bound, not
six). The radius of each of 497 test images stayed the same to `1.1e-15`, which is
**true by construction**: the code divides the lead and the slope bound by the same
number. The two controls are true by construction too (a slope of `slope / T²` is
passed 4 times over at `T = 4`; dividing the lead only changes the radius by 75%).
None of the three is evidence.*

The theorems are about the certificate, a lower limit. That the true flip distance does
not change either follows from Theorem 11 and stays **argued**.

> **Key takeaway.** A model does not become more robust by being cooled, nor less robust by being warmed.

### Theorem 21. For a linear score the certificate is exact

*In plain words:* the score `⟨weights, x⟩ + bias` is zero somewhere at distance
`|score| / ‖weights‖` from the input, and nowhere nearer.

```lean
theorem no_zero_of_a_linear_score_is_nearer_than_score_over_length
    {weights : Inputs}
    (weights_ne_zero : weights ≠ 0)
    (bias : ℝ)
    (point zero_point : Inputs)
    (score_is_zero : inner ℝ weights zero_point + bias = 0) :
    let score := inner ℝ weights point + bias
    |score| / ‖weights‖ ≤ ‖point - zero_point‖ := by
```

```lean
theorem a_zero_of_a_linear_score_is_exactly_score_over_length_away
    {weights : Inputs}
    (weights_ne_zero : weights ≠ 0)
    (bias : ℝ)
    (point : Inputs) :
    let score      := inner ℝ weights point + bias
    let zero_point := point - (score / ‖weights‖ ^ 2) • weights
    inner ℝ weights zero_point + bias = 0
      ∧ ‖point - zero_point‖ = |score| / ‖weights‖ := by
```

*Read aloud:* every zero is at least score over length away; and the point reached by
moving straight against the weights is a zero exactly that far.

*Why it is true.* A move changes the score by the inner product of the weights with the
move, which by Cauchy-Schwarz is at most `‖weights‖ × ‖move‖`. A move straight against
the weights reaches that limit.

*By hand:* weights `(3, 4)`, bias `−5`, input `(3, 1)`. The score is 8 and the length
of the weights is 5, so the nearest zero is 1.6 away, at `(2.04, −0.28)`.

![Left: the line where the score 3 x1 plus 4 x2 minus 5 is zero, the point (3, 1), and a circle of radius 1.6 that touches the line at (2.04, minus 0.28). Right: histogram of the distance to other zeros of that score over score divided by length: none is below 1, and the control line of score over largest weight, at 1.25, has many zeros nearer than it.](linear-score-certificate-is-exact.png)

*Checks (**measured**, 500 random linear scores in 2 to 64 dimensions, one seed): no
zero was nearer than `|score| / ‖weights‖` (smallest ratio 1.000), and the point against
the weights had score below `5e-14` at that distance. Both controls failed as they
should: with the largest weight in place of the length, all 500 scores had a zero
nearer than claimed; a step of `score / ‖weights‖` in place of `score / ‖weights‖²`
missed zero.*

With several answers, apply this to the difference of two rows of the weights. That no
answer changes within the smallest of the ratios follows from Theorem 7 for each pair
(**proved**); that the smallest ratio is the exact distance at which the answer changes is
**argued**.

> **Key takeaway.** For a linear classifier the certificate is not a cautious estimate: it is the distance to the boundary.

### Scaling a layer inside the network

**Scaling an inner layer leaves lead over product alone** (**proved**), when everything after the
layer passes a positive factor through, as ReLU layers without biases do.

```lean
theorem scaling_an_inner_layer_leaves_lead_over_product_alone
    {Inputs Hidden Middle Classes : Type*}
    [NormedAddCommGroup Hidden] [NormedSpace ℝ Hidden]
    [NormedAddCommGroup Middle] [NormedSpace ℝ Middle]
    (before : Inputs → Hidden)
    (layer : Hidden →L[ℝ] Middle)
    (after : Middle → Classes → ℝ)
    (after_passes_factors : ∀ factor : ℝ, 0 < factor →
      ∀ middle, after (factor • middle) = factor • after middle)
    {factor : ℝ}
    (factor_pos : 0 < factor)
    (input : Inputs)
    (answer other : Classes)
    (rest_of_product : ℝ) :
    let network := after (layer (before input))
    let scaled_network := after ((factor • layer) (before input))
    let lead := network answer - network other
    let scaled_lead := scaled_network answer - scaled_network other
    let product := rest_of_product * ‖layer‖
    let scaled_product := rest_of_product * ‖factor • layer‖
    scaled_lead / scaled_product = lead / product := by
```

*Read aloud:* multiply one inner layer by `c > 0`; the lead and the product of sizes both grow
`c` times, so their ratio does not change.

*Why it is true.* The factor comes out of every later layer, and the size of `c × W` is `c` times
the size of `W`. A bias after the scaled layer breaks the first step.

*Figure:* the diagram of Section 3, where dividing the first layer by 3 leaves the certified radius as it was.

> **Key takeaway.** Do not compare products of sizes between two networks: compare lead over product.

## 11. What to do with it

1. **Compute the certificate for your validation inputs.** It costs one largest
   singular value per layer and the function of Section 6. No move shorter than it can
   flip the answer (**proved** for each pair of answers, Theorem 7, given the slope
   bound; the vector ReLU step and the minimum over answers are **proved** too, Section 4 and
   Section 6). It applies
   as written to stacks of linear layers and activations of slope at most one. Residual
   additions, attention and normalisation layers need their own bounds.
2. **Run an attack beside it.** The certificate is a lower limit and the attack an upper
   limit; the flip distance is between them. Here they were a factor 2.0 apart for the
   plain network and 1.2 for the spectral one (**measured**).
3. **Compare lead over slope, never the product alone.** Scaling a layer changes the
   product and the lead together (**proved** that the quotient stays, when what follows the
   scaled layer passes a positive factor through, Section 10; by hand in Section 3). For a
   temperature it is **proved** that the quotient does not change (Theorem 20).
   For a linear classifier, lead over slope is the exact distance to the boundary,
   with no attack needed (**proved**, Theorem 21, for one pair of answers).
4. **To get a larger certificate, constrain the layers during training.** Divide each
   weight matrix by its spectral norm at every step (**measured**: 2.3 times the median
   certificate, on digits, one seed). Dividing after training, with no retraining,
   gains nothing (**argued**, Section 3).
5. **Do not count on weight decay for it** (**measured**: no gain at decay 0.1).
6. **Do not test robustness with random noise** (**proved** which nudge is worst for a
   linear score; **measured** how far random ones fall short).
7. **Fit a temperature on validation data if you use the probabilities.** It changes no
   answer (**proved**, Theorem 11) and here cut test cross-entropy by 36%
   (**measured**). Do not present it as a defence against attacks: it changes no
   certificate (**proved**, Theorem 20).
8. **When sampling, lower the temperature to get answers the model itself rates higher**
   (**proved**), and check the quality you care about separately: it need not rise
   (**measured**).

For certificates much larger than these, the methods in use are training against
attacks (**recollected**: Madry and others 2017 [@madry2018towards], which gives
robustness seen in tests, not a certificate) and randomised smoothing
(**recollected**: Cohen, Rosenfeld and Kolter 2019 [@cohen2019certified]).

## How this meets the squiggly line

The slope limit `K` is the price of nearness in the sandwich. For a stack of layers
`K` is at most a product. For a classifier the same `K` says how near the boundary may
come to an input. A squiggly model can thread every data point, and the same steepness
lets a small change of input cross it. Temperature rescales the line's height and its
slope together, so it moves no crossing.

## What is not shown

- **That networks come near the product bound.** It is an upper limit. Random deep
  networks fell far below it (**measured**). How steep a trained network really is, and
  how to compute it exactly, is **open** on this page.
- **Tightness of the certificate** for networks that are not linear. For one linear
  score it is exact (Theorem 21).
- **That a temperature leaves the true flip distance unchanged.** **Argued** from
  Theorem 11.
- **Diversity other than entropy**, for example the share of repeated samples, as `β` rises:
  not proved. Only the entropy is shown not to rise.
- **The hot end**, that shares become equal as the temperature grows. **Argued.**
- **That the best slope-one critic gives a distance between distributions.** Only the
  easy direction is proved.
- **Test-error bounds** in the product of sizes. **Recollected.**
- **That spectral normalisation helps on larger data or other architectures.** One small
  network, one data set, one seed.

## Run it yourself

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/network-slope/network_slope.ipynb
```

It runs on a CPU. It trains the three digit classifiers, runs the attack and writes the
figures and `network_slope_results.json`. 50 of its 53 verdicts pass; the three that do
not are the hypotheses H1, H2 and H3. Seven of the passing ones are true by construction
and are not evidence: the controls of checks 3, 9, 12 and 18, and the unchanged
certificate and both controls of Theorem 20.

## Check yourself

1. Three layers have sizes 0.5, 4 and 2 with ReLUs between. What slope limit does the
   network have?
2. The top score is 5, the runner-up 2, and the difference of the two has slope at most
   6. How far must the input move, at least, to swap them?
3. A linear score has 1,000 inputs and every weight has size 0.01. Each input moves by
   at most 0.02. How far can the score move?
4. You double the temperature. What happens to the top answer, its share and the
   certificate?

5. You cool a classifier to temperature 0.1. Its lead was 2 and its slope limit 8.
   What is the certificate now?
6. A linear score has weights `(6, 8)`, bias 0, and the input is `(1, 1)`. How far is
   the nearest zero?

**Answers.** (1) `0.5 × 4 × 2 = 4` (Theorem 2). (2) `(5 − 2) / 6 = 0.5` (Theorem 7).
(3) `0.02 × 1000 × 0.01 = 0.2` (Theorems 8 and 9). (4) The answer stays (Theorem 11).
Its share falls or stays (**argued**; the average score of a sample cannot rise,
Theorem 13). The certificate stays (Theorem 20).
(5) The lead is 20 and the slope 80, so `0.25`, as before (Theorem 20). (6) The score
is 14 and the length 10, so 1.4 (Theorem 21).

## Key takeaways

- **Theorem 1.** A network is nearer to a point than its vertical error only by the stretch of its slope product.
- **Theorem 2.** Slopes multiply along a chain.
- **Theorem 3.** A ReLU costs no slope.
- **Theorem 4.** A layer is no steeper than the size of its weights.
- **Theorem 5.** The way back runs the transposes in reverse order.
- **Theorem 6.** The gradient coming back is held by the same product.
- **Theorem 7.** No flip is nearer than lead over slope.
- **Theorem 8.** The worst nudge per input follows the signs of the weights.
- **Theorem 9.** No nudge of that size does more.
- **Theorem 10.** Shares are ordered as scores are.
- **Theorem 11.** Temperature changes no ranking.
- **Theorem 12.** Every pair of answers pushes the average score up as `β` rises.
- **Theorem 13.** Colder sampling picks higher scores on average.
- **Theorem 14.** A cold softmax is nearly a hard choice.
- **Theorem 15.** Dividing by the spectral norm gives size one.
- **Theorem 16.** A slope-one critic reports at most the distance.
- **Theorem 17.** A distance field has slope at most one.
- **Theorem 18.** A snap costs at most slope times distance.
- **Theorem 19.** The nearest entry keeps that bound smallest.
- **Theorem 20.** Temperature changes no certificate.
- **Theorem 21.** For a linear score the certificate is the exact distance.

## Our contributions

Three failed predictions on this page are original findings of its own runs; the theorems
are known.

- **Negative result.** The certificate of a plain digit network was predicted to be at least
  3 times below what an attack finds. It was 2.04 times below (one seed). **failed**.
- **Negative result.** Spectral normalisation was predicted to raise the median certified
  radius at least 5 times. It raised it 2.3 times, with accuracy up by 2.2 points (one seed).
  **failed**.
- **Negative result.** Weight decay of 0.1 was predicted to double the certificate. It gave
  0.99 times the plain one (one seed). **failed**.
- **New proof in Lean.** The Lipschitz bound of a stack of layers and the exact distance to
  the boundary of a linear classifier; the proofs checked by Lean
  (`network_slope_is_at_most_product_of_layer_slopes`,
  `a_zero_of_a_linear_score_is_exactly_score_over_length_away`) were written for this book.
  **proved**.
- **New proof in Lean.** The entropy of a softmax does not rise as it is cooled, scaling an inner
  layer of a positive-homogeneous network leaves lead over product alone, and the coordinate-wise
  ReLU has slope limit one; the proofs checked by Lean
  (`entropy_of_a_softmax_does_not_rise_as_it_is_cooled`,
  `scaling_an_inner_layer_leaves_lead_over_product_alone`) were written for this book. **proved**.
- **Known.** Lipschitz bounds from products of spectral norms, certified radius as margin over
  slope, and adversarial examples (Szegedy and others 2013; Goodfellow, Shlens and Szegedy
  2015 [@goodfellow2015explaining]; Bartlett, Foster and Telgarsky 2017).
- **Known.** Temperature scaling for calibration (Guo and others 2017) and spectral
  normalisation (Miyato and others 2018).

## Bibliography

- [@bartlett2017spectrally]
- [@cohen2019certified]
- [@goodfellow2015explaining]
- [@guo2017calibration]
- [@madry2018towards]
- [@szegedy2014intriguing]
- [@arjovsky2017wasserstein]
- [@miyato2018spectral]
