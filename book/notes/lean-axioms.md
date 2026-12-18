# Which theorems need no axiom

**Proofs:** [`MarkovChains.lean`](../../lean/SquigglyLine/Networks/MarkovChains.lean), [`Bottleneck.lean`](../../lean/SquigglyLine/Supporting/NetworkShape/Bottleneck.lean), [`Perceptron.lean`](../../lean/SquigglyLine/Supporting/Training/Perceptron.lean), [`Amplification.lean`](../../lean/SquigglyLine/Connections/Amplification.lean). **The list of every theorem's axioms:** [`axioms.txt`](axioms.txt).

Written on 18 Dec 2026, for the author's ask in the [proposal of 15 Dec 2026](../proposals/proposal-20261215.md):
"See which ones compile without the 3 fundamental lean axioms." Each statement below is marked
**measured** (Lean was asked and printed it), **proved** (in Lean), **recalled** (a known fact, not checked here)
or **argued** (a reason in words).

> Of 915 theorems, 10 use no axiom at all. The other 905 are not careless: 901 of them cannot do
> without the three, because their statement is about real numbers, and the real numbers of Mathlib are
> built with all three.

## The three axioms

Lean's logic can prove a lot with no axiom. Mathlib adds three, and almost all of mathematics as it is
usually done uses them (**recalled**):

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
| all three | 903 |
| none | 10 |
| `Quot.sound` only | 1 |
| `propext` only | 1 |

Before this page the count of "none" was 4. Five proofs were rewritten, which freed six theorems of one
or more axioms, and two small theorems were added (see "What was changed").

## Why most theorems cannot do without

A proof can never use fewer axioms than its **statement**. If the statement names the real numbers, and the
real numbers are defined with an axiom, then the theorem depends on that axiom whatever the proof is.

So ask Lean about the statements alone. **Measured** (`python scripts/print_axioms.py --statements`):

- the statement of **901** of the 915 theorems already names all three axioms;
- **14** statements name fewer.

Where they come in, **measured** with `#print axioms`:

| What | Axioms |
|---|---|
| `Nat.add_comm` (whole numbers) | none |
| `Rat.add` (adding two fractions) | all three |
| `Real` (the type of real numbers itself) | all three |

A real number in Mathlib is a set of sequences of fractions that come to the same place: a quotient, and
its order and its division are decided by cases that no program can decide (**recalled**). The surprise
is the fractions. They could be done with no axiom, but Mathlib's proofs about them do not bother.

So "no axiom" is only possible for the theorems that never mention a real number: the ones about stacks of
layers, about which inputs a model has merged, about labels, and about counting steps.

## The 14 theorems that could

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
| `rounds_of_amplifying_raise_the_steps_to_a_power` | `r` rounds of repeating `s` times are `s^r` steps | `propext` | `propext` |
| `flipping_twice_gives_the_labelling_back` | flipping the same label twice gives the labelling back | none | `Quot.sound` |
| `summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps` | a summary loses nothing exactly when no two contexts it merges have different answers | none | all three |
| `gap_round_a_padded_circle_is_the_gap_on_the_line` | round a circle padded to twice the length, the gap is the gap on the line | `Quot.sound`, `propext` | all three |

All of the columns are **measured**. The first eleven are at their floor. The last three are not, and
two of them cannot be:

- **`flipping_twice_gives_the_labelling_back`** says that two labellings are equal. A labelling is a
  function, and in Lean two functions that agree at every input are equal only by `funext`, which needs
  `Quot.sound`. The statement names no axiom, and still no proof without one is known to exist
  (**argued**; that function equality cannot be had for free is **recalled**). The proof now uses
  `Quot.sound` and nothing else; before, it used all three.
- **`summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps`** has to *make* a function
  that reads the answer off a summary. For each summary it must find some context with that summary,
  or see that there is none, and no program can do that for an arbitrary summariser. That is what
  `Classical.choice` is for (**argued**). It stays as it is.
- **`gap_round_a_padded_circle_is_the_gap_on_the_line`** could in principle drop `Classical.choice`. Its
  proof rests on Mathlib's `ZMod.valMinAbs_spec`, which uses all three (**measured**). Not attempted.

So a statement with no axiom in it can still need one. The statement gives a floor, not the answer.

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
- **Not done:** restating results about real numbers over the whole numbers, to see which survive. The two
  counting theorems above are the only such restatements so far. Fractions are no help
  (`Rat.add` already carries all three).

## Run it yourself

```bash
cd lean && lake build
python scripts/print_axioms.py               # every theorem and its axioms
python scripts/print_axioms.py --statements  # the floor: axioms of the statement against the proof's
```
