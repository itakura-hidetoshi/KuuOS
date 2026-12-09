import Lean

namespace Madhyamaka.Ch02V23

def AtMostOne {R E : Type} (rel : R → E → Prop) : Prop :=
  ∀ r e f, rel r e → rel r f → e = f

def Separates {R E : Type} (rel : R → E → Prop) : Prop :=
  ∀ r s e f, rel r e → rel s f → e ≠ f → r ≠ s

theorem separate_of_at_most_one {R E : Type} (rel : R → E → Prop)
    (h : AtMostOne rel) : Separates rel := by
  intro r s e f hre hsf hne hrs
  cases hrs
  exact hne (h r e f hre hsf)

theorem at_most_one_of_separate {R E : Type} [DecidableEq E]
    (rel : R → E → Prop) (h : Separates rel) : AtMostOne rel := by
  intro r e f hre hrf
  by_cases hEq : e = f
  · exact hEq
  · exact False.elim (h r r e f hre hrf hEq rfl)

theorem same_relation_iff {R E : Type} [DecidableEq E] (rel : R → E → Prop) :
    AtMostOne rel ↔ Separates rel :=
  ⟨separate_of_at_most_one rel, at_most_one_of_separate rel⟩

def coarse (_ : Unit) (_ : Bool) : Prop := True

def exactScope (r e : Bool) : Prop := r = e

theorem shared_person_two_events :
    coarse () false ∧ coarse () true ∧ false ≠ true :=
  ⟨True.intro, True.intro, Bool.noConfusion⟩

theorem coarse_not_at_most_one : ¬ AtMostOne coarse := by
  intro h
  exact shared_person_two_events.2.2 (h () false true True.intro True.intro)

theorem scoped_at_most_one : AtMostOne exactScope := by
  intro r e f hre hrf
  exact hre.symm.trans hrf

def owner (_ : Bool) : Unit := ()

theorem distinct_scoped_roles_same_owner :
    exactScope false false ∧ exactScope true true ∧ false ≠ true ∧ owner false = owner true :=
  ⟨rfl, rfl, Bool.noConfusion, rfl⟩

def byGroup (role : Bool) (event : Bool × Bool) : Prop := role = event.1

theorem one_group_can_have_two_subevents :
    byGroup false (false, false) ∧ byGroup false (false, true) ∧
      (false, false) ≠ (false, true) :=
  ⟨rfl, rfl, fun h => Bool.noConfusion (congrArg Prod.snd h)⟩

theorem group_boundary_still_rejects_other_group :
    ¬ byGroup false (true, false) := by
  intro h
  exact Bool.noConfusion h

theorem globally_distinct_pair_does_not_prevent_local_collision :
    (∃ r s : Bool, ∃ e f : Bool × Bool,
      byGroup r e ∧ byGroup s f ∧ r ≠ s ∧ e ≠ f) ∧
    ¬ AtMostOne byGroup := by
  have hb : false ≠ true := Bool.noConfusion
  refine ⟨⟨false, true, (false, false), (true, false), rfl, rfl, hb, ?_⟩, ?_⟩
  · exact fun eq => hb (congrArg Prod.fst eq)
  · intro h
    obtain ⟨ha, hb', hne⟩ := one_group_can_have_two_subevents
    exact hne (h false (false, false) (false, true) ha hb')

#print axioms globally_distinct_pair_does_not_prevent_local_collision
#print axioms one_group_can_have_two_subevents
#print axioms group_boundary_still_rejects_other_group
#print axioms separate_of_at_most_one
#print axioms at_most_one_of_separate
#print axioms same_relation_iff
#print axioms shared_person_two_events
#print axioms coarse_not_at_most_one
#print axioms scoped_at_most_one
#print axioms distinct_scoped_roles_same_owner

end Madhyamaka.Ch02V23
