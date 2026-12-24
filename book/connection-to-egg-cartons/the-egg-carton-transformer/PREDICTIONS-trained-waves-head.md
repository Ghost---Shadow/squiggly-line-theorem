# Predictions: a head trained as waves

Written before `trained_waves_head.ipynb` existed. The chapter is [the egg carton
transformer](README.md), the section on training a head on the waves. One seed, on the
processor, `float64`.

**Setting.** Task "look back 5": 48 random tokens from 16; at each position from 5 on, the
target is the token 5 places earlier. One causal head. Its score reads the gap only and is
stored as 16 waves (frequencies `2 pi m / 128`, `m = 1 .. 16`, two weights each). The value of
a token is a trained table of 16 numbers, followed by a trained linear layer. The forward pass
of training uses the padded circle of 128 places and Fourier transforms; no `48 x 48` table is
made. 1500 steps of Adam, batch 64.

- **W1.** Held-out accuracy at positions 5 to 47 reaches at least 0.95. Stop rule: if it does
  not, the page says that this stored form did not learn the task.
- **W2.** On the trained weights, the output of the head on the waves and the output of the
  ordinary `softmax(scores) @ V` with the `48 x 48` table differ by at most `1e-9` at positions
  5 to 47 (largest absolute difference).
- **W3.** The learned weight of a query on its past keys is largest at gap 5.
