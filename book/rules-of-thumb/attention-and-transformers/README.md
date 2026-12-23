# Rules of thumb for attention and transformers

> Rules for a network with attention: the blocks around it, positions, long context, the key-value cache, sparse attention and prompts. Read [the general checklist](../the-checklist/README.md) first: its rules hold for every
> network, and it says how to read a rule (Practice, Model, Verdict, Read) and what the labels
> proved, measured, argued and recollected mean. The rules of the other kinds of model are listed on
> [the same page](../the-checklist/README.md#the-rules-by-kind-of-model).

## Architecture and initialisation

- [ ] **A6. Where the target needs products, use a gated layer.**
  - **Practice:** SwiGLU in transformer blocks.
  - **Model:** one gated unit multiplies two readings, which a one-layer ReLU network needs
    more and more units for. The price is slope: a product is steeper where its inputs are
    large, so the slope bound grows with the size of the input box (**proved**). The
    reported advantage of SwiGLU at equal parameters is **recollected** and is not explained
    here.
  - **Verdict:** agrees, and adds the price.
  - **Read:** [53. Gated layers](../../connection-to-gated-layers/gated-layers/README.md)
- [ ] **A8. Do not make the layer before the scores narrower than the table you want.**
  - **Practice:** the softmax bottleneck.
  - **Model:** the table of scores of a last layer with `hidden_count` hidden numbers has
    rank at most `hidden_count`. A layer squeezed to `k` places keeps at most `k` things
    apart. **Proved.**
    A network that is right keeps at least one place for each label (**proved**). At low precision size a bottleneck in bits:
    a right network needs `width × bits ≥ log2(labels)` at every layer (**proved**, a floor far
    below what training needs). Exact scores
    are out of reach when contexts outnumber hidden numbers, but the right top word is not ruled
    out (**proved**, with a bias per word). After quantising or narrowing a layer, count the
    places that hold two labels: each forces an error. For classes as far apart as possible give
    the features a width of at least `classes − 1` (the floor is **proved**).
  - **Verdict:** agrees.
  - **Read:** [34. Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [the information bottleneck by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md), [storage capacity](../../connection-to-the-shape-of-a-network/capacity/README.md), [neural collapse](../../connection-to-the-shape-of-a-network/neural-collapse/README.md)
- [ ] **A9. Do not expect an averaging layer to add detail.**
  - **Practice:** attention-only and deep graph networks over-smooth.
  - **Model:** stacking multiplies slope, an average with fixed shares never raises it, a skip
    adds one, and an average never leaves the region its inputs span (**proved**). The shares
    of attention move with the query: a head's slope in its query is at most
    `score_size × key_range × value_range / 4` (**proved**, one query number). Averaged
    outputs add no slope; averaged weights can (**proved** for a product of two weights). In a
    graph network with a weight floor the nodes merge by a fixed factor per layer
    (**proved**); a link to the input kept them apart (**measured**).
  - **Verdict:** sharpens.
  - **Read:** [14. Three ways to combine slope](../../a-map/combining-slope/README.md), [15. Averages](../../a-map/averages/README.md), [38. Mixing](../../connection-to-ensembles-and-diffusion/mixing/README.md), [a chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md), [insights](../../a-map/insights/README.md), [attention: a weighted average](../../fundamentals-attention/attention-one-step-of-training/README.md), [averages](../../connection-to-ensembles-and-diffusion/averaging/README.md), [the mixing note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)

## Transformers, long context and prompts

- [ ] **X1. Keep skips and feed-forward layers around attention.**
  - **Practice:** attention alone collapses to rank one.
  - **Model:** attention is a weighted average, so its output lies among its values, and a
    stack of attention alone merges the tokens at a geometric rate that depends only on how
    large the scores may be. **Proved** for number-valued tokens.
    A halved skip, `(token + attention) / 2`, only slows the merging, which stays geometric
    (**proved** for number-valued tokens). Log the spread of the token vectors by layer and the
    largest logit of each head.
  - **Verdict:** agrees, with a rate.
  - **Read:** [36. Attention](../../fundamentals-attention/attention/README.md), [attention: a weighted average](../../fundamentals-attention/attention-one-step-of-training/README.md), [15. Averages](../../a-map/averages/README.md)
- [ ] **X2. For a pattern that should hold at any place, score the gap between positions.**
  - **Practice:** relative and rotary position encodings carry over better than absolute
    ones.
  - **Model:** a score that reads only the gap is unchanged by a shift of the whole context
    (**proved**). With sinusoidal positions the score is an egg carton over the two
    positions; with rotary positions it is one wave in the gap (**proved**).
    A table of positions learned for one length carries nothing to new rows, and plain
    gradient descent never moves a row it does not read (**proved**); it fell to chance past its
    length (**measured**, one toy). Test the code by adding 1000 to every position id: with
    rotary or a relative bias the scores must agree (**proved**).
  - **Verdict:** agrees.
  - **Read:** [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md), [position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md), [60. The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md), [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md), [five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
- [ ] **X3. To go past the trained length, stretch only the slow position clocks.**
  - **Practice:** position interpolation and YaRN.
  - **Model:** stretching the positions puts every gap back inside the trained range. A
    clock that has already turned once within the trained length shows no new phase beyond
    it, so only the slow clocks need the squeeze (**proved**). That leaving the fast ones
    alone works in a trained model is **argued**.
  - **Verdict:** agrees.
  - **Read:** [54. Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md), [stretched positions and slow clocks](../../connection-to-transformers/long-context-positions/README.md)
- [ ] **X4. Before using sparse attention, count its reach in layers.**
  - **Practice:** windows, dilation and global tokens for long inputs.
  - **Model:** a stack of plain windows reads a fixed number of positions further back per
    layer; doubling gaps double the reach with each layer; a global token puts any two
    positions two layers apart (**proved**). Say which window convention you mean, as the
    numbers differ by one.
  - **Verdict:** sharpens.
  - **Read:** [55. Attending to less](../../connection-to-transformers/attending-to-less/README.md), [five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
- [ ] **X5. Before dropping tokens or passages, read off what it costs.**
  - **Practice:** top-k attention, retrieval, reading only the best passages.
  - **Model:** the answer of an average changes by at most the weight of what was left out
    times how far apart the values can be. With bounded scores every token keeps at least
    `exp(−2 × bound) / token_count` of the weight, so with many tokens the dropped share is
    not small unless the scores are spread out. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [57. Putting less in](../../connection-to-transformers/putting-less-in/README.md), [the dropped share and the cache](../../connection-to-transformers/long-context/README.md), [55. Attending to less](../../connection-to-transformers/attending-to-less/README.md)
- [ ] **X6. Use the key-value cache freely; its price is memory.**
  - **Practice:** caching keys and values during generation.
  - **Model:** a token is never read by the tokens before it, so the cache is exact
    (**proved** in the model). It holds one key and one value per token per layer.
  - **Verdict:** agrees.
  - **Read:** [56. Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md), [the dropped share and the cache](../../connection-to-transformers/long-context/README.md)
- [ ] **X7. Merge stored tokens that have the same value, and add the log of the count.**
  - **Practice:** token merging.
  - **Model:** keys with one score are one key with `log(count)` added to the score and the
    mean value; nothing is lost (**proved**). Moving keys to fewer kept positions costs at
    most a known amount that is small only for the slow position waves (**proved**; the
    measured change was far below the bound).
  - **Verdict:** sharpens.
  - **Read:** [putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md), [thinning the keys](../../connection-to-transformers/thinned-keys/README.md), [56. Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md)
- [ ] **X8. Repeat an instruction once or twice, not ten times.**
  - **Practice:** say the important thing again in the prompt.
  - **Model:** a token written `k` times with the same score acts as one token with `log k`
    added to its score, so each further copy adds less. **Proved** in a simplified model.
  - **Verdict:** limits.
  - **Read:** [59. The prompt](../../connection-to-transformers/the-prompt/README.md), [five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
- [ ] **X11. If a head must pick one of many tokens, give its logits room.**
  - **Practice:** clip the logits, or normalise queries and keys, to keep training stable.
  - **Model:** a lead of `temperature × ln((n − 1) / miss)` over the other `n − 1` scores
    gives the top token all but `miss` of the share (**proved**). Two logits within `±B`
    differ by at most `2B`, so check the cap against the context length (**argued**).
  - **Verdict:** new.
  - **Read:** [attention: a weighted average](../../fundamentals-attention/attention-one-step-of-training/README.md)
