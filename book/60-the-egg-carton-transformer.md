# 60. The egg carton transformer

**In the repository:**
[`EggCartonTransformer.lean`](../lean/SquigglyLine/Networks/EggCartonTransformer.lean),
note [`egg-carton-transformer.md`](notes/connections/egg-carton-transformer.md),
notebook [`egg_carton_transformer.ipynb`](../experiments/connections/egg_carton_transformer.ipynb),
diagrams [`diagrams_ch60_egg_carton_transformer.ipynb`](../experiments/diagrams/diagrams_ch60_egg_carton_transformer.ipynb).
**You need:** chapters 6, 36, 50 and 54.

Each statement is marked. **Proved**: checked by Lean in the file above.
**Measured**: a number from the notebook. **Recalled**: from memory or from
the literature, not checked here. **Open**: not known.

## The idea

A transformer keeps, for each head, a table of **scores**: one number for
each pair of positions, saying how much the token at the query position
looks at the token at the key position. The table has whole-number rows and
columns, because tokens sit at positions 0, 1, 2 and so on.

With sinusoidal position features (**recalled**: Vaswani and others, 2017)
that table is not really a table. It is a smooth surface over two real
numbers, the query position `p` and the key position `q`, and the table is
the surface read at the whole numbers. The surface is one the book has met:

> The score of an attention head, as a surface over the query position
> and the key position, is an egg carton. With rotary positions it is a
> single squiggly line, in the gap between the two positions.

This is the third step of a ladder. One input and a sum of waves is the
squiggly line of chapter 6. Two inputs and a sum of wave-times-wave is the
egg carton of chapter 50. An attention head is where a transformer
multiplies two inputs, a query and a key, so that is where the egg carton
sits.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: three panels. A sum of two waves over one input; an egg carton surface over two inputs; and the score of an attention head over the query position and the key position, with a dot at every pair of whole-number positions where tokens sit.](figures/ch60-diagram-ladder.png)

## An example you can do by hand

One channel of a head. On the query side it reads the wave of frequency
`π/2` with the two weights `(2, 0)`. On the key side it reads the same
frequency with the weights `(0, 1)`. A pair of weights has a length and an
angle: `(2, 0)` has length 2 and angle 0, and `(0, 1)` has length 1 and
angle `π/2`. So

    score(p, q) = 2 × sin(π p / 2) × sin(π q / 2 + π/2).

At the whole numbers 0, 1, 2, 3 the first sine is 0, 1, 0, -1 and the
second is 1, 0, -1, 0. The table of scores is

| | q = 0 | q = 1 | q = 2 | q = 3 |
|---|---|---|---|---|
| p = 0 | 0 | 0 | 0 | 0 |
| p = 1 | 2 | 0 | -2 | 0 |
| p = 2 | 0 | 0 | 0 | 0 |
| p = 3 | -2 | 0 | 2 | 0 |

The same formula has a value between the rows: at `p = 0.5`, `q = 0` it
is `2 × 0.707 × 1 = 1.41`. The table never shows that number.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: on the left the score surface as a heatmap with a dot and its value at each of the sixteen whole-number pairs and one marked point in between at 1.41; on the right the same sixteen numbers as the usual four by four score table.](figures/ch60-diagram-table-is-samples.png)

**What the head does with a row.** It takes the scores of one query
position, turns them into weights with the softmax (chapter 36), and
averages the values of the keys with those weights. For `p = 1` the
scores are 2, 0, -2, 0 and the weights are 0.776, 0.105, 0.014, 0.105.
Move the query half a step, to `p = 1.5`: the scores are 1.41, 0, -1.41,
0 and the weights 0.647, 0.157, 0.038, 0.157.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: on the left the score along the key position for the query positions 1 and 1.5, as two curves with dots at the four keys; on the right the softmax weights at the four keys for the two query positions, as bars.](figures/ch60-diagram-softmax-row.png)

**A common misunderstanding.** "So the attention matrix is continuous."
Only half of it. The **scores** are a continuous surface in both
positions. The **weights** change smoothly with the query position, as
the bars show, but they exist only at the keys: the softmax divides by a
sum over the tokens that are there. A fully continuous attention would
replace that sum by an integral over the key position. Nothing in this
chapter does that.

## The statement

A **channel** is one coordinate of the query and key vectors. Here it
reads one frequency on each side. `query_size` and `query_angle` are the
length and the angle of its two query weights, and the same for the key.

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

*Read aloud:* the score of a head with sinusoidal positions is the egg
carton whose amplitudes are the query size times the key size, whose
frequencies are the two frequencies each channel reads, and whose phases
are the angles of the weight pairs.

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

*Read aloud:* with rotary positions (chapter 54) the score depends on
the two positions only through their gap, and along the gap it is one
wave. `positions.1` is the query position and `positions.2` the key
position.

Named, not quoted: `sinusoidal_score_has_bounded_slope` (steeper),
`squeezed_sinusoidal_score_with_a_dominant_channel_covers_its_band`
(closer), `rotary_score_is_two_egg_carton_terms_with_tied_phases`, and
`rotary_score_covers_its_band_within_a_quarter_wave`.

## Why it is true

**A channel's reading is a shifted sine.** Write the two weights as
`size × cos(angle)` and `size × sin(angle)`. Then
`size × cos(angle) × sin(ω p) + size × sin(angle) × cos(ω p)` is
`size × sin(ω p + angle)`, by the addition formula for the sine
(`channel_reading_is_a_shifted_sine`). So two weights are an amplitude
and a phase.

**Multiply and add.** The score is the sum over channels of the query
reading times the key reading. Each product is one term of the egg
carton, `amplitude × sin(...) × sin(...)`.

**Rotary.** Turning the query pair by `ω p` and the key pair by `ω q`
adds those angles to the angles of the pairs. The dot product of two
pairs is the product of their lengths times the cosine of the angle
between them, and that angle is `ω (p - q)` plus the difference of the
two starting angles. The bumps of the egg carton become ridges along the
diagonals where `p - q` is constant.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: two heatmaps over the query position and the key position. Left, a sinusoidal score with a few channels, bumps and dips like an egg carton. Right, a rotary score, ridges along the diagonal.](figures/egg-carton-transformer-diagram-score-surfaces.png)

## What it explains

**Where the random phases come from.** The egg carton theorem assumes
phases drawn uniformly. A pair of weights drawn from a bell curve, as at
the usual start of training, has an angle that is uniform on the circle
(**recalled**; not in the Lean file). So an untrained head is a random
egg carton.

**What the theorem then says about a head.** Multiply every frequency by
a squeeze `s`. The score gets at most `s` times as steep. If one channel
is larger than the rest together, every score in its band is reached
within `1/s` of the distance. And before training, a loss that reads one
pair of positions at a time cannot tell the squeezed head from the plain
one (chapter 50).

**Rotary positions are the one-input theorem.** The rotary score is a
random-phase sine of the gap, so all three parts hold through chapter 6,
with no condition on a dominant channel. It reaches every value of its
band within a quarter of a wave, half the distance an egg carton term
needs, because moving the query forward and the key back changes the gap
twice as fast.

## How this meets the squiggly line

Slope and nearness (chapters 3 and 4), for a surface (chapter 50). The
head is the egg carton with its two inputs named: the positions of the
query and the key.

## Run it yourself

`python -m jupyter nbconvert --to notebook --execute --inplace experiments/connections/egg_carton_transformer.ipynb`

The predictions were written before the notebook existed
([`PREDICTIONS-egg-carton-transformer.md`](../experiments/connections/PREDICTIONS-egg-carton-transformer.md)).
200 draws of the phases, squeezes 1, 2, 4, 8, positions as real numbers.
All **measured**. No draw was over the slope bound, no data point was
beyond the reach, and the loss at the start was the same at every squeeze
(within 1.3 standard errors).

![Graph of measured numbers in three panels against the squeeze factor: the largest slope of the score surface with its bound, the mean nearest distance with the reach bound, and the loss at the start with error bars.](figures/egg-carton-transformer-three-parts.png)

**Two predictions failed.** On whole-number positions the nearest
distance did not fall with the squeeze: 2.44, 2.52, 4.21, 6.54, 6.39,
3.49 at squeezes 1 to 32. And one trained head did not travel less from
a more squeezed start: the travel was 6.3, 5.6 and 9.5 at squeezes 1, 2
and 4, and at squeeze 8 it did not learn the task in 2000 steps on any
of 5 seeds.

![Graph of measured numbers for the trained attention head: the cross-entropy at the start against the squeeze, and the distance the weights travelled until accuracy 0.9 against the squeeze, for squeezes 1, 2 and 4; squeeze 8 never reached it and has no points.](figures/egg-carton-transformer-trained-head.png)

The first failure has a simple cause. On whole numbers, a frequency and
that frequency plus `2π` give the same numbers, so squeezing past `π`
wraps round to a slow wave again.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: a slow wave and a wave whose frequency is larger by two pi, drawn finely, with dots at the whole-number positions where the two agree.](figures/ch60-diagram-whole-number-alias.png)

## What is not shown

- **Whole-number positions.** The theorems are for real positions.
  "Closer" was measured to fail on whole numbers, where tokens are.
- **The softmax.** Everything proved is about scores. The loss of a head
  reads a whole row through the softmax; its value at the start was
  higher for a more squeezed head (6.83 against 8.50, **measured**).
- **Content.** The score here reads positions only.
- **A channel that reads many frequencies,** as a dense query and key
  matrix does. The slope bound and the reach still hold; "no better"
  with shared phases is **open**.
- **No dominant channel.** Then no band is guaranteed (chapter 50).
- **A fully continuous attention,** with an integral over the key
  position in place of the sum.
- **Training.** Nothing says a trained egg carton head is better than a
  regular one. One comparison is in the note when it has been run.

## Check yourself

1. In the example, what is the score at `p = 3`, `q = 2`, and what is
   it at `p = 0.5`, `q = 2`?
2. A channel has query weights `(0, 3)` and key weights `(1, 0)`. What
   amplitude and what two phases does its egg carton term have?
3. A rotary score has frequency `π/2`, sizes 1 and 1, and both angles 0.
   What is it at gap 0, gap 1 and gap 2? Within what distance of any
   pair of positions does it reach every value from -1 to 1?

**Answers.** (1) `2 × sin(3π/2) × sin(π + π/2)` = `2 × (-1) × (-1)` = 2,
as in the table. At `p = 0.5`: `2 × 0.707 × (-1)` = -1.41. (2) The pair
`(0, 3)` has length 3 and angle `π/2`; `(1, 0)` has length 1 and angle
0. By `sinusoidal_score_is_an_egg_carton` the amplitude is `3 × 1` = 3
and the phases are `π/2` and 0. (3) By
`rotary_score_is_a_cosine_of_the_gap` it is `cos(π × gap / 2)`: 1, 0 and
-1. By `rotary_score_covers_its_band_within_a_quarter_wave` the distance
is `π / (2 × π/2)` = 1.

## Bibliography

- [@su2021roformer]

Previous: [59. The prompt](59-the-prompt.md) · Next: [Glossary](glossary.md)
