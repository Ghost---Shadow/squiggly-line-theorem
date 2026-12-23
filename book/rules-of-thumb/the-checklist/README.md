# Rules of thumb: a checklist for a training run

> **Why it matters.** A result is of use in a training run only if it says what to do. This page turns
> the book into checks.
>
> **Where it fits.** The practical end of the book: how to read a rule and where the rules are.

> Each rule has three parts: what practitioners say, what the model of this book says about
> it, and the page to read. Tick a rule when your run follows it, or when you have a reason
> not to.

**Work in progress.** The book these rules come from is still being written (early access).
Rules will be added, reworded and withdrawn as pages change, as predictions fail and as
statements labelled argued are proved or refuted. This copy is of 18 Dec 2026. Check the
label of a rule (proved, measured, argued, recollected) before relying on it.

**For whom.** A practitioner, or an AI agent, who is about to start a training run or is
looking at one that went wrong. No proof has to be read to use the list.

**Formulas.** The settings that can be computed from other settings are on
[the formulas page](../formulas/README.md): one factor that most of the checklist's formulas come
from, and one function that takes every setting and returns the derived ones.

**In the repository:** the page that goes the other way, from each page of the book to its
rules, is [the inverted index](../inverted-index/README.md). It is made by
[`scripts/rules_of_thumb.py`](../../../scripts/rules_of_thumb.py), which also checks that every
page of the book has been read for rules.

## The rules by kind of model

This page holds no rules. It says how to read one, and sends you to the page of the rules for your kind of model: one page of general rules for any network, and one page for each kind of model. Start with the general page, then read the page of each kind of model the run uses (a transformer with a convolutional front end has two). A rule keeps its label wherever it is: the letter says what it is about, not which page it is on.

| Kind of model | Page | Rules |
|---|---|---|
| **Any network** | [Rules of thumb for any network](../general-rules/README.md) | D, S, O, R, T, N, E, F, H, and A1 to A5, A11, A14, A15, A16 |
| **Convolutional networks** | [Rules of thumb for convolutional networks](../convolutional-networks/README.md) | A7, A10, A17 |
| **Attention and transformers** | [Rules of thumb for attention and transformers](../attention-and-transformers/README.md) | A6, A8, A9, X1, X2, X3, X4, X5, X6, X7, X8, X11, X12, X13 |
| **Recurrent and state models** | [Rules of thumb for recurrent and state models](../recurrent-and-state-models/README.md) | X9, X10 |
| **Generative and shape models** | [Rules of thumb for generative and shape models](../generative-and-shape-models/README.md) | A12, G1 to G12 |
| **Looped models and test-time compute** | [Rules of thumb for looped models and test-time compute](../looped-models-and-test-time-compute/README.md) | A13, Q1, Q2, Q3, Q4 |

## How to read a rule

- **Practice** is the tribal knowledge: what people do, and the reason usually given.
- **Model** is what this book's model says. The model is small: mostly a model that is
  linear in its weights, trained by gradient descent on squared error, and a few simple
  layers. Each statement carries its label:
  - **proved**: checked by the Lean proof checker, for the model named;
  - **measured**: a number from a notebook in this repository, often one run;
  - **argued**: reasoning from proved facts, not itself proved;
  - **recollected**: from the literature, not checked here.
- **Verdict** compares the two:
  - *agrees*: the model gives the same advice;
  - *sharpens*: the same advice, with a number or a condition;
  - *limits*: the advice holds only in some cases, and the model says which;
  - *disagrees*: the model says otherwise;
  - *new*: the model says something that has no common saying.
- **Read** is the page to go back to.

A rule that is **proved** is proved for the book's model, not for your network. Treat
it as a strong hint about a real network, and treat **argued** and **measured** as weaker
hints.

**For an agent.** Go through the groups that apply to the run in order. For each rule, tick
it, or write one line on why the run departs from it. Do not quote a rule as "proved"
without the words "for a model linear in its weights" or whatever model the rule names.

## Formulas

Most formulas in the rules are two formulas, solved for different unknowns. Each is broken down below,
part by part. Every formula, the table that turns one setting into another, and the Python for a
calculator are on their own page: **[Formulas](../formulas/README.md)**.

The formulas ask for numbers of the model, such as the strength of a pattern. A training repository does not hold
those. It holds a step count, a batch size and a learning rate. The page
**[Fixing the hyperparameters of a repository](../fixing-a-repository/README.md)** goes from what a repository
holds to the rules: what to read from the code, what to measure, what each rule then decides, and what the rules
do not decide.

### Formula 1: what is left after $n$ repeats

$$\text{left} \;=\; \rho^{\,n}, \qquad \rho_k \;=\; 1-\eta\,(s_k+\mu) \ \text{ for training}$$

- $\text{left}$: how much of something is still there: the error of a pattern, a signal sent through
  layers, the memory kept by a gate.
- $n$: the number of repeats: training steps, layers, or time steps.
- $\rho$: the factor by which it is multiplied at every repeat. This is the one number that decides the
  rest.
- $\rho_k$: the factor of pattern $k$ in training.
- $\eta$: the learning rate.
- $\mu$: the weight decay.
- $s_k$: the strength of pattern $k$, an eigenvalue of `features @ features.T`. A strong pattern
  has a small $\rho_k$ and is learned fast; a weak one has $\rho_k$ near one and is learned slowly.
- What it gives, by solving for another unknown:
  - $\lvert\rho\rvert < 1$ gives the largest learning rate (rule O1);
  - how many repeats until little is left gives the clock of a pattern, $1/(\eta s)$ (rule O10);
  - with a gate or a gain in place of $\rho$ it gives the rules on memory and depth.

### Formula 2: the expected error

$$f_k = \frac{s_k}{s_k+\mu}\,(1-\rho_k^{\,t}), \qquad
\text{expected error} \;=\; \sum_k \Bigl[(1-f_k)^2\,a_k^2 \;+\; f_k^2\,\sigma^2\Bigr]$$

- $t$: the number of training steps taken.
- $f_k$: the share of pattern $k$ that training has learned, from 0 (nothing) to 1 (all of it).
  - $\dfrac{s_k}{s_k+\mu}$: the most that weight decay lets training reach. With $\mu = 0$ it is 1.
  - $(1-\rho_k^{\,t})$: how much of that has been reached after $t$ steps. It is Formula 1, turned round:
    what is not left.
- $a_k$: how much of the true labels lies along pattern $k$ (the signal).
- $\sigma^2$: the variance of the noise on each label.
- $(1-f_k)^2\,a_k^2$: the signal still missing. It falls as the pattern is learned.
- $f_k^2\,\sigma^2$: the noise let in. It grows as the pattern is learned, because a learned pattern also
  fits the noise along it.
- $\sum_k$: add over all patterns. The error is the missing signal plus the noise let in.
- What it gives: stopping early is worth it for a pattern when $a_k^2/\sigma^2$ is small, and the best
  share to learn is $a^2/(a^2+\sigma^2)$ (rules T2 and T4).
