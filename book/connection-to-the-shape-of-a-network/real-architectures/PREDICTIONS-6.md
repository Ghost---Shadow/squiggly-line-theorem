# Predictions for the second batch of pieces

Written on 23 Dec 2026, before `second_pieces.ipynb` was run. Not edited afterwards. One seed (0),
`float64`, on the CPU. Lines named C check a proved statement and have a control that should fail;
lines named H are hypotheses that no theorem proves.

| name | prediction | held if |
|---|---|---|
| C12 | `nn.BatchNorm1d(1, eps=0, affine=False)` in training mode on a batch of two gives the larger value 1 and the smaller -1 | over 1000 random pairs the largest error is below 1e-9. Control: the same claim for a batch of three fails |
| H17 | on `torchvision`'s ResNet-18 (untrained), the output for one image changes when the 31 other images of its batch are replaced | in training mode the change is above 0.05 of the size of the output; in evaluation mode it is exactly 0 |
| C13 | three `nn.TransformerEncoderLayer`s with a causal mask: changing later tokens leaves earlier outputs, and a key-value cache gives the outputs of the full pass | both differences below 1e-10. Control: without the mask the earlier outputs change by more than 1e-3 |
| C14 | `nn.LSTM` with weights drawn three times larger than usual, from a zero state, has a memory of at most `t` after `t` steps | every entry at every step. Control: at most `t / 2` fails for a cell with its gates and candidate set open by hand |
| H18 | in that LSTM the memory at step 20 depends on the memory at step 0 also through the hidden state | the largest singular value of the derivative of `c_20` by `c_0` (with `h_0` fixed) is more than twice that of the product of the forget gates of the same run |
| H19 | a tied-weight model of GPT-2's kind (2 blocks, width 128, 1000 tokens, weights drawn with spread 0.02) predicts the token it has just read before any training | the largest logit is that of the input token at 90 percent of the positions or more |
