import R85BV
namespace R85BW

def mix (a b c d : Nat) := 29*a + b + c + d

theorem positiveRow {a b c d A B C D : Nat} (i j k l : Nat)
    (ha : a ≤ A) (hb : b ≤ B) (hc : c ≤ C) (hd : d ≤ D) :
    mix (i*a) (j*b) (k*c) (l*d) ≤ mix (i*A) (j*B) (k*C) (l*D) := by
  have h1 := Nat.mul_le_mul_left i ha
  have h2 := Nat.mul_le_mul_left j hb
  have h3 := Nat.mul_le_mul_left k hc
  have h4 := Nat.mul_le_mul_left l hd
  unfold mix
  omega

theorem outward (x lo hi q : Nat) (a : lo ≤ x) (b : x ≤ hi) (pos : 0 < q) :
    (lo / q) * q ≤ x ∧ x ≤ ((hi + q - 1) / q) * q := by
  refine ⟨Nat.le_trans (Nat.div_mul_le_self lo q) a, ?_⟩
  have h := Nat.mod_lt (hi + q - 1) pos
  have e := Nat.mod_add_div (hi + q - 1) q
  rw [Nat.mul_comm ((hi + q - 1) / q) q]
  omega

structure Box where
  lo : Nat
  hi : Nat
  restLo : Nat
  restHi : Nat

def Contains (z : Box) (x : Nat × Nat) :=
  z.lo ≤ x.1 ∧ x.1 ≤ z.hi ∧ z.restLo ≤ x.2 ∧ x.2 ≤ z.restHi

def read (z : Box) (fallback : Bool) : Bool :=
  if z.restHi ≤ z.lo then true else if z.hi < z.restLo then false else fallback

def high (x : Nat × Nat) : Bool := decide (x.2 ≤ x.1)

def Rel (x : Nat × Nat) (z : Box × Bool) :=
  Contains z.1 x ∧ (z.1.lo < z.1.restHi → z.1.restLo ≤ z.1.hi → z.2 = high x)

theorem sound (x : Nat × Nat) (z : Box × Bool) (h : Rel x z) :
    high x = read z.1 z.2 := by
  obtain ⟨⟨a,b,c,d⟩,fallback⟩ := h
  unfold read
  split
  · exact decide_eq_true (show x.2 ≤ x.1 by omega)
  · split
    · exact decide_eq_false (show ¬ x.2 ≤ x.1 by omega)
    · exact (fallback (by omega) (by omega)).symm

theorem ambiguous (z : Box) (a : z.lo < z.restHi) (b : z.restLo ≤ z.hi)
    (c : z.lo ≤ z.hi) (d : z.restLo ≤ z.restHi) :
    ¬ ∃ v : Bool, ∀ x, Contains z x → high x = v := by
  rintro ⟨v,h⟩
  have h1 := h (z.lo,z.restHi) ⟨Nat.le_refl _,c,d,Nat.le_refl _⟩
  have h2 := h (z.hi,z.restLo) ⟨c,Nat.le_refl _,Nat.le_refl _,d⟩
  have lo : high (z.lo,z.restHi) = false := decide_eq_false (Nat.not_le.mpr a)
  have hi : high (z.hi,z.restLo) = true := decide_eq_true b
  rw [lo] at h1
  rw [hi] at h2
  exact Bool.false_ne_true (h1.trans h2.symm)

theorem adaptive {A : Type} (T : A → Nat × Nat → Nat × Nat)
    (U : A → Box × Bool → Box × Bool)
    (step : ∀ a x z, Rel x z → Rel (T a x) (U a z))
    (x : Nat × Nat) (z : Box × Bool) (h : Rel x z) (p : R85BF.Test A Bool) :
    R85BF.trace T high x p = R85BF.trace U (fun r => read r.1 r.2) z p :=
  R85BO.transfer T U high (fun r => read r.1 r.2) Rel sound step x z h p

#print axioms positiveRow
#print axioms outward
#print axioms sound
#print axioms ambiguous
#print axioms adaptive
end R85BW
