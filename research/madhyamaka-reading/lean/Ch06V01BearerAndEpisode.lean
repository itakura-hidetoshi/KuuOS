/- A scoped synthetic distinction for MMK 6.1; not a theory of mind. -/
namespace Ch06V01

def Role (Person Episode : Prop) : Prop := Person ∧ Episode

theorem roleRequiresEpisode (P E : Prop) (r : Role P E) : E := r.2

theorem noSameRoleWithoutEpisode (P E : Prop) (n : ¬ E) : ¬ Role P E :=
  fun r => n r.2

theorem personAndCapacityDoNotEstablishEpisode :
    ∃ P C E : Prop, P ∧ C ∧ ¬ E ∧ ¬ Role P E :=
  ⟨True, True, False, True.intro, True.intro, (fun h => h),
    noSameRoleWithoutEpisode True False (fun h => h)⟩

theorem capacityAndEpisodeCanCoexist :
    ∃ P C E : Prop, P ∧ C ∧ E ∧ Role P E :=
  ⟨True, True, True, True.intro, True.intro, True.intro,
    ⟨True.intro, True.intro⟩⟩

theorem absentNowDoesNotExcludeLaterRole :
    ∃ P : Prop, ∃ E : Nat → Prop, P ∧ ¬ Role P (E 0) ∧ Role P (E 1) :=
  ⟨True, (fun n => n = 1), True.intro,
    (fun r => Nat.noConfusion r.2), ⟨True.intro, rfl⟩⟩

theorem oldRoleDoesNotEntailFreshEpisode :
    ∃ P Old New : Prop, Role P Old ∧ ¬ New :=
  ⟨True, True, False, ⟨True.intro, True.intro⟩, fun h => h⟩

theorem oldRoleCanSupportButNotSuffice :
    ∃ P Old Cue New : Prop,
      (Role P Old → Cue → New) ∧ Role P Old ∧ ¬ Cue ∧ ¬ New :=
  ⟨True, True, False, False, (fun _ c => c),
    ⟨True.intro, True.intro⟩, (fun h => h), (fun h => h)⟩

theorem oldRoleAndCueCanBeUsed (P Old Cue New : Prop)
    (old : Role P Old) (cue : Cue) (bridge : Role P Old → Cue → New) : New :=
  bridge old cue

theorem prerequisitesAloneCanBothBeAbsent :
    ∃ E R : Prop, (E → R) ∧ (R → E) ∧ ¬ E ∧ ¬ R :=
  ⟨False, False, (fun h => h), (fun h => h), (fun h => h), (fun h => h)⟩

theorem prerequisitesAloneCanBothBePresent :
    ∃ E R : Prop, (E → R) ∧ (R → E) ∧ E ∧ R :=
  ⟨True, True, (fun h => h), (fun h => h), True.intro, True.intro⟩

theorem noEventUnderExplicitPriorGate (Prior New : Prop)
    (need : New → Prior) (absence : ¬ Prior) : ¬ New :=
  fun h => absence (need h)

theorem absentPriorRoleCanPermitNew :
    ∃ Prior New : Prop, ¬ Prior ∧ New :=
  ⟨False, True, (fun h => h), True.intro⟩

theorem roleSupportAlreadyIncludesEpisode (E Label : Prop)
    (alreadyNeeds : Label → E) (priorLabel : Label) : E :=
  alreadyNeeds priorLabel

theorem sameIndexTransportsEvidence (E : Nat → Prop)
    (i j : Nat) (same : i = j) (old : E i) : E j := same ▸ old

theorem similarNameDoesNotIdentifyEpisode :
    ∃ (tag : Nat → Nat) (i j : Nat), tag i = tag j ∧ i ≠ j :=
  ⟨(fun _ => 0), 0, 1, rfl, fun h => Nat.noConfusion h⟩

#print axioms roleRequiresEpisode
#print axioms noSameRoleWithoutEpisode
#print axioms personAndCapacityDoNotEstablishEpisode
#print axioms capacityAndEpisodeCanCoexist
#print axioms absentNowDoesNotExcludeLaterRole
#print axioms oldRoleDoesNotEntailFreshEpisode
#print axioms oldRoleCanSupportButNotSuffice
#print axioms oldRoleAndCueCanBeUsed
#print axioms prerequisitesAloneCanBothBeAbsent
#print axioms prerequisitesAloneCanBothBePresent
#print axioms noEventUnderExplicitPriorGate
#print axioms absentPriorRoleCanPermitNew
#print axioms roleSupportAlreadyIncludesEpisode
#print axioms sameIndexTransportsEvidence
#print axioms similarNameDoesNotIdentifyEpisode

-- Account for the person as well as the episode index.
def ScopedRole {A : Type} (P : A → Prop) (E : A → Nat → Prop)
    (a : A) (i : Nat) : Prop := Role (P a) (E a i)

theorem matchingPersonAndEpisodeTransportRole {A : Type}
    (P : A → Prop) (E : A → Nat → Prop) (a b : A) (i j : Nat)
    (samePerson : a = b) (sameEpisode : i = j) (r : ScopedRole P E a i) :
    ScopedRole P E b j := samePerson ▸ sameEpisode ▸ r

theorem sameEpisodeIndexDoesNotIdentifyPerson :
    ∃ E : Bool → Nat → Prop, E true 0 ∧ ¬ E false 0 :=
  ⟨(fun a _ => a = true), rfl, fun h => Bool.noConfusion h⟩

theorem roleFromPersonAndEpisode (P E : Prop)
    (person : P) (event : E) : Role P E := ⟨person, event⟩

#print axioms matchingPersonAndEpisodeTransportRole
#print axioms sameEpisodeIndexDoesNotIdentifyPerson
#print axioms roleFromPersonAndEpisode

end Ch06V01

namespace Ch06V01

-- Same person and episode may retain a role while the level changes.
def intensitySample (_ : Bool) (_ : Nat) (later : Bool) : Nat :=
  match later with
  | false => 1
  | true => 2

theorem samePersonAndEpisodeAllowVariation :
    ∃ (I : Bool → Nat → Bool → Nat) (a : Bool) (e : Nat),
      Role True (I a e false ≠ 0) ∧ Role True (I a e true ≠ 0) ∧
      I a e false ≠ I a e true :=
  ⟨intensitySample, true, 0, ⟨True.intro, fun h => Nat.noConfusion h⟩,
    ⟨True.intro, fun h => Nat.noConfusion h⟩,
    fun h => Nat.noConfusion (Nat.succ.inj h)⟩

theorem supportedEarlierPhaseDoesNotSetLaterPhase :
    ∃ (E : Bool → Nat → Bool → Prop) (a : Bool) (e : Nat),
      Role True (E a e false) ∧ ¬ Role True (E a e true) :=
  ⟨(fun _ _ t => t = false), true, 0, ⟨True.intro, rfl⟩,
    fun r => Bool.noConfusion r.2⟩

#print axioms samePersonAndEpisodeAllowVariation
#print axioms supportedEarlierPhaseDoesNotSetLaterPhase

end Ch06V01
