# How many different features a ReLU layer has at the training points

**In the repository:** the plan is item R1 of
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md), "The ReLU case". Double
descent for waves is in [`../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md`](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) and
the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md). The dense ReLU runs this page explains were taken out of
that note on 6 Dec 2026 to be redone; their text is in the git history (`f0453c4^`). There is no
Lean for this page.

> **Why it matters.** Adding ReLU units does not always add new ways of fitting the data. This page
> counts how many different features the units give at the training points.
>
> **Where it fits.** The Parameters claim, checked for one layer on one input. It closes the pages on
> folds, before [Double descent](../../connection-to-double-descent/double-descent/README.md).

Written on 8 Dec 2026, as the plain English that comes before the notebook. Each claim is marked
**argued** (a proof in words on this page, not checked by Lean), **measured** or **open**.

> On one input, a ReLU unit facing left and one facing right with the same bend differ by a
> straight line. So, apart from straight lines, a unit is one link between the two training
> points next to its bend, and the number of different features is a count of links on a chain.

## The setting

One input. `n = 20` training inputs, sorted: `x_1 < ... < x_n`. A hidden unit is
`relu(a (x - t))`: its **bend** is at `t`, and it **faces right** if `a > 0` (it is zero to the
left of the bend) and **faces left** if `a < 0`. Only the output weights are fitted. The **rank**
is the number of linearly independent columns of the feature matrix at the training inputs: the
number of really different features. A fit of every label needs rank `n`.

The `n` inputs cut the line into **gaps**: gap `g` lies between `x_g` and `x_(g+1)`, gap 0 is to
the left of all the points and gap `n` to the right.

## Statement 1: what one unit is, at the training points (**argued**)

A unit facing right with its bend in gap `g` is zero at the points `1 .. g` and is the straight
line `a (x - t)` at the points `g+1 .. n`.

- Bend in gap `n`, facing right (or gap 0, facing left): zero at every point. A **dead** unit.
- Bend in gap 0, facing right (or gap `n`, facing left): a straight line at every point.
- All units facing right with bends in one gap lie in a space of two features (`1` and `x` on
  the points to the right), or of one feature if only one point is to the right. A third unit in
  the same gap, facing the same way, adds nothing.

## Statement 2: left and right differ by a straight line (**argued**)

`relu(-(x - t)) = relu(x - t) - (x - t)`. So a unit facing left is the unit facing right with
the same bend, minus a straight line.

*By hand.* Bend at `t = 0`. Facing right: `0, 0, 1, 2` at `x = -2, -1, 1, 2`. Facing left:
`2, 1, 0, 0`. The difference is `-2, -1, 1, 2`, which is `x`.

## Statement 3: apart from straight lines, a unit is a link on a chain (**argued**)

Take the **bend of a list of values** at an inner point `i` (`2 <= i <= n-1`): how much the slope
from `x_i` to `x_(i+1)` differs from the slope from `x_(i-1)` to `x_i` (the second difference).
A straight line has bend zero at every inner point. A unit with its bend in gap `g` has a
non-zero bend only at the inner points next to that gap, `g` and `g+1`, whichever way it faces.

So, counting features **apart from straight lines**, draw the `n - 2` inner points as a chain.
A unit with its bend in gap `g`, for `2 <= g <= n-2`, is a **link** between inner points `g` and
`g+1`. A unit in gap 1 or gap `n-1` is a **loose end** tied to the first or the last inner
point. Units in gap 0 or gap `n` are not on the chain at all.

Two links between the same two points, from two different bends, give two different features;
a third gives nothing new. In a connected piece of the chain with `v` points and `e` links and
loose ends, the number of different features is `min(e, v)`: a piece with no doubled link and no
loose end is a tree, and has one feature fewer than its points.

    chain_count = sum over the connected pieces of min(links, points)

*By hand.* `n = 6`, so four inner points `2, 3, 4, 5`. Three units with bends in gaps 2, 3, 3.
The links are `2–3`, `3–4`, `3–4`. One piece with points `2, 3, 4` and three links:
`min(3, 3) = 3`. Point 5 is alone with no link: 0. The chain count is 3.

## Statement 4: the rank is the chain count plus at most two (**argued**)

The rank is the chain count plus the number of independent straight lines that the features can
make, which is 0, 1 or 2 (the two straight lines are `1` and `x`), and it is never more than `n`:

    chain_count  <=  rank  <=  min(n, chain_count + 2).

Straight lines come from three places: a unit that is a straight line at the points
(Statement 1); a left and a right unit that are tied together on the chain, by Statement 2; and
two units facing right in gap 1 (or left in gap `n-1`), which make `x - x_1` (or `x - x_n`). An
estimate that is easy to count, after two tidying steps:

- drop any third unit that faces the same way in the same gap (it adds nothing);
- units facing left in gap 1 are all the same feature (non-zero at `x_1` only), so keep one; the
  same for units facing right in gap `n-1`.

Then `spare_links` is the total of `links - points` over the pieces that have more links than
points **and** can make a straight line: pieces that hold units facing both ways, or a unit
facing right in gap 1, or a unit facing left in gap `n-1`. The number of straight lines is
estimated as the smaller of 2 and `straight_units + spare_links`. This estimate can be one too
high; an example is two units facing right in each of two neighbouring gaps and one facing left
in the next, where the spare link is among the units facing right and makes no straight line.
The exact count is not simple and is not given.

    estimate = min(n, chain_count + min(2, straight_units + spare_links))

## Why the rank is slow

To reach rank `n` the chain needs every inner point covered: `n - 2` different features from
links. A link only helps where a point is still missing one, and bends fall into gaps at random,
many into the wide gaps and few into the narrow ones. This is the coupon collector's count, with
unequal coupons (the gap widths), and with a second copy of a coupon still worth something.

**A correction to the proposal.** Its item R1 counts "two new features per gap and orientation".
By Statement 2 that is too many: the two orientations in a gap share the same two chain
features, and differ only in straight lines, of which there are two in all. Counted per
orientation, 20 units in 38 bins would nearly all count, a rank near 19. The measured median
rank at 20 units was 14 (**measured**, 6 Dec 2026, in the removed runs).

## What was measured

[`relu_rank.ipynb`](relu_rank.ipynb), with the predictions written
before it existed
([`PREDICTIONS-relu-rank.md`](PREDICTIONS-relu-rank.md)). 300 data
sets for each number of units, two starts (bends spread over the data; the standard start).
All **measured**, and all four predictions hold.

![Diagram, a schematic and not a measurement: six training points with unit bends in gaps 2, 3 and 3, drawn as the chain of inner points 2 to 5 with three links; beside it a unit facing right and a unit facing left with the same bend, and the straight line that is their difference.](relu-rank-diagram-chain.png)

- **The bounds of Statement 4 held in every draw**: 0 of 11,700 outside
  `chain_count <= rank <= min(20, chain_count + 2)`.
- **The estimate is the rank, nearly always**: never too low, equal in 99.79% of the draws with
  spread bends (one too high in the other 13) and in every draw of the standard start.
- **The medians agree at every number of units**, for both starts.
- **The count per orientation overshoots**: a median of 17 against a rank of 14 at 20 units.

| units | rank, spread | chain count, spread | rank, standard | chain count, standard |
|---|---|---|---|---|
| 20 | 14 | 12 | 10 | 8 |
| 65 | 19 | 17 | 17 | 15 |
| 257 | 20 | 18 | 20 | 18 |

(medians of 300 data sets; the estimate equals the rank in every cell)

![Graph of the measured median rank against the number of ReLU units on a logarithmic axis, for bends spread over the data and for the standard start, with the median estimate lying on it, the median chain count two below it, and for the spread start the count per orientation, which reaches 20 at about 25 units while the rank reaches 20 only at 97.](relu-rank-measured-and-counted.png)

So the rank of this layer is a count on a chain, and the threshold "as many different features
as points" is at 97 units for spread bends and 257 for the standard start, not at 20. Whether
that rank predicts where the test error peaks is the next section.

## Does the rank predict the peak?

All **measured**, in [`relu_rank_and_the_peak.ipynb`](relu_rank_and_the_peak.ipynb), with
[predictions written first](PREDICTIONS-relu-rank-and-the-peak.md). 20 training points, label noise
0.2, the nearest fit, medians of 300 data sets, one seed. `P*` is the first number of units at which
the median rank is 20; the *peak size* is the number of units with the largest median test error.

| family | `P*` | peak size | peak size / `P*` |
|---|---|---|---|
| one input, standard start | 177 | 94 | 0.53 |
| one input, spread bends | 90 | 58 | 0.64 |
| one input, spread bends, with `1` and `x` added | 90 | 58 | 0.64 |
| standard normal units and inputs, `d` = 1 | 120 | 67 | 0.56 |
| `d` = 2 | 22 | 21 | 0.95 |
| `d` = 5 | 20 | 20 | 1.00 |
| `d` = 10 | 20 | 20 | 1.00 |
| `d` = 20 | 20 | 20 | 1.00 |

![Eight graphs of the median test error against the number of ReLU units, one per family, with the point where the rank reaches 20 and the peak marked. On one input the error is a broad hump whose top comes before the rank reaches 20; from two input dimensions up it is a sharp spike at about 20 units, where the two marks coincide.](relu-rank-does-it-predict-the-peak.png)

- **From two input dimensions up, yes.** The peak is within one grid step of `P*`, and both move to
  20 units as `d` grows. At `d` = 10 and 20 the sharp peak at 20 is back (test error 32 and 23 at the
  peak, below 1 at 10 and at 65 units).
- **On one input, only roughly.** The prediction that the peak size lies within a factor of 1.5 of `P*` in
  every family **failed** in all four one-input rows. No row is outside a factor of 2, so the stop rule
  that would call the reading false is not met.
- **The one-input hump has a flat top, so its peak is poorly placed.** In the three rows with inputs
  uniform on [-1, 1] the error at `P*` is within 3 per cent of the error at the peak size; with normal
  inputs on one axis it is 27 per cent lower.
- The proposal fixed no target for `d` inputs. Here it is `0.8 sin(1.5 pi u . x)` for a random unit
  vector `u`, a choice of this page.

So a count of units does not say where the peak is, and the rank says it well except where the rank
creeps up slowly, as it does on one input.

## The whole spectrum at 513 units

The second reading of the flat ReLU curve was that ReLU sums make the fast patterns very weak, so that
the noise is expensive to fit. The test (**measured**, same notebook): the strengths (the eigenvalues
of `K = A @ A.T`) of four families with 513 columns, and the *fall-off*, the 10th largest strength over
the smallest.

| family | test error | travel | smallest strength | fall-off |
|---|---|---|---|---|
| waves scaled by `1/k` | 0.068 | 3.1 | 0.010 | 40 |
| flat waves | 0.31 | 0.17 | 196 | 1.3 |
| ReLU, spread bends | 0.55 | 55 | 6.1e-6 | 5,900 |
| ReLU, standard start | 0.65 | 75 | 3.9e-6 | 8,200 |

The smallest strength alone does not order the families: the flat waves have by far the largest and
are not the best. The fall-off does not order them either: the prediction that it does in at least
three of four places **failed** (two of four), because the flat waves have the smallest fall-off and
only the second smallest error. The reading that the fall-off of the strengths decides the test error
is therefore **failed** as stated. What survives is narrower: leaving out the flat waves, a faster fall
goes with a larger error (three families, so this is an observation and no more).

## Two repairs

Spread bends, 513 units (**measured**, same notebook; both predictions held).

| fit | test error | vertical residual at the data | travel |
|---|---|---|---|
| nearest fit | 0.55 | 2e-14 | 55 |
| each column scaled to length 1, nearest fit | 2.2 | 7e-15 | 1,200 |
| ridge, `lambda` = `10^-3` times the largest strength | 0.036 | 0.22 | 0.66 |

![Left: the median strengths of four feature families on a logarithmic axis, the flat waves level, the 1/k waves falling slowly, the two ReLU families falling by many powers of ten. Right: median test error at 513 as bars, with the line of predicting zero: the ridge and the 1/k waves are far below it, the flat waves at it, the two ReLU fits above it, and the column-scaled fit far above.](relu-rank-spectrum-and-repairs.png)

The ridge repairs the layer: the error falls from 0.55 to 0.036, and the curve no longer passes through
the noisy labels. That the travel stays under `|y| / (2 √lambda)` is the cap of
[weight decay](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md) on one
pattern, seen here on the whole travel (largest ratio to the cap 0.87 in 300 data sets). Scaling the
columns makes things worse. A likely reason (**argued**) is that it changes the size of the features and
not the dependence between them.

## What is not shown

- That the peak follows the rank in any generality: eight families, one seed, 20 points (**open**). On
  one input the peak comes at about 0.6 of the size at which the median rank is full, and no
  explanation for the factor is given here. What stands in the way: the test error depends on the whole
  spectrum and on how the labels lie along it, and the rank is one number that ignores both.
- What does order the test error at 513 units (**open**). The fall-off of the strengths failed as that
  number.
- Statements 1 to 4 are argued in words and are not in Lean. The notebook found no draw
  against them, which is not a proof.
- The expected chain count as a closed formula in `P`. It depends on the gap widths; the
  notebook computes it by drawing.
- The rank count of this page in more than one input dimension, where a bend is a line or a plane and
  not a point. The ranks of the table above are measured, not counted.

## Our contributions

No new theorem: this page counts the rank of a matrix of linear splines on one input, a subject of classical spline theory. What is added here is measured numbers.

- **Known.** The values of one-input ReLU units at the training points form a linear spline collocation matrix; when such a matrix has full rank is the subject of the Schoenberg and Whitney theorem (1953). The chain count here is an elementary count for this matrix, argued in words and not claimed as new.
- **Known.** Covering every gap by random bends is a coupon collector problem with unequal coupons.
- **New measurement.** With 20 training points, the median rank of 20 ReLU units is 14 for bends spread over the data and 10 for the standard start; rank 20 is reached at 97 and 257 units. Medians of 300 data sets. **measured**.
- **New measurement.** The number of units with the largest median test error is 0.95 to 1.00 times the number at which the median rank is full for 2 to 20 inputs, and 0.53 to 0.64 times it on one input (20 points, 300 data sets, one seed). **measured**.
- **Negative result.** The prediction that the fall-off of the kernel's eigenvalues orders the test error of four feature families at 513 columns failed (two places of four). **failed**.
- **Known.** A ridge repairs the flat ReLU curve: test error 0.036 against 0.55 for the nearest fit. **measured**.
