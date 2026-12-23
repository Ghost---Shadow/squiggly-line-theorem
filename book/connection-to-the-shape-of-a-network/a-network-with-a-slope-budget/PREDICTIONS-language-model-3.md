# Predictions for the look-up run, capped at 5 minutes

Written before the run, and not edited after it. The author capped every run on the graphics card at 5 minutes,
so this run replaces Part 2 of [PREDICTIONS-language-model-2.md](PREDICTIONS-language-model-2.md), whose
look-up run never started (its hypotheses A1 to A5, D1, D2 and E1 were **not run**). Cut: the frozen plain
fold, the product variant with and without layer norm, MaxMin, and the book text. Notebook:
[`slope_budget_language_model_attention.ipynb`](slope_budget_language_model_attention.ipynb). One seed.

- Look-up: 32 random symbols out of 4; the target is the symbol that followed the most recent earlier
  occurrence of the current symbol; **chance is 25 percent**. Conv models: 5 blocks (dilations 1 to 16),
  width 64; window offsets 1 to 16. Transformer: 2 layers, width 64, 4 heads, feed-forward 192. About the same
  number of weights. 800 Adam steps each, batch 128, budget 8 for the frozen window model.
- Models: transformer; plain fold twin; window twin (true product, softmax); window frozen (min gate,
  sparsemax, clipped values), with its measured branch slope; window with fixed random `q, k, v` and only
  `second` solved (300 batches), if it fits.
- **B1.** The transformer is above **90 percent**.
- **B2.** The plain fold twin stays below **70 percent**.
- **B3.** The window twin is within **10 points** of the transformer.
- **B4.** The frozen window model is within **20 points** of the window twin.
- **B5.** The measured branch slope of the frozen window model **exceeds** its scale.
- **B6.** The fixed-feature window model is more than **20 points** below the frozen window model.
