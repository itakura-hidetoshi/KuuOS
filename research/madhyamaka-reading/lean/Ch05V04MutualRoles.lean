namespace Madhyamaka.Ch05V04

structure Roles where
  applies : Prop
  targetRole : Prop

def TargetNeedsMark (r : Roles) : Prop := r.targetRole → r.applies
def MarkNeedsTarget (r : Roles) : Prop := r.applies → r.targetRole

theorem noTargetOfNoApplication (r : Roles) (h : TargetNeedsMark r)
    (noApp : ¬ r.applies) : ¬ r.targetRole :=
  fun b => noApp (h b)

theorem noApplicationOfNoTarget (r : Roles) (h : MarkNeedsTarget r)
    (noTarget : ¬ r.targetRole) : ¬ r.applies :=
  fun m => noTarget (h m)

def live : Roles := ⟨True, True⟩
def absent : Roles := ⟨False, False⟩
def markedOnly : Roles := ⟨True, False⟩
def targetOnly : Roles := ⟨False, True⟩

theorem bothRolesWithBothBridges :
    TargetNeedsMark live ∧ MarkNeedsTarget live ∧ live.applies ∧ live.targetRole :=
  ⟨fun _ => True.intro, fun _ => True.intro, True.intro, True.intro⟩

theorem neitherRoleWithBothBridges :
    TargetNeedsMark absent ∧ MarkNeedsTarget absent ∧ ¬ absent.applies ∧ ¬ absent.targetRole :=
  ⟨fun h => h, fun h => h, fun h => h, fun h => h⟩

theorem firstDirectionAloneDoesNotGiveReverse :
    TargetNeedsMark markedOnly ∧ ¬ markedOnly.targetRole ∧ markedOnly.applies :=
  ⟨fun _ => True.intro, fun h => h, True.intro⟩

theorem reverseAloneDoesNotGiveFirst :
    MarkNeedsTarget targetOnly ∧ ¬ targetOnly.applies ∧ targetOnly.targetRole :=
  ⟨fun _ => True.intro, fun h => h, True.intro⟩

inductive Observation where
  | confirmed
  | refuted
  | unknown

def Compatible (o : Observation) (p : Prop) : Prop :=
  match o with
  | .confirmed => p
  | .refuted => ¬ p
  | .unknown => True

theorem unknownDoesNotChooseWorld :
    Compatible .unknown live.applies ∧ Compatible .unknown absent.applies ∧
      live.applies ∧ ¬ absent.applies :=
  ⟨True.intro, True.intro, True.intro, fun h => h⟩

theorem refutedTransportsWithMatchedBridge (r : Roles)
    (h : TargetNeedsMark r) (n : Compatible .refuted r.applies) :
    Compatible .refuted r.targetRole :=
  noTargetOfNoApplication r h n

def byScope (i : Bool) : Roles :=
  match i with
  | false => absent
  | true => live

theorem refutationDoesNotCrossScopes :
    (∀ i, TargetNeedsMark (byScope i) ∧ MarkNeedsTarget (byScope i)) ∧
      ¬ (byScope false).applies ∧ (byScope true).targetRole := by
  refine ⟨?_, fun h => h, True.intro⟩
  intro i
  cases i
  · exact ⟨fun h => h, fun h => h⟩
  · exact ⟨fun _ => True.intro, fun _ => True.intro⟩

theorem noRoleWithAnAvailableObject :
    Nonempty Unit ∧ ¬ absent.targetRole := ⟨⟨()⟩, fun h => h⟩

theorem preexistingRecognitionWithoutNewApplication :
    let newApplication := False
    let recognizesExisting := True
    ¬ newApplication ∧ recognizesExisting := ⟨fun h => h, True.intro⟩

structure MarkState where
  hasTrait : Prop
  newlyArises : Prop
  characterizes : Prop
  isConfirmed : Prop

def alreadyCharacterized : MarkState := ⟨True, False, True, False⟩
def traitOutsideCriterion : MarkState := ⟨True, False, False, False⟩

theorem noNewMarkButTraitAndFunction :
    ¬ alreadyCharacterized.newlyArises ∧ alreadyCharacterized.hasTrait ∧
      alreadyCharacterized.characterizes :=
  ⟨fun h => h, True.intro, True.intro⟩

theorem unconfirmedButCharacterizing :
    ¬ alreadyCharacterized.isConfirmed ∧ alreadyCharacterized.characterizes :=
  ⟨fun h => h, True.intro⟩

theorem traitNeedNotCharacterizeInScope :
    traitOutsideCriterion.hasTrait ∧ ¬ traitOutsideCriterion.characterizes :=
  ⟨True.intro, fun h => h⟩

#print axioms noTargetOfNoApplication
#print axioms noApplicationOfNoTarget
#print axioms bothRolesWithBothBridges
#print axioms neitherRoleWithBothBridges
#print axioms firstDirectionAloneDoesNotGiveReverse
#print axioms reverseAloneDoesNotGiveFirst
#print axioms unknownDoesNotChooseWorld
#print axioms refutedTransportsWithMatchedBridge
#print axioms refutationDoesNotCrossScopes
#print axioms noRoleWithAnAvailableObject
#print axioms preexistingRecognitionWithoutNewApplication

#print axioms noNewMarkButTraitAndFunction
#print axioms unconfirmedButCharacterizing
#print axioms traitNeedNotCharacterizeInScope

end Madhyamaka.Ch05V04
