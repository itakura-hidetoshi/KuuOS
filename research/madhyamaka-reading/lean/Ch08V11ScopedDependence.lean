namespace MMK0811

/-- Synthetic relation: its projections are role descriptions, not causes. -/
def ActorRole {A W : Type} (R : A → W → Prop) (a : A) : Prop := ∃ w, R a w
def WorkRole {A W : Type} (R : A → W → Prop) (w : W) : Prop := ∃ a, R a w

theorem jointWitnessProjects {A W : Type} {R : A → W → Prop} {a : A} {w : W}
    (h : R a w) : ActorRole R a ∧ WorkRole R w :=
  ⟨⟨w, h⟩, ⟨a, h⟩⟩

theorem rolesDoNotIdentifyPair :
    ∃ R : Bool → Bool → Prop, ActorRole R true ∧ WorkRole R false ∧ ¬ R true false :=
  ⟨fun a w => a = w, ⟨true, rfl⟩, ⟨false, rfl⟩, fun h => Bool.noConfusion h⟩

theorem mutualImplicationsHaveNoWitness :
    ∃ P Q : Prop, (P → Q) ∧ (Q → P) ∧ ¬ (P ∧ Q) :=
  ⟨False, False, fun h => h, fun h => h, fun h => h.1⟩

/-- An observation justifies a role only through an explicit soundness premise. -/
theorem certifiedWitnessProjects {A W : Type} {R Evidence : A → W → Prop}
    (sound : ∀ a w, Evidence a w → R a w) {a : A} {w : W}
    (h : Evidence a w) : ActorRole R a ∧ WorkRole R w :=
  jointWitnessProjects (sound a w h)

theorem relationMayBeUnobserved :
    ∃ R Evidence : Unit → Unit → Prop, R () () ∧ ¬ Evidence () () :=
  ⟨fun _ _ => True, fun _ _ => False, True.intro, fun h => h⟩

theorem enablingConditionNotSufficient :
    ∃ Occurs Ready : Prop, (Occurs → Ready) ∧ Ready ∧ ¬ Occurs :=
  ⟨False, True, fun _ => True.intro, True.intro, fun h => h⟩

#print axioms jointWitnessProjects
#print axioms rolesDoNotIdentifyPair
#print axioms mutualImplicationsHaveNoWitness
#print axioms certifiedWitnessProjects
#print axioms relationMayBeUnobserved
#print axioms enablingConditionNotSufficient

end MMK0811
