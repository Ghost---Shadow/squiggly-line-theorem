# 60. The egg carton transformer

**Proofs:** [`EggCartonTransformer.lean`](../lean/SquigglyLine/Networks/EggCartonTransformer.lean), [`FrequencyDomainHead.lean`](../lean/SquigglyLine/Networks/FrequencyDomainHead.lean).
**Experiments:** [`egg_carton_transformer.ipynb`](../experiments/connections/egg_carton_transformer.ipynb), diagrams in [`diagrams_ch60_egg_carton_transformer.ipynb`](../experiments/diagrams/diagrams_ch60_egg_carton_transformer.ipynb).
**In the repository:** note [`egg-carton-transformer.md`](notes/connections/egg-carton-transformer.md); what follows from it, [`thinned-keys.md`](notes/connections/thinned-keys.md).

> With sinusoidal positions, the score table `Q @ K.T` of an attention head is a smooth
> surface read at the whole numbers. The surface is an egg carton over the position of the
> query and the position of the key. With rotary positions it is a single squiggly line,
> in the gap between the two positions.

**How to read this page.** It is a short course in eleven sections. Section 1 gives the
idea. Section 2 fixes the notation, with the standard names `Q`, `K` and `V`, and
Section 3 gives the head as PyTorch pseudocode. Section 4 is the main difference from a normal transformer: `Q`, `K` and `V` stored
and multiplied as waves. Section 5 gives the other differences, in a table, two diagrams
and code. Section 6 is an example you can do by hand. Sections 7 to 9 are the theorems, one at a time: the statement in plain words and in
Lean, the idea of the proof, and a picture. Section 10 is what was measured, and Section 11 what is not shown. Read a theorem's plain words first and its Lean statement only if you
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

## 4. Stored as waves: Q, K and V in the frequency domain

This is the main difference from a normal transformer, and it is the author's reading
(8 Dec 2026). The squiggly line of chapter 6 is not stored as points. It is stored as a
list of **frequency, amplitude, phase**, and a point is worked out when it is asked for.
The egg carton of chapter 50 is stored the same way. So is the head of this chapter.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: one channel of Q for a context of 32 positions. Left, the 32 stored numbers of a table. Middle, the same channel stored as two waves, six numbers: frequency, amplitude and phase of each. Right, the curve the two waves draw, with the 32 points on it, running on past position 31.](figures/ch60-diagram-table-vs-spectrum.png)

**What is stored.** For each channel: a frequency, a size and an angle on the query side,
and the same three on the key side. These are exactly the arguments of
`GET_SINUSOIDAL_SCORE` in the Lean file. Nothing is stored for any position. Going from
the waves to the points is sampling; going from points to waves is the Fourier transform
(**recalled**).

| context length | numbers in a learned position table (width 64) | numbers in the waves (16 channels) | scores `n × n` | products on the waves |
|---|---|---|---|---|
| 64 | 4096 | 96 | 4096 | 1024 |
| 256 | 16384 | 96 | 65536 | 4096 |
| 1024 | 65536 | 96 | 1048576 | 16384 |
| 4096 | 262144 | 96 | 16777216 | 65536 |

(Counted in the notebook `frequency_domain_head.ipynb`, not timed.)

![Diagram, a schematic drawn by a notebook, not a measurement: two flow charts. Left, a normal transformer: a token table, a position table with one row per position and three matrices are stored; Q, K and V are tables of n rows, the scores are a table of n by n numbers, and the output is n rows. Right, the egg carton transformer: for each channel a frequency, an amplitude and a phase are stored for Q and for K; V is turned into waves by a Fourier transform over the position; each channel hears V at its key frequency and answers at its query frequency, and the output is sampled at the positions only at the end. Notes say that with the softmax this is proved only for a head that reads the gap, and that the content of the tokens is handled as in a normal transformer.](figures/ch60-diagram-normal-vs-egg-carton.png)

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
sines (**recalled** as a fact; proved here in Lean from the sum of a full turn of the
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

![Diagram, a schematic drawn by a notebook from the formula, not a measurement: four panels of amplitude against frequency for a context of 32 positions. The frequencies the four channels read on the query side; the frequencies they read on the key side; the three waves in V, two of which match a key frequency; and the output, two waves at the query frequencies of the two matched channels with heights 14.4 and 6.72.](figures/ch60-diagram-product-in-frequency.png)

**By hand.** `n = 4`, one channel: `Q(i) = 2 × sin(π i / 2)` and
`K(j) = sin(π j / 2 + π/2)`, which is 1, 0, -1, 0. Take `V = (3, 0, -3, 0)`, the wave
`3 × sin(π j / 2 + π/2)`. The long way: `K @ V = 3 + 3 = 6`, so the output is
`6 × Q(i)`: 0, 12, 0, -12. On the waves: `2 × 1 × 3 × 4/2 × cos(0) = 12`, a wave of
amplitude 12 at the query frequency. The same. With `V = (0, 3, 0, -3)` the phases differ
by a quarter turn, `cos` is 0, and the output is zero both ways.

**In code.** This one was run: it agrees with `(Q @ K.T) @ V` to `3e-14`.

```python
class SpectrumHead(nn.Module):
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
the convolution theorem (**recalled**).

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
of its frequency, with the sizes of the modified Bessel functions (**recalled**: the
Jacobi-Anger expansion; **measured**: within `1e-8`). So the softmax turns one stored
frequency into a comb of them.

![Graph of measured numbers: the Fourier coefficients of exp of a one-wave score, as stems against the frequency, with the values of the modified Bessel function as crosses at the multiples of the score's frequency.](figures/frequency-domain-head-bessel.png)

### What the frequency domain gives, and what it does not

- **The alias is now proved.** On whole-number positions a frequency and that frequency
  plus `2π` give the same numbers (`frequency_and_its_alias_agree_on_whole_numbers`).
  Section 10 measured the failure this causes.
- **Thinning the keys is exact for slow waves, without the softmax.** Keep every `m`-th
  key. The kept keys are a context of `n / m` positions, and a wave with fewer than
  `n / (2m)` waves still fits it. So Theorem 7 holds on the kept keys with `n / m` in
  place of `n`: the output is the same wave, divided by `m`. (An instance of the same
  Lean theorem, not a separate statement; the sampling theorem, **recalled**.) Compare
  the note [`thinned-keys.md`](notes/connections/thinned-keys.md), which has only a bound
  with the softmax.
- **Off the grid it is not exact.** A frequency that does not fit the context a whole
  number of times leaks into every other one: with the key frequency half a step off,
  the formula was wrong by more than the size of the output (**measured**: median
  relative difference 1.35).
- **The softmax with a score that does not read the gap** has no such formula here: the
  output of one input wave is spread over other frequencies (**measured**). **Open.**
- **The ends of a context.** Theorem 8 is for a circle. A real context has a first and a
  last token, and a causal mask.
- **Content.** The token matrices act on the content of a token, which has no position
  to take frequencies along. What is stored as waves here is the position part.
- **Training.** Nothing here was trained.

### What is already known

The parts of `SpectrumHead` are existing research. For each paper below the title, the
authors and the abstract were checked on 8 Dec 2026; the papers were not read in full, so
what they contain beyond the abstract is **recalled**.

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
[`PREDICTIONS-frequency-domain-head.md`](../experiments/connections/PREDICTIONS-frequency-domain-head.md)
and [`frequency_domain_head.ipynb`](../experiments/connections/frequency_domain_head.ipynb).
Five hold; one threshold failed (a coefficient predicted to be zero was `1.5e-8`, the
eleventh Bessel term wrapped round the circle).

## 5. How it differs from a normal transformer

"Normal" covers three ways to tell a transformer where a token is. All three are
**recalled** from the literature. The egg carton transformer is the fourth column: the
model the notebook `egg_carton_vs_regular.ipynb` trains.

| | learned positions | sinusoidal, added (Vaswani and others) | rotary (Su and others) | egg carton |
|---|---|---|---|---|
| where the position goes | a learned row for each position, added to the token embedding | fixed waves of the position, added to the token embedding | `Q` and `K` are turned by the position | nothing is added; the position has its own term in the score |
| where a position has a meaning | whole numbers up to the longest trained length | any real number | any real number | any real number |
| the score | one product of mixed vectors | one product of mixed vectors | one product, read through the gap `i - j` | `content score + position score` |
| the position part of the score | a table, no formula | an egg carton in which every channel reads every frequency | one wave in the gap for each pair of coordinates | an egg carton, one term for each channel |
| what is trained for position | the table | nothing (the matrices do the work) | nothing | a size and an angle on each side of each channel |
| what this chapter proves about it | nothing | slope and reach; "no better" is **open** | Theorem 3, Proposition 6 | Theorem 2, Propositions 4 and 5 |

**Difference 1: the position is not mixed into the token.** A normal transformer adds the
position to the token embedding, so everything after that is a mix of the two. Write
`x = token + position`. Then

    Q(x_i) @ K(x_j) = token-token + token-position + position-token + position-position

four parts from one product, sharing the same two matrices. The egg carton transformer
keeps `token-token` (the content score) and `position-position` (the egg carton) as two
separate terms and has no cross terms. This is the head of this chapter with content put
back. Separate position terms in the score are an established idea (**recalled**:
relative position biases, Shaw and others, 2018); what is particular here is that the
term is a sum of wave times wave.

**Difference 2: a surface, not a table.** With learned positions the
`position-position` part is a table with one entry for each pair of whole numbers. It has
no value at `i = 2.5`, and no row past the longest trained length. The egg carton is a
formula in `i` and `j`: it has a value between the tokens and beyond the trained length.
Whether the value beyond the trained length is a *useful* one is a question for the
measurement, not something the formula gives.

![Diagram, a schematic drawn by a notebook from random numbers and the formulas, not a measurement: left, the position part of the score with learned positions as a table of separate squares for positions 0 to 7, a hatched region with no row for positions 8 to 11, and a point between rows with no value; right, an egg carton surface over positions 0 to 11 with dots at the whole numbers and the same in-between point, which has a value.](figures/ch60-diagram-position-table-vs-surface.png)

**Difference 3: one wave for each channel.** With sinusoidal positions added to the
embedding, each coordinate of `Q` is a weighted sum of every wave, so the
`position-position` part is still a sum of wave times wave (multiply the two sums out),
but its terms share weights and phases. In the egg carton transformer a channel is one
wave on each side, with its own size and angle. That is the case Theorem 2 states, and
the case where the phases at the start are independent and uniform, which "no better"
needs.

**What is the same.** The softmax, `V`, the feed-forward layers, the residual stream and
the training are unchanged. Only the route by which the position reaches the score is
different. With rotary positions the difference is smaller still: a rotary head is already
one wave in the gap for each pair of coordinates (Section 8).

**The two heads in code.** A sketch, not run. The lines that differ are marked.

```python
class NormalHead(nn.Module):                          # learned positions
    def __init__(self, vocabulary, longest, width):
        super().__init__()
        self.token = nn.Embedding(vocabulary, width)
        self.position = nn.Embedding(longest, width)  # a table: rows 0 .. longest - 1 only
        self.W_Q = nn.Linear(width, width, bias=False)
        self.W_K = nn.Linear(width, width, bias=False)
        self.W_V = nn.Linear(width, width, bias=False)

    def forward(self, tokens):
        i = torch.arange(len(tokens))
        x = self.token(tokens) + self.position(i)     # <-- position mixed into the token
        Q, K, V = self.W_Q(x), self.W_K(x), self.W_V(x)
        scores = Q @ K.T                              # <-- content and position in one product
        return scores.softmax(dim=-1) @ V


class EggCartonHead(nn.Module):
    def __init__(self, vocabulary, width, frequency_Q, frequency_K):
        super().__init__()
        self.token = nn.Embedding(vocabulary, width)
        self.W_Q = nn.Linear(width, width, bias=False)
        self.W_K = nn.Linear(width, width, bias=False)
        self.W_V = nn.Linear(width, width, bias=False)
        channels = len(frequency_Q)                   # fixed frequencies, one pair per channel
        self.frequency_Q, self.frequency_K = frequency_Q, frequency_K
        self.size_Q = nn.Parameter(torch.randn(channels) / 4)
        self.size_K = nn.Parameter(torch.randn(channels) / 4)
        self.angle_Q = nn.Parameter(torch.rand(channels) * 2 * torch.pi)
        self.angle_K = nn.Parameter(torch.rand(channels) * 2 * torch.pi)

    def position_score(self, i, j):                   # i, j: any real numbers
        Q_waves = self.size_Q * torch.sin(i[:, None] * self.frequency_Q + self.angle_Q)
        K_waves = self.size_K * torch.sin(j[:, None] * self.frequency_K + self.angle_K)
        return Q_waves @ K_waves.T                    # the egg carton of Theorem 2

    def forward(self, tokens, positions=None):
        if positions is None:
            positions = torch.arange(len(tokens)).float()
        x = self.token(tokens)                        # <-- no position added
        Q, K, V = self.W_Q(x), self.W_K(x), self.W_V(x)
        scores = Q @ K.T + self.position_score(positions, positions)   # <-- two separate terms
        return scores.softmax(dim=-1) @ V
```

**What is not claimed.** Nothing here says the egg carton transformer learns faster or
better than a normal one. The comparison of the four trained models is being run; its
predictions were written first
([`PREDICTIONS-egg-carton-vs-regular.md`](../experiments/connections/PREDICTIONS-egg-carton-vs-regular.md)).

> **Key takeaway.** A normal transformer mixes the position into the token and lets one product do everything. The egg carton transformer gives the position its own term in the score, and that term is a surface with a formula.

## 6. An example you can do by hand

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

## 7. The score is an egg carton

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

## 8. Rotary positions: one wave in the gap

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

## 9. What the egg carton theorems then say about a head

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

## 10. What was measured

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
plus `2π` give the same numbers (**proved**,
`frequency_and_its_alias_agree_on_whole_numbers`), so squeezing past `π` wraps round to a
slow wave again.

![Diagram, a schematic drawn by a notebook from the formulas, not a measurement: a slow wave and a wave whose frequency is larger by two pi, drawn finely, with dots at the whole-number positions where the two agree.](figures/ch60-diagram-whole-number-alias.png)

## 11. What to do with it, and what is not shown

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
- **Propositions 4 to 6.** Squeezed, the score is steeper and (with a dominant channel, or rotary) closer, and at the start no better.

## Bibliography

- [@leethorp2021fnet]
- [@luo2021stable]
- [@qin2023toeplitz]
- [@su2021roformer]
- [@wang2020encoding]

Previous: [59. The prompt](59-the-prompt.md) · Next: [Glossary](glossary.md)
