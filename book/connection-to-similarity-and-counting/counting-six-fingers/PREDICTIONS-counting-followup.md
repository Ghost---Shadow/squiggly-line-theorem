# Follow-up predictions, written after the first run and before the second

Written 23 Dec 2026. The first run passed C1 to C8, H1, H2 and H3a, and **failed** H3b (the share
reading six was 0.224, not below 0.08), H3c (asked for six, 0.473 read six, not 0.8) and H3d (0.331,
not 0.35). Those verdicts stand. The second run adds two remedies on the same data, with the same
seeds, so the numbers of the first run are computed again unchanged.

- **F1, guidance on the count.** Output = plain + strength × (asked for six - plain), from the two
  networks of H3. Holds if at strength 4 at least 70% of samples read 6. It is reported too at
  strengths 1, 2 and 8. Control: strength 0 must give the share of the plain network.
- **F2, give the network the sum.** The network without the count also gets the sum of the noisy
  slots as an input (same size, data and training). Holds if the share of samples reading a count in
  no training picture is at most half that of the plain network.
