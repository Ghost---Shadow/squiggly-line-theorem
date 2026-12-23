# Real architectures: six questions the proofs answer

**Proofs:** [`RealArchitectures.lean`](RealArchitectures.lean), built on [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean) and [`Mixtures.lean`](../capacity-and-compression/Mixtures.lean).
**Experiments:** [`real_architectures.ipynb`](real_architectures.ipynb), with its [predictions](PREDICTIONS.md), the [follow-up](PREDICTIONS-2.md) the [predictions for mixed layers](PREDICTIONS-3.md), for [a head of size one](PREDICTIONS-4.md) and for [the branch directions](PREDICTIONS-5.md).
**In the repository:** the notebook, its [results](real_architectures_results.json) and the figures, in the folder of this page.

> **Why it matters.** Six questions that come up when you build a real model,
> from a deep residual stack to a LoRA adapter, each get an answer that can be
> checked, and each answer says where it stops.
>
> **Where it fits.** This page is an application of tools from the book to
> PyTorch models, not a further step in the argument for the three claims. It
> follows the page on neural collapse and uses the slope of a network and the
> rank of a narrow layer.

| question | short answer | what to do | status |
|---|---|---|---|
| Keep a deep residual network from blowing up? | Branches of slope `budget / depth` give a stack of slope at most `e ^ budget` | Scale each branch down with the depth, and check that the branches still learn | **proved** (slope), **measured** (training), **failed** (all four repairs) |
| Why warm up Adam? | The first step moves every weight with a gradient by the learning rate | Warm up; never set `eps` to 0 | **proved** (step one), **measured** |
| What rank does a LoRA adapter need? | At least the rank of the change the task needs | Look at the rank the trained adapter uses | **proved** (limit), **measured**, **failed** (rank control at 16, floor through the network) |
| How many heads at a given width? | One head's score table has rank at most `width / heads`; at head size 1 it has one order of the tokens, or its reverse | Head size 1 lost 0.3 points on our toy task | **proved** (rank), **failed** (accuracy drop) |
| How large does a pre-norm stream get? | At most the start plus one limit per block; equal branches add in full, branches at right angles in squares | Keep the final norm; initialise layers one by one | **proved** (bound and the two ideal cases), **measured**, **argued** (link between them) |
| How deep to see a whole object? | The window is one side radius per layer, summed, on each side | Sum the radii, then leave a wide margin | **proved** (window), **failed** (half-window guess) |

**How to read this page.** Sections 1 to 9 hold thirteen theorems (sections 2
and 3 have two each, section 7 has three), ordered so that the theorems resting on earlier results
come first. Each section gives plain words, the Lean, the idea, an
example by hand and a measured number. Section 10 says what to do. If you train
models, read the table and section 10.

**Prerequisites.** Matrices and their rank, the slope of a function (its
**Lipschitz constant**: how many times farther apart two outputs can be than
their inputs), and [Preliminaries](../../front-and-back-matter/preliminaries/README.md).

**Markers.** **proved** (a Lean theorem, named), **measured** (the notebook),
**argued** (reasoning written here, not in Lean), **recollected** (from the
literature, not checked here), **failed** (a prediction that did not hold),
**open**.

**About the numbers.** One seed for every number. A measured slope is a
**lower** estimate (the largest ratio found), so it can sit below the true
slope. Lines named C check a proved statement and have a control that should
fail; lines named H are hypotheses that no theorem proves.

## 1. A residual stack with a slope budget

**Question.** How do you keep a very deep residual network from blowing up?

**In plain words.** A layer `x + branch(x)` is at most `1 + L` times as steep
as its input when the branch has slope `L`. Give the whole stack a **budget** of
slope and give each of the branches `budget / depth`. The stack is then at most
`e ^ budget` times as steep, however deep it is (**proved**:
`a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`). It
rests on `residual_stack_slope_is_at_most_compound_growth`, from
[Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md).

```lean
theorem a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index)) :
    let stack             := RUN_RESIDUAL_LAYERS branches layer_count
    let stack_slope_limit := Real.toNNReal (Real.exp budget)
    LipschitzWith stack_slope_limit stack := by
```

*Read aloud:* if each of `layer_count` branches has slope at most the budget
divided by `layer_count`, the whole stack has slope at most `e` to the budget.

**Why it is true.** The older theorem gives `(1 + budget / depth) ^ depth`. The
number `1 + share` is never above `e ^ share`, and `depth` copies of
`e ^ (budget / depth)` multiply to `e ^ budget`.

**By hand.** Budget 1, four layers: each multiplies by at most 1.25, and
1.25 × 1.25 × 1.25 × 1.25 = 2.44, below `e` = 2.72.

![Schematic drawn from the numbers of the example: four residual layers, each branch with slope one quarter, each layer multiplying by at most 1.25.](diagram-slope-budget.png)

**On real models** (C1, **measured**). A residual MLP (width 64, depths 4 to
256) and stacks of `torchvision`'s `BasicBlock` (depths 4 to 64), with every
branch matrix or convolution scaled to norm 1 and the branch to `1 / depth`.
The largest measured slope was 1.16 (MLP) and 1.14 (blocks), against the bound
2.72. The control, the wrong bound `e ^ (1/2)` = 1.65, is broken by hand-built
linear branches (2.71 at depth 256). That is true by construction and is no
evidence. The random blocks did **not** break it: the bound is far from tight
for them. `BasicBlock` applies ReLU after the addition. ReLU has slope 1, so
the bound still applies (**argued**).

**Without the budget** (H1, held). With `ResNet`'s own initialisation and branch
scale 1, the measured slope of the `BasicBlock` stack grew by 2.14 per block at
depth 4 and 1.47 per block at depth 64, and reached 5 × 10¹⁰ at depth 64.

![Measured slope against depth. Left: with the budget, random stacks stay near 1 and hand-built linear branches approach the bound e. Right: without it, the slope grows fast, to 5e10 for the BasicBlock stack at depth 64.](stack-slope-against-depth.png)

**Does the scaled network train?** H2 asked a depth 64 network with branch scale
`1 / 64` to reach error below 0.5 with plain SGD while scale 1 does not. It held
(0.131 against a run that stopped being a number), and it **shows nothing**: a
linear model with no branch reached 0.131 too. The threshold was badly chosen.
The follow-up asked each of four repairs to reach half the linear error,
0.066 (H13, **failed**):

| depth 64, 2000 steps | error |
|---|---|
| scale 1/64, SGD | 0.131 |
| scale 1/8, SGD | not a number |
| learned scale from 1/64, SGD | 0.096 |
| learned scale from 0, SGD | 0.102 |
| scale 1/64, Adam 1e-3 | 0.0046 |

![Test error against training step for depth 64. Scale 1/64 with SGD stays on the linear model; learned scales start to leave it after about 1500 steps; scale 1/64 with Adam falls to 0.005. The run with scale 1/8 diverged after its first point and draws no line.](depth-64-follow-up.png)

> **Key takeaway.** A budget keeps the slope tame at any depth. It does not make
> the branches learn: check that against a model without them.

## 2. More heads at one width give score tables of lower rank

**Question.** How many heads at a given width?

**In plain words.** A head scores every pair of tokens by multiplying a query by
a key. With width 64 and 8 heads each has 8 numbers, so the table of scores for
one head has rank at most 8 (**proved**:
`more_heads_at_one_width_give_score_tables_of_lower_rank`). It is an instance of
`softmax_bottleneck`, from
[Capacity and compression](../capacity-and-compression/README.md).

```lean
theorem more_heads_at_one_width_give_score_tables_of_lower_rank
    {Token : Type*} [Fintype Token]
    (embedding_size head_count : ℕ)
    (queries keys : HiddenVectors Token (embedding_size / head_count)) :
    let score_table := queries * keys.transpose
    score_table.rank ≤ embedding_size / head_count := by
```

*Read aloud:* the table of one head's scores has rank at most the width divided
by the number of heads.

**Why it is true.** The table is a tall matrix times a wide one, and both pass
through `embedding_size / head_count` columns. A product cannot have a higher
rank than the number of columns it passes through.

**By hand.** One number per head, three tokens, queries (1, 2, 3) and keys
(1, 0, -1). The table has rows (1, 0, -1), (2, 0, -2), (3, 0, -3). Every row is
a multiple of the first: rank 1.

![Schematic drawn from the numbers of the page: 64 numbers cut into 2, 8 and 64 heads, with table ranks at most 32, 8 and 1.](diagram-head-slices.png)

**On real models** (C6, **measured**). `nn.MultiheadAttention` of width 64 on
64 tokens with 1 to 32 heads: the largest numerical rank of a head's table was
exactly 64, 32, 16, 8, 4 and 2. The softmax of the tables computed here matches
the weights the module returns to 1e-16, so these are the module's tables. The
control, rank at most one less, is broken for every head count. That the rank is
at most the head size is true by construction here (the notebook multiplies the
two slices itself) and is no evidence; the match with the module is the check. The rank limit
is on the scores **before** the softmax. The softmax weights can have full rank
(**argued**).

**A head of size one.** With one number per query and one per key, the score of
a pair is their product. Two queries of the same sign then put any two tokens in
the same order (**proved**: `a_head_of_size_one_ranks_the_tokens_in_one_order_or_its_reverse`).

```lean
theorem a_head_of_size_one_ranks_the_tokens_in_one_order_or_its_reverse
    {Token : Type*}
    (queries keys : Token → ℝ)
    (query other_query : Token)
    (queries_have_the_same_sign : 0 < queries query * queries other_query)
    (token other_token : Token) :
    queries query * keys token ≤ queries query * keys other_token
      ↔ queries other_query * keys token ≤ queries other_query * keys other_token := by
```

*Read aloud:* for two queries of the same sign, the first query scores one token
no higher than another exactly when the second query does too.

**Why it is true.** Both sides of the comparison are the query times a key.
Dividing by a positive number keeps a comparison. Dividing by a negative number
turns it round, and for two negative queries it turns round on both sides.

**By hand.** Three tokens with keys 2, -1, 3. Query 1 scores them 2, -1, 3.
Query 5 scores them 10, -5, 15: the same order, third then first then second.
Query -1 scores them -2, 1, -3: the reverse.

**On a real model** (C11, **measured**). `nn.MultiheadAttention(64, 64)` on 64
tokens, with the order read from the weights the module returns. In all 64
heads, queries of one sign gave one order and queries of the other sign exactly
its reverse. The control, head size 2, breaks "one order or its reverse" in all
32 heads: their 64 queries gave 56 to 64 different orders. A query's size still
matters: it sets how sharp the weights are.

![Attention weights of three queries of one head against the 64 tokens, sorted by the first query. Head size 1: the two queries of positive sign rise, the query of negative sign falls, all without a zigzag. Head size 2: only the first query is smooth, the others zigzag.](head-size-one-order.png)

The largest weight of such a head sits on the token with the largest key or the
smallest, never on one in the middle (**argued**, from the theorem and the fact
that the softmax keeps order).

**Does it cost accuracy?** H8 predicted that a small transformer trained to sort
16 tokens loses at least 5 points from 8 heads to 64 (head size 1). **Failed:**
token accuracy 0.996 at 8 heads and 0.993 at 64, a drop of 0.3 points (1 head
0.990, 4 heads 0.971, 16 heads 0.994). This does not clash with the theorem.
Sorting needs one order of the tokens, the same for every position, and one
order is what such a head has. Picking the token at a middle position takes
more than one head can do, and the 64 heads, the second layer and the other
parts of the block may supply it (**argued**, not tested).

![Left: singular values of one head's score table fall to rounding level after the 32nd, 8th and 2nd value for 2, 8 and 32 heads. Right: accuracy of the sorting model is high and nearly flat from 1 to 64 heads.](heads-rank-and-accuracy.png)

> **Key takeaway.** A head of size one can rank the tokens in only one way, or
> backwards. This task did not feel it.

## 3. The kept share of a stack with a slope budget

**Question.** Can a scaled residual stack squash two different inputs together?

**In plain words.** Give each branch the slope `budget / depth`, with a budget
of at most 1. Then two outputs of the stack are at least `1 - budget` times as
far apart as their inputs, however deep it is (**proved**:
`a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance`). It rests on
`a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth`, from
[Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md),
and on the lemma below.

```lean
theorem a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (budget_le_one : budget ≤ 1)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    (input other_input : Space) :
    (1 - (budget : ℝ)) * dist input other_input
      ≤ dist (RUN_RESIDUAL_LAYERS branches layer_count input)
          (RUN_RESIDUAL_LAYERS branches layer_count other_input) := by
```

*Read aloud:* the distance between any two outputs is at least `1 - budget`
times the distance between the two inputs.

**Why it is true.** A layer passes the gap between two inputs straight on, and
its branch can take back at most the share `budget / depth` of it. So each
layer keeps at least `1 - budget / depth`, and the shares multiply. The lemma
says that the product is not below `1 - budget`:

```lean
theorem kept_share_of_a_stack_with_a_slope_budget_is_at_least_one_minus_the_budget
    {budget : ℝ}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (budget_le_layer_count : budget ≤ layer_count) :
    let kept_share_of_one_layer := 1 - budget / layer_count
    let kept_share_of_the_stack := kept_share_of_one_layer ^ layer_count
    1 - budget ≤ kept_share_of_the_stack := by
```

*Read aloud:* multiplying `depth` copies of `1 - budget / depth` gives at least
`1 - budget`. This is Bernoulli's inequality: `(1 - a) ^ depth` is at least
`1 - depth × a`.

**By hand.** Budget 0.5, four layers: 0.875 × 0.875 × 0.875 × 0.875 = 0.586,
which is at least 0.5. With a budget of 1 or more the promise is empty.

![Schematic drawn from the numbers of the example: a small difference of length 1 shrinking by the factor 0.875 at each of four layers, to 0.586.](diagram-kept-share.png)

**On real models** (C2, **measured**). This checks the stack theorem on the
residual MLP with budget 0.5. Over 2000 pairs of inputs and the Jacobian at 5
points, the smallest kept share was 0.93 or more at every depth, against the
promised 0.5. The control claims a larger kept share, `1 - 0.25`. Hand-built
branches `-(0.5 / depth) × x` keep exactly `(1 - 0.5 / depth) ^ depth` of every
distance, 0.61 at depth 256, so they break it, which is true by
construction. The random blocks did not break it. `BasicBlock` is left out: ReLU
after the addition can lose a whole distance.

![Kept share against depth: random branches keep 0.93 or more, hand-built worst-case branches about 0.6, both above the bound 0.5.](kept-share-against-depth.png)

> **Key takeaway.** A budget below 1 means no two inputs can be merged by the
> residual layers.

## 4. The first step of Adam has the size of the learning rate

**Question.** Why warm up Adam?

**In plain words.** At step one the two running averages hold one gradient each.
After the bias correction the step is `gradient / |gradient|` times the learning
rate. A weight with a gradient of 1e-8 moves as far as one with 1e8
(**proved**: `first_adam_step_has_the_size_of_the_learning_rate`).

```lean
theorem first_adam_step_has_the_size_of_the_learning_rate
    {gradient : ℝ}
    (gradient_ne_zero : gradient ≠ 0)
    (learning_rate first_decay second_decay : ℝ)
    (first_decay_lt_one : first_decay < 1)
    (second_decay_lt_one : second_decay < 1) :
    let first_average    := (1 - first_decay) * gradient
    let second_average   := (1 - second_decay) * gradient ^ 2
    let corrected_first  := first_average / (1 - first_decay ^ 1)
    let corrected_second := second_average / (1 - second_decay ^ 1)
    let step := learning_rate * corrected_first / Real.sqrt corrected_second
    |step| = |learning_rate| := by
```

*Read aloud:* for any gradient that is not zero, with no `eps`, the size of the
first step is the size of the learning rate.

**Why it is true.** The bias correction divides out `1 - decay`. That leaves the
gradient on top and the square root of its square below.

**By hand.** Gradient 0.001, decays 0.9 and 0.999. The averages are 0.0001 and
0.000000001. Corrected: 0.001 and 0.000001. The square root of the second is
0.001, so the step is one learning rate.

![Schematic: under SGD a weight with a small gradient barely moves, while the first Adam step moves both weights by the same amount.](diagram-adam-first-step.png)

**On real models** (C3, **measured**). ResNet-18 (11.7 million weights) and a
two-layer transformer, float64, `eps=0`: every weight with a nonzero gradient
moved one learning rate, to within about 1e-13. The first run printed C3 as failed
through a fault in the code (a mean of 11.7 million booleans came out below 1);
the threshold was not changed.

**Never set `eps` to 0** (H14, held). ResNet-18 had 26,624 weights with a zero
gradient, and after one step with `eps=0` as many weights were not numbers
(`0 / 0`). That voided the control of C3 on this model. With `eps=1e-30`, step
two moved only 12 percent (ResNet-18) and 11 percent (transformer) of weights
by one learning rate: the statement is about step one.

**With the default `eps`** (H3, H4, held). In float32, Adam moved 99.7 and 99.6
percent of all weights by 0.99 to 1.01 learning rates, AdamW 99.7 and 96.7
percent; plain SGD moved none. A gradient much smaller than `eps` gives a
smaller step, and weights with no gradient do not move (**argued**). AdamW's
lower share for the transformer is its weight decay added to the step
(**argued**).

**Warm-up** (H5, held). After 10 steps on ResNet-18 the weights were 14.5 from
the start without warm-up and 0.71 with a linear warm-up over 100 steps, a ratio
of 0.049. The first step alone had length 3.4, which is the learning rate times
the square root of the number of weights, against a weight length of 113. What
is proved is a ceiling on each run, for Adam without memory
(`adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count`, from
[Adam's step rules](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md));
the ratio of the two distances is measured.

![Left: histogram of the size of the first move on ResNet-18, Adam in a spike at one learning rate, SGD spread over many powers of ten below. Right: distance from the start over 10 steps, about twenty times smaller with warm-up.](adam-first-steps.png)

> **Key takeaway.** Adam's first move does not know how small a gradient is.
> A warm-up makes that move small.

## 5. An adapter changes the weights by a matrix of at most its rank

**Question.** What rank does a LoRA adapter need?

**In plain words.** A LoRA adapter [@hu2021lora] keeps the weights frozen and
adds `up @ down`, where `down` has `adapter_rank` rows. The change has rank at
most `adapter_rank` (**proved**:
`low_rank_adapter_changes_the_weights_by_a_matrix_of_at_most_its_rank`).

```lean
theorem low_rank_adapter_changes_the_weights_by_a_matrix_of_at_most_its_rank
    {out_size in_size adapter_rank : ℕ}
    (frozen_weights : Matrix (Fin out_size) (Fin in_size) ℝ)
    (up : Matrix (Fin out_size) (Fin adapter_rank) ℝ)
    (down : Matrix (Fin adapter_rank) (Fin in_size) ℝ) :
    let adapted_weights := frozen_weights + up * down
    let weight_change   := adapted_weights - frozen_weights
    weight_change.rank ≤ adapter_rank := by
```

*Read aloud:* the adapted weights minus the frozen ones have rank at most the
rank of the adapter.

**Why it is true.** The difference is `up × down`, and the product passes
through `adapter_rank` numbers.

**By hand.** `up` = (1, 2) as a column, `down` = (3, 4) as a row. The change has
rows (3, 4) and (6, 8). The second is twice the first: rank 1. A scale such as
`alpha / r` multiplies the change and leaves its rank (**argued**).

![Schematic drawn from the numbers of the experiment: 32 inputs squeezed through a waist of 2 numbers and spread to 64 outputs.](diagram-adapter-waist.png)

**On real models** (C4, **failed** as written). On a trained 32-64-8 network,
adapters of rank 1, 2, 4, 8 and 16 changed the first layer by rank 1, 2, 4, 8
and **8**. The theorem's side held everywhere, which is true by construction
(the change is `up @ down`) and is no evidence. The control, "rank at most
`r - 1`", was not broken at `r` = 16: the needed change had rank 8, and gradient
descent from `up = 0` used no more. The control was badly designed for `r` above
the needed rank.

![Left: the singular values of the change made by a rank 4 adapter, four large and the rest at rounding level. Right: error against adapter rank; with the loss at the layer it lies on the floor, with the loss at the network output it lies above.](adapter-rank-and-error.png)

> **Key takeaway.** The adapter's rank is a ceiling, and a trained adapter need
> not reach it.

## 6. A change of higher rank is out of reach

**In plain words.** If the task needs a change of rank above the adapter's, no
setting of the adapter makes it (**proved**:
`a_change_of_higher_rank_is_out_of_reach_of_the_adapter`).

```lean
theorem a_change_of_higher_rank_is_out_of_reach_of_the_adapter
    {out_size in_size adapter_rank : ℕ}
    (needed_change : Matrix (Fin out_size) (Fin in_size) ℝ)
    (needed_rank_is_higher : adapter_rank < needed_change.rank)
    (up : Matrix (Fin out_size) (Fin adapter_rank) ℝ)
    (down : Matrix (Fin adapter_rank) (Fin in_size) ℝ) :
    up * down ≠ needed_change := by
```

*Read aloud:* when the needed rank is higher, `up × down` is never the needed
change.

**Why it is true.** If it were, the needed change would have the rank of the
product, which is at most `adapter_rank`.

**By hand.** Needed change diag(3, 2, 1), rank 3. A rank 2 adapter can make
diag(3, 2, 0) and leaves 1 of the squared size 9 + 4 + 1 = 14. That this is the
best it can do is the **Eckart-Young floor** (**recollected**).

![Schematic with the numbers of the example: the needed diagonal change 3, 2, 1, the best rank 2 change 3, 2, 0, and the part left over.](diagram-out-of-reach.png)

**On real models** (needed change of rank 8, singular values 8 down to 1).
C5 held: for `r` = 1, 2, 4 the relative squared error stayed at 0.69, 0.45 and
0.15, and at `r` = 8 and 16 it fell to about 1e-32. Below rank 8 the error cannot
be zero, by linear algebra, so only the fall at 8 and 16 could have failed. H6 held: with the loss on
the layer's output, those three errors equal the floor. The floor half cannot
fail; reaching the floor, and reaching zero at `r` = 8, could have.

**With the loss on the network's output** (H7, **failed**). The weight error at
`r` = 1, 2, 4 was 4.1, 1.66 and 0.25, that is 6.0, 3.7 and 1.7 times the floor,
above the allowed 1.5. At `r` = 1 the adapted weights are farther from the
needed ones than with no adapter. The follow-up explains it (H15, held): the
trained adapter's **output** error was 0.48, 0.27 and 0.099, lower than the
0.62, 0.49 and 0.12 of the best change in weight distance. Through a
nonlinearity, the best low-rank change for the outputs is not the closest one in
weights (**measured**, one network).

> **Key takeaway.** Below the needed rank the error cannot be zero. How large it
> is at the output, the singular values of the weight change do not say.

## 7. A stream fed by bounded branches grows at most linearly

**Question.** How large does the stream of a pre-norm transformer get?

**In plain words.** A **pre-norm** block [@xiong2020layer] normalises the input
of its branch and adds the branch to the stream. If no branch output is larger
than a limit, the stream after `block_count` blocks is at most its start plus
`block_count` limits (**proved**:
`a_stream_fed_by_bounded_branches_grows_at_most_linearly`).

```lean
theorem a_stream_fed_by_bounded_branches_grows_at_most_linearly
    {Space : Type*} [NormedAddCommGroup Space]
    (stream : ℕ → Space)
    (branch_size_limit : ℝ)
    (each_block_adds_at_most_the_limit :
      ∀ block, ‖stream (block + 1) - stream block‖ ≤ branch_size_limit)
    (block_count : ℕ) :
    ‖stream block_count‖ ≤ ‖stream 0‖ + block_count * branch_size_limit := by
```

*Read aloud:* each block can push the stream no farther than the limit, so
`block_count` blocks push it no farther than `block_count` limits.

**Why it is true.** The triangle inequality, once per block.

**By hand.** Start of size 8, limit 2, four blocks: at most 8 + 4 × 2 = 16.

![Schematic drawn from the numbers of the example: four arrows added one after another, each no longer than 2, and the straight arrow from the start no longer than 8.](diagram-stream-arrows.png)

**On real models** (C7, **measured**). 48 `nn.TransformerEncoderLayer`s of width
64, `norm_first=True`, initialised one by one, with a limit per branch computed
from the weights alone (that such a limit holds is **argued** in the notebook,
not in Lean). No token passed the bound; the largest reached 31 percent of it.
The control, "no token ends larger than it started", fails: one ended 3.3 times
larger.

**How fast it really grows** (H9, held). The distance from the start grew like
the depth to the power 0.68, and the mean token size went from 8 to 20 over 48
layers. In a **post-norm** stack it stayed at 8.0 (H10: true by construction of
the last normalisation, no evidence; compare `post_norm_resets_the_size`).

**Cloned layers** (H11, held). `nn.TransformerEncoder` copies one layer, so all
48 start with the same weights. Then the power was 1.17 and the mean size
reached 163, against 20 for independent layers. The likely reason is that equal
layers push in similar directions, so their pushes add instead of partly
cancelling (**argued**).

![Left: mean token size against depth on a log scale, post-norm flat at 8, pre-norm rising to 20, cloned layers to 163, the bound from the weights far above. Right: distance from the start on log-log axes, independent layers near the square root of the depth, cloned layers steeper.](stream-size-against-depth.png)

**Why copies might grow faster: two ideal cases.** If every block adds the same
vector, the sum of `block_count` of them is `block_count` times as large as one,
so the ceiling is reached (**proved**: `equal_branches_add_up_to_the_count_times_one_branch`).

```lean
theorem equal_branches_add_up_to_the_count_times_one_branch
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (branch_output : Space)
    (block_count : ℕ) :
    ‖∑ _block ∈ Finset.range block_count, branch_output‖
      = block_count * ‖branch_output‖ := by
```

*Read aloud:* copies of one push, added up, go as far as the number of copies
times one push.

If instead the pushes are at right angles to each other and equally large, the
squared size of their sum is `block_count` times the squared size of one
(**proved**: `branches_at_right_angles_add_in_squares`).

```lean
theorem branches_at_right_angles_add_in_squares
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (branch_outputs : ℕ → Space)
    (branch_size : ℝ)
    (branches_are_at_right_angles :
      ∀ block other_block, block ≠ other_block →
        inner ℝ (branch_outputs block) (branch_outputs other_block) = 0)
    (branches_have_one_size : ∀ block, ‖branch_outputs block‖ = branch_size)
    (block_count : ℕ) :
    ‖∑ block ∈ Finset.range block_count, branch_outputs block‖ ^ 2
      = block_count * branch_size ^ 2 := by
```

*Read aloud:* pushes at right angles go only the square root of their number
times as far as one.

**Why both are true.** The squared size of a sum is the squares of the parts
plus twice the overlaps (inner products) of every pair. With equal vectors every
overlap is as large as it can be. At right angles every overlap is zero.

**By hand.** Four copies of (1, 0) add to (4, 0), size 4. The four vectors of
length 1 along four different axes add to (1, 1, 1, 1), size 2.

**On the two stacks** (H16, held). The mean cosine between what two different
layers add to the stream was 0.87 for the copies and -0.003 for layers
initialised one by one. Real branch outputs are neither equal nor at right
angles, so that these two theorems explain the powers 1.17 and 0.68 is
**argued**. The power above 1 for copies is not covered by either case; one
reading is that the copies' outputs grow more alike with depth (**argued**, not
measured).

A branch that sees only `stream / size` reacts less to a change of the same
length when the stream is large; see
`slope_of_a_scale_invariant_loss_is_divided_by_the_scale` for the matching
statement about weights (**argued** for the stream).

> **Key takeaway.** A pre-norm stream may grow with depth. Keep a normalisation
> at the end, and do not assume copied layers behave like independent ones.

## 8. A stack of window layers reads a window of depth times radius

**Question.** How deep must a convolution stack be to see a whole object?

**In plain words.** A **window layer** of some radius computes each output from
the inputs within that radius. Stack `layer_count` of them and each output
depends only on the inputs within `layer_count × radius`, its **receptive
field** (**proved**:
`a_stack_of_window_layers_reads_a_window_of_depth_times_radius`).

```lean
def READS_ONLY_A_WINDOW
    {Value : Type*}
    (radius : ℕ)
    (layer : (ℤ → Value) → (ℤ → Value)) : Prop :=
  ∀ (signal other_signal : ℤ → Value) (position : ℤ),
    (∀ offset : ℤ, |offset| ≤ (radius : ℤ) →
      signal (position + offset) = other_signal (position + offset)) →
    layer signal position = layer other_signal position
```

```lean
theorem a_stack_of_window_layers_reads_a_window_of_depth_times_radius
    {Value : Type*}
    {layers : ℕ → (ℤ → Value) → (ℤ → Value)}
    {radius : ℕ}
    (each_layer_reads_a_window :
      ∀ layer_index, READS_ONLY_A_WINDOW radius (layers layer_index))
    (layer_count : ℕ) :
    READS_ONLY_A_WINDOW (layer_count * radius)
      (RUN_WINDOW_LAYERS layers layer_count) := by
```

*Read aloud:* if every layer reads a window of radius `radius`, the stack reads
a window of `layer_count` times `radius`.

**Why it is true.** An output depends on the layer below within the radius. Each
of those depends on the layer below that within the radius. The distances add.

**By hand.** Three layers of kernel 3 (radius 1): 3 positions on each side,
7 in all.

![Schematic of the example: a cone of positions, seven inputs feeding one output through three layers of radius 1.](diagram-window-cone.png)

**On real models** (C8, **measured**). Ten `nn.Conv1d` layers (kernel 3) with
ReLU, and six `nn.Conv2d` layers: changing inputs farther than the window left
the centre output exactly unchanged. The control, a window one smaller, fails:
a change at the edge moved the output. The theorem is for signals on all the
integers; a padded finite signal is the same away from the ends (**argued**).

**What breaks it** (C9). A `GroupNorm` after each convolution mixes all
positions, so it is not a window layer, and a change 30 positions away moved the
output by 0.94.

**The window the gradient uses** (H12, **failed**). The prediction was that 90
percent of the gradient of the centre output lies within half the window. It was
89.5 percent. (Of the squared gradient, 97 percent.) That the gradient gathers
near the centre is known as the **effective receptive field** (**recollected**:
Luo and others, 2016).

![Left: how far the centre output moves against the distance of the changed input, dropping to exactly zero just past 10 for equal layers and just past 12 for mixed ones, and never with GroupNorm. Right: the mean gradient by position, a bell shape that is small well before the edge of the proved window.](window-reach.png)

> **Key takeaway.** The window says what cannot matter. It does not say that
> everything inside it matters much.

## 9. Layers of different radii: the window is the sum of the radii

**In plain words.** Give every layer its own radius, from its kernel size and
**dilation** (gaps between the taps). The window is the sum of the radii
(**proved**:
`a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii`). This is the
general form of section 8.

```lean
theorem a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii
    {Value : Type*}
    {layers : ℕ → (ℤ → Value) → (ℤ → Value)}
    {radii : ℕ → ℕ}
    (each_layer_reads_its_window :
      ∀ layer_index, READS_ONLY_A_WINDOW (radii layer_index) (layers layer_index))
    (layer_count : ℕ) :
    READS_ONLY_A_WINDOW (∑ layer_index ∈ Finset.range layer_count, radii layer_index)
      (RUN_WINDOW_LAYERS layers layer_count) := by
```

*Read aloud:* the stack reads no farther than all the layers' radii added up.

**Why it is true.** The same walk down the layers as in section 8, adding each
layer's own radius instead of the same one each time.

**By hand.** A radius is `dilation × (kernel - 1) / 2`. For kernels and
dilations (3, 1), (5, 1), (3, 4), (3, 2), (7, 1) the radii are 1, 2, 4, 2, 3,
and the sum is 12: 25 positions in all.

**On a real model** (C10, **measured**). That stack of `nn.Conv1d` layers with
ReLU: inputs beyond 12 changed nothing, a change at 12 moved the output by 1.05,
and the control, "nothing beyond 11 matters", fails (0.75). Without the
dilations the sum would be 8 (the graph of section 8).

> **Key takeaway.** Add up `dilation × (kernel - 1) / 2` over the layers.

## 10. What to do with it

The practices named here are **recollected**.

- **Scale residual branches down with depth.** Give each a share of about
  `budget / depth` in slope. The bound `e ^ budget` is **proved**; it needs the
  branch's slope, so weights of norm 1 or an estimate of it. Fixup, SkipInit,
  ReZero and LayerScale scale branches down in this spirit.
- **Then check that the branches learn.** Compare with the model without them.
  In one depth 64 run, a fixed 1/64 share with plain SGD learned nothing beyond
  the linear model, and Adam reached an error about 29 times lower
  (**measured**, one seed, one task). The prediction that each of four repairs
  would reach half the linear error **failed** (H13): only Adam did.
- **Warm up Adam and AdamW** [@goyal2017accurate; @loshchilov2019decoupled].
  Step one has the size of the learning rate for every weight with a gradient
  (**proved** with no `eps`; over 96 percent of weights with the default,
  **measured**). RAdam is another remedy.
- **Keep `eps` above zero.** With 0, weights with no gradient stopped being
  numbers (**measured**).
- **Pick the LoRA rank by looking at what training uses.** A change of rank
  above `r` is out of reach (**proved**). If the trained `up @ down` has rank
  below `r`, the rank is not the limit; if it uses all of `r`, try more
  (**argued** from one experiment). Do not read the output error off the
  singular values of a weight change (**measured**). Two predictions **failed**
  here: the rank control at `r` = 16 (C4) and reaching near the floor with the
  loss on the network's output (H7).
- **Choose the head count for other reasons first.** A head's scores have rank
  at most the head size (**proved**), yet head size 1 sorted as well as size 8
  (**measured**, one toy task; the predicted loss of 5 points **failed**, H8). At
  head size 1 a head has one order of the tokens or its reverse (**proved**). Head sizes of 64, as in BERT and GPT-2, are
  common practice.
- **In pre-norm transformers keep a final norm** (as GPT-2 does). The stream
  can grow with every block (ceiling **proved**, growth **measured**). If you
  build the stack with `nn.TransformerEncoder`, re-initialise each layer
  (**measured** at initialisation only; whether training is hurt is **open**).
- **Do the receptive field arithmetic.** `1 + 2 × sum of the radii` must be at
  least as wide as the object (**proved** that otherwise no output sees all of
  it). Leave a margin, since the gradient gathers near the centre
  (**measured**; less than the guess of 90 percent within half the window, which
  **failed** at 89.5, H12).

## How this meets the squiggly line

Sections 1 and 3 are about **slope**: how steep a deep network can be, and how
much it can squash. Sections 2, 5 and 6 are about rank through a narrow layer.
Sections 4 and 7 bound how far something travels in one step or in many blocks.
Sections 8 and 9 are about which inputs can reach an output at all. None of the
thirteen theorems has a nearest distance or a squeeze in it, so this page uses the
book's tools and is not evidence for the squiggly line conjecture.

## What is not shown

- **That a network trains.** The theorems limit slopes and sizes from above (and
  one share from below). Section 1 shows a tame network that learned nothing.
- **That the measured slopes are the true ones.** They are lower estimates.
- **Which LoRA rank a task needs.** The theorem starts from the needed change.
- **Anything about attention weights after the softmax**, or the joined output
  of all heads.
- **Anything about Adam after step one**, or with `eps` above zero, as a
  theorem.
- **A lower bound on the stream of a real network**, or that real pre-norm
  branches meet a limit (their limit here is computed in the notebook, not in
  Lean). The two ideal cases of section 7 are not real branches.
- **What a model with heads of size one can learn.** The theorem is about one
  head's order, not about heads and layers together.
- **Strides and pooling.** Neither window theorem covers them. Nor attention, or
  a normalisation over positions.
- **More than one seed, or real data.** Every number is one seed on random
  inputs or toy tasks. Learned LoRA, sorting and depth 64 results may change
  with the task.

## Key takeaways

- Branches of slope `budget / depth` keep a stack below `e ^ budget`
  (**proved**).
- Adam's first step has the size of the learning rate (**proved**).
- A LoRA adapter cannot make a change of higher rank than its own (**proved**).
- One head's score table has rank at most the head size (**proved**).
- A head of size one has one order of the tokens, or its reverse (**proved**).
- Bounded branches make a stream grow at most linearly (**proved**). Equal
  pushes add in full, pushes at right angles in squares (**proved**).
- A convolution stack reads at most the sum of its radii on each side
  (**proved**).
- Five predictions failed, and one that held showed nothing: the control of C4,
  H7, H8, H12, the follow-up H13, and H2.

## Run it yourself

From the repository root:

```bash
python scripts/machine_lock.py gpu run -- python -m jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/real-architectures/real_architectures.ipynb
```

About a quarter of an hour on one graphics card. It needs `torchvision`.

## Check yourself

1. A stack of 100 residual layers, budget 2. What slope may each branch have,
   and what bounds the stack?
2. A weight has gradient 0.00001. How far does the first Adam step move it, with
   learning rate 0.001 and no `eps`?
3. A task needs a weight change of rank 6. Can a rank 4 adapter make it?
4. Four convolutions of kernel 5, the last with dilation 2. How many inputs can
   one output see?

**Answers.** 1. `2 / 100` each, and the stack is at most `e ^ 2`, by
`a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`.
2. 0.001, by `first_adam_step_has_the_size_of_the_learning_rate`. 3. No, by
`a_change_of_higher_rank_is_out_of_reach_of_the_adapter`. 4. Radii 2, 2, 2 and
4 sum to 10, so 21 inputs at most, by
`a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii`.

## Our contributions

The theorems are known results applied to common layers; what is original here are the predictions that failed and the Lean proofs.

- **Negative result.** With the loss on the network's output, a LoRA adapter was predicted to come within 1.5 times the Eckart-Young floor in weight error. At ranks 1, 2 and 4 it was 6.0, 3.7 and 1.7 times the floor, one network and one seed. **failed**.
- **Negative result.** A small sorting transformer was predicted to lose at least 5 points of token accuracy from 8 heads to 64 heads (head size 1). It lost 0.3 points, one seed. **failed**.
- **Negative result.** Each of four repairs of a depth 64 stack was predicted to reach half the error of the linear model. Only Adam did, one seed. **failed**.
- **Negative result.** At least 90 percent of the gradient of the centre output of a convolution stack was predicted to lie within half the window. It was 89.5 percent, one seed. **failed**.
- **New measurement.** Forty-eight pre-norm layers copied from one layer by `nn.TransformerEncoder` ended with a mean token size of 163, against 20 for layers initialised one by one, at initialisation and with one seed. **measured**.
- **New proof in Lean.** A residual stack whose branches share a slope budget has slope at most `e ^ budget`, and a stack of window layers reads at most the sum of its radii; the proofs checked by Lean (`a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`, `a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii`) were written for this book. **proved**.
- **Known.** The slope of a composition of residual layers, the receptive field of a convolution stack and its effective receptive field (Luo and others, 2016).
- **Known.** The rank limit of a narrow layer: the softmax bottleneck, the rank of a LoRA change, and the Eckart-Young theorem.

## Bibliography

- [@goyal2017accurate]
- [@hu2021lora]
- [@loshchilov2019decoupled]
- [@xiong2020layer]
