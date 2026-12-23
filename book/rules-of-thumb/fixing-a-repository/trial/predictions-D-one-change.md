# MNIST, one change at a time: predictions, written before the runs (23 Dec 2026)

Trial A made four changes to `mnist/main.py` at once: (t3) 10,000 training images set aside and the
weights of their lowest loss kept, (width) `fc1` from 128 to 256 units, (he) He initialisation with
zero biases, (leaky) leaky ReLU in place of ReLU. Here each is made alone, with seeds 1, 2 and 3.

Number compared: test loss of the weights the script ends with (the kept weights for t3, the
weights of epoch 14 otherwise), against the three stored runs as it was
(0.0267, 0.0275, 0.0281; standard deviation 0.0007).

**"Gives a gain"** (the criterion of `predictions-A-more-seeds.md`): the loss is lower on each of the
three seeds, and the mean gap is larger than 0.0007.

1. **he** gives a gain.
2. **width** does not (it may be lower on some seeds).
3. **leaky** does not.
4. **t3** does not: it trains on 50,000 images, and its mean loss is not below that of the runs as
   they were.
5. No single change has a mean gap larger than the 0.0021 of the four together.

A prediction that fails is reported as failed. Three seeds each.

**How the runs were made (added the same day, before any finished result was read).** With the
script's own data loader and a shared graphics card a run of 14 epochs did not finish inside the
limit of five minutes. So all runs, the unchanged script included, are made by
[`../one_change.py`](../one_change.py): the script's network, optimiser and schedule, with the images
held and shuffled on the card. The stored runs of trial A are not compared with these. The criterion
is unchanged: the spread is now that of the three new runs as they were.

**A sixth variant, added after seeds 1 and 2 of the five above were read** (so the five-variant
results were known, and nothing about this one): all four changes together in the same loop, which
is the thing trial A measured. Prediction 6: the four together give a gain by the same criterion.
