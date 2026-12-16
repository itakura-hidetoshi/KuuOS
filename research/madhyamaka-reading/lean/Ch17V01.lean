namespace MMK17V01

def Outcome (seed condition : Prop) : Prop := seed ∧ condition

theorem seed_not_sufficient : ∃ s c : Prop, s ∧ ¬ Outcome s c :=
  ⟨True, False, trivial, fun h => h.2⟩

theorem condition_not_sufficient : ∃ s c : Prop, c ∧ ¬ Outcome s c :=
  ⟨False, True, trivial, fun h => h.1⟩

theorem jointly_sufficient_in_model {s c : Prop} (hs : s) (hc : c) :
    Outcome s c := ⟨hs, hc⟩

#print axioms seed_not_sufficient
#print axioms condition_not_sufficient
#print axioms jointly_sufficient_in_model

theorem outcome_symmetric (s c : Prop) : Outcome s c ↔ Outcome c s :=
  ⟨fun h => ⟨h.2, h.1⟩, fun h => ⟨h.2, h.1⟩⟩

inductive Seed | rice | wheat
inductive Fruit | riceSprout | wheatSprout
inductive Context | suitable | dry

inductive SeedFor : Seed → Fruit → Prop
  | rice : SeedFor .rice .riceSprout
  | wheat : SeedFor .wheat .wheatSprout

def Supported (c : Context) : Prop := c = .suitable

def Admitted (s : Seed) (f : Fruit) (c : Context) : Prop :=
  SeedFor s f ∧ Supported c

theorem shared_context_preserves_specificity :
    Admitted .rice .riceSprout .suitable ∧
    Admitted .wheat .wheatSprout .suitable ∧
    ¬ Admitted .rice .wheatSprout .suitable := by
  refine ⟨⟨.rice, rfl⟩, ⟨.wheat, rfl⟩, ?_⟩
  intro h
  cases h.1

theorem specific_seed_needs_context :
    SeedFor .rice .riceSprout ∧ ¬ Admitted .rice .riceSprout .dry := by
  refine ⟨.rice, ?_⟩
  intro h
  cases h.2

theorem observation_independent_of_admission :
    ∃ observed : Prop, Admitted .rice .riceSprout .suitable ∧ ¬ observed :=
  ⟨False, ⟨.rice, rfl⟩, id⟩

#print axioms outcome_symmetric
#print axioms shared_context_preserves_specificity
#print axioms specific_seed_needs_context
#print axioms observation_independent_of_admission

end MMK17V01
