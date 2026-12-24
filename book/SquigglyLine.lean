/-
The Squiggly Line Theorem, formalised.

The files come in three groups, one folder each. The first proves the
theorem. The second carries it to networks and to parameter space. The third
is supporting material: the same tools pointed at known puzzles, none of it
needed for the theorem. The README lists the files in the same groups.

## 0. Style

`reading-the-proofs/reading-a-proof/Style.lean` holds the proof step `unfold_named_pieces` and
the names `RealFunction` and `PI`. `book/notes/lean/STYLE.md` sets out how every statement
is written.

## 1. The theorem

In `SquigglyLine/Theorem/`.

| File                  | Contents                                                       |
|-----------------------|----------------------------------------------------------------|
| `Defs`                | the curve, the data, the two costs                             |
| `RandomFunction`      | a randomly initialised model, its marginals, its expected cost |
| `Conjecture`          | the original conjecture and the learning claim, as statements  |
| `Sandwich`            | `vertical / √(1 + K²) ≤ nearest ≤ vertical`                    |
| `QuantisedSandwich`   | the sandwich on whole numbers, with no axiom of choice         |
| `FloatNotation`       | the sign for `Float`, a label only                             |
| `WeightSpaceEditing`  | what moves in the function when a weight moves                 |
| `Coverage`            | mean distance = uncovered mass integrated over tube radii      |
| `Marginal`            | a regression loss sees only one-point marginals                |
| `Oscillation`         | `nearest ≤ ρ` when `f` covers the labels within `ρ`; the warp  |
| `RandomPhase`         | frequency does not change the marginals of a random-phase wave |
| `SineCloser`          | sines: `vertical / √(1 + (A w)²) ≤ nearest ≤ π / w`            |
| `Verdict`             | so the learning claim fails for random-phase waves             |
| `SquigglyLineTheorem` | the four statements for sines, as one theorem                  |
| `Compression`         | any function squeezed by `w`: closer, steeper, no better       |
| `Instances`           | the three conditions as one structure; a model that meets them |
| `SineInstance`        | the sine with a random phase meets the three conditions        |
| `CostOfCloseness`     | coming within `ε` of a point needs a slope of about `v / ε`    |
| `SqueezeWaveSum`      | a squeeze multiplies every frequency of a sum of sines         |
| `Vocabulary`          | readable second names for the above; proves nothing            |

`SquigglyLine/Tests/` checks that each restyled statement says what its
original said.

| File                        | Contents                                         |
|-----------------------------|--------------------------------------------------|
| `Tests/StatementsUnchanged` | restyled statements against their original text  |

## 2. Networks and parameter space

In `SquigglyLine/Networks/`.

| File              | Contents                                                              |
|-------------------|-----------------------------------------------------------------------|
| `NarrowChain`     | one neuron per layer: the network never turns                         |
| `Depth`           | `L` two-neuron layers turn `2 ^ L - 1` times                          |
| `TentCloser`      | and pass within `1 / 2 ^ L` of every point of the unit square         |
| `Bridge`          | `L` folds are one Fourier term of frequency `2 ^ L`                   |
| `TentWave`        | `L` folds are a squeezed draw of a random tent wave, an instance      |
| `HyperEggCartonFold` | folds on every input fill the cube within `1 / 2 ^ L`             |
| `Polarizer`       | ReLU is a projection; a turn keeps `cos θ`; small turns survive       |
| `ThreePolarizers` | Malus's law, the plate chain, and more plates arriving closer         |
| `StepLimits` | many small turns lose `distance² / (2 N)` in the limit; more plates never hurt; the lag behind a moving well |
| `TrainedPlate`    | a plate with a chosen angle is a mask, and a phase plate for circular light |
| `TravellingLight` | a gap keeps each wave; a brighter lamp changes no answer; one plate cannot steer lamp light |
| `MarkovChains`    | merged stays merged; the photon's chain; training with tight features |
| `LinearModel`     | parameter space: a budget of movement buys `ε / d` of the loss        |
| `ExchangeRate`    | tight features: `travel = ‖residual‖ / √c`                            |
| `Kernel`          | same kernel: same gradient-descent path and same travel               |
| `LinearHabits` | any model linear in its weights: forgetting, pruning, decay, edge of stability |
| `PhasedWaves` | trained amplitudes and phases: forgetting, pruning and decay of the best waves |
| `SineDepth` | bounded weights: one sine layer needs units exponential in the depth of a stack |
| `DoubleDescent`   | a near fit is tame; travel is large only where the kernel is weak     |
| `DoubleDescentShape` | the weakest strength dips where parameters equal training points |
| `EggCartonFeatures` | travel never rises past the threshold, and the slope of each egg-carton feature |
| `DoubleDescentNoise` | expected test error = clean error + noise variance × amplification; the peak and the second descent of the amplification |
| `AmplificationByPattern` | the amplification of label noise is the sum over the patterns of use squared over strength |
| `DoubleDescentSides` | which side of the peak is better: two lines in the noise variance; the best model on the left; one share of the noise per feature at the training inputs |
| `LabelNoiseScores` | finding wrong labels: a linear score moves by the shift times one weight; a wrong label and a sharp curve give the same labels; test samples where left and right disagree decide; what a distilled student can drop of the noise |
| `ContradictingLabels` | the same input with two labels: the loss is the loss against the mean labels plus the spread; cross-entropy is least at the share of each label; two copies a gap apart need a slope of the difference over the gap |
| `Initialisation`  | one hidden layer: the expected squared error at the start has no width in it |
| `Lift`            | squiggly below is flat above; slope ≤ tilt × stretch; kernel trick   |
| `FourierLift`     | the Fourier lift stretches by at most `w`; its kernel sees only gaps  |
| `RadialBasis`     | a bump of width `σ` has slope ≤ `1 / σ`; narrow bumps fit anything   |
| `Positions`       | sinusoidal overlap sees only the gap; rotary; relative bias; table   |
| `EggCartonTransformer` | the attention score is an egg carton; rotary is a sine of the gap |
| `FrequencyDomainHead`  | Q, K, V as waves: the product on the waves; a gap head keeps each wave |
| `RandomFourier`   | the Fourier-lift kernel, averaged over frequencies, is the bump      |
| `Kink`            | the kink on a one-line egg carton is still, and is a cheapest step    |

## 3. Supporting material

### How training moves

In `SquigglyLine/Supporting/Training/`.

| File              | Contents                                                         |
|-------------------|------------------------------------------------------------------|
| `LeastAction`     | gradient descent reaches the nearest fit; even steps lose least  |
| `EvenTurns` | trained plate angles rest only at equal turns; training on the total turn keeps the differences |
| `SpectralBias`    | each kernel direction shrinks by `(1 - η lam)^t`; strong first   |
| `KernelSpectrum`  | the whole error as a sum over directions; sampled waves, evenly spaced |
| `EdgeOfStability` | that error shrinks iff `η lam < 2`, and grows past it            |
| `Reparam`         | rescaling: same function, flatter by `c²`, farther by `|c|`      |
| `SmallSteps`      | a square-law loss over `N` steps is at most `c D² / N`           |
| `WeightDecay`     | weight decay leaves `mu / (lam + mu)`; early stopping matches it |
| `TravelSum`       | travel squared is the sum of residual squared over strength, and its mean under label noise; a new training row never raises the weakest strength |
| `WhenToStop` | the best stop for one pattern (signal over signal plus noise), the discrepancy principle within a factor two, one step count for all patterns, stopping on held-out data |
| `StoppingOpen` | the discrepancy principle with one threshold, the size of the held-out error, the error at new inputs, and a curve that dips twice |
| `DecayShare` | the share learned under weight decay after a number of steps; the momentum edge with decay |
| `BatchSize`       | two small steps = one big step minus an `η²` cross-kernel term   |
| `ComputeBudget`   | `A / N + B / D` with `N D` fixed is least when the terms balance |
| `CrossEntropy`    | softmax loss pushes by prediction minus label; same kernel       |
| `GanGame`         | the best critic predicts the real share; the players spiral      |
| `PolicyGradient`  | the push is action taken minus prediction, times the reward      |
| `HardLabelFloors` | weight decay and early stopping give a larger input a larger lead; label smoothing gives every input the same |
| `Dropout`         | expected dropout loss = loss + `v` × squared shares: weight decay |
| `Perceptron`      | margin is nearness; at most `(R / γ)²` mistakes; XOR; no free lunch |
| `Symmetry`        | rescaling: gradient ⟂ weights, they only grow; `a² − b²` is kept    |
| `StepRules`       | Adam's step is a sign; clipping caps travel; subspaces; rounding    |
| `AdamWeakDirections` | a memoryless Adam step moves a weak weight without a wait, and leaves a turned weak direction where it was |
| `AdamW`           | decay inside Adam is rescaled away; outside it shrinks by `1 − η μ` |
| `Optimisers`      | schedules multiply; condition number; momentum's edge; SGD on average |
| `DiagonalPenalty` | how much of the curvature the diagonal penalty keeps           |
| `PacBayes`        | the test loss of randomly shifted weights against their divergence |
| `DeepFloor`       | the flattest scaling of the layers of a deep ReLU network       |
| `Climb`           | when the sharpness rises: two layers yes, a saturating unit no |
| `ComingBack`      | a run that settles lands under the edge; two linear layers of any width come back |
| `TurningTwice`    | a condition under which the error at new inputs turns twice |
| `ReluStrengths`   | a ReLU layer on the circle: the smooth waves are the strong ones |
| `Regularisers`    | lasso zeroes; input noise and adversarial training charge slope; mixup |

### What a fit does to new inputs

In `SquigglyLine/Supporting/NewInputs/`.

| File                | Contents                                                         |
|---------------------|------------------------------------------------------------------|
| `SameKernel`        | same kernel and test row: same prediction at every step          |
| `BenignOverfitting` | the nearest fit swallows noise; junk features cap the damage     |
| `BiasVariance`      | expected squared error = bias² + variance; the floor is the dial |
| `ManyDirections` | bias and variance over many directions; the best floor for two; the best decay of a ridge fit |
| `Forgetting`        | a new task changes old errors through the cross kernel only      |
| `Steadfastness` | the stubbornness order of patterns and the steadfastness order of points as definitions; when the set of the most steadfast points settles as the model grows |
| `SteadfastOpened` | when points learned last resist longest, the influence of a point's own label, and the limits of `K[i, i]` |
| `Pruning`           | pruning subtracts a kernel: slower, farther; when a ticket wins  |
| `Dimple`            | gentle on the data manifold, steep off it: loss blind, fragile   |
| `GaussianJunk`      | fitted noise with Gaussian features costs exactly `n / (D − n − 1)` |
| `DimpleLayer`       | a first-layer weight that reads a zero coordinate does not train |
| `CurvedSheetTraining` | on a curved sheet weight decay, noise and the worst step across act as on a flat one; on a sphere noise or a step along the tangent does not |
| `LotteryRetraining` | the loss after the best retraining is weight² over twice its inverse-Hessian entry |
| `Averaging`         | ensemble error = mean error − spread; the ideal denoiser averages |
| `Neighbours`        | nearest-neighbour error ≤ slope × distance; k-means; contrastive   |
| `Mixing`            | graph nets blur; noising schedule; augmentation; baseline; guidance |
| `OnAverage`         | absolute error is least at a median; random directions overlap 1/d |
| `Counting`          | between two counts is a half; denoisers blend; counting costs slope |

### The shape of a network

In `SquigglyLine/Supporting/NetworkShape/`.

| File                     | Contents                                                            |
|--------------------------|---------------------------------------------------------------------|
| `DepthSeparation`        | one hidden layer needs `2^(L+1) - 1` units to follow `L + 1` tent layers, and no fewer will do |
| `SlopeOverError`  | for every slope some function costs one hidden layer at least slope over twice the error, less one, units |
| `WaveAgainstRamps`       | one hidden layer needs a unit per half wave to follow a sine that is set by two numbers |
| `UniversalApproximation` | `2n` ReLU units in one layer are within `2K / n` of `f`             |
| `Capacity`               | storing arbitrary labels costs a parameter, or a bit, for each      |
| `SkipAndNorm`            | a skip is a bypass (never dims); a norm is an amplifier             |
| `VanishingGradients`     | a gain below one dies, above one blows up; gradients likewise       |
| `Bottleneck`             | labels ≤ places after any layer ≤ inputs; full compression          |
| `CodeLength`             | a fold loses one bit; loss ≥ entropy; travel² is description length |
| `NeuralCollapse`         | `K` unit arrows: every pair ≤ `c` forces `(K - 1) c ≥ -1`           |
| `CountingWithoutAxioms` | tent folds, parity and the smallest pigeonhole over `Nat` and `Bool`, each proved with no axiom |
| `ModeConnectivity`       | linear in weights: no hill between fits; `a * b`: the hill          |
| `Attention`              | attention averages, so it never spreads tokens; one head = one step |
| `SignedDistance`         | the theorem's distance is a distance field: slope ≤ 1; safe steps   |
| `NetworkSlope`           | slope ≤ product of layers; flipping costs score / slope; temperature |
| `Gain`                   | a fold keeps half (He initialisation); a Bellman sweep has slope `γ` |
| `Eikonal`                | toward the nearest point the distance falls at rate exactly one     |
| `AttentionRate`          | bounded scores: each layer shrinks the spread by `1 − exp(−2B)`     |
| `KolmogorovArnold`       | a node of edge curves is within `2 × slope / n` of a ReLU layer     |
| `RmsNorm`                | RMSNorm forgets the scale; pre-norm leaves the skip path alone     |
| `Residual`               | a skip keeps points apart; turns are bought in the branch; LSTM cell |
| `BothPieces` | a skip alone grows, an amplifier alone stays dead, both keep the size; a turned-down skip needs none |
| `Activations`            | sigmoid slope ≤ 1/4; leaky ReLU; max pooling; spectral normalisation |
| `Convolution`            | conv slope ≤ summed kernel; local window `L n`; stride is squeezing  |
| `ConvolutionDepth` | no one layer of the same width computes what a deeper stack does |
| `Mixtures`               | gates add slope via expert spread; VAE penalty; softmax bottleneck   |
| `HardChoices`            | straight-through trick; a cold softmax picks; Hopfield recall       |
| `Temperature`            | colder samples score higher on average; a codebook snaps to nearest |
| `AttentionHeads` | a halved skip still merges the tokens; the lead a head needs; a stack of linear heads is gradient descent; the slope of a head is a covariance |
| `StepRulesTravel` | Adam without memory ignores clipping; Adam's travel is at most steps × rate × √weights; clipped steps needed for a distance; every fit is at least the travel away |
| `DerivedModelTerm` | the best split is the only one and how it grows; a model term derived from a bound |
| `EveryStep`       | descent reaches the fit below the edge; nearly equal kernels, every step |
| `TrainingRules`   | momentum and weight decay see only the kernel; Adam does not        |
| `TravelSteps`     | a stronger kernel, a strictly shorter trip; steps bounded by the strengths |
| `BypassAngle`     | plates with a bypass halve the tangent; a slope one branch merges inputs |
| `SoftLabels` | cross-entropy is at least the entropy of the labels, with equality only at the labels; zero scores cost the log of the class count; sigmoid is a two-class softmax |
| `GanStepRules` | extragradient multiplies the distance by `1 − r² + r⁴`; alternating steps keep a tilted ellipse; two rates still spiral outward |
| `NormalisedWeights` | a scale invariant loss has its slope divided by the scale; a decay step at right angles; the length where decay and the step balance; decay pulls two layers into balance |
| `RotaryPositions` | rotary with many frequencies sees only the gap; one frequency repeats after its period; table rows never read stay where they started |
| `DropoutOneFeature` | one feature: dropout is least at the least-squares weight times the keep share; dropout does not see a rescaling of a feature |
| `HalvingTime` | halving the error of a pattern takes between `1 / (2 rate)` and `log 2 / rate` steps |
| `ConvolutionShift` | a convolution moves with its input; after a stride an even shift moves half as far; the blur `[1,2,1]/4` weakens a wave by `cos²(π f)` |
| `NearnessFacts` | nearest-neighbour error ≤ twice the best error; k-means can stop short of the best; units decide who is nearest |
| `MovingAverage` | a moving average is a weighted sum of the past weights, shares adding to `1 − decay ^ steps`; a blend of two crossed fits of a product is above the target |
| `TemperatureAndBoundary` | temperature divides the slope and leaves a certificate alone; a linear score is zero exactly `|score| / ‖weights‖` away |
| `XorWithReLUs` | two ReLUs split XOR; one ReLU does not |
| `BumpSums` | a sum of bumps is small far from every centre; heights are bounded when the bumps barely overlap |
| `PushThrough` | ridge on the features equals ridge on the kernel |
| `CodeLengthFacts` | a code shortens only a small share of the strings; mixing in a uniform guess caps the cost of a label |
| `BitsOfALayer` | a right network has no more labels than its layer has codes |
| `StoringManyClasses` | storing every labelling of `c` classes needs `c ^ n` settings |
| `ManyClasses` | many classes on a linear model: convex; on separable data the loss has no lowest point; weight decay gives one minimiser; squared error on a sigmoid stops pushing |
| `DropoutManyFeatures` | dropout with many features: one minimiser, its gradient, the mask law, the best keep share; the plain length can grow |
| `ConvolutionStacks` | a stack of convolutions moves by at most the summed kernel to the layer count, not always reached; the window of a strided stack; odd shifts; aliasing |
| `MixingLimits` | a sparse graph blurs in blocks of layers; a link to the input keeps a spread; the noise of a baseline; random directions rarely overlap |
| `NormLayers` | layer norm, batch norm and weight norm are scale invariant; a step from longer weights is a smaller step |
| `RestingTurn` | at the resting length each step with weight decay turns scale-free weights by `arccos (1 − rate × decay)` |
| `PositionLimits` | a matrix between sinusoidal signals keeps the gap rule only as a turn times a scale; distinct whole positions never tie |
| `FourierLimits` | the slope of a Fourier series lift; aliasing of a sampled wave; the variance of random features; the Gaussian kernel for vectors |
| `GanLimits` | the penalised game and optimism converge exactly where stated; running averages; the cross-entropy game near rest |
| `SafeSteps` | a step shorter than `|score| / slope` misses the surface; a learned field is traced with its error as a margin |
| `NearestMean` | for class means of equal length the nearest mean is the one with the largest overlap; centred class means add to zero |
| `RealArchitectures` | a residual stack with a slope budget is at most `e ^ budget` steep at any depth; the first Adam step has the size of the learning rate; a LoRA adapter changes the weights by at most its rank; more heads at one width give score tables of lower rank; a pre-norm stream grows at most linearly; a stack of window layers reads a window of depth times radius; with strides each layer's reach counts times the jump; batch norm in a batch of two keeps only which value is larger; an LSTM memory grows by at most one a step; an Adam step is at most a number set by the two decays times the rate |
| `RecurrentRate` | one recurrent weight is stable below two over the squared slope of its power and unstable above; the bias of a forget gate is stable at every rate below two, whatever the number of steps |
| `Warmup` | a warm-up does not make a final rate past the edge stable while the sharpness is fixed |
| `ChronoGate` | a chrono-initialised forget gate is within one over the span of one, for a known share of the draws |
| `SlopeBudget` | a network built from fold blocks with a slope budget: no input within margin over slope changes its answer; rounding moves it by at most depth times `e ^ budget` times the rounding error; every block can be run backwards; the gradient neither explodes nor vanishes; a nudge of the scores moves a log-probability by at most twice the nudge |
| `StagewiseTraining` | training the network with a slope budget one block at a time: the weights that solve the normal equations are the best ones; a block added with any shrinkage up to two never raises the squared error; dividing by the norm keeps the slope promise; the budget the data needs is read from the data |
| `WindowAttention` | the slope limit of the assembled window-attention block: sparsemax weights, gate matches and clipped values, and the number to divide the block by |
| `ReadoutByCrossEntropy` | a readout step that solves a quadratic bound never raises the cross-entropy, with no step size |
| `ConvolutionNorm` | the largest singular value of a circular convolution is the largest one among its Fourier symbols, and it is reached |
| `RoundingAndBackwards` | the rounded readout, the certificate after rounding, and the whole stack run backwards with inexact blocks |
| `ScalingLaws` | the scaling law for the data: a model with a slope limit that fits a grid of `grid_size ^ dimension` inputs is within the two slopes over twice the grid size of the target, so the exponent of the data is one over the dimension |
| `ScalingLimits` | the scaling law for the data with slope limits on the cube only; no method beats slope over twice the grid size on the worst target with fewer inputs than small cubes; random inputs leave a point uncovered with share at most cells times the chance of a miss |
| `WidthLaw` | a solved readout over `width` random features has mean squared training error at most `bound ^ 2 / width` |
| `NormCertificate` | a check in whole numbers that a stored matrix does not stretch |
| `AdamMemory` | Adam with memory and `eps = 0` does not see a rescaling of the loss, decay inside is rescaled and decoupled decay is not; rounding through a deep stack |
| `Crossings` | a one-head layer crosses a level fewer times than it has tokens |
| `BestStep` | no rate of a linear head on linear regression prompts beats `1 / (examples + width + 1)` |
| `JensenAndDenoiserLimits` | Jensen for an averaged log loss; differing members make a blend strictly better; the two noise limits of the ideal denoiser; where its sampler can end |
| `HeatRamp` | after heat the ramp cut off at the bound is the steepest curve of its class; the average capped distance in closed form |
| `HeatWaveSum` | sums of waves after heat: the average distance, what vanishes and warps, the worst error over all phases |
| `HeatSeveralInputs` | heat on inputs of any dimension: slope, cost, one wave, the noise charge |
| `StopsAndGaps` | k-means moves points only finitely often; the gradient of the contrastive loss in the query; a spot of the cube far from a few points |
| `WholeVectorsAndCooling` | ReLU on a vector has slope limit one; a certificate over every class; scaling an inner layer; softmax entropy does not rise as it is cooled; the distance to a set as a critic |
| `RidgeAndGram` | both ridge matrices invert; leave-one-out from one solve; gradient descent gives the start plus kernels; a table of no negative strength is inner products |
| `PlacesAndEntropy` | the floor on the errors of a layer that mixes labels; the entropy of its places is bounded and does not rise |
| `FreeLunchAndBoundary` | no free lunch for a learner that sees the other labels; distance to a flat boundary; perceptron mistakes under scaling |
| `CountingChances` | the Occam bound for prefix-free rules; next-label chances add to one; the length of Laplace's rule; the exact number of folded inputs |
| `CoverAndRecall` | Cover's count; the sharp count of turns of one hidden layer; the output of softmax recall; a narrow table is far from the identity |

## 4. Connections to other problems

In `SquigglyLine/Connections/`. Each file proves a small fact that this
project shares with a famous open problem. None is a step towards solving
one. The notes are in `book/notes/connections/`.

| File           | Contents                                                          |
|----------------|-------------------------------------------------------------------|
| `SturmCount`   | the wave in a smooth landscape: it has as many zeros as there are energies below its own (Sturm), and neighbouring zeros are half a local wave apart |
| `PrimeWaves`   | the waves of two primes reach every pair of phases and cover their band within a finite reach |
| `ParityZigzag` | parity flips with every bit; deep tents compute it; a shallow network needs a unit per bit, less one |
| `ParityCounts` | the four claims of the parity network on the counts: both bits one count away |
| `ClosePrimes`  | two close primes keep their wave from a label for a stretch longer than any reach |
| `VariantRows`  | flat, vanishing, warp and slope limits that many models of the variants tables share |
| `RandomInputClock` | on random inputs a squeezed model trains, in law, as the model trains on the target without the squeeze |
| `SquigglesPerParameter` | squiggles per number: steps pay a unit each at any depth; one wave pays in the size of its frequency; a leaky ReLU layer is a ReLU layer plus a line |
| `SquigglePieces` | a line crosses a level at most once per straight piece: a ReLU stack of width `w` and depth `d` makes at most `(w + 1) ^ d` squiggles, `K` steps reach `K`, a leaky layer at most `K + 1` |
| `WaveSumSquiggles` | a sum of `K` waves changes sign at most `2 K` times on a stretch shorter than half a period of the fastest |
| `LacunaryZigzag` | a lacunary sum with growth above `1 + π / 2` zigzags once per period of its fastest wave; a ReLU layer that follows it pays a unit per zigzag |
| `TestTimeCompute` | more samples at test time: averaging keeps the bias and divides the noise by the count; tries with an exact checker fail geometrically; a vote of three helps above one half |

**A tent stack on a clock**

| File | Contents |
|---|---|
| `WholeLayer` | the loss of the whole trained layer is the sum of the losses of its directions |
| `CoveringBound` | the mean distance to the nearest of `n` points is at least `2 / (3 √(π n))` |
| `NoiseAndCleanParts` | past the threshold the clean part cannot fall (equal amplitudes); the noise part can rise (falling amplitudes) |
| `AnyLoss` | for any loss: flat over all shifts, and the same step after rescaling a weight |
| `SqueezedColumn` | the distance is squeezed between two bounds, for the models of the tables that repeat, and for the tent stack |
| `SeveralDimensions` | the denoiser's slope is a weighted covariance over the noise squared; one softmax layer is it; the density of noisy points is heated |
| `MorePlaces`     | one more training place never raises the variance of a least squares prediction |
| `BumpTable` | the bump table of distinct points is positive definite; ridge heights; leave-one-out |
| `SignedField` | the signed distance has slope ≤ 1; gradient of length one; a traced ray never passes a hit |
| `Simplex` | the simplex exists in `K - 1` dimensions, not fewer, and alone reaches the limit |
| `RareCounts` | when a rare count is pulled below half way; fixed points of the smoothed step |
| `StridedSamples` | strides on samples: the distance bound with sampling error; aliasing |
| `RowOfBumpsInstance` | a row of bumps with a random shift meets the three conditions |
| `Depth`               | a unit, layers of norm `g` and sigmoid stacks through depth    |
| `DeepStart`           | the squared output of a ReLU network of any depth at the start |
| `Moves`               | gradient descent is never farther than the travel; one input   |
| `DecayAndSpare`       | descent with decay, spare features and the kept share          |
| `UnderAndOver`        | under the momentum edge; the two swapped points                |
| `HessianScale`        | the Hessian under rescaling; the sharpness of a chain          |
| `Shares`              | repeated features; the share of noise a projection keeps       |
| `Overlap`             | deleting one weight when features overlap                      |
| `TestTimeOpen` | a vote of any number, the noisy checker on bell-curve numbers, and when one more loop beats more samples |
| `TurnsAtTestTime` | a checker over flat samples follows any curve; a vote and an average can add turns |
| `LoopedAttention` | looped attention with token-dependent scores shrinks, with the input mixed in, while the share kept is small for the sharpness; past that it can spread two states |
-/
-- 0. How statements are written
import «reading-the-proofs».«reading-a-proof».Style
-- 1. The theorem
import «the-squiggly-line-theorem».«two-distances».Defs
import «the-squiggly-line-theorem».«the-blind-loss».RandomFunction
import «the-squiggly-line-theorem».«two-distances».Conjecture
import «the-squiggly-line-theorem».slope.Sandwich
import «the-squiggly-line-theorem».slope.QuantisedSandwich
import «the-squiggly-line-theorem».slope.FloatNotation
import «connection-to-the-shape-of-a-network».«network-slope».WeightSpaceEditing
import «the-squiggly-line-theorem».nearness.Coverage
import «the-squiggly-line-theorem».«the-blind-loss».Marginal
import «the-squiggly-line-theorem».nearness.Oscillation
import «the-squiggly-line-theorem».«the-sine».RandomPhase
import «the-squiggly-line-theorem».«the-sine».SineCloser
import «the-squiggly-line-theorem».«the-sine».Verdict
import «the-squiggly-line-theorem».«the-sine».SquigglyLineTheorem
import «the-squiggly-line-theorem».«a-model-that-learns».SineModel
import «the-squiggly-line-theorem».«any-function».Compression
import «the-squiggly-line-theorem».«any-function».Instances
import «the-squiggly-line-theorem».«the-sine».SineInstance
import «the-squiggly-line-theorem».«the-sine».CostOfCloseness
import «the-squiggly-line-theorem».«any-function».SqueezeWaveSum
import «the-squiggly-line-theorem».«any-function».SqueezeRobustness
import «the-squiggly-line-theorem».«any-function».SqueezeTraining
import «the-squiggly-line-theorem».«any-function».RandomInputClock
import «connection-to-egg-cartons».«the-egg-carton».EggCarton
import «connection-to-egg-cartons».«the-egg-carton».Kink
import «connection-to-egg-cartons».«the-egg-carton».EggCartonTheorem
import «connection-to-egg-cartons».«the-egg-carton».HyperEggCarton
import «connection-to-egg-cartons».«the-egg-carton».HyperEggCartonTheorem
import «connection-to-egg-cartons».«the-egg-carton».HyperEggCartonReach
import «connection-to-egg-cartons».«the-egg-carton».HyperEggCartonFold
import «reading-the-proofs».«reading-a-proof».Vocabulary
import «lean-tests».StatementsUnchanged
-- 2. Networks and parameter space
import «connection-to-the-wind-tunnel».folds.NarrowChain
import «connection-to-the-wind-tunnel».folds.Depth
import «connection-to-the-wind-tunnel».folds.TentCloser
import «connection-to-the-wind-tunnel».folds.Bridge
import «connection-to-the-wind-tunnel».folds.TentWave
import «connection-to-the-wind-tunnel».«wind-tunnel-and-polarizers».Polarizer
import «fundamentals-batches-small-steps-and-budgets».«small-steps».ThreePolarizers
import «fundamentals-batches-small-steps-and-budgets».«small-steps».StepLimits
import «connection-to-exotic-hardware-light-and-rubber».«polarizer-classifier».TrainedPlate
import «connection-to-exotic-hardware-light-and-rubber».polarizers.RubberDisc
import «connection-to-exotic-hardware-light-and-rubber».«packed-discs».PackedDiscs
import «connection-to-exotic-hardware-light-and-rubber».«packed-discs».StackedPlates
import «connection-to-exotic-hardware-light-and-rubber».polarizers.TravellingLight
import «fundamentals-attention».«attention-one-step-of-training».MarkovChains
import «connection-to-the-wind-tunnel».«wind-tunnel-and-polarizers».LinearModel
import «connection-to-the-wind-tunnel».«wind-tunnel-and-polarizers».ExchangeRate
import «connection-to-the-wind-tunnel».«fourier-and-relu-bridge».Kernel
import «why-networks-obey-it».«the-kernel».LinearHabits
import «connection-to-surfaces-and-waves».«a-trained-wave-series».PhasedWaves
import «connection-to-surfaces-and-waves».«a-stack-of-sine-layers».SineDepth
import «details-travel».«travel-loss».TravelLoss
import «connection-to-double-descent».«double-descent».DoubleDescent
import «connection-to-egg-cartons».«double-descent-egg-carton».DoubleDescentShape
import «connection-to-egg-cartons».«double-descent-egg-carton».EggCartonFeatures
import «connection-to-double-descent».«double-descent».DoubleDescentNoise
import «connection-to-double-descent».«double-descent».DoubleDescentSides
import «connection-to-double-descent».«double-descent».LabelNoiseScores
import «connection-to-double-descent».«contradicting-labels».ContradictingLabels
import «connection-to-the-shape-of-a-network».«the-lift».Lift
import «connection-to-the-shape-of-a-network».«the-lift».FourierLift
import «connection-to-the-shape-of-a-network».«the-lift».RadialBasis
import «connection-to-the-shape-of-a-network».«the-lift».Positions
import «connection-to-egg-cartons».«the-egg-carton».EggCartonTransformer
import «connection-to-egg-cartons».«the-egg-carton-transformer».FrequencyDomainHead
import «connection-to-the-shape-of-a-network».«the-lift».RandomFourier
import «the-squiggly-line-theorem».«the-blind-loss».Initialisation
-- 3. Supporting material: how training moves
import «fundamentals-the-shortest-trip».«the-shortest-trip».LeastAction
import «fundamentals-the-shortest-trip».«the-shortest-trip».EvenTurns
import «connection-to-double-descent».«double-descent-as-the-travel-peak».SpectralBias
import «fundamentals-strong-directions-first».«strong-directions-first».KernelSpectrum
import «fundamentals-classification».«cross-entropy».EdgeOfStability
import «connection-to-regularisation-losses-and-games».symmetry.Reparam
import «fundamentals-batches-small-steps-and-budgets».«batches-steps-and-budgets».SmallSteps
import «connection-to-double-descent».«double-descent-as-the-travel-peak».WeightDecay
import «connection-to-double-descent».«double-descent-as-the-travel-peak».TravelSum
import «fundamentals-weight-decay-and-early-stopping».«weight-decay-and-early-stopping».WhenToStop
import «fundamentals-weight-decay-and-early-stopping».«weight-decay-and-early-stopping».StoppingOpen
import «fundamentals-weight-decay-and-early-stopping».«weight-decay-and-early-stopping».DecayShare
import «fundamentals-batches-small-steps-and-budgets».«batches-steps-and-budgets».BatchSize
import «fundamentals-batches-small-steps-and-budgets».«batches-steps-and-budgets».ComputeBudget
import «fundamentals-the-perceptron-xor-and-no-free-lunch».perceptron.CrossEntropy
import «connection-to-regularisation-losses-and-games».«two-players».GanGame
import «fundamentals-classification».classification.PolicyGradient
import «fundamentals-classification».classification.HardLabelFloors
import «connection-to-ensembles-and-diffusion».mixing.OnAverage
import «connection-to-similarity-and-counting».counting.Counting
import «fundamentals-dropout-noise-and-other-regularisers».«dropout-and-noise».Dropout
import «fundamentals-the-perceptron-xor-and-no-free-lunch».«the-perceptron».Perceptron
import «connection-to-regularisation-losses-and-games».symmetry.Symmetry
import «fundamentals-adam-adamw-and-clipping».«adam-and-clipping».StepRules
import «fundamentals-adam-adamw-and-clipping».«adam-and-clipping».AdamWeakDirections
import «fundamentals-adam-adamw-and-clipping».«adam-and-clipping».AdamW
import «fundamentals-strong-directions-first».«spectral-bias».Optimisers
import «fundamentals-strong-directions-first».«spectral-bias».StoppingTime
import «fundamentals-strong-directions-first».«spectral-bias».TurningTwice
import «fundamentals-strong-directions-first».«spectral-bias».ReluStrengths
import «connection-to-how-training-works».«edge-of-stability».ProductModel
import «connection-to-how-training-works».«edge-of-stability».ComingBack
import «connection-to-how-training-works».«edge-of-stability».Climb
import «connection-to-regularisation-losses-and-games».«flat-minima».LayerRescaling
import «connection-to-regularisation-losses-and-games».«flat-minima».PacBayes
import «connection-to-regularisation-losses-and-games».«flat-minima».DeepFloor
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».ForgettingRemedies
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».DiagonalPenalty
import «connection-to-the-shape-of-a-network».«mode-connectivity».ShuffledUnits
import «fundamentals-dropout-noise-and-other-regularisers».«dropout-and-noise».Regularisers
import «connection-to-regularisation-losses-and-games».symmetry.RmsNorm
import «connection-to-regularisation-losses-and-games».symmetry.RestingTurn
import «fundamentals-skips-and-normalisation».«skips-and-normalisation».Residual
import «fundamentals-skips-and-normalisation».«skips-and-normalisation».BothPieces
import «fundamentals-signals-through-depth».«signals-through-depth».Activations
import «fundamentals-convolution».convolution.Convolution
import «fundamentals-convolution».convolution.ConvolutionDepth
import «connection-to-the-shape-of-a-network».«capacity-and-compression».Mixtures
import «fundamentals-attention».«attention-one-step-of-training».HardChoices
import «connection-to-the-shape-of-a-network».«network-slope».Temperature
-- 3. Supporting material: what a fit does to new inputs
import «connection-to-similarity-and-counting».«same-kernel».SameKernel
import «connection-to-similarity-and-counting».«same-kernel-early-access».SameKernelSameCurve
import «connection-to-similarity-and-counting».«same-kernel-early-access».NearlySameKernel
import «connection-to-similarity-and-counting».«same-kernel-early-access».EveryStep
import «connection-to-similarity-and-counting».«same-kernel-early-access».TrainingRules
import «why-networks-obey-it».travel.TravelSteps
import «fundamentals-batches-small-steps-and-budgets».«compute-budget».DerivedModelTerm
import «fundamentals-skips-and-normalisation».«skip-and-norm».BypassAngle
import «fundamentals-bias-and-variance».«bias-variance».BenignOverfitting
import «fundamentals-bias-and-variance».«bias-variance».ManyDirections
import «connection-to-double-descent».«noise-on-double-descent».BiasVariance
import «connection-to-double-descent».«noise-on-double-descent».AmplificationByPattern
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».Forgetting
import «connection-to-generalisation-and-robustness».«stubborn-and-steadfast».Steadfastness
import «connection-to-generalisation-and-robustness».«stubborn-and-steadfast».SteadfastOpened
import «connection-to-generalisation-and-robustness».«fitting-the-noise-without-paying».Pruning
import «connection-to-generalisation-and-robustness».«lottery-ticket».LotteryTicket
import «connection-to-generalisation-and-robustness».«lottery-ticket».LotteryRetraining
import «connection-to-generalisation-and-robustness».«the-dimpled-manifold».Dimple
import «connection-to-generalisation-and-robustness».«dimpled-manifold-under-training».DimpleTraining
import «connection-to-generalisation-and-robustness».«dimpled-manifold-under-training».CurvedSheetTraining
import «connection-to-generalisation-and-robustness».«dimpled-manifold-under-training».DimpleLayer
import «connection-to-generalisation-and-robustness».«fitting-the-noise-without-paying».JunkFeatures
import «connection-to-generalisation-and-robustness».«fitting-the-noise-without-paying».GaussianJunk
import «connection-to-transformers».«test-time-compute».Averaging
import «connection-to-similarity-and-counting».neighbours.Neighbours
import «connection-to-ensembles-and-diffusion».mixing.Mixing
-- 3. Supporting material: the shape of a network
import «connection-to-the-wind-tunnel».folds.DepthSeparation
import «fundamentals-depth-against-width».«depth-against-width».SlopeOverError
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».WaveAgainstRamps
import «connection-to-the-wind-tunnel».folds.UniversalApproximation
import «connection-to-the-shape-of-a-network».«kernel-trick».Capacity
import «fundamentals-signals-through-depth».«signals-through-depth».SkipAndNorm
import «fundamentals-signals-through-depth».«signals-through-depth».VanishingGradients
import «connection-to-the-shape-of-a-network».«capacity-and-compression».Bottleneck
import «fundamentals-batches-small-steps-and-budgets».«compute-budget».CodeLength
import «connection-to-the-shape-of-a-network».«the-landscape».NeuralCollapse
import «connection-to-ensembles-and-diffusion».averaging.ModeConnectivity
import «fundamentals-attention».attention.Attention
import «connection-to-the-shape-of-a-network».«network-slope».SignedDistance
import «fundamentals-the-perceptron-xor-and-no-free-lunch».«the-perceptron».NetworkSlope
import «fundamentals-signals-through-depth».«signals-through-depth».Gain
import «connection-to-the-shape-of-a-network».«the-distance-field».Eikonal
import «fundamentals-attention».attention.AttentionRate
import «fundamentals-depth-against-width».«depth-against-width».KolmogorovArnold
import «reading-the-proofs».«lean-axioms».CountingWithoutAxioms
-- 4. Connections to other problems
import «connection-to-famous-problems».«the-waves-of-the-primes».PrimeWaves
import «connection-to-transformers».«attending-to-less».LongContext
import «connection-to-transformers».«positions-that-carry-over».LongContextBounds
import «connection-to-transformers».«keeping-what-was-computed».LongContextState
import «connection-to-transformers».«a-state-instead-of-a-context».RecurrentRate
import «connection-to-how-training-works».«the-largest-step».Warmup
import «connection-to-transformers».«a-state-instead-of-a-context».ChronoGate
import «connection-to-transformers».«looped-transformers».LoopedNetworks
import «connection-to-transformers».«looped-transformers».LoopedAttention
import «connection-to-transformers».«positions-that-carry-over».LongContextPositions
import «connection-to-double-descent».amplification.Amplification
import «connection-to-transformers».«test-time-compute».TestTimeCompute
import «connection-to-transformers».«test-time-compute».TestTimeOpen
import «connection-to-transformers».«test-time-compute».TurnsAtTestTime
import «connection-to-transformers».«thinned-keys».ThinnedKeys
import «connection-to-surfaces-and-waves».«the-wave-series».FourierSeries
import «connection-to-gated-layers».«gated-layers».SwiGLU
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».SwiGLUTrade
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».SquigglesPerParameter
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».SquigglePieces
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».WaveSumSquiggles
import «connection-to-surfaces-and-waves».«the-wave-series».LacunaryZigzag
import «connection-to-heat-and-smoothing».heat.HeatEquation
import «connection-to-heat-and-smoothing».heat.HeatSandwich
import «connection-to-heat-and-smoothing».heat.HeatExact
import «connection-to-heat-and-smoothing».heat.HeatFourClaims
import «connection-to-heat-and-smoothing».heat.HeatRamp
import «connection-to-heat-and-smoothing».heat.HeatWaveSum
import «connection-to-heat-and-smoothing».heat.HeatSeveralInputs
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».HeatBackwards
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».LinearDenoiser
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».MatrixDenoiser
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».SeveralDimensions
import «connection-to-heat-and-smoothing».«a-wave-in-two-valleys».FalseVacuum
import «connection-to-heat-and-smoothing».«a-wave-in-two-valleys».SturmCount
import «why-networks-obey-it».«a-tent-stack-on-a-clock».TentClock
import «why-networks-obey-it».«a-tent-stack-on-a-clock».ShortestFit
import «why-networks-obey-it».«a-tent-stack-on-a-clock».MorePlaces
import «why-networks-obey-it».«a-tent-stack-on-a-clock».WholeLayer
import «why-networks-obey-it».«a-tent-stack-on-a-clock».CoveringBound
import «why-networks-obey-it».«a-tent-stack-on-a-clock».NoiseAndCleanParts
import «why-networks-obey-it».«a-tent-stack-on-a-clock».AnyLoss
import «the-squiggly-line-theorem».«any-function».SqueezedColumn
import «connection-to-famous-problems».«parity-is-a-zigzag».ParityZigzag
import «connection-to-famous-problems».«parity-is-a-zigzag».ParityCounts
import «connection-to-famous-problems».«the-waves-of-the-primes».ClosePrimes
import «the-squiggly-line-theorem».«any-function».VariantRows
-- The pages of "What it connects to" (23 Dec 2026)
import «fundamentals-attention».«attention-one-step-of-training».AttentionHeads
import «fundamentals-adam-adamw-and-clipping».«step-rules».StepRulesTravel
import «fundamentals-classification».«cross-entropy».SoftLabels
import «connection-to-regularisation-losses-and-games».«gan-game».GanStepRules
import «connection-to-regularisation-losses-and-games».«symmetries-of-the-weights».NormalisedWeights
import «connection-to-the-shape-of-a-network».«position-embeddings».RotaryPositions
import «fundamentals-dropout-noise-and-other-regularisers».dropout.DropoutOneFeature
import «connection-to-the-shape-of-a-network».«fourier-lift».HalvingTime
import «fundamentals-convolution».«convolution-stride-and-upsampling».ConvolutionShift
import «connection-to-similarity-and-counting».«nearness-in-use».NearnessFacts
import «connection-to-ensembles-and-diffusion».averaging.MovingAverage
import «connection-to-the-shape-of-a-network».«network-slope».TemperatureAndBoundary
import «fundamentals-the-perceptron-xor-and-no-free-lunch».perceptron.XorWithReLUs
import «connection-to-the-shape-of-a-network».«radial-basis».BumpSums
import «connection-to-the-shape-of-a-network».«kernel-trick».PushThrough
import «connection-to-the-shape-of-a-network».«code-length».CodeLengthFacts
import «connection-to-the-shape-of-a-network».«information-bottleneck».BitsOfALayer
import «connection-to-the-shape-of-a-network».capacity.StoringManyClasses
import «connection-to-the-shape-of-a-network».«signed-distance».SafeSteps
import «connection-to-the-shape-of-a-network».«neural-collapse».NearestMean
-- Real architectures (23 Dec 2026)
import «connection-to-the-shape-of-a-network».«real-architectures».RealArchitectures
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».SlopeBudget
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».StagewiseTraining
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».WindowAttention
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».ReadoutByCrossEntropy
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».ConvolutionNorm
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».RoundingAndBackwards
import «connection-to-the-shape-of-a-network».«scaling-laws».ScalingLaws
import «connection-to-the-shape-of-a-network».«scaling-laws».ScalingLimits
import «connection-to-the-shape-of-a-network».«scaling-laws».WidthLaw
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».NormCertificate
import «fundamentals-adam-adamw-and-clipping».«adam-and-clipping».AdamMemory
import «fundamentals-attention».«attention-one-step-of-training».Crossings
import «fundamentals-attention».«attention-one-step-of-training».BestStep
-- Open proofs of "What it connects to" (23 Dec 2026)
import «fundamentals-classification».«cross-entropy».ManyClasses
import «fundamentals-dropout-noise-and-other-regularisers».dropout.DropoutManyFeatures
import «fundamentals-convolution».«convolution-stride-and-upsampling».ConvolutionStacks
import «connection-to-ensembles-and-diffusion».mixing.MixingLimits
import «connection-to-regularisation-losses-and-games».«symmetries-of-the-weights».NormLayers
import «connection-to-the-shape-of-a-network».«position-embeddings».PositionLimits
import «connection-to-the-shape-of-a-network».«fourier-lift».FourierLimits
import «connection-to-regularisation-losses-and-games».«gan-game».GanLimits
import «connection-to-ensembles-and-diffusion».averaging.JensenAndDenoiserLimits
import «connection-to-similarity-and-counting».«nearness-in-use».StopsAndGaps
import «connection-to-the-shape-of-a-network».«network-slope».WholeVectorsAndCooling
import «connection-to-the-shape-of-a-network».«kernel-trick».RidgeAndGram
import «connection-to-the-shape-of-a-network».«information-bottleneck».PlacesAndEntropy
import «fundamentals-the-perceptron-xor-and-no-free-lunch».perceptron.FreeLunchAndBoundary
import «connection-to-the-shape-of-a-network».«code-length».CountingChances
import «connection-to-the-shape-of-a-network».capacity.CoverAndRecall
import «connection-to-the-shape-of-a-network».«radial-basis».BumpTable
import «connection-to-the-shape-of-a-network».«signed-distance».SignedField
import «connection-to-the-shape-of-a-network».«neural-collapse».Simplex
import «connection-to-similarity-and-counting».«counting-six-fingers».RareCounts
import «fundamentals-convolution».convolution.StridedSamples
import «the-squiggly-line-theorem».«the-sine».RowOfBumpsInstance
-- "If you train models": the pages proved (23 Dec 2026)
import «fundamentals-signals-through-depth».«signals-through-depth».Depth
import «the-squiggly-line-theorem».«the-blind-loss».DeepStart
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».Moves
import «fundamentals-weight-decay-and-early-stopping».«weight-decay-and-early-stopping».DecayAndSpare
import «connection-to-how-training-works».«edge-of-stability».UnderAndOver
import «connection-to-regularisation-losses-and-games».«flat-minima».HessianScale
import «connection-to-generalisation-and-robustness».«fitting-the-noise-without-paying».Shares
import «connection-to-generalisation-and-robustness».«lottery-ticket».Overlap
