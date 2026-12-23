/-
The sign `₣` for Lean's `Float`.

Mathlib writes the real numbers `ℝ`, a letter with a doubled stem. `₣` (U+20A3, the
French franc sign) is the matching letter for the machine numbers, so that a statement
reads `₣ → ₣` where the reals read `ℝ → ℝ`.

It is a label only. `₣` is `Float` and nothing more: `Float` is a machine type, and no
theorem about the reals holds of it because of the way it is written. What this book
says about numbers of finite precision is in `QuantisedSandwich.lean`.

The notation is `scoped`: it is there after `open SquigglyLine.Machine`.
-/

namespace SquigglyLine.Machine

/-- `₣` is Lean's `Float`, IEEE binary64. A label only. -/
scoped notation "₣" => Float

/-- The sign and the type are the same thing. -/
theorem the_franc_sign_is_another_name_for_float_and_nothing_more :
    (₣ : Type) = Float := rfl

/-- A straight line on machine numbers, to show the sign in a type. -/
def DRAW_MACHINE_LINE (slope intercept : ₣) : ₣ → ₣ :=
  fun input => slope * input + intercept

end SquigglyLine.Machine
