# Predictions for strides and pooling, and for Adam after step one

Written on 23 Dec 2026, before `strides_and_adam.ipynb` was run. Not edited afterwards. CPU, `float64`, one seed.

| name | prediction | held if |
|---|---|---|
| C16 | a stack of `nn.Conv1d` (kernel 3), `nn.MaxPool1d(2)`, `nn.Conv1d` (kernel 5, stride 3), `nn.AvgPool1d(2)` and `nn.Conv1d` (kernel 3), no padding, reads exactly the window of the theorem | an input outside the window changes the output by exactly 0 and the two ends of the window change it. Control: a window one position shorter misses a change |
| C17 | `torch.optim.Adam` obeys the ceiling and reaches it | with the gradients of the reaching theorem the step at count `n` equals the ceiling to 1e-6 relative for `n` = 1, 2, 10, 100, 1000; on 200 random gradient histories no step is above the ceiling; with a constant gradient and `eps = 1e-8` every step is `lr * g / (|g| + eps)` to 1e-6 relative |
