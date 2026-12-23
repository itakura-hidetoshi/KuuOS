import KUOS.Architecture.DependentOriginationEtaV87
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Classification of admissible images without recovery assumptions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV88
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

variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))

def Fits (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) : Prop :=
  ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) → IsEmpty (R.obj ⟨x⟩)

def SameBoundary : Prop :=
  ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) ↔
    (⊥ : Sieve (V.Q.obj x)) ∈ K (V.Q.obj x)

def LiveAgreement : Prop :=
  ∀ ⦃x y : C⦄ (f : x ⟶ y), (⊥ : Sieve (W.Q.obj y)) ∉ J (W.Q.obj y) →
    (localizedMarks W f ↔ localizedMarks V f)

def LoopAgreement : Prop :=
  ∀ R, Fits W J R → ∀ (D : PointwiseWAdjointEquivalenceData (W := W) R)
    (E : PointwiseWAdjointEquivalenceData (W := V) R),
    GeneratedHolonomyTrivial W R D ↔ GeneratedHolonomyTrivial V R E

theorem boundaryNecessary (h : rawAdmissible W J = rawAdmissible V K) :
    SameBoundary W V J K := by
  intro x
  rw [← evaluatedEmpty W J x,← evaluatedEmpty V K x,h]

theorem liveIff (b : SameBoundary W V J K) :
    LiveAgreement W V J ↔ observed (rawAdmissible W J) = observed (rawAdmissible V K) := by
  constructor
  · intro l
    have t {x y : C} (f : x ⟶ y) :
        observed (rawAdmissible W J) f ↔ observed (rawAdmissible V K) f := by
      rw [observedIff,observedIff,← b y]
      by_cases k : (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y)
      · exact ⟨fun _ => Or.inr k,fun _ => Or.inr k⟩
      · exact or_congr (l f k) Iff.rfl
    exact le_antisymm (fun _ _ f => (t f).mp) (fun _ _ f => (t f).mpr)
  · intro h x y f k
    have t := observedIff W J f
    rw [h,observedIff,← b y] at t
    simpa only [or_iff_left k] using t.symm

theorem flatAtBoundary (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))
    (d : Fits W J R) (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    rawAdmissible W J R ↔ GeneratedHolonomyTrivial W R D := by
  rw [← recoveryIff, factorRecoveryIff,← supportsIff,← compatibleIff]
  exact ⟨fun h => h.1,fun h => ⟨h,d⟩⟩

theorem loopsNecessary (h : rawAdmissible W J = rawAdmissible V K) :
    LoopAgreement W V J := by
  intro R d D E
  have k : Fits V K R := fun x hx => d x ((boundaryNecessary W V J K h x).mpr hx)
  exact (flatAtBoundary W J R d D).symm.trans
    ((congrFun h R).to_iff.trans (flatAtBoundary V K R k E))

theorem observedData (h : observed (rawAdmissible W J) = observed (rawAdmissible V K))
    (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) (r : rawAdmissible W J R) :
    Nonempty (PointwiseWAdjointEquivalenceData (W := V) R) := by
  have k : V ≤ observed (rawAdmissible W J) := by
    rw [h]
    intro x y f hf
    exact (observedIff V K f).mpr (Or.inl (marksIncluded V f hf))
  exact ⟨pointwiseWAdjointEquivalenceDataOfAdmissible V ((observationOrder V _).mp k R r)⟩

theorem imageClassification :
    rawAdmissible W J = rawAdmissible V K ↔
      SameBoundary W V J K ∧ LiveAgreement W V J ∧ LoopAgreement W V J := by
  constructor
  · intro h
    have b := boundaryNecessary W V J K h
    exact ⟨b,(liveIff W V J K b).mpr (by rw [h]),loopsNecessary W V J K h⟩
  · rintro ⟨b,l,t⟩
    have h := (liveIff W V J K b).mp l
    funext R
    apply propext
    constructor
    · intro r
      have d : Fits W J R := ((compatibleIff W R J).mpr r).2
      have k : Fits V K R := fun x hx => d x ((b x).mpr hx)
      obtain ⟨D,_⟩ := ((compatibleIff W R J).mpr r).1
      obtain ⟨E⟩ := observedData W V J K h R r
      exact (flatAtBoundary V K R k E).mpr
        ((t R d D E).mp ((flatAtBoundary W J R d D).mp r))
    · intro r
      have k : Fits V K R := ((compatibleIff V R K).mpr r).2
      have d : Fits W J R := fun x hx => k x ((b x).mp hx)
      obtain ⟨E,_⟩ := ((compatibleIff V R K).mpr r).1
      obtain ⟨D⟩ := observedData V W K J h.symm R r
      exact (flatAtBoundary W J R d D).mpr
        ((t R d D E).mpr ((flatAtBoundary V K R k E).mp r))

theorem comparisonClassification :
    rawAdmissible W J = rawAdmissible V K ↔
    SameBoundary W V J K ∧ LiveAgreement W V J ∧
      ∀ R, Fits W J R → ∀ (D : PointwiseWAdjointEquivalenceData (W := W) R)
        (E : PointwiseWAdjointEquivalenceData (W := V) R),
        Recoverable W R D ↔ Recoverable V R E := by
  simp only [imageClassification,LoopAgreement,recoveryIff]

theorem hiddenDifference (h : rawAdmissible W J = rawAdmissible V K)
    {x y : C} (f : x ⟶ y) (a : localizedMarks W f) (n : ¬ localizedMarks V f) :
    (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y) ∧
    (⊥ : Sieve (V.Q.obj y)) ∈ K (V.Q.obj y) := by
  obtain ⟨b,l,_⟩ := (imageClassification W V J K).mp h
  have k : (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y) := by
    by_contra e
    exact n ((l f e).mp a)
  exact ⟨k,(b y).mp k⟩

theorem failureWitness (h : observed (rawAdmissible W J) = observed (rawAdmissible V K))
    (b : SameBoundary W V J K)
    (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))
    (r : rawAdmissible W J R) (n : ¬ rawAdmissible V K R) :
    ∃ (E : PointwiseWAdjointEquivalenceData (W := V) R)
      (X Y : LocalizationPaths V) (p : X ⟶ Y) (c : GeneratedLocalizationLoop V p),
      generatedHolonomy V R E c ≠ Iso.refl _ := by
  obtain ⟨E⟩ := observedData W V J K h R r
  have k : Fits V K R := fun x hx => ((compatibleIff W R J).mpr r).2 x ((b x).mpr hx)
  refine ⟨E,(recoveryFailure V R E).mp ?_⟩
  exact fun a => n ((flatAtBoundary V K R k E).mpr ((recoveryIff V R E).mp a))

theorem unrestrictedIff (h : rawAdmissible W J = rawAdmissible V K) :
    (∀ R, Supports W R ↔ Supports V R) ↔
    ∀ ⦃x y : C⦄ (f : x ⟶ y), (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y) →
      (localizedMarks W f ↔ localizedMarks V f) := by
  rw [transferIff]
  constructor
  · intro e x y f _
    rw [e]
  · intro k
    have l := ((imageClassification W V J K).mp h).2.1
    have t {x y : C} (f : x ⟶ y) : localizedMarks W f ↔ localizedMarks V f := by
      by_cases a : (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y)
      · exact k f a
      · exact l f a
    exact le_antisymm (fun _ _ f => (t f).mp) (fun _ _ f => (t f).mpr)

theorem totallySilent (s : ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x))
    (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    rawAdmissible W J R ↔ ∀ x : C, IsEmpty (R.obj ⟨x⟩) := by
  constructor
  · exact fun r x => (evaluatedEmpty W J x).mpr (s x) R r
  · intro d
    have a : IsHigherWAdmissible W R := by
      intro x y f _
      exact emptyEquivalence _ (d x) (d y)
    let D := pointwiseWAdjointEquivalenceDataOfAdmissible W a
    apply (flatAtBoundary W J R (fun x _ => d x) D).mpr
    intro X Y p c
    apply Iso.ext
    ext z
    exact ((d X.obj).false z).elim

theorem silentImages :
    rawAdmissible W ⊤ = rawAdmissible V ⊤ := by
  funext R
  exact propext ((totallySilent W ⊤ (fun _ => Set.mem_univ _) R).trans
    (totallySilent V ⊤ (fun _ => Set.mem_univ _) R).symm)

theorem silentSeparation (n : localizedMarks W ≠ localizedMarks V) :
    rawAdmissible W ⊤ = rawAdmissible V ⊤ ∧ ¬ (∀ R, Supports W R ↔ Supports V R) :=
  ⟨silentImages W V,fun h => n ((transferIff W V).mp h)⟩

open Kuu.F112.Physical

theorem physicalClassification (U : MorphismProperty Site)
    (L : GrothendieckTopology (LocalizedContext U))
    (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (E : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) :
    (rawAdmissible U L = extendsAtlas physicalMarks physicalIso localizedFaceAtlas) ↔
    (SameBoundary U physicalMarks L (readSite physicalIso localizedFaceAtlas.generatedTopology) ∧
     LiveAgreement U physicalMarks L ∧ LoopAgreement U physicalMarks L) ∧
    (rawAdmissible U L S ↔ Recoverable physicalMarks S E) := by
  have e : extendsAtlas physicalMarks physicalIso localizedFaceAtlas =
      rawAdmissible physicalMarks (readSite physicalIso localizedFaceAtlas.generatedTopology) :=
    funext fun Z => propext (imageCriterion physicalMarks physicalIso localizedFaceAtlas Z)
  constructor
  · intro h
    exact ⟨(imageClassification _ _ _ _).mp (h.trans e),by rw [h]; exact physicalRecoveryH S E⟩
  · intro h
    exact ((imageClassification _ _ _ _).mpr h.1).trans e.symm

end
#print axioms Fits
#print axioms SameBoundary
#print axioms LiveAgreement
#print axioms LoopAgreement
#print axioms boundaryNecessary
#print axioms liveIff
#print axioms flatAtBoundary
#print axioms loopsNecessary
#print axioms observedData
#print axioms imageClassification
#print axioms comparisonClassification
#print axioms hiddenDifference
#print axioms failureWitness
#print axioms unrestrictedIff
#print axioms totallySilent
#print axioms silentImages
#print axioms silentSeparation
#print axioms physicalClassification
end KUOS.Architecture.DependentOriginationEtaV88
