# Predictions for B (word language model), written before the changed run

One seed (seed 1111) for each run, 6 epochs for both (not the default 40). The one change the report made:
O1, learning rate 20 -> 8.17993 (half the ceiling 2 / 0.12225 = 16.36 of the sharpness after one epoch).

From O1: the run as it was is above the ceiling, so it has a direction that grows; half the ceiling has
none. So the changed run should be no worse. The rules give no size for the gain. O1 is proved for plain
gradient descent on a model linear in its weights; the script clips the gradient and cuts the rate on a
plateau, and O1 has no term for either. Margin, chosen for one seed: **0.02 of loss** (natural units,
about 2 % of perplexity).

1. Final test loss: changed at most 0.02 above the run as it was. Failure: higher by more.
2. Validation loss after each of the 6 epochs: changed at most 0.02 above the run as it was at the same epoch. Failure: higher by more at any epoch.
3. The number of epochs after which the script cuts the rate (no new best validation loss) is no larger in the changed run. Failure: larger.
4. Steps: both runs take 17,904 (6 epochs of 2,984). Arithmetic, not a test of a rule.
