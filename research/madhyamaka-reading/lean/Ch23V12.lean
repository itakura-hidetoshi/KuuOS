import Lean
namespace Ch23V12

-- A necessity statement is not a sufficient-condition statement.
theorem noEventWithoutNecessary {C E : Prop} (h : E → C) (hc : ¬ C) :
    ¬ E := fun e => hc (h e)

theorem necessityNotSufficiency :
    ∃ C E : Prop, (E → C) ∧ C ∧ ¬ E :=
  ⟨True, False, False.elim, trivial, id⟩

theorem nonIntrinsicNotAbsent :
    ∃ Intrinsic Conventional : Prop, ¬ Intrinsic ∧ Conventional :=
  ⟨False, True, id, trivial⟩

-- Two routes are conditional; neither route is assumed universal.
structure Channel where
  externalCue : Bool
  internalCue : Bool
  responsive : Bool
  previous : Bool
  retain : Bool
  deriving DecidableEq, Repr

def stimulus (c : Channel) : Bool := c.externalCue || c.internalCue
def drive (c : Channel) : Bool := stimulus c && c.responsive
def residual (c : Channel) : Bool := c.previous && c.retain
def after (c : Channel) : Bool := drive c || residual c
def onset (c : Channel) : Bool := !c.previous && after c

theorem driveIff (c : Channel) :
    drive c = true ↔ (c.externalCue = true ∨ c.internalCue = true) ∧ c.responsive = true := by
  simp [drive,stimulus]

theorem driveNeedsCue (c : Channel) (h : drive c = true) : stimulus c = true := by
  have t := (driveIff c).mp h
  rcases t.1 with e | i <;> simp [stimulus, *]

theorem noCueNoDrive (c : Channel) (e : c.externalCue = false) (i : c.internalCue = false) :
    drive c = false := by simp [drive,stimulus,e,i]

theorem responseNecessary (c : Channel) (h : c.responsive = false) :
    drive c = false := by simp [drive,h]

theorem cueNotSufficient :
    stimulus ⟨true,false,false,false,false⟩ = true ∧
    drive ⟨true,false,false,false,false⟩ = false := by decide

theorem externalNotNecessary :
    drive ⟨false,true,true,false,false⟩ = true := by decide

theorem externalRemovalNotEnough :
    after ⟨false,true,true,false,false⟩ = true ∧
    onset ⟨false,true,true,false,false⟩ = true := by decide

theorem noDriveStillResidual :
    drive ⟨false,false,true,true,true⟩ = false ∧
    after ⟨false,false,true,true,true⟩ = true ∧
    onset ⟨false,false,true,true,true⟩ = false := by decide

theorem afterIff (c : Channel) :
    after c = true ↔
      ((c.externalCue = true ∨ c.internalCue = true) ∧ c.responsive = true) ∨
      (c.previous = true ∧ c.retain = true) := by
  simp [after,drive,stimulus,residual]

theorem stopIff (c : Channel) :
    after c = false ↔ drive c = false ∧ residual c = false := by
  simp [after]

theorem noDriveStopIff (c : Channel) (h : drive c = false) :
    after c = false ↔ c.previous = false ∨ c.retain = false := by
  rw [stopIff,h]
  cases c with
  | mk e i r p t => cases p <;> cases t <;> simp [residual]

theorem twoBlocksSuffice (c : Channel)
    (e : c.externalCue = false) (i : c.internalCue = false) (r : c.retain = false) :
    after c = false := by simp [after,drive,stimulus,residual,e,i,r]

theorem onsetIff (c : Channel) :
    onset c = true ↔ c.previous = false ∧ drive c = true := by
  cases c with
  | mk e i r p t => cases p <;> simp [onset,after,residual]

theorem noDriveNoOnset (c : Channel) (h : drive c = false) :
    onset c = false := by
  cases c with
  | mk e i r p t => cases p <;> simp_all [onset,after,residual]

theorem driveCanOccurWithoutOnset :
    drive ⟨true,false,true,true,true⟩ = true ∧
    onset ⟨true,false,true,true,true⟩ = false := by decide

def cutExternal (c : Channel) : Channel := { c with externalCue := false }
def cutCues (c : Channel) : Channel := { c with externalCue := false, internalCue := false }
def cutAll (c : Channel) : Channel := { cutCues c with retain := false }

theorem externalCutPreservesOther (c : Channel) :
    (cutExternal c).internalCue = c.internalCue ∧
    (cutExternal c).responsive = c.responsive ∧
    (cutExternal c).previous = c.previous ∧
    (cutExternal c).retain = c.retain := ⟨rfl,rfl,rfl,rfl⟩

theorem cueCutNoDrive (c : Channel) : drive (cutCues c) = false := by
  simp [drive,stimulus,cutCues]

theorem cueCutResidual (c : Channel) :
    after (cutCues c) = residual c := by simp [after,drive,stimulus,cutCues,residual]

theorem allCutStops (c : Channel) : after (cutAll c) = false := by
  simp [after,drive,stimulus,residual,cutAll,cutCues]

-- A favorable and an unfavorable channel are independent in this toy model.
structure PairState where
  favorable : Channel
  unfavorable : Channel
  deriving DecidableEq, Repr

def nextPair (s : PairState) : Bool × Bool := (after s.favorable,after s.unfavorable)
def cutFavorable (s : PairState) : PairState := { s with favorable := cutAll s.favorable }

theorem oneChannelCut (s : PairState) :
    nextPair (cutFavorable s) = (false,after s.unfavorable) := by
  simp [nextPair,cutFavorable,allCutStops]

theorem noFavorableDoesNotExcludeUnfavorable :
    nextPair ⟨⟨false,false,true,false,false⟩,⟨true,false,true,false,false⟩⟩ = (false,true) := by decide

-- Observations are not state or route certificates.
def seeExternal (w : Bool) (c : Channel) : Option Bool :=
  if w then some c.externalCue else none
def seeAfter (w : Bool) (c : Channel) : Option Bool :=
  if w then some (after c) else none

theorem missingDiffersFromAbsence :
    seeExternal false ⟨false,false,true,false,false⟩ ≠
    seeExternal true ⟨false,false,true,false,false⟩ := by decide

theorem sameMissingDifferentCue :
    seeExternal false ⟨true,false,true,false,false⟩ =
      seeExternal false ⟨false,false,true,false,false⟩ ∧
    drive ⟨true,false,true,false,false⟩ ≠ drive ⟨false,false,true,false,false⟩ := by decide

def internalCase : Channel := ⟨false,true,true,false,false⟩
def residualCase : Channel := ⟨false,false,true,true,true⟩
def receipt (c : Channel) : Option Bool × Option Bool :=
  (seeExternal true c, seeAfter true c)

theorem sameReceiptDifferentDrive :
    receipt internalCase = receipt residualCase ∧
    drive internalCase ≠ drive residualCase := by decide

theorem noDriveDecoder :
    ¬ ∃ f : Option Bool × Option Bool → Bool, ∀ c, f (receipt c) = drive c := by
  rintro ⟨f,h⟩
  have e := congrArg f sameReceiptDifferentDrive.1
  rw [h internalCase,h residualCase] at e
  exact sameReceiptDifferentDrive.2 e

theorem interventionSeparates :
    after (cutCues internalCase) ≠ after (cutCues residualCase) := by decide

-- If an intervention changes the hidden retention condition too, the test is not valid.
def reportAfterCueCut (c : Channel) : Bool := after (cutCues c)

theorem recoveryWithControlledCut (c : Channel) :
    reportAfterCueCut c = residual c := cueCutResidual c

theorem uncontrolledCutConfounds :
    after (cutAll internalCase) = after (cutAll residualCase) ∧
    residual internalCase ≠ residual residualCase := by decide


theorem bothChannelsPossible :
    nextPair ⟨⟨true,false,true,false,false⟩,⟨false,true,true,false,false⟩⟩ = (true,true) := by decide

def persist (n : Nat) (hold initial : Bool) : Bool :=
  match n with
  | 0 => initial
  | k+1 => (persist k hold initial) && hold

theorem persistsWithoutNewDrive (n : Nat) (b : Bool) :
    persist n true b = b := by
  induction n with
  | zero => rfl
  | succ n ih => simp [persist,ih]

theorem eventuallyStopsWhenHoldClosed (n : Nat) (b : Bool) :
    persist (n+1) false b = false := by simp [persist]

end Ch23V12
#eval Lean.versionString
#print axioms Ch23V12.noEventWithoutNecessary
#print axioms Ch23V12.necessityNotSufficiency
#print axioms Ch23V12.nonIntrinsicNotAbsent
#print axioms Ch23V12.driveIff
#print axioms Ch23V12.driveNeedsCue
#print axioms Ch23V12.noCueNoDrive
#print axioms Ch23V12.responseNecessary
#print axioms Ch23V12.cueNotSufficient
#print axioms Ch23V12.externalNotNecessary
#print axioms Ch23V12.externalRemovalNotEnough
#print axioms Ch23V12.noDriveStillResidual
#print axioms Ch23V12.afterIff
#print axioms Ch23V12.stopIff
#print axioms Ch23V12.noDriveStopIff
#print axioms Ch23V12.twoBlocksSuffice
#print axioms Ch23V12.onsetIff
#print axioms Ch23V12.noDriveNoOnset
#print axioms Ch23V12.driveCanOccurWithoutOnset
#print axioms Ch23V12.externalCutPreservesOther
#print axioms Ch23V12.cueCutNoDrive
#print axioms Ch23V12.cueCutResidual
#print axioms Ch23V12.allCutStops
#print axioms Ch23V12.oneChannelCut
#print axioms Ch23V12.noFavorableDoesNotExcludeUnfavorable
#print axioms Ch23V12.missingDiffersFromAbsence
#print axioms Ch23V12.sameMissingDifferentCue
#print axioms Ch23V12.sameReceiptDifferentDrive
#print axioms Ch23V12.noDriveDecoder
#print axioms Ch23V12.interventionSeparates
#print axioms Ch23V12.recoveryWithControlledCut
#print axioms Ch23V12.uncontrolledCutConfounds
#print axioms Ch23V12.bothChannelsPossible
#print axioms Ch23V12.persistsWithoutNewDrive
#print axioms Ch23V12.eventuallyStopsWhenHoldClosed
