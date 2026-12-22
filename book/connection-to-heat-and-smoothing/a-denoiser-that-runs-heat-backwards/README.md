# A denoiser that runs heat backwards

**Proofs:** [`HeatBackwards.lean`](HeatBackwards.lean).
**Experiments:** [`heat_backwards.ipynb`](heat_backwards.ipynb), with the predictions written before the run in [`PREDICTIONS-heat-backwards.md`](PREDICTIONS-heat-backwards.md).
**In the repository:** the ideal denoiser is defined in [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), heat in [`HeatEquation.lean`](../heat/HeatEquation.lean), the squeeze in [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean).

> Add noise from a bell curve to the points of a data set. Whatever you then measure on the
> points is heated: every wave in it fades by `exp(−frequency² × time)`. A denoiser takes a
> noisy point back towards where it came from. That sounds like heat run backwards, and it
> is not.
>
> Heat cannot be run backwards on a curve. Undoing it multiplies an error at the frequency
> `k` by `exp(k² × time)`, so nothing with a slope limit undoes it. The best possible
> denoiser does something else: it returns the average of the training points that could
> have been the clean one. Its slope is the spread of those points over the noise squared,
> so the error that no denoiser removes is the noise squared times the slope of the ideal
> denoiser. At low noise it copies its training set. A model with a slope limit cannot follow it there (**proved**), and one small
> trained network did not: at a noise of a tenth of the half gap its slope was 3.8 where the
> ideal slope is 100, at a cost of 0.0002 in the loss, and its samples fell on the line
> between the training points (**measured**, one seed).

**How to read this page.** Section 1 shows with three numbers why heat has no way back.
Section 2 fixes the notation, with the standard names beside the book's words, and the
denoiser as PyTorch pseudocode. Section 3 is an example you can do by hand. Sections 4 to
10 are seven theorems, the one with the most other theorems under it first: what a slope
limit costs a network, why the noise level is a squeeze, the slope of the ideal denoiser,
why it copies its data at low noise, Tweedie's formula, why heat cannot be undone, and why
the squeeze and the heat time are one dial. Section 11 is what a trained network does,
Section 12 says why none of this is a time machine, and Section 13 is what to do with it.
Read a theorem's plain words first and its Lean statement only if you want the exact
hypotheses.

**Prerequisites.** **You need:** the chapters [Smoothing](../heat/README.md),
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) and
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).
Sections 4 and 11 use the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md),
and Section 12 the page [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md).

**Markers.** Each statement is marked. **Proved**: checked by Lean in the file above.
**Measured**: a number from the notebook. **Recollected**: from the literature, not checked
here. **Argued**: a reason in words. **Open**: not known. A prediction that was written
before a run and did not hold is reported as **failed**.

> **Where it fits.** The chapter [Smoothing](../heat/README.md) heats a curve that is given
> and trains nothing. This page is the model that is trained to undo a little heat: a
> diffusion model, on a line and on a squiggly line in the plane.

## 1. Heat has no way back: three numbers

Heat for the time 0.1 multiplies a wave of frequency `k` by the fade `exp(−k² × 0.1)`
([Smoothing](../heat/README.md), **proved**). To undo it you would multiply by one over
the fade. Suppose the heated curve is known to within 0.001, which is a good measurement.

| frequency of the wave | what heat leaves of it (the fade) | what undoing multiplies it by | what an error of 0.001 becomes |
|---|---|---|---|
| 1 | 0.905 | 1.105 | 0.0011 |
| 4 | 0.202 | 4.95 | 0.005 |
| 10 | 0.000045 | 22 026 | 22 |

(**proved**: `heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave`;
the numbers are the formula.)

![Three panels. A curve made of a slow wave and a fast wave. The same curve after heat for the time 0.1: the fast wave has almost gone. And what undoing the heat makes of an error of 0.001 at the frequency 10: a wave of amplitude 22.](heat-backwards-diagram.png)

*Diagram of the mechanism, drawn by [`heat_backwards.ipynb`](heat_backwards.ipynb).
Left: the curve `sin(x) + 0.5 sin(4x)`. Middle: after heat for the time 0.1 the slow wave is times 0.905 and the fast one times 0.202. Right: add a wave of frequency 10 and amplitude 0.001 to the heated curve, too small to see, and undo the heat. It comes back with the amplitude 22 and buries the curve. The numbers are the formula `0.001 × exp(10)`.*

The slow wave comes back. The fast wave comes back with whatever error sat on it,
multiplied by 22 026. An error at a frequency of 20 would be multiplied by `exp(40)`, a
number with 18 digits. So the way back exists on paper and nowhere else: Section 9 proves
that no map with a slope limit takes a heated curve back to the curve.

A denoiser is trained on noisy points and asked for the clean ones. If it did run heat
backwards it would have to be that map. The rest of the page says what it is instead.

## 2. Setting and notation

| The book's word | Standard name | What it is |
|---|---|---|
| noise level, `noise_level`, `σ` | standard deviation of the Gaussian noise | how far a noisy point is from its clean point, typically |
| heat time | diffusion time, `t = σ² / 2` | noise of level `σ` on the points is heat for the time `σ² / 2` on whatever is measured on them |
| fade | Fourier multiplier of the heat kernel | what heat leaves of a wave: `exp(−frequency² × time)` |
| ideal denoiser | posterior mean, Bayes estimator, minimum mean squared error denoiser, `E[clean ∣ noisy]` | the average of the training points, each weighted by how likely it is to be the clean one |
| shares | posterior probabilities, softmax weights | those weights; they add to one |
| spread | posterior variance, conditional variance | the weighted squared distance of the training points from the output |
| pull | residual, `denoised − noisy` | where the denoiser moves the noisy point |
| slope of the log density | score | the pull over the noise squared (Section 8) |
| bell sum | Parzen or kernel density estimate, up to a constant factor | one bell per training point, added up: the density of the noisy points |
| copies the data set | memorisation | the output is a training point |
| slope limit | Lipschitz constant | the largest slope of a model (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) |
| squeeze | input scale, frequency | `squeezed(input) = model(squeeze × input)` ([The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)) |
| smallest move | distance to the decision boundary, minimal adversarial perturbation | the smallest change of the input that changes the answer to a given point |

The model of the page, and the loss it is trained with:

```python
def add_noise(clean, noise_level):               # heat for the time noise_level**2 / 2
    return clean + noise_level * torch.randn_like(clean)

def ideal_denoiser(noisy, examples, noise_level):  # noisy: [m, d], examples: [n, d] -> [m, d]
    scores = -torch.cdist(noisy, examples) ** 2 / (2 * noise_level ** 2)   # [m, n]
    shares = torch.softmax(scores, dim=1)          # how likely each example is to be the clean one
    return shares @ examples                       # DENOISE_IDEALLY in the Lean files

def denoising_loss(network, examples, noise_level):
    noisy = add_noise(examples, noise_level)
    return ((network(noisy, noise_level) - examples) ** 2).mean()   # least for the ideal denoiser

def sampler_step(point, noise_level, next_noise_level, denoiser):   # from much noise to little
    direction = (point - denoiser(point, noise_level)) / noise_level
    return point + (next_noise_level - noise_level) * direction
```

The ideal denoiser is an attention head over the training set: the scores are minus the
squared distances over twice the noise squared, and the values are the training points
(**proved**, the chapter
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)).
A diffusion model trains a network on `denoising_loss` at many noise levels and makes new
points by running `sampler_step` from much noise to none ([@sohldickstein2015deep],
[@song2019generative], [@ho2020denoising], [@song2021score], **recollected**).

Sections 4 to 8 are for points on a line (one input, one output), except where a statement
says any number of dimensions. Section 9 is for curves of one input. The notebook also
trains on points in the plane.

## 3. An example you can do by hand

Two training points, at −1 and at 1. The noise level is 0.5, so `noise² = 0.25`. A noisy
point arrives at 0.2.

**The shares.** The scores are `−(0.2 + 1)² / 0.5 = −2.88` for the point at −1 and
`−(0.2 − 1)² / 0.5 = −1.28` for the point at 1. The difference is 1.6, so the shares are
`e^1.6 / (1 + e^1.6) = 0.832` for the point at 1 and 0.168 for the point at −1.

**The output.** `0.832 × 1 + 0.168 × (−1) = 0.664`. That is `tanh(0.8)`, and 0.8 is
`half_gap × input / noise² = 1 × 0.2 / 0.25` (Section 5).

**The spread, the slope and the error.** The spread is
`0.832 × (1 − 0.664)² + 0.168 × (−1 − 0.664)² = 0.094 + 0.465 = 0.559`. The slope of the
ideal denoiser at 0.2 is the spread over the noise squared, `0.559 / 0.25 = 2.24`
(Section 6). And 0.559 is the squared error that no denoiser can get under at this input:
the clean point was 1 with a chance of 0.832 and −1 with a chance of 0.168, and nothing in
the noisy point says which.

**Half way.** At the input 0 the shares are a half each, the output is 0, the spread is 1
and the slope is `1 / 0.25 = 4`: half the gap over the noise, squared. No slope of this
denoiser is larger.

**Halve the noise.** At the noise level 0.25 the slope half way is `1 / 0.0625 = 16`. The
whole curve is the curve at the noise 0.5 squeezed sideways by 4: its output at the input
0.05 is `tanh(0.05 / 0.0625) = tanh(0.8) = 0.664`, the output at 0.2 before (Section 5).

**The pull and the score.** The pull at 0.2 is `0.664 − 0.2 = 0.464`, and the slope of the
log of the density of the noisy points there is `0.464 / 0.25 = 1.86` (Section 8).

## 4. What a slope limit costs a network

### Theorem 1 (a model with a slope limit misses the ideal denoiser)

> Take two inputs. If the target rises by more between them than the model's slope limit
> allows, the model misses the target at one of the two by at least half of the shortfall.
> For the ideal denoiser of two training points at `−half_gap` and `half_gap`, the miss at
> `−reach` or at `reach` is at least
> `half_gap × tanh(half_gap × reach / noise²) − slope_limit × reach` (**proved**).

```lean
theorem a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples
    {model : RealFunction}
    {slope_limit : ℝ≥0}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (noise_level : ℝ)
    (half_gap : ℝ)
    {reach : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (half_gap_nonneg : 0 ≤ half_gap)
    (reach_nonneg : 0 ≤ reach) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let denoiser := DENOISE_IDEALLY noise_level examples
    let worst_miss :=
      max |model (-reach) - denoiser (-reach)| |model reach - denoiser reach|
    let shortfall :=
      half_gap * Real.tanh (half_gap * reach / noise_level ^ 2) - slope_limit * reach
    shortfall ≤ worst_miss := by
```

*Read aloud:* for a model with a slope limit, the larger of its two misses of the ideal
denoiser at the inputs `−reach` and `reach` is at least the rise of the denoiser up to
`reach` minus the most the model can rise.

```lean
theorem a_model_with_a_slope_limit_misses_a_steeper_target_by_half_the_shortfall
    {model : RealFunction}
    {slope_limit : ℝ≥0}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (target : RealFunction)
    (input other_input : ℝ) :
    let rise       := |target other_input - target input|
    let allowed    := slope_limit * |other_input - input|  -- the most the model can rise
    let worst_miss :=
      max |model input - target input| |model other_input - target other_input|
    (rise - allowed) / 2 ≤ worst_miss := by
```

*Read aloud:* for any target, the rise of the target minus the rise the slope limit allows,
halved, is at most the larger of the two misses.

**Idea of the proof.** Walk from one input to the other. The target rises by `rise`. That
rise is at most the miss at the first input, plus the rise of the model, plus the miss at
the second. The model rises by at most its slope limit times the distance. What is left
over has to be in the two misses, so one of them has at least half. For two training
points the target is the tanh of Section 5, which is odd, so its rise from `−reach` to
`reach` is twice its value at `reach`.

**With the numbers of Section 3.** Take `reach = noise² / half_gap`. The bound is
`half_gap × tanh(1) − slope_limit × noise² / half_gap`, and `tanh(1) = 0.762`. So a model
whose slope limit is under about three quarters of `(half_gap / noise)²` misses the ideal
denoiser by a definite amount. At the noise 0.1 with the points at −1 and 1 the ideal
slope is 100. A model with slope limit 10 misses by at least `tanh(1) − 0.1 = 0.66` at the
input 0.01 or −0.01, where the ideal denoiser has already made three quarters of its way
to a training point.

![Two panels. Left: the ideal denoiser of two points at the noise 0.2, a steep step, and three clipped lines of slope 2, 5 and 25 that cannot follow it. Right: the largest miss of a clipped line against its slope limit for three noise levels, with the lower bound of Theorem 1 under each curve.](denoiser-slope-tax.png)

*Graph of Theorem 1, **measured** by the section C10 of
[`heat_backwards.ipynb`](heat_backwards.ipynb). Left: the ideal denoiser of the points −1 and 1 at the noise level 0.2 (purple) and the models `clip(slope_limit × input, −1, 1)` for the slope limits 2, 5 and 25 (blue). Right: the largest miss of such a model against its slope limit (blue markers, for 30 slope limits from 0.5 to 200) and the lower bound of the theorem, the largest of `tanh(reach / noise²) − slope_limit × reach` over the reaches (green), for the noise levels 0.2, 0.5 and 1. The thin vertical lines are at `(1 / noise)²`, the slope of the ideal denoiser half way. In 1 800 cases (two families of models, six slope limits, three noise levels, 50 reaches) no miss was under the bound; the smallest slack is −2e-15, which is rounding.*

This is the slope tax of the chapter
[Slope](../../the-squiggly-line-theorem/slope/README.md), charged to a denoiser. Section 6
says how steep the target is, and Section 11 measures what a trained network does about
it.

## 5. The noise level is a squeeze

### Theorem 2 (lowering the noise by a factor squeezes the denoiser by the factor squared)

> For two training points the ideal denoiser is
> `half_gap × tanh(half_gap × input / noise²)`. At the noise `noise / factor` it is the
> denoiser at `noise`, squeezed sideways by `factor²`. So the smallest change of the input
> that changes its answer is divided by `factor²`, exactly (**proved**).

```lean
theorem lowering_the_noise_squeezes_the_denoiser_of_two_examples_by_the_factor_squared
    (noise_level : ℝ)
    (half_gap : ℝ)
    (factor : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0)
    (factor_ne_zero : factor ≠ 0) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let denoiser_at_lower_noise := DENOISE_IDEALLY (noise_level / factor) examples
    let squeezed_denoiser :=
      COMPRESS (factor ^ 2) (DENOISE_IDEALLY noise_level examples)
    denoiser_at_lower_noise = squeezed_denoiser := by
```

*Read aloud:* the ideal denoiser of two points at a noise divided by `factor` is the ideal
denoiser at the noise, read at `factor²` times the input.

```lean
theorem ideal_denoiser_of_two_examples_is_a_tanh
    (noise_level : ℝ)
    (half_gap : ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    denoised = half_gap * Real.tanh (half_gap * noisy_input / noise_level ^ 2) := by
```

*Read aloud:* with the two points at `−half_gap` and `half_gap`, the output is `half_gap`
times the tanh of `half_gap × noisy_input / noise_level²`.

```lean
theorem lowering_the_noise_divides_the_smallest_move_of_the_denoiser_of_two_examples
    (noise_level : ℝ)
    (half_gap : ℝ)
    {factor : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (factor_pos : 0 < factor)
    (noisy_input : ℝ)
    (answer : ℝ) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let stretched_input := factor ^ 2 * noisy_input   -- the input the denoiser at the higher noise reads
    let move_at_lower_noise :=
      GET_SMALLEST_MOVE_TO_LABEL (DENOISE_IDEALLY (noise_level / factor) examples)
        noisy_input answer
    let move_at_the_noise :=
      GET_SMALLEST_MOVE_TO_LABEL (DENOISE_IDEALLY noise_level examples)
        stretched_input answer
    move_at_lower_noise = move_at_the_noise / factor ^ 2 := by
```

*Read aloud:* the distance from a noisy input to the nearest input where the denoiser at
the lower noise gives a wanted answer is the same distance for the denoiser at the noise,
measured from the stretched input, divided by `factor²`.

**Idea of the proof.** With two points the two bells share a common factor, and what is
left is `e^u` for one point and `e^−u` for the other, with `u = half_gap × input / noise²`.
Their weighted difference over their sum is `tanh(u)`. The input enters only through `u`,
and dividing the noise by `factor` multiplies `u` by `factor²`: the same as multiplying the
input by `factor²`. A model read at a multiple of its input is a squeezed model, and
Theorem 4 of the page
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
says what a squeeze does to the smallest move.

So a third of the noise is a squeeze by nine. Everything that page proves for a squeezed
model holds for the denoiser as its noise falls: it is closer to its two answers, steeper,
and easier to tip from one answer to the other, all by the same factor.

![Two panels. Left: the ideal denoiser of two points for five noise levels, an S-shaped curve that gets steeper as the noise falls. Right: its slope half way against the noise level on log axes, a straight line, with the trained network's slope leaving the line below a noise of 0.5.](ideal-denoiser-tanh.png)

*Graph of Theorem 2, **measured** by the sections C7 and P1 of
[`heat_backwards.ipynb`](heat_backwards.ipynb). Left: the ideal denoiser of the points −1 and 1 at the noise levels 2, 1, 0.5, 0.25 and 0.1. Each is the one before it, squeezed. Right: the slope half way against the noise level: the formula `(1 / noise)²` (green), the slope of the ideal denoiser by a difference (blue) and the slope of the trained network of Section 11 (purple). The tanh form and the squeeze hold to 1e-15, and the slope half way is the formula to 1e-9 in ratio.*

**A common misunderstanding.** "Less noise is an easier problem, so the denoiser gets
simpler." The problem gets easier: the error falls. The function gets harder: its slope
half way between two training points is `(half_gap / noise)²`, which is 100 at a tenth of
the half gap and 10 000 at a hundredth. The last, low-noise steps of a diffusion model ask
for the steepest function.

## 6. The slope of the ideal denoiser

### Theorem 3 (the slope is the spread over the noise squared)

> On a line, the slope of the ideal denoiser at a noisy input is the weighted spread of the
> training points about its output, over the noise squared. So the error that no denoiser
> removes is the noise squared times the slope of the ideal denoiser. The slope is never
> below zero, it is at most half the width of the data over the noise, squared, and two
> training points reach that ceiling half way between them (**proved**).

```lean
theorem ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let shares :=
      APPLY_SOFTMAX fun j =>
        -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)  -- how likely each example is to be the clean one
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let spread   := ∑ i, shares i * (examples i - denoised) ^ 2
    HasDerivAt (DENOISE_IDEALLY noise_level examples) (spread / noise_level ^ 2)
      noisy_input := by
```

*Read aloud:* with the shares as weights, the ideal denoiser has the slope `spread /
noise_level²` at the noisy input, where the spread is the weighted sum of the squared
distances of the examples from the output.

```lean
theorem error_no_denoiser_removes_is_noise_squared_times_the_slope_of_the_ideal_denoiser
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let shares :=
      APPLY_SOFTMAX fun j =>
        -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let least_error := ∑ i, shares i * (examples i - denoised) ^ 2
    let slope       := deriv (DENOISE_IDEALLY noise_level examples) noisy_input
    least_error = noise_level ^ 2 * slope := by
```

*Read aloud:* the least possible weighted squared error at a noisy input is the noise
squared times the slope of the ideal denoiser there.

```lean
theorem ideal_denoiser_slope_is_at_most_half_the_width_over_the_noise_squared
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    {lowest highest : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (examples_are_between : ∀ i, lowest ≤ examples i ∧ examples i ≤ highest) :
    let slope   := deriv (DENOISE_IDEALLY noise_level examples) noisy_input
    let ceiling := ((highest - lowest) / (2 * noise_level)) ^ 2
    slope ≤ ceiling := by
```

*Read aloud:* if every example is between `lowest` and `highest`, the slope is at most
`((highest − lowest) / (2 × noise_level))²`.

```lean
theorem two_examples_reach_that_slope_at_the_point_half_way
    (noise_level : ℝ)
    (examples : Fin 2 → ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let half_way := (examples 0 + examples 1) / 2
    let gap      := examples 1 - examples 0
    let slope    := deriv (DENOISE_IDEALLY noise_level examples) half_way
    slope = (gap / (2 * noise_level)) ^ 2 := by
```

*Read aloud:* half way between two examples the slope is `(gap / (2 × noise_level))²`.

**Idea of the proof.** The denoiser is a ratio: the training points summed with their
bells, over the bell sum. The slope of one bell is the bell times the offset of its centre
from the input, over the noise squared. Take the slope of the ratio and collect terms: what
is left is the weighted mean of the squares minus the square of the weighted mean, over the
noise squared. That is a spread, so it is never below zero, and the denoiser keeps the
order of its inputs (`ideal_denoiser_on_the_line_keeps_the_order_of_its_inputs`). For the
ceiling: the spread about the output is at most the spread about any other point
(`weighted_mean_is_the_best_single_guess`, the chapter
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)),
and about the middle of the data no point is further than half the width.

**What the identity says.** The weighted spread is the least squared error any guess can
have at this noisy input (`ideal_denoiser_is_the_best_guess`, **proved** in the same
chapter). So

`least possible error at an input = noise² × slope of the ideal denoiser at that input`.

The ideal denoiser is steep exactly where the clean point cannot be known, and flat where
it can. In the example of Section 3 the error at the input 0.2 is 0.559 and the slope is
`0.559 / 0.25`. Where one training point has all the weight, both are zero.

![Two panels, one above the other. Top: the ideal denoiser of eight points at the noise 0.3, a staircase with rounded steps through the points. Bottom: its slope, which is highest between two points that are far apart and lowest where points sit close together, with the spread over the noise squared drawn on top of it.](denoiser-slope-is-error.png)

*Graph of Theorem 3, **measured** by the sections C5 and C6 of
[`heat_backwards.ipynb`](heat_backwards.ipynb). Top: the ideal denoiser of 8 points at the noise level 0.3. Bottom, on a log axis: its slope by a difference (blue) and the weighted spread over the noise squared (green, dashed). They agree to 8e-10 in ratio, and Tweedie's formula of Section 8 holds to 5e-10. The ceiling `(width / (2 × noise))²` is 40.1 and the largest slope is 2.56: eight points share the width, so no gap is the whole width. In 50 random sets of points the slope was never above its ceiling, and for two points it was the ceiling to 1e-9.*

**The error is not flat in the noise.** In the theorem for sines a squeeze leaves the
expected loss where it was. Here lowering the noise is the squeeze (Section 5), and it
does lower the error. For two training points the least error at an input is `half_gap²`
minus the square of the output
(`least_error_of_two_examples_is_half_gap_squared_minus_the_output_squared`, **proved**).
Half way between the points that is `half_gap²` at every noise level. Everywhere else:

```lean
theorem less_noise_means_a_lower_least_error_for_two_examples_away_from_the_point_half_way
    {noise_level lower_noise_level half_gap noisy_input : ℝ}
    (half_gap_pos : 0 < half_gap)
    (noisy_input_pos : 0 < noisy_input)
    (lower_noise_level_pos : 0 < lower_noise_level)
    (noise_is_lower : lower_noise_level < noise_level) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let least_error := fun level : ℝ =>
      ∑ i, APPLY_SOFTMAX
            (fun j => -‖noisy_input - examples j‖ ^ 2 / (2 * level ^ 2)) i
          * (examples i - DENOISE_IDEALLY level examples noisy_input) ^ 2
    least_error lower_noise_level < least_error noise_level := by
```

*Read aloud:* at an input to the right of the point half way, the least possible error at
the lower noise level is strictly below the least possible error at the noise level. (The
left side is the mirror image.)

So this is a squiggly line that is paid for its slope. The steeper denoiser of a lower
noise has a lower error at every input but one.

## 7. At low noise it copies the data set

### Theorem 4 (the output is the nearest training point, up to an exponentially small error)

> In any number of dimensions: if one training point is nearer to the noisy input than
> every other, by `margin` in squared distance, the output of the ideal denoiser is within
> `width × (count − 1) × exp(−margin / (2 × noise²))` of that point (**proved**).

```lean
theorem ideal_denoiser_at_low_noise_returns_the_nearest_example
    [DecidableEq Examples]
    {examples : Examples → Space}
    {noisy_input : Space}
    {nearest : Examples}
    {margin noise_level width : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (nearest_leads : ∀ j, j ≠ nearest →
      ‖noisy_input - examples nearest‖ ^ 2 + margin ≤ ‖noisy_input - examples j‖ ^ 2)
    (examples_are_within_the_width : ∀ j, ‖examples j - examples nearest‖ ≤ width) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let miss     := ‖denoised - examples nearest‖
    let others_share_bound :=
      (Fintype.card Examples - 1) * Real.exp (-margin / (2 * noise_level ^ 2))  -- at most this much weight is off the nearest example
    miss ≤ width * others_share_bound := by
```

*Read aloud:* the distance from the output to the nearest example is at most the largest
distance from that example to another, times the bound on the weight that is not on the
nearest example.

**Idea of the proof.** The share of the nearest point is within
`(count − 1) × exp(−margin / (2 × noise²))` of one: a cold softmax picks the top score
(`cold_softmax_picks_the_top_score`, the chapter
[Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)).
The other points pull the output away by at most their share times their distance.

As the noise goes to zero the bound goes to zero faster than any power of the noise. The
ideal denoiser never leaves the region its training points span
(`ideal_denoiser_stays_inside_the_examples`, **proved**), and at low noise it does not even
use that region: it returns one of the points. A sampler that used the ideal denoiser at
every noise level would end on a training point every time (**measured** in Section 11;
[@gu2025memorization] and [@kamb2025analytic] start from the same fact, **recollected**).

![The distance from the output of the ideal denoiser to the nearest training point against the noise level, on a log axis. It falls from 0.26 at the noise 0.5 to nothing at the noise 0.02.](denoiser-copies-at-low-noise.png)

*Graph of Theorem 4, **measured** by the section C8 of
[`heat_backwards.ipynb`](heat_backwards.ipynb). 30 training points in the plane and 500 noisy inputs at each noise level. Blue: the distance from the output to the training point nearest to the input (faint points, and their median). Green: the median of the bound of the theorem. The median distance is 0.26, 0.073, 0.0067, 0.00000003 and 0 at the noise levels 0.5, 0.2, 0.1, 0.05 and 0.02. The bound is never broken, and it says something only at low noise: its median is 70 at the noise 0.5 and 0.000009 at 0.05. Values below 1e-16 are drawn at 1e-16.*

## 8. Tweedie's formula

### Theorem 5 (the pull over the noise squared is the slope of the log density)

> On a line, the ideal denoiser is the noisy input plus the noise squared times the slope
> of the log of the density of the noisy points (**proved**).

```lean
theorem ideal_denoiser_is_the_input_plus_noise_squared_times_the_slope_of_the_log_density
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let log_density := fun input : ℝ =>
      Real.log (GET_BELL_SUM noise_level examples input)
    let score    := deriv log_density noisy_input
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    denoised = noisy_input + noise_level ^ 2 * score := by
```

*Read aloud:* the output is the noisy input plus `noise_level²` times the slope, at the
noisy input, of the log of the bell sum.

**Idea of the proof.** The density of the noisy points is one bell per training point,
added up. The slope of a log is the slope over the value. The slope of the bell sum is
each bell times its offset over the noise squared, and the bells over the bell sum are the
shares. So the slope of the log is the weighted mean of the offsets over the noise
squared: the pull, over the noise squared.

The formula is from [@robbins1956empirical], who credits Tweedie, and the name is from
[@efron2011tweedie]. It is why training a denoiser is the same as estimating the slope of
the log density, the score ([@vincent2011connection], **recollected**). It also says what
a denoiser needs to know: not the clean curve, only which way the density of the noisy
points rises. That density is smooth, because it has been heated.

## 9. Heat cannot be undone

### Theorem 6 (two curves within one after heat can be any distance apart before it)

> Undoing heat multiplies a wave of frequency `k` by `exp(k² × time)`. So for any heat
> time above zero and any distance, there are two curves that are within one of each other
> at every input after heat, and that distance apart at some input before it. No map with
> a slope limit takes heated curves back (**proved**).

```lean
theorem two_curves_within_one_after_heat_can_be_any_distance_apart_before_it
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (distance : ℝ) :
    ∃ curve other_curve : RealFunction, ∃ input : ℝ,
      (∀ any_input,
        |APPLY_HEAT time curve any_input - APPLY_HEAT time other_curve any_input| ≤ 1)
      ∧ distance < |curve input - other_curve input| := by
```

*Read aloud:* there are two curves and an input such that the heated curves differ by at
most one everywhere, and the curves themselves differ by more than `distance` at that
input.

```lean
theorem heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0) :
    let wave        := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let growth      := Real.exp (frequency ^ 2 * time)  -- one over the fade
    let grown_wave  := fun input : ℝ =>
      amplitude * growth * Real.sin (frequency * input + phase)
    let heated_grown_wave := APPLY_HEAT time grown_wave
    heated_grown_wave = wave := by
```

*Read aloud:* heat turns the wave times `exp(frequency² × time)` into the wave.

```lean
theorem noise_on_the_points_fades_every_wave_measured_on_them
    {Examples : Type*} [Fintype Examples]
    (examples : Examples → ℝ)
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0) :
    let wave := fun input : ℝ => amplitude * Real.sin (frequency * input + phase)
    let fade := Real.exp (-(frequency ^ 2 * time))
    let clean_measure := ∑ i, wave (examples i)
    let noisy_measure :=
      ∑ i, ∫ noise, wave (examples i + noise) ∂(gaussianReal 0 (2 * time))  -- the average over the noise
    noisy_measure = fade * clean_measure := by
```

*Read aloud:* the sum over the points of the average of a wave over the noise is the fade
times the sum of the wave over the clean points.

**Idea of the proof.** Heat multiplies a wave by its fade (`heat_keeps_a_wave_a_wave`, the
chapter [Smoothing](../heat/README.md)), so the wave times one over the fade heats into the
wave. Take that grown wave at a frequency high enough for `exp(frequency² × time)` to
exceed the distance, and compare it with the flat curve at zero. After heat the two are a
wave of amplitude one and zero. The third statement is the first again, read on a data
set: the average of a wave over noisy points is the heated wave at the clean points.

That such a problem has no stable answer is the standard example of a problem that is not
well posed ([@hadamard1923lectures] defines the notion, **recollected**). In statistics
the same wall is the rate of deconvolution: to find a density from points with bell-curve
noise, the error falls only like a power of the log of the number of points
([@fan1991optimal], **recollected**). **Measured**: with the heat time 0.1 and a
measurement error of 0.000001 on 256 samples of a curve of two waves, the curve rebuilt from
its frequencies up to 13 is right to within 1, and rebuilt from its frequencies up to 14 it
is wrong by more than 1 somewhere. (The growth factor `exp(k² × time)` is exact. The size of
the error at each frequency that was predicted before the run was wrong by a factor of `√2`,
an arithmetic slip in the prediction and not in a proof: the notebook reports it as failed
as written, next to the corrected constant, which was written after the run.)

## 10. The squeeze and the heat time are one dial

### Theorem 7 (squeeze then heat is heat for the squeeze squared times as long, then squeeze)

> Heating a curve squeezed by a factor for a time is heating the curve for the factor
> squared times as long and then squeezing it. And for the ideal denoiser only the ratio
> of the gaps to the noise counts: scale the training points, the input and the noise by
> one factor and the output scales by that factor (**proved**).

```lean
theorem heat_after_a_squeeze_is_a_squeeze_after_heat_for_the_squeeze_squared_times_as_long
    (squeeze_factor : ℝ)
    (time : ℝ≥0)
    (curve : RealFunction)
    (squeeze_factor_ne_zero : squeeze_factor ≠ 0) :
    let longer_time : ℝ≥0 :=
      ⟨squeeze_factor ^ 2, sq_nonneg squeeze_factor⟩ * time  -- `squeeze_factor² * time`
    let squeezed_then_heated := APPLY_HEAT time (COMPRESS squeeze_factor curve)
    let heated_then_squeezed := COMPRESS squeeze_factor (APPLY_HEAT longer_time curve)
    squeezed_then_heated = heated_then_squeezed := by
```

*Read aloud:* heat for `time` on the squeezed curve is the squeeze of heat for
`squeeze_factor² × time` on the curve.

```lean
theorem scaling_the_examples_the_input_and_the_noise_scales_the_ideal_denoiser
    (scale : ℝ)
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space)
    (scale_ne_zero : scale ≠ 0) :
    let scaled_denoised :=
      DENOISE_IDEALLY (scale * noise_level) (fun i => scale • examples i)
        (scale • noisy_input)
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    scaled_denoised = scale • denoised := by
```

*Read aloud:* the ideal denoiser of the scaled examples, at the scaled noise and the
scaled input, is the scale times the ideal denoiser.

**Idea of the proof.** A shift of the input of the squeezed curve is a shift `squeeze`
times as large of the input of the curve. A bell curve stretched by the squeeze is the
bell curve of the squeeze squared times the variance, and the heat time is half the
variance. For the denoiser, scaling everything multiplies every squared distance and the
noise squared by the same number, so the scores do not change.

A squeezed curve has shorter waves, and heat removes short waves sooner: a wave of
frequency `squeeze × k` fades by `exp(−squeeze² × k² × time)`. So the squiggliness of a
line and the amount of heat it survives are one number, `frequency² × time`. For a data
set, it is the gap between two training points over the noise level. Squeezing the data
is the same as raising the noise.

![Two panels. Left: a curve squeezed by 2 and then heated lies exactly on the curve heated four times as long and then squeezed, and not on the curve heated for the same time and then squeezed. Right: the fade of a wave for four squeezes and many heat times falls on one line when drawn against the squeeze squared times the time.](squeeze-heat-one-dial.png)

*Graph of Theorem 7, **measured** by the section C1 of
[`heat_backwards.ipynb`](heat_backwards.ipynb). Left: a curve squeezed by 2 and heated for the time 0.1 (solid), the curve heated for 0.4 and then squeezed (dashed, on top of it) and the curve heated for 0.1 and then squeezed (grey, a different curve). Over three squeezes, three times and 201 inputs the largest gap between the first two is 6e-16. Right: the fade of a wave of frequency 1 squeezed by 0.5, 1, 2 and 4, against `squeeze² × time`: one line, the formula `exp(−squeeze² × time)` (green).*

## 11. What a trained network does

The seven theorems are about the ideal denoiser and about any model with a slope limit.
None is about a network after training. This section is **measured**, with the
predictions written before the run.

### It is far less steep where the data is thin, and the loss does not charge for it

Two training points at −1 and 1. A network of three hidden layers of 128 ReLU units reads
the noisy point and the log of the noise level. It is trained on the denoising loss at
noise levels from 0.05 to 4, for 20 000 steps of Adam (one seed).

| noise level | slope of the ideal denoiser half way | slope of the trained network half way |
|---|---|---|
| 4 | 0.0625 | 0.059 |
| 2 | 0.25 | 0.23 |
| 1 | 1 | 0.87 |
| 0.5 | 4 | 4.2 |
| 0.2 | 25 | 5.9 |
| 0.1 | 100 | 3.8 |
| 0.05 | 400 | 3.0 |

Down to a noise of half the half gap the network has the ideal slope (predicted within 30%
at the noise 2: **held**). Below that it stops getting steeper, while the ideal slope grows
like one over the noise squared (predicted under 50 at the noise 0.1: **held**, 3.8). At the
noise 0.1 the network is wrong by 1.03 somewhere between the two points, which is a whole
half gap (predicted above 0.2), and its mean squared gap from the ideal denoiser over noisy
points drawn as in training is 0.00022 (predicted under 0.001): **held**. The loss does not
see the miss, because noisy points almost never land between the two points at that noise. The graph of Section 5
shows the slopes.

The reason is in the loss. It averages over noisy points, and at a low noise level almost
no noisy point falls half way between two training points: the density there is a bell's
tail. The steep part of the ideal denoiser sits exactly where the loss has no points
(**argued**; [@song2019generative] make the same remark about the score where the data is
thin, **recollected**).

### The error against the amount of heat

The least possible error rises with the noise from nothing to the spread of the data. For
the two points it is 0.0000009 at the noise 0.2, 0.069 at 0.5, 0.45 at 1, 0.80 at 2 and
0.94 at 4 (**measured** by a quadrature; the limit is 1, the error of returning the mean).
The trained network sits on that floor: its loss is 0.069, 0.449, 0.796 and 0.941 at the
noise levels 0.5, 1, 2 and 4, and 0.0002 at 0.1 and 0.2, where the floor is under a
millionth (predicted within 10% of the floor plus 0.001 at six noise levels: **held**; a
loss a hair under the floor is the sampling error of 200 000 draws). So nearly all of the
loss of a good denoiser is error that no denoiser can remove.

![The least possible error of a denoiser of two points against the noise level, on log axes: it rises from almost nothing to 1. The trained network's loss sits on it at high noise and a little above it at low noise.](denoiser-error-against-heat.png)

*Graph of the error against the amount of heat, **measured** by the sections C11 and P3 of [`heat_backwards.ipynb`](heat_backwards.ipynb). Green: the least possible error for the points −1 and 1 (a quadrature of the weighted spread, which is the noise squared times the average slope of the ideal denoiser, to 2e-16). Grey: the error of returning the noisy point, `noise²`, and of returning the mean of the points, 1. Purple: the loss of the trained network at six noise levels. The axis is cut off below 1e-7.*

### The ideal denoiser copies; the network draws new points on the line

The training set is 64 points on the squiggly line `(x, sin(3x))`. The sampler of Section 2
takes 2 000 points from the noise level 5 down to 0.01 in 59 steps, once with the ideal
denoiser of the 64 points and once with a trained network (three hidden layers of 256 ReLU
units, 30 000 steps, one seed).

| denoiser in the sampler | median distance to the nearest training point | share within 0.05 of a training point | median distance to the line | median vertical error |
|---|---|---|---|---|
| ideal, `sin(3x)` | 0.013 | 100% | 0.007 | 0.015 |
| trained network, `sin(3x)` | 0.060 | 40% | 0.018 | 0.040 |
| ideal, `sin(12x)` | 0.012 | 99.9% | 0.007 | 0.049 |
| trained network, `sin(12x)` | 0.089 | 25% | 0.054 | 0.48 |

The ideal denoiser copies. Every one of its samples ends on a training point, to within the
noise that is left (predicted at least 98% within 0.05: **held**, 100%). The network's
samples end on the line and between the training points: nearly five times as far from the
nearest training point, and within 0.018 of the line (predicted at least twice as far, and
within 0.05 of the line: **held**). Neighbouring training points are between 0.1 and 0.3 apart along
the line.

The third prediction **failed**. For the more squiggly line `(x, sin(12x))`, with the same
64 points, the network's samples were predicted to be at least 3 times as far from their
line as for `sin(3x)`. The ratio was 2.93. The number undersells what happened. The 64
points are too few to show that line, about five to each of its waves, and the samples
form slanted bands that cross it: their
median vertical error is 0.48, against 0.04 for `sin(3x)`. The distance to the line stays
small only because a line that squiggly is near every point of its band. That is the
squiggly line theorem, at work on the measurement.

![Three panels of 2 000 samples each. With the ideal denoiser every sample sits on one of the 64 training points of the line sin(3x). With the trained network the samples cover the line between the training points. For the line sin(12x) the network's samples form slanted bands that cross the line.](denoiser-samples-on-the-squiggly-line.png)

*Where the samples end, **measured** by the section P2 of [`heat_backwards.ipynb`](heat_backwards.ipynb). Grey: the line. Black crosses: the 64 training points. Blue: 2 000 samples. Under each title: the median distance to the nearest training point, to the line, and the median vertical error. One network and one seed for each line.*

What the literature says about why (**recollected**). A network that reached the ideal
denoiser would copy, and trained networks do copy when the training set is small for their
size ([@gu2025memorization]). Two networks trained on separate halves of a large data set
learn nearly the same denoiser, so what they learn is not their own training points
([@kadkhodaie2024generalization]). Smoothing the ideal denoiser by hand already gives new
samples ([@scarvelis2023closed]). And for convolutional networks, what takes the place of the
ideal denoiser can be written down from two properties of the network
([@kamb2025analytic]). This page adds only the slope the ideal denoiser needs (Theorem 3),
the miss a slope limit forces (Theorem 1), and one measured network that stays under that
slope where the loss has no points.

## 12. Why this is not a time machine

The name of the page promises heat run backwards. Three things on the page say it is not
that.

- **The way back does not exist for curves.** Undoing heat multiplies an error at the
  frequency `k` by `exp(k² × time)` (Theorem 6, **proved**). What heat removed from a curve
  is not stored anywhere at a size that can be measured.
- **The denoiser does not know which point was the clean one.** A noisy point has several
  possible clean points. That is two labels at one input, the case of the page
  [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md):
  the best answer is the weighted mean, and the spread is a floor on the error that no
  model gets under (Theorem 3, **proved**). The denoiser returns an average of what could
  have been there. It returns the past only when the past was never in doubt.
- **What comes back was put in from outside.** At low noise the ideal denoiser returns a
  training point (Theorem 4, **proved**). The detail in its output is the detail of the
  training set, which the denoiser was given, and not detail recovered from the noisy
  point. This is the "outside information" of the page on two labels: the noisy point
  cannot settle the question, and the training set does.

A sampler that turns noise into points is, in the same way, not a film of the noising run
backwards. It moves points so that their density at each noise level is the heated density
of the data ([@song2021score], **recollected**). Each single path goes to a place that the
data set makes likely, and never back to a place it came from.

## 13. What to do with it

- **Think in the ratio of the gap to the noise.** The denoiser's shape depends only on the
  gaps between training points over the noise level (Theorem 7, **proved**). A noise level
  is high or low compared with the gaps in your data, and not by itself. Rescale the data
  and the noise schedule together or not at all.
- **Expect the last steps to need the steepest function.** The slope of the ideal
  denoiser between two training points is `(half_gap / noise)²` (Theorem 3, **proved**).
  A network that is not that steep loses almost nothing in the loss (**measured**: 0.0002 at a tenth of the half gap), so a low loss at low noise does not show that the network matches the ideal denoiser there.
- **Read the denoising loss as a floor plus a gap.** The floor at each noise level is the
  average spread, and no model gets under it (Theorem 3, **proved**). Compare a loss with
  the floor, not with zero. For the two points of this page the floor is 0.45 at a noise of one half gap and 0.94 at four (**measured**): a loss of 0.45 there is a perfect denoiser, not a poor one.
- **A network that reaches the ideal denoiser copies its training set.** At low noise the
  ideal denoiser returns the nearest training point (Theorem 4, **proved**). If your samples must not be training points, the gap between your network and the ideal denoiser at low noise is what keeps them apart, and a small data set closes it ([@gu2025memorization], **recollected**). Check samples against their nearest training point (**measured** here: all of the ideal denoiser's samples were within 0.05 of one, and 40% of the network's).
- **Do not try to recover fine detail by undoing a blur.** Sharpening multiplies the error
  at each frequency by `exp(frequency² × time)` (Theorem 6, **proved**). Detail that a
  model adds to a blurred input comes from its training data (Section 12).
- **Count the robustness you pay at low noise.** For two training points the smallest
  change of the input that tips the ideal denoiser from one to the other is divided by
  the square of the factor by which the noise falls (Theorem 2, **proved**).

## How this meets the squiggly line

The squiggly line theorem is about a line that gets near every label by getting steeper,
and is no better for it in what the loss sees. The denoiser is the same line met from the
other side. Lowering the noise squeezes it by the square of the factor (Theorem 2), so it
gets nearer to its training points and steeper, as the theorem for any function says. But
here the loss does see the difference: the error that is left is the noise squared times
the slope (Theorem 3), so the steep part of the line is where the error is, and lowering
the noise does lower the error. The price is paid in the two currencies of the page on the
squeeze. A model with a slope limit cannot follow (Theorem 1), and the model that does
follow can be tipped by a small change of its input (Theorem 2) and copies its training set
(Theorem 4). Heat is the squeeze run the other way: it makes a line less squiggly, and it
cannot be made to give the squiggles back (Theorem 6).

## What is not shown

- Theorems 1, 2, 3 and 5 are for points on a line. Theorems 4 and 7 (the scale law) are
  for any number of dimensions. The slope of the ideal denoiser in several dimensions is a
  matrix, the spread of the training points in every direction over the noise squared, and
  nothing about it is proved here.
- Theorem 2 is for two training points. With more points, lowering the noise is not a
  squeeze of one curve: each pair of neighbours has its own gap.
- Theorem 6 is about curves and their waves. That the density of the noisy points is the
  heated density of the clean points is proved here only in the form "every wave measured
  on the points fades" (`noise_on_the_points_fades_every_wave_measured_on_them`). The
  statement about densities themselves (a bell heated is a wider bell) is not in Lean.
- Nothing is proved about a trained network. Section 11 is **measured** on small networks,
  one seed each. Why a trained network draws new points, and which ones, is the subject of
  the papers cited there and is not derived here.
- That the sampler moves the points so that their density follows the heat equation
  backwards is **recollected**, not proved. The notebook checks only where the samples end.
- The rows of the table below that are **open** were not studied: how fast the network
  learns the denoiser, double descent, and the nine habits of training.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). Where a claim is proved in both directions, ✅ marks what is proved to hold and ❌ what is proved not to hold. **n/a** means the question cannot be asked of this model; the cell then names the row where it is asked.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | Theorem 2: for two training points, the ideal denoiser at a noise divided by a factor is the denoiser squeezed by the factor squared, so it is closer and steeper by that much. Theorem 7: only the ratio of the gaps to the noise counts. |
| Vanishes | proved | Theorem 4: the distance from the output of the ideal denoiser to the nearest training point goes to zero with the noise, faster than any power of it. This is the denoiser's own form of the claim: the distance is from its output to a training point. |
| Flat | ❌ proved false | The squeeze of this model is the noise level (Theorem 2), and the error is not flat in it. For two training points the least possible error at an input is the squared half gap minus the output squared, and at every input but the one half way a lower noise gives a strictly lower least error (Section 6). **Measured** for two points: the least error averaged over the noisy points is 0.069 at the noise 0.5 and 0.94 at the noise 4. |
| Warp | 🟧 argued, ❌ proved false | No target outside the region the training points span is ever returned (`ideal_denoiser_stays_inside_the_examples`), so no warp of the input fits one. Inside, on a line, the denoiser is continuous and keeps the order of its inputs (Theorem 3), so it takes every value between the lowest and the highest training point at some input; how small the warp is was not studied. |
| Learns faster | open | Not studied. |
| Double descent | open | Not studied. |
| Robustness | proved | Theorem 2: for two training points the smallest change of the input that changes the answer is divided by the square of the factor by which the noise falls. Theorem 3: the slope is at most half the width of the data over the noise, squared, and two points reach it. |
| Spectral bias | measured | Section 11, one network and one seed: after training, the network has the slope of the ideal denoiser where that is gentle (0.23 against 0.25 at the noise 2) and not where it is steep (3.8 against 100 at the noise 0.1, and 3.0 against 400 at 0.05). The order in which the two parts are learned during training was not measured. |
| Benign overfitting | measured | Section 11, one network and one seed for each line. A perfect fit is not benign here: the ideal denoiser, which no model beats on the loss, copies its training set (Theorem 4, and all 2 000 samples within 0.05 of a training point). The trained network does not reach that fit, and 60% of its samples are new points within 0.05 of the line. A network trained until it copies was not measured. |
| Depth separation | open | Not studied. |
| Skip and norm | open | Not studied. |
| Weight decay | open | Not studied. |
| Flat minima | open | Not studied. |
| Pruning | open | Not studied. |
| Forgetting | open | Not studied. |
| Edge of stability | open | Not studied. |
| Same kernel | open | Not studied. |

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/heat_backwards.ipynb
```

[`heat_backwards.ipynb`](heat_backwards.ipynb) runs in about 80 seconds on a graphics card (it trains three small networks). It checks the proved
statements of Sections 4 to 10 and prints `[PASS]` for each. For each hypothesis it prints
whether the prediction held against the text in
[`PREDICTIONS-heat-backwards.md`](PREDICTIONS-heat-backwards.md), which was written before
the run. Every measured number of this page is in its stored output and in
[`heat_backwards_results.json`](heat_backwards_results.json).

## Check yourself

1. Heat for the time 0.5 is applied to `sin(3x)`. What is left of it? By what would you
   multiply to undo it, and what does that do to an error of 0.01 at the frequency 6?
2. Noise of standard deviation 0.4 is added to every point of a data set. For which heat
   time is a wave measured on the noisy points the heated wave?
3. Two training points at 0 and 4, noise level 1. What is the output of the ideal denoiser
   at the input 2, what is its slope there, and what is the least possible squared error
   at that input?
4. For the same two points the noise is lowered from 1 to 0.5. What happens to the slope
   at the input 2, and what squeeze is that?
5. A network has a slope limit of 2. Two training points sit at −1 and 1 and the noise
   level is 0.5. Use Theorem 1 with `reach = 0.25` to bound its miss of the ideal denoiser.
6. A sampler uses the ideal denoiser of 1 000 training images at every noise level. What
   does it produce? Why does a trained network produce something else?

**Answers.** (1) The fade is `exp(−9 × 0.5) = 0.011`. To undo it you multiply by
`exp(4.5) = 90`. An error at the frequency 6 is multiplied by `exp(36 × 0.5) = exp(18)`,
about 66 million, so 0.01 becomes about 660 000. (2) `time = σ² / 2 = 0.08`. (3) The input
is half way, so the output is 2. The slope is `(gap / (2 × noise))² = (4 / 2)² = 4`, and
the least possible error is `noise² × slope = 4`: the squared half gap, since the clean
point is 0 or 4 with a chance of a half each. (4) It goes from 4 to 16. The denoiser at
the noise 0.5 is the denoiser at the noise 1 squeezed by `2² = 4` about the point half way
(Theorem 2, with the points moved to −2 and 2). (5)
`tanh(1 × 0.25 / 0.25) − 2 × 0.25 = 0.762 − 0.5 = 0.262`: it misses by at least 0.26 at
the input 0.25 or −0.25. (6) One of the 1 000 training images, every time (Theorem 4). A
trained network is less steep than the ideal denoiser where the data is thin, and the
loss does not charge for that, so its outputs fall between the training points
(Section 11, **measured**).

## Key takeaways

**The big picture.** Noise on points is heat on what you measure. Heat cannot be run
backwards. A denoiser does not try: it returns the average of what could have been there,
and the detail it adds comes from its training set.

**One line per result.**

- **Theorem 1.** A model with a slope limit misses a steeper target by half the shortfall,
  and the ideal denoiser of two points by `half_gap × tanh(half_gap × reach / noise²) −
  slope_limit × reach`.
- **Theorem 2.** For two training points, dividing the noise by a factor squeezes the
  ideal denoiser by the factor squared, and divides the smallest move that changes its
  answer by the same.
- **Theorem 3.** The slope of the ideal denoiser is the spread over the noise squared. So
  the error no denoiser removes is the noise squared times that slope, and the slope is at
  most `(half the width / noise)²`.
- **Theorem 4.** At low noise the ideal denoiser returns the nearest training point, with
  an error exponentially small in one over the noise squared.
- **Theorem 5.** The pull of the ideal denoiser over the noise squared is the slope of the
  log of the density of the noisy points (Tweedie's formula).
- **Theorem 6.** Undoing heat multiplies a wave by `exp(frequency² × time)`, so nothing
  with a slope limit undoes heat.
- **Theorem 7.** Squeeze then heat is heat for the squeeze squared times as long, then
  squeeze. Only the ratio of the gaps to the noise counts.
- **A trained network.** One small network and one seed, **measured**: it had the ideal slope down to a noise of half the half gap and a slope near 4 below that, where the ideal slope reaches 400, at a cost of 0.0002 in the loss. Its samples fell on the line between the training points, and the ideal denoiser's samples were training points. A prediction about a more squiggly line failed by a little (2.93 against 3).
- **What to do.** Think in the ratio of the gap to the noise. Compare a denoising loss
  with its floor. Expect the low-noise steps to need the steepest function, and expect a
  network that matches the ideal denoiser there to copy its data.

## Bibliography

- [@sohldickstein2015deep]
- [@song2019generative]
- [@ho2020denoising]
- [@song2021score]
- [@robbins1956empirical]
- [@efron2011tweedie]
- [@vincent2011connection]
- [@hadamard1923lectures]
- [@fan1991optimal]
- [@gu2025memorization]
- [@kamb2025analytic]
- [@kadkhodaie2024generalization]
- [@scarvelis2023closed]
