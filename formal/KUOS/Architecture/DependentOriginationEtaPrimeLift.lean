import KUOS.Architecture.DependentOriginationEtaPrimePrism
import KUOS.Architecture.DependentOriginationEtaPrimeTorsion

/-! Two levels of observation on the six-block diagram. Keep both lifts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeLift
open KUOS.Architecture.DependentOriginationEtaPrimePrism
open KUOS.Architecture.DependentOriginationEtaPrimeTorsion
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
variable {A B : Type*} [Group A] [Group B]

def balancePL (a b c d e a' b' c' d' e' : A) : A :=
  (a'/a)^6 * (b/b')^4 * (c'/c) * (d'/d)^3 * (e'/e)^2
#print axioms balancePL

theorem firstPL (ab : ∀ x y : A, x*y = y*x)
    {a b c d e a' b' c' d' e' : A}
    (t : facesPT a e b c a' c' e' d b' d') :
    (b/a)^11 = balancePL a b c d e' a' b' c' d' e := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  let F : A → Additive A := Additive.ofMul
  obtain ⟨h0,h1,h2,h3,h4⟩ := t
  have r0 : F d' + F d = F b' + F e' := congrArg F h0
  have r1 : F d' + F a' = F c' + F c := congrArg F h1
  have r2 : F b' + F b = F c' + F e := congrArg F h2
  have r3 : F d + F b = F a' + F a := congrArg F h3
  apply Additive.ofMul.injective
  change (11 : ℕ) • (F b - F a) =
    (6 : ℕ) • (F a' - F a) + (4 : ℕ) • (F b - F b') + (F c' - F c) +
      (3 : ℕ) • (F d' - F d) + (2 : ℕ) • (F e - F e')
  calc
    _ = (6 : ℕ) • (F a' - F a) + (4 : ℕ) • (F b - F b') + (F c' - F c) +
        (3 : ℕ) • (F d' - F d) + (2 : ℕ) • (F e - F e')
        - (2 : ℕ) • (F d' + F d - (F b' + F e'))
        - (1 : ℕ) • (F d' + F a' - (F c' + F c))
        + (2 : ℕ) • (F b' + F b - (F c' + F e))
        + (5 : ℕ) • (F d + F b - (F a' + F a)) := by abel
    _ = _ := by rw [r0,r1,r2,r3]; abel
#print axioms firstPL

theorem secondPL (ab : ∀ x y : A, x*y = y*x)
    {a b c d e a' b' c' d' e' : A}
    (t : facesPT a d e a' c d' b e' b' c') :
    (b/a)^11 = balancePL a b c d e a' b' c' d' e' := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  let F : A → Additive A := Additive.ofMul
  obtain ⟨h0,h1,h2,h3,h4⟩ := t
  have r0 : F c' + F e' = F b' + F b := congrArg F h0
  have r2 : F b' + F e = F d' + F d := congrArg F h2
  have r3 : F e' + F e = F c + F a := congrArg F h3
  have r4 : F b + F d = F a' + F a := congrArg F h4
  apply Additive.ofMul.injective
  change (11 : ℕ) • (F b - F a) =
    (6 : ℕ) • (F a' - F a) + (4 : ℕ) • (F b - F b') + (F c' - F c) +
      (3 : ℕ) • (F d' - F d) + (2 : ℕ) • (F e' - F e)
  calc
    _ = (6 : ℕ) • (F a' - F a) + (4 : ℕ) • (F b - F b') + (F c' - F c) +
        (3 : ℕ) • (F d' - F d) + (2 : ℕ) • (F e' - F e)
        - (1 : ℕ) • (F c' + F e' - (F b' + F b))
        + (3 : ℕ) • (F b' + F e - (F d' + F d))
        - (1 : ℕ) • (F e' + F e - (F c + F a))
        + (6 : ℕ) • (F b + F d - (F a' + F a)) := by abel
    _ = _ := by rw [r0,r2,r3,r4]; abel
#print axioms secondPL

theorem combinePL (H : Subgroup A) {a b c d e a' b' c' d' e' : A}
    (ha : a'/a ∈ H) (hb : b/b' ∈ H) (hc : c'/c ∈ H) (hd : d'/d ∈ H)
    (he : e'/e ∈ H) : balancePL a b c d e a' b' c' d' e' ∈ H :=
  H.mul_mem (H.mul_mem (H.mul_mem (H.mul_mem (H.pow_mem ha 6) (H.pow_mem hb 4))
    hc) (H.pow_mem hd 3)) (H.pow_mem he 2)
#print axioms combinePL

/-- The two alternatives retain all original elements, for any observation. -/
theorem nextPL (ab : ∀ x y : A, x*y = y*x) (q : A →* B) (p : ℕ) (g : A)
    (h : ¬ solublePR q p g) (u : solublePR q (p*p) (g^p)) :
    ∃ z : A, q (z^p) = 1 ∧ ¬ solublePR q p z := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  obtain ⟨w,hw⟩ := u
  rw [pow_mul] at hw
  refine ⟨g / w^p,?_,?_⟩
  · rw [div_pow,map_div,hw,div_eq_mul_inv,mul_inv_cancel]
  rintro ⟨r,hr⟩
  apply h
  refine ⟨r*w,?_⟩
  rw [mul_pow,map_mul,hr,map_div,div_mul_cancel]
#print axioms nextPL

end Algebra

local notation "Joint" => joint199

def visiblePL (x : Obs) (p : ℕ) : Prop :=
  ∃ z : Joint hc f x.le x.root, baseH hc f x (z^p) = 1 ∧ ¬ solublePR (baseH hc f x) p z
#print axioms visiblePL

def deepPL (x : Obs) (p : ℕ) :=
  (poweredPR (commH hc f x) (baseH hc f x) (p*p)).range.comap (baseH hc f x)
#print axioms deepPL

theorem levelPL (x : Obs) (p : ℕ) (z : Joint hc f x.le x.root) :
    z ∈ deepPL hc f x p ↔ solublePR (baseH hc f x) (p*p) z := Iff.rfl
#print axioms levelPL

theorem gapPL (x : Obs) {a b : Joint hc f x.le x.root}
    (h : pairedPT hc f x a b) : solublePR (baseH hc f x) 11 (b/a) := by
  obtain ⟨u,m,e⟩ := symmPO h.2.2
  apply solvePI hc f x 11
  rw [e,commH hc f x a u,mul_div_cancel_right]
  exact m
#print axioms gapPL

def exposedPL (x : Obs) : Prop :=
  ∃ a b, pairedPT hc f x a b ∧ solublePR (baseH hc f x) 11 (b/a) ∧
    ¬ solublePR (baseH hc f x) 121 (b/a)
#print axioms exposedPL

theorem hiddenPL (x : Obs) (h : exposedPL hc f x) : hiddenPT hc f x := by
  obtain ⟨a,b,t,_,no⟩ := h
  refine ⟨a,b,t,?_⟩
  rintro rfl
  exact no ⟨1,by rw [one_pow,div_eq_mul_inv,mul_inv_cancel]⟩
#print axioms hiddenPL

theorem liftPL (x : Obs) {a b c d e : Joint hc f x.le x.root}
    (t : copiesPT hc f x a b c d e) (no : ¬ exposedPL hc f x) :
    solublePR (baseH hc f x) 121 ((b/a)^11) := by
  let H := deepPL hc f x 11
  have step {y z : Joint hc f x.le x.root} (r : pairedPT hc f x y z) : z/y ∈ H := by
    apply (levelPL hc f x 11 _).mpr
    by_contra bad
    exact no ⟨y,z,r,gapPL hc f x r,bad⟩
  have rev {y z : Joint hc f x.le x.root} (r : pairedPT hc f x y z) : y/z ∈ H := by
    simpa only [inv_div] using H.inv_mem (step r)
  apply (levelPL hc f x 11 _).mp
  obtain ⟨a',b',c',d',e',u,v,w,m,n,l|r⟩ := t
  · rw [firstPL (commH hc f x) l]
    exact combinePL H (step u) (rev v) (step w) (step m) (rev n)
  rw [secondPL (commH hc f x) r]
  exact combinePL H (step u) (rev v) (step w) (step m) (step n)
#print axioms liftPL

theorem closePL (x : Obs) {a b : Joint hc f x.le x.root}
    (h : solublePR (baseH hc f x) 11 (b/a)) : nearPO (kernelPO hc f x) b a := by
  obtain ⟨z,hz⟩ := h
  refine ⟨b/a,?_,?_⟩
  · change baseH hc f x (b/a) ∈ spanPR (baseH hc f x) (actualPR hc f x) 11
    rw [← hz]
    exact powerMemPO hc f x z
  rw [commH hc f x a _,div_mul_cancel]
#print axioms closePL

theorem detectPL (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 χ) {a b c d e : Joint hc f x.le x.root}
    {u v : Fin 5} (ne : u ≠ v) (ha : stagePO hc f x u.val a) (hb : stagePO hc f x v.val b)
    (t : copiesPT hc f x a b c d e) : exposedPL hc f x ∨ visiblePL hc f x 11 := by
  by_cases no : exposedPL hc f x
  · exact Or.inl no
  right
  refine nextPL (commH hc f x) (baseH hc f x) 11 (b/a) ?_ (liftPL hc f x t no)
  intro sol
  exact ne (differentPO hc f x χ h u v ha hb (symmPO (closePL hc f x sol)))
#print axioms detectPL

def atlasPL (x : Obs) (u v w y z : Fin 4 → Joint hc f x.le x.root) : Prop :=
  windowPO hc f x u ∧ windowPO hc f x v ∧ windowPO hc f x w ∧ windowPO hc f x y ∧
  windowPO hc f x z ∧ u 0 = v 0 ∧ v 1 = w 1 ∧ w 2 = y 2 ∧ y 3 = z 3 ∧
  u 1 = w 0 ∧ u 2 = y 0 ∧ u 3 = z 0 ∧ v 2 = y 1 ∧ v 3 = z 1 ∧ w 3 = z 2
#print axioms atlasPL

set_option maxHeartbeats 1000000

theorem sixPL (x : Obs) {k l m n o : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m)
    (d : Br m n) (e : Br n o) (g : Br o x.t) :
    ∃ u v w y z, atlasPL hc f x u v w y z ∧
      (∀ i, (u i).val = foldPI hc f x.le x.root (.fork a b) c d e g i) ∧
      (∀ i, (v i).val = foldPI hc f x.le x.root a (.fork b c) d e g i) ∧
      (∀ i, (w i).val = foldPI hc f x.le x.root a b (.fork c d) e g i) ∧
      (∀ i, (y i).val = foldPI hc f x.le x.root a b c (.fork d e) g i) ∧
      (∀ i, (z i).val = foldPI hc f x.le x.root a b c d (.fork e g) i) := by
  obtain ⟨u,hu,eu⟩ := liftPB hc f x (foldPI hc f x.le x.root (.fork a b) c d e g)
    ⟨l,m,n,o,(.fork a b),c,d,e,g,rfl⟩
  obtain ⟨v,hv,ev⟩ := liftPB hc f x (foldPI hc f x.le x.root a (.fork b c) d e g)
    ⟨k,m,n,o,a,(.fork b c),d,e,g,rfl⟩
  obtain ⟨w,hw,ew⟩ := liftPB hc f x (foldPI hc f x.le x.root a b (.fork c d) e g)
    ⟨k,l,n,o,a,b,(.fork c d),e,g,rfl⟩
  obtain ⟨y,hy,ey⟩ := liftPB hc f x (foldPI hc f x.le x.root a b c (.fork d e) g)
    ⟨k,l,m,o,a,b,c,(.fork d e),g,rfl⟩
  obtain ⟨z,hz,ez⟩ := liftPB hc f x (foldPI hc f x.le x.root a b c d (.fork e g))
    ⟨k,l,m,n,a,b,c,d,(.fork e g),rfl⟩
  obtain ⟨p,q,r,t⟩ := seamPP hc f x.le x.root a b c d e g
  refine ⟨u,v,w,y,z,⟨hu,hv,hw,hy,hz,?_,?_,?_,?_,?_,?_,?_,?_,?_,?_⟩,eu,ev,ew,ey,ez⟩
  · apply Subtype.ext; rw [eu,ev]; exact p
  · apply Subtype.ext; rw [ev,ew]; exact q
  · apply Subtype.ext; rw [ew,ey]; exact r
  · apply Subtype.ext; rw [ey,ez]; exact t
  · apply Subtype.ext; rw [eu,ew]; simp [foldPI]
  · apply Subtype.ext; rw [eu,ey]; simp [foldPI]
  · apply Subtype.ext; rw [eu,ez]; simp [foldPI]
  · apply Subtype.ext; rw [ev,ey]; simp [foldPI]
  · apply Subtype.ext; rw [ev,ez]; simp [foldPI]
  · apply Subtype.ext; rw [ew,ez]; simp [foldPI]
#print axioms sixPL

theorem buildPL (x : Obs) (long : x.s+6 ≤ x.t) :
    ∃ u v w y z, atlasPL hc f x u v w y z := by
  obtain ⟨g⟩ := (generated158 (x.s+5) x.t).mpr (by omega)
  obtain ⟨u,v,w,y,z,h,_⟩ := sixPL hc f x (.tip x.s) (.tip (x.s+1)) (.tip (x.s+2))
    (.tip (x.s+3)) (.tip (x.s+4)) g
  exact ⟨u,v,w,y,z,h⟩
#print axioms buildPL

theorem facesPL (x : Obs) (low : shorterPB hc f x.s x.t)
    {u v w y z : Fin 4 → Joint hc f x.le x.root} (h : atlasPL hc f x u v w y z) :
    facesPT (y 3) (w 3) (w 2) (v 3) (v 2) (v 1) (u 3) (u 2) (u 1) (u 0) := by
  obtain ⟨hu,hv,hw,hy,hz,p,q,r,t,i₁,i₂,i₃,i₄,i₅,i₆⟩ := h
  refine ⟨windowPB hc f x low u hu,?_,?_,?_,?_⟩
  · rw [p]; exact windowPB hc f x low v hv
  · rw [i₁,q]; exact windowPB hc f x low w hw
  · rw [i₂,r,i₄]; exact windowPB hc f x low y hy
  rw [i₃,i₆,i₅,t]; exact windowPB hc f x low z hz
#print axioms facesPL

theorem rotatePL (x : Obs) (low : shorterPB hc f x.s x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) (h : focusF hc f x 11 χ)
    {u v w y z : Fin 4 → Joint hc f x.le x.root} (t : atlasPL hc f x u v w y z)
    {i₀ j₀ : Fin 5} (ne : i₀ ≠ j₀) (ha : stagePO hc f x i₀.val (y 3))
    (data :
      (stagePO hc f x j₀.val (w 2) ∧ pairedPT hc f x (y 3) (v 2) ∧
       pairedPT hc f x (w 2) (u 1) ∧ pairedPT hc f x (v 3) (v 1) ∧
       pairedPT hc f x (u 2) (u 0) ∧ pairedPT hc f x (w 3) (u 3)) ∨
      (stagePO hc f x j₀.val (u 3) ∧ pairedPT hc f x (y 3) (v 3) ∧
       pairedPT hc f x (u 3) (u 1) ∧ pairedPT hc f x (v 2) (u 0) ∧
       pairedPT hc f x (w 3) (v 1) ∧ pairedPT hc f x (w 2) (u 2))) :
    exposedPL hc f x ∨ visiblePL hc f x 11 := by
  have eq := facesPL hc f x low t
  rcases data with ⟨hb,p,q,r,s,m⟩|⟨hb,p,q,r,s,m⟩
  · exact detectPL hc f x χ h (c := v 3) (d := u 2) (e := w 3) ne ha hb
      ⟨_,_,_,_,_,p,q,r,s,m,Or.inl eq⟩
  exact detectPL hc f x χ h (c := v 2) (d := w 3) (e := w 2) ne ha hb
    ⟨_,_,_,_,_,p,q,r,s,m,Or.inr eq⟩
#print axioms rotatePL

def obstructionPL (x : Obs) (p : ℕ) : Prop :=
  visiblePL hc f x p ∨ ¬ solublePR (baseH hc f x) (p*p) ((seed216 hc f x)^p)
#print axioms obstructionPL

theorem necessaryPL (x : Obs) (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p)
    (h : focusF hc f x p χ) : obstructionPL hc f x p := by
  by_cases t : solublePR (baseH hc f x) (p*p) ((seed216 hc f x)^p)
  · exact Or.inl (nextPL (commH hc f x) (baseH hc f x) p (seed216 hc f x)
      (blockedH hc f x p χ h) t)
  exact Or.inr t
#print axioms necessaryPL

theorem rulePL
    (run : ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ x : Sample209 hc f a b, scan hc f x = x →
      shorterPB hc f x.s x.t → ∀ p, requestH hc f x p → obstructionPL hc f x p →
      testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x ∨
        conflictPP hc f x ∨ (¬ exposedPL hc f x ∧ ¬ visiblePL hc f x 11 ∧
          ∃ a b c d e, copiesPT hc f x a b c d e ∧ ∃ u v : Fin 5,
            u ≠ v ∧ stagePO hc f x u.val a ∧ stagePO hc f x v.val b)))) :
    rulePB hc f i j := by
  apply (exactPP hc f).mpr
  suffices main : ∀ n : ℕ, ∀ {a b : ℕ}, i ≤ a → b ≤ j → b-a ≤ n → pent188 hc f a b from
    by
      intro o p q u v l r a b c d
      exact main (j-i) le_rfl le_rfl le_rfl l r a b c d
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro a b lo hi len
    by_contra bad
    obtain ⟨x,p,c,h,t⟩ := chooseH hc f bad
    have low : shorterPB hc f x.s x.t := by
      intro u v l r k
      have ls := x.lo
      have rt := x.hi
      intro o p q₀ y z l₁ r₁ a₁ b₁ c₁ d₁
      exact ih (v-u) (by omega) (lo.trans (ls.trans l)) ((r.trans rt).trans hi) le_rfl
        l₁ r₁ a₁ b₁ c₁ d₁
    rcases run lo hi x h.1 low p t (necessaryPL hc f x p c h) with old|⟨rfl,cov|rel|test|conf|extra⟩
    · exact excludePI hc f x p c h old
    · exact excludePO hc f x c h cov
    · exact blockedH hc f x 11 c h (rootPW hc f x rel)
    · exact excludePB hc f x low c h test
    · obtain ⟨u,v,m,n,hu,hv,e,ne⟩ := conf
      exact blockedH hc f x 11 c h (mismatchPP hc f x hu hv e ne)
    obtain ⟨no,vis,a₁,b₁,c₁,d₁,e₁,g,u,v,ne,ha,hb⟩ := extra
    exact vis ((detectPL hc f x c h ne ha hb g).resolve_left no)
#print axioms rulePL

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeLift
