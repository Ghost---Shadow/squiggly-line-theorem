> ⚠️ **Disclaimer.** Although the proofs themselves are machine-checked by Lean, what is being proved is subject to human/LLM mistakes. [Read the full disclaimer](DISCLAIMER.md).

# The Squiggly Line Theorem (Early Access)

<!-- progress-bar:start -->
`██████████░░░░░░░░░░` **50% done** · **ETA 2027-03-20** ([what this counts](PROGRESS.md), [burn-down](PROGRESS.md#burn-down))
<!-- progress-bar:end -->

**A squigglier curve passes closer to the data. It is steeper by the same
factor. And the loss at the start cannot tell the difference.** What the
nearness buys is a short distance to move, not a head start.

![The same 16 points beside a smooth curve and a squiggly curve. The lines to the nearest point of the curve get much shorter on the squiggly curve. The vertical lines do not.](book/the-squiggly-line-theorem/two-distances/readme_two_distances.png)

This repository holds an idea about why large neural networks learn
fast, the experiments that tested it, and a machine-checked proof of what
turned out to be true.

**New to the proofs? Start with the book.**
[A Guided Tour of the Proofs](book/README.md) goes through them chapter by
chapter, in the order of the ideas, for a reader who knows Python and
school mathematics and no Lean. You can also
[read it on the web](https://ghost---shadow.github.io/squiggly-line-theorem/).
A PDF is attached to every
[release](https://github.com/Ghost---Shadow/squiggly-line-theorem/releases/latest).

**What it connects to.** The tools behind the theorem also give short,
machine-checked statements about well-known puzzles of deep learning:
[double descent](book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md),
[lottery tickets](book/connection-to-generalisation-and-robustness/lottery-ticket/README.md),
[adversarial examples and the dimpled manifold](book/connection-to-generalisation-and-robustness/dimpled-manifold/README.md),
[benign overfitting](book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md),
[spectral bias, early stopping and grokking](book/fundamentals-strong-directions-first/spectral-bias/README.md),
[the edge of stability](book/connection-to-how-training-works/edge-of-stability/README.md),
[flat minima](book/connection-to-regularisation-losses-and-games/flat-minima/README.md),
[catastrophic forgetting](book/connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md),
[mode connectivity](book/connection-to-the-shape-of-a-network/mode-connectivity/README.md),
[neural collapse](book/connection-to-the-shape-of-a-network/neural-collapse/README.md),
[the information bottleneck](book/connection-to-the-shape-of-a-network/information-bottleneck/README.md),
[the platonic representation hypothesis](book/connection-to-similarity-and-counting/same-kernel-early-access/README.md),
[depth separation](book/fundamentals-depth-against-width/depth-against-width/README.md),
[universal approximation](book/fundamentals-depth-against-width/depth-against-width/README.md),
[vanishing and exploding gradients](book/fundamentals-signals-through-depth/signals-through-depth/README.md),
[skip connections and normalisation](book/fundamentals-skips-and-normalisation/skip-and-norm/README.md),
[weight decay](book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md),
[bias and variance](book/fundamentals-bias-and-variance/bias-variance/README.md),
[the linear scaling rule for batch size](book/fundamentals-batches-small-steps-and-budgets/batch-size/README.md),
[storage capacity](book/connection-to-the-shape-of-a-network/capacity/README.md),
[compression and code length](book/connection-to-the-shape-of-a-network/code-length/README.md),
[the Chinchilla scaling rule](book/fundamentals-batches-small-steps-and-budgets/compute-budget/README.md),
[softmax and cross-entropy](book/fundamentals-classification/cross-entropy/README.md),
[the GAN game](book/connection-to-regularisation-losses-and-games/gan-game/README.md),
[dropout](book/fundamentals-dropout-noise-and-other-regularisers/dropout/README.md),
[attention and in-context learning](book/fundamentals-attention/attention-one-step-of-training/README.md),
[looped transformers](book/connection-to-transformers/looped-transformers/README.md) and
[test-time compute](book/connection-to-transformers/test-time-compute/README.md),
[signed distance functions](book/connection-to-the-shape-of-a-network/signed-distance/README.md),
[the kernel trick](book/connection-to-the-shape-of-a-network/kernel-trick/README.md),
[Fourier features and position signals](book/connection-to-the-shape-of-a-network/fourier-lift/README.md),
[position embeddings](book/connection-to-the-shape-of-a-network/position-embeddings/README.md),
[convolution](book/fundamentals-convolution/convolution-stride-and-upsampling/README.md),
[nearest neighbours, k-means and contrastive learning](book/connection-to-similarity-and-counting/nearness-in-use/README.md),
[graph networks, diffusion schedules and guidance](book/connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md),
[why image models miscount](book/connection-to-similarity-and-counting/counting-six-fingers/README.md),
[radial basis functions](book/connection-to-the-shape-of-a-network/radial-basis/README.md),
[the perceptron, XOR and no free lunch](book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md),
[adversarial examples and temperature](book/connection-to-the-shape-of-a-network/network-slope/README.md),
[ensembles and diffusion](book/connection-to-ensembles-and-diffusion/averaging/README.md),
[normalisation](book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md),
[Adam, clipping and low-rank training](book/fundamentals-adam-adamw-and-clipping/step-rules/README.md), and
[He initialisation](book/fundamentals-signals-through-depth/signals-through-depth/README.md).
Each is proved for a simplified model, most often a fixed kernel (the
lazy-training, or neural tangent kernel, regime), and none is needed for the
theorem. They are collected under [supporting proofs](book/what-is-not-here/supporting-proofs/README.md).

- Book: [`book/`](book/README.md), a guided tour of the proofs
- Proofs: [`book/`](book), next to the pages they prove, rebuilt on every push [![Lean proofs](https://github.com/Ghost---Shadow/squiggly-line-theorem/actions/workflows/lean.yml/badge.svg)](https://github.com/Ghost---Shadow/squiggly-line-theorem/actions/workflows/lean.yml)
- Paper (draft of 11 Nov 2026): [`paper/main.pdf`](paper/main.pdf)
- Write-up: [ad-absurdum.me/blog/squiggly-line-conjecture](https://ad-absurdum.me/blog/squiggly-line-conjecture)
- Slides: [Google Slides](https://docs.google.com/presentation/d/1xFoVq8pzuHHCICbLZh_NTZbHF80gQJMp8VbFF8Pzskc/edit?usp=sharing)
- Findings in full: [`book/details-folds/RESOLUTION/README.md`](book/details-folds/RESOLUTION/README.md)
- What the proofs have in common: [`book/a-map/insights/README.md`](book/a-map/insights/README.md)

> **Looking for an arXiv endorsement.** I would like to post the paper on arXiv
> and I am not affiliated with an institution, so I need an endorsement for
> `cs.LG`. If you are an arXiv endorser and are willing to look at it, please
> open an issue on this repository or write to the address on the first page
> of the paper.

> **A side idea: a neural network made of polarizers.** A layer of a network
> turns its input and keeps part of it. A polarizer plate does the same to
> light. So a stack of printed plates, with the angle of each plate as a
> weight, would be a network that computes as the light passes through. It is
> an idea and not a device. See [layers as polarizers](book/connection-to-exotic-hardware-light-and-rubber/polarizers/README.md).

Start with [how this helps you](#how-does-this-help-me), or read the argument
in order: [the theorem](#the-theorem), and then the
[highlighted sections](#highlighted-sections), which point to the page of the book that has each part of it.

## The style philosophy: readable, pythonic, "enterprise_grade"

A proof is code. It is read far more often than it is written, it gets
changed, and other proofs come to depend on it. So this project writes its
theorems the way a careful engineer writes software, and not in the
traditional notation of mathematics.

Traditional notation was made for a blackboard: single letters, Greek, and
as much as possible on one line. That is quick to write and slow to read,
because the reader has to carry what `A`, `w`, `φ`, `ℓ` and `μ` stand for.
It is also hard to maintain, because nobody can safely change a line they
cannot read. The position taken here is that named, chunked statements beat
it: they are easier to check, easier to change and open to far more readers.

![The squiggly line theorem side by side. On the left, the statement as first written, with 13 single-letter and Greek names marked. On the right, the same statement with named givens, one quantity per line, a short comment where a line needs a reason, and one named claim per block.](book/figures/readme_before_and_after.png)

The picture is drawn from the repository by
[`scripts/readme_before_after.py`](scripts/readme_before_after.py): the left
side from git history, the right side from the file as it is now.

Here is one claim of the theorem, in traditional notation and in this
style. Lean checks that the two say the same thing.

Traditional (three lines cut from the middle of the original statement, as
it is kept in
[`Tests/StatementsUnchanged.lean`](book/lean-tests/StatementsUnchanged.lean)):

```lean
          GET_VERTICAL_ERROR ((MAKE_RANDOM_PHASE_SINE A w).eval φ) p / √(1 + (A * w) ^ 2)
              ≤ GET_NEAREST_DISTANCE ((MAKE_RANDOM_PHASE_SINE A w).eval φ) p ∧
            GET_NEAREST_DISTANCE ((MAKE_RANDOM_PHASE_SINE A w).eval φ) p ≤ π / w) ∧
```

Here:

```lean
let curve            := DRAW_SINE_CURVE amplitude frequency phase
let vertical_error   := GET_VERTICAL_ERROR curve data_point    -- orange line in the graph: what training sees
let nearest_distance := GET_NEAREST_DISTANCE curve data_point  -- blue line in the graph: what the eye sees
let slope_bound      := √(1 + (amplitude * frequency) ^ 2)     -- Pythagoras: 1 across, amplitude * frequency up (steepest slope)
let lower_bound      := vertical_error / slope_bound           -- a curve no steeper than that cannot pass any closer
let upper_bound      := PI / frequency                         -- half a wave: within it the sine passes every height
let is_above_lower_bound := lower_bound ≤ nearest_distance
let is_below_upper_bound := nearest_distance ≤ upper_bound
is_above_lower_bound ∧ is_below_upper_bound
```

The rules:

- **Names, not letters.** No single letters and no Greek. Local names are
  `snake_case`, globals are `SCREAMING_SNAKE_CASE`, and types are
  `PascalCase`, as in Python.
- **Functions are verbs.** `GET_NEAREST_DISTANCE` returns a value,
  `DRAW_SINE_CURVE` builds a curve, and `IS_IN_SINE_BAND` answers yes or no.
- **No type inside a type.** `Measure (DataPoint ℝ)` is written
  `DataDistribution`. The names are listed in
  [`Vocabulary.lean`](book/reading-the-proofs/reading-a-proof/Vocabulary.lean).
- **Helpers live outside the theorem.** A quantity the statement needs more
  than once is a function defined above it and called where it is used.
- **One idea per line.** Each quantity gets a `let`. Each claim gets a name.
  Both sides of every "and" get a name, and the last line only combines
  names.
- **Comments say why.** A comment at the end of a line explains a number
  or a formula that would otherwise look like magic. A line that explains
  itself gets none. Code stays within 80 columns; a comment may run past.
- **Python beside the Lean.** Each statement comes with the same thing
  written as plain Python.
- **Tested.** The move to this style was checked by fingerprint: every
  theorem and definition is hashed with names, `let`s and layout ignored,
  and the hash before and after must agree
  ([`StatementFingerprint.lean`](book/tools/StatementFingerprint.lean)). The
  headline theorem is also checked against its original text in
  [`lean-tests/`](book/lean-tests). A misspelt name is a build error.

Every Lean file in the project is written this way. The rules are in
[`book/notes/lean/STYLE.md`](book/notes/lean/STYLE.md), the model file is
[`SquigglyLineTheorem.lean`](book/the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean),
and [`book/notes/lean/RENAMES.txt`](book/notes/lean/RENAMES.txt) lists the old and new name of
every definition, for readers who come from the paper.

## How does this help me?

### If you are curious about AI

- **A big model does not start out knowing more.** Before training, a big
  model is exactly as wrong as a small one. This was measured and, for a
  simple model, proved.
- **It learns faster because a right answer is nearby.** A bigger model has
  to change itself less to get there. Think of a bigger toolbox. The job is
  not half done, but the right tool is within reach.
- **That closeness has a price.** A model that is one small nudge away from
  the right answer is also one small nudge away from a wrong one. This is one
  reason an AI system can be fooled by a tiny change to its input.
- **"Just big enough" is the worst size.** A model with barely enough room to
  memorise its examples does badly on new ones. A much bigger model does well
  again.
- **What this does not say.** It is about simple mathematical models of
  learning. It does not tell you what a large AI system will do, or whether
  it is safe.

The claims marked "proved" were checked line by line by a computer program
built for checking proofs, not only argued in words.

### If you train models

You already know most of this. It is the working knowledge of the field,
learned by trial and passed on by word of mouth. What this repository adds is
a short proof behind each habit, so a suspicion becomes something you can
point to.

| What practitioners do or suspect | What is proved here | Where |
|---|---|---|
| The loss at step zero is a sanity check and tells you nothing else. | The expected loss at the start depends only on the outputs one input at a time. It cannot see structure. | [What the loss cannot see](book/the-squiggly-line-theorem/the-blind-loss/README.md) |
| Bigger models are easier to train. | The loss at the start is the same, but the nearest fit is closer, by `‖residual‖ / √c`. | [Travel](book/why-networks-obey-it/travel/README.md) |
| Do not size the model to just fit the data. Go much bigger. | The distance to a fit is largest with just enough parameters, and so is the test error. | [double descent](book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md) |
| Fitting noisy labels exactly is often harmless in a big model. | Spare features take over the noise and cap what it does to new inputs. | [benign overfitting](book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) |
| Go deeper, not only wider. | A layer can double the turns of the curve. A neuron in one hidden layer adds one. | [depth separation](book/fundamentals-depth-against-width/depth-against-width/README.md) |
| Deep networks need skip connections and normalisation. | A skip keeps any layer from dimming or blocking the signal. A normalisation restores its strength. | [skip and norm](book/fundamentals-skips-and-normalisation/skip-and-norm/README.md) |
| Change things gradually: warm up, small steps, easy examples first. | If a step's cost goes as the square of its size, `N` small steps cost `1 / N` of one big one. | [small steps](book/fundamentals-batches-small-steps-and-budgets/small-steps/README.md) |
| Weight decay, early stopping and a bigger model all fight overfitting. | All three add a floor to the strength of every direction. Stopping after `t` steps cuts at least as hard as weight decay `1 / (step size × t)`. | [weight decay](book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) |
| Regularise more and you underfit, less and you overfit. | Expected squared error is bias² plus variance. Raising the floor raises the first and lowers the second. | [bias and variance](book/fundamentals-bias-and-variance/bias-variance/README.md) |
| With a compute budget and data to spare, grow the model and the data together. | If the loss above its floor is `A / parameters + B / data`, the best split of a fixed budget has the two terms equal. | [compute budget](book/fundamentals-batches-small-steps-and-budgets/compute-budget/README.md) |
| Double the batch size, double the learning rate. | Two small steps equal one big step up to a term of order `step size²`. | [batch size](book/fundamentals-batches-small-steps-and-budgets/batch-size/README.md) |
| Start the weights so the signal keeps its size from layer to layer. | A per-layer gain below one dies with depth and above one blows up, and the gradient follows the signal. | [vanishing gradients](book/fundamentals-signals-through-depth/signals-through-depth/README.md) |
| There is a largest learning rate, and sharper loss means a smaller one. | A direction is stable exactly when the step size is below `2 / sharpness`. | [edge of stability](book/connection-to-how-training-works/edge-of-stability/README.md) |
| Networks learn the coarse pattern first. Stopping early keeps out noise. | Each direction is learned on its own clock, `1 / (step size × strength)`, strong ones first. | [spectral bias](book/fundamentals-strong-directions-first/spectral-bias/README.md) |
| Flat minima are good, but sharpness numbers are slippery. | Rescaling the weights changes the flatness and not the model. Flatter always means farther. | [flat minima](book/connection-to-regularisation-losses-and-games/flat-minima/README.md) |
| Most weights can be pruned. | Pruning costs nothing along directions where the dropped weights had no strength. | [lottery tickets](book/connection-to-generalisation-and-robustness/lottery-ticket/README.md) |
| Fine-tune gently, or the model forgets. | What is forgotten is at most the distance moved, and it goes through inputs the model treats as alike. | [forgetting](book/connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) |
| Tiny changes to an input can fool a model, and robustness costs accuracy. | Nearness to the data is bought with slope and with nothing else. | [Slope](book/the-squiggly-line-theorem/slope/README.md), [dimpled manifold](book/connection-to-generalisation-and-robustness/dimpled-manifold/README.md) |
| Well-trained models of different designs end up alike. | Two models with the same kernel make the same predictions at every step, whatever their weights. | [same kernel](book/connection-to-similarity-and-counting/same-kernel-early-access/README.md) |

**How far to trust it.** Each proof is for a simplified model, most often one
whose features do not change during training. So it confirms the direction of
each habit. It does not give numbers for your model, and nothing here was
tested on a production system.

**Two habits it suggests adding.** Compare setups by how far the weights move
to reach a fit, `‖θ_final − θ_start‖`, since that is the quantity model size
changes. And read sharpness against the step size, as the product
`step size × sharpness`, since that is the number rescaling leaves alone.

**A rule of thumb for size.** To be clear of the double-descent peak, use at
least

```
3 × samples × (classes − 1)
```

trainable parameters, or keep weight decay on and stop worrying. The peak
sits where the model can just barely fit its training labels. That takes one
parameter for each number to be fitted (**proved** for a model linear in its
weights: [capacity](book/connection-to-the-shape-of-a-network/capacity/README.md)), and a sample with `k` classes has
`k − 1` free numbers. The factor of 3 comes from one experiment here: with 20
points the error was still bad at 1.65 times the threshold and had settled by
3.25 times ([double descent](book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md)). So the rule is a
guide and not a theorem. It counts samples, not megabytes. With clean labels
the peak is small anyway, and the rule matters most when the labels are
noisy. It applies to the part of the model you train: a single layer on top
of a frozen network has only that layer's parameters.

This rule is for a fixed set of data. If you can always get more data and
are limited by compute, the rule is different: grow the model and the data
together ([compute budget](book/fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)). The two rules agree in
staying away from the peak, one from above and one from below.

#### A checklist for a training run, and a Claude skill

[`book/rules-of-thumb/`](book/rules-of-thumb/the-checklist/README.md) collects the rules from every page
of the book as a checklist: 93 rules, general ones for any network followed by the rules of each
kind of model (attention, convolution, recurrent and state models, generative models, looped models), each with what practitioners say, what
the model of the book says (labelled proved, measured, argued or recollected) and the page to
read. [Its formulas](book/rules-of-thumb/formulas/README.md) compute one setting from others, and
[a page with sliders](book/rules-of-thumb/widget/index.html) lets you play with them. The
book is work in progress, so the rules will change.

The same folder is a **Claude skill**,
[`book/rules-of-thumb/SKILL.md`](book/rules-of-thumb/SKILL.md): one copy, read by people as a part of the
book and by Claude as a skill.
With it, Claude checks a training run against the rules, says which are followed, and
computes settings with the formulas instead of guessing them.
Given a repository that trains a model, it reads the hyperparameters from the code, measures what the
rules need, and reports for each hyperparameter the old value, the new one or "left as it was", the rule
and the formula ([the guide](book/rules-of-thumb/fixing-a-repository/README.md), with a first trial
on two public example repositories).

- **In this repository** copy the folder to `.claude/skills/training-rules-of-thumb/` (the skill
  is not installed here, so that the rules exist once), or ask Claude to read `book/rules-of-thumb/SKILL.md`.
- **For all your projects,** copy the folder into your own skills folder, under the name
  `training-rules-of-thumb`, and start a new Claude Code session:

  ```bash
  git clone https://github.com/Ghost---Shadow/squiggly-line-theorem.git
  mkdir -p ~/.claude/skills
  cp -r squiggly-line-theorem/book/rules-of-thumb ~/.claude/skills/training-rules-of-thumb
  ```

  On Windows, in PowerShell:

  ```powershell
  New-Item -ItemType Directory -Force "$env:USERPROFILE\.claude\skills"
  Copy-Item -Recurse squiggly-line-theorem\book\rules-of-thumb "$env:USERPROFILE\.claude\skills\training-rules-of-thumb"
  ```

- **For one project only,** copy the folder into that project's `.claude/skills/` instead.
- **In the Claude apps,** a skill is uploaded as a zip file of the folder, in the settings.

Then ask about a run ("my loss diverges at learning rate 0.1, what should I check?"), or
call it by name with `/training-rules-of-thumb`. Its calculator,
`scripts/calculate.py`, needs Python with `torch`; the checklist itself needs nothing.

### If you study learning

**What you can take away**

- **Say which distance.** "Closer to the data" is two different quantities.
  The distance to the nearest point of the graph and the vertical error are
  tied by slope alone: `vertical / √(1 + K²) ≤ nearest ≤ vertical`.
- **The loss at initialisation is blind to structure.** The expected loss of
  a random function depends only on its one-point marginals. Anything about
  how the function varies between inputs needs a two-point object: a kernel,
  or a distance in parameter space.
- **Overparameterisation pays in travel, not in initial loss.** With
  orthogonal features of strength `c`, the distance to the nearest fit is
  exactly `‖residual‖ / √c`.
- **A new quantity to compute.** The oscillation scale `ρ` of a function is
  enough for nearness (`nearest ≤ ρ`) and for an exact fit after moving each
  input by at most `ρ`. Its value for a network with random weights is open.
- **Statements you can build on.** Every result is a Lean theorem with its
  assumptions written out ([theorem index](book/notes/theorem-index.md)).

**What is settled**

- Why the original picture looks right and tests wrong: the geometry holds, and
  the loss cannot see it.
- Why double descent peaks at the interpolation threshold, for a model linear
  in its weights: that is where the nearest fit is farthest away, exactly
  `‖residual‖ / √λ` along a direction of strength `λ`.
- For a fixed kernel, several separate observations come from one factor,
  `1 − ηλ` per step: [spectral bias](book/fundamentals-strong-directions-first/spectral-bias/README.md), the threshold
  `2 / η` at the [edge of stability](book/connection-to-how-training-works/edge-of-stability/README.md), and the long
  wait before a weak direction is learned.
- For a fixed kernel, kernels add when features are put side by side, which
  gives what [pruning](book/connection-to-generalisation-and-robustness/lottery-ticket/README.md) costs and when
  [overfitting is harmless](book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md).

**What is not settled.** Every one of these for a network whose kernel moves
during training, and the size of `ρ` for random weights. See
[open questions](#open-questions-and-wishlist).

## The theorem

Take any function, of any number of inputs, and squeeze it sideways by a
factor `w`, so that every wiggle is `w` times narrower. Then:

1. **Closer.** If the function reached every label within a distance `ρ` of
   every input, the squeezed one is within `ρ / w` of every data point.
2. **Steeper.** Its slope is `w` times larger, and its distance to a data point
   is at least `vertical / √(1 + (w·K)²)`.
3. **No better at the start.** If the function is random, with the same
   distribution of outputs at every input, squeezing it leaves the expected
   loss unchanged, for every regression loss.
4. **A small shift cashes it in.** Any target is fitted exactly after moving
   each input by at most `ρ / w`.

So the nearness is real, and training can use it by moving the input. It is a
distance to move. It is not a lower loss at the start, and its price is slope.

This is `squiggly_line_theorem_general` in
[`book/the-squiggly-line-theorem/any-function/Compression.lean`](book/the-squiggly-line-theorem/any-function/Compression.lean). A
sine with a random phase is the standard example (`squiggly_line_theorem`, with
`ρ / w = π / w`). Plain-language accounts: the chapter
[a model that learns](book/the-squiggly-line-theorem/a-model-that-learns/README.md) (the four claims for a sum of sines that trains), the chapter
[the theorem for any function](book/the-squiggly-line-theorem/any-function/README.md) and
[`book/details-the-theorem/phase-matching/README.md`](book/details-the-theorem/phase-matching/README.md).

### The variants

**Which pages test which model.** Yes or no for what the model of the page has.

<!-- variants:begin features -->
| Page | [Learnable](book/the-squiggly-line-theorem/a-model-that-learns/README.md) | [2 inputs](book/connection-to-egg-cartons/the-egg-carton/README.md) | [More than 2 inputs](book/connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [Multiple layers](book/connection-to-the-wind-tunnel/folds/README.md#depth-is-the-logarithm-of-frequency) | [Uses ReLU](book/connection-to-the-wind-tunnel/folds/README.md) | [Whole-number inputs](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md) |
|---|---|---|---|---|---|---|
| [The theorem for sines](book/the-squiggly-line-theorem/the-sine/README.md) | [🟥 no](book/the-squiggly-line-theorem/the-sine/README.md#the-statement) | [🟥 no](book/the-squiggly-line-theorem/the-sine/README.md#the-statement) | [🟥 no](book/the-squiggly-line-theorem/the-sine/README.md#the-statement) | [🟥 no](book/the-squiggly-line-theorem/the-sine/README.md#the-statement) | [🟥 no](book/the-squiggly-line-theorem/the-sine/README.md#the-statement) | [🟥 no](book/the-squiggly-line-theorem/the-sine/README.md#the-statement) |
| [Sums of waves and fractal curves](book/connection-to-surfaces-and-waves/the-wave-series/README.md) | [🟥 no](book/connection-to-surfaces-and-waves/the-wave-series/README.md#what-is-not-shown) | [🟥 no](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) | [🟥 no](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-statement) |
| [The waves of the primes](book/connection-to-famous-problems/the-waves-of-the-primes/README.md) | [🟥 no](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-idea) | [🟥 no](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) | [🟥 no](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-statement) |
| [Smoothing](book/connection-to-heat-and-smoothing/heat/README.md) | [🟥 no](book/connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](book/connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](book/connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](book/connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](book/connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) | [🟥 no](book/connection-to-heat-and-smoothing/heat/README.md#what-is-not-shown) |
| [A model that learns](book/the-squiggly-line-theorem/a-model-that-learns/README.md) | [🟩 yes](book/the-squiggly-line-theorem/a-model-that-learns/README.md#what-carries-over) | [🟥 no](book/the-squiggly-line-theorem/a-model-that-learns/README.md#what-carries-over) | [🟥 no](book/the-squiggly-line-theorem/a-model-that-learns/README.md#what-carries-over) | [🟥 no](book/the-squiggly-line-theorem/a-model-that-learns/README.md#what-carries-over) | [🟥 no](book/the-squiggly-line-theorem/a-model-that-learns/README.md#what-carries-over) | [🟥 no](book/the-squiggly-line-theorem/a-model-that-learns/README.md#what-carries-over) |
| [The egg carton](book/connection-to-egg-cartons/the-egg-carton/README.md) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟩 yes](book/connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#the-statement) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#inside-a-transformer) |
| [Travel](book/why-networks-obey-it/travel/README.md) | [🟩 yes](book/why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](book/why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](book/why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](book/why-networks-obey-it/travel/README.md#the-setting) | [🟥 no](book/why-networks-obey-it/travel/README.md#what-the-experiment-shows) | [🟥 no](book/why-networks-obey-it/travel/README.md#what-the-experiment-shows) |
| [The kernel](book/why-networks-obey-it/the-kernel/README.md) | [🟩 yes](book/why-networks-obey-it/the-kernel/README.md#the-statement) | [🟥 no](book/why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](book/why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](book/why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](book/why-networks-obey-it/the-kernel/README.md#run-it-yourself) | [🟥 no](book/why-networks-obey-it/the-kernel/README.md#run-it-yourself) |
| [Double descent](book/connection-to-double-descent/double-descent/README.md) | [🟩 yes](book/connection-to-double-descent/double-descent/README.md#2-setting-and-notation) | [🟥 no](book/connection-to-double-descent/double-descent/README.md#1-the-curve) | [🟥 no](book/connection-to-double-descent/double-descent/README.md#1-the-curve) | [🟥 no](book/connection-to-double-descent/double-descent/README.md#2-setting-and-notation) | [🟥 no](book/connection-to-double-descent/double-descent/README.md#1-the-curve) | [🟥 no](book/connection-to-double-descent/double-descent/README.md#1-the-curve) |
| [The lift](book/connection-to-the-shape-of-a-network/the-lift/README.md) | [🟩 yes](book/connection-to-the-shape-of-a-network/the-lift/README.md#run-it-yourself) | [🟥 no](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) | [🟥 no](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) | [🟥 no](book/connection-to-the-shape-of-a-network/the-lift/README.md#what-is-not-shown) | [🟥 no](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) | [🟥 no](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-fourier-lift) |
| [A trained wave series](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md) | [🟩 yes](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-model) |
| [Waves fitted to the primes](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md) | [🟩 yes](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) | [🟥 no](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-model) |
| [Folds](book/connection-to-the-wind-tunnel/folds/README.md) | [🟥 no](book/connection-to-the-wind-tunnel/folds/README.md#the-idea) | [🟥 no](book/connection-to-the-wind-tunnel/folds/README.md#the-idea) | [🟥 no](book/connection-to-the-wind-tunnel/folds/README.md#the-idea) | [🟩 yes](book/connection-to-the-wind-tunnel/folds/README.md#depth-is-the-logarithm-of-frequency) | [🟩 yes](book/connection-to-the-wind-tunnel/folds/README.md#folding-is-squeezing) | [🟥 no](book/connection-to-the-wind-tunnel/folds/README.md#the-idea) |
| [Double descent for the egg carton](book/connection-to-egg-cartons/double-descent-egg-carton/README.md) | [🟩 yes](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟩 yes](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) | [🟥 no](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-model) |
| [The hyper egg carton](book/connection-to-egg-cartons/the-egg-carton/README.md) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟩 yes](book/connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟩 yes](book/connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton/README.md#more-than-two-inputs) |
| [Depth against width](book/fundamentals-depth-against-width/depth-against-width/README.md) | [🟥 no](book/fundamentals-depth-against-width/depth-against-width/README.md#what-is-not-shown) | [🟥 no](book/fundamentals-depth-against-width/depth-against-width/README.md#what-is-not-shown) | [🟥 no](book/fundamentals-depth-against-width/depth-against-width/README.md#what-is-not-shown) | [🟩 yes](book/fundamentals-depth-against-width/depth-against-width/README.md#an-example-you-can-do-by-hand) | [🟩 yes](book/fundamentals-depth-against-width/depth-against-width/README.md#the-statement) | [🟥 no](book/fundamentals-depth-against-width/depth-against-width/README.md#the-statement) |
| [The dimpled manifold](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | [🟥 no](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#what-is-not-shown) | [🟩 yes](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟩 yes](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟥 no](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟥 no](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) | [🟥 no](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-statement) |
| [Convolution](book/fundamentals-convolution/convolution/README.md) | [🟥 no](book/fundamentals-convolution/convolution/README.md#the-statement) | [🟥 no](book/fundamentals-convolution/convolution/README.md#what-is-not-shown) | [🟥 no](book/fundamentals-convolution/convolution/README.md#what-is-not-shown) | [🟩 yes](book/fundamentals-convolution/convolution/README.md#the-statement) | [🟥 no](book/fundamentals-convolution/convolution/README.md#the-statement) | [🟩 yes](book/fundamentals-convolution/convolution/README.md#the-statement) |
| [A stack of sine layers](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md) | [🟩 yes](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟩 yes](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) | [🟥 no](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-model) |
| [The egg carton transformer](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md) | [🟩 yes](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟩 yes](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟥 no](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#2-setting-and-notation) | [🟩 yes](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#9-what-was-measured) |
| [Looped transformers](book/connection-to-transformers/looped-transformers/README.md) | [🟩 yes](book/connection-to-transformers/looped-transformers/README.md#8-measured) | [🟥 no](book/connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) | [🟥 no](book/connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) | [🟩 yes](book/connection-to-transformers/looped-transformers/README.md#theorem-1-a-loop-is-a-stack-with-tied-weights) | [🟩 yes](book/connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) | [🟥 no](book/connection-to-transformers/looped-transformers/README.md#4-the-folding-loop-squiggles-from-time) |
| [Gated layers](book/connection-to-gated-layers/gated-layers/README.md) | [🟩 yes](book/connection-to-gated-layers/gated-layers/README.md#run-it-yourself) | [🟩 yes](book/connection-to-gated-layers/gated-layers/README.md#an-example-you-can-do-by-hand) | [🟩 yes](book/connection-to-gated-layers/gated-layers/README.md#the-statement) | [🟥 no](book/connection-to-gated-layers/gated-layers/README.md#what-is-not-shown) | [🟥 no](book/connection-to-gated-layers/gated-layers/README.md#the-statement) | [🟥 no](book/connection-to-gated-layers/gated-layers/README.md#the-statement) |
| [A deep network in its kernel regime](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) | [🟩 yes](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟥 no](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟥 no](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟩 yes](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟩 yes](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) | [🟥 no](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-model) |
| [Parity is a zigzag](book/connection-to-famous-problems/parity-is-a-zigzag/README.md) | [🟩 yes](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#run-it-yourself) | [🟥 no](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#what-is-not-shown) | [🟥 no](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#what-is-not-shown) | [🟩 yes](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-statement) | [🟩 yes](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#an-example-you-can-do-by-hand) | [🟩 yes](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#an-example-you-can-do-by-hand) |
| [The position-score transformer](book/connection-to-transformers/position-score-transformer/README.md) | [🟩 yes](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟩 yes](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟥 no](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟩 yes](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟥 no](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟩 yes](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) |
| [The theorem for any function](book/the-squiggly-line-theorem/any-function/README.md) | [🟩 yes](book/the-squiggly-line-theorem/any-function/README.md#2-setting-and-notation) | [🟩 yes](book/the-squiggly-line-theorem/any-function/README.md#2-setting-and-notation) | [🟩 yes](book/the-squiggly-line-theorem/any-function/README.md#2-setting-and-notation) | [🟩 yes](book/the-squiggly-line-theorem/any-function/README.md#2-setting-and-notation) | [🟩 yes](book/the-squiggly-line-theorem/any-function/README.md#2-setting-and-notation) | [🟥 no](book/the-squiggly-line-theorem/any-function/README.md#2-setting-and-notation) |
| [A denoiser that runs heat backwards](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md) | [🟩 yes](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟩 yes](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) | [🟥 no](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#2-setting-and-notation) |
| [A tent stack on a clock](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md) | [🟩 yes](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) | [🟩 yes](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#2-setting-and-notation) |
<!-- variants:end -->

**What each page shows about the four claims.** The four claims of the theorem for sines are named for what they say: the distance is squeezed, the average
nearest distance vanishes, the loss is flat, and a small warp fits any target. Each cell is the strongest thing
the page does: ✅ **proved** in Lean to hold, ❌ **proved false** in Lean, 🟨 **measured** by its notebook, 🟧 **argued** in words, 🟦 **open**,
🟥 **refuted** (measured, and the prediction failed), ⬜ not applicable, the page trains nothing. A cell with two marks holds for one variant of the
model of the page and fails for another; the page says which. In the first table 🟩 is yes and 🟥 is no. The pages are sorted from the fewest yes to the most.
"Learns faster" asks whether a model that starts nearer trains in fewer steps.

<!-- variants:begin claims -->
| Page | [Squeezed](book/the-squiggly-line-theorem/the-sine/README.md#claim-1-the-distance-is-squeezed-between-two-bounds) | [Vanishes](book/the-squiggly-line-theorem/the-sine/README.md#claim-2-the-average-nearest-distance-goes-to-zero) | [Flat](book/the-squiggly-line-theorem/the-sine/README.md#claim-3-the-average-loss-is-the-same-at-every-frequency) | [Warp](book/the-squiggly-line-theorem/the-sine/README.md#claim-4-a-small-shift-of-the-input-fits-any-target-in-the-band) | [Learns faster](book/the-squiggly-line-theorem/a-model-that-learns/README.md#does-it-learn-faster) | [Double descent](book/connection-to-double-descent/double-descent/README.md) | [Robustness](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | [Spectral bias](book/fundamentals-strong-directions-first/spectral-bias/README.md) | [Benign overfitting](book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) | [Depth separation](book/fundamentals-depth-against-width/depth-against-width/README.md) | [Skip and norm](book/fundamentals-skips-and-normalisation/skip-and-norm/README.md) | [Weight decay](book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) | [Flat minima](book/connection-to-regularisation-losses-and-games/flat-minima/README.md) | [Pruning](book/connection-to-generalisation-and-robustness/lottery-ticket/README.md) | [Forgetting](book/connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) | [Edge of stability](book/connection-to-how-training-works/edge-of-stability/README.md) | [Same kernel](book/connection-to-similarity-and-counting/same-kernel-early-access/README.md) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [The theorem for sines](book/the-squiggly-line-theorem/the-sine/README.md) | [✅ proved](book/the-squiggly-line-theorem/the-sine/README.md#claim-1-the-distance-is-squeezed-between-two-bounds) | [✅ proved](book/the-squiggly-line-theorem/the-sine/README.md#claim-2-the-average-nearest-distance-goes-to-zero) | [✅ proved](book/the-squiggly-line-theorem/the-sine/README.md#claim-3-the-average-loss-is-the-same-at-every-frequency) | [✅ proved](book/the-squiggly-line-theorem/the-sine/README.md#claim-4-a-small-shift-of-the-input-fits-any-target-in-the-band) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#questions-the-theorem-does-not-ask) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#questions-the-theorem-does-not-ask) | [🟧 argued](book/the-squiggly-line-theorem/the-sine/README.md#questions-the-theorem-does-not-ask) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#questions-the-theorem-does-not-ask) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/the-sine/README.md#habits-of-training) |
| [Sums of waves and fractal curves](book/connection-to-surfaces-and-waves/the-wave-series/README.md) | [🟨 measured](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/the-wave-series/README.md#the-four-claims-on-this-page) |
| [The waves of the primes](book/connection-to-famous-problems/the-waves-of-the-primes/README.md) | [✅ proved](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/the-waves-of-the-primes/README.md#the-four-claims-on-this-page) |
| [Smoothing](book/connection-to-heat-and-smoothing/heat/README.md) | [✅ proved](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-heat-and-smoothing/heat/README.md#the-four-claims-on-this-page) |
| [A model that learns](book/the-squiggly-line-theorem/a-model-that-learns/README.md) | [✅ proved](book/the-squiggly-line-theorem/a-model-that-learns/README.md#claim-1-the-distance-is-squeezed) | [🟨 measured](book/the-squiggly-line-theorem/a-model-that-learns/README.md#claim-2-the-average-nearest-distance-goes-to-zero) | [✅ proved](book/the-squiggly-line-theorem/a-model-that-learns/README.md#claim-3-the-average-loss-at-the-start-is-flat) | [🟨 measured](book/the-squiggly-line-theorem/a-model-that-learns/README.md#claim-4-a-small-shift-fits-any-target) | [🟨 measured](book/the-squiggly-line-theorem/a-model-that-learns/README.md#does-it-learn-faster) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent) | [🟧 argued](book/the-squiggly-line-theorem/a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#robustness-spectral-bias-and-double-descent) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [⬜ n/a](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) | [🟦 open](book/the-squiggly-line-theorem/a-model-that-learns/README.md#habits-of-training) |
| [The egg carton](book/connection-to-egg-cartons/the-egg-carton/README.md) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-on-this-page) |
| [Travel](book/why-networks-obey-it/travel/README.md) | [🟦 open](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟨 measured](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟨 measured](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟨 measured](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/travel/README.md#the-four-claims-on-this-page) |
| [The kernel](book/why-networks-obey-it/the-kernel/README.md) | [🟦 open](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟨 measured](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [🟧 argued](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/the-kernel/README.md#the-four-claims-on-this-page) |
| [Double descent](book/connection-to-double-descent/double-descent/README.md) | [🟧 argued](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟨 measured](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟨 measured](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-double-descent/double-descent/README.md#the-four-claims-on-this-page) |
| [The lift](book/connection-to-the-shape-of-a-network/the-lift/README.md) | [🟧 argued](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-the-shape-of-a-network/the-lift/README.md#the-four-claims-on-this-page) |
| [A trained wave series](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-trained-wave-series/README.md#the-four-claims-on-this-page) |
| [Waves fitted to the primes](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/waves-fitted-to-the-primes/README.md#the-four-claims-on-this-page) |
| [Folds](book/connection-to-the-wind-tunnel/folds/README.md) | [✅ proved](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page) |
| [Double descent for the egg carton](book/connection-to-egg-cartons/double-descent-egg-carton/README.md) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟨 measured](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/double-descent-egg-carton/README.md#the-four-claims-on-this-page) |
| [The hyper egg carton](book/connection-to-egg-cartons/the-egg-carton/README.md) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟧 argued](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton/README.md#the-four-claims-for-more-than-two-inputs) |
| [Depth against width](book/fundamentals-depth-against-width/depth-against-width/README.md) | [🟧 argued](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [✅ proved](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-depth-against-width/depth-against-width/README.md#the-four-claims-on-this-page) |
| [The dimpled manifold](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md) | [✅ proved](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md#the-four-claims-on-this-page) |
| [Convolution](book/fundamentals-convolution/convolution/README.md) | [🟧 argued](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟧 argued](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟧 argued](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟧 argued](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [✅ proved](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) | [🟦 open](book/fundamentals-convolution/convolution/README.md#the-four-claims-on-this-page) |
| [A stack of sine layers](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page) |
| [The egg carton transformer](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [✅ proved, 🟥 refuted](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟥 refuted](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page) |
| [Looped transformers](book/connection-to-transformers/looped-transformers/README.md) | [🟧 argued](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟥 refuted](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟨 measured](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟨 measured](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟨 measured](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/looped-transformers/README.md#the-four-claims-on-this-page) |
| [Gated layers](book/connection-to-gated-layers/gated-layers/README.md) | [✅ proved](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟧 argued](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-gated-layers/gated-layers/README.md#the-four-claims-on-this-page) |
| [A deep network in its kernel regime](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) | [🟦 open](book/why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md#the-four-claims-on-this-page) |
| [Parity is a zigzag](book/connection-to-famous-problems/parity-is-a-zigzag/README.md) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-famous-problems/parity-is-a-zigzag/README.md#the-four-claims-on-this-page) |
| [The position-score transformer](book/connection-to-transformers/position-score-transformer/README.md) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) | [🟦 open](book/connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page) |
| [The theorem for any function](book/the-squiggly-line-theorem/any-function/README.md) | [✅ proved](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [✅ proved](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [✅ proved](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [✅ proved](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [🟨 measured](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [✅ proved](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [✅ proved](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) | [⬜ n/a](book/the-squiggly-line-theorem/any-function/README.md#the-four-claims-on-this-page) |
| [A denoiser that runs heat backwards](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved, ❌ proved false](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [🟨 measured, ❌ proved false](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [🟨 measured](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [❌ proved false](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved, 🟥 refuted](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) | [✅ proved](book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md#the-four-claims-on-this-page) |
| [A tent stack on a clock](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) | [✅ proved](book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md#the-four-claims-on-this-page) |
<!-- variants:end -->

The tables are made from `scripts/variants.tsv` by `scripts/make_variant_tables.py`, and CI checks them.

## Highlighted sections

Everything this page used to say at length now has a page of its own in the book. Each row names a section that was
here and says where it is, so that nothing is written twice.

| Section | Where it is |
|---|---|
| Why it is true (the slope sandwich, the oscillation scale, the marginal lemma) | [Slope](book/the-squiggly-line-theorem/slope/README.md), [Nearness](book/the-squiggly-line-theorem/nearness/README.md) and [What the loss cannot see](book/the-squiggly-line-theorem/the-blind-loss/README.md) |
| What it does to the idea (the three claims and their verdicts, depth and width) | [Two distances](book/the-squiggly-line-theorem/two-distances/README.md#the-conjecture-as-three-claims) and [Folds](book/connection-to-the-wind-tunnel/folds/README.md) |
| Where the idea is right (travel, the exchange rate, double descent) | [Travel](book/why-networks-obey-it/travel/README.md), [Double descent as the travel peak](book/connection-to-double-descent/double-descent-as-the-travel-peak/README.md) and [Fourier parameters](book/details-travel/fourier-parameters/README.md) |
| The evidence (frequency with everything else fixed, length alone, random networks) | [The theorem for sines](book/the-squiggly-line-theorem/the-sine/README.md#what-the-experiment-shows), [What the loss cannot see](book/the-squiggly-line-theorem/the-blind-loss/README.md), the [findings in full](book/details-folds/RESOLUTION/README.md) and the [re-run of every script](book/details-folds/EXPERIMENT_LOG/README.md) |
| The proofs (every file and what it proves, what is not formalised) | The [theorem index](book/notes/theorem-index.md), the [supporting proofs](book/what-is-not-here/supporting-proofs/README.md) and [What is not here](book/what-is-not-here/what-is-not-here/README.md); how the Lean code is written is in [How to read a proof here](book/reading-the-proofs/reading-a-proof/README.md) |
| A network made of polarizers | [Layers as polarizers](book/connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) and [the polarizer classifier](book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md) |
| Supporting material (weight decay, dropout, Adam, attention, ... and what they have in common) | [Supporting proofs](book/what-is-not-here/supporting-proofs/README.md) and [the insights](book/a-map/insights/README.md) |
| Repository layout and how to build the proofs | [Repository layout](book/what-is-not-here/repository-layout/README.md) |
| What went wrong the first time (the three defective measurements) | [Findings in full, section 4](book/details-folds/RESOLUTION/README.md#4-defects-in-the-original-measurement-code); `scripts/audit_legacy_metrics.py` reproduces them |

## Running the experiments

```bash
pip install -r requirements.txt
cd scripts

python frequency_isolation.py    # the main experiment, ~10 s
jupyter nbconvert --to notebook --execute --inplace ../book/connection-to-the-wind-tunnel/relu-rank/random_relu_length.ipynb   # what sets the floor, several minutes
python initial_mse.py            # random networks at five widths, ~1 min
python audit_legacy_metrics.py   # reproduces the defects listed below
python readme_figures.py         # redraws the figures on this page, ~2 min
cd ..

# the experiments that moved into notebooks (next to their pages):
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/fourier_params.ipynb       # what adding parameters changes, ~1 min
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb       # test error and travel against model size, ~1 min
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-wind-tunnel/relu-rank/random_relu_length.ipynb   # arc length of random ReLU curves
```

## Open questions and wishlist

The full list, with a status for each, is in
[`book/what-is-not-here/wishlist/README.md`](book/what-is-not-here/wishlist/README.md#open-problems). The aim is to say
all of deep learning in the terms of the squiggly line (slope, nearness, travel, the kernel and the lift, folds, and
averages) with every step machine-checked. That page lists the well-known papers that are not proved yet, says each in
those terms, and marks it next or out of reach, with what is in the way. What is proved is in
[`book/what-is-not-here/supporting-proofs/README.md`](book/what-is-not-here/supporting-proofs/README.md). The main
open questions:

- How does the oscillation scale of a network with random weights depend on width, depth and weight scale? This is
  what the "parameters" claim reduces to.
- Does gradient descent find the small shift of the inputs that the theorem says exists?
- Do the fixed-kernel results survive when the kernel moves during training?

Experiments that were specified and not yet run were listed in `handoff.md`. That file was removed on 15 Nov 2026; its
text is in the git history, and the rules it held for experiments are now in [`CLAUDE.md`](CLAUDE.md).

## Citing

There are two entries. Use the first one. If the venue you are writing for
does not accept an author who is not a person, use the second.

With Claude as an author (Claude is an AI model made by Anthropic):

```bibtex
@book{claude2026squigglybook,
  title     = {The Squiggly Line Theorem: A Guided Tour of the Proofs},
  author    = {{Claude} and Nanda, Souradeep},
  year      = {2026},
  publisher = {Self-published},
  url       = {https://github.com/Ghost---Shadow/squiggly-line-theorem/tree/main/book},
  note      = {Claude is an AI model made by Anthropic. With machine-checked proofs in Lean 4. Cite the version you read.}
}
```

With human authors only:

```bibtex
@misc{nanda2026squiggly,
  title        = {The Squiggly Line Theorem},
  author       = {Nanda, Souradeep},
  year         = {2026},
  howpublished = {\url{https://github.com/Ghost---Shadow/squiggly-line-theorem}},
  note         = {Preprint, with machine-checked proofs in Lean 4}
}
```

Both entries are in [`book/CITATION.bib`](book/CITATION.bib), and
[the book's page on citing](book/front-and-back-matter/how-to-cite/README.md) says who wrote what. GitHub's
"Cite this repository" button gives the second entry in other formats (from
[`CITATION.cff`](CITATION.cff)).

Contributions are welcome, and significant contributors are given co-author
status. See [`CONTRIBUTING.md`](CONTRIBUTING.md), which also lists the existing
contributors.

## License

The code (Lean, notebooks, scripts) is MIT. See [`LICENSE`](LICENSE).

The book in [`book/`](book/), as Markdown, website and PDF, is in the public domain under
[CC0 1.0](book/front-and-back-matter/license/README.md).
