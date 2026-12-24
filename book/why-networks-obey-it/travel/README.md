# Travel

**Proofs:** [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean), [`ExchangeRate.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/ExchangeRate.lean), [`Pruning.lean`](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Pruning.lean), [`DoubleDescent.lean`](../../connection-to-double-descent/double-descent/DoubleDescent.lean), [`TravelSteps.lean`](TravelSteps.lean).
**Experiments:** [`travel.ipynb`](travel.ipynb), with the predictions written before the run in [`PREDICTIONS-travel.md`](PREDICTIONS-travel.md) and [`PREDICTIONS-travel-followup.md`](PREDICTIONS-travel-followup.md).
**In the repository:** the note [Fourier parameters](../../details-travel/fourier-parameters/README.md) tells the same story for a related sweep.
**You need:** the chapters [Two distances](../../the-squiggly-line-theorem/two-distances/README.md) and [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md).

The words travel, residual and strength are drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** It says what a bigger model does give you at the start of training, after you have seen that it does not give a lower loss.
>
> **Where it fits.** It is the Learning claim of the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md), measured in the space of the weights. It follows the map [New inputs](../../a-map/new-inputs/README.md) and leads to [The kernel](../the-kernel/README.md).

> **Summary.** For a model that is linear in its weights, adding weights that start at zero never moves the nearest fit further away (**proved**). If the features are also at right angles with equal lengths, the distance to the fit is exactly the error divided by the square root of that squared length (**proved**). In a Fourier model the start loss is unchanged as the model grows, while the median travel falls from 1 290 at 21 weights to 0.198 at 1 025 (**measured**, 40 seeds). One prediction about the rate of that fall **failed**, narrowly.

**How to read this page.** Sections 1 to 3 give the idea, an example by hand and the model. Sections 4 to 10 are one theorem each: plain words, the Lean statement, why it is true, and a measured picture. The theorem that rests on the most others is first, so Section 4 uses the exchange rate of Section 7. Section 11 is the experiment. Section 12 says what to do with it. Read a theorem's plain words first and its Lean statement only if you want the exact hypotheses.

**Prerequisites.** Vectors and their lengths, and a matrix times a vector.

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (from the notebook), **argued** (a reason in words, not a Lean theorem), **recollected** (from the literature, not checked here) or **open**.

## The main claim

> A bigger model does not start lower. It starts nearer to a fit.

For a model that grows by adding weights at zero, the fit is never further (**proved**). It is strictly
nearer, by a known factor, when old and new features are tight (**proved**). For the Fourier model of
this page the fall in travel is **measured**.

**The picture** is in [2. An example you can do by hand](#2-an-example-you-can-do-by-hand). In Lean, the
part that says more weights never move the fit away ([Section 8](#8-theorem-5-more-weights-never-move-the-fit-away)):

```lean
theorem more_weights_never_move_the_fit_away
    (extra_predict : LinearPredictor ExtraWeights Outputs)
    (some_weights_fit : ∃ weights, predict weights = labels) :  -- otherwise there is no nearest fit to speak of
    let bigger_predict := predict.coprod extra_predict          -- the outputs of the old and the new weights, added
    let bigger_start   := (start_weights, (0 : ExtraWeights))   -- the new weights start at zero
    let travel_of_bigger_model :=
      GET_TRAVEL bigger_predict labels bigger_start
    let travel_of_smaller_model :=
      GET_TRAVEL predict labels start_weights
    travel_of_bigger_model ≤ travel_of_smaller_model := by
```

The pages after this one go further: [The kernel](../the-kernel/README.md),
[A tent stack on a clock](../a-tent-stack-on-a-clock/README.md) and
[A deep network in its kernel regime](../a-deep-network-in-its-kernel-regime/README.md), a placeholder.

## 1. The idea

The chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) said a bigger model does not start with a lower loss. The chapters [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) said nearness is a distance to move. This chapter moves to a place where that distance can be measured: the space of the weights.

Training moves the weights from where they start to somewhere that fits the data. Call the distance from the start to the nearest weights that fit every data point the **travel**. The claim of this chapter:

> A bigger model does not start lower. It starts **nearer to a fit**.

How much of this is proved: for a model that grows by adding weights at zero, the fit is never further (**proved**, Section 8). It is strictly nearer, by a known factor, when old and new features are tight (**proved**, Section 4). For the Fourier model below it is **measured**.

## 2. An example you can do by hand

One data point. Every feature of the model equals 1 at that point, so the prediction is the sum of the weights. The label is 1 and the weights start at zero, so the error is 1. None of these numbers has a physical unit: the label and the error are heights on the output axis, a number of features is a count, and the travel is a length in the space of the weights.

The cheapest fix adds the same amount, one over the number of features, to every weight. The length of that move is one over the square root of the number of features.

| features | each weight moves | travel |
|---|---|---|
| 2 | 0.5 | 0.707 |
| 4 | 0.25 | 0.5 |
| 100 | 0.01 | 0.1 |

(Arithmetic; the notebook reproduces the last two to `1e-12`.) Here the squared length of the features is their number, and Section 7 says the same: travel is the error, 1, over its square root.

![A schematic diagram in three panels drawn by the notebook from the numbers of the example. Left: two weights, a green line of all weight pairs that add to 1, and a purple arrow from the start at zero to its nearest point, of length 0.707. Middle: 4 weights that each move 0.25, travel 0.50. Right: 100 weights that each move 0.01, travel 0.10. The prediction is 1 in each.](travel-by-hand.png)

*Diagram drawn by the section "Diagrams" of [`travel.ipynb`](travel.ipynb) from the numbers of the example. Look at the right two panels: the same error is fixed by moves that are each smaller, and the length of all of them together is shorter.*

## 3. The model

### The setting

The proofs are for a model that is **linear in its weights**: the vector of its outputs on the data is a matrix times the weights. A Fourier series is like this in its coefficients. A network is like this in its last layer, with the earlier layers held fixed (**argued**: no theorem here builds a network's last layer as such a model). In statistics this is linear regression on fixed features.

| Name | Meaning | In Python |
|---|---|---|
| `predict weights` | the model's outputs on the data | `matrix @ weights` |
| `GET_RESIDUAL` | `labels - predict(weights)`: what is left to fit | |
| `GET_TRAVEL` | distance from the start to the nearest fit | |
| `HAS_TIGHT_FEATURES` | `matrix @ matrix.T = squared_length × identity` | |

The **kernel** is `matrix @ matrix.T`. Its eigenvalues are the **strengths** of the model, one for each pattern of the data (the chapter [The kernel](../the-kernel/README.md)). **Tight** features are those whose strengths are all equal to `squared_length`: seen from the data, the features are at right angles and each pattern is equally cheap.

## 4. Theorem 1: tight new weights bring the fit nearer by a known factor

**In plain words.** Take a model with tight features of strength `kept_strength`. Add more tight features of strength `dropped_strength`, and start at the same error. The new travel is the old travel times `√(kept_strength / (kept_strength + dropped_strength))`. Read backwards it is about pruning, which is where the names "kept" and "dropped" come from.

```lean
theorem pruning_moves_the_fit_farther
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (kept_strength_pos : 0 < kept_strength)
    (dropped_strength_nonneg : 0 ≤ dropped_strength)
    (kept_tight : HAS_TIGHT_FEATURES kept_predict kept_strength)
    (dropped_tight : HAS_TIGHT_FEATURES dropped_predict dropped_strength)
    (labels : Outputs)
    {kept_weights : KeptWeights}
    {whole_weights : WholeWeights}
    (same_start_residual :
      GET_RESIDUAL (kept_predict : KeptWeights →ₗ[ℝ] Outputs) labels
          kept_weights
        = GET_RESIDUAL (whole_predict : WholeWeights →ₗ[ℝ] Outputs) labels
          whole_weights) :
    let kept_linear : LinearPredictor KeptWeights Outputs := kept_predict
    let whole_linear : LinearPredictor WholeWeights Outputs := whole_predict
    let whole_strength := kept_strength + dropped_strength
    let kept_travel    := GET_TRAVEL kept_linear labels kept_weights
    let whole_travel   := GET_TRAVEL whole_linear labels whole_weights
    let pruned_side    := kept_travel * √kept_strength
    let whole_side     := whole_travel * √whole_strength  -- travel is error over `√strength`
    pruned_side = whole_side := by
```

*Read aloud:* travel times the square root of the strength is the same for the small model and the big one.

**Why it is true.** The kernel of the whole model is the sum of the two kernels, so the strengths add, and the whole model is tight too (`whole_model_has_tight_features`). Then Section 7 applies to both models with the same error: each travel is that error divided by the root of its own strength.

![The ratio of the travel of the bigger model to that of the old one, against the added squared length divided by the old one. Dots for tight new features lie on the green curve, falling from 0.89 to 0.12. Crosses for features that are not tight miss it, mostly from above.](tight-weights-added.png)

**Measured** (one random problem, 20 points, 30 old features, 40 new): the ratio equals `√(c / (c + d))`, with `c` and `d` the two squared lengths, within `1.1e-16` for added lengths from 0.25 to 64 times the old. The control, new features that are not tight, misses it by up to 69%.

**The strict fall, stated on its own.**

```lean
theorem with_tight_features_a_stronger_kernel_gives_a_strictly_shorter_trip
    {predict : Weights →L[ℝ] Outputs}
    {larger_predict : OtherWeights →L[ℝ] Outputs}
    {strength larger_strength : ℝ}
    (strength_pos : 0 < strength)
    (the_kernel_grows : strength < larger_strength)
    (features_are_tight : HAS_TIGHT_FEATURES predict strength)
    (larger_features_are_tight : HAS_TIGHT_FEATURES larger_predict larger_strength)
    (labels : Outputs)
    {weights : Weights}
    {larger_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (larger_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            larger_weights)
    (there_is_an_error :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights ≠ 0) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let larger_linear_predict : LinearPredictor OtherWeights Outputs :=
      larger_predict
    GET_TRAVEL larger_linear_predict labels larger_weights
      < GET_TRAVEL linear_predict labels weights := by
```

*Read aloud:* two tight models with the same error, the second with the
stronger kernel: unless the error is zero, the second model's travel is strictly
smaller (**proved**). The travel is the error over the root of the strength, and
a larger strength has a larger root.

**Key takeaway.** With tight features, "bigger is nearer" is strict and has a number.

## 5. Theorem 2: the travel is large only where the kernel is weak

**In plain words.** Suppose every pattern of the data has strength at least `kernel_floor`, and every list of outputs can be produced. Then the travel is at most the size of the error divided by `√kernel_floor`.

```lean
theorem travel_is_at_most_residual_over_root_of_kernel_floor
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {kernel_floor : ℝ}
    (kernel_floor_pos : 0 < kernel_floor)
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let floor_root    := √kernel_floor  -- the exchange rate of the weakest direction
    travel ≤ residual_size / floor_root := by
```

*Read aloud:* the fit is no further than the error divided by the root of the weakest strength.

**Why it is true.** The nearest fit is the pull-back of the kernel's inverse applied to the error (`travel_depends_on_the_kernel_only`). A kernel that is strong in every direction has a small inverse, so that move is short.

This is what explains the draws that miss the exchange rate of Section 7. The rate uses the typical strength, `squared_length`. This bound uses the smallest one, which can be far smaller.

![Two panels for 129 weights. Left: travel divided by the exchange-rate formula against the smallest gap between two inputs, on log axes. Uniform random inputs rise from about 1 at gaps near 0.03 to more than 100 at gaps below 0.001; inputs from a jittered even grid all sit at 1. Right: travel against the error over the root of the smallest strength; every point is below the green bound.](exchange-rate-cause.png)

**Measured** (200 draws, each with its own inputs, labels and start, 129 weights):

- The travel never exceeded the bound; the largest share of it was 0.91. The control, `error / √129` used as an upper bound, was broken in 169 of 200 draws.
- **The cause of the misses.** Waves up to frequency 64 can hardly tell apart two inputs that are very close. Their two rows of the matrix are nearly equal, and the kernel has one weak pattern. The rank correlation between `travel / formula` and the smallest gap between inputs was -0.76 (predicted at most -0.6).
- On inputs from an even grid jittered by 10% of its spacing, the largest ratio was 1.03. With uniform random inputs it was 456.
- All 44 draws with a ratio above 2 had a gap below `2π / 129`. That prediction passed, but it says little: 193 of all 200 draws have such a gap. The 7 without one had a ratio of at most 1.03.

The link from two close inputs to a weak pattern is **argued**, not a theorem.

**Key takeaway.** A fit is far only when some pattern of the labels is nearly invisible to the features; near-duplicate inputs with different labels are one way to make such a pattern.

## 6. Theorem 3: a budget of movement buys its share of the loss

**In plain words.** If a fit lies at some distance from the start, then for any budget up to that distance there are weights that far from the start where the error has shrunk by the share `budget / distance`.

```lean
theorem budget_of_travel_buys_its_share_of_the_loss
    (end_weights_fit : predict end_weights = labels)
    (end_is_not_start : end_weights ≠ start_weights)            -- so the distance to the fit is not zero
    {budget : ℝ}
    (budget_nonneg : 0 ≤ budget)
    (budget_le_distance_to_fit : budget ≤ ‖end_weights - start_weights‖) :
    let distance_to_fit   := ‖end_weights - start_weights‖
    let fraction_removed  := budget / distance_to_fit           -- the share of the path that the budget pays for
    let residual_at_start := ‖GET_RESIDUAL predict labels start_weights‖
    ∃ weights : Weights,
      let distance_moved := ‖weights - start_weights‖
      let residual_here  := ‖GET_RESIDUAL predict labels weights‖
      let spends_the_budget := distance_moved = budget
      let residual_has_shrunk :=
        residual_here = (1 - fraction_removed) * residual_at_start
      spends_the_budget ∧ residual_has_shrunk := by
```

*Read aloud:* spend a tenth of the distance to a fit and a tenth of the error is gone.

**Why it is true.** Walk the straight line towards the fit and stop when the budget is spent. Section 9 says how much error is left there.

![Share of the error left against distance moved, on a log scale, for nested models of 21, 25, 65, 129 and 513 weights. Each model has a curve from the theorem with measured dots on it. The curves of bigger models fall at far smaller distances: the travel is 7730 at 21 weights and 0.263 at 513.](budget-buys-share.png)

**Measured** (one seed of the nested model of Section 11, 11 budgets per size): the distance moved equals the budget within `1.6e-16`, and the error left equals `1 - budget / travel` of the start within `2.6e-12`. The control spends the whole travel in a random direction: at least all of the error is still there (the smallest share left was 1.01).

**Key takeaway.** The nearer the fit, the more error a fixed amount of movement removes. It takes the right direction: the theorem says such weights exist, not that any move of that length does it.

## 7. Theorem 4: the exchange rate

**In plain words.** With tight features, the travel is exactly the size of the error divided by `√squared_length`, from any start.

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

*Read aloud:* the error and the travel are one quantity in two units, and the root of the squared length is the rate between them.

**Why it is true.** Moving the weights along the pull-back of the error reaches a fit, and that move has exactly this length. No fit can be nearer, because with tight features a step changes the outputs by at most `√squared_length` times its length.

With orthonormal features (`squared_length = 1`) the travel equals the error (`travel_equals_residual_for_orthonormal_features`).

![Measured travel against the formula on log axes. Purple dots for 150 tight examples lie on the green diagonal. Grey crosses for examples that are not tight scatter around it, mostly above.](exchange-rate-tight.png)

**Measured**: three random tight examples match the formula within `1e-10`, and 150 more within `5.6e-16` relative. The control, features that are not tight, gives 3.49 against 3.74 in one fixed case, and ratios from 0.93 to 2.19 over 150 draws.

**Key takeaway.** For tight features, more squared length means a proportionally nearer fit, at the rate of its square root.

## 8. Theorem 5: more weights never move the fit away

**In plain words.** Keep the old weights and features as they are. Add new features whose weights start at zero. If the old model had a fit, the nearest fit of the bigger model is no further than before.

```lean
theorem more_weights_never_move_the_fit_away
    (extra_predict : LinearPredictor ExtraWeights Outputs)
    (some_weights_fit : ∃ weights, predict weights = labels) :  -- otherwise there is no nearest fit to speak of
    let bigger_predict := predict.coprod extra_predict          -- the outputs of the old and the new weights, added
    let bigger_start   := (start_weights, (0 : ExtraWeights))   -- the new weights start at zero
    let travel_of_bigger_model :=
      GET_TRAVEL bigger_predict labels bigger_start
    let travel_of_smaller_model :=
      GET_TRAVEL predict labels start_weights
    travel_of_bigger_model ≤ travel_of_smaller_model := by
```

*Read aloud:* the bigger model's travel is at most the smaller model's.

**Why it is true.** Every fit of the small model is also a fit of the big one at the same distance: leave the new weights at zero.

![Three panels for the nested model against the number of weights, 40 seeds in grey and the median in colour. The loss at the start is the same at every size, median 1.01. The travel falls from a median of 1290 at 21 weights to 0.198 at 1025 and joins the dashed line of the exchange rate. The gradient-descent steps fall from about 2.5 hundred million to 2.](nested-growth.png)

**Measured**: the travel rose in none of 280 size steps of the Fourier model (40 seeds, 8 sizes) and in none of 800 random Gaussian trials. Both controls failed, as they should. A fresh bigger model, not containing the small one, travelled further in 347 of 800 trials. New weights with a random start instead of zero travelled further in 304 of 800.

**Key takeaway.** The guarantee needs both conditions: the old features stay, and the new weights start at zero. It says "never further", not "nearer".

## 9. Theorem 6: on the straight path to a fit, the error shrinks in proportion

**In plain words.** A fraction of the way along the straight line from the start to a fit, that fraction of the error is gone.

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

*Read aloud:* what is left is `1 - fraction` of what you started with.

**Why it is true.** The model is linear, so its outputs move in step with its weights.

![Size of the residual against the fraction of the path, measured dots on a straight green line from about 31 down to zero.](straight-path.png)

**Measured** (a random 20 by 25 problem, 31 fractions up to 1.5): every entry of the residual matches within `6.5e-14`. A point off the path misses by 2.81.

**Key takeaway.** Every model walks the same loss curve; only the length of the walk differs.

## 10. Theorem 7: training changes the slope by at most travel times feature slope

**In plain words.** Let the model's answer be the weights times the features of the input, and let the features change by at most `feature_slope` per unit of input. Then training changes the difference between the answers at two inputs by at most `travel × feature_slope × distance`. So a model that starts at zero ends with a slope of at most `travel × feature_slope`.

```lean
theorem training_changes_the_slope_by_at_most_the_travel_times_the_slope_of_the_features
    {Inputs FeatureSpace : Type*} [PseudoMetricSpace Inputs]
    [NormedAddCommGroup FeatureSpace] [InnerProductSpace ℝ FeatureSpace]
    {features : Inputs → FeatureSpace} {feature_slope : NNReal}
    (the_features_have_bounded_slope : LipschitzWith feature_slope features)
    (start_weights end_weights : FeatureSpace)
    (input other_input : Inputs) :
    let get_answer := fun (weights : FeatureSpace) (an_input : Inputs) =>
      inner ℝ weights (features an_input)
    let travel := ‖end_weights - start_weights‖
    let change_after := get_answer end_weights input - get_answer end_weights other_input
    let change_before :=
      get_answer start_weights input - get_answer start_weights other_input
    |change_after - change_before|
      ≤ travel * (feature_slope * dist input other_input) := by
```

*Read aloud:* a short trip in weight space cannot make a model much steeper.

**Why it is true.** The change is the inner product of the move of the weights with the difference of the two feature vectors. An inner product is at most the product of the two lengths (the Cauchy-Schwarz inequality).

![Slope of the fitted curve and the bound against the number of weights, on log axes. The measured median stays under the dashed bound at every size; both fall until about 65 to 129 weights and then rise. A dotted control line, using the feature slope of the 21-weight model, lies far below the measured slopes at large sizes.](slope-under-travel.png)

**Measured** (nested models started at zero, 40 seeds, 8 sizes): the fitted curve was never steeper than the bound, and came as close as 0.996 of it. The same held for the change of the curve from a random start.

| weights | travel | feature slope | bound | slope of the fit |
|---|---|---|---|---|
| 21 | 1 290 | 27.7 | 35 805 | 18 735 |
| 65 | 1.45 | 151 | 219 | 190 |
| 129 | 0.58 | 423 | 246 | 135 |
| 1 025 | 0.140 | 9 473 | 1 324 | 483 |

(medians)

- Control (a): with the 21-weight feature slope used at every size, the bound broke in 233 of 320 runs.
- Control (b): the theorem bounds the change from the start. A model whose start already nearly fitted the labels was steeper than `travel × feature_slope` in 40 of 40 seeds.
- A check that **failed**: a move along the derivative of the features should reach the bound within `1e-6`. It reached 0.999966. The slope was measured on a grid, which can only come out low (**argued**); the threshold is left as written.

### Some move attains the bound

The bound of this theorem cannot be improved without knowing more about the
move: a move in the right direction reaches it.

```lean
theorem some_move_changes_the_answer_difference_by_the_travel_times_the_feature_gap
    {Inputs FeatureSpace : Type*}
    [NormedAddCommGroup FeatureSpace] [InnerProductSpace ℝ FeatureSpace]
    (features : Inputs → FeatureSpace)
    (start_weights : FeatureSpace)
    (input other_input : Inputs)
    (the_features_differ : features input ≠ features other_input)
    {travel : ℝ}
    (travel_nonneg : 0 ≤ travel) :
    let get_answer := fun (weights : FeatureSpace) (an_input : Inputs) =>
      inner ℝ weights (features an_input)
    let feature_gap := features input - features other_input
    let end_weights := start_weights + (travel / ‖feature_gap‖) • feature_gap
    let change_after := get_answer end_weights input - get_answer end_weights other_input
    let change_before :=
      get_answer start_weights input - get_answer start_weights other_input
    ‖end_weights - start_weights‖ = travel
      ∧ change_after - change_before = travel * ‖feature_gap‖ := by
```

*Read aloud:* move the weights a given distance along the difference of two
feature vectors, and the difference of the two answers changes by exactly the
distance moved times the distance between the features (**proved**).

```lean
theorem some_move_changes_the_slope_by_the_travel_times_the_slope_of_the_features
    {FeatureSpace : Type*}
    [NormedAddCommGroup FeatureSpace] [InnerProductSpace ℝ FeatureSpace]
    (features : ℝ → FeatureSpace)
    (start_weights : FeatureSpace)
    {input : ℝ}
    {feature_derivative : FeatureSpace}
    (the_features_have_a_derivative : HasDerivAt features feature_derivative input)
    (the_derivative_is_not_zero : feature_derivative ≠ 0)
    {travel : ℝ}
    (travel_nonneg : 0 ≤ travel) :
    let end_weights :=
      start_weights + (travel / ‖feature_derivative‖) • feature_derivative
    let change := fun an_input =>
      inner ℝ end_weights (features an_input)
        - inner ℝ start_weights (features an_input)
    ‖end_weights - start_weights‖ = travel
      ∧ HasDerivAt change (travel * ‖feature_derivative‖) input := by
```

*Read aloud:* move along the derivative of the features, and the slope of the
answer at that input changes by exactly the travel times the slope of the
features (**proved**, one input number). It is an equality of the slope at one
input. The curve's slope at other inputs may be larger or smaller.

**Key takeaway.** A short travel caps the slope, but a bigger model's features may be steeper. Here the slope of the fit falls up to 129 weights and rises after it, so "bigger is smoother" does **not** follow.

## 11. The experiment

### What the experiment shows

20 inputs drawn uniformly from `[0, 2π]`, standard normal labels. The features are a constant and `√2 sin(k x)`, `√2 cos(k x)`. The loss is `0.5 × mean(residual²)`. Steps are full-batch gradient descent at one over the largest curvature, down to loss 0.001, counted exactly from the singular values (equal to real gradient descent at 65, 129 and 513 weights). Everything is a median of 40 seeds.

**The nested model**, the one of Theorem 5. A 21-weight model with a random start; each bigger model keeps it and adds features whose weights start at zero.

| weights | loss at start | travel | error / √weights | steps |
|---|---|---|---|---|
| 21 | 1.01 | 1 290 | 1.39 | 245 592 396 |
| 25 | 1.01 | 86.4 | 1.27 | 720 095 |
| 33 | 1.01 | 13.9 | 1.11 | 29 104 |
| 65 | 1.01 | 1.52 | 0.789 | 372 |
| 129 | 1.01 | 0.694 | 0.560 | 34 |
| 257 | 1.01 | 0.425 | 0.397 | 8 |
| 513 | 1.01 | 0.290 | 0.281 | 3.5 |
| 1 025 | 1.01 | 0.198 | 0.199 | 2 |

The loss at the start is the same in every row because the new weights are zero. That is how the model is built, so it is not evidence.

- **Travel approaches the formula** of Theorem 4: the median ratio of the two is 1.13 at 129, 1.003 at 513.
- **The rate of the fall: prediction failed.** The slope of log travel against log size over 129 to 1 025 weights was predicted to be between -0.6 and -0.45. It was -0.6002, just outside. The travel at 129 is still above the formula, which steepens the line.
- **Steps grow as the square of the travel**, roughly. The reason is **argued**: if one weak pattern dominates, travel is about one over the root of its strength and steps about one over the strength. Across the sizes with at least 30 steps the exponent was 2.04. Across 200 draws it was 1.90 at 21 weights (196 draws finished within `10¹⁸` steps) and 1.96 at 25. All three were predicted. With a handful of steps no power law was predicted. No theorem gives this power of the travel; the theorem below bounds the steps by the strengths.

![Gradient-descent steps against travel on log axes. Draws at 21 and 25 weights and the medians by size follow a dashed line of slope 2 over many powers of ten; some draws lie well below it.](steps-against-travel.png)

**A new random start at every size.** This is a second experiment, not nested, so Theorem 5 says nothing about it. The start weights are drawn with variance `1 / weights`, which keeps the spread of the output the same at every size. It checks that the start loss is level.

| weights | loss at start | travel | steps | largest travel / formula |
|---|---|---|---|---|
| 9 | 0.91 | no fit | never | |
| 21 | 1.01 | 1 290 | 245 592 396 | 10 767 206 |
| 25 | 1.02 | 86.4 | 720 133 | 188 251 |
| 65 | 0.89 | 1.54 | 387 | 178 |
| 129 | 0.89 | 0.696 | 42 | 34 |
| 513 | 0.92 | 0.272 | 4 | 8.5 |

The median start loss lies between 0.89 and 1.02 (predicted: between 0.8 and 1.2). The reason it is level is in [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md): models whose outputs have the same distribution at each input have the same expected loss (`equal_marginals_give_equal_expected_loss`). That the outputs here have the same distribution at every size is **argued**.

![Three panels for a new random start at every size: the median start loss stays near 1, while the median travel and steps fall with the number of weights; 40 seeds in grey.](travel-sweep.png)

Just enough weights to fit (21 for 20 points) is by far the worst. The chapter [The kernel](../the-kernel/README.md#double-descent) comes back to it.

That a very wide network also finds its fit close to where it starts is the known lazy-training picture (**recollected** [@jacot2018ntk; @du2019gradient; @chizat2019lazy]).

### How many steps the strengths allow

```lean
theorem the_number_of_steps_to_a_tolerance_is_bounded_above_and_below_by_the_strengths
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    {floor learning_rate tolerance : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (below_half_the_edge : learning_rate * ‖predict‖ ^ 2 < 1)
    (floor_is_under_the_edge : learning_rate * floor ≤ 1)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (tolerance_pos : 0 < tolerance)
    (weights : Weights)
    (there_is_an_error :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights ≠ 0)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let start_error := GET_RESIDUAL linear_predict labels weights
    let error := GET_RESIDUAL linear_predict labels
      ((TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights)
    let needed := Real.log (‖start_error‖ / tolerance)
    (needed ≤ step_count * (learning_rate * floor) → ‖error‖ ≤ tolerance)
      ∧ (‖error‖ ≤ tolerance →
          needed ≤ step_count * -Real.log (1 - learning_rate * ‖predict‖ ^ 2)) := by
```

*Read aloud:* with a rate at most half the edge, `log(start error / tolerance)`
divided by `rate × floor` steps are enough, and no run reaches the tolerance in
fewer than that logarithm divided by `−log(1 − rate × ‖predict‖²)` steps
(**proved**). The floor is the smallest strength and `‖predict‖²` the largest.

**Why it is true.** Each step multiplies the error by at least
`1 − rate × ‖predict‖²` and at most `1 − rate × floor`
(`the_error_after_any_number_of_steps_lies_between_two_powers`). Take
logarithms. When the two strengths are far apart, the two numbers are far apart
too: the number of steps then depends on how much of the error lies along the
weak patterns.

## 12. What to do with it

- Do not expect a bigger model to start with a lower loss (**proved** for models with the same output distribution; **measured** here). Judge size by what happens after some training.
- To make a model bigger without making its fit further, keep the old features and start the new weights at zero (**proved**, for a model linear in its weights).
- Do not stop at just enough weights to fit (**measured**: median travel 1 290 at 21 weights and 86 at 25, for 20 points).
- If training crawls, look for inputs that are nearly the same to your features but carry different labels (**measured** at 129 Fourier weights; the reason is **argued**).
- Do not read a short travel as a smooth model. Multiply it by the slope of the features before you conclude anything (**proved** as an upper bound).

## 13. How this meets the squiggly line

The conjecture says a squigglier curve passes nearer to the data. In weight space the same word, near, has an exact form for a linear model: the travel. It falls as weights are added, and Theorem 7 gives the price in slope. A short trip multiplied by steep features can still make a steep curve.

## 14. The variants

### The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are: the distance is squeezed, the average nearest distance vanishes, the loss is flat, and a small warp fits any target. The table says what this page has for each, for a model that is linear in its weights, made bigger by adding weights. The rows after the first four are questions the theorem does not ask. **n/a** means the question cannot be asked of this model.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | For the Fourier model, at any weights: it repeats with period `2 × PI`, so for a data point whose label is one of its values, the nearest distance is at least the vertical error over `√(1 + (squeeze × slope limit)²)` and at most the period over the squeeze (`a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` and `a_curve_that_repeats_takes_each_of_its_values_within_one_period`, [`SqueezedColumn.lean`](../../the-squiggly-line-theorem/any-function/SqueezedColumn.lean)). The squeeze multiplies the input. Other fixed features need not repeat. |
| Vanishes | open | Not measured on this page. The note [Fourier parameters](../../details-travel/fourier-parameters/README.md#what-happens-as-parameters-are-added) measures it for a related sweep. |
| Flat | proved | for a random weight on a sine and on a cosine at each frequency, with mean zero, no correlation and one variance for the two, the average squared miss is `label² + total variance` at every input (`average_squared_miss_of_random_sine_and_cosine_pairs_is_the_same_at_every_input`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). **Measured**: median start loss 0.89 to 1.02 from 9 to 513 weights with a new start at every size ([what the experiment shows](#what-the-experiment-shows)). |
| Warp | open | The page moves the weights, not the input. |
| Learns faster | measured | Median steps fall from 245 592 396 at 21 weights to 2 at 1 025. The travel side is proved: `more_weights_never_move_the_fit_away` (Section 8), `budget_of_travel_buys_its_share_of_the_loss` (Section 6). No theorem links steps to travel. |
| Double descent | measured | The travel side only: 21 weights for 20 points is the worst. No error on new inputs is computed here. `weaker_direction_needs_at_least_as_much_travel` is on the page [double descent](../../connection-to-double-descent/double-descent/README.md). |
| Robustness | proved | An upper bound on the slope, `travel × feature_slope`, from a start at zero (Section 10). It does not say that bigger models are more robust: measured, the slope rises again past 129 weights. |
| Spectral bias | proved | One gradient step multiplies the error along a pattern by `1 - learning_rate × strength` (`one_step_shrinks_one_direction`, [The kernel](../the-kernel/README.md#one-direction-at-a-time)). |
| Benign overfitting | open | The labels are random and the fit is exact. Error on new inputs is not measured. |
| Depth separation | n/a | One layer of fixed features. Asked of [a deep network in its kernel regime](../a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page). |
| Skip and norm | n/a | No stack of layers. Asked of [the same page](../a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page). |
| Weight decay | proved | The model is linear in its weights over fixed features, so with a decay on the weights less decay gives a longer fit and a loss at least as flat (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). No run with weight decay is measured here. |
| Flat minima | proved | The model is linear in its weights, and the curvature of its loss along a move is `‖predict move‖² + decay × ‖move‖²`. Less decay is flatter and farther (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). A rescaling of the weights changes the curvature and no output, so the units of the weights have to be fixed first (`flatter_is_farther`). |
| Pruning | proved | Dropping weights that sit at zero never brings the fit nearer (Section 8, read backwards); with tight features it moves the fit farther by a known factor (Section 4). The cost on new inputs is not measured. |
| Forgetting | proved | A gradient step on a second set of points changes the errors on the first only through the kernel between the two (`forgetting_goes_through_the_cross_kernel`, [pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)). Not measured here. |
| Edge of stability | proved | The threshold only, and not measured on this page. For the same model the error along a pattern shrinks exactly when the learning rate is below `2 / strength` (`stable_exactly_below_two_over_strength`; [The kernel](../the-kernel/README.md#one-direction-at-a-time)). Every run here uses one step size, one over the largest curvature, which is below it. |
| Same kernel | proved | Two models with the same invertible kernel and the same start error are equally far from their fits (`same_kernel_gives_same_travel`), and with the same kernel they go through the same errors (`same_kernel_gives_same_training_path`, [The kernel](../the-kernel/README.md#same-kernel-same-learner)). |

## 15. What is not shown

- **A strict fall for real features.** Theorem 1 needs tight features. Theorem 5 gives only "never further", which cannot be made strict in general: new features at right angles to every error leave the travel as it was. A condition on the new features that is weaker than tightness is missing. That the Fourier model comes close to tight is **measured**.
- **The rate of the fall.** No theorem gives it, and the predicted range for the exponent was missed. What stands in the way: at random inputs a rate needs bounds on the strengths of a random Fourier matrix as weights are added, and the book has no concentration bound of that kind (**argued**).
- **Steps.** The bounds are from the smallest and largest strength (Section 11), not from the travel, and they are far apart when the strengths are. No theorem gives the square of the travel: it holds only when one weak pattern carries the error, which is not stated as a hypothesis anywhere here.
- **The cause of the large ratios.** That close inputs give a weak pattern is **argued** and measured at one size. What stands in the way of a theorem for the ratio: two close inputs with different labels force a long travel, but the ratios are over random labels, and a statement about them needs the chance that the labels have a large share along the weak pattern. That step has not been written.
- **Networks that learn their features.** Then the travel is not a straight line and none of this applies as stated (**open**). What stands in the way: the weights that fit are then no longer a flat set, so there is no formula for the nearest one, and the features move on the way there.
- **Losses other than squared error**, for the straight path and the step counts (**open** here). What stands in the way: the step counts use that one gradient step multiplies the error by a fixed matrix, which is special to the squared loss. On the straight path the outputs still move in step with the weights, so what is missing there is only the statement of how far each loss falls.

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/why-networks-obey-it/travel/travel.ipynb
```

It needs NumPy, SciPy, Matplotlib and seaborn, runs on a CPU in about a minute, and writes `travel_results.json` and the figures. 35 checks ran: 33 passed and 2 failed (Sections 10 and 11).

## Check yourself

1. You are 30% of the way along the straight path to a fit. How much of the error is left?
2. The features are tight with `squared_length = 25` and the error at the start has size 2. What is the travel?
3. You add tight features of squared length 75 to that model, with their weights at zero. What is the travel now?
4. A colleague says: "The bigger model trains faster because it starts with a lower loss." What do you answer?

**Answers.** (1) 70%, a share of the error at the start. (2) `2 / √25 = 0.4`, a distance in the space of the weights (the 2 is the size of the error, in output units, and 25 is a squared feature length). (3) The squared lengths add to 100, so the travel is `2 / √100 = 0.2`. (4) It does not start lower. A fit is nearer in weight space.

## Key takeaways

- Adding weights at zero never moves the nearest fit further away (**proved**).
- With tight features the travel is the error over `√squared_length` (**proved**).
- The fit is far only when the kernel is weak somewhere (**proved** as an upper bound).
- Steps went roughly as the square of the travel (**measured**).
- Travel caps the slope only after you multiply by the slope of the features (**proved**).

## Our contributions

No new theorem is claimed here: the results are linear least squares, with a measured sweep and one failed prediction.

- **Negative result.** The prediction that the slope of log travel against log size, over 129 to 1 025 weights, lies between −0.6 and −0.45. It was −0.6002. **failed**.
- **New measurement.** In nested Fourier models on 20 points with random labels, the median travel fell from 1 290 at 21 weights to 0.198 at 1 025 (40 seeds). **measured**.
- **New proof in Lean.** Two facts of linear least squares: features added with zero weights never move the nearest fit farther away, and the change of slope in training is at most the distance moved times the slope of the features. The proofs checked by Lean (`more_weights_never_move_the_fit_away`, `training_changes_the_slope_by_at_most_the_travel_times_the_slope_of_the_features`) were written for this book. **proved**.
- **New proof in Lean.** A stronger tight kernel gives a strictly shorter trip, the number of
  gradient steps lies between two numbers made from the smallest and largest strength, and
  some move attains the bound on the change of slope
  (`the_number_of_steps_to_a_tolerance_is_bounded_above_and_below_by_the_strengths`).
  **proved**.
- **Known.** Linear convergence of gradient descent on least squares at a rate set by the
  smallest and largest eigenvalue of the kernel, and the equality case of the
  Cauchy-Schwarz inequality.
- **Known.** The minimum norm solution of linear regression, whose distance from the start the page calls travel.
- **Known.** Lazy training: a very wide network fits close to where it starts (Jacot and others 2018; Du and others 2019 [@du2019gradient]; Chizat and others 2019).

## Bibliography

- [@jacot2018ntk]
- [@du2019gradient]
- [@chizat2019lazy]

Previous: [New inputs](../../a-map/new-inputs/README.md) · Next: [The kernel](../the-kernel/README.md)
