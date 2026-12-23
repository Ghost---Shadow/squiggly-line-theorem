/-
A layer of a few numbers of a few bits each cannot carry more labels than it
has codes. For the page "The information bottleneck".

In plain English. A layer has `width` numbers, each stored with `bits` bits,
so it can take at most `2 ^ (width * bits)` different values. If a readout of
that layer gives the right label on every input of the flock, two inputs with
different labels must have different layer values. So the number of labels
that occur is at most `2 ^ (width * bits)`: the logarithm, base two, of the
number of labels is at most `width * bits`. A real bottleneck is a count of
bits, not a width: a width of one with 32-bit numbers passes four thousand
million labels.

Theorem:
* `a_right_network_has_no_more_labels_than_its_layer_has_codes`
-/
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

/-- **A right network has no more labels than its layer has codes.** If a
readout of a layer of `width` numbers of `bits` bits each gives the right
label on every input of the flock, the labels that occur on the flock number
at most `2 ^ (width * bits)`. -/
theorem a_right_network_has_no_more_labels_than_its_layer_has_codes
    {Inputs Labels : Type*} [DecidableEq Labels]
    (width bits : ℕ)
    (flock : Finset Inputs)
    (layer : Inputs → Fin width → Fin (2 ^ bits))
    (readout : (Fin width → Fin (2 ^ bits)) → Labels)
    (label : Inputs → Labels)
    (network_is_right : ∀ input ∈ flock, readout (layer input) = label input) :
    let labels_that_occur := flock.image label
    labels_that_occur.card ≤ 2 ^ (width * bits) := by
  classical
  intro labels_that_occur
  show (flock.image label).card ≤ 2 ^ (width * bits)
  -- The labels are read off the layer values.
  have labels_from_codes :
      flock.image label = (flock.image layer).image readout := by
    rw [Finset.image_image]
    exact Finset.image_congr fun input input_in_flock =>
      (network_is_right input (Finset.mem_coe.mp input_in_flock)).symm
  have code_count :
      Fintype.card (Fin width → Fin (2 ^ bits)) = 2 ^ (width * bits) := by
    rw [Fintype.card_fun, Fintype.card_fin, Fintype.card_fin, ← pow_mul, mul_comm]
  calc (flock.image label).card
      = ((flock.image layer).image readout).card := by rw [labels_from_codes]
    _ ≤ (flock.image layer).card := Finset.card_image_le
    _ ≤ Fintype.card (Fin width → Fin (2 ^ bits)) := Finset.card_le_univ _
    _ = 2 ^ (width * bits) := code_count

end SquigglyLine
