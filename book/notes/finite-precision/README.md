# Finite precision: the sandwich without the axiom of choice

**In the repository:**
[`QuantisedSandwich.lean`](../../the-squiggly-line-theorem/slope/QuantisedSandwich.lean),
[`FloatNotation.lean`](../../the-squiggly-line-theorem/slope/FloatNotation.lean),
notebook [`finite_precision.ipynb`](finite_precision.ipynb),
predictions [`PREDICTIONS-finite-precision.md`](PREDICTIONS-finite-precision.md).
**You need:** [Slope](../../the-squiggly-line-theorem/slope/README.md).

A computer does not hold real numbers. This page states the slope sandwich and a few other theorems again
on numbers of finite precision, and asks what the proofs then need. Each statement is marked **proved** (in
Lean) or **measured** (in the notebook, one seed).

## What the real-number proof uses

`#print axioms` lists `propext`, `Classical.choice` and `Quot.sound` for both sides of the sandwich of
`Sandwich.lean` (**measured**, Lean 4.36.0-rc1). The statement itself needs the completeness of the reals
twice: the nearest distance is an infimum, and the stretch is a square root.

## The quantised sandwich

Store every input and output as a whole number of grid steps, with one scale for both. Then:

- the nearest point is found among the inputs within the vertical error, a finite search;
- distances are compared by their squares, so there is no square root.

For a quantised model with a slope limit the right side holds with the same constant and no slack.
**Proved:**

```lean
theorem on_a_grid_the_squared_vertical_error_is_at_most_the_squared_stretch_times_the_nearest
    {model : Int → Int}
    {slope_limit : Nat}
    (slope_is_bounded : HAS_GRID_SLOPE model slope_limit)
    (input label : Int) :
    let vertical_error := GET_STEPS_APART label (model input)
    let nearest_squared := GET_NEAREST_SQUARED model input label
    vertical_error ^ 2 ≤ (1 + slope_limit ^ 2) * nearest_squared := by
```

The left side is `on_a_grid_the_nearest_squared_distance_is_at_most_the_squared_vertical_error`, and
`on_a_grid_no_point_of_the_curve_is_nearer_than_the_nearest_found_in_the_window` says that the finite
search misses nothing. `#print axioms` lists no `Classical.choice` for any theorem of the file (**proved**
to the extent that Lean's kernel checks it; the list is in the next section).

**Rounding.** A computed model is usually not the model that has the slope limit; it is that model
rounded. If it is within `rounding` steps of it, the vertical error loses twice the rounding before it is
compared. **Proved:**

```lean
theorem on_a_grid_rounding_the_model_costs_twice_the_rounding_in_the_sandwich
    {model computed_model : Int → Int}
    {slope_limit rounding : Nat}
    (slope_is_bounded : HAS_GRID_SLOPE model slope_limit)
    (is_close : ∀ input, GET_STEPS_APART (computed_model input) (model input) ≤ rounding)
    (input label : Int) :
    let vertical_error := GET_STEPS_APART label (computed_model input)
    let nearest_squared := GET_NEAREST_SQUARED computed_model input label
    (vertical_error - 2 * rounding) ^ 2 ≤ (1 + slope_limit ^ 2) * nearest_squared := by
```

The term cannot be left out: the curve `0.5` has slope limit 0, rounded it may jump from 0 to 1, and for
the label 4 at input 0 the squared vertical error is 16 against a squared nearest distance of 10
(**measured**, a case written by hand).

## Other theorems on the grid

| Theorem on the reals | On the grid (**proved**) | What changes |
|---|---|---|
| stacked layers multiply slope limits | `on_a_grid_stacking_two_layers_multiplies_their_slope_limits` | nothing |
| a sum of waves or features climbs at most the weighted sum of the slopes | `on_a_grid_quantised_weights_give_a_slope_limit_of_the_weighted_sum` | weights are whole numbers |
| a curve takes every value between two of its values | `on_a_grid_a_curve_comes_within_half_a_step_of_every_value_in_between` | it only comes within half of the slope limit |

```lean
theorem on_a_grid_a_curve_comes_within_half_a_step_of_every_value_in_between
    {model : Int → Int}
    {slope_limit : Nat}
    (slope_is_bounded : HAS_GRID_SLOPE model slope_limit)
    (start label : Int)
    (starts_below : model start ≤ label) :
    ∀ step_count : Nat, label ≤ model (start + step_count) →
      ∃ input, start ≤ input ∧ input ≤ start + step_count
        ∧ 2 * GET_STEPS_APART label (model input) ≤ slope_limit := by
```

The axioms Lean reports for the theorems of the file (**measured**, `#print axioms`):

```
the_smallest_is_at_most_every_value                                    propext, Quot.sound
the_smallest_is_one_of_the_values                                      propext, Quot.sound
on_a_grid_no_point_of_the_curve_is_nearer_than_the_nearest_found_..    propext, Quot.sound
on_a_grid_the_nearest_squared_distance_is_at_most_the_squared_..       propext, Quot.sound
on_a_grid_rounding_the_model_costs_twice_the_rounding_in_the_sandwich  propext, Quot.sound
on_a_grid_the_squared_vertical_error_is_at_most_the_squared_..         propext, Quot.sound
on_a_grid_stacking_two_layers_multiplies_their_slope_limits            propext
on_a_grid_quantised_weights_give_a_slope_limit_of_the_weighted_sum     propext, Quot.sound
on_a_grid_a_curve_comes_within_half_a_step_of_every_value_in_between   propext, Quot.sound
the_two_extra_bits_say_where_the_dropped_bits_lie                      propext, Quot.sound
the_rounding_of_a_float_mantissa_is_within_half_a_unit                 propext, Quot.sound
```

Two steps of an ordinary proof brought choice in and had to be written by hand: `omega` on a goal that is
a negation, and a `simp` lemma about `!=` that picked an instance built with choice.

## `Float`

Lean's `Float` is IEEE binary64, and in this toolchain its `add`, `mul` and `sqrt` are defined on
`Float.Model`, a bit pattern with a proof that it is valid. No lemmas come with it. One step is proved
here: when `add` or `mul` drops the low bits of an exact mantissa and rounds to nearest, ties to even, the
result is within half a unit of the exact one. **Proved:**

```lean
theorem the_rounding_of_a_float_mantissa_is_within_half_a_unit
    (mantissa shift : Nat) :
    let dropped := Nat.repeat ExtendedMantissa.shiftRightOne (shift + 1)
      (ExtendedMantissa.mk mantissa false false)
    let rounded_value := 2 ^ (shift + 1) * dropped.roundedMantissa
    let half_a_unit := 2 ^ shift
    rounded_value ≤ mantissa + half_a_unit ∧ mantissa ≤ rounded_value + half_a_unit := by
```

**The sandwich over `Float` is not proved.** What is missing is the step from the rounded mantissa to the
value of the whole 64 bit number (the choice of exponent, overflow, numbers below the normal range, and the
packing), then the same for `sqrt`. So for `Float` the statements below are measurements.

For a straight line the sandwich is an equality, so there is no room for rounding.

| Prediction | Outcome |
|---|---|
| F1. The computed bound fails in at least 1 line in 100, never by more than 8 eps | first part held (27 in 100 in `float64` and in `float32`); **second part failed**: up to 18 eps and 22 eps |
| F2. The stretch overflows from `L` of about 1.3e154 (`float64`) or 1.8e19 (`float32`) and never decreases between neighbours | held: infinite at 1.4e154 and 1.9e19, no decrease in 1,000,000 pairs |
| Q1. No failure of the quantised sandwich | held: 0 of 20,000 |
| Q2. Without the rounding term at least one failure, with it none | **first part failed**: no failure in 20,000 random cases; with the term none |

![Histogram of vertical error minus stretch times nearest distance over random straight lines, in units of eps; about a quarter of the lines lie right of zero.](float-sandwich-excess.png)

*Measured. The exact value of the plotted number is 0 for every line.*

An overflowing stretch does no harm to the inequality, which then reads "at most infinity" and says nothing.

## The sign `₣`

`FloatNotation.lean` defines `₣` (U+20A3, the French franc sign) as a scoped notation for `Float`, to
stand beside `ℝ`. **It is a label only:** `₣` is `Float` and nothing more, and writing a type this way proves
nothing about it.

![The signs ℝ, ₣ and F in five fonts; DejaVu Serif has no ₣, and Consolas and Georgia have no ℝ.](franc-sign-in-the-fonts.png)

In DejaVu, the fonts of the PDF, `₣` is an F with a short bar across its stem; in Consolas and Georgia it
has two bars or a long one. DejaVu Serif, the body font of the PDF, has no `₣`, so
`book/pdf/metadata.yaml` now takes it from DejaVu Sans. A test page built with the settings of the book:

![A line of prose and a line of Lean code with the sign, typeset by XeLaTeX.](franc-sign-in-the-pdf.png)

![The same two lines as a web page with the style of the site, in Microsoft Edge on Windows.](franc-sign-on-the-site.png)

*Both are renders of a test page on one Windows machine, not of the published book or site. Other systems
choose other fonts for the site.*

## What is not shown

- The `Float` sandwich, as said above.
- Only five kinds of statement are redone on the grid. Theorems that average over a continuum of phases,
  or take a limit in the frequency, have no grid form here.
- The grid version of the sandwich assumes one scale for inputs and outputs.

## Our contributions

The facts are elementary; the Lean proofs were written for this book.

- **New proof in Lean.** The slope sandwich on whole numbers, with the cost of rounding the model, with no axiom of choice. **proved**.
- **New proof in Lean.** The rounding of a mantissa in Lean's model of `Float` is within half a unit. **proved**.
