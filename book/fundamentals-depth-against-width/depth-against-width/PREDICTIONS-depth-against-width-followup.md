# Follow-up predictions for Depth against width

Written after the first run and before the rerun. The first file is unchanged and its verdicts
stand.

What the first run showed: the deep network of width 4 failed H1 (root mean square error 0.169 at
`K` = 4, and 0.289, a constant, from `K` = 16 on), so H2 failed. A network four units wide can die
(every unit of a layer off), so the failure may be the width and not the depth. The follow-up
widens both networks and keeps everything else (targets, inputs, initialisation rule, Adam, 30000
steps, three learning rates, one seed).

- Deep: 6 hidden layers of 7 units (302 parameters). Shallow: 1 hidden layer of 100 units (301
  parameters). Both can represent `K` = 64 exactly (the shallow floor there is 63 units).
- **H3.** At `K` = 4 and 8 the deep network reaches a root mean square error below 0.05.
- **H4 (the hopeful claim again).** At `K` = 32 and at `K` = 64 the deep error is below half of
  the shallow one. **Expected: this fails.**
- **Control.** The deep network of width 7 with the tent weights set by hand reaches an error
  below `1e-5` for `L` = 1 to 6.
