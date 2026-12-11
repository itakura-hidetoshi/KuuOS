import Lean

namespace Madhyamaka.Ch07V21

/-- Synthetic claim classes; not an ontology of arising. -/
inductive Kind where
  | fixedPresent | fixedAbsent | fixedBoth | contextual

def covered (k : Kind) : Prop :=
  k = .fixedPresent ∨ k = .fixedAbsent ∨ k = .fixedBoth

theorem scoped_exclusion {A : Type} (claim : A → Prop) (kind : A → Kind)
    (cover : ∀ a, claim a → covered (kind a))
    (noPresent : ∀ a, kind a = .fixedPresent → ¬ claim a)
    (noAbsent : ∀ a, kind a = .fixedAbsent → ¬ claim a)
    (noBoth : ∀ a, kind a = .fixedBoth → ¬ claim a) :
    ∀ a, ¬ claim a := by
  intro a ha
  rcases cover a ha with h | h | h
  · exact noPresent a h ha
  · exact noAbsent a h ha
  · exact noBoth a h ha

def transitionClaim (k : Kind) : Prop := k = .contextual

theorem contextual_not_covered : ¬ covered .contextual := by
  intro h
  rcases h with h | h | h <;> cases h

theorem three_fail_but_transition :
    (∀ k, covered k → ¬ transitionClaim k) ∧ (∃ k, transitionClaim k) := by
  constructor
  · intro k hk ht
    cases ht
    exact contextual_not_covered hk
  · exact ⟨.contextual, rfl⟩

def presentAt (t : Bool) : Prop := t = true

theorem scoped_change : ¬ presentAt false ∧ presentAt true := by
  exact ⟨fun h => Bool.noConfusion h, rfl⟩

theorem no_same_scope_both (t : Bool) : ¬ (presentAt t ∧ ¬ presentAt t) :=
  fun h => h.2 h.1

/-- Independent observation flags say nothing about the world without a bridge. -/
def negativeReport (seen : Bool) : Prop := seen = true

theorem no_report_not_world_negation :
    ¬ negativeReport false ∧ presentAt true :=
  ⟨fun h => Bool.noConfusion h, rfl⟩

#print axioms scoped_exclusion
#print axioms contextual_not_covered
#print axioms three_fail_but_transition
#print axioms scoped_change
#print axioms no_same_scope_both
#print axioms no_report_not_world_negation

end Madhyamaka.Ch07V21
