import R85CI
open R85CI R85CB R85BE R85CE
namespace R85CJ
variable {V X A Y : Type}

def Intersects (F : (V → Prop) → Prop) :=
  ∀ s t, F s → F t → ∃ v, s v ∧ t v

def Grant (F : (V → Prop) → Prop) (vote : V → Bool) (b : Bool) :=
  ∃ s, F s ∧ ∀ v, s v → vote v = b

theorem quorumIff (F : (V → Prop) → Prop) :
    Intersects F ↔ ∀ vote a b, Grant F vote a → Grant F vote b → a = b := by
  classical
  constructor
  · rintro h vote a b ⟨s,hs,u⟩ ⟨t,ht,w⟩
    obtain ⟨v,x,y⟩ := h s t hs ht
    exact (u v x).symm.trans (w v y)
  · intro h s t hs ht
    apply Classical.byContradiction
    intro n
    have bad := h (fun v => if s v then true else false) true false
      ⟨s,hs,fun _ x => if_pos x⟩
      ⟨t,ht,fun v y => if_neg (fun x => n ⟨v,x,y⟩)⟩
    cases bad

inductive Run : Bool → List Bool → Prop where
  | stop (b) : Run b []
  | wait {b xs} : Run b xs → Run b (false :: xs)
  | fire {xs} : Run true xs → Run false (true :: xs)

theorem once {b xs} (h : Run b xs) :
    xs.count true + (if b then 1 else 0) ≤ 1 := by
  induction h with
  | stop b => cases b <;> simp
  | wait _ ih => simpa using ih
  | fire _ ih => simpa using ih

variable (R : X → A → Y) (B C : A → Prop)
def ReflectsW := ∀ x y, (W R B).r x y → (W R C).r x y

def back (h : ReflectsW R B C) : Q R B → Q R C :=
  Quotient.lift (Quotient.mk (W R C)) (fun x y e => Quotient.sound (h x y e))

def raiseData (h : ReflectsW R B C) (f : Data R B) : Data R C :=
  fun x y d => back R B C h (f x y (fun e => d (h x y e)))

theorem upDown (i : sub B C) (h : ReflectsW R B C) (f : Data R C) :
    raiseData R B C h (lower R B C i f) = f := by
  funext x y d
  have inv (z : Q R C) : back R B C h (project R B i z) = z :=
    Quotient.inductionOn z (fun _ => rfl)
  exact inv (f x y d)

theorem downUp (i : sub B C) (h : ReflectsW R B C) (f : Data R B) :
    lower R B C i (raiseData R B C h f) = f := by
  funext x y d
  have inv (z : Q R B) : project R B i (back R B C h z) = z :=
    Quotient.inductionOn z (fun _ => rfl)
  exact inv (f x y d)

theorem faithIff (i : sub B C) :
    (∀ f g, lower R B C i f = lower R B C i g → f = g) ↔ ReflectsW R B C := by
  constructor
  · intro inj x y e
    apply Classical.byContradiction
    intro d
    obtain ⟨u,v,ne,eq⟩ := lost R B C i x y e d
    have same := inj (fun _ _ _ => u) (fun _ _ _ => v) (by
      funext a b k
      exact eq)
    exact ne (congrArg (fun f : Data R C => f x y d) same)
  · intro h f g eq
    exact (upDown R B C i h f).symm.trans
      ((congrArg (raiseData R B C h) eq).trans (upDown R B C i h g))

#print axioms quorumIff
#print axioms once
#print axioms upDown
#print axioms downUp
#print axioms faithIff
end R85CJ
