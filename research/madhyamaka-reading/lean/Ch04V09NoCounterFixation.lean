import Mathlib

namespace Madhyamaka.Ch04V09

-- Synthetic disputation model, not a formalization of emptiness.
def RefutesGiven (test thesis : Prop) : Prop := test → thesis → False

theorem applyInScope {C P : Prop} (h : RefutesGiven C P) (c : C) : ¬ P :=
  h c

theorem validShapeDoesNotOpenScope : RefutesGiven False True ∧ True :=
  ⟨fun c _ => c, True.intro⟩

theorem localRefutationNotGlobal {I : Type} {C P : I → Prop}
    (refute : ∀ i, RefutesGiven (C i) (P i))
    (outside : ∃ i, ¬ C i ∧ P i) :
    (∀ i, C i → ¬ P i) ∧ ¬ (∀ i, ¬ P i) := by
  exact ⟨refute, fun all =>
    match outside with
    | ⟨i, _, p⟩ => all i p⟩

def condition (i : Bool) : Prop := i = false

def claim (i : Bool) : Prop := i = true

theorem sharpBoundary : (∀ i, condition i → ¬ claim i) ∧
    ¬ (∀ i, ¬ claim i) := by
  apply localRefutationNotGlobal
  · intro i a b
    have clash : false = true := a.symm.trans b
    cases clash
  · refine ⟨true, ?_, rfl⟩
    intro h
    cases h

-- An independent rival is not the logical negation of a thesis.
def Exclusive (P Q : Prop) : Prop := P → Q → False

theorem exclusivityDoesNotSettleRival : Exclusive False False ∧
    (¬ (False : Prop)) ∧ (¬ (False : Prop)) :=
  ⟨fun a _ => a, fun a => a, fun a => a⟩

theorem exhaustivenessDoesSettleRival {P Q : Prop} (h : P ∨ Q) (n : ¬ P) : Q := by
  cases h with
  | inl p => exact (n p).elim
  | inr q => exact q

-- Each side must support its own operative test; the method is shared.
structure Review where
  OpponentTest : Prop
  OwnTest : Prop
  OpponentClaim : Prop
  OwnClaim : Prop
  attackOpponent : RefutesGiven OpponentTest OpponentClaim
  attackOwn : RefutesGiven OwnTest OwnClaim

theorem twoReviewDirections (r : Review) :
    (r.OpponentTest → ¬ r.OpponentClaim) ∧ (r.OwnTest → ¬ r.OwnClaim) :=
  ⟨r.attackOpponent, r.attackOwn⟩

def asymmetry : Review where
  OpponentTest := True
  OwnTest := False
  OpponentClaim := False
  OwnClaim := True
  attackOpponent := fun _ p => p
  attackOwn := fun c _ => c

theorem sameTestRuleDifferentSupport :
    asymmetry.OpponentTest ∧ (¬ asymmetry.OpponentClaim) ∧
    (¬ asymmetry.OwnTest) ∧ asymmetry.OwnClaim :=
  ⟨True.intro, asymmetry.attackOpponent True.intro, fun h => h, True.intro⟩

-- Local refutation is compatible with ordinary processes in this model.
theorem regularityAfterRefutation {C P Process : Prop}
    (r : RefutesGiven C P) (c : C) (p : Process) : ¬ P ∧ Process :=
  ⟨r c, p⟩

-- A trace can foil both universal extremes without denying all change.
structure Trace where
  first : Bool
  middle : Bool
  last : Bool

def Fixed (s : Trace) : Prop := s.first = s.middle ∧ s.middle = s.last

def AlwaysChanges (s : Trace) : Prop := s.first ≠ s.middle ∧ s.middle ≠ s.last

def mixed : Trace := ⟨false, false, true⟩

theorem incompatibleExtremes (s : Trace) : Exclusive (Fixed s) (AlwaysChanges s) :=
  fun f a => a.1 f.1

theorem neitherExtremeStillChanges : (¬ Fixed mixed) ∧ (¬ AlwaysChanges mixed) ∧
    mixed.middle ≠ mixed.last := by
  refine ⟨?_, ?_, ?_⟩
  · intro h
    have clash : false = true := h.2
    cases clash
  · exact fun h => h.1 rfl
  · intro h
    change false = true at h
    cases h

-- A review requirement and a valid inference are independent inputs.
structure Critique where
  NoExemption : Prop
  Test : Prop
  Thesis : Prop

def CanReject (c : Critique) : Prop :=
  c.NoExemption ∧ c.Test ∧ RefutesGiven c.Test c.Thesis

theorem reviewedRejection {c : Critique} (h : CanReject c) : ¬ c.Thesis :=
  h.2.2 h.2.1

def openButUnsound : Critique := ⟨True, True, True⟩

theorem opennessDoesNotMakeInferenceValid : openButUnsound.NoExemption ∧
    openButUnsound.Test ∧ ¬ CanReject openButUnsound :=
  ⟨True.intro, True.intro, fun h => h.2.2 True.intro True.intro⟩

-- The existence of a reply is not evidence establishing its objection.
theorem replyNotCounterproof {P : Prop} (p : P) :
    (∃ _ : Unit, True) ∧ ¬ (¬ P) :=
  ⟨⟨(), True.intro⟩, fun ref => ref p⟩

-- Require the same evidence gate in both directions; truth alone is not a receipt.
inductive Side where
  | own | other

def EvidenceGate (available condition thesis : Side → Prop) (s : Side) : Prop :=
  available s ∧ condition s ∧ RefutesGiven (condition s) (thesis s)

theorem gateRejectsBothWays {a c p : Side → Prop} {s : Side}
    (g : EvidenceGate a c p s) : ¬ p s :=
  g.2.2 g.2.1

def available : Side → Prop
  | .own => False
  | .other => True

theorem sharedGateDifferentReceipts :
    EvidenceGate available (fun _ => True) (fun _ => False) .other ∧
    (True ∧ ¬ EvidenceGate available (fun _ => True) (fun _ => False) .own) :=
  ⟨⟨True.intro, True.intro, fun _ h => h⟩, True.intro, fun h => h.1⟩

#print axioms applyInScope
#print axioms validShapeDoesNotOpenScope
#print axioms localRefutationNotGlobal
#print axioms sharpBoundary
#print axioms exclusivityDoesNotSettleRival
#print axioms exhaustivenessDoesSettleRival
#print axioms twoReviewDirections
#print axioms sameTestRuleDifferentSupport
#print axioms regularityAfterRefutation
#print axioms incompatibleExtremes
#print axioms neitherExtremeStillChanges
#print axioms reviewedRejection
#print axioms opennessDoesNotMakeInferenceValid
#print axioms replyNotCounterproof
#print axioms gateRejectsBothWays
#print axioms sharedGateDifferentReceipts

end Madhyamaka.Ch04V09
