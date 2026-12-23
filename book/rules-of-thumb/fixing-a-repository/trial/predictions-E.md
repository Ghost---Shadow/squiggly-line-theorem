# `mnist_hogwild`, plain gradient descent with momentum: predictions, written before the runs (23 Dec 2026)

The report on `settings-E.json` (stored in `report-E.json`) changes the learning rate from 0.01 to
0.126, half the smaller ceiling, 0.252 (rule O2; the ceiling of the start is 0.836, after one epoch
0.252). The script is run with one process in place of two, so that it is gradient descent and not
asynchronous updates. 10 epochs, batch 64, momentum 0.5, seeds 1, 2, 3.

## The change (rule O2)

**"Better"**: test loss after epoch 10 lower on each of the three seeds, and the mean gap larger than
the standard deviation of the three unchanged runs.

1. The run at 0.126 is better than the run at 0.01.
2. Its test loss after epoch 1 is lower on each seed.
3. No loss is above that of an untrained network (2.30) after any epoch.

## Is half the ceiling the right place

The same script at 0.25, 0.5, 0.75, 1, 1.22 and 2 times the ceiling 0.252, three seeds each. Number
compared: mean test loss after epoch 10.

4. Every rate up to the ceiling itself ends below the mean of the unchanged runs.
5. Half the ceiling ends within 10% of the lowest mean loss of the sweep.
6. The rate 1.22 times the ceiling ends higher than half the ceiling.
