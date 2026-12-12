/- Synthetic display model; not a theorem about the MMK or intrinsic reality. -/
namespace Ch07V35ScopedAppearance

structure Case where
  name : Nat
  appears : Bool
  treatsAsSettled : Bool
  referentConfirmed : Bool
  effectOccurs : Bool
  effectConfirmed : Bool
  causalGroundConfirmed : Bool

def display (c : Case) : Nat × Bool := (c.name, c.appears)
def teaching : Case := ⟨1, true, false, false, true, true, false⟩
def reification : Case := ⟨1, true, true, false, false, false, false⟩
def awaitingEvidence : Case := ⟨1, true, false, false, true, false, false⟩

theorem same_words_and_display_different_stance :
    display teaching = display reification ∧
    teaching.treatsAsSettled ≠ reification.treatsAsSettled :=
  ⟨rfl, by decide⟩

theorem same_display_different_effect_record :
    display teaching = display reification ∧
    teaching.effectConfirmed ≠ reification.effectConfirmed :=
  ⟨rfl, by decide⟩

theorem effect_can_be_confirmed_without_referent_confirmation :
    teaching.appears = true ∧ teaching.effectConfirmed = true ∧
    teaching.referentConfirmed = false := ⟨rfl, rfl, rfl⟩

theorem display_cannot_decode_every_effect (f : (Nat × Bool) → Bool) :
    ¬ ∀ c, f (display c) = c.effectConfirmed := by
  intro h
  have e := (h teaching).symm.trans (h reification)
  cases e

theorem missing_referent_evidence_not_observed_absence :
    (none : Option Bool) ≠ some false := by decide

theorem occurrence_can_lack_certification :
    awaitingEvidence.effectOccurs = true ∧
    awaitingEvidence.effectConfirmed = false := ⟨rfl, rfl⟩

theorem effect_confirmation_does_not_force_attribution :
    teaching.effectConfirmed = true ∧
    teaching.causalGroundConfirmed = false := ⟨rfl, rfl⟩

#print axioms occurrence_can_lack_certification
#print axioms effect_confirmation_does_not_force_attribution
#print axioms same_words_and_display_different_stance
#print axioms same_display_different_effect_record
#print axioms effect_can_be_confirmed_without_referent_confirmation
#print axioms display_cannot_decode_every_effect
#print axioms missing_referent_evidence_not_observed_absence

end Ch07V35ScopedAppearance
