import KUOS.Architecture.DependentOriginationEtaPrimeNorm

/-! Orbit transport, prime-to-p descent and equal-reading factorizations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeDescent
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
open KUOS.Architecture.DependentOriginationEtaV180
open KUOS.Architecture.DependentOriginationEtaV186 (observeGroup186)
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV192
open KUOS.Architecture.DependentOriginationEtaV199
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


section Transport
variable {A B D : Type*} [Group A] [Group B] [Group D]

/-- A separating profile of homomorphisms. No global choice of phase. -/
def profileD (v : Dart → Slot → A →* B) (a : A) : Dart → Slot → B :=
  fun d s => v d s a
#print axioms profileD

def closedD (v : Dart → Slot → A →* B) (g : Dart → Dart) (l : Slot → Slot) : Prop :=
  ∀ a : A, ∃ b : A, ∀ d s, v d s b = v (g d) (l s) a
#print axioms closedD

def actionD (v : Dart → Slot → A →* B) (inj : Function.Injective (profileD v))
    (g : Dart → Dart) (l : Slot → Slot) (c : closedD v g l) : A →* A where
  toFun a := Classical.choose (c a)
  map_one' := by
    apply inj
    funext d s
    exact (Classical.choose_spec (c 1) d s).trans ((map_one (v (g d) (l s))).trans (map_one (v d s)).symm)
  map_mul' a b := by
    apply inj
    funext d s
    unfold profileD
    rw [Classical.choose_spec (c (a*b)),map_mul,map_mul,
      Classical.choose_spec (c a),Classical.choose_spec (c b)]
#print axioms actionD

theorem readD (v : Dart → Slot → A →* B) (inj : Function.Injective (profileD v))
    (g : Dart → Dart) (l : Slot → Slot) (c : closedD v g l) (a : A) (d : Dart) (s : Slot) :
    v d s (actionD v inj g l c a) = v (g d) (l s) a :=
  Classical.choose_spec (c a) d s
#print axioms readD

theorem uniqueD (v : Dart → Slot → A →* B) (inj : Function.Injective (profileD v))
    (g : Dart → Dart) (l : Slot → Slot) (c : closedD v g l) (t : A →* A)
    (e : ∀ a d s, v d s (t a) = v (g d) (l s) a) : t = actionD v inj g l c := by
  apply MonoidHom.ext
  intro a
  apply inj
  funext d s
  exact (e a d s).trans (readD v inj g l c a d s).symm
#print axioms uniqueD

theorem poleD (v : Dart → Slot → A →* A) (inj : Function.Injective (profileD v))
    (c : closedD v pole214 id) (p : ℕ) (free : ¬ p ∣ 2) :
    cycleH (actionD v inj pole214 id c) p :=
  Or.inl ⟨profileD v,inj,free,readD v inj pole214 id c⟩
#print axioms poleD

theorem turnD (v : Dart → Slot → A →* A) (inj : Function.Injective (profileD v))
    (c : closedD v id turn214) (p : ℕ) (free : ¬ p ∣ 5) :
    cycleH (actionD v inj id turn214 c) p :=
  Or.inr ⟨profileD v,inj,free,readD v inj id turn214 c⟩
#print axioms turnD

/-- Kernel invariance plus a single anchor suffices for the whole fibre. -/
theorem fiberD (q : A →* B) (t : A →* A) (a : A)
    (ker : ∀ x, q x = 1 → q (t x) = 1) (anchor : q (t a) = q a) :
    ∀ x, q x = q a → q (t x) = q a := by
  intro x hx
  have e := ker (x*a⁻¹) (by rw [map_mul,map_inv,hx,mul_inv_cancel])
  rw [map_mul,map_inv,map_mul,map_inv,anchor,mul_inv_eq_one] at e
  exact e
#print axioms fiberD

/-- The same fibre can be recovered from one coordinate moved by the permutation. -/
theorem coordinateD (v : Dart → Slot → A →* B) (inj : Function.Injective (profileD v))
    (g : Dart → Dart) (l : Slot → Slot) (c : closedD v g l)
    (d : Dart) (s : Slot) (a : A)
    (ker : ∀ x, v d s x = 1 → v (g d) (l s) x = 1)
    (anchor : v (g d) (l s) a = v d s a) :
    ∀ x, v d s x = v d s a → v d s (actionD v inj g l c x) = v d s a :=
  fiberD _ _ a (fun x h => (readD v inj g l c x d s).trans (ker x h))
    ((readD v inj g l c a d s).trans anchor)
#print axioms coordinateD

/-- Only one orbit value, and only a prime-to-p power of it, needs to descend. -/
def packetD (q : A →* B) (r : D →* B) (b : B) (p : ℕ) : Prop :=
  ∃ (k m : ℕ) (u : A) (w : D), Nat.Coprime p k ∧ Nat.Coprime p m ∧
    q (u^p) = b^k ∧ r w = q u ^ m
#print axioms packetD

theorem descendD (cd : ∀ a b : D, a*b = b*a) (q : A →* B) (r : D →* B)
    (z : D) (p : ℕ) (h : packetD q r (r z) p) : ∃ w, r (w^p) = r z := by
  obtain ⟨k,m,u,w,hk,hm,e,d⟩ := h
  apply (bezoutH cd r z p k hk).mp
  rw [← map_pow r z k]
  apply (bezoutH cd r (z^k) p m hm).mp
  refine ⟨w,?_⟩
  rw [map_pow,d,← pow_mul,Nat.mul_comm m p,pow_mul,← map_pow q u p,e,map_pow r z k]
#print axioms descendD

theorem fromLiftD (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (r : D →* B)
    (b : B) (p : ℕ) (hp : p.Prime) (h : liftH q r b p) : packetD q r b p := by
  obtain ⟨⟨y,hy⟩,t,cyc,stable,desc⟩ := h
  obtain ⟨k,u,_,free,fix,e⟩ := normH ab q b p t cyc stable y hy
  obtain ⟨w,hw⟩ := desc u fix
  exact ⟨k,1,u,w,hp.coprime_iff_not_dvd.mpr free,Nat.coprime_one_right _,e,
    hw.trans (pow_one _).symm⟩
#print axioms fromLiftD


/-- Equal readings suffice. The factors themselves need not coincide. -/
theorem productD (r : D →* B) (a : D) (l : List D)
    (same : ∀ x ∈ l, r x = r a) : r l.prod = (r a)^l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    rw [List.prod_cons,map_mul,same x (by simp),ih (fun y hy => same y (by simp [hy])),
      List.length_cons,pow_succ']
#print axioms productD

theorem factorsD (cd : ∀ a b : D, a*b = b*a) (r : D →* B) (z a : D)
    (p k : ℕ) (co : Nat.Coprime p k) (l : List D) (len : l.length = p)
    (same : ∀ x ∈ l, r x = r a) (total : l.prod = z^k) :
    ∃ w, r (w^p) = r z := by
  apply (bezoutH cd r z p k co).mp
  have e := productD r a l same
  rw [len,total,map_pow] at e
  exact ⟨a,(map_pow r a p).trans e.symm⟩
#print axioms factorsD

/-- A splitting involution modulo the kernel gives a square root. -/
theorem pairD (r : D →* B) (z a b : D) (split : a*b = z)
    (ker : r (a*b⁻¹) = 1) : r (a^2) = r z := by
  rw [map_mul,map_inv,mul_inv_eq_one] at ker
  rw [pow_two,← split,map_mul,map_mul,ker]
#print axioms pairD

theorem orbitBlockD (cd : ∀ a b : D, a*b = b*a) (q : A →* B) (r : D →* B)
    (z : D) (p : ℕ) (no : ¬ ∃ w, r (w^p) = r z) (k : ℕ) (hk : Nat.Coprime p k)
    (u : A) (hu : q (u^p) = (r z)^k) (m : ℕ) (hm : Nat.Coprime p m) :
    ∀ w, r w ≠ q u ^ m :=
  fun w e => no (descendD cd q r z p ⟨k,m,u,w,hk,hm,hu,e⟩)
#print axioms orbitBlockD

end Transport

local notation "Joint" => joint199

abbrev orbitPD (x : Obs) (p : ℕ) :=
  packetD (ambientH hc f x) (baseH hc f x) (value209 hc f x) p
#print axioms orbitPD

theorem actualPD (x : Obs) (p : ℕ) (d : orbitPD hc f x p) : rootH hc f x p :=
  descendD (commH hc f x) (ambientH hc f x) (baseH hc f x) (seed216 hc f x) p d
#print axioms actualPD

theorem oldPD (x : Obs) (p : ℕ) (hp : p.Prime) (d : symmetryH hc f x p) :
    orbitPD hc f x p :=
  fromLiftD (A := CategoryTheory.Aut (path159 hc f x.root x.le)) (fun a b => commute180 (path180 hc f x.le x.root) b a)
    (ambientH hc f x) (baseH hc f x) (value209 hc f x) p hp d
#print axioms oldPD

theorem squarePD (x : Obs) (a b : Joint hc f x.le x.root)
    (split : a*b = seed216 hc f x) (ker : baseH hc f x (a*b⁻¹) = 1) :
    rootH hc f x 2 :=
  ⟨a,pairD (baseH hc f x) _ a b split ker⟩
#print axioms squarePD

def factoredPD (x : Obs) (p : ℕ) : Prop :=
  ∃ (k : ℕ) (a : Joint hc f x.le x.root) (l : List (Joint hc f x.le x.root)),
    Nat.Coprime p k ∧ l.length = p ∧
    (∀ y ∈ l, baseH hc f x y = baseH hc f x a) ∧ l.prod = (seed216 hc f x)^k
#print axioms factoredPD

theorem primePD (x : Obs) (p : ℕ) (d : factoredPD hc f x p) : rootH hc f x p := by
  obtain ⟨k,a,l,co,len,same,total⟩ := d
  exact factorsD (commH hc f x) (baseH hc f x) (seed216 hc f x) a p k co l len same total
#print axioms primePD

theorem obstructionPD (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (p : ℕ), scan hc f x = x ∧ requestH hc f x p ∧
      ¬ orbitPD hc f x p ∧ ¬ factoredPD hc f x p := by
  obtain ⟨x,p,h,t,no,_⟩ := noGoH hc f bad
  exact ⟨x,p,h,t,fun d => no (actualPD hc f x p d),fun d => no (primePD hc f x p d)⟩
#print axioms obstructionPD

theorem emptyPD (ok : pent188 hc f i j) (x : Obs) (p : ℕ) : ¬ requestH hc f x p := by
  have e := (observe209 hc f).mp ok x
  rintro ⟨hp,⟨⟨_,k,_,h⟩,_⟩|⟨_,h,_⟩⟩
  · rw [e,one_pow,orderOf_one] at h
    exact hp.ne_one h.symm
  rw [e,orderOf_one] at h
  exact Nat.one_ne_zero h
#print axioms emptyPD

/-- The reverse implication uses empty requests and cannot produce a local action. -/
theorem exactPD : transferH (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  constructor
  · intro d
    exact (testH hc f).mp ((exactH hc f).mpr (sufficientH hc f d))
  intro ok x _ p t
  exact (emptyPD hc f ok x p t).elim
#print axioms exactPD

def planPD : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p, requestH hc f x p →
    orbitPD hc f x p ∨ factoredPD hc f x p
#print axioms planPD

theorem completePD (d : planPD (i := i) (j := j) hc f) : pent188 hc f i j := by
  by_contra bad
  obtain ⟨x,p,h,t,u,v⟩ := obstructionPD hc f bad
  exact (d x h p t).elim u v
#print axioms completePD

theorem absentPD (d : planPD (i := i) (j := j) hc f) : absentS (i := i) (j := j) hc f :=
  sufficientH hc f ((exactPD hc f).mpr (completePD hc f d))
#print axioms absentPD

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allPD (d : planPD (i := i) (j := j) hc f)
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
  exact allS hc f h r (absentPD hc f d) F
#print axioms allPD

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeDescent
