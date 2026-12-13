/- A synthetic observation model, not a formalization of MMK 11.1. -/
namespace Ch11V1Ends

def First (p : Int → Prop) := ∃ a, p a ∧ ∀ x, p x → a ≤ x
def Last (p : Int → Prop) := ∃ a, p a ∧ ∀ x, p x → x ≤ a

def FromZero (x : Int) : Prop := 0 ≤ x
def All (_ : Int) : Prop := True
def UntilZero (x : Int) : Prop := x ≤ 0

theorem sameOnLaterWindow (lo hi : Int) (hlo : 0 ≤ lo) :
    ∀ x, lo ≤ x → x ≤ hi → (FromZero x ↔ All x) := by
  intro x hxl _
  exact ⟨fun _ => True.intro, fun _ => Int.le_trans hlo hxl⟩

theorem fromZeroHasFirst : First FromZero :=
  ⟨0, Int.le_refl 0, fun _ h => h⟩

theorem allHasNoFirst : ¬ First All := by
  intro h
  obtain ⟨a, _, ha⟩ := h
  have bad : a ≤ a - 1 := ha (a - 1) True.intro
  omega

theorem untilZeroHasNoFirst : ¬ First UntilZero := by
  intro h
  obtain ⟨a, h0, ha⟩ := h
  have before : UntilZero (a - 1) := by
    change a ≤ 0 at h0
    change a - 1 ≤ 0
    omega
  have bad : a ≤ a - 1 := ha _ before
  omega

theorem untilZeroHasLast : Last UntilZero :=
  ⟨0, Int.le_refl 0, fun _ h => h⟩

#print axioms sameOnLaterWindow
#print axioms fromZeroHasFirst
#print axioms allHasNoFirst
#print axioms untilZeroHasNoFirst
#print axioms untilZeroHasLast

end Ch11V1Ends
