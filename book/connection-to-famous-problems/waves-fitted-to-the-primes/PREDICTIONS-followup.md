# Follow-up predictions for waves fitted to the primes

Written on 23 Dec 2026, after the first run and before the follow-up cell was written or run. The first results (F1 to
F3 failed) stand.

**Why.** Three of the ten waves of the first fit went to frequencies below 6, where there is no zero. The data still
held a smooth part: the explicit formula (**recollected**) has `psi(x) = x − sum of waves − log(2 pi) − log(1 − x^−2) / 2`,
and the last two terms times `e^(−u/2)` are large at small `u`.

**F1b.** With `log(2 pi) + log(1 − e^(−2u)) / 2` added to `psi(x) − x` (training and test data alike) and everything else
as in F1, the 10 fitted frequencies, sorted, are each within 0.3 of the first 10 zeros.

**F3b.** With those 10 fitted waves the test error is at most 1.3 times that of the 10 true zeros with nothing fitted, on
the corrected data.
