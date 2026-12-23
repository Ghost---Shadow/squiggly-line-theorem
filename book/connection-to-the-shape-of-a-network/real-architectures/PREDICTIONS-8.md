# Predictions: a pre-norm stack of copies against one initialised layer by layer

Written on 23 Dec 2026, before `cloned_layers_training.ipynb` was run. Not edited afterwards.

**Setting.** MNIST, each image read as 28 tokens of 28 pixels. A linear map to width 64, a position
table, 32 `nn.TransformerEncoderLayer`s (4 heads, width of the middle 128, `norm_first=True`, no
dropout, no causal mask), a final `LayerNorm`, the mean over the tokens, a linear layer to 10. AdamW at
1e-3, batch 128, 1000 steps, no warm-up, seeds 0, 1 and 2. "Copies": `nn.TransformerEncoder`, which
deep-copies one layer. "One by one": each layer built on its own. The measure is the test error (share
of the 10,000 test images that are wrong) after 1000 steps. "Push" of a layer is what it adds to the
stream; the cosine is between the pushes of two different layers, averaged over all pairs of layers and
over the tokens of 64 test images.

| name | prediction | held if |
|---|---|---|
| H23 | the stack of copies trains worse | its test error is higher on each of the three seeds, and the mean gap is larger than the spread (largest minus smallest) of the one-by-one runs |
| H24 | the pushes of the copies stay nearly equal in the first steps | mean cosine above 0.5 after 100 steps on every seed |
| H25 | and stay more alike than those of layers initialised one by one until the end | after 1000 steps the mean cosine of the copies is at least 0.2 above that of the one-by-one stack on every seed |
