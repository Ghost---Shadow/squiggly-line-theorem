# Test-time compute: three ways to spend more on one question

**Proofs:** [`TestTimeCompute.lean`](TestTimeCompute.lean), with [`LoopedNetworks.lean`](../looped-transformers/LoopedNetworks.lean), [`Amplification.lean`](../../connection-to-double-descent/amplification/Amplification.lean) and [`Averaging.lean`](Averaging.lean), [`TestTimeOpen.lean`](TestTimeOpen.lean) and [`TurnsAtTestTime.lean`](TurnsAtTestTime.lean).
**Experiments:** [`test_time_compute.ipynb`](test_time_compute.ipynb), [`ttc_network_samples.ipynb`](ttc_network_samples.ipynb).

> **Why it matters.** Extra computation on one question can reduce some errors and not others. This page
> says which of the three ways removes what.
>
> **Where it fits.** The last page of the transformer part, after [Looped transformers, as the wind
> tunnel in a loop](../looped-transformers/README.md).

> A trained model can spend more computation on one question in three ways: run more
> loops, take more steps before it answers, or draw more samples and combine them. Samples
> that are averaged lose their noise and keep their bias. Samples that are checked fail
> together with a chance that falls geometrically, if there is a checker. Averaging adds no
> slope; a vote or a checker can add turns that no single sample has.

**How to read this page.** Section 1 is the picture and the names. Sections 2 to 4 are the
samples: averaged, voted on, checked. Each theorem has its statement in plain words and in
Lean, the idea of the proof, and an example by hand. Section 5 recalls what is proved for
loops and steps. Section 6 puts the forms side by side. Section 7 has the measured numbers.

**Prerequisites.** *Bias* and *variance* from
the chapter [Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md). *Slope limit* and *squiggle* from the
[preliminaries](../../front-and-back-matter/preliminaries/README.md).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. The three forms

![Three panels. More loops: one layer whose output is led back to its input T times; each loop multiplies the error by K if the layer shrinks. More samples: the question goes into k copies of the model, and their outputs are combined by averaging, voting or checking; averaging divides the noise by k and keeps the bias, and with a checker all tries fail with chance (1 - p) to the power k. More steps: a chain of steps that write intermediate results before the answer; rounds of amplifying raise the steps to a power.](ttc-three-forms-diagram.png)

*Test-time compute* is computation spent when the model is used, with its weights fixed.

| Form | What is repeated | Names in the literature (**recollected**) |
|---|---|---|
| **More loops** | one layer, on its own output | looped and universal transformers, deep equilibrium models, the sampling steps of a diffusion model |
| **More steps** | the whole model, on what it has written so far | chain of thought, a scratchpad, search |
| **More samples** | the whole model, on the same question, with different random draws | ensembles and dropout at test time, test-time augmentation, self-consistency (a vote over sampled answers), best-of-`k` with a verifier |

The weights do not change in any of them. What changes is how many times they are used.

## 2. Samples that are averaged

A model that answers at random gives, on one question, the truth plus a miss. Split the
miss in two: the **bias**, the part every sample shares, and the **noise**, the part that
differs from sample to sample and averages to zero.

### Theorem 1 (the bias stays, the noise is divided by the count)

> If the noise of different samples is uncorrelated and has variance `v`, the expected
> squared distance from the average of `k` samples to the truth is `bias² + v / k`
> (**proved**).

```lean
theorem average_of_samples_keeps_the_bias_and_divides_the_noise_by_the_count
    {Samples : Type*} [Fintype Samples] [DecidableEq Samples] [Nonempty Samples]
    (noise : Outcomes → Samples → ℝ)
    (truth bias : ℝ)
    {noise_variance : ℝ}
    (noise_has_mean :
      ∀ sample, Integrable (fun outcome => noise outcome sample)
          sampling_distribution)
    (noise_mean_zero :
      ∀ sample, ∫ outcome, noise outcome sample ∂sampling_distribution = 0)
    (products_have_mean :
      ∀ sample other, Integrable
          (fun outcome => noise outcome sample * noise outcome other)
        sampling_distribution)
    (noise_is_uncorrelated :
      ∀ sample other,
        ∫ outcome, noise outcome sample * noise outcome other
            ∂sampling_distribution
          = if sample = other then noise_variance else 0) :
    let sample_count : ℝ := Fintype.card Samples
    let average_of_samples : Outcomes → ℝ :=
      fun outcome => (∑ sample, (truth + bias + noise outcome sample)) / sample_count
    ∫ outcome, (average_of_samples outcome - truth) ^ 2 ∂sampling_distribution
      = bias ^ 2 + noise_variance / sample_count := by
```

**Idea of the proof.** The average minus the truth is the bias plus the average of the
noise. The cross term averages to zero (`bias_variance`). The square of the average noise
is a sum over pairs of samples; only the `k` pairs of a sample with itself are left, each
with weight `1/k²`.

**Example (by hand).** Bias 0.1 and noise variance 0.04.

| samples `k` | bias² | noise part `v / k` | error |
|---|---|---|---|
| 1 | 0.01 | 0.04 | 0.05 |
| 4 | 0.01 | 0.01 | 0.02 |
| 16 | 0.01 | 0.0025 | 0.0125 |
| any number | 0.01 | above 0 | above 0.01 |

### Theorems 2 to 4 (what that costs)

> The error never gets below `bias²`. Each halving of the noise part costs as many samples
> again as have been drawn so far. The noise part is at most a target exactly when
> `k ≥ v / target` (all **proved**).

```lean
theorem averaging_samples_never_gets_below_the_bias
    {bias noise_variance sample_count : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (sample_count_is_positive : 0 < sample_count) :
    bias ^ 2 ≤ bias ^ 2 + noise_variance / sample_count := by
```

```lean
theorem doubling_the_samples_halves_the_noise_part
    (noise_variance : ℝ)
    {sample_count : ℝ}
    (sample_count_is_positive : 0 < sample_count) :
    noise_variance / (2 * sample_count)
        = (noise_variance / sample_count) / 2 := by
```

```lean
theorem sample_count_for_a_target_noise_part
    {noise_variance sample_count target : ℝ}
    (sample_count_is_positive : 0 < sample_count)
    (target_is_positive : 0 < target) :
    noise_variance / sample_count ≤ target
        ↔ noise_variance / target ≤ sample_count := by
```

In the example, a noise part of 0.001 needs `0.04 / 0.001 = 40` samples, and 0.0001 needs
400. The return on each new sample falls.

### Theorem 5 (samples that share part of their noise)

> If the noise of two different samples has the share `c` of its variance in common, the
> error of the average is `bias² + v (c + (1 − c) / k)`. More samples remove only the part
> that is not shared (**proved**).

```lean
theorem averaging_correlated_samples_stalls_at_the_shared_part
    {Samples : Type*} [Fintype Samples] [DecidableEq Samples] [Nonempty Samples]
    (noise : Outcomes → Samples → ℝ)
    (truth bias : ℝ)
    {noise_variance shared_share : ℝ}
    (noise_has_mean :
      ∀ sample, Integrable (fun outcome => noise outcome sample)
          sampling_distribution)
    (noise_mean_zero :
      ∀ sample, ∫ outcome, noise outcome sample ∂sampling_distribution = 0)
    (products_have_mean :
      ∀ sample other, Integrable
          (fun outcome => noise outcome sample * noise outcome other)
        sampling_distribution)
    (noise_is_correlated :
      ∀ sample other,
        ∫ outcome, noise outcome sample * noise outcome other
            ∂sampling_distribution
          = if sample = other then noise_variance
              else shared_share * noise_variance) :
    let sample_count : ℝ := Fintype.card Samples
    let average_of_samples : Outcomes → ℝ :=
      fun outcome => (∑ sample, (truth + bias + noise outcome sample)) / sample_count
    ∫ outcome, (average_of_samples outcome - truth) ^ 2 ∂sampling_distribution
      = bias ^ 2
        + noise_variance * (shared_share + (1 - shared_share) / sample_count) := by
```

In the example with `c = 0.25`: the error goes to `0.01 + 0.04 × 0.25 = 0.02`, however many
samples are drawn. (**Recollected:** this is the formula behind random forests, where the
trees are made different on purpose so that `c` is small.)

### Averaging adds no slope

The average of several curves is never steeper than the steepest of them (**proved**,
`average_slope_is_at_most_steepest_member`,
[Averages](../../connection-to-ensembles-and-diffusion/averaging/README.md)). So if every sample is a curve too
gentle to follow the truth, their average is too. In this book's words: a miss that needs
a steeper line is bias, and averaging does not touch it.

> **Key takeaway.** Averaging samples is a cure for noise and for nothing else.

## 3. Votes

When the answer is a class and not a number, the samples vote.

### Theorem 6 (a vote of three)

> Each of three independent samples is right with chance `p`. The majority is right with
> chance `p³ + 3p²(1 − p)`. That is more than `p` exactly when `p > 1/2` (**proved** for
> the comparison; the count of the cases is by hand).

```lean
theorem majority_of_three_beats_one_sample_exactly_when_one_sample_beats_a_coin
    {right_chance : ℝ}
    (right_chance_is_positive : 0 < right_chance)
    (right_chance_is_below_one : right_chance < 1) :
    let majority_right_chance :=
      right_chance ^ 3 + 3 * right_chance ^ 2 * (1 - right_chance)
    right_chance < majority_right_chance ↔ 1 / 2 < right_chance := by
```

**Idea of the proof.** The gain is `p (1 − p) (2p − 1)`, and only the last factor can
change sign.

**Example (by hand).** With `p = 0.7`: `0.343 + 3 × 0.49 × 0.3 = 0.784`, better than 0.7.
With `p = 0.4`: `0.064 + 3 × 0.16 × 0.6 = 0.352`, worse than 0.4.

For more votes, the chance that the majority is not right is at most
`exp(−2k (p − 1/2)²)` when `p ≥ 1/2` (**proved**; Hoeffding's inequality):

```lean
theorem majority_of_any_number_of_samples_is_wrong_with_chance_at_most_hoeffding
    {Outcomes : Type*} [MeasurableSpace Outcomes]
    (chance : Measure Outcomes) [IsProbabilityMeasure chance]
    (right : ℕ → Outcomes → ℝ)
    (right_chance : ℝ) (beats_a_coin : 1 / 2 ≤ right_chance)
    (answers_are_measurable : ∀ k, AEMeasurable (right k) chance)
    (answers_are_yes_or_no : ∀ k, ∀ᵐ outcome ∂chance, right k outcome ∈ Set.Icc (0 : ℝ) 1)
    (each_is_right_with_the_chance : ∀ k, ∫ outcome, right k outcome ∂chance = right_chance)
    (answers_are_apart : iIndepFun right chance)
    (vote_count : ℕ) :
    let majority_is_not_right :=
      {outcome | ∑ k ∈ Finset.range vote_count, right k outcome ≤ vote_count / 2}
    chance.real majority_is_not_right
      ≤ Real.exp (-(2 * vote_count * (right_chance - 1 / 2) ^ 2)) := by
```

With `p < 1/2` the majority is wrong with a chance that goes to 1 (the same bound for the
wrong answers, **argued**; Condorcet's jury theorem, 1785, **recollected**). A vote makes the
likely answer certain. On a question where the likely answer is the wrong one, it makes the
wrong answer certain.

## 4. Tries with a checker

Suppose a wrong answer can be told from a right one: a proof that checks, a test that
passes, a puzzle whose solution can be verified. Then the model can try until a try
passes.

### Theorem 7 (all tries fail with the failure chance to the power of the tries)

> For `k` independent tries, the chance that every one is wrong is the chance that one is
> wrong, to the power `k` (**proved**, on the product of `k` copies of the distribution of
> answers).

```lean
theorem chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries
    {Answers : Type*} [MeasurableSpace Answers]
    (answer_distribution : Measure Answers) [IsProbabilityMeasure
        answer_distribution]
    (wrong_answers : Set Answers)
    (try_count : ℕ) :
    let independent_tries : Measure (Fin try_count → Answers) :=
      Measure.pi (fun _ => answer_distribution)
    let every_try_fails : Set (Fin try_count → Answers) :=
      Set.pi Set.univ (fun _ => wrong_answers)
    independent_tries.real every_try_fails
      = (answer_distribution.real wrong_answers) ^ try_count := by
```

### Theorems 8 and 9 (geometric, and how many tries)

> With a success chance `p` for one try, `(1 − p)ᵏ ≤ exp(−k p)`. So
> `k ≥ ln(1/δ) / p` tries bring the chance of failure down to `δ` (**proved**).

```lean
theorem chance_that_every_try_fails_falls_geometrically
    {success_chance : ℝ}
    (success_chance_is_at_most_one : success_chance ≤ 1)
    (try_count : ℕ) :
    (1 - success_chance) ^ try_count
        ≤ Real.exp (-(try_count * success_chance)) := by
```

```lean
theorem enough_tries_make_failure_as_rare_as_wanted
    {success_chance allowed_failure : ℝ}
    (success_chance_is_positive : 0 < success_chance)
    (success_chance_is_at_most_one : success_chance ≤ 1)
    (allowed_failure_is_positive : 0 < allowed_failure)
    (try_count : ℕ)
    (enough_tries : Real.log (1 / allowed_failure) / success_chance
        ≤ try_count) :
    (1 - success_chance) ^ try_count ≤ allowed_failure := by
```

**Example (by hand).** With `p = 0.2`: ten tries all fail with chance `0.8¹⁰ = 0.107`
(the bound gives `exp(−2) = 0.135`). For a failure chance of 0.01 the theorem asks for
`ln(100) / 0.2 = 23.03`, so 24 tries. (21 are in fact enough: `0.8²¹ = 0.0092`.)

Compare the cost with Section 2. Averaging buys a factor of ten in the noise part with ten
times the samples. A checker buys a factor of ten in the failure chance with a fixed
number of extra tries, `ln(10) / p`.

### Theorem 10 (mixed difficulty)

> If the questions differ in their success chance, the share of questions on which all `k`
> tries fail is at least `(1 − average chance)ᵏ` (**proved**; Jensen's inequality).

```lean
theorem questions_of_mixed_difficulty_fail_more_often_than_the_average_chance_says
    {Questions : Type*} [Fintype Questions] [Nonempty Questions]
    (success_chance : Questions → ℝ)
    (chances_are_at_most_one : ∀ question, success_chance question ≤ 1)
    (try_count : ℕ) :
    let question_count : ℝ := Fintype.card Questions
    let average_chance := (∑ question, success_chance question) / question_count
    let share_of_questions_still_failed :=
      (∑ question, (1 - success_chance question) ^ try_count) / question_count
    (1 - average_chance) ^ try_count ≤ share_of_questions_still_failed := by
```

**Example (by hand).** Half the questions have `p = 0.4` and half have `p = 0`. The
average chance is 0.2. After ten tries the share still failed is
`(0.6¹⁰ + 1) / 2 = 0.503`, not `0.8¹⁰ = 0.107`. The easy questions are solved early and
the hard ones stay. A success rate measured over many questions overstates what more tries
will do.

### A checker that is itself noisy

Let the quality of each of `k` candidates be a standard bell-curve number, and let the checker
see the quality plus its own bell-curve noise of standard deviation `τ`. The checker picks the
highest score. Given a score `s`, the expected quality is `s / (1 + τ²)`, and the highest of
`k` scores is `√(1 + τ²)` times the highest of `k` standard numbers. So the expected quality of
the pick is

`(expected best of k) / √(1 + τ²)`

(**proved**):

```lean
theorem best_of_a_noisy_checker_averages_to_the_exact_best_over_root_of_one_plus_noise_squared
    (candidate_count : ℕ) [NeZero candidate_count] (noise_size : ℝ)
    (pick : (Fin candidate_count → ℝ) → Fin candidate_count)
    (pick_is_measurable : Measurable pick)
    (pick_takes_a_highest_score :
      ∀ (scores : Fin candidate_count → ℝ) i, scores i ≤ scores (pick scores)) :
    let highest := fun numbers : Fin candidate_count → ℝ =>
      Finset.univ.sup' Finset.univ_nonempty numbers
    let best_of_exact_checker :=
      ∫ numbers, highest numbers ∂Measure.pi fun _ : Fin candidate_count => gaussianReal 0 1
    ∫ draw, draw (Sum.inl (pick (GET_SCORES noise_size draw)))
        ∂QUALITIES_AND_NOISES candidate_count
      = best_of_exact_checker / Real.sqrt (1 + noise_size ^ 2) := by
```

A checker whose noise is as large as the spread of the candidates (`τ = 1`) keeps
`1/√2 = 71%` of the gain of an exact one.

### Where the checker comes from

The whole section rests on being able to check an answer for less than it costs to find
one. Whether that is always so is the open question of
[P versus NP](../../connection-to-famous-problems/parity-is-a-zigzag/README.md). Where there is no checker, the samples can only be
averaged or voted on, and Sections 2 and 3 apply.

## 5. More loops, more steps

These are proved elsewhere in the book. The statements, for comparison:

| Form | Statement | Theorem (**proved**) |
|---|---|---|
| A loop that shrinks, with the input fed in | each loop multiplies the distance to the answer by the shrink factor `K < 1` | `each_loop_multiplies_the_distance_to_the_answer_by_the_shrink_factor` |
| The same loop | the size of the last step bounds the distance still to go, so the loop carries its own stopping rule | `last_step_bounds_the_distance_to_the_answer` |
| A loop that folds (the tent) | each loop doubles the squiggles, with the same parameters, and doubles the slope | `tent_loop_outgrows_any_squiggles_per_parameter` |
| Steps taken one after another | rounds of amplifying raise the number of steps to a power | `rounds_of_amplifying_raise_the_steps_to_a_power` |
| A step with a small error, used many times | the errors add up, and stay bounded if the step shrinks | `distilled_step_used_many_times_stays_within_the_error_sum`, `shrinking_steps_keep_the_error_bounded` |

The pages are [Looped transformers](../looped-transformers/README.md) and
[Amplification and distillation](../../connection-to-double-descent/amplification/README.md).

### One budget, loops against samples

Suppose `budget` passes of one layer can be spent, `t` per sample, so that there are
`budget / t` samples. Suppose each loop shrinks the distance to the right answer by `K` and one
sample has noise of variance `v` that the loops do not change. The error is
`start² K^(2t) + v t / budget`. One more loop per sample lowers it exactly when
`v / budget < start² K^(2t) (1 − K²)`: what the loop removes is more than the noise it lets back
in by leaving fewer samples (**proved**; whole numbers of samples are not asked for):

```lean
theorem one_more_loop_per_sample_pays_exactly_while_it_removes_more_than_the_noise_it_adds
    (start shrink variance : ℝ) {budget : ℝ} (budget_is_positive : 0 < budget)
    (loops : ℕ) :
    let error := fun t : ℕ => start ^ 2 * shrink ^ (2 * t) + variance * t / budget
    let removed_by_the_loop := start ^ 2 * shrink ^ (2 * loops) * (1 - shrink ^ 2)
    let noise_let_back_in := variance / budget
    error (loops + 1) < error loops ↔ noise_let_back_in < removed_by_the_loop := by
```

This is a split between loops and samples under those two assumptions. More steps of the whole
model are not in it.

## 6. Side by side

| Form | Error after `k` units of compute | What it cannot remove | What it needs |
|---|---|---|---|
| Average of samples | `bias² + v / k`: falls as one over `k` | the bias, and noise the samples share | samples whose noise differs |
| Vote | wrong with chance at most `exp(−2k (p − 1/2)²)` (**proved**) | a question where one sample is right less than half the time: the vote makes it worse | one sample that beats a coin |
| Tries with a checker | all fail with chance `(1 − p)ᵏ`: geometric | a question the model never gets right (`p = 0`) | an exact checker |
| Loops that shrink | distance `Kᵏ` times the first: geometric | a wrong resting point of the layer | a layer that shrinks, with the input fed in |
| Loops that fold, and steps | squiggles double per loop | nothing in principle; it pays in slope, so input errors double too | a layer that folds |

**What this says, in the book's terms.** The squiggly line theorem says a curve gets near
scattered targets by being steep. Averaging cannot make the model's curve steeper at test time:
the average is no steeper than its steepest member (**proved**). It is tempting to add that only
loops and steps can add squiggles. That reading **failed** (proved false):

- A **checker** that picks among flat samples `0, 1/count, ..., 1` follows any curve between 0
  and 1 to within `1 / (2 × count)`, however often it turns.

```lean
theorem a_checker_over_flat_samples_follows_any_curve
    {Inputs : Type*} (target : Inputs → ℝ) (count : ℕ) (count_pos : 0 < count)
    (target_in_range : ∀ x, 0 ≤ target x ∧ target x ≤ 1) :
    ∃ picked : Inputs → ℕ, ∀ x,
      picked x ≤ count ∧
      |(picked x : ℝ) / count - target x| ≤ 1 / (2 * count) ∧
      ∀ other ≤ count, |(picked x : ℝ) / count - target x| ≤ |(other : ℝ) / count - target x| := by
```

- A **vote** of three answers that each change once can change three times.

```lean
theorem a_vote_can_change_its_answer_more_often_than_any_voter :
    let first  := fun x : ℝ => if 1 < x then (1 : ℝ) else 0
    let second := fun x : ℝ => if x < 2 then (1 : ℝ) else 0
    let third  := fun x : ℝ => if 3 < x then (1 : ℝ) else 0
    Monotone first ∧ Antitone second ∧ Monotone third ∧
      (∀ x, MAJORITY_OF_THREE x = if 2 ≤ first x + second x + third x then 1 else 0) ∧
      MAJORITY_OF_THREE 0 = 0 ∧ MAJORITY_OF_THREE 1.5 = 1 ∧
      MAJORITY_OF_THREE 2.5 = 0 ∧ MAJORITY_OF_THREE 4 = 1 := by
```

- An **average** adds no slope, but it can add turns: a curve that only rises and one that only
  falls can average to a curve that turns twice.

```lean
theorem an_average_of_curves_with_no_turn_can_turn_twice :
    let rising  := fun x : ℝ => x ^ 3
    let falling := fun x : ℝ => -3 * x
    let average := fun x : ℝ => (rising x + falling x) / 2
    Monotone rising ∧ Antitone falling ∧
      average (-2) < average (-1) ∧ average 1 < average (-1) ∧ average 1 < average 2 := by
```

What a fold in a loop does that sampling does not is to add squiggles from the same parameters
with no checker to know the target. The checker has to hold the shape of the target itself. So:

- If the model is **noisy but right on average**, draw more samples and average them.
- If the model is **sometimes right and a checker exists**, draw more tries. This is the
  one way samples get past the model's own bias, and the checker is what pays for it.
- If the question **needs more squiggles than one pass has**, only more loops or more
  steps can supply them.

## 7. Measured

All numbers are from [`test_time_compute.ipynb`](test_time_compute.ipynb),
**one data set, one run**, items written before the run. The model: 30 wave features fitted
to 40 noisy points of `0.8 sin(1.5πx)`. A *sample* is that model with dropout left on at
test time (each feature kept with chance 0.8), so its average is the full model's answer.
Every item is evaluated at 400 test inputs with 300 repeats.

The full model is a poor one on purpose: 30 features on 40 noisy points is close to the
double descent peak. Its squared error is 0.221. That is the bias every sample shares. The
dropout noise adds 0.131 on average, so one sample has an error of 0.351.

**Averaging.**

![Mean squared error of the average of k samples against k, both axes logarithmic. Independent samples: measured points on the line 0.221 + 0.131 / k, flattening onto the horizontal line at 0.221, the full model's own error. Half-shared samples: measured points on the line 0.221 + 0.110 + 0.021 / k, flattening at 0.331.](ttc-averaging.png)

With independent samples the error follows `0.221 + 0.131 / k` (Theorem 1; largest gap 1.5
standard errors over nine values of `k`). With the dropout masks of half the features
shared between the samples of a question, it follows `0.221 + 0.110 + 0.021 / k`
(Theorem 5): at 256 samples the error is 0.336 against 0.221, because 84% of the noise is
shared. The average of 16 sampled curves was never steeper than the steepest of the 16
(200 of 200 repeats; at most 0.88 of it).

**Votes.** The class of an input is whether the target is above zero.

![Share of votes that are right against the number of votes k, for three groups of test inputs. The 348 inputs where one sample is right more than 60% of the time rise to 1. The 33 inputs where one sample is right less than 40% of the time fall to 0. The 19 inputs in between stay near one half, rising from 0.51 to 0.61.](ttc-votes.png)

A vote of 101 is right 99.99% of the time on the 348 inputs where one sample beats 0.6,
and 0.00% on the 33 inputs where one sample is below 0.4. Over all inputs the vote is
right on 89.9%, one sample on 81.2%, and the full model on 90.3%. The vote agrees with the
full model on 99.2% of the questions. So the vote recovers the model the samples come
from, and stops there.

**Tries with a checker.** A try succeeds when it lands within 0.05 of the target.

![Share of questions on which all k tries failed against k, logarithmic vertical axis. Measured points lie on the line "mean over inputs of (1 - p(x)) to the power k" and fall from 0.92 at one try to 0.12 at 64. The pooled line (1 - average chance) to the power k falls much faster, to 0.004 at 64.](ttc-tries.png)

One try succeeds with a chance of 8.3% on average; the chance differs by input, from 0 (17
inputs) to 18%. The measured share of failed questions follows the per-input formula
(Theorems 7 and 10; largest gap 2.3 standard errors) and stays above the pooled formula:
by a factor 1.35 at 16 tries, 3.0 at 32 and 29 at 64. **My prediction that the factor
would be at least 3 at 16 tries failed.** The difficulty here is mixed only mildly, so the
gap opens later than I expected; it does open.

**The same samples, three uses.**

![Mean absolute error against the number of samples k, for three uses of the same k samples. The average of the samples falls from 0.45 to 0.31 and flattens onto the full model's error, 0.31. The pick of an exact checker falls to 0.052 at 64 samples. The pick of a noisy checker falls to 0.16.](ttc-same-samples-three-uses.png)

| samples `k` | average of the `k` | pick of the exact checker | pick of a noisy checker |
|---|---|---|---|
| 1 | 0.448 | 0.448 | 0.448 |
| 4 | 0.353 | 0.207 | 0.279 |
| 16 | 0.322 | 0.096 | 0.201 |
| 64 | 0.313 | 0.052 | 0.160 |

The average stops at the full model's error, 0.310. The checker goes far below it: it is
the one use of samples that gets past the bias, and it is paid for by knowing the answer
when it sees it. The noisy checker (noise as large as the spread of the candidates' errors)
kept 70% of the exact checker's gain at 16 samples. The bell-curve derivation of Section 4
says 71%; I had predicted a band from 50% to 90%. On bell-curve numbers themselves the
derivation held within 0.3% in nine settings.

**The items.**

| | Item (written before the run) | Measured | Verdict |
|---|---|---|---|
| C1a, C2 | checks of Theorems 1 and 5 | within 1.5 and 1.1 standard errors | held |
| C1b | check: the average is no steeper than its steepest member | 200 of 200 | held |
| C3a, C3b | checks of the recollected jury theorem | 0.9999 and 0.0000 | held |
| P3c | the vote of 101 agrees with the full model on at least 95% | 99.2% | held |
| P3d | the vote is at most 0.01 more accurate than the full model | 0.899 against 0.903 | held |
| P3e | the vote is at least as accurate as one sample | 0.899 against 0.812 | held |
| C4a | checks of Theorems 7 and 10 | within 2.3 standard errors; never below the pooled line | held |
| P4a | failed questions at 16 tries are at least 3 times the pooled formula | 1.35 times | **failed** |
| C4b | check of the noisy-checker derivation on bell-curve numbers | within 0.3% | held |
| P4b | the noisy checker keeps between 50% and 90% of the gain | 70% | held |

A second read with other random draws gave the same numbers (0.229 for the average of 16,
1.34 for P4a, 0.900 for the vote, 0.70 for P4b).

### Samples from a network

The samples above come from a model that is linear in its weights, so their average is the model
without dropout. A network is not like that. Two layers of 100 tanh units trained with dropout,
2000 samples per input, one data set, 3 training seeds
([`ttc_network_samples.ipynb`](ttc_network_samples.ipynb), [predictions](PREDICTIONS-ttc-network-samples.md)
written before the run; **measured**):

| | Prediction | Measured, three seeds | Verdict |
|---|---|---|---|
| N1 | the average sample differs from dropout off by more than 5% of the sample variance | 6.4%, 4.5%, 5.5% | **failed** (one seed) |
| N2 | check: error of the average of `k` samples is `bias² + v / k` | within 0.1% | held, but true by construction: independent samples, with the bias and `v` taken from the same samples (at `k = 1` an identity), so no evidence |
| N3 | best of 64 with an exact checker is below a third of the error of the average of 64 | 0.08, 0.15, 0.07 of it | held |
| N4 | the vote of 101 agrees with the sign of the average on at least 95% | 99.5%, 99.8%, 100% | held |

![Left, the truth, the average of 200 dropout samples of a small network and its output with dropout off; the last two nearly coincide. Right, the mean squared error of the average of k samples against k, on the line bias squared plus v over k.](ttc-network-samples.png)

The gap between the average sample and the model with dropout off is small and not zero. The
three uses of samples behave as they did for the linear fit.

## 8. What to do with it

For someone who has a trained model and a budget of computation for each question.

- **Find out which kind of error the model makes before spending anything.** Draw a handful
  of samples for questions with known answers. If the samples scatter around the right
  answer, the error is noise. If they agree with each other and are wrong, the error is
  bias, and no number of samples removes it (**proved**:
  `averaging_samples_never_gets_below_the_bias`).
- **Noise: average, and stop early.** Doubling the samples halves the noise part
  (**proved**: `doubling_the_samples_halves_the_noise_part`), so the first few samples buy
  most of what there is to buy. `sample_count_for_a_target_noise_part` gives the count for
  a target (**proved**).
- **Make the samples differ.** Noise that the samples share is not divided by anything
  (**proved**: `averaging_correlated_samples_stalls_at_the_shared_part`). Samples from one
  model with one prompt share more than samples from several prompts or several models
  (**argued**; not measured here).
- **Vote only when one sample beats a coin.** Below one half the vote is worse than one
  sample (**proved** for three:
  `majority_of_three_beats_one_sample_exactly_when_one_sample_beats_a_coin`; above one half
  the vote of `k` is wrong with a geometrically small chance, **proved**:
  `majority_of_any_number_of_samples_is_wrong_with_chance_at_most_hoeffding`). Measure the accuracy of one sample first.
- **If a checker exists, use tries, not a vote.** The chance that every try fails falls
  geometrically (**proved**: `chance_that_every_try_fails_falls_geometrically`), and
  `enough_tries_make_failure_as_rare_as_wanted` gives the count (**proved**). Expect less
  than the average success chance promises when the questions differ in difficulty
  (**proved**: `questions_of_mixed_difficulty_fail_more_often_than_the_average_chance_says`;
  **measured**: 1.35 times the pooled formula at 16 tries, one seed, and the prediction of
  3 times failed).
- **A noisy checker still pays.** In the run it kept 70% of the gain (**measured**, one
  seed; 71% on bell-curve numbers, **proved**:
  `best_of_a_noisy_checker_averages_to_the_exact_best_over_root_of_one_plus_noise_squared`).
- **If the question needs more squiggles than one pass has, samples will not help.** An
  average is no steeper than its steepest member (**measured**: 200 of 200). Spend the
  budget on loops or steps: the page [Looped transformers](../looped-transformers/README.md)
  says which loops pay.
- **Loops against samples:** add a loop while what it removes is more than the noise it lets
  back in (**proved** for a shrinking loop with a fixed noise per sample:
  `one_more_loop_per_sample_pays_exactly_while_it_removes_more_than_the_noise_it_adds`). How to
  split a budget that also buys steps is open.

## Key takeaways

- **Averaging** divides the noise by the number of samples and leaves the bias. Shared
  noise stays too.
- **Voting** helps exactly when one sample is right more than half the time.
- **A checker** turns samples into tries, and the chance that all fail falls
  geometrically. Questions of mixed difficulty fall more slowly than the average chance
  says.
- **Loops and steps** can add squiggles from the same parameters. An average of samples adds no
  slope. A vote or a checker can add turns that no sample has.

## What is not shown

- The samples are taken as independent, or correlated in the one way Theorem 5 states.
  Samples from a language model at a fixed temperature are neither checked nor modelled here;
  the network of Section 7 is a small regression model.
- The checker's noise and the candidates' qualities are bell-curve numbers.
- The split of a budget is between loops and samples only. Steps are not in it. **Open.**
- The cost of the checker itself is not counted.

## Run it yourself

```bash
cd book && lake build «connection-to-transformers».«test-time-compute».TestTimeCompute
jupyter nbconvert --to notebook --execute --inplace book/connection-to-transformers/test-time-compute/test_time_compute.ipynb
jupyter nbconvert --to notebook --execute --inplace book/connection-to-transformers/test-time-compute/ttc_network_samples.ipynb
```

## Our contributions

The statements are textbook probability; the page adds one run with one failed prediction.

- **New proof in Lean.** A checker over flat samples follows any curve in `[0, 1]`, a majority of three
  can change more often than any voter, and an average of a rising and a falling curve can turn twice; the
  proofs checked by Lean (`a_checker_over_flat_samples_follows_any_curve`,
  `a_vote_can_change_its_answer_more_often_than_any_voter`,
  `an_average_of_curves_with_no_turn_can_turn_twice`) were written for this book. **proved**. The facts are
  elementary.

- **Negative result.** The prediction that the share of questions failing all 16 tries would be at least
  3 times the figure from the average success chance **failed**: it was 1.35 times (one data set, one
  run).
- **New measurement.** A checker whose noise is as large as the spread of the candidates kept 70% of an
  exact checker's gain at 16 samples, against 71% from a bell-curve derivation (one data set, one run).
  **measured**.
- **New proof in Lean.** The error of an average of correlated samples and the failure chance of
  independent tries; the proofs checked by Lean
  (`averaging_correlated_samples_stalls_at_the_shared_part`,
  `chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries`) were written for this book.
  **proved**.
- **New proof in Lean.** The pick of a noisy checker among bell-curve candidates is worth the pick
  of an exact one over `√(1 + τ²)`; the proof checked by Lean
  (`best_of_a_noisy_checker_averages_to_the_exact_best_over_root_of_one_plus_noise_squared`) was
  written for this book. **proved**.
- **Known.** The bias and variance of an average of correlated predictors, the formula behind random
  forests.
- **Known.** Condorcet's jury theorem with Hoeffding's rate, best-of-k with a verifier, and Jensen's
  inequality for questions of mixed difficulty.
