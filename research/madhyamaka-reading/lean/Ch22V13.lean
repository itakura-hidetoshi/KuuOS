namespace Madhyamaka.Ch22V13

structure History where
  earlierRole : Prop
  earlierFixation : Prop
  nowEnded : Prop
  scopeContinuity : Prop
  laterAbsenceClaim : Prop
  ethicalBenefit : Prop
  liberativeBenefit : Prop

def ScopedClosure (h : History) : Prop :=
  h.earlierRole ∧ h.scopeContinuity ∧ h.nowEnded

def ReifiedReversal (h : History) : Prop :=
  h.earlierFixation ∧ h.laterAbsenceClaim

def ordinary : History := ⟨True, False, True, True, True, True, False⟩
def fixation : History := ⟨True, True, True, True, True, True, False⟩
def mismatch : History := ⟨True, False, True, False, True, True, False⟩
def noLaterClaim : History := ⟨True, True, True, True, False, True, False⟩

theorem ordinaryClosure : ScopedClosure ordinary := ⟨True.intro, True.intro, True.intro⟩

theorem closureDoesNotRequireFixation : ScopedClosure ordinary ∧ ¬ ReifiedReversal ordinary :=
  ⟨ordinaryClosure, fun h => h.1⟩

theorem sameEndingAndClaimDifferentHistory :
    ordinary.nowEnded ∧ fixation.nowEnded ∧ ordinary.laterAbsenceClaim ∧
      fixation.laterAbsenceClaim ∧ ¬ ReifiedReversal ordinary ∧ ReifiedReversal fixation :=
  ⟨True.intro, True.intro, True.intro, True.intro, fun h => h.1, ⟨True.intro, True.intro⟩⟩

theorem mismatchedScopeDoesNotClose : ¬ ScopedClosure mismatch := fun h => h.2.1

theorem fixationDoesNotForceLaterClaim :
    noLaterClaim.earlierFixation ∧ ¬ noLaterClaim.laterAbsenceClaim :=
  ⟨True.intro, fun h => h⟩

theorem ethicalAndLiberativeEffectsSeparate :
    fixation.ethicalBenefit ∧ ¬ fixation.liberativeBenefit :=
  ⟨True.intro, fun h => h⟩

structure Record where
  history : History
  archivedValidity : Prop
  currentlyEffective : Prop
  downstreamEffect : Prop
  annihilationClaim : Prop

def retained : Record := ⟨ordinary, True, False, True, False⟩
def fixedWithoutAnnihilation : Record := ⟨fixation, True, False, True, False⟩

theorem closurePreservesPossibleHistoryAndEffects :
    ScopedClosure retained.history ∧ ¬ retained.currentlyEffective ∧
      retained.archivedValidity ∧ retained.downstreamEffect :=
  ⟨ordinaryClosure, (fun h => h), True.intro, True.intro⟩

theorem absenceClaimIsNotAnnihilation :
    fixedWithoutAnnihilation.history.earlierFixation ∧
      fixedWithoutAnnihilation.history.laterAbsenceClaim ∧
      ¬ fixedWithoutAnnihilation.annihilationClaim :=
  ⟨True.intro, True.intro, fun h => h⟩

theorem bridgeYieldsAttributedClaim (r : Record)
    (bridge : ReifiedReversal r.history → r.annihilationClaim)
    (h : ReifiedReversal r.history) : r.annihilationClaim := bridge h

#print axioms ordinaryClosure
#print axioms closureDoesNotRequireFixation
#print axioms sameEndingAndClaimDifferentHistory
#print axioms mismatchedScopeDoesNotClose
#print axioms fixationDoesNotForceLaterClaim
#print axioms ethicalAndLiberativeEffectsSeparate

#print axioms closurePreservesPossibleHistoryAndEffects
#print axioms absenceClaimIsNotAnnihilation
#print axioms bridgeYieldsAttributedClaim

end Madhyamaka.Ch22V13
