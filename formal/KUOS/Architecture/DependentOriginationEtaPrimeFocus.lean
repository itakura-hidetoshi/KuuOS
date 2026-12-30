import KUOS.Architecture.DependentOriginationEtaPrimeSignal
import Mathlib.Topology.Algebra.Group.Basic
/-! PrimeFocus. A failed pentagon has a character detected at one fixed base.
The seed and prime are selected in the observed image. Neither is prescribed.
Cyclic transport below acts on observed images, without identifying fibres.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeFocus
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

/-- Separate in the observed range first. A fixed character on the source
need not factor through even one of the observation maps. -/
theorem imageF {G B : Type*} [Group G] [Group B] [Group.FG G]
    (comm : ∀ a b : G, a*b = b*a) (q : G →* B) (z : G) (nz : q z ≠ 1) :
    ∃ p : ℕ, p.Prime ∧ ∃ c : charsR G p,
      (∀ w ∈ q.ker, c.val w = 0) ∧ ∃ y, c.val y ≠ 0 := by
  letI : Group.FG q.range := Group.fg_range q
  have ab : ∀ a b : q.range, a*b = b*a := by
    intro a b
    obtain ⟨u,rfl⟩ := q.rangeRestrict_surjective a
    obtain ⟨v,rfl⟩ := q.rangeRestrict_surjective b
    rw [← map_mul,← map_mul,comm u v]
  by_contra no
  apply nz
  have mute : quietP q.range := by
    intro p hp d add a
    obtain ⟨y,rfl⟩ := q.rangeRestrict_surjective a
    let c : charsR G p := ⟨fun w => d (q.rangeRestrict w), by
      intro u v
      change d (q.rangeRestrict (u*v)) = d (q.rangeRestrict u) + d (q.rangeRestrict v)
      rw [map_mul,add]⟩
    by_contra ne
    apply no
    refine ⟨p,hp,c,?_,y,ne⟩
    intro w hw
    have e : q.rangeRestrict w = 1 := Subtype.ext hw
    exact (congrArg d e).trans (unitD (show charsR q.range p from ⟨d,add⟩))
  exact congrArg (fun a : q.range => a.val) (separateP ab mute (q.rangeRestrict z))
#print axioms imageF

/-- Transport on actual images is uniquely determined by the word.
Only an equality of kernels is required. -/
theorem transportF {G B C : Type*} [Group G] [Group B] [Group C]
    (q : G →* B) (r : G →* C) (same : q.ker = r.ker) :
    ∃! e : q.range ≃* r.range, ∀ z, e (q.rangeRestrict z) = r.rangeRestrict z := by
  have iffRead (z w : G) : q.rangeRestrict z = q.rangeRestrict w ↔
      r.rangeRestrict z = r.rangeRestrict w := by
    have eq : q z = q w ↔ r z = r w := by
      rw [← agreeS q w z,same,agreeS]
    exact ⟨fun h => Subtype.ext (eq.mp (congrArg Subtype.val h)),
      fun h => Subtype.ext (eq.mpr (congrArg Subtype.val h))⟩
  choose b hb using q.rangeRestrict_surjective
  let t : q.range → r.range := fun x => r.rangeRestrict (b x)
  have ev (a : G) : t (q.rangeRestrict a) = r.rangeRestrict a :=
    (iffRead _ _).mp (hb _)
  have bij : Function.Bijective t := by
    constructor
    · intro x y h
      exact (hb x).symm.trans (((iffRead (b x) (b y)).mpr h).trans (hb y))
    · intro x
      obtain ⟨a,rfl⟩ := r.rangeRestrict_surjective x
      exact ⟨_,ev a⟩
  let e : q.range ≃* r.range :=
    { Equiv.ofBijective t bij with
      map_mul' := by
        intro x y
        obtain ⟨a,rfl⟩ := q.rangeRestrict_surjective x
        obtain ⟨d,rfl⟩ := q.rangeRestrict_surjective y
        change t (q.rangeRestrict a * q.rangeRestrict d) = t (q.rangeRestrict a) * t (q.rangeRestrict d)
        rw [← map_mul,ev,ev,ev,map_mul] }
  refine ⟨e,ev,?_⟩
  intro v h
  apply MulEquiv.ext
  intro x
  obtain ⟨a,rfl⟩ := q.rangeRestrict_surjective x
  exact (h a).trans (ev a).symm
#print axioms transportF

/-- The alternatives concern elements of the unit automorphism group,
not a structure theorem for an arbitrary infinite group. -/
theorem scalarF {D : Type*} [Bicategory D] (A : D)
    (z : CategoryTheory.Aut (𝟙 A)) (ne : z ≠ 1) :
    (orderOf z = 0 ∧ ∀ (g : A ⟶ A) (s : g ⟶ 𝟙 A) [Epi s],
      Nat.card (CategoryTheory.Aut g) = 0) ∨
    ∃ p : ℕ, p.Prime ∧ orderOf (z ^ (orderOf z / p)) = p ∧
      ∀ (g : A ⟶ A) (s : g ⟶ 𝟙 A) [Epi s], p ∣ Nat.card (CategoryTheory.Aut g) := by
  have bound (g : A ⟶ A) (s : g ⟶ 𝟙 A) [Epi s] :
      orderOf z ∣ Nat.card (CategoryTheory.Aut g) := count192 g s z
  by_cases h : orderOf z = 0
  · left
    refine ⟨h,?_⟩
    intro g s _
    have d := bound g s
    rwa [h,zero_dvd_iff] at d
  have n : orderOf z ≠ 1 := by
    intro t
    have e := pow_orderOf_eq_one z
    rw [t,pow_one] at e
    exact ne e
  exact Or.inr ⟨_,Nat.minFac_prime n,orderOf_pow_orderOf_div h (Nat.minFac_dvd _),
    fun g s _ => dvd_trans (Nat.minFac_dvd _) (bound g s)⟩
#print axioms scalarF

/-- The character annihilates the base kernel. Its nonzero value belongs
to this sample's own seed. -/
def focusF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p) : Prop :=
  scan hc f x = x ∧ p.Prime ∧
  (∀ w ∈ kernel212 hc f x (base212 hc f x), c.val w = 0) ∧
  c.val (seed216 hc f x) ≠ 0
#print axioms focusF

def reseedF (x : Obs) (g : CategoryTheory.Aut (path159 hc f x.root x.le))
    (m : g ∈ seeds199 hc f x.le x.root) : Obs :=
  ⟨x.s,x.t,x.lo,x.hi,x.le,x.root,g,m,x.extensionObj,x.pointObj,x.residual⟩
#print axioms reseedF

/-- Change only the seed. Strict subintervals do not depend on that field. -/
theorem refocusF (x : Obs) (fix : scan hc f x = x) (ne : value209 hc f x ≠ 1) :
    ∃ (g : CategoryTheory.Aut (path159 hc f x.root x.le))
      (m : g ∈ seeds199 hc f x.le x.root), ∃ p : ℕ,
      ∃ c : charsR (joint199 hc f x.le x.root) p, focusF hc f (reseedF hc f x g m) p c := by
  letI := fg216 hc f x
  let q := reader215 hc f x (base212 hc f x)
  have ab : ∀ a b : joint199 hc f x.le x.root, a*b = b*a :=
    fun a b => Subtype.ext (commute180 (path180 hc f x.le x.root) b.val a.val)
  obtain ⟨p,hp,c,kill,w,nz⟩ := imageF ab q (seed216 hc f x) ne
  by_contra no
  apply nz
  refine seedTestP (seeds199 hc f x.le x.root) c.val c.property ?_ w
  intro g m
  by_contra h
  let y := reseedF hc f x g m
  have stop : scan hc f y = y := (stopIff hc f y).mpr ((stopIff hc f x).mp fix)
  exact no ⟨g,m,p,c,stop,hp,kill,h⟩
#print axioms refocusF

theorem witnessF (bad : ¬ pent188 hc f i j) :
    ∃ x : Obs, ∃ p : ℕ, ∃ c : charsR (joint199 hc f x.le x.root) p, focusF hc f x p c := by
  obtain ⟨x,fix,ne⟩ := badFixed hc f bad
  obtain ⟨g,m,p,c,t⟩ := refocusF hc f x fix ne
  exact ⟨reseedF hc f x g m,p,c,t⟩
#print axioms witnessF

abbrev primeAtF (x : Obs) (p : ℕ) (a : points212 hc f x) : Prop :=
    p ∣ orderOf (reader215 hc f x a (seed216 hc f x))
#print axioms primeAtF

theorem localF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    (h : focusF hc f x p c) (a : points212 hc f x)
    (path : reach213 hc f x a (base212 hc f x)) :
    primeAtF hc f x p a := by
  by_contra no
  apply surviveT h.2.1 c.val c.property _ h.2.2.2 no
  apply h.2.2.1
  apply include213 hc f x path
  exact (orderC (reader215 hc f x a) (seed216 hc f x) _).mpr (dvd_refl _)
#print axioms localF

theorem pointF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    (h : focusF hc f x p c) :
    let z := value209 hc f x
    p ∣ orderOf z ∧ ((∀ n : ℕ, 0 < n → z^n ≠ 1) ∨
      ∃ k : ℕ, 0 < k ∧ orderOf (z^k) = p) := by
  intro z
  have d : p ∣ orderOf z := localF hc f x p c h (base212 hc f x) Relation.ReflTransGen.refl
  refine ⟨d,?_⟩
  by_cases e : orderOf z = 0
  · exact Or.inl (orderOf_eq_zero_iff'.mp e)
  exact Or.inr ⟨_,Nat.div_pos (Nat.le_of_dvd (Nat.pos_of_ne_zero e) d) h.2.1.pos,
    orderOf_pow_orderOf_div e d⟩
#print axioms pointF

abbrev inaccessibleF (x : Obs) (p : ℕ) : Prop :=
    ∀ a : externalT hc f x p (seed216 hc f x),
      ¬ reach213 hc f x a.val (base212 hc f x)
#print axioms inaccessibleF

theorem missingF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    (h : focusF hc f x p c) :
    inaccessibleF hc f x p :=
  fun a path => a.property.2 (localF hc f x p c h a.val path)
#print axioms missingF

theorem shiftKernelF {G B : Type*} [Group G] [Group B] (q : G →* B) (y t : G)
    (zero : q t = 1) : q (y*t) = q y := by
  rw [map_mul,zero,mul_one]
#print axioms shiftKernelF

theorem labelsF {G B : Type*} [Group G] [Group B] (q : G →* B) {p : ℕ}
    (c : charsR G p) (kill : ∀ w ∈ q.ker, c.val w = 0) (u v : G) (eq : q u = q v) :
    c.val u = c.val v := by
  have zero := kill _ ((agreeS q v u).mpr eq)
  have k := c.property v (v⁻¹ * u)
  rwa [mul_inv_cancel_left,zero,add_zero] at k
#print axioms labelsF

/-- Each old fibre still realizes all p labels, and the added base reading
distinguishes distinct labels. This makes the refinement strict at every y. -/
abbrev refinesF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p) : Prop :=
    ∀ (S : Finset (externalT hc f x p (seed216 hc f x))) (y : joint199 hc f x.le x.root),
    ∃ w : ZMod p → joint199 hc f x.le x.root,
      (∀ b, c.val (w b) = b) ∧
      (∀ b, ∀ a ∈ S, reader215 hc f x a.val (w b) = reader215 hc f x a.val y) ∧
      Function.Injective (fun b => reader215 hc f x (base212 hc f x) (w b))
#print axioms refinesF

theorem axisF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    (h : focusF hc f x p c) :
    refinesF hc f x p c := by
  intro S y
  let z := seed216 hc f x
  have miss : ¬ seenR (probeT hc f x p z) p c :=
    fun r => h.2.2.2 (bankMemberR hc f x p h.2.1 z c r)
  choose t ht using fun b : ZMod p => fullD (probeT hc f x p z) c h.2.1 miss (b - c.val y) S
  have label (b : ZMod p) : c.val (y * t b) = b := by
    rw [c.property,(ht b).2,add_comm,sub_add_cancel]
  refine ⟨fun b => y * t b,label,?_,?_⟩
  · intro b a ha
    exact shiftKernelF (reader215 hc f x a.val) y (t b) ((ht b).1 a ha)
  intro a b eq
  exact (label a).symm.trans ((labelsF (reader215 hc f x (base212 hc f x))
    c h.2.2.1 (y*t a) (y*t b) eq).trans (label b))
#print axioms axisF

theorem epiF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    (h : focusF hc f x p c) :
    p ∣ Nat.card (CategoryTheory.Aut (𝟙 (prefix158 (source158 hc f) x.s x.t x.le))) :=
  epiBlockN hc f x p h.2.1 c (seed216 hc f x) h.2.2.2 (𝟙 _) (𝟙 _)
#print axioms epiF

/-- A directed split gives a link without assuming injectivity of any
whiskering as input. The witnesses are kept in the ambient bicategory. -/
def splitF {D : Type*} [Bicategory D] (a b : D) : Prop :=
  ∃ (u : b ⟶ a) (v : a ⟶ b), Nonempty (u ≫ v ≅ 𝟙 b)
#print axioms splitF

theorem reachF (x : Obs) (a b : points212 hc f x) (s : splitF a.val b.val) :
    reach213 hc f x a b := by
  obtain ⟨u,v,⟨e⟩⟩ := s
  exact Relation.ReflTransGen.single
    (retract177 (((observe (path159 hc f x.root x.le)).app x.extensionObj).hom) u v e)
#print axioms reachF

theorem ringF (x : Obs) (u : Dart → points212 hc f x) (v : Vertex)
    (step : ∀ s, reach213 hc f x (u (incidentDart v s)) (u (incidentDart v (turn214 s))))
    (s t : Slot) : reach213 hc f x (u (incidentDart v s)) (u (incidentDart v t)) := by
  have all : ∀ a b : Slot, b = a ∨ b = turn214 a ∨ b = turn214 (turn214 a) ∨
      b = turn214 (turn214 (turn214 a)) ∨ b = turn214 (turn214 (turn214 (turn214 a))) := by decide
  have e := step s
  have d := Relation.ReflTransGen.trans e (step (turn214 s))
  have g := Relation.ReflTransGen.trans d (step (turn214 (turn214 s)))
  rcases all s t with rfl|rfl|rfl|rfl|rfl
  · exact Relation.ReflTransGen.refl
  · exact e
  · exact d
  · exact g
  exact Relation.ReflTransGen.trans g (step (turn214 (turn214 (turn214 s))))
#print axioms ringF

/-- A one-way split at each actual corner suffices. Each tested point
lies between the two incident anchors of some corner. -/
theorem incidenceF (x : Obs) (u : Dart → points212 hc f x)
    (steps : ∀ v s, splitF (u (incidentDart v s)).val (u (incidentDart v (turn214 s))).val)
    {n : ℕ} (hn : 12 < n) (a : Fin n → points212 hc f x)
    (corners : ∀ k, ∃ v s, splitF (u (incidentDart v s)).val (a k).val ∧
      splitF (a k).val (u (incidentDart v (turn214 s))).val) :
    ∃ k l, k < l ∧ reach213 hc f x (a k) (a l) ∧ reach213 hc f x (a l) (a k) := by
  choose v s h using corners
  have route (k l : Fin n) (eq : v k = v l) : reach213 hc f x (a k) (a l) := by
    have start := reachF hc f x (a k) (u (incidentDart (v k) (turn214 (s k)))) (h k).2
    rw [eq] at start
    exact Relation.ReflTransGen.trans start (Relation.ReflTransGen.trans
      (ringF hc f x u (v l) (fun t => reachF hc f x _ _ (steps (v l) t))
        (turn214 (s k)) (s l)) (reachF hc f x _ _ (h l).1))
  by_contra no
  have inj : Function.Injective v := by
    intro k l eq
    rcases lt_trichotomy k l with lt|e|lt
    · exact (no ⟨k,l,lt,route k l eq,route l k eq.symm⟩).elim
    · exact e
    exact (no ⟨l,k,lt,route l k eq.symm,route k l eq⟩).elim
  have le := Fintype.card_le_of_injective v inj
  rw [Fintype.card_fin,KUOS.Architecture.DependentOriginationEtaV133.faces.2.1] at le
  exact not_lt.mpr le hn
#print axioms incidenceF

abbrev cornersF (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (u : Dart → points212 hc f x) : Prop :=
    ∀ a : externalT hc f x p z, ∃ v s,
      splitF (u (incidentDart v s)).val a.val.val ∧
      splitF a.val.val (u (incidentDart v (turn214 s))).val
#print axioms cornersF

abbrev coveredF (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) : Prop :=
    cofinalC hc f x p z ∧ ∃ k, ∀ a, periodD hc f x p z a ≤ k
#print axioms coveredF

theorem coverF (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root)
    (u : Dart → points212 hc f x)
    (steps : ∀ v s, splitF (u (incidentDart v s)).val (u (incidentDart v (turn214 s))).val)
    (corners : cornersF hc f x p z u) :
    coveredF hc f x p z := by
  have cover : cofinalC hc f x p z := by
    apply dartsS hc f x p z
    intro a
    exact incidenceF hc f x u steps (n := 61) (by decide) (fun k => (a k).val)
      (fun k => corners (a k))
  exact ⟨cover,physicalC hc f x p z cover⟩
#print axioms coverF

abbrev matchesF (x : Obs) (a b : points212 hc f x) : Prop :=
    let q := reader215 hc f x a
    let r := reader215 hc f x b
    ∃! e : q.range ≃* r.range, ∀ z, e (q.rangeRestrict z) = r.rangeRestrict z
#print axioms matchesF

theorem carryF (x : Obs) (a b : points212 hc f x)
    (ab : reach213 hc f x a b) (ba : reach213 hc f x b a) :
    matchesF hc f x a b :=
  transportF (reader215 hc f x a) (reader215 hc f x b) (show kernel212 hc f x a = kernel212 hc f x b from
    le_antisymm (include213 hc f x ab) (include213 hc f x ba))
#print axioms carryF

/-- Simultaneous transport along the actual pole and slot permutations.
An equality of points or an action on the whole target is not assumed. -/
theorem orbitsF (x : Obs) (u : Dart → points212 hc f x)
    (pole : ∀ d, reach213 hc f x (u d) (u (pole214 d)))
    (turn : ∀ v s, reach213 hc f x (u (incidentDart v s))
      (u (incidentDart v (turn214 s)))) (v : Vertex) (s : Slot) :
    let a := u (incidentDart v s)
    ∀ b, b = u (pole214 (incidentDart v s)) ∨ (∃ t, b = u (incidentDart v t)) →
      matchesF hc f x a b := by
  intro a b hb
  rcases hb with rfl|⟨t,rfl⟩
  · apply carryF hc f x _ _ (pole (incidentDart v s))
    have back := pole (pole214 (incidentDart v s))
    rw [show pole214 (pole214 (incidentDart v s)) = incidentDart v s from dartTwice _] at back
    exact back
  exact carryF hc f x _ _ (ringF hc f x u v (turn v) s t) (ringF hc f x u v (turn v) t s)
#print axioms orbitsF

/-- Return a power to its source image along a word-preserving transport. -/
theorem powerF {G B C : Type*} [Group G] [Group B] [Group C]
    (q : G →* B) (r : G →* C) (e : q.range ≃* r.range)
    (ev : ∀ z, e (q.rangeRestrict z) = r.rangeRestrict z) (z : G) (n : ℕ) :
    (e.symm ((r.rangeRestrict z)^n)).val = (q z)^n := by
  calc
    _ = ((q.rangeRestrict z)^n).val := by rw [map_pow e.symm,← ev,e.symm_apply_apply]
    _ = (q z)^n := rfl
#print axioms powerF


/-- The fibres are allowed to vary with the dart. Each returned reading
is computed by the unique map on the image. -/
abbrev returnsF (x : Obs) (u : Dart → points212 hc f x) (v : Vertex) (s : Slot) : Prop :=
    let a := u (incidentDart v s)
    let q := reader215 hc f x a
    ∀ b, b = u (pole214 (incidentDart v s)) ∨ (∃ t, b = u (incidentDart v t)) →
      let r := reader215 hc f x b
      ∃ e : q.range ≃* r.range, ∀ z n, (e.symm ((r.rangeRestrict z)^ (n : ℕ))).val = (q z)^n
#print axioms returnsF

theorem returnF (x : Obs) (u : Dart → points212 hc f x)
    (pole : ∀ d, reach213 hc f x (u d) (u (pole214 d)))
    (turn : ∀ v s, reach213 hc f x (u (incidentDart v s))
      (u (incidentDart v (turn214 s)))) (v : Vertex) (s : Slot) :
    returnsF hc f x u v s := by
  let a := u (incidentDart v s)
  let q := reader215 hc f x a
  change ∀ b, b = u (pole214 (incidentDart v s)) ∨ (∃ t, b = u (incidentDart v t)) →
      let r := reader215 hc f x b
      ∃ e : q.range ≃* r.range, ∀ z n, (e.symm ((r.rangeRestrict z)^ (n : ℕ))).val = (q z)^n
  intro b hb r
  obtain ⟨e,ev,_⟩ := orbitsF hc f x u pole turn v s b hb
  exact ⟨e,powerF q r e ev⟩
#print axioms returnF

/-- Two- and five-term products of readings returned by image transport.
A vanishing product requires an independent argument. -/
theorem productsF {G : Type*} [Group G] (z : G) (s : Slot)
    (opposite : G) (around : Slot → G) (b : opposite = z) (a : ∀ t, around t = z) :
    z * opposite = z^2 ∧
    around s * around (turn214 s) * around (turn214 (turn214 s)) *
      around (turn214 (turn214 (turn214 s))) *
      around (turn214 (turn214 (turn214 (turn214 s)))) = z^5 := by
  simp only [b,a,pow_succ,pow_zero,one_mul,and_self]
#print axioms productsF

theorem residueF {G : Type*} [Group G] (z : G) (p : ℕ) (hp : p.Prime)
    (d : p ∣ orderOf z) :
    (p ≠ 2 → z^2 ≠ 1) ∧ (p ≠ 5 → z^5 ≠ 1) ∧ (z^2 ≠ 1 ∨ z^5 ≠ 1) := by
  have survive (n : ℕ) (hn : n.Prime) (diff : p ≠ n) (kill : z^n = 1) : False :=
    ((Nat.dvd_prime hn).mp (dvd_trans d (orderOf_dvd_iff_pow_eq_one.mpr kill))).elim
      hp.ne_one diff
  have two := survive 2 Nat.prime_two
  have five := survive 5 (by decide)
  refine ⟨two,five,?_⟩
  by_cases h : p = 2
  · exact Or.inr (five (by omega))
  exact Or.inl (two h)
#print axioms residueF

/-- No positive uniform bound is possible for an infinite-order word
unless an infinite-order component is already present. -/
abbrev dividesF (x : Obs) (z : joint199 hc f x.le x.root) (n : ℕ) : Prop :=
    ∀ a, ∀ b : SitesS hc f x a, orderOf (componentS hc f x a b z) ∣ n
#print axioms dividesF

theorem clockF (x : Obs) (z : joint199 hc f x.le x.root) (n : ℕ) :
    z^n = 1 ↔ dividesF hc f x z n := by
  constructor
  · intro e a b
    apply (orderC (componentS hc f x a b) z n).mp
    rw [e,map_one]
  intro h
  apply inj208 hc f x.le x.root
  rw [map_one]
  funext a b
  exact (orderC (componentS hc f x a b) z n).mpr (h a b)
#print axioms clockF

abbrev boundedF (x : Obs) (z : joint199 hc f x.le x.root) (n : ℕ) : Prop :=
    ∀ a, ∀ b : SitesS hc f x a,
      0 < orderOf (componentS hc f x a b z) ∧ orderOf (componentS hc f x a b z) ≤ n
#print axioms boundedF

theorem boundF (x : Obs) (z : joint199 hc f x.le x.root) :
    IsOfFinOrder z ↔ ∃ n : ℕ, boundedF hc f x z n := by
  constructor
  · intro fin
    obtain ⟨n,pos,k⟩ := isOfFinOrder_iff_pow_eq_one.mp fin
    refine ⟨n,?_⟩
    intro a b
    have d := (clockF hc f x z n).mp k a b
    exact ⟨Nat.pos_of_dvd_of_pos d pos,Nat.le_of_dvd pos d⟩
  rintro ⟨n,cap⟩
  refine isOfFinOrder_iff_pow_eq_one.mpr ⟨n.factorial,Nat.factorial_pos n,?_⟩
  apply (clockF hc f x z _).mpr
  intro a b
  exact Nat.dvd_factorial (cap a b).1 (cap a b).2
#print axioms boundF

/-- Each factorial test kills all previous bounded components and
forces a genuinely new positive period when all readings are torsion. -/
abbrev newPeriodF (x : Obs) (z : joint199 hc f x.le x.root) (n : ℕ) : Prop :=
    (∀ a, ∀ b : SitesS hc f x a, orderOf (componentS hc f x a b z) ≤ n →
      componentS hc f x a b (z ^ n.factorial) = 1) ∧
    ∃ a, ∃ b : SitesS hc f x a, n < orderOf (componentS hc f x a b z) ∧
      componentS hc f x a b (z ^ n.factorial) ≠ 1
#print axioms newPeriodF

abbrev localTorsionF (x : Obs) (z : joint199 hc f x.le x.root) : Prop :=
    ∀ a, ∀ b : SitesS hc f x a, IsOfFinOrder (componentS hc f x a b z)
#print axioms localTorsionF

theorem freshF (x : Obs) (z : joint199 hc f x.le x.root) (inf : ¬ IsOfFinOrder z)
    (finite : localTorsionF hc f x z)
    (n : ℕ) :
    newPeriodF hc f x z n := by
  have kill (a) (b : SitesS hc f x a) (le : orderOf (componentS hc f x a b z) ≤ n) :
      componentS hc f x a b (z ^ n.factorial) = 1 :=
    (orderC _ z _).mpr (Nat.dvd_factorial (finite a b).orderOf_pos le)
  refine ⟨kill,?_⟩
  by_contra none
  apply inf
  refine isOfFinOrder_iff_pow_eq_one.mpr ⟨n.factorial,Nat.factorial_pos n,?_⟩
  apply (clockF hc f x z _).mpr
  intro a b
  apply (orderC _ z _).mp
  by_contra ne
  exact none ⟨a,b,lt_of_not_ge (fun le => ne (kill a b le)),ne⟩
#print axioms freshF

section Profiles
variable {G B : Type*} [Group G] [Group B] (q : G →* B)

/-- A discrete topology on the joint values, pulled back without
quotienting the observed group or discarding its witnesses. -/
abbrev topologyF : TopologicalSpace G := TopologicalSpace.induced q ⊥
#print axioms topologyF

theorem groupF : @IsTopologicalGroup G (topologyF q) _ := by
  letI : TopologicalSpace B := ⊥
  letI : DiscreteTopology B := ⟨rfl⟩
  exact topologicalGroup_induced q
#print axioms groupF

theorem compactF (S : Set G) : @IsCompact G (topologyF q) S ↔ (q '' S).Finite := by
  letI : TopologicalSpace B := ⊥
  letI : DiscreteTopology B := ⟨rfl⟩
  letI := topologyF q
  have ind : Topology.IsInducing q := ⟨rfl⟩
  exact ind.isCompact_iff.trans isCompact_iff_finite
#print axioms compactF

/-- For finitely generated abelian sources, compactness of even one
positive-power coset is equivalent to finiteness of the whole image. -/
theorem sheetF [Group.FG G] (ab : ∀ a b : G, a*b = b*a)
    (p : ℕ) (pos : 0 < p) (z : G) :
    @IsCompact G (topologyF q) (sheetN p z) ↔ Finite q.range := by
  rw [compactF]
  constructor
  · intro h
    apply rangeFinite216 q ab
    intro a
    by_contra inf
    let t : ℕ → ↥(q '' sheetN p z) := fun n =>
      ⟨q ((a^n)^p * z), (a^n)^p * z, ⟨a^n,rfl⟩,rfl⟩
    have inj : Function.Injective t := by
      intro i j e
      have eq : q ((a^i)^p * z) = q ((a^j)^p * z) := congrArg Subtype.val e
      rw [map_mul,map_mul,← pow_mul,← pow_mul,map_pow,map_pow] at eq
      exact Nat.eq_of_mul_eq_mul_right pos
        (injective_pow_iff_not_isOfFinOrder.mpr inf (mul_right_cancel eq))
    letI : Finite (↥(q '' sheetN p z)) := h.to_subtype
    exact (not_finite_iff_infinite.mpr (inferInstance : Infinite ℕ)) (Finite.of_injective t inj)
  intro fin
  have small : (Set.range q).Finite := Set.finite_coe_iff.mp fin
  exact small.subset (Set.image_subset_range _ _)
#print axioms sheetF

variable {I : Type*} {H : I → Type*} [∀ i, Group (H i)] (r : ∀ i, G →* H i)

def profileF : G →* (∀ i, H i) where
  toFun x i := r i x
  map_one' := funext fun i => map_one (r i)
  map_mul' x y := funext fun i => map_mul (r i) x y
#print axioms profileF

theorem compareF :
    @Continuous G G (topologyF (profileF r)) (topologyW (fun i => (r i).ker)) id := by
  apply (@continuous_def G G (topologyF (profileF r)) (topologyW (fun i => (r i).ker)) id).mpr
  intro U op
  refine ⟨profileF r '' U, trivial,?_⟩
  ext x
  constructor
  · rintro ⟨a,ha,e⟩
    exact op a ha x (fun i hx => (congrFun e i).trans hx)
  exact fun hx => ⟨x,hx,rfl⟩
#print axioms compareF

theorem kernelsF (i : I) :
    @IsOpen G (topologyF (profileF r)) ((r i).ker : Set G) ∧
    @IsClosed G (topologyF (profileF r)) ((r i).ker : Set G) := by
  letI := topologyF (profileF r)
  exact ⟨⟨{y : ∀ j, H j | y i = 1},trivial,rfl⟩,
    ⟨⟨{y : ∀ j, H j | ¬ y i = 1},trivial,rfl⟩⟩⟩
#print axioms kernelsF

theorem reverseF (back :
    @Continuous G G (topologyW (fun i => (r i).ker)) (topologyF (profileF r)) id)
    (i : I) (x : G) : r i x = 1 := by
  have e : ((r i).ker : Set G) = Set.univ := unitOpenS (fun j => (r j).ker) _
    ((@continuous_def G G (topologyW (fun j => (r j).ker)) (topologyF (profileF r)) id).mp
      back _ (kernelsF r i).1) (r i).ker.one_mem
  change x ∈ ((r i).ker : Set G)
  rw [e]
  exact Set.mem_univ x
#print axioms reverseF
end Profiles

abbrev compactCriterionF (x : Obs) (p : ℕ) (z : joint199 hc f x.le x.root) : Prop :=
    let q := profileF (fun a : externalT hc f x p z => reader215 hc f x a.val)
    (@IsCompact _ (topologyF q) (sheetN p z) ↔ Finite q.range) ∧
    (Finite q.range → ∃ w ∈ sheetN p z, ∀ a, w ∈ probeT hc f x p z a)
#print axioms compactCriterionF

theorem externalF (x : Obs) (p : ℕ) (hp : p.Prime) (z : joint199 hc f x.le x.root) :
    compactCriterionF hc f x p z := by
  let q := profileF (fun a : externalT hc f x p z => reader215 hc f x a.val)
  letI := fg216 hc f x
  letI := topologyF q
  change (@IsCompact _ (topologyF q) (sheetN p z) ↔ Finite q.range) ∧
    (Finite q.range → ∃ w ∈ sheetN p z, ∀ a, w ∈ probeT hc f x p z a)
  have test := sheetF q (fun a b => Subtype.ext
    (commute180 (path180 hc f x.le x.root) b.val a.val)) p hp.pos z
  exact ⟨test,fun fin => compactN hc f x p hp z
    (fun a => (kernelsF (fun d : externalT hc f x p z => reader215 hc f x d.val) a).2)
    (test.mpr fin)⟩
#print axioms externalF

/-- A word with nonzero base character has no p-th root *in the
observed image*, even after any power prime to p. -/
abbrev failsRootF (x : Obs) (p : ℕ) (k : ℕ)
    (y : joint199 hc f x.le x.root) : Prop :=
    reader215 hc f x (base212 hc f x) (y^p) ≠ value209 hc f x ^ k
#print axioms failsRootF

theorem noRootF (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p)
    (h : focusF hc f x p c) (k : ℕ) (free : ¬ p ∣ k)
    (y : joint199 hc f x.le x.root) :
    failsRootF hc f x p k y := by
  let q := reader215 hc f x (base212 hc f x)
  let z := seed216 hc f x
  intro eq
  have eq' : q (z^k) = q (y^p) := (map_pow q z k).trans eq.symm
  exact surviveT h.2.1 c.val c.property z h.2.2.2 free
    ((labelsF q c h.2.2.1 (z^k) (y^p) eq').trans (vanishC c (y^p) ⟨y,rfl⟩))
#print axioms noRootF

/-- A single witnessed local obstruction includes both kinds of periods.
In particular the unbounded-period alternative for a preassigned character
is not needed to find a counterwitness to the pentagon. -/
theorem obstructionF (bad : ¬ pent188 hc f i j) :
    ∃ (x : Obs) (p : ℕ) (c : charsR (joint199 hc f x.le x.root) p),
      focusF hc f x p c ∧ p ∣ orderOf (value209 hc f x) ∧
      (value209 hc f x ^ 2 ≠ 1 ∨ value209 hc f x ^ 5 ≠ 1) ∧
      inaccessibleF hc f x p ∧
      (∀ k : ℕ, ¬ p ∣ k → ∀ y, failsRootF hc f x p k y) := by
  obtain ⟨x,p,c,h⟩ := witnessF hc f bad
  have d := (pointF hc f x p c h).1
  exact ⟨x,p,c,h,d,(residueF _ p h.2.1 d).2.2,missingF hc f x p c h,noRootF hc f x p c h⟩
#print axioms obstructionF

/-- The only powers requested are the two lengths of the physical cycles.
At p=2 use five, at p=5 use two, otherwise either. The root is local. -/
def testF : Prop :=
  ∀ x : Obs, scan hc f x = x → ∀ p : ℕ, p.Prime →
    p ∣ orderOf (value209 hc f x) →
    p ∣ Nat.card (CategoryTheory.Aut (𝟙 (prefix158 (source158 hc f) x.s x.t x.le))) →
    ∃ k : ℕ, (k = 2 ∨ k = 5) ∧ ¬ p ∣ k ∧
      ∃ y : joint199 hc f x.le x.root,
        reader215 hc f x (base212 hc f x) (y^p) = value209 hc f x ^ k
#print axioms testF

theorem pentF : testF (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  constructor
  · intro t
    by_contra bad
    obtain ⟨x,p,c,h,d,_,_,no⟩ := obstructionF hc f bad
    obtain ⟨k,_,free,y,eq⟩ := t x h.1 p h.2.1 d (epiF hc f x p c h)
    exact no k free y eq
  intro ok x _ p hp d _
  rw [(observe209 hc f).mp ok x,orderOf_one] at d
  exact (hp.ne_one (Nat.eq_one_of_dvd_one d)).elim
#print axioms pentF

theorem exactF : testF (i := i) (j := j) hc f ↔ absentS (i := i) (j := j) hc f :=
  (pentF hc f).trans ((exactS hc f).trans ((criterionW hc f).trans (exactW hc f))).symm
#print axioms exactF

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allF (d : testF (i := i) (j := j) hc f)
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
  exact allS hc f h r ((exactF hc f).mp d) F
#print axioms allF


theorem unitPeriodF {G B : Type*} [Group G] [Group B] (q : G →* B) (z : G) (u : z = 1) :
    ¬ 2 ∣ orderOf (q z) := by
  rw [u,map_one,orderOf_one]
  decide
#print axioms unitPeriodF

/-- An unbounded sequence of distinct labels preserved by all paths
rules out a cofinal family indexed by darts. -/
abbrev uncoveredF (x : Obs) (z : joint199 hc f x.le x.root) : Prop :=
    (∃ a : Fin 61 → externalT hc f x 2 z, ∀ i j, i < j →
      ¬ reach213 hc f x (a i).val (a j).val) ∧ ¬ cofinalC hc f x 2 z
#print axioms uncoveredF

theorem noCoverF (x : Obs) (z : joint199 hc f x.le x.root) (u : z = 1)
    (label : points212 hc f x → ℕ)
    (rigid : ∀ a b, reach213 hc f x a b → label a = label b)
    (point : ℕ → points212 hc f x)
    (base : label (base212 hc f x) = 0)
    (read : ∀ n, label (point n) = n + 1) :
    uncoveredF hc f x z := by
  have valid (n : ℕ) : point n ≠ base212 hc f x ∧
      ¬ 2 ∣ orderOf (reader215 hc f x (point n) z) := by
    refine ⟨fun e => Nat.succ_ne_zero n ((read n).symm.trans ((congrArg label e).trans base)),?_⟩
    exact unitPeriodF (reader215 hc f x (point n)) z u
  let a : Fin 61 → externalT hc f x 2 z := fun i => ⟨point i.val,valid i.val⟩
  refine ⟨⟨a,?_⟩,?_⟩
  · intro i j lt r
    have e := rigid (point i.val) (point j.val) r
    rw [read,read] at e
    exact Nat.ne_of_lt lt (Nat.succ.inj e)
  rintro ⟨w,cover⟩
  choose d b e h using (fun i : Fin 61 => cover (a i))
  have value (i : Fin 61) : label (w (d i)) = i.val + 1 :=
    (congrArg label (e i)).trans ((rigid _ _ (h i)).trans (read i.val))
  have inj : Function.Injective d := by
    intro i j eq
    have y := value i
    rw [eq,value j] at y
    exact Fin.ext (Nat.succ.inj y.symm)
  have k := Fintype.card_le_of_injective d inj
  rw [Fintype.card_fin,vertex_card] at k
  omega
#print axioms noCoverF


/-- The statement is packaged before instantiating the large diagram so
type checking the example never needs to normalize an actual rotation. -/
def missedF (x : Obs) : Prop :=
  pent188 hc f i j ∧
  uncoveredF hc f x (seed216 hc f x)
#print axioms missedF

theorem unitF (x : Obs) (ok : pent188 hc f i j) : seed216 hc f x = 1 := by
  have sub : joint199 hc f x.le x.root ≤ ⊥ :=
    le_of_eq ((allRoots199 hc f).mp ok x.lo x.hi x.le x.root)
  exact Subtype.ext (Subgroup.mem_bot.mp (sub (seed216 hc f x).property))
#print axioms unitF

theorem assembleF (x : Obs) (ok : pent188 hc f i j) (u : seed216 hc f x = 1)
    (label : Index (K x.s) → ℕ)
    (rigid : ∀ {F G : Pseudofunctor (Index (K x.s)) E} (p : F ⟶ G) {a b : Index (K x.s)},
      Relation.ReflTransGen (link176 p) a b → label a = label b)
    (point : ℕ → Index (K x.s))
    (hit : ∀ n, point n ∈ core176 (((observe (path159 hc f x.root x.le)).app x.extensionObj).hom))
    (base : label x.pointObj = 0) (read : ∀ n, label (point n) = n + 1) :
    missedF hc f x :=
  ⟨ok,noCoverF hc f x (seed216 hc f x) u (fun b => label b.val)
    (fun _ _ h => rigid (((observe (path159 hc f x.root x.le)).app x.extensionObj).hom) h) (fun n => ⟨point n,hit n⟩) base read⟩
#print axioms assembleF

end Compare

section Discrete
set_option backward.isDefEq.respectTransparency false
open Opposite
open KUOS.Architecture.DependentOriginationEtaV6 (densityPost)
open KUOS.Architecture.DependentOriginationEtaV43 (atObject)
open KUOS.Architecture.DependentOriginationEtaV57 (chain carry)
open KUOS.Architecture.DependentOriginationEtaV141 (AdmissibleOnly recoverContext)
open KUOS.Architecture.DependentOriginationEtaV193 (flip193 shift193 actualPent193)

/-- Pull a scalar back across two equivalences, evaluated at the given
point. Surjectivity of evaluation on arbitrary component cells is not used. -/
theorem supportF {X Y : Type*} [Bicategory X] [Bicategory Y]
    {F G D : Pseudofunctor X Y} (p : F ⟶ G) (hp : invertible180 p)
    (e : Bicategory.Equivalence G D) (z : CategoryTheory.Aut (𝟙 D))
    (x : X) (ne : z.hom.as.app x ≠ 𝟙 _) : x ∈ core176 p := by
  obtain ⟨a,rfl⟩ := hp
  let R := Bicategory.postcomp F e.hom
  let S := Bicategory.postcomp F (𝟙 D)
  letI : R.IsEquivalence := (densityPost F (flip193 e)).isEquivalence_functor
  letI : S.IsEquivalence := (densityPost F (Bicategory.Equivalence.id D)).isEquivalence_functor
  let T := R ⋙ S
  letI : T.IsEquivalence := inferInstanceAs (R ⋙ S).IsEquivalence
  let b := chain a e
  let w : T.obj a.hom ≅ T.obj a.hom := Bicategory.whiskerLeftIso b.hom z
  by_contra out
  have h := outside177 a.hom (T.preimageIso w) x out
  have k : w.hom.as.app x = 𝟙 _ := by
    have u : T.map (T.preimage w.hom) = w.hom := T.map_preimage _
    have l := congrArg (fun m => m.as.app x) u
    change ((T.preimage w.hom).as.app x ▷ e.hom.app x) ▷ (𝟙 (D.obj x)) =
      w.hom.as.app x at l
    change (T.preimage w.hom).as.app x = 𝟙 _ at h
    rw [h,Bicategory.id_whiskerRight,Bicategory.id_whiskerRight] at l
    exact l.symm
  let c : CategoryTheory.Aut ((𝟙 (D.obj x))) :=
    ⟨z.hom.as.app x,z.inv.as.app x,congrArg (fun m => m.as.app x) z.hom_inv_id,
      congrArg (fun m => m.as.app x) z.inv_hom_id⟩
  have eq : c = 1 := by
    apply faithful192 (b.hom.app x) ⟨atObject b x,rfl⟩ ((𝟙 (D.obj x)))
    rw [map_one]
    exact Iso.ext k
  exact ne (congrArg Iso.hom eq)
#print axioms supportF

abbrev SiteF := Discrete ℕ
#print axioms SiteF

local notation "JF" => (⊥ : GrothendieckTopology SiteF)

def diagramF : Pseudofunctor (Index SiteF) Cat.{0,0} :=
  ((Functor.const (SiteFᵒᵖ)ᵒᵖ).obj (Cat.of (SingleObj (Multiplicative ℤ)))).toPseudofunctor'
#print axioms diagramF

def shiftF : CategoryTheory.Aut (𝟙 diagramF) :=
  Pseudofunctor.StrongTrans.isoMk (fun _ => Cat.Hom.isoMk shift193) (by
    intro i j a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    change (0 : ℤ) + 0 + 1 = 1 + (0 + 0)
    decide)
#print axioms shiftF

def sampleF : AdmissibleOnly JF Cat.{0,0} :=
  ⟨diagramF,fun _ => DependentOriginationEtaV4.isStackBot _⟩
#print axioms sampleF

def extF := directExtension JF Cat.{0,0} catComplete sampleF
#print axioms extF

def sitesF (_ : ℕ) : GrothendieckTopology SiteF := ⊥
#print axioms sitesF

def stepF (n : ℕ) : Change (sitesF n) (sitesF (n+1)) Cat.{0,0} :=
  stay JF Cat.{0,0}
#print axioms stepF

theorem compositeF (n : ℕ) :
    prefix158 (site158 (J := sitesF) stepF) 0 n (Nat.zero_le n) = stay JF Cat.{0,0} := by
  induction n with
  | zero => exact start158 _ 0
  | succ n ih =>
    rw [prefix158,dif_pos (Nat.zero_le n)]
    exact (joinRight _).trans ih
#print axioms compositeF

local notation "CC" => catComplete
local notation "RootF" => DependentOriginationEtaV158.Bracket
theorem coreF {n : ℕ} (r : RootF 0 n) (x : Index SiteF) :
    x ∈ core176 (((observe (path159 (J := sitesF) CC stepF r (Nat.zero_le n))).app extF).hom) := by
  let V := (InducedBicategory.forget (F := fun x : Subtype
    (fun D : Pseudofunctor (Index SiteF) Cat.{0,0} => admissible D JF) => x.val)).toPseudofunctor
  let p := path159 (J := sitesF) CC stepF r (Nat.zero_le n)
  have hp : invertible180 p := path180 (J := sitesF) CC stepF (Nat.zero_le n) r
  have hi : invertible180 (((observe p).app extF).hom) := by
    obtain ⟨e,he⟩ := hp
    exact ⟨carry V (atObject (postEquiv e (restriction JF Cat.{0,0})) extF),
      by rw [← he,DependentOriginationEtaV57.carryHom]; rfl⟩
  have eqv : Nonempty (Bicategory.Equivalence (((restriction JF Cat.{0,0}).obj
    ((trSite CC (prefix158 (site158 (J := sitesF) stepF) 0 n (Nat.zero_le n))).obj extF)).val)
    diagramF) := by
    rw [compositeF]
    let e := carry V (carry (restriction JF Cat.{0,0}) (atObject (transferUnit JF Cat.{0,0} CC) extF))
    let t := carry V (recoverContext JF Cat.{0,0} (supply JF Cat.{0,0} CC) sampleF)
    exact ⟨flip193 (chain (flip193 t) e)⟩
  obtain ⟨e⟩ := eqv
  apply supportF _ hi e shiftF x
  intro h
  have k := congrArg (fun t => t.toNatTrans.app (SingleObj.star (Multiplicative ℤ))) h
  exact one_ne_zero (show (1 : ℤ) = 0 from k)
#print axioms coreF

def labelF (x : Index SiteF) : ℕ := x.as.unop.unop.as
#print axioms labelF

theorem discreteF {Y : Type*} [Bicategory Y] {F G : Pseudofunctor (Index SiteF) Y}
    (p : F ⟶ G) {a b : Index SiteF} (h : Relation.ReflTransGen (link176 p) a b) :
    labelF a = labelF b := by
  induction h with
  | refl => rfl
  | tail _ step ih =>
    rcases step with ⟨l,_⟩|⟨l,_⟩
    · exact ih.trans (Discrete.eq_of_hom l.as.unop.unop)
    exact ih.trans (Discrete.eq_of_hom l.as.unop.unop).symm
#print axioms discreteF

def rootF : RootF 0 4 := .fork (.fork (.fork (.tip 0) (.tip 1)) (.tip 2)) (.tip 3)
#print axioms rootF

def obsF : Sample209 (J := sitesF) CC stepF 0 4 where
  s := 0
  t := 4
  lo := le_rfl
  hi := le_rfl
  le := Nat.zero_le 4
  root := rootF
  seed := based199 (J := sitesF) CC stepF (Nat.zero_le 4) rootF (.tip 0) (.tip 1) (.tip 2) (.tip 3)
  actual := ⟨1,2,3,.tip 0,.tip 1,.tip 2,.tip 3,rfl⟩
  extensionObj := extF
  pointObj := ⟨op (op (Discrete.mk 0))⟩
  residual := coreF rootF _
#print axioms obsF

theorem coherentF : pent188 (J := sitesF) CC stepF 0 4 :=
  actualPent193 (K := fun _ => SiteF) CC stepF
#print axioms coherentF

def indexF (n : ℕ) : Index SiteF := ⟨op (op (Discrete.mk (n+1)))⟩
#print axioms indexF

set_option maxHeartbeats 1700000

theorem sampleCoreF (x : Sample209 (J := sitesF) CC stepF 0 4)
    (hs : x.s = 0) (he : x.extensionObj = extF) (a : Index SiteF) :
    a ∈ core176 (((observe (path159 (J := sitesF) CC stepF x.root x.le)).app x.extensionObj).hom) := by
  cases x with
  | mk s t lo hi le r g hg e b u =>
    change s = 0 at hs
    subst s
    change e = extF at he
    subst e
    exact coreF r a
#print axioms sampleCoreF

/-- Actual counterexample to an unconditional mutual-pair or Dart cover
theorem. The pentagon holds and every seed is trivial. -/
theorem counterF : missedF (J := sitesF) CC stepF obsF :=
  assembleF (J := sitesF) CC stepF obsF coherentF
    (unitF (J := sitesF) CC stepF obsF coherentF) labelF
    (@discreteF Cat.{0,0} _) indexF
    (fun n => sampleCoreF obsF rfl rfl (indexF n)) rfl (fun _ => rfl)
#print axioms counterF

end Discrete
end
end KUOS.Architecture.DependentOriginationEtaPrimeFocus
