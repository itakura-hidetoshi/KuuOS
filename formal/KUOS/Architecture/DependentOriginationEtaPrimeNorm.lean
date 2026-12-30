import KUOS.Architecture.DependentOriginationEtaPrimeFocus

/-! PrimeNorm. Integer coordinates and descent of orbit products.
The infinite branch uses an actual seed of odd height. The ambient root,
stability and fixed point descent are separate inputs to the symmetry test.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeNorm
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

section Arithmetic
variable {A B : Type*} [Group A] [Group B]

/-- An infinite observed range has a split free coordinate. -/
theorem integerH [Group.FG A] (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (inf : ¬ Finite q.range) :
    ∃ d : A →* Multiplicative ℤ, (∀ y, q y = 1 → d y = 1) ∧ Function.Surjective d := by
  classical
  letI : CommGroup q.range :=
    { (inferInstance : Group q.range) with
      mul_comm := by
        intro a b
        obtain ⟨u,rfl⟩ := q.rangeRestrict_surjective a
        obtain ⟨v,rfl⟩ := q.rangeRestrict_surjective b
        rw [← map_mul,← map_mul,ab u v] }
  letI : Group.FG q.range := Group.fg_range q
  obtain ⟨I,J,_,_,p,hp,e,⟨r⟩⟩ := CommGroup.equiv_free_prod_prod_multiplicative_zmod q.range
  have hj : Nonempty J := by
    by_contra empty
    letI nz (i : I) : NeZero (p i ^ e i) := ⟨pow_ne_zero _ (hp i).ne_zero⟩
    apply inf
    apply Finite.of_injective (fun a : q.range => (r a).2)
    intro a b h
    apply r.injective
    exact Prod.ext (funext fun j => (empty ⟨j⟩).elim) h
  obtain ⟨j⟩ := hj
  let d : q.range →* Multiplicative ℤ :=
    { toFun := fun a => (r a).1 j
      map_one' := by rw [map_one]; rfl
      map_mul' := by intro a b; rw [map_mul]; rfl }
  refine ⟨d.comp q.rangeRestrict,?_,?_⟩
  · intro y h
    exact (congrArg d (show q.rangeRestrict y = 1 from Subtype.ext h)).trans (map_one d)
  intro z
  obtain ⟨y,hy⟩ := q.rangeRestrict_surjective (r.symm (fun _ => z,1))
  refine ⟨y,?_⟩
  change (r (q.rangeRestrict y)).1 j = z
  rw [hy,r.apply_symm_apply]
#print axioms integerH

def modH (d : A →* Multiplicative ℤ) (p : ℕ) : charsR A p :=
  ⟨fun a => ((d a).toAdd : ZMod p), by
    intro a b
    change ((d (a*b)).toAdd : ZMod p) = ((d a).toAdd : ZMod p) + ((d b).toAdd : ZMod p)
    rw [map_mul,toAdd_mul,Int.cast_add]⟩
#print axioms modH

theorem zeroH (d : A →* Multiplicative ℤ) (p : ℕ) (a : A) :
    (modH d p).val a = 0 ↔ (p : ℤ) ∣ (d a).toAdd :=
  ZMod.intCast_zmod_eq_zero_iff_dvd _ _
#print axioms zeroH

theorem largeH {m : ℤ} (ne : m ≠ 0) {p : ℕ} (lt : m.natAbs < p) :
    ¬ (p : ℤ) ∣ m := by
  intro h
  obtain ⟨k,hk⟩ := h
  have d : p ∣ m.natAbs := ⟨k.natAbs,by rw [hk,Int.natAbs_mul,Int.natAbs_natCast]⟩
  exact not_lt.mpr (Nat.le_of_dvd (Int.natAbs_pos.mpr ne) d) lt
#print axioms largeH

theorem heightsH (q : A →* B) (d : A →* Multiplicative ℤ)
    (kill : ∀ y, q y = 1 → d y = 1) (z : A) (ne : (d z).toAdd ≠ 0) :
    ∀ n : ℕ, 0 < n → (q z)^n ≠ 1 := by
  intro n pos h
  have eq := congrArg Multiplicative.toAdd (kill (z^n) ((map_pow q z n).trans h))
  rw [map_pow,toAdd_pow,toAdd_one,nsmul_eq_mul] at eq
  exact mul_ne_zero (Int.ofNat_ne_zero.mpr pos.ne') ne eq
#print axioms heightsH

theorem finiteH [Group.FG A] (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (p : ℕ) (big : 1 < p) (divide : ∀ y, ∃ w, q (w^p) = q y) : Finite q.range := by
  by_contra inf
  obtain ⟨d,kill,surj⟩ := integerH ab q inf
  obtain ⟨y,hy⟩ := surj (Multiplicative.ofAdd (1 : ℤ))
  obtain ⟨w,hw⟩ := divide y
  have eq := labelsF q (modH d p) (by
    intro a ha
    change ((d a).toAdd : ZMod p) = 0
    simp [kill a ha]) (w^p) y hw
  have h : (modH d p).val y = 0 :=
    eq.symm.trans (vanishC (modH d p) (w^p) ⟨w,rfl⟩)
  exact largeH (m := 1) one_ne_zero big (by
    have k := (zeroH d p y).mp h
    rwa [hy] at k)
#print axioms finiteH

/-- Being a pth power in the image is unaffected by a power prime to p.
No roots in the codomain are used here. -/
theorem bezoutH (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (z : A)
    (p k : ℕ) (co : Nat.Coprime p k) :
    (∃ y, q (y^p) = (q z)^k) ↔ ∃ y, q (y^p) = q z := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  have swap (u : A) (i : ℤ) : (u^i)^p = (u^p)^i := by
    rw [← zpow_natCast,← zpow_mul,mul_comm,zpow_mul,zpow_natCast]
  constructor
  · rintro ⟨y,h⟩
    refine ⟨z ^ Nat.gcdA p k * y ^ Nat.gcdB p k,?_⟩
    rw [mul_pow,swap,swap,map_mul,map_zpow,map_zpow,h,map_pow]
    have e := Nat.gcd_eq_gcd_ab p k
    rw [co.gcd_eq_one,Nat.cast_one] at e
    rw [← zpow_natCast,← zpow_natCast,← zpow_mul,← zpow_mul,← zpow_add,← e,zpow_one]
  rintro ⟨y,h⟩
  refine ⟨y^k,?_⟩
  rw [← pow_mul,mul_comm,pow_mul,map_pow,h]
#print axioms bezoutH

end Arithmetic

section Norm
variable {A B : Type*} [Group A] [Group B]

/-- An equivariant, point-separating C60 observation of the ambient lift.
The length chosen here must be prime to p. -/
def cycleH (t : A →* A) (p : ℕ) : Prop :=
  (∃ v : A → Dart → Slot → A, Function.Injective v ∧
      (¬ p ∣ 2) ∧ ∀ y d s, v (t y) d s = v y (pole214 d) s) ∨
    (∃ v : A → Dart → Slot → A, Function.Injective v ∧
      (¬ p ∣ 5) ∧ ∀ y d s, v (t y) d s = v y d (turn214 s))
#print axioms cycleH

theorem cycleLawH (t : A →* A) (p : ℕ) (cyc : cycleH t p) :
    ((¬ p ∣ 2) ∧ ∀ y, t (t y) = y) ∨
    ((¬ p ∣ 5) ∧ ∀ y, t (t (t (t (t y)))) = y) := by
  rcases cyc with ⟨v,inj,free,h⟩|⟨v,inj,free,h⟩
  · left
    refine ⟨free,?_⟩
    intro y
    apply inj
    funext d s
    have e : pole214 (pole214 d) = d := dartTwice d
    rw [h,h,e]
  right
  refine ⟨free,?_⟩
  intro y
  apply inj
  funext d s
  have e : ∀ a : Slot, turn214 (turn214 (turn214 (turn214 (turn214 a)))) = a := by decide
  rw [h,h,h,h,h,e]
#print axioms cycleLawH

/-- The root need only solve the equation modulo the observation kernel.
Stability is required on the fibre of the given value alone. -/
theorem normH (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (b : B)
    (p : ℕ) (t : A →* A) (cyc : cycleH t p)
    (stable : ∀ a, q a = b → q (t a) = b) (y : A) (root : q (y^p) = b) :
    ∃ (k : ℕ) (w : A), (k = 2 ∨ k = 5) ∧ ¬ p ∣ k ∧ t w = w ∧ q (w^p) = b^k := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  have step (a : A) (h : q (a^p) = b) : q ((t a)^p) = b := by
    rw [← map_pow]
    exact stable _ h
  have h1 := step y root
  rcases cycleLawH t p cyc with ⟨free,h⟩|⟨free,h⟩
  · refine ⟨2,y * t y,Or.inl rfl,free,?_,?_⟩
    · rw [map_mul,h,mul_comm]
    rw [mul_pow,map_mul,root,h1,pow_two]
  have h2 := step _ h1
  have h3 := step _ h2
  have h4 := step _ h3
  refine ⟨5,y * t y * t (t y) * t (t (t y)) * t (t (t (t y))),Or.inr rfl,free,?_,?_⟩
  · simp only [map_mul,h]
    ac_rfl
  simp only [mul_pow,map_mul,root,h1,h2,h3,h4]
  simp only [pow_succ,pow_zero,one_mul]
#print axioms normH

/-- A fixed ambient element is required to descend only after evaluation. -/
def liftH {D : Type*} [Group D] (q : A →* B) (r : D →* B) (b : B) (p : ℕ) : Prop :=
  (∃ y : A, q (y^p) = b) ∧
    ∃ t : A →* A, cycleH t p ∧ (∀ a, q a = b → q (t a) = b) ∧
      ∀ a, t a = a → ∃ w : D, r w = q a
#print axioms liftH

theorem descendH {D : Type*} [Group D] (ab : ∀ a b : A, a*b = b*a)
    (cd : ∀ a b : D, a*b = b*a) (q : A →* B) (r : D →* B) (z : D)
    (p : ℕ) (hp : p.Prime) (h : liftH q r (r z) p) : ∃ w : D, r (w^p) = r z := by
  obtain ⟨⟨y,hy⟩,t,cyc,stable,desc⟩ := h
  obtain ⟨k,a,_,free,fix,e⟩ := normH ab q (r z) p t cyc stable y hy
  obtain ⟨w,hw⟩ := desc a fix
  apply (bezoutH cd r z p k (hp.coprime_iff_not_dvd.mpr free)).mp
  exact ⟨w,by rw [map_pow,hw,← map_pow,e]⟩
#print axioms descendH

/-- Ambient divisibility and a five-cycle alone do not supply descent.
The map on integer exponents is doubling. -/
theorem gapH :
    ∃ (r : Multiplicative ℤ →* Multiplicative ℤ) (z : Multiplicative ℤ),
      (∃ y, y^2 = r z) ∧
      cycleH (MonoidHom.id (Multiplicative ℤ)) 2 ∧
      (∃ y, r (y^2) = (r z)^2) ∧
      (¬ ∃ y, r (y^2) = (r z)^5) := by
  let r : Multiplicative ℤ →* Multiplicative ℤ :=
    { toFun := fun a => a^2
      map_one' := one_pow _
      map_mul' := fun a b => mul_pow a b 2 }
  let z := Multiplicative.ofAdd (1 : ℤ)
  refine ⟨r,z,⟨z,rfl⟩,?_,⟨z,map_pow r z 2⟩,?_⟩
  · right
    refine ⟨fun a _ _ => a,?_,by decide,fun _ _ _ => rfl⟩
    intro a b e
    exact congrFun (congrFun e (incidentDart .north .s0)) .s0
  rintro ⟨y,h⟩
  change (y^2)^2 = (z^2)^5 at h
  have e := congrArg Multiplicative.toAdd h
  simp only [toAdd_pow,nsmul_eq_mul] at e
  change 2 * (2 * y.toAdd) = 5 * (2 * (1 : ℤ)) at e
  omega
#print axioms gapH

end Norm

local notation "Joint" => joint199
local notation "Seeds" => seeds199

theorem commH (x : Obs) (a b : Joint hc f x.le x.root) : a*b = b*a :=
  Subtype.ext (commute180 (path180 hc f x.le x.root) b.val a.val)
#print axioms commH

def baseH (x : Obs) := reader215 hc f x (base212 hc f x)
#print axioms baseH

def ambientH (x : Obs) :=
  observeGroup186 hc f x.le x.extensionObj x.pointObj x.root
#print axioms ambientH

abbrev finiteImageH (x : Obs) : Prop := Finite (baseH hc f x).range
#print axioms finiteImageH

/-- A choice of integer height is not canonical. It vanishes on the base
kernel and is odd at this particular seed. -/
def heightH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ) : Prop :=
  scan hc f x = x ∧ (∀ y, baseH hc f x y = 1 → d y = 1) ∧
    Function.Surjective d ∧ (modH d 2).val (seed216 hc f x) ≠ 0
#print axioms heightH

theorem infiniteH (x : Obs) (fixed : scan hc f x = x) (inf : ¬ finiteImageH hc f x) :
    ∃ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (m : g ∈ Seeds hc f x.le x.root) (d : Joint hc f x.le x.root →* Multiplicative ℤ),
      heightH hc f (reseedF hc f x g m) d := by
  letI := fg216 hc f x
  obtain ⟨d,kill,surj⟩ := integerH (commH hc f x) (baseH hc f x) inf
  obtain ⟨w,hw⟩ := surj (Multiplicative.ofAdd (1 : ℤ))
  have nz : (modH d 2).val w ≠ 0 := by
    change ((d w).toAdd : ZMod 2) ≠ 0
    simp [hw]
  by_contra no
  apply nz
  refine seedTestP (Seeds hc f x.le x.root) (modH d 2).val (modH d 2).property ?_ w
  intro g m
  by_contra ne
  let v := reseedF hc f x g m
  have hv : scan hc f v = v := (stopIff hc f v).mpr ((stopIff hc f x).mp fixed)
  exact no ⟨g,m,d,hv,kill,surj,ne⟩
#print axioms infiniteH

set_option maxHeartbeats 1400000

theorem focusH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) (p : ℕ) (hp : p.Prime)
    (nz : (modH d p).val (seed216 hc f x) ≠ 0) : focusF hc f x p (modH d p) := by
  refine ⟨h.1,hp,?_,nz⟩
  intro a ha
  change ((d a).toAdd : ZMod p) = 0
  simp [h.2.1 a ha]
#print axioms focusH

theorem binaryH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) : focusF hc f x 2 (modH d 2) :=
  focusH hc f x d h 2 Nat.prime_two h.2.2.2
#print axioms binaryH

theorem nonzeroH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) : (d (seed216 hc f x)).toAdd ≠ 0 := by
  intro zero
  exact h.2.2.2 ((zeroH d 2 _).mpr (by rw [zero]; exact dvd_zero _))
#print axioms nonzeroH

theorem primesH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) (p : ℕ) (hp : p.Prime)
    (lt : (d (seed216 hc f x)).toAdd.natAbs < p) : focusF hc f x p (modH d p) :=
  focusH hc f x d h p hp (fun e => largeH (nonzeroH hc f x d h) lt ((zeroH d p _).mp e))
#print axioms primesH

theorem orderH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) : orderOf (value209 hc f x) = 0 :=
  orderOf_eq_zero_iff'.mpr (heightsH (baseH hc f x) d h.2.1
    (seed216 hc f x) (nonzeroH hc f x d h))
#print axioms orderH

abbrev upstreamH (x : Obs) (a : points212 hc f x) : Prop :=
  orderOf (reader215 hc f x a (seed216 hc f x)) = 0
#print axioms upstreamH

theorem largeDivisorsH (m n : ℕ)
    (h : ∀ p : ℕ, p.Prime → m < p → p ∣ n) : n = 0 := by
  by_contra nz
  obtain ⟨p,lt,hp⟩ := Nat.exists_infinite_primes (m+n+1)
  have big : n < p := by omega
  exact not_lt.mpr (Nat.le_of_dvd (Nat.pos_of_ne_zero nz) (h p hp (by omega))) big
#print axioms largeDivisorsH

theorem propagateH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) (a : points212 hc f x)
    (path : reach213 hc f x a (base212 hc f x)) : upstreamH hc f x a :=
  largeDivisorsH (d (seed216 hc f x)).toAdd.natAbs
    (orderOf (reader215 hc f x a (seed216 hc f x)))
    (fun p hp gt => localF hc f x p (modH d p) (primesH hc f x d h p hp gt) a path)
#print axioms propagateH

theorem epiInfiniteH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d)
    (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] : Nat.card (CategoryTheory.Aut g) = 0 :=
  largeDivisorsH (d (seed216 hc f x)).toAdd.natAbs (Nat.card (CategoryTheory.Aut g))
    (fun p hp gt => epiBlockN hc f x p hp (modH d p) (seed216 hc f x)
      (primesH hc f x d h p hp gt).2.2.2 g s)
#print axioms epiInfiniteH

theorem axesH (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) :
    ∃ n : ℕ, ∀ p : ℕ, p.Prime → n < p →
      inaccessibleF hc f x p ∧ refinesF hc f x p (modH d p) := by
  refine ⟨(d (seed216 hc f x)).toAdd.natAbs,?_⟩
  intro p hp gt
  have t := primesH hc f x d h p hp gt
  exact ⟨missingF hc f x p _ t,axisF hc f x p _ t⟩
#print axioms axesH

/-- Finiteness of the image needs no uniform bound on the orders of
every observation. One surjective power on this image suffices. -/
abbrev divisionH (x : Obs) (n : ℕ) : Prop :=
  ∀ z, ∃ y, baseH hc f x (y^n) = baseH hc f x z
#print axioms divisionH

theorem finiteBaseH (x : Obs) (n : ℕ) (big : 1 < n)
    (h : divisionH hc f x n) : finiteImageH hc f x := by
  letI := fg216 hc f x
  exact finiteH (commH hc f x) (baseH hc f x) n big h
#print axioms finiteBaseH

theorem finiteValueH (x : Obs) (fin : finiteImageH hc f x) :
    IsOfFinOrder (value209 hc f x) := by
  let q := baseH hc f x
  letI : Finite q.range := fin
  let a := q.rangeRestrict (seed216 hc f x)
  obtain ⟨n,pos,e⟩ := isOfFinOrder_iff_pow_eq_one.mp (isOfFinOrder_of_finite a)
  exact isOfFinOrder_iff_pow_eq_one.mpr ⟨n,pos,congrArg (fun y : q.range => y.val) e⟩
#print axioms finiteValueH

/-- A finite image supplies a power at the same base of exact prime order.
In the other branch the prime can always be fixed to two. -/
def torsionH (x : Obs) (p : ℕ) : Prop :=
  finiteImageH hc f x ∧ ∃ k : ℕ, 0 < k ∧ orderOf (value209 hc f x ^ k) = p
#print axioms torsionH

theorem alternativesH (bad : ¬ pent188 hc f i j) :
    (∃ (y : Obs) (p : ℕ) (c : charsR (Joint hc f y.le y.root) p),
      focusF hc f y p c ∧ torsionH hc f y p) ∨
    (∃ (y : Obs) (a : Joint hc f y.le y.root →* Multiplicative ℤ),
      heightH hc f y a) := by
  obtain ⟨y,fix,ne⟩ := badFixed hc f bad
  by_cases fin : finiteImageH hc f y
  · left
    obtain ⟨g,m,p,c,foc⟩ := refocusF hc f y fix ne
    let v := reseedF hc f y g m
    have fv : finiteImageH hc f v := fin
    refine ⟨v,p,c,foc,fv,?_⟩
    rcases (pointF hc f v p c foc).2 with inf|k
    · obtain ⟨n,pos,eq⟩ := isOfFinOrder_iff_pow_eq_one.mp (finiteValueH hc f v fv)
      exact (inf n pos eq).elim
    exact k
  obtain ⟨g,m,a,ha⟩ := infiniteH hc f y fix fin
  exact Or.inr ⟨reseedF hc f y g m,a,ha⟩
#print axioms alternativesH

/-- Infinite readings require a square root test only, and only when
every epimorphic source has infinitely many automorphisms. -/
def requestH (x : Obs) (p : ℕ) : Prop :=
  p.Prime ∧ ((torsionH hc f x p ∧
    p ∣ Nat.card (CategoryTheory.Aut (𝟙 (prefix158 (source158 hc f) x.s x.t x.le)))) ∨
    (p = 2 ∧ orderOf (value209 hc f x) = 0 ∧
      ∀ (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
        prefix158 (source158 hc f) x.s x.t x.le)
        (s : g ⟶ 𝟙 _) [Epi s], Nat.card (CategoryTheory.Aut g) = 0))
#print axioms requestH

theorem chooseH (bad : ¬ pent188 hc f i j) :
    ∃ (y : Obs) (p : ℕ) (c : charsR (Joint hc f y.le y.root) p),
      focusF hc f y p c ∧ requestH hc f y p := by
  rcases alternativesH hc f bad with ⟨y,p,c,h,t⟩|⟨y,a,h⟩
  · exact ⟨y,p,c,h,h.2.1,Or.inl ⟨t,epiF hc f y p c h⟩⟩
  exact ⟨y,2,modH a 2,binaryH hc f y a h,Nat.prime_two,
    Or.inr ⟨rfl,orderH hc f y a h,fun g s _ => epiInfiniteH hc f y a h g s⟩⟩
#print axioms chooseH

abbrev rootH (x : Obs) (p : ℕ) : Prop :=
  ∃ w, baseH hc f x (w^p) = value209 hc f x
#print axioms rootH

theorem blockedH (y : Obs) (p : ℕ) (c : charsR (Joint hc f y.le y.root) p)
    (h : focusF hc f y p c) : ¬ rootH hc f y p := by
  rintro ⟨w,hw⟩
  exact noRootF hc f y p c h 1 (fun e => h.2.1.ne_one (Nat.eq_one_of_dvd_one e)) w (hw.trans (pow_one _).symm)
#print axioms blockedH

/-- An equivalent one-point test. The converse is vacuous once all
observations are trivial, so it supplies no independent root. -/
def rootsH : Prop :=
  ∀ y : Obs, scan hc f y = y → ∀ p, requestH hc f y p → rootH hc f y p
#print axioms rootsH

theorem testH : rootsH (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  constructor
  · intro roots
    by_contra bad
    obtain ⟨y,p,c,h,t⟩ := chooseH hc f bad
    exact blockedH hc f y p c h (roots y h.1 p t)
  intro ok y _ p _
  exact ⟨1,(congrArg (baseH hc f y) (one_pow p)).trans ((map_one _).trans ((observe209 hc f).mp ok y).symm)⟩
#print axioms testH

theorem exactH : rootsH (i := i) (j := j) hc f ↔ absentS (i := i) (j := j) hc f :=
  (testH hc f).trans ((pentF hc f).symm.trans (exactF hc f))
#print axioms exactH

/-- Ambient path automorphisms are evaluated at the actual base.
An ambient fixed point descends up to equality at this point only. -/
abbrev symmetryH (x : Obs) (p : ℕ) : Prop :=
  liftH (ambientH hc f x) (baseH hc f x) (value209 hc f x) p
#print axioms symmetryH

theorem localNormH (x : Obs) (p : ℕ) (hp : p.Prime)
    (h : symmetryH hc f x p) : rootH hc f x p :=
  descendH (A := CategoryTheory.Aut (path159 hc f x.root x.le))
    (fun a b => commute180 (path180 hc f x.le x.root) b a)
    (commH hc f x) (ambientH hc f x) (baseH hc f x) (seed216 hc f x) p hp h
#print axioms localNormH

theorem noGoH (bad : ¬ pent188 hc f i j) :
    ∃ (y : Obs) (p : ℕ), scan hc f y = y ∧ requestH hc f y p ∧
      ¬ rootH hc f y p ∧ ¬ symmetryH hc f y p := by
  obtain ⟨y,p,c,h,t⟩ := chooseH hc f bad
  have no := blockedH hc f y p c h
  exact ⟨y,p,h.1,t,no,fun u => no (localNormH hc f y p t.1 u)⟩
#print axioms noGoH

def transferH : Prop :=
  ∀ y : Obs, scan hc f y = y → ∀ p, requestH hc f y p → symmetryH hc f y p
#print axioms transferH

theorem sufficientH (d : transferH (i := i) (j := j) hc f) :
    absentS (i := i) (j := j) hc f :=
  (exactH hc f).mp (fun y h p t => localNormH hc f y p t.1 (d y h p t))
#print axioms sufficientH

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allH (d : transferH (i := i) (j := j) hc f)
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
  exact allS hc f h r (sufficientH hc f d) F
#print axioms allH

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeNorm
