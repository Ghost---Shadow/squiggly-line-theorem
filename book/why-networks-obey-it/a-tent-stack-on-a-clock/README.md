# A tent stack on a clock

**Proofs:** [`TentClock.lean`](TentClock.lean) and, for gradient descent from zero in Section 11, [`ShortestFit.lean`](ShortestFit.lean). The first reuses [`LinearDenoiser.lean`](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/LinearDenoiser.lean) and [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean).
**Experiments:** [`tent_clock.ipynb`](tent_clock.ipynb), with the predictions written before the first run in [`PREDICTIONS-tent-clock.md`](PREDICTIONS-tent-clock.md) and before the second in [`PREDICTIONS-tent-clock-followup.md`](PREDICTIONS-tent-clock-followup.md). Gradient descent from zero is in [`shortest_fit.ipynb`](shortest_fit.ipynb) ([`PREDICTIONS-tent-clock-shortest-fit.md`](PREDICTIONS-tent-clock-shortest-fit.md)).
**In the repository:** the table of [the variants](../../the-squiggly-line-theorem/the-sine/README.md#variants) has one row for each model of the book. This page is the row of this model. The theorems about where gradient descent from zero ends are in [`ShortestFit.lean`](ShortestFit.lean).

> **Why it matters.** A stack of folds can be followed as a clock, which makes the training of a deep
> but simple model exact.
>
> **Where it fits.** A model page in the kernel picture, after [The kernel](../the-kernel/README.md).

> Every model of the book has a row in the table of the variants, and no row had every
> cell proved. The page
> [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
> came nearest, and it showed what makes a cell provable: a loss that is an exact parabola
> in the trained weights. This page builds a model on that idea and on three more choices,
> and checks every cell.
>
> The model reads whole numbers on a clock. A fixed stack of tent layers, made of ReLU
> units, turns the place on the clock into waves, one wave from each layer, with twice
> the squiggles at each layer. A skip carries every wave to the last layer, and only the
> last layer is trained.
>
> All seventeen cells are **proved** in Lean, in 29 theorems and one theorem from an
> earlier chapter. The notebook measures each theorem on the
> real model: 24 of its 26 checks passed, and the two that did not are rounding errors
> against a tolerance that was set too tight. Of the four hypotheses that no theorem
> covers, three held and one **failed**: on a clock the distance does not turn up again
> past the best squeeze, as the bound does. It stays level.
>
> The first model had a flaw that no proof showed and the first run of the notebook did:
> every wave of a tent is even, so the model could not tell a place from its mirror
> place. Each wave now comes in two phases (Section 12).
>
> The row is green because of what the model leaves out. Section 12 lists what a green
> cell here does not say, cell by cell. Three cells are proved in a form that is weaker
> than the usual one, and the page says where.

**How to read this page.** Section 1 is the model in one picture and the reason for each
choice. Section 2 fixes the notation, with the standard names beside the book's words.
Section 3 is an example you can do by hand. Sections 4 and 5 are about the clock: what a
squeeze does to it, and what whole numbers cost. Sections 6 to 9 are about the trained
last layer, one direction at a time. Sections 10 and 11 are the two results that needed a
new proof: where the noise in the weights peaks, and why spare features are weight decay.
Section 12 is the tent stack itself. Section 13 says what the green row does not mean, and
Section 14 what to do with it. Section 15 lists the questions people ask about a
training run and what this model answers.

**Prerequisites.** **You need:** the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)
and the chapter [The kernel](../the-kernel/README.md). Section 10 uses the chapter
[Double descent](../../connection-to-double-descent/double-descent/README.md), and Section 12 the chapter
[Folds](../../connection-to-the-wind-tunnel/folds/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the file above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

## 1. The model in one picture

![A diagram in four parts from left to right. Two tokens are added and marked as one place on a clock of 17 places. Four tent layers are drawn as waves over the clock with 1, 2, 4 and 8 squiggles, each in two phases a quarter turn apart, and an arrow labelled skip leaves every layer. A box says norm: orthonormal over the clock. A last box says trained last layer, one weight per wave, amplitude one over the frequency, with a row of small bars under it for the spare features, one per training place.](tent-clock-diagram.png)

*The model, drawn by the section "Diagrams" of [`tent_clock.ipynb`](tent_clock.ipynb).
Everything to the left of the last box is fixed. The last box holds the only trained
weights.*

Each part is an established piece. A stack of tent layers is the standard example of what
depth buys ([@telgarsky2016benefits], **recollected**). The same stack with a skip from
every layer is how a ReLU network is built to follow a smooth curve
([@yarotsky2017error], **recollected**). Adding tokens on a clock is the task on which a
network was seen to learn late, after it had fitted its training set
([@power2022grokking], **recollected**). Training only the last layer of a fixed network
is a linear probe ([@alain2016understanding], **recollected**).

The model was chosen cell by cell. Each choice removes the reason why a cell of an earlier
row could not be proved.

| Choice | The cell it makes provable | What went wrong without it |
|---|---|---|
| Only the last layer is trained, with the squared error | the nine habits of training, and "learns faster" | The loss of a network is not a parabola in its weights. On the page of the denoiser, weight decay in a small network did not act as the proof for the linear model said. |
| The squeeze is its own dial | Flat | On the page of the denoiser the squeeze was the noise level, and the error after training rose with it. |
| The squeeze shares no factor with the size of the clock | Flat, and "learns faster" | On the page [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md), a squeeze could make two inputs with different labels collide, and could never reach some frequencies. |
| The fixed part is a stack of tent layers | Depth separation | A stack of linear layers is one layer. |
| A skip from every layer | Skip and norm | A tent layer sends two inputs to one output (Theorem 11). |
| Each wave in two phases, a quarter turn apart | Double descent, benign overfitting | Every wave of a tent is even, so a place and its mirror place had the same features. In the first run 196 of 200 training sets of 40 places had fewer than 40 different rows (Section 12). |
| The training set is stored, with noise in its labels | Double descent, benign overfitting | With fresh noise at every step there is no threshold to peak at. |
| One weak spare feature for each training place | Benign overfitting | Without spare features a fit through every noisy label has nothing to hold the noise down. |

## 2. Setting and notation

| The book's word | Standard name | What it is |
|---|---|---|
| clock, `clock_size` | the integers modulo `n`, a cyclic group | `n` places in a circle; here `n` is odd |
| place | residue | the sum of the tokens, read on the clock |
| squeeze | frequency multiplier | a whole number that the place is multiplied by before the model reads it |
| shares no factor | coprime | the squeeze and `clock_size` have no common divisor above 1 |
| tent layer, `APPLY_TENT` | tent map, two ReLU units | `2 × relu(x) − 4 × relu(x − 1/2)` |
| wave | feature of the last layer | the output of one tent layer over the clock |
| phase | the cosine and the sine of one frequency | the same wave, shifted by a quarter turn |
| norm | whitening (ZCA), orthonormal basis | the waves are made orthonormal over the clock |
| amplitude | feature scale | the wave of index `f` is multiplied by `1 / f` |
| weight | readout weight, linear probe | the trained number of one wave |
| direction | eigenvector of `featuresᵀ features`, singular direction | a combination of weights that trains on its own |
| strength | eigenvalue of `featuresᵀ features`, squared singular value | how much the training places feel the direction |
| decay | weight decay, the ridge penalty, `λ` | the loss has `decay × weight²` added |
| sharpness | eigenvalue of the Hessian of the loss | `2 × (strength + decay)` |
| factor | contraction factor of gradient descent | `1 − learning_rate × sharpness` |
| threshold | interpolation threshold | as many features as training places |
| what is left | residual of a feature after projecting out the others | the part of a feature that no other feature can make |
| spare feature | a junk feature, an indicator feature | `√floor` at one training place and zero at every other place |
| floor | ridge parameter, smallest eigenvalue of the kernel | what the spare features add to every strength |
| reach, slope limit | covering radius, Lipschitz constant | as in [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) |

What is fixed and what is trained:

| Part | What it does | Trained |
|---|---|---|
| tokens | two or more whole numbers are added, and the sum is read on the clock | no |
| squeeze | the place is multiplied by a whole number that shares no factor with `clock_size` | no: it is a dial |
| tent stack | layer `k` makes a wave with `2^(k−1)` squiggles; a channel with an odd squeeze `j` makes the frequencies `j × 2^(k−1)` | no |
| phases | every wave is made twice: as it is, and shifted by a quarter turn | no |
| skip | every layer sends its wave to the last layer | no |
| norm | the waves are made orthonormal over the clock, by symmetric whitening ([@kessy2018optimal], **recollected**) | no |
| amplitude | the wave of index `f` is multiplied by `1 / f` | no |
| last layer | one weight for each wave; gradient descent on the squared error, with or without weight decay | **yes** |
| spare features | one for each training place | their weights are trained |

```python
def tent(x):                                   # APPLY_TENT: two ReLU units
    return 2 * torch.relu(x) - 4 * torch.relu(x - 0.5)

def raw_waves(tokens, clock_size, squeeze, layers, odd_channels):
    place = tokens.sum(dim=-1) % clock_size    # the tokens are added on the clock
    waves = []
    for odd in odd_channels:                   # each channel has its own odd squeeze
        x = (squeeze * odd * place % clock_size) / clock_size
        for depth in range(1, layers + 1):
            for shift in (0.0, 0.5 ** (depth + 1)):    # the two phases, a quarter turn of this wave apart
                h = (x + shift) % 1
                for _ in range(depth):
                    h = tent(h)                # `depth` tent layers: 2 ** (depth - 1) squiggles
                waves.append(h)                # the skip: every depth reaches the last layer
    return torch.stack(waves, dim=-1)

features = (raw_waves(...) - mean_over_clock) @ whitening / frequency   # the norm, then the amplitude
prediction = features @ weights                # the only trained weights
loss = ((prediction - labels) ** 2).sum() + decay * (weights ** 2).sum()
```

The theorems about the trained layer (Sections 6 to 9) are for one direction. For the
whole layer the loss is the sum of the losses of its directions, plus a number that no
weight can change (**proved**, [`WholeLayer.lean`](WholeLayer.lean)). The directions are
the eigenvectors of `featuresᵀ features`, which exist
(`a_trained_layer_has_orthonormal_directions_that_it_only_stretches`), and a step of
gradient descent on the whole layer is one step of each direction on its own
(`a_step_of_the_whole_layer_is_a_step_of_each_direction_on_its_own`). The notebook checks
every theorem on the directions of the real model.

```lean
theorem the_loss_of_the_whole_trained_layer_is_the_sum_of_the_losses_of_its_directions
    (features : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (the_decay_is_not_negative : 0 ≤ decay)
    (directions : OrthonormalBasis Direction ℝ Weights)
    (strength : Direction → ℝ)
    (each_direction_is_only_stretched :
      ∀ i, LinearMap.adjoint features (features (directions i)) = strength i • directions i)
    (weights : Weights) :
    let weight_in := fun i => inner ℝ (directions i) weights
    let target := fun i => inner ℝ (directions i) (LinearMap.adjoint features labels) / strength i
    let loss_of_the_layer := ‖labels - features weights‖ ^ 2 + decay * ‖weights‖ ^ 2
    let what_no_weight_can_change := ‖labels‖ ^ 2 - ∑ i, strength i * target i ^ 2
    loss_of_the_layer
      = what_no_weight_can_change
        + ∑ i, GET_READOUT_LOSS (strength i) decay (target i) (weight_in i) := by
```

*Read aloud:* measure the weights along directions that `featuresᵀ features` only stretches.
The squared error with weight decay is then one readout loss for each direction, added up,
plus `what_no_weight_can_change`. A direction of strength zero has the target zero.

## 3. An example you can do by hand

**A clock of 5 places, squeezed by 2.** The places 0, 1, 2, 3, 4 are read at 0, 2, 4, 1, 3.
Every place is read once. A wave with the values 0, 0.4, 0.8, 0.8, 0.4 becomes
0, 0.8, 0.4, 0.4, 0.8: the same five numbers in another order. The sum of the squares is
1.6 before and after.

**A clock of 6 places, squeezed by 2.** The places are read at 0, 2, 4, 0, 2, 4. The places
1, 3 and 5 are never read, and the places 0 and 3 read the same entry. If they have
different labels, no table read through this squeeze fits both. The squeeze 2 shares the
factor 2 with 6. That is why the clock of this model is odd: a tent layer doubles.

**Whole numbers.** Take a clock of 101 places and a wave of slope 2, squeezed by 5. One
place moves the input of the wave by `5 / 101`, so the output by at most `10 / 101 = 0.099`.
A fit that lands between two places is at most half a place from one of them, which costs
at most `0.0495`. The other price is the reach of the squeezed curve, `0.5 / 5 = 0.1`. A
larger squeeze lowers the second and raises the first. They are equal at the squeeze
`√(2 × 101 × 0.5 / 2) = 7.1`, and there the sum is `√(2 × 0.5 × 2 / 101) = 0.141`.

**The trained weight.** One direction with the strength 1 and the target 2, no decay.
The loss is `(weight − 2)²` and the sharpness is 2. With the learning rate 0.25 the factor
is `1 − 0.25 × 2 = 0.5`: from a weight of 0 the gap is 2, then 1, then 0.5, and the
weights are 0, 1, 1.5, 1.75. With a decay of 1 the loss is `(weight − 2)² + weight²`. Its
lowest point is at the weight 1, half the target, the sharpness is 4, and the same
learning rate lands on it in one step. With the learning rate 1.1 and no decay the product
is 2.2, over 2, and the gap is multiplied by −1.2 at every step.

## 4. A squeeze only reorders the clock

### Theorem 1 (a squeeze that shares no factor with the clock reorders its places)

> Multiply every place of a clock by a whole number that shares no factor with the size of
> the clock. Every place is then read exactly once (**proved**). So a sum over the clock
> of anything that is measured at a place is the same with and without the squeeze, and
> the loss summed over all shifts of the model is the same at every squeeze: the claim
> "Flat", exactly, for any labels (**proved**). No frequency is lost and no two places
> collide (**proved**).

```lean
theorem a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places
    (clock_size squeeze : ℕ)
    (no_common_factor : Nat.Coprime squeeze clock_size) :
    Function.Bijective (fun place : ZMod clock_size => (squeeze : ZMod clock_size) * place) := by
```

*Read aloud:* the map that sends a place to the squeeze times the place is one to one and
onto.

```lean
theorem the_average_loss_over_all_shifts_is_the_same_at_every_squeeze
    (clock_size squeeze : ℕ) [NeZero clock_size]
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (model labels : ZMod clock_size → ℝ) :
    let loss_of_the_squeezed_model :=
      ∑ shift, ∑ place, (model ((squeeze : ZMod clock_size) * (place + shift)) - labels place) ^ 2
    let loss_of_the_model :=
      ∑ shift, ∑ place, (model (place + shift) - labels place) ^ 2
    loss_of_the_squeezed_model = loss_of_the_model := by
```

*Read aloud:* take any model and any labels on the clock. Add up the squared error over
every place and every shift of the model. The total does not depend on the squeeze. The
shift is the random phase of the theorem for sines.

```lean
theorem summed_over_the_clock_a_squeezed_model_is_the_model
    (clock_size squeeze : ℕ) [NeZero clock_size]
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (measured : ZMod clock_size → ℝ) :
    ∑ place, measured ((squeeze : ZMod clock_size) * place) = ∑ place, measured place :=
```

```lean
theorem every_frequency_on_the_clock_is_the_squeeze_times_exactly_one_frequency
    (clock_size squeeze : ℕ)
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (target_frequency : ZMod clock_size) :
    ∃! base_frequency : ZMod clock_size,
      (squeeze : ZMod clock_size) * base_frequency = target_frequency :=
```

```lean
theorem after_a_squeeze_that_shares_no_factor_every_table_of_labels_can_still_be_fitted
    (clock_size squeeze : ℕ)
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (labels : ZMod clock_size → ℝ) :
    ∃ table : ZMod clock_size → ℝ,
      ∀ place, table ((squeeze : ZMod clock_size) * place) = labels place := by
```

```lean
theorem a_tent_layer_keeps_the_energy_of_the_wave_on_an_odd_clock
    (clock_size : ℕ) [NeZero clock_size]
    (the_clock_is_odd : Nat.Coprime 2 clock_size)
    (wave : ZMod clock_size → ℝ) :
    let energy_after_one_more_layer := ∑ place, wave (2 * place) ^ 2
    let energy_before := ∑ place, wave place ^ 2
    energy_after_one_more_layer = energy_before := by
```

**Idea of the proof.** A whole number that shares no factor with `clock_size` has an
inverse on the clock: another whole number such that the product of the two is 1 on the
clock. Multiplying by the inverse undoes the squeeze, so the squeeze loses nothing. A sum
does not depend on the order of its terms. For the loss, fix one place and let the shift
run over the clock: the squeezed model is then read at every place once, and so is the
model without the squeeze. A tent layer reads the wave at twice the place, and 2 shares no
factor with an odd number.

**What it says about training.** On real inputs a squeeze by a whole number can never
learn a frequency that it does not divide, and it can make two inputs collide (the page
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)). Both come from a squeeze that
shares a factor with the period of the data. If the inputs are whole numbers with a
period, such as positions in a window, choose the period and the frequencies so that they
share no factor.

![Two panels. Left: two small grids of dots, the place read against the place. On a clock of 17 places squeezed by 3 every row and every column has exactly one dot. On a clock of 18 places squeezed by 3 only six rows have dots, three in each. Right: bars of the loss summed over all shifts at several squeezes. On the clock of 257 places all bars have the same height. On a clock of 255 places the bars at the squeezes 3, 5, 15 and 17 differ from the bar at the squeeze 1.](squeeze-reorders-the-clock.png)

*Graph of Theorem 1, **measured** by the sections C1 to C5. Left: on a clock of 17 places
the squeeze 3 reads every place once; on a clock of 18 it reads 6 places, three times
each. For the clock of 257 places every one of the 256 squeezes reads every place once,
and every table of labels is returned exactly through the squeezes 2, 3, 8 and 100. On an
even clock of 256 places one more tent layer changed the energy of a wave by 5.7%, and on
the clock of 257 by nothing. Right: the loss summed over all shifts, as a change from the
squeeze 1. For the model on 257 places it is the same at the squeezes 1, 2, 3, 8, 100 and
256, to 2.1e-16. For a table of random numbers on a clock of 255 places it moves by 7.9%,
47.9% and −11.2% at the squeezes 5, 15 and 17, which share a factor with 255. At the
squeeze 3 it moved by 0.34%, where the follow-up predictions file asked for more than 1%:
that control **did not fail as predicted**. The control of the first file, with a smooth
model, had moved by 0.019%.*

*The control, written again and predicted before its run
([`PREDICTIONS-tent-clock-again.md`](PREDICTIONS-tent-clock-again.md),
[`failed_checks_again.ipynb`](failed_checks_again.ipynb), seed 1): over 1 000 random tables on 255 places the median
change at the squeeze 3 is 4.5% (predicted 2% to 8%), and at the squeeze 2, which shares no factor with 255, the
largest is 4.3e-16. It **held**.*

## 5. What whole numbers cost

On real inputs the squiggly line theorem says that the curve of a squeezed model passes
within `reach / squeeze` of any target. On a clock the model is read only at whole places.
The fit of the theorem lands between two of them.

### Theorem 2 (rounding the fit to a whole place costs at most the slope times the squeeze over twice the clock)

> Let the curve of the squeezed model have a target height at a place that is a real
> number. The nearest whole place is at most half a place away, and there the model misses
> the target by at most `slope_limit × squeeze / (2 × clock_size)`. Moving the input by
> one whole place changes the answer by at most `slope_limit × squeeze / clock_size`
> (**proved**).

```lean
theorem rounding_the_fit_to_a_whole_place_costs_at_most_the_slope_times_the_squeeze_over_twice_the_clock
    (model : ℝ → ℝ)
    (slope_limit squeeze clock_size target real_place : ℝ)
    (the_model_has_a_slope_limit : ∀ a b, |model a - model b| ≤ slope_limit * |a - b|)
    (slope_limit_nonneg : 0 ≤ slope_limit)
    (squeeze_pos : 0 < squeeze)
    (clock_size_pos : 0 < clock_size)
    (the_curve_fits_at_the_real_place : model (squeeze * real_place / clock_size) = target) :
    let whole_place : ℤ := round real_place
    let miss_at_the_whole_place := |model (squeeze * whole_place / clock_size) - target|
    |(whole_place : ℝ) - real_place| ≤ 1 / 2
      ∧ miss_at_the_whole_place ≤ slope_limit * squeeze / (2 * clock_size) := by
```

*Read aloud:* `model` is any function with a slope limit, read at
`squeeze × place / clock_size`. If it has the target height at a real place, then at the
rounded place it is within `slope_limit × squeeze / (2 × clock_size)` of the target.

```lean
theorem moving_one_place_changes_the_answer_by_at_most_the_slope_times_the_squeeze_over_the_clock
    (model : ℝ → ℝ)
    (slope_limit squeeze clock_size place : ℝ)
    (the_model_has_a_slope_limit : ∀ a b, |model a - model b| ≤ slope_limit * |a - b|)
    (squeeze_pos : 0 < squeeze)
    (clock_size_pos : 0 < clock_size) :
    let change_of_the_answer :=
      |model (squeeze * (place + 1) / clock_size) - model (squeeze * place / clock_size)|
    change_of_the_answer ≤ slope_limit * squeeze / clock_size := by
```

**Idea of the proof.** Rounding moves a number by at most one half. The model reads
`squeeze × place / clock_size`, so half a place moves what it reads by
`squeeze / (2 × clock_size)`. A function with a slope limit changes by at most the slope
limit times the change of its input.

**What it says about the four claims.** With the theorem for real inputs
(`COVERS_WITHIN.squeezing_divides_the_reach`, in the page
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)), this is the claim "Squeezed" and
the claim "Warp" for a clock: a move of the input of at most `reach / squeeze` plus half a
place brings the model to within `slope_limit × squeeze / (2 × clock_size)` of any target
in its range. On real inputs the warp fits the target exactly. On a clock it fits it to
within the price of rounding, and that is all a clock allows. The second statement is the
claim "Robustness": the smallest change of a whole-number input is one place, and the
squeeze sets how much it can change the answer.

![Two panels. Left: a zoom of a squeezed wave on the real line with a horizontal target height, a mark where the curve has that height between two whole places, the nearest whole place, and a short vertical segment for the miss there. Right: the measured miss divided by its bound against the squeeze, a cloud of markers that reaches up to the line at 1 and never passes it, and the measured change over one place divided by its bound, also at most 1.](rounding-to-a-whole-place.png)

*Graph of Theorem 2, **measured** by the sections C6 and C8. Left: a clock of 17
places at the squeeze 3; the curve has the target height at the place 3.62, and at the
place 4 the model misses by 0.134, under the bound 0.176. Right: over 10 000 draws the
largest miss was 0.9998 of its bound, and half that bound was broken in 43.7% of the
draws, so the bound cannot be halved. The largest change over one place is exactly its
bound `2 × squeeze / clock_size` at every squeeze from 1 to 128.*

### Theorem 3 (the two prices of a squeeze are least where they are equal, and both vanish as the clock grows)

> The reach of the squeezed curve is `reach / squeeze`, and it falls with the squeeze. The
> price of rounding is `slope_limit × squeeze / (2 × clock_size)`, and it rises. Their sum
> is never below `√(2 × reach × slope_limit / clock_size)`. The two are equal at the
> squeeze `√(2 × clock_size × reach / slope_limit)`. That lowest sum goes to zero as the
> clock grows (**proved**).

```lean
theorem the_two_prices_of_a_squeeze_on_a_clock_are_least_where_they_are_equal
    (reach slope_limit clock_size squeeze : ℝ)
    (reach_pos : 0 < reach)
    (slope_limit_pos : 0 < slope_limit)
    (clock_size_pos : 0 < clock_size)
    (squeeze_pos : 0 < squeeze) :
    let price_of_the_reach := fun any_squeeze : ℝ => reach / any_squeeze
    let price_of_rounding := fun any_squeeze : ℝ => slope_limit * any_squeeze / (2 * clock_size)
    let best_squeeze := √(2 * clock_size * reach / slope_limit)
    √(2 * reach * slope_limit / clock_size) ≤ price_of_the_reach squeeze + price_of_rounding squeeze
      ∧ price_of_the_reach best_squeeze = price_of_rounding best_squeeze := by
```

*Read aloud:* for every squeeze the sum of the two prices is at least
`√(2 × reach × slope_limit / clock_size)`, and at `best_squeeze` the two prices are the
same number.

```lean
theorem at_the_best_squeeze_both_prices_vanish_as_the_clock_grows
    (reach slope_limit : ℝ) :
    Filter.Tendsto (fun clock_size : ℕ => √(2 * reach * slope_limit / clock_size))
      Filter.atTop (nhds 0) := by
```

**Idea of the proof.** The product of the two prices is
`reach × slope_limit / (2 × clock_size)`, whatever the squeeze. A sum of two positive
numbers with a fixed product is least when they are equal, and then it is twice the
square root of the product.

**What it says about the four claims.** This is the claim "Vanishes" in the only form a
clock allows. On real inputs the nearest distance goes to zero as the squeeze grows. A
clock of a fixed size has finitely many places, so nothing on it can go to zero, and a
squeeze above the size of the clock is a squeeze below it (`frequency_and_its_alias_agree_on_whole_numbers`,
in the page [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)). What is
proved here is for a clock that grows, with the squeeze at its best value: the bound on
the distance goes to zero as `1 / √clock_size`. The theorem bounds the distance from above.

**What was measured.** The prediction for the measured distance had three parts, and
two **failed**. It said that the mean nearest distance would be least within a factor 3
of the squeeze `√(n / 2)`, where the bound is least, and at least 3 times larger at the
largest squeeze. The squeezes with the smallest mean distance were 27, 25 and 4 239 for
clocks of 101, 1 009 and 10 007 places, against 7.1, 22.5 and 70.7; and at the largest
squeeze the distance was 2.81, 8.92 and 28.09 times the smallest, the first under 3. The
third part held: the smallest mean distance fell 10.04 times from the clock of 101 places
to the clock of 10 007, where the bound gives 9.95. Computed after the run, with no
prediction: the distance at the squeeze nearest to `√(n / 2)` is within 1.2%, 0.6% and
3.1% of the smallest, and the median over all larger squeezes is 0.0443, 0.0136 and
0.0046 against the smallest 0.0419, 0.0131 and 0.0042. So the curve falls until about
`√(n / 2)` and is level after it. The bound rises past that squeeze because it follows
one branch of the wave; the other places of the clock fill in. The mean vertical error
at the place nearest in `x` is about 0.33 at every squeeze, which is the claim "Flat"
again.

![Two panels with log axes. Left: the mean nearest distance against the squeeze for clocks of 101, 1 009 and 10 007 places. Each curve falls until about the square root of half the clock size, which is marked, and is level after it, with single squeezes that stand out above. The mean vertical error is a level row of faint dots at the top, the same at every squeeze. A green line shows the bound for the largest clock: it falls, turns at its lowest point and rises again, and the measured points stay under it. Right: the smallest mean distance against the clock size, three markers on a line of slope minus one half.](two-prices-of-a-squeeze.png)

*Graph of Theorem 3, **measured** by the sections C7 and P1. The model is one tent wave read
at `squeeze × place`, and the targets are 2 000 random points. The largest measured
distance was 0.917 of the bound `reach / s + 1 / (2 n) + slope × s / (2 n)` over the
squeezes 1 to 128 on the clock of 257 places (the middle term is the half place of the
rounding). Single squeezes stand out above the level part: they are close to a simple
fraction of the clock size, where the places line up on a few lines (**argued**).*

*One seed.*

### Why the distance is level past the squeeze `√(n / 2)`

**Proved**: a covering bound, by an area argument. The model on a clock of `n`
places is `n` points of the plane. The part of the plane within `r` of them has area at
most `n π r²`. So for a target drawn uniformly from the unit square, the chance of being
further than `r` from all of them is at least `1 − n π r²`. The mean nearest distance is at
least the integral of that from 0 to `1 / √(n π)`, which is `2 / (3 √(π n))`, about
`0.376 / √n`. No squeeze can go below it: that is the level.
[`CoveringBound.lean`](CoveringBound.lean) proves it for any `count` points and any bounded region of area one.

```lean
theorem the_mean_distance_to_the_nearest_of_the_points_is_at_least_two_over_three_root_pi_count
    {count : ℕ} [NeZero count]
    (points : Fin count → Plane)
    (region : Set Plane)
    (the_region_has_area_one : volume region = 1)
    (the_region_is_bounded : Bornology.IsBounded region) :
    let mean_distance := ∫ target in region, GET_DISTANCE_TO_THE_NEAREST_POINT points target
    let bound := 2 / (3 * √(Real.pi * count))
    bound ≤ mean_distance := by
```

*Read aloud:* take `count` points of the plane and a region of area one. The distance from a point of the region to
the nearest of the points, averaged over the region, is at least `2 / (3 × √(PI × count))`.

The three numbers above (0.0419, 0.0131 and 0.0042 at 101, 1 009 and 10 007 places) are
about 1.11 times this bound. They were read against it after the run, so that is a reading
and not a test. The test used two clock sizes not used before, with predictions written
first ([`PREDICTIONS-tent-clock-level.md`](PREDICTIONS-tent-clock-level.md),
[`level_and_whitening.ipynb`](level_and_whitening.ipynb)).

![Two panels with log axes, clocks of 499 and 4 001 places: the mean nearest distance against the squeeze. Each falls until about the square root of half the clock size, marked by a dotted line, and is then level just above a horizontal green line, the bound, with some squeezes standing well above.](nearest-distance-level.png)

*Graph, **measured**: 2 000 random targets, one seed. The smallest mean distance is 0.01879
at the squeeze 27 for 499 places and 0.00669 at the squeeze 40 for 4 001, which is 1.116 and
1.126 times `0.376 / √n`. All three predictions held: it is not below the bound, it is at
most 1.25 times it, and its squeeze is within a factor 2 of `√(n / 2)` (15.8 and 44.7). The
level part is nearly flat, so which squeeze is smallest there says little. The bound is for
the average over targets, and these are 2 000 of them.*

**Key takeaway.** `n` points can only be so near to everything: past `√(n / 2)` more
squeeze buys no distance.

## 6. The trained last layer is a parabola

### Theorem 4 (the loss of a readout weight is the loss of a linear denoiser, and training multiplies the gap by the same factor at every step)

> In a direction of strength `strength`, with the target weight `target`, the loss of the
> weight is `strength × (weight − target)² + decay × weight²`. Divide the weight by the
> target: this is `target²` times the loss of the linear denoiser of the page
> [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md),
> with the strength as its spread and the decay as its squared noise, and a step of
> gradient descent on the weight is a step of that denoiser. The loss is its lowest value
> plus `(strength + decay) × (weight − best_weight)²`. A step multiplies the gap to the best
> weight by `factor = 1 − learning_rate × sharpness`, with
> `sharpness = 2 × (strength + decay)`, and the weight converges exactly when
> `learning_rate × sharpness < 2` (**proved**).

```lean
theorem the_loss_of_a_readout_weight_is_the_loss_of_a_linear_denoiser
    (strength decay target learning_rate weight : ℝ)
    (the_decay_is_not_negative : 0 ≤ decay)
    (there_is_a_target : target ≠ 0) :
    let gain := weight / target
    let noise := √decay
    GET_READOUT_LOSS strength decay target weight
        = target ^ 2 * LinearDenoiser.GET_DENOISING_LOSS strength noise gain
      ∧ TAKE_READOUT_STEP strength decay target learning_rate weight
        = target * LinearDenoiser.TAKE_STEP strength noise learning_rate gain := by
```

*Read aloud:* with `gain = weight / target` and `noise = √decay`, the loss of the weight
is `target²` times the denoising loss, and one step on the weight is `target` times one
step on the gain.

```lean
theorem the_readout_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
    (strength decay target weight : ℝ)
    (there_is_something_to_fit : 0 < strength + decay) :
    let best_weight := GET_BEST_WEIGHT strength decay target
    let lowest_loss := strength * decay * target ^ 2 / (strength + decay)
    let curvature := strength + decay
    GET_READOUT_LOSS strength decay target weight
      = lowest_loss + curvature * (weight - best_weight) ^ 2 := by
```

```lean
theorem gradient_descent_on_a_readout_weight_multiplies_its_gap_by_the_same_factor_at_every_step
    (strength decay target learning_rate start_weight : ℝ)
    (there_is_something_to_fit : 0 < strength + decay)
    (steps : ℕ) :
    let best_weight := GET_BEST_WEIGHT strength decay target
    let sharpness := 2 * (strength + decay)
    let factor := 1 - learning_rate * sharpness
    let weight_after := (TAKE_READOUT_STEP strength decay target learning_rate)^[steps] start_weight
    weight_after - best_weight = factor ^ steps * (start_weight - best_weight) := by
```

```lean
theorem the_readout_converges_exactly_when_the_step_times_the_sharpness_is_under_two
    (strength decay learning_rate : ℝ)
    (there_is_something_to_fit : 0 < strength + decay)
    (learning_rate_pos : 0 < learning_rate) :
    let sharpness := 2 * (strength + decay)
    let factor := 1 - learning_rate * sharpness
    |factor| < 1 ↔ learning_rate * sharpness < 2 := by
```

**Idea of the proof.** Each statement is algebra on a parabola. The slope of a parabola
is its sharpness times the distance from its lowest point, so a step multiplies that
distance by `1 − learning_rate × sharpness`.

**What it says about training.** The first statement is why this row could be proved:
every theorem of the linear denoiser is a theorem about this model, with weight decay in
the place of the noise. On the page of the denoiser the noise was also the squeeze, and
that is why two of its cells carry a cross. Here the squeeze is a dial of its own. The
last statement is the rule of the chapter
[Edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md), with the sharpness written out.

![Two panels with a log vertical axis. Left: the gap of a strong, a middle and a weak direction against the step, measured markers on three straight lines, the strong one falling fastest. Right: the gap of the strongest direction against the step when the learning rate times the sharpness is 1.9, where it falls, and 2.1, where it grows.](readout-gap-against-steps.png)

*Graph of Theorem 4, **measured** by the sections C10 to C13 on the directions of the real
model. The training set is 128 places of
the clock, with the 64 waves of the frequencies 1 to 32. The loss measured on data is the
formula of the theorem to 7.2e-16, and the completed square holds to 2.8e-15 against a
lowest loss found by a solver. After 1, 10 and 100 steps the gap of every direction is
`factor ^ steps` times its start, to 1.9e-13 of the start; with the factor of the
neighbouring direction the same comparison is off by 1.12. At the product 1.9 the gap
was 8.6e-16 of its start after 400 steps, and at 2.1 it had grown 3.6e16 times.*

## 7. Strong directions first, and the squeeze

### Theorem 5 (the direction with more strength is learned first, and a squeeze that multiplies the strength of the target shrinks its gap faster)

> With one learning rate, the direction with more strength has the smaller factor. A
> squeeze that multiplies the strength of the direction of the target by `squeeze²`
> makes its factor smaller (**proved**).

```lean
theorem the_direction_with_more_strength_is_learned_first
    (weak_strength strong_strength decay learning_rate : ℝ)
    (the_strong_direction_is_stronger : weak_strength < strong_strength)
    (learning_rate_pos : 0 < learning_rate) :
    let factor_of_the_strong := 1 - learning_rate * (2 * (strong_strength + decay))
    let factor_of_the_weak := 1 - learning_rate * (2 * (weak_strength + decay))
    factor_of_the_strong < factor_of_the_weak := by
```

```lean
theorem a_squeeze_that_multiplies_the_strength_of_the_target_shrinks_its_gap_faster
    (strength decay learning_rate squeeze : ℝ)
    (strength_pos : 0 < strength)
    (the_squeeze_is_above_one : 1 < squeeze)
    (learning_rate_pos : 0 < learning_rate) :
    let strength_after_the_squeeze := squeeze ^ 2 * strength
    let factor_after_the_squeeze := 1 - learning_rate * (2 * (strength_after_the_squeeze + decay))
    let factor_before := 1 - learning_rate * (2 * (strength + decay))
    factor_after_the_squeeze < factor_before := by
```

**Idea of the proof.** The factor is `1 − learning_rate × 2 × (strength + decay)`, and it
falls as the strength grows.

**Where the squeeze multiplies the strength.** The wave of index `f` has the amplitude
`1 / f`, so on the whole clock its strength is `1 / f²`. At the squeeze `s` the wave of
index `f` is the wave of frequency `s × f` (**measured**, section C3, to 8.9e-16; that the
whitening commutes with the squeeze is **proved**, below). A target at the frequency 24 is the wave of index 24 without a
squeeze and the wave of index 3 at the squeeze 8. Its strength is `1 / 576` in the first
model and `1 / 9` in the second, 64 times more. This is the theorem
`with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square`
of the page [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md). On that page the
claim also carries a cross, because a squeeze never reaches a frequency it does not
divide. On a clock that cannot happen: by Theorem 1 every frequency is the squeeze times
exactly one frequency.

![Two panels with log axes. The training loss divided by its start against the step, for the squeeze 1 and the squeeze 8, with the line at one percent. Left: trained on the whole clock, the curve of the squeeze 8 crosses the line about 66 times sooner, and both crossings sit on their predicted vertical lines. Right: trained on 128 places of the clock.](squeezed-model-learns-the-target-sooner.png)

*Graph of Theorem 5, **measured** by the sections C14 and P4. Left, trained on the whole
clock with the learning rate 0.4: the loss is under 1% of its start after 1 657 steps at
the squeeze 1 and after 25 at the squeeze 8, as the formula says (1 656.7 and 24.7), a
ratio of 66. With every amplitude equal to 1 both take 2 steps. Right, trained on 128
places, where the directions are no longer the waves and no theorem gives the count: 1 076
steps against 12, a ratio of 89.7. The prediction, a ratio between 16 and 256, held. One
draw of the places.*

### A squeeze commutes with the whitening

> Let a squeeze only reorder the places of the clock. Then whitening the squeezed features
> gives the whitened features, squeezed, for any rule that computes the whitening matrix
> from the Gram matrix (**proved**). The symmetric whitening is one such rule.

```lean
theorem a_squeeze_commutes_with_the_whitening
    (features : Matrix Place Wave ℝ)
    (squeeze : Equiv.Perm Place)
    (get_whitening_matrix : Matrix Wave Wave ℝ → Matrix Wave Wave ℝ) :
    let whiten : Matrix Place Wave ℝ → Matrix Place Wave ℝ :=
      fun some_features =>
        some_features * get_whitening_matrix (some_features.transpose * some_features)
    let squeezed_features := features.submatrix squeeze id
    whiten squeezed_features = (whiten features).submatrix squeeze id := by
```

*Read aloud:* reorder the rows of the table of features and then whiten, or whiten and then
reorder the rows: the two tables are equal.

**Why it is true.** The Gram matrix adds over all places, so reordering them does not change
it (`reordering_the_places_does_not_change_the_gram_matrix`). The whitening matrix is then
the same, and on a clock a factor with an inverse does reorder the places
(`a_squeeze_by_a_factor_with_an_inverse_reorders_the_clock`).

![The largest gap between whitening the squeezed features and squeezing the whitened features, against the squeeze, on a log axis. On a clock of 257 places all 256 squeezes are near 1e-15. On a clock of 255 places, four squeezes that share a factor with 255 are near 0.07.](squeeze-through-the-whitening.png)

*Graph, **measured** by [`level_and_whitening.ipynb`](level_and_whitening.ipynb): the gap is
at most 9.9e-16 over all 256 squeezes. Control: on 255 places the squeezes 3, 5, 15 and 17
reorder nothing and the gap is 0.055 to 0.086.*

**What this does not give.** That the squeezed whitened wave of index `f` is, up to a sign,
the whitened wave of frequency `s × f` needs one more step: the squeeze also relabels the
columns, and the symmetric whitening follows a relabelling of the columns (Gram-Schmidt
does not). That step is not in Lean; it stays **measured** (section C3, 8.9e-16).

**Key takeaway.** The norm does not care in which order the places come.

## 8. Weight decay, and the floor under the noise

### Theorem 6 (weight decay shrinks a weak direction more, and a floor caps the noise a direction lets in)

> With weight decay the best weight is the target times `strength / (strength + decay)`.
> That share is below one and smaller for a weaker direction. Noise in the labels along a
> direction enters its weight multiplied by `√strength / (strength + floor)`. That is at
> most `1 / (2 × √floor)`, however weak the direction. With no floor it is `1 / √strength`,
> which has no limit (**proved**).

```lean
theorem a_floor_caps_the_noise_a_direction_lets_into_its_weight
    (strength floor : ℝ)
    (strength_pos : 0 < strength)
    (floor_pos : 0 < floor) :
    let amplification_with_the_floor := √strength / (strength + floor)
    let amplification_without_a_floor := 1 / √strength
    amplification_with_the_floor ≤ 1 / (2 * √floor)
      ∧ amplification_with_the_floor ≤ amplification_without_a_floor := by
```

*Read aloud:* for any positive strength and floor, the amplification with the floor is at
most `1 / (2 × √floor)`, and at most the amplification without a floor.

```lean
theorem weight_decay_shrinks_a_weak_direction_more_than_a_strong_one
    (weak_strength strong_strength decay target : ℝ)
    (weak_strength_pos : 0 < weak_strength)
    (the_strong_direction_is_stronger : weak_strength < strong_strength)
    (decay_pos : 0 < decay) :
    let kept_share := fun strength : ℝ => strength / (strength + decay)
    GET_BEST_WEIGHT strong_strength decay target = kept_share strong_strength * target
      ∧ kept_share weak_strength < kept_share strong_strength
      ∧ kept_share strong_strength < 1 := by
```

**Idea of the proof.** For the cap: `2 × √strength × √floor` is at most
`strength + floor`, because the difference is the square of `√strength − √floor`. Divide.
The cap is reached where the strength equals the floor.

**What it says about training.** Weight decay does two things to a direction, and both
are in this theorem. It keeps less of the target, and most of all in the weak directions.
And it caps what the noise can do, most of all in the weak directions, where the noise
does its damage. The first is a cost and the second is the reason to pay it.

![Two panels with a log horizontal axis. Left: the share of the target that is kept against the strength for the decays 0.01 and 1, measured markers on two rising curves that level off at 1. Right: the standard deviation of the fitted weight against the strength for no floor, where it rises without limit as the strength falls, and for the floors 0.001 and 0.1, where each curve turns over under its horizontal cap.](weight-decay-and-the-floor.png)

*Graph of Theorem 6, **measured** by the sections C15 and C17. Left: the fitted weight
of each direction is the target times `strength / (strength + decay)`, to 1.0e-11.
Right: the standard deviation of the fitted weight over 20 000 draws of pure noise in the
labels is `√strength / (strength + floor)` to within 1.3%, and the largest is 0.977 of
its cap. With no floor the largest was 119, against the cap 15.8 of the floor 0.001.*

## 9. Pruning, forgetting, flatness and scale

### Theorem 7 (four habits of training, each in one line)

> **Pruning.** Setting the weight of a direction to zero costs
> `strength² × target² / (strength + decay)`, at most `strength × target²`.
> **Forgetting.** Moving a weight away from its best value by `move` costs
> `(strength + decay) × move²`.
> **Flat minima.** With less weight decay the fit is flatter and farther from a start at
> zero.
> **Same kernel.** A weight written as `scale × inner_weight`, trained with the learning
> rate divided by `scale²`, takes the same steps, and the learning rate times the
> sharpness is unchanged (**proved**, all four).

```lean
theorem a_rescaled_readout_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps
    (strength decay target learning_rate scale inner_weight : ℝ)
    (the_scale_is_not_zero : scale ≠ 0) :
    let weight := scale * inner_weight
    let slope_in_the_weight := 2 * strength * (weight - target) + 2 * decay * weight
    let slope_in_the_inner_weight := scale * slope_in_the_weight       -- the chain rule
    let inner_weight_after := inner_weight - learning_rate / scale ^ 2 * slope_in_the_inner_weight
    let sharpness_in_the_weight := 2 * (strength + decay)
    let sharpness_in_the_inner_weight := scale ^ 2 * sharpness_in_the_weight
    scale * inner_weight_after = TAKE_READOUT_STEP strength decay target learning_rate weight
      ∧ learning_rate / scale ^ 2 * sharpness_in_the_inner_weight
        = learning_rate * sharpness_in_the_weight := by
```

*Read aloud:* write the weight as a scale times an inner weight, and train the inner
weight by the chain rule with the learning rate divided by the scale squared. The weight
moves as it did before, and the product of the learning rate and the sharpness is the
same.

```lean
theorem pruning_a_readout_direction_costs_at_most_its_strength_times_its_target_squared
    (strength decay target : ℝ)
    (the_strength_is_not_negative : 0 ≤ strength)
    (the_decay_is_not_negative : 0 ≤ decay)
    (there_is_something_to_fit : 0 < strength + decay) :
    let loss_when_pruned := GET_READOUT_LOSS strength decay target 0
    let lowest_loss := GET_READOUT_LOSS strength decay target (GET_BEST_WEIGHT strength decay target)
    let cost := loss_when_pruned - lowest_loss
    cost = strength ^ 2 * target ^ 2 / (strength + decay) ∧ cost ≤ strength * target ^ 2 := by
```

```lean
theorem moving_a_readout_weight_costs_the_curvature_times_the_squared_move
    (strength decay target move : ℝ)
    (there_is_something_to_fit : 0 < strength + decay) :
    let best_weight := GET_BEST_WEIGHT strength decay target
    let what_is_forgotten :=
      GET_READOUT_LOSS strength decay target (best_weight + move)
        - GET_READOUT_LOSS strength decay target best_weight
    what_is_forgotten = (strength + decay) * move ^ 2 := by
```

```lean
theorem less_weight_decay_is_flatter_and_farther
    (strength less_decay more_decay target : ℝ)
    (strength_pos : 0 < strength)
    (less_decay_is_not_negative : 0 ≤ less_decay)
    (there_is_more_decay : less_decay < more_decay)
    (there_is_a_target : target ≠ 0) :
    let sharpness := fun decay : ℝ => 2 * (strength + decay)
    sharpness less_decay < sharpness more_decay
      ∧ |GET_BEST_WEIGHT strength more_decay target| < |GET_BEST_WEIGHT strength less_decay target| := by
```

**Idea of the proof.** All four are read off the completed square of Theorem 4.

**What it says about training.** A direction that the training places hardly feel costs
almost nothing to prune. What later training makes a model forget is the curvature of the
old loss times the square of how far the weights were moved. Sharpness alone says nothing
about a model: a change of scale multiplies it by `scale²` and leaves every prediction as
it was. Only `learning_rate × sharpness` is the same before and after.

![Four small panels. The cost of pruning a direction against its strength, measured markers on a rising curve under a green cap. The loss against the move of one weight, measured markers on a parabola. The sharpness and the length of the fitted weights against the weight decay, one rising and one falling. The training loss against the step for the model and the rescaled model, which lie on each other, and a control that leaves the learning rate unchanged and goes its own way.](pruning-forgetting-and-flatness.png)

*Graph of Theorem 7, **measured** by the sections C16 and C18 to C20. Top left: the cost of pruning each
direction. One of the 64 directions missed the tolerance of the check, a relative gap of
7.2e-8 where 1e-8 was asked, so this check **failed as it was written**: the cost of that
direction is 6.5e-10 on a loss of 0.175, and the absolute error is 4.7e-17, the rounding
of the subtraction (computed after the run). Written again with the tolerance on the absolute gap,
`1e-12 × fitted loss`, and predicted before the run, the check **passed** on a new draw: 9.5e-15, against 0.17 for
the control formula without the decay ([`failed_checks_again.ipynb`](failed_checks_again.ipynb), seed 1).
Every cost is under its cap. Top right: the
cost of moving one weight, to 5.9e-13. Bottom left: the sharpness is
`2 × (largest strength + decay)` to 8.5e-12, and the fitted weights are longer at every
smaller decay. Bottom right: features times 5, the learning rate divided by 25 and the
decay times 25 give the same predictions to 2.4e-16. In the first run this check
**failed** (a gap of 0.109) because the first predictions file left the decay unchanged,
which is not what the theorem says; with the decay left unchanged the gap is 0.143.*

## 10. The noise in the weights peaks at the threshold

The chapter [Double descent](../../connection-to-double-descent/double-descent/README.md) proves that the weakest
strength dips at the threshold, and measures that the test error peaks there. Here the
thing that peaks is followed through the threshold itself: the noise that the labels put
into the weights.

### Theorem 8 (the noise in the weights rises with every feature up to the threshold and falls with every feature after it)

> **Before the threshold.** Take the other features out of one feature. The weight of that
> feature in a least squares fit is the inner product of the labels with
> `what_is_left / ‖what_is_left‖²`. So noise in the labels enters the weight amplified by
> `1 / ‖what_is_left‖²`. One more feature can only shorten what is left of every feature,
> so the noise in every weight can only grow.
> **After the threshold.** One more feature never lengthens the shortest weights that fit
> the labels, whatever the labels are. For labels that are noise, the weights that fit the
> noise can only shrink (**proved**, all three).

```lean
theorem the_noise_in_the_weight_of_a_feature_is_set_by_what_is_left_of_it
    {feature_count : ℕ}
    (features : Fin feature_count → Outputs)
    (weights : Fin feature_count → ℝ)
    (labels : Outputs)
    (chosen : Fin feature_count)
    (taken_out : Fin feature_count → ℝ)
    (what_is_left : Outputs)
    (the_fit_is_least_squares :
      ∀ feature, inner ℝ (features feature) (labels - ∑ i, weights i • features i) = 0)
    (the_others_are_taken_out :
      what_is_left = features chosen - ∑ i, taken_out i • features i)
    (nothing_of_the_chosen_is_taken_out : taken_out chosen = 0)
    (what_is_left_is_orthogonal_to_the_others :
      ∀ other, other ≠ chosen → inner ℝ what_is_left (features other) = 0)
    (something_is_left : what_is_left ≠ 0) :
    let influence := (1 / ‖what_is_left‖ ^ 2) • what_is_left
    let amplification := ‖influence‖ ^ 2
    weights chosen = inner ℝ influence labels ∧ amplification = 1 / ‖what_is_left‖ ^ 2 := by
```

*Read aloud:* `weights` are any weights whose error is orthogonal to every feature, which
is what least squares gives. `what_is_left` is the chosen feature with a combination of
the others taken out, orthogonal to the others. Then the weight of the chosen feature is
the inner product of `influence` with the labels, and the squared length of `influence`
is `1 / ‖what_is_left‖²`.

```lean
theorem one_more_feature_can_only_shorten_what_is_left_of_a_feature
    {Feature : Type*}
    (others_and_the_new_one : Finset Feature)
    (features : Feature → Outputs)
    (difference_weights : Feature → ℝ)
    (what_is_left what_is_left_with_one_more : Outputs)
    (the_difference_is_made_of_the_other_features :
      what_is_left - what_is_left_with_one_more
        = ∑ i ∈ others_and_the_new_one, difference_weights i • features i)
    (with_one_more_it_is_orthogonal_to_them :
      ∀ i ∈ others_and_the_new_one, inner ℝ what_is_left_with_one_more (features i) = 0)
    (something_is_left : what_is_left_with_one_more ≠ 0) :
    ‖what_is_left_with_one_more‖ ≤ ‖what_is_left‖
      ∧ 1 / ‖what_is_left‖ ^ 2 ≤ 1 / ‖what_is_left_with_one_more‖ ^ 2 := by
```

```lean
theorem past_the_threshold_one_more_feature_never_lengthens_the_shortest_weights
    {feature_count : ℕ}
    (features : Fin (feature_count + 1) → Outputs)
    (labels : Outputs)
    (weights : Fin feature_count → ℝ)
    (shortest_with_one_more : Fin (feature_count + 1) → ℝ)
    (the_old_weights_fit : ∑ i, weights i • features i.castSucc = labels)
    (it_is_the_shortest_that_fits :
      ∀ other : Fin (feature_count + 1) → ℝ, ∑ i, other i • features i = labels →
        ∑ i, shortest_with_one_more i ^ 2 ≤ ∑ i, other i ^ 2) :
    ∑ i, shortest_with_one_more i ^ 2 ≤ ∑ i, weights i ^ 2 := by
```

**Idea of the proof.** *Before.* The inner product of `what_is_left` with the fit is the
weight of the chosen feature times `‖what_is_left‖²`, because `what_is_left` is orthogonal
to every other feature. It is also the inner product with the labels, because the error
of the fit is orthogonal to every feature. With one more feature taken out, what is left
is orthogonal to what was removed, and by Pythagoras it is no longer than before.
*After.* The old weights, with a zero for the new feature, still fit. The shortest
weights that fit are no longer than those.

**What it says about double descent.** With noise of variance `σ²` in every label, the
noise in a weight is `σ²` times its amplification
(`expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`, in the
chapter [Double descent](../../connection-to-double-descent/double-descent/README.md)). Before the threshold every
term of the sum over the weights can only grow, and each feature adds a term. After it
the sum can only shrink. At the threshold the two descriptions are the same fit. So the
noise in the weights is largest at the threshold. This holds for any features, with any
amplitudes, in any order. The standard account of the peak is the same in words
([@belkin2019reconciling], [@belkin2020twomodels], **recollected**).

![Two panels with a log vertical axis. Left: the noise in the weights against the number of features, for 40 training places. It rises steeply up to the vertical line at 40 features and falls after it; a band shows the middle half of 200 draws of the places. Right: for one draw, the amplification of the noise in the weights of three features against the number of features, three curves that only rise.](noise-in-the-weights-peaks-at-the-threshold.png)

*Graph of Theorem 8, **measured** by the section C21, parts (a) to (c). Left: 40
training places, the first `p` of the 256 waves, every amplitude 1. In 156 000 comparisons
what is left of a feature never grew with one more feature, and in 43 200 comparisons the
shortest weights that fit pure noise never grew past the threshold. Over 20 000 draws of
noise the variance of a weight was `1 / ‖what_is_left‖²` to within 1.3%. The identity for
the weight itself **failed as it was written** in one comparison of 164 000: a relative
gap of 1.95e-7 where 1e-8 was asked, on a weight of −4.6e-5 among weights of length 70
(computed after the run). Written again with the gap over the length of the weights, and predicted before the run,
the identity **passed** on 200 new draws: at most 2.8e-9 where 1e-8 was asked, against 1.0 for the control that does
not take the other features out ([`failed_checks_again.ipynb`](failed_checks_again.ipynb), seed 1). Right: one draw. In the first run, with waves in one phase,
these checks failed outright, and Section 12 says why.*

### Theorem 9 (on waves that are orthonormal over the clock, the error is the squared length of the weights, read through the amplitudes)

> Let the waves be orthonormal over the clock. The error of the model over the whole
> clock is the sum of the squares of `amplitude × weight_error`. With no amplitude above
> one it is at most the squared length of the weight errors, and with every amplitude
> equal to one it is that squared length (**proved**).

```lean
theorem on_waves_orthonormal_over_the_clock_the_error_is_the_squared_length_of_the_weights_through_the_amplitudes
    {feature_count : ℕ}
    (waves : Fin feature_count → Outputs)
    (the_waves_are_orthonormal : Orthonormal ℝ waves)
    (amplitudes weight_errors : Fin feature_count → ℝ)
    (no_amplitude_is_above_one : ∀ i, |amplitudes i| ≤ 1) :
    let error_over_the_clock := ‖∑ i, (amplitudes i * weight_errors i) • waves i‖ ^ 2
    error_over_the_clock = ∑ i, (amplitudes i * weight_errors i) ^ 2
      ∧ error_over_the_clock ≤ ∑ i, weight_errors i ^ 2 := by
```

**Idea of the proof.** This is Parseval's identity: the squared length of a sum of
orthonormal waves is the sum of the squares of its coefficients.

**What it says about double descent.** This is what the norm is for. It ties the noise in
the weights of Theorem 8 to the test error over the whole clock. With every amplitude
equal to one, the part of the test error that comes from the noise is the noise in the
weights, so it rises with every feature up to the threshold and falls with every feature
after it: both descents, and the peak between them, are **proved**. With the amplitudes
`1 / f` of this model the noise part of the test error is at most the noise in the
weights. Before the threshold it still rises with every feature, because a least squares
fit does not depend on the scale of its features. After the threshold its fall is
**measured**, not proved. The part of the test error that comes from the clean labels is
**measured** in both cases.

**Two statements about the two parts**, past the threshold
([`NoiseAndCleanParts.lean`](NoiseAndCleanParts.lean)). With every amplitude equal to one, the
clean part of the error never falls with one more feature (**proved**): the shortest fit is the
true weights with a part at right angles taken away, and it only gets shorter.

```lean
theorem past_the_threshold_one_more_feature_never_lowers_the_clean_part_of_the_error
    {Outputs : Type*} [AddCommGroup Outputs] [Module ℝ Outputs]
    {count : ℕ}
    (features : Fin (count + 1) → Outputs)
    (labels : Outputs)
    (target : Fin count → ℝ)
    (the_labels_are_clean : ∑ i, target i • features i.castSucc = labels)
    (old : Fin count → ℝ)
    (old_fits : ∑ i, old i • features i.castSucc = labels)
    (old_is_the_shortest :
      ∀ any : Fin count → ℝ, ∑ i, any i • features i.castSucc = labels →
        ∑ i, old i ^ 2 ≤ ∑ i, any i ^ 2)
    (new : Fin (count + 1) → ℝ)
    (new_fits : ∑ i, new i • features i = labels)
    (new_is_the_shortest :
      ∀ any : Fin (count + 1) → ℝ, ∑ i, any i • features i = labels →
        ∑ i, new i ^ 2 ≤ ∑ i, any i ^ 2) :
    let target_with_a_zero : Fin (count + 1) → ℝ := Fin.snoc target 0
    let clean_error_before := ∑ i, (target i - old i) ^ 2
    let clean_error_after := ∑ i, (target_with_a_zero i - new i) ^ 2
    clean_error_before ≤ clean_error_after := by
```

With the amplitudes `1, 1, 1/2, 1/2` the noise part **can rise** with one more feature, so its
fall is **proved false** as a general statement about orthonormal waves with falling
amplitudes. The example has four orthonormal waves on seven places and two training places;
the noise part is 32 with three waves and 35.2 with four (**proved**). Its waves are not tent
waves.

```lean
theorem past_the_threshold_with_falling_amplitudes_the_noise_part_of_the_error_can_rise :
    let waves : Fin 4 → Fin 7 → ℝ :=
      ![![0, -1/4, -2/4, -3/4, -1/4, -1/4, 0],
        ![0, -1/4, -2/4, 1/4, 3/4, -1/4, 0],
        ![-1/4, 1/4, 2/4, -2/4, 2/4, -1/4, -1/4],
        ![-1/4, 3/4, -2/4, 0, 0, 1/4, -1/4]]
    let amplitude : Fin 4 → ℝ := ![1, 1, 1/2, 1/2]
    let three : Fin 2 → Fin 4 → ℝ := ![![-2, -2, -8, 0], ![-2, -2, 0, 0]]
    let four : Fin 2 → Fin 4 → ℝ := ![![-16/5, -16/5, -28/5, -12/5], ![-8/5, -8/5, -4/5, 4/5]]
    let training_place : Fin 2 → Fin 7 := ![0, 1]
    let answer := fun (weights : Fin 4 → ℝ) (place : Fin 7) =>
      ∑ k, weights k * (amplitude k * waves k place)
    let fits_the_noise := fun (weights : Fin 4 → ℝ) (noisy : Fin 2) =>
      ∀ i, answer weights (training_place i) = if i = noisy then 1 else 0
    let noise_part := fun (weights : Fin 2 → Fin 4 → ℝ) =>
      ∑ noisy, ∑ place, answer (weights noisy) place ^ 2
    (∀ j k, ∑ place, waves j place * waves k place = if j = k then 1 else 0)
      ∧ (∀ noisy, fits_the_noise (three noisy) noisy
          ∧ ∀ other, other 3 = 0 → fits_the_noise other noisy →
              ∑ k, three noisy k ^ 2 ≤ ∑ k, other k ^ 2)
      ∧ (∀ noisy, fits_the_noise (four noisy) noisy
          ∧ ∀ other, fits_the_noise other noisy →
              ∑ k, four noisy k ^ 2 ≤ ∑ k, other k ^ 2)
      ∧ noise_part three = 32 ∧ noise_part four = 176 / 5 := by
```

So the fall measured on the tent waves below depends on these waves and these draws.

![The median test error against the number of features on a log vertical axis, for 40 training places, in two settings: all amplitudes equal to one, and amplitudes of one over the index. Both curves peak at the vertical line at 40 features and fall after it. Thinner lines show the part of the error that comes from the noise, which carries the peak, and the part that comes from the clean labels.](test-error-against-features.png)

*Graph of Theorem 9, **measured** by the sections C21 (d) and P2. The clean target is
made of the first five waves and the noise in the labels has the standard deviation 0.5;
medians of 200 draws of 40 training places. The error over the clock is
`Σ (amplitude × weight)²` to 1.8e-15. All four parts of the prediction held: the median
test error is largest at 40 features in both settings (1 043); at 256 features it is
0.0018 of the peak with amplitudes 1 and 0.00018 with amplitudes `1 / f`; with amplitudes
`1 / f` the noise part never rose by more than 0.34% in a step past the threshold; and
before the threshold the lowest median is at 5 features (0.030). Computed after the run:
at 256 features the error is still about 60 times (amplitudes 1) and 6 times (amplitudes
`1 / f`) the error at 5 features. With amplitudes 1 that is the clean part, 1.86 of the
1.90: the shortest fit in a full orthonormal basis is zero away from the training
places, so it forgets the target. The second descent is real here and it does not beat
the small model.*

## 11. Spare features are weight decay

### Theorem 10 (with one weak spare feature for each training place, the shortest fit through every label is ridge regression)

> Give every training place a feature of its own, of height `√floor` there and zero at
> every other place. Then any weights of the waves fit every label, once the spare weights
> take up what is left. The squared length of all the weights is the ridge loss of the
> weights of the waves, with the floor as the weight decay, divided by the floor. So the
> shortest weights that fit every label are those of ridge regression on the waves
> (**proved**).

```lean
theorem weights_that_fit_with_a_weak_spare_feature_for_each_training_point_are_as_long_as_the_ridge_loss_over_the_floor
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (predict : Weights → Outputs)
    (labels : Outputs)
    (floor : ℝ)
    (floor_pos : 0 < floor)
    (wave_weights : Weights) :
    let ridge_loss := ‖labels - predict wave_weights‖ ^ 2 + floor * ‖wave_weights‖ ^ 2
    (∃ spare_weights : Outputs, predict wave_weights + √floor • spare_weights = labels)
      ∧ ∀ spare_weights : Outputs, predict wave_weights + √floor • spare_weights = labels →
          ‖wave_weights‖ ^ 2 + ‖spare_weights‖ ^ 2 = ridge_loss / floor := by
```

*Read aloud:* `predict wave_weights` is what the waves give at the training places. Some
spare weights complete it to the labels. And for any spare weights that do, the squared
length of all the weights is `(‖labels − predict wave_weights‖² + floor × ‖wave_weights‖²) / floor`.

**Idea of the proof.** The spare weights have no choice: they are
`(labels − prediction) / √floor`. Their squared length is the squared error of the waves
divided by the floor. Add the squared length of the weights of the waves.

**What it says about benign overfitting.** The fit goes through every noisy label, so the
training error is zero. At a place that is not a training place the spare features are
zero, so the answer there is the answer of ridge regression on the waves. Gradient
descent from weights of zero, when it converges to a fit, ends at the shortest weights
that fit (**proved**, the theorem below). By Theorem 6 the noise that this fit lets into
a direction is at most `1 / (2 × √floor)` times the noise. So the model fits the noise in
its labels exactly and the harm is capped. That weight decay and spare parameters are one
thing is in the chapter
[Double descent as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
(`weight_decay_is_spare_parameters`); here the two fits are equal, weight for weight. It
is ridge regression ([@hoerl1970ridge], **recollected**), and the standard account of
benign overfitting has the same two parts, a few strong directions and many weak ones
([@bartlett2020benign], **recollected**).

![Two panels. Left: the weights of the waves in the shortest fit with spare features against the weights of ridge regression, markers on the diagonal, and the weights of ridge regression at twice the floor off the diagonal. Right: the median test error against the floor on log axes, a curve with a lowest point inside the range; the training error is zero at every floor.](spare-features-are-weight-decay.png)

*Graph of Theorem 10, **measured** by the sections C21 (e) and P3. Left: 40 waves
(the frequencies 1 to 20) and 40 spare features; the wave part of the shortest fit is the
ridge fit to 1.7e-14, and the squared length is the ridge loss over the floor to 3.3e-15.
The training error is 7.5e-29 of the energy of the labels. Ridge regression at twice the
floor differs by 18% to 99%. Right: medians of 200 draws, the test error on the 217 places
that are not training places. All three parts of the prediction held: the training error
is zero at every floor, the best floor is 0.01, inside the range, and there the median
error is 0.074 against 10.8 at the floor 1e-6.*

### Gradient descent from zero ends at the shortest weights that fit

> Train a model that is linear in its weights by gradient descent on half the squared
> error, starting from weights of zero. If the weights converge, and the limit fits the
> labels, no other weights that fit are shorter (**proved**). The standard name of the
> limit is the minimum-norm interpolant, or the pseudoinverse solution, and this
> preference for it is the implicit bias of gradient descent for least squares.

```lean
theorem gradient_descent_from_zero_ends_at_the_shortest_weights_that_fit
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : ℕ → Weights)
    (starts_at_zero : weights 0 = 0)
    (takes_gradient_steps :
      ∀ step, weights (step + 1)
        = weights step
          - learning_rate • adjoint predict (predict (weights step) - labels))
    {final_weights : Weights}
    (converges : Tendsto weights atTop (𝓝 final_weights))
    (final_weights_fit : predict final_weights = labels)
    {other_weights : Weights}
    (other_weights_fit : predict other_weights = labels) :
    ‖final_weights‖ ≤ ‖other_weights‖ := by
```

*Read aloud:* `predict` takes weights to the outputs on the training places, and
`adjoint predict` takes an error back to the weights. Start at zero and take the step of
half the squared error any number of times. If the weights tend to `final_weights` and
those fit the labels, they are no longer than any other weights that fit.

```lean
theorem gradient_descent_from_zero_never_moves_along_a_direction_the_features_cannot_see
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : ℕ → Weights)
    (starts_at_zero : weights 0 = 0)
    (takes_gradient_steps :
      ∀ step, weights (step + 1)
        = weights step
          - learning_rate • adjoint predict (predict (weights step) - labels))
    (step : ℕ)
    {direction : Weights}
    (features_cannot_see_it : predict direction = 0) :
    inner ℝ (weights step) direction = 0 := by
```

*Read aloud:* take a `direction` that changes no output (the kernel, or null space, of
`predict`). After any number of steps, from zero, the weights are at right angles to it.

```lean
theorem weights_with_no_part_the_features_cannot_see_are_the_shortest_with_their_outputs
    (predict : Weights →L[ℝ] Outputs)
    {weights other_weights : Weights}
    (no_unseen_part :
      ∀ direction, predict direction = 0 → inner ℝ weights direction = 0)
    (same_outputs : predict other_weights = predict weights) :
    ‖weights‖ ≤ ‖other_weights‖ := by
```

*Read aloud:* if weights are at right angles to every such direction (they lie in the row
space), any other weights with the same outputs are at least as long.

**Why it is true.** A step is the learning rate times the features weighted by their
errors. Its inner product with a direction that no feature sees is zero. Zero is at right
angles to everything, so the weights stay at right angles to every such direction, and so
does their limit. Two sets of weights with the same outputs differ by such a direction, so
by Pythagoras the other one is longer by the length of the difference.

**Read the hypotheses.** The theorem does not say that gradient descent converges, or that
the labels can be fitted: both are assumed. The learning rate is any number. The loss has
no weight decay, and every step uses all the training places.

![Two panels. Left: the length of the weights against the step of gradient descent from zero, a curve that rises from 5.3 and levels off at a dashed line, the length 8.74 of the pseudoinverse solution. Right: the length of the part of the weights that no feature sees, on a log axis: from a random start a flat line near 7.8, from zero a flat line near 1e-14.](shortest-fit-from-zero.png)

*Graph of the three theorems, **measured** by [`shortest_fit.ipynb`](shortest_fit.ipynb),
the only notebook run for it. The page's first 128 waves with every amplitude 1, 40
training places, 172 steps at the rate one over the largest strength. From zero the length
of the weights never falls, ends within 3.1e-15 (relative) of the pseudoinverse solution,
8.74, and the part no feature sees is at most 1.5e-15 of it. Control: from a random start
of the same length that part is 7.78 at the start and at every step after, the fit is as
good, and the weights end at length 11.70: `11.70² = 8.74² + 7.78²` (Pythagoras). 1 000
other weights that fit are all at least 1.28 times as long. All three predicted checks
passed. One draw, one seed.*

**Key takeaway.** From zero, gradient descent never picks up weight that the training
data cannot see (**proved**); from anywhere else it keeps what it started with there
(**argued**: the same steps, shifted; **measured** above).

**What to do about it.** To get the shortest fit from a linear probe, start its weights at
zero. A random start of the readout stays forever in the directions the training points
do not reach (**measured**), and there it can change the answer on new inputs
(**argued**). That a start at zero gives the shortest fit is **proved** for plain
gradient descent on the squared error; nothing here covers Adam or cross-entropy.

## 12. The tent stack: depth, and why the skip

### Theorem 11 (a tent layer merges two inputs; a skip, or a second phase, keeps them apart)

> On the unit interval the tent of `input` and the tent of `1 − input` are the same
> number. So no readout of the layer alone gives the input back. The pair of the input
> and its tent tells any two inputs apart. So does the pair of the tent wave and the
> same wave shifted by a quarter turn, for places read around a circle (**proved**).

```lean
theorem a_wave_in_two_phases_tells_every_place_of_the_circle_apart
    (first_place second_place : ℝ)
    (first_on_the_circle : first_place ∈ Set.Ico (0 : ℝ) 1)
    (second_on_the_circle : second_place ∈ Set.Ico (0 : ℝ) 1)
    (same_height_of_the_wave : APPLY_TENT first_place = APPLY_TENT second_place)
    (same_height_of_the_shifted_wave :
      APPLY_TENT (Int.fract (first_place + 1 / 4)) = APPLY_TENT (Int.fract (second_place + 1 / 4))) :
    first_place = second_place := by
```

*Read aloud:* two places of the circle `[0, 1)` at which the tent wave has the same
height, and the tent wave shifted by a quarter turn also has the same height, are the
same place.

```lean
theorem a_tent_layer_merges_two_inputs_and_a_skip_keeps_them_apart :
    (∀ input ∈ Set.Icc (0 : ℝ) 1, APPLY_TENT input = APPLY_TENT (1 - input))
      ∧ (∀ readout : ℝ → ℝ, ∃ input ∈ Set.Icc (0 : ℝ) 1, readout (APPLY_TENT input) ≠ input)
      ∧ Function.Injective (fun input : ℝ => (input, APPLY_TENT input)) := by
```

**Idea of the proof.** The tent is symmetric about one half. A readout that returned every
input would have to return both 0 and 1 from the output 0. For the two phases: the tent
wave says where the place is up to a reflection, `place` or `1 − place`. On each quarter of
the circle both waves are straight lines, and the shifted wave has different heights at
`place` and at `1 − place` unless they are the same place.

**What the first run found.** The first model of this page had one phase. Its features at
a place and at the mirror place, `clock_size − place`, were the same numbers, because the
first tent layer had already merged them. No theorem of the page was wrong, and no theorem
said that the model could tell its places apart. The notebook showed it: in 196 of
200 draws of 40 training places two of the places were mirror places, the rows of
features had a rank between 31 and 39 (the median 37), the checks of Theorem 8 failed,
and the test error peaked at 37 features where the prediction said 38 to 42. That
prediction **failed**.
On real inputs the skip of the theorem carries the input itself to the last layer. On a
clock the input is a place, and a place is not a wave, so the skip has nothing to carry.
The second phase is the fix, and it is the pair of a cosine and a sine in every Fourier
feature ([@tancik2020fourier], **recollected**).

**What it says about skips.** Each tent layer folds its input in two. After `k` layers,
`2^k` inputs share every output, and a last layer that sees only the top of the stack has
one wave to work with. The skip sends it every wave: the one with 1 squiggle, with 2, with
4. That is the reason for a skip connection in this model ([@he2016deep],
**recollected**, for networks in general).

![Three panels. Left: the tent, with two inputs at equal distances from one half joined by dashed lines to the same output. Middle: the pair of the input and its tent drawn as a curve in the plane, on which the same two inputs are two different points. Right: the pair of the tent wave and the wave shifted by a quarter turn, a closed curve in the shape of a square standing on a corner, on which the two inputs are again two different points.](tent-merges-skip-separates.png)

*Graph of Theorem 11, **measured** by the sections C9 and C22. The best readout of the input from
the tent alone has a root mean square error of 0.289, and with the skip 4.8e-16. The pairs
of the two phases at 10 001 places of the circle are all different (the two nearest are
2e-4 apart), and the heights of one phase are not. With two phases, 40 training places
have 40 different rows of features in 200 of 200 draws; with one phase, in 4 of 200.*

### Theorem 12 (one layer needs a unit for every turn of the stack), from the chapter Folds

> A network with one hidden layer that stays within one half of a stack of
> `layer_count + 1` tent layers at the grid points has at least `2^(layer_count + 1) − 1`
> units. The stack has `2 × (layer_count + 1)` (**proved**, in the chapter
> [Folds](../../connection-to-the-wind-tunnel/folds/README.md)).

```lean
theorem depth_separation_one_unit_per_inner_grid_point
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    (layer_count : ℕ)
    (follows_zigzag : ∀ grid_index : ℕ, grid_index ≤ 2 ^ (layer_count + 1) →
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))
        - APPLY_TENT^[layer_count + 1]
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))|
        < 1 / 2) :
    let units_needed := 2 ^ (layer_count + 1) - 1   -- one unit for every grid point strictly inside
    let unit_count := units.card
    units_needed ≤ unit_count := by
```

**What it says about this model.** The fixed part of this model is that stack, so the
theorem applies to it as it stands. Eight tent layers have 16 units and make a wave that
one layer needs 255 units to follow.

![Two panels. Left: against the number of tent layers on a log vertical axis, the number of straight pieces of the wave of the stack, counted from the computed wave, which doubles with every layer; the number of units of the stack, which grows by two; and the number of units that one layer needs, which follows the pieces. Right: the wave of four tent layers, with eight teeth.](depth-against-width.png)

*Graph of Theorem 12, drawn by the section "Depth against width" of the notebook.
The pieces are counted from the computed wave; the line "one layer needs" is the
bound of the theorem and is not measured. Before the norm the waves of one stack are
almost orthogonal already: the largest overlap between two of them is 1.4e-4.*

## 13. What the green row does not mean

A cell is green when the claim, as it is worded for this model, is proved in Lean. The
wording matters, and so does what the model leaves out.

1. **Only the last layer is trained.** The tent layers are set by hand. A network that
   learns its features is not this model, and the nine habits are proved for the trained
   layer only. On the page
   [A denoiser that runs heat backwards](../../connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md)
   the same theorems held for the linear model and one of them failed for a small network.
   The page [A deep network in its kernel regime](../a-deep-network-in-its-kernel-regime/README.md) is the row for a
   network with every layer trained, and all its cells are open.
2. **"Vanishes" is for a clock that grows.** On a clock of a fixed size nothing vanishes
   (Theorem 3). The usual claim is for a fixed model and a growing squeeze.
3. **"Warp" fits to within the price of rounding**, not exactly (Theorem 2).
4. **"Double descent" is proved for the noise in the weights.** The test error is tied to
   it by Theorem 9: equal to it for equal amplitudes, at most it for the amplitudes of this
   model. The height of the peak, the fall of the test error after the threshold with
   the amplitudes `1 / f`, and the part of the error that comes from the clean labels are
   measured. A second descent is also not a better model: at 256 features the measured
   error was still 6 to 60 times the error at 5 features.
5. **"Benign overfitting" uses spare features that are put in by hand**, one for each
   training place, and zero at every new place. Spare features that overlap the new
   inputs are in the chapter
   [Fitting the noise without paying](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md).
6. **"Depth separation" is about the fixed stack.** Nothing here says that training finds
   such a stack.
7. **The theorems of Sections 6 to 9 are for one direction.** The loss of the whole layer
   is the sum over its directions (**proved**, Section 2), with the squared error.
8. **The loss is the squared error.** With the cross-entropy the loss is not a parabola.

## 14. What to do with it

- **A linear probe on a frozen network is this model.** Its largest stable learning rate
  is `1 / (largest strength + decay)`, where the largest strength is the largest
  eigenvalue of `featuresᵀ features` and the loss is summed over the training points
  (Theorem 4). Measure it once; do not search for it.
- **Do not train a probe with about as many features as training points and no weight
  decay.** The noise in its weights is largest there (Theorem 8). Use fewer features, many
  more, or a decay. Many more is the weakest of the three: here the error far past the
  threshold was still 6 to 60 times the error of the best small model (**measured**).
- **Choose the decay by the noise it must hold down.** A decay of `floor` caps the
  amplification of label noise in every direction at `1 / (2 × √floor)` (Theorem 6), and
  it costs each direction the share `decay / (strength + decay)` of its target.
- **Spare capacity is weight decay.** A model that can fit every training label with weak
  features of its own acts on new inputs like ridge regression with the strength of those
  features as the decay (Theorem 10). If such a model overfits, its spare features are too
  weak.
- **For inputs that are whole numbers with a period**, such as the hour of a day or a
  number on a clock: use frequencies that share no factor with the period, so that no two
  inputs collide (Theorem 1). And do not raise the frequency past
  `√(2 × period × reach / slope_limit)`. Past it the nearest distance no longer falls
  (**measured**), and the change of the answer from one whole number to the next keeps
  growing with the frequency (Theorem 2).
- **Make the features of a probe orthonormal, or know their strengths.** After a norm
  every direction has the same clock. With unequal amplitudes the strong ones are learned
  first (Theorem 5), which is a preference for the low frequencies that can be wanted.

## 15. The questions people ask, in this model

People who train models ask the same questions again and again, and most have no formula
for an answer. In this model each of them has a definition, and many have an answer. The
table says which, and whether the answer is proved or measured; the last row says what the
model cannot be asked.

| The question | What it means in this model | The answer here | Status |
|---|---|---|---|
| What should the learning rate be? | The largest step for which every gap still shrinks. | Under `1 / (largest strength + decay)`, which is `learning_rate × sharpness < 2`. | **Proved** (Theorem 4) |
| How long should I train? | The steps until the gap of the weakest direction you need is small enough. | `ln(1 / share_left) / −ln(factor)` steps, with `factor = 1 − 2 × learning_rate × (strength + decay)`. With amplitudes `1 / f` the wave of index `f` needs `f²` times the steps of the first. | **Proved** (Theorems 4 and 5); the formula gave 1 656.7 steps and the run 1 657 |
| Is a plateau the end of training? | Whether a direction with a factor near 1 still has a gap. | No: the strong directions finish first and the loss then falls at the rate of the weak ones. | **Proved** (Theorem 5) |
| What should the weight decay be? | The decay that makes the error on new places smallest. | A decay keeps `strength / (strength + decay)` of a direction and caps its noise at `noise / (2 × √decay)`. The expected squared error of a weight is least at `decay = noise² / target²`, whatever the strength. | **Proved** (Theorem 6 and the theorem below); the measured error was least at the same value of a grid of 41 |
| Does a learning rate carry over when the scale of the features changes? | Whether the same steps are taken. | Only with the rate divided by `scale²` and the decay times `scale²`. | **Proved** (Theorem 7) |
| How many features (how wide)? | The number of waves the last layer reads. | As many as the target has waves, or far more than the training places with falling amplitudes. Never about as many as the places. | **Proved** for the noise (Theorem 8); that the small model wins is **measured** |
| How deep? | The number of tent layers. | `log₂` of the squiggles the target needs, plus one. One layer needs `2^depth − 1` units for the same wave. | **Proved** (Theorem 12) |
| Which frequencies for a whole-number input? | The squeezes the waves are read at. | Two phases of each, no factor shared with the period, none above `√(2 × period × reach / slope_limit)`. | **Proved** (Theorems 1, 3 and 11) |
| How noisy are my labels? | The variance of a label around the clean table. | The noise in a weight is `noise² / ‖what_is_left‖²`, so the noise part of the error over the clock, divided by `Σ 1 / ‖what_is_left‖²`, is the noise variance (equal amplitudes). From the training error alone, under the threshold: `residual energy / (places − features)`. | **Proved** for the weights (Theorem 8). The estimate is the classical one, **recollected**, and **measured**: 0.2499 for a true 0.25, and 0.172 when divided by the places |
| Which labels are wrong? | The training places whose label is far from the clean table. | With spare features, the weight of the spare feature of a place is what the waves left of its label, over `√floor`. The largest spare weights are the suspects. | **Proved** (the theorem below) that the spare weight is what the waves left; that the largest are the wrong labels is **measured** in one easy case |
| How much data do I need? | The number of training places for a given error. | At least as many places with different rows as the target has waves. Once the places determine the weights, another place never raises the noise part of the error, and far past the threshold it is about `noise² × features / places`. | **Proved** for the rows (Theorem 11) and that one more place then never raises the noise part (below); the rate is **measured** |
| Does it work on inputs it has not seen? | The error over the whole clock. | It is `Σ (amplitude × weight_error)²`, so it is known exactly from the weights. | **Proved** (Theorem 9) |
| Is fitting the noise harmful? | The noise that reaches a new place when the training error is zero. | Not with spare features: the noise in a weight is at most `noise / (2 × √floor)`. | **Proved** (Theorems 6 and 10) |
| Does a bigger model beat a smaller one? | The error at 256 features against the error at 5. | Not here: 6 to 60 times worse. | **Measured** |
| How much does a small change of the input change the answer? | The change over one place. | At most `slope_limit × squeeze / clock_size`, and that much at some place. | **Proved** (Theorem 2) |
| How much can I prune, or round the weights? | The loss added by setting a weight to zero, or by moving it. | Pruning a direction costs at most `strength × target²`. Moving a weight costs `(strength + decay) × move²`. | **Proved** (Theorem 7) |
| Will later training make it forget? | The loss added on the old task by a move of the weights. | `(strength + decay) × move²` in each direction. | **Proved** (Theorem 7) |
| What does it learn first? | The order in which the gaps close. | The direction with the most strength, which is the lowest frequency. | **Proved** (Theorem 5) |
| What batch size? | The size of the sample a step is computed on. | With a fixed learning rate the loss stays above its lowest value by an amount close to proportional to `1 / batch`, and a small batch needs a smaller rate. | **Measured** (below) |
| Does it generalise long after it has fitted (grokking)? | The steps between a low training error and a low error over the clock. | Some steps later, and not long after: 6 times the steps of the training error from a large start and 10 times from zero. No long delay was found here. The task is the one where this was first reported [@power2022grokking]. | **Measured** in one setting; both predictions **failed** |
| Which optimiser? Which loss? | Adam against gradient descent; cross-entropy against squared error. | Adam takes the same number of steps for every wave, gradient descent more for a weaker wave. On a two-class version of the task the two losses reach nearly the same accuracy. | **Measured** (below) |
| Which architecture learns the best features? | It cannot be asked: the features are fixed. | The page [A deep network in its kernel regime](../a-deep-network-in-its-kernel-regime/README.md) holds that case. | Not in this model |

Three of the answers were worked out for this section, after the row of the table of
the variants was done. Their predictions were written first, in
[`PREDICTIONS-tent-clock-questions.md`](PREDICTIONS-tent-clock-questions.md), and the run is
[`tent_clock_questions.ipynb`](tent_clock_questions.ipynb).

**Which labels are wrong.** A fit with spare features goes through every label, so the
spare weight of a training place holds what the waves could not explain of its label.

```lean
theorem the_spare_weight_of_a_training_point_is_what_the_waves_left_of_its_label_over_the_height
    (wave_part label spare_weight floor : ℝ)
    (the_floor_is_positive : 0 < floor)
    (the_point_is_fitted : wave_part + Real.sqrt floor * spare_weight = label) :
    spare_weight = (label - wave_part) / Real.sqrt floor := by
```

*Read aloud:* if the waves and the spare feature together give the label, the spare weight
is the label minus the part of the waves, divided by the height of the spare feature.

By Theorem 10 the waves' part is ridge regression with the floor as the decay. So the
places with the largest spare weights are the places with the largest ridge residuals,
which is the classical way to look for outliers (**recollected**).

![Two panels. Left: the size of the spare weight at each of 128 training places of one draw, sorted from large to small on a log axis. The 13 places with a wrong label are orange and are the first 13, above 20; the others are blue and fall from 8 to 0.01. Right: the precision of the first 13 against the floor on a log axis. It is 1 at the floors 0.001, 0.01 and 0.1, 0.77 at the floor 1 and 0.54 at the floor 10, where it meets a grey line, the precision of ranking by the label alone.](wrong-labels-found-by-spare-weights.png)

*What was measured. 128 training places, 40 waves, noise of 0.1 on every label, and 13
labels with an added error of 3. All three parts of the prediction held: the median
precision of the first 13 at the floor 0.01 is 1.00, ranking by the size of the label
alone gives 0.54, and at the floor 10 the mean precision is 0.56. Reported with no
prediction: the precision is 1.00 at the floors 0.001 to 0.1 and 0.77 at the floor 1. A
floor far above the strengths makes the waves fit nothing, and the residual is then the
label itself. This is an easy case: the errors are 30 times the noise and the waves
contain the target. It does not show that small errors are found. The check that the
spare weight times the height is the residual passed (4.0e-15), and it could not have
failed: any fit satisfies it. 200 draws, one seed.*

**How noisy the labels are, and what the decay should be.**

```lean
theorem the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared
    (strength target noise decay : ℝ)
    (the_strength_is_positive : 0 < strength)
    (the_target_is_not_zero : target ≠ 0)
    (the_decay_is_not_negative : 0 ≤ decay) :
    let squared_bias := (target * decay / (strength + decay)) ^ 2
    let variance := noise ^ 2 * strength / (strength + decay) ^ 2
    let best_decay := noise ^ 2 / target ^ 2
    let least_error := noise ^ 2 * target ^ 2 / (target ^ 2 * strength + noise ^ 2)
    least_error ≤ squared_bias + variance
      ∧ (target * best_decay / (strength + best_decay)) ^ 2
          + noise ^ 2 * strength / (strength + best_decay) ^ 2 = least_error := by
```

*Read aloud:* a weight with decay misses its target by the share the decay takes, and
carries noise from the labels. The sum of the two squared is never under
`noise² × target² / (target² × strength + noise²)`, and at the decay `noise² / target²`
it is exactly that. The strength does not enter the best decay. This is the classical best
ridge parameter (**recollected**; the statement is **proved** here).

![Two panels. Left: a histogram of 2 000 estimates of the noise variance, residual energy over 128 minus 40, centred on the true value 0.25, which is marked; a dashed line at 0.172 marks the mean when the energy is divided by 128. Right: the summed squared weight error against the weight decay on log axes for two target sizes. Each curve of the formula has measured means on it and a lowest point at the dotted line noise squared over target squared, 0.0625 for the target 2 and 0.25 for the target 1.](noise-level-and-best-decay.png)

*What was measured. Left: 128 training places and 40 waves that contain the target, noise
variance 0.25. The mean of `residual energy / (128 − 40)` over 2 000 draws is 0.2499; one
estimate has a spread of 0.037. Divided by 128 the mean is 0.172, 31% too low. Right:
trained on the whole clock, five waves with the target weight 2. The formula and the mean
of 4 000 draws are both least at the grid value 0.0631, the nearest to 0.0625, and the
mean there is within 0.92% of the formula. With the target weight 1 both are least at
0.2512. One seed.*

*What to do.* To find wrong labels, fit with a small decay and look at the largest
residuals; do not use a decay far above the strengths. To choose the decay, estimate the
noise from the training error of a model under the threshold, and divide it by the square
of the size of the weights you expect.

**The questions that were "not yet".** The predictions were written first, in
[`PREDICTIONS-tent-clock-rest.md`](PREDICTIONS-tent-clock-rest.md), and the run is
[`tent_clock_rest.ipynb`](tent_clock_rest.ipynb) (one seed). The target is the one on the
first five waves.

*More training places.*

```lean
theorem one_more_training_place_never_raises_the_variance_of_a_prediction
    {Weights : Type*} [Fintype Weights]
    (gram : Matrix Weights Weights ℝ)
    (gram_is_symmetric : gram.IsSymm)
    (gram_is_positive_semidefinite : ∀ z, 0 ≤ z ⬝ᵥ (gram *ᵥ z))
    (new_place new_input before after : Weights → ℝ)
    (before_solves : gram *ᵥ before = new_input)
    (after_solves :
      gram *ᵥ after + (new_place ⬝ᵥ after) • new_place = new_input) :
    let variance_before := new_input ⬝ᵥ before
    let variance_after := new_input ⬝ᵥ after
    variance_after ≤ variance_before := by
```

*Read aloud:* for a least squares fit, the variance of the prediction at any new place, per
unit of noise variance, does not rise when one training place is added to places that already
determine the weights
([`MorePlaces.lean`](MorePlaces.lean), **proved**). The reason is that the old variance minus
the new one is a square plus a positive semidefinite form. With 40 waves and noise of
variance 1 the median noise part was 11.5 at 64 places, 0.52 at 128, 0.085 at 512 and 0.020
at 2 048 (places drawn with repeats, 200 draws). Multiplied by `places / 40` that is 18.3,
1.65, 1.08 and 1.02: from 512 places on the noise part is `40 / places` to within 9%
(**measured**, the prediction held).

*Batch size.* 40 waves, 128 places, noise 0.5, a rate a tenth of the largest full-batch rate,
20 runs. The excess of the training loss over least squares was 0.092 at batch 1, 0.0088 at
batch 8 and 0.0022 at batch 32. The prediction was a ratio of 6 to 10 from batch 1 to batch
8 and it was 10.4, so it **failed** by a little; from 8 to 32 it was 4.1, inside the predicted
3 to 5. The largest rate at which training still went down was a quarter of the full-batch
one at batch 1 (**measured**, the prediction of at least a factor 2 held).

*Delayed generalisation.* 80 waves, 40 places, no noise, a decay of 0.001, 100 draws. From
weights drawn with standard deviation 20 the training error was under 1% after a median of 97
steps and the error over the clock had settled after 605: a ratio of 6, where at least 20 was
predicted. From zero the ratio was 10, where at most 5 was predicted. Both predictions
**failed**. A large start did not give a long delay in this setting.

*Optimiser.* Five waves on the whole clock, target weight 2 each. Gradient descent needed 1,
17, 40, 72 and 113 steps to come within 1% for the frequencies 1 to 5. Adam needed 464 for
every one of them (**measured**, both predictions held). The waves here are orthonormal before
the amplitudes, so each weight is its own direction, which is the case Adam's scaling by
coordinate fits exactly, so that Adam's equal step counts (O2) follow from the setup and test nothing; no
claim is made for waves that overlap.

*Loss.* The sign of the target, 128 places, one label in ten flipped, 100 draws, the decay
chosen for each loss: a mean accuracy of 0.978 with the squared error and 0.981 with
cross-entropy (**measured**, the prediction of at most 0.03 apart held).

*A hard case for the wrong-label finder.* Errors of ±0.3, three times the noise, gave a median
precision of 0.62. With a part of the target that the 40 waves do not contain (root mean square
0.3) it fell to 0.23. Errors of ±3 with the same missing part were still found, precision 1.00.
All three predictions held (**measured**, 200 draws). Errors of ±0.2 gave 0.38 and of ±0.5
gave 0.92, reported with no prediction.

![Four panels. Top left: training error and error over the clock against steps for a large and a zero start; the second follows the first by about one power of ten. Top right: steps against the frequency of the wave, rising for gradient descent and level for Adam. Bottom left: the noise part against the number of places on log axes, falling onto the line 40 over n. Bottom right: the precision of the wrong-label finder against the size of the error for three missing parts.](tent-clock-rest.png)

*Graph of the section, **measured** by [`tent_clock_rest.ipynb`](tent_clock_rest.ipynb).*

## How this meets the squiggly line

The squiggly line theorem is about a curve that is squeezed: it comes closer to every
point, at the price of a slope. This model is the theorem with nothing left to chance.
Its curve is the wave of a tent stack. Its squeeze is a multiplication on a clock, which
only reorders the places, so the loss before training is the same at every squeeze,
exactly and not on average over a density (Theorem 1). The price of the slope is counted
in whole places (Theorem 2). And the two meet at one squeeze, the square root of the size
of the clock up to a constant (Theorem 3). On real inputs more squeeze is always nearer.
On whole numbers the bound is least at that squeeze, and the measured distance stops
falling there: past it more squeeze buys nothing and still costs slope.

For training, the model says the same as the chapter [The kernel](../the-kernel/README.md): a
model that is linear in its trained weights is a set of directions, each with its own
clock. What this page adds is that nothing else is needed for every cell of the row.

**Is this the egg carton made of ReLUs?** Nearly. The
[egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) is a sum of terms,
each an amplitude times a wave across times a wave along, with two inputs and random
phases. This model is also a sum of waves with amplitudes, and its waves are made of ReLUs
(a tent is two of them). The skips are what make it a sum: without them the last layer
would read only the wave of the deepest tent layer, one frequency, and with them it reads
every wave and adds them with its weights. Three things differ. This model has one input,
because the two tokens are added on the clock before the first layer, so it is one row of
an egg carton and not the surface. Its phases are fixed at two values, a quarter turn
apart, and only the amplitudes are trained. And the stack alone makes the frequencies 1,
2, 4, 8 and so on, as the picture of Section 1 shows; the other frequencies come from
multiplying the place by a whole number before the stack, which is the squeeze. The skips
here go from each layer to the last layer only. In a residual network each layer also
reads the sum of what the earlier layers wrote, and that case is not this model.

## For any loss, the cross-entropy included

Two of the statements of this page use nothing about the squared loss (**proved**,
[`AnyLoss.lean`](AnyLoss.lean)). The first is flatness: a squeeze that shares no factor with
the clock only reorders the places, so the loss summed over all shifts is the same for the
squeezed model as for the model.

```lean
theorem any_loss_summed_over_all_shifts_is_the_same_at_every_squeeze
    {Output Label : Type*}
    (clock_size squeeze : ℕ) [NeZero clock_size]
    (no_common_factor : Nat.Coprime squeeze clock_size)
    (model : ZMod clock_size → Output)
    (labels : ZMod clock_size → Label)
    (loss_at_a_place : Output → Label → ℝ) :
    let loss_of_the_squeezed_model :=
      ∑ shift, ∑ place,
        loss_at_a_place (model ((squeeze : ZMod clock_size) * (place + shift))) (labels place)
    let loss_of_the_model :=
      ∑ shift, ∑ place, loss_at_a_place (model (place + shift)) (labels place)
    loss_of_the_squeezed_model = loss_of_the_model := by
```

The second is the same kernel: a rescaled weight with its learning rate divided by the
scale squared takes the same step, for any loss that has a slope.

```lean
theorem for_any_loss_a_rescaled_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_step
    (loss : ℝ → ℝ)
    (slope_at_the_weight learning_rate scale inner_weight : ℝ)
    (the_scale_is_not_zero : scale ≠ 0)
    (the_loss_has_this_slope : HasDerivAt loss slope_at_the_weight (scale * inner_weight)) :
    let loss_of_the_inner_weight := fun any_inner_weight => loss (scale * any_inner_weight)
    let weight_after := scale * inner_weight - learning_rate * slope_at_the_weight
    let inner_weight_after :=
      inner_weight - learning_rate / scale ^ 2 * deriv loss_of_the_inner_weight inner_weight
    scale * inner_weight_after = weight_after := by
```

The other statements of the page are about the squared loss and are not carried over here.
A stack whose layers are trained is not covered: its features move as it trains
([a deep network in its kernel regime](../a-deep-network-in-its-kernel-regime/README.md)).

## What is not shown

- **A network that learns its features.** Every theorem here is for a fixed stack.
- **The test error itself past the threshold with unequal amplitudes.** A fall of the noise part
  cannot follow from orthonormal waves and falling amplitudes alone (Theorem 9, the example), so
  a proof for the tent waves needs a property of those waves that the page does not have. With
  the amplitudes `1 / f` it is measured (it never rose by more than 0.34% in a step). The clean
  part is proved only for equal amplitudes: with unequal ones the shortest weights are no longer
  the shortest error, and Pythagoras does not apply.
- **That gradient descent converges to a fit.** The theorem of Section 11 about the
  shortest weights assumes it.
- **A lower bound on the distance on a clock.** Theorem 3 bounds the distance from above.
  The prediction that the measured distance is least near the squeeze where the bound is
  least failed: past that squeeze the distance is level, not rising.
- **The cross-entropy loss** in Lean, and classification of the place, which is the usual form of
  the task on a clock. A two-class version was measured (Section 15).
- **A rate for the noise part with more places.** That it never rises is proved; that it falls
  like `1 / places` is measured only. Batch size, delayed generalisation and Adam are measured only.
- **That the whitened wave of index `f` becomes that of frequency `s × f`.** Proved: the
  squeeze commutes with the whitening. Measured only (section C3): the relabelling of the
  waves.
- Every measured number is from one seed, and the medians are over 200 draws of the
  training places.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model; the cell then names the row where it is asked.
Section 13 says what a proved cell of this row does not say.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | Theorem 2, with `COVERS_WITHIN.squeezing_divides_the_reach`: the curve of the squeezed model has any target height within `reach / squeeze`, and at the nearest whole place the model misses it by at most `slope_limit × squeeze / (2 × clock_size)`. |
| Vanishes | proved | Theorem 3, in the form a clock allows: at the squeeze `√(2 × clock_size × reach / slope_limit)` the two prices add up to `√(2 × reach × slope_limit / clock_size)`, which goes to zero as the clock grows. On a clock of a fixed size nothing vanishes. **Measured**: the smallest mean distance fell 10.04 times from a clock of 101 places to one of 10 007 (the bound gives 9.95). The prediction that the distance is least near that squeeze and rises after it **failed**: past it the distance is level. |
| Flat | proved | Theorem 1: for any model and any labels on the clock, the loss summed over all shifts is the same at every squeeze that shares no factor with the clock. **Measured** to 2.1e-16 on the clock of 257 places. |
| Warp | proved | Theorem 2, in the form a clock allows: a move of the input of at most `reach / squeeze` plus half a place brings the model to within `slope_limit × squeeze / (2 × clock_size)` of any target in its range. On whole numbers the fit is to within that, not exact. |
| Learns faster | proved | Theorem 5: a squeeze that multiplies the strength of the direction of the target by `squeeze²` gives it a smaller factor, and with amplitudes `1 / f` the squeeze does that (`with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square`). Theorem 1: on a clock no frequency is out of reach of the squeeze and no two places collide. **Measured**: 1 657 steps against 25 on the whole clock (the formula gives a ratio of 66), and 1 076 against 12 on 128 places (the prediction held, one draw). |
| Double descent | proved | Theorem 8: the noise that the labels put into the weights rises with every feature up to the threshold and falls with every feature after it. Theorem 9: on waves that are orthonormal over the clock, the noise part of the test error is that noise for equal amplitudes, and at most it for the amplitudes `1 / f`. **Measured**: the median test error peaks at 40 features for 40 training places with both kinds of amplitudes, and the noise part never rose by more than 0.34% in a step past the threshold (the predictions held, 200 draws). The part of the test error that comes from the clean labels is measured, not proved. |
| Robustness | proved | Theorem 2: the smallest change of a whole-number input is one place, and it changes the answer by at most `slope_limit × squeeze / clock_size`. Theorem 6: noise in the labels enters a weight multiplied by at most `1 / (2 × √floor)`. |
| Spectral bias | proved | Theorem 5: with one learning rate the direction with more strength has the smaller factor, and the wave of index `f` has the strength `1 / f²` on the whole clock. |
| Benign overfitting | proved | Theorem 10: with one spare feature of height `√floor` for each training place, the shortest fit goes through every label and is ridge regression on the waves, with the floor as the decay. Theorem 6: the noise it lets into a direction is at most `1 / (2 × √floor)` times the noise. **Measured**: the training error is zero at every floor, and at the floor 0.01 the median test error is 0.074 against 10.8 at the floor 1e-6 (the prediction held, 200 draws). |
| Depth separation | proved | Theorem 12 (`depth_separation_one_unit_per_inner_grid_point`, from the chapter Folds): one hidden layer needs `2^(layer_count + 1) − 1` units to follow the stack of `layer_count + 1` tent layers that is the fixed part of this model. |
| Skip and norm | proved | Theorem 11: a tent layer sends `input` and `1 − input` to one output; the pair of the input and its tent tells all inputs apart, and so does a wave in two phases. Theorem 9: with the waves made orthonormal over the clock, the error over the clock is the squared length of the weight errors through the amplitudes. Theorem 7: a change of scale with the learning rate divided by `scale²` changes no step. |
| Weight decay | proved | Theorem 4: the loss with decay is the loss of the linear denoiser with the decay as its squared noise. Theorem 6: the best weight is the target times `strength / (strength + decay)`. Theorem 10: the decay is the strength of one spare feature for each training place. |
| Flat minima | proved | Theorem 7: with less decay the sharpness `2 × (strength + decay)` is smaller and the best weight is farther from zero; a change of scale multiplies the sharpness by `scale²` and changes no prediction. |
| Pruning | proved | Theorem 7: setting the weight of a direction to zero costs `strength² × target² / (strength + decay)`, at most `strength × target²`. |
| Forgetting | proved | Theorem 7: moving a weight from its best value by `move` costs `(strength + decay) × move²`. |
| Edge of stability | proved | Theorem 4: gradient descent on a weight converges exactly when `learning_rate × sharpness < 2`, with `sharpness = 2 × (strength + decay)`. |
| Same kernel | proved | Theorem 7: a weight written as `scale × inner_weight`, trained with the learning rate divided by `scale²`, takes the same steps; the kernel is multiplied by `scale²` and the learning rate times the kernel is unchanged. The model is linear in its trained weights, so `same_kernel_gives_same_training_path` of the chapter [The kernel](../the-kernel/README.md) applies to it as it stands. |

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/why-networks-obey-it/a-tent-stack-on-a-clock/tent_clock.ipynb
```

It uses numpy and scipy only, runs on the processor in about two minutes, and uses the seed 0. Its section "What the first run found" rebuilds the model with one phase.

```bash
cd book && lake build «why-networks-obey-it».«a-tent-stack-on-a-clock».TentClock
cd book && lake build «why-networks-obey-it».«a-tent-stack-on-a-clock».ShortestFit
cd book && lake build «why-networks-obey-it».«a-tent-stack-on-a-clock».CoveringBound
jupyter nbconvert --to notebook --execute --inplace book/why-networks-obey-it/a-tent-stack-on-a-clock/failed_checks_again.ipynb
cd book && lake build «why-networks-obey-it».«a-tent-stack-on-a-clock».NoiseAndCleanParts
cd book && lake build «why-networks-obey-it».«a-tent-stack-on-a-clock».WholeLayer
jupyter nbconvert --to notebook --execute --inplace book/why-networks-obey-it/a-tent-stack-on-a-clock/level_and_whitening.ipynb
jupyter nbconvert --to notebook --execute --inplace book/why-networks-obey-it/a-tent-stack-on-a-clock/shortest_fit.ipynb
jupyter nbconvert --to notebook --execute --inplace book/why-networks-obey-it/a-tent-stack-on-a-clock/tent_clock_rest.ipynb
```

## Check yourself

1. A clock has 15 places. Which of the squeezes 2, 3, 4, 5, 7 reorder it, and which make
   two places collide?
2. A wave of slope 2 is read on a clock of 1 000 places at the squeeze 10. By how much can
   the answer change from one place to the next? At which squeeze is the bound of
   Theorem 3 least, for a reach of one half?
3. A direction has the strength 4 and the target 1, and the decay is 1. What is the best
   weight, the sharpness, and the largest learning rate that converges?
4. With 40 training places and no decay, at which number of features is the noise in the
   weights largest? Which theorem says it cannot be largest anywhere else?
5. A model has one spare feature of height 0.1 for each training place. Which weight
   decay does it act like on new inputs?
6. The tent wave has the height 0.4 at a place of the circle. Which places can it be?
   The wave shifted by a quarter turn has the height 0.9 there. Which place is it?

<details>
<summary>Answers</summary>

1. The squeezes 2, 4 and 7 share no factor with 15 and reorder it. The squeezes 3 and 5
   share a factor: with the squeeze 3 the places 0 and 5 are both read at 0.
2. At most `2 × 10 / 1000 = 0.02`. The bound is least at `√(2 × 1000 × 0.5 / 2) = 22.4`.
3. The best weight is `4 / (4 + 1) = 0.8`. The sharpness is `2 × (4 + 1) = 10`. The
   learning rate must be under `2 / 10 = 0.2`.
4. At 40 features. Theorem 8: before the threshold the noise in every weight can only
   grow with a feature, and after it the shortest weights that fit the noise can only
   shrink.
5. The floor is `0.1² = 0.01`, so it acts like ridge regression with the decay 0.01
   (Theorem 10).
6. The tent is `2 × place` up to one half and `2 − 2 × place` after, so the place is 0.2
   or 0.8. Shifted by a quarter turn these read the tent at 0.45 and at 0.05, where it is
   0.9 and 0.1. So the place is 0.2 (Theorem 11).

</details>

## Key takeaways

- A model with every cell of its row proved exists. It is a fixed stack of tent layers
  on a clock, with skips, two phases and a norm, and one trained layer.
- The first model had only one phase and could not tell a place from its mirror place.
  The proofs did not show it. The notebook did.
- A squeeze that shares no factor with the size of the clock only reorders the places. The
  loss before training is then the same at every squeeze, exactly.
- Whole numbers put a price on the squeeze: the answer changes by up to
  `slope_limit × squeeze / clock_size` from one place to the next. The bound on the
  distance is least at the squeeze `√(2 × clock_size × reach / slope_limit)`, and the
  measured distance stops falling there.
- A trained last layer is a parabola in each direction. Its nine habits are those of the
  linear denoiser, with weight decay in the place of the noise.
- The noise in the weights rises with every feature up to the threshold and falls with
  every feature after it.
- One weak spare feature for each training place turns the shortest fit through every
  label into ridge regression.
- The row is green because the trained part is linear. Section 13 says what that leaves
  out.

## Our contributions

One model and two failed predictions on this page are new as far as a short search can tell; the parts of the model and the theorems about them are known.

- **New model.** Fixed tent layers on a clock of whole numbers, each wave in two phases, with a skip to the only trained layer, and chosen so that every cell of its row in the table of variants can be proved. **proved**. Looked for: "fixed tent map features on integers modulo n with trained linear readout, every training property proved, toy model double descent grokking Lean" and "solvable model modular addition fixed triangle wave features linear readout frequency multiplier residual skip double descent weight decay analysis"; the searches found solvable models of modular arithmetic and accounts of grokking with learned features, and not this construction.
- **Negative result.** The prediction that the mean nearest distance on the clock is least within a factor 3 of the squeeze √(n / 2). The best squeezes were 27, 25 and 4 239 against 7.1, 22.5 and 70.7: the distance stays level past that point. **failed**.
- **Negative result.** The first model had waves in one phase, and the test error was predicted to peak between 38 and 42 features. It peaked at 37, because the model could not tell a place from its mirror place. **failed**.
- **New proof in Lean.** With one weak spare feature for each training place, the shortest fit is ridge regression, and gradient descent from zero ends at the shortest weights when it converges to a fit. The proofs checked by Lean (`weights_that_fit_with_a_weak_spare_feature_for_each_training_point_are_as_long_as_the_ridge_loss_over_the_floor`, `gradient_descent_from_zero_ends_at_the_shortest_weights_that_fit`) were written for this book. **proved**.
- **Negative result.** The prediction of a delay of at least 20 times between the training error and the error over the clock from a large start (6 times), and of at most 5 times from a zero start (10 times). **failed**.
- **New proof in Lean.** The covering bound on the mean distance to the nearest of the points, the sum of the loss of the whole trained layer over its directions, and flatness and the rescaled step for any loss (`the_mean_distance_to_the_nearest_of_the_points_is_at_least_two_over_three_root_pi_count`, `the_loss_of_the_whole_trained_layer_is_the_sum_of_the_losses_of_its_directions`, `any_loss_summed_over_all_shifts_is_the_same_at_every_squeeze`). Each restates a known argument. **proved**.
- **Negative result.** Past the threshold the noise part of the error of the shortest fit need not fall as features are added when their amplitudes fall, shown on 4 waves and 7 places (`past_the_threshold_with_falling_amplitudes_the_noise_part_of_the_error_can_rise`). **proved**.
- **Known.** One more observation never raises the variance of a least squares prediction (`one_more_training_place_never_raises_the_variance_of_a_prediction`). **proved**.
- **Known.** The behaviour of a trained last layer: ridge regression, benign overfitting and the double descent peak of the variance (Hoerl and Kennard 1970; Belkin and others 2019; Bartlett and others 2020 [@bartlett2020benign]).
- **Known.** Tent stacks as the example of what depth buys, and cosine and sine pairs as Fourier features (Telgarsky 2016; Yarotsky 2017 [@yarotsky2017error]; Tancik and others 2020).

## Bibliography

- [@telgarsky2016benefits]
- [@yarotsky2017error]
- [@power2022grokking]
- [@alain2016understanding]
- [@kessy2018optimal]
- [@belkin2019reconciling]
- [@belkin2020twomodels]
- [@hoerl1970ridge]
- [@bartlett2020benign]
- [@he2016deep]
- [@tancik2020fourier]
