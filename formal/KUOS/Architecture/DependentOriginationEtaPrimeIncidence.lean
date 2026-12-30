import KUOS.Architecture.DependentOriginationEtaPrimeRelay

/-! Four adjacent contractions of a five-block bracket at one root.
All return hypotheses are stated on observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeIncidence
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


section Orbit
variable {A B : Type*} [Group A] [Group B]

def edgePI (q : A →* B) (a b : A) : Prop :=
  q (firstPR a b) = 1 ∨ q (lastPR a b) = 1
#print axioms edgePI

/-- Eliminate a single endpoint residual, with no choice of an orbit lift. -/
theorem nextPI (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a b : A)
    (ha : q a ^ 11 = 1) (hb : q b ^ 11 = 1) (e : edgePI q a b) :
    q b = q a ^ 4 := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  have eq : q a ^ 4 * q b ^ 10 = 1 := by
    rcases e with s|t
    · have h : (firstPR a b)^2 = a^4 * b^10 := by
        rw [firstPR,mul_pow,← pow_mul,← pow_mul]
      rw [← map_pow,← map_pow,← map_mul,← h,map_pow,s,one_pow]
    have h : (lastPR a b)^5 = a^15 * b^10 := by
      rw [lastPR,mul_pow,← pow_mul,← pow_mul]
    have h' := congrArg q h
    rw [map_pow,t,one_pow,map_mul,map_pow,map_pow,
      show (15 : ℕ) = 11+4 from rfl,pow_add,ha,one_mul] at h'
    exact h'.symm
  calc
    q b = (q a ^ 4 * q b ^ 10) * q b := by rw [eq,one_mul]
    _ = q a ^ 4 := by rw [mul_assoc,← pow_succ,hb,mul_one]
#print axioms nextPI

theorem periodPI (a : B) (ha : a^11 = 1) (ne : a ≠ 1) : orderOf a = 11 := by
  have h := orderOf_dvd_iff_pow_eq_one.mpr ha
  rcases (Nat.dvd_prime (by decide : Nat.Prime 11)).mp h with e|e
  · have u := pow_orderOf_eq_one a
    rw [e,pow_one] at u
    exact (ne u).elim
  exact e
#print axioms periodPI

theorem arithmeticPI :
    ∀ i j : Fin 5, i < j → ¬ 11 ∣ (4:ℕ)^j.val - 4^i.val := by decide
#print axioms arithmeticPI

theorem separatePI (a : B) (ha : a^11 = 1) (ne : a ≠ 1)
    (i j : Fin 5) (lt : i < j) : a^(4^i.val : ℕ) ≠ a^(4^j.val : ℕ) := by
  intro e
  have le : (4:ℕ)^i.val ≤ 4^j.val :=
    Nat.pow_le_pow_right (by decide : 0 < 4) (Nat.le_of_lt lt)
  have h : a^((4:ℕ)^j.val - 4^i.val) = 1 := by
    suffices z : a^((4:ℕ)^j.val - 4^i.val) * a^(4^i.val : ℕ) = 1 * a^(4^i.val : ℕ) from mul_right_cancel z
    rw [← pow_add,Nat.sub_add_cancel le,one_mul,e]
  have dvd := orderOf_dvd_iff_pow_eq_one.mpr h
  rw [periodPI a ha ne] at dvd
  exact arithmeticPI i j lt dvd
#print axioms separatePI

theorem injectPI (a : B) (ha : a^11 = 1) (ne : a ≠ 1) :
    Function.Injective (fun i : Fin 5 => a^(4^i.val : ℕ)) := by
  intro i j h
  rcases lt_trichotomy i j with l|e|l
  · exact (separatePI a ha ne i j l h).elim
  · exact e
  exact (separatePI a ha ne j i l h.symm).elim
#print axioms injectPI

/-- No assumption that different positions have different readings. -/
theorem holePI (v : Fin 4 → B) (a : B) (ha : a^11 = 1) (ne : a ≠ 1) :
    ∃ i : Fin 5, ∀ j : Fin 4, v j ≠ a^(4^i.val : ℕ) := by
  by_contra! h
  choose f hf using h
  have inj : Function.Injective f := by
    intro i j e
    exact injectPI a ha ne ((hf i).symm.trans ((congrArg v e).trans (hf j)))
  have card := Fintype.card_le_of_injective f inj
  rw [Fintype.card_fin,Fintype.card_fin] at card
  omega
#print axioms holePI

/-- At most three successful moves precede a missing successor. -/
theorem boundaryPI (v : Fin 4 → B) (i : Fin 4)
    (ha : v i ^ 11 = 1) (ne : v i ≠ 1) :
    ∃ (n : ℕ) (j : Fin 4), n < 4 ∧ v j = v i ^ (4^n : ℕ) ∧
      v j ≠ 1 ∧ ∀ k : Fin 4, v k ≠ v j ^ 4 := by
  by_contra missing
  have reach (n : ℕ) (h : n ≤ 4) :
      ∃ j, v j = v i ^ (4^n : ℕ) ∧ v j ≠ 1 := by
    induction n with
    | zero => exact ⟨i,by rw [pow_zero,pow_one],ne⟩
    | succ n ih =>
      obtain ⟨j,hj,nj⟩ := ih (by omega)
      have h11 : v j ^ 11 = 1 := by
        rw [hj,← pow_mul,Nat.mul_comm (4^n) 11,pow_mul,ha,one_pow]
      have ex : ∃ k, v k = v j ^ 4 := by
        by_contra! no
        exact missing ⟨n,j,by omega,hj,nj,no⟩
      obtain ⟨k,hk⟩ := ex
      refine ⟨k,?_,?_⟩
      · rw [hk,hj,pow_succ,pow_mul]
      intro u
      have z := hk.symm.trans u
      have dvd := orderOf_dvd_iff_pow_eq_one.mpr z
      rw [periodPI _ h11 nj] at dvd
      exact (by decide : ¬ 11 ∣ 4) dvd
  obtain ⟨l,hole⟩ := holePI v (v i) ha ne
  obtain ⟨j,hj,_⟩ := reach l.val (by omega)
  exact hole j hj
#print axioms boundaryPI

theorem obstructionPI (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (w : Fin 4 → A)
    (exp : ∀ j, q (w j)^11 = 1) (i : Fin 4) (ne : q (w i) ≠ 1) :
    ∃ (n : ℕ) (j : Fin 4), n < 4 ∧ q (w j) = q (w i) ^ (4^n : ℕ) ∧
      q (w j) ≠ 1 ∧ ∀ k, ¬ edgePI q (w j) (w k) := by
  obtain ⟨n,j,lt,e,nj,no⟩ := boundaryPI (fun l => q (w l)) i (exp i) ne
  exact ⟨n,j,lt,e,nj,fun k h => no k (nextPI ab q _ _ (exp j) (exp k) h)⟩
#print axioms obstructionPI

def chartPI (q : A →* B) (w : Fin 4 → A) : Prop :=
  (∀ j, q (w j)^11 = 1) ∧ ∀ j, q (w j) ≠ 1 → ∃ k, edgePI q (w j) (w k)
#print axioms chartPI

theorem vanishPI (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (w : Fin 4 → A)
    (d : chartPI q w) (i : Fin 4) : q (w i) = 1 := by
  by_contra ne
  obtain ⟨_,j,_,_,nj,no⟩ := obstructionPI ab q w d.1 i ne
  obtain ⟨k,h⟩ := d.2 j nj
  exact no k h
#print axioms vanishPI

/-- The last return alone constructs a square root. -/
theorem sqrtPI (ab : ∀ a b : A, a*b = b*a) (q : A →* B) (a b : A)
    (e : q (lastPR a b) = 1) : q (((a*b)⁻¹)^2) = q a := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  have h : a * (a*b)^2 = lastPR a b := by
    rw [lastPR,mul_pow,← mul_assoc,← pow_succ']
  rw [← h,map_mul,mul_eq_one_iff_eq_inv] at e
  rw [inv_pow,map_inv,e]
#print axioms sqrtPI

theorem growPI (q : A →* B) (d : A →* Multiplicative ℤ)
    (kill : ∀ a, q a = 1 → d a = 1) (a b : A)
    (nz : (d a).toAdd ≠ 0) (e : q (lastPR a b) = 1) :
    (d a).toAdd.natAbs < (d b).toAdd.natAbs := by
  have h := congrArg Multiplicative.toAdd (kill _ e)
  rw [lastPR,map_mul,map_pow,map_pow,toAdd_mul,toAdd_pow,toAdd_pow,toAdd_one,
    nsmul_eq_mul,nsmul_eq_mul] at h
  change 3 * (d a).toAdd + 2 * (d b).toAdd = 0 at h
  omega
#print axioms growPI

theorem peakPI (q : A →* B) (d : A →* Multiplicative ℤ)
    (kill : ∀ a, q a = 1 → d a = 1) (S : Set A) (fin : S.Finite)
    (a : A) (ha : a ∈ S) (nz : (d a).toAdd ≠ 0) :
    ∃ z ∈ S, (d z).toAdd ≠ 0 ∧
      (∀ y ∈ S, (d y).toAdd.natAbs ≤ (d z).toAdd.natAbs) ∧
      ∀ b ∈ S, q (lastPR z b) ≠ 1 := by
  obtain ⟨z,hz,m⟩ := fin.exists_max_image (fun v => (d v).toAdd.natAbs) ⟨a,ha⟩
  have pos : (d z).toAdd ≠ 0 := by
    have h : (d a).toAdd.natAbs ≤ (d z).toAdd.natAbs := m a ha
    omega
  exact ⟨z,hz,pos,m,fun b hb e => (not_lt_of_ge (m b hb)) (growPI q d kill z b pos e)⟩
#print axioms peakPI

end Orbit

local notation "Joint" => joint199

theorem finitePI (x : Obs) : (actualPR hc f x).Finite := by
  exact (finiteSeeds216 hc f x).preimage (Function.Injective.injOn Subtype.val_injective)
#print axioms finitePI

theorem highPI (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) :
    ∃ z ∈ actualPR hc f x, orderOf (baseH hc f x z) = 0 ∧
      (∀ y ∈ actualPR hc f x, (d y).toAdd.natAbs ≤ (d z).toAdd.natAbs) ∧
      ∀ b ∈ actualPR hc f x, baseH hc f x (lastPR z b) ≠ 1 := by
  obtain ⟨z,hz,nz,m,no⟩ := peakPI (baseH hc f x) d h.2.1 _ (finitePI hc f x)
    _ (seedPR hc f x) (nonzeroH hc f x d h)
  exact ⟨z,hz,orderOf_eq_zero_iff'.mpr (heightsH _ d h.2.1 z nz),m,no⟩
#print axioms highPI

theorem parityPI (x : Obs) (d : Joint hc f x.le x.root →* Multiplicative ℤ)
    (h : heightH hc f x d) (b : Joint hc f x.le x.root) :
    baseH hc f x (lastPR (seed216 hc f x) b) ≠ 1 := by
  intro e
  exact blockedH hc f x 2 (modH d 2) (binaryH hc f x d h)
    ⟨_,sqrtPI (commH hc f x) _ _ b e⟩
#print axioms parityPI

theorem imagePI (x : Obs) (fixed : scan hc f x = x)
    (cover : ∀ a ∈ actualPR hc f x, baseH hc f x a ≠ 1 →
      ∃ b : Joint hc f x.le x.root, baseH hc f x (lastPR a b) = 1) :
    finiteImageH hc f x := by
  by_contra inf
  obtain ⟨g,m,d,h⟩ := infiniteH hc f x fixed inf
  let y := reseedF hc f x g m
  have ne : baseH hc f x (seed216 hc f y) ≠ 1 := by
    intro eq
    have e : value209 hc f y = 1 := eq
    have z := orderH hc f y d h
    rw [e,orderOf_one] at z
    exact Nat.one_ne_zero z
  obtain ⟨b,e⟩ := cover _ (seedPR hc f y) ne
  exact parityPI hc f y d h b e
#print axioms imagePI

section Incidence
variable (e : i ≤ j) (r : Br i j)
local notation "G" => CategoryTheory.Aut (path159 hc f r e)

def foldPI {s t u v : ℕ} (a : Br i s) (b : Br s t) (c : Br t u)
    (d : Br u v) (l : Br v j) (k : Fin 4) : G :=
  if k = 0 then based199 hc f e r (.fork a b) c d l
  else if k = 1 then based199 hc f e r a (.fork b c) d l
  else if k = 2 then based199 hc f e r a b (.fork c d) l
  else based199 hc f e r a b c (.fork d l)
#print axioms foldPI

def incidentPI (w : Fin 4 → G) : Prop :=
  ∃ (s t u v : ℕ) (a : Br i s) (b : Br s t) (c : Br t u) (d : Br u v) (l : Br v j),
    w = foldPI hc f e r a b c d l
#print axioms incidentPI

theorem soundPI (w : Fin 4 → G) (h : incidentPI hc f e r w) (k : Fin 4) :
    w k ∈ seeds199 hc f e r := by
  obtain ⟨s,t,u,v,a,b,c,d,l,rfl⟩ := h
  unfold foldPI
  split
  · exact ⟨t,u,v,.fork a b,c,d,l,rfl⟩
  split
  · exact ⟨s,u,v,a,.fork b c,d,l,rfl⟩
  split
  · exact ⟨s,t,v,a,b,.fork c d,l,rfl⟩
  exact ⟨s,t,u,a,b,c,.fork d l,rfl⟩
#print axioms soundPI

/-- Split the first non-tip block. No choice of a global representative. -/
theorem coverPI (long : i + 5 ≤ j) (z : G) (hz : z ∈ seeds199 hc f e r) :
    ∃ (w : Fin 4 → G) (k : Fin 4), incidentPI hc f e r w ∧ w k = z := by
  obtain ⟨s,t,u,a,b,c,d,rfl⟩ := hz
  cases a with
  | fork a₁ a₂ =>
    exact ⟨foldPI hc f e r a₁ a₂ b c d,0,⟨_,_,_,_,a₁,a₂,b,c,d,rfl⟩,rfl⟩
  | tip =>
    cases b with
    | fork b₁ b₂ =>
      exact ⟨foldPI hc f e r (.tip i) b₁ b₂ c d,1,⟨_,_,_,_,.tip i,b₁,b₂,c,d,rfl⟩,rfl⟩
    | tip =>
      cases c with
      | fork c₁ c₂ =>
        exact ⟨foldPI hc f e r (.tip i) (.tip (i+1)) c₁ c₂ d,2,
          ⟨_,_,_,_,.tip i,.tip (i+1),c₁,c₂,d,rfl⟩,rfl⟩
      | tip =>
        cases d with
        | fork d₁ d₂ =>
          exact ⟨foldPI hc f e r (.tip i) (.tip (i+1)) (.tip (i+2)) d₁ d₂,3,
            ⟨_,_,_,_,.tip i,.tip (i+1),.tip (i+2),d₁,d₂,rfl⟩,rfl⟩
        | tip => omega
#print axioms coverPI

theorem exposedPI {B : Type*} [Group B] (q : G →* B) (long : i + 5 ≤ j)
    (z : G) (hz : z ∈ seeds199 hc f e r) (ne : q z ≠ 1) :
    ∃ w : Fin 4 → G, incidentPI hc f e r w ∧
      ((∃ k, q (w k)^11 ≠ 1) ∨
       ∃ (n : ℕ) (k : Fin 4), n < 4 ∧ q (w k) = q z ^ (4^n : ℕ) ∧
         q (w k) ≠ 1 ∧ ∀ l, ¬ edgePI q (w k) (w l)) := by
  obtain ⟨w,k,h,rfl⟩ := coverPI hc f e r long z hz
  refine ⟨w,h,?_⟩
  by_cases ex : ∀ k, q (w k)^11 = 1
  · exact Or.inr (obstructionPI (fun a b => commute180 (path180 hc f e r) b a)
      q w ex k ne)
  exact Or.inl (not_forall.mp ex)
#print axioms exposedPI

def localPI : Prop :=
  ∀ (A : Extensions (J j) E) (u : Index (K i)),
    u ∈ core176 (((observe (path159 hc f r e)).app A).hom) →
    ∀ w : Fin 4 → G, incidentPI hc f e r w →
      chartPI (observeGroup186 hc f e A u r) w
#print axioms localPI

theorem jointPI (long : i + 5 ≤ j) :
    localPI hc f e r ↔ joint199 hc f e r = ⊥ := by
  rw [core201 hc f e r]
  constructor
  · intro h A u hu s t v a b c d
    obtain ⟨w,k,hw,hk⟩ := coverPI hc f e r long (based199 hc f e r a b c d)
      ⟨s,t,v,a,b,c,d,rfl⟩
    rw [← hk]
    exact vanishPI (A := G) (fun x y => commute180 (path180 hc f e r) y x)
      _ w (h A u hu w hw) k
  intro h A u hu w hw
  have clear (k : Fin 4) : observeGroup186 hc f e A u r (w k) = 1 := by
    obtain ⟨s,t,v,a,b,c,d,eq⟩ := soundPI hc f e r w hw k
    rw [← eq]
    exact h A u hu a b c d
  exact ⟨fun k => by rw [clear,one_pow],fun k ne => (ne (clear k)).elim⟩
#print axioms jointPI

end Incidence

def progressPI (i j : ℕ) : Prop :=
  ∀ {s t : ℕ}, i ≤ s → t ≤ j → s + 5 ≤ t →
    pent188 hc f s (t-1) → pent188 hc f (s+1) t →
    ∀ (e : s ≤ t) (r : Br s t), localPI hc f e r
#print axioms progressPI

theorem stepPI : progressPI hc f i j ↔ step201 hc f i j := by
  constructor
  · intro d s t lo hi long left right e r
    exact (jointPI hc f e r long).mp (d lo hi long left right e r)
  intro d s t lo hi long left right e r
  exact (jointPI hc f e r long).mpr (d lo hi long left right e r)
#print axioms stepPI

def planPI : Prop :=
  (∀ s, i ≤ s → s+4 ≤ j →
    ∃ (e : s ≤ s+4) (r : Br s (s+4)), returnsPR hc f e r) ∧ progressPI hc f i j
#print axioms planPI

theorem completePI (h : planPI (i := i) (j := j) hc f) : pent188 hc f i j :=
  propagatePR hc f h.1 ((stepPI hc f).mp h.2)
#print axioms completePI

theorem exactPI : planPI (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  refine ⟨completePI hc f,?_⟩
  intro ok
  have h := (joint199_iff hc f).mp ((pent199 hc f).mp ok)
  constructor
  · intro s lo hi
    let e : s ≤ s+4 := by omega
    let r : Br s (s+4) := .fork (.fork (.fork (.tip s) (.tip (s+1))) (.tip (s+2))) (.tip (s+3))
    exact ⟨e,r,(atomPR hc f e r).mpr ((four201 hc f e r).mp (h lo hi e r))⟩
  intro s t lo hi long _ _ e r
  exact (jointPI hc f e r long).mpr (h lo hi e r)
#print axioms exactPI

theorem relayPI (h : planPI (i := i) (j := j) hc f) :
    planPR (i := i) (j := j) hc f :=
  (exactPR hc f).mpr (completePI hc f h)
#print axioms relayPI

theorem absentPI (h : planPI (i := i) (j := j) hc f) :
    absentS (i := i) (j := j) hc f :=
  absentPR hc f (relayPI hc f h)
#print axioms absentPI

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allPI (d : planPI (i := i) (j := j) hc f)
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
  exact allS hc f h r (absentPI hc f d) F
#print axioms allPI

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeIncidence
