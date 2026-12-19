import KUOS.Architecture.DependentOriginationEtaV10

/-! Pointwise detection of adjoint equivalences and the essential image for a fixed diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV10
open KUOS.DependentOriginationPointwiseInverseNaturalityV4_81
open KUOS.DependentOriginationPointwiseInverseCoherenceV4_82
open KUOS.Architecture.DependentOriginationEtaV9
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV5

open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV7
open KUOS.Architecture.DependentOriginationEtaV8
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section

section Pointwise
universe uB vB wB uH vH
variable {B : Type uB} [Bicategory.{wB,vB} B]
  {R S : Pseudofunctor B Cat.{vH,uH}}

/-- Use the two existing inverse constructions. The forward arrow is unchanged. -/
def promote (c : R ⟶ S) (hc : ∀ U, (c.app U).toFunctor.IsEquivalence) :
    Bicategory.Equivalence R S := by
  let d := pointwiseInverseStrongTrans c hc
  have hd : ∀ U, (d.app U).toFunctor.IsEquivalence := by
    intro U
    change (pointwiseInverseEquivalence c hc U).inverse.IsEquivalence
    exact CategoryTheory.Equivalence.isEquivalence_inverse _
  let unitIsoLocal := pointwiseInverseUnitModification c hc
  let counitIsoLocal := alternatingRetractions_counit c d (pointwiseInverseStrongTrans d hd)
    unitIsoLocal (pointwiseInverseUnitModification d hd)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := c) (g := d) unitIsoLocal counitIsoLocal

theorem promote_hom (c : R ⟶ S) (hc : ∀ U, (c.app U).toFunctor.IsEquivalence) :
    (promote c hc).hom = c := rfl

theorem componentEquivalence (e : Bicategory.Equivalence R S) (U : B) :
    (e.hom.app U).toFunctor.IsEquivalence := by
  let D := CategoryTheory.Equivalence.mk (e.hom.app U).toFunctor (e.inv.app U).toFunctor
    (Cat.Hom.toNatIso (modificationAt e.unit U))
    (Cat.Hom.toNatIso (modificationAt e.counit U))
  exact (show D.functor.IsEquivalence by infer_instance)

theorem promote_iff (c : R ⟶ S) :
    (∃ e : Bicategory.Equivalence R S, e.hom = c) ↔
      ∀ U, (c.app U).toFunctor.IsEquivalence := by
  constructor
  · rintro ⟨e, rfl⟩
    exact componentEquivalence e
  · intro hc
    exact ⟨promote c hc, promote_hom c hc⟩

end Pointwise

section Density
universe uLC wLC
variable {C : Type uLC} [Category.{uLC} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uLC,uLC,wLC} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uLC,uLC})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A) Cat.{uLC,uLC})


variable (γ : (stackYoneda W A h).comp (stackExtension W A G) ⟶ (stackYoneda W A h).comp V)

def PreservesPresentation : Prop :=
  ∀ (X : DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A)
    (Z : Cat.{uLC,uLC}), (coneComparison (localizedNerve W A h X) G
      (legCone W A h G V (coYonedaStrong W A h G ≫ γ) X) Z).IsEquivalence

theorem densityPromotion_iff :
    (∃ e : Bicategory.Equivalence (stackExtension W A G) V,
      e.hom = extendStrong W A h G V γ) ↔ PreservesPresentation W A h G V γ := by
  rw [promote_iff]
  exact forall_congr' (fun X => densityAt_iff W A h G V X γ)

/-- For a fixed diagram, allow the comparison on generators to vary. -/
theorem extensionImage_iff :
    Nonempty (Bicategory.Equivalence (stackExtension W A G) V) ↔
      ∃ δ : (stackYoneda W A h).comp (stackExtension W A G) ⟶ (stackYoneda W A h).comp V,
        PreservesPresentation W A h G V δ := by
  constructor
  · rintro ⟨e⟩
    let P := probeRestriction (stackYoneda W A h) (stackExtension W A G) V
    letI : P.IsEquivalence := stackRestrictionIsEquivalence W A h G V
    let δ := P.obj e.hom
    let i : extendStrong W A h G V δ ≅ e.hom :=
      P.preimageIso (extendStrongRecovery W A h G V δ)
    refine ⟨δ, ?_⟩
    intro X
    exact (densityAt_iff W A h G V X δ).mp
      ((CategoryTheory.Functor.isEquivalence_iff_of_iso
        (Cat.Hom.toNatIso (modificationAt i X))).mpr (componentEquivalence e X))
  · rintro ⟨δ, hδ⟩
    obtain ⟨e, _⟩ := (densityPromotion_iff W A h G V δ).mpr hδ
    exact ⟨e⟩

end Density

section PhysicalUniversality
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalExtensionImage
    (V : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0}
      (W := physicalMarks) localizedFaceAtlas) Cat.{0,0}) :
    let G := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift
    let h := groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    Nonempty (Bicategory.Equivalence (stackExtension physicalMarks localizedFaceAtlas G) V) ↔
      ∃ δ : (stackYoneda physicalMarks localizedFaceAtlas h).comp
        (stackExtension physicalMarks localizedFaceAtlas G) ⟶
        (stackYoneda physicalMarks localizedFaceAtlas h).comp V,
        PreservesPresentation physicalMarks localizedFaceAtlas h G V δ := by
  exact extensionImage_iff _ _ _ _ _

end PhysicalUniversality
end
#print axioms promote
#print axioms promote_hom
#print axioms componentEquivalence
#print axioms promote_iff
#print axioms PreservesPresentation
#print axioms densityPromotion_iff
#print axioms extensionImage_iff
#print axioms physicalExtensionImage
end KUOS.Architecture.DependentOriginationEtaV11
