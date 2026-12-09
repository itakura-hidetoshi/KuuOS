/-!
# MMK 4.3 — fruit-indexed cause and capability (synthetic)
Actual production, capacity, attempted activation, and current
presence are distinct. These types do not define rūpa or prove MMK.
-/
namespace MadhyamakaReading.Ch04V03

def CalledCause {C E : Type}
    (produced : C → E → Prop) (c : C) (e : E) : Prop :=
  produced c e

theorem noActualRoleForAbsentFruit (C E : Type)
    (produced : C → E → Prop) (occurred : E → Prop)
    (c : C) (e : E) (sound : produced c e → occurred e)
    (absent : ¬ occurred e) : ¬ CalledCause produced c e :=
  fun role => absent (sound role)

theorem noActualRoleAtAllNeedsCoverage (C E : Type)
    (produced : C → E → Prop) (occurred : E → Prop)
    (c : C) (sound : ∀ e, produced c e → occurred e)
    (absent : ∀ e, ¬ occurred e) : ¬ ∃ e, CalledCause produced c e := by
  intro h
  obtain ⟨e, he⟩ := h
  exact absent e (sound e he)

inductive Fruit where
  | intended
  | other

def occurred : Fruit → Prop
  | .intended => False
  | .other => True

def produced (_ : Unit) (e : Fruit) : Prop := occurred e

def capable (_ : Unit) (_ : Fruit) : Prop := True

def attempted (_ : Unit) (_ : Fruit) : Prop := True

theorem capacityCanPrecedeActualRole :
    capable () .intended ∧ ¬ CalledCause produced () .intended :=
  ⟨True.intro, fun h => h⟩

theorem attemptedActivationCanLackTargetEffect :
    attempted () .intended ∧ ¬ occurred .intended :=
  ⟨True.intro, fun h => h⟩

theorem missingTargetDoesNotExcludeOtherFruit :
    (¬ occurred .intended) ∧ CalledCause produced () .other :=
  ⟨fun h => h, True.intro⟩

def presentNow (_ : Fruit) : Prop := False

theorem pastActualRoleNeedNotRequireCurrentFruit :
    CalledCause produced () .other ∧ ¬ presentNow .other :=
  ⟨True.intro, fun h => h⟩

theorem sufficientActivationAndCapacityYieldOccurrence
    (capacity activation occurs : Prop)
    (sufficient : capacity → activation → occurs)
    (hc : capacity) (ha : activation) : occurs :=
  sufficient hc ha

-- This second model keeps occurrence independent of the candidate's capacity.
inductive Candidate where
  | pending
  | actual

def eligibleWithConditions (_ : Candidate) (_ : Unit) : Prop := True

def actualContribution : Candidate → Unit → Prop
  | .pending, _ => False
  | .actual, _ => True

def sharedOccurrence (_ : Unit) : Prop := True

theorem occurrenceDoesNotSelectOneCapableCandidate :
    sharedOccurrence () ∧ eligibleWithConditions .pending () ∧
      eligibleWithConditions .actual () ∧
      (¬ CalledCause actualContribution .pending ()) ∧
      CalledCause actualContribution .actual () :=
  ⟨True.intro, True.intro, True.intro, fun h => h, True.intro⟩

inductive Cutoff where
  | early
  | late

inductive Kind where
  | artifact

inductive Token where
  | thisArtifact

def kindOf : Token → Kind
  | .thisArtifact => .artifact

def capableOfKind (_ : Candidate) (_ : Kind) : Prop := True

def occurredBy (_ : Token) : Cutoff → Prop
  | .early => False
  | .late => True

def contributedBy (_ : Candidate) (e : Token) (t : Cutoff) : Prop := occurredBy e t

theorem earlierAbsenceDoesNotRefuteLaterOccurrence :
    capableOfKind .actual (kindOf .thisArtifact) ∧
      (¬ occurredBy .thisArtifact .early) ∧
      (¬ contributedBy .actual .thisArtifact .early) ∧
      occurredBy .thisArtifact .late ∧
      contributedBy .actual .thisArtifact .late :=
  ⟨True.intro, fun h => h, fun h => h, True.intro, True.intro⟩

#print axioms noActualRoleForAbsentFruit
#print axioms noActualRoleAtAllNeedsCoverage
#print axioms capacityCanPrecedeActualRole
#print axioms attemptedActivationCanLackTargetEffect
#print axioms missingTargetDoesNotExcludeOtherFruit
#print axioms pastActualRoleNeedNotRequireCurrentFruit
#print axioms sufficientActivationAndCapacityYieldOccurrence

#print axioms occurrenceDoesNotSelectOneCapableCandidate

#print axioms earlierAbsenceDoesNotRefuteLaterOccurrence

end MadhyamakaReading.Ch04V03
