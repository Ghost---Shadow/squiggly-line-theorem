"""`mnist/main.py` of `pytorch/examples` with one of the four changes of trial A at a time.

Used by one_change.ipynb. The network, the loss, Adadelta and the step schedule are the script's; the
images are held on the graphics card and shuffled there, in place of its data loader.
"""
import os
from pathlib import Path

import torch
import torch.nn.functional as F
from torch import nn
from torchvision import datasets

EXAMPLES = Path(os.environ.get("EXAMPLES", "examples")).resolve()
CHANGES = ("as it was", "t3", "width", "he", "leaky", "all four")


class Net(nn.Module):
    def __init__(self, change):
        super().__init__()
        width = 256 if change in ("width", "all four") else 128
        self.relu = F.leaky_relu if change in ("leaky", "all four") else F.relu
        self.conv1 = nn.Conv2d(1, 32, 3, 1)
        self.conv2 = nn.Conv2d(32, 64, 3, 1)
        self.dropout1 = nn.Dropout(0.25)
        self.dropout2 = nn.Dropout(0.5)
        self.fc1 = nn.Linear(9216, width)
        self.fc2 = nn.Linear(width, 10)
        if change in ("he", "all four"):
            for layer in (self.conv1, self.conv2, self.fc1):
                nn.init.kaiming_normal_(layer.weight, a=0.01 if change == "all four" else 0,
                                        nonlinearity="leaky_relu" if change == "all four" else "relu")
                nn.init.zeros_(layer.bias)
            nn.init.zeros_(self.fc2.bias)

    def forward(self, x):
        x = self.relu(self.conv1(x))
        x = self.relu(self.conv2(x))
        x = self.dropout1(F.max_pool2d(x, 2))
        x = self.relu(self.fc1(torch.flatten(x, 1)))
        return F.log_softmax(self.fc2(self.dropout2(x)), dim=1)


def load_images(train):
    data = datasets.MNIST(str(EXAMPLES / "data"), train=train, download=False)
    return ((data.data.unsqueeze(1).float() / 255 - 0.1307) / 0.3081).cuda(), data.targets.cuda()


def measure(model, images, labels):
    """(mean loss, share right) in evaluation mode."""
    model.eval()
    with torch.no_grad():
        outputs = torch.cat([model(part) for part in images.split(1000)])
    return F.nll_loss(outputs, labels).item(), (outputs.argmax(1) == labels).float().mean().item()


def run(change, seed, epochs=14, batch_size=64):
    """The test loss and accuracy of the weights the run ends with (for t3, the kept weights)."""
    images, labels = load_images(True)
    test_images, test_labels = load_images(False)
    if change in ("t3", "all four"):
        held_images, held_labels = images[50000:], labels[50000:]
        images, labels = images[:50000], labels[:50000]
    torch.manual_seed(seed)
    model = Net(change).cuda()
    optimizer = torch.optim.Adadelta(model.parameters(), lr=1.0)
    scheduler = torch.optim.lr_scheduler.StepLR(optimizer, step_size=1, gamma=0.7)
    best, kept_epoch, history = float("inf"), epochs, []
    for epoch in range(1, epochs + 1):
        model.train()
        for index in torch.randperm(len(images)).cuda().split(batch_size):
            optimizer.zero_grad()
            F.nll_loss(model(images[index]), labels[index]).backward()
            optimizer.step()
        history.append(measure(model, test_images, test_labels)[0])
        if change in ("t3", "all four"):
            held = measure(model, held_images, held_labels)[0]
            if held < best:
                best, kept_epoch = held, epoch
                state = {key: value.clone() for key, value in model.state_dict().items()}
        print(f"{change} seed {seed} epoch {epoch}: test loss {history[-1]:.4f}", flush=True)
        scheduler.step()
    if change in ("t3", "all four"):
        model.load_state_dict(state)
    loss, accuracy = measure(model, test_images, test_labels)
    return {"loss": loss, "accuracy": accuracy, "kept_epoch": kept_epoch, "history": history}
