# Predictions for the page "Attention: a weighted average, and one step of training"

Written on 23 Dec 2026, before the first run of `attention_one_step.ipynb`. Not edited after that run.

All runs are on the CPU, in float64, with one seed (2026). "Draws" are random inputs under that seed.
A check passes only if the prediction holds **and** its control fails in the way said.

## Checks of the theorems

| Check | Theorem | Number computed and tolerance | Control that must fail |
|---|---|---|---|
| C1 | `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one` | 10,000 score vectors, 2 to 20 scores: smallest share above 0, largest `abs(sum - 1)` at most 1e-12 | `exp(score)` not divided by the sum: median `abs(sum - 1)` above 0.1 |
| C2 | `attention_output_lies_among_the_values` | 10,000 outputs, 6 values in the plane: none outside the convex hull (tolerance 1e-9) | no softmax (raw scores as weights): more than half outside |
| C3 | `attention_stays_inside_a_region_with_no_dents` | values in the unit disc: largest output length at most 1 + 1e-12 | a region with a dent (ring from 0.5 to 1): more than 5% of outputs fall in the hole |
| C4 | `attention_keeps_merged_tokens_merged` | all values equal: largest gap at most 1e-12 | no softmax: median gap above 0.1 |
| C5 | `equal_scores_give_equal_shares` | largest `abs(share - 1/n)` at most 1e-15 | unequal scores: largest gap above 0.01 |
| C6 | `attention_with_equal_scores_is_the_plain_average` | largest gap to the mean at most 1e-12 | unequal scores: median gap above 0.01 |
| C7 | `attention_alone_never_spreads_the_tokens` | 200 starts, 6 tokens in the plane, 50 layers, scores that depend on the tokens: no token leaves the starting hull (1e-9) | the head returns 1.5 times a rotated token: tokens leave the hull |
| C8 | `every_token_gets_a_share` | bounds 0.5, 1, 3: smallest share over floor at least 1 - 1e-12 | scores of twice the bound: ratio below 1 |
| C9 | `two_weighted_averages_differ_by_at_most_the_spread` | gap over bound at most 1 + 1e-12; extreme weights reach at least 0.999 | weights below the claimed floor: ratio above 1 |
| C10 | `one_attention_layer_shrinks_the_spread` | two queries with worst-case scores: gap over bound at most 1 + 1e-12 | scores of twice the bound: ratio above 1 |
| C11 | `depth_merges_the_tokens_at_a_geometric_rate` | 8 tokens, scores that sort by side, bounds 0.5, 1, 3, 30 layers, 300 starts: spread over bound at most 1 + 1e-12 | scores of size 3 against the bound for 0.5: ratio above 1 at some layer |
| C12 | `one_gradient_step_from_zero_weights` | autograd step against the formula: largest gap at most 1e-12 | start from non-zero weights: median gap above 0.01 |
| C13 | `one_gradient_step_is_a_linear_attention_head` | largest gap at most 1e-12 | softmax put back: median gap above 0.01 |
| C14 | `further_gradient_step_is_a_head_that_reads_the_errors` | largest gap at most 1e-12 | the head reads labels, not errors: median gap above 0.01 |
| C15 | `hard_step_sends_no_gradient_back` | difference quotient of the step at 1,000 positive points: exactly 0 | a sigmoid: slope above 0.01 |
| C16 | `straight_through_forward_is_the_hard_step` | torch value of `(hard - soft).detach() + soft` against hard: at most 1e-12 | the stand-in alone: median gap above 0.01 |
| C17 | `straight_through_backward_has_the_stand_in_slope` | autograd slope against the stand-in's slope: at most 1e-12 | the hard step alone: gradient 0, so the gap is above 0.01 |
| C18 | `cold_softmax_picks_the_top_score` | 10,000 draws: miss over bound at most 1 + 1e-9 | twice the true lead claimed as the gap: ratio above 1 in some draws |
| C19 | `hopfield_recall_equals_ideal_denoiser` | unit keys and state: largest gap at most 1e-12 | keys of different lengths: median gap above 0.01 |
| C20 | `hopfield_recall_equals_ideal_denoiser_for_any_state` | keys of length 2.5, states of any length: at most 1e-12 | keys of different lengths: median gap above 0.01 |

## Hypotheses (claims the page only argues or recollects)

- **H1** (recollected, Dong et al.: attention alone loses differences fast). 32 tokens in 16 dimensions,
  each layer with fresh random query and key matrices, values equal to the tokens. Median over 50 draws of
  the spread (largest distance between two tokens) after 20 layers, over the spread at the start, is at most
  0.001.
- **H2** (argued: a skip connection keeps tokens apart). Same network with each layer
  `(tokens + attention(tokens)) / 2`. I expect the skip only to **slow** the merging: after 10 layers the
  median spread is at least 10 times that without the skip, and after 200 layers it is at most 0.01.
- **H3** (argued: "sharp attention merges slowly"). 8 tokens, score size 50, 30 layers, 300 starts. With
  random signs the median spread ratio is at most 0.01. With signs that sort by side it is at least 0.5.
  If both hold, large scores allow slow merging but do not force it.
- **H4** (argued: prompts with weak directions need more layers). A stack of linear-attention heads doing one
  gradient step per layer, two directions of strength 16 to 1, step 0.1 over the larger strength. The number
  of layers to leave 1% of the error is between 13 and 20 times larger for the weak direction. Control: two
  equal strengths give a ratio between 0.9 and 1.1.
- **H5** (recollected, von Oswald et al.: training finds the gradient step). One linear-attention head with a
  trained query matrix and key matrix, on fresh linear-regression prompts (5 input numbers, 20 examples).
  The product `key.T @ query` has cosine at least 0.95 with the identity, and its mean diagonal is within 15%
  of `1 / (20 + 5 + 1)`, the best single step by calculation. Control: labels independent of the inputs give a
  product of length below 0.2 times that of the best step.
- **H6** (argued, used in the advice: a softmax head cannot answer outside the labels it reads). On the same
  prompts, at least 5% of true answers lie outside the range of the 20 labels of the prompt.
- **H7** (argued on the old page: "an average is never steeper than what it averages, so attention cannot
  supply the slope"). I expect this sentence to be **false** for a head whose shares depend on the query. One
  query number, 6 tokens with fixed keys and values: the largest slope of the output against the query at score
  size 100 is at least 10 times that at score size 5.
- **H8** (argued, new: a head with 6 tokens and one query number crosses any level at most 5 times). Over
  2,000 random heads and 9 levels each, no output crosses a level more than 5 times. Control: scores that are
  waves of the query give more than 5 crossings in some head.
