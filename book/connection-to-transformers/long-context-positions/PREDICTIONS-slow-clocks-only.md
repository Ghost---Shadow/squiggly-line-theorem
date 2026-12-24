# Predictions: stretching only the slow position clocks in a trained model

Written on 23 December 2026, before the first run of `slow_clocks_only.ipynb`.

**The claim under test** (rule X3 of the checklist, labelled argued): leaving the fast position
clocks alone works when the positions are stretched past the trained length.

**Set-up.** A transformer of 2 layers, width 64, 4 heads, with rotary positions of 8 frequencies
`100^(-i/8)`. A context holds 6 pairs (key, value) in neighbouring positions, at random places
among filler tokens, and ends with one of the 6 keys; the answer is its value (8 values, so
chance is 0.125). Training lengths are 16 to 32 context tokens. The test length is 64. The number
of pairs is the same at both lengths, so only the distances are new. A clock is **fast** when
`frequency × 33 >= 2π` (it turns once within the trained positions 0 to 32), else **slow**. The
stretch factor is 65 / 33. Three seeds. Runs on the graphics card (changed from the processor before any number was seen: the
first start on a busy processor was stopped with no output).

Three ways to read positions at length 64: **none** (positions as they are), **all** (every
clock reads `position / factor`), **slow** (only the slow clocks read `position / factor`).

**Predictions.** Accuracy is the share of right answers, and each number below is the mean over
the three seeds.

- H0 (the run is usable): accuracy at length 32 is at least 0.9.
- H1: at length 64, slow is at least none + 0.05.
- H2: at length 64, slow is at least all + 0.05.
- H3: slow at length 64 is at least 0.8 of the accuracy at length 32.

**Stop rule.** The claim is called **measured** for this model if H0, H1, H2 and H3 all hold, and
**failed** for this model if H0 holds and any of H1 to H3 does not. If H0 fails, nothing is said.
No threshold is changed after the run. No second task is tried to rescue a failed prediction.
