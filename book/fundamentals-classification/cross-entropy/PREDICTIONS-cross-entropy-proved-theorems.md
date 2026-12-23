# Predictions for the theorems of SoftLabels.lean

Written on 23 Dec 2026, before any run of these checks. Not edited after the first run.
float64, one seed (`numpy.random.default_rng([0, stream])`), CPU. "Entropy" is
`-sum of label × log label`. "Gap" is the largest absolute difference over all draws.

| # | Theorem | Number to compute | Holds if | Control that must fail |
|---|---|---|---|---|
| P1 | `cross_entropy_is_at_least_the_entropy_of_the_labels` | 10 000 draws, 2 to 10 classes, labels from a flat Dirichlet, scores normal with spread 3: loss minus entropy | never below -1e-12 | labels uniform in (0,1) that do not add to one: loss is below the entropy by more than 0.1 in > 1% of draws |
| P2 | `cross_entropy_equals_the_entropy_where_the_shares_are_the_labels` | 10 000 draws, scores = log label + a constant: loss against entropy | gap ≤ 1e-12 | with 0.5 added to the first score the median of loss − entropy is > 0.01 |
| P3 | `cross_entropy_equals_the_entropy_only_where_the_shares_are_the_labels` | 300 draws: minimise the loss from random scores and compare shares with labels; 10 000 draws with a random shift of at least 0.01 between the scores: loss − entropy | shares within 1e-5 of the labels; every shifted draw has loss − entropy > 0 | "the best scores are unique" must fail: adding one constant to all scores leaves the loss equal to the entropy (within 1e-12) |
| P4 | `where_the_shares_are_the_labels_the_lead_is_the_log_of_the_label_ratio` | the 300 minimisers of P3: lead of the first score over the second against log of the label ratio; label smoothing 0.1 with 3, 10, 100 classes | gap ≤ 1e-4 | "lead = label ratio − 1" has a median gap > 0.1 |
| P5 | `cross_entropy_of_zero_scores_is_the_log_of_the_class_count` | 1 to 1000 classes, any real labels, zero scores | gap to ln K ≤ 1e-12 | all scores equal to 1 with the same labels: median gap > 0.1 |
| P6 | `push_on_a_score_is_at_most_one` | 10 000 draws, scores in [-30, 30], labels in [0, 1] | largest share − label in size ≤ 1 | labels in [-1, 2]: size above 1 in > 1% of draws |
| P7 | `sigmoid_is_the_softmax_of_two_classes` | 10 000 scores in [-30, 30]: share of "yes" of the scores (score, 0) against the sigmoid | gap ≤ 1e-12 | the scores (score, -score): median gap > 0.1 |
