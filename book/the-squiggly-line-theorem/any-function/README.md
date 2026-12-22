# The theorem for any function

**In the repository:**
[`Compression.lean`](Compression.lean),
[`Instances.lean`](Instances.lean),
[`TentCloser.lean`](../../connection-to-the-wind-tunnel/folds/TentCloser.lean).
**You need:** the chapter [The theorem for sines](../the-sine/README.md).

> **Why it matters.** It shows that the theorem is about squeezing a curve sideways, not about sines. Anything a network computes can be squeezed in the same way, so the theorem is not an accident of one family.
>
> **Where it fits.** The end of Part I. Part II asks what squeezing means for neural networks: folds, depth, and the distance the weights travel.

## The idea

Look back at the chapter [The theorem for sines](../the-sine/README.md) and ask what was special about the sine. The
answer is: nothing. All that was used is that raising the frequency
squeezes the curve sideways.

So take any model, of any number of inputs, and squeeze it:

```
squeezed_model(input) = model(squeeze_factor × input)
```

Every wiggle of the model becomes `squeeze_factor` times narrower. Three
things follow, and each is one line of reasoning.

- **Closer.** If the model covered the labels within `reach`, the squeezed
  one covers them within `reach / squeeze_factor`. The label you wanted
  is still there. It is just `squeeze_factor` times nearer.
- **Steeper.** If the model had slope at most `slope_limit`, the squeezed
  one has slope at most `squeeze_factor × slope_limit`. The same climb
  now happens over a shorter run.
- **No better.** If the output has the same distribution at every input,
  squeezing only changes which input is read. The marginals are the
  same, so by the chapter [What the loss cannot see](../the-blind-loss/README.md) the expected loss is the same.

The sine is the special case of `sin` squeezed by its frequency, with
`reach = PI`.

**A common misunderstanding.** "Any number of inputs" does not make this
a theorem about any thin folded sheet, such as the surface of a brain.
The model has to be a function: one output for each input. The three
claims are about the gap between two distances, the one straight up and
the nearest one. A sheet that folds back over itself has no "straight
up", so it has no vertical error. Then the nearest distance is the only
error there is, and closer is simply better. **argued**

A second one: more inputs do not call for more terms or more weights.
One squeeze factor divides the reach, whatever the number of inputs. The
price is paid in slope. Fitting a given target function closely is
another task, and nothing here says that is cheap.

![One model, a sum of four sines, squeezed by 1, 2 and 4. The reach shrinks from 2.81 to 1.41 to 0.70 and the steepest slope grows from 2.1 to 4.3 to 8.5.](squeeze.png)

## The statement

The squeeze is one line:

```lean
def COMPRESS (squeeze_factor : ℝ) (model : Model Inputs) : Model Inputs :=
  fun input => model (squeeze_factor • input)
```

The theorem, `squiggly_line_theorem_general`, has the same four claims as
the sine version, with `reach / squeeze_factor` in the place of
`PI / frequency`. Here is its first claim.

```lean
    -- Claim 1: the distance is squeezed between two bounds.
    let claim_1_distance_is_squeezed : Prop :=
      ∀ {squeeze_factor : ℝ}, 0 < squeeze_factor →
        ∀ (parameters : random_model.Param) (data_point : DataPoint Inputs),
          let squeezed_model :=
            (random_model.compress squeeze_factor).eval parameters
          let vertical_error   := GET_VERTICAL_ERROR squeezed_model data_point
          let nearest_distance := GET_NEAREST_DISTANCE squeezed_model data_point
          let slope_bound      := √(1 + (squeeze_factor * slope_limit) ^ 2)  -- Pythagoras: 1 across, squeeze_factor * slope_limit up
          let lower_bound      := vertical_error / slope_bound               -- a curve no steeper than that cannot pass any closer
          let upper_bound      := reach / squeeze_factor                     -- the covering distance, squeezed
          let label_is_in_range :=
            GET_LABEL data_point ∈ label_range
          let is_above_lower_bound := lower_bound ≤ nearest_distance
          let is_below_upper_bound := nearest_distance ≤ upper_bound
          label_is_in_range →
            is_above_lower_bound ∧ is_below_upper_bound
```

The givens of the theorem are the three things the argument needs: every
draw of the random model covers the labels within `reach`, no draw is
steeper than `slope_limit`, and the output has the same distribution at
every input (`HAS_HOMOGENEOUS_MARGINALS`).

## Why it is true

The three lemmas are the three bullets above.

| Fact | Lemma |
|---|---|
| closer | `COVERS_WITHIN.squeezing_divides_the_reach` |
| steeper | `squeezing_multiplies_the_slope_limit` |
| no better | `squeezing_does_not_change_the_marginals` |

Take "closer". The squeezed model at an input reads the old model at
`squeeze_factor × input`. The old model hits the wanted label somewhere
within `reach` of that. Divide that place by `squeeze_factor` and you
have an input of the squeezed model that hits the label, and it is within
`reach / squeeze_factor`.

![Diagram of the squeeze, a schematic. Top: the model sin(x) with a window of reach π round the input π and its steepest slope 1; the nearest input where the model says 0.5 is 0.5236 away. Bottom: the squeezed model, sin(4 × input), which is model(4 × input): the window shrinks to π / 4, the nearest input where it says 0.5 is 0.1309 away, and the steepest slope is 4.](../two-distances/diagram-squeeze-axis.png)

*Diagram of the step above for the squeeze factor 4, drawn by `book/the-squiggly-line-theorem/two-distances/diagrams.ipynb`;
it is a schematic. Compare the two shaded windows: the squeezed model reads the
old one four times as fast, so its window is a quarter as wide. Compare the red
tangents: the same climb in a quarter of the run is four times steeper.*

After that the proof is the chapter [The theorem for sines](../the-sine/README.md) again with new names.

## One dial, many names

The squeeze factor turns up all over deep learning under other names.
The proofs for the first three rows call this same file. Temperature is
the same trade, proved on its own.

| The dial | Where | Chapter |
|---|---|---|
| frequency of a sine | Fourier features | 6, 11 |
| one over the width of a bump | radial basis functions | 11 |
| stride of a convolution | reading every second position squeezes by two | 14 |
| one over the temperature | the slope of the scores of a softmax | 14, 15 |

Each time, the trade is the same: closer, steeper by the same factor, and
no better in loss.

**A common misunderstanding.** The dial is a frequency, and in a circuit
a higher frequency draws more power. So it is tempting to read "steeper"
as "costs more energy". The theorem proves bounds on a slope and on a
distance. It says nothing about power, heat or effort.

## Models that meet the conditions

The theorem asks three things of a random model: every draw covers the labels within a reach, every draw has a slope
limit, and the output has the same distribution at every input. In Lean the three are one structure,
`MEETS_THE_CONDITIONS_OF_THE_THEOREM`, the four claims are one statement, `OBEYS_THE_FOUR_CLAIMS`, and one theorem joins
them, `a_model_that_meets_the_conditions_obeys_the_four_claims` ([`Instances.lean`](Instances.lean)). To put a new
model under the theorem, prove the three conditions for it. Three models of the book are proved to meet them:

- the egg carton with one dominant term (`the_egg_carton_meets_the_conditions_of_the_theorem`, the chapter
  [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md));
- the sinusoidal score of an attention head with a dominant channel
  (`the_sinusoidal_score_meets_the_conditions_of_the_theorem`, the chapter
  [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md));
- the tent wave with a random shift, which a stack of tent layers is a squeezed draw of
  (`the_tent_wave_meets_the_conditions_of_the_theorem`, the chapter
  [Folds](../../connection-to-the-wind-tunnel/folds/README.md)).

## What is not shown

The theorem says what squeezing does. It does not say how squiggly a
network with **random** weights is to begin with, which is the `reach` of
such a network as it grows. That is the open half of claim 2 of the chapter [Two distances](../two-distances/README.md). See the chapter [What is not here](../../what-is-not-here/what-is-not-here/README.md).

![Bars for the model and the same model squeezed by 8, relative to the model. The reach falls to 0.13, the steepest slope rises to 8, and the average loss at the start stays at 1.](before-and-after-squeeze.png)

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model, or is asked of its trained form in another row.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `squiggly_line_theorem_general` in `Compression.lean`: the nearest distance is between the vertical error over `√(1 + (squeeze × slope limit)²)` and `reach / squeeze`. |
| Vanishes | proved | the same theorem: the expected nearest distance goes to zero as the squeeze grows, because it is at most `reach / squeeze`. |
| Flat | proved | the same theorem: no expected regression loss changes, because squeezing keeps every one-point marginal. |
| Warp | proved | the same theorem: a warp of size at most `reach / squeeze` fits any target in the range. |
| Learns faster | open | the theorem is about the model at the start; nothing is trained here. It would be valuable to know whether a squeezed model, which starts nearer to every label, reaches a given loss in fewer steps for any model, and the variants say it does not always (the egg carton head). |
| Double descent | open | no test error is computed here. A statement for any squeezed model, about where the test error peaks as the squeeze grows, would put the double descent pages under one theorem. |
| Robustness | open | the slope tax is proved for any model, which is why closeness costs steepness, but a statement that a squeezed model is less robust to a small change of the input is not made here ([the dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) is the place). |
| Spectral bias | open | whether a squeezed model learns its low frequencies first and its high ones later is not studied here ([spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) is the place). |
| Benign overfitting | n/a | the theorem is about any random function at the start. A habit of training needs a model with weights and a rule that changes them, and the theorem has neither. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Depth separation | n/a | the theorem is about one function, however it is built. [Folds](../../connection-to-the-wind-tunnel/folds/README.md) answers the question for ReLU networks. |
| Skip and norm | n/a | the theorem has no layers. [Folds](../../connection-to-the-wind-tunnel/folds/README.md) is the row with a stack. |
| Weight decay | n/a | the theorem is about any random function at the start. A habit of training needs a model with weights and a rule that changes them, and the theorem has neither. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Flat minima | n/a | the theorem is about any random function at the start. A habit of training needs a model with weights and a rule that changes them, and the theorem has neither. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Pruning | n/a | the theorem is about any random function at the start. A habit of training needs a model with weights and a rule that changes them, and the theorem has neither. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Forgetting | n/a | the theorem is about any random function at the start. A habit of training needs a model with weights and a rule that changes them, and the theorem has neither. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Edge of stability | n/a | the theorem is about any random function at the start. A habit of training needs a model with weights and a rule that changes them, and the theorem has neither. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |
| Same kernel | n/a | the theorem is about any random function at the start. A habit of training needs a model with weights and a rule that changes them, and the theorem has neither. Each row of [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) asks the question of its own model. |

## Run it yourself

[`squeeze.ipynb`](squeeze.ipynb) squeezes a model
that is not a single sine: a sum of four sines with random phases. For
squeeze factors 1, 2, 4 and 8 the measured reach is 2.81, 1.41, 0.70 and
0.35, and the steepest slope is 2.1, 4.3, 8.5 and 17. Each is the factor
times the first. The average loss at the start stays at 0.406 at every
factor, to within 0.0003. This is one model of one kind. The proof is
`squiggly_line_theorem_general`.

## Check yourself

1. A model covers its labels within 2 and has slope at most 1. You
   squeeze it by 10. What are the new reach and slope limit?
2. For that squeezed model, a data point has vertical error 1. Between
   which two numbers does the nearest distance lie?
3. Why does "no better" need the same distribution at every input?

**Answers.** (1) Reach 0.2, slope limit 10. (2) Between `1 / √101`, about
0.1, and 0.2. (3) Squeezing changes which input is read at each place.
If the output's distribution differed from input to input, that could
change the marginals, and then the chapter [What the loss cannot see](../the-blind-loss/README.md) would not apply.

Previous: [What the loss cannot see](../the-blind-loss/README.md) · Next: [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md)
