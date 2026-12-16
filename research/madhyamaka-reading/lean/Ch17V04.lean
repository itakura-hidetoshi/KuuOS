namespace MMK17V04

inductive Orientation where
  | restraint | nonrestraint

structure Snapshot where
  observedManifest : Option Bool
  recordedOrientation : Option Orientation

def hasRecordedOrientation (x : Snapshot) (o : Orientation) : Prop :=
  x.recordedOrientation = some o

def quietRestraint : Snapshot := ⟨some false, some .restraint⟩
def quietNonrestraint : Snapshot := ⟨some false, some .nonrestraint⟩
def quietUnknown : Snapshot := ⟨some false, none⟩
def manifestRestraint : Snapshot := ⟨some true, some .restraint⟩

theorem quiet_can_have_recorded_restraint :
    quietRestraint.observedManifest = some false ∧ hasRecordedOrientation quietRestraint .restraint :=
  ⟨rfl, rfl⟩

theorem equal_display_not_equal_orientation :
    quietRestraint.observedManifest = quietNonrestraint.observedManifest ∧
    quietRestraint.recordedOrientation ≠ quietNonrestraint.recordedOrientation := by
  constructor
  · rfl
  · intro h
    have ho : Orientation.restraint = Orientation.nonrestraint := Option.some.inj h
    cases ho

theorem no_record_not_witnessed (o : Orientation) :
    ¬ hasRecordedOrientation quietUnknown o := by
  intro h
  change (none : Option Orientation) = some o at h
  cases h

theorem orientation_can_have_different_displays :
    quietRestraint.recordedOrientation = manifestRestraint.recordedOrientation ∧
    quietRestraint.observedManifest ≠ manifestRestraint.observedManifest := by
  constructor
  · rfl
  · intro h
    have hf : false = true := Option.some.inj h
    cases hf

def unobserved : Snapshot := ⟨none, none⟩

theorem unobserved_not_checked_quiet : unobserved.observedManifest ≠ some false := by
  intro h
  change (none : Option Bool) = some false at h
  cases h

structure World where
  visible : Snapshot
  currentOrientation : Orientation

theorem same_record_does_not_determine_actual :
    ∃ x y : World, x.visible = y.visible ∧
      hasRecordedOrientation x.visible .restraint ∧ x.currentOrientation ≠ y.currentOrientation := by
  refine ⟨⟨quietRestraint, .restraint⟩, ⟨quietRestraint, .nonrestraint⟩, rfl, rfl, ?_⟩
  intro h
  cases h

#print axioms unobserved_not_checked_quiet
#print axioms same_record_does_not_determine_actual
#print axioms quiet_can_have_recorded_restraint
#print axioms equal_display_not_equal_orientation
#print axioms no_record_not_witnessed
#print axioms orientation_can_have_different_displays

end MMK17V04
