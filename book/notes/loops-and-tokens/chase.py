"""The pointer-chasing task and a very small transformer, for the two notebooks of this folder.

Functions and classes only. The CPU is named: nothing here moves to a graphics card.

A table of NODES pairs "node, next node" is written in a random order, one position for each pair (the
two embeddings added), then the start node. The answer is the node reached after `hops` hops along the
table. In the first version each node of the table had its own position, and no model learned even one
hop in the steps allowed.
"""
import math

import torch
from torch import nn
import torch.nn.functional as F

DEVICE = torch.device("cpu")
NODES = 8
WIDTH, HEADS, CHANNELS = 64, 4, 8
LENGTH = NODES + 1 + 8              # table, start, up to 8 written hops
VOCAB = NODES + 4                   # the nodes, and one token per hop count for the direct model
NOTHING = VOCAB                     # "no next node": every position that is not a pair of the table


def single(tokens):
    """Positions that hold one node or one hop count, as (node, NOTHING)."""
    return torch.stack([tokens, torch.full_like(tokens, NOTHING)], -1)


def make_tables(batch, hops, generator):
    """Tokens of the table and the start, and the chain of nodes visited (batch, hops)."""
    nodes = NODES
    order = torch.rand(batch, nodes, generator=generator).argsort(1)      # order of the pairs
    ring = torch.rand(batch, nodes, generator=generator).argsort(1)       # one cycle through all nodes
    successor = torch.empty_like(ring).scatter_(1, ring, ring.roll(-1, 1))
    pairs = torch.stack([order, successor.gather(1, order)], 2)
    start = torch.randint(0, nodes, (batch, 1), generator=generator)
    chain, node = [], start
    for _ in range(hops):
        node = successor.gather(1, node)
        chain.append(node)
    return torch.cat([pairs, single(start)], 1), torch.cat(chain, 1)


class Block(nn.Module):
    """One attention layer and one feed-forward layer. `scheme` says how positions enter the scores."""

    def __init__(self, scheme, causal):
        super().__init__()
        self.scheme, self.causal = scheme, causal
        self.first_norm, self.second_norm = nn.LayerNorm(WIDTH), nn.LayerNorm(WIDTH)
        self.qkv, self.out = nn.Linear(WIDTH, 3 * WIDTH), nn.Linear(WIDTH, WIDTH)
        self.feed = nn.Sequential(nn.Linear(WIDTH, 2 * WIDTH), nn.GELU(), nn.Linear(2 * WIDTH, WIDTH))
        if scheme == "egg carton":
            low, high = math.log(2 * math.pi / 64), math.log(math.pi)
            for name in ["query", "key"]:
                self.register_buffer(f"{name}_frequency", torch.exp(low + (high - low) * torch.rand(HEADS, CHANNELS)))
                setattr(self, f"{name}_size", nn.Parameter(0.7 * torch.randn(HEADS, CHANNELS)))
                setattr(self, f"{name}_angle", nn.Parameter(2 * math.pi * torch.rand(HEADS, CHANNELS)))

    def position_score(self, length):
        at = torch.arange(length, dtype=torch.float32)[None, :, None]
        wave = lambda name: getattr(self, f"{name}_size")[:, None, :] * torch.sin(
            getattr(self, f"{name}_frequency")[:, None, :] * at + getattr(self, f"{name}_angle")[:, None, :])
        return wave("query") @ wave("key").transpose(1, 2)

    def forward(self, hidden):
        batch, length, _ = hidden.shape
        parts = self.qkv(self.first_norm(hidden)).view(batch, length, 3, HEADS, WIDTH // HEADS)
        query, key, value = parts.permute(2, 0, 3, 1, 4)
        scores = query @ key.transpose(-1, -2) / math.sqrt(WIDTH // HEADS)
        if self.scheme == "egg carton":
            scores = scores + self.position_score(length)
        if self.causal:
            scores = scores.masked_fill(torch.ones(length, length, dtype=torch.bool).triu(1), float("-inf"))
        mixed = (scores.softmax(-1) @ value).transpose(1, 2).reshape(batch, length, WIDTH)
        hidden = hidden + self.out(mixed)
        return hidden + self.feed(self.second_norm(hidden))


class Model(nn.Module):
    """`blocks` blocks, block i run `counts[i]` times (the counts can be changed at test time)."""

    def __init__(self, scheme, blocks, causal=False):
        super().__init__()
        self.scheme = scheme
        self.token = nn.Embedding(VOCAB, WIDTH)
        self.follower = nn.Embedding(VOCAB + 1, WIDTH, padding_idx=NOTHING)
        self.position = nn.Embedding(LENGTH, WIDTH) if scheme == "learned" else None
        self.blocks = nn.ModuleList(Block(scheme, causal) for _ in range(blocks))
        self.norm, self.read = nn.LayerNorm(WIDTH), nn.Linear(WIDTH, VOCAB)

    def embed(self, tokens):
        hidden = self.token(tokens[..., 0]) + self.follower(tokens[..., 1])
        if self.position is not None:
            hidden = hidden + self.position.weight[: tokens.shape[1]]
        return hidden

    def forward(self, tokens, counts):
        hidden = self.embed(tokens)
        for block, count in zip(self.blocks, counts):
            for _ in range(count):
                hidden = block(hidden)
        return self.read(self.norm(hidden))


def train(model, make_step, steps, seed, rate=2e-3):
    """`make_step(generator)` gives (tokens, counts, targets); a target of -1 is not scored."""
    torch.manual_seed(seed)
    generator = torch.Generator().manual_seed(seed)
    optimiser = torch.optim.AdamW(model.parameters(), lr=rate, weight_decay=0.01)
    schedule = torch.optim.lr_scheduler.LambdaLR(
        optimiser, lambda s: min(1.0, (s + 1) / 200) * 0.5 * (1 + math.cos(math.pi * s / steps)))
    history = []
    for step in range(steps):
        tokens, counts, targets = make_step(generator)
        loss = F.cross_entropy(model(tokens, counts).flatten(0, 1), targets.flatten(), ignore_index=-1)
        optimiser.zero_grad()
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
        optimiser.step()
        schedule.step()
        history.append(loss.item())
    return history
