# Theorem index

This page is written by `python scripts/find_theorem.py index --write`. Do not edit it by
hand. `python scripts/find_theorem.py index --check` fails when it is out of date.

It lists 2253 theorems and 575 definitions of the Lean library.

## How to look something up

The page is long. To ask a question, use the tool, or grep this page.

```bash
python scripts/find_theorem.py search share token
python scripts/find_theorem.py show every_token_gets_a_share --proof --used-by
python scripts/find_theorem.py define COVERS_WITHIN
python scripts/find_theorem.py search --statement LipschitzWith --kind theorem --limit 5
python scripts/find_theorem.py file AttentionRate
python scripts/find_theorem.py chapter 37
```

The output is YAML, without the keys that are empty. Add `--json` for JSON with every key.
`search` ranks by name, doc comment, section heading and statement. `show` prints the
statement, where it is quoted and what uses it. An old name from
[RENAMES-theorems.txt](../../book/notes/lean/RENAMES-theorems.txt) finds the new one.
`python scripts/find_theorem.py --help` has more examples.

## What this does not do

- It does not know Mathlib. Only names declared under `book` are here.
- Cross references are by name. A name used only through `open`, an alias, a macro or a
  structure projection may be missed. A name inside a comment is not a use.
  A name counts as used only if its file is the same file or one it imports.
- A book chapter is listed for a name when the chapter writes the whole name.
- A statement is cut at the first `:=` that no `let` used up; an unusual shape may be cut wrongly.

## Definitions

Every definition, abbreviation, structure and class, by name. Each line: the name, what
its doc comment says first, and the file (under `book/`).

- `ADAM_STATE`: What Adam carries from step to step: the weights, the running average ... `fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamMemory.lean`
- `ADAM_STEP_AFTER`: The size of the step of Adam after `step_count` steps, with the bias ... `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `AdamWeakDirections.GAP_AFTER_SIGN_STEPS`: The gap of one weight after `step_count` steps that each move it by ... `fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamWeakDirections.lean`
- `AdamWeakDirections.WEIGHTS_AFTER_SIGN_STEPS`: The two weights after `step_count` sign steps on ... `fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamWeakDirections.lean`
- `ADD_SKIP`: A residual layer: the input, plus what the branch makes of it. `fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean`
- `ADD_STEP_COUNTER`: One layer that does the work of a whole stack. `connection-to-transformers/looped-transformers/LoopedNetworks.lean`
- `ALTERNATES`: A function alternates along the checkpoints `0, ..., step_count` if ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/WaveSumSquiggles.lean`
- `ALTERNATING_SIGNAL`: The signal 0, 1, 0, 1, and so on. `fundamentals-convolution/convolution-stride-and-upsampling/ConvolutionStacks.lean`
- `Ambient`: The Euclidean space in which the line and the data live: the plane ... `the-squiggly-line-theorem/two-distances/Defs.lean`
- `APPLY_ATTENTION_BY_GAP`: A layer of such heads: the query at `position` reads the positions in ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `APPLY_ATTENTION_LAYER`: A layer of attention: every token is a query. `fundamentals-attention/attention/Attention.lean`
- `APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP`: A layer of attention with a skip, halved: each token becomes the ... `fundamentals-attention/attention-one-step-of-training/AttentionHeads.lean`
- `APPLY_BELLMAN_SWEEP`: One sweep of value updates: the new value of a state is its reward ... `fundamentals-signals-through-depth/signals-through-depth/Gain.lean`
- `APPLY_CAUSAL_ATTENTION`: A layer of causal attention: every position is a query that reads the ... `connection-to-transformers/attending-to-less/LongContext.lean`
- `APPLY_CONVOLUTION`: One convolution layer on a signal: each output is the kernel times ... `fundamentals-convolution/convolution/Convolution.lean`
- `APPLY_FAN`: One layer of the wind tunnel: rotate, then ReLU. `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/Polarizer.lean`
- `APPLY_GUIDANCE`: Classifier-free guidance with strength `guidance_strength` ... `connection-to-ensembles-and-diffusion/mixing/Mixing.lean`
- `APPLY_HEAT`: The curve after heat for a given time. `connection-to-heat-and-smoothing/heat/HeatEquation.lean`
- `APPLY_HEAT_IN`: Heat on many inputs: the average of the curve over a ball of noise. `connection-to-heat-and-smoothing/heat/HeatSeveralInputs.lean`
- `APPLY_LAYER_WITH_INPUT_LINK`: One layer with a link back to the input: the share `link_share` of ... `connection-to-ensembles-and-diffusion/mixing/MixingLimits.lean`
- `APPLY_LEAKY_RELU`: A leaky ReLU: the input where it is positive, and a share `leak` of ... `fundamentals-signals-through-depth/signals-through-depth/Activations.lean`
- `APPLY_LEAKY_TENT`: The tent made of two leaky ReLU units, one on each side of the fold. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglesPerParameter.lean`
- `APPLY_MASKED_ATTENTION`: A layer of masked heads: the query at `position` reads the positions ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `APPLY_MESSAGE_PASSING`: One layer of message passing: each node becomes a weighted sum of the ... `connection-to-ensembles-and-diffusion/mixing/Mixing.lean`
- `APPLY_NARROW_LAYER`: A layer with a single neuron: `relu(weight * input + bias)`. `connection-to-the-wind-tunnel/folds/NarrowChain.lean`
- `APPLY_POST_NORM_BLOCK`: A post-norm block: the branch reads the stream, and the sum is ... `connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean`
- `APPLY_PRE_NORM_BLOCK`: A pre-norm block: the branch reads the normalised stream, and its ... `connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean`
- `APPLY_RELU_TO_EVERY_COORDINATE`: ReLU applied to every coordinate. `connection-to-the-shape-of-a-network/network-slope/WholeVectorsAndCooling.lean`
- `APPLY_RELU_TO_PAIR`: ReLU on the plane: a negative coordinate becomes zero. `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/Polarizer.lean`
- `APPLY_ROTARY_ATTENTION`: A rotary attention layer: the query of the token at `position` is ... `connection-to-the-shape-of-a-network/position-embeddings/PositionLimits.lean`
- `APPLY_SINE_LAYER`: One sine layer: a linear map of the values, a bias, and a sine of ... `the-squiggly-line-theorem/any-function/VariantRows.lean`
- `APPLY_SINE_STACK`: The stack of sine layers: layer 0 first. `the-squiggly-line-theorem/any-function/VariantRows.lean`
- `APPLY_SOFTMAX`: The share of class `chosen_class` when the scores are `scores`. `fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean`
- `APPLY_STEP`: The Heaviside step. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglesPerParameter.lean`
- `APPLY_STRAIGHT_THROUGH`: The straight-through trick at the point `anchor`: the hard value ... `fundamentals-attention/attention-one-step-of-training/HardChoices.lean`
- `APPLY_STRIDED_LAYER`: One convolution followed by a stride of two. `fundamentals-convolution/convolution-stride-and-upsampling/ConvolutionStacks.lean`
- `APPLY_TENT`: One layer with two neurons: the tent `2 relu(x) - 4 relu(x - 1/2)`. `connection-to-the-wind-tunnel/folds/Depth.lean`
- `ARE_IN_GENERAL_POSITION`: General position: any choice of at most as many points as there are ... `connection-to-the-shape-of-a-network/capacity/CoverAndRecall.lean`
- `ARE_LABELS_ALMOST_SURELY_IN_BAND`: Almost every label lies in the band the sine sweeps: every label ... `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `ARE_MASKS_INDEPENDENT`: The masks of two different features are drawn independently: knowing ... `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean`
- `ARE_MASKS_OF_VARIANCE`: Every mask has the same variance, `mask_variance`. `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean`
- `ARE_MASKS_ONE_ON_AVERAGE`: Every mask is one on average, so dropout does not change the answer ... `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean`
- `ATTEND`: One attention head answering one query: the values of the tokens ... `fundamentals-attention/attention/Attention.lean`
- `ATTEND_BY_GAP`: One attention head at one position, over the tokens at the positions ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `ATTEND_BY_THE_TOKENS`: One layer of attention on number tokens, scored by the tokens ... `connection-to-transformers/looped-transformers/LoopedAttention.lean`
- `ATTEND_CAUSALLY`: One causal attention head at one position: the values of the tokens ... `connection-to-transformers/attending-to-less/LongContext.lean`
- `ATTEND_LINEARLY`: Attention without the softmax: the values weighted by the raw scores. `fundamentals-attention/attention/Attention.lean`
- `ATTEND_OVER`: One attention head at one position, over the tokens at the positions ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `AVERAGE_OVER_MOVES`: A model averaged over a group of moves of the input. `connection-to-ensembles-and-diffusion/mixing/Mixing.lean`
- `BELL`: The bell density with mean 0. `connection-to-heat-and-smoothing/heat/HeatRamp.lean`
- `BitString`: A string of bits. `connection-to-famous-problems/parity-is-a-zigzag/ParityZigzag.lean`
- `BLEND`: The average of the predictions `predictions` with shares `shares`. `connection-to-transformers/test-time-compute/Averaging.lean`
- `BlindLoss.DeepStart.RUN_RELU_LAYERS`: What the first `depth` ReLU layers put out. `the-squiggly-line-theorem/the-blind-loss/DeepStart.lean`
- `ChronoGate.GATE_AT_THE_START`: The forget gate at the start, when its bias is the logarithm of `u`. `connection-to-transformers/a-state-instead-of-a-context/ChronoGate.lean`
- `CIRCLE_COSINE`: The cosine as a function on the circle of circumference `2 * PI`. `connection-to-heat-and-smoothing/heat/HeatFourClaims.lean`
- `CIRCLE_SINE`: The sine as a function on the circle of circumference `2 * PI`. `connection-to-heat-and-smoothing/heat/HeatFourClaims.lean`
- `CirclePoint`: A point on the circle of circumference `2 * PI`: an angle, taken ... `connection-to-egg-cartons/the-egg-carton/EggCarton.lean`
- `ClassArrows`: One arrow for each class. `connection-to-the-shape-of-a-network/the-landscape/NeuralCollapse.lean`
- `ClassScores`: One score for each pair of an example and a class. `fundamentals-classification/cross-entropy/ManyClasses.lean`
- `Climb.GET_SATURATING_STRENGTH`: The strength of the one-weight model with the output `arctan weight` ... `connection-to-how-training-works/edge-of-stability/Climb.lean`
- `CLIP`: Clip a gradient to length at most `limit`, keeping its direction. `fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean`
- `CLIP_TO_BOX`: Clip every input to the box: entries above `box_size` become ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `ComingBack.GET_EXCESS`: The excess of the two weight vectors: the squared imbalance plus four ... `connection-to-how-training-works/edge-of-stability/ComingBack.lean`
- `ComingBack.TAKE_STEP_ON_A_VECTOR`: One step of gradient descent on one of the two weight vectors: it ... `connection-to-how-training-works/edge-of-stability/ComingBack.lean`
- `ComplexLight`: Light with a phase: an across part and an up part, each a complex ... `connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/TrainedPlate.lean`
- `COMPRESS`: Squeeze a model sideways by the factor `squeeze_factor`. `the-squiggly-line-theorem/any-function/Compression.lean`
- `CONE`: A cone of height `slope × radius` on `peak`, flat zero further than ... `connection-to-the-shape-of-a-network/scaling-laws/ScalingLimits.lean`
- `ContradictingLabels.GET_CLASS_CROSS_ENTROPY`: The cross-entropy of one vector of probabilities against the labels ... `connection-to-double-descent/contradicting-labels/ContradictingLabels.lean`
- `ContradictingLabels.GET_CROSS_ENTROPY`: The cross-entropy of a probability of "yes" against `yes_count` ... `connection-to-double-descent/contradicting-labels/ContradictingLabels.lean`
- `ContradictingLabels.GET_LOSS_AGAINST_MEAN_LABELS`: The loss against the mean labels: every point counts, so an input ... `connection-to-double-descent/contradicting-labels/ContradictingLabels.lean`
- `ContradictingLabels.GET_MEAN_LABEL`: The mean of the labels that the data set gives at one input. `connection-to-double-descent/contradicting-labels/ContradictingLabels.lean`
- `ContradictingLabels.GET_SPREAD_INSIDE_INPUTS`: The spread of the labels inside the inputs: how far each label is ... `connection-to-double-descent/contradicting-labels/ContradictingLabels.lean`
- `ContradictingLabels.GET_SQUARED_LOSS`: The squared loss of a model on the data set. `connection-to-double-descent/contradicting-labels/ContradictingLabels.lean`
- `ConvolutionDepth.GET_LAST_TAP_KERNEL`: The kernel that is 1 on the last input under it and 0 elsewhere. `fundamentals-convolution/convolution/ConvolutionDepth.lean`
- `CONVOLVE_CIRCULARLY`: A circular convolution: every output position is the sum over the ... `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/ConvolutionNorm.lean`
- `CosineSinePair`: A point of the plane, written `!₂[cosine_part, sine_part]`, with the ... `connection-to-the-shape-of-a-network/the-lift/FourierLift.lean`
- `Cost`: A cost charged to a model on one data point. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `COUNT_AT_PLACE_WITH_LABEL`: How many inputs sit at `place` with label `chosen`. `connection-to-the-shape-of-a-network/information-bottleneck/PlacesAndEntropy.lean`
- `COUNT_ONES`: How many of the bits are on. `connection-to-famous-problems/parity-is-a-zigzag/ParityZigzag.lean`
- `COUNT_OUTVOTED_AT_PLACE`: How many inputs at `place` do not carry its commonest label. `connection-to-the-shape-of-a-network/information-bottleneck/PlacesAndEntropy.lean`
- `COVERS_WITHIN`: Near every input, within distance `reach`, the model takes every ... `the-squiggly-line-theorem/nearness/Oscillation.lean`
- `DataDistribution`: The data as a distribution, when the inputs are real numbers. `reading-the-proofs/reading-a-proof/Vocabulary.lean`
- `DataDistributionOver`: The data as a distribution: a way to draw `(input, label)` pairs at ... `reading-the-proofs/reading-a-proof/Vocabulary.lean`
- `DataPoint`: A labelled example: an input and its real label. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `DecayAndSpare.GET_KEPT_SHARE`: The share of a pattern of strength `strength` that weight decay ... `fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/DecayAndSpare.lean`
- `DeepFloor.APPLY_LAYER`: One layer: the weights applied to the values, then a ReLU. `connection-to-regularisation-losses-and-games/flat-minima/DeepFloor.lean`
- `DeepFloor.GET_FLOOR`: The number of layers times the geometric mean of the parts. `connection-to-regularisation-losses-and-games/flat-minima/DeepFloor.lean`
- `DeepFloor.GET_NETWORK_OUTPUT`: A bias-free ReLU network: the layers one after the other, then a ... `connection-to-regularisation-losses-and-games/flat-minima/DeepFloor.lean`
- `DeepFloor.GET_SHARPNESS`: The sharpness after scaling: the largest weighted sum over the ... `connection-to-regularisation-losses-and-games/flat-minima/DeepFloor.lean`
- `DENOISE_IDEALLY`: The ideal denoiser for the training examples `examples` at noise ... `connection-to-transformers/test-time-compute/Averaging.lean`
- `DiagonalPenalty.FLIP`: A part with its sign kept or turned. `connection-to-generalisation-and-robustness/pruning-and-forgetting/DiagonalPenalty.lean`
- `DiagonalPenalty.GET_DIAGONAL_CURVATURE`: The sum of the squared lengths of the parts. `connection-to-generalisation-and-robustness/pruning-and-forgetting/DiagonalPenalty.lean`
- `DiagonalPenalty.GET_FULL_CURVATURE`: The squared length of the sum of the parts. `connection-to-generalisation-and-robustness/pruning-and-forgetting/DiagonalPenalty.lean`
- `DimpledInput`: An input of the dimpled model: a position on the manifold and a ... `connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean`
- `DimpleTraining.EVALUATE_MODEL_ON_A_CURVED_SHEET`: A model on a curved sheet. `connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleTraining.lean`
- `DimpleTraining.GET_LOSS_BEHIND_A_FIRST_LAYER`: The training loss of a network: for each example, anything at all ... `connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleLayer.lean`
- `DimpleTraining.GET_TWO_LAYER_CURVED_OUTPUT`: A model with two layers on a curved sheet: a unit that reads features ... `connection-to-generalisation-and-robustness/dimpled-manifold-under-training/CurvedSheetTraining.lean`
- `DimpleTraining.GET_TWO_LAYER_DIMPLED_OUTPUT`: A model with two layers on a flat sheet: one unit with a weight along ... `connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleTraining.lean`
- `DimpleTraining.SET_A_WEIGHT`: The first layer with one of its weights set to a new value. `connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleLayer.lean`
- `DimpleTraining.TAKE_STEP_BEHIND_A_FIRST_LAYER`: One step of gradient descent with weight decay on a weight of the ... `connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleLayer.lean`
- `DimpleTraining.TAKE_STEP_ON_THE_DIMPLE_SLOPE`: One step of gradient descent with weight decay on the slope across ... `connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleTraining.lean`
- `DISTANCE_IS_SQUEEZED`: Claim 1: the distance is squeezed between two bounds. `the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`
- `DISTANCE_VANISHES`: Claim 2: the average nearest distance goes to zero. `the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`
- `DRAW_PROMPT`: The draws of a prompt: every number independent. `fundamentals-attention/attention-one-step-of-training/BestStep.lean`
- `DRAW_SINE_CURVE`: The curve drawn by one frequency and one phase. `the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`
- `DRAW_SINE_MODEL`: The sine model: the sum of the sines of the terms. `the-squiggly-line-theorem/a-model-that-learns/SineModel.lean`
- `DRAW_VECTOR`: A vector of independent drawn numbers. `fundamentals-attention/attention-one-step-of-training/BestStep.lean`
- `EggCartonPhases`: The phases of every term: one pair of angles per term. `connection-to-egg-cartons/the-egg-carton/EggCarton.lean`
- `EMBED_DATA_POINT`: A data point, placed in the ambient Euclidean space. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `EntryVector`: A vector with one real entry for each of the `Entries`. `connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean`
- `EVALUATE_BUMP_NETWORK`: A radial basis network: bumps of one width at the centres, with the ... `connection-to-the-shape-of-a-network/the-lift/RadialBasis.lean`
- `EVALUATE_DIMPLED_MODEL`: A function that is `profile` along the manifold and has slope `slope` ... `connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean`
- `EVALUATE_FLAT_MODEL`: The flat function upstairs: the dot product of the weights with a ... `connection-to-the-shape-of-a-network/the-lift/Lift.lean`
- `EVALUATE_FOLDED_EGG_CARTON`: The product over the inputs of the folded waves `2 * tent - 1`, each ... `connection-to-egg-cartons/the-egg-carton/HyperEggCartonFold.lean`
- `EVALUATE_LIFTED_MODEL`: A model linear in its weights: lift the input, then apply the flat ... `connection-to-the-shape-of-a-network/the-lift/Lift.lean`
- `EVALUATE_ONE_HIDDEN_LAYER`: A network with one hidden layer. `connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`
- `EVALUATE_RAMP`: A ramp across the piece number `piece_index` of `piece_count` pieces ... `connection-to-the-wind-tunnel/folds/UniversalApproximation.lean`
- `EVALUATE_SHALLOW_NETWORK`: A network with one hidden layer of ReLU units, indexed by `units` ... `connection-to-the-wind-tunnel/folds/DepthSeparation.lean`
- `ExampleScores`: One score for each example: the outputs of a model on a list of ... `fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean`
- `FalseVacuum.IS_AN_ENERGY_OF`: The wave with this energy fits between the two walls (an eigenvalue). `connection-to-heat-and-smoothing/a-wave-in-two-valleys/SturmCount.lean`
- `FalseVacuum.IS_THE_ANGLE`: The angle of the point `(slope, wave)`, started at 0 on the left wall ... `connection-to-heat-and-smoothing/a-wave-in-two-valleys/SturmCount.lean`
- `FalseVacuum.SOLVES_BETWEEN`: `wave` and its `slope` solve `wave'' = -bending × wave` between the ... `connection-to-heat-and-smoothing/a-wave-in-two-valleys/SturmCount.lean`
- `FeatureMap`: A lift: it turns an input into a feature vector. `connection-to-the-shape-of-a-network/the-lift/Lift.lean`
- `FeatureTable`: The data, as a table: `feature_values example feature` is the value ... `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean`
- `FIT_LOSS`: The squared error of output weights on the training points. `connection-to-egg-cartons/double-descent-egg-carton/EggCartonFeatures.lean`
- `FixedContext`: Contexts of exactly `context_length` tokens: one token for each of ... `connection-to-transformers/keeping-what-was-computed/LongContextState.lean`
- `FLIP_LABEL_AT`: Change a labelling at the one input `input`. `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean`
- `FOLD`: The fold: the size of every coordinate. `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/SlopeBudget.lean`
- `FOLD_BRANCH`: One branch of the model: a weight matrix and a bias, the fold, a ... `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/SlopeBudget.lean`
- `FOLD_EVERY_COORDINATE`: The tent layers on every coordinate: one output for each input. `connection-to-egg-cartons/the-egg-carton/HyperEggCartonFold.lean`
- `FourierSeriesWeights`: The weights of a Fourier series with frequencies `1` to ... `the-squiggly-line-theorem/any-function/SqueezeTraining.lean`
- `GaussianJunk.GET_NEAREST_FIT_WEIGHTS`: The weights of the nearest fit of the labels `labels` on the rows `x`. `connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/GaussianJunk.lean`
- `GET_ANCHOR_SCORE`: A flat score for the anchor point `anchor`, read at the input `input`. `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean`
- `GET_AVERAGE`: The average of a random quantity. `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean`
- `GET_AVERAGE_DISTANCE`: The nearest distance, averaged over the data and the random phase. `the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`
- `GET_AVERAGE_LOSS`: The loss, averaged over the data and the random phase. `the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`
- `GET_BELL_SUM`: The sum of one bell per example, each of width `noise_level`, at ... `connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/HeatBackwards.lean`
- `GET_BIAS_FACTOR`: The part of the signal term that a floor takes away: none of it with ... `connection-to-double-descent/noise-on-double-descent/BiasVariance.lean`
- `GET_BIT_PARITY`: The parity of a list of bits: `true` when an odd number of them are ... `reading-the-proofs/lean-axioms/CountingWithoutAxioms.lean`
- `GET_BIT_SIGN`: A bit as a sign: `+1` for an off bit and `-1` for an on bit. `connection-to-gated-layers/gated-layers/SwiGLU.lean`
- `GET_BUMP`: The Gaussian bump of the given width, at an offset from its centre. `connection-to-the-shape-of-a-network/the-lift/RadialBasis.lean`
- `GET_BUMP_TABLE`: The bump table: the bump of point `j` read at point `i`. `connection-to-the-shape-of-a-network/radial-basis/BumpTable.lean`
- `GET_CARRIED_CACHE_PATTERN`: What a layer reads when the states of the segment before are carried ... `connection-to-transformers/keeping-what-was-computed/LongContextState.lean`
- `GET_CHAIN_COST_DENSITY`: The cost of the chain at one input: spring energy plus height in the ... `connection-to-egg-cartons/the-egg-carton/Kink.lean`
- `GET_CHANCE_OF_STRING`: The chance a next-label predictor gives to the string `rest` after it ... `connection-to-the-shape-of-a-network/code-length/CountingChances.lean`
- `GET_CHANNEL_READING`: What one channel reads from the position features of one frequency. `connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean`
- `GET_CIRCLE_SINE`: The sine of a point on the circle of circumference `2 * PI`. `connection-to-egg-cartons/the-egg-carton/EggCarton.lean`
- `GET_CLASS_ROBUST_BOUND`: The robust bound for the class. `connection-to-heat-and-smoothing/heat/HeatSandwich.lean`
- `GET_CODE_PENALTY`: The penalty a variational autoencoder puts on a code drawn from a ... `connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean`
- `GET_CONTRASTIVE_LOSS`: The contrastive loss of a query: the log of the summed exponentials ... `connection-to-similarity-and-counting/nearness-in-use/StopsAndGaps.lean`
- `GET_CONVOLUTION_SYMBOL`: The symbol of a convolution at a frequency: the taps, each turned by ... `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/ConvolutionNorm.lean`
- `GET_CRITIC_LOSS`: The critic's loss at one input, where real data lands with weight ... `connection-to-regularisation-losses-and-games/two-players/GanGame.lean`
- `GET_CROSS_ENTROPY`: The cross-entropy loss of the scores `scores` against the labels ... `fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean`
- `GET_DESCRIPTION_LENGTH`: The cost of describing `weights` to someone who has the ... `fundamentals-batches-small-steps-and-budgets/compute-budget/CodeLength.lean`
- `GET_DIAGONAL_DIRECTION`: The direction that moves two inputs together: a `1` at `first` and a ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_DISTANCE_FIELD`: The distance field of the line: at each point of space, the distance ... `connection-to-the-shape-of-a-network/network-slope/SignedDistance.lean`
- `GET_DOMINANT_BAND`: The values a dominant term sweeps, whatever the other terms do: from ... `connection-to-egg-cartons/the-egg-carton/EggCartonTheorem.lean`
- `GET_DOUBLING_PATTERN`: The pattern of layer number `layer`: a position reads itself and the ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_DROPOUT_LOSS`: The expected loss under dropout, in its closed form: plain loss plus ... `fundamentals-dropout-noise-and-other-regularisers/dropout/DropoutManyFeatures.lean`
- `GET_EGG_CARTON_BASE`: The same sum with every frequency-times-input set to zero: only the ... `connection-to-egg-cartons/the-egg-carton/EggCarton.lean`
- `GET_EGG_CARTON_VALUE`: The sum of egg-carton terms at one point, for given phases. `connection-to-egg-cartons/the-egg-carton/EggCarton.lean`
- `GET_EGG_TERM`: One product feature: a height, a wave of frequency `across` in `x` ... `connection-to-egg-cartons/double-descent-egg-carton/EggCartonFeatures.lean`
- `GET_ENTROPY_OF_PLACES`: The entropy of a layer in bits: of the place of an input drawn evenly. `connection-to-the-shape-of-a-network/information-bottleneck/PlacesAndEntropy.lean`
- `GET_ERF`: The error function. `connection-to-heat-and-smoothing/heat/HeatRamp.lean`
- `GET_ERROR_AFTER_HEAT`: The vertical error bound after heat. `connection-to-heat-and-smoothing/heat/HeatSandwich.lean`
- `GET_EXPONENTIAL_SUM`: A sum of exponentials of one number. `fundamentals-attention/attention-one-step-of-training/Crossings.lean`
- `GET_FADE`: What heat leaves of a wave. `connection-to-heat-and-smoothing/heat/HeatFourClaims.lean`
- `GET_FADED`: The amplitudes after heat: each wave times its own fade. `connection-to-heat-and-smoothing/heat/HeatWaveSum.lean`
- `GET_FAR_SHARE_LIMIT`: The most the far tokens can get: the geometric tail ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_FAR_TOKENS`: The tokens more than `distance_limit` steps back. `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_FEATURE_SIZE`: The total squared size of one feature over the examples. `fundamentals-dropout-noise-and-other-regularisers/dropout/DropoutManyFeatures.lean`
- `GET_FIT_DISTANCES`: The distances from the start to the weight vectors that fit the data. `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean`
- `GET_FITTED_LABEL_MATRIX`: The matrix that turns the labels into the fitted labels of least ... `connection-to-double-descent/double-descent/DoubleDescentSides.lean`
- `GET_FLAT_BOUNDARY`: The flat boundary through the origin at right angles to `direction`. `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean`
- `GET_FOURIER_COEFFICIENT`: The Fourier coefficient of a signal at a frequency. `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/ConvolutionNorm.lean`
- `GET_GATED_LAYER`: A gated layer with the gate function `gate_function`, one output. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_GATED_PARAMETER_COUNT`: The number of parameters of a gated layer: per unit two readouts of ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_GATED_UNIT`: One gated unit with the plain gate: the product of two readouts of ... `connection-to-gated-layers/gated-layers/SwiGLU.lean`
- `GET_GAUSSIAN_FEATURES_RISK`: The expected test error of least squares in the Gaussian-features ... `connection-to-double-descent/double-descent/DoubleDescentSides.lean`
- `GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK`: The expected test error of the smallest-weights fit in the ... `connection-to-double-descent/double-descent/DoubleDescentSides.lean`
- `GET_GEOMETRIC_SERIES`: The Weierstrass-type series, with every wave in it: the limit of the ... `connection-to-surfaces-and-waves/the-wave-series/FourierSeries.lean`
- `GET_GEOMETRIC_WAVE_SUM`: The Weierstrass-type sum of the first `wave_count` waves: the ... `connection-to-surfaces-and-waves/the-wave-series/FourierSeries.lean`
- `GET_GRAPH`: The squiggly line: the graph of the model. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `GET_GRATING_STEP`: The step of the wave made by a plate whose axis turns half a turn ... `connection-to-exotic-hardware-light-and-rubber/polarizers/TravellingLight.lean`
- `GET_GRID_POINT`: The grid point with the given index in every coordinate: the middle ... `connection-to-the-shape-of-a-network/scaling-laws/ScalingLaws.lean`
- `GET_GROWTH`: How much steeper each wave is than the one before: the product of the ... `connection-to-surfaces-and-waves/the-wave-series/FourierSeries.lean`
- `GET_HALF_WAVE`: Half a wave across or up of the main term, whichever is longer. `connection-to-egg-cartons/the-egg-carton/EggCartonTheorem.lean`
- `GET_HARM`: The harm of a sample to the held-out points: the squared error on ... `connection-to-double-descent/double-descent/LabelNoiseScores.lean`
- `GET_HEAD_ERROR`: The mean error of the head with a given rate, over the prompt, the ... `fundamentals-attention/attention-one-step-of-training/BestStep.lean`
- `GET_HEATED_DENSITY`: One bell of variance `2 * time` on each training point, averaged over ... `connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/SeveralDimensions.lean`
- `GET_HYPER_EGG_CARTON_BASE`: The same sum with every frequency-times-input set to zero: only the ... `connection-to-egg-cartons/the-egg-carton/HyperEggCarton.lean`
- `GET_HYPER_EGG_CARTON_VALUE`: The sum of hyper egg-carton terms at one point, for given phases. `connection-to-egg-cartons/the-egg-carton/HyperEggCarton.lean`
- `GET_INPUT`: The input (the `x` part) of a data point. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `GET_INPUTS_THAT_FOLD_TO`: The inputs in the unit interval that `fold_count` tents send to ... `connection-to-the-shape-of-a-network/code-length/CountingChances.lean`
- `GET_KERNEL_ENTRY`: One entry of the kernel `K = A @ A.T`: how alike two points look to ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/Steadfastness.lean`
- `GET_KINK_SLOPE`: The slope of the kink, `2 sin(kink / 2)`. `connection-to-egg-cartons/the-egg-carton/Kink.lean`
- `GET_LABEL`: The label (the `y` part) of a data point. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN`: The labellings of the points that some flat boundary through the ... `connection-to-the-shape-of-a-network/capacity/CoverAndRecall.lean`
- `GET_LACUNARY_CHECKPOINT`: The `i`-th checkpoint: the fastest wave has a crest at even `i` and a ... `connection-to-surfaces-and-waves/the-wave-series/LacunaryZigzag.lean`
- `GET_LACUNARY_GAP`: The least distance the sum moves in one step: the fastest wave moves ... `connection-to-surfaces-and-waves/the-wave-series/LacunaryZigzag.lean`
- `GET_LASSO_COST`: The lasso cost of one weight: half the squared miss of the target ... `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean`
- `GET_LEAKY_LAYER`: One hidden layer of leaky ReLU units on one input. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglesPerParameter.lean`
- `GET_LIFT_KERNEL`: The kernel of a lift: how much two inputs overlap upstairs. `connection-to-the-shape-of-a-network/the-lift/Lift.lean`
- `GET_LIGHT_IN_WINDOW`: The brightness on the screen, added up over one window. `connection-to-exotic-hardware-light-and-rubber/polarizers/TravellingLight.lean`
- `GET_LIGHT_KEPT_BY_ANGLES`: The light amplitude kept by plates at the angles ... `fundamentals-the-shortest-trip/the-shortest-trip/EvenTurns.lean`
- `GET_LINEAR_ANSWERS`: The model's answer on each example. `fundamentals-dropout-noise-and-other-regularisers/dropout/DropoutManyFeatures.lean`
- `GET_LINEAR_SCORE`: The score of a linear model with the given weights at the given input. `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean`
- `GET_LOG_LOSS`: The cross-entropy loss of one score `score` against a label `label` ... `fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean`
- `GET_LOG_PROBABILITY`: The log-probability the softmax gives to a class. `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/SlopeBudget.lean`
- `GET_LOSS_ABOVE_FLOOR`: The loss above the floor for one split of the budget. `fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/ComputeBudget.lean`
- `GET_MATRIX_SIGNAL_SCORE`: The score `signal(p) · (matrix × signal(q))` of two positions, for ... `connection-to-the-shape-of-a-network/position-embeddings/PositionLimits.lean`
- `GET_MEAN`: The mean of a list of numbers. `connection-to-regularisation-losses-and-games/symmetries-of-the-weights/NormLayers.lean`
- `GET_MERGED_SCORE`: The score of the one token that stands for a group of tokens: the ... `connection-to-transformers/keeping-what-was-computed/LongContextState.lean`
- `GET_MOVING_AVERAGE`: The moving average of the weights after `step_count` steps, started ... `connection-to-ensembles-and-diffusion/averaging/MovingAverage.lean`
- `GET_NEAREST_COUNT_STEP`: The zero-noise denoiser of two counts: the nearer of the two. `connection-to-similarity-and-counting/counting-six-fingers/RareCounts.lean`
- `GET_NEAREST_DISTANCE`: The Euclidean distance from a data point to the nearest point of the ... `the-squiggly-line-theorem/two-distances/Defs.lean`
- `GET_OUTPUT_CHANGE`: How far the output on `features` has moved from its value at the ... `connection-to-double-descent/double-descent/DoubleDescent.lean`
- `GET_OUTPUTS_ON_DATA`: The outputs of a family of models at the training inputs, as a ... `the-squiggly-line-theorem/any-function/SqueezeTraining.lean`
- `GET_PARITY`: The parity of a string of bits: 0 if an even number are on, 1 if an ... `connection-to-famous-problems/parity-is-a-zigzag/ParityZigzag.lean`
- `GET_PART_ACROSS`: The part of a vector across a unit direction. `connection-to-heat-and-smoothing/heat/HeatSeveralInputs.lean`
- `GET_PATTERN_ERROR`: The expected squared error along one pattern when a share ... `fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/WhenToStop.lean`
- `GET_PATTERN_STRENGTH`: The strength of an output pattern: `u @ K @ u` with the kernel ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/Steadfastness.lean`
- `GET_PERCEPTRON_WEIGHTS`: The perceptron's weights after `mistake_count` mistakes. `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean`
- `GET_PHASES_THAT_REACH`: The draws of the phases for which the surface takes the value `label` ... `connection-to-egg-cartons/the-egg-carton/HyperEggCartonReach.lean`
- `GET_PIECE_COUNT`: The number of straight pieces of a tent map folded `fold_count` ... `reading-the-proofs/lean-axioms/CountingWithoutAxioms.lean`
- `GET_PLANE_DOT`: The dot product of two points of the plane. `connection-to-the-shape-of-a-network/the-lift/Positions.lean`
- `GET_PLANE_WAVE`: A wave on many inputs. `connection-to-heat-and-smoothing/heat/HeatSeveralInputs.lean`
- `GET_POINT_ON_LINE`: The point of the input space at fraction `fraction` along a line. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_POINT_STEADFASTNESS`: A point's steadfastness number: `K[i, i]`, the sum of its squared ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/Steadfastness.lean`
- `GET_POSITION_OVERLAP`: The overlap of the sinusoidal signals of two positions, with one ... `connection-to-the-shape-of-a-network/the-lift/Positions.lean`
- `GET_PROBABILITY`: The probability the softmax gives to a class. `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/ReadoutByCrossEntropy.lean`
- `GET_PRODUCT_ERROR`: The error of the two-weight model `first_weight * second_weight` on ... `connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`
- `GET_PROMPT_GRAM`: The sum of `input a × input b` over the examples of a prompt. `fundamentals-attention/attention-one-step-of-training/BestStep.lean`
- `GET_PUSH_OF_BATCH`: The push of a batch at the given weights. `fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/BatchSize.lean`
- `GET_RAMP`: The ramp cut off at the bound. `connection-to-heat-and-smoothing/heat/HeatRamp.lean`
- `GET_REACHED_POSITIONS`: The input positions that the output at `position` can depend on after ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_READOUT`: One linear readout of the inputs: each input times its weight, added ... `connection-to-gated-layers/gated-layers/SwiGLU.lean`
- `GET_RELU_LAYER`: A ReLU layer with one hidden layer of `unit_count` units, one output. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_RELU_PARAMETER_COUNT`: The number of parameters of a ReLU layer: per unit `input_count` ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_RELU_SLOPE_LIMIT`: The slope limit of a ReLU layer: the sum over the units of the size ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_RELU_STACK`: A stack of ReLU layers followed by a weighted sum of its last layer. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglePieces.lean`
- `GET_RESIDUAL`: What is left to fit: the labels minus the model's outputs. `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean`
- `GET_RESIDUAL_AFTER_KERNEL_STEPS`: What is left of the errors after `steps` steps of gradient descent ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/SteadfastOpened.lean`
- `GET_RESIDUAL_LOSS`: A loss that reads only the residual `label - model(input)`. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `GET_RIDGE_COST`: The weight-decay cost of one weight: the same, with the square of the ... `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean`
- `GET_RIDGE_FIT`: The fit that weight decay with penalty `decay_strength` rests at ... `connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean`
- `GET_ROOT_MEAN_SQUARE`: The root mean square of a vector: its length over the root of its ... `connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean`
- `GET_ROTARY_SCORE`: The rotary score of one frequency pair: turn the query pair by ... `connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean`
- `GET_ROW_OF_BUMPS`: The row of bumps: one bump of width `width` at every multiple of ... `the-squiggly-line-theorem/the-sine/RowOfBumpsInstance.lean`
- `GET_ROW_PROFILE`: The row of bumps as one period on the circle. `the-squiggly-line-theorem/the-sine/RowOfBumpsInstance.lean`
- `GET_RUNNING_AVERAGE`: The average of the states before step `step_count`, each player on ... `connection-to-regularisation-losses-and-games/gan-game/GanLimits.lean`
- `GET_SAMPLED_GRAPH`: The points of the curve over the samples `spacing` apart. `fundamentals-convolution/convolution/StridedSamples.lean`
- `GET_SAW_GAIN`: The gain of the unit number `index` of a saw: `1` for the first and ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_SCORE_AMPLITUDE`: The amplitude of a channel's egg carton term. `connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean`
- `GET_SCORE_PHASES`: The phases of a channel's egg carton term: the angles of its two ... `connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean`
- `GET_SCORES`: The score the checker sees for each candidate: quality plus ... `connection-to-transformers/test-time-compute/TestTimeOpen.lean`
- `GET_SCORES_WITH_COPIES`: The scores of a context with copies: every copy has `repeated_score`. `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_SCORES_WITH_ONE_COPY`: The scores of a context with one copy, whose score is raised by ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_SCORES_WITH_PENALTY`: The scores of a head with a penalty on distance: the token `distance` ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_SCREEN_LIGHT`: The light at a screen point after one mask and one gap. `connection-to-exotic-hardware-light-and-rubber/packed-discs/StackedPlates.lean`
- `GET_SEGMENT_NUMBER`: The number of the segment a position is in, when segments have ... `connection-to-transformers/keeping-what-was-computed/LongContextState.lean`
- `GET_SERIES_LIFT_SLOPE`: The slope of the series lift: `√Σ (amplitude k × k)²`. `connection-to-the-shape-of-a-network/fourier-lift/FourierLimits.lean`
- `GET_SHARE_AT_PLACE`: The share of the inputs that sit at `place`. `connection-to-the-shape-of-a-network/information-bottleneck/PlacesAndEntropy.lean`
- `GET_SHORTEST_FIT`: The least length of output weights on the first `parameter_count` ... `connection-to-egg-cartons/double-descent-egg-carton/EggCartonFeatures.lean`
- `GET_SIGNED_DISTANCE`: The signed distance from a data point to the line: positive above it ... `connection-to-the-shape-of-a-network/network-slope/SignedDistance.lean`
- `GET_SIGNED_FIELD`: The signed field: the distance from a point of space to the line ... `connection-to-the-shape-of-a-network/signed-distance/SignedField.lean`
- `GET_SINE_BAND`: The values a sine of this amplitude sweeps ... `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `GET_SINE_MODEL_SLOPE_LIMIT`: The steepest slope of the sine model: each term climbs at most ... `the-squiggly-line-theorem/a-model-that-learns/SineModel.lean`
- `GET_SINE_SUM`: A sum of `wave_count` sine waves. `connection-to-the-shape-of-a-network/squiggles-per-parameter/WaveSumSquiggles.lean`
- `GET_SINUSOIDAL_SCORE`: The attention score at a pair of positions ... `connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean`
- `GET_SLOPE_AFTER_HEAT`: The slope limit after heat. `connection-to-heat-and-smoothing/heat/HeatSandwich.lean`
- `GET_SMALLEST_MOVE_TO_LABEL`: The distance from an input to the nearest input where the model gives ... `the-squiggly-line-theorem/any-function/SqueezeRobustness.lean`
- `GET_SMOOTHED_STEP`: The step averaged over a bell curve of width `smoothing` around the ... `connection-to-similarity-and-counting/counting-six-fingers/RareCounts.lean`
- `GET_SOFTMAX_ENTROPY`: The entropy of the softmax shares of `scores` at ... `connection-to-the-shape-of-a-network/network-slope/WholeVectorsAndCooling.lean`
- `GET_SOFTMAX_WEIGHT`: The softmax of a list of scores. `connection-to-transformers/looped-transformers/LoopedAttention.lean`
- `GET_SPLIT_FIT`: The fit that gradient descent heads for when the residual is a signal ... `fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean`
- `GET_SQUARE_BOX`: The points of the plane whose two entries are both within `box_size` ... `connection-to-gated-layers/gated-layers/SwiGLU.lean`
- `GET_SQUARED_PLANE_DISTANCE`: The squared distance between two points of the plane. `connection-to-similarity-and-counting/nearness-in-use/NearnessFacts.lean`
- `GET_SQUEEZED_AMPLITUDE`: The amplitude that a Fourier series with frequencies `1` to ... `the-squiggly-line-theorem/any-function/SqueezeTraining.lean`
- `GET_STACK_OUTPUTS`: The outputs of a stack of `layer_count` ReLU layers, `width` units ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglePieces.lean`
- `GET_STANDARD_DEVIATION`: The standard deviation of a list of numbers. `connection-to-regularisation-losses-and-games/symmetries-of-the-weights/NormLayers.lean`
- `GET_STEP_NETWORK`: A network whose first layer is `unit_count` step units on one input ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglesPerParameter.lean`
- `GET_STRETCHED_POSITION`: A position, stretched: multiplied by `trained_length / new_length`. `connection-to-transformers/positions-that-carry-over/LongContextPositions.lean`
- `GET_SUM_OF_WAVES`: A sum of waves. `connection-to-heat-and-smoothing/heat/HeatWaveSum.lean`
- `GET_SUMMED_ERROR`: The expected summed error when the share `left` of each pattern is ... `fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/StoppingOpen.lean`
- `GET_SUMMED_RESIDUAL`: The expected summed residual when the share `left` of each pattern is ... `fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/StoppingOpen.lean`
- `GET_SWIGLU_SLOPE_LIMIT`: The slope limit of a SwiGLU layer on a box of size `box_size` ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_SWISH`: The swish: the input times its sigmoid. `connection-to-gated-layers/gated-layers/SwiGLU.lean`
- `GET_SWISH_SLOPE`: The slope of the swish, written as a formula ... `connection-to-gated-layers/gated-layers/SwiGLU.lean`
- `GET_TENT_WAVE`: The tent wave: twice the distance from the input to the nearest whole ... `connection-to-the-wind-tunnel/folds/TentWave.lean`
- `GET_TENT_WAVE_PROFILE`: One period of the tent wave, as a function on the circle of ... `connection-to-the-wind-tunnel/folds/TentWave.lean`
- `GET_TERM_OF_BATCHES`: The term of one chosen list of batches, taken in order: the push of ... `fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/BatchSize.lean`
- `GET_TOTAL_CROSS_ENTROPY`: The total cross-entropy of a linear model over all the examples. `fundamentals-classification/cross-entropy/ManyClasses.lean`
- `GET_TOTAL_LOG_LOSS`: The cross-entropy loss of the model `predict` over all examples. `fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean`
- `GET_TRAVEL`: The distance in weight space from the start to the nearest fit. `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean`
- `GET_TRAVEL_LOSS`: The travel loss: the residual measured by the inverse kernel. `details-travel/travel-loss/TravelLoss.lean`
- `GET_TWO_COUNTS`: The training set: `common` copies of the count `count` and `rare` ... `connection-to-similarity-and-counting/counting-six-fingers/RareCounts.lean`
- `GET_UNCAPPED_CLASS_ROBUST_BOUND`: The uncapped robust bound for the class. `connection-to-heat-and-smoothing/heat/HeatSandwich.lean`
- `GET_UNCOVERED_SET`: The part of the space that the tube of radius `radius` around the set ... `the-squiggly-line-theorem/nearness/Coverage.lean`
- `GET_VERTICAL_ERROR`: The vertical distance `|label - model(input)|` from a data point to ... `the-squiggly-line-theorem/two-distances/Defs.lean`
- `GET_WAVE_CHECKPOINT`: The input where the wave reaches its `i`-th trough (even `i`) or ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/WaveAgainstRamps.lean`
- `GET_WAVE_ROBUST_BOUND`: The two-part bound for one wave. `connection-to-heat-and-smoothing/heat/HeatSandwich.lean`
- `GET_WAVE_SUM`: The sum of the first `wave_count` waves, as a function of the input. `connection-to-surfaces-and-waves/the-wave-series/FourierSeries.lean`
- `GET_WAVE_SUM_BOUND_SLOPE`: The slope in time of the two-part bound of a sum of waves. `connection-to-heat-and-smoothing/heat/HeatSandwich.lean`
- `GET_WAVE_SUM_ROBUST_BOUND`: The two-part bound of a sum of waves. `connection-to-heat-and-smoothing/heat/HeatSandwich.lean`
- `GET_WAVE_WORST_ERROR`: The true worst error of a heated wave. `connection-to-heat-and-smoothing/heat/HeatExact.lean`
- `GET_WEAKEST_STRENGTH`: The weakest strength of a linear map: the least squared length it ... `connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean`
- `GET_WEAKEST_STRENGTH_AT`: The weakest strength of the model with `parameter_count` features, on ... `connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean`
- `GET_WEIGHT_SIZE`: The size of a weight vector: the sum of the sizes of its entries. `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `GET_WEIGHTED_COVARIANCE`: The covariance of two lists of numbers under the shares `shares`: the ... `fundamentals-attention/attention-one-step-of-training/AttentionHeads.lean`
- `GET_WEIGHTED_MEAN`: The mean of the points `points` with shares `shares`. `connection-to-transformers/test-time-compute/Averaging.lean`
- `GET_WINDOW`: The positions of a window: the position and the `width` before it. `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GET_WINDOW_MATCH`: The match of every offset of one position: the gate (the smaller of ... `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/WindowAttention.lean`
- `GET_WORST_SUM`: The sum of the worst errors of the waves at one shift of the input. `connection-to-heat-and-smoothing/heat/HeatWaveSum.lean`
- `GLOBAL_PATTERN`: A pattern with a global token at position `global_position`, for a ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `GOES_TO_ZERO_AS_INPUT_GROWS`: The quantity gets as close to zero as you like, once its input is ... `reading-the-proofs/reading-a-proof/Vocabulary.lean`
- `GradientPerStep`: One gradient for each step of training. `fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean`
- `GRID_CELL`: The small cube with the given index in every coordinate. `connection-to-the-shape-of-a-network/scaling-laws/ScalingLimits.lean`
- `HardLabelFloors.LEAD_AFTER_STEPS`: The lead after `step_count` steps of gradient descent from a zero ... `fundamentals-classification/classification/HardLabelFloors.lean`
- `HAS_HOMOGENEOUS_MARGINALS`: The output of the random model has the same distribution at every ... `the-squiggly-line-theorem/any-function/Compression.lean`
- `HAS_ITS_BENDS_AT`: A model has its bends at `bends` if it is a straight line on every ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglePieces.lean`
- `HAS_TIGHT_FEATURES`: The features are orthogonal on the data side, each with squared ... `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/ExchangeRate.lean`
- `HessianScale.GET_CHAIN_SLOPE`: The slope of the output of the chain in weight `i`: the input times ... `connection-to-regularisation-losses-and-games/flat-minima/HessianScale.lean`
- `HiddenVectors`: One row of hidden numbers for each item of a finite set. `connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean`
- `HOLDS_FOR_EVERY_SINE`: The claim holds for every positive frequency and every phase. `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `HyperPhases`: The phases of every term: one angle per term and axis. `connection-to-egg-cartons/the-egg-carton/HyperEggCarton.lean`
- `InputPerExample`: One input for each training example. `connection-to-the-shape-of-a-network/the-lift/Lift.lean`
- `InputReaders`: How each hidden unit reads the input: `read_input unit input` is the ... `connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`
- `INTERPOLATE_WITH_RELU`: The network made of the first `ramp_count` ramps, each scaled to ... `connection-to-the-wind-tunnel/folds/UniversalApproximation.lean`
- `IS_A_SAMPLER_RUN`: A run of the deterministic sampler: at each step the point moves from ... `connection-to-ensembles-and-diffusion/averaging/JensenAndDenoiserLimits.lean`
- `IS_AFFINE_ON`: `model` is a straight line on the set `stretch`. `connection-to-the-wind-tunnel/folds/DepthSeparation.lean`
- `IS_ANSWERED_BY_SUMMARY`: The answer depends on the context only through its summary: some ... `connection-to-transformers/keeping-what-was-computed/LongContextState.lean`
- `IS_AT_LEAST_AS_STUBBORN`: The first pattern is at least as stubborn as the second: its strength ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/Steadfastness.lean`
- `IS_AT_RISK`: A test sample is *at risk* when the left and the right model are ... `connection-to-double-descent/double-descent/LabelNoiseScores.lean`
- `IS_BALANCED_SPLIT`: A split is balanced when the two terms of the loss are equal. `fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/ComputeBudget.lean`
- `IS_CAUSAL`: A layer is causal when its output at a position reads no later ... `connection-to-transformers/attending-to-less/LongContext.lean`
- `IS_IN_SINE_BAND`: The value lies in the band a sine of this amplitude sweeps. `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `IS_KERNEL_SUM`: The whole model `whole_predict` has the kept features `kept_predict` ... `connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Pruning.lean`
- `IS_LEAST_SQUARES_FIT`: No other output weights have less squared error. `connection-to-egg-cartons/double-descent-egg-carton/EggCartonFeatures.lean`
- `IS_SAME_AT_EVERY_PLACE`: A gap is the same at every place: moving the light sideways before ... `connection-to-exotic-hardware-light-and-rubber/polarizers/TravellingLight.lean`
- `IS_SCALE_INVARIANT`: A loss that does not change when all the weights are multiplied by a ... `connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`
- `IS_SEPARATED_BY`: The weights give the correct class of every example the largest score. `fundamentals-classification/cross-entropy/ManyClasses.lean`
- `IS_STANDARD_DRAW`: A law for one drawn number: mean 0, variance 1, fourth moment 3. `fundamentals-attention/attention-one-step-of-training/BestStep.lean`
- `IS_STRETCHED_BY`: The kernel of `predict` stretches `vector` by `strength`: the vector ... `connection-to-double-descent/double-descent/DoubleDescent.lean`
- `JUMP_AFTER`: How many input positions one step of the output of the first ... `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `KEEP_EVERY_SECOND`: Keep every second sample of a signal (a stride of two). `fundamentals-convolution/convolution-stride-and-upsampling/ConvolutionShift.lean`
- `Kernel`: The weights of a convolution: one number for each offset under the ... `fundamentals-convolution/convolution/Convolution.lean`
- `Labelling`: A yes-or-no label for every input. `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean`
- `LabelShares`: For each example, the label of each class. `fundamentals-classification/cross-entropy/ManyClasses.lean`
- `Layer`: One layer: it sends each state to the next state. `fundamentals-attention/attention-one-step-of-training/MarkovChains.lean`
- `LayerRescaling.APPLY_RELU`: The ReLU of a number. `connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean`
- `LayerRescaling.GET_HIDDEN_UNIT_OUTPUT`: The output of one hidden unit with a ReLU. `connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean`
- `LayerRescaling.GET_LAYER_OUTPUT`: The output of a layer of hidden units with a ReLU. `connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean`
- `LayerRescaling.GET_LAYER_STRENGTH`: The squared length of the gradient of the output at one input, where ... `connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean`
- `LayerRescaling.GET_LOSS_ALONG_A_DIRECTION`: The loss along one direction of the weights, with the lowest point at ... `connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean`
- `LayerRescaling.GET_UNIT_INPUT`: What goes into the ReLU of one unit. `connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean`
- `LayerStack`: A stack of layers. `fundamentals-attention/attention-one-step-of-training/MarkovChains.lean`
- `LEARNING_CLAIM_HOLDS`: The learning claim: more parameters, smaller expected training loss ... `the-squiggly-line-theorem/two-distances/Conjecture.lean`
- `LearningRatePerStep`: One step size for each step of training. `fundamentals-strong-directions-first/spectral-bias/Optimisers.lean`
- `LEFT_CIRCULAR_LIGHT`: Circular light: the up part is the across part a quarter wave late. `connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/TrainedPlate.lean`
- `LIFT_BY_BUMPS`: The lift of a radial basis network: the list of bump values at an ... `connection-to-the-shape-of-a-network/the-lift/RadialBasis.lean`
- `LIFT_BY_FOURIER`: Wind the input round the unit circle at the given frequency. `connection-to-the-shape-of-a-network/the-lift/FourierLift.lean`
- `LIFT_BY_FOURIER_SERIES`: The features of a Fourier series with frequencies `1` to ... `fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean`
- `LIFT_THE_CIRCLE_BY_FOURIER_SERIES`: The Fourier series with frequencies `1` to `frequency_count`, read at ... `the-squiggly-line-theorem/any-function/RandomInputClock.lean`
- `LightAfterEachPlate`: The light after 0 plates, after 1 plate, after 2 plates, ... `fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean`
- `LightArrow`: An arrow in the plane: how far it reaches across, and how far up. `fundamentals-batches-small-steps-and-budgets/small-steps/ThreePolarizers.lean`
- `LightOnLine`: Light along a line of points: one complex number at every point. `connection-to-exotic-hardware-light-and-rubber/polarizers/TravellingLight.lean`
- `LinearDenoiser.GET_BEST_GAIN`: The gain with the lowest loss (the Wiener filter). `connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/LinearDenoiser.lean`
- `LinearDenoiser.GET_DENOISING_LOSS`: The expected squared error of the denoiser `gain × noisy_point` in ... `connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/LinearDenoiser.lean`
- `LinearDenoiser.GET_MATRIX_DENOISING_LOSS`: The loss of a matrix denoiser, entry by entry: what ... `connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/MatrixDenoiser.lean`
- `LinearDenoiser.GET_SHARPNESS`: The second derivative of the loss in the gain. `connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/LinearDenoiser.lean`
- `LinearDenoiser.TAKE_STEP`: One step of gradient descent on the loss. `connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/LinearDenoiser.lean`
- `LinearHabits.GET_DECAYED_LOSS`: The training loss with weight decay. `why-networks-obey-it/the-kernel/LinearHabits.lean`
- `LinearHabits.GET_HALF_CURVATURE`: Half the second derivative of the loss: `predict† predict + decay`. `why-networks-obey-it/the-kernel/LinearHabits.lean`
- `LinearHabits.GET_MOVE_COST`: What a move of the weights away from a fit costs. `why-networks-obey-it/the-kernel/LinearHabits.lean`
- `LinearHabits.IS_A_DECAYED_FIT`: The derivative of the loss is zero in every direction. `why-networks-obey-it/the-kernel/LinearHabits.lean`
- `LinearHabits.TAKE_DECAYED_STEP`: One step of gradient descent on the loss with weight decay. `why-networks-obey-it/the-kernel/LinearHabits.lean`
- `LinearPredictor`: A model whose outputs on the data are linear in its weights: doubling ... `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean`
- `LOSS_IS_FLAT`: Claim 3: the average loss is the same at every frequency. `the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`
- `LotteryTicket.DELETE_WEIGHTS`: Delete the weights in `deleted`: set them to zero and keep the others. `connection-to-generalisation-and-robustness/lottery-ticket/LotteryTicket.lean`
- `LotteryTicket.GET_LOSS_ABOVE_THE_BEST`: The loss above its lowest value, for a model whose features are ... `connection-to-generalisation-and-robustness/lottery-ticket/LotteryTicket.lean`
- `LotteryTicket.GET_LOSS_OF_TWO_WEIGHTS_THAT_SHARE_A_JOB`: The loss of two weights that share a job: half of ... `connection-to-generalisation-and-robustness/lottery-ticket/LotteryTicket.lean`
- `LotteryTicket.GET_QUADRATIC_LOSS_ABOVE_THE_BEST`: The loss above its lowest value, for a quadratic loss with the ... `connection-to-generalisation-and-robustness/lottery-ticket/LotteryRetraining.lean`
- `LotteryTicket.GET_RETRAINED_WEIGHTS`: The weights that have the lowest loss with `deleted` held at zero ... `connection-to-generalisation-and-robustness/lottery-ticket/LotteryRetraining.lean`
- `LotteryTicket.GET_TWO_LAYER_OUTPUT`: The output of the smallest network with two layers: one unit, an ... `connection-to-generalisation-and-robustness/lottery-ticket/LotteryTicket.lean`
- `LotteryTicket.TAKE_STEP`: One step of gradient descent on `GET_LOSS_ABOVE_THE_BEST`. `connection-to-generalisation-and-robustness/lottery-ticket/LotteryTicket.lean`
- `LotteryTicket.TAKE_STEP_ON_THE_TICKET`: One step of gradient descent on the ticket alone: the deleted weights ... `connection-to-generalisation-and-robustness/lottery-ticket/LotteryTicket.lean`
- `Machine.DRAW_MACHINE_LINE`: A straight line on machine numbers, to show the sign in a type. `the-squiggly-line-theorem/slope/FloatNotation.lean`
- `MAKE_DIMPLE`: The adversarial input for the label `label`: step straight off the ... `connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean`
- `MAKE_EGG_CARTON_FEATURES`: The features of the egg carton: one feature for each pair of a ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/Steadfastness.lean`
- `MAKE_FEATURE_PREDICT`: The model that uses the first `parameter_count` features. `connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean`
- `MAKE_HEATED_RANDOM_PHASE_SINE`: The sine with a random phase, after heat. `connection-to-heat-and-smoothing/heat/HeatFourClaims.lean`
- `MAKE_KEEP_MASK_LAW`: The law of the usual mask: `1 / keep_share` with probability ... `fundamentals-dropout-noise-and-other-regularisers/dropout/DropoutManyFeatures.lean`
- `MAKE_KINK`: The kink: the step `4 arctan(exp input)`. `connection-to-egg-cartons/the-egg-carton/Kink.lean`
- `MAKE_LIGHT`: An arrow of length `amplitude` at angle `light_angle`: light of ... `fundamentals-batches-small-steps-and-budgets/small-steps/ThreePolarizers.lean`
- `MAKE_PLATE_MATRIX`: The transition matrix of one plate. `fundamentals-attention/attention-one-step-of-training/MarkovChains.lean`
- `MAKE_RANDOM_EGG_CARTON`: The egg-carton sum with uniformly random, independent phases. `connection-to-egg-cartons/the-egg-carton/EggCarton.lean`
- `MAKE_RANDOM_HYPER_EGG_CARTON`: The hyper egg-carton sum with uniformly random, independent phases. `connection-to-egg-cartons/the-egg-carton/HyperEggCarton.lean`
- `MAKE_RANDOM_PHASE_SINE`: The sine `amplitude * sin(frequency * input + phase)` with a ... `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `MAKE_RANDOM_PHASE_WAVE`: The wave `input ↦ profile(frequency * input + phase)` with a ... `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `MAKE_RANDOM_ROW_OF_BUMPS`: The row of bumps with a uniformly random shift, its centres ... `the-squiggly-line-theorem/the-sine/RowOfBumpsInstance.lean`
- `MAKE_RANDOM_TENT_WAVE`: The tent wave with a uniformly random shift. `connection-to-the-wind-tunnel/folds/TentWave.lean`
- `MAKE_SQUEEZED_EGG_CARTON`: The egg carton with every frequency multiplied by the squeeze factor. `connection-to-egg-cartons/the-egg-carton/EggCartonTheorem.lean`
- `MAKE_SQUEEZED_HYPER_EGG_CARTON`: The hyper egg carton with every frequency multiplied by the squeeze ... `connection-to-egg-cartons/the-egg-carton/HyperEggCartonTheorem.lean`
- `MAKE_SURE_LABELS`: The labels "this class, for certain". `fundamentals-classification/cross-entropy/ManyClasses.lean`
- `MAKE_TWO_PRIME_WAVE`: The sum of the waves of two primes, as a function of the height. `connection-to-famous-problems/the-waves-of-the-primes/PrimeWaves.lean`
- `MAKE_WAVE`: A wave across the line: the light at each point is `step` times the ... `connection-to-exotic-hardware-light-and-rubber/polarizers/TravellingLight.lean`
- `MAKES_SQUIGGLES`: A model makes `squiggle_count` squiggles along the checkpoints if it ... `connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean`
- `MARK_ACTION`: The label that says "action `taken_action` was taken": one for ... `fundamentals-classification/classification/PolicyGradient.lean`
- `MASK_TWO_PIXELS`: A plate on two pixels: one phase for each. `connection-to-exotic-hardware-light-and-rubber/packed-discs/StackedPlates.lean`
- `MEETS_THE_CONDITIONS_OF_THE_THEOREM`: The three conditions of the theorem. `the-squiggly-line-theorem/any-function/Instances.lean`
- `MIX_TWO_PIXELS`: A toy gap on two pixels: the sum and the difference, scaled to keep ... `connection-to-exotic-hardware-light-and-rubber/packed-discs/StackedPlates.lean`
- `Model`: A model: a function from inputs to real numbers. `the-squiggly-line-theorem/two-distances/Defs.lean`
- `ModelFamily`: Random models indexed by a size: parameter count, depth, frequency. `the-squiggly-line-theorem/two-distances/Conjecture.lean`
- `MomentumState`: The error now and the error one step ago, in one direction. `fundamentals-strong-directions-first/spectral-bias/Optimisers.lean`
- `MOVE_ALONG`: The weights a fraction of the way from `start_weights` to ... `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean`
- `MoveChances`: The chance of each move: `move_chances state next_state` is the ... `fundamentals-signals-through-depth/signals-through-depth/Gain.lean`
- `NarrowLayer`: One layer with a single neuron: its weight and its bias. `connection-to-the-wind-tunnel/folds/NarrowChain.lean`
- `NarrowNetwork`: A network with one neuron per layer: the list of its layers. `connection-to-the-wind-tunnel/folds/NarrowChain.lean`
- `NEVER_TURNS`: A function that never turns: it only rises, or it only falls. `connection-to-the-wind-tunnel/folds/NarrowChain.lean`
- `NO_LIGHT`: No light at all: the arrow of length zero. `fundamentals-batches-small-steps-and-budgets/small-steps/ThreePolarizers.lean`
- `NoiseShares.IS_A_SHORTEST_FIT`: `weights` fits the labels with these features, and no fit is shorter. `connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Shares.lean`
- `NoiseTerm`: A number that depends on the random draw of the noise. `connection-to-double-descent/noise-on-double-descent/BiasVariance.lean`
- `NORMALISE_OVER_THE_BATCH`: One value of a batch after batch normalisation in training mode, with ... `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `NORMALIZE_BY_RMS`: RMSNorm: a vector divided by its root mean square. `connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean`
- `NORMALIZE_SPECTRALLY`: Spectral normalisation: a layer divided by its own size. `fundamentals-signals-through-depth/signals-through-depth/Activations.lean`
- `NormBranch`: A branch of a block: it reads a vector and returns a vector of the ... `connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean`
- `NumberPerExample`: One number for each training example. `connection-to-the-shape-of-a-network/the-lift/Lift.lean`
- `NumberPerState`: One number for each state: a table of rewards, or of guessed values. `fundamentals-signals-through-depth/signals-through-depth/Gain.lean`
- `OBEYS_THE_FOUR_CLAIMS`: The four claims of the theorem, for a random model squeezed by a ... `the-squiggly-line-theorem/any-function/Instances.lean`
- `PASS_COMPLEX_LIGHT_THROUGH_POLARIZER`: A polarizer acting on light with a phase: the shadow on the axis, as ... `connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/TrainedPlate.lean`
- `PASS_THROUGH_GENTLE_SKIP_PLATE`: A plate whose branch is turned down: only the share `branch` of what ... `fundamentals-skips-and-normalisation/skips-and-normalisation/BothPieces.lean`
- `PASS_THROUGH_GENTLE_SKIP_PLATES`: The light after the first `plate_count` gentle plates. `fundamentals-skips-and-normalisation/skips-and-normalisation/BothPieces.lean`
- `PASS_THROUGH_NORMED_PLATES`: A stack of plates with axes `axes 1, axes 2, …`, an amplifier after ... `fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean`
- `PASS_THROUGH_NORMED_SKIP_PLATES`: A stack of plates, each with a bypass and then an amplifier, lit ... `fundamentals-skips-and-normalisation/skips-and-normalisation/BothPieces.lean`
- `PASS_THROUGH_PLATE`: A polarizer plate: the shadow of the light on the axis of the plate. `fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean`
- `PASS_THROUGH_PLATES`: A stack of `plate_count` plates. `fundamentals-batches-small-steps-and-budgets/small-steps/ThreePolarizers.lean`
- `PASS_THROUGH_POLARIZER`: A polarizer with its axis at angle `axis_angle`: the shadow of the ... `fundamentals-batches-small-steps-and-budgets/small-steps/ThreePolarizers.lean`
- `PASS_THROUGH_SKIP_PLATE`: A plate with a bypass: the light that went around is added to the ... `fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean`
- `PASS_THROUGH_WAVE_PLATE`: A wave plate at one point: the part of the light along `axis_angle` ... `connection-to-exotic-hardware-light-and-rubber/polarizers/RubberDisc.lean`
- `PhasedWaves.GET_PHASED_LOSS`: The training loss: squared error on the data plus weight decay on the ... `connection-to-surfaces-and-waves/a-trained-wave-series/PhasedWaves.lean`
- `PhasedWaves.GET_PHASED_WAVES`: The curve of the model at one input. `connection-to-surfaces-and-waves/a-trained-wave-series/PhasedWaves.lean`
- `PhasedWaves.GET_WAVE_PREDICT`: The linear model: the sine weights and the cosine weights to the ... `connection-to-surfaces-and-waves/a-trained-wave-series/PhasedWaves.lean`
- `PhasedWaves.GET_WAVE_WEIGHTS`: The sine weight and the cosine weight of each wave. `connection-to-surfaces-and-waves/a-trained-wave-series/PhasedWaves.lean`
- `PI`: The circle constant, 3.14159... `reading-the-proofs/reading-a-proof/Style.lean`
- `PLACE_ON_EDGE`: A bird of a given length sitting on the edge of the quadrant ... `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/Polarizer.lean`
- `PLACE_ON_MANIFOLD`: A real data input: a position on the manifold, at height zero. `connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean`
- `PlanePoint`: A point of the plane: how far across, and how far up. `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/Polarizer.lean`
- `PlateAxes`: A stack of plates, given by the axis of each: `axes 0`, `axes 1`, ... `fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean`
- `PlayerNumbers`: The two players' numbers: the maker's number and the critic's number. `connection-to-regularisation-losses-and-games/two-players/GanGame.lean`
- `PositionedSequence`: A sequence with a value at every whole-number position, so that a ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `PREDICT_BY_LAPLACE`: Laplace's rule: after `seen` labels the next is a one with chance ... `connection-to-the-shape-of-a-network/code-length/CountingChances.lean`
- `PREDICT_ON_EXAMPLES`: The outputs of a lifted model on a finite list of inputs, as a linear ... `fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean`
- `ProductModel.GET_IMBALANCE`: The imbalance of the two weights. `connection-to-how-training-works/edge-of-stability/ProductModel.lean`
- `ProductModel.GET_MISS`: The miss of the product model on the input 1. `connection-to-how-training-works/edge-of-stability/ProductModel.lean`
- `ProductModel.GET_STRENGTH`: The strength: the squared length of the gradient of the output. `connection-to-how-training-works/edge-of-stability/ProductModel.lean`
- `ProductModel.TAKE_STEP_ON_INNER`: One step of gradient descent on the inner weight. `connection-to-how-training-works/edge-of-stability/ProductModel.lean`
- `ProductModel.TAKE_STEP_ON_OUTER`: One step of gradient descent on the outer weight. `connection-to-how-training-works/edge-of-stability/ProductModel.lean`
- `Profile`: One period of a wave: a function on the circle of circumference ... `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `QUALITIES_AND_NOISES`: The law of `candidate_count` qualities and as many checker noises ... `connection-to-transformers/test-time-compute/TestTimeOpen.lean`
- `Quantised.GET_NEAREST_SQUARED`: The nearest squared distance, found by looking only at the inputs ... `the-squiggly-line-theorem/slope/QuantisedSandwich.lean`
- `Quantised.GET_SMALLEST`: The smallest of `value 0`, ..., `value count`. `the-squiggly-line-theorem/slope/QuantisedSandwich.lean`
- `Quantised.GET_SQUARED_DISTANCE`: The squared distance from the data point to the point of the model at ... `the-squiggly-line-theorem/slope/QuantisedSandwich.lean`
- `Quantised.GET_STEPS_APART`: The distance between two whole numbers of grid steps. `the-squiggly-line-theorem/slope/QuantisedSandwich.lean`
- `Quantised.HAS_GRID_SLOPE`: The model climbs at most `slope_limit` steps for each step of the ... `the-squiggly-line-theorem/slope/QuantisedSandwich.lean`
- `RandomFunction`: A model `Inputs → ℝ` whose parameters are drawn at random. `the-squiggly-line-theorem/the-blind-loss/RandomFunction.lean`
- `RandomFunction.compress`: A random model, squeezed sideways by the factor `squeeze_factor`. `the-squiggly-line-theorem/any-function/Compression.lean`
- `RandomFunction.expected`: The expected cost at initialisation, on data drawn from ... `the-squiggly-line-theorem/the-blind-loss/RandomFunction.lean`
- `RandomFunction.marginal`: The one-point marginal: the distribution of the output at a single ... `the-squiggly-line-theorem/the-blind-loss/RandomFunction.lean`
- `RandomMask`: A random multiplier for each feature: `mask feature outcome` is what ... `fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean`
- `RandomSignal`: A signal whose size depends on a random outcome. `fundamentals-signals-through-depth/signals-through-depth/Gain.lean`
- `RandomVector`: A random vector: for each outcome, one number per coordinate. `connection-to-ensembles-and-diffusion/mixing/OnAverage.lean`
- `READ_RETAINED_TENT_LOOPS`: The readout of a tent loop that keeps every loop's output: a weighted ... `connection-to-transformers/looped-transformers/LoopedNetworks.lean`
- `READS_ONLY_A_STRIDED_WINDOW`: A layer with a stride: its output at `position` depends only on the ... `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `READS_ONLY_A_WINDOW`: A layer whose output at a position depends only on the inputs within ... `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `RealFunction`: A function from real numbers to real numbers. `reading-the-proofs/reading-a-proof/Style.lean`
- `RELU_FEATURE_LAW`: The law of a random ReLU feature: a standard bell-curve weight and a ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/SteadfastOpened.lean`
- `ReluStrengths.GET_RELU_KERNEL`: The kernel of one ReLU feature for every direction on the circle, at ... `fundamentals-strong-directions-first/spectral-bias/ReluStrengths.lean`
- `REMEMBERS_A_FRACTION`: The gap after `step_count` steps is at least `threshold` times the ... `connection-to-transformers/keeping-what-was-computed/LongContextState.lean`
- `RENORMALIZE`: An amplifier that brings the light back to full strength. `fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean`
- `REPEAT_EVERY_SAMPLE`: Repeat every sample twice (upsampling by repetition). `fundamentals-convolution/convolution-stride-and-upsampling/ConvolutionShift.lean`
- `RESCALE`: The model `predict` with its parameters measured in units `scale` ... `connection-to-regularisation-losses-and-games/symmetry/Reparam.lean`
- `RIGHT_CIRCULAR_LIGHT`: Circular light of the opposite handedness. `connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/TrainedPlate.lean`
- `ROTATE`: Rotation of the plane about the origin, anticlockwise, by an angle. `connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/Polarizer.lean`
- `RUN_ADAM`: The state after `step_count` steps of Adam with `eps = 0`, with the ... `fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamMemory.lean`
- `RUN_CELL`: The cell after `step_count` steps, with the gates and candidates of ... `fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean`
- `RUN_DEEP`: The stream after `depth` layers. `fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamMemory.lean`
- `RUN_HEAVY_STEPS`: The state after several steps, where each step may see its own data. `connection-to-similarity-and-counting/same-kernel-early-access/TrainingRules.lean`
- `RUN_LAYERS`: Run a stack of layers. `fundamentals-attention/attention-one-step-of-training/MarkovChains.lean`
- `RUN_LOOP`: Run one layer `loop_count` times. `connection-to-transformers/looped-transformers/LoopedNetworks.lean`
- `RUN_MASKED_STACK`: A stack of masked layers. `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `RUN_NARROW_CHAIN`: A network with one neuron per layer. `connection-to-the-wind-tunnel/folds/NarrowChain.lean`
- `RUN_RESIDUAL_LAYERS`: A stack of residual layers: layer `layer_index` adds ... `fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean`
- `RUN_SCHEDULE`: What is left of the error in a direction of strength `strength` after ... `fundamentals-strong-directions-first/spectral-bias/Optimisers.lean`
- `RUN_STEPS_ON_BATCHES`: The weights after a step on each of the first `batch_count` batches ... `fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/BatchSize.lean`
- `RUN_THE_PERCEPTRON`: The perceptron's weights after seeing `count` examples, from zero: on ... `fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/FreeLunchAndBoundary.lean`
- `RUN_WINDOW_LAYERS`: A stack of layers on a signal, the first layer applied first. `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `RUNNING_AVERAGE`: The running average that Adam keeps, after `step_count` steps: it ... `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `ScoreFunction`: A score for each point `(first, second)` of the plane. `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean`
- `SEPARATES_XOR`: A score splits XOR when it is negative at `(0, 0)` and `(1, 1)` and ... `fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean`
- `SequenceLayer`: A layer of a model: it takes a sequence and gives a sequence. `connection-to-transformers/attending-to-less/LongContext.lean`
- `SHIFT_BY_ONE_POINT`: The same light, moved one point sideways. `connection-to-exotic-hardware-light-and-rubber/polarizers/TravellingLight.lean`
- `SHIFT_ONE_LABEL`: The labels with one of them shifted: the label of `wrong_point` gets ... `connection-to-double-descent/double-descent/LabelNoiseScores.lean`
- `SHIFT_SIGNAL`: The signal moved by `shift` places. `fundamentals-convolution/convolution-stride-and-upsampling/ConvolutionShift.lean`
- `SHIFT_TOKENS`: Move every token `shift` places along: the token that was at ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `Shuffle`: A reordering of the hidden units: each unit is sent to another, and ... `connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`
- `ShuffledUnits.GET_FITS`: The fits of a wide product model: the settings of the two layers ... `connection-to-the-shape-of-a-network/mode-connectivity/ShuffledUnits.lean`
- `ShuffledUnits.GET_NETWORK_OUTPUT`: The output of a network with one hidden layer: one term per hidden ... `connection-to-the-shape-of-a-network/mode-connectivity/ShuffledUnits.lean`
- `Signal`: A signal: one number for each position. `fundamentals-convolution/convolution/Convolution.lean`
- `SignalDepth.HAS_UNCORRELATED_WEIGHTS`: Random weights with mean square `variance` whose different entries ... `fundamentals-signals-through-depth/signals-through-depth/Depth.lean`
- `SignalDepth.RUN_SIGMOID_STACK`: The first `depth` layers of a chain of sigmoid units, each with its ... `fundamentals-signals-through-depth/signals-through-depth/Depth.lean`
- `SignalDepth.RUN_STACK`: The first `depth` layers of a stack, one after the other. `fundamentals-signals-through-depth/signals-through-depth/Depth.lean`
- `SineDepth.DRAW_SINE_LAYER`: One hidden layer of sine units. `connection-to-surfaces-and-waves/a-stack-of-sine-layers/SineDepth.lean`
- `SineDepth.DRAW_SINE_STACK`: `depth` sine layers, each with the same weight. `connection-to-surfaces-and-waves/a-stack-of-sine-layers/SineDepth.lean`
- `SinePhase`: The phase of a random-phase sine: a point on the circle. `the-squiggly-line-theorem/the-sine/RandomPhase.lean`
- `SlopeLimit`: The steepest a model is allowed to be: a number that is not negative. `the-squiggly-line-theorem/slope/Sandwich.lean`
- `SOLVES_DROPOUT_NORMAL_EQUATIONS`: `(AᵀA + v diag size) w = Aᵀ y`, one row for each feature. `fundamentals-dropout-noise-and-other-regularisers/dropout/DropoutManyFeatures.lean`
- `SQUEEZE_ALONG_THE_DIAGONAL`: How much harder a disc is pressed along one diagonal than along the ... `connection-to-exotic-hardware-light-and-rubber/packed-discs/PackedDiscs.lean`
- `SQUEEZE_ALONG_THE_ROWS`: How much harder a disc is pressed along the rows than along the ... `connection-to-exotic-hardware-light-and-rubber/packed-discs/PackedDiscs.lean`
- `SQUIGGLY_LINE_CONJECTURE_HOLDS`: The squiggly line conjecture: more parameters, smaller expected ... `the-squiggly-line-theorem/two-distances/Conjecture.lean`
- `STARTS_CLOSER`: A bigger model has a strictly smaller expected cost at initialisation. `the-squiggly-line-theorem/two-distances/Conjecture.lean`
- `StoppingTime.GET_SHARE_LEFT`: The share of the error along a direction that is left after ... `fundamentals-strong-directions-first/spectral-bias/StoppingTime.lean`
- `StoppingTime.GET_TEST_ERROR_WITH_THREE_CLOCKS`: The error at new inputs with three directions of squared amount one ... `fundamentals-strong-directions-first/spectral-bias/StoppingTime.lean`
- `SurfaceInput`: A point of the plane: the pair of inputs `(across, up)`. `connection-to-egg-cartons/the-egg-carton/EggCarton.lean`
- `TAKE_ADAM_STEP`: One coordinate of an Adam step with no memory of earlier steps: the ... `fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean`
- `TAKE_ADAM_STEP_WITH_L2`: Adam with the decay inside the loss: the pull `decay * weight` toward ... `fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean`
- `TAKE_ADAMW_STEP`: AdamW: Adam's step on the gradient alone, then the decay, not ... `fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean`
- `TAKE_ALTERNATING_STEP`: One pair of alternating steps: the maker steps, then the critic steps ... `connection-to-regularisation-losses-and-games/gan-game/GanStepRules.lean`
- `TAKE_CLASS_ERROR`: "Share minus label" for every example and class. `fundamentals-classification/cross-entropy/ManyClasses.lean`
- `TAKE_CROSS_ENTROPY_GAME_STEP`: One simultaneous step of the cross-entropy game with one made point ... `connection-to-regularisation-losses-and-games/gan-game/GanLimits.lean`
- `TAKE_DECAY_MOMENTUM_STEP`: One step of gradient descent with momentum and weight decay. `fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/DecayShare.lean`
- `TAKE_DECAY_STEP`: One step of gradient descent with weight decay `decay_strength` ... `connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean`
- `TAKE_ERROR_STEP`: One training step, when the loss pushes the outputs `outputs` by ... `fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean`
- `TAKE_EXTRAGRADIENT_STEP`: One extragradient step of the game with payoff `x * y`: a trial step ... `connection-to-regularisation-losses-and-games/gan-game/GanStepRules.lean`
- `TAKE_FIRST_ADAM_STEP`: One coordinate of the first step of Adam from zero moments, with the ... `connection-to-similarity-and-counting/same-kernel-early-access/TrainingRules.lean`
- `TAKE_GAME_STEP`: One simultaneous gradient step of the game with payoff `x * y`: the ... `connection-to-regularisation-losses-and-games/two-players/GanGame.lean`
- `TAKE_GAME_STEP_WITH_TWO_RATES`: One simultaneous step with a rate of its own for each player. `connection-to-regularisation-losses-and-games/gan-game/GanStepRules.lean`
- `TAKE_GRADIENT_STEP`: One step of gradient descent on the squared error ... `connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean`
- `TAKE_HEAVY_STEP`: One step of gradient descent with momentum and weight decay, on the ... `connection-to-similarity-and-counting/same-kernel-early-access/TrainingRules.lean`
- `TAKE_MOMENTUM_STEP`: One step of gradient descent with momentum `momentum`, in a direction ... `fundamentals-strong-directions-first/spectral-bias/Optimisers.lean`
- `TAKE_NOISING_STEP`: One noising step, on the pair (share of signal, share of noise) of ... `connection-to-ensembles-and-diffusion/mixing/Mixing.lean`
- `TAKE_OPTIMISTIC_STEP`: One optimistic step of the game `x y`: the slope used is twice the ... `connection-to-regularisation-losses-and-games/gan-game/GanLimits.lean`
- `TAKE_PENALISED_STEP`: One simultaneous step of the game with payoff `x y - penalty y² / 2`. `connection-to-regularisation-losses-and-games/gan-game/GanLimits.lean`
- `TAKE_STANDARD_SCORES`: Each number, less the mean, over the standard deviation. `connection-to-regularisation-losses-and-games/symmetries-of-the-weights/NormLayers.lean`
- `TAKE_STEP_ON_FIRST_WEIGHT`: The first weight after one gradient step on the loss `error² / 2`. `connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`
- `TAKE_STEP_ON_SECOND_WEIGHT`: The second weight after the same gradient step. `connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean`
- `TAKE_TURN_STEP`: One step of gradient descent on the turns, when the loss is a ... `fundamentals-the-shortest-trip/the-shortest-trip/EvenTurns.lean`
- `TentClock.GET_BEST_WEIGHT`: The weight with the lowest loss (ridge regression in one direction). `why-networks-obey-it/a-tent-stack-on-a-clock/TentClock.lean`
- `TentClock.GET_DISTANCE_TO_THE_NEAREST_POINT`: The distance from `target` to the nearest of the points of the model. `why-networks-obey-it/a-tent-stack-on-a-clock/CoveringBound.lean`
- `TentClock.GET_READOUT_LOSS`: The loss of one weight of the last layer, in a direction of the ... `why-networks-obey-it/a-tent-stack-on-a-clock/TentClock.lean`
- `TentClock.Plane`: The plane: an input and an output. `why-networks-obey-it/a-tent-stack-on-a-clock/CoveringBound.lean`
- `TentClock.TAKE_READOUT_STEP`: One step of gradient descent on the loss of a weight. `why-networks-obey-it/a-tent-stack-on-a-clock/TentClock.lean`
- `TokenScorer`: A rule that scores every token against every query, and may look at ... `fundamentals-attention/attention/Attention.lean`
- `TokenSequence`: A sequence of values, one for each position 0, 1, 2, ... `connection-to-transformers/attending-to-less/LongContext.lean`
- `TokensWithCopies`: The tokens of a context with `copy_count` copies of one token and ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `TokensWithOneCopy`: The tokens of a context with a single copy of that token and the same ... `connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`
- `TrainingRule`: A training rule: from the outputs of the family at the training ... `the-squiggly-line-theorem/any-function/SqueezeTraining.lean`
- `TransitionMatrix`: A transition matrix on two states: entry `(row, column)` is the ... `fundamentals-attention/attention-one-step-of-training/MarkovChains.lean`
- `TurningTwice.GET_ERROR_OF_THREE_DIRECTIONS`: The error at new inputs with three directions: the squared signal ... `fundamentals-strong-directions-first/spectral-bias/TurningTwice.lean`
- `TurnsAtTestTime.MAJORITY_OF_THREE`: The majority of three yes-or-no answers, as the number 1 or 0. `connection-to-transformers/test-time-compute/TurnsAtTestTime.lean`
- `TWINS_AND_A_LONE_POINT`: Three points and two features: two copies of one point, and a lone ... `connection-to-generalisation-and-robustness/stubborn-and-steadfast/SteadfastOpened.lean`
- `TWO_EXAMPLES`: The two training examples `-half_gap` and `half_gap` on a line. `connection-to-ensembles-and-diffusion/averaging/JensenAndDenoiserLimits.lean`
- `UNIFORM_FROM_MINUS_ONE_TO_ONE`: The law of a phase or a bias drawn evenly from `[-1, 1]`. `connection-to-generalisation-and-robustness/stubborn-and-steadfast/SteadfastOpened.lean`
- `UNIFORM_ON_CUBE`: The uniform distribution on the unit cube. `connection-to-the-shape-of-a-network/scaling-laws/ScalingLimits.lean`
- `UNIT_CUBE`: The unit cube: every coordinate from 0 to 1. `connection-to-the-shape-of-a-network/scaling-laws/ScalingLimits.lean`
- `UPDATE_CELL`: One step of the memory cell of an LSTM: keep the share `forget_gate` ... `fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean`
- `VarianceSplit`: The share of signal and the share of noise in the variance of a ... `connection-to-ensembles-and-diffusion/mixing/Mixing.lean`
- `Warp`: A rearrangement of the inputs, when the inputs are real numbers. `reading-the-proofs/reading-a-proof/Vocabulary.lean`
- `WARP_FITS_ANY_TARGET`: Claim 4: a small shift of the input fits any target in the band. `the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean`
- `WarpOver`: A rearrangement of the inputs: where each input is moved to. `reading-the-proofs/reading-a-proof/Vocabulary.lean`
- `WEIGHT_IN_THE_AVERAGE`: The weight of the gradient of step `earlier_step` in the average ... `connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean`
- `WeightMoves.TAKE_STEP_ON_ONE_INPUT`: One step of gradient descent on `(target - ⟨features, weights⟩)² / 2`. `connection-to-generalisation-and-robustness/pruning-and-forgetting/Moves.lean`
- `WEIGHTS_THAT_ARE_NOT_NEGATIVE_AND_SUM_TO_ONE`: The weights a window may have: none negative, and they add to one ... `connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/WindowAttention.lean`
- `YesNoLabelling`: A yes or a no for each of the chosen inputs. `connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean`
- `YesNoNetwork`: A family of yes-or-no networks: a setting of the weights and an input ... `connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean`

## Theorems

By folder and file, in the order of the file. The numbers are the book chapters that
write the name.

### connection-to-double-descent/amplification

#### [Amplification.lean](../../book/connection-to-double-descent/amplification/Amplification.lean): Amplification and distillation: a policy that gets the answer in several

- `steps_multiply_the_slope_limit`: The slope limits multiply. (ch 50)
- `distilled_step_used_many_times_stays_within_the_error_sum`: The error of a distilled step, used many times.
- `shrinking_steps_keep_the_error_bounded`: Shrinking steps. (ch 50)
- `running_a_sum_of_steps_is_running_one_count_after_the_other`: Running `first_count + second_count` steps is running `second_count` of them and then `first_count` ...
- `repeating_a_repeat_multiplies_the_counts`: Repeating `outer_count` times a step that is itself `inner_count` steps gives ...
- `rounds_of_amplifying_raise_the_steps_to_a_power`: Rounds of amplifying. (ch 50)
- `one_layer_student_of_tent_steps_needs_a_unit_per_inner_grid_point`: What a one-layer student of the tent needs. (ch 50)
- `one_layer_student_of_amplified_tent_needs_a_unit_per_inner_grid_point`: The student after rounds of amplifying.

### connection-to-double-descent/contradicting-labels

#### [ContradictingLabels.lean](../../book/connection-to-double-descent/contradicting-labels/ContradictingLabels.lean): Contradicting labels: the same input with two different labels.

- `ContradictingLabels.labels_minus_their_mean_add_up_to_zero_inside_an_input`: Inside one input the labels' distances from their mean add up to zero.
- `ContradictingLabels.loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread`: The split.
- `ContradictingLabels.no_model_has_a_loss_below_the_spread_inside_the_inputs`: No model has a loss below the spread inside the inputs.
- `ContradictingLabels.loss_equals_the_spread_exactly_when_the_model_gives_the_mean_label`: The loss is exactly the spread when the model gives the mean label at every input of the data set ...
- `ContradictingLabels.models_are_ordered_by_their_loss_against_the_mean_labels`: Two models differ in loss by exactly what they differ against the mean labels, so the raw labels ...
- `ContradictingLabels.no_model_fits_every_label_when_one_input_has_two_labels`: When one input has two different labels, every model has a loss above zero: no model, of any size ...
- `ContradictingLabels.swapping_the_labels_of_two_points_at_one_input_changes_no_models_loss`: Swap the labels of two points that have the same input.
- `ContradictingLabels.the_label_with_fewer_copies_is_farther_from_the_mean_label`: One input has `copies` points with one label and `other_copies` points with another.
- `ContradictingLabels.two_labels_at_one_input_cost_twice_the_miss_of_the_mean_plus_half_their_squared_gap`: The loss of one output against two labels at the same input: twice the miss of their mean, plus ... (ch 8)
- `ContradictingLabels.at_the_mean_label_the_gradients_of_the_samples_cancel_and_do_not_vanish`: At the mean label the gradients of the two samples add up to zero, and each has the size of the gap ...
- `ContradictingLabels.cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label`: The cross-entropy of contradicting labels is least at the share of the labels that say yes.
- `ContradictingLabels.one_yes_and_one_no_cost_at_least_two_log_two`: One label that says yes and one that says no, at one input: the cross-entropy is at least ...
- `ContradictingLabels.a_label_that_is_never_contradicted_has_no_best_probability`: A label that is never contradicted has no best probability: whatever the model gives, a probability ...
- `ContradictingLabels.a_smoothed_label_has_a_best_probability_of_one_minus_the_smoothing`: Label smoothing gives every label a small contradiction on purpose: a share `smoothing` of the ...
- `ContradictingLabels.absolute_loss_of_two_labels_is_at_least_their_gap`: With the absolute loss, two labels at one input cost at least their gap, whatever the model answers.
- `ContradictingLabels.with_the_absolute_loss_the_label_with_more_copies_is_a_best_answer`: With the absolute loss, the label with more copies is a best answer: no other answer costs less.
- `ContradictingLabels.two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover`: Two labels at inputs a gap apart, and a model whose outputs at the two inputs differ by at most the ...
- `ContradictingLabels.splitting_the_shortfall_reaches_that_cost`: That cost is reached: move each output half the shortfall towards the other label.
- `ContradictingLabels.fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap`: A model that fits both labels needs a slope of at least the difference of the labels over the gap.
- `ContradictingLabels.fitting_two_labels_needs_travel_of_their_difference_over_the_feature_distance`: A model that is linear in its weights, `weights · features`.
- `ContradictingLabels.two_labels_a_distance_apart_cost_half_the_square_of_the_shortfall_in_any_dimension`: The bound of the two copies moved apart, for inputs from any space with a distance and for outputs ...
- `ContradictingLabels.cross_entropy_of_many_classes_is_least_at_the_share_of_each_class`: With any number of classes, the cross-entropy at one input is least when each class gets the share ...
- `ContradictingLabels.an_extra_input_that_differs_lets_a_model_fit_both_labels`: Two points with the same input and different labels cannot both be fitted ...

### connection-to-double-descent/double-descent

#### [DoubleDescent.lean](../../book/connection-to-double-descent/double-descent/DoubleDescent.lean): Double descent, as the travel peak.

- `output_moves_at_most_length_times_distance`: The output on a feature vector moves by at most its length times the distance moved in parameter ... (ch 46)
- `fit_near_the_start_is_tame_everywhere`: A fit near the start is tame everywhere. (ch 11, 18, 21, 62)
- `root_of_squared_size_over_strength_equals_size_over_root`: The square root of a size squared over a strength is the size over the root of the strength.
- `floor_times_preimage_length_is_at_most_residual_length`: A strong kernel keeps the preimage short.
- `travel_is_at_most_residual_over_root_of_kernel_floor`: The travel is large only where the kernel is weak. (ch 10)
- `kernel_is_symmetric`: The kernel is symmetric.
- `no_fit_along_a_direction_of_zero_strength`: Strength zero: out of reach. (ch 11, 62)
- `travel_along_a_direction_equals_residual_over_root_of_strength`: Strength `strength`: the exact price. (ch 11, 62)
- `weaker_direction_needs_at_least_as_much_travel`: The peak. (ch 10)
- `one_training_point_has_tight_features`: With one training point and feature vector `feature_vector`, the kernel is the squared length of ...
- `travel_for_one_point_equals_error_over_feature_length`: One training point.

#### [DoubleDescentNoise.lean](../../book/connection-to-double-descent/double-descent/DoubleDescentNoise.lean): Noise on the double descent curve.

- `prediction_from_noisy_labels_is_clean_prediction_plus_recorded_noise`: The noise is recorded beside the pattern.
- `uncorrelated_label_noise_has_the_same_variance_along_every_direction`: Independent label noise looks the same along every direction.
- `expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`: The expected test error is the clean error plus the noise variance times the amplification. (ch 8, 11, 62)
- `gap_to_the_noise_free_curve_is_noise_variance_times_amplification`: Reading 2: the gap to the noise-free curve.
- `noise_variance_is_the_gap_over_the_amplification`: Reading 1: the height says how much noise. (ch 62)
- `amplification_is_at_least_use_squared_over_strength`: The peak: a new input that uses a weak weight direction amplifies the noise. (ch 62)
- `amplification_is_at_most_feature_length_squared_over_kernel_floor`: The second descent: a strong kernel keeps the amplification small.
- `noise_part_is_at_most_noise_variance_times_feature_length_squared_over_kernel_floor`: Reading 3: what the recorded noise costs at a new input.

#### [DoubleDescentSides.lean](../../book/connection-to-double-descent/double-descent/DoubleDescentSides.lean): The two sides of the double descent peak: when is the model on the left the

- `left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level`: The left model is better exactly when the noise is above the crossing level. (ch 11, 62)
- `with_no_more_amplification_on_the_right_the_noise_never_makes_the_left_better`: When the right model amplifies no more, noise never helps the left.
- `best_model_on_the_left_balances_clean_gain_against_noise_let_in`: The best model balances clean gain against noise let in.
- `fitted_labels_of_least_squares_add_up_to_one_share_per_feature`: One share per feature.
- `fitted_label_matrix_is_symmetric`: The fitted-label matrix is its own transpose.
- `fitting_twice_is_fitting_once`: Fitting the fitted labels again changes nothing.
- `squared_influences_at_the_training_inputs_add_up_to_the_feature_count`: At the training inputs the amplification adds up to the feature count.
- `at_the_training_inputs_each_feature_lets_in_one_share_of_the_noise`: At the training inputs each feature lets in one share of the noise.
- `next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left`: One more feature helps exactly when its energy is above the noise per point left. (ch 62)
- `with_energy_falling_as_one_over_the_square_the_best_model_is_half_way`: With energy falling as one over the square, the best model is half way. (ch 62)
- `label_noise_never_moves_the_best_model_to_the_right`: Label noise never moves the best model to the right. (ch 62)
- `in_the_gaussian_model_noise_is_amplified_exactly_past_half_way`: In the Gaussian model the noise is amplified exactly past half way.
- `slowly_falling_tail_stops_the_best_model_early`: A slowly falling tail stops the best model early. (ch 62)
- `quickly_falling_tail_keeps_the_next_feature_worth_adding`: A quickly falling tail keeps the next feature worth adding. (ch 62)
- `power_tail_with_exponent_at_most_one_falls_slowly`: A power tail with exponent at most one falls slowly.
- `past_the_peak_the_risk_is_predicting_zero_minus_signal_recovered_plus_noise_let_in`: Past the peak: predicting zero, minus the signal recovered, plus what is let in.
- `past_the_peak_one_more_empty_feature_helps_exactly_when_it_damps_more_than_it_loses`: Past the peak, one more feature with no signal helps exactly when it damps more than it loses.
- `twice_the_geometric_mean_is_at_most_the_sum`: Twice the geometric mean of two numbers that are not negative is at most their sum.
- `past_the_peak_the_risk_is_above_kept_signal_plus_the_rest_over_the_kept_share`: Past the peak the risk is above the kept share of the signal plus the rest divided by the kept ...
- `past_the_peak_the_risk_is_above_twice_the_geometric_mean_of_signal_and_the_rest`: Past the peak the risk is above twice the geometric mean of the signal in the model and the rest.
- `target_that_fits_in_half_the_points_is_best_learned_on_the_left_when_signal_is_above_noise`: A target that fits in half the points is best learned on the left when the signal is above the ... (ch 62)
- `with_equally_weak_features_no_model_on_the_left_beats_predicting_zero`: With equally weak features no model on the left beats predicting zero. (ch 62)
- `with_equally_weak_features_every_feature_added_past_the_peak_helps`: With equally weak features every feature added past the peak helps.
- `with_equally_weak_features_all_of_them_beat_predicting_zero_exactly_when_signal_per_feature_is_above_noise_per_spare_feature`: With equally weak features, going beyond the wall is worth it exactly when the signal per feature ...

#### [LabelNoiseScores.lean](../../book/connection-to-double-descent/double-descent/LabelNoiseScores.lean): Finding wrong labels with the models on either side of the double descent

- `shifting_one_label_moves_each_linear_score_by_the_shift_times_its_weight`: A wrong label moves each linear score by the shift times one weight.
- `shifted_label_has_the_largest_score_when_the_shift_is_large_enough`: The wrong label has the largest score when the shift is large enough.
- `leverage_is_the_sum_of_the_squares_of_its_row`: The leverage of a point is the sum of the squared entries of its row.
- `leverage_is_between_zero_and_one`: Leverage is between zero and one.
- `influence_on_another_fit_is_at_most_root_of_leverage_times_one_minus_leverage`: The influence on another point's fit is limited by the leverage.
- `miss_of_a_shifted_label_moves_by_the_shift_times_one_minus_leverage`: The miss at a wrong label moves by the shift times one minus the leverage.
- `model_that_fits_every_label_has_no_miss_to_score`: A model that fits every label has no miss to score. (ch 62)
- `a_wrong_label_and_a_sharp_curve_give_the_same_labels`: A wrong label and a sharp curve give the same labels.
- `no_score_of_the_labels_alone_tells_a_wrong_label_from_a_sharp_curve`: No score of the labels alone tells the two apart. (ch 62)
- `two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`: With a slope limit, two labels too far apart cannot both be nearly right. (ch 5)
- `label_that_does_not_come_back_was_wrong`: A label that does not come back was wrong.
- `models_that_disagree_by_more_than_twice_the_tolerance_cannot_both_be_right`: Two models that disagree by more than twice the tolerance cannot both be right.
- `at_risk_test_sample_is_never_where_left_and_right_disagree`: An at-risk test sample is never where left and right disagree.
- `at_risk_status_is_the_same_in_both_stories_away_from_the_bump`: Away from the bump, a test sample is at risk in both stories or in neither.
- `no_model_is_right_in_both_stories_inside_the_bump`: Inside the bump, no model is right in both stories.
- `student_of_a_teacher_that_fits_every_label_is_trained_on_the_noisy_labels`: A student of a teacher that fits every label is trained on the noisy labels.
- `student_with_the_teachers_features_copies_the_teacher_at_the_training_inputs`: A student with the teacher's features copies the teacher.
- `student_fit_never_holds_more_than_it_was_handed`: The student's fit never holds more than it was handed.
- `harm_is_the_squared_move_minus_twice_its_overlap_with_what_was_missing`: Harm is the squared move minus twice its overlap with what was missing.
- `sample_helps_exactly_when_more_than_half_its_move_lands_on_what_was_missing`: A sample helps exactly when more than half of its move lands on what was missing, and harms exactly ...
- `harm_is_a_parabola_in_the_surprise`: Harm is a parabola in the surprise.
- `sample_helps_exactly_when_its_surprise_is_between_zero_and_twice_the_best_one`: A sample helps exactly when its surprise is between zero and twice what the held-out points ask for.
- `sample_that_is_no_surprise_does_no_harm_and_no_good`: A sample that is no surprise does no harm and no good.
- `wrong_label_where_nothing_was_missing_harms_by_the_reach_times_the_shift_squared`: A wrong label where nothing was missing harms by the reach times the shift squared.
- `noise_on_the_held_out_labels_changes_the_harm_by_twice_its_overlap_with_the_move`: Noise on the held-out labels changes the harm by twice its overlap with the move.

### connection-to-double-descent/double-descent-as-the-travel-peak

#### [SpectralBias.lean](../../book/connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean): Spectral bias: strong directions are learned first.

- `larger_rate_leaves_a_smaller_share`: A larger rate leaves a smaller share. (ch 19)
- `learning_cannot_be_hurried`: It cannot be hurried. (ch 19, 21)
- `learning_does_run_out`: It does run out. (ch 19, 31)
- `strong_directions_first`: Strong directions are learned first. (ch 19, 62)
- `one_step_shrinks_one_direction`: One step, one direction. (ch 10, 11, 19, 21)
- `each_direction_runs_on_its_own_clock`: Each direction on its own clock. (ch 8, 19)
- `direction_of_zero_strength_is_never_learned`: Strength zero: never learned. (ch 19)
- `spectral_bias`: Spectral bias. (ch 19)

#### [TravelSum.lean](../../book/connection-to-double-descent/double-descent-as-the-travel-peak/TravelSum.lean): Travel squared, pattern by pattern, and what a new training row does to the

- `the_squared_travel_is_the_sum_over_patterns_of_squared_residual_over_strength`: The squared travel is a sum over patterns.
- `under_label_noise_the_mean_squared_travel_adds_noise_variance_over_strength_for_every_pattern`: Under label noise every pattern pays noise variance over strength.
- `a_new_training_row_never_raises_the_weakest_strength_of_the_patterns`: A new training row never raises the weakest strength.

#### [WeightDecay.lean](../../book/connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean): Weight decay, early stopping and spare parameters are one thing.

- `early_stopping_leaves_at_most_what_weight_decay_leaves`: Early stopping cuts at least as hard as weight decay. (ch 21, 62)
- `early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half`: Early stopping and its matching weight decay differ by at most a half. (ch 21)
- `matching_penalty_gives_the_same_share`: The matching penalty. (ch 21)
- `early_stopping_learns_at_most_twice_what_its_matching_weight_decay_learns`: Early stopping learns at most twice what its matching weight decay learns, in every direction. (ch 21)
- `weight_decay_caps_the_travel_one_pattern_can_cause`: Weight decay caps the travel one pattern can cause, whatever the strength of the pattern, and the ...
- `ridge_fit_lowers_the_residual_by_its_pull_over_the_total_strength`: The fit moves the residual down by the kernel's pull on it, divided by the total strength.
- `weight_decay_leaves_a_share_of_the_residual`: What weight decay leaves. (ch 21)
- `weight_decay_fit_is_a_resting_point`: The resting point. (ch 21)
- `decay_step_rests_at_the_weight_decay_fit`: Gradient descent with weight decay rests there. (ch 21)
- `weight_decay_is_spare_parameters`: Weight decay is spare parameters. (ch 21)

### connection-to-double-descent/noise-on-double-descent

#### [AmplificationByPattern.lean](../../book/connection-to-double-descent/noise-on-double-descent/AmplificationByPattern.lean): The amplification of label noise, written out pattern by pattern.

- `amplification_below_the_threshold_is_the_sum_of_use_squared_over_strength`: Below the threshold the amplification is the sum over the weight directions of use squared over ...
- `amplification_past_the_threshold_is_the_sum_of_use_squared_over_strength`: Past the threshold the amplification is the sum over the kernel's patterns of use squared over ... (ch 11)
- `residual_of_noisy_labels_is_the_residual_of_the_noise_when_features_express_the_clean_labels`: When the features can express the clean labels, the training residual holds noise only.

#### [BiasVariance.lean](../../book/connection-to-double-descent/noise-on-double-descent/BiasVariance.lean): Bias and variance, and what the dial is.

- `floor_shrinks_the_signal_term`: The bias. (ch 44)
- `raising_the_floor_raises_the_bias`: Raising the floor raises the bias. (ch 44)
- `raising_the_floor_lowers_the_variance`: Raising the floor lowers the variance. (ch 44)
- `bias_variance`: Bias squared plus variance. (ch 21, 44)
- `expected_squared_error_splits_into_signal_and_noise`: The split for a signal and a noise. (ch 44)
- `the_variance_falls_by_at_least_this_much`: With a floor no larger than the noise strength, the variance falls by at least ...
- `a_small_enough_floor_beats_no_floor`: A small enough floor beats no floor.

### connection-to-egg-cartons/double-descent-egg-carton

#### [DoubleDescentShape.lean](../../book/connection-to-egg-cartons/double-descent-egg-carton/DoubleDescentShape.lean): Double descent, the shape: the hardest direction is weakest at the threshold.

- `weakest_strength_is_at_least_zero`: The weakest strength is never negative: it is the least of squares.
- `weakest_strength_gives_a_floor`: The weakest strength is a floor.
- `floor_squared_is_at_most_weakest_strength`: A floor that holds for every vector is at most the root of the weakest strength: its square is at ...
- `floor_passes_to_the_adjoint`: A floor passes to the adjoint, between spaces of one size.
- `weakest_strength_is_at_most_that_of_the_adjoint`: Between spaces of one dimension, the weakest strength of a map is at most that of its adjoint: the ...
- `weakest_strength_of_a_square_map_equals_that_of_its_adjoint`: A square map and its adjoint have one weakest strength.
- `feature_predict_equals_weighted_sum_of_columns`: The model's prediction is the weighted sum of the columns.
- `squared_length_of_correlations_equals_sum_of_squares`: The adjoint of the model sends a vector of outputs to its inner product with each column, and its ...
- `weakest_weight_strength_falls_as_features_are_added`: A new feature can only weaken the weakest weight direction.
- `weakest_output_strength_rises_as_features_are_added`: A new feature can only strengthen the weakest output direction.
- `weakest_strength_falls_until_the_threshold_and_rises_after`: Double descent, the shape: the weakest strength dips at the threshold. (ch 11, 62)

#### [EggCartonFeatures.lean](../../book/connection-to-egg-cartons/double-descent-egg-carton/EggCartonFeatures.lean): The egg carton's features: what can be proved about double descent on them.

- `one_egg_carton_term_is_a_weighted_sum_of_four_products_of_waves`: One egg-carton term is a weighted sum of four features.
- `every_pair_is_a_length_and_an_angle`: Every pair of numbers is a length times a point on the circle.
- `four_weights_make_one_egg_carton_term_exactly_when_the_cross_products_agree`: Four weights are one egg-carton term exactly when their cross products agree.
- `fitting_scaled_features_is_fitting_plain_features_with_scaled_weights`: Fitting scaled features is fitting the plain ones with scaled weights.
- `scaling_the_features_does_not_change_a_fit_that_is_the_only_best_one`: A fit that is the only best one is not changed by scaling.
- `the_shortest_fit_never_gets_longer_as_features_are_added`: Once the targets can be fitted, more features never lengthen the shortest fit.
- `below_the_threshold_a_new_feature_can_shorten_the_least_squares_fit`: Below the threshold there is no such rule.
- `a_product_of_two_sines_changes_by_at_most_the_larger_angle_change`: A product of two sines changes by at most the larger angle change.
- `the_steepest_slope_of_an_egg_term_is_its_height_times_the_larger_frequency`: The steepest slope of one term is its height times `π` times the larger frequency.
- `with_heights_one_over_j_plus_k_every_term_has_nearly_the_same_slope`: With heights `1/(j+k)` every term has nearly the same slope.
- `squared_heights_one_over_j_times_k_have_a_finite_sum`: With heights `1/(j k)` the squared heights have a finite sum over all pairs of frequencies: it is ...
- `squared_heights_one_over_j_plus_k_have_no_finite_sum`: With heights `1/(j+k)` they do not.

### connection-to-egg-cartons/the-egg-carton

#### [EggCarton.lean](../../book/connection-to-egg-cartons/the-egg-carton/EggCarton.lean): The egg carton: a sum of terms, each the product of a wave across and a wave

- `egg_carton_base_is_measurable`: The sum with only the phases left depends on the phases in a measurable way, so its distribution is ...
- `egg_carton_output_is_the_base_at_uniform_phases`: The output at any input is the egg carton at uniform phases.
- `egg_carton_has_the_same_output_distribution_at_every_input`: The egg carton has the same output distribution at every input.
- `squeezing_an_egg_carton_scales_its_frequencies`: Squeezing the egg carton scales its frequencies.
- `squeezing_an_egg_carton_changes_no_one_point_distribution`: No better.
- `circle_sine_is_a_real_sine`: The sine of a real angle plus a phase on the circle is an ordinary sine: the phase can be written ...
- `product_of_sines_changes_by_at_most_the_angle_changes`: A product of two sines changes by at most the change in its two angles.
- `every_egg_carton_has_bounded_slope`: Steeper.
- `egg_carton_pays_the_slope_tax`: The slope tax for the egg carton.
- `squeezed_egg_carton_covers_its_band_within_a_shorter_reach`: Closer, from the line to the surface.
- `one_term_egg_carton_covers_its_band_within_half_a_wave`: Closer, for one term.
- `dominant_term_egg_carton_covers_its_band_within_half_a_wave`: Closer, with one dominant term.

#### [EggCartonTheorem.lean](../../book/connection-to-egg-cartons/the-egg-carton/EggCartonTheorem.lean): The squiggly line theorem, for an egg carton with one dominant term.

- `squeezed_dominant_egg_carton_covers_its_band`: Every draw of the squeezed egg carton covers the dominant band within the half wave divided by the ...
- `squiggly_line_theorem_for_the_egg_carton`: The squiggly line theorem (for an egg carton with one dominant term).
- `the_egg_carton_meets_the_conditions_of_the_theorem`: The egg carton meets the three conditions of the theorem for any function. (ch 8)
- `squeezed_egg_carton_is_the_egg_carton_with_scaled_frequencies`: The squeeze of the theorem for any function is the squeeze of this file: squeezing the inputs of an ...

#### [EggCartonTransformer.lean](../../book/connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean): The egg carton transformer: the attention score of a head that reads

- `channel_reading_is_a_shifted_sine`: A channel's reading is a sine of the position, shifted by the angle of its weight pair. (ch 61)
- `sinusoidal_score_is_an_egg_carton`: The score is an egg carton. (ch 61)
- `sinusoidal_score_has_bounded_slope`: Steeper. (ch 61)
- `squeezed_sinusoidal_score_with_a_dominant_channel_covers_its_band`: Closer. (ch 61)
- `rotary_score_is_a_cosine_of_the_gap`: The rotary score is the product of the two lengths times the cosine of the angle between the turned ... (ch 61)
- `rotary_score_is_a_random_phase_sine_of_the_gap`: A cosine of the gap is a random-phase sine of the gap, a quarter turn on.
- `rotary_score_is_two_egg_carton_terms_with_tied_phases`: One rotary frequency is two egg carton terms of the same amplitude and frequencies whose four ... (ch 61)
- `rotary_score_covers_its_band_within_a_quarter_wave`: Closer, in half the distance. (ch 61)
- `the_sinusoidal_score_meets_the_conditions_of_the_theorem`: The attention score meets the three conditions of the theorem for any function. (ch 8, 61)

#### [HyperEggCarton.lean](../../book/connection-to-egg-cartons/the-egg-carton/HyperEggCarton.lean): The hyper egg carton: the egg carton of `EggCarton.lean` with any finite set

- `hyper_egg_carton_base_is_measurable`: The sum with only the phases left depends on the phases in a measurable way, so its distribution is ...
- `hyper_egg_carton_output_is_the_base_at_uniform_phases`: The output at any input is the hyper egg carton at uniform phases.
- `hyper_egg_carton_has_the_same_output_distribution_at_every_input`: The hyper egg carton has the same output distribution at every input.
- `squeezing_a_hyper_egg_carton_scales_its_frequencies`: Squeezing the hyper egg carton scales its frequencies.
- `squeezing_a_hyper_egg_carton_changes_no_one_point_distribution`: No better.
- `product_of_bounded_numbers_changes_by_at_most_the_sum_of_the_changes`: A product of numbers that are at most 1 in size changes by at most the sum of the changes of its ...
- `every_hyper_egg_carton_has_bounded_slope`: Steeper.
- `hyper_egg_carton_pays_the_slope_tax`: The slope tax for the hyper egg carton.
- `squeezed_hyper_egg_carton_covers_its_band_within_a_shorter_reach`: Closer, from the line to the hyper surface.
- `dominant_term_hyper_egg_carton_covers_its_band`: Closer, with one dominant term.

#### [HyperEggCartonFold.lean](../../book/connection-to-egg-cartons/the-egg-carton/HyperEggCartonFold.lean): A folding construction fills the cube.

- `folding_every_coordinate_fills_the_cube_within_one_over_two_to_the_layers`: Folding every coordinate fills the cube.
- `the_folded_egg_carton_takes_every_value_within_one_over_two_to_the_layers_of_every_point`: The folded egg carton takes every value near every point.

#### [HyperEggCartonReach.lean](../../book/connection-to-egg-cartons/the-egg-carton/HyperEggCartonReach.lean): The hyper egg carton with no dominant term: closer, in distribution.

- `moving_the_point_shifts_the_phases`: Moving the point by an offset is the same as adding `frequency * offset` to every phase.
- `phases_that_reach_from_a_moved_point`: The draws that reach a label from a moved point are the draws whose shifted phases reach it from ...
- `share_of_draws_that_reach_is_the_same_at_every_point`: The share of draws that reach a label is the same at every point.
- `phases_that_reach_after_a_squeeze`: The draws for which the squeezed surface reaches a label within `reach / squeeze_factor` of a point ...
- `squeezing_divides_the_reach_and_keeps_the_share`: Closer, in distribution, with no dominant term.

#### [HyperEggCartonTheorem.lean](../../book/connection-to-egg-cartons/the-egg-carton/HyperEggCartonTheorem.lean): The squiggly line theorem, for a hyper egg carton with one dominant term.

- `squeezed_dominant_hyper_egg_carton_covers_its_band`: Every draw of the squeezed hyper egg carton covers the dominant band within the reach divided by ...
- `squiggly_line_theorem_for_the_hyper_egg_carton`: The squiggly line theorem (for a hyper egg carton with one dominant term).

#### [Kink.lean](../../book/connection-to-egg-cartons/the-egg-carton/Kink.lean): The kink: the cheapest step from one dimple of the egg carton to the next.

- `the_height_of_the_carton_is_twice_a_squared_sine`: (no doc comment)
- `the_slope_of_the_kink_is_twice_the_sine_of_half_of_it`: The slope of the kink is `2 sin(kink / 2)`.
- `the_kink_solves_the_still_chain_equation`: The kink is a still position of the chain: `curve'' = sin(curve)`.
- `the_kink_goes_from_one_dimple_to_the_next`: The kink goes from one dimple to the next: from 0 to a full turn.
- `the_cost_of_a_stretch_is_at_least_its_weighted_travel`: A stretch of chain costs at least its weighted travel.
- `no_step_to_the_next_dimple_costs_less_than_eight`: No step from one dimple to the next costs less than 8.
- `the_kink_costs_exactly_eight`: The kink costs exactly 8, so it is a cheapest step.

### connection-to-egg-cartons/the-egg-carton-transformer

#### [FrequencyDomainHead.lean](../../book/connection-to-egg-cartons/the-egg-carton-transformer/FrequencyDomainHead.lean): Q, K and V in the frequency domain.

- `frequency_and_its_alias_agree_on_whole_numbers`: A frequency and its alias agree on whole numbers. (ch 8, 61)
- `grid_wave_adds_to_zero_over_the_context`: A grid wave adds to zero over the context. (ch 61)
- `product_of_sines`: The product of two sines, as a difference of two cosines.
- `different_grid_waves_multiply_and_add_to_zero`: Different grid waves multiply and add to zero. (ch 61)
- `same_grid_waves_multiply_and_add_to_half_the_length`: The same grid wave twice multiplies and adds to half the length. (ch 61)
- `channel_that_hears_its_frequency_answers_at_its_query_frequency`: A channel that hears its frequency answers at its query frequency. (ch 61)
- `channel_that_hears_another_frequency_answers_nothing`: A channel that hears another frequency answers nothing. (ch 61)
- `head_that_reads_the_gap_keeps_each_wave`: A head that reads the gap keeps each wave. (ch 61)
- `gap_round_a_padded_circle_is_the_gap_on_the_line`: On a padded circle the gap is the gap on the line. (ch 61)
- `head_on_a_line_is_two_sums_round_the_circle_divided`: A head on a line is two sums round the circle, divided. (ch 61)
- `a_score_with_a_query_term_and_a_key_term_is_still_two_sums_round_the_circle_divided`: A score with a query term and a key term is still two sums round the circle. (ch 61)

### connection-to-ensembles-and-diffusion/averaging

#### [JensenAndDenoiserLimits.lean](../../book/connection-to-ensembles-and-diffusion/averaging/JensenAndDenoiserLimits.lean): Averaging under log loss, a strictly better ensemble, the two noise limits of

- `log_loss_of_the_average_score_is_at_most_the_average_loss`: The log loss of the average score is at most the average loss.
- `log_loss_of_the_average_probability_is_at_most_the_average_loss`: Averaging probabilities cannot lose either.
- `ensemble_of_differing_members_is_strictly_better_than_the_average_member`: Members that differ make a strictly better ensemble.
- `ideal_denoiser_as_a_sum_with_an_offset`: The ideal denoiser written as a sum.
- `ideal_denoiser_at_high_noise_tends_to_the_plain_average`: With much noise the ideal denoiser returns the plain average of the training examples, in the limit.
- `ideal_denoiser_at_low_noise_tends_to_the_average_of_the_nearest`: With little noise the ideal denoiser returns the average of the nearest examples, in the limit.
- `running_blend_with_vanishing_pulls_vanishes`: If each new offset is a blend of the old one and a pull, the kept shares are ...
- `sampler_settles_where_the_denoiser_outputs_settle`: A sampler run whose denoiser outputs settle at `target` settles there too.
- `sampler_limit_with_one_nearest_example_is_that_example`: The sampler cannot end between examples, unless it ends at a tie.
- `ideal_denoiser_of_two_examples_on_a_line_is_a_tanh`: With two examples the ideal denoiser is a hyperbolic tangent.
- `sampler_started_half_way_between_two_examples_stays_there`: A start half way between two examples never leaves.
- `half_the_number_is_at_most_its_tanh`: `tanh` of a number from 0 to 1 is at least half of it.
- `sampler_with_two_examples_on_a_line_ends_at_the_one_on_its_side`: With two examples on a line every start to one side ends at that side's example.

#### [ModeConnectivity.lean](../../book/connection-to-ensembles-and-diffusion/averaging/ModeConnectivity.lean): Mode connectivity: when two fits are joined by a straight line.

- `a_blend_is_no_larger_than_the_larger_of_the_two`: A blend is no larger than the larger of the two.
- `residual_on_the_line_between_two_settings`: On the straight line between two settings of the weights, the error is the matching blend of the ... (ch 36)
- `line_between_two_fits_is_all_fits`: The line between two fits is all fits. (ch 36)
- `no_barrier`: There is never a hill. (ch 36)
- `two_layer_hill_exactly`: The hill, exactly. (ch 36)
- `mirror_image_is_the_same_function`: A mirror image is the same function. (ch 36)
- `halfway_to_the_mirror_image_everything_is_lost`: Halfway to the mirror image, everything is lost. (ch 36, 38)

#### [MovingAverage.lean](../../book/connection-to-ensembles-and-diffusion/averaging/MovingAverage.lean): A moving average of the weights, and a weight average that overshoots both

- `moving_average_is_a_weighted_sum_of_the_past_weights`: A moving average is a weighted sum of the past weights.
- `moving_average_shares_add_to_one_minus_decay_to_the_steps`: The shares add to `1 - decay ^ step_count`.
- `blend_of_two_fits_of_a_product_misses_by_the_product_of_the_gaps`: A blend of two fits of a product misses by the product of the gaps.
- `blend_of_two_crossed_fits_is_above_the_target`: A blend of two crossed fits is above the target.

### connection-to-ensembles-and-diffusion/mixing

#### [Mixing.lean](../../book/connection-to-ensembles-and-diffusion/mixing/Mixing.lean): Mixing: five more things that are averages, and one that is not.

- `message_passing_layer_shrinks_the_spread`: A message-passing layer shrinks the spread. (ch 39)
- `one_more_layer_narrows_the_band`: One layer of message passing takes values in a band to values in a band that is narrower by the ...
- `values_stay_in_a_narrowing_band`: After any number of layers, all the values sit in a band that much narrower than the one they ...
- `depth_blurs_the_nodes`: Depth blurs the nodes. (ch 39)
- `noising_step_keeps_total_variance_at_one`: The schedule keeps the total variance at one. (ch 39)
- `signal_share_after_many_noising_steps`: The signal's share is the product of the factors `1 - noise_rate`. (ch 39)
- `averaged_model_ignores_the_moves`: The averaged model ignores the moves. (ch 39)
- `averaged_model_is_no_steeper`: And it is no steeper, when the moves keep distances. (ch 39)
- `baseline_pushes_nothing_on_average`: A baseline pushes nothing on average. (ch 39)
- `subtracting_a_baseline_keeps_the_average_push`: So subtracting a baseline from every reward leaves the average push as it was. (ch 39)
- `guidance_moves_along_the_prompt_direction`: Guidance moves from the plain prediction in the direction of the prompt, `1 + guidance_strength` ... (ch 39)
- `guided_step_is_longer_by_one_plus_strength`: The guided step is `1 + guidance_strength` times as long as the plain step. (ch 39)
- `guidance_on_the_stretch_forces_a_zero_step`: If the guided prediction is a mix of the two predictions with shares that add to one, then ...
- `guidance_is_not_an_average`: Guidance is not an average. (ch 39)

#### [MixingLimits.lean](../../book/connection-to-ensembles-and-diffusion/mixing/MixingLimits.lean): What the page "Mixing: graph networks, diffusion schedules, augmentation,

- `several_layers_are_one_layer_of_the_matrix_power`: Several layers with the weights `node_weights` are one layer with the weights of the matrix power.
- `rows_of_a_power_still_add_to_one`: The rows of a power of a table whose rows add to one still add to one.
- `depth_blurs_a_sparse_graph_in_blocks_of_layers`: A sparse graph mixes in blocks.
- `a_connected_graph_with_self_weights_has_a_power_with_no_zeros`: A connected graph with self weights has a power with no zeros, so a floor for blocks of layers ...
- `two_nodes_that_swap_their_values_never_blur`: Without self weights the blur can fail.
- `a_link_to_the_input_has_one_fixed_point_and_the_layers_approach_it`: One fixed point, and the layers approach it.
- `the_fixed_point_with_a_link_to_the_input_keeps_a_spread`: The spread stays.
- `a_baseline_changes_the_variance_of_the_push_by_a_square_around_the_best_baseline`: A baseline changes the noise by a square.
- `random_directions_overlap_beyond_a_limit_with_small_chance`: Random directions rarely overlap (Chebyshev).

#### [OnAverage.lean](../../book/connection-to-ensembles-and-diffusion/mixing/OnAverage.lean): Two facts about averages: the median, and random directions.

- `moving_the_centre_up_changes_one_error_by_at_least_the_shift`: Moving the centre up costs a point at or below the old centre the whole shift, and saves a point ...
- `signed_shifts_add_up_to_the_shift_times_the_surplus`: Added over all points, the signed shifts are the shift times "all the points minus twice the points ...
- `moving_a_centre_away_from_the_median_does_not_help`: Moving a centre up, away from a value that has at most half the points above it, does not lower the ...
- `absolute_error_is_least_at_a_median`: Absolute error is least at a median. (ch 39)
- `squared_overlap_is_a_sum_over_pairs_of_coordinates`: The squared overlap of one vector, times a weight, is one term for every pair of coordinates.
- `random_directions_are_nearly_at_right_angles`: Random directions are nearly at right angles, on average. (ch 39)

### connection-to-exotic-hardware-light-and-rubber/packed-discs

#### [PackedDiscs.lean](../../book/connection-to-exotic-hardware-light-and-rubber/packed-discs/PackedDiscs.lean): Rubber discs packed in a frame and pressed from the walls.

- `every_contact_in_a_pushed_row_carries_the_push`: Every contact in a pushed row carries the push.
- `disc_in_a_square_packing_is_squeezed_by_row_push_minus_column_push`: A disc in a square packing is squeezed by row push minus column push.
- `three_cosines_a_third_of_a_turn_apart_add_to_zero`: Three waves a third of a turn apart add to zero (cosines).
- `three_sines_a_third_of_a_turn_apart_add_to_zero`: Three waves a third of a turn apart add to zero (sines).
- `disc_pushed_equally_from_six_sides_is_not_squeezed`: A disc pushed equally from six sides is not squeezed.
- `square_packing_delay_is_a_row_part_minus_a_column_part`: The delays of a square packing are a row part minus a column part.
- `square_packing_cannot_show_a_checkerboard`: A square packing cannot show a checkerboard.
- `square_packing_along_the_polarizers_is_dark`: A square packing along the polarizers is dark.
- `square_packing_on_the_diagonal_is_a_row_wave_times_a_column_wave`: A square packing on the diagonal is one row wave times one column wave.
- `disc_squeezed_along_the_columns_on_the_diagonal`: A disc squeezed along the columns, on the diagonal.
- `disc_on_the_diagonal_passes_by_the_difference_of_its_pushes`: On the diagonal, the brightness of a disc depends only on the difference of its two pushes.
- `turning_a_square_packing_only_dims_it`: Turning a square packing only dims it.
- `two_discs_with_one_axis_add_their_delays`: Two discs with one axis, one behind the other, add their delays.

#### [StackedPlates.lean](../../book/connection-to-exotic-hardware-light-and-rubber/packed-discs/StackedPlates.lean): Why one plate cannot steer light and two plates with a gap can.

- `one_disc_only_dims_its_pixel`: A disc only dims its pixel.
- `one_plate_cannot_steer_the_light_of_one_pixel`: One plate cannot steer the light of one pixel.
- `phase_has_brightness_one`: A phase has brightness one.
- `sum_of_two_phases_has_brightness`: Two phases added have brightness `2 + 2 cos(difference)`.
- `difference_of_two_phases_has_brightness`: Two phases subtracted have brightness `2 - 2 cos(difference)`.
- `one_mask_then_a_gap_splits_one_pixel_evenly`: One mask, then a gap, splits one pixel evenly.
- `two_masks_with_a_gap_between_steer_one_pixel`: Two masks with a gap between them steer one pixel.

### connection-to-exotic-hardware-light-and-rubber/polarizer-classifier

#### [TrainedPlate.lean](../../book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/TrainedPlate.lean): A plate whose angle is chosen at each point: what one point of it does.

- `plate_on_horizontal_light`: A plate on horizontal light.
- `plate_between_crossed_polarizers`: The trained three-polarizer experiment, at one point. (ch 13)
- `the_wave_of_twice_an_angle_is_written_with_its_cosine_and_sine`: The wave of twice an angle, `exp(2θi)`, written with the cosine and the sine of the angle itself.
- `plate_on_circular_light`: A plate on circular light.

### connection-to-exotic-hardware-light-and-rubber/polarizers

#### [RubberDisc.lean](../../book/connection-to-exotic-hardware-light-and-rubber/polarizers/RubberDisc.lean): A squeezed rubber disc: a wave plate whose setting is a squeeze.

- `relaxed_disc_changes_nothing`: A relaxed disc changes nothing.
- `turning_keeps_the_brightness`: Turning light by an angle keeps its brightness: the two parts, written along and across a turned ...
- `turning_back_keeps_the_brightness`: Turning back keeps the brightness too.
- `disc_keeps_all_the_light`: A disc keeps all the light. (ch 13)
- `disc_on_horizontal_light`: A disc on horizontal light.
- `disc_between_crossed_polarizers`: A disc between crossed polarizers. (ch 13)
- `half_wave_disc_is_twice_a_polarizer_plate`: A half-wave disc is twice a polarizer plate. (ch 13)
- `squeezing_one_more_wave_changes_nothing`: Squeezing one more wave changes nothing.
- `squeeze_across_is_a_negative_squeeze`: A squeeze across is a negative squeeze.

#### [TravellingLight.lean](../../book/connection-to-exotic-hardware-light-and-rubber/polarizers/TravellingLight.lean): Light that travels: what a gap can and cannot do.

- `a_gap_keeps_the_step_from_each_point_to_the_next`: A wave that has crossed a gap still goes from each point to the next by the same `step`.
- `each_point_of_an_arriving_wave_is_a_power_of_the_step_times_point_zero`: Every point of a wave that has crossed a gap is `step ^ point` times what arrived at point 0.
- `wave_keeps_its_direction`: A gap keeps each wave. (ch 13)
- `beams_stay_beams`: Beams stay beams. (ch 13)
- `the_grating_wave_at_a_point_is_the_exponential_of_twice_the_axis_angle`: The wave of a turning plate at a point is `exp` of twice the angle of the axis there.
- `turning_plate_makes_three_waves`: A turning plate makes three waves. (ch 13)
- `turning_plate_makes_one_wave_of_circular_light`: With circular light a turning plate makes one wave. (ch 13)
- `three_waves_arrive_as_three_waves`: The three waves arrive as three waves. (ch 13)
- `brighter_lamp_scales_every_window`: A brighter lamp scales every window alike. (ch 13)
- `brighter_lamp_keeps_the_brightest_window`: The answer does not depend on the lamp. (ch 13)
- `a_mask_over_a_glowing_point_only_scales_it`: A mask over a glowing point is the same point of light times one number, the mask at that point.
- `one_plate_only_dims_a_glowing_point`: One plate only dims a glowing point. (ch 13)
- `one_plate_cannot_steer_a_glowing_point`: One plate cannot steer lamp light. (ch 13)

### connection-to-famous-problems/parity-is-a-zigzag

#### [ParityCounts.lean](../../book/connection-to-famous-problems/parity-is-a-zigzag/ParityCounts.lean): The four claims for the parity network, read on the counts it is given.

- `tent_layers_at_a_count_give_its_parity`: The tent layers at a count give 0 for an even count and 1 for an odd one.
- `every_count_has_each_bit_at_most_one_step_away`: Every count has a count at most one step away where the network gives the wanted bit. (ch 50)
- `any_bit_target_is_fitted_by_moving_each_count_at_most_one_step`: Any target with values 0 and 1 on the counts is fitted by moving each count at most one step. (ch 50)
- `no_count_gives_a_value_strictly_between_zero_and_one`: No count gives a value strictly between 0 and 1. (ch 50)

#### [ParityZigzag.lean](../../book/connection-to-famous-problems/parity-is-a-zigzag/ParityZigzag.lean): Parity is a zigzag: a first link to circuit lower bounds and P versus NP.

- `count_of_ones_is_at_most_bit_count`: No more bits are on than there are bits.
- `some_bit_string_has_each_count`: Every count from 0 to `bit_count` is the count of some string: turn on the first `ones_count` bits. (ch 50)
- `flipping_any_bit_flips_parity`: Flipping any one bit flips the parity. (ch 50)
- `deep_narrow_network_computes_parity`: A deep narrow network computes parity. (ch 50, 60)
- `shallow_network_on_right_side_of_half_needs_one_unit_per_two_bits`: One unit for every two bits, asking little of the network. (ch 50)
- `shallow_network_needs_one_unit_per_two_bits`: A shallow network needs one unit for every two bits. (ch 50)
- `shallow_network_needs_one_unit_per_bit_less_one`: A shallow network needs one unit for every bit, less one. (ch 50, 60)
- `half_of_all_functions_change_at_any_flip`: Exactly half of all functions change at any given flip. (ch 50)

### connection-to-famous-problems/the-waves-of-the-primes

#### [ClosePrimes.lean](../../book/connection-to-famous-problems/the-waves-of-the-primes/ClosePrimes.lean): Two primes that are close make a wave that stays away from a label for a long stretch.

- `past_any_point_two_primes_are_within_any_factor_above_one`: Past any point there are two primes whose ratio is below any factor above 1.
- `two_close_prime_waves_stay_away_from_three_halves_for_a_long_stretch`: Within `1 / (2 gap)` of `π / gap`, the two waves do not reach `3 / 2` anywhere within `1 / (2 gap)`. (ch 49)
- `some_large_prime_pair_has_no_three_halves_within_any_given_reach`: There are pairs of primes, as large as we like, whose wave misses the label `3 / 2` for a stretch ... (ch 49)

#### [PrimeWaves.lean](../../book/connection-to-famous-problems/the-waves-of-the-primes/PrimeWaves.lean): Waves of the primes: a first link to the Riemann zeta function.

- `log_of_a_prime_is_greater_than_zero`: The frequency of the wave of a prime, `log p`, is above zero.
- `ratio_of_prime_logs_is_irrational`: The frequencies of two different primes have an irrational ratio. (ch 49)
- `turns_of_an_irrational_ratio_are_dense_on_the_circle`: Steps of an irrational number of turns are dense.
- `two_prime_clocks_reach_every_pair_of_phases`: Two prime clocks reach every pair of phases. (ch 49)
- `two_prime_wave_stays_inside_its_band`: The wave never leaves its band: it stays between minus and plus the sum of the two amplitudes. (ch 49)
- `two_prime_wave_near_both_bottoms_is_within_room_of_the_band_bottom`: Near both bottoms, the sum is near the bottom of its band.
- `two_prime_wave_near_both_tops_is_within_room_of_the_band_top`: Near both tops, the sum is near the top of its band.
- `two_prime_wave_takes_each_label_between_its_values_at_two_heights`: The wave is continuous, so it takes every label between two of its values.
- `two_prime_wave_takes_every_label_inside_its_band`: The sum of two prime waves takes every label inside its band. (ch 49)
- `irrational_steps_come_near_every_point_in_bounded_time`: Steps of an irrational size come near every point of the circle within a fixed number of steps. (ch 49)
- `angle_less_its_whole_turns_is_below_one_turn`: Take the whole turns out of an angle: what is left is from 0 up to one turn.
- `left_over_and_a_few_turns_are_at_most_one_more_turn`: Less than one turn, and then at most `step_limit` full turns either way, is at most ...
- `two_prime_clocks_reach_every_pair_of_phases_within_a_fixed_distance`: Two prime clocks reach every pair of phases within a fixed distance of every height. (ch 49)
- `two_prime_wave_covers_a_narrower_band`: The sum of two prime waves covers a narrower band, with a finite reach. (ch 49)
- `two_prime_wave_fits_any_target_after_a_bounded_warp`: Any target in the narrower band is fitted exactly after a bounded warp. (ch 49)
- `one_cosine_wave_changes_at_most_amplitude_times_frequency_times_gap`: One cosine wave changes by at most its amplitude times its frequency times the gap between the two ...
- `two_prime_wave_slope_is_at_most_amplitudes_times_frequencies`: The wave of a prime is as steep as its frequency. (ch 49)
- `two_prime_wave_is_near_the_data_and_pays_the_slope_tax`: The squiggly line sandwich for the sum of two prime waves. (ch 49)
- `commensurate_wave_misses_part_of_its_band`: A wave whose two frequencies have a common period misses part of its band. (ch 49)

### connection-to-gated-layers/gated-layers

#### [SwiGLU.lean](../../book/connection-to-gated-layers/gated-layers/SwiGLU.lean): SwiGLU: a gate that multiplies, and a smooth ReLU as the gate.

- `readout_of_a_single_weight_is_that_input`: A readout whose only weight is a `1` at one position reads that input. (ch 54)
- `one_gated_unit_computes_the_product_of_two_inputs`: One gated unit computes the product of two inputs. (ch 54)
- `one_gated_unit_computes_the_parity_of_two_bits`: One gated unit computes the parity of two bits. (ch 54)
- `sigmoid_above_its_quarter_line_never_rises`: The sigmoid minus the line `1/2 + input/4` never rises as the input rises.
- `sigmoid_is_within_a_quarter_of_the_input_of_one_half`: The sigmoid is within a quarter of the input from one half: `|sigmoid input - 1/2| <= |input| / 4`.
- `sigmoid_gap_with_a_cube_never_falls`: The sigmoid minus the line `1/2 + input/4` plus `input ^ 3 / 48` never falls as the input rises.
- `sigmoid_is_a_quarter_line_up_to_a_cube`: The sigmoid is a quarter line up to a cube. (ch 54)
- `swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power`: Close to zero the swish is half its input plus a quarter of its square. (ch 54)
- `swish_error_near_zero_is_below_three_millionths`: At `|input| <= 1/10` the swish differs from `input / 2 + input ^ 2 / 4` by less than `3e-6`. (ch 54)
- `swiglu_unit_is_a_bilinear_unit_plus_small_terms`: A SwiGLU unit is a bilinear unit plus a small term. (ch 54)
- `swish_has_the_slope_it_is_given`: The slope formula `GET_SWISH_SLOPE` is the slope of the swish. (ch 54)
- `swish_slope_and_its_mirror_add_to_one`: The swish slope at `input` and at `-input` add to one: the swish minus half its input is even. (ch 54)
- `input_is_at_most_exponential_sum_bound`: A bound for the input: `input <= e^input / 10 + 11 e^(-input) / 10 + 6/5`.
- `swish_slope_is_at_most_one_point_one`: The swish slope is at most 11/10. (ch 54)
- `swish_slope_is_at_least_minus_one_tenth`: The swish slope is at least -1/10. (ch 54)
- `swish_is_no_steeper_than_one_point_one`: The swish is no steeper than 11/10. (ch 54)
- `swish_change_is_within_the_slope_bounds_times_the_input_change`: The swish changes by between -1/10 and 11/10 of the input change.
- `product_slope_in_one_factor_is_at_most_the_box_size`: A product has slope at most the box size in one factor. (ch 54)
- `product_slope_in_one_factor_can_reach_the_box_size`: The bound `box_size` for the slope of a product in one factor cannot be lowered: with the other ... (ch 54)
- `product_changes_by_at_most_the_box_size_times_both_changes`: A product on a box has slope at most the box size in each factor. (ch 54)
- `product_is_no_steeper_than_twice_the_box_size_on_a_box`: A product is no steeper than twice the box size on a box. (ch 54)
- `swish_is_at_most_its_input_in_size`: The swish is no larger in size than its input: `|swish input| <= |input|`.
- `swiglu_unit_changes_by_at_most_its_slope_in_each_factor`: A SwiGLU unit on a box. (ch 54)

### connection-to-generalisation-and-robustness/dimpled-manifold-under-training

#### [CurvedSheetTraining.lean](../../book/connection-to-generalisation-and-robustness/dimpled-manifold-under-training/CurvedSheetTraining.lean): Training on a curved sheet: what carries over from the flat sheet, and what

- `DimpleTraining.on_a_curved_sheet_weight_decay_lengthens_the_step_off_the_sheet`: On a curved sheet weight decay lengthens the step off the sheet.
- `DimpleTraining.on_a_curved_sheet_noise_across_charges_the_slope_across_squared`: On a curved sheet noise across charges the slope across squared.
- `DimpleTraining.on_a_curved_sheet_the_worst_step_across_adds_the_slope_times_the_budget`: On a curved sheet the worst step across adds the slope times the budget.
- `DimpleTraining.on_a_curved_sheet_the_slope_across_of_two_layers_follows_the_outer_weight`: On a curved sheet the slope across of two layers follows the outer weight.
- `DimpleTraining.a_tangent_step_from_a_sphere_ends_at_the_hypotenuse`: A step along the tangent leaves the sphere: its length from the centre is `√(radius² + ‖step‖²)`.
- `DimpleTraining.on_a_sphere_noise_along_the_tangent_makes_zero_slope_across_not_the_best`: On a sphere, noise along the tangent makes zero the wrong slope across.
- `DimpleTraining.on_a_sphere_with_a_constant_profile_the_worst_step_in_any_direction_is_the_flat_one`: With a constant profile the worst step in any direction is the flat one.
- `DimpleTraining.on_a_sphere_some_profile_makes_a_step_in_any_direction_worse_than_the_flat_formula`: Some profile makes a step in any direction worse than the flat formula.

#### [DimpleLayer.lean](../../book/connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleLayer.lean): The dimpled manifold: a whole first layer, followed by any later layers.

- `DimpleTraining.the_loss_does_not_depend_on_a_weight_that_reads_a_coordinate_zero_on_all_data`: The loss does not depend on a first layer weight that reads a coordinate which is zero on all data.
- `DimpleTraining.a_first_layer_weight_that_reads_a_zero_coordinate_only_decays`: Each step of gradient descent with weight decay multiplies a weight that reads a zero coordinate by ...
- `DimpleTraining.without_decay_a_first_layer_weight_that_reads_a_zero_coordinate_does_not_move`: Without weight decay a first layer weight that reads a zero coordinate does not move, for a whole ...

#### [DimpleTraining.lean](../../book/connection-to-generalisation-and-robustness/dimpled-manifold-under-training/DimpleTraining.lean): The dimpled manifold: what training does to the slope across the sheet, and

- `DimpleTraining.the_slope_of_the_loss_in_the_dimple_slope_is_zero_on_real_data`: The slope of the loss in the dimple slope is zero on real data.
- `DimpleTraining.weight_decay_shrinks_the_dimple_slope_by_a_fixed_factor_each_step`: Weight decay shrinks the dimple slope by a fixed factor each step.
- `DimpleTraining.gradient_descent_on_real_data_leaves_the_dimple_slope_where_it_started`: Gradient descent on real data leaves the dimple slope where it started.
- `DimpleTraining.weight_decay_lengthens_the_adversarial_step_by_the_inverse_factor`: Weight decay lengthens the adversarial step by the inverse factor. (ch 47)
- `DimpleTraining.noise_off_the_manifold_charges_the_dimple_slope_squared`: Noise off the manifold charges the dimple slope squared.
- `DimpleTraining.with_noise_off_the_manifold_the_best_dimple_slope_is_zero`: With noise off the manifold the best dimple slope is zero.
- `DimpleTraining.the_worst_step_off_the_manifold_adds_the_slope_times_the_budget`: The worst step off the manifold adds the slope times the budget.
- `DimpleTraining.the_dimple_slope_of_two_layers_is_the_outer_weight_times_the_inner_weight_across`: The dimple slope of two layers is the outer weight times the inner weight across.
- `DimpleTraining.the_slope_of_the_loss_in_the_inner_weight_across_is_zero_on_real_data`: The slope of the loss in the inner weight across is zero on real data.
- `DimpleTraining.the_dimple_slope_of_two_layers_grows_with_the_outer_weight`: The dimple slope of two layers grows with the outer weight.
- `DimpleTraining.on_a_curved_sheet_the_loss_does_not_see_the_slope_across`: On a curved sheet the loss does not see the slope across.
- `DimpleTraining.on_a_curved_sheet_any_label_is_one_step_off_the_sheet`: On a curved sheet any label is one step off the sheet.
- `DimpleTraining.a_sphere_is_a_curved_sheet`: A sphere is a curved sheet.

### connection-to-generalisation-and-robustness/fitting-the-noise-without-paying

#### [GaussianJunk.lean](../../book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/GaussianJunk.lean): Fitting noise with Gaussian features: the damage is `n / (D − n − 1)`.

- `GaussianJunk.a_map_with_orthonormal_rows_keeps_the_gaussian_standard`: A linear map whose adjoint is a right inverse of it sends a standard Gaussian to a standard ...
- `GaussianJunk.the_mean_of_the_bell_of_a_gaussian_number`: The mean of `exp (−s x² / 2)` over a standard Gaussian number.
- `GaussianJunk.the_mean_of_the_bell_of_a_gaussian_vector`: The mean of `exp (−s ‖g‖² / 2)` over a standard Gaussian vector with `k` coordinates is `(1 + s)` ...
- `GaussianJunk.a_gaussian_vector_is_almost_never_zero`: A standard Gaussian vector with at least one coordinate is zero with probability zero.
- `GaussianJunk.the_mean_of_one_over_the_squared_length_of_a_gaussian_vector`: The mean of one over the squared length of a standard Gaussian vector with `k ≥ 3` coordinates is ...
- `GaussianJunk.the_column_of_the_inverse_gram_matrix_picks_out_one_row`: For linearly independent rows, the combination of them that column `i` of the inverse Gram matrix ...
- `GaussianJunk.the_diagonal_of_the_inverse_gram_matrix_is_one_over_the_squared_distance_from_the_other_rows`: One diagonal entry of the inverse Gram matrix is one over the squared distance of that row from the ...
- `GaussianJunk.the_tables_with_independent_rows_are_measurable`: The rows are independent exactly when their Gram determinant is not zero, so the set of independent ...
- `GaussianJunk.a_gaussian_vector_almost_never_falls_in_a_proper_subspace`: A standard Gaussian vector falls in a proper subspace with probability zero.
- `GaussianJunk.random_rows_are_almost_always_independent`: No more random rows than coordinates are linearly independent, except with probability zero.
- `GaussianJunk.the_diagonal_of_the_inverse_gram_matrix_is_measurable`: A diagonal entry of the inverse Gram matrix is a measurable function of the rows.
- `GaussianJunk.the_mean_of_one_diagonal_entry_of_the_inverse_gram_matrix`: The mean of one diagonal entry of the inverse Gram matrix of `n` standard Gaussian rows with ...
- `GaussianJunk.the_mean_square_of_a_gaussian_dot_product_is_the_squared_length`: The mean of the squared dot product of a standard Gaussian vector with a fixed vector is the ...
- `GaussianJunk.the_mean_squared_output_of_a_fit_of_noise_is_the_trace_of_the_inverse_gram_matrix`: For independent rows, the mean over the noise and a new input of the squared output of the nearest ...
- `GaussianJunk.the_damage_of_fitting_noise_with_gaussian_features_is_n_over_d_minus_n_minus_one`: The damage of fitting noise with Gaussian features is `noise_size² × n / (D − n − 1)`.

#### [JunkFeatures.lean](../../book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/JunkFeatures.lean): Benign overfitting: junk features that are uneven, where the noise lies, and

- `JunkFeatures.a_kernel_with_a_floor_shrinks_what_it_solves_for`: A kernel with a floor shrinks what it solves for.
- `JunkFeatures.the_damage_of_fitted_noise_is_at_most_overlap_times_noise_over_the_floor`: The damage of fitted noise is at most overlap times noise over the floor.
- `JunkFeatures.the_mean_square_along_a_direction_is_the_variance_times_the_squared_length`: The mean square along a direction is the variance times the squared length.
- `JunkFeatures.noise_puts_an_equal_share_in_every_direction`: Noise puts an equal share in every direction.
- `JunkFeatures.the_junk_overlap_over_the_junk_strength_falls_as_one_over_the_junk_count`: The junk overlap over the junk strength falls as one over the junk count.

#### [Pruning.lean](../../book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Pruning.lean): Lottery tickets: what pruning costs.

- `strengths_add`: Strengths add. (ch 21, 46)
- `pruning_slows_a_direction_down`: Pruning slows a direction down. (ch 46)
- `winning_ticket`: A winning ticket. (ch 46)
- `HAS_TIGHT_FEATURES.whole_model_has_tight_features`: With orthogonal features on both sides, the whole model has orthogonal features too, and the ... (ch 10, 46)
- `pruning_moves_the_fit_farther`: Pruning moves the fit farther. (ch 10, 46)

#### [Shares.lean](../../book/connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/Shares.lean): # Repeated features, and the share of noise a projection keeps

- `NoiseShares.two_shortest_fits_are_equal`: There is only one shortest fit.
- `NoiseShares.repeated_features_give_the_same_shortest_fit`: Repeated features give the same shortest fit.
- `NoiseShares.an_orthogonal_projection_of_rank_D_keeps_the_share_D_over_n_of_even_noise`: The share of the noise that an orthogonal projection of rank `D` keeps is `D / n`.

### connection-to-generalisation-and-robustness/lottery-ticket

#### [LotteryRetraining.lean](../../book/connection-to-generalisation-and-robustness/lottery-ticket/LotteryRetraining.lean): Lottery tickets: what retraining the other weights can win back, for any

- `LotteryTicket.the_loss_after_the_best_retraining_is_the_weight_squared_over_twice_its_inverse_hessian_entry`: The loss after the best retraining is the weight squared over twice its entry in the inverse ...

#### [LotteryTicket.lean](../../book/connection-to-generalisation-and-robustness/lottery-ticket/LotteryTicket.lean): Lottery tickets: which weights can be deleted, and what a ticket is.

- `LotteryTicket.deleting_weights_costs_half_the_strength_times_the_weight_squared`: Deleting weights costs half the strength times the weight squared.
- `LotteryTicket.deleting_one_weight_costs_half_its_strength_times_its_square`: Deleting one weight costs half its strength times its square.
- `LotteryTicket.a_ticket_is_free_exactly_when_each_deleted_weight_is_zero_or_has_no_strength`: A ticket is free exactly when each deleted weight is zero or has no strength.
- `LotteryTicket.with_equal_strengths_the_smaller_weight_is_the_cheaper_one_to_delete`: With equal strengths the smaller weight is the cheaper one to delete.
- `LotteryTicket.with_unequal_strengths_the_smaller_weight_can_be_the_dearer_one_to_delete`: With unequal strengths the smaller weight can be the dearer one to delete.
- `LotteryTicket.swapping_a_deleted_weight_for_one_that_costs_less_lowers_the_cost`: Swapping a deleted weight for one that costs less lowers the cost.
- `LotteryTicket.retraining_a_ticket_wins_nothing_back_when_the_features_are_orthogonal`: Retraining a ticket wins nothing back when the features are orthogonal.
- `LotteryTicket.each_weight_closes_its_gap_on_its_own_clock`: Each weight closes its gap on its own clock.
- `LotteryTicket.a_weight_started_at_zero_is_its_best_value_times_the_share_trained`: A weight started at zero is its best value times the share trained.
- `LotteryTicket.two_starts_of_a_ticket_end_a_shrinking_distance_apart`: Two starts of a ticket end a shrinking distance apart.
- `LotteryTicket.a_ticket_trained_alone_takes_the_path_it_took_inside_the_whole_model`: A ticket trained alone takes the path it took inside the whole model.
- `LotteryTicket.deleting_one_of_two_weights_that_share_a_job_costs_an_eighth_of_one_plus_the_difference_cost`: Deleting one of two weights that share a job costs an eighth of one plus the difference cost ...
- `LotteryTicket.retraining_the_other_weight_wins_back_all_but_the_difference_cost`: Retraining the other weight wins back all but the difference cost.
- `LotteryTicket.the_feature_of_the_outer_weight_is_the_inner_weight_times_the_input`: The feature of the outer weight is the inner weight times the input.
- `LotteryTicket.deleting_the_inner_weight_leaves_the_outer_weight_no_feature`: Deleting the inner weight leaves the outer weight no feature.
- `LotteryTicket.rescaling_a_unit_changes_no_output`: Rescaling a unit changes no output.
- `LotteryTicket.rescaling_a_unit_makes_its_inner_weight_as_small_as_you_like`: Rescaling a unit makes its inner weight as small as you like.
- `LotteryTicket.the_cheapest_weights_make_the_cheapest_ticket_of_their_size`: The cheapest weights make the cheapest ticket of their size, for orthogonal features.

#### [Overlap.lean](../../book/connection-to-generalisation-and-robustness/lottery-ticket/Overlap.lean): # Deleting one weight when the features overlap

- `LotteryTicket.deleting_one_weight_and_retraining_costs_its_square_over_twice_the_inverse_entry`: The cost of deleting one weight when features overlap is `w² / (2 × (H⁻¹)_qq)`: it is the least ...
- `LotteryTicket.a_diagonal_entry_times_the_same_entry_of_the_inverse_is_at_least_one`: `H_qq × (H⁻¹)_qq ≥ 1`: retraining never makes deleting a weight cost more than deleting it and ...
- `LotteryTicket.with_equal_strengths_training_from_zero_keeps_the_order_of_the_weights`: With equal strengths the order of the weights is kept through training from zero.

### connection-to-generalisation-and-robustness/pruning-and-forgetting

#### [DiagonalPenalty.lean](../../book/connection-to-generalisation-and-robustness/pruning-and-forgetting/DiagonalPenalty.lean): How much of the curvature the diagonal penalty keeps.

- `DiagonalPenalty.the_mean_of_the_full_curvature_over_all_signs_is_the_diagonal_curvature`: The mean of the full curvature over all signs is the diagonal curvature. (ch 46)
- `DiagonalPenalty.the_full_curvature_is_at_most_the_count_times_the_diagonal_curvature`: The full curvature is at most the number of parts times the diagonal curvature. (ch 46)
- `DiagonalPenalty.with_nearly_orthogonal_features_the_diagonal_curvature_is_nearly_the_full_one`: With nearly orthogonal features the diagonal curvature is nearly the full one. (ch 46)

#### [Forgetting.lean](../../book/connection-to-generalisation-and-robustness/pruning-and-forgetting/Forgetting.lean): Catastrophic forgetting: what a new task costs an old one.

- `forgetting_goes_through_the_cross_kernel`: Forgetting goes through the cross kernel. (ch 10, 46)
- `forgetting_along_one_direction`: Forgetting along one direction. (ch 46)
- `separate_features_forget_nothing`: Separate features, nothing forgotten. (ch 46)
- `forgetting_is_at_most_predict_size_times_distance`: Moving the weights changes the old errors by at most `‖predict‖` times the distance moved. (ch 46)
- `forgetting_is_at_most_predict_size_times_travel`: A ceiling on forgetting. (ch 46)
- `steps_projected_off_the_old_features_forget_nothing`: Steps projected off the old features forget nothing, for any steps and any number of them. (ch 46)

#### [ForgettingRemedies.lean](../../book/connection-to-generalisation-and-robustness/pruning-and-forgetting/ForgettingRemedies.lean): Catastrophic forgetting: the three remedies, and what more parameters do.

- `ForgettingRemedies.a_move_the_old_features_cannot_see_forgets_nothing`: A move the old features cannot see forgets nothing. (ch 46)
- `ForgettingRemedies.a_replay_step_pulls_the_old_errors_back`: A replay step pulls the old errors back. (ch 46)
- `ForgettingRemedies.the_old_loss_is_its_lowest_value_plus_a_penalty_on_the_move`: The old loss is its lowest value plus a penalty on the move. (ch 46)
- `ForgettingRemedies.the_slope_of_the_penalty_is_the_slope_of_the_old_loss`: The slope of the penalty is the slope of the old loss. (ch 46)
- `ForgettingRemedies.fitting_one_new_input_changes_an_old_output_by_the_similarity_ratio`: Fitting one new input changes an old output by the similarity ratio. (ch 46)
- `ForgettingRemedies.no_move_that_fits_the_new_input_is_shorter`: No move that fits the new input is shorter. (ch 46)
- `ForgettingRemedies.inputs_at_right_angles_forget_nothing`: Inputs at right angles forget nothing. (ch 46)

#### [Moves.lean](../../book/connection-to-generalisation-and-robustness/pruning-and-forgetting/Moves.lean): # How far the weights move

- `WeightMoves.a_linear_model_has_orthonormal_directions_of_strength_at_most_its_squared_size`: The directions of a linear model.
- `WeightMoves.the_part_of_the_error_along_a_direction_shrinks_by_its_own_factor`: Each direction runs on its own.
- `WeightMoves.gradient_descent_is_never_farther_from_the_start_than_any_fit_is`: The weights are never farther from the start than any fit is, after any number of steps of gradient ...
- `WeightMoves.gradient_descent_never_moves_farther_than_the_travel_when_a_fit_exists`: The weights never move farther than the travel when a fit exists. (ch 46)
- `WeightMoves.the_weights_after_steps_on_one_input_have_moved_along_its_features`: Where `step_count` steps on one input leave the weights.
- `WeightMoves.training_on_one_new_input_moves_the_weights_by_error_over_squared_length_times_features`: One new input moves the weights by `(error / |features|²) × features`, in the limit of gradient ... (ch 46)

### connection-to-generalisation-and-robustness/stubborn-and-steadfast

#### [SteadfastOpened.lean](../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/SteadfastOpened.lean): Steadfastness, opened up.

- `error_at_a_point_unlike_all_others_is_multiplied_by_one_minus_rate_times_steadfastness`: A point that looks like no other point runs on its own clock.
- `among_points_unlike_all_others_the_steadier_point_is_learned_no_sooner`: Among points that look like no other, the steadier one is learned no sooner.
- `a_steadier_point_with_a_twin_is_learned_faster_than_a_lone_point`: The two orders of points can disagree.
- `influence_of_a_points_own_label_is_at_most_steadfastness_over_itself_plus_penalty`: A steadier point has a lower ceiling on the influence of its own label.
- `average_over_the_uniform_law_is_half_the_integral`: The average over the uniform law is half the integral over `[-1, 1]`.
- `average_square_of_a_wave_with_a_uniform_phase_is_one_half`: The average square of a wave with a uniform phase is one half, whatever the rest of the argument ...
- `relu_feature_law_is_unchanged_by_turning_both_signs`: Turning the signs of the weight and the bias round keeps the law.
- `average_square_of_the_input_of_a_random_relu_feature`: The squared input of a random ReLU feature has a finite average, and it is `input² + 1/3`.
- `average_square_of_a_random_relu_feature_is_input_squared_plus_a_third_over_two`: The average square of a random ReLU feature is `(input² + 1/3) / 2`.
- `average_squared_relu_feature_tends_to_input_squared_plus_a_third_over_two`: For random ReLU features `K[i, i] / features` tends to `(input² + 1/3) / 2` as the features are ...

#### [Steadfastness.lean](../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/Steadfastness.lean): Stubbornness and steadfastness: the two orders of the preliminaries, as

- `outputs_along_a_pattern_move_at_most_root_strength_times_distance`: The outputs along a pattern move by at most root strength times the distance. (ch 46)
- `some_weight_change_moves_a_pattern_by_root_strength_times_its_length`: The bound is reached. (ch 46)
- `strength_of_an_eigen_pattern_is_its_eigenvalue`: The strength of an eigen-pattern is its eigenvalue.
- `more_stubborn_pattern_is_moved_less_by_every_weight_change_budget`: For patterns the steadfastness order is the stubbornness order.
- `output_at_a_point_moves_at_most_root_steadfastness_times_distance`: The output at a point moves by at most root steadfastness times the distance. (ch 46)
- `point_steadfastness_is_the_strength_of_the_points_own_pattern`: A point's steadfastness is the strength of the point's own pattern.
- `adding_features_never_makes_a_point_more_steadfast`: Adding features never makes a point more steadfast.
- `order_of_two_points_is_kept_while_the_added_features_differ_by_less_than_the_gap`: The order of two points is kept while the added features differ by less than the gap.
- `points_with_different_limits_keep_their_order_from_some_size_on`: Points with different limits keep their order from some size on.
- `set_of_most_steadfast_points_settles_when_the_limits_separate_it`: The set of the most steadfast points settles when the limits separate it.
- `sine_and_cosine_pairs_make_every_point_equally_steadfast`: Sine and cosine pairs make every point equally steadfast. (ch 62)
- `doubling_the_features_leaves_a_correlation_of_one_over_root_two`: Doubling the features leaves a correlation of one over root two.
- `kernel_of_the_egg_carton_is_the_product_of_the_two_kernels`: The kernel of the egg carton is the product of the two kernels.
- `steadfastness_of_an_egg_carton_point_is_the_product_of_its_two_coordinates`: The steadfastness of an egg carton point is the product of its two coordinates' numbers.
- `egg_carton_point_steadier_in_both_coordinates_is_steadier`: An egg carton point that is steadier in both coordinates is steadier.
- `product_of_two_eigen_patterns_is_an_eigen_pattern_of_the_egg_carton`: The product of two eigen-patterns is an eigen-pattern of the egg carton, and the strengths multiply.
- `strength_of_a_product_pattern_on_the_egg_carton_is_the_product_of_the_two_strengths`: The strength of a product pattern on the egg carton is the product of the two strengths.
- `egg_carton_sine_and_cosine_products_make_every_point_equally_steadfast`: Sine and cosine products make every point of the egg carton equally steadfast.
- `tent_wave_pair_adds_to_between_a_half_and_one`: A pair of tent waves does not tie the points: its squares add to between a half and one.
- `tent_wave_egg_carton_products_add_to_between_a_quarter_and_one`: For tent waves the four products of one frequency pair add to between a quarter and one.

### connection-to-generalisation-and-robustness/the-dimpled-manifold

#### [Dimple.lean](../../book/connection-to-generalisation-and-robustness/the-dimpled-manifold/Dimple.lean): The dimpled manifold, in the squiggly line picture.

- `dimpled_model_on_the_manifold_equals_profile`: On the manifold, the dimpled function is `profile`.
- `loss_on_the_manifold_does_not_see_the_dimple_slope`: Training cannot see the slope off the manifold. (ch 47)
- `dimple_does_not_move_along_the_manifold`: The adversarial step does not move along the manifold. (ch 47)
- `any_label_is_one_step_off_the_manifold`: Any label is one step off the manifold. (ch 47)
- `length_of_dimple_step_equals_error_over_slope`: The length of the adversarial step is the error divided by the slope. (ch 47)
- `dimpled_model_slope_is_at_most_profile_slope_plus_dimple_slope`: A dimpled function is `(profile_slope_limit + dimple_slope)`-Lipschitz when `profile` is ... (ch 47)
- `nearest_distance_of_dimpled_model_is_between_two_bounds`: The adversarial distance is the error over the slope. (ch 47)

### connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards

#### [HeatBackwards.lean](../../book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/HeatBackwards.lean): A denoiser that runs heat backwards.

- `heat_after_a_squeeze_is_a_squeeze_after_heat_for_the_squeeze_squared_times_as_long`: Squeeze, then heat.
- `heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave`: Heat backwards on one wave.
- `two_curves_within_one_after_heat_can_be_any_distance_apart_before_it`: Nothing with a slope limit undoes heat.
- `noise_on_the_points_fades_every_wave_measured_on_them`: Noise on the points is heat on what you measure.
- `bell_sum_is_greater_than_zero`: The bell sum is greater than zero.
- `one_bell_has_the_slope_of_the_bell_times_the_offset_over_noise_squared`: The slope of one bell: the bell times the offset of its centre from the input, over the noise ...
- `ideal_denoiser_on_the_line_is_a_ratio_of_two_sums`: On the line the ideal denoiser is a ratio of two sums: the examples summed with their bells, over ...
- `log_of_the_bell_sum_has_the_slope_of_the_pull_of_the_ideal_denoiser_over_noise_squared`: Tweedie's formula, as a slope.
- `ideal_denoiser_is_the_input_plus_noise_squared_times_the_slope_of_the_log_density`: Tweedie's formula.
- `ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared`: The slope of the ideal denoiser is the spread over the noise squared.
- `error_no_denoiser_removes_is_noise_squared_times_the_slope_of_the_ideal_denoiser`: The error that no denoiser removes is the noise squared times the slope of the ideal denoiser.
- `ideal_denoiser_on_the_line_keeps_the_order_of_its_inputs`: The ideal denoiser keeps the order of its inputs.
- `ideal_denoiser_slope_is_at_most_half_the_width_over_the_noise_squared`: A ceiling on the slope.
- `two_examples_reach_that_slope_at_the_point_half_way`: Two examples reach the ceiling.
- `ideal_denoiser_of_two_examples_is_a_tanh`: Two examples: the ideal denoiser is a tanh.
- `lowering_the_noise_squeezes_the_denoiser_of_two_examples_by_the_factor_squared`: Lowering the noise squeezes the denoiser.
- `lowering_the_noise_divides_the_smallest_move_of_the_denoiser_of_two_examples`: Lowering the noise divides the smallest move.
- `tanh_is_one_minus_two_over_exp_of_twice_plus_one`: The tanh written with one exponential: `1 - 2 / (exp(2 * input) + 1)`.
- `tanh_of_a_larger_input_is_larger`: The tanh rises strictly: a larger input gives a larger value.
- `least_error_of_two_examples_is_half_gap_squared_minus_the_output_squared`: The least error of two examples.
- `less_noise_means_a_lower_least_error_for_two_examples_away_from_the_point_half_way`: The error is not flat in the noise.
- `scaling_the_examples_the_input_and_the_noise_scales_the_ideal_denoiser`: Only the ratio of the gaps to the noise counts.
- `ideal_denoiser_at_low_noise_returns_the_nearest_example`: At low noise the ideal denoiser copies the data set.
- `a_model_with_a_slope_limit_misses_a_steeper_target_by_half_the_shortfall`: A model with a slope limit misses a steeper target.
- `a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples`: The slope tax of denoising.
- `a_shift_of_the_input_in_proportion_to_the_noise_squared_fits_any_target_between_two_examples`: A shift of the input in proportion to the noise squared fits any target between two examples.

#### [LinearDenoiser.lean](../../book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/LinearDenoiser.lean): A denoiser you can train on paper: one gain per direction.

- `LinearDenoiser.the_loss_of_a_linear_denoiser_is_a_parabola_in_its_gain`: The loss of a linear denoiser is a parabola in its gain.
- `LinearDenoiser.the_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap`: The loss is its lowest value plus the curvature times the squared gap.
- `LinearDenoiser.the_best_gain_is_at_least_zero_and_below_one`: The best gain is at least zero and below one.
- `LinearDenoiser.before_training_the_loss_is_the_same_at_every_noise_level_and_after_it_rises_with_the_noise`: Before training the loss is the same at every noise level, and after it rises with the noise.
- `LinearDenoiser.a_step_of_gradient_descent_multiplies_the_gap_by_one_minus_the_step_times_the_sharpness`: A step of gradient descent multiplies the gap by one minus the step times the sharpness.
- `LinearDenoiser.after_many_steps_the_gap_is_the_factor_to_the_power_of_the_steps`: After many steps the gap is the factor to the power of the steps.
- `LinearDenoiser.the_gain_converges_exactly_when_the_step_times_the_sharpness_is_under_two`: The gain converges exactly when the step times the sharpness is under two.
- `LinearDenoiser.more_noise_starts_nearer_and_shrinks_the_gap_faster`: More noise starts nearer and shrinks the gap faster.
- `LinearDenoiser.the_direction_with_more_spread_is_learned_first`: The direction with more spread is learned first.
- `LinearDenoiser.noise_makes_the_clocks_of_two_directions_more_alike`: Noise makes the clocks of two directions more alike.
- `LinearDenoiser.weight_decay_is_more_noise`: Weight decay is more noise.
- `LinearDenoiser.pruning_a_direction_costs_its_best_gain_times_its_spread`: Pruning a direction costs its best gain times its spread.
- `LinearDenoiser.one_gain_for_two_noise_levels_is_trained_at_the_mean_squared_noise`: One gain for two noise levels is trained at the mean squared noise.
- `LinearDenoiser.moving_the_gain_to_another_noise_level_costs_the_curvature_times_the_squared_move`: Moving the gain to another noise level costs the curvature times the squared move.
- `LinearDenoiser.with_a_skip_the_trip_is_the_noise_share`: With a skip the trip is the noise share.
- `LinearDenoiser.less_noise_is_flatter_and_farther`: Less noise is flatter and farther.
- `LinearDenoiser.a_rescaled_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps`: A rescaled weight with its step divided by the scale squared takes the same steps.
- `LinearDenoiser.a_gain_fitted_on_a_sample_costs_at_most_the_squared_error_of_its_spread_over_the_curvature`: A gain fitted on a sample costs at most the squared error of its spread over the curvature.
- `LinearDenoiser.a_stack_of_linear_layers_is_one_gain`: A stack of linear layers is one gain.
- `LinearDenoiser.a_bell_with_noise_added_is_a_wider_bell`: A bell with noise added is a wider bell.
- `LinearDenoiser.for_a_bell_the_ideal_denoiser_is_the_linear_denoiser_with_the_best_gain`: For a bell the ideal denoiser is the linear denoiser with the best gain.

#### [MatrixDenoiser.lean](../../book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/MatrixDenoiser.lean): The loss of a matrix denoiser is the sum of the losses of its directions.

- `LinearDenoiser.the_loss_of_a_matrix_denoiser_is_a_sum_over_its_entries`: The loss of a matrix denoiser is a sum over its entries.
- `LinearDenoiser.the_loss_of_a_diagonal_denoiser_is_the_sum_of_the_losses_of_its_directions`: The loss of a diagonal denoiser is the sum of the losses of its directions.
- `LinearDenoiser.entries_off_the_diagonal_only_add_loss`: Entries off the diagonal only add loss.

#### [SeveralDimensions.lean](../../book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/SeveralDimensions.lean): The denoiser that runs heat backwards, in several dimensions, and the density

- `ideal_denoiser_in_any_number_of_dimensions_has_the_slope_of_the_weighted_covariance_over_noise_squared`: The slope of the ideal denoiser in several dimensions.
- `the_ideal_denoiser_in_any_number_of_dimensions_is_one_hidden_softmax_layer`: One hidden softmax layer is enough, in every number of dimensions.
- `the_average_over_noisy_points_is_the_integral_against_the_heated_density`: The density of the noisy points.
- `heating_one_bell_gives_the_wider_bell`: Heating one bell adds the variances: completing the square.
- `heating_the_density_of_the_noisy_points_gives_the_density_at_more_noise`: Heating the density.
- `tweedies_formula_holds_for_the_heated_density_of_the_training_points`: Tweedie's formula, stated for heat.

### connection-to-heat-and-smoothing/a-wave-in-two-valleys

#### [FalseVacuum.lean](../../book/connection-to-heat-and-smoothing/a-wave-in-two-valleys/FalseVacuum.lean): The false vacuum picture: a wave in a landscape with two valleys.

- `FalseVacuum.the_wave_in_a_flat_valley_obeys_the_squiggly_line_theorem`: The wave in a flat valley obeys the squiggly line theorem.
- `FalseVacuum.in_a_flat_valley_the_wave_is_a_sine`: In a flat valley the wave is a sine.
- `FalseVacuum.a_deeper_valley_makes_a_squigglier_wave`: A deeper valley makes a squigglier wave.
- `FalseVacuum.the_steepest_slope_of_the_wave_is_amplitude_times_frequency`: The steepest slope of the wave is amplitude times frequency.
- `FalseVacuum.under_a_flat_hump_the_wave_is_two_exponentials`: Under a flat hump the wave is two exponentials.
- `FalseVacuum.under_a_flat_hump_the_wave_crosses_zero_at_most_once`: Under a flat hump the wave crosses zero at most once.
- `FalseVacuum.through_a_flat_hump_the_wave_shrinks_by_the_exponential_of_rate_times_width`: Through a flat hump the wave shrinks by the exponential of rate times width.
- `FalseVacuum.a_taller_hump_has_a_faster_decay`: A taller hump has a faster decay.
- `FalseVacuum.more_trial_waves_never_raise_the_lowest_energy`: More trial waves never raise the lowest energy.
- `FalseVacuum.the_resting_place_of_noisy_descent_is_a_wave_at_zero_energy`: The resting place of noisy descent is a wave at zero energy.

#### [SturmCount.lean](../../book/connection-to-heat-and-smoothing/a-wave-in-two-valleys/SturmCount.lean): The wave in a smooth landscape: how many zeros it has, and how far apart they are.

- `FalseVacuum.right_derivative_of_wall_derivative`: (no doc comment)
- `FalseVacuum.sin_sq_moves_slower_than_its_argument`: (no doc comment)
- `FalseVacuum.angle_is_continuous`: (no doc comment)
- `FalseVacuum.angle_comparison`: If one bending is at most the other plus `δ`, its angle stays at most a little ahead.
- `FalseVacuum.angle_crosses_a_multiple_of_pi_only_upwards`: The angle reaches a multiple of `π` once: before it is below, after it is above.
- `FalseVacuum.angle_counts_the_zeros`: The zeros of the angle's sine between the walls are counted by the angle at the far wall.
- `FalseVacuum.wave_is_zero_where_the_angle_says`: The wave and the angle belong together: they are zero at the same places.
- `FalseVacuum.there_is_an_angle`: Every continuous bending has an angle between the walls.
- `FalseVacuum.there_is_a_wave_with_this_angle`: A wave built from the angle, so that an angle that arrives at a multiple of `π` is an energy.
- `FalseVacuum.a_wave_between_two_walls_has_as_many_zeros_as_there_are_energies_below_it`: The oscillation theorem of Sturm.
- `FalseVacuum.the_wave_number_n_between_two_walls_has_n_zeros`: The `n`-th wave, counted from 0, has `n` zeros.
- `FalseVacuum.neighbouring_zeros_are_half_a_wave_apart_in_a_smooth_landscape`: In a smooth landscape two neighbouring zeros are half a wave apart, with the frequency somewhere ...

### connection-to-heat-and-smoothing/heat

#### [HeatEquation.lean](../../book/connection-to-heat-and-smoothing/heat/HeatEquation.lean): Heat and the squiggly line: what an average against a bell curve does to a

- `average_sine_under_a_bell_curve_is_zero`: A sine under a bell curve averages to zero: the bell curve is even and the sine is odd.
- `heat_keeps_a_wave_a_wave`: Heat keeps a wave a wave. (ch 53)
- `heated_wave_has_slope_fading_with_frequency`: A heated wave has slope `|amplitude| * |frequency| * fade`. (ch 53)
- `fading_slope_of_a_wave_is_at_most_one_over_root_two_e_time`: The fade of a wave is at most one over the root of two e times time.
- `heated_wave_has_slope_at_most_one_over_root_two_e_time`: After time `time`, a wave has slope at most `1 / sqrt(2 * e * time)` times its amplitude, whatever ... (ch 53)
- `fading_slope_reaches_one_over_root_two_e_time`: The bound is reached. (ch 53)
- `two_shifted_copies_differ_by_at_most_shift_times_two_peaks`: Two copies of a bump, one moved by `shift`, differ by at most twice `shift * peak` in area.
- `two_shifted_heat_bells_differ_by_at_most_shift_over_root_pi_time`: Two bells of variance `2 * time`, one moved by `shift`, differ in area by at most ...
- `heated_curve_is_bounded_by_the_same_bound`: Heat does not make a curve larger. (ch 53)
- `heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time`: After time `time`, a curve bounded by `bound` has slope at most `bound / sqrt(π * time)`. (ch 53)
- `average_distance_under_a_bell_curve_is_twice_variance_times_peak`: The average distance under a bell curve is twice the variance times its peak.
- `average_distance_under_the_heat_bell_is_root_four_time_over_pi`: The average distance under the heat bell is `sqrt(4 * time / π)`. (ch 53)
- `curve_with_a_slope_limit_has_a_finite_average`: A curve with a slope limit has a finite average under any bell curve: it grows at most linearly ...
- `heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root`: Heat moves a curve of slope at most `slope_limit` by at most `slope_limit * sqrt(4 * time / π)`. (ch 53)
- `heat_keeps_a_slope_limit`: Heat does not steepen a curve. (ch 53)
- `heat_moves_the_cone_by_exactly_that_much`: The bound is reached. (ch 53)

#### [HeatExact.lean](../../book/connection-to-heat-and-smoothing/heat/HeatExact.lean): Heat, exactly: answers to questions that the page on heat had left open.

- `faded_turned_sine_minus_sine_squared_is_at_most_a_number_free_of_the_angle`: A faded sine that is turned by an angle, less the sine itself, is a wave in the angle.
- `heated_wave_is_within_its_worst_error`: A heated wave is within its worst error. (ch 53)
- `heated_wave_reaches_its_worst_error`: The worst error is reached. (ch 53)
- `wave_worst_error_is_at_least_the_amplitude_times_the_sine_of_the_turn`: The worst error is never below the amplitude times the sine of the turn. (ch 53)
- `wave_worst_error_is_smallest_where_the_fade_is_the_cosine_of_the_turn`: One wave has a best time. (ch 53)
- `best_time_of_a_wave_is_about_half_the_tolerance_squared`: The best time of one wave is about half the tolerance squared. (ch 53)
- `wave_worst_error_without_heat_is_twice_the_amplitude_times_the_sine_of_half_the_turn`: Without heat the worst error of a wave is `2 * |amplitude| * |sin(turn / 2)|`. (ch 53)
- `wave_worst_error_is_at_least_the_amplitude_when_the_turn_is_a_quarter_or_more`: With a tolerance of a quarter wavelength or more, flattening is best. (ch 53)
- `heated_wave_is_within_the_amplitude_times_one_plus_the_fade`: A heated wave is never farther than `|amplitude| * (1 + fade)` from a label. (ch 53)
- `heated_wave_reaches_the_amplitude_times_one_plus_the_fade_when_the_tolerance_is_long`: With a tolerance of half a wavelength or more, that is reached. (ch 53)
- `two_wave_bound_is_smallest_at_a_time_with_a_formula`: The best time of the two-part bound of two waves. (ch 53)
- `two_waves_of_the_example_are_best_at_log_800_over_24_75`: The example of the page. (ch 53)
- `capped_distance_has_a_finite_average`: The distance `slope_limit * |shift|`, cut off at `2 * bound`, has a finite average under any bell ...
- `heat_moves_a_bounded_curve_with_a_slope_limit_by_at_most_the_average_capped_distance`: Heat moves a curve with a bound and a slope limit by at most the average capped distance. (ch 53)
- `heat_moves_the_clipped_cone_by_exactly_that_much`: The bound is reached. (ch 53)
- `average_capped_distance_is_at_most_the_old_error_bound`: The new bound is never above the old one. (ch 53)
- `heat_keeps_a_summable_series_of_waves_a_series_of_faded_waves`: Heat keeps a series of waves a series of faded waves. (ch 53)
- `heated_series_of_waves_has_a_slope_limit`: The heated series has a slope limit. (ch 53)
- `noise_charge_at_the_tip_of_a_cone_is_one_minus_two_over_pi_of_the_ceiling`: At the tip of a cone the charge of noise is `1 - 2 / π` of the ceiling. (ch 53)

#### [HeatFourClaims.lean](../../book/connection-to-heat-and-smoothing/heat/HeatFourClaims.lean): The four claims of the squiggly line theorem, after heat.

- `heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude`: Heat keeps a random-phase sine a random-phase sine. (ch 53)
- `draws_of_the_heated_random_phase_sine_are_the_heated_draws`: The definition above is the right one: each of its draws is a draw of the sine, heated. (ch 53)
- `random_phase_sine_stays_in_its_band`: A random-phase sine never leaves its band.
- `size_of_the_faded_amplitude`: The size of the faded amplitude.
- `heated_sine_is_within_half_a_wave_of_a_label_in_its_faded_band`: A heated sine is within half a wave of every label in its faded band. (ch 53)
- `nearest_distance_to_a_bounded_curve_is_at_least_the_label_size_minus_the_bound`: A curve that stays within a bound is far from a label outside it. (ch 53)
- `nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size`: The nearest distance to a heated sine is the size of the label, give or take the faded amplitude. (ch 53)
- `at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sine_goes_to_the_label_size`: At a fixed heat time the distance does not vanish. (ch 53)
- `average_loss_of_a_heated_sine_is_the_same_wherever_the_fade_is_the_same`: The average loss of a heated sine depends on the fade alone. (ch 53)
- `circle_sine_is_continuous`: The sine on the circle is continuous.
- `circle_cosine_is_continuous`: The cosine on the circle is continuous.
- `circle_sine_half_a_turn_on`: Half a turn on, the sine is its own negative.
- `circle_sine_a_quarter_turn_on`: A quarter turn on, the sine is the cosine.
- `circle_cosine_squared_plus_sine_squared_is_one`: Pythagoras on the circle.
- `circle_sine_is_integrable`: The sine has an average over the circle.
- `circle_sine_squared_is_integrable`: The squared sine has an average over the circle.
- `circle_cosine_squared_is_integrable`: The squared cosine has an average over the circle.
- `average_sine_round_the_circle_is_zero`: The sine averages to zero round the circle: half a turn on, it is its own negative, and a uniform ...
- `average_squared_sine_round_the_circle_is_a_half`: The squared sine averages to a half round the circle: a quarter turn on it is the squared cosine ...
- `average_squared_miss_of_a_random_phase_sine_is_the_label_squared_plus_half_the_amplitude_squared`: The average squared miss of a random-phase sine.
- `average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared`: The average squared miss of a heated sine. (ch 53)
- `more_heat_lowers_the_average_squared_miss_of_a_random_phase_sine`: More heat, lower loss. (ch 53)
- `a_small_warp_fits_a_heated_sine_to_any_target_in_its_faded_band`: A small warp fits a heated sine to any target in its faded band. (ch 53)
- `no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band`: No warp fits a heated sine to a target that leaves its faded band. (ch 53)
- `heat_in_proportion_to_the_wavelength_squared_turns_every_sine_into_the_sine_of_one_smaller_amplitude`: Heat in proportion. (ch 53)
- `squiggly_line_theorem_after_heat_in_proportion_to_the_wavelength_squared`: The squiggly line theorem, after heat in proportion. (ch 53)

#### [HeatRamp.lean](../../book/connection-to-heat-and-smoothing/heat/HeatRamp.lean): The steepest heated curve of the class, and the average capped distance in

- `bell_is_the_exponential`: (no doc comment)
- `bell_is_continuous`: (no doc comment)
- `bell_is_even`: (no doc comment)
- `bell_has_this_slope`: The slope of the bell is `-shift / variance` times the bell.
- `bell_goes_to_zero`: (no doc comment)
- `bell_is_integrable`: (no doc comment)
- `shift_times_bell_is_integrable`: `shift * bell` is integrable.
- `bell_from_zero_is_half_the_error_function`: The weight of the bell from 0 to `c` is half the error function.
- `error_function_is_continuous`: (no doc comment)
- `integral_over_the_line_folds_in_half`: The integral over the line is the integral over the positive half of the value at `r` plus the ...
- `capped_rise_is_integrable`: (no doc comment)
- `capped_rise_against_the_weight`: The integral of the capped rise against the weight of the bell is the slope limit times the weight ...
- `average_slope_under_the_bell_is_at_most`: The average slope under the bell is at most the slope limit times the weight of the bell on the ...
- `heated_curve_has_slope_at_most_slope_limit_times_erf`: The heated slope of the class. (ch 53)
- `no_smaller_slope_limit_holds_for_the_heated_ramp`: The ramp reaches it. (ch 53)
- `average_capped_distance_has_a_closed_form`: The average capped distance in closed form. (ch 53)

#### [HeatSandwich.lean](../../book/connection-to-heat-and-smoothing/heat/HeatSandwich.lean): The toasted sandwich (the sandwich after heat), the best time, and noise on the input as heat.

- `slope_after_heat_is_at_least_zero`: The slope limit after heat is not negative.
- `error_after_heat_is_at_least_zero`: The vertical error bound after heat is not negative.
- `toasted_sandwich`: The toasted sandwich: the sandwich after heat. (ch 53)
- `uncapped_slope_times_uncapped_error_is_free_of_time`: The two roots of time cancel.
- `slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi`: The product of the two bounds is at most `2 * bound * slope_limit / π`, at every time. (ch 53)
- `slope_after_heat_is_the_bound_form_exactly_from_the_first_time`: The slope bound is its second argument exactly from the time `bound² / (π * slope_limit²)` on.
- `error_after_heat_is_the_slope_form_exactly_until_the_last_time`: The error bound is its first argument exactly up to the time `π * bound² / slope_limit²`.
- `slope_times_error_after_heat_is_the_ceiling_exactly_between_two_times`: The product of the two bounds equals `2 * bound * slope_limit / π` exactly between two times. (ch 53)
- `heated_wave_is_within_the_two_part_bound`: The two-part bound holds. (ch 53)
- `wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade`: The two-part bound, written as `|amplitude|` plus a multiple of the fade ...
- `wave_bound_has_the_slope_in_time`: The slope of the two-part bound in time.
- `wave_bound_rises_when_the_tolerance_is_short`: A short tolerance keeps the wave: the bound only rises. (ch 53)
- `wave_bound_falls_when_the_tolerance_is_long`: A long tolerance flattens the wave: the bound only falls, and never reaches its limit. (ch 53)
- `wave_bound_is_flat_when_the_tolerance_is_the_wavelength_over_two_pi`: At the dividing frequency the bound does not move.
- `wave_bound_has_no_best_time_after_zero`: One wave has no best time in between. (ch 53)
- `uncapped_class_bound_is_at_least_its_floor`: Without the minima the bound has a floor, at every time. (ch 53)
- `uncapped_class_bound_reaches_its_floor_at_the_balance_time`: The floor is reached, at the balance time. (ch 53)
- `class_bound_is_never_below_the_better_end`: The robust bound for the class is never below the better end. (ch 53)
- `class_bound_tends_to_do_nothing_as_time_goes_to_zero`: The first end: as time goes to zero the robust bound tends to `tolerance * slope_limit`. (ch 53)
- `class_bound_tends_to_flatten_as_time_goes_to_infinity`: The second end: as time goes to infinity the robust bound tends to `2 * bound`. (ch 53)
- `heated_sum_of_waves_is_within_the_sum_of_the_bounds`: Heat of a sum of waves is within the sum of the two-part bounds. (ch 53)
- `wave_sum_bound_has_the_summed_slope_in_time`: The bound of a sum of waves changes at the summed slope.
- `wave_sum_bound_slope_is_continuous`: The summed slope of the bound of a sum of waves is continuous in time.
- `curve_with_a_negative_slope_at_the_start_is_lower_soon_after`: A curve that has a negative slope at its start falls soon after it.
- `curve_with_a_positive_slope_at_the_end_is_lower_soon_before`: A curve that has a positive slope at its end is lower soon before it.
- `wave_sum_bound_has_a_best_time_in_the_middle`: The bound of a sum of waves has a best time in the middle.
- `wave_sum_bound_slope_is_positive_late`: Late in time, a wave with a short tolerance makes the bound of the sum rise.
- `wave_sum_has_a_best_time_in_the_middle_when_it_falls_first`: A sum of waves that falls at first and has a wave with a short tolerance has a best time in the ... (ch 53)
- `average_square_under_a_bell_curve_is_the_variance`: The average of the square of the noise is the variance of the bell curve.
- `average_squared_error_is_squared_error_of_the_average_plus_variance`: The squared error under noise is the squared error of the average plus the variance.
- `curve_with_a_slope_limit_is_square_integrable_under_a_bell_curve`: A curve with a slope limit has a finite second moment under any bell curve of mean zero: it grows ...
- `input_noise_is_heat_plus_a_variance_charge`: Noise on the input is heat, plus a charge. (ch 53)
- `noise_charge_is_at_most_slope_limit_squared_times_spread_squared`: The charge of noise on a curve of slope limit `slope_limit`. (ch 53)
- `input_noise_is_heat_plus_a_charge_for_a_curve_with_a_slope_limit`: Noise on the input is heat, plus a charge of at most slope squared times spread squared. (ch 53)
- `noisy_loss_is_at_least_the_loss_of_the_heated_curve`: Under any convex loss the noisy loss is at least the loss of the heated curve. (ch 53)
- `heat_leaves_a_line_unchanged`: Heat leaves a line unchanged. (ch 53)
- `noise_charge_of_a_line_is_slope_squared_times_spread_squared`: The charge of noise on a line is `slope² * noise_spread²`.
- `input_noise_on_a_line_costs_slope_squared_times_spread_squared`: For a line, noise on the input is exactly the library's charge on slope. (ch 53)
- `two_waves_of_the_example_have_a_best_time_in_the_middle`: The page's example has a best time in the middle.

#### [HeatSeveralInputs.lean](../../book/connection-to-heat-and-smoothing/heat/HeatSeveralInputs.lean): Heat on inputs of any dimension.

- `a_standard_normal_vector_is_a_number_along_a_direction_plus_the_rest_across`: A standard normal vector is a number along a direction plus the rest across. (ch 53)
- `heat_is_heat_along_a_line_averaged_over_the_rest`: Heat in many dimensions is heat along a line, averaged over the rest.
- `bounded_curve_is_integrable_under_the_noise`: (no doc comment)
- `heated_bounded_curve_of_many_inputs_has_slope_at_most_bound_over_root_pi_time`: A bounded curve of many inputs gets a slope limit, and the dimension is not in it. (ch 53)
- `length_of_the_noise_is_square_integrable`: The length of the noise has a finite average.
- `length_of_the_noise_is_integrable`: (no doc comment)
- `mean_square_length_of_the_noise_is_the_dimension`: The mean square length of a standard normal vector is the dimension.
- `average_length_of_the_noise_is_at_most_root_two_time_dimension`: The average length of the noise is at most `sqrt(2 * time * d)`.
- `heat_moves_a_curve_of_many_inputs_by_at_most_the_average_capped_distance`: The exact cost on many inputs.
- `heat_moves_the_clipped_cone_of_many_inputs_by_exactly_that_much`: The cost is reached by the cone cut off at the bound.
- `heat_moves_a_slope_limit_curve_of_many_inputs_by_at_most_slope_limit_times_root`: A curve of slope limit `slope_limit` is moved by at most `slope_limit * sqrt(2 * time * d)`. (ch 53)
- `heat_keeps_a_slope_limit_on_many_inputs`: Heat keeps a slope limit on many inputs.
- `slope_times_error_on_many_inputs_is_at_most_bound_slope_limit_root_two_dimension_over_pi`: The product of the two bounds on many inputs is at most `bound * slope_limit * sqrt(2 * d / π)` ...
- `plane_wave_is_bounded`: (no doc comment)
- `heat_fades_a_plane_wave_by_the_length_of_its_frequency_squared`: Heat fades a wave by the length of its frequency vector squared.
- `heated_plane_wave_is_within_the_one_input_worst_error`: The worst error of a heated plane wave is the one-input formula, with the length of the frequency ...
- `heated_plane_wave_reaches_the_one_input_worst_error`: The formula is reached in the ball, for a frequency vector that is not zero.
- `a_short_shift_fits_a_heated_plane_wave_to_any_value_in_its_faded_band`: A short shift fits a heated plane wave to any value in its faded band. (ch 53)
- `input_noise_on_many_inputs_is_heat_plus_a_charge_at_most_slope_spread_dimension`: Noise on many inputs is heat plus a charge, and the charge is at most `slope_limit² * spread² * d`.

#### [HeatWaveSum.lean](../../book/connection-to-heat-and-smoothing/heat/HeatWaveSum.lean): Heat and sums of waves: the four claims for a curve that is not a sine, and the

- `nearest_distance_to_a_family_of_continuous_curves_is_measurable`: The nearest distance to a family of continuous curves is measurable in the data point and the ...
- `average_nearest_distance_to_a_family_is_within_the_slack_of_the_average_label_size`: If every curve of a family is within `slack` of the size of the label at every data point, then so ...
- `at_a_fixed_heat_time_the_average_nearest_distance_to_a_heated_sine_goes_to_the_average_label_size`: At a fixed heat time the average distance does not vanish. (ch 53)
- `heat_fades_a_sum_of_waves_wave_by_wave`: Heat fades a sum of waves wave by wave. (ch 53)
- `sum_of_waves_is_at_most_the_sum_of_the_sizes`: A sum of waves is never larger than the sum of the sizes.
- `sum_of_waves_is_continuous`: A sum of waves is continuous.
- `nearest_distance_to_a_heated_sum_of_waves_is_within_the_faded_sizes_of_the_label_size`: After heat a data point is at the size of its label, give or take the sum of the faded sizes.
- `at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sum_of_waves_goes_to_the_label_size`: At a fixed heat time the distance to a sum does not vanish. (ch 53)
- `no_warp_fits_a_heated_sum_of_waves_to_a_target_outside_the_sum_of_the_faded_sizes`: No warp fits a target outside the sum of the faded sizes. (ch 53)
- `heat_in_proportion_turns_a_sum_of_waves_into_one_faded_curve_squeezed`: Heat in proportion turns the sum into one faded curve, squeezed. (ch 53)
- `a_sum_of_waves_comes_back_near_any_of_its_values_within_every_window`: A sum of waves comes back near any of its values within every window. (ch 53)
- `the_squeezed_sum_of_waves_comes_near_every_label_in_the_closure_of_its_range`: Vanishes. (ch 53)
- `a_small_warp_fits_the_squeezed_sum_of_waves_to_any_target_inside_its_range`: Warp. (ch 53)
- `average_loss_of_a_sum_of_waves_with_uniform_phases_ignores_the_frequencies`: With a uniform phase for each wave the frequencies are invisible. (ch 53)
- `heated_sum_of_waves_is_within_the_worst_sum_at_the_shift`: The error at one shift is at most the worst sum at that shift.
- `some_angle_makes_the_faded_turned_sine_gap_largest`: There is an angle at which a faded and turned sine, less the sine, is at its largest.
- `heated_sum_of_waves_reaches_the_worst_sum_for_some_phases`: The worst sum is reached.
- `the_worst_error_of_a_sum_of_waves_over_all_phases_is_the_largest_worst_sum`: The true worst error of a sum of waves over all phases. (ch 53)

### connection-to-how-training-works/edge-of-stability

#### [Climb.lean](../../book/connection-to-how-training-works/edge-of-stability/Climb.lean): When does the sharpness climb before it meets the edge?

- `Climb.along_gradient_flow_the_strength_changes_by_twice_the_miss_times_the_curvature_along_the_gradient`: Along gradient flow the strength changes by twice the miss times the curvature of the output along ...
- `Climb.the_strength_of_a_two_layer_linear_network_grows_while_short_of_the_label`: The strength of a linear network with one hidden layer grows while the output is short of the label.
- `Climb.a_saturating_unit_loses_strength_while_short_of_the_label`: A saturating unit loses strength while its output is short of the label.

#### [ComingBack.lean](../../book/connection-to-how-training-works/edge-of-stability/ComingBack.lean): Coming back from past the edge: where a run can land, and a wider model.

- `ComingBack.a_run_that_settles_lands_under_the_edge`: A run that settles lands under the edge.
- `ComingBack.a_run_that_settles_lands_no_sharper_than_its_start_allows`: A run that settles lands no sharper than its start allows.
- `ComingBack.in_two_linear_layers_a_step_scales_the_excess_by_a_square`: In two linear layers a step scales the excess by a square.
- `ComingBack.in_two_linear_layers_the_strength_squared_of_a_fit_is_the_excess_plus_four_label_squared`: In two linear layers the strength of a fit is the excess and the label.
- `ComingBack.in_two_linear_layers_a_swinging_miss_shrinks_the_excess`: In two linear layers a swinging miss shrinks the excess.

#### [ProductModel.lean](../../book/connection-to-how-training-works/edge-of-stability/ProductModel.lean): The edge of stability in the smallest model whose kernel moves.

- `ProductModel.the_miss_after_a_step_is_the_linear_step_minus_a_second_order_term`: The miss after a step is the linear step minus a second-order term.
- `ProductModel.the_strength_after_a_step`: The strength after a step.
- `ProductModel.the_strength_grows_while_the_output_is_short_of_the_label`: The strength grows while the output is short of the label.
- `ProductModel.the_imbalance_after_a_step_is_scaled_by_one_minus_the_squared_step`: The imbalance after a step is scaled by one minus the squared step.
- `ProductModel.a_swinging_miss_shrinks_the_imbalance`: A swinging miss shrinks the imbalance.
- `ProductModel.at_a_fit_the_strength_squared_is_the_imbalance_squared_plus_four_label_squared`: At a fit the strength squared is the imbalance squared plus four times the label squared.
- `ProductModel.the_flattest_fit_is_the_balanced_one`: The flattest fit is the balanced one.
- `ProductModel.with_a_label_of_zero_the_strength_changes_by_the_step_times_the_miss_squared`: With a label of zero the strength changes by the step times the miss squared.
- `ProductModel.with_a_label_of_zero_the_strength_falls_while_the_rate_is_below_four`: With a label of zero the strength falls while the rate is below four.

#### [UnderAndOver.lean](../../book/connection-to-how-training-works/edge-of-stability/UnderAndOver.lean): # Under the momentum edge, and over the edge of the balanced model

- `EdgeLimits.a_sequence_fed_by_a_dying_geometric_term_dies`: A sequence that is `r` times itself plus a term that dies geometrically, with both rates of size at ...
- `EdgeLimits.under_the_momentum_edge_every_state_tends_to_zero`: Under the momentum edge every state tends to zero. (ch 20)
- `EdgeLimits.over_the_edge_the_balanced_step_swaps_two_points`: Over the edge the balanced model swaps two points.

### connection-to-how-training-works/the-largest-step

#### [Warmup.lean](../../book/connection-to-how-training-works/the-largest-step/Warmup.lean)

- `Warmup.warmup_cannot_make_a_final_rate_past_the_edge_stable`: With a fixed sharpness, a warm-up that ends at a rate past the edge still ends in an error that ... (ch 20)
- `Warmup.a_schedule_under_twice_over_the_current_sharpness_never_grows_the_error`: With a sharpness that changes from step to step, the error never grows while each rate times the ... (ch 20)

### connection-to-regularisation-losses-and-games/flat-minima

#### [DeepFloor.lean](../../book/connection-to-regularisation-losses-and-games/flat-minima/DeepFloor.lean): The floor of the sharpness over all scalings of the layers of a deep ReLU

- `DeepFloor.a_layer_passes_positive_scales`: (no doc comment)
- `DeepFloor.a_deep_relu_network_is_homogeneous_in_each_layer`: A deep ReLU network is homogeneous of degree one in each layer.
- `DeepFloor.scaling_the_layers_keeps_the_function_and_divides_each_layers_slope`: Scaling the layers keeps the function and divides each layer's slope by its scale.
- `DeepFloor.the_floor_is_at_most_every_weighted_sum`: (no doc comment)
- `DeepFloor.the_floor_of_the_strength_over_all_scalings_is_the_layer_count_times_the_geometric_mean`: The floor of the strength over all scalings is the layer count times the geometric mean.
- `DeepFloor.the_sum_is_continuous`: (no doc comment)
- `DeepFloor.every_direction_is_under_the_sharpness`: (no doc comment)
- `DeepFloor.every_mixture_of_directions_is_a_floor_for_the_sharpness`: Every mixture of directions is a floor for the sharpness, at every scaling whose product is one.
- `DeepFloor.the_flattest_scaling_reaches_the_floor_of_some_mixture_of_directions`: The flattest scaling reaches the floor of some mixture of directions.

#### [HessianScale.lean](../../book/connection-to-regularisation-losses-and-games/flat-minima/HessianScale.lean): # The Hessian under rescaling, and the least sharpness of a chain of weights

- `HessianScale.a_positive_rescaling_of_each_weight_keeps_the_hessian_scaled_by_the_weights`: A positive rescaling of each weight keeps the Hessian scaled by the weights.
- `HessianScale.at_a_fit_the_curvature_of_the_loss_along_a_direction_is_the_squared_output_slope`: The second derivative of the loss of a chain along a line, at a fit, is the square of the slope of ...
- `HessianScale.the_sharpness_of_a_fit_of_a_chain_is_the_sum_of_the_squared_slopes`: The sharpness of a fit of a chain is the sum of the squared slopes: it is the largest curvature of ...
- `HessianScale.the_least_sharpness_of_a_fit_of_weights_in_a_row_is_reached_when_they_are_equal_in_size`: The least sharpness of a fit of `L` weights in a row, reached when the weights are equal in size.

#### [LayerRescaling.lean](../../book/connection-to-regularisation-losses-and-games/flat-minima/LayerRescaling.lean): Flat minima when one layer is scaled up and the next is scaled down.

- `LayerRescaling.a_relu_passes_a_positive_scale_through`: A ReLU passes a positive scale through.
- `LayerRescaling.scaling_one_layer_up_and_the_next_down_keeps_the_output`: Scaling one layer up and the next down keeps the output.
- `LayerRescaling.the_strength_after_scaling_the_layers`: The strength after scaling the layers.
- `LayerRescaling.a_fit_can_be_made_as_sharp_as_you_like`: A fit can be made as sharp as you like.
- `LayerRescaling.no_scaling_of_the_layers_is_flatter_than_twice_the_output`: No scaling of the layers is flatter than twice the output.
- `LayerRescaling.the_mean_cost_of_a_shift_of_the_weight_is_half_the_strength_times_the_shift_squared`: The mean cost of a shift of the weight is half the strength times the shift squared.
- `LayerRescaling.the_cost_of_a_relative_shift_does_not_change_under_rescaling`: The cost of a relative shift does not change under rescaling.
- `LayerRescaling.the_cost_of_shifting_each_layer_by_a_share_of_itself_does_not_change_under_scaling_the_layers`: The cost of shifting each layer by a share of itself does not change when one layer is scaled up ...
- `LayerRescaling.the_sharpness_of_a_fit_of_two_weights_in_a_row_is_the_sum_of_their_squares`: The sharpness of a fit of two weights in a row is the sum of their squares.
- `LayerRescaling.scaling_each_unit_by_its_own_positive_scale_keeps_the_output_of_the_layer`: Scaling each unit by its own positive scale keeps the output of the layer.
- `LayerRescaling.the_cost_of_shifting_each_weight_of_a_layer_by_a_share_ignores_the_scales_of_the_units`: The cost of shifting every weight by a share of itself does not change when the units are scaled.
- `LayerRescaling.a_layer_with_a_unit_that_is_on_can_be_written_as_sharp_as_you_like`: A layer with a unit that is on can be written as sharp as you like.
- `LayerRescaling.no_scaling_of_the_units_is_flatter_than_twice_the_input_length_times_the_output`: No scales make the layer flatter than twice the length of the input times its output.

#### [PacBayes.lean](../../book/connection-to-regularisation-losses-and-games/flat-minima/PacBayes.lean): Why a flat place can mean a small gap: the PAC-Bayes bound.

- `PacBayes.the_mean_of_a_score_is_at_most_the_divergence_plus_the_log_mean_exponential`: The mean of a score is at most the divergence plus the log mean exponential (the Donsker-Varadhan ...
- `PacBayes.the_gap_of_an_average_of_independent_bounded_losses_is_sub_gaussian`: The gap of an average of independent bounded losses is sub-Gaussian.
- `PacBayes.for_every_posterior_at_once_the_mean_gap_is_bounded_by_the_divergence`: For every posterior at once, the mean gap is bounded by the divergence.

### connection-to-regularisation-losses-and-games/gan-game

#### [GanLimits.lean](../../book/connection-to-regularisation-losses-and-games/gan-game/GanLimits.lean): The penalised game, optimistic steps, running averages, and the cross-entropy

- `second_order_sequence_with_small_roots_goes_to_zero`: A sequence with `z (n+2) = (r + s) z (n+1) - r s z n` goes to zero when both roots are below one in ...
- `two_roots_of_a_quadratic`: The two roots of `r² - trace r + determinant`.
- `every_root_is_below_one_in_size_under_the_three_conditions`: Jury's test, one direction.
- `penalised_game_converges_from_every_start_exactly_when_the_penalty_beats_both_rates`: The penalised game converges exactly when `m < penalty` and `c (2 penalty - m) < 4`.
- `optimism_roots_are_below_one_in_size`: The roots for optimism are inside the unit disc when `3 rate² < 1`.
- `optimistic_steps_converge_from_every_start_exactly_when_three_rate_squared_is_below_one`: Optimism converges exactly when `3 rate² < 1` (and the rate is not zero), from every pair of ...
- `when_the_players_take_turns_the_running_averages_tend_to_rest`: Taking turns, the running averages tend to rest, for a rate below two in size.
- `when_the_players_step_together_the_running_averages_leave_rest`: Stepping together, the running averages leave rest: their squared distance from it grows without ...
- `cross_entropy_game_step_follows_the_slopes_of_the_two_losses`: The slopes the step follows are those of the two cross-entropy losses: `-log (sigmoid score)` for ...
- `the_cross_entropy_game_has_at_rest_the_derivative_of_the_penalised_game_at_half_the_rate`: At rest the derivative is that of the penalised game with both rates halved and the penalty ...
- `without_a_penalty_the_linearised_cross_entropy_game_moves_outward`: With no penalty the linearised game moves outward by the factor `1 + rate² / 4` in squared distance.
- `a_cross_entropy_game_with_a_penalty_above_a_quarter_of_the_rate_comes_to_rest_from_nearby`: A penalty above `rate / 4` brings the real game to rest, from any start near enough.

#### [GanStepRules.lean](../../book/connection-to-regularisation-losses-and-games/gan-game/GanStepRules.lean): Three other ways to take the steps of the game `x * y`, for the page on the

- `extragradient_step_multiplies_the_distance_by_a_factor`: Extragradient multiplies the distance by a fixed factor.
- `extragradient_factor_is_below_one_for_a_small_rate`: For a rate between zero and one in size, extragradient moves inward.
- `alternating_steps_keep_a_tilted_ellipse`: Alternating steps keep a tilted ellipse.
- `tilted_ellipse_bounds_the_distance`: The tilted ellipse bounds the distance.
- `tilted_ellipse_is_bounded_by_the_distance`: The tilted ellipse is bounded by the distance.
- `two_rates_still_spiral_outward`: Two rates still spiral outward.

### connection-to-regularisation-losses-and-games/symmetries-of-the-weights

#### [NormLayers.lean](../../book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/NormLayers.lean): Batch norm, layer norm and weight norm are scale invariant, and what that does

- `standard_scores_forget_a_positive_scale`: Standard scores forget a positive scale.
- `loss_through_layer_norm_is_scale_invariant`: Layer norm.
- `loss_through_batch_norm_is_scale_invariant`: Batch norm.
- `loss_through_weight_norm_is_scale_invariant`: Weight norm.
- `a_step_from_scaled_weights_is_the_scaled_step_with_the_rate_divided_by_the_scale_squared`: A step from longer weights is a smaller step.

#### [NormalisedWeights.lean](../../book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/NormalisedWeights.lean): Weights that feed a normalisation layer: the gradient at rescaled weights, a

- `slope_of_a_scale_invariant_loss_is_divided_by_the_scale`: Longer weights, smaller gradient.
- `decay_step_at_right_angles_has_this_length`: A step with weight decay, for a gradient at right angles.
- `length_where_decay_and_the_sideways_step_balance`: Where the length settles.
- `decay_pulls_two_layers_into_balance`: Decay pulls two layers into balance.
- `imbalance_factor_is_below_one_in_size_for_small_steps`: For small steps the factor is below one in size.

### connection-to-regularisation-losses-and-games/symmetry

#### [Reparam.lean](../../book/connection-to-regularisation-losses-and-games/symmetry/Reparam.lean): Flat minima: flatter is farther.

- `rescaled_model_gives_same_outputs`: Same outputs.
- `rescaled_model_has_same_error`: Same error. (ch 25)
- `rescaled_model_is_flatter_by_scale_squared`: Flatter by `scale²`. (ch 25)
- `every_rescaled_fit_distance_is_a_scaled_fit_distance`: Every distance to a fit of the rescaled model is `|scale|` times a distance to a fit of the model.
- `every_scaled_fit_distance_is_a_rescaled_fit_distance`: And `|scale|` times a distance to a fit of the model is a distance to a fit of the rescaled one.
- `fit_distances_scale_with_the_rescaling`: The distances to the fits are all multiplied by `|scale|`.
- `rescaled_model_travels_farther_by_scale`: Farther by `|scale|`. (ch 25)
- `flatter_is_farther`: Flatter is farther. (ch 10, 11, 12, 25, 62)
- `adjoint_of_rescaled_model`: The adjoint of the rescaled model.
- `rescaled_kernel_is_weaker_by_scale_squared`: The kernel is weaker by `scale²`. (ch 25)
- `rescaling_is_a_change_of_step_size`: Rescaling is a change of step size. (ch 25)
- `strength_times_travel_squared_does_not_change`: What does not change. (ch 25)

#### [RestingTurn.lean](../../book/connection-to-regularisation-losses-and-games/symmetry/RestingTurn.lean)

- `RestingTurn.at_the_resting_length_each_step_turns_the_weights_by_the_same_angle`: At the resting length, one step of gradient descent with weight decay turns the weights by ... (ch 25)
- `RestingTurn.the_turn_at_rest_is_about_the_root_of_twice_rate_times_decay`: That angle is between `√(2 × rate × decay)` and `π / 2` times it. (ch 25)
- `RestingTurn.at_the_resting_length_the_gradient_step_is_a_fixed_share_of_the_length`: At the resting length the step along the gradient has a fixed size beside the weights.

#### [RmsNorm.lean](../../book/connection-to-regularisation-losses-and-games/symmetry/RmsNorm.lean): RMSNorm and pre-norm.

- `root_mean_square_written_out`: It is the root of the mean of the squares.
- `scaling_a_vector_scales_its_root_mean_square`: Scaling a vector scales its root mean square.
- `rms_norm_forgets_the_scale`: RMSNorm forgets the scale. (ch 25)
- `root_mean_square_after_rms_norm_equals_one`: After RMSNorm the root mean square is one.
- `loss_through_rms_norm_is_scale_invariant`: Any loss read through an RMSNorm is scale invariant. (ch 25)
- `gradient_through_rms_norm_is_at_right_angles_to_weights`: So its gradient is at right angles to the weights. (ch 25)
- `pre_norm_leaves_the_skip_path_alone`: Pre-norm leaves the skip path alone. (ch 25)
- `pre_norm_branch_ignores_the_stream_size`: What a pre-norm branch adds does not depend on the size of the stream. (ch 25)
- `post_norm_resets_the_size`: Post-norm resets the size. (ch 25)

#### [Symmetry.lean](../../book/connection-to-regularisation-losses-and-games/symmetry/Symmetry.lean): Symmetries: changes to the weights that leave the line alone.

- `scale_invariant_loss_is_constant_along_the_weights_near_zero`: Stretching the weights a little along themselves is rescaling them, so a scale-invariant loss is ...
- `gradient_is_at_right_angles_to_the_weights`: The gradient is at right angles to the weights. (ch 25)
- `step_at_right_angles_lengthens_the_weights`: A step at right angles makes the weights longer. (ch 25)
- `gradient_descent_never_shortens_the_weights`: With such a loss, gradient descent never shortens the weights. (ch 25)
- `balance_after_step`: Training keeps the layers in balance. (ch 25)
- `balanced_stays_balanced`: Two layers of equal size are still of equal size after a step. (ch 25)
- `balanced_layers_have_the_same_size`: Balanced layers have the same size, so each carries the same share of the slope ... (ch 25)
- `shuffling_hidden_units_gives_the_same_function`: Shuffling the hidden units gives the same function. (ch 25)

### connection-to-regularisation-losses-and-games/two-players

#### [GanGame.lean](../../book/connection-to-regularisation-losses-and-games/two-players/GanGame.lean): The GAN game: the best critic, and why the players spiral.

- `critic_loss_is_a_log_loss_with_a_soft_label`: The critic's loss is a cross-entropy with a soft label. (ch 28)
- `best_critic_predicts_the_real_share`: The best critic predicts the real share. (ch 28)
- `best_critic_exists_where_both_are_present`: Where real and made data are both present, a best critic exists. (ch 28)
- `critic_cannot_tell_when_the_maker_has_won`: When the maker has won, the critic cannot tell. (ch 28)
- `no_score_is_best_where_made_data_is_absent`: Where made data is absent, no score is best. (ch 28)
- `one_game_step_moves_outward`: One step outward. (ch 28)
- `players_spiral_outward`: The players spiral outward. (ch 28)
- `every_game_step_moves_further_from_rest`: Off the resting point, every step moves the players further from it. (ch 28)

### connection-to-similarity-and-counting/counting

#### [Counting.lean](../../book/connection-to-similarity-and-counting/counting/Counting.lean): Counting: why a count is hard for a model made of averages and slopes.

- `between_two_counts_there_is_a_half`: Between two counts there is a half. (ch 16, 42)
- `equal_scores_give_the_point_half_way`: An attention head that scores two examples equally returns the point half way between them. (ch 16, 42)
- `ideal_denoiser_blends_two_equally_far_examples`: The ideal denoiser blends counts. (ch 16, 42)
- `sharp_count_costs_slope`: Being sharp about a count costs slope. (ch 4, 16, 42)

### connection-to-similarity-and-counting/counting-six-fingers

#### [RareCounts.lean](../../book/connection-to-similarity-and-counting/counting-six-fingers/RareCounts.lean): A rare count, many copies, and a smoothed step.

- `the_ideal_denoiser_of_two_counts_with_copies_is_a_weighted_average`: The ideal denoiser of the two counts is their average, weighted by copies times bell value.
- `a_rare_count_is_pulled_below_half_way_exactly_when_the_noise_is_high`: At the rare count the output is below half way exactly when the noise is above ...
- `half_way_between_two_counts_the_output_is_the_share_of_copies`: Half way between two counts the output is the count plus the gap times the share of the copies that ...
- `at_low_noise_the_ideal_denoiser_returns_a_nearest_example_held_several_times`: At low noise with copies.
- `the_smoothed_step_is_the_area_under_the_bell`: The smoothed step is the count plus the gap times one half plus the area of the bell from zero to ...
- `the_slope_of_the_smoothed_step_is_the_gap_times_the_bell`: The slope of the smoothed step is the gap times the bell at the offset from the half-way point.
- `the_bell_is_highest_at_zero`: The bell is highest at zero, where it is `1 / (smoothing √(2π))`.
- `the_smoothed_step_fixes_the_half_way_point`: The smoothed step takes its half-way value at the half-way point.
- `the_smoothed_step_has_one_fixed_point_when_the_smoothing_is_wide`: A wide smoothing leaves one fixed point.
- `the_smoothed_step_stays_between_the_counts`: The smoothed step stays between the two counts.
- `the_smoothed_step_has_three_fixed_points_when_the_smoothing_is_narrow`: A narrow smoothing has three fixed points.

### connection-to-similarity-and-counting/nearness-in-use

#### [NearnessFacts.lean](../../book/connection-to-similarity-and-counting/nearness-in-use/NearnessFacts.lean): Three facts about nearness in use: the error of the nearest neighbour against

- `average_of_squares_is_at_least_the_square_of_the_average`: An average of squares is at least the square of the average, for shares that are at least zero and ...
- `nearest_neighbour_error_is_at_most_twice_the_best_error`: The nearest neighbour is at most twice as wrong as the best possible rule.
- `k_means_can_stop_short_of_the_best`: k-means can stop short of the best.
- `a_change_of_units_changes_the_nearest_neighbour`: Units decide who is nearest.

#### [StopsAndGaps.lean](../../book/connection-to-similarity-and-counting/nearness-in-use/StopsAndGaps.lean): k-means stops, the contrastive loss has a gradient in the query, and a few

- `k_means_moves_points_only_finitely_often`: k-means moves points only finitely often.
- `contrastive_loss_is_minus_the_log_of_the_share_of_the_right_key`: The loss is `-log` of the softmax share of the right key.
- `gradient_of_the_contrastive_loss_in_the_query`: The gradient of the contrastive loss in the query is the share-weighted mean of the keys minus the ...
- `some_point_of_the_cube_is_far_from_all_of_a_few_points`: With `n (2 r)^d < 1` some point of the unit cube is farther than `r` from all `n` points, already ...

### connection-to-similarity-and-counting/neighbours

#### [Neighbours.lean](../../book/connection-to-similarity-and-counting/neighbours/Neighbours.lean): Nearest neighbours, k-means and contrastive learning: three uses of nearness.

- `nearest_neighbour_error_is_at_most_slope_times_distance`: Nearest neighbours. (ch 41)
- `reassigning_points_does_not_raise_the_cost`: k-means, first half. (ch 41)
- `mean_is_the_best_centre_of_a_cluster`: k-means, second half. (ch 41)
- `softmax_ignores_a_constant_added_to_every_score`: Adding the same number to every score changes no share of the softmax. (ch 41)
- `overlap_of_unit_vectors_equals_one_minus_half_squared_distance`: For two vectors of length one, the dot product is one minus half the squared distance. (ch 41)
- `softmax_of_cosine_equals_softmax_of_distance_for_unit_vectors`: Contrastive learning scores by nearness. (ch 41)
- `overlap_and_distance_scores_differ_by_a_constant`: For keys of one common length, the overlap score and the squared-distance score differ by the same ...
- `softmax_of_overlap_equals_softmax_of_distance`: The same without vectors of length one. (ch 56)

### connection-to-similarity-and-counting/same-kernel

#### [SameKernel.lean](../../book/connection-to-similarity-and-counting/same-kernel/SameKernel.lean): Same kernel, same predictions.

- `gradient_step_moves_a_prediction_through_the_kernel`: A step moves a prediction through the kernel only. (ch 43)
- `same_kernel_gives_same_predictions`: Same kernel, same predictions. (ch 43)
- `same_kernel_gives_same_final_answer`: Same kernel, same answer in the end. (ch 43)

### connection-to-similarity-and-counting/same-kernel-early-access

#### [EveryStep.lean](../../book/connection-to-similarity-and-counting/same-kernel-early-access/EveryStep.lean): Gradient descent at every step: it reaches the fit formula below the edge, and

- `an_inverse_of_a_kernel_with_a_floor_stretches_by_at_most_one_over_the_floor`: The inverse kernel is bounded by one over the floor.
- `a_symmetric_kernel_with_every_eigenvalue_at_least_the_floor_has_that_floor`: The floor is the smallest eigenvalue.
- `below_the_edge_a_step_shrinks_the_squared_error_by_a_fixed_share`: Below the edge a step shrinks the error.
- `gradient_descent_tends_to_the_fit_formula_below_the_edge`: Gradient descent reaches the fit formula below the edge.
- `at_most_half_the_edge_a_step_shrinks_the_error_by_the_rate_times_the_floor`: At most half the edge, a step shrinks every error by `1 - rate * floor`.
- `nearly_same_kernel_gives_nearly_same_answer_at_every_step`: Nearly the same kernel, nearly the same answer at every step. (ch 43)

#### [NearlySameKernel.lean](../../book/connection-to-similarity-and-counting/same-kernel-early-access/NearlySameKernel.lean): Nearly the same kernel, nearly the same squiggly line, at new inputs.

- `inverses_of_nearly_equal_kernels_differ_by_gap_over_floors`: The inverses differ by the gap over both floors.
- `nearly_same_kernel_gives_nearly_same_correction`: Nearly the same kernel, nearly the same correction.
- `nearly_same_kernel_gives_nearly_same_fitted_curve`: Nearly the same kernel, nearly the same fitted curve, at a new input. (ch 43)

#### [SameKernelSameCurve.lean](../../book/connection-to-similarity-and-counting/same-kernel-early-access/SameKernelSameCurve.lean): Same kernel, same squiggly line.

- `same_kernel_gives_same_fitted_curve`: Same kernel, same fitted curve. (ch 43)
- `same_kernel_gives_same_slope_limit_and_nearest_distance`: Same kernel, same squiggly line. (ch 43)

#### [TrainingRules.lean](../../book/connection-to-similarity-and-counting/same-kernel-early-access/TrainingRules.lean): Which training rules see only the kernel: momentum and weight decay do, Adam

- `rotated_features_give_equal_answers_under_momentum_and_weight_decay`: Rotated features give equal answers under momentum and weight decay.
- `one_step_of_adam_on_rotated_features_gives_a_different_answer`: One example where Adam gives different answers.

### connection-to-surfaces-and-waves/a-stack-of-sine-layers

#### [SineDepth.lean](../../book/connection-to-surfaces-and-waves/a-stack-of-sine-layers/SineDepth.lean): Depth against width, for stacks of sine layers with bounded weights.

- `SineDepth.the_sine_stack_is_odd`: The stack is odd.
- `SineDepth.the_sine_stack_climbs_to_one_within_a_distance_that_shrinks_with_depth`: The stack climbs to 1 within `(π / (2 × weight)) ^ depth` of zero.
- `SineDepth.one_sine_layer_with_bounded_weights_is_no_steeper_than_its_width_allows`: One hidden layer of sines is no steeper than the summed sizes of its outer weights times its inner ...
- `SineDepth.one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack`: Depth separation for sine layers with bounded weights.

### connection-to-surfaces-and-waves/a-trained-wave-series

#### [PhasedWaves.lean](../../book/connection-to-surfaces-and-waves/a-trained-wave-series/PhasedWaves.lean): Waves with trained amplitudes and phases: the habits of training.

- `PhasedWaves.the_linear_model_in_sines_and_cosines_draws_the_phased_waves`: The linear model at these weights draws the curve of the phased waves.
- `PhasedWaves.the_loss_of_the_phased_waves_is_the_loss_of_the_linear_model`: The loss of the phased waves is the loss of the linear model, and the decay on the amplitudes is ...
- `PhasedWaves.every_pair_of_sine_and_cosine_weights_is_an_amplitude_and_a_phase`: Every choice of sine and cosine weights comes from some amplitudes and phases.
- `PhasedWaves.the_best_amplitudes_and_phases_are_a_fit_of_the_linear_model`: The best amplitudes and phases are a fit of the linear model.
- `PhasedWaves.moving_the_best_waves_costs_the_move_cost_of_their_change`: Forgetting.
- `PhasedWaves.pruning_one_of_the_best_waves_costs_its_amplitude_squared_times_the_cost_of_the_unit_wave`: Pruning one wave of the best model, by setting its amplitude to zero, costs its amplitude squared ...
- `PhasedWaves.less_decay_on_the_amplitudes_gives_amplitudes_at_least_as_large`: Weight decay.

### connection-to-surfaces-and-waves/the-wave-series

#### [FourierSeries.lean](../../book/connection-to-surfaces-and-waves/the-wave-series/FourierSeries.lean): Fourier series and fractals: how steep is a sum of waves?

- `wave_sum_slope_is_at_most_amplitudes_times_frequencies`: A sum of waves has slope at most the sum of amplitude times frequency. (ch 52)
- `geometric_wave_sum_slope_is_at_most_a_geometric_sum`: The first terms of the series have slope at most a geometric sum. (ch 52)
- `geometric_wave_sum_slope_is_below_one_over_one_minus_growth`: With `growth < 1`, every partial sum has slope below `1 / (1 - growth)`. (ch 52)
- `geometric_wave_sum_slope_is_below_a_power_of_growth`: With `growth > 1`, the slope limit grows like `growth ^ wave_count`. (ch 52)
- `no_slope_limit_below_the_geometric_sum_holds_for_zero_phases`: The bound is not slack. (ch 52)
- `zero_phase_geometric_wave_sum_has_slope_at_least_the_last_term`: The slope of the zero-phase partial sums is at least `growth` to the last power. (ch 52)
- `wave_of_the_series_is_at_most_its_amplitude`: Each wave of the series is at most as large as `|amplitude_ratio| ^ i`.
- `waves_of_the_series_are_summable`: The waves of the series add up, at every input, when `|amplitude_ratio| < 1`.
- `geometric_wave_sums_converge_to_the_series`: The partial sums converge to the series. (ch 52)
- `geometric_series_has_finite_slope`: The series has finite slope when `growth < 1`. (ch 52)
- `geometric_series_pays_the_slope_tax`: The series pays the slope tax. (ch 52)

#### [LacunaryZigzag.lean](../../book/connection-to-surfaces-and-waves/the-wave-series/LacunaryZigzag.lean): The zigzags of a lacunary sum of waves, and the units a ReLU layer needs to

- `a_geometric_sum_is_below_the_next_term`: The terms of a geometric sum with ratio above 1 add up to less than the next term divided by ...
- `every_step_of_the_lacunary_sum_is_won_by_the_fastest_wave`: The fastest wave wins every step.
- `a_layer_that_follows_a_lacunary_sum_needs_a_unit_per_zigzag`: A layer that follows a lacunary sum needs a unit per zigzag. (ch 52)
- `a_zigzag_crosses_some_level_often`: A zigzag crosses some level often.
- `a_lacunary_sum_crosses_some_level_often`: A lacunary sum crosses some level often. (ch 52)

### connection-to-the-shape-of-a-network/a-network-with-a-slope-budget

#### [ConvolutionNorm.lean](../../book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/ConvolutionNorm.lean): # The largest singular value of a circular convolution, exactly

- `the_fourier_coefficients_hold_the_number_of_positions_times_the_squared_size`: Parseval.
- `the_coefficient_of_a_convolution_is_the_symbol_of_the_coefficient`: The Fourier coefficient of a convolution is the symbol applied to the coefficient of the input.
- `a_circular_convolution_is_no_steeper_than_its_largest_symbol`: A circular convolution stretches no more than its largest symbol.
- `a_single_frequency_comes_out_multiplied_by_the_symbol`: A single frequency goes through a circular convolution unchanged in shape.

#### [NormCertificate.lean](../../book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/NormCertificate.lean): # A norm limit that can be checked in whole numbers

- `a_symmetric_matrix_whose_diagonal_outweighs_each_row_has_no_negative_direction`: A symmetric matrix whose diagonal outweighs each row has no negative direction.
- `the_quadratic_form_of_a_gram_matrix_is_a_sum_of_squares`: `x · Aᵀ A x` is the squared length of `A x`.
- `a_matrix_with_a_diagonally_dominant_leftover_does_not_stretch`: A matrix with a diagonally dominant leftover does not stretch.
- `whole_number_weights_that_pass_the_check_do_not_stretch`: Whole-number weights that pass the check do not stretch.
- `a_matrix_that_does_not_stretch_has_norm_at_most_one`: A matrix that does not stretch any list of numbers has norm at most one, which is the hypothesis of ...

#### [ReadoutByCrossEntropy.lean](../../book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/ReadoutByCrossEntropy.lean): # A readout trained with cross-entropy with nothing to tune

- `the_log_of_the_summed_exponentials_is_at_most_its_tangent_plus_an_eighth_of_the_squared_spread`: The logarithm of the summed exponentials is below its tangent plus an eighth of the squared spread.
- `the_squared_spread_is_at_most_twice_the_sum_of_the_squares`: The squared spread is at most twice the sum of the squares.
- `the_cross_entropy_rises_by_at_most_its_slope_plus_a_quarter_of_the_squared_change`: The cross-entropy is below a quadratic in the change of the scores.
- `a_readout_step_that_solves_the_quadratic_bound_never_raises_the_cross_entropy`: A step of the readout with no step size never raises the cross-entropy.

#### [RoundingAndBackwards.lean](../../book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/RoundingAndBackwards.lean): # The rounded readout, the certificate after rounding, and the whole stack run backwards

- `a_rounded_stack_with_a_rounded_readout_moves_a_score_by_at_most_slope_times_the_stream_error_plus_the_readout_error`: The scores of a rounded network.
- `a_rounded_model_keeps_its_answer_within_the_computed_gap_minus_twice_the_error_over_slope`: The certificate after rounding.
- `two_inputs_of_a_residual_layer_are_at_most_the_outputs_apart_over_one_minus_the_slope`: A residual layer with a branch of slope below one does not bring two points closer than by the ...
- `a_stack_of_branches_of_slope_below_one_has_exactly_one_input_for_every_output`: The whole stack can be run backwards.
- `the_error_of_running_a_stack_backwards_is_at_most_the_leftovers_each_enlarged_by_the_blocks_before`: Running the stack backwards with inexact blocks.

#### [SlopeBudget.lean](../../book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/SlopeBudget.lean): # A network with a slope budget: a model whose promises hold for every weight

- `the_fold_is_no_steeper_than_one`: The fold is no steeper than one.
- `a_fold_branch_with_unit_weights_has_the_slope_of_its_scale`: A branch has the slope of its scale.
- `two_folds_make_a_gate`: Two folds make a gate.
- `sorting_a_pair_keeps_its_length`: The gate is no steeper than a fold.
- `the_nearest_point_of_a_convex_set_moves_no_more_than_the_point`: The nearest point of a convex set moves no more than the point does.
- `a_nudge_within_the_certified_radius_does_not_change_the_winner`: A nudge within the certified radius does not change the winner.
- `a_stack_with_a_slope_budget_keeps_its_answer_within_margin_over_slope`: The certificate of the model.
- `a_stack_with_rounded_branches_stays_within_depth_times_the_rounding_error`: A stack with rounded branches.
- `a_stack_with_a_slope_budget_and_rounded_branches_stays_within_depth_times_e_to_the_budget_times_the_rounding_error`: Rounding under a slope budget.
- `the_input_of_a_residual_layer_is_found_by_repeated_subtraction`: The input of a residual layer is found by repeated subtraction.
- `a_stack_of_linear_branches_sends_zero_to_zero`: A stack whose branches are linear sends zero to zero.
- `the_gradient_through_a_stack_with_a_slope_budget_neither_explodes_nor_vanishes`: The gradient neither explodes nor vanishes.
- `the_log_of_the_summed_exponentials_rises_by_at_most_the_nudge`: If no score rises by more than `nudge`, the logarithm of the summed exponentials rises by at most ...
- `a_nudge_of_the_scores_moves_every_log_probability_by_at_most_twice_the_nudge`: A nudge of the scores moves every log-probability by at most twice the nudge.
- `a_log_probability_moves_by_at_most_the_spread_of_the_nudges`: A log-probability moves by at most the spread of the nudges.
- `changing_the_input_moves_every_log_probability_by_at_most_twice_slope_times_distance`: Changing the input moves every log-probability by at most twice the slope times the distance.
- `a_sum_of_taps_is_no_steeper_than_the_sum_of_their_slopes`: A sum of taps is no steeper than the sum of their slopes.
- `a_score_is_no_steeper_than_its_readout_row`: A score is no steeper than its readout row.
- `a_weighted_average_of_bounded_values_moves_by_at_most_the_values_plus_the_weights`: A weighted average of bounded values.
- `the_first_layers_of_a_stack_do_not_depend_on_the_later_ones`: The first layers of a stack do not depend on the later ones.
- `fitting_two_examples_needs_a_slope_of_their_rise_over_their_distance`: Fitting two examples needs a slope of their rise over their distance.
- `a_step_of_plain_gradient_descent_moves_a_scaled_branch_by_the_square_of_its_scale`: A step of plain gradient descent moves a scaled branch by the square of its scale.
- `the_gradient_of_half_the_squared_error_of_a_scaled_branch`: The gradient used above is the derivative of half the squared error in the weight.
- `the_first_adam_step_moves_a_scaled_branch_by_its_scale`: The first Adam step moves a scaled branch by its scale.

#### [StagewiseTraining.lean](../../book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/StagewiseTraining.lean): # Training without guesswork: one closed-form solve per block

- `weights_that_solve_the_normal_equations_are_the_best_weights`: Weights that solve the normal equations are the best weights.
- `what_ridge_regression_fits_lies_inside_the_residual`: What ridge regression fits lies inside the residual.
- `a_stage_takes_shrinkage_times_two_minus_shrinkage_of_its_size_off_the_squared_error`: What a stage takes off the squared error.
- `a_block_fitted_by_ridge_regression_never_raises_the_squared_error`: A block fitted by ridge regression never raises the squared error.
- `a_matrix_divided_by_its_norm_when_above_one_does_not_stretch`: A matrix divided by its norm when above one does not stretch.
- `the_shrinkage_of_a_capped_block_is_between_zero_and_its_scale`: The shrinkage of a capped block is between zero and its scale.
- `a_stack_with_a_slope_budget_fits_two_examples_only_if_e_to_the_budget_covers_their_rise_over_their_distance`: The budget the data needs.

#### [WindowAttention.lean](../../book/connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/WindowAttention.lean): # The slope of the assembled window-attention block

- `one_gate_match_moves_no_further_than_its_query_and_key`: One match moves no further than its query and key do.
- `a_window_attention_block_stretches_by_at_most_root_window_on_values_plus_window_times_size_on_queries_and_keys`: The slope of the assembled window-attention block.
- `a_window_block_divided_by_root_window_plus_window_times_size_times_root_two_does_not_stretch`: The number to divide the block by.

### connection-to-the-shape-of-a-network/capacity

#### [CoverAndRecall.lean](../../book/connection-to-the-shape-of-a-network/capacity/CoverAndRecall.lean): Cover's count, independent features, the sharp count of turns, the output of a

- `a_made_labelling_survives_a_small_nudge`: A labelling that is made strictly is still made after a small nudge of the weights in any direction.
- `summed_pascal_rule`: Pascal's rule, summed: the recursion of Cover's count.
- `covers_count_of_the_labellings_a_boundary_through_the_origin_can_make`: Cover's count.
- `independent_feature_rows_fit_any_labels`: Linearly independent feature rows fit any labels.
- `an_up_and_down_needs_a_kink_of_a_unit_with_negative_gain`: A rise and then a fall needs a unit with a negative output weight whose kink is strictly inside.
- `twice_the_turns_is_at_most_the_units_plus_one`: Twice the number of turns is at most the number of units plus one, so a network with `u` units has ...
- `a_triangle_wave_with_one_unit_fewer_than_twice_the_turns`: The bound is reached: for `turn_count ≥ 2`, a network with `2 turn_count - 1` units goes up and ...
- `softmax_recall_is_close_to_the_leading_key`: A softmax memory returns almost the leading key.
- `a_table_of_low_rank_is_far_from_the_identity`: A table of rank `d` is at least `√(n - d)` from the `n` by `n` identity, in the root of the summed ...

#### [StoringManyClasses.lean](../../book/connection-to-the-shape-of-a-network/capacity/StoringManyClasses.lean): Storing every labelling with more than two classes.

- `storing_every_labelling_needs_classes_to_the_inputs_settings`: Storing every labelling needs `class_count ^ input_count` settings.
- `storing_every_labelling_in_bits_needs_enough_bits`: In bits.

### connection-to-the-shape-of-a-network/capacity-and-compression

#### [Bottleneck.lean](../../book/connection-to-the-shape-of-a-network/capacity-and-compression/Bottleneck.lean): The information bottleneck, by counting.

- `different_labels_must_stay_apart`: Different labels must stay apart. (ch 35)
- `labels_are_read_off_the_places`: The labels of a flock the network gets right are read off the places it occupies after the early ...
- `every_layer_keeps_at_least_as_many_places_as_labels`: The lower wall.
- `bottleneck`: The bottleneck. (ch 35, 56)
- `a_right_answer_is_read_off_the_place_after_the_early_layers`: An input the network gets right has its label read off the place the early layers put it.
- `full_compression_merges_exactly_equal_labels`: Full compression. (ch 35, 36)

#### [Mixtures.lean](../../book/connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean): Gates, codes and a narrow last layer.

- `change_of_a_blend_splits_into_experts_and_gates`: The change of a blend splits into two parts: the experts move under fixed gates, then the gates ...
- `a_weighted_sum_is_at_most_the_bound_times_the_total_weight`: A weighted sum of values that are each at most `bound` in size is at most `bound` times the total ...
- `gate_adds_slope_only_through_the_spread`: A gate adds slope only through the spread of the experts. (ch 35)
- `log_of_a_squared_width_is_at_most_the_square_less_one`: `log x ≤ x - 1`, for the square of a width that is not zero.
- `code_penalty_charges_for_travel`: The penalty charges for travel.
- `code_penalty_is_at_least_zero`: The penalty is never negative.
- `a_code_with_no_penalty_ignores_its_input`: A code whose penalty is zero has centre zero and width one.
- `code_penalty_is_zero_exactly_for_the_code_that_ignores_its_input`: It is zero only for the code that ignores its input: centre zero and width one, the same for every ...
- `softmax_bottleneck`: The softmax bottleneck. (ch 35)
- `some_score_table_cannot_be_matched`: So with more contexts than hidden numbers, some table cannot be made: for one, the table that ...

### connection-to-the-shape-of-a-network/code-length

#### [CodeLengthFacts.lean](../../book/connection-to-the-shape-of-a-network/code-length/CodeLengthFacts.lean): No code shortens many strings, and what a floor under every prediction costs.

- `few_strings_get_a_short_code`: Few strings get a short code.
- `a_code_shortens_only_a_small_share_of_the_strings`: A code shortens only a small share of the strings.
- `mixing_in_a_uniform_guess_caps_the_cost_of_a_label`: Mixing in a uniform guess caps the cost of a label.

#### [CountingChances.lean](../../book/connection-to-the-shape-of-a-network/code-length/CountingChances.lean): The Occam bound, the chances of a next-label predictor, the length of Laplace's

- `the_kraft_sum_of_prefix_free_descriptions_is_at_most_one`: Kraft's inequality for yes-or-no descriptions: if no description starts another, the numbers ...
- `occam_bound_for_prefix_free_rule_descriptions`: The Occam bound for prefix-free rule descriptions.
- `moment_of_a_centred_yes_or_no_is_at_most_the_bell`: Hoeffding's lemma for one yes-or-no quantity: a number that is one with chance `p` and zero ...
- `occam_bound_with_training_errors_for_prefix_free_descriptions`: The Occam bound with training errors.
- `chances_of_a_next_label_predictor_add_to_one_over_all_strings`: The chances of a next-label predictor add to one over all strings of any one length.
- `laplaces_chance_after_some_labels_in_factorials`: Laplace's chance of `rest` after `seen`, in factorials.
- `ones_and_zeros_add_to_the_length`: The ones and the zeros of a string make up its length.
- `laplaces_rule_gives_a_string_one_over_length_plus_one_times_choose`: Laplace's rule gives a string of `n` labels with `k` ones the chance `1 / ((n + 1) C(n, k))`.
- `code_length_of_laplaces_rule`: The length of Laplace's rule is `log₂ (n + 1) + log₂ C(n, k)` bits.
- `tent_reaches_a_level_from_exactly_two_inputs`: One tent sends both `level / 2` and `1 - level / 2` to `level`, and nothing else in the unit ...
- `the_set_built_backwards_is_every_input_with_that_output`: That set is exactly the inputs of the unit interval with that output.
- `one_fold_back_doubles_the_inputs_less_one_for_the_level_one`: One step back doubles the count, less one when `1` is in the set, because `1` has a single source.
- `exactly_two_to_the_folds_inputs_reach_a_level_between_zero_and_one`: Exactly `2 ^ L` inputs fold to a level strictly between 0 and 1.
- `exactly_half_as_many_plus_one_inputs_fold_to_zero`: Exactly `2 ^ (L - 1) + 1` inputs fold to zero, for `L` at least one.

### connection-to-the-shape-of-a-network/fourier-lift

#### [FourierLimits.lean](../../book/connection-to-the-shape-of-a-network/fourier-lift/FourierLimits.lean): The slope of a Fourier-series lift, a lower bound on how far it moves,

- `squared_distance_of_series_lifts_is_a_sum_of_chords`: The squared distance of two lifted inputs is a sum of squared chords.
- `series_lift_stretches_at_most_by_the_root_of_the_summed_squares`: The series lift stretches by at most `√Σ (amplitude k × k)²`.
- `no_smaller_slope_limit_fits_the_series_lift`: And no smaller slope limit fits.
- `series_lift_moves_at_least_two_over_pi_of_its_slope_within_half_a_turn`: A lower bound.
- `sampled_wave_is_the_same_at_frequencies_a_multiple_of_the_count_apart`: Aliasing.
- `variance_of_the_average_of_independent_random_cosines_is_at_most_one_over_the_count`: The variance of random features is at most one over their number.
- `random_vector_frequencies_give_the_bump_of_the_length_of_the_gap`: The Gaussian kernel for vectors.

#### [HalvingTime.lean](../../book/connection-to-the-shape-of-a-network/fourier-lift/HalvingTime.lean): How many steps it takes to halve the error of one wave.

- `halving_the_error_takes_at_least_one_over_twice_the_rate`: Halving takes at least `1 / (2 * rate)` steps.
- `log_two_over_the_rate_steps_halve_the_error`: `log 2 / rate` steps are enough.

### connection-to-the-shape-of-a-network/information-bottleneck

#### [BitsOfALayer.lean](../../book/connection-to-the-shape-of-a-network/information-bottleneck/BitsOfALayer.lean): A layer of a few numbers of a few bits each cannot carry more labels than it

- `a_right_network_has_no_more_labels_than_its_layer_has_codes`: A right network has no more labels than its layer has codes.

#### [PlacesAndEntropy.lean](../../book/connection-to-the-shape-of-a-network/information-bottleneck/PlacesAndEntropy.lean): The error floor of a layer that merges labels, and the entropy of its places.

- `errors_at_a_place_are_the_inputs_without_the_answer`: The errors at one place are the inputs there minus those with the answer.
- `errors_are_at_least_the_inputs_that_share_a_place_with_a_commoner_label`: The errors are at least the inputs that share a place with a commoner label, whatever reads the ...
- `answering_the_commonest_label_at_each_place_reaches_the_floor`: Answering the commonest label at each place reaches the floor, so the floor cannot be raised.
- `used_place_has_a_positive_share`: A place that is used has a positive share.
- `shares_of_the_used_places_add_to_one`: The shares of the used places add to one.
- `entropy_of_a_layer_is_at_most_the_log_of_its_places`: The entropy of a layer is at most `log₂` of the number of its places.
- `entropy_does_not_rise_under_a_further_layer`: The entropy does not rise under a further layer.
- `a_one_to_one_layer_keeps_every_place_apart`: A one-to-one layer keeps every place apart: as many places as before, and the same entropy.

### connection-to-the-shape-of-a-network/kernel-trick

#### [Capacity.lean](../../book/connection-to-the-shape-of-a-network/kernel-trick/Capacity.lean): Storage capacity: what a network can memorise.

- `fitting_everything_needs_one_parameter_per_number`: One parameter for each stored number. (ch 35)
- `too_few_weights_cannot_fit_something`: Too few weights: something cannot be fitted. (ch 35)
- `memorising_needs_two_to_the_inputs_settings`: Memorising `input_count` answers takes `2 ^ input_count` settings.
- `memorising_needs_one_bit_per_stored_bit`: One bit for each stored bit. (ch 35)

#### [PushThrough.lean](../../book/connection-to-the-shape-of-a-network/kernel-trick/PushThrough.lean): Ridge regression on the features and ridge regression on the kernel give the

- `ridge_on_features_equals_ridge_on_the_kernel`: Ridge on the features equals ridge on the kernel.

#### [RidgeAndGram.lean](../../book/connection-to-the-shape-of-a-network/kernel-trick/RidgeAndGram.lean): Invertible ridge matrices, leave-one-out from one solve, gradient descent as a

- `both_ridge_matrices_are_invertible_for_a_positive_decay`: Both ridge matrices are invertible for a positive decay.
- `there_are_coefficients_that_leave_one_example_out`: Coefficients that are zero at one example and solve every other row exist.
- `leave_one_out_error_is_coefficient_over_diagonal_of_the_inverse`: The leave-one-out error is `c_i / (G⁻¹)_ii`.
- `after_any_number_of_gradient_steps_the_model_is_start_plus_kernels`: After any number of gradient steps the model is the start plus a sum of kernels at the examples.
- `a_symmetric_table_with_no_negative_strength_is_a_table_of_inner_products`: A symmetric table with `cᵀ K c ≥ 0` for every `c` is `A Aᵀ`, so it is the kernel of a lift: row `i` ...
- `without_symmetry_no_negative_strength_is_not_enough`: Without symmetry it is false.

### connection-to-the-shape-of-a-network/mode-connectivity

#### [ShuffledUnits.lean](../../book/connection-to-the-shape-of-a-network/mode-connectivity/ShuffledUnits.lean): Mode connectivity: shuffled hidden units, the hill between two wide fits, and a

- `ShuffledUnits.shuffling_the_hidden_units_keeps_the_function`: Shuffling the hidden units keeps the function.
- `ShuffledUnits.the_hill_between_two_wide_fits_is_an_inner_product`: The hill between two wide fits is an inner product.
- `ShuffledUnits.halfway_to_a_shuffled_copy_the_output_falls_by_a_quarter_of_the_squared_distance`: Halfway to a shuffled copy, the output falls by a quarter of the squared distance.
- `ShuffledUnits.lining_the_units_up_gives_back_the_same_weights`: Lining the units up gives back the same weights.
- `ShuffledUnits.turning_both_layers_keeps_the_output`: Turning both layers keeps the output.
- `ShuffledUnits.a_half_turn_is_the_mirror_image`: A half turn is the mirror image.
- `ShuffledUnits.with_one_hidden_unit_every_path_to_the_mirror_image_loses_the_target`: With one hidden unit every path to the mirror image loses the target.
- `ShuffledUnits.the_hill_of_a_network_with_an_activation_is_a_product_term_minus_a_bending_term`: The hill of a network with an activation.
- `ShuffledUnits.two_networks_with_the_same_inner_layer_have_no_hill`: Two networks with the same inner layer have no hill, whatever the activation: the output on the ...
- `ShuffledUnits.a_function_with_a_slope_limit_bends_from_its_chord_by_at_most`: A function with a slope limit bends away from its chord by at most twice ...
- `ShuffledUnits.one_hidden_unit_adds_at_most_the_slope_limit_times_its_inner_difference`: What one hidden unit adds to the hill is at most the slope limit of the activation times the ...
- `ShuffledUnits.the_hill_of_a_network_is_at_most_the_slope_limit_times_the_inner_differences`: The hill of a network is at most the slope limit of the activation times the differences of the ...
- `ShuffledUnits.the_stretched_sum_has_the_length_that_the_fit_asks_for`: Stretching `sum` to the length that the fit asks for gives a vector of length ...
- `ShuffledUnits.shrinking_the_gap_and_stretching_the_sum_keeps_the_fit`: Shrinking `gap` by `1 − step` and stretching `sum` to match keeps the inner product of the two ...
- `ShuffledUnits.every_fit_is_joined_to_a_balanced_fit_on_the_sphere`: Every fit of a positive target is joined, by a path of fits, to a balanced fit (both layers equal) ...
- `ShuffledUnits.two_fits_of_a_positive_target_are_joined_by_a_path_of_fits`: The case of a positive target, which the other two cases lean on.
- `ShuffledUnits.any_two_fits_with_two_or_more_hidden_units_are_joined_by_a_path_of_fits`: With two hidden units or more, any two fits are joined by a path of fits.

### connection-to-the-shape-of-a-network/network-slope

#### [SignedDistance.lean](../../book/connection-to-the-shape-of-a-network/network-slope/SignedDistance.lean): Signed distance functions.

- `nearest_distance_equals_distance_field_at_the_data`: The theorem's distance is the field, read at the data. (ch 30)
- `distance_field_is_at_least_zero`: The field is never negative: a distance is not.
- `line_is_never_empty`: The line is never empty: it has a point above or below any point of space.
- `distance_field_slope_is_at_most_one`: The field is never steep. (ch 28, 30)
- `distance_field_changes_at_most_by_the_distance_moved`: Moving from one point of space to another changes the field by at most the distance between them.
- `graph_is_where_the_label_equals_the_output`: The line is the set of points of space whose label equals the model's output.
- `graph_of_a_continuous_function_is_closed`: The graph of a continuous function is closed.
- `distance_field_is_zero_exactly_on_the_line`: The field is zero exactly on the line. (ch 30)
- `step_shorter_than_the_field_cannot_reach_the_line`: A step shorter than the field cannot reach the line. (ch 30)
- `safe_step_from_the_height_alone`: A safe step from the height alone. (ch 30)
- `tube_is_where_the_field_is_less_than_radius`: The tube of radius `radius` round the line is where the field is below `radius`. (ch 30)
- `nearest_distance_is_zero_for_a_data_point_on_the_line`: A data point whose label equals the model's output is on the line, so its nearest distance is zero.
- `signed_distance_has_the_size_of_nearest_distance`: The signed distance has the size of the nearest-point distance. (ch 30)
- `height_overstates_the_distance`: The height above the line overstates the distance. (ch 30)
- `height_overstates_by_at_most_the_stretch`: And by no more than the slope allows. (ch 30)

#### [Temperature.lean](../../book/connection-to-the-shape-of-a-network/network-slope/Temperature.lean): Temperature trades quality for diversity; a codebook snaps to the nearest code.

- `each_pair_of_answers_favours_the_larger_inverse_temperature`: Of two answers, the better one gains at least as much weight from a larger `inverse_temperature` ...
- `sum_over_pairs_is_twice_the_gap_between_the_two_sides`: The sum over all pairs of answers is twice the gap between the two cross-multiplied sides.
- `average_score_rises_as_temperature_falls_cross_multiplied`: The cross-multiplied form of "the average score rises with `inverse_temperature`". (ch 40)
- `colder_sampler_picks_better_on_average`: A colder sampler picks better answers on average. (ch 16, 40)
- `snapping_moves_output_at_most_slope_times_distance`: Snapping moves the output by at most slope times distance. (ch 40, 57)
- `nearest_entry_is_the_gentlest_snap`: The nearest entry is the gentlest snap. (ch 40)

#### [TemperatureAndBoundary.lean](../../book/connection-to-the-shape-of-a-network/network-slope/TemperatureAndBoundary.lean): Temperature does not change a certificate, and the exact distance from a

- `dividing_by_a_temperature_divides_the_slope`: Dividing by a temperature divides the slope.
- `certificate_does_not_change_with_the_temperature`: A certificate does not change with the temperature.
- `no_zero_of_a_linear_score_is_nearer_than_score_over_length`: No zero of a linear score is nearer than score over length.
- `a_zero_of_a_linear_score_is_exactly_score_over_length_away`: A zero of a linear score is exactly score over length away.

#### [WeightSpaceEditing.lean](../../book/connection-to-the-shape-of-a-network/network-slope/WeightSpaceEditing.lean): Editing a network in weight space: what changes in the function when a weight, a

- `WeightSpaceEditing.moving_the_weights_moves_the_output_by_at_most_the_move_times_the_features`: Moving the weights moves the output by at most the length of the move times the length of the ...
- `WeightSpaceEditing.a_move_at_right_angles_to_the_data_features_changes_no_output_on_the_data`: A move at right angles to the features of every training input changes no training output.
- `WeightSpaceEditing.the_smallest_edit_that_sets_one_output_is_a_multiple_of_its_features`: The smallest edit that sets one output.
- `WeightSpaceEditing.the_smallest_edit_moves_another_output_by_the_miss_times_the_overlap`: An edit spreads by the kernel.
- `WeightSpaceEditing.an_edit_raises_the_slope_limit_by_at_most_its_length_times_that_of_the_features`: An edit raises the slope limit of the model by at most its length times the slope limit of the ...
- `WeightSpaceEditing.editing_an_earlier_layer_changes_the_output_by_at_most_slope_times_edit_times_input`: A layer edited in front of a network with a slope limit changes the output by at most that limit ...
- `WeightSpaceEditing.replacing_one_row_moves_one_coordinate_and_no_other`: Replacing one row of a matrix moves one coordinate of the layer's output and no other.

#### [WholeVectorsAndCooling.lean](../../book/connection-to-the-shape-of-a-network/network-slope/WholeVectorsAndCooling.lean): Slopes of whole vectors and of softmax.

- `relu_on_a_whole_vector_has_slope_limit_one`: A ReLU on a whole vector has slope limit one.
- `no_smaller_slope_limit_holds_for_relu_on_a_vector`: No smaller number than one works, with at least one coordinate.
- `lead_over_every_other_class_certifies_the_answer`: The lead over every other class certifies the answer.
- `scaling_an_inner_layer_leaves_lead_over_product_alone`: Scaling a layer inside a network leaves lead over product alone, when everything after the layer ...
- `entropy_of_a_softmax_does_not_rise_as_it_is_cooled`: A colder softmax has no more entropy.
- `distance_to_a_set_is_a_critic_of_slope_one`: The distance to the real samples is a critic of slope one, and with a minus sign it reports the ...

### connection-to-the-shape-of-a-network/neural-collapse

#### [NearestMean.lean](../../book/connection-to-the-shape-of-a-network/neural-collapse/NearestMean.lean): The nearest class mean is the class mean with the largest overlap.

- `nearer_mean_is_the_one_with_the_larger_overlap`: The nearer mean is the one with the larger overlap, for two class means of equal length.
- `class_means_measured_from_their_centre_add_to_zero`: Class means measured from their centre add to zero.

#### [Simplex.lean](../../book/connection-to-the-shape-of-a-network/neural-collapse/Simplex.lean): The simplex: it exists, it is the only arrangement at the limit, and it needs

- `arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit`: Only the simplex reaches the limit.
- `a_simplex_exists_in_one_fewer_directions_than_classes`: A simplex exists in `K - 1` directions.
- `a_simplex_needs_at_least_one_fewer_directions_than_classes`: A simplex needs at least `K - 1` directions.
- `some_pair_of_unit_arrows_is_close`: Some pair of unit arrows is close: among at least two, some pair is at squared distance at most ...
- `three_unit_arrows_that_add_to_zero_all_overlap_by_minus_one_half`: Three unit arrows that add to zero overlap by `-1/2`, every pair.

### connection-to-the-shape-of-a-network/position-embeddings

#### [PositionLimits.lean](../../book/connection-to-the-shape-of-a-network/position-embeddings/PositionLimits.lean): Which 2 by 2 score matrices read only the gap, a whole rotary attention layer

- `matrix_score_of_one_frequency_reads_only_the_gap_exactly_when_the_matrix_is_a_turn_times_a_scale`: The score reads only the gap exactly when the matrix is a turn times a scale.
- `rotary_attention_layer_does_not_change_under_a_shift`: A rotary attention layer moves with its tokens.
- `position_overlap_is_less_than_the_frequency_count_unless_every_cosine_of_the_gap_is_one`: Below the count unless every cosine of the gap is one.
- `distinct_whole_positions_overlap_by_less_than_the_frequency_count`: No two whole positions tie, if one frequency is a fraction other than zero.

#### [RotaryPositions.lean](../../book/connection-to-the-shape-of-a-network/position-embeddings/RotaryPositions.lean): Rotary positions with many frequencies, the gap one frequency cannot tell

- `rotary_score_with_many_frequencies_depends_on_position_gap`: Rotary positions with many frequencies see only the gap.
- `one_rotary_frequency_repeats_after_its_period`: One frequency repeats after its period.
- `rows_never_read_stay_where_they_started`: Rows that are never read stay where they started.

### connection-to-the-shape-of-a-network/radial-basis

#### [BumpSums.lean](../../book/connection-to-the-shape-of-a-network/radial-basis/BumpSums.lean): A sum of bumps: small far from every centre, and with bounded heights when

- `sum_of_bumps_far_from_every_centre_is_small`: Far from every centre, a sum of bumps is small.
- `heights_are_bounded_when_the_bumps_barely_overlap`: Heights are bounded when the bumps barely overlap.
- `two_close_points_with_opposite_labels_need_heights_of_label_over_one_minus_overlap`: Two close points with opposite labels.

#### [BumpTable.lean](../../book/connection-to-the-shape-of-a-network/radial-basis/BumpTable.lean): The table of bump values: it can always be inverted, ridge fits are bounded by

- `the_double_sum_of_powers_of_dot_products_is_a_sum_of_squares`: One term of the series: the double sum of `k`-th powers of dot products is a sum of squares, one ...
- `the_quadratic_form_of_the_bump_table_is_a_series_of_sums_of_squares`: The double sum of the bump table is the series, term by term.
- `the_quadratic_form_of_the_bump_table_is_never_negative`: The quadratic form of a bump table is never negative, also when points repeat.
- `some_direction_tells_distinct_points_apart`: There is a direction in which finitely many different points all have different heights.
- `the_bump_table_of_distinct_points_is_positive_definite`: The bump table of distinct points is positive definite, at every width and in any number of ...
- `the_bump_table_of_distinct_points_is_a_positive_definite_matrix`: The same as a statement about the matrix, in Mathlib's words.
- `the_bump_table_of_distinct_inputs_can_be_inverted_at_every_width`: An exact fit exists at every width.
- `ridge_heights_are_at_most_the_length_of_the_labels_over_the_ridge`: Ridge heights are at most the labels over the ridge.
- `a_ridge_fit_of_a_bump_table_has_exactly_one_solution`: A ridge fit has exactly one solution.
- `the_diagonal_of_the_inverse_of_a_ridge_table_is_above_zero`: The diagonal of the inverse of a ridge table is above zero, so the leave-one-out formula may divide ...
- `the_miss_at_a_left_out_point_is_its_height_over_its_entry_of_the_inverse`: Leaving one point out costs no refit.
- `heights_without_the_left_out_bump_exist`: Such heights exist: take the right multiple of one column of the inverse away from the full fit.
- `the_unit_bump_slope_limit_is_exactly_the_exponential_of_minus_one_half`: The unit bump's steepest slope is exactly `exp(-1/2)`: it is a slope limit, and nothing smaller is.
- `a_sum_of_bumps_far_from_every_centre_is_small_in_any_normed_space`: Far from every centre, in any normed space, a sum of bumps of the distance to the centres is at ...

### connection-to-the-shape-of-a-network/real-architectures

#### [RealArchitectures.lean](../../book/connection-to-the-shape-of-a-network/real-architectures/RealArchitectures.lean): # Real architectures: questions the proofs answer

- `a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`: A residual stack with a slope budget.
- `kept_share_of_a_stack_with_a_slope_budget_is_at_least_one_minus_the_budget`: The kept share of a stack with a slope budget.
- `a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance`: A residual stack with a slope budget keeps its inputs apart.
- `first_adam_step_has_the_size_of_the_learning_rate`: The first step of Adam has the size of the learning rate.
- `low_rank_adapter_changes_the_weights_by_a_matrix_of_at_most_its_rank`: A low-rank adapter changes the weights by a matrix of at most its rank.
- `a_change_of_higher_rank_is_out_of_reach_of_the_adapter`: A change of higher rank is out of reach.
- `more_heads_at_one_width_give_score_tables_of_lower_rank`: More heads at one width give score tables of lower rank.
- `a_head_of_size_one_ranks_the_tokens_in_one_order_or_its_reverse`: A head of size one ranks the tokens in one order or its reverse.
- `a_stream_fed_by_bounded_branches_grows_at_most_linearly`: A stream fed by bounded branches grows at most linearly.
- `equal_branches_add_up_to_the_count_times_one_branch`: Equal branches add up to the count times one branch.
- `branches_at_right_angles_add_in_squares`: Branches at right angles add in squares.
- `a_stack_of_window_layers_reads_a_window_of_depth_times_radius`: A stack of window layers reads a window of depth times radius.
- `a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii`: Layers of different radii: the window is the sum of the radii.
- `batch_normalised_values_of_a_batch_add_to_zero`: The normalised values of a batch add to zero.
- `in_a_batch_of_two_batch_norm_keeps_only_which_example_is_larger`: In a batch of two, batch normalisation keeps only which example is larger.
- `the_memory_of_an_lstm_grows_by_at_most_one_at_each_step`: The memory of an LSTM grows by at most one at each step.
- `with_tied_weights_a_stream_that_did_not_move_predicts_the_token_it_read`: With tied weights, a stream that did not move predicts the token it read.
- `a_stack_with_strides_and_pooling_reads_a_window_of_the_reaches_times_the_jumps`: A stack with strides and pooling reads a window of the reaches times the jumps.
- `the_running_average_is_the_sum_of_the_values_each_decayed_for_its_age`: The running average is the sum of the values, each with the share `1 - decay` and one factor ...
- `with_a_gradient_that_does_not_change_every_adam_step_is_the_rate_times_the_share_above_eps`: With a gradient that does not change, every Adam step has the size of the first.
- `no_adam_step_is_larger_than_the_rate_times_a_number_set_by_the_two_decays`: No Adam step is larger than the learning rate times a number set by the two decays.
- `some_gradients_make_the_adam_step_reach_the_number_set_by_the_two_decays`: Some gradients make the Adam step reach that number.
- `one_gradient_step_moves_a_stack_of_scaled_branches_by_the_scale_squared`: One gradient step moves a stack of scaled branches by the scale squared.
- `a_stack_with_a_slope_budget_moves_one_over_the_depth_as_far_at_each_step`: With a slope budget the whole stack moves one over the depth as far.

### connection-to-the-shape-of-a-network/scaling-laws

#### [ScalingLaws.lean](../../book/connection-to-the-shape-of-a-network/scaling-laws/ScalingLaws.lean): # Scaling laws: how the error must fall with the data

- `error_on_a_new_input_is_at_most_the_two_slopes_times_the_distance_to_a_fitted_example`: A new input is no worse than its nearest fitted example allows.
- `every_point_of_the_unit_interval_is_within_half_a_step_of_a_grid_point`: Every point of the unit interval is within half a step of a grid point.
- `every_point_of_the_unit_cube_is_within_half_a_step_of_a_grid_point`: Every point of the unit cube is within half a step of a grid point, in every coordinate at once ...
- `the_grid_has_grid_size_to_the_dimension_points`: The grid has `grid_size ^ dimension` points.
- `a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size`: The scaling law for the data.
- `halving_the_error_limit_needs_two_to_the_dimension_times_the_data`: Halving the error limit needs `2 ^ dimension` times the data.

#### [ScalingLimits.lean](../../book/connection-to-the-shape-of-a-network/scaling-laws/ScalingLimits.lean): # Scaling laws: the cube only, random inputs, and the lower limit

- `a_grid_point_is_in_the_unit_cube`: A grid point is in the unit cube.
- `a_model_that_fits_a_grid_with_slopes_on_the_cube_is_within_the_two_slopes_over_twice_the_grid_size`: The law for the data with slope limits on the cube only.
- `two_different_grid_points_are_at_least_one_step_apart`: Two different grid points are at least one step apart.
- `with_more_grid_points_than_inputs_one_grid_point_is_half_a_step_from_every_input`: With more small cubes than training inputs, one middle is far from all of them.
- `a_cone_is_no_steeper_than_its_slope`: The cone is at most `slope` steep.
- `no_method_beats_the_slope_over_twice_the_grid_size_on_the_worst_target`: No method beats the slope over twice the grid size on the worst target.
- `a_uniform_draw_lands_in_a_cell_with_chance_one_over_the_number_of_cells`: A draw lands in a given small cube with chance `(1 / grid_size) ^ dimension`.
- `two_points_of_a_cell_are_within_one_step`: Two points of one small cube are within its side of each other.
- `every_point_of_the_unit_cube_is_in_a_cell`: Every point of the cube is in some small cube.
- `random_inputs_leave_a_point_far_from_all_of_them_with_share_at_most_cells_times_missing`: The law for random inputs.
- `a_model_that_fits_inputs_within_a_step_of_every_point_is_within_the_two_slopes_over_the_grid_size`: When every point has a draw within a step, the model is within the two slopes over the grid size.

#### [WidthLaw.lean](../../book/connection-to-the-shape-of-a-network/scaling-laws/WidthLaw.lean): # An exponent for the width, when the readout is solved

- `the_mean_of_width_random_draws_misses_their_average_by_bound_squared_over_width`: The mean of `width` independent draws misses their average by at most `bound² / width` in mean ...
- `a_solved_readout_over_width_random_features_has_mean_squared_error_at_most_bound_squared_over_width`: A solved readout over `width` random features has a mean squared training error of at most ...

### connection-to-the-shape-of-a-network/signed-distance

#### [SafeSteps.lean](../../book/connection-to-the-shape-of-a-network/signed-distance/SafeSteps.lean): How far a ray may step without passing through a surface.

- `surface_is_at_least_score_over_slope_away`: The surface is at least `|score| / slope` away.
- `a_step_shorter_than_score_over_slope_misses_the_surface`: A step shorter than `|score| / slope` misses the surface.
- `a_step_shorter_than_the_learned_distance_less_its_error_misses_the_surface`: A learned field with a known error.

#### [SignedField.lean](../../book/connection-to-the-shape-of-a-network/signed-distance/SignedField.lean): The signed field, its gradient, the full step and the whole trace.

- `the_field_is_zero_where_the_height_above_the_line_is_zero`: Where the height above the line is zero, the distance to the line is.
- `the_signed_field_slope_is_at_most_one`: The signed field never changes faster than one, for a continuous model, also across the line.
- `the_signed_field_slope_is_exactly_one_toward_a_nearest_point`: And it does change at rate one: from a point to a nearest point of the line the signed field ...
- `the_derivative_toward_a_nearest_point_is_minus_the_distance`: Toward a nearest point the derivative of the distance field is minus the distance walked.
- `the_gradient_of_a_distance_field_has_length_one_off_the_set`: The gradient of a distance field has length one wherever the field has a gradient off a closed set.
- `the_gradient_of_a_distance_field_is_zero_on_the_set`: On the set itself a gradient, if there is one, is zero: the field is at its smallest there.
- `a_full_step_against_the_gradient_lands_on_the_nearest_point`: A full step lands on the set.
- `a_sphere_traced_ray_never_passes_a_hit`: A sphere-traced ray never passes a hit.
- `a_sphere_traced_ray_ends_on_the_first_hit`: And it ends on the first hit.

### connection-to-the-shape-of-a-network/squiggles-per-parameter

#### [SquigglePieces.lean](../../book/connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglePieces.lean): Squiggles per parameter: the ceiling for a ReLU stack, and two tight counts.

- `more_bends_may_always_be_allowed`: A model with bends at a set also has its bends at any larger set.
- `weighted_sum_adds_no_bend`: A weighted sum of models with bends at a set, plus a constant, has its bends at that set.
- `a_line_makes_at_most_one_more_squiggle_than_it_has_bends`: A line makes at most one squiggle more than it has bends.
- `one_relu_unit_adds_at_most_one_bend_to_every_piece`: One ReLU unit adds at most one bend to every piece.
- `every_output_of_a_relu_stack_is_continuous`: Every output of a ReLU stack is continuous.
- `the_outputs_of_a_relu_stack_have_few_bends`: The outputs of a ReLU stack have few bends.
- `relu_stack_makes_at_most_width_plus_one_to_the_layers_squiggles`: A ReLU stack makes at most `(width + 1) ^ layer_count` squiggles.
- `relu_stack_makes_at_most_twice_width_to_the_layers_squiggles`: The ceiling `(2 * width) ^ layer_count`.
- `alternating_ones_add_up_to_the_parity`: Alternating ones: the sum of the first `term_count` terms `1, -1, 1, ...` is 0 for an even count ...
- `steps_reach_one_squiggle_per_unit`: `unit_count` steps reach `unit_count` squiggles.
- `leaky_layer_makes_at_most_unit_count_plus_one_squiggles`: A leaky layer makes at most `unit_count + 1` squiggles.

#### [SquigglesPerParameter.lean](../../book/connection-to-the-shape-of-a-network/squiggles-per-parameter/SquigglesPerParameter.lean): Squiggles per parameter: steps at any depth, and one wave.

- `step_unit_changes_at_most_once`: A step unit changes at most once.
- `step_network_makes_at_most_one_squiggle_per_unit`: A step network makes at most one squiggle per unit, at any depth.
- `angle_is_at_least_its_half_turns`: An angle is at least the half turns below it.
- `angle_is_below_its_next_half_turn`: An angle is below its next half turn.
- `sine_has_the_sign_of_its_half_turn`: Inside one half turn the sine keeps one sign: `(-1) ^ n * sin angle` is not negative, with `n` the ...
- `opposite_signs_of_sine_are_in_different_half_turns`: Opposite signs of the sine are in different half turns.
- `wave_squiggles_are_paid_for_by_the_frequency`: The squiggles of a wave are paid for by its frequency.
- `wave_makes_squiggles_inside_the_unit_stretch`: A frequency of `(squiggle_count + 3 / 2) * π` is enough inside the unit stretch.
- `leaky_relu_is_a_relu_plus_a_straight_line`: A leaky ReLU is a ReLU plus a straight line.
- `leaky_layer_is_a_relu_layer_with_one_more_unit`: Right of any anchor, a leaky layer is a ReLU layer with one more unit, plus a constant.
- `leaky_layer_makes_at_most_unit_count_plus_two_squiggles`: A leaky layer makes at most `unit_count + 2` squiggles.
- `leaky_tent_is_the_tent`: Two leaky units fold like the tent.
- `leaky_tent_stack_is_the_tent_stack`: A stack of leaky tents is the stack of tents on the unit interval.
- `leaky_tent_stack_makes_two_to_the_layers_squiggles`: A stack of leaky tents makes `2 ^ layer_count` squiggles.

#### [SwiGLUTrade.lean](../../book/connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean): SwiGLU against ReLU: what a product costs, and where the trade turns.

- `readout_along_a_line_is_a_straight_line`: A readout along a line is a straight line in the fraction.
- `relu_layer_along_a_line_is_a_shallow_network`: A ReLU layer along a line is a network of one variable with the same units, and a constant. (ch 54)
- `network_with_no_kink_inside_is_a_straight_line`: A network with no kink inside a stretch is a straight line on it. (ch 54)
- `some_stretch_of_an_even_cut_has_no_kink`: Some stretch of an even cut has no kink. (ch 54)
- `diagonal_point_has_both_inputs_equal_to_the_fraction`: Along the diagonal from zero, the two inputs both equal the fraction, and every input is between 0 ...
- `relu_layer_needs_more_units_as_the_error_falls`: A ReLU layer needs more units as the error falls. (ch 33, 54)
- `relu_layer_is_never_exactly_a_product`: No ReLU layer with one hidden layer is exactly `input first * input second` on a box that has any ... (ch 54)
- `units_needed_are_unbounded_as_the_error_falls`: The units needed are unbounded. (ch 54)
- `relu_layer_makes_at_most_unit_count_plus_one_squiggles`: A ReLU layer makes at most one squiggle more than it has units. (ch 33, 54)
- `relu_layer_squiggles_need_parameters`: Squiggles per parameter for a ReLU layer. (ch 54)
- `quadratic_makes_at_most_two_squiggles`: A quadratic is below, above, below and above a level at four increasing inputs only if it is not a ... (ch 54)
- `bilinear_layer_along_a_line_is_a_quadratic`: A bilinear layer along a line is a quadratic. (ch 54)
- `bilinear_layer_makes_at_most_two_squiggles`: A bilinear layer makes at most two squiggles, along any line and with any number of units and any ... (ch 54)
- `swish_is_within_one_of_relu`: The swish is within one of the ReLU, at every input: the gap is `|input| / (1 + exp |input|)`, and ... (ch 54)
- `scaled_swish_is_within_one_over_scale_of_relu`: A scaled swish, `swish (scale * input) / scale`, is within `1 / scale` of the ReLU of `input`. (ch 54)
- `swiglu_layer_follows_relu_layer`: A SwiGLU layer follows a ReLU layer. (ch 54)
- `squiggles_survive_a_small_change`: Squiggles survive a small change. (ch 54)
- `following_a_target_makes_its_squiggles`: Following a target makes its squiggles.
- `swiglu_layer_makes_the_squiggles_of_a_relu_layer`: A SwiGLU layer makes the squiggles of a ReLU layer. (ch 54)
- `saw_gains_add_up_to_plus_or_minus_one`: The gains of the first `count + 1` units of a saw add up to `1` when `count` is even and to `-1` ... (ch 54)
- `saw_alternates_between_zero_and_one`: The saw takes the values 0 and 1 in turn. (ch 54)
- `saw_layer_makes_unit_count_squiggles`: A saw of `unit_count` ReLU units takes the values 0 and 1 in turn at the points ... (ch 54)
- `tent_zigzag_makes_two_to_the_layers_squiggles`: The tent zigzag makes `2 ^ layer_count` squiggles.
- `following_the_tent_zigzag_makes_its_squiggles`: Following the tent zigzag makes its squiggles.
- `relu_layer_following_the_tent_zigzag_needs_these_parameters`: ReLU: at least these parameters. (ch 54)
- `bilinear_layer_cannot_follow_a_tent_zigzag_of_two_layers`: Bilinear: no number of parameters. (ch 54)
- `relu_layer_makes_squiggles_with_one_per_unit`: ReLU: this many parameters are enough.
- `swiglu_layer_makes_squiggles_with_one_per_unit`: SwiGLU: this many parameters are enough.
- `readout_changes_by_at_most_weight_size_times_the_move`: A readout changes by at most its weight size times the move.
- `relu_layer_is_no_steeper_than_its_weights`: A ReLU layer is no steeper than its weights. (ch 54)
- `swiglu_layer_is_no_steeper_than_its_box_times_its_weights`: A SwiGLU layer on a box is as steep as the box is large.
- `clipping_does_not_move_inputs_apart`: Clipping never moves two inputs further apart.
- `clipped_input_is_in_the_box`: A clipped input is in the box.
- `clipped_swiglu_layer_is_no_steeper_than_its_box_times_its_weights`: A clipped SwiGLU layer is steep everywhere by the same amount. (ch 54)
- `relu_layer_has_its_slope_limit`: A ReLU layer is a model with a slope limit on the whole input space.
- `sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer`: The sandwich for the two layers, side by side. (ch 54)
- `swiglu_bound_is_smaller_exactly_below_the_turning_size`: Where the trade turns. (ch 54)
- `one_bilinear_unit_is_exactly_a_product`: One bilinear unit is exactly a product. (ch 54)
- `relu_layer_with_the_parameters_of_one_gated_unit_misses_the_product`: At the parameters of one gated unit, a ReLU layer misses the product. (ch 54)
- `swish_and_its_mirror_make_half_a_square`: The swish plus its mirror is half the square, up to a fourth power ... (ch 54)
- `four_swiglu_units_make_a_product_to_any_error`: Four SwiGLU units make a product to any error. (ch 54)

#### [WaveAgainstRamps.lean](../../book/connection-to-the-shape-of-a-network/squiggles-per-parameter/WaveAgainstRamps.lean): One wave against a layer of ramps: three numbers against one unit per half

- `wave_is_low_then_high_at_its_checkpoints`: The wave is low, then high, at its checkpoints.
- `layer_of_ramps_following_a_wave_needs_a_unit_per_half_wave`: A layer of ramps that follows a wave needs a unit per half wave.

#### [WaveSumSquiggles.lean](../../book/connection-to-the-shape-of-a-network/squiggles-per-parameter/WaveSumSquiggles.lean): Squiggles per parameter: a sum of waves.

- `later_checkpoints_are_larger`: Checkpoints that increase step by step increase from any one to any later one.
- `the_derivative_of_an_alternating_function_alternates`: The mean value step.
- `rolle_twice_loses_at_most_two_sign_changes`: Rolle twice loses at most two sign changes.
- `a_sum_of_waves_changes_sign_at_most_twice_per_wave_on_a_short_stretch`: Two sign changes per wave on a short stretch.
- `a_sum_of_waves_makes_fewer_squiggles_than_twice_the_waves_per_half_turn`: A sum of waves makes fewer than `2 * wave_count` squiggles per half turn of the fastest wave.

### connection-to-the-shape-of-a-network/the-distance-field

#### [Eikonal.lean](../../book/connection-to-the-shape-of-a-network/the-distance-field/Eikonal.lean): The distance field falls at rate exactly one.

- `walking_a_fraction_of_the_way_covers_that_fraction_of_the_length`: A fraction of the way along a straight path, the length walked is that fraction of the whole length.
- `the_length_still_ahead_is_the_rest_of_the_length`: A fraction of the way along a straight path, the length still to walk is the rest of the whole ...
- `distance_falls_at_rate_one_toward_the_nearest_point`: Rate exactly one. (ch 30)
- `fall_in_distance_equals_length_walked`: The fall in distance equals the length walked. (ch 30)
- `every_point_has_a_nearest_point_with_rate_one`: In a space where closed balls are compact, every point has a nearest point of a closed set, and the ... (ch 30)
- `slope_of_distance_cannot_be_less_than_one`: The bound "slope at most one" cannot be improved. (ch 30)
- `distance_field_falls_at_rate_one_toward_the_line`: For the squiggly line. (ch 30)

### connection-to-the-shape-of-a-network/the-landscape

#### [NeuralCollapse.lean](../../book/connection-to-the-shape-of-a-network/the-landscape/NeuralCollapse.lean): Neural collapse: why the classes end up on a simplex.

- `squared_length_of_a_sum_is_the_sum_of_overlaps`: The squared length of a sum is the sum of all the overlaps. (ch 36)
- `all_classes_but_one`: All the classes but one: there are `class_count - 1` of them.
- `overlaps_of_one_arrow_with_all_arrows`: One arrow's overlaps with all the arrows: its own length, then the others.
- `there_is_one_fewer_other_class_than_classes`: The other classes are one fewer than the classes, as a real number.
- `overlaps_of_one_arrow_are_at_most_one_plus_the_limit_for_each_other`: If every pair of arrows has overlap at most `overlap_limit`, one arrow's overlaps with all the ...
- `sum_of_arrows_is_short_when_overlaps_are_small`: If every pair of arrows has overlap at most `overlap_limit`, their sum is short.
- `simplex_is_as_far_apart_as_arrows_get`: The simplex is as far apart as arrows can get. (ch 36)
- `overlaps_of_one_arrow_when_evenly_spread`: If every pair of arrows has overlap exactly `overlap`, one arrow's overlaps with all the arrows add ...
- `squared_length_of_sum_of_evenly_spread_arrows`: If every pair of arrows has overlap exactly `overlap`, the squared length of their sum is ...
- `farthest_apart_arrangement_is_the_centred_one`: The farthest-apart arrangement is the centred one. (ch 36)

### connection-to-the-shape-of-a-network/the-lift

#### [FourierLift.lean](../../book/connection-to-the-shape-of-a-network/the-lift/FourierLift.lean): The Fourier lift: winding the input round a circle.

- `flat_plane_over_the_circle_is_a_wave`: A flat plane over the circle is a wave.
- `fourier_kernel_is_cosine_of_the_gap`: The kernel sees only the gap. (ch 12)
- `fourier_kernel_does_not_change_under_a_shift`: Shifting both inputs by the same amount leaves the Fourier kernel as it was: the gap between them ...
- `squared_distance_of_fourier_lifts_is_a_chord`: The squared distance between two lifted inputs: the squared length of a chord of the unit circle.
- `fourier_lift_stretches_at_most_by_its_frequency`: The Fourier lift stretches by at most its frequency. (ch 12)
- `wave_slope_is_at_most_size_times_frequency`: A wave is no steeper than its size times its frequency.
- `shifting_data_and_question_changes_no_answer`: Shift the data and the question together and no answer changes.

#### [Lift.lean](../../book/connection-to-the-shape-of-a-network/the-lift/Lift.lean): Squiggly below, flat above: the kernel trick.

- `lifted_model_is_flat_model_after_the_lift`: The model downstairs is the flat function upstairs, applied after the lift.
- `flat_model_of_a_blend_is_the_blend`: Flat above.
- `point_is_on_the_line_exactly_when_its_lift_is_on_the_plane`: The squiggly line is the flat plane, seen through the lift. (ch 12)
- `squiggly_boundary_is_a_flat_boundary_upstairs`: A squiggly boundary is a flat one upstairs.
- `lifted_model_changes_at_most_weight_size_times_lift_distance`: The line changes by at most the size of the weights times how far the lift moves.
- `lifted_model_slope_is_at_most_tilt_times_stretch`: Slope is tilt times stretch. (ch 12)
- `vertical_error_of_lifted_model_is_at_most_stretch_times_nearest_distance`: The sandwich, in tilt and stretch. (ch 12)
- `kernel_trick`: The kernel trick. (ch 12)
- `lift_kernel_is_symmetric`: The kernel does not care which input comes first.
- `lift_kernel_over_all_pairs_is_a_squared_length`: A kernel summed over all pairs is a squared length.
- `lift_kernel_over_all_pairs_is_at_least_zero`: A kernel from a lift is never negative.
- `any_function_is_flat_in_some_lift`: Any function is flat in some lift. (ch 12)

#### [Positions.lean](../../book/connection-to-the-shape-of-a-network/the-lift/Positions.lean): Position embeddings.

- `position_overlap_equals_sum_of_cosines_of_the_gap`: The overlap of two positions is a sum of cosines of their gap.
- `position_overlap_does_not_change_under_a_shift`: So it depends only on the gap: moving both positions along by `shift` changes nothing.
- `position_overlap_is_at_most_frequency_count`: No two positions overlap more than a position does with itself.
- `position_overlap_with_itself_equals_frequency_count`: A position's overlap with itself is the number of frequencies.
- `dot_product_after_two_turns_depends_on_angle_gap`: Rotary positions.
- `rotary_score_depends_on_position_gap`: With angles `position * frequency`, the score depends on the two positions only through their gap. (ch 55)
- `turning_keeps_the_length`: Turning a vector does not change its length.
- `relative_bias_does_not_change_under_a_shift`: A relative position bias reads only the gap, so shifting the whole sequence leaves it as it was. (ch 55)
- `learned_table_ties_no_two_positions`: A learned table ties no two positions together.

#### [RadialBasis.lean](../../book/connection-to-the-shape-of-a-network/the-lift/RadialBasis.lean): Radial basis functions: the width of a bump is its slope.

- `bump_is_greater_than_zero`: A bump is always above zero.
- `bump_is_at_most_one`: A bump is never higher than one.
- `bump_at_its_centre_equals_one`: At its centre a bump is one.
- `bump_is_the_same_on_both_sides`: A bump is the same on both sides of its centre.
- `bump_does_not_change_under_a_shift`: A bump sees only the distance between input and centre: shifting both changes nothing.
- `bump_is_the_unit_bump_squeezed`: A bump of width `width` is the unit bump, squeezed by `1 / width`. (ch 8, 12)
- `a_bump_reaches_each_label_from_its_centre_within_width_times_the_unit_reach`: From its centre, a narrower bump reaches each label sooner. (ch 12)
- `one_bump_does_not_cover_the_whole_line`: One bump does not reach every label from far away. (ch 12)
- `size_of_the_unit_bump_slope_is_at_most_one`: At every offset the size of the slope of the unit bump, `exp (-offset² / 2) * |offset|`, is at most ...
- `unit_bump_slope_is_at_most_one`: The unit bump never climbs faster than one.
- `bump_slope_is_at_most_one_over_width`: A narrow bump is a steep one.
- `bump_network_slope_is_at_most_heights_over_width`: The network is no steeper than its heights over its width.
- `vertical_error_of_bump_network_is_at_most_stretch_times_nearest_distance`: Near needs narrow or tall.
- `bump_network_is_a_lifted_model`: A radial basis network is a flat model on the lift by bumps.
- `bump_away_from_its_centre_is_small`: Away from its centre by at least `gap`, a bump is at most `exp (-(gap / width)² / 2)`.
- `table_of_small_bump_overlaps_has_a_determinant_that_is_not_zero`: The table of bump overlaps can be inverted.
- `narrow_bumps_fit_anything`: Narrow bumps fit anything.
- `bumps_fit_when_narrower_than_the_gap`: How narrow is narrow enough. (ch 12)
- `one_bump_stays_away_from_a_data_point_off_its_centre`: One bump stays away from a data point off its centre. (ch 12)
- `the_distance_to_one_bump_does_not_vanish_as_the_bump_narrows`: The distance to one bump does not vanish as the bump narrows. (ch 12)

#### [RandomFourier.lean](../../book/connection-to-the-shape-of-a-network/the-lift/RandomFourier.lean): Random Fourier features: the Fourier lift, averaged, is the Gaussian bump.

- `average_cosine_under_a_bell_curve_is_a_bump`: The average cosine under a bell curve is a bump. (ch 53)
- `random_fourier_kernel_is_the_bump_kernel`: Random Fourier features give the radial basis kernel. (ch 12, 56)

### connection-to-the-wind-tunnel/folds

#### [Bridge.lean](../../book/connection-to-the-wind-tunnel/folds/Bridge.lean): The bridge, part 1: a fold is a frequency doubling.

- `tent_keeps_the_unit_interval`: One tent layer keeps the unit interval inside the unit interval.
- `tent_layers_keep_the_unit_interval`: The wind tunnel keeps the unit interval inside the unit interval.
- `one_fold_doubles_the_angle`: One fold doubles the angle. (ch 9)
- `sine_squared_of_double_angle`: The double-angle formula for `sin²`.
- `folds_are_one_fourier_term`: `layer_count` folds are one Fourier term of frequency `2 ^ layer_count`. (ch 9)

#### [Depth.lean](../../book/connection-to-the-wind-tunnel/folds/Depth.lean): Depth multiplies the turns.

- `tent_rises_left_of_the_fold`: Left of the fold the tent rises: it doubles its input.
- `tent_falls_right_of_the_fold`: Right of the fold the tent falls: from 1 at the fold back to 0 at 1.
- `tent_layers_zigzag_on_the_grid`: Depth doubles the turns. (ch 33, 50)

#### [DepthSeparation.lean](../../book/connection-to-the-wind-tunnel/folds/DepthSeparation.lean): Depth separation: a shallow network pays one unit per turn.

- `IS_AFFINE_ON.const_mul`: A multiple of a straight line is a straight line.
- `IS_AFFINE_ON.not_zigzag`: A straight line cannot go up and come back down. (ch 33, 50)
- `sum_of_straight_lines_is_a_straight_line`: A sum of straight lines is a straight line.
- `line_crosses_zero_between_two_signs`: A line that is below zero at `input` and above zero at `middle` is zero somewhere strictly inside ...
- `a_line_with_no_zero_inside_is_nowhere_below_zero`: A line with no zero strictly inside a stretch, and above zero at a point inside, is nowhere below ...
- `relu_unit_is_straight_away_from_its_kink`: A ReLU unit is straight away from its kink. (ch 33)
- `a_network_with_no_kink_inside_a_stretch_is_a_straight_line_there`: If no unit has its kink strictly inside a stretch, the network is a straight line on the whole ...
- `every_up_and_down_holds_a_kink`: Every up-and-down holds a kink. (ch 33, 50)
- `separate_stretches_with_a_kink_take_separate_units`: Separate stretches take separate units.
- `one_unit_per_turn`: One unit per turn. (ch 33, 50)
- `grid_points_come_in_increasing_order`: The grid points `0, 1 / cells, 2 / cells, ...` with `cells = 2 ^ (layer_count + 1)` come in ...
- `a_network_near_the_tent_is_below_one_half_at_even_grid_points`: At an even grid point the tent layers give 0, so a network within one half of them is below one ...
- `a_network_near_the_tent_is_above_one_half_at_odd_grid_points`: At an odd grid point the tent layers give 1, so a network within one half of them is above one half ...
- `depth_separation`: Depth separation. (ch 9, 33)
- `evaluate_shallow_network_with_negated_gains`: Changing the sign of every output weight changes the sign of the output.
- `shallow_network_is_continuous`: A network with one hidden layer is continuous: a small change of the input makes a small change of ...
- `two_crossings_hold_a_kink_between_them`: Between two crossings of a level there is a kink. (ch 33)
- `the_network_is_off_the_level_at_every_checkpoint`: A network that is below the level at every even checkpoint and above it at every odd one is never ...
- `the_network_crosses_the_level_inside_every_step`: In every step the network crosses the level, strictly inside the step: it is continuous, and below ...
- `points_picked_one_inside_each_step_come_in_order`: Points picked one inside each step of an increasing run come in the order of the steps.
- `one_unit_per_crossing_less_one`: One unit per crossing, less one. (ch 33, 50)
- `depth_separation_one_unit_per_inner_grid_point`: Depth separation, counted by crossings. (ch 33)

#### [NarrowChain.lean](../../book/connection-to-the-wind-tunnel/folds/NarrowChain.lean): The tunnel that cannot turn.

- `narrow_layer_never_turns`: A single one-neuron layer never turns.
- `NEVER_TURNS.chain_never_turns`: Chaining two functions that never turn gives a function that never turns.
- `narrow_chain_never_turns`: A one-neuron-per-layer network never turns, whatever its depth and weights.
- `NEVER_TURNS.middle_output_is_between_the_outer_two`: What "never turns" means for three inputs in a row: the middle output lies between the outer two.

#### [TentCloser.lean](../../book/connection-to-the-wind-tunnel/folds/TentCloser.lean): A network for which the conjecture is true.

- `a_left_half_input_is_answered_at_half_the_folded_answer`: A left-half input is answered at half the folded answer.
- `a_right_half_input_is_answered_at_the_mirror_of_half_the_folded_answer`: A right-half input is answered at the mirror of half the folded answer.
- `tent_layers_cover_within_one_over_two_to_the_layers`: Each fold halves the distance. (ch 9)
- `nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`: More layers, closer. (ch 9, 33)

#### [TentWave.lean](../../book/connection-to-the-wind-tunnel/folds/TentWave.lean): The tent network is an instance of the squiggly line theorem for any function.

- `tent_wave_ignores_a_whole_number_shift`: Adding a whole number to the input does not change the tent wave.
- `tent_wave_repeats_every_whole_number`: The tent wave repeats every whole number.
- `tent_wave_is_even`: The tent wave is even: it has the same value at `-input` and `input`.
- `tent_wave_near_zero`: Within half a step of zero, the nearest whole number is zero: the tent wave is twice the size of ...
- `tent_wave_is_the_tent_on_the_unit_interval`: On the unit interval the tent wave is the tent of `Depth.lean`. (ch 9)
- `tent_layers_are_the_tent_wave_at_a_scaled_input`: Depth is a squeeze by a power of two. (ch 9)
- `tent_wave_has_slope_at_most_two`: Steeper.
- `shifted_tent_wave_covers_the_unit_interval_within_half_a_period`: Closer.
- `tent_wave_profile_is_continuous`: The profile of the tent wave is continuous, so its distribution is defined.
- `random_tent_wave_is_the_tent_wave_shifted`: A draw of the random tent wave is the tent wave shifted by a real number.
- `the_tent_wave_meets_the_conditions_of_the_theorem`: The tent wave meets the three conditions of the theorem for any function. (ch 8, 9, 33, 50)
- `tent_layers_are_the_tent_wave_squeezed`: The tent network is a draw of the squeezed tent wave. (ch 9)
- `tent_layers_fit_any_target_after_a_small_warp`: A small shift of the input fits any target. (ch 9, 33)

#### [UniversalApproximation.lean](../../book/connection-to-the-wind-tunnel/folds/UniversalApproximation.lean): Universal approximation, and what it costs.

- `ramp_is_zero_before_its_piece`: Before its piece, a ramp is zero.
- `ramp_rises_inside_its_piece`: Inside its piece, a ramp rises with slope one.
- `ramp_stays_at_full_height_after_its_piece`: After its piece, a ramp stays at its full height.
- `slope_nonneg`: A slope bound is never negative.
- `adding_one_more_ramp`: Adding one more ramp.
- `the_model_moves_little_from_the_last_grid_point`: The model changes by at most one piece width of slope from the last grid point to an input inside ...
- `the_model_moves_little_across_one_piece`: The model changes by at most one piece width of slope across one piece.
- `the_new_ramp_adds_little_inside_its_piece`: Part of the way across the new piece, the new ramp adds at most one piece width of slope.
- `the_network_is_close_inside_the_new_piece`: Inside the new piece the network stays within two piece widths of slope of the model.
- `ramps_follow_the_function_piece_by_piece`: Piece by piece. (ch 33)
- `relu_network_close`: A network of `2 * piece_count` units is within `2 * slope_limit / piece_count` of `model`. (ch 33)
- `universal_approximation`: Universal approximation. (ch 33)

### connection-to-the-wind-tunnel/fourier-and-relu-bridge

#### [Kernel.lean](../../book/connection-to-the-wind-tunnel/fourier-and-relu-bridge/Kernel.lean): The bridge, part 2: for training, a model is its kernel.

- `gradient_step_changes_residual_by_the_kernel`: Gradient descent sees only the kernel. (ch 11)
- `length_of_pulled_back_solution_depends_on_kernel_only`: The squared length of `A† K⁻¹ residual` is `⟪K⁻¹ residual, residual⟫`: it depends on the kernel ...
- `pulled_back_solution_is_at_most_as_long_as_any_move_with_that_change`: The move along the features is the shortest.
- `travel_depends_on_the_kernel_only`: Travel sees only the kernel. (ch 10)
- `same_kernel_gives_same_training_path`: Same kernel, same training path. (ch 8, 10, 11, 43, 62)
- `same_kernel_gives_same_travel`: Same kernel, same travel. (ch 10, 11, 43)

### connection-to-the-wind-tunnel/wind-tunnel-and-polarizers

#### [ExchangeRate.lean](../../book/connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/ExchangeRate.lean): Parameter distance is loss, at an exchange rate.

- `HAS_TIGHT_FEATURES.pulling_back_scales_the_squared_length`: Pulling a vector back to weight space scales its squared length by `squared_length`.
- `HAS_TIGHT_FEATURES.outputs_change_at_most_root_of_squared_length_times_step`: A move of size `‖step‖` in parameter space changes the outputs by at most `√squared_length ‖step‖`.
- `HAS_TIGHT_FEATURES.travel_equals_residual_over_root_of_squared_length`: The exchange rate. (ch 10)
- `HAS_TIGHT_FEATURES.travel_equals_residual_for_orthonormal_features`: Parameter space is data space. (ch 10)
- `training_changes_the_slope_by_at_most_the_travel_times_the_slope_of_the_features`: Training changes the slope of a model by at most the travel times the slope of its features. (ch 10)

#### [LinearModel.lean](../../book/connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/LinearModel.lean): Where "a bigger model starts closer" is true: parameter space.

- `residual_along_the_path_is_a_share_of_the_start`: Every model walks the same loss curve. (ch 10)
- `residual_size_falls_in_a_straight_line`: The size of the residual falls in a straight line along the path to a fit.
- `fraction_of_the_path_is_that_fraction_of_the_distance`: A fraction of the way along the path is that fraction of the whole distance away from the start.
- `budget_of_travel_buys_its_share_of_the_loss`: Loss gap = distance × steepness. (ch 10)
- `more_weights_never_move_the_fit_away`: More weights never move the fit away. (ch 10, 62)

#### [Polarizer.lean](../../book/connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/Polarizer.lean): ReLU as a polarizer with a wide opening.

- `relu_moves_to_the_nearest_number_that_is_not_negative`: On the number line, ReLU moves a number to the nearest number that is not negative: no other such ...
- `relu_is_a_projection_onto_the_quadrant`: ReLU is a projection. (ch 13)
- `fan_presses_a_bird_turned_by_up_to_a_half_turn_onto_the_edge`: A bird on the edge, turned clockwise by at most 180° and passed through ReLU, is on the edge again.
- `fan_keeps_cosine_of_a_turn_up_to_a_quarter`: Malus's law.
- `fan_blocks_a_turn_beyond_a_quarter`: Crossed polarizers.
- `many_small_turns_keep_cosine_to_the_power`: Many small turns.
- `half_turn_in_many_steps_keeps_almost_everything`: The three-polarizer effect.

### connection-to-transformers/a-state-instead-of-a-context

#### [ChronoGate.lean](../../book/connection-to-transformers/a-state-instead-of-a-context/ChronoGate.lean)

- `ChronoGate.one_minus_the_chrono_gate_is_one_over_one_plus_the_draw`: With that bias, one minus the gate is one over one plus `u`.
- `ChronoGate.chrono_gates_are_within_one_over_the_span_of_one`: Every draw leaves one minus the gate between one over the longest span and one half, and it is at ... (ch 59)
- `ChronoGate.the_draws_that_remember_form_a_stretch_of_known_length`: The draws whose gate is within one over `step_count` of one form a stretch of length ... (ch 59)
- `ChronoGate.the_chrono_gate_for_a_span_keeps_about_one_over_e_after_that_many_steps`: The unit drawn at `u = step_count - 1` keeps between `exp (-step_count / (step_count - 1))` and ... (ch 59)

#### [RecurrentRate.lean](../../book/connection-to-transformers/a-state-instead-of-a-context/RecurrentRate.lean)

- `RecurrentRate.a_step_with_slope_above_one_in_size_moves_nearby_weights_away`: A step of gradient descent whose slope at the target is larger than 1 in size pushes every weight ...
- `RecurrentRate.a_step_with_slope_below_one_in_size_moves_nearby_weights_closer`: A step of gradient descent whose slope at the target is smaller than 1 in size brings every weight ...
- `RecurrentRate.the_slope_of_a_gradient_step_at_an_exact_fit_is_one_minus_rate_times_curvature`: The slope, at the target, of one gradient step on half the squared error of any output with a ...
- `RecurrentRate.a_recurrent_weight_is_stable_below_two_over_the_squared_slope_of_its_power_and_unstable_above`: The largest learning rate of one recurrent weight is two over the square of the number of steps ... (ch 59)
- `RecurrentRate.step_count_times_gate_power_times_one_minus_gate_is_at_most_one`: The number of steps times a gate to that power times one minus the gate is at most one. (ch 59)
- `RecurrentRate.the_bias_of_a_forget_gate_is_stable_at_every_rate_below_two_whatever_the_number_of_steps`: The bias of a forget gate can be trained at any learning rate below two, whatever the number of ... (ch 59)

### connection-to-transformers/attending-to-less

#### [LongContext.lean](../../book/connection-to-transformers/attending-to-less/LongContext.lean): Long context: two bounds that need no new model.

- `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`: Dropping tokens. (ch 55, 56, 58)
- `causal_attention_layer_is_causal`: A causal attention layer is causal. (ch 57)
- `a_stack_of_causal_layers_is_causal`: A stack of causal layers is causal. (ch 57)
- `stored_outputs_stay_right_when_tokens_are_added`: The key-value cache is right. (ch 57)

### connection-to-transformers/keeping-what-was-computed

#### [LongContextState.lean](../../book/connection-to-transformers/keeping-what-was-computed/LongContextState.lean): Long context: putting less in, and carrying a state.

- `merged_token_carries_the_weights_of_the_group`: The weight of the merged token is the sum of the weights of the group. (ch 57)
- `merged_context_has_the_same_total`: The two softmax denominators are the same number: the tokens of the group and the one merged token ...
- `merged_token_gets_the_shares_of_the_group`: The merged token gets the shares of the group.
- `merging_tokens_with_the_same_value_keeps_the_output`: Merging tokens with the same value. (ch 57, 60)
- `two_tokens_with_the_same_value_merge_into_one`: Two stored tokens with the same value are one token that carries both weights. (ch 57)
- `summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps`: A summary loses nothing when the answer depends only on what it keeps. (ch 58)
- `two_contexts_get_the_same_summary_when_there_are_too_few_summaries`: Two contexts with the same summary. (ch 58)
- `two_contexts_get_the_same_summary_when_the_summary_is_too_short_in_bits`: A summary of `bit_count` bits. (ch 58)
- `confused_contexts_with_different_answers_cannot_both_be_answered`: Contexts with the same summary cannot both be answered. (ch 58)
- `at_most_one_context_per_summary_can_be_recovered`: At most one context for each summary can be recovered. (ch 58)
- `remembering_a_difference_bounds_the_total_gate_shortfall`: Remembering needs the gates to be nearly open. (ch 59)
- `a_constant_gate_must_be_within_log_over_step_count_of_one`: A constant gate. (ch 59)
- `a_constant_gate_must_be_at_least_the_root_of_the_threshold`: A constant gate is at least the root of the threshold. (ch 59)
- `the_root_gate_remembers_exactly_the_threshold`: The root is exactly enough. (ch 59)
- `the_shortfall_of_the_root_gate_is_between_two_log_bounds`: What "about `1 / step_count`" means. (ch 59)
- `position_is_read_when_it_is_earlier_and_at_most_one_segment_back`: One layer. (ch 59)
- `carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`: The reach of a carried cache. (ch 59)
- `carried_cache_reaches_everything_within_layer_count_times_segment_length`: Everything within `layer_count * segment_length` is reached. (ch 59)
- `carried_cache_reach_is_less_than_layer_count_plus_one_segments`: Nothing further than `layer_count + 1` segments back is reached. (ch 59)
- `carried_cache_stack_reads_only_its_reach`: What the reach means for the output. (ch 59)

### connection-to-transformers/looped-transformers

#### [LoopedAttention.lean](../../book/connection-to-transformers/looped-transformers/LoopedAttention.lean): Looped attention whose scores depend on the tokens.

- `softmax_weights_are_not_negative_and_add_to_one`: (no doc comment)
- `softmax_weights_change_by_at_most_the_largest_change_of_a_score`: The softmax weights change, summed, by at most the largest change of a score.
- `mixed_attention_with_token_scores_moves_states_at_most_the_factor_times_apart`: With the input mixed back in, looped attention with token-dependent scores shrinks while ...
- `mixed_attention_with_token_scores_can_spread_two_states`: Past that bound the layer can spread two states.

#### [LoopedNetworks.lean](../../book/connection-to-transformers/looped-transformers/LoopedNetworks.lean): Looped networks: one layer used again and again, as in a looped transformer.

- `loop_is_a_stack_of_copies_of_one_layer`: A loop is a stack with tied weights. (ch 9)
- `loop_with_a_step_counter_runs_the_later_layers`: The loop with a counter, started part of the way through the stack.
- `a_stack_is_a_loop_with_a_step_counter`: A stack is a loop with a step counter.
- `tent_loop_zigzags_on_the_grid`: The tent in a loop. (ch 9)
- `tent_loop_outgrows_any_squiggles_per_parameter`: No fixed number of squiggles per parameter holds a loop.
- `the_tent_loop_is_a_draw_of_the_squeezed_tent_wave`: The tent loop is a draw of the squeezed tent wave.
- `the_tent_loop_fits_any_target_after_a_small_warp`: A small shift of the input lets the tent loop fit any target.
- `parabola_is_a_quarter_of_the_tent_plus_a_quarter_of_the_parabola_of_the_tent`: The parabola is a quarter of the tent plus a quarter of the parabola of the tent.
- `retained_tent_loops_with_weights_one_over_four_to_the_loop_leave_the_parabola_of_the_last_output`: The retained loops, with weights one over four to the loop, leave the parabola of the last output.
- `retained_tent_loops_fit_the_parabola_within_one_over_four_to_the_loops_plus_one`: The retained tent loops fit the parabola within one over four to the loops plus one.
- `tent_is_the_same_at_mirrored_inputs`: The tent gives the same output at `x` and at `1 - x`.
- `every_tent_loop_output_is_the_same_at_mirrored_inputs`: After one loop or more, the tent loop gives the same output at `x` and at `1 - x`: the first fold ...
- `readout_of_retained_tent_loops_is_the_same_at_mirrored_inputs`: Whatever the weights, the readout of the retained tent loops is the same at `x` and at `1 - x`.
- `readout_of_retained_tent_loops_misses_a_target_by_half_its_mirror_gap`: The retained tent loops are not a full series of waves: they miss a target by half its mirror gap.
- `scaling_the_retained_outputs_does_not_change_what_a_readout_can_reach`: Scaling the retained outputs does not change what a readout can reach.
- `each_loop_multiplies_the_distance_to_the_answer_by_the_shrink_factor`: Each loop multiplies the distance to the answer by the shrink factor. (ch 9)
- `last_step_bounds_the_distance_to_the_answer`: A stopping rule.
- `looped_answer_slope_is_at_most_input_slope_over_one_minus_shrink_factor`: The looped answer has a slope limit that the loop count does not enter.
- `mixing_the_input_back_in_makes_a_shrinking_loop`: Mixing the input back in makes a shrinking loop.

### connection-to-transformers/positions-that-carry-over

#### [LongContextBounds.lean](../../book/connection-to-transformers/positions-that-carry-over/LongContextBounds.lean): Long context: five bounds, with the plain English in

- `copies_and_one_raised_copy_have_the_same_total`: The two softmax denominators are the same number: `copy_count` copies of `exp repeated_score` are ... (ch 60)
- `repeated_token_gets_the_share_of_one_copy_with_log_added`: A token repeated `copy_count` times. (ch 60)
- `repeated_token_gives_the_output_of_one_copy_with_log_added`: The output is the same. (ch 60)
- `far_tokens_get_a_share_that_falls_geometrically`: A penalty on distance. (ch 55)
- `reading_only_near_tokens_is_close_to_reading_all`: Reading only the near tokens. (ch 55, 56)
- `relative_head_does_not_change_under_a_shift`: One head, shifted. (ch 55)
- `relative_attention_layer_does_not_change_under_a_shift`: A layer with relative scores, shifted. (ch 55)
- `window_moves_with_the_shift`: A window moves with the shift. (ch 55)
- `causal_head_reads_the_positions_up_to_its_own`: The causal head of `../attending-to-less/LongContext.lean` is this head over the positions ...
- `reached_after_one_more_layer`: A position is reached after one more layer when it was reached below, or by a position that the ...
- `position_is_in_its_own_reach`: A position always reaches itself.
- `masked_stack_reads_only_its_reach`: The reach is a real bound. (ch 56)
- `global_token_reaches_every_position_in_two_layers`: Any two tokens are two layers apart. (ch 56)
- `one_layer_does_not_reach_a_third_position`: One layer is not enough. (ch 56)
- `doubling_gaps_reach_exactly_a_power_of_two`: The reach of doubling gaps. (ch 56)
- `doubling_gap_stack_reads_only_its_window`: What the reach means for the output. (ch 56)

#### [LongContextPositions.lean](../../book/connection-to-transformers/positions-that-carry-over/LongContextPositions.lean): Long context: stretched positions, slow clocks, and attention as random waves.

- `stretched_positions_put_every_gap_inside_the_trained_range`: Every gap inside the trained range. (ch 55)
- `stretched_positions_stay_inside_the_trained_range`: A position of the new range, `0` to `new_length`, is stretched into the trained range, `0` to ... (ch 55)
- `stretching_positions_slows_every_clock`: Stretching is slowing every clock. (ch 55)
- `stretched_position_code_is_less_steep`: The code of a stretched position is less steep. (ch 55)
- `telling_neighbours_apart_takes_more_slope_after_stretching`: The price of telling neighbours apart. (ch 55)
- `fast_clock_shows_every_phase_inside_the_trained_range`: A fast clock has shown every phase. (ch 55)
- `slow_clock_misses_a_phase_inside_the_trained_range`: A slow clock has not. (ch 55)
- `stretched_clock_shows_only_phases_seen_in_training`: After stretching, no clock shows a new phase. (ch 55)
- `fast_clock_covers_its_band_within_the_trained_length`: The coverage form. (ch 55)
- `attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total`: Attention as random waves, one wave of the distance. (ch 55, 56)
- `average_cosine_of_a_random_direction_is_a_bump`: The average of `cos (frequency vector . direction)` over the standard bell curve of a space is ...
- `attention_weight_is_the_average_of_random_query_and_key_waves_over_their_total`: Attention as random waves, a wave of the query times a wave of the key. (ch 56)

### connection-to-transformers/test-time-compute

#### [Averaging.lean](../../book/connection-to-transformers/test-time-compute/Averaging.lean): Averages: ensembles, weight averaging, and the ideal denoiser.

- `weighted_squared_distance_to_a_centre_expanded`: Expand the weighted squared distance of the predictions to a center. (ch 38)
- `error_of_the_average_equals_average_error_minus_spread`: The error of the average is the average error minus the spread. (ch 38)
- `ensemble_error_is_at_most_average_member_error`: An ensemble is at least as good as its members are on average. (ch 38, 58)
- `average_slope_is_at_most_steepest_member`: An average is no steeper than its steepest member. (ch 38)
- `averaging_weights_is_averaging_lines`: Averaging weights is averaging lines, for a model linear in its weights. (ch 38)
- `averaged_weights_error_is_at_most_average_member_error`: Averaged weights are at least as good as the members are on average. (ch 38)
- `offsets_from_the_weighted_mean_cancel`: With shares that add to one, the points' offsets from their weighted mean cancel out. (ch 38)
- `weighted_square_splits_around_any_middle`: One weighted squared distance, split around a `middle` point, is the distance to the middle, plus a ...
- `weighted_squared_distance_splits_at_the_mean`: The weighted squared distance to any point `target` splits into the weighted squared distance to ... (ch 38)
- `weighted_mean_is_the_best_single_guess`: The weighted mean is the best single guess. (ch 38, 41)
- `ideal_denoiser_equals_weighted_mean_of_examples`: The ideal denoiser is the mean of the examples with softmax shares. (ch 38)
- `ideal_denoiser_is_the_best_guess`: No other guess is better. (ch 38)
- `ideal_denoiser_stays_inside_the_examples`: The ideal denoiser only averages its training set. (ch 38)

#### [TestTimeCompute.lean](../../book/connection-to-transformers/test-time-compute/TestTimeCompute.lean): Test-time compute: what more samples buy.

- `averaging_correlated_samples_stalls_at_the_shared_part`: Averaging correlated samples stalls at the shared part.
- `average_of_samples_keeps_the_bias_and_divides_the_noise_by_the_count`: Averaging samples keeps the bias and divides the noise by the count.
- `averaging_samples_never_gets_below_the_bias`: Averaging never gets below the bias.
- `doubling_the_samples_halves_the_noise_part`: Doubling the samples halves the noise part.
- `sample_count_for_a_target_noise_part`: How many samples a target needs.
- `chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries`: The chance that every try fails.
- `chance_that_every_try_fails_falls_geometrically`: The chance that every try fails falls geometrically.
- `enough_tries_make_failure_as_rare_as_wanted`: Enough tries make failure as rare as wanted.
- `questions_of_mixed_difficulty_fail_more_often_than_the_average_chance_says`: Questions of mixed difficulty fail more often than the average chance says.
- `majority_of_three_beats_one_sample_exactly_when_one_sample_beats_a_coin`: A vote of three helps exactly when one sample beats a coin.

#### [TestTimeOpen.lean](../../book/connection-to-transformers/test-time-compute/TestTimeOpen.lean): Test-time compute: three things `TestTimeCompute.lean` left open.

- `majority_of_any_number_of_samples_is_wrong_with_chance_at_most_hoeffding`: A vote of `vote_count` samples that each beat a coin is wrong with a chance that falls ...
- `qualities_and_noises_are_jointly_gaussian`: One coordinate of the draw, as a number that is Gaussian with the others.
- `average_product_of_two_coordinates_of_the_draw`: Two coordinates of the draw have the average product 1 when they are the same coordinate and 0 ...
- `quality_of_the_pick_averages_to_its_score_over_one_plus_noise_squared`: A noisy checker on bell-curve numbers keeps the share `1 / (1 + τ²)` of the score of its pick.
- `scores_are_bell_curve_numbers_drawn_apart_and_stretched`: The scores have the law of bell-curve numbers drawn apart and stretched by `√(1 + noise_size²)`.
- `best_of_a_noisy_checker_averages_to_the_exact_best_over_root_of_one_plus_noise_squared`: The best of the noisy checker is the best of an exact one, shrunk by `1 / √(1 + noise_size²)`.
- `one_more_loop_per_sample_pays_exactly_while_it_removes_more_than_the_noise_it_adds`: One more loop per sample pays exactly while what it removes is more than the noise it lets back in.

#### [TurnsAtTestTime.lean](../../book/connection-to-transformers/test-time-compute/TurnsAtTestTime.lean)

- `TurnsAtTestTime.a_vote_can_change_its_answer_more_often_than_any_voter`: A vote of three answers that each change once can change three times.
- `TurnsAtTestTime.a_checker_over_flat_samples_follows_any_curve`: With the flat samples `0, 1/count, ..., 1` and a checker that keeps the nearest, the answer is ...
- `TurnsAtTestTime.an_average_of_curves_with_no_turn_can_turn_twice`: An average of a curve that only rises and a curve that only falls can turn twice.

### connection-to-transformers/thinned-keys

#### [ThinnedKeys.lean](../../book/connection-to-transformers/thinned-keys/ThinnedKeys.lean): Thinning the keys of a continuous score.

- `nearby_scores_give_nearby_shares`: Nearby scores, nearby shares.
- `nearby_scores_move_the_average_by_at_most`: Nearby scores move the output a little.
- `moving_the_keys_moves_the_output_by_at_most`: Moving the keys. (ch 61)
- `keys_at_one_position_merge_into_one`: Keys at one position merge into one. (ch 61)

### details-travel/travel-loss

#### [TravelLoss.lean](../../book/details-travel/travel-loss/TravelLoss.lean): A loss that measures travel.

- `travel_loss_equals_travel_squared`: The travel loss is the travel, squared. (ch 7)
- `travel_loss_does_not_read_one_input_at_a_time`: The travel loss does not read one input at a time. (ch 7)
- `more_features_never_lengthen_the_trip`: More features never lengthen the trip.
- `start_and_its_mirror_average_to_zero_start_plus_start`: A start and its mirror image.
- `start_and_its_mirror_travel_no_less_on_average_than_the_zero_start`: A start and its mirror image travel no less, on average, than the zero start.

### fundamentals-adam-adamw-and-clipping/adam-and-clipping

#### [AdamMemory.lean](../../book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamMemory.lean): # Adam with memory, decay inside and outside, and rounding a deep stack

- `two_adam_runs_whose_pulls_differ_by_a_positive_factor_have_the_same_weights`: Two runs whose pulls differ by one positive factor have the same weights.
- `adam_with_memory_and_no_eps_does_not_see_a_rescaling_of_the_loss`: Adam with memory and `eps = 0` does not see a rescaling of the loss. (ch 24)
- `with_the_decay_inside_the_gradient_scaling_the_loss_is_dividing_the_decay`: With the decay inside the gradient, scaling the loss is dividing the decay. (ch 24)
- `decoupled_decay_with_memory_does_not_see_a_rescaling_of_the_loss`: Decoupled decay is not rescaled. (ch 24)
- `with_the_decay_inside_two_loss_scales_can_step_in_opposite_directions`: With the decay inside, two loss scales can step in opposite directions. (ch 24)
- `rounding_every_layer_of_a_deep_stack_moves_the_output_by_at_most_each_error_times_the_later_slopes`: Rounding every layer of a deep stack moves the output by at most each error times the later slopes. (ch 24)
- `rounding_a_matrix_before_a_fold_changes_the_layer_by_at_most_the_change_times_the_input`: What rounding one matrix changes is at most the size of the change times the size of the layer's ... (ch 24)

#### [AdamW.lean](../../book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamW.lean): AdamW: weight decay inside Adam's rescaling, and outside it.

- `decay_inside_adam_is_rescaled_away`: Inside Adam, the strength of the decay is rescaled away. (ch 24)
- `decay_inside_adam_moves_every_weight_alike`: With no gradient from the loss, decay inside Adam moves every weight toward zero by the same ... (ch 24)
- `scaling_the_loss_inside_adam_is_scaling_the_decay`: Inside Adam, making the loss `scale` times larger is the same as making the decay `scale` times ... (ch 24)
- `adamw_shrinks_then_steps`: AdamW shrinks, then steps. (ch 24)
- `adamw_with_no_gradient_shrinks_every_weight`: With no gradient from the loss, AdamW shrinks every weight at the same rate. (ch 24)
- `adamw_with_no_gradient_after_many_steps`: After `step_count` such steps a weight is `(1 - learning_rate * decay) ^ step_count` of what it was. (ch 24)
- `adamw_decay_does_not_depend_on_loss_scale`: AdamW does not care how large the loss is: its decay keeps its strength. (ch 24)

#### [AdamWeakDirections.lean](../../book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/AdamWeakDirections.lean)

- `AdamWeakDirections.sign_steps_move_by_the_rate_each_step_whatever_the_strength`: Until it arrives, the sign step has moved exactly the number of steps times the rate, whatever the ...
- `AdamWeakDirections.sign_steps_move_a_weak_weight_further_than_gradient_descent`: A weak direction that is one of the weights: the sign step has moved further than gradient descent ... (ch 24)
- `AdamWeakDirections.sign_steps_leave_a_turned_weak_direction_where_it_was`: A weak direction that is not one of the weights: while the strong part of the gradient is the ... (ch 24)

#### [StepRules.lean](../../book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/StepRules.lean): Rules for the step: Adam, clipping, a subspace, rounding.

- `adam_step_is_the_sign_of_the_gradient`: The step is the sign of the gradient. (ch 24)
- `adam_step_ignores_the_loss_scale`: Multiplying the loss by a positive number changes nothing. (ch 24)
- `adam_moves_every_coordinate_the_same_distance`: Every coordinate with a gradient moves the same distance. (ch 24)
- `sign_step_closes_a_gap_by_the_learning_rate`: A gap closes by `learning_rate` per step, whatever the strength. (ch 24)
- `clipped_gradient_is_at_most_the_limit`: A clipped gradient is no longer than the limit. (ch 24)
- `gradient_within_the_limit_is_left_alone`: A gradient within the limit is left alone. (ch 24)
- `clipping_caps_the_travel`: Clipping caps the travel. (ch 24)
- `confining_the_weights_never_shortens_the_trip`: Confining the weights never shortens the trip. (ch 24)
- `lifted_model_is_additive_in_its_weights`: The model is additive in its weights: the output for summed weights is the sum of the outputs.
- `rounding_moves_each_output_a_little`: Rounding moves each output by at most the rounding error times the size of the features. (ch 24)
- `rounding_changes_the_slope_a_little`: Rounding changes the slope by at most the rounding error times the stretch of the lift. (ch 24)

### fundamentals-adam-adamw-and-clipping/step-rules

#### [StepRulesTravel.lean](../../book/fundamentals-adam-adamw-and-clipping/step-rules/StepRulesTravel.lean): How far the step rules can move the weights: four statements for the page

- `adam_with_no_memory_ignores_clipping`: Adam with no memory ignores clipping.
- `adam_step_is_at_most_one_in_size`: One coordinate of a memoryless Adam step is at most one in size.
- `adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count`: Adam's travel.
- `clipped_steps_needed_for_a_distance`: Clipped steps needed for a distance.
- `every_fit_is_at_least_the_travel_away`: Every fit is at least the travel away.

### fundamentals-attention/attention

#### [Attention.lean](../../book/fundamentals-attention/attention/Attention.lean): Attention: a weighted average, and one step of training.

- `attention_stays_inside_a_region_with_no_dents`: Attention averages. (ch 37)
- `attention_output_lies_among_the_values`: The output lies among the values. (ch 37, 38, 56)
- `attention_keeps_merged_tokens_merged`: Merged stays merged.
- `equal_scores_give_equal_shares`: With equal scores every token gets the same share.
- `attention_with_equal_scores_is_the_plain_average`: With equal scores, attention is the plain average. (ch 38)
- `attention_alone_never_spreads_the_tokens`: Attention alone never spreads the tokens. (ch 37)
- `one_gradient_step_from_zero_weights`: One step of gradient descent from zero weights predicts, at a new input with features ... (ch 37)
- `one_gradient_step_is_a_linear_attention_head`: In-context learning. (ch 16, 37)
- `further_gradient_step_is_a_head_that_reads_the_errors`: A further layer reads the errors. (ch 37)

#### [AttentionRate.lean](../../book/fundamentals-attention/attention/AttentionRate.lean): How fast attention merges the tokens.

- `two_weighted_averages_are_close`: Two weighted averages whose weights all sit above a common floor differ by at most the part they do ...
- `two_weighted_averages_differ_by_at_most_the_spread`: The same, for the size of the difference. (ch 37, 39)
- `two_shrinkings_by_a_bound_and_one_growth_leave_one_shrinking`: The floor `exp (-2 * score_bound)` times the largest possible total `token_count * exp score_bound` ...
- `every_token_gets_a_share`: Every token gets a share. (ch 37, 56, 58)
- `one_attention_layer_shrinks_the_spread`: One layer shrinks the spread. (ch 37)
- `one_attention_layer_narrows_the_range_of_the_tokens`: One layer narrows the range.
- `the_range_of_the_tokens_shrinks_geometrically_with_depth`: The range after many layers.
- `depth_merges_the_tokens_at_a_geometric_rate`: Depth merges the tokens at a geometric rate. (ch 16, 37)

### fundamentals-attention/attention-one-step-of-training

#### [AttentionHeads.lean](../../book/fundamentals-attention/attention-one-step-of-training/AttentionHeads.lean): What one attention head can and cannot do: four statements for the page

- `attention_with_a_halved_skip_still_merges_the_tokens`: A halved skip slows the merging and does not stop it.
- `a_lead_of_temperature_times_a_log_gives_the_top_score_all_but_the_miss`: The lead that a pick needs.
- `a_stack_of_linear_heads_is_gradient_descent_from_zero`: A stack of linear heads is gradient descent.
- `the_smaller_of_two_crossed_products_is_at_most_a_quarter`: The smaller of two crossed products is at most a quarter.
- `covariance_of_two_bounded_lists_is_at_most_a_quarter_of_the_ranges`: A covariance is at most a quarter of the product of the ranges.
- `slope_of_a_head_is_the_score_size_times_a_covariance`: The slope of a head is a covariance.
- `slope_of_a_head_is_at_most_score_size_times_a_quarter_of_the_ranges`: How steep a head can be.

#### [BestStep.lean](../../book/fundamentals-attention/attention-one-step-of-training/BestStep.lean): # The best rate of one linear head on in-context regression is `1 / (n + d + 1)`

- `a_coordinate_of_a_drawn_vector_has_fourth_power`: (no doc comment)
- `the_mean_of_a_function_of_one_coordinate`: (no doc comment)
- `the_mean_of_a_product_of_two_coordinates_splits`: The mean of a product of powers of two different coordinates splits.
- `the_mean_square_of_a_weighted_sum_of_drawn_numbers_is_the_sum_of_the_squared_weights`: The mean square of a weighted sum of drawn numbers is the sum of the squared weights.
- `the_mean_square_of_query_times_matrix_times_weights_is_the_sum_of_squared_entries`: The mean square of `query · M weights` is the sum of the squared entries of `M`.
- `the_error_of_a_linear_head_is_the_query_times_a_matrix_times_the_weights`: The error of a linear head is the query times a matrix times the weights.
- `a_product_of_two_drawn_numbers_has_second_power`: A product of two drawn numbers of one example has a square that can be averaged.
- `the_mean_square_of_an_entry_of_the_prompt_gram_matrix`: The mean and the mean square of an entry of the prompt's Gram matrix.
- `the_mean_error_of_a_linear_head_is_a_parabola_in_its_rate`: The mean error of one linear head is a parabola in its rate.
- `no_rate_of_a_linear_head_beats_one_over_examples_plus_width_plus_one`: No rate of a linear head beats `1 / (examples + width + 1)`, and the error there is ...
- `the_standard_bell_curve_has_mean_zero_variance_one_and_fourth_moment_three`: The standard bell curve is such a law: mean 0, variance 1, fourth moment 3.

#### [Crossings.lean](../../book/fundamentals-attention/attention-one-step-of-training/Crossings.lean): # A one-head layer crosses a level at most `tokens - 1` times

- `a_sum_of_exponentials_has_fewer_zeros_than_terms`: A sum of exponentials has fewer zeros than terms, unless every weight is zero.
- `a_one_head_layer_crosses_a_level_fewer_times_than_it_has_tokens`: A one-head layer crosses a level fewer times than it has tokens.

#### [HardChoices.lean](../../book/fundamentals-attention/attention-one-step-of-training/HardChoices.lean): Hard choices: the straight-through trick, a cold softmax, and Hopfield recall.

- `hard_step_sends_no_gradient_back`: A hard step sends no gradient back. (ch 40)
- `straight_through_forward_is_the_hard_step`: Forward, it is the hard step. (ch 40)
- `straight_through_backward_has_the_stand_in_slope`: Backward, it has the slope of the stand-in. (ch 40)
- `what_one_share_misses_is_what_the_others_hold`: What one share of a softmax misses of the whole is what the others hold.
- `a_score_far_behind_the_top_has_a_small_share`: A score that is `gap` behind the top score has a share of at most `exp (-gap / temperature)`.
- `cold_softmax_picks_the_top_score`: A cold softmax picks the top score. (ch 16, 40, 58)
- `recall_is_the_ideal_denoiser_when_the_shares_are_the_same`: If overlap scores and squared-distance scores give the same shares, the recall is the ideal ...
- `hopfield_recall_equals_ideal_denoiser`: Hopfield recall is the ideal denoiser. (ch 40)
- `hopfield_recall_equals_ideal_denoiser_for_any_state`: Hopfield recall is the ideal denoiser, for a state of any length. (ch 40)

#### [MarkovChains.lean](../../book/fundamentals-attention/attention-one-step-of-training/MarkovChains.lean): A chain of Markov chains.

- `running_two_stacks_is_running_one_after_the_other`: Running two stacks one after the other: first the early layers, then the late ones. (ch 31)
- `merged_stays_merged`: Merged stays merged. (ch 13, 35)
- `flock_never_spreads_over_more_places`: The flock never spreads over more places.
- `dead_stays_dead`: Dead stays dead. (ch 13)
- `blocked_photon_stays_blocked`: A blocked photon stays blocked.
- `bird_at_the_origin_stays_there`: A bird at the origin stays at the origin under any fan.
- `each_row_of_plate_matrix_sums_to_one`: Each row of the transition matrix is a probability distribution.
- `photon_chain_after_many_plates`: The photon's chain.
- `survival_probability_equals_squared_length`: The survival probability is the square of the surviving length: `(cos² angle) ^ plate_count` is ...
- `HAS_TIGHT_FEATURES.residual_after_many_gradient_steps`: The outer chain, solved. (ch 13)
- `HAS_TIGHT_FEATURES.one_gradient_step_fits`: One step fits.

### fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets

#### [BatchSize.lean](../../book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/BatchSize.lean): Batch size and learning rate.

- `two_small_steps_against_one_big_step`: Two small steps against one big step. (ch 23)
- `two_small_steps_equal_one_big_step_for_separate_batches`: When the batches share nothing, the two are equal. (ch 23)
- `linear_scaling_rule`: The linear scaling rule. (ch 23)
- `three_small_steps_against_one_big_step_have_a_term_of_order_the_step_size_cubed`: Three small steps against one big step have a term of order the step size cubed.
- `three_small_steps_equal_one_big_step_for_separate_batches`: Three small steps equal one big step for separate batches.
- `view_of_a_push_is_at_most_the_squared_size_of_the_features_times_it`: A push seen through a batch and pulled back is at most the squared size of that batch's features ...
- `two_small_steps_are_within_the_step_size_squared_of_one_big_step`: Two small steps are within the step size squared of one big step.
- `term_of_a_list_with_a_new_last_batch_is_a_push_less_a_view`: A list whose last batch is new has the new batch's push if nothing came before it, and otherwise ...
- `only_the_empty_list_of_the_sublists_keeps_the_vector`: Among all the lists of batches only one is empty, so a vector kept for the empty list alone is ...
- `views_of_many_terms_add_up_to_the_view_of_their_sum`: A batch's view is linear: the views of many terms add up to the view of their sum.
- `terms_with_a_new_last_batch_are_the_pushes_less_the_views`: Adding a new batch to the end of each list of a collection splits the sum of the terms into the ...
- `terms_of_the_lists_ending_in_a_new_batch_are_its_push_less_its_view`: The new lists, the ones that end in the new batch, add up to the new batch's push less its view of ...
- `one_more_step_adds_the_push_less_the_view_of_the_move_so_far`: One more step adds the new batch's push at the start, less its view of the move made so far.
- `steps_on_any_number_of_batches_are_the_start_plus_one_term_for_every_list_of_batches`: Any number of steps, one formula.
- `steps_on_any_number_of_separate_batches_equal_one_big_step`: Any number of separate batches: small steps are one big step.

#### [ComputeBudget.lean](../../book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/ComputeBudget.lean): Chinchilla: how to split a compute budget.

- `sum_with_fixed_product_is_at_least_twice_the_root`: A sum with a fixed product. (ch 23)
- `balanced_split_loss_squared`: What the best split buys. (ch 23)
- `balanced_is_optimal`: The best split balances the two terms. (ch 23)
- `balanced_split_has_a_fixed_ratio`: A fixed ratio. (ch 23)
- `balanced_split_scales_together`: They grow together. (ch 23)
- `chinchilla_optimal`: With the floor.
- `balanced_is_optimal_for_any_common_power`: Any common power.
- `with_unequal_powers_the_two_terms_of_the_best_split_are_in_the_ratio_of_the_powers`: With unequal powers the two terms of the best split are in the ratio of the powers.
- `the_budget_fixes_a_product_of_powers_of_the_two_terms`: The budget fixes a product of powers of the two terms.
- `weighted_product_of_two_terms_depends_only_on_a_product_of_powers`: The weighted product of the two shares of a sum depends on the two terms only through ...
- `with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`: With unequal powers no split of the same budget beats the one whose terms are in the ratio of the ... (ch 23)
- `the_count_that_solves_the_balance_puts_the_terms_in_the_ratio`: A parameter count whose two powers multiply to the right number, with the rest of the budget as ...
- `the_best_split_of_a_budget_in_closed_form`: The best split of a budget, in closed form.

#### [SmallSteps.lean](../../book/fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/SmallSteps.lean): Many small steps.

- `square_law_cost_shrinks_with_step_count`: A square-law cost shrinks with the number of steps. (ch 23)
- `proportional_cost_does_not_shrink`: A cost in proportion to the step does not. (ch 23)
- `small_steps_keep`: Many small steps. (ch 23)
- `equal_steps_are_the_cheapest_way_to_cut_a_distance_under_a_square_law_cost`: Equal steps are the cheapest way to cut a distance under a square-law cost.
- `with_a_price_for_each_step_the_total_is_least_when_the_price_equals_the_cost`: With a price for each step there is a best number of steps.
- `steps_lose_at_most_the_number_of_steps_times_the_loss_of_one`: Steps lose at most the number of steps times the loss of one.
- `any_turn_in_enough_plates_keeps_almost_everything`: Any turn, in enough plates. (ch 23)
- `one_plate_keeps_at_most_two_half_plates`: One plate keeps no more than two plates of half the turn.
- `more_plates_never_hurt`: More plates never hurt.

### fundamentals-batches-small-steps-and-budgets/compute-budget

#### [CodeLength.lean](../../book/fundamentals-batches-small-steps-and-budgets/compute-budget/CodeLength.lean): Compression: folds, code length and travel.

- `digits_name_at_most_two_to_the_digits_things`: `digit_count` binary digits name at most `2 ^ digit_count` things. (ch 35)
- `fold_merges_an_input_with_its_mirror`: A fold merges an input with its mirror image.
- `fold_merges_nothing_else`: And with nothing else.
- `one_fold_sends_at_most_two_of_the_inputs_to_an_output`: One fold sends at most two of the inputs (an input and its mirror image) to the same output.
- `folds_throw_away_at_most_one_bit_each`: `fold_count` folds throw away at most `fold_count` bits. (ch 35)
- `weighted_log_gain_is_at_most_the_excess_probability`: For one outcome: the data probability times the log of the ratio of the model's probability to it ...
- `gibbs`: No model beats the entropy. (ch 35)
- `no_code_beats_the_entropy`: No code beats the entropy. (ch 35)
- `gradient_descent_finds_the_cheapest_fit_to_describe`: Gradient descent finds the fit that is cheapest to describe. (ch 35)
- `bigger_model_fit_is_cheaper_to_describe`: A bigger model's fit is cheaper to describe. (ch 35)

#### [DerivedModelTerm.lean](../../book/fundamentals-batches-small-steps-and-budgets/compute-budget/DerivedModelTerm.lean): The best split is the only one, how the two sizes grow, and a model term that is

- `no_other_split_of_the_same_budget_does_as_well_as_the_one_in_closed_form`: The best split of a budget is the only one.
- `the_best_param_and_data_counts_grow_as_powers_of_the_budget`: The two sizes of the best split grow as powers of the budget.
- `a_relu_network_with_more_units_has_a_mean_squared_error_at_most_a_constant_over_units_squared`: A model term derived from a bound.

### fundamentals-batches-small-steps-and-budgets/small-steps

#### [StepLimits.lean](../../book/fundamentals-batches-small-steps-and-budgets/small-steps/StepLimits.lean): Many small steps: the three statements the page had only measured or argued.

- `the_loss_of_many_small_square_law_turns_tends_to_half_the_distance_squared`: The loss of `step_count` equal plates that turn light by `distance` in all, times `step_count` ...
- `more_plates_never_hurt_for_any_number_of_plates_within_a_right_angle`: With a total turn of at most a right angle, more equal plates never keep less: not only twice as ...
- `the_lag_behind_a_moving_quadratic_well_tends_to_speed_over_stiffness`: A particle that follows a moving quadratic well lags behind its bottom by `speed / stiffness` in ...

#### [ThreePolarizers.lean](../../book/fundamentals-batches-small-steps-and-budgets/small-steps/ThreePolarizers.lean): Three polarizers, and the photon's squiggly line.

- `malus_law`: Malus's law. (ch 13)
- `light_of_zero_strength_is_no_light`: Light of strength zero is no light, whatever its direction.
- `crossed_polarizer_blocks`: Crossed plates block. (ch 13)
- `light_after_many_plates`: The photon's path.
- `three_polarizers`: Three polarizers. (ch 13)
- `two_polarizers`: Without the plate in between, nothing reaches the vertical.
- `small_turns_lose_little`: A small turn loses little: `cos(turn_angle) ^ plate_count` is at least ...
- `quarter_turn_arrives`: More plates, closer. (ch 13)

### fundamentals-bias-and-variance/bias-variance

#### [BenignOverfitting.lean](../../book/fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean): Benign overfitting: fitting the noise without paying for it.

- `damage_is_at_most_one_over_junk_strength`: The damage is capped by the junk.
- `signal_is_nearly_untouched_by_junk`: The signal is nearly untouched. (ch 45)
- `split_fit_fits_signal_and_noise`: It fits the signal and the noise exactly. (ch 21, 45)
- `split_fit_is_the_nearest_fit`: No fit is nearer. (ch 45)
- `answer_of_split_fit_at_a_new_input`: What the fit does to a new input. (ch 21, 45)
- `noise_damage_at_a_new_input_is_at_most_its_cap`: The damage the noise does to the answer at a new input. (ch 21, 45)
- `benign_overfitting`: Benign overfitting. (ch 21, 45)

#### [ManyDirections.lean](../../book/fundamentals-bias-and-variance/bias-variance/ManyDirections.lean): Bias and variance: many directions, the best floor with two directions, and the

- `the_mean_square_of_a_weighted_sum_of_uncorrelated_noises_is_the_weighted_sum`: The mean square of a weighted sum of noises that are uncorrelated in pairs is the sum of the ...
- `expected_squared_error_splits_over_many_directions_with_uncorrelated_noise`: Bias and variance over many directions. (ch 44)
- `the_expected_squared_error_of_a_ridge_fit_of_one_weight_is_least_at_noise_over_target_squared`: The best decay, for a fit with random noise.
- `the_best_floor_with_two_directions_is_the_only_root_and_the_minimum`: One root, and it is the minimum.
- `the_best_floor_equation_can_have_three_roots`: The root is not always the only one.

### fundamentals-classification/classification

#### [HardLabelFloors.lean](../../book/fundamentals-classification/classification/HardLabelFloors.lean)

- `HardLabelFloors.weight_decay_gives_a_larger_lead_to_a_larger_input`: With hard labels and a weight decay, the lead at a lowest point is larger for a larger input: the ... (ch 26)
- `HardLabelFloors.a_step_keeps_the_order_of_two_leads`: One step never turns two leads round, as long as the push is at most four.
- `HardLabelFloors.stopping_early_gives_a_finite_lead_that_is_larger_for_a_larger_input`: With hard labels and a fixed number of steps, the lead is finite and it is larger for a larger ... (ch 26)
- `HardLabelFloors.label_smoothing_gives_every_input_the_same_lead`: With a smoothed label the lead at a lowest point is the same for every input. (ch 26)

#### [PolicyGradient.lean](../../book/fundamentals-classification/classification/PolicyGradient.lean): Policy gradient is the cross-entropy push, times the reward.

- `log_of_policy_share_is_minus_cross_entropy`: The log of a policy's share is minus a cross-entropy. (ch 26)
- `push_on_scores_is_action_minus_prediction`: The push on the scores is "action taken minus prediction". (ch 26)
- `share_changes_at_share_times_push`: A share changes at the rate: the share, times the push "that action minus prediction".
- `policy_gradient`: The policy gradient. (ch 26)

### fundamentals-classification/cross-entropy

#### [EdgeOfStability.lean](../../book/fundamentals-classification/cross-entropy/EdgeOfStability.lean): The edge of stability.

- `factor_is_less_than_one_exactly_below_two`: The edge is at two. (ch 20)
- `stable_exactly_below_two_over_strength`: Stable exactly below `2 / kernel_strength`. (ch 10, 11, 20, 62)
- `powers_past_the_edge_grow_at_least_linearly`: Past the edge the factor's powers grow at least linearly. (ch 20)
- `size_of_error_along_a_direction_after_many_steps`: After `step_count` steps the size of the error along `direction` is ... (ch 20)
- `shrinks_below_edge`: Below the edge the error never grows. (ch 20)
- `holds_at_edge`: On the edge the error keeps its size. (ch 20)
- `grows_past_edge`: Past the edge the error grows without limit. (ch 20)

#### [ManyClasses.lean](../../book/fundamentals-classification/cross-entropy/ManyClasses.lean): Cross-entropy on a linear model with many classes, separable data, weight

- `log_of_sum_of_exponentials_is_at_most_the_blend`: The logarithm of a sum of exponentials is convex: at a share `fraction` of the way it is at most ...
- `cross_entropy_against_shares_is_at_least_zero`: Cross-entropy is never negative when the labels are shares.
- `total_cross_entropy_slope_is_share_minus_label_carried_back`: The slope is "share minus label", carried back through the model.
- `total_cross_entropy_of_many_classes_is_convex_in_the_weights`: One valley, for many classes.
- `sure_label_loss_is_the_log_of_the_summed_leads`: The loss of one example against a sure label, written in the leads.
- `on_separated_data_the_loss_is_above_zero_at_every_setting_of_the_weights`: Never zero.
- `loss_at_scaled_weights_is_a_sum_of_logs`: The total loss at scaled weights, written in the leads.
- `on_separated_data_scaling_the_separating_weights_up_lowers_the_loss`: Longer is better.
- `on_separated_data_scaling_the_separating_weights_up_takes_the_loss_to_zero`: Down to zero.
- `on_separated_data_the_least_loss_is_zero_and_is_not_attained`: The least loss is zero and no weights reach it.
- `weight_decay_gives_exactly_one_minimiser_of_bounded_length`: One minimiser, of bounded length.
- `squared_error_on_a_sigmoid_has_a_slope_of_at_most_the_exponential_of_minus_the_size_of_the_score`: The slope vanishes at both ends.
- `squared_error_slope_vanishes_for_a_confident_wrong_answer_and_log_loss_slope_does_not`: Confidently wrong.

#### [SoftLabels.lean](../../book/fundamentals-classification/cross-entropy/SoftLabels.lean): Cross-entropy against labels that are shares: where it is least, and four

- `cross_entropy_of_zero_scores_is_the_log_of_the_class_count`: Zero scores cost `log class_count`.
- `one_term_is_at_least_label_minus_share`: What is left of a term of the loss after its share of the entropy is taken off, and why it is at ...
- `cross_entropy_is_at_least_the_entropy_of_the_labels`: The loss is at least the entropy of the labels (Gibbs' inequality).
- `cross_entropy_equals_the_entropy_where_the_shares_are_the_labels`: Where the shares are the labels, the loss is the entropy.
- `cross_entropy_equals_the_entropy_only_where_the_shares_are_the_labels`: The loss is the entropy only where the shares are the labels.
- `where_the_shares_are_the_labels_the_lead_is_the_log_of_the_label_ratio`: What the labels ask of the scores.
- `push_on_a_score_is_at_most_one`: The push on a score is at most one.
- `sigmoid_is_the_softmax_of_two_classes`: The sigmoid is a softmax of two classes.

### fundamentals-convolution/convolution

#### [Convolution.lean](../../book/fundamentals-convolution/convolution/Convolution.lean): Convolution, stride and upsampling.

- `convolution_slope_is_at_most_summed_kernel`: A convolution is no steeper than its summed kernel. (ch 34)
- `convolution_reads_only_under_its_kernel`: A convolution is local. (ch 34)
- `convolution_stack_reads_only_its_exact_window`: The window, one position tighter per layer. (ch 34)
- `convolution_stack_reads_only_its_window`: After `layer_count` layers an output sees only the inputs within `layer_count * kernel_width` of it. (ch 34, 42)
- `stride_is_squeezing`: Stride is squeezing. (ch 8, 34)
- `upsampling_is_squeezing_by_one_half`: Upsampling is squeezing by one half: a stretch. (ch 34)
- `squeezing_twice_multiplies_the_factors`: Squeezing twice multiplies the factors. (ch 34)
- `stride_after_upsampling_gives_the_signal_back`: A stride of two after an upsampling by two gives the signal back. (ch 34)
- `stride_doubles_the_slope`: Each stride doubles the slope of what the later layers see. (ch 34, 56)
- `striding_many_times_is_squeezing_by_two_to_the_number_of_strides`: Striding `stride_count` times is squeezing by `2 ^ stride_count`. (ch 34)
- `a_strided_draw_is_a_draw_of_the_squeezed_random_signal`: A draw strided `stride_count` times is a draw of the random signal squeezed by `2 ^ stride_count`. (ch 34)
- `a_strided_signal_is_squeezed_between_two_bounds`: Claim 1 for a strided signal. (ch 34)
- `a_strided_signal_fits_any_target_after_a_warp_halved_by_each_stride`: Claim 4 for a strided signal. (ch 34)
- `strides_bring_a_random_signal_closer_and_leave_its_loss_alone`: Claims 2 and 3 for a strided random signal. (ch 34)

#### [ConvolutionDepth.lean](../../book/fundamentals-convolution/convolution/ConvolutionDepth.lean): Depth against width, for convolution: what one layer can never do.

- `ConvolutionDepth.a_layer_with_the_last_tap_kernel_reads_the_input_at_the_far_end`: A layer with the last-tap kernel shifts the signal.
- `ConvolutionDepth.a_stack_of_last_tap_layers_carries_a_value_across_all_its_layers`: A stack of last-tap layers reads the input `layer_count` kernel reaches away.
- `ConvolutionDepth.no_single_layer_of_the_same_width_computes_what_a_deeper_stack_computes`: No single layer of the same width computes what two or more layers do. (ch 34)

#### [StridedSamples.lean](../../book/fundamentals-convolution/convolution/StridedSamples.lean): A stride on whole-number positions: the signal is only sampled.

- `the_distance_to_the_samples_of_a_strided_signal_is_at_most_reach_plus_the_sampling_error`: The distance to the samples of a strided signal is at most the squeezed reach plus the error of ... (ch 34)
- `a_stride_of_a_whole_period_leaves_only_a_flat_line_of_samples`: A stride of a whole period leaves a flat line of samples. (ch 34)

### fundamentals-convolution/convolution-stride-and-upsampling

#### [ConvolutionShift.lean](../../book/fundamentals-convolution/convolution-stride-and-upsampling/ConvolutionShift.lean): A convolution moves with its input, a stride halves the move, and a small

- `convolution_moves_with_its_input`: A convolution moves with its input.
- `strided_convolution_moves_half_as_far_for_an_even_shift`: After a stride, an even shift moves the output half as far.
- `keeping_every_second_after_repeating_gives_the_signal_back`: Stride after upsampling by repetition gives the signal back.
- `small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency`: The small blur weakens a wave by `cos² (π * frequency)`.

#### [ConvolutionStacks.lean](../../book/fundamentals-convolution/convolution-stride-and-upsampling/ConvolutionStacks.lean): Stacks of convolutions, stacks with strides, odd shifts, upsampling and

- `a_stack_of_convolutions_moves_by_at_most_the_summed_kernel_to_the_power_of_the_layer_count`: A stack moves by at most `(Σ|kernel|) ^ layer_count` times the change of the input.
- `the_one_layer_bound_is_reached`: The one-layer bound is reached.
- `the_stack_bound_is_reached_when_no_weight_is_negative`: The stack bound is reached when no weight is negative, by moving every input by the same amount.
- `the_stack_bound_is_not_reached_by_two_layers_of_one_one_minus_one`: In general the stack bound is not reached.
- `a_strided_stack_reads_only_its_window`: The window of a strided stack.
- `the_far_end_of_the_window_of_a_strided_stack_is_read`: The far end of the window is read.
- `a_shift_by_one_is_not_carried_by_a_strided_layer`: A shift by one is not carried by a stride.
- `repeating_after_a_stride_does_not_give_every_signal_back`: Stride and then repeat does not give every signal back.
- `a_stride_reads_a_wave_as_the_wave_of_the_folded_frequency`: Aliasing.

### fundamentals-depth-against-width/depth-against-width

#### [KolmogorovArnold.lean](../../book/fundamentals-depth-against-width/depth-against-width/KolmogorovArnold.lean): Kolmogorov–Arnold networks: a learnable curve on an edge is a few folds.

- `edge_curve_is_a_few_folds`: An edge curve is a few folds. (ch 33)
- `enough_pieces_bring_the_error_bound_within_the_tolerance`: One more piece than `2 * total_slope / tolerance`, rounded up, brings the error bound ...
- `folds_needed_go_as_slope_over_error`: Folds needed go as total slope over error. (ch 33)

#### [SlopeOverError.lean](../../book/fundamentals-depth-against-width/depth-against-width/SlopeOverError.lean): One hidden layer pays slope over error: the lower side.

- `for_every_slope_some_function_needs_slope_over_twice_the_error_units`: For every slope there is a function that costs one hidden layer slope over twice the error in units. (ch 33)

### fundamentals-dropout-noise-and-other-regularisers/dropout

#### [DropoutManyFeatures.lean](../../book/fundamentals-dropout-noise-and-other-regularisers/dropout/DropoutManyFeatures.lean): Dropout with many features, the gradient it adds, the mask as a random

- `overlap_with_answers_is_a_sum_over_features`: Swapping the two sums: a sum over examples against the answers of `step` is a sum over features.
- `dropout_loss_is_its_value_at_a_solution_plus_a_sum_of_squares`: Around a solution the loss is a sum of squares.
- `solution_of_the_normal_equations_is_a_minimiser`: A solution of the normal equations is a minimiser.
- `dropout_with_many_features_has_exactly_one_minimiser_and_it_solves_the_normal_equations`: One minimiser, and it solves `(AᵀA + v diag size) w = Aᵀ y`.
- `dropout_gradient_is_the_plain_gradient_plus_twice_variance_size_weight`: The gradient under dropout is the plain gradient plus `2 × mask_variance × size × weight`, feature ...
- `size_weighted_length_of_the_minimiser_falls_as_the_mask_variance_grows`: More dropout, shorter weights, with each weight counted by the size of its feature.
- `length_of_the_minimiser_falls_as_the_mask_variance_grows_for_features_of_one_size`: With features of one size, the squared length itself falls.
- `with_features_of_unequal_size_the_length_of_the_minimiser_can_grow_with_the_mask_variance`: With unequal sizes the plain length can grow.
- `keep_mask_law_is_a_probability_with_mean_one_and_variance_drop_over_keep`: The keep mask has mean one and variance `(1 - p) / p`.
- `expected_miss_is_least_at_the_keep_share_signal_over_signal_plus_noise`: The best keep share is signal over signal plus noise.

#### [DropoutOneFeature.lean](../../book/fundamentals-dropout-noise-and-other-regularisers/dropout/DropoutOneFeature.lean): Dropout with one feature, and what dropout does not see.

- `loss_plus_dropout_penalty_is_a_parabola_around_the_shrunk_weight`: The loss under dropout is a parabola around the shrunk weight.
- `dropout_with_one_feature_is_least_at_the_shrunk_weight`: Dropout with one feature is least at the shrunk weight.
- `usual_mask_shrinks_the_least_squares_weight_by_the_keep_share`: The usual mask shrinks by the keep share.
- `dropout_loss_does_not_see_a_rescaling_of_a_feature`: Dropout does not see a rescaling of a feature.

### fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise

#### [Dropout.lean](../../book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Dropout.lean): Dropout is weight decay.

- `variance_of_the_keep_mask`: The usual dropout mask is `1 / keep_probability` with probability `keep_probability` and `0` ... (ch 22)
- `noisy_answer_is_square_integrable`: The noisy answer, a sum of masked shares, has a finite mean and variance.
- `noisy_answer_is_right_on_average`: The noisy answer is right on average, because each mask averages to one.
- `variance_of_noisy_answer`: Because the masks are independent, the variance of the noisy answer is the sum of the variances of ...
- `dropout_adds_a_penalty`: Dropout adds a penalty. (ch 22)
- `dropout_adds_a_penalty_over_a_dataset`: Over a set of examples. (ch 22)
- `dropout_is_weight_decay_for_equal_features`: Dropout is weight decay. (ch 22)

#### [Regularisers.lean](../../book/fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean): Regularisers, each as a charge on slope or a floor on travel.

- `lasso_sets_a_weak_direction_to_zero`: Lasso sets a weak direction to exactly zero. (ch 22)
- `lasso_shortens_a_strong_direction_by_the_penalty`: A direction stronger than the penalty is kept, shortened by exactly the penalty. (ch 22)
- `weight_decay_only_shrinks`: Weight decay only shrinks. (ch 22)
- `input_noise_is_a_charge_on_slope`: Noise on the input is a charge on slope. (ch 22, 53)
- `worst_nudge_costs_at_most_size_times_summed_weights`: The worst nudge costs at most `size_limit` times the summed weights. (ch 22)
- `worst_nudge_costs_exactly_that`: And one nudge costs exactly that. (ch 22)
- `stochastic_depth_on_average`: Stochastic depth. (ch 22)
- `fit_through_two_examples_needs_slope`: Any line through two examples has slope at least their gap in labels over their distance. (ch 22)
- `blend_distance_equals_fraction_gap_times_span`: Two blends of the same two points are apart by the gap in their fractions times the length of the ...
- `mixup_asks_for_the_least_slope`: Mixup asks for the least slope. (ch 22)
- `distillation_gives_a_finite_target`: Distillation gives the student a finite target. (ch 22)

### fundamentals-signals-through-depth/signals-through-depth

#### [Activations.lean](../../book/fundamentals-signals-through-depth/signals-through-depth/Activations.lean): Activations and caps on slope.

- `sigmoid_slope_is_at_most_one_quarter`: The slope of a sigmoid, `sigmoid * (1 - sigmoid)`, is at most one quarter. (ch 31, 54)
- `sigmoid_is_no_steeper_than_one_quarter`: A sigmoid is never steeper than one quarter. (ch 31)
- `sigmoid_layers_shrink_differences`: Sigmoid layers shrink differences. (ch 31)
- `leaky_relu_slope_is_at_most_one`: A leaky ReLU is no steeper than one. (ch 31)
- `leaky_relu_slope_is_at_least_its_leak`: A leaky ReLU keeps a slope of at least its leak. (ch 31)
- `leaky_relu_always_rises`: With a positive leak it is always rising: it merges no two inputs and is never dead. (ch 31)
- `pooling_never_steepens`: Pooling never steepens. (ch 31)
- `normalised_layer_size_is_at_most_one`: After spectral normalisation a layer has size at most one. (ch 31)
- `normalised_layer_size_equals_one`: For a layer that is not zero, the size is exactly one. (ch 31)
- `normalised_layer_slope_is_at_most_one`: A spectrally normalised layer has slope at most one. (ch 31)

#### [Depth.lean](../../book/fundamentals-signals-through-depth/signals-through-depth/Depth.lean): # What depth does to a signal

- `SignalDepth.a_unit_with_uncorrelated_weights_has_mean_square_variance_times_squared_input_length`: A unit with uncorrelated weights of mean square `v` has mean square `v × |x|²`. (ch 31)
- `SignalDepth.a_relu_unit_with_symmetric_uncorrelated_weights_has_half_that_mean_square`: After a ReLU the unit keeps half of that mean square, if the law of its weights does not change ... (ch 31)
- `SignalDepth.a_stack_of_layers_of_norm_at_most_gain_stretches_at_most_gain_to_the_depth`: Layers that stretch by at most `gain` make a stack that stretches by at most `gain ^ depth`.
- `SignalDepth.the_output_of_the_stack_is_at_most_gain_to_the_depth_times_the_input`: The output is at most `gain ^ depth` times the input, when each layer sends zero to zero. (ch 31)
- `SignalDepth.the_gradient_through_the_stack_is_at_most_gain_to_the_depth_times_the_gradient_at_the_top`: The gradient grows by at most `gain ^ depth`. (ch 31)
- `SignalDepth.a_stack_of_sigmoid_layers_has_slope_at_most_quarter_weight_bound_to_the_depth`: A stack of sigmoid layers has slope at most `(|w| / 4) ^ depth`. (ch 31)

#### [Gain.lean](../../book/fundamentals-signals-through-depth/signals-through-depth/Gain.lean): A gain per step: where it should be one, and where it should be below one.

- `fold_splits_the_squared_size_in_two`: A fold splits the squared size in two. (ch 31)
- `mean_square_is_the_sum_of_the_two_folded_parts`: The mean squared size of a signal is that of the part a fold keeps plus that of the part a fold ...
- `fold_keeps_half_of_a_symmetric_signal`: A fold keeps half. (ch 31)
- `he_gain`: The factor two of He initialisation. (ch 31)
- `sweeps_differ_by_the_discounted_average_disagreement`: The rewards cancel: two sweeps differ by the discount times the average of the disagreements ...
- `average_disagreement_is_at_most_the_largest`: An average of disagreements between two guesses is at most the largest disagreement.
- `sweep_slope_is_at_most_the_discount`: A sweep has slope at most the discount. (ch 31)
- `repeated_sweeps_pull_every_guess_to_one_answer`: Repeated sweeps pull every guess to one answer. (ch 31)

#### [SkipAndNorm.lean](../../book/fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean): Skip connections and normalisation, as polarizers.

- `plate_keeps_length_of_the_overlap`: Malus's law. (ch 31)
- `crossed_plate_blocks`: Crossed plates block.
- `crossed_plate_with_bypass_does_nothing`: A crossed plate with a bypass does nothing. (ch 32)
- `squared_length_after_a_plate_with_bypass`: The squared length after a plate with a bypass. (ch 32)
- `plate_with_bypass_never_dims`: A plate with a bypass never dims the light. (ch 32)
- `part_along_the_axis_doubles`: The part along the axis doubles. (ch 31)
- `rest_is_left_as_it_was`: The rest is left as it was.
- `part_along_the_axis_after_many_bypass_plates`: After `plate_count` plates with a bypass on the same axis, the part along the axis has grown ... (ch 31, 32)
- `bypass_plates_get_closer_and_never_arrive`: Closer at every plate, never there. (ch 32)
- `amplifier_gives_full_strength`: Full strength.
- `amplifier_of_nothing_is_nothing`: Nothing in, nothing out.
- `plate_and_amplifier_turn_without_loss`: A plate and an amplifier turn the light without loss. (ch 31, 32)
- `plate_and_amplifier_give_full_strength`: With any overlap at all, of either sign, the output has full strength.
- `amplifier_cannot_raise_the_dead`: An amplifier cannot raise the dead. (ch 32)
- `amplified_plates_lose_nothing`: With amplifiers the loss is gone. (ch 31, 32)

#### [VanishingGradients.lean](../../book/fundamentals-signals-through-depth/signals-through-depth/VanishingGradients.lean): Vanishing and exploding signals.

- `gain_below_one_dies`: A gain below one dies. (ch 31)
- `gain_above_one_blows_up`: A gain above one blows up. (ch 31)
- `plates_vanish`: A stack of plates with a fixed turn dims the light exponentially. (ch 31)
- `plate_never_lengthens_the_light`: A plate never lengthens the light. (ch 31)
- `plate_acts_the_same_forwards_and_backwards`: A plate acts the same way forwards and backwards. (ch 31)
- `gradient_comes_back_through_the_same_plates`: The gradient comes back through the same plates. (ch 31)
- `bypass_plates_blow_up`: Plates with a bypass blow up. (ch 31)

### fundamentals-skips-and-normalisation/skip-and-norm

#### [BypassAngle.lean](../../book/fundamentals-skips-and-normalisation/skip-and-norm/BypassAngle.lean): Three things the skip page only argued: a branch of slope one can merge two

- `a_branch_of_slope_one_can_merge_two_inputs`: A branch of slope one can merge two inputs.
- `the_tangent_of_the_angle_to_a_unit_axis_is_the_part_off_over_the_part_along`: The tangent of the angle between a vector and a unit axis is the length off the axis over the ...
- `the_angle_after_bypass_plates_halves_its_tangent_and_never_reaches_zero`: The tangent of the angle left halves at every plate and never reaches zero.
- `the_length_after_bypass_plates_grows_without_limit`: The length after plates with a bypass grows without limit, unless the light is crossed with the ...

### fundamentals-skips-and-normalisation/skips-and-normalisation

#### [BothPieces.lean](../../book/fundamentals-skips-and-normalisation/skips-and-normalisation/BothPieces.lean): A skip and an amplifier, each alone and together, in the model of polarizer

- `a_skip_alone_and_an_amplifier_alone_each_fail_and_together_keep_the_size`: Each alone fails, together they do not. (ch 32)
- `a_skip_turned_down_to_one_over_the_depth_keeps_the_size_with_no_amplifier`: No amplifier needed for a gentle branch. (ch 32)

#### [Residual.lean](../../book/fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean): Residual layers: what a skip does to squiggle.

- `residual_layer_slope_is_at_most_one_plus_branch`: A residual layer is no steeper than one plus its branch. (ch 32)
- `skip_keeps_points_apart`: A skip keeps points apart. (ch 32)
- `residual_layer_merges_no_two_inputs`: With a branch of slope below one, a residual layer never merges two inputs. (ch 32)
- `residual_layer_always_rises`: With one input and a branch of slope below one, a residual layer is always rising.
- `residual_layer_never_turns`: A turn has to be bought in the branch. (ch 32)
- `compound_growth_is_at_most_the_exponential`: `(1 + exponent / layer_count) ^ layer_count` never passes `e ^ exponent`. (ch 32)
- `residual_stack_slope_is_at_most_compound_growth`: `layer_count` residual layers with branches of slope at most `slope_limit` have slope at most ...
- `depth_does_not_blow_up_the_slope`: Depth does not blow up the slope. (ch 32)
- `cell_slope_is_the_forget_gate`: The slope of the cell is the forget gate. (ch 59)
- `gate_never_moves_two_memories_apart`: A gate between zero and one never makes two memories differ by more. (ch 32)
- `open_gate_is_a_skip_through_time`: With the gate open the cell is a skip through time. (ch 32)
- `memory_gap_after_many_steps_is_product_of_gates`: After `step_count` steps the difference between two memories has been multiplied by every forget ... (ch 59)
- `a_skip_keeps_the_size_of_the_signal_within_the_slope_of_the_branch`: A skip keeps the size of the signal within the slope of the branch.
- `without_a_skip_the_gap_is_at_most_the_slope_to_the_depth`: Without a skip the gap between two inputs dies with depth.
- `the_kept_share_is_not_negative_when_the_slope_is_at_most_one`: The share of a gap that a skip keeps is not negative when the branch has slope at most one.
- `one_more_skip_layer_keeps_the_kept_share_of_the_gap`: One more layer keeps the kept share of what was left.
- `with_a_skip_the_gap_is_at_least_the_kept_share_to_the_depth`: With a skip the gap after any depth is at least a fixed share to the depth.
- `a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth`: A stack of different residual layers keeps a fixed share of every gap.

### fundamentals-strong-directions-first/spectral-bias

#### [Optimisers.lean](../../book/fundamentals-strong-directions-first/spectral-bias/Optimisers.lean): Optimisers: schedules, the condition number, momentum, and steps on part of

- `schedule_multiplies_its_factors`: A schedule multiplies its factors. (ch 20)
- `schedule_never_grows_the_error_below_the_edge`: While every `learning_rates step * strength` is between zero and two, the error never grows. (ch 20)
- `step_too_large_grows_the_error`: Why warmup. (ch 20)
- `condition_number_sets_the_speed`: The condition number sets the speed. (ch 20)
- `weakest_direction_shrinks_by_exactly_that_factor`: The weakest direction shrinks by exactly that factor, so no direction can be promised more. (ch 20)
- `momentum_step_with_no_momentum_is_the_plain_step`: With no momentum it is the plain step. (ch 20)
- `momentum_moves_the_edge_of_stability`: Momentum moves the edge of stability. (ch 20)
- `flipping_error_at_the_momentum_edge_keeps_its_size`: At that edge the flipping error never dies and never grows. (ch 20)
- `over_the_momentum_edge_a_flipping_error_grows_by_the_same_factor_at_every_step`: Over the momentum edge a flipping error grows by the same factor at every step.
- `under_the_momentum_edge_every_real_growth_factor_is_between_minus_one_and_one`: Under the momentum edge every real growth factor is strictly between `-1` and `1`.
- `a_step_with_momentum_multiplies_the_energy_by_the_momentum`: A step with momentum multiplies the energy by the momentum.
- `average_of_steps_is_a_step_on_the_average`: An average of steps is a step on the average. (ch 20)
- `step_on_a_random_example_is_the_full_step_on_average`: A step on a random example is the full step on average. (ch 20)
- `no_learning_rate_shrinks_the_weakest_and_the_strongest_direction_faster_than_the_gap_over_the_sum`: No learning rate shrinks both the weakest and the strongest direction faster than the gap over the ...

#### [ReluStrengths.lean](../../book/fundamentals-strong-directions-first/spectral-bias/ReluStrengths.lean): Why smooth directions are strong in a ReLU layer: the circle.

- `ReluStrengths.the_relu_kernel_at_a_gap_up_to_half_a_turn`: The ReLU kernel at a gap of up to half a turn is `(sin gap + (π − gap) cos gap) / 2`.
- `ReluStrengths.the_ramp_times_a_wave_has_this_antiderivative`: The antiderivative of `(π − θ) cos(k θ)` for a frequency `k` that is not zero.
- `ReluStrengths.the_integral_of_the_ramp_times_a_wave`: The integral of `(π − θ) cos(k θ)` over `[0, π]` for a natural number `k` that is not zero is ...
- `ReluStrengths.the_wave_integrals_of_the_first_layer_part`: The integrals of the first-layer part against the waves.
- `ReluStrengths.the_wave_integrals_of_the_sine`: The integral of `sin θ cos(m θ)` over `[0, π]`.
- `ReluStrengths.the_wave_integrals_of_the_relu_kernel`: The integrals of the ReLU kernel against the waves.
- `ReluStrengths.the_higher_of_two_even_frequencies_is_weaker`: The higher of two even frequencies is weaker.
- `ReluStrengths.a_wave_is_only_stretched_by_an_even_periodic_kernel`: A wave is only stretched by an even periodic kernel.
- `ReluStrengths.an_even_wave_is_stretched_by_the_relu_kernel_by_four_over_square`: The waves of even frequency are only stretched by the ReLU kernel, by `4 / (m² − 1)²`.

#### [StoppingTime.lean](../../book/fundamentals-strong-directions-first/spectral-bias/StoppingTime.lean): Spectral bias: when to stop, how long a weak direction takes, and a test

- `StoppingTime.the_share_left_is_between_a_line_and_an_exponential`: The share left is between a line and an exponential.
- `StoppingTime.the_share_left_is_nonnegative`: The share left is never negative, for a rate of at most one.
- `StoppingTime.stopping_early_keeps_the_signal_and_skips_the_noise`: Stopping early keeps the signal and skips the noise.
- `StoppingTime.half_of_a_direction_takes_between_two_clock_readings`: Half of a direction takes between two clock readings.
- `StoppingTime.while_the_strong_direction_is_learned_the_weak_one_has_hardly_moved`: While the strong direction is learned the weak one has hardly moved.
- `StoppingTime.test_error_can_go_down_up_and_down_again_over_training_time`: Test error can go down, up and down again over training time.

#### [TurningTwice.lean](../../book/fundamentals-strong-directions-first/spectral-bias/TurningTwice.lean): When the error at new inputs must turn twice.

- `TurningTwice.after_very_many_steps_the_error_is_the_squared_noise`: After very many steps both signals are learned and all the noise is fitted, so the error at new ...
- `TurningTwice.the_error_turns_twice_when_the_checkpoints_see_the_three_clocks`: The error turns twice when the checkpoints see the three clocks.
- `TurningTwice.the_error_turns_twice_when_the_clocks_are_far_apart`: The error turns twice when the clocks are far apart.

### fundamentals-strong-directions-first/strong-directions-first

#### [KernelSpectrum.lean](../../book/fundamentals-strong-directions-first/strong-directions-first/KernelSpectrum.lean): The whole error, in the kernel's own directions, and the Fourier case.

- `residual_after_many_steps_is_a_sum_over_directions`: The whole error. (ch 19)
- `loss_after_many_steps_is_a_sum_over_directions`: The whole loss. (ch 19)
- `sampled_cosine_times_sine_is_a_difference_of_sines`: Twice the sine of half a step, times a cosine, is the difference of two sines half a step either ...
- `sine_of_half_a_step_times_a_whole_turn_sum_is_zero`: The sum of the cosines, times twice the sine of half a step, telescopes to zero when the steps make ...
- `evenly_sampled_wave_sums_to_zero`: Waves sampled at evenly spaced points cancel: if `point_count` steps of `angle_step` make a whole ... (ch 19)
- `wave_with_some_turns_but_fewer_than_the_samples_sums_to_zero`: A wave with a whole number of turns over the samples, not none and fewer than the samples, sums to ...
- `product_of_two_sampled_cosines_is_half_a_sum_of_two_waves`: A product of two sampled cosines is half a sum of two sampled waves, one at the difference of the ...
- `sampled_waves_of_different_frequencies_do_not_overlap`: Two sampled waves of different frequencies do not overlap; a wave overlaps a shifted copy of itself ... (ch 19)
- `sum_against_a_combination_is_a_combination_of_the_sums`: Summing against a combination of terms is the same combination of the sums against each term.
- `gap_kernel_stretches_each_sampled_wave`: The kernel of evenly spaced inputs stretches each sampled wave.
- `output_at_one_input_is_overlap_with_weights`: The output at one input is the inner product of its lift with the weights.
- `adjoint_of_predictor_sums_the_lifts`: The adjoint of the predictor sends a vector to the sum of the lifts of the inputs, each weighted by ...
- `kernel_of_predictor_in_coordinates`: The kernel, in coordinates: a sum of the lift kernel against the vector. (ch 19)
- `fourier_direction_is_stretched`: The Fourier version. (ch 8, 19)
- `fourier_spectral_bias`: Spectral bias, the Fourier version. (ch 19)
- `fourier_series_kernel_sees_only_the_gap`: The kernel of a Fourier series sees only the gap. (ch 19)
- `fourier_series_direction_is_stretched`: The Fourier version, with nothing assumed about the kernel. (ch 19)

### fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron

#### [CrossEntropy.lean](../../book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean): Cross-entropy: classification in the same picture.

- `sum_of_exponentials_is_greater_than_zero`: The sum of the exponentials of the scores is positive.
- `softmax_share_is_greater_than_zero`: Every share is positive. (ch 26, 37)
- `softmax_shares_add_to_one`: The shares add up to one. (ch 26, 37)
- `cross_entropy_equals_minus_weighted_log_of_shares`: The usual form of the loss: minus the label-weighted log of the shares.
- `softmax_share_is_less_than_one`: With at least two classes, every share is below one. (ch 26)
- `cross_entropy_of_a_sure_label_is_greater_than_zero`: The loss of a sure label is never zero. (ch 26)
- `cross_entropy_slope_is_prediction_minus_label`: Prediction minus label. (ch 26)
- `log_of_sigmoid`: The log of the sigmoid, written with the exponential of the score.
- `log_of_one_minus_sigmoid`: The log of one minus the sigmoid.
- `log_loss_in_its_usual_form`: The usual form of the loss, with the sigmoid of the score as the prediction.
- `log_loss_slope_is_prediction_minus_label`: Prediction minus label. (ch 26)
- `slope_of_log_loss`: The slope of the loss, as a function of the score.
- `log_loss_is_convex`: The loss is convex in the score.
- `log_loss_of_label_yes_is_greater_than_zero`: For the label "yes" the loss is never zero. (ch 26)
- `no_finite_score_is_best_for_label_yes`: No finite score is best. (ch 26, 28)
- `log_loss_falls_up_to_a_score_that_matches_the_label`: Up to a score whose prediction equals the label, the loss only falls.
- `log_loss_rises_from_a_score_that_matches_the_label`: From a score whose prediction equals the label on, the loss only rises.
- `score_whose_prediction_equals_the_label_is_best`: A score whose prediction equals the label is a best score. (ch 26)
- `soft_label_has_a_finite_best_score`: A soft label has a finite best score. (ch 26)
- `squared_error_step_is_an_error_step`: Squared error is the case "output minus label". (ch 26)
- `error_step_moves_outputs_through_the_kernel`: The same kernel, whatever the loss. (ch 26)
- `same_kernel_gives_same_outputs_for_any_loss`: Same kernel, same learner, whatever the loss. (ch 26)
- `training_stays_in_the_directions_of_the_features`: Training never leaves the directions of the features.
- `training_takes_least_travel_for_any_loss`: Least travel, whatever the loss. (ch 26)
- `score_along_a_line_changes_at_the_rate_of_the_direction`: Moving the weights along a straight line moves each example's score at the rate at which the ...
- `total_log_loss_slope_is_error_times_features`: The gradient is error times features. (ch 26)
- `overlap_with_pulled_back_vector_is_a_sum`: That rate is the inner product of `direction` with `A†` applied to the error, so a gradient step on ... (ch 26)
- `total_log_loss_on_a_line_is_at_most_the_blend`: One valley.
- `no_hill_between_two_settings`: No hill between two settings. (ch 26)
- `budget_of_movement_buys_its_share_of_log_loss`: A budget of movement buys at least its share.

#### [FreeLunchAndBoundary.lean](../../book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/FreeLunchAndBoundary.lean): No free lunch for a learner that sees the other labels, the exact distance to a

- `no_free_lunch_for_a_learner_that_sees_the_other_labels`: No free lunch for a learner that sees training labels.
- `distance_to_a_flat_boundary_is_the_size_of_the_score`: For a direction of length one the distance to the flat boundary is the size of the score, not only ...
- `scaling_every_example_leaves_the_perceptron_mistakes_alone`: Scaling every example by one positive number changes no mistake, and scales the weights by that ...
- `a_sure_label_has_cross_entropy_below_any_tolerance`: Some finite scores bring the cross-entropy of a sure label below any positive number.

#### [XorWithReLUs.lean](../../book/fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/XorWithReLUs.lean): XOR with ReLUs: two are enough, one is not.

- `two_relus_split_xor`: Two ReLUs split XOR.
- `one_relu_does_not_split_xor`: One ReLU does not split XOR, whatever its two weights, its bias, the weight on its output and the ...

### fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron

#### [NetworkSlope.lean](../../book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean): How steep a network can be, and what that slope costs.

- `network_slope_is_at_most_product_of_layer_slopes`: A network is no steeper than the product of its layers. (ch 29)
- `relu_slope_is_at_most_one`: A ReLU has slope at most one. (ch 29)
- `layer_slope_is_at_most_weight_size`: A layer "weights, then an activation of slope at most one" is no steeper than the size of the ... (ch 29)
- `vertical_error_of_network_is_at_most_stretch_times_nearest_distance`: The sandwich for a network. (ch 29)
- `backpropagation_runs_the_layers_in_reverse`: Backpropagation runs the layers in reverse. (ch 29)
- `gradient_coming_back_is_at_most_the_same_product`: The gradient coming back is bounded by the same product of sizes as the signal going forward. (ch 29)
- `flipping_a_classifier_needs_a_move_of_score_over_slope`: Flipping a classifier takes a move of at least score over slope. (ch 27, 29)
- `score_of_a_nudged_input_is_score_plus_weighted_nudges`: A nudge of the inputs of a linear model adds the weighted sum of the nudges to the score.
- `worst_small_nudge_moves_the_score_by_size_times_summed_weights`: The worst small nudge. (ch 29)
- `no_nudge_moves_the_score_by_more`: No nudge of at most `size_limit` per input moves the score by more. (ch 29)
- `larger_score_has_larger_share`: A larger score has a larger share. (ch 29)
- `temperature_never_changes_the_ranking`: Temperature changes confidence, never the ranking. (ch 8, 29)
- `critic_of_slope_one_reports_at_most_the_distance`: A critic of slope one cannot report more than the distance. (ch 28, 29)

#### [Perceptron.lean](../../book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean): The perceptron, XOR, and no free lunch: nearness to a boundary.

- `score_is_at_most_distance_to_a_boundary_point`: A point's score is at most its distance to any one point of the boundary.
- `margin_is_a_distance_to_the_boundary`: The margin is a distance to the boundary. (ch 27)
- `one_more_mistake_adds_that_example`: One more mistake adds that example to the weights.
- `each_mistake_moves_weights_along_the_true_direction`: Each mistake moves the weights at least `margin` along the true direction. (ch 27)
- `each_mistake_adds_at_most_radius_squared`: Each mistake adds at most `radius²` to the squared size of the weights, because the example was on ... (ch 27)
- `perceptron_mistake_bound`: The perceptron makes at most `(radius / margin)²` mistakes. (ch 27)
- `no_flat_boundary_splits_xor`: No flat boundary splits XOR. (ch 27)
- `one_lifted_feature_splits_xor`: One lifted feature is enough. (ch 27)
- `one_fold_splits_xor`: One fold is enough. (ch 27)
- `two_flat_scores_do_not_split_xor`: Two classes with a softmax are still flat.
- `table_lookup_fits_anything`: A table lookup is a lift that fits anything. (ch 27)
- `anchor_score_is_size_minus_squared_distance`: The anchor score is the squared size of the input minus the squared distance from the input to the ...
- `flat_layer_names_the_nearest_anchor`: A flat layer with one score per class names the nearest anchor. (ch 27)
- `anchor_scores_highest_at_itself`: So it tells any set of distinct points apart: at an anchor, its own score is the highest.
- `flip_gives_the_opposite_label`: After the flip, the label at that input is the opposite.
- `flipping_twice_gives_the_labelling_back`: Flipping twice gives back the labelling you started with. (ch 27)
- `no_free_lunch`: No free lunch. (ch 27)
- `flat_is_best_on_an_unseen_label`: With no pattern in the labels, flat is best. (ch 27)

### fundamentals-the-shortest-trip/the-shortest-trip

#### [EvenTurns.lean](../../book/fundamentals-the-shortest-trip/the-shortest-trip/EvenTurns.lean): When do trained layers turn evenly?

- `where_training_the_plates_rests_every_turn_is_the_same`: Where training the plates rests, every turn is the same. (ch 18)
- `the_slope_in_every_turning_layer_is_the_slope_in_the_total_turn`: Every layer has the same slope. (ch 18)
- `gradient_descent_on_the_total_turn_keeps_the_differences_between_turns`: Training keeps the differences. (ch 18)

#### [LeastAction.lean](../../book/fundamentals-the-shortest-trip/the-shortest-trip/LeastAction.lean): The trained path as a path of least action.

- `moving_along_the_features_is_moving_least`: Moving only along the features is moving least. (ch 18)
- `gradient_descent_stays_in_the_directions_of_the_features`: Gradient descent never wastes movement. (ch 18)
- `gradient_descent_fit_is_the_nearest_fit`: Training takes the least travel. (ch 14, 18, 46)
- `two_turns_keep_at_most_two_equal_turns`: Even steps lose least. (ch 18)
- `even_turns_keep_more`: Evening out two neighbouring plates never loses length. (ch 18)
- `geometric_mean_of_the_cosines_is_at_most_their_mean`: The geometric mean of the cosines of the turns is at most their arithmetic mean.
- `mean_of_the_cosines_is_at_most_the_cosine_of_the_mean_turn`: The cosine is concave on a half turn, so the mean of the cosines is at most the cosine of the mean ...
- `equal_turns_keep_the_most`: Equal turns keep the most, for any number of plates. (ch 18)

### fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping

#### [DecayAndSpare.lean](../../book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/DecayAndSpare.lean): # Weight decay: where descent goes, spare features, and the kept share

- `DecayAndSpare.descent_with_decay_tends_to_the_ridge_fit_along_every_direction`: Descent with decay tends to the ridge fit, from any weights. (ch 21)
- `DecayAndSpare.tight_spare_features_of_strength_decay_answer_as_ridge_does_for_any_labels`: Tight spare features of strength `decay` answer as ridge does, for any labels. (ch 21)
- `DecayAndSpare.the_kept_share_is_between_half_of_and_all_of_the_smaller_of_ratio_and_one`: The kept share against `strength / decay`, on both sides: it is `ratio / (1 + ratio)`, between half ... (ch 21)

#### [DecayShare.lean](../../book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/DecayShare.lean): Gradient descent with weight decay: the share learned after a number of steps,

- `gradient_descent_with_weight_decay_learns_a_known_share_of_a_pattern`: The share learned.
- `momentum_with_weight_decay_is_momentum_on_the_raised_strength`: Weight decay only raises the strength.
- `a_shrinking_recurrence_with_a_shrinking_push_goes_to_zero`: A sequence that obeys `next = root * now + forcing`, with a forcing that shrinks geometrically ...
- `momentum_from_rest_dies_out_exactly_under_the_edge`: The edge.

#### [StoppingOpen.lean](../../book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/StoppingOpen.lean): Four things that `WhenToStop.lean` left open.

- `error_where_the_summed_residual_is_at_the_noise_level_is_twice_noise_times_learned`: At the step where the summed residual is at the noise level, the summed error is twice the noise ...
- `no_earlier_step_beats_the_noise_level_stop_by_more_than_two`: No earlier step is better than half of the step the rule picks.
- `with_one_threshold_a_later_step_can_be_better_by_any_factor`: A later step can be better by any factor.
- `chance_that_some_held_out_estimate_is_off_is_at_most_hoeffding_times_candidates`: Hoeffding and a union bound for the held-out estimate.
- `error_at_new_inputs_is_the_square_of_the_summed_miss_plus_the_noise_pattern_by_pattern`: At new inputs the noise splits along the patterns and the unlearned signal does not.
- `summed_error_of_two_kinds_of_pattern_dips_twice`: The summed error can fall, rise, fall and rise again.

#### [WhenToStop.lean](../../book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/WhenToStop.lean): When to stop training.

- `expected_error_along_a_pattern_is_unlearned_signal_plus_learned_noise`: The error along a pattern is unlearned signal plus learned noise. (ch 21)
- `pattern_error_is_a_parabola_around_the_best_share`: The error along a pattern is a parabola in the learned share, with its lowest point at ... (ch 21)
- `best_share_to_learn_is_signal_over_signal_plus_noise`: The best share to learn is signal over signal plus noise. (ch 21)
- `error_along_a_pattern_falls_until_the_best_share_and_rises_after`: The error falls until the best share and rises after. (ch 21)
- `best_error_is_between_half_and_all_of_the_smaller_of_signal_and_noise`: The best error is between half and all of the smaller of signal and noise.
- `residual_at_the_noise_level_is_half_way_to_the_best_stop`: When the residual reaches the noise level, the best stop is twice as far. (ch 21)
- `stopping_when_the_residual_reaches_the_noise_level_costs_at_most_twice_the_best`: Stopping when the residual reaches the noise level costs at most twice the best. (ch 21)
- `signal_pattern_error_is_at_most_slowest_shrink_squared_signal_plus_noise`: A pattern that carries signal and is learned at least as fast as `slowest_rate`: after `step_count` ... (ch 21)
- `noise_pattern_error_is_at_most_step_count_times_rate_squared_noise`: A pattern with no signal that is learned slowly: after `step_count` steps it has let in at most ... (ch 21)
- `one_step_count_for_all_patterns_costs_at_most_unlearned_signal_plus_noise_let_in`: One step count for every pattern. (ch 21)
- `step_chosen_on_held_out_data_is_within_twice_the_estimate_error_of_the_best_step`: Stopping on held-out data. (ch 21)
- `small_gradient_means_close_to_the_fully_trained_weights`: A small gradient means training has nearly finished. (ch 21)

### reading-the-proofs/lean-axioms

#### [CountingWithoutAxioms.lean](../../book/reading-the-proofs/lean-axioms/CountingWithoutAxioms.lean): Counting results over the whole numbers and the two truth values, proved with

- `each_fold_doubles_the_pieces`: Each fold doubles the pieces.
- `deep_tent_stack_has_fewer_units_than_pieces_from_three_layers_on`: From three layers on, a deep tent stack has fewer units than pieces.
- `flipping_the_first_bit_flips_the_parity`: Flipping the first bit flips the parity.
- `flipping_any_one_bit_flips_the_parity`: Flipping any one bit flips the parity.
- `two_of_three_labels_agree`: Of three labels that are each `true` or `false`, two are the same.
- `three_inputs_with_two_labels_have_two_that_share_a_label`: Three inputs with two labels: two of them share a label.

### the-squiggly-line-theorem/a-model-that-learns

#### [SineModel.lean](../../book/the-squiggly-line-theorem/a-model-that-learns/SineModel.lean): The sine model: a sum of sines, one for each whole frequency.

- `sine_model_slope_is_at_most_the_sum_of_frequency_times_amplitude`: The slope of a sum of sines is at most the sum of `frequency * |amplitude|`.
- `nearest_distance_of_a_sine_model_is_at_least_the_slope_bound`: Claim 1 of the chapter “The theorem for sines”, lower bound, for the sine model. (ch 5)

### the-squiggly-line-theorem/any-function

#### [Compression.lean](../../book/the-squiggly-line-theorem/any-function/Compression.lean): The squiggly line theorem, for any function.

- `COVERS_WITHIN.squeezing_divides_the_reach`: Closer. (ch 8)
- `squeezing_multiplies_the_slope_limit`: Steeper. (ch 5, 8)
- `squeezing_does_not_change_the_marginals`: No better. (ch 8)
- `squeezed_draw_distance_is_between_the_two_bounds`: A squeezed draw's distance to a data point lies between the vertical error over the slope bound and ...
- `expected_distance_of_squeezed_draws_goes_to_zero`: The average distance of the squeezed draws goes to zero as the factor grows.
- `squiggly_line_theorem_general`: The squiggly line theorem. (ch 8)

#### [Instances.lean](../../book/the-squiggly-line-theorem/any-function/Instances.lean): What it takes to be an instance of the squiggly line theorem.

- `a_model_that_meets_the_conditions_obeys_the_four_claims`: A model that meets the three conditions obeys the four claims. (ch 8, 9)

#### [RandomInputClock.lean](../../book/the-squiggly-line-theorem/any-function/RandomInputClock.lean): The clock of a squeezed model on random inputs.

- `on_random_inputs_a_squeeze_changes_the_target_and_not_the_law_of_training`: On random inputs a squeeze changes the target and not the law of training. (ch 8)
- `a_gradient_step_adds_each_lift_times_its_miss`: One step of gradient descent on the lifted inputs, written out: each example pushes the weights ...
- `the_weights_of_a_series_after_gradient_descent_depend_continuously_on_the_inputs`: The weights after any number of steps of gradient descent move continuously with the inputs, when ...
- `the_features_of_a_fourier_series_repeat_every_turn`: The features of a Fourier series repeat after `2 * PI`, so they are features of a point of the ...
- `on_random_inputs_a_squeezed_fourier_series_has_the_clock_of_the_series_in_law`: On random inputs a squeezed Fourier series has the clock of the series, in law. (ch 8)

#### [SqueezeRobustness.lean](../../book/the-squiggly-line-theorem/any-function/SqueezeRobustness.lean): Robustness of a squeezed model: the smallest change of the input that changes

- `squeezing_divides_the_smallest_move_to_a_label_by_the_factor`: Squeezing divides the smallest move by the factor, exactly. (ch 5, 8)
- `smallest_move_to_a_label_is_between_the_gap_over_the_slope_and_the_reach`: The smallest move is between two bounds. (ch 5)
- `the_smallest_move_to_an_attained_label_is_at_least_the_gap_over_the_slope`: The smallest move to a label that is attained. (ch 5)
- `smallest_move_to_a_label_of_a_squeezed_model_is_between_two_bounds_divided_by_the_factor`: For the squeezed model both bounds are divided by the factor. (ch 5, 8)
- `a_move_of_the_squeezed_reach_changes_the_answer_to_any_label_in_range`: A move of the squeezed reach changes the answer to any label in range. (ch 8)

#### [SqueezeTraining.lean](../../book/the-squiggly-line-theorem/any-function/SqueezeTraining.lean): Training a squeezed model: it is training the model on stretched data.

- `squeezed_family_on_the_data_is_the_family_on_the_stretched_data`: Squeezing the model is stretching the data. (ch 8)
- `a_training_rule_that_reads_only_the_outputs_on_the_data_takes_the_same_path`: Same path, same answers. (ch 8)
- `squeezed_lifted_model_reads_the_lift_at_the_stretched_input`: A squeezed model that is linear in its weights is the model with the lift read at the stretched ...
- `gradient_descent_on_a_squeezed_lift_is_gradient_descent_on_the_stretched_data`: Gradient descent on a squeezed lift is gradient descent on the stretched data. (ch 8)
- `squeezing_divides_the_period`: Squeezing divides the period. (ch 8)
- `a_squeezed_periodic_model_gives_one_output_at_inputs_whole_periods_apart_after_the_stretch`: Two inputs a whole number of periods apart, after the stretch, get one output. (ch 8)
- `on_whole_number_inputs_a_squeeze_and_the_squeeze_plus_the_period_give_the_same_outputs`: On whole-number inputs the squeeze is known only up to the period. (ch 8)
- `a_squeeze_that_makes_two_inputs_collide_costs_at_least_half_the_squared_gap_of_their_labels`: A collision costs half the squared gap of the labels. (ch 8)
- `on_an_even_grid_a_whole_number_squeeze_makes_two_points_collide`: On an even grid a whole-number squeeze makes points collide. (ch 8)
- `a_squeezed_wave_cannot_fit_two_points_that_the_wave_fits`: A squeezed wave can be unable to fit two points that the wave fits. (ch 8)
- `squeezed_amplitude_at_a_multiple_of_the_squeeze`: At a multiple of the squeeze, the squeezed amplitude is the amplitude of the frequency that was ...
- `squeezed_amplitude_is_zero_where_the_squeeze_does_not_divide`: At a frequency the squeeze does not divide, the squeezed amplitude is 0.
- `squeezed_fourier_series_kernel_is_a_sum_of_cosines_at_the_multiplied_frequencies`: The kernel of a squeezed Fourier series is a sum of cosines at the multiplied frequencies. (ch 8)
- `squeezed_fourier_series_stretches_each_sampled_wave_by_its_squeezed_amplitude`: A squeezed Fourier series stretches each sampled wave by its squeezed amplitude.
- `squeezed_fourier_series_learns_the_multiplied_frequency_on_the_clock_of_the_frequency`: The squeezed series learns frequency `squeeze * k` on the clock of frequency `k`. (ch 8)
- `squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide`: The squeezed series never learns a frequency that the squeeze does not divide. (ch 8)
- `with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square`: With amplitudes one over the frequency, the squeeze multiplies the strength of its multiples by its ... (ch 8)

#### [SqueezeWaveSum.lean](../../book/the-squiggly-line-theorem/any-function/SqueezeWaveSum.lean): Squeezing a sum of sines is multiplying every frequency by the squeeze.

- `squeezing_a_sum_of_sines_multiplies_every_frequency_by_the_squeeze_factor`: A squeeze multiplies every frequency and changes nothing else. (ch 8)

#### [SqueezedColumn.lean](../../book/the-squiggly-line-theorem/any-function/SqueezedColumn.lean): Claim 1, "Squeezed", for the models of the tables of the variants that have no

- `a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds`: A curve with a reach and a slope limit is squeezed between two bounds. (ch 10, 11, 62)
- `a_curve_that_repeats_takes_each_of_its_values_within_one_period`: A curve that repeats covers its values within one period. (ch 10, 11, 62)
- `a_surface_that_repeats_in_both_inputs_takes_each_of_its_values_within_one_period`: A curve of two inputs that repeats in each of them covers its values within one period.
- `a_network_on_sines_at_whole_multiples_of_a_frequency_repeats`: A network whose first layer is sines at whole multiples of one frequency repeats after ...
- `the_tent_stack_is_squeezed_between_two_bounds`: The tent stack is squeezed between two bounds, on the unit square. (ch 33, 50)

#### [VariantRows.lean](../../book/the-squiggly-line-theorem/any-function/VariantRows.lean): Cells of the tables of the variants that several models share.

- `average_over_uniform_random_phases_is_the_same_at_every_input`: With a uniform random phase in every wave, the average of anything computed from the phased waves ... (ch 7, 52)
- `average_squared_miss_with_uncorrelated_weights_is_label_squared_plus_the_weighted_features`: A model linear in random weights with mean zero and no correlation has the average squared miss ...
- `average_squared_miss_of_random_sine_and_cosine_pairs_is_the_same_at_every_input`: With a random weight on a sine and on a cosine at each frequency, one variance for the two, the ... (ch 10, 11, 12, 62)
- `average_squared_miss_differs_where_the_feature_differs_in_size`: With one feature and a random weight, two inputs where the feature differs in size have different ... (ch 12)
- `a_squeezed_periodic_curve_takes_each_of_its_values_within_a_period_over_the_squeeze`: A periodic curve squeezed by `squeeze` takes every one of its values within `period / squeeze` of ... (ch 52)
- `a_squeezed_periodic_curve_fits_any_target_made_of_its_values_after_a_small_warp`: Any target made of values of a periodic curve is fitted exactly by the squeezed curve after a warp ... (ch 52)
- `a_sum_of_whole_number_waves_repeats_after_two_pi`: A sum of waves whose frequencies are whole numbers repeats after `2π`, whatever the amplitudes and ... (ch 52)
- `a_model_linear_in_features_with_slope_limits_moves_at_most_the_weighted_slopes`: A model linear in features with slope limits moves by at most the sum of weight size times feature ... (ch 11, 12, 62)
- `sine_moves_at_most_as_much_as_its_angle`: A sine moves by at most as much as its angle.
- `a_sum_of_waves_moves_at_most_amplitude_times_frequency_per_unit`: A sum of waves moves by at most the sum of amplitude times frequency, per unit of input. (ch 1, 52)
- `a_product_of_sines_moves_at_most_the_frequency_times_the_total_change`: A product of sines, one for each coordinate, moves by at most the frequency times the sum of the ...
- `the_tent_layer_has_slope_limit_two`: The tent layer is at most twice as steep as the identity.
- `a_stack_of_tent_layers_has_slope_limit_two_to_the_layers`: `layer_count` tent layers move by at most `2 ^ layer_count` per unit of input. (ch 9, 33)
- `a_sine_layer_has_slope_at_most_the_size_of_its_weights`: A sine layer has slope at most the size of its weights (largest absolute row sum).
- `a_stack_of_sine_layers_has_slope_at_most_the_product_of_the_weight_sizes`: A stack of sine layers has slope at most the product of the sizes of its weights.

### the-squiggly-line-theorem/nearness

#### [Coverage.lean](../../book/the-squiggly-line-theorem/nearness/Coverage.lean): The tube identity.

- `point_is_uncovered_exactly_when_further_than_radius`: A point is uncovered at radius `radius` exactly when it is further than `radius` from the set.
- `mean_distance_equals_uncovered_mass_over_all_radii`: Tube identity. (ch 6)

#### [Oscillation.lean](../../book/the-squiggly-line-theorem/nearness/Oscillation.lean): What "squiggly" has to mean for the conjecture to hold.

- `nearest_distance_is_at_least_zero`: The distance to the nearest point of the line is never negative.
- `nearest_distance_is_at_most_reach`: Covering bound. (ch 1, 6)
- `vertical_error_is_at_most_stretch_times_reach`: The slope tax. (ch 6)
- `covering_model_fits_any_target_after_a_small_warp`: Nearness can be used, by moving the input. (ch 6)
- `expected_nearest_distance_is_at_least_zero`: The expected distance to the nearest point is never negative.
- `average_over_draws_of_the_distance_is_at_most_reach`: For one data point with its label in range, every draw is within `reach`, so the average over the ...
- `expected_nearest_distance_is_at_most_reach`: Covering bound, in expectation.

### the-squiggly-line-theorem/slope

#### [FloatNotation.lean](../../book/the-squiggly-line-theorem/slope/FloatNotation.lean): The sign `₣` for Lean's `Float`.

- `Machine.the_franc_sign_is_another_name_for_float_and_nothing_more`: The sign and the type are the same thing.

#### [QuantisedSandwich.lean](../../book/the-squiggly-line-theorem/slope/QuantisedSandwich.lean): The slope sandwich on numbers of finite precision, with no axiom of choice.

- `Quantised.the_smallest_is_at_most_every_value`: (no doc comment)
- `Quantised.the_smallest_is_one_of_the_values`: (no doc comment)
- `Quantised.on_a_grid_no_point_of_the_curve_is_nearer_than_the_nearest_found_in_the_window`: The nearest squared distance is at most the squared distance to every point of the curve, also to ...
- `Quantised.on_a_grid_the_nearest_squared_distance_is_at_most_the_squared_vertical_error`: The left side of the sandwich: the curve is never further than straight up or down.
- `Quantised.twice_a_product_is_at_most_the_sum_of_the_squares`: (no doc comment)
- `Quantised.a_step_climbed_and_dropped_is_at_most_the_stretch_times_the_step`: Cauchy and Schwarz in the plane, on whole numbers.
- `Quantised.on_a_grid_rounding_the_model_costs_twice_the_rounding_in_the_sandwich`: The right side of the sandwich when the computed model is within `rounding` steps of a model that ...
- `Quantised.on_a_grid_the_squared_vertical_error_is_at_most_the_squared_stretch_times_the_nearest`: The right side of the sandwich for a quantised model with no rounding left over: the same constant ...
- `Quantised.on_a_grid_stacking_two_layers_multiplies_their_slope_limits`: Stacked quantised layers multiply their slope limits.
- `Quantised.on_a_grid_quantised_weights_give_a_slope_limit_of_the_weighted_sum`: A weighted sum of features with quantised weights climbs at most the sum of the size of each weight ...
- `Quantised.on_a_grid_a_curve_comes_within_half_a_step_of_every_value_in_between`: On a grid a curve does not take every value in between, but it comes within half a step's climb of ...
- `Quantised.the_two_extra_bits_say_where_the_dropped_bits_lie`: What the two extra bits of the mantissa remember after `shift + 1` bits are dropped.
- `Quantised.the_rounding_of_a_float_mantissa_is_within_half_a_unit`: Lean's `Float` rounds a mantissa to within half a unit.

#### [Sandwich.lean](../../book/the-squiggly-line-theorem/slope/Sandwich.lean): The slope sandwich.

- `nearest_distance_is_at_most_vertical_distance`: The line is never further away than the vertical error. (ch 4, 5)
- `cauchy_schwarz_in_the_plane`: Cauchy–Schwarz in the plane, in the form that the lower bound needs. (ch 5)
- `vertical_error_is_at_most_stretch_times_nearest_distance`: The vertical error is at most `√(1 + slope_limit²)` times the distance to the line. (ch 1, 5)
- `a_straight_line_is_within_the_vertical_error_over_the_stretch`: The foot of the perpendicular: one point of a straight line is as close as the vertical error over ...
- `a_straight_line_has_the_size_of_its_slope_as_a_slope_limit`: A straight line never climbs faster than the size of its slope.
- `for_a_straight_line_the_nearest_distance_is_the_vertical_error_over_the_stretch`: For a straight line the nearest distance is the vertical error over `√(1 + slope²)`. (ch 5)
- `the_larger_error_on_two_labels_is_at_least_half_of_what_the_slope_cannot_span`: The larger of the two errors is at least half of what the slope limit cannot span. (ch 5)
- `ordered_labels_have_values_within_the_floor_and_the_span`: For two labels in increasing order: move each towards the other by the floor, and the two values ...
- `two_labels_have_values_within_the_floor_and_the_span`: Any two labels have two values, each within the floor of its label and no further apart than the ...
- `rising_with_the_distance_and_levelling_off_keeps_the_slope_limit`: Rising from a start value with the distance from one input, and then staying level, keeps the slope ...
- `some_model_with_the_slope_limit_reaches_the_floor_on_two_labels`: Some model reaches the floor. (ch 5)

### the-squiggly-line-theorem/the-blind-loss

#### [DeepStart.lean](../../book/the-squiggly-line-theorem/the-blind-loss/DeepStart.lean): # The squared error at the start: two moments, any depth, and a bias

- `BlindLoss.DeepStart.the_expected_squared_error_reads_only_the_mean_and_the_mean_square`: The expected squared error of a random output against one label.
- `BlindLoss.DeepStart.outputs_with_equal_first_two_moments_have_equal_expected_squared_error`: Equal first two moments give equal expected squared error, for any two random outputs, on any two ... (ch 7)
- `BlindLoss.DeepStart.an_output_bias_of_mean_zero_adds_its_mean_square_to_the_squared_error`: A bias on the output adds its mean square, if it has mean zero and is independent of the rest of ... (ch 7)
- `BlindLoss.DeepStart.the_layers_read_only_the_weights_below`: (no doc comment)
- `BlindLoss.DeepStart.the_layers_are_measurable_in_their_weights`: (no doc comment)
- `BlindLoss.DeepStart.a_relu_network_of_any_depth_has_expected_squared_output_twice_the_squared_input_over_width`: A ReLU network of any depth has expected squared output `2 × |x|² / input width`. (ch 7)

#### [Initialisation.lean](../../book/the-squiggly-line-theorem/the-blind-loss/Initialisation.lean): Standard initialisation: the squared loss at the start does not see the width.

- `one_outer_weight_as_product`: One outer weight, written as a product over all the units: the weight itself for the chosen unit ...
- `two_outer_weights_as_product`: Two outer weights multiplied, written as a product over all the units.
- `mean_of_one_outer_weight_equals_weight_mean`: The mean of one outer weight, when all are drawn independently from the same distribution, is the ...
- `mean_of_two_outer_weights_multiplied`: Two outer weights multiplied. (ch 7)
- `two_factors_of_weight_or_one_have_a_mean`: A factor that is the weight or 1, times another such factor, has a finite mean as soon as the ...
- `one_outer_weight_has_a_mean`: One outer weight has a finite mean under the draw of all of them.
- `two_outer_weights_multiplied_have_a_mean`: Two outer weights multiplied have a finite mean under the draw of all of them.
- `output_and_squared_output_have_means`: The output of the network and its square both have a finite mean.
- `squared_output_as_sum_over_pairs`: The square of the output is a sum over pairs of hidden units.
- `mean_of_one_pair_term_of_the_squared_output`: One term of the mean squared output.
- `output_mean_is_zero_and_mean_square_has_no_width`: At the start, the mean output is zero and the mean squared output has no width in it. (ch 7)
- `expected_squared_error_at_start_has_no_width`: The expected squared error at the start has no width in it. (ch 7)
- `expected_squared_error_at_start_is_same_at_two_widths`: The same at two widths. (ch 7)

#### [Marginal.lean](../../book/the-squiggly-line-theorem/the-blind-loss/Marginal.lean): A regression loss sees only one-point marginals.

- `expected_loss_at_a_point_is_an_average_over_the_marginal`: The expected loss on one data point is an integral against the one-point marginal. (ch 7)
- `equal_marginals_give_equal_expected_loss`: Marginal lemma. (ch 1, 7, 10)

### the-squiggly-line-theorem/the-sine

#### [CostOfCloseness.lean](../../book/the-squiggly-line-theorem/the-sine/CostOfCloseness.lean): What being closer costs, as two bounds on the slope.

- `coming_within_a_target_distance_needs_a_slope_of_at_least_the_root_of_the_squared_error_ratio_minus_one`: To pass near, a curve has to be steep. (ch 1)
- `a_sine_of_frequency_pi_over_the_target_distance_comes_within_it_at_a_slope_of_amplitude_times_pi_over_it`: For the sine, a slope of `|amplitude| × π / target_distance` is enough. (ch 1)

#### [RandomPhase.lean](../../book/the-squiggly-line-theorem/the-sine/RandomPhase.lean): Waves with a random phase.

- `marginal_of_random_phase_wave_is_profile_at_uniform_phase`: At every input, the wave's output is distributed as the profile at a uniform phase.
- `frequency_does_not_change_the_marginals_of_a_random_phase_wave`: Frequency is invisible in the marginals.
- `sine_on_the_circle_is_continuous`: The sine as a function on the circle of circumference `2 * PI`.
- `frequency_does_not_change_the_marginals_of_a_random_phase_sine`: The frequency of a random-phase sine does not change its one-point marginals. (ch 1, 7)

#### [RowOfBumpsInstance.lean](../../book/the-squiggly-line-theorem/the-sine/RowOfBumpsInstance.lean): A row of bumps with a random shift is an instance of the theorem for any

- `bell_heights_at_the_integers_add_up`: `exp(-rate × n²)` adds up over all the integers.
- `the_squared_distance_to_a_far_centre_is_large`: A centre `2πn` is far from an input of size at most `limit`.
- `the_row_of_bumps_adds_up`: The bumps of the row add up at every input.
- `the_row_of_bumps_repeats_every_two_pi`: The row repeats every `2π`.
- `the_slope_of_a_bump_is_below_a_wider_bell`: The slope of one bump is at most a wider bell over the width.
- `the_row_of_bumps_has_a_slope_limit`: The row of bumps has a slope limit.
- `the_row_profile_is_measurable`: The row is continuous on the circle, so the random row is a random variable at every input.
- `the_random_row_of_bumps_meets_the_conditions_of_the_theorem`: A row of bumps with a random shift meets the three conditions of the theorem for any function, with ... (ch 12)

#### [SineCloser.lean](../../book/the-squiggly-line-theorem/the-sine/SineCloser.lean): The conjecture, settled for sines.

- `an_angle_with_a_given_sine_is_within_half_a_turn`: From any angle, some angle at most half a turn away has any given sine value.
- `sine_covers_its_band_within_half_a_wave`: A real sine of frequency `frequency` takes every value in `[-|amplitude|, |amplitude|]` within ... (ch 1)
- `sine_passes_through_any_point_after_a_phase_shift`: Once the phase matches.
- `random_phase_sine_is_the_usual_sine`: With the phase written as a real number, the random-phase sine is the usual sine.
- `random_phase_sine_covers_its_band_within_half_a_wave`: Every draw of the random-phase sine covers its band within `PI / frequency`.
- `sine_slope_is_at_most_amplitude_times_frequency`: A sine of amplitude `amplitude` and frequency `frequency` has slope at most ... (ch 1, 52)
- `vertical_error_of_a_sine_is_at_most_stretch_times_distance`: The slope sandwich for a sine: its vertical error is at most `√(1 + (amplitude * frequency)²)` ...
- `nearest_distance_of_sine_is_between_two_bounds`: The distance for sines, pinned from both sides, at every data point and every phase. (ch 1)
- `sine_fits_any_target_in_its_band_after_a_small_warp`: A sine fits anything in its band, after a small warp. (ch 1, 49)
- `expected_nearest_distance_of_sine_is_at_most_half_a_wave`: The average distance for sines, with a rate.
- `expected_nearest_distance_of_sine_goes_to_zero`: The average distance for sines, in the limit. (ch 1, 7)
- `closer_but_no_better`: Closer, but no better. (ch 1)

#### [SineInstance.lean](../../book/the-squiggly-line-theorem/the-sine/SineInstance.lean): The sine with a random phase is an instance of the theorem for any function.

- `the_random_phase_sine_meets_the_conditions_of_the_theorem`: The sine with a random phase meets the three conditions of the theorem for any function, with reach ... (ch 1)
- `squeezing_a_random_phase_sine_multiplies_its_frequency`: Squeezing a sine multiplies its frequency. (ch 1)

#### [SquigglyLineTheorem.lean](../../book/the-squiggly-line-theorem/the-sine/SquigglyLineTheorem.lean): The squiggly line theorem, for sines.

- `the_distance_of_a_sine_is_squeezed_between_two_bounds`: Lemma for claim 1. (ch 1)
- `the_average_distance_of_a_sine_goes_to_zero`: Lemma for claim 2. (ch 1)
- `the_average_loss_of_a_sine_does_not_change_with_frequency`: Lemma for claim 3. (ch 1)
- `a_small_warp_fits_any_target_in_the_band`: Lemma for claim 4. (ch 1)
- `squiggly_line_theorem`: The squiggly line theorem (for sines). (ch 1, 4)

#### [Verdict.lean](../../book/the-squiggly-line-theorem/the-sine/Verdict.lean): The verdict on the learning claim.

- `shared_marginals_never_start_closer`: A family with shared one-point marginals never starts closer in a regression loss. (ch 7)
- `higher_frequency_never_starts_closer`: Squiggliness does not lower the training loss.
- `learning_claim_fails_for_random_phase_waves`: The learning claim fails for random-phase waves whose frequency grows with size.
- `learning_claim_fails_for_random_phase_sines`: The experiment of `frequency_isolation.ipynb`, as a theorem: for sines of any amplitude and any ... (ch 1, 7)

### the-squiggly-line-theorem/two-distances

#### [Defs.lean](../../book/the-squiggly-line-theorem/two-distances/Defs.lean): Vocabulary of the squiggly line conjecture.

- `footpoint_is_on_the_line`: The point of the line directly above or below a data point.
- `data_point_is_on_the_line_exactly_when_label_is_output`: A data point is on the line exactly when its label is the model's output.
- `distance_between_data_points_is_by_pythagoras`: Pythagoras, for two data points in the ambient space. (ch 5)

### why-networks-obey-it/a-tent-stack-on-a-clock

#### [AnyLoss.lean](../../book/why-networks-obey-it/a-tent-stack-on-a-clock/AnyLoss.lean): Two statements about the tent stack on a clock that hold for any loss, the

- `TentClock.any_loss_summed_over_all_shifts_is_the_same_at_every_squeeze`: The loss summed over all shifts is the same at every squeeze, for any loss.
- `TentClock.for_any_loss_a_rescaled_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_step`: A rescaled weight with its learning rate divided by the scale squared takes the same step, for any ...

#### [CoveringBound.lean](../../book/why-networks-obey-it/a-tent-stack-on-a-clock/CoveringBound.lean): No set of `n` points can be near to everything.

- `TentClock.the_mean_distance_to_the_nearest_of_the_points_is_at_least_two_over_three_root_pi_count`: The mean distance from a target to the nearest of `count` points is at least ...

#### [MorePlaces.lean](../../book/why-networks-obey-it/a-tent-stack-on-a-clock/MorePlaces.lean): More training places never raise the noise.

- `TentClock.one_more_training_place_never_raises_the_variance_of_a_prediction`: One more training place never raises the noise part.

#### [NoiseAndCleanParts.lean](../../book/why-networks-obey-it/a-tent-stack-on-a-clock/NoiseAndCleanParts.lean): The two parts of the test error past the threshold.

- `TentClock.any_fit_is_the_shortest_fit_plus_a_part_at_right_angles`: A shortest fit is at right angles to the difference from any other fit: Pythagoras.
- `TentClock.past_the_threshold_one_more_feature_never_lowers_the_clean_part_of_the_error`: With every amplitude one, the clean part of the error never falls with one more feature, past the ...
- `TentClock.past_the_threshold_with_falling_amplitudes_the_noise_part_of_the_error_can_rise`: With the amplitudes `1, 1, 1/2, 1/2`, the noise part of the error can rise with one more feature ...

#### [ShortestFit.lean](../../book/why-networks-obey-it/a-tent-stack-on-a-clock/ShortestFit.lean): Gradient descent from zero ends at the shortest weights that fit.

- `TentClock.gradient_descent_from_zero_never_moves_along_a_direction_the_features_cannot_see`: Gradient descent from zero never moves along a direction the features cannot see.
- `TentClock.weights_with_no_part_the_features_cannot_see_are_the_shortest_with_their_outputs`: Weights with no part the features cannot see are the shortest with their outputs.
- `TentClock.gradient_descent_from_zero_ends_at_the_shortest_weights_that_fit`: Gradient descent from zero ends at the shortest weights that fit.

#### [TentClock.lean](../../book/why-networks-obey-it/a-tent-stack-on-a-clock/TentClock.lean): A tent stack on a clock, with a trained last layer.

- `TentClock.a_squeeze_that_shares_no_factor_with_the_clock_reorders_its_places`: A squeeze that shares no factor with the clock reorders its places.
- `TentClock.summed_over_the_clock_a_squeezed_model_is_the_model`: Summed over the clock, a squeezed model is the model.
- `TentClock.the_average_loss_over_all_shifts_is_the_same_at_every_squeeze`: The average loss over all shifts is the same at every squeeze.
- `TentClock.every_frequency_on_the_clock_is_the_squeeze_times_exactly_one_frequency`: Every frequency on the clock is the squeeze times exactly one frequency.
- `TentClock.a_tent_layer_keeps_the_energy_of_the_wave_on_an_odd_clock`: A tent layer keeps the energy of the wave on an odd clock.
- `TentClock.after_a_squeeze_that_shares_no_factor_every_table_of_labels_can_still_be_fitted`: After a squeeze that shares no factor, every table of labels can still be fitted.
- `TentClock.rounding_the_fit_to_a_whole_place_costs_at_most_the_slope_times_the_squeeze_over_twice_the_clock`: Rounding the fit to a whole place costs at most the slope times the squeeze over twice the clock.
- `TentClock.the_two_prices_of_a_squeeze_on_a_clock_are_least_where_they_are_equal`: The two prices of a squeeze on a clock are least where they are equal.
- `TentClock.at_the_best_squeeze_both_prices_vanish_as_the_clock_grows`: At the best squeeze both prices vanish as the clock grows.
- `TentClock.moving_one_place_changes_the_answer_by_at_most_the_slope_times_the_squeeze_over_the_clock`: Moving one place changes the answer by at most the slope times the squeeze over the clock.
- `TentClock.a_tent_layer_merges_two_inputs_and_a_skip_keeps_them_apart`: A tent layer merges two inputs, and a skip keeps them apart.
- `TentClock.the_two_waves_on_each_quarter_of_the_circle`: What the tent and the tent of the place a quarter turn on are, on each of the four quarters of the ...
- `TentClock.a_wave_in_two_phases_tells_every_place_of_the_circle_apart`: A wave in two phases tells every place of the circle apart.
- `TentClock.the_loss_of_a_readout_weight_is_the_loss_of_a_linear_denoiser`: The loss of a readout weight is the loss of a linear denoiser.
- `TentClock.the_readout_loss_is_its_lowest_value_plus_the_curvature_times_the_squared_gap`: The readout loss is its lowest value plus the curvature times the squared gap.
- `TentClock.gradient_descent_on_a_readout_weight_multiplies_its_gap_by_the_same_factor_at_every_step`: Gradient descent on a readout weight multiplies its gap by the same factor at every step.
- `TentClock.the_readout_converges_exactly_when_the_step_times_the_sharpness_is_under_two`: The readout converges exactly when the step times the sharpness is under two.
- `TentClock.the_direction_with_more_strength_is_learned_first`: The direction with more strength is learned first.
- `TentClock.a_squeeze_that_multiplies_the_strength_of_the_target_shrinks_its_gap_faster`: A squeeze that multiplies the strength of the target shrinks its gap faster.
- `TentClock.weight_decay_shrinks_a_weak_direction_more_than_a_strong_one`: Weight decay shrinks a weak direction more than a strong one.
- `TentClock.less_weight_decay_is_flatter_and_farther`: Less weight decay is flatter and farther.
- `TentClock.a_floor_caps_the_noise_a_direction_lets_into_its_weight`: A floor caps the noise a direction lets into its weight.
- `TentClock.pruning_a_readout_direction_costs_at_most_its_strength_times_its_target_squared`: Pruning a readout direction costs at most its strength times its target squared.
- `TentClock.moving_a_readout_weight_costs_the_curvature_times_the_squared_move`: Moving a readout weight costs the curvature times the squared move.
- `TentClock.a_rescaled_readout_weight_with_its_step_divided_by_the_scale_squared_takes_the_same_steps`: A rescaled readout weight with its step divided by the scale squared takes the same steps.
- `TentClock.the_noise_in_the_weight_of_a_feature_is_set_by_what_is_left_of_it`: The noise in the weight of a feature is set by what is left of it.
- `TentClock.one_more_feature_can_only_shorten_what_is_left_of_a_feature`: One more feature can only shorten what is left of a feature.
- `TentClock.past_the_threshold_one_more_feature_never_lengthens_the_shortest_weights`: Past the threshold one more feature never lengthens the shortest weights.
- `TentClock.on_waves_orthonormal_over_the_clock_the_error_is_the_squared_length_of_the_weights_through_the_amplitudes`: On waves orthonormal over the clock, the error is the squared length of the weights through the ...
- `TentClock.weights_that_fit_with_a_weak_spare_feature_for_each_training_point_are_as_long_as_the_ridge_loss_over_the_floor`: Weights that fit with a weak spare feature for each training point are as long as the ridge loss ...
- `TentClock.the_spare_weight_of_a_training_point_is_what_the_waves_left_of_its_label_over_the_height`: With a spare feature for each training point, the spare weight is what the waves left of the label ...
- `TentClock.the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared`: The expected squared error of a readout weight is least at the decay `noise² / target²`, whatever ...
- `TentClock.reordering_the_places_does_not_change_the_gram_matrix`: Reordering the rows of the features does not change their Gram matrix.
- `TentClock.a_squeeze_commutes_with_the_whitening`: A squeeze commutes with the whitening.
- `TentClock.a_squeeze_by_a_factor_with_an_inverse_reorders_the_clock`: On a clock, multiplying by a factor that has an inverse reorders the places.

#### [WholeLayer.lean](../../book/why-networks-obey-it/a-tent-stack-on-a-clock/WholeLayer.lean): The loss of the whole trained layer is the sum of the losses of its directions.

- `TentClock.a_trained_layer_has_orthonormal_directions_that_it_only_stretches`: A trained layer has directions of its own.
- `TentClock.the_loss_of_the_whole_trained_layer_is_the_sum_of_the_losses_of_its_directions`: The loss of the whole trained layer is the sum of the losses of its directions, plus a part that no ...
- `TentClock.a_step_of_the_whole_layer_is_a_step_of_each_direction_on_its_own`: A step of gradient descent on the whole layer is one step in each direction, each on its own.

### why-networks-obey-it/the-kernel

#### [LinearHabits.lean](../../book/why-networks-obey-it/the-kernel/LinearHabits.lean): The habits of training, for any model that is linear in its weights.

- `LinearHabits.the_loss_after_a_move_is_the_loss_plus_the_slope_along_it_plus_the_move_cost`: The loss after any move, fit or not.
- `LinearHabits.the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost`: A move away from the fit costs exactly the move cost. (ch 11, 12)
- `LinearHabits.weights_with_the_least_decayed_loss_are_a_fit`: A weight vector that no other beats is a fit. (ch 11)
- `LinearHabits.less_decay_gives_a_longer_fit_in_a_flatter_loss`: Less weight decay is flatter and farther. (ch 10, 11, 12, 62)
- `LinearHabits.deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit`: Deleting one weight at a fit has an exact price: its square times what one unit of it costs. (ch 11, 12, 62)
- `LinearHabits.gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two`: The edge of stability. (ch 11, 12, 62)

### why-networks-obey-it/travel

#### [TravelSteps.lean](../../book/why-networks-obey-it/travel/TravelSteps.lean): Three things about travel: a stronger kernel gives a strictly shorter trip, the

- `with_tight_features_a_stronger_kernel_gives_a_strictly_shorter_trip`: With tight features, a stronger kernel gives a strictly shorter trip. (ch 10)
- `the_error_after_any_number_of_steps_lies_between_two_powers`: The error after any number of steps lies between two powers. (ch 10)
- `the_number_of_steps_to_a_tolerance_is_bounded_above_and_below_by_the_strengths`: The number of steps to a tolerance is bounded on both sides. (ch 10)
- `some_move_changes_the_answer_difference_by_the_travel_times_the_feature_gap`: Some move attains the slope bound. (ch 10)
- `some_move_changes_the_slope_by_the_travel_times_the_slope_of_the_features`: Along the derivative of the features the slope changes by the travel times the slope of the ... (ch 10)
