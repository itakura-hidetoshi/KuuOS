namespace MMK15V2
structure Tests where
  made : Bool
  otherDependent : Bool
  stableAfter : Bool
  ordinaryUse : Bool

def MeetsTests (x : Tests) : Prop :=
  x.made = false ∧ x.otherDependent = false

theorem madeFails (x : Tests) (h : x.made = true) : ¬ MeetsTests x := by
  intro ht
  have hc := ht.1
  rw [h] at hc
  cases hc

theorem dependenceFails (x : Tests) (h : x.otherDependent = true) : ¬ MeetsTests x := by
  intro ht
  have hc := ht.2
  rw [h] at hc
  cases hc

theorem stableUseDoesNotSuffice :
    ∃ x : Tests, x.stableAfter = true ∧ x.ordinaryUse = true ∧ ¬ MeetsTests x := by
  exact ⟨⟨true, true, true, true⟩, rfl, rfl, madeFails _ rfl⟩

theorem unmadeDoesNotSuffice :
    ∃ x : Tests, x.made = false ∧ ¬ MeetsTests x := by
  exact ⟨⟨false, true, false, true⟩, rfl, dependenceFails _ rfl⟩

end MMK15V2

#print axioms MMK15V2.madeFails
#print axioms MMK15V2.dependenceFails
#print axioms MMK15V2.stableUseDoesNotSuffice
#print axioms MMK15V2.unmadeDoesNotSuffice
