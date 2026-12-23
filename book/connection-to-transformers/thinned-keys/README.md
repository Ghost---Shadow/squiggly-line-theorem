# A continuous Q, K and V: thinning the keys

**Proofs:** [`ThinnedKeys.lean`](ThinnedKeys.lean), [`EggCartonTransformer.lean`](../../connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean), [`LongContextBounds.lean`](../positions-that-carry-over/LongContextBounds.lean).
**Experiments:** [`thinned_keys.ipynb`](thinned_keys.ipynb), with the predictions written before it existed in [`PREDICTIONS-thinned-keys.md`](PREDICTIONS-thinned-keys.md).

> **Why it matters.** If the keys of attention are smooth in the position, they can be moved and merged,
> at a cost that can be bounded.
>
> **Where it fits.** A use of slope on long context, after [The position-score
> transformer](../position-score-transformer/README.md). [Looped transformers, as the wind tunnel in a
> loop](../looped-transformers/README.md) is next.

> With sinusoidal positions, `Q` and `K` are continuous functions of the position, so the
> score `Q @ K.T` can be read at any positions, not only at the whole numbers. The keys can
> then be thinned: moved to fewer kept positions and merged there. Merging is exact. Moving
> costs at most a known amount, which is small only for the slow waves.

**How to read this page.** It is a short course in eight sections. Section 1 states the
idea, which is the author's (8 Dec 2026). Section 2 fixes the notation, with the standard
names `Q`, `K`, `V`. Section 3 gives the head as PyTorch pseudocode. Sections 4 to 6 are
the theorems, one at a time: the statement in plain words and in Lean, the idea of the
proof, and an example by hand. Section 7 is what was measured. Section 8 says what it means for long contexts and
what is not shown.

**Prerequisites.** The chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) (the score as a
surface), the chapter [Attention](../../fundamentals-attention/attention/README.md) (the softmax average) and the chapter [The prompt: saying it again, and working in steps](../the-prompt/README.md) (a repeated token).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the notebook),
**recollected** (from the literature, not checked here) or **open**.

## 1. The idea

**The author's question (8 Dec 2026).** Replace the `Q`, `K` and `V` of a head by continuous
functions that are multiplied when needed. A sum of waves is continuous, so it can be
sampled as densely as wanted. For a long context, sample less densely.

A usual head has one query vector, one key vector and one value vector for each token, at
positions 0, 1, 2 and so on. The score table `Q @ K.T` has one entry for each pair of
tokens, so a context of `n` tokens costs `n × n` scores.

With sinusoidal position features the rows of `Q` and `K` are sums of waves in the
position. Nothing forces the position to be a whole number. So the keys can sit at
fewer positions than there are tokens.

Attention over a continuous domain is an established idea (**recollected**: Martins and
others, "Sparse and Continuous Attention Mechanisms", 2020 [@martins2020sparse]; its
title, authors and venue were checked, its content was read in summary only). Merging
tokens to shorten a context is too (**recollected**: [@bolya2023tome]). What this page adds is
what the squiggly line's tools say about the price.

## 2. Setting and notation

**Positions.** `i` is the position of the query and `j` the position of a key. Both may be
any real number.

**The three functions.** `features(x)` is the list `sin(ω x), cos(ω x)` over the chosen
frequencies `ω`.

- `Q(i) = W_Q @ features(i)`, the query at position `i`;
- `K(j) = W_K @ features(j)`, the key at position `j`;
- `V(j)`, the value of the token at position `j`. In this page a value is one number in a
  range `[lower_bound, upper_bound]`; a vector of values is handled one coordinate at a
  time.

**The score.** `score(i, j) = Q(i) @ K(j)`. By the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) it is an egg carton over
`(i, j)` when each coordinate of `Q` and `K` reads one frequency (**proved**,
`sinusoidal_score_is_an_egg_carton`). Its **slope limit** `L` is at most the sum over the
channels of `amplitude × (query frequency + key frequency)` (**proved**,
`sinusoidal_score_has_bounded_slope`).

**The output.** `output(i) = sum over the keys j of softmax_j(score(i, j)) × V(j)`.

**Thinning.** Choose **kept positions**, fewer than the tokens. Every key goes to its
nearest kept position; **spacing** is the farthest any key moves. The keys that land on one
kept position form a **bucket**.

**Reading the Lean statements.** `APPLY_SOFTMAX scores token` is the softmax share of one
token. `Model SurfaceInput` is a function of a pair of real numbers, here
`(i, j)`. `LipschitzWith slope_limit score` says the score has that slope limit.

## 3. The head, as PyTorch pseudocode

A sketch, not run.

```python
def features(positions, frequencies):
    # positions: any real numbers, shape (n,). Continuous in the position.
    angles = positions[:, None] * frequencies[None, :]
    return torch.cat([angles.sin(), angles.cos()], dim=-1)

class ContinuousHead(nn.Module):
    def __init__(self, frequencies, width):
        super().__init__()
        self.frequencies = frequencies
        self.W_Q = nn.Linear(2 * len(frequencies), width, bias=False)
        self.W_K = nn.Linear(2 * len(frequencies), width, bias=False)

    def forward(self, query_positions, key_positions, V, counts=None):
        Q = self.W_Q(features(query_positions, self.frequencies))   # Q(i)
        K = self.W_K(features(key_positions, self.frequencies))     # K(j)
        scores = Q @ K.T                                            # score(i, j)
        if counts is not None:
            scores = scores + counts.log()      # a bucket of c keys counts c times
        return scores.softmax(dim=-1) @ V

def thin(key_positions, V, factor):
    # Bucket the keys in runs of `factor`. Keep the mean position and the mean value.
    n = len(key_positions) // factor * factor
    kept_positions = key_positions[:n].reshape(-1, factor).mean(dim=1)
    kept_V = V[:n].reshape(-1, factor, V.shape[-1]).mean(dim=1)
    counts = torch.full((n // factor,), float(factor))
    return kept_positions, kept_V, counts

# the full head:     head(i, j, V)                    costs len(i) * len(j) scores
# the thinned head:  head(i, *thin(j, V, factor))     costs len(i) * len(j) / factor
```

## 4. Merging is exact

![Diagram, a schematic drawn by the notebook, not a measurement: sixteen keys on a line in four runs of four, an arrow from each key to the kept position of its run, and one merged key for each run with its score plus log 4.](thinned-keys-diagram-move-and-merge.png)

### Theorem 1 (keys at one position merge into one)

> Keys that have the same score are one key, with `log(count)` added to its score and the
> mean of their values as its value. The output does not change at all (**proved**).

**Idea of the proof.** The softmax weighs a key by `exp(score)`. A bucket of `count` keys
with one score weighs `count × exp(score)`, which is `exp(score + log(count))`. Their
values enter as a sum, which is `count` times their mean.

```lean
theorem keys_at_one_position_merge_into_one
    (bucket_of : Tokens → Buckets)
    (bucket_score : Buckets → ℝ)
    (values : Tokens → ℝ)
    (every_bucket_has_a_key : ∀ bucket,
      0 < (Finset.univ.filter (fun token => bucket_of token = bucket)).card) :
    let count : Buckets → ℝ := fun bucket =>
      (Finset.univ.filter (fun token => bucket_of token = bucket)).card
    let mean_value : Buckets → ℝ := fun bucket =>
      (∑ token ∈ Finset.univ.filter (fun token => bucket_of token = bucket),
        values token) / count bucket
    let key_scores : Tokens → ℝ := fun token => bucket_score (bucket_of token)
    let merged_scores : Buckets → ℝ := fun bucket =>
      bucket_score bucket + log (count bucket)
    ∑ token, APPLY_SOFTMAX key_scores token * values token
      = ∑ bucket, APPLY_SOFTMAX merged_scores bucket * mean_value bucket := by
```

*In words:* `bucket_of` says which bucket a key is in, and every key of a bucket has the
bucket's score. The left side is the head over all the keys, the right side the head over
one key for each bucket. It extends `repeated_token_gives_the_output_of_one_copy_with_log_added`
of the chapter [The prompt: saying it again, and working in steps](../the-prompt/README.md), where the copies also had to carry the same value.

**By hand.** Three keys with score 0 and values 1, 3 and 5. The output is the plain mean,
3. Put the first two in one bucket: score `0 + log 2`, value 2. The weights are 2/3 and
1/3, and `2 × 2/3 + 5 × 1/3 = 3`.

> **Key takeaway.** Once keys share a position, and the score reads positions only, keeping one of them with the bucket's mean value and a `log(count)` bonus loses nothing.

## 5. Moving the keys costs at most the slope times the move

### Lemma 2 (nearby scores, nearby output)

> If every score changes by at most `error`, every softmax share changes by at most the
> factor `exp(2 × error)`, and the output moves by at most `(exp(2 × error) - 1)` times the
> range of the values (**proved**).

**Idea of the proof.** A score that moves by `error` changes its `exp` by at most the
factor `exp(error)`. The total of the `exp`s changes by at most the same factor the other
way. A share is one divided by the other: `exp(2 × error)`. The shares add to one before
and after, so the output can be measured from the lower bound of the values, and each
share's change is at most `(exp(2 × error) - 1)` times the share.

```lean
theorem nearby_scores_move_the_average_by_at_most
    (scores other_scores : Tokens → ℝ)
    (values : Tokens → ℝ)
    {error lower_bound upper_bound : ℝ}
    (error_nonneg : 0 ≤ error)
    (scores_are_near : ∀ token, |scores token - other_scores token| ≤ error)
    (values_above_lower : ∀ token, lower_bound ≤ values token)
    (values_below_upper : ∀ token, values token ≤ upper_bound) :
    let output       := ∑ token, APPLY_SOFTMAX scores token * values token
    let other_output :=
      ∑ token, APPLY_SOFTMAX other_scores token * values token
    let value_range  := upper_bound - lower_bound
    |output - other_output| ≤ (exp (2 * error) - 1) * value_range := by
```

### Theorem 3 (moving the keys)

> Move every key by at most `spacing` and leave the query where it is. The output moves by
> at most `(exp(2 × L × spacing) - 1)` times the range of the values, where `L` is the
> slope limit of the score (**proved**).

**Idea of the proof.** Moving a key by `spacing` changes its score by at most
`L × spacing`: that is what a slope limit is. Then Lemma 2.

```lean
theorem moving_the_keys_moves_the_output_by_at_most
    (score : Model SurfaceInput)
    {slope_limit : ℝ≥0}
    (score_has_slope_limit : LipschitzWith slope_limit score)
    (query_position : ℝ)
    (key_position moved_position : Tokens → ℝ)
    (values : Tokens → ℝ)
    {spacing lower_bound upper_bound : ℝ}
    (keys_move_little : ∀ token,
      |key_position token - moved_position token| ≤ spacing)
    (values_above_lower : ∀ token, lower_bound ≤ values token)
    (values_below_upper : ∀ token, values token ≤ upper_bound) :
    let scores : Tokens → ℝ := fun token =>
      score (query_position, key_position token)
    let moved_scores : Tokens → ℝ := fun token =>
      score (query_position, moved_position token)
    let output       := ∑ token, APPLY_SOFTMAX scores token * values token
    let moved_output :=
      ∑ token, APPLY_SOFTMAX moved_scores token * values token
    let value_range  := upper_bound - lower_bound
    |output - moved_output|
      ≤ (exp (2 * (slope_limit * spacing)) - 1) * value_range := by
```

*In words:* `key_position` is where the keys are, `moved_position` where they are put. The
theorem is for any score surface with a slope limit, not only an egg carton.

**By hand: a slow wave.** One channel of amplitude 1, with the key reading the frequency
`π / 32` (a wave 64 positions long) and the query a frequency near zero. Then `L` is about
`π / 32 = 0.098`. Bucket the keys in pairs: each moves by 0.5, and the bound is
`exp(2 × 0.098 × 0.5) - 1 = 0.10` of the range. In runs of four each moves by at most 1.5:
`exp(0.29) - 1 = 0.34`.

**By hand: a fast wave.** The example of the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) has frequency `π / 2` and amplitude 2,
so `L` is at least `π = 3.14`. For pairs the bound is `exp(3.14) - 1 = 22` times the
range: it says nothing. A fast channel tells neighbours apart, and thinning puts
neighbours in one place.

![Diagram, an illustration drawn by the notebook from one head: the scores of one query along the keys for a slow head and for the same head with a fast channel added, with the kept positions marked.](thinned-keys-diagram-slow-and-fast.png)

> **Key takeaway.** Thinning is cheap exactly for the channels that are slow compared with the spacing: the price is set by `L × spacing`.

## 6. Thinning as the context grows

**Corollary 4 (stretch and thin together; argued from Theorem 3, not a separate Lean
statement).** Divide every frequency by `m` and multiply the spacing by `m`. The slope
limit is divided by `m`, so `L × spacing` and the bound of Theorem 3 do not change.

This is the stretch of the chapter [Positions that carry over](../positions-that-carry-over/README.md) (`stretched_position_code_is_less_steep`) joined to the
thinning. A context `m` times as long, read with frequencies `m` times as slow and keys `m`
times as sparse, costs the same number of scores as before and has the same bound. What is
given up is resolution: two tokens closer than the spacing can no longer be told apart by
position.

**Remark 5 (runs of keys).** When the keys are bucketed in runs of `factor`, the farthest
move is `(factor - 1) / 2`, which is not exactly proportional to the factor: 0.5, 1.5, 3.5,
7.5 for factors 2, 4, 8, 16. So with the frequencies divided by `m` and the factor
`2 × m`, `L × spacing` is `L × (1 - 1/(2m))`: it rises from half of `L` towards `L` and
stays below it. The bound is not constant; it has a ceiling. The first prediction for this
missed that and failed (Section 7).

**Dropping the fast channels.** A channel of amplitude `a` changes every score by at most
`a` when it is removed. So by Lemma 2, removing channels of total amplitude `a` moves the
output by at most `(exp(2 a) - 1)` times the range. Thinning by a factor needs the channels
faster than the new spacing removed or stretched first, or they wrap round: on positions
`spacing` apart, a frequency and that frequency plus `2π / spacing` are the same (the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) measured this failure on whole numbers).

## 7. What was measured

[`thinned_keys.ipynb`](thinned_keys.ipynb). One head of 8
slow channels (waves at least 64 positions long, amplitudes adding to 2), 256 keys, 64
queries, values in `[0, 1]`, 200 draws. The **change** is the largest difference between
the full output and the thinned output over the queries. All **measured**.

| factor | scores computed | bound (median) | change, smooth `V` | change, random `V` |
|---|---|---|---|---|
| 2 | 8192 | 0.16 | 0.0000094 | 0.00030 |
| 4 | 4096 | 0.54 | 0.000047 | 0.00065 |
| 8 | 2048 | 1.8 | 0.00020 | 0.0015 |
| 16 | 1024 | 7.8 | 0.00086 | 0.0028 |
| 32 | 512 | 88 | 0.0066 | 0.0052 |

The full head computes 16384 scores.

![Graph of measured numbers on logarithmic axes against the thinning factor: the median of the largest change and the mean change over the queries, for smooth and for random values, and the median bound.](thinned-keys-change-and-bound.png)

- **Merging was exact** (Theorem 1): the largest difference was `4.4e-16`. This checks the
  code, since the statement is proved.
- **The bound held in every draw** (Theorem 3), and it was very loose: at factor 4 the
  change was 0.00009 of the bound for smooth values and 0.001 for random values. At
  factor 32, with 32 times fewer scores, the output moved by less than 1% of the range.
- **A fast channel breaks it.** One added channel of frequency `π / 2` and amplitude 2
  made the change at factor 2 about 52 times larger (0.015 against 0.0003).

  ![Graph of measured numbers: the change at factor 2 for the slow head and for the slow head with one fast channel added.](thinned-keys-fast-channel.png)

- **Stretch and thin together: one prediction failed.** With `256 × m` keys, frequencies
  divided by `m` and factor `2 × m`, the number of scores stayed at 8192 and the change
  stayed nearly flat (1.35 times larger at `m = 8` than at `m = 1`). But the bound was
  predicted to stay within 30% and it doubled, from 0.16 to 0.31. The cause is Remark 5:
  the prediction took the spacing as proportional to the factor.

  ![Graph of measured numbers against the stretch m: the median of the largest change, the mean change over the queries and the median bound.](thinned-keys-stretch-and-thin.png)

## 8. What it means, and what is not shown

**What it says about the idea.** The idea holds in this form: with `Q` and `K` continuous in
the position, the keys can be thinned on the fly; merging is free and moving has a price
that is known before anything is run. The price is small only for slow channels. So
"decrease the density as the context grows" has to come with slower frequencies, and it
buys length at the cost of resolution.

### What is not shown

- **Content.** Every statement here is for a score that reads positions only. With content
  in the score, the keys of a bucket have different scores and Theorem 1 does not apply;
  merging is then an approximation (**recollected**: token merging), with no bound here.
- **`V` as a continuous function.** The values are averaged in buckets, which is a
  staircase, not a sum of waves. Fitting `V` with waves is not done.
- **A query between tokens.** `Q(i)` is defined for any real `i`; nothing here uses it.
- **A fully continuous attention,** with an integral over `j` in place of the sum
  (**recollected**: Martins and others).
- **Training.** Whether a head trained with thinned keys learns as well is not tested.
- **Why the bound is so loose.** The measured change was a hundred to ten thousand times
  below it. The bound takes every key to move the far way and every score to change the
  same way; a tighter statement, which would use that the moves inside a run cancel, is
  not proved.
- **A head with content, and a trained head.** The measurements are for random heads that
  read positions only.

## Key takeaways

**The big picture.** A head with sinusoidal positions already has a continuous score. Two
steps thin its keys: move them to kept positions (a bounded cost) and merge them there (no
cost).

**One line per result.**

- **Theorem 1.** Keys with one score are one key with `log(count)` added and the mean value.
- **Lemma 2.** Scores within `error` give an output within `(exp(2 × error) - 1)` of the range.
- **Theorem 3.** Moving keys by `spacing` costs at most `(exp(2 × L × spacing) - 1)` of the range.
- **Corollary 4.** Frequencies divided by `m` and spacing multiplied by `m`: the same bound.

## Our contributions

The facts about softmax are known; the page ties their price to a slope limit, and one prediction failed.

- **New link.** The change of a softmax average when its scores move, read as the price of thinning the
  keys: moving every key by at most `spacing` costs at most `(exp(2 × L × spacing) - 1)` of the range of
  the values, where `L` is the slope limit of the score. **proved**.
- **Negative result.** The prediction that the bound would stay within 30% when frequencies are slowed
  and keys thinned together **failed**: it doubled, from 0.16 to 0.31, because the farthest move in a run
  is not proportional to the run length.
- **New proof in Lean.** The merging of keys with one score and the stability of a softmax average under
  a change of scores; the proofs checked by Lean (`keys_at_one_position_merge_into_one`,
  `moving_the_keys_moves_the_output_by_at_most`) were written for this book. **proved**.
- **Known.** Proportional attention of Token Merging (Bolya and others 2023), softmax perturbation
  bounds, and attention over a continuous domain (Martins and others 2020).

## Bibliography

- [@martins2020sparse]
- [@bolya2023tome]

