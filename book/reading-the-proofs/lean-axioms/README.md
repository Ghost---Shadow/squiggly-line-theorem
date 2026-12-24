# Which theorems need no axiom

**Proofs:** [`MarkovChains.lean`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean), [`Bottleneck.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Bottleneck.lean), [`Perceptron.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean), [`Amplification.lean`](../../connection-to-double-descent/amplification/Amplification.lean), [`CountingWithoutAxioms.lean`](CountingWithoutAxioms.lean). **The list of every theorem's axioms:** [`axioms.txt`](../../notes/axioms.txt).

> **Why it matters.** Knowing which assumptions a proof uses says how much has to be taken on trust.
>
> **Where it fits.** An aside about the proofs themselves, next to the chapter on reading a proof.

Written on 18 Dec 2026, for the author's ask in the [proposal of 15 Dec 2026](../../proposals/proposal-20261215.md):
"See which ones compile without the 3 fundamental lean axioms." Each statement below is marked
**measured** (Lean was asked and printed it), **proved** (in Lean), **recollected** (a known fact, not checked here)
or **argued** (a reason in words).

> Of the 2253 theorems and lemmas of 24 Dec 2026, 19 use no axiom at all. The other 2234 are not
> careless: the statements of 2207 of them already name all three, so no proof of them can do with
> fewer. A statement about real numbers does, because the real numbers of Mathlib are built with all
> three.

## The three axioms

Lean's logic can prove a lot with no axiom. Mathlib adds three, and almost all of mathematics as it is
usually done uses them (**recollected**):

| Axiom | In plain words | What it is mostly used for |
|---|---|---|
| `propext` | two statements that each imply the other are the same statement | rewriting one statement into another; `simp` does it all the time |
| `Quot.sound` | two things that are related become equal once you divide by the relation | quotients; and two functions that agree at every input are equal (`funext`) |
| `Classical.choice` | from "this set is not empty" you may take an element | every statement is true or false; picking a witness; the real numbers |

That `funext` needs `Quot.sound` and nothing else is **measured** (`#print axioms funext`).

## The count

**Measured**: [`axioms.txt`](../../notes/axioms.txt), written by `python scripts/print_axioms.py`, as
of 24 Dec 2026.

| Axioms a theorem uses | Theorems |
|---|---|
| all three | 2214 |
| none | 19 |
| `Quot.sound` only | 1 |
| `propext` only | 4 |
| `propext` and `Quot.sound` | 15 |

On 18 Dec 2026, when this page was written, the library had 1005 theorems and 17 of them used no
axiom. Before this page the count of "none" was 4. Five proofs were rewritten, which freed six
theorems of one or more axioms, and two small theorems were added (see "What was changed"). That gave
10. Later the same day one theorem about loops came with none, and six counting results were restated
over the whole numbers and the two truth values (see "Counting, restated"). The library also grew from
915 to 1005 theorems.

## Why most theorems cannot do without

A proof can never use fewer axioms than its **statement**. If the statement names the real numbers, and the
real numbers are defined with an axiom, then the theorem depends on that axiom whatever the proof is.

So ask Lean about the statements alone. **Measured** (`python scripts/print_axioms.py --statements`):

- the statement of **2207** of the 2253 theorems of 24 Dec 2026 already names all three axioms;
- **46** statements name fewer, and **25** of their proofs use no more than the statement does.

Where they come in, **measured** with `#print axioms`:

| What | Axioms |
|---|---|
| `Nat.add_comm` (whole numbers) | none |
| `Rat.add` (adding two fractions) | all three |
| `Real` (the type of real numbers itself) | all three |

A real number in Mathlib is a set of sequences of fractions that come to the same place: a quotient, and
its order and its division are decided by cases that no program can decide (**recollected**). The surprise
is the fractions. They could be done with no axiom, but Mathlib's proofs about them do not bother.

So "no axiom" is only possible for the theorems that never mention a real number: the ones about stacks of
layers, about which inputs a model has merged, about labels, about counting steps, and about
arithmetic on a grid of numbers.

## The 46 theorems that could

The first table holds the 24 found on 18 Dec 2026, the second the 22 added since.

| Theorem | In plain words | Statement needs | Proof uses |
|---|---|---|---|
| `running_two_stacks_is_running_one_after_the_other` | running two stacks of layers is running one, then the other | none | none |
| `merged_stays_merged` | two inputs that the early layers send to the same place stay together | none | none |
| `different_labels_must_stay_apart` | so two inputs with different right answers must not be merged | none | none |
| `dead_stays_dead` | once absorbed, always absorbed | none | none |
| `a_stack_of_causal_layers_is_causal` | layers that never look ahead, stacked, never look ahead | none | none |
| `learned_table_ties_no_two_positions` | a learned position table shares nothing between two positions | none | none |
| `confused_contexts_with_different_answers_cannot_both_be_answered` | a summary that merges two contexts cannot answer both when their answers differ | none | none |
| `flip_gives_the_opposite_label` | flipping the label at an input gives the opposite label there | none | none |
| `running_a_sum_of_steps_is_running_one_count_after_the_other` | `m + n` steps are `n` steps and then `m` more | none | none |
| `repeating_a_repeat_multiplies_the_counts` | `n` rounds of `m` steps are `m × n` steps | none | none |
| `loop_is_a_stack_of_copies_of_one_layer` | a loop is a stack whose layers are all the same | none | none |
| `each_fold_doubles_the_pieces` | a tent folded `n` times has `2^n` pieces | none | none |
| `deep_tent_stack_has_fewer_units_than_pieces_from_three_layers_on` | `2n` units make `2^n` pieces, and `2n < 2^n` from `n = 3` | none | none |
| `flipping_the_first_bit_flips_the_parity` | change the first bit and the parity changes | none | none |
| `flipping_any_one_bit_flips_the_parity` | change any one bit and the parity changes | none | none |
| `two_of_three_labels_agree` | of three labels that are yes or no, two are the same | none | none |
| `three_inputs_with_two_labels_have_two_that_share_a_label` | three inputs, two labels: two inputs share one | none | none |
| `rounds_of_amplifying_raise_the_steps_to_a_power` | `r` rounds of repeating `s` times are `s^r` steps | `propext` | `propext` |
| `tent_loop_outgrows_any_squiggles_per_parameter` | a looped tent passes any fixed count of squiggles per parameter | `propext` | `propext` |
| `a_stack_is_a_loop_with_a_step_counter` | a stack is a loop that also counts its steps | `propext` | all three |
| `loop_with_a_step_counter_runs_the_later_layers` | started part way, that loop runs the layers that are left | `propext` | all three |
| `flipping_twice_gives_the_labelling_back` | flipping the same label twice gives the labelling back | none | `Quot.sound` |
| `summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps` | a summary loses nothing exactly when no two contexts it merges have different answers | none | all three |
| `gap_round_a_padded_circle_is_the_gap_on_the_line` | round a circle padded to twice the length, the gap is the gap on the line | `Quot.sound`, `propext` | all three |

All of the columns are **measured**. In the table above the first nineteen are at their floor. The last five are not. The
two about a loop with a step counter were not attempted. Of the other three, two cannot be:

- **`flipping_twice_gives_the_labelling_back`** says that two labellings are equal. A labelling is a
  function, and in Lean two functions that agree at every input are equal only by `funext`, which needs
  `Quot.sound`. The statement names no axiom, and still no proof without one is known to exist
  (**argued**; that function equality cannot be had for free is **recollected**). The proof now uses
  `Quot.sound` and nothing else; before, it used all three.
- **`summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps`** has to *make* a function
  that reads the answer off a summary. For each summary it must find some context with that summary,
  or see that there is none, and no program can do that for an arbitrary summariser. That is what
  `Classical.choice` is for (**argued**). It stays as it is.
- **`gap_round_a_padded_circle_is_the_gap_on_the_line`** could in principle drop `Classical.choice`. Its
  proof rests on Mathlib's `ZMod.valMinAbs_spec`, which uses all three (**measured**). Not attempted.

So a statement with no axiom in it can still need one. The statement gives a floor, not the answer.

The 22 added since 18 Dec 2026, **measured** on 24 Dec 2026. Six are at their floor. For the other
sixteen, no proof with fewer axioms was tried.

| Theorem | In plain words | Statement needs | Proof uses |
|---|---|---|---|
| `the_franc_sign_is_another_name_for_float_and_nothing_more` | the franc sign is only another name for `Float` | none | none |
| `a_right_answer_is_read_off_the_place_after_the_early_layers` | a right answer depends only on where the early layers put the input | none | none |
| `a_squeeze_by_a_factor_with_an_inverse_reorders_the_clock` | a squeeze by a factor with an inverse reorders the places of a clock | `Quot.sound`, `propext` | `Quot.sound`, `propext` |
| `a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places` | so does a squeeze that shares no factor with the clock | `Quot.sound`, `propext` | `Quot.sound`, `propext` |
| `every_frequency_on_the_clock_is_the_squeeze_times_exactly_one_frequency` | each frequency on the clock is the squeeze times exactly one | `Quot.sound`, `propext` | `Quot.sound`, `propext` |
| `halving_the_error_limit_needs_two_to_the_dimension_times_the_data` | half the error needs `2^dimension` times the data | `propext` | `propext` |
| `a_step_climbed_and_dropped_is_at_most_the_stretch_times_the_step` | on a grid: a step climbed and dropped is at most the stretch times the step | none | `Quot.sound`, `propext` |
| `on_a_grid_a_curve_comes_within_half_a_step_of_every_value_in_between` | on a grid: a curve comes within half a step of every value in between | none | `Quot.sound`, `propext` |
| `on_a_grid_no_point_of_the_curve_is_nearer_than_the_nearest_found_in_the_window` | on a grid: no point of the curve is nearer than the nearest found in the window | none | `Quot.sound`, `propext` |
| `on_a_grid_quantised_weights_give_a_slope_limit_of_the_weighted_sum` | on a grid: rounded weights give a slope limit | none | `Quot.sound`, `propext` |
| `on_a_grid_rounding_the_model_costs_twice_the_rounding_in_the_sandwich` | on a grid: rounding the model costs twice the rounding in the two bounds | none | `Quot.sound`, `propext` |
| `on_a_grid_stacking_two_layers_multiplies_their_slope_limits` | on a grid: stacking two layers multiplies their slope limits | none | `propext` |
| `on_a_grid_the_nearest_squared_distance_is_at_most_the_squared_vertical_error` | on a grid: the nearest distance is at most the vertical error, both squared | none | `Quot.sound`, `propext` |
| `on_a_grid_the_squared_vertical_error_is_at_most_the_squared_stretch_times_the_nearest` | on a grid: the vertical error is at most the stretch times the nearest distance, squared | none | `Quot.sound`, `propext` |
| `the_rounding_of_a_float_mantissa_is_within_half_a_unit` | rounding the digits of a float is wrong by at most half a unit | none | `Quot.sound`, `propext` |
| `the_smallest_is_at_most_every_value` | the smallest of a list is at most each value in it | none | `Quot.sound`, `propext` |
| `the_smallest_is_one_of_the_values` | the smallest of a list is one of its values | none | `Quot.sound`, `propext` |
| `the_two_extra_bits_say_where_the_dropped_bits_lie` | two extra bits say where the dropped bits lie | none | `Quot.sound`, `propext` |
| `twice_a_product_is_at_most_the_sum_of_the_squares` | twice a product is at most the sum of the squares | none | `Quot.sound`, `propext` |
| `a_stack_of_window_layers_reads_a_window_of_depth_times_radius` | a stack of window layers reads depth times radius | `propext` | all three |
| `ones_and_zeros_add_to_the_length` | the ones and the zeros of a list of bits add to its length | none | all three |
| `storing_every_labelling_in_bits_needs_enough_bits` | storing every labelling needs enough bits | `propext` | all three |

## Counting, restated

Three counting facts that the book uses about real-valued networks, stated again over the whole numbers
(`Nat`) and the two truth values (`Bool`), in a file that imports nothing. Each is **proved** with no
axiom (**measured**).

| The fact in the book | Restated as | How it is proved |
|---|---|---|
| A tent layer folds the line, and each layer doubles the pieces (the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)) | `each_fold_doubles_the_pieces`: the count that starts at 1 and doubles `n` times is `2^n` | induction, with `congrArg` for the step |
| Depth is cheaper than width: `2n` units against `2^n` pieces (the chapter [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)) | `deep_tent_stack_has_fewer_units_than_pieces_from_three_layers_on`: `2 (m + 3) < 2^(m + 3)` | induction; the first case by computing, the step by adding 2 to one side and at least 2 to the other |
| Parity is the hardest label: every neighbour has the other label (the chapter [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md)) | `flipping_any_one_bit_flips_the_parity`: for bits before, one bit, and bits after | induction on the bits before; four cases of two bits |
| More inputs than labels forces two to share (the pigeonhole principle) | `three_inputs_with_two_labels_have_two_that_share_a_label` | eight cases of three bits |

**Example (by hand).** Bits `1 0 1`: two are on, parity even. Flip the middle one: `1 1 1`, three on,
parity odd. Flip the first of the original instead: `0 0 1`, one on, parity odd. Each flip changes it.

Three things the restating showed, all **measured**:

- **`decide` is safe on closed arithmetic.** `2 * 3 < 2^3` by `decide` brings no axiom.
- **`rw` with a hypothesis is safe; `simp` is not.** The parity proof rewrites with the induction
  hypothesis and stays at none.
- **"Not equal" between two numbers of `Fin 3` costs `propext`.** The first version of the pigeonhole
  said "there are two *different* inputs among `0, 1, 2` with the same label". Proving `0 ≠ 1` there
  brought `propext`. The version kept takes three inputs by name and says two of the three labels agree,
  which needs no such step. The general pigeonhole (any `n + 1` inputs, `n` labels) is not done.

## What was changed

Five proofs were rewritten on 18 Dec 2026, with the statements left exactly as they were. A sixth
theorem, `different_labels_must_stay_apart`, lost its axiom because it rests on one of the five.

- **No `simp`.** `simp` rewrites one statement into another with `propext`, even when the step is only
  an unfolding. Three proofs used it for nothing more (`running_two_stacks…`, `merged_stays_merged`
  and `flip_gives_the_opposite_label`).
- **No `funext` where the two sides already unfold to the same thing.** "Do the same to both sides"
  (`congrArg`) is enough when the functions are built the same way; that is how
  `running_two_stacks…` and the two counting theorems are proved.
- **`rounds_of_amplifying…`** used Mathlib's lemmas about repeating a function, which bring
  `Quot.sound`. It now rests on the two new counting theorems, proved here with no axiom.

## What this does and does not say

- A theorem with no axiom is **not more true** than one with three. The three are the standard ones, and
  `scripts/print_axioms.py --check` already fails the build if any theorem uses a fourth.
- What it does show is which part of the book is pure bookkeeping: stacks, merging, causality and
  counting steps hold in any logic at all. Everything about slope, distance and waves is about real
  numbers and inherits their axioms.
- **Partly done:** restating results about real numbers over the whole numbers, to see which survive.
  Tent folds, parity and the smallest pigeonhole are restated ("Counting, restated"). Not done: the
  general pigeonhole, and anything with a slope in it. Fractions are no help (`Rat.add` already carries
  all three).

## Run it yourself

```bash
cd book && lake build
python scripts/print_axioms.py               # every theorem and its axioms
python scripts/print_axioms.py --statements  # the floor: axioms of the statement against the proof's
```

## Our contributions

No mathematics here is new; what this page adds is a count of the axioms used by this book's own
library.

- **New measurement.** Of the 2253 theorems and lemmas of the library on 24 Dec 2026, 2207 have
  statements that already name all three of Lean's standard axioms, and 19 use none. **measured**.
- **New proof in Lean.** Parity changes when any one bit is flipped, and the small counting facts
  restated with it; the proofs checked by Lean with no axiom
  (`flipping_any_one_bit_flips_the_parity`, `each_fold_doubles_the_pieces`) were written for this
  book. **proved**.
- **Known.** The three axioms `propext`, `Quot.sound` and `Classical.choice` of Lean and Mathlib, and
  that a proof needs at least the axioms its statement names.
