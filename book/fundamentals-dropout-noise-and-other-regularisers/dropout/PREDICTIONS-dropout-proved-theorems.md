# Predictions for the three newly proved theorems

Written before the run of the new section of `dropout.ipynb`. The theorems are in
[`DropoutOneFeature.lean`](DropoutOneFeature.lean). This file is not edited after that run. One seed.

| Check | Theorem | What is computed | Passes if | Control, which must fail |
|---|---|---|---|---|
| P1 | `dropout_with_one_feature_is_least_at_the_shrunk_weight` | 100 random cases, 6 examples, one feature, mask variance `v` from 0 to 5 (a normal mask of mean 1, averaged exactly by quadrature): the numerical minimiser of the expected loss against `w_ls / (1 + v)`, and 1,000 random weights in each case | largest relative gap below `1e-6`, and no random weight lower by more than `1e-9` | the penalty without the feature size, `Σ x y / (Σ x² + v)`: largest gap above `1e-2` |
| P2 | `usual_mask_shrinks_the_least_squares_weight_by_the_keep_share` | keep shares 0.05 to 1 in steps of 0.05, all mask outcomes listed: numerical minimiser divided by `w_ls`, against the keep share | largest relative gap below `1e-6` | the keep share squared: largest gap above `1e-2` |
| P3 | `dropout_loss_does_not_see_a_rescaling_of_a_feature` | 100 cases, 6 features, factors of size 0.2 to 5 with random signs, all 64 masks: loss under dropout before and after | largest relative gap below `1e-10` | (a) plain loss plus weight decay `‖w‖²`, rescaled the same way; (b) features rescaled but weights not divided: the largest gap of each above `1e-2` |
