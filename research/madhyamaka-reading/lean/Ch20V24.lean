import Mathlib

namespace KuuOS.Madhyamaka.Ch20V24

-- Synthetic scope checks, not a proof of the verse.
theorem no_scoped_fruit_under_coverage {X : Type} {F J N : X → Prop}
    (coverage : ∀ x, F x → J x ∨ N x)
    (noJ : ¬ ∃ x, F x ∧ J x) (noN : ¬ ∃ x, F x ∧ N x) : ¬ ∃ x, F x :=
  fun h => match h with
  | ⟨x, f⟩ => (coverage x f).elim (fun j => noJ ⟨x, f, j⟩) (fun n => noN ⟨x, f, n⟩)

theorem scoped_complement_exclusions_compatible {X : Type} (J : X → Prop) :
    (¬ ∃ x, False ∧ J x) ∧ (¬ ∃ x, False ∧ ¬ J x) :=
  ⟨fun ⟨_, h, _⟩ => h, fun ⟨_, h, _⟩ => h⟩

theorem unscoped_complement_exclusions_conflict {J : Prop}
    (noJ : ¬ J) (noNotJ : ¬ ¬ J) : False := noNotJ noJ

theorem no_attribution_of_no_fruit {A F : Prop}
    (needsFruit : A → F) (noFruit : ¬ F) : ¬ A :=
  fun a => noFruit (needsFruit a)

structure Case where
  configured : Bool
  triggered : Bool
  observed : Bool

def produces (c : Case) : Bool := c.configured && c.triggered

def idle : Case := ⟨true, false, false⟩
def unobserved : Case := ⟨true, true, false⟩

theorem configuration_without_fruit : idle.configured = true ∧ produces idle = false :=
  ⟨rfl, rfl⟩

theorem unobserved_fruit_possible : unobserved.observed = false ∧ produces unobserved = true :=
  ⟨rfl, rfl⟩

theorem same_observation_different_fruit :
    idle.observed = unobserved.observed ∧ produces idle ≠ produces unobserved :=
  ⟨rfl, Bool.noConfusion⟩

theorem one_branch_failure_does_not_supply_other :
    ∃ J N : Prop, ¬ J ∧ ¬ N :=
  ⟨False, False, fun h => h, fun h => h⟩

#print axioms no_scoped_fruit_under_coverage
#print axioms scoped_complement_exclusions_compatible
#print axioms unscoped_complement_exclusions_conflict
#print axioms no_attribution_of_no_fruit
#print axioms configuration_without_fruit
#print axioms unobserved_fruit_possible
#print axioms same_observation_different_fruit
#print axioms one_branch_failure_does_not_supply_other

end KuuOS.Madhyamaka.Ch20V24
