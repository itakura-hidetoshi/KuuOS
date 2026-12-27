import R85CK
open R85CJ R85CK R85BE
namespace R85CL

def packed (S : Nat → Prop) (b x : Nat) := x < b ∨ (b ≤ x ∧ S x)

theorem prefixIff (S : Nat → Prop) (b : Nat) :
    (∀ x, packed S b x ↔ S x) ↔ ∀ x, x < b → S x := by
  constructor
  · exact fun h x e => (h x).mp (Or.inl e)
  · intro h x
    constructor
    · exact fun e => e.elim (h x) (fun z => z.2)
    · intro e
      exact (Nat.lt_or_ge x b).elim Or.inl (fun le => Or.inr ⟨le,e⟩)

theorem advance (S : Nat → Prop) (b : Nat) (h : ∀ x, packed S b x ↔ S x)
    (next : S b) : ∀ x, packed S (b+1) x ↔ S x := by
  apply (prefixIff S _).mpr
  intro x hx
  rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ hx) with l|e
  · exact (prefixIff S b).mp h x l
  · subst x
    exact next

theorem trim (S retry : Nat → Prop) (b : Nat) :
    ∀ x, Replay (fun y => S y ∧ ¬ y < b) retry (fun y => y < b) x →
      Replay S retry (fun y => y < b) x :=
  (releaseIff S retry (fun y => y < b) (fun y => y < b)).mpr (fun _ _ d _ => d)

theorem hole (S : Nat → Prop) (b x : Nat) (hx : x < b) (miss : ¬ S x) :
    packed S b x ∧ ¬ S x := ⟨Or.inl hx,miss⟩

variable {V : Type}
theorem liveIff (F : Nat → (V → Prop) → Prop) (K : Nat → Nat → V → Prop)
    (live : Nat → Prop) :
    (∀ i j, live i → live j → Bridge (F i) (F j) (K i j)) ↔
    ∀ i j, live i → live j → ∀ u w : V → Bool, (∀ v, K i j v → u v = w v) →
      ∀ a b, Grant (F i) u a → Grant (F j) w b → a = b := by
  constructor
  · exact fun h i j p q => (bridgeIff _ _ _).mp (h i j p q)
  · exact fun h i j p q => (bridgeIff _ _ _).mpr (h i j p q)

theorem revoked (floor : Nat → Nat) (step : ∀ t, floor t ≤ floor (t+1))
    (i t : Nat) (old : i < floor t) (n : Nat) : ¬ floor (t+n) ≤ i := by
  have h : i < floor (t+n) := by
    induction n with
    | zero => exact old
    | succ n ih => exact Nat.lt_of_lt_of_le ih (step (t+n))
  exact Nat.not_le.mpr h

theorem frozenKey (S : Nat → Nat → Prop) (b : Nat → Nat)
    (safe : ∀ t x, packed (S t) (b t) x ↔ S t x)
    (keep : ∀ t x, S t x → S (t+1) x)
    (t x : Nat) (done : S t x) (n : Nat) : packed (S (t+n)) (b (t+n)) x := by
  apply (safe _ _).mpr
  induction n with
  | zero => exact done
  | succ n ih => exact keep (t+n) x ih

theorem progressIff (gap : Nat → Nat) (mono : ∀ i j, i ≤ j → gap j ≤ gap i) :
    (∀ t, gap t ≠ 0 → ∃ u, t < u ∧ gap u < gap t) ↔
    ∃ t, ∀ u, t ≤ u → gap u = 0 := by
  constructor
  · intro progress
    have aux : ∀ k t, gap t ≤ k → ∃ u, gap u = 0 := by
      intro k
      induction k with
      | zero => exact fun t h => ⟨t,Nat.eq_zero_of_le_zero h⟩
      | succ k ih =>
        intro t h
        by_cases e : gap t = 0
        · exact ⟨t,e⟩
        obtain ⟨u,_,l⟩ := progress t e
        exact ih u (Nat.le_of_lt_succ (Nat.lt_of_lt_of_le l h))
    obtain ⟨t,e⟩ := aux (gap 0) 0 (Nat.le_refl _)
    refine ⟨t,?_⟩
    intro u h
    have m := mono t u h
    rw [e] at m
    exact Nat.eq_zero_of_le_zero m
  · rintro ⟨u,h⟩ t n
    have l : t < u := Nat.lt_of_not_ge (fun e => n (h t e))
    exact ⟨u,l,by rw [h u (Nat.le_refl _)]; exact Nat.pos_of_ne_zero n⟩

variable {X A M Y : Type}
def trace (step : X → A → X) (out : X → Y) (x : X) (w : List A) :=
  out (w.foldl step x)

theorem controllerIff (step : X → A → X) (out : X → Y) (save : X → M) (fallback : Y) :
    (∃ decode : M → List A → Y, ∀ x w, decode (save x) w = trace step out x w) ↔
    ∀ x y, save x = save y → ∀ w, trace step out x w = trace step out y w :=
  (totalDecode (trace step out) save (fun _ => fallback)).symm

theorem stableController (step : X → A → X) (out : X → Y) (save : X → M)
    (read : ∀ x y, save x = save y → out x = out y)
    (update : ∀ x y, save x = save y → ∀ a, save (step x a) = save (step y a))
    (x y : X) (e : save x = save y) (w : List A) :
    trace step out x w = trace step out y w := by
  induction w generalizing x y with
  | nil => exact read x y e
  | cons a w ih => exact ih _ _ (update x y e a)

#print axioms prefixIff
#print axioms advance
#print axioms trim
#print axioms hole
#print axioms liveIff
#print axioms revoked
#print axioms frozenKey
#print axioms progressIff
#print axioms controllerIff
#print axioms stableController
end R85CL
