# Predictions for the directions of the branch outputs, written before their run

Written 23 Dec 2026, after the theorems `equal_branches_add_up_to_the_count_times_one_branch` and
`branches_at_right_angles_add_in_squares` were added to the Lean file and before any run of this
measurement. The earlier prediction files are unchanged. One seed (seed 0).

- **H16.** The same two pre-norm stacks of 48 layers as in H9 and H11, on the same tokens. The
  output of a layer's branches is what the layer adds to the stream (attention and feed-forward
  together). The cosine between the outputs of two **different** layers, averaged over all pairs
  of layers and all tokens, is above 0.5 for the stack of copies (`nn.TransformerEncoder`) and
  within 0.1 of zero for the layers initialised one by one.
