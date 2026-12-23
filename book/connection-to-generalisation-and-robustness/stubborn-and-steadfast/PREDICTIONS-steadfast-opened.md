# Predictions: steadfastness, opened up

Written on 23 Dec 2026, before the run of `steadfast_opened.ipynb`. Not changed afterwards. Numpy on the CPU.

**Features that move.** A network `(1/sqrt(m)) sum a_k relu(w_k x + b_k)`, `a, w, b` standard normal and
uniform `b` on [-1, 1], 12 inputs evenly spread on [-0.9, 1], labels `sin(1.5 pi x)` plus noise 0.2, trained by
full batch gradient descent until the training loss has fallen a hundredfold or 20000 steps. `K[i, i]` is the
squared length of the gradient of the output at point `i`. 20 seeds per width; the median over seeds.

- **T1.** At width 1000 the rank correlation between `K[i, i]` before and after training is above 0.9.
- **T2.** At width 10 it is lower than at width 1000.

**Pruning.** 200 random ReLU features, 12 points, the shortest fit of the labels. The share `q` of the
weights of smallest size is set to zero, `q` = 0.1 and 0.5. 200 seeds.

- **U1 (check of a proved bound).** The change of the output at every point is at most `sqrt(K[i, i])` times
  the length of the removed weights.
- **U2.** The median over seeds of the rank correlation, across points, between `sqrt(K[i, i])` and the size of
  the change of the output is above 0.3 at both shares.

**The chance that the set stays, independent points.** For `n` pairs of standard normal numbers with
correlation `1/sqrt(g)` (the model grown `g` times), the chance that the `N` smallest first entries and the
`N` smallest second entries are the same set is
`C(n, N) * integral of d2/da db [F(a, b)^N] * G(a, b)^(n - N)`, with `F` the chance that a pair is below
`(a, b)` in both and `G` that it is above in both.

- **V1.** The formula agrees with a simulation of 200000 draws within 0.005 for (N, n) = (3, 12), (6, 12),
  (3, 24), (5, 50) at g = 2 and (3, 12) at g = 4.
