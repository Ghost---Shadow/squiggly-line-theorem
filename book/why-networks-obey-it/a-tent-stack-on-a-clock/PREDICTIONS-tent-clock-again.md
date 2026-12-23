# Three checks written again, with a control and tolerances that fit

Written on 23 Dec 2026, before the run of [`failed_checks_again.ipynb`](failed_checks_again.ipynb). The earlier files
and their results are not changed: C2 (control), C18 and C21a stay failed as they were written. The numbers of those
runs were known when these lines were written, so the new run uses the seed 1, not 0.

**C2 again, the control.** The old control drew one random table and asked for a change of more than 1% at the
squeeze 3 on a clock of 255 places; it moved by 0.34%. One draw can be small by chance. New: 1 000 random tables
(model and labels both standard normal). Pass: the median of `|loss(3) - loss(1)| / loss(1)` is above 0.02 and
below 0.08 (a rough calculation gives 0.04: the squeeze 3 reads 85 of the 255 places), and at the squeeze 2, which
shares no factor with 255, the largest relative gap over the 1 000 tables is below 1e-12.

**C18 again.** The old tolerance was relative to each cost, and one cost was 6.5e-10 on a loss of 0.175, where the
subtraction leaves only rounding. New: for every one of the 64 directions, `|measured cost - formula|` is at most
`1e-12 × fitted loss`. Control: the formula without the decay in its denominator (`strength × target²`) must miss
that tolerance in at least one direction.

**C21a again.** The old tolerance was relative to the weight itself, and one weight was 1e-6 of the length of the
weights. New: over 200 draws of 40 places and every count of features from 1 to 40, the gap between the two sides,
as vectors, divided by the length of the weights, is at most 1e-8. Control: with the other features *not* taken out
(the feature itself in the place of what is left), the same number is above 0.01 in the draws with two or more
features (its largest value).

**Stop rule.** One run. Whatever it gives is reported.
