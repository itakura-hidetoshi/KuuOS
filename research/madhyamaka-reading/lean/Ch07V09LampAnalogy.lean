/- A synthetic analogy model, not an optical or textual theorem. -/
namespace Madhyamaka.Ch07V09

inductive Place where
  | lamp | other

def Lit (_ _ : Place) : Prop := True

def Produced (a b : Place) : Prop := a = .lamp ∧ b = .other

theorem source_both : Lit .lamp .lamp ∧ Lit .lamp .other :=
  ⟨True.intro, True.intro⟩

theorem target_other : Produced .lamp .other := ⟨rfl, rfl⟩

theorem target_no_self : ¬ Produced .lamp .lamp := by
  intro h
  cases h.2

theorem diagonal_bridge_needed :
    ¬ (Lit .lamp .lamp → Produced .lamp .lamp) :=
  fun h => target_no_self (h source_both.1)

theorem scoped_transfer {A B : Type} {R : A → A → Prop}
    {S : B → B → Prop} (f : A → B) (x y : A)
    (separate : f x ≠ f y)
    (self : R x x → S (f x) (f x))
    (other : R x y → S (f x) (f y)) (h : R x x ∧ R x y) :
    f x ≠ f y ∧ S (f x) (f x) ∧ S (f x) (f y) :=
  ⟨separate, self h.1, other h.2⟩

theorem separation_and_other_not_enough :
    ∃ f : Place → Place, f .lamp ≠ f .other ∧
      (Lit .lamp .other → Produced (f .lamp) (f .other)) ∧
      ¬ (Lit .lamp .lamp → Produced (f .lamp) (f .lamp)) := by
  refine ⟨id, ?_, ?_, ?_⟩
  · intro h
    cases h
  · exact fun _ => target_other
  · exact diagonal_bridge_needed

def EarlierOrigin (start : Place → Nat) (a b : Place) : Prop :=
  Produced a b ∧ start a < start b

theorem no_strictly_earlier_self (start : Place → Nat) (x : Place) :
    ¬ EarlierOrigin start x x := fun h => Nat.lt_irrefl _ h.2

def exampleStart : Place → Nat
  | .lamp => 0
  | .other => 1

theorem visibility_with_external_origin :
    Lit .lamp .lamp ∧ EarlierOrigin exampleStart .lamp .other ∧
    ¬ EarlierOrigin exampleStart .lamp .lamp :=
  ⟨True.intro, ⟨target_other, Nat.zero_lt_succ 0⟩,
    no_strictly_earlier_self exampleStart .lamp⟩

#print axioms no_strictly_earlier_self
#print axioms visibility_with_external_origin
#print axioms source_both
#print axioms target_other
#print axioms target_no_self
#print axioms diagonal_bridge_needed
#print axioms scoped_transfer
#print axioms separation_and_other_not_enough

end Madhyamaka.Ch07V09
