import Lake
open Lake DSL

/-
The Lean library lives next to the pages of the book. Each page has a folder, and the proofs of the page
sit in it. A folder name has hyphens, so a module is written with guillemets:
`«connection-to-egg-cartons».«the-egg-carton».EggCarton`. The part folders are listed here;
`python scripts/make_lakefile.py` writes the list from the folders that hold a .lean file.
-/

package SquigglyLine

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "37a7c30974a79c29ebbe8d6d0a2c40345f3c0714"

@[default_target]
lean_lib SquigglyLine where
  srcDir := "."
  roots := #[`SquigglyLine]
  -- A misspelt name is an error. Without this, Lean quietly makes it a variable.
  leanOptions := #[⟨`autoImplicit, false⟩]
  globs := #[
    .one `SquigglyLine,
    .submodules `«connection-to-double-descent»,
    .submodules `«connection-to-egg-cartons»,
    .submodules `«connection-to-ensembles-and-diffusion»,
    .submodules `«connection-to-exotic-hardware-light-and-rubber»,
    .submodules `«connection-to-famous-problems»,
    .submodules `«connection-to-gated-layers»,
    .submodules `«connection-to-generalisation-and-robustness»,
    .submodules `«connection-to-how-training-works»,
    .submodules `«connection-to-heat-and-smoothing»,
    .submodules `«connection-to-regularisation-losses-and-games»,
    .submodules `«connection-to-similarity-and-counting»,
    .submodules `«connection-to-surfaces-and-waves»,
    .submodules `«connection-to-the-shape-of-a-network»,
    .submodules `«connection-to-the-wind-tunnel»,
    .submodules `«connection-to-transformers»,
    .submodules `«details-travel»,
    .submodules `«fundamentals-adam-adamw-and-clipping»,
    .submodules `«fundamentals-attention»,
    .submodules `«fundamentals-batches-small-steps-and-budgets»,
    .submodules `«fundamentals-bias-and-variance»,
    .submodules `«fundamentals-classification»,
    .submodules `«fundamentals-convolution»,
    .submodules `«fundamentals-depth-against-width»,
    .submodules `«fundamentals-dropout-noise-and-other-regularisers»,
    .submodules `«fundamentals-signals-through-depth»,
    .submodules `«fundamentals-skips-and-normalisation»,
    .submodules `«fundamentals-strong-directions-first»,
    .submodules `«fundamentals-the-perceptron-xor-and-no-free-lunch»,
    .submodules `«fundamentals-the-shortest-trip»,
    .submodules `«fundamentals-weight-decay-and-early-stopping»,
    .submodules `«lean-tests»,
    .submodules `«reading-the-proofs»,
    .submodules `«the-squiggly-line-theorem»,
    .submodules `«why-networks-obey-it»
  ]
