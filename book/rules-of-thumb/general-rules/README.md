# Rules of thumb for any network

> **Why it matters.** Some advice holds whatever the architecture. These are those rules, each with how
> far it can be trusted.
>
> **Where it fits.** The general rules, after [Rules of thumb: a checklist for a training
> run](../the-checklist/README.md). The pages for each kind of model follow.

> The general rules: data, model size, initialisation and skips, learning rate and optimiser, regularisation, stopping, noisy labels, comparing models, fine-tuning and honest experiments. They hold whatever the architecture. Read [the checklist page](../the-checklist/README.md) first: it says how to read a rule (Practice, Model, Verdict, Read), what the labels proved, measured, argued and recollected mean, and which page holds the rules of each kind of model.

## Data and labels

- [ ] **D1. Where the target is steep, plan for more data.**
  - **Practice:** more data is better.
  - **Model:** the error of a nearest-neighbour prediction is at most the slope of the truth
    times the distance to the nearest example. To halve the bound, halve that distance.
    **Proved.**
    A target made of `k` patterns needs at least `k` training points whose rows of
    features differ. Waves in one phase gave 40 points a median of 37 different rows, and
    waves in two phases gave 40 in every draw (**proved** that two phases tell every place
    apart; **measured**, 200 draws).
  - **Verdict:** sharpens. The amount of data needed is set by slope times spacing.
  - **Read:** [Neighbours](../../connection-to-similarity-and-counting/neighbours/README.md), [nearness in use](../../connection-to-similarity-and-counting/nearness-in-use/README.md), [Slope](../../the-squiggly-line-theorem/slope/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **D2. Write down the assumption that makes new inputs predictable.**
  - **Practice:** there is no free lunch.
  - **Model:** over all possible labellings, every guess at an unseen input is right half the
    time. A squigglier model helps only when nearby inputs have nearby labels. **Proved.**
    A cheap check of the assumption: a nearest-neighbour rule on 200 points scored 0.97 on new
    points when the labels followed a smooth curve and 0.50 when they were coin tosses
    (**measured**, 20 draws). At chance on held-out points, change the features first.
    It holds too for any learner that sees the training labels and does not look at the
    label of the unseen input (**proved**).
  - **Verdict:** agrees, and names the assumption: the truth has a bounded slope.
  - **Read:** [The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md), [the perceptron note](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
- [ ] **D3. Expect the examples near the boundary to be the slow ones.**
  - **Practice:** hard examples take longest.
  - **Model:** a perceptron makes at most `(radius / margin)²` mistakes. The number of
    parameters does not appear. **Proved.**
    Centre the features: shifting both by 10 raised the median mistakes from 6 to 60 362, and
    a margin from 0.5 to 0.02 raised them from 2 to 113 (**measured**, 30 draws).
  - **Verdict:** sharpens.
  - **Read:** [The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md), [the perceptron note](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
- [ ] **D4. With a few wild labels, use absolute error.**
  - **Practice:** robust losses for outliers.
  - **Model:** squared error is least at the mean of the labels, absolute error at their
    median, and a few wild labels do not move a median. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [Mixing](../../connection-to-ensembles-and-diffusion/mixing/README.md), [the mixing note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [ ] **D5. Lift the input when the target is squiggly, and choose the top frequency on purpose.**
  - **Practice:** Fourier features, position encodings and radial basis functions help a
    network fit detail.
  - **Model:** a point is on the squiggly line exactly when its lift is on a flat plane, so a
    flat model above does the work. The Fourier lift stretches distances by at most its
    frequency, and a bump network is no steeper than its heights over its width. So the top
    frequency, or the narrowest bump, sets the slope you allow. **Proved.** Put a bump on
    or near every data point: one bump is 1 only at its centre, so from further away than
    the reach it reaches nothing, however narrow (**proved**). **Measured**: a row of bumps
    three widths apart stays within 1.5 widths of every point; one bump stays 0.5 to 1 away
    from a point off its centre.
    For random Fourier features sweep the width in factors of 2 around the target's top
    frequency, and if in doubt go higher (**measured**, one smooth target without noise). For a
    kernel fit or a row of bumps, choose width and ridge together by leave-one-out, never by the
    training error, which picked a test error 4 500 times the best (**measured**, median of 50
    draws). The median distance between inputs is only a start for the width: it was up to 5.2
    times worse than the best (**measured**, a failed prediction).
    A Fourier lift of many frequencies stretches by the root of the sum of the squared (size
    × frequency), and that is sharp (**proved**). An exact fit by bumps exists at every
    width, a ridge bounds the heights by the size of the labels over the ridge, and the
    leave-one-out errors come from one fit (**proved**). So an exact fit that fails at a wide
    width fails in floating point: add a ridge (**proved** that the fit exists;
    **measured** that the arithmetic fails). If part of the target is a known
    smooth curve, take it off the data before fitting frequencies: left in, three of ten
    fitted waves went below the first true frequency (**measured**, one data set, the
    prediction of the first run **failed**).
  - **Verdict:** sharpens.
  - **Read:** [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md), [the kernel trick](../../connection-to-the-shape-of-a-network/kernel-trick/README.md), [the Fourier lift](../../connection-to-the-shape-of-a-network/fourier-lift/README.md), [radial basis functions](../../connection-to-the-shape-of-a-network/radial-basis/README.md), [waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md)
- [ ] **D6. When a flat boundary fails, add one lifted feature or one fold.**
  - **Practice:** XOR needs a hidden layer.
  - **Model:** no flat boundary splits XOR. One product feature or one fold does. An encoding
    that seems to avoid the hidden layer hides a lift. **Proved.**
    Two ReLU units split XOR and one without a skip cannot (**proved**). Do not build that
    smallest network: gradient descent solved it from 31% of 500 starts with 2 units and from
    97% with 8 (**measured**, one seed).
  - **Verdict:** agrees.
  - **Read:** [The perceptron, XOR and no free lunch](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/README.md), [the perceptron note](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/README.md)
- [ ] **D7. Treat the scale of the input as one dial with three prices, and count the inputs the model can still tell apart.**
  - **Practice:** tune the scale of Fourier features, the `ω₀` of a sine layer or the
    bandwidth of a kernel on a validation set, and standardise the inputs.
  - **Model:** multiplying the input by a squeeze makes any model closer to every label and
    steeper by that factor, and changes no expected loss at the start, so the loss at the
    start cannot choose a scale. Training the squeezed model is training the model on the
    inputs times the squeeze: the scale of the model and the scale of the data are one knob.
    A Fourier series squeezed by a whole number learns the frequency `squeeze × k` at the
    rate of `k`, and never learns a frequency the squeeze does not divide. A model with a
    period reads two inputs as one when their gap times the squeeze is a whole number of
    periods, and the spread of the labels inside such groups is a floor of the loss. At fixed
    weights the smallest change of the input that changes the answer is divided by the
    squeeze. **Proved.** For a target of frequency 12: 384 steps at the squeeze 3, 23 at the
    squeeze 12, never at the squeezes 1, 5 and 7. The peak of double descent was within 2 of
    the number of inputs the model tells apart in 79 of 80 runs. After training, one network
    had the same robustness at the squeezes 1, 4 and 16. **Measured**: one seed for the
    steps and for the network, 20 draws of the inputs for the peak.
    In a later run, 18 cells of two data sets, three networks and three seeds, training at
    the squeeze 16 kept 0.84 to 1.10 of the smallest class-changing move of the squeeze 1
    (**measured**, two-dimensional problems). On inputs drawn uniformly on a circle the
    squeezed series trains in law as the plain series does on the target (**proved**). A
    peak on 16 points was 743 with the inputs on a grid of 240 places and 0.39 on a grid of
    20 (**measured**, 20 draws).
  - **Verdict:** sharpens. Before raising the scale, reduce `scale × input` by the period and
    count the different values.
  - **Read:** [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)
- [ ] **D8. For a whole-number input with a period, use two phases of each frequency, frequencies that share no factor with the period, and stop raising the frequency near the square root of the period.**
  - **Practice:** encode the hour of a day, the day of a week or a position in a window as a
    sine and a cosine, at several frequencies.
  - **Model:** on a clock of `n` places, a frequency that shares no factor with `n` reads
    every place exactly once, so every table of labels can still be fitted. A frequency
    that shares a factor reads some places several times and others never. One phase of a
    wave cannot tell a place from its mirror place; two phases a quarter turn apart tell
    every place apart. The answer changes by at most `slope × frequency / n` from one place
    to the next, and the bound on the distance to a label is least at the frequency
    `√(2 × n × reach / slope)`. **Proved.** Past that frequency the measured distance was
    level, not rising: the prediction that it would rise **failed**. With one phase, 40
    training places had fewer than 40 different rows of features in 196 of 200 draws, and
    the peak of the test error moved from 40 features to 37 (**measured**, one seed).
  - **Verdict:** agrees with the sine and cosine pair and says why it is needed. Adds the
    condition on the factors and a place to stop.
  - **Read:** [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **D9. Scale the features before you measure distance, and restart k-means.**
  - **Practice:** standardise before nearest neighbours; run k-means several times.
  - **Model:** a change of units can change which point is nearest (**proved**), and dividing
    by the spread took a nearest-neighbour error from 0.50 to 0.165 at the loudest noise
    (**measured**). A k-means run can stop short of the best grouping (**proved**): the worst
    run cost at least 1.2 times the best in 96% of data sets, and the lowest cost falls with
    every added group, so it does not choose their number (**measured**).
  - **Verdict:** agrees.
  - **Read:** [nearness in use](../../connection-to-similarity-and-counting/nearness-in-use/README.md)

- [ ] **D10. Before you buy more data, measure the dimension your data fills.**
  - **Practice:** fit a learning curve on subsets and extrapolate it (the neural scaling laws
    are fitted this way, **recollected**).
  - **Model:** a model with a slope limit that fits a grid of `count` inputs is within the two
    slopes over `2 × count ^ (1 / dimension)` of the target, so halving that limit takes
    `2 ^ dimension` times the data (**proved**, for a grid and the worst target of its slope).
    The dimension that counts is the one the data fills (intrinsic dimension): digits of 784
    pixels filled about 15, read from how the distance to the nearest neighbour falls with the
    count (**measured**, one seed). The limit is a guarantee, not a forecast: on those digits
    the test error of two recipes with nothing to tune fell like the count to the power 0.33,
    far faster than `1 / 15` (**measured**). So measure the dimension to see whether more data
    can help at all, and fit your own curve to see how much. That the exponent stays
    `1 / dimension` for inputs drawn at random **failed** in dimensions 3 and 4 (0.356 and
    0.265 against a third and a quarter, five seeds).
    No method that only sees fewer than `grid_size ^ dimension` labelled inputs does better
    on the worst target of a slope limit: it misses by at least `slope / (2 × grid_size)`
    somewhere (**proved**).
  - **Verdict:** sharpens: gives the worst case and what fixes its exponent; does not replace
    the fitted curve.
  - **Read:** [scaling laws](../../connection-to-the-shape-of-a-network/scaling-laws/README.md)

## How big a model

- [ ] **S1. Keep away from "as many parameters as training points".**
  - **Practice:** test error peaks at the interpolation threshold (double descent).
  - **Model:** whatever the features and the points, the hardest pattern in the labels is
    hardest exactly at the threshold. The peak is set by the inputs and the features before a
    label is seen. **Proved** for a model linear in its weights. The threshold counts the
    directions the model can move in, not the features: with 20 training points, waves and
    Legendre polynomials peaked at 20 features, and random ReLU features of one input,
    whose matrix had a median rank of 10 at 20 features, peaked at 129 in test error and
    65 in travel (**measured**, 300 data sets; the prediction of a peak at 19 to 21 for
    them failed, and where the peak sits against the rank is open).
    In a trial on one MNIST script, a wider layer alone gave a mean test loss of 0.0244
    against 0.0248 as it was, and four changes by rules (A1, A5, T3, S1) together gave
    0.0265: the gain of 8 percent of a first set of runs did not come back (three seeds,
    **measured**). Claim no gain from this change before a comparison run.
    For random ReLU features and 20 points the median test error sorted by rank was largest
    at rank 19, but in one draw the peak was within a factor of 2 of the first size of full
    rank in only 42 per cent of the draws (**measured**; that prediction **failed**).
    With one input a count of units does not locate the peak, because the rank creeps up:
    the peak came at 0.53 to 0.64 times the size at which the median rank is full, against
    0.95 to 1.00 times it for 2 to 20 inputs (**measured**, 300 data sets, one seed). At 513
    units on one input a ridge of `10⁻³` times the largest strength took the test error from
    0.55 to 0.036, and scaling each column to length 1 raised it to 2.2 (**measured**).
  - **Verdict:** sharpens. The place of the peak needs no labels. The labels decide how much
    it hurts. Find the threshold from the rank of the features on the training inputs.
  - **Read:** [Double descent](../../connection-to-double-descent/double-descent/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md), [double descent as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md), [features of a ReLU layer](../../connection-to-the-wind-tunnel/relu-rank/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **S2. With fixed data, go well past the threshold or stay well under it.**
  - **Practice:** make the model much larger than the data set.
  - **Model:** past the threshold, more features never move the fit further away
    (**proved**). The supporting page's own rule of thumb is about three parameters for each
    number to fit; it is a rule of thumb, not a theorem. Going past the threshold removes
    the peak and does not by itself beat the best small model: with 40 training points and
    a readout on fixed waves, the median test error at 256 features was 0.0018 of the peak
    and still 60 times the error at 5 features when every wave had the same height, and 6
    times with heights `1 / frequency` (**measured**, 200 draws, one seed).
    The clean part of the error does not fall with one more feature when all waves have one
    height (**proved**), and with falling heights the noise part can rise with one more
    feature (**proved** by a counterexample with four waves), so do not assume that more
    features lower the noise part.
  - **Verdict:** agrees about the peak, and limits the rest: compare the large model with
    the best small one, not with the peak, and see S6.
  - **Read:** [how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md), [double descent as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md), [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **S3. With data to spare, grow the model and the data together.**
  - **Practice:** the Chinchilla rule.
  - **Model:** for a loss with a model term and a data term, both with power one, the loss
    under a fixed budget is smallest when the two terms are equal: for four times the
    compute, double each (**proved** for that loss). With unequal powers `a` and `b` the
    best split has `a × model term = b × data term`, and no split of the same budget beats
    it (**proved**). The fitted powers 0.34 and 0.28 are **recollected**. The form itself
    is chosen, and one sweep did not support using a fit of it far from where it was
    fitted: on ridge regression over random ReLU features, the split the fitted form
    pointed to was 2.5 to 4 times smaller in parameters than the best split measured, on
    four held-out budgets (**measured**, 5 seeds; the predictions failed). Fit near the
    sizes you will use, and try the larger model next to the split the fit gives.
    The best split is unique, and the parameter count grows as `budget ^ (b / (a + b))`, the
    data as `budget ^ (a / (a + b))` (**proved** for that loss).
  - **Verdict:** agrees. It does not conflict with S2: both keep away from the peak, one from
    above and one from below.
  - **Read:** [Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md), [how to split a compute budget](../../fundamentals-batches-small-steps-and-budgets/compute-budget/README.md)
- [ ] **S4. Choose the side of the peak by how noisy the labels are.**
  - **Practice:** older advice says a small model generalises; newer advice says bigger is
    always better.
  - **Model:** on each side the expected test error is a straight line in the noise variance.
    The model with the smaller clean error wins at low noise, the one that amplifies noise
    less wins at high noise, and the lines cross at one noise level (**proved**). Both orders
    occur in the repository's runs (**measured**). In the Gaussian-features model it also
    depends on where the signal sits: a target that fits in half as many features as there
    are points is learned better by the small model than by any large one, and a signal
    spread over more features than points is worth a large model exactly when the signal per
    feature is above the noise per spare feature (**proved** from a recollected formula that
    held in 4000 simulated draws).
  - **Verdict:** limits both sayings. Neither side wins always.
  - **Read:** [the two sides of the peak](../../connection-to-double-descent/double-descent-sides/README.md), [Double descent](../../connection-to-double-descent/double-descent/README.md)
- [ ] **S5. Under the peak, the best model is well short of the peak.**
  - **Practice:** pick the size at the bottom of the validation curve.
  - **Model:** the best small model is where the next feature removes as much clean error as
    the noise it lets in. When the unexplained part falls like `1 / p^b`, that is about
    `b / (b + 1)` of the number of training points: half for a target with a jump and one
    input (**proved** in a stated model), about a third for the repository's waves
    (**measured**). Noise moves it lower.
    With a target made of 5 waves and 40 noisy training points, the lowest median test
    error under the threshold was at 5 features (**measured**, 200 draws, one seed).
    The third comes from the holes that uniform random inputs leave: with the same waves at
    evenly spaced inputs the best count was 0.56 to 0.65 of the points, and with one random
    input in each cell 0.63 and 0.69 (**measured**, 300 draws; that the holes are the reason
    is **argued**).
  - **Verdict:** sharpens.
  - **Read:** [the two sides of the peak](../../connection-to-double-descent/double-descent-sides/README.md), [Double descent](../../connection-to-double-descent/double-descent/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **S6. Make the fast features small.**
  - **Practice:** scale or initialise so that high frequencies start small.
  - **Model:** a sum of waves is no steeper than the sum of amplitude times frequency, so the
    slope stays bounded only when the amplitudes fall faster than the frequencies rise
    (**proved**). Past the peak, waves of height 1 ended at a higher test error than waves
    scaled by `1/k`, for sines and for tent waves, with one input and with two
    (**measured**; two of the predictions about the two-input scalings failed and are
    reported on the page). Plain ReLU hinges did worst (**measured**). Whitening the
    features makes every height equal. On a clock of 257 places it cut the steps to fit a
    wave from 1 657 to 2, and past the threshold the fit then forgot the target: of a test
    error of 1.90 at 256 features, 1.86 came from the clean labels, against a test error of
    0.18 with heights `1 / frequency` (**measured**, 200 draws, one seed).
  - **Verdict:** sharpens. Equal heights are fast to train and, past the threshold, a fit
    that is zero away from the training points. Keep the heights falling if the model has
    more features than points.
  - **Read:** [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md), [is a Fourier series a fractal](../../connection-to-surfaces-and-waves/fourier-fractal/README.md), [tent waves and hinges](../../connection-to-the-wind-tunnel/relu-tent-families/README.md), [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), [double descent as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **S7. Do not expect a bigger model to start with a lower loss.**
  - **Practice:** bigger models train more easily, so they must start closer.
  - **Model:** a squigglier random curve is nearer to the data, and its loss is no better:
    the loss reads one input at a time and cannot see nearness (**proved**). With standard
    initialisation the expected squared error at the start has no width in it (**proved**
    for one hidden layer). What grows with size is how short the trip to a fit is: far past
    the threshold the travel falls like one over the square root of the parameter count
    (**measured**). Eight networks of different width and depth with the output variance
    matched started within 0.025 of the same squared error (**measured**, 4 000 draws
    each); a loss other than the squared error can differ, because it reads the whole
    spread of the output and not only its mean square (**proved**; widths 1 and 4 with
    coin weights have absolute error 1 and 0.75). The blindness ends at once: after one
    step of gradient descent the loss already separated a flat start from a squiggly one
    by 22 standard errors (**measured**, 512 draws). So read the loss at step zero as a
    check of the output scale and of nothing else, and compare models from step one on.
    Training changes the slope of a model linear in its weights by at most the travel
    times the slope of its features (**proved**).
    With all scores zero the cross-entropy is `ln` of the number of classes (**proved**): a
    starting loss far from it points to a bug or a large initial scale (**argued**).
    For a ReLU network without biases, with He weights, the expected squared output at the
    start is `2 × |x|² / d_in` (`d_in` the width of the input) at every depth, and an
    independent output bias of mean zero adds its mean square (**proved**).
  - **Verdict:** disagrees with "starts closer in loss"; agrees with "trains more easily".
  - **Read:** [Two distances](../../the-squiggly-line-theorem/two-distances/README.md), [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md), [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md), [Travel](../../why-networks-obey-it/travel/README.md), [what adding parameters changes](../../details-travel/fourier-parameters/README.md), [once the phase matches](../../details-the-theorem/phase-matching/README.md), [a loss that measures travel](../../details-travel/travel-loss/README.md), [The egg carton](../../connection-to-egg-cartons/the-egg-carton/README.md), [the egg carton with no dominant term](../../connection-to-egg-cartons/hyper-egg-carton-reach/README.md), [the resolution](../../details-folds/RESOLUTION/README.md), [cross-entropy](../../fundamentals-classification/cross-entropy/README.md)
- [ ] **S8. Count one parameter for each arbitrary label you must store.**
  - **Practice:** a model with `m` weights memorises about `m` things.
  - **Model:** a model linear in `m` weights fits arbitrary labels on at most `m` points.
    Depth buys pattern, not storage. **Proved.**
    Run the shuffled-label control: if the same model and settings also fit shuffled labels,
    only held-out data shows learning (**recollected**). Small networks fitted coin-flip labels
    on 2 to 2.5 points per parameter, and repeated features added no capacity (**measured**, one
    seed).
  - **Verdict:** agrees.
  - **Read:** [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [storage capacity](../../connection-to-the-shape-of-a-network/capacity/README.md)
- [ ] **S9. Count the squiggles the target needs before choosing depth or width.**
  - **Practice:** deep networks are more expressive than wide ones.
  - **Model:** one ReLU layer of `K` units makes at most `K + 1` squiggles, one unit each. A
    stack doubles them with each layer. A one-layer network needs about
    `slope_limit / tolerance` units, and at least `2^L − 1` units to follow `L`
    stacked folds.
    One sine makes any number of squiggles and pays in the size of its frequency.
    **Proved**; that real data needs depth is open. That a deep network can draw the
    zigzag does not mean training finds it: from a random start a deep ReLU network of
    width 4 (113 parameters) had a root mean square error of 0.169 on a zigzag of 4
    pieces that a shallow network of the same size fitted, and at 32 pieces both were
    near the error of a constant (0.289 and 0.265 against 0.289), while the deep weights
    set by hand reached under `1e-5` (**measured**, one seed, Adam, 30 000 steps; the
    prediction that the narrow deep network trains failed).
    For every slope `s` and error `e` some function needs at least `n − 1` units of one
    hidden layer when `2 × e × n < s` (**proved**).
    On one input a ReLU stack of `d` layers of width `w` makes at most `(w + 1) ^ d`
    squiggles (**proved**; not shown to be reached). A sum of `K` sines of top frequency `W`
    makes fewer than `2K × (⌊W × length / π⌋ + 1)` (**proved**), and a layer of `K` leaky
    units at most `K + 1` (**proved**). A ReLU layer that follows the zigzags of a tall fast
    sum of `r ^ n × sin(s ^ n × x)`, `r × s > 1 + π / 2`, needs a unit for each, about
    `s ^ top` units (**proved**).
  - **Verdict:** sharpens. Count the squiggles for what a network can hold, not for what
    training will reach.
  - **Read:** [Folds](../../connection-to-the-wind-tunnel/folds/README.md), [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md), [squiggles per parameter](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md), [the Fourier and ReLU bridge](../../connection-to-the-wind-tunnel/fourier-and-relu-bridge/README.md), [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md), [features of a ReLU layer](../../connection-to-the-wind-tunnel/relu-rank/README.md), [the wave series](../../connection-to-surfaces-and-waves/the-wave-series/README.md)
- [ ] **S10. If you fit noisy labels exactly, have many spare features.**
  - **Practice:** interpolating noise is often harmless in a very large model.
  - **Model:** spare features take over the noise, and the damage at a new input is at most
    `1 / junk_strength` (**proved**). The spare features need not be even: the cap is the
    noise over the smallest strength of the whole kernel (**proved**). It needs the spare
    features of a new input to be unrelated to those of the training inputs; then their
    overlap falls as one over their count (**proved** for the second moments). Spare features
    act like weight decay (**proved**), and exactly so in one case: one spare feature of
    squared height `floor` for each training point gives the weights of weight decay
    `floor` with a training error of zero (**proved**). With 50 noisy labels the damage was 12.75 times the
    noise variance at 55 Gaussian spare features, 0.33 at 200 and 0.016 at 3 200, within 3%
    of `n / (D − n − 1)`; uneven spare features did twice the damage; random ReLU features
    of a one-dimensional input left a median damage of 37 at any count (**measured**, 200
    draws, one seed). On a one-dimensional sine the median squared vertical error was 6.32
    for the exact fit, 0.032 with a ridge penalty of 0.01 and 0.154 with gradient descent
    stopped after 100 steps (**measured**, 200 draws, one seed, one setting of each).
    Copying features does not change the shortest fit (**proved**). For independent
    standard Gaussian features the damage is exactly `noise² × n / (D − n − 1)` for
    `D ≥ n + 2` (**proved**). Spare features that share one part with every input added
    about `1 / n` to the damage (0.036 against 0.016 at 3 200 features; **argued** and
    **measured**, 200 draws, one seed): what matters is that the whole kernel keeps a
    floor. Junk related by nearness is another matter, and no theorem here covers it.
  - **Verdict:** limits. Harmless only with many more unrelated spare features than
    training points; in low input dimension, do not fit the noise exactly.
  - **Read:** [Benign overfitting](../../connection-to-generalisation-and-robustness/benign-overfitting/README.md), [the benign overfitting note](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md), [New inputs](../../a-map/new-inputs/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)

## Architecture and initialisation

- [ ] **A1. Initialise for a gain of one per layer.**
  - **Practice:** He or Glorot initialisation.
  - **Model:** below a gain of one the signal dies exponentially with depth, above one it
    grows without limit, and the gradient comes back through the same product
    (**proved**; the gradient statement for stacks of linear plates). He initialisation is
    that choice for ReLU layers: over random weights a ReLU unit keeps half the squared
    size, so a variance of `2 / n` gives a gain of one (**measured**, 0.973 to 1.016 over
    20 000 draws). A gain of one is needed and is not enough: plain networks of 100 layers
    at gains 0.5, 0.9 (ReLU and tanh), 1.1 (ReLU) and 2 stayed at guessing, tanh at gain 1
    needed 6000 steps to train and did not train in 1500, and ReLU at gain 1 reached a
    training accuracy of only 0.49 after 6000 steps (**measured**, one seed; the
    prediction that gain 1 trains 100 layers in 1500 steps failed).
    In a trial on one MNIST script, He initialisation alone gave a mean test loss of 0.0275
    against 0.0248 as it was, and four changes by rules (A1, A5, T3, S1) together gave
    0.0265: the gain of 8 percent of a first set of runs did not come back (three seeds,
    **measured**). Claim no gain from this change before a comparison run.
    For uncorrelated, sign-symmetric weights of mean square `2 / n` and no biases, the mean
    square is kept through ReLU layers of any depth (**proved**). Layers that each stretch
    at most `g` times bound the gradient by `g ^ depth`, and sigmoid layers with weights of
    size at most `w` have slope at most `(w / 4) ^ depth` (**proved**; upper bounds only,
    the sigmoid one for stacks of one unit per layer).
  - **Verdict:** agrees, and adds that at a depth of 100 the right gain alone is slow:
    use A3 as well.
  - **Read:** [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md), [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **A2. Set the last bias to zero before comparing the starting loss across widths.**
  - **Practice:** none common.
  - **Model:** PyTorch's default last-layer bias adds `1 / (3 × width)` to the starting
    error: 0.50 at width 4 against 0.41 at width 1024. With that bias at zero the five
    widths agree. **Measured.**
    That a bias of mean zero, independent of the rest of the output, adds its mean square
    to the expected squared error is **proved**; the number `1 / (3 × width)` is **argued**.
  - **Verdict:** new.
  - **Read:** [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md)
- [ ] **A3. With full-strength branches, use skip connections and normalisation together.**
  - **Practice:** residual blocks with a norm layer.
  - **Model:** a layer with a bypass never loses the signal but lets it grow. A layer with an
    amplifier keeps the size but cannot recover what a crossed layer killed. Together they
    keep the signal alive at a fixed size. A stack of gentle residual layers stays gentle
    however deep, and many small turns lose less than one big turn (**proved**). A layer
    that folds its input sends two inputs to one output, and no later layer can tell them
    apart; the input carried beside it by a skip can (**proved** for a tent layer; the best
    readout of the input had an error of 0.289 without the skip and none with it,
    **measured**). That this is why designers chose both is a reading (**argued**).
    In the plate model with a full-strength branch each piece fails alone (the light
    doubles with a skip alone, and stays at nothing with a norm alone after a crossed
    plate) and the two keep it at full strength (**proved**). Both are not needed in
    general: a branch turned down to one over the depth keeps the size between 1 and
    `e` with no norm (**proved**).
    "Never loses the signal" is proved for a layer that projects. For any branch of slope
    `k` under one that sends zero to zero, the size of the signal stays between `1 − k`
    and `1 + k` times the input and the gap between two inputs keeps at least
    `(1 − k) ^ depth` of itself, while without the skip it falls to at most `k ^ depth`
    (**proved**; both reached `0.5 ^ 30` in the check; the lower bound holds for layers
    that differ, each of slope at most `k`). A branch of slope one can cancel
    the signal (**measured**: `−input`). At 32 layers a skip alone grew the activations
    9.9 million times, a skip with a norm 15 times (**measured**). In training at 64
    layers the pre-written test favoured skip with norm, but two of three plain seeds beat
    every skip-with-norm seed, and at 4 layers plain was best: no real support from that
    run (**measured**, 3 seeds).
    A branch of slope one can merge two inputs (**proved**). Batch normalisation in training
    mode reads the whole batch: in a batch of two only which value is larger is left
    (**proved**), and on an untrained ResNet-18 changing the other images moved one output
    by 19 to 23 percent in training mode and by nothing in evaluation mode (**measured**,
    one seed). Judge one example in evaluation mode.
  - **Verdict:** limits: the two are needed together for a full-strength branch, not in
    general; a branch of size one over the depth needs no normalisation (both statements are
    about the size of the signal, not about training). The training run here does not show
    the benefit.
  - **Read:** [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md), [skips and norms as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md), [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md), [the wind tunnel](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md), [Three ways to combine slope](../../a-map/combining-slope/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md), [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md)
- [ ] **A4. At depth, prefer pre-norm.**
  - **Practice:** pre-norm transformers train more easily.
  - **Model:** a pre-norm branch adds what it always added and the skip path carries the
    scale through; post-norm resets the size at every block (**proved**). This size fact is
    not the published reason for the easier training: Xiong and others (2020) give large
    expected gradients near the output layer at initialisation in post-norm, and well-behaved
    ones in pre-norm (**recollected**: their mean field analysis, which these theorems do not
    cover).
  - **Verdict:** agrees.
  - **Read:** [Symmetry](../../connection-to-regularisation-losses-and-games/symmetry/README.md), [symmetries](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
- [ ] **A16. In a deep residual stack with no normalisation, give the branches a slope budget.**
  - **Practice:** Fixup, SkipInit, ReZero and LayerScale scale every branch down, more for a
    deeper network; GPT-2 divides the last layer of each branch by the root of the branch count.
  - **Model:** a stack of `n` blocks `x + branch(x)` whose branches have slope (Lipschitz
    constant) `L` is at most `(1 + L) ^ n` times as steep as its input. With `L = budget / n` it
    is at most `e ^ budget` at any depth, and it keeps at least `1 − budget` of every distance
    (**proved**). Measure the slope of a branch and multiply every branch by
    `budget / (n × L)`. A normalisation holds the size by other means: there the rule changes
    nothing. Without the budget, the slope of a stack of ResNet blocks grew by 1.47 to 2.14 per
    block; with it, it stayed at 1.16 against the bound 2.72 (**measured**). The budget holds
    the slope and says nothing about learning: at depth 64 under plain SGD a branch scale of
    `1 / 64` learned no more than a linear model (error 0.131), a trained scale little more
    (0.096), and Adam with the same scale reached 0.0046 (**measured**, one seed, one task; the
    prediction that each SGD repair would halve the linear error **failed**).
    **Failed** in a trial: on a 16-block MNIST network without normalisation under Adam,
    following the rule gave a test error of 7.4 to 9.0 percent against 4.2 to 5.1 percent as
    it was (three seeds, **measured**). Under Adam or another adaptive optimiser do not
    apply it to a stack that already trains; compare both runs. Under plain SGD also raise
    the rate of the branch weights by the depth: at depth 64 the error was 0.044 against
    0.131 with one rate (one seed), and on MNIST 3.7 to 3.8 against 7.3 to 7.4 percent
    (three seeds, **measured**; one step moves a scaled stack by the square of the scale,
    **proved** for branches linear in their weights).
  - **Verdict:** agrees, and gives the number. With plain SGD the scale alone is not enough. Not under Adam without a comparison run (the trial).
  - **Read:** [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **A5. Where units die, use a leaky ReLU.**
  - **Practice:** leaky ReLU against the dying-ReLU problem.
  - **Model:** a layer has no memory: two inputs merged by a layer stay merged, and a dead
    state stays dead. A leaky ReLU with a positive leak merges no two inputs. **Proved.**
    In a trial on one MNIST script, a leaky ReLU alone gave a mean test loss of 0.0255
    against 0.0248 as it was, and four changes by rules (A1, A5, T3, S1) together gave
    0.0265: the gain of 8 percent of a first set of runs did not come back (three seeds,
    **measured**). Claim no gain from this change before a comparison run.
  - **Verdict:** agrees.
  - **Read:** [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md), [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **A11. Hold the slope down where robustness matters.**
  - **Practice:** spectral normalisation, weight decay, adversarial training.
  - **Model:** a network is no steeper than the product of its layers' slopes. A function can
    be gentle where the data lives and steep off it, and the distance to the nearest
    adversarial example is about the vertical error divided by the slope across the data
    (**proved**). Two models with the same loss on every data set can differ without limit in
    how fragile they are.
    For a whole-number input with a period, one step of the input changes the answer by
    at most `slope × frequency / period`, and some step changes it by that much (**proved**;
    the largest measured change was 1.000 of the bound at every frequency from 1 to 128).
    Do not assume that weight decay sets the slope of a trained network: on one small
    task, decay from 0 to 3 and input factors from 1 to 32 barely moved the measured
    slope, and factors from 64 to 512 raised it a lot (**measured**, one seed). Two close
    inputs with far-apart labels set a floor on the error of any model with a slope
    limit (**proved**), so look for them before capping the slope. A cap also limits how near
    the model can come: to pass within a distance `d` of a data point whose vertical error is
    `v > d`, it needs a slope limit of at least `√((v/d)² − 1)` (**proved**). This is about
    the nearest distance, not the loss. For a straight line
    the nearest distance is exactly the vertical error over `√(1 + slope²)`, so the
    constant of the sandwich cannot be improved (**proved**).
    A product of layer sizes above one only permits exploding gradients. The certificate
    (lead over the slope bound) is a radius inside which no move flips the answer (**proved** for
    each pair of answers). Dividing each weight matrix by its spectral norm in training raised
    the median certificate 2.3 times, weight decay not at all, and three predictions written
    before the run **failed** in size or outright (**measured**, digits, one seed).
    With many classes, the smallest of the lead over the slope bound over the other classes
    is a certified radius for the answer (**proved**).
  - **Verdict:** sharpens. The loss cannot see fragility; measure it apart.
  - **Read:** [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md), [how steep a network can be](../../connection-to-the-shape-of-a-network/network-slope/README.md), [The dimpled manifold](../../connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md), [the dimpled manifold note](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **A15. For robustness, train off the data: the loss on real data will not do it for you.**
  - **Practice:** weight decay, input noise, adversarial training; judge by test accuracy.
  - **Model:** on real data the slope of the loss in the slope across the data is zero, so
    with one layer plain training never moves it (**proved**). With two layers it is the
    outer weight times an inner weight that does not train, and it grows as the outer
    weight grows (**proved**; 17 times in one network, **measured**). Weight decay multiplies it by
    `1 − learning_rate × decay` per step; noise off the data charges the slope squared
    times the noise squared; the worst step within a budget charges the slope times the
    budget (**proved**). With two layers it grows by the factor by which the outer weight
    grows (**proved**). In one small network plain training made it 17 times larger, weight
    decay 0.1 brought it to 0.68 of that, an adversary to 2.5% and noise off the data to
    1.3%, the last with the same loss on new real data (**measured**, one seed). The local
    slope gave the smallest adversarial step within a factor 2 for 70% of the points
    (**measured**, a failed prediction of 80%). These theorems are for a flat sheet of
    data. On a circle the decay, the noise along the radius and the two-layer result
    matched the flat formulas, but with noise in every direction the best slope across
    the data was not zero (0.243, near one over twice the radius), and a network fed raw
    coordinates raised its slope along the radius from 0.015 to 0.60 while the weights
    of coordinates that are zero on all the data did not move (**measured**, one seed).
    For a curved sheet the decay, the noise across it, the worst step across it and two
    layers act as on a flat one (**proved**); noise along the tangent of a sphere makes
    zero the wrong slope across (**proved**). The slope off the data grows with how steep
    the fit must be: labels times 0.25, 1 and 4 gave median slopes across of about 0.5,
    1.5 and 4.5, and inputs times 4 a lower one (**measured**, three seeds). The guess of
    the smallest step from the local slope held in only three of five seeds for regression
    and in all five for a classifier (**measured**).
  - **Verdict:** sharpens. Measure the slope in the input or the smallest step that changes
    the answer; add noise or an adversary that leaves the data; do not expect longer
    training to help.
  - **Read:** [the dimpled manifold: what training does to the slope off the data](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md)
- [ ] **A14. Treat frequency, bump width, stride and temperature as one dial.**
  - **Practice:** each is tuned as its own setting.
  - **Model:** squeezing a function by a factor multiplies its slope by that factor and
    divides its distance to the data by it. A higher frequency, a narrower bump, a larger
    stride and a lower temperature are all that squeeze. **Proved.**
  - **Verdict:** new.
  - **Read:** [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md), [insights](../../a-map/insights/README.md), [radial basis functions](../../connection-to-the-shape-of-a-network/radial-basis/README.md)

- [ ] **A18. A certified radius is a gap over a slope: print the gap, and try the linear model first.**
  - **Practice:** limit the largest singular value of every layer (spectral normalisation,
    Lipschitz networks) and report certified accuracy at a radius.
  - **Model:** in a stack of blocks `x + (budget / depth) × second(|first(x) + bias|)` with both
    matrices of largest singular value at most one, an input can move by
    `gap / (readout slope × e^budget)` before the answer changes, for every weight
    (**proved**). The promise says nothing about the gap. On digits a network trained by Adam
    for the radius certified 74%, 49% and 17% at radii 0.5, 1.0 and 1.58 with 90.2% clean
    accuracy, and the same blocks trained with cross-entropy reached 98.3% clean and certified
    15% and 0% (**measured**, one seed). That a budget above zero would beat the linear model
    on certified accuracy **failed** at all three radii: the linear model certified 77%, 58%
    and 32%. float32 kept the certificate; float16 and 8-bit weights cost some of it, by at
    most `depth × e^budget × rounding error` in the stream (**proved** for the blocks,
    **measured**).
    A window attention block built from gate matches, sparsemax and clipped values keeps the
    promise only when divided by `√window + size × window × √2`, 26.6 for a window of 16
    (**proved**); divided so, it did not learn a look-up in the time given, which was 500 steps against 2500 for
    the models it was set beside, so this does not compare them (**measured**, one seed). The
    look-up verdicts for those other models are not settled either (A17): over three seeds
    cut by the five-minute cap the gap held at steps 300 to 600, the prediction that the
    transformer would reach 90 percent within the run on two seeds **failed** (none did), and
    whether the fall at the last step repeats was not tested.
  - **Verdict:** sharpens: the slope limit is cheap to guarantee; the margin has to be trained
    for and costs accuracy.
  - **Read:** [a network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)

## Learning rate, batch and optimiser

- [ ] **O1. Keep the learning rate times the sharpness below 2.**
  - **Practice:** there is a largest stable learning rate.
  - **Model:** a direction of strength `s` shrinks when `learning_rate × s` is below 2, holds
    at 2 and grows past it. **Proved** for a model linear in its weights. With momentum `m`
    the edge is at `2 × (1 + m)`: a state that flips sign at every step keeps its size
    there, over it a flipping state grows by one factor at every step, and under it every
    real growth factor is inside `−1` to `1` and a swinging error loses `√m` a step
    (**proved**). For a model that is a product of two weights the way back
    from past the edge is **proved**: a step scales the gap between the two weights by
    `1 − learning_rate² × miss²`, so a swinging miss moves the weights to a flatter fit, and
    with a label of zero the strength falls at every step while `learning_rate × strength`
    is under 4. Starts between 2 and 4 came back and a start above 4 diverged (**measured**).
    In a small tanh network the sharpness rose until it met `2 / learning_rate` and stayed
    there while the loss still fell (**measured**, one seed). With momentum 0.9 the sharpness
    passed `3.8 / learning_rate` three times, fell back each time and did not rest there: a prediction that it would **failed**. In 16 000 steps that seed settled there
    (1.00 of `3.8 / learning_rate`) and two other seeds stayed under it (0.93, and 0.53,
    both still rising slowly; three seeds, **measured**). In the product model a run that
    settles without hitting a fit exactly ends at a strength of at most
    `2 / learning_rate` (**proved**), and near the edge a start at `r` times it lands
    about `2 − r` times it (**argued**, **measured**). Under the momentum edge every state
    of one quadratic direction tends to zero, for momentum between −1 and 1 (**proved**).
    That sharpness climbs is not a law of all networks: it falls for a saturating unit
    (**proved**). Staying under the edge is not the best rate: with
    one learning rate for a weakest strength `m` and a strongest `M`, no rate shrinks both
    faster than `(M − m) / (M + m)` a step, and `2 / (M + m)` reaches it (**proved**; the
    ratio `M / m` is the condition number).
    With weight decay above zero, gradient descent converges to the fit from every start
    exactly when the rate times the sharpness is under 2 along every eigendirection
    (**proved** for a model linear in its weights). For a recurrent or clipped network the
    ceiling may not hold: an LSTM run without its clip at rate 8.18, half the computed
    ceiling, had a validation loss between 25 and 44 (one seed, **measured**; why is
    **open**).
    **Do not guess the rate of a network from its starting weights.** `2 / largest strength`
    read at the start **failed** as a guess in all three tests (one seed): the largest rate
    that did not diverge was 1.9 to 11.5 times the guess for dense ReLU networks and 2.04 to
    2.28 times it for small transformers under plain descent (safe, but low), and 0.22 to
    0.78 times it under Adam (not safe) (**measured**). Measure the sharpness again after
    some training. The kernel moves too: in a two-layer ReLU network the three strongest
    directions of the starting kernel stopped being only stretched. The median share of their
    image off their own line reached 0.86 at width 16, 0.32 at width 256 and 0.15 at width
    4096; that it stays below 0.1 at width 4096 **failed** (**measured**, three seeds, 500
    steps).
  - **Verdict:** sharpens. A loss that spikes and recovers while its trend falls is training
    at the edge; lower the rate when the trend stops falling.
  - **Read:** [The largest step](../../connection-to-how-training-works/the-largest-step/README.md), [the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md), [One factor, again and again](../../a-map/one-factor/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **O2. If training is slow, look at how uneven the strengths are.**
  - **Practice:** badly conditioned problems train slowly; normalise the inputs.
  - **Model:** the best single step is `2 / (weakest + strongest)`, and it shrinks the slowest
    direction by `(strongest − weakest) / (strongest + weakest)` per step. No step size does
    better. **Proved.** With strengths `1 / frequency²` a wave of frequency 24 took 1 657
    steps, and with equal strengths 2 (**measured**, one seed).
    **Failed** as a setting on a network: on `mnist_hogwild` (a small convolutional network,
    gradient descent with momentum) raising the rate from 0.01 to half the ceiling, 0.126,
    ended **worse** on all three seeds (mean test loss 0.059 against 0.050; **measured**).
    In that one sweep a quarter of the ceiling had the lowest loss, 0.040: one script, three
    seeds, the point picked after the runs and not run again. That is an observation of one
    trial, not advice. The statement about the best single step
    is for the linear model. Do not set half the ceiling without a comparison run. Which share is right in general is **open**.
  - **Verdict:** sharpens. Equal strengths have a price past the threshold: see S6. For a real network, half the ceiling is only a hint to test.
  - **Read:** [The largest step](../../connection-to-how-training-works/the-largest-step/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **O3. Do not count on a warm-up to make a larger final rate stable.**
  - **Practice:** learning-rate warm-up; curricula.
  - **Model:** under a schedule the error left is the product of the step factors, and a step
    too large for a direction makes it grow (**proved**). When the cost of a step grows as
    the square of its size, `N` small steps cost `1 / N` of one big one (**proved**). That
    this is why warm-up works **failed** where the sharpness stays the same: a schedule that
    ends past the edge makes the error grow without bound, however small its first steps
    were (**proved**, unless the warm-up happens to remove the error exactly). A schedule
    never grows the error while each rate times the sharpness at that step is between 0 and
    2 (**proved**), so a warm-up can protect only if the sharpness falls while the steps are
    small; whether that happens often enough in real networks to explain the habit is
    **open**. A test on a small network also **failed**: a linear warm-up over 100 steps did
    not raise the largest learning rate that trains (ratio 1.000 against a predicted 1.5, 5
    seeds; **measured**). If you use a warm-up to reach a larger rate, measure the sharpness
    before and after it. For Adam see O14. Equal steps are the cheapest way to cut a
    distance under a square-law cost, and when every step also has a fixed price the total
    is least when the price of the steps equals their cost, at
    `steps = distance × √(cost_rate / price)` (**proved**).
  - **Verdict:** disagrees with the usual reason given for warm-up under gradient descent:
    small first steps alone do not allow a larger final rate. Agrees that many small steps
    cost less than a few big ones.
  - **Read:** [The largest step](../../connection-to-how-training-works/the-largest-step/README.md), [many small steps](../../fundamentals-batches-small-steps-and-budgets/small-steps/README.md), [Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md)
- [ ] **O4. Double the batch and the learning rate together only while the rate is small.**
  - **Practice:** the linear scaling rule.
  - **Model:** two small steps on two batches equal one big step on both, minus a term of
    size `learning_rate²`. So the rule holds while that term is small, and it stops at the
    edge of O1. **Proved**, and the distance between the two is at most
    `learning_rate² × ‖features of the second batch‖² × ‖first push‖` (**proved**). Three
    batches add one such term for each pair and one of size `learning_rate³` (**proved**).
    On a small network on MNIST with the rate grown with the batch, a base rate of 0.05
    held to batch 256 and collapsed by 1024; a base rate of 0.0125 held to 2048 and had
    trained less in the same passes (**measured**, one seed). Raise the batch in steps and
    watch the loss; to keep the noise level, keep `rate / batch` fixed (**measured** in
    linear regression).
    With any number of batches there is one term for every increasing choice of steps
    (**proved**). On one small task the loss stayed above its lowest value by an amount
    close to proportional to `1 / batch` at a fixed rate, and a small batch needed a smaller
    rate (**measured**, one seed).
  - **Verdict:** limits.
  - **Read:** [Batches, small steps and budgets](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/README.md), [batch size and learning rate](../../fundamentals-batches-small-steps-and-budgets/batch-size/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **O5. With Adam, use AdamW, not an L2 penalty in the loss.**
  - **Practice:** AdamW replaced Adam with L2.
  - **Model:** a decay put inside Adam's rescaling is divided away with everything else. Only decay applied outside keeps a fixed strength. **Proved** for Adam with no memory. With memory and no `eps`, Adam does not see a rescaling of the loss; a decay inside the gradient is then divided by that factor and the AdamW decay is not (**proved**).
    With decay inside memoryless Adam every weight loses the same amount, and rescaling the
    loss changes the strength of the decay; under AdamW it does not (**proved**; **measured**
    with real Adam).
  - **Verdict:** agrees.
  - **Read:** [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md)
- [ ] **O6. With Adam, hold data out: it may fit the weak directions, and the noise in them, sooner.**
  - **Practice:** Adam trains fast and sometimes generalises worse than SGD.
  - **Model:** with no memory an Adam step is the sign of the gradient, so a gap closes by
    `learning_rate` per step whatever the strength (**proved**). Gradient descent makes weak
    directions wait. That Adam removes the wait is **proved** (with no memory) only for a weak direction that
    lies along a single weight, with `2 × size × noise < 1` (`size` of the feature, label
    noise `noise`). As a general statement it **failed** (proved false): a weak direction
    turned between two weights does not move at all while the strong part of the gradient is
    the larger one. With real Adam the weak direction halved at step 584 along a weight and
    at step 10 048 turned by 45 degrees; gradient descent took 3 466 steps either way
    (**measured**, no randomness, one run). Which case a real network is closer to is
    **open**.
    On noisy labels Adam fitted the fast noise far sooner than gradient descent and reached a
    worse best error (**measured**, one setting): hold data out and stop early.
  - **Verdict:** limits: Adam fits weak directions sooner in some cases, not by law.
  - **Read:** [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md)
- [ ] **O7. Clip the gradient where one bad step is costly, and count the cost in steps.**
  - **Practice:** gradient clipping for recurrent and unstable models.
  - **Model:** with clipping, a fit at distance `gap` cannot be reached in fewer than
    `gap / (learning_rate × limit)` steps. **Proved.**
    Adam has a cap too: without memory it moves at most
    `steps × learning_rate × √(number of weights)`, and clipping before it changes nothing
    (**proved**). With memory, clip: one huge gradient poisons the memory for many steps
    (**measured**, a toy problem).
    With memory a step after the first can be larger than the learning rate: the ceiling is
    set by the two decays and the step count alone and some gradients reach it (**proved**),
    7.1 learning rates at 3000 steps with the default decays (computed from the formula).
  - **Verdict:** agrees, with the cost.
  - **Read:** [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md), [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md)
- [ ] **O8. Do not compare models by sharpness alone.**
  - **Practice:** flat minima generalise better.
  - **Model:** rescaling the weights by `c` keeps every output, makes the loss flatter by
    `c²` and the fit farther by `c`. Flatness means nothing until the units of the weights
    are fixed. **Proved.** Scaling one layer up and the next down keeps the function of a
    ReLU unit, can make a minimum as sharp as you like, and cannot make it flatter than a
    floor set by the function (**proved** for one unit and for two weights that are
    multiplied). In a trained network a scale of 10 made the loss 56 times sharper with no
    output changed, and the sharpness for shifts measured as a share of each weight
    (adaptive sharpness) did not move (**measured**). For two weights in a row the cost
    of shifting each by a share of itself depends only on the output, so no scaling of the
    layers changes it (**proved**), while the sharpness of that fit is `outer² + inner²`
    (**proved**) and moves with the scaling. A flat place makes an error in the weights
    cheap, not a change of the labels: a label change cost the same at every flatness
    (**measured**, one seed). Across twelve networks the sharpness followed the learning rate, and the flatter ones did
    not have the smaller gap: a prediction that they would **failed** (one seed). In a repeat
    with five seeds and starts of four sizes the flatter ones did (median rank correlation
    0.96), with the size of the start driving much of it (**measured**). For a chain of
    weights the least sharpness is at weights of equal size (**proved**). Flat and near the
    start in fixed units bound the gap of the model with randomly shifted weights
    (**proved**, PAC-Bayes; an upper bound for that model only).
    For a whole ReLU layer each unit has its own scale: the raw sharpness can be made as
    large as you like, and the cost of shifting each weight by a share of itself does not
    change (**proved**). The rescaling statements hold for cross-entropy too (**proved**).
  - **Verdict:** limits. If you report a flatness, report the one for shifts measured as a
    share of each weight.
  - **Read:** [Symmetry](../../connection-to-regularisation-losses-and-games/symmetry/README.md), [flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md)
- [ ] **O9. On weights that feed a normalisation, read weight decay as a step-size control.**
  - **Practice:** weight decay on normalised layers still matters.
  - **Model:** for a loss that ignores the scale of the weights, the gradient is at right
    angles to the weights, so a step only makes them longer (**proved**). Their size is then
    not slope.
    With plain SGD the learning rate times the decay then sets the resting length of the
    weights (**proved**) and so the angle turned per step: once the length has stopped changing, every step turns
    the weights by `arccos(1 − rate × decay)`, whatever the gradient, which is between
    `√(2 × rate × decay)` and `π / 2` times it (**proved**, plain SGD with decay; nothing
    about momentum, Adam, or whether the length comes to rest; measured on one layer). Under Adam the turn goes as one over the length and
    this rule does not carry over (**measured**).
    Batch norm, layer norm and weight norm are scale invariant (**proved**, with no `eps`),
    and a step from weights multiplied by `scale` is a step from the old weights at the rate
    `rate / scale²` (**proved**).
  - **Verdict:** sharpens.
  - **Read:** [Symmetry](../../connection-to-regularisation-losses-and-games/symmetry/README.md), [symmetries](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
- [ ] **O10. Expect the coarse pattern first, and do not read a plateau as the end.**
  - **Practice:** networks learn simple things first; some generalise long after they fit
    (grokking).
  - **Model:** each direction of the error has its own clock, about
    `1 / (learning_rate × strength)` steps. A strong direction is learned first, none can be
    hurried, and every direction with some strength is learned in the end (**proved**, for a
    model linear in its weights trained on the full batch).
    **Do not use these clocks or bounds for mini-batch training or for a network.** The share
    of error left stayed between `1 − steps × rate` and `exp(−steps × rate)` at every
    measured point in the full-batch linear control, at only 26.6% of points with batches
    of 4 and 19.9% with batches of 1, and at 11.1% to 28.9% of points for a tanh network;
    both bounds broke, the upper one more often (**measured**, 16 points, 200 steps, five
    seeds where there is randomness). Half
    of a direction takes between `1 / (2 × rate)` and `ln 2 / rate` steps, and while a
    strong direction is learned a weak one has hardly moved (**proved**); a real grokking run on addition modulo 97 was not such a clock: the fit on the
    features of the start had 0.07% test accuracy at most and the trained network 100%, so
    the features changed (**measured**, one seed): "grokking is the long clock of a weak
    direction" **failed** for that run. More steps cannot replace features that
    move: check whether they move before counting on a longer run. In a small ReLU network the
    high-frequency part of the error sat still for 500 steps and reached 10% at step 1 575,
    36 times later than the low-frequency part (**measured**, one seed). A second kind of
    plateau: with noise in the steps, the weights can sit in a shallow valley of the loss
    and leave it later. The wait is one over the first energy above zero of a wave problem
    made from the loss, and grows as the exponential of the height of the hump over the
    size of the noise (**recollected**: Kramers; the resting place of noisy descent as the
    lowest wave is **proved**). On a loss with two valleys the mean loss came down twice
    with no hump between, and the mean wait was 56.5 against a predicted 50.2 (**measured**,
    one seed).
    For a readout on fixed features the count is exact: the gap of a direction is
    multiplied by `1 − 2 × learning_rate × (strength + decay)` at every step, so it needs
    `ln(share left) / ln(that factor)` steps (**proved**, with the loss written as
    `strength × gap²`). The formula gave 1 656.7 steps for a direction of strength `1 / 24²`
    and the run took 1 657 (**measured**, one seed).
    With momentum the order holds for the start and not for the finish: under the momentum
    edge every direction that swings loses the same share of its energy at each step, the
    momentum itself (**proved**), and with momentum 0.9 directions of strength 1, 0.1 and
    0.01 fell under 1% of their start at steps 87, 80 and 84 (**measured**, one model).
    With a rate at most half the edge, `ln(start error / tolerance) / (rate × weakest
    strength)` steps are enough, and the strongest strength bounds them from below
    (**proved**). In the tangent kernel of a wide network on a circle, frequency 8 over
    frequency 1 was 0.0032, 0.0067 and 0.0140 at 1, 2 and 4 ReLU layers, and 0.0094 at 4
    layers with skips (width 2048, one seed, **measured**): depth lifted the high
    frequencies and skips took part of that back.
  - **Verdict:** sharpens. Before calling a run converged, wait a few times longer than the
    last drop took. More noise in the steps shortens the wait in a shallow valley.
  - **Read:** [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md), [spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md), [One factor, again and again](../../a-map/one-factor/README.md), [the false vacuum](../../connection-to-heat-and-smoothing/a-wave-in-two-valleys/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md), [a deep network in its kernel regime](../../why-networks-obey-it/a-deep-network-in-its-kernel-regime/README.md)
- [ ] **O11. Choose the starting weights knowing that training ends at the fit nearest to them.**
  - **Practice:** gradient descent has an implicit bias.
  - **Model:** if gradient descent arrives at a fit, no other fit is nearer to where it
    started, and the function it ends with stays as close as possible to the starting one.
    **Proved** for a model linear in its weights. From a start at zero that fit is the
    shortest weights that fit (the minimum-norm interpolant), and the part of any other
    start that no feature sees is never changed by training (**proved**; **measured**: a
    part of length 7.78 was still 7.78 after 172 steps, and the final weights were longer
    by exactly that part).
  - **Verdict:** sharpens. The bias is exact here: least travel from the start. For the
    shortest fit start a linear readout at zero.
  - **Read:** [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md), [the path of least action](../../fundamentals-the-shortest-trip/least-action/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **O12. When training inside a subspace, expect a longer trip.**
  - **Practice:** low-rank adapters train a small part of the weights.
  - **Model:** confining the weights to a subspace never shortens the distance to a fit.
    **Proved.**
    This holds for any restriction of a model linear in its weights (frozen layers, masks,
    low rank): compare distances on the product, not on the factors (**proved**). Low rank does
    not replace data: try a few ranks on held-out data (**measured**, linear model).
  - **Verdict:** agrees, with the direction of the cost.
  - **Read:** [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md)
- [ ] **O13. When the scale of the features changes, move the learning rate and the weight decay with it.**
  - **Practice:** a learning rate tuned before a change of normalisation, of input units or
    of an embedding scale is tuned again after it.
  - **Model:** multiply the features that feed a trained layer by `scale`. The same
    predictions at every step need the learning rate divided by `scale²` and the weight
    decay multiplied by `scale²`: the sharpness goes up by `scale²`, and the weights that
    fit are shorter by `scale`, so the same decay would bite less. **Proved** for one
    trained layer with squared error. With features times 5, the rate divided by 25 and
    the decay times 25, the predictions agreed to 2.4e-16. With the decay left as it was
    they differed by 14%, and with the rate left as it was training diverged
    (**measured**, one seed).
  - **Verdict:** sharpens. The decay is the half that is forgotten.
  - **Read:** [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)

- [ ] **O14. Warm up Adam: its first step moves every weight by the learning rate.**
  - **Practice:** a linear warm-up for Adam and AdamW; RAdam.
  - **Model:** with the bias correction and no `eps`, the first Adam step is the learning rate
    times the sign of the gradient: a weight whose gradient is `1e-8` moves as far as one whose
    gradient is `1e8` (**proved**). Step one therefore moves the weights by
    `learning_rate × sqrt(parameters)`, whatever the loss looks like. A warm-up makes that move
    small while the two running averages fill. Its usual length is `2 / (1 − beta2)` steps
    (**recollected**: Ma and Yarats 2021 [@ma2021warmup]). With the default `eps`, Adam moved 99.7 percent of
    the weights of a ResNet-18 by one learning rate at step one and plain SGD none; a linear
    warm-up over 100 steps cut the distance travelled in the first 10 steps to 0.049 of what it
    was (**measured**, one seed). Keep `eps` above zero: with 0, the weights that have no
    gradient stop being numbers (**measured**).
    After step one the step is not held to the learning rate: with gradients that change it
    can be larger (**proved**, see O7). With a gradient that does not change, a step is the
    rate times `|gradient| / (|gradient| + eps)` (**proved**); in nanoGPT's first step 90.6
    percent of the weights moved by 0.99 to 1.01 learning rates, and the predicted 99
    **failed**. In trials, adding the warm-up took the lowest validation loss of nanoGPT
    without one from 0.8863 to 0.8395 (one seed), and on the `vae` of `pytorch/examples` it
    ended 0.9 percent worse (three seeds, **measured**): compare.
  - **Verdict:** agrees, and says what the warm-up protects against.
  - **Read:** [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md), [step rules](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md), [the trials](../fixing-a-repository/README.md)

- [ ] **O15. What can be solved in closed form needs no learning rate, and you can measure what that costs.**
  - **Practice:** fit a readout or a probe by ridge regression; train a stack one block at a
    time on what is still wrong (gradient boosting with shrinkage, random features).
  - **Model:** the weights that solve the normal equations are the best ones for that block,
    and a block added with any shrinkage between zero and two never raises the training
    squared error (**proved**); one run gives the model of every smaller depth (**proved**).
    Nothing is said about new data. On digits, 8 blocks of fixed random features solved this
    way reached 95.6% in 4.7 seconds with a spread of 0.09 points over three draws, against
    98.3% for the same blocks trained by Adam (**measured**). On characters the same recipe
    reached 2.61 nats against 1.34 for Adam, and was no faster: the prediction that it would
    get below 2.34 **failed**. The cap that keeps the slope promise kept about 1% of each
    block's fit there.
    A softmax readout on frozen features can also be trained by repeated solves with no
    learning rate, and no step raises the cross-entropy (**proved**; 0.967 test accuracy
    against 0.956 for the squared-error readout, one seed). Rules for the rest, on MNIST
    (one seed, **measured**): depth stopped at 24 blocks by "the last 4 blocks gain under
    0.1 points"; width still helped at 4096; over budgets 0.5 to 16 the held-out error was
    lowest at 8 and 16 was worse. On characters, removing the cap on the solved matrix
    improved the loss from 2.614 to 2.386 nats and stayed far from Adam's 1.337 (one seed).
  - **Verdict:** sharpens: a solve removes the tuning and is repeatable; on a hard task the
    features it cannot learn cost more than the tuning saved.
  - **Read:** [a network with a slope budget](../../connection-to-the-shape-of-a-network/a-network-with-a-slope-budget/README.md)

## Regularisation

- [ ] **R1. Use weight decay or early stopping as one tool with two handles.**
  - **Practice:** both are used, often together, as if they were separate.
  - **Model:** both put a floor under the strength of every pattern. Stopping after `t` steps
    leaves no more of the error, in every direction, than weight decay of strength
    `1 / (learning_rate × t)` (**proved**). At the matched setting early stopping left less
    in 26 of 30 directions (**measured**). The share of a direction the two leave never
    differs by more than a half, reached with one step at a rate of one (**proved**), and
    for rates up to 0.1 the largest gap was 0.214 (**measured**). In a small network the
    two gave test errors of 0.0225 and 0.0226 and functions 0.016 apart at the matched
    setting, while at another stopping time the test errors differed by 30% (**measured**,
    one seed). What stopping has learned of a direction is between what the matching decay
    has learned and twice that (**proved**). A decay `λ` also caps the travel that one
    pattern of residual `r` can cause at `|r| / (2 × √λ)`, whatever the strength of the
    pattern, where without decay it is `|r| / √strength` with no ceiling: that is how
    decay takes the top off the peak of double descent (**proved**; the cap is reached by
    the pattern whose strength equals the decay).
    From any start, gradient descent with decay tends to the ridge fit when
    `rate × (‖predict‖² + decay) < 2`, and a direction keeps `r / (1 + r)` of its target,
    `r = strength / decay`, between half of and all of `min(r, 1)` (**proved**, linear).
  - **Verdict:** sharpens. Alike, and not equal.
  - **Read:** [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
- [ ] **R2. Set the regulariser between the strength of the signal and of the noise.**
  - **Practice:** regularise more and you underfit, less and you overfit.
  - **Model:** the expected squared error at a new input is bias squared plus variance. A
    floor under every strength raises the first and lowers the second: a pattern weaker than
    the floor is not learned, a stronger one almost as before. **Proved.** For one weight
    with a target and noise in the labels, the expected squared error is least at the floor
    `noise² / target²`, whatever the strength (**proved**). On a grid of 41 floors the
    measured error was least at the value nearest to it, for two sizes of the target
    (**measured**, 4 000 draws, one seed). In a network trained in every layer the rule
    "more decay, more bias, less variance" did not hold one way: a little decay lowered
    both, and the error was still U-shaped (**measured**, one tanh network, 64 noise
    draws, one seed; the prediction failed). So sweep the decay. With the signal along one
    direction and the noise along another, every small enough floor beats no floor: any
    floor up to the noise strength with
    `2 × target² × noise_strength³ × floor < noise_variance × signal_strength²`
    (**proved**; the range is safe, not sharp: larger floors also helped in the measured
    problems).
    With a noise direction at least four times stronger than the signal direction the
    equation for the best floor can have three roots and the error two dips (**proved** by
    an example): sweep over a wide range.
  - **Verdict:** sharpens. The dial is the floor, and it has a best value: the noise
    variance over the square of the size of the weights you expect.
  - **Read:** [Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md), [bias and variance, and what the dial is](../../fundamentals-bias-and-variance/bias-variance/README.md), [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **R3. Count dropout as weight decay.**
  - **Practice:** dropout is its own regulariser.
  - **Model:** under dropout the expected squared error is the plain one plus
    `v = r / (1 − r)` times the sum of the squared shares of the features, `r` the drop rate
    (**proved**). It is one weight decay only when the features have one size, so standardise
    the inputs of the layer (**proved**). With mean squared error and SGD,
    `weight_decay = 2 × r / (1 − r) × mean square of the inputs` (**argued**, **measured**).
    A rate of 0.5 is not a safe default: the best rate was near `μ / (n + μ)` for `n` examples,
    `μ` the noise variance over the weight variance (**recollected**, **measured**). For
    cross-entropy and for trained hidden layers the identity does not carry over.
    With features of unequal size the plain length of the weights can grow with the drop
    rate; the length weighted by the feature sizes falls (**proved**).
  - **Verdict:** sharpens. Tune the two together, not as two unrelated settings.
  - **Read:** [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md), [dropout is weight decay](../../fundamentals-dropout-noise-and-other-regularisers/dropout/README.md)
- [ ] **R4. With hard labels, give the loss a floor.**
  - **Practice:** label smoothing; classifiers get overconfident when trained long.
  - **Model:** for a sure label no finite score is best, so the loss asks for more slope for
    ever. For a label strictly between zero and one a finite best score exists (**proved**). Both
    statements are for two classes. With any number of classes the loss is least where the
    shares are the labels (**proved**, Sections 11 and 12 of the page).
    That early stopping and weight decay give the floor that smoothing gives **failed**
    (proved false for one weight per example). All three keep the lead finite, but weight
    decay and early stopping give an example with a larger input a larger lead, and only
    smoothing gives every example the same lead (**proved**; with shared weights **open**).
    With smoothing the loss is least where the shares are the smoothed labels: the lead of
    one score over another is the log of the ratio of their labels (**proved**), so smoothing
    sets the lead. Give the loss raw scores, not probabilities (**measured**: the textbook
    formula overflows in float32 from a top score of 89).
    On separable data the cross-entropy of a linear model has no lowest point, and a weight
    decay above zero gives it exactly one (**proved**). Squared error on a sigmoid stops
    pushing on an example that is confidently wrong (**proved**).
  - **Verdict:** agrees about label smoothing. Weight decay and early stopping are not
    replacements for it if you want one lead for every input.
  - **Read:** [Classification](../../fundamentals-classification/classification/README.md), [cross-entropy](../../fundamentals-classification/cross-entropy/README.md), [insights](../../a-map/insights/README.md)
- [ ] **R5. Read input noise as smoothing, and know its charge.**
  - **Practice:** adding noise to the input gives a smoother model.
  - **Model:** for squared error and a curve with a slope limit, noise of spread `σ` is the
    loss of the curve smoothed by heat for time `σ² / 2`, plus at most `slope_limit² × σ²`.
    Heat removes fast waves first. **Proved.**
    On inputs of `d` dimensions the slope bound stays and the bound on the cost grows like
    `√d` (**proved**; whether that price is sharp is open).
  - **Verdict:** sharpens.
  - **Read:** [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md), [heat and the squiggly line](../../connection-to-heat-and-smoothing/heat-equation/README.md), [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md)
- [ ] **R6. Read mixup, adversarial training and stochastic depth as charges on slope.**
  - **Practice:** three separate tricks.
  - **Model:** a model that fits every blend of two examples is straight between them. The
    worst nudge of size `ε` on each input lowers a linear score by exactly `ε` times the
    summed sizes of the weights. A residual branch kept with chance `q` is, on average, the
    input plus `q` times the branch. **Proved.**
    Averaging the answer over a whole group of moves at test time gives exact invariance, at
    no extra slope when the moves keep distances (**proved**); augmentation in training got only
    part of the way, and mixup did not lower the slope (**measured**, a failed prediction).
  - **Verdict:** sharpens.
  - **Read:** [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md), [the mixing note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)
- [ ] **R7. Set the spread of input noise to the input error you want to survive, and expect little from it for patterns much wider than that error.**
  - **Practice:** the noise level of an augmentation is tuned by hand, and noise is expected
    to make a model robust.
  - **Model:** for one wave and an input that may be wrong by `tolerance`, the best smoothing
    is noise of about the spread `tolerance`, and it multiplies the worst error by
    `cos(frequency × tolerance / 2)`: 0.97 when the tolerance is a twelfth of the wavelength
    (**proved**). A sum of six long waves gained the factor 0.98 (**measured**, one seed). From
    a quarter of a wavelength on, the best thing to do with a wave is to remove it, which needs
    a spread of about half its wavelength (**proved**). A wave you want to keep holds 0.9 of
    its amplitude only if the spread is under 0.073 of its wavelength, so whatever the model
    fits at a finer scale than the noise is given up (**proved**, the fade). Whether to train with the noise or to
    smooth after training depends on the plain fit: near the peak of double descent only
    training with the noise helped, and for a sound fit the two were the same within 3%
    (**measured**, one seed each).
    A two-layer tanh network trained by Adam on inputs drawn at random was not wild, and
    there smoothing after training beat training with noise in 9 of 10 seeds; on evenly
    spaced inputs noise won in 9 of 10 (**measured**; the prediction that noise would win at
    random inputs **failed**). Try both.
  - **Verdict:** sharpens.
  - **Read:** [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md)

## When to stop

- [ ] **T1. Ask two questions apart: has training finished, and should it stop early?**
  - **Practice:** "stop when the loss is flat" is used for both.
  - **Model:** a small gradient says the weights are close to the fully trained ones
    (**proved**, given a floor on `A.T @ A`, which acts on changes
    of the weights; a floor on the kernel is not what is asked). It does not say the finished model is the one
    to want. Stopping early is about noise.
  - **Verdict:** sharpens.
  - **Read:** [when to stop training](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
- [ ] **T2. If the noise level is known, stop when the training residual reaches it.**
  - **Practice:** not widely used in deep learning.
  - **Model:** pattern by pattern this stops at half the best number of steps and costs at
    most twice the best error (**proved**). In the repository's run it cost 1.33 times the
    best (**measured**, one run). The rule is Morozov's discrepancy principle
    (**recollected**). When the noise level is not known, a model under the threshold whose
    features contain the target gives it: `residual energy / (points − features)`
    (**recollected**). With 128 points and 40 features the mean estimate was 0.2499 for a
    true 0.25, and dividing by the points gave 0.172 (**measured**, 2 000 draws, one seed).
    The estimate is biased upward when the features cannot express the clean labels, because
    what they miss is counted as noise: with 10 waves the mean was `3.3 σ²` (**measured**;
    the prediction of a bias under `σ² / 2` **failed**). With one threshold for the whole
    expected residual, no earlier step is better by more than a factor of two, and a later
    step can be better by any factor (**proved**): safe against stopping too late, not
    against stopping too early.
  - **Verdict:** new to most practitioners; established in inverse problems.
  - **Read:** [when to stop training](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **T3. Otherwise set data aside and stop at its lowest error.**
  - **Practice:** early stopping on a validation set.
  - **Model:** the step chosen on held-out data has a true error within twice the estimate's
    error of the best step (**proved**). With 10 of 40 points set aside it was within 1.10
    of the best step of its own run (**measured**).
    In a trial on one MNIST script, held-out data set aside alone gave a mean test loss of
    0.0280 against 0.0248 as it was, and four changes by rules (A1, A5, T3, S1) together
    gave 0.0265: the gain of 8 percent of a first set of runs did not come back (three
    seeds, **measured**). Claim no gain from this change before a comparison run.
    With `m` held-out points, losses between 0 and `B` and `T` candidate steps, every
    estimate is within `ε` with chance at least `1 − 2T exp(−2mε² / B²)` (**proved**).
  - **Verdict:** agrees, with a guarantee.
  - **Read:** [when to stop training](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **T4. With noisy labels, do not train to the end unless far past the threshold.**
  - **Practice:** train until the training loss is zero.
  - **Model:** along one pattern the error is the signal still missing plus the noise let in,
    and the best share to learn is signal over signal plus noise (**proved**). Never
    stopping cost 2.44 times the best in the repository's run (**measured**, noise 0.2).
    Stopping while the noise clock reads at most `budget` fits at most that share of the
    noise (**proved**). With 40 labels and 60 features the best stopping step left 9% of the
    error of training to the end, and it came sooner with more noise: steps 23, 15, 9 and 3
    for noise variances 0.01, 0.0625, 0.25 and 1 (**measured**, 50 draws). The error at new
    inputs can turn twice (**proved** for one example with three clocks), so look once more
    well after the first rise.
    It must turn twice when three directions have clocks far enough apart and the late
    signal outweighs the noise fitted beside it (**proved**, a sufficient condition).
  - **Verdict:** limits.
  - **Read:** [when to stop training](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md), [spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md)
- [ ] **T5. Trust one stopping step only when the strong patterns carry the signal.**
  - **Practice:** one stopping step for the whole model.
  - **Model:** each pattern reaches its best share at its own step, so one step count is a
    compromise. Its cost is at most the signal not yet learned, plus the noise of the strong
    patterns, plus a small leak from the weak ones (**proved**).
  - **Verdict:** limits.
  - **Read:** [when to stop training](../../fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md), [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)

## Noisy labels and cleaning a data set

- [ ] **N1. Read a high peak as noise times an amplification, not as a broken model.**
  - **Practice:** the peak of double descent is a nuisance to avoid.
  - **Model:** expected test error is the clean error plus the noise variance times one
    number that the inputs fix, the amplification (**proved** for a fit linear in the
    labels). From one data set the height gives the noise variance only within a factor of
    about 30 (**measured**).
    For a readout on fixed features the amplification is `Σ 1 / ‖what is left of a
    feature‖²`, where what is left is the part of the feature that the other features cannot
    make on the training points (**proved**); the variance of the weights matched it within
    1.3% (**measured**, 20 000 draws).
    The height from one draw of the inputs says little about the next: over 200 draws the
    amplification at 20 features ran from 18 thousand (5th percentile) to `2 × 10¹⁶` (95th)
    (**measured**, waves `1/k`, 20 points).
  - **Verdict:** new.
  - **Read:** [noise on the double descent curve](../../connection-to-double-descent/noise-on-double-descent/README.md), [Double descent](../../connection-to-double-descent/double-descent/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **N2. Look for wrong labels with a small model and a large one, never one at the threshold.**
  - **Practice:** flag the examples with the largest loss.
  - **Model:** the models on either side of the peak point at suspicious labels. The one at
    the threshold fits everything and points at nothing. **Measured.**
  - **Verdict:** limits. The loss is a useful flag only away from the threshold.
  - **Read:** [denoising a data set with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
- [ ] **N3. Recheck a flagged label. Do not delete the point.**
  - **Practice:** drop the high-loss examples.
  - **Model:** a wrong label and a correct label on a sharp part of the curve give the same
    training labels, so no score of the training labels can tell them apart (**proved**). A
    held-out label near the point, a second label of the same input, or an assumed slope
    limit can. The nearest held-out label called a wrong label right in 94% of the data sets
    and a hard sample in 73%, and five nearest labels did worse than one (**measured**, one
    seed). Rechecking 2 flagged labels cut the median test error from 0.113 to 0.074;
    rechecking 2 random ones gave 0.105 (**measured**).
  - **Verdict:** disagrees with deleting.
  - **Read:** [denoising a data set with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
- [ ] **N4. Judge a sample by where its pull lands.**
  - **Practice:** influence scores.
  - **Model:** adding a sample helps the other labelled points exactly when more than half
    of the move it causes lands on what was missing there. A wrong label where nothing was
    missing only harms. **Proved.** With a large model a wrong label counted as harmful in 96%
    of the data sets and a correct sample on a sharp part in 19%. The model at the threshold
    counted nearly every sample as harmful, so do not measure harm with it. **Measured**, one seed.
    With the correct sample exactly at the tip of a bump of width 0.01, the large model
    counted it harmful in 76% of 300 data sets (the prediction of at least 80% **failed**;
    one seed): harm flags real sharp features, not only wrong labels.
  - **Verdict:** sharpens.
  - **Read:** [denoising a data set with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
- [ ] **N5. Do not expect distillation to clean the labels.**
  - **Practice:** a distilled student is sometimes said to denoise its teacher.
  - **Model:** a student is as clean as its teacher, not cleaner, apart from what it is too
    small to copy. That part was small: test error 0.066 for a small student taught at fresh
    inputs, 0.069 for its teacher, 0.092 for the small model trained on the noisy labels.
    Taught at the training inputs, the student is the small model. **Measured**, one model.
  - **Verdict:** limits.
  - **Read:** [denoising a data set with double descent](../../connection-to-double-descent/denoising-with-double-descent/README.md)
- [ ] **N6. Group the data by input before you blame the model for a loss that will not reach zero.**
  - **Practice:** a training loss that stalls above zero means the model is too small or the
    learning rate is wrong.
  - **Model:** when one input has two labels, the squared loss of every model is its loss
    against the mean labels plus the spread of the labels inside the inputs, and no model of
    any size gets under the spread. With cross-entropy the best answer is the share of each
    label, and one yes with one no costs at least `2 log 2`. **Proved.** A network with 4 353
    weights stopped at 0.50000000 on 13 points with one contradicting pair. With one sample
    in a step its answer there kept moving, and halving the learning rate cut the movement by
    a third and did not remove it. **Measured**, one seed.
    A contradicted score that keeps swinging can be the step size and not the data: at rate
    0.01 the rate times the sharpness rose to 2 and the score swung by 0.59, at rate 0.005
    by 0.007 on the floor (one seed, **measured**).
  - **Verdict:** limits. Compute the spread first; it is the floor.
  - **Read:** [two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
- [ ] **N7. Merge copies and near copies with different labels into their mean. Do not drop one, and do not count on a little weight decay.**
  - **Practice:** remove duplicates by keeping the first of each.
  - **Model:** exact copies are fitted as their means whether merged or not (**proved**), and
    put the peak of double descent at the number of different inputs (30 of 30 draws).
    Near copies are the harmful case: fitting both needs a slope of the difference of the
    labels over the gap (**proved**). With 60 features the test error was 13.9 and 1 430 for
    gaps of 0.003 and 0.0003 when they were kept, 0.446 merged, 0.456 with one dropped, and
    5.82 and 66 with weight decay 0.001. With 5 features dropping cost 0.062 against 0.033.
    To name the wrong label of a pair, use a count or a small model (right in 100% of 1 000
    planted pairs with 5 features, 49% with a model that fits everything). If most labels at
    an input are right, the absolute loss answers the majority label and the minority does
    not pull (**proved**). **Measured** on planted contradictions, one input dimension.
    In a later run a ridge of strength 10 gave a test error of 0.450 and 10 gradient steps
    0.452 and 0.451, against 0.453 for merging, with strength and step count chosen with
    hindsight on the test error (**measured**). All of these are only a little under the 0.52 of
    answering 0 everywhere (computed), so the match shows that they avoid the blow-up, not that
    they fit the curve. A network that gave up on a near copy after
    5 000 steps fitted both labels after 20 000: that was the optimiser not arriving, not
    weight decay (one seed, **measured**). Counting in how many flagged pairs each point
    sits named the wrong label in 992 of 1 000 planted pairs (**measured**).
  - **Verdict:** disagrees with keeping the first copy. A strong decay or early stop can match merging in avoiding the blow-up, if it can be
    tuned; none of them fitted the curve much better than answering 0.
  - **Read:** [two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
- [ ] **N8. When two answers to one question both look right, add the input that tells them apart (the source, the date, the units) before you merge them.**
  - **Practice:** condition a model on where a sample came from (a source tag, a date) when
    sources disagree.
  - **Model:** two labels at one input cannot both be fitted, and a swap of the two changes
    no model's loss, so the data set holds nothing that settles them. One more input that
    differs between the two points lets a model fit both, with a slope of the difference of
    the labels over the gap of that input (**proved**). So the new input should set the
    points well apart (a source written as 0 or 1, not a tiny offset, which makes a harmful
    near copy), and the model then needs it at use time. If the new input does not explain
    the disagreement, the model memorises the noise with it. On 40 inputs labelled by one source and 20 of them by a second, giving the
    network the source cut the error from 0.115 to 0.0016 when the second source followed
    another rule and from 0.127 to 0.0095 when it made random errors; a tag decided by a
    coin made it worse, 0.170 (**measured**, median of 10 draws, one network shape). With
    random errors the tagged model was still worse than the untagged one in 2 of the 10
    draws (2.4 and 2.6 times), so compare with and without the tag.
  - **Verdict:** agrees, and says how far apart the tag has to set the points.
  - **Read:** [two labels, one input](../../connection-to-double-descent/contradicting-labels/README.md)
- [ ] **N9. To find wrong labels, rank the training points by the residual of a fit with a small weight decay.**
  - **Practice:** look at the examples with the largest loss; confident learning; a
    held-out model for each fold.
  - **Model:** give a linear model one weak spare feature for each training point. It
    then fits every label, and the spare weight of a point is what the other features left
    of its label, over the height of the spare feature (**proved**). The squared length
    of such a fit is the ridge loss over the squared height (**proved**), so the shortest
    fit leaves the residual of ridge regression with that decay. With 13
    wrong labels among 128, the 13 largest residuals were the 13 wrong labels at decays
    from 0.001 to 0.1; at a decay of 10 the precision was 0.56, the same as ranking by the
    size of the label (**measured**, 200 draws, one seed; an easy case, errors 30 times the
    noise).
    The finder fails when the errors are near the size of the noise or when the model lacks
    a part of the target (**measured**, one seed).
  - **Verdict:** agrees with looking at the largest losses, and adds a condition: the
    model must be regularised little enough to fit the clean part. Then recheck the
    flagged labels (N3).
  - **Read:** [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)

## Reading results and comparing models

- [ ] **E1. Compare two learners by their kernels before their architectures.**
  - **Practice:** models of different designs end up alike.
  - **Model:** two models that are linear in their weights, with the same kernel on the
    training points, the same kernel from the test point to them, the same labels, learning
    rate and answers at the start, give the same answer at the test point after every step
    of plain gradient descent on the squared loss, whatever their weights (**proved**).
    Their outputs on the training points agree at every step for any loss whose error is
    read from the outputs (**proved**).
    Momentum, weight decay and a shared order of minibatches kept the equality to
    rounding, and Adam broke it (gap 1.04; **measured**, one seed). Kernels that nearly
    agree give fits that differ by at most a bound that grows as a kernel comes close to
    losing a direction (**proved**); just past the threshold a small gap between kernels
    was amplified 42 times (**measured**). For networks trained in every layer nothing is
    proved, and in one test the alignment of the last layers (CKA) did not predict how
    well the outputs of 14 small networks agreed (rank correlation 0.33 against a
    predicted 0.5; **measured**, one seed, the prediction failed).
    That rotated features give equal answers under momentum and weight decay is now
    **proved**; Adam parts them in one example.
    Do not read agreement of nearest neighbours in the kernel as agreement of outputs: a
    wave model and a ReLU model of equal rank shared 0.98 of their 10 nearest neighbours at
    the threshold, where their fitted curves were furthest apart (distance 261, against
    0.77 at 513 features; **measured**, 200 data sets, one seed).
  - **Verdict:** sharpens.
  - **Read:** [Same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel/README.md), [the same-kernel note](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md)
- [ ] **E2. Ensemble when the members disagree, and expect only the noise to fall.**
  - **Practice:** ensembles help.
  - **Model:** the gain of an average over its members is exactly their disagreement
    (**proved**). Averaging `k` samples divides the noise by `k` and leaves the bias and any
    noise the samples share.
    Measure the spread on validation data before buying members: the gain equals it
    (**proved**). Starting weights alone cut the test error 4%, resamples of a linear model 34%
    (**measured**, different model classes). If the members agree and are wrong, the error is
    bias and no number of them removes it (**proved**).
    With every share positive the blend strictly beats the average member as soon as two
    members differ (**proved**).
    The same holds for samples of one trained model at test time: averaging cuts only the
    noise, and in a small dropout network an exact checker picking the best of 64 had less
    than a sixth of the error of their average (**measured**, 3 seeds).
  - **Verdict:** sharpens.
  - **Read:** [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md), [averages](../../connection-to-ensembles-and-diffusion/averaging/README.md), [test-time compute](../../connection-to-transformers/test-time-compute/README.md)
- [ ] **E3. Line the units up before averaging the weights of two networks.**
  - **Practice:** weight averaging and model merging need alignment.
  - **Model:** a model linear in its weights has no hill between two fits. When two layers
    multiply, the hill between two fits is `fraction × (1 − fraction)` times the inner
    product of how the fits differ in each layer. A network with its hidden units shuffled
    is the same function, and halfway to a shuffled copy the output falls by a quarter of
    the squared distance; lined up, nothing is left. With two hidden units a fit and its
    mirror image are joined by an arc of fits, and with one they are not (all **proved**
    for the small models). On MNIST with one hidden layer, lining up left 8% to 13% of the
    hill, two runs from the same start had none, and averaging the outputs of two separate
    runs beat averaging their weights (**measured**, one seed). The prediction that the
    lined-up hill halves between the widths 32 and 512 **failed** (ratio 0.51). On the median of five pairs it did halve (0.43), and then rose
    again: 0.022 at width 256 and 0.053 at width 2 048, so do not count on width to remove
    the hill (**measured**; the prediction of a fall **failed**). For one hidden layer and
    one input, with an activation, the hill is at most the slope limit times the differences
    of the inner weights (**proved**), so matching units helps as far as it brings inner
    weights together; without an activation two hidden units are enough for a path of fits
    (**proved**). That aligned
    wide networks are always joined is open.
    Averaging outputs is never steeper than the steepest member, but averaging weights can
    be: two crossed fits of `a × b` blend to above the target (**proved**). Separately trained
    networks averaged in weights were 3 to 5 times worse (**measured**).
  - **Verdict:** agrees. Average weights only among runs that share a start, or after lining
    the units up; otherwise average the outputs.
  - **Read:** [The landscape](../../connection-to-the-shape-of-a-network/the-landscape/README.md), [mode connectivity](../../connection-to-the-shape-of-a-network/mode-connectivity/README.md), [averages](../../connection-to-ensembles-and-diffusion/averaging/README.md), [symmetries](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
- [ ] **E4. Treat a log-loss below the entropy of the data as a bug.**
  - **Practice:** a result that is too good is a leak.
  - **Model:** no model has an average log-loss below the entropy of the data. **Proved.**
    Count the model's bits as well as the labels'. A code length from blocks that double,
    each scored by a model trained on the blocks before, needs no held-out set and chose the
    best weight decay (**measured**, six settings, three seeds).
  - **Verdict:** agrees.
  - **Read:** [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [code length](../../connection-to-the-shape-of-a-network/code-length/README.md)
- [ ] **E5. Calibrate with a temperature after training.**
  - **Practice:** temperature scaling.
  - **Model:** dividing the scores by a temperature changes their slope by that factor and
    never changes their order (**proved**). Its use for calibration is **recollected**.
    On a linear toy one temperature fitted on held-out data took the test loss from 8.8 to
    0.60, and on digits it cut it by 36% (**measured**). It changes no certificate of
    robustness (**proved**), so it is no defence against attacks.
  - **Verdict:** agrees.
  - **Read:** [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md), [how steep a network can be](../../connection-to-the-shape-of-a-network/network-slope/README.md), [cross-entropy](../../fundamentals-classification/cross-entropy/README.md)
- [ ] **E6. Divide a moving average of the weights by the share it holds.**
  - **Practice:** an exponential moving average of the weights, evaluated beside the last ones.
  - **Model:** started at zero, the shares of the past weights add to `1 − decay ^ steps`,
    not to one (**proved**), so divide by that. Started at the initial weights it still holds
    `decay ^ steps` of them (**argued**): 13 times worse with decay 0.9999 over 3 000 steps,
    and a sound window was 16% better than the last weights (**measured**, one task; the
    prediction of at least 20% **failed**).
  - **Verdict:** agrees.
  - **Read:** [averages](../../connection-to-ensembles-and-diffusion/averaging/README.md)

## Fine-tuning, pruning and distillation

- [ ] **F1. Fine-tune gently.**
  - **Practice:** a small learning rate and few steps, or the model forgets.
  - **Model:** a step on a new task changes the old answers only through the kernel between
    the two tasks. The amount forgotten is at most the size of the old task's features times
    the distance to the nearest fit of the new task. With separate features nothing is
    forgotten. **Proved.**
    For a readout, a move of one weight by `move` adds `(strength + decay) × move²` to the
    old loss (**proved**). On a small network (MNIST digits 0 to 4, then 5 to 9, one
    seed) the forgetting followed the distance the weights moved (rank correlation 0.99),
    the bound of the linear model was respected in all 28 runs and used up to 0.58 of
    (a prediction that it would stay under half failed), and one step changed the old
    errors by the push through the kernel between the tasks to within 0.07%
    (**measured**). Steps that are first projected off the old features change no old
    output, for any new task and any number of steps (**proved**; the idea of orthogonal
    gradient descent). A smaller learning rate alone was not gentler: at an equal loss on
    the new task the forgetting was the same (ratio 1.0006; **measured**).
    While `learning_rate × ‖features‖² ≤ 1` and a fit exists, gradient descent on a linear
    model never moves the weights farther than the travel, at any step (**proved**).
  - **Verdict:** sharpens. What counts is how far the weights move and how alike the model
    treats the old and new inputs, not the size of each step.
  - **Read:** [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **F2. To see what later training can disturb least, sort by strength.**
  - **Practice:** none common.
  - **Model:** a weight change of length `d` moves the output along a pattern of strength `s`
    by at most `√s × d`, and at a point `i` by at most `√K[i, i] × d` (**proved**). So the
    patterns slowest to learn are the hardest to disturb. As the model grows the set of the
    steadiest points settles when their limits differ (ReLU features) and never settles when
    they tie (random-phase waves) (**proved** and **measured**).
    It is a ceiling and not a forecast: `√K[i, i]` did not order the damage of magnitude
    pruning (rank correlation 0.13, 200 seeds; the prediction of more than 0.3 **failed**).
    The influence of a point's own label on a ridge fit is at most
    `K[i, i] / (K[i, i] + penalty)`, so a small `K[i, i]` caps what a wrong label there can do
    to its own answer (**proved**).
  - **Verdict:** new.
  - **Read:** [stubbornness and steadfastness](../../connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md), [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md)
- [ ] **F9. To keep an old task: replay it, penalise moves by its curvature, or project the steps.**
  - **Practice:** rehearsal, elastic weight consolidation, orthogonal gradient descent; wide
    networks are said to forget less.
  - **Model:** a replay step adds the old task's own pull to the forgetting term. A penalty
    by the curvature of the old loss at its best weights is replay without the data. A move
    the old features cannot see forgets nothing, at the price of a longer trip. Fitting one
    new input changes an old output by `(old · new) / ‖new‖²` times the correction, and no
    shorter move fits. All **proved** for a model that is linear in its weights. A wider
    random ReLU layer leaves that ratio where it is (0.32 for inputs at a right angle), and
    more independent directions in the inputs lower it as `1 / √dimension` (**measured**).
    On MNIST then permuted MNIST the three remedies left 0.41, 0.36 and 0.23 of the plain
    forgetting, and a penalty with `learning_rate × strength × largest importance` above 2
    diverged (**measured**, one seed; the network forgot under the 5 points the
    prediction needed). On a harder second task the three left 0.09, 0.10 and 0.16 of the
    plain forgetting (**measured**, five seeds). The penalty figure, 0.10, is at strength 100,
    the smallest tried: 1 000 and 10 000 diverged in all five seeds. The diagonal penalty sees only part of the
    curvature: along the move of plain training the full curvature was 9.9 and 17.7 times
    the diagonal one (five seeds), so tune its strength. Width cut forgetting through the
    kernel at the start of the new task, and little on the harder pair (share 0.79 at width
    2 048; **measured**).
  - **Verdict:** agrees, and adds a stability condition for the penalty: keep
    `learning_rate × strength × largest importance` under 2.
  - **Read:** [pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md), [the largest step](../../connection-to-how-training-works/the-largest-step/README.md)
- [ ] **F3. Prune the weights that carry no strength in the directions the labels use.**
  - **Practice:** most weights can be pruned (lottery tickets).
  - **Model:** pruning subtracts a kernel, which makes training slower and, for tight
    features, the fit farther.
    It costs nothing along a direction where the dropped weights had no strength. Deleting
    a weight costs `0.5 × strength × weight²`, and a ticket is free exactly when every
    deleted weight is zero or has no strength. **Proved**, for a model that is linear in
    its weights. On MNIST a ticket found by cutting the smallest weights in rounds matched
    the dense network down to 3.5% of the hidden weights (**measured**, one seed).
    For a readout with weight decay, cutting one direction costs
    `strength² × target² / (strength + decay)`, which is at most `strength × target²`
    (**proved**). The price `0.5 × strength × weight²` ranks single weights, and for features that do not
    overlap the set of the cheapest weights is the cheapest set of its size (**proved**).
    With overlapping features (cosine 0.5) that ranking missed the cheapest
    set in 66 of 200 models (**measured**, one seed).
    At a fit with weight decay, deleting one weight raises the training loss by its square
    times what one unit of it costs; for one trained wave that is amplitude² × (sum of its
    squared values on the data + decay) (**proved**).
    With the other weights retrained, deleting one weight of a quadratic loss costs
    `weight² / (2 × (H⁻¹)_qq)`, never more than deleting it alone (**proved**).
  - **Verdict:** limits. Pruning has a cost in general; a winning ticket is where the cost is
    zero. When features overlap, price a set of weights together, not one by one.
  - **Read:** [Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md), [lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md), [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md), [the kernel](../../why-networks-obey-it/the-kernel/README.md)
- [ ] **F7. Rank weights for pruning by cost, and never by size across units of different scale.**
  - **Practice:** cut the weights of the smallest size, one ranking for the whole network.
  - **Model:** the smallest weight is the cheapest only when the strengths are equal; a
    weight of 0.2 with strength 100 costs four times a weight of 1 with strength 1
    (**proved**). Multiplying the incoming weights of a unit by a number and dividing its
    outgoing weights by it changes no output and any size (**proved** for the smallest
    network with two layers). After such a rescaling of a trained network, cutting the 80%
    smallest weights left 71% accuracy in place of 95.5% (**measured**, one seed). With the Fisher diagonal as the strength, the cost order beat the size order in one
    run when 60% or more was cut at once. With the exact Hessian diagonal and five seeds it
    was lower only when 90% was cut (5 of 5 seeds; 2 of 5 at 50%, 1 of 5 at 80%), and up to
    80% size was level or better (**measured**; two failed predictions).
  - **Verdict:** limits. Normalise each unit first (ranking within a layer is not enough:
    a rescaling of single units reorders one layer too); do not expect the cost order to help unless almost everything
    is cut at once.
  - **Read:** [lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)
- [ ] **F8. Prune in rounds and retrain between them; keep the starting weights if you rewind.**
  - **Practice:** iterative magnitude pruning with rewinding.
  - **Model:** with orthogonal features retraining wins nothing back, and with two weights
    that share a job it wins back nearly everything, so the cost of each weight alone
    overstates the loss when weights are redundant (**proved**). In a model that is linear
    in its weights a ticket does as well from any start (**proved**; **measured** on a
    random-features model, within 0.02 points). In a trained network the same mask from
    new random weights was 0.8 points worse at 3.5% of the weights left and 2.7 points
    worse at 1.2% (**measured**, one seed). A weight that is small because training stopped
    early is not cheap (**proved**): train to the end before ranking by size.
    What carries a rewound ticket is the signs of its start: the same signs with new sizes
    did about as well, new signs did not, and with the hidden layers frozen the ticket lost
    22 points (**measured**, three seeds). Why a sign matters is **open**.
  - **Verdict:** agrees, and says where the start matters.
  - **Read:** [lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md)
- [ ] **F4. Distil from soft labels.**
  - **Practice:** train a student on the teacher's probabilities.
  - **Model:** against a teacher's soft label the teacher's own score is a best score, so the
    target is finite. A hard label has none. **Proved.**
  - **Verdict:** agrees.
  - **Read:** [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md), [Classification](../../fundamentals-classification/classification/README.md)
- [ ] **F5. Distil many steps into one only when each step shrinks distances.**
  - **Practice:** distil a slow multi-step procedure into a fast model.
  - **Model:** the slope limits of the steps multiply. If each step has slope limit `L` below
    one, the error of the distilled step used many times is at most `ε / (1 − L)`. If `L` is
    above one, the curve to learn is `L^k` times as steep and turns more each round, and a
    student of fixed size runs out. **Proved.**
  - **Verdict:** limits.
  - **Read:** [amplification and distillation](../../connection-to-double-descent/amplification/README.md)
- [ ] **F6. Bound the effect of rounding the weights before you quantise.**
  - **Practice:** quantisation costs a little accuracy.
  - **Model:** rounding the weights by `Δ` moves each output by at most the length of `Δ`
    times the size of the features. **Proved.**
    For a readout, moving one weight by `move` costs `(strength + decay) × move²`
    (**proved**), so rounding to a grid of step `q` costs at most
    `(strength + decay) × q² / 4` for each weight.
    Outputs move with the size of the features, but the slope, so the behaviour between data
    points, also moves with the stretch of the lift (**proved** bounds, **measured** contrast):
    check both.
  - **Verdict:** sharpens.
  - **Read:** [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md), [rules for the step](../../fundamentals-adam-adamw-and-clipping/step-rules/README.md), [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
- [ ] **F10. For a linear probe on frozen features, read the learning rate and the decay off the strengths of the features.**
  - **Practice:** train one linear layer on top of a frozen network, with the learning rate
    and the weight decay found by a sweep.
  - **Model:** with only the last layer trained, the loss is one parabola for each direction
    of the features. The gap of a direction is multiplied by
    `1 − 2 × learning_rate × (strength + decay)` at every step, so the probe converges
    exactly when `learning_rate × 2 × (largest strength + decay)` is under 2, and strong
    directions are learned first. A decay of `floor` caps the noise a direction lets into
    its weight at `noise / (2 × √floor)`, and shrinks a direction to
    `strength / (strength + floor)` of its target. One weak spare feature for each
    training point, of squared height `floor`, gives the same weights as that decay with a
    training error of zero. **Proved.** With 40 training places the median test error
    peaked at 40 features, and at 256 features it was still 6 to 60 times the error at 5
    features. With the spare features the best floor gave an error of 0.074 against 10.8
    at a floor of 1e-6 (**measured**, 200 draws, one seed).
    When the features are orthonormal over all the inputs, the error on inputs never seen
    is `Σ (height × weight error)²` (**proved**), so it can be read from the weights, and an
    error in a weak feature costs less.
  - **Verdict:** sharpens. The sweep has a formula for its upper end, and whitening the
    features (equal strengths) removes the slow directions. Keep the number of features
    away from the number of training points, or use a decay.
  - **Read:** [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)

- [ ] **F11. Choose the rank of a LoRA adapter from the rank of the change the task needs.**
  - **Practice:** a rank of 8 or 16 by habit, raised when the adapter underfits.
  - **Model:** an adapter `up @ down` of rank `r` changes a weight matrix by a matrix of rank at
    most `r`, so a change of higher rank is out of reach whatever the training (**proved**).
    Fine-tune fully for a short while, count the directions that hold most of the squared change
    of each adapted matrix, and take a rank of at least that. What a lower rank leaves is the
    part of the change beyond it (**recollected**: the best approximation of a given rank).
    After training, look at the rank the adapter uses: one of rank 16 on a change of rank 8
    used 8, so its rank was not what limited it (**measured**); one that uses all of its rank
    may need more (**argued**). Do not judge a rank by how close the weights come: through a
    nonlinearity a trained adapter was up to 6 times farther in the weights than the best change
    of its rank, and still better on the outputs (**measured**, one network; the prediction
    that it would stay within 1.5 times that floor **failed**).
    In a trial with a LoRA adapter of rank 1 on a turned MNIST task, raising the rank to 32,
    the measured rank of the change, took the test error from 14.6 to 18.7 percent to 5.0 to
    7.4 percent (three seeds, **measured**). The measured needed rank is generous: the
    trained adapter used 10 or 11 directions (**argued**).
  - **Verdict:** sharpens.
  - **Read:** [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md), [the trials](../fixing-a-repository/README.md)

## Running the experiment honestly

These come from the mistakes this project made and found.

- [ ] **H1. Write the prediction and the stop rule before the run, and report a failed one as failed.**
  - **Practice:** preregistration, rarely done.
  - **Model:** the first scripts of this project printed conclusions that were written
    before the data. Predictions written first have failed here and are reported on their
    pages.
  - **Verdict:** agrees.
  - **Read:** [the experiment log](../../details-folds/EXPERIMENT_LOG/README.md), [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md)
- [ ] **H2. Check that a metric measures what its name says.**
  - **Practice:** sanity-check the metric.
  - **Model:** the project's first "distance" was a count of active neurons, and its power
    law was the fading of the signal through the layers. **Measured**, in the audit.
  - **Verdict:** agrees.
  - **Read:** [the resolution](../../details-folds/RESOLUTION/README.md)
- [ ] **H3. Size the sampling grid for the steepest curve, and report the vertical error beside any distance.**
  - **Practice:** none common.
  - **Model:** a fixed grid overestimates the distance to a steep curve; a plateau in the
    first results was that artifact. The loss sees only the vertical error (**proved**).
  - **Verdict:** new.
  - **Read:** [the experiment log](../../details-folds/EXPERIMENT_LOG/README.md), [Two distances](../../the-squiggly-line-theorem/two-distances/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md)
- [ ] **H4. Check a recollected name or number against its source.**
  - **Practice:** cite from memory.
  - **Model:** the check of the long-context names against their papers found corrections.
  - **Verdict:** agrees.
  - **Read:** [the recollected names checked](../../connection-to-transformers/long-context-sources/README.md), [the literature survey](../../what-is-not-here/literature-survey/README.md)
- [ ] **H5. Say what kind of connection a claim is.**
  - **Practice:** "X is really Y".
  - **Model:** of 57 pages that connect an idea to the squiggly line, 32 have a statement
    with one of its measures in it and 18 share only the tools. A slope limit is a general
    tool, so it connects to almost anything.
  - **Verdict:** new.
  - **Read:** [an audit of the connections](../../what-is-not-here/an-audit-of-the-connections/README.md)
- [ ] **H6. After every part is checked, measure the whole model on something no check names.**
  - **Practice:** unit tests pass and the end-to-end run is still wrong.
  - **Model:** a model on a clock had every one of its claims proved, and could not tell a
    place from its mirror place: no theorem was false, and none said that the features of
    two training points differ. The first run found it. The features of 40 training points
    had fewer than 40 different rows in 196 of 200 draws, and the peak of the test error
    sat at 37 (**measured**, one seed). One measurement of the whole (here the rank of the
    features on the training set) found what 28 proofs of the parts did not.
  - **Verdict:** agrees. Before training, count the different rows of the features of the
    training set.
  - **Read:** [a tent stack on a clock](../../why-networks-obey-it/a-tent-stack-on-a-clock/README.md)
