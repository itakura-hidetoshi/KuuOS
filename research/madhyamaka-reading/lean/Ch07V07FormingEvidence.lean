/- Synthetic stage-scoped evidence; not a causal account of MMK 7.7. -/
namespace Ch07V07FormingEvidence

inductive Stage where
  | unborn | forming | complete

inductive InputKind where
  | independent | ownResult

inductive FirstCheck : Stage → InputKind → Prop where
  | working : FirstCheck .forming .independent
  | finished : FirstCheck .complete .independent

inductive Release : Stage → Prop where
  | finished : Release .complete

structure Observation where
  tick : Nat
  stage : Stage
  kind : InputKind

def checked (o : Observation) : Prop := FirstCheck o.stage o.kind

def independentAt (tick : Nat) : Observation := ⟨tick, .forming, .independent⟩
def ownAt (tick : Nat) : Observation := ⟨tick, .forming, .ownResult⟩

theorem formingMayBeChecked : FirstCheck .forming .independent := .working

theorem formingDoesNotAuthorizeRelease : ¬ Release .forming := by
  intro h
  cases h

theorem noCheckOfUnborn (k : InputKind) : ¬ FirstCheck .unborn k := by
  intro h
  cases h

theorem ownResultNoCheck (s : Stage) : ¬ FirstCheck s .ownResult := by
  intro h
  cases h

theorem sameTickDifferentEligibility (t : Nat) :
    (independentAt t).tick = (ownAt t).tick ∧
    checked (independentAt t) ∧ ¬ checked (ownAt t) :=
  ⟨rfl, .working, ownResultNoCheck .forming⟩

theorem checkDoesNotProveRelease :
    ∃ s : Stage, FirstCheck s .independent ∧ ¬ Release s :=
  ⟨.forming, .working, formingDoesNotAuthorizeRelease⟩

theorem releaseRequiresCompletion (s : Stage) : Release s → s = .complete := by
  intro h
  cases h
  rfl

theorem seededMayActWithinStage (t : Nat) :
    ∃ o : Observation, o.tick = t ∧ o.stage = .forming ∧ checked o :=
  ⟨independentAt t, rfl, rfl, .working⟩

-- Logical consequence of a stipulated basis requirement, not its proof.
theorem noActIfBasisAbsent (canAct basis : Prop)
    (requiresBasis : canAct → basis) (absent : ¬ basis) : ¬ canAct :=
  fun act => absent (requiresBasis act)

theorem necessaryBasisIsNotSufficient :
    ∃ canAct basis : Prop, (canAct → basis) ∧ basis ∧ ¬ canAct :=
  ⟨False, True, fun h => False.elim h, True.intro, fun h => h⟩

#print axioms formingMayBeChecked
#print axioms formingDoesNotAuthorizeRelease
#print axioms noCheckOfUnborn
#print axioms ownResultNoCheck
#print axioms sameTickDifferentEligibility
#print axioms checkDoesNotProveRelease
#print axioms releaseRequiresCompletion
#print axioms seededMayActWithinStage

#print axioms noActIfBasisAbsent
#print axioms necessaryBasisIsNotSufficient

end Ch07V07FormingEvidence
