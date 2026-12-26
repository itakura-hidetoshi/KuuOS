import R85CJ
open R85CJ R85CI R85BE R85CB R85CE
namespace R85CK
variable {V : Type} (F G : (V → Prop) → Prop) (K : V → Prop)

def Bridge := ∀ s t, F s → G t → ∃ v, s v ∧ t v ∧ K v

theorem bridgeIff : Bridge F G K ↔
    ∀ u w : V → Bool, (∀ v, K v → u v = w v) →
      ∀ a b, Grant F u a → Grant G w b → a = b := by
  classical
  constructor
  · rintro h u w same a b ⟨s,hs,x⟩ ⟨t,ht,y⟩
    obtain ⟨v,p,q,k⟩ := h s t hs ht
    exact (x v p).symm.trans ((same v k).trans (y v q))
  · intro h s t hs ht
    apply Classical.byContradiction
    intro n
    have bad := h (fun v => if s v then true else false)
      (fun v => if s v ∧ K v then true else false)
      (by
        intro v k
        by_cases p : s v
        · simp [p,k]
        · simp [p])
      true false ⟨s,hs,fun _ p => if_pos p⟩
      ⟨t,ht,fun v q => if_neg (fun x => n ⟨v,x.1,q,x.2⟩)⟩
    cases bad

def Joint (s : V → Prop) :=
  (∃ t, F t ∧ ∀ v, t v → s v) ∧ (∃ t, G t ∧ ∀ v, t v → s v)

theorem jointBridge (h : Bridge F F K) : Bridge F (Joint F G) K := by
  rintro s t p ⟨⟨a,ha,inc⟩,_⟩
  obtain ⟨v,x,y,k⟩ := h s a p ha
  exact ⟨v,x,inc v y,k⟩

theorem exitBridge (h : Bridge G G K) : Bridge (Joint F G) G K := by
  rintro s t ⟨_,⟨a,ha,inc⟩⟩ q
  obtain ⟨v,x,y,k⟩ := h a t ha q
  exact ⟨v,inc v x,y,k⟩

def Replay (spent retry fence : V → Prop) (x : V) :=
  retry x ∧ ¬ spent x ∧ ¬ fence x

theorem releaseIff (spent retry fence drop : V → Prop) :
    (∀ x, Replay (fun y => spent y ∧ ¬ drop y) retry fence x →
      Replay spent retry fence x) ↔
    ∀ x, spent x → drop x → retry x → fence x := by
  constructor
  · intro h x s d r
    apply Classical.byContradiction
    intro n
    exact (h x ⟨r,fun e => e.2 d,n⟩).2.1 s
  · rintro h x ⟨r,no,f⟩
    exact ⟨r,fun s => no ⟨s,fun d => f (h x s d r)⟩,f⟩

theorem fencedRun {xs : List Bool} (h : Run true xs) : xs.count true = 0 := by
  have m := once h
  exact Nat.eq_zero_of_le_zero (Nat.le_of_succ_le_succ m)

def Holds (lock : V → Nat) (path : V → Prop) (p : Nat) :=
  ∀ x, path x → lock x = p

theorem exclusive (lock : V → Nat) (s t : V → Prop) (a b : Nat)
    (p : Holds lock s a) (q : Holds lock t b) (d : a ≠ b) :
    ∀ x, s x → ¬ t x :=
  fun x u v => d ((p x u).symm.trans (q x v))

inductive Chain (edge : V → V → Prop) : V → V → Prop where
  | one {a b} : edge a b → Chain edge a b
  | more {a b c} : edge a b → Chain edge b c → Chain edge a c

theorem noCycle (edge : V → V → Prop) (rank : V → Nat)
    (inc : ∀ a b, edge a b → rank a < rank b) (x : V) : ¬ Chain edge x x := by
  have strict {a b} (c : Chain edge a b) : rank a < rank b := by
    induction c with
    | one e => exact inc _ _ e
    | more e _ ih => exact Nat.lt_trans (inc _ _ e) ih
  exact fun c => Nat.lt_irrefl _ (strict c)

variable {X A Y : Type} (R : X → A → Y) (B C : A → Prop)
def both (a : A) := B a ∨ C a

theorem unionIff : ReflectsW R B (both B C) ↔ ReflectsW R B C := by
  constructor
  · intro h x y e a c
    exact h x y e a (Or.inr c)
  · intro h x y e a u
    exact u.elim (e a) (h x y e a)

theorem unionRight : ReflectsW R C (both B C) ↔ ReflectsW R C B := by
  constructor
  · intro h x y e a b
    exact h x y e a (Or.inl b)
  · intro h x y e a u
    exact u.elim (h x y e a) (e a)

theorem raiseComp (D : A → Prop) (h : ReflectsW R B C) (k : ReflectsW R C D)
    (f : Data R B) :
    raiseData R C D k (raiseData R B C h f) =
    raiseData R B D (fun x y e => k x y (h x y e)) f := by
  funext x y d
  have key (z : Q R B) : back R C D k (back R B C h z) =
      back R B D (fun a b e => k a b (h a b e)) z :=
    Quotient.inductionOn z (fun _ => rfl)
  exact key (f x y (fun e => d (k x y (h x y e))))

#print axioms bridgeIff
#print axioms jointBridge
#print axioms exitBridge
#print axioms releaseIff
#print axioms fencedRun
#print axioms exclusive
#print axioms noCycle
#print axioms unionIff
#print axioms unionRight
#print axioms raiseComp
end R85CK
