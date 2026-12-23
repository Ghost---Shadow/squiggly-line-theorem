# Predictions for the three theorems of `RotaryPositions.lean`, written before the run

Written on 23 Dec 2026, before the new cells of `position_embeddings.ipynb` were run. Seed 0. `diff` is the
largest absolute difference.

| Check | Theorem | Number computed | Passes if | Control that must fail the same test |
|---|---|---|---|---|
| C11 | `rotary_score_with_many_frequencies_depends_on_position_gap` | 16 pairs, 10,000 random draws: diff of the summed score before and after a shift | diff <= 1e-9 | the keys turned at 16 other frequencies: diff > 0.1 |
| C12 | `one_rotary_frequency_repeats_after_its_period` | 10,000 random draws: diff of the score when the query moves by `2π / frequency` | diff <= 1e-9 | the query moved by half that, `π / frequency`: diff > 0.1 |
| C13 | `rows_never_read_stay_where_they_started` | a learned table of 64 rows in the small attention model, trained on length 32 by 200 steps of plain gradient descent (learning rate 0.1): largest change of rows 32 to 63 | change = 0 exactly, while the largest change of rows 0 to 31 is above 1e-3 (so that training did something) | the same run with weight decay 0.1, which the theorem does not cover: change of rows 32 to 63 > 0.1 |
