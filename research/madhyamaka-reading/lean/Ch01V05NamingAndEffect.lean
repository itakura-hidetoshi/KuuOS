/- Synthetic naming policy, not a model of Buddhist causation. -/
set_option autoImplicit false
set_option warningAsError true

namespace Madhyamaka.Ch01V05

inductive Trace where
  | linked | unrelated | noEffect

def eligible (_x : Trace) : Prop := True

def observed : Trace → Nat → Prop
  | .linked, 0 | .unrelated, 0 | .noEffect, 0 => False
  | .linked, _ + 1 | .unrelated, _ + 1 => True
  | .noEffect, _ + 1 => False

-- A positive naming judgment in this policy requires a linked record.
def named : Trace → Nat → Prop
  | .linked, _ + 1 => True
  | _, _ => False

-- Model truth in a completed trace, not what the time-zero observer knows.
def attributed : Trace → Prop
  | .linked => True
  | _ => False

theorem candidate_is_not_yet_named (x : Trace) :
    eligible x ∧ ¬ named x 0 := by
  cases x <;> exact ⟨True.intro, fun h => h⟩

theorem same_prefix_different_outcomes :
    (observed .linked 0 ↔ observed .noEffect 0) ∧
    eligible .linked ∧ eligible .noEffect ∧
    attributed .linked ∧ ¬ attributed .noEffect := by
  exact ⟨Iff.rfl, True.intro, True.intro, True.intro, fun h => h⟩

theorem absence_of_current_name_does_not_exclude_attribution :
    ¬ named .linked 0 ∧ attributed .linked ∧ named .linked 1 :=
  ⟨fun h => h, True.intro, True.intro⟩

theorem observation_does_not_fix_the_name :
    observed .linked 1 ∧ observed .unrelated 1 ∧
    named .linked 1 ∧ ¬ named .unrelated 1 :=
  ⟨True.intro, True.intro, True.intro, fun h => h⟩

theorem name_requires_link_in_model (x : Trace) (t : Nat) :
    named x t → attributed x ∧ observed x t := by
  cases x <;> cases t <;> intro h
  all_goals first | exact ⟨True.intro, True.intro⟩ | exact False.elim h

/- Separate two-input mechanism suggested by the critique. -/
def effect (a b : Bool) : Bool := a && b

def independentlySufficient (a : Bool) : Prop :=
  ∀ b : Bool, effect a b = true

theorem effective_but_not_independently_sufficient :
    effect true true = true ∧ effect false true = false ∧
    ¬ independentlySufficient true := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  have h0 : false = true := h false
  exact Bool.noConfusion h0

#print axioms effective_but_not_independently_sufficient

#print axioms candidate_is_not_yet_named
#print axioms same_prefix_different_outcomes
#print axioms absence_of_current_name_does_not_exclude_attribution
#print axioms observation_does_not_fix_the_name
#print axioms name_requires_link_in_model

end Madhyamaka.Ch01V05
