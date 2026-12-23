# The squiggly line and the Riemann zeta function

**Proofs:** [`PrimeWaves.lean`](../the-waves-of-the-primes/PrimeWaves.lean).

> **Why it matters.** A link between two famous squiggly lines is easy to overstate. This note writes
> down what is and is not being said.
>
> **Where it fits.** The note behind [The waves of the primes](../the-waves-of-the-primes/README.md), an
> aside.

Written 24 Nov 2026. This note looks for a connection between the squiggly
line theorem and the Riemann hypothesis. It does not say the two are
equivalent, and nothing here is a step towards the hypothesis. The section
"What the connection does not say" is part of the result.

Each statement is marked:

- **proved**: checked by Lean in the file above;
- **cited**: a published theorem. I read it in a survey or on Wikipedia, not
  in the original paper. The source I read is named;
- **checked**: a number computed for this note;
- **recollected**: from memory, not checked against a source.

## Words used

- A **label** is a value on the vertical axis: a height that a curve may or
  may not pass through.
- The **band** of a wave is the range of labels between its lowest and its
  highest possible value.
- A curve **covers** a band **within a reach** if, near every input and for
  every label of the band, there is an input at most the reach away where
  the curve has exactly that label.
- A **warp** moves each input to another input. Nothing else is asked of it:
  it need not be smooth or even continuous.
- A **torus** here is the set of positions of several clock hands at once.
  With two hands it is a square whose opposite edges are joined.

## The picture: the zeta function is a sum of waves

The Riemann zeta function is the sum

    zeta(s) = 1/1^s + 1/2^s + 1/3^s + ...

for a complex number `s` whose real part is above 1. Walk up a vertical
line: fix the real part `σ` and let the height `t` grow, `s = σ + i t`. One
term of the sum is then

    1/n^s = n^(-σ) * (cos(t log n) - i sin(t log n)).

So as a function of the height, each term is a wave. Its amplitude is
`n^(-σ)` and its frequency is `log n`. The zeta function on a vertical line
is a sum of waves: one squiggly line for its real part and one for its
imaginary part. (**recollected**; this is the definition written out.)

This repository already studies sums of waves. The chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) of the book takes
frequencies at random, and
[`SineCloser.lean`](../../the-squiggly-line-theorem/the-sine/SineCloser.lean) proves
the squiggly line theorem for one wave. What is different here is where the
frequencies come from. They are not random and not learned. They are the
logarithms of the whole numbers.

A whole number is a product of primes in exactly one way, so `log n` is a
sum of logarithms of primes. Every frequency in the sum is built from the
frequencies `log 2, log 3, log 5, ...` of the primes. Think of each prime as
a clock hand that turns at the speed `log p`. Then the whole sum is driven
by the prime clocks. Euler's product formula says the same thing: the zeta
function is a product of one factor for each prime, and the factor of `p`
depends on the height only through the hand of the clock of `p`.
(**recollected**)

## What is proved here

All eight statements are in
[`PrimeWaves.lean`](../the-waves-of-the-primes/PrimeWaves.lean).
They are about the waves of two different primes `p` and `q`. The
amplitudes `A` and `B` below are not negative.

1. **The two clocks never line up again**
   (`ratio_of_prime_logs_is_irrational`, **proved**). The ratio
   `log q / log p` is not a fraction. If it were `a / b`, then
   `q^b = p^a`, and one number would be a product of primes in two ways.

2. **The two clocks reach every pair of positions**
   (`two_prime_clocks_reach_every_pair_of_phases`, **proved**). Choose any
   position for each hand and any tolerance. At some height the first hand
   is exactly at its position and the second is within the tolerance of its
   position. This is Kronecker's theorem of 1884 for two frequencies. The
   proof uses a theorem already in Mathlib: steps of an irrational size
   round a circle come near every point. It says that such a height
   exists. It does not say how often such heights occur.

3. **The sum of the two waves takes every label inside its band**
   (`two_prime_wave_takes_every_label_inside_its_band`, **proved**). Take

       wave(t) = A cos(t log p) + B cos(t log q).

   It always stays between `-(A + B)` and `A + B`
   (`two_prime_wave_stays_inside_its_band`, **proved**). And for every label
   strictly between those two numbers there is a height where the wave has
   exactly that label. In the words of
   [`Oscillation.lean`](../../the-squiggly-line-theorem/nearness/Oscillation.lean),
   the wave covers its band. With `A = p^(-σ)` and `B = q^(-σ)` the wave is
   the real part of the two terms `1/p^s + 1/q^s` of the sum over primes.

4. **It does so within a fixed distance of every height**
   (`two_prime_wave_covers_a_narrower_band`, **proved**). Take any band
   strictly inside the full band, from `-c` to `c` with `0 <= c < A + B`.
   (The Lean statement also allows a negative `c`, for which the band is
   empty and the statement says nothing.)
   There is a distance, the reach, such that within the reach of every
   height the wave takes every label of that band. This is exactly
   `COVERS_WITHIN`, the hypothesis that the covering bound and the warp
   theorem of this repository ask for. The proof gets the reach from the
   compactness of the circle, so it gives no number for it.

5. **So any target in that band is fitted exactly after a bounded warp**
   (`two_prime_wave_fits_any_target_after_a_bounded_warp`, **proved**). Give
   any function whose values lie in the narrower band. Move each input by at
   most the reach, and the sum of the two prime waves has exactly the
   target's value there. This is
   `covering_model_fits_any_target_after_a_small_warp` applied to the primes. It adds little to
   statement 4: the warp may be any function, with no smoothness asked,
   and the reach has no number. It has the same shape as universality
   (a target is matched by moving the input) and is far weaker.

6. **The wave is as steep as its frequencies**
   (`two_prime_wave_slope_is_at_most_amplitudes_times_frequencies`,
   **proved**). Its slope is at most `|A| log p + |B| log q`. A larger prime
   has a larger frequency, so its wave may be steeper. Nothing here proves
   that a larger prime brings the wave closer to data.

7. **The squiggly line sandwich holds for the prime wave**
   (`two_prime_wave_is_near_the_data_and_pays_the_slope_tax`, **proved**).
   For data whose labels lie in the narrower band, the wave passes within
   the reach of every data point, and the vertical error is at most
   `sqrt(1 + slope^2)` times that nearest distance. These are the two bounds
   of the squiggly line theorem, with the primes put in. The reach here is
   one fixed number with no formula. The theorem for a single wave says
   more: its reach is `π / frequency`, so it shrinks as the wave gets
   squigglier. That part is not proved for the prime wave.

8. **The control: clocks that do line up miss part of their band**
   (`commensurate_wave_misses_part_of_its_band`, **proved**). With
   frequencies 1 and 2 the sum `cos t + cos 2t` never goes below `-9/8`,
   though its band goes down to `-2`. So statement 3 is false for these two
   frequencies. What statements 2 to 5 and 7 use about the primes is only
   that the ratio of the two frequencies is not a fraction (statement 1).
   The control is one inequality about one pair of frequencies. It is not
   a theorem about every pair with a common period.

Two numbers to go with this (**checked**, by evaluating the waves on a fine
grid with a one-off script; they are not in the notebook): the smallest
value of `cos t + cos 2t` is `-1.125`. The smallest value of
`cos(t log 2) + cos(t log 3)` for heights up to 20,000 is `-1.999998`, at a
height near 16,457.

## Where the prime clocks are used: Voronin's theorem

**Voronin's universality theorem** (**cited**; Voronin 1975, as stated in
Theorem 1 of Matsumoto's survey, arXiv 1407.4216, and on Wikipedia, "Zeta
function universality"). Take a compact set `K` with connected complement
inside the strip where the real part of `s` is between 1/2 and 1. Take any
function `f` that is continuous on `K`, analytic inside it, and has no zero
on `K`. Then for every tolerance `ε`, the heights `τ` at which

    |zeta(s + iτ) - f(s)| < ε   for every s in K

make up a positive share of all heights. Voronin's first version was for a
disc of radius below 1/4 with its centre at 3/4.

In plain words: slide a window up the strip. What the zeta function does
inside the window comes as near as you like to any target function without
zeros, and it does so again and again. One squiggly curve passes close to
every such target.

The proof moves the prime clocks. The survey's words: "since {log p} is
linearly independent over Q, we can apply the Kronecker-Weyl approximation
theorem." That theorem is stronger than statement 2 in two ways. It is for
all the primes at once, in place of two. And it says that the good heights
are a positive share of all heights, where statement 2 says only that one
exists. So the Lean file holds a small special case of one tool that the
proof uses. The proof needs much more: the stronger form of that tool, a
step that replaces the zeta function by a finite product over primes, and
a step about rearranging series in a space of functions. None of that is
here.

### How this sits beside the squiggly line theorem

| | The squiggly line theorem | Voronin's theorem |
|---|---|---|
| The curve | a wave of frequency `w` | the zeta function on a window of the strip |
| What it gets near | every label in its band | every analytic target with no zero |
| How | move the input by at most `π / w` | shift the height by `τ` |
| Exact or near | exact (`sine_fits_any_target_in_its_band_after_a_small_warp`) | within `ε` |
| The move | a different small move for each input | one shift for the whole window |
| How far | at most `π / w`, shorter for a squigglier wave | no small bound is known |

Both say that nearness is used by moving the input, not the output. For a
single wave in this repository the move is small and is different for each
input. (For the sum of two prime waves the move is bounded, with no number
for the bound.) In Voronin's theorem the move is one shift for the whole
window, and it is not small. One
effective result (**cited**, from the same Wikipedia page, credited there to
Garunkštis) bounds the first good height for a tiny disc by
`exp(exp(10 / ε^13))`.

## Where the Riemann hypothesis comes in

The Riemann hypothesis says that the zeta function has no zero whose real
part is above 1/2. (The zeros of interest lie in the strip between 0 and 1,
and the hypothesis puts them all on the line 1/2.)

**The target must have no zeros, and the reason is about zeros of the zeta
function.** A function that is close enough to a function with a zero
inside the window has a zero there too. So if the zeta function came close,
at a positive share of heights, to a target with a zero, it would have very
many zeros to the right of 1/2. It is known, without assuming the Riemann
hypothesis, that it has too few zeros there for that. So the condition on
the target holds whether or not the hypothesis is true; it does not depend
on it. (**recollected**: the first step is Rouché's or Hurwitz's theorem, and
the count of zeros is the kind of result proved by Bohr and Landau. I have
not checked either against a source. Wikipedia makes the weaker remark that
under the hypothesis the zeta function has no zeros in the strip and so
could not approximate such a target.)

**Bagchi's theorem** (**cited**; B. Bagchi, thesis, Indian Statistical
Institute, 1981, and "Recurrence in topological dynamics and the Riemann
hypothesis", Acta Math. Hungar. 50 (1987), 227 to 240. I read the statement
in Theorem 20 of Matsumoto's survey as summarised, and in arXiv 1812.11729
and 1405.1553; I did not read Bagchi's papers.) The Riemann hypothesis is
true if and only if the zeta function comes close to **itself** in this
way: for every such set `K` and every `ε`, the heights `τ` at which

    |zeta(s + iτ) - zeta(s)| < ε   for every s in K

make up a positive share of all heights.

One direction is short. If the hypothesis is true, the zeta function has no
zero in the strip, so it is itself an allowed target in Voronin's theorem.
(**recollected** reasoning; the other direction uses known bounds on how many
zeros can lie to the right of 1/2.)

So here is the connection in one sentence. **By Bagchi's theorem, the
Riemann hypothesis can be restated as a statement about nearness for one
squiggly curve: the curve of the zeta function passes close to itself again
and again.** The restatement is as hard as the hypothesis. What this
repository shares with it is the kind of statement (a squiggly curve, a
target, nearness reached by moving the input) and one elementary tool, the
prime clocks of statement 2. It shares no route to a proof.

## What the connection does not say

- **It is not progress on the Riemann hypothesis.** What is proved here is
  Kronecker's theorem for two frequencies, which is from 1884, in the form
  that says a good height exists, and consequences of it for a sum of two
  waves. Voronin's and Bagchi's theorems
  are cited, not proved here. Bagchi's theorem restates the hypothesis. It
  has not led to a proof.
- **The squiggly line theorem is about something else.** It compares a
  smooth curve with a squiggly one against data, with the amplitude held
  fixed: the squigglier curve is closer and steeper, and the loss does not
  change. The Riemann hypothesis is about where one function is zero. No
  statement of this repository about nearness, slope or loss implies
  anything about those zeros.
- **The sum of waves is only literal to the right of 1.** The sum
  `1/1^s + 1/2^s + ...` converges only when the real part of `s` is above 1.
  Voronin's theorem and the hypothesis are about the strip between 1/2 and
  1, where the zeta function is defined in another way. There the picture
  of prime clocks is a guide to the proof, not a formula.
- **The Lean statement is weaker than the pictures.** It is for two primes.
  It proves that a reach exists and gives no number for it. The warp it
  gives is a different move for each input, where Voronin's theorem has
  one shift for a whole window. It says nothing about the zeta function
  itself.
- **The words are the same and the objects differ.** "Covers", "near" and
  "move the input" mean points of a graph in this repository and functions
  on a window in Voronin's theorem.

## The measurement: how far must the clocks run?

The Lean statement says a good height exists. It does not say how high. The
notebook `book/connection-to-famous-problems/the-waves-of-the-primes/prime_clocks.ipynb` measures that. This
section was written and pushed on 24 Nov 2026 **before** the notebook was
run. The verdicts are added below it afterwards and the predictions are not
edited.

**What is measured.** The clock of the prime `p` is at the angle `t log p`,
taken round the circle. For the first `N` primes the clocks together are a
point on a torus with `N` angles, and the height `t` draws a line on it. The
distance from that point to a target is the usual straight-line distance
between the `N` angles, each difference taken the short way round.

**What I had already seen when writing this:** the two numbers in "What is
proved here" (the smallest values of the two sums of waves up to height
20,000), and nothing else.

- **M1, two clocks, the rate.** Let `gap(T)` be the largest distance from
  any point of the torus to the line drawn up to height `T`, for the primes
  2 and 3. A line of length `T` on a torus of fixed area leaves strips of
  width about `area / length`, so I predict `gap(T)` falls like `1 / T`:
  the fitted slope of `log gap` against `log T`, for `T` from 30 to 30,000,
  is between -1.3 and -0.7. The prediction fails if the slope is outside
  that range.
- **M2, the control.** For frequencies 1 and 2 the line closes after one
  turn, and the nearest it comes to the target `(π, π)` is
  `π * sqrt(0.2) = 1.405` (from the formula: minimise
  `(t - π)^2 + (2t - π)^2`). I predict the measured nearest distance stays
  at or above 1.40 for every `T` up to 30,000, while for the primes 2 and 3
  it is below 0.01 by `T` = 30,000. The prediction fails if either number is
  on the wrong side.
- **M3, more primes cost more.** For the first `N` primes, `N` from 2 to 5,
  take 40 random targets and for each the first height at which all `N`
  clocks are within distance 0.3 of the target. A ball of radius 0.3 is a
  smaller share of the torus for each added prime, so I predict the median
  first height grows by a factor of at least 3 with each added prime. I also
  predict each median is within a factor of 3 of the volume estimate
  `torus volume / (cross-section of the ball * speed) * ln 2`, where the
  speed is `sqrt(sum of (log p)^2)` and the cross-section is the volume of a
  ball of radius 0.3 in `N - 1` dimensions. The prediction fails if any
  factor between neighbours is below 3, or any median is off the estimate by
  more than a factor of 3.

**Stop rule.** No height above 5,000,000 is searched. A target not reached
by then is reported as not reached, and a median that would need such a
target is reported as not measured, not as a number. The sampling step in
height is chosen so that the answer does not change by more than 2% when the
step is halved; the notebook prints that check. The same rule is used for
every `N` and every pair of frequencies. No setting is tuned after seeing a
result.

**Why this matters for the connection.** If M3 holds, the height needed
grows fast with the number of primes. That is the measured side of the
statement that Voronin's theorem gives no useful bound on the height.

### What was measured (24 Nov 2026)

The notebook is
[`book/connection-to-famous-problems/the-waves-of-the-primes/prime_clocks.ipynb`](../the-waves-of-the-primes/prime_clocks.ipynb).
A Sonnet helper wrote and ran it from the predictions above. I read its
stored output and the figure, and recomputed one number myself (the nearest
distance for the primes 2 and 3). A second Sonnet helper then read the
notebook as a reviewer, and the first helper fixed what it found: checks
that cannot fail are now printed as such and not counted, an independent
check of the gap at large heights was added, and the titles of the figure
say what is plotted. No printed number of M1, M2 or M3 changed.
Every number below is printed in the notebook; "measured" means the search
was run.

Three settings were fixed in the helper's brief before the run and are not
in the predictions above: the seed for the random targets (`default_rng(0)`),
the 12 heights used for M1, and the least-squares fit.

![Three panels. Left: the line of the clocks of 2 and 3 on the torus up to height 40, and the closed line for frequencies 1 and 2, with the target marked. Middle: the largest distance from the line falls as the height grows, slope -0.92 on log axes. Right: the first height within 0.3 of a target against the number of primes, 2 to 5, on a log axis, with the volume estimate beside it.](../the-waves-of-the-primes/prime_clocks.png)

- **M1 held.** The fitted slope of `log gap` against `log T` is -0.92
  (measured), inside the predicted range of -1.3 to -0.7. The gap falls from
  0.70 at `T` = 30 to 0.0022 at `T` = 30,000. The fall is not even: the last
  three points, from `T` = 8,544 to 30,000, fall only from 0.0026 to 0.0022.
  With the last point left out the slope is -0.96, and with the last three
  left out it is also -0.96. The predicted range was wide, and the area
  argument that gave it almost forces a slope near -1, so this prediction
  was not a hard test.
- **M2 held.** For frequencies 1 and 2 the nearest distance to `(π, π)` is
  1.40496 (found by a search along the line) at every `T` from 30 to 30,000,
  and 1.40496 from the formula. The two are the same quantity found in two
  ways, not an experiment against a theory. For the primes 2 and 3 it is
  0.41, 0.028, 0.0026 and 0.0015 (found by search) at `T` = 30, 300, 3,000
  and 30,000. The predicted bound was 0.01.
- **M3 held.** Every target was reached; the largest first height was
  215,994, far below the stop at 5,000,000.

  | Primes | Median first height (measured) | Volume estimate (from the formula) | Ratio | Factor from the row above |
  |---|---|---|---|---|
  | 2 | 16.8 | 35.1 | 0.48 | |
  | 3 | 213.4 | 294.0 | 0.73 | 12.7 |
  | 4 | 7,036.9 | 3,363.6 | 2.09 | 33.0 |
  | 5 | 69,774.6 | 45,688.6 | 1.53 | 9.9 |

  Each factor is above the predicted 3, and each ratio is between 1/3 and 3.
  The factors are uneven (12.7, 33.0, 9.9): with 40 targets the median is
  rough.

**What this does and does not show.** Each added prime made the wait about
ten to thirty times longer, at a tolerance of 0.3. That is all that was
measured: five primes and one tolerance. It says nothing about the zeta
function itself. It cannot be compared with the bound cited above, which is
about a small tolerance for a fixed window, not about the number of primes.
That many primes and a small tolerance would need far greater heights is a
guess from these numbers, not a measurement.

**Where the run departs from the stop rule as written.** The rule says the
answer must not change by more than 2% when the sampling step is halved, for
every `N`. The first height is found by a closed formula on each step, so
halving the step cannot change it: that check cannot fail, and the notebook
now says so. The check that can fail is an independent coarse search. It
was run on all 40 targets for 2 and 3 primes and on the 5 earliest targets
for 4 and 5 primes, and it never found an earlier hit. For 5 primes the step
was not halved at all, for cost.

To run it (about a minute and a half):

    python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-famous-problems/the-waves-of-the-primes/prime_clocks.ipynb

## Open

- The same for any finite number of primes. Mathlib has no Kronecker
  theorem in several dimensions.
- A number for the reach in statement 4.
- How the height needed grows as the tolerance shrinks. The measurement used
  one tolerance.
- A harder prediction for M1, and more than 40 targets for M3.
- The other two candidates in
  [the proposal](../../proposals/proposal-20261124.md) (the waves under
  the count of primes, and the zeros as crossings of a real curve) are not
  checked and not started.

## Our contributions

No new results on this page: the theorems are known, and the one addition is a small measurement of how long the prime clocks take to reach a target.

- **New measurement.** The median first height at which the clocks of the first 2, 3, 4 and 5 primes
  all come within 0.3 of a random target was 16.8, 213, 7,037 and 69,775, a factor of about 10 to 33
  for each added prime (40 targets, one seed). **measured**.
- **Known.** Kronecker's theorem (1884), Voronin's universality theorem (1975) and Bagchi's equivalent
  of the Riemann hypothesis (1981), the last two cited from a survey and not proved here.
