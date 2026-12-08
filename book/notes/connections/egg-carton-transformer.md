# The egg carton transformer

**In the repository:** the plan is in
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md), "Priority 1". The egg carton
is in [chapter 50](../../50-the-egg-carton.md) and [`egg-carton.md`](egg-carton.md); position
features are in [chapter 54](../../54-positions-that-carry-over.md) and
[`Positions.lean`](../../../lean/SquigglyLine/Networks/Positions.lean). The Lean file for this
page is [`EggCartonTransformer.lean`](../../../lean/SquigglyLine/Networks/EggCartonTransformer.lean).

Written on 8 Dec 2026. The author left "egg carton transformer" undefined on purpose; this page
is the definition chosen, and the plain-English proofs that come before the Lean (step 1 of the
order of work). Each claim is marked **proved** (in the Lean file above), **recalled** (a
textbook fact, not proved here), or **open**.

> The attention score of a transformer with sinusoidal position features, seen as a surface over
> the query's position and the key's position, is an egg carton. With rotary positions it is
> less than an egg carton: one squiggly line, in the gap between the two positions.

## Why attention, and not the feed-forward block

The egg carton is the book's model of two inputs that meet by **multiplying**: a wave across
times a wave up. A transformer has one place where two inputs multiply: the attention score, a
query times a key. Everything else in the layer adds, averages, or acts on one token alone. So
the egg carton is already inside a transformer, and nothing has to be replaced to find it.

## The model

A token at position `p` carries **sinusoidal position features** (**recalled**: Vaswani and
others, "Attention Is All You Need", 2017): for each chosen frequency `ω`, the pair
`(sin(ω p), cos(ω p))`.

A **channel** of an attention head is one coordinate of its query and key vectors. In the model
of this page, a channel reads one frequency pair on the query side with two weights, and one
frequency pair on the key side with two weights:

    query_reading(p) = u₁ × sin(ω_q p) + u₂ × cos(ω_q p)
    key_reading(q)   = v₁ × sin(ω_k q) + v₂ × cos(ω_k q)
    score(p, q)      = sum over channels of query_reading(p) × key_reading(q)

Two things are simplified. Only the position features are read, not the token's content. And a
channel reads one frequency on each side; a real channel reads a weighted sum of all of them
(see "What is not shown").

## Statement 1: a channel's reading is a shifted sine (**proved**)

Write the two weights by their length and angle: `u₁ = size × cos(angle)`,
`u₂ = size × sin(angle)`. Then

    query_reading(p) = size × sin(ω_q p + angle).

*Why.* It is the addition formula:
`sin(a + b) = sin(a) cos(b) + cos(a) sin(b)`, with `a = ω_q p` and `b = angle`.

So the two weights of a channel are an amplitude and a phase. **The phase of the egg carton is
the angle of the weight pair.**

## Statement 2: the score is an egg carton (**proved**)

Multiply the two readings of each channel and add up:

    score(p, q) = sum over channels of
        query_size × key_size × sin(ω_q p + query_angle) × sin(ω_k q + key_angle).

That is the egg carton of chapter 50, term for term: the amplitude of a term is
`query_size × key_size`, its two frequencies are `ω_q` and `ω_k`, and its two phases are the two
angles. The input `x` is the query's position and the input `y` is the key's position.

**Where the random phases come from (recalled).** A pair of weights drawn from a Gaussian, as
at the usual start of training, has an angle that is uniform on the circle and independent of its
length. So at the start each phase is drawn uniformly and independently, which is the egg
carton's assumption. This fact is not proved in the Lean file; the theorems there hold for every
choice of the angles, and the one about distributions is the egg carton's own.

**An example by hand.** One channel. The query reads frequency 2 with weights `(2, 0)`: size 2,
angle 0. The key reads frequency 1 with weights `(1, 0)`: size 1, angle 0. The score is
`2 × sin(2p) × sin(q)`, the worked example of chapter 50. At `p = π/4`, `q = π/2` it is
`2 × 1 × 1 = 2`, the top of its band.

## Statement 3: what the egg carton theorem says about attention (**proved**, by Statement 2)

Squeeze the positions: multiply every frequency by a factor `s`. Then:

- **Steeper.** The score changes by at most
  `s × sum of query_size × key_size × (ω_q + ω_k)` per unit of position
  (`every_egg_carton_has_bounded_slope`). Attention that tells neighbouring positions apart
  more sharply pays for it in slope.
- **Closer.** If one channel is larger than all the others together, every score in its band is
  reached within `max(π/ω_q, π/ω_k) / s` of any pair of positions
  (`squeezed_dominant_egg_carton_covers_its_band`). Whatever score the task wants at a pair of
  positions, the surface already has it nearby, and nearer for a larger squeeze.
- **No better.** With uniform angles, the distribution of the score at one pair of positions is
  the same at every pair and for every choice of frequencies
  (`squeezing_an_egg_carton_changes_no_one_point_distribution`). Before training, no loss that
  reads one pair at a time can tell the squeezed head from the plain one.

## Statement 4: rotary positions give one squiggly line, in the gap (**proved**)

Rotary positions (**recalled**: Su and others, "RoFormer", 2021) do not add features. They turn
the query pair by the angle `ω p` and the key pair by `ω q`, and take the dot product. With the
query pair of length `query_size` at angle `a` and the key pair of length `key_size` at angle
`b`:

    rotary_score(p, q) = query_size × key_size × cos(ω (p − q) + a − b).

*Why.* Turning adds angles, and the dot product of two pairs is the product of their lengths
times the cosine of the angle between them. The angle between them is
`(a + ω p) − (b + ω q)`.

Two consequences.

**It is a sine of the gap.** A cosine is a sine a quarter turn on, so with `g = p − q`:

    rotary_score = amplitude × sin(ω g + phase),    phase = a − b + π/2.

This is the random-phase sine of chapter 6, in the one input `g`. So for rotary positions the
theorem that applies is the original squiggly line theorem, not the egg carton's: steeper,
closer and no better all hold, in the gap, with no condition about a dominant term for one
frequency pair.

**It is an egg carton with tied phases.** By the subtraction formula,

    cos(A − B) = sin(A + π/2) × sin(B + π/2) + sin(A) × sin(B),

with `A = ω p + a − b` and `B = ω q`. So one rotary frequency is **two** egg carton terms of the
same amplitude and the same frequencies, whose four phases are tied: `(a − b + π/2, π/2)` and
`(a − b, 0)`. One free angle sets all four. The egg carton draws four free angles; the rotary
score has one. That is the precise sense in which a rotary score is a part of an egg carton:
bumps and dips become ridges along the diagonal `p − q = constant`
(`rotary_score_depends_on_position_gap`).

## Statement 5: the rotary score reaches its band in half the distance (**proved**)

Distance in the plane of positions is the larger of the two moves. To change the gap by `d`,
move the query forward by `d/2` and the key back by `d/2`: the distance moved is `d/2`. A sine
reaches every value of its band within half a wave, `π/ω`, of the gap. So the rotary score
reaches every value of its band within **`π / (2ω)`** of any pair of positions, half the egg
carton term's `π/ω`.

*What it means.* Tying the phases costs nothing in reach; it buys a factor of two, because both
positions work on the same wave.

## The answer to "which parts survive tied phases"

The proposal named this as the first real question, and allowed the answer "none". The answer is
**all three**, but not through the egg carton theorem, whose hypothesis (independent phases)
fails. They survive because the rotary score is a function of the gap alone, and in the gap it
is the one-input model the book started with.

## What is not shown

- **A channel that reads many frequencies.** A real query coordinate is a weighted sum over all
  frequency pairs. The product of two such sums is still a sum of wave-times-wave terms, so the
  slope bound and the reach of a dominant term still hold (they hold for every choice of
  phases). But the terms then share phases, and the "no better" statement for the whole surface
  with shared phases is **open** here.
- **No dominant channel.** Position frequencies are usually spread evenly, with weights of the
  same size. That is the egg carton's open case (chapter 50): draws can cancel, and no band is
  guaranteed. The same question is open for the hyperdimensional egg carton.
- **The softmax.** All of this is about scores. The attention weights are the softmax of the
  scores along the key position. A softmax cannot make scores steeper by more than a fixed
  factor (**recalled**), but "closer" for scores does not give "closer" for weights without an
  argument, and none is given.
- **Whole-number positions.** The theorems treat positions as real numbers. Real positions are
  whole numbers, and on whole numbers a frequency `ω` is the same as `ω + 2π`. The notebook
  measured it (P6): on whole-number positions the nearest distance does not fall with the
  squeeze, and it moves up and down as the squeezed frequency wraps round. "Closer" does not
  carry over to whole-number positions.
- **Content.** The token's content is not read. A score that mixes content and position is not
  covered.
- **Training.** Nothing here says what gradient descent does to the weights. The one experiment
  (P7) went against the hopeful reading: see below.

## What was measured

[`egg_carton_transformer.ipynb`](../../../experiments/connections/egg_carton_transformer.ipynb),
with the predictions written before it existed
([`PREDICTIONS-egg-carton-transformer.md`](../../../experiments/connections/PREDICTIONS-egg-carton-transformer.md)).
All **measured**, 200 draws of the phases, squeezes 1, 2, 4, 8.

- **Steeper, closer, no better hold for the scores** (P1 to P3): no draw over the slope bound,
  no data point beyond the reach, the mean nearest distance times the squeeze constant to
  0.4%, and the same loss at the start at every squeeze (within 1.3 standard errors).

  ![Graph of measured numbers in three panels against the squeeze factor: the largest slope of the score surface with its bound, the mean nearest distance with the reach bound, and the loss at the start with error bars.](../../figures/egg-carton-transformer-three-parts.png)

- **Rotary reaches in a quarter wave; its untied twin does not always reach** (P4): every label
  was within the quarter wave for the rotary score, and for the egg carton with the same two
  terms and four free phases, 6.6% of the cases were not reached within half a wave.

  ![Graph of the measured nearest distances for the rotary score and for the egg carton with the same two terms and independent phases, with the quarter-wave and half-wave lines.](../../figures/egg-carton-transformer-rotary-and-twin.png)

- **With no dominant channel the reach still scales** (P5): the mean nearest distance times the
  squeeze was constant to 1.0%, with eight equal channels. This is now proved for any number
  of inputs ([`hyper-egg-carton-reach.md`](hyper-egg-carton-reach.md)).
- **Two predictions failed.** On whole-number positions the squeeze does not bring the surface
  closer (P6). And a trained head did **not** travel less from a more squeezed start (P7b): at
  squeeze 8 it did not learn "look 3 back" in 2000 steps on any of 5 seeds, and for squeezes
  1, 2 and 4 the travel was 6.3, 5.6 and 9.5. The loss at the start is also higher for a more
  squeezed head, 6.83 against 8.50 (P7a, as predicted): the softmax reads a whole row of
  scores, so "no better" does not apply to it.

  ![Graph of measured numbers for the trained attention head: the cross-entropy at the start against the squeeze, and the distance the weights travelled until accuracy 0.9 against the squeeze, for squeezes 1, 2 and 4; squeeze 8 never reached it and has no points.](../../figures/egg-carton-transformer-trained-head.png)

**The two score surfaces, drawn from the formulas:**

![Diagram, a schematic drawn from the formulas, not a measurement: two heatmaps over the query position and the key position. Left, a sinusoidal score with a few channels, bumps and dips like an egg carton. Right, a rotary score, ridges along the diagonal.](../../figures/egg-carton-transformer-diagram-score-surfaces.png)

So for attention the theorem's three parts are true of the **scores over real positions**, and
none of the three is shown to help a trained head. That is the same split the book has had
since chapter 5: nearness is real, and the loss does not see it.
