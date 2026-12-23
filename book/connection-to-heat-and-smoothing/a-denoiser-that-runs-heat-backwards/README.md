# A denoiser that runs heat backwards

**Proofs:** [`HeatBackwards.lean`](HeatBackwards.lean), for several dimensions and the density [`SeveralDimensions.lean`](SeveralDimensions.lean), and, for Section 12, [`LinearDenoiser.lean`](LinearDenoiser.lean) and [`MatrixDenoiser.lean`](MatrixDenoiser.lean).
**Experiments:** [`heat_backwards.ipynb`](heat_backwards.ipynb) and, for Section 12, [`linear_denoiser.ipynb`](linear_denoiser.ipynb) and [`matrix_denoiser.ipynb`](matrix_denoiser.ipynb) ([predictions](PREDICTIONS-heat-backwards-matrix.md)), with the predictions written before each run in [`PREDICTIONS-heat-backwards.md`](PREDICTIONS-heat-backwards.md), [`PREDICTIONS-linear-denoiser.md`](PREDICTIONS-linear-denoiser.md) and [`PREDICTIONS-linear-denoiser-followup.md`](PREDICTIONS-linear-denoiser-followup.md).
**In the repository:** the ideal denoiser is defined in [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), heat in [`HeatEquation.lean`](../heat/HeatEquation.lean), the squeeze in [`Compression.lean`](../../the-squiggly-line-theorem/any-function/Compression.lean), the matrix denoiser in [`MatrixDenoiser.lean`](MatrixDenoiser.lean).

> **Why it matters.** A diffusion model removes noise step by step. This page reads that as heat run
> backwards and says what the steepness costs.
>
> **Where it fits.** A use of the heat pages on diffusion, linked to [Ensembles and the ideal
> denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).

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
>
> The smallest denoiser that is trained multiplies the noisy point by one number, the
> gain, in each direction of the data. Its loss is an exact parabola in the gain, with the
> curvature `spread + noise²` and its lowest point at the gain `spread / (spread + noise²)`.
> For it the questions about training are **proved**: the largest learning rate that is
> stable, which directions are learned first, and what weight decay, a skip, pruning and a
> change of the noise level do. Of four predictions about small networks, two held and
> two **failed** (one seed).

**How to read this page.** Section 1 shows with three numbers why heat has no way back.
Section 2 fixes the notation, with the standard names beside the book's words, and the
denoiser as PyTorch pseudocode. Section 3 is an example you can do by hand. Sections 4 to
10 are seven theorems, the one with the most other theorems under it first: what a slope
limit costs a network, why the noise level is a squeeze, the slope of the ideal denoiser,
why it copies its data at low noise, Tweedie's formula, why heat cannot be undone, and why
the squeeze and the heat time are one dial. Section 11 is what a trained network does.
Section 12 is a denoiser that is trained and is small enough for proofs, with ten more
theorems, one for each habit of training. Section 13 says why none of this is a time
machine, and Section 14 is what to do with it.
Read a theorem's plain words first and its Lean statement only if you want the exact
hypotheses.

**Prerequisites.** **You need:** the chapters [Smoothing](../heat/README.md),
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) and
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).
Sections 4 and 11 use the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md),
and Section 13 the page [Two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md).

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
[@song2019generative], [@ho2020denoising], [@song2021score]).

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
    let left_miss := |model (-reach) - denoiser (-reach)|
    let right_miss := |model reach - denoiser reach|
    let worst_miss := max left_miss right_miss
    let height := Real.tanh (half_gap * reach / noise_level ^ 2)
    let shortfall := half_gap * height - slope_limit * reach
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
    let miss       := |model input - target input|
    let other_miss := |model other_input - target other_input|
    let worst_miss := max miss other_miss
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
    let lower_noise := noise_level / factor
    let denoiser_at_lower_noise := DENOISE_IDEALLY lower_noise examples
    let denoiser := DENOISE_IDEALLY noise_level examples
    let squeezed_denoiser := COMPRESS (factor ^ 2) denoiser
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
    let tilt := half_gap * noisy_input / noise_level ^ 2     -- how far the input leans to the right example
    denoised = half_gap * Real.tanh tilt := by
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
    let lower_noise := noise_level / factor
    let denoiser_at_lower_noise := DENOISE_IDEALLY lower_noise examples
    let denoiser := DENOISE_IDEALLY noise_level examples
    let move_at_lower_noise :=
      GET_SMALLEST_MOVE_TO_LABEL denoiser_at_lower_noise noisy_input answer
    let move_at_the_noise :=
      GET_SMALLEST_MOVE_TO_LABEL denoiser stretched_input answer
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

### A corollary of Theorem 2 (a shift in proportion to the noise squared fits any target between the two points)

> For two training points at `−half_gap` and `half_gap` and any target strictly between
> them, the ideal denoiser returns the target exactly at the input
> `noise² / half_gap × artanh(target / half_gap)`. With the noise divided by a factor,
> that input is divided by the factor squared (**proved**).

```lean
theorem a_shift_of_the_input_in_proportion_to_the_noise_squared_fits_any_target_between_two_examples
    (noise_level : ℝ)
    (half_gap : ℝ)
    (target : ℝ)
    (factor : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0)
    (factor_ne_zero : factor ≠ 0)
    (half_gap_pos : 0 < half_gap)
    (the_target_is_strictly_between_the_examples : |target| < half_gap) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let stretched_target := Real.artanh (target / half_gap)  -- the number whose tanh is the target's share
    let lower_noise := noise_level / factor
    let input_that_fits := noise_level ^ 2 / half_gap * stretched_target
    let lower_input := lower_noise ^ 2 / half_gap * stretched_target  -- the input that fits at the lower noise
    let denoised := DENOISE_IDEALLY noise_level examples input_that_fits
    let denoised_at_lower_noise :=
      DENOISE_IDEALLY lower_noise examples lower_input
    let fits_at_the_noise := denoised = target
    let fits_at_the_lower_noise := denoised_at_lower_noise = target
    let the_input_shrinks := lower_input = input_that_fits / factor ^ 2
    fits_at_the_noise ∧ fits_at_the_lower_noise ∧ the_input_shrinks := by
```

*Read aloud:* at the input named `input_that_fits` the output is the target. At the lower
noise the same holds for the input named `input_that_fits_at_the_lower_noise`, and that
input is the first one over `factor²`.

**Idea of the proof.** The denoiser is `half_gap × tanh(half_gap × input / noise²)`, and
`artanh` is the inverse of `tanh` for a number strictly between −1 and 1 (the inverse
hyperbolic tangent). Put the input in and everything cancels.

This is the fourth claim of
[the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) in the form
it takes here: a small warp of the input fits any target in the band. The band is the
open interval between the two training points. The warp is small in proportion to
`noise²`: measured from the point half way, the input that fits is `noise² / half_gap`
times a number that depends only on where the target sits in the band. A target outside
the band is never returned at any input (`ideal_denoiser_stays_inside_the_examples`,
**proved** in the chapter
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)).

![Two panels. Left: the input at which the ideal denoiser of the points minus one and one returns a target, against the target, for the noises 0.25, 0.5 and 1: three curves through zero that bend away near the ends of the band, each a quarter of the height of the next. Right: the loss of a linear denoiser against the noise for three spreads; at the start it is a flat line at the spread, and at the fit it rises from zero towards the spread.](warp-and-flat-start.png)

*Graph of the corollary (left) and of Theorem 12 of Section 12 (right), **measured** by
the sections C12 and C11 of [`linear_denoiser.ipynb`](linear_denoiser.ipynb). Left: the
input that fits, from a root finder (markers) on the formula (lines). Half the noise
needs a quarter of the shift. Over 1 000 draws the denoiser returns the target at the
input of the formula to 1.4e-14 of the half gap, and the root finder gives the same
input to 2.4e-13. For a target 5% outside the band the denoiser stays below the target
at all 2 001 inputs tried, in every draw. Right: the loss at a gain of zero (flat) and at
the best gain (rising). One part of the check C11 **failed as it was written**: it said
that the lowest loss would be larger at the larger noise in every draw, and it was in 984
of 1 000. The two sets of kicks were drawn separately, and in the other 16 draws the
kicks of the larger noise had the smaller mean square in the sample. No draw failed with
the mean squares in the expected order (computed after the run).*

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
    let scores := fun j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let shares := APPLY_SOFTMAX scores               -- how likely each example is to be the clean one
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let spread   := ∑ i, shares i * (examples i - denoised) ^ 2
    let denoiser := DENOISE_IDEALLY noise_level examples
    HasDerivAt denoiser (spread / noise_level ^ 2) noisy_input := by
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
    let scores := fun j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let shares := APPLY_SOFTMAX scores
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

### The slope in several dimensions

> In any number of dimensions the slope of the ideal denoiser is a matrix: the spread of
> the training points about the output in every pair of directions (the weighted
> covariance), over the noise squared (**proved**).

```lean
theorem ideal_denoiser_in_any_number_of_dimensions_has_the_slope_of_the_weighted_covariance_over_noise_squared
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space) :
    let scores := fun j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let shares := APPLY_SOFTMAX scores
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let offset := fun i => examples i - denoised   -- from the output to an example
    let covariance :=
      ∑ i, shares i • (innerSL ℝ (offset i)).smulRight (offset i)
    let denoiser := DENOISE_IDEALLY noise_level examples
    HasFDerivAt denoiser ((noise_level ^ 2)⁻¹ • covariance) noisy_input := by
```

*Read aloud:* with the shares as weights, a small step of the noisy input moves the output
by the sum of each share times the part of the step along that example's offset from the
output, times the offset, over the noise squared. The reason is that a step changes the
score of an example by its offset from the input, and only the part above the average
score change moves a share.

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
    let scores := fun (level : ℝ) j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * level ^ 2)
    let shares := fun level : ℝ => APPLY_SOFTMAX (scores level)
    let denoised := fun level : ℝ => DENOISE_IDEALLY level examples noisy_input
    let least_error := fun level : ℝ =>
      ∑ i, shares level i * (examples i - denoised level) ^ 2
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
      ‖noisy_input - examples nearest‖ ^ 2 + margin
        ≤ ‖noisy_input - examples j‖ ^ 2)
    (examples_are_within_the_width :
      ∀ j, ‖examples j - examples nearest‖ ≤ width) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let miss     := ‖denoised - examples nearest‖
    let tail := Real.exp (-margin / (2 * noise_level ^ 2))
    let others_share_bound := (Fintype.card Examples - 1) * tail  -- at most this much weight is off the nearest example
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

### The same for heat

> Add noise of variance `2 × time` to a training point picked at random. The density of
> what comes out is one bell per training point, averaged: the training points heated for
> `time`. Heating it for longer gives the density at more noise, and Tweedie's formula
> holds with `2 × time` in the place of the noise squared (**proved**).

```lean
theorem the_average_over_noisy_points_is_the_integral_against_the_heated_density
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (examples : Examples → ℝ)
    (test : ℝ → ℝ)
    (test_is_measurable : Measurable test)
    (ceiling : ℝ)
    (test_is_bounded : ∀ point, |test point| ≤ ceiling) :
    let count := (Fintype.card Examples : ℝ)
    let average_over_noisy_points :=
      count⁻¹ * ∑ i, APPLY_HEAT time test (examples i)
    let integral_against_the_density :=
      ∫ point, test point * GET_HEATED_DENSITY time examples point
    average_over_noisy_points = integral_against_the_density := by
```

```lean
theorem heating_the_density_of_the_noisy_points_gives_the_density_at_more_noise
    (time more_time : ℝ≥0)
    (time_pos : 0 < time)
    (more_time_pos : 0 < more_time)
    (examples : Examples → ℝ) :
    let density := GET_HEATED_DENSITY time examples
    let density_at_more_noise := GET_HEATED_DENSITY (time + more_time) examples
    APPLY_HEAT more_time density = density_at_more_noise := by
```

```lean
theorem tweedies_formula_holds_for_the_heated_density_of_the_training_points
    [Nonempty Examples]
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (examples : Examples → ℝ)
    (noisy_input : ℝ) :
    let noise_level := Real.sqrt (2 * time)
    let log_density := fun input : ℝ =>
      Real.log (GET_HEATED_DENSITY time examples input)
    let score := deriv log_density noisy_input
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    denoised = noisy_input + 2 * time * score := by
```

*Read aloud (the three):* for every bounded function, its average over the noisy points is
its integral against `GET_HEATED_DENSITY`; heat for more time turns that density into the
density for the two times added; and the ideal denoiser is the input plus `2 × time` times
the slope of the logarithm of the density. The second holds because two bells multiply to
a bell, by completing the square.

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
    let heat := APPLY_HEAT time
    let close_after_heat := fun curve other_curve : RealFunction =>
      ∀ any_input, |heat curve any_input - heat other_curve any_input| ≤ 1
    let far_apart_before := fun (curve other_curve : RealFunction) (input : ℝ) =>
      distance < |curve input - other_curve input|
    ∃ curve other_curve : RealFunction, ∃ input : ℝ,
      close_after_heat curve other_curve
        ∧ far_apart_before curve other_curve input := by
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
    let angle := fun input : ℝ => frequency * input + phase
    let wave := fun input : ℝ => amplitude * Real.sin (angle input)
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
    let factor_squared : ℝ≥0 := ⟨squeeze_factor ^ 2, sq_nonneg squeeze_factor⟩
    let longer_time := factor_squared * time                 -- `squeeze_factor² * time`
    let heated_longer := APPLY_HEAT longer_time curve
    let squeezed_then_heated := APPLY_HEAT time (COMPRESS squeeze_factor curve)
    let heated_then_squeezed := COMPRESS squeeze_factor heated_longer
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
    let scaled_examples := fun i => scale • examples i
    let scaled_denoised :=
      DENOISE_IDEALLY (scale * noise_level) scaled_examples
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

### Follow-ups: more points, copying, and which slope is learned first

The predictions were written first, in
[`PREDICTIONS-heat-backwards-followups.md`](PREDICTIONS-heat-backwards-followups.md). All
are **measured**, and most of them **failed**. The ensembles of
[`heat_followups_points.ipynb`](heat_followups_points.ipynb) and
[`heat_followups_copying.ipynb`](heat_followups_copying.ipynb) use a batch of 1 024 where
the run above used 4 096, three seeds each.

**More training points for `sin(12x)`.** The ratio of the median distance to the line,
`sin(12x)` over `sin(3x)`, was 1.5, 2.1 and 3.1 at 64 points and 2.5, 2.8 and 2.6 at 1 024:
the median at 64 points is under 3, so the prediction **failed** again. With 1 024 points the
median vertical error of the `sin(12x)` samples was still 0.59 to 0.72, where under 0.1 was
predicted. More points did not give the steep line to this network in 30 000 steps.

![Median vertical error of the samples for the lines sin(3x) and sin(12x), with 64 and 1 024 training points, three seeds each; the error for sin(12x) stays near 0.6 with either.](more-points-for-sin12x.png)

**When the network copies.** The median share of samples within 0.05 of a training point was
0.66, 0.48, 0.40 and 0.33 with 8, 16, 32 and 64 points. It did not rise with more points
(the prediction held), and at 8 points it stayed under the 0.9 that counts as copying (the
prediction **failed**). With three times as many steps the shares at 8 points were 0.91,
0.63 and 0.71: one network of three copies, the median does not (the 30 000-step run, repeated in that second
notebook, gave 0.25, 0.51 and 0.83 where the first gave 0.22, 0.66 and 0.89, so the share moves this much between
two runs of one setting)
([`heat_followups_copying_long.ipynb`](heat_followups_copying_long.ipynb), a second
prediction written after the first failed, and also **failed**). Reported with no
prediction: on fresh points of the line the denoising loss of the longer training was
higher for every seed and noise level but one, by up to 17%. So fitting the 8 points harder
did not help on new points of the line.

![The share of samples within 0.05 of a training point against the number of training points, falling from about 0.66 at 8 points to 0.33 at 64.](copying-against-points.png)

**Which slope is learned first.** For the two points of the first table, five seeds, the
step from which the slope half way stays within 20% of its value at step 20 000 was a median
of 19 600, 19 600, 19 400, 12 300 and 19 200 at the noises 2, 1, 0.5, 0.2 and 0.1. Both
predictions (a later time at a lower noise, and at least three times later at 0.1 than at 2)
**failed**. The measure was a poor one: at most levels the slope still wandered by more
than 20% at the end, so the time is mostly the last wobble. Reported with no prediction, computed
after the run: the first step at which the slope came within 20% of its final value was a
median of 200, 200, 500, 5 200 and 1 800. The gentle slopes were reached first, and the
steep ones some ten times later.

![The slope half way between two training points over its final value against the training step, for five noise levels.](order-of-learning.png)

## 12. A denoiser you can train on paper

Sections 4 to 10 are about the ideal denoiser, which is a formula and is not trained.
Section 11 trains a network and can only measure it. This section is about the smallest
denoiser that is trained: in each direction of the data it multiplies the noisy point by
one number, the gain. It is the linear shrinkage of statistics and the Wiener filter of
signal processing ([@wiener1949extrapolation], **recollected**). Its loss is an exact
parabola in the gain, so each habit of training becomes a statement that Lean can check.
For data that follows a bell curve it is also the ideal denoiser (Theorem 17), so nothing
is lost there by studying it.

Proofs: [`LinearDenoiser.lean`](LinearDenoiser.lean). Experiments:
[`linear_denoiser.ipynb`](linear_denoiser.ipynb), with the predictions written before the
run in [`PREDICTIONS-linear-denoiser.md`](PREDICTIONS-linear-denoiser.md) and
[`PREDICTIONS-linear-denoiser-followup.md`](PREDICTIONS-linear-denoiser-followup.md).

### The model

| The book's word | Standard name | What it is |
|---|---|---|
| direction | principal component, eigenvector of the covariance of the data | a direction in which the clean points are not correlated with the other directions |
| spread, `spread` | variance of the data in the direction, eigenvalue of the covariance, signal power | the mean square of the clean points in the direction |
| gain | shrinkage factor, Wiener gain | the number the noisy point is multiplied by |
| best gain | Wiener filter, `signal / (signal + noise)` | `spread / (spread + noise²)`: the gain with the lowest loss |
| sharpness | second derivative of the loss, eigenvalue of the Hessian | `2 × (spread + noise²)` |
| curvature | half the sharpness | `spread + noise²`, the mean square of the noisy points |
| factor | contraction factor of gradient descent | `1 − learning_rate × sharpness`: what one step multiplies the gap to the best gain by |
| trip | distance from the start to the fit | how far the weight has to move |
| all kicks | training with fresh noise at every step, the expected loss over the noise | the loss averaged over every possible noise, not over one stored noisy copy |

```python
def linear_denoiser(noisy, gains):                 # noisy: [m, d] in the directions of the data, gains: [d]
    return gains * noisy

def expected_loss(gains, spreads, noise_level):    # one parabola per direction: GET_DENOISING_LOSS
    return (gains - 1) ** 2 * spreads + gains ** 2 * noise_level ** 2

best_gains = spreads / (spreads + noise_level ** 2)          # GET_BEST_GAIN
sharpness = 2 * (spreads + noise_level ** 2)                 # GET_SHARPNESS
gains = gains - learning_rate * sharpness * (gains - best_gains)   # one step: TAKE_STEP
```

Theorems 8 to 17 are for one direction. A denoiser that is a matrix is the sum of its
directions under conditions that the next theorem states.

### The loss of a matrix denoiser is the sum of the losses of its directions

> Let the coordinates of the clean points be uncorrelated with each other (they are the
> principal directions, or principal components, of the data), with mean squares
> `spreads`. Let the noise have the same size `noise` (a standard deviation) in every
> coordinate, uncorrelated between coordinates and with the clean points. Then the loss of
> a matrix denoiser is a sum over its entries. A diagonal matrix costs the sum of the
> losses of its directions, and an entry off the diagonal only adds loss (**proved**). So
> the best matrix has one gain for each direction: the Wiener filter is diagonal in that
> basis.

```lean
theorem the_loss_of_a_matrix_denoiser_is_a_sum_over_its_entries
    (average : (Sample → ℝ) →ₗ[ℝ] ℝ)
    (clean noise_part : Sample → Direction → ℝ)
    (spreads : Direction → ℝ)
    (noise : ℝ)
    (clean_coordinates_are_uncorrelated :
      ∀ j k, average (fun sample => clean sample j * clean sample k)
        = if j = k then spreads j else 0)
    (noise_coordinates_are_uncorrelated :
      ∀ j k, average (fun sample => noise_part sample j * noise_part sample k)
        = if j = k then noise ^ 2 else 0)
    (clean_and_noise_are_uncorrelated :
      ∀ j k, average (fun sample => clean sample j * noise_part sample k) = 0)
    (matrix : Matrix Direction Direction ℝ) :
    let squared_error : Sample → ℝ := fun sample =>
      ∑ output,
        (∑ input, matrix output input * (clean sample input + noise_part sample input)
          - clean sample output) ^ 2
    average squared_error = GET_MATRIX_DENOISING_LOSS spreads noise matrix := by
```

*Read aloud:* `average` is any linear rule that turns a number on each sample into one
number, such as the mean over a sample. Under the three conditions, the average of the
squared distance from `matrix × (clean + noise)` to the clean point is
`GET_MATRIX_DENOISING_LOSS`:

```lean
def GET_MATRIX_DENOISING_LOSS
    (spreads : Direction → ℝ)
    (noise : ℝ)
    (matrix : Matrix Direction Direction ℝ) : ℝ :=
  ∑ output, ∑ input,
    ((matrix output input - if output = input then 1 else 0) ^ 2 * spreads input
      + matrix output input ^ 2 * noise ^ 2)
```

```lean
theorem the_loss_of_a_diagonal_denoiser_is_the_sum_of_the_losses_of_its_directions
    (spreads : Direction → ℝ)
    (noise : ℝ)
    (gains : Direction → ℝ) :
    let diagonal_denoiser := Matrix.diagonal gains
    let sum_of_direction_losses :=
      ∑ direction, GET_DENOISING_LOSS (spreads direction) noise (gains direction)
    GET_MATRIX_DENOISING_LOSS spreads noise diagonal_denoiser
      = sum_of_direction_losses := by
```

*Read aloud:* the matrix with the gains on its diagonal costs the sum, over the
directions, of `GET_DENOISING_LOSS` of that direction's spread and gain.

```lean
theorem entries_off_the_diagonal_only_add_loss
    {spreads : Direction → ℝ}
    (spreads_are_nonneg : ∀ direction, 0 ≤ spreads direction)
    (noise : ℝ)
    (matrix : Matrix Direction Direction ℝ) :
    let diagonal_part := Matrix.diagonal fun direction => matrix direction direction
    GET_MATRIX_DENOISING_LOSS spreads noise diagonal_part
      ≤ GET_MATRIX_DENOISING_LOSS spreads noise matrix := by
```

*Read aloud:* with spreads that are not negative, deleting every entry off the diagonal
never raises the loss.

**Why it is true.** The error of one output is a sum over the inputs: the matrix minus the
identity, times the clean coordinate, plus the matrix, times the noise coordinate. Square
it and average. Every product of two different coordinates averages to zero, so only the
squares are left. An entry off the diagonal adds `entry² × (spread + noise²)` and takes
nothing away.

![Two panels. Left: measured squared error against the formula on log axes for 200 random matrices. With uncorrelated coordinates the points lie on the diagonal line; with rotated data they scatter widely about it. Right: the loss of one matrix as its entries off the diagonal are scaled from 0 to 1, a curve that rises from 7.6 to 26.4, with measured points and error bars on it, and a dashed floor at the sum of the losses of its directions.](matrix-denoiser-loss.png)

*Graph of the three theorems, **measured** by [`matrix_denoiser.ipynb`](matrix_denoiser.ipynb),
the only notebook run for it. 6 directions with spreads from 4 down to 0.05, noise 0.5,
4 000 samples, 200 random matrices, one seed. On samples made to meet the conditions
exactly the formula holds to 4.4e-16. On random samples the measured error differs from it
by 0.74% at the median and 3.1% at most, never more than 2.33 standard errors. One matrix
rises from 7.57, the sum of the losses of its directions, to 26.38 with its entries off the
diagonal. The least squares matrix on these samples has no entry off the diagonal above
0.022, and its gains are within 0.0095 of `spread / (spread + noise²)`. Control: with the
clean points rotated, so that the coordinates are correlated, the formula is wrong (median
gap 12%, 8.2 standard errors), the best matrix has an entry of 0.175 off the diagonal, and
deleting those entries raises its loss from 0.94 to 1.34. All five predicted checks
passed.*

**Key takeaway.** In the principal directions of the data, a matrix denoiser is one gain
per direction, and nothing else.

**What to do about it.** Before using one gain per coordinate, rotate the data to its
principal components: in any other coordinates the best matrix mixes them, and the control
shows the price of leaving the mixing out. The equal size of the noise in every direction
is needed; with noise that is correlated between directions this does not apply.

That the best matrix in any coordinates is `S (S + noise² I)⁻¹`, with `S` the mean of
`clean × cleanᵀ` (the covariance when the mean is zero), is **recollected**.

**An example by hand.** One direction with the spread 1.

- At the noise 1 the loss is `(gain − 1)² + gain²`. Its lowest point is at the gain `1/2`,
  where the loss is `1/2`. The sharpness is 4.
- With the learning rate 0.1 the factor is `1 − 0.1 × 4 = 0.6`. From a gain of 0 the gap
  to the best gain is 0.5, then 0.3, then 0.18: the gains are 0, 0.2, 0.32, 0.392.
- With the learning rate 0.25 the factor is 0, and one step lands on `1/2` exactly.
- At the noise 2 the best gain is `1 / 5` and the sharpness is 10. The learning rate 0.1
  now lands in one step. The learning rate 0.25 has `0.25 × 10 = 2.5`, which is over 2:
  the gap is multiplied by −1.5 at every step and the training blows up.

So the same learning rate is perfect at one noise level and unstable at another. That is
Theorem 8.

![Two panels. Left: the loss against the gain for the spread 1 and the noises 0.5, 1 and 2, three bowls that all pass through the loss 1 at the gain 0, each with its lowest point marked, which moves towards zero as the noise grows; the two parts of the loss at the noise 1 are drawn faint. Right: the same three bowls with measured mean squared errors as dots on the lines.](linear-denoiser-diagram.png)

*The model in one picture, **measured** by the sections C1 and C2 of
[`linear_denoiser.ipynb`](linear_denoiser.ipynb). Left: the loss is a falling part,
`(gain − 1)² × spread`, which is what the denoiser loses of the clean point, plus a rising
part, `gain² × noise²`, which is the noise it lets through. More noise makes the bowl
steeper and moves its lowest point towards zero. All three bowls pass through the same
point at the gain 0. Right: mean squared errors on samples of 200 points (dots) on the
formula (lines); the largest relative gap over 1 000 draws is 7.0e-16.*

### Theorem 8 (training multiplies the gap by the same factor at every step)

> A step of gradient descent multiplies the gap between the gain and the best gain by
> `factor = 1 − learning_rate × sharpness`, with `sharpness = 2 × (spread + noise²)`.
> After `steps` steps the gap is `factor ^ steps` times the gap at the start. The gain
> converges exactly when `learning_rate × sharpness < 2` (**proved**).

```lean
theorem after_many_steps_the_gap_is_the_factor_to_the_power_of_the_steps
    (spread noise learning_rate start_gain : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2)
    (steps : ℕ) :
    let best_gain := GET_BEST_GAIN spread noise
    let factor := 1 - learning_rate * GET_SHARPNESS spread noise
    let gain_after := (TAKE_STEP spread noise learning_rate)^[steps] start_gain
    gain_after - best_gain = factor ^ steps * (start_gain - best_gain) := by
```

*Read aloud:* run `TAKE_STEP` any number of times from any start. The gain minus the best
gain is the factor to the power of the number of steps, times what it was at the start.

```lean
theorem the_gain_converges_exactly_when_the_step_times_the_sharpness_is_under_two
    (spread noise learning_rate : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2)
    (learning_rate_pos : 0 < learning_rate) :
    let sharpness := GET_SHARPNESS spread noise
    let factor := 1 - learning_rate * sharpness
    let the_gap_shrinks := |factor| < 1
    let the_step_is_under_the_edge := learning_rate * sharpness < 2  -- the edge of stability
    the_gap_shrinks ↔ the_step_is_under_the_edge := by
```

*Read aloud:* the factor is strictly between −1 and 1 exactly when the learning rate
times the sharpness is under 2.

```lean
theorem a_step_of_gradient_descent_multiplies_the_gap_by_one_minus_the_step_times_the_sharpness
    (spread noise learning_rate gain : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2) :
    let best_gain := GET_BEST_GAIN spread noise
    let factor := 1 - learning_rate * GET_SHARPNESS spread noise   -- the same at every step
    let gain_after := TAKE_STEP spread noise learning_rate gain
    gain_after - best_gain = factor * (gain - best_gain) := by
```

**Idea of the proof.** The slope of a parabola is its sharpness times the distance from
its lowest point. A step subtracts the learning rate times that, so the distance is
multiplied by `1 − learning_rate × sharpness`. Do it again and the factors multiply.

**What it says about training.** This is the rule of the chapter
[Edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md),
with the sharpness written out: it is twice the mean square of the noisy points. The
noisiest level a denoiser is trained on has the largest sharpness, so it sets the
largest learning rate that is stable. The number of steps is set by the factor, and the
factor is the same whether the gain starts near or far.

![Two panels. Left: the gap to the best gain against the step on a log axis for three learning rates, measured markers on the lines factor to the power of the step: at the product 0.5 it falls steeply, at 1.9 slowly, at 2.1 it grows. Right: the number of steps to within one percent against the noise for three spreads, measured dots on the formula, all falling as the noise grows.](gain-against-steps.png)

*Graph of Theorem 8, **measured** by the sections C3 and C4. Left: the spread 1 and the
noise 1, with the learning rate times the sharpness at 0.5, 1.9 and 2.1. Right: the
number of steps until the gap is under 1% of the best gain, at the learning rate 0.01.
After one step the formula holds to 5.3e-13 over 1 000 draws. At the product 1.9 at most
7.1e-10 of the gap is left after 200 steps, and at 2.1 the gap has grown at least
1.9e8 times. One part of this check **failed as it was written**: the gap after 50 steps
was compared with `factor ^ 50` as a ratio, and where `factor ^ 50` is far below the
rounding of the computer the ratio is meaningless (764 of the 1 000 draws). Divided by
the gap at the start instead, the largest difference is 1.1e-13; that number was computed
after the run and had no prediction.*

### Theorem 9 (what is forgotten is the curvature times the squared move)

> A gain that was best for one noise level and is moved to the best gain of another has
> a loss at the first level that is higher by `(spread + old_noise²) × (move)²`. One gain
> that must serve two noise levels is trained as if the squared noise were the mean of
> the two squared noises (**proved**).

```lean
theorem moving_the_gain_to_another_noise_level_costs_the_curvature_times_the_squared_move
    (spread old_noise new_noise : ℝ)
    (there_is_something_to_fit : 0 < spread + old_noise ^ 2) :
    let old_best := GET_BEST_GAIN spread old_noise
    let new_best := GET_BEST_GAIN spread new_noise
    let loss_after_the_move := GET_DENOISING_LOSS spread old_noise new_best
    let loss_before_the_move := GET_DENOISING_LOSS spread old_noise old_best
    let what_is_forgotten := loss_after_the_move - loss_before_the_move
    let curvature := spread + old_noise ^ 2                  -- half the sharpness
    what_is_forgotten = curvature * (new_best - old_best) ^ 2 := by
```

*Read aloud:* the loss at the old noise, at the best gain of the new noise, minus its
lowest value, is the curvature at the old noise times the square of how far the gain
moved.

```lean
theorem one_gain_for_two_noise_levels_is_trained_at_the_mean_squared_noise
    (spread first_noise second_noise gain : ℝ) :
    let first_loss := GET_DENOISING_LOSS spread first_noise gain
    let second_loss := GET_DENOISING_LOSS spread second_noise gain
    let mean_of_the_two_losses := (first_loss + second_loss) / 2
    let mean_noise := √((first_noise ^ 2 + second_noise ^ 2) / 2)  -- root mean square
    mean_of_the_two_losses = GET_DENOISING_LOSS spread mean_noise gain := by
```

**Idea of the proof.** By Theorem 12 the loss is its lowest value plus the curvature times
the squared distance from the best gain, so a move away from the best gain costs exactly
that. The mean of two parabolas in the gain is the parabola whose `noise²` is the mean of
the two.

**What it says about training.** This is forgetting, for a denoiser: fine-tune at a new
noise level and the old level loses the curvature times the squared move, as the chapter
[Catastrophic forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
says for a model of any shape near a fit. With the spread 1, the best gain is 0.8 at the
noise 0.5 and 0.2 at the noise 2. Moving from the first to the second costs
`1.25 × 0.36 = 0.45` at the noise 0.5, and the other way costs `5 × 0.36 = 1.8` at the
noise 2: the noisier level forgets more, because its bowl is steeper. One gain for both
is 0.32, which is wrong at both. A denoiser that is told the noise level has a gain for
each, and nothing to forget.

![Two panels. Left: the cost of pruning a direction against its spread on log axes, measured dots on the formula, under a dashed bound. Right: the loss against a shared gain for the noises 0.5 and 2 and their mean, with four gains marked: the best for each noise at 0.8 and 0.2, the best shared one at 0.32 and the control at 0.39.](pruning-and-two-noise-levels.png)

*Graph of Theorems 9 (right) and 15 (left), **measured** by the sections C6 and C7. Right:
the best shared gain is the best gain at the noise `√((0.5² + 2²) / 2) = 1.46`, and the
mean of the two noises (the control, 1.25) gives a gain with a higher mean loss. Over
1 000 draws the mean of the two losses is the loss at the root mean square noise to
4.6e-16, and the cost of a move is the formula to 8.3e-11. Left: see Theorem 15.*

### Theorem 10 (noise is a floor under every spread, so a fit on few points cannot blow up)

> Fit the gain to the spread of a sample, which is a little wrong, and use it on new
> points. The extra loss is exactly
> `noise⁴ × (sample_spread − spread)² / ((sample_spread + noise²)² × (spread + noise²))`,
> and that is at most `(sample_spread − spread)² / (spread + noise²)` (**proved**). No
> spread is divided by alone.

```lean
theorem a_gain_fitted_on_a_sample_costs_at_most_the_squared_error_of_its_spread_over_the_curvature
    (true_spread sample_spread noise : ℝ)
    (the_true_spread_is_not_negative : 0 ≤ true_spread)
    (the_sample_spread_is_not_negative : 0 ≤ sample_spread)
    (there_is_noise : noise ≠ 0) :
    let fitted_gain := GET_BEST_GAIN sample_spread noise
    let best_gain := GET_BEST_GAIN true_spread noise
    let fitted_loss := GET_DENOISING_LOSS true_spread noise fitted_gain
    let best_loss := GET_DENOISING_LOSS true_spread noise best_gain
    let extra_loss := fitted_loss - best_loss
    let error_of_the_spread := sample_spread - true_spread
    let sample_total := sample_spread + noise ^ 2
    let curvature := true_spread + noise ^ 2
    let exact_value :=
      noise ^ 4 * error_of_the_spread ^ 2 / (sample_total ^ 2 * curvature)
    let extra_loss_is_exactly := extra_loss = exact_value
    let extra_loss_is_at_most :=
      extra_loss ≤ error_of_the_spread ^ 2 / curvature
    extra_loss_is_exactly ∧ extra_loss_is_at_most := by
```

*Read aloud:* the loss on the true spread at the gain fitted to the sample, minus the
loss at the best gain, is the formula, and the formula is at most the squared error of
the spread over the curvature.

**Idea of the proof.** By Theorem 12 the extra loss is the curvature times the squared
error of the gain. The two gains are `sample_spread / (sample_spread + noise²)` and
`spread / (spread + noise²)`, and their difference has `noise² × (sample_spread − spread)`
on top. Since `noise²` is at most `sample_spread + noise²`, one factor is at most 1.

**What it says about double descent.** In the chapter
[Double descent](../../connection-to-double-descent/double-descent/README.md) the test
error peaks where a fit divides by a strength that is almost zero. Here every spread has
`noise²` added before anything is divided by it. That is the floor of the chapter
[Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md),
and the noise supplies it for nothing. But the floor is there only if the loss is
averaged over the noise. A denoiser fitted to one stored noisy copy of each training
point has no floor.

![Two panels. Left: the median test loss per dimension against the number of training points for two fits on a log axis. The fit on one kick per point has a sharp peak at 40 points, the number of dimensions, and comes down slowly; the fit on all kicks falls at every step to the lowest possible value. Right: the largest singular value of the fitted matrix against the number of training points; for one kick per point it peaks near 46 at 40 points, for all kicks it stays just under 1.](no-double-descent-peak.png)

*Graph of Theorem 10, **measured** by the section P1 (40 dimensions, noise 0.1, medians
of 20 repeats, one seed). With one kick per point the test loss peaks at 40 training
points, at 2.79, which is 225 times its value at 200 points, and the largest singular
value of the fitted matrix reaches 45.8. With all kicks the test loss has no peak: its largest value is at the fewest points (0.876 at 5 points), at 200 points it is within 1% of the lowest possible value, and it rises at 3 of the 39 steps of `n`, by at most 0.11% (the count of rises was computed after the run), and the largest singular value never
exceeds 0.9994. The prediction P1 **failed** in its part (b): it said that with all
kicks the test loss at 40 points would be under 1.5 times the loss at 200 points, and it
is 6.2 times (0.0619 against 0.0099). The ratio measures how much is still to be learned
from 40 points and not a peak, so the part was a poor test, and it is reported as
failed.*

![Two panels of dots on log axes: the extra loss of a fitted gain against the true spread for 1 000 draws, each with the bound of its draw as a cross. Left: the gain fitted with the noise in it; every dot is at or under its cross. Right: the gain 1, fitted with the noise left out; most dots are far above their crosses, at an extra loss near 1 at every spread.](sample-spread-and-floor.png)

*Graph of Theorem 10, **measured** by the section C13. Left: 1 000 draws of a true spread, a noise and a sample of 2 to 50 points. The extra loss of the fitted gain is under the bound in every draw, and the extra loss measured on 200 000 new points is within the tolerance of the formula in every draw. One part of the check **failed as it was written**: the formula and the difference of the two losses were to agree to 1e-9 as a ratio, and in 2 of the 1 000 draws the ratio was off by up to 1.3e-9. In those draws the two losses are almost equal and their difference is at the rounding of the computer (the largest difference itself is 1.2e-15, computed after the run). Right, the control: a gain fitted with the noise left out is 1 at every spread, and its extra loss is above the bound in 89% of the draws.*

### Theorem 11 (with a skip the trip is the noise share)

> Write the denoiser as the noisy point plus a correction, `noisy + residual_gain ×
> noisy`. From a start at zero the correction has to travel `noise² / (spread + noise²)`,
> and a denoiser without the skip has to travel `spread / (spread + noise²)`. The two
> trips add to 1, and the skip is the shorter one exactly when `noise² < spread`
> (**proved**).

```lean
theorem with_a_skip_the_trip_is_the_noise_share
    (spread noise : ℝ)
    (the_spread_is_not_negative : 0 ≤ spread)
    (there_is_noise : noise ≠ 0) :
    let trip_without_a_skip := |GET_BEST_GAIN spread noise - 0|      -- the gain itself is trained
    let trip_with_a_skip := |(GET_BEST_GAIN spread noise - 1) - 0|   -- the gain is 1 + residual_gain
    let signal_share := spread / (spread + noise ^ 2)
    let noise_share := noise ^ 2 / (spread + noise ^ 2)
    let without_is_the_signal_share := trip_without_a_skip = signal_share
    let with_is_the_noise_share := trip_with_a_skip = noise_share
    let the_trips_add_to_one := trip_without_a_skip + trip_with_a_skip = 1
    let the_skip_is_shorter := trip_with_a_skip < trip_without_a_skip
    let noise_is_below_the_spread := noise ^ 2 < spread
    without_is_the_signal_share
      ∧ with_is_the_noise_share
      ∧ the_trips_add_to_one
      ∧ (the_skip_is_shorter ↔ noise_is_below_the_spread) := by
```

*Read aloud:* the distance from zero to the best gain is the share of the spread in
`spread + noise²`, and the distance from zero to the best gain minus one is the share of
the noise.

**Idea of the proof.** The best gain is between 0 and 1 (Theorem 12), so its distance
from 0 is itself and its distance from 1 is one minus itself.

**What it says about skips.** A skip is the right start when the noise is small compared
with the data, where the denoiser is close to "return the input", and the wrong start
when the noise is large, where it is close to "return the mean". This is why a diffusion
network is asked to predict the noise at low noise levels ([@ho2020denoising],
**recollected**), and why a later design weights its skip by
`spread / (spread + noise²)` for the spread of the whole data set
([@karras2022elucidating], **recollected**). That weight is the best gain of this page:
with it the trip of the linear part is zero at every noise level, and the network is
left with what a linear denoiser cannot do.

![Five panels. Left column: the two trips against the noise squared over the spread, crossing at 1, and under it the loss after 100 steps for both, which also cross at 1. Right column: the loss of a plain network and of a network with a skip against the step at the noises 0.1, 3 and 1.14; the skip is lower at 0.1 and higher at 3 and at 1.14.](skip-or-no-skip.png)

*Graph of Theorem 11, **measured** by the sections C8 and P4. Left: the linear model. In
all 931 draws where the two trips differ by more than 0.05, the one with the shorter
trip has the lower loss after 100 steps, and at `noise² = spread` the two losses agree to
1.8e-15. Right: two tanh networks from the same start, one with a skip, 200 steps, one
seed. The prediction P4 **held**: at the noise 0.1 the skip has the lower loss (0.0099
against 0.0162), and at the noise 3 the plain network has (1.150 against 1.222). At the
noise 1.14, where `noise²` is about the spread of the training set, the plain network was
a little lower (0.640 against 0.657); no prediction was made for it.*

### Theorem 12 (the loss is a parabola in the gain, and the best gain is below one)

> For any clean points and kicks of noise that are not correlated, the mean squared
> error of `gain × noisy` is `(gain − 1)² × spread + gain² × noise²`. It equals its lowest
> value, `spread × noise² / (spread + noise²)`, plus `(spread + noise²) × (gain −
> best_gain)²`. The best gain is at least 0 and below 1. At a gain of zero the loss is
> the spread at every noise level; at the best gain it rises with the noise (**proved**).

```lean
theorem the_loss_of_a_linear_denoiser_is_a_parabola_in_its_gain
    {Example : Type*} [Fintype Example]
    (clean kick : Example → ℝ)
    (spread noise gain : ℝ)
    (the_spread_is_the_mean_square_of_the_points :
      (∑ example_, clean example_ ^ 2) / Fintype.card Example = spread)
    (the_noise_squared_is_the_mean_square_of_the_kicks :
      (∑ example_, kick example_ ^ 2) / Fintype.card Example = noise ^ 2)
    (the_kicks_are_not_correlated_with_the_points :
      (∑ example_, clean example_ * kick example_) / Fintype.card Example = 0) :
    let noisy := fun example_ => clean example_ + kick example_
    let error := fun example_ => gain * noisy example_ - clean example_
    let mean_squared_error :=
      (∑ example_, error example_ ^ 2) / Fintype.card Example
    mean_squared_error = GET_DENOISING_LOSS spread noise gain := by
```

*Read aloud:* take any finite set of clean points and kicks. If the mean square of the
points is `spread`, that of the kicks is `noise²` and the mean of their products is zero,
then the mean squared error is the formula.

```lean
theorem the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap
    (spread noise gain : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2) :
    let best_gain := GET_BEST_GAIN spread noise
    let lowest_loss := spread * noise ^ 2 / (spread + noise ^ 2)   -- what no gain removes
    let curvature := spread + noise ^ 2                            -- half the sharpness
    let loss := GET_DENOISING_LOSS spread noise gain
    loss = lowest_loss + curvature * (gain - best_gain) ^ 2 := by
```

```lean
theorem the_best_gain_is_at_least_zero_and_below_one
    (spread noise : ℝ)
    (the_spread_is_not_negative : 0 ≤ spread)
    (there_is_noise : noise ≠ 0) :
    let best_gain := GET_BEST_GAIN spread noise
    let it_is_not_negative := 0 ≤ best_gain
    let it_is_below_one := best_gain < 1
    it_is_not_negative ∧ it_is_below_one := by
```

```lean
theorem before_training_the_loss_is_the_same_at_every_noise_level_and_after_it_rises_with_the_noise
    (spread less_noise more_noise : ℝ)
    (the_spread_is_positive : 0 < spread)
    (less_noise_is_not_negative : 0 ≤ less_noise)
    (there_is_more_noise : less_noise < more_noise) :
    let loss_at_the_start_with_less := GET_DENOISING_LOSS spread less_noise 0
    let loss_at_the_start_with_more := GET_DENOISING_LOSS spread more_noise 0
    let fit_with_less := GET_BEST_GAIN spread less_noise
    let fit_with_more := GET_BEST_GAIN spread more_noise
    let loss_at_the_fit_with_less :=
      GET_DENOISING_LOSS spread less_noise fit_with_less
    let loss_at_the_fit_with_more :=
      GET_DENOISING_LOSS spread more_noise fit_with_more
    let less_noise_starts_at_the_spread := loss_at_the_start_with_less = spread
    let more_noise_starts_at_the_spread := loss_at_the_start_with_more = spread
    let more_noise_ends_higher :=
      loss_at_the_fit_with_less < loss_at_the_fit_with_more
    less_noise_starts_at_the_spread
      ∧ more_noise_starts_at_the_spread
      ∧ more_noise_ends_higher := by
```

**Idea of the proof.** The error on one noisy point is
`(gain − 1) × clean + gain × kick`. Square it and average: the cross term is zero. Then
complete the square in the gain.

**What it says about the four claims.** The third claim of
[the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) is that the
loss is flat in the squeeze, and the squeeze of this page is the noise level (Theorem 2).
For a denoiser that starts at zero the claim holds before training: the loss is the
spread whatever the noise, so the loss at step zero says nothing about the noise level.
After training it does not hold: the lowest loss rises with the noise. Both halves are
proved. And since the best gain is below 1, the fitted linear denoiser never makes a
change of its input larger: its slope limit is under 1 at every noise level, where the
ideal denoiser of two points has the slope `(half_gap / noise)²`.

*Graph: the figure "The model in one picture" above (all three bowls pass through the
loss 1 at the gain 0, and their lowest points rise with the noise), and the right panel
of the figure under the corollary of Theorem 2, **measured** by the section C11.
At a gain of 0 the measured loss is the sample spread at both noise levels with no gap at all, and the lowest measured loss is the formula to 5.9e-16. One part of the check failed as it was written; the caption of that figure says which.*

### Theorem 13 (more noise: a nearer fit, a faster clock, and more even clocks)

> With more noise the best gain is nearer to a start at zero and the factor of a step is
> smaller, so the gap shrinks faster. A direction with more spread has the smaller
> factor: strong directions are learned first. The ratio of the sharpness of a strong
> direction to that of a weak one is `(strong + noise²) / (weak + noise²)`, which is below
> `strong / weak` (**proved**).

```lean
theorem more_noise_starts_nearer_and_shrinks_the_gap_faster
    (spread less_noise more_noise learning_rate : ℝ)
    (the_spread_is_positive : 0 < spread)
    (less_noise_is_not_negative : 0 ≤ less_noise)
    (there_is_more_noise : less_noise < more_noise)
    (learning_rate_pos : 0 < learning_rate) :
    let gap_at_the_start_with_less := GET_BEST_GAIN spread less_noise
    let gap_at_the_start_with_more := GET_BEST_GAIN spread more_noise
    let factor_with_less := 1 - learning_rate * GET_SHARPNESS spread less_noise
    let factor_with_more := 1 - learning_rate * GET_SHARPNESS spread more_noise
    let more_noise_starts_nearer :=
      gap_at_the_start_with_more < gap_at_the_start_with_less
    let more_noise_shrinks_faster := factor_with_more < factor_with_less
    more_noise_starts_nearer ∧ more_noise_shrinks_faster := by
```

```lean
theorem the_direction_with_more_spread_is_learned_first
    (weak_spread strong_spread noise learning_rate : ℝ)
    (the_strong_direction_has_more_spread : weak_spread < strong_spread)
    (learning_rate_pos : 0 < learning_rate) :
    let sharpness_of_the_strong := GET_SHARPNESS strong_spread noise
    let sharpness_of_the_weak := GET_SHARPNESS weak_spread noise
    let factor_of_the_strong := 1 - learning_rate * sharpness_of_the_strong
    let factor_of_the_weak := 1 - learning_rate * sharpness_of_the_weak
    factor_of_the_strong < factor_of_the_weak := by
```

```lean
theorem noise_makes_the_clocks_of_two_directions_more_alike
    (weak_spread strong_spread noise : ℝ)
    (the_weak_spread_is_positive : 0 < weak_spread)
    (the_strong_direction_has_more_spread : weak_spread < strong_spread)
    (there_is_noise : noise ≠ 0) :
    let sharpness_of_the_strong := GET_SHARPNESS strong_spread noise
    let sharpness_of_the_weak := GET_SHARPNESS weak_spread noise
    let ratio_with_noise := sharpness_of_the_strong / sharpness_of_the_weak
    let ratio_without_noise := strong_spread / weak_spread
    ratio_with_noise < ratio_without_noise := by
```

*Read aloud (the third):* the sharpness of the strong direction over the sharpness of the
weak one is below the spread of the strong direction over the spread of the weak one,
whenever there is noise.

**Idea of the proof.** All three compare `spread + noise²` for two values of the spread
or of the noise. Adding the same `noise²` to two different spreads brings their ratio
nearer to 1.

**What it says about training.** The clock of a direction is
`1 / (learning_rate × sharpness)`, as in the chapter
[Strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md).
Without noise the clocks of two directions differ by the ratio of their spreads, which
for real data is many thousands. Noise adds the same amount to every sharpness, so at a
high noise level all directions are learned at almost the same rate, and at a low noise
level the weak directions wait. A denoiser has less to learn at high noise and learns it
faster.

![Three panels. Left: the ratio of the sharpness of a direction of spread 4 to one of spread 0.04 against the noise on a log axis, falling from 100 towards 1. Middle: the gains of the two directions against the step at the noise 0; the strong one reaches its best gain in about ten steps and the weak one takes about a thousand. Right: the same at the noise 1; both reach their best gains within about thirty steps.](noise-evens-the-clocks.png)

*Graph of Theorem 13, **measured** by the section C4. In all 1 000 draws the larger noise
has the smaller best gain and the smaller factor, the stronger direction has the smaller
factor, the ratio of the sharpnesses is below the ratio of the spreads, and the number
of steps to within 1% is no larger at the larger noise.*

![Two panels. Left: the loss above the ideal loss, as a share of the ideal loss, against the step on log axes for networks trained at the noises 0.25, 0.5, 1 and 2, with a line at ten percent; the three larger noises are under the line by the first measurement at 20 steps and the noise 0.25 crosses it later. Right: the steps to within ten percent against the noise: 60, 20, 20, 20.](noisier-task-is-learned-faster.png)

*The same question for a network, **measured** by the section P2 (a tanh network, 8
training points on a line, one seed). The prediction P2 **held**: the number of steps
until the loss is within 10% of the ideal loss is 60, 20, 20 and 20 at the noises 0.25,
0.5, 1 and 2. The loss was measured every 20 steps, so the last three cannot be told
apart. After 4 000 steps the loss at the noise 0.25 is 0.0546 against an ideal 0.0540,
and at the three larger noises it is the ideal loss to four digits.*

### Theorem 14 (weight decay is more noise)

> Adding the penalty `decay × gain²` to the loss gives the loss at the squared noise
> `noise² + decay`. So the best gain with weight decay is `spread / (spread + noise² +
> decay)` (**proved**).

```lean
theorem weight_decay_is_more_noise
    (spread noise decay gain : ℝ)
    (the_decay_is_not_negative : 0 ≤ decay) :
    let penalty := decay * gain ^ 2
    let loss_with_decay := GET_DENOISING_LOSS spread noise gain + penalty
    let larger_noise := √(noise ^ 2 + decay)
    loss_with_decay = GET_DENOISING_LOSS spread larger_noise gain := by
```

*Read aloud:* the loss plus `decay × gain²` is the loss at the noise `√(noise² + decay)`.

**Idea of the proof.** The noise enters the loss only as `gain² × noise²`. The penalty
has the same form.

**What it says about training.** For a linear model the two are one dial, in both
directions: noise added to the inputs is a penalty on the weights
([@bishop1995training], **recollected**). A denoiser already has the penalty `noise²` on
every gain, and weight decay on top of it is as if the noise were larger. With the
spread 1 and the noise 1, a decay of 2 gives the best gain `1 / 4`, which is the best
gain at the noise `√3`.

![Six panels. Top left: the best gain against the weight decay for the linear model, measured dots on the curve of the best gain at the larger noise. Top right: for a trained network, the noise at which the ideal denoiser matches it best against the weight decay; it falls from 0.48 to 0.46 while the linear rule rises from 0.50 to 0.53. Bottom: the trained network at four weight decays with the ideal denoiser at the matched noise; with more decay the network is straighter at its ends than any ideal denoiser.](weight-decay-is-noise.png)

*Graph of Theorem 14, **measured** by the sections C5 and P3. Top left: the linear
model; over 1 000 draws the loss with decay is the loss at the larger noise to 5.0e-16.
The rest: a tanh network trained at the noise 0.5 with four weight decays, one seed. The
prediction P3 **failed**: it said that the network with more weight decay would look
like the ideal denoiser of a higher noise. The matched noise was 0.478, 0.459, 0.453
and 0.459 at the decays 0, 0.003, 0.01 and 0.03, so it did not rise, and the match got
worse (a mean squared difference of 2.6e-4 without decay and 8.8e-3 at the largest). In
a network the decay is on the weights of every layer and not on a gain, and it did
something else: it made the ends of the curve straighter. The theorem is for the linear
model only.*

**The decay on the last layer only.** The same setting, five seeds, decay on the weights and
bias of the last layer: the median matched noise was 0.498, 0.498, 0.498 and 0.511 at the
decays 0, 0.003, 0.01 and 0.03. It did not fall, but it rose by 3%, where a rise of 20% was
predicted, so the prediction **failed**. With the decay on every layer the medians were
0.498, 0.471, 0.465 and 0.465, the failure of P3 again, now on five seeds (**measured**,
[`heat_followups_decay_depth.ipynb`](heat_followups_decay_depth.ipynb), graph in the part
on depth below).

### Theorem 15 (pruning a direction costs its best gain times its spread)

> Setting the gain of a direction to zero raises the loss by `best_gain × spread`, which
> is `spread² / (spread + noise²)` and at most `spread² / noise²` (**proved**).

```lean
theorem pruning_a_direction_costs_its_best_gain_times_its_spread
    (spread noise : ℝ)
    (the_spread_is_not_negative : 0 ≤ spread)
    (there_is_noise : noise ≠ 0) :
    let loss_when_pruned := GET_DENOISING_LOSS spread noise 0
    let best_gain := GET_BEST_GAIN spread noise
    let lowest_loss := GET_DENOISING_LOSS spread noise best_gain
    let cost := loss_when_pruned - lowest_loss
    let cost_is_the_gain_times_the_spread := cost = best_gain * spread
    let cost_is_small_when_noise_is_large := cost ≤ spread ^ 2 / noise ^ 2
    cost_is_the_gain_times_the_spread ∧ cost_is_small_when_noise_is_large := by
```

**Idea of the proof.** At a gain of zero the loss is the spread. The lowest loss is
`spread × noise² / (spread + noise²)`. Subtract.

**What it says about pruning.** A direction whose spread is far below `noise²` costs
about `spread² / noise²` to drop, which is far below the spread itself. With the noise 1,
a direction of spread 0.1 costs 0.009 and one of spread 1 costs 0.5. So at a high noise
level almost every direction of the data can be pruned from a denoiser, and at a low
noise level almost none: the same statement as "a denoiser at high noise only needs the
coarse shape of the data". This is the rule of the chapter
[Lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md),
with the strength of a direction written out.

*Graph: the left panel of the figure under Theorem 9, **measured** by the section C6:
the cost of pruning at the noise 1 against the spread, on the formula, with the bound
`spread² / noise²`. Over 1 000 draws the formula holds to 1.4e-14 and the cost is under
the bound in every draw.*

### Theorem 16 (less noise is flatter and farther, and another scale takes the same steps)

> With less noise the sharpness is smaller and the best gain is larger, so the fit is
> flatter and farther from a start at zero. And if the gain is written as `scale ×
> weight` and the learning rate is divided by `scale²`, gradient descent on the weight
> moves the gain exactly as before (**proved**).

```lean
theorem less_noise_is_flatter_and_farther
    (spread less_noise more_noise : ℝ)
    (the_spread_is_positive : 0 < spread)
    (less_noise_is_not_negative : 0 ≤ less_noise)
    (there_is_more_noise : less_noise < more_noise) :
    let sharpness_with_less := GET_SHARPNESS spread less_noise
    let sharpness_with_more := GET_SHARPNESS spread more_noise
    let gain_with_less := GET_BEST_GAIN spread less_noise
    let gain_with_more := GET_BEST_GAIN spread more_noise
    let less_noise_is_flatter := sharpness_with_less < sharpness_with_more
    let less_noise_is_farther := gain_with_more < gain_with_less
    less_noise_is_flatter ∧ less_noise_is_farther := by
```

```lean
theorem a_rescaled_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps
    (spread noise learning_rate scale weight : ℝ)
    (the_scale_is_not_zero : scale ≠ 0) :
    let gain := scale * weight
    let slope_in_the_gain := 2 * (gain - 1) * spread + 2 * gain * noise ^ 2
    let slope_in_the_weight := scale * slope_in_the_gain           -- the chain rule
    let weight_after := weight - learning_rate / scale ^ 2 * slope_in_the_weight
    scale * weight_after = TAKE_STEP spread noise learning_rate gain := by
```

*Read aloud (the second):* one step on the weight, with the learning rate divided by the
scale squared, then multiplied by the scale, is one step on the gain.

**Idea of the proof.** The slope in the weight is `scale` times the slope in the gain, by
the chain rule. The step in the weight is that slope times `learning_rate / scale²`, and
multiplying by `scale` to get back to the gain leaves `learning_rate` times the slope in
the gain.

**What it says about flat minima and about kernels.** The chapter
[Flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)
says that flatter means farther and that rescaling the weights changes the flatness and
not the model. Both are exact here. The sharpness in the weight is `scale²` times the
sharpness in the gain, so it can be made any number without changing one output, and
what is left unchanged is `learning_rate × sharpness`. The second statement is also the
chapter
[Same kernel](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md)
for this model: the kernel of `scale × weight × noisy` is `scale²` times the kernel of
`gain × noisy`, and two models whose learning rate times kernel agree make the same
predictions at every step.

![Three panels. Left: the sharpness against the noise for three spreads, rising. Middle: the best gain against the noise for the same spreads, falling. Right: the gain against the step for three scales of the weight; with the learning rate divided by the scale squared the three coincide, and with the rate not divided the scale 0.5 is slow and the scale 3 overshoots.](flatter-and-farther.png)

*Graph of Theorem 16, **measured** by the section C9. Left and middle: in all 1 000 draws the smaller noise has the smaller sharpness and the larger best gain. Right: the spread 1 and the noise 0.5. With the learning rate divided by the scale squared, 50 steps on the weight give the same gains as 50 steps on the gain to 3.9e-15, for scales from 0.2 to 5 of either sign. With the rate not divided the gains differ in every draw judged.*

### Theorem 17 (for bell-shaped data the ideal denoiser is this one, at any depth)

> If the clean points follow a bell curve with the variance `spread`, the noisy points
> follow a bell curve with the variance `spread + noise²`, and Tweedie's formula
> (Theorem 5) gives the ideal denoiser `best_gain × input`. A stack of linear layers is
> one gain, the product of the gains of the layers (**proved**).

```lean
theorem for_a_bell_the_ideal_denoiser_is_the_linear_denoiser_with_the_best_gain
    (spread noise log_of_the_height input : ℝ)
    (there_is_something_to_fit : 0 < spread + noise ^ 2) :
    let log_density := fun place : ℝ =>
      log_of_the_height - place ^ 2 / (2 * (spread + noise ^ 2))   -- the logarithm of a bell of variance spread + noise²
    let slope_of_the_log_density := -input / (spread + noise ^ 2)
    let tweedie := input + noise ^ 2 * slope_of_the_log_density
    let the_log_density_has_that_slope :=
      HasDerivAt log_density slope_of_the_log_density input
    let linear_denoised := GET_BEST_GAIN spread noise * input
    let tweedie_is_the_linear_denoiser := tweedie = linear_denoised
    the_log_density_has_that_slope ∧ tweedie_is_the_linear_denoiser := by
```

*Read aloud:* the logarithm of a bell of variance `spread + noise²` has the slope
`−input / (spread + noise²)`, and the input plus `noise²` times that slope is the best
gain times the input.

```lean
theorem a_bell_with_noise_added_is_a_wider_bell
    {Outcome : Type*} {measurable_outcomes : MeasurableSpace Outcome}
    {chance : MeasureTheory.Measure Outcome}
    (spread noise_squared : NNReal)
    (clean kick : Outcome → ℝ)
    (the_kicks_do_not_depend_on_the_points :
      ProbabilityTheory.IndepFun clean kick chance)
    (the_points_follow_a_bell :
      ProbabilityTheory.HasLaw clean
        (ProbabilityTheory.gaussianReal 0 spread) chance)
    (the_kicks_follow_a_bell :
      ProbabilityTheory.HasLaw kick
        (ProbabilityTheory.gaussianReal 0 noise_squared) chance) :
    let noisy := clean + kick
    let wider_bell :=
      ProbabilityTheory.gaussianReal 0 (spread + noise_squared)
    chance.map noisy = wider_bell := by
```

*Read aloud:* if the clean points and the kicks are independent and each follows a bell
curve centred at zero, their sum follows the bell curve whose variance is the sum of the
two variances.

```lean
theorem a_stack_of_linear_layers_is_one_gain
    (gains : List ℝ)
    (noisy_input : ℝ) :
    let multiply_by := fun gain signal : ℝ => gain * signal  -- one linear layer
    let through_the_stack := gains.foldr multiply_by noisy_input
    through_the_stack = gains.prod * noisy_input := by
```

**Idea of the proof.** The first is a derivative and one line of algebra. The second is
Mathlib's theorem on the sum of two independent Gaussian numbers. It is the statement
"the density of the noisy points is the heated density of the clean points" for a bell:
heat for the time `noise² / 2` widens a bell of variance `spread` to the variance
`spread + noise²`. For a finite training set the statement is in Section 8. The third is
an induction on the number of layers.

**What it says about depth.** For bell-shaped data no denoiser of any depth or shape
beats one gain per direction, and more linear layers add no function. For two training
points the ideal denoiser is one tanh unit, exactly (Theorem 2). And on a line the ideal
denoiser of any training set keeps the order of its inputs (Theorem 3), so it has no
turns, and turns are what a layer buys in the chapter
[Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md).
So in these cases depth buys nothing.

**In many dimensions** the ideal denoiser is one linear layer, a softmax and one linear
layer, so a model with softmax units needs no depth either:

```lean
theorem the_ideal_denoiser_in_any_number_of_dimensions_is_one_hidden_softmax_layer
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space) :
    let weights := fun i => (noise_level ^ 2)⁻¹ • examples i
    let bias := fun i => -‖examples i‖ ^ 2 / (2 * noise_level ^ 2)
    let hidden := APPLY_SOFTMAX fun i => ⟪weights i, noisy_input⟫ + bias i
    let two_layers := ∑ i, hidden i • examples i
    DENOISE_IDEALLY noise_level examples noisy_input = two_layers := by
```

*Read aloud:* score each example by a linear function of the noisy input, take the softmax,
and return the examples with those weights. The squared length of the input is the same in
every score, so the softmax does not see it (**proved**).

With ReLU units depth did buy something (**measured**, three seeds): for 64 points in 16
dimensions, one hidden layer of 512 units left 2.5, 2.2 and 2.0 times as much loss above the
ideal denoiser as three layers with about as many parameters, at the noises 0.7, 1 and 1.5
(both predictions held). Layer normalisation on the three layers changed that excess by a
factor of 0.50, 0.70 and 0.88; the prediction of at most 1.5 either way **failed** at the
noise 0.7, where it halved the excess
([`heat_followups_decay_depth.ipynb`](heat_followups_decay_depth.ipynb)).

![Left: the noise of the ideal denoiser nearest to a trained network against its weight decay, on the last layer only and on every layer, with the linear rule. Right: the loss above the ideal denoiser against the noise for one layer, three layers and three layers with layer normalisation.](decay-and-depth.png)

![Three panels. Left: the mean of the clean point in 40 bins of the noisy point for bell-shaped data, dots on the straight line best gain times input. Middle: the same for clean points that are minus one or one; the dots follow a tanh and not the best straight line. Right: the histogram of the noisy points on the bell of variance 2.14.](bell-denoiser-is-linear.png)

*Graph of Theorem 17, **measured** by the section C10 (200 000 points). Left: for a bell
of variance 1.5 and noise of variance 0.64, every bin mean is within 0.023 of
`best_gain × input`. Middle, the control: for clean points −1 or 1 the bin means follow
the tanh of Theorem 2, and 38 of the 40 bins are further than 0.03 from the best
straight line. This is what the linear denoiser cannot do: it cannot be steep between
two training points and flat beyond them, so it cannot copy a training set. Right: the
variance of the noisy points is 2.1405 against 2.14.*

### What made every row provable

The table at the end of this page had ten rows marked open before this section. The
linear denoiser closes them, and it is worth saying why it could, because the reason is a
recipe.

- **The loss is an exact parabola in the weights.** Every habit of the table "If you
  train models" is proved in its own chapter for a model whose features do not change in
  training. A model that is linear in its weights is that model exactly, not nearly.
- **The data enter through one number per direction, and the noise through one number.**
  Everything above is a statement about two expressions: the curvature `spread + noise²`
  and the best gain `spread / (spread + noise²)`.
- **The noise is inside the loss.** That is what gives the floor (Theorem 10), the
  evened clocks (Theorem 13) and the equivalence with weight decay (Theorem 14). A model
  without noise in its loss has none of the three for nothing.

What the recipe does not reach is on this page too. The linear denoiser cannot copy a
training set or follow the tanh of two points, and the rows that are still
measured (benign overfitting, and the network halves of spectral bias and double
descent) are about that part. Two of the four predictions about networks failed, and
one of them (weight decay) is a statement that is proved for the linear model. So a
model with every row proved can be built by splitting it: a linear part that is proved,
which is the skip weighted by the best gain (Theorem 11), and a network for the rest,
which can only be measured. The designs cited under Theorem 11 are built that way.

## 13. Why this is not a time machine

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

## 14. What to do with it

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
  model adds to a blurred input comes from its training data (Section 13).
- **Count the robustness you pay at low noise.** For two training points the smallest
  change of the input that tips the ideal denoiser from one to the other is divided by
  the square of the factor by which the noise falls (Theorem 2, **proved**).
- **Set the learning rate by the noisiest level.** The sharpness of the linear part is
  `2 × (spread + noise²)` (Theorem 8, **proved**), so a rate that is stable at low noise
  can blow up at high noise. Scale the loss or the output of each noise level by its
  `spread + noise²` so that every level has the same sharpness, as
  [@karras2022elucidating] do (**recollected**).
- **Weight the skip by `spread / (spread + noise²)`.** A plain skip is the shorter trip
  only while `noise² < spread` (Theorem 11, **proved**; in a small network the skip won
  at the noise 0.1 and lost at the noise 3, **measured**, one seed). With that weight the
  linear part is right from the first step at every noise level.
- **Tell the denoiser the noise level.** One gain for two noise levels is the best gain
  of neither, and moving it to suit one costs the other the curvature times the squared
  move (Theorem 9, **proved**).
- **Draw fresh noise at every step, above all with few training points.** With the loss
  averaged over the noise, `noise²` is a floor under every direction and a small sample
  cannot blow the fit up (Theorem 10, **proved**). Fitted to one stored noisy copy of
  each point, a linear denoiser had a test loss 225 times higher at 40 points in 40
  dimensions than at 200 (**measured**).
- **Count weight decay as extra noise, for the linear part only.** There the two are the
  same dial (Theorem 14, **proved**). In a small tanh network weight decay did not act
  like more noise (the prediction **failed**, one seed), so do not tune one in place of
  the other.
- **At a high noise level, spend the model on the strong directions.** Dropping a
  direction costs `spread² / (spread + noise²)` (Theorem 15, **proved**), which is next
  to nothing for every direction whose spread is far below `noise²`.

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

Section 12 is the part of the denoiser that has no squiggles: one slope in each
direction, below 1 (Theorem 12). Everything about its training could be proved because
nothing in it turns. The subject of the squiggly line theorem, a line that gets near its
training points by getting steep, is the part that the linear denoiser cannot do
(Theorem 17 and its control), and it is the part of this page that could only be
measured.

## What is not shown

- Theorems 1, 2 and 5 are for points on a line. Theorem 3 and Theorems 4 and 7 (the scale
  law) hold in any number of dimensions. The matrix denoiser of Section 12 is proved for
  coordinates that are uncorrelated and noise of the same size in every direction; the
  formula `S (S + noise² I)⁻¹` in other coordinates is **recollected**.
- Theorem 2 is for two training points. With more points, lowering the noise is not a
  squeeze of one curve: each pair of neighbours has its own gap.
- Theorem 6 is about curves and their waves. The density of the noisy points being the
  heated density of the training points is proved on a line, not in several dimensions.
- Nothing is proved about a trained network that is not linear. Section 11 and the
  network halves of Section 12 are **measured** on small networks, one seed each, and two
  of the four predictions about networks in Section 12 failed. Why a trained network
  draws new points, and which ones, is the subject of the papers cited in Section 11 and
  is not derived here.
- That the sampler moves the points so that their density follows the heat equation
  backwards is **recollected**, not proved. The notebook checks only where the samples end.
- Three checks of the notebook of Section 12 **failed as they were written** (C3, C11 and
  C13). Each failed in a tolerance or in the wording of the check, and the captions under
  Theorem 8, the corollary of Theorem 2 and Theorem 10 say how. They are not counted as
  passed.
- Two rows of the table below are not settled by a proof for a network that is trained.
  Benign overfitting is **measured** only. Depth is settled for softmax units (one hidden
  layer is the ideal denoiser) and only **measured** for ReLU units. Normalisation was
  measured in one setting.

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
| Flat | ✅ proved, ❌ proved false | The squeeze of this model is the noise level (Theorem 2). ✅ Before training: a linear denoiser at a gain of zero has the loss `spread` at every noise level (Theorem 12). ❌ After training the error is not flat in the noise: the lowest loss of the linear denoiser, `spread × noise² / (spread + noise²)`, rises with the noise (Theorem 12). For two training points the least possible error at an input is the squared half gap minus the output squared, and at every input but the one half way a lower noise gives a strictly lower least error (Section 6). **Measured** for two points: the least error averaged over the noisy points is 0.069 at the noise 0.5 and 0.94 at the noise 4. |
| Warp | ✅ proved, ❌ proved false | ✅ For two training points and any target strictly between them, the ideal denoiser returns the target at the input `noise² / half_gap × artanh(target / half_gap)`, and that input is divided by the factor squared when the noise is divided by the factor (the corollary of Theorem 2). ❌ No target outside the region the training points span is ever returned (`ideal_denoiser_stays_inside_the_examples`), so no warp of the input fits one. For more than two points on a line the denoiser is continuous and keeps the order of its inputs (Theorem 3), so it takes every value between the lowest and the highest training point at some input; how small the warp is there was not studied. |
| Learns faster | proved | Theorem 13, for the linear denoiser: with more noise the fit is nearer to a start at zero and each step multiplies the gap by a smaller factor. Theorem 8: the number of steps is set by the factor. **Measured** for a network, one seed: 60 steps to within 10% of the ideal loss at the noise 0.25, and 20 at the noises 0.5, 1 and 2 (the prediction held; the loss was measured every 20 steps). |
| Double descent | 🟨 measured, ❌ proved false | ❌ Theorem 10: a gain fitted with the loss averaged over the noise costs at most `(sample_spread − spread)² / (spread + noise²)` extra on new points, so no small spread can blow the fit up. **Measured** (a linear denoiser in 40 dimensions, medians of 20 repeats): fitted on all kicks the test loss has no peak, and fitted on one stored kick per point it peaks at 40 training points, at 225 times its value at 200. One part of the prediction failed (the caption under Theorem 10). |
| Robustness | proved | Theorem 2: for two training points the smallest change of the input that changes the answer is divided by the square of the factor by which the noise falls. Theorem 3: the slope is at most half the width of the data over the noise, squared, and two points reach it. The fitted linear denoiser has a slope below 1 at every noise level (Theorem 12). |
| Spectral bias | proved | Theorem 13, for the linear denoiser: the direction with more spread is learned first, and noise brings the clocks of two directions nearer (`(strong + noise²) / (weak + noise²)` against `strong / weak`). **Measured** for a network: Section 11: after training, the network has the slope of the ideal denoiser where that is gentle (0.23 against 0.25 at the noise 2) and not where it is steep (3.8 against 100 at the noise 0.1). The order in which the slopes are learned was measured on five seeds and both predictions **failed**; the measure wandered too much to show an order. |
| Benign overfitting | measured | Section 11. A perfect fit is not benign here: the ideal denoiser copies its training set (Theorem 4, and all 2 000 samples within 0.05 of a training point). Trained networks did not reach that fit: with 8 points and three times the steps one of three did (91% of its samples within 0.05), and the loss on fresh points of the line was not lower for the longer training (**measured**, three seeds; the predictions of copying **failed**). |
| Depth separation | ❌ proved false | Theorem 17: a stack of linear layers is one gain. Theorem 3: on a line the ideal denoiser keeps the order of its inputs, so it has no turns for depth to buy. In any number of dimensions the ideal denoiser is one hidden softmax layer (`the_ideal_denoiser_in_any_number_of_dimensions_is_one_hidden_softmax_layer`). With ReLU units three layers had half the excess loss of one in 16 dimensions (**measured**, three seeds), which is about training and width and not about what can be represented. |
| Skip and norm | proved | Theorem 11: from a start at zero the trip is `noise² / (spread + noise²)` with a skip and `spread / (spread + noise²)` without, so the skip is the shorter trip exactly when `noise² < spread`. **Measured** for a network, one seed: after 200 steps the skip had the lower loss at the noise 0.1 and the higher at the noise 3 (the prediction held). Layer normalisation on a three-layer network in 16 dimensions lowered the excess loss to between 0.50 and 0.88 of it (**measured**, three seeds; the prediction of at most 1.5 either way **failed**). |
| Weight decay | ✅ proved, 🟥 refuted | ✅ Theorem 14, for the linear denoiser: the penalty `decay × gain²` gives the loss at the squared noise `noise² + decay`. 🟥 For a tanh network the prediction that weight decay acts like more noise failed: the noise of the ideal denoiser nearest to the network went from 0.478 to 0.459 as the decay rose from 0 to 0.03, where a rise was predicted (one seed). With five seeds and the decay on the last layer only it rose from 0.498 to 0.511, under the predicted 20%: **failed** as well. |
| Flat minima | proved | Theorem 16: with less noise the fit is flatter (the sharpness `2 × (spread + noise²)` is smaller) and farther from a start at zero. With the gain written as `scale × weight` the sharpness is multiplied by `scale²` and the steps are the same once the learning rate is divided by `scale²`, so only `learning_rate × sharpness` says something about the model. |
| Pruning | proved | Theorem 15: setting the gain of a direction to zero costs `spread² / (spread + noise²)`, at most `spread² / noise²`. |
| Forgetting | proved | Theorem 9: a gain moved from the best gain of one noise level to that of another costs the first level `(spread + noise²) × move²`, and one gain for two noise levels is the best gain at the root mean square of the two noises. |
| Edge of stability | proved | Theorem 8: gradient descent on the gain converges exactly when `learning_rate × sharpness < 2`, with `sharpness = 2 × (spread + noise²)`. |
| Same kernel | proved | Theorem 16: the gain written as `scale × weight`, trained with the learning rate divided by `scale²`, takes the same steps as the gain itself. The kernel is multiplied by `scale²`, and the learning rate times the kernel is unchanged. Two denoisers of different designs were not compared. |

## Run it yourself

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/heat_backwards.ipynb
```

[`heat_backwards.ipynb`](heat_backwards.ipynb) runs in about 80 seconds on a graphics card (it trains three small networks). It checks the proved
statements of Sections 4 to 10 and prints `[PASS]` for each. For each hypothesis it prints
whether the prediction held against the text in
[`PREDICTIONS-heat-backwards.md`](PREDICTIONS-heat-backwards.md), which was written before
the run. Every measured number of Sections 1 to 11 is in its stored output and in
[`heat_backwards_results.json`](heat_backwards_results.json).

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/linear_denoiser.ipynb
```

[`linear_denoiser.ipynb`](linear_denoiser.ipynb) runs in about 50 seconds on a graphics card (it trains fourteen small networks). It checks the
proved statements of Section 12 and the corollary of Theorem 2 in the sections C1 to C14,
eleven of which pass; C3, C11 and C13 fail as they were written, and the notebook prints
that. It prints whether each of the hypotheses P1 to P4 held against
[`PREDICTIONS-linear-denoiser.md`](PREDICTIONS-linear-denoiser.md) and
[`PREDICTIONS-linear-denoiser-followup.md`](PREDICTIONS-linear-denoiser-followup.md).
Its numbers are in [`linear_denoiser_results.json`](linear_denoiser_results.json). The three
failed checks, written again, are in
[`linear_denoiser_rewritten.ipynb`](linear_denoiser_rewritten.ipynb) (a few seconds on a processor). All three held on new draws (seed 1). The control of the rewritten C3 did
**not** fail (the wrong formula was off in 55.5% of the draws, where at least 90% was written), so C3 has no
working control.

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/matrix_denoiser.ipynb
```

[`matrix_denoiser.ipynb`](matrix_denoiser.ipynb) checks the theorems about the matrix denoiser on the processor in a few seconds. Its numbers are in [`matrix_denoiser_results.json`](matrix_denoiser_results.json).

The follow-ups are in [`heat_followups_decay_depth.ipynb`](heat_followups_decay_depth.ipynb),
[`heat_followups_points.ipynb`](heat_followups_points.ipynb),
[`heat_followups_copying.ipynb`](heat_followups_copying.ipynb),
[`heat_followups_copying_long.ipynb`](heat_followups_copying_long.ipynb) and
[`heat_followups_order.ipynb`](heat_followups_order.ipynb), each under five minutes on a
graphics card.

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
7. One direction of the data has the spread 4, and the noise level is 2. For the linear
   denoiser of Section 12, what are the best gain, the lowest loss and the sharpness? Up
   to which learning rate does gradient descent converge?
8. The penalty `4 × gain²` is added to the loss of question 7. What is the best gain now,
   and at which noise level would a denoiser without the penalty have it?
9. At the noise level 1, what does it cost to prune a direction of spread 0.01? Is a skip
   the shorter trip for a direction of spread 4 at that noise?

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
(Section 11, **measured**). (7) The best gain is `4 / (4 + 4) = 0.5`, the lowest loss is
`4 × 4 / 8 = 2`, and the sharpness is `2 × 8 = 16`. It converges for a learning rate
below `2 / 16 = 0.125` (Theorems 8 and 12). (8) `4 / (4 + 4 + 4) = 1/3`, the best gain at
the noise `√(4 + 4) = 2.83` (Theorem 14). (9) `0.01² / 1.01`, about 0.0001, where the
direction's whole spread is 0.01 (Theorem 15). Yes: `noise² = 1` is below the spread 4,
so the trip with a skip is `1 / 5` and without it `4 / 5` (Theorem 11).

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
- **Theorems 8 to 17 (Section 12).** A denoiser with one gain in each direction has the
  loss `(gain − 1)² × spread + gain² × noise²`. Its best gain is `spread / (spread +
  noise²)`, and a step of gradient descent multiplies the gap to it by `1 − learning_rate
  × 2 × (spread + noise²)`. So the noisiest level sets the largest stable learning rate,
  strong directions are learned first and noise evens their clocks, weight decay is more
  noise, a skip is the shorter trip exactly when `noise² < spread`, pruning a direction
  costs `spread² / (spread + noise²)`, and a change of the noise level costs the
  curvature times the squared move. For bell-shaped data this denoiser is the ideal one.
- **Networks against those theorems.** One seed, **measured**: a noisier task was learned
  in fewer steps and a skip helped at low noise and hurt at high noise, as predicted.
  Weight decay did not act like more noise, and one part of the prediction about double
  descent failed.
- **A trained network.** One small network and one seed, **measured**: it had the ideal slope down to a noise of half the half gap and a slope near 4 below that, where the ideal slope reaches 400, at a cost of 0.0002 in the loss. Its samples fell on the line between the training points, and the ideal denoiser's samples were training points. A prediction about a more squiggly line failed by a little (2.93 against 3).
- **What to do.** Think in the ratio of the gap to the noise. Compare a denoising loss
  with its floor. Expect the low-noise steps to need the steepest function, and expect a
  network that matches the ideal denoiser there to copy its data. Set the learning rate
  by the noisiest level, weight the skip by `spread / (spread + noise²)`, tell the
  denoiser the noise level, and draw fresh noise at every step.

## Our contributions

The theory of the ideal and the linear denoiser is known; what was made here is a reading in the words of the book, Lean proofs and small runs, some of whose predictions failed.

- **New link.** Lowering the noise of the ideal denoiser of two training points is the squeeze of the book by the factor squared, so it gets nearer and steeper together. **proved**.
- **Negative result.** The prediction that weight decay would make a trained tanh network act like the ideal denoiser of a higher noise failed: the matched noise went from 0.478 to 0.459 as the decay rose from 0 to 0.03. One seed. **failed**.
- **Negative result.** Two further predictions written before a run failed: samples of a network trained on `sin(12x)` were to lie at least 3 times as far from their line as for `sin(3x)` (2.93), and with fresh noise the test loss at 40 points was to be under 1.5 times the loss at 200 (6.2 times). **failed**.
- **Negative result.** Follow-up predictions written before a run failed: decay on the last layer alone moved the matched noise by 3% and not 20%, 1 024 training points did not give a network the line `sin(12x)` (vertical error 0.59 to 0.72), and a network on 8 points did not copy them in the median of three seeds. **failed**.
- **New proof in Lean.** The slope of the ideal denoiser in any number of dimensions is the weighted covariance over the noise squared, it is one hidden softmax layer, and the density of the noisy points is the heated density of the training points (`ideal_denoiser_in_any_number_of_dimensions_has_the_slope_of_the_weighted_covariance_over_noise_squared`, `heating_the_density_of_the_noisy_points_gives_the_density_at_more_noise`). The facts are known; the proofs were written for this book. **proved**.
- **New measurement.** A trained network of two training points had a slope of 3.8 half way between them at the noise 0.1, where the ideal denoiser has 100, at a mean squared gap from it of 0.00022 over noisy points. One seed. **measured**.
- **New proof in Lean.** The slope of the ideal denoiser is the spread over the noise squared, and gradient descent on a linear denoiser converges exactly when the learning rate times the sharpness is under 2; the proofs checked by Lean (`ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared`, `the_gain_converges_exactly_when_the_step_times_the_sharpness_is_under_two`) were written for this book. **proved**.
- **Known.** The optimal denoiser is the posterior mean and obeys Tweedie's formula (Robbins, 1956; Efron, 2011), and it memorises a finite data set at low noise.
- **Known.** The linear denoiser with one gain in each principal direction is the Wiener filter (Wiener, 1949), and the weighted skip follows Karras and others (2022).
- **Known.** Heat cannot be run backwards in a stable way, an ill posed problem in the sense of Hadamard.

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
- [@wiener1949extrapolation]
- [@karras2022elucidating]
- [@bishop1995training]
