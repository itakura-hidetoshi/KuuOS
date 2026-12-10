/- Synthetic scope-and-origin model; not a proof of MMK 7.6. -/
namespace Ch07V06ScopedRoles

inductive Role where
  | basic | derivative

inductive Purpose where
  | origin | other

-- Evidence of availability to act, not a claim of causal production.
inductive Permit : Role → Role → Purpose → Type where
  | basicToDerivative : Permit .basic .derivative .origin
  | derivativeToBasic : Permit .derivative .basic .origin
  | basicOther : Permit .basic .basic .other

structure Record where
  basicObserved : Bool
  derivativeObserved : Bool
  basicFromDerivative : Bool
  derivativeFromBasic : Bool
  jointApproved : Bool

def ready (s : Record) : Role → Bool
  | .basic => s.basicObserved
  | .derivative => s.derivativeObserved

def eligible {r t : Role} {p : Purpose} (s : Record)
    (_ : Permit r t p) : Prop := ready s r = true

def basicOnly : Record := ⟨true, false, false, false, false⟩

def approveTogether (s : Record) : Record :=
  { s with jointApproved := true, basicObserved := true, derivativeObserved := true }

theorem basicActionWithoutNamedOrigin :
    eligible basicOnly Permit.basicToDerivative ∧ basicOnly.basicFromDerivative = false :=
  ⟨rfl, rfl⟩

theorem noExchangeOfBasicForDerivative :
    ¬ eligible basicOnly Permit.derivativeToBasic := by
  intro h
  cases h

theorem ownRoleNotOriginPermit : Permit .basic .basic .origin → False := by
  intro h
  cases h

theorem otherPurposeNotOrigin : Permit .basic .basic .other →
    Permit .basic .basic .origin → False := by
  intro _ h
  exact ownRoleNotOriginPermit h

theorem jointKeepsOrigins (s : Record) :
    (approveTogether s).basicFromDerivative = s.basicFromDerivative ∧
    (approveTogether s).derivativeFromBasic = s.derivativeFromBasic := ⟨rfl, rfl⟩

theorem jointBothScoped (s : Record) :
    eligible (approveTogether s) Permit.basicToDerivative ∧
    eligible (approveTogether s) Permit.derivativeToBasic := ⟨rfl, rfl⟩

theorem jointDoesNotSupplyEarlierGuard :
    eligible (approveTogether basicOnly) Permit.derivativeToBasic ∧
    ¬ eligible basicOnly Permit.derivativeToBasic := ⟨rfl, noExchangeOfBasicForDerivative⟩

theorem sameObservedPairDifferentOrigins :
    ∃ a b : Record, a.basicObserved = b.basicObserved ∧
      a.derivativeObserved = b.derivativeObserved ∧ a.jointApproved = b.jointApproved ∧
      a.basicFromDerivative ≠ b.basicFromDerivative := by
  exact ⟨approveTogether basicOnly, ⟨true, true, true, false, true⟩,
    rfl, rfl, rfl, by intro h; cases h⟩

-- These ranks express a strict explanatory convention, not clock time.
theorem noMutualStrictRank (b d : Nat) (hbd : b < d) (hdb : d < b) : False :=
  (Nat.lt_irrefl b) (Nat.lt_trans hbd hdb)

-- Joint recognition does not assert either directed origin.
theorem jointWithoutDirectedOrigin :
    (approveTogether basicOnly).jointApproved = true ∧
    (approveTogether basicOnly).basicFromDerivative = false ∧
    (approveTogether basicOnly).derivativeFromBasic = false := ⟨rfl, rfl, rfl⟩

-- Registering evidence later can leave a real origin untouched.
structure OriginAudit where
  directedOrigin : Bool
  evidenceRegistered : Bool

def registerEvidence (s : OriginAudit) : OriginAudit :=
  { s with evidenceRegistered := true }

theorem laterEvidencePreservesOrigin (s : OriginAudit) :
    (registerEvidence s).directedOrigin = s.directedOrigin ∧
    (registerEvidence s).evidenceRegistered = true := ⟨rfl, rfl⟩

#print axioms basicActionWithoutNamedOrigin
#print axioms noExchangeOfBasicForDerivative
#print axioms ownRoleNotOriginPermit
#print axioms otherPurposeNotOrigin
#print axioms jointKeepsOrigins
#print axioms jointBothScoped
#print axioms jointDoesNotSupplyEarlierGuard
#print axioms sameObservedPairDifferentOrigins

#print axioms noMutualStrictRank
#print axioms jointWithoutDirectedOrigin
#print axioms laterEvidencePreservesOrigin

end Ch07V06ScopedRoles
