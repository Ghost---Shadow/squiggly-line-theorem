# Waves fitted to the primes

**In the repository:** the notebook [`fitted_waves.ipynb`](fitted_waves.ipynb), with the predictions written first in
[`PREDICTIONS.md`](PREDICTIONS.md) and [`PREDICTIONS-followup.md`](PREDICTIONS-followup.md). No Lean file.

> **Why it matters.** The waves of the primes are given, not learned. Fitting waves to the primes lets
> the book's questions about training be asked of them.
>
> **Where it fits.** An early page and an aside, next to [The waves of the
> primes](../the-waves-of-the-primes/README.md). Little on it is established.

> **Early page.** One notebook has been run; nothing here is proved and most questions of the table below are
> open. The page is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The chapter [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) takes its waves from the zeros of the zeta function.
Nothing is fitted there. This is a sum of waves fitted to the primes.

## The model

The data is the count of the primes up to `x`, with its smooth part taken away. The model is a sum of waves in
`log x`, and its frequencies and amplitudes are fitted to that data. The dial is the number of waves.

That the frequencies can be read off the primes is known: the Fourier transform of the primes has its peaks at
the zeros of the zeta function, which Mazur and Stein call the Riemann spectrum (Mazur and Stein 2016, *Prime
Numbers and the Riemann Hypothesis* [@mazur2016prime]; that the values are the zeros assumes the Riemann
hypothesis).

## What the fit finds

The data is `(psi(x) − x) / sqrt(x)` at `u = log x`, where `psi(x)` adds up `log p` over the prime powers up to `x`
(a count with no unit). The fit sees `x` up to 100 000 and is tested from 100 000 to 1 000 000. Waves are found one at
a time, and a frequency is in radians per unit of `log x`. All numbers below are **measured** by
[`fitted_waves.ipynb`](fitted_waves.ipynb); nothing in it is drawn at random except the 40 training sets of the last
paragraph (seed 0).

**The first run failed.** Three of the ten fitted frequencies were below 6, where the zeta function has no zero. The
largest gap to the zeros was 19.2 where 0.3 was predicted, the sizes were 0.64 to 1.97 times those of the theory, and
the test error was 0.043 against 0.045 with no waves and 0.019 for the ten zeros with nothing fitted.

**A follow-up held.** The data still had a smooth part, `log(2π) + log(1 − x⁻²) / 2` over `sqrt(x)`, which is large for
small `x`. With it taken off, the ten fitted frequencies were within 0.021 of the first ten zeros, and the test error on
the primes not used in the fit was 0.01915 against 0.01909 for the ten zeros with nothing fitted and 0.045 with no
waves. The follow-up prediction was written after the first run and before this one.

**The number of waves against the number of data points.** With the frequencies held at the first `K` zeros and the
sizes fitted on 40 points, the median test error over 40 draws was largest at `K = 20`, where the 40 fitted numbers
meet the 40 points: 31 there, 0.040 at `K = 1` and 0.075 at `K = 100`. This is the double descent peak of
[Double descent](../../connection-to-double-descent/double-descent/README.md), and after it the error did not come back
below that of one wave.

![Three panels. Left: fitted frequency against the zero of the zeta function; the first run lies far below the line of equality for its first three waves and is shifted for the rest, the follow-up lies on the line. Middle: the data from 100 000 to 1 000 000, a jagged grey line between about minus 0.7 and 0.7, and ten fitted waves following its slow part. Right: median test error against the number of waves on a log axis, rising to a sharp peak of about 30 at 20 waves and falling to about 0.07 at 100.](fitted-waves.png)

***Measured** by [`fitted_waves.ipynb`](fitted_waves.ipynb). Left: the frequencies of the first run and of the
follow-up. Middle: the ten waves of the follow-up on the primes not used in the fit. Right: the test error against the
number of waves with 40 training points.*

## Why it is in the table

The waves of [the waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) are given by the zeros, so there is nothing to train and
no question about training can be asked there. Here the waves are fitted, and it can. This row takes those cells
of the waves of the primes.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model; the cell then names the row where it is asked.

| Claim | Status | Why |
|---|---|---|
| Squeezed | open | A fitted sum of waves is no steeper than the sum of amplitude times frequency, so the lower bound holds (`vertical_error_is_at_most_stretch_times_nearest_distance`). Fitted frequencies need not be multiples of one number, so the sum need not repeat, and no reach is known. |
| Vanishes | open | Not studied yet. |
| Flat | open | Not studied yet. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | measured | With the frequencies at the first `K` zeros and 40 training points, the median test error over 40 draws peaked at `K = 20` (31, against 0.040 at one wave and 0.075 at a hundred). Frequencies held fixed, seed 0 ("What the fit finds"). |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | n/a | The model has one layer. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has one layer. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | open | Not studied yet. |
| Flat minima | open | Not studied yet. |
| Pruning | open | Not studied yet. |
| Forgetting | open | Not studied yet. |
| Edge of stability | open | Not studied yet. |
| Same kernel | open | Not studied yet. |

## What is to be done

The order of work of the book: the proof in plain English, then Lean, then a notebook with the prediction
written before the run, then this page, with a diagram and a graph.

- The theorems for a model that is linear in its trained numbers (the fit with the frequencies held fixed), in Lean, for this row.
- The fit with more than ten frequencies, and with less data.

## Our contributions

No new mathematics is claimed; what belongs to this page is the measurement of a fit and its failed first run.

- **New measurement.** With the smooth part taken off, ten fitted waves matched the first ten zeros of the zeta function to 0.021 and predicted the primes above the training range about as well as the zeros themselves. **measured**.
- **Negative result.** The first run, with that smooth part left in, spent three waves below the first zero. **failed**.
- **New measurement.** The test error of a fit of the sizes peaked where the fitted numbers met the 40 data points. **measured**.
- **Known.** The frequencies of the primes are the Riemann spectrum (Mazur and Stein 2016).

## Bibliography

- [@mazur2016prime]
