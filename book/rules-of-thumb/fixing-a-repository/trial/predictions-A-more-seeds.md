# MNIST, seeds 2 and 3: the criterion, written before their results were read

Written on 22 Dec 2026 while the runs of seeds 2 and 3 were under way, before any of their numbers
was read. Seed 1 had been read: test loss 0.0267 as it was, 0.0240 changed (kept weights).

The rules give no size for the effect, so this is not a prediction of the rules. It is the criterion
for the sentence "the changed script is better on MNIST":

1. On each of the three seeds, the test loss of the changed run (kept weights) is lower than the
   test loss of the run as it was (weights of epoch 14).
2. The mean of the three gaps is larger than the standard deviation of the three test losses of the
   run as it was.

If either fails, the page says that no gain is shown. Test accuracy is reported next to the loss and
does not enter the criterion.
