# Preliminaries: the words, with pictures

The words that the notes and the book use over and over, each with a picture.
Every picture is drawn, and every number on it computed, in
[`book/front-and-back-matter/preliminaries/diagrams_preliminaries.ipynb`](diagrams_preliminaries.ipynb).

> **The main claim.** Every word of the book is a distance, a rate or a direction in one of three spaces:
> the input, the weights and the outputs. Say which thing moves and which is held still, and the word
> follows.

## How to read this page

Section 1 splits the words into two halves. Section 2 has the words about a frozen curve, Section 3 the
words about training, Section 4 pattern, strength and price, Section 5 the kernel, and Section 6 puts all
the words in one table and gives their standard names. You need school algebra and nothing else. The page
states definitions, not theorems: where a sentence says **proved**, it names the Lean theorem, and
**recollected** means a paper was not read again here.

## 1. Two halves

The words come in two halves, and the difference between them is what is held
still:

| | What moves | What is held still | Words |
|---|---|---|---|
| **The curve and the data** | the input | the model (its weights) | nearest distance, reach, slope |
| **Training** | the weights | the training inputs | residual, fit, travel, pattern, strength, price, kernel |

[The words in one table](#the-words-in-one-table), at the end, puts them side by
side. The first half is what the squiggly line theorem is about. The second half is
about a model that is linear in its weights, and it is what the notes on
training, the kernel and [double descent](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) are
about.

**Units.** It helps to give every quantity a unit, as in physics. Write **[x]**
for the unit of the input, **[y]** for the unit of the output (and of the
labels), and **[w]** for the unit of the weights. The table at the end of
[Pattern, strength and price](#pattern-strength-and-price) checks every formula of the second
half this way.

## 2. A frozen curve and the data

### Nearest distance and vertical error

**Definitions 1 and 2.**

![A data point above the curve sin(3x). An orange vertical segment of length 0.66 goes straight down to the curve; a green segment of length 0.23 goes to the closest point of the curve, up and to the left.](prelim-nearest-and-vertical.png)

- **Vertical error:** how far a data point is from the curve straight up or
  down, `|label - model(input)|`. This is what the loss sees.
- **Nearest distance:** how far it is from the closest point of the curve, in
  any direction. Lean: `GET_NEAREST_DISTANCE`.

*Think of it as* the difference between "how wrong is the prediction here?"
and "how close does the curve pass?". A steep curve can pass very close to a
point and still predict it badly: in the picture, 0.23 against 0.66. The
nearest distance is never larger than the vertical error, because straight
down is one of the ways to reach the curve.

> **Key takeaway.** The loss sees the vertical error. The curve can be much closer than that.

### Reach

**Definition 3.**

![Two waves, sin(x) and sin(8x). A black dot marks the starting input 0 on each curve. A dashed line marks the label 0.55 that we look for, inside a grey band for the whole label range -1 to 1. A green diamond marks the nearest input where the wave hits 0.55, and a green arrow the walk sideways to it: 0.58 for sin(x), 0.07 for sin(8x).](prelim-reach.png)

In the picture: the **black dot** is where you start, the input 0. The
**dashed line** is the label you look for, 0.55, one height from the label
range (the **grey band**, -1 to 1). The **green diamond** is the nearest input
where the curve hits that height, and the **green arrow** is the walk sideways
to it.

The model is frozen; only the input moves. A curve **covers** a range of
labels **within a reach** if, from every input, you can find an input at most
`reach` away where the curve hits any label of the range you like. Lean:
`COVERS_WITHIN model reach label_range`. It is a worst case: one number that
works for every starting input and every label of the range. Its unit is [x].
Not to be confused with the **reach of a set** in geometry (Federer, 1959),
used in manifold learning: how far from a set you can go before a point stops
having a unique nearest point on it. The book's reach is a different quantity
(see [the standard names](#the-standard-names)).

*Think of it as* how far you may have to walk sideways to find a given height.
A slow wave makes you walk far; a squiggly wave has every height close by.
`sin(x)` covers every label from -1 to 1 within `π`; `sin(8x)` within `π / 8`.
If a curve covers the labels within a reach, every data point is at most that
reach from the curve: the nearest distance is at most the reach.

> **Key takeaway.** Reach is how far you may have to walk along the input to find a wanted height.

### Slope

**Definition 4.**

![Two panels: sin(x) with a tangent triangle of run 0.1 and rise 0.1 at the origin, slope 1; sin(8x) with run 0.1 and rise 0.8, slope 8.](prelim-slope.png)

The slope at an input is rise over run of the curve there, so its unit is
[y]/[x]. The largest slope anywhere is how steep the curve gets.

*Think of it as* the price of squiggliness. The squigglier wave above reaches
every height 8 times sooner, and it is 8 times steeper. That trade is the
squiggly line theorem: **a squigglier curve passes closer to the data, it is
steeper by the same factor, and the loss at the start cannot tell the
difference.**

> **Key takeaway.** A shorter reach is bought with a larger slope.

## 3. Training: features, residual and travel

### The feature matrix A

**Definition 5.**

From here on the training inputs are fixed and the weights move. The model is
a weighted sum of features, `model(x) = w1 * feature_1(x) + w2 * feature_2(x) + ...`,
and everything about training depends on one table:

- **`A`**, the **design matrix** (or feature matrix), has one row per training point and one column per feature (so one
  column per weight). Entry `(i, j)` is feature `j` evaluated at training input
  `i`. It is not the inputs themselves: the inputs enter only through the
  features.
- The model's outputs at the training points are `A @ weights`.
- Since output = weight × feature, a feature value, and so every entry of `A`,
  has the unit [y]/[w].

The example used below for strength and price has two training points close
together, at `x = 0` and `x = 0.1`, and two features, the constant 1 and `x`
itself:

```
              feature 1   feature 2 (= x)
point x = 0   [   1            0    ]
point x = 0.1 [   1           0.1   ]
```

![Diagram of the table A for the two-point example: a grid of two rows, one per training point, and two columns, one per feature, holding 1, 0, 1 and 0.1.](prelim-feature-matrix.png)

> **Key takeaway.** One row per training point, one column per weight: everything about training is in this table.

### Residual

**Definition 6.**

![A straight starting model and five labelled points. Orange arrows go from the model's output up or down to each label; the residual is +1.41, -0.80, +0.06, +0.33, -1.17.](prelim-residual.png)

The residual is what is still missing at the start: at each training point,
the label minus the model's output, `labels - A @ start`. Lean: `GET_RESIDUAL`.

The residual is a list with one number per training point: positive where the
model's output is below the label, negative where it is above. Its size is its
ordinary length, `‖residual‖ = √(r1² + r2² + ...)`, not the plain sum, in which
a `+1` and a `-1` would cancel. The unit is [y]. This is how far the model's
**outputs** are from the **labels**: the distance to the data, measured in
output space.

> **Key takeaway.** The residual is measured in output space: what is still missing.

### Travel

**Definitions 7 and 8 (fit, travel).**

![Weight space with two weights. A blue line holds every weight vector that fits one training point. A green arrow goes from the start to the nearest point of the line, of length 1.52; a dashed line to another fit on the line is 1.88 long.](prelim-travel.png)

Every point of this picture is one model: one choice of the two weights. A
**fit** is a model whose outputs equal the label at **every** training point,
`A @ weights == labels`. The blue line is **every fit**: the whole family of
models that fit the training data. How many there are depends on the count:

- more weights than training points: infinitely many fits, a line or a plane
  or a higher flat (here 2 weights and 1 point, so a line);
- as many weights as points: usually exactly one;
- fewer weights than points: usually none, and training ends at the nearest
  compromise instead.

All fits agree at the training points, and they draw different curves between
them.

The **travel** is the distance in weight space from the start to the
**nearest** fit (the nearest point of the blue line, not the line as a whole).
Here "fit" means a perfect fit, with residual 0: it is where training is
headed, not any model met on the way. The models along the way, the start
included, have a nonzero residual and are not fits; their distance from the
start is the progress made so far, not the travel. The travel is fixed by the
start and the data: it is the whole trip, start to the nearest fit. Lean: `GET_TRAVEL`. In the literature: the **distance from initialization** to
the minimum-norm interpolating solution (a fit is an **interpolating
solution**). Its unit is [w]. Do not confuse it with the residual:

| | Measured in | How far from what |
|---|---|---|
| **residual length** | output space, [y] | the current outputs from the labels: "how far from the data" |
| **travel** | weight space, [w] | the **start** weights from the nearest fit: "how much the model must change, from where it started, to reach the data" |

Two models can be equally far from the data and need very different trips; the
next section is about why.

*Think of it as* the effort training spends. Gradient descent from the start
walks straight to that nearest fit (the green arrow), so the travel is how far
training moves the weights. A short trip changes the curve a little; a long one
can change it a lot between the training points, where no label holds it in
place.

> **Key takeaway.** Travel is measured in weight space: how far training must move the weights.

## 4. Pattern, strength and price

### Pattern, strength and price

![Two panels for the two-point example (training inputs 0 and 0.1, features 1 and x). Top, output space: the blue ellipse is every change of the two outputs that a weight step of length 1 can make. It is long along the "both up" direction, which it reaches 1.416 far (strength 2), and very thin along "up-down", which it reaches only 0.071 far (strength 0.005); an inset magnifies the middle 20 times to show the short red up-down arrow. Bottom, weight space: the weight step that changes the outputs by 1 along each pattern. Both up needs a step of 0.71; up-down needs a step of 14.16, almost all of it in weight 2.](prelim-strength-price.png)

The picture is drawn for the two-point example of [the feature matrix
A](#the-feature-matrix-a).

#### Pattern

**Definition 9.**

Move the weights by a step `Δw` and the outputs at the training points change
by `A @ Δw`: a list with one number per training point. Scale that list to
length 1 and you get its **pattern**, the direction in which the outputs moved;
the length you divided by is the amount. So a pattern is a **unit vector in
output space**, a shape of change, with no size of its own. A general pattern
has no standard name; the special ones, introduced in [the kernel
section](#kernel-and-the-weakest-strength), are the kernel's **eigenvectors**
(the left singular vectors of `A`). With two training points there are two
natural ones:

- **both up**, `(0.71, 0.71)`: both outputs rise together;
- **up-down**, `(0.71, -0.71)`: the first rises and the second falls.

A change of `(+2, -2)` is the up-down pattern with amount 2.83. Every unit
vector counts as a pattern, even one that no weight step can produce. Nothing
about the input moves here: the training inputs are fixed.

**Why a pattern has no unit.** It is what is left of a quantity after its size
is taken out, the same as a direction of motion. A velocity of `(3, 4)` m/s is
a speed times a direction:

```
(3, 4) m/s  =  5 m/s  ×  (0.6, 0.8)
velocity       speed     direction, no unit
```

The direction is `(3, 4) m/s ÷ 5 m/s`, so the metres and the seconds cancel.
An output change splits the same way, and its unit stays with the amount:

```
(+2, -2) [y]  =  2.83 [y]  ×  (0.71, -0.71)
output change    amount       pattern, no unit
```

> **Key takeaway.** A pattern is a direction of change of the outputs. It has no size and no unit.

#### Strength

**Definition 10.**

The **strength** of a pattern `u` says how much a weight step can push the
outputs in that pattern:

```
√s = the largest change along u that a weight step of length 1 can make
s  = ‖A.T @ u‖²
```

In standard terms, `s` is the **Rayleigh quotient** `u @ K @ u` of the kernel.
When `u` is an eigenvector of the kernel, `s` is its **eigenvalue**, which is
the squared **singular value** `σ²` of `A`, and `√s = σ`.

In the top panel, the blue ellipse is every output change that some weight
step of length 1 can make; `√s` is how far the ellipse reaches in the
direction of the pattern. In the example:

- **Both up is easy.** Raise weight 1 and both outputs rise together, one for
  one. The ellipse reaches far that way: `√s = 1.42`, strength 2.
- **Up-down is hard.** Weight 1 moves both outputs the same way, so it does not
  help. Only weight 2 can make the outputs differ, and it acts through `x`,
  which is 0 at one point and only 0.1 at the other. The ellipse is very thin
  that way: `√s = 0.071`, strength 0.005. The inset shows the short arrow.

The two points look almost the same to the features, and making the model
treat them differently is what is weak.

The best step for a pattern points along `A.T @ u`. That is the shape of a
gradient step (the gradient of the squared loss is `-A.T @ residual`), so
gradient descent always moves the weights in the most efficient direction for
the current residual. Any other step that happens to move the outputs along
`u` buys less per unit of weight moved. In the example, changing weight 2 alone
moves the outputs along `(0, 1)` by 0.1 per unit step, while the best step
for that pattern buys 1.005.

> **Key takeaway.** Strength is how far one unit of weight movement can push the outputs along a pattern.

#### Price

**Definition 11.**

The **price** of a pattern is the reverse rate: how far the weights must move
per unit of output change along it,

```
price = 1 / √s
```

For an eigenvector this is `1 / σ`, one over the singular value; the highest
price of all is the norm of the pseudoinverse, `‖A⁺‖ = 1 / σ_min`.

Lean: `travel_along_a_direction_equals_residual_over_root_of_strength`. In the
bottom panel, a change of 1 along both up costs a step of 0.71; the same
change along up-down costs a step of 14.16, nearly all of it in weight 2
(weight 1 = 0.71, weight 2 = -14.1). Check it by hand: the first output must
rise by 0.71, so weight 1 = 0.71; the second must fall by 0.71, so
`0.71 + 0.1 * weight2 = -0.71`, and weight 2 = -14.1.

*Think of it as* a lever. Strength is the length of the lever: a strong pattern
moves the outputs a lot for a small push of the weights. Price is what one
unit of output change costs in weight movement. At strength `10⁻¹⁰` a change
of 1 costs a trip of 100,000.

> **Key takeaway.** Price is one over the square root of the strength.

#### Price is a rate, travel is the bill

Price belongs to the features and the training inputs alone; it does not know
the labels. Travel is what the actual residual costs at those prices. Split the
residual into the kernel's patterns (next section): `r1` along pattern 1, `r2`
along pattern 2, and so on. Each part costs its amount times its price, and the
costs add like the sides of a right triangle:

```
travel² = (r1 * price1)² + (r2 * price2)² + ...
        = r1²/s1 + r2²/s2 + ...
```

In the example, a residual of 1 along both up and 1 along up-down gives
`travel² ≈ 0.71² + 14.1² ≈ 0.5 + 200`, a travel of about 14.2 (the exact
nearest fit is 14.21 away: the two patterns are only nearly eigen-patterns). Almost all of it
comes from the weak pattern. A long travel means large weights (weight 2 =
-14 is a steep line), and large weights draw a wild curve between the
training points.

**Exercise.** A residual has 2 along a pattern of strength 4 and 3 along another of strength 0.09, and the
two are eigen-patterns. What is the travel? Try it, then give your answer and this page to an LLM to check.

> **Key takeaway.** The bill is each part of the residual times its price, added as the sides of a right triangle.

#### Hard and easy samples

A practical reading, as an interpretation and not a theorem: strength belongs to
a *pattern of labels*, not to a single sample, but it explains which samples are
hard.

- **Hard:** two training inputs that are nearly the same but have different
  labels. The pattern "one up, the other down" is weak, because every feature
  gives the two points almost the same value. In the example (inputs 0 and
  `ε`, features `1` and `x`) its strength is about `ε²/2`: 0.005 at `ε = 0.1`,
  and it shrinks as the points come together. Noisy labels, conflicting labels
  on near neighbours and fine distinctions between similar inputs are all of
  this kind.
- **Easy:** labels that move together, such as the overall trend. The pattern
  "both up" is strong (strength 2 in the example), since every feature agrees on
  it.

Patterns and strengths exist without labels: they are fixed by the features and
the training inputs. Labels enter only through the residual, which says how much
of each pattern is still to be fitted.

A sample is not hard on its own. The same two points with agreeing labels cost
almost nothing, and with conflicting labels they cost a travel of `r / √s` with
a tiny `s`. What is hard is the part of the residual that lies along a weak
pattern.

#### The units check

| Quantity | Formula | Unit |
|---|---|---|
| pattern `u` | a direction of length 1 | none ([why](#pattern)) |
| entry of `A` | a feature value | [y]/[w] |
| residual length `r` | `‖labels - outputs‖` | [y] |
| strength `s` | `‖A.T @ u‖²` | ([y]/[w])² |
| exchange rate `√s` | output change per unit of weight step (the chapter [Travel](../../why-networks-obey-it/travel/README.md)'s name) | [y]/[w] |
| price | `1 / √s` | [w]/[y] |
| travel | `r × price` | [y] · [w]/[y] = [w] |
| the most [stubborn](#stubbornness-order-and-steadfastness-order) pattern | the `u` with the least `s`, among the patterns the weights can move at all | none (it is a pattern) |
| its strength, the weakest strength | the least `s` among those | ([y]/[w])² |
| a point's [steadfastness](#stubbornness-order-and-steadfastness-order), smaller is steadier | `K[i, i]` | ([y]/[w])² |
| most an output moves under a weight step of length `d` | `√s × d` along a pattern, `√K[i, i] × d` at a point | [y]/[w] · [w] = [y] |

Travel comes out in units of weights, as a distance in weight space must. The
price is the reverse of the chapter [Travel](../../why-networks-obey-it/travel/README.md)'s **exchange rate** `√s`: the exchange rate
converts weight movement into output change, the price converts back.

**Two hidden assumptions show up in the units.** The nearest distance,
`√(dx² + dy²)`, adds [x]² to [y]², so it assumes inputs and outputs are on one
scale: rescale `x` and it changes, while the vertical error does not (one
reason to report the vertical error next to every nearest distance). Weight
space has the same issue: with the features 1 and `x`, weight 1 is in [y] and
weight 2 in [y]/[x], so the travel adds unlike units. The theorems are about
numbers and do not mind, but the same model with its features measured on
another scale has a different travel, strength and price.

## 5. The kernel

### Kernel and the weakest strength

**Definitions 12 and 13.**

![Left: a heat map of the kernel for twelve training points, bright on the diagonal and with one bright off-diagonal pair for two close points. Right: two patterns as bars. All up has strength 12.7; up at one point and down at its close neighbour has strength 1.50; the weakest strength of all is 0.81.](prelim-kernel-patterns.png)

The **kernel** is `K = A @ A.T`, the **Gram matrix** of the training points
(for a network, the empirical **neural tangent kernel**), one row and one
column per training point.
Entry `(i, k)` says how much the features at points `i` and `k` agree. The
strength of a pattern `u` is `u @ K @ u`, and the patterns the kernel only
stretches (`K @ u = s * u`) are its eigenvectors, with the strengths as
eigenvalues. These eigen-patterns are special: the best weight step for one of
them moves the outputs exactly along it, with nothing leaking into the other
patterns, so a residual split along them can be paid for part by part. For any
other pattern the best step also moves the outputs in other directions. In the
two-point example, both up and up-down are (very nearly) the two eigen-patterns.

The **weakest strength** is the strength of the hardest pattern of all: the
smallest eigenvalue of the kernel, `λ_min`, which is the smallest squared
singular value of `A`, `σ_min²`. Lean: `GET_WEAKEST_STRENGTH`.

*Think of it as* a table of who moves whom. Nudge the weights to move the
output at one point, and the kernel says how much every other point moves with
it. Two points whose features look alike (the bright pair off the diagonal)
are hard to pull apart: the pattern "up at one, down at the other" is weak,
1.5 against 12.7 for "all up". The weakest strength is the weakest link: if
any part of the residual lies along that pattern, the fit pays the highest
price for it. The double-descent note proves that the weakest strength is
smallest when the model has exactly as many features as training points.

> **Key takeaway.** The weakest strength is the weakest link: residual along that pattern pays the highest price.

### Stubbornness order and steadfastness order

Two informal names of this book for sorting by strength.

**Stubbornness order.** List the eigen-patterns weakest first: the weakest
pattern, then the weakest of those at right angles to it, and so on. These are
the patterns that respond least to a weight change. The standard name is the
**spectrum** of the kernel, its eigenvalues with their eigenvectors:

```python
patterns, singular_values, _ = np.linalg.svd(A, full_matrices=False)
order = np.argsort(singular_values)          # most stubborn first
strengths = singular_values[order] ** 2
patterns = patterns[:, order]                # one pattern per column
```

With fewer features than points, some patterns can be moved by no weight change
at all. They have strength zero, the code above does not list them, and they
head both orders: never learned, and never forgotten.

**Steadfastness order.** The same question asked about **forgetting**: after
the fit, the weights move again to learn something new. Which old outputs
resist? Let the weights move by a length `d`, in any direction.

- The outputs along a pattern `u` move by at most `√s × d`. So for patterns the
  steadfastness order *is* the stubbornness order: what is hardest to learn
  is hardest to disturb.
- The output at a single point `i` moves by at most `√K[i, i] × d`, where
  `K[i, i]` is the squared length of row `i` of `A`. So points are ordered by
  `K[i, i]`, smallest first. In the example, `K[i, i]` is 1 at input 0 and
  1.01 at input 0.1: the first point is slightly more steadfast.

(Both bounds are the Cauchy-Schwarz inequality, and some weight change reaches
each of them. The bound at a point is proved in Lean as
`output_moves_at_most_length_times_distance`, with the point's row of `A` as the
feature vector. The bound along a pattern, and that it is reached, are
`outputs_along_a_pattern_move_at_most_root_strength_times_distance` and
`some_weight_change_moves_a_pattern_by_root_strength_times_its_length`. The two
orders as definitions, and what happens to the order of the points as the model
grows, are in
[Stubbornness and steadfastness: two orders, one ellipse](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md).)

These are ceilings over every possible weight change. What one particular new
task does to point `i` depends on how alike the features find point `i` and the
new points, the **cross kernel**; where it is zero, nothing is forgotten
(**proved**,
[`Forgetting.lean`](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/Forgetting.lean):
`forgetting_goes_through_the_cross_kernel`, `separate_features_forget_nothing`).
With sine and cosine waves in pairs of equal height, `K[i, i]` is the same at
every point, so all points tie, and only the likeness to the new points tells
them apart.

**Definitions 14 and 15.** The two orders above.

![Diagram for the two-point example: on the left bars of the strength of the two patterns, up-down far weaker than both up; on the right bars of K[i, i] at the two inputs, 1 and 1.01.](prelim-two-orders.png)

> **Key takeaway.** What is hardest to learn is, pattern by pattern, hardest to disturb.

## 6. All the words together

### The words in one table

Every word above links two of three spaces: the **input** (unit [x]), the
**weights** ([w]) and the **outputs** ([y]). Read a row as "if I move this",
and a column as "how much does that change". The diagonal is the size of a
move within one space. Every cell has its unit.

| Move ↓ / see → | input [x] | weights [w] | outputs [y] |
|---|---|---|---|
| **input** | distance walked along the input; [x] | the **drag**, `abs(slope) / √s`: how far the fit must move when a training input slides; [w]/[x] | **slope**, `dy/dx`, the gradient in the input; [y]/[x] |
| **weights** | the **sway**, `√s / abs(slope)`: how far a found input must move when the weights change; [x]/[w] | step length; the **travel** when the step ends at the nearest fit; [w] | the **features**, `A` = output change per weight change, the gradient in the weights; along a pattern, at best `√s` (**strength** `s`); [y]/[w] |
| **outputs** (the change you want) | `1 / slope` locally, [x]/[y]; the **reach** is the worst-case walk to a wanted height, [x] | the **price** `1 / √s`, [w]/[y]; **travel** = residual × price, [w] | the **residual** (how much is still wanted, its length) and its **pattern** (its direction); [y] |

**Drag and sway** are the two cells that link the input and the weights. Both
hold an output still while something else moves:

- The **drag** of a training point: slide its input by `dx`, and the smallest
  weight change that keeps its output where it was is `drag × dx`. It says how
  hard a sliding training point drags the fit along with it.
- The **sway** of an input: change the weights by a step of length `dw`, and
  the input that gave a wanted output must move by at most `sway × dw` to give
  it again. It says how much an input found for one model sways when the model
  changes.

Here `s` is the strength of the one point concerned (the squared length of its
feature vector), and drag and sway are each other's reciprocal. Both follow
from holding the output still: an input move `dx` shifts the output by `slope * dx`, and the
weights must undo that at the price `1 / √s`; the other way round, a unit
weight step shifts the output by at most `√s`, and the input must undo that at
`1 / slope`. Both are checked by finite differences, to seven digits, in the last section
of the notebook.

Two pairs mirror each other:

- **Slope and strength** are "output per unit moved": slope when the input
  moves with the model frozen, strength (its square root) when the weights
  move with the inputs fixed.
- **Reach and price** are "how far must I move to get the output I want":
  reach in the input, price in the weights. The price is an exact rate, because
  the outputs are linear in the weights. The reach is not just `1 / slope`,
  because a curve is not linear in its input: it is the worst walk, over every
  start and every wanted height.

**Where the input and the weights meet.**

- **The backward pass.** At inference the weights do not move when the input
  does. In training they do: a gradient step moves the weights by
  `learning_rate * A.T @ residual`, and `A` is the features evaluated at the
  training inputs, so a different input gives a different step. The **drag**
  is the size of that effect for one point: how far the fit
  must move when a training point slides sideways. A steep curve (large slope)
  at a weakly featured point (small `s`) makes it large.
- **Moving the input instead of the weights.** Adversarial examples, DeepDream
  and soft prompts (prompt tuning) freeze the weights and run gradient descent
  on the input instead: the input is the thing that moves, and the output is
  what is wanted. That is the row outputs → input, the same question as the
  price asked in the other space. The step direction is the slope (the
  gradient in the input), and the reach is how far the input may have to walk.
  A small reach is why an adversarial example can be close to the original:
  see the chapter [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md). The
  **sway** says how much such a found input has to move when the model is
  retrained.

The names *drag* and *sway* were given on 6 Dec 2026, at the author's request,
for later chapters to use; no Lean statement or chapter uses them yet. The
nearest established idea to the drag is the influence of perturbing a training
input, from influence functions (**recollected**: Koh and Liang, 2017), which goes
through the whole training loss rather than one point.

### The standard names

The book's words are plain-English names for quantities that mostly have
standard names already. Where the standard name exists, it is the one to use
when reading papers. The attributions are **recollected**, not yet checked
against the sources.

| Book's word | Standard name | Same word in the literature? |
|---|---|---|
| residual | residual | yes |
| slope; largest slope | derivative; **Lipschitz constant** | yes / renamed |
| vertical error vs nearest distance | vertical (least-squares) vs **orthogonal** distance, as in ordinary vs total least squares | renamed |
| fit; every fit | **interpolating solution**; the set of interpolating solutions | renamed |
| `A` | **design matrix**, or feature matrix | yes |
| kernel `A @ A.T` | **Gram matrix**; for networks, the empirical **neural tangent kernel** | yes |
| travel | **distance from initialization** to the minimum-norm interpolating solution | renamed |
| pattern | any unit vector in output space; the special ones are the kernel's **eigenvectors** (left singular vectors of `A`) | renamed |
| strength | the **Rayleigh quotient** `u @ K @ u`; for an eigenvector, its **eigenvalue**, the squared **singular value** `σ²` | renamed |
| weakest strength | the **smallest eigenvalue** `λ_min`, or `σ_min²` | renamed |
| stubbornness order | the **spectrum**: eigenvalues from smallest to largest, with their eigenvectors | renamed |
| steadfastness order | for patterns the spectrum again; for points, the **kernel diagonal** `K[i, i]` from smallest to largest | renamed |
| exchange rate `√s` | for an eigenvector, the **singular value** `σ` | renamed |
| price `1 / √s` | `1 / σ`; its worst case is the norm of the pseudoinverse, `‖A⁺‖` | no standard name |
| reach; covers within; oscillation scale | no standard name; closest are covering-radius and fill-distance ideas. Not the geometric **reach** of a set (Federer, 1959), which is a different quantity | the book's own, and a clash |
| drag | close to the influence of perturbing a training input, from influence functions (Koh and Liang, 2017), which goes through the whole training loss | the book's own (6 Dec 2026) |
| sway | the implicit-function derivative of the input that gives a wanted output | the book's own (6 Dec 2026) |

## Key takeaways

1. A frozen curve has nearest distance, reach and slope: the input moves.
2. Training has residual, fit and travel: the weights move.
3. The strength of a pattern sets its price, and the residual times the price is the travel.
4. The kernel holds every strength.

- **Definitions 1 to 4.** Vertical error, nearest distance, reach, slope.
- **Definitions 5 to 8.** Feature matrix, residual, fit, travel.
- **Definitions 9 to 11.** Pattern, strength, price.
- **Definitions 12 to 15.** Kernel, weakest strength, stubbornness order, steadfastness order.

## Where to go next

- The chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md): nearest distance and reach, with the proofs.
- The chapters [Travel](../../why-networks-obey-it/travel/README.md) and [The kernel](../../why-networks-obey-it/the-kernel/README.md): travel and the kernel.
- [Double descent](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md): all of the second half at work.
- The [glossary](../glossary/README.md): every Lean name of the book, with the file it is defined in.

## Our contributions

Nothing new: this page gives the words of the book, most of which have standard names.

- **Known.** Vertical and orthogonal distance, the Lipschitz constant, the design matrix, the
  Gram matrix and its spectrum, and the minimum-norm interpolating solution, under the plain
  names listed in "The standard names".
- **Known.** The "drag" and "sway" of this page are implicit derivatives that hold one output
  still. The nearest established idea to the drag is the influence of perturbing a training
  input, from influence functions (Koh and Liang, 2017).

Previous: [Preface](../preface/README.md) · Next: [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)
