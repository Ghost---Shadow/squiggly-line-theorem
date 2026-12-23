# Predictions for the window of a stack with mixed layers, written before its run

Written 23 Dec 2026, after the theorem
`a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii` was added to the Lean file and
before any run of this check. The earlier prediction files are unchanged. One seed (seed 0).

- **C10.** A stack of five `nn.Conv1d` layers with ReLU, 16 channels, float64, with kernel size
  and dilation (3, 1), (5, 1), (3, 4), (3, 2), (7, 1). Their radii are 1, 2, 4, 2 and 3, so the
  sum is 12. Changing inputs farther than 12 from the centre leaves the centre output exactly
  unchanged, and a change at distance 12 moves it. Control: the window one smaller, "farther than
  11 changes nothing", must fail. The kernel sizes without the dilations would give a sum of 8,
  and a change at distance 12 then also shows that the dilation counts.
