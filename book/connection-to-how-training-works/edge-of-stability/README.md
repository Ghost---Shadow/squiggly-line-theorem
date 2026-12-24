# The edge of stability

**Proofs:** [`ProductModel.lean`](ProductModel.lean), [`Climb.lean`](Climb.lean), [`ComingBack.lean`](ComingBack.lean), [`LayerRescaling.lean`](../../connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean), [`EdgeOfStability.lean`](../../fundamentals-classification/cross-entropy/EdgeOfStability.lean), [`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean).
**Experiments:** [`edge_of_stability.ipynb`](edge_of_stability.ipynb), with the predictions written before each run in [`PREDICTIONS-edge-of-stability.md`](PREDICTIONS-edge-of-stability.md), [`PREDICTIONS-edge-of-stability-followup.md`](PREDICTIONS-edge-of-stability-followup.md) and [`PREDICTIONS-edge-of-stability-followup-2.md`](PREDICTIONS-edge-of-stability-followup-2.md); [`edge_of_stability_returns.ipynb`](edge_of_stability_returns.ipynb) ([predictions](PREDICTIONS-edge-of-stability-followup-3.md)).
**In the repository:** the chapter [The largest step](../the-largest-step/README.md) has the edge for a model that is linear in its weights; this page is about what that model cannot say.

> **Why it matters.** Networks are often reported to train right at the edge where training should fail.
> This page asks what a model that is linear in its weights cannot say about that.
>
> **Where it fits.** A deeper page after [The largest step](../the-largest-step/README.md). It opens the
> question of where the sharpness comes from.

> Train a network with plain gradient descent and watch how sharp the loss is in its
> sharpest direction. The sharpness is reported to climb, stop at about
> `2 / learning rate`, and hover there while the loss goes down in a jumpy way. A model
> that is linear in its weights gives the number 2 and nothing else: its sharpness never
> changes, and past the edge it blows up.
>
> The smallest model whose sharpness can change has two weights that are multiplied. For
> it three things are proved here. The sharpness grows while the output is short of the
> label. A miss that swings shrinks the imbalance of the two weights, and a smaller
> imbalance means a flatter fit, so the model comes back from past the edge. And with a
> label of zero the sharpness falls at every step while `learning rate × sharpness` is
> under 4, which is the catapult. **Measured**: from three starts past the edge the
> product model came back and landed on a fit under the edge, and the sharpness of a small
> tanh network rose tenfold when nothing stopped it and sat at 1.000 and 0.992 times
> `2 / learning rate` when the learning rate was larger (one seed). Two predictions
> **failed**: the start at 1.5 times the edge landed far under it, at 0.22 times, not
> between 0.5 and 1; and with momentum 0.9 the sharpness did not rest at the moved edge.
> A later prediction about which fits hold failed too, because some runs diverged.
> With momentum, three more theorems are proved for one direction of the linear model.
> Two later results: a run of the product model that settles lands under the edge, and in a
> linear network of any width with one label a swinging miss moves towards flatter fits.

**How to read this page.** Section 1 is the idea in one picture. Section 2 fixes the
notation, with the standard names beside the book's words, and the model as pseudocode.
Section 3 is an example you can do by hand. Sections 4 to 8 are the theorems, the one with
the most other theorems under it first: coming back from past the edge, the catapult, the
climb, the miss after one step, the edge of the linear model, with momentum three more
(Theorems 6 to 8), and the sharpness of a fit (Theorem 9). Section 9 is what
happens when no fit is flat enough, Section 10 is what a network does, and Section 11 is
what to do with it.

**Prerequisites.** **You need:** the chapter [The largest step](../the-largest-step/README.md).
The page [Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md)
has the same factor read as a clock.

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The chapter [The largest step](../the-largest-step/README.md) proves
> that a direction is stable exactly when the learning rate is below `2 / strength`. This
> page asks the two questions that chapter leaves: why the sharpness of a network climbs
> to that number, and why training goes on once it is there.

## 1. The idea in one picture

The report is by Cohen and others ([@cohen2021edge], **recollected**): with full-batch
gradient descent the sharpness rises during training (progressive sharpening), then
hovers just above `2 / learning rate` (the edge of stability), and the loss still falls
over long stretches though not at every step.

Take a model with two weights whose output is their product, `outer × inner`, and one
label. Many pairs of weights fit the label: all of `outer × inner = label`. They are the
same function with different weights, and they are not equally sharp. The sharpness at a
fit is `outer² + inner²` (**proved**, Theorem 9). It
is smallest where the two weights have the same size (**proved**, Theorem 1), and it
grows without limit along the curve as the weights become unbalanced (**proved**,
`a_fit_can_be_made_as_sharp_as_you_like` in
[`LayerRescaling.lean`](../../connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean)).

Gradient descent with learning rate `lr` can only stay at a fit whose sharpness is under
`2 / lr` (**proved** for the linear rule, Theorem 5; for the product model **measured**: of
100 fits with strengths from 3 to 30, each started just next to the fit, the 40 under the
edge of 10 stayed, to 1.4e-6 in strength. The prediction that all 60 over it would end with a
strength more than 0.05 away **failed** as written: 30 of them, from a strength of 20.22,
which is over `4 / lr`, ran off to infinity, so there is no end strength to compare. The 30
that stayed finite moved by at least 0.20 and ended under 9.90; that split was looked at
after the run). Start it near a sharper fit and the miss swings from side to side and grows.
Each swing moves the weights a little towards balance, where the fits are flatter. When
the fits nearby are flat enough the swinging dies down.

![Two panels of the plane of the two weights. Left: the curve of fits outer times inner equals 1, the dashed circle of strength 10, the balanced point (1, 1) marked flattest fit with strength 2, and a path of gradient descent that starts on the curve outside the circle near (3.45, 0.29), zigzags across the curve and ends on it inside the circle near (2.7, 0.37). Right: a zoom on the zigzag, with swings that first grow and then die away.](edge-diagram.png)

***Measured** path, drawn by [`edge_of_stability.ipynb`](edge_of_stability.ipynb): the product model with `label = 1` and `lr = 0.2`, started 1% off a fit whose strength is 12, which is 1.2 times the edge. Green: the fits. Grey, dashed: the circle `outer² + inner² = 10`; a fit holds only inside it. Blue: gradient descent, one marker per step. The miss swings across the curve of fits and grows, each swing moves the weights along the curve towards the balanced point, and the run lands on a fit of strength 7.4, inside the circle.*

## 2. Setting and notation

| The book's word | Standard name | Symbol here | Meaning |
|---|---|---|---|
| miss | residual | `miss = label − outer × inner` | what the output is short of the label by |
| strength | eigenvalue of the kernel (neural tangent kernel); at a fit, the sharpness | `outer² + inner²` | the squared length of the gradient of the output in the weights |
| sharpness | largest eigenvalue of the Hessian of the loss | | how fast the slope of the loss changes in its sharpest direction |
| edge | edge of stability | `2 / lr` | the largest sharpness at which a fit holds under gradient descent |
| rate | step size times eigenvalue | `lr × strength` | the linear step multiplies the miss by `1 − rate` |
| imbalance | balancedness (kept by gradient flow) | `outer² − inner²` | how unequal the two weights are |
| the climb | progressive sharpening | | the sharpness rising during training |
| coming back | self-stabilisation | | the sharpness falling after it passes the edge |
| catapult | catapult mechanism | | the loss going up and then down, ending at a flatter place |

```python
def take_step(lr, label, outer, inner):               # one step of gradient descent
    miss = label - outer * inner
    return outer + lr * miss * inner, inner + lr * miss * outer

def strength(outer, inner):
    return outer ** 2 + inner ** 2

def imbalance(outer, inner):
    return outer ** 2 - inner ** 2

def miss_after_a_step(lr, miss, outer, inner):        # Theorem 4
    return miss * (1 - lr * strength(outer, inner)) - lr ** 2 * miss ** 2 * outer * inner

def strength_at_a_fit(label, imbalance_at_the_fit):   # Theorem 1
    return math.sqrt(imbalance_at_the_fit ** 2 + 4 * label ** 2)
```

## 3. An example you can do by hand

The learning rate is 0.2, so the edge is `2 / 0.2 = 10`. The label is 1.

- **A sharp place near a fit.** `outer = 3.3`, `inner = 0.3`. The output is 0.99 and the
  miss is 0.01. The strength is `10.89 + 0.09 = 10.98`, above the edge. The imbalance is
  `10.89 − 0.09 = 10.80`.
- **One step.** `outer = 3.3 + 0.2 × 0.01 × 0.3 = 3.3006` and
  `inner = 0.3 + 0.2 × 0.01 × 3.3 = 0.3066`. The output is 1.01196 and the miss is
  −0.01196. It changed sign and it is 1.196 times larger, as the linear rule says:
  `1 − 0.2 × 10.98 = −1.196`.
- **The imbalance after that step.** It is multiplied by
  `1 − 0.2² × 0.01² = 0.999996`. While the miss is small the imbalance hardly moves. When
  the miss has grown to 1 the factor is `1 − 0.04 = 0.96` per step.
- **Where it has to get to.** A fit with imbalance `d` has the strength `√(d² + 4)`. For
  that to be under 10 the imbalance must be under `√96 = 9.80`. So the swinging has to
  take the imbalance from 10.80 down to 9.80.
- **The flattest fit.** `outer = inner = 1`, with the strength 2.
- **A label of zero.** `outer = 3.6`, `inner = 0.1`: the miss is −0.36, the strength is
  12.97, and the rate is `0.2 × 12.97 = 2.594`. One step changes the strength by
  `0.2 × 0.36² × (2.594 − 4) = −0.036`. The miss grows and the strength falls.

## 4. Theorem 1: a swinging miss shrinks the imbalance, and a smaller imbalance means a flatter fit

**In plain words.** One step multiplies the imbalance by `1 − lr² × miss²`. So while
`lr² × miss²` is between zero and two, the imbalance gets smaller in size at every step,
and the larger the miss the more it shrinks. At a fit the strength is fixed by the
imbalance: `strength² = imbalance² + 4 × label²`. So every fit has a strength of at
least `2 × |label|`, and the balanced fit is the flattest.

```lean
theorem a_swinging_miss_shrinks_the_imbalance
    (learning_rate label outer inner : ℝ)
    (miss_is_not_zero : 0 < learning_rate ^ 2 * GET_MISS label outer inner ^ 2)
    (miss_is_not_too_large : learning_rate ^ 2 * GET_MISS label outer inner ^ 2 < 2)
    (weights_are_not_balanced : GET_IMBALANCE outer inner ≠ 0) :
    let imbalance := GET_IMBALANCE outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_imbalance := GET_IMBALANCE new_outer new_inner
    |new_imbalance| < |imbalance| := by
```

```lean
theorem the_flattest_fit_is_the_balanced_one
    (label outer inner : ℝ)
    (weights_fit_the_label : GET_MISS label outer inner = 0) :
    let strength := GET_STRENGTH outer inner
    let imbalance := GET_IMBALANCE outer inner
    2 * |label| ≤ strength ∧ (imbalance = 0 → strength = 2 * |label|) := by
```

The two equalities under them are
`the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step` and
`at_a_fit_the_strength_squared_is_the_imbalance_squared_plus_four_label_squared`
(**proved**).

**Why it is true.** Multiply out the step: the cross terms of `outer²` and `inner²`
cancel and what is left is `(1 − lr² × miss²) × (outer² − inner²)`. For the fit:
`(outer² + inner²)² = (outer² − inner²)² + 4 × (outer × inner)²`, and at a fit
`outer × inner` is the label.

**What it means.** Past the edge a small miss swings and grows (**argued** from Theorem 4,
whose second-order term is small then, and Theorem 5; **measured** on 60 fits over the edge
with a miss of 1e-6: the ratio of the new miss to the old is below −1 and within 4e-8 of
`1 − lr × strength`). A swinging miss shrinks the imbalance. A smaller imbalance
means the fits nearby are flatter. The thing that is wrong, a sharpness above the edge,
causes the thing that mends it. In the literature this is called self-stabilisation, and
for a general loss it comes from the third-order term ([@damian2023self],
**recollected**); a model of four numbers multiplied together is analysed in
[@zhu2023understanding] (**recollected**). Both halves are **proved** here for the
product model. That the run then settles at a fit under the edge is **measured**.

![The measured ratio of the imbalance after a step to the imbalance before it, one dot per random draw, against the learning rate squared times the miss squared. All dots lie on the line one minus x. The band of x between 0 and 2, where the size of the factor is below one, is shaded.](imbalance-factor.png)

***Measured** by the sections C3 and C4 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Blue: `new imbalance / imbalance` for random weights, labels and learning rates, against `x = lr² × miss²`. Green: `1 − x`; the largest relative gap is 2e-11. In the shaded band the factor is between −1 and 1, so the imbalance shrinks in size: of 8 604 draws in the band none grew, and of 6 325 draws with `x` above 2.5 all grew.*

![The strength at a fit against the imbalance for the labels 0.5, 1, 2 and 4: measured points on four curves that are lowest at an imbalance of zero, with the lowest points 1, 2, 4 and 8 marked by stars.](strength-at-a-fit.png)

***Measured** by the section C5 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Markers: `outer² + inner²` at points of the curve `outer × inner = label`, for four labels. Green: `√(imbalance² + 4 × label²)`, to 5e-16. Stars: the lowest point of each curve, `2 × |label|`, at the balanced fit. A fit can be as sharp as you like and never flatter than twice the label.*

**Rests on 2 theorems of the repository:** `the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step`, `at_a_fit_the_strength_squared_is_the_imbalance_squared_plus_four_label_squared`.

> **Key takeaway.** The swinging that a sharp place causes is what carries the weights to a flatter one.

### Two layers of any width come back the same way

**In plain words.** Replace the two weights by two vectors of any length: the output is their
inner product, which is a linear network with one hidden layer on one input. The strength is
the sum of their squared lengths. Call the **excess** the squared imbalance plus four times
the Gram determinant `|outer|² |inner|² − (outer · inner)²`, which is zero when the two are
parallel. At a fit, `strength² = excess + 4 × label²`. One step multiplies the excess by
`(1 − (lr × miss)²)²` exactly. So a swinging miss makes it smaller: the way back from past
the edge, for every width (**proved**).

```lean
theorem in_two_linear_layers_a_step_scales_the_excess_by_a_square
    (learning_rate miss : ℝ) (outer inner_weights : Weights) :
    let new_outer := TAKE_STEP_ON_A_VECTOR learning_rate miss outer inner_weights
    let new_inner := TAKE_STEP_ON_A_VECTOR learning_rate miss inner_weights outer
    let factor := 1 - (learning_rate * miss) ^ 2
    GET_EXCESS new_outer new_inner = factor ^ 2 * GET_EXCESS outer inner_weights := by
```

```lean
theorem in_two_linear_layers_the_strength_squared_of_a_fit_is_the_excess_plus_four_label_squared
    (label : ℝ) (outer inner_weights : Weights)
    (weights_fit_the_label : inner ℝ outer inner_weights = label) :
    let strength := ‖outer‖ ^ 2 + ‖inner_weights‖ ^ 2
    strength ^ 2 = GET_EXCESS outer inner_weights + 4 * label ^ 2
      ∧ 2 * |label| ≤ strength := by
```

*Read aloud:* "a step multiplies the excess by the square of one minus the squared step, and
at a fit the squared strength is the excess plus four times the squared label."

**Why it is true.** Expand the squared lengths and the inner product of the two new vectors.
The result factorises. That a smaller excess is strictly reached while the miss swings is
`in_two_linear_layers_a_swinging_miss_shrinks_the_excess`. No activation function, one label
and two layers: a network with an activation is not covered.

### Where the product model lands

**In plain words.** Two ceilings are proved. A run that converges to a fit, without hitting it
exactly, ends at a strength of at most `2 / lr`, the edge. And while `(lr × miss)² ≤ 2`, so
that the imbalance never grows, it ends no sharper than `√(imbalance at the start² + 4 label²)`.

```lean
theorem a_run_that_settles_lands_under_the_edge
    {learning_rate label end_outer end_inner : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (outer inner : ℕ → ℝ)
    (outer_steps : ∀ t, outer (t + 1) = TAKE_STEP_ON_OUTER learning_rate label (outer t) (inner t))
    (inner_steps : ∀ t, inner (t + 1) = TAKE_STEP_ON_INNER learning_rate label (outer t) (inner t))
    (outer_settles : Tendsto outer atTop (𝓝 end_outer))
    (inner_settles : Tendsto inner atTop (𝓝 end_inner))
    (the_end_is_a_fit : GET_MISS label end_outer end_inner = 0)
    (never_exactly_fit : ∀ t, GET_MISS label (outer t) (inner t) ≠ 0) :
    let end_strength := GET_STRENGTH end_outer end_inner
    let edge := 2 / learning_rate
    end_strength ≤ edge := by
```

*Read aloud:* "if a run converges to a fit and no step of it fits exactly, the strength of
that fit is at most two over the learning rate."

**Why it is true.** Near a fit a step multiplies the miss by
`1 − lr × strength − lr² × miss × outer × inner`. Above the edge that factor tends to a number
under −1, so the size of the miss grows at every late step and cannot tend to zero. The second
ceiling is `a_run_that_settles_lands_no_sharper_than_its_start_allows`.

**A formula near the edge.** A run that starts at `r` times the edge lands at about `2 − r`
times it: as far under as it started over (**argued**). Near the edge write
`z = (lr × miss)²` and `η = lr × strength − 2`. Averaged over a swing of two steps, `z`
changes by about `4 η z` and `η` by about `−4 (1 + (lr × label)²) z`. So
`z ≈ (η₀² − η²) / (2 (1 + (lr × label)²))`, which returns to zero at `η = −η₀`. **Measured**:
for `r` from 1.005 to 1.05 and three settings of learning rate and label the end was within
`0.26 × (r − 1)` of `2 − r` (predicted within 0.3: **held**). Far from the edge the run
overshoots the rule: at `r = 1.5` it ends at 0.22 and not at 0.5. All 200 runs from random
starts with `r` up to 1.6 ended under the edge.

![The end strength over the edge against the start strength over the edge. The measured curve lies on the dashed line 2 minus r near r = 1 and falls below it, reaching about 0.2 at r = 1.6. The proved ceiling is the line at 1.](landing-against-start.png)

***Measured** by [`edge_of_stability_returns.ipynb`](edge_of_stability_returns.ipynb),
`lr = 0.2`, `label = 1`. Purple: the end of the run. Grey, dashed: the rule `2 − r`. Green:
the proved ceiling.*

**The product model comes back from past the edge.** `label = 1` and `lr = 0.2`, so
the edge is 10. The start is 1% off a fit whose strength is 1.1, 1.2 and 1.5 times the
edge, and the run has 100 000 steps.

| start: strength over the edge | the miss grew by | end: strength over the edge | size of the miss at the end |
|---|---|---|---|
| 1.1 | 76 times | 0.886 | 0 |
| 1.2 | 158 times | 0.742 | 0 |
| 1.5 | 434 times | 0.220 | 1e-16 |

All three land on a fit under the edge (**measured**). The prediction had four parts and
**failed** on two. It said the end would be between 0.5 and 1.0 times the edge, and the
start at 1.5 ended at 0.22. The farther past the edge the start, the larger the swings
and the farther under the edge the landing: the model does not stop at the edge, it
overshoots. The prediction also said the imbalance never rises, with no allowance for
rounding. It rose on 13, 7 and 13 of the 100 000 steps, by at most 4e-15. The largest
`lr² × miss²` in these runs is 0.75, so Theorem 1 says the imbalance cannot rise, and
those rises are rounding; by the rule as written that part failed too.

![Three panels against the step on a log axis, one curve per start. Top: the strength over the edge starts at 1.1, 1.2 and 1.5, drops below the dashed line at 1 between step 10 and step 40, and stays at 0.89, 0.74 and 0.22. Middle: the size of the miss grows from 0.01 to between 1 and 5, then falls to zero. Bottom: the size of the imbalance falls in one stretch, from 10.8, 11.8 and 14.9 to 8.6, 7.1 and 0.9, and then stays.](self-stabilisation.png)

***Measured** by the section P1 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Top: `strength / edge`; the dashed line is the edge. Middle: the size of the miss. Bottom: the size of the imbalance. While the strength is above the edge the miss grows, as the linear rule says. When the miss is large the imbalance falls (Theorem 1), the strength falls with it, and once the strength is under the edge the miss dies away. The start at 1.5 times the edge ends at 0.22 times, under the predicted range.*

## 5. Theorem 2: with a label of zero the strength falls while the rate is under four

**In plain words.** Let the label be zero. One step changes the strength by
`lr × miss² × (lr × strength − 4)`. So while `lr × strength` is under 4, every step with
a miss makes the strength smaller. Between 2 and 4 the miss grows (the linear rule) and
the strength falls: the loss goes up, the strength comes down under the edge, and then
the loss comes down.

```lean
theorem with_a_label_of_zero_the_strength_falls_while_the_rate_is_below_four
    {learning_rate : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (outer inner : ℝ)
    (rate_is_below_four : learning_rate * GET_STRENGTH outer inner < 4)
    (miss_is_not_zero : GET_MISS 0 outer inner ≠ 0) :
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate 0 outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate 0 outer inner
    let new_strength := GET_STRENGTH new_outer new_inner
    new_strength < strength := by
```

It rests on the equality
`with_a_label_of_zero_the_strength_changes_by_the_step_times_the_miss_squared`
(**proved**).

**Why it is true.** With a label of zero the miss is minus the output, so the last term of
the strength after a step (Theorem 3), `4 × lr × miss × outer × inner`, is
`−4 × lr × miss²`.

**What it means.** This is the catapult of [@lewkowycz2020large] (**recollected**): under
`2 / strength` the model trains as the linear one, between `2 / strength` and
`4 / strength` the loss first rises and the run ends at a flatter place, and above
`4 / strength` it diverges. The fall of the strength is **proved** here. That the runs
between 2 and 4 converge and the runs above 4 diverge is **measured**: from a start output
of 0.01, all 200 rates times strength from 2.05 to 3.95 ended with a miss under 7e-14 and a
rate under 2, and all 200 from 4.2 to 8 passed a miss of 1e6. The largest step
that survives is then twice what the linear model allows, for this model and this label.

![Two panels against the step on a log axis for four starts. Left: the loss of the three starts at 1.25, 1.5 and 1.75 times the edge rises by four to six orders of magnitude within about ten steps and then falls to zero; the loss of the start at 2.25 times the edge rises without limit. Right: the strength over the edge of the first three falls below the line at 1 and stays at 0.64, 0.12 and 0.13; the fourth rises above the line at 2.](catapult.png)

***Measured** by the sections C7 and P2 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb): the product model with `label = 0`, `lr = 0.2`, started with an output of 0.01. Left: the loss. Right: `strength / edge`, with the lines `2 / lr` (black) and `4 / lr` (grey). The three starts between the lines have a loss that rises 40 000, 160 000 and 420 000 times and then falls to zero, and they end with a strength of 0.64, 0.12 and 0.13 times the edge (predicted: **held**). The start above `4 / lr` diverges: its miss passes 1e7 in 9 steps. Over 9 375 random draws with `lr × strength` under 4 the strength never rose.*

**Rests on 1 theorem of the repository:** `with_a_label_of_zero_the_strength_changes_by_the_step_times_the_miss_squared`.

> **Key takeaway.** With nothing to fit, a learning rate up to twice the edge only throws the model to a flatter place.

## 6. Theorem 3: the strength grows while the output is short of the label

**In plain words.** The strength after a step is
`strength × (1 + lr² × miss²) + 4 × lr × miss × outer × inner`. While the miss and the
output have the same sign, both terms add. That is the case while the output is still on
its way to the label and has not passed it.

```lean
theorem the_strength_grows_while_the_output_is_short_of_the_label
    {learning_rate : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (label outer inner : ℝ)
    (output_is_short_of_the_label : 0 < GET_MISS label outer inner * (outer * inner)) :
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_strength := GET_STRENGTH new_outer new_inner
    strength < new_strength := by
```

The equality is `the_strength_after_a_step` (**proved**).

**Why it is true.** Multiply out `(outer + lr × miss × inner)² + (inner + lr × miss × outer)²`.

**What it means.** To make a larger output from a product, both weights have to grow, and
the strength is the sum of their squares. So in this model fitting the label and getting
sharper are the same motion. This is the climb, progressive sharpening, in its smallest
form (**proved** for the product model; for a network it is **measured** in Section 10
and otherwise **open**). From a small balanced start, with `lr × label` at most one half,
the strength rises to `2 × label` and no further (**measured**: 20 runs, never fell, never
passed it by more than 4e-15; with `2 × lr × label = 1.5` it did pass it). So whether the climb reaches the edge depends on the label and the
learning rate: Section 9.

![Two panels. Left: the strength against the step from a small balanced start rises in an S-shaped curve from near zero to the dashed line at 8 within about 150 steps. Right: the change of the strength in one step against miss times outer times inner for random draws; every blue point, where that product is positive, is above zero, and grey points, where it is negative, are on both sides.](sharpening-from-a-small-start.png)

***Measured** by the sections C8 and C6 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Left: `outer = inner = 0.1`, `label = 4`, `lr = 0.01`. The strength never falls from one step to the next and ends at `2 × label = 8` (green, dashed), the flattest fit. Right: one step from random weights. Blue: draws where the miss and the output have the same sign; of 2 184 none lost strength. Grey: the other sign, where 6 294 of 7 816 lost strength.*

**Rests on 1 theorem of the repository:** `the_strength_after_a_step`.

> **Key takeaway.** While the output is still short of the label, fitting it and getting sharper are one motion.

### What the climb rests on

**In plain words.** Is the climb a law of all networks? No. Three statements say what it
rests on (all **proved**, in [`Climb.lean`](Climb.lean)). For any smooth model with one
output, moving along gradient flow, the strength changes at the rate
`2 × miss × ⟨gradient, H gradient⟩`, where `H` is the derivative of the gradient. So the
strength rises exactly when the output curves upward along its own gradient, on the side of
the label.

```lean
theorem along_gradient_flow_the_strength_changes_by_twice_the_miss_times_the_curvature_along_the_gradient
    (gradient : Weights → Weights)
    (gradient_slope : Weights →L[ℝ] Weights)
    (path : ℝ → Weights)
    (miss : ℝ → ℝ)
    (time : ℝ)
    (path_follows_the_flow :
      HasDerivAt path (miss time • gradient (path time)) time)
    (gradient_has_that_slope : HasFDerivAt gradient gradient_slope (path time)) :
    let get_strength := fun a_time => ‖gradient (path a_time)‖ ^ 2
    let gradient_here := gradient (path time)
    let curvature := ⟪gradient_here, gradient_slope gradient_here⟫
    HasDerivAt get_strength (2 * miss time * curvature) time := by
```

A linear network with one hidden layer of any width has that property. `hidden` is the
inner weights applied to the input, and `input_size` is the squared length of the input.

```lean
theorem the_strength_of_a_two_layer_linear_network_grows_while_short_of_the_label
    {rate input_size label : ℝ}
    (rate_pos : 0 < rate)
    (input_size_pos : 0 < input_size)
    (outer hidden : Units)
    (output_is_short_of_the_label :
      0 < (label - ⟪outer, hidden⟫) * ⟪outer, hidden⟫) :
    let miss := label - ⟪outer, hidden⟫
    let new_outer := outer + (rate * miss) • hidden
    let new_hidden := hidden + (rate * miss * input_size) • outer
    let strength := ‖hidden‖ ^ 2 + input_size * ‖outer‖ ^ 2
    let new_strength := ‖new_hidden‖ ^ 2 + input_size * ‖new_outer‖ ^ 2
    new_strength
        = strength * (1 + rate ^ 2 * miss ^ 2 * input_size)
          + 4 * rate * miss * input_size * ⟪outer, hidden⟫
      ∧ strength < new_strength := by
```

A saturating unit does not have it. For the output `arctan weight` the strength falls on
every step while the output is short of the label.

```lean
theorem a_saturating_unit_loses_strength_while_short_of_the_label
    {rate label weight : ℝ}
    (rate_pos : 0 < rate)
    (weight_pos : 0 < weight)
    (output_is_short_of_the_label : Real.arctan weight < label) :
    let miss := label - Real.arctan weight
    let slope := 1 / (1 + weight ^ 2)
    let new_weight := weight + rate * miss * slope
    let output_has_that_slope := HasDerivAt Real.arctan slope weight
    let strength_falls :=
      GET_SATURATING_STRENGTH new_weight < GET_SATURATING_STRENGTH weight
    output_has_that_slope ∧ strength_falls := by
```

**Why it is true.** The first is the chain rule on the squared length of the gradient. The
second multiplies out the two new lengths; the cross term is `4 × rate × miss × input_size ×
output`. For the third, the step moves a positive weight farther from zero, and the slope
`1 / (1 + weight²)` falls with that distance.

**What it means.** The climb is a property of the architecture, not of gradient descent. A
product of layers curves upward along its gradient while it is short of its label. A unit
that is saturating curves the other way. So no theorem says that the sharpness of every
network climbs, and the climb of the tanh network in Section 10, whose activation saturates,
is **measured** and not explained.

## 7. Theorem 4: the miss after a step is the linear step minus a second-order term

**In plain words.** The miss after a step is
`miss × (1 − lr × strength) − lr² × miss² × outer × inner`. The first part is the step of
a model that is linear in its weights, with the strength the model has at that moment.
The second part is small while the miss is small.

```lean
theorem the_miss_after_a_step_is_the_linear_step_minus_a_second_order_term
    (learning_rate label outer inner : ℝ) :
    let miss := GET_MISS label outer inner
    let strength := GET_STRENGTH outer inner
    let new_outer := TAKE_STEP_ON_OUTER learning_rate label outer inner
    let new_inner := TAKE_STEP_ON_INNER learning_rate label outer inner
    let new_miss := GET_MISS label new_outer new_inner
    new_miss
      = miss * (1 - learning_rate * strength)
        - learning_rate ^ 2 * miss ^ 2 * (outer * inner) := by
```

**Why it is true.** Multiply out
`label − (outer + lr × miss × inner) × (inner + lr × miss × outer)`.

**What it means.** Near a fit the product model follows the rule of the linear model, one
step at a time, with a strength that slowly moves. That is why the number 2 of the
linear model is the right number for it too, and why the linear model alone cannot say
what happens next: what happens next is the strength moving (Theorems 1 to 3).

![Two scatter panels on symmetric log axes. Left: the measured miss after one step against the formula: blue points lie on the line of equality, and grey points, for the formula without the second-order term, scatter far from it. Right: the same for the strength after one step.](miss-after-a-step.png)

***Measured** by the sections C1 and C2 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb), 10 000 random draws. Blue: the measured value after one step against the formula of Theorem 4 (left) and of Theorem 3 (right), on the line of equality (green) to 9e-12 and 5e-12. Grey: against the rule of a model that is linear in its weights, which leaves out the second-order term. It is right near the origin, where the miss is small, and wrong by more than 0.001 for 9 044 of the draws.*

**Rests on no other theorem of the repository**, only on Mathlib.

> **Key takeaway.** Near a fit the product model steps like a linear model whose strength slowly moves.

## 8. Theorem 5: in a model that is linear in its weights the edge is at two

**In plain words.** Each step multiplies the error along a direction of strength `λ` by
`1 − lr × λ`. Its size shrinks when `lr × λ` is below 2, keeps when it is 2, and grows
when it is above. So a direction is stable exactly when the learning rate is below
`2 / λ`.

```lean
theorem stable_exactly_below_two_over_strength
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    (learning_rate_pos : 0 < learning_rate)
    (kernel_strength_pos : 0 < kernel_strength) :
    let factor_is_below_one := |1 - learning_rate * kernel_strength| < 1
    let step_is_below_edge  := learning_rate < 2 / kernel_strength  -- `rate < 2`, divided by `kernel_strength`
    factor_is_below_one ↔ step_is_below_edge := by
```

The three fates are `shrinks_below_edge`, `holds_at_edge` and `grows_past_edge`, on top
of `size_of_error_along_a_direction_after_many_steps` (all **proved**, in
[`EdgeOfStability.lean`](../../fundamentals-classification/cross-entropy/EdgeOfStability.lean)).
A linear model's sharpness is the same at every value of its weights (**argued**: its
Hessian does not contain the weights; **measured** at 100 weight vectors, to a relative change of exactly zero).

**What it means.** This is the whole content of the chapter
[The largest step](../the-largest-step/README.md), which also has schedules and steps on
part of the data. In that model the strength never changes, so it explains the number
and not the climb or the hovering.

![The size of the error against the step on a log axis for three rates. At a rate of 1 it is zero after one step, at a rate of 2 it stays at 1, and at a rate of 2.1 it grows steadily to about 300 after 60 steps. Measured markers lie on the formula lines.](three-fates.png)

***Measured** by the section C9 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb): one direction of strength 10 in a model that is linear in its weights. Markers: gradient descent. Lines: `|1 − lr × strength|^t`, to 2e-14. Below the edge the error dies, on the edge it keeps its size, and past the edge it grows: to 304 times its start after 60 steps at a rate of 2.1.*

**Rests on 1 theorem of the repository:** `factor_is_less_than_one_exactly_below_two`.

> **Key takeaway.** Without momentum the edge is at a rate of 2: below it a direction's error dies, above it it grows.

### Momentum: the edge moves

Heavy-ball momentum `β` keeps a share of the last move. Along one direction of strength `λ`
one step sends `(now, before)` to `(turn × now − β × before, now)`, where
`turn = 1 + β − rate` and `rate = lr × λ`. With momentum the edge is at
`rate = 2 × (1 + β)`. On the edge itself a state that flips sign at every step keeps its
size (**proved**, `momentum_moves_the_edge_of_stability`):

```lean
theorem momentum_moves_the_edge_of_stability
    {learning_rate momentum strength : ℝ}
    (at_edge : learning_rate * strength = 2 * (1 + momentum))
    (amplitude : ℝ) :
    let flipping_state : MomentumState := (amplitude, -amplitude)
    let next_state :=
      TAKE_MOMENTUM_STEP learning_rate momentum strength flipping_state
    let flipped_state : MomentumState := (-amplitude, amplitude)
    next_state = flipped_state := by
```

*Read aloud:* "If the rate is twice one plus the momentum, a step turns the state with
`now = a` and `before = −a` into the state with `now = −a` and `before = a`."

That says nothing about either side of the edge. The next three theorems do (all in
[`Optimisers.lean`](../../fundamentals-strong-directions-first/spectral-bias/Optimisers.lean),
22 Dec 2026).

### Theorem 6: over the momentum edge a flipping error grows

**In plain words.** Over the edge there is a starting state that every step multiplies by one
and the same number, and that number is below `−1`. So the error changes sign and grows.

```lean
theorem over_the_momentum_edge_a_flipping_error_grows_by_the_same_factor_at_every_step
    {learning_rate momentum strength : ℝ}
    (the_momentum_is_not_negative : 0 ≤ momentum)
    (over_the_edge : 2 * (1 + momentum) < learning_rate * strength)
    (amplitude : ℝ) :
    let turn := 1 + momentum - learning_rate * strength
    let factor := (turn - Real.sqrt (turn ^ 2 - 4 * momentum)) / 2
    let state : MomentumState := (factor * amplitude, amplitude)
    factor < -1
      ∧ TAKE_MOMENTUM_STEP learning_rate momentum strength state
          = (factor * (factor * amplitude), factor * amplitude) := by
```

*Read aloud:* "If the momentum is not negative and the rate is over twice one plus the
momentum, then the lower root of `z² = turn × z − momentum` is below `−1`, and a step
multiplies both entries of the state `(factor × a, a)` by it."

**Why it is true.** Ask for a number `z` with `now = z × before` before and after the step.
It must solve `z² = turn × z − β`. Over the edge `turn < −(1 + β)`, so this quadratic has
two real roots and its value at `z = −1`, which is `1 + turn + β`, is negative: the lower
root is left of `−1`.

![Two panels of the size of the error against the step on a log axis. Left: at 1.1 times the edge, for momenta 0, 0.5, 0.9 and 0.99, the measured markers lie on straight rising lines, the factor to the power of the step. Right: at 0.9 times the edge the four curves fall or swing downwards, and on the edge the dashed line stays at 1.](momentum-over-the-edge.png)

***Measured** by the sections M0 and M1 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Left: 1.1 times the edge; markers the run, lines `factor^step`. Over 16 pairs of momentum and rate (1.001 to 1.5 times the edge) `now / before` equals the factor at every one of 30 steps, to a relative gap of 6e-16, with factors from −3.71 to −1.002. Right, the controls: at 0.9 times the edge no run grows (the largest size after 200 steps is 0.38 against a start of 1), and on the edge the size stays 1 to 8e-14.*

**Rests on no other theorem of the repository**, only on Mathlib.

> **Key takeaway.** Past `2 × (1 + β) / λ` there is always an error that flips and grows without end.

### Theorem 7: under the momentum edge no real factor reaches one

**In plain words.** Under the edge, with a momentum below 1, if a step multiplies some state
by a real number, that number is strictly between `−1` and `1`.

```lean
theorem under_the_momentum_edge_every_real_growth_factor_is_between_minus_one_and_one
    {learning_rate momentum strength factor : ℝ}
    (the_momentum_is_under_one : momentum < 1)
    (the_step_is_positive : 0 < learning_rate * strength)
    (under_the_edge : learning_rate * strength < 2 * (1 + momentum))
    (the_factor_is_a_root :
      factor ^ 2 = (1 + momentum - learning_rate * strength) * factor - momentum) :
    -1 < factor ∧ factor < 1 := by
```

*Read aloud:* "If the momentum is under one, the rate is positive and under twice one plus
the momentum, and `z` solves `z² = turn × z − momentum`, then `z` lies strictly between
`−1` and `1`."

**Why it is true.** Put `z ≤ −1` into the quadratic: under the edge the two sides cannot be
equal. Put `z ≥ 1`: with a positive rate and `β < 1` they cannot either.

**What it does not say.** It is about real factors only. When the error swings
(`turn² < 4 × β`) there is none, and the theorem says nothing; Theorem 8 is for that case.
That every state dies under the edge is **proved** [below](#also-proved-under-the-momentum-edge-every-state-dies-and-the-two-swapped-points). **Measured** on a grid, below.

![Two heat maps over momentum from 0 to 0.99 and the rate from 0 to 4.2. Left: the measured factor per step, below one everywhere under the solid line rate = 2 times (1 + momentum) and above one over it; the dotted line at rate 2 cuts through the shrinking region. Right: the gap between the factor and the square root of the momentum, shown only inside the swinging region between the two dashed curves, where it is nearly zero.](momentum-stability-map.png)

***Measured** by the section M2 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb), 4 000 steps from `(1, 0)` at each of 21 000 grid points (those within 0.02 of the line left out). Left: the factor per step over the last 2 000 steps; it is below 1 at all 14 751 points under the line (largest 0.995) and above 1 at all 6 050 points over it (smallest 1.02). The dotted line `rate = 2`, the edge without momentum, is the control: it puts 4 852 points on the wrong side. Right: in the region where the error swings (13 157 points) the factor is `√β` to 1.1e-3.*

**Rests on no other theorem of the repository**, only on Mathlib.

> **Key takeaway.** Under the edge, momentum has no real factor that lets an error keep its size.

### Theorem 8: a step multiplies an energy by the momentum

**In plain words.** Take `energy = now² − turn × now × before + β × before²`. One step
multiplies it by exactly `β`, whatever the rate. And `4 × β × energy` is a square plus
`(4 × β − turn²) × now²`, so when the error swings the energy is positive.

```lean
theorem a_step_with_momentum_multiplies_the_energy_by_the_momentum
    (learning_rate momentum strength : ℝ) (state : MomentumState) :
    let turn := 1 + momentum - learning_rate * strength
    let get_energy := fun (a_state : MomentumState) =>
      a_state.1 ^ 2 - turn * a_state.1 * a_state.2 + momentum * a_state.2 ^ 2
    get_energy (TAKE_MOMENTUM_STEP learning_rate momentum strength state)
        = momentum * get_energy state
      ∧ 4 * momentum * get_energy state
          = (2 * momentum * state.2 - turn * state.1) ^ 2
            + (4 * momentum - turn ^ 2) * state.1 ^ 2 := by
```

*Read aloud:* "For every rate, momentum and state: the energy after a step is the momentum
times the energy before; and four times the momentum times the energy is the square of
`2 × β × before − turn × now` plus `(4 × β − turn²) × now²`."

**Why it is true.** Both are identities: multiply out.

**What it means.** When `turn² < 4 × β` a positive energy falls by `β` a step, so the state,
which is measured by its square root, shrinks by `√β` a step while it swings. The two
equalities are **proved**, and so is the death of the state ([below](#also-proved-under-the-momentum-edge-every-state-dies-and-the-two-swapped-points)); the reading through the energy is **argued** (one
line), and the factor `√β` is **measured** in the map above.

![Two panels. Left: the energy after one step against momentum times the energy before, for random draws: every point of the energy lies on the line of equality, and the grey points of the form without the cross term scatter off it. Right: one swinging run on a log axis; the energy follows the momentum to the power of the step in a straight line, while the form without the cross term wiggles around it.](momentum-energy.png)

***Measured** by the section M3 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Left: 10 000 draws; the energy after a step is `β` times the energy before, to a scaled gap of 1.4e-16. Grey, the control: `now² + β × before²`, which misses by up to 129. Right: momentum 0.9 and rate 1: the energy is `0.9^step` of its start, and the control form is not.*

**Rests on no other theorem of the repository**, only on Mathlib.

> **Key takeaway.** While the error swings, momentum alone sets how fast it dies.


### Theorem 9: the sharpness of a fit is `outer² + inner²`

**In plain words.** At a fit, shift the two weights a little. The cost rises by half the
square of the change of the output. For a small shift that change is at most
`√(outer² + inner²)` times the length of the shift, and a shift along `(inner, outer)`
reaches this. So the largest curvature of the loss, the sharpness (the largest eigenvalue of
its Hessian), is `outer² + inner²`.

```lean
theorem the_sharpness_of_a_fit_of_two_weights_in_a_row_is_the_sum_of_their_squares
    (outer inner target : ℝ)
    (the_model_fits : outer * inner = target)
    (outer_shift inner_shift size : ℝ) :
    let get_cost := fun (an_outer an_inner : ℝ) => (an_outer * an_inner - target) ^ 2 / 2
    let get_output_change := fun (an_outer_shift an_inner_shift : ℝ) =>
      inner * an_outer_shift + outer * an_inner_shift
    let sharpness := outer ^ 2 + inner ^ 2
    get_cost (outer + outer_shift) (inner + inner_shift)
        = (get_output_change outer_shift inner_shift + outer_shift * inner_shift) ^ 2 / 2
      ∧ get_output_change outer_shift inner_shift ^ 2
          ≤ sharpness * (outer_shift ^ 2 + inner_shift ^ 2)
      ∧ get_output_change (size * inner) (size * outer) ^ 2
          = sharpness * ((size * inner) ^ 2 + (size * outer) ^ 2) := by
```

*Read aloud:* "At a fit, the cost of any shift is half the square of the first-order change
of the output plus the product of the two shifts; the squared first-order change is at most
`outer² + inner²` times the squared length of the shift; and a shift along `(inner, outer)`
gives equality."

**Why it is true.** It is the Cauchy-Schwarz inequality: the difference of the two sides is
the square `(outer × outer_shift − inner × inner_shift)²`. The theorem does not name the
Hessian; the eigenvalue is read off from parts 2 and 3, since the product of the two shifts
does not enter the second-order term of the cost.

![Two panels. Left: twice the cost of a shift of length 0.0001 divided by its squared length, against the angle of the shift from the direction (inner, outer), for four fits; the markers lie on the curves sharpness times cosine squared, highest at angle zero and zero at plus and minus 90 degrees. Right: the largest numerical Hessian eigenvalue against outer squared plus inner squared for 1 000 random fits, all on the line of equality.](sharpness-of-a-fit.png)

***Measured** by the sections S1 and S2 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Left: four fits, `2 × cost / length²` (markers) on `sharpness × cos²` (lines), to 7e-5 of the sharpness; two fits have the sharpness 4.25, so their curves lie on each other. Right: the largest eigenvalue of the Hessian by finite differences against `outer² + inner²` at 1 000 fits, to a relative gap of 2e-12. Control: at points that are not fits (miss 0.5) the formula of part 1 misses the cost by at least 0.375.*

**Rests on no other theorem of the repository**, only on Mathlib.

> **Key takeaway.** At a fit of two weights in a row, the sharpness is the sum of their squares.

## 9. When no fit is flat enough

Every fit has a strength of at least `2 × |label|` (Theorem 1). If that is above the edge
`2 / lr`, no fit can hold. The prediction P3 took `lr = 0.2` and
`label = 5.5`, so twice the label is 1.1 times the edge. From a balanced start the run
does not blow up and does not converge. After the first 100 steps the miss is never
above 1.85 in size, the loss is never under 0.91, and the miss alternates between −1.351
and 1.851 exactly: a cycle of period two (predicted: **held**). For balanced weights the cycle has a
closed form (**argued** by solving the two equations, **not** a Lean theorem): when
`lr × label > 1` the step swaps `(√(label + 3/lr) − √(label − 1/lr)) / 2` and
`(√(label + 3/lr) + √(label − 1/lr)) / 2`. **Measured**: one step swaps them to 4e-15 for 100
settings with `lr × label` from 1.01 to 3, and the run ends on them to 5e-15 for 40 settings
from 1.01 to 1.2; at 0.9 it ends on the single weight `√label`. A scan of 101 values of
`2 × lr × label` from 1.5 to 2.5 had no prediction. The run converges up to 1.99, cycles
with period two from 2.00 to 2.47 and with period four from 2.48 to 2.50, and never
diverges (**measured**; the value 2.00 is a very slow approach to zero that the rule
reads as a cycle). A bounded swing around a fit that is too sharp to hold is one way to
train at the edge without converging (**argued** for a network).

![Three panels. Left and middle: the miss against the step for the first 60 and the last 20 of 100 000 steps; after three steps it alternates between about 1.85 and minus 1.35 and never changes. Right: the misses of the last 64 steps against twice the learning rate times the label; they are zero up to 2, split into two branches that widen from 2.0 to 2.47, and into four at 2.48 to 2.5.](two-cycle.png)

***Measured** by the section P3 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb). Left and middle: the run with `2 × lr × label = 2.2`. Right: the scan. Each dot is a miss from the last 64 of 100 000 steps. Left of the dashed line there is a fit flat enough to hold and the run converges to it. Right of it there is none, and the run settles into a swing between two values, then four.*

## 10. What a network does

**A small network climbs to the edge and stays there.** A tanh network with 1, 32, 32
and 1 units fits a Chebyshev polynomial of degree 4 at 20 points by full-batch gradient
descent. The sharpness is the largest eigenvalue of the exact Hessian. A reference run
with a small learning rate (0.0025, so that `lr × sharpness` stays under 0.5) shows where
the sharpness goes when nothing stops it: from 12.1 to 121.6, ten times (predicted at
least twice: **held**). Two main runs then put the edge at a half and at a quarter of
that.

| | learning rate | edge `2 / lr` | median sharpness, second half | over the edge | steps with a rising loss, second half | loss at the end over the start |
|---|---|---|---|---|---|---|
| run A | 0.0329 | 60.8 | 60.8 | 1.000 | 21.3% | 0.0082% |
| run B | 0.0658 | 30.4 | 30.2 | 0.992 | 4.8% | 0.019% |

Each main run follows the reference run until its sharpness reaches `2 / lr`, and then
it stays there in a saw-tooth: the sharpness climbs a little past the edge, the loss
spikes, and the sharpness drops back (predicted within 15% of the edge, with a loss that
rises on at least 1% of the steps and still ends under 10% of its start: **held**, one
seed). Each spike of the loss looks like the swing of Theorem 1 and each drop of the
sharpness like what the swing buys; that reading is **argued**, since the mechanism is
proved for the product model and not for this network.

![Two panels against the flow time. Top: the sharpness of the reference run rises smoothly from 12 to 122; the two main runs follow it until they reach their dashed lines at 60.8 and 30.4 and then stay on those lines in a saw-tooth that dies down. Bottom: the loss on a log axis; the main runs fall like the reference run with sharp spikes at each tooth.](network-sharpness.png)

***Measured** by the section P4 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb), one seed. Top: the sharpness against `lr × step`. Grey: the reference run with `lr = 0.0025`. Blue and purple: the main runs A and B; the dashed lines are their edges `2 / lr`. Bottom: the loss of the three runs. The climb is the same in all three until a run meets its edge. After that the sharpness stays at the edge and the loss still falls, with a spike each time the sharpness passes the edge.*

**With momentum the sharpness did not rest at the moved edge.** The same network with
heavy-ball momentum 0.9 and `lr = 0.0625`, so that the edge of the linear model with
momentum, `3.8 / lr = 60.8`, is again half of the reference. The prediction was a median
sharpness within 20% of 60.8 over the second half of the run. It was 31.4, a ratio of
0.52: **failed**. The sharpness climbed past 60.8 three times, to between 70 and 75, and
each time it fell at once to about 25. It ended at 32.1 (one seed, 800 steps). So
`3.8 / lr` is where the swinging starts, as Theorem 5 says, and in this run of 800 steps it is
not where the sharpness rests.

**A run twenty times as long, three seeds** (predictions written first; 16 000 steps, the same
learning rate).

| seed of the network | median sharpness, last quarter | over `3.8 / lr = 60.8` |
|---|---|---|
| 0 | 60.8 | 1.00 |
| 1 | 56.4 | 0.93, still rising slowly |
| 2 | 32.0 | 0.53, still rising slowly |

Seed 0, the one of the 800-step run, climbed back after its falls and settled on the momentum
edge. Seeds 1 and 2 stopped swinging early, with the loss already under 1e-4, and their
sharpness then crept upwards under the edge. So `3.8 / lr` is a level the sharpness can rest
at and a ceiling it drifted towards, not one it reaches in every run (**measured**). Two
predictions **failed**: that no seed would come within 0.8 of the edge, and that all would
rest near `2 / lr = 32`.

![The sharpness against the step for three seeds with momentum 0.9 over 16 000 steps. Seed 0 oscillates for about 2 000 steps and then lies on the dashed line at 60.8. Seed 1 rises slowly from 50 to 57. Seed 2 rises slowly from 23 to 33.](momentum-long-run.png)

***Measured** by [`edge_of_stability_returns.ipynb`](edge_of_stability_returns.ipynb). Green,
dashed: `3.8 / lr`. Grey, dashed: `2 / lr`.*

**The way back, looked at in the network.** For run A, over 4 000 steps from the middle of the
run, the slope of the loss along the top eigenvector of the Hessian, `x`, was recorded at every
step. Where `x²` was in its top tenth the sharpness fell by 0.0095 a step on average, and where
it was in its bottom half it rose by 0.0011 (predicted signs: **held**). This is the direction
the third-order argument of [@damian2023self] gives (**recollected**). A second prediction,
that `|x|` grows in steps with a sharpness more than 2% over the edge and shrinks more than 2%
under it, **failed** as written: the sharpness stayed within 2% of the edge, so no step counted
(**measured**, one seed). No theorem here covers this network.

![Two panels over 200 steps. Left: the sharpness rises slightly above the dashed edge and starts to zigzag. Right: the squared slope along the top direction grows from near zero to 0.008.](swing-and-sharpness.png)

***Measured** by [`edge_of_stability_returns.ipynb`](edge_of_stability_returns.ipynb): the
swing growing while the sharpness is over the edge (grey, dashed).*

![The sharpness of the run with momentum against the step. It climbs past the dashed line at 60.8 to about 73 near step 190, drops at once to about 22, climbs past the line again near steps 330 and 470 and drops each time, and ends level at 32, on the lower dashed line.](network-momentum.png)

***Measured** by the section P5 of [`edge_of_stability.ipynb`](edge_of_stability.ipynb), one seed. Blue: the sharpness with momentum 0.9. Green, dashed: `3.8 / lr`, the edge of the linear model with momentum. Grey, dashed: `2 / lr`, the edge without momentum. The sharpness passes the upper line three times and falls back each time; its median over the second half is 31.4, about half of the predicted level.*

## 11. What to do with it

- **The learning rate chooses the sharpness.** A fit holds only where the sharpness is
  under `2 / lr` (**proved** for one direction without momentum). A small network whose sharpness would have reached 122 stayed at 60.8 with `lr = 0.0329` and at 30.2 with `lr = 0.0658` (**measured**, one seed). To end in a flatter place, raise the learning rate.
- **A loss that jumps is not a failed run.** Past the edge the miss swings, and the
  swinging is what lowers the sharpness (**proved** for the product model). In one run of the network the loss rose on 21% of the steps of the second half and still ended at 0.008% of its start (**measured**). Judge such a run by its trend over many steps.
- **Above twice the edge, expect divergence; warm up to stay under it.** With a label of
  zero the strength falls only while `lr × strength` is under 4 (**proved**). The three starts between `2 / lr` and `4 / lr` came back, and the start above `4 / lr` diverged in 9 steps (**measured**).
- **Keep the layers balanced.** Fits of the same function are sharper the more unequal the
  weights: `strength² = imbalance² + 4 × label²` (**proved**). A badly scaled start
  leaves a smaller largest learning rate. For the label 1 the weights `(3.45, 0.29)` fit with a strength of 12 and the weights `(1, 1)` with a strength of 2.
- **If the loss settles into a steady swing, the learning rate is too large for any
  fit.** Every fit has a strength of at least `2 × |label|` (**proved**), and a fit
  sharper than the edge does not hold (**proved** for the linear rule). In the product model the run then swung between two values for ever, for every `2 × lr × label` from 2.00 to 2.47, and did not diverge (**measured**). Lower the learning rate until the swing dies.
- **Expect a run past the edge to land about as far under it.** In the product model a start
  at 1.02 times the edge ended at 0.98 times (**measured**, argued near the edge); farther
  starts land lower. A run that settles cannot end above the edge (**proved**).
- **With momentum, use the edge `2 × (1 + β) / lr`.** Over it a direction's error can grow
  for ever (**proved** for the linear model, Theorem 6); under it no real factor reaches one
  (**proved**, Theorem 7) and every grid point tried shrank (**measured**).
  In one network with momentum 0.9 the sharpness passed `3.8 / lr` three times and fell back each time within 800 steps (the prediction that it would rest there **failed**). In 16 000 steps that seed settled there and two other seeds stayed under it (**measured**). Read that number as the level where the swings start and as a ceiling.

## Also proved: under the momentum edge every state dies, and the two swapped points

In [`UnderAndOver.lean`](UnderAndOver.lean) (**proved**).

**Under the momentum edge every state tends to zero**, for momentum between −1 and 1 and `0 < learning_rate × strength < 2 (1 + momentum)`. This closes what Theorems 7 and 8 left open.

```lean
theorem under_the_momentum_edge_every_state_tends_to_zero
    (learning_rate momentum strength : ℝ)
    (the_momentum_is_above_minus_one : -1 < momentum)
    (the_momentum_is_under_one : momentum < 1)
    (the_step_is_positive : 0 < learning_rate * strength)
    (under_the_edge : learning_rate * strength < 2 * (1 + momentum))
    (state : MomentumState) :
    Tendsto (fun step_count =>
        (TAKE_MOMENTUM_STEP learning_rate momentum strength)^[step_count] state)
      atTop (𝓝 (0, 0)) := by
```

It is true because both growth factors have size under one: a real one by Theorem 7, and two complex ones because each has squared size equal to the momentum.

**Over the edge the balanced step swaps two points.** With both weights equal and `learning_rate × label > 1`:

```lean
theorem over_the_edge_the_balanced_step_swaps_two_points
    (learning_rate label : ℝ) (learning_rate_is_positive : 0 < learning_rate)
    (over_the_edge : 1 < learning_rate * label) :
    let sum := Real.sqrt (label + 3 / learning_rate)
    let difference := Real.sqrt (label - 1 / learning_rate)
    let low := (sum - difference) / 2
    let high := (sum + difference) / 2
    low < high
      ∧ TAKE_STEP_ON_OUTER learning_rate label low low = high
      ∧ TAKE_STEP_ON_INNER learning_rate label low low = high
      ∧ TAKE_STEP_ON_OUTER learning_rate label high high = low
      ∧ TAKE_STEP_ON_INNER learning_rate label high high = low := by
```

It is true because the two points have product `1 / learning_rate` and sum of squares `label + 1 / learning_rate`. That the run is drawn to this pair, and for which rates, is **measured** only.

![Left: the size of the state against steps for momentum 0, 0.5 and 0.9, falling at 0.99 of the edge and rising at 1.01. Right: the two swapped weights against learning rate times label, opening like a fork around the square root of the label.](momentum-edge-and-swap.png)

**Measured** ([`momentum_edge.ipynb`](momentum_edge.ipynb), one seed, [prediction](PREDICTIONS-momentum-edge.md) held): one step swaps the points to 2.4e-15 at 100 values of the rate.

## How this meets the squiggly line

The fits of the product model are one function with many pairs of weights: multiply
`outer` by `c` and divide `inner` by `c` and the output does not change. The sharpness
does. The page [Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)
shows for a model that is linear in its weights (**proved**) that multiplying all the
parameters by one number `c` is a change of the learning rate by a factor `c²`. The chain
rule gives that for any network (**argued**; **measured** on a tanh network with 8 hidden
units, to 2e-15). That is one number on all the weights, not the trade between `outer` and
`inner`. So the edge is not a fact about the function. It is a fact
about the learning rate measured against the sharpness of the weights that were chosen
to write the function, and gradient descent at the edge moves towards the balanced way
of writing it. In the product model a larger label raises the sharpness of the flattest fit,
`2 × |label|`, towards the edge (**proved**, Theorem 1). That a squigglier function needs
larger weights however it is written, and so sits nearer the edge, is **argued**.

## What is not shown

- **General networks.** The product model has two weights and one label. For a general
  loss the same mechanism is derived from the third-order term in [@damian2023self]
  (**recollected**). Here a network is only **measured**, one seed.
- **That the product model converges from past the edge.** If it converges to a fit it ends
  under the edge (**proved**, Section 4). That it converges is **measured**, and the formula
  `2 − r` near the edge is **argued**. A missing piece for a proof of convergence is a lower
  bound on how much the imbalance falls while the miss swings.
- **The way back for a network with an activation.** Proved for two linear layers of any
  width and one label. For the tanh network it is **measured** only: the excess of Section 4
  has no counterpart there, and a proof needs a bound on the third derivative of the loss
  along the training path.
- **That runs between `2 / strength` and `4 / strength` converge with a label of zero.**
  The fall of the strength is proved, the convergence is **measured**.
- **Why the sharpness of a network climbs.** Proved for two weights and for a linear network
  with one hidden layer of any width, and false for a saturating unit (Section 6). For a
  trained network with an activation it is **open**: the sign of `⟨gradient, H gradient⟩` has
  to be found along the path of training, and the statement is about one output, while the
  sharpness of a data set is the top eigenvalue of a sum over the inputs.
- **Mini-batches.** With steps on part of the data the edge is reported to be a
  different quantity. Not covered.
- **That every state shrinks under the momentum edge.** Theorem 7 is about real factors and
  Theorem 8 gives two equalities. **Measured** on a grid; without a swing **argued**.
- **The product model past the edge.** That a fit
  over the edge does not hold in this nonlinear model, the cycle of period two and its closed
  form: **argued** or **measured**, no Lean theorem yet.
- **Momentum in a model whose strength moves, and adaptive methods such as Adam.** The
  momentum theorems are for the linear model; one network is measured.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Run it yourself

```bash
cd book/connection-to-how-training-works/edge-of-stability
python -m jupyter nbconvert --to notebook --execute --inplace edge_of_stability.ipynb
```

It runs on a processor; the last run took 50 minutes on a shared machine, the first about ten. Most of that is the exact Hessian of the network and the long product runs. The last cell of the notebook gives the command used here. The predictions were written first. [`PREDICTIONS-edge-of-stability.md`](PREDICTIONS-edge-of-stability.md): nine checks of formulas, which all hold and each of which has a control that fails as it should, and five hypotheses, of which three held and two failed. [`PREDICTIONS-edge-of-stability-followup.md`](PREDICTIONS-edge-of-stability-followup.md), written later and before its own run: three checks of the momentum theorems and nine hypotheses, of which the three checks and eight hypotheses held and one (Q3, which fits of the product model hold) **failed**; every control failed as it should, and one hypothesis (Q4) had no control of its own. [`PREDICTIONS-edge-of-stability-followup-2.md`](PREDICTIONS-edge-of-stability-followup-2.md), for Theorem 9: two hypotheses, which held, and a control that failed as it should.

The newer notebook, [`edge_of_stability_returns.ipynb`](edge_of_stability_returns.ipynb),
runs on a processor in about fifteen minutes: L1 to L3, M2 and N1 held, M1, M3 and N2 failed.

## Check yourself

1. The learning rate is 0.05. Where is the edge, and where is it with momentum 0.9?
   *(2 / 0.05 = 40; with momentum 2 × 1.9 / 0.05 = 76.)*
2. `outer = 4`, `inner = 0.5`, `label = 2`. What are the miss, the strength and the
   imbalance? *(Output 2, miss 0; strength 16.25; imbalance 15.75.)*
3. For the label 2, what is the strength of the flattest fit, and at which weights?
   *(2 × 2 = 4, at `outer = inner = √2`.)*
4. With `lr = 0.1` and a miss of 3, by what factor does one step change the imbalance?
   *(1 − 0.01 × 9 = 0.91.)*
5. The label is zero, `lr = 0.1`, and the strength is 30. Does the next step raise or
   lower the strength? *(The rate is 3, under 4: it lowers it.)*
6. `lr = 0.2` and the label is 6. Can gradient descent stay at a fit? *(No: every fit has
   a strength of at least 12, and the edge is 10.)*

7. Momentum 0.9 and `lr × strength = 3.9`. Does the error grow? *(The edge is
   `2 × 1.9 = 3.8`, and 3.9 is over it: there is a state that grows.)*
8. Momentum 0.81 and the error swings. By what factor does it shrink per step?
   *(`√0.81 = 0.9`.)*

## Key takeaways

- A fit holds under gradient descent only where the sharpness is below `2 / lr`
  (**proved** for a model that is linear in its weights); with momentum `β` the number
  is `2 × (1 + β) / lr`: over it a flipping error grows, under it no real factor reaches
  one, and a step multiplies an energy by `β` (**proved**).
- In the product model the strength grows while the output is short of the label
  (**proved**): the climb.
- A swinging miss multiplies the imbalance by `1 − lr² × miss²`, and at a fit
  `strength² = imbalance² + 4 × label²` (**proved**): past the edge the model moves to a
  flatter fit.
- With a label of zero the strength falls at every step while `lr × strength` is under 4
  (**proved**): the catapult.
- **Measured**, one seed: a small tanh network's sharpness rose from 12 to 122 with a small learning rate and stayed at 1.000 and 0.992 times `2 / lr` with two larger ones, while the loss still fell. Two predictions **failed**: a start at 1.5 times the edge landed at 0.22 times it, under the predicted range, and with momentum 0.9 the sharpness did not rest at `3.8 / lr`. A later prediction, that every fit over the edge ends with a different strength, **failed** because 30 of 60 runs diverged and had none.

## Our contributions

The mechanisms are known from the literature; the page adds Lean proofs for two weights and two linear layers, and failed predictions.

- **Negative result.** The prediction that a product model started past the edge would end between 0.5
  and 1.0 times the edge **failed**: the start at 1.5 times the edge ended at 0.22 times.
- **Negative result.** The prediction that with momentum 0.9 the median sharpness of a tanh network would
  stay within 20% of the momentum edge of 60.8 **failed**: it was 31.4 (one seed, 800 steps).
- **Negative result.** The prediction that all 60 fits over the edge would end with a different strength
  **failed** as written: 30 of them ran off to infinity and had no end strength.
- **New measurement.** A tanh network's sharpness rose from 12.1 to 121.6 with a small learning rate, and
  with two larger ones its median sat at 1.000 and 0.992 times `2 / learning rate` (one seed).
  **measured**.
- **New proof in Lean.** For two multiplied weights, the change of the imbalance in one step, and for
  heavy ball momentum, the growth of a flipping error over the edge; the proofs checked by Lean
  (`the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step`,
  `over_the_momentum_edge_a_flipping_error_grows_by_the_same_factor_at_every_step`) were written for this
  book. **proved**.
- **New proof in Lean.** A converging run of the product model ends at a strength of at most
  `2 / lr` (`a_run_that_settles_lands_under_the_edge`), and in two linear layers of any width
  one step scales the excess over the flattest fit by `(1 − (lr × miss)²)²`
  (`in_two_linear_layers_a_step_scales_the_excess_by_a_square`). **proved**.
- **Negative result.** With momentum over 16 000 steps the three seeds rested or drifted at
  1.00, 0.93 and 0.53 of `3.8 / lr`; the predictions that none would pass 0.8 and that all
  would rest near `2 / lr` **failed**.
- **New proof in Lean.** Under the momentum edge every state tends to zero (a textbook fact of
  heavy ball), and over the edge the balanced product model swaps two points. **proved**.
- **Known.** Progressive sharpening and the edge of stability (Cohen and others 2021), self-stabilisation
  (Damian and others 2023) and product models of the edge (Zhu and others 2023).
- **Known.** The catapult mechanism (Lewkowycz and others 2020) and the classical stability region of the
  heavy ball method.

## Bibliography

- [@cohen2021edge]
- [@damian2023self]
- [@lewkowycz2020large]
- [@zhu2023understanding]
