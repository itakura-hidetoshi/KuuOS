import KUOS.Architecture.DependentOriginationEtaPrimeDescent

/-! Five successive readings and two endpoint residuals.
The recurrence is tested on actual readings.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeRelay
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


section Relay
variable {A B : Type*} [Group A] [Group B]

def firstPR (a b : A) := a^2 * b^5
#print axioms firstPR

def lastPR (a b : A) := a^3 * b^2
#print axioms lastPR

def alternatePR (a b : A) := a^2 * b^2
#print axioms alternatePR

/-- The two residuals at the end of the recurrence a,b,ab,b(ab),(ab)(b(ab)).
The alternate comparison returns to the third reading instead of the second. -/
theorem readingsPR (ab : ∀ a b : A, a*b = b*a) (a b : A) :
    let c := a*b
    let d := b*c
    let e := c*d
    d*e = a * firstPR a b ∧ e*a = b * lastPR a b ∧ e*a = c * alternatePR a b := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  dsimp only [firstPR,lastPR,alternatePR]
  simp only [pow_succ,pow_zero,one_mul]
  exact ⟨by ac_rfl,by ac_rfl,by ac_rfl⟩
#print axioms readingsPR

theorem determinantsPR (ab : ∀ a b : A, a*b = b*a) (a b : A) :
    lastPR a b ^ 5 = a^11 * firstPR a b ^ 2 ∧
    alternatePR a b ^ 5 = a^6 * firstPR a b ^ 2 := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  constructor
  · unfold lastPR firstPR
    rw [mul_pow,mul_pow,← pow_mul,← pow_mul,← pow_mul,← pow_mul,← mul_assoc,← pow_add]
  · unfold alternatePR firstPR
    rw [mul_pow,mul_pow,← pow_mul,← pow_mul,← pow_mul,← pow_mul,← mul_assoc,← pow_add]
#print axioms determinantsPR

/-- Combine two smaller witnesses before applying any coprimality test. -/
theorem assemblePR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (a s t u v : A) (p k : ℕ) (e : t^5 = a^k * s^2)
    (hu : q (u^p) = q s) (hv : q (v^p) = q t) :
    q ((v^5 * (u^2)⁻¹)^p) = q (a^k) := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  have swap (w : A) (n : ℕ) : (w^n)^p = (w^p)^n := by
    rw [← pow_mul,Nat.mul_comm n p,pow_mul]
  rw [mul_pow,inv_pow,swap,swap,map_mul,map_inv,map_pow q (v^p),map_pow q (u^p),
    hu,hv,← map_pow q t,← map_pow q s,e,map_mul,mul_assoc,mul_inv_cancel,mul_one]
#print axioms assemblePR

def solublePR (q : A →* B) (p : ℕ) (a : A) : Prop := ∃ w, q (w^p) = q a
#print axioms solublePR

theorem reducePR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (a s t : A) (p k : ℕ) (co : Nat.Coprime p k) (e : t^5 = a^k * s^2)
    (hs : solublePR q p s) (ht : solublePR q p t) : solublePR q p a := by
  obtain ⟨u,hu⟩ := hs
  obtain ⟨v,hv⟩ := ht
  exact (bezoutH ab q a p k co).mp
    ⟨_,(assemblePR ab q a s t u v p k e hu hv).trans (map_pow q a k)⟩
#print axioms reducePR

theorem unitPR (q : A →* B) (p : ℕ) (a : A) (e : q a = 1) : solublePR q p a :=
  ⟨1,by rw [one_pow,map_one,e]⟩
#print axioms unitPR

theorem transportPR (q : A →* B) (p : ℕ) (a b : A) (e : q a = q b) :
    solublePR q p a ↔ solublePR q p b := by
  unfold solublePR
  rw [e]
#print axioms transportPR

theorem elevenPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a b : A)
    (s : q (firstPR a b) = 1) (t : q (lastPR a b) = 1) : q a ^ 11 = 1 := by
  have h := congrArg q (determinantsPR ab a b).1
  rw [map_pow,map_mul,map_pow,map_pow,s,t,one_pow,one_pow,mul_one] at h
  exact h.symm
#print axioms elevenPR

theorem squarePR (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a b : A)
    (s : q (firstPR a b) = 1) (t : q (lastPR a b) = 1) : q ((a^6)^2) = q a := by
  rw [← pow_mul,map_pow,show (6:ℕ)*2 = 11+1 from rfl,pow_succ,elevenPR ab q a b s t,one_mul]
#print axioms squarePR

theorem collapsePR (q : A →* B) (a b : A)
    (t : q (lastPR a b) = 1) (u : q (alternatePR a b) = 1) : q a = 1 := by
  have e : lastPR a b = a * alternatePR a b := by
    unfold lastPR alternatePR
    rw [show (3:ℕ) = 2+1 from rfl,pow_succ',mul_assoc]
  rw [e,map_mul,u,mul_one] at t
  exact t
#print axioms collapsePR

/-- All five readings close on the fourth-power orbit of an element of order eleven. -/
theorem modelPR (a : A) (h : a^11 = 1) :
    firstPR a (a^4) = 1 ∧ lastPR a (a^4) = 1 := by
  unfold firstPR lastPR
  rw [← pow_mul,← pow_mul,← pow_add,← pow_add]
  exact ⟨show a^(11*2) = 1 by rw [pow_mul,h,one_pow],h⟩
#print axioms modelPR

theorem exceptionPR (a : A) (h : orderOf a = 11) :
    firstPR a (a^4) = 1 ∧ lastPR a (a^4) = 1 ∧ alternatePR a (a^4) ≠ 1 ∧
    ∀ n : ℕ, (a^n)^11 ≠ a := by
  have e : a^11 = 1 := by rw [← h,pow_orderOf_eq_one]
  have ne : a ≠ 1 := by
    intro ha
    rw [ha,orderOf_one] at h
    exact (by decide : (1:ℕ) ≠ 11) h
  obtain ⟨s,t⟩ := modelPR a e
  refine ⟨s,t,fun u => ne (collapsePR (MonoidHom.id A) a (a^4) t u),?_⟩
  intro n eq
  rw [← pow_mul,Nat.mul_comm n 11,pow_mul,e,one_pow] at eq
  exact ne eq.symm
#print axioms exceptionPR

def fourthPR (ab : ∀ a b : A, a*b = b*a) : A →* A where
  toFun a := a^4
  map_one' := one_pow _
  map_mul' a b := (show Commute a b from ab a b).mul_pow 4
#print axioms fourthPR

theorem turnPR (ab : ∀ a b : A, a*b = b*a) (a : A) (h : a^11 = 1) :
    let t := fourthPR ab
    t (t (t (t (t a)))) = a := by
  change ((((a^4)^4)^4)^4)^4 = a
  rw [← pow_mul,← pow_mul,← pow_mul,← pow_mul]
  change a^(11*93+1) = a
  rw [pow_succ,pow_mul,h,one_pow,one_mul]
#print axioms turnPR

theorem movedPR (a : A) (h : a^11 = 1) (ne : a ≠ 1) : a^4 ≠ a := by
  intro e
  have r : a^3 = 1 := mul_right_cancel ((show a^3*a = a from (pow_succ a 3).symm.trans e).trans (one_mul a).symm)
  have b : a^(11+1) = a := by rw [pow_succ,h,one_mul]
  change a^(3*4) = a at b
  rw [pow_mul,r,one_pow] at b
  exact ne b.symm
#print axioms movedPR

theorem preservedPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a : A)
    (h : q a ^ 11 = 1) :
    (∀ y, q y = q a → q (fourthPR ab y) = q a) ↔ q a = 1 := by
  constructor
  · intro keep
    by_contra ne
    exact movedPR _ h ne ((map_pow q a 4).symm.trans (keep a rfl))
  intro e y hy
  change q (y^4) = q a
  rw [map_pow,hy,e,one_pow]
#print axioms preservedPR

/-- The direction with determinant 6 is needed only at the exceptional prime. -/
def selectPR (p : ℕ) (a b : A) := if p = 11 then alternatePR a b else lastPR a b
#print axioms selectPR

theorem stepPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (a b : A) (p : ℕ) (hp : p.Prime)
    (s : solublePR q p (firstPR a b)) (t : solublePR q p (selectPR p a b)) :
    solublePR q p a := by
  by_cases eq : p = 11
  · subst p
    rw [selectPR,if_pos rfl] at t
    exact reducePR ab q a _ _ 11 6 (by decide) (determinantsPR ab a b).2 s t
  rw [selectPR,if_neg eq] at t
  have co : Nat.Coprime p 11 := (Nat.coprime_primes hp (by decide : Nat.Prime 11)).mpr eq
  exact reducePR ab q a _ _ p 11 co (determinantsPR ab a b).1 s t
#print axioms stepPR

/-- Only observations are compared. A residual may have several realizations. -/
def lowerPR (q : A →* B) (S : Set A) (rank : A → ℕ) (a r : A) : Prop :=
  q r = 1 ∨ ∃ y ∈ S, rank y < rank a ∧ q r = q y
#print axioms lowerPR

def schemePR (q : A →* B) (S : Set A) (rank : A → ℕ) (p : ℕ) : Prop :=
  ∀ a ∈ S, q a ≠ 1 → ∃ b ∈ S,
    lowerPR q S rank a (firstPR a b) ∧ lowerPR q S rank a (selectPR p a b)
#print axioms schemePR

theorem descentPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (S : Set A) (rank : A → ℕ) (p : ℕ) (hp : p.Prime)
    (d : schemePR q S rank p) : ∀ a ∈ S, solublePR q p a := by
  have aux (n : ℕ) : ∀ a ∈ S, rank a < n → solublePR q p a := by
    induction n with
    | zero => exact fun _ _ h => (Nat.not_lt_zero _ h).elim
    | succ n ih =>
      intro a ha lt
      by_cases h : q a = 1
      · exact unitPR q p a h
      obtain ⟨b,_,s,t⟩ := d a ha h
      have solve (r : A) (l : lowerPR q S rank a r) : solublePR q p r := by
        rcases l with e|⟨y,hy,small,e⟩
        · exact unitPR q p r e
        exact (transportPR q p r y e).mpr (ih y hy (by omega))
      exact stepPR ab q a b p hp (solve _ s) (solve _ t)
  exact fun a ha => aux (rank a+1) a ha (Nat.lt_succ_self _)
#print axioms descentPR

theorem residuePR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (a : A) (p : ℕ) (hp : p.Prime) (no : ¬ solublePR q p a) (b : A) :
    ¬ solublePR q p (firstPR a b) ∨ ¬ solublePR q p (selectPR p a b) := by
  by_cases h : solublePR q p (firstPR a b)
  · exact Or.inr (fun t => no (stepPR ab q a b p hp h t))
  exact Or.inl h
#print axioms residuePR

/-- A finite countermodel to cancelling the determinant 11. -/
theorem counterPR :
    ∃ a b : Multiplicative (ZMod 11), firstPR a b = 1 ∧ lastPR a b = 1 ∧
      alternatePR a b ≠ 1 ∧ ¬ ∃ w, w^11 = a := by
  let a := Multiplicative.ofAdd (1 : ZMod 11)
  have ne : a ≠ 1 := by
    intro h
    exact (by decide : (1 : ZMod 11) ≠ 0) (congrArg Multiplicative.toAdd h)
  have kill (w : Multiplicative (ZMod 11)) : w^11 = 1 := by
    apply Multiplicative.toAdd.injective
    change (w^11).toAdd = (0 : ZMod 11)
    rw [toAdd_pow,nsmul_eq_mul,show ((11 : ℕ) : ZMod 11) = 0 from by decide,zero_mul]
  obtain ⟨s,t⟩ := modelPR a (kill a)
  refine ⟨a,a^4,s,t,fun u => ne (collapsePR (MonoidHom.id _) a (a^4) t u),?_⟩
  rintro ⟨w,h⟩
  exact ne (h.symm.trans (kill w))
#print axioms counterPR

/-- The rank test by itself forces torsion. In particular it cannot
generate an infinite-order square root by descending to unit leaves. -/
def degreePR (p : ℕ) : ℕ := if p = 11 then 6 else 11
#print axioms degreePR

theorem degreePosPR (p : ℕ) : 0 < degreePR p := by
  unfold degreePR
  split <;> decide
#print axioms degreePosPR

theorem determinantPR (ab : ∀ a b : A, a*b = b*a) (a b : A) (p : ℕ) :
    selectPR p a b ^ 5 = a ^ degreePR p * firstPR a b ^ 2 := by
  unfold selectPR degreePR
  split
  · exact (determinantsPR ab a b).2
  exact (determinantsPR ab a b).1
#print axioms determinantPR

theorem growthPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (a b : A) (p n : ℕ) (s : q (firstPR a b)^n = 1) (t : q (selectPR p a b)^n = 1) :
    q a ^ (degreePR p * n) = 1 := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  have e : (selectPR p a b ^ n)^5 = a^(degreePR p * n) * (firstPR a b ^ n)^2 := by
    rw [← pow_mul,Nat.mul_comm n 5,pow_mul,determinantPR ab,mul_pow,← pow_mul,
      ← pow_mul,← pow_mul,Nat.mul_comm 2 n]
  have h := congrArg q e
  rw [map_pow,map_pow,map_mul,map_pow,map_pow,map_pow,t,s,one_pow,one_pow,mul_one] at h
  exact h.symm
#print axioms growthPR

theorem exponentPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (S : Set A) (rank : A → ℕ) (p : ℕ) (d : schemePR q S rank p) (n : ℕ) :
    ∀ a ∈ S, rank a < n → q a ^ (degreePR p ^ n) = 1 := by
  induction n with
  | zero => exact fun _ _ h => (Nat.not_lt_zero _ h).elim
  | succ n ih =>
    intro a ha lt
    by_cases h : q a = 1
    · rw [h,one_pow]
    obtain ⟨b,_,s,t⟩ := d a ha h
    have solve (r : A) (l : lowerPR q S rank a r) : q r ^ (degreePR p ^ n) = 1 := by
      rcases l with e|⟨y,hy,small,e⟩
      · rw [e,one_pow]
      rw [e]
      exact ih y hy (by omega)
    rw [pow_succ' (degreePR p) n]
    exact growthPR ab q a b p _ (solve _ s) (solve _ t)
#print axioms exponentPR

/-- The observed p-powers of a specified generating set. -/
def spanPR (q : A →* B) (S : Set A) (p : ℕ) : Subgroup B :=
  Subgroup.closure ((fun a => q (a^p)) '' S)
#print axioms spanPR

def poweredPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (p : ℕ) : A →* B where
  toFun a := q (a^p)
  map_one' := by rw [one_pow,map_one]
  map_mul' a b := by rw [(show Commute a b from ab a b).mul_pow,map_mul]
#print axioms poweredPR

theorem spanRootPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (S : Set A) (p : ℕ) (b : B) (h : b ∈ spanPR q S p) :
    ∃ w, q (w^p) = b := by
  have sub : spanPR q S p ≤ (poweredPR ab q p).range := by
    rw [spanPR,Subgroup.closure_le]
    rintro _ ⟨a,_,rfl⟩
    exact ⟨a,rfl⟩
  exact sub h
#print axioms spanRootPR

theorem spanPowerPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B)
    (S : Set A) (p : ℕ) (a : A) (h : a ∈ Subgroup.closure S) :
    q (a^p) ∈ spanPR q S p := by
  have sub : Subgroup.closure S ≤ (spanPR q S p).comap (poweredPR ab q p) := by
    rw [Subgroup.closure_le]
    intro x hx
    change q (x^p) ∈ Subgroup.closure ((fun y => q (y^p)) '' S)
    exact Subgroup.subset_closure ⟨x,hx,rfl⟩
  exact sub h
#print axioms spanPowerPR

/-- Closing both returns determines the second reading. -/
theorem nextPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a b : A)
    (s : q (firstPR a b) = 1) (t : q (lastPR a b) = 1) : q b = q a ^ 4 := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  have e : (lastPR a b)^2 * b = a^4 * firstPR a b := by
    unfold lastPR firstPR
    rw [mul_pow,← pow_mul,← pow_mul,mul_assoc,← pow_succ,← mul_assoc,← pow_add]
  have h := congrArg q e
  rw [map_mul,map_pow,t,one_pow,one_mul,map_mul,map_pow,s,mul_one] at h
  exact h
#print axioms nextPR

theorem distinctPR (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a b : A)
    (s : q (firstPR a b) = 1) (t : q (lastPR a b) = 1) (ne : q a ≠ 1) :
    q b ≠ q a :=
  fun e => movedPR _ (elevenPR ab q a b s t) ne ((nextPR ab q a b s t).symm.trans e)
#print axioms distinctPR

end Relay

local notation "Joint" => joint199

def actualPR (x : Obs) : Set (Joint hc f x.le x.root) :=
  {a | a.val ∈ seeds199 hc f x.le x.root}
#print axioms actualPR

theorem seedPR (x : Obs) : seed216 hc f x ∈ actualPR hc f x := x.actual
#print axioms seedPR

/-- Each allowed vertex is an actual four-block pentagon at the same root. -/
theorem vertexPR (x : Obs) (a : Joint hc f x.le x.root) (ha : a ∈ actualPR hc f x) :
    ∃ (s t u : ℕ) (l : Br x.s s) (m : Br s t) (n : Br t u) (o : Br u x.t),
      based199 hc f x.le x.root l m n o = a.val := ha
#print axioms vertexPR

def localPR (x : Obs) (p : ℕ) : Prop :=
  ∃ rank, schemePR (baseH hc f x) (actualPR hc f x) rank p
#print axioms localPR

theorem obtainPR (x : Obs) (p : ℕ) (hp : p.Prime) (d : localPR hc f x p) :
    rootH hc f x p := by
  obtain ⟨rank,h⟩ := d
  exact descentPR (commH hc f x) (baseH hc f x) _ rank p hp h _ (seedPR hc f x)
#print axioms obtainPR

theorem noInfinitePR (x : Obs) (p : ℕ) (inf : orderOf (value209 hc f x) = 0) :
    ¬ localPR hc f x p := by
  rintro ⟨rank,d⟩
  let n := rank (seed216 hc f x) + 1
  have e : value209 hc f x ^ (degreePR p ^ n) = 1 :=
    exponentPR (commH hc f x) (baseH hc f x) _ rank p d n _ (seedPR hc f x)
      (Nat.lt_succ_self _)
  have div := orderOf_dvd_iff_pow_eq_one.mpr e
  rw [inf,zero_dvd_iff] at div
  exact (pow_ne_zero n (Nat.ne_of_gt (degreePosPR p))) div
#print axioms noInfinitePR

/-- Membership uses only powers of individual four-block generators.
The forward direction constructs a solution without an ambient root. -/
def generatedPR (x : Obs) (p : ℕ) : Prop :=
  value209 hc f x ∈ spanPR (ambientH hc f x) (seeds199 hc f x.le x.root) p
#print axioms generatedPR

theorem generatedIffPR (x : Obs) (p : ℕ) : generatedPR hc f x p ↔ rootH hc f x p := by
  constructor
  · intro h
    have sub : spanPR (ambientH hc f x) (seeds199 hc f x.le x.root) p ≤
        (poweredPR (commH hc f x) (baseH hc f x) p).range := by
      rw [spanPR,Subgroup.closure_le]
      rintro _ ⟨a,ha,rfl⟩
      exact ⟨⟨a,Subgroup.subset_closure ha⟩,rfl⟩
    exact sub h
  rintro ⟨w,hw⟩
  unfold generatedPR
  rw [← hw]
  exact spanPowerPR (A := CategoryTheory.Aut (path159 hc f x.root x.le))
    (fun a b => commute180 (path180 hc f x.le x.root) b a)
    (ambientH hc f x) _ p w.val w.property
#print axioms generatedIffPR

theorem separatePR (x : Obs) (p : ℕ) (no : ¬ rootH hc f x p) :
    ∃ H : Subgroup (CategoryTheory.Aut (face183 hc f x.le x.extensionObj x.pointObj x.root)),
      value209 hc f x ∉ H ∧
      ∀ a ∈ seeds199 hc f x.le x.root, ambientH hc f x (a^p) ∈ H := by
  refine ⟨spanPR (ambientH hc f x) (seeds199 hc f x.le x.root) p,
    fun h => no ((generatedIffPR hc f x p).mp h),?_⟩
  intro a ha
  exact Subgroup.subset_closure ⟨a,ha,rfl⟩
#print axioms separatePR

def boundaryPR (x : Obs) (p : ℕ) : Prop :=
  ∃ b ∈ actualPR hc f x,
    baseH hc f x (firstPR (seed216 hc f x) b) ∈
      spanPR (baseH hc f x) (actualPR hc f x) p ∧
    baseH hc f x (selectPR p (seed216 hc f x) b) ∈
      spanPR (baseH hc f x) (actualPR hc f x) p
#print axioms boundaryPR

theorem combinePR (x : Obs) (p : ℕ) (hp : p.Prime) (h : boundaryPR hc f x p) :
    rootH hc f x p := by
  obtain ⟨b,_,s,t⟩ := h
  exact stepPR (commH hc f x) (baseH hc f x) (seed216 hc f x) b p hp
    (spanRootPR (commH hc f x) (baseH hc f x) (actualPR hc f x) p _ s)
    (spanRootPR (commH hc f x) (baseH hc f x) (actualPR hc f x) p _ t)
#print axioms combinePR

abbrev witnessPR (x : Obs) (p : ℕ) : Prop := localPR hc f x p ∨ boundaryPR hc f x p
#print axioms witnessPR

theorem rootPR (x : Obs) (p : ℕ) (hp : p.Prime) (d : witnessPR hc f x p) :
    rootH hc f x p :=
  d.elim (obtainPR hc f x p hp) (combinePR hc f x p hp)
#print axioms rootPR

theorem auxiliaryPR (x : Obs) (p k : ℕ) (hp : p.Prime)
    (d : witnessPR hc f x p)
    (u : CategoryTheory.Aut (path159 hc f x.root x.le))
    (e : ambientH hc f x (u^p) = value209 hc f x ^ k) :
    ∃ w : Joint hc f x.le x.root,
      ambientH hc f x ((u⁻¹ * w.val)^p) = 1 ∧
      baseH hc f x w = ambientH hc f x (u * (u⁻¹ * w.val)) := by
  obtain ⟨a,ha⟩ := rootPR hc f x p hp d
  have hw : ambientH hc f x (a.val^p) = value209 hc f x := ha
  refine ⟨a^k,?_,?_⟩
  · change ambientH hc f x ((u⁻¹ * a.val^k)^p) = 1
    have cm : Commute u⁻¹ (a.val^k) := commute180 (path180 hc f x.le x.root) _ _
    rw [cm.mul_pow,inv_pow,← pow_mul,Nat.mul_comm k p,pow_mul,map_mul,map_inv,e,
      map_pow,hw,inv_mul_cancel]
  rw [← mul_assoc,mul_inv_cancel,one_mul]
  rfl
#print axioms auxiliaryPR

theorem correctionPR (x : Obs) (p k : ℕ) (hp : p.Prime) (d : witnessPR hc f x p)
    (u : CategoryTheory.Aut (path159 hc f x.root x.le))
    (e : ambientH hc f x (u^p) = value209 hc f x ^ k) :
    correctedPD (ambientH hc f x) (baseH hc f x) u p := by
  obtain ⟨w,h,t⟩ := auxiliaryPR hc f x p k hp d u e
  exact ⟨u⁻¹*w.val,w,h,t⟩
#print axioms correctionPR

/-- The ambient exponent bound comes from an epi to the identity.
Nontriviality and failure of fibre stability use the same observed seed. -/
theorem actionPR (x : Obs)
    (g : prefix158 (source158 hc f) x.s x.t x.le ⟶
      prefix158 (source158 hc f) x.s x.t x.le)
    (s : g ⟶ 𝟙 _) [Epi s] (small : Nat.card (CategoryTheory.Aut g) ∣ 11)
    (ne : value209 hc f x ≠ 1) :
    ∃ t : CategoryTheory.Aut (path159 hc f x.root x.le) →*
        CategoryTheory.Aut (path159 hc f x.root x.le),
      cycleH t 2 ∧ (∀ a, t (t (t (t (t a)))) = a) ∧ t x.seed ≠ x.seed ∧
        ambientH hc f x (t x.seed) ≠ value209 hc f x := by
  let ab : ∀ a b : CategoryTheory.Aut (path159 hc f x.root x.le), a*b = b*a :=
    fun a b => commute180 (path180 hc f x.le x.root) b a
  have bound (a : CategoryTheory.Aut (path159 hc f x.root x.le)) : a^11 = 1 :=
    orderOf_dvd_iff_pow_eq_one.mp (dvd_trans (bound199 (path180 hc f x.le x.root) g s a) small)
  have val : ambientH hc f x x.seed ^ 11 = 1 := by
    rw [← map_pow,bound,map_one]
  have shift : ambientH hc f x (fourthPR ab x.seed) ≠ value209 hc f x := by
    intro e
    exact movedPR _ val ne ((map_pow (ambientH hc f x) x.seed 4).symm.trans e)
  exact ⟨fourthPR ab,fivePD (fourthPR ab) 2 (by decide) (fun a => turnPR ab a (bound a)),
    fun a => turnPR ab a (bound a),fun e => shift (congrArg (ambientH hc f x) e),shift⟩
#print axioms actionPR

theorem blockedPR (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (p : ℕ), scan hc f x = x ∧ requestH hc f x p ∧
      ¬ witnessPR hc f x p ∧
      ∀ b ∈ actualPR hc f x,
        ¬ solublePR (baseH hc f x) p (firstPR (seed216 hc f x) b) ∨
        ¬ solublePR (baseH hc f x) p (selectPR p (seed216 hc f x) b) := by
  obtain ⟨x,p,h,t,no,_⟩ := noGoH hc f bad
  exact ⟨x,p,h,t,fun d => no (rootPR hc f x p t.1 d),
    fun b _ => residuePR (commH hc f x) (baseH hc f x) (seed216 hc f x) p t.1 no b⟩
#print axioms blockedPR

/-- At length four, arbitrary auxiliary powers would obscure the unique
actual generator. Only actual generators are used here. -/
theorem singlePR (e : i ≤ i+4) (r : Br i (i+4))
    (b : CategoryTheory.Aut (path159 hc f r e)) (h : b ∈ seeds199 hc f e r) :
    b = generator201 hc f e r := by
  obtain ⟨s,t,u,l,m,n,o,rfl⟩ := h
  exact unique201 hc f e r l m n o
#print axioms singlePR

def returnsPR (e : i ≤ i+4) (r : Br i (i+4)) : Prop :=
  ∀ (A : Extensions (J (i+4)) E) (u : Index (K i)),
    u ∈ core176 (((observe (path159 hc f r e)).app A).hom) →
    ∃ b ∈ seeds199 hc f e r,
      observeGroup186 hc f e A u r (firstPR (generator201 hc f e r) b) = 1 ∧
      observeGroup186 hc f e A u r (lastPR (generator201 hc f e r) b) = 1
#print axioms returnsPR

theorem atomPR (e : i ≤ i+4) (r : Br i (i+4)) :
    returnsPR hc f e r ↔ atom201 hc f i := by
  rw [actual201 hc f e r]
  constructor
  · intro d A u hu
    obtain ⟨b,hb,s,t⟩ := d A u hu
    by_contra ne
    exact distinctPR (A := CategoryTheory.Aut (path159 hc f r e))
      (fun a b => commute180 (path180 hc f e r) b a)
      (observeGroup186 hc f e A u r) _ b s t ne
      (congrArg (observeGroup186 hc f e A u r) (singlePR hc f e r b hb))
  intro d A u hu
  have h := d A u hu
  refine ⟨generator201 hc f e r,?_,?_,?_⟩
  · exact ⟨i+1,i+2,i+3,.tip i,.tip (i+1),.tip (i+2),.tip (i+3),rfl⟩
  · rw [firstPR,map_mul,map_pow,map_pow,h,one_pow,one_pow,one_mul]
  rw [lastPR,map_mul,map_pow,map_pow,h,one_pow,one_pow,one_mul]
#print axioms atomPR

theorem propagatePR (d : ∀ s, i ≤ s → s+4 ≤ j →
    ∃ (e : s ≤ s+4) (r : Br s (s+4)), returnsPR hc f e r)
    (step : step201 hc f i j) : pent188 hc f i j := by
  refine propagate201 hc f ?_ step
  intro s lo hi
  obtain ⟨e,r,h⟩ := d s lo hi
  exact (atomPR hc f e r).mp h
#print axioms propagatePR

def planPR : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p, requestH hc f x p → witnessPR hc f x p
#print axioms planPR

theorem sufficientPR (d : planPR (i := i) (j := j) hc f) :
    rootsH (i := i) (j := j) hc f :=
  fun x h p t => rootPR hc f x p t.1 (d x h p t)
#print axioms sufficientPR

theorem exactPR : planPR (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  refine ⟨fun d => (testH hc f).mp (sufficientPR hc f d),?_⟩
  intro ok x _ p t
  exact (emptyPD hc f ok x p t).elim
#print axioms exactPR

theorem absentPR (d : planPR (i := i) (j := j) hc f) : absentS (i := i) (j := j) hc f :=
  (exactH hc f).mp (sufficientPR hc f d)
#print axioms absentPR

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allPR (d : planPR (i := i) (j := j) hc f)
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
  exact allS hc f h r (absentPR hc f d) F
#print axioms allPR

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeRelay
