# Follow-up predictions, written after the first run and before the second

The first run failed one check: the control of H1. With a tenth of each weight on the other side,
the slope at step 100000 was 1.096 times the slope at step 100, over the threshold of 1.05. Step
100 was before the slope had levelled off (it ends at `log 9`, about 2.197). That verdict stands as
a failure. The corrected control starts later.

**H1b.** Same two critics, same rate and seed. Slope at step 100000 over slope at step 1000: with
overlap at most 1.05; without overlap at least 1.4 (the separated slope grows like the log of the
step count).
