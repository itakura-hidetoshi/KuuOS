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

/-- Encode the orbit on one actual pair of opposite darts. -/
theorem twoPD (t : A →* A) (p : ℕ) (free : ¬ p ∣ 2) (law : ∀ a, t (t a) = a) :
    cycleH t p := by
  let d₀ := incidentDart .north .s0
  have ne : pole214 (incidentDart .north .s0) ≠ incidentDart .north .s0 := by decide
  change pole214 d₀ ≠ d₀ at ne
  classical
  let v : A → Dart → Slot → A := fun a d _ =>
    if d = d₀ then a else if pole214 d = d₀ then t a else 1
  left
  refine ⟨v,?_,free,?_⟩
  · intro a b h
    simpa [v] using congrFun (congrFun h d₀) .s0
  intro a d s
  have e : pole214 (pole214 d) = d := dartTwice d
  by_cases h : d = d₀
  · subst d
    simp [v,ne,e]
  by_cases k : pole214 d = d₀
  · simp [v,h,k,law]
  simp [v,h,k,e]
#print axioms twoPD

/-- Encode the orbit without assuming that it has exact period five. -/
theorem fivePD (t : A →* A) (p : ℕ) (free : ¬ p ∣ 5)
    (law : ∀ a, t (t (t (t (t a)))) = a) : cycleH t p := by
  let v : A → Dart → Slot → A := fun a _ s => match s with
    | .s0 => a
    | .s1 => t a
    | .s2 => t (t a)
    | .s3 => t (t (t a))
    | .s4 => t (t (t (t a)))
  right
  refine ⟨v,?_,free,?_⟩
  · intro a b e
    exact congrFun (congrFun e (incidentDart .north .s0)) .s0
  intro a d s
  cases s <;> first | rfl | exact law a
#print axioms fivePD

theorem cyclesPD (t : A →* A) (p : ℕ) :
    cycleH t p ↔ ((¬ p ∣ 2) ∧ ∀ a, t (t a) = a) ∨
      ((¬ p ∣ 5) ∧ ∀ a, t (t (t (t (t a)))) = a) := by
  refine ⟨cycleLawH t p,?_⟩
  rintro (⟨free,law⟩|⟨free,law⟩)
  · exact twoPD t p free law
  exact fivePD t p free law
#print axioms cyclesPD

/-- Inversion is always available, but preserving the fibre is restrictive. -/
def inversePD (ab : ∀ a b : A, a*b = b*a) : A →* A where
  toFun a := a⁻¹
  map_one' := inv_one
  map_mul' a b := by rw [mul_inv_rev,ab b⁻¹ a⁻¹]
#print axioms inversePD

theorem stablePD (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a : A) :
    (∀ y, q y = q a → q (inversePD ab y) = q a) ↔ q a * q a = 1 := by
  constructor
  · intro h
    have e : q a⁻¹ = q a := h a rfl
    rw [map_inv] at e
    exact (congrArg (fun b => b * q a) e.symm).trans (inv_mul_cancel _)
  intro h y hy
  change q y⁻¹ = q a
  rw [map_inv,hy]
  calc
    (q a)⁻¹ = (q a)⁻¹ * (q a * q a) := by rw [h,mul_one]
    _ = q a := by rw [← mul_assoc,inv_mul_cancel,one_mul]
#print axioms stablePD

/-- An unrestricted equal-reading decomposition is equivalent to a root.
For the converse, repair the first factor by the kernel discrepancy. -/
theorem reversePD (r : D →* B) (z a : D) (n : ℕ) (h : r (a^(n+1)) = r z) :
    ∃ l : List D, l.length = n+1 ∧ (∀ y ∈ l, r y = r a) ∧ l.prod = z := by
  let x := z * (a^n)⁻¹
  have hx : r x = r a := by
    unfold x
    rw [map_mul,map_inv,← h,pow_succ',map_mul,mul_assoc,mul_inv_cancel,mul_one]
  refine ⟨x :: List.replicate n a,by simp,?_,?_⟩
  · intro y hy
    rcases List.mem_cons.mp hy with e | e
    · rw [e,hx]
    have eq : y = a := (List.mem_replicate.mp e).2
    rw [eq]
  rw [List.prod_cons,List.prod_replicate]
  unfold x
  rw [mul_assoc,inv_mul_cancel,mul_one]
#print axioms reversePD

/-- For a fixed candidate there is no gain in passing to a coprime power.
This uses only the cyclic subgroup of the reading, even for nonabelian B. -/
theorem saturationPD (r : D →* B) (z : D) (b : B) (p k m : ℕ)
    (e : b^p = (r z)^k) (co : Nat.Coprime p m) :
    (∃ w, r w = b^m) ↔ ∃ w, r w = b := by
  constructor
  · rintro ⟨w,h⟩
    refine ⟨(z^k) ^ Nat.gcdA p m * w ^ Nat.gcdB p m,?_⟩
    rw [map_mul,map_zpow,map_zpow,h,map_pow,← e]
    have a := Nat.gcd_eq_gcd_ab p m
    rw [co.gcd_eq_one,Nat.cast_one] at a
    rw [← zpow_natCast,← zpow_natCast,← zpow_mul,← zpow_mul,← zpow_add,← a,zpow_one]
  rintro ⟨w,h⟩
  exact ⟨w^m,by rw [map_pow,h]⟩
#print axioms saturationPD

/-- Allow a correction whose p-th power is invisible. No commuting
assumption on the target or choice of representative of the kernel. -/
def correctedPD (q : A →* B) (r : D →* B) (u : A) (p : ℕ) : Prop :=
  ∃ (c : A) (w : D), q (c^p) = 1 ∧ r w = q (u*c)
#print axioms correctedPD

theorem correctPD (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (r : D →* B)
    (u : A) (b : B) (p k : ℕ) (co : Nat.Coprime p k) (e : q (u^p) = b^k)
    (h : correctedPD q r u p) : packetD q r b p := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  obtain ⟨c,w,hc',hw⟩ := h
  exact ⟨k,1,u*c,w,co,Nat.coprime_one_right _,
    by rw [mul_pow,map_mul,hc',mul_one,e],hw.trans (pow_one _).symm⟩
#print axioms correctPD

/-- Only the selected fixed element needs correction. The correction need
not be fixed. Failure of every correction gives a local obstruction. -/
theorem orbitPDChoice (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (r : D →* B)
    (b : B) (p : ℕ) (hp : p.Prime) (t : A →* A) (cyc : cycleH t p)
    (stable : ∀ a, q a = b → q (t a) = b) (y : A) (root : q (y^p) = b) :
    ∃ (k : ℕ) (u : A), (k = 2 ∨ k = 5) ∧ ¬ p ∣ k ∧ t u = u ∧
      q (u^p) = b^k ∧ (correctedPD q r u p → packetD q r b p) := by
  obtain ⟨k,u,size,free,fix,e⟩ := normH ab q b p t cyc stable y root
  exact ⟨k,u,size,free,fix,e,correctPD ab q r u b p k (hp.coprime_iff_not_dvd.mpr free) e⟩
#print axioms orbitPDChoice

/-- Strictness at a prescribed candidate. The first coordinate may have
infinite order. The second is a nontrivial p-torsion displacement. -/
theorem strictPD (w : D) (c : A) (p : ℕ) (ne : c ≠ 1) (tors : c^p = 1) :
    ∃ r : D →* D × A, (w,c)^p = r (w^p) ∧ (¬ ∃ d, r d = (w,c)) ∧
      correctedPD (MonoidHom.id (D × A)) r (w,c) p := by
  let r : D →* D × A := {
    toFun := fun d => (d,1)
    map_one' := rfl
    map_mul' := fun a b => Prod.ext rfl (one_mul (1 : A)).symm }
  refine ⟨r,?_,?_,(1,c⁻¹),w,?_,?_⟩
  · apply Prod.ext
    · simp [r]
    · simp [r,tors]
  · rintro ⟨d,e⟩
    exact ne (congrArg Prod.snd e.symm)
  · apply Prod.ext
    · simp
    · simp [inv_pow,tors]
  · change (w,(1 : A)) = (w*1,c*c⁻¹)
    rw [mul_one,mul_inv_cancel]
#print axioms strictPD

end Transport

local notation "Joint" => joint199

abbrev orbitPD (x : Obs) (p : ℕ) :=
  packetD (ambientH hc f x) (baseH hc f x) (value209 hc f x) p
#print axioms orbitPD

theorem actualPD (x : Obs) (p : ℕ) (d : orbitPD hc f x p) : rootH hc f x p :=
  descendD (commH hc f x) (ambientH hc f x) (baseH hc f x) (seed216 hc f x) p d
#print axioms actualPD

/-- Exact at a prescribed ambient witness. The reverse direction only
diagnoses circularity. It does not supply an independent correction. -/
theorem correctedIffPD (x : Obs) (p k : ℕ) (co : Nat.Coprime p k)
    (u : CategoryTheory.Aut (path159 hc f x.root x.le))
    (e : ambientH hc f x (u^p) = value209 hc f x ^ k) :
    correctedPD (ambientH hc f x) (baseH hc f x) u p ↔ rootH hc f x p := by
  constructor
  · intro d
    exact actualPD hc f x p (correctPD (A := CategoryTheory.Aut (path159 hc f x.root x.le))
      (fun a b => commute180 (path180 hc f x.le x.root) b a)
      (ambientH hc f x) (baseH hc f x) u _ p k co e d)
  intro h
  obtain ⟨w,hw⟩ := (bezoutH (commH hc f x) (baseH hc f x) (seed216 hc f x) p k co).mpr h
  have hw' : ambientH hc f x (w.val^p) = value209 hc f x ^ k := hw
  have ab : ∀ a b : CategoryTheory.Aut (path159 hc f x.root x.le), a*b = b*a :=
    fun a b => commute180 (path180 hc f x.le x.root) b a
  refine ⟨u⁻¹*w.val,w,?_,?_⟩
  · have cm : Commute u⁻¹ w.val := ab _ _
    rw [cm.mul_pow,inv_pow,map_mul,map_inv,e,hw',inv_mul_cancel]
  rw [← mul_assoc,mul_inv_cancel,one_mul]
  rfl
#print axioms correctedIffPD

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

theorem factorIffPD (x : Obs) (p : ℕ) (pos : 0 < p) :
    factoredPD hc f x p ↔ rootH hc f x p := by
  refine ⟨primePD hc f x p,?_⟩
  cases p with
  | zero => exact (Nat.lt_irrefl _ pos).elim
  | succ n =>
    rintro ⟨a,h⟩
    obtain ⟨l,len,same,total⟩ := reversePD (baseH hc f x) (seed216 hc f x) a n h
    exact ⟨1,a,l,Nat.coprime_one_right _,len,same,total.trans (pow_one _).symm⟩
#print axioms factorIffPD

theorem actualPolePD (x : Obs) (p : ℕ) (free : ¬ p ∣ 2) :
    ∃ t : CategoryTheory.Aut (path159 hc f x.root x.le) →*
        CategoryTheory.Aut (path159 hc f x.root x.le),
      cycleH t p ∧ (∀ a, t a = a⁻¹) ∧
      ((∀ y, ambientH hc f x y = value209 hc f x →
        ambientH hc f x (t y) = value209 hc f x) ↔
        value209 hc f x * value209 hc f x = 1) := by
  let ab : ∀ a b : CategoryTheory.Aut (path159 hc f x.root x.le), a*b = b*a :=
    fun a b => commute180 (path180 hc f x.le x.root) b a
  exact ⟨inversePD ab,twoPD (inversePD ab) p free (fun a => inv_inv a),fun _ => rfl,
    stablePD ab (ambientH hc f x) x.seed⟩
#print axioms actualPolePD

theorem inversionRootPD (x : Obs) (p : ℕ) (hp : p.Prime) (free : ¬ p ∣ 2)
    (e : value209 hc f x * value209 hc f x = 1) : rootH hc f x p := by
  apply (bezoutH (commH hc f x) (baseH hc f x) (seed216 hc f x) p 2
    (hp.coprime_iff_not_dvd.mpr free)).mp
  refine ⟨1,?_⟩
  rw [one_pow,map_one,pow_two]
  exact e.symm
#print axioms inversionRootPD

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
