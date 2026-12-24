# Looped transformers, as the wind tunnel in a loop

**Proofs:** [`LoopedNetworks.lean`](LoopedNetworks.lean) and [`LoopedAttention.lean`](LoopedAttention.lean), with [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`Amplification.lean`](../../connection-to-double-descent/amplification/Amplification.lean), [`Attention.lean`](../../fundamentals-attention/attention/Attention.lean) and [`AttentionRate.lean`](../../fundamentals-attention/attention/AttentionRate.lean).
**Experiments:** [`looped_networks.ipynb`](looped_networks.ipynb), [`looped_retained_outputs.ipynb`](looped_retained_outputs.ipynb), [`looped_trained_model.ipynb`](looped_trained_model.ipynb).

> **Why it matters.** A layer used again and again spends time instead of parameters. This page asks
> what squiggliness that buys and what it costs in slope.
>
> **Where it fits.** The Parameters claim with the number of loops as the dial. [Test-time compute:
> three ways to spend more on one question](../test-time-compute/README.md) continues it.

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

**Prerequisites.** The wind tunnel picture (birds, fans) is in
[The wind tunnel, in plain words](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md). *Slope limit*
(the Lipschitz constant) and *squiggle* each have a picture in
[Preliminaries](../../front-and-back-matter/preliminaries/README.md). Attention as a weighted average is
the chapter [Attention](../../fundamentals-attention/attention/README.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. One fan, flown through many times

In the wind tunnel a batch of data points is a flock of birds, and a layer is a fan that
moves every bird: a linear map, then a ReLU. A deep network is a row of different fans.

A **looped** network has one fan. The birds fly through it, come round, and fly through
it again, `T` times. Nothing about the fan changes between passes.

![Left: a stack, three differently coloured fans in a row, with three sets of weights. Right: a loop, one fan whose output is led back to its input T times, with one set of weights and T chosen at test time; a dashed arrow feeds the input in again at every loop.](looped-wind-tunnel.png)

**The papers (recollected; the titles, authors and years were checked against the arXiv pages on 18 Dec 2026, the results were not rederived; the last three rows were added the same day, with the claim taken from the abstract).**

| Paper | What it does with a loop |
|---|---|
| Dehghani, Gouws, Vinyals, Uszkoreit and Kaiser 2018, *Universal Transformers* [@dehghani2018universal] ([PDF](https://arxiv.org/pdf/1807.03819)) | one transformer block applied repeatedly, with a learned rule for when each position stops |
| Bai, Kolter and Koltun 2019, *Deep Equilibrium Models* [@bai2019deep] ([PDF](https://arxiv.org/pdf/1909.01377)) | the loop run "for ever": the output is the state the layer leaves alone, found by a root finder |
| Dong, Cordonnier and Loukas 2021, *Attention is not all you need: pure attention loses rank doubly exponentially with depth* [@dong2021attention] ([PDF](https://arxiv.org/pdf/2103.03404)) | attention without skip connections or MLPs makes all tokens the same, very fast |
| von Oswald and others 2023, *Transformers learn in-context by gradient descent* [@vonoswald2023transformers] ([PDF](https://arxiv.org/pdf/2212.07677)) | one linear attention layer can do one step of gradient descent on the examples in the context |
| Giannou, Rajput, Sohn, Lee, Lee and Papailiopoulos 2023, *Looped Transformers as Programmable Computers* [@giannou2023looped] ([PDF](https://arxiv.org/pdf/2301.13196)) | a fixed 13-layer transformer in a loop runs programs; the input holds the instructions and a program counter |
| Yang, Lee, Nowak and Papailiopoulos 2024, *Looped Transformers are Better at Learning Learning Algorithms* [@yang2024looped] ([PDF](https://arxiv.org/pdf/2311.12424)) | a looped transformer matches a standard one at in-context data fitting with under 10% of the parameters |
| Fan, Du, Ramchandran and Lee 2024, *Looped Transformers for Length Generalization* [@fan2024looped] ([PDF](https://arxiv.org/pdf/2409.15647)) | a looped transformer with an adaptive number of steps handles input lengths it was not trained on, for tasks with a known iterative solution |
| Saunshi, Dikkala, Li, Kumar and Reddi 2025, *Reasoning with Latent Thoughts: On the Power of Looped Transformers* [@saunshi2025reasoning] ([PDF](https://arxiv.org/pdf/2502.17416)) | a `k`-layer transformer looped `L` times nearly matches a `kL`-layer one on reasoning problems that have an iterative solution: depth, not parameters, is what such problems need |
| Geiping, McLeish, Jain, Kirchenbauer, Singh, Bartoldson, Kailkhura, Bhatele and Goldstein 2025, *Scaling up Test-Time Compute with Latent Reasoning: A Recurrent Depth Approach* [@geiping2025scaling] ([PDF](https://arxiv.org/pdf/2502.05171)) | a language model whose recurrent block is iterated more times at test time, up to the compute of a much larger model, with no extra training data for the reasoning |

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
> uses none of the three axioms, see [Which theorems need no axiom](../../reading-the-proofs/lean-axioms/README.md)).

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

**Idea of the proof.** By induction on the number of copies: a stack of `T + 1` copies runs one copy and then a stack of `T`, which is what a loop of `T + 1` passes does.

**The picture** is the diagram of [Section 1](#1-one-fan-flown-through-many-times): a loop is the row of fans with every fan the same.

> **Key takeaway.** Whatever is proved of every stack is proved of every loop.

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

**The picture** is the diagram of [Section 1](#1-one-fan-flown-through-many-times): the one fan of the loop holds all the fans of the stack and reads the counter to choose.

This is the simplest form of the program counter of Giannou and others (**recollected**: [@giannou2023looped]):
their looped transformer keeps a counter in the input and uses it to pick the next
instruction.

> **Key takeaway.** A loop is not weaker than a stack, and it is not cheaper either: the one
> layer of Theorem 2 holds every layer of the stack. A loop saves parameters only when the
> work really is the same step again and again.

## 4. The folding loop: squiggles from time

The tent layer is `tent(x) = 2·relu(x) − 4·relu(x − 1/2)`: two ReLU units, six numbers. It
folds the stretch from 0 to 1 in half and pulls it back to full length.

![The tent layer looped 1, 2, 3 and 4 times: 2, 4, 8 and 16 straight pieces, each panel from the same 6 parameters.](looped-tent-folds.png)

### Theorem 3 (the tent loop doubles its squiggles every loop)

> The tent layer in a loop of `T` passes goes 0, 1, 0, 1, ... along a grid of `2^T + 1`
> points: `2^T` straight pieces from the six numbers of one layer (**proved**; this is
> `tent_layers_zigzag_on_the_grid` of [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean) read as a loop).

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

**Idea of the proof.** One pass of the tent sends the grid of step `1 / 2^T` to the grid of step `1 / 2^(T−1)`, folded back on itself. After `T` passes the grid is down to 0 and 1, taken in turn.

**The picture** is the four panels of looped tents above.

> **Key takeaway.** Each pass of a fold doubles the number of straight pieces and adds no parameter.

### Theorem 4 (no fixed rate of squiggles per parameter holds a loop)

> Whatever the parameter count of the looped layer, and whatever number of squiggles per
> parameter is proposed, some number of loops makes more (**proved**).

```lean
theorem tent_loop_outgrows_any_squiggles_per_parameter
    (parameter_count : ℕ)
    (squiggles_per_parameter : ℕ) :
    ∃ loop_count, squiggles_per_parameter * parameter_count < 2 ^ loop_count :=
```

**Idea of the proof.** `2^T` passes any number once `T` is large enough, and the right side does not depend on `T`.

**The picture** is the pair of panels [under the folding loop in Section 8](#the-folding-loop): pieces against loops on a log scale, beside a flat parameter count (**measured**).

> **Key takeaway.** Squiggles per parameter is not a limit on a looped model.

Compare the table of [Squiggles per parameter](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md): one ReLU layer of
`K` units makes at most `K + 1` squiggles from `3K + 1` numbers (**proved** there), and an untied
stack of `T` tent layers makes `2^T` from about `6 T` numbers. The loop makes the same `2^T` from 6.

**What it costs.** The tent has slope limit 2, so the loop has slope limit at most `2^T`
(**proved**, `steps_multiply_the_slope_limit`), and it uses all of it: every straight piece
has slope `2^T` up or down (**argued**: each pass doubles the slope of every piece;
**measured** in Section 8). A mistake of size `e` in the input can become a mistake of
size `2^T e` in the output. That is the same trade as for the sine wave in
[Squiggles per parameter](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md): the cost has moved from the parameter
count to the precision.

**What it cannot do.** The `2^T` pieces are not free to go anywhere: they are all copies of
one fold. A loop of one fixed layer draws one curve for each `T`, not a family to fit data
with. What the loop trades for its parameters is the freedom of the pieces (**argued**).

### The loop as an instance of the theorem for any function

`RUN_LOOP layer T` is `layer^[T]`, so a loop of the tent layer is the tent stack of the chapter
[Folds](../../connection-to-the-wind-tunnel/folds/README.md), and the theorems of that chapter hold for it. On the unit interval, `T` loops are the
tent wave squeezed by `2^(T−1)`. The tent wave with a random shift meets the three conditions of
[the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
(`the_tent_wave_meets_the_conditions_of_the_theorem`), and the loop with its chosen weights is the draw with shift zero.

```lean
/-- **A small shift of the input lets the tent loop fit any target.** For any
target with values in the unit interval, each input of the unit interval can be
moved by at most `1 / 2 ^ loop_count`, staying in the unit interval, to a place
where `loop_count` runs of the tent layer give the target's value. This is
claim 4 for the loop itself: one more loop halves the shift. -/
theorem the_tent_loop_fits_any_target_after_a_small_warp
    (loop_count : ℕ)
    (target : Model ℝ)
    (target_stays_in_unit : ∀ input, target input ∈ Set.Icc (0 : ℝ) 1) :
    let unit_interval := Set.Icc (0 : ℝ) 1
    let max_shift : ℝ := 1 / 2 ^ loop_count  -- halves with every loop
    ∃ warp : ℝ → ℝ, ∀ input ∈ unit_interval,
      let stays_in_unit := warp input ∈ unit_interval
      let moves_a_little := |input - warp input| ≤ max_shift
      let hits_the_target := RUN_LOOP APPLY_TENT loop_count (warp input)
          = target input
      stays_in_unit ∧ moves_a_little ∧ hits_the_target :=
```

*Read aloud:* for any target with values from 0 to 1, each input of the unit interval can be moved by at
most `1 / 2^T`, staying in the interval, to a place where `T` loops give the target's value.

```lean
/-- **The tent loop is a draw of the squeezed tent wave.** On the unit
interval, `loop_count + 1` runs of the tent layer are the random tent wave
with shift zero, squeezed by `2 ^ loop_count`. -/
theorem the_tent_loop_is_a_draw_of_the_squeezed_tent_wave
    (loop_count : ℕ)
    {input : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1) :
    let loop_output := RUN_LOOP APPLY_TENT (loop_count + 1) input
    let squeeze_factor : ℝ := 2 ^ loop_count  -- each loop doubles the frequency
    let no_shift : AddCircle (1 : ℝ) := ((0 : ℝ) : AddCircle (1 : ℝ))
    let squeezed_tent_wave :=
      (MAKE_RANDOM_TENT_WAVE.compress squeeze_factor).eval no_shift
    loop_output = squeezed_tent_wave input :=
```

*Read aloud:* on the unit interval, `loop_count + 1` runs of the tent layer are the random tent wave with
shift zero, squeezed by `2 ^ loop_count`.

**Why it is true.** Each pass folds the interval once more, which is one more squeeze by two of the same
wave. A wave that passes every value within `1 / 2^T` of any input needs no larger warp to hit a target.

**Rests on** `tent_layers_are_the_tent_wave_squeezed` and `tent_layers_fit_any_target_after_a_small_warp`
of the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md); for the distance,
`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`.

**In plain words.** The tent loop is the tent wave at a higher frequency, so what is proved of the wave holds for the loop.

**Flat is a statement about the random tent wave.** The average loss is the same at every squeeze when the
shift is drawn at random. It is not a statement about the one loop with shift zero, whose loss can move with `T`.

> **Key takeaway.** Each loop halves the distance and the warp; the flat loss belongs to the random shift.

![Three panels against the number of loops, 1 to 10. Left: the largest and average nearest distance halve with each loop under the bound 1 over 2 to the T, while the average vertical error stays near 0.33. Middle: the largest warp needed sits just under 1 over 2 to the T. Right: the average loss of the random tent wave is the same at every loop count, while the loss of the one loop with shift zero moves between 0.15 and 0.24.](looped-tent-as-an-instance.png)

**Measured** (a section of [`looped_networks.ipynb`](looped_networks.ipynb), run by itself, seed 41;
predictions in [`PREDICTIONS-looped-transformers-instances.md`](PREDICTIONS-looped-transformers-instances.md), all held):

- The gap between `T` loops and the wave squeezed by `2^(T−1)` was 0 for `T` from 1 to 10. Control: squeezed
  by `2^T`, one too many, the largest gap was 1.
- With 500 data points the largest nearest distance stayed under `1 / 2^T` (0.00093 at 10 loops).
- With 2000 random targets the largest warp was 0.97 to 0.99 of `1 / 2^T`, so half that bound is broken.
- On inputs from 0 to 0.1, the loss averaged over 2000 shifts was 0.164 at every `T` (the expected value
  over all data is 1/6). Control: the one loop with shift zero ran from 0.145 to 0.243.

### Keeping every loop's output

So far the loop is read once, after its last pass. A readout can also keep the output of
every pass and take a weighted sum of them, as a network with a skip connection from every
layer to the output does (**recollected**).

![A diagram drawn by the notebook looped_retained_outputs.ipynb. Left: the input goes through the same tent layer four times, and an arrow from each pass goes down to one readout, with weights 1/4, 1/16, 1/64 and 1/256. Right, from its numbers: the parabola x(1 - x) and the readouts after 1, 2 and 3 loops, which are straight-line pieces under it.](looped-retained-readout-diagram.png)

```python
def tent(x):                               # one layer, 6 numbers
    return 2 * torch.relu(x) - 4 * torch.relu(x - 0.5)

def looped_readout(x, weights):            # weights: [T]
    total = torch.zeros_like(x)
    for t in range(len(weights)):
        x = tent(x)                        # the same layer again
        total = total + weights[t] * x     # keep this loop's output
    return total
```

The output after loop `t` is a triangle wave with `2^(t−1)` teeth. So the readout is a sum
of waves whose frequency doubles from one to the next. The author's question (18 Dec 2026):
is that a full Fourier series, and does it need the `1/k` scale of the wave models? Three
theorems answer it. The first rests on the other results of this part, so it comes first.

#### Theorem 9 (the retained loops draw the parabola)

> Keep the output of every loop of the tent layer and add them with the weights
> `1/4, 1/16, 1/64, …`. For every input between 0 and 1 the sum is below the parabola
> `x (1 − x)` by at most `1 / 4^(T + 1)` after `T` loops, and never above it (**proved**;
> the construction is Yarotsky's, 2017, **recollected**: [@yarotsky2017error]).

```lean
theorem retained_tent_loops_fit_the_parabola_within_one_over_four_to_the_loops_plus_one
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1)
    (loop_count : ℕ) :
    let weights : ℕ → ℝ := fun loop => 1 / 4 ^ (loop + 1)  -- one over the square of the frequency 2 ^ (loop + 1)
    let readout := READ_RETAINED_TENT_LOOPS weights loop_count input
    let miss := input * (1 - input) - readout
    0 ≤ miss ∧ miss ≤ 1 / 4 ^ (loop_count + 1) := by
```

The weight `1 / 4^t` is one over the square of `2^t`, and `2^t` is the frequency of loop
`t` up to a factor of 2. So the scale is not `1/k` here but `1/k²`, and it is not a trick:
it is the parabola's own series. Nothing in the readout is trained. The six numbers of the
layer and the number of loops are all there is, and each loop divides the miss by 4.

**Idea of the proof.** One fold of the parabola gives it back at a quarter of the height,
on top of a quarter of the tent:
`x (1 − x) = tent(x) / 4 + tent(x) (1 − tent(x)) / 4`
(`parabola_is_a_quarter_of_the_tent_plus_a_quarter_of_the_parabola_of_the_tent`; check it
left of the fold, where `tent(x) = 2x`, and right of it, where `tent(x) = 2 − 2x`). Use it
again on the parabola of `tent(x)`, and again. After `T` uses what is left is the parabola
of the last output over `4^T`
(`retained_tent_loops_with_weights_one_over_four_to_the_loop_leave_the_parabola_of_the_last_output`),
and a parabola of a number between 0 and 1 is between 0 and 1/4.

**Example (by hand).** `x = 1/4`. The parabola is `1/4 × 3/4` = 0.1875. The loop gives
1/2, then 1, then 0. The sum is `(1/2)/4 + 1/16 + 0` = 0.1875: exact after two loops.
`x = 1/3`. The parabola is 2/9 = 0.2222. The loop gives 2/3 every time. After two loops
the sum is `(2/3) × (1/4 + 1/16)` = 0.2083, a miss of 0.0139, under the bound
`1/64` = 0.0156.

**The picture** is the right panel of the diagram above, and the largest miss against the number of loops is [drawn in Section 8](#keeping-every-loops-output-measured).

> **Key takeaway.** Keeping every loop's output turns a fold into a smooth curve, at a factor 4 of accuracy per loop.

#### Theorem 10 (the retained outputs are not a full series of waves)

> After one loop or more, the tent loop gives the same output at `x` and at `1 − x`. So
> does every readout of the retained outputs, whatever its weights. At `x` or at `1 − x`
> it misses a target by at least half of how much the target differs between the two
> (**proved**).

```lean
theorem readout_of_retained_tent_loops_misses_a_target_by_half_its_mirror_gap
    (target : ℝ → ℝ)
    (weights : ℕ → ℝ)
    (offset : ℝ)
    (loop_count : ℕ)
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1) :
    let readout : ℝ → ℝ := fun at_input =>
      offset + READ_RETAINED_TENT_LOOPS weights loop_count at_input
    let mirror_gap := |target input - target (1 - input)|
    let miss_here := |readout input - target input|
    let miss_at_the_mirror := |readout (1 - input) - target (1 - input)|
    mirror_gap / 2 ≤ max miss_here miss_at_the_mirror := by
```

**Idea of the proof.** The first fold puts `x` and `1 − x` in the same place
(`tent_is_the_same_at_mirrored_inputs`), and nothing after it can tell them apart
(`readout_of_retained_tent_loops_is_the_same_at_mirrored_inputs`). A number that is the
same at both inputs cannot be near two targets that are far apart.

A Fourier series has a sine and a cosine at **every** whole frequency. The retained
outputs fall short of it in three ways:

- **One phase.** Every wave has its peak in the same place. Theorem 10 is that statement.
  A target like `sin(2πx)`, which is opposite at `x` and `1 − x`, is out of reach.
- **One wave per octave.** The frequencies are 1, 2, 4, 8, …. A triangle wave of frequency
  `k` also contains the odd multiples `3k, 5k, …`, each at a fixed share, so every whole
  frequency appears in exactly one loop's output, but tied to that loop's first frequency.
  A wave of frequency 3 cannot be picked out (**argued**; **measured** in Section 8).
- **Too few numbers.** The last output has `2^T` straight pieces, and a full series up to
  that frequency has about `2^T` numbers. The readout has `T` (**argued**, a count).

**The picture** is the bars of [what the retained outputs reach](#keeping-every-loops-output-measured): the frequency 3 wave and the tilted wave are left unexplained (**measured**).

> **Key takeaway.** A readout of the loops cannot tell `x` from `1 − x`; no weights repair that.

#### Theorem 11 (a scale changes nothing while the fit is free)

> Multiply the output of each loop by any number that is not zero. Every readout of the
> plain outputs is a readout of the scaled ones, with each weight divided by its loop's
> scale (**proved**).

```lean
theorem scaling_the_retained_outputs_does_not_change_what_a_readout_can_reach
    (weights scales : ℕ → ℝ)
    (no_scale_is_zero : ∀ loop, scales loop ≠ 0)
    (loop_count : ℕ)
    (input : ℝ) :
    let rescaled_weights : ℕ → ℝ := fun loop => weights loop / scales loop
    ∑ loop ∈ Finset.range loop_count,
        rescaled_weights loop
            * (scales loop * RUN_LOOP APPLY_TENT (loop + 1) input)
      = READ_RETAINED_TENT_LOOPS weights loop_count input := by
```

So "with the `1/k` scale against without" can differ only where the size of the weights
matters: in the smallest-weights fit past the wall, or under a penalty on the weights.
Below the wall the two fits are the same fit.

**Idea of the proof.** The weight of loop `t` times its output equals the weight divided by the scale, times the scaled output; summing changes nothing.

**The picture** is the curve of [test error against the loop count](#keeping-every-loops-output-measured): the three scales lie on one line below the wall and part above it (**measured**).

> **Key takeaway.** A scale on the features matters only once there is more than one fit to choose from.

**Does the doubling of squiggles mean a double descent against the loop count?** Not by
itself (**argued**; **measured** in Section 8). A double descent needs a model that can
just fit its training labels at some size and has many ways to fit them beyond it
(the chapter [Double descent](../../connection-to-double-descent/double-descent/README.md)). Three cases:

- **The last output alone.** It has `2^T` pieces, but its readout has two numbers. It
  cannot fit 20 noisy labels at any `T`, so there is no wall and no peak.
- **Every output kept, with a trained readout.** The readout has one number per loop, so
  it can fit `n` labels from about `T = n` on. There is a wall there, and a peak.
- **The layer itself trained, one model per loop count.** The parameter count does not
  grow with `T`. Whether such a model can fit noise by tuning its few numbers very finely,
  as a sine with a free frequency can, is **open**; Section 8 has one small run.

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
and the looped transformers of Yang and others, do this (**recollected**: [@yang2024looped]).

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
      ∀ state other, dist (layer state) (layer other)
          ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (start : State)
    (loop_count : ℕ) :
    let state_after_loops := RUN_LOOP layer loop_count start
    dist state_after_loops answer
        ≤ shrink_factor ^ loop_count * dist start answer := by
```

**Example (by hand).** `layer(x, z) = z / 2 + x`, so `K = 1/2`, and the answer is `2x`.
With `x = 1` from `z = 0`: 0, 1, 1.5, 1.75, ... The distance to the answer 2 is
2, 1, 0.5, 0.25: halved by every loop.

**The picture** is the measured distance against loops [in Section 8](#the-shrinking-loop), under the line `K^T`.

> **Key takeaway.** A shrinking loop gains the same number of digits with every pass.

That an answer exists, and only one, when the space has no holes is the Banach fixed
point theorem (**recollected**; Mathlib has it). The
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
      ∀ state other, dist (layer state) (layer other)
          ≤ shrink_factor * dist state other)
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

**The picture** is the dotted line of the same figure [in Section 8](#the-shrinking-loop): the rule sits just above the true distance.

> **Key takeaway.** Stop when the step is small: the step bounds what is left.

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
        dist (layer input state) (layer input other)
            ≤ shrink_factor * dist state other)
    (layer_follows_the_input :
      ∀ input other_input state,
        dist (layer input state) (layer other_input state)
            ≤ input_slope * dist input other_input)
    (layer_keeps_the_answer : ∀ input, layer input (answer input)
        = answer input)
    (input other_input : Input) :
    let answer_slope := input_slope / (1 - shrink_factor)
    dist (answer input) (answer other_input)
        ≤ answer_slope * dist input other_input := by
```

**Idea of the proof.** Two answers are apart by at most what the two inputs move the layer, `M` times the input gap, plus what the layer lets through of the answers' own gap, `K` times it. Solve for the gap.

![The answer of the loop z to 0.7 sin z + x against the input, with the state after 1, 2 and 4 loops. All stay within the dashed line of slope M / (1 - K) through zero.](looped-answer-slope.png)

*The answer of `layer(x, z) = 0.7 sin z + x`, drawn by the notebook. Its slope is at most the proved limit `M / (1 − K)`, and meets it only at zero (a check of the theorem).*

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
that what is left of the differences is cubed at every layer (**recollected**: [@dong2021attention]), and the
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
    (average_never_spreads : ∀ state other, dist (average state) (average other)
        ≤ dist state other)
    (input : Space)
    (state other : Space) :
    let layer : Layer Space :=
        fun tokens => (1 - mix) • input + mix • average tokens
    dist (layer state) (layer other) ≤ mix * dist state other := by
```

**Idea of the proof.** The input cancels in the difference of two states; what is left is `mix` times a step that never spreads.

**The picture** is the orange curve of [looped attention in Section 8](#looped-attention): with the input mixed back in the range of the tokens stays near one half (**measured**).

> **Key takeaway.** A skip from the input is enough to stop an averaging loop from forgetting.

With Theorems 5 to 7 this gives a looped layer that settles on an answer which still
depends on the input.

**Example (by hand).** Two tokens with inputs 0 and 1, the plain average, `mix = 1/2`. The
average of the two stays 1/2, so each token settles at `input / 2 + 1/4`: 0.25 and 0.75.
The gap is half of what it was, and it stays.

**What this does not cover.** An average with *fixed* weights never moves two states apart
(**argued**: a weighted average of differences is at most the largest difference). Attention
whose scores depend on the tokens is not such a step in general, so Theorem 8 covers
attention with a fixed pattern only. Theorem 9 is for scores that depend on the tokens.

### Theorem 9 (scores that depend on the tokens)

Tokens are numbers no larger than `R` in size, and token `i` scores token `j` by `β × tᵢ × tⱼ`.

> With a share `mix` of the attention kept and `1 − mix` of the input added, two states move at
> most `mix × (1 + 2βR²)` times as far apart, measured by the largest token difference
> (**proved**). So the layer shrinks while `mix × (1 + 2βR²) < 1`.

```lean
theorem mixed_attention_with_token_scores_moves_states_at_most_the_factor_times_apart
    {sharpness size mix gap : ℝ}
    (sharpness_is_not_negative : 0 ≤ sharpness)
    (mix_is_not_negative : 0 ≤ mix)
    (input tokens other : Tokens → ℝ)
    (tokens_are_small : ∀ j, |tokens j| ≤ size)
    (others_are_small : ∀ j, |other j| ≤ size)
    (tokens_are_close : ∀ j, |tokens j - other j| ≤ gap)
    (i : Tokens) :
    let layer := fun (state : Tokens → ℝ) (i : Tokens) =>
      (1 - mix) * input i + mix * ATTEND_BY_THE_TOKENS sharpness state i
    let factor := mix * (1 + 2 * sharpness * size ^ 2)
    |layer tokens i - layer other i| ≤ factor * gap := by
```

**Idea of the proof.** A new token changes for two reasons. The old weights applied to the
changed tokens move it by at most the largest token change `g`. The changed weights applied to
the new tokens move it by at most `R` times the summed change of the weights, and a softmax
changes, summed, by at most the largest change of a score
(`softmax_weights_change_by_at_most_the_largest_change_of_a_score`), here `2βRg`.

**Example (by hand).** Tokens between −1 and 1 and `β = 1/2`: the factor is `2 mix`, so any
share below one half gives a shrinking loop.

**Some bound is needed** (**proved**). Two tokens `(−1, 1)` and `(−2, 2)` differ by 1 at each
place. With `β = log 2` and three quarters of the attention kept, the outputs differ by more
than 1:

```lean
theorem mixed_attention_with_token_scores_can_spread_two_states
    (input : Fin 2 → ℝ) :
    let tokens : Fin 2 → ℝ := ![-1, 1]
    let other  : Fin 2 → ℝ := ![-2, 2]
    let layer  := fun (state : Fin 2 → ℝ) (i : Fin 2) =>
      (1 - 3 / 4) * input i + 3 / 4 * ATTEND_BY_THE_TOKENS (Real.log 2) state i
    (∀ j, |tokens j - other j| = 1) ∧ 1 < |layer tokens 1 - layer other 1| := by
```

The bound of Theorem 9 is sufficient; how close it is to the sharpest one is not settled.

![Largest ratio of distance after to distance before over 4000 random pairs of states, against the share of attention kept, for two sharpness values, under the proved factor mix times (1 + 2 beta R squared). The measured curves stay well below the factor.](looped-token-score-factor.png)

*4000 random pairs of 8 tokens in `[−1, 1]` for each sharpness, drawn by the notebook. The measured ratio is under the proved factor at every share (a check of the theorem) and well below it, so the factor is not shown to be sharp.*

> **Key takeaway.** With token-dependent scores, a small enough share of attention makes the loop shrink; how small depends on sharpness times token size squared.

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
Yang and others (**recollected**: [@yang2024looped]). For a squared error it is a shrinking loop (**recollected**:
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
| one gradient step on the context | one more step of learning from the context | time only | **proved** that it is a gradient step; the rate **recollected** |

The table says when more loops help. They help while there is an answer to walk to, or a
fold still worth making. They do nothing, or harm, when the layer only averages.

A looped model also carries its own stopping rule (Theorem 6), which a stack does not.

Loops are one of three ways to spend more computation on a question. The other two, more
samples and more steps, are set beside them on the page
[Test-time compute](../test-time-compute/README.md).

## 8. Measured

From [`looped_networks.ipynb`](looped_networks.ipynb), one seed
unless a count is given, no training. The predictions were written on 18 Dec 2026 before the
run and are copied into the notebook word for word. Ten of them could fail. **Eight held and
two failed.** Eight more lines are checks of the proved bounds above; all passed, and they
are not evidence of anything except that the code matches the theorems.

### The folding loop

![Left: straight pieces against loops on a log scale, doubling every loop up to 1024 at 10 loops. Right: the parameter count, flat at 6 for the loop and rising as 6 T for an untied stack.](looped-tent-squiggles.png)

| Prediction | Measured | Verdict |
|---|---|---|
| the steepest slope is exactly `2^T` | it is, for `T` from 1 to 10 | held |
| squiggles per parameter pass 100 at `T = 10`; one hidden ReLU layer stays near 1/3 | 170.7 for the loop; 0.50 at width 1, 0.337 at width 64, 0.334 at width 512 for one layer | held for the loop and for widths from 64 up; "whatever its width" was too strong at width 1 |

### Keeping every loop's output, measured

From [`looped_retained_outputs.ipynb`](looped_retained_outputs.ipynb).
The predictions were written and committed on 18 Dec 2026 before the notebook existed
([the prediction file](PREDICTIONS-looped-retained-outputs.md)).
**All 12 predictions held**, and the 5 checks of proved statements passed. A second reader
recomputed the numbers of the first three parts with a separate script and seed and got the
same ones (the peak 0.69 over 150 draws against 0.74 over 300). The tent loop is run exactly,
on whole numbers below `2^256`: in floats every input reaches 0 after about 60 loops.

**The parabola** (Theorem 9). The largest miss over 1000 inputs is the proved bound
`1 / 4^(T + 1)` to four digits at every `T` up to 10, and the miss is never negative
(**measured**; a check that can fail only on a bug).

![The largest miss of the parabola against the number of loops, on a log scale: a straight line from 0.25 at no loops to 2e-10 at 15 loops, on top of the proved bound.](looped-retained-parabola.png)

**What the retained outputs reach** (Theorem 10). The share of a target that the best
readout of 12 retained outputs, a constant and `x` leaves unexplained (**measured**):

| target | share not explained | predicted |
|---|---|---|
| parabola `x (1 − x)` | 4 in a million billion | below a billionth (a check) |
| wave `0.5 cos(2πx)`, frequency 1, same at `x` and `1 − x` | 0.014 | 0.005 to 0.025, held |
| wave `0.5 cos(6πx)`, frequency 3, same at `x` and `1 − x` | 0.988 | at least 0.95, held |
| tilted wave `0.5 sin(2πx)`, opposite at `x` and `1 − x` | 0.392, the same at 4, 8 and 12 loops | 0.35 to 0.43, held |
| tilted wave, with a second loop started at `x + 1/3` | 0.033 | below 0.10, held |

![Bars of the share not explained for the five rows of the table.](looped-retained-what-it-reaches.png)

So the retained outputs are **not a full Fourier series**. They miss the frequency between
the octaves almost completely, and the opposite phase completely: what is explained of the
tilted wave is the straight line `x` alone (`1 − 6/π²` = 0.392 left). A second loop started
at a shifted input supplies the other phase. That row is a check of what is missing, not a
method.

**Double descent against the loop count.** 20 training inputs, labels `0.5 cos(2πx)` plus
noise of size 0.1, the median test error of 300 draws (**measured**). Predicting the mean
has error 0.125.

![Median test error against the number of loops, log scale. Last output only: flat just above 0.125 from 2 loops on. The three retained readouts: one curve rising from 0.003 at 1 loop to a peak of 0.74 at 18 loops, where the readout has 20 numbers. Past the peak they part: height 1 falls to 0.08 and creeps back to 0.11, height 1/t keeps falling to 0.017, height 1/2^t stays at 0.26.](looped-retained-double-descent.png)

| loops `T` | last output only | retained, height 1 | retained, height `1/t` | retained, height `1/2^t` |
|---|---|---|---|---|
| 1 | 0.0027 | 0.0035 | 0.0035 | 0.0035 |
| 10 | 0.136 | 0.019 | 0.019 | 0.019 |
| 18 (the wall) | 0.136 | 0.74 | 0.74 | 0.74 |
| 30 | 0.136 | 0.078 | 0.031 | 0.26 |
| 100 | 0.136 | 0.110 | 0.017 | 0.26 |

- **The last output alone has no double descent.** From 2 loops on it predicts the mean
  (prediction P3a, **held**). Its `2^T` squiggles come with two numbers to train, so there
  is no wall.
- **The retained outputs have one,** at `T + 2 = n`: the error at 18 loops is 39 times the
  error at 10 loops and 6.7 times the error at 100 (P3b, **held**).
- **With against without the scale.** Below the wall the three heights are the same fit to
  14 digits (Theorem 11; a check). Past it they part. The scale `1/2^t`, one over the
  frequency, gives no second descent at all: 0.26 at 100 loops, stuck near the fit at the
  wall (P3d, **held**). The scale `1/t` is the best of the three: 0.017 at 100 loops
  against 0.110 for height 1 (P3e, **held**).
- **Why `1/k` fails here and worked for waves** (**argued**, written before the run). For
  waves each octave holds many features, and the high ones are a cheap crowd that takes up
  the noise. Here each octave holds one feature. Dividing it by its frequency `2^t` makes
  every late loop too expensive to use, so the fit past the wall has to use the early loops
  to reach the noisy labels, as at the wall.
- **Going past the wall is not worth it here.** The best model is one loop (0.0035), 32
  times better than height 1 at 100 loops and 4.9 times better than height `1/t` (P3f,
  **held**). The target is a wave of frequency 1, which the first loop's output nearly is.

**The layer itself trained, one model per loop count.** `c0 + c1 × layer^T(x)` with all 8
numbers trained by Adam from near the tent, 20 draws, 5 starts each (**measured**, one
setting).

![Median training and test error of the trained looped layer against the number of loops from 1 to 10. Both are low at 1 and 2 loops and jump at 3 loops: training error to about 0.05, test error to between 0.10 and 0.18.](looped-trained-layer.png)

| Prediction | Measured | Verdict |
|---|---|---|
| no loop count lets 8 numbers fit 20 noisy labels (median training error above 0.0025) | smallest 0.0093, at 2 loops | held |
| no peak: the largest median test error is below 0.25 | 0.18, at 7 loops | held |
| the best loop count is at most 4 | 1 loop, 0.0043 | held |

From 3 loops on the trained layer does not even reach the fit that 1 loop gives: its
training error is 0.04 to 0.07 where the noise alone would leave 0.01. Training a fold
through a loop is hard, as the slope `2^T` of Section 4 suggests (**argued**). So this run
does not answer whether a trained loop can fit noise by tuning its numbers finely. It shows
that Adam did not find such a fit.

### The shrinking loop

The layer is `tanh(W z + U x + b)` with the largest singular value of `W` set to `K`; 20
inputs.

![The distance to the answer against loops on a log scale for K = 0.5 and K = 0.9, with the proved bound K^T dashed far above and the stopping-rule estimate dotted just above the measured line.](looped-shrinking-distance.png)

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

![The range of 16 tokens against loops on a log scale. Plain attention falls to the floating-point floor in 4 loops; the proved bound falls slowly; with the input mixed back in the range stays near one half; attention followed by the tent collapses in 4 loops at sharpness 1 and in 6 loops at sharpness 64.](looped-attention-range.png)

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

![The error of the looped gradient-step head against loops on a log scale, falling in a straight line below the proved bound, with a vertical line at loop 75 where the stopping rule first says the error is within one millionth.](looped-gradient-head.png)

| Prediction | Measured | Verdict |
|---|---|---|
| every extra loop up to 200 lowers the error, and the loops needed for `1e-6` are within a factor 2 of `log(1e-6) / log(K)` | it falls at all 200 loops; 75 loops against 97.5 | held |

The stopping rule said "within `1e-6`" at loop 75, where the true error was `9.7e-7`. For
this layer the rule is nearly exact, because after a few loops the error lies along the
weakest direction, where the step is exactly `1 − K` times the error (**argued**).

### A trained looped transformer

One block (self-attention and an MLP, width 64) used again and again and trained by AdamW,
with and without the input fed in at every loop, on two tasks: pointer chasing over 8 nodes
(trained with `k` hops and `k` loops for `k` from 1 to 4) and in-context linear regression
(16 examples of 4 inputs, always 4 loops). The predictions were written first, in
[`PREDICTIONS-looped-trained-model.md`](PREDICTIONS-looped-trained-model.md) (**measured**,
one seed).

![Three panels. Left: pointer chasing accuracy against the number of hops; with the input fed in it stays near 1 up to 10 hops, without it falls to 0.71 at 10. Middle: regression test error against the loop count on a log scale; it has a sharp minimum at 4 loops, the trained count, and grows again beyond it. Right: the length of each step against the loop; for pointer chasing it falls slowly, for regression it grows.](looped-trained-model.png)

| Question | Plain | Input fed in |
|---|---|---|
| pointer chasing: accuracy at 4, 8 and 10 hops | 1.00, 0.94, 0.71 | 1.00, 1.00, 0.99 |
| regression: test error at 4, 8 and 32 loops | 0.0011, 0.158, 0.66 | 0.0015, 0.136, 1.47 |
| largest stretch of one pass, median over 32 inputs (pointer, regression) | 3.0, 3.4 | 2.1, 2.4 |
| step at loop 8 over step at loop 4 (pointer, regression) | 0.63, 1.85 | 0.94, 2.11 |

- **The trained layer does not shrink.** In all four models one pass stretches some direction
  of the state by a median factor above 2 over 32 inputs (predicted above 1: **held**), and the steps at loop 8 are
  more than half the steps at loop 4 (**held**). So the theorems for a shrinking layer
  (Theorems 5 to 7) do not apply to these models. A stretch above 1 says that the layer can
  magnify a difference; it was not tested whether it folds in the sense of Section 4.
- **More loops than trained helped where the loop is the step of the task.** Pointer chasing
  was predicted to fail beyond the trained depth (accuracy below 0.5 at 8 hops). That
  **failed** in both models: they carried on to 8 hops, and with the input fed in to 10 hops.
- **With a fixed loop count, more loops hurt.** The regression model trained at 4 loops has
  its lowest error at exactly 4, and 90 to 150 times that error at 8 (predicted not to improve:
  **held**). It learned a computation of 4 passes, not an approach to an answer
  (**argued**).

## 9. What to do with it

For someone who trains or runs a model whose layer is applied more than once: a looped or
weight-tied transformer, a deep equilibrium model, a recurrent network, or a model asked to
"think longer" at test time.

- **Feed the input back in at every loop.** A shrinking loop without the input forgets a
  factor `K` of it each time (**proved**: `steps_multiply_the_slope_limit`), and attention
  alone merges the tokens (**proved**:
  `depth_merges_the_tokens_at_a_geometric_rate`). With the input fed in, the loop walks to
  an answer that depends on the input (**proved**: Theorems 5 and 7).
- **Use the size of the last step as the stopping rule.** It bounds the distance still to
  go (**proved**: Theorem 6). Stop when the step is below the error you can accept, not
  after a fixed count.
- **Know which kind of layer you have before adding loops.** Measure the slope of one
  pass on your inputs: the ratio of the distance between two outputs to the distance
  between the two inputs (**argued** as the test; the four trained transformers of
  Section 8 all stretched some direction by a median factor above 2, **measured**, one seed). Below 1 the layer shrinks: more loops are safe, and each takes a
  factor `K` off the distance. Above 1 it can fold: each loop buys up to twice the
  squiggles and doubles the effect of an input error (**proved**: Theorems 3 and 4).
- **Do not expect loops to replace parameters in general.** A loop saves parameters only
  when the work is one step repeated. A loop is a stack with tied weights, and a stack is
  a loop with a step counter (**proved**: Theorems 1 and 2); that the saving needs a
  repeated step is **argued** from the two.
- **If you keep every loop's output and train a readout, treat the loop count as a
  parameter count.** The test error peaked at "loops + 2 = training points" (**measured**:
  one target, 20 points, one noise level). Stay well below or well past that count, and
  past it scale the outputs by one over the loop number, not one over the frequency
  (**measured**, the same run).
- **More loops at test time help only while there is an answer to walk to or a fold worth
  making** (the table of Section 7). For the other two ways to spend computation, samples
  and tries, see [Test-time compute](../test-time-compute/README.md).
- **Train with the loop count varied if you mean to vary it at test time.** The pointer
  model trained with 1 to 4 loops carried on to 8 hops; the regression model trained at 4
  loops only was at its best at 4 and far worse at 8 (**measured**, one seed; the two
  differ in the task as well as in the training, so the reading is **argued**).

## Key takeaways

- A loop is a stack with tied weights, and any stack is a loop with a step counter. The loop
  saves parameters only when the work is one step repeated.
- **Folding:** `2^T` squiggles from six numbers. No fixed number of squiggles per parameter
  holds. The price is slope `2^T`.
- **Keeping every loop's output** draws the parabola with weights `1/4^t`, each loop
  dividing the miss by 4. It is not a full Fourier series: one wave per octave, one phase.
- **Double descent against the loop count** appears when the outputs are kept and a readout
  is trained, at "loops + 2 = training points". It does not appear for the last output
  alone. Past the wall the scale one over the loop number helps and one over the frequency
  hurts.
- **Shrinking:** each loop takes a factor `K` off the distance to the answer; the last step
  says how far there is to go; the answer's slope is at most `M / (1 − K)` however long the
  loop runs.
- **Averaging:** attention alone in a loop merges the tokens. Mixing the input back in keeps
  them apart.
- **Trained transformers, one seed:** the layer stretched some direction by a median factor above 2, so
  it did not shrink. More loops than trained helped on pointer chasing and hurt a regression
  model trained at one loop count (**measured**).

## What is not shown

- Little here is about *training* a looped transformer: four small models, two tasks, one
  seed. Whether the regression model would settle if it were trained with a varied loop count
  was not run. The smallest trained looped layer of Section 8 has 8 numbers, and Adam did not
  fit it from 3 loops on.
- The double descent against the loop count is one target (a wave of frequency 1), 20
  points and one noise level. For a target that needs the late loops the best loop count
  would be larger; that was not run.
- That every whole frequency appears in exactly one loop's output is **argued**, not in
  Lean.
- Theorems 5 to 7 take the answer as given. Its existence is the Banach fixed point theorem,
  which is in Mathlib and is not restated here.
- Theorem 9 is for tokens that are single numbers, one head and scores `β × tᵢ × tⱼ`. Vector
  tokens, learned query and key maps and several heads are not covered, and the bound
  `mix × (1 + 2βR²) < 1` is not shown to be the sharpest.
- No fold was found that keeps looped attention from merging the tokens: the tent did not, at
  two sharpness values. Whether another one does is open.
- The per-position stopping rule of the Universal Transformer is learned. The rule of
  Theorem 6 is not that rule; it is the one that follows from the shrink factor.
- The cubic rate of Dong, Cordonnier and Loukas [@dong2021attention] is recollected and measured, not proved here.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for the folding loop of Section 4, the tent layer run `T` times, where the dial is the loop count `T`, and about
thirteen questions the theorem does not ask, from learning faster to having the same kernel. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `T` loops are the tent stack of `T` layers, which passes within `1 / 2^T` of every point of the unit square (`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`, chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)). The slope limit is at most `2^T` (`steps_multiply_the_slope_limit`), and every piece was measured at exactly `2^T` for `T` from 1 to 10 ([Section 8](#8-measured)); the lower bound is the slope sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md). See [the loop as an instance](#the-loop-as-an-instance-of-the-theorem-for-any-function). |
| Vanishes | proved | The same bound `1 / 2^T` holds at every point of the unit square, so its average goes to zero as the loops grow. |
| Flat | proved | For the tent wave with a random shift, which is the model the claim is about: it meets the three conditions of [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) (`the_tent_wave_meets_the_conditions_of_the_theorem`), and the loop with its chosen weights is the draw with shift zero, squeezed by `2^(T−1)` (`the_tent_loop_is_a_draw_of_the_squeezed_tent_wave`). It is not a statement about the one loop: **measured**, on inputs from 0 to 0.1 its loss moved between 0.145 and 0.243. |
| Warp | proved | For the loop itself: each input of the unit interval can be moved by at most `1 / 2^T`, staying in the interval, to where `T` loops give the target's value (`the_tent_loop_fits_any_target_after_a_small_warp`). |
| Learns faster | refuted | Measured, one setting ([Section 8](#8-measured)): the layer itself trained by Adam from near the tent, one model per loop count. One loop was best (test error 0.0043). From 3 loops on the training error stayed at 0.04 to 0.07, worse than the fit one loop gives. So more loops did not learn faster. The page predicted this run, and argues the reason: the slope `2^T` makes a fold hard to train through a loop. |
| Double descent | measured | Against the loop count, with 20 training points and the median of 300 draws ([Section 8](#8-measured)). The last output alone has no peak: from 2 loops on it predicts the mean (0.136). The retained outputs with a trained readout peak at `T + 2 = n`: 0.74 at 18 loops, against 0.019 at 10 loops and 0.110 at 100. The trained layer of 8 numbers has no peak (largest median test error 0.18). One target and one noise level. |
| Robustness | measured | An input error of size `e` can become `2^T e`. The slope limit `2^T` is proved (`steps_multiply_the_slope_limit`), and the steepest slope was measured at exactly `2^T` for `T` from 1 to 10. The shrinking loop of Section 5 does not pay this: its answer's slope stays under `M / (1 − K)` however long it runs (`looped_answer_slope_is_at_most_input_slope_over_one_minus_shrink_factor`). [The dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md) says it for networks. |
| Spectral bias | open | Not studied here. Theorem 10 says the retained outputs hold one wave per octave and one phase. That is what a readout can reach, not which part is learned first ([Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md)). |
| Benign overfitting | measured | Past the wall, fitting the noisy labels costs ([Section 8](#8-measured)): at 100 loops the test error is 0.110 with height 1, 0.017 with height `1/t` and 0.26 with height `1/2^t`, against 0.0035 for one loop. So the harm depends on the scale of the retained outputs, and going past the wall was not worth it here. One target, 20 points, one noise level ([Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md)). |
| Depth separation | proved | Theorem 4 (`tent_loop_outgrows_any_squiggles_per_parameter`): `T` loops make `2^T` squiggles from six numbers, more than any fixed number of squiggles per parameter. One ReLU layer of `K` units makes at most `K + 1` (proved in [Squiggles per parameter](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md)). Measured: 170.7 squiggles per parameter at 10 loops, against about 1/3 for one layer of width 64 or more ([Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)). |
| Skip and norm | proved | For a loop that averages, not for the folding loop. Without the input, such a loop forgets: the tokens merge at a geometric rate (`depth_merges_the_tokens_at_a_geometric_rate`). With a share of the input mixed back in at every loop, which is a skip from the input, it settles on an answer that still depends on the input (Theorem 8, `mixing_the_input_back_in_makes_a_shrinking_loop`). Measured: the range of 16 tokens settled at 0.507 of the first. Theorem 9 covers token-dependent scores on number tokens while `mix × (1 + 2βR²) < 1` (`mixed_attention_with_token_scores_moves_states_at_most_the_factor_times_apart`); no normalisation is on this page ([Skip connections and normalisation, as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md)). |
| Weight decay | open | Not studied here. The scale of the retained outputs changes the fit past the wall ([Section 8](#8-measured)), but no penalty on the weights was run ([Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)). |
| Flat minima | open | Not studied here ([Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)). |
| Pruning | open | Not studied here ([Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)). |
| Forgetting | open | Not studied here. On this page a loop forgets when it loses its input, which is another thing than what fine-tuning does to a trained model ([Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)). |
| Edge of stability | open | Not studied here. The trained layer did not fit from 3 loops on, and no step size was varied to see why ([The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md)). |
| Same kernel | open | Not studied here. The nearest thing is Theorem 11 with its measurement: three scales of the retained outputs give the same fit below the wall and different fits past it ([Same kernel, same predictions (early access)](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md)). |

## Run it yourself

```bash
cd book && lake build «connection-to-transformers».«looped-transformers».LoopedNetworks
jupyter nbconvert --to notebook --execute --inplace book/connection-to-transformers/looped-transformers/looped_networks.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-transformers/looped-transformers/looped_retained_outputs.ipynb
python scripts/machine_lock.py gpu run -- python -m nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=300 --ExecutePreprocessor.kernel_name=conda-base book/connection-to-transformers/looped-transformers/looped_trained_model.ipynb
```

## Our contributions

The theorems are known results about tied weights, tents and contractions; the page adds some measurements and two failed predictions.

- **New proof in Lean.** Looped attention with token-dependent scores and the input mixed back
  in shrinks while `mix × (1 + 2βR²) < 1`, and can spread two states past that; the proofs
  checked by Lean (`mixed_attention_with_token_scores_moves_states_at_most_the_factor_times_apart`,
  `mixed_attention_with_token_scores_can_spread_two_states`) were written for this book.
  **proved**.
- **New measurement.** With every loop's output of the tent kept and a linear readout trained on 20
  noisy points, the median test error over 300 draws peaks at "loops + 2 = training points" (0.74 at 18
  loops), and past the peak scaling output `t` by `1/t` gives 0.017 at 100 loops against 0.110 with no
  scale and 0.26 with `1/2^t`. **measured**.
- **New measurement.** Four small trained looped transformers: one pass stretched some direction of
  the state by a median factor of 2.1 to 3.4, pointer chasing with the input fed in kept 0.99 accuracy at 10
  hops after training on at most 4, and a regression model trained at 4 loops was 90 to 150 times worse at
  8 loops (one seed). **measured**.
- **Negative result.** The prediction that a looped transformer trained on at most 4 hops of pointer
  chasing would fall below 0.5 accuracy at 8 hops **failed**: 0.94 and 1.00.
- **Negative result.** The prediction that a tent fold after each attention layer would keep the tokens
  apart at sharpness 64 **failed**: they collapsed in 6 loops, and in 20 of 20 other token sets.
- **Negative result.** The prediction of a fitted slope between 2.5 and 3.5 for the collapse of plain
  attention **failed** by its own rule, because the fitting window left one pair of points.
- **New proof in Lean.** The parabola drawn by retained tent outputs (Yarotsky 2017 [@yarotsky2017error]) and the stopping
  rule of a contraction; the proofs checked by Lean
  (`retained_tent_loops_fit_the_parabola_within_one_over_four_to_the_loops_plus_one`,
  `last_step_bounds_the_distance_to_the_answer`) were written for this book. **proved**.
- **Known.** Weight tying and program counters in looped transformers (Giannou and others 2023), tent
  map composition (Telgarsky, Yarotsky), the Banach fixed point theorem, and the collapse of pure
  attention (Dong, Cordonnier and Loukas 2021).
- **Known.** One linear attention head as a step of gradient descent (von Oswald and others 2023 [@vonoswald2023transformers]).

## Bibliography

- [@dehghani2018universal]
- [@bai2019deep]
- [@dong2021attention]
- [@vonoswald2023transformers]
- [@giannou2023looped]
- [@yang2024looped]
- [@fan2024looped]
- [@saunshi2025reasoning]
- [@geiping2025scaling]
- [@yarotsky2017error]

