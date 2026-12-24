# Formulas: from the settings you have to the settings you need

> **Why it matters.** A rule that names a number needs the formula behind it.
>
> **Where it fits.** The calculations behind the rules, read with [Rules of thumb: a checklist for a
> training run](../the-checklist/README.md).

> Most formulas in the checklist are one formula: something is multiplied by a factor at
> every repeat. The rest are a trade between slope and distance, or a balance between a term
> that falls and one that rises.

**Work in progress.** The book is still being written, and these formulas will change with
it. This copy is of 18 Dec 2026.

**For whom.** A reader of [the checklist](../the-checklist/README.md) who wants to compute one setting from
others, or to build a calculator. The rule labels (O1, R1, T4 and so on) are the rules of
the checklist, where the conditions and the pages to read are.

**In the repository:** the functions on this page are plain Python and run as written. A
page with sliders and a 3D picture, made from them, is
[`widget/index.html`](../widget/index.html). It needs a local server, because it loads its
formulas as a module:

```bash
python -m http.server 8000 --directory book/rules-of-thumb/widget   # then open http://localhost:8000
node book/rules-of-thumb/widget/formulas.test.mjs                   # the JavaScript against the by-hand numbers
```

The formulas of the checklist come in three shapes: a factor that is applied again and
again, a trade between slope and distance, and a balance between a term that falls and one
that rises. Most are the first. The model is the book's: linear in its weights, trained
from zero by gradient descent on half the sum of squared errors. For a real network read the
formulas as a guide to which setting trades against which.

**Symbols.**

| Symbol | Name in the code | Meaning |
|---|---|---|
| $\eta$ | `learning_rate` | the step size |
| $t$ | `step_count` | the number of steps |
| $\mu$ | `weight_decay` | the strength of the weight decay |
| $s_k$ | `strength` | the strength of pattern $k$: an eigenvalue of the kernel `features @ features.T` |
| $s_{\max}$ | `sharpness` | the largest strength |
| $a_k$ | `signal` | how much of the true labels lies along pattern $k$ |
| $\sigma^2$ | `noise_variance` | the variance of the noise on each label |
| $n$, $p$ | `point_count`, `parameter_count` | training points and parameters |
| $q$ | `keep_chance` | the chance that dropout keeps a feature |
| $m$ | `momentum` | the momentum |
| $B$ | `batch_size` | the batch size |

### One factor, solved for different unknowns

Most formulas in the checklist are one formula. Something is multiplied by a factor at every
repeat, so after the repeats what is left is the product of the factors:

$$\text{left} \;=\; \rho_1\,\rho_2\cdots\rho_n \qquad\text{and, with one factor,}\qquad \text{left} \;=\; \rho^{\,n}$$

For training, the "something" is the error along one pattern, the repeat is a step, and

$$\rho_k \;=\; 1-\eta\,(s_k+\mu)$$

This is the chapter [One factor, again and again](../../a-map/one-factor/README.md). Each rule below
is this formula solved for a different unknown.

| Solve for | Step | Result | Rule |
|---|---|---|---|
| is it stable? | need $\lvert\rho_k\rvert < 1$ for the strongest pattern | $\eta\,(s_{\max}+\mu) < 2$ | O1 |
| the best learning rate | make the two ends equally bad: $1-\eta s_{\min} = -(1-\eta s_{\max})$ | $\eta^{*} = \dfrac{2}{s_{\min}+s_{\max}}$, and then $\rho = \dfrac{s_{\max}-s_{\min}}{s_{\max}+s_{\min}}$ | O2 |
| the steps a pattern needs | set $\rho^{\,t} = 1/e$ | $t \approx \dfrac{1}{1-\rho} = \dfrac{1}{\eta\,s}$ | O10 |
| a schedule | the factors differ from step to step | $\text{left} = \prod_i (1-\eta_i s)$ | O3 |
| what weight decay leaves | run to the end with $\mu > 0$ | the share $\dfrac{\mu}{s+\mu}$ is never learned | R1, R2 |
| the decay that matches a step count | a pattern is half learned at $s \approx 1/(\eta t)$, and under decay at $s = \mu$ | $\mu = \dfrac{1}{\eta\,t}$ | R1 |
| dropout | it adds to $\mu$ | $\mu_{\text{dropout}} = c\,\dfrac{1-q}{q}$ for features of squared size $c$ | R3 |
| batch size | a batch $B$ times as large takes one step for $B$ | the same $\rho$ per example when $\eta \propto B$ | O4 |
| when to stop | the noise is learned by the same factor as the signal | learn the share $\dfrac{a^2}{a^2+\sigma^2}$, at $t^{*} = \dfrac{\ln(1+a^2/\sigma^2)}{-\ln\rho}$ | T2, T4 |
| where the peak is | the weakest $s_k$ is lowest at $p = n$, so its $\rho$ is nearest one | keep away from $p = n$ | S1 |

The first five are **proved**. The matching decay is **proved** one way: stopping after $t$
steps leaves no more of the error than that decay does. The dropout row is **proved** as a
penalty on the squared shares. The batch row holds up to a term of size $\eta^2$. The stop
step $t^{*}$ is arithmetic from proved statements and was checked with numbers.

**The same factor with other names.** Outside training the repeat is a layer, a time step, a
loop or a try. The formula does not change.

| Where | The factor $\rho$ | The repeat | What it gives | Rule |
|---|---|---|---|---|
| a signal through depth | the gain of a layer | a layer | dies below one, blows up above one | A1 |
| the slope of a network | the slope of a layer | a layer | the product of the layers' slopes | A11 |
| a folding stack | 2 squiggles for 1 | a layer | $2^{\text{layers}}$ squiggles | S9 |
| a memory behind a forget gate | the gate | a time step | $\text{gate}^{\,n}$ is kept | X9 |
| a loop that shrinks | $K$ | a pass | $K^{k}$ of the distance is left | A13, Q3 |
| tries with a checker | $1-r$, the chance one try fails | a try | all fail with chance $(1-r)^{k}$ | Q2 |
| attention with nothing else | the factor on the spread of the tokens | a layer | the tokens merge | X1 |
| two players stepping together | $1+\eta^2$, above one | a step | they spiral outward | G2 |

**One number to remember: the reach.** For a factor a little below one,

$$\text{reach} \;=\; \frac{1}{1-\rho}$$

is both the number of repeats before what is left falls to about a third (to $1/e$), and
the sum $1+\rho+\rho^2+\cdots$. It is the clock $1/(\eta s)$ of a pattern, the number of steps
a gate of $1-1/n$ remembers, the $1/r$ tries a checker needs on average, and the
$1/(1-L)$ in the error of a distilled step (rule F5).

The clock of a pattern holds for a model linear in its weights trained on the full batch. With
mini-batches or a tanh network the share left mostly fell outside the two bounds behind it
(**measured**, rule O10).

```python
import math

def get_what_is_left(factor, repeat_count):
    return factor ** repeat_count

def get_repeats_needed(factor, left_allowed):
    return math.log(left_allowed) / math.log(factor)

def get_factor_needed(repeat_count, left_allowed):
    return left_allowed ** (1 / repeat_count)

def get_reach(factor):
    return 1 / (1 - factor)

def get_training_factor(strength, learning_rate, weight_decay=0.0):
    return 1 - learning_rate * (strength + weight_decay)
```

### The two other shapes

The formulas that are not a factor are one of two other shapes.

**A trade: change is at most slope times move.** This is the squiggly line's own shape.
Squeezing a curve by $c$ multiplies its slope by $c$ and divides its distance to the data
by $c$.

$$\text{change} \;\le\; \text{slope}\times\text{move}$$

| Where | Slope | Move | Rule |
|---|---|---|---|
| the error at a new input | the slope of the truth | the distance to the nearest example | D1 |
| the units of one layer | the slope limit | the error allowed: units $= 4 \times \text{slope limit} / \text{tolerance}$ | S9 |
| an adversarial example | the slope across the data | distance $\approx$ vertical error $/$ slope | A11 |
| forgetting | the size of the old features | the travel of the new task | F1 |
| rounding the weights | the size of the features | the length of the rounding | F6 |
| dropping tokens | how far apart the values are | the weight dropped | X5 |

**A balance: one term falls and one rises.** The best setting is where the next bit of the
falling term is worth as much as the rising term it lets in.

| Where | Falls | Rises | Best at | Rule |
|---|---|---|---|---|
| the share learned of a pattern | signal still missing, $(1-f)^2a^2$ | noise let in, $f^2\sigma^2$ | $f = \dfrac{a^2}{a^2+\sigma^2}$ | T4 |
| a compute budget | the model term $A/N$ | the data term $B/D$ | $A/N = B/D$ | S3 |
| a small model against a large one | the clean error | noise times amplification | the crossing level $\sigma^2_{\text{cross}}$ | S4 |
| the size under the peak | the unexplained part, $1/p^{b}$ | the noise let in per feature | $p \approx \dfrac{b}{b+1}\,n$ | S5 |
| the regulariser | variance | bias | a floor between the signal's strength and the noise's | R2 |

### One function with every setting in it

The factor and the balance together give one calculation for a training run. Along each
pattern, the share of the label that has been learned is

$$f_k \;=\; \frac{s_k}{s_k+\mu}\,\bigl(1-\rho_k^{\,t}\bigr),\qquad \rho_k = 1-\eta\,(s_k+\mu)$$

and the expected error against the true labels, at the training inputs, is

$$\text{expected error} \;=\; \sum_k \Bigl[(1-f_k)^2\,a_k^2 \;+\; f_k^2\,\sigma^2\Bigr]$$

**How far to trust it.** The factor, the share $s/(s+\mu)$ that weight decay leaves, and the
error along a pattern are each **proved** in Lean. So is the one share with weight decay and a
step count together, for training that starts where the decay pulls towards
([`DecayShare.lean`](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/DecayShare.lean)):

```lean
theorem gradient_descent_with_weight_decay_learns_a_known_share_of_a_pattern
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (start_weights : Weights) (learning_rate : ℝ)
    {kernel_strength decay_strength : ℝ}
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_weights :=
      (TAKE_DECAY_STEP predict labels learning_rate decay_strength
        start_weights)^[step_count] start_weights
    let factor := 1 - learning_rate * (kernel_strength + decay_strength)
    let share_learned :=
      kernel_strength / (kernel_strength + decay_strength)
        * (1 - factor ^ step_count)
    let start_residual := GET_RESIDUAL linear_predict labels start_weights
    GET_RESIDUAL linear_predict labels trained_weights
      = (1 - share_learned) • start_residual := by
```

It holds because every step moves the weights along one direction, and the coefficient on that
direction is multiplied by $\rho$ and has the learning rate added. It was also checked with
numbers: on a model of 12 points and 30 features the share agreed with training to 14 digits,
and the error agreed with the mean of 4000 noisy runs (2.568 against 2.566 ± 0.005).

The momentum edge with weight decay in it is **proved** too, for momentum from 0 up to but not
including 1. Training with both is the resting point plus a gap, and the gap obeys plain
momentum at strength $s+\mu$:

```lean
theorem momentum_with_weight_decay_is_momentum_on_the_raised_strength
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (start_weights : Weights) (learning_rate momentum : ℝ)
    {kernel_strength decay_strength : ℝ}
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained_state :=
      (TAKE_DECAY_MOMENTUM_STEP predict labels learning_rate momentum
        decay_strength start_weights)^[step_count]
          (start_weights, start_weights)
    let raised_strength := kernel_strength + decay_strength
    let start_gap := -raised_strength⁻¹
    let gap :=
      (TAKE_MOMENTUM_STEP learning_rate momentum raised_strength)^[step_count]
        (start_gap, start_gap)
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let pull :=
      adjoint predict (GET_RESIDUAL linear_predict labels start_weights)
    trained_state = (ridge_fit + gap.1 • pull, ridge_fit + gap.2 • pull) := by
```

and started at rest that gap dies out exactly under the edge, $\eta\,(s+\mu) < 2\,(1+m)$:

```lean
theorem momentum_from_rest_dies_out_exactly_under_the_edge
    {learning_rate momentum strength start_error : ℝ}
    (the_momentum_is_not_negative : 0 ≤ momentum)
    (the_momentum_is_under_one : momentum < 1)
    (the_step_is_positive : 0 < learning_rate * strength)
    (there_is_an_error : start_error ≠ 0) :
    let state_after := fun step_count : ℕ =>
      (TAKE_MOMENTUM_STEP learning_rate momentum strength)^[step_count]
        (start_error, start_error)
    Tendsto state_after atTop (𝓝 (0, 0))
      ↔ learning_rate * strength < 2 * (1 + momentum) := by
```

At the edge and over it one of the two roots is at most $-1$. Under it the roots are inside
$(-1, 1)$, or an energy shrinks by $m$ at every step. Adam and depth are not in any of this,
and batch size enters only as a rescaled learning rate.

The function below takes every setting and returns every derived one. It is written to be
the back end of a widget: the arguments are the sliders, and the dictionary is what is
shown.

```python
import torch

def get_strengths(features):
    """One strength per pattern. features: (point_count, parameter_count)."""
    kernel = features @ features.T
    return torch.linalg.eigvalsh(kernel)

def get_training_report(strength, signal, noise_variance, learning_rate, step_count,
                        weight_decay=0.0, momentum=0.0, keep_chance=1.0, feature_size=1.0,
                        batch_size=1, reference_batch_size=1, longest_run=100_000):
    """strength, signal: one number per pattern (tensors of the same length)."""
    # the settings that only change the two numbers of the factor
    learning_rate = learning_rate * batch_size / reference_batch_size            # rule O4
    weight_decay = weight_decay + feature_size * (1 - keep_chance) / keep_chance  # rule R3

    raised = strength + weight_decay
    factor = 1 - learning_rate * raised

    def get_error_after(steps):
        share = strength / raised * (1 - factor ** steps)
        return ((1 - share) ** 2 * signal ** 2 + share ** 2 * noise_variance).sum(-1)

    steps = torch.arange(longest_run).unsqueeze(1)
    error_curve = get_error_after(steps)
    share_learned = strength / raised * (1 - factor ** step_count)
    return {
        "factor of each pattern": factor,
        "stable": bool(learning_rate * raised.max() < 2 * (1 + momentum)),             # O1
        "largest learning rate": 2 * (1 + momentum) / raised.max(),                    # O1
        "best learning rate": 2 / (raised.min() + raised.max()),                       # O2
        "factor at the best learning rate": (raised.max() - raised.min()) / (raised.max() + raised.min()),
        "steps each pattern needs": 1 / (learning_rate * raised),                      # O10
        "share learned of each pattern": share_learned,
        "best share of each pattern": signal ** 2 / (signal ** 2 + noise_variance),    # T4
        "expected error now": get_error_after(step_count),
        "expected error if never stopped": get_error_after(float("inf")) if bool((factor.abs() < 1).all()) else float("inf"),
        "best step to stop at": int(error_curve.argmin()),                             # T3
        "expected error at the best step": error_curve.min(),
        "weight decay that matches this step count": 1 / (learning_rate * step_count), # R1
        "patterns below the floor": int((strength < weight_decay + 1 / (learning_rate * step_count)).sum()),
    }
```

**Read:** [One factor, again and again](../../a-map/one-factor/README.md), [weight decay, early stopping and spare parameters](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md), [when to stop training](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [Double descent](../../connection-to-double-descent/double-descent/README.md)

### From one setting to another

Each row takes settings you have and gives a setting you need. The rule beside it has the
conditions and the page.

| You have | You get | Formula | Label | Rule |
|---|---|---|---|---|
| sharpness, momentum | the largest learning rate | $\eta_{\max} = \dfrac{2\,(1+m)}{s_{\max}}$ | proved | O1 |
| weakest and strongest strength | the best single learning rate, and its factor per step | $\eta^{*} = \dfrac{2}{s_{\min}+s_{\max}}$, factor $\dfrac{s_{\max}-s_{\min}}{s_{\max}+s_{\min}}$ | proved | O2 |
| learning rate, a pattern's strength | the steps that pattern needs | $t \approx \dfrac{1}{\eta\,s}$; share left $(1-\eta s)^{t}$ | proved | O10 |
| learning rate, step count | the weight decay that cuts no harder | $\mu = \dfrac{1}{\eta\,t}$ | proved, one-sided | R1 |
| keep chance, the shares of the features | the penalty dropout adds | $\dfrac{1-q}{q}\,\sum_j \text{share}_j^{\,2}$ | proved | R3 |
| a learning rate that works at one batch size | the learning rate at another | $\eta_2 = \eta_1\,\dfrac{B_2}{B_1}$, while $\eta_2 < \eta_{\max}$ | proved up to $\eta^2$ | O4 |
| a budget $C = N \times D$, loss $A/N + B/D$ | parameters $N$ and data $D$ | $N = \sqrt{C\,A/B}$, $D = \sqrt{C\,B/A}$, loss above the floor $2\sqrt{AB/C}$ | proved for that loss | S3 |
| clean error and amplification of a small and a large model | the noise level above which the small one wins | $\sigma^2_{\text{cross}} = \dfrac{\text{clean}_{\text{small}}-\text{clean}_{\text{large}}}{\text{amp}_{\text{large}}-\text{amp}_{\text{small}}}$ | proved | S4 |
| training points, how fast the unexplained part falls ($1/p^{b}$) | the best size under the peak | $p \approx \dfrac{b}{b+1}\,n$ | proved in a stated model, measured for waves | S5 |
| signal and noise along a pattern | the best share to learn | $f^{*} = \dfrac{a^2}{a^2+\sigma^2}$ | proved | T4 |
| the same, with learning rate and strength | the best step to stop at | $t^{*} = \dfrac{\ln\!\left(1+a^2/\sigma^2\right)}{-\ln(1-\eta s)}$; the noise-level rule stops at $t^{*}/2$ | proved; $t^{*}$ is arithmetic from it, checked | T2 |
| height of the peak, clean height, amplification | the noise variance | $\sigma^2 = \dfrac{\text{height}-\text{clean}}{\text{amplification}}$ | proved; within a factor of about 30 from one data set | N1 |
| distance to the fit, learning rate, clipping limit | the fewest steps with clipping | $t \ge \dfrac{\text{gap}}{\eta \times \text{limit}}$; for Adam with no memory $t = \dfrac{\lvert\text{gap}\rvert}{\eta}$ | proved | O7, O6 |
| slope of the truth, error allowed | the spacing of the data | $\text{spacing} \le \dfrac{\text{tolerance}}{\text{slope}}$ | proved | D1 |
| slope limit, error allowed (one input, unit interval) | units of one ReLU layer | $\text{units} = \dfrac{4 \times \text{slope limit}}{\text{tolerance}}$ | proved | S9 |
| squiggles needed | layers of a folding stack | $\text{layers} = \log_2(\text{squiggles})$ | proved for the tent stack | S9 |
| steps to remember | how near one the forget gate must be | $1-\text{gate} \le \dfrac{1}{n_{\text{steps}}}$ | proved for one gate | X9 |
| copies of a token | what is added to its score | $\ln(\text{copies})$ | proved in a simplified model | X8 |
| chance $r$ that one try is right, chance $\delta$ of failure allowed | tries with a checker | $k \ge \dfrac{\ln \delta}{\ln(1-r)}$ | proved | Q2 |
| the same, with a vote in place of a checker ($r > 1/2$) | samples to vote over | $k \ge \dfrac{\ln(1/\delta)}{2\,(r-1/2)^2}$ | recollected | Q1 |
| factor $K < 1$ a loop takes off the distance, first distance $d_0$ | loops for a tolerance | $k \ge \dfrac{\ln(\text{tolerance}/d_0)}{\ln K}$ | proved | Q3 |
| features multiplied by $c$, a learning rate and weight decay that work | the learning rate and weight decay that take the same steps | $\eta_2 = \dfrac{\eta_1}{c^2}$, $\mu_2 = c^2\,\mu_1$ | proved for one trained layer | O13 |
| strongest strength and weight decay of a linear probe | the largest learning rate | $\eta_{\max} = \dfrac{1}{s_{\max}+\mu}$ | proved | F10 |
| learning rate, strength and decay of a direction of a readout, the share of its gap that may be left | the steps it needs | $t = \dfrac{\ln(\text{share left})}{\ln\lvert 1-2\,\eta\,(s+\mu)\rvert}$, with the loss written as $s \times \text{gap}^2$ | proved | O10 |
| what is left of each feature on the training points | the amplification of the noise | $\sum_j \dfrac{1}{\lVert \text{left}_j \rVert^2}$ | proved for a readout under the threshold | N1 |
| heights of orthonormal features, the errors of their weights | the error on inputs never seen | $\sum_j (\text{height}_j \times \text{weight error}_j)^2$ | proved | F10 |
| strength and decay of a weight of a readout, the step of a rounding grid | the most that rounding adds to the loss | $(s+\mu)\,\dfrac{q^2}{4}$ for each weight | proved | F6 |
| noise in the labels, the size of a target weight | the weight decay with the least expected error | $\mu^{*} = \dfrac{\sigma^2}{a^2}$, whatever the strength | proved | R2 |
| training residual energy of a model under the threshold, points $n$, features $p$ | the noise variance | $\hat\sigma^2 = \dfrac{\text{residual energy}}{n-p}$ | recollected, measured | T2 |
| noise in the labels, a floor (weight decay) | the most noise a direction lets into its weight | $\dfrac{\sigma}{2\sqrt{\text{floor}}}$ | proved | F10 |
| period $n$ of a whole-number input, reach, slope limit | the frequency at which the bound on the distance is least | $f = \sqrt{\dfrac{2\,n \times \text{reach}}{\text{slope limit}}}$, with no factor shared with $n$ | proved for the bound; past it the distance was level (measured) | D8 |

```python
import math

def get_largest_learning_rate(sharpness, momentum=0.0):
    return 2 * (1 + momentum) / sharpness

def get_best_learning_rate(weakest_strength, strongest_strength):
    learning_rate = 2 / (weakest_strength + strongest_strength)
    factor_per_step = (strongest_strength - weakest_strength) / (strongest_strength + weakest_strength)
    return learning_rate, factor_per_step

def get_matching_weight_decay(learning_rate, step_count):
    return 1 / (learning_rate * step_count)

def get_dropout_penalty(keep_chance, shares):          # shares: feature times weight, one per feature
    mask_variance = (1 - keep_chance) / keep_chance
    return mask_variance * (shares ** 2).sum()

def get_learning_rate_for_batch(learning_rate, batch_size, new_batch_size, sharpness):
    scaled = learning_rate * new_batch_size / batch_size
    return min(scaled, get_largest_learning_rate(sharpness))   # the rule stops at the edge

def get_balanced_split(budget, model_constant, data_constant):
    parameter_count = math.sqrt(budget * model_constant / data_constant)
    data_count = math.sqrt(budget * data_constant / model_constant)
    return parameter_count, data_count

def get_crossing_noise_level(small_clean, small_amplification, large_clean, large_amplification):
    return (small_clean - large_clean) / (large_amplification - small_amplification)

def get_best_size_under_the_peak(point_count, decay_power):
    return decay_power / (decay_power + 1) * point_count

def get_best_stopping_step(signal, noise_variance, learning_rate, strength):
    best_share = signal ** 2 / (signal ** 2 + noise_variance)
    best_step = math.log(1 + signal ** 2 / noise_variance) / -math.log(1 - learning_rate * strength)
    return best_share, best_step                        # the noise-level rule stops at best_step / 2

def get_noise_variance_from_the_peak(height, clean_height, amplification):
    return (height - clean_height) / amplification

def get_forget_gate_for(step_count):
    return 1 - 1 / step_count

def get_tries_with_a_checker(chance_right, failure_allowed):
    return math.ceil(math.log(failure_allowed) / math.log(1 - chance_right))

def get_loops_for(tolerance, first_distance, shrink_factor):
    return math.ceil(math.log(tolerance / first_distance) / math.log(shrink_factor))

def get_settings_after_rescaling_features(learning_rate, weight_decay, scale):
    return learning_rate / scale ** 2, weight_decay * scale ** 2   # the same steps as before

def get_largest_probe_learning_rate(strongest_strength, weight_decay=0.0):
    return 1 / (strongest_strength + weight_decay)          # sharpness is 2 * (strength + decay)

def get_steps_for_a_readout_direction(learning_rate, strength, weight_decay, share_left):
    factor = abs(1 - 2 * learning_rate * (strength + weight_decay))
    return math.log(share_left) / math.log(factor)          # loss written as strength * gap ** 2

def get_rounding_cost(strength, weight_decay, grid_step):
    return (strength + weight_decay) * grid_step ** 2 / 4   # for each weight, at most

def get_best_weight_decay(noise_variance, target_weight):
    return noise_variance / target_weight ** 2              # the strength does not enter

def get_noise_variance_from_the_residual(residual_energy, point_count, feature_count):
    return residual_energy / (point_count - feature_count)  # for a model under the threshold

def get_noise_cap_of_a_floor(noise, floor):
    return noise / (2 * math.sqrt(floor))                   # largest at strength equal to the floor

def get_frequency_with_the_least_bound(period, reach, slope_limit):
    frequency = round(math.sqrt(2 * period * reach / slope_limit))
    while math.gcd(frequency, period) != 1:                 # share no factor with the period
        frequency += 1
    return frequency
```

**By hand.** Signal 0.4 and noise variance 0.04 along a pattern of strength 2, with
learning rate 0.01. The best share is $0.16/0.20 = 0.8$. The best step is
$\ln 5 / (-\ln 0.98) = 79.7$, and a search over the steps gives step 80. The noise-level
rule stops at step 40. The matching weight decay for 80 steps is $1/(0.01 \times 80) = 1.25$.
