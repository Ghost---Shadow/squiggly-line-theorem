# Predictions: a ReLU layer with both layers trained (R5)

Written on 23 Dec 2026, before the run. Notebook: `relu_both_layers.ipynb`. One seed.

## The model, in plain English

One hidden layer: the output is the sum over the units of `output weight × max(0, input weight × x + bias)`.
All three numbers of a unit are trained. The width is the number of units, and the parameter count is
three times the width. The start is input weights and biases standard normal and output weights zero.

What the kernel at the start says about the rank (**argued**). With zero output weights, the start kernel
is that of the fixed layer. Once the output weights are not zero, a unit adds two directions at the
training points at most: "1" and "x" on the points where it is on. So the linearised network has rank at
most `min(20, 2 × width)` on 20 points, and by the same count a layer narrower than 10 units is not
expected to fit 20 noisy labels.

## The run

20 training points uniform on [-1, 1], target `0.8 sin(1.5 π x)`, label noise of standard deviation 0.2
(the data of the page). Widths 2, 3, 4, 6, 8, 10, 12, 16, 20, 24, 32, 48, 64, 128, 256. 50 data sets.
Full-batch Adam, learning rate 0.01, 20 000 steps, squared error. CPU.

- "Fits" means a training root mean square error below 0.02, a tenth of the noise.
- `m_fit`: per data set the smallest width that fits, then the median over data sets.
- `m_peak`: the width with the largest median test error.

## Predictions and stop rules

1. **The peak is near the first width that fits.** `0.5 ≤ m_peak / m_fit ≤ 2`. Outside that range the
   prediction failed, and the page says so.
2. **There is a second descent.** The median test error at width 256 is at most half of the value at
   `m_peak`. Otherwise failed.

## Follow-up, written after the first run and before the second

The first run failed prediction 1 in a way that did not test the claim: full-batch Adam reached the fit
level on 2 of the 50 data sets only, so there was no width at which the networks "first fit". The second
run keeps the data, the widths, the start, the fit level and both predictions with their stop rules, and
changes only the optimiser: Levenberg-Marquardt (damped Gauss-Newton), 3000 iterations per data set, a
step accepted only when the training error falls. CPU, one seed.
