# Rules of thumb for attention and transformers

> **Why it matters.** Most large models use attention, so its rules are the ones many readers need
> first.
>
> **Where it fits.** Rules for one kind of model, read after [Rules of thumb for any
> network](../general-rules/README.md).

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
  - **Read:** [Gated layers](../../connection-to-gated-layers/gated-layers/README.md)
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
  - **Read:** [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md), [the information bottleneck by counting](../../connection-to-the-shape-of-a-network/information-bottleneck/README.md), [storage capacity](../../connection-to-the-shape-of-a-network/capacity/README.md), [neural collapse](../../connection-to-the-shape-of-a-network/neural-collapse/README.md)
- [ ] **A9. Do not expect an averaging layer to add detail.**
  - **Practice:** attention-only and deep graph networks over-smooth.
  - **Model:** stacking multiplies slope, an average with fixed shares never raises it, a skip
    adds one, and an average never leaves the region its inputs span (**proved**). The shares
    of attention move with the query: a head's slope in its query is at most
    `score_size × key_range × value_range / 4` (**proved**, one query number). Averaged
    outputs add no slope; averaged weights can (**proved** for a product of two weights). In a
    graph network with a weight floor the nodes merge by a fixed factor per layer
    (**proved**); a link back to the input, not to the previous layer, keeps a spread where
    the input differs (**proved**; its size is only **measured**).
    With sparse graphs in which each node keeps a share of itself the blur goes in blocks of
    layers, and a link to the input keeps a positive spread (**proved**).
  - **Verdict:** sharpens.
  - **Read:** [Three ways to combine slope](../../a-map/combining-slope/README.md), [Averages](../../a-map/averages/README.md), [Mixing](../../connection-to-ensembles-and-diffusion/mixing/README.md), [a chain of Markov chains](../../details-the-kernel/chain-of-markov-chains/README.md), [insights](../../a-map/insights/README.md), [attention: a weighted average](../../fundamentals-attention/attention-one-step-of-training/README.md), [averages](../../connection-to-ensembles-and-diffusion/averaging/README.md), [the mixing note](../../connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/README.md)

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
  - **Read:** [Attention](../../fundamentals-attention/attention/README.md), [attention: a weighted average](../../fundamentals-attention/attention-one-step-of-training/README.md), [Averages](../../a-map/averages/README.md)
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
    If a head puts its own matrix between two sinusoidal signals, the score still reads only the gap exactly when the matrix is, for each frequency alone, a turn times a scale
    (**proved** for one frequency).
    A softmax head whose score is a part that reads the gap plus a number per key and per
    query can run by FFT on a padded circle, with no `n × n` table (**proved**); one small
    head trained that way reached accuracy 1.000 (**measured**, one seed).
  - **Verdict:** agrees.
  - **Read:** [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md), [position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md), [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md), [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md), [five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
- [ ] **X3. To go past the trained length, stretch the position clocks.**
  - **Practice:** position interpolation and YaRN.
  - **Model:** stretching the positions puts every gap back inside the trained range. A
    clock that has already turned once within the trained length shows no new phase beyond
    it, so it shows nothing new there (**proved**). That leaving the fast clocks alone is
    the better choice **failed** in the one test: at twice the trained length a small model
    had 0.735 of its answers right with the positions as they were, 0.992 with every clock
    stretched and 0.998 with only the slow ones, short of the margin of 0.05 set beforehand
    (1.000 at the trained length; **measured**, 3 seeds).
  - **Verdict:** limits: stretching beat not stretching; stretching only the slow clocks
    was not shown to beat stretching all of them. Test both.
  - **Read:** [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md), [stretched positions and slow clocks](../../connection-to-transformers/long-context-positions/README.md)
- [ ] **X4. Before using sparse attention, count its reach in layers.**
  - **Practice:** windows, dilation and global tokens for long inputs.
  - **Model:** a stack of plain windows reads a fixed number of positions further back per
    layer; doubling gaps double the reach with each layer; a global token puts any two
    positions two layers apart (**proved**). Say which window convention you mean, as the
    numbers differ by one.
  - **Verdict:** sharpens.
  - **Read:** [Attending to less](../../connection-to-transformers/attending-to-less/README.md), [five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
- [ ] **X5. Before dropping tokens or passages, read off what it costs.**
  - **Practice:** top-k attention, retrieval, reading only the best passages.
  - **Model:** the answer of an average changes by at most the weight of what was left out
    times how far apart the values can be. With bounded scores every token keeps at least
    `exp(−2 × bound) / token_count` of the weight, so with many tokens the dropped share is
    not small unless the scores are spread out. **Proved.**
  - **Verdict:** sharpens.
  - **Read:** [Putting less in](../../connection-to-transformers/putting-less-in/README.md), [the dropped share and the cache](../../connection-to-transformers/long-context/README.md), [Attending to less](../../connection-to-transformers/attending-to-less/README.md)
- [ ] **X6. Use the key-value cache freely; its price is memory.**
  - **Practice:** caching keys and values during generation.
  - **Model:** a token is never read by the tokens before it, so the cache is exact
    (**proved** in the model). It holds one key and one value per token per layer.
  - **Verdict:** agrees.
  - **Read:** [Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md), [the dropped share and the cache](../../connection-to-transformers/long-context/README.md)
- [ ] **X7. Merge stored tokens that have the same value, and add the log of the count.**
  - **Practice:** token merging.
  - **Model:** keys with one score are one key with `log(count)` added to the score and the
    mean value; nothing is lost (**proved**). Moving keys to fewer kept positions costs at
    most a known amount that is small only for the slow position waves (**proved**; the
    measured change was far below the bound).
  - **Verdict:** sharpens.
  - **Read:** [putting less in, and carrying a state](../../connection-to-transformers/long-context-state/README.md), [thinning the keys](../../connection-to-transformers/thinned-keys/README.md), [Keeping what was computed](../../connection-to-transformers/keeping-what-was-computed/README.md)
- [ ] **X8. Repeat an instruction once or twice, not ten times.**
  - **Practice:** say the important thing again in the prompt.
  - **Model:** a token written `k` times with the same score acts as one token with `log k`
    added to its score, so each further copy adds less. **Proved** in a simplified model.
  - **Verdict:** limits.
  - **Read:** [The prompt](../../connection-to-transformers/the-prompt/README.md), [five more bounds](../../connection-to-transformers/long-context-bounds/README.md)
- [ ] **X11. If a head must pick one of many tokens, give its logits room.**
  - **Practice:** clip the logits, or normalise queries and keys, to keep training stable.
  - **Model:** a lead of `temperature × ln((n − 1) / miss)` over the other `n − 1` scores
    gives the top token all but `miss` of the share (**proved**). Two logits within `±B`
    differ by at most `2B`, so check the cap against the context length (**argued**).
  - **Verdict:** new.
  - **Read:** [attention: a weighted average](../../fundamentals-attention/attention-one-step-of-training/README.md)
- [ ] **X12. At a fixed width, do not add heads until a head has one number.**
  - **Practice:** a head size of 64 in BERT and GPT-2; more heads at one width.
  - **Model:** a head of a layer of width `d` with `h` heads scores every pair of tokens through
    `d / h` numbers, so its table of scores has rank at most `d / h` (**proved**: the limit of
    A8, inside a head). At a head size of one, every query of one sign ranks the tokens in the
    same order (**proved**; on `nn.MultiheadAttention` all 64 heads of size one did, and all 32
    heads of size two did not, **measured**). That this costs accuracy is not shown: on a toy
    sorting task a head size of one lost 0.3 points against a head size of eight, and the
    predicted loss of 5 points **failed** (one seed). The best head size is not decided by the
    model.
    On nanoGPT at character level, 384 heads of size one gave a validation loss of 0.9117
    against 0.8577 (one seed, **measured**; that run was resumed from a checkpoint). On
    MNIST read as rows the worst choice was one head, and 64 heads of size one were within 1
    point of 8 heads (three seeds).
  - **Verdict:** limits what a head can do; does not give a number.
  - **Read:** [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md), [the trials](../fixing-a-repository/README.md)
- [ ] **X13. End a pre-norm stack with a normalisation.**
  - **Practice:** the final layer norm of GPT-2 and of other pre-norm transformers.
  - **Model:** in a pre-norm stack nothing normalises the stream itself. Each block adds a branch
    of bounded size, so after `n` blocks the stream is at most its start plus `n` branch sizes
    (**proved**), and it can grow. The slope of the loss through a normalisation is divided by
    the size of what it normalises (**proved**, A4), so a later block sees a larger stream and
    moves the output less (**argued**). That the last layer needs the normalisation is
    **argued**. On 48 `nn.TransformerEncoderLayer`s the mean size of a token went from 8 to 20,
    and to 163 when `nn.TransformerEncoder` had copied one layer 48 times, so that every block
    started from the same weights (**measured** at initialisation, one seed). Equal pushes add up to `n` times one push, and pushes at right angles
    only to the square root of `n` times (**proved**); the pushes of the copies had a mean
    cosine of 0.87 and those of independent layers of 0 (**measured**), so the copies are near
    the first case (**argued**). Initialise the copies one by one.
    In training, a stack of 32 copied pre-norm layers on MNIST rows had a test error of 3.8,
    3.1 and 4.6 percent against 3.2, 2.8 and 3.3 for layers initialised one by one (three
    seeds, **measured**): the copies were worse on every seed. Removing the final
    normalisation from nanoGPT raised the validation loss from 0.8577 to 0.9015 (one seed,
    **measured**).
  - **Verdict:** agrees.
  - **Read:** [real architectures](../../connection-to-the-shape-of-a-network/real-architectures/README.md), [symmetries](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md), [the trials](../fixing-a-repository/README.md)
