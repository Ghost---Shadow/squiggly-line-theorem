/-
Storing every labelling with more than two classes. For the page "Storage
capacity".

In plain English. A model with finitely many settings is asked to store every
way of giving one of `class_count` classes to each of `input_count` inputs.
There are `class_count ^ input_count` such labellings and each needs a
setting of its own, so the model has at least that many settings. If the
settings are `bit_count` bits, `class_count ^ input_count ≤ 2 ^ bit_count`:
each stored label costs `log₂ class_count` bits. With two classes this is
`memorising_needs_two_to_the_inputs_settings`.

Theorems:
* `storing_every_labelling_needs_classes_to_the_inputs_settings`
* `storing_every_labelling_in_bits_needs_enough_bits`
-/
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

/-- **Storing every labelling needs `class_count ^ input_count` settings.** -/
theorem storing_every_labelling_needs_classes_to_the_inputs_settings
    {Settings : Type*} [Fintype Settings]
    (input_count class_count : ℕ)
    (labelling_of : Settings → Fin input_count → Fin class_count)
    (every_labelling_is_stored : Function.Surjective labelling_of) :
    class_count ^ input_count ≤ Fintype.card Settings := by
  have count := Fintype.card_le_of_surjective labelling_of every_labelling_is_stored
  rw [Fintype.card_fun, Fintype.card_fin, Fintype.card_fin] at count
  exact count

/-- **In bits.** If the settings are `bit_count` bits, storing every labelling
needs `class_count ^ input_count ≤ 2 ^ bit_count`. -/
theorem storing_every_labelling_in_bits_needs_enough_bits
    (input_count class_count bit_count : ℕ)
    (labelling_of : (Fin bit_count → Bool) → Fin input_count → Fin class_count)
    (every_labelling_is_stored : Function.Surjective labelling_of) :
    class_count ^ input_count ≤ 2 ^ bit_count := by
  have count :=
    storing_every_labelling_needs_classes_to_the_inputs_settings
      input_count class_count labelling_of every_labelling_is_stored
  rw [Fintype.card_fun, Fintype.card_bool, Fintype.card_fin] at count
  exact count

end SquigglyLine
