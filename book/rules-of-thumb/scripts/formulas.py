import math

def get_what_is_left(factor, repeat_count):
    return factor ** repeat_count

def get_repeats_needed(factor, left_allowed):
    return math.log(left_allowed) / math.log(factor)

def get_factor_needed(repeat_count, left_allowed):
    return left_allowed ** (1 / repeat_count)

def get_reach(factor):
    return 1 / (1 - factor)

def get_training_factor(strength, learning_rate, weight_decay=0.0):
    return 1 - learning_rate * (strength + weight_decay)

import torch

def get_strengths(features):
    """One strength per pattern. features: (point_count, parameter_count)."""
    kernel = features @ features.T
    return torch.linalg.eigvalsh(kernel)

def get_training_report(strength, signal, noise_variance, learning_rate, step_count,
                        weight_decay=0.0, momentum=0.0, keep_chance=1.0, feature_size=1.0,
                        batch_size=1, reference_batch_size=1, longest_run=100_000):
    """strength, signal: one number per pattern (tensors of the same length)."""
    # the settings that only change the two numbers of the factor
    learning_rate = learning_rate * batch_size / reference_batch_size            # rule O4
    weight_decay = weight_decay + feature_size * (1 - keep_chance) / keep_chance  # rule R3

    raised = strength + weight_decay
    factor = 1 - learning_rate * raised

    def get_error_after(steps):
        share = strength / raised * (1 - factor ** steps)
        return ((1 - share) ** 2 * signal ** 2 + share ** 2 * noise_variance).sum(-1)

    steps = torch.arange(longest_run).unsqueeze(1)
    error_curve = get_error_after(steps)
    share_learned = strength / raised * (1 - factor ** step_count)
    return {
        "factor of each pattern": factor,
        "stable": bool(learning_rate * raised.max() < 2 * (1 + momentum)),             # O1
        "largest learning rate": 2 * (1 + momentum) / raised.max(),                    # O1
        "best learning rate": 2 / (raised.min() + raised.max()),                       # O2
        "factor at the best learning rate": (raised.max() - raised.min()) / (raised.max() + raised.min()),
        "steps each pattern needs": 1 / (learning_rate * raised),                      # O10
        "share learned of each pattern": share_learned,
        "best share of each pattern": signal ** 2 / (signal ** 2 + noise_variance),    # T4
        "expected error now": get_error_after(step_count),
        "expected error if never stopped": get_error_after(float("inf")) if bool((factor.abs() < 1).all()) else float("inf"),
        "best step to stop at": int(error_curve.argmin()),                             # T3
        "expected error at the best step": error_curve.min(),
        "weight decay that matches this step count": 1 / (learning_rate * step_count), # R1
        "patterns below the floor": int((strength < weight_decay + 1 / (learning_rate * step_count)).sum()),
    }

import math

def get_largest_learning_rate(sharpness, momentum=0.0):
    return 2 * (1 + momentum) / sharpness

def get_best_learning_rate(weakest_strength, strongest_strength):
    learning_rate = 2 / (weakest_strength + strongest_strength)
    factor_per_step = (strongest_strength - weakest_strength) / (strongest_strength + weakest_strength)
    return learning_rate, factor_per_step

def get_matching_weight_decay(learning_rate, step_count):
    return 1 / (learning_rate * step_count)

def get_dropout_penalty(keep_chance, shares):          # shares: feature times weight, one per feature
    mask_variance = (1 - keep_chance) / keep_chance
    return mask_variance * (shares ** 2).sum()

def get_learning_rate_for_batch(learning_rate, batch_size, new_batch_size, sharpness):
    scaled = learning_rate * new_batch_size / batch_size
    return min(scaled, get_largest_learning_rate(sharpness))   # the rule stops at the edge

def get_balanced_split(budget, model_constant, data_constant):
    parameter_count = math.sqrt(budget * model_constant / data_constant)
    data_count = math.sqrt(budget * data_constant / model_constant)
    return parameter_count, data_count

def get_crossing_noise_level(small_clean, small_amplification, large_clean, large_amplification):
    return (small_clean - large_clean) / (large_amplification - small_amplification)

def get_best_size_under_the_peak(point_count, decay_power):
    return decay_power / (decay_power + 1) * point_count

def get_best_stopping_step(signal, noise_variance, learning_rate, strength):
    best_share = signal ** 2 / (signal ** 2 + noise_variance)
    best_step = math.log(1 + signal ** 2 / noise_variance) / -math.log(1 - learning_rate * strength)
    return best_share, best_step                        # the noise-level rule stops at best_step / 2

def get_noise_variance_from_the_peak(height, clean_height, amplification):
    return (height - clean_height) / amplification

def get_forget_gate_for(step_count):
    return 1 - 1 / step_count

def get_tries_with_a_checker(chance_right, failure_allowed):
    return math.ceil(math.log(failure_allowed) / math.log(1 - chance_right))

def get_loops_for(tolerance, first_distance, shrink_factor):
    return math.ceil(math.log(tolerance / first_distance) / math.log(shrink_factor))

def get_settings_after_rescaling_features(learning_rate, weight_decay, scale):
    return learning_rate / scale ** 2, weight_decay * scale ** 2   # the same steps as before

def get_largest_probe_learning_rate(strongest_strength, weight_decay=0.0):
    return 1 / (strongest_strength + weight_decay)          # sharpness is 2 * (strength + decay)

def get_steps_for_a_readout_direction(learning_rate, strength, weight_decay, share_left):
    factor = abs(1 - 2 * learning_rate * (strength + weight_decay))
    return math.log(share_left) / math.log(factor)          # loss written as strength * gap ** 2

def get_rounding_cost(strength, weight_decay, grid_step):
    return (strength + weight_decay) * grid_step ** 2 / 4   # for each weight, at most

def get_best_weight_decay(noise_variance, target_weight):
    return noise_variance / target_weight ** 2              # the strength does not enter

def get_noise_variance_from_the_residual(residual_energy, point_count, feature_count):
    return residual_energy / (point_count - feature_count)  # for a model under the threshold

def get_noise_cap_of_a_floor(noise, floor):
    return noise / (2 * math.sqrt(floor))                   # largest at strength equal to the floor

def get_frequency_with_the_least_bound(period, reach, slope_limit):
    frequency = round(math.sqrt(2 * period * reach / slope_limit))
    while math.gcd(frequency, period) != 1:                 # share no factor with the period
        frequency += 1
    return frequency
