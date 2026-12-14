namespace Ch12V8

theorem noSameEvent {E : Type} {makes : E → E → Prop}
    (offDiagonal : ∀ a b, makes a b → a ≠ b) (e : E) : ¬ makes e e :=
  fun h => offDiagonal e e h rfl

theorem noStrongMaker {E : Type} {strong : E → E → Prop}
    {independent : E → Prop} (requires : ∀ a b, strong a b → independent a)
    (a b : E) (dependent : ¬ independent a) : ¬ strong a b :=
  fun h => dependent (requires a b h)

def priorTo (a b : Nat) : Prop := b = a + 1
def independent (_ : Nat) : Prop := False

theorem finiteStageCounterexample :
    priorTo 0 1 ∧ ¬ independent 0 ∧ ¬ priorTo 0 0 := by
  refine ⟨rfl, (fun h => h), ?_⟩
  intro h
  change (0 : Nat) = 1 at h
  exact Nat.noConfusion h

#print axioms noSameEvent
#print axioms noStrongMaker
#print axioms finiteStageCounterexample

end Ch12V8
