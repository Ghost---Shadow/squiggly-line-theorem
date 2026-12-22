# Predictions for the second follow-up: the cheapest set

Written on 23 Dec 2026, before the F8 cells of `lottery_ticket_followup.ipynb` were written or
run. The earlier predictions files are not changed. This file is not edited after the run.

The theorem is `the_cheapest_weights_make_the_cheapest_ticket_of_their_size`. 200 random
least-squares models of 12 weights and 200 labels, seed 1, NumPy on the CPU. The cost of a set
is the measured rise of the loss when it is deleted at the fitted weights, with no retraining.
The ranked set holds the `k` lowest `strength × weight²`, for `k` = 3, 6, 9. It is compared
with every other set of `k` weights.

| | Case | Held if |
|---|---|---|
| F8a | Orthogonal features | no set costs less than the ranked one (relative margin 1e-9) in any model, for each `k` |
| F8b (control: features overlap, cosine 0.5 between every pair) | the sum of the theorem is lost | the ranked set is beaten in at least 20 of 200 models, for each `k`. At `k` = 6 another seed gave 66 (F2) |
| F8c (control: the hypothesis on the set is broken) | orthogonal features, the dearest deleted weight of the ranked set swapped for the dearest kept one | that set is beaten in all 200 models, for each `k` |
