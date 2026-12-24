# Chinchilla: how to split a compute budget

**Proofs:** [`CodeLength.lean`](CodeLength.lean), [`DerivedModelTerm.lean`](DerivedModelTerm.lean), [`ComputeBudget.lean`](../batches-steps-and-budgets/ComputeBudget.lean).
**Experiments:** [`compute_budget.ipynb`](compute_budget.ipynb), with the predictions written before the first run in [`PREDICTIONS-compute-budget.md`](PREDICTIONS-compute-budget.md) and, for the theorem added later, in [`PREDICTIONS-compute-budget-followup.md`](PREDICTIONS-compute-budget-followup.md).
**In the repository:** the fuller chapter [Batches, small steps and budgets](../batches-steps-and-budgets/README.md) covers the budget beside batch size and small steps. Notes from 12 Nov 2026, extended on 22 Dec 2026.

> **Why it matters.** With a fixed budget, a bigger model means less data. This page shows how the best
> split comes out of two falling error terms.
>
> **Where it fits.** The full page on budgets behind [Batches, small steps and
> budgets](../batches-steps-and-budgets/README.md). [Adam, AdamW and
> clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md) follows.

> You have a fixed compute budget and data to spare. Should you grow the
> model or the data? If the loss above its floor is
> `A / parameters + B / data` and the budget fixes `parameters × data`,
> the best split has the two terms equal, so the two grow together. That
> is **proved** in Lean. When the two terms fall with different powers, as
> published fits do, no split of the same budget beats one with
> `a × model term = b × data term`, and such a split exists for every budget,
> given by a formula. That is proved too.
>
> The form itself is **chosen**, not derived. In one measured sweep it did
> **not** hold well enough: the split the fitted form pointed to was 2.5 to 4
> times smaller in parameters than the best split measured, and lost 26 to
> 54 per cent.

**How to read this page.** Sections 1 and 2 give the idea and an example by
hand. Sections 3 to 14 are one theorem, or a small group of theorems, each: plain words, the Lean
statement, why it is true, and a picture. Section 15 is the measured sweep,
where the predictions failed. Section 17 says what to do. Read a theorem's
plain words first and its Lean statement only if you want the exact
hypotheses.

**Prerequisites.** Powers and logarithms from school. The inequality
"a sum of two positive numbers, squared, is at least four times their
product".

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from the notebook), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

## 1. The idea

You have a fixed amount of compute. You can spend it on a bigger model or on
more training data. Which?

A study of large language models fitted their loss to a simple form and read
the answer off it (Hoffmann et al. 2022
[@hoffmann2022chinchilla], known as the Chinchilla paper; read in the paper):

```
loss  =  floor  +  A / (parameters ^ a)  +  B / (data ^ b)
```

The floor is what no model can beat. The second term, the **model term**,
falls as the model grows. The third, the **data term**, falls as the data
grows. The fitted powers came out near 0.34 and 0.28 (read in the paper).
They are close, and they are not equal. Compute is taken to be parameters
times data (an assumption; for one pass over the data with a model of fixed
shape it is a fair count). The paper's conclusion was that the two should
grow together, and that earlier models had been too big for the data they
saw (read in the paper).

Two parts of this are reachable here: where the floor comes from
(Section 14), and what the best split is, given the form (Sections 3 to 13).
The form itself, and its powers, are measurements and are not derived.

Below, `param_count` and `data_count` are the two sizes, `param_cost` and
`data_cost` are the constants `A` and `B`, and the **budget** is
`param_count × data_count`.

## 2. An example you can do by hand

Take loss above the floor `2 / param_count + 8 / data_count`, and a budget
of 64.

| parameters | data | model term | data term | sum |
|---|---|---|---|---|
| 1 | 64 | 2 | 0.125 | 2.125 |
| 2 | 32 | 1 | 0.25 | 1.25 |
| **4** | **16** | **0.5** | **0.5** | **1** |
| 8 | 8 | 0.25 | 1 | 1.25 |
| 16 | 4 | 0.125 | 2 | 2.125 |

The best row has the two terms equal. There `param_count / data_count` is
`2 / 8`, and the sum squared is `4 × 2 × 8 / 64 = 1`.

Now unequal powers: `1 / param_count² + 1 / data_count`, budget 32. The best
row is 4 parameters and 8 data points: model term 0.0625, data term 0.125.
They are **not** equal. They are in the ratio of the powers:
`2 × 0.0625 = 1 × 0.125`. The term with the smaller power is the larger one.

![A schematic diagram in two rows of stacked bars, drawn by the notebook from the numbers of the example. Top: loss 2 over N plus 8 over D at budget 64; the smallest bar, at 4 parameters and 16 data points, has a model part and a data part of 0.5 each. Bottom: loss 1 over N squared plus 1 over D at budget 32; the smallest bar, at 4 parameters and 8 data points, has a model part of 0.0625 and a data part of 0.125.](budget-split-by-hand.png)

*Diagram drawn by the section "Diagrams" of [`compute_budget.ipynb`](compute_budget.ipynb). Look at the outlined bar in each row.*

## 3. With the floor

**In plain words.** Add any floor. The split with equal terms still has the
smallest loss among all splits with the same budget.

```lean
theorem chinchilla_optimal
    {param_cost data_cost : ℝ}
    {param_count data_count : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (loss_floor : ℝ)
    (param_cost_nonneg : 0 ≤ param_cost)
    (data_cost_nonneg : 0 ≤ data_cost)
    (balanced_param_count_pos : 0 < balanced_param_count)
    (balanced_data_count_pos : 0 < balanced_data_count)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count)
    (same_budget :
      balanced_param_count * balanced_data_count = param_count * data_count) :
    let balanced_param_term := param_cost / balanced_param_count
    let balanced_data_term  := data_cost / balanced_data_count
    let param_term          := param_cost / param_count
    let data_term           := data_cost / data_count
    let balanced_loss :=
      loss_floor + balanced_param_term + balanced_data_term  -- the floor is what no amount of compute removes
    let other_loss := loss_floor + param_term + data_term
    balanced_loss ≤ other_loss := by
```

*Read aloud:* the balanced split is never worse than another split of the
same compute, floor included. (`IS_BALANCED_SPLIT` says the two terms are
equal.)

**Why it is true.** The floor is on both sides, so it cancels. What is left
is Section 5.

![Floor plus 2 over N plus 8 over D against the parameter count divided by the balanced count, for budgets 64, 256 and 1024, with a dashed floor at 0.3. Each curve has its lowest point, marked, at the balanced count.](best-split-with-a-floor.png)

*From the formula.* In 200 random draws of the constants and the budget, no
one of 2000 other splits was smaller. The control, a floor that depends on
the split, was beaten by a margin of 0.444 of the loss, so "the same floor
on both sides" is needed.

**Key takeaway.** A floor changes what you pay, not how to split.

## 4. Any common power

**In plain words.** The same holds when both terms fall as the same power of
their size, whatever that power is.

```lean
theorem balanced_is_optimal_for_any_common_power
    {param_cost data_cost : ℝ}
    {param_count data_count : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (exponent : ℝ)
    (param_cost_nonneg : 0 ≤ param_cost)
    (data_cost_nonneg : 0 ≤ data_cost)
    (balanced_param_count_pos : 0 < balanced_param_count)
    (balanced_data_count_pos : 0 < balanced_data_count)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        (balanced_param_count ^ exponent) (balanced_data_count ^ exponent))
    (same_budget :
      balanced_param_count * balanced_data_count = param_count * data_count) :
    let balanced_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        (balanced_param_count ^ exponent) (balanced_data_count ^ exponent)  -- each size enters through its power
    let other_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        (param_count ^ exponent) (data_count ^ exponent)
    balanced_loss ≤ other_loss :=
```

*Read aloud:* with one shared power, the balanced split is still best.
(`GET_LOSS_ABOVE_FLOOR` is the two terms added.)

**Why it is true.** A power of a product is the product of the powers. So
the powered sizes are sizes with a fixed product too, and Section 5 applies.

![Loss divided by the best loss against the parameter count divided by the balanced count, on log axes, for common powers 0.3, 0.5, 1 and 2. All four curves touch 1 at the balanced count and are above it elsewhere.](common-power.png)

*From the formula.* No other split won for powers 0.3, 0.5, 1 and 2. The
control, powers 1 and 0.3 with equal terms, lost by up to 0.142 of the loss.

**Key takeaway.** The equal-terms rule needs the two powers to be equal, and
nothing else about them.

## 5. The balanced split is best

**In plain words.** With power one on both sides: if a split has equal
terms, no split with the same budget does better.

```lean
theorem balanced_is_optimal
    {param_cost data_cost : ℝ}
    {param_count data_count : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (param_cost_nonneg : 0 ≤ param_cost)
    (data_cost_nonneg : 0 ≤ data_cost)
    (balanced_param_count_pos : 0 < balanced_param_count)
    (balanced_data_count_pos : 0 < balanced_data_count)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count)
    (same_budget :
      balanced_param_count * balanced_data_count = param_count * data_count) :
    let balanced_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        balanced_param_count balanced_data_count
    let other_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost param_count data_count
    balanced_loss ≤ other_loss := by
```

*Read aloud:* for a fixed product, the sum is smallest when its two parts
are equal.

**Why it is true.** Every split has loss squared at least `4AB / budget`
(Section 6). The balanced split has exactly that (Section 7).

![Loss above the floor against the parameter count at budget 64, with the data count 64 over it. The dashed model term falls and the dashed data term rises; their sum is lowest at 4 parameters, where the two cross.](balanced-is-best.png)

*From the formula.* No other split won in 200 draws. The control, negative
constants (the hypothesis broken): another split went below the balanced one
by 200.7 times its size.

**Key takeaway.** Look for the split where the two terms cross.

## 6. A sum with a fixed product

**In plain words.** However you split, the loss above the floor squared is at
least four times `A × B / budget`.

```lean
theorem sum_with_fixed_product_is_at_least_twice_the_root
    (param_cost data_cost : ℝ)
    (param_count data_count : ℝ) :
    let loss_above_floor :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost param_count data_count
    let budget      := param_count * data_count               -- compute spent: every parameter sees every piece of data
    let lower_bound := 4 * (param_cost * data_cost / budget)  -- the product of the two terms, times 4: (a + b)² ≥ 4ab
    lower_bound ≤ loss_above_floor ^ 2 :=
```

*Read aloud:* no split goes under the bound.

**Why it is true.** `(u + v)²` is `4uv` plus `(u − v)²`, and a square is not
negative. The product `uv` is `AB / budget`, the same for every split.

![Loss squared against four times the two constants over the budget, on log axes, for 3000 random splits. Every point lies on or above the line where the two are equal.](sum-with-fixed-product.png)

*From the formula.* Never broken in 100 000 draws of any sign. The control,
5 in place of 4, was broken.

**Key takeaway.** The budget alone sets the best you can hope for.

## 7. What the best split buys

**In plain words.** At the balanced split the loss above the floor squared is
exactly `4AB / budget`. So the loss falls as one over the square root of the
budget.

```lean
theorem balanced_split_loss_squared
    {param_cost data_cost : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count) :
    let loss_above_floor :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        balanced_param_count balanced_data_count
    let budget      := balanced_param_count * balanced_data_count
    let lower_bound := 4 * (param_cost * data_cost / budget)  -- the bound of `sum_with_fixed_product_is_at_least_twice_the_root`: (a + b)² = 4ab when a = b
    loss_above_floor ^ 2 = lower_bound := by
```

*Read aloud:* the balanced split meets the bound.

**Why it is true.** With `u = v`, `(u + v)²` is `4uv`.

![Loss above the floor against the budget on log axes. The balanced split lies on the line of the square root of 4AB over the budget; a split with four times too many parameters lies parallel above it.](loss-against-budget.png)

*From the formula.* Equal to a relative `6.7e-16` in 10 000 draws. A split
with the parameters doubled and the data halved differed by at least 0.56
(control).

**Key takeaway.** A hundred times the compute buys a tenth of the loss above
the floor (with both powers one).

## 8. A fixed ratio

**In plain words.** At the balanced split, parameters over data is `A / B`,
whatever the budget.

```lean
theorem balanced_split_has_a_fixed_ratio
    {param_cost data_cost : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (data_cost_ne_zero : data_cost ≠ 0)
    (balanced_param_count_ne_zero : balanced_param_count ≠ 0)
    (balanced_data_count_ne_zero : balanced_data_count ≠ 0)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count) :
    let params_per_data := balanced_param_count / balanced_data_count
    let cost_ratio      := param_cost / data_cost  -- the budget is not in it: the ratio is the same at every size
    params_per_data = cost_ratio := by
```

*Read aloud:* the budget does not appear in the ratio.

**Why it is true.** `A / param_count = B / data_count` rearranges to
`param_count / data_count = A / B`.

![Parameters over data at the best split against the budget, on log axes. With powers 1 and 1 the points stay at 0.25. With powers 0.34 and 0.28 they fall steadily.](fixed-ratio.png)

*From the formula*, with the best split found by a numerical search: it
matched `A / B` to a relative `1.1e-7` over budgets from 100 to `1e12`. The
control, powers 0.34 and 0.28, changed the ratio by a factor of 9.3 over the
same budgets.

**Key takeaway.** A fixed ratio belongs to equal powers only.

## 9. They grow together

**In plain words.** Multiply parameters and data by the same factor and a
balanced split stays balanced. To use four times the compute, double both.

```lean
theorem balanced_split_scales_together
    {param_cost data_cost : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (scale : ℝ)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count) :
    let scaled_param_count := scale * balanced_param_count
    let scaled_data_count  := scale * balanced_data_count  -- the same factor on both: each term is divided by it
    IS_BALANCED_SPLIT param_cost data_cost
      scaled_param_count scaled_data_count := by
```

*Read aloud:* scaling both sizes keeps the two terms equal.

**Why it is true.** Both terms are divided by the same factor.

![Model term over data term against the factor applied to both counts. With powers 1 and 1 the line stays at 1. With powers 0.34 and 0.28 it falls from 1.32 to 0.76.](scaled-splits.png)

*From the formula.* The ratio stayed at 1 exactly. The control, unequal
powers, moved from 1 by 0.318.

**Key takeaway.** With equal powers, scale the two together.

## 10. No split of the budget does better

**In plain words.** Take unequal powers. If one split has
`param_power × model term = data_power × data term`, no other split with the
same budget has a smaller loss above the floor. This is the rule to use when
the two terms fall at different speeds.

```lean
theorem with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers
    {param_cost data_cost param_power data_power : ℝ}
    {best_param_count best_data_count param_count data_count : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (best_param_count_pos : 0 < best_param_count)
    (best_data_count_pos : 0 < best_data_count)
    (param_count_pos : 0 < param_count) (data_count_pos : 0 < data_count)
    (same_budget : best_param_count * best_data_count = param_count * data_count)
    (in_the_ratio_of_the_powers :
      param_power * (param_cost / best_param_count ^ param_power)
        = data_power * (data_cost / best_data_count ^ data_power)) :
    param_cost / best_param_count ^ param_power + data_cost / best_data_count ^ data_power
      ≤ param_cost / param_count ^ param_power + data_cost / data_count ^ data_power := by
```

*Read aloud:* the split whose terms are in the ratio of the powers is never
beaten by another split of the same compute.

**Why it is true.** It joins the two theorems of Sections 12 and 13. The
least sum of Section 12 depends on the two terms only through
`model_term ^ data_power × data_term ^ param_power`. Section 13 says the
budget fixes that product. So the least sum is one number for the whole
budget, and the split in the ratio of the powers reaches it.

![Loss above the floor against the parameter count for powers 1 and 0.3, at budgets 256, 4096 and 65536, on log axes. On each curve a dot marks the split with a times the model term equal to b times the data term, at the bottom. A grey cross marks the equal-terms split, to the left and higher.](no-split-beats-the-weighted-one.png)

*From the formula* (check T11, predicted in
[`PREDICTIONS-compute-budget-followup.md`](PREDICTIONS-compute-budget-followup.md)).
In 500 random draws no one of 2000 other splits of the same budget was
smaller. The control, the equal-terms split at powers 1 and 0.3, was beaten
by 14.2% on all 200 draws.

That such a split exists for every budget is Section 11. The theorem does not
say that it is the only best one.

**Key takeaway.** With unequal powers, `a × model term = b × data term` is
the split to aim for.

## 11. The best split, as a formula

**In plain words.** For every positive budget there is a split in the ratio
of the powers, and here it is. Give the parameters
`(a × A × budget ^ b / (b × B)) ^ (1 / (a + b))`, with `a`, `b` the powers
and `A`, `B` the constants, and give the data the rest of the budget.

```lean
theorem the_best_split_of_a_budget_in_closed_form
    {param_cost data_cost param_power data_power budget : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (budget_pos : 0 < budget) :
    let best_param_count :=
      (param_power * param_cost * budget ^ data_power / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    let best_data_count := budget / best_param_count
    0 < best_param_count ∧ 0 < best_data_count
      ∧ best_param_count * best_data_count = budget
      ∧ param_power * (param_cost / best_param_count ^ param_power)
          = data_power * (data_cost / best_data_count ^ data_power) := by
```

*Read aloud:* the formula's split is real, uses the whole budget, and has its
two terms in the ratio of the powers.

**Why it is true.** Write `a × A / N ^ a = b × B / D ^ b` with
`D = budget / N`. All the powers of `N` collect into `N ^ (a + b)`, and one
root gives `N`. With Section 10 this says a best split exists for every
budget, and this is one.

**Read off the proved formula:** the parameter count goes as
`budget ^ (b / (a + b))`, and the data count, which is the rest, as
`budget ^ (a / (a + b))`. These growth laws are **proved**, below.

![Best parameter count against the budget on log axes, for powers 1 and 1, 1 and 0.3, and 0.34 and 0.28. Lines from the formula run through the dots from a numerical search. A dashed grey line, the formula with the powers swapped in front, lies well below the dots it should match.](best-count-in-closed-form.png)

*From the formula and a numerical search* (check T12, predicted in
[`PREDICTIONS-compute-budget-followup.md`](PREDICTIONS-compute-budget-followup.md)).
The two agreed to a relative `5.4e-8` over budgets from 100 to `1e10`, and on
500 random draws the split used the budget and had `a u = b v` to `6e-15`.
The control, the powers swapped in front, was off by at least 84%.

The theorem above does not say that no other split does equally well. The
next one does.

### It is the only best split, and how the two sizes grow

```lean
theorem no_other_split_of_the_same_budget_does_as_well_as_the_one_in_closed_form
    {param_cost data_cost param_power data_power budget : ℝ}
    {param_count data_count : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (budget_pos : 0 < budget)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (same_budget : param_count * data_count = budget) :
    let best_param_count :=
      (param_power * param_cost * budget ^ data_power / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    let best_data_count := budget / best_param_count
    let best_loss :=
      param_cost / best_param_count ^ param_power
        + data_cost / best_data_count ^ data_power
    let loss :=
      param_cost / param_count ^ param_power + data_cost / data_count ^ data_power
    best_loss ≤ loss ∧ (loss ≤ best_loss → param_count = best_param_count) := by
```

*Read aloud:* no split of the same budget has a smaller loss, and one with a
loss as small has the same parameter count.

**Why it is true.** Move the parameter count by the factor `exp(shift)`. The
model term is multiplied by `exp(-a × shift)` and the data term by
`exp(b × shift)`. An exponential of a number that is not zero is more than one
plus the number, and at the formula's split the two first-order parts cancel.
So every other split is strictly worse (**proved**).

```lean
theorem the_best_param_and_data_counts_grow_as_powers_of_the_budget
    {param_cost data_cost param_power data_power budget : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (budget_pos : 0 < budget) :
    let best_param_count :=
      (param_power * param_cost * budget ^ data_power / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    let best_data_count := budget / best_param_count
    let constant :=
      (param_power * param_cost / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    best_param_count
        = constant * budget ^ (data_power / (param_power + data_power))
      ∧ best_data_count
        = budget ^ (param_power / (param_power + data_power)) / constant := by
```

*Read aloud:* the parameter count is a constant times
`budget ^ (b / (a + b))`, and the data count is `budget ^ (a / (a + b))`
divided by the same constant.

**Why it is true.** The budget enters the formula as `budget ^ b` inside a root
of order `a + b`. The data count is the budget divided by the parameter count,
and the two powers add to one.

**Key takeaway.** Given the four fitted numbers, you can compute the split, and
it is the only best one.

### A model term that is derived, not chosen

The form `A / parameters` of Section 3 is chosen. For a curve of one input a
model term can be derived from a bound instead. A curve with slope at most
`slope_limit` on the inputs from 0 to 1 is within `2 × slope_limit / units`
of a ReLU network with `units` pieces
([Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)).

```lean
theorem a_relu_network_with_more_units_has_a_mean_squared_error_at_most_a_constant_over_units_squared
    {Points : Type*} [Fintype Points]
    {curve : RealFunction}
    {slope_limit : ℝ}
    (slope_is_bounded : ∀ input other_input,
      |curve input - curve other_input| ≤ slope_limit * |input - other_input|)
    {unit_count : ℕ}
    (unit_count_pos : (0 : ℝ) < unit_count)
    (inputs : Points → ℝ)
    (inputs_nonneg : ∀ point, 0 ≤ inputs point)
    (inputs_le_one : ∀ point, inputs point ≤ 1) :
    let network := INTERPOLATE_WITH_RELU curve unit_count unit_count
    let mean_squared_error :=
      (∑ point, (network (inputs point) - curve (inputs point)) ^ 2)
        / Fintype.card Points
    let model_term := 4 * slope_limit ^ 2 / (unit_count : ℝ) ^ (2 : ℝ)
    mean_squared_error ≤ model_term := by
```

*Read aloud:* the mean squared error of that network, on any list of inputs, is
at most `4 × slope_limit² / units²`.

![Mean squared error of the interpolating ReLU network of a sine against the number of units, log axes. The measured error falls with slope about minus 4 and lies far below the dashed bound, which falls with slope minus 2.](derived-model-term.png)

*The curve `sin(2 π x)`, slope limit `2 π`, 4 to 256 units (**measured**). The measured error is
at most 0.0023 of the bound and falls with slope -3.98 on log axes: for a smooth curve the
derived term is safe and very loose.*

**Why it is true.** The interpolating network is within `2 × slope_limit / units` of the curve at
each input from 0 to 1. Square that, then average.

**Key takeaway.** For one input, doubling the units quarters this bound.

So the derived model term has the power 2 and the constant `4 × slope_limit²`.
It can be put into the formula of Section 11 with `a = 2`: the units then grow
as `budget ^ (b / (2 + b))` (**proved** by the growth theorem, for the split of
the bound). It is an **upper bound** and not the loss: the best network of that
size may do better, the input is one number, and the data term is still not
derived.

## 12. Unequal powers

**In plain words.** Let the model term fall as `param_count ^ param_power`
and the data term as `data_count ^ data_power`. Write `u` and `v` for the
two terms. Then `u + v` is never under a certain number built from `u` and
`v`, and equals it when `param_power × u = data_power × v`.

This is the case that matters for the published fits, whose powers are
unequal (0.34 and 0.28 [@hoffmann2022chinchilla], read in the paper).

```lean
theorem with_unequal_powers_the_two_terms_of_the_best_split_are_in_the_ratio_of_the_powers
    {param_power data_power param_term data_term : ℝ}
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (param_term_pos : 0 < param_term) (data_term_pos : 0 < data_term) :
    let total_power := param_power + data_power
    let least_sum :=
      total_power * ((param_term / data_power) ^ (data_power / total_power)
        * (data_term / param_power) ^ (param_power / total_power))
    least_sum ≤ param_term + data_term
      ∧ (param_power * param_term = data_power * data_term →
          least_sum = param_term + data_term) := by
```

*Read aloud:* the sum of the two terms is never under
`least_sum`, and equals it when `param_power × u = data_power × v`.

**Why it is true.** It is the weighted inequality of the means: a weighted
average of two numbers is at least their weighted geometric mean. Choose the
two numbers `u / data_power` and `v / param_power`.

**What the theorem does not say on its own.** `least_sum` is written with
the split's own `u` and `v`. That it is the same for every split of one
budget is Section 13, and Section 10 puts the two together (**proved**).
That some split of the budget does have
`param_power × u = data_power × v` is Section 11 (**proved**).

From the formula of Section 11 the best sizes can be read off: `param_count` grows
as `budget ^ (b / (a + b))` and `data_count` as `budget ^ (a / (a + b))`.
With `a = 0.34` and `b = 0.28` that is about 0.45 and 0.55. So the two still
grow together, but not in proportion, and the data a little faster. The data
term is then `a / b = 1.21` times the model term.

![For each of four held-out budgets, the measured excess error of a sweep against the parameter count, the fitted two-term form, a dashed line where a times the model term equals b times the data term, and a dotted line where the two terms are equal. The dashed line is at the bottom of the fitted curve but to the left of the best measured point.](sweep-best-split.png)

*Measured* (Section 15): the dashed line sits at the bottom of the **fitted**
curve, as the theorem says, and the dotted equal-terms line does not. The
**measured** bottom is further right. *From the formula*: in 200 draws the
best split found by numerical search had `a u / (b v)` within `2.5e-7` of 1
and never went under the bound. The control, the equal-terms split at
`a = 2b`, lost 0.0583 to the best.

**Key takeaway.** Balance `a × u` with `b × v`, not `u` with `v`.

## 13. The budget fixes a product

**In plain words.** Raise the model term to the data power and the data term
to the model power, and multiply. The result depends on the sizes only
through the budget.

```lean
theorem the_budget_fixes_a_product_of_powers_of_the_two_terms
    {param_cost data_cost param_count data_count param_power data_power : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_count_pos : 0 < param_count) (data_count_pos : 0 < data_count) :
    (param_cost / param_count ^ param_power) ^ data_power
        * (data_cost / data_count ^ data_power) ^ param_power
      = param_cost ^ data_power * data_cost ^ param_power
          / (param_count * data_count) ^ (param_power * data_power) := by
```

*Read aloud:* one budget, one value of `u ^ b × v ^ a`.

**Why it is true.** On the left, `param_count` and `data_count` both end up
raised to `param_power × data_power`. So only their product is left.

![Two products of powers of the terms against the parameter count along one budget. The product u to the b times v to the a is flat. The control with the powers swapped falls from about 0.70 to 0.50.](product-along-a-budget.png)

*From the formula.* Equal to a relative `5.2e-15` in 10 000 draws. The
control, the powers the wrong way round, varied by 0.293 along one budget.

**Key takeaway.** This is why the bound of Section 12 is a number the budget
fixes.

## 14. The floor

**In plain words.** If a model gives every outcome a positive probability, and its probabilities total no
more than the data's, its average log-loss is at least the entropy of the data. This is for finitely many outcomes.

```lean
theorem gibbs
    (data_prob : Outcomes → ℝ)
    (model_prob : Outcomes → ℝ)
    (data_prob_nonneg : ∀ i, 0 ≤ data_prob i)
    (model_prob_pos : ∀ i, 0 < model_prob i)
    (model_total_le : ∑ i, model_prob i ≤ ∑ i, data_prob i) :
    let entropy  := ∑ i, data_prob i * -Real.log (data_prob i)
    let log_loss := ∑ i, data_prob i * -Real.log (model_prob i)
    entropy ≤ log_loss := by
```

*Read aloud:* no model beats the entropy (Gibbs' inequality).

**Why it is true.** `log x` is at most `x − 1`. Apply it to the model's
probability over the data's, and add up.

![Histogram of average log-loss minus entropy over 10 000 random pairs of distributions on 8 outcomes: all at or above zero when the model's probabilities add to 1, and partly below zero when they add to 1.5.](no-model-beats-entropy.png)

*From the formula.* Never below zero in 10 000 draws (smallest 0.022). The
control, model probabilities adding to 1.5, went to −0.384.

**Key takeaway.** The floor is a property of the data, not of the model.

## 15. A measured sweep: the predictions failed

The theorems take the two-term form as given. Does a real learner have it?
The notebook runs **ridge regression** on random ReLU features: `N` features
(the parameters), `D` noisy training points, penalty chosen on a validation
set. The target is a small fixed network on 6 inputs. The loss is the excess
squared (vertical) error against the noise-free target, so the floor is
removed. `N` runs from 8 to 2048, `D` from 64 to 8192, with 5 seeds. The form
was fitted on budgets up to `2^17` (44 cells) and tested on the larger ones
(28 cells). The budget is `N × D` by the page's assumption; the real cost of
ridge regression is different.

The fit gave `a = 0.92` (model) and `b = 0.24` (data), far from equal.

![Two panels on log axes. Left: measured excess error against parameter count for four data counts, with the fitted form as lines. Right: the same against data count for four parameter counts. The dots are near the lines at many small sizes, fall well below them when both counts are large, and lie above them at the smallest data count with many parameters.](sweep-and-fit.png)

*Measured, 5 seeds.* The lines fit the small cells and miss the large ones.

| prediction | threshold | measured | verdict |
|---|---|---|---|
| H1: median relative error of the fit | at most 0.20 on fitted cells and 0.30 on held-out | 0.067 and 0.348 (largest 1.06) | **failed** |
| H1 control: a one-term form `C / budget^c` | at least twice the error | 0.253 against 0.067 | passed |
| H2: best `N` within a factor 2 of the predicted | 3 of 4 held-out budgets | 0 of 4 (off by 2.5 to 4 times) | **failed** |
| H3: predicted split within 10% of the best | 3 of 4 | 0 of 4 (lost 26% to 54%) | **failed** |
| H3 control: 16 times away loses over 10% | 3 of 4 | 2 of 4 (the other two budgets have no cell that far) | **failed** |
| H4: `a u = b v` loses no more than `u = v` | summed regret | 1.45 against 2.73 | passed |
| H5: slope of best `N` against budget | within 0.15 of `b / (a + b) = 0.205` | 0.560 | **failed** |

So in this sweep the two-term form, fitted on small budgets, did not predict
the best split of larger ones. The best measured parameter count was larger
than predicted on every held-out budget, and it grew much faster with the
budget. The weighted rule still beat the equal-terms rule. Why the form
fails here is **open**. This says nothing for or against the published fit on
language models: it is a different learner at a much smaller size.

The theorems are not contradicted. They are about the form, and the form is
the part that did not hold.

**Key takeaway.** Check the form on your own runs before you use its split.

## 16. Two rules, two situations

This rule and the rule of thumb for double descent look as if they disagree.

- **Fixed data.** You have a set of examples and cannot get more. The danger
  is the peak, where the model can just barely memorise them. Go well past
  it: about three parameters for each number to fit (a rule of thumb, not a
  theorem; see
  [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)
  and [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md)).
- **Fixed compute, data to spare.** You can always get more data, and each
  example is seen about once. Then balance: grow the model and the data
  together. For language models the measured balance was about twenty tokens
  for each parameter (its model of 70 billion parameters was trained on 1.4
  trillion tokens, read in the paper), which is far fewer parameters than
  data.

They do not disagree (**argued**). Both stay away from the peak, one from
above and one from below. With data to spare there is no reason to sit near
the point where the model is just big enough to memorise what it has seen.

## 17. What to do with it

- If your loss has the two-term form with equal powers, split the budget so
  that the two terms are equal, and grow parameters and data by the same
  factor (**proved**, given the form).
- If the fitted powers are `a` and `b`, aim for
  `a × model term = b × data term`, not equal terms (**proved**: no split of
  the same budget does better, given the form). Compute it directly: give the
  parameters `(a × A × budget ^ b / (b × B)) ^ (1 / (a + b))` and the data the
  rest (**proved**). So the parameters grow as `budget ^ (b / (a + b))` (read
  off the proved formula).
- Fit the form only near the sizes you will use, and test it on a budget you
  did not fit (**measured**: in one sweep a fit on small budgets missed the
  best split of larger ones by 2.5 to 4 times in parameters).
- Do not treat the best split from a fit as exact. Try the neighbours, above
  all the larger model (**measured** in that one sweep; no general claim).
- With fixed data, follow the other rule of Section 16 (**argued**).

## How this meets the squiggly line

The model term is the cost of a curve that cannot bend enough. For a function
of one input the error of the best curve is at most a multiple of slope over
the number of units (see
[Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)).
That is a bound on the error, so the squared loss is at most a multiple of
`(slope / units)²`: a power of 2 in the units, where the example of this page
has the power 1. The form `A / parameters` is chosen for the algebra and is
not derived from that bound. Section 11 puts the bound itself into the split. What carries over is the direction (**argued**):
`A` grows with how squiggly the target is. A squigglier target has a larger
`A`, and by the ratio `N / D = A / B` (both powers one) it wants more parameters
for each piece of data.

**Audit of the connection (8 Dec 2026). Tools only.** Apart from the ReLU bound of Section 11, which has a slope limit, the Lean
statements of this page have no slope limit, nearest distance, squeeze or travel in them. The page
shares methods with the book and is not evidence for the squiggly line
conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## What is not shown

- **Why loss has this form.** It is a fit to measurements. The model term is
  bounded for one-input functions only, and the data term is not derived at
  all. **open**
- **That the form holds.** In the sweep of Section 15 it did not hold well
  enough to place the best split. **open**
- **The powers.** About 0.34 and 0.28 are the paper's fit for language
  models. The sweep found
  0.92 and 0.24 for a different learner.
- **The derived model term as the loss.** Section 11 derives an upper bound
  `4 × slope_limit² / units²` for one input. That the loss of the best network
  falls as fast as this and no faster is not shown: a lower bound needs a
  target that no network of that size can follow. For many inputs the power
  depends on the number of inputs, and no such bound is here. **open**
- **Compute as parameters times data.** That is a fair count for one pass
  over the data with a model of fixed shape. It is an assumption.
- **A floor for squared error or for continuous outcomes.** `gibbs` is for
  log-loss on finitely many outcomes.
- **Three parameters per number, twenty tokens per parameter.** The first is
  a rule of thumb, the second is the paper's model. Neither is tested here.

## Run it yourself

[`compute_budget.ipynb`](compute_budget.ipynb) has 32 checks and controls: 27
passed. The five that failed are all about the sweep (H1, H2, H3, the control
of H3, and H5). The twelve theorem checks and their controls passed. Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-batches-small-steps-and-budgets/compute-budget/compute_budget.ipynb
```

The results are saved in `compute_budget_results.json`.

## Check yourself

1. The loss above the floor is `3 / N + 12 / D` and the budget is 400. Which
   split is best, and what is the loss?
2. At that split you get a budget four times as large. What do you do?
3. The loss above the floor is `1 / N² + 1 / D`, budget 256. Where is the
   best split?

**Answers.** (1) Equal terms give `N / D = 3 / 12`, so `N = 10`, `D = 40`.
Each term is 0.3 and the loss is 0.6; `4 × 3 × 12 / 400 = 0.36 = 0.6²`
(`balanced_split_loss_squared`). (2) Double both: `N = 20`, `D = 80`
(`balanced_split_scales_together`), loss 0.3. (3) `2 / N² = 1 / D` gives
`D = N² / 2`, so `N³ = 512`, `N = 8`, `D = 32`. The terms are `1/64` and
`1/32`.

## Key takeaways

- With equal powers, the best split has equal terms, and parameters and data
  grow together (**proved**).
- With unequal powers `a` and `b`, balance `a × model term` with
  `b × data term`: no split of the same budget does better, and a formula
  gives that split for every budget (**proved**).
- The two-term form is chosen, not derived. In one sweep it **failed** to
  place the best split.
- The floor under all of it is the entropy of the data (**proved**, for
  finitely many outcomes).

## Our contributions

No new results: the best split of a two-term loss is elementary, and the page adds Lean proofs
and a sweep where the predictions failed.

- **Negative result.** The two-term loss, fitted on small budgets for ridge regression on
  random ReLU features, was predicted to give the best split of larger budgets. The best
  parameter count was off by 2.5 to 4 times on 4 of 4 held-out budgets, and the predicted split
  lost 26% to 54% (5 seeds). **failed**.
- **Negative result.** In the same sweep the best parameter count was predicted to grow with
  the budget with slope within 0.15 of 0.205. The slope was 0.560. **failed**.
- **New proof in Lean.** The best split of a fixed budget between model size and data for
  unequal powers; the proof checked by Lean
  (`with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`) was
  written for this book. **proved**.
- **New proof in Lean.** The formula's split is the only best one, the two sizes grow as the
  stated powers of the budget, and for a curve of one input on 0 to 1 with slope at most `slope_limit`, the interpolating ReLU network has a mean squared error at most
  `4 × slope_limit² / units²`
  (`no_other_split_of_the_same_budget_does_as_well_as_the_one_in_closed_form`). **proved**.
- **Known.** The compute-optimal split of parameters and data (Hoffmann and others 2022), here
  by the weighted inequality of arithmetic and geometric means.
- **Known.** Gibbs' inequality: no model or code beats the entropy of the data.

## Bibliography

- [@hoffmann2022chinchilla]
