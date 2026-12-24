# Predictions: the two bounds of `spectral_bias` outside its model

Written on 24 Dec 2026, before the run. CPU. Notebook: `outside_the_model.ipynb`.

Data: 16 evenly spaced inputs on [-1, 1], labels `sin(3x) + 0.5 sin(7x)`. A point of the run is "inside the
band" when the share of the start error left along an eigen-direction of the starting kernel is between
`1 - t × rate` and `exp(-t × rate)`, with a slack of 1e-9. The three strongest directions, 200 steps,
`rate` of the strongest direction 0.2. Five seeds where there is randomness.

- O1, full batch, linear model (control): every point inside the band.
- O2, mini-batches of one point, linear model (random features, 8 frequencies of sine and cosine), the step
  size times the number of points over the batch size kept equal in the mean: fewer than 90% of points inside.
- O3, a two-layer tanh network (64 units), its tangent kernel's eigen-directions at the start: fewer than 90%
  of points inside, for at least one of the initial weight scales 0.3, 1 and 3.

A prediction fails if its number is not as written.

## After the first run

The first run failed O1 (48% inside) because of a fault in the measurement: two of the three strongest
directions carried none of the start error, so their "share" was rounding noise divided by rounding noise. The
directions are now the three strongest that carry more than 0.1% of the length of the start error. No threshold
changed. The numbers on the page are from the second run.
