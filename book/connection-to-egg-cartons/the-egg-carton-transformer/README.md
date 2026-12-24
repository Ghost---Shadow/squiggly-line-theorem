# The egg carton transformer

**Proofs:** [`EggCartonTransformer.lean`](../the-egg-carton/EggCartonTransformer.lean), [`FrequencyDomainHead.lean`](FrequencyDomainHead.lean).
**Experiments:** [`egg_carton_transformer.ipynb`](../the-egg-carton/egg_carton_transformer.ipynb), diagrams in [`diagrams_egg_carton_transformer.ipynb`](diagrams_egg_carton_transformer.ipynb).
**In the repository:** what follows from it, [`thinned-keys.md`](../../connection-to-transformers/thinned-keys/README.md); the other model, [`position-score-transformer.md`](../../connection-to-transformers/position-score-transformer/README.md).

> **Why it matters.** The egg carton looks like a toy. It turns up inside attention, as the way a head
> can store where its tokens are.
>
> **Where it fits.** A tool that applies the egg carton to a model people use. It follows the surface
> pages, and [A continuous Q, K and V: thinning the
> keys](../../connection-to-transformers/thinned-keys/README.md) takes it further.

> The **egg carton transformer** stores the position part of a head as waves: for each
> channel a frequency, an amplitude and a phase for `Q` and for `K`. Its score `Q @ K.T`
> is then an egg carton over the position of the query and the position of the key, and
> the usual score table is that surface read at the whole numbers. The product with `V`
> can be done on the waves.

**How to read this page.** It is a short course in ten sections. Section 1 gives the
idea. Section 2 fixes the notation, with the standard names `Q`, `K` and `V`, and
Section 3 gives the score surface as PyTorch pseudocode. Section 4 is the egg carton
transformer itself and its difference from a normal transformer: `Q`, `K` and `V` stored
and multiplied as waves. Section 5 is an example you can do by hand. Sections 6 to 8 are
the theorems about the score, one at a time: the statement in plain words and in
Lean, the idea of the proof, and a picture. Section 9 is what was measured, and Section 10 what is not shown. Read a theorem's plain words first and its Lean statement only if you
want the exact hypotheses.

**Prerequisites.** **You need:** the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) (the sine),
[Attention](../../fundamentals-attention/attention/README.md) (the softmax), [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) and
[Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md) (rotary positions).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the file above.
**Measured**: a number from the notebook. **Recollected**: from memory or from the
literature, not checked here. **Open**: not known.

## 1. The idea

A transformer keeps, for each head, a table of **scores**: one number for each pair of
tokens, saying how much the query token looks at the key token. The table has
whole-number rows and columns, because tokens sit at positions 0, 1, 2 and so on.

With sinusoidal position features (**recollected**: Vaswani and others, 2017 [@vaswani2017attention]) that table is
not really a table. It is a smooth surface over two real numbers, and the table is the
surface read at the whole numbers.

This is the third step of a ladder. One input and a sum of waves is the squiggly line of
the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md). Two inputs and a sum of wave-times-wave is the egg carton of the chapter [The egg carton](../the-egg-carton/README.md). An
attention head is where a transformer multiplies two inputs, a query and a key, so that is
where the egg carton sits.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: three panels. A sum of two waves over one input; an egg carton surface over two inputs; and the score of an attention head over the position of the query and the position of the key, with a dot at every pair of whole-number positions where tokens sit.](ch60-diagram-ladder.png)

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
  the chapter [The egg carton](../the-egg-carton/README.md), and `.eval phases` gives it its phases.

## 3. The score surface, as PyTorch pseudocode

A sketch, not run. It shows the score as a surface that can be read at any positions. The
egg carton transformer's own head, which stores the waves and multiplies on them, is
`EggCartonHead` in Section 4.

```python
def features(positions, frequencies):
    # positions may be any real numbers, not only 0, 1, 2, ...
    angles = positions[:, None] * frequencies[None, :]
    return torch.cat([angles.sin(), angles.cos()], dim=-1)

class SinusoidalHead(nn.Module):               # the score as a surface, positions only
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

## 4. Stored as waves: Q, K and V in the frequency domain

This is the main difference from a normal transformer, and it is the author's reading
(8 Dec 2026). The squiggly line of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) is not stored as points. It is stored as a
list of **frequency, amplitude, phase**, and a point is worked out when it is asked for.
The egg carton of the chapter [The egg carton](../the-egg-carton/README.md) is stored the same way. So is the head of this chapter.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: one channel of Q for a context of 32 positions. Left, the 32 stored numbers of a table. Middle, the same channel stored as two waves, six numbers: frequency, amplitude and phase of each. Right, the curve the two waves draw, with the 32 points on it, running on past position 31.](ch60-diagram-table-vs-spectrum.png)

**What is stored.** For each channel: a frequency, a size and an angle on the query side,
and the same three on the key side. These are exactly the arguments of
`GET_SINUSOIDAL_SCORE` in the Lean file. Nothing is stored for any position. Going from
the waves to the points is sampling; going from points to waves is the Fourier transform
(**recollected**).

| context length | numbers in a learned position table (width 64) | numbers in the waves (16 channels) | scores `n × n` | products on the waves |
|---|---|---|---|---|
| 64 | 4096 | 96 | 4096 | 1024 |
| 256 | 16384 | 96 | 65536 | 4096 |
| 1024 | 65536 | 96 | 1048576 | 16384 |
| 4096 | 262144 | 96 | 16777216 | 65536 |

(Counted in the notebook `frequency_domain_head.ipynb`, not timed.)

![Diagram, a schematic drawn by a notebook, not a measurement: two flow charts. Left, a normal transformer: a token table, a position table with one row per position and three matrices are stored; Q, K and V are tables of n rows, the scores are a table of n by n numbers, and the output is n rows. Right, the egg carton transformer: for each channel a frequency, an amplitude and a phase are stored for Q and for K; V is turned into waves by a Fourier transform over the position; each channel hears V at its key frequency and answers at its query frequency, and the output is sampled at the positions only at the end. Notes say that with the softmax this is exact when the score reads the gap, with a context with ends put on a padded circle; that a score reading the content of the tokens still needs n by n; and the counted costs, n squared for the normal transformer against about n and n log n for the position part of the egg carton transformer.](ch60-diagram-normal-vs-egg-carton.png)

**What `V` is.** `Q` and `K` here are weights. `V` is different: it is the values of the
tokens that are in the context, so it is data. Writing `V` as waves over the position `j`
is the Fourier transform of the context, worked out once for each context.

**A context and its grid.** A context has `n` positions `0, 1, ..., n - 1`. A **grid
wave** fits the context a whole number of times: its frequency is `2π × waves / n`.

### Theorem 7 (the product `Q K V` on the waves, without the softmax)

> One channel, and one wave of `V`. If the wave of `V` has the channel's key frequency,
> the output is one wave at the channel's **query** frequency, with amplitude
> `amplitude_Q × amplitude_K × amplitude_V × n / 2 × cos(phase_K - phase_V)`. If it has
> any other grid frequency, the output is zero (**proved**, for grid waves that are not
> constant and are below half of `n` waves).

**Idea of the proof.** Two different grid waves, multiplied position by position and added
over the context, give zero
(`different_grid_waves_multiply_and_add_to_zero`). The same wave twice gives `n / 2` times
the cosine of the phase difference
(`same_grid_waves_multiply_and_add_to_half_the_length`). This is the orthogonality of
sines (**recollected** as a fact; proved here in Lean from the sum of a full turn of the
circle, `grid_wave_adds_to_zero_over_the_context`). The sum over the keys in
`(Q @ K.T) @ V` is such a sum.

```lean
theorem channel_that_hears_its_frequency_answers_at_its_query_frequency
    {length waves : ℕ} (waves_pos : 0 < waves) (wave_fits : 2 * waves < length)
    (query_amplitude key_amplitude value_amplitude : ℝ)
    (query_frequency query_phase key_phase value_phase query_position : ℝ) :
    let Q := query_amplitude * sin (query_frequency * query_position + query_phase)
    let K := fun key_position : ℕ =>
      key_amplitude * sin (2 * π * waves / length * key_position + key_phase)
    let V := fun key_position : ℕ =>
      value_amplitude * sin (2 * π * waves / length * key_position + value_phase)
    let answer_amplitude :=
      query_amplitude * key_amplitude * value_amplitude
        * (length / 2 * cos (key_phase - value_phase))
    ∑ key_position ∈ range length, Q * K key_position * V key_position
      = answer_amplitude * sin (query_frequency * query_position + query_phase) := by
```

*In words:* `waves` is the number of times the key wave fits the context. The left side
is `(Q @ K.T) @ V` at one query position, for one channel and one wave of `V`. The other
case is `channel_that_hears_another_frequency_answers_nothing`.

A head and a `V` with many waves are sums of such pairs, so: **each channel hears `V` at
its key frequency and answers at its query frequency.** No table of scores is made.

![Diagram, a schematic drawn by a notebook from the formula, not a measurement: four panels of amplitude against frequency for a context of 32 positions. The frequencies the four channels read on the query side; the frequencies they read on the key side; the three waves in V, two of which match a key frequency; and the output, two waves at the query frequencies of the two matched channels with heights 14.4 and 6.72.](ch60-diagram-product-in-frequency.png)

**By hand.** `n = 4`, one channel: `Q(i) = 2 × sin(π i / 2)` and
`K(j) = sin(π j / 2 + π/2)`, which is 1, 0, -1, 0. Take `V = (3, 0, -3, 0)`, the wave
`3 × sin(π j / 2 + π/2)`. The long way: `K @ V = 3 + 3 = 6`, so the output is
`6 × Q(i)`: 0, 12, 0, -12. On the waves: `2 × 1 × 3 × 4/2 × cos(0) = 12`, a wave of
amplitude 12 at the query frequency. The same. With `V = (0, 3, 0, -3)` the phases differ
by a quarter turn, `cos` is 0, and the output is zero both ways.

**In code.** This one was run: it agrees with `(Q @ K.T) @ V` to `3e-14`.

```python
class EggCartonHead(nn.Module):
    """Q and K stored as waves. The product with V is done on the waves (no softmax)."""
    def __init__(self, waves_Q, waves_K, n):          # whole numbers: waves per context
        super().__init__()
        self.waves_Q, self.waves_K, self.n = waves_Q, waves_K, n
        channels = len(waves_Q)
        self.amplitude_Q = nn.Parameter(torch.randn(channels))
        self.amplitude_K = nn.Parameter(torch.randn(channels))
        self.phase_Q = nn.Parameter(torch.rand(channels) * 2 * torch.pi)
        self.phase_K = nn.Parameter(torch.rand(channels) * 2 * torch.pi)

    def forward(self, V):                             # V: (n, width), the values in the context
        n = self.n
        V_waves = torch.fft.rfft(V, dim=0)            # V in the frequency domain
        # each channel hears V at its key frequency: one number per column of V
        turn_K = torch.exp(1j * self.phase_K)[:, None]
        heard = self.amplitude_K[:, None] * (turn_K * V_waves[self.waves_K].conj()).imag
        # and answers with a wave at its query frequency
        answer = -1j * (n / 2) * self.amplitude_Q * torch.exp(1j * self.phase_Q)
        output_waves = torch.zeros_like(V_waves)
        output_waves.index_add_(0, self.waves_Q, answer[:, None] * heard.to(V_waves.dtype))
        return torch.fft.irfft(output_waves, n=n, dim=0)   # back to positions, only at the end
```

> **Key takeaway.** Without the softmax, `Q K V` never has to leave the frequency domain: a channel is a rule "hear this frequency, answer at that one".

### Theorem 8 (with the softmax: a head that reads the gap keeps each wave)

> Put the positions round a circle of `n` places. If the weights of a head depend only on
> the gap `i - j`, as with rotary positions, softmax included, then a wave in `V` comes
> out as the same wave, multiplied by one number, the **gain** (**proved**).

**Idea of the proof.** Sum over the gap in place of the key. The wave at `i - gap` is the
wave at `i` times the wave at `-gap`, and the first factor comes out of the sum. This is
the convolution theorem (**recollected**).

```lean
theorem head_that_reads_the_gap_keeps_each_wave
    {length : ℕ} [NeZero length]
    (weight_of_gap : ZMod length → ℂ)
    (wave : ZMod length → ℂ)
    (wave_turns_sums_into_products : ∀ first second,
      wave (first + second) = wave first * wave second)
    (query_position : ZMod length) :
    let gain := ∑ gap, weight_of_gap gap * wave (-gap)
    ∑ key_position, weight_of_gap (query_position - key_position)
        * wave key_position
      = gain * wave query_position := by
```

*In words:* `wave` is a wave on the circle, written by the one property the proof uses.
`weight_of_gap` is the softmax weight as a function of the gap. So such a head is a
filter: it has one gain for each frequency, and the whole head is
`irfft(rfft(weights) × rfft(V))`, `n log n` operations in place of `n × n`
(**measured**: it agrees with `softmax(scores) @ V` to `3e-16`).

**What the softmax does to the waves.** The weights are `exp(score)`, and `exp` is not
linear. A score that is one wave of the gap becomes weights with waves at every multiple
of its frequency, with the sizes of the modified Bessel functions (**recollected**: the
Jacobi-Anger expansion; **measured**: within `1e-8`). So the softmax turns one stored
frequency into a comb of them.

![Graph of measured numbers: the Fourier coefficients of exp of a one-wave score, as stems against the frequency, with the values of the modified Bessel function as crosses at the multiples of the score's frequency.](frequency-domain-head-bessel.png)

### What the frequency domain gives, and what it does not

- **The alias is now proved.** On whole-number positions a frequency and that frequency
  plus `2π` give the same numbers (`frequency_and_its_alias_agree_on_whole_numbers`).
  Section 9 measured the failure this causes.
- **Thinning the keys is exact for slow waves, without the softmax.** Keep every `m`-th
  key. The kept keys are a context of `n / m` positions, and a wave with fewer than
  `n / (2m)` waves still fits it. So Theorem 7 holds on the kept keys with `n / m` in
  place of `n`: the output is the same wave, divided by `m`. (An instance of the same
  Lean theorem, not a separate statement; the sampling theorem, **recollected**.) Compare
  the note [`thinned-keys.md`](../../connection-to-transformers/thinned-keys/README.md), which has only a bound
  with the softmax.
- **Off the grid it is not exact.** A frequency that does not fit the context a whole
  number of times leaks into every other one: with the key frequency half a step off,
  the formula was wrong by more than the size of the output (**measured**: median
  relative difference 1.35).
- **The softmax with a score that does not read the gap** has no one-gain formula: the
  output of one input wave is spread over other frequencies (**measured**). One wider class
  still needs no table, a gap part plus a number for the key and a number for the query
  ([below](#a-score-that-is-more-than-the-gap), **proved**). For a score in which the query
  and the key interact in any other way, the question is **open**.
- **The ends of a context** are handled by padding (below), at the price that one wave
  in is no longer one wave out.
- **Content.** The token matrices act on the content of a token, which has no position
  to take frequencies along. What is stored as waves here is the position part.
- **Training.** One small head was trained on the waves ([below](#a-head-trained-on-the-waves)); no whole transformer was.

### A score that is more than the gap

> Let the score be a part that reads the gap, plus a number that depends on the key only, plus
> a number that depends on the query only. The softmax average is still one sum round the
> padded circle divided by another, so no `n × n` table is needed (**proved**).

```lean
theorem a_score_with_a_query_term_and_a_key_term_is_still_two_sums_round_the_circle_divided
    {circle : ℕ} [NeZero circle]
    (tokens : Finset (ZMod circle))
    (gap_score key_score V : ZMod circle → ℝ)
    (query_score : ℝ)
    (query_position : ZMod circle) :
    let score := fun key_position : ZMod circle =>
      query_score + key_score key_position + gap_score (query_position - key_position)
    let weight := fun key_position : ZMod circle =>
      exp (score key_position) / ∑ other_key ∈ tokens, exp (score other_key)
    let key_mask := fun place : ZMod circle =>
      if place ∈ tokens then exp (key_score place) else 0
    ∑ key_position ∈ tokens, weight key_position * V key_position
      = (∑ place, exp (gap_score (query_position - place)) * (key_mask place * V place))
          / (∑ place, exp (gap_score (query_position - place)) * key_mask place) := by
```

**Why it is true.** The number for the query is in every term of the row, above and below the
line of the softmax, so it cancels. The number for the key belongs to one key, so `exp` of it
can be multiplied into that key's value and into its place in the mask before the sum is taken.
The blanks of the padded circle get 0 in the mask, and a causal mask is a kernel that is 0 for
negative gaps.

**An example by hand.** Two keys with gap scores 0 and 0, key scores 0 and `ln 3`, query score
7, values 4 and 8. The softmax weights are `1/4` and `3/4`, whatever the 7 is, and the average
is 7. The two sums give `(4 + 3 × 8) / (1 + 3) = 7`.

> **Key takeaway.** A preference for some keys over others costs nothing extra. What has no
> such route here is a score in which what the query wants depends on what the key holds.

### A head trained on the waves

The identity can be used to train. One causal head for the task "look back 5" (16 kinds of
token, 48 positions) stored its score as 16 waves of the gap, and both the training and the
test ran on the padded circle of 128 places, with no `48 × 48` table.

**Measured** ([`trained_waves_head.ipynb`](trained_waves_head.ipynb),
[predictions](PREDICTIONS-trained-waves-head.md) written first, all three hold, one seed, on the
processor): held-out accuracy 1.000 after 1500 steps; on the trained weights the route on the
waves and the ordinary table route differ by at most `2.8e-14`; the largest weight is at gap 5,
where a full row puts 0.83 of its weight.

![Graph of measured numbers in two panels: held-out accuracy against the training step, higher is better, reaching 1 by step 50; and the learned weight of a key against its gap to the query, with one tall stem at gap 5 and small ones at gaps 4 and 6.](trained-waves-head.png)

The task is easy and the head is one layer. This shows that the stored form can be trained,
not that it trains as well as a table.

### Does this remove the quadratic cost of attention?

For the position part, yes, in two cases. For a whole transformer, no.

A normal head makes a table of `n × n` scores, so its memory and its time grow with the
square of the context length. The curves below are **counted from the formulas, not
timed**, for one head of width 64 with 16 channels.

| | memory (numbers held at once) | time (multiply-adds) | exact? |
|---|---|---|---|
| normal attention | `n² + 3nd` | `2n²d` | – |
| position-score transformer | `n² + 3nd + 6C` | `2n²d + n²C` | – |
| egg carton head, no softmax (Theorem 7) | about `2nd` | `2dn log n` | yes, for grid waves |
| egg carton head, softmax, score reads the gap (Theorem 8) | about `4nd` | `(2d+3) × 2n log 2n` | yes, on a padded circle |

![Graph of numbers counted from the formulas, not timed, on logarithmic axes against the context length: left, the numbers held at once for normal attention, the position-score transformer and the two egg carton cases; right, how many times less memory each uses than normal attention, 33.5 and 16.4 times at 4096 tokens and 8193 and 4003 times at about a million.](frequency-domain-head-memory.png)

![Graph of numbers counted from the formulas, not timed, on logarithmic axes against the context length: left, the multiply-adds for normal attention, the position-score transformer and the two egg carton cases; right, how many times fewer each uses than normal attention, 341 and 154 times at 4096 tokens and 52429 and 24394 times at about a million.](frequency-domain-head-time.png)

**Why it is not the whole answer.** The saving comes from the score having a pattern in
the positions: it reads only the gap, or there is no softmax. A score that reads the
**content** of the tokens has no such pattern. Whether token 7 should look at token 3000
depends on what the two tokens are, and that still takes one number for each pair. So a
transformer whose heads read content keeps its `n²` for the content part. What this
chapter gives is the position part at `n log n`. Joining it to an approximate
`n`-cost method for the content part is what Luo and others do [@luo2021stable]
(**recollected**); nothing of that kind is built here.

**Why not keep only the low frequencies of everything?** The author's question (8 Dec
2026): take the Fourier form of two `N × N` matrices, keep a fixed `k × k` block of the
lowest frequencies of each, and multiply the blocks. The multiply is then `k³`, whatever
`N` is. That part is right, and for smooth matrices it is exact. All **measured**
([`truncated_product.ipynb`](truncated_product.ipynb),
`N = 256`, `k = 16`):

| the two matrices | relative error of the truncated product |
|---|---|
| two smooth egg cartons (1 to 5 waves) | `1.5e-15` (median) |
| "look at the token 5 back", twice | 0.967 |
| random, twice | 1.000 |

![Diagram, a schematic drawn by the notebook at 64 places: a smooth matrix and the look-back matrix as heatmaps, and under each the sizes of its frequency form with the kept 16 by 16 block outlined. The smooth matrix has all its frequency form inside the block; the look-back matrix is a full diagonal, most of it outside.](truncated-product-diagram-smooth-and-sharp.png)

Three things stop this from making a whole transformer flat in `N`:

- **A sharp pattern has every frequency.** "Look back 5" is one line in the matrix, and in
  the frequency form it is a full diagonal of equal sizes. Keeping `k` of `N` frequencies
  loses `sqrt(1 - k / N)` of the product (predicted before the run, and measured within
  0.002): 0.71 even with half of them kept. Attention to content is mostly sharp.
- **The tables have to be turned into waves first,** which costs more than `N²`, unless
  they are stored as waves from the start, as `Q` and `K` are here.
- **The context has to be read.** `V` is data. Reading `N` tokens into `k` frequencies
  costs `N × k`: the multiply is flat, the reading is linear.

![Graph of measured numbers on a logarithmic axis, lower is better: the relative error of the truncated product against the number of kept frequencies, for smooth times smooth, look back 5 twice, and random twice, with the line sqrt(1 - k/N).](truncated-product-error-against-kept.png)

Two of the five predictions failed. One was a badly set threshold (a relative error where
the exact product is zero). The other was wrong and is worth knowing: the high frequencies
the softmax makes do **not** hurt when the other factor is smooth (error `1.6e-15`), because
a gap-reading head is a diagonal in the frequency form. They hurt when two such heads are
chained: 0.0004, 0.010, 0.082 and 0.253 for scores of size 1, 2, 4 and 8. Keeping a fixed
number of components of the attention matrix is an established family of methods
(**recollected**, not checked: low-rank attention, for example Linformer).

**A context with ends.** Theorem 8 is for a circle; a real context has a first and a last
token. Put the `n` tokens on a circle of at least `2n` places and fill the rest with
blanks: then the gap the short way round is the gap on the line
(`gap_round_a_padded_circle_is_the_gap_on_the_line`, **proved**). The blanks must get no
weight, so compute two sums round the circle and divide: the weighted sum of `V`, and the
weighted count of real tokens
(`head_on_a_line_is_two_sums_round_the_circle_divided`, **proved**). A causal mask is the
same with the weights set to zero for keys after the query. This is zero padding and
normalized convolution, both established (**recollected**).

![Diagram, a schematic drawn by a notebook, not a measurement: a line of 12 tokens with one query and its gaps to two keys, and the same line bent onto a circle of 32 places whose other places are blanks; a gap that would wrap round lands on a blank.](padded-circle-head-diagram-line-on-circle.png)

**Measured** ([`padded_circle_head.ipynb`](padded_circle_head.ipynb),
predictions written first, all four hold): for 48 tokens on a circle of 128, the padded
route agreed with the ordinary `softmax(scores) @ V` to `4e-16`, and to `2e-13` with a
causal mask. Without the blanks it was wrong by 67% in the median. The price is that the
head is no longer a plain filter: for one wave in `V`, 87% of the output's energy (median)
was at other frequencies, against none on a true circle.

### What is already known

The parts of `EggCartonHead` are existing research. For each paper below the title, the
authors and the abstract were checked on 8 Dec 2026; the papers were not read in full, so
what they contain beyond the abstract is **recollected**.

- **Storing a position-dependent vector as frequency, amplitude and phase.** Wang and
  others make each coordinate of a word's embedding a wave over the position, with an
  amplitude, a frequency and a starting phase, and note that the sinusoidal positions of
  the original transformer are a special case [@wang2020encoding].
- **A score that reads the gap is a Toeplitz matrix, and the Fourier transform multiplies
  by it in `n log n`.** Luo and others use exactly this for attention with relative
  positions [@luo2021stable]; Qin and others build a sequence model on it and report that
  it carries over to much longer sequences [@qin2023toeplitz]. Theorem 8 is the circle
  case of the fact these papers use.
- **Mixing tokens with a Fourier transform in place of attention.** [@leethorp2021fnet].
- **The mathematics** is the orthogonality of sines and the convolution theorem, both
  textbook facts.

What we did not find is a paper that does the three things together as in Theorem 7: `Q`
and `K` stored as one wave for each channel, `V` transformed over the position, and the
product done on the waves as "hear at one frequency, answer at another". Not finding one
in a short search is not evidence that there is none.

The six checks and their predictions, written first, are in
[`PREDICTIONS-frequency-domain-head.md`](PREDICTIONS-frequency-domain-head.md)
and [`frequency_domain_head.ipynb`](frequency_domain_head.ipynb).
Five hold; one threshold failed (a coefficient predicted to be zero was `1.5e-8`, the
eleventh Bessel term wrapped round the circle).

**A second model, on its own page.** A transformer can also keep the usual tables and add
an egg carton to the score as a separate term for the position. That model stores nothing
as waves for the content and still makes the `n × n` table. It is the one the trained
comparison uses. Since 8 Dec 2026 it has its own name, the **position-score
transformer**, and its own page:
[`position-score-transformer.md`](../../connection-to-transformers/position-score-transformer/README.md).

## 5. An example you can do by hand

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

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: on the left the score surface as a heatmap with a dot and its value at each of the sixteen whole-number pairs and one marked point in between at 1.41; on the right the same sixteen numbers as the usual four by four score table.](ch60-diagram-table-is-samples.png)

**What the head does with a row.** It takes the scores of one query, turns them into
weights with the softmax (the chapter [Attention](../../fundamentals-attention/attention/README.md)), and averages `V` with those weights. For `i = 1`
the scores are 2, 0, -2, 0 and the weights are 0.776, 0.105, 0.014, 0.105. Move the query
half a step, to `i = 1.5`: the scores are 1.41, 0, -1.41, 0 and the weights 0.647, 0.157,
0.038, 0.157.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: on the left the score along the position of the key for the queries at 1 and 1.5, as two curves with dots at the four keys; on the right the softmax weights at the four keys for the two queries, as bars.](ch60-diagram-softmax-row.png)

**A common misunderstanding.** "So the attention matrix is continuous." Only half of it.
The **scores** are a continuous surface in `i` and `j`. The **weights** change smoothly
with `i`, as the bars show, but they exist only at the keys: the softmax divides by a sum
over the tokens that are there. A fully continuous attention would replace that sum by an
integral over `j`. Nothing in this chapter does that.

> **Key takeaway.** `Q @ K.T` is a surface sampled at the tokens. The softmax weights are not a surface: they belong to the keys that are present.

## 6. The score is an egg carton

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
is the egg carton of the chapter [The egg carton](../the-egg-carton/README.md) with the head's numbers put in.

> **Key takeaway.** Every theorem about the egg carton is a theorem about `Q @ K.T`.

## 7. Rotary positions: one wave in the gap

### Theorem 3 (the rotary score is a cosine of the gap)

> With rotary positions (the chapter [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md); [@su2021roformer]) the score depends on `i` and `j`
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

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: two heatmaps over the position of the query and the position of the key. Left, a sinusoidal score with a few channels, bumps and dips like an egg carton. Right, a rotary score, ridges along the diagonal.](../the-egg-carton/egg-carton-transformer-diagram-score-surfaces.png)

> **Key takeaway.** A rotary head is the one-input squiggly line of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), with the gap as its input.

## 8. What the egg carton theorems then say about a head

**Where the random phases come from.** The egg carton theorem assumes phases drawn
uniformly. A pair of weights drawn from a bell curve, as at the usual start of training,
has an angle that is uniform on the circle (**recollected**; not in the Lean file). So an
untrained head is a random egg carton.

**Proposition 4 (steeper; proved, `sinusoidal_score_has_bounded_slope`).** The slope of
the score is at most the sum over the channels of `amplitude × (query frequency + key
frequency)`. Multiply every frequency by a squeeze `s` and the bound is `s` times larger.

**Proposition 5 (closer; proved,
`squeezed_sinusoidal_score_with_a_dominant_channel_covers_its_band`).** If one channel is
larger than the rest together, every score in its band is reached within `1/s` of the
distance.

**No better (the chapter [The egg carton](../the-egg-carton/README.md)).** Before training, a loss that reads one pair `(i, j)` at a
time cannot tell the squeezed head from the plain one.

**Proposition 6 (rotary; proved, `rotary_score_covers_its_band_within_a_quarter_wave`).**
The rotary score is a random-phase sine of the gap, so all three parts hold through
the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), with no condition on a dominant channel. It reaches every value of its band
within a quarter of a wave, half the distance an egg carton term needs, because moving
the query forward and the key back changes the gap twice as fast.

In Lean, the rotary score is the function `amplitude × cos(frequency × (i - j) + phase)`:

```lean
theorem rotary_score_covers_its_band_within_a_quarter_wave
    (amplitude phase : ℝ)
    {frequency : ℝ}
    (frequency_pos : 0 < frequency) :
    let rotary_score : Model SurfaceInput := fun positions =>
      amplitude * cos (frequency * (positions.1 - positions.2) + phase)
    let quarter_wave := π / (2 * frequency)
    COVERS_WITHIN rotary_score quarter_wave (GET_SINE_BAND amplitude) := by
```

*In words:* the rotary score takes every value of its band within a quarter wave of any pair of
positions. A sine needs half a wave of the gap, and the query and the key each walk half of it.

### How this meets the squiggly line

Slope and nearness (the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md) and [Nearness](../../the-squiggly-line-theorem/nearness/README.md)), for a surface (the chapter [The egg carton](../the-egg-carton/README.md)). The head is the egg
carton with its two inputs named: the position of the query and the position of the key.
With a dominant channel the random score meets the three conditions of the chapter
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
(`the_sinusoidal_score_meets_the_conditions_of_the_theorem`), so the four claims hold for it at positions that are
real numbers. Section 9 shows what changes on whole-number positions.

### Which parts survive tied phases

The question was which parts of the egg carton theorem survive when the phases of the query and the key
are tied, as they are with rotary positions. The answer is **all three**, but not through the egg carton
theorem, whose hypothesis (independent phases) fails. They survive because the rotary score is a
function of the gap alone, and in the gap it is the one-input model the book started with.

## 9. What was measured

### Run it yourself

`python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-egg-cartons/the-egg-carton/egg_carton_transformer.ipynb`

The predictions were written before the notebook existed
([`PREDICTIONS-egg-carton-transformer.md`](../the-egg-carton/PREDICTIONS-egg-carton-transformer.md)).
200 draws of the phases, squeezes 1, 2, 4, 8, positions as real numbers. All
**measured**. No draw was over the slope bound, no data point was beyond the reach, and
the loss at the start was the same at every squeeze (within 1.3 standard errors).

![Graph of measured numbers in three panels against the squeeze factor: the largest slope of the score surface with its bound, the mean nearest distance with the reach bound, and the loss at the start with error bars.](../the-egg-carton/egg-carton-transformer-three-parts.png)

With eight equal channels and no dominant one, the mean nearest distance times the squeeze was still
constant, to 1.0% (**measured**), as the statement about the share of the draws says
([closer, in distribution](../hyper-egg-carton-reach/README.md)).

**Two predictions failed.** On whole-number positions the nearest distance did not fall
with the squeeze: 2.44, 2.52, 4.21, 6.54, 6.39, 3.49 at squeezes 1 to 32. And one trained
head did not travel less from a more squeezed start: the travel was 6.3, 5.6 and 9.5 at
squeezes 1, 2 and 4, and at squeeze 8 it did not learn the task in 2000 steps on any of 5
seeds.

![Graph of measured numbers for the trained attention head: the cross-entropy at the start against the squeeze, and the distance the weights travelled until accuracy 0.9 against the squeeze, for squeezes 1, 2 and 4; squeeze 8 never reached it and has no points.](../the-egg-carton/egg-carton-transformer-trained-head.png)

The first failure has a simple cause. On whole numbers, a frequency and that frequency
plus `2π` give the same numbers (**proved**,
`frequency_and_its_alias_agree_on_whole_numbers`), so squeezing past `π` wraps round to a
slow wave again.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: a slow wave and a wave whose frequency is larger by two pi, drawn finely, with dots at the whole-number positions where the two agree.](ch60-diagram-whole-number-alias.png)

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model, or is asked of its trained form in another row.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | Propositions 5 and 6: with a dominant channel, or with rotary positions, the score covers its band within a shorter reach, and the slope tax is the egg carton's. |
| Vanishes | ✅ proved, 🟥 refuted | **proved** for positions that are real numbers and a dominant channel: the random score then meets the conditions of [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) (`the_sinusoidal_score_meets_the_conditions_of_the_theorem`). **Refuted** on whole-number positions, which is what a real model has: the prediction that the nearest distance falls with the squeeze failed, at 2.44, 2.52, 4.21, 6.54, 6.39 and 3.49 for squeezes 1 to 32. The cause is proved: on whole numbers a frequency and that frequency plus `2π` give the same numbers (`frequency_and_its_alias_agree_on_whole_numbers`). |
| Flat | proved | for the score at one pair of positions before training, by the egg carton theorem; the softmax reads a whole row, so the loss of a head at the start is higher when squeezed (8.50 against 6.83, predicted). |
| Warp | proved | for positions that are real numbers and a dominant channel only, by the same theorem: a warp of at most `reach / squeeze` fits any target in the band. On whole-number positions a position cannot be moved by less than one, so the warp is not there to use. |
| Learns faster | refuted | one attention head with the sinusoidal score (16 channels, 32 whole-number positions) was trained to look three positions back, and the prediction that a more squeezed start travels less failed: the travel was 6.3, 5.6 and 9.5 at squeezes 1, 2 and 4 (means of 5 seeds), and at squeeze 8 no seed reached accuracy 0.9 in 2000 steps. A whole transformer with this score was also slower than a regular one, 7 and 16 times on its two tasks ([the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md), three seeds). |
| Double descent | open | not studied for a head. |
| Robustness | argued | the slope tax: a squeezed model is nearer to a label only by being steeper, so a small change of the input can move its output by the slope limit times the change. Read this way the sandwich is the robustness cost of squeezing; [the dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) proves it for its own model. |
| Spectral bias | open | not studied on this page: whether the model learns its low frequencies before its high ones ([spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) does it for a fixed kernel). |
| Benign overfitting | open | Not measured on this page. The score of a head is a product of a query and a key under a softmax, so the head is not linear in its weights, and the theorems for a fixed kernel do not cover it. The page of the habit is [fitting the noise without paying](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md). |
| Depth separation | n/a | One head is one layer, so there is no depth to compare with width. The question is asked of [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page), which is a trained stack of layers; the cell is open there. |
| Skip and norm | n/a | One head has no stack of layers to skip or to normalise. Skips around a stack of heads are on the page [attention](../../fundamentals-attention/attention/README.md). The question is asked of [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page), which is a trained stack of layers; the cell is open there. |
| Weight decay | open | Not measured on this page. The score of a head is a product of a query and a key under a softmax, so the head is not linear in its weights, and the theorems for a fixed kernel do not cover it. The page of the habit is [weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md). |
| Flat minima | open | Not measured on this page. The score of a head is a product of a query and a key under a softmax, so the head is not linear in its weights, and the theorems for a fixed kernel do not cover it. The page of the habit is [flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md). |
| Pruning | open | Not measured on this page. The score of a head is a product of a query and a key under a softmax, so the head is not linear in its weights, and the theorems for a fixed kernel do not cover it. The page of the habit is [lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md). |
| Forgetting | open | Not measured on this page. The score of a head is a product of a query and a key under a softmax, so the head is not linear in its weights, and the theorems for a fixed kernel do not cover it. The page of the habit is [pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md). |
| Edge of stability | open | Not measured on this page. The score of a head is a product of a query and a key under a softmax, so the head is not linear in its weights, and the theorems for a fixed kernel do not cover it. The page of the habit is [the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md). |
| Same kernel | open | Not measured on this page. The score of a head is a product of a query and a key under a softmax, so the head is not linear in its weights, and the theorems for a fixed kernel do not cover it. The page of the habit is [same kernel](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md). |

## 10. What to do with it, and what is not shown

**Sampling the keys less densely.** Because `Q(i)` and `K(j)` are defined at every
position, the keys need not sit at every whole number. The note
[`thinned-keys.md`](../../connection-to-transformers/thinned-keys/README.md) proves what it costs to move the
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
- **No dominant channel.** Then no band is guaranteed (the chapter [The egg carton](../the-egg-carton/README.md)).
- **A fully continuous attention,** with an integral over `j` in place of the sum.
- **Training.** No whole egg carton transformer, stored and multiplied as waves, has been
  trained: only [one head](#a-head-trained-on-the-waves) on an easy task. The trained
  comparison is of the position-score transformer, on its page.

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

**The big picture.** The head is stored as waves (frequency, amplitude, phase), not as
points. With sinusoidal positions `Q` and `K` are continuous functions of the
position, and `Q @ K.T` is an egg carton sampled at the tokens. The softmax weights are
smooth in the query's position but exist only at the keys.

**One line per result.**

- **Lemma 1.** Two weights on a sine and a cosine are an amplitude and a phase.
- **Theorem 2.** The sinusoidal score is an egg carton over `(i, j)`.
- **Theorem 3.** The rotary score is one wave in the gap `i - j`.
- **Theorem 7.** Without the softmax, `Q K V` is done on the waves: hear at the key frequency, answer at the query frequency.
- **Theorem 8.** A head that reads the gap, softmax included, keeps each wave and only scales it.
- **A wider class.** A score that adds a key number and a query number to the gap part is still two sums round the padded circle.
- **Propositions 4 to 6.** Squeezed, the score is steeper and (with a dominant channel, or rotary) closer, and at the start no better.

## Our contributions

Two failed predictions on this page are original; the theorems and the parts of the head are known.

- **Negative result.** The prediction that the nearest distance falls with the squeeze failed on whole-number positions: 2.44, 2.52, 4.21, 6.54, 6.39 and 3.49 at squeezes 1 to 32. **failed**.
- **Negative result.** The prediction that a trained head travels less from a more squeezed start failed: the travel was 6.3, 5.6 and 9.5 at squeezes 1, 2 and 4 (means of 5 seeds), and at squeeze 8 no seed learned the task in 2000 steps. **failed**.
- **New measurement.** Keeping a 16 by 16 block of the lowest frequencies of two 256 by 256 matrices gives a relative product error of 1.5e-15 (median) for smooth pairs, 0.967 for two look-back matrices and 1.000 for two random ones. **measured**.
- **New proof in Lean.** Orthogonality of sines and the convolution theorem, applied to an attention head; the proofs checked by Lean (`sinusoidal_score_is_an_egg_carton`, `head_that_reads_the_gap_keeps_each_wave`) were written for this book. **proved**.
- **New measurement.** One causal head whose score is stored as 16 waves was trained on the waves to look 5 tokens back: held-out accuracy 1.000, and at most `2.8e-14` from the table route on the trained weights (one seed). **measured**.
- **Known.** Position features stored as a frequency, an amplitude and a phase (Wang and others, [@wang2020encoding]), sinusoidal positions [@vaswani2017attention] and rotary positions [@su2021roformer].
- **Known.** A score that reads only the gap is a Toeplitz matrix and can be multiplied with the fast Fourier transform (Luo and others [@luo2021stable], Qin and others [@qin2023toeplitz]). The page reports that a short search found no paper doing all three parts of its product on the waves together; this is not claimed as new here.

## Bibliography

- [@vaswani2017attention]
- [@luo2021stable]
- [@wang2020encoding]
- [@qin2023toeplitz]
- [@leethorp2021fnet]
- [@su2021roformer]

Previous: [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) · Next: [Folds](../../connection-to-the-wind-tunnel/folds/README.md)
