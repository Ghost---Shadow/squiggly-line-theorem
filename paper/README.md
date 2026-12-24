# Paper

"The Squiggly Line Theorem".
A preprint in NeurIPS format, draft of 11 Nov
2026. It has not been submitted to or accepted by NeurIPS; the style is loaded
with the `preprint` option, so the footer reads "Preprint."

Status: the text was drafted with an AI assistant. Its references were checked
against arXiv and the publishers on 11 Nov 2026, and the statements marked as
formalised are proved in `../lean`. The author has not yet done a final read.

## Build

From this folder (MiKTeX or TeX Live):

```bash
latexmk -pdf main.tex
```

or, by hand:

```bash
pdflatex main && bibtex main && pdflatex main && pdflatex main
```

The output is `main.pdf`. `latexmk -c` removes the intermediate files.

## Layout

| Path | Contents |
|---|---|
| `main.tex` | preamble, title, abstract |
| `sections/01_introduction.tex` ... `06_discussion.tex` | main text |
| `sections/A_appendix.tex` | proofs, the record of earlier errors, experimental details |
| `../references.bib` | bibliography (natbib, `plainnat`). It is at the root of the repository and is the one file that the paper and the book both read; build the paper from a checkout of the whole repository |
| `neurips_2026.sty` | official style file, unmodified |

The four figures are `readme_*.png` in the folders of their pages (`../book/...`),
drawn by the notebooks there (`readme_two_distances.ipynb`, `frequency_isolation.ipynb`,
`initial_mse.ipynb`). Every number in the paper comes from those notebooks,
from the code in `../scripts/` or from `../book/details-folds/RESOLUTION/README.md`.

## Style file

`neurips_2026.sty` is from
<https://media.neurips.cc/Conferences/NeurIPS2026/Formatting_Instructions_For_NeurIPS_2026.zip>,
linked from the NeurIPS 2026 Call for Papers.
