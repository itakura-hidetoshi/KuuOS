import Lean

namespace Madhyamaka.Ch02V21

inductive Mode where
  | identify | autonomous | linked
  deriving DecidableEq

def Listed (m : Mode) : Prop := m = .identify ∨ m = .autonomous

def Covered (works : Mode → Prop) : Prop := ∀ m, works m → Listed m

theorem no_success_under_cover (works : Mode → Prop) (h : Covered works)
    (hi : ¬ works .identify) (ha : ¬ works .autonomous) :
    ¬ ∃ m, works m := by
  intro ⟨m, hm⟩
  rcases h m hm with hmi | hma
  · cases hmi
    exact hi hm
  · cases hma
    exact ha hm

theorem any_success_outside_failed_list (works : Mode → Prop)
    (hi : ¬ works .identify) (ha : ¬ works .autonomous) :
    ∀ m, works m → ¬ Listed m := by
  intro m hm h
  rcases h with hmi | hma
  · cases hmi
    exact hi hm
  · cases hma
    exact ha hm

theorem classification_by_equality {T : Type} [DecidableEq T] (x y : T) :
    x = y ∨ x ≠ y :=
  if h : x = y then Or.inl h else Or.inr h

def linkedEvidence (left right bridge : Bool) : Prop :=
  left = true ∧ right = true ∧ bridge = true

def toyWorks (left right bridge : Bool) : Mode → Prop
  | .identify => False
  | .autonomous => False
  | .linked => linkedEvidence left right bridge

theorem counterexample_even_with_decidable_identity :
    ((0 : Nat) = 1 ∨ (0 : Nat) ≠ 1) ∧
    ¬ toyWorks true true true .identify ∧
    ¬ toyWorks true true true .autonomous ∧
    (∃ m, toyWorks true true true m) ∧
    ¬ Covered (toyWorks true true true) := by
  have w : toyWorks true true true .linked := ⟨rfl, rfl, rfl⟩
  exact ⟨classification_by_equality 0 1, id, id, ⟨.linked, w⟩,
    fun h => any_success_outside_failed_list (toyWorks true true true) id id .linked w (h .linked w)⟩

theorem missing_link_blocks_this_model :
    ¬ ∃ m, toyWorks true true false m := by
  intro ⟨m, hm⟩
  cases m with
  | identify => exact hm
  | autonomous => exact hm
  | linked => exact Bool.noConfusion hm.2.2

#print axioms no_success_under_cover
#print axioms any_success_outside_failed_list
#print axioms classification_by_equality
#print axioms counterexample_even_with_decidable_identity
#print axioms missing_link_blocks_this_model

end Madhyamaka.Ch02V21
