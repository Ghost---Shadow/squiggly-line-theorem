# Predictions: Q, K and V in the frequency domain

Written on 8 Dec 2026, before the notebook `../../book/connection-to-egg-cartons/the-egg-carton-transformer/frequency_domain_head.ipynb` exists. The chapter
section is "Stored as waves" of
[`connection-to-egg-cartons/the-egg-carton-transformer/README.md`](../../book/connection-to-egg-cartons/the-egg-carton-transformer/README.md). The author's
idea (8 Dec 2026): store `Q`, `K`, `V` as frequencies, amplitudes and phases, and do the product
`Q K V` there. These are checks of derived formulas, so each is an identity that should hold to
rounding error; a failure means the formula in the chapter is wrong.

## The setting

Context length `n` (64 unless stated), positions `0 .. n - 1`, float64. **Grid frequencies:**
`2π k / n` for a whole number `k` with `0 < k < n / 2`. A head with 4 channels:
`Q[i, c] = amplitude_Q[c] × sin(2π k_Q[c] i / n + phase_Q[c])`, and the same for `K` with `j`.
Amplitudes Gaussian, phases uniform, the `k` drawn without repeats. `V`: random, `n × 3`.
200 draws for each prediction.

## Predictions, with the stop rule for each

- **F1 (the product without the softmax, on the spectrum).** `(Q @ K.T) @ V` equals the output
  built from the spectrum alone: channel `c` reads the Fourier coefficient of `V` at `k_K[c]`,
  and writes a wave of frequency `k_Q[c]` with amplitude
  `amplitude_Q × amplitude_K × (n / 2) × v × cos(phase_K - phase_V)`, where `v` and `phase_V`
  are the amplitude and phase of `V`'s wave at that frequency. Largest difference below `1e-9`
  times the largest output, in every draw. *Fails if* any draw is above.
- **F2 (off the grid it is not exact).** The same with `k_K` replaced by `k_K + 0.5` (a
  frequency between grid frequencies) and the formula applied with the nearest grid
  coefficient of `V`: the median relative difference is above 0.05. *Fails if* it is 0.05 or
  less. (This is the limit of the formula: it needs frequencies that fit the context.)
- **F3 (with the softmax, a score that reads the gap, round a circle).**
  `score(i, j) = f((i - j) mod n)` with `f` a sum of two grid waves. Then
  `softmax(scores) @ V` equals the circular convolution computed with the fast Fourier
  transform, `irfft(rfft(exp(f)) × rfft(V)) / sum(exp(f))`. Largest difference below `1e-9`.
  And a single wave in `V` comes out as the same wave with a gain and a phase shift given by
  one Fourier coefficient of `exp(f) / sum(exp(f))`. *Fails if* any draw is above.
- **F4 (the softmax spreads one frequency into its multiples).** For
  `f(gap) = a × cos(2π k gap / n)` with `a = 1.3`, `k = 3`, `n = 64`: the Fourier coefficients
  of `exp(f)` are zero (below `1e-9`) except at multiples of `k`, and at the multiple `m` they
  are within `1e-6` (relative) of `n × I_m(a)`, the modified Bessel function. *Fails if* either
  is outside.
- **F5 (a score that does not read the gap).** With the sinusoidal head of F1 and the
  softmax, the output for a single input wave in `V` contains other frequencies: the share of
  the output's energy outside the input frequency is above 0.01 in the median. *Fails if* it
  is 0.01 or less. (So no one-line formula of the F3 kind is expected for this case.)
- **F6 (the count of numbers and of operations, reported, no stop rule).** For
  `n` = 64, 256, 1024, 4096: numbers stored for the position part (learned table of width 64
  against 6 per channel with 16 channels) and multiply-adds for the product (`n × n` scores
  against channels × `n` for F1's route, and `n log n` for F3's route).

## Diagrams and graphs to draw

- Graph: F1 and F3 differences as a histogram on a logarithmic axis (they should sit at
  rounding error), with F2's beside them.
- Graph: F4, the spectrum of `exp(f)` as stems with the Bessel values as crosses.
- Graph: F6, operations against `n` on logarithmic axes.

## Verdict (8 Dec 2026, from `results/frequency_domain_head.json`)

- **F1 holds.** Largest relative difference `6.3e-14` (random `V`), `4.6e-13` (the amplitude
  form with a single wave).
- **F2 holds.** Median relative difference 1.35.
- **F3 holds.** `3.3e-16` for the transform route, `1.2e-14` for the gain of one wave.
- **F4 fails on its first half.** The Bessel values agree within `1.0e-8`. But the largest
  coefficient off the multiples was `1.45e-8`, not below `1e-9`: it is `n × I_11(a)`, the
  eleventh multiple (`3 × 11 = 33`) wrapped round a circle of 64 to place 31. The prediction
  forgot that the multiples wrap. The formula is not contradicted.
- **F5 holds, and says less than it seems.** The share outside the input frequency was 1.00.
  That is what F1 already says for this head: it answers at the query frequency, not at the
  frequency it hears.
- **F6.** Waves: 96 numbers at every length. Table: 4096, 16384, 65536, 262144. Scores
  `n × n`: 4096 to 16777216; products on the waves: 1024 to 65536; transform route: 384 to
  49152.
