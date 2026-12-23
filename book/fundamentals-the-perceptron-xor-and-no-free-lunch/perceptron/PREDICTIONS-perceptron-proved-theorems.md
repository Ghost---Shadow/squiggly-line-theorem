# Predictions for the theorems of `XorWithReLUs.lean`

Written before the run. One seed. "Gets 4" means the sign of the score is right at all four corners of XOR.

| # | theorem | prediction and criterion | control that must fail |
|---|---|---|---|
| P1 | `two_relus_split_xor` | the scores at (0,0), (1,1), (0,1), (1,0) are -0.5, -0.5, 0.5, 0.5, exactly | with one of the two units removed, the same score gets fewer than 4 |
| P2 | `one_relu_does_not_split_xor` | of 1 000 000 random choices of the five numbers, none gets 4; the best gets 3 | the same unit with the two inputs also wired straight to the output (a skip connection, not the network of the theorem): at least one choice gets 4 |
