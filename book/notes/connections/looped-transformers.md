# Looped transformers, as the wind tunnel in a loop

**Proofs:** [`LoopedNetworks.lean`](../../../lean/SquigglyLine/Connections/LoopedNetworks.lean), with [`Depth.lean`](../../../lean/SquigglyLine/Networks/Depth.lean), [`Amplification.lean`](../../../lean/SquigglyLine/Connections/Amplification.lean), [`Attention.lean`](../../../lean/SquigglyLine/Supporting/NetworkShape/Attention.lean) and [`AttentionRate.lean`](../../../lean/SquigglyLine/Supporting/NetworkShape/AttentionRate.lean).
**Experiments:** [`looped_networks.ipynb`](../../../experiments/connections/looped_networks.ipynb).

> A looped network is one layer used again and again. The number of loops can
> be chosen when the model is used, and the parameter count does not change
> with it. A loop that folds buys squiggles with time instead of parameters,
> and pays in slope. A loop that shrinks walks to an answer, and each loop
> takes a fixed fraction off the distance still to go. A loop that only
> averages, as attention alone does, pulls every token to the same place.

**How to read this page.** It is a short course in eight sections. Section 1 gives the
picture and the papers. Section 2 fixes the words. Sections 3 to 6 are the theorems, one
at a time: the statement in plain words and in Lean, the idea of the proof, and an
example by hand. Section 7 puts them side by side as an answer to "what does one more
loop at test time buy?". Section 8 has the measured numbers. Read a theorem's plain
words first and its Lean statement only if you want the exact hypotheses.

**Where this comes from.** The author's ask in the
[proposal of 15 Dec 2026](../../proposals/proposal-20261215.md): "create a connection with looped
transformers: the relation between the ReLU wind tunnel run in a loop and looped transformers", then
"wind tunnel attention, followed by looped attention". The loop itself was first met in
[Amplification and distillation](amplification.md), where a policy takes several steps.

**Prerequisites.** The wind tunnel picture (birds, fans) is in
[The wind tunnel, in plain words](../networks/wind-tunnel-and-polarizers.md). *Slope limit*
(the Lipschitz constant) and *squiggle* each have a picture in
[Preliminaries](../../preliminaries.md). Attention as a weighted average is
[chapter 36](../../36-attention.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recalled** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. One fan, flown through many times

In the wind tunnel a batch of data points is a flock of birds, and a layer is a fan that
moves every bird: a linear map, then a ReLU. A deep network is a row of different fans.

A **looped** network has one fan. The birds fly through it, come round, and fly through
it again, `T` times. Nothing about the fan changes between passes.

![Left: a stack, three differently coloured fans in a row, with three sets of weights. Right: a loop, one fan whose output is led back to its input T times, with one set of weights and T chosen at test time; a dashed arrow feeds the input in again at every loop.](../../figures/looped-wind-tunnel.png)

**The papers (recalled; the titles, authors and years were checked against the arXiv pages on 18 Dec 2026, the results were not rederived).**

| Paper | What it does with a loop |
|---|---|
| Dehghani, Gouws, Vinyals, Uszkoreit and Kaiser 2018, *Universal Transformers* ([PDF](https://arxiv.org/pdf/1807.03819)) | one transformer block applied repeatedly, with a learned rule for when each position stops |
| Bai, Kolter and Koltun 2019, *Deep Equilibrium Models* ([PDF](https://arxiv.org/pdf/1909.01377)) | the loop run "for ever": the output is the state the layer leaves alone, found by a root finder |
| Dong, Cordonnier and Loukas 2021, *Attention is not all you need: pure attention loses rank doubly exponentially with depth* ([PDF](https://arxiv.org/pdf/2103.03404)) | attention without skip connections or MLPs makes all tokens the same, very fast |
| von Oswald and others 2023, *Transformers learn in-context by gradient descent* ([PDF](https://arxiv.org/pdf/2212.07677)) | one linear attention layer can do one step of gradient descent on the examples in the context |
| Giannou, Rajput, Sohn, Lee, Lee and Papailiopoulos 2023, *Looped Transformers as Programmable Computers* ([PDF](https://arxiv.org/pdf/2301.13196)) | a fixed 13-layer transformer in a loop runs programs; the input holds the instructions and a program counter |
| Yang, Lee, Nowak and Papailiopoulos 2024, *Looped Transformers are Better at Learning Learning Algorithms* ([PDF](https://arxiv.org/pdf/2311.12424)) | a looped transformer matches a standard one at in-context data fitting with under 10% of the parameters |

## 2. Setting and notation

- A **layer** is any function from a state to a state. Lean: `Layer State`.
- A **stack** is a list of layers, run one after the other. Lean: `RUN_LAYERS`.
- A **loop** is one layer run `T` times. Lean: `RUN_LOOP layer T`, which is `layer^[T]`.
- The **parameter count** of a loop is the parameter count of its one layer. `T` is not a
  parameter: it is not trained, and it can be changed when the model is used.
- **Test-time compute** here means choosing a larger `T` at test time.
- The **slope limit** of a function is the most it can move two inputs apart, as a ratio
  (its Lipschitz constant). A curve with `S` squiggles of height `h` on a stretch of length 1
  needs a slope of at least `2 S h` (**argued**: it goes up by `h` and down by `h`, `S` times,
  over a length of 1), so the slope limit is the budget for squiggles.

**What the Lean assumes.** The theorems of Section 3 hold for functions on any set at all.
Those of Section 5 hold in any space with a distance. None of them knows what is inside the
layer, so they hold for a ReLU layer, a transformer block or anything else.

## 3. A loop and a stack

### Theorem 1 (a loop is a stack with tied weights)

> Running one layer `T` times is running a stack of `T` copies of it (**proved**; the proof
> uses none of the three axioms, see [Which theorems need no axiom](../lean-axioms.md)).

```lean
theorem loop_is_a_stack_of_copies_of_one_layer
    (layer : Layer State)
    (loop_count : ℕ) :
    let stack_of_copies : LayerStack State := List.replicate loop_count layer
    RUN_LAYERS stack_of_copies = RUN_LOOP layer loop_count := by
```

So every theorem about stacks holds for loops. Two that matter below, both already in the
repository and both **proved**: two inputs that a stack has sent to the same place stay
together (`merged_stays_merged`), and the slope limits of the layers multiply
(`steps_multiply_the_slope_limit`): a loop of a layer with slope limit `L` has slope limit
at most `L^T`.

### Theorem 2 (a stack is a loop with a step counter)

> Any stack of layers, however different from each other, is one layer run in a loop, on a
> state that also carries the number of the step (**proved**).

**Idea of the proof.** Make the state a pair: the step number and the old state. The one
layer reads the step number, runs the stack's layer of that number, and adds one to the
number. By induction along the stack the loop is always exactly where the stack is.

```lean
def ADD_STEP_COUNTER (layers : LayerStack State) : Layer (ℕ × State) :=
  fun counted_state =>
    (counted_state.1 + 1, (layers.getD counted_state.1 id) counted_state.2)

theorem a_stack_is_a_loop_with_a_step_counter
    (layers : LayerStack State)
    (input : State) :
    let looped_layer := ADD_STEP_COUNTER layers
    let loop_output  := RUN_LOOP looped_layer layers.length (0, input)
    let stack_output := RUN_LAYERS layers input
    loop_output = (layers.length, stack_output) := by
```

**Example (by hand).** The stack is "double", then "add one". On the input 3 it gives
`3 → 6 → 7`. The loop starts at `(0, 3)`. Step 0 is "double": `(1, 6)`. Step 1 is "add
one": `(2, 7)`. The loop ends on the stack's answer, with the count beside it.

This is the simplest form of the program counter of Giannou and others (**recalled**):
their looped transformer keeps a counter in the input and uses it to pick the next
instruction.

> **Key takeaway.** A loop is not weaker than a stack, and it is not cheaper either: the one
> layer of Theorem 2 holds every layer of the stack. A loop saves parameters only when the
> work really is the same step again and again.

## 4. The folding loop: squiggles from time

The tent layer is `tent(x) = 2·relu(x) − 4·relu(x − 1/2)`: two ReLU units, six numbers. It
folds the stretch from 0 to 1 in half and pulls it back to full length.

![The tent layer looped 1, 2, 3 and 4 times: 2, 4, 8 and 16 straight pieces, each panel from the same 6 parameters.](../../figures/looped-tent-folds.png)

### Theorem 3 (the tent loop doubles its squiggles every loop)

> The tent layer in a loop of `T` passes goes 0, 1, 0, 1, ... along a grid of `2^T + 1`
> points: `2^T` straight pieces from the six numbers of one layer (**proved**; this is
> `tent_layers_zigzag_on_the_grid` of [`Depth.lean`](../../../lean/SquigglyLine/Networks/Depth.lean) read as a loop).

```lean
theorem tent_loop_zigzags_on_the_grid
    (loop_count : ℕ)
    (grid_index : ℕ)
    (index_is_on_grid : grid_index ≤ 2 ^ loop_count) :
    let grid_point : ℝ := (grid_index : ℝ) / 2 ^ loop_count       -- the grid cuts [0, 1] into 2 ^ loop_count equal steps
    let loop_output := RUN_LOOP APPLY_TENT loop_count grid_point  -- the same tent layer, run loop_count times
    let zigzag_value : ℝ := if Even grid_index then 0 else 1      -- 0, 1, 0, 1, ... along the grid
    loop_output = zigzag_value :=
```

**Example (by hand).** Two loops. The grid is 0, 1/4, 1/2, 3/4, 1. One pass sends them to
0, 1/2, 1, 1/2, 0. The second pass sends those to 0, 1, 0, 1, 0: four straight pieces.

### Theorem 4 (no fixed rate of squiggles per parameter holds a loop)

> Whatever the parameter count of the looped layer, and whatever number of squiggles per
> parameter is proposed, some number of loops makes more (**proved**).

```lean
theorem tent_loop_outgrows_any_squiggles_per_parameter
    (parameter_count : ℕ)
    (squiggles_per_parameter : ℕ) :
    ∃ loop_count, squiggles_per_parameter * parameter_count < 2 ^ loop_count :=
```

Compare the table of [Squiggles per parameter](squiggles-per-parameter.md): one ReLU layer of
`K` units makes at most `K + 1` squiggles from `3K + 1` numbers (**proved** there), and an untied
stack of `T` tent layers makes `2^T` from about `6 T` numbers. The loop makes the same `2^T` from 6.

**What it costs.** The tent has slope limit 2, so the loop has slope limit at most `2^T`
(**proved**, `steps_multiply_the_slope_limit`), and it uses all of it: every straight piece
has slope `2^T` up or down (**argued**: each pass doubles the slope of every piece;
**measured** in Section 8). A mistake of size `e` in the input can become a mistake of
size `2^T e` in the output. That is the same trade as for the sine wave in
[Squiggles per parameter](squiggles-per-parameter.md): the cost has moved from the parameter
count to the precision.

**What it cannot do.** The `2^T` pieces are not free to go anywhere: they are all copies of
one fold. A loop of one fixed layer draws one curve for each `T`, not a family to fit data
with. What the loop trades for its parameters is the freedom of the pieces (**argued**).

> **Key takeaway.** In a folding loop the squiggles are paid for with time and with slope,
> not with parameters.

## 5. The shrinking loop: walking to an answer

Now take a layer that moves any two states *closer*: its slope limit is some `K` below 1.
Call `K` the **shrink factor**.

**Alone, such a loop forgets its input.** After `T` loops two different inputs are at most
`K^T` times as far apart as they started (**proved**, `steps_multiply_the_slope_limit`).
The loop draws a curve that gets flatter with every pass: fewer squiggles, in the end none.
So a shrinking loop has to be **fed the input again at every loop**: the layer takes the
input `x` and the state `z`, and the loop is `z ← layer(x, z)`. Deep equilibrium models,
and the looped transformers of Yang and others, do this (**recalled**).

The **answer** for an input is the state the layer leaves alone: `layer(x, a) = a`.

### Theorem 5 (each loop takes the same fraction off the distance to the answer)

> If the layer shrinks distances by `K`, then after `T` loops the state is within `K^T`
> times its first distance from the answer (**proved**).

**Idea of the proof.** The layer leaves the answer alone and moves the state. Their
distance after the pass is at most `K` times their distance before. Repeat `T` times.

```lean
theorem each_loop_multiplies_the_distance_to_the_answer_by_the_shrink_factor
    {layer : Layer State}
    {shrink_factor : ℝ}
    {answer : State}
    (shrink_factor_is_not_negative : 0 ≤ shrink_factor)
    (layer_shrinks :
      ∀ state other, dist (layer state) (layer other) ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (start : State)
    (loop_count : ℕ) :
    let state_after_loops := RUN_LOOP layer loop_count start
    dist state_after_loops answer ≤ shrink_factor ^ loop_count * dist start answer := by
```

**Example (by hand).** `layer(x, z) = z / 2 + x`, so `K = 1/2`, and the answer is `2x`.
With `x = 1` from `z = 0`: 0, 1, 1.5, 1.75, ... The distance to the answer 2 is
2, 1, 0.5, 0.25: halved by every loop.

That an answer exists, and only one, when the space has no holes is the Banach fixed
point theorem (**recalled**; Mathlib has it). The
theorems here take the answer as given.

### Theorem 6 (a stopping rule)

> The distance still to go is at most the size of the last step, divided by `1 − K`
> (**proved**).

**Idea of the proof.** To get from the state to the answer, go to the next state first.
That leg is the last step. From the next state the answer is at most `K` times as far as it
was from the state. So `distance ≤ step + K × distance`, and solving for the distance
gives the rule.

```lean
theorem last_step_bounds_the_distance_to_the_answer
    {layer : Layer State}
    {shrink_factor : ℝ}
    {answer : State}
    (shrink_factor_is_below_one : shrink_factor < 1)
    (layer_shrinks :
      ∀ state other, dist (layer state) (layer other) ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (state : State) :
    let last_step   := dist state (layer state)
    let still_to_go := dist state answer
    still_to_go ≤ last_step / (1 - shrink_factor) := by
```

**Example (by hand).** Same layer, at `z = 1.5`. The next state is 1.75, so the last step
is 0.25. The rule says the answer is within `0.25 / (1 − 1/2) = 0.5`. It is exactly 0.5
away.

This matters because the last step can be measured while the loop runs and the answer
cannot. It is a rule for when to stop looping that needs no test set. In the other
direction the rule is never off by more than a factor `(1 + K) / (1 − K)` (**argued**:
the step is at most `1 + K` times the distance; **measured** in Section 8).

### Theorem 7 (the answer's slope does not depend on the number of loops)

> Feed the input in at every loop. If the layer shrinks state distances by `K` and moves at
> most `M` times as far as the input moves, then the answer moves at most `M / (1 − K)`
> times as far as the input (**proved**).

```lean
theorem looped_answer_slope_is_at_most_input_slope_over_one_minus_shrink_factor
    {layer : Input → Layer State}
    {answer : Input → State}
    {shrink_factor input_slope : ℝ}
    (shrink_factor_is_below_one : shrink_factor < 1)
    (layer_shrinks :
      ∀ input state other,
        dist (layer input state) (layer input other) ≤ shrink_factor * dist state other)
    (layer_follows_the_input :
      ∀ input other_input state,
        dist (layer input state) (layer other_input state) ≤ input_slope * dist input other_input)
    (layer_keeps_the_answer : ∀ input, layer input (answer input) = answer input)
    (input other_input : Input) :
    let answer_slope := input_slope / (1 - shrink_factor)
    dist (answer input) (answer other_input) ≤ answer_slope * dist input other_input := by
```

**Example (by hand).** For `layer(x, z) = z / 2 + x`: `M = 1`, `K = 1/2`, so the answer has
slope at most 2. The answer is `2x`, with slope exactly 2.

> **Key takeaway.** A shrinking loop cannot buy squiggles without limit: however long it
> runs, the curve it settles on has slope at most `M / (1 − K)`. What more loops buy is
> closeness to that curve, a factor `K` per loop. To draw a wilder curve the layer itself
> must have `K` nearer to 1, and then every loop buys less.

## 6. Wind tunnel attention, and looped attention

### Attention in the tunnel

A fan pushes each bird on its own. Attention is different: each bird looks at the whole
flock and flies to a weighted middle of it. The weights are a softmax of scores, so they are
positive and add up to one.

Three facts, all already in the repository and all **proved**:

- **A bird never leaves the flock.** The new token is inside any dent-free region that held
  all the old ones (`attention_stays_inside_a_region_with_no_dents`).
- **Merged stays merged.** Tokens that are all the same stay the same
  (`attention_keeps_merged_tokens_merged`).
- **The flock gets tighter.** With scores at most `B` in size, two new tokens differ by at
  most `1 − exp(−2B)` times the range of the old ones
  (`one_attention_layer_shrinks_the_spread`).

**Example (by hand).** Two tokens, 0 and 1, equal scores. Each new token is the plain
average, 1/2. One pass, and the two birds are in the same place.

### Looped attention

The Lean statements about many layers of attention use one scoring rule for every layer.
That is a loop, so they are theorems about looped attention as they stand:

- after any number of loops, with any scores, every token is still inside the region it
  started in (**proved**, `attention_alone_never_spreads_the_tokens`);
- after `T` loops with scores at most `B` in size, two tokens differ by at most
  `(1 − exp(−2B))^T` times the range they started in (**proved**,
  `depth_merges_the_tokens_at_a_geometric_rate`).

So attention alone, looped, is a shrinking loop with no input fed in: by Section 5 it
forgets. The true rate is much faster than this bound. Dong, Cordonnier and Loukas show
that what is left of the differences is cubed at every layer (**recalled**), and the
notebook sees it (**measured**, Section 8).

### Theorem 8 (mixing the input back in keeps the tokens apart)

> Take a step that never moves two states apart. Keep a share `mix` of its result and add
> `1 − mix` of the input. That layer is a shrinking layer with shrink factor `mix`
> (**proved**).

```lean
theorem mixing_the_input_back_in_makes_a_shrinking_loop
    {average : Space → Space}
    {mix : ℝ}
    (mix_is_not_negative : 0 ≤ mix)
    (average_never_spreads : ∀ state other, dist (average state) (average other) ≤ dist state other)
    (input : Space)
    (state other : Space) :
    let layer : Layer Space := fun tokens => (1 - mix) • input + mix • average tokens
    dist (layer state) (layer other) ≤ mix * dist state other := by
```

With Theorems 5 to 7 this gives a looped layer that settles on an answer which still
depends on the input.

**Example (by hand).** Two tokens with inputs 0 and 1, the plain average, `mix = 1/2`. The
average of the two stays 1/2, so each token settles at `input / 2 + 1/4`: 0.25 and 0.75.
The gap is half of what it was, and it stays.

**What this does not cover.** An average with *fixed* weights never moves two states apart
(**argued**: a weighted average of differences is at most the largest difference). Attention
whose scores depend on the tokens is not such a step in general, so Theorem 8 covers
attention with a fixed pattern only. This is the same simplification as the fixed kernel
elsewhere in the book.

**Does the fold save looped attention?** A transformer block is attention, then an MLP. In
the tunnel: the flock pulls together, then the fan pushes. The tent fold doubles small
gaps. It was not enough in either case tried (**measured**, Section 8, against the
prediction). A reason (**argued**): once the tokens are close, attention multiplies a gap
`g` by about the sharpness times `g²`, and the fold multiplies it by 2. For small gaps the
first wins. Whether some other fan saves the loop is **open**. Mixing the input back in
does (Theorem 8).

### A looped head that learns

One step of gradient descent on the examples in the context is one linear attention head
(**proved**, `one_gradient_step_is_a_linear_attention_head`), and a further step is the same
head reading the errors still left (**proved**,
`further_gradient_step_is_a_head_that_reads_the_errors`). So that head in a loop is gradient
descent, one step per loop. This is the reading of von Oswald and others, and the setting of
Yang and others (**recalled**). For a squared error it is a shrinking loop (**recalled**:
with step `1 / λ_max` the shrink factor is `1 − λ_min / λ_max`), so Theorems 5 and 6 apply:
each loop at test time takes a fixed fraction off the error, and the size of the last step
says when to stop.

## 7. Test-time compute: what one more loop buys

| The looped layer | One more loop at test time buys | And costs | Marker |
|---|---|---|---|
| folds (slope limit above 1, the tent) | up to twice the squiggles | twice the slope: input errors are doubled | **proved** (Theorems 3, 4) |
| shrinks, input fed in | a factor `K` off the distance to the answer | nothing in slope: it stays under `M / (1 − K)` | **proved** (Theorems 5, 7) |
| shrinks, input not fed in | nothing: it forgets a factor `K` of the input | the differences between inputs | **proved** (`steps_multiply_the_slope_limit`) |
| averages only (attention alone) | nothing: the tokens merge | the differences between tokens | **proved** (`depth_merges_the_tokens_at_a_geometric_rate`) |
| one gradient step on the context | one more step of learning from the context | time only | **proved** that it is a gradient step; the rate **recalled** |

The table says when more loops help. They help while there is an answer to walk to, or a
fold still worth making. They do nothing, or harm, when the layer only averages.

A looped model also carries its own stopping rule (Theorem 6), which a stack does not.

Loops are one of three ways to spend more computation on a question. The other two, more
samples and more steps, are set beside them on the page
[Test-time compute](test-time-compute.md).

## 8. Measured

From [`looped_networks.ipynb`](../../../experiments/connections/looped_networks.ipynb), one seed
unless a count is given, no training. The predictions were written on 18 Dec 2026 before the
run and are copied into the notebook word for word. Ten of them could fail. **Eight held and
two failed.** Eight more lines are checks of the proved bounds above; all passed, and they
are not evidence of anything except that the code matches the theorems.

### The folding loop

![Left: straight pieces against loops on a log scale, doubling every loop up to 1024 at 10 loops. Right: the parameter count, flat at 6 for the loop and rising as 6 T for an untied stack.](../../figures/looped-tent-squiggles.png)

| Prediction | Measured | Verdict |
|---|---|---|
| the steepest slope is exactly `2^T` | it is, for `T` from 1 to 10 | held |
| squiggles per parameter pass 100 at `T = 10`; one hidden ReLU layer stays near 1/3 | 170.7 for the loop; 0.50 at width 1, 0.337 at width 64, 0.334 at width 512 for one layer | held for the loop and for widths from 64 up; "whatever its width" was too strong at width 1 |

### The shrinking loop

The layer is `tanh(W z + U x + b)` with the largest singular value of `W` set to `K`; 20
inputs.

![The distance to the answer against loops on a log scale for K = 0.5 and K = 0.9, with the proved bound K^T dashed far above and the stopping-rule estimate dotted just above the measured line.](../../figures/looped-shrinking-distance.png)

| Prediction | Measured | Verdict |
|---|---|---|
| the measured rate per loop is below `0.9 K` | 0.18 for `K = 0.5`, 0.33 for `K = 0.9` | held |
| the stopping rule overestimates by a factor between 1 and `(1 + K) / (1 − K)` | 1.45 to 2.46 (limit 3) for `K = 0.5`; 5.3 to 14.0 (limit 19) for `K = 0.9` | held |
| the answer's measured slope is under half of `M / (1 − K)` | 0.40 and 0.10 of the bound | held |

The loop is much faster than `K^T` here, because `tanh` flattens and a random state is rarely
along the worst direction of `W`. The bound is a ceiling, and the stopping rule tracks the
real distance far better than the ceiling does. (For the rate at `K = 0.5` the distances
reach exactly zero in the window, so the helper dropped those terms after the first run;
the notebook says so.)

### Looped attention

16 scalar tokens between 0 and 1, scores `β × query × key`.

![The range of 16 tokens against loops on a log scale. Plain attention falls to the floating-point floor in 4 loops; the proved bound falls slowly; with the input mixed back in the range stays near one half; attention followed by the tent collapses in 4 loops at sharpness 1 and in 6 loops at sharpness 64.](../../figures/looped-attention-range.png)

| Prediction | Measured | Verdict |
|---|---|---|
| with `β = 1` the range is below `1e-6` after 5 loops (the bound allows 0.48) | 0.93, 0.10, 1.4e-4, 3.9e-13, then the floor | held |
| the collapse is faster than geometric, with a slope between 2.5 and 3.5 of log range against log range one loop earlier | the ratios fall at every loop (0.11, 1.4e-3, 2.8e-9), but the window set for the fit left one pair of points | **failed** by its own rule |
| with the input mixed back in (half and half) the range settles between 0.45 and 0.75 of the first | 0.507 | held |
| attention then the tent fold: collapses at `β = 1`, stays above 0.1 at `β = 64` | `β = 1` collapsed in 4 loops; `β = 64` collapsed in 6 loops, and in 20 of 20 other token sets | **failed** for `β = 64` |

On the first failure: the notebook also prints, as a control and not as a verdict, the same
slope pooled over 200 other token sets (261 points): 2.98. That agrees with the cubic rate of
Dong, Cordonnier and Loukas, but the prediction as written did not hold and is reported so.
On the second: the fold did not save the loop. See "Does the fold save looped attention?" in
Section 6.

### A looped gradient-step head

In-context linear regression without noise, 20 examples in 5 dimensions; `K = 0.868`.

![The error of the looped gradient-step head against loops on a log scale, falling in a straight line below the proved bound, with a vertical line at loop 75 where the stopping rule first says the error is within one millionth.](../../figures/looped-gradient-head.png)

| Prediction | Measured | Verdict |
|---|---|---|
| every extra loop up to 200 lowers the error, and the loops needed for `1e-6` are within a factor 2 of `log(1e-6) / log(K)` | it falls at all 200 loops; 75 loops against 97.5 | held |

The stopping rule said "within `1e-6`" at loop 75, where the true error was `9.7e-7`. For
this layer the rule is nearly exact, because after a few loops the error lies along the
weakest direction, where the step is exactly `1 − K` times the error (**argued**).

## Key takeaways

- A loop is a stack with tied weights, and any stack is a loop with a step counter. The loop
  saves parameters only when the work is one step repeated.
- **Folding:** `2^T` squiggles from six numbers. No fixed number of squiggles per parameter
  holds. The price is slope `2^T`.
- **Shrinking:** each loop takes a factor `K` off the distance to the answer; the last step
  says how far there is to go; the answer's slope is at most `M / (1 − K)` however long the
  loop runs.
- **Averaging:** attention alone in a loop merges the tokens. Mixing the input back in keeps
  them apart.

## What is not shown

- Nothing here is about *training* a looped model. Whether a trained looped transformer's
  layer shrinks or folds is not measured.
- Theorems 5 to 7 take the answer as given. Its existence is the Banach fixed point theorem,
  which is in Mathlib and is not restated here.
- Theorem 8 is for a step that never spreads two states. Attention with scores that depend
  on the tokens is not covered.
- No fold was found that keeps looped attention from merging the tokens: the tent did not, at
  two sharpness values. Whether another one does is open.
- The per-position stopping rule of the Universal Transformer is learned. The rule of
  Theorem 6 is not that rule; it is the one that follows from the shrink factor.
- The cubic rate of Dong, Cordonnier and Loukas is recalled and measured, not proved here.

## Run it yourself

```bash
cd lean && lake build SquigglyLine.Connections.LoopedNetworks
jupyter nbconvert --to notebook --execute --inplace experiments/connections/looped_networks.ipynb
```
