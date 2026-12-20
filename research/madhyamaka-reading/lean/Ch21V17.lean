namespace Ch21V17

structure Episode where
  occurred : Bool
  activeNow : Bool
  continues : Bool
  pastRecord : Bool
  stopObserved : Bool
  entityExists : Bool
  permanentlyEnded : Bool
  transitionPermitted : Bool

def stoppedRetained : Episode := ⟨true, false, false, true, true, true, true, false⟩
def stoppedUnrecorded : Episode := ⟨true, false, false, false, true, false, true, false⟩
def unobservedStop : Episode := ⟨true, false, false, true, false, true, false, true⟩
def unobservedActive : Episode := ⟨true, true, true, true, false, true, false, true⟩

theorem laterAbsenceConflictsWithPersistence
    (existsAt : Nat → Prop) (first last : Nat) (hlt : first < last)
    (persists : ∀ i j, i < j → existsAt i → existsAt j)
    (earlier : existsAt first) (absent : ¬ existsAt last) : False :=
  absent (persists first last hlt earlier)

theorem stoppingDoesNotUndoPast :
    stoppedRetained.continues = false ∧ stoppedRetained.occurred = true ∧
      stoppedRetained.pastRecord = true := by decide

theorem fixedStopOppositeArchive :
    stoppedRetained.stopObserved = stoppedUnrecorded.stopObserved ∧
      stoppedRetained.continues = stoppedUnrecorded.continues ∧
      stoppedRetained.pastRecord ≠ stoppedUnrecorded.pastRecord := by decide

theorem noArchiveDoesNotUndoEvent :
    stoppedUnrecorded.pastRecord = false ∧ stoppedUnrecorded.occurred = true := by decide

theorem pastArchiveDoesNotGrantCurrentAbility :
    stoppedRetained.pastRecord = true ∧ stoppedRetained.activeNow = false := by decide

theorem unobservedStopCanMaskBothStates :
    unobservedStop.stopObserved = false ∧ unobservedActive.stopObserved = false ∧
      unobservedStop.continues = false ∧ unobservedActive.continues = true := by decide

def pausedCapable : Episode := ⟨true, true, false, true, true, true, false, true⟩
def pausedUnderBan : Episode := ⟨true, true, false, true, true, true, false, false⟩

theorem stoppingCompatibleWithExisting :
    stoppedRetained.continues = false ∧ stoppedRetained.entityExists = true := by decide

theorem stoppedDoesNotSetAbility :
    pausedCapable.continues = stoppedRetained.continues ∧
      pausedCapable.activeNow ≠ stoppedRetained.activeNow := by decide

theorem pausedDoesNotDetermineRestartPermission :
    pausedCapable.continues = false ∧ pausedCapable.permanentlyEnded = false ∧
      pausedCapable.transitionPermitted = true ∧
      pausedUnderBan.continues = false ∧ pausedUnderBan.permanentlyEnded = false ∧
      pausedUnderBan.transitionPermitted = false := by decide

theorem stoppedCanEndOrPause :
    pausedCapable.continues = stoppedRetained.continues ∧
      pausedCapable.permanentlyEnded ≠ stoppedRetained.permanentlyEnded := by decide

inductive Next : Episode → Episode → Prop where
  | resume : Next pausedCapable unobservedActive

theorem restartWitnessAfterPause :
    pausedCapable.continues = false ∧
      ∃ e, Next pausedCapable e ∧ e.continues = true :=
  ⟨rfl, unobservedActive, Next.resume, rfl⟩

#print axioms laterAbsenceConflictsWithPersistence
#print axioms stoppingDoesNotUndoPast
#print axioms fixedStopOppositeArchive
#print axioms noArchiveDoesNotUndoEvent
#print axioms pastArchiveDoesNotGrantCurrentAbility
#print axioms unobservedStopCanMaskBothStates
#print axioms stoppingCompatibleWithExisting
#print axioms stoppedDoesNotSetAbility
#print axioms pausedDoesNotDetermineRestartPermission
#print axioms stoppedCanEndOrPause
#print axioms restartWitnessAfterPause

end Ch21V17
