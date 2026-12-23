import KUOS.Architecture.DependentOriginationEtaV84
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Changing the presentation of localization. The empty-cover profile is separate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV85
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
variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)

theorem mutualIff : localizedMarks W = localizedMarks V ↔
    W ≤ localizedMarks V ∧ V ≤ localizedMarks W := by
  rw [le_antisymm_iff, saturationOrder, saturationOrder]

def changeQ (h : W ≤ localizedMarks V) : LocalizedContext W ⥤ LocalizedContext V :=
  Localization.Construction.lift V.Q (show W.IsInvertedBy V.Q from fun _ _ f hf => h f hf)

theorem changeQFac (h : W ≤ localizedMarks V) : W.Q ⋙ changeQ W V h = V.Q :=
  Localization.Construction.fac V.Q (show W.IsInvertedBy V.Q from fun _ _ f hf => h f hf)

theorem changeQReturn (h : W ≤ localizedMarks V) (k : V ≤ localizedMarks W) :
    changeQ W V h ⋙ changeQ V W k = 𝟭 (LocalizedContext W) := by
  apply Localization.Construction.uniq (W := W)
  change (W.Q ⋙ changeQ W V h) ⋙ changeQ V W k = W.Q
  rw [changeQFac, changeQFac]

def changeEquiv (h : localizedMarks W = localizedMarks V) :
    LocalizedContext W ≌ LocalizedContext V :=
  let a := (mutualIff W V).mp h
  CategoryTheory.Equivalence.mk (changeQ W V a.1) (changeQ V W a.2)
    (eqToIso (changeQReturn W V a.1 a.2).symm) (eqToIso (changeQReturn V W a.2 a.1))

theorem changeUnit (h : W ≤ localizedMarks V) :
    higherPresentationUnitFunctor W ⋙ (changeQ W V h).op.op = higherPresentationUnitFunctor V := by
  change (W.Q ⋙ changeQ W V h) ⋙ opOp (LocalizedContext V) = V.Q ⋙ opOp (LocalizedContext V)
  rw [changeQFac]

theorem restrictChange (h : W ≤ localizedMarks V)
    (L : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u}) :
    restrictHigherLocalizedSystem W ((changeQ W V h).op.op.toPseudofunctor.comp L) =
      restrictHigherLocalizedSystem V L := by
  unfold restrictHigherLocalizedSystem
  rw [← pseudoAssocEq, ordinaryCompEq, changeUnit]

theorem pullFactors (h : W ≤ localizedMarks V) (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))
    (r : factors V R) : factors W R := by
  obtain ⟨P⟩ := r
  let L := (changeQ W V h).op.op.toPseudofunctor.comp P.lift
  have e : restrictHigherLocalizedSystem W L = restrictHigherLocalizedSystem V P.lift :=
    restrictChange W V h P.lift
  have z : ∃ t : restrictHigherLocalizedSystem W L ⟶ R,
      ∀ x : C, (t.app ⟨x⟩).toFunctor.IsEquivalence := by
    rw [e]
    exact ⟨P.comparison, P.comparison_isEquivalence⟩
  obtain ⟨t,ht⟩ := z
  exact ⟨⟨L,t,ht⟩⟩

theorem factorOrderIff : (∀ R, factors V R → factors W R) ↔ localizedMarks W ≤ localizedMarks V := by
  constructor
  · intro h
    rw [← observedFactors W, ← observedFactors V]
    exact fun _ _ f k R r => k R (h R r)
  · intro h
    exact pullFactors W V ((saturationOrder W V).mp h)

theorem factorImageIff :
    (∀ R, factors W R ↔ factors V R) ↔ localizedMarks W = localizedMarks V := by
  constructor
  · intro h
    rw [← observedFactors W, ← observedFactors V]
    exact congrArg observed (funext fun R => propext (h R))
  · intro h R
    exact ⟨(factorOrderIff V W).mpr h.ge R, (factorOrderIff W V).mpr h.le R⟩

theorem flatTransfer (h : localizedMarks W = localizedMarks V)
    (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))
    (a : PointwiseWAdjointEquivalenceData (W := W) R)
    (b : PointwiseWAdjointEquivalenceData (W := V) R) :
    GeneratedHolonomyTrivial W R a ↔ GeneratedHolonomyTrivial V R b :=
  (factorizationIffFlat W R a).symm.trans
    (((factorImageIff W V).mpr h R).trans (factorizationIffFlat V R b))

variable (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))

def boundaryIncludes : Prop :=
  ∀ x : C, (⊥ : Sieve (V.Q.obj x)) ∈ K (V.Q.obj x) →
    (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x)

theorem admissibleTransfer (h : V ≤ localizedMarks W) :
    (∀ R, rawAdmissible W J R → rawAdmissible V K R) ↔ boundaryIncludes W V J K := by
  constructor
  · intro t x hx
    apply (evaluatedEmpty W J x).mp
    exact fun R r => (boundaryEmpty V K R).mp (t R r).1 x hx
  · intro k R r
    obtain ⟨P⟩ := pullFactors V W h R (rawFactor W J R r)
    exact ⟨(boundaryEmpty V K R).mpr fun x hx => (boundaryEmpty W J R).mp r.1 x (k x hx),
      P, catWeights P.lift⟩

theorem admissibleIffProfile (h : localizedMarks W = localizedMarks V) :
    (∀ R, rawAdmissible W J R ↔ rawAdmissible V K R) ↔
    ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) ↔
      (⊥ : Sieve (V.Q.obj x)) ∈ K (V.Q.obj x) := by
  obtain ⟨a,b⟩ := (mutualIff W V).mp h
  have l := admissibleTransfer W V J K b
  have r := admissibleTransfer V W K J a
  exact ⟨fun t x => ⟨r.mp (fun R => (t R).mpr) x, l.mp (fun R => (t R).mp) x⟩,
    fun t R => ⟨l.mpr (fun x => (t x).mpr) R, r.mpr (fun x => (t x).mp) R⟩⟩

theorem detectorLoss (x : C) (l : (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x))
    (r : (⊥ : Sieve (V.Q.obj x)) ∈ K (V.Q.obj x)) :
    rawAdmissible W J (detector W x) ∧ ¬ rawAdmissible V K (detector W x) :=
  ⟨(detectorIff W J x).mpr l, fun t =>
    ((boundaryEmpty V K _).mp t.1 x r).false (detected W x).some⟩

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext V))

include hi hj in
theorem groupoidSame : localizedMarks W = localizedMarks V :=
  (mutualIff W V).mpr ⟨fun _ _ f _ => hj (V.Q.map f), fun _ _ f _ => hi (W.Q.map f)⟩

theorem etaImageIff :
    (∀ R, extendsAtlas W hi A R ↔ extendsAtlas V hj B R) ↔
    ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ readSite hi A.generatedTopology (W.Q.obj x) ↔
      (⊥ : Sieve (V.Q.obj x)) ∈ readSite hj B.generatedTopology (V.Q.obj x) := by
  simp only [imageCriterion]
  exact admissibleIffProfile W V _ _ (groupoidSame W V hi hj)

theorem originalTransfer (ha : ∀ x, Nonempty (A.Index x)) (hb : ∀ x, Nonempty (B.Index x))
    (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    CocontinuousExtension W A hi ha R ↔ CocontinuousExtension V B hj hb R :=
  (essentialImage W A hi ha R).trans
    (((factorImageIff W V).mpr (groupoidSame W V hi hj) R).trans (essentialImage V B hj hb R).symm)

variable (ma : matchesAtlas J A) (mb : matchesAtlas K B)
  (ok : ∀ R, rawAdmissible W J R ↔ rawAdmissible V K R)

def moveRaw := includeFull (rawAdmissible W J) (rawAdmissible V K) (fun R => (ok R).mp)

def moveRestriction := (atlasRes W J hi A ma).comp (moveRaw W V J K ok)

def moveExtensions := (moveRestriction W V J K hi A ma ok).comp (atlasReverse V K hj B mb)

theorem moveUniversal :
    LocalAndEssential (moveExtensions W V J K hi hj A B ma mb ok) ∧
    Nonempty (Bicategory.Equivalence
      ((moveExtensions W V J K hi hj A B ma mb ok).comp (atlasRes V K hj B mb))
      (moveRestriction W V J K hi A ma ok)) := by
  have t : LocalAndEssential (moveRaw W V J K ok) :=
    (includeCriterionIff _ _ _ (rawMove W J)).mpr fun R => (ok R).mpr
  exact ⟨compositeCriterion _ _
    (compositeCriterion _ _ (atlasUniversal W J hi A ma).1 t)
    (atlasUniversal V K hj B mb).2.1,
    ⟨comparisonSquare _ _ _ (counitEquivalence
      (presentedWhitehead V K hj B.generatedTopology ((matchesGenerated K hj B).mp mb)))⟩⟩

end
#print axioms mutualIff
#print axioms changeQ
#print axioms changeQFac
#print axioms changeQReturn
#print axioms changeEquiv
#print axioms changeUnit
#print axioms restrictChange
#print axioms pullFactors
#print axioms factorOrderIff
#print axioms factorImageIff
#print axioms flatTransfer
#print axioms boundaryIncludes
#print axioms admissibleTransfer
#print axioms admissibleIffProfile
#print axioms detectorLoss
#print axioms groupoidSame
#print axioms etaImageIff
#print axioms originalTransfer
#print axioms moveRaw
#print axioms moveRestriction
#print axioms moveExtensions
#print axioms moveUniversal
end KUOS.Architecture.DependentOriginationEtaV85
