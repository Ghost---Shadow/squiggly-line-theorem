# Mode connectivity: when two fits are joined by a straight line

**Proofs:** [`ShuffledUnits.lean`](ShuffledUnits.lean), [`ModeConnectivity.lean`](../../connection-to-ensembles-and-diffusion/averaging/ModeConnectivity.lean).
**Experiments:** [`mode_connectivity.ipynb`](mode_connectivity.ipynb), with the predictions written before the run in [`PREDICTIONS-mode-connectivity.md`](PREDICTIONS-mode-connectivity.md), and [`hill_with_activation.ipynb`](hill_with_activation.ipynb), with [its own predictions](PREDICTIONS-mode-connectivity-followup.md).
**In the repository:** the chapter [The landscape](../the-landscape/README.md) has the short account; this page has the hill between two wide fits, what shuffling the hidden units does, and a curved path with no hill.

> **Why it matters.** Whether two fits are joined depends on how the hidden units are matched. This page
> shows the hill and the ways round it.
>
> **Where it fits.** The full page behind [The landscape: connected fits and collapsed
> classes](../the-landscape/README.md). [Neural collapse: why the classes end up on a
> simplex](../neural-collapse/README.md) is next.

> Train the same network twice from different starts. Both sets of weights fit. Walk in a
> straight line from one to the other, and the loss usually rises on the way: there is a
> hill between them. It is reported that a curved path avoids the hill, and that after
> relabelling the hidden units of one network even the straight line has none.
>
> In the smallest models all of this is exact. A model that is linear in its weights has
> no hill at all. As soon as two layers of weights multiply there is one, and its height
> is an inner product of how much the two fits differ in each layer. A network and the
> same network with its hidden units shuffled are one function, and the hill between them
> is a quarter of the squared distance between the two ways of writing it; line the units
> up and nothing is left. With two hidden units or more any two fits are joined by a path
> on which every point fits, and with one hidden unit a fit and its mirror image are not.
> With an activation the hill has a second part, how far the activation bends, and both
> parts are bounded by how far the inner weights of the two networks differ.
> >
> In a trained network (MNIST, one hidden layer, one seed) the hill between two separate
> runs was 0.29 to 0.40 in training loss. Lining the units up left 8% to 13% of it, and
> two runs from the same start had none. One prediction **failed**: the lined-up hill
> did not halve between the widths 32 and 512. With five pairs of runs the median did
> halve there, and the hill rose again beyond: at width 2 048 it was back at its height
> for width 32.

**How to read this page.** Section 1 is the idea in one picture. Section 2 fixes the
notation, with the standard names beside the book's words, and the models as pseudocode.
Section 3 is an example you can do by hand. Sections 4 to 9 are the theorems, the one
with the most in it first: the hill between two wide fits, shuffled units, curved paths
with no hill, no hill for a model linear in its weights, the smallest hill, and the hill of
a network with an activation. Section 10 is what trained networks do, and Section 11 is
what to do with it.

**Prerequisites.** **You need:** the chapter [The landscape](../the-landscape/README.md), and for
Section 7 the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

## 1. The idea in one picture

The reports are these (all **recollected**). Two trained networks can be joined by a
curved path along which the loss stays low (Garipov et al. 2018 [@garipov2018loss];
Draxler et al. 2018 [@draxler2018essentially]). For networks that are wide enough the
set of low-loss weights is connected (Freeman and Bruna 2017 [@freeman2017topology]).
After the hidden units of one network are relabelled to match the other, the straight
line has almost no hill either; that this always works for wide networks is a conjecture
(Entezari et al. 2022 [@entezari2022role]; Ainsworth et al. 2023, "Git Re-Basin"
[@ainsworth2023git]). Two runs that share their start, or the first part of training,
are joined by a straight line (Frankle et al. 2020 [@frankle2020linear]).

The smallest model with two layers has two weights, and its output is their product,
`outer × inner`. Its fits of the target 1 are the curve `outer × inner = 1`, which has
two branches. Between `(1, 1)` and its mirror image `(−1, −1)` the straight line passes
through `(0, 0)`, where the output is 0: the whole target is lost. Both end points are
the same function.

![Two panels. Left: the plane of the two weights with the two branches of the curve outer times inner equals 1. A straight line from (1, 1) to (-1, -1) passes through the origin, marked output 0 here. A second straight line joins (2, 0.5) and (0.5, 2) on one branch. Right: the output along each line against the fraction of the way. The first falls from 1 to 0 halfway and returns to 1. The second rises from 1 to 1.56 halfway and returns to 1. A dashed line marks the target 1.](hill-diagram.png)

*A diagram drawn from the formulas by [`mode_connectivity.ipynb`](mode_connectivity.ipynb). Green: the fits of the target 1. Orange: the straight line between a fit and its mirror image, which loses the whole target halfway. Blue: the straight line between two fits on the same branch, which overshoots the target. On neither line is the point halfway a fit.*

## 2. Setting and notation

| The book's word | Standard name | Symbol here | Meaning |
|---|---|---|---|
| a fit | an interpolating solution, a minimum with zero loss | | weights at which the output is the target |
| the line between two settings | linear interpolation of the weights | `(1 − fraction) × first + fraction × second` | every weight blended with the same `fraction` |
| the hill | the loss barrier | `hill` | how far the output, or the loss, on the line is from the blend of its two ends |
| no hill on the straight line | linear mode connectivity | | the loss on the line stays at the level of the ends |
| joined by a curved path | mode connectivity | | some path between the two with a low loss everywhere |
| shuffling the hidden units | a permutation of the hidden units, permutation symmetry | `shuffle` | every unit's incoming and outgoing weights are given to another unit |
| lining the units up | alignment, weight matching, re-basin | | shuffling one network so that its units match the other's |
| the mirror image | the sign-flip symmetry | `(−outer, −inner)` | both layers negated |
| averaging the outputs | an ensemble | | two networks are run and their outputs averaged |
| averaging the weights | weight averaging, a model soup | | one network with the blended weights is run |

The models, as PyTorch-style pseudocode:

```python
def product_model(outer, inner):              # two weights multiplied
    return outer * inner

def wide_product_model(outer, inner):         # many hidden units, no activation
    return (outer * inner).sum()              # the inner product of the two layers

def network(outer, inner, x, activation):     # one hidden layer
    return (outer * activation(inner * x)).sum()

def on_the_line(first, second, fraction):     # every weight, the same fraction
    return (1 - fraction) * first + fraction * second

def shuffle_units(outer, inner, shuffle):     # the same function, written another way
    return outer[shuffle], inner[shuffle]
```

## 3. An example you can do by hand

**One hidden unit.** The target is 1. The fits `(1, 1)` and `(−1, −1)` differ by 2 in
each weight, so halfway the hill is `½ × ½ × 2 × 2 = 1`: the output is `1 − 1 = 0`. The
fits `(2, 0.5)` and `(0.5, 2)` differ by `1.5` and by `−1.5`, so halfway the hill is
`½ × ½ × 1.5 × (−1.5) = −0.5625`: the output is `1.5625`, above the target. Either way
the point halfway does not fit.

**Two hidden units.** Let both layers be `(1, 0)`. The output is `1 × 1 + 0 × 0 = 1`.
Shuffle the two units: both layers are `(0, 1)`, and the output is again 1. It is the
same function. Halfway along the straight line both layers are `(0.5, 0.5)` and the
output is `0.25 + 0.25 = 0.5`. The squared distance between `(1, 0)` and `(0, 1)` is 2,
and `1 − 2 / 4 = 0.5`.

- **Line the units up.** Undo the shuffle of the second network. Both are `(1, 0)`, and
  there is no line to walk.
- **Go round.** Turn both layers by the same angle: both are `(cos angle, sin angle)`,
  and the output is `cos² + sin² = 1` at every angle. A quarter turn reaches the shuffled
  copy `(0, 1)` and a half turn reaches the mirror image `(−1, 0)`, and no point on the
  way has lost anything.

## 4. Theorem 1: the hill between two wide fits is an inner product

The model has many hidden units and no activation, so its output is the inner product of
the outer weights with the inner weights.

```lean
theorem the_hill_between_two_wide_fits_is_an_inner_product
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    {first_outer first_inner second_outer second_inner : Weights}
    {target : ℝ}
    (first_fits : inner ℝ first_outer first_inner = target)
    (second_fits : inner ℝ second_outer second_inner = target)
    (fraction : ℝ) :
    let blended_outer := (1 - fraction) • first_outer + fraction • second_outer
    let blended_inner := (1 - fraction) • first_inner + fraction • second_inner
    let output := inner ℝ blended_outer blended_inner
    let hill :=
      fraction * (1 - fraction)
        * inner ℝ (first_outer - second_outer) (first_inner - second_inner)  -- largest halfway along, zero at both fits
    output = target - hill := by
```

*Read aloud:* take two fits of the same target. A fraction of the way along the straight
line between them, the output is the target minus
`fraction × (1 − fraction)` times one number: the inner product of the difference of the
two outer layers with the difference of the two inner layers.

**What it says.** The hill is largest halfway and zero at both ends. It is zero all the
way when the two differences are at right angles, and in particular when the two fits
agree in one of the layers. It can have either sign: the output on the line can fall
short of the target or overshoot it, and the loss rises in both cases. The hill is a
product of two differences, and a product appears only because weights multiply. With one
hidden unit this is the formula of Section 8.

**Why it is true.** Multiply out the inner product of the two blends. The terms with one
weight from each network are what the inner product of the differences collects, and the
two fits turn everything else into the target (**proved**).

![Two scatter plots. Left: the measured hill halfway between two wide fits against the formula, on axes that are logarithmic in both directions away from zero; the blue points lie on the line of equality and the grey control points, drawn against the product of the two lengths, are scattered off it. Right: the fall of the output halfway to a shuffled copy against a quarter of the squared distance; the points lie on the line of equality from 0 to 53, none below zero.](wide-hill.png)

***Measured** by the sections C3 and C5 of [`mode_connectivity.ipynb`](mode_connectivity.ipynb). Left: 10 000 pairs of fits with 2 to 50 hidden units; blue is the hill halfway against a quarter of the inner product of the two differences (the gap is under 1e-12 of the target plus the hill), and grey is the control, the same against the product of the two lengths, which is off in every draw. Right: 1 000 balanced fits and their shuffled copies (Theorem 2); the fall of the output is a quarter of the squared distance to 5e-16, and it is never negative.*

## 5. Theorem 2: a shuffled copy is the same function, and the hill to it is a quarter of the squared distance

```lean
theorem shuffling_the_hidden_units_keeps_the_function
    {Units : Type*} [Fintype Units]
    (activation : ℝ → ℝ)
    (outer inner : Units → ℝ)
    (shuffle : Equiv.Perm Units)
    (input : ℝ) :
    let shuffled_outer := fun unit => outer (shuffle unit)
    let shuffled_inner := fun unit => inner (shuffle unit)
    GET_NETWORK_OUTPUT activation shuffled_outer shuffled_inner input
      = GET_NETWORK_OUTPUT activation outer inner input := by
```

*Read aloud:* give every hidden unit's outer and inner weight to another unit, by any
shuffle. The output of the network is the same at every input, for every activation.

```lean
theorem halfway_to_a_shuffled_copy_the_output_falls_by_a_quarter_of_the_squared_distance
    {Units : Type*} [Fintype Units]
    (weights : Units → ℝ)
    (shuffle : Equiv.Perm Units) :
    let target := ∑ unit, weights unit * weights unit
    let output_halfway :=
      ∑ unit, ((weights unit + weights (shuffle unit)) / 2)
        * ((weights unit + weights (shuffle unit)) / 2)       -- both layers, halfway between the two networks
    let squared_distance := ∑ unit, (weights unit - weights (shuffle unit)) ^ 2
    output_halfway = target - squared_distance / 4 := by
```

*Read aloud:* let both layers hold the same weights, and let the second network be the
first with its units shuffled. Halfway along the straight line between them, the output
is the target minus a quarter of the squared distance between the weights and their
shuffled copy.

**What it says.** The two networks are one function written in two ways, and the hill
between them measures only how far apart the two ways of writing are. It is never
negative, and it is zero only when the shuffle moved no weight to a place with a
different value. `lining_the_units_up_gives_back_the_same_weights` is the other half:
undo the shuffle, and the second network has the weights of the first (**proved**). So
for a shuffled copy, lining the units up removes the whole hill. For two networks that
were trained separately it can remove only the part of the hill that comes from the
order of the units; whether that is all of it is the conjecture, and it is **open**.

**Why it is true.** A sum over all the units does not change when its terms are taken in
another order. For the hill, complete the square unit by unit.

![The output of a network with 8 hidden tanh units against the input from -3 to 3, a falling curve. Markers for the same network with both layers shuffled lie on the curve. A dashed grey curve for the control, with only the inner weights shuffled, is a different function.](shuffled-units.png)

***Measured** by the section C4 of [`mode_connectivity.ipynb`](mode_connectivity.ipynb). Purple: one network with 8 hidden units. Blue markers: the same network with its units shuffled, which agrees to 1.5e-14 of the largest output over 1 000 networks with tanh or ReLU. Grey: the control, with the inner weights shuffled and the outer ones left in place, which is another function. The control was written to fail in 99% of the networks and fails in all 1 000. In the first run it failed in 98.4%, because 16 of the 1 000 random orders moved no unit; an order that moves no unit is now drawn again, with the threshold unchanged.*

## 6. Theorem 3: with two hidden units or more there is a way round, and with one there is none

```lean
theorem turning_both_layers_keeps_the_output
    (first_outer second_outer first_inner second_inner angle : ℝ) :
    let turned_first_outer := Real.cos angle * first_outer - Real.sin angle * second_outer
    let turned_second_outer := Real.sin angle * first_outer + Real.cos angle * second_outer
    let turned_first_inner := Real.cos angle * first_inner - Real.sin angle * second_inner
    let turned_second_inner := Real.sin angle * first_inner + Real.cos angle * second_inner
    let turned_output :=
      turned_first_outer * turned_first_inner + turned_second_outer * turned_second_inner
    let output := first_outer * first_inner + second_outer * second_inner
    turned_output = output := by
```

*Read aloud:* two hidden units, no activation. Turn the pair of outer weights and the
pair of inner weights by the same angle. The output does not change.

`a_half_turn_is_the_mirror_image` adds that at a half turn every weight is the negative
of where it started (**proved**). So a fit and its mirror image are joined by an arc on
which every point fits. The straight line between the same two points passes through the
point where everything is lost.

The arc turns two units, and it joins a fit to its turned copies only. With any number of
hidden units from two, every pair of fits of the same target is joined:

```lean
theorem any_two_fits_with_two_or_more_hidden_units_are_joined_by_a_path_of_fits
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (two_or_more_units : 1 < Module.rank ℝ Weights)
    (target : ℝ)
    {first second : Weights × Weights}
    (first_fits : first ∈ GET_FITS target)
    (second_fits : second ∈ GET_FITS target) :
    JoinedIn (GET_FITS target) first second := by
```

*Read aloud:* two hidden units or more, no activation. Take any two settings of the weights
that give the target. There is a continuous path from one to the other on which every point
gives the target. `GET_FITS target` is the set of all such settings, and `JoinedIn` says
that a path inside the set joins the two points.

**Why it is true.** Write `sum = (outer + inner) / 2` and `gap = (outer − inner) / 2`. A fit
is `|sum|² − |gap|² = target`. For a positive target, shrink `gap` to nothing and stretch
`sum` so that the equation keeps holding. What is left is `outer = inner` on a sphere of
radius `√target`, and in two or more dimensions any two points of a sphere are joined on it.
A negative target is the same with the sign of `inner` turned, and for the target zero both
layers are shrunk to nothing.

> **Key takeaway.** Without an activation, two hidden units are enough for the fits to be
> one connected piece.

```lean
theorem with_one_hidden_unit_every_path_to_the_mirror_image_loses_the_target
    (outer_path inner_path : ℝ → ℝ)
    (outer_path_is_continuous : Continuous outer_path)
    (starts_positive : 0 < outer_path 0)
    (ends_negative : outer_path 1 < 0) :
    ∃ fraction ∈ Set.Icc (0 : ℝ) 1, outer_path fraction * inner_path fraction = 0 := by
```

*Read aloud:* one hidden unit. On any continuous path that takes the outer weight from a
positive value to a negative one, there is a point where the output is zero.

**What it says.** With one hidden unit the fits of a target that is not zero are two
separate pieces, and a fit cannot reach its mirror image without losing the target. One
more hidden unit joins the pieces. This is the smallest case of the reported fact that
width connects the set of fits ([@freeman2017topology], **recollected**), and of the
curved paths that were found by search ([@garipov2018loss], **recollected**).

**Why it is true.** A turn keeps inner products, because `cos² + sin² = 1`. For one
hidden unit, a continuous quantity that starts positive and ends negative is zero
somewhere (the intermediate value theorem), and where the outer weight is zero the
output is zero.

![Three panels. Left: the plane of the two outer weights with a straight line between a fit and its mirror image through the origin and a half circle between the same two points. Middle: the output against the position on the path; on the straight line it falls from 1.2 to 0 halfway and returns, and on the turned path it stays on the target 1.2. Right: the output along 30 random paths of a network with one hidden unit; every path has a marked point where the outer weight is zero and the output is zero.](curved-path.png)

***Measured** by the sections C6 and C7 of [`mode_connectivity.ipynb`](mode_connectivity.ipynb). Left and middle: two hidden units. Orange: the straight line to the mirror image, which loses the target halfway. Blue: both layers turned by the same angle, which keeps the output to 4e-14 over 1 000 draws and 181 angles. Right: one hidden unit, 30 of 1 000 random paths from a fit to its mirror image; the orange markers are where the outer weight is zero, found on every one of the 1 000 paths, and the output there is under 1e-12.*

## 7. Theorem 4: a model that is linear in its weights has no hill

```lean
theorem no_barrier
    {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let weights_on_path := MOVE_ALONG start_weights end_weights fraction
    let error_on_path   := ‖GET_RESIDUAL predict labels weights_on_path‖
    let start_error     := ‖GET_RESIDUAL predict labels start_weights‖
    let end_error       := ‖GET_RESIDUAL predict labels end_weights‖
    let worse_end_error := max start_error end_error
    error_on_path ≤ worse_end_error := by
```

*Read aloud:* for a model that is linear in its weights, anywhere on the straight line
between two settings of the weights the error is no larger than at the worse of the two
ends.

Two more statements stand under it. `residual_on_the_line_between_two_settings`: the
error on the line is the same blend of the two errors. `line_between_two_fits_is_all_fits`:
every point between two fits is a fit (both **proved**).

**What it says.** For such a model the fits form one flat sheet, and there is one valley.
A network that stays close to where it started behaves like a model that is linear in its
weights (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)), which is a reason to expect
two runs from the same start to have no hill between them (**argued**; Section 10
measures it).

**Why it is true.** The outputs of a linear model blend the way the weights do, so the
errors do. The size of a blend is at most the blend of the sizes, which is at most the
larger one.

![Two panels of the size of the error against the fraction of the way along the line. Left, a model linear in its weights: four curves for random pairs of weights, each staying at or under a faint line at the level of its worse end, and a black line at zero for a pair of fits. Right, the model outer times inner: four pairs of fits whose error is zero at both ends and rises to between 0.12 and 1.13 halfway.](no-hill-linear.png)

***Measured** by the section C1 of [`mode_connectivity.ipynb`](mode_connectivity.ipynb). Left: a model linear in its weights, 40 weights and 12 examples. Each coloured curve is one pair of random weights and the faint line is the error of its worse end; over 1 000 pairs no point rose above it. Black: a pair of fits, where every point on the line fits to 1e-14. Right: the control, two weights multiplied, where the error rises between two fits (in 95.9% of 1 000 pairs it rose above 0.001).*

## 8. Theorem 5: the smallest hill

```lean
theorem two_layer_hill_exactly
    {first_a first_b second_a second_b target : ℝ}
    (first_fits : first_a * first_b = target)
    (second_fits : second_a * second_b = target)
    (fraction : ℝ) :
    let blended_a      := (1 - fraction) * first_a + fraction * second_a
    let blended_b      := (1 - fraction) * first_b + fraction * second_b
    let output         := blended_a * blended_b
    let hill           :=
      fraction * (1 - fraction)
        * ((first_a - second_a) * (first_b - second_b))  -- largest halfway along, zero at both fits
    let expected_output := target - hill
    output = expected_output := by
```

*Read aloud:* two weights multiplied. On the straight line between two fits the output is
off by `fraction × (1 − fraction)` times the product of the two differences.

`mirror_image_is_the_same_function` says that `(−outer, −inner)` computes what
`(outer, inner)` computes, and `halfway_to_the_mirror_image_everything_is_lost` says that
halfway between them the output is zero whatever the target was (both **proved**). The
hill came entirely from writing one function in two ways. This is Theorem 1 with one
hidden unit, and the picture of Section 1.

## 9. Theorem 6: the hill of a network with an activation

Put an activation back. The output is no longer an inner product, and the hill of
Section 4 gets a second part.

```lean
theorem the_hill_of_a_network_with_an_activation_is_a_product_term_minus_a_bending_term
    {Units : Type*} [Fintype Units]
    (activation : ℝ → ℝ)
    (first_outer first_inner second_outer second_inner : Units → ℝ)
    (input fraction : ℝ) :
    let blend := fun (first second : ℝ) => (1 - fraction) * first + fraction * second
    let blended_outer := fun unit => blend (first_outer unit) (second_outer unit)
    let blended_inner := fun unit => blend (first_inner unit) (second_inner unit)
    let output := GET_NETWORK_OUTPUT activation blended_outer blended_inner input
    let blend_of_the_two_outputs :=
      blend (GET_NETWORK_OUTPUT activation first_outer first_inner input)
        (GET_NETWORK_OUTPUT activation second_outer second_inner input)
    let product_term :=
      fraction * (1 - fraction)
        * ∑ unit, (first_outer unit - second_outer unit)
            * (activation (first_inner unit * input) - activation (second_inner unit * input))
    let bending_term :=
      ∑ unit, blended_outer unit
        * (activation (blended_inner unit * input)
            - blend (activation (first_inner unit * input))
                (activation (second_inner unit * input)))   -- zero when the activation is a straight line
    output = blend_of_the_two_outputs - product_term + bending_term := by
```

*Read aloud:* on the straight line between two settings, the output of a network with one
hidden layer is the blend of the two outputs, less the **product term** (the difference of
the outer weights times the difference of the activations), plus the **bending term** (how
far the activation of a blended input is from the blend of the two activations, weighted by
the blended outer weight). When both networks fit, the blend of the two outputs is the
target.

```lean
theorem the_hill_of_a_network_is_at_most_the_slope_limit_times_the_inner_differences
    {Units : Type*} [Fintype Units]
    {activation : ℝ → ℝ} {slope_limit : NNReal}
    (activation_has_the_slope_limit : LipschitzWith slope_limit activation)
    (first_outer first_inner second_outer second_inner : Units → ℝ)
    (input : ℝ) {fraction : ℝ}
    (fraction_nonneg : 0 ≤ fraction)
    (fraction_le_one : fraction ≤ 1) :
    let blend := fun (first second : ℝ) => (1 - fraction) * first + fraction * second
    let blended_outer := fun unit => blend (first_outer unit) (second_outer unit)
    let blended_inner := fun unit => blend (first_inner unit) (second_inner unit)
    let output := GET_NETWORK_OUTPUT activation blended_outer blended_inner input
    let blend_of_the_two_outputs :=
      blend (GET_NETWORK_OUTPUT activation first_outer first_inner input)
        (GET_NETWORK_OUTPUT activation second_outer second_inner input)
    let limit_of_the_hill :=
      fraction * (1 - fraction) * slope_limit * |input|
        * ∑ unit, (|first_outer unit - second_outer unit| + 2 * |blended_outer unit|)
            * |first_inner unit - second_inner unit|
    |output - blend_of_the_two_outputs| ≤ limit_of_the_hill := by
```

*Read aloud:* for an activation that is nowhere steeper than `slope_limit`, the hill is at
most `fraction × (1 − fraction) × slope_limit × |input|` times a sum over the units of how
far the two inner weights are apart, each weighted by the outer weights.

**What it says.** For an activation with a slope limit (tanh, ReLU and sine have the limit
1), the hill is zero when the two inner layers are the same, and small when they are close.
For any activation at all, two networks with the same inner layer have no hill
(`two_networks_with_the_same_inner_layer_have_no_hill`, **proved**). So lining the units up
helps to the extent that it brings the inner weights together. With the identity as the
activation the bending term is zero and the product term is the inner product of Section 4
(**argued**, from the formula).

**Why it is true.** The outer layer enters the output in a straight line and the inner layer
goes through the activation. The blended outer weight times the blend of the two
activations gives the blend of the two unit outputs less the product term. What the network
does instead is apply the activation to the blended inner weight, and the gap between the
two is the bending term. For the bound, the activation moves by at most `slope_limit` times
the move of its input, so it bends from its chord by at most
`2 × fraction × (1 − fraction)` of the move between the two ends.

![Three panels. Left and middle: for two networks with 8 hidden units, tanh and ReLU, that both give the output 1, the output minus the target along the straight line, its two parts, and the bound above and below; the curve stays far inside the bound and is zero at both ends. Right: for two fits with 10 hidden units and no activation, the straight line falls to about minus 0.7 halfway, while the path of the proof stays on the target 1.](hill-with-activation.png)

***Measured** by [`hill_with_activation.ipynb`](hill_with_activation.ipynb), one seed. Left and middle: the hill is the sum of the two parts to 7e-15 of the size of the terms over 10 000 draws; with the bending term left out the formula is off by more than 0.001 in 93% of them. The bound was never passed, and it is loose by a factor of about three in the two examples drawn. Right: the path of Section 6 with 10 hidden units; over 1 000 pairs of fits at each of 2, 3, 10 and 100 units it stayed on the target to 4e-15.*

> **Key takeaway.** With an activation the hill is a product term plus a bending term, and
> both vanish when the inner layers agree.

## 10. What trained networks do

A ReLU network with one hidden layer was trained on 10 000 images of MNIST at the widths
32, 128 and 512, three times per width: `N0` and `N1` from different starts, and `N2`
from the start of `N0` with the batches in another order. The **barrier** is the largest
rise of the training loss on the straight line above the blend of its two ends. Lining
up means matching the hidden units of `N1` to those of `N0` by their weights and
shuffling `N1` to that order, which changes none of its outputs (to 5e-7 of the largest
output; the control, with only the incoming weights shuffled, lost 77 to 86 points of
accuracy). All of it is **measured**, on one seed.

| width | barrier, as trained | barrier, lined up | barrier, same start | lined up over as trained | units the matching moved |
|---|---|---|---|---|---|
| 32 | 0.403 | 0.053 | 0.000 | 0.13 | 31 of 32 |
| 128 | 0.301 | 0.024 | 0.000 | 0.08 | 126 of 128 |
| 512 | 0.292 | 0.027 | 0.000 | 0.09 | 512 of 512 |

Halfway along each line, with the two ends at a training loss of 0.30 to 0.32 and a test
accuracy of 90.0% to 90.7%:

| width | loss halfway, as trained | lined up | same start | loss of the averaged outputs | test accuracy halfway, as trained | lined up | same start |
|---|---|---|---|---|---|---|---|
| 32 | 0.722 | 0.371 | 0.319 | 0.315 | 75.4% | 89.5% | 90.0% |
| 128 | 0.607 | 0.330 | 0.306 | 0.304 | 85.3% | 90.3% | 90.4% |
| 512 | 0.592 | 0.327 | 0.298 | 0.298 | 86.4% | 90.3% | 90.7% |

Three predictions were written before the run.

- **Lining the units up removes at least half of the hill: held.** It left 0.13, 0.08
  and 0.09 of it.
- **Two runs from the same start have at most a quarter of the hill: held.** They had
  none: the loss on the line never rose above the blend of its ends.
- **After lining up, the hill at width 512 is at most half of the hill at width 32:
  failed.** It was 0.027 against 0.053, a ratio of 0.51, and it was higher at 512 than
  at 128. The miss is narrow and from one seed. What the run supports is that the
  lined-up hill is small at every width; that it shrinks with the width beyond 128 is
  not shown here.

### Five pairs of runs, seven widths

The failed prediction was run again (23 Dec 2026) with five pairs of networks and the widths
32 to 2 048, the predictions written first in
[`PREDICTIONS-mode-connectivity-seeds.md`](PREDICTIONS-mode-connectivity-seeds.md).

| width | 32 | 64 | 128 | 256 | 512 | 1 024 | 2 048 |
|---|---|---|---|---|---|---|---|
| barrier, as trained | 0.403 | 0.397 | 0.298 | 0.304 | 0.292 | 0.286 | 0.297 |
| barrier, lined up | 0.054 | 0.039 | 0.027 | 0.022 | 0.023 | 0.033 | 0.053 |

The medians of five pairs (**measured**). At width 512 the lined-up hill was 0.43 of that at
width 32, so the old prediction **held** on the median; pair by pair the share was 0.35 to
0.51, and the first pair repeats the 0.51 of the first run. Two further predictions
**failed**: at width 2 048 the share was 0.98, not at most a half, and the hill did not fall
at every step. It falls to width 256 and then rises. Why it rises is **open**; the learning
rate and the number of passes were the same at every width.

![The height of the hill against width on log axes, median and range of five pairs. As trained it falls from 0.40 to 0.29 and stays. Lined up it falls from 0.054 at width 32 to 0.022 at 256 and rises to 0.053 at 2 048.](barrier-against-width-five-pairs.png)

***Measured** by [`mode_connectivity_seeds.ipynb`](mode_connectivity_seeds.ipynb), five pairs of networks per width. Circles: as trained. Squares: after lining up. The band is the range over the pairs.*

With no prediction: averaging the outputs of the two separate runs gave a loss a little
under both ends (0.315, 0.304 and 0.298), where averaging their weights gave 0.72, 0.61
and 0.59. For the two runs from the same start the two kinds of average agree to 0.0004.

![Three panels, one per width 32, 128 and 512, of the training loss against the fraction of the way from the first network. As trained, the loss rises from 0.32, 0.31 and 0.30 to a peak of 0.72, 0.61 and 0.59 halfway. Lined up, it rises to 0.37, 0.33 and 0.33. For the same start it stays flat.](network-barrier.png)

***Measured** by the sections P1 and P2 of [`mode_connectivity.ipynb`](mode_connectivity.ipynb), one seed. Orange: the straight line between two networks trained from different starts. Blue: the same after the units of the second were lined up with the first. Green: two runs from the same start. The peaks are at the halfway point.*

![The barrier in training loss against the width on log axes. As trained: 0.403, 0.301 and 0.292 at the widths 32, 128 and 512. Lined up: 0.053, 0.024 and 0.027. Same start: 0.000 at every width.](barrier-against-width.png)

***Measured** by the section P3 of [`mode_connectivity.ipynb`](mode_connectivity.ipynb), one seed. The barrier of each of the three lines against the width. The lined-up barrier (blue) falls from the width 32 to 128 and does not fall again at 512, which is why the third prediction failed.*

## 11. What to do with it

- **Do not average the weights of two networks that were trained separately.** Halfway
  between a network and a shuffled copy of itself the output has fallen by a quarter of
  the squared distance between them (**proved** for the balanced model without an
  activation). In the network run, the average of the weights of two separate runs lost 4 to 15 points of test accuracy (**measured**, one seed).
- **Line the units up first.** Shuffling the units of one network changes no output
  (**proved**), so matching them to the other network's costs nothing. In the network run it removed 87% to 92% of the hill, and the average of the lined-up weights was within 1 point of the test accuracy of the ends (**measured**, one seed).
- **Average freely among runs that share a start.** Checkpoints of one run, or several
  fine-tunings of one model, are the case where weight averaging is used (**recollected**:
  stochastic weight averaging, Izmailov et al. 2018 [@izmailov2018averaging]; model soups,
  Wortsman et al. 2022 [@wortsman2022soups]). Two runs from the same start had no hill at any width here (**measured**, one seed).
- **When you cannot line the units up, average the outputs.** An ensemble never walks the
  line between the weights. In the network run the average of the outputs of two separate runs had a lower loss than either (**measured**), at the price of running two networks.
- **Do not read a hill as two different solutions.** A network and its shuffled copy are
  the same function with a hill between them (**proved**). A hill says that the two sets
  of weights are written differently; it does not say that the functions differ.
- **Do not count on width to remove the hill.** The lined-up hill fell from 0.054 at width 32 to 0.022 at width 256 and rose back to 0.053 at width 2 048 (**measured**, five pairs, one task).

## How this meets the squiggly line

Depth is what made the model squiggly, and depth is what made the hill: the hill is a
product of two differences, and a product only appears when weights multiply. Width
without depth gives one flat valley. So the same thing that lets a network bend also
splits its fits into separate valleys, and width is what joins them again.

## What is not shown

- **Real networks.** The no-hill result is for models linear in their weights. With an
  activation the formula and the bound of Section 9 are for one hidden layer, one input and
  one output. They bound the output, not the training loss over a data set. A bound for the
  loss needs the same bound at every input and the slope of the loss, and was not written.
  Deeper networks blend more than two layers at once, and the split into two terms does
  not carry over as it stands. **open**
- **That lining the units up always removes the hill.** Proved for a shuffled copy. For
  two networks trained separately it is the conjecture, measured here on one small
  network and one seed. The obstacle to a proof is that no property of two trained
  networks is known that says their units have matching partners. **open**
- **Curved paths in a real network.** The paths of Section 6 are for no activation. With an
  activation the inner weights cannot be rotated or stretched without changing the unit
  outputs, so the sphere argument fails. That the fits of a deep network with an activation
  are joined by a low-loss path is reported and not derived here. **open**
- **How wide is wide enough.** Without an activation and for one output, two units are
  enough (Section 6). For several data points and for an activation it is not derived; the
  count would have to grow with the number of data points. **open**

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Run it yourself

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/mode-connectivity/mode_connectivity.ipynb
```

The second notebook, [`hill_with_activation.ipynb`](hill_with_activation.ipynb), runs in seconds on the CPU. The first runs in under a minute on a graphics card. The predictions were written first, in
[`PREDICTIONS-mode-connectivity.md`](PREDICTIONS-mode-connectivity.md): eight checks of formulas and three hypotheses.
The eight checks hold, and the eight controls fail as they should. In the first run the
control of the shuffle check failed in 98.4% of its draws where 99% was written, because
16 of the 1 000 random orders moved no unit; the draw was corrected on 23 Dec 2026
([note](PREDICTIONS-mode-connectivity-followup.md)) and no other number changed.
Two hypotheses held and one failed (Section 10). In
the checks of the two hill formulas the gap is divided by the size of the target plus
the size of the hill, because the output on the line can be close to zero; divided by
the output alone, the largest gap of the one-unit formula is 2.5e-7.

## Check yourself

1. Two fits of the target 6 by `outer × inner` are `(2, 3)` and `(3, 2)`. What is the
   output halfway along the straight line between them?
2. Both layers of a network without an activation are `(2, 1, 0)`, and the second
   network is the first with its units shuffled to `(0, 2, 1)`. What is the output
   halfway between them?
3. A model is linear in its weights. Two settings of the weights have errors of size 3
   and 5. How large can the error be halfway between them?
4. A network has one hidden unit and fits a target of 2 with a positive outer weight.
   Can a continuous path of fits take it to a negative outer weight?

**Answers.** (1) The hill is `½ × ½ × (2 − 3) × (3 − 2) = −0.25`, so the output is
`6 + 0.25 = 6.25`, from `two_layer_hill_exactly`. (2) The target is `4 + 1 + 0 = 5`. The
squared distance is `(2 − 0)² + (1 − 2)² + (0 − 1)² = 6`, so the output is
`5 − 6 / 4 = 3.5`, from
`halfway_to_a_shuffled_copy_the_output_falls_by_a_quarter_of_the_squared_distance`.
(3) At most 5, from `no_barrier`. (4) No: on any such path the output is zero somewhere,
from `with_one_hidden_unit_every_path_to_the_mirror_image_loses_the_target`.

## Key takeaways

- A model that is linear in its weights has no hill between two settings of its weights
  (**proved**).
- When two layers multiply, the hill between two fits is `fraction × (1 − fraction)`
  times the inner product of the two differences (**proved**).
- A network with its hidden units shuffled is the same function, and halfway to a
  shuffled copy the output falls by a quarter of the squared distance; lined up, nothing
  is left (**proved**).
- With two hidden units or more any two fits are joined by a path of fits; with one
  hidden unit every path to the mirror image loses the target (**proved**, no activation).
- With an activation the hill is a product term plus a bending term, at most the slope
  limit times the differences of the inner weights (**proved**, one hidden layer, one
  input).
- In a small trained network, lining the units up left 8% to 13% of the hill and two runs from the same start had none (**measured**, one seed); the lined-up hill did not halve from width 32 to 512 in that run, halved there on the median of five pairs, and rose again by width 2 048 (**measured**).

## Our contributions

One failed prediction on this page is an original finding of its own run; the exact cases
are elementary forms of known facts.

- **Negative result.** After lining up the hidden units, the hill at width 512 was predicted
  to be at most half of the hill at width 32. It was 0.027 against 0.053, a ratio of 0.51
  (one seed). **failed**. With five pairs the median share was 0.43.
- **Negative result.** The lined-up hill was predicted to be at most half at width 2 048 of
  what it is at width 32, and to fall at every width. The share was 0.98 and the hill rose
  beyond width 256 (five pairs). **failed**.
- **New measurement.** On MNIST with one hidden layer, lining up the units left 8 to 13 per
  cent of the loss barrier, and two runs from the same start had none (widths 32, 128 and
  512, one seed). **measured**.
- **New proof in Lean.** The barrier between two fits of a two-layer linear model is an inner
  product of the differences of the layers, and with one hidden unit every path to the mirror
  fit loses the target; the proofs checked by Lean
  (`the_hill_between_two_wide_fits_is_an_inner_product`,
  `with_one_hidden_unit_every_path_to_the_mirror_image_loses_the_target`) were written for
  this book. **proved**.
- **New proof in Lean.** Any two fits of a two-layer linear model with two hidden units or
  more are joined by a path of fits, and the hill of a network with an activation is a
  product term plus a bending term, bounded by the differences of the inner weights
  (`any_two_fits_with_two_or_more_hidden_units_are_joined_by_a_path_of_fits`,
  `the_hill_of_a_network_is_at_most_the_slope_limit_times_the_inner_differences`).
  **proved**.
- **Known.** Mode connectivity (Garipov and others 2018; Draxler and others 2018; Freeman and
  Bruna 2017).
- **Known.** Linear mode connectivity and permutation alignment (Frankle and others 2020;
  Entezari and others 2022 [@entezari2022role]; Ainsworth and others 2023 [@ainsworth2023git]), and weight averaging (Izmailov and
  others 2018; Wortsman and others 2022).

## Bibliography

- [@garipov2018loss]
- [@draxler2018essentially]
- [@freeman2017topology]
- [@entezari2022role]
- [@ainsworth2023git]
- [@frankle2020linear]
- [@izmailov2018averaging]
- [@wortsman2022soups]
