import KUOS.Architecture.C60PhaseObservationV1
import KUOS.Architecture.DependentOriginationEtaV127

/-! Split actions for idempotent reflection, bicategorical weights and directed critical pairs.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV128
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV26 (coherent)
open KUOS.Architecture.DependentOriginationEtaV40 (stackOfEquivalence)
open KUOS.Architecture.DependentOriginationEtaV41 (liftEquiv identityOfPrecomp)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV125
open KUOS.Architecture.DependentOriginationEtaV126
open KUOS.Architecture.DependentOriginationEtaV127

set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 18000000

noncomputable section
universe u v w t l
section Actions
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
local notation "T₀" => (arbitraryMonad J).data.T
local notation "N₀" => (arbitraryMonad J).data.η
local notation "M₀" => (arbitraryMonad J).data.μ

structure Action where
  base : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}
  act : (T₀).obj base ⟶ base
  split : (N₀).app base ≫ act ≅ 𝟙 base

def actionEquiv (A : Action J) : Bicategory.Equivalence A.base ((T₀).obj A.base) :=
  liftEquiv _ A.act A.split ((constructed J).test A.base ((constructed J).out A.base))

theorem actionStack (A : Action J) : A.base.IsStack J :=
  stackOfEquivalence J _ _ (actionEquiv J A) ((constructed J).out A.base).property

def chooseAction (Z : StackObjects J) : Action J where
  base := Z.val
  act := ((counitFor J (constructed J)).app Z).hom
  split := (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J)
    Z Z).functor.mapIso (contraction J (constructed J) Z)

theorem actionIff (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (∃ a : (T₀).obj F ⟶ F, Nonempty ((N₀).app F ≫ a ≅ 𝟙 F)) ↔ F.IsStack J :=
  ⟨fun ⟨a,⟨e⟩⟩ => actionStack J ⟨F,a,e⟩,fun h =>
    ⟨(chooseAction J ⟨F,h⟩).act,⟨(chooseAction J ⟨F,h⟩).split⟩⟩⟩

def actComparison (A B : Action J) (p : A.base ⟶ B.base) :
    (N₀).app A.base ≫ ((T₀).map p ≫ B.act) ≅ (N₀).app A.base ≫ (A.act ≫ p) :=
  (α_ _ _ _).symm ≪≫ whiskerRightIso ((N₀).naturality p).symm _ ≪≫
    (α_ _ _ _) ≪≫ whiskerLeftIso p B.split ≪≫ (ρ_ p) ≪≫ (λ_ p).symm ≪≫
    whiskerRightIso A.split.symm p ≪≫ (α_ _ _ _)

def actCell (A B : Action J) (p : A.base ⟶ B.base) :
    (T₀).map p ≫ B.act ≅ A.act ≫ p := by
  let H := Bicategory.precomp B.base ((N₀).app A.base)
  letI : H.IsEquivalence := (constructed J).test A.base ⟨B.base,actionStack J B⟩
  exact H.preimageIso (actComparison J A B p)

theorem cellUnique (A B : Action J) (p : A.base ⟶ B.base) :
    ∃! m : (T₀).map p ≫ B.act ⟶ A.act ≫ p,
      (N₀).app A.base ◁ m = (actComparison J A B p).hom := by
  let H := Bicategory.precomp B.base ((N₀).app A.base)
  letI : H.IsEquivalence := (constructed J).test A.base ⟨B.base,actionStack J B⟩
  have h : H.map (actCell J A B p).hom = (actComparison J A B p).hom :=
    H.map_preimage (X := (T₀).map p ≫ B.act) (Y := A.act ≫ p) (actComparison J A B p).hom
  exact ⟨_,h,fun m e => H.map_injective (e.trans h.symm)⟩

def actionProduct (A : Action J) :
    (T₀).map A.act ≫ A.act ≅ (M₀).app A.base ≫ A.act := by
  let H := Bicategory.precomp A.base ((N₀).app ((T₀).obj A.base))
  letI : H.IsEquivalence := (constructed J).test _ ⟨A.base,actionStack J A⟩
  exact H.preimageIso ((α_ _ _ _).symm ≪≫
    whiskerRightIso ((N₀).naturality A.act).symm A.act ≪≫ (α_ _ _ _) ≪≫
    whiskerLeftIso A.act A.split ≪≫ (ρ_ _) ≪≫ (λ_ _).symm ≪≫
    whiskerRightIso ((arbitraryMonad J).data.l A.base).symm A.act ≪≫ (α_ _ _ _))

def forgetAction : Pseudofunctor (InducedBicategory _ (fun a : Action J => a.base)) (StackObjects J) where
  obj A := ⟨A.base,actionStack J A⟩
  map p := InducedBicategory.mkHom p.hom
  map₂ m := ⟨m.hom⟩
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_associator _ _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Bicategory.id_whiskerRight, Category.id_comp]
    erw [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
    rfl
  map₂_left_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.id_whiskerRight, Category.id_comp]
    rfl
  map₂_right_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.whiskerLeft_id, Category.id_comp]
    rfl


theorem actionCriterion : LocalAndEssential (forgetAction J) := by
  constructor
  · intro A B
    let H := (forgetAction J).mapFunctor A B
    let ff : H.FullyFaithful :=
      { preimage := fun m => ⟨m.hom⟩
        map_preimage := fun _ => rfl
        preimage_map := fun _ => rfl }
    letI := ff.full
    letI := ff.faithful
    letI : H.EssSurj := ⟨fun p => ⟨InducedBicategory.mkHom p.hom,⟨Iso.refl _⟩⟩⟩
    exact (show H.IsEquivalence from {})
  · intro Z
    exact ⟨chooseAction J Z,⟨Bicategory.Equivalence.refl Z⟩⟩

def actionWhitehead := whiteheadOfCriterion (forgetAction J) (actionCriterion J)
def actionCoherent := coherent (actionWhitehead J)
end Actions

section FivePhaseObservation
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.C60PhaseObservationV1
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (X : K)
  {A : F.obj ⟨op X⟩} (S R : Dart → (A ⟶ A))

def position (g : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase) : Dart :=
  (chart g v p).val

theorem positionCovariant (g h : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase) :
    position g v p = position h v (p + g v - h v) :=
  congrArg Subtype.val (changeFrame g h v p)

theorem positionsCover (g : NativeC60FivePhaseGauge) (d : Dart) :
    ∃ p, position g d.endpoint p = d := by
  let x : ↥(support (.face (.pentagon d.endpoint))) := ⟨d,rfl⟩
  exact ⟨(chart g d.endpoint).symm x,congrArg Subtype.val ((chart g d.endpoint).apply_symm_apply x)⟩

theorem testEverywhere (g : NativeC60FivePhaseGauge) (P : Dart → Prop) :
    (∀ v p, P (position g v p)) ↔ ∀ d, P d := by
  constructor
  · intro h d
    obtain ⟨p,hp⟩ := positionsCover g d
    exact hp ▸ h d.endpoint p
  · exact fun h v p => h _

def visibleAt (g : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase) : Prop :=
  let d := position g v p
  (observe J F X).map (S d) ≫ (observe J F X).map (R d) ≠
    (observe J F X).map (R d) ≫ (observe J F X).map (S d)

theorem visibleCovariant (g h : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase) :
    visibleAt J F X S R g v p ↔ visibleAt J F X S R h v (p + g v - h v) := by
  unfold visibleAt
  rw [positionCovariant g h v p]

theorem phaseOrderTest (g : NativeC60FivePhaseGauge) :
    (∀ v p, visibleAt J F X S R g v p) ↔
    ∀ d, ¬ localAgreement J F X (S d ≫ R d) (R d ≫ S d) := by
  rw [← testEverywhere g (fun d => ¬ localAgreement J F X (S d ≫ R d) (R d ≫ S d))]
  exact forall_congr' fun v => forall_congr' fun p => orderVisible J F X _ _

theorem phaseReturnTest (g : NativeC60FivePhaseGauge) :
    (∀ v p, ¬ IsIso ((observe J F X).map (S (position g v p)))) ↔
    ∀ d, ¬ localReturn J F (S d) := by
  rw [← testEverywhere g (fun d => ¬ localReturn J F (S d))]
  exact forall_congr' fun v => forall_congr' fun p => retainedIff J F _

theorem mixedTest (g : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase) :
    generationControlPath p ≠ controlGenerationPath p ∧
    pathShift (generationControlPath p) = pathShift (controlGenerationPath p) ∧
    (visibleAt J F X S R g v p ↔
      ¬ localAgreement J F X (S (position g v p) ≫ R (position g v p))
        (R (position g v p) ≫ S (position g v p))) :=
  ⟨mixed_typed_paths_distinct p,mixed_typed_paths_same_shift p,orderVisible J F X _ _⟩

theorem historyKernelAt (p : FivePhase)
    (read : Quiver.Path p (generationPhase (generationPhase (generationPhase p))) → (A ⟶ A)) :
    (observe J F X).map (read (generationControlPath p)) ≠
      (observe J F X).map (read (controlGenerationPath p)) ↔
      ¬ localAgreement J F X (read (generationControlPath p)) (read (controlGenerationPath p)) :=
  not_congr (observedKernel J F X _ _)

theorem collapsedByShift (p : FivePhase) (read : WuxingShift → (A ⟶ A)) :
    (observe J F X).map (read (pathShift (generationControlPath p))) =
      (observe J F X).map (read (pathShift (controlGenerationPath p))) := by
  rw [mixed_typed_paths_same_shift]

theorem faithfulHistory [F.IsPrestack J] (p : FivePhase)
    (read : Quiver.Path p (generationPhase (generationPhase (generationPhase p))) → (A ⟶ A))
    (h : Function.Injective read) :
    (observe J F X).map (read (generationControlPath p)) ≠
      (observe J F X).map (read (controlGenerationPath p)) := by
  intro e
  have ha := (observedKernel J F X _ _).mp e
  have t := (KUOS.Architecture.DependentOriginationEtaV124.firstKernel J F A A _ _).mpr ha
  letI := firstFixed J F X
  exact mixed_typed_paths_distinct p (h ((KUOS.Architecture.DependentOriginationEtaV124.firstAt J F X).map_injective t))
end FivePhaseObservation

section Index
open KUOS.Architecture.DependentOriginationEtaV6
variable {B : Type u} [Bicategory.{u,u} B] {E : Type w} [Bicategory.{u,u} E]
  (D : Pseudofunctor B Eᵒᵖ) (X : E)
def biLegs := D.comp (Bicategory.yoneda₀ X)

def biAction (Y : E) :
    (X ⟶ Y) ⥤ (biLegs D X ⟶ biLegs D Y) :=
  Bicategory.postcomposing₂ X Y ⋙ probeRestriction D (Bicategory.yoneda₀ X) (Bicategory.yoneda₀ Y)

variable (Y Z : E)
def biComposition {X : E} (r : X ⟶ Y) :
    Bicategory.precomp Z r ⋙ biAction D X Z ≅
      biAction D Y Z ⋙ Bicategory.precomp (biLegs D Z) ((biAction D X Y).obj r) := by
  refine NatIso.ofComponents (fun t =>
    (probeRestriction D (Bicategory.yoneda₀ X) (Bicategory.yoneda₀ Z)).mapIso
      (Bicategory.yoneda.mapComp r t)) ?_
  intro t u m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext p
  exact Bicategory.associator_inv_naturality_right p r m


variable (P : Pseudofunctor B Cat.{u,u}) (c : P ⟶ biLegs D X)
def biTest (T : E) := biAction D X T ⋙ Bicategory.precomp (biLegs D T) c
def biUniversal : Prop := ∀ T, (biTest D X P c T).IsEquivalence

def moveCone {Z : E} (r : X ⟶ Z) : P ⟶ biLegs D Z :=
  c ≫ (biAction D X Z).obj r

def moveTest {Z : E} (r : X ⟶ Z) (T : E) :
    Bicategory.precomp T r ⋙ biTest D X P c T ≅ biTest D Z P (moveCone D X P c r) T :=
  CategoryTheory.Functor.isoWhiskerRight (biComposition D Z T r)
    (Bicategory.precomp (biLegs D T) c) ≪≫
  CategoryTheory.Functor.isoWhiskerLeft (biAction D Z T)
    (Bicategory.associatorNatIsoRight c ((biAction D X Z).obj r) (biLegs D T)).symm

theorem transportBi {Z : E} (r : X ⟶ Z) (T : E) (h : (biTest D X P c T).IsEquivalence) :
    (biTest D Z P (moveCone D X P c r) T).IsEquivalence ↔
      (Bicategory.precomp T r).IsEquivalence := by
  rw [← CategoryTheory.Functor.isEquivalence_iff_of_iso (moveTest D X P c r T)]
  exact ⟨fun _ => CategoryTheory.Functor.isEquivalence_of_comp_right _ _,fun _ => by infer_instance⟩
end Index

section StackIndex
variable {B : Type u} [Bicategory.{u,u} B] {K : Type u} [Category.{u} K]
  (J : GrothendieckTopology K)
  (D : Pseudofunctor B (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})ᵒᵖ)
  (P : Pseudofunctor B Cat.{u,u})
  (X : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (c : P ⟶ biLegs D X)

def weightedStackTest (Z : StackObjects J) :=
  (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J)
    ((constructed J).out X) Z).functor ⋙
      biTest D ((constructed J).out X).val P (moveCone D X P c ((constructed J).edge X)) Z.val

theorem indexReflection (Z : StackObjects J)
    (h : (biTest D X P c Z.val).IsEquivalence) :
    (weightedStackTest J D P X c Z).IsEquivalence := by
  letI := (transportBi D X P c ((constructed J).edge X) Z.val h).mpr ((constructed J).test X Z)
  unfold weightedStackTest
  infer_instance

theorem reflectBicolimit (h : biUniversal D X P c) :
    ∀ Z, (weightedStackTest J D P X c Z).IsEquivalence :=
  fun Z => indexReflection J D P X c Z (h Z.val)
end StackIndex

section Safe
variable {C : Type u} [Category.{u} C]
structure Wide (C : Type u) [Category.{u} C] where
  has : ∀ {A B : C}, (A ⟶ B) → Prop
  ident : ∀ A, has (𝟙 A)
  pair : ∀ {A B D : C} {f : A ⟶ B} {g : B ⟶ D}, has f → has g → has (f ≫ g)

def within (S T : Wide C) : Prop := ∀ {A B : C} (f : A ⟶ B), S.has f → T.has f

variable {E : Type v} [Category.{u} E] (H : C ⥤ E)
def safe (S : Wide C) : Prop :=
  ∀ {A B : C} (f : A ⟶ B), S.has f → IsIso (H.map f) → IsIso f

def viable {A B : C} (f : A ⟶ B) : Prop := ∃ S : Wide C, safe H S ∧ S.has f

theorem viableReflects {A B : C} (f : A ⟶ B) (h : viable H f) :
    IsIso (H.map f) → IsIso f := by
  obtain ⟨_,e,k⟩ := h
  exact e f k

def coreWide : Wide C where
  has f := IsIso f
  ident _ := inferInstance
  pair := by intro A B D f g h k; infer_instance

theorem viableId (A : C) : viable H (𝟙 A) :=
  ⟨coreWide,fun _ h _ => h,inferInstanceAs (IsIso (𝟙 A))⟩

def greatestSafe (S : Wide C) : Prop :=
  safe H S ∧ ∀ T, safe H T → within T S

theorem greatestIff :
    (∃ S, greatestSafe H S) ↔
    ∀ {A B D : C} (f : A ⟶ B) (g : B ⟶ D), viable H f → viable H g → viable H (f ≫ g) := by
  constructor
  · rintro ⟨S,h,e⟩ A B D f g ⟨P,hp,k⟩ ⟨Q,hq,l⟩
    exact ⟨S,h,S.pair (e P hp f k) (e Q hq g l)⟩
  · intro h
    let S : Wide C := ⟨fun f => viable H f,viableId H,fun a b => h _ _ a b⟩
    exact ⟨S,fun f => viableReflects H f,fun T ht _ e => ⟨T,ht,e⟩⟩

def maximalSafe (S : Wide C) : Prop :=
  safe H S ∧ ∀ T, safe H T → within S T → within T S

def addTo (S : Wide C) {A B : C} (f : A ⟶ B) : Wide C where
  has g := ∀ T : Wide C, within S T → T.has f → T.has g
  ident X T _ _ := T.ident X
  pair := by intro X Y Z g h a b T e k; exact T.pair (a T e k) (b T e k)

theorem maximalIff (S : Wide C) (h : safe H S) :
    maximalSafe H S ↔ ∀ {A B : C} (f : A ⟶ B), ¬ S.has f →
      ∃ (X Y : C) (g : X ⟶ Y), (addTo S f).has g ∧ IsIso (H.map g) ∧ ¬ IsIso g := by
  classical
  constructor
  · intro hm A B f hf
    by_contra! ne
    have t : safe H (addTo S f) := by
      intro X Y g e k
      exact ne X Y g e k
    exact hf (hm.2 _ t (fun g e T l _ => l g e) f (fun _ _ k => k))
  · refine fun hm => ⟨h,?_⟩
    intro T e k A B f hf
    by_contra nf
    obtain ⟨X,Y,g,l,r,s⟩ := hm f nf
    exact s (e g (l T k hf) r)

theorem noGreatest {A B D : C} (f : A ⟶ B) (g : B ⟶ D)
    (a : viable H f) (b : viable H g) (h : IsIso (H.map (f ≫ g))) (n : ¬ IsIso (f ≫ g)) :
    ¬ ∃ S, greatestSafe H S :=
  fun e => n (viableReflects H _ ( (greatestIff H).mp e f g a b) h)
end Safe

section LocalSafe
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (X : K)
  (S : Wide (F.obj ⟨op X⟩))

theorem safeIff :
    safe (observe J F X) S ↔
    ∀ {A B : F.obj ⟨op X⟩} (f : A ⟶ B), S.has f → localReturn J F f → IsIso f := by
  constructor
  · exact fun h _ _ f e k => h f e ((reversibleIff J F f).mpr k)
  · exact fun h _ _ f e k => h f e ((reversibleIff J F f).mp k)

theorem maximalLocal (h : safe (observe J F X) S) :
    maximalSafe (observe J F X) S ↔
      ∀ {A B : F.obj ⟨op X⟩} (f : A ⟶ B), ¬ S.has f →
        ∃ (M N : F.obj ⟨op X⟩) (g : M ⟶ N), (addTo S f).has g ∧ localReturn J F g ∧ ¬ IsIso g := by
  rw [maximalIff _ _ h]
  simp only [reversibleIff]

theorem emptyGreatest (h : (⊥ : Sieve X) ∈ J X) :
    greatestSafe (observe J F X) coreWide :=
  ⟨fun _ k _ => k,fun _ e f k => e f k (emptyReturn J F f h)⟩

def whole (C : Type u) [Category.{u} C] : Wide C :=
  ⟨fun _ => True,fun _ => trivial,fun _ _ => trivial⟩

theorem prestackGreatest [F.IsPrestack J] : greatestSafe (observe J F X) (whole _) :=
  ⟨fun f _ => (prestackDetects J F X f).mp,fun _ _ _ _ => trivial⟩
end LocalSafe
end

#print axioms Action
#print axioms actionEquiv
#print axioms actionStack
#print axioms chooseAction
#print axioms actionIff
#print axioms actComparison
#print axioms actCell
#print axioms cellUnique
#print axioms actionProduct
#print axioms forgetAction
#print axioms actionCriterion
#print axioms actionWhitehead
#print axioms actionCoherent
#print axioms position
#print axioms positionCovariant
#print axioms positionsCover
#print axioms testEverywhere
#print axioms visibleAt
#print axioms visibleCovariant
#print axioms phaseOrderTest
#print axioms phaseReturnTest
#print axioms mixedTest
#print axioms historyKernelAt
#print axioms collapsedByShift
#print axioms faithfulHistory
#print axioms biLegs
#print axioms biAction
#print axioms biComposition
#print axioms biTest
#print axioms biUniversal
#print axioms moveCone
#print axioms moveTest
#print axioms transportBi
#print axioms weightedStackTest
#print axioms indexReflection
#print axioms reflectBicolimit
#print axioms Wide
#print axioms within
#print axioms safe
#print axioms viable
#print axioms viableReflects
#print axioms coreWide
#print axioms viableId
#print axioms greatestSafe
#print axioms greatestIff
#print axioms maximalSafe
#print axioms addTo
#print axioms maximalIff
#print axioms noGreatest
#print axioms safeIff
#print axioms maximalLocal
#print axioms emptyGreatest
#print axioms whole
#print axioms prestackGreatest
end KUOS.Architecture.DependentOriginationEtaV128
