# Predictions for `false_vacuum.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after the run. What came
out is in the page [The false vacuum: a wave in two valleys](README.md) and in `false_vacuum_results.json`.

The ask (the author, 19 Dec 2026, about a picture of a ball in a shallow valley, a hump and a deeper valley): "the
picture is of double descent and if we unpack the underlying quantum mechanics we should observe squiggly lines." The
proofs are in [`FalseVacuum.lean`](FalseVacuum.lean). The checks C1 to C8 measure each proved formula on numbers; each
has a control that must fail. The hypotheses P1 to P7 are not proved and can fail. P3 is the reading of the author
turned into a number; the standard theory says it will fail, and it is run all the same.

Units: mass 1 and Planck's constant 1, so the equation is `−ψ'' / 2 + V ψ = E ψ`. float64. One seed (0).

## The two landscapes

**The flat-pieces landscape** (the model of the proofs). Walls at `x = −4` and `x = 4` (the wave is zero there). The
false valley has the floor 5 on `[−4, −1)`, the hump has the top 30 on `[−1, 1]`, and the true valley has the floor −5
on `(1, 4]`.

**The smooth landscape** (the picture). `V(x) = 30 × ((x / 3)² − 1)² − 5 × (x / 3)` on `[−7, 7]`, the wave zero at both
ends. Its false valley is near `x = −3`, its hump near `x = 0` and its true valley near `x = 3`; the notebook finds the
three places and their heights numerically and prints them.

Both are solved by finite differences on 4 000 evenly spaced points (the standard three-point second difference) with
`scipy.linalg.eigh_tridiagonal`, lowest 60 states. A zero of a state is a sign change between two neighbouring grid
points, and its place is found by linear interpolation. Sign changes in a stretch where `|ψ|` stays under 1e-10 of the
state's largest size are not counted (rounding).

## Checks of the proved formulas

**C1. On a flat floor the wave is a sine.** 1 000 random draws of amplitude, phase, floor in `[−5, 5]` and energy up to
20 above the floor. With `frequency = √(2 × (energy − floor))`, the formula `−bend / 2 + floor × wave = energy × wave`
holds with the bend `−frequency² × wave` (relative gap under 1e-12), and a centred second difference of the sine with
step 1e-4 agrees with that bend to 1e-5 (relative to `amplitude × frequency²`). Control: with
`frequency = √(energy − floor)` the equation is off by more than 1% in every draw.

**C2. The steepest slope is amplitude times frequency, and a deeper valley is squigglier.** Same draws. On 2 000 places,
`slope² + frequency² × wave²` equals `(amplitude × frequency)²` (relative gap under 1e-12) and `|slope|` never exceeds
`|amplitude| × frequency`. With a second floor drawn lower, the frequency is larger in every draw. Control:
`slope² + wave²` (without the `frequency²`) varies along the wave by more than 1% in at least 95% of the draws.

**C3. The wave in a valley obeys the squiggly line theorem.** 300 draws of amplitude in `[0.2, 2]`, energy minus floor
in `[0.5, 20]`, phase, and a data point with its label inside the band `[−amplitude, amplitude]`. The nearest distance
from the point to the curve (computed on a grid fine enough for the steepest slope, then refined) is at least
`vertical_error / √(1 + (amplitude × frequency)²)` and at most `π / frequency`, with an allowance of 1e-9. The vertical
error is reported next to every distance. Control: the lower bound with `1` in place of `√(1 + (amplitude × frequency)²)`
(a claim that the nearest distance is at least the vertical error) is violated in at least 50% of the draws.

**C4. Under a flat hump the wave is two exponentials and crosses zero at most once.** 1 000 draws of the two parts
(standard normal), energy and a top up to 30 above it. The equation holds with the bend `decay_rate² × wave` (relative
gap under 1e-12). On 4 000 places over a stretch of 6 decay lengths either side of 0, the wave changes sign at most
once in every draw. Control: a sine with the same rate as its frequency changes sign more than once on the same
stretch in every draw.

**C5. What gets through a flat hump.** 1 000 draws: the decaying wave a width further on is `e^(−rate × width)` times
what it was (relative gap under 1e-12), and a taller hump has a larger rate in every draw. Control: `e^(−rate² × width)`
is off by more than 1% in at least 95% of the draws.

**C6. The flat-pieces landscape, solved.** For every one of the lowest 60 states: (a) the `n`-th state, counted from 0,
has `n` zeros; (b) on each floor where the energy is at least 1 above the floor, a least-squares fit of
`a sin(k x) + b cos(k x)` with `k = √(2 × (energy − floor))` to the state on that floor leaves a root-mean-square
residual under 1e-3 of the state's largest size there; (c) for every state with an energy at least 1 under the top of
the hump, the state has at most one zero on the hump, and a fit of the two exponentials with the proved rate leaves a
residual under 1e-3. Control for (b): the fit with the frequency of the other valley leaves a residual above 1e-2 in at
least 90% of the cases.

**C7. More trial waves never raise the lowest energy.** The smooth landscape. Trial waves: the first `N` sines
`sin(j π (x + 7) / 14)`, `j = 1..N`, for `N = 1..80` (the Rayleigh-Ritz method: the lowest eigenvalue of the `N × N`
matrix of the energy in this basis, the integrals done on the grid). The lowest energy never rises from `N` to `N + 1`
(allowance 1e-9), and at `N = 80` it is within 1e-3 of the finite-difference ground energy. Control: with `N` sines
picked at random from the first 80 (a new pick at every `N`, so the families are not nested), the lowest energy rises
at least once.

**C8. The resting place of noisy descent is a wave at energy zero.** The smooth landscape as a loss, temperature 5.
(a) For `wave = e^(−loss / (2 × temperature))`, a centred second difference agrees with `wave_potential × wave`,
`wave_potential = slope² / (4 temperature²) − curvature / (2 temperature)`, to 1e-5 of the largest value. (b) The
lowest eigenvalue of `−temperature × d²/dx² + temperature × wave_potential` on the grid is 0 to within 1e-3, and its
state is `e^(−loss / (2 temperature))` up to a factor (relative gap under 1e-3). Control: with the sign of the
curvature term flipped the lowest eigenvalue is further than 0.1 from 0.

## Hypotheses

**P1. The quantum mechanics of the picture is made of squiggly lines.** The smooth landscape, lowest 40 states.
(a) The `n`-th state has `n` zeros, for every one of the 40. (b) Take every pair of neighbouring zeros that lie on the
same side of the hump, in the part where the energy is at least 3 above the landscape at both zeros. The measured local
frequency `π / (distance between the two zeros)` is within 10% of `√(2 × (energy − V(midpoint)))` for at least 90% of
such pairs. P1 holds if (a) and (b) both do.

**P2. Under the hump there is no squiggle.** For every one of the 40 states whose energy is at least 2 under the top of
the hump, the state has at most one zero between the two places where the landscape crosses its energy on either side
of the hump.

**P3. The reading "the picture is double descent", as a number.** At the peak of double descent the fit is at its
steepest (P4 measures that). If the picture is a double descent curve and the squiggles of the wave are what is under
it, the wave should be at its squiggliest at the hump. Take the states with an energy at least 3 above the top of the
hump (they squiggle everywhere). For each, measure the local frequency (from the two zeros nearest the place) at the
top of the hump, at the floor of the false valley and at the floor of the true valley. P3 holds if the frequency at the
hump is the largest of the three in at least 90% of these states. The first theorem of `FalseVacuum.lean` says the
opposite for flat pieces (lowest frequency where the landscape is highest), so the expected outcome is that P3 fails.

**P4. In the book's own double descent, the steepest fit is at the peak.** Twenty inputs evenly spread on `[0, 1)` with
the labels `sin(2 π x) + 0.3 × noise` (standard normal noise), features `sin(2 π j x)` and `cos(2 π j x)` for
`j = 1..p / 2` with `p = 2, 4, ..., 80`, the fit with the smallest weights (`numpy.linalg.lstsq`), the test error on
2 000 new inputs against the clean `sin(2 π x)`, mean over 20 draws of the noise. The test error has its largest value
at `p` between 16 and 24, and the steepest slope of the fit (on 2 000 inputs) has its largest value within 4 of the same
`p`.

**P5. The amplitude that gets through the hump is the exponential of the summed decay rate.** The smooth landscape.
Take every state with an energy at least 2 under the top of the hump and with at least 90% of its squared size on the
false side of the top. The ratio of its largest size on the true side to its largest size on the false side, against
`e^(−S)` with `S` the integral of `√(2 × (V − energy))` across the hump: the least-squares slope of the logarithm of the
ratio against `−S` is between 0.7 and 1.3. Testable only if there are at least 3 such states.

**P6. The time a noisy ball spends in the false valley is one over the first nonzero energy of the wave problem.**
The smooth landscape as a loss, temperature 5, 4 000 walkers started at the floor of the false valley, the update
`x ← x − step × slope(x) + √(2 × step × temperature) × noise` with `step = 0.001`, until each has first reached the
floor of the true valley (or 400 time units). The mean time is within 30% of `1 / λ₁`, where `λ₁` is the second-lowest
eigenvalue of the operator of C8. Reported with no prediction: Kramers' formula
`2 π / (√(curvature at the floor × |curvature at the top|)) × e^(barrier / temperature)`.

**P7. Against time the mean loss comes down twice and has no hump.** 4 000 walkers started at `x = −4.5`, same update,
60 time units. The mean loss over the walkers, averaged over blocks of 0.5 time units, never rises from one block to
any later block by more than 5% of its total fall. Reported with no prediction: the loss of three single walkers
against time, and the share of walkers on the true side against time.

## What is printed

For each check: the measured gap, pass or fail, and that its control failed as it should. For each hypothesis: its
numbers and `held`, `failed` or `not testable`. Nothing else is concluded in the notebook.
