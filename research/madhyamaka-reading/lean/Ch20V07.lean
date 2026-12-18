/- Finite observation and intervention model for MMK 20.7; not a proof of the verse. -/
namespace Ch20V07

def recorded (_ : Nat) : Nat := 0

theorem same_record_can_hide_order : recorded 0 = recorded 1 ∧ 0 < 1 :=
  ⟨rfl, Nat.zero_lt_succ 0⟩

def present (start time : Nat) : Prop := start ≤ time

theorem copresence_does_not_require_same_onset :
    present 0 1 ∧ present 1 1 ∧ (0 : Nat) ≠ 1 :=
  ⟨Nat.zero_le 1, Nat.le_refl 1, (fun h => Nat.noConfusion h)⟩

-- A and B are both assigned onset 0. The transition laws are synthetic.
def onset (_ : Bool) : Nat := 0
def setA (a : Bool) : Bool × Bool := (a, a)
def setB (b : Bool) : Bool × Bool := (true, b)
def setAIndependent (a : Bool) : Bool × Bool := (a, true)

theorem equal_onset_asymmetric_model :
    onset false = onset true ∧ (setA false).2 ≠ (setA true).2 ∧
      (setB false).1 = (setB true).1 := ⟨rfl, Bool.false_ne_true, rfl⟩

theorem equal_onset_also_allows_no_forward_dependence :
    onset false = onset true ∧ (setAIndependent false).2 = (setAIndependent true).2 :=
  ⟨rfl, rfl⟩

theorem same_time_excludes_only_strict_precedence_model {a b : Nat} {production : Prop}
    (same : a = b) (requiresEarlier : production → a < b) : ¬ production := by
  intro h
  have hlt := requiresEarlier h
  rw [same] at hlt
  exact Nat.lt_irrefl b hlt

end Ch20V07

#print axioms Ch20V07.same_record_can_hide_order
#print axioms Ch20V07.copresence_does_not_require_same_onset
#print axioms Ch20V07.equal_onset_asymmetric_model
#print axioms Ch20V07.equal_onset_also_allows_no_forward_dependence
#print axioms Ch20V07.same_time_excludes_only_strict_precedence_model
