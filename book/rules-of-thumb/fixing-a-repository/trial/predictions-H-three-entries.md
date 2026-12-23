# Trial of the entries A16, A17 and F11. Predictions

Written on 23 Dec 2026, before `trial_three_entries.ipynb` was run and before the tool saw any of
the three settings files. Not edited afterwards. Seeds 0, 1 and 2; "better" or "worse" means on
every seed. The measure is the error rate on the 10,000 MNIST test images.

The three scripts are written in the notebook. The convolutional network is the class `Net` of
`mnist/main.py` of `pytorch/examples`; the other two are our own.

| Entry | Repository | The tool should say | Hypothesis about training |
|---|---|---|---|
| A16 | 16 residual blocks `x + conv(relu(conv(x)))` of 32 channels, no normalisation, He initialisation, Adam at 1e-3, 2 epochs | multiply every branch by `1 / (16 x slope)` | **H34.** The changed run's test error is not above that of the run as it is, or the run as it is diverges |
| A17 | `Net` of `mnist/main.py` (two 3 by 3 convolutions, then a max pooling and a fully connected layer), Adadelta 1.0, gamma 0.7, 3 epochs, `object_size` 28 | add 12 layers like the last one | **H35.** The change does not lower the test error: the fully connected layer already reads every position, so the entry should not have applied |
| F11 | a 784-256-256-10 ReLU network trained on MNIST, then a LoRA adapter of rank 1 on each of the first two layers for the images turned by a quarter turn, Adam 1e-2, 1000 steps | raise the rank to that of the change under a short full fine-tune | **H36.** The raised rank lowers the test error on the turned images by at least 5 points |

The needed rank is measured as the entry says: a full fine-tune of 200 steps (Adam 1e-3) on the
turned images, then `probe.get_rank_of_change` of each adapted matrix, the largest of the two.
