namespace Ch17V07
structure Case where
  actualOrigin : Option Nat
  recordedOrigin : Option Nat
  seedPresent : Bool
  cooperating : Bool
  fruitKind : Nat
  fruitObserved : Bool

def candidate (s : Case) (seed : Nat) : Prop :=
  s.actualOrigin = some seed ∧ s.cooperating = true

theorem candidateNeedsOrigin (s : Case) (seed : Nat) :
    candidate s seed → s.actualOrigin = some seed := And.left

theorem originNotSufficient :
    ∃ s : Case, s.actualOrigin = some 0 ∧ ¬ candidate s 0 :=
  ⟨⟨some 0, some 0, true, false, 7, false⟩, rfl, fun h => Bool.noConfusion h.2⟩

theorem sameKindDifferentOrigin :
    ∃ s t : Case, candidate s 0 ∧ candidate t 1 ∧
      s.fruitObserved = true ∧ t.fruitObserved = true ∧
      s.fruitKind = t.fruitKind ∧ s.actualOrigin ≠ t.actualOrigin := by
  refine ⟨⟨some 0, none, false, true, 7, true⟩,
    ⟨some 1, none, false, true, 7, true⟩, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, rfl, rfl, rfl, ?_⟩
  intro h
  cases h

theorem sourceNeedNotPersist :
    ∃ s : Case, candidate s 0 ∧ s.seedPresent = false :=
  ⟨⟨some 0, some 0, false, true, 7, false⟩, ⟨rfl, rfl⟩, rfl⟩

theorem missingRecordDoesNotEraseOrigin :
    ∃ s : Case, s.recordedOrigin = none ∧ s.actualOrigin = some 0 :=
  ⟨⟨some 0, none, false, true, 7, false⟩, rfl, rfl⟩

theorem recordedOriginNeedsValidation :
    ∃ s : Case, s.recordedOrigin = some 0 ∧ s.actualOrigin = some 1 :=
  ⟨⟨some 1, some 0, false, true, 7, false⟩, rfl, rfl⟩

theorem candidateMayRemainUnobserved :
    ∃ s : Case, candidate s 0 ∧ s.fruitObserved = false :=
  ⟨⟨some 0, some 0, false, true, 7, false⟩, ⟨rfl, rfl⟩, rfl⟩
end Ch17V07

#print axioms Ch17V07.candidateNeedsOrigin
#print axioms Ch17V07.originNotSufficient
#print axioms Ch17V07.sameKindDifferentOrigin
#print axioms Ch17V07.sourceNeedNotPersist
#print axioms Ch17V07.missingRecordDoesNotEraseOrigin
#print axioms Ch17V07.recordedOriginNeedsValidation
#print axioms Ch17V07.candidateMayRemainUnobserved
