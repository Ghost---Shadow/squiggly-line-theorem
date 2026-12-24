# Predictions: a chain of beads settling on a one-line egg carton

Written on 23 Dec 2026, before `the_kink.ipynb` was run. The Lean theorems of `Kink.lean` are
about the continuous chain. The notebook uses separate beads, so none of the four predictions
below follows from them.

**Setup.** Beads at `x = -10, -10 + h, ..., 10`. The first bead is held at 0 and the last at one
full turn. The cost is the sum over springs of `(stretch)^2 / (2h)` plus the sum over beads of
`h * (1 - cos(position))`. The beads start on a straight ramp and move down the slope of the cost
until the largest net force on a free bead, divided by `h`, is below `1e-8`. No noise, so there
are no seeds. CPU, numpy.

The formula is `4 arctan(exp(x - middle))`, with `middle` the place where the settled chain
passes half a turn.

| | prediction | passes if |
|---|---|---|
| K1 | with stiff springs, `h = 0.1`, the settled chain is the formula | largest difference over all beads at most 0.01 radian |
| K2 | the settled chain at `h = 0.1` costs 8 | cost between 7.99 and 8.01 |
| K3 | the difference shrinks like `h^2`: halving `h` from 0.2 to 0.1 divides it by about 4 | ratio between 3 and 5 |
| K4 | with loose springs, `h = 2`, the chain leaves the formula | largest difference at least 0.1 radian |

Stop rule: one run of each `h` in {0.05, 0.1, 0.2, 0.5, 1, 2}. No threshold is changed afterwards.
