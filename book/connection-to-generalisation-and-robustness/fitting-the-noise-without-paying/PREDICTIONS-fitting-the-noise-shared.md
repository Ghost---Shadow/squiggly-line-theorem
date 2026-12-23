# Predictions for junk that all inputs share, written before the run

Written on 23 Dec 2026, before [`related_junk.ipynb`](related_junk.ipynb) was run. This file is not edited
after the run. Everything runs on the processor.

**Set-up.** As in Section 8 of the page: 50 training points whose labels are pure noise of variance 1, `D`
Gaussian junk features of total variance 1 per input, the fit with the smallest weights, the damage as the
mean square of the fit at 2 000 new inputs, 200 draws (seed 0). Each feature of an input is now
`√(1 − ρ) × own + √ρ × shared`, where `shared` is the same for every input of a draw, the new ones included.
So the junk of two inputs is related, with correlation `ρ`.

**Claim to test.** A part that every input shares strengthens one direction only, and costs the mean of the
noise: the damage is near `1 / n + n / (D − n − 1)`.

- **S1.** For `ρ = 0.5` and `0.9` and `D` = 800 and 3 200, the measured damage is within 25% of
  `1 / 50 + 50 / (D − 51)`.
- **S2 (control).** For `ρ = 0` the damage is within 15% of `50 / (D − 51)` and so misses the formula of S1
  by more than 25% at `D = 3200`.
