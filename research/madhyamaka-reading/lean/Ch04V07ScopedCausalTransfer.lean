import Mathlib

namespace Madhyamaka.Ch04V07

-- Synthetic model of a reusable argument, not a model of the aggregates.
structure Domain where
  Candidate : Type
  observation : Candidate → Bool
  earlier : Candidate → Bool
  claimed : Candidate → Prop
  productive : Candidate → Prop

def EarlierRequired (d : Domain) : Prop :=
  ∀ x, d.claimed x → d.earlier x = true

def OnsetRequiresNovelty (d : Domain) : Prop :=
  ∀ x, d.productive x → d.earlier x = false

def Targeted (d : Domain) : Prop := ∃ x, d.claimed x ∧ d.productive x

theorem sharedArgument (d : Domain) (hc : EarlierRequired d)
    (hp : OnsetRequiresNovelty d) : ¬ Targeted d := by
  rintro ⟨x, hx, hy⟩
  have h : true = false := (hc x hx).symm.trans (hp x hy)
  cases h

theorem indexedArgument {I : Type} (d : I → Domain)
    (hc : ∀ i, EarlierRequired (d i)) (hp : ∀ i, OnsetRequiresNovelty (d i)) :
    ∀ i, ¬ Targeted (d i) :=
  fun i => sharedArgument (d i) (hc i) (hp i)

def source : Domain where
  Candidate := Unit
  observation := fun _ => true
  earlier := fun _ => true
  claimed := fun _ => True
  productive := fun _ => False

def target : Domain where
  Candidate := Bool
  observation := fun _ => true
  earlier := id
  claimed := fun x => x = true
  productive := fun _ => True

def observedMatch (S T : Domain) (f : S.Candidate → T.Candidate) : Prop :=
  ∀ x, S.observation x = T.observation (f x)

theorem sourceEarlier : EarlierRequired source := fun _ _ => rfl

theorem sourceOnset : OnsetRequiresNovelty source := fun _ h => h.elim

theorem targetEarlier : EarlierRequired target := fun _ h => h

theorem observationAgreement : observedMatch source target (fun _ => true) :=
  fun _ => rfl

theorem targetOnsetFails : ¬ OnsetRequiresNovelty target := by
  intro h
  cases h true trivial

theorem targetHasWitness : Targeted target := ⟨true, rfl, trivial⟩

theorem observationDoesNotTransfer :
    ¬ Targeted source ∧ observedMatch source target (fun _ => true) ∧ Targeted target :=
  ⟨sharedArgument source sourceEarlier sourceOnset, observationAgreement, targetHasWitness⟩

def indexed : Bool → Domain
  | false => source
  | true => target

theorem oneIndexIsNotAll : (¬ Targeted (indexed false)) ∧
    ¬ (∀ i, ¬ Targeted (indexed i)) :=
  ⟨sharedArgument source sourceEarlier sourceOnset, fun h => h true targetHasWitness⟩

-- A proof can refute the specified claim/role combination while a role still has instances.
def ordinary : Domain where
  Candidate := Bool
  observation := fun _ => true
  earlier := id
  claimed := fun x => x = true
  productive := fun x => x = false

theorem refutationIsNotElimination : (¬ Targeted ordinary) ∧
    (∃ x, ordinary.productive x) :=
  ⟨sharedArgument ordinary (fun _ h => h) (fun _ h => h), ⟨false, rfl⟩⟩

-- Even an identity correspondence on the same candidate type can miss a role.
theorem sameInputsDifferentRole :
    (∀ x : Bool, ordinary.observation x = target.observation x) ∧
    (∀ x : Bool, ordinary.earlier x = target.earlier x) ∧
    (∀ x : Bool, ordinary.claimed x ↔ target.claimed x) ∧
    (∃ x : Bool, ordinary.productive x) ∧
    (¬ Targeted ordinary) ∧ Targeted target :=
  ⟨fun _ => rfl, fun _ => rfl, fun _ => Iff.rfl,
    refutationIsNotElimination.2, refutationIsNotElimination.1, targetHasWitness⟩

-- This reusable schema does not require every domain to use a temporal test.
theorem sharedSchema {I : Type} (C : I → Type)
    (claim role test : (i : I) → C i → Prop)
    (hc : ∀ i x, claim i x → test i x)
    (hr : ∀ i x, role i x → ¬ test i x) :
    ∀ i, ¬ ∃ x, claim i x ∧ role i x := by
  rintro i ⟨x, a, b⟩
  exact hr i x b (hc i x a)

-- Same token under condition removal does not imply the same designation survives.
structure Retest (X : Type) where
  noCondition : X → Prop
  sameToken : X → Prop
  sameDesignation : X → Prop

def survivesDesignation {X : Type} (r : Retest X) (x : X) : Prop :=
  r.noCondition x ∧ r.sameToken x ∧ r.sameDesignation x

def drift : Retest Unit := ⟨fun _ => True, fun _ => True, fun _ => False⟩

theorem tokenIsNotDesignation : drift.noCondition () ∧ drift.sameToken () ∧
    ¬ survivesDesignation drift () := ⟨trivial, trivial, fun h => h.2.2⟩

-- No role witness and no joint witness do not refute the candidate on its own.
theorem outsideRoleNotSettled : source.claimed () ∧ ¬ source.productive () ∧
    ¬ Targeted source :=
  ⟨trivial, fun h => h, sharedArgument source sourceEarlier sourceOnset⟩

-- Two completions of the same reported outcome; both satisfy the bridge implications.
def PeerBridge (independent survives role : Prop) : Prop :=
  (independent → survives) ∧ (role → ¬ survives)

theorem sameReportUnderdetermines {Report : Prop} (seen : Report) :
    (Report ∧ PeerBridge False False True ∧ ¬ (False : Prop)) ∧
    (Report ∧ PeerBridge True True False ∧ (True : Prop)) :=
  ⟨⟨seen, ⟨fun h => h, fun _ h => h⟩, fun h => h⟩,
   ⟨seen, ⟨fun _ => trivial, fun h => h.elim⟩, trivial⟩⟩

#print axioms sharedArgument
#print axioms indexedArgument
#print axioms sourceEarlier
#print axioms sourceOnset
#print axioms targetEarlier
#print axioms observationAgreement
#print axioms targetOnsetFails
#print axioms targetHasWitness
#print axioms observationDoesNotTransfer
#print axioms oneIndexIsNotAll
#print axioms refutationIsNotElimination
#print axioms sameInputsDifferentRole
#print axioms sharedSchema
#print axioms tokenIsNotDesignation
#print axioms outsideRoleNotSettled
#print axioms sameReportUnderdetermines

end Madhyamaka.Ch04V07
