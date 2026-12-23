# Predictions for "Position embeddings", written before any run

Written on 23 Dec 2026, before `position_embeddings.ipynb` was run. Not edited after the first run.

All random draws use seed 0. "Draws" means independent random inputs. `diff` is the largest absolute
difference over the draws.

## Checks of the theorems (numpy, 10,000 draws unless said)

Frequencies are drawn uniformly in [0.01, 3], positions and shifts in [-50, 50], vectors from a
standard normal. The sinusoidal signal has 16 frequencies.

| Check | Theorem | Number computed | Passes if | Control that must fail the same test |
|---|---|---|---|---|
| C1 | `rotary_score_depends_on_position_gap` | diff of the score before and after both positions are shifted | diff <= 1e-9 | key turned at a second frequency: diff > 0.1 |
| C2 | `turning_keeps_the_length` | diff of squared length before and after the turn | diff <= 1e-9 | the matrix with its lower right entry halved: diff > 0.1 |
| C3 | `rotary_score_is_a_cosine_of_the_gap` | diff of the score and `sizes × cos(frequency × gap + phase)` | diff <= 1e-9 | the sum of the positions in place of the gap: diff > 0.1 |
| C4 | `position_overlap_equals_sum_of_cosines_of_the_gap` | diff of overlap and sum of cosines of the gap | diff <= 1e-9 | a signal with the cosines only: diff > 0.1 |
| C5 | `position_overlap_does_not_change_under_a_shift` | diff of overlap before and after a shift | diff <= 1e-9 | cosines only: diff > 0.1 |
| C6 | `position_overlap_is_at_most_frequency_count` | largest overlap minus the number of frequencies | <= 1e-9 | sines and cosines of height 2 at one frequency: excess > 0.1 |
| C7 | `position_overlap_with_itself_equals_frequency_count` | diff of the self overlap and the number of frequencies | diff <= 1e-9 | cosines only: diff > 0.1 |
| C8 | `relative_bias_does_not_change_under_a_shift` | diff of the bias before and after a shift (whole positions) | diff = 0 | a bias read from the key position: diff > 0.1 |
| C9 | `relative_attention_layer_does_not_change_under_a_shift` | diff of a head's output, window of 8 positions, after moving the tokens (200 draws) | diff <= 1e-12 | the prefix `0 .. query` with new tokens in front: diff > 1e-3 |
| C10 | `learned_table_ties_no_two_positions` | diff of all other rows after one row is changed | diff = 0 | a table computed from shared weights: diff > 0.1 |

## Hypotheses (a small attention model, trained on the CPU, one seed)

Task: tokens drawn from 8 symbols; at every position `t >= 3` the answer is the token at `t - 3`.
One causal attention head (width 32, no skip), then a linear readout. Trained on sequences of
length 32. Five ways of giving the position: none, sinusoidal (added), learned table (added),
relative bias (looked up by the gap, gaps past 31 use the entry of gap 31), rotary.

- **H1.** At length 32, accuracy (positions 3 to 31) is at least 0.95 for the four position
  schemes. Control: with no position the accuracy is at most 0.30.
- **H2.** At length 64, on positions 32 to 63 (never trained): relative bias at least 0.90;
  rotary at least 0.80; learned table at most 0.30; sinusoidal at most 0.80. Each of the four
  is judged on its own.
- **H3.** In the trained model, take the query and key of one fixed token and the score at pairs
  `(p, p - 3)` for `p` from 3 to 31. Spread = (largest score minus smallest) divided by the mean
  absolute score. Rotary and relative bias: spread at most 1e-4. Sinusoidal and learned table:
  spread at least 0.1.
- **H4.** With the standard frequencies `1 / 10000^(i / 32)`, `i = 0 .. 31`, no whole gap from 1 to
  100,000 has overlap above 0.99 times the number of frequencies. Control: with all frequencies
  equal to `2π` every whole gap has overlap equal to the number of frequencies.
