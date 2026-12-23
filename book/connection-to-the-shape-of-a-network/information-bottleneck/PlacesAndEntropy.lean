/-
The error floor of a layer that merges labels, and the entropy of its places.
For the page "The information bottleneck".

In plain English.

* **The floor.** Inputs at one place get one answer. At best it is the
  commonest label there, so every other input at that place is an error. Add
  over the places. Answering the commonest label everywhere reaches the floor.
* **At most `log₂` of the places.** The entropy is the average of
  `log₂ (1 / share)`. The log bends down, so the average of the log is at most
  the log of the average, and the average of `1 / share`, weighted by share,
  is the number of places.
* **A further layer.** It can only put places together. A merged place has
  the summed share `s`, and `-s log s` is at most the sum of `-t log t` over
  the shares `t` it is made of, because `log t ≤ log s`.
* **One to one.** A layer that sends different places to different places
  keeps the count of places and every share.

Theorems:
* `errors_are_at_least_the_inputs_that_share_a_place_with_a_commoner_label`
* `answering_the_commonest_label_at_each_place_reaches_the_floor`
* `entropy_of_a_layer_is_at_most_the_log_of_its_places`
* `entropy_does_not_rise_under_a_further_layer`
* `a_one_to_one_layer_keeps_every_place_apart`
-/
import Mathlib.Analysis.Convex.Jensen
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Base
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open Real

variable {Inputs Places Labels : Type*} [Fintype Inputs] [DecidableEq Places]

/-! ### The floor on the errors -/

/-- How many inputs sit at `place` with label `chosen`. -/
def COUNT_AT_PLACE_WITH_LABEL [DecidableEq Labels]
    (layer : Inputs → Places)
    (label : Inputs → Labels)
    (place : Places)
    (chosen : Labels) : ℕ :=
  (Finset.univ.filter fun x => layer x = place ∧ label x = chosen).card

/-- How many inputs at `place` do not carry its commonest label. -/
def COUNT_OUTVOTED_AT_PLACE [DecidableEq Labels] [Fintype Labels]
    (layer : Inputs → Places)
    (label : Inputs → Labels)
    (place : Places) : ℕ :=
  (Finset.univ.filter fun x => layer x = place).card
    - Finset.univ.sup fun chosen =>
        COUNT_AT_PLACE_WITH_LABEL layer label place chosen

/-- The errors at one place are the inputs there minus those with the answer. -/
theorem errors_at_a_place_are_the_inputs_without_the_answer
    [DecidableEq Labels]
    (layer : Inputs → Places)
    (label : Inputs → Labels)
    (decoder : Places → Labels)
    (place : Places) :
    let errors_here :=
      ((Finset.univ.filter fun x => decoder (layer x) ≠ label x).filter
        fun x => layer x = place).card
    let inputs_here := (Finset.univ.filter fun x => layer x = place).card
    let right_here := COUNT_AT_PLACE_WITH_LABEL layer label place (decoder place)
    errors_here + right_here = inputs_here := by
  unfold_named_pieces
  rw [COUNT_AT_PLACE_WITH_LABEL]
  have split := Finset.card_filter_add_card_filter_not
    (s := Finset.univ.filter fun x => layer x = place)
    (fun x => label x = decoder place)
  rw [Finset.filter_filter, Finset.filter_filter] at split
  rw [← split, add_comm, Finset.filter_filter]
  congr 1
  congr 1
  refine Finset.filter_congr fun x _ => ?_
  constructor
  · rintro ⟨wrong, here⟩
    rw [here] at wrong
    exact ⟨here, Ne.symm wrong⟩
  · rintro ⟨here, wrong⟩
    rw [here]
    exact ⟨Ne.symm wrong, rfl⟩

/-- **The errors are at least the inputs that share a place with a commoner
label**, whatever reads the layer. -/
theorem errors_are_at_least_the_inputs_that_share_a_place_with_a_commoner_label
    [DecidableEq Labels] [Fintype Labels] [Fintype Places]
    (layer : Inputs → Places)
    (label : Inputs → Labels)
    (decoder : Places → Labels) :
    let errors := (Finset.univ.filter fun x => decoder (layer x) ≠ label x).card
    let floor := ∑ place, COUNT_OUTVOTED_AT_PLACE layer label place
    floor ≤ errors := by
  unfold_named_pieces
  rw [Finset.card_eq_sum_card_fiberwise (f := layer) (t := Finset.univ)
    fun _ _ => Finset.mem_univ _]
  refine Finset.sum_le_sum fun place _ => ?_
  have split : _ + _ = _ :=
    errors_at_a_place_are_the_inputs_without_the_answer layer label decoder place
  have at_most : COUNT_AT_PLACE_WITH_LABEL layer label place (decoder place)
      ≤ Finset.univ.sup fun chosen =>
          COUNT_AT_PLACE_WITH_LABEL layer label place chosen :=
    Finset.le_sup (f := fun chosen =>
      COUNT_AT_PLACE_WITH_LABEL layer label place chosen) (Finset.mem_univ _)
  rw [COUNT_OUTVOTED_AT_PLACE]
  omega

/-- **Answering the commonest label at each place reaches the floor**, so the
floor cannot be raised. -/
theorem answering_the_commonest_label_at_each_place_reaches_the_floor
    [DecidableEq Labels] [Fintype Labels] [Nonempty Labels] [Fintype Places]
    (layer : Inputs → Places)
    (label : Inputs → Labels) :
    ∃ decoder : Places → Labels,
      let errors := (Finset.univ.filter fun x => decoder (layer x) ≠ label x).card
      let floor := ∑ place, COUNT_OUTVOTED_AT_PLACE layer label place
      errors = floor := by
  have commonest : ∀ place, ∃ chosen,
      (Finset.univ.sup fun other =>
          COUNT_AT_PLACE_WITH_LABEL layer label place other)
        = COUNT_AT_PLACE_WITH_LABEL layer label place chosen := fun place => by
    obtain ⟨chosen, _, best⟩ := Finset.exists_mem_eq_sup Finset.univ
      Finset.univ_nonempty
      fun other => COUNT_AT_PLACE_WITH_LABEL layer label place other
    exact ⟨chosen, best⟩
  choose decoder best using commonest
  refine ⟨decoder, ?_⟩
  unfold_named_pieces
  rw [Finset.card_eq_sum_card_fiberwise (f := layer) (t := Finset.univ)
    fun _ _ => Finset.mem_univ _]
  refine Finset.sum_congr rfl fun place _ => ?_
  have split : _ + _ = _ :=
    errors_at_a_place_are_the_inputs_without_the_answer layer label decoder place
  rw [COUNT_OUTVOTED_AT_PLACE, best place]
  omega

/-! ### The entropy of the places -/

/-- The share of the inputs that sit at `place`. -/
noncomputable def GET_SHARE_AT_PLACE
    (layer : Inputs → Places)
    (place : Places) : ℝ :=
  (Finset.univ.filter fun x => layer x = place).card / Fintype.card Inputs

/-- The entropy of a layer in bits: of the place of an input drawn evenly.
Python: `-(p * np.log2(p)).sum()` over the places used. -/
noncomputable def GET_ENTROPY_OF_PLACES
    (layer : Inputs → Places) : ℝ :=
  ∑ place ∈ Finset.univ.image layer,
    -(GET_SHARE_AT_PLACE layer place * logb 2 (GET_SHARE_AT_PLACE layer place))

/-- A place that is used has a positive share. -/
theorem used_place_has_a_positive_share [Nonempty Inputs]
    (layer : Inputs → Places)
    {place : Places}
    (used : place ∈ Finset.univ.image layer) :
    0 < GET_SHARE_AT_PLACE layer place := by
  obtain ⟨x, _, rfl⟩ := Finset.mem_image.mp used
  have here : 0 < (Finset.univ.filter fun y => layer y = layer x).card :=
    Finset.card_pos.mpr ⟨x, Finset.mem_filter.mpr ⟨Finset.mem_univ _, rfl⟩⟩
  have count : 0 < Fintype.card Inputs := Fintype.card_pos
  exact div_pos (by exact_mod_cast here) (by exact_mod_cast count)

/-- The shares of the used places add to one. -/
theorem shares_of_the_used_places_add_to_one [Nonempty Inputs]
    (layer : Inputs → Places) :
    ∑ place ∈ Finset.univ.image layer, GET_SHARE_AT_PLACE layer place = 1 := by
  have count : (0 : ℝ) < Fintype.card Inputs := by exact_mod_cast Fintype.card_pos
  simp only [GET_SHARE_AT_PLACE, ← Finset.sum_div]
  rw [div_eq_one_iff_eq count.ne', ← Finset.card_univ,
    Finset.card_eq_sum_card_image layer Finset.univ, Nat.cast_sum]

/-- **The entropy of a layer is at most `log₂` of the number of its places.** -/
theorem entropy_of_a_layer_is_at_most_the_log_of_its_places [Nonempty Inputs]
    (layer : Inputs → Places) :
    let place_count := (Finset.univ.image layer).card
    GET_ENTROPY_OF_PLACES layer ≤ logb 2 place_count := by
  unfold_named_pieces
  have jensen := strictConcaveOn_log_Ioi.concaveOn.le_map_sum
    (t := Finset.univ.image layer) (w := GET_SHARE_AT_PLACE layer)
    (p := fun place => (GET_SHARE_AT_PLACE layer place)⁻¹)
    (fun _ used => (used_place_has_a_positive_share layer used).le)
    (shares_of_the_used_places_add_to_one layer)
    (fun _ used => inv_pos.mpr (used_place_has_a_positive_share layer used))
  have ones : ∑ place ∈ Finset.univ.image layer,
      GET_SHARE_AT_PLACE layer place • (GET_SHARE_AT_PLACE layer place)⁻¹
        = ((Finset.univ.image layer).card : ℝ) := by
    rw [Finset.card_eq_sum_ones, Nat.cast_sum]
    refine Finset.sum_congr rfl fun place used => ?_
    rw [smul_eq_mul, mul_inv_cancel₀
      (used_place_has_a_positive_share layer used).ne', Nat.cast_one]
  rw [ones] at jensen
  simp only [smul_eq_mul, log_inv, mul_neg] at jensen
  have two : 0 < log 2 := log_pos one_lt_two
  simp only [GET_ENTROPY_OF_PLACES, logb, mul_div_assoc', ← neg_div,
    ← Finset.sum_div]
  exact (div_le_div_iff_of_pos_right two).mpr jensen

/-- **The entropy does not rise under a further layer.** -/
theorem entropy_does_not_rise_under_a_further_layer
    {Further : Type*} [DecidableEq Further] [Nonempty Inputs]
    (layer : Inputs → Places)
    (further : Places → Further) :
    GET_ENTROPY_OF_PLACES (further ∘ layer) ≤ GET_ENTROPY_OF_PLACES layer := by
  have into : ∀ place ∈ Finset.univ.image layer,
      further place ∈ Finset.univ.image (further ∘ layer) := by
    intro place used
    obtain ⟨x, _, rfl⟩ := Finset.mem_image.mp used
    exact Finset.mem_image.mpr ⟨x, Finset.mem_univ _, rfl⟩
  rw [GET_ENTROPY_OF_PLACES, GET_ENTROPY_OF_PLACES,
    ← Finset.sum_fiberwise_of_maps_to into]
  refine Finset.sum_le_sum fun merged used => ?_
  set parts := (Finset.univ.image layer).filter fun place => further place = merged
    with parts_def
  -- The share of a merged place is the sum of the shares of its parts.
  have summed : GET_SHARE_AT_PLACE (further ∘ layer) merged
      = ∑ place ∈ parts, GET_SHARE_AT_PLACE layer place := by
    simp only [GET_SHARE_AT_PLACE, ← Finset.sum_div]
    congr 1
    rw [← Nat.cast_sum, Nat.cast_inj, Finset.card_eq_sum_card_fiberwise (f := layer)
      (t := parts)]
    · refine Finset.sum_congr rfl fun place part => ?_
      rw [Finset.filter_filter]
      congr 1
      refine Finset.filter_congr fun x _ => ?_
      constructor
      · exact fun both => both.2
      · intro here
        refine ⟨?_, here⟩
        rw [Function.comp_apply, here]
        exact (Finset.mem_filter.mp part).2
    · intro x member
      have sent := (Finset.mem_filter.mp member).2
      exact Finset.mem_filter.mpr
        ⟨Finset.mem_image.mpr ⟨x, Finset.mem_univ _, rfl⟩, sent⟩
  have merged_pos := used_place_has_a_positive_share (further ∘ layer) used
  rw [summed] at merged_pos ⊢
  rw [Finset.sum_mul, ← Finset.sum_neg_distrib]
  refine Finset.sum_le_sum fun place part => neg_le_neg ?_
  have pos := used_place_has_a_positive_share layer (Finset.mem_filter.mp part).1
  refine mul_le_mul_of_nonneg_left ?_ pos.le
  exact logb_le_logb_of_le one_lt_two pos
    (Finset.single_le_sum (fun other member => (used_place_has_a_positive_share
      layer (Finset.mem_filter.mp member).1).le) part)

/-- **A one-to-one layer keeps every place apart**: as many places as before,
and the same entropy. -/
theorem a_one_to_one_layer_keeps_every_place_apart
    {Further : Type*} [DecidableEq Further]
    (layer : Inputs → Places)
    (further : Places → Further)
    (one_to_one : Function.Injective further) :
    let places_after := (Finset.univ.image (further ∘ layer)).card
    let places_before := (Finset.univ.image layer).card
    places_after = places_before
      ∧ GET_ENTROPY_OF_PLACES (further ∘ layer) = GET_ENTROPY_OF_PLACES layer := by
  have images : Finset.univ.image (further ∘ layer)
      = (Finset.univ.image layer).image further := Finset.image_image.symm
  have shares : ∀ place, GET_SHARE_AT_PLACE (further ∘ layer) (further place)
      = GET_SHARE_AT_PLACE layer place := by
    intro place
    simp only [GET_SHARE_AT_PLACE, Function.comp_apply, one_to_one.eq_iff]
  refine ⟨?_, ?_⟩
  · rw [images, Finset.card_image_of_injective _ one_to_one]
  · rw [GET_ENTROPY_OF_PLACES, GET_ENTROPY_OF_PLACES, images,
      Finset.sum_image one_to_one.injOn]
    simp only [shares]

end SquigglyLine
