# How to read a proof here

**In the repository:**
[`STYLE.md`](../../notes/lean/STYLE.md),
[`Vocabulary.lean`](Vocabulary.lean),
[`Style.lean`](Style.lean).
**You need:** the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md).

The words model, nearest distance and vertical error come from that chapter.
Nearest distance and slope are also drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Every claim in the book is a Lean statement. If you can read one, you can see what is actually claimed instead of trusting the prose around it.
>
> **Where it fits.** A tool chapter with no new idea. Read it once, with the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) open beside it.

A Lean theorem has two halves. The **statement** says what is true. The
**proof** convinces the checker. To know what the repository claims, you
only need to read statements, and the statements here are written like
short Python scripts.

## A whole theorem, read line by line

This is the first theorem of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md), copied from
[`Sandwich.lean`](../../the-squiggly-line-theorem/slope/Sandwich.lean).

```lean
/-- The line is never further away than the vertical error. -/
theorem nearest_distance_is_at_most_vertical_distance
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let vertical_error   := GET_VERTICAL_ERROR model data_point  -- straight up or down is one way to reach the line
    nearest_distance ≤ vertical_error := by
```

- `/-- ... -/` is the statement in plain words. Read this first.
- `theorem nearest_distance_is_at_most_vertical_distance` gives the theorem its name. Other
  proofs call it by that name, the way code calls a function.
- Each line in round brackets is a **given**: a name, a colon, and what
  kind of thing it is. Here we are given any model and any data point.
- Each `let` names one quantity. Nothing is claimed yet.
- The last line before `:= by` is the **claim**. It only combines names.
- A comment after `--` says why, where a line needs a reason.
- Everything after `:= by` is the proof. This chapter shows only the
  statement. The full proof is in
  [`Sandwich.lean`](../../the-squiggly-line-theorem/slope/Sandwich.lean).

![Diagram of how to read the theorem above, a schematic. Two grey banners at the top hold the plain-words statement and the theorem name. Two blue boxes on the left are the givens, a model and a data point. Two orange boxes in the middle are the lets, the nearest distance and the vertical error, each fed by both givens. A green box on the right is the claim, the nearest distance is at most the vertical error, fed by the two lets. A grey bar at the bottom is the proof.](../../the-squiggly-line-theorem/two-distances/diagram-reading-a-theorem.png)

*Diagram of the theorem above, drawn by `book/the-squiggly-line-theorem/two-distances/diagrams.ipynb`
from the lines of the Lean file; it is a schematic. Follow the arrows from left
to right: the givens feed the two `let` names, and the two names feed the
claim. The proof, at the bottom, is the part you can skip.*

Read aloud: *for any model and any data point, the nearest distance is at
most the vertical error.*

## The three kinds of names

| Looks like | It is | Example |
|---|---|---|
| `snake_case` | a local name: a given, or a quantity named by `let` | `data_point`, `slope_limit` |
| `SCREAMING_SNAKE_CASE` | a function or constant defined once for the whole project | `GET_NEAREST_DISTANCE`, `PI` |
| `PascalCase` | a type: a kind of thing | `Model`, `DataPoint`, `SlopeLimit` |

Functions are verbs. `GET_…` returns a value, `IS_…` and `HAS_…` answer yes
or no, `MAKE_…` and `DRAW_…` build something. A theorem name is a
sentence that says what is true
(`nearest_distance_is_at_most_vertical_distance`). A few well-known
results keep a short name, such as `squiggly_line_theorem`. Some theorem
names were written before this convention and are kept short: read them as
labels, not as sentences.

A given that is a claim, such as `slope_is_bounded`, is named for what it
says, like a theorem, and is in `snake_case`. It is a proof that the slope is
bounded, not a function to call, so it does not start with a verb. A name in
`SCREAMING_SNAKE_CASE` is the one that is called.

## The symbols you will meet

| Symbol | Read it as | In Python |
|---|---|---|
| `f x` | `f` applied to `x` | `f(x)` |
| `fun x => ...` | the function that sends `x` to `...` | `lambda x: ...` |
| `∀ x, ...` | for every `x` | `all(... for x in ...)` |
| `∃ x, ...` | there is an `x` with | `any(... for x in ...)` |
| `A → B` | if `A` then `B` | |
| `A ∧ B`, `A ∨ B` | `A` and `B`; `A` or `B` | `and`, `or` |
| `ℝ` | a real number | `float` |
| `ℕ` | a counting number: 0, 1, 2, and so on | `int` that is never negative |
| `ℤ` | a whole number, negatives allowed | `int` |
| `‖v‖` | the length of the vector `v` | `np.linalg.norm(v)` |
| `c • v` | the vector `v` scaled by `c` | `c * v` |
| `dist a b` | the distance from `a` to `b` | |
| `LipschitzWith slope_limit f` | `f` has slope at most `slope_limit` everywhere | |

Two kinds of brackets are safe to skim. Curly brackets `{...}` hold givens
that Lean works out by itself. Square brackets `[...]` hold fine print
about a type, such as "these vectors can be added and measured".

Two warnings about the number types. A `ℕ` has no negatives, so
subtraction stops at 0: `3 - 5` is `0`, not `-2`. And a Lean real is
exact. Unlike a Python `float`, it has no rounding.

## The Lipschitz line

The statement below, and the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md), use `LipschitzWith slope_limit model`
and the line `{Inputs : Type*} [PseudoMetricSpace Inputs]`. Here is what
they say.

- **Lipschitz** means the slope never exceeds `slope_limit`. For any two
  inputs, the outputs differ by at most `slope_limit` times the distance
  between the inputs. Corners are allowed, so this is not the same as
  being differentiable.
- `LipschitzWith slope_limit f` is the Mathlib name for this. The
  `slope_limit` is a non-negative real number.
- `Type*` means "a type at any size level, picked by Lean".
- `[PseudoMetricSpace Inputs]` means "`Inputs` has a distance". That is why
  the results hold for inputs in 1, 2 or 3 dimensions alike.
- `max_output_change` below is the slope limit times the gap between two
  inputs: rise at most slope times run. It is not the slope at a point
  times the input.

## If you do read a proof

The proofs are written as a list of named steps. Seven words cover most of
them.

| In the proof | What it does |
|---|---|
| `unfold_named_pieces` | replaces every `let` name by what it stands for |
| `have name : claim := reason` | proves a small fact and gives it a name |
| `calc a ≤ b := ... _ ≤ c := ...` | a chain: `a ≤ b`, and `b ≤ c`, so `a ≤ c` |
| `rw [fact]` | rewrites the goal using an equation |
| `exact fact` | this fact is the goal; done |
| `simp` | tidies the goal: it applies a stored list of simplification rules, over and over, until none applies |
| `linarith`, `nlinarith`, `ring`, `positivity` | arithmetic the checker finishes by itself |

A good way to read a proof is to read only the names after `have`. They
are the outline of the argument.

## What the checker guarantees

- If the project builds, every theorem follows from its givens.
- The word `sorry` marks an unproved step. The build fails if it appears
  anywhere.
- A misspelt name is an error, not a new variable.

To run the checker yourself, install Lean and run `lake exe cache get` and
then `lake build` in the `book` folder. Nothing in this book needs that.

## Check yourself

Here is a statement from the chapter [Averages](../../a-map/averages/README.md).

```lean
theorem sharp_count_costs_slope
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {model : Model Inputs}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {input other_input : Inputs}
    {count : ℝ}
    (model_at_input : model input = count)
    (model_at_other_input : model other_input = count + 1) :
    let output_change     := (1 : ℝ)  -- from `count` to `count + 1`
    let max_output_change := slope_limit * dist input other_input
    output_change ≤ max_output_change := by
```

1. What are the three givens in round brackets, in plain words?
2. What is claimed?
3. If the two inputs are 0.1 apart (a distance on the input axis), how
   steep must the model be, in change of output per unit of input?

**Answers.** (1) The model has slope at most `slope_limit`; it says `count`
at one input; it says `count + 1` at another. (2) The output change of
one is at most the largest change the slope allows, which is the slope
limit times the distance between the two inputs. (3) At least 10 units of
output per unit of input: the output changes by 1, one count, over a
distance of 0.1.

**Where it comes from:** the statements are written in Lean [@demoura2021lean4] with its library Mathlib [@mathlib2020].

## Our contributions

Nothing new: this page teaches how to read a Lean statement and claims no result of its own.

- **Known.** Lean and its library Mathlib, and the Lipschitz bound as Mathlib states it.

## Bibliography

- [@demoura2021lean4]
- [@mathlib2020]

Previous: [The kernel](../../why-networks-obey-it/the-kernel/README.md) · Next: [What is not here](../../what-is-not-here/what-is-not-here/README.md)
