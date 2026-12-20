import Mathlib
namespace Madhyamaka.Ch22V16

inductive Domain where
  | person | environment

def SharedFailure (candidate : Domain → Prop) : Prop :=
  (¬ candidate .person) ∧ (¬ candidate .environment)

theorem fromTwoLocalArguments (p : Domain → Prop)
    (a : ¬ p .person) (b : ¬ p .environment) : SharedFailure p := ⟨a, b⟩

theorem bridgeDirection (p : Domain → Prop)
    (a : ¬ p .person) (bridge : p .environment → p .person) :
    SharedFailure p := ⟨a, fun b => a (bridge b)⟩

def oneSided : Domain → Prop
  | .person => False
  | .environment => True

theorem noUnconditionalTransfer :
    (¬ oneSided .person) ∧ ¬ SharedFailure oneSided :=
  ⟨fun h => h, fun h => h.2 True.intro⟩

def noCandidate (_ : Domain) : Prop := False

def role : Domain → Bool
  | .person => false
  | .environment => true

theorem commonFailureDistinctRoles :
    SharedFailure noCandidate ∧ role .person ≠ role .environment :=
  ⟨⟨fun h => h, fun h => h⟩, fun h => Bool.noConfusion h⟩

theorem sharedFailureNotIdentity :
    SharedFailure noCandidate ∧ Domain.person ≠ Domain.environment :=
  ⟨⟨fun h => h, fun h => h⟩, fun h => Domain.noConfusion h⟩

structure Effect where
  possible : Domain → Prop
  actual : Domain → Prop
  observed : Domain → Prop
  licensed : Domain → Prop

def exampleEffects : Effect :=
  ⟨(fun _ => True), (fun | .person => True | .environment => False),
   (fun | .person => True | .environment => False), (fun _ => False)⟩

theorem possibleNotActual :
    SharedFailure noCandidate ∧ exampleEffects.possible .environment ∧
    ¬ exampleEffects.actual .environment :=
  ⟨⟨fun h => h, fun h => h⟩, True.intro, fun h => h⟩

theorem sameFailureDifferentEffects :
    SharedFailure noCandidate ∧ exampleEffects.actual .person ∧
    ¬ exampleEffects.actual .environment :=
  ⟨⟨fun h => h, fun h => h⟩, True.intro, fun h => h⟩

theorem observationNotPermission :
    exampleEffects.observed .person ∧ ¬ exampleEffects.licensed .person :=
  ⟨True.intro, fun h => h⟩

def amongPeers : Bool → Prop
  | false => False
  | true => True

theorem oneMemberNotAll :
    (¬ amongPeers false) ∧ ¬ (∀ i, ¬ amongPeers i) :=
  ⟨fun h => h, fun h => h true True.intro⟩

inductive Evidence (p : Prop) where
  | unexamined
  | refuted (reason : ¬ p)

theorem unexaminedAllowsCandidate :
    Nonempty (Evidence True) ∧ ¬ (¬ True) :=
  ⟨⟨.unexamined⟩, fun h => h True.intro⟩

end Madhyamaka.Ch22V16

#eval Lean.versionString
#print axioms Madhyamaka.Ch22V16.fromTwoLocalArguments
#print axioms Madhyamaka.Ch22V16.bridgeDirection
#print axioms Madhyamaka.Ch22V16.noUnconditionalTransfer
#print axioms Madhyamaka.Ch22V16.commonFailureDistinctRoles
#print axioms Madhyamaka.Ch22V16.sharedFailureNotIdentity
#print axioms Madhyamaka.Ch22V16.possibleNotActual
#print axioms Madhyamaka.Ch22V16.sameFailureDifferentEffects
#print axioms Madhyamaka.Ch22V16.observationNotPermission
#print axioms Madhyamaka.Ch22V16.oneMemberNotAll
#print axioms Madhyamaka.Ch22V16.unexaminedAllowsCandidate
