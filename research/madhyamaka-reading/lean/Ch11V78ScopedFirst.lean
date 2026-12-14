namespace Ch11V78

inductive Domain where
  | seed | other

inductive FirstEvidence : Domain → Prop where
  | other : FirstEvidence .other

def NoFirst (p : Domain → Prop) (d : Domain) : Prop := ¬ p d

theorem localDoesNotGlobalize :
    NoFirst FirstEvidence .seed ∧ ¬ (∀ d, NoFirst FirstEvidence d) := by
  constructor
  · intro h
    cases h
  · intro h
    exact h .other FirstEvidence.other

theorem everyBridgeTransfers (p : Domain → Prop)
    (h : NoFirst p .seed) (bridge : ∀ d, p d → p .seed) :
    ∀ d, NoFirst p d :=
  fun d hd => h (bridge d hd)

theorem recordedStartCanCoexist :
    (∃ i : Nat, i = 0) ∧ NoFirst FirstEvidence .seed :=
  ⟨⟨0, rfl⟩, localDoesNotGlobalize.1⟩

#print axioms localDoesNotGlobalize
#print axioms everyBridgeTransfers
#print axioms recordedStartCanCoexist

end Ch11V78
