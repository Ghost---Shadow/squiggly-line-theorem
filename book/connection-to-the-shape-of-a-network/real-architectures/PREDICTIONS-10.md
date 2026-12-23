# Predictions: more seeds and real data for the depth-64 runs, the LoRA rank and the heads

Written on 23 Dec 2026, before `more_seeds_and_real_data.ipynb` was run. Not edited afterwards.
Seeds 0, 1 and 2 everywhere. A line is held only if it holds on every seed.

**Depth 64** (the residual network of `real_architectures.ipynb`, branch scale 1/64, 2000 steps,
batch 128, SGD 0.05 unless said). On the toy task of that notebook, and on MNIST (the 784 pixels in,
10 classes out, cross-entropy, the measure is the test error rate).

| name | prediction | held if |
|---|---|---|
| H26 | toy task, three seeds: plain SGD stays on the linear model, Adam at 1e-3 does not | SGD error above 0.8 times the linear error, Adam error below 0.5 times it |
| H27 | toy task: a learned scale started at 1/64 does not reach half the linear error (H13 again) | above 0.5 times the linear error |
| H28 | MNIST: plain SGD does not beat the linear model | SGD test error rate not more than 1 point below that of the linear model |
| H29 | MNIST: the branch weights at rate 0.05 x 64 repair it | test error rate at least 2 points below that of the linear model |

**The rank a LoRA adapter uses.** A 784-256-10 ReLU network trained on MNIST, then an adapter on the
first layer only, for the same digits with the image turned by a quarter turn. 1500 steps of Adam at
1e-2 on the adapter, batch 128. "Used rank": the fewest singular directions of `up @ down` that hold
nine tenths of its square.

| name | prediction | held if |
|---|---|---|
| H30 | a rank-64 adapter does not use all of its rank | used rank at most 32 |
| H31 | a rank-16 adapter does about as well as a rank-64 one | its test error rate is within 1 point |

**Heads.** Width 64, two pre-norm layers, 1 to 64 heads. Sorting 16 tokens (the toy task of H8), and
MNIST read as 28 rows of 28 pixels.

| name | prediction | held if |
|---|---|---|
| H32 | H8 stays failed: 64 heads lose less than 5 points of sorting accuracy against 8 heads | on every seed |
| H33 | on MNIST rows, head size one does not cost accuracy either | the test error rate with 64 heads is within 1 point of that with 8 heads |
