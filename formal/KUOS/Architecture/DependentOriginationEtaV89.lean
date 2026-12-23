import KUOS.Architecture.DependentOriginationEtaV88
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Detection and reconstruction of comparisons over eta for Cat-valued cocontinuous extensions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV89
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

variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext V))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)

def ExtensionObjects :=
  fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype
    (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} =>
      F.IsStack A.generatedTopology) => x.val)) Cat.{u,u} => NativeCocont X

/-- Only essential surjectivity and individual equivalences over C are required here. -/
def PointwiseComparison : Prop :=
  ∃ T : Pseudofunctor (InducedBicategory _ (fun x : Subtype (ExtensionObjects W A) => x.val))
      (InducedBicategory _ (fun x : Subtype (ExtensionObjects V B) => x.val)),
    (∀ Y, ∃ X, Nonempty (Bicategory.Equivalence (T.obj X) Y)) ∧
    ∀ X, Nonempty (Bicategory.Equivalence
      ((atlasEta V K hj B mb).comp (T.obj X).val) ((atlasEta W J hi A ma).comp X.val))

/-- A comparison over the underlying raw systems, with both round trips. -/
def UniversalComparison : Prop :=
  ∃ (i : ∀ R, rawAdmissible W J R → rawAdmissible V K R)
    (T : Pseudofunctor (InducedBicategory _ (fun x : Subtype (ExtensionObjects W A) => x.val))
      (InducedBicategory _ (fun x : Subtype (ExtensionObjects V B) => x.val)))
    (S : Pseudofunctor (InducedBicategory _ (fun x : Subtype (ExtensionObjects V B) => x.val))
      (InducedBicategory _ (fun x : Subtype (ExtensionObjects W A) => x.val))),
    LocalAndEssential T ∧ LocalAndEssential S ∧
    Nonempty (Bicategory.Equivalence (Pseudofunctor.id _) (T.comp S)) ∧
    Nonempty (Bicategory.Equivalence (S.comp T) (Pseudofunctor.id _)) ∧
    Nonempty (Bicategory.Equivalence (T.comp (atlasRes V K hj B mb))
      ((atlasRes W J hi A ma).comp (includeFull _ _ i)))

theorem pointwiseNecessary (p : PointwiseComparison W V J K hi hj A B ma mb) :
    rawAdmissible W J = rawAdmissible V K := by
  obtain ⟨T,s,q⟩ := p
  funext R
  apply propext
  constructor
  · intro r
    obtain ⟨X,⟨e⟩⟩ := (atlasUniversal W J hi A ma).1.2 ⟨R,r⟩
    obtain ⟨z⟩ := q X
    have a := carry (InducedBicategory.forget
      (F := fun x : Subtype (rawAdmissible W J) => x.val)).toPseudofunctor e
    exact rawMove V K _ R (chain z a) ((atlasRes V K hj B mb).obj (T.obj X)).property
  · intro r
    obtain ⟨Y,⟨e⟩⟩ := (atlasUniversal V K hj B mb).1.2 ⟨R,r⟩
    obtain ⟨X,⟨b⟩⟩ := s Y
    obtain ⟨z⟩ := q X
    let back := Bicategory.Equivalence.mkOfAdjointifyCounit
      (f := z.inv) (g := z.hom) z.counit.symm z.unit.symm
    have a := carry (InducedBicategory.forget
      (F := fun x : Subtype (rawAdmissible V K) => x.val)).toPseudofunctor
      (chain (carry (atlasRes V K hj B mb) b) e)
    exact rawMove W J _ R (chain back a) ((atlasRes W J hi A ma).obj X).property

theorem universalPointwise (p : UniversalComparison W V J K hi hj A B ma mb) :
    PointwiseComparison W V J K hi hj A B ma mb := by
  obtain ⟨i,T,S,t,_,_,_,⟨q⟩⟩ := p
  refine ⟨T,t.2,fun X => ⟨?_⟩⟩
  exact carry (InducedBicategory.forget
    (F := fun x : Subtype (rawAdmissible V K) => x.val)).toPseudofunctor (atObject q X)

theorem buildComparison (h : rawAdmissible W J = rawAdmissible V K) :
    UniversalComparison W V J K hi hj A B ma mb := by
  have ok : ∀ R, rawAdmissible W J R ↔ rawAdmissible V K R := fun R => (congrFun h R).to_iff
  obtain ⟨t,q⟩ := moveUniversal W V J K hi hj A B ma mb ok
  let E := whiteheadOfCriterion _ t
  exact ⟨fun R => (ok R).mp,moveExtensions W V J K hi hj A B ma mb ok,
    reversePseudo E,t,reverseCriterion E,⟨(actualRoundtrips E).1.choose⟩,
    ⟨(actualRoundtrips E).2.choose⟩,q⟩

theorem universalIff :
    UniversalComparison W V J K hi hj A B ma mb ↔ rawAdmissible W J = rawAdmissible V K :=
  ⟨fun p => pointwiseNecessary W V J K hi hj A B ma mb
    (universalPointwise W V J K hi hj A B ma mb p),buildComparison W V J K hi hj A B ma mb⟩

theorem upgradeIff :
    PointwiseComparison W V J K hi hj A B ma mb ↔ UniversalComparison W V J K hi hj A B ma mb :=
  ⟨fun p => buildComparison W V J K hi hj A B ma mb
    (pointwiseNecessary W V J K hi hj A B ma mb p),universalPointwise W V J K hi hj A B ma mb⟩

theorem classificationIff :
    UniversalComparison W V J K hi hj A B ma mb ↔
    SameBoundary W V J K ∧ LiveAgreement W V J ∧ LoopAgreement W V J :=
  (universalIff W V J K hi hj A B ma mb).trans (imageClassification W V J K)

theorem boundaryIff :
    UniversalComparison W V J K hi hj A B ma mb ↔ SameBoundary W V J K := by
  rw [universalIff]
  exact ⟨boundaryNecessary W V J K,fun b => funext fun R =>
    propext ((admissibleIffProfile W V J K (groupoidSame W V hi hj)).mpr b R)⟩

theorem intrinsicIff :
    UniversalComparison W V (readSite hi A.generatedTopology) (readSite hj B.generatedTopology)
      hi hj A B (readMatches hi A) (readMatches hj B) ↔
    ∀ R, extendsAtlas W hi A R ↔ extendsAtlas V hj B R :=
  (boundaryIff W V _ _ hi hj A B (readMatches hi A) (readMatches hj B)).trans
    (etaImageIff W V hi hj A B).symm

theorem originalIff (hb : ∀ x, Nonempty (B.Index x)) :
    UniversalComparison W V (readSite hi A.generatedTopology) (readSite hj B.generatedTopology)
      hi hj A B (readMatches hi A) (readMatches hj B) ↔ ∀ x, Nonempty (A.Index x) := by
  rw [intrinsicIff]
  constructor
  · intro h
    apply (allDetectors W hi A).mp
    intro x
    apply (h _).mpr
    apply ((sameImageIff V hj B B hb).mpr hb _).mpr
    obtain ⟨P,_⟩ := detectorLift W x
    exact (essentialImage V B hj hb _).mpr
      (((factorImageIff W V).mpr (groupoidSame W V hi hj) _).mp ⟨P⟩)
  · intro ha R
    exact ((sameImageIff W hi A A ha).mpr ha R).trans
      ((originalTransfer W V hi hj A B ha hb R).trans ((sameImageIff V hj B B hb).mpr hb R).symm)

theorem missingWitness (hb : ∀ x, Nonempty (B.Index x)) :
    ¬ UniversalComparison W V (readSite hi A.generatedTopology) (readSite hj B.generatedTopology)
      hi hj A B (readMatches hi A) (readMatches hj B) ↔
    ∃ x : C, extendsAtlas V hj B (detector W x) ∧ ¬ extendsAtlas W hi A (detector W x) := by
  constructor
  · intro n
    have k := mt (originalIff W V hi hj A B hb).mpr n
    have d := mt (allDetectors W hi A).mp k
    obtain ⟨x,hx⟩ := not_forall.mp d
    refine ⟨x,?_,hx⟩
    apply ((sameImageIff V hj B B hb).mpr hb _).mpr
    obtain ⟨P,_⟩ := detectorLift W x
    exact (essentialImage V B hj hb _).mpr
      (((factorImageIff W V).mpr (groupoidSame W V hi hj) _).mp ⟨P⟩)
  · rintro ⟨x,hx,n⟩ p
    exact n (((intrinsicIff W V hi hj A B).mp p _).mpr hx)

open Kuu.F112.Physical

theorem physicalComparison (U : MorphismProperty Site)
    (hu : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
    (D : RefinementAtlas.{0,0,w} (LocalizedContext U)) :
    UniversalComparison U physicalMarks (readSite hu D.generatedTopology)
      (readSite physicalIso localizedFaceAtlas.generatedTopology) hu physicalIso D localizedFaceAtlas
      (readMatches hu D) (readMatches physicalIso localizedFaceAtlas) ↔
    ∀ x, Nonempty (D.Index x) :=
  originalIff U physicalMarks hu physicalIso D localizedFaceAtlas physicalNonempty

end
#print axioms ExtensionObjects
#print axioms PointwiseComparison
#print axioms UniversalComparison
#print axioms pointwiseNecessary
#print axioms universalPointwise
#print axioms buildComparison
#print axioms universalIff
#print axioms upgradeIff
#print axioms classificationIff
#print axioms boundaryIff
#print axioms intrinsicIff
#print axioms originalIff
#print axioms missingWitness
#print axioms physicalComparison
end KUOS.Architecture.DependentOriginationEtaV89
