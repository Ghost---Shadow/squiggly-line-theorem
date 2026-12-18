# Predictions: a context with ends, done round a padded circle

Written on 8 Dec 2026, before the notebook `../../book/connection-to-egg-cartons/the-egg-carton-transformer/padded_circle_head.ipynb` exists. The chapter is
[`connection-to-egg-cartons/the-egg-carton-transformer/README.md`](../../book/connection-to-egg-cartons/the-egg-carton-transformer/README.md), section 4
("Stored as waves"); the Lean file is
[`FrequencyDomainHead.lean`](../../book/connection-to-egg-cartons/the-egg-carton-transformer/FrequencyDomainHead.lean). The
author asked on 8 Dec 2026 whether the circle that Theorem 8 needs can be had for a real
context, which has a first and a last token. The method is established (zero padding and
normalized convolution); these are checks of an identity.

## The setting

A context of `n` tokens at positions `0 .. n - 1` on a line, float64. A head whose score reads
the gap: `score(i, j) = f(i - j)`, `f` a sum of two waves of the gap with frequencies drawn
uniformly in `[0.1, 2]` (they need not fit the context), amplitudes uniform in `[0.5, 1.5]`,
phases uniform. `V`: random, `n × 3`. **Direct:** `softmax(scores) @ V`, with keys after the
query masked out when causal. **Pad and divide:** a circle of `N` places, `V` and a mask (1 at
the `n` tokens, 0 elsewhere) placed on it, `kernel(g) = exp(f(g))` for the gaps
`g = -N/2 .. N/2 - 1` (set to 0 for `g < 0` when causal), and

    output = (kernel ⊛ V_padded) / (kernel ⊛ mask),

both `⊛` done with the fast Fourier transform. `n = 48`; 200 draws for each prediction.

## Predictions, with the stop rule for each

- **C1 (full attention).** With `N = 128` the largest difference between direct and
  pad-and-divide is below `1e-9` in every draw. *Fails if* any draw is above.
- **C2 (causal).** The same with the causal mask and the one-sided kernel. *Fails if* any draw
  is above `1e-9`.
- **C3 (the padding is needed).** With `N = n = 48` (no blanks) and full attention, the median
  relative difference is above 0.01. *Fails if* it is 0.01 or less. With `N = 96 = 2n` it is
  below `1e-9` again in every draw. *Fails if* any draw is above.
- **C4 (the ends are felt).** Full attention, `N = 128`, `V` a single wave of frequency
  `2π × 6 / 48`. Take the output at the 48 positions and its Fourier transform over them. The
  share of its energy outside frequency 6 is above 0.001 in the median (on a true circle, by
  Theorem 8, it would be 0). *Fails if* it is 0.001 or less.
- **C5 (count, reported, no stop rule).** For `n` = 64, 256, 1024, 4096: `n × n` against
  `3 × N log2 N` with `N` the next power of two at or above `2n`.

## Graphs and diagrams to draw

- Diagram: a line of 12 tokens bent onto a circle of 32 places, the blanks hatched, and one
  query with its gaps to the left and right landing on tokens or on blanks.
- Graph: the differences of C1, C2 and C3 as a strip or histogram on a logarithmic axis.
- Graph: C4, the output spectrum as stems.

## Verdict (8 Dec 2026, from `results/padded_circle_head.json`)

- **C1 holds.** Largest difference `4.0e-16`.
- **C2 holds.** Largest difference `2.0e-13`.
- **C3 holds.** Without blanks the median relative difference was 0.67 (smallest 0.12); with
  `N = 2n` the largest was `9.5e-16`.
- **C4 holds, by far more than the bound asked.** The median share of the output's energy
  outside the input frequency was 0.87 (10th to 90th percentile 0.17 to 1.00), against
  about `1e-16` on a true circle. At 48 tokens with these scores the ends are not a small
  correction: "one wave in, one wave out" is lost.
- **C5.** `n × n` against `3 N log2 N`: 4096 / 2688, 65536 / 13824, 1048576 / 67584,
  16777216 / 319488 (1.5, 4.7, 15.5 and 52.5 times).
