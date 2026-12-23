# Follow-up predictions for `perceptron.ipynb`

Written after the first run and before the second.

**What failed.** The control of C10 in [`PREDICTIONS-perceptron.md`](PREDICTIONS-perceptron.md) said that
over the labellings a flat boundary can make, some fixed guess agrees with more than half. The run found
104 such labellings and a largest share of exactly 0.5: **failed**. The reason, seen afterwards: swapping
yes and no in a flat labelling gives a flat labelling, so the set pairs up as all labellings do. The first
notebook marked this control as passed because its code also accepted a learner scoring above a half,
which the predictions did not say. That code is corrected; the first verdict is **failed**. The learners'
scores on the flat labellings (above 0.5) were seen in the first run, so they are reported as measured,
not as a prediction that held.

**New control.** Restrict to the labellings of 8 inputs with at most two "yes". There are 37 of them.
The guess "no" at any input agrees with 29 (prediction, exact count). This breaks the hypothesis of
`no_free_lunch` (all labellings), so its conclusion (half and half) must fail.
