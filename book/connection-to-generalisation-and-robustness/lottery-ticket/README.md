# Lottery tickets: what pruning costs

**Proofs:** [`LotteryTicket.lean`](LotteryTicket.lean), [`LotteryRetraining.lean`](LotteryRetraining.lean), [`Pruning.lean`](../fitting-the-noise-without-paying/Pruning.lean).
**Experiments:** [`lottery_ticket.ipynb`](lottery_ticket.ipynb), with the predictions written before the run in [`PREDICTIONS-lottery-ticket.md`](PREDICTIONS-lottery-ticket.md); the controls are in [`lottery_ticket_followup.ipynb`](lottery_ticket_followup.ipynb), with [`PREDICTIONS-lottery-ticket-followup.md`](PREDICTIONS-lottery-ticket-followup.md); more seeds, the exact diagonal and the parts of the start are in [`lottery_ticket_exact_diagonal.ipynb`](lottery_ticket_exact_diagonal.ipynb), [`lottery_ticket_why_the_start.ipynb`](lottery_ticket_why_the_start.ipynb) and [`lottery_ticket_fixed_features.ipynb`](lottery_ticket_fixed_features.ipynb), with [`PREDICTIONS-lottery-ticket-followup-3.md`](PREDICTIONS-lottery-ticket-followup-3.md).
**In the repository:** the model that is linear in its weights is in [`LinearModel.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean); the chapter [Pruning and forgetting](../pruning-and-forgetting/README.md) is the short version of this page.

> **Why it matters.** The hope that a small network hides inside a big one has a price. This page states
> what pruning costs.
>
> **Where it fits.** A fuller look at pruning after [Pruning and
> forgetting](../pruning-and-forgetting/README.md). [The dimpled
> manifold](../the-dimpled-manifold/README.md) turns to robustness.

> The lottery ticket hypothesis says that a big network holds a small one that could have
> been trained alone, from the same starting weights, to do as well. The squiggly line says
> that more weights put a fit nearer, so fewer weights should put it farther. Both are true,
> and for a model that is linear in its weights both are exact.
>
> Deleting a weight costs half its strength times its square. A ticket is free exactly when
> every deleted weight is zero or has no strength. The smallest weights are the right ones
> to cut when the strengths are equal, and they can be the wrong ones when the strengths
> differ. A ticket trained alone takes the path it took inside the whole model, and in this
> model its starting weights do not matter in the end, if the learning rate is small enough
> and each weight has some strength. Two weights that do the same job
> look costly one at a time and are nearly free once the other is retrained. With two
> layers none of this is safe: the size of a weight is not a property of the function, and
> deleting a weight can take the feature of another away. On MNIST, in one run, a ticket
> found by cutting the smallest weights and rewinding matched the dense network down to 3.5%
> of the hidden weights, the same mask from new random weights was 0.8 points worse there,
> and a rescaling that changes no output made cutting by size cost 24 points more
> (**measured**, one seed). Over three seeds the start mattered through the signs of the
> starting weights (**measured**). One prediction failed, and failed again with the exact
> diagonal of the Hessian and five seeds: ranking single weights by cost did not beat ranking
> by size.

**How to read this page.** Section 1 is the puzzle in three numbers. Section 2 fixes the
notation, with the standard names beside the book's words, and the model as PyTorch
pseudocode. Section 3 is an example you can do by hand. Sections 4 to 10 are seven
theorems, in the order a person pruning a model would ask them: which set of weights to
delete, when a ticket is free, what deleting costs, what retraining wins back, what a
ticket does when it is trained alone, what pruning does to a direction of the labels, and
what changes with two layers. Section 11 is what trained networks do, and Section 12 is
what to do with it. Read a theorem's plain words first and its Lean statement only if you
want the exact hypotheses.

**Prerequisites.** **You need:** the chapters [Travel](../../why-networks-obey-it/travel/README.md)
and [The kernel](../../why-networks-obey-it/the-kernel/README.md). Section 9 uses the
chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md),
and Section 10 the chapter [Symmetry](../../connection-to-regularisation-losses-and-games/symmetry/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the files above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The chapter [Travel](../../why-networks-obey-it/travel/README.md)
> says what adding weights buys. This page reads it backwards: what taking weights away
> costs, which weights cost nothing, and how to tell.

## 1. The puzzle in three numbers

A trained model has two weights. The first is 0.2 and the second is 1. You may keep one.

The habit is to cut the smaller one (**recollected**: pruning by size, [@han2015learning]).
Here that is the first weight. But the two weights do not push the output equally hard.
The feature of the first has the squared length 100 and the feature of the second has the
squared length 1. The loss rises by half the squared length times the weight squared:

| | weight | strength | loss added by deleting it |
|---|---|---|---|
| first | 0.2 | 100 | `0.5 × 100 × 0.2² = 2` |
| second | 1 | 1 | `0.5 × 1 × 1² = 0.5` |

The small weight is four times as costly as the large one
(`with_unequal_strengths_the_smaller_weight_can_be_the_dearer_one_to_delete`, **proved**).
So "small" is the wrong word for a weight that can go. The right word is "cheap", and the
price of a weight has two parts: its size, and how hard its feature pushes.

A lottery ticket is then easy to say: it is a set of weights to keep such that everything
else is cheap. It wins, with no loss at all, when everything else costs nothing.

## 2. Setting and notation

**The model.** A model that is linear in its weights: the output is a sum of features,
each times its weight. The features are orthogonal, so each weight has its own
**strength**, the squared length of its feature. The loss is the squared loss. Then the
loss, above its lowest value, is

```
loss above the best  =  0.5 × Σ strength × (weight − best_weight)²
```

Every model that is linear in its weights has this form after a rotation of its weights
(the eigenvectors of its Hessian). A network in its kernel regime has it too
([The kernel](../../why-networks-obey-it/the-kernel/README.md)). Sections 7 and 10 leave
this model: two features that overlap, and two layers.

| The book's word | The standard name | What it is |
|---|---|---|
| strength of a weight | diagonal entry of the Hessian; an eigenvalue of the kernel when the features are orthogonal | the squared length of the weight's feature |
| deleting a weight | pruning | setting it to zero and holding it there |
| cost of a weight | saliency (Optimal Brain Damage, [@lecun1989optimal]) | `0.5 × strength × weight²`, the loss added by deleting it |
| ticket | subnetwork, mask | the weights that are kept |
| a free ticket | a winning ticket | a ticket whose deleted weights add no loss |
| rewind | reset to the initialisation | put the kept weights back to their starting values and train again |
| cutting the smallest | magnitude pruning | deleting the weights of the smallest size |
| share left | the factor `(1 − learning_rate × strength)^steps` | how much of a weight's gap from its best value is left |

```python
def get_loss_above_the_best(strengths, best_weights, weights):
    return 0.5 * (strengths * (weights - best_weights) ** 2).sum()

def delete_weights(deleted, weights):              # deleted: a mask of booleans
    return weights * (~deleted)

def take_step(strengths, best_weights, learning_rate, weights):
    return weights - learning_rate * strengths * (weights - best_weights)

def take_step_on_the_ticket(deleted, strengths, best_weights, learning_rate, weights):
    return delete_weights(deleted, take_step(strengths, best_weights, learning_rate, weights))

def find_a_ticket_by_size(model, start, rounds, share_cut):     # iterative magnitude pruning
    kept = all_weights(model)
    for _ in range(rounds):
        trained = train(model, start, kept)                      # from the same start every time
        kept = kept minus the share_cut of kept with the smallest |trained|
    return kept                                                  # the ticket; train(model, start, kept) is its run
```

The last function is the procedure of the lottery ticket paper ([@frankle2019lottery],
**recollected**), and Section 11 runs it.

## 3. An example you can do by hand

Three weights. Their strengths are 4, 1 and 9, and their best values are 0.5, 1 and 0.
Training starts at zero with the learning rate 0.1.

- **The cost of each weight** is `0.5 × strength × best²`: `0.5 × 4 × 0.25 = 0.5`,
  `0.5 × 1 × 1 = 0.5`, and `0.5 × 9 × 0 = 0`.
- **A free ticket.** Delete the third weight. The loss does not rise, although the third
  weight has the strongest feature of the three. The labels never asked for it.
- **Size against cost.** The first weight is half the size of the second, and the two cost
  the same, because the first has four times the strength.
- **Training.** Each step multiplies the gap of a weight from its best value by
  `1 − 0.1 × strength`: 0.6, 0.9 and 0.1. After 10 steps the first weight is
  `0.5 × (1 − 0.6¹⁰) = 0.497` and the second is `1 × (1 − 0.9¹⁰) = 0.651`. The third stays
  at zero.
- **The ticket alone.** Train only the first two weights, from the same start. Nothing in
  the step of one weight mentions another weight, so after 10 steps they are 0.497 and
  0.651 again.
- **Stopped early, size misleads the other way.** After 2 steps the weights are
  `0.5 × (1 − 0.36) = 0.32` and `1 × (1 − 0.81) = 0.19`. The second weight is now the
  smaller one. It is the slower one, and its best value is the larger.

## 4. Which weights to delete

### Theorem 1 (a swap towards a lower strength times weight squared never raises the cost)

> Take a set of deleted weights. Swap one of them for a kept weight that has a lower
> `strength × weight²`. The cost does not rise. And if every deleted weight's
> `strength × weight²` is at most every kept weight's, no other set of the same size costs
> less (**proved**, for orthogonal features). With equal strengths the smaller of two
> weights is the cheaper one. With unequal strengths it need not be (**proved**).

**Rests on 2 theorems of the repository:** `deleting_weights_costs_half_the_strength_times_the_weight_squared`, `deleting_one_weight_costs_half_its_strength_times_its_square`.

```lean
theorem swapping_a_deleted_weight_for_one_that_costs_less_lowers_the_cost
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights)
    {swapped_out swapped_in : Weights}
    (was_deleted : swapped_out ∈ deleted)
    (was_kept : swapped_in ∉ deleted)
    (costs_less :
      strengths swapped_in * best_weights swapped_in ^ 2
        ≤ strengths swapped_out * best_weights swapped_out ^ 2) :
    let swapped := insert swapped_in (deleted.erase swapped_out)
    let cost_after_the_swap :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS swapped best_weights)
    let cost_before_the_swap :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS deleted best_weights)
    cost_after_the_swap ≤ cost_before_the_swap := by
```

*Read aloud:* if `swapped_out` is deleted and `swapped_in` is kept, and `swapped_in` has
the lower strength times weight squared, then the cost of the set with the two swapped is
at most the cost of the set before.

```lean
theorem with_equal_strengths_the_smaller_weight_is_the_cheaper_one_to_delete
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    {smaller larger : Weights}
    (strengths_nonneg : 0 ≤ strengths smaller)
    (same_strength : strengths smaller = strengths larger)
    (weight_is_smaller : |best_weights smaller| ≤ |best_weights larger|) :
    let cost_of_the_smaller :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {smaller} best_weights)
    let cost_of_the_larger :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {larger} best_weights)
    cost_of_the_smaller ≤ cost_of_the_larger := by
```

*Read aloud:* two weights with the same strength: the one that is smaller in size costs no
more to delete.

```lean
theorem with_unequal_strengths_the_smaller_weight_can_be_the_dearer_one_to_delete :
    let strengths : Fin 2 → ℝ := ![100, 1]
    let best_weights : Fin 2 → ℝ := ![1 / 5, 1]
    let cost_of_the_smaller :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {0} best_weights)
    let cost_of_the_larger :=
      GET_LOSS_ABOVE_THE_BEST strengths best_weights
        (DELETE_WEIGHTS {1} best_weights)
    |best_weights 0| < |best_weights 1|
      ∧ cost_of_the_smaller = 2
      ∧ cost_of_the_larger = 1 / 2 := by
```

*Read aloud:* the two weights of Section 1. The first is the smaller, deleting it costs 2,
and deleting the other costs a half.

**Idea of the proof.** The cost of a set is a sum with one term for each deleted weight
(Theorem 3). A swap takes one term out and puts a smaller one in. For equal strengths the
terms are the squares of the weights times one number, and squaring keeps the order of
sizes. For unequal strengths the example is two numbers.

![Two panels. The loss after deleting more and more of 50 weights, smallest size first and smallest cost first. With equal strengths the two curves are one curve. With unequal strengths the size order is higher almost everywhere in between.](magnitude-against-cost.png)

*Graph of Theorem 1, **measured** by the sections C3 and C4 of
[`lottery_ticket.ipynb`](lottery_ticket.ipynb). A least-squares model of 50 orthogonal features. The loss after deleting `k` weights at the fitted weights, by smallest size first (blue) and by smallest `strength × weight²` first (green, dashed). Left: equal strengths, where the two orders are the same order (rank correlation 1). Right: strengths drawn from a lognormal with sigma 1.5, where the size order pays more at 47 of the 51 values of `k` and never pays less. For 12 weights and 6 deleted, the lowest cost over all 924 sets is that of the 6 with the lowest `strength × weight²`.*

Cutting the smallest weights is therefore a rule for normalised features. It is the rule
of [@han2015learning]. The rule with the strength in it is Optimal Brain Damage
([@lecun1989optimal], **recollected**), and Theorem 3 is its formula.

**When the features overlap, ranking single weights is not enough.** The follow-up takes
orthogonality away and searches all sets.

### The cheapest set

> Rank the weights by `strength × weight²` and delete the lowest ones. With orthogonal
> features, no other set of that many weights costs less (**proved**).

**Rests on 1 theorem of the repository:** `deleting_weights_costs_half_the_strength_times_the_weight_squared`.

```lean
theorem the_cheapest_weights_make_the_cheapest_ticket_of_their_size
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted other_deleted : Finset Weights)
    (the_two_sets_have_the_same_size : deleted.card = other_deleted.card)
    (each_deleted_weight_costs_no_more_than_each_kept_one :
      ∀ i ∈ deleted, ∀ j ∉ deleted,
        strengths i * best_weights i ^ 2 ≤ strengths j * best_weights j ^ 2) :
    GET_LOSS_ABOVE_THE_BEST strengths best_weights (DELETE_WEIGHTS deleted best_weights)
      ≤ GET_LOSS_ABOVE_THE_BEST strengths best_weights
          (DELETE_WEIGHTS other_deleted best_weights) := by
```

*Read aloud:* take two sets of the same size. If every weight in the first has a
`strength × weight²` at most that of every weight outside it, then deleting the first
costs no more than deleting the second.

**Why it is true.** The cost of a set is the sum of the costs of its weights. Leave out the
weights the two sets share: what remains has the same number on each side, and each
remaining weight of the first is no dearer than each remaining weight of the second.

![Two panels. Left: for the first of 200 models, the rise of the loss for all 924 sets of 6 weights, sorted, with orthogonal and with overlapping features; the set ranked by strength times weight squared is marked at the cheap end of each. Right: for each of 200 models, the cost of the ranked set against the cheapest of the other 923 sets; every orthogonal point is on or under the line of equality, and many overlapping points are above it.](cheapest-set-against-all-others.png)

*Graph of the cheapest set, **measured** by F8 of [`lottery_ticket_followup.ipynb`](lottery_ticket_followup.ipynb), predictions in [`PREDICTIONS-lottery-ticket-followup-2.md`](PREDICTIONS-lottery-ticket-followup-2.md): 200 least-squares models of 12 weights, no retraining, one seed. With orthogonal features the ranked set was beaten in none of the models, for 3, 6 and 9 deleted. With a cosine of 0.5 between every pair of features (control) it was beaten in 51, 58 and 83. With orthogonal features but the dearest deleted weight swapped for the dearest kept one, so that the hypothesis fails, the set was beaten in all 200.*

> **Key takeaway.** With orthogonal features, ranking the weights one by one finds the cheapest ticket of each size. With overlapping features it can miss.

### The control for the formula

![Two panels. Left: the measured rise of the loss against half the sum of strength times weight squared for 200 random sets; with orthogonal features the points lie on the line of equality, with overlapping features they scatter around it. Right: a histogram of the loss of the set ranked by strength times weight squared over the loss of the cheapest of all sets, for overlapping features: most models at 1, a tail up to more than 3.](deleting-with-overlapping-features.png)

*The control for Theorems 1 and 3, **measured** by F1 and F2 of [`lottery_ticket_followup.ipynb`](lottery_ticket_followup.ipynb): 200 least-squares models of 12 weights with 6 deleted, no retraining, one seed. Orthogonal features (blue): the rise of the loss is the formula to 1e-15, and the ranked set is the cheapest of all 924 in all 200. Features with the cosine 0.5 between every pair (orange): the formula is out by more than 1% in 199, and the ranked set is not the cheapest in 66; in the worst it loses 3.4 times as much as the cheapest set (the histogram stops at its 98th percentile). For the swap itself, 1 000 random swaps for a cheaper weight never raised the cost and 1 000 for a dearer one always did.*

> **Key takeaway.** With orthogonal features, delete the lowest `strength × weight²`; with equal strengths that means smaller. With overlapping features no ranking of single weights is safe (**measured**).

## 5. When a ticket is free

### Theorem 2 (a ticket is free exactly when each deleted weight is zero or has no strength)

> Deleting a set of weights adds no loss if and only if each deleted weight is zero at its
> trained value or has a feature of length zero. And along a direction of the labels where
> the dropped weights have no strength, the pruned model and the whole model that start with the
> same error along it keep the same error at every step of training (**proved**).

**Rests on 5 theorems of the repository:** `deleting_weights_costs_half_the_strength_times_the_weight_squared`, `each_direction_runs_on_its_own_clock`, `one_step_shrinks_one_direction`, `gradient_step_changes_residual_by_the_kernel`, `kernel_is_symmetric`.

```lean
theorem a_ticket_is_free_exactly_when_each_deleted_weight_is_zero_or_has_no_strength
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights)
    (strengths_nonneg : ∀ i, 0 ≤ strengths i) :
    let ticket := DELETE_WEIGHTS deleted best_weights
    let cost_of_the_ticket := GET_LOSS_ABOVE_THE_BEST strengths best_weights ticket
    cost_of_the_ticket = 0
      ↔ ∀ i ∈ deleted, strengths i = 0 ∨ best_weights i = 0 := by
```

*Read aloud:* with strengths that are not negative, the cost of the ticket is zero exactly
when, for every deleted weight, its strength is zero or its best value is zero.

```lean
theorem winning_ticket
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    (labels : Outputs)
    (learning_rate : ℝ)
    {direction : Outputs}
    {kept_strength : ℝ}
    (kept_stretches :
      kept_predict (adjoint kept_predict direction)
        = kept_strength • direction)
    (dropped_kills_direction :
      dropped_predict (adjoint dropped_predict direction) = 0)
    {kept_weights : KeptWeights}
    {whole_weights : WholeWeights}
    (same_start_error :
      inner ℝ direction
          (GET_RESIDUAL (kept_predict : KeptWeights →ₗ[ℝ] Outputs) labels
            kept_weights)
        = inner ℝ direction
          (GET_RESIDUAL (whole_predict : WholeWeights →ₗ[ℝ] Outputs) labels
            whole_weights))
    (step_count : ℕ) :
    let kept_linear : LinearPredictor KeptWeights Outputs := kept_predict
    let whole_linear : LinearPredictor WholeWeights Outputs := whole_predict
    let kept_trained  :=
      (TAKE_GRADIENT_STEP kept_predict labels learning_rate)^[step_count]
        kept_weights
    let whole_trained :=
      (TAKE_GRADIENT_STEP whole_predict labels learning_rate)^[step_count]
        whole_weights
    let kept_error  := inner ℝ direction
      (GET_RESIDUAL kept_linear labels kept_trained)
    let whole_error := inner ℝ direction
      (GET_RESIDUAL whole_linear labels whole_trained)
    kept_error = whole_error := by
```

*Read aloud:* the whole kernel is the sum of the kept kernel and the dropped kernel. If the
dropped kernel sends `direction` to zero and the two models start with the same error
along it, they have the same error along it after any number of steps.

**Idea of the proof.** The cost is a sum of terms that are not negative, so it is zero
only when every term is, and a term `strength × weight²` is zero only when one of its two
factors is. For the second statement: the whole model stretches the direction by the sum
of the two strengths, the dropped one is zero, so both models multiply their error along
the direction by the same factor at every step.

![Two panels. Left: the measured rise of the loss for 200 random sets of deleted weights against half the sum of strength times weight squared, all on the line of equality. Right: the rise of the loss as weights are deleted one at a time, flat at zero for the 40 weights the labels do not use and rising for the 10 they use.](deleting-cost-formula.png)

*Graph of Theorems 2 and 3, **measured** by the sections C1 and C2 of
[`lottery_ticket.ipynb`](lottery_ticket.ipynb). Left: a least-squares model with 50 orthogonal features of unequal lengths and 200 labels. For 200 random sets of deleted weights, the rise of the loss measured from the fit (blue) against `0.5 × Σ strength × weight²` (the green line is equality). The largest relative gap is 8e-12. Right: labels built from 10 of the 50 features. Deleting the 40 unused weights, one at a time, raises the loss by nothing (measured: −5e-29). Each of the 10 used weights then raises it, by at least 0.015.*

So a winning ticket is not a small network that is as good in every way. It is a small
network that holds every weight the labels use. The deleted weights were zero after
training, or pointed where the data never looks. That removes the puzzle of the first
paragraph: pruning costs in general, and it costs nothing when what is cut carried
nothing.

> **Key takeaway.** A deleted weight is free only if its value or its strength is zero. A strong feature is no reason to keep a weight that the labels never used.

## 6. What deleting costs

### Theorem 3 (deleting weights costs half the strength times the weight squared)

> At the trained weights, deleting a set of weights raises the loss by
> `0.5 × Σ strength × weight²` over the deleted weights (**proved**).

**Rests on no other theorem of the repository.**

```lean
theorem deleting_weights_costs_half_the_strength_times_the_weight_squared
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights) :
    let ticket := DELETE_WEIGHTS deleted best_weights
    let cost_of_the_ticket := GET_LOSS_ABOVE_THE_BEST strengths best_weights ticket
    let summed_cost := ∑ i ∈ deleted, strengths i * best_weights i ^ 2 / 2
    cost_of_the_ticket = summed_cost := by
```

*Read aloud:* the loss above the best, at the best weights with the set deleted, is the
sum over the deleted weights of the strength times the best weight squared, halved.

**Idea of the proof.** The loss above the best has one term for each weight. For a kept
weight the term is zero, because the weight is still at its best value. For a deleted
weight the gap from the best value is the weight itself.

![Two panels of bars. Left: twelve weights sorted by cost, each with a grey bar for its size and an orange bar for its cost; the six cheapest are shaded, and a mark shows the six smallest, which are not the same six. Right: the two weights of Section 1: the weight 0.2 costs 2 and the weight 1 costs 0.5.](lottery-ticket-diagram.png)

*Diagram of Theorems 1 and 3, drawn by the notebook. Left: 12 weights with unequal strengths, sorted by cost. Grey: the size of the weight. Orange: its cost, `0.5 × strength × weight²`. The shaded part holds the 6 cheapest, and the triangles mark the 6 smallest. The two sets differ in one weight each (weight 7 is cheap and not small, weight 9 is small and not cheap), and deleting the 6 smallest costs 0.209 where the 6 cheapest cost 0.187. Right: the example of Section 1. The numbers are formulas (Theorem 3), drawn for one random set of weights.*

This is the saliency of Optimal Brain Damage ([@lecun1989optimal], **recollected**), which
assumes what this model has: a Hessian with nothing off its diagonal, at a minimum of the
loss. Section 7 is what happens off the diagonal.

The formula needs orthogonal features: the control in Section 4 takes that away.

> **Key takeaway.** At a fitted model with orthogonal features, the price of a set of weights is a sum, one term for each weight.

## 7. What retraining wins back

### Theorem 4 (nothing with orthogonal features, and nearly everything for two weights that share a job)

> With orthogonal features, no retraining of the kept weights brings the loss under the
> cost of Theorem 3. With two weights that do the same job it is the other way: deleting
> one costs `(1 + difference_cost) / 8` before the other is retrained and
> `difference_cost / (2 × (1 + difference_cost))` after (**proved**).

**Rests on no other theorem of the repository.**

```lean
theorem retraining_a_ticket_wins_nothing_back_when_the_features_are_orthogonal
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Finset Weights)
    (strengths_nonneg : ∀ i, 0 ≤ strengths i)
    (retrained : Weights → ℝ)
    (deleted_stay_zero : ∀ i ∈ deleted, retrained i = 0) :
    let ticket := DELETE_WEIGHTS deleted best_weights
    let cost_of_the_ticket := GET_LOSS_ABOVE_THE_BEST strengths best_weights ticket
    let cost_after_retraining := GET_LOSS_ABOVE_THE_BEST strengths best_weights retrained
    cost_of_the_ticket ≤ cost_after_retraining := by
```

*Read aloud:* any weights that are zero on the deleted set have a loss at least the cost of
the ticket.

```lean
theorem retraining_the_other_weight_wins_back_all_but_the_difference_cost
    {difference_cost : ℝ}
    (difference_cost_nonneg : 0 ≤ difference_cost) :
    let retrained := 1 / (1 + difference_cost)
    let cost_after_retraining := difference_cost / (2 * (1 + difference_cost))
    GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost retrained 0 = cost_after_retraining
      ∧ ∀ first,
          cost_after_retraining
            ≤ GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost first 0 := by
```

*Read aloud:* with the second weight deleted, the loss at `first = 1 / (1 + difference_cost)`
is `difference_cost / (2 × (1 + difference_cost))`, and the loss at any other value of the
first weight is at least that.

```lean
theorem deleting_one_of_two_weights_that_share_a_job_costs_an_eighth_of_one_plus_the_difference_cost
    (difference_cost : ℝ) :
    let loss_at_the_best := GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost (1 / 2) (1 / 2)
    let loss_after_deleting := GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB difference_cost (1 / 2) 0
    loss_at_the_best = 0 ∧ loss_after_deleting = (1 + difference_cost) / 8 := by
```

*Read aloud:* at a half each the loss is zero, and with the second weight deleted there it
is `(1 + difference_cost) / 8`.

**Idea of the proof.** Orthogonal features: a deleted weight pays its term whatever the
others do, and a kept weight pays a term that is not negative. Two weights that share a
job: the loss is half of `(first + second − 1)² + difference_cost × (first − second)²`.
With the second weight at zero it is a parabola in the first, and completing the square
gives its lowest point.

**With numbers.** Take `difference_cost = 0.01`. Each weight is a half, and its cost by
Theorem 3 is `1.01 / 8 = 0.126`. After the other weight is retrained to 0.99 the loss is
`0.01 / 2.02 = 0.005`. The cost of the weight alone overstated the loss 25 times. The
weight was nearly free, because the other weight could take over its job.

![Two panels. Left: for two weights that share a job, the loss after deleting one, before and after the other is retrained, against the difference cost: flat near an eighth before, and proportional to the difference cost after. Right: for 20 random Hessians, the cost of each weight after retraining lies on the line of the Optimal Brain Surgeon formula, and the cost before retraining lies above it.](two-weights-one-job.png)

*Graph of Theorem 4, **measured** by the sections C5, C7 and C8 of
[`lottery_ticket.ipynb`](lottery_ticket.ipynb). Left: two weights that share a job. Orange: the loss after deleting one, `(1 + d) / 8`. Blue: the lowest loss over the other weight, found on a grid of 200 001 values. Green: the formula `d / (2 (1 + d))`; the grid agrees to 2e-11. Right: 20 random positive definite Hessians of 20 weights. Blue: the lowest loss with one weight held at zero, by a constrained solve, against the formula `best² / (2 [H⁻¹]_qq)` (green line; relative gap 2e-14 over 400 weights). Grey: the cost of the same weight before retraining, `0.5 × H_qq × best²`, which is above the retrained cost for every weight, by a median factor of 10. With orthogonal features (not drawn) gradient descent on the kept weights for 2 000 steps ended at the cost of the ticket to 6e-14 and never went under it.*

### Theorem 4b (for any Hessian, the price after retraining is the weight squared over twice its entry in the inverse Hessian)

> Take a quadratic loss with a positive definite Hessian, at its minimum. Delete one weight
> and move all the others to the lowest loss. The loss is the weight squared over twice the
> diagonal entry of the inverse Hessian at that weight (**proved**). This is Optimal Brain
> Surgeon ([@hassibi1992second]).

```lean
theorem the_loss_after_the_best_retraining_is_the_weight_squared_over_twice_its_inverse_hessian_entry
    (hessian : Matrix Weights Weights ℝ)
    (hessian_is_positive_definite : hessian.PosDef)
    (best_weights : Weights → ℝ)
    (deleted : Weights) :
    let retrained := GET_RETRAINED_WEIGHTS hessian best_weights deleted
    let inverse_entry := hessian⁻¹ deleted deleted
    let cost_after_retraining := best_weights deleted ^ 2 / (2 * inverse_entry)
    retrained deleted = 0
      ∧ GET_QUADRATIC_LOSS_ABOVE_THE_BEST hessian best_weights retrained = cost_after_retraining
      ∧ ∀ weights : Weights → ℝ, weights deleted = 0 →
          cost_after_retraining
            ≤ GET_QUADRATIC_LOSS_ABOVE_THE_BEST hessian best_weights weights := by
```

*Read aloud:* the retrained weights are zero at the deleted place, their loss is the weight
squared over twice the inverse entry, and no weights with that place at zero do better.

**Why it is true.** Move the other weights along the column of the inverse Hessian that
belongs to the deleted weight. Every other way of meeting the constraint adds a part that is
zero at the deleted weight, and that part only adds loss. The measurement above checked the
formula on 20 random Hessians before it was proved. It is for one deleted weight; several at
once need the block of the inverse Hessian, which is not proved here. For the two weights it
gives the same number as the theorem above.

> **Key takeaway.** Retraining wins back what other weights can take over: nothing with orthogonal features, nearly everything for two weights that share a job.

## 8. A ticket trained alone

### Theorem 5 (a ticket trained alone takes the path it took inside the whole model)

> Train the whole model from some starting weights. Train the ticket alone from the same
> starting weights, with the deleted weights at zero. At every step every kept weight has
> the same value in both. And for each weight, the difference between two runs from two
> starts is multiplied by `1 − learning_rate × strength` at every step (**proved**). So if
> `0 < learning_rate × strength < 2` for each kept weight, the difference goes to zero and
> the start does not matter in the end (**argued** from the formula; measured below). A
> weight with no strength keeps its start for ever.

**Rests on 1 theorem of the repository:** `each_weight_closes_its_gap_on_its_own_clock`.

```lean
theorem a_ticket_trained_alone_takes_the_path_it_took_inside_the_whole_model
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (deleted : Finset Weights)
    (start : Weights → ℝ)
    (step_count : ℕ)
    {kept_weight : Weights}
    (is_kept : kept_weight ∉ deleted) :
    let whole_trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] start
    let ticket_trained :=
      (TAKE_STEP_ON_THE_TICKET deleted strengths best_weights learning_rate)^[step_count]
        (DELETE_WEIGHTS deleted start)
    ticket_trained kept_weight = whole_trained kept_weight := by
```

*Read aloud:* for a kept weight, its value after `step_count` steps on the ticket alone is
its value after `step_count` steps inside the whole model.

```lean
theorem two_starts_of_a_ticket_end_a_shrinking_distance_apart
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (start other_start : Weights → ℝ)
    (step_count : ℕ)
    (weight : Weights) :
    let trained := (TAKE_STEP strengths best_weights learning_rate)^[step_count] start
    let other_trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] other_start
    let share_left := (1 - learning_rate * strengths weight) ^ step_count
    trained weight - other_trained weight
      = share_left * (start weight - other_start weight) := by
```

*Read aloud:* the difference of one weight between two runs is its difference at the start
times the share left.

```lean
theorem each_weight_closes_its_gap_on_its_own_clock
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (start : Weights → ℝ)
    (step_count : ℕ)
    (weight : Weights) :
    let trained := (TAKE_STEP strengths best_weights learning_rate)^[step_count] start
    let gap_after := trained weight - best_weights weight
    let share_left := (1 - learning_rate * strengths weight) ^ step_count
    let gap_before := start weight - best_weights weight
    gap_after = share_left * gap_before := by
```

*Read aloud:* the gap of a weight from its best value after `step_count` steps is the
share left times the gap at the start.

```lean
theorem a_weight_started_at_zero_is_its_best_value_times_the_share_trained
    (strengths : Weights → ℝ)
    (best_weights : Weights → ℝ)
    (learning_rate : ℝ)
    (step_count : ℕ)
    (weight : Weights) :
    let trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] (fun _ => 0)
    let share_trained := 1 - (1 - learning_rate * strengths weight) ^ step_count
    trained weight = best_weights weight * share_trained := by
```

*Read aloud:* a weight started at zero is its best value times one minus the share left.

**Idea of the proof.** The step of one weight uses its own strength, its own value and its
own best value, and nothing else. So a weight cannot tell whether the other weights are
there. One step multiplies its gap by `1 − learning_rate × strength`, and the rest is
counting steps.

![Two panels. Left: the paths of three kept weights over 200 steps in the whole model and in the ticket trained alone lie on top of each other. Right: the distance between two starts of a ticket falls on a straight line in a log plot, fast for a strong weight and slowly for a weak one.](ticket-trained-alone.png)

*Graph of Theorem 5, **measured** by the section C6 of
[`lottery_ticket.ipynb`](lottery_ticket.ipynb). Left: three kept weights over 200 steps of gradient descent, inside the whole model (purple lines) and in the ticket trained alone from the same start (blue markers). The largest difference over all kept weights and steps is exactly zero. Grey: one deleted weight, as it trains in the whole model. Right: the distance between two starts of the same ticket for a strong weight (`learning_rate × strength = 0.10`) and a weak one (0.02), measured (blue) and the formula `(1 − learning_rate × strength)^t` (green), which agree to 1e-15.*

**Why small weights mark the weights to cut.** The last statement says when. A weight started near zero is small after training
for one of two reasons: its best value is small, or its clock is slow and training
stopped early. With equal strengths every clock is the same, and then small means a small
best value, which means cheap (Theorem 1). (The step from equal clocks to the same order
is **argued** from the statement above, and measured below; it is not a Lean theorem.)
With unequal strengths a weight can be small
because it is slow, and such a weight is not cheap: it has not arrived yet (the last line
of Section 3).

**Why the start matters in a real network is not in this model.** Here the ticket does as
well from any start. The lottery ticket paper found that a ticket trained from new random
weights does worse ([@frankle2019lottery], **recollected**), and Section 11 measures both.
The difference is what this model lacks: features that move during training. With fixed
features the mask is all there is to a ticket (**measured** on random features, three
seeds). With features that move, the start matters through the signs of the starting
weights (**measured**, three seeds, Section 11); why the signs matter is **open**.

**What the theorem needs.** Three controls, each taking one condition away.

![Three panels. Left: the largest difference between a ticket trained alone and the same weights inside the whole model, zero for orthogonal features and up to 0.26 for overlapping ones. Middle: the distance between two starts over 200 steps: it falls when rate times strength is 0.1 or 1.9, stays put at 0 and grows at 2.1. Right: the rank correlation between the size of a weight during training and the size of its best value: 1 at every step for equal strengths, lower for unequal ones.](what-a-ticket-alone-needs.png)

*The controls for Theorem 5, **measured** by F3 to F5 of [`lottery_ticket_followup.ipynb`](lottery_ticket_followup.ipynb), one seed. Left: 12 weights, 6 deleted, 200 steps. With orthogonal features the largest difference is 4e-16; with a cosine of 0.5 between every pair it reaches 0.26. Middle: after 200 steps the distance between two starts is 7e-10 of its start at `rate × strength` 0.1 and 1.9 (the two curves lie on each other), exactly 1 at 0 and 1.9e8 at 2.1. Right: 50 weights started at zero. With equal strengths the order of the sizes is the order of the best sizes at every step; with lognormal strengths (sigma 1.5) the rank correlation is 0.56 at step 5 and 0.93 at step 200.*

> **Key takeaway.** In this model the mask decides everything and the start nothing, but only with orthogonal features, some strength in every weight and a learning rate below `2 / strength`.

## 9. What pruning does to a direction of the labels

### Theorem 6 (strengths add, so pruning slows a direction down and moves the fit farther)

> Split the weights into kept and dropped. Along a direction of the labels that both parts
> stretch, the strength of the whole model is the sum of the two strengths. So, if
> `learning_rate × whole_strength ≤ 1`, the pruned model has at least as large a share of
> its error left at every step. If both parts also have tight features (every direction of
> the outputs has the same strength, `kept_strength` or `dropped_strength`) and the two
> models start with the same error, the travel of the pruned model times `√kept_strength`
> is the travel of the whole model times `√(kept_strength + dropped_strength)`
> (**proved**).

**Rests on 6 theorems of the repository:** `HAS_TIGHT_FEATURES.whole_model_has_tight_features`, `HAS_TIGHT_FEATURES.travel_equals_residual_over_root_of_squared_length`, `outputs_change_at_most_root_of_squared_length_times_step`, `pulling_back_scales_the_squared_length`, `strong_directions_first`, `larger_rate_leaves_a_smaller_share`.

```lean
theorem pruning_moves_the_fit_farther
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (kept_strength_pos : 0 < kept_strength)
    (dropped_strength_nonneg : 0 ≤ dropped_strength)
    (kept_tight : HAS_TIGHT_FEATURES kept_predict kept_strength)
    (dropped_tight : HAS_TIGHT_FEATURES dropped_predict dropped_strength)
    (labels : Outputs)
    {kept_weights : KeptWeights}
    {whole_weights : WholeWeights}
    (same_start_residual :
      GET_RESIDUAL (kept_predict : KeptWeights →ₗ[ℝ] Outputs) labels
          kept_weights
        = GET_RESIDUAL (whole_predict : WholeWeights →ₗ[ℝ] Outputs) labels
          whole_weights) :
    let kept_linear : LinearPredictor KeptWeights Outputs := kept_predict
    let whole_linear : LinearPredictor WholeWeights Outputs := whole_predict
    let whole_strength := kept_strength + dropped_strength
    let kept_travel    := GET_TRAVEL kept_linear labels kept_weights
    let whole_travel   := GET_TRAVEL whole_linear labels whole_weights
    let pruned_side    := kept_travel * √kept_strength
    let whole_side     := whole_travel * √whole_strength  -- travel is error over `√strength`
    pruned_side = whole_side := by
```

*Read aloud:* with tight features of strengths `kept_strength` and `dropped_strength` and
the same error at the start, the travel of the pruned model times the root of its strength
equals the travel of the whole model times the root of the whole strength.

```lean
theorem pruning_slows_a_direction_down
    {learning_rate : ℝ}
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (dropped_strength_nonneg : 0 ≤ dropped_strength)
    (whole_rate_le_one :
      learning_rate * (kept_strength + dropped_strength) ≤ 1)
    (step_count : ℕ) :
    let whole_strength := kept_strength + dropped_strength
    let whole_share    := (1 - learning_rate * whole_strength) ^ step_count
    let pruned_share   := (1 - learning_rate * kept_strength) ^ step_count
    whole_share ≤ pruned_share := by
```

*Read aloud:* the share of the error left after `step_count` steps is at most as large for
the whole model as for the pruned model.

```lean
theorem strengths_add
    (kernel_is_sum : IS_KERNEL_SUM whole_predict kept_predict dropped_predict)
    {direction : Outputs}
    {kept_strength : ℝ}
    {dropped_strength : ℝ}
    (kept_stretches :
      kept_predict (adjoint kept_predict direction)
        = kept_strength • direction)
    (dropped_stretches :
      dropped_predict (adjoint dropped_predict direction)
        = dropped_strength • direction) :
    let whole_strength := kept_strength + dropped_strength
    let whole_kernel   := whole_predict (adjoint whole_predict direction)
    let stretched      := whole_strength • direction
    whole_kernel = stretched := by
```

*Read aloud:* if the kept kernel stretches `direction` by `kept_strength` and the dropped
kernel by `dropped_strength`, the whole kernel stretches it by their sum.

**Idea of the proof.** Features side by side add their kernels, which is the meaning of
"the whole model" here. A larger strength is a faster clock
([Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)).
Travel is the error over the root of the strength
([Travel](../../why-networks-obey-it/travel/README.md)), so the two travels differ by the
root of the ratio of the strengths.

**With numbers.** With tight features, prune to a tenth of the strength and the fit is `√10 = 3.2` times
farther. Prune weights with no strength along the labels and it is no farther at all,
which is Theorem 2 again.

![Two panels. Left: the share of the error left along a direction against the step, falling faster for the whole model than for the pruned model, and the same for both when the dropped weights have no strength. Right: the travel of the pruned model over the travel of the whole model against the dropped strength over the kept strength, on the square root curve.](pruning-a-direction.png)

*Graph of Theorem 6, **measured** by the section C11 of
[`lottery_ticket.ipynb`](lottery_ticket.ipynb). Outputs of dimension 20, 40 kept weights with strength 1 and 60 dropped weights. Left: the share of the error left along a direction, for the whole model with dropped strength 2 (purple), the pruned model (blue) and the whole model with dropped strength 0 (grey crosses, on the pruned one). Green: `(1 − learning_rate × strength)^t`; the measured shares agree to 8e-16. Right: the travel of the pruned model over the travel of the whole model, measured with a pseudo-inverse (blue), and the formula `√(1 + dropped / kept)` (green), to 3e-16. This check was added after the predictions file was written and before any result was seen.*

**What the theorem needs.** Take tight features away and there is no one ratio; take the
bound on the learning rate away and the order of the two speeds can reverse.

![Two panels. Left: a histogram over 200 label vectors of the travel of the pruned model over that of the whole model, spread from 1.6 to 3.7 with random features, against a single line at the root of 3 for tight features. Right: the error left after 10 steps: the whole model is far lower when rate times total strength is 0.9 and far higher at 2.5.](pruning-without-equal-strengths.png)

*The controls for Theorem 6, **measured** by F6 and F7 of [`lottery_ticket_followup.ipynb`](lottery_ticket_followup.ipynb), one seed. Left: outputs of dimension 20, 40 kept and 60 dropped weights. With tight features of strengths 1 and 2 the ratio of travels is `√3` for all 200 label vectors, to 1e-15. With random Gaussian features of the same total sizes it runs from 1.58 to 3.67. Right: kept strength 1, dropped strength 2. At `rate × 3 = 0.9` the whole model has 1e-10 of its error left and the pruned one 0.028; at 2.5 the whole model has 58 times its starting error and the pruned one 2e-8.*

> **Key takeaway.** Dropping strength makes a direction slower and its fit farther. The exact factor, the root of the ratio, is for tight features only.

## 10. Two layers

### Theorem 7 (deleting one weight can take the feature of another, and the size of a weight is not a property of the function)

> The smallest network with two layers has the output `outer × inner × input`. The feature
> of the outer weight is `inner × input`. Delete the inner weight and the outer weight has
> no feature left: the kernel of the pruned model is zero where the kept part of the whole
> kernel is not. And multiplying the outer weight by a number while dividing the inner
> weight by it changes no output, and makes the inner weight as small as you like
> (**proved**).

**Rests on 2 theorems of the repository:** `the_feature_of_the_outer_weight_is_the_inner_weight_times_the_input`, `rescaling_a_unit_changes_no_output`.

```lean
theorem deleting_the_inner_weight_leaves_the_outer_weight_no_feature
    (outer : ℝ)
    {inner input : ℝ}
    (inner_ne_zero : inner ≠ 0)
    (input_ne_zero : input ≠ 0) :
    let kept_part_of_the_whole_kernel := (inner * input) ^ 2
    let output_of_the_pruned_model := fun outer_weight => GET_TWO_LAYER_OUTPUT outer_weight 0 input
    0 < kept_part_of_the_whole_kernel
      ∧ (∀ outer_weight, output_of_the_pruned_model outer_weight = 0)
      ∧ HasDerivAt output_of_the_pruned_model 0 outer := by
```

*Read aloud:* with an inner weight and an input that are not zero, the kept part of the
whole kernel is above zero, the pruned model gives zero for every outer weight, and the
slope of its output in the outer weight is zero.

```lean
theorem rescaling_a_unit_makes_its_inner_weight_as_small_as_you_like
    (outer inner : ℝ)
    {bound : ℝ}
    (bound_pos : 0 < bound) :
    ∃ scale : ℝ, 0 < scale
      ∧ |inner / scale| < bound
      ∧ ∀ input,
          GET_TWO_LAYER_OUTPUT (scale * outer) (inner / scale) input
            = GET_TWO_LAYER_OUTPUT outer inner input := by
```

*Read aloud:* for any bound above zero there is a scale above zero that puts the inner
weight under the bound and changes no output.

```lean
theorem the_feature_of_the_outer_weight_is_the_inner_weight_times_the_input
    (outer inner input : ℝ) :
    HasDerivAt (fun outer_weight => GET_TWO_LAYER_OUTPUT outer_weight inner input)
      (inner * input) outer := by
```

*Read aloud:* the slope of the output in the outer weight is the inner weight times the
input.

```lean
theorem rescaling_a_unit_changes_no_output
    (outer inner input : ℝ)
    {scale : ℝ}
    (scale_ne_zero : scale ≠ 0) :
    GET_TWO_LAYER_OUTPUT (scale * outer) (inner / scale) input
      = GET_TWO_LAYER_OUTPUT outer inner input := by
```

*Read aloud:* the output with the outer weight times `scale` and the inner weight over
`scale` is the output before.

**Idea of the proof.** The output is linear in the outer weight, and its slope is what the
outer weight is multiplied by. With the inner weight at zero that is zero. The two scales
cancel in the product.

Two things follow for a network with more than one layer.

- **Kernels do not subtract.** Theorems 2 and 6 take the whole kernel to be the kept
  kernel plus the dropped one. That holds for weights side by side. For weights in a
  chain, deleting one changes the features of the others, so the kernel of the pruned
  network is not the kept part of the whole kernel. The smallest example shows it
  (**proved**).
- **Size is not a property of the function.** A rule that ranks single weights by size
  can give different tickets for two networks that compute the same function (**argued**
  from the theorem; measured below). The product
  of the weights along a path does not change under the rescaling (**recollected**: the
  path norm, [@neyshabur2015path]). A network with ReLU units has the same rescaling, one
  number for each unit ([Symmetry](../../connection-to-regularisation-losses-and-games/symmetry/README.md)).

![Two panels. Left: a histogram of the sizes of the first-layer weights of the trained network before and after a rescaling of its units that changes no output: the sizes spread out. Right: the test accuracy after deleting the smallest weights, before and after the rescaling: the same up to 40 percent, and far lower after the rescaling at 80 and 90 percent.](two-layers-rescaling.png)

*Graph of Theorem 7, **measured** by the sections C9, C10 and P6 of
[`lottery_ticket.ipynb`](lottery_ticket.ipynb). The trained dense network of Section 11. Each of the 300 units of the first hidden layer has its incoming weights and bias multiplied by a random positive number (from 0.07 to 23) and its outgoing weights divided by it. The outputs on the test set change by 1e-15 of the largest output. Left: the sizes of the first-layer weights before (grey) and after (blue). Right: the test accuracy after deleting the smallest weights of all layers at once, with no retraining, before the rescaling (grey) and after (blue). For the smallest network of the theorem: the slope of the output in the outer weight is `inner × input` to 6e-11, and with the inner weight deleted 100 steps of gradient descent on the outer weight leave the loss at 0.5.*

> **Key takeaway.** In a chain of weights, a deleted weight can silence its neighbour, and the size of one weight can be chosen at will without changing the function.

## 11. What trained networks do

The theorems are about a model that is linear in its weights, and about the smallest
network with two layers. This section is one run on a real network, with the predictions
written first ([`PREDICTIONS-lottery-ticket.md`](PREDICTIONS-lottery-ticket.md)). One seed.

### Tickets, the start and the mask

MNIST, a network of 784, 300, 100 and 10 units with ReLU, Adam, 10 epochs for every
training. A round cuts the 20% smallest of the remaining weights of each hidden layer (10%
of the last layer), puts the kept weights back to their starting values and trains again.
The dense network has a test accuracy of 98.01%.

| hidden weights left | the ticket, rewound | the same mask, new random weights | a random mask, the same start |
|---|---|---|---|
| 100% (dense) | 98.01 | | |
| 32.8% (round 5) | 98.14 | 97.82 | 97.60 |
| 10.7% (round 10) | 98.21 | 97.96 | 97.12 |
| 3.5% (round 15) | 98.10 | 97.29 | 95.36 |
| 1.2% (round 20) | 97.62 | 94.95 | 87.12 |

- **Tickets were found.** At every round up to the eleventh (8.6% left) the ticket is within
  0.3 points of the dense network (predicted: **held**; the lowest is 97.77 at round 1,
  against a line of 97.71). It stays within 0.3 points down to round 17 (2.3% left), and
  from round 10 to round 15 it is above the dense network. This is the finding of the
  lottery ticket paper ([@frankle2019lottery], **recollected**), **measured** here once.
- **The start matters.** At 3.5% left the same mask trained from new random weights is 0.81
  points below the ticket (predicted at least 0.3: **held**), and at 1.2% left it is 2.67
  points below. The model that is linear in its weights says the start does not matter
  (Theorem 5), so this gap is the part of a real network that the model does not have.
- **The mask matters more.** A random mask with the same number of weights in each layer,
  from the same start, is 2.74 points below the ticket at 3.5% left (predicted at least
  0.5: **held**) and 10.5 points below at 1.2%.
- **With fixed features the start does not matter, and the ticket is not free.** A
  random-features model: a frozen first layer of 2 000 ReLU units, and a last layer that is
  trained and pruned in the same way. Its loss is convex in the trained weights. The mask
  from new random weights is within 0.02 points of the mask from its own start at 32.8%,
  10.7% and 3.5% left (96.86 and 96.88, 95.81 and 95.79, 93.03 and 93.03; predicted within
  0.3: **held**). And pruning costs this model from the start: 96.96 dense, 95.81 at 10.7%
  left, 93.03 at 3.5%. The network whose features move lost nothing down to 3.5%. So in
  this run both halves of the lottery ticket, the free ticket and the need for the start,
  appear only where the features move (**measured**, one seed; three seeds below).

![Two panels of test accuracy against the share of weights left. Left, the network: the ticket stays at the dense accuracy down to a few percent, the same mask from new random weights falls below it, and a random mask falls far below. Right, the random-features model: the accuracy falls steadily as weights are cut, and the mask from new random weights lies on the ticket.](tickets-on-mnist.png)

*Tickets on MNIST, **measured** by the sections P1 to P4 of [`lottery_ticket.ipynb`](lottery_ticket.ipynb). Purple: the ticket after each round, rewound to its starting weights. Blue: the same mask trained from new random weights. Grey markers: a random mask trained from the same start. The grey line is the dense network and the band is 0.3 points under it. Left: the network of 784, 300, 100 and 10 units; the random mask at 1.2% left (87.12) is below the axis and drawn as a triangle. Right: the random-features model, where only the last layer is trained and pruned. One seed for every point.*

### Which part of the start matters

The same network and pruning over three seeds, with the mask at 10.7% and at 3.5% of the
hidden weights trained from four other starts
([`lottery_ticket_why_the_start.ipynb`](lottery_ticket_why_the_start.ipynb), predictions
written first). Test accuracy minus that of the dense network, mean of three seeds, in
points (**measured**):

| start of the kept weights | 10.7% left | 3.5% left |
|---|---|---|
| its own (the ticket) | +0.30 | +0.26 |
| new random weights | −0.04 | −0.44 |
| the signs of its own, new sizes | +0.29 | +0.19 |
| the sizes of its own, new signs | +0.08 | −0.63 |
| its own, hidden layers frozen (only the last layer trains) | −12.1 | −22.0 |

![Two panels of bars, test accuracy minus the dense network for five starts of the same mask. At 3.5 percent left the ticket and the signs with new sizes are level with the dense network, new random weights and the sizes with new signs are about half a point lower or more, and with the hidden layers frozen the loss is 22 points.](why-the-start-matters.png)

- The ticket was nowhere more than 0.3 points below the dense network at 10.7% left (it was
  above it in all three seeds, by up to 0.48, so it was not within 0.3 on both sides) and beat new random weights at 3.5% left by 0.6 to 0.8 points in every seed (both
  predicted: **held**).
- **The signs carry the start.** New sizes with the old signs won back 90% of the gap
  between new random weights and the ticket; the old sizes with new signs won back none
  (predicted at least half and under half: **held**). The role of the signs was reported by
  Zhou and others, 2019 [@zhou2019deconstructing] (**recollected**).
- **The kept weights have to move.** With the two hidden layers frozen at the start the
  same mask and start lose 22 points (predicted at least 2: **held**). A sparse frozen
  layer is a poor set of features, and the ticket is good only because training moves it.
- **Fixed random features, three seeds**
  ([`lottery_ticket_fixed_features.ipynb`](lottery_ticket_fixed_features.ipynb)): at 3.5%
  left the mask from new random weights is within 0.04 points of the ticket, and the ticket
  is 3.7 to 4.2 points below the dense last layer (both predicted: **held**).

So the two halves of the lottery ticket go with features that move: the kept weights can
take over the work of the deleted ones only by changing what they compute (**argued** from
the frozen control and the random features), and which way they can change depends on their
signs (**measured**). Why a sign is hard to change in training is **open** here.

### The cost order against the size order

The strength of a weight in a network is not known exactly. The stand-in here is the
diagonal of the Fisher matrix of the trained dense network (5 000 training images, one
label drawn from the model for each). Delete a share of all weights at once, with no
retraining, by smallest size or by smallest `strength × weight²`, and measure the training
loss (0.0140 before any deletion).

| share deleted | by smallest size | by smallest `strength × weight²` |
|---|---|---|
| 20% | 0.0140 | 0.0143 |
| 40% | 0.0147 | 0.0169 |
| 50% | 0.0184 | 0.0195 |
| 60% | 0.0280 | 0.0254 |
| 70% | 0.0553 | 0.0409 |
| 80% | 0.1023 | 0.0808 |
| 90% | 0.3432 | 0.2931 |

The prediction was that the cost order leaves a lower loss at 50% and at 80%. It **failed**
at 50%, where the size order is lower by 0.001, and held at 80%. The cost order is the
better one from 60% up (at 90% the test accuracy is 91.95 against 88.06), and the size
order is the better one up to 50%. So in this network the diagonal cost is the better
guide only when much is cut. Why the size order wins for light pruning is **open**. Two
things the theorem assumes do not hold here: the Hessian of a network is not diagonal
(Theorem 4), and the Fisher diagonal from 5 000 images is an estimate (4.6% of its entries
are exactly zero).

![The training loss after deleting a share of all weights at once, by smallest size and by smallest strength times weight squared. The size order is slightly lower up to 50 percent and the cost order is lower from 60 percent up.](cost-order-on-mnist.png)

*The cost order against the size order on the trained network, **measured** by the section P5 of [`lottery_ticket.ipynb`](lottery_ticket.ipynb). Blue: smallest size first. Green: smallest `strength × weight²` first, with the Fisher diagonal as the strength. One global ranking over the three weight matrices, no retraining, one network and one seed.*

**Again, with the exact diagonal and five seeds.** For one weight the network is piecewise
linear, so the diagonal of the Hessian of the training loss can be computed exactly over all
60 000 images (checked against automatic second derivatives to 2e-16;
[`lottery_ticket_exact_diagonal.ipynb`](lottery_ticket_exact_diagonal.ipynb)). Mean training
loss over five seeds (**measured**):

| share deleted | by smallest size | by smallest `strength × weight²` | seeds in which the cost order is lower |
|---|---|---|---|
| 20% | 0.0145 | 0.0146 | 2 of 5 |
| 40% | 0.0141 | 0.0149 | 1 of 5 |
| 50% | 0.0154 | 0.0160 | 2 of 5 |
| 60% | 0.0209 | 0.0215 | 3 of 5 |
| 70% | 0.0313 | 0.0432 | 0 of 5 |
| 80% | 0.0660 | 0.0900 | 1 of 5 |
| 90% | 0.270 | 0.207 | 5 of 5 |

![Training loss against the share of weights deleted, five seeds. The size order is level with or below the cost order up to 80 percent; only at 90 percent is the cost order lower.](cost-order-exact-diagonal.png)

The prediction was that the cost order is lower in at least four of the five seeds at 50%
and at 80%. Both **failed**. So the failure at 50% was not the fault of the estimate, and the
win at 80% in the first run does not repeat: the cost order is the better one only at 90%.
The price of one weight does not add up to the price of many, because the Hessian of a
network is not diagonal and a large deletion leaves the region where the loss is quadratic
(**argued**).

### The same function with other sizes

The graph of Section 10 is this measurement. The trained dense network and its rescaled
copy compute the same function, to 1e-15. Deleting the 80% smallest weights of all layers
at once leaves 95.52% for the network as trained and 71.02% for the rescaled copy (predicted
at least 1 point lower: **held**, 24.5 points), and at 90% the two are 88.06% and 19.88%.
The two deleted sets share 88.8% of their weights (predicted under 90%: **held**). A rule
that ranks all weights by size is a rule about how the network happens to be written down.

## 12. What to do with it

- **Rank weights by cost, not by size, unless the features are normalised.** The cost of a
  weight is `0.5 × strength × weight²` (Theorem 3, **proved**). With equal strengths the
  smallest weights are the cheapest, and with unequal strengths they need not be
  (Theorem 1, **proved**). On trained networks the cost order, with the exact diagonal of the Hessian as the strength, left a lower loss than the size order only when 90% of the weights were cut at once; up to 80% the size order was level or better (**measured**, five seeds, two failed predictions). So for a network this page gives no reason to leave the size order unless almost everything is cut.
- **Do not rank by size across units or layers of different scale.** The size of a weight
  changes under a rescaling that changes no output (Theorem 7, **proved**). Ranking within
  a layer does not cure it: a rescaling of single units reorders the weights of one layer
  too. Normalise each unit first, or rank by a number that the rescaling leaves alone.
  **Measured**: after a random rescaling of the units that changed no output, cutting the 80% smallest weights of all layers left 71% accuracy in place of 95.5%.
- **Retrain after cutting, and expect the most from weights that share a job.** With
  orthogonal features retraining wins nothing back, and with two weights that share a job
  it wins back nearly everything (Theorem 4, **proved**). The cost of each weight alone
  overstates what is lost when several are redundant, so cut in rounds and retrain between
  them.
- **Do not prune a model that was stopped early by size.** A weight can be small because
  its clock is slow (Theorem 5, **proved**). Train to the end first. Ranking by the cost
  at the weights of that step does not help: the cost of a slow weight is small too until
  it is trained, and the cost that counts is the one at the trained weight.
- **Keep the starting weights if you mean to retrain a ticket.** In the model that is
  linear in its weights the start does not matter (Theorem 5, **proved**). In a trained network it did: at 3.5% of the weights left, the same mask from new random weights was 0.8 points worse, and at 1.2% it was 2.7 points worse (**measured**, one seed; [@frankle2019lottery], **recollected**). Keeping the signs of the start and drawing new sizes did about as well as the ticket (**measured**, three seeds).
- **Expect a pruned network to learn more slowly and to sit farther from a fit**, by the
  root of the ratio of the strengths when the features are tight (Theorem 6, **proved**;
  the learning rate at most one over the whole strength), unless what was cut carried
  nothing (Theorem 2, **proved**). For other features there is no single ratio
  (**measured**).
- **Do not cut a whole path.** Deleting the one inner weight of a unit takes the feature of
  its outer weight (Theorem 7, **proved**). Check that no unit is left with no way in or
  no way out.

## Also proved: retraining never costs more, and equal strengths keep the order

In [`Overlap.lean`](Overlap.lean) (**proved**).

**The cost of deleting one weight with the others retrained is `w² / (2 × (H⁻¹)_qq)`**, stated here as the least rise of the loss over every move that takes weight `q` to zero (Theorem 4b says the same of the retrained weights).

```lean
theorem deleting_one_weight_and_retraining_costs_its_square_over_twice_the_inverse_entry
    (hessian : Matrix Weights Weights ℝ) (hessian_is_positive : hessian.PosDef)
    (weights : Weights → ℝ) (q : Weights) :
    let inverse_entry := hessian⁻¹ q q
    let cost := weights q ^ 2 / (2 * inverse_entry)
    let get_rise := fun move : Weights → ℝ => move ⬝ᵥ (hessian *ᵥ move) / 2
    IsLeast (get_rise '' {move | move q = -weights q}) cost := by
```

**`H_qq × (H⁻¹)_qq ≥ 1`.** So the cost with the others left alone, `H_qq w² / 2`, is never below the cost after retraining.

```lean
theorem a_diagonal_entry_times_the_same_entry_of_the_inverse_is_at_least_one
    (hessian : Matrix Weights Weights ℝ) (hessian_is_positive : hessian.PosDef)
    (q : Weights) :
    1 ≤ hessian q q * hessian⁻¹ q q := by
```

It is true because leaving the others alone is one of the moves that retraining may choose.

![Histogram of the log of the product of the diagonal entry of the Hessian and of its inverse, over 1000 random Hessians of size 12. Every value is to the right of zero.](overlap-cost.png)

**With equal strengths the order of the weights is kept through training from zero.**

```lean
theorem with_equal_strengths_training_from_zero_keeps_the_order_of_the_weights
    (strengths best_weights : Weights → ℝ) (learning_rate : ℝ)
    (first second : Weights) (equal_strengths : strengths first = strengths second)
    (order_of_best : |best_weights first| ≤ |best_weights second|)
    (step_count : ℕ) :
    let trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] (fun _ => 0)
    |trained first| ≤ |trained second| := by
```

It is true because each weight is its best value times a share that depends only on its strength.

**Measured** ([`overlap_cost.ipynb`](overlap_cost.ipynb), one seed, [prediction](PREDICTIONS-overlap-cost.md) held): the smallest product was 1.02; with equal strengths no step broke the order, and with unequal strengths every one of 200 steps did.

## How this meets the squiggly line

The squiggly line theorem says that a more squiggly line is nearer to the data. Weights
are what the squiggles are made of: each weight adds a feature, and more features put the
fit nearer ([Travel](../../why-networks-obey-it/travel/README.md)). Pruning is the same
exchange read backwards. Take strength away and, with tight features, the fit moves farther
by the root of the ratio (Theorem 6). The lottery ticket is the case where the exchange is free: the weights
that are cut made squiggles in directions the data never asked about, so the line is as
near to the data without them (Theorem 2). The loss cannot see those squiggles, in the
same way that it cannot see the distance it does not measure
([What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)).

## What is not shown

- **That real networks hold free tickets.** Theorem 2 says when a ticket is free. It does
  not say that a trained network has one. That is the hypothesis, and Section 11 has one
  measurement of it. **open**
- **Why the starting weights matter in a real network.** The model that is linear in its
  weights says they do not. Section 11 finds that the signs of the start carry it and that
  the kept weights have to move (**measured**); why a sign is not learned away is not
  explained. The literature
  ties it to whether two runs from the same start end in the same valley
  ([@frankle2020linear], **recollected**; the page
  [Mode connectivity](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md)).
  **open**
- **The cost of a weight in a deep network.** Theorem 3 is for a Hessian with nothing off
  its diagonal, at a minimum, and Theorem 4b for one deleted weight of a quadratic loss. A
  deep network's loss is not quadratic, and the price of many weights deleted at once is not
  given here. **open**
- **Tickets that are never trained.** A large enough random network holds a good
  subnetwork without any training ([@ramanujan2020hidden], **recollected**). Nothing on
  this page is about that.
- **The best set when features overlap.** Theorem 1 is for orthogonal features. With
  overlapping features ranking single weights missed the cheapest set in 66 of 200 small
  models (**measured**, Section 4). A rule that finds it without trying every set is not
  given here. **open**
- **Two steps that are argued, not proved in Lean**: that two starts come
  together when `0 < learning_rate × strength < 2`, and that with equal strengths the
  smaller weight during training has the smaller best value.

## Run it yourself

```bash
python -m nbconvert --to notebook --execute --inplace book/connection-to-generalisation-and-robustness/lottery-ticket/lottery_ticket.ipynb
python -m nbconvert --to notebook --execute --inplace book/connection-to-generalisation-and-robustness/lottery-ticket/lottery_ticket_followup.ipynb
for name in exact_diagonal why_the_start fixed_features; do
  python scripts/machine_lock.py gpu run -- python -m nbconvert --to notebook --execute --inplace --ExecutePreprocessor.timeout=300 --ExecutePreprocessor.kernel_name=conda-base book/connection-to-generalisation-and-robustness/lottery-ticket/lottery_ticket_$name.ipynb
done
```

The last two save their work and stop before five minutes; run one again if it says so.

[`lottery_ticket.ipynb`](lottery_ticket.ipynb) runs in about 3 minutes on a graphics card (it trains about 50 small networks on MNIST). On a machine with more than one Python, add `--ExecutePreprocessor.kernel_name=` with the kernel that has CUDA PyTorch; the last cell of the notebook gives the command used here. It writes its numbers to
[`lottery_ticket_results.json`](lottery_ticket_results.json) and draws every figure of this
page except those of the follow-up, which [`lottery_ticket_followup.ipynb`](lottery_ticket_followup.ipynb) draws on the CPU in under a minute
(numbers in [`lottery_ticket_followup_results.json`](lottery_ticket_followup_results.json)). The Lean files are checked by `cd book && lake build`.

## Check yourself

1. Two weights have the sizes 0.1 and 2 and the strengths 400 and 0.5. Which is cheaper to
   delete?
   *The second. The costs are `0.5 × 400 × 0.01 = 2` and `0.5 × 0.5 × 4 = 1`.*
2. A weight has the strongest feature in the model and a trained value of zero. What does
   deleting it cost?
   *Nothing (Theorem 2). The labels did not use it.*
3. With orthogonal features, you delete a weight that costs 0.3 and retrain the others for
   as long as you like. How low can the loss above the best go?
   *0.3, and no lower (Theorem 4).*
4. Two weights of a half each share a job, with a difference cost of 0.1. What does
   deleting one cost before and after the other is retrained?
   *`1.1 / 8 = 0.1375` before and `0.1 / 2.2 = 0.045` after.*
5. In the model that is linear in its weights, a ticket is trained from new random
   weights in place of its own. What is different at the end?
   *Nothing in the limit, if `0 < rate × strength < 2` for each kept weight: the two runs
   differ by the share left times their difference at the start (Theorem 5).*
6. A unit has the inner weight 0.001 and the outer weight 500. Is the inner weight a good
   one to cut because it is small?
   *Its size says nothing. Multiply the inner weight by 1 000 and divide the outer by
   1 000 and the function is the same, with weights 1 and 0.5 (Theorem 7). And cutting it
   removes the unit.*

## Key takeaways

- Deleting a weight costs `0.5 × strength × weight²`. A ticket is free exactly when every
  deleted weight is zero or has no strength (**proved**).
- The smallest weights are the cheapest when the strengths are equal, and need not be when
  they differ (**proved**). With orthogonal features, the set of the lowest
  `strength × weight²` is the cheapest of its size (**proved**,
  `the_cheapest_weights_make_the_cheapest_ticket_of_their_size`).
- With orthogonal features retraining wins nothing back. Two weights that share a job
  look costly alone and are nearly free once the other is retrained (**proved**).
- A ticket trained alone takes the path it took inside the whole model, and in a model
  that is linear in its weights the difference between two starts shrinks by
  `1 − learning_rate × strength` each step (**proved**), so for
  `0 < learning_rate × strength < 2` the start does not matter (**argued**).
- Pruning adds no strength, so along a direction both parts stretch, a pruned model is no
  faster (learning rate at most one over the whole strength), and with tight features its
  fit is farther by the root of the ratio of the strengths (**proved**).
- With two layers, deleting a weight can take the feature of another, and the size of a
  weight changes under a rescaling that changes no output (**proved**).
- One run on MNIST, **measured**: a ticket matched the dense network down to 3.5% of the hidden weights, the same mask from new random weights was 0.8 points worse there and a random mask 2.7 points worse; with fixed random features the start made no difference and pruning cost accuracy from the start; a rescaling that changes no output made cutting by size cost 24 points more. A prediction that the cost order beats the size order at 50% deleted **failed**.
- Three seeds, **measured**: at 3.5% left the signs of the start with new sizes did about as well as the ticket, and new signs did no better than new weights; with the hidden layers frozen the ticket lost 22 points. Five seeds with the exact diagonal of the Hessian: the cost order beat the size order only at 90% deleted.

## Our contributions

The theory of the linear model is known; the page adds one failed prediction, a measurement on MNIST and proofs in Lean.

- **Negative result.** The prediction was that deleting by lowest `strength × weight²` (with the
  Fisher diagonal as the strength) leaves a lower loss than deleting by size when 50% of the
  weights are cut at once. The size order was lower, 0.0184 against 0.0195 (one seed). **failed**.
- **Negative result.** With the exact diagonal of the Hessian and five seeds, the cost order was
  predicted to be lower at 50% and at 80% deleted in at least four seeds. It was lower in two and in
  one. **failed**.
- **New measurement.** At 3.5% of the hidden weights of an MNIST ticket left, the signs of the start
  with new sizes won back 90% of the gap to new random weights, and the sizes with new signs none
  (three seeds). **measured**.
- **New measurement.** A rescaling of the units that changes no output took the accuracy left after
  cutting the 80% smallest weights of a trained MNIST network from 95.52% to 71.02% (one seed).
  **measured**.
- **New proof in Lean.** When a ticket is free and what deleting weights costs in a model linear in
  its weights; the proofs checked by Lean
  (`a_ticket_is_free_exactly_when_each_deleted_weight_is_zero_or_has_no_strength`,
  `deleting_weights_costs_half_the_strength_times_the_weight_squared`) were written for this book.
  **proved**.
- **New proof in Lean.** `H_qq (H⁻¹)_qq ≥ 1`, and equal strengths keep the order of the weights
  through training from zero. Both are elementary. **proved**.
- **Known.** The saliency of a weight, Optimal Brain Damage (LeCun et al. 1989), and Optimal Brain
  Surgeon with retraining (Hassibi and Stork 1992), whose one-weight formula is proved in Lean here
  (`the_loss_after_the_best_retraining_is_the_weight_squared_over_twice_its_inverse_hessian_entry`).
- **Known.** The lottery ticket hypothesis and rewinding (Frankle and Carbin 2019); pruning by
  size (Han et al. 2015); rescaling that leaves a ReLU network's function unchanged
  (Neyshabur et al. 2015).

## Bibliography

- [@frankle2019lottery]
- [@frankle2020linear]
- [@han2015learning]
- [@hassibi1992second]
- [@lecun1989optimal]
- [@neyshabur2015path]
- [@ramanujan2020hidden]
- [@zhou2019deconstructing]
