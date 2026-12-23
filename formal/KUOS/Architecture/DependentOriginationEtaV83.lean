import KUOS.Architecture.DependentOriginationEtaV82
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Intrinsic extension image of eta and the exact boundary of the original unit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV83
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


section Intrinsic
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

/-- Image of the actual chart unit, with no independent topology parameter. -/
def extendsAtlas : Prop :=
  realizes W (readSite hi A.generatedTopology) hi R A (readMatches hi A)

theorem imageCriterion :
    extendsAtlas W hi A R ↔ rawAdmissible W (readSite hi A.generatedTopology) R :=
  realizesIff W _ hi R A (readMatches hi A)

theorem uniqueSite :
    ∃! J : GrothendieckTopology (LocalizedContext W),
      ∀ Z, extendsAtlas W hi A Z ↔ rawAdmissible W J Z := by
  refine ⟨readSite hi A.generatedTopology, imageCriterion W hi A, ?_⟩
  intro J h
  have e : rawAdmissible W J = extendsAtlas W hi A :=
    funext fun Z => propext (h Z).symm
  calc
    J = reconstruct W (rawAdmissible W J) := (reconstructAdmissible W J hi).symm
    _ = reconstruct W (extendsAtlas W hi A) := congrArg (reconstruct W) e
    _ = _ := reconstructExtensions W _ hi A (readMatches hi A)

theorem chartBoundary (z : LocalizedContext W) :
    (⊥ : Sieve z) ∈ readSite hi A.generatedTopology z ↔
      ∃ y : LocalizedContext W, (¬ Nonempty (A.Index y)) ∧ Nonempty (y ⟶ z) :=
  (matchesIff _ hi A).mp (readMatches hi A) z

def boundaryCondition : Prop :=
  ∀ x : C, (∃ y : LocalizedContext W, (¬ Nonempty (A.Index y)) ∧
    Nonempty (y ⟶ W.Q.obj x)) → IsEmpty (R.obj ⟨x⟩)

theorem imageFactor :
    extendsAtlas W hi A R ↔
      boundaryCondition W A R ∧ HasHigherLocalizationFactorization (W := W) R := by
  rw [imageCriterion]
  constructor
  · intro h
    exact ⟨fun x hx => (boundaryEmpty W _ R).mp h.1 x ((chartBoundary W hi A _).mpr hx),
      rawFactor W _ R h⟩
  · rintro ⟨b, ⟨P⟩⟩
    exact ⟨(boundaryEmpty W _ R).mpr fun x hx => b x ((chartBoundary W hi A _).mp hx),
      P, catWeights P.lift⟩

theorem imageFlat (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    extendsAtlas W hi A R ↔ boundaryCondition W A R ∧ GeneratedHolonomyTrivial W R D :=
  (imageFactor W hi A R).trans (and_congr Iff.rfl (factorizationIffFlat W R D))

theorem detectorTest (x : C) :
    extendsAtlas W hi A (detector W x) ↔
      ¬ ∃ y : LocalizedContext W, (¬ Nonempty (A.Index y)) ∧ Nonempty (y ⟶ W.Q.obj x) :=
  (imageCriterion W hi A _).trans ((detectorIff W _ x).trans (not_congr (chartBoundary W hi A _)))

theorem allDetectors :
    (∀ x : C, extendsAtlas W hi A (detector W x)) ↔ ∀ y, Nonempty (A.Index y) := by
  constructor
  · intro h y
    obtain ⟨x, hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op y))
    have e : W.Q.obj x = y := congrArg (fun t => t.unop.unop) hx
    subst y
    by_contra k
    exact (detectorTest W hi A x).mp (h x) ⟨_,k,⟨𝟙 _⟩⟩
  · intro h x
    apply (detectorTest W hi A x).mpr
    rintro ⟨y,k,_⟩
    exact k (h y)

variable (B : RefinementAtlas.{u,u,v} (LocalizedContext W)) (hn : ∀ y, Nonempty (B.Index y))

theorem extensionBridge :
    extendsAtlas W hi A R ↔ boundaryCondition W A R ∧ CocontinuousExtension W B hi hn R :=
  (imageFactor W hi A R).trans (and_congr Iff.rfl (essentialImage W B hi hn R).symm)

theorem originalDetector (x : C) : CocontinuousExtension W B hi hn (detector W x) := by
  obtain ⟨P,_⟩ := detectorLift W x
  exact (essentialImage W B hi hn _).mpr ⟨P⟩

theorem sameImageIff :
    (∀ Z, extendsAtlas W hi A Z ↔ CocontinuousExtension W B hi hn Z) ↔
      ∀ y, Nonempty (A.Index y) := by
  constructor
  · exact fun h => (allDetectors W hi A).mp fun x => (h _).mpr (originalDetector W hi B hn x)
  · intro h Z
    rw [extensionBridge W hi A Z B hn]
    refine ⟨And.right, fun k => ⟨?_,k⟩⟩
    rintro x ⟨y,hy,_⟩
    exact (hy (h y)).elim

theorem lostDetector :
    (∃ y, ¬ Nonempty (A.Index y)) ↔
      ∃ x : C, CocontinuousExtension W B hi hn (detector W x) ∧
        ¬ extendsAtlas W hi A (detector W x) ∧ Nonempty ((detector W x).obj ⟨x⟩) := by
  constructor
  · rintro ⟨y,k⟩
    have h : ¬ ∀ x : C, extendsAtlas W hi A (detector W x) :=
      fun t => k ((allDetectors W hi A).mp t y)
    obtain ⟨x,hx⟩ := not_forall.mp h
    exact ⟨x,originalDetector W hi B hn x,hx,detected W x⟩
  · rintro ⟨x,_,k,_⟩
    exact not_forall.mp fun h => k ((allDetectors W hi A).mpr h x)

theorem fullDomain :
    etaDomain W (readSite hi B.generatedTopology) hi B hn = PreservesAllInternal W B := by
  funext V
  exact propext (etaDomainIff W _ hi B hn V (readMatches hi B) (fun P => catWeights P.lift))

theorem intrinsicComparison :
    LocalAndEssential (atlasRes W (readSite hi B.generatedTopology) hi B (readMatches hi B)) ∧
    LocalAndEssential (etaRestriction W B hi hn) ∧
    etaDomain W (readSite hi B.generatedTopology) hi B hn = PreservesAllInternal W B ∧
    (∀ Z, extendsAtlas W hi B Z ↔ CocontinuousExtension W B hi hn Z) :=
  ⟨intrinsicCriterion W hi B, etaCriterion W B hi hn, fullDomain W hi B hn,
    (sameImageIff W hi B B hn).mpr hn⟩

end Intrinsic

open KUOS.Architecture.DependentOriginationEtaV21
open KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV15
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV13
open KUOS.Architecture.DependentOriginationEtaV12
open KUOS.Architecture.DependentOriginationEtaV10
open KUOS.DependentOriginationPointwiseInverseNaturalityV4_81
open KUOS.DependentOriginationPointwiseInverseCoherenceV4_82
open KUOS.Architecture.DependentOriginationEtaV9
open KUOS.Architecture.DependentOriginationEtaV8
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.DependentOriginationExactUniversalTargetNaturalityV4_55
open Kuu.F112.Physical
theorem physicalExtensionImage (R : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R) :
    extendsAtlas physicalMarks physicalIso localizedFaceAtlas R ↔ physicalCondition R D :=
  ((sameImageIff physicalMarks physicalIso localizedFaceAtlas localizedFaceAtlas
    physicalNonempty).mpr physicalNonempty R).trans
      (KUOS.Architecture.DependentOriginationEtaV22.physicalImage R D)

end
#print axioms extendsAtlas
#print axioms imageCriterion
#print axioms uniqueSite
#print axioms chartBoundary
#print axioms boundaryCondition
#print axioms imageFactor
#print axioms imageFlat
#print axioms detectorTest
#print axioms allDetectors
#print axioms extensionBridge
#print axioms originalDetector
#print axioms sameImageIff
#print axioms lostDetector
#print axioms fullDomain
#print axioms intrinsicComparison
#print axioms physicalExtensionImage
end KUOS.Architecture.DependentOriginationEtaV83
