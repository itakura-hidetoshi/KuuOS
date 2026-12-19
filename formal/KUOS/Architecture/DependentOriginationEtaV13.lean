import KUOS.Architecture.DependentOriginationEtaV12

/-! Detection by two targets, stack weights, and arbitrary Yoneda presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV13
open KUOS.Architecture.DependentOriginationEtaV12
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

section TwoTargets
universe u v w
variable {D : Type u} [Bicategory.{w,v} D] {P N : D} (a : P ⟶ N)

/-- It suffices to lift the identity of P and reflect the second inverse at N. -/
def detectAtEnds (hp : (Bicategory.precomp P a).IsEquivalence)
    (hn : (Bicategory.precomp N a).IsEquivalence) : Bicategory.Equivalence P N := by
  letI := hp
  letI := hn
  let E := (Bicategory.precomp P a).asEquivalence
  let b := E.inverse.obj (𝟙 P)
  let i : a ≫ b ≅ 𝟙 P := E.counitIso.app (𝟙 P)
  let j : b ≫ a ≅ 𝟙 N := (Bicategory.precomp N a).preimageIso
    ((α_ a b a).symm ≪≫ Bicategory.whiskerRightIso i a ≪≫ (λ_ a) ≪≫ (ρ_ a).symm)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := a) (g := b) i.symm j

theorem detectAtEnds_hom (hp : (Bicategory.precomp P a).IsEquivalence)
    (hn : (Bicategory.precomp N a).IsEquivalence) :
    (detectAtEnds a hp hn).hom = a := rfl

end TwoTargets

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

/-- An internal presentation with a descending weight is already an equivalence. -/
def presentationEquivalence (ha : PresentsStack W A h X a)
    (hp : P.IsStack A.generatedTopology) :
    Bicategory.Equivalence P (localizedNerve W A h X) := by
  let Y : DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A := ⟨P, hp⟩
  have tests := (presentsStack_iff W A h X a).mp ha
  exact detectAtEnds a (transportTest a (densityEvaluation W A h Y) (tests Y)) (tests X)

theorem presentationEquivalence_hom (ha : PresentsStack W A h X a)
    (hp : P.IsStack A.generatedTopology) :
    (presentationEquivalence W A h X a ha hp).hom = a := rfl

theorem presentation_iff :
    (PresentsStack W A h X a ∧ P.IsStack A.generatedTopology) ↔
      ∀ i, (a.app i).toFunctor.IsEquivalence := by
  constructor
  · rintro ⟨ha, hp⟩
    exact componentEquivalence (presentationEquivalence W A h X a ha hp)
  · intro e
    refine ⟨(presentsStack_iff W A h X a).mpr (fun Y => ?_), ?_⟩
    · exact (densityPre (promote a e) (localizedNerve W A h Y)).isEquivalence_functor
    · exact stackOfPointwise a e A.generatedTopology (localizedNerve_isStack W A h X)

theorem preservesStackWeight (ha : PresentsStack W A h X a)
    (hp : P.IsStack A.generatedTopology) :
    (realize (a ≫ lanCone W A h G X)).IsEquivalence := by
  apply (changeRealization_iff a G _ (lanRealizationIsEquivalence W A h G X)).mpr
  intro Z
  exact (densityPre (presentationEquivalence W A h X a ha hp)
    (homDiagram G Z)).isEquivalence_functor

theorem preservesStackWeightExtension (ha : PresentsStack W A h X a)
    (hp : P.IsStack A.generatedTopology) (hγ : PreservesPresentation W A h G V γ) :
    (realize (a ≫ legCone W A h G V (coYonedaStrong W A h G ≫ γ) X)).IsEquivalence :=
  (extensionChange_iff W A h G V γ X a hγ).mpr
    ((yonedaPreservation_iff W A h G X a).mp (preservesStackWeight W A h G X a ha hp))

theorem preservesOnRetracts (ha : PresentsStack W A h X a)
    (hr : ∀ x, ∃ (i : A.Index x) (p : A.chart x i ⟶ x), A.toChart x i ≫ p = 𝟙 x) :
    (realize (a ≫ lanCone W A h G X)).IsEquivalence :=
  preservesStackWeight W A h G X a ha (isStackOfRetracts A hr P)

theorem preservesOnGroupoid (ha : PresentsStack W A h X a)
    (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hn : ∀ x, Nonempty (A.Index x)) :
    (realize (a ≫ lanCone W A h G X)).IsEquivalence :=
  preservesStackWeight W A h G X a ha (isStackOfGroupoid A hi hn P)

end Density

section PhysicalUniversality
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalPresented
    (X : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)
    {P : Pseudofunctor (LocallyDiscrete ((LocalizedContext physicalMarks)ᵒᵖ)ᵒᵖ) Cat.{0,0}}
    (a : P ⟶ localizedNerve physicalMarks localizedFaceAtlas
      (groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty) X)
    (ha : PresentsStack physicalMarks localizedFaceAtlas
      (groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty) X a) :
    let G := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift
    let h := groupoidDescent physicalMarks localizedFaceAtlas physicalIso physicalNonempty
    (realize (a ≫ lanCone physicalMarks localizedFaceAtlas h G X)).IsEquivalence := by
  exact preservesOnGroupoid _ _ _ _ X a ha physicalIso physicalNonempty

end PhysicalUniversality
end
#print axioms detectAtEnds
#print axioms detectAtEnds_hom
#print axioms presentationEquivalence
#print axioms presentationEquivalence_hom
#print axioms presentation_iff
#print axioms preservesStackWeight
#print axioms preservesStackWeightExtension
#print axioms preservesOnRetracts
#print axioms preservesOnGroupoid
#print axioms physicalPresented
end KUOS.Architecture.DependentOriginationEtaV13
