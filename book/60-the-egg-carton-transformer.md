# 60. The egg carton transformer

**Proofs:** [`EggCartonTransformer.lean`](../lean/SquigglyLine/Networks/EggCartonTransformer.lean).
**Experiments:** [`egg_carton_transformer.ipynb`](../experiments/connections/egg_carton_transformer.ipynb), diagrams in [`diagrams_ch60_egg_carton_transformer.ipynb`](../experiments/diagrams/diagrams_ch60_egg_carton_transformer.ipynb).
**In the repository:** note [`egg-carton-transformer.md`](notes/connections/egg-carton-transformer.md); what follows from it, [`thinned-keys.md`](notes/connections/thinned-keys.md).

> With sinusoidal positions, the score table `Q @ K.T` of an attention head is a smooth
> surface read at the whole numbers. The surface is an egg carton over the position of the
> query and the position of the key. With rotary positions it is a single squiggly line,
> in the gap between the two positions.

**How to read this page.** It is a short course in nine sections. Section 1 gives the
idea. Section 2 fixes the notation, with the standard names `Q`, `K` and `V`, and
Section 3 gives the head as PyTorch pseudocode. Section 4 is an example you can do by
hand. Sections 5 to 7 are the theorems, one at a time: the statement in plain words and in
Lean, the idea of the proof, and a picture. Section 8 is what was measured, and Section 9
what is not shown. Read a theorem's plain words first and its Lean statement only if you
want the exact hypotheses.

**Prerequisites.** **You need:** chapters 6 (the sine), 36 (the softmax), 50 (the egg
carton) and 54 (rotary positions).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the file above.
**Measured**: a number from the notebook. **Recalled**: from memory or from the
literature, not checked here. **Open**: not known.

## 1. The idea

A transformer keeps, for each head, a table of **scores**: one number for each pair of
tokens, saying how much the query token looks at the key token. The table has
whole-number rows and columns, because tokens sit at positions 0, 1, 2 and so on.

With sinusoidal position features (**recalled**: Vaswani and others, 2017) that table is
not really a table. It is a smooth surface over two real numbers, and the table is the
surface read at the whole numbers.

This is the third step of a ladder. One input and a sum of waves is the squiggly line of
chapter 6. Two inputs and a sum of wave-times-wave is the egg carton of chapter 50. An
attention head is where a transformer multiplies two inputs, a query and a key, so that is
where the egg carton sits.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: three panels. A sum of two waves over one input; an egg carton surface over two inputs; and the score of an attention head over the position of the query and the position of the key, with a dot at every pair of whole-number positions where tokens sit.](figures/ch60-diagram-ladder.png)

## 2. Setting and notation

**Positions.** `i` is the position of the query and `j` the position of a key. In a
transformer both are whole numbers. Here both may be any real number.

**Features.** `features(x)` is the list `sin(ω x), cos(ω x)` over the head's frequencies `ω`.

**The three matrices, as functions of the position.**

    Q(i) = query_matrix @ features(i)     # the query at position i
    K(j) = key_matrix @ features(j)       # the key at position j
    V(j)                                  # the value of the token at position j

**The head.**

    scores  = Q @ K.T               # scores[i, j] = Q(i) @ K(j)
    weights = softmax(scores)       # along j
    output  = weights @ V

**A channel** is one coordinate of `Q` and `K`. In this chapter a channel reads one
frequency on the query side and one on the key side, with two weights on each side (one
for the sine, one for the cosine). A pair of weights has a length and an angle: these are
`query_size`, `query_angle`, `key_size` and `key_angle`.

**What the Lean assumes, and what it does not.** Positions are real numbers. The score
reads positions only, with no content. Nothing is assumed about `V`: every theorem here
is about the scores.

**Reading the Lean statements.**

- `Model Channel` is one number for each channel.
- `GET_SINUSOIDAL_SCORE` is the function `(i, j) ↦ Q(i) @ K(j)`.
- `SurfaceInput` is a pair of real numbers; `positions.1` is `i` and `positions.2` is `j`.
- `MAKE_RANDOM_EGG_CARTON amplitudes frequencies_1 frequencies_2` is the egg carton of
  chapter 50, and `.eval phases` gives it its phases.

## 3. The head, as PyTorch pseudocode

A sketch, not run. The code that was run is in the notebook.

```python
def features(positions, frequencies):
    # positions may be any real numbers, not only 0, 1, 2, ...
    angles = positions[:, None] * frequencies[None, :]
    return torch.cat([angles.sin(), angles.cos()], dim=-1)

class EggCartonHead(nn.Module):
    def __init__(self, frequencies, channels):
        super().__init__()
        self.frequencies = frequencies
        self.W_Q = nn.Linear(2 * len(frequencies), channels, bias=False)
        self.W_K = nn.Linear(2 * len(frequencies), channels, bias=False)

    def score_surface(self, query_positions, key_positions):
        Q = self.W_Q(features(query_positions, self.frequencies))   # Q(i)
        K = self.W_K(features(key_positions, self.frequencies))     # K(j)
        return Q @ K.T                                              # an egg carton over (i, j)

    def forward(self, query_positions, key_positions, V):
        scores = self.score_surface(query_positions, key_positions)
        weights = scores.softmax(dim=-1)        # a sum over the keys that are there
        return weights @ V

# The usual score table is the surface read at the whole numbers:
#   table = head.score_surface(torch.arange(n), torch.arange(n))
# The same surface between the tokens:
#   head.score_surface(torch.tensor([0.5]), torch.arange(n))
# Rotary positions: turn each pair of Q by frequency * i and each pair of K by
# frequency * j before the product. The score then reads only the gap i - j.
```

## 4. An example you can do by hand

One channel. On the query side it reads the wave of frequency `π/2` with the two weights
`(2, 0)`: length 2, angle 0. On the key side it reads the same frequency with the weights
`(0, 1)`: length 1, angle `π/2`. So

    Q(i) = 2 × sin(π i / 2)
    K(j) = sin(π j / 2 + π/2)
    score(i, j) = Q(i) × K(j).

At the whole numbers 0, 1, 2, 3, `Q` is 0, 2, 0, -2 and `K` is 1, 0, -1, 0. The table
`Q @ K.T` is

| | j = 0 | j = 1 | j = 2 | j = 3 |
|---|---|---|---|---|
| i = 0 | 0 | 0 | 0 | 0 |
| i = 1 | 2 | 0 | -2 | 0 |
| i = 2 | 0 | 0 | 0 | 0 |
| i = 3 | -2 | 0 | 2 | 0 |

The same formula has a value between the rows: at `i = 0.5`, `j = 0` it is
`2 × 0.707 × 1 = 1.41`. The table never shows that number.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: on the left the score surface as a heatmap with a dot and its value at each of the sixteen whole-number pairs and one marked point in between at 1.41; on the right the same sixteen numbers as the usual four by four score table.](figures/ch60-diagram-table-is-samples.png)

**What the head does with a row.** It takes the scores of one query, turns them into
weights with the softmax (chapter 36), and averages `V` with those weights. For `i = 1`
the scores are 2, 0, -2, 0 and the weights are 0.776, 0.105, 0.014, 0.105. Move the query
half a step, to `i = 1.5`: the scores are 1.41, 0, -1.41, 0 and the weights 0.647, 0.157,
0.038, 0.157.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: on the left the score along the position of the key for the queries at 1 and 1.5, as two curves with dots at the four keys; on the right the softmax weights at the four keys for the two queries, as bars.](figures/ch60-diagram-softmax-row.png)

**A common misunderstanding.** "So the attention matrix is continuous." Only half of it.
The **scores** are a continuous surface in `i` and `j`. The **weights** change smoothly
with `i`, as the bars show, but they exist only at the keys: the softmax divides by a sum
over the tokens that are there. A fully continuous attention would replace that sum by an
integral over `j`. Nothing in this chapter does that.

> **Key takeaway.** `Q @ K.T` is a surface sampled at the tokens. The softmax weights are not a surface: they belong to the keys that are present.

## 5. The score is an egg carton

### Lemma 1 (a channel's reading is a shifted sine)

> Two weights on `sin(ω x)` and `cos(ω x)` are one sine with an amplitude and a phase
> (**proved**, `channel_reading_is_a_shifted_sine`).

**Idea of the proof.** Write the two weights as `size × cos(angle)` and
`size × sin(angle)`. Then `size × cos(angle) × sin(ω x) + size × sin(angle) × cos(ω x)`
is `size × sin(ω x + angle)`, by the addition formula for the sine.

### Theorem 2 (the sinusoidal score is an egg carton)

> The score `Q(i) @ K(j)` is the egg carton whose amplitudes are the query size times the
> key size, whose frequencies are the two frequencies each channel reads, and whose phases
> are the angles of the weight pairs (**proved**).

**Idea of the proof.** The score is the sum over the channels of the query reading times
the key reading. By Lemma 1 each product is `amplitude × sin(...) × sin(...)`, one term
of the egg carton.

```lean
theorem sinusoidal_score_is_an_egg_carton
    (query_size key_size query_frequency key_frequency
      query_angle key_angle : Model Channel) :
    GET_SINUSOIDAL_SCORE query_size key_size query_frequency key_frequency
        query_angle key_angle
      = (MAKE_RANDOM_EGG_CARTON (GET_SCORE_AMPLITUDE query_size key_size)
          query_frequency key_frequency).eval
          (GET_SCORE_PHASES query_angle key_angle) := by
```

*In words:* the left side is the head's score as a function of `(i, j)`; the right side
is the egg carton of chapter 50 with the head's numbers put in.

> **Key takeaway.** Every theorem about the egg carton is a theorem about `Q @ K.T`.

## 6. Rotary positions: one wave in the gap

### Theorem 3 (the rotary score is a cosine of the gap)

> With rotary positions (chapter 54; [@su2021roformer]) the score depends on `i` and `j`
> only through the gap `i - j`, and along the gap it is one wave (**proved**).

**Idea of the proof.** Turning the query pair by `ω i` and the key pair by `ω j` adds
those angles to the angles of the pairs. The dot product of two pairs is the product of
their lengths times the cosine of the angle between them, and that angle is `ω (i - j)`
plus the difference of the two starting angles.

```lean
theorem rotary_score_is_a_cosine_of_the_gap
    (query_size key_size query_angle key_angle frequency : ℝ)
    (positions : SurfaceInput) :
    let gap   := positions.1 - positions.2
    let phase := query_angle - key_angle
    GET_ROTARY_SCORE query_size key_size query_angle key_angle frequency
        positions
      = query_size * key_size * cos (frequency * gap + phase) := by
```

*In words:* `positions.1` is `i` and `positions.2` is `j`. The bumps of the egg carton
become ridges along the diagonals where `i - j` is constant. It is also two egg carton
terms with tied phases (`rotary_score_is_two_egg_carton_terms_with_tied_phases`).

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: two heatmaps over the position of the query and the position of the key. Left, a sinusoidal score with a few channels, bumps and dips like an egg carton. Right, a rotary score, ridges along the diagonal.](figures/egg-carton-transformer-diagram-score-surfaces.png)

> **Key takeaway.** A rotary head is the one-input squiggly line of chapter 6, with the gap as its input.

## 7. What the egg carton theorems then say about a head

**Where the random phases come from.** The egg carton theorem assumes phases drawn
uniformly. A pair of weights drawn from a bell curve, as at the usual start of training,
has an angle that is uniform on the circle (**recalled**; not in the Lean file). So an
untrained head is a random egg carton.

**Proposition 4 (steeper; proved, `sinusoidal_score_has_bounded_slope`).** The slope of
the score is at most the sum over the channels of `amplitude × (query frequency + key
frequency)`. Multiply every frequency by a squeeze `s` and the bound is `s` times larger.

**Proposition 5 (closer; proved,
`squeezed_sinusoidal_score_with_a_dominant_channel_covers_its_band`).** If one channel is
larger than the rest together, every score in its band is reached within `1/s` of the
distance.

**No better (chapter 50).** Before training, a loss that reads one pair `(i, j)` at a
time cannot tell the squeezed head from the plain one.

**Proposition 6 (rotary; proved, `rotary_score_covers_its_band_within_a_quarter_wave`).**
The rotary score is a random-phase sine of the gap, so all three parts hold through
chapter 6, with no condition on a dominant channel. It reaches every value of its band
within a quarter of a wave, half the distance an egg carton term needs, because moving
the query forward and the key back changes the gap twice as fast.

### How this meets the squiggly line

Slope and nearness (chapters 3 and 4), for a surface (chapter 50). The head is the egg
carton with its two inputs named: the position of the query and the position of the key.

## 8. What was measured

### Run it yourself

`python -m jupyter nbconvert --to notebook --execute --inplace experiments/connections/egg_carton_transformer.ipynb`

The predictions were written before the notebook existed
([`PREDICTIONS-egg-carton-transformer.md`](../experiments/connections/PREDICTIONS-egg-carton-transformer.md)).
200 draws of the phases, squeezes 1, 2, 4, 8, positions as real numbers. All
**measured**. No draw was over the slope bound, no data point was beyond the reach, and
the loss at the start was the same at every squeeze (within 1.3 standard errors).

![Graph of measured numbers in three panels against the squeeze factor: the largest slope of the score surface with its bound, the mean nearest distance with the reach bound, and the loss at the start with error bars.](figures/egg-carton-transformer-three-parts.png)

**Two predictions failed.** On whole-number positions the nearest distance did not fall
with the squeeze: 2.44, 2.52, 4.21, 6.54, 6.39, 3.49 at squeezes 1 to 32. And one trained
head did not travel less from a more squeezed start: the travel was 6.3, 5.6 and 9.5 at
squeezes 1, 2 and 4, and at squeeze 8 it did not learn the task in 2000 steps on any of 5
seeds.

![Graph of measured numbers for the trained attention head: the cross-entropy at the start against the squeeze, and the distance the weights travelled until accuracy 0.9 against the squeeze, for squeezes 1, 2 and 4; squeeze 8 never reached it and has no points.](figures/egg-carton-transformer-trained-head.png)

The first failure has a simple cause. On whole numbers, a frequency and that frequency
plus `2π` give the same numbers, so squeezing past `π` wraps round to a slow wave again.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: a slow wave and a wave whose frequency is larger by two pi, drawn finely, with dots at the whole-number positions where the two agree.](figures/ch60-diagram-whole-number-alias.png)

## 9. What to do with it, and what is not shown

**Sampling the keys less densely.** Because `Q(i)` and `K(j)` are defined at every
position, the keys need not sit at every whole number. The note
[`thinned-keys.md`](notes/connections/thinned-keys.md) proves what it costs to move the
keys to fewer positions and merge them there (`moving_the_keys_moves_the_output_by_at_most`,
`keys_at_one_position_merge_into_one`).

### What is not shown

- **Whole-number positions.** The theorems are for real positions. "Closer" was measured
  to fail on whole numbers, where tokens are.
- **The softmax.** Everything proved in this chapter is about scores. The loss of a head
  reads a whole row through the softmax; its value at the start was higher for a more
  squeezed head (6.83 against 8.50, **measured**).
- **Content.** The score here reads positions only.
- **A channel that reads many frequencies,** as dense query and key matrices do. The slope
  bound and the reach still hold; "no better" with shared phases is **open**.
- **No dominant channel.** Then no band is guaranteed (chapter 50).
- **A fully continuous attention,** with an integral over `j` in place of the sum.
- **Training.** Nothing says a trained egg carton head is better than a regular one. One
  comparison is in the note when it has been run.

## Check yourself

1. In the example, what is the score at `i = 3`, `j = 2`, and what is it at `i = 0.5`,
   `j = 2`?
2. A channel has query weights `(0, 3)` and key weights `(1, 0)`. What amplitude and what
   two phases does its egg carton term have?
3. A rotary score has frequency `π/2`, sizes 1 and 1, and both angles 0. What is it at
   gap 0, gap 1 and gap 2? Within what distance of any pair of positions does it reach
   every value from -1 to 1?

**Answers.** (1) `2 × sin(3π/2) × sin(π + π/2)` = `2 × (-1) × (-1)` = 2, as in the
table. At `i = 0.5`: `2 × 0.707 × (-1)` = -1.41. (2) The pair `(0, 3)` has length 3 and
angle `π/2`; `(1, 0)` has length 1 and angle 0. By `sinusoidal_score_is_an_egg_carton`
the amplitude is `3 × 1` = 3 and the phases are `π/2` and 0. (3) By
`rotary_score_is_a_cosine_of_the_gap` it is `cos(π × gap / 2)`: 1, 0 and -1. By
`rotary_score_covers_its_band_within_a_quarter_wave` the distance is
`π / (2 × π/2)` = 1.

## Key takeaways

**The big picture.** With sinusoidal positions `Q` and `K` are continuous functions of the
position, and `Q @ K.T` is an egg carton sampled at the tokens. The softmax weights are
smooth in the query's position but exist only at the keys.

**One line per result.**

- **Lemma 1.** Two weights on a sine and a cosine are an amplitude and a phase.
- **Theorem 2.** The sinusoidal score is an egg carton over `(i, j)`.
- **Theorem 3.** The rotary score is one wave in the gap `i - j`.
- **Propositions 4 to 6.** Squeezed, the score is steeper and (with a dominant channel, or rotary) closer, and at the start no better.

## Bibliography

- [@su2021roformer]

Previous: [59. The prompt](59-the-prompt.md) · Next: [Glossary](glossary.md)
