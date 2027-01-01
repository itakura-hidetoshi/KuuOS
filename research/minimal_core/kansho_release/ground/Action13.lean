import Std
namespace Action13
variable {X A T Y : Type}

/-- Each observation class has to admit a single common action. -/
theorem factor (view : X → Y) (ok : X → A → Prop) :
    (∃ act : Y → A, ∀ x, ok x (act (view x))) ↔
    (∀ y, ∃ a, ∀ x, view x = y → ok x a) := by
  constructor
  · rintro ⟨act,h⟩ y
    exact ⟨act y,fun x e => e ▸ h x⟩
  intro h
  exact ⟨fun y => Classical.choose (h y),fun x => Classical.choose_spec (h (view x)) x rfl⟩

inductive Plan (T A : Type) where
  | act : A → Plan T A
  | ask : T → Plan T A → Plan T A → Plan T A

variable (obs : X → T → Bool) (ok : X → A → Prop) (fee : T → Nat) (price : A → Nat)
def run : Plan T A → X → A
  | .act a,_ => a
  | .ask t l r,x => if obs x t then run r x else run l x

def cost : Plan T A → X → Nat
  | .act a,_ => price a
  | .ask t l r,x => fee t + if obs x t then cost r x else cost l x

def Safe (S : X → Prop) (n : Nat) (p : Plan T A) :=
  ∀ x, S x → ok x (run obs p x) ∧ cost obs fee price p x ≤ n

theorem leaf (S : X → Prop) (n : Nat) (a : A) :
    Safe obs ok fee price S n (.act a) ↔ ∀ x, S x → ok x a ∧ price a ≤ n := by
  rfl

theorem split (S : X → Prop) (n : Nat) (t : T) (l r : Plan T A) (k : fee t ≤ n) :
    Safe obs ok fee price S n (.ask t l r) ↔
    Safe obs ok fee price (fun x => S x ∧ obs x t = false) (n-fee t) l ∧
    Safe obs ok fee price (fun x => S x ∧ obs x t = true) (n-fee t) r := by
  constructor
  · intro h
    constructor
    · rintro x ⟨p,e⟩
      have m := h x p
      simp [run,cost,e] at m
      exact ⟨m.1,by omega⟩
    · rintro x ⟨p,e⟩
      have m := h x p
      simp [run,cost,e] at m
      exact ⟨m.1,by omega⟩
  rintro ⟨a,b⟩ x h
  cases e : obs x t with
  | false =>
    have m := a x ⟨h,e⟩
    simp [run,cost,e]
    exact ⟨m.1,by omega⟩
  | true =>
    have m := b x ⟨h,e⟩
    simp [run,cost,e]
    exact ⟨m.1,by omega⟩

theorem same (p : Plan T A) (x y : X) (e : ∀ t, obs x t = obs y t) :
    run obs p x = run obs p y := by
  induction p with
  | act => rfl
  | ask t l r a b => simp only [run,e t,a,b]

theorem blocked (S : X → Prop) (x y : X) (a : S x) (b : S y)
    (e : ∀ t, obs x t = obs y t) (d : ∀ u, ok x u → ¬ ok y u) (p : Plan T A) (n : Nat) :
    ¬ Safe obs ok fee price S n p := by
  intro h
  have m := (h x a).1
  rw [same obs p x y e] at m
  exact d _ m (h y b).1

theorem paired : ∀ x y : Fin 3, ∃ a : Fin 3, x ≠ a ∧ y ≠ a := by decide +kernel
theorem noCommon : ¬ ∃ a : Fin 3, ∀ x : Fin 3, x ≠ a := by
  rintro ⟨a,h⟩
  exact h a rfl
end Action13
#print axioms Action13.factor
#print axioms Action13.leaf
#print axioms Action13.split
#print axioms Action13.same
#print axioms Action13.blocked
#print axioms Action13.paired
#print axioms Action13.noCommon
