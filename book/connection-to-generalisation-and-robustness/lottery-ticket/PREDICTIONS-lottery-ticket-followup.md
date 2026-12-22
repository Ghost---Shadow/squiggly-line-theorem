# Predictions for the follow-up notebook: the controls

Written on 23 Dec 2026, before `lottery_ticket_followup.ipynb` was written or run. It does not
replace [`PREDICTIONS-lottery-ticket.md`](PREDICTIONS-lottery-ticket.md). This file is not edited
after the run. A prediction that fails is reported as failed on the page.

NumPy float64 on the CPU, one seed (0). Each check takes a hypothesis of a theorem away and
asks that the conclusion then breaks. "Overlapping features" means: every pair of features has
the cosine 0.5.

| | Theorem and hypothesis | What is computed | Held if |
|---|---|---|---|
| F1 | The swap theorem: the swapped-in weight costs less. | 1 000 random models of 12 weights with 6 deleted. Swap a deleted weight for a kept one that costs less, and, as the control, for one that costs more. | cheaper: the cost rises in none; dearer (control): it rises in all |
| F2 | The cost formula and the cheapest set: orthogonal features. | 200 least-squares models, 12 weights, 200 labels, unequal lengths, 6 deleted. The rise of the loss against `0.5 × Σ strength × weight²`; the set of the 6 lowest `strength × weight²` against the cheapest of all 924 sets (no retraining). Orthogonal and overlapping features. | orthogonal: relative gap at most 1e-9 and the ranked set is the cheapest in all 200. Overlapping (control): the gap is over 1% in at least 100, and the ranked set is not the cheapest in at least 40 |
| F3 | A ticket alone takes the same path: orthogonal features. | Gradient descent, 200 steps, 12 weights, 6 deleted, from one random start: the kept weights alone against inside the whole model. | orthogonal: largest difference at most 1e-12. Overlapping (control): at least 0.01 |
| F4 | Two starts come together: `0 < rate × strength < 2`. | The distance between two starts after 200 steps over the distance at the start, for `rate × strength` = 0, 0.1, 1.9, 2.1. | 0.1 and 1.9: at most 1e-6. Controls: at 0 it is 1 (to 1e-12), at 2.1 it is over 1e6 |
| F5 | Not proved: with equal strengths, the order of the sizes after `t` steps from zero is the order of the sizes of the best values. | 50 weights, rank correlation for every `t` from 1 to 200. | equal strengths: 1 at every `t` (to 1e-12). Unequal, lognormal sigma 1.5 (control): under 0.9 at `t = 5` |
| F6 | Pruning moves the fit farther by the root of the ratio: tight features. | Outputs of dimension 20, 40 kept and 60 dropped weights, 200 random label vectors, the travel of the pruned model over the travel of the whole model. | tight: within 1e-10 of `√((kept + dropped) / kept)` for every label. Random Gaussian features (control): the ratio's (largest − smallest) / mean is over 0.1 |
| F7 | Pruning slows a direction down: `rate × (kept + dropped) ≤ 1`. | The size of the share left after 10 steps, kept strength 1, dropped 2, at `rate × 3` = 0.9 and 2.5. | 0.9: the whole model's share is not above the pruned one's. 2.5 (control): it is above |
