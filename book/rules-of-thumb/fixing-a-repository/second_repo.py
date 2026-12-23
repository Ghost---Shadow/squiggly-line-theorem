"""Functions of the trials on two more scripts of `pytorch/examples`; used by second_repositories.ipynb.

The models, the loss and the optimiser are the scripts' own, imported from the clone (`EXAMPLES`).
The one difference: the images are held in memory and shuffled there, in place of the
scripts' data loader, so the order of the batches is not the order the script would have.
"""
import contextlib
import importlib.util
import os
import sys
from pathlib import Path

import torch
import torch.nn.functional as F
from torchvision import datasets

EXAMPLES = Path(os.environ.get("EXAMPLES", "examples")).resolve()
DEVICE = "cpu"      # both networks are small; no graphics card is needed


def load_module(folder, name="main"):
    """Import `main.py` of one example, with its folder as the working directory and no arguments."""
    here, saved = os.getcwd(), sys.argv
    sys.argv = [f"{name}.py"]
    sys.path.insert(0, str(EXAMPLES / folder))
    os.chdir(EXAMPLES / folder)
    try:
        spec = importlib.util.spec_from_file_location(f"{folder}_{name}", EXAMPLES / folder / f"{name}.py")
        module = importlib.util.module_from_spec(spec)
        with contextlib.redirect_stdout(sys.stderr):
            spec.loader.exec_module(module)
        return module
    finally:
        sys.argv = saved
        os.chdir(here)


def load_images(train, mean=0.0, spread=1.0):
    data = datasets.MNIST(str(EXAMPLES / "data"), train=train, download=False)
    images = (data.data.unsqueeze(1).float() / 255 - mean) / spread
    return images.to(DEVICE), data.targets.to(DEVICE)


def run_hogwild(module, rate, seed, epochs=10, batch_size=64, momentum=0.5):
    """`mnist_hogwild` with one process: the test loss after every epoch."""
    images, labels = load_images(True, 0.1307, 0.3081)
    test_images, test_labels = load_images(False, 0.1307, 0.3081)
    torch.manual_seed(seed)
    model = module.Net().to(DEVICE)
    optimizer = torch.optim.SGD(model.parameters(), lr=rate, momentum=momentum)
    losses = []
    for _ in range(epochs):
        model.train()
        for index in torch.randperm(len(images), device="cpu").to(DEVICE).split(batch_size):
            optimizer.zero_grad()
            F.nll_loss(model(images[index]), labels[index]).backward()
            optimizer.step()
        model.eval()
        with torch.no_grad():
            losses.append(F.nll_loss(model(test_images), test_labels).item())
    return losses


def run_vae(module, warmup_steps, seed, epochs=10, batch_size=128, rate=1e-3):
    """`vae`: the test loss per image after every epoch, with a linear warm-up of `warmup_steps` steps."""
    images, _ = load_images(True)
    test_images, _ = load_images(False)
    torch.manual_seed(seed)
    model = module.VAE().to(DEVICE)
    optimizer = torch.optim.Adam(model.parameters(), lr=rate)
    step, losses = 0, []
    for _ in range(epochs):
        model.train()
        for index in torch.randperm(len(images)).to(DEVICE).split(batch_size):
            step += 1
            for group in optimizer.param_groups:
                group["lr"] = rate * min(1.0, step / warmup_steps) if warmup_steps else rate
            optimizer.zero_grad()
            reconstruction, mean, log_variance = model(images[index])
            module.loss_function(reconstruction, images[index], mean, log_variance).backward()
            optimizer.step()
        model.eval()
        with torch.no_grad():
            total = sum(module.loss_function(*model_and_target(model, part)).item()
                        for part in test_images.split(batch_size))
        losses.append(total / len(test_images))
    return losses


def model_and_target(model, images):
    reconstruction, mean, log_variance = model(images)
    return reconstruction, images, mean, log_variance
