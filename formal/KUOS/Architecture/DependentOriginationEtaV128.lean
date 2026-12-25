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

structure Action where
  base : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}
  act : ((arbitraryMonad J).data.T).obj base ⟶ base
  split : ((arbitraryMonad J).data.η).app base ≫ act ≅ 𝟙 base

def actionEquiv (A : Action J) : Bicategory.Equivalence A.base (((arbitraryMonad J).data.T).obj A.base) :=
  liftEquiv _ A.act A.split ((constructed J).test A.base ((constructed J).out A.base))

theorem actionStack (A : Action J) : A.base.IsStack J :=
  stackOfEquivalence J _ _ (actionEquiv J A) ((constructed J).out A.base).property

def chooseAction (Z : StackObjects J) : Action J where
  base := Z.val
  act := ((counitFor J (constructed J)).app Z).hom
  split := (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J)
    Z Z).functor.mapIso (contraction J (constructed J) Z)

theorem actionIff (F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (∃ a : ((arbitraryMonad J).data.T).obj F ⟶ F, Nonempty (((arbitraryMonad J).data.η).app F ≫ a ≅ 𝟙 F)) ↔ F.IsStack J :=
  ⟨fun ⟨a,⟨e⟩⟩ => actionStack J ⟨F,a,e⟩,fun h =>
    ⟨(chooseAction J ⟨F,h⟩).act,⟨(chooseAction J ⟨F,h⟩).split⟩⟩⟩

def actComparison (A B : Action J) (p : A.base ⟶ B.base) :
    ((arbitraryMonad J).data.η).app A.base ≫ (((arbitraryMonad J).data.T).map p ≫ B.act) ≅ ((arbitraryMonad J).data.η).app A.base ≫ (A.act ≫ p) :=
  (α_ _ _ _).symm ≪≫ whiskerRightIso (((arbitraryMonad J).data.η).naturality p).symm _ ≪≫
    (α_ _ _ _) ≪≫ whiskerLeftIso p B.split ≪≫ (ρ_ p) ≪≫ (λ_ p).symm ≪≫
    whiskerRightIso A.split.symm p ≪≫ (α_ _ _ _)

def actCell (A B : Action J) (p : A.base ⟶ B.base) :
    ((arbitraryMonad J).data.T).map p ≫ B.act ≅ A.act ≫ p := by
  let H := Bicategory.precomp B.base (((arbitraryMonad J).data.η).app A.base)
  letI : H.IsEquivalence := (constructed J).test A.base ⟨B.base,actionStack J B⟩
  exact H.preimageIso (actComparison J A B p)

theorem cellUnique (A B : Action J) (p : A.base ⟶ B.base) :
    ∃! m : ((arbitraryMonad J).data.T).map p ≫ B.act ⟶ A.act ≫ p,
      ((arbitraryMonad J).data.η).app A.base ◁ m = (actComparison J A B p).hom := by
  let H := Bicategory.precomp B.base (((arbitraryMonad J).data.η).app A.base)
  letI : H.IsEquivalence := (constructed J).test A.base ⟨B.base,actionStack J B⟩
  have h : H.map (actCell J A B p).hom = (actComparison J A B p).hom :=
    H.map_preimage (X := ((arbitraryMonad J).data.T).map p ≫ B.act) (Y := A.act ≫ p) (actComparison J A B p).hom
  exact ⟨_,h,fun m e => H.map_injective (e.trans h.symm)⟩

def actionProduct (A : Action J) :
    ((arbitraryMonad J).data.T).map A.act ≫ A.act ≅ ((arbitraryMonad J).data.μ).app A.base ≫ A.act := by
  let H := Bicategory.precomp A.base (((arbitraryMonad J).data.η).app (((arbitraryMonad J).data.T).obj A.base))
  letI : H.IsEquivalence := (constructed J).test _ ⟨A.base,actionStack J A⟩
  exact H.preimageIso ((α_ _ _ _).symm ≪≫
    whiskerRightIso (((arbitraryMonad J).data.η).naturality A.act).symm A.act ≪≫ (α_ _ _ _) ≪≫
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
    erw [Category.comp_id]
    rfl
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    erw [Category.comp_id]
    rfl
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
    exact ⟨chooseAction J Z,⟨Bicategory.Equivalence.mkOfAdjointifyCounit (f := 𝟙 Z) (g := 𝟙 Z) (λ_ _).symm (λ_ _)⟩⟩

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

section PhysicalTest
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.C60PhaseObservationV1
variable (g h : NativeC60FivePhaseGauge) (v : Vertex) (p : FivePhase)

def mark (v : Vertex) (x : ↥(support (.face (.pentagon v)))) :
    ringSheaf.obj.obj (op (support (.face (.pentagon v)))) := by
  classical
  exact fun y => if y = x then (1 : FivePhase) else 0

theorem markInjective : Function.Injective (mark v) := by
  classical
  intro x y e
  by_contra t
  have z := congrFun (show (mark v x : ↥(support (.face (.pentagon v))) → FivePhase) =
    mark v y from e) x
  simp [mark,t] at z
  exact (by decide : (1 : FivePhase) ≠ 0) z

def phaseMark (g : NativeC60FivePhaseGauge) (v : Vertex) (p δ : FivePhase) :=
  mark v (chart g v (rotation δ p))

theorem markFrame (δ : FivePhase) :
    phaseMark g v p δ = phaseMark h v (p + g v - h v) δ := by
  unfold phaseMark
  rw [changeFrame g h]
  apply congrArg (mark v)
  apply congrArg (chart h v)
  change p + δ + g v - h v = p + g v - h v + δ
  abel

def sameProbe (Z : Site) (v : Vertex)
    (f f' : ringSheaf.obj.obj (op (support (.face (.pentagon v))))) : Prop :=
  let E := sectionEvaluation Z (support (.face (.pentagon v)))
  Nonempty (E.inverse.obj ⟨f⟩ ≅ E.inverse.obj ⟨f'⟩)

theorem probeShift (Z : Site) (δ δ₂ : FivePhase) :
    sameProbe Z v (phaseMark g v p δ) (phaseMark h v (p + g v - h v) δ₂) ↔ δ = δ₂ := by
  rw [markFrame g h]
  dsimp only [sameProbe]
  rw [detect]
  constructor
  · intro e
    have a := (chart h v).injective (markInjective v e)
    exact add_left_cancel (show (p + g v - h v) + δ = (p + g v - h v) + δ₂ from a)
  · rintro rfl
    rfl

theorem mixedProbe (Z : Site) :
    generationControlPath p ≠ controlGenerationPath p ∧
    sameProbe Z v (phaseMark g v p (1+2)) (phaseMark h v (p + g v - h v) (2+1)) ∧
    ¬ sameProbe Z v (phaseMark g v p 1) (phaseMark h v (p + g v - h v) 2) := by
  refine ⟨mixed_typed_paths_distinct p,(probeShift g h v p Z _ _).mpr (add_comm _ _),?_⟩
  intro e
  have a : (1 : FivePhase) = 2 := (probeShift g h v p Z _ _).mp e
  exact rotation_generation_ne_control (congrArg KUOS.Architecture.WuxingCyclicPaths.rotation a)

theorem controlProbe (Z : Site) :
    directControlPath p ≠ twoGenerationPath p ∧
    sameProbe Z v (phaseMark g v p 2) (phaseMark h v (p + g v - h v) (1+1)) ∧
    (directControlPath p).length ≠ (twoGenerationPath p).length :=
  ⟨directControlPath_ne_twoGenerationPath p,(probeShift g h v p Z _ _).mpr (one_add_one_eq_two.symm),
    by simp⟩
end PhysicalTest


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
  constructor
  · intro a
    exact CategoryTheory.Functor.isEquivalence_of_comp_right (Bicategory.precomp T r) (biTest D X P c T)
  · intro a
    infer_instance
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
    exact ⟨S,fun f => viableReflects H f,fun T ht _ _ _ e => ⟨T,ht,e⟩⟩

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
  rfl

theorem emptyGreatest (h : (⊥ : Sieve X) ∈ J X) :
    greatestSafe (observe J F X) coreWide :=
  ⟨fun _ k _ => k,fun _ e _ _ f k => e f k (emptyReturn J F f h)⟩

def whole (C : Type u) [Category.{u} C] : Wide C :=
  ⟨fun _ => True,fun _ => trivial,fun _ _ => trivial⟩

theorem prestackGreatest [F.IsPrestack J] : greatestSafe (observe J F X) (whole _) :=
  ⟨fun f _ => (prestackDetects J F X f).mp,fun _ _ _ _ _ _ => trivial⟩
end LocalSafe
end
section Search

universe u v w t l

open KUOS.Architecture.DependentOriginationEtaV119
open KUOS.Architecture.DependentOriginationEtaV120
open KUOS.Architecture.DependentOriginationEtaV122
open KUOS.Architecture.DependentOriginationEtaV123

open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q : U ⟶ V}
  {x y : Trail p q}
variable {a b : Reduction x y}

open KUOS.Architecture.DependentOriginationEtaV125
variable {h i : Four a b}


variable {s t : Five h i}

def nodes {a b : Reduction x y} {h i : Four a b} : Five h i → ℕ
  | .unit _ => 1
  | .square _ _ _ _ => 1
  | .chain k l => nodes k + nodes l + 1
  | .context k l => nodes k + nodes l + 1

theorem nodesFixed (k : Six s t) : nodes s = nodes t := by
  induction k <;> (try simp only [nodes]) <;> omega

theorem cutBound (s : Five h i) : (cuts s).length ≤ 1 := by
  cases s <;> simp [cuts]

theorem flatBound {α : Type u} {β : Type w} (L : List α) (f : α → List β)
    (B : ℕ) (e : ∀ a ∈ L, (f a).length ≤ B) :
    (L.flatMap f).length ≤ L.length * B := by
  induction L with
  | nil => simp
  | cons x xs ih =>
    have a := e x (by simp)
    have b := ih (fun y hy => e y (List.mem_cons_of_mem _ hy))
    simp only [List.flatMap_cons,List.length_append,List.length_cons,Nat.add_mul,one_mul]
    omega

theorem exchangeBound {c : Reduction x y} {m n : Four b c} (s : Five h i) (v : Five m n) :
    (exchanges s v).length ≤ 1 := by
  unfold exchanges
  refine le_trans (flatBound _ _ 1 ?_) ?_
  · intro z _
    rw [List.length_map]
    exact cutBound v
  · simpa using cutBound s

theorem branchBound (s : Five h i) : (moves s).length ≤ nodes s := by
  induction s with
  | unit | square => simp [moves,nodes]
  | chain p q _ _ => simp only [moves,nodes,List.length_append,List.length_map]; omega
  | context p q _ _ =>
    have e := exchangeBound p q
    simp only [moves,nodes,List.length_append,List.length_map]
    omega

variable [DecidableEq (Five h i)]
def level (s : Five h i) : ℕ → List (Five h i)
  | 0 => [s]
  | n+1 => ((level s n).flatMap moves).dedup

theorem uniqueLevel (s : Five h i) (n : ℕ) : (level s n).Nodup := by
  cases n with
  | zero => simp [level]
  | succ n => exact List.nodup_dedup _

theorem levelExact (n : ℕ) : t ∈ level s n ↔ Serial n s t := by
  induction n generalizing t with
  | zero => exact frontierIff 0
  | succ k ih =>
    rw [level,List.mem_dedup,List.mem_flatMap]
    constructor
    · rintro ⟨z,p,q⟩
      exact .next (ih.mp p) (movesSound q)
    · intro e
      cases e with
      | next p q => exact ⟨_,ih.mpr p,movesComplete q⟩

theorem uniqueDepth {m n : ℕ} (a : t ∈ level s m) (b : t ∈ level s n) : m = n :=
  Nat.add_left_cancel ((pathCount ((levelExact _).mp a)).symm.trans (pathCount ((levelExact _).mp b)))

def attempts (s : Five h i) (n : ℕ) := ((level s n).flatMap moves).length

theorem attemptBound (s : Five h i) (n : ℕ) : attempts s n ≤ (level s n).length * nodes s := by
  apply flatBound
  intro z hz
  obtain ⟨k⟩ := serialRealized ((levelExact n).mp hz)
  exact (branchBound z).trans (nodesFixed k).symm.le

theorem levelBound (s : Five h i) (n : ℕ) : (level s n).length ≤ nodes s ^ n := by
  induction n with
  | zero => simp [level]
  | succ n ih =>
    rw [level,pow_succ]
    exact (List.dedup_sublist _).length_le.trans
      ((attemptBound s n).trans (Nat.mul_le_mul_right _ ih))

def work (s : Five h i) : ℕ → ℕ
  | 0 => 0
  | n+1 => work s n + attempts s n

theorem workBound (s : Five h i) (n : ℕ) :
    work s n ≤ ∑ j ∈ Finset.range n, nodes s ^ (j+1) := by
  induction n with
  | zero => simp [work]
  | succ n ih =>
    rw [work,Finset.sum_range_succ,pow_succ]
    exact Nat.add_le_add ih ((attemptBound s n).trans (Nat.mul_le_mul_right _ (levelBound s n)))

def uniqueSearch (s t : Five h i) : Bool :=
  decide (t ∈ level s (forks t - forks s))

theorem uniqueSearchExact :
    uniqueSearch s t = true ↔ Nonempty (Six s t) := by
  simp only [uniqueSearch,decide_eq_true_eq,levelExact,sixIff]

theorem sameSearch : uniqueSearch s t = searchSix s t := by
  exact Bool.eq_iff_iff.mpr (uniqueSearchExact.trans searchExact.symm)
end Search
section Peaks

universe u v w t l

open KUOS.Architecture.DependentOriginationEtaV119
open KUOS.Architecture.DependentOriginationEtaV120
open KUOS.Architecture.DependentOriginationEtaV122
open KUOS.Architecture.DependentOriginationEtaV123

open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q : U ⟶ V}
  {x y : Trail p q}
variable {a b : Reduction x y}

open KUOS.Architecture.DependentOriginationEtaV125
variable {h i : Four a b}


variable {s t : Five h i}

def reaches (k l : Six s t) : Prop := Nonempty (Seven k l)
def terminal (k : Six s t) : Prop := ∀ l, reaches k l → k = l
def confluentBelow (k : Six s t) : Prop :=
  ∀ l r, reaches k l → reaches k r → joins l r

theorem reachesTrans {k l r : Six s t} (a : reaches k l) (b : reaches l r) : reaches k r := by
  obtain ⟨u⟩ := a
  obtain ⟨v⟩ := b
  exact ⟨.seq u v⟩

theorem terminates (k : Six s t) : ∃ l, reaches k l ∧ terminal l := by
  classical
  let P := fun n => ∃ l, reaches k l ∧ rankSix l = n
  have h : ∃ n, P n := ⟨_,k,⟨.unit k⟩,rfl⟩
  obtain ⟨l,e,b⟩ := Nat.find_spec h
  refine ⟨l,e,?_⟩
  intro r f
  have m := Nat.find_min' h (show P (rankSix r) from ⟨r,reachesTrans e f,rfl⟩)
  obtain ⟨d⟩ := f
  exact (sevenOrder d).resolve_right (by omega)

theorem joinCriterion (k l : Six s t) :
    joins k l ↔ ∃ r, reaches k r ∧ reaches l r ∧ terminal r := by
  constructor
  · rintro ⟨r,e,f⟩
    obtain ⟨z,p,q⟩ := terminates r
    exact ⟨z,reachesTrans e p,reachesTrans f p,q⟩
  · rintro ⟨r,e,f,_⟩
    exact ⟨r,e,f⟩

theorem confluentIff (k : Six s t) :
    confluentBelow k ↔ ∃! r, reaches k r ∧ terminal r := by
  constructor
  · intro con
    obtain ⟨z,e,f⟩ := terminates k
    refine ⟨z,⟨e,f⟩,?_⟩
    rintro r ⟨a,b⟩
    obtain ⟨w,c,d⟩ := con r z a e
    exact (b _ c).trans (f _ d).symm
  · rintro ⟨z,_,unique⟩ a b e f
    obtain ⟨p,c,d⟩ := terminates a
    obtain ⟨q,u,v⟩ := terminates b
    have h := (unique p ⟨reachesTrans e c,d⟩).trans (unique q ⟨reachesTrans f u,v⟩).symm
    subst q
    exact ⟨p,c,u⟩

def boundaryProfile (k : Six s t) : Set (Six s t) := {l | reaches k l ∧ terminal l}

theorem separatedIff (k l : Six s t) :
    ¬ joins k l ↔ Disjoint (boundaryProfile k) (boundaryProfile l) := by
  rw [joinCriterion, Set.disjoint_left]
  constructor
  · exact fun n _ a b => n ⟨_,a.1,b.1,a.2⟩
  · exact fun n ⟨_,e,f,g⟩ => n ⟨e,g⟩ ⟨f,g⟩

theorem closedRegion (S : Set (Six s t))
    (closed : ∀ k ∈ S, ∀ l, reaches k l → l ∈ S) :
    (∀ k ∈ S, confluentBelow k) ↔
      ∀ k ∈ S, ∃! r, r ∈ S ∧ reaches k r ∧ terminal r := by
  constructor
  · intro h k e
    obtain ⟨r,a,b⟩ := (confluentIff k).mp (h k e)
    exact ⟨r,⟨closed k e r a.1,a⟩,fun l z => b l z.2⟩
  · intro h k e
    obtain ⟨r,a,b⟩ := h k e
    exact (confluentIff k).mpr ⟨r,a.2,fun l z => b l ⟨closed k e l z.1,z⟩⟩

theorem assocJoin {u v w : Five h i} (a : Six s t) (b : Six t u) (c : Six u v) (d : Six v w) :
    joins (.chain (.chain a b) (.chain c d)) (.chain (.chain a (.chain b c)) d) :=
  ⟨.chain a (.chain b (.chain c d)),⟨.assoc a b _⟩,
    ⟨.seq (.assoc a _ d) (.paste (.unit a) (.assoc b c d))⟩⟩
theorem rowRight {j : Four a b} (s : Five h i) (t : Five i j) :
    let k := Six.unit s
    let r := Six.unit t
    let p := Six.vertical (.chain k k) (.chain (.chain r r) r)
    let q := Six.chain (.vertical k (.chain r r)) (.vertical k r)
    let z := Six.vertical (.chain k k) (.chain r (.chain r r))
    Nonempty (Seven p q) ∧ Nonempty (Seven p z) ∧ ¬ joins q z := by
  intro k r p q z
  exact ⟨⟨.rows k k (.chain r r) r⟩,⟨.vertical (.unit _) (.assoc r r r)⟩,
    belowStop (by simp [q,k,r,quiet,chained]) (by simp [q,z,k,r,rankSix])⟩

theorem columnLeft {c : Reduction x y} {m n : Four b c} (s : Five h i) (t : Five m n) :
    let k := Six.unit s
    let r := Six.unit t
    let p := Six.context (.chain (.chain k k) k) (.chain r r)
    let q := Six.chain (.context (.chain k k) r) (.context k r)
    let z := Six.context (.chain k (.chain k k)) (.chain r r)
    Nonempty (Seven p q) ∧ Nonempty (Seven p z) ∧ ¬ joins q z := by
  intro k r p q z
  exact ⟨⟨.columns (.chain k k) k r r⟩,⟨.context (.assoc k k k) (.unit _)⟩,
    belowStop (by simp [q,k,r,quiet,chained]) (by simp [q,z,k,r,rankSix])⟩

theorem columnRight {c : Reduction x y} {m n : Four b c} (s : Five h i) (t : Five m n) :
    let k := Six.unit s
    let r := Six.unit t
    let p := Six.context (.chain k k) (.chain (.chain r r) r)
    let q := Six.chain (.context k (.chain r r)) (.context k r)
    let z := Six.context (.chain k k) (.chain r (.chain r r))
    Nonempty (Seven p q) ∧ Nonempty (Seven p z) ∧ ¬ joins q z := by
  intro k r p q z
  exact ⟨⟨.columns k k (.chain r r) r⟩,⟨.context (.unit _) (.assoc r r r)⟩,
    belowStop (by simp [q,k,r,quiet,chained]) (by simp [q,z,k,r,rankSix])⟩


inductive Rule where
  | rotate | rows | columns
inductive Pattern where
  | hole
  | fork (r : Rule) (a b : Pattern)

def lhs : Rule → Pattern
  | .rotate => .fork .rotate (.fork .rotate .hole .hole) .hole
  | .rows => .fork .rows (.fork .rotate .hole .hole) (.fork .rotate .hole .hole)
  | .columns => .fork .columns (.fork .rotate .hole .hole) (.fork .rotate .hole .hole)

def atPath : Pattern → List Bool → Option Pattern
  | a, [] => some a
  | .hole, _::_ => none
  | .fork _ a _, false::p => atPath a p
  | .fork _ _ b, true::p => atPath b p

def fits : Pattern → Pattern → Prop
  | .hole, _ => True
  | _, .hole => True
  | .fork r a b,.fork s c d => r = s ∧ fits a c ∧ fits b d

def overlaps (r s : Rule) (p : List Bool) : Prop :=
  p ≠ [] ∧ ∃ a, atPath (lhs r) p = some a ∧ a ≠ .hole ∧ fits a (lhs s)

theorem fiveOverlaps (r s : Rule) (p : List Bool) :
    overlaps r s p ↔ s = .rotate ∧
      ((r = .rotate ∧ p = [false]) ∨
       (r = .rows ∧ p = [false]) ∨ (r = .rows ∧ p = [true]) ∨
       (r = .columns ∧ p = [false]) ∨ (r = .columns ∧ p = [true])) := by
  cases p with
  | nil => simp [overlaps]
  | cons d p =>
    cases p with
    | nil => cases r <;> cases s <;> cases d <;> simp [overlaps,lhs,atPath,fits]
    | cons e p =>
      cases p <;> cases r <;> cases d <;> cases e <;> simp [overlaps,lhs,atPath]

end Peaks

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
#print axioms mark
#print axioms markInjective
#print axioms phaseMark
#print axioms markFrame
#print axioms sameProbe
#print axioms probeShift
#print axioms mixedProbe
#print axioms controlProbe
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
#print axioms nodes
#print axioms nodesFixed
#print axioms cutBound
#print axioms flatBound
#print axioms exchangeBound
#print axioms branchBound
#print axioms level
#print axioms uniqueLevel
#print axioms levelExact
#print axioms uniqueDepth
#print axioms attempts
#print axioms attemptBound
#print axioms levelBound
#print axioms work
#print axioms workBound
#print axioms uniqueSearch
#print axioms uniqueSearchExact
#print axioms sameSearch
#print axioms reaches
#print axioms terminal
#print axioms confluentBelow
#print axioms reachesTrans
#print axioms terminates
#print axioms joinCriterion
#print axioms confluentIff
#print axioms boundaryProfile
#print axioms separatedIff
#print axioms closedRegion
#print axioms assocJoin
#print axioms rowRight
#print axioms columnLeft
#print axioms columnRight
#print axioms Rule
#print axioms Pattern
#print axioms lhs
#print axioms atPath
#print axioms fits
#print axioms overlaps
#print axioms fiveOverlaps
end KUOS.Architecture.DependentOriginationEtaV128
