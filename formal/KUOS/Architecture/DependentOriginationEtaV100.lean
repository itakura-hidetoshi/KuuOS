import KUOS.Architecture.DependentOriginationEtaV99
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Composition of minimal repairs along finite binary trees.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV100
open KUOS.Architecture.DependentOriginationEtaV45
open KUOS.Architecture.DependentOriginationEtaV44
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves admissibleIff yonedaRecovery)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
open KUOS.Architecture.DependentOriginationEtaV57
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFaithfulSplitV4_93
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.Architecture.DependentOriginationEtaV58
open KUOS.Architecture.DependentOriginationEtaV5 (ordinaryCompEq pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
open KUOS.Architecture.DependentOriginationEtaV61
open KUOS.Architecture.DependentOriginationEtaV62
open KUOS.Architecture.DependentOriginationEtaV60
open KUOS.Architecture.DependentOriginationEtaV63
open KUOS.Architecture.DependentOriginationEtaV64
universe u w v t
open KUOS.Architecture.DependentOriginationEtaV65
open KUOS.Architecture.DependentOriginationEtaV66
open KUOS.Architecture.DependentOriginationEtaV67

open KUOS.Architecture.DependentOriginationEtaV68
open KUOS.Architecture.DependentOriginationEtaV69
open KUOS.Architecture.DependentOriginationEtaV70
open KUOS.Architecture.DependentOriginationEtaV71

open KUOS.Architecture.DependentOriginationEtaV72

open KUOS.Architecture.DependentOriginationEtaV73

open KUOS.Architecture.DependentOriginationEtaV74

open KUOS.Architecture.DependentOriginationEtaV75

open KUOS.Architecture.DependentOriginationEtaV76
open CategoryTheory.Functor (isoWhiskerLeft isoWhiskerRight)

open KUOS.Architecture.DependentOriginationEtaV78


open KUOS.Architecture.DependentOriginationEtaV83
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57

open KUOS.Architecture.DependentOriginationEtaV86

open KUOS.Architecture.DependentOriginationEtaV87

open KUOS.Architecture.DependentOriginationEtaV88

open KUOS.Architecture.DependentOriginationEtaV89

open KUOS.Architecture.DependentOriginationEtaV90

open KUOS.Architecture.DependentOriginationEtaV91
open KUOS.Architecture.DependentOriginationEtaV79

open KUOS.Architecture.DependentOriginationEtaV92

open KUOS.Architecture.DependentOriginationEtaV93

open KUOS.Architecture.DependentOriginationEtaV94

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

open KUOS.Architecture.DependentOriginationEtaV95


open KUOS.Architecture.DependentOriginationEtaV96

open KUOS.Architecture.DependentOriginationEtaV97
open KUOS.Architecture.DependentOriginationEtaV98
open KUOS.Architecture.DependentOriginationEtaV99
variable (U : MorphismProperty C) (D : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
local notation "SiteW" => LocalizedContext W
local notation "TopW" => GrothendieckTopology (LocalizedContext W)


theorem rebaseStep (P : C → Prop) (T : TopW) :
    MinimalRepair W J U D P T ↔ MinimalRepair W J W (transfer U hk W hi D) P T := by
  rw [minimalIff W J hi U D hk, minimalIff W J hi W _ hi]
  unfold Keep Between
  simp only [transferAt]

theorem moveUnion (B : TopW) :
    transfer W hi U hk (broad W J hi W B hi) =
      broad U (transfer W hi U hk J) hk U (transfer W hi U hk B) hk := by
  apply visibleExt U hk
  intro x
  simp only [transferAt,broadAt]

inductive Route (X : Type u) (L : Type v) where
  | tip (a : L)
  | fork (P : X → Prop) (l r : Route X L)

local notation "PlanW" => Route C (GrothendieckTopology (LocalizedContext W))

def attainable : PlanW → TopW → Prop
  | .tip A, T => A = T
  | .fork P l r, T => ∃ A B, attainable l A ∧ attainable r B ∧ MinimalRepair W A W B P T

def floorOf : PlanW → TopW
  | .tip A => A
  | .fork P l r => narrow W (floorOf l) hi W (floorOf r) hi P

def roofOf : PlanW → TopW
  | .tip A => A
  | .fork _ l r => broad W (roofOf l) hi W (roofOf r) hi

def fits (L T H : TopW) : Prop :=
  ∀ x, (Visible W L x → Visible W T x) ∧ (Visible W T x → Visible W H x)

def clip (L T H : TopW) :=
  broad W L hi W (narrow W H hi W T hi (fun _ => False)) hi

theorem clipAt (L T H : TopW) (x : C) :
    Visible W (clip W hi L T H) x ↔ Visible W L x ∨ (Visible W H x ∧ Visible W T x) := by
  unfold clip
  rw [broadAt,narrowAt]
  simp [Guard]

theorem bounds (p : PlanW) (x : C) :
    Visible W (floorOf W hi p) x → Visible W (roofOf W hi p) x := by
  induction p with
  | tip A => exact id
  | fork P l r a b =>
    rw [floorOf,roofOf,narrowAt,broadAt]
    tauto

theorem clipFits (p : PlanW) (T : TopW) :
    fits W (floorOf W hi p) (clip W hi (floorOf W hi p) T (roofOf W hi p)) (roofOf W hi p) := by
  intro x
  rw [clipAt]
  have a := bounds W hi p x
  tauto

theorem routeIff (p : PlanW) (T : TopW) :
    attainable W p T ↔ fits W (floorOf W hi p) T (roofOf W hi p) := by
  induction p generalizing T with
  | tip A =>
    change A = T ↔ fits W A T A
    exact ⟨by rintro rfl x; exact ⟨id,id⟩,
      fun h => visibleExt W hi A T fun x => ⟨(h x).1,(h x).2⟩⟩
  | fork P l r a b =>
    rw [attainable,floorOf,roofOf]
    constructor
    · rintro ⟨A,B,u,v,m⟩ x
      have i := (a A).mp u x
      have j := (b B).mp v x
      have k := (intervalIff W A hi W B hi P T).mp m x
      rw [narrowAt,broadAt] at k ⊢
      exact ⟨fun h => k.1 (h.imp (fun z => ⟨i.1 z.1,j.1 z.2⟩)
        (fun z => ⟨z.1,z.2.imp i.1 j.1⟩)),fun h => (k.2 h).imp i.2 j.2⟩
    · intro h
      refine ⟨_,_,(a _).mpr (clipFits W hi l T),(b _).mpr (clipFits W hi r T),
        (intervalIff W _ hi W _ hi P T).mpr ?_⟩
      intro x
      have k := h x
      rw [narrowAt,broadAt] at k
      rw [narrowAt,broadAt,clipAt,clipAt]
      by_cases t : Visible W T x
      · exact ⟨fun _ => t,fun _ => (k.2 t).imp (fun v => .inr ⟨v,t⟩) (fun v => .inr ⟨v,t⟩)⟩
      · simp only [t,and_false,or_false]
        exact ⟨fun z => t (k.1 z),False.elim⟩

theorem endpoints (p : PlanW) :
    attainable W p (floorOf W hi p) ∧ attainable W p (roofOf W hi p) :=
  ⟨(routeIff W hi _ _).mpr fun x => ⟨id,bounds W hi p x⟩,
   (routeIff W hi _ _).mpr fun x => ⟨bounds W hi p x,id⟩⟩

theorem routeUnique (p : PlanW) :
    (∃! T, attainable W p T) ↔ floorOf W hi p = roofOf W hi p := by
  obtain ⟨a,b⟩ := endpoints W hi p
  constructor
  · rintro ⟨T,_,e⟩
    exact (e _ a).trans (e _ b).symm
  · intro e
    refine ⟨_,a,fun T m => visibleExt W hi _ _ fun x => ?_⟩
    have k := (routeIff W hi p T).mp m x
    rw [← e] at k
    exact ⟨k.2,k.1⟩

theorem routeInclusion (p q : PlanW) :
    (∀ T, attainable W p T → attainable W q T) ↔
    ∀ x, (Visible W (floorOf W hi q) x → Visible W (floorOf W hi p) x) ∧
      (Visible W (roofOf W hi p) x → Visible W (roofOf W hi q) x) := by
  constructor
  · intro h x
    exact ⟨((routeIff W hi q _).mp (h _ (endpoints W hi p).1) x).1,
      ((routeIff W hi q _).mp (h _ (endpoints W hi p).2) x).2⟩
  · intro h T m
    apply (routeIff W hi q T).mpr
    intro x
    have k := (routeIff W hi p T).mp m x
    exact ⟨fun v => k.1 ((h x).1 v),fun v => (h x).2 (k.2 v)⟩

theorem sameResults (p q : PlanW) :
    (∀ T, attainable W p T ↔ attainable W q T) ↔
      floorOf W hi p = floorOf W hi q ∧ roofOf W hi p = roofOf W hi q := by
  constructor
  · intro h
    have a := (routeInclusion W hi p q).mp fun T => (h T).mp
    have b := (routeInclusion W hi q p).mp fun T => (h T).mpr
    exact ⟨visibleExt W hi _ _ fun x => ⟨(b x).1,(a x).1⟩,
      visibleExt W hi _ _ fun x => ⟨(a x).2,(b x).2⟩⟩
  · rintro ⟨a,b⟩ T
    rw [routeIff W hi p,routeIff W hi q,a,b]

def everyTip (F : TopW → Prop) : PlanW → Prop
  | .tip A => F A
  | .fork _ l r => everyTip F l ∧ everyTip F r

def uniformGuard (P : C → Prop) : PlanW → Prop
  | .tip _ => True
  | .fork Q l r => (∀ x, Guard W Q x ↔ Guard W P x) ∧ uniformGuard P l ∧ uniformGuard P r

def sameInputs (p q : PlanW) : Prop := ∀ F, everyTip W F p ↔ everyTip W F q

theorem roofAt (p : PlanW) (x : C) :
    Visible W (roofOf W hi p) x ↔ ¬ everyTip W (fun A => ¬ Visible W A x) p := by
  classical
  induction p with
  | tip A => simp [roofOf,everyTip]
  | fork P l r a b =>
    rw [roofOf,broadAt,everyTip,a,b]
    tauto

theorem floorAt (P : C → Prop) (p : PlanW) (h : uniformGuard W P p) (x : C) :
    Visible W (floorOf W hi p) x ↔
      everyTip W (fun A => Visible W A x) p ∨
        (Guard W P (W.Q.obj x) ∧ Visible W (roofOf W hi p) x) := by
  induction p with
  | tip A => simp [floorOf,roofOf,everyTip]
  | fork Q l r a b =>
    rw [uniformGuard] at h
    rw [floorOf,narrowAt,roofOf,broadAt,everyTip,h.1,a h.2.1,b h.2.2]
    have i := bounds W hi l x
    have j := bounds W hi r x
    rw [a h.2.1] at i
    rw [b h.2.2] at j
    by_cases g : Guard W P (W.Q.obj x) <;> tauto

theorem commonRoof (p q : PlanW) (s : sameInputs W p q) :
    roofOf W hi p = roofOf W hi q := by
  apply visibleExt W hi
  intro x
  rw [roofAt,roofAt,s _]

include hi in
theorem coherence (P : C → Prop) (p q : PlanW) (s : sameInputs W p q)
    (a : uniformGuard W P p) (b : uniformGuard W P q) :
    ∀ T, attainable W p T ↔ attainable W q T := by
  apply (sameResults W hi p q).mpr
  have e := commonRoof W hi p q s
  refine ⟨visibleExt W hi _ _ fun x => ?_,e⟩
  rw [floorAt W hi P p a,floorAt W hi P q b,e,s _]

theorem dependence (p q : PlanW) (s : sameInputs W p q) :
    (∃ T, attainable W p T ∧ ¬ attainable W q T) ↔
      ∃ x, Visible W (floorOf W hi q) x ∧ ¬ Visible W (floorOf W hi p) x := by
  classical
  have e := commonRoof W hi p q s
  have t := not_congr (routeInclusion W hi p q)
  rw [e] at t
  simpa only [imp_self,and_true,not_forall,exists_prop] using t

theorem detectorPath (p q : PlanW) (s : sameInputs W p q) :
    (∃ T, attainable W p T ∧ ¬ attainable W q T) ↔
      ∃ x, rawAdmissible W (floorOf W hi q) (detector W x) ∧
        ¬ rawAdmissible W (floorOf W hi p) (detector W x) := by
  rw [dependence W hi p q s, ← lossIff W (floorOf W hi q) hi W (floorOf W hi p),
    preserveIff W _ hi W]
  classical
  simp only [not_forall,exists_prop]

def firstRoute (A B E : TopW) : PlanW :=
  .fork (fun _ => False) (.fork (fun _ => True) (.tip A) (.tip B)) (.tip E)

def secondRoute (A B E : TopW) : PlanW :=
  .fork (fun _ => True) (.tip A) (.fork (fun _ => False) (.tip B) (.tip E))

include hi in
theorem mixedPath (A B E : TopW) :
    (∃ T, attainable W (firstRoute W A B E) T ∧ ¬ attainable W (secondRoute W A B E) T) ↔
      ∃ x, Visible W A x ∧ ¬ Visible W E x := by
  have s : sameInputs W (firstRoute W A B E) (secondRoute W A B E) := by
    intro F
    simp only [firstRoute,secondRoute,everyTip,and_assoc]
  rw [dependence W hi _ _ s]
  apply exists_congr
  intro x
  have a : Guard W (fun _ => True) (W.Q.obj x) := ⟨x,trivial,⟨𝟙 _⟩⟩
  have b : ¬ Guard W (fun _ => False) (W.Q.obj x) := fun ⟨_,h,_⟩ => h
  simp only [firstRoute,secondRoute,floorOf,narrowAt,a,b]
  tauto

theorem allProtected (p : PlanW) (a : uniformGuard W (fun _ => True) p) (T : TopW) :
    attainable W p T ↔ T = roofOf W hi p := by
  have e : floorOf W hi p = roofOf W hi p := by
    apply visibleExt W hi
    intro x
    exact ⟨bounds W hi p x,fun v => (floorAt W hi _ p a x).mpr
      (.inr ⟨⟨x,trivial,⟨𝟙 _⟩⟩,v⟩)⟩
  obtain ⟨_,_,u⟩ := (routeUnique W hi p).mpr e
  exact ⟨fun h => (u _ h).trans (u _ (endpoints W hi p).2).symm,
    fun h => h.symm ▸ (endpoints W hi p).2⟩

theorem finalComparison (p : PlanW) :
    UniversalComparison W U (roofOf W hi p) D hi hk (liveAtlas _) (liveAtlas D)
      (liveMatches _ hi) (liveMatches D hk) ↔ D = transfer W hi U hk (roofOf W hi p) :=
  pairCriterion W hi U D hk _
end
#print axioms rebaseStep
#print axioms moveUnion
#print axioms Route
#print axioms attainable
#print axioms floorOf
#print axioms roofOf
#print axioms fits
#print axioms clip
#print axioms clipAt
#print axioms bounds
#print axioms clipFits
#print axioms routeIff
#print axioms endpoints
#print axioms routeUnique
#print axioms routeInclusion
#print axioms sameResults
#print axioms everyTip
#print axioms uniformGuard
#print axioms sameInputs
#print axioms roofAt
#print axioms floorAt
#print axioms commonRoof
#print axioms coherence
#print axioms dependence
#print axioms detectorPath
#print axioms firstRoute
#print axioms secondRoute
#print axioms mixedPath
#print axioms allProtected
#print axioms finalComparison
end KUOS.Architecture.DependentOriginationEtaV100
