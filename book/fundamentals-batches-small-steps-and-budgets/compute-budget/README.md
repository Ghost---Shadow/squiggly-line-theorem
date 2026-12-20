# Chinchilla: how to split a compute budget

**Proofs:** [`CodeLength.lean`](CodeLength.lean), [`ComputeBudget.lean`](../batches-steps-and-budgets/ComputeBudget.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/ComputeBudget.lean`](../batches-steps-and-budgets/ComputeBudget.lean) unless another file is named),
**recollected**, or **open**.

## The idea

You have a fixed amount of compute. You can spend it on a bigger model or on
more training data. Which?

A study of large language models fitted their loss to a simple form and read
the answer off it (**recollected**: Hoffmann et al. 2022 [@hoffmann2022chinchilla], known as the Chinchilla
paper):

```
loss  =  floor  +  A / (parameters ^ a)  +  B / (data ^ b)
```

The floor is what no model can beat. The second term falls as the model
grows, the third as the data grows. The fitted powers `a` and `b` came out
close to each other, about 0.34 and 0.28. Compute is roughly parameters times
data. The conclusion was that the two should grow together, and that earlier
models had been too big for the data they saw.

Two parts of this are reachable here: where the floor comes from, and why
"grow together" follows from the form. The form itself, and its powers, are
measurements and are not derived.

## The floor

The floor is the entropy of the data. No model's average log-loss can be
below it (**proved** earlier: `gibbs` in [`CodeLength.lean`](CodeLength.lean)).

## The rule

Take the form with both powers equal to one: the loss above the floor is
`A / N + B / D`, with `N` parameters and `D` data, and the budget fixes
`N × D`.

**The best split balances the two terms.** If one split has
`A / N = B / D`, no other split with the same budget does better
(**proved**: `balanced_is_optimal`, and with the floor added,
`chinchilla_optimal`). The reason is the oldest inequality there is: for a
fixed product, a sum is smallest when its two parts are equal
(**proved**: `sum_with_fixed_product_is_at_least_twice_the_root`).

**At the best split, parameters and data are in a fixed ratio.** The ratio is
`N / D = A / B`, whatever the budget (**proved**: `balanced_split_has_a_fixed_ratio`).

**So they grow together.** Multiply both by the same factor and the split is
still balanced, for a budget that many times squared
(**proved**: `balanced_split_scales_together`). To use four times the compute, double the
model and double the data.

**What it buys.** At the best split the loss above the floor, squared, is
`4AB / budget` (**proved**: `balanced_split_loss_squared`). So the loss above the floor
falls as one over the square root of the budget.

**Any common power.** The same holds when both terms fall as the same power
of their size, whatever that power is (**proved**:
`balanced_is_optimal_for_any_common_power`). That covers the measured case to the extent that
0.34 and 0.28 are equal.

## Two rules, two situations

This rule and the rule of thumb for double descent look as if they disagree.

- **Fixed data.** You have a set of examples and cannot get more. The danger
  is the peak, where the model can just barely memorise them. Go well past
  it: about three parameters for each number to fit
  (`book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md`, `book/connection-to-the-shape-of-a-network/capacity/README.md`).
- **Fixed compute, data to spare.** You can always get more data, and each
  example is seen about once. Then balance: grow the model and the data
  together. For language models the measured balance was about twenty tokens
  for each parameter (**recollected**), which is far fewer parameters than
  data.

They do not disagree. Both stay away from the peak, one from above and one
from below. With data to spare there is no reason to sit near the point where
the model is just big enough to memorise what it has seen.

## How this meets the squiggly line

The model term is the cost of a curve that cannot bend enough. For a function
of one input it falls as slope over the number of units
(`book/fundamentals-depth-against-width/depth-against-width/README.md`). So `A` is a measure of how squiggly the
target is. A squigglier target has a larger `A`, and by the ratio `N / D =
A / B` it wants more parameters for each piece of data.

## What is not shown

- **Why loss has this form.** It is a fit to measurements. Here the model
  term is derived for one-input functions only, and the data term is not
  derived at all. **open**
- **The powers.** About 0.34 and 0.28 are measured. With unequal powers the
  best split balances the two terms in proportion to their powers
  (**recollected**), and that is not proved here.
- **Compute as parameters times data.** That is a fair count for one pass
  over the data with a model of fixed shape. It is an assumption.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Bibliography

- [@hoffmann2022chinchilla]
