/-
Counting results over the whole numbers and the two truth values, proved with
no axiom.

Most of the library is about real numbers, and a statement about real numbers
needs all three standard axioms (`book/reading-the-proofs/lean-axioms/README.md`). The counting
facts behind several chapters do not mention a real number. Here they are
stated over `Nat` and `Bool` and proved by cases, by induction and by
`congrArg`, so that `#print axioms` reports none.

Theorems:

* `each_fold_doubles_the_pieces`: a tent folded `n` times has `2 ^ n` pieces.
* `deep_tent_stack_has_fewer_units_than_pieces_from_three_layers_on`: `2 n`
  units against `2 ^ n` pieces.
* `flipping_the_first_bit_flips_the_parity`,
  `flipping_any_one_bit_flips_the_parity`: parity changes with every bit.
* `two_of_three_labels_agree`,
  `three_inputs_with_two_labels_have_two_that_share_a_label`: the pigeonhole
  principle in its smallest case.

This file imports nothing, on purpose.
-/

namespace SquigglyLine

/-! ### Tent folds -/

/-- The number of straight pieces of a tent map folded `fold_count` times:
one piece to start with, and each fold replaces every piece by two.
Python: `1 if n == 0 else 2 * pieces(n - 1)`. -/
def GET_PIECE_COUNT : Nat → Nat
  | 0 => 1
  | fold_count + 1 => GET_PIECE_COUNT fold_count + GET_PIECE_COUNT fold_count

/-- **Each fold doubles the pieces.** After `fold_count` folds there are
`2 ^ fold_count` pieces. It uses no axiom. -/
theorem each_fold_doubles_the_pieces (fold_count : Nat) :
    GET_PIECE_COUNT fold_count = 2 ^ fold_count := by
  induction fold_count with
  | zero => rfl
  | succ earlier_count earlier_claim =>
    show GET_PIECE_COUNT earlier_count + GET_PIECE_COUNT earlier_count = 2 ^ earlier_count * 2
    exact (congrArg (fun count => count + count) earlier_claim).trans
      (Nat.mul_two (2 ^ earlier_count)).symm

/-- **From three layers on, a deep tent stack has fewer units than pieces.** A
stack of `layer_count` tent layers has `2 × layer_count` units and makes
`2 ^ layer_count` pieces. Written with `layer_count = extra_layers + 3`. It
uses no axiom. -/
theorem deep_tent_stack_has_fewer_units_than_pieces_from_three_layers_on (extra_layers : Nat) :
    2 * (extra_layers + 3) < 2 ^ (extra_layers + 3) := by
  induction extra_layers with
  | zero => decide
  | succ earlier earlier_claim =>
    show 2 * (earlier + 3 + 1) < 2 ^ (earlier + 3) * 2
    have two_more_units : 2 * (earlier + 3 + 1) = 2 * (earlier + 3) + 2 := rfl
    have pieces_double : 2 ^ (earlier + 3) * 2 = 2 ^ (earlier + 3) + 2 ^ (earlier + 3) :=
      Nat.mul_two _
    have at_least_two_units : 2 ≤ 2 * (earlier + 3) :=
      Nat.le_mul_of_pos_right 2 (Nat.succ_pos (earlier + 2))
    have at_least_two_pieces : 2 ≤ 2 ^ (earlier + 3) :=
      Nat.le_of_lt (Nat.lt_of_le_of_lt at_least_two_units earlier_claim)
    exact two_more_units ▸ pieces_double ▸
      Nat.add_lt_add_of_lt_of_le earlier_claim at_least_two_pieces

/-! ### Parity -/

/-- The parity of a list of bits: `true` when an odd number of them are `true`.
Python: `sum(bits) % 2 == 1`. -/
def GET_BIT_PARITY : List Bool → Bool
  | [] => false
  | bit :: rest => xor bit (GET_BIT_PARITY rest)

/-- Flipping the first bit flips the parity. It uses no axiom. -/
theorem flipping_the_first_bit_flips_the_parity (bit : Bool) (rest : List Bool) :
    GET_BIT_PARITY ((!bit) :: rest) = !GET_BIT_PARITY (bit :: rest) := by
  show xor (!bit) (GET_BIT_PARITY rest) = !(xor bit (GET_BIT_PARITY rest))
  cases bit <;> cases GET_BIT_PARITY rest <;> rfl

/-- **Flipping any one bit flips the parity.** Whatever the bits before and
after it are. This is why parity is the hardest label for a gentle curve: every
neighbour has the other label. It uses no axiom. -/
theorem flipping_any_one_bit_flips_the_parity
    (before : List Bool) (bit : Bool) (after : List Bool) :
    GET_BIT_PARITY (before ++ (!bit) :: after) = !GET_BIT_PARITY (before ++ bit :: after) := by
  induction before with
  | nil => exact flipping_the_first_bit_flips_the_parity bit after
  | cons first rest earlier_claim =>
    show xor first (GET_BIT_PARITY (rest ++ (!bit) :: after))
      = !(xor first (GET_BIT_PARITY (rest ++ bit :: after)))
    rw [earlier_claim]
    cases first <;> cases GET_BIT_PARITY (rest ++ bit :: after) <;> rfl

/-! ### The pigeonhole principle, in its smallest case -/

/-- Of three labels that are each `true` or `false`, two are the same. It uses
no axiom. -/
theorem two_of_three_labels_agree (first second third : Bool) :
    first = second ∨ first = third ∨ second = third := by
  cases first <;> cases second <;> cases third <;>
    first
      | exact Or.inl rfl
      | exact Or.inr (Or.inl rfl)
      | exact Or.inr (Or.inr rfl)

/-- **Three inputs with two labels: two of them share a label.** The smallest
case of "more inputs than labels forces a merge". It uses no axiom. -/
theorem three_inputs_with_two_labels_have_two_that_share_a_label
    {Inputs : Type}
    (label : Inputs → Bool)
    (first second third : Inputs) :
    label first = label second ∨ label first = label third ∨ label second = label third :=
  two_of_three_labels_agree (label first) (label second) (label third)

end SquigglyLine
