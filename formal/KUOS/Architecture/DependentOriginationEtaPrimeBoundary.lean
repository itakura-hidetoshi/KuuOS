import KUOS.Architecture.DependentOriginationEtaPrimeWeight

/-! Five-block boundaries in the actual rotation diagram. The two external
faces are discharged only on shorter intervals. No global pentagon premise.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeBoundary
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


theorem cancelPB {A : Type*} [Group A] (ab : ∀ a b : A, a*b = b*a)
    {p q r s : A} {x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 x16 x17 x18 x19 x20 : A}
    (h0 : x1*x0*p = x4*x3*x2)
    (h1 : x6*x5*q = x9*x8*x7)
    (h2 : x10*x3*r = x13*x12*x11)
    (h3 : x14*x1*s = x16*x6*x15)
    (h4 : x11*x2 = x18*x7*x17)
    (h5 : x16*x9 = x20*x13*x19)
    (h6 : x15*x0 = x5*x17)
    (h7 : x19*x8 = x12*x18)
    (h8 : x20*x10 = x14*x4) :
    p*r = q*s := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  let z := x0*x1*x2*x3*x4*x5*x6*x7*x8*x9*x10*x11*x12*x13*x14*x15*x16*x17*x18*x19*x20
  have e : p*r*z = q*s*z := by
    calc
      _ = (x1*x0*p) *
        (x9*x8*x7) *
        (x10*x3*r) *
        (x16*x6*x15) *
        (x11*x2) *
        (x20*x13*x19) *
        (x5*x17) *
        (x12*x18) *
        (x14*x4) := by unfold z; ac_rfl
      _ = (x4*x3*x2) *
        (x6*x5*q) *
        (x13*x12*x11) *
        (x14*x1*s) *
        (x18*x7*x17) *
        (x16*x9) *
        (x15*x0) *
        (x19*x8) *
        (x20*x10) := by
        rw [h0,← h1,h2,← h3,h4,← h5,← h6,← h7,← h8]
      _ = _ := by unfold z; ac_rfl
  exact mul_right_cancel e
#print axioms cancelPB

/-- Abstract five-window incidence data. No realization by based199 is asserted. -/
def rowPB {A : Type*} (a b : A) (k : Fin 4) : A :=
  if k = 0 ∨ k = 1 then a else b
#print axioms rowPB

theorem modelPB {A : Type*} [Group A]
    (a b c d e : A) :
    ∃ u v w y z : Fin 4 → A,
      u 1 = w 0 ∧ u 2 = y 0 ∧ u 3 = z 0 ∧ v 2 = y 1 ∧ v 3 = z 1 ∧ w 3 = z 2 ∧
      u 0 = a ∧ u 2 = b ∧ v 0 = c ∧ w 2 = d ∧ y 2 = e ∧
      u 0 * u 2 = u 1 * u 3 ∧ v 0 * v 2 = v 1 * v 3 ∧
      w 0 * w 2 = w 1 * w 3 ∧ y 0 * y 2 = y 1 * y 3 ∧ z 0 * z 2 = z 1 * z 3 := by
  exact ⟨rowPB a b,rowPB c b,rowPB a d,rowPB b e,rowPB b d,
    rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩
#print axioms modelPB

section Edges
variable (le : i ≤ j) (r : Br i j)
def edgePB {x y : Br i j} (s : Spin161 x y) : CategoryTheory.Aut (path159 hc f r le) :=
  defect165 hc f le r s
#print axioms edgePB
local notation "D" => edgePB hc f le r
local notation "L" => spinLink161 hc f

theorem squarePB {o p q t : Br i j} (a : Spin161 o p) (b : Spin161 p t)
    (c : Spin161 o q) (d : Spin161 q t)
    (h : linkChain (L a) (L b) = linkChain (L c) (L d)) :
    D b * D a = D d * D c := by
  have e {x y : Br i j} (u : Spin161 x y) :
      spin161 hc f le u = frame183 (shift159 hc f x le) (shift159 hc f y le) (L u) := rfl
  have z : spin161 hc f le a ≪≫ spin161 hc f le b =
      spin161 hc f le c ≪≫ spin161 hc f le d := by
    rw [e a,e b,e c,e d,chain183,chain183,h]
  change D a ≪≫ D b = D c ≪≫ D d
  apply Iso.ext
  have g := congrArg Iso.hom z
  simp only [Iso.trans_hom] at g
  simp [edgePB,defect165,reassoc_of% g]
#print axioms squarePB

theorem sidePB {o p q t u : Br i j} (a : Spin161 o p) (b : Spin161 p t)
    (c : Spin161 o q) (d : Spin161 q u) (e : Spin161 u t)
    (h : linkChain (L a) (L b) = linkChain (L c) (linkChain (L d) (L e))) :
    D b * D a = D e * D d * D c := by
  have f₁ {x y : Br i j} (s : Spin161 x y) :
      spin161 hc f le s = frame183 (shift159 hc f x le) (shift159 hc f y le) (L s) := rfl
  have z : spin161 hc f le a ≪≫ spin161 hc f le b =
      spin161 hc f le c ≪≫ spin161 hc f le d ≪≫ spin161 hc f le e := by
    rw [f₁ a,f₁ b,f₁ c,f₁ d,f₁ e,chain183,chain183,chain183,h]
  change D a ≪≫ D b = D c ≪≫ D d ≪≫ D e
  apply Iso.ext
  have g := congrArg Iso.hom z
  simp only [Iso.trans_hom] at g
  simp [edgePB,defect165,reassoc_of% g]
#print axioms sidePB

theorem diagramPB {C : Type*} [Category C] {o p q u t v : C}
    (s : o ≅ v) (x : p ≅ v) (y : q ≅ v) (z : u ≅ v) (w : t ≅ v)
    (a : o ≅ p) (b : p ≅ t) (c : o ≅ q) (d : q ≅ u) (e : u ≅ t) :
    move192 s.symm ((c ≪≫ d ≪≫ e) ≪≫ (a ≪≫ b).symm) ≪≫
      (s.symm ≪≫ a ≪≫ x) ≪≫ (x.symm ≪≫ b ≪≫ w) =
    (s.symm ≪≫ c ≪≫ y) ≪≫ (y.symm ≪≫ d ≪≫ z) ≪≫ (z.symm ≪≫ e ≪≫ w) := by
  apply Iso.ext
  simp [move192]
#print axioms diagramPB

theorem facePB {k l m : ℕ} (a : Br i k) (b : Br k l) (c : Br l m) (d : Br m j) :
    D (.top a b (.fork c d)) * D (.top (.fork a b) c d) * based199 hc f le r a b c d =
    D (.right a (.top b c d)) * D (.top a (.fork b c) d) * D (.left (.top a b c) d) := by
  exact diagramPB
    (route165 hc f le (.fork (.fork (.fork a b) c) d) r)
    (route165 hc f le (.fork (.fork a b) (.fork c d)) r)
    (route165 hc f le (.fork (.fork a (.fork b c)) d) r)
    (route165 hc f le (.fork a (.fork (.fork b c) d)) r)
    (route165 hc f le (.fork a (.fork b (.fork c d))) r)
    (spin161 hc f le (.top (.fork a b) c d)) (spin161 hc f le (.top a b (.fork c d)))
    (spin161 hc f le (.left (.top a b c) d)) (spin161 hc f le (.top a (.fork b c) d))
    (spin161 hc f le (.right a (.top b c d)))
#print axioms facePB

def shorterPB (i₀ j₀ : ℕ) : Prop :=
  ∀ {u v : ℕ}, i₀ ≤ u → v ≤ j₀ → v-u < j₀-i₀ → pent188 hc f u v
#print axioms shorterPB

theorem mapPB {k l : ℕ} {o p q t u : Br i j} (a : Spin161 o p) (b : Spin161 p t)
    (c : Spin161 o q) (d : Spin161 q u) (e : Spin161 u t)
    (h : linkChain (L a) (L b) = linkChain (L c) (linkChain (L d) (L e)))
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
  exact universal187 hc f h r (vanish188 hc f h r ok) F
#print axioms universal188
end Sites

section Cones
variable {B : Type u} [Bicategory.{v,w} B] {I : Type} [Bicategory.{0,0} I]
  (X : I → B) (r : I) (d : ∀ {i j : I}, (i ⟶ j) → (X i ⟶ X j))
  (p : ∀ i, X r ⟶ X i) (c : ∀ {i j : I} (a : i ⟶ j), p i ≫ d a ≅ p j)
  {T : B}


theorem two188 {i j : I} {a b : i ⟶ j} (η : a ⟶ b)
    (map : ∀ {s t : I} {u v : s ⟶ t}, (u ⟶ v) → (d u ⟶ d v))
    (law : (p i ◁ map η) ≫ (c b).hom = (c a).hom) (x : T ⟶ X r) :
    ((x ≫ p i) ◁ map η) ≫ (cone187 X r d p c b x).hom = (cone187 X r d p c a x).hom := by
  change ((x ≫ p i) ◁ map η) ≫ (α_ x (p i) (d b)).hom ≫ x ◁ (c b).hom =
    (α_ x (p i) (d a)).hom ≫ x ◁ (c a).hom
  rw [← Category.assoc,Bicategory.associator_naturality_right,Category.assoc,
    ← Bicategory.whiskerLeft_comp,law]
#print axioms two188

def hom188 (x y : T ⟶ X r) := { n : ∀ i, x ≫ p i ⟶ y ≫ p i //
    ∀ {i j : I} (a : i ⟶ j), (n i ▷ d a) ≫ (cone187 X r d p c a y).hom =
      (cone187 X r d p c a x).hom ≫ n j }
#print axioms hom188

def represent188 (reach : ∀ i, Nonempty (r ⟶ i)) (unit : p r ≅ 𝟙 (X r))
    (x y : T ⟶ X r) : (x ⟶ y) ≃ hom188 X r d p c x y := by
  let u (z : T ⟶ X r) := Bicategory.whiskerLeftIso z unit ≪≫ ρ_ z
  have nat (m : x ⟶ y) : (m ▷ p r) ≫ (u y).hom = (u x).hom ≫ m := by
    change (m ▷ p r) ≫ y ◁ unit.hom ≫ (ρ_ y).hom = (x ◁ unit.hom ≫ (ρ_ x).hom) ≫ m
    rw [← Category.assoc,← Bicategory.whisker_exchange,Category.assoc,
      Bicategory.rightUnitor_naturality,Category.assoc]
  refine ⟨fun m => ⟨fun i => m ▷ p i,fun a => lift187 X r d p c m a⟩,
    fun n => (u x).inv ≫ n.val r ≫ (u y).hom,?_,?_⟩
  · intro m
    change (u x).inv ≫ (m ▷ p r) ≫ (u y).hom = m
    rw [nat,Iso.inv_hom_id_assoc]
  · intro n
    apply Subtype.ext
    symm
    apply unique187 X r d p c _ n.val _ reach n.property
    apply (cancel_mono (u y).hom).mp
    rw [nat,Iso.hom_inv_id_assoc]
#print axioms represent188
end Cones

section Control
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)
variable {L : Type}
abbrev Policy188 (L : Type) := List L → Joint177 i → Set.Icc (0 : ℝ) 1
#print axioms Policy188

theorem optimum188 (S : Set (Joint177 i))
    (π : Policy188 i L → List L → Joint177 i → ℕ → ℝ)
    (test : Joint177 i → ℕ → Policy188 i L → ℝ)
    (ct : ∀ x n, Continuous (test x n))
    (feasible : ∀ x ∈ S, ∃ p, ∀ n, test x n p ≤ 0)
    (law : ∀ x ∈ S, ∀ p, (∀ n, test x n p ≤ 0) → ∀ h a,
      (∀ j, 0 ≤ π p h a j) ∧ HasSum (π p h a) 1)
    (stage : Joint177 i → Policy188 i L → ℕ → ℝ)
    (cs : ∀ x n, Continuous (fun p => stage x p n))
    (bound : ℕ → ℝ) (sum : Summable bound)
    (dom : ∀ x n p, ‖stage x p n‖ ≤ bound n) :
    ∃ (V : S → ℝ) (pick : S → Policy188 i L), ∀ x : S, (∀ n, test x n (pick x) ≤ 0) ∧
      (∀ h a, (∀ j, 0 ≤ π (pick x) h a j) ∧ HasSum (π (pick x) h a) 1) ∧
      HasSum (stage x (pick x)) (V x) ∧
      ∀ p, (∀ n, test x n p ≤ 0) → V x ≤ ∑' n, stage x p n := by
  let A := fun x => {p | ∀ n, test x n p ≤ 0}
  have compact (x) : IsCompact (A x) := by
    have e : A x = ⋂ n, {p | test x n p ≤ 0} := by ext p; simp [A]
    rw [e]
    exact (isClosed_iInter fun n => isClosed_le (ct x n) continuous_const).isCompact
  apply minimum187 i S π A (fun x _ => compact x) feasible law stage
  · intro x _ p _
    exact Summable.of_norm_bounded sum (fun n => dom x n p)
  · intro x _
    exact (continuous_tsum (cs x) sum (dom x)).continuousOn
#print axioms optimum188
end Control

section Budget
open Filter Topology
open scoped Classical
variable (k : ℕ) [NeZero k] (need : ℕ → Finset (Fin k))
theorem capacity188 (cap rate : ℕ → ℕ) (initial : ℕ) :
    ∃ (alloc : ℕ → Finset (Fin k)) (bank : ℕ → ℕ),
      (∀ t, alloc t ⊆ need t ∧ (alloc t).card ≤ cap t ∧
        (alloc t).card = min (need t).card (min (cap t) (bank t + rate t))) ∧
      (∀ n, bank n + ∑ t ∈ Finset.range n, (alloc t).card =
        initial + ∑ t ∈ Finset.range n, rate t) := by
  let bank : ℕ → ℕ := Nat.rec initial (fun t b =>
    b + rate t - min (need t).card (min (cap t) (b + rate t)))
  let spend := fun t => min (need t).card (min (cap t) (bank t + rate t))
  have ex (t) : ∃ s ⊆ need t, s.card = spend t :=
    by
      obtain ⟨s,_,sub,card⟩ := fill185 (fun t => min (cap t) (bank t + rate t)) (fun _ => 0) k need t
      exact ⟨s,sub,by simpa [budget182,spend] using card⟩
  choose alloc sub eq using ex
  refine ⟨alloc,bank,fun t => ⟨sub t,?_,eq t⟩,?_⟩
  · rw [eq]
    exact le_trans (min_le_right _ _) (min_le_left _ _)
  · intro n
    apply revenue185 (fun t => (alloc t).card) rate bank _ n
    intro t
    change bank (t+1) + (alloc t).card = _
    rw [eq]
    change bank t + rate t - spend t + spend t = _
    exact Nat.sub_add_cancel (le_trans (min_le_right _ _) (min_le_right _ _))
#print axioms capacity188

theorem long188 (bank rate spend : ℕ → ℕ) (B : ℕ)
    (bounded : ∀ n, bank n ≤ B)
    (flow : ∀ n, bank n + ∑ t ∈ Finset.range n, spend t =
      bank 0 + ∑ t ∈ Finset.range n, rate t) :
    Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, (spend t : ℝ)) -
      ∑ t ∈ Finset.range n, (rate t : ℝ)) / n) atTop (𝓝 0) := by
  have van : Tendsto (fun n : ℕ => (B : ℝ) / n) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_natCast_atTop_atTop
  have neg := van.neg
  rw [neg_zero] at neg
  have eq (n : ℕ) : (∑ t ∈ Finset.range n, (spend t : ℝ)) -
      ∑ t ∈ Finset.range n, (rate t : ℝ) = (bank 0 : ℝ) - bank n := by
    have e := congrArg (fun a : ℕ => (a : ℝ)) (flow n)
    push_cast at e
    linarith
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le neg van
  · intro n
    simp only [eq,← neg_div]
    apply div_le_div_of_nonneg_right _ (by positivity)
    have hn : (bank n : ℝ) ≤ B := by exact_mod_cast bounded n
    linarith [Nat.cast_nonneg (α := ℝ) (bank 0)]
  · intro n
    simp only [eq]
    apply div_le_div_of_nonneg_right _ (by positivity)
    have hz : (bank 0 : ℝ) ≤ B := by exact_mod_cast bounded 0
    linarith [Nat.cast_nonneg (α := ℝ) (bank n)]
#print axioms long188

theorem balanced188 (cap rate : ℕ → ℕ) (initial : ℕ)
    (supplyBound : ∀ t, rate t ≤ min (cap t) (need t).card) :
    ∃ alloc : ℕ → Finset (Fin k),
      (∀ t, alloc t ⊆ need t ∧ (alloc t).card ≤ cap t) ∧
      Tendsto (fun n : ℕ => ((∑ t ∈ Finset.range n, ((alloc t).card : ℝ)) -
        ∑ t ∈ Finset.range n, (rate t : ℝ)) / n) atTop (𝓝 0) := by
  obtain ⟨alloc,bank,ok,flow⟩ := capacity188 k need cap rate initial
  have zero : bank 0 = initial := by simpa using flow 0
  have bound (n) : bank n ≤ initial := by
    induction n with
    | zero => exact zero.le
    | succ n ih =>
      have a := flow n
      have b := flow (n+1)
      rw [Finset.sum_range_succ,Finset.sum_range_succ] at b
      have m := (ok n).2.2
      have t := supplyBound n
      omega
  refine ⟨alloc,fun t => ⟨(ok t).1,(ok t).2.1⟩,?_⟩
  exact long188 bank rate (fun t => (alloc t).card) initial bound (by rw [zero]; exact flow)
#print axioms balanced188

end Budget
end
end KUOS.Architecture.DependentOriginationEtaV188
 :
    linkChain (L (g a)) (L (g b)) = linkChain (L (g c)) (linkChain (L (g d)) (L (g e))) := by
  simp only [edge,comp,h]
#print axioms mapPB

theorem boundaryPB {k l m n : ℕ} (a : Br i k) (b : Br k l) (c : Br l m)
    (d : Br m n) (z : Br n j) (low : shorterPB hc f i j) :
    based199 hc f le r (.fork a b) c d z * based199 hc f le r a b (.fork c d) z =
      based199 hc f le r a (.fork b c) d z * based199 hc f le r a b c (.fork d z) := by
  have ha := span158 a
  have hb := span158 b
  have hc₁ := span158 c
  have hd := span158 d
  have hz := span158 z
  have left : pent188 hc f i n := low le_rfl hz.le (by omega)
  have right : pent188 hc f k j := low ha.le le_rfl (by omega)
  have sq : squares188 hc f i j := squares189 hc f
  have p := sidePB hc f le r
      (.left (.top (.fork a b) c d) z)
      (.left (.top a b (.fork c d)) z)
      (.left (.left (.top a b c) d) z)
      (.left (.top a (.fork b c) d) z)
      (.left (.right a (.top b c d)) z)
      (mapPB hc f (.top (.fork a b) c d) (.top a b (.fork c d)) (.left (.top a b c) d)
        (.top a (.fork b c) d) (.right a (.top b c d)) (left le_rfl le_rfl a b c d)
        (fun x => .fork x z) (fun s => .left s z) (left188 hc f z)
        (fun _ => rfl) (leftChain188 hc f z))
  have q := sidePB hc f le r
      (.right a (.top (.fork b c) d z))
      (.right a (.top b c (.fork d z)))
      (.right a (.left (.top b c d) z))
      (.right a (.top b (.fork c d) z))
      (.right a (.right b (.top c d z)))
      (mapPB hc f (.top (.fork b c) d z) (.top b c (.fork d z)) (.left (.top b c d) z)
        (.top b (.fork c d) z) (.right b (.top c d z)) (right le_rfl le_rfl b c d z)
        (fun x => .fork a x) (fun s => .right a s) (right188 hc f a)
        (fun _ => rfl) (rightChain188 hc f a))
  have u := squarePB hc f le r
      (.top (.fork (.fork a b) c) d z)
      (.left (.top a b c) (.fork d z))
      (.left (.left (.top a b c) d) z)
      (.top (.fork a (.fork b c)) d z)
      ((sq le_rfl le_rfl (.fork (.fork a b) c) d z).1 (.top a b c))
  have v := squarePB hc f le r
      (.top a (.fork (.fork b c) d) z)
      (.right a (.left (.top b c d) z))
      (.left (.right a (.top b c d)) z)
      (.top a (.fork b (.fork c d)) z)
      ((sq le_rfl le_rfl a (.fork (.fork b c) d) z).2.1 (.top b c d))
  have w := squarePB hc f le r
      (.top a b (.fork (.fork c d) z))
      (.right a (.right b (.top c d z)))
      (.right (.fork a b) (.top c d z))
      (.top a b (.fork c (.fork d z)))
      ((sq le_rfl le_rfl a b (.fork (.fork c d) z)).2.2 (.top c d z))
  exact cancelPB (A := CategoryTheory.Aut (path159 hc f r le)) (fun x y => commute180 (path180 hc f le r) y x)
    (facePB hc f le r (.fork a b) c d z) (facePB hc f le r a (.fork b c) d z)
    (facePB hc f le r a b (.fork c d) z) (facePB hc f le r a b c (.fork d z))
    p q u v w
#print axioms boundaryPB

theorem incidentPB (w : Fin 4 → CategoryTheory.Aut (path159 hc f r le))
    (hw : incidentPI hc f le r w) (low : shorterPB hc f i j) :
    w 0 * w 2 = w 1 * w 3 := by
  obtain ⟨_,_,_,_,a,b,c,d,z,rfl⟩ := hw
  exact boundaryPB hc f le r a b c d z low
#print axioms incidentPB

end Edges

local notation "Joint" => joint199

theorem windowPB (x : Obs) (low : shorterPB hc f x.s x.t)
    (w : Fin 4 → Joint hc f x.le x.root) (hw : windowPO hc f x w) :
    w 0 * w 2 = w 1 * w 3 :=
  Subtype.ext (incidentPB hc f x.le x.root (fun k => (w k).val) hw low)
#print axioms windowPB

theorem pairPB (le : i ≤ j) (r : Br i j) {k l m n o : ℕ}
    (a : Br i k) (b : Br k l) (c : Br l m) (d : Br m n) (e : Br n o) (z : Br o j) :
    ∃ w v : Fin 4 → CategoryTheory.Aut (path159 hc f r le),
      incidentPI hc f le r w ∧ incidentPI hc f le r v ∧ w 3 = v 0 := by
  refine ⟨foldPI hc f le r (.fork a b) c d e z,foldPI hc f le r a b c d (.fork e z),
    ⟨l,m,n,o,.fork a b,c,d,e,z,rfl⟩,⟨k,l,m,n,a,b,c,d,.fork e z,rfl⟩,?_⟩
  unfold foldPI
  rw [if_neg (by decide : (3 : Fin 4) ≠ 0),if_neg (by decide : (3 : Fin 4) ≠ 1),
    if_neg (by decide : (3 : Fin 4) ≠ 2),if_pos rfl]
#print axioms pairPB

theorem liftPB (x : Obs) (w : Fin 4 → CategoryTheory.Aut (path159 hc f x.root x.le))
    (hw : incidentPI hc f x.le x.root w) :
    ∃ u : Fin 4 → Joint hc f x.le x.root, windowPO hc f x u ∧ ∀ k, (u k).val = w k := by
  let u : Fin 4 → Joint hc f x.le x.root :=
    fun k => ⟨w k,Subgroup.subset_closure (soundPI hc f x.le x.root w hw k)⟩
  exact ⟨u,hw,fun _ => rfl⟩
#print axioms liftPB

theorem overlapPB (x : Obs) (long : x.s+6 ≤ x.t) :
    ∃ w v : Fin 4 → Joint hc f x.le x.root,
      windowPO hc f x w ∧ windowPO hc f x v ∧ w 3 = v 0 := by
  obtain ⟨z⟩ := (generated158 (x.s+5) x.t).mpr (by omega)
  obtain ⟨w,v,hw,hv,eq⟩ := pairPB hc f x.le x.root
    (.tip x.s) (.tip (x.s+1)) (.tip (x.s+2)) (.tip (x.s+3)) (.tip (x.s+4)) z
  obtain ⟨u,hu,eu⟩ := liftPB hc f x w hw
  obtain ⟨t,ht,et⟩ := liftPB hc f x v hv
  exact ⟨u,t,hu,ht,Subtype.ext ((eu 3).trans (eq.trans (et 0).symm))⟩
#print axioms overlapPB

theorem splicePB (x : Obs) (low : shorterPB hc f x.s x.t)
    (w v : Fin 4 → Joint hc f x.le x.root)
    (hw : windowPO hc f x w) (hv : windowPO hc f x v) (e : w 3 = v 0) :
    w 0 * w 2 * v 2 = w 1 * v 1 * v 3 := by
  rw [windowPB hc f x low w hw,e,mul_assoc,windowPB hc f x low v hv,mul_assoc]
#print axioms splicePB

def trackPB (x : Obs) (a : Joint hc f x.le x.root) (n : ℕ) : Prop :=
  nearPO (kernelPO hc f x) ((seed216 hc f x)^n) a
#print axioms trackPB

theorem joinPB (x : Obs) {a b : Joint hc f x.le x.root} {n m : ℕ}
    (h : trackPB hc f x a n) (g : trackPB hc f x b m) : trackPB hc f x (a*b) (n+m) := by
  unfold trackPB
  rw [pow_add]
  exact combinePO (commH hc f x) h g
#print axioms joinPB

theorem extractPB (x : Obs) {a b : Joint hc f x.le x.root} {n m : ℕ}
    (h : trackPB hc f x a n) (g : trackPB hc f x b m)
    (eq : baseH hc f x a = baseH hc f x b) (nz : ¬ 11 ∣ n + 10*m) : rootH hc f x 11 := by
  have e := transPO (transPO h (samePO hc f x a b eq)) (symmPO g)
  have z := combinePO (commH hc f x) e (reflPO (kernelPO hc f x) ((seed216 hc f x)^(10*m)))
  rw [← pow_add,← pow_add] at z
  have d : 11 ∣ m + 10*m := ⟨m,by omega⟩
  have t := (passPW z).mpr ((powerPW hc f x _).mpr (Or.inl d))
  exact ((powerPW hc f x _).mp t).resolve_left nz
#print axioms extractPB

def phasePB (k : Fin 5) : ℕ := 4^k.val
#print axioms phasePB

theorem sidonPB : ∀ a b c d : Fin 5, a ≠ c → b ≠ d →
    (a ≠ b ∨ c ≠ d) → (a ≠ d ∨ c ≠ b) →
    ¬ 11 ∣ phasePB a + phasePB c + 10*(phasePB b + phasePB d) := by decide
#print axioms sidonPB

def spreadPB (x : Obs) (w : Fin 4 → Joint hc f x.le x.root) : Prop :=
  ∃ a b c d : Fin 5, stagePO hc f x a.val (w 0) ∧ stagePO hc f x b.val (w 1) ∧
    stagePO hc f x c.val (w 2) ∧ stagePO hc f x d.val (w 3) ∧
    a ≠ c ∧ b ≠ d ∧ (a ≠ b ∨ c ≠ d) ∧ (a ≠ d ∨ c ≠ b)
#print axioms spreadPB

theorem spreadRootPB (x : Obs) (low : shorterPB hc f x.s x.t)
    (w : Fin 4 → Joint hc f x.le x.root)
    (hw : windowPO hc f x w) (s : spreadPB hc f x w) : rootH hc f x 11 := by
  obtain ⟨a,b,c,d,u,v,y,z,h,k,l,m⟩ := s
  exact extractPB hc f x
    (joinPB hc f x (n := phasePB a) (m := phasePB c) u.2 y.2)
    (joinPB hc f x (n := phasePB b) (m := phasePB d) v.2 z.2)
    (congrArg (baseH hc f x) (windowPB hc f x low w hw)) (sidonPB a b c d h k l m)
#print axioms spreadRootPB

def mixedPB (x : Obs) (w v : Fin 4 → Joint hc f x.le x.root) : Prop :=
  ∃ a b c d e g : Fin 5,
    stagePO hc f x a.val (w 0) ∧ stagePO hc f x b.val (w 2) ∧ stagePO hc f x c.val (v 2) ∧
    stagePO hc f x d.val (w 1) ∧ stagePO hc f x e.val (v 1) ∧ stagePO hc f x g.val (v 3) ∧
    ¬ 11 ∣ phasePB a + phasePB b + phasePB c + 10*(phasePB d + phasePB e + phasePB g)
#print axioms mixedPB

theorem mixedRootPB (x : Obs) (low : shorterPB hc f x.s x.t)
    (w v : Fin 4 → Joint hc f x.le x.root)
    (hw : windowPO hc f x w) (hv : windowPO hc f x v) (e : w 3 = v 0)
    (s : mixedPB hc f x w v) : rootH hc f x 11 := by
  obtain ⟨a,b,c,d,l,g,pa,pb,pc,pd,pl,pg,nz⟩ := s
  exact extractPB hc f x
    (joinPB hc f x (m := phasePB c)
      (joinPB hc f x (n := phasePB a) (m := phasePB b) pa.2 pb.2) pc.2)
    (joinPB hc f x (m := phasePB g)
      (joinPB hc f x (n := phasePB d) (m := phasePB l) pd.2 pl.2) pg.2)
    (congrArg (baseH hc f x) (splicePB hc f x low w v hw hv e)) nz
#print axioms mixedRootPB

def testPB (x : Obs) : Prop :=
  (∃ w, windowPO hc f x w ∧ spreadPB hc f x w) ∨
  (∃ w v, windowPO hc f x w ∧ windowPO hc f x v ∧ w 3 = v 0 ∧ mixedPB hc f x w v)
#print axioms testPB

theorem rootPB (x : Obs) (low : shorterPB hc f x.s x.t)
    (t : testPB hc f x) : rootH hc f x 11 := by
  rcases t with ⟨w,hw,s⟩|⟨w,v,hw,hv,e,s⟩
  · exact spreadRootPB hc f x low w hw s
  exact mixedRootPB hc f x low w v hw hv e s
#print axioms rootPB

theorem excludePB (x : Obs) (low : shorterPB hc f x.s x.t)
    (c : charsR (Joint hc f x.le x.root) 11) (h : focusF hc f x 11 c) :
    ¬ testPB hc f x := fun t => blockedH hc f x 11 c h (rootPB hc f x low t)
#print axioms excludePB

theorem partialPB (x : Obs) (low : shorterPB hc f x.s x.t) (t : testPB hc f x)
    (v : Fin 5 → Joint hc f x.le x.root) (s : framePW hc f x v) (m : Fin 5 → ℕ) :
    solublePR (baseH hc f x) 11 (wordPW v m) :=
  solvePI hc f x 11 _ ((classifyPW hc f x v s m).mpr (Or.inr (rootPB hc f x low t)))
#print axioms partialPB

def rulePB (i₀ j₀ : ℕ) : Prop :=
  ∀ {a b : ℕ}, i₀ ≤ a → b ≤ j₀ → ∀ x : Sample209 hc f a b, scan hc f x = x →
    ∀ p, requestH hc f x p →
      testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x))
#print axioms rulePB

theorem pentPB (rule : rulePB hc f i j) : pent188 hc f i j := by
  suffices main : ∀ n : ℕ, ∀ {a b : ℕ}, i ≤ a → b ≤ j → b-a ≤ n → pent188 hc f a b from
    main (j-i) le_rfl le_rfl le_rfl
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro a b lo hi len
    by_contra bad
    obtain ⟨x,p,c,h,t⟩ := chooseH hc f bad
    rcases rule lo hi x h.1 p t with old|⟨rfl,cov|rel|test⟩
    · exact excludePI hc f x p c h old
    · exact excludePO hc f x c h cov
    · exact blockedH hc f x 11 c h (rootPW hc f x rel)
    have low : shorterPB hc f x.s x.t := by
      intro u v l r k
      have ls := x.lo
      have rt := x.hi
      exact ih (v-u) (by omega) (lo.trans (ls.trans l)) ((r.trans rt).trans hi) le_rfl
    exact excludePB hc f x low c h test
#print axioms pentPB

theorem exactPB : planPW (i := i) (j := j) hc f ↔ pent188 hc f i j := by
  refine ⟨pentPW hc f,?_⟩
  intro ok x _ p t
  exact (emptyPD hc f ok x p t).elim
#print axioms exactPB

theorem planPB (rule : rulePB hc f i j) : planPW (i := i) (j := j) hc f :=
  (exactPB hc f).mpr (pentPB hc f rule)
#print axioms planPB

variable (h : i ≤ j) (r : Br i j)
include r in
theorem allPB (d : rulePB hc f i j)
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
  exact allPW hc f h r (planPB hc f d) F
#print axioms allPB

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeBoundary
