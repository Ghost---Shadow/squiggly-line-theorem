# Predictions for waves fitted to the primes

Written on 23 Dec 2026, before [`fitted_waves.ipynb`](fitted_waves.ipynb) was written or run. Not edited after the run.

**Source.** The page's source (Mazur and Stein 2016) could not be read on 23 Dec 2026: the book is not openly available.
It stays **recollected**, and nothing below is taken from it.

**What is fitted to what.** `psi(x)` is the sum of `log p` over the prime powers `p^k ≤ x` (Chebyshev's function). The
data is `y(u) = (psi(e^u) − e^u) × e^(−u/2)` with `u = log x`: the count of the primes with its smooth part taken away.
The model is a sum of `K` waves `a cos(g u) + b sin(g u)`. Training inputs: 4 000 evenly spaced `u` from `log 2` to
`log 1e5`. Test inputs: 4 000 evenly spaced `u` from `log 1e5` to `log 1e6`, so the primes above 1e5 are not used in
the fit. Frequencies are found one at a time (the best single wave on a grid of step 0.02 over `[5, 60]` for what is
left, refined, then all amplitudes refitted together). The zeros `g_1, g_2, ...` are from `mpmath.zetazero`.

**F1, the frequencies.** The first 10 fitted frequencies, sorted, are each within 0.3 of the first 10 zeros.

**F2, the amplitudes.** In the fit with those 10, each size `sqrt(a² + b²)` is within 30% of `2 / |1/2 + i g_k|`.

**F3, new primes.** With 10 fitted waves the mean squared test error is below that of the model with no waves, and at
most 1.3 times that of the 10 true zeros with the amplitudes `2 / |1/2 + i g|` (nothing fitted).

**F4, the number of waves against the number of data points.** Frequencies now held at the first `K` zeros,
`K = 1..100`, amplitudes fitted by least squares with the smallest weights on `n = 40` training inputs drawn at random
from the training range; median test error over 40 draws (seed 0). It is largest at a `K` between 15 and 25, where the
number of amplitudes `2K` meets `n`.
