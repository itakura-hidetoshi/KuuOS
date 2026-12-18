import KUOS.Architecture.DependentOriginationEtaV9

/-! Detection of a universal cone and preservation of the chosen density presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV10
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

section Cone
universe u
variable {L : Type u} [Category.{u} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u})
  {B : Cat.{u,u}} (T : X ⟶ homDiagram G B)

/-- Cancel the weight equivalence from the actual comparison square. -/
theorem precompDetected (Z : Cat.{u,u}) (e : (coneComparison X G T Z).IsEquivalence) :
    ((CategoryTheory.Functor.whiskeringLeft (tensor X G) B Z).obj (realize T)).IsEquivalence := by
  letI : (restrictFunctor X G Z).IsEquivalence :=
    (show (weightEquivalence X G Z).functor.IsEquivalence by infer_instance)
  letI := (CategoryTheory.Functor.isEquivalence_iff_of_iso
    (compareRealization X G T Z)).mpr e
  exact CategoryTheory.Functor.isEquivalence_of_comp_right _ (restrictFunctor X G Z)

theorem realizationOfComparison
    (e : ∀ Z : Cat.{u,u}, (coneComparison X G T Z).IsEquivalence) :
    (realize T).IsEquivalence := by
  let E (Z : Cat.{u,u}) : CategoryTheory.Equivalence (B ⥤ Z) (tensor X G ⥤ Z) := by
    letI := precompDetected X G T Z (e Z)
    exact ((CategoryTheory.Functor.whiskeringLeft (tensor X G) B Z).obj (realize T)).asEquivalence
  let D := detectEquivalence (realize T) E (fun _ _ => rfl)
  exact (show D.functor.IsEquivalence by infer_instance)

theorem realization_iff :
    (realize T).IsEquivalence ↔ ∀ Z : Cat.{u,u}, (coneComparison X G T Z).IsEquivalence :=
  ⟨fun e Z => comparisonOfRealization X G T Z e, realizationOfComparison X G T⟩

end Cone

section Density
universe uLC wLC
variable {C : Type uLC} [Category.{uLC} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uLC,uLC,wLC} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uLC,uLC})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A) Cat.{uLC,uLC})
  (X : (DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A))

variable (γ : (stackYoneda W A h).comp (stackExtension W A G) ⟶ (stackYoneda W A h).comp V)

/-- The density presentation is tested with the specified comparison on generators. -/
theorem densityAt_iff :
    ((extendStrong W A h G V γ).app X).toFunctor.IsEquivalence ↔
      ∀ Z : Cat.{uLC,uLC}, (coneComparison (localizedNerve W A h X) G
        (legCone W A h G V (coYonedaStrong W A h G ≫ γ) X) Z).IsEquivalence := by
  rw [← realization_iff, ← CategoryTheory.Functor.isEquivalence_iff_of_iso
    (onNerve W A h G V γ X)]
  change (extendedValue W A h G V γ X).toFunctor.IsEquivalence ↔ _
  constructor
  · intro e
    letI := e
    infer_instance
  · intro e
    letI := e
    exact CategoryTheory.Functor.isEquivalence_of_comp_left
      (stackExtensionAtNerve W A G h X).functor _

end Density

section PhysicalUniversality
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalDensity
    (X : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)
    (Z : Cat.{0,0}) :
    (coneComparison (localizedNerve physicalMarks localizedFaceAtlas
      (groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty) X)
      ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
        (physicalLift S D k).lift)
      (lanCone physicalMarks localizedFaceAtlas
        (groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty)
        ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
          (physicalLift S D k).lift) X) Z).IsEquivalence :=
  (realization_iff _ _ _).mp (physicalLanRealization S D k X) Z

end PhysicalUniversality
end
#print axioms precompDetected
#print axioms realizationOfComparison
#print axioms realization_iff
#print axioms densityAt_iff
#print axioms physicalDensity
end KUOS.Architecture.DependentOriginationEtaV10
