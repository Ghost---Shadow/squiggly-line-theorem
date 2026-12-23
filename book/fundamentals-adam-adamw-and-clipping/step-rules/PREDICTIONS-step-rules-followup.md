# Follow-up prediction: H3, with a measurable stopping point

Written on 23 Dec 2026, after the first run of `step_rules.ipynb` stopped in the H3 cell and before
the rerun. The original H3 (in `PREDICTIONS-step-rules.md`) stops at the first step where the error
on the two signal directions is at most 0.1 of the clean signal. In some noise draws no step does:
the model fits the noisy labels, and the noise on those two directions alone is more than 0.1. So the
original measure is not defined for every draw. That is a fault of the design, and the original
verdict is kept and reported for the draws where it is defined.

**H3b.** The same data, optimisers and 20 noise draws. The stopping point is now the first step where
the error on the two signal directions, measured against the labels' own share in those directions, is
at most 0.1 of it. Same threshold: Adam's median share of the noise in directions k >= 8 already
fitted is at least 3 times that of gradient descent.

## H6b: written on 23 Dec 2026, after H6 failed and before this run

H6 stays failed: with 16 training inputs for 32 dimensions the rank-4 fit was not better on test
inputs than the nearest full fit. The reason (argued): the data fix only what the update does to the
16 inputs seen, and many rank-4 maps agree on those. So the case where low rank could help is another
one: enough inputs, but noisy outputs.

**H6b.** Linear map 32 to 32, 64 training inputs, noise of size 0.5 on every output, 5 seeds. The
full fit is least squares. With a true update of rank 4, the rank-4 factors have at most 0.5 of the
full fit's test error. With a true update of rank 32 (the control) they are not better than the full fit.
