# Three checks written again, with tolerances that fit

Written on 23 Dec 2026, before [`linear_denoiser_rewritten.ipynb`](linear_denoiser_rewritten.ipynb) was written or run.
Not edited after the run. The checks C3, C11 and C13 of [`PREDICTIONS-linear-denoiser.md`](PREDICTIONS-linear-denoiser.md)
and its [follow-up](PREDICTIONS-linear-denoiser-followup.md) failed as they were written, and those failures stand. Each
is written again here with the fault named, and run on new draws (seed 1, not the seed 0 of the first run).

**C3 again: many steps.** The fault: the gap after 50 steps was divided by the predicted gap, which is nearly zero when
`|factor|` is small. Now: over 1 000 draws (the ranges of the first C3), `|(gain_50 − best) − factor ^ 50 × start_gap|`
is at most `1e-9 × |start_gap|` in every draw. The other parts of C3 (one step; at `1.9` the share left after 200 steps
under 1e-6; at `2.1` over 1e6) are kept. Control: with `factor = 1 − learning_rate × spread` the 50-step formula is off
by more than `1e-6 × |start_gap|` in at least 90% of the draws.

**C11 again: the lowest loss rises with the noise.** The fault: the kicks of the two noise levels were drawn separately,
so the larger noise sometimes had the smaller mean square in a sample. Now: one set of unit kicks per draw, scaled by
each of the two noises. Over 1 000 draws the lowest loss (found by `scipy.optimize.minimize_scalar`) is larger at the
larger noise in every draw. Control: with the two sets drawn separately and the noises only 0.05 apart, at least one
draw has the smaller lowest loss at the larger noise.

**C13 again: the extra loss of a fitted gain.** The fault: a relative gap between two numbers that can both be at the
rounding of the computer. Now: `|extra − formula| ≤ 1e-12 × (spread + noise²)` in every one of 1 000 draws. Control:
the formula without its factor `noise⁴ / (sample_spread + noise²)²` (that is, the bound itself) misses by more than that
in at least 95% of the draws.
