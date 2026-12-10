/- Synthetic observation and judgment model for MMK 5.8.
   It neither defines nirvana nor formalizes the root verse itself. -/
namespace Ch05V08

def Always (X : Nat → Prop) : Prop := ∀ t, X t
def Never (X : Nat → Prop) : Prop := ∀ t, ¬ X t

theorem arisingUndercutsNever (X : Nat → Prop) (i j : Nat)
    (before : ¬ X i) (now : X j) : ¬ Never X ∧ ¬ X i ∧ X j :=
  ⟨(fun h => h j now), before, now⟩

theorem cessationUndercutsAlways (X : Nat → Prop) (i j : Nat)
    (before : X i) (now : ¬ X j) : ¬ Always X ∧ X i ∧ ¬ X j :=
  ⟨(fun h => now (h j)), before, now⟩

theorem phasesMustDiffer (X : Nat → Prop) (i j : Nat)
    (pos : X i) (neg : ¬ X j) : i ≠ j :=
  fun eq => neg (eq ▸ pos)

theorem twoTimesDoNotSetATrajectory :
    ∃ X Y : Nat → Prop, ¬ X 0 ∧ X 1 ∧ ¬ Y 0 ∧ Y 1 ∧ X 2 ∧ ¬ Y 2 :=
  ⟨(fun n => n ≠ 0), (fun n => n = 1), (fun h => h rfl),
    (fun h => Nat.noConfusion h), (fun h => Nat.noConfusion h), rfl,
    (fun h => Nat.noConfusion h), (fun h => Nat.noConfusion (Nat.succ.inj h))⟩

theorem verifyWithBridge (O X : Prop) (o : O) (validates : O → X) : X :=
  validates o

theorem observedWithoutTruthBridge : ∃ O X : Prop, O ∧ ¬ X :=
  ⟨True, False, True.intro, fun h => h⟩

theorem notObservedAllowsBoth :
    (∃ O X : Prop, ¬ O ∧ X) ∧ (∃ O X : Prop, ¬ O ∧ ¬ X) :=
  ⟨⟨False, True, (fun h => h), True.intro⟩,
    ⟨False, False, (fun h => h), (fun h => h)⟩⟩

inductive Judgment where
  | hold | affirmed | denied

structure State (Record : Type) where
  record : Record
  retained : Judgment
  fixedView : Bool

def release {R : Type} (s : State R) : State R :=
  ⟨s.record, s.retained, false⟩

def suspend {R : Type} (s : State R) : State R :=
  ⟨s.record, .hold, false⟩

theorem releasePreservesRecordAndScopedJudgment {R : Type} (s : State R) :
    (release s).record = s.record ∧ (release s).retained = s.retained ∧
    (release s).fixedView = false := ⟨rfl, rfl, rfl⟩

theorem suspendIsNotDenial {R : Type} (s : State R) :
    (suspend s).record = s.record ∧ (suspend s).retained ≠ .denied :=
  ⟨rfl, fun h => Judgment.noConfusion h⟩

theorem sameRecordCanHaveDifferentJudgments (r : Nat) :
    ∃ s t : State Nat, s.record = t.record ∧ s.retained ≠ t.retained :=
  ⟨⟨r, .affirmed, false⟩, ⟨r, .hold, false⟩,
    rfl, fun h => Judgment.noConfusion h⟩

theorem holdDoesNotEstablishOpposite :
    ∃ P : Prop, (suspend (⟨0, .affirmed, true⟩ : State Nat)).retained = .hold ∧ P :=
  ⟨True, rfl, True.intro⟩

theorem observationCanRemainWithoutFixation :
    ∃ s : State Bool, s.record = true ∧ s.retained = .affirmed ∧ s.fixedView = false :=
  ⟨⟨true, .affirmed, false⟩, rfl, rfl, rfl⟩

theorem earlierVindicationDoesNotSetNewScope :
    ∃ valid : Nat → Prop, valid 0 ∧ ¬ valid 1 :=
  ⟨(fun n => n = 0), rfl, fun h => Nat.noConfusion h⟩

theorem noFixationDoesNotValidateTheMethod :
    ∃ s : State Bool, ∃ MethodValid : Prop, s.fixedView = false ∧ ¬ MethodValid :=
  ⟨⟨true, .affirmed, false⟩, False, rfl, fun h => h⟩

#print axioms arisingUndercutsNever
#print axioms cessationUndercutsAlways
#print axioms phasesMustDiffer
#print axioms twoTimesDoNotSetATrajectory
#print axioms verifyWithBridge
#print axioms observedWithoutTruthBridge
#print axioms notObservedAllowsBoth
#print axioms releasePreservesRecordAndScopedJudgment
#print axioms suspendIsNotDenial
#print axioms sameRecordCanHaveDifferentJudgments
#print axioms holdDoesNotEstablishOpposite
#print axioms observationCanRemainWithoutFixation
#print axioms earlierVindicationDoesNotSetNewScope
#print axioms noFixationDoesNotValidateTheMethod

-- Operational application is separate from holding or releasing a view.
theorem scopedUseWithoutFixation (E P Authority : Prop)
    (observed : E) (valid : E → P) (authorized : Authority)
    (s : State Bool) : (P ∧ Authority) ∧ (release s).fixedView = false :=
  ⟨⟨valid observed, authorized⟩, rfl⟩

theorem validatedStatementDoesNotGiveAuthority :
    ∃ E P Authority : Prop, E ∧ (E → P) ∧ P ∧ ¬ Authority :=
  ⟨True, True, False, True.intro, (fun e => e), True.intro, fun h => h⟩

theorem releasingDoesNotForceCounterView :
    ∃ s : State Bool, (release s).retained = .affirmed ∧
      (release s).fixedView = false :=
  ⟨⟨true, .affirmed, true⟩, rfl, rfl⟩

#print axioms scopedUseWithoutFixation
#print axioms validatedStatementDoesNotGiveAuthority
#print axioms releasingDoesNotForceCounterView

-- The two signs alone do not certify their chronological direction.
theorem phasePolarityAloneDoesNotOrderTimes :
    ∃ (X : Nat → Prop) (before after : Nat),
      ¬ X before ∧ X after ∧ ¬ before < after :=
  ⟨(fun n => n = 0), 1, 0, (fun h => Nat.noConfusion h),
    rfl, Nat.not_lt_zero 1⟩

theorem orderedArisingPreservesLocalEvidence (X : Nat → Prop)
    (i j : Nat) (order : i < j) (before : ¬ X i) (after : X j) :
    i < j ∧ ¬ Never X ∧ ¬ X i ∧ X j :=
  ⟨order, arisingUndercutsNever X i j before after⟩

#print axioms phasePolarityAloneDoesNotOrderTimes
#print axioms orderedArisingPreservesLocalEvidence

end Ch05V08
