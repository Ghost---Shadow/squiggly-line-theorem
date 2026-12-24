# What the loss cannot see

**Proofs:** [`Initialisation.lean`](Initialisation.lean), [`Marginal.lean`](Marginal.lean), [`RandomFunction.lean`](RandomFunction.lean), [`Verdict.lean`](../the-sine/Verdict.lean), [`RandomPhase.lean`](../the-sine/RandomPhase.lean).
**Experiments:** [`the_blind_loss.ipynb`](the_blind_loss.ipynb), with the predictions for its newer checks written before their first run in [`PREDICTIONS-blind-loss.md`](PREDICTIONS-blind-loss.md); [`initial_mse.ipynb`](initial_mse.ipynb).
**In the repository:** the measured numbers are in `blind_loss_results.json`, in the folder of this page.

> **Why it matters.** The loss at the start is what training begins from. A flat random model and a jagged one with the same spread of outputs at each input start with the same loss on any data, so a squiggly start is not a head start in the loss.
>
> **Where it fits.** The Learning claim, which turns out false: closer does not mean a lower loss at the start. Together with the chapters [Slope](../slope/README.md) and [Nearness](../nearness/README.md) it completes the theorem, which the chapter [The theorem for sines](../the-sine/README.md) states.
>
> **In short.** Averaged over the random start, a loss of `label − output` depends only on how the output is spread at each input, one input at a time (**proved**). Squared error depends on even less: the mean and mean square of the output. For one hidden layer, standard initialisation fixes both at every width (**proved**). The loss starts to see structure when training starts (**measured**: at the first step). Two of the predictions on this page **failed**.

**How to read this page.** Sections 1 and 2 give the idea and an example by hand. Sections 3 to 9 are the theorems: plain words, the Lean statement, why it is true, a measured picture. The theorem that rests on the most others comes first, so you read from the top down and Section 9 is the bottom step. Sections 10 and 11 measure what is not proved. Section 12 says what to do with it. Read a theorem's plain words first and its Lean statement only if you want the exact hypotheses.

**Prerequisites.** The idea of an average (a mean) over random draws. The chapters [Two distances](../two-distances/README.md) and [How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md). The words vertical error, nearest distance and residual are drawn in [Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (from a notebook), **argued** (a reason in words, or arithmetic not in Lean), **recollected** (from the literature, not checked here) or **open**.

## 1. The idea

Before training, a network's weights are drawn at random. So the model is random, and "the loss at the start" means the loss averaged over that draw. One draw of the starting weights is called a **draw** below.

Here are two random models. Both produce numbers between −1 and 1.

- **The flat one.** Draw one number. Output it at every input. Every draw is a flat line.
- **The jagged one.** Draw a fresh number at every input. Every draw is as squiggly as a curve can be.

Now look at one input only. The flat model gives a uniform random number there. So does the jagged one. Looking at one input at a time, you cannot tell them apart.

A regression loss looks at one input at a time. On a data point it reads the label and the model's output at that point's input, and nothing else. So the two models have the same loss on average over the draw, on any data. For a label `y` between −1 and 1, that average is `y² + 1/3` for squared error and `(1 + y²) / 2` for absolute error, for both (**argued**: arithmetic on the uniform distribution; **measured** to within 0.003 on 400,000 draws).

The distribution of the output at one single input is called the one-point **marginal**. The average loss at the start depends on the marginals, and how the output moves between two inputs, which is what "squiggly" means, does not enter (**proved** for losses of `label − output`, Section 8).

![Three panels. Left: four draws of the flat model, each a horizontal line. Middle: four draws of the jagged model, each a different random zigzag. Right: two histograms of the output at one input, flat as filled bars and jagged as a line, both level at density 0.5 from minus 1 to 1.](flat-versus-jagged.png)

*Drawn by [`the_blind_loss.ipynb`](the_blind_loss.ipynb) from random draws. The right panel is the only thing the loss can read, and there the two agree.*

The two are not alike draw by draw. On 100 data points the flat model's loss has a spread of 0.30 from draw to draw and the jagged one's 0.07, around the same average (**measured**, 50,000 draws).

## 2. An example you can do by hand

Outputs and labels are heights on the output axis, plain numbers with no
physical unit. A squared error is in output units squared, a width is a count
of hidden units, and a chance is a share of the draws.

**Two coins.** A flat model flips one coin, +1 or −1, and outputs it everywhere. A jagged model flips a fresh coin at every input. Take a data point with label 0.5. In both models the output there is +1 or −1 with equal chance. The squared error is

```
( (0.5 − 1)² + (0.5 + 1)² ) / 2  =  (0.25 + 2.25) / 2  =  1.25
```

for both.

**Two widths.** Now a network. Say every hidden unit has the value 1. Each outer weight is a coin, `+√(1 / width)` or `−√(1 / width)`. The label is 0.

| width | outputs and their chances | mean of output² | mean of size of output |
|---|---|---|---|
| 1 | −1, +1: each 1/2 | 1 | 1 |
| 4 | −2, −1, 0, 1, 2: chances 1, 4, 6, 4, 1 out of 16 | (4 + 4 + 0 + 4 + 4) / 16 = 1 | (2 + 4 + 0 + 4 + 2) / 16 = 0.75 |

The squared error is 1 at both widths. The absolute error is 1 at width 1 and 0.75 at width 4. So two networks can agree on squared error and not be spread alike.

![A schematic diagram of the two widths of the table, drawn by the notebook from the binomial counts. Top row: one hidden unit of value 1 feeding the output; the output is minus 1 or plus 1, each with chance one half; mean square 1, mean size 1. Bottom row: four units; the output is minus 2, minus 1, 0, 1 or 2 with chances 1, 4, 6, 4, 1 out of 16; mean square 1, mean size 0.75.](width-cancels-by-hand.png)

*Diagram drawn by the section "Diagrams" of [`the_blind_loss.ipynb`](the_blind_loss.ipynb) from the numbers of the table. Look at the titles on the right: the first number stays, the second moves.*

## 3. The same squared error at two widths

**In plain words.** Take two networks with one hidden layer and different numbers of hidden units. Draw the outer weights of each with mean zero and mean square `outer_scale` divided by its own width. Let the hidden units of both have the same mean square. Then both have the same average squared error at the start, on every label. The two may use different widths, different weight distributions and different activations.

```lean
theorem expected_squared_error_at_start_is_same_at_two_widths
    {OtherUnits : Type*} [Fintype OtherUnits] [DecidableEq OtherUnits]
    {FirstLayer OtherFirstLayer : Type*}
    [MeasurableSpace FirstLayer] [MeasurableSpace OtherFirstLayer]
    [Nonempty Units] [Nonempty OtherUnits]
    (weight_distribution other_weight_distribution : Measure ℝ)
    [IsProbabilityMeasure weight_distribution]
    [IsProbabilityMeasure other_weight_distribution]
    (first_layer_distribution : Measure FirstLayer)
    (other_first_layer_distribution : Measure OtherFirstLayer)
    [IsProbabilityMeasure first_layer_distribution]
    [IsProbabilityMeasure other_first_layer_distribution]
    (hidden : Units → FirstLayer → ℝ)
    (other_hidden : OtherUnits → OtherFirstLayer → ℝ)
    {outer_scale : ℝ}
    {hidden_mean_square : ℝ}
    (weight_is_square_integrable :
      MemLp (fun weight : ℝ => weight) 2 weight_distribution)
    (other_weight_is_square_integrable :
      MemLp (fun weight : ℝ => weight) 2 other_weight_distribution)
    (weight_mean_is_zero : ∫ weight, weight ∂weight_distribution = 0)
    (other_weight_mean_is_zero :
      ∫ weight, weight ∂other_weight_distribution = 0)
    (weight_mean_square_is_scale_over_width :
      ∫ weight, weight ^ 2 ∂weight_distribution
        = outer_scale / Fintype.card Units)
    (other_weight_mean_square_is_scale_over_width :
      ∫ weight, weight ^ 2 ∂other_weight_distribution
        = outer_scale / Fintype.card OtherUnits)
    (hidden_is_square_integrable :
      ∀ unit, MemLp (hidden unit) 2 first_layer_distribution)
    (other_hidden_is_square_integrable :
      ∀ unit, MemLp (other_hidden unit) 2 other_first_layer_distribution)
    (hidden_mean_square_is_same :
      ∀ unit, ∫ first_layer, hidden unit first_layer ^ 2
        ∂first_layer_distribution = hidden_mean_square)
    (other_hidden_mean_square_is_same :
      ∀ unit, ∫ first_layer, other_hidden unit first_layer ^ 2
        ∂other_first_layer_distribution = hidden_mean_square)
    (label : ℝ) :
    let prior :=
      (Measure.pi (fun _ : Units => weight_distribution)).prod
        first_layer_distribution
    let other_prior :=
      (Measure.pi (fun _ : OtherUnits => other_weight_distribution)).prod
        other_first_layer_distribution
    let output := fun parameters : (Units → ℝ) × FirstLayer =>
      ∑ unit, parameters.1 unit * hidden unit parameters.2
    let other_output :=
      fun parameters : (OtherUnits → ℝ) × OtherFirstLayer =>
        ∑ unit, parameters.1 unit * other_hidden unit parameters.2
    let expected_squared_error :=
      ∫ parameters, (label - output parameters) ^ 2 ∂prior
    let other_expected_squared_error :=
      ∫ parameters, (label - other_output parameters) ^ 2 ∂other_prior
    expected_squared_error = other_expected_squared_error := by
```

*Read aloud:* two such networks have the same expected squared error for every label.

The notation: `Units` is the set of hidden units, and `Fintype.card Units` is how many there are, the width. `Measure.pi (fun _ => weight_distribution)` draws one outer weight for each unit, independently. `.prod` draws a pair, the two parts independently: here the outer weights and the first layer. `MemLp ... 2 ...` says that a square has a finite mean. `hidden unit first_layer` is the value of one hidden unit at the input, for one draw of the first layer.

**Why it is true.** Section 4 gives each network's error as a formula with no width in it: `label² + outer_scale × hidden_mean_square`. The two formulas are the same.

![Left: the distribution of the output at one input, on a log scale, for network A, width 2 with coin weights and ReLU units, which has a tall spike at zero and heavy tails, and network B, width 1024 with Gaussian weights and sine units, which is a smooth bell. Right: bars of mean error at label 0. Squared error: A 1.251, B 1.252, control 0.998. Absolute error: A 0.762, B 0.893, control 0.798.](two-widths-same-squared-loss.png)

**Measured** (1,000,000 draws each, one input, `outer_scale` 2): the squared errors of A and B differ by at most 0.0013 over the labels 0, 0.5 and −1. Their absolute errors at label 0 are 0.762 and 0.893. The control, a network whose hidden mean square is 0.5 where A's is 0.625, differs in squared error by 0.253, so that hypothesis is needed.

**Key takeaway.** Squared error at the start cannot tell these two networks apart. Another loss can.

**A common misunderstanding.** The same loss at every width does not mean the same distribution of outputs at every width. Squared error reads only two numbers, the mean of the output and the mean of its square:

```
mean((label − output)²) = label² − 2 × label × mean(output) + mean(output²)
```

A narrow network and a wide one can agree on those two numbers while their outputs are spread in different shapes (**argued** by that line; **measured** in the picture above, and shown by hand in Section 2). So a flat graph of squared error against width does not show equal marginals across widths, and does not need them.

## 4. No width in the expected squared error

**In plain words.** Under the same assumptions, the average squared error at the start is `label² + outer_scale × hidden_mean_square`. The width does not appear.

```lean
theorem expected_squared_error_at_start_has_no_width
    {FirstLayer : Type*} [MeasurableSpace FirstLayer]
    [Nonempty Units]
    (weight_distribution : Measure ℝ)
    [IsProbabilityMeasure weight_distribution]
    (first_layer_distribution : Measure FirstLayer)
    [IsProbabilityMeasure first_layer_distribution]
    (hidden : Units → FirstLayer → ℝ)
    {outer_scale : ℝ}
    {hidden_mean_square : ℝ}
    (weight_is_square_integrable :
      MemLp (fun weight : ℝ => weight) 2 weight_distribution)
    (weight_mean_is_zero : ∫ weight, weight ∂weight_distribution = 0)
    (weight_mean_square_is_scale_over_width :
      ∫ weight, weight ^ 2 ∂weight_distribution
        = outer_scale / Fintype.card Units)
    (hidden_is_square_integrable :
      ∀ unit, MemLp (hidden unit) 2 first_layer_distribution)
    (hidden_mean_square_is_same :
      ∀ unit, ∫ first_layer, hidden unit first_layer ^ 2
        ∂first_layer_distribution = hidden_mean_square)
    (label : ℝ) :
    let prior :=
      (Measure.pi (fun _ : Units => weight_distribution)).prod
        first_layer_distribution
    let output := fun parameters : (Units → ℝ) × FirstLayer =>
      ∑ unit, parameters.1 unit * hidden unit parameters.2
    let expected_squared_error :=
      ∫ parameters, (label - output parameters) ^ 2 ∂prior
    expected_squared_error
      = label ^ 2 + outer_scale * hidden_mean_square := by
```

*Read aloud:* the expected squared error at the start is the label squared plus the scale times the mean square of one hidden unit.

**Why it is true.** Open the square, as in the line above. Section 5 says the middle term is zero and the last one is `outer_scale × hidden_mean_square`.

![Three panels, one for each label 0, 0.5 and minus 1, of mean squared error against width from 1 to 1024. The measured points lie on a dashed line at label squared plus 1.25 at every width. The control with an output bias starts about 0.33 higher at width 1 and comes down to the line as the width grows.](squared-error-against-width.png)

**Measured** (1,000,000 draws at each of seven widths, ReLU units, Gaussian outer weights): the largest miss from the formula is 0.0079. The control adds an output bias, which the theorem does not have. At width 1 and label 0 it misses by 0.336.

**Key takeaway.** For one hidden layer, a wider network does not start with a lower squared error.

## 5. The mean is zero and the mean square has no width

**In plain words.** The network adds up its hidden units, each multiplied by an outer weight:

```
output = sum over the hidden units of outer_weight × hidden_value
```

Draw the outer weights independently of each other and of the first layer, with mean zero and mean square `outer_scale / width`. Suppose every hidden unit has the same mean square at the input. Then the mean of the output is zero, and the mean of the squared output is `outer_scale × hidden_mean_square`. It needs no Gaussian weights and no ReLU. Standard schemes choose the weight scale this way to keep the size of signals level (**recollected** [@glorot2010understanding; @he2015delving]).

```lean
theorem output_mean_is_zero_and_mean_square_has_no_width
    {FirstLayer : Type*} [MeasurableSpace FirstLayer]
    [Nonempty Units]
    (weight_distribution : Measure ℝ)
    [IsProbabilityMeasure weight_distribution]
    (first_layer_distribution : Measure FirstLayer)
    [IsProbabilityMeasure first_layer_distribution]
    (hidden : Units → FirstLayer → ℝ)                 -- the value of each hidden unit at the input, for each draw of the first layer
    {outer_scale : ℝ}
    {hidden_mean_square : ℝ}
    (weight_is_square_integrable :
      MemLp (fun weight : ℝ => weight) 2 weight_distribution)
    (weight_mean_is_zero : ∫ weight, weight ∂weight_distribution = 0)
    (weight_mean_square_is_scale_over_width :
      ∫ weight, weight ^ 2 ∂weight_distribution
        = outer_scale / Fintype.card Units)
    (hidden_is_square_integrable :
      ∀ unit, MemLp (hidden unit) 2 first_layer_distribution)
    (hidden_mean_square_is_same :
      ∀ unit, ∫ first_layer, hidden unit first_layer ^ 2
        ∂first_layer_distribution = hidden_mean_square) :
    let prior :=
      (Measure.pi (fun _ : Units => weight_distribution)).prod
        first_layer_distribution                      -- outer weights and first layer, drawn independently
    let output := fun parameters : (Units → ℝ) × FirstLayer =>
      ∑ unit, parameters.1 unit * hidden unit parameters.2
    let mean_output        := ∫ parameters, output parameters ∂prior
    let mean_square_output := ∫ parameters, output parameters ^ 2 ∂prior
    mean_output = 0
      ∧ mean_square_output = outer_scale * hidden_mean_square := by
```

*Read aloud:* under those assumptions, the mean output is zero and the mean squared output is the scale times the mean square of one hidden unit.

**Why it is true.** The square of a sum is a sum over pairs of units. Two different units add nothing, because their weights are independent and have mean zero (`mean_of_two_outer_weights_multiplied`). What is left is one term for each unit, `width` terms, each `outer_scale / width` times the mean square of a unit. The width cancels.

The assumption that a hidden unit has the same mean square at every width holds when the incoming weights of each unit are drawn the same way at every width, because a unit does not know how many others there are (**argued**).

![Mean square of the output against width on log axes. Gaussian, uniform and coin weights all lie flat on the dotted line at 1.25. The control with weights not divided by the width rises in proportion to the width, to about 1300 at width 1024. The control with weights of non-zero mean rises too, to about 148.](mean-square-against-width.png)

**Measured** (1,000,000 draws, ReLU units, widths 1 to 1024, three weight distributions): the mean output is at most 0.0026 from zero and the mean square between 1.2463 and 1.2537, against 1.25. Each control breaks one hypothesis. Weights whose mean square is not divided by the width give a mean square 1019 times larger at width 1024 than at width 1. Weights with a non-zero mean give a mean output of 12.1 and a mean square of 147.8 at width 1024.

**Key takeaway.** Divide the weight variance by the width, and keep the weight mean at zero.

## 6. Sines of any frequency: the Learning claim fails

**In plain words.** Take `amplitude × sin(frequency × input + phase)` with the phase drawn uniformly round the circle. Keep one amplitude. Index a family of such models by size, with any frequencies you like. It is not true that the bigger member always starts with a smaller loss, for any loss of `label − output` and any data.

```lean
theorem learning_claim_fails_for_random_phase_sines
    (amplitude : ℝ)
    (loss_is_measurable : Measurable loss_fn)
    (frequency_of : ℕ → ℝ)
    (data_distribution : DataDistribution) :
    let sine_family := fun size =>
      MAKE_RANDOM_PHASE_SINE amplitude (frequency_of size)
    let learning_claim :=
      LEARNING_CLAIM_HOLDS loss_fn sine_family data_distribution
    ¬ learning_claim :=
```

*Read aloud:* for random-phase sines, the expected loss does not go down with every step up in size.

`LEARNING_CLAIM_HOLDS` says that the expected loss at the start is strictly smaller for every bigger size. The theorem says that this is false. That all sizes in fact have *equal* loss follows from the next statement and Section 8.

```lean
theorem frequency_does_not_change_the_marginals_of_a_random_phase_sine
    (amplitude frequency other_frequency : ℝ) :
    let sine       := MAKE_RANDOM_PHASE_SINE amplitude frequency
    let other_sine := MAKE_RANDOM_PHASE_SINE amplitude other_frequency
    sine.marginal = other_sine.marginal :=
```

*Read aloud:* two random-phase sines of one amplitude have the same marginals, whatever their frequencies.

**Why it is true.** At one input, `frequency × input` is a fixed angle. Adding a fixed angle to a uniform phase gives a uniform phase. So the output at that input is the sine of a uniform angle, and neither the frequency nor the input is left.

![Two panels against frequency 1 to 64. Left: mean squared error, level at 0.84 on the exact value for random phase, while the control with the phase fixed at 0 jumps between 0.42 and 0.96. Right: mean vertical error level at 0.75, and mean nearest distance falling from 0.59 to 0.015.](sine-frequency-against-loss.png)

**Measured** (20 data points, 2,000 phases for each frequency, 500 of them for the nearest distance): every frequency's squared error is within 2 standard errors of the exact value 0.842. The vertical error stays between 0.747 and 0.754 while the nearest distance falls from 0.594 to 0.0154. So the curve gets about 38 times nearer to the data while the loss does not move. The control, the phase fixed at 0, gives squared errors from 0.416 to 0.964.

**Key takeaway.** A random-phase sine can get as squiggly as you like and start no better.

## 7. A family with shared marginals never starts closer

**In plain words.** Take any family of random models, indexed by size, in which all members have the same marginals. Then no loss of `label − output`, on any data, goes down with every step up in size.

```lean
theorem shared_marginals_never_start_closer
    {model_family : ModelFamily Size Inputs}
    (loss_is_measurable : Measurable loss_fn)
    (all_marginals_agree :
      ∀ size other_size,
        (model_family size).marginal = (model_family other_size).marginal)
    {smaller bigger : Size}
    (smaller_lt_bigger : smaller < bigger)  -- the family has two different sizes to compare
    (data_distribution : DataDistributionOver Inputs) :
    let bigger_starts_closer :=
      STARTS_CLOSER (GET_RESIDUAL_LOSS loss_fn) model_family data_distribution
    ¬ bigger_starts_closer :=
```

*Read aloud:* if all sizes share their marginals, the bigger model does not start closer.

**Why it is true.** "Starts closer" would make the expected losses of a smaller and a bigger member different. Section 8 says they are equal.

![Three panels of mean loss against frequency for absolute, Huber and log cosh error. The random-phase sines are level in each. The control with the phase fixed at 0 moves up and down.](shared-marginals-any-loss.png)

**Measured** (the same draws as Section 6): for absolute, Huber and log cosh error the random-phase sines are level across frequencies, and the fixed-phase control moves.

**Key takeaway.** Changing the loss does not help, as long as it reads one data point at a time through `label − output`.

## 8. Equal marginals give equal expected loss

**In plain words.** Two random models with the same marginal at every input have the same expected loss, for any loss of `label − output` and any data. This is the **marginal lemma**.

A randomly initialised model is a `RandomFunction`. These are the parts of it you will see.

| Name | Meaning |
|---|---|
| `.Param` | the type of its parameters |
| `.prior` | how the parameters are drawn |
| `.eval parameters` | the model you get with those parameters |
| `.marginal input` | the distribution of the output at one input |
| `.expected cost data` | a cost, averaged over the data and over the draw |

```lean
theorem equal_marginals_give_equal_expected_loss [MeasurableSpace Inputs]
    (loss_is_measurable : Measurable loss_fn)
    (same_marginals : random_model.marginal = other_model.marginal)
    (data_distribution : DataDistributionOver Inputs) :
    let expected_loss :=
      random_model.expected (GET_RESIDUAL_LOSS loss_fn) data_distribution
    let other_expected_loss :=
      other_model.expected (GET_RESIDUAL_LOSS loss_fn) data_distribution
    expected_loss = other_expected_loss := by
```

*Read aloud:* two random models with the same marginals have the same expected loss, for any loss on the residual and any data.

`GET_RESIDUAL_LOSS loss_fn` is a loss that reads only `label - model(input)`. Squared error and absolute error are both of this kind. `Measurable` is fine print that every loss in common use passes. Two more pieces of fine print. The data is fixed before the weights are drawn, so an initialisation fitted to the data is outside the statement. And in Lean an average that does not exist is given the value 0, so read the equality as being about losses with a finite average.

**Why it is true.** The expected loss is an average of averages: over the data points, and for each data point over the draw. Take one data point. Its loss reads the output at one input. So by Section 9 its average over the draw is an average over the marginal at that input. Equal marginals give equal averages, one data point at a time, and so in total.

![Left: grouped bars of mean loss for squared, absolute, Huber and log cosh. In each group the flat and jagged models have the same height and the narrow jagged control is lower. Right: a cost that reads two inputs is 0.000 for the flat model and 0.667 for the jagged one.](same-marginals-same-loss.png)

**Measured** (20 data sets of 50 points, 100,000 draws): flat and jagged differ by at most 0.0022 in squared error, 0.0010 in absolute, 0.0005 in Huber and 0.0007 in log cosh. Two controls break the statement, as they should. A jagged model on [−0.5, 0.5] has different marginals and differs in squared error by at least 0.248. A cost that reads two inputs at once, `|output at first − output at second|`, is 0.000 for the flat model and 0.667 for the jagged one.

Cross-entropy reads the label and the output, not their difference, so the Lean theorem does not cover it. The same proof idea should work for any loss of `(label, output)` (**argued**), and binary cross-entropy of the two models differs by at most 0.0004 (**measured**).

**Key takeaway.** The loss sees one input at a time, so it cannot see how outputs move together.

## 9. The average over draws is an average over one marginal

**In plain words.** Fix one data point. Averaging its loss over all draws of the weights gives the same number as averaging over the values the output takes at that one input.

```lean
theorem expected_loss_at_a_point_is_an_average_over_the_marginal
    (random_model : RandomFunction Inputs)
    (loss_is_measurable : Measurable loss_fn)  -- so the averages below exist
    (data_point : DataPoint Inputs) :
    let input := GET_INPUT data_point
    let label := GET_LABEL data_point
    let loss_averaged_over_draws :=
      ∫ parameters,
        GET_RESIDUAL_LOSS loss_fn (random_model.eval parameters) data_point
        ∂random_model.prior
    let loss_averaged_over_outputs :=
      ∫ output, loss_fn (label - output) ∂random_model.marginal input  -- only the output at this one input is used
    loss_averaged_over_draws = loss_averaged_over_outputs :=
```

*Read aloud:* the loss at a point, averaged over the parameters, is the loss averaged over the marginal at that point's input.

**Why it is true.** The marginal is by definition what you get by pushing the draw of the parameters through "output at this input". Averaging after pushing is the same as averaging before. In Mathlib this is the change of variables `integral_map`.

![Three panels, squared, absolute and log cosh error, of mean loss against input for the model input times u. The averages over draws sit on the line computed from the marginal at the same input. The dashed control, computed from the marginal at another input, runs the other way.](draws-against-marginal.png)

**Measured** (model `input × u` with `u` uniform on [−1, 1], label 0.3, 1,000,000 draws): the average over draws is within 0.00048 of the integral over that input's marginal. The integral over another input's marginal misses by at least 0.094.

**Key takeaway.** To know the expected loss, you only need the spread of the output at each data input.

## 10. Step zero across very different networks

Sections 3 to 5 are about one hidden layer. A practitioner wants to know about depth and about squiggliness too. **Measured** (4,000 draws for each network, 64 inputs on the unit circle, targets `sin(t)` and `sin(12 t)`, every network set to a mean squared output of 1 at every input):

| network | squared error | absolute error | mean slope of the output |
|---|---|---|---|
| ReLU, 1 layer of 4 | 1.523 | 0.951 | 0.66 |
| ReLU, 1 layer of 64 | 1.506 | 0.986 | 0.79 |
| ReLU, 1 layer of 1024 | 1.493 | 0.981 | 0.80 |
| ReLU, 4 layers of 16 | 1.523 | 0.945 | 0.66 |
| ReLU, 4 layers of 256 | 1.499 | 0.983 | 0.80 |
| ReLU, 8 layers of 64 | 1.500 | 0.959 | 0.70 |
| sine, frequency 1 | 1.494 | 0.984 | 0.81 |
| sine, frequency 12 | 1.499 | 0.985 | 9.50 |

(errors for the target `sin(t)`; standard errors at most 0.031 for squared and 0.007 for absolute error)

![Two sets of horizontal bars for eight networks. Squared error at step 0 lies close to the dotted line at 1.5 for every network. Absolute error runs from 0.945 to 0.986: lowest for the narrow and deep ReLU networks.](start-across-structures.png)

- Squared error is the same: every network is within 0.025 of 1.5, on both targets (prediction H1a, passed). That a deeper ReLU network with this scaling keeps its mean square at every depth [@he2015delving] is **proved** [below](#also-proved-two-moments-any-depth-and-the-output-bias).
- The sine networks of frequency 1 and 12 have a mean slope 11.8 times apart and absolute errors 0.0017 apart (H1c, passed). Their phases are uniform, so their marginals agree by the argument of Section 6 (for a sum of sines with independent uniform phases see [What is not shown](#what-is-not-shown)).
- The control, weights drawn with no scaling, gives an error about 10⁸ times larger at 4 layers of 256 than at 1 layer of 4.
- The prediction that absolute error would differ across networks by more than 0.05 **failed** (H1b): the spread was 0.040. The narrow and deep networks do sit lower, by more than their standard errors, which is a reading made after the run. It fits the picture of Section 3: matched mean square does not mean matched shape.

An earlier measurement agrees: two hidden layers, He initialisation, 200 networks of each width from 4 to 1024, mean errors 1.02 to 1.10 against a predicted 1.03 ([`initial_mse.ipynb`](initial_mse.ipynb), **measured**).

**What a bias on the output does.** PyTorch's default initialisation has a bias on the last layer. It is outside the theorems. With one input and one hidden layer, the mean error is 0.50 at width 4 and 0.41 at width 1024 (**measured**, 300 networks each). The last bias is uniform within `1 / √width`, independent of the rest, with mean zero, so it adds its variance `1 / (3 × width)` to the squared error (that a bias of mean zero adds its mean square is **proved**, [below](#also-proved-two-moments-any-depth-and-the-output-bias); the number `1 / (3 × width)` is **argued**). Without it, the theorem of Section 4 gives `1/3 + 2/27 = 0.407` at every width: the mean square of the labels, plus `outer_scale = 1/3` times a hidden mean square of `2/9` (**argued**: this arithmetic is not in Lean). Both were measured with 4,000 networks of each width:

| width | 4 | 16 | 64 | 256 | 1024 |
|---|---|---|---|---|---|
| what the bias adds, measured | 0.0801 | 0.0210 | 0.0048 | 0.0011 | 0.0004 |
| `1 / (3 × width)` | 0.0833 | 0.0208 | 0.0052 | 0.0013 | 0.0003 |
| error without the bias | 0.4098 | 0.4073 | 0.4065 | 0.4079 | 0.4074 |

![Bars of the mean error of untrained ReLU networks at five widths. Grey bars include the last-layer bias and fall from 0.50 to 0.41. Blue bars are the same networks with the last bias set to zero and all sit near 0.41.](with-and-without-last-bias.png)

## 11. After step zero

The theorems stop at step zero. How soon does the loss see structure? **Measured** (512 draws, full-batch gradient descent, learning rate 0.05, the same 64 circle inputs). The sine networks train only their outer weights, so the two have the same size of kernel at every input. The ReLU networks train every layer.

| target and network | step 0 | step 1 | step 10 | step 100 | step 1000 |
|---|---|---|---|---|---|
| smooth, sine, frequency 1 | 1.519 | 1.435 | 0.893 | 0.065 | 0.005 |
| smooth, sine, frequency 12 | 1.498 | 1.489 | 1.412 | 0.857 | 0.058 |
| rough, sine, frequency 1 | 1.520 | 1.457 | 1.065 | 0.556 | 0.505 |
| rough, sine, frequency 12 | 1.497 | 1.490 | 1.425 | 0.935 | 0.079 |

![Four panels of mean squared error against steps 0, 1, 10, 100 and 1000. Top row, sine networks: both start at 1.5. On the smooth target frequency 1 falls first. On the rough target frequency 1 falls first and then stops near 0.5, while frequency 12 is slower and reaches 0.08. Bottom row, five ReLU networks: all start near 1.5 and already differ after one step; on the smooth target all are near zero by step 100.](loss-after-first-steps.png)

- **The first step already sees it.** In one step the frequency 1 network lowers its loss by 0.0836 and the frequency 12 network by 0.0088, 22 standard errors apart (H2b, passed).
- **Which one is ahead depends on the data and on when you look.** On the smooth target the flat network is far ahead at step 100, 0.065 against 0.857 (H2c, passed). On the rough target the squiggly one is far ahead at step 1000, 0.079 against 0.505, but it was behind at steps 1, 10 and 100 (H2d, passed).
- **ReLU networks of different shapes.** The prediction that they would still differ by more than 0.1 at step 100 on the smooth target **failed** (H2e): by then all five had nearly fitted it, between 0.007 and 0.051. After one step they ranged from 0.73 to 1.40, a reading made after the run. The size of the kernel grows with depth here, so this mixes "different shape" with "bigger step".
- Every network starts within 0.11 of 1.5 (H2a, passed).

Why the first step can see what step zero cannot (**argued**): one step of gradient descent changes the output at one input by an amount that depends on the errors at *all* inputs, weighted by the kernel, which compares two inputs [@jacot2018ntk]. That is a quantity on pairs, the thing the lemma's loss never reads. That networks tend to fit slow patterns first is called spectral bias (**recollected** [@rahaman2019spectral]).

## 12. What to do with it

- Use the loss at step zero as a sanity check of the weight scale. Compare it with `mean(label²) + mean(output²)`. With mean-zero output weights and squared error that is what it should be (**proved** for one hidden layer, Section 4, and for ReLU layers of any depth without biases, [below](#also-proved-two-moments-any-depth-and-the-output-bias)).
- Do not choose between architectures or widths by their loss at step zero. It cannot rank them (**proved** for shared marginals, Section 7; **measured** in Section 10).
- A step-zero error far above that value points to the weight scale, or to a bias on the output (**measured**: the unscaled control and the PyTorch bias).
- With another loss, such as absolute error, equal mean square is not enough for equal loss (**measured**, Section 3).
- To compare how two starts will learn, run a few steps, and look at more than one horizon. In the rough-target run, the order at step 100 was the reverse of the order at step 1000 (**measured**).

## Also proved: two moments, any depth, and the output bias

Three statements that were argued or measured above are now in [`DeepStart.lean`](DeepStart.lean) (**proved**).

**Equal mean and mean square give equal expected squared error**, for any two random outputs, whatever made them.

```lean
theorem outputs_with_equal_first_two_moments_have_equal_expected_squared_error
    {Draws OtherDraws : Type*} [MeasurableSpace Draws] [MeasurableSpace OtherDraws]
    {law : Measure Draws} {other_law : Measure OtherDraws}
    [IsProbabilityMeasure law] [IsProbabilityMeasure other_law]
    {output : Draws → ℝ} {other_output : OtherDraws → ℝ}
    (output_is_square_integrable : MemLp output 2 law)
    (other_is_square_integrable : MemLp other_output 2 other_law)
    (equal_means : ∫ draw, output draw ∂law = ∫ draw, other_output draw ∂other_law)
    (equal_mean_squares :
      ∫ draw, output draw ^ 2 ∂law = ∫ draw, other_output draw ^ 2 ∂other_law)
    (label : ℝ) :
    ∫ draw, (label - output draw) ^ 2 ∂law
      = ∫ draw, (label - other_output draw) ^ 2 ∂other_law := by
```

It is true because the squared error is `label² − 2 label × output + output²`, and its average reads two numbers.

**A ReLU network of any depth has expected squared output `2 × |x|² / d_in`.** `d_in` is the width of the input. The weights of each layer have mean square `2 / width below`, are uncorrelated within a unit, keep their law under a change of sign, and are independent of the other layers. There are no biases. He Gaussian weights are of this kind.

```lean
theorem a_relu_network_of_any_depth_has_expected_squared_output_twice_the_squared_input_over_width
    {Draws : Type*} [MeasurableSpace Draws] {law : Measure Draws}
    [IsProbabilityMeasure law]
    (weights : ∀ k, Draws → Fin (width (k + 1)) → Fin (width k) → ℝ)
    (weights_are_measurable : ∀ k, Measurable (weights k))
    (layers_are_independent : iIndepFun weights law)
    (depth : ℕ)
    (widths_are_positive : ∀ k ≤ depth, 0 < width k)
    (weights_are_uncorrelated : ∀ k ≤ depth, ∀ unit,
      HAS_UNCORRELATED_WEIGHTS law (fun i draw => weights k draw unit i)
        (2 / width k))
    (weights_are_symmetric : ∀ k ≤ depth, ∀ unit,
      law.map (fun draw i => -weights k draw unit i)
        = law.map (fun draw i => weights k draw unit i))
    (input : Fin (width 0) → ℝ) (output_unit : Fin (width (depth + 1))) :
    let hidden := fun draw =>
      RUN_RELU_LAYERS width input (fun k => weights k draw) depth
    let output := fun draw => ∑ i, weights depth draw output_unit i * hidden draw i
    let squared_input_length := ∑ i, input i ^ 2
    ∫ draw, output draw ^ 2 ∂law = 2 * squared_input_length / width 0 := by
```

It is true because each layer, averaged with the layers below held fixed, keeps the mean of `|h|² / width`, and independence lets the layers below be averaged afterwards. The widths cancel at every layer.

![Mean squared output times input width over squared input length, against the number of hidden layers from 0 to 6, on a log axis. With variance two over width the points lie on the line at 2. With variance one over width they halve at every layer.](deep-start.png)

**Measured** ([`deep_start.ipynb`](deep_start.ipynb), 100 000 draws per depth, one seed, [prediction](PREDICTIONS-deep-start.md) held): every ratio within 1.1% of 2; the control with variance `1 / width` was 0.063 at depth 4.

**An output bias adds its mean square.** If the bias has mean zero and is independent of the rest of the output, the cross term averages to zero.

```lean
theorem an_output_bias_of_mean_zero_adds_its_mean_square_to_the_squared_error
    {Draws : Type*} [MeasurableSpace Draws] {law : Measure Draws}
    [IsProbabilityMeasure law] {output bias : Draws → ℝ}
    (output_is_square_integrable : MemLp output 2 law)
    (bias_is_square_integrable : MemLp bias 2 law)
    (bias_is_independent : IndepFun output bias law)
    (bias_has_mean_zero : ∫ draw, bias draw ∂law = 0) (label : ℝ) :
    let error_without_bias := ∫ draw, (label - output draw) ^ 2 ∂law
    let error_with_bias := ∫ draw, (label - (output draw + bias draw)) ^ 2 ∂law
    let mean_square_of_bias := ∫ draw, bias draw ^ 2 ∂law
    error_with_bias = error_without_bias + mean_square_of_bias := by
```

## A loss that can see the squiggle

The blindness above is a property of losses that read one input at a time. A loss that couples the training
points can escape it. For a model linear in its weights, with feature matrix `A` at the training points and
kernel `K = A @ A.T`, take

    travel_loss = residual @ solve(K, residual)

It equals the squared travel from the current weights to the nearest fit (**proved**,
`travel_loss_equals_travel_squared` in [`TravelLoss.lean`](../../details-travel/travel-loss/TravelLoss.lean)),
and it is not a function of the outputs and the labels alone (**proved**,
`travel_loss_does_not_read_one_input_at_a_time`). The page [A loss that measures
travel](../../details-travel/travel-loss/README.md) has the statements and the limits: `K` must be
invertible, the identity is exact only while the kernel stays put, and each evaluation costs a linear solve.

![Two panels with six data points each and a curve at the start. Every vertical error is 0.4 in both panels, so the squared error is 0.96 in both. Left, all errors on one side: travel loss 0.16. Right, errors alternating in sign: travel loss 1.31.](two-starts-same-errors-different-travel.png)

The two starts have the same squared error and the same absolute error, so no loss of Section 7 can tell them
apart. The travel loss of the one with alternating errors is about eight times larger. A drawing of an
example, from [`two_starts_two_travel_losses.ipynb`](two_starts_two_travel_losses.ipynb).

**Seeing is not the same as agreeing with the conjecture.** With the features fixed and the starting curve a
sine of rising frequency, the mean nearest distance fell about ten times, the squared error did not move, and
the travel loss did not fall: from frequency 1 to 16 it grew 1.05 to 1.1 times with wave features and 1.5 to
86 times with ReLU features (**measured**, 20 training points, 400 phases, run in
[`travel_loss.ipynb`](../../details-travel/travel-loss/travel_loss.ipynb)). So the Learning claim is false
for this loss too, on these two sets of features.

![Three graphs against the starting frequency: the mean nearest distance falls, the mean squared error stays level, and the mean travel loss at the start stays level or rises, for wave features and for ReLU features.](../../details-travel/travel-loss/travel-loss-three-measures.png)

## How this meets the squiggly line

The squiggly line theorem says a squiggly curve passes near any data. This page says that nearness is not paid back in the loss at the start: the nearest distance reads the curve to the side of a data point, and the loss reads it only straight above. What a squiggly start can be is a head start in travel, the distance the weights have to move to a fit (the chapter [Travel](../../why-networks-obey-it/travel/README.md); **argued** here, with Section 11 showing that the head start can go either way in training).

## What is not shown

Each item says what stood in the way.

- **Losses that are not of `label − output`.** Cross-entropy is covered by no theorem of Sections 7 to 9 (**argued**, and measured on two models). Nothing mathematical stands in the way: the step of Section 9 should work for any measurable function of the label and the output (**argued**). The statements were written for losses of the residual, the repository's type for a regression loss.
- **That the nearest distances differ under equal marginals.** Section 6 measures it for sines, and no Lean theorem on this page compares two nearest distances. For equal marginals in general the claim is false as written: two copies of one model have equal distances. For sines, [The theorem for sines](../the-sine/README.md) proves that the expected nearest distance goes to zero as the frequency grows (**proved**, `expected_nearest_distance_of_sine_goes_to_zero`). A strict comparison of two named frequencies also needs a positive lower bound on the expected distance at the lower one; the floor of the chapter [Slope](../slope/README.md) gives one at each phase, and its average over the phase is not written in Lean.
- **Depth.** The mean square of the output is **proved** at every depth for ReLU layers without biases. The squared error against a label also needs a mean output of zero, which should follow from the sign symmetry of the last weights (**argued**) and is not stated as a theorem. Other losses need equal marginals, and networks of different depths need not have them (Section 10).
- **Biases on the output, and initialisation fitted to data.** That an independent bias of mean zero adds its mean square is **proved** (above). The `1 / (3 × width)` excess and the value 0.407 are **argued** and measured: they are the mean square of a uniform draw and a hidden mean square of one input law, and neither integral is written in Lean. For an initialisation fitted to the data, the statements average over a draw made without seeing the data, so a claim would first have to name the fit.
- **Sums of random-phase sines.** The theorems of this page are about one sine or one wave. For a sum whose phases are independent and uniform, the average of anything computed from the phased waves is the same at every input and for all frequencies (**proved**, `average_over_uniform_random_phases_is_the_same_at_every_input` in [`VariantRows.lean`](../any-function/VariantRows.lean)). What is not proved is that the nearest distance of such a sum falls: the reach of a single sine comes from its period, and waves whose frequencies have no common period have none to use.
- **Widths do not share marginals.** This one is not a missing proof: the claim of equal marginals across widths is false (Section 2 has widths 1 and 4 with absolute errors 1 and 0.75). A real network at two widths has different output shapes, only the mean and mean square agree (Section 3), and the lemma of Section 8 does not apply across widths.
- **Anything after step zero.** Section 11 is measurement only, on one small task, with one learning rate and one seed of the random generator. **Open**: a theorem for the change in expected loss at the first step. What stands in the way: the change depends on the errors at all inputs together and on the kernel between them, both random, so one-point marginals no longer settle it, and no theorem here describes a gradient step of this network. Which structure is ahead also depends on the data (Section 11), so no ordering can be proved for all data.

## Why this page has no row in the variants table

The question was whether the network of this page, one hidden layer with the width as its dial, gets a row in
[the variants table](../the-sine/README.md#variants). It does not. A row asks what the four claims of
[the theorem for sines](../the-sine/README.md) say as the model's dial is turned, and the dial there is what makes
the model squiggle faster. Width at a fixed weight scale is not such a dial: the mean square of the output has no
width in it (Sections 4 and 5, **proved**), and a wide random network is close to one fixed Gaussian process
(**recollected**). The one claim the page speaks to, a flat loss at the start, is already proved above, and the row
would hold that one cell and leave the rest to questions the model does not pose.

## Run it yourself

[`the_blind_loss.ipynb`](the_blind_loss.ipynb) draws the models of this page. Its newer checks were written first in [`PREDICTIONS-blind-loss.md`](PREDICTIONS-blind-loss.md): 29 predictions and controls, 27 passed, and H1b and H2e failed. All random numbers come from fixed seeds. It takes about three minutes with a graphics card.

```bash
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base book/the-squiggly-line-theorem/the-blind-loss/the_blind_loss.ipynb
jupyter nbconvert --to notebook --execute --inplace book/the-squiggly-line-theorem/the-blind-loss/initial_mse.ipynb
```

The second notebook is the two-layer width measurement, in numpy, about a minute and a half on a CPU. All of this is measurement. The proofs are in the Lean files.

## Check yourself

1. A random model outputs a fair coin flip, +1 or −1, the same at every input. Another flips a fresh coin at every input. The data is one point with label 0. What is the expected squared error of each?
2. Would the marginal lemma still hold for absolute error?
3. Two random models have the same marginals. Must their draws look alike?
4. In a one hidden layer network, `outer_scale` is 2 and every hidden unit has mean square 0.5. The label is 3. What is the expected squared error at the start, at width 10 and at width 10,000?
5. Two networks have the same expected squared error at the start for every label. Must they have the same expected absolute error?

**Answers.** (1) Both are 1. (2) Yes. It holds for any loss that reads only the residual. (3) No. The flat and jagged models have the same marginals and look nothing alike. (4) `3² + 2 × 0.5 = 10` at both widths (`expected_squared_error_at_start_has_no_width`). (5) No. Section 2 has widths 1 and 4 with squared error 1 and absolute errors 1 and 0.75.

## Key takeaways

- A loss of `label − output`, averaged over the start, reads only the marginals (**proved**).
- One hidden layer with mean-zero outer weights of variance over width: the expected squared error has no width in it (**proved**).
- Squiggliness can lower the nearest distance many times over with no change in the loss (loss **proved** for sines, distance **measured**).
- Equal squared error does not mean equal distribution of outputs (**measured**, and by hand).
- The loss starts to tell structures apart at the first step of training, and which one is ahead depends on the data and on the horizon (**measured**).

## Our contributions

No new theorem: the book's own conjecture is proved false here by known facts, two predictions
failed, and the start of training is measured.

- **Negative result.** The Learning claim of the squiggly line conjecture, that a bigger,
  squigglier model starts with a smaller loss, is proved false for random-phase sines and any
  loss of `label − output`. **proved**.
- **Negative result.** The prediction that absolute error at step zero would differ across eight
  networks by more than 0.05: the spread was 0.040. **failed**.
- **Negative result.** The prediction that ReLU networks of different shapes would still differ
  by more than 0.1 at step 100 on the smooth target: all five were between 0.007 and 0.051.
  **failed**.
- **New measurement.** In the first gradient step a sine network of frequency 1 lowered its loss
  by 0.0836 and one of frequency 12 by 0.0088, from the same loss at step zero (512 draws, one
  seed). **measured**.
- **New proof in Lean.** For one hidden layer with independent mean-zero output weights of
  variance proportional to one over the width, the expected squared error does not depend on the
  width; the proof checked by Lean (`expected_squared_error_at_start_has_no_width`) was written
  for this book. **proved**.
- **New proof in Lean.** Equal first two moments give equal expected squared error; a ReLU
  network of any depth has expected squared output `2 |x|² / d_in` (He et al. 2015); a mean-zero
  independent output bias adds its mean square. **proved**.
- **Known.** An expected loss that reads one input at a time depends only on the one-point
  marginals of the random function, by linearity of expectation.
- **Known.** Scaling the variance of the weights by one over the width keeps the size of the
  signal level (Glorot and Bengio, 2010; He and others, 2015).

## Bibliography

- [@glorot2010understanding]
- [@he2015delving]
- [@jacot2018ntk]
- [@rahaman2019spectral]

Previous: [Nearness](../nearness/README.md) · Next: [The theorem for any function](../any-function/README.md)
