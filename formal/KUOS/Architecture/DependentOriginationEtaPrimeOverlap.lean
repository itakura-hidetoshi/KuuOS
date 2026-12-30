import KUOS.Architecture.DependentOriginationEtaPrimeIncidence

/-! Cross-window transitions at a fixed root and observation.
All comparisons retain their witnesses in the original group.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeOverlap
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

def nearPO (H : Subgroup A) (a b : A) : Prop := ∃ u ∈ H, a = b*u
#print axioms nearPO

theorem reflPO (H : Subgroup A) (a : A) : nearPO H a a :=
  ⟨1,H.one_mem,(mul_one a).symm⟩
#print axioms reflPO

theorem symmPO {H : Subgroup A} {a b : A} (h : nearPO H a b) : nearPO H b a := by
  obtain ⟨u,m,rfl⟩ := h
  exact ⟨u⁻¹,H.inv_mem m,by rw [mul_assoc,mul_inv_cancel,mul_one]⟩
#print axioms symmPO

theorem transPO {H : Subgroup A} {a b c : A} (h : nearPO H a b) (k : nearPO H b c) :
    nearPO H a c := by
  obtain ⟨u,m,rfl⟩ := h
  obtain ⟨v,n,rfl⟩ := k
  exact ⟨v*u,H.mul_mem n m,(mul_assoc _ _ _)⟩
#print axioms transPO

theorem powerPO (ab : ∀ a b : A, a*b = b*a) {H : Subgroup A} {a b : A}
    (h : nearPO H a b) (n : ℕ) : nearPO H (a^n) (b^n) := by
  obtain ⟨u,m,rfl⟩ := h
  exact ⟨u^n,H.pow_mem m n,(show Commute b u from ab b u).mul_pow n⟩
#print axioms powerPO

theorem driftPO (ab : ∀ a b : A, a*b = b*a) (H : Subgroup A)
    (powH : ∀ a : A, a^11 ∈ H) (a b : A) :
    (firstPR a b ∈ H ∨ lastPR a b ∈ H) ↔ nearPO H (a^4) b := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  constructor
  · intro h
    have d : a^4 * b^10 ∈ H := by
      rcases h with s|t
      · have hs := H.pow_mem s 2
        rw [firstPR,mul_pow,← pow_mul,← pow_mul] at hs
        exact hs
      have ht := H.pow_mem t 5
      rw [lastPR,mul_pow,← pow_mul,← pow_mul,show (3:ℕ)*5 = 11+4 from rfl,
        pow_add,mul_assoc] at ht
      have v := H.mul_mem (H.inv_mem (powH a)) ht
      rwa [← mul_assoc,inv_mul_cancel,one_mul] at v
    refine ⟨(a^4*b^10)*(b^11)⁻¹,H.mul_mem d (H.inv_mem (powH b)),?_⟩
    rw [← mul_assoc,← mul_assoc b,mul_comm b (a^4),mul_assoc (a^4) b,
      ← pow_succ',mul_assoc,mul_inv_cancel,mul_one]
  rintro ⟨u,m,e⟩
  right
  have k : a^11 = lastPR a b * u^2 := by
    rw [show (11:ℕ) = 3+4*2 from rfl,pow_add,pow_mul,e,mul_pow,lastPR,mul_assoc]
  have v := H.mul_mem (powH a) (H.inv_mem (H.pow_mem m 2))
  rwa [k,mul_assoc,mul_inv_cancel,mul_one] at v
#print axioms driftPO

theorem lapPO (H : Subgroup A) (a : A) (h : a^11 ∈ H) :
    nearPO H (a^(4^5 : ℕ)) a := by
  refine ⟨(a^11)^93,H.pow_mem h 93,?_⟩
  rw [← pow_mul,← pow_succ']
  exact congrArg (fun k : ℕ => a^k) (show (4:ℕ)^5 = 11*93+1 by decide)
#print axioms lapPO

theorem combinePO (ab : ∀ a b : A, a*b = b*a) {H : Subgroup A} {a b c d : A}
    (e : nearPO H a b) (f : nearPO H c d) : nearPO H (a*c) (b*d) := by
  obtain ⟨u,m,rfl⟩ := e
  obtain ⟨v,n,rfl⟩ := f
  refine ⟨u*v,H.mul_mem m n,?_⟩
  rw [mul_assoc,← mul_assoc u,ab u d,mul_assoc d,← mul_assoc]
#print axioms combinePO

theorem sumPO (ab : ∀ a b : A, a*b = b*a) (H : Subgroup A)
    (a b c d e : A) (powH : a^11 ∈ H)
    (hb : nearPO H (a^4) b) (hc' : nearPO H (a^16) c)
    (hd : nearPO H (a^64) d) (he : nearPO H (a^256) e) :
    a*b*c*d*e ∈ H := by
  have z := combinePO ab (combinePO ab (combinePO ab (combinePO ab (reflPO H a) hb) hc') hd) he
  obtain ⟨w,m,t⟩ := symmPO z
  rw [t,← pow_succ',← pow_add,← pow_add,← pow_add]
  exact H.mul_mem (show a^(11*31) ∈ H by rw [pow_mul]; exact H.pow_mem powH _) m
#print axioms sumPO

/-- Two four-entry charts can jointly support all edges of a nontrivial
five-cycle. These are abstract readings, with no assertion of realization
by based199. Each chart separately has a missing successor. -/
theorem examplePO :
    ∃ (u v : Fin 4 → Multiplicative (ZMod 11)),
      u 3 = v 0 ∧ v 2 = u 0 ∧ v 3 = u 1 ∧ u 0 ≠ 1 ∧
      u 0 ^ 4 = u 1 ∧ u 1 ^ 4 = u 2 ∧ u 2 ^ 4 = u 3 ∧
      v 0 ^ 4 = v 1 ∧ v 1 ^ 4 = v 2 ∧
      (∃ i, u i ≠ 1 ∧ ∀ j, u j ≠ u i ^ 4) ∧
      (∃ i, v i ≠ 1 ∧ ∀ j, v j ≠ v i ^ 4) := by
  obtain ⟨a,_,_,_,_,no⟩ := counterPR
  have ne : a ≠ 1 := fun h => no ⟨1,(one_pow _).trans h.symm⟩
  let b := a^4
  let c := b^4
  let d := c^4
  let e := d^4
  let u : Fin 4 → Multiplicative (ZMod 11) :=
    fun k => if k = 0 then a else if k = 1 then b else if k = 2 then c else d
  let v : Fin 4 → Multiplicative (ZMod 11) :=
    fun k => if k = 0 then d else if k = 1 then e else if k = 2 then a else b
  have lap : e^4 = a := by
    unfold e d c b
    rw [← pow_mul,← pow_mul,← pow_mul,← pow_mul]
    change a^(11*93+1) = a
    rw [pow_succ,pow_mul,killedPI,one_pow,one_mul]
  obtain ⟨_,i,_,_,hi,hu⟩ := boundaryPI u 0 (killedPI _) ne
  obtain ⟨_,j,_,_,hj,hv⟩ := boundaryPI v 2 (killedPI _) ne
  exact ⟨u,v,rfl,rfl,rfl,ne,rfl,rfl,rfl,rfl,lap,⟨i,hi,hu⟩,⟨j,hj,hv⟩⟩
#print axioms examplePO

end Algebra

local notation "Joint" => joint199

def kernelPO (x : Obs) : Subgroup (Joint hc f x.le x.root) :=
  (spanPR (baseH hc f x) (actualPR hc f x) 11).comap (baseH hc f x)
#print axioms kernelPO

theorem powerMemPO (x : Obs) (a : Joint hc f x.le x.root) : a^11 ∈ kernelPO hc f x := by
  have sub : spanPR (ambientH hc f x) (seeds199 hc f x.le x.root) 11 ≤
      spanPR (baseH hc f x) (actualPR hc f x) 11 := by
    rw [spanPR,Subgroup.closure_le]
    rintro _ ⟨y,hy,rfl⟩
    exact Subgroup.subset_closure ⟨⟨y,Subgroup.subset_closure hy⟩,hy,rfl⟩
  exact sub (spanPowerPR (A := CategoryTheory.Aut (path159 hc f x.root x.le))
    (fun v w => commute180 (path180 hc f x.le x.root) w v)
    (ambientH hc f x) _ 11 a.val a.property)
#print axioms powerMemPO

theorem followPO (x : Obs) (a b : Joint hc f x.le x.root) :
    followPI hc f x a b ↔ nearPO (kernelPO hc f x) (a^4) b :=
  driftPO (commH hc f x) _ (powerMemPO hc f x) a b
#print axioms followPO

theorem gluePO (x : Obs) {a b c d : Joint hc f x.le x.root}
    (l : nearPO (kernelPO hc f x) a c) (r : nearPO (kernelPO hc f x) b d) :
    followPI hc f x a b ↔ followPI hc f x c d := by
  rw [followPO,followPO]
  have h := powerPO (commH hc f x) l 4
  exact ⟨fun t => transPO (symmPO h) (transPO t r),
    fun t => transPO h (transPO t (symmPO r))⟩
#print axioms gluePO

theorem samePO (x : Obs) (a b : Joint hc f x.le x.root)
    (e : baseH hc f x a = baseH hc f x b) : nearPO (kernelPO hc f x) a b := by
  refine ⟨b⁻¹*a,?_,by rw [← mul_assoc,mul_inv_cancel,one_mul]⟩
  change baseH hc f x (b⁻¹*a) ∈ spanPR (baseH hc f x) (actualPR hc f x) 11
  rw [map_mul,map_inv,e,inv_mul_cancel]
  exact Subgroup.one_mem _
#print axioms samePO

theorem uniquePO (x : Obs) {a b d : Joint hc f x.le x.root}
    (u : followPI hc f x a b) (v : followPI hc f x a d) :
    nearPO (kernelPO hc f x) b d :=
  transPO (symmPO ((followPO hc f x a b).mp u)) ((followPO hc f x a d).mp v)
#print axioms uniquePO

def stagePO (x : Obs) (n : ℕ) (b : Joint hc f x.le x.root) : Prop :=
  b ∈ actualPR hc f x ∧ nearPO (kernelPO hc f x) ((seed216 hc f x)^(4^n : ℕ)) b
#print axioms stagePO

theorem startPO (x : Obs) : stagePO hc f x 0 (seed216 hc f x) := by
  refine ⟨seedPR hc f x,?_⟩
  rw [pow_zero,pow_one]
  exact reflPO _ _
#print axioms startPO

theorem stepPO (x : Obs) {n : ℕ} {a b : Joint hc f x.le x.root}
    (ha : stagePO hc f x n a) (hb : b ∈ actualPR hc f x) :
    followPI hc f x a b ↔ stagePO hc f x (n+1) b := by
  have h := powerPO (commH hc f x) ha.2 4
  rw [← pow_mul,← pow_succ] at h
  rw [followPO]
  exact ⟨fun e => ⟨hb,transPO h e⟩,fun t => transPO (symmPO h) t.2⟩
#print axioms stepPO

theorem closePO (x : Obs) {a : Joint hc f x.le x.root} (h : stagePO hc f x 4 a) :
    followPI hc f x a (seed216 hc f x) :=
  (stepPO hc f x h (seedPR hc f x)).mpr
    ⟨seedPR hc f x,lapPO _ _ (powerMemPO hc f x _)⟩
#print axioms closePO

/-- Every four-step continuation has a product in the observed power span. -/
theorem productPO (x : Obs) (b c d e : Joint hc f x.le x.root)
    (hb : stagePO hc f x 1 b) (hc' : stagePO hc f x 2 c)
    (hd : stagePO hc f x 3 d) (he : stagePO hc f x 4 e) :
    memberPI hc f x 11 (seed216 hc f x * b * c * d * e) :=
  sumPO (commH hc f x) (kernelPO hc f x) (seed216 hc f x) b c d e
    (powerMemPO hc f x _) hb.2 hc'.2 hd.2 he.2
#print axioms productPO

def fullPO (x : Obs) : Prop := ∀ n : Fin 5, ∃ b, stagePO hc f x n.val b
#print axioms fullPO

def circuitPO (x : Obs) : Prop :=
  ∃ b c d e, b ∈ actualPR hc f x ∧ c ∈ actualPR hc f x ∧
    d ∈ actualPR hc f x ∧ e ∈ actualPR hc f x ∧
    followPI hc f x (seed216 hc f x) b ∧ followPI hc f x b c ∧ followPI hc f x c d ∧
    followPI hc f x d e ∧ followPI hc f x e (seed216 hc f x)
#print axioms circuitPO

theorem circuitIffPO (x : Obs) : circuitPO hc f x ↔ fullPO hc f x := by
  constructor
  · rintro ⟨b,c,d,e,mb,mc,md,me,s,t,u,v,_⟩
    have h₁ := (stepPO hc f x (startPO hc f x) mb).mp s
    have h₂ := (stepPO hc f x h₁ mc).mp t
    have h₃ := (stepPO hc f x h₂ md).mp u
    have h₄ := (stepPO hc f x h₃ me).mp v
    intro n
    have casesN : n.val = 0 ∨ n.val = 1 ∨ n.val = 2 ∨ n.val = 3 ∨ n.val = 4 := by omega
    rcases casesN with k|k|k|k|k <;> rw [k]
    · exact ⟨_,startPO hc f x⟩
    · exact ⟨b,h₁⟩
    · exact ⟨c,h₂⟩
    · exact ⟨d,h₃⟩
    exact ⟨e,h₄⟩
  intro h
  obtain ⟨b,hb⟩ := h 1
  obtain ⟨c,hc'⟩ := h 2
  obtain ⟨d,hd⟩ := h 3
  obtain ⟨e,he⟩ := h 4
  exact ⟨b,c,d,e,hb.1,hc'.1,hd.1,he.1,
    (stepPO hc f x (startPO hc f x) hb.1).mpr hb,
    (stepPO hc f x hb hc'.1).mpr hc',(stepPO hc f x hc' hd.1).mpr hd,
    (stepPO hc f x hd he.1).mpr he,closePO hc f x he⟩
#print axioms circuitIffPO

def walkPO (x : Obs) : ℕ → Joint hc f x.le x.root → Prop
  | 0, a => a = seed216 hc f x
  | n+1, b => b ∈ actualPR hc f x ∧ ∃ a, walkPO x n a ∧ followPI hc f x a b
#print axioms walkPO

theorem tracePO (x : Obs) (n : ℕ) (a : Joint hc f x.le x.root) (h : walkPO hc f x n a) :
    stagePO hc f x n a := by
  induction n generalizing a with
  | zero =>
    change a = seed216 hc f x at h
    rw [h]
    exact startPO hc f x
  | succ n ih =>
    rw [walkPO] at h
    obtain ⟨m,b,hb,e⟩ := h
    exact (stepPO hc f x (ih b hb) m).mp e
#print axioms tracePO

def stopPO (x : Obs) : Prop :=
  ∃ (n : ℕ) (a : Joint hc f x.le x.root), n < 4 ∧ walkPO hc f x n a ∧
    ∀ b ∈ actualPR hc f x, ¬ followPI hc f x a b
#print axioms stopPO

theorem stopIffPO (x : Obs) : stopPO hc f x ↔ ¬ fullPO hc f x := by
  constructor
  · rintro ⟨n,a,lt,h,no⟩ all
    obtain ⟨b,hb⟩ := all ⟨n+1,by omega⟩
    exact no b hb.1 ((stepPO hc f x (tracePO hc f x n a h) hb.1).mpr hb)
  intro miss
  by_contra no
  apply miss
  intro i₀
  have aux (n : ℕ) (le : n ≤ 4) : ∃ a, walkPO hc f x n a := by
    induction n with
    | zero => exact ⟨seed216 hc f x,rfl⟩
    | succ n ih =>
      obtain ⟨a,ha⟩ := ih (by omega)
      have next : ∃ b ∈ actualPR hc f x, followPI hc f x a b := by
        by_contra! none
        exact no ⟨n,a,by omega,ha,none⟩
      obtain ⟨b,m,e⟩ := next
      exact ⟨b,m,a,ha,e⟩
  obtain ⟨a,h⟩ := aux i₀.val (by omega)
  exact ⟨a,tracePO hc f x _ a h⟩
#print axioms stopIffPO

theorem dichotomyPO (x : Obs) : stopPO hc f x ↔ ¬ circuitPO hc f x :=
  (stopIffPO hc f x).trans (not_congr (circuitIffPO hc f x).symm)
#print axioms dichotomyPO

theorem stageLabelPO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) {n : ℕ} {a : Joint hc f x.le x.root}
    (s : stagePO hc f x n a) :
    labelPI c a = labelPI c (seed216 hc f x) ^ (4^n : ℕ) := by
  obtain ⟨u,m,e⟩ := s.2
  rw [← map_pow,e,map_mul,invisiblePI hc f x c h u m,mul_one]
#print axioms stageLabelPO

theorem differentPO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (u v : Fin 5) {a b : Joint hc f x.le x.root}
    (s : stagePO hc f x u.val a) (t : stagePO hc f x v.val b)
    (e : nearPO (kernelPO hc f x) a b) : u = v := by
  obtain ⟨w,m,eq⟩ := e
  apply injectPI (labelPI c (seed216 hc f x)) (killedPI _) h.2.2.2
  change labelPI c (seed216 hc f x) ^ (4^u.val : ℕ) =
    labelPI c (seed216 hc f x) ^ (4^v.val : ℕ)
  rw [← stageLabelPO hc f x c h s,← stageLabelPO hc f x c h t,eq,map_mul,
    invisiblePI hc f x c h w m,mul_one]
#print axioms differentPO

/-- If every phase is realized, a local loss forces a cross-window move.
The obstruction refers to the whole four-position window, not just a path. -/
theorem escapePO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (all : fullPO hc f x)
    (w : Fin 4 → Joint hc f x.le x.root) (m : ∀ k, w k ∈ actualPR hc f x)
    (i₀ : Fin 4) (e : w i₀ = seed216 hc f x) :
    ∃ (n : ℕ) (j₀ : Fin 4) (b : Joint hc f x.le x.root), n < 4 ∧
      walkPO hc f x n (w j₀) ∧ (∀ k, ¬ followPI hc f x (w j₀) (w k)) ∧
      b ∈ actualPR hc f x ∧ followPI hc f x (w j₀) b ∧
      ∀ k, ¬ nearPO (kernelPO hc f x) b (w k) := by
  have lost : ∃ (n : ℕ) (j₀ : Fin 4), n < 4 ∧ walkPO hc f x n (w j₀) ∧
      ∀ k, ¬ followPI hc f x (w j₀) (w k) := by
    by_contra no
    have aux (n : ℕ) (le : n ≤ 4) : ∃ k, walkPO hc f x n (w k) := by
      induction n with
      | zero => exact ⟨i₀,e⟩
      | succ n ih =>
        obtain ⟨j₀,t⟩ := ih (by omega)
        have move : ∃ k, followPI hc f x (w j₀) (w k) := by
          by_contra! none
          exact no ⟨n,j₀,by omega,t,none⟩
        obtain ⟨k,hk⟩ := move
        exact ⟨k,m k,w j₀,t,hk⟩
    obtain ⟨l,miss⟩ := holePI (fun k => labelPI c (w k))
      (labelPI c (seed216 hc f x)) (killedPI _) h.2.2.2
    obtain ⟨k,t⟩ := aux l.val (by omega)
    exact miss k (stageLabelPO hc f x c h (tracePO hc f x _ _ t))
  obtain ⟨n,j₀,lt,t,no⟩ := lost
  obtain ⟨b,hb⟩ := all ⟨n+1,by omega⟩
  have move := (stepPO hc f x (tracePO hc f x _ _ t) hb.1).mpr hb
  exact ⟨n,j₀,b,lt,t,no,hb.1,move,fun k near =>
    no k ((gluePO hc f x (reflPO _ (w j₀)) near).mp move)⟩
#print axioms escapePO

def windowPO (x : Obs) (w : Fin 4 → Joint hc f x.le x.root) : Prop :=
  incidentPI hc f x.le x.root (fun k => (w k).val)
#print axioms windowPO

theorem insidePO (x : Obs) {w : Fin 4 → Joint hc f x.le x.root}
    (h : windowPO hc f x w) (k : Fin 4) : w k ∈ actualPR hc f x :=
  soundPI hc f x.le x.root (fun j => (w j).val) h k
#print axioms insidePO

theorem windowCoverPO (x : Obs) (long : x.s+5 ≤ x.t) (a : Joint hc f x.le x.root)
    (m : a ∈ actualPR hc f x) :
    ∃ (w : Fin 4 → Joint hc f x.le x.root) (k : Fin 4), windowPO hc f x w ∧ w k = a := by
  obtain ⟨v,k,hv,eq⟩ := coverPI hc f x.le x.root long a.val m
  exact ⟨fun l => ⟨v l,Subgroup.subset_closure (soundPI hc f x.le x.root v hv l)⟩,
    k,hv,Subtype.ext eq⟩
#print axioms windowCoverPO

theorem crossPO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (long : x.s+5 ≤ x.t) (cycle : circuitPO hc f x) :
    ∃ (w v : Fin 4 → Joint hc f x.le x.root) (i₀ j₀ k : Fin 4) (n : ℕ),
      windowPO hc f x w ∧ windowPO hc f x v ∧ w i₀ = seed216 hc f x ∧
      n < 4 ∧ walkPO hc f x n (w j₀) ∧ followPI hc f x (w j₀) (v k) ∧
      ∀ l, ¬ nearPO (kernelPO hc f x) (v k) (w l) := by
  obtain ⟨w,i₀,hw,e⟩ := windowCoverPO hc f x long _ (seedPR hc f x)
  obtain ⟨n,j₀,b,lt,t,_,mb,g,out⟩ := escapePO hc f x c h
    ((circuitIffPO hc f x).mp cycle) w (insidePO hc f x hw) i₀ e
  obtain ⟨v,k,hv,rfl⟩ := windowCoverPO hc f x long b mb
  exact ⟨w,v,i₀,j₀,k,n,hw,hv,e,lt,t,g,out⟩
#print axioms crossPO

theorem oneWindowPO (e : i ≤ j) (r : Br i j) (len : j = i+5)
    (w v : Fin 4 → CategoryTheory.Aut (path159 hc f r e))
    (hw : incidentPI hc f e r w) (hv : incidentPI hc f e r v) : w = v := by
  subst j
  have uniq (u : Fin 4 → CategoryTheory.Aut (path159 hc f r e))
      (h : incidentPI hc f e r u) :
      u = foldPI hc f e r (.tip i) (.tip (i+1)) (.tip (i+2)) (.tip (i+3)) (.tip (i+4)) := by
    obtain ⟨a,b,c,d,p,q,s,t,l,rfl⟩ := h
    have hp := span158 p
    have hq := span158 q
    have hs := span158 s
    have ht := span158 t
    have hl := span158 l
    have ea : a = i+1 := by omega
    have eb : b = i+2 := by omega
    have ec : c = i+3 := by omega
    have ed : d = i+4 := by omega
    subst a
    subst b
    subst c
    subst d
    rw [tip201 p,tip201 q,tip201 s,tip201 t,tip201 l]
  exact (uniq w hw).trans (uniq v hv).symm
#print axioms oneWindowPO

theorem sixPO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (long : x.s+5 ≤ x.t) (cycle : circuitPO hc f x) :
    x.s+6 ≤ x.t := by
  by_contra small
  obtain ⟨w,v,_,_,k,_,hw,hv,_,_,_,_,out⟩ := crossPO hc f x c h long cycle
  have same := oneWindowPO hc f x.le x.root (by omega)
    (fun l => (w l).val) (fun l => (v l).val) hw hv
  have eq : w k = v k := Subtype.ext (congrFun same k)
  apply out k
  rw [eq]
  exact reflPO _ _
#print axioms sixPO

theorem shortSinglePO (e : i ≤ j) (r : Br i j) (len : j ≤ i+4)
    (a b : CategoryTheory.Aut (path159 hc f r e))
    (ha : a ∈ seeds199 hc f e r) (hb : b ∈ seeds199 hc f e r) : a = b := by
  have lo : i+4 ≤ j := by
    obtain ⟨s,t,u,p,q,v,w,_⟩ := ha
    have hp := span158 p
    have hq := span158 q
    have hv := span158 v
    have hw := span158 w
    omega
  have eq := Nat.le_antisymm len lo
  subst j
  exact (singlePR hc f e r a ha).trans (singlePR hc f e r b hb).symm
#print axioms shortSinglePO

theorem lengthPO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (cycle : circuitPO hc f x) : x.s+6 ≤ x.t := by
  by_cases long : x.s+5 ≤ x.t
  · exact sixPO hc f x c h long cycle
  obtain ⟨b,hb⟩ := (circuitIffPO hc f x).mp cycle 1
  have eq : b = seed216 hc f x := Subtype.ext
    (shortSinglePO hc f x.le x.root (by omega) b.val x.seed hb.1 x.actual)
  have bad := differentPO hc f x c h 1 0 hb (startPO hc f x)
    (by rw [eq]; exact reflPO _ _)
  exact ((by decide : (1 : Fin 5) ≠ 0) bad).elim
#print axioms lengthPO

theorem shortStopPO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (short : x.t ≤ x.s+5) : stopPO hc f x :=
  (dichotomyPO hc f x).mpr (fun cyc => by have l := lengthPO hc f x c h cyc; omega)
#print axioms shortStopPO

theorem primeAxisPO (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) :
    ∃ z ∈ actualPR hc f x, (d z).toAdd ≠ 0 ∧
      (∀ b ∈ actualPR hc f x, (d b).toAdd.natAbs ≤ (d z).toAdd.natAbs) ∧
      ∀ p : ℕ, p.Prime → 5 * (d z).toAdd.natAbs < p →
        focusF hc f x p (modH d p) ∧
        ∀ b ∈ actualPR hc f x, (modH d p).val (lastPR z b) ≠ 0 ∧
          ¬ memberPI hc f x p (lastPR z b) := by
  obtain ⟨z,hz,nz,upper,_⟩ := peakPI (baseH hc f x) d h.2.1 _ (finitePI hc f x)
    _ (seedPR hc f x) (nonzeroH hc f x d h)
  refine ⟨z,hz,nz,upper,?_⟩
  intro p hp big
  have hs := upper _ (seedPR hc f x)
  have fp := primesH hc f x d h p hp (by omega)
  refine ⟨fp,?_⟩
  intro b hb
  have le := upper b hb
  have eq : (d (lastPR z b)).toAdd = 3 * (d z).toAdd + 2 * (d b).toAdd := by
    rw [lastPR,map_mul,map_pow,map_pow,toAdd_mul,toAdd_pow,toAdd_pow,
      nsmul_eq_mul,nsmul_eq_mul]
    rfl
  have ne : (d (lastPR z b)).toAdd ≠ 0 := by omega
  have lt : (d (lastPR z b)).toAdd.natAbs < p := by omega
  have det : (modH d p).val (lastPR z b) ≠ 0 :=
    fun e => largeH ne lt ((zeroH d p _).mp e)
  refine ⟨det,?_⟩
  intro m
  obtain ⟨w,hw⟩ := solvePI hc f x p _ m
  exact det ((labelsF (baseH hc f x) (modH d p) fp.2.2.1 _ (w^p) hw.symm).trans
    (vanishC (modH d p) (w^p) ⟨w,rfl⟩))
#print axioms primeAxisPO

/-- A focused orbit cannot return to the same reading class in one to four moves. -/
theorem noEarlyPO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (n : ℕ) (pos : 0 < n) (lt : n < 5)
    (a : Joint hc f x.le x.root) (w : walkPO hc f x n a) :
    ¬ nearPO (kernelPO hc f x) a (seed216 hc f x) := by
  intro close
  have e := differentPO hc f x c h ⟨n,lt⟩ 0 (tracePO hc f x n a w) (startPO hc f x) close
  have z : n = 0 := congrArg Fin.val e
  omega
#print axioms noEarlyPO

def coverPO (x : Obs) : Prop :=
  (∀ a ∈ actualPR hc f x, ¬ memberPI hc f x 11 a →
    ∃ b ∈ actualPR hc f x, followPI hc f x a b) ∧
  (x.s+6 ≤ x.t → circuitPO hc f x →
    ∃ (n : ℕ) (a : Joint hc f x.le x.root), 0 < n ∧ n < 5 ∧
      walkPO hc f x n a ∧ nearPO (kernelPO hc f x) a (seed216 hc f x))
#print axioms coverPO

theorem excludePO (x : Obs) (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (d : coverPO hc f x) : False := by
  by_cases cycle : circuitPO hc f x
  · obtain ⟨n,a,pos,lt,w,e⟩ := d.2 (lengthPO hc f x c h cycle) cycle
    exact noEarlyPO hc f x c h n pos lt a w e
  obtain ⟨n,a,lt,w,no⟩ := (dichotomyPO hc f x).mpr cycle
  have s := tracePO hc f x n a w
  have nz : ¬ memberPI hc f x 11 a := by
    intro m
    have zero := invisiblePI hc f x c h a m
    have div := orderOf_dvd_iff_pow_eq_one.mpr ((stageLabelPO hc f x c h s).symm.trans zero)
    rw [periodPI (labelPI c (seed216 hc f x)) (killedPI _) h.2.2.2] at div
    have free : ∀ l : Fin 4, ¬ 11 ∣ (4:ℕ)^l.val := by decide
    exact free ⟨n,lt⟩ div
  obtain ⟨b,hb,t⟩ := d.1 _ s.1 nz
  exact no b hb t
#print axioms excludePO

def planPO : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p, requestH hc f x p →
    testPI hc f x p ∨ (p = 11 ∧ coverPO hc f x)
#print axioms planPO

theorem pentPO (d : planPO (i := i) (j := j) hc f) : pent188 hc f i j := by
  by_contra bad
  obtain ⟨x,p,c,h,t⟩ := chooseH hc f bad
  rcases d x h.1 p t with old|⟨rfl,new⟩
  · exact excludePI hc f x p c h old
  exact excludePO hc f x c h new
#print axioms pentPO

theorem stepPOglobal (d : planPO (i := i) (j := j) hc f) : step201 hc f i j :=
  (stepPI hc f).mp ((exactPI hc f).mpr (pentPO hc f d)).2
#print axioms stepPOglobal

theorem progressPO (d : planPO (i := i) (j := j) hc f) : progressPI hc f i j :=
  (stepPI hc f).mpr (stepPOglobal hc f d)
#print axioms progressPO

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allPO (d : planPO (i := i) (j := j) hc f)
    (F : Pseudofunctor (Index (K i)) E) :
    LocalAndEssential (restriction (J i) E) ∧
    LocalAndEssential (inverseRestriction (J i) E (supply (J i) E hc)) ∧
    ForwardSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison (J i) E hc).datum
      (completeComparison (J i) E hc).reverseInterchanger ∧
    (admissible F (J i) ↔ ∃ A : Extensions (J i) E, Nonempty (Bicategory.Equivalence
      ((generators (J i) (constructed (J i))).comp A.val) F)) ∧
    (∀ x y : Br i j, ∃! p, Route160 (move161 hc f h) x y p) ∧
    (∀ x y z : Br i j, route165 hc f h x y ≪≫ route165 hc f h y z = route165 hc f h x z) := by
  exact allPI hc f h r ((exactPI hc f).mpr (pentPO hc f d)) F
#print axioms allPO

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeOverlap
