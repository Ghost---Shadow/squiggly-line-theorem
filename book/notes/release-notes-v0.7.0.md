## Highlights

- **The notes are in the book (early access).** Every working note behind the chapters is now a page of the book, on the website and in the PDF, at its place in the reading order and marked "Early access" under its title. These pages are longer and less edited than the chapters, they are not yet held to the chapters' standard, and they will be rewritten as full pages. The website has 152 pages and the PDF 876 (481 for the chapters alone). The theorem index is on the website only.
- **A preliminaries page**, after the preface: nearest distance, reach, slope, residual, travel, strength and the kernel, one diagram each, with the standard name beside every word.
- **Chapter 60, the egg carton transformer**, 60 chapters in all: the score of an attention head as a surface over the query and key positions, Q, K and V in the frequency domain, a context with ends done round a padded circle, and a truncated product in the Fourier basis.
- **913 theorems** (825 in v0.6.0), built by `lake build` with only the three standard axioms. New files: the shape of double descent (the weakest strength dips at the threshold), travel loss, the egg carton transformer, the frequency-domain head, the hyper egg carton with no dominant term, amplification and distillation, thinned keys, same kernel and nearly the same kernel, packed discs and stacked plates, one wave against a layer of ramps, and squiggles per parameter.
- **Squiggles per parameter.** One table for steps, a ReLU layer, a leaky ReLU layer, the two stacks and one sine. Proved: a step network makes at most one squiggle per first-layer unit at any depth; one sine buys any number of squiggles and pays in the size of its frequency; a leaky ReLU layer is a ReLU layer plus a line, and two leaky units fold like the tent. The ceiling for a ReLU stack is recalled, not proved.
- **Optics.** Rubber discs instead of a printed plate, trained on MNIST; discs packed and pressed from the walls; why one plate cannot steer light and two with a gap can; an analog comparator as an exercise for the reader, with an answer key.
- **The book is in the public domain** (CC0 1.0); the code of the repository stays MIT. `docs/` moved into the book as `book/notes/`.
- **Fourteen new experiment notebooks**, with their predictions written before the runs, and three notebooks that draw diagrams.

## Predictions that failed

Reported as failed, not tuned. Each is in its page, with its numbers.

- Amplification: Q3 and Q4.
- The egg carton transformer: P6 and P7b; against regular transformers: V2, V3 and V4.
- The frequency-domain head: F4. The truncated product: U1 and U4. Thinned keys: N4.
- Travel loss: S4.
- Discs pressed from the walls: W3; turned and stacked: T2, F2 and S2.
- A sine against ReLU units and step units: B1, C3, C5 and E1 of 17 (the six leaky ReLU predictions held).
- Double descent with a dense ReLU layer: both predictions. Those two experiments were then taken out of the notebook, to be done another day.

## Not done

`PROGRESS.md` stands at 59%. The early access pages are not polished yet, and they have not been ported to the layout of the double-descent note. Citations written as `[@key]` print as typed in chapters 49, 54 to 57, 59 and 60. The Lean style port and the book section for squiggles per parameter are open, as are the soliton items and the ceiling for a ReLU stack in Lean.
