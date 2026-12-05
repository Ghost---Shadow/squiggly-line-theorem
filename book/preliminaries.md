# Preliminaries: the words, with pictures

The words that the notes and the book use over and over, each with a picture.
Every picture is drawn, and every number on it computed, in
[`experiments/diagrams/diagrams_preliminaries.ipynb`](../experiments/diagrams/diagrams_preliminaries.ipynb).

The first three words are about a curve and the data: they are what the
squiggly line theorem is about. The rest are about the weights of a model that
is linear in its weights: they are what the notes on training, the kernel and
[double descent](../docs/networks/double-descent.md) are about.

## Nearest distance and vertical error

![A data point above the curve sin(3x). An orange vertical segment of length 0.66 goes straight down to the curve; a green segment of length 0.23 goes to the closest point of the curve, up and to the left.](figures/prelim-nearest-and-vertical.png)

- **Vertical error:** how far a data point is from the curve straight up or
  down, `|label - model(input)|`. This is what the loss sees.
- **Nearest distance:** how far it is from the closest point of the curve, in
  any direction. Lean: `GET_NEAREST_DISTANCE`.

*Think of it as* the difference between "how wrong is the prediction here?"
and "how close does the curve pass?". A steep curve can pass very close to a
point and still predict it badly: in the picture, 0.23 against 0.66. The
nearest distance is never larger than the vertical error, because straight
down is one of the ways to reach the curve.

## Reach

![Two waves, sin(x) and sin(8x). A black dot marks the starting input 0 on each curve. A dashed line marks the label 0.55 that we look for, inside a grey band for the whole label range -1 to 1. A green diamond marks the nearest input where the wave hits 0.55, and a green arrow the walk sideways to it: 0.58 for sin(x), 0.07 for sin(8x).](figures/prelim-reach.png)

In the picture: the **black dot** is where you start, the input 0. The
**dashed line** is the label you look for, 0.55, one height from the label
range (the **grey band**, -1 to 1). The **green diamond** is the nearest input
where the curve hits that height, and the **green arrow** is the walk sideways
to it.

A curve **covers** a range of labels **within a reach** if, from every input,
you can find an input at most `reach` away where the curve hits any label of
the range you like. Lean: `COVERS_WITHIN model reach label_range`.

*Think of it as* how far you may have to walk sideways to find a given height.
A slow wave makes you walk far; a squiggly wave has every height close by.
`sin(x)` covers every label from -1 to 1 within `π`; `sin(8x)` within `π / 8`.
If a curve covers the labels within a reach, every data point is at most that
reach from the curve: the nearest distance is at most the reach.

## Slope

![Two panels: sin(x) with a tangent triangle of run 0.1 and rise 0.1 at the origin, slope 1; sin(8x) with run 0.1 and rise 0.8, slope 8.](figures/prelim-slope.png)

The slope at an input is rise over run of the curve there. The largest slope
anywhere is how steep the curve gets.

*Think of it as* the price of squiggliness. The squigglier wave above reaches
every height 8 times sooner, and it is 8 times steeper. That trade is the
squiggly line theorem: **a squigglier curve passes closer to the data, it is
steeper by the same factor, and the loss at the start cannot tell the
difference.**

## Residual

![A straight starting model and five labelled points. Orange arrows go from the model's output up or down to each label; the residual is +1.41, -0.80, +0.06, +0.33, -1.17.](figures/prelim-residual.png)

The residual is what is still missing at the start: at each training point,
the label minus the model's output, `labels - A @ start`. Lean: `GET_RESIDUAL`.

*Think of it as* the to-do list training starts from. Its length, `‖residual‖`,
is how much there is to do.

## Travel

![Weight space with two weights. A blue line holds every weight vector that fits one training point. A green arrow goes from the start to the nearest point of the line, of length 1.52; a dashed line to another fit on the line is 1.88 long.](figures/prelim-travel.png)

For a model linear in its weights, the outputs on the training points are
`A @ weights`, where each column of `A` is one feature at the training points.
A **fit** is a weight vector whose outputs equal every label; usually there
are many, here a whole line of them. The **travel** is the distance from the
start to the nearest fit. Lean: `GET_TRAVEL`.

*Think of it as* the effort training spends. Gradient descent from the start
walks straight to that nearest fit (the green arrow), so the travel is how far
training moves the weights. A short trip changes the curve a little; a long one
can change it a lot between the training points, where no label holds it in
place.

## Strength and price

![Two weight-space pictures with the same residual of 1. Left: a long feature vector, strength 4, and the line of fits close to the start, travel 0.50. Right: a tiny feature vector, strength 0.0625, and the line of fits far away, travel 4.00.](figures/prelim-strength-price.png)

A **pattern** is a way the outputs on the training points could change, a list
with one number per point, scaled to length one. Its **strength** is how well
the features line up with it: the sum, over the features, of the squared
overlap, `‖A.T @ u‖²`. With one training point there is one pattern, and its
strength is the squared length of the feature vector.

The **price** of a pattern is what it costs in travel: to move the outputs by
`r` along a pattern of strength `s`, the nearest fit is `r / √s` away.
Lean: `travel_along_a_direction_equals_residual_over_root_of_strength`.

*Think of it as* a lever. A strong pattern is a long lever: a small move of the
weights changes the outputs a lot, so the trip is short (left, travel 0.5). A
weak pattern is a short lever: the weights must move far for the same change
(right, travel 4). At strength `10⁻¹⁰` a change of 1 costs a trip of 100,000.

## Kernel and the weakest strength

![Left: a heat map of the kernel for twelve training points, bright on the diagonal and with one bright off-diagonal pair for two close points. Right: two patterns as bars. All up has strength 12.7; up at one point and down at its close neighbour has strength 1.50; the weakest strength of all is 0.81.](figures/prelim-kernel-patterns.png)

The **kernel** is `K = A @ A.T`, one row and one column per training point.
Entry `(i, k)` says how much the features at points `i` and `k` agree. The
strength of a pattern `u` is `u @ K @ u`, and the patterns the kernel only
stretches (`K @ u = s * u`) are its eigenvectors, with the strengths as
eigenvalues.

The **weakest strength** is the strength of the hardest pattern of all: the
smallest squared singular value of `A`. Lean: `GET_WEAKEST_STRENGTH`.

*Think of it as* a table of who drags whom. Nudge the weights to move the
output at one point, and the kernel says how much every other point moves with
it. Two points whose features look alike (the bright pair off the diagonal)
are hard to pull apart: the pattern "up at one, down at the other" is weak,
1.5 against 12.7 for "all up". The weakest strength is the weakest link: if
any part of the residual lies along that pattern, the fit pays the highest
price for it. The double-descent note proves that the weakest strength is
smallest when the model has exactly as many features as training points.

## Where to go next

- [Chapter 4, nearness](04-nearness.md): nearest distance and reach, with the proofs.
- [Chapter 9](09-travel.md) and [chapter 10, the kernel](10-the-kernel.md): travel and the kernel.
- [Double descent](../docs/networks/double-descent.md): all of the second half at work.
- The [glossary](glossary.md): every Lean name of the book, with the file it is defined in.

Previous: [Preface](00-preface.md) · Next: [1. Two distances](01-two-distances.md)
