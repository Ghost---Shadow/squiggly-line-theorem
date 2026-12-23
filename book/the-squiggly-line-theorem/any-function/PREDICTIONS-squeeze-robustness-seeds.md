# Predictions: robustness after training against the squeeze, more networks, data sets and seeds

Written on 23 December 2026, before the run; not edited afterwards. Notebook:
[`squeeze_robustness_seeds.ipynb`](squeeze_robustness_seeds.ipynb). CPU only.

The run P3 of [`PREDICTIONS-squeeze-training.md`](PREDICTIONS-squeeze-training.md) had one network, one data set and one seed, and found
median smallest moves of 0.504, 0.519 and 0.552 at the squeezes 1, 4 and 16. Here the same procedure is
repeated over two data sets (two moons with noise 0.1, two circles with noise 0.05 and factor 0.5, 400
training and 400 test points, standardised), three networks (tanh with two hidden layers of 64, ReLU with
two hidden layers of 64, tanh with three hidden layers of 64) and three seeds of the weights (0, 1, 2). Adam
at 0.001, full batch, 3 000 steps, squeezes 1, 4 and 16. The smallest move of a correctly classified test
point (the first 200) that changes the class, along 64 directions in steps of 0.002 up to 1; the median.
The ratio of a cell is its median at squeeze `s` over its median at squeeze 1. There are 18 cells.

- **Q1.** The ratio at squeeze 16 is at least 0.75 in at least 14 of the 18 cells.
- **Q2.** The ratio at squeeze 4 is at least 0.75 in at least 14 of the 18 cells.
- **Q3.** Test accuracy is at least 0.95 in all 54 trained networks.

A failed prediction is reported as failed with its number.
