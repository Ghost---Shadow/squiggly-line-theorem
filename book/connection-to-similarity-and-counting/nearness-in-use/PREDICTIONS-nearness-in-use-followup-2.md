# Second follow-up prediction, written before its run

H11 passed, but its start was already spread out (mean squared distance between pairs 2.04), so it
could not show that the loss pushes anything apart. This adds the missing test. H11 keeps its verdict.

- **H11b.** The same 64 pairs and the same steps, but all 128 vectors start crowded round one pole
  (the pole plus 0.1 times a standard normal in each coordinate, scaled to length one). The mean
  squared distance between pairs starts below 0.1 and ends between 1.6 and 2.4.
- **Control.** The same crowded start with the pushing removed (the loss is only the squared distance
  within each pair): the mean squared distance between pairs stays below 0.1.
