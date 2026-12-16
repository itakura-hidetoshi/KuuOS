/- MMK 16.9: synthetic evidence model, not a proof of the verse. -/
namespace Ch16V09

structure Frame where
  practices : Bool
  firstPerson : Bool
  ownsAsFixed : Bool

def AppropriationLabel (f : Frame) : Prop := f.ownsAsFixed = true

theorem practice_without_claim : ∃ f : Frame, f.practices = true ∧ ¬ AppropriationLabel f := by
  exact ⟨⟨true, true, false⟩, rfl, fun h => Bool.noConfusion h⟩

theorem practice_with_claim : ∃ f : Frame, f.practices = true ∧ AppropriationLabel f := by
  exact ⟨⟨true, true, true⟩, rfl, rfl⟩

theorem same_surface_different_claim : ∃ f g : Frame,
    f.practices = g.practices ∧ f.firstPerson = g.firstPerson ∧
    AppropriationLabel f ∧ ¬ AppropriationLabel g := by
  exact ⟨⟨true, true, true⟩, ⟨true, true, false⟩, rfl, rfl, rfl, fun h => Bool.noConfusion h⟩

theorem claim_without_first_person : ∃ f : Frame,
    f.firstPerson = false ∧ AppropriationLabel f := by
  exact ⟨⟨true, false, true⟩, rfl, rfl⟩

#print axioms claim_without_first_person
#print axioms practice_without_claim
#print axioms practice_with_claim
#print axioms same_surface_different_claim
end Ch16V09
