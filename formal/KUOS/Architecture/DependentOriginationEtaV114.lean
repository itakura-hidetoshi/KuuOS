import KUOS.Architecture.DependentOriginationEtaV113
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! All-cover descent and directed stackification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV114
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
open KUOS.Architecture.DependentOriginationEtaV100
local notation "SiteW" => LocalizedContext W
local notation "TopW" => GrothendieckTopology (LocalizedContext W)



open KUOS.Architecture.DependentOriginationEtaV101
open KUOS.Architecture.DependentOriginationEtaV80

open KUOS.Architecture.DependentOriginationEtaV102

open KUOS.Architecture.DependentOriginationEtaV103
open scoped Classical

open KUOS.Architecture.DependentOriginationEtaV104

open KUOS.Architecture.DependentOriginationEtaV105
universe l m

open KUOS.Architecture.DependentOriginationEtaV106
open KUOS.Architecture.DependentOriginationEtaV107

open KUOS.Architecture.DependentOriginationEtaV108
open KUOS.Architecture.DependentOriginationEtaV109

open KUOS.Architecture.DependentOriginationEtaV110

open KUOS.Architecture.DependentOriginationEtaV111

open KUOS.Architecture.DependentOriginationEtaV112
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence)
open KUOS.Architecture.DependentOriginationEtaV113
open KUOS.Architecture.DependentOriginationEtaV29
open KUOS.Architecture.DependentOriginationEtaV52 (repMap)
open KUOS.Architecture.DependentOriginationEtaV53 (leftCocont)

section Descent
variable {K : Type u} [Category.{u} K] (T : GrothendieckTopology K)
  (F G : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})

def intermediateDescent : Prop :=
  ∀ (x : K) (S : Sieve x), S ∈ T x → S ≠ ⊤ → S ≠ ⊥ →
    F.IsStackFor S.arrows

theorem descentIff : F.IsStack T ↔
    (∀ x : K, (⊥ : Sieve x) ∈ T x → Nonempty (F.obj ⟨op x⟩ ≌ Discrete Unit)) ∧
    intermediateDescent T F := by
  constructor
  · intro h
    letI : F.IsStack T := h
    exact ⟨fun x => forcedTerminal F x T h,fun _ S hs _ _ => F.isStackFor' S hs⟩
  · rintro ⟨h,k⟩
    apply Pseudofunctor.IsStack.of_isStackFor
    intro x S hs
    by_cases a : S = ⊤
    · subst S
      letI : F.IsStack (⊥ : GrothendieckTopology K) := isStackBot F
      exact F.isStackFor' (⊤ : Sieve x) ((⊥ : GrothendieckTopology K).top_mem x)
    by_cases b : S = ⊥
    · subst S
      exact (emptySieveTest F x).mpr (h x hs)
    exact k x S hs a b

theorem reflectionIff :
    (reflectSystem T F).IsStack T ↔ intermediateDescent T (reflectSystem T F) :=
  (descentIff T _).trans ⟨And.right,fun k => ⟨fun x => emptyFibre T F ⟨op x⟩,k⟩⟩

def sufficientSite : Prop :=
  ∀ A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u},
    intermediateDescent T (reflectSystem T A)

theorem extremalSite (h : ∀ (x : K) (S : Sieve x), S ∈ T x → S = ⊤ ∨ S = ⊥) :
    sufficientSite T := by
  intro A x S hs a b
  exact ((h x S hs).elim a b).elim

theorem minimalSite : sufficientSite (⊥ : GrothendieckTopology K) :=
  fun A => (reflectionIff _ A).mp (isStackBot _)

theorem directedStackification (h : intermediateDescent T (reflectSystem T F)) :
    (reflectSystem T F).IsStack T ∧
      ∀ A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}, A.IsStack T →
        (Bicategory.precomp A (diagonal T F)).IsEquivalence :=
  ⟨(reflectionIff T F).mpr h,fun A k => universal T F A k⟩

theorem allDescent (d : sufficientSite T) : (reflectSystem T F).IsStack T :=
  (directedStackification T F (d F)).1

variable (d : sufficientSite T)
def siteReflector : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack T) => x.val)) where
  obj A := ⟨reflectSystem T A, allDescent T A d⟩
  map p := InducedBicategory.mkHom ((reflection T).map p)
  map₂ m := ⟨(reflection T).map₂ m⟩
  mapId A := {
    hom := ⟨((reflection T).mapId A).hom⟩
    inv := ⟨((reflection T).mapId A).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((reflection T).mapId A).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((reflection T).mapId A).inv_hom_id }
  mapComp p q := {
    hom := ⟨((reflection T).mapComp p q).hom⟩
    inv := ⟨((reflection T).mapComp p q).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((reflection T).mapComp p q).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((reflection T).mapComp p q).inv_hom_id }
  map₂_id p := by apply InducedBicategory.hom₂_ext; exact (reflection T).map₂_id p
  map₂_comp m n := by apply InducedBicategory.hom₂_ext; exact (reflection T).map₂_comp m n
  map₂_whisker_left {A B C} p {q r} m := by apply InducedBicategory.hom₂_ext; exact (reflection T).map₂_whisker_left p m
  map₂_whisker_right m p := by apply InducedBicategory.hom₂_ext; exact (reflection T).map₂_whisker_right m p
  map₂_associator p q r := by apply InducedBicategory.hom₂_ext; exact (reflection T).map₂_associator p q r
  map₂_left_unitor p := by apply InducedBicategory.hom₂_ext; exact (reflection T).map₂_left_unitor p
  map₂_right_unitor p := by apply InducedBicategory.hom₂_ext; exact (reflection T).map₂_right_unitor p

def siteUnitInto : Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))
    ((siteReflector T d).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion T)) where
  app := diagonal T
  naturality {A B} p := (diagonalSquare T A B p).symm
  naturality_naturality m := (globalUnit T).naturality_naturality m
  naturality_id A := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    change 𝟙 x ≫ (𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp]
  naturality_comp p q := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let y := (p.app X).toFunctor.obj x
    change 𝟙 _ ≫ (𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (q.app X).toFunctor.map (𝟙 y) ≫ 𝟙 _
    rw [(q.app X).toFunctor.map_id y]
    simp only [Category.id_comp]

def siteHomAdjunction (Z : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack T) => x.val)) :
    ((siteReflector T d).obj F ⟶ Z) ≌ (F ⟶ (KUOS.Architecture.DependentOriginationEtaV32.inclusion T).obj Z) :=
  (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack T) ((siteReflector T d).obj F) Z).trans (stackHomEquivalence T F Z.val Z.property)

theorem siteUniversalArrow (Z : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack T) => x.val)) :
    ((forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack T) ((siteReflector T d).obj F) Z).functor ⋙
      Bicategory.precomp Z.val ((siteUnitInto T d).app F)).IsEquivalence :=
  (siteHomAdjunction T F d Z).isEquivalence_functor


theorem siteCocont : NativeCocont (siteReflector T d) :=
  leftCocont (siteReflector T d) (KUOS.Architecture.DependentOriginationEtaV32.inclusion T)
    (siteUnitInto T d) (fun A B => siteUniversalArrow T A d B)

theorem transportData {x y : K} (f : x ⟶ y)
    (a : (reflectSystem T F).obj ⟨op y⟩) (i : Live T ⟨op x⟩) :
    (((reflectSystem T F).map f.op.toLoc).toFunctor.obj a) i =
      (F.map f.op.toLoc).toFunctor.obj (a (back T f.op.toLoc i)) := rfl

theorem liveTest (p : F ⟶ G) (x : LocallyDiscrete Kᵒᵖ) (i : Live T x) :
    ((onStrong T F G p).app x).toFunctor.IsEquivalence ↔
    (p.app x).toFunctor.IsEquivalence := by
  let A := ((diagonal T F).app x).toFunctor
  let B := ((diagonal T G).app x).toFunctor
  let P := (p.app x).toFunctor
  let H := ((onStrong T F G p).app x).toFunctor
  letI : A.IsEquivalence := liveEquivalence T F x i
  letI : B.IsEquivalence := liveEquivalence T G x i
  constructor
  · intro h
    letI : H.IsEquivalence := h
    letI : (P ⋙ B).IsEquivalence := (inferInstanceAs (A ⋙ H).IsEquivalence)
    exact Functor.isEquivalence_of_comp_right P B
  · intro h
    letI : P.IsEquivalence := h
    letI : (A ⋙ H).IsEquivalence := (inferInstanceAs (P ⋙ B).IsEquivalence)
    exact Functor.isEquivalence_of_comp_left A H

theorem collapseTest (p : F ⟶ G) (x : LocallyDiscrete Kᵒᵖ)
    (h : (⊥ : Sieve x.as.unop) ∈ T x.as.unop) :
    ((onStrong T F G p).app x).toFunctor.IsEquivalence := by
  obtain ⟨a⟩ := emptyFibre T F x h
  obtain ⟨b⟩ := emptyFibre T G x h
  let U := ((onStrong T F G p).app x).toFunctor
  let t : a.functor ≅ U ⋙ b.functor :=
    NatIso.ofComponents (fun _ => Discrete.eqToIso (Subsingleton.elim _ _))
      (by intros; apply Subsingleton.elim)
  letI : (U ⋙ b.functor).IsEquivalence := Functor.isEquivalence_of_iso t
  exact cancelDescentPostcomp U b.functor

theorem lossIff (p : F ⟶ G) :
    (∀ x, ((onStrong T F G p).app x).toFunctor.IsEquivalence) ↔
    ∀ x, Live T x → (p.app x).toFunctor.IsEquivalence := by
  refine ⟨fun h x i => (liveTest T F G p x i).mp (h x),?_⟩
  intro h x
  by_cases e : (⊥ : Sieve x.as.unop) ∈ T x.as.unop
  · exact collapseTest T F G p x e
  · exact (liveTest T F G p x ⟨e⟩).mpr (h x ⟨e⟩)

def reflectedArrow {x y : K} (f : x ⟶ y) :=
  onStrong T (rep (op x)) (rep (op y)) (repMap f.op)

theorem distinguish {x y : K} (f g : x ⟶ y)
    (i : Live T ⟨op x⟩) (m : reflectedArrow T f ⟶ reflectedArrow T g) : f = g := by
  let a : (reflectSystem T (rep (op x))).obj ⟨op x⟩ :=
    fun _ => Discrete.mk (𝟙 (op x))
  have e := congrArg Discrete.as (obj_ext_of_isDiscrete
    (((m.as.app ⟨op x⟩).toNatTrans.app a) i))
  change f.op ≫ 𝟙 (op x) = g.op ≫ 𝟙 (op x) at e
  rw [Category.comp_id, Category.comp_id] at e
  exact congrArg (fun a : op y ⟶ op x => a.unop) e
end Descent

def stackEta (d : sufficientSite J) := (higherPresentationUnitFunctor W).toPseudofunctor.comp
  ((diagram (LocalizedContext W)ᵒᵖ).comp (siteReflector J d))

section Policy
variable {X Q D : Type u} {R : Q → Type u}
  (step : ∀ q, X → R q → X → Prop) (g : X → D)
  (V : MorphismProperty (Region step (recoverable step g)))
  (T : GrothendieckTopology (LocalizedContext V))
  (U : MorphismProperty (Port.{u,u,u,u,0} step g))

theorem etaOrder (h : silentMarks step g V) (q p : Q) (diff : q ≠ p)
    (i : Live T ⟨op (V.Q.obj (robustRegion step g))⟩) (d : sufficientSite T) :
    ¬ Nonempty ((stackEta V T d).map (wordEnd step g [q] ≫ wordEnd step g [p]).toLoc ⟶
      (stackEta V T d).map (wordEnd step g [p] ≫ wordEnd step g [q]).toLoc) := by
  rintro ⟨m⟩
  apply orderSurvives step g V h q p diff
  rw [← V.Q.map_comp, ← V.Q.map_comp]
  exact distinguish T _ _ i m.hom

theorem policySquare (h : V.IsInvertedBy (wordPolicy step g ⋙ U.Q)) :
    ∃! L : LocalizedContext V ⥤ U.Localization,
      V.Q ⋙ L = wordPolicy step g ⋙ U.Q ∧
      V.Q.toPseudofunctor.comp L.toPseudofunctor =
        (wordPolicy step g).toPseudofunctor.comp U.Q.toPseudofunctor := by
  obtain ⟨L,e,k⟩ := (uniqueDescent V _).mp h
  refine ⟨L,⟨e,?_⟩,fun M a => k M a.1⟩
  rw [ordinaryCompEq,ordinaryCompEq,e]
end Policy
end
#print axioms intermediateDescent
#print axioms descentIff
#print axioms reflectionIff
#print axioms sufficientSite
#print axioms extremalSite
#print axioms minimalSite
#print axioms directedStackification
#print axioms allDescent
#print axioms siteReflector
#print axioms siteUnitInto
#print axioms siteHomAdjunction
#print axioms siteUniversalArrow
#print axioms siteCocont
#print axioms transportData
#print axioms liveTest
#print axioms collapseTest
#print axioms lossIff
#print axioms reflectedArrow
#print axioms distinguish
#print axioms stackEta
#print axioms etaOrder
#print axioms policySquare
end KUOS.Architecture.DependentOriginationEtaV114
