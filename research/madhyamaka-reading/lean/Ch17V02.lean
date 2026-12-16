namespace MMK17V02
structure Trace where
  intended : Bool
  enacted : Bool
  linked : Bool
  effect : Option Bool

def FromIntent (t : Trace) : Prop :=
  t.intended = true ∧ t.enacted = true ∧ t.linked = true

theorem intent_without_action :
    ∃ t : Trace, t.intended = true ∧ ¬ FromIntent t := by
  refine ⟨⟨true, false, false, none⟩, rfl, ?_⟩
  intro h
  cases h.2.1

theorem joint_presence_without_link :
    ∃ t : Trace, t.intended = true ∧ t.enacted = true ∧ ¬ FromIntent t := by
  refine ⟨⟨true, true, false, none⟩, rfl, rfl, ?_⟩
  intro h
  cases h.2.2

theorem link_without_verified_effect :
    ∃ t : Trace, FromIntent t ∧ t.effect = none :=
  ⟨⟨true, true, true, none⟩, ⟨rfl, rfl, rfl⟩, rfl⟩

#print axioms intent_without_action
#print axioms joint_presence_without_link
#print axioms link_without_verified_effect

def MentalVolition (t : Trace) : Prop := t.intended = true

theorem volition_without_enactment :
    ∃ t : Trace, MentalVolition t ∧ t.enacted = false ∧ ¬ FromIntent t := by
  refine ⟨⟨true, false, false, none⟩, rfl, rfl, ?_⟩
  intro h
  cases h.2.1

def Earlier (intentTime actionTime : Nat) : Prop := intentTime < actionTime

theorem precedence_without_link :
    ∃ (i a : Nat) (t : Trace), Earlier i a ∧
      MentalVolition t ∧ t.enacted = true ∧ ¬ FromIntent t := by
  refine ⟨0, 1, ⟨true, true, false, none⟩, Nat.zero_lt_succ 0, rfl, rfl, ?_⟩
  intro h
  cases h.2.2

#print axioms volition_without_enactment
#print axioms precedence_without_link
end MMK17V02
