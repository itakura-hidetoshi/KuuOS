namespace Madhyamaka.Ch03V05

def Role {P C E : Type} (occurs : C → E → Prop)
    (applies : P → C → E → Prop) (p : P) (c : C) : Prop :=
  ∃ e, occurs c e ∧ applies p c e

theorem no_occurrence_no_local_role {P C E : Type}
    {occurs : C → E → Prop} {applies : P → C → E → Prop}
    {p : P} {c : C} (h : ∀ e, ¬ occurs c e) :
    ¬ Role occurs applies p c := by
  rintro ⟨e, he, _⟩
  exact h e he

theorem shared_occurrence_two_attributions {A E : Type}
    {actual : E → Prop} {label : A → E → Prop}
    {a b : A} {e : E} (he : actual e)
    (ha : label a e) (hb : label b e) :
    ∃ w, actual w ∧ label a w ∧ label b w :=
  ⟨e, he, ha, hb⟩

inductive Channel where
  | eye | another

inductive Occurs : Channel → Unit → Prop where
  | visual : Occurs .eye ()

def Applies (_ : Unit) (_ : Channel) (_ : Unit) : Prop := True
def Capable (_ : Unit) (_ : Channel) : Prop := True

theorem model_role_does_not_cross_channels :
    Role Occurs Applies () .eye ∧
    ¬ Role Occurs Applies () .another := by
  constructor
  · exact ⟨(), Occurs.visual, True.intro⟩
  · apply no_occurrence_no_local_role
    intro e he
    cases he

theorem model_capability_without_local_role :
    Capable () .another ∧ ¬ Role Occurs Applies () .another :=
  ⟨True.intro, model_role_does_not_cross_channels.2⟩

def Alias (_ : Bool) (_ : Unit) : Prop := True

theorem model_two_distinct_labels_one_occurrence :
    (false : Bool) ≠ true ∧
      (∃ e : Unit, Occurs .eye e ∧ Alias false e ∧ Alias true e) ∧
      ¬ (∃ e₁ e₂ : Unit, e₁ ≠ e₂ ∧ Occurs .eye e₁ ∧ Occurs .eye e₂) := by
  refine ⟨Bool.noConfusion, ?_, ?_⟩
  · exact shared_occurrence_two_attributions Occurs.visual True.intro True.intro
  · rintro ⟨⟨⟩, ⟨⟩, h, _, _⟩
    exact h rfl

#print axioms no_occurrence_no_local_role
#print axioms shared_occurrence_two_attributions
#print axioms model_role_does_not_cross_channels
#print axioms model_capability_without_local_role
#print axioms model_two_distinct_labels_one_occurrence

end Madhyamaka.Ch03V05
