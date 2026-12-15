import Std
/- Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
R85B2. Pure dependency replay and finite budget choice. No execution authority. -/
namespace R85B2

structure Step (S K V : Type) where
  key : S → K
  version : Nat
  compute : Nat → K → V
  write : S → V → S
  oldVersion : Nat
  oldKey : K
  saved : V
  valid : saved = compute oldVersion oldKey

variable {S K V : Type}

def fresh (d : Step S K V) (s : S) : S :=
  d.write s (d.compute d.version (d.key s))

def replay [DecidableEq K] (d : Step S K V) (s : S) : S :=
  if d.oldVersion = d.version ∧ d.oldKey = d.key s then d.write s d.saved else fresh d s

theorem step_exact [DecidableEq K] (d : Step S K V) (s : S) :
    replay d s = fresh d s := by
  unfold replay
  split
  · rename_i h
    unfold fresh
    rw [d.valid, h.1, h.2]
  · rfl

theorem schedule_exact [DecidableEq K] (ds : List (Step S K V)) (s : S) :
    ds.foldl (fun x d => replay d x) s = ds.foldl (fun x d => fresh d x) s := by
  induction ds generalizing s with
  | nil => rfl
  | cons d ds ih =>
    simp only [List.foldl_cons, step_exact]
    exact ih (fresh d s)

theorem incomplete_key_obstruction {f : S → V} {key : S → K} {x y : S}
    (same : key x = key y) (diff : f x ≠ f y) :
    ¬ ∃ g : K → V, ∀ s, f s = g (key s) := by
  rintro ⟨g, h⟩
  exact diff ((h x).trans ((congrArg g same).trans (h y).symm))

structure Model (State Act : Type) where
  hold : State → Int
  eligible : State → List Act
  cost : State → Act → Nat
  nextState : State → Act → Bool → State

variable {A : Type}

def best (z : Int) : List Int → Int
  | [] => z
  | x :: xs => max x (best z xs)

theorem best_spec (z : Int) (xs : List Int) :
    (best z xs = z ∨ best z xs ∈ xs) ∧ z ≤ best z xs ∧
    ∀ x ∈ xs, x ≤ best z xs := by
  induction xs with
  | nil => simp [best]
  | cons a xs ih =>
    change (max a (best z xs) = z ∨ max a (best z xs) ∈ a :: xs) ∧
      z ≤ max a (best z xs) ∧ ∀ x ∈ a :: xs, x ≤ max a (best z xs)
    have hz := ih.2.1
    refine ⟨?_, by omega, ?_⟩
    · by_cases h : a ≥ best z xs
      · exact Or.inr (List.mem_cons.mpr (Or.inl (by omega)))
      · rw [show max a (best z xs) = best z xs by omega]
        exact ih.1.imp_right (fun hx => List.mem_cons.mpr (Or.inr hx))
    · intro x hx
      rcases List.mem_cons.mp hx with h | h
      · omega
      · have hle := ih.2.2 x h
        omega

-- Values at budget n are in units of 1 / 2^n. Each branch has mass 1/2.
def score (m : Model S A) (n : Nat) (s : S) (a : A) (l r : Int) : Int :=
  l + r - (2 : Int)^(n+1) * (m.cost s a : Int)

def value (m : Model S A) : Nat → S → Int
  | 0, s => m.hold s
  | n+1, s => best ((2 : Int)^(n+1) * m.hold s)
      ((m.eligible s).map fun a => score m n s a
        (value m n (m.nextState s a false)) (value m n (m.nextState s a true)))

-- Existence of an eligible contingent tree with this exact scaled payoff.
def feasible (m : Model S A) : Nat → S → Int → Prop
  | 0, s, v => v = m.hold s
  | n+1, s, v => v = (2 : Int)^(n+1) * m.hold s ∨
    ∃ a ∈ m.eligible s, ∃ l r : Int, feasible m n (m.nextState s a false) l ∧
      feasible m n (m.nextState s a true) r ∧ v = score m n s a l r

theorem optimal (m : Model S A) (n : Nat) (s : S) :
    feasible m n s (value m n s) ∧ ∀ v, feasible m n s v → v ≤ value m n s := by
  induction n generalizing s with
  | zero => simp [feasible, value]
  | succ n ih =>
    let q := fun a => score m n s a (value m n (m.nextState s a false))
      (value m n (m.nextState s a true))
    have h := best_spec ((2 : Int)^(n+1) * m.hold s) ((m.eligible s).map q)
    rw [value]
    constructor
    · rw [feasible]
      rcases h.1 with eq | mem
      · exact Or.inl eq
      · obtain ⟨a, ha, he⟩ := List.mem_map.mp mem
        exact Or.inr ⟨a, ha, _, _, (ih (m.nextState s a false)).1,
          (ih (m.nextState s a true)).1, he.symm⟩
    · intro v hv
      rw [feasible] at hv
      rcases hv with eq | ⟨a, ha, l, r, hl, hr, eq⟩
      · rw [eq]; exact h.2.1
      · have hq := h.2.2 (q a) (List.mem_map.mpr ⟨a, ha, rfl⟩)
        have hl' := (ih (m.nextState s a false)).2 l hl
        have hr' := (ih (m.nextState s a true)).2 r hr
        apply Int.le_trans _ hq
        rw [eq]
        simp only [q, score]
        omega

end R85B2
#print axioms R85B2.step_exact
#print axioms R85B2.schedule_exact
#print axioms R85B2.incomplete_key_obstruction
#print axioms R85B2.best_spec
#print axioms R85B2.optimal
