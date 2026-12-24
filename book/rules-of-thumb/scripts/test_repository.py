"""Checks of `calculate.py repository` and of probe.py. Every expected number is worked out by hand.

    python test_repository.py
"""

import json
import subprocess
import sys
import tempfile
import warnings
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import torch
from torch import nn

import probe

problems = []


def run_check(name, passed, got):
    print(f"{'ok  ' if passed else 'FAIL'} {name}: got {got}")
    if not passed:
        problems.append(name)


def run_tool(settings, *flags):
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "settings.json"
        path.write_text(json.dumps(settings), encoding="utf-8")
        return subprocess.run([sys.executable, str(HERE / "calculate.py"), "repository", str(path), *flags],
                              capture_output=True, text=True)


def get_entries(settings):
    """The entries as a list, or an empty one (with the message printed) if the tool failed."""
    done = run_tool(settings)
    if done.returncode != 0:
        print(done.stderr)
        return []
    return json.loads(done.stdout)


def get_one(entries, hyperparameter, rule=None):
    for entry in entries:
        if entry["hyperparameter"] == hyperparameter and (rule is None or entry["rule"] == rule):
            return entry
    return {"new": None, "rule": None, "formula": "", "needs": ""}


def is_close(value, expected, tolerance=1e-4):
    return isinstance(value, (int, float)) and abs(value - expected) <= tolerance * abs(expected)


# ---- the probes ----

def run_sharpness_checks():
    # y = w . x, mean squared error over 4 rows: the Hessian is (2/4) X'X.
    # X = (1,1), (1,-1), (2,2), (1,-1): X'X = [[1+1+4+1, 1-1+4-1], [3, 7]] = [[7,3],[3,7]],
    # so H = [[3.5,1.5],[1.5,3.5]], with eigenvalues 5 and 2.
    rows = torch.tensor([[1.0, 1.0], [1.0, -1.0], [2.0, 2.0], [1.0, -1.0]], dtype=torch.float64)
    targets = torch.tensor([[1.0], [0.0], [2.0], [-1.0]], dtype=torch.float64)
    model = nn.Linear(2, 1, bias=False).double()
    batches = [(rows[:2], targets[:2]), (rows[2:], targets[2:])]
    exact = torch.linalg.eigvalsh(2 / 4 * rows.T @ rows).max().item()
    sharpness = probe.get_sharpness(model, nn.MSELoss(), batches)
    run_check("eigvalsh of the Hessian written by hand is 5", is_close(exact, 5.0, 1e-9), exact)
    run_check("get_sharpness agrees with eigvalsh to 1%", is_close(sharpness, exact, 0.01), sharpness)
    run_check("get_sharpness sets the training mode back", model.training, model.training)

    # loss = mean over the 2 rows of t * out^2 with the rows the identity and t = (1, -3):
    # loss = (w1^2 - 3 w2^2) / 2, H = diag(1, -3). The largest eigenvalue is 1, the largest in size -3.
    saddle = probe.get_sharpness(nn.Linear(2, 1, bias=False).double(), lambda out, t: (t * out ** 2).mean(),
                                 [(torch.eye(2, dtype=torch.float64),
                                   torch.tensor([[1.0], [-3.0]], dtype=torch.float64))])
    run_check("get_sharpness gives the largest eigenvalue, not the largest in size", is_close(saddle, 1.0, 0.01), saddle)


def run_other_probe_checks():
    linear = nn.Linear(3, 3, bias=False)
    with torch.no_grad():
        linear.weight.copy_(2 * torch.eye(3))
    batch = torch.tensor([[1.0, -2.0, 3.0]])
    gains = probe.get_layer_gains(nn.Sequential(linear), (batch, None))
    run_check("get_layer_gains of 2 x identity is 2", len(gains) == 1 and is_close(gains[0][1], 2.0), gains)

    # input (1,-1), size 1; 2 x identity gives (2,-2); ReLU gives (2,0), size sqrt(2)
    double = nn.Linear(2, 2, bias=False)
    with torch.no_grad():
        double.weight.copy_(2 * torch.eye(2))
    gains = probe.get_layer_gains(nn.Sequential(double, nn.ReLU(inplace=True)), torch.tensor([[1.0, -1.0]]))
    run_check("get_layer_gains takes the output of the activation", len(gains) == 1
              and is_close(gains[0][1], 2 ** 0.5), gains)

    # weights 1 and -1: for positive inputs the second unit is always zero; a negative input wakes it
    split = nn.Linear(1, 2, bias=False)
    with torch.no_grad():
        split.weight.copy_(torch.tensor([[1.0], [-1.0]]))
    model = nn.Sequential(split, nn.ReLU())
    share = probe.get_dead_unit_share(model, [torch.tensor([[1.0], [2.0]]), torch.tensor([[3.0]])])
    run_check("get_dead_unit_share: one of two units dead", share == 0.5, share)
    share = probe.get_dead_unit_share(model, [torch.tensor([[1.0]]), torch.tensor([[-1.0]])])
    run_check("get_dead_unit_share: alive for some batch is alive", share == 0.0, share)

    # a convolution of two channels with weights 1 and -1 on a positive image: one channel of two dead
    convolution = nn.Conv2d(1, 2, 1, bias=False)
    with torch.no_grad():
        convolution.weight.copy_(torch.tensor([1.0, -1.0]).reshape(2, 1, 1, 1))
    image = torch.tensor([[[[1.0, 0.0], [2.0, 3.0]]]])   # one zero pixel must not count as a dead unit
    share = probe.get_dead_unit_share(nn.Sequential(convolution, nn.ReLU()), [image])
    run_check("get_dead_unit_share: a unit of a convolution is a channel", share == 0.5, share)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore")
        share = probe.get_dead_unit_share(nn.Sequential(nn.Linear(2, 2)), [torch.ones(1, 2)])
    run_check("get_dead_unit_share without nn.ReLU is None", share is None, share)

    # (3^2 + 4^2) / 2 = 12.5
    size = probe.get_feature_size(nn.Sequential(nn.Identity(), nn.Dropout(0.5)), torch.tensor([[3.0, 4.0]]))
    run_check("get_feature_size of (3, 4) is 12.5", is_close(size, 12.5), size)

    count = probe.count_parameters(nn.Linear(3, 2))   # 3 x 2 weights and 2 biases
    run_check("count_parameters of Linear(3, 2) is 8", count == 8, count)


# ---- the report ----

def run_learning_rate_checks():
    # ceiling = 2 * (1 + 0.9) / 76 = 3.8 / 76 = 0.05; half 0.025; a quarter 0.0125
    base = {"optimizer": "sgd", "momentum": 0.9, "sharpness_at_start": 76, "sharpness_after_start": 40,
            "warmup_steps": 0}
    # ceiling after the start = 2 * 1.9 / 40 = 0.095; 0.1 is above it: half of it is 0.0475 (O1).
    # 0.0475 is below the ceiling of the start, 0.05, so no warm-up is added.
    entries = get_entries({**base, "learning_rate": 0.1})
    entry = get_one(entries, "learning_rate")
    run_check("0.1 is above the ceiling 0.095 of the run under way: 0.0475 by O1",
              is_close(entry["new"], 0.0475) and entry["rule"] == "O1" and "= 0.095" in entry["formula"],
              (entry["new"], entry["rule"], entry["formula"]))
    warmup = get_one(entries, "warmup_steps")
    run_check("the new rate 0.0475 is below the ceiling of the start: no warm-up", warmup["new"] == "left as it was",
              (warmup["new"], warmup["formula"]))
    run_check("O1 and O3 come first", [e["rule"] for e in entries[:2]] == ["O1", "O3"],
              [e["rule"] for e in entries])
    # 0.07 is above the ceiling of the start (0.05) and below the one after it (0.095): keep it, warm up
    entries = get_entries({**base, "learning_rate": 0.07})
    entry, warmup = get_one(entries, "learning_rate"), get_one(entries, "warmup_steps")
    run_check("0.07 is above the ceiling of the start only: left, with a warm-up that starts below 0.025",
              entry["new"] == "left as it was" and entry["rule"] == "O1" and warmup["new"] == "add a warm-up"
              and "below 0.025" in warmup["formula"], (entry["new"], warmup["new"], warmup["formula"]))
    # the start alone, sharpness 76: ceiling 0.05, 0.1 is above it, half is 0.025
    entry = get_one(get_entries({"optimizer": "sgd", "momentum": 0.9, "sharpness_at_start": 76,
                                 "learning_rate": 0.1}), "learning_rate")
    run_check("the start alone: not decided, asks for the sharpness after the start",
              entry["new"] == "not decided by the rules" and "sharpness_after_start" in entry.get("needs", ""),
              (entry["new"], entry["rule"], entry["formula"]))

    for rate, expected, rule in ((0.001, 0.025, "O2"), (0.03, "left as it was", "O2"),
                                 (0.05, "left as it was", "O2"), (0.0125, "left as it was", "O2")):
        entry = get_one(get_entries({**base, "learning_rate": rate}), "learning_rate")
        matched = entry["new"] == expected if isinstance(expected, str) else is_close(entry["new"], expected)
        run_check(f"learning rate {rate} gives {expected} by {rule}", matched and entry["rule"] == rule,
                  (entry["new"], entry["rule"]))

    entry = get_one(get_entries({"optimizer": "sgd", "momentum": 0.9, "learning_rate": 0.1}), "learning_rate")
    run_check("no sharpness: not decided, needs it",
              entry["new"] == "not decided by the rules" and "sharpness_at_start" in entry.get("needs", "")
              and "probe.get_sharpness" in entry.get("needs", ""), (entry["new"], entry.get("needs")))
    entry = get_one(get_entries({"optimizer": "sgd", "learning_rate": 0.1, "sharpness_at_start": 76}),
                    "learning_rate")
    run_check("no momentum: not decided, needs it",
              entry["new"] == "not decided by the rules" and "momentum" in entry.get("needs", ""),
              (entry["new"], entry.get("needs")))


def run_rest_checks():
    entries = get_entries({"optimizer": "adam", "weight_decay": 0.01, "learning_rate": 0.001})
    optimizer, rate = get_one(entries, "optimizer"), get_one(entries, "learning_rate")
    run_check("adam with weight decay becomes adamw by O5",
              optimizer["new"] == "adamw" and optimizer["rule"] == "O5", (optimizer["new"], optimizer["rule"]))
    run_check("the learning rate of adam is not decided (O6)",
              rate["new"] == "not decided by the rules" and rate["rule"] == "O6", (rate["new"], rate["rule"]))

    entry = get_one(get_entries({"stops_on_held_out_data": False, "steps": 100}), "steps", "T3")
    run_check("not stopping on held-out data: T3 asks for it",
              str(entry["new"]).startswith("set data aside"), entry["new"])

    entry = get_one(get_entries({"parameters": 1000, "train_examples": 100, "outputs": 10}), "parameters")
    run_check("1000 parameters for 100 x 10 numbers is near the threshold (S1)",
              entry["new"] == "not decided by the rules" and entry["rule"] == "S1"
              and "from 500 to 2000 parameters" in entry["formula"], (entry["new"], entry["formula"]))

    # a clipped run above the ceiling 2 / 4 = 0.5: O1 is for steps that are not clipped
    clipped = {"learning_rate": 1.0, "optimizer": "sgd", "momentum": 0, "sharpness_after_start": 4.0, "clip_norm": 0.25}
    rate = get_one(get_entries(clipped), "learning_rate")
    run_check("clipped and above the ceiling, share not measured: asks for clipped_share",
              rate["new"] == "not decided by the rules" and "clipped_share" in rate.get("needs", ""), rate)
    rate = get_one(get_entries({**clipped, "clipped_share": 0.41}), "learning_rate")
    run_check("41% of the steps clipped: the rate is not decided, step length 1.0 * 0.25 = 0.25",
              rate["new"] == "not decided by the rules" and "= 0.25 whatever" in rate["formula"], rate["formula"])
    warm = get_one(get_entries({**clipped, "clipped_share": 0.41, "warmup_steps": 0, "sharpness_at_start": 4.0}), "warmup_steps")
    run_check("41% of the steps clipped: no warm-up is added either",
              warm["new"] == "not decided by the rules", warm["new"])
    rate = get_one(get_entries({**clipped, "clipped_share": 0.05}), "learning_rate")
    run_check("5% of the steps clipped: O1 is applied, half the ceiling 0.25, the sum falls by 0.25",
              rate["new"] == 0.25 and "factor 0.25" in rate["formula"], (rate["new"], rate["formula"]))
    entries = get_entries({"learning_rate": 20, "optimizer": "sgd", "momentum": 0, "sharpness_after_start": 0.12,
                           "warmup_steps": 0, "sharpness_at_start": 0.12, "recurrent": True})
    run_check("a recurrent model: the rate and the warm-up are not decided",
              all(get_one(entries, key)["new"] == "not decided by the rules" for key in ("learning_rate", "warmup_steps")),
              [(entry["hyperparameter"], entry["new"]) for entry in entries])
    rate = get_one(get_entries({"learning_rate": 1.0, "optimizer": "adadelta"}), "learning_rate")
    run_check("Adadelta: not decided, and not with the reason of Adam",
              rate["new"] == "not decided by the rules" and rate["rule"] == "O1", (rate["rule"], rate["label"]))
    entry = get_one(get_entries({"parameters": 3000, "train_examples": 100, "outputs": 10}), "parameters")
    run_check("3000 parameters for 1000 numbers is left", entry["new"] == "left as it was", entry["new"])

    # 100 steps at 0.1, 100 at 0.01, 50 at 0.001: 10 + 1 + 0.05 = 11.05; 1 / 11.05 = 0.0904977
    # with 20 steps of warm-up: 11.05 - 0.1 * 20 / 2 = 10.05; 1 / 10.05 = 0.0995025
    step = {"optimizer": "sgd", "learning_rate": 0.1, "steps": 250, "schedule": "step", "schedule_factor": 0.1,
            "schedule_every": 100, "weight_decay": 0.0005, "clip_norm": 2, "momentum": 0}
    for warmup, total, floor in ((0, "11.05", "0.0904977"), (20, "10.05", "0.0995025")):
        entry = get_one(get_entries({**step, "warmup_steps": warmup}), "weight_decay")
        run_check(f"step schedule, warm-up {warmup}: the sum is {total}, the floor {floor}",
                  f"= {total};" in entry["formula"] and floor in entry["formula"], entry["formula"])
    # clip 2 times the sum 11.05 = 22.1; with momentum 0.9 the velocity reaches 10 times the limit: 221
    for momentum, farthest in ((0, "= 22.1"), (0.9, "= 221")):
        entry = get_one(get_entries({**step, "warmup_steps": 0, "momentum": momentum}), "clip_norm")
        run_check(f"clip_norm with momentum {momentum}: travel {farthest}",
                  entry["new"] == "left as it was" and entry["formula"].endswith(farthest), entry["formula"])

    # 0.5 * 0.2 / 0.8 = 0.125
    entry = get_one(get_entries({"dropout": 0.2, "feature_size": 0.5}), "dropout")
    run_check("dropout 0.2 with feature size 0.5 acts as weight decay 0.125",
              "= 0.125" in entry["formula"], entry["formula"])

    # 0.5^4 = 0.0625 is below one half; 1.1^4 = 1.4641 is inside
    for gain, expected in ((0.5, "initialise"), (1.1, "left as it was")):
        entry = get_one(get_entries({"normalisation": "none", "layer_gains": [["a", gain]] * 4}), "initialisation")
        run_check(f"four layer gains of {gain}: {expected}", str(entry["new"]).startswith(expected), entry["new"])

    entry = get_one(get_entries({"loss": "cross_entropy", "weight_decay": 0, "dropout": 0, "label_smoothing": 0}),
                    "label_smoothing")
    run_check("cross-entropy with no floor: add label smoothing", entry["new"] == "add label smoothing",
              entry["new"])

    # a cosine schedule that falls to zero after the warm-up: 0.1 * 250 / 2 = 12.5 with or without warm-up
    for warmup in (0, 20):
        entry = get_one(get_entries({"optimizer": "sgd", "learning_rate": 0.1, "steps": 250, "schedule": "cosine",
                                     "weight_decay": 0.0005, "warmup_steps": warmup}), "weight_decay")
        run_check(f"cosine schedule, warm-up {warmup}: the sum is 12.5", "= 12.5;" in entry["formula"],
                  entry["formula"])

    entry = get_one(get_entries({"augmentation": True}), "augmentation")
    run_check("augmentation is not decided", entry["new"] == "not decided by the rules", entry["new"])
    entry = get_one(get_entries({"batch_size": 64, "read_from": {"batch_size": "main.py:12"}}), "batch_size")
    run_check("read_from is given back with the entry", entry.get("read_from") == "main.py:12", entry)

    done = run_tool({"learning_rate": 0.1, "learnig_rate": 0.1})
    run_check("an unknown key is an error that names it",
              done.returncode != 0 and "unknown key: 'learnig_rate'" in done.stderr,
              (done.returncode, done.stderr.strip()))

    done = run_tool({"optimizer": "sgd", "momentum": 0.9, "learning_rate": 0.1, "sharpness_after_start": 76}, "--text")
    run_check("--text prints a table", done.returncode == 0 and done.stdout.startswith("hyperparameter")
              and "0.025" in done.stdout, done.stdout.splitlines()[:1] or done.stderr)


def run_architecture_checks():
    """The entries that come from the page "Real architectures"; every number worked out by hand."""
    def get_one(settings, key):
        return next((entry for entry in get_entries(settings) if entry["hyperparameter"] == key), {})

    entry = get_one({"optimizer": "adamw", "warmup_steps": 0, "learning_rate": 0.001, "parameters": 1000000},
                    "warmup_steps")
    run_check("O14 adds a warm-up of 2 / (1 - 0.999) = 2000 steps to AdamW", entry.get("new") == 2000
              and entry.get("rule") == "O14", entry.get("new"))
    entry = get_one({"optimizer": "adam", "warmup_steps": 500, "adam_beta2": 0.98}, "warmup_steps")
    run_check("O14 leaves a run that has a warm-up", entry.get("new") == "left as it was", entry.get("new"))
    entry = get_one({"residual_blocks": 50, "residual_branch_slope": 0.1, "normalisation": "none"},
                    "residual_branch_scale")
    run_check("A16: 50 blocks of slope 0.1 are 5 over a budget of 1, so the scale is 0.2",
              isinstance(entry.get("new"), float) and abs(entry["new"] - 0.2) < 1e-12, entry.get("new"))
    entry = get_one({"residual_blocks": 50, "residual_branch_slope": 0.1, "normalisation": "batch"},
                    "residual_branch_scale")
    run_check("A16 leaves a stack with a normalisation", entry.get("new") == "left as it was", entry.get("new"))
    entry = get_one({"residual_blocks": 8, "residual_branch_slope": 0.1, "normalisation": "none"},
                    "residual_branch_scale")
    run_check("A16 leaves a stack within its budget (8 * 0.1 = 0.8)", entry.get("new") == "left as it was",
              entry.get("new"))
    entry = get_one({"lora_rank": 4, "lora_needed_rank": 8}, "lora_rank")
    run_check("F11 raises a rank of 4 to the measured 8", entry.get("new") == 8, entry.get("new"))
    entry = get_one({"lora_rank": 16, "lora_needed_rank": 8}, "lora_rank")
    run_check("F11 leaves a rank of 16 against a measured 8", entry.get("new") == "left as it was", entry.get("new"))
    entry = get_one({"lora_rank": 16, "lora_used_rank": 8}, "lora_rank")
    run_check("F11 leaves a rank of 16 of which the trained adapter uses 8", entry.get("new") == "left as it was",
              entry.get("new"))
    entry = get_one({"lora_rank": 8, "lora_used_rank": 8}, "lora_rank")
    run_check("F11 doubles a rank of 8 that the trained adapter uses up", entry.get("new") == 16, entry.get("new"))
    entry = get_one({"heads": 64, "embedding_size": 64}, "heads")
    run_check("X12 leaves 64 heads at width 64 and says a head of size one ranks one way",
              entry.get("new") == "left as it was" and "one order" in entry.get("formula", ""), entry.get("new"))
    entry = get_one({"heads": 8, "embedding_size": 64}, "heads")
    run_check("X12 leaves 8 heads at width 64 and names the rank 8", entry.get("new") == "left as it was"
              and "at most 8" in entry.get("formula", ""), entry.get("new"))
    entry = get_one({"heads": 7, "embedding_size": 64}, "heads")
    run_check("X12 does not decide 7 heads at width 64", entry.get("new") == "not decided by the rules",
              entry.get("new"))
    entry = get_one({"norm_placement": "pre", "final_norm": False, "residual_blocks": 12}, "final_norm")
    run_check("X13 adds a final normalisation to a pre-norm stack", entry.get("new") is True, entry.get("new"))
    entry = get_one({"norm_placement": "post", "final_norm": False}, "final_norm")
    run_check("X13 leaves a post-norm stack", entry.get("new") == "left as it was", entry.get("new"))
    entry = get_one({"conv_kernel_sizes": [3, 3, 3], "object_size": 15, "reads_all_positions": True},
                    "conv_kernel_sizes")
    run_check("A17 does not fire when a later layer reads every position",
              entry.get("new") == "left as it was", entry.get("new"))
    entry = get_one({"conv_kernel_sizes": [3, 3, 3], "object_size": 15}, "conv_kernel_sizes")
    run_check("A17 does not decide a short window without knowing what follows",
              entry.get("new") == "not decided by the rules", entry.get("new"))
    entry = get_one({"residual_blocks": 50, "residual_branch_slope": 0.1, "normalisation": "none",
                     "optimizer": "adam"}, "residual_branch_scale")
    run_check("A16 does not change a stack under Adam", entry.get("new") == "not decided by the rules",
              entry.get("new"))
    entry = get_one({"conv_kernel_sizes": [3, 3, 3], "object_size": 15, "reads_all_positions": False},
                    "conv_kernel_sizes")
    run_check("A17: three kernels of 3 see 7 positions, 15 needs 4 more layers",
              "window = 1 + sum of (kernel - 1) * dilation * jump = 7 " in entry.get("formula", "")
              and str(entry.get("new", "")).startswith("4 more"), entry.get("new"))
    entry = get_one({"conv_kernel_sizes": [3, 3, 3], "conv_dilations": [1, 2, 4], "object_size": 15},
                    "conv_kernel_sizes")
    run_check("A17: dilations 1, 2, 4 give 1 + 2 + 4 + 8 = 15", entry.get("new") == "left as it was"
              and "= 15 " in entry.get("formula", ""), entry.get("new"))
    entry = get_one({"conv_kernel_sizes": [3, 3, 3], "conv_strides": [2, 2, 1], "object_size": 15},
                    "conv_kernel_sizes")
    run_check("A17: strides 2, 2, 1 give 1 + 2 + 4 + 8 = 15", entry.get("new") == "left as it was"
              and "= 15 " in entry.get("formula", ""), entry.get("new"))
    done = run_tool({"conv_kernel_sizes": [3, 0]})
    run_check("a kernel size of zero is refused", done.returncode != 0, done.stderr.strip()[:60])

    torch.manual_seed(0)
    stretch = torch.diag(torch.tensor([3.0, 1.0, 0.5]))
    slope = probe.get_slope_estimate(lambda x: x @ stretch, torch.randn(4, 3), iteration_count=60)
    run_check("the slope estimate of a map that stretches by 3, 1 and 0.5 is 3", abs(slope - 3) < 1e-3, slope)

    class HalfBlock(nn.Module):
        def forward(self, stream):
            return stream + 0.5 * torch.tanh(stream)

    slopes = probe.get_residual_branch_slopes([HalfBlock(), HalfBlock()], torch.zeros(2, 3))
    run_check("the branch 0.5 * tanh has slope 0.5 at zero", abs(slopes[0] - 0.5) < 1e-6, slopes)
    left, right = torch.randn(6, 2), torch.randn(2, 5)
    old_weight = torch.randn(6, 5)
    rank = probe.get_rank_of_change(old_weight, old_weight + left @ right, share=0.999999)
    run_check("a change made of two columns has rank 2", rank == 2, rank)
    run_check("no change has rank 0", probe.get_rank_of_change(old_weight, old_weight) == 0, 0)
    stack = nn.Sequential(nn.Conv1d(1, 1, 3, padding=1), nn.Conv1d(1, 1, 3, padding=2, dilation=2))
    for layer in stack:
        nn.init.constant_(layer.weight, 1.0)
    window = probe.get_measured_window(stack, torch.randn(1, 1, 31))
    run_check("a kernel of 3 and a dilated kernel of 3 see 1 + 2 + 4 = 7 positions", window == 7, window)


def run_near_and_recurrent_checks():
    # 1,199,882 parameters over 60,000 * 10 numbers is 1.9998 against a threshold of 2
    entries = get_entries({"parameters": 1199882, "train_examples": 60000, "outputs": 10})
    entry = get_one(entries, "parameters")
    run_check("a size at 1.9998 against 2 is named as near the threshold", "near_threshold" in entry,
              entry.get("near_threshold"))
    entry = get_one(get_entries({"parameters": 10, "train_examples": 60000, "outputs": 10}), "parameters")
    run_check("a size far below the threshold is not named", "near_threshold" not in entry, entry.get("new"))
    entry = get_one(get_entries({"activation": "relu", "dead_unit_share": 0.116}), "activation")
    run_check("a dead share of 0.116 against 0.1 is named as near", "near_threshold" in entry, entry.get("new"))
    entry = get_one(get_entries({"activation": "relu", "dead_unit_share": 0.4}), "activation")
    run_check("a dead share of 0.4 is not named", "near_threshold" not in entry, entry.get("new"))
    entry = get_one(get_entries({"recurrent": True, "normalisation": "none", "layer_gains": [3.0, 3.0]}),
                    "initialisation")
    run_check("A1 is not decided for a recurrent model", entry.get("new") == "not decided by the rules",
              entry.get("new"))

    torch.manual_seed(0)
    recurrent = nn.LSTM(4, 5, 3, dropout=0.5)
    recurrent.eval()
    inputs = torch.randn(7, 2, 4)
    outputs = probe.get_recurrent_layer_outputs(recurrent, inputs)
    with torch.no_grad():
        whole = recurrent(inputs)[0]
    run_check("the layers run one at a time give the output of the whole LSTM",
              len(outputs) == 3 and torch.allclose(outputs[-1], whole, atol=1e-6), (outputs[-1] - whole).abs().max().item())

    class Wrapped(nn.Module):
        def __init__(self):
            super().__init__()
            self.rnn = recurrent

        def forward(self, values):
            return self.rnn(values)[0]

    sizes = probe.get_recurrent_sizes(Wrapped(), inputs)
    expected = (outputs[0].pow(2).mean().item() + outputs[1].pow(2).mean().item()) / 2
    run_check("the features under the dropout inside an LSTM are those of all layers but the last",
              is_close(sizes["rnn"]["inner_feature_size"], expected, 1e-5) and len(sizes["rnn"]["gains"]) == 3,
              sizes["rnn"]["inner_feature_size"])


run_sharpness_checks()
run_other_probe_checks()
run_near_and_recurrent_checks()
run_learning_rate_checks()
run_rest_checks()
run_architecture_checks()
print(f"problems: {len(problems)}")
sys.exit(1 if problems else 0)
