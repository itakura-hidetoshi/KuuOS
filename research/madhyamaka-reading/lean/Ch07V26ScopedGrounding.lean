/- Synthetic distinction between references and grounded support. -/
namespace Ch07V26

def Ranked {A : Type} (Edge : A → A → Prop) (rank : A → Nat) : Prop :=
  ∀ {x y}, Edge x y → rank y < rank x

theorem ranked_no_self {A : Type} {Edge : A → A → Prop} {rank : A → Nat}
    (ok : Ranked Edge rank) (x : A) : ¬ Edge x x :=
  fun h => Nat.lt_irrefl _ (ok h)

theorem ranked_no_two_cycle {A : Type} {Edge : A → A → Prop} {rank : A → Nat}
    (ok : Ranked Edge rank) {x y : A} (h : Edge x y) : ¬ Edge y x :=
  fun k => Nat.lt_irrefl _ (Nat.lt_trans (ok k) (ok h))

theorem ranked_no_infinite_chain {A : Type} {Edge : A → A → Prop}
    {rank : A → Nat} (ok : Ranked Edge rank) (f : Nat → A) :
    ¬ (∀ n, Edge (f n) (f (n + 1))) := by
  intro path
  have bound : ∀ n, n + rank (f n) ≤ rank (f 0) := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      have step : rank (f (n + 1)) < rank (f n) := ok (path n)
      omega
  have h := bound (rank (f 0) + 1)
  omega

def Mutual (x y : Bool) : Prop := (x = false ∧ y = true) ∨ (x = true ∧ y = false)

theorem different_refs_can_be_mutual :
    Mutual false true ∧ Mutual true false ∧ ¬ (∃ rank, Ranked Mutual rank) := by
  have h : Mutual false true := Or.inl ⟨rfl, rfl⟩
  have k : Mutual true false := Or.inr ⟨rfl, rfl⟩
  exact ⟨h, k, fun ⟨r, ok⟩ =>
    ranked_no_two_cycle (rank := r) (x := false) (y := true) ok h k⟩

inductive Item where
  | observation | claim

inductive Support : Item → Item → Prop where
  | measured : Support .claim .observation

def Stage : Item → Nat
  | .observation => 0
  | .claim => 1

def Observed : Item → Prop
  | .observation => True
  | .claim => False

theorem scoped_external_ground :
    Ranked Support Stage ∧
      (∃ x, Support .claim x ∧ Observed x) ∧
      ¬ (∃ y, Support .observation y) := by
  refine ⟨?_, ⟨.observation, Support.measured, True.intro⟩, ?_⟩
  · intro _ _ h
    cases h
    decide
  · rintro ⟨_, h⟩
    cases h

def Up (x y : Nat) : Prop := y = x + 1

theorem endless_distinct_reference_chain :
    (∀ n, Up n (n + 1)) ∧ (∀ n, ¬ Up n n) ∧ ¬ (∃ r, Ranked Up r) := by
  have steps : ∀ n, Up n (n + 1) := fun _ => rfl
  refine ⟨steps, ?_, ?_⟩
  · intro n h
    change n = n + 1 at h
    omega
  · rintro ⟨r, hr⟩
    exact ranked_no_infinite_chain (rank := r) hr id steps

def EmptySupport (_ _ : Item) : Prop := False

theorem termination_without_ground :
    Ranked EmptySupport Stage ∧ Observed .observation ∧
      ¬ (∃ x, EmptySupport .claim x ∧ Observed x) := by
  exact ⟨(fun h => False.elim h), True.intro, (fun ⟨_, h, _⟩ => h)⟩

#print axioms ranked_no_self
#print axioms ranked_no_two_cycle
#print axioms ranked_no_infinite_chain
#print axioms different_refs_can_be_mutual
#print axioms scoped_external_ground

#print axioms endless_distinct_reference_chain
#print axioms termination_without_ground

end Ch07V26
