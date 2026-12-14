namespace Ch12V10ScopeBridge

inductive Mode where
  | self | other | joint | causeless

theorem noIndependentOfCoverage {X : Type}
    (independent : X → Prop) (fits : X → Mode → Prop)
    (coverage : ∀ x, independent x → ∃ m, fits x m)
    (blocked : ∀ x m, ¬ fits x m) : ∀ x, ¬ independent x := by
  intro x hx
  obtain ⟨m, hm⟩ := coverage x hx
  exact blocked x m hm

def FitsOnlyExternal (x : Bool) (_ : Mode) : Prop := x = true

theorem localRefutationNotGlobal :
    (∀ m, ¬ FitsOnlyExternal false m) ∧ ∃ m, FitsOnlyExternal true m :=
  ⟨(fun _ h => nomatch h), ⟨.self, rfl⟩⟩

def DependentOutput (input : Bool) : Bool := input

theorem functioningWithAllModesBlocked :
    (∀ m, ¬ FitsOnlyExternal false m) ∧
    DependentOutput true = true ∧ DependentOutput false = false :=
  ⟨(fun _ h => nomatch h), rfl, rfl⟩

#print axioms noIndependentOfCoverage
#print axioms localRefutationNotGlobal
#print axioms functioningWithAllModesBlocked

end Ch12V10ScopeBridge
