# Predictions for a head of size one, written before its run

Written 23 Dec 2026, after the theorem
`a_head_of_size_one_ranks_the_tokens_in_one_order_or_its_reverse` was added to the Lean file and
before any run of this check. The earlier prediction files are unchanged. One seed (seed 0).

- **C11.** `nn.MultiheadAttention(64, 64)` (head size 1) on 64 random tokens, float64. The order
  is read from the attention weights the module returns (softmax keeps the order of the scores).
  For every head: all queries of one sign order the 64 tokens the same way, and queries of the
  other sign order them exactly the other way round. Control: the same statement, "at most two
  orders, one the reverse of the other", must fail at head size 2
  (`nn.MultiheadAttention(64, 32)`), in every head.
