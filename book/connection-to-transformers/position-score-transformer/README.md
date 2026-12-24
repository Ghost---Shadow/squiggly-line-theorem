# The position-score transformer

**Proofs:** [`EggCartonTransformer.lean`](../../connection-to-egg-cartons/the-egg-carton/EggCartonTransformer.lean) (the position part of its score).
**Experiments:** [`egg_carton_vs_regular.ipynb`](egg_carton_vs_regular.ipynb), predictions in [`PREDICTIONS-egg-carton-vs-regular.md`](PREDICTIONS-egg-carton-vs-regular.md).

> **Why it matters.** A small change to where positions enter a transformer can be compared with the
> usual design on equal terms.
>
> **Where it fits.** A model page, next to [The egg carton
> transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). [A continuous Q, K
> and V: thinning the keys](../thinned-keys/README.md) asks what waves in the positions allow.

> A normal transformer with one change: nothing is added to the token embedding, and every
> head's score is the usual content score plus an egg carton over the two positions. It
> keeps the tables and the `n × n` scores of a normal transformer. It is not the egg
> carton transformer of the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md), which stores
> `Q` and `K` as waves and multiplies on the waves.

**How to read this page.** Section 1 says what the model is and why it has its own name.
Section 2 sets it beside the three usual ways of handling position, in a table, a diagram
and code. Section 3 has the measurements.

**Prerequisites.** The chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md), Sections 1 to 5.

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the notebook),
**recollected** (from the literature, not checked here) or **open**.

## 1. What it is, and its name

Until 8 Dec 2026 this model was called "the egg carton transformer" in the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md), in the
predictions file and in the notebook. The author asked for the two models on that page to
be separated. The name now belongs to the model that stores and multiplies waves. This
one is named for what it adds: a **position score**. The predictions file
still says "egg carton" for it: it was written before the change and is not edited after the
fact. The notebook's labels, printed lines, results file and graphs were renamed after the run;
no number changed, and its file name kept the old words.

| | egg carton transformer (the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md)) | position-score transformer (this page) |
|---|---|---|
| what is stored for position | frequency, amplitude, phase for each channel | the same, as an extra term of each head |
| content | handled as in a normal transformer | handled as in a normal transformer |
| where `Q`, `K`, `V` are multiplied | on the waves, where a theorem allows it | at the positions, as usual |
| scores computed | no `n × n` table (without the softmax, or when the score reads the gap) | the `n × n` table |
| trained here | no | yes, in the comparison |

## 2. How it differs from a normal transformer

"Normal" covers three ways to tell a transformer where a token is. All three are
**recollected** from the literature. The position-score transformer is the fourth column: the
model the notebook `egg_carton_vs_regular.ipynb` trains.

| | learned positions | sinusoidal, added (Vaswani and others) | rotary (Su and others) | position-score |
|---|---|---|---|---|
| where the position goes | a learned row for each position, added to the token embedding | fixed waves of the position, added to the token embedding | `Q` and `K` are turned by the position | nothing is added; the position has its own term in the score |
| where a position has a meaning | whole numbers up to the longest trained length | any real number | any real number | any real number |
| the score | one product of mixed vectors | one product of mixed vectors | one product, read through the gap `i - j` | `content score + position score` |
| the position part of the score | a table, no formula | an egg carton in which every channel reads every frequency | one wave in the gap for each pair of coordinates | an egg carton, one term for each channel |
| what is trained for position | the table | nothing (the matrices do the work) | nothing | a size and an angle on each side of each channel |
| what the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) proves about its position part | nothing | slope and reach; "no better" is **open** | Theorem 3, Proposition 6 | Theorem 2, Propositions 4 and 5 |

**Difference 1: the position is not mixed into the token.** A normal transformer adds the
position to the token embedding, so everything after that is a mix of the two. Write
`x = token + position`. Then

    Q(x_i) @ K(x_j) = token-token + token-position + position-token + position-position

four parts from one product, sharing the same two matrices. The position-score transformer
keeps `token-token` (the content score) and `position-position` (the egg carton) as two
separate terms and has no cross terms. This is the positions-only head of the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) with content put
back. Separate position terms in the score are an established idea (**recollected**:
relative position biases, Shaw and others, 2018 [@shaw2018relative]); what is particular here is that the
term is a sum of wave times wave.

**Difference 2: a surface, not a table.** With learned positions the
`position-position` part is a table with one entry for each pair of whole numbers. It has
no value at `i = 2.5`, and no row past the longest trained length. The egg carton is a
formula in `i` and `j`: it has a value between the tokens and beyond the trained length.
Whether the value beyond the trained length is a *useful* one is a question for the
measurement, not something the formula gives.

![Diagram, a schematic drawn by a notebook from random numbers and the formulas, not a measurement: left, the position part of the score with learned positions as a table of separate squares for positions 0 to 7, a hatched region with no row for positions 8 to 11, and a point between rows with no value; right, an egg carton surface over positions 0 to 11 with dots at the whole numbers and the same in-between point, which has a value.](../../connection-to-egg-cartons/the-egg-carton-transformer/ch60-diagram-position-table-vs-surface.png)

**Difference 3: one wave for each channel.** With sinusoidal positions added to the
embedding, each coordinate of `Q` is a weighted sum of every wave, so the
`position-position` part is still a sum of wave times wave (multiply the two sums out),
but its terms share weights and phases. In the position-score transformer a channel is one
wave on each side, with its own size and angle. That is the case Theorem 2 of the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) states, and
the case where the phases at the start are independent and uniform, which "no better"
needs.

**What is the same.** The softmax, `V`, the feed-forward layers, the residual stream and
the training are unchanged. Only the route by which the position reaches the score is
different. With rotary positions the difference is smaller still: a rotary head is already
one wave in the gap for each pair of coordinates (the chapter [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md), Section 7).

**The two heads in code.** A sketch, not run. The lines that differ are marked.

```python
class NormalHead(nn.Module):                          # learned positions
    def __init__(self, vocabulary, longest, width):
        super().__init__()
        self.token = nn.Embedding(vocabulary, width)
        self.position = nn.Embedding(longest, width)  # a table: rows 0 .. longest - 1 only
        self.W_Q = nn.Linear(width, width, bias=False)
        self.W_K = nn.Linear(width, width, bias=False)
        self.W_V = nn.Linear(width, width, bias=False)

    def forward(self, tokens):
        i = torch.arange(len(tokens))
        x = self.token(tokens) + self.position(i)     # <-- position mixed into the token
        Q, K, V = self.W_Q(x), self.W_K(x), self.W_V(x)
        scores = Q @ K.T                              # <-- content and position in one product
        return scores.softmax(dim=-1) @ V


class PositionScoreHead(nn.Module):
    def __init__(self, vocabulary, width, frequency_Q, frequency_K):
        super().__init__()
        self.token = nn.Embedding(vocabulary, width)
        self.W_Q = nn.Linear(width, width, bias=False)
        self.W_K = nn.Linear(width, width, bias=False)
        self.W_V = nn.Linear(width, width, bias=False)
        channels = len(frequency_Q)                   # fixed frequencies, one pair per channel
        self.frequency_Q, self.frequency_K = frequency_Q, frequency_K
        self.size_Q = nn.Parameter(torch.randn(channels) / 4)
        self.size_K = nn.Parameter(torch.randn(channels) / 4)
        self.angle_Q = nn.Parameter(torch.rand(channels) * 2 * torch.pi)
        self.angle_K = nn.Parameter(torch.rand(channels) * 2 * torch.pi)

    def position_score(self, i, j):                   # i, j: any real numbers
        Q_waves = self.size_Q * torch.sin(i[:, None] * self.frequency_Q + self.angle_Q)
        K_waves = self.size_K * torch.sin(j[:, None] * self.frequency_K + self.angle_K)
        return Q_waves @ K_waves.T                    # the egg carton transformer, Theorem 2

    def forward(self, tokens, positions=None):
        if positions is None:
            positions = torch.arange(len(tokens)).float()
        x = self.token(tokens)                        # <-- no position added
        Q, K, V = self.W_Q(x), self.W_K(x), self.W_V(x)
        scores = Q @ K.T + self.position_score(positions, positions)   # <-- two separate terms
        return scores.softmax(dim=-1) @ V
```

**What is not claimed.** Nothing here says the position-score transformer learns faster or
better than a normal one. The comparison of the four trained models is being run; its
predictions were written first
([`PREDICTIONS-egg-carton-vs-regular.md`](PREDICTIONS-egg-carton-vs-regular.md)).

> **Key takeaway.** A normal transformer mixes the position into the token and lets one product do everything. The position-score transformer gives the position its own term in the score, and that term is a surface with a formula.

## 3. What was measured

All **measured** in [`egg_carton_vs_regular.ipynb`](egg_carton_vs_regular.ipynb)
(4000 steps, three seeds, two layers). The predictions were written first
([`PREDICTIONS-egg-carton-vs-regular.md`](PREDICTIONS-egg-carton-vs-regular.md)).
One of four holds.

| Prediction | Verdict | Number |
|---|---|---|
| V1. It reaches 0.95 on all three tasks on at least 2 of 3 seeds | **held** | 3 of 3 seeds on every task |
| V2. Median steps to 0.95 within a factor of 2 of the best regular model on every task | **failed**, on the slow side | 7 times slower on task A, 16 times on task B, 1.7 times on task C |
| V3. At length 96: learned below 0.10, rotary above 0.90, position-score below rotary by more than 0.10 | **failed**, in its first clause only | learned 0.49, rotary 0.997, position-score 0.50 |
| V4. Training makes a ridge along the diagonal `p − q = 5` | **failed** | no head on any seed is 2 standard deviations above the rest |

| Median steps to 0.95 accuracy (lower is better) | learned | sinusoidal | rotary | position-score |
|---|---|---|---|---|
| Task A | 100 | 200 | 400 | 700 |
| Task B | 100 | 200 | 100 | 1600 |
| Task C (sort) | 400 | 300 | 300 | 500 |

![Accuracy against training steps for the four models](egg-carton-vs-regular-accuracy.png)

- **It trains (V1 holds).** It passes 0.95 on every task on every seed and ends above 0.99.
- **It is slower (V2 fails).** I predicted no clear win and no clear loss. It is 7 times
  slower than the best regular model on task A and 16 times slower on task B.
- **It does not carry over to longer sequences (V3 fails; two of its three clauses hold).** Trained at length 48
  and tested at length 96 on task B: rotary 0.997, position-score 0.50, sinusoidal 0.56,
  learned 0.49. That the position-score model would fall well below rotary was predicted.
  That the learned model would be at chance was wrong.

![Accuracy at length 96](egg-carton-vs-regular-length.png)

- **Training does not turn the bumps into ridges (V4 fails).** The trained position score
  shows no ridge along the diagonal that task B needs, in any head, on any seed.

![Trained position-score surfaces](egg-carton-vs-regular-surfaces.png)

The title inside this figure uses the old name, "egg carton model". The surfaces of the run
were not saved, and a later run of the same seed did not repeat the saved curve step for step, so
the figure of the original run is kept.

**What to take from it.** On these three small tasks the position-score transformer is a
working model and a worse one than rotary: slower to train, and tied to the length it was
trained on. This is one model size and one recipe, not tuned for any of the four.

### Squeeze, depth and skips: the run was cut short

Predictions D1 to D4 ([`PREDICTIONS-position-score-dials.md`](PREDICTIONS-position-score-dials.md)), task B, one
seed, in [`position_score_dials.ipynb`](position_score_dials.ipynb). The notebook gave itself 270 seconds on a
shared laptop graphics card (the whole command took 6 minutes, over the five-minute cap). The first setting alone
took 210 seconds, and every setting after the third was cut at its first check, step 100.

| setting | steps to 0.95 (lower is better) | steps run | best accuracy |
|---|---|---|---|
| squeeze 0.25 | 2400 | 2400 | 0.960 |
| squeeze 1 | 900 | 900 | 0.959 |
| squeeze 4 | not reached | 500 (cut) | 0.409 |
| 1 layer; 4 layers; 4 layers without skips; 4 layers without norm | not reached | 100 (cut) | 0.08 to 0.15 |

**D1 to D4 are not tested.** D1 compares squeeze 4 with squeeze 0.25, and squeeze 4 was stopped long before the
2400 steps that squeeze 0.25 needed. Nothing was run long enough to say anything about depth, skips or
normalisation. What was **measured** is that squeeze 0.25 needed 2400 steps and squeeze 1 needed 900, one seed.

![Held-out accuracy against training step for the three squeeze settings on task B: squeeze 1 reaches 0.95 at step 900, squeeze 0.25 at step 2400, and squeeze 4 is cut by time at step 500 with accuracy 0.41.](position-score-dials.png)

## The four claims on this page

The model here is a trained stack: two layers, each with attention heads and a feed-forward block with a GELU,
skip connections and normalisation, on whole-number positions. It is the row of
[the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where the questions about depth are asked for the egg carton family.

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model; the cell then names the row where it is asked.

| Claim | Status | Why |
|---|---|---|
| Squeezed | open | The position part of every head's score is an egg carton over the two positions, and for that surface the claim is on the page [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page). For the output of the whole model nothing is stated. |
| Vanishes | open | As for Squeezed. On whole-number positions the claim is refuted for one head ([the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md#the-four-claims-on-this-page)). |
| Flat | open | Not stated for the whole model. |
| Warp | open | Not stated for the whole model. |
| Learns faster | open | The squeeze was varied once (one seed), but the run at squeeze 4 was cut by time, so the question of the column is not answered ([Section 3](#squeeze-depth-and-skips-the-run-was-cut-short)). Against regular transformers the model was slower, 7 times on task A and 16 times on task B ([Section 3](#3-what-was-measured), three seeds). |
| Double descent | open | Not measured on this page. |
| Robustness | open | Not measured on this page. |
| Spectral bias | open | Not measured. Training did not turn the bumps of the position score into the ridge that task B needs ([Section 3](#3-what-was-measured)), which is about what was learned and not about the order. |
| Benign overfitting | open | Not measured on this page. |
| Depth separation | open | Every run has two layers. No run compares depths. |
| Skip and norm | open | Every run has skip connections and normalisation before each block. No run is without them. |
| Weight decay | open | The recipe has no weight decay. |
| Flat minima | open | Not measured on this page. |
| Pruning | open | Not measured on this page. |
| Forgetting | open | Not measured on this page. |
| Edge of stability | open | The recipe has one learning rate and no schedule. The largest stable one is not looked for. |
| Same kernel | open | Not measured on this page. |

## Key takeaways

**The big picture.** The position-score transformer is a normal transformer whose position
enters as a separate egg carton term in the score. It is a relative of position biases
(**recollected**), not a frequency-domain model.

## Our contributions

No new result in the idea; the page adds a small comparison in which its model was the weaker one. What is added here is failed predictions and measured numbers.

- **Negative result.** The prediction of no clear win and no clear loss against regular transformers
  **failed**: the position-score model needed 7 times as many steps as the best regular one on task A and
  16 times as many on task B (three seeds).
- **Negative result.** The prediction that training would turn the bumps of the position score into the
  ridge along the diagonal that task B needs **failed**: no head on any seed showed one (three seeds).
- **New measurement.** Trained at length 48 and tested at length 96 on task B, accuracy was 0.997 with
  rotary positions, 0.56 with sinusoidal, 0.50 with the position score and 0.49 with learned positions
  (three seeds, two layers, one recipe). **measured**.
- **Known.** A position term added to the attention score, as in relative position biases (Shaw and
  others 2018), here a sum of waves in the two positions.

## Bibliography

- [@shaw2018relative]
