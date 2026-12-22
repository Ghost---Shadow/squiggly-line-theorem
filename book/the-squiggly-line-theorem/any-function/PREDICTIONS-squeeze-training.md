# Predictions for a squeezed model in training, written before the run

Written on 22 Dec 2026, before `squeeze_training.ipynb` existed. Not edited after the run.

The page [The theorem for any function](README.md) had four open rows: learns faster, double
descent, robustness and spectral bias. Two Lean files answer what can be proved:
[`SqueezeRobustness.lean`](SqueezeRobustness.lean) and [`SqueezeTraining.lean`](SqueezeTraining.lean).
This file says what the notebook checks and what it is expected to find.

Words used below. The **squeezed model** is `squeezed(x) = model(squeeze * x)`. The **Fourier
series** with `K` frequencies and amplitudes `a_k` has the features `a_k * cos(k * x)` and
`a_k * sin(k * x)` for `k = 1 .. K`, and `2K` weights. A **gradient step** is the one of the
Lean files: `weights + learning_rate * features.T @ (labels - features @ weights)` (the loss is
half the sum of the squared misses, not the mean). One seed unless a line says otherwise.

## Checks of proved statements (a failure means a bug in the code or in the proof)

**C1, the smallest move is divided by the squeeze**
(`squeezing_divides_the_smallest_move_to_a_label_by_the_factor`,
`smallest_move_to_a_label_of_a_squeezed_model_is_between_two_bounds_divided_by_the_factor`).
The model is the sum of four sines of `squeeze.ipynb`. For 5 inputs, 3 labels inside the range
of the model and the squeezes 1, 2, 4, 8, 16: the distance from the input to the nearest input
where the squeezed model gives the label, found by a root search and not by the formula, times
the squeeze, equals the same distance for the model itself at `squeeze * input`.
Fails if the largest gap is above 1e-6. It also checks the lower bound: the distance is at
least `|label − squeezed(input)| / (squeeze × slope limit)`, with the slope limit measured on
a fine grid. Fails if any distance is below the bound by more than 1e-9.

**C2, same path, same answers**
(`a_training_rule_that_reads_only_the_outputs_on_the_data_takes_the_same_path`). A network
that is not linear in its weights: 1 input, two hidden layers of 32 tanh units, 1 output,
double precision, 40 training points on `[-1, 1]` with labels `sin(5x)`. Train (a) the
squeezed network `net(3 * x)` on the inputs and (b) a copy with the same starting weights on
the inputs times 3, for 300 steps, once with full-batch gradient descent (rate 0.05, mean
squared error) and once with Adam (rate 0.01). Fails if any weight differs by more than 1e-10
after training, or if the answer of (a) at 200 new inputs differs from the answer of (b) at
3 times those inputs by more than 1e-10.

**C3, a collision by hand** (`a_squeezed_wave_cannot_fit_two_points_that_the_wave_fits`).
Data: the label 1 at the input 0 and the label −1 at the input `π/2`. The wave
`w1 * cos(x) + w2 * sin(x)` fits both (least squares loss below 1e-20). Squeezed by 4, the
least squares loss (sum of squared misses) is 2. Fails if it differs from 2 by more than 1e-9.

**C4, on whole numbers the squeeze is known only up to the period**
(`on_whole_number_inputs_a_squeeze_and_the_squeeze_plus_the_period_give_the_same_outputs`).
A model with period `2π` (a sum of sines of whole-number frequencies with random phases),
squeezed by 0.37 and by `0.37 + 2π`, at the whole numbers −50 to 50. Fails if two outputs
differ by more than 1e-9.

**C5, how many inputs a squeezed model tells apart on an even grid**
(`on_an_even_grid_a_whole_number_squeeze_makes_two_points_collide`). 48 evenly spaced inputs
over one period and the same periodic model. For every whole squeeze from 1 to 48 the number
of different outputs (rounded to 1e-9) is `48 / gcd(squeeze, 48)`. Fails if any count differs.

**C6, the clock of each frequency**
(`squeezed_fourier_series_learns_the_multiplied_frequency_on_the_clock_of_the_frequency`,
`squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide`,
`with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square`).
64 evenly spaced inputs over one period, the Fourier series with `K = 4` and `a_k = 1/k`,
squeezed by 3. Random labels, random starting weights, 25 gradient steps at rate 0.02. For the
sampled wave `cos(f * x − 0.3)` of each frequency `f = 1 .. 12`, the error along it (the dot
product of the wave with `labels − outputs`) after training, over the same before training, is
`(1 − 0.02 × 32 × a_k²)^25` when `f = 3k`, and is 1 when 3 does not divide `f`.
Fails if any ratio is off by more than 1e-9. Also: the kernel matrix of the series with
`K = 12`, not squeezed, stretches the wave of frequency 12 by `32 / 144`, and the kernel
matrix of the series with `K = 4` squeezed by 3 stretches it by `32 / 16`, which is 9 times
more. Fails if either is off by more than 1e-9.

**C7, the floor of a squeezed model with collisions is the spread of the labels inside them**
(`a_squeeze_that_makes_two_inputs_collide_costs_at_least_half_the_squared_gap_of_their_labels`,
and Theorem 1 of the page "Two labels, one input"). The data of P2 below at squeeze 12, and the
series with `K = 24`. The sum of squared misses of the least squares fit equals the sum, over
the groups of inputs that collide, of the squared distances of the labels from the mean label
of their group. Fails if the two differ by more than 1e-8.

## Hypotheses (these can fail; a failure is reported as failed)

**P1, learns faster, and when it does not.** 256 inputs drawn uniformly from `[0, 2π)`, the
target `sin(12x + 0.7)`, no noise. The Fourier series with `K = 8` and `a_k = 1/k`, squeezed
by 1, 2, 3, 4, 5, 6, 7 and 12. Weights start at zero. Gradient steps at a rate of 0.1 over the
largest eigenvalue of the kernel matrix of that model. Count the steps until the mean squared
miss is under 1% of what it was at the start, up to 200 000 steps.

- **P1a.** For the squeezes 1, 5 and 7, where 12 is not the squeeze times a frequency of the
  series, the count is never reached, and the least squares floor is above 10% of the start.
  Fails if any of the three reaches 1%.
- **P1b.** For the squeezes 2, 3, 4, 6 and 12 it is reached, and the steps fall as the squeeze
  grows, like the square of `12 / squeeze`: the steps at squeeze 3 are between 8 and 32 times
  the steps at squeeze 12 (the clock of C6 says 16). Fails if one does not reach 1%, if the
  steps do not fall from each of these squeezes to the next, or if the ratio is outside 8 to 32.
- **P1c.** The series with `K = 12`, not squeezed, has the frequency 12 at the amplitude
  `1/12`. It reaches 1%, and needs between 72 and 288 times the steps of the series with
  `K = 8` squeezed by 12 (the clock says 144). Fails outside that range.

**P2, the wall of double descent is at the number of inputs the squeezed model tells apart.**
24 inputs drawn without repeats from the 240 evenly spaced points of `[0, 2π)`, labels
`sin(x)` plus noise of standard deviation 0.3. The Fourier series with all amplitudes 1 and
`K = 1 .. 24` (2 to 48 weights), squeezed by 1, 4, 8 and 12, fitted by least squares with the
shortest weights. Test error: the mean squared miss against `sin(x)` at 500 evenly spaced
inputs that are not on the grid, the median over 200 draws of the noise. `D` is the number of
different values of `squeeze × index mod 240` among the 24 drawn indices: the number of inputs
the squeezed model tells apart. 20 draws of the inputs.

- **P2a.** The weight count with the largest test error is within 2 of `D`. Holds if that is
  so in at least 16 of the 20 draws, for each of the four squeezes. (At squeeze 1, `D` is 24,
  the number of points: the control.)
- **P2b.** With 16 weights fixed, the squeeze with the largest test error is the one whose `D`
  is nearest to 16. Holds if that is so in at least 14 of the 20 draws (a tie in the distance
  to 16 counts for either).

**P3, training gives back part of the robustness that the squeeze took.** Two classes, the two
moons of scikit-learn (400 points, noise 0.1, standardised). A network with 2 inputs, two
hidden layers of 64 tanh units and 1 output, read at `squeeze × input`, for the squeezes 1, 4
and 16, each from the same starting weights. Adam, rate 0.001, full batch, 3 000 steps. The
smallest move of a test point that changes the class is searched along 64 directions in steps
of 0.002 up to 1, and the median is taken over the 200 test points that are classified
correctly. Lengths are in the units of the data, not of the stretched data.

- **Check, before training:** the median at squeeze 4 and at squeeze 16 is found from the same
  weights as at squeeze 1. The theorem says the move of the squeezed network at an input is
  the move of the network at `squeeze × input`, divided by the squeeze. This is checked point
  by point (search step divided by the squeeze), to 1e-9.
- **P3a.** After training, the median at squeeze 16 is at least a quarter of the median at
  squeeze 1 (for the same weights the theorem's factor would be a sixteenth), and at most 1.1
  times it. Fails outside 0.25 to 1.1.
- **P3b.** The same for squeeze 4, with the range 0.4 to 1.1.

**P4, how squiggly a network with random weights is** (the item of "What is not shown").
Networks with 1 input, hidden layers of 64 units and 1 output, weights drawn from a bell of
variance `scale² / fan-in`, biases of standard deviation 0.05, read on 4 001 inputs of
`[-1, 1]`. Count how often the output crosses its own median. 20 networks for each setting,
the median count. Depths 1, 2, 4, 8, 16.

- **P4a.** tanh with scale 3 (the chaotic side of Poole et al. 2016, **recollected**): the
  count at depth 8 is at least 4 times the count at depth 2.
- **P4b.** tanh with scale 0.8 (the ordered side): the count at depth 8 is at most twice the
  count at depth 2, plus 2.
- **P4c.** ReLU with scale `√2` (He initialisation; Hanin and Rolnick 2019, **recollected**,
  say the pieces do not multiply with depth at the start): the count at depth 8 is under 4
  times the count at depth 2.

Each of the three fails if its inequality does not hold. The largest gap between two crossings,
which is the reach for the median label, is reported next to every count.
