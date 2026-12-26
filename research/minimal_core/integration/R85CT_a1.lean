import Std
namespace R85CT.Actions
variable {X Y Z A : Type}

def Common (f : X → Y) (ok : X → A → Prop) (y : Y) (a : A) :=
  ∀ x, f x = y → ok x a

theorem feasible (f : X → Y) (ok : X → A → Prop) (fallback : A) :
    (∃ d : Y → A, ∀ x, ok x (d (f x))) ↔ ∀ y, (∃ x, f x = y) → ∃ a, Common f ok y a := by
  classical
  constructor
  · rintro ⟨d,h⟩ y _
    refine ⟨d y,?_⟩
    intro x e
    rw [← e]
    exact h x
  · intro h
    have chooseAt (y : Y) : ∃ a, Common f ok y a := by
      by_cases e : ∃ x, f x = y
      · exact h y e
      · exact ⟨fallback,fun x u => False.elim (e ⟨x,u⟩)⟩
    exact ⟨fun y => Classical.choose (chooseAt y),
      fun x => Classical.choose_spec (chooseAt (f x)) x rfl⟩

theorem irreversible (f : X → Y) (ok : X → A → Prop) (y : Y)
    (blocked : ¬ ∃ a, Common f ok y a) (g : Y → Z) :
    ¬ ∃ policy : Z → A, ∀ x, ok x (policy (g (f x))) := by
  rintro ⟨policy,h⟩
  apply blocked
  refine ⟨policy (g y),?_⟩
  intro x e
  rw [← e]
  exact h x

theorem mustHold (f : X → Y) (ok : X → A → Prop) (y : Y)
    (blocked : ¬ ∃ a, Common f ok y a) (g : Y → Z) (policy : Z → Option A)
    (safe : ∀ x a, policy (g (f x)) = some a → ok x a) :
    policy (g y) = none := by
  cases h : policy (g y) with
  | none => rfl
  | some a =>
    apply False.elim
    apply blocked
    exact ⟨a,fun x e => safe x a (by rw [e]; exact h)⟩

theorem sideChannel (f : X → Y) (e : X → Z) (ok : X → A → Prop)
    (d : Y → A) (works : ∀ x, ok x (d (f x))) :
    ∃ b : Y × Z → A, ∀ x, ok x (b (f x,e x)) :=
  ⟨fun t => d t.1,works⟩

-- Each pair admits an action but the entire fibre does not.
theorem pairs : ∀ x y : Fin 3, ∃ a : Fin 3, a ≠ x ∧ a ≠ y := by decide
theorem triple : ¬ ∃ a, Common (fun _ : Fin 3 => ()) (fun x b => b ≠ x) () a := by
  rintro ⟨a,h⟩
  exact h a rfl rfl

theorem repaired : ∃ d : Bool → Fin 3, ∀ x : Fin 3, d (decide (x = 0)) ≠ x := by
  refine ⟨fun b => if b then 1 else 0,?_⟩
  decide
#print axioms feasible
#print axioms irreversible
#print axioms mustHold
#print axioms sideChannel
#print axioms pairs
#print axioms triple
#print axioms repaired
end R85CT.Actions
