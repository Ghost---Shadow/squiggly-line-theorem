"""Measure what no file of a repository holds (the table "What has to be measured").

Functions only; nothing runs on import. Each takes the repository's own model and batches. A batch is
`(inputs, targets)`; the functions that need no targets also take the inputs alone. Each puts the model
in `eval()` mode for the measurement and sets every module back afterwards.
"""

import contextlib
import warnings

import torch
from torch import nn

ACTIVATIONS = (nn.ReLU, nn.ReLU6, nn.LeakyReLU, nn.PReLU, nn.RReLU, nn.ELU, nn.SELU, nn.CELU, nn.GELU,
               nn.SiLU, nn.Mish, nn.Tanh, nn.Sigmoid, nn.LogSigmoid, nn.Hardtanh, nn.Hardswish,
               nn.Hardsigmoid, nn.Softplus, nn.Softsign, nn.Tanhshrink)
CONVOLUTIONS = (nn.Conv1d, nn.Conv2d, nn.Conv3d, nn.ConvTranspose1d, nn.ConvTranspose2d, nn.ConvTranspose3d)


@contextlib.contextmanager
def run_in_eval_mode(model):
    """Dropout and batch statistics must not move during a measurement."""
    modes = [(module, module.training) for module in model.modules()]
    model.eval()
    try:
        yield
    finally:
        for module, mode in modes:
            module.training = mode


def get_inputs(batch):
    return batch[0] if isinstance(batch, (tuple, list)) else batch


def get_size(tensor):
    """The root of the mean square."""
    return tensor.detach().double().pow(2).mean().sqrt().item()


def count_parameters(model):
    """The number of trained numbers."""
    return sum(parameter.numel() for parameter in model.parameters() if parameter.requires_grad)


def get_sharpness(model, loss_fn, batches, iteration_count=30):
    """The largest eigenvalue of the Hessian of the mean loss over the batches, by power iteration.

    `loss_fn(model(inputs), targets)` must give the mean loss of one batch; batches count equally.
    Every operation of the model needs a second derivative (fused attention kernels have none).
    """
    parameters = [parameter for parameter in model.parameters() if parameter.requires_grad]
    generator = torch.Generator().manual_seed(0)
    start = [torch.randn(parameter.shape, dtype=torch.float64, generator=generator)
             .to(parameter.device, parameter.dtype) for parameter in parameters]

    def get_dot(first, second):
        return sum((one.double() * other.double()).sum().item() for one, other in zip(first, second))

    def get_hessian_product(vector):
        total = [torch.zeros_like(parameter) for parameter in parameters]
        for inputs, targets in batches:
            loss = loss_fn(model(inputs), targets)
            gradients = torch.autograd.grad(loss, parameters, create_graph=True, allow_unused=True)
            along = sum((gradient * part).sum() for gradient, part in zip(gradients, vector)
                        if gradient is not None)
            if not along.requires_grad:      # the loss is linear in the weights here
                continue
            products = torch.autograd.grad(along, parameters, allow_unused=True)
            for sum_so_far, product in zip(total, products):
                if product is not None:
                    sum_so_far += product / len(batches)
        return total

    def get_dominant(shift):
        """The eigenvalue of `Hessian - shift` that is largest in size, plus the shift."""
        vector = start
        eigenvalue = shift
        for _ in range(iteration_count):
            length = get_dot(vector, vector) ** 0.5
            vector = [part / length for part in vector]
            product = [one - shift * part for one, part in zip(get_hessian_product(vector), vector)]
            eigenvalue = get_dot(vector, product) + shift
            if get_dot(product, product) == 0:
                break
            vector = product
        return eigenvalue

    with run_in_eval_mode(model), torch.enable_grad():
        eigenvalue = get_dominant(0.0)
        # Power iteration finds the largest size. A negative one is the smallest eigenvalue, not the
        # largest; shifting by it makes every eigenvalue non-negative and the largest one dominant.
        if eigenvalue < 0:
            eigenvalue = get_dominant(eigenvalue)
    return float(eigenvalue)


def get_layer_gains(model, batch, activation=None):
    """For each Linear and Conv layer, in the order run: size of what comes out over size of what goes in.

    "Comes out" is the output of the first activation module run before the next such layer, or of the
    layer itself if none is. An activation called as a function (`F.relu`, `torch.tanh`) cannot be
    hooked: pass it as `activation` (for example `activation=torch.relu`) and it is applied to the
    output of every layer that no activation module follows, except the last layer run, which is
    measured alone. The last layer of a model usually has no activation, so leave its gain out of the
    product. Without `activation` such a layer is measured alone, which is too large for a ReLU layer.
    Pooling between two layers is in no gain. Layers not called as modules (inside
    `nn.MultiheadAttention`, `nn.LSTM`) are not seen, so a recurrent model has no gains here.
    Returns a list of `(name, gain)`.
    """
    records = []   # [name, input size, output size, output size without `activation`]
    waiting = [False]   # is the last layer still waiting for its activation?

    def get_layer_hook(name):
        def run_hook(module, inputs, output):
            # sizes are taken now, because an in-place activation overwrites the output
            after = output if activation is None else activation(output.detach().clone())
            records.append([name, get_size(inputs[0]), get_size(after), get_size(output)])
            waiting[0] = True
        return run_hook

    def run_activation_hook(module, inputs, output):
        if waiting[0]:
            records[-1][2] = get_size(output)
            waiting[0] = False

    handles = []
    for name, module in model.named_modules():
        if isinstance(module, (nn.Linear,) + CONVOLUTIONS):
            handles.append(module.register_forward_hook(get_layer_hook(name)))
        elif isinstance(module, ACTIVATIONS):
            handles.append(module.register_forward_hook(run_activation_hook))
    try:
        with run_in_eval_mode(model), torch.no_grad():
            model(get_inputs(batch))
    finally:
        for handle in handles:
            handle.remove()
    if activation is not None and records and waiting[0]:
        records[-1][2] = records[-1][3]      # the last layer run has no activation after it
    for name, input_size, _, _ in records:
        if input_size == 0:
            raise ValueError(f"the input of layer {name!r} is all zero, so it has no gain")
    return [(name, output_size / input_size) for name, input_size, output_size, _ in records]


def get_dead_unit_share(model, batches, relu_after_every_layer=False):
    """The share of the units of the `nn.ReLU` modules that give zero for every input of the batches.

    A unit is a channel after a convolution and a feature (the last dimension) otherwise. `F.relu` cannot
    be hooked: its units are not counted, and a model with no `nn.ReLU` module gives `None` and a warning.
    For a model that calls `F.relu` on the output of every Linear and Conv layer but the last one run,
    pass `relu_after_every_layer=True`: a unit of such a layer is then dead when its output is at most
    zero for every input. Use at least 50 batches: with few, a unit that is only rarely alive counts as dead.
    """
    if relu_after_every_layer:
        return get_dead_share_of_layer_outputs(model, batches)
    relus = [module for module in model.modules() if isinstance(module, nn.ReLU)]
    if not relus:
        warnings.warn("no nn.ReLU module to hook (F.relu cannot be hooked): dead unit share not measured")
        return None
    alive = {}        # (module, which call of the pass) -> one flag per unit
    calls = {}
    after_convolution = [False]

    def run_layer_hook(module, inputs, output):
        after_convolution[0] = isinstance(module, CONVOLUTIONS)

    def run_relu_hook(module, inputs, output):
        dimension = 1 if after_convolution[0] else output.dim() - 1
        flags = (output.detach().movedim(dimension, 0).flatten(1) > 0).any(dim=1)
        key = (module, calls.get(module, 0))     # one module may be used at several places
        calls[module] = key[1] + 1
        alive[key] = flags | alive[key] if key in alive else flags

    handles = [relu.register_forward_hook(run_relu_hook) for relu in relus]
    handles += [module.register_forward_hook(run_layer_hook) for module in model.modules()
                if isinstance(module, (nn.Linear,) + CONVOLUTIONS)]
    try:
        with run_in_eval_mode(model), torch.no_grad():
            for batch in batches:
                calls.clear()
                after_convolution[0] = False
                model(get_inputs(batch))
    finally:
        for handle in handles:
            handle.remove()
    unit_count = sum(flags.numel() for flags in alive.values())
    if unit_count == 0:
        warnings.warn("no nn.ReLU module was run: dead unit share not measured")
        return None
    return sum((~flags).sum().item() for flags in alive.values()) / unit_count


def get_dead_share_of_layer_outputs(model, batches):
    """The share of the units of every Linear and Conv layer but the last one run whose output is never above zero."""
    alive = {}       # name of the layer -> one flag per unit, in the order the layers are first run

    def get_hook(name, is_convolution):
        def run_hook(module, inputs, output):
            dimension = 1 if is_convolution else output.dim() - 1
            flags = (output.detach().movedim(dimension, 0).flatten(1) > 0).any(dim=1)
            alive[name] = flags | alive[name] if name in alive else flags
        return run_hook

    handles = [module.register_forward_hook(get_hook(name, isinstance(module, CONVOLUTIONS)))
               for name, module in model.named_modules() if isinstance(module, (nn.Linear,) + CONVOLUTIONS)]
    try:
        with run_in_eval_mode(model), torch.no_grad():
            for batch in batches:
                model(get_inputs(batch))
    finally:
        for handle in handles:
            handle.remove()
    hidden = list(alive.values())[:-1]      # the last layer run gives the outputs of the model
    unit_count = sum(flags.numel() for flags in hidden)
    if unit_count == 0:
        warnings.warn("fewer than two Linear or Conv layers were run: dead unit share not measured")
        return None
    return sum((~flags).sum().item() for flags in hidden) / unit_count


def get_clipped_share(model, loss_fn, batches, clip_norm):
    """The share of the batches whose gradient is longer than `clip_norm`, and so would be clipped.

    `loss_fn(model(inputs), targets)` must give the mean loss of one batch. Measure it on the weights
    of the run under way (after the first epoch, say), not on the weights of the start alone.
    """
    parameters = [parameter for parameter in model.parameters() if parameter.requires_grad]
    clipped = 0
    with run_in_eval_mode(model):
        for inputs, targets in batches:
            gradients = torch.autograd.grad(loss_fn(model(inputs), targets), parameters, allow_unused=True)
            square = sum(gradient.double().pow(2).sum().item() for gradient in gradients if gradient is not None)
            clipped += square ** 0.5 > clip_norm
    return clipped / len(batches)


def get_feature_size(model, batch):
    """The mean square of the input of the last `Dropout` module (last as the model lists its modules).

    Returns `None` and a warning if the model has none, or if that module is not run.
    """
    dropouts = [module for module in model.modules() if isinstance(module, nn.modules.dropout._DropoutNd)]
    if not dropouts:
        warnings.warn("no Dropout module: feature size not measured")
        return None
    sizes = []

    def run_hook(module, inputs):
        sizes.append(get_size(inputs[0]) ** 2)   # before an in-place dropout changes it

    handle = dropouts[-1].register_forward_pre_hook(run_hook)
    try:
        with run_in_eval_mode(model), torch.no_grad():
            model(get_inputs(batch))
    finally:
        handle.remove()
    if not sizes:
        warnings.warn("the last Dropout module was not run: feature size not measured")
        return None
    return sum(sizes) / len(sizes)


def get_recurrent_layer_outputs(recurrent, inputs, state=None):
    """The output of every layer of an `nn.RNN`, `nn.LSTM` or `nn.GRU`, first layer first, with the dropout
    between layers off. The module gives only the last; this runs the layers one at a time with its weights.
    `state` is the state the module would get (`h`, or `(h, c)` for an LSTM). No `proj_size`.
    """
    if getattr(recurrent, "proj_size", 0):
        raise ValueError("an LSTM with proj_size is not handled")
    directions = 2 if recurrent.bidirectional else 1
    extra = {"nonlinearity": recurrent.nonlinearity} if isinstance(recurrent, nn.RNN) else {}
    weight = next(recurrent.parameters())
    outputs = []
    stream = inputs
    with torch.no_grad():
        for layer in range(recurrent.num_layers):
            single = type(recurrent)(stream.size(-1), recurrent.hidden_size, 1, bias=recurrent.bias,
                                     batch_first=recurrent.batch_first, bidirectional=recurrent.bidirectional,
                                     **extra).to(weight.device, weight.dtype)
            for name, parameter in single.named_parameters():
                parameter.copy_(getattr(recurrent, name.replace("_l0", f"_l{layer}")))
            here = None
            if state is not None:
                pick = slice(layer * directions, (layer + 1) * directions)
                here = tuple(part[pick] for part in state) if isinstance(state, tuple) else state[pick]
            stream = single(stream, here)[0]
            outputs.append(stream)
    return outputs


def get_recurrent_sizes(model, batch):
    """For every recurrent module of the model: the gain of each of its layers (size out over size in) and
    `inner_feature_size`, the mean square of what enters the dropout between its layers (`None` if it has
    none). This is what the hooks of `get_layer_gains` and `get_feature_size` do not see. The gains are not
    used by rule A1, which is about layers that are each used once.
    Returns `{name: {"gains": [...], "inner_feature_size": ...}}`.
    """
    found = {}

    def get_hook(name):
        def run_hook(module, inputs):
            outputs = get_recurrent_layer_outputs(module, inputs[0], inputs[1] if len(inputs) > 1 else None)
            sizes = [get_size(inputs[0])] + [get_size(output) for output in outputs]
            inner = None
            if module.dropout > 0 and len(outputs) > 1:
                inner = sum(size ** 2 for size in sizes[1:-1]) / (len(sizes) - 2)
            found[name] = {"gains": [after / before for before, after in zip(sizes, sizes[1:])],
                           "inner_feature_size": inner}
        return run_hook

    handles = [module.register_forward_pre_hook(get_hook(name)) for name, module in model.named_modules()
               if isinstance(module, nn.RNNBase)]
    try:
        with run_in_eval_mode(model), torch.no_grad():
            model(get_inputs(batch))
    finally:
        for handle in handles:
            handle.remove()
    return found


def get_slope_estimate(function, inputs, iteration_count=20):
    """A lower estimate of the slope (Lipschitz constant) of `function`: the largest stretch of its
    derivative at `inputs`, by power iteration with Jacobian-vector products.

    The slope is the largest stretch over every input, so the number at one input can only be below it.
    Put the model in `eval()` mode first if `function` runs one.
    """
    inputs = inputs.detach()
    direction = torch.randn_like(inputs)
    direction = direction / direction.norm()
    slope = 0.0
    for _ in range(iteration_count):
        _, pushed = torch.autograd.functional.jvp(function, inputs, direction)
        slope = pushed.norm().item()
        if slope == 0:
            break
        _, pulled = torch.autograd.functional.vjp(function, inputs, pushed)
        if pulled.norm().item() == 0:
            break
        direction = pulled / pulled.norm()
    return slope


def get_residual_branch_slopes(blocks, inputs, iteration_count=20):
    """For blocks that each give `stream + branch(stream)`: a lower estimate of the slope of every branch,
    measured where the stream is when it reaches the block. The key `residual_branch_slope` is the largest.
    """
    stream = get_inputs(inputs).detach()
    slopes = []
    for block in blocks:
        with run_in_eval_mode(block):
            slopes.append(get_slope_estimate(lambda x, block=block: block(x) - x, stream, iteration_count))
            with torch.no_grad():
                stream = block(stream)
    return slopes


def get_rank_of_change(old_weight, new_weight, share=0.9):
    """The fewest directions (singular values) that hold `share` of the squared change of a weight matrix.

    Measure it between the weights before and after a short full fine-tune: an adapter of a lower rank
    cannot make that change.
    """
    change = (new_weight - old_weight).detach().double().flatten(1)
    squares = torch.linalg.svdvals(change) ** 2
    total = squares.sum().item()
    if total == 0:
        return 0
    held = torch.cumsum(squares, 0) / total
    return int((held < share - 1e-12).sum().item()) + 1


def get_measured_window(model, inputs):
    """Input positions along the last axis that move the middle output of a convolution stack: the span of
    the non-zero gradient. A lower estimate of the window: a unit that is off hides the positions behind it.
    """
    inputs = get_inputs(inputs)[:1].detach().clone().requires_grad_(True)
    with run_in_eval_mode(model):
        output = model(inputs)
    middle = output[(0, 0) + tuple(size // 2 for size in output.shape[2:])]
    (gradient,) = torch.autograd.grad(middle, inputs)
    touched = gradient.abs().sum(dim=tuple(range(gradient.dim() - 1))) > 0
    places = touched.nonzero().flatten()
    return 0 if len(places) == 0 else int(places[-1] - places[0]) + 1
