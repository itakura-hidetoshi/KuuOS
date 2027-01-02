import Lean
namespace Madhyamaka.Pass2Dedication02
set_option maxHeartbeats 2000000
structure Counts where
  a : Int
  b : Int
  c : Int
  d : Int
  e : Int
  deriving DecidableEq

def total (x : Counts) := x.a+x.b+x.c+x.d+x.e
def p1 (x : Counts) := x.a+4*x.b+5*x.c+9*x.d+3*x.e
def p2 (x : Counts) := x.a+5*x.b+3*x.c+4*x.d+9*x.e
def p3 (x : Counts) := x.a+9*x.b+4*x.c+3*x.d+5*x.e
def p4 (x : Counts) := x.a+3*x.b+9*x.c+5*x.d+4*x.e
def w5 (x : Counts) := x.b+2*x.c+3*x.d+4*x.e
def nonneg (x : Counts) := 0 ≤ x.a ∧ 0 ≤ x.b ∧ 0 ≤ x.c ∧ 0 ≤ x.d ∧ 0 ≤ x.e
def same (x y : Counts) := total x = total y ∧ p1 x % 11 = p1 y % 11 ∧ p2 x % 11 = p2 y % 11 ∧ p3 x % 11 = p3 y % 11 ∧ p4 x % 11 = p4 y % 11
def residue (x y : Counts) := x.a % 11 = y.a % 11 ∧ x.b % 11 = y.b % 11 ∧ x.c % 11 = y.c % 11 ∧ x.d % 11 = y.d % 11 ∧ x.e % 11 = y.e % 11
theorem mul5 (a b k : Int) (h : 5*(a-b)=11*k) : a % 11 = b % 11 := by omega
theorem linearResidues (a b c d e k1 k2 k3 k4 : Int) (h0 : a+b+c+d+e=0)
    (h1 : 1*a+4*b+5*c+9*d+3*e = 11*k1)
    (h2 : 1*a+5*b+3*c+4*d+9*e = 11*k2)
    (h3 : 1*a+9*b+4*c+3*d+5*e = 11*k3)
    (h4 : 1*a+3*b+9*c+5*d+4*e = 11*k4) :
    a % 11=0 ∧ b % 11=0 ∧ c % 11=0 ∧ d % 11=0 ∧ e % 11=0 := by
  have d0 : 5*a = 11*(1*k1+1*k2+1*k3+1*k4 - (0*a+2*b+2*c+2*d+2*e)) := by
    calc
      5*a = (a+b+c+d+e)+1*(1*a+4*b+5*c+9*d+3*e)+1*(1*a+5*b+3*c+4*d+9*e)+1*(1*a+9*b+4*c+3*d+5*e)+1*(1*a+3*b+9*c+5*d+4*e) - 11*(0*a+2*b+2*c+2*d+2*e) := by clear h0 h1 h2 h3 h4; omega
      _ = _ := by rw [h0,h1,h2,h3,h4]; clear h0 h1 h2 h3 h4; omega
  have r0 : a % 11 = 0 := by
    have v := mul5 a 0 (1*k1+1*k2+1*k3+1*k4 - (0*a+2*b+2*c+2*d+2*e)) (by simpa using d0)
    simpa using v
  have d1 : 5*b = 11*(3*k1+9*k2+5*k3+4*k4 - (2*a+10*b+9*c+9*d+12*e)) := by
    calc
      5*b = (a+b+c+d+e)+3*(1*a+4*b+5*c+9*d+3*e)+9*(1*a+5*b+3*c+4*d+9*e)+5*(1*a+9*b+4*c+3*d+5*e)+4*(1*a+3*b+9*c+5*d+4*e) - 11*(2*a+10*b+9*c+9*d+12*e) := by clear h0 h1 h2 h3 h4; omega
      _ = _ := by rw [h0,h1,h2,h3,h4]; clear h0 h1 h2 h3 h4; omega
  have r1 : b % 11 = 0 := by
    have v := mul5 b 0 (3*k1+9*k2+5*k3+4*k4 - (2*a+10*b+9*c+9*d+12*e)) (by simpa using d1)
    simpa using v
  have d2 : 5*c = 11*(9*k1+4*k2+3*k3+5*k4 - (2*a+9*b+10*c+12*d+9*e)) := by
    calc
      5*c = (a+b+c+d+e)+9*(1*a+4*b+5*c+9*d+3*e)+4*(1*a+5*b+3*c+4*d+9*e)+3*(1*a+9*b+4*c+3*d+5*e)+5*(1*a+3*b+9*c+5*d+4*e) - 11*(2*a+9*b+10*c+12*d+9*e) := by clear h0 h1 h2 h3 h4; omega
      _ = _ := by rw [h0,h1,h2,h3,h4]; clear h0 h1 h2 h3 h4; omega
  have r2 : c % 11 = 0 := by
    have v := mul5 c 0 (9*k1+4*k2+3*k3+5*k4 - (2*a+9*b+10*c+12*d+9*e)) (by simpa using d2)
    simpa using v
  have d3 : 5*d = 11*(5*k1+3*k2+4*k3+9*k4 - (2*a+9*b+12*c+10*d+9*e)) := by
    calc
      5*d = (a+b+c+d+e)+5*(1*a+4*b+5*c+9*d+3*e)+3*(1*a+5*b+3*c+4*d+9*e)+4*(1*a+9*b+4*c+3*d+5*e)+9*(1*a+3*b+9*c+5*d+4*e) - 11*(2*a+9*b+12*c+10*d+9*e) := by clear h0 h1 h2 h3 h4; omega
      _ = _ := by rw [h0,h1,h2,h3,h4]; clear h0 h1 h2 h3 h4; omega
  have r3 : d % 11 = 0 := by
    have v := mul5 d 0 (5*k1+3*k2+4*k3+9*k4 - (2*a+9*b+12*c+10*d+9*e)) (by simpa using d3)
    simpa using v
  have d4 : 5*e = 11*(4*k1+5*k2+9*k3+3*k4 - (2*a+12*b+9*c+9*d+10*e)) := by
    calc
      5*e = (a+b+c+d+e)+4*(1*a+4*b+5*c+9*d+3*e)+5*(1*a+5*b+3*c+4*d+9*e)+9*(1*a+9*b+4*c+3*d+5*e)+3*(1*a+3*b+9*c+5*d+4*e) - 11*(2*a+12*b+9*c+9*d+10*e) := by clear h0 h1 h2 h3 h4; omega
      _ = _ := by rw [h0,h1,h2,h3,h4]; clear h0 h1 h2 h3 h4; omega
  have r4 : e % 11 = 0 := by
    have v := mul5 e 0 (4*k1+5*k2+9*k3+3*k4 - (2*a+12*b+9*c+9*d+10*e)) (by simpa using d4)
    simpa using v
  exact ⟨r0,r1,r2,r3,r4⟩
theorem modDiff (x y : Int) (h : x % 11 = y % 11) : x-y = 11*(x/11-y/11) := by omega
theorem modBack (x y : Int) (h : (x-y) % 11 = 0) : x % 11 = y % 11 := by omega
theorem residues (x y : Counts) (h : same x y) : residue x y := by
  rcases h with ⟨h0,h1,h2,h3,h4⟩
  have e0 : (x.a-y.a)+(x.b-y.b)+(x.c-y.c)+(x.d-y.d)+(x.e-y.e)=0 := by
    unfold total at h0
    clear h1 h2 h3 h4
    omega
  have z1 := modDiff (p1 x) (p1 y) h1
  have e1 : 1*(x.a-y.a)+4*(x.b-y.b)+5*(x.c-y.c)+9*(x.d-y.d)+3*(x.e-y.e) = 11*(p1 x / 11-p1 y / 11) := by
    unfold p1 at z1 ⊢
    clear h0 h1 h2 h3 h4 e0 
    omega
  have z2 := modDiff (p2 x) (p2 y) h2
  have e2 : 1*(x.a-y.a)+5*(x.b-y.b)+3*(x.c-y.c)+4*(x.d-y.d)+9*(x.e-y.e) = 11*(p2 x / 11-p2 y / 11) := by
    unfold p2 at z2 ⊢
    clear h0 h1 h2 h3 h4 e0 z1 e1
    omega
  have z3 := modDiff (p3 x) (p3 y) h3
  have e3 : 1*(x.a-y.a)+9*(x.b-y.b)+4*(x.c-y.c)+3*(x.d-y.d)+5*(x.e-y.e) = 11*(p3 x / 11-p3 y / 11) := by
    unfold p3 at z3 ⊢
    clear h0 h1 h2 h3 h4 e0 z1 e1 z2 e2
    omega
  have z4 := modDiff (p4 x) (p4 y) h4
  have e4 : 1*(x.a-y.a)+3*(x.b-y.b)+9*(x.c-y.c)+5*(x.d-y.d)+4*(x.e-y.e) = 11*(p4 x / 11-p4 y / 11) := by
    unfold p4 at z4 ⊢
    clear h0 h1 h2 h3 h4 e0 z1 e1 z2 e2 z3 e3
    omega
  rcases linearResidues (x.a-y.a) (x.b-y.b) (x.c-y.c) (x.d-y.d) (x.e-y.e) (p1 x / 11-p1 y / 11) (p2 x / 11-p2 y / 11) (p3 x / 11-p3 y / 11) (p4 x / 11-p4 y / 11) e0 e1 e2 e3 e4 with ⟨a,b,c,d,e⟩
  exact ⟨modBack _ _ a,modBack _ _ b,modBack _ _ c,modBack _ _ d,modBack _ _ e⟩
theorem reverseResidue (x y : Counts) (h : residue x y) (t : total x = total y) : same x y := by
  rcases h with ⟨a,b,c,d,e⟩
  refine ⟨t,?_,?_,?_,?_⟩
  all_goals first | (unfold p1; omega) | (unfold p2; omega) | (unfold p3; omega) | (unfold p4; omega)
theorem shortUnique (x y : Counts) (hx : nonneg x) (hy : nonneg y)
    (bound : total x ≤ 10) (h : same x y) : x = y := by
  have t := h.1
  rcases residues x y h with ⟨a,b,c,d,e⟩
  rcases x with ⟨xa,xb,xc,xd,xe⟩
  rcases y with ⟨ya,yb,yc,yd,ye⟩
  dsimp only [nonneg] at hx hy
  dsimp only [total] at bound t
  dsimp at a b c d e
  congr <;> omega

def q (x : Counts) : Counts := ⟨x.a/11,x.b/11,x.c/11,x.d/11,x.e/11⟩
theorem qNonneg (x : Counts) (h : nonneg x) : nonneg (q x) := by
  rcases h with ⟨a,b,c,d,e⟩
  dsimp only [nonneg, q]
  exact ⟨by omega,by omega,by omega,by omega,by omega⟩
theorem qBound (x : Counts) (_h : nonneg x) (b : total x ≤ 21) : total (q x) ≤ 1 := by
  dsimp only [total, q] at *
  omega
theorem qTotal (x y : Counts) (h : same x y) : total (q x) = total (q y) := by
  have t := h.1
  rcases residues x y h with ⟨a,b,c,d,e⟩
  dsimp only [total, q] at *
  omega
theorem qWeight (x y : Counts) (h : same x y) (w : w5 x % 5 = w5 y % 5) :
    w5 (q x) % 5 = w5 (q y) % 5 := by
  rcases residues x y h with ⟨a,b,c,d,e⟩
  dsimp only [w5, q] at *
  omega
theorem unitCases (x : Counts) (h : nonneg x) (bound : total x ≤ 1) :
    x = ⟨0,0,0,0,0⟩ ∨ x = ⟨1,0,0,0,0⟩ ∨ x = ⟨0,1,0,0,0⟩ ∨
    x = ⟨0,0,1,0,0⟩ ∨ x = ⟨0,0,0,1,0⟩ ∨ x = ⟨0,0,0,0,1⟩ := by
  rcases x with ⟨a,b,c,d,e⟩
  dsimp only [nonneg] at h
  dsimp only [total] at bound
  have z : (a=0 ∧ b=0 ∧ c=0 ∧ d=0 ∧ e=0) ∨ (a=1 ∧ b=0 ∧ c=0 ∧ d=0 ∧ e=0) ∨
    (a=0 ∧ b=1 ∧ c=0 ∧ d=0 ∧ e=0) ∨ (a=0 ∧ b=0 ∧ c=1 ∧ d=0 ∧ e=0) ∨
    (a=0 ∧ b=0 ∧ c=0 ∧ d=1 ∧ e=0) ∨ (a=0 ∧ b=0 ∧ c=0 ∧ d=0 ∧ e=1) := by omega
  rcases z with h|h|h|h|h|h <;> rcases h with ⟨rfl,rfl,rfl,rfl,rfl⟩ <;> simp
theorem unitsUnique (x y : Counts) (hx : nonneg x) (hy : nonneg y)
    (bx : total x ≤ 1) (by' : total y ≤ 1) (t : total x = total y)
    (w : w5 x % 5 = w5 y % 5) : x = y := by
  rcases unitCases x hx bx with rfl|rfl|rfl|rfl|rfl|rfl <;>
  rcases unitCases y hy by' with rfl|rfl|rfl|rfl|rfl|rfl <;>
  first | rfl | (exfalso; exact (by decide : ¬ _ ) t) | (exfalso; exact (by decide : ¬ _ ) w)
theorem longerUnique (x y : Counts) (hx : nonneg x) (hy : nonneg y)
    (bound : total x ≤ 21) (h : same x y) (w : w5 x % 5 = w5 y % 5) : x = y := by
  have t := h.1
  have qeq := unitsUnique (q x) (q y) (qNonneg x hx) (qNonneg y hy)
    (qBound x hx bound) (qBound y hy (by omega)) (qTotal x y h) (qWeight x y h w)
  rcases residues x y h with ⟨a,b,c,d,e⟩
  have a' := congrArg Counts.a qeq
  have b' := congrArg Counts.b qeq
  have c' := congrArg Counts.c qeq
  have d' := congrArg Counts.d qeq
  have e' := congrArg Counts.e qeq
  rcases x with ⟨xa,xb,xc,xd,xe⟩
  rcases y with ⟨ya,yb,yc,yd,ye⟩
  dsimp only [q] at a' b' c' d' e'
  dsimp only at a b c d e
  congr <;> omega
theorem collision11 : same ⟨11,0,0,0,0⟩ ⟨0,11,0,0,0⟩ ∧ (⟨11,0,0,0,0⟩ : Counts) ≠ ⟨0,11,0,0,0⟩ := by
  unfold same total p1 p2 p3 p4
  decide
theorem collision22 : same ⟨11,0,0,0,11⟩ ⟨0,11,0,11,0⟩ ∧
    w5 ⟨11,0,0,0,11⟩ % 5 = w5 ⟨0,11,0,11,0⟩ % 5 ∧
    (⟨11,0,0,0,11⟩ : Counts) ≠ ⟨0,11,0,11,0⟩ := by
  unfold same total p1 p2 p3 p4 w5 <;> decide
end Madhyamaka.Pass2Dedication02

#eval Lean.versionString
#print axioms Madhyamaka.Pass2Dedication02.mul5
#print axioms Madhyamaka.Pass2Dedication02.linearResidues
#print axioms Madhyamaka.Pass2Dedication02.modDiff
#print axioms Madhyamaka.Pass2Dedication02.modBack
#print axioms Madhyamaka.Pass2Dedication02.residues
#print axioms Madhyamaka.Pass2Dedication02.reverseResidue
#print axioms Madhyamaka.Pass2Dedication02.shortUnique
#print axioms Madhyamaka.Pass2Dedication02.qNonneg
#print axioms Madhyamaka.Pass2Dedication02.qBound
#print axioms Madhyamaka.Pass2Dedication02.qTotal
#print axioms Madhyamaka.Pass2Dedication02.qWeight
#print axioms Madhyamaka.Pass2Dedication02.unitCases
#print axioms Madhyamaka.Pass2Dedication02.unitsUnique
#print axioms Madhyamaka.Pass2Dedication02.longerUnique
#print axioms Madhyamaka.Pass2Dedication02.collision11
#print axioms Madhyamaka.Pass2Dedication02.collision22
