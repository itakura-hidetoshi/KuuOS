/- Ch. 20 v. 19: a small model of difference without independence. -/
namespace MMK20V19

inductive Dep : Bool → Bool → Prop
  | edge : Dep false true

def Independent (x y : Bool) : Prop := ¬ Dep x y

-- Classical equality is not the definition of causal linkage.
theorem distinctDependent : false ≠ true ∧ Dep false true :=
  ⟨Bool.noConfusion, Dep.edge⟩

theorem differenceNotIndependent : ¬ (∀ x y, x ≠ y → Independent x y) :=
  fun h => h false true distinctDependent.1 distinctDependent.2

theorem sameNotEvidence : false = false ∧ ¬ Dep false false :=
  ⟨rfl, fun h => nomatch h⟩

theorem scopedPair : (¬ false = true) ∧ ¬ Independent false true :=
  ⟨distinctDependent.1, fun h => h distinctDependent.2⟩

-- Treating the two options as literal logical complements changes the claim.
theorem complementReadingImpossible {α : Type} (x y : α)
    (notSame : ¬ x = y) (notDifferent : ¬ (x ≠ y)) : False :=
  notDifferent notSame

-- A shared name does not fix either the object or the directed lineage.
def publicId (_ : Bool) : Nat := 0

theorem sameIdWithoutReverseLineage :
    publicId true = publicId false ∧ true ≠ false ∧ ¬ Dep true false :=
  ⟨rfl, Bool.noConfusion, fun h => nomatch h⟩

-- Both branches deny one scoped hypothesis, not equality itself.
theorem rejectScopedHypothesis (C E : Prop)
    (same : ¬ (C ∧ E)) (different : ¬ (C ∧ ¬ E)) : ¬ C :=
  fun c => different ⟨c, fun e => same ⟨c, e⟩⟩

end MMK20V19

#print axioms MMK20V19.distinctDependent
#print axioms MMK20V19.differenceNotIndependent
#print axioms MMK20V19.sameNotEvidence
#print axioms MMK20V19.scopedPair
#print axioms MMK20V19.complementReadingImpossible
#print axioms MMK20V19.sameIdWithoutReverseLineage
#print axioms MMK20V19.rejectScopedHypothesis
