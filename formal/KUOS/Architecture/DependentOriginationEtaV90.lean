import KUOS.Architecture.DependentOriginationEtaV89
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Strict stack reindexing and the remaining two Hom tests over eta.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV90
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

section Tests
variable {U : Type v} [Bicategory.{u,u} U] {D : Type w} [Bicategory.{u,u} D]
  (P Q : Pseudofunctor U D)

def ComponentTests (t : Pseudofunctor.StrongTrans P Q) : Prop :=
  ∀ x, (Bicategory.precomp (P.obj x) (t.app x)).IsEquivalence ∧
    (Bicategory.precomp (Q.obj x) (t.app x)).IsEquivalence

theorem testsIff (t : Pseudofunctor.StrongTrans P Q) :
    ComponentTests P Q t ↔ ∃ e : Bicategory.Equivalence P Q, e.hom = t := by
  constructor
  · intro k
    have h : ∀ x, InvertibleArrow (t.app x) := fun x => (twoTargets _).mpr (k x)
    exact ⟨assemble t h,assembleHom t h⟩
  · rintro ⟨e,rfl⟩ x
    exact (twoTargets _).mp ⟨atObject e x,rfl⟩

theorem comparisonIff :
    Nonempty (Bicategory.Equivalence P Q) ↔ ∃ t, ComponentTests P Q t := by
  constructor
  · rintro ⟨e⟩
    exact ⟨e.hom,(testsIff P Q _).mpr ⟨e,rfl⟩⟩
  · rintro ⟨t,k⟩
    exact ⟨((testsIff P Q t).mp k).choose⟩

theorem comparisonObstruction :
    ¬ Nonempty (Bicategory.Equivalence P Q) ↔
      ∀ t : Pseudofunctor.StrongTrans P Q, ∃ x,
        ¬ (Bicategory.precomp (P.obj x) (t.app x)).IsEquivalence ∨
        ¬ (Bicategory.precomp (Q.obj x) (t.app x)).IsEquivalence := by
  classical
  rw [comparisonIff]
  simp only [ComponentTests,not_exists,not_forall,not_and_or]
end Tests

variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext V))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)

def StackObjects := fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ)
    Cat.{u,u} => F.IsStack A.generatedTopology

def indexMap := (changeQ W V (fun _ _ f _ => hj (V.Q.map f))).op.op.toPseudofunctor

theorem indexReturn :
    (indexMap W V hj).comp (indexMap V W hi) = Pseudofunctor.id _ := by
  unfold indexMap
  rw [ordinaryCompEq]
  have e := changeQReturn W V (fun _ _ f _ => hj (V.Q.map f)) (fun _ _ f _ => hi (W.Q.map f))
  have d := congrArg (fun F : LocalizedContext W ⥤ LocalizedContext W => F.op.op.toPseudofunctor) e
  refine d.trans ?_
  apply KUOS.Architecture.DependentOriginationEtaV5.discretePseudoEq
  rfl

variable (h : UniversalComparison W V J K hi hj A B ma mb)

theorem reverseUniversal (p : UniversalComparison W V J K hi hj A B ma mb) :
    UniversalComparison V W K J hj hi B A mb ma :=
  (universalIff V W K J hj hi B A mb ma).mpr ((universalIff W V J K hi hj A B ma mb).mp p).symm

include h in
theorem indexStack (F : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u})
    (k : StackObjects V B F) : StackObjects W A ((indexMap W V hj).comp F) := by
  have b := (KUOS.Architecture.DependentOriginationEtaV89.boundaryIff W V J K hi hj A B ma mb).mp h
  apply (reverseStack J hi A ma _).mpr
  apply (groupoidStackTest _ J hi).mpr
  intro z hz
  obtain ⟨x,hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
  have e : W.Q.obj x = z := congrArg (fun t => t.unop.unop) hx
  subst z
  have a := (groupoidStackTest _ K hj).mp ((reverseStack K hj B mb F).mp k)
  let G := changeQ W V (fun _ _ f _ => hj (V.Q.map f))
  have r : G.obj (W.Q.obj x) = V.Q.obj x :=
    congrArg (fun T => T.obj x) (changeQFac W V (fun _ _ f _ => hj (V.Q.map f)))
  exact a (G.obj (W.Q.obj x)) (by rw [r]; exact (b x).mp hz)

def pullBody := restrictedPull (StackObjects W A) (StackObjects V B) (indexMap W V hj)
  (indexStack W V J K hi hj A B ma mb h)

theorem bodyReturn (p : UniversalComparison V W K J hj hi B A mb ma) :
    (pullBody V W K J hj hi B A mb ma p).comp (pullBody W V J K hi hj A B ma mb h) =
      Pseudofunctor.id _ :=
  restrictedReturn _ _ _ (indexStack W V J K hi hj A B ma mb h) _
    (indexStack V W K J hj hi B A mb ma p) (indexReturn W V hi hj)

theorem bodyUniversal :
    LocalAndEssential (pullBody W V J K hi hj A B ma mb h) ∧
      NativeCocont (pullBody W V J K hi hj A B ma mb h) := by
  let p := reverseUniversal W V J K hi hj A B ma mb h
  have l := bodyReturn V W K J hj hi B A mb ma p h
  have r := bodyReturn W V J K hi hj A B ma mb h p
  exact ⟨strictCriterion _ _ l r,strictCocont _ _ l r⟩

theorem bodyWeights {E : Type t} [Bicategory.{u,u} E]
    (T : Pseudofunctor (InducedBicategory _ (fun x : Subtype (StackObjects W A) => x.val)) E) :
    NativeCocont ((pullBody W V J K hi hj A B ma mb h).comp T) ↔ NativeCocont T := by
  let p := reverseUniversal W V J K hi hj A B ma mb h
  exact cocontTransportIff _ _ (bodyReturn V W K J hj hi B A mb ma p h)
    (bodyReturn W V J K hi hj A B ma mb h p) T

theorem etaBodyIff :
    Nonempty (Bicategory.Equivalence
      ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h)) (atlasEta W J hi A ma)) ↔
    ∃ t, ComponentTests ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h))
      (atlasEta W J hi A ma) t :=
  comparisonIff _ _

/-- Allow all comparisons, not just the chosen strict change of coordinates. -/
def BodyComparison : Prop :=
  ∃ F : Pseudofunctor (InducedBicategory _ (fun x : Subtype (StackObjects V B) => x.val))
      (InducedBicategory _ (fun x : Subtype (StackObjects W A) => x.val)),
    LocalAndEssential F ∧ NativeCocont F ∧
    Nonempty (Bicategory.Equivalence ((atlasEta V K hj B mb).comp F) (atlasEta W J hi A ma))

theorem bodyComparisonIff :
    BodyComparison W V J K hi hj A B ma mb ↔
    ∃ G : Pseudofunctor (InducedBicategory _ (fun x : Subtype (StackObjects W A) => x.val))
      (InducedBicategory _ (fun x : Subtype (StackObjects W A) => x.val)),
      LocalAndEssential G ∧ NativeCocont G ∧
      ∃ t, ComponentTests ((atlasEta V K hj B mb).comp
        ((pullBody W V J K hi hj A B ma mb h).comp G)) (atlasEta W J hi A ma) t := by
  let p := reverseUniversal W V J K hi hj A B ma mb h
  have a := bodyUniversal W V J K hi hj A B ma mb h
  have b := bodyUniversal V W K J hj hi B A mb ma p
  constructor
  · rintro ⟨F,l,c,e⟩
    refine ⟨(pullBody V W K J hj hi B A mb ma p).comp F,compositeCriterion _ _ b.1 l,
      compCocont _ _ b.2 c,?_⟩
    rw [← pseudoAssocEq (pullBody W V J K hi hj A B ma mb h) _ F,bodyReturn V W K J hj hi B A mb ma p h,leftIdentityEq]
    exact (comparisonIff _ _).mp e
  · rintro ⟨G,l,c,t⟩
    exact ⟨(pullBody W V J K hi hj A B ma mb h).comp G,compositeCriterion _ _ a.1 l,
      compCocont _ _ a.2 c,(comparisonIff _ _).mpr t⟩

theorem fixedLocalization (A' : RefinementAtlas.{u,u,v} (LocalizedContext W))
    (m' : matchesAtlas J A') :
    BodyComparison W W J J hi hi A A' ma m' := by
  let e := commonTopology J hi A' A m' ma
  have l := changeReturn _ _ e
  have r := changeReturn _ _ e.symm
  refine ⟨changeSite _ _ e,strictCriterion _ _ l r,strictCocont _ _ l r,?_⟩
  rw [(atlasComparison W J hi A' m' A ma).1]
  exact ⟨Bicategory.Equivalence.mkOfAdjointifyCounit (f := 𝟙 _) (g := 𝟙 _)
    (λ_ (𝟙 _)).symm (λ_ (𝟙 _))⟩

open Kuu.F112.Physical

theorem physicalBody (U : MorphismProperty Site)
    (hu : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
    (D : RefinementAtlas.{0,0,w} (LocalizedContext U)) (d : ∀ x, Nonempty (D.Index x)) :
    ∃ F : Pseudofunctor
      (InducedBicategory _ (fun x : Subtype (StackObjects physicalMarks localizedFaceAtlas) => x.val))
      (InducedBicategory _ (fun x : Subtype (StackObjects U D) => x.val)),
      LocalAndEssential F ∧ NativeCocont F :=
  let k := (physicalComparison U hu D).mpr d
  ⟨pullBody _ _ _ _ hu physicalIso D localizedFaceAtlas _ _ k,
    bodyUniversal _ _ _ _ hu physicalIso D localizedFaceAtlas _ _ k⟩

end
#print axioms ComponentTests
#print axioms testsIff
#print axioms comparisonIff
#print axioms comparisonObstruction
#print axioms StackObjects
#print axioms indexMap
#print axioms indexReturn
#print axioms reverseUniversal
#print axioms indexStack
#print axioms pullBody
#print axioms bodyReturn
#print axioms bodyUniversal
#print axioms bodyWeights
#print axioms etaBodyIff
#print axioms BodyComparison
#print axioms bodyComparisonIff
#print axioms fixedLocalization
#print axioms physicalBody
end KUOS.Architecture.DependentOriginationEtaV90
