import KUOS.Architecture.DependentOriginationEtaV11

/-! Changing the weight of a Yoneda presentation and testing its preservation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV12
open KUOS.Architecture.DependentOriginationEtaV11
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

section Change
universe u
variable {L : Type u} [Category.{u} L]
  {P N : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}} (a : P ⟶ N)
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u})
  {B : Cat.{u,u}} (T : N ⟶ homDiagram G B) (Z : Cat.{u,u})

/-- Reindexing the cone and then comparing is restriction on the entire hom category. -/
def changeSquare :
    coneComparison P G (a ≫ T) Z ≅
      coneComparison N G T Z ⋙ Bicategory.precomp (homDiagram G Z) a := by
  refine NatIso.ofComponents (fun F => α_ a T (postDiagram G F)) ?_
  intro F H m
  exact Bicategory.associator_naturality_right a T (postCell G m)

theorem changeComparison_iff (hT : (coneComparison N G T Z).IsEquivalence) :
    (coneComparison P G (a ≫ T) Z).IsEquivalence ↔
      (Bicategory.precomp (homDiagram G Z) a).IsEquivalence := by
  letI := hT
  rw [CategoryTheory.Functor.isEquivalence_iff_of_iso (changeSquare a G T Z)]
  constructor
  · intro e
    letI := e
    exact CategoryTheory.Functor.isEquivalence_of_comp_left (coneComparison N G T Z) _
  · intro e
    letI := e
    infer_instance

theorem changeRealization_iff (hT : (realize T).IsEquivalence) :
    (realize (a ≫ T)).IsEquivalence ↔
      ∀ D : Cat.{u,u}, (Bicategory.precomp (homDiagram G D) a).IsEquivalence := by
  rw [realization_iff]
  exact forall_congr' (fun D => changeComparison_iff a G T D (comparisonOfRealization N G T D hT))

theorem tensorTest_iff :
    (tensorLeftMap G a).IsEquivalence ↔
      ∀ D : Cat.{u,u}, (Bicategory.precomp (homDiagram G D) a).IsEquivalence := by
  apply changeRealization_iff a G (universalCone N G)
  apply (realization_iff N G (universalCone N G)).mpr
  intro D
  exact (weightEquivalence N G D).isEquivalence_functor

theorem changeTensor_iff (hT : (realize T).IsEquivalence) :
    (realize (a ≫ T)).IsEquivalence ↔ (tensorLeftMap G a).IsEquivalence :=
  (changeRealization_iff a G T hT).trans (tensorTest_iff a G).symm

end Change

section Transport
universe u v w
variable {D : Type u} [Bicategory.{w,v} D] {P N R S : D}

/-- Transport a test along an equivalence of targets. -/
theorem transportTest (a : P ⟶ N) (e : Bicategory.Equivalence R S)
    (h : (Bicategory.precomp R a).IsEquivalence) :
    (Bicategory.precomp S a).IsEquivalence := by
  letI := h
  letI : (Bicategory.postcomp P e.hom).IsEquivalence := (densityPost P e).isEquivalence_inverse
  letI : (Bicategory.postcomp N e.hom).IsEquivalence := (densityPost N e).isEquivalence_inverse
  letI : (Bicategory.postcomp N e.hom ⋙ Bicategory.precomp S a).IsEquivalence :=
    (CategoryTheory.Functor.isEquivalence_iff_of_iso
      (Bicategory.associatorNatIsoMiddle a e.hom)).mp
        (show (Bicategory.precomp R a ⋙ Bicategory.postcomp P e.hom).IsEquivalence by infer_instance)
  exact CategoryTheory.Functor.isEquivalence_of_comp_left (Bicategory.postcomp N e.hom) _

end Transport

section Density
universe uLC wLC
variable {C : Type uLC} [Category.{uLC} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uLC,uLC,wLC} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uLC,uLC})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A) Cat.{uLC,uLC})


variable (γ : (stackYoneda W A h).comp (stackExtension W A G) ⟶ (stackYoneda W A h).comp V)

variable (X : DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A)
  {P : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{uLC,uLC}}
  (a : P ⟶ localizedNerve W A h X)

/-- Universality internal to stacks, with arbitrary weight P and Yoneda diagram fixed. -/
def PresentsStack : Prop :=
  ∀ Y : DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A,
    (densityAction W A h X Y ⋙ Bicategory.precomp (localizedNerve W A h Y) a).IsEquivalence

theorem presentsStack_iff :
    PresentsStack W A h X a ↔
      ∀ Y : DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A,
        (Bicategory.precomp (localizedNerve W A h Y) a).IsEquivalence := by
  constructor
  · intro e Y
    letI := densityAction_isEquivalence W A h X Y
    letI := e Y
    exact CategoryTheory.Functor.isEquivalence_of_comp_left (densityAction W A h X Y) _
  · intro e Y
    letI := densityAction_isEquivalence W A h X Y
    letI := e Y
    infer_instance

theorem yonedaPreservation_iff :
    (realize (a ≫ lanCone W A h G X)).IsEquivalence ↔ (tensorLeftMap G a).IsEquivalence :=
  changeTensor_iff a G _ (lanRealizationIsEquivalence W A h G X)

/-- A representative for each hom test suffices, without assuming stackification. -/
theorem preservesPresented (ha : PresentsStack W A h X a)
    (rep : ∀ Z : Cat.{uLC,uLC},
      ∃ Y : DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A,
        Nonempty (Bicategory.Equivalence (localizedNerve W A h Y) (homDiagram G Z))) :
    (realize (a ≫ lanCone W A h G X)).IsEquivalence := by
  apply (changeRealization_iff a G _ (lanRealizationIsEquivalence W A h G X)).mpr
  intro Z
  obtain ⟨Y, ⟨e⟩⟩ := rep Z
  exact transportTest a e ((presentsStack_iff W A h X a).mp ha Y)

theorem extensionChange_iff (hγ : PreservesPresentation W A h G V γ) :
    (realize (a ≫ legCone W A h G V (coYonedaStrong W A h G ≫ γ) X)).IsEquivalence ↔
      (tensorLeftMap G a).IsEquivalence :=
  changeTensor_iff a G _ ((realization_iff _ _ _).mpr (hγ X))

theorem densityPreserved :
    (realize (densityCone W A h X ≫ lanCone W A h G X)).IsEquivalence := by
  apply (changeRealization_iff _ G _ (lanRealizationIsEquivalence W A h G X)).mpr
  intro Z
  exact (densityPre (densityEvaluation W A h X) (homDiagram G Z)).isEquivalence_inverse

end Density

section PhysicalUniversality
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalDensityPreserved
    (X : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas) :
    let G := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift
    let h := groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    (realize (densityCone physicalMarks localizedFaceAtlas h X ≫
      lanCone physicalMarks localizedFaceAtlas h G X)).IsEquivalence := by
  exact densityPreserved _ _ _ _ X

end PhysicalUniversality
end
#print axioms changeSquare
#print axioms changeComparison_iff
#print axioms changeRealization_iff
#print axioms tensorTest_iff
#print axioms changeTensor_iff
#print axioms transportTest
#print axioms PresentsStack
#print axioms presentsStack_iff
#print axioms yonedaPreservation_iff
#print axioms preservesPresented
#print axioms extensionChange_iff
#print axioms densityPreserved
#print axioms physicalDensityPreserved
end KUOS.Architecture.DependentOriginationEtaV12
