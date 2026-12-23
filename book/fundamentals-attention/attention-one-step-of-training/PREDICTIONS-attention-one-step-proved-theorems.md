# Predictions for the theorems of `AttentionHeads.lean`

Written on 23 Dec 2026, before the first run of the new section of `attention_one_step.ipynb`. Not edited
after that run. One seed (2026), CPU, float64. A check passes only if the claim holds **and** the control,
a wrong version of the claim, fails.

| Check | Theorem | Expected number and criterion | Control that must fail |
|---|---|---|---|
| P1 | `attention_with_a_halved_skip_still_merges_the_tokens` | 8 tokens, score bounds 0.5, 1 and 3, 30 layers, 300 starts, signs that sort by side and random signs: spread over the bound at most 1 + 1e-12 at every layer from 1 on. At bound 0.5 by side the spread after 30 layers, over the start, is between 1e-6 and 0.0023 | the bound without the halving, `(1 - exp(-2 B)) ** L`: the spread of the halved-skip layer goes above it |
| P2 | `a_lead_of_temperature_times_a_log_gives_the_top_score_all_but_the_miss` | 10,000 draws (2 to 1,000 choices, miss from 1e-4 to 0.8), rivals all exactly at the lead below the top: top share at least 1 - miss (1e-12), and the true miss over the allowed one is `1 / (1 + miss)` to 1e-6 | half the lead: the top share is below 1 - miss in more than 90% of the draws with more than 2 choices |
| P3 | `a_stack_of_linear_heads_is_gradient_descent_from_zero` | 100 random prompts, 30 layers, gradient descent by autograd: largest gap to the sum of the heads' outputs at most 1e-12 | heads that read the labels instead of the errors: median gap after 30 layers above 0.01 |
| P4 | `slope_of_a_head_is_the_score_size_times_a_covariance` | 200 random heads, score sizes 1, 5, 20 and 100, 50 queries each: central difference (step 1e-6 over the size) against `size * covariance`, largest gap over the size at most 1e-6 | the covariance without the factor `size`: median relative gap above 0.5 at sizes 5, 20 and 100 |
| P5 | `slope_of_a_head_is_at_most_score_size_times_a_quarter_of_the_ranges` | the same heads and 10,000 more: slope over the bound at most 1 + 1e-12; two tokens with keys and values -1 and 1 at query 0 reach at least 0.999 | an eighth of the product of the ranges instead of a quarter: broken by the two-token head |
