# A trained wave series

**In the repository:** nothing yet. This page is a placeholder.

> **Why it matters.** The sum of waves in this book is drawn and not trained. This page names what
> training it would have to answer.
>
> **Where it fits.** A placeholder page next to [Sums of waves and fractal
> curves](../the-wave-series/README.md): nothing on it is established yet.

> **Placeholder.** This page names a model and the questions that are open about it. Nothing on it is
> proved or measured. It is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The chapter [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) draws a sum of waves whose frequencies grow by a
fixed ratio, and trains nothing. This is the same sum with its amplitudes and phases trained.

## The model

The model is `sum over k of a_k × sin(r^k × x + p_k)`: the frequencies are the powers of a ratio `r`, and the
amplitudes `a_k` and phases `p_k` are trained by gradient descent. The dial is the ratio `r`. It differs from
[a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), whose frequencies are the whole numbers 1 to `n`.

Waves at frequencies that grow by a fixed ratio are the position signal of the transformer (Vaswani et al. 2017)
[@vaswani2017attention] and the input features of neural radiance fields, where the ratio is 2
[@mildenhall2020nerf]. Tancik et al. 2020, "Fourier features let networks learn high frequency functions in low
dimensional domains" [@tancik2020fourier], compare such features with frequencies drawn at random.

## Why it is in the table

The sums of waves of [the wave series](../../connection-to-surfaces-and-waves/the-wave-series/README.md) have nothing to train. So every question about training
(does it learn faster, double descent, spectral bias and the habits of training) cannot be asked there. Here
it can. This row takes those cells of the wave series.

## Weight decay, pruning and forgetting

The model is not linear in its phases, but it draws the same curves as a model that is:
`a × sin(f × x + p)` is `c × sin(f × x) + d × cos(f × x)` with `c = a × cos p`, `d = a × sin p` and
`c² + d² = a²`. So the squared error with a decay on the amplitudes is the loss of a linear model in `c` and
`d`, and its best amplitudes and phases are a fit of that model
(`the_best_amplitudes_and_phases_are_a_fit_of_the_linear_model`). Three habits follow, **proved** in
[`PhasedWaves.lean`](PhasedWaves.lean). They are statements about the best amplitudes and phases. The path
of gradient descent on amplitudes and phases is another path than on `c` and `d`, and nothing is proved
about it here.

Moving the best waves anywhere else, as later training does, costs the squared change of the curve on the
data plus the decay times the squared change of `c` and `d`.

```lean
theorem moving_the_best_waves_costs_the_move_cost_of_their_change
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (decay : ℝ)
    (amplitudes phases : WaveIndex → ℝ)
    (is_best : ∀ other_amplitudes other_phases,
      GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        ≤ GET_PHASED_LOSS frequencies inputs labels decay
            other_amplitudes other_phases)
    (new_amplitudes new_phases : WaveIndex → ℝ) :
    let change := GET_WAVE_WEIGHTS new_amplitudes new_phases
      - GET_WAVE_WEIGHTS amplitudes phases
    GET_PHASED_LOSS frequencies inputs labels decay new_amplitudes new_phases
      = GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        + GET_MOVE_COST (GET_WAVE_PREDICT frequencies inputs) decay change := by
```

Setting one amplitude to zero costs its square times what a wave of amplitude one at that phase costs.

```lean
theorem pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (decay : ℝ)
    (amplitudes phases : WaveIndex → ℝ)
    (is_best : ∀ other_amplitudes other_phases,
      GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        ≤ GET_PHASED_LOSS frequencies inputs labels decay
            other_amplitudes other_phases)
    (pruned_wave : WaveIndex) :
    let pruned_amplitudes := Function.update amplitudes pruned_wave 0
    let cost_of_the_unit_wave :=
      (∑ point, Real.sin (frequencies pruned_wave * inputs point
          + phases pruned_wave) ^ 2) + decay
    GET_PHASED_LOSS frequencies inputs labels decay pruned_amplitudes phases
      = GET_PHASED_LOSS frequencies inputs labels decay amplitudes phases
        + amplitudes pruned_wave ^ 2 * cost_of_the_unit_wave := by
```

Less decay gives amplitudes that are at least as large.

```lean
theorem less_decay_on_the_amplitudes_gives_amplitudes_at_least_as_large
    (frequencies : WaveIndex → ℝ)
    (inputs labels : DataIndex → ℝ)
    (small_decay large_decay : ℝ)
    (less_decay : small_decay < large_decay)
    (small_amplitudes small_phases large_amplitudes large_phases : WaveIndex → ℝ)
    (small_is_best : ∀ amplitudes phases,
      GET_PHASED_LOSS frequencies inputs labels small_decay
          small_amplitudes small_phases
        ≤ GET_PHASED_LOSS frequencies inputs labels small_decay
            amplitudes phases)
    (large_is_best : ∀ amplitudes phases,
      GET_PHASED_LOSS frequencies inputs labels large_decay
          large_amplitudes large_phases
        ≤ GET_PHASED_LOSS frequencies inputs labels large_decay
            amplitudes phases) :
    ∑ wave, large_amplitudes wave ^ 2 ≤ ∑ wave, small_amplitudes wave ^ 2 := by
```

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model; the cell then names the row where it is asked.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | With a whole-number ratio `r` the series repeats after `2 × PI` at any trained amplitudes and phases, so for a label it takes, the nearest distance is at least the vertical error over `√(1 + (squeeze × slope limit)²)` and at most the period over the squeeze (`a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` and `a_network_on_sines_at_whole_multiples_of_a_frequency_repeats`, [`SqueezedColumn.lean`](../../the-squiggly-line-theorem/any-function/SqueezedColumn.lean)). The squeeze multiplies the input. With a ratio that is not a whole number no reach is known. |
| Vanishes | open | Not studied yet. |
| Flat | open | Not studied yet. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | open | Not studied yet. |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | n/a | The model has one layer. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has one layer. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | proved | The best amplitudes under less decay are at least as large, counted as the sum of squares (`less_decay_on_the_amplitudes_gives_amplitudes_at_least_as_large`, [above](#weight-decay-pruning-and-forgetting)). No run with decay. |
| Flat minima | open | Not studied yet. |
| Pruning | proved | Setting one amplitude of the best model to zero raises the summed squared error with decay by its square times the cost of a unit wave at that phase (`pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave`, [above](#weight-decay-pruning-and-forgetting)). |
| Forgetting | proved | Moving the best amplitudes and phases costs exactly the squared change of the curve on the data plus the decay times the squared change of the sine and cosine weights (`moving_the_best_waves_costs_the_move_cost_of_their_change`, [above](#weight-decay-pruning-and-forgetting)). |
| Edge of stability | open | Not studied yet. |
| Same kernel | open | Not studied yet. |

## What is to be done

The order of work of the book: the proof in plain English, then Lean, then a notebook with the prediction
written before the run, then this page, with a diagram and a graph.

- The model with the phases held fixed is linear in its weights: say which theorems of [the kernel](../../why-networks-obey-it/the-kernel/README.md) then apply as they stand.
- A notebook: the model trained at ratios 1.2, 2 and 3, the amplitude held fixed, with the steps to a given loss.
- Whether the low frequencies are learned first.

## Our contributions

No new result: this page names a known model and proves three facts about its best fit.

- **New proof in Lean.** Forgetting, pruning and weight decay at the best amplitudes and phases, through
  the linear model in sines and cosines. The proofs checked by Lean
  (`moving_the_best_waves_costs_the_move_cost_of_their_change`,
  `pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave`) were written
  for this book. **proved**.
- **Known.** A sine with a phase is a sum of a sine and a cosine, and ridge regression on those.
- **Known.** Sums of waves at frequencies in a fixed ratio, as in the position signal of the transformer (Vaswani and others, 2017) and Fourier features (Tancik and others, 2020).

## Bibliography

- [@vaswani2017attention]
- [@mildenhall2020nerf]
- [@tancik2020fourier]
