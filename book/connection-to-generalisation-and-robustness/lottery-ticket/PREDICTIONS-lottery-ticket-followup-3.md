# Predictions: more seeds, the exact diagonal of the Hessian, and why the start matters

Written on 23 Dec 2026, **before** [`lottery_ticket_exact_diagonal.ipynb`](lottery_ticket_exact_diagonal.ipynb)
and [`lottery_ticket_why_the_start.ipynb`](lottery_ticket_why_the_start.ipynb) were run. The page
is [Lottery tickets: what pruning costs](README.md). The network, the training and the pruning
are those of [`lottery_ticket.ipynb`](lottery_ticket.ipynb). A failed item is reported with its
number.

## The cost order with the exact diagonal (5 seeds)

The first run used the Fisher diagonal from 5 000 images as the strength and predicted that
deleting by `strength × weight²` leaves a lower training loss than deleting by size at 50% and
at 80%. It failed at 50%. Now the strength is the exact diagonal of the Hessian of the training
loss over all 60 000 images.

- **E1.** At 50% deleted the cost order has a lower training loss than the size order in at
  least 4 of the 5 seeds.
- **E2.** At 80% deleted it does in at least 4 of the 5 seeds.

## Why the start matters (3 seeds)

Iterative pruning by size with rewinding, to 10.7% and 3.5% of the hidden weights. At each
level the mask is trained from: its own start; new random weights; the signs of its own start
with new sizes; the sizes of its own start with new signs; and its own start with the two hidden
layers frozen (only the last layer trains).

- **S1 (the ticket is free).** At 10.7% left every seed's ticket is within 0.3 points of its
  dense network.
- **S2 (the start matters).** At 3.5% left every seed's ticket is at least 0.3 points above the
  same mask from new random weights.
- **S3 (it is the signs).** At 3.5% left, averaged over seeds, the signs with new sizes win back
  at least half of the gap between new random weights and the ticket, and the sizes with new
  signs win back less than half.
- **S4 (the ticket is free only because its features move).** At 3.5% left, the ticket with its
  hidden layers frozen at the start is at least 2 points below the ticket, in every seed.

## Fixed random features (3 seeds)

- **R1.** A frozen random first layer of 2 000 ReLU units with a pruned and rewound last layer:
  at 3.5% left the mask from new random weights is within 0.3 points of the ticket, in every
  seed.
- **R2.** At 3.5% left the ticket is at least 1 point below the dense last layer, in every seed.

## Stop rule

Each notebook is run once, under five minutes. A seed is skipped if it would not finish in
time, and the page says how many seeds were run.

## Note added after the first attempt, before any result

The first attempt trained the networks one after another and hit the five minute limit in its
first cell; it saved nothing and no number from it was read. The notebook was split in two
([`lottery_ticket_fixed_features.ipynb`](lottery_ticket_fixed_features.ipynb) holds R1 and R2),
the seeds are trained together, and the network now has 5 seeds in place of 3. No prediction and
no threshold changed; "every seed" now means every one of 5 for S1, S2 and S4.

## Second note, before any result of the network

The attempt with 5 seeds also hit the limit and saved nothing. The network notebook is back to
the 3 seeds of the prediction, and both notebooks now save their work and are run again until
they finish, each run under five minutes. The first run of the fixed-features control finished,
but its time guard stopped it at 4.4% of the weights left and not the 3.5% of R1 and R2
(R1 and R2 held there); it is run again to 3.5%.
