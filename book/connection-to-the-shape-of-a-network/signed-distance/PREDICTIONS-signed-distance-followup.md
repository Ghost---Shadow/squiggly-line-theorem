# Follow-up predictions for "Signed distance functions"

Written after the first run of [`signed_distance.ipynb`](signed_distance.ipynb) and before the reruns
below. The first verdicts stay as they are: they are printed by the notebook and saved in
`signed_distance_results.json`.

## C4 failed: field steps passed through on 0.08 and 0.16 per cent of crossing rays (`k` = 4, 8)

**Cause found.** All three crossings lie at `x` between 8.0 and 8.2. The field was the distance to the
line sampled on `[-8, 8]`, and a ray of length 6 from the box reaches `|x| = 9`. Past 8 the sampled line
has ended, so the computed field is too large there. The height and the marched crossing use the true
sine. The error is in the set-up, not in the steps.

**C4b.** The same rays and the same rules, with the field computed from the line sampled on `[-12, 12]`
(600 001 samples). Prediction: field steps pass through on no ray for any `k`; height/stretch steps on
none; height steps still on at least 5 per cent at `k` = 4 and 8.

## H5 failed: steps minus the margin still passed through on 6.0 per cent of crossing rays

**Suspected cause.** The margin was measured on the box, and the rays leave the box, where the network
saw no data. Not checked before this file was written.

**H5b.** The same network, rays and margin, but a ray ends where it leaves the box, and only crossings
inside the box are counted. Prediction: full steps pass through on at least 1 per cent; steps minus the
margin on at most 0.1 per cent.
