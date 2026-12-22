# Predictions for the questions of Section 15

Written on 22 Dec 2026, before the notebook `tent_clock_questions.ipynb` was run. It is not
edited after the run. A check or hypothesis that fails is reported as failed, and no
threshold is changed.

The model is the one of the second run of `tent_clock.ipynb`: a clock of 257 places, waves
in two phases made orthonormal over the clock, amplitudes `1 / f`, the last layer fitted
by least squares. One seed (0). Each number says how many draws it has.

## Q1. Which labels are wrong

Setting: 128 training places drawn at random; the 40 waves of the frequencies 1 to 20
(both phases), amplitudes `1 / f`; the clean target of hypothesis P2 of the follow-up file
(`√257 × (1, −0.8, 0.6, −0.4, 0.2)` on the first five waves); noise of standard deviation
0.1 on every label; 13 of the 128 labels get an added error of `+3` or `−3` (a random
sign). One spare feature of height `√floor` for each training place, and the shortest
weights that fit. Floors: 0.001, 0.01, 0.1, 1, 10. 200 draws of places, noise and wrong
labels.

- **Q1a (a check; argued from the setting of Theorem 10).** For every floor and 20 draws,
  `spare_weight × √floor` equals `label − wave part of the fit` at every training place:
  the largest gap over the largest label in size is under 1e-9. Control: against the
  residual of ridge regression at twice the floor the same gap is over 1e-3.
- **Q1b (a hypothesis; no theorem).** Rank the places by the size of their spare weight
  and take the first 13. The precision is the share of them that carry a wrong label.
  1. The median precision at the floor 0.01 is at least 0.9.
  2. It is higher by at least 0.1 than the median precision of ranking by the size of the
     label alone.
  3. The mean precision at the floor 10 is lower than at the floor 0.01 by at least 0.05.
  The precision at every floor is reported.

## Q2. How noisy the labels are

Setting: one draw of 128 training places; the same 40 waves and target; noise of standard
deviation 0.5 on every label (variance 0.25); no decay and no spare features; 2 000 draws
of the noise.

- **Q2a (a check; the classical estimate, recollected).** The mean of
  `training residual energy / (128 − 40)` is within 3% of 0.25. Control: the mean of
  `training residual energy / 128` is more than 20% under 0.25.

## Q4. What the weight decay should be

Claim (derived on paper before the run, to be proved in Lean after it): for one direction
with strength `s`, target weight `a` and noise `σ`, the expected squared error of the
weight is `(a² × decay² + σ² × s) / (s + decay)²`, it is least at `decay = σ² / a²`
whatever the strength, and its least value is `σ² × a² / (a² × s + σ²)`.

Setting: trained on the whole clock; the five waves of the frequencies 1 to 5 in the
first phase, amplitudes `1 / f`, so the strengths are `1 / f²`; every target weight
`a = 2`; noise 0.5 on every label. The best decay is then `0.25 / 4 = 0.0625`. Floors: 41
values evenly spaced in the logarithm from 0.001 to 1.

- **Q4a.** The sum over the five waves of the formula above is least, over the grid, at
  the grid value nearest to 0.0625.
- **Q4b.** Over 4 000 draws of the noise, the mean of the summed squared weight error at
  the decay 0.0625 is within 3% of `Σ σ² × a² / (a² × s + σ²)`.
- **Q4c (control).** With every target weight 1 the grid value where the formula is least
  is the one nearest to 0.25, not the one nearest to 0.0625.

## What is not predicted

The precision at the other floors, the spread of the noise estimate, and the measured
(not the formula's) best decay are reported with no prediction.
