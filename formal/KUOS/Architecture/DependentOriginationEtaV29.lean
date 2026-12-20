import KUOS.Architecture.DependentOriginationEtaV27
import KUOS.DependentOriginationExactHigherAdmissibleV4_50

/-! Empty charts and the exact boundary of the flatness test.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV29
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV20
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactHigherAdmissibleV4_50
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u
open KUOS.DependentOriginationHigherStackDescentV2_8


variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,u} (LocalizedContext W))
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

/-- Test any supplied lift, independently of the comparison used to obtain it. -/
theorem testLift (H : HigherLocalizationFactorization (W := W) R) :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      IsHigherGrothendieckDescentComplete W A H.lift := by
  rw [isHigherDependentOriginationAdmissible_iff_stackFactorization]
  constructor
  · rintro ⟨K⟩
    exact stackBetweenLifts W A R H K.toHigherLocalizationFactorization K.isStack
  · intro h
    exact ⟨{ toHigherLocalizationFactorization := H, isStack := h }⟩

theorem restrictedTest (F : HigherLocalizedDescentSystem.{u,u,u,u} (W := W)) :
    IsHigherDependentOriginationAdmissible (W := W) A (restrictHigherLocalizedSystem W F) ↔
      IsHigherGrothendieckDescentComplete W A F := by
  let H : HigherLocalizationFactorization (W := W) (restrictHigherLocalizedSystem W F) :=
    { lift := F
      comparison := 𝟙 _
      comparison_isEquivalence := by
        intro x
        change (𝟭 (F.obj (.mk ((higherPresentationUnitFunctor W).obj x)))).IsEquivalence
        infer_instance }
  exact testLift W A _ H

/-- The same raw system works at every empty chart, including on a non-groupoid. -/
theorem emptyWitness (X : LocalizedContext W) (he : ¬ Nonempty (A.Index X)) :
    ∃ T : RawHigherContextualSystem.{u,u,u,u} (Context := C),
      HasHigherLocalizationFactorization (W := W) T ∧
      IsHigherWAdmissible W T ∧
      (∀ D : PointwiseWAdjointEquivalenceData (W := W) T, GeneratedHolonomyTrivial W T D) ∧
      ¬ IsHigherDependentOriginationAdmissible (W := W) A T := by
  let F : HigherLocalizedDescentSystem.{u,u,u,u} (W := W) :=
    emptySystem ((LocalizedContext W)ᵒᵖ)
  let T := restrictHigherLocalizedSystem W F
  have h : HasHigherLocalizationFactorization (W := W) T := by
    refine ⟨{ lift := F, comparison := 𝟙 _, comparison_isEquivalence := ?_ }⟩
    intro x
    change (𝟭 (F.obj (.mk ((higherPresentationUnitFunctor W).obj x)))).IsEquivalence
    infer_instance
  obtain ⟨a, _⟩ := (factorizationCriterion W T).mp h
  refine ⟨T, h, a, fun D => (factorizationIffFlat W T D).mp h, ?_⟩
  intro t
  obtain ⟨x⟩ := rootOfEmptyChart A F ((restrictedTest W A F).mp t) X he
  change Discrete (ULift.{u} Empty) at x
  exact x.as.down.elim

theorem necessaryCharts
    (h : ∀ T : RawHigherContextualSystem.{u,u,u,u} (Context := C),
      HasHigherLocalizationFactorization (W := W) T →
      IsHigherDependentOriginationAdmissible (W := W) A T) :
    ∀ X, Nonempty (A.Index X) := by
  intro X
  by_contra he
  obtain ⟨T, t, _, _, k⟩ := emptyWitness W A X he
  exact k (h T t)

variable (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)

include hi in
theorem sharpBoundary :
    (∀ T : RawHigherContextualSystem.{u,u,u,u} (Context := C),
      HasHigherLocalizationFactorization (W := W) T ↔
      IsHigherDependentOriginationAdmissible (W := W) A T) ↔
    ∀ X, Nonempty (A.Index X) := by
  refine ⟨fun h => necessaryCharts W A (fun T => (h T).mp), ?_⟩
  intro hn T
  rw [isHigherDependentOriginationAdmissible_iff_stackFactorization,
    ← hasExactHigherDependentOriginationPresentation_iff_stackFactorization]
  exact (exactOnGroupoid W A hi hn T).symm

include hi in
theorem sharpFlatness :
    (∀ T : RawHigherContextualSystem.{u,u,u,u} (Context := C),
      IsHigherDependentOriginationAdmissible (W := W) A T ↔
      ∃ D : PointwiseWAdjointEquivalenceData (W := W) T, GeneratedHolonomyTrivial W T D) ↔
    A.generatedTopology = ⊥ := by
  rw [generatedTopologyBotIffNonempty A hi, ← sharpBoundary W A hi]
  have e (T : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
      HasHigherLocalizationFactorization (W := W) T ↔
      ∃ D : PointwiseWAdjointEquivalenceData (W := W) T, GeneratedHolonomyTrivial W T D := by
    constructor
    · intro h
      obtain ⟨a, k⟩ := (factorizationCriterion W T).mp h
      exact ⟨pointwiseWAdjointEquivalenceDataOfAdmissible W a, k⟩
    · rintro ⟨D, k⟩
      exact (factorizationIffFlat W T D).mpr k
  exact ⟨fun h T => (e T).trans (h T).symm, fun h T => (h T).symm.trans (e T)⟩

end
#print axioms testLift
#print axioms restrictedTest
#print axioms emptyWitness
#print axioms necessaryCharts
#print axioms sharpBoundary
#print axioms sharpFlatness
end KUOS.Architecture.DependentOriginationEtaV29
