# Long context: stretched positions, slow clocks, and attention as random waves

> **Why it matters.** Stretching positions, slowing clocks and random waves are three habits for long
> context. This page writes down what each does in plain words.
>
> **Where it fits.** The notes behind [Positions that carry
> over](../positions-that-carry-over/README.md), a tool page. [Attending to less: long context, part
> 2](../attending-to-less/README.md) is next.

Written on 2 Dec 2026, in the order of work of `CLAUDE.md`: this page is step 1 (plain English),
[`book/connection-to-transformers/positions-that-carry-over/LongContextPositions.lean`](../positions-that-carry-over/LongContextPositions.lean)
is step 2. The items are A3 (two statements) and B5 of
[the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md). It continues
[`../long-context-bounds/README.md`](../long-context-bounds/README.md) and uses the sources check of
[`../long-context-sources/README.md`](../long-context-sources/README.md).

Each statement is marked **proved** (in Lean, no `sorry`, only the three standard axioms),
**argued** (a reading in words, not a theorem) or **open**.

Words fixed once.

- **Trained length** `L` and **new length** `N`, with `0 < L <= N`: the longest context the model
  was trained on, and the longer one it is used on. A **gap** is the difference of two positions.
- **Stretch.** Multiply every position by `L / N`. In Lean: `GET_STRETCHED_POSITION`.
- **Clock.** A frequency `w` (omega) turns a position `p` into the angle `w * p`. The clock shows the
  point `(cos(w p), sin(w p))` of the unit circle, its **phase**. In Lean this is
  `LIFT_BY_FOURIER w p`, the lift of `Networks/FourierLift.lean`. Rotary positions turn the
  query and the key by such angles, one clock for each frequency
  (`rotary_score_depends_on_position_gap`).

## A3 (first): stretched positions put every gap inside the trained range

### Every gap of the longer context becomes a gap of at most `L`. **Proved.**

**Statement.** Take two positions whose gap is at most `N` in size. Stretch both. The gap of the
stretched positions is the gap times `L / N`, so it is at most `L` in size. Also, a position between
`0` and `N` is stretched to one between `0` and `L`.

**Why.** The stretched gap is `(p * L/N) - (q * L/N) = (p - q) * L/N`. With `|p - q| <= N` this is
at most `N * L/N = L`. For a position `p` in `[0, N]`, `p * L/N` is in `[0, L]` because `L/N` is
not negative and `p <= N`.

**Lean:** `stretched_positions_put_every_gap_inside_the_trained_range`,
`stretched_positions_stay_inside_the_trained_range`.

**A link to clocks. Proved.** Stretching the positions and keeping the frequency gives the same
angle as keeping the positions and multiplying the frequency by `L / N`: stretching is slowing every
clock down by that factor. Lean: `stretching_positions_slows_every_clock`. This is why A3 is also
written as a change of frequencies.

**Not shown here.** That a gap seen in training is a gap the model handles well. The statement is
that no gap is new; it is not that the model was good on the old ones, or that it was trained on every
gap up to `L` (a model trained on contexts of length `L` has seen gaps up to `L` with some
frequency, not all of them equally).

### The price: neighbours are closer in the code, so the reader needs more slope. **Proved**, for any code with a slope.

**Statement.** A **position code** is a map from a position to a point of some normed space (the
rotary code is one: position, to the turned vectors; a table of sines is another). Suppose it has
slope at most `c`: two codes are never further apart than `c` times the gap. Then:

1. The stretched code (the code of the stretched position) has slope at most `(L/N) * c`.
2. A **reader** is any function of the code with slope at most `r`. Suppose the reader must give two
   positions `p` and `q` (with a positive gap `g`) outputs that differ by at least `d`. Then
   `d / ((L/N) * c * g) <= r`. Without stretching the same argument gives `d / (c * g) <= r`. So the
   slope that this argument forces on the reader is divided by `L/N`, that is, multiplied by `N/L`.

**Why.** The first part is the vector version of "squeezing multiplies the slope limit"
(`squeezing_multiplies_the_slope_limit`, for real-valued models): the stretched code looks at the
position `L/N` times as close, so two codes are `L/N` times as close. The second part: the outputs
differ by at most `r` times the distance of the codes, and that is at most `r * (L/N) * c * g`;
solve for `r`.

**Lean:** `stretched_position_code_is_less_steep`,
`telling_neighbours_apart_takes_more_slope_after_stretching`.

**What the Lean says exactly.** The code is any map from the reals into a normed group with the
slope bound as an inequality; the reader is any map out of that group into the reals with its own
slope bound. The price is a **lower bound** on the reader's slope that follows from the code's slope
bound.

**Not shown here.**
- That the bound is reached. It is the best this argument gives; a reader may need more, and the
  code may bring neighbours closer by less than `L/N`.
- The slope `c` of the rotary code is not computed (it is at most the frequency times the size of the
  vector turned; that is not in Lean here).
- This is a statement about what a reader of the code must be able to do. It does not say a trained
  model gets the slope, or fails to.

## A3 (second): only a slow clock needs the squeeze

### A clock that has turned once round within `L` has shown every phase. A slower one has not. **Proved.**

**Statement.** Let `w > 0`. The trained positions are `[0, L]`.

1. **Fast.** If `w * L >= 2 * pi`, then for **every** position at all, the phase of the clock there
   is the phase at some trained position. So such a clock shows nothing new at length `N`, whatever
   `N` is.
2. **Slow.** If `w * L < 2 * pi` and `w * N >= 2 * pi`, there is a position in `[0, N]` whose phase
   is not the phase of any trained position. So a slow clock shows something new in the longer
   context.
3. **Stretched.** After stretching, the phase at every position in `[0, N]` is the phase at a trained
   position, for every `w`, fast or slow.

**Why.** (1) A phase is an angle modulo a full turn. Given a position, its angle `w * p` is
`k` full turns plus an angle `a` in `[0, 2 * pi)`. The trained position `a / w` has angle `a`, and
`a / w <= 2 * pi / w <= L`. (2) The trained positions have angles in `[0, w * L]`. Take the angle
`t` halfway between `w * L` and `2 * pi`, the position `t / w`. It is in `[0, N]` because
`t < 2 * pi <= w * N`. Suppose a trained angle `x` showed the same point of the circle. Then
`cos(x - t) = cos x cos t + sin x sin t = 1`, while `x - t` lies strictly between `-2 * pi` and `0`.
The cosine is `1` only at multiples of a full turn, so `x - t = 0`, but `x <= w * L < t`. (3) By
part (b) of the first statement, the stretched position is itself a trained position.

**A coverage form. Proved.** In the words of the earlier chapters: if `w * L >= pi`, the sine
clock `sin(w * p)` takes every value of `[-1, 1]` within distance `L` of every input
(`COVERS_WITHIN`, from `sine_covers_its_band_within_half_a_wave`). The threshold is `pi` and not
`2 * pi` because this form looks both ways from the input and asks only for the values, not for the
point on the circle.

**Lean:** `fast_clock_shows_every_phase_inside_the_trained_range`,
`slow_clock_misses_a_phase_inside_the_trained_range`,
`stretched_clock_shows_only_phases_seen_in_training`,
`fast_clock_covers_its_band_within_the_trained_length`.

**What is not shown.**
- **"Needs no squeeze" is a reading.** The proved part is that a fast clock shows no new phase. That
  a model whose fast clocks are left alone does well, and that the methods that squeeze only slow
  clocks work for this reason, is **argued**; the one run below did not show that the fast clocks need
  to be left alone. Which methods do this, and with what formula, is not checked here.

**One trained model (measured).** A transformer of 2 layers with rotary positions of 8 frequencies
was trained on contexts of 16 to 32 tokens to give the value stored next to a key, and tested at 64
tokens with the same number of stored pairs
([`slow_clocks_only.ipynb`](slow_clocks_only.ipynb), 3 seeds, predictions written first in
[`PREDICTIONS-slow-clocks-only.md`](PREDICTIONS-slow-clocks-only.md)). The share of right answers
was 1.000 at the trained length, 0.735 at length 64 with the positions as they are, 0.992 with
every clock stretched and 0.998 with only the slow clocks stretched. Leaving the fast clocks alone
worked (more than 0.8 of the trained accuracy, and 0.26 above no stretching). The prediction that it
would beat stretching every clock by 0.05 **failed**: the gap was 0.006. So by the stop rule the
claim **failed** for this model: the run does not show that the fast clocks need to be left alone.
It is one small model and one task, on which stretching everything did no harm.

![Share of right answers at length 32 and at length 64 read three ways: as it is about 0.74, all clocks stretched and slow clocks stretched both about 0.99](slow-clocks-only.png)

***Measured** by [`slow_clocks_only.ipynb`](slow_clocks_only.ipynb), 3 seeds. Grey: the trained length. Blue: length 64, positions as they are. Orange: every clock stretched. Purple: only the slow clocks stretched.*

- A clock sees one position at a time; a score uses a gap, and what is covered for gaps is not
  stated. Phase at a position is a stand-in for what the model has met.
- The cost of the squeeze for the slow clocks is the price of the section above.
- Positions are reals, training positions form the whole interval `[0, L]` (all of it was seen).

## B5: attention weights for keys of one length are an average of random waves

This item **does not say how the Performer works.** The authors of the Performer (Choromanski et
al., ICLR 2021, section 2.3) analyse the sine and cosine random features of Rahimi and Recht for
softmax attention and reject them: such features can be negative, which breaks the normalising sum,
and they report that training fails or gives poor models (they give NaN values in Appendix D.3). The
Performer uses **positive** random features (called FAVOR+). What is proved below is the mathematical
joining statement for the sine and cosine version only. That the Performer's positive features give
the same weights, or an estimate near them, is **not shown**. See
[`../long-context-sources/README.md`](../long-context-sources/README.md), rows 11 and 31 and correction 1.

### The attention weight of key `i` is the average of random cosines at the distance to it, divided by the same for all keys. **Proved.**

**Statement.** The keys all have the same length (any length); the query has any length; the
temperature `T` is positive. The attention weights are the softmax of `query . key / T`. Draw a
frequency from the bell curve of variance `1 / T`. Then, for every key `i`,

weight of `i` = (the average of `cos(frequency * distance(query, key i))`) divided by (the sum over
all keys `j` of the same average).

**Why.** Two proved facts. First, for keys of one length the overlap and the squared distance differ
by a number that is the same for every key, and the softmax ignores such a number, so the weights are
the softmax of `-distance^2 / (2 T)` (`softmax_of_overlap_equals_softmax_of_distance`). That is the
exponential `exp(-distance^2 / (2 T))` over the sum of these exponentials. Second, the average cosine
under the bell curve of variance `1 / T` is `exp(-distance^2 / (2 T))` (the bump kernel,
`random_fourier_kernel_is_the_bump_kernel`). Put the second inside the first.

**Lean:**
`attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total`.

### The same with waves of the query and of the key, separately. **Proved.**

The statement above uses one wave of the distance, which needs the query and the key together. The
point of random features is a wave that is a product: a feature of the query times a feature of the
key. So here the frequency is a random **vector** `w`, drawn from the standard bell curve of the
space and scaled by `1 / sqrt(T)`, and the wave of a point `x` is the pair
`(cos(w . x), sin(w . x))`. The dot product of the feature pair of the query with that of key `i` is
`cos(w . query) cos(w . key i) + sin(w . query) sin(w . key i)`, which is `cos(w . (query - key i))`.

**Statement.** Same assumptions, and the space has finite dimension. For every key `i`,

weight of `i` = (the average over `w` of the dot product of the feature pairs of the query and of key
`i`) divided by (the sum over all keys `j` of the same average).

**Why.** The dot product of the pairs is `cos(w . (query - key i))` (the cosine of a difference).
The average of `cos(w . v)` over the standard bell curve is `exp(-|v|^2 / 2)`, the real part of the
characteristic function of the standard bell curve (Mathlib: charFun_stdGaussian). With the scale
`1 / sqrt(T)` this is `exp(-distance^2 / (2 T))` again, and the first statement's argument finishes.

**Lean:** `attention_weight_is_the_average_of_random_query_and_key_waves_over_their_total`, with
`average_cosine_of_a_random_direction_is_a_bump` (the average of `cos(w . v)` is `exp(-|v|^2 / 2)`).

**What is not shown.**
- **Not the Performer.** See above. Positive features (FAVOR+) are a different construction, with
  `exp` of a dot product in place of the cosine. Nothing here proves its unbiasedness, its variance
  or its fit to softmax attention.
- **Finitely many waves.** The proved statements are about the **average** over all frequencies, that
  is, a sum with infinitely many waves. A fixed number of random waves gives an estimate of the
  weights, and **how near** is open (the average of finitely many random numbers is near its mean by a
  statement about variance or concentration, which is not proved here). The sign problem is also
  open: with a finite number of waves the estimate of a weight can be negative and the sum can be
  zero or negative, which is the problem the Performer authors report.
- **The cost claim is not shown.** "Without comparing every pair of tokens" is the use of the
  product form, a feature per token and then sums. The cost in time is not stated or proved.
- The lengths of the keys are exactly equal; the statements are about one head at one position.
- The temperature is the same for all keys, the variance of the frequency is `1 / T`, and no mention
  is made of the usual scaling of the scores by the square root of the dimension (it can be put
  into `T`).

## What is not shown, all of it

- No numerical experiment was run for these statements.
- Nothing says how a trained model at a million tokens behaves; each statement is about one piece:
  one code, one clock, one head.
- The proofs use the cosine, the exponential and the standard bell curve; there is no bound on
  floating-point error.

## Our contributions

The statements are elementary facts about position interpolation and about the Gaussian kernel that sine
and cosine random features average to. The note adds one run whose prediction failed.

- **Negative result.** The prediction that stretching only the slow position clocks would beat stretching
  every clock by 0.05 at twice the trained length **failed**: 0.998 against 0.992 on one small model and
  task, 3 seeds.
- **Known.** Position interpolation: rescaling positions slows every rotary frequency, and a
  reader must then be steeper to tell neighbours apart (Chen and others 2023 for the method).
- **Known.** Random Fourier features of the Gaussian kernel (Rahimi and Recht 2007), applied to
  softmax attention with keys of one length. The Performer's authors (Choromanski and others
  2021) analyse this form and use positive features instead.
