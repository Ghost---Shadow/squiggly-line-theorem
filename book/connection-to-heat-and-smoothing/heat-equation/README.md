# Heat and the squiggly line

> **Why it matters.** Blur is the oldest way to lower slope. This note sets out, in plain English, what
> it does to a squiggly line.
>
> **Where it fits.** The note behind [Smoothing: what blurring a curve buys and what it
> costs](../heat/README.md), a tool page.

**Note, 23 Dec 2026:** the statements of this page were written before the Lean. They are now
checked in [`HeatEquation.lean`](../heat/HeatEquation.lean) and
[`HeatSandwich.lean`](../heat/HeatSandwich.lean), and each statement ends with a line "**Lean:**"
that names its theorems and says what they leave out. The page [Heat](../heat/README.md) goes
further, with [`HeatExact.lean`](../heat/HeatExact.lean).

Written on 2 Dec 2026, as step 1 ("Plain English") of section J of
[the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md). The items are under
"The heat equation (section J)" in [PROGRESS.md](../../../progress/PROGRESS.md).

**Status.** The five statements below are **proved** in Lean, except for the parts that a
"**Lean:**" line names. Every constant was also checked with numbers (under "The numbers").

## The setting

The heat equation on the line is `∂u/∂t = ∂²u/∂x²`, with `u(x, 0) = f(x)`. This page never needs
the equation itself. It needs only its solution formula, which here is the definition:

    heat_t f (x) = ∫ f(x - y) · p_t(y) dy,        p_t(y) = exp(-y² / (4t)) / √(4 π t)        (t > 0)

- **`t` is time**, in units of `x²`. `heat_0 f = f`.
- **The heat kernel `p_t`** is the bell curve of mean 0 and **variance `2t`** (spread `√(2t)`).
  In Mathlib it is `gaussianReal 0 v` with `v = 2t` (its density is `gaussianPDFReal 0 v`, which
  is `(√(2 π v))⁻¹ · exp(-y² / (2v))`, the same thing). So `heat_t f (x)` is the average of
  `f(x + Y)` for `Y` drawn from that bell curve (the bell curve is even, so `x - y` and `x + y`
  give the same average).
- **"Slope at most `S`"** means `S`-Lipschitz, as in the rest of the library (`LipschitzWith`):
  `|u(x) - u(x')| ≤ S · |x - x'|`. No derivative is used anywhere, so no differentiation under
  the integral is needed. A remark under statement 2 gives the derivative version.
- **Check that this is the heat equation** (recollected, textbook; checked numerically below for the
  wave): `p_t` solves `∂p/∂t = ∂²p/∂y²`, which is why the variance is `2t` and not `t`. With the
  other convention `∂u/∂t = ½ ∂²u/∂x²` the variance is `t`, and every `t` below becomes `t / 2`.

### Five facts about the kernel, used below

- **K1.** `p_t > 0`, `p_t(-y) = p_t(y)`, `∫ p_t = 1`, and `∫ y² p_t(y) dy = 2t`.
  (integral_gaussianPDFReal_eq_one, variance_id_gaussianReal.)
- **K2.** `p_t(0) = 1 / √(4 π t)`, and `p_t'(y) = -(y / 2t) · p_t(y)`, so `p_t` rises on `y < 0`
  and falls on `y > 0`.
- **K3. The mean distance.** `∫ |y| p_t(y) dy = √(4t / π)`.
  *Why.* The integrand is even, so it is `2 ∫_0^∞ y p_t(y) dy`. The function
  `-2t · p_t(y)` has derivative `y · p_t(y)` (by K2) and tends to 0 at infinity, so
  `∫_0^∞ y p_t = 2t · p_t(0) = 2t / √(4 π t) = √t / √π`. Twice that is `2√t / √π = √(4t / π)`.
- **K4. The total slope.** `∫ |p_t'(y)| dy = 2 p_t(0) = 1 / √(π t)`.
  *Why.* By K2, `|p_t'|` is `p_t'` on `y < 0` and `-p_t'` on `y > 0`. The first integrates to
  `p_t(0) - 0` and the second to `p_t(0) - 0`, by the fundamental theorem of calculus on a half
  line (`p_t` tends to 0 at infinity). `2 / √(4 π t) = 1 / √(π t)`.
- **K5. A shift of the kernel.** For every `h`, `∫ |p_t(z + h) - p_t(z)| dz ≤ |h| / √(π t)`.
  *Why.* Take `h ≥ 0` (the other sign is the same after `z ↦ -z`, because `p_t` is even).
  `p_t(z + h) - p_t(z) = ∫_0^h p_t'(z + s) ds`, so `|p_t(z + h) - p_t(z)| ≤ ∫_0^h |p_t'(z + s)| ds`.
  Integrate over `z` and swap the two integrals (Tonelli, the integrand is not negative):
  `∫ ∫_0^h |p_t'(z + s)| ds dz = ∫_0^h ∫ |p_t'(z + s)| dz ds = h · ∫ |p_t'| = h / √(π t)`, by K4
  and the invariance of the integral under a shift.

**Mathlib for K1 to K5** (the plan). `ProbabilityTheory.gaussianReal`, `gaussianPDFReal`,
gaussianPDFReal_def, gaussianPDFReal_pos, integral_gaussianPDFReal_eq_one,
integral_gaussianReal_eq_integral_smul (turns an average under `gaussianReal` into an integral
against the density), variance_id_gaussianReal (all in `Probability/Distributions/Gaussian/Real.lean`);
`integral_gaussian`, `integrable_rpow_mul_exp_neg_mul_sq` (`Analysis/SpecialFunctions/Gaussian/GaussianIntegral.lean`,
for integrability of `|y| p_t`); MeasureTheory.integral_comp_abs (`∫ f |x| = 2 ∫_{Ioi 0} f`);
MeasureTheory.integral_Ioi_of_hasDerivAt_of_tendsto and integral_Iic_of_hasDerivAt_of_tendsto
(fundamental theorem on a half line, `MeasureTheory/Integral/IntegralEqImproper.lean`);
MeasureTheory.integral_integral_swap or `lintegral_lintegral_swap` (Tonelli);
MeasureTheory.integral_sub_right_eq_self and `integral_add_right_eq_self` (shift invariance, used
in `Gaussian/Real.lean` itself). **Not in Mathlib** (searched `grep -rIl -i "heat equation|heat kernel"`
over `Mathlib/`, no hit): the heat kernel as a named object and any heat-equation statement. A short
`def` of `heat_t f` as the average under `gaussianReal 0 (2t)` is the whole of what the Lean side
needs. `Mathlib/Probability/BrownianMotion/` exists but is not needed.

---

## 1. A wave under heat

**Statement.** Let `A, k, φ` be real and `t > 0`. Then

    heat_t (x ↦ A sin(k x + φ)) = x ↦ A e^{-k² t} sin(k x + φ),

and this curve has slope at most `|A| · |k| e^{-k² t}`, which is at most

    |A| / √(2 e t)        whatever `k` is.

The bound is reached: at `k = 1 / √(2t)` the number `|k| e^{-k² t}` equals `1 / √(2 e t)`.
*Status: proved (the remark on infinite sums only as the Lean line says). The proposal's constant is right and sharp.*

**Why.**

1. *The wave stays a wave.* Write `sin(k(x - y) + φ) = sin(k x + φ) cos(k y) - cos(k x + φ) sin(k y)`.
   Integrate against `p_t`. The term with `sin(k y)` is the integral of an odd function against an
   even one, so it is 0. The term with `cos(k y)` is the average cosine under a bell curve of
   variance `2t`, which is `exp(-(2t) k² / 2) = e^{-k² t}`. This is the library's
   `average_cosine_under_a_bell_curve_is_a_bump` with `variance = 2t` and `gap = k`. So
   `heat_t(A sin(k · + φ))(x) = A e^{-k² t} sin(k x + φ)`.
2. *Its slope.* `|sin a - sin b| ≤ |a - b|`, so `|u(x) - u(x')| ≤ |A| e^{-k² t} |k| |x - x'|`.
3. *The constant.* Put `w = 2 k² t ≥ 0`. Then `|k| e^{-k² t} = √(w / 2t) · e^{-w/2}` and the claim
   `|k| e^{-k² t} ≤ 1 / √(2 e t)` is `√w e^{-w/2} ≤ e^{-1/2}`, that is (square both sides)
   `w e^{-w} ≤ e^{-1}`, that is `w ≤ e^{w - 1}`. That is `x + 1 ≤ e^x` at `x = w - 1`.
   Equality holds exactly at `w = 1`, i.e. `k² = 1 / (2t)`.

**Why this matters for the book.** `fourier_lift_stretches_at_most_by_its_frequency` says a wave
of frequency `k` stretches by `|k|` times its amplitude. Heat multiplies the stretch by `e^{-k² t}`,
which beats any growth in `k`: after any time `t > 0`, the stretch of every wave is at most
`1 / √(2 e t)` times its amplitude, however large its frequency. For a sum of waves
`Σ A_j sin(k_j x + φ_j)` with `Σ |A_j| < ∞`, heat can be done wave by wave (the sum and the integral
swap because the sum of sizes is finite), and the slope is at most `(Σ |A_j|) / √(2 e t)`. This
covers the fractal series of section I when its amplitudes are summable (`r < 1`).

**Mathlib needed** (the plan, written before the Lean). `average_cosine_under_a_bell_curve_is_a_bump` (in this repository,
[`RandomFourier.lean`](../../connection-to-the-shape-of-a-network/the-lift/RandomFourier.lean); itself from `charFun_gaussianReal` /
`integral_cexp_quadratic`); oddness of `sin(k y) p_t(y)` (`integral_comp_neg`-type lemmas or
MeasureTheory.integral_neg_eq_self; for a Gaussian measure also gaussianReal_map_neg);
`Real.abs_sin_sub_sin_le`; `Real.add_one_le_exp`; `LipschitzWith.of_dist_le_mul`. For the sum:
MeasureTheory.integral_tsum or hasSum_integral_of_summable_norm. No derivative is needed.

**Lean:** proved: `heat_keeps_a_wave_a_wave`, `heated_wave_has_slope_fading_with_frequency`,
`heated_wave_has_slope_at_most_one_over_root_two_e_time` and, for the sharpness,
`fading_slope_reaches_one_over_root_two_e_time`. For a sum of infinitely many waves,
`heat_keeps_a_summable_series_of_waves_a_series_of_faded_waves` is the wave by wave step, and
`heated_series_of_waves_has_a_slope_limit` gives the slope `(Σ |A_j|) / √(π t)`. The smaller
`(Σ |A_j|) / √(2 e t)` of the paragraph above is **argued**.

---

## 2. After time `t`, a curve bounded by `M` has slope at most `M / √(π t)`

**Statement.** Let `f : ℝ → ℝ` be measurable with `|f| ≤ M`. For every `t > 0`, `heat_t f` is
`M / √(π t)`-Lipschitz (and is bounded by `M`). The constant is sharp: it cannot be replaced by a
smaller one, even for a single `t`. *Status: proved, except the sharpness, which is argued. The proposal's constant is right.*

**Why.**

1. For `x, x'` put `h = x - x'`. By the definition,
   `u(x) - u(x') = ∫ f(x - y) p_t(y) dy - ∫ f(x' - y) p_t(y) dy`.
   Substitute `z = x' - y` in the integrals (a shift of the variable): each becomes an integral of
   `f(·)` against `p_t` shifted. The difference is
   `∫ f(z') [p_t(x - z') - p_t(x' - z')] dz'`.
2. `|f| ≤ M`, so `|u(x) - u(x')| ≤ M ∫ |p_t(x - z') - p_t(x' - z')| dz'`. With the variable
   `z = x' - z'` this integral is `∫ |p_t(z + h) - p_t(z)| dz`, at most `|h| / √(π t)` by K5.
3. So the Lipschitz constant is `M / √(π t)`.
4. *Sharpness.* Take `f = M · sign`. Then `heat_t f (x) = M · erf(x / √(4t))` and its slope at 0 is
   `M · (2/√π) · (1 / √(4t)) = M / √(π t)`. (The sign function is bounded by `M` and measurable;
   the formula is the integral of the bell curve up to `x`.)

**A remark: the derivative version.** The slope is `u'(x) = ∫ f(x - y) p_t'(y) dy` (differentiate
under the integral; a dominating function is `M · sup |p_t'|` on a neighbourhood, which is
integrable), so `|u'(x)| ≤ M ∫ |p_t'| = M / √(π t)` by K4. The Lipschitz proof above is shorter in
Lean because it avoids the differentiation. It also gives the exact form `|u(x) - u(x')| ≤ M ·
2 ∫_{-|h|/2}^{|h|/2} p_t`, which is also at most `2M` for every `h`, a bound the derivative
version does not give.

**What it says in book terms.** A bounded curve, however squiggly, is pushed by heat into one the
sandwich applies to (the chapter [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md)), with stretch `√(1 + (M / √(π t))²)`. It falls like `1 / √t`.

**Mathlib needed** (the plan, written before the Lean). The five kernel facts. For the shift of variable: `integral_sub_right_eq_self`,
`integral_sub_left_eq_self` or MeasureTheory.Measure.integral_comp_sub_right-style lemmas. For
step 2: MeasureTheory.norm_integral_le_of_norm_le (needs the integrable bound `M · |p_t(·+h) - p_t|`)
and `integral_mono`. For K5 via the fundamental theorem: intervalIntegral.integral_eq_sub_of_hasDerivAt
and `integral_integral_swap`. For the Lipschitz conclusion: `LipschitzWith.of_dist_le_mul`.
For the derivative remark only: hasDerivAt_integral_of_dominated_loc_of_deriv_le
(`Analysis/Calculus/ParametricIntegral.lean`), which one can avoid.

**Lean:** proved: `heated_curve_is_bounded_by_the_same_bound` and
`heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time`. The sharpness (step 4) and the
derivative version are not in Lean.

---

## 3. Heat moves a curve of slope `L` by at most `L √(4t / π)`

**Statement.** Let `f : ℝ → ℝ` be `L`-Lipschitz. For every `t > 0` and every `x`,

    |heat_t f (x) - f(x)| ≤ L · √(4 t / π).

Sharp: `f(x) = L |x|` at `x = 0` gives equality. Moreover `heat_t f` is itself `L`-Lipschitz.
*Status: proved. The proposal's constant is right.*

**Why.**

1. `f(x) = ∫ f(x) p_t(y) dy` since `∫ p_t = 1`. So
   `heat_t f (x) - f(x) = ∫ (f(x - y) - f(x)) p_t(y) dy`.
2. `|f(x - y) - f(x)| ≤ L |y|`, so the size is at most `L ∫ |y| p_t(y) dy = L √(4t / π)` by K3.
   (The integrals exist because `|f(x - y)| ≤ |f(x)| + L |y|` and `|y| p_t(y)` is integrable.)
3. Equality: `f = L |·|`, `x = 0`: `heat_t f (0) - f(0) = L ∫ |y| p_t = L √(4t / π)`.
4. The slope of the heated curve: `|u(x) - u(x')| ≤ ∫ |f(x - y) - f(x' - y)| p_t(y) dy ≤ L |x - x'|`.

**Reading.** The distance moved grows like `√t`, the slope bound of statement 2 falls like `1/√t`.
Their product is `(L √(4t/π)) · (M / √(π t)) = 2 M L / π`, free of `t` (statement 4).

**Mathlib needed** (the plan, written before the Lean). K1 and K3 (see above); `MeasureTheory.integral_sub`, `integral_const`
(`∫ f(x) p_t = f(x) · 1`, via integral_gaussianPDFReal_eq_one); `norm_integral_le_of_norm_le`
with the bound `L |y| p_t(y)`; `Integrable` of `|y| p_t(y)` from `integrable_rpow_mul_exp_neg_mul_sq`
(with `s = 1`; the absolute value is `integral_comp_abs`'s situation); `LipschitzWith.dist_le_mul`.

**Lean:** proved: `heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root`,
`heat_keeps_a_slope_limit` and, for the sharpness, `heat_moves_the_cone_by_exactly_that_much`.

---

## 4. The sandwich after heat, as a function of `t`, and the best `t`

This is the statement where the numbers corrected the proposal. The proposal reads: "the sandwich's
product of the two is about constant, and the best `t` is where they balance". The first half is
exact. The second half is true for one bound and false for the one that matters, so there are
three parts.

**Setting.** `f : ℝ → ℝ` is `L`-Lipschitz and `|f| ≤ M`. A data point is `(x₀, f(x₀))`, on the
curve. The model is `u_t = heat_t f`. Put

    S(t) = min(L, M / √(π t))        the slope bound of statements 2 and 3
    E(t) = min(L √(4t / π), 2M)      the vertical error bound: statement 3, and `|u_t - f| ≤ 2M` trivially

### 4a. The sandwich at time `t` (proved)

**Statement.** For every `t > 0`: the model `u_t` is `S(t)`-Lipschitz, its vertical error at the data
point is `e(t) = |u_t(x₀) - f(x₀)| ≤ E(t)`, and its distance `d_t` to the data point in the plane
(the nearest point of the graph) satisfies

    e(t) / √(1 + S(t)²)  ≤  d_t  ≤  e(t)  ≤  E(t).

**Why.** Statements 2 and 3 give the slope and the error. The two outer inequalities are the
library's sandwich for a model of slope limit `S(t)`:
`vertical_error_is_at_most_stretch_times_nearest_distance` ([`Sandwich.lean`](../../the-squiggly-line-theorem/slope/Sandwich.lean)) and
`nearest_distance_is_at_most_vertical_distance`. Nothing new is proved here: the point is that the
sandwich's two numbers, the slope limit `S(t)` and the vertical error, are both explicit in `t`.

**Lean:** proved: `toasted_sandwich`.

### 4b. The product is constant (proved)

**Statement.** For `t₀ ≤ t ≤ t₁`, with `t₀ = M² / (π L²)` and `t₁ = π M² / L²`,

    S(t) · E(t) = (M / √(π t)) · (L √(4t / π)) = 2 M L / π.

Outside that interval the product is smaller: `L · E(t) < 2ML/π` for `t < t₀` and
`2M · S(t) < 2ML/π` for `t > t₁`. So `S(t) · E(t) ≤ 2ML/π` for every `t`, with equality exactly
on `[t₀, t₁]`. Inside the interval the slope falls exactly like `1/√t` while the error rises
exactly like `√t`.

**Why.** The two `√t` cancel, and `(1/√π) · (2/√π) = 2/π`. The interval is where both minima take
their second argument: `M/√(πt) ≤ L` iff `t ≥ M²/(π L²) = t₀`, and `L √(4t/π) ≤ 2M` iff
`t ≤ π M² / L² = t₁`. (`t₁ / t₀ = π²`.)

**Lean:** proved: `slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi` and
`slope_times_error_after_heat_is_the_ceiling_exactly_between_two_times`.

### 4c. The best `t` for one wave is all or nothing (proved)

The proposal asks for "the best `t`". It needs an objective. The one used here has a meaning:
let the input be allowed to be wrong by up to `κ` (the horizontal tolerance, in units of `x`, so
`κ` is a length). The **robust error** of the model at the data point is the worst vertical error
over inputs within `κ` of `x₀`: `R(t) = sup_{|x - x₀| ≤ κ} |u_t(x) - f(x₀)|`. Because `u_t` has slope at
most `S`, the robust error is at most `e(t) + κ S(t)`. This is the squiggly line theorem's "a small
shift cashes it in" in numbers.

**Statement.** For one wave `f = A sin(k x + φ)` (so `M = |A|`, `L = |A k|`), the exact vertical
error at worst is `|A| (1 - e^{-k² t})` (reached where `|sin| = 1`) and the exact slope is
`|A k| e^{-k² t}`, so the robust bound is

    g(t) = |A| (1 - e^{-k² t}) + κ |A k| e^{-k² t},      g'(t) = |A| k² e^{-k² t} (1 - κ |k|).

So `g` is increasing for every `t` if `κ |k| < 1`, decreasing for every `t` if `κ |k| > 1`, and
constant if `κ |k| = 1`. The best `t` is **0** (leave the wave) when `κ |k| < 1` and **infinity**
(flatten it) when `κ |k| > 1`. There is no best time in between. The dividing wave is the one with
`|k| = 1 / κ`, whose half wave `π / |k|` is `π κ`.

**Why.** Differentiate: `d/dt (-e^{-k²t}) = k² e^{-k² t}` and `d/dt (κ|k| e^{-k²t}) = -κ |k|³ e^{-k²t}`;
add and factor. The sign of `1 - κ|k|` does not depend on `t`.

**Reading.** If the tolerance is shorter than the wavelength over `2π`, keep the wave: it is
worth its slope. If it is longer, the wave is within reach of the tolerance anyway: flatten it. It is
the book's "squeezed sine is covered within half a wave" read backwards.

### 4d. For a sum of waves the best `t` is in the middle (proved)

**Statement.** For `f = Σ_j A_j sin(k_j x + φ_j)` (finitely many waves), the robust bound is the
sum of the per-wave bounds, `g(t) = Σ_j g_j(t)`, with

    g'(t) = Σ_j |A_j| k_j² e^{-k_j² t} (1 - κ |k_j|).

Heat kills the highest waves first (`e^{-k²t}` is smallest for large `k`), and those are the waves
with `κ |k_j| > 1`, which have a negative term. So `g'(0) < 0` when the waves with `κ |k_j| > 1`
dominate `Σ |A_j| k_j² (1 - κ|k_j|)`, and `g' > 0` for large `t` when a wave with `κ |k_j| < 1` is
present. Then `g` has an interior minimum, at a root of `g'`. Its value is given by the formula,
and it is not a closed form in general.

**Why.** Each wave is exact by 4c and by statement 1 (the heated sum is the sum of the heated waves,
and the robust error is at most the sum of robust errors by the triangle inequality). The sign
argument is the intermediate value theorem on the continuous `g'`.

**An example, with the numbers.** `A = (1, 1)`, `k = (0.5, 5)`, `κ = 1`. Then `g(0) = 5.5`,
`g(∞) = 2`, and the minimum is `g(0.2701) = 1.5373`, at the root of `g'` (`g'(0) = -99.9`).
The measured robust error of the heated sum (random phases) is `2.32` at `t = 0`, `1.48` at
`t = 0.27`, `1.63` at `t = 3`, each at most the bound `5.5, 1.54, 1.76`.

**Lean:** proved as bounds: `heated_wave_is_within_the_two_part_bound`,
`wave_bound_rises_when_the_tolerance_is_short`, `wave_bound_falls_when_the_tolerance_is_long`,
`wave_bound_is_flat_when_the_tolerance_is_the_wavelength_over_two_pi` (4c), and
`heated_sum_of_waves_is_within_the_sum_of_the_bounds`,
`wave_sum_has_a_best_time_in_the_middle_when_it_falls_first` and
`two_waves_of_the_example_have_a_best_time_in_the_middle` (4d). What is best for the bound need not
be best for the true worst error: see `heated_wave_reaches_its_worst_error` and the page
[Heat](../heat/README.md).

### 4e. For the class "bounded by `M`, slope `L`", the proposal's balance is not a best `t` (proved, a correction)

**Statement.** With only `M` and `L` known, the robust bound is

    G(t) = E(t) + κ S(t) = min(L √(4t/π), 2M) + κ min(L, M / √(π t)).

(i) **The uncapped version has a balance point.** Without the minima, `G_u(t) = L √(4t/π) + κ M /
√(π t)` has its minimum at

    t* = κ M / (2 L),        G_u(t*) = √(8 κ M L / π),

and `G_u(t) ≥ √(8 κ M L / π)` for every `t > 0`. (This is the proposal's "where they balance",
with the unit of length `κ` it needed and did not have.)

(ii) **With the minima, the balance never beats both ends.** For every `t > 0`,

    G(t) ≥ min(κ L, 2M),

where `κ L = G(0)` is "do nothing" and `2M = G(∞)` is "flatten completely". So for this class
the bound has no interior optimum that is better than leaving the curve or flattening it.

**Why.**

(i) By the inequality of arithmetic and geometric means, `a + b ≥ 2 √(a b)` with `a = L √(4t/π)` and
`b = κ M / √(π t)`. Their product is `L · (2/√π) · κ M · (1/√π) = 2 κ M L / π`, free of `t`,
so `a + b ≥ 2 √(2 κ M L / π) = √(8 κ M L / π)`, with equality when `a = b`, i.e.
`L √t · 2 = κ M / √t`, i.e. `t = κ M / (2 L)`.

(ii) Write `a₀ = κ L` and `b₀ = 2M`. Four cases for `t`:
`t ≤ t₀` (slope branch `L`): `G ≥ κ L = a₀`. `t ≥ t₁` (error branch `2M`): `G ≥ 2M = b₀`. In the
middle `t₀ < t < t₁` both uncapped terms are present, and by (i) `G ≥ √(8κML/π) = √(4 a₀ b₀ / π) =
(2/√π) √(a₀ b₀) ≥ √(a₀ b₀) ≥ min(a₀, b₀)`.
(The middle case is empty-handed as a gain: `2/√π = 1.128` is only slightly above 1.)

**What this means.** The proposal's sentence "the best `t` is where they balance" is true of G_u,
and `t*` lies in the middle zone `[t₀, t₁]` exactly when `2M/(πL) ≤ κ ≤ 2πM/L`. But the bound `G`
that actually holds is never smaller there than `min(κ L, 2M)`. The gain from heat for a given
curve comes from its spectrum (4d), not from the class "bounded by `M`, slope `L`". The honest
statement of the product law is 4b.

**Lean:** proved: `uncapped_class_bound_is_at_least_its_floor`,
`uncapped_class_bound_reaches_its_floor_at_the_balance_time`,
`class_bound_is_never_below_the_better_end` and, for the two ends,
`class_bound_tends_to_do_nothing_as_time_goes_to_zero` and
`class_bound_tends_to_flatten_as_time_goes_to_infinity`.

---

## 5. Noise on the input is heat, beyond lines

**Setting.** Draw `ξ` from the bell curve of mean 0 and spread `σ` (variance `σ²`, `gaussianReal 0 σ²`).
Train on `f(x + ξ)` with label `y`: the model sees a noisy input. Put `t = σ² / 2`, so that
`2t = σ²`.

**Statement (squared error).** For every `f` with `f(x + ξ)` square-integrable (for instance `f`
Lipschitz) and every input `x` and label `y`,

    E_ξ [ (f(x + ξ) - y)² ] = (heat_t f (x) - y)² + V_t f (x),      t = σ² / 2,

where `V_t f (x) = Var_ξ [ f(x + ξ) ] ≥ 0` is the variance of the noisy output. In words: the noisy
loss is the loss of the **heated** curve plus a non-negative charge. If `f` is `L`-Lipschitz then

    0  ≤  V_t f (x)  ≤  L² σ²  =  2 t L².

For a line `f(x) = a x + b`, `heat_t f = f` and `V = a² σ²`, so the identity is the library's
`input_noise_is_a_charge_on_slope` (`noise_charge = noise_spread² · slope²`). Beyond lines the
heated curve differs from `f` (statement 3) and the charge is a variance, at most the line value
with the slope replaced by the Lipschitz constant. *Status: proved.*

**Statement (any convex loss).** For every loss `ℓ(·, y)` that is convex in the prediction, and
for which `f(x + ξ)` and `ℓ(f(x + ξ), y)` are integrable under the noise (Jensen's inequality needs
both averages to exist),

    E_ξ [ ℓ(f(x + ξ), y) ]  ≥  ℓ(heat_t f (x), y).

**Why.**

1. *Heat is the mean under noise.* `heat_t f (x) = ∫ f(x - y') p_t(y') dy' = E[f(x + ξ)]` when `ξ` has
   density `p_t`, which is the bell curve of variance `2t = σ²`. This is the definition, with the
   evenness of `p_t` for the sign.
2. *The identity.* For any square-integrable `X = f(x + ξ)` and constant `y`,
   `E (X - y)² = (E X - y)² + Var X` (expand around the mean; `variance_eq_sub` in Mathlib).
   Put `E X = heat_t f (x)`.
3. *The bound.* Let `ξ'` be an independent copy of `ξ`, and `X' = f(x + ξ')`. Then
   `Var X = ½ E (X - X')²` (for two independent draws with the same law: expand the square, the
   cross term is `2 (E X)²`). Now `|X - X'| ≤ L |ξ - ξ'|`, and `ξ - ξ'` has variance `2σ²`, so
   `Var X ≤ ½ L² · 2 σ² = L² σ²`. No Poincaré inequality is needed.
4. *Convex losses.* Jensen: the average of a convex function is at least the function of the
   average (ConvexOn.map_integral_le).

**Reading.** Training with input noise `σ` does two things at once. It fits the heated curve (the
squiggles of `f` of wavelength below about `σ` are gone from what the loss sees), and it pays a
charge `V ≤ L² σ²`, a charge on the slope exactly as for lines. This is the link between the
dropout-and-noise chapter (the chapter [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md)) and heat. It does **not** say that the trained network is
the heated curve: the charge `V` is not zero, and the minimiser of `(u - y)² + V` is not `u`.

**An example, with the numbers.** `f = sin(2x)`, `σ = 0.4` (`t = 0.08`, `L = 2`). At `x = -3`:
the mean of `f(x + ξ)` is `0.2034` (Monte Carlo, two million draws) against `e^{-k²t}·sin(kx) = 0.2029`
from statement 1; the variance is `0.3412` against the closed form `0.3415` and the bound
`L² σ² = 0.64`. The identity at `x = 0.7`, `y = 0.3`: noisy loss `0.29177`, heated loss plus variance
`0.29177`. A non-smooth `f = |x|` (`L = 1`) has `V = 0.058, 0.072, 0.157, 0.160` at
`x = 0, 0.2, 1, 3` against the bound `σ² = 0.16`, the bound being reached far from the kink (where
`f` is a line).

**Mathlib needed** (the plan, written before the Lean). `gaussianReal`, integral_gaussianReal_eq_integral_smul, gaussianReal_map_neg
(the sign); `ProbabilityTheory.variance_eq_sub`, `variance_sub_const`/`variance_add_const`;
IndepFun.variance_add or ProbabilityTheory.variance_def' (for `Var X = ½ E(X - X')²`, probably
a small lemma of its own over the product measure `gaussianReal.prod gaussianReal`, using
MeasureTheory.integral_prod); ConvexOn.map_integral_le
(`Analysis/Convex/Integral.lean`); variance_id_gaussianReal for `E(ξ - ξ')² = 2σ²`
(or gaussianReal_conv_gaussianReal, `Gaussian/Real.lean` line 640, for the law of the sum).
There is a bias-variance file in the repository, [`BiasVariance.lean`](../../connection-to-double-descent/noise-on-double-descent/BiasVariance.lean)
(`bias_variance`), which may give the identity of step 2 over a finite set of outcomes; the
integral version is a different statement.

**Lean:** proved: `input_noise_is_heat_plus_a_variance_charge`,
`noise_charge_is_at_most_slope_limit_squared_times_spread_squared`,
`noisy_loss_is_at_least_the_loss_of_the_heated_curve` and, for a line,
`input_noise_on_a_line_costs_slope_squared_times_spread_squared`.

---

## The numbers

Every constant was computed with `numpy` by quadrature of the kernel (grid of 2.4 million points on
`[-60, 60]`), the script in the scratchpad of the session. Nothing below is assumed.

| Claim | Computed | Formula |
|---|---|---|
| Kernel mass, variance, `t = 0.3` | `1.0`, `0.6` | `1`, `2t = 0.6` |
| `heat_t sin(1.7 x)` at `x = 0.4, 1.1`, `t = 0.3` | `0.264225`, `0.401541` | `e^{-k²t} sin(kx)` equal to 6 places |
| `u_t` against `u_xx` at `x = 0.4`, `t = 0.3` (finite differences) | `-0.763612`, `-0.763593` | the equation holds with variance `2t` |
| `max_k k e^{-k² t}`, `t = 0.01, 0.3, 1, 5` | `4.28882, 0.78303, 0.42888, 0.19180` | `1/√(2et)`: `4.28882, 0.78303, 0.42888, 0.19180`; at `k = 1/√(2t)` (`7.07106, 1.29099, 0.70710, 0.31623`) |
| `max_w w e^{-w}` | `0.367879` | `1/e = 0.367879` |
| `∫|p_t'|`, `t = 0.01, 0.3, 2` | `5.64190, 1.03006, 0.39894` | `1/√(πt)`: `5.64190, 1.03006, 0.39894` |
| `∫|p_t(z - h) - p_t(z)| dz`, `t = 0.3`, `h = 0.05, 0.5, 2, 10` | `0.05149, 0.50623, 1.60659, 2.0` | below `h/√(πt) = 0.0515, 0.5150, 2.0601, 10.30` |
| slope at 0 of `heat_t(sign)`, `t = 0.3` | `1.030065` | `1/√(πt) = 1.030065` (the bound is reached) |
| a random `±1` step curve (40 jumps), `t = 0.3`, largest slope | `0.5935` | below `1.0301` |
| `∫|y| p_t`, `t = 0.01, 0.3, 2` | `0.112838, 0.618039, 1.595769` | `√(4t/π)`: `0.112838, 0.618039, 1.595769` |
| `max|heat_t f - f|`, `t = 0.3`, `f = |x|` at 0 | `0.618039` | `1 · √(4t/π) = 0.618039` (reached) |
| the same, `f = 3 sin x` (`L = 3`) | `0.7772` | below `1.8541` |
| the same, a triangle wave with `L = 2` | `1.2265` | below `1.2361` (close to reached) |
| `S(t) · E(t)` for `M = 1, L = 3`, `t = 0.7` (middle zone) | `1.909859` | `2ML/π = 1.909859` |
| `sin(3x)`, `t = 0.05`: slope, vertical error | `1.9129`, `0.3624` | bounds `S = 2.5231`, `E = 0.7569` |
| uncapped G_u, `M = 1, L = 3, κ = 1`: grid best `t`, value | `0.1666671`, `2.763953` | `t* = κM/2L = 0.166667`, `√(8κML/π) = 2.763953` |
| `min_t G(t) / min(κL, 2M)` over 300 random `(M, L, κ)` | `1.0000018` (no case below 1) | `≥ 1`; heat beat both ends in 0 of 300 cases |
| `A = (1,1)`, `k = (0.5,5)`, `κ = 1`: best `t`, `g` there | `0.27009`, `1.53732` | root of `g'`; `g(0) = 5.5`, `g(∞) = 2` |
| noise, `f = sin 2x`, `σ = 0.4`, variance at `x = -3` | `0.3412` | closed form `0.3415`, bound `0.64` |
| noisy squared loss against `(u-y)² + Var` | `0.2917697` | `0.2917697` |
| `Var f(x+ξ) = ½E(X-X')²` for `f = sin 2x` at `0.7` | `0.118895` | `0.118893` |

**Which constants of the proposal changed.** None of the three is wrong or loose, and all three are
sharp (the bound is reached by some function): `1/√(2 e t)`, `M/√(π t)`, `L √(4t/π)`. What changes
is the claim about the best `t` (4b to 4e): the product of slope and distance is exactly
`2ML/π` and is free of `t`, but a "balance" of the two does not give a best `t` for the class
"bounded by `M`, slope `L`", because the true bound `min(κL, 2M)` is reached at the ends. Interior
best times come from the spectrum (4d). Section J of the proposal also says the kernel has "spread
`√(2t)`": this is right and is the variance `2t`, not `t`.

---

## How this meets the squiggly line

- **Heat pays the slope charge.** The squiggly line theorem charges for slope: a model of slope
  limit `S` has vertical error at most `√(1 + S²)` times the distance to the nearest point
  (the chapter [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md)). Statements 1 and 2 say heat turns any bounded curve, however squiggly, into one with
  an explicit slope limit that falls like `1/√t`. Statement 3 says what it costs in distance, and
  statement 4a puts the two in the sandwich at once.
- **Heat is the opposite of the squeeze.** The squeeze multiplies every frequency by `s` and
  leaves the one-point distribution alone; heat multiplies the wave of frequency `k` by `e^{-k² t}`.
  A squeezed sine is a wave with a larger `k`, so heat removes it the faster the more it is squeezed
  (statement 4c: a wave with `|k| > 1/κ` is flattened). That is the quantitative reason that
  "squeezing all the way" cannot be repaired by a smoother afterwards without losing the fit.
- **Training with noise is a bridge from the loss to heat.** Statement 5 is the same sentence as
  the chapter on noise (`σ² · slope²`) with the slope replaced by a variance.

## What is not shown

- **What is not in Lean:** the sharpness of `M / √(π t)`, the derivative version under statement 2,
  the sharper slope `(Σ |A_j|) / √(2 e t)` for infinitely many waves, and the five facts K1 to K5 as
  statements of their own. Each is **argued**. The numbers are checks of the formulas, not proofs.
- **No claim about networks.** Nothing here says that a trained network follows the heat equation.
  Statement 5 is about the average of the loss under input noise, which is a different object from
  gradient descent.
- **The best `t` is a best `t` of a bound,** not of the measured error. The notebook of section J
  (with its prediction written before the run) measures the real best `t`. By 4e, for the class
  "bounded by `M`, slope `L`" the bound has no interior optimum; for a given sum of waves it does
  (4d); for a general curve the interior optimum is an open question here.
- **The objective in 4c to 4e** (`κ`, the tolerance of the input) is a choice made on this page,
  with a meaning, but it is not the book's loss. For a different objective the best `t` differs.
- **Only the line.** Everything is for `ℝ → ℝ`. On `ℝⁿ` the kernel is a product of `n` bell
  curves, and the slope constant becomes `M / √(π t)` times a norm-dependent factor that was not
  worked out. Not claimed.
- **No sharp bound for `V` in statement 5.** `V ≤ L² σ²` is reached for lines and not shown to be
  close to the truth otherwise (the numbers above show `V` well below it near a kink).
- **The proof that heat solves `∂u/∂t = ∂²u/∂x²`** is recollected (textbook), not used, and checked only
  numerically for one wave.
- **Discrete heat.** The links to message passing (`depth_blurs_the_nodes`) and attention
  (`depth_merges_the_tokens_at_a_geometric_rate`) in the proposal are readings, not shown here.

## Our contributions

The estimates here are textbook facts about the heat kernel; the page corrects a claim of the book's own proposal.

- **Negative result.** The proposal's claim that the best smoothing time is where the slope term and the movement term balance does not hold for curves known only by a bound and a slope limit: the capped bound at any time is never below the better of no smoothing and full smoothing. **proved**.
- **Known.** The slope and movement estimates for the heat kernel (Gaussian smoothing).
- **Known.** Noise on the input as the loss of the smoothed model plus a variance term (Bishop, 1995), with Jensen's inequality for convex losses.
