# Predictions: a model that is told the source of each answer

Date: 23 December 2026. Written before the run; not edited afterwards. The notebook is
[`contradicting_labels_source.ipynb`](contradicting_labels_source.ipynb). CPU only.

**Setting.** 40 inputs uniform on [-1, 1]. Source 0 answers all 40: `sin(3x)` plus noise 0.05. Source 1
answers 20 of them again (the planted contradictions). Three ways the second answers can be made:

- **rule.** Source 1 follows another rule, `sin(3x) + 1`, plus noise 0.05.
- **errors.** Source 1 is unreliable: `sin(3x) ± 1` with a random sign at each input, plus noise 0.05.
- **tag is noise (control).** As errors, but which of the two answers of an input carries the tag 1 is
  decided by a coin, so the tag says nothing about which answer is wrong.

A ReLU network with two inputs `(x, tag)`, two hidden layers of 64, Adam at 0.01 with a cosine schedule,
3 000 full-batch steps, mean squared loss. **without**: the tag input is 0 for every point. **with**: the tag
input is the tag. The error is the mean squared vertical error against `sin(3x)` at 500 evenly spaced
inputs, asked at tag 0. 10 draws of the data, one network seed each; the medians are compared.

- **S1 (rule).** The error with the tag is at most a quarter of the error without it.
- **S2 (errors).** The error with the tag is at most half of the error without it.
- **S3 (control).** The error with the tag is at least half of the error without it: a tag that says
  nothing does not help.
- **S4.** In the rule case the error of the model with the tag, asked at tag 1 against `sin(3x) + 1`, is
  below 0.05.
