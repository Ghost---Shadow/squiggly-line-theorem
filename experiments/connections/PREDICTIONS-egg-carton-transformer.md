# Predictions for the egg carton transformer notebook

Written on 8 Dec 2026 by the manager session, **before** `egg_carton_transformer.ipynb` exists
and before any run. The claims are those of
[`book/notes/connections/egg-carton-transformer.md`](../../book/notes/connections/egg-carton-transformer.md)
and [`EggCartonTransformer.lean`](../../lean/SquigglyLine/Networks/EggCartonTransformer.lean).
The bounds below are fixed here and are not moved after the run. A prediction that fails is
reported as failed.

Shared setup unless a section says otherwise: 8 channels; base frequencies drawn once, uniformly
between 0.2 and 1.0, separately for the query and the key side; 200 draws of the phases, uniform
on the circle and independent; squeeze factors 1, 2, 4, 8 (every frequency multiplied by the
factor); positions are real numbers in `[0, 32]`; distance between two pairs of positions is the
larger of the two coordinate differences. Seeds fixed and printed.

## Checks (these cannot fail unless the code is wrong; they are not evidence)

- **C1.** The score computed from the weights and the position features equals the egg carton
  formula, to float error (Statements 1 and 2).
- **C2.** The rotary score computed by turning the pairs equals
  `query_size × key_size × cos(ω (p − q) + a − b)`, and equals the two tied egg carton terms
  (Statement 4).

## P1. Steeper (Statement 3)

One dominant channel: its amplitude is 1.5 times the sum of the other seven. The largest slope
found on a grid fine enough for the steepest surface (at least 20 grid points per shortest
wavelength) is at most the bound `squeeze × sum of amplitude × (ω_q + ω_k)` for every draw, and
the ratio of the mean largest slope at squeeze `s` to that at squeeze 1 is within 10% of `s`.

## P2. Closer (Statement 3)

Same surfaces. 500 data points: a pair of positions uniform in the square, a label uniform in
the dominant band. The nearest pair of positions where the score equals the label (found on the
same grid, to a tolerance of 1% of the band) is within `max(π/ω_q, π/ω_k) / squeeze` for the
main channel, for **every** draw and data point. The mean nearest distance at squeeze `s` times
`s` is within 10% of the mean at squeeze 1. Report the vertical residual next to each distance.

## P3. No better (Statement 3)

Same surfaces and data. The mean squared error at the start (score against label at the data
point's own pair of positions) is the same at all four squeezes: every pair of squeezes differs
by less than 3 standard errors of the difference.

## P4. Rotary: a quarter wave, and the untied twin (Statements 4 and 5)

One rotary frequency `ω = 0.5`, amplitude 1, a uniformly drawn phase. Every label in `[-1, 1]`
is reached within `π / (2 ω × squeeze)` of every pair of positions, for every draw.
The **untied twin** is the egg carton with the same two terms (amplitude 1 each, both
frequencies `ω`) and four independent phases. Prediction: for the twin, some labels in `[-1, 1]`
are **not** reached within `π / (ω × squeeze)` (half a wave), for at least 5% of the
(draw, data point) pairs, because two equal terms can cancel. Stop rule: if the twin reaches
every label within half a wave in every case, tying the phases buys nothing in reach beyond the
factor of two, and the page says so.

## P5. No dominant channel (the open case; exploratory, with one firm prediction)

Eight channels of equal amplitude. The firm prediction comes from a scaling argument that is not
in the Lean: the squeezed surface at a pair of positions is the plain surface at the squeezed
pair, and a shift of position only shifts the uniform phases. So, among the data points whose
label is reached at all within the square, the mean nearest distance at squeeze `s` times `s` is
within 10% of the mean at squeeze 1, with **no** dominant channel. Also report, without a
prediction, the share of labels in `[-A, A]` (with `A` the sum of the amplitudes) that are reached
within the largest half wave, as a function of `|label| / A`.
Stop rule: if the scaling fails, the argument above is wrong and is not to be turned into a
theorem.

## P6. Whole-number positions (the limit named in "What is not shown")

Check (cannot fail): on whole-number positions, a frequency `ω` and the frequency `ω + 2π` give
the same score. Prediction: with one channel of base frequencies 0.4 and squeezes 1, 2, 4, 8,
16, 32, the mean nearest distance **over whole-number pairs** (tolerance 5% of the amplitude)
falls from squeeze 1 to 4 and does not fall further by more than 10% from squeeze 8 to 32 (the
frequency passes `π` between squeeze 4 and 8, and whole-number pairs are at least 1 apart).

## P7. A trained head: "look g positions back" (the softmax; needs no theorem to hold)

A single attention head on 32 whole-number positions. The score is the sinusoidal score with 16
channels; the sizes and angles are trained, the frequencies are fixed at
`squeeze × base` with base frequencies uniform in `[0.05, 0.35]` and squeezes 1, 2, 4, 8 (all
below `π`). The attention weights are the softmax of the scores over the key position, and the
loss is the cross-entropy against the key `g = 3` positions back. Weights start Gaussian. Adam,
learning rate `0.01`, 2000 steps, 5 seeds. Train on the graphics card if it is free (the author
cleared it on 8 Dec 2026).

- **P7a. The softmax breaks "no better".** The cross-entropy reads a whole row of scores, not one
  pair, so the theorem does not apply. Prediction: the loss at the start **rises** with the
  squeeze (higher at squeeze 8 than at squeeze 1 by more than 3 standard errors over 200 draws
  of the start), because a row of scores that varies more has a larger log-sum-exp.
- **P7b. Travel.** The distance the weights move (Euclidean, from the start to the first step
  with accuracy above 0.9 on all positions that have a key 3 back) is smaller at squeeze 8 than
  at squeeze 1, on the mean of the 5 seeds. Stop rule: if it is not smaller, or if squeeze 1 or 8
  never reaches 0.9, say so; "closer for scores" then does not show up as shorter travel for
  this head.
- Report, without a prediction, the steps needed at each squeeze.
