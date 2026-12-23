# The three predictions that failed through their wording, written again

Written on 23 Dec 2026, before [`false_vacuum_rewritten.ipynb`](false_vacuum_rewritten.ipynb) was written or run. This
file is not edited after the run. The first predictions are in
[`PREDICTIONS-false-vacuum.md`](PREDICTIONS-false-vacuum.md); their failures stand as failures.

The first run showed why each failed: a rule for counting zeros that dropped real sign changes where the wave is next
to nothing, an amplitude read at the top of the hump instead of past it, and a fit with the frequency of the equation
where the grid has a frequency of its own. A rewrite that only repeats the first run would confirm numbers that are
already known, so each of R1 to R3 is run on a landscape or a grid that was not used before. float64, one seed (0).

**R1. The count of zeros on a grid.** A state of the three-point problem is computed by the recurrence of the grid
equation from both walls, as ratios of neighbouring values, and the two runs are joined at the largest value of the
state from `eigh_tridiagonal`. A zero is a negative ratio. No value is dropped for being small. Prediction: for the
lowest 40 states of each of three landscapes, the `n`-th state (from 0) has exactly `n` negative ratios. The three:
the smooth landscape of the page; `30 × ((x/3)² − 1)² − 3 × (x/3)`; `40 × ((x/3)² − 1)² − 5 × (x/3)`; all on
`[−7, 7]` with 4 000 points. Control: the sign changes of the raw vector of `eigh_tridiagonal`, with no size floor, give
a count different from `n` for at least one of the 120 states.

**R2. What gets through the hump, read past its far edge.** On the two new landscapes of R1 (not the page's own): every
state at least 2 under the top of the hump with at least 90% of its squared size on the false side; the ratio of the
largest size past the right turning point to the largest size on the false side. Prediction: with at least 3 such states
on a landscape, the least-squares slope of the logarithm of the ratio against `−S` (`S` the integral of
`√(2 × (V − energy))` between the turning points) is between 0.7 and 1.3, on each landscape. Control: the old reading
(the largest size anywhere right of the top) gives a slope under 0.7 on at least one of the two.

**R3. The flat pieces with the grid's own frequency.** A new flat-pieces landscape: walls at ±4, false floor 3 on
`[−4, −1)`, hump 25 on `[−1, 1]`, true floor −7 on `(1, 4]`, 3 000 points. On each floor where a state (lowest 60) has an
energy at least 1 above the floor, the least-squares fit of `a sin(k x) + b cos(k x)` with
`k = (2 / step) × arcsin(√(2 × (energy − floor)) × step / 2)` leaves a root-mean-square residual under 1e-8 of the
state's largest size there. Control: with `k = √(2 × (energy − floor))` some fit leaves a residual above 1e-4.
