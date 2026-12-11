import Lean

namespace Madhyamaka.Ch07V20

/-- Synthetic only: demands for another explanation, not temporal production. -/
def Continues {α : Type} (next : α → α → Prop) : Prop :=
  ∀ x, ∃ y, next x y

theorem ranked_no_total {α : Type} (next : α → α → Prop)
    (rank : α → Nat) (x : α)
    (lowers : ∀ a b, next a b → rank b < rank a) :
    ¬ Continues next := by
  intro total
  have impossible : ∀ n : Nat, ∀ a : α, rank a < n → False := by
    intro n
    induction n with
    | zero =>
        intro a h
        omega
    | succ n ih =>
        intro a ha
        obtain ⟨b, hb⟩ := total a
        have hlt := lowers a b hb
        exact ih b (by omega)
  exact impossible (rank x + 1) x (by omega)

def toggle (a b : Bool) : Prop := b = !a

theorem toggle_total : Continues toggle := by
  intro a
  exact ⟨!a, rfl⟩

theorem toggle_returns : toggle false true ∧ toggle true false :=
  ⟨rfl, rfl⟩

def advance (a b : Nat) : Prop := b = a + 1

theorem advance_total : Continues advance := by
  intro a
  exact ⟨a + 1, rfl⟩

theorem advance_chain (n : Nat) : advance n (n + 1) := rfl

theorem advance_distinct {a b : Nat} (h : advance a b) : a ≠ b := by
  unfold advance at h
  omega

/-- An exception on one input does not alone imply universal success. -/
theorem local_not_global : (∃ a : Bool, a = true) ∧ ¬ (∀ a : Bool, a = true) := by
  constructor
  · exact ⟨true, rfl⟩
  · intro h
    cases h false

/-- Coverage and transfer are independent assumptions, not inferred from one case. -/
theorem covered_transfer {α : Type} (rel : α → α → Prop)
    (p : α → Prop) (a : α) (ha : p a)
    (cover : ∀ b, rel a b)
    (preserve : ∀ x y, rel x y → p x → p y) : ∀ b, p b :=
  fun b => preserve a b (cover b) ha

#print axioms covered_transfer
#print axioms ranked_no_total
#print axioms toggle_total
#print axioms toggle_returns
#print axioms advance_total
#print axioms advance_chain
#print axioms advance_distinct
#print axioms local_not_global

end Madhyamaka.Ch07V20
