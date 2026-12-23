# Trial C: a note on how V2 was run

Written on 23 Dec 2026, after V2 had failed to run and before it was run again. No validation loss
of V2 had been seen. `predictions-C.md` is unchanged: the hypothesis, its threshold and the stop
rule stand.

**What happened.** V2 (`n_head=384`) ran out of GPU memory at its first evaluation, before any
training step (`log-C-V2-first-attempt-out-of-memory.txt`). On this PyTorch (2.6.0, Windows) the
fused attention kernel needs a head size divisible by 8. At a head size of one PyTorch falls back to
building the whole table of scores, about 14 GiB for one layer at 64 sequences of 256, on a card of
8 GiB.

**The change.** In the copy of `model.py` used for V2 only, queries, keys and values are padded with
7 zeros, the scale is kept at `1 / sqrt(head size)`, and the 7 extra outputs are dropped. This is the
same function. On the untrained model the logits differ from the plain attention by at most
1.4e-6 (of 2.3) and a gradient of the first layer by at most 1.8e-8 (of 0.016). The kernel is the
one the run with 6 heads uses. Data, batch, seed and settings are unchanged.
