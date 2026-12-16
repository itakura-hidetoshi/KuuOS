namespace Ch17V06

/-- Independent observations in a toy model, not claims about karma. -/
structure Case where
  originalAtDeadline : Bool
  lineageAtDeadline : Bool
  mediatorAvailable : Bool
  causalLinkSupported : Bool
  outcomeObserved : Bool

def directEligible (s : Case) : Bool := s.originalAtDeadline

def mediatedEligible (s : Case) : Bool :=
  s.lineageAtDeadline && s.mediatorAvailable && s.causalLinkSupported

theorem noDirect_withoutOriginal (s : Case)
    (h : s.originalAtDeadline = false) : directEligible s = false := h

theorem absentOriginal_withLineage :
    ∃ s : Case, s.originalAtDeadline = false ∧ s.lineageAtDeadline = true :=
  ⟨⟨false, true, false, false, false⟩, rfl, rfl⟩

theorem absentOriginal_withoutLineage :
    ∃ s : Case, s.originalAtDeadline = false ∧ s.lineageAtDeadline = false :=
  ⟨⟨false, false, false, false, false⟩, rfl, rfl⟩

theorem lineageWithoutPresentMediator :
    ∃ s : Case, s.lineageAtDeadline = true ∧ s.mediatorAvailable = false ∧
      mediatedEligible s = false :=
  ⟨⟨false, true, false, true, false⟩, rfl, rfl, rfl⟩

theorem mediatorWithoutLink :
    ∃ s : Case, s.lineageAtDeadline = true ∧ s.mediatorAvailable = true ∧
      s.causalLinkSupported = false ∧ mediatedEligible s = false :=
  ⟨⟨false, true, true, false, false⟩, rfl, rfl, rfl, rfl⟩

theorem eligibleWithoutObservedOutcome :
    ∃ s : Case, s.originalAtDeadline = false ∧ mediatedEligible s = true ∧
      s.outcomeObserved = false :=
  ⟨⟨false, true, true, true, false⟩, rfl, rfl, rfl⟩

def presentAt (t : Nat) : Prop := t ≤ 2

theorem finiteNotPermanent : (∀ t ≤ 2, presentAt t) ∧ ¬ (∀ t, presentAt t) := by
  refine ⟨fun _ h => h, ?_⟩
  intro h
  exact Nat.not_succ_le_self 2 (h 3)

end Ch17V06

#print axioms Ch17V06.noDirect_withoutOriginal
#print axioms Ch17V06.absentOriginal_withLineage
#print axioms Ch17V06.absentOriginal_withoutLineage
#print axioms Ch17V06.lineageWithoutPresentMediator
#print axioms Ch17V06.mediatorWithoutLink
#print axioms Ch17V06.eligibleWithoutObservedOutcome
#print axioms Ch17V06.finiteNotPermanent
