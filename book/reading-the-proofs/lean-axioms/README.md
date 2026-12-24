# Which theorems need no axiom

**Proofs:** [`MarkovChains.lean`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean), [`Bottleneck.lean`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Bottleneck.lean), [`Perceptron.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean), [`Amplification.lean`](../../connection-to-double-descent/amplification/Amplification.lean), [`CountingWithoutAxioms.lean`](CountingWithoutAxioms.lean). **The list of every theorem's axioms:** [`axioms.txt`](../../notes/axioms.txt).

> **Why it matters.** Knowing which assumptions a proof uses says how much has to be taken on trust.
>
> **Where it fits.** An aside about the proofs themselves, next to the chapter on reading a proof.

Written on 18 Dec 2026, for the author's ask in the [proposal of 15 Dec 2026](../../proposals/proposal-20261215.md):
"See which ones compile without the 3 fundamental lean axioms." Each statement below is marked
**measured** (Lean was asked and printed it), **proved** (in Lean), **recollected** (a known fact, not checked here)
or **argued** (a reason in words).

> Of the 1005 theorems of 18 Dec 2026, 17 use no axiom at all. The other 988 are not careless: 981 of them cannot do
> without the three, because their statement is about real numbers, and the real numbers of Mathlib are
> built with all three.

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

**Measured** by `python scripts/print_axioms.py` on 18 Dec 2026:

| Axioms a theorem uses | Theorems |
|---|---|
| all three | 985 |
| none | 17 |
| `Quot.sound` only | 1 |
| `propext` only | 2 |

The library has grown since. [`axioms.txt`](../../notes/axioms.txt), as of 24 Dec 2026, lists 2253
theorems and lemmas: 2214 use all three, 19 use none, 1 uses `Quot.sound` only, 4 `propext` only and
15 both of those two (**measured**, read from the file). The counts of statements below are those of
18 Dec 2026, when there were 1005 theorems, and were not taken again for the 2253 of today.

Before this page the count of "none" was 4. Five proofs were rewritten, which freed six theorems of one
or more axioms, and two small theorems were added (see "What was changed"). That gave 10. Later the same
day one theorem about loops came with none, and six counting results were restated over the whole numbers
and the two truth values (see "Counting, restated"). The library also grew from 915 to 1005 theorems.

## Why most theorems cannot do without

A proof can never use fewer axioms than its **statement**. If the statement names the real numbers, and the
real numbers are defined with an axiom, then the theorem depends on that axiom whatever the proof is.

So ask Lean about the statements alone. **Measured** (`python scripts/print_axioms.py --statements`):

- the statement of **981** of the 1005 theorems already names all three axioms;
- **24** statements name fewer.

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
layers, about which inputs a model has merged, about labels, and about counting steps.

## The 24 theorems that could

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

All of the columns are **measured**. The first nineteen are at their floor. The last five are not. The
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

- **New measurement.** Of the 1005 theorems of the library on 18 Dec 2026, 981 have statements that
  already name all three of Lean's standard axioms, because they are about real numbers, and 17
  theorems use none. **measured**.
- **New proof in Lean.** Parity changes when any one bit is flipped, and the small counting facts
  restated with it; the proofs checked by Lean with no axiom
  (`flipping_any_one_bit_flips_the_parity`, `each_fold_doubles_the_pieces`) were written for this
  book. **proved**.
- **Known.** The three axioms `propext`, `Quot.sound` and `Classical.choice` of Lean and Mathlib, and
  that a proof needs at least the axioms its statement names.
