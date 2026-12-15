namespace Ch14V6Independence

variable {C : Type}

-- The named pair of contexts and the persistence claim are inputs.
theorem fixed_claim_refuted (P : C → Prop) (withRef withoutRef : C)
    (holds : P withRef) (fails : ¬ P withoutRef) :
    ¬ (P withRef → P withoutRef) :=
  fun persists => fails (persists holds)

-- Retaining a subject is separate from retaining its relational status.
def subject (_ref : Option Bool) : Bool := false
def apart (ref : Option Bool) : Prop :=
  ∃ b, ref = some b ∧ subject ref ≠ b

theorem conventional_distinction_without_invariance :
    apart (some true) ∧ ¬ apart none ∧ subject (some true) = subject none := by
  refine ⟨⟨true, rfl, ?_⟩, ?_, rfl⟩
  · intro h
    exact Bool.noConfusion h
  · rintro ⟨b, h, _⟩
    nomatch h

-- No observation is a different result from an observed negative.
def comparison (ref : Option Bool) : Option Bool :=
  match ref with
  | none => none
  | some b => some (b != subject ref)

theorem missing_is_not_negative :
    comparison none ≠ some false ∧
    comparison (some false) = some false ∧
    comparison (some true) = some true :=
  ⟨(fun h => nomatch h), rfl, rfl⟩

#print axioms missing_is_not_negative
#print axioms fixed_claim_refuted
#print axioms conventional_distinction_without_invariance
end Ch14V6Independence
