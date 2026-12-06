# The egg carton transformer: the definition

Written on 6 Dec 2026, the first item of "Priority 1" of
[the proposal of 15 Dec 2026](../../proposals/proposal-20261215.md). The author trusts the
definition chosen here ("I trust fable. I dont have a clear vision myself."), so it is not waiting
for a reading. It is a plain-English definition and a statement of what is already proved for its
pieces; no new claim is made. The one-input and many-input models it uses are in
[`egg-carton.md`](egg-carton.md) and in
[`HyperEggCarton.lean`](../../../lean/SquigglyLine/Theorem/HyperEggCarton.lean) and
[`HyperEggCartonTheorem.lean`](../../../lean/SquigglyLine/Theorem/HyperEggCartonTheorem.lean).

Each claim is marked **proved** (in Lean), **follows** (a one-line consequence of a proved theorem,
the Lean statement for the block not yet written), **measured** or **open**.

## The model

A transformer layer has two parts: attention, which averages the token vectors, and a
feed-forward block, which transforms each token vector alone. The **egg carton transformer** keeps
attention as it is and replaces the feed-forward block. The block takes the token's feature vector
`x` of length `d` and returns a vector of length `e`:

    hidden(t, x) = product over i in 1..d of sin(frequency[t, i] * x[i] + phase[t, i])    for t in 1..M
    output(j, x) = sum over t of amplitude[j, t] * hidden(t, x)                            for j in 1..e

The hidden units `t` are the terms of a hyper egg carton, and every output coordinate is a
hyper egg carton sum over the **same** hidden units, each with its own amplitudes. In a ReLU block
the hidden unit is `max(0, w · x + b)`; here it is a product of `d` sines, each of one coordinate.

- **What is chosen:** the number of terms `M`, the amplitudes, and the frequencies.
- **What is drawn:** the phases, each independently and uniformly on the circle (as in the egg
  carton).
- **Parameters of one block:** `M * 2d` frequencies and phases, plus `e * M` amplitudes.
- **Squeezing:** dividing every frequency by `w` (the squeeze of chapter 1, applied to the input of
  the block).

## What is already proved for its pieces

Fix an output coordinate `j`. With the amplitudes `amplitude[j, ·]` it is exactly a hyper egg
carton, so for that coordinate:

1. **No better (follows).** At any input, the distribution of `output(j, x)` over the phases does
   not depend on the input or on the frequencies, so squeezing changes no one-point expected loss
   (`hyper_egg_carton_has_the_same_output_distribution_at_every_input`,
   `squeezing_a_hyper_egg_carton_changes_no_one_point_distribution`).
2. **Steeper (follows).** Its slope is at most the sum over terms of the amplitude times the sum of
   the frequencies (`every_hyper_egg_carton_has_bounded_slope`), and a squeeze divides it by the
   squeeze factor.
3. **Closer (follows, one dominant term).** It covers its band within a shorter reach when one term
   dominates (`squeezed_dominant_hyper_egg_carton_covers_its_band`), and the three together are
   `squiggly_line_theorem_for_the_hyper_egg_carton`.

## What is new, and open

- **Outputs share their hidden units.** Item 1 is a statement about one coordinate. The joint
  distribution of the `e` coordinates is not covered: they use the same phases, so they are not
  independent. Whether the one-point statement holds for the whole vector is **open** (it holds for
  each coordinate, which is all that a scalar loss on one coordinate needs).
- **Attention is not part of it.** Attention averages the token vectors and cannot create folds
  (chapter 36). What the block adds, and what a squeeze of the block does to the attention pattern
  after it, are the next items of the proposal.
- **No training claim.** Nothing here says how gradient descent behaves on the amplitudes or the
  frequencies. With the frequencies and phases fixed, the block is linear in the amplitudes, so the
  kernel pages (chapter 10, the double-descent note) apply to it; the features are then the products
  of sines.

## Next

Items 2 to 5 of "Priority 1": the Lean statement of the three claims for the block, the attention
item, a small experiment against a ReLU block with the prediction written first, and a chapter in
the golden-example layout.
