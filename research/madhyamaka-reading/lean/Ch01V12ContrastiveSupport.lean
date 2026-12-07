namespace KuuOS.Madhyamaka.Ch01V12

structure Candidate where
  alreadyPresent : Bool
  fits : Bool

def left : Candidate := ⟨false, true⟩
def right : Candidate := ⟨false, false⟩

/-- A stipulated transition, not an empirical account of materials. -/
def outcome (protocol : Bool) (c : Candidate) : Bool :=
  c.fits && protocol

theorem sameAbsenceDifferentOutcome :
    left.alreadyPresent = right.alreadyPresent ∧
    left.alreadyPresent = false ∧
    outcome true left = true ∧ outcome true right = false :=
  ⟨rfl, rfl, rfl, rfl⟩

theorem noAbsenceOnlyPredictor :
    ¬ ∃ f : Bool → Bool, ∀ c, f c.alreadyPresent = outcome true c := by
  intro h
  obtain ⟨f, hf⟩ := h
  have bad : true = false := (hf left).symm.trans (hf right)
  cases bad

theorem sameCandidateDifferentProtocol :
    outcome true left = true ∧ outcome false left = false :=
  ⟨rfl, rfl⟩

/-- An input from a scoped check. Missing evidence stays missing. -/
def prediction (protocol : Bool) (observedFit : Option Bool) : Option Bool :=
  observedFit.map (fun fits => fits && protocol)

theorem checkedFitCanBeUsed (protocol : Bool) (c : Candidate)
    (checked : Option Bool) (h : checked = some c.fits) :
    prediction protocol checked = some (outcome protocol c) := by
  rw [h]
  rfl

theorem unknownFitIsNotNegativeFit :
    prediction true none = none ∧ prediction true (some false) = some false :=
  ⟨rfl, rfl⟩

theorem equalFailureIsNotEqualFit :
    outcome false left = outcome false right ∧
    left.fits = true ∧ right.fits = false :=
  ⟨rfl, rfl, rfl⟩

/-- A scoped report is not positive or negative evidence in another protocol. -/
def scopedFit (source target : Bool) (checked : Option Bool) : Option Bool :=
  if source == target then checked else none

theorem positiveCheckDoesNotTransfer :
    scopedFit true true (some true) = some true ∧
    scopedFit true false (some true) = none :=
  ⟨rfl, rfl⟩

#print axioms positiveCheckDoesNotTransfer
#print axioms checkedFitCanBeUsed
#print axioms unknownFitIsNotNegativeFit
#print axioms equalFailureIsNotEqualFit
#print axioms sameAbsenceDifferentOutcome
#print axioms noAbsenceOnlyPredictor
#print axioms sameCandidateDifferentProtocol

end KuuOS.Madhyamaka.Ch01V12
