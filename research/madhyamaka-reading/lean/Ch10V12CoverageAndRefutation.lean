namespace MMK.Ch10V12

inductive Route where
  | byCounterpart
  | withoutCounterpart

inductive OtherScope where
  | observedInContext

def noScopedRoute : Route → Prop
  | .byCounterpart => False
  | .withoutCounterpart => False

def otherScopeWitness (_ : OtherScope) : Prop := True

theorem reject_only_covered_goal {Goal A B : Prop}
    (cover : Goal → A ∨ B) (noA : ¬ A) (noB : ¬ B) : ¬ Goal := by
  intro h
  cases cover h with
  | inl a => exact noA a
  | inr b => exact noB b

theorem zero_routes_not_zero_observations :
    (∀ r, ¬ noScopedRoute r) ∧ ∃ o, otherScopeWitness o := by
  constructor
  · intro r h
    cases r <;> exact h
  · exact ⟨.observedInContext, True.intro⟩

theorem rejection_of_first_not_rejection_of_second :
    ∃ A B : Prop, (¬ A) ∧ B :=
  ⟨False, True, id, True.intro⟩

theorem scoped_goal_with_no_cover_can_survive :
    ∃ Goal A B : Prop, Goal ∧ (¬ A) ∧ (¬ B) ∧
      ¬ (Goal → A ∨ B) := by
  refine ⟨True, False, False, True.intro, id, id, ?_⟩
  intro h
  cases h True.intro with
  | inl ha => exact ha
  | inr hb => exact hb

theorem stable_evidence_for_one_not_for_all {D E : Prop}
    (h : D ∨ ¬ D) (ns : ¬ (E ∧ D)) (ni : ¬ (E ∧ ¬ D)) : ¬ E :=
  reject_only_covered_goal (fun e => h.elim
    (fun d => Or.inl ⟨e, d⟩) (fun nd => Or.inr ⟨e, nd⟩)) ns ni

#print axioms reject_only_covered_goal
#print axioms zero_routes_not_zero_observations
#print axioms rejection_of_first_not_rejection_of_second
#print axioms scoped_goal_with_no_cover_can_survive
#print axioms stable_evidence_for_one_not_for_all

end MMK.Ch10V12
