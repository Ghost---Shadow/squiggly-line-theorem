# Position embeddings

**Proofs:** [`RotaryPositions.lean`](RotaryPositions.lean), [`PositionLimits.lean`](PositionLimits.lean), [`Positions.lean`](../the-lift/Positions.lean), and one theorem each about rotary and relative scores from [`EggCartonTransformer.lean`](../../connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean) and [`LongContextBounds.lean`](../../connection-to-transformers/positions-that-carry-over/LongContextBounds.lean).
**Experiments:** [`position_embeddings.ipynb`](position_embeddings.ipynb), with the predictions written before the first run in [`PREDICTIONS-position-embeddings.md`](PREDICTIONS-position-embeddings.md) and, for the theorems of `RotaryPositions.lean`, in [`PREDICTIONS-position-embeddings-proved-theorems.md`](PREDICTIONS-position-embeddings-proved-theorems.md).
**In the repository:** the chapter [The lift](../the-lift/README.md) has the same Lean file. The page [The Fourier lift](../fourier-lift/README.md) has the case of one frequency.

> **Why it matters.** A model has to be told where its tokens are. This page asks what each way of
> telling it allows.
>
> **Where it fits.** An application of the lift and of slope to positions. [The slope of a
> network](../the-slope-of-a-network/README.md) follows.

> Attention is an average, and an average does not know the order of what it
> averages. A transformer has to be told where each token is. Rotary and
> relative schemes make the attention score read only the **gap** between two
> positions, and that is a theorem. A signal added to the token need not give
> this once the model has its own query and key matrices. In a small model
> trained on length 32 and tested on length 64, rotary and relative bias kept
> working, and the sinusoidal signal and the learned table did not.

**How to read this page.** Section 1 names the four schemes and Section 2 fixes the
words. Section 3 is an example you can do by hand. Sections 4 to 13 are the theorems,
rotary first: each has the statement in plain words and in Lean, why it is true, and a
graph. Section 14 trains a small model with each scheme. Section 15 says what to do if
you build transformers.

**Prerequisites.** **You need:** sines, cosines and the dot product, and the chapter
[Attention](../../fundamentals-attention/attention/README.md) for what a query, a key
and a score are. The chapter [The lift](../the-lift/README.md) is useful but not needed.

**Markers.** Each claim is marked. **Proved**: a Lean theorem, named. **Measured**: a
number from the notebook. **Argued**: a reason in words. **Recollected**: from the
literature, not checked here. **Open**: not known.

## 1. Four ways to say where a token is

| Scheme | Where position enters | Does the score read only the gap? |
|---|---|---|
| Sinusoidal signal (**recollected**: [@vaswani2017attention]) | added to the token vector | the overlap of two signals does (**proved**); the score of a trained head need not (Section 14) |
| Learned table (**recollected**: [@vaswani2017attention]) | a free vector per position, added to the token | nothing makes it |
| Relative bias (**recollected**: [@shaw2018relative], [@raffel2019t5]) | a number added to the score, looked up by the gap | the bias does (**proved**) |
| Rotary (**recollected**: [@su2021roformer]) | the query and the key are turned by angles set by their positions | yes (**proved**, any number of pairs: Theorem 1) |

Shaw and co-authors add their relative term as vectors, not as a single number. The
theorems here are for a number read from the gap, as in the second paper.

## 2. Words

- **Position:** where a token is in the sequence. **Gap:** one position minus another.
- **Shift:** adding the same number to every position.
- **Frequency:** how fast a clock turns. A frequency `f` turns position `p` to the
  angle `p × f`.
- **Signal** (the usual name is **positional encoding**): for each frequency, the two
  numbers `cos(p × f)` and `sin(p × f)`.
- **Overlap:** the dot product of the signals of two positions. In the words of the
  book, this is the **kernel** of a **lift** of the position.
- **Rotary:** split the query and the key into pairs of coordinates and turn each pair
  as a point of the plane. Each pair has its own frequency.

## 3. An example you can do by hand

Take a clock that turns a quarter turn per position, frequency `π/2`. Let the query and
the key of the token both be `(1, 0)` before the turn.

```
query at position 1, turned by  90 degrees:  (0,  1)
key   at position 3, turned by 270 degrees:  (0, -1)     dot product -1

now move both positions by 1:
query at position 2, turned by 180 degrees:  (-1, 0)
key   at position 4, turned by 360 degrees:  ( 1, 0)     dot product -1
```

Both vectors turned by the same extra quarter turn, so the angle between them did not
change.

![A diagram of the example, drawn from its numbers by the notebook. Left: on the unit circle the query arrow at position 1 points up and the key arrow at position 3 points down, dot product -1. Right: after both positions move by 1 the query points left and the key points right, dot product still -1.](two-turned-vectors-keep-their-angle-diagram.png)

Now the sinusoidal signal, with two frequencies `π/2` and `π`. The signal of position
`p` is `(cos(πp/2), sin(πp/2), cos(πp), sin(πp))`.

| position | signal | overlap with position 1 |
|---|---|---|
| 0 | (1, 0, 1, 0) | -1 |
| 1 | (0, 1, -1, 0) | 2 |
| 2 | (-1, 0, 1, 0) | -1 |
| 3 | (0, -1, -1, 0) | 0 |
| 4 | (1, 0, 1, 0) | -1 |

The overlap of 0 and 1 equals that of 1 and 2: the same gap, the same overlap. A
position overlaps with itself by 2, the number of frequencies. Position 4 has the same
signal as position 0: with few frequencies two places can look alike.

Now let the head have a matrix between the two signals, as a trained head does. Use
the first frequency only and `score = signal(p) · W · signal(q)` with
`W = [[2, 0], [0, 0]]`. Then `score(0, 0) = 2` and `score(1, 1) = 0`. The gap is 0
both times and the scores differ.

## 4. Rotary with many frequencies: the score still reads the gap

### Theorem 1. A shift does not change a rotary score of many pairs

*In plain words:* a real head turns many pairs of coordinates, each at its own
frequency, and adds up their dot products. Move the query and the key along the
sequence together and the sum stays.

**Rests on 2 theorems of the repository:** `rotary_score_depends_on_position_gap` and,
through it, `dot_product_after_two_turns_depends_on_angle_gap`.

```lean
theorem rotary_score_with_many_frequencies_depends_on_position_gap
    (frequencies : Pairs → ℝ)
    (position other_position shift : ℝ)
    (query key : Pairs → PlanePoint) :
    let shifted_score := ∑ pair,
      GET_PLANE_DOT
        (ROTATE ((position + shift) * frequencies pair) (query pair))
        (ROTATE ((other_position + shift) * frequencies pair) (key pair))
    let plain_score := ∑ pair,
      GET_PLANE_DOT
        (ROTATE (position * frequencies pair) (query pair))
        (ROTATE (other_position * frequencies pair) (key pair))
    shifted_score = plain_score := by
```

*Read aloud:* sum, over the pairs, the dot product of the turned query pair and the
turned key pair; adding one shift to both positions leaves the sum as it was.

*Why it is true.* Each pair on its own does not change (Theorem 2, next). A sum of
numbers that do not change does not change.

The theorem says the sum is unchanged under a shift. It does not write the sum as a
formula in the gap; the sum of cosines of Theorem 4 added over the pairs is still
**argued**.

![The score summed over 16 pairs against the shift added to both positions. With the same frequencies for query and key the line is flat near 14. In the control the keys are turned at other frequencies and the score swings between about -16 and 25.](sixteen-pair-rotary-score-does-not-move.png)

**Measured** (16 pairs, 10,000 draws): the largest change under a shift was `4.2e-13`;
the control changed by up to 34.9.

> **Key takeaway.** A full rotary head, with any number of frequencies and any query and key matrices, reads how far apart two tokens are and not where they are.

## 5. Rotary: one pair of coordinates

### Theorem 2. A shift does not change a rotary score

*In plain words:* move the query and the key along the sequence together, and their
score stays. This holds for any query vector and any key vector, so for any query and
key matrices.

**Rests on 1 theorem of the repository:** `dot_product_after_two_turns_depends_on_angle_gap`.

```lean
theorem rotary_score_depends_on_position_gap
    (frequency : ℝ)
    (position : ℝ)
    (other_position : ℝ)
    (shift : ℝ)
    (query : PlanePoint)
    (key : PlanePoint) :
    let shifted_query := ROTATE ((position + shift) * frequency) query
    let shifted_key   := ROTATE ((other_position + shift) * frequency) key
    let shifted_score := GET_PLANE_DOT shifted_query shifted_key
    let plain_query   := ROTATE (position * frequency) query
    let plain_key     := ROTATE (other_position * frequency) key
    let plain_score   := GET_PLANE_DOT plain_query plain_key
    shifted_score = plain_score := by
```

*Read aloud:* turn the query and the key by their positions; adding the same shift to
both positions gives the same dot product.

*Why it is true.* Turning both vectors by one and the same angle does not change their
dot product. So only the difference of the two angles is left:

```lean
theorem dot_product_after_two_turns_depends_on_angle_gap
    (query_angle : ℝ)
    (key_angle : ℝ)
    (query : PlanePoint)
    (key : PlanePoint) :
    let turned_query   := ROTATE query_angle query
    let turned_key     := ROTATE key_angle key
    let score          := GET_PLANE_DOT turned_query turned_key
    let angle_gap      := query_angle - key_angle
    let relative_query := ROTATE angle_gap query
    let relative_score := GET_PLANE_DOT relative_query key
    score = relative_score := by
```

*Read aloud:* turning the query and the key is the same as turning the query by the
difference of the angles and leaving the key alone.

The difference of the angles is `(position - other_position) × frequency`, and a shift
cancels in it.

![The rotary score against the shift added to both positions. With one frequency for the query and the key the line is flat. In the control the key is turned at a second frequency and the score swings between -1 and 1.](rotary-score-does-not-move-with-the-shift.png)

**Measured** on 10,000 random draws: the largest change under a shift was `2.3e-13`.
The control, a second frequency for the key, changed the score by up to 19.4.

> **Key takeaway.** A rotary score knows how far apart two tokens are, not where they are.

## 6. Rotary: no vector changes length

### Theorem 3. Turning keeps the length

*In plain words:* the turn changes where a query points, not how long it is.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem turning_keeps_the_length
    (angle : ℝ)
    (point : PlanePoint) :
    let turned_point          := ROTATE angle point
    let turned_squared_length := GET_PLANE_DOT turned_point turned_point
    let squared_length        := GET_PLANE_DOT point point
    turned_squared_length = squared_length := by
```

*Read aloud:* the squared length of a turned point is the squared length of the point.

*Why it is true.* Multiply out. The cross terms cancel and `cos² + sin² = 1`.

![Squared length of a point against the angle it is turned by. The rotation keeps it at 1. The control, a matrix with one entry halved, moves it between about 0.4 and 1.1.](turning-keeps-the-length.png)

**Measured**: largest change `3.6e-15`; the control changed it by up to 9.4.

> **Key takeaway.** Rotary positions change the direction of queries and keys and leave their sizes alone.

## 7. Rotary: one frequency is one wave in the gap

### Theorem 4. The score is a cosine of the gap

*In plain words:* for one pair of coordinates the score, as the gap grows, goes up and
down like a cosine. Its height is set by the sizes of the query and key, its starting
point by the angle between them.

**Rests on no other theorem of the repository**, only on Mathlib.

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

*Read aloud:* the rotary score is the two sizes times the cosine of frequency times gap
plus phase.

*Why it is true.* The dot product of two arrows is the product of their lengths times
the cosine of the angle between them. That angle is the difference of the two turns
plus the difference of the two starting angles.

With many pairs of coordinates the score is a sum of such cosines (**argued**: add
Theorem 4 over the pairs; that formula is not a theorem here). That the sum reads only
the gap is Theorem 1. So a rotary head chooses, through its query and key weights,
which gaps it likes.

![Two panels of rotary scores for random pairs of positions. Plotted against the gap the points lie on one cosine curve. Plotted against the sum of the positions, the control, they are scattered everywhere between -1 and 1.](one-rotary-frequency-is-a-cosine-of-the-gap.png)

**Measured**: largest difference from the formula `1.8e-13`; with the sum of positions
in place of the gap, 19.7.

A cosine repeats: a gap longer by `2π / frequency` gives the same score (**proved**:
Theorem 13). Fast pairs cannot tell those two gaps apart.

> **Key takeaway.** Each rotary frequency is one wave laid along the gap.

## 8. The sinusoidal signal

### Theorem 5. The overlap is a sum of cosines of the gap

*In plain words:* how alike the signals of two positions are depends only on how far
apart they are.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem position_overlap_equals_sum_of_cosines_of_the_gap
    (frequencies : Frequency → ℝ)
    (position : ℝ)
    (other_position : ℝ) :
    let overlap    := GET_POSITION_OVERLAP frequencies position other_position
    let gap        := position - other_position
    let cosine_sum := ∑ k, cos (frequencies k * gap)
    overlap = cosine_sum := by
```

*Read aloud:* the overlap of the signals of two positions is the sum, over the
frequencies, of the cosine of frequency times gap.

*Why it is true.* For each frequency, `cos a cos b + sin a sin b = cos(a - b)`. Add
over the frequencies.

![Overlap against gap for random pairs of positions, 16 frequencies. With cosines and sines every point lies on the curve of the sum of cosines of the gap. With cosines only, the control, the points scatter around it.](overlap-is-a-sum-of-cosines-of-the-gap.png)

**Measured**: largest difference `1.4e-13`; the signal with cosines only differed by up
to 11.5. Both halves of the signal are needed.

> **Key takeaway.** With a cosine and a sine for each frequency, the plain dot product of two signals is a function of the gap.

### Theorem 6. A shift does not change the overlap

*In plain words:* move both positions along and the overlap stays.

**Rests on 1 theorem of the repository:** `position_overlap_equals_sum_of_cosines_of_the_gap`.

```lean
theorem position_overlap_does_not_change_under_a_shift
    (frequencies : Frequency → ℝ)
    (position : ℝ)
    (other_position : ℝ)
    (shift : ℝ) :
    let shifted_overlap :=
      GET_POSITION_OVERLAP frequencies (position + shift)
        (other_position + shift)
    let overlap := GET_POSITION_OVERLAP frequencies position other_position
    shifted_overlap = overlap := by
```

*Read aloud:* the overlap after a shift is the overlap before it.

*Why it is true.* By Theorem 5 only the gap is left, and a shift cancels in the gap.

![Two heat maps of the overlap between 40 positions. With cosines and sines the colour is the same all along each diagonal. With cosines only, the control, the diagonals are uneven.](overlap-is-constant-along-diagonals.png)

**Measured**: largest change `2.1e-13`; with cosines only, 10.8.

> **Key takeaway.** The sinusoidal signal carries the gap in its dot products. A head sees those dot products only if it does not put its own matrix between them.

### Which matrices between two signals keep the gap rule

*In plain words:* for one frequency, a score `signal(p) · (matrix × signal(q))` reads only the
gap exactly when the matrix is a turn times a scale. The file is
[`PositionLimits.lean`](PositionLimits.lean).

```lean
theorem matrix_score_of_one_frequency_reads_only_the_gap_exactly_when_the_matrix_is_a_turn_times_a_scale
    (matrix : Fin 2 → Fin 2 → ℝ)
    {frequency : ℝ}
    (frequency_ne_zero : frequency ≠ 0) :
    let reads_only_the_gap := ∀ position other_position shift : ℝ,
      GET_MATRIX_SIGNAL_SCORE matrix frequency (position + shift) (other_position + shift)
        = GET_MATRIX_SIGNAL_SCORE matrix frequency position other_position
    let is_a_turn_times_a_scale := ∃ scale angle : ℝ,
      matrix 0 0 = scale * cos angle ∧ matrix 0 1 = -(scale * sin angle)
        ∧ matrix 1 0 = scale * sin angle ∧ matrix 1 1 = scale * cos angle
    reads_only_the_gap ↔ is_a_turn_times_a_scale := by
```

*Why it is true.* Move both positions by a quarter turn and compare: the two diagonal entries
must be equal and the other two opposite. The positions here are any real numbers. With whole
positions and special frequencies (for one, `π`) more matrices would pass.

## 9. No two positions look more alike than one and itself

### Theorem 7. The overlap is at most the number of frequencies

*In plain words:* nothing overlaps with a position more than the number of frequencies.

**Rests on 1 theorem of the repository:** `position_overlap_equals_sum_of_cosines_of_the_gap`.

```lean
theorem position_overlap_is_at_most_frequency_count
    (frequencies : Frequency → ℝ)
    (position : ℝ)
    (other_position : ℝ) :
    let overlap :=
      GET_POSITION_OVERLAP frequencies position other_position
    let frequency_count : ℝ := Fintype.card Frequency  -- each cosine is at most one
    overlap ≤ frequency_count := by
```

*Read aloud:* the overlap of any two positions is at most the frequency count.

*Why it is true.* Each cosine is at most 1.

![Overlap divided by the frequency count against the gap, on a log scale from 1 to 100,000. For the 32 standard frequencies the curve starts near 0.97 at gap 1 and falls, never reaching the limit line at 1. With all frequencies equal to 2 pi, the control, it sits on the limit at whole gaps.](no-overlap-is-above-the-frequency-count.png)

The theorem says "at most", not "less than". With all frequencies `2π`, every whole
position has the same signal (the control: relative overlap 1 at every gap). With the
standard frequencies `1 / 10000^(i / 32)`, the largest relative overlap over gaps 1 to
100,000 was 0.966, at gap 1, and beyond gap 100 it was at most 0.579 (**measured**,
a finite range). So no two places up to that gap share a signal, and neighbours are the
hardest to tell apart. The random frequencies of the check never exceeded the limit
(largest excess `-0.0012`); sines and cosines of height 2 exceeded it by 3.

> **Key takeaway.** The frequency count is the ceiling of every overlap between two signals.

### Theorem 8. A position overlaps with itself by the number of frequencies

*In plain words:* the signal of every position has the same length.

**Rests on 1 theorem of the repository:** `position_overlap_equals_sum_of_cosines_of_the_gap`.

```lean
theorem position_overlap_with_itself_equals_frequency_count
    (frequencies : Frequency → ℝ)
    (position : ℝ) :
    let overlap := GET_POSITION_OVERLAP frequencies position position
    let frequency_count : ℝ := Fintype.card Frequency  -- each cosine is exactly one at gap zero
    overlap = frequency_count := by
```

*Read aloud:* the overlap of a position with itself is the frequency count.

*Why it is true.* The gap is 0 and each cosine of 0 is 1.

![Overlap of a position with itself against the position. With cosines and sines it is 16 everywhere. With cosines only, the control, it is 16 at position 0 and then jumps between about 4 and 13.](self-overlap-is-the-frequency-count.png)

**Measured**: largest difference from 16 was `1.8e-15`; with cosines only, 11.8.

> **Key takeaway.** Every position gets a signal of the same size, and no other position overlaps it more.

### No two whole positions tie

```lean
theorem position_overlap_is_less_than_the_frequency_count_unless_every_cosine_of_the_gap_is_one
    (frequencies : Frequency → ℝ)
    (position other_position : ℝ) :
    let overlap := GET_POSITION_OVERLAP frequencies position other_position
    let frequency_count : ℝ := Fintype.card Frequency
    overlap < frequency_count
      ↔ ∃ k, cos (frequencies k * (position - other_position)) ≠ 1 := by
```

```lean
theorem distinct_whole_positions_overlap_by_less_than_the_frequency_count
    (frequencies : Frequency → ℝ)
    {first_frequency : Frequency}
    {fraction : ℚ}
    (is_that_fraction : frequencies first_frequency = fraction)
    (fraction_ne_zero : fraction ≠ 0)
    {position other_position : ℤ}
    (positions_differ : position ≠ other_position) :
    let overlap := GET_POSITION_OVERLAP frequencies position other_position
    let frequency_count : ℝ := Fintype.card Frequency
    overlap < frequency_count := by
```

*Why it is true.* The overlap reaches the count only if every cosine of the gap is one. A
frequency that is a fraction, such as the first standard frequency 1, would need `π` to be a
fraction. How far below the count the overlap stays is not bounded here: it comes as near as
you like at large gaps.

## 10. Relative bias

### Theorem 9. A bias read from the gap does not move

*In plain words:* a number looked up by the gap is the same after a shift.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem relative_bias_does_not_change_under_a_shift
    (bias : ℤ → ℝ)
    (query_position : ℤ)
    (key_position : ℤ)
    (shift : ℤ) :
    let shifted_bias := bias ((key_position + shift) - (query_position + shift))
    let plain_bias   := bias (key_position - query_position)
    shifted_bias = plain_bias := by
```

*Read aloud:* looking up the bias at the shifted gap gives the bias at the old gap.

*Why it is true.* The two gaps are the same number.

![Bias against the shift added to both positions. Read from the gap it is flat. Read from the key position, the control, it jumps about.](relative-bias-does-not-move-with-the-shift.png)

**Measured**: change exactly 0; the control changed by up to 5.2.

> **Key takeaway.** A bias indexed by the gap alone cannot tell where in the sequence it is used.

### Theorem 10. A whole layer moves with its tokens

*In plain words:* if the scores read only the two tokens and the gap, and each query
reads a set of positions that moves along with it, then moving all the tokens moves the
output with them.

**Rests on 1 theorem of the repository:** `relative_head_does_not_change_under_a_shift`.

```lean
theorem relative_attention_layer_does_not_change_under_a_shift
    (score : Value → Value → ℤ → ℝ)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ)
    (shift : ℤ)
    (reads_move_with_the_shift : ∀ position,
      reads (position + shift)
        = (reads position).image fun other => other + shift)
    (inputs : PositionedSequence Value)
    (position : ℤ) :
    let layer           := APPLY_ATTENTION_BY_GAP score value reads
    let shifted_output  := layer (SHIFT_TOKENS shift inputs) (position + shift)
    let plain_output    := layer inputs position
    shifted_output = plain_output := by
```

*Read aloud:* if what a query reads moves with the shift, the output at the moved
position, on the moved tokens, is the output at the old position.

*Why it is true.* The head reads the same tokens at the same gaps, so it computes the
same scores, the same shares and the same average.

A window of the last `width` positions moves with the shift. The prefix "everything
from position 0" does not: after a shift there are new tokens in front, and the head
reads them.

![Change of the output of one relative head, on a log scale, against the shift of the tokens. With a window of 8 positions the change is zero at every shift. With the whole prefix and new tokens in front, the control, it is between about 0.002 and 3.](windowed-relative-head-moves-with-its-tokens.png)

**Measured** (200 draws): the window changed by exactly 0, the prefix by up to 2.6.

> **Key takeaway.** Relative scores and a sliding window give a layer that treats every stretch of a sequence alike.

### A rotary layer, whole

```lean
theorem rotary_attention_layer_does_not_change_under_a_shift
    (frequencies : Pairs → ℝ)
    (query_of key_of : Value → Pairs → PlanePoint)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ)
    (shift : ℤ)
    (reads_move_with_the_shift : ∀ position,
      reads (position + shift) = (reads position).image fun other => other + shift)
    (inputs : PositionedSequence Value)
    (position : ℤ) :
    let layer := APPLY_ROTARY_ATTENTION frequencies query_of key_of value reads
    let shifted_output := layer (SHIFT_TOKENS shift inputs) (position + shift)
    let plain_output := layer inputs position
    shifted_output = plain_output := by
```

*Why it is true.* The rotary score of two tokens is a score of the two tokens and the gap
(Theorem 2), so Theorem 10 applies.

## 11. The learned table

### Theorem 11. A learned table ties no two positions together

*In plain words:* what the table says about position 5 tells it nothing about any other
position.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem learned_table_ties_no_two_positions
    {Position Vector : Type*}
    [DecidableEq Position]
    (table : Position → Vector)
    (changed : Position)
    (new_vector : Vector)
    {other : Position}
    (other_ne_changed : other ≠ changed) :
    let updated_table  := Function.update table changed new_vector
    let updated_vector := updated_table other
    let old_vector     := table other
    updated_vector = old_vector := by
```

*Read aloud:* changing one entry of the table leaves every other entry as it was.

*Why it is true.* It is what a lookup is.

![Largest change of each position's vector after one change. In the learned table only row 5 changes. In the control, a table computed from shared weights, nearly every row changes.](changing-one-row-of-a-table-changes-only-that-row.png)

**Measured**: the other rows changed by exactly 0; in the control by up to 0.57.

The consequence for training is Theorem 12: under plain gradient descent a row that the loss never reads stays at
its random start. Section 14 measures what that does.

> **Key takeaway.** A table can learn any pattern at the positions it has seen and nothing about the others.

## 12. Rows that training never reads

### Theorem 12. An unread row does not move

*In plain words:* if the loss never looks at a row of the table, plain gradient descent
leaves that row exactly where it started, however long you train.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem rows_never_read_stay_where_they_started
    (gradient : (Positions → Row) → Positions → Row)
    (rows_read : Set Positions)
    (unread_rows_get_no_gradient :
      ∀ table position, position ∉ rows_read → gradient table position = 0)
    (learning_rate : ℝ)
    (start_table : Positions → Row)
    (step_count : ℕ)
    {position : Positions}
    (position_is_never_read : position ∉ rows_read) :
    let take_step := fun table : Positions → Row =>
      fun any_position => table any_position
        - learning_rate • gradient table any_position
    let trained_table := take_step^[step_count] start_table
    trained_table position = start_table position := by
```

*Read aloud:* when the gradient is zero on every row outside the rows read, then after
any number of steps an unread row is the row it was at the start.

*Why it is true.* Each step subtracts the learning rate times a zero gradient. By
induction on the number of steps the row never changes.

The step here is the plain one. Weight decay is not in it: decay shrinks every row,
read or not. Momentum and Adam are not in it either.

![Two panels of the largest change of each of 64 rows after 200 steps on length 32. Under plain gradient descent rows 0 to 31 moved a little and rows 32 to 63 are exactly zero. With weight decay, the control, every row moved by more than 1.](rows-never-read-do-not-move.png)

**Measured** (the small model of Section 14, one seed, 200 steps of learning rate 0.1):
rows 32 to 63 changed by exactly 0 and the read rows by up to 0.049. With weight decay
0.1, which the theorem does not cover, unread rows changed by up to 3.1.

> **Key takeaway.** Plain gradient descent cannot teach a table anything about positions the loss never reads.

## 13. One frequency repeats

### Theorem 13. A rotary pair cannot tell a gap from the gap plus its period

*In plain words:* move the query on by one period of a pair and that pair gives the same
score again.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem one_rotary_frequency_repeats_after_its_period
    {frequency : ℝ}
    (frequency_ne_zero : frequency ≠ 0)
    (position other_position : ℝ)
    (query key : PlanePoint) :
    let period        := 2 * π / frequency
    let moved_score   :=
      GET_PLANE_DOT (ROTATE ((position + period) * frequency) query)
        (ROTATE (other_position * frequency) key)
    let plain_score   :=
      GET_PLANE_DOT (ROTATE (position * frequency) query)
        (ROTATE (other_position * frequency) key)
    moved_score = plain_score := by
```

*Read aloud:* for a frequency that is not zero, moving the query by two pi over the
frequency leaves the score of the pair as it was.

*Why it is true.* The extra angle is a full turn.

The period need not be a whole number, while token positions are. The theorem is about
one pair; it says nothing about when a sum of many pairs repeats.

![The score of one pair against the query position, a cosine wave. Three points a whole period apart, marked with circles, have the same score. Three points half a period off, the control, marked with crosses, have a different one.](one-rotary-frequency-repeats.png)

**Measured** (10,000 draws): the largest change after one period was `1.3e-13`; after
half a period, the control, up to 17.4.

> **Key takeaway.** Each frequency alone confuses places one period apart, which is why a head needs several.

## 14. What a trained head does with each scheme

The task: tokens drawn from 8 symbols, and at every position from 3 on, the answer is
the token 3 places back. It cannot be solved without knowing positions. One causal
attention head of width 32 and a linear readout, trained on length 32 and tested on
length 32 and on positions 32 to 63 of length 64. **One seed.** The relative bias uses
the entry of gap 31 for every longer gap.

| scheme | accuracy at length 32 | positions 32 to 63 | score spread under a shift |
|---|---|---|---|
| no position (control) | 0.28 | 0.19 | |
| sinusoidal, added | 1.00 | 0.39 | 1.57 |
| learned table, added | 1.00 | 0.13 | 1.57 |
| relative bias | 1.00 | 1.00 | 0 |
| rotary | 1.00 | 1.00 | 2.4e-7 |

(**measured**; higher accuracy is better, and chance is 0.125.) All the predictions
held: each scheme reached 0.95 at length 32 and the control stayed under 0.30; on the
new positions relative bias was at least 0.90, rotary at least 0.80, the table at most
0.30 and the sinusoidal signal at most 0.80.

![Accuracy at each position from 3 to 63, one panel per scheme, with a dotted line at the longest trained length. Relative bias and rotary stay at 1. The learned table drops to chance right after the line. The sinusoidal signal drops after the line and then wanders between 0.1 and 0.9. Without position it stays between 0.16 and 0.45.](accuracy-past-the-trained-length.png)

The last column suggests why (**argued**). Take the same two tokens, 3 apart, and move them along
the sequence. With rotary and relative bias the score stays (Theorems 1 and 9; for the
relative bias the zero is by construction here, since the tokens are fixed). With a
signal added to the tokens the score moves, because the trained query and key matrices
stand between the two signals. Theorem 5 is about the plain dot product, and no theorem
says a trained head keeps it.

![Score of a fixed pair of tokens 3 apart against where they are, one panel per scheme. The sinusoidal and learned-table scores wander and rise along the sequence. The relative and rotary scores are flat.](which-score-depends-only-on-the-gap.png)

This is one small task in which the right answer depends only on the gap. A task that
needs the absolute position, such as "copy the first token", was not tried (**open**).

## 15. What to do with it

- **If your task should treat every place alike, put the position in the score, after
  the query and key matrices**: rotary or a relative bias. Then a shift cannot change
  the score (**proved**: Theorems 1 and 9).
- **Do not expect this from a signal added to the tokens.** Its overlap reads the gap,
  but the score of a trained head need not (by hand in Section 3, **measured** in
  Section 14).
- **Do not run a learned table past the length it was trained on** without training it
  there or filling the new rows by some rule. A new row carries no information from the
  old ones (**proved**: Theorem 11), and plain gradient descent never moves a row it
  does not read (**proved**: Theorem 12). In the test it fell to chance (**measured**, one
  seed). One published rule stretches the positions back into the trained range
  (**recollected**: [@chen2023positional], for rotary; the chapter
  [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md)
  has what can be proved about it). Another adds a penalty that grows with the gap
  (**recollected**: [@press2021alibi]).
- **Test your implementation with a shift.** Add 1000 to every position id and leave the
  tokens alone. With rotary or a relative bias the outputs must agree to rounding
  (**proved** for the scores). If they do not, something reads the absolute position: a
  leftover table, an offset in a cache. With large ids, compute the angles in double
  precision (**argued**, not measured here).
- **Use several frequencies, some slow.** One rotary pair repeats after `2π / frequency`
  positions (**proved**: Theorem 13). That some period should be longer than your longest
  gap is **argued**.
- **Do not rescale scores on account of rotary.** The turn keeps every length
  (**proved**: Theorem 3).
- **Test at the length you will use.** Rotary and relative bias passing here at twice
  the length says nothing certain about a large model at eight times the length
  (**open**).

## How this meets the squiggly line

Through **the kernel and the lift**. A position signal is a lift of the position, and
what a plain dot product sees of two positions is the kernel of that lift. For the
sinusoidal and rotary kinds the kernel depends only on the gap, the property the page
[The Fourier lift](../fourier-lift/README.md) has for one frequency. Theorem 4 makes a
rotary score a cosine of the gap with some phase, and the page
[The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md) goes on from
there to what such a score covers within a quarter wave.

**Audit (8 Dec 2026).** The statements of `Positions.lean` are tools only: they are
about the other idea in a simplified model, and none of them has a slope limit, a
nearest distance, a squeeze or the travel in it. They are not evidence for the squiggly
line conjecture. See [the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## What is not shown

- **A rotary score of many pairs as a formula.** Theorem 1 gives shift invariance.
  Writing the score as a sum of cosines of the gap is **argued**, not in Lean.
- **When many pairs together repeat.** Theorem 13 is about one pair. **Open** here.
- **How near two sinusoidal signals come.** Distinct whole positions never reach the frequency
  count; no gap below it is proved.
- **Score matrices for many frequencies.** Section 8 settles one frequency. Which larger
  matrices keep the gap rule is not in Lean.
- **A learned table with other optimisers.** Theorem 12 is for plain gradient descent.
  With weight decay unread rows do move (**measured**, Section 12). That a table fails
  past its length is **measured** in one toy task.
- **Which scheme trains best**, on real data and real sizes. One toy task, one head, one
  layer, one seed. **Open** here.
- **Why the sinusoidal accuracy wanders** past length 32. Not examined.
- **Other schemes**, such as a penalty that grows with the gap (see the chapter
  [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md)),
  or no position signal at all with a causal mask.

## Run it yourself

From the repository root:

```
python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/position-embeddings/position_embeddings.ipynb
```

It runs on the CPU. It checks each theorem on random inputs with a control that has to
fail, trains the five small models, and writes `position_embeddings_results.json`.
Some checks pass by the way they are built and are not evidence: the relative bias
looked up by the gap, the window that holds the same tokens at the same gaps, changing
one row of an array, the unread rows under plain gradient descent (their gradient is
zero), and the zero spread of the relative bias in Section 14.

## Check yourself

1. A clock turns a quarter turn per position. Query and key are `(1, 0)`. What is the
   rotary score for the query at position 5 and the key at position 3?
2. With the two frequencies `π/2` and `π`, what is the overlap of positions 7 and 9?
3. You train with a learned table of length 512 and get prompts of length 600. What does
   the table know about position 550?
4. A head has two pairs of coordinates. You move the query and the key on by 100
   positions each. What happens to its rotary score?
5. A table of 64 rows is trained by plain gradient descent on length 32. What is row 40
   after a million steps?
6. A pair has frequency `π/2`. After how many positions does it repeat?

**Answers.** (1) The gap is 2, so the angle between them is half a turn: the score is
-1 (Theorem 4). (2) The gap is -2: `cos(-π) + cos(-2π) = -1 + 1 = 0` (Theorem 5).
(3) Nothing that came from the other positions (Theorem 11). If there is no row 550, the
model cannot run; if there is one that the loss never read, plain gradient descent left
it at its random start (Theorem 12). (4) Nothing (Theorem 1). (5) The row it started as (Theorem 12).
(6) `2π / (π/2) = 4` positions (Theorem 13).

## Key takeaways

- **Theorem 1.** A rotary score of any number of pairs knows the gap and not the place.
- **Theorem 2.** The same, for one pair and its two turns.
- **Theorem 3.** The turn changes directions and keeps lengths.
- **Theorem 4.** One rotary frequency is one cosine along the gap.
- **Theorems 5 and 6.** Two sinusoidal signals overlap by an amount set by the gap.
- **Theorems 7 and 8.** A position overlaps most with itself, though another may tie.
- **Theorems 9 and 10.** A relative bias, and a layer built on the gap, move with the tokens.
- **Theorem 11.** A learned table ties no position to another.
- **Theorem 12.** Plain gradient descent never moves a row that the loss does not read.
- **Theorem 13.** One frequency repeats after its period.
- **For the builder.** Put position in the score, and test it with a shift.

## Our contributions

No new results on this page: the properties of the position schemes are known, and it adds proofs in Lean and a toy measurement.

- **New measurement.** On a task of copying the token 3 places back, trained at length 32 and tested on
  positions 32 to 63, accuracy was 1.00 for rotary and relative bias, 0.39 for the sinusoidal signal and
  0.13 for the learned table (one head, one seed). **measured**.
- **New proof in Lean.** A rotary score with any number of frequencies depends only on the gap between
  positions, and plain gradient descent never moves a table row that the loss does not read; the proofs
  checked by Lean (`rotary_score_with_many_frequencies_depends_on_position_gap`,
  `rows_never_read_stay_where_they_started`) were written for this book. **proved**.
- **Known.** Sinusoidal and learned position embeddings (Vaswani and others 2017), relative position
  biases (Shaw and others 2018; Raffel and others 2019) and rotary position embeddings (Su and others
  2021).

## Bibliography

- [@vaswani2017attention]
- [@shaw2018relative]
- [@raffel2019t5]
- [@su2021roformer]
- [@chen2023positional]
- [@press2021alibi]
