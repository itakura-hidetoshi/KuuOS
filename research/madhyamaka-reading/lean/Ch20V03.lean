/-!
# MMK 20.3: absence of apprehension and scoped negative evidence
Synthetic model only; not a proof of the philosophical text.
-/
namespace Madhyamaka.Ch20V03

theorem scoped_negative {Present Detectable Detected Tested : Prop}
    (availability : Present → Detectable)
    (bridge : Detectable → Tested → Detected)
    (tested : Tested) (negative : ¬ Detected) : ¬ Present :=
  fun h => negative (bridge (availability h) tested)

theorem without_record_can_be_detected :
    ∃ observed recorded : Prop, observed ∧ ¬ recorded :=
  ⟨True, False, trivial, id⟩

theorem all_channels_negative {Channel : Type} {Present : Prop}
    {Checked Detected : Channel → Prop}
    (coverage : Present → ∃ i, Checked i ∧ Detected i)
    (negative : ∀ i, Checked i → ¬ Detected i) : ¬ Present := by
  intro hp
  obtain ⟨i, hc, hd⟩ := coverage hp
  exact negative i hc hd

theorem direct_negative_indirect_positive (Direct Indirect : Prop)
    (hn : ¬ Direct) (hp : Indirect) : ¬ Direct ∧ (Direct ∨ Indirect) :=
  ⟨hn, Or.inr hp⟩

structure Report where
  hasValue : Bool
  negativeValue : Bool

def ExplicitNegative (r : Report) : Prop :=
  r.hasValue = true ∧ r.negativeValue = true

theorem missing_is_not_negative (r : Report) (h : r.hasValue = false) :
    ¬ ExplicitNegative r := fun n => Bool.noConfusion (h.symm.trans n.1)

theorem possible_without_apprehension :
    (∃ possible sensed : Bool, possible = true ∧ sensed = false) :=
  ⟨true, false, rfl, rfl⟩

theorem present_with_incomplete_test :
    (∃ present checked detected : Bool,
      present = true ∧ checked = false ∧ detected = false) :=
  ⟨true, false, false, rfl, rfl, rfl⟩

theorem later_without_prior :
    ¬ (∀ prior later : Bool, later = true → prior = true) :=
  fun h => Bool.noConfusion (h false true rfl)

theorem rejecting_stronger_not_rejecting_ordinary :
    (∃ strong ordinary : Bool, strong = false ∧ ordinary = true) :=
  ⟨false, true, rfl, rfl⟩

#print axioms scoped_negative
#print axioms without_record_can_be_detected
#print axioms all_channels_negative
#print axioms direct_negative_indirect_positive
#print axioms missing_is_not_negative
#print axioms possible_without_apprehension
#print axioms present_with_incomplete_test
#print axioms later_without_prior
#print axioms rejecting_stronger_not_rejecting_ordinary
end Madhyamaka.Ch20V03
