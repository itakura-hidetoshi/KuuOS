/-!
MMK / T1564 08.04: scoped evidence for several roles.
Missing evidence is not inferred from a missing registry entry.
-/
namespace Madhyamaka.Ch08V04

structure Scope where
  links : Bool → Prop
  action : Bool → Prop
  actor : Bool → Prop
  means : Bool → Prop
  actionCover : ∀ a, action a → ∃ c, links c
  actorCover : ∀ a, actor a → ∃ c, links c
  meansCover : ∀ a, means a → ∃ c, links c

theorem noSupportedRoles (s : Scope) (closed : ∀ c, ¬ s.links c) :
    (∀ a, ¬ s.action a) ∧ (∀ a, ¬ s.actor a) ∧ (∀ a, ¬ s.means a) := by
  refine ⟨?_, ?_, ?_⟩
  · intro a ha
    obtain ⟨c, hc⟩ := s.actionCover a ha
    exact closed c hc
  · intro a ha
    obtain ⟨c, hc⟩ := s.actorCover a ha
    exact closed c hc
  · intro a ha
    obtain ⟨c, hc⟩ := s.meansCover a ha
    exact closed c hc

def altScope : Scope where
  links c := c = true
  action a := a = true
  actor a := a = true
  means a := a = false
  actionCover _ _ := ⟨true, rfl⟩
  actorCover _ _ := ⟨true, rfl⟩
  meansCover _ _ := ⟨true, rfl⟩

theorem missingOneLinkDoesNotRemoveRoles :
    (¬ altScope.links false) ∧ altScope.action true ∧
      altScope.actor true ∧ altScope.means false := by
  refine ⟨?_, rfl, rfl, rfl⟩
  intro h
  cases h

def emptyScope : Scope where
  links _ := False
  action _ := False
  actor _ := False
  means _ := False
  actionCover _ h := False.elim h
  actorCover _ h := False.elim h
  meansCover _ h := False.elim h

def listed (_ : Bool) : Prop := True

theorem listedDoesNotCertifyRole :
    listed true ∧ listed false ∧ ¬ emptyScope.actor true ∧ ¬ emptyScope.means false :=
  ⟨True.intro, True.intro, fun h => h, fun h => h⟩

structure Attempt where
  observed : Bool
  intendedResult : Bool

def failedAttempt : Attempt := ⟨true, false⟩

theorem failedAttemptStillObserved :
    failedAttempt.observed = true ∧ failedAttempt.intendedResult = false :=
  ⟨rfl, rfl⟩

def actionReceipt (id : Bool) : Prop := id = true
def actorReceipt (id : Bool) : Prop := id = false
def meansReceipt (id : Bool) : Prop := id = true

theorem separateReceiptsDoNotJoin :
    (∃ id, actionReceipt id) ∧ (∃ id, actorReceipt id) ∧
      (∃ id, meansReceipt id) ∧
      ¬ (∃ id, actionReceipt id ∧ actorReceipt id ∧ meansReceipt id) := by
  refine ⟨⟨true, rfl⟩, ⟨false, rfl⟩, ⟨true, rfl⟩, ?_⟩
  rintro ⟨id, ha, hb, _⟩
  cases ha.symm.trans hb

#print axioms noSupportedRoles
#print axioms missingOneLinkDoesNotRemoveRoles
#print axioms listedDoesNotCertifyRole
#print axioms failedAttemptStillObserved
#print axioms separateReceiptsDoNotJoin
end Madhyamaka.Ch08V04
