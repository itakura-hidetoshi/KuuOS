import Mathlib.Tactic.Abel
import KUOS.Architecture.DependentOriginationEtaPrimeBoundary

/-! Six-block torsion, and the exact scope of abstract boundary equations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeTorsion
open KUOS.Architecture.DependentOriginationEtaPrimeBoundary
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaPrimeWeight
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV183 (frame183 chain183)
open KUOS.Architecture.DependentOriginationEtaV189 (squares189)
open KUOS.Architecture.DependentOriginationEtaPrimeOverlap
open KUOS.Architecture.DependentOriginationEtaPrimeIncidence
open KUOS.Architecture.DependentOriginationEtaPrimeRelay
open KUOS.Architecture.DependentOriginationEtaPrimeDescent
open KUOS.Architecture.DependentOriginationEtaPrimeNorm
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.C60PoleExchange
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible)
open KUOS.Architecture.DependentOriginationEtaV118 (generators)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions restriction inverseRestriction)
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV143
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146 (observe)
open KUOS.Architecture.DependentOriginationEtaV158
open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.DependentOriginationEtaV161
open KUOS.Architecture.DependentOriginationEtaV165
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV183 (face183)
open KUOS.Architecture.DependentOriginationEtaV180
open KUOS.Architecture.DependentOriginationEtaV186 (observeGroup186)
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV192
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaPrimeTransfer
open KUOS.Architecture.DependentOriginationEtaPrimeResidual
open KUOS.Architecture.DependentOriginationEtaPrimeLimit
open KUOS.Architecture.DependentOriginationEtaPrimeCompletion
open KUOS.Architecture.DependentOriginationEtaPrimeCone
open KUOS.Architecture.DependentOriginationEtaPrimeWindow
open KUOS.Architecture.DependentOriginationEtaPrimeSignal
open KUOS.Architecture.DependentOriginationEtaPrimeFocus

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u w

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

local notation "Obs" => Sample209 hc f i j


section Algebra
variable {A : Type*} [Group A]

/-- Entries in increasing order of triples of five cuts. -/
def facesPT (a b c d e f g h i j : A) : Prop :=
  j*h = i*g ∧ j*e = f*d ∧ i*c = f*b ∧ h*c = e*a ∧ g*b = d*a
#print axioms facesPT

def orbitPT (a b c d e : A) : Prop :=
  a*a = b*d ∧ b*b = c*e ∧ c*c = d*a ∧ d*d = e*b ∧ e*e = a*c
#print axioms orbitPT

theorem layoutsPT (ab : ∀ x y : A, x*y = y*x) (a b c d e : A) :
    (facesPT a e b c a c e d b d ↔ orbitPT a b c d e) ∧
    (facesPT a d e a c d b e b c ↔ orbitPT a b c d e) := by
  constructor
  · constructor
    · rintro ⟨u,v,w,x,y⟩
      exact ⟨x.symm.trans (ab d b),w,v.symm,u.trans (ab b e),y.trans (ab c a)⟩
    rintro ⟨u,v,w,x,y⟩
    exact ⟨x.trans (ab e b),w.symm,v,(ab d b).trans u.symm,y.trans (ab a c)⟩
  constructor
  · rintro ⟨u,v,w,x,y⟩
    exact ⟨y.symm,u.symm,v,w.symm.trans (ab b e),x.trans (ab c a)⟩
  rintro ⟨u,v,w,x,y⟩
  exact ⟨v.symm,w,(ab b e).trans x.symm,y.trans (ab a c),u.symm⟩
#print axioms layoutsPT

theorem torsionPT (ab : ∀ x y : A, x*y = y*x) {a b c d e : A}
    (p : a*a = b*d) (q : b*b = c*e) (r : c*c = d*a) (s : d*d = e*b) :
    a^11 = b^11 := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  suffices h : a^11*(d^5*c^2*e^2) = b^11*(d^5*c^2*e^2) from mul_right_cancel h
  calc
    _ = (a*a)^5 * (d*d)^2 * (c*e)^2 * (d*a) := by
      simp only [pow_succ,pow_zero,one_mul]
      ac_rfl
    _ = (b*d)^5 * (e*b)^2 * (b*b)^2 * (c*c) := by rw [p,s,← q,← r]
    _ = _ := by
      simp only [pow_succ,pow_zero,one_mul]
      ac_rfl
#print axioms torsionPT

theorem sharpPT :
    ∃ a : Multiplicative (ZMod 11),
      orbitPT a (a^4) (a^16) (a^64) (a^256) ∧ ¬ ∃ w, w^11 = a := by
  obtain ⟨a,_,no⟩ := failurePW
  have t : ∀ x : Multiplicative (ZMod 11),
      orbitPT x (x^4) (x^16) (x^64) (x^256) := by
    intro x
    have h := killedPI x
    have eq (n m : ℕ) (p : n%11 = m%11) : x^n = x^m := by
      have red (k : ℕ) : x^(k%11) = x^k := by
        calc
          _ = x^(k%11) * (x^11)^(k/11) := by rw [h,one_pow,mul_one]
          _ = _ := by rw [← pow_mul,← pow_add,Nat.mod_add_div]
      exact (red n).symm.trans ((congrArg (fun k : ℕ => x^k) p).trans (red m))
    unfold orbitPT
    refine ⟨?_,?_,?_,?_,?_⟩
    · rw [← pow_two,← pow_add]; exact eq 2 68 rfl
    · rw [← pow_add,← pow_add]; exact eq 8 272 rfl
    · rw [← pow_add,← pow_succ]; exact eq 32 65 rfl
    · rw [← pow_add,← pow_add]; exact eq 128 260 rfl
    · rw [← pow_add,← pow_succ']; exact eq 512 17 rfl
  exact ⟨a,t a,no⟩
#print axioms sharpPT

end Algebra

/-- Additive coordinates for full-interval top edges. Proper edges carry zero.
This is a model of the boundary equations, not an assertion about turned159. -/
def defectPP {A : Type*} [AddCommGroup A] (w : ℕ → ℕ → A) (a b c : ℕ) : A :=
  w a c - w b c - w a b
#print axioms defectPP

theorem closedPP {A : Type*} [AddCommGroup A] (w : ℕ → ℕ → A) (a b c d : ℕ) :
    defectPP w b c d + defectPP w a b d = defectPP w a c d + defectPP w a b c := by
  unfold defectPP
  abel
#print axioms closedPP

theorem realizePP {A : Type*} [AddCommGroup A] (t : ℕ → ℕ → ℕ → A) (n : ℕ)
    (h : ∀ a b c, 0 < a → a < b → b < c → c ≤ n →
      t a b c + t 0 a c = t 0 b c + t 0 a b) :
    ∃ w : ℕ → ℕ → A, ∀ a b c, a < b → b < c → c ≤ n → defectPP w a b c = t a b c := by
  refine ⟨fun a b => if a = 0 then 0 else -t 0 a b, ?_⟩
  intro a b c ab bc cn
  have nb : b ≠ 0 := by omega
  by_cases ha : a = 0
  · subst a
    simp [defectPP,nb]
  simp only [defectPP,if_neg ha,if_neg nb]
  have eq := h a b c (by omega) ab bc cn
  calc
    _ = t 0 b c + t 0 a b - t 0 a c := by abel
    _ = _ := by rw [← eq, add_sub_cancel_right]
#print axioms realizePP


local notation "Joint" => joint199

def pairedPT (x : Obs) (a b : Joint hc f x.le x.root) : Prop :=
  a ∈ actualPR hc f x ∧ b ∈ actualPR hc f x ∧ nearPO (kernelPO hc f x) a b
#print axioms pairedPT

theorem pairPT (x : Obs) {a b : Joint hc f x.le x.root} {n : ℕ}
    (u : stagePO hc f x n a) (v : stagePO hc f x n b) : pairedPT hc f x a b :=
  ⟨u.1,v.1,transPO (symmPO u.2) v.2⟩
#print axioms pairPT

def hiddenPT (x : Obs) : Prop :=
  ∃ a b, pairedPT hc f x a b ∧ a ≠ b
#print axioms hiddenPT

theorem separatePT (x : Obs) (h : ¬ hiddenPT hc f x)
    {a b : Joint hc f x.le x.root} (eq : pairedPT hc f x a b) : a = b := by
  by_contra ne
  exact h ⟨a,b,eq,ne⟩
#print axioms separatePT

def copiesPT (x : Obs) (a b c d e : Joint hc f x.le x.root) : Prop :=
  ∃ a' b' c' d' e', pairedPT hc f x a a' ∧ pairedPT hc f x b b' ∧
    pairedPT hc f x c c' ∧ pairedPT hc f x d d' ∧ pairedPT hc f x e e' ∧
    (facesPT a e b c a' c' e' d b' d' ∨ facesPT a d e a' c d' b e' b' c')
#print axioms copiesPT

theorem splitPT (x : Obs) {a b c d e : Joint hc f x.le x.root}
    (h : copiesPT hc f x a b c d e) : hiddenPT hc f x ∨ a^11 = b^11 := by
  by_cases z : hiddenPT hc f x
  · exact Or.inl z
  right
  obtain ⟨a',b',c',d',e',u,v,w,m,n,t⟩ := h
  rw [← separatePT hc f x z u,← separatePT hc f x z v,← separatePT hc f x z w,
    ← separatePT hc f x z m,← separatePT hc f x z n] at t
  have l := layoutsPT (commH hc f x) a b c d e
  obtain ⟨p,q,r,s,_⟩ := t.elim l.1.mp l.2.mp
  exact torsionPT (commH hc f x) p q r s
#print axioms splitPT

theorem residualPT (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 χ) {a b c d e : Joint hc f x.le x.root}
    {u v : Fin 5} (ne : u ≠ v)
    (ha : stagePO hc f x u.val a) (hb : stagePO hc f x v.val b)
    (t : copiesPT hc f x a b c d e) :
    hiddenPT hc f x ∨ (a ≠ b ∧ a^11 = b^11) := by
  rcases splitPT hc f x t with z|z
  · exact Or.inl z
  refine Or.inr ⟨?_,z⟩
  rintro rfl
  exact ne (differentPO hc f x χ h u v ha hb (reflPO _ _))
#print axioms residualPT

theorem rootPT (x : Obs) {a b c d e : Joint hc f x.le x.root}
    {u v : Fin 5} (ne : u ≠ v)
    (ha : stagePO hc f x u.val a) (hb : stagePO hc f x v.val b)
    (t : copiesPT hc f x a b c d e)
    (sep : ¬ hiddenPT hc f x) (inj : a^11 = b^11 → a = b) : rootH hc f x 11 := by
  have eq := inj ((splitPT hc f x t).resolve_left sep)
  have nz : ¬ 11 ∣ phasePB u + 10 * phasePB v := by
    exact (show ∀ i j : Fin 5, i ≠ j → ¬ 11 ∣ phasePB i + 10 * phasePB j by decide) u v ne
  exact extractPB hc f x (n := phasePB u) (m := phasePB v) ha.2 hb.2
    (congrArg (baseH hc f x) eq) nz
#print axioms rootPT

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeTorsion
