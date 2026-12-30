import KUOS.Architecture.DependentOriginationEtaPrimeOverlap

/-! Weighted relations on actual pentagon generators at a fixed observation.
No quotient or global choice of generators. The word classification does not
assume a root or a separating character. The final global criterion is conditional.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeWeight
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

theorem passPW {H : Subgroup A} {a b : A} (h : nearPO H a b) :
    a ∈ H ↔ b ∈ H := by
  obtain ⟨u,m,e⟩ := h
  obtain ⟨v,n,r⟩ := symmPO (show nearPO H a b from ⟨u,m,e⟩)
  constructor
  · intro t
    rw [r]
    exact H.mul_mem t n
  intro t
  rw [e]
  exact H.mul_mem t m
#print axioms passPW

def weightPW (m : Fin 5 → ℕ) : ℕ :=
  1*m 0 + 4*m 1 + 16*m 2 + 64*m 3 + 256*m 4
#print axioms weightPW

def wordPW (v : Fin 5 → A) (m : Fin 5 → ℕ) : A :=
  v 0 ^ m 0 * v 1 ^ m 1 * v 2 ^ m 2 * v 3 ^ m 3 * v 4 ^ m 4
#print axioms wordPW

theorem collectPW (ab : ∀ a b : A, a*b = b*a) (H : Subgroup A)
    (a : A) (v : Fin 5 → A) (m : Fin 5 → ℕ)
    (s : ∀ k : Fin 5, nearPO H (a^(4^k.val : ℕ)) (v k)) :
    nearPO H (a ^ weightPW m) (wordPW v m) := by
  have r (k : Fin 5) := powerPO ab (s k) (m k)
  have h := combinePO ab (combinePO ab (combinePO ab (combinePO ab
    (r 0) (r 1)) (r 2)) (r 3)) (r 4)
  unfold weightPW wordPW
  rw [pow_add,pow_add,pow_add,pow_add,pow_mul,pow_mul,pow_mul,pow_mul,pow_mul]
  exact h
#print axioms collectPW

def bitsPW (a b c d e : Fin 2) (k : Fin 5) : ℕ :=
  if k = 0 then a.val else if k = 1 then b.val else if k = 2 then c.val
  else if k = 3 then d.val else e.val
#print axioms bitsPW

theorem masksPW : ∀ a b c d e : Fin 2,
    11 ∣ weightPW (bitsPW a b c d e) ↔
      (a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 ∧ e = 0) ∨
      (a = 1 ∧ b = 1 ∧ c = 1 ∧ d = 1 ∧ e = 1) := by decide
#print axioms masksPW

/-- Full product cancellation without individual divisibility. -/
theorem failurePW :
    ∃ a : Multiplicative (ZMod 11),
      a*a^4*a^16*a^64*a^256 = 1 ∧ ¬ ∃ w, w^11 = a := by
  obtain ⟨a,_,_,_,_,no⟩ := counterPR
  refine ⟨a,?_,no⟩
  rw [← pow_succ',← pow_add,← pow_add,← pow_add]
  change a^(11*31) = 1
  rw [pow_mul,killedPI,one_pow]
#print axioms failurePW

end Algebra

local notation "Joint" => joint199

theorem seedPW (x : Obs) : seed216 hc f x ∈ kernelPO hc f x ↔ rootH hc f x 11 := by
  constructor
  · exact solvePI hc f x 11 (seed216 hc f x)
  rintro ⟨w,hw⟩
  change baseH hc f x (seed216 hc f x) ∈ spanPR (baseH hc f x) (actualPR hc f x) 11
  change baseH hc f x (w^11) = baseH hc f x (seed216 hc f x) at hw
  rw [← hw]
  exact powerMemPO hc f x w
#print axioms seedPW

theorem powerPW (x : Obs) (n : ℕ) :
    (seed216 hc f x)^n ∈ kernelPO hc f x ↔ 11 ∣ n ∨ rootH hc f x 11 := by
  constructor
  · intro h
    by_cases d : 11 ∣ n
    · exact Or.inl d
    have co := (Nat.Prime.coprime_iff_not_dvd (by decide : Nat.Prime 11)).mpr d
    obtain ⟨u,e⟩ := solvePI hc f x 11 ((seed216 hc f x)^n) h
    exact Or.inr ((bezoutH (commH hc f x) (baseH hc f x) (seed216 hc f x) 11 n co).mp
      ⟨u,e.trans (map_pow _ _ _)⟩)
  rintro (⟨k,rfl⟩|h)
  · rw [pow_mul]
    exact Subgroup.pow_mem _ (powerMemPO hc f x _) _
  exact Subgroup.pow_mem _ ((seedPW hc f x).mpr h) _
#print axioms powerPW

theorem stagePW (x : Obs) (n : ℕ) (a : Joint hc f x.le x.root) (s : stagePO hc f x n a) :
    a ∈ kernelPO hc f x ↔ rootH hc f x 11 := by
  rw [← passPW s.2,powerPW]
  have co : Nat.Coprime 11 (4^n) := (show Nat.Coprime 11 4 by decide).pow_right n
  exact or_iff_right ((Nat.Prime.coprime_iff_not_dvd (by decide : Nat.Prime 11)).mp co)
#print axioms stagePW

theorem repeatPW (x : Obs) (h : rootH hc f x 11) (n : ℕ) :
    stagePO hc f x n (seed216 hc f x) := by
  have m := (seedPW hc f x).mpr h
  let a := seed216 hc f x
  exact ⟨seedPR hc f x,a⁻¹*a^(4^n : ℕ),
    Subgroup.mul_mem _ (Subgroup.inv_mem _ m) (Subgroup.pow_mem _ m _),
    by change a^(4^n : ℕ) = a * (a⁻¹*a^(4^n : ℕ)); rw [← mul_assoc,mul_inv_cancel,one_mul]⟩
#print axioms repeatPW

theorem stopPW (x : Obs) (h : stopPO hc f x) : ¬ rootH hc f x 11 :=
  fun r => (dichotomyPO hc f x).mp h ((circuitIffPO hc f x).mpr
    (fun n => ⟨_,repeatPW hc f x r n.val⟩))
#print axioms stopPW

def framePW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root) : Prop :=
  ∀ k : Fin 5, stagePO hc f x k.val (v k)
#print axioms framePW

theorem circuitPW (x : Obs) :
    circuitPO hc f x ↔ ∃ v, framePW hc f x v := by
  rw [circuitIffPO]
  constructor
  · intro h
    exact ⟨fun k => Classical.choose (h k),fun k => Classical.choose_spec (h k)⟩
  rintro ⟨v,s⟩ k
  exact ⟨v k,s k⟩
#print axioms circuitPW


theorem transferPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (m : Fin 5 → ℕ) :
    nearPO (kernelPO hc f x) ((seed216 hc f x)^weightPW m) (wordPW v m) :=
  collectPW (commH hc f x) _ _ v m (fun k => (s k).2)
#print axioms transferPW

theorem classifyPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (m : Fin 5 → ℕ) :
    wordPW v m ∈ kernelPO hc f x ↔ 11 ∣ weightPW m ∨ rootH hc f x 11 :=
  (passPW (transferPW hc f x v s m)).symm.trans (powerPW hc f x _)
#print axioms classifyPW

theorem correctionPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (m : Fin 5 → ℕ) :
    ∃ w, baseH hc f x ((seed216 hc f x)^weightPW m) =
      baseH hc f x (wordPW v m) * baseH hc f x (w^11) := by
  obtain ⟨u,h,e⟩ := transferPW hc f x v s m
  obtain ⟨w,r⟩ := solvePI hc f x 11 u h
  exact ⟨w,by rw [e,map_mul,r]⟩
#print axioms correctionPW

theorem balancedPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (m : Fin 5 → ℕ) (d : 11 ∣ weightPW m) :
    solublePR (baseH hc f x) 11 (wordPW v m) :=
  solvePI hc f x 11 _ ((classifyPW hc f x v s m).mpr (Or.inl d))
#print axioms balancedPW

theorem recoverPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (m : Fin 5 → ℕ) (d : ¬ 11 ∣ weightPW m)
    (e : baseH hc f x (wordPW v m) = 1) : rootH hc f x 11 := by
  obtain ⟨w,r⟩ := correctionPW hc f x v s m
  rw [e,one_mul,map_pow (baseH hc f x) (seed216 hc f x)] at r
  have co := (Nat.Prime.coprime_iff_not_dvd (by decide : Nat.Prime 11)).mpr d
  exact (bezoutH (commH hc f x) (baseH hc f x) (seed216 hc f x) 11 _ co).mp ⟨w,r.symm⟩
#print axioms recoverPW

theorem individualPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (m : Fin 5 → ℕ) (d : ¬ 11 ∣ weightPW m)
    (e : baseH hc f x (wordPW v m) = 1) (k : Fin 5) :
    solublePR (baseH hc f x) 11 (v k) :=
  solvePI hc f x 11 (v k) ((stagePW hc f x _ _ (s k)).mpr (recoverPW hc f x v s m d e))
#print axioms individualPW

theorem properPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (a b c d e : Fin 2)
    (pos : ¬ (a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 ∧ e = 0))
    (miss : ¬ (a = 1 ∧ b = 1 ∧ c = 1 ∧ d = 1 ∧ e = 1)) :
    wordPW v (bitsPW a b c d e) ∈ kernelPO hc f x ↔ rootH hc f x 11 := by
  rw [classifyPW hc f x v s,masksPW]
  exact or_iff_right (fun t => t.elim pos miss)
#print axioms properPW

theorem obstructionPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (m : Fin 5 → ℕ) :
    wordPW v m ∈ kernelPO hc f x ↔ 11 ∣ weightPW m :=
  (classifyPW hc f x v s m).trans (or_iff_left (blockedH hc f x 11 c h))
#print axioms obstructionPW

theorem windowPW (x : Obs) (v : Fin 5 → Joint hc f x.le x.root)
  (s : framePW hc f x v)
    (c : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 c) (w : Fin 4 → Joint hc f x.le x.root) :
    ∃ k : Fin 5, ∀ l, ¬ nearPO (kernelPO hc f x) (v k) (w l) := by
  by_contra no
  have all : ∀ k, ∃ l, nearPO (kernelPO hc f x) (v k) (w l) := by
    intro k
    by_contra bad
    exact no ⟨k,fun l t => bad ⟨l,t⟩⟩
  let g : Fin 5 → Fin 4 := fun k => Classical.choose (all k)
  have hg (k) : nearPO (kernelPO hc f x) (v k) (w (g k)) := Classical.choose_spec (all k)
  have inj : Function.Injective g := by
    intro i₀ j₀ eq
    have z := hg i₀
    rw [eq] at z
    exact differentPO hc f x c h i₀ j₀ (s i₀) (s j₀) (transPO z (symmPO (hg j₀)))
  have bound := Fintype.card_le_of_injective g inj
  simp only [Fintype.card_fin] at bound
  omega
#print axioms windowPW



def relationPW (x : Obs) : Prop :=
  ∃ (v : Fin 5 → Joint hc f x.le x.root) (m : Fin 5 → ℕ),
    framePW hc f x v ∧ ¬ 11 ∣ weightPW m ∧ baseH hc f x (wordPW v m) = 1
#print axioms relationPW

theorem rootPW (x : Obs) (r : relationPW hc f x) : rootH hc f x 11 := by
  obtain ⟨v,m,s,d,e⟩ := r
  exact recoverPW hc f x v s m d e
#print axioms rootPW

def planPW : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p, requestH hc f x p →
    testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x))
#print axioms planPW

theorem pentPW (d : planPW (i := i) (j := j) hc f) : pent188 hc f i j := by
  by_contra bad
  obtain ⟨x,p,c,h,t⟩ := chooseH hc f bad
  rcases d x h.1 p t with old|⟨rfl,new⟩
  · exact excludePI hc f x p c h old
  rcases new with cov|rel
  · exact excludePO hc f x c h cov
  exact blockedH hc f x 11 c h (rootPW hc f x rel)
#print axioms pentPW

theorem rootsPW (d : planPW (i := i) (j := j) hc f) : rootsH (i := i) (j := j) hc f :=
  (testH hc f).mpr (pentPW hc f d)
#print axioms rootsPW

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allPW (d : planPW (i := i) (j := j) hc f)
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
  exact allPI hc f h r ((exactPI hc f).mpr (pentPW hc f d)) F
#print axioms allPW

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeWeight
