import Init

namespace Madhyamaka.Ch01V07

/- An indexed model of component records, not a semantics of the verse. -/
theorem sameIndexImpossible {ι : Type} (P : ι → Prop) (i : ι) :
    ¬ (P i ∧ ¬ P i) := fun h => h.2 h.1

structure Record where
  leftReady : Bool
  rightReady : Bool
  leftJoin : Bool
  rightJoin : Bool

def bothReady (r : Record) : Prop := r.leftReady = true ∧ r.rightReady = true

def complete (r : Record) : Prop := bothReady r ∧ r.leftJoin = r.rightJoin

theorem mixedParts_notComplete :
    let r : Record := ⟨true, false, true, true⟩
    r.leftReady = true ∧ r.rightReady = false ∧ ¬ complete r := by
  dsimp
  refine ⟨rfl, rfl, ?_⟩
  intro h
  cases h.1.2

theorem readinessDoesNotDecideCompletion :
    ¬ ∃ classify : Bool → Bool → Prop,
      ∀ r : Record, classify r.leftReady r.rightReady ↔ complete r := by
  intro ⟨classify, hc⟩
  have a : complete ⟨true, true, true, true⟩ := ⟨⟨rfl, rfl⟩, rfl⟩
  have c := (hc ⟨true, true, true, true⟩).2 a
  have bad := (hc ⟨true, true, true, false⟩).1 c
  have impossible : true = false := bad.2
  cases impossible

theorem complete_iff_join_of_ready (r : Record) (h : bothReady r) :
    complete r ↔ r.leftJoin = r.rightJoin :=
  ⟨fun c => c.2, fun c => ⟨h, c⟩⟩

/- Opposing records on two indices become inconsistent only after a
   justified identification within this fixed predicate. -/
theorem incompatibleWhenIdentified {ι : Type} (P : ι → Prop)
    {i j : ι} (hi : P i) (hj : ¬ P j) : i ≠ j := by
  intro eq
  exact hj (eq ▸ hi)

theorem distinctIndicesCanDiffer :
    ∃ P : Bool → Prop, P true ∧ ¬ P false := by
  refine ⟨fun b => b = true, rfl, ?_⟩
  intro h
  cases h

#print axioms incompatibleWhenIdentified
#print axioms distinctIndicesCanDiffer
#print axioms sameIndexImpossible
#print axioms mixedParts_notComplete
#print axioms readinessDoesNotDecideCompletion
#print axioms complete_iff_join_of_ready

end Madhyamaka.Ch01V07
